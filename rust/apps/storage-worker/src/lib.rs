//! Moment 存储 Worker（SQLite 接入阶段二）：Dedicated
//! Worker 内以 SAHPool VFS（OPFS 同步句柄池）承载
//! moment-storage 的 Store 本体，主线程经 postMessage
//! RPC 桥调用（worker.js 分发 → 本文件 `rpc`）。
//!
//! RPC 协议：请求 {id, cmd, payload}，响应由 worker.js
//! 包裹 {id, ok, result|error}；本文件只管 cmd 语义。
//! 命令面共 12 个，与现行 idb.rs 消费面对齐（见
//! apps/web/src/persist.rs 的桥口径表）：
//!   init / migration_status / migrate / load_all /
//!   save_sync / save_memo / import_library /
//!   save_manifest / search / memo_hashes /
//!   bench_import_zip / stats
//! 其中 bench_import_zip 无生产调用方，仅供演练台
//! （tools/sqlite_bench/harness.html）实测整包导入；
//! 它整库替换活库，故带活库闸：库已建立或非空即拒
//! （见 bench_import_allowed），演练须先重置 OPFS。
//!
//! 数据纪律：
//! - 归一只在写入路径（方案 (b)）：migrate 逐篇过
//!   core::migrate 通道（与主线程加载期归一同校验纪律：
//!   节点守恒校验不过整笔放弃、源不动）；sync/import 的
//!   入参已是模型态（主线程通道产物），落库时盖
//!   normalize_version 戳；开库戳过期由 Store::
//!   renormalize_library 整库重归一。
//! - 附件不入 SQLite（Web 口径留文件式）：本 Worker 不
//!   读写附件字节，attachments 表恒空。
//! - 迁移单事务换库 + 回读哈希对账，全等才落
//!   migration_stamp；IDB 原库由主线程持有、本 Worker
//!   永不写 IDB，迁移失败/中断后重跑 migrate 即续演练。

use std::path::Path;

use moment_core::BackupFile;
use moment_storage::{fnv1a_64, library_hash, Store};
use serde_json::{json, Value};
use wasm_bindgen::prelude::*;

/// 库纪元（口径恢复门，2026-11-28 定案，见
/// docs/reports/fix_sqlite_caliber_restore.md）：meta
/// `library_epoch` 记「本库最近一次被哪个纪元的构建
/// 全量写入/收敛」。无此 meta = 纪元 0（2026-11-25~28
/// 观察期构建及更早的库）——其后生产转入默认构建
/// （纯 IDB 单写），那些库内容冻结在彼时而 IDB 续写
/// 至今；恢复带旗标构建首启若凭旧迁移戳直读，旧库成
/// 数据面、对账再以 SQLite 为准把 IDB 向下收敛 =
/// 静默回滚。故判读：库已建立（迁移戳在位或
/// has_library=1）而纪元非现行 → 判旧，门面强制以
/// IDB 为源重迁（persist.rs load_state 的 caliber
/// gate）。三个全量写入面（migrate / import_library /
/// save_sync，皆全量收敛语义）在写入同笔盖现行纪元
/// ——盖戳即断言「库内容已与应用当前库对齐」。
/// 与 normalize_version 升戳同型；下次再遇同类口径
/// 断裂，递增本常数即令全部存量库再判旧一次。
pub const LIBRARY_EPOCH: &str = "1";
pub const LIBRARY_EPOCH_KEY: &str = "library_epoch";

/// 纪元判旧（纯函数，单测覆盖）：库已建立且纪元值非
/// 现行（缺失/旧值/坏值同判）→ 旧；库未建立（全新）
/// 不判旧（无库可旧，走常规首迁/种子路径）。
pub fn library_epoch_stale(established: bool, epoch: Option<&str>) -> bool {
    established && epoch != Some(LIBRARY_EPOCH)
}

/// bench_import_zip 活库闸（纯函数，单测覆盖）：该命令
/// 名为 bench、实为整库替换，且随生产 Worker 发布、无
/// 生产调用方（唯一消费方为演练台 harness 的 benchZip，
/// 与应用同源同库）。只许在未建立的空库上跑（演练先
/// resetOpfs 再 bench）；库已建立（迁移戳在位或
/// has_library=1）或已有篇目，一律拒绝，活库逐字节
/// 不动。2026-12-07 卫生清零立闸。
pub fn bench_import_allowed(established: bool, memo_count: usize) -> bool {
    !established && memo_count == 0
}

const DB_NAME: &str = "moment.db";
/// 改名前旧库文件名（2026-11-26 改名批 2）：仅作存量池
/// 搬运来源，搬运校验通过即从旧池删除（见 migrate_into）。
const LEGACY_DB_NAME: &str = "mynote.db";

/// install 失败分流（纯函数）：occupied 只认 handle 步 +
/// 锁冲突错误名双条件——Chromium/Firefox 规范名
/// NoModificationAllowedError、WebKit 实证名
/// InvalidStateError（probe_storage_mode S4）。handle 步
/// 其余错误名（引擎不支持同步句柄/状态拒绝等）是本上下
/// 文存储不可用，判 unavailable 走重探+会话降级；旧口径
/// 只认步位把这类失败误报「另一标签打开」且无限等待
/// （2026-12-11 fir 浏览器单标签实报）。
pub fn install_status(step: &str, err_name: &str) -> &'static str {
    if step == "handle"
        && matches!(err_name, "NoModificationAllowedError" | "InvalidStateError")
    {
        "occupied"
    } else {
        "unavailable"
    }
}

/// install 失败的结构化分类（步位 + DOMException 名/原文）：
/// 步位+错误名是主线程分流判据（见 install_status）；其
/// 余步位 = 本上下文存储不可用（无痕/易失会话在
/// directory 步被 WebKit 政策性拒绝为其典型形态）。分类直接按
/// OpfsSAHError 变体取步位，不经 Display 文案匹配（Display
/// 是固定话术、且会丢弃内含 DOMException 的 name/message，
/// 此处从 JsValue 本体提取）。
#[cfg(all(target_family = "wasm", target_os = "unknown"))]
struct InstallFailure {
    step: &'static str,
    err_name: String,
    err_msg: String,
}

#[cfg(all(target_family = "wasm", target_os = "unknown"))]
fn dom_exc_info(v: &JsValue) -> (String, String) {
    let get = |k: &str| {
        js_sys::Reflect::get(v, &JsValue::from_str(k))
            .ok()
            .and_then(|x| x.as_string())
            .unwrap_or_default()
    };
    let name = get("name");
    let msg = get("message");
    if name.is_empty() && msg.is_empty() {
        // 非 DOMException 形态（字符串/普通对象）：整体串化兜底。
        let s = v
            .as_string()
            .unwrap_or_else(|| format!("{v:?}"));
        (String::new(), s)
    } else {
        (name, msg)
    }
}

#[cfg(all(target_family = "wasm", target_os = "unknown"))]
fn classify_install_error(
    e: &sqlite_wasm_vfs::sahpool::OpfsSAHError,
) -> InstallFailure {
    use sqlite_wasm_vfs::sahpool::OpfsSAHError as E;
    let (step, val): (&'static str, Option<&JsValue>) = match e {
        E::GetDirHandle(v) => ("directory", Some(v)),
        E::CreateSyncAccessHandle(v) => ("handle", Some(v)),
        E::GetFileHandle(v) => ("file", Some(v)),
        E::Vfs(_) => ("register", None),
        E::NotSupported => ("unsupported", None),
        E::ImportDb(_) => ("import", None),
        E::IterHandle(v) => ("other", Some(v)),
        E::GetPath(v) => ("other", Some(v)),
        E::RemoveEntity(v) => ("other", Some(v)),
        E::GetSize(v) => ("other", Some(v)),
        E::Read(v) => ("other", Some(v)),
        E::Write(v) => ("other", Some(v)),
        E::Flush(v) => ("other", Some(v)),
        E::Truncate(v) => ("other", Some(v)),
        E::Reflect(v) => ("other", Some(v)),
        E::Generic(_) => ("other", None),
    };
    let (err_name, err_msg) = match val {
        Some(v) => dom_exc_info(v),
        None => (String::new(), format!("{e}")),
    };
    InstallFailure { step, err_name, err_msg }
}

#[cfg(all(target_family = "wasm", target_os = "unknown"))]
impl InstallFailure {
    fn status(&self) -> &'static str {
        install_status(self.step, &self.err_name)
    }

    fn to_json(&self) -> Value {
        json!({
            "status": self.status(),
            "step": self.step,
            "err_name": self.err_name,
            "err_msg": self.err_msg,
        })
    }
}

#[cfg(all(target_family = "wasm", target_os = "unknown"))]
mod imp {
    use super::*;
    use sqlite_wasm_rs as ffi;
    use sqlite_wasm_vfs::sahpool::{
        install as install_opfs_sahpool, OpfsSAHPoolCfg, OpfsSAHPoolCfgBuilder,
        OpfsSAHPoolUtil,
    };

    thread_local! {
        static POOL: std::cell::RefCell<
            Option<sqlite_wasm_vfs::sahpool::OpfsSAHPoolUtil>,
        > = const { std::cell::RefCell::new(None) };
        static STORE: std::cell::RefCell<Option<Store>> =
            const { std::cell::RefCell::new(None) };
        /// 本 Worker 选定的池身份 (pool, pool_dir)：init 回
        /// 复与 already 回复的 pool/pool_dir 字段来源。
        static POOL_META: std::cell::RefCell<Option<(String, String)>> =
            const { std::cell::RefCell::new(None) };
    }

    fn now_ms() -> f64 {
        js_sys::Date::now()
    }

    /// 池 id 校验（主线程指纹的防御性复核）：[A-Za-z0-9-]
    /// 且长度 1..=32 才认，其余一律回退默认池。
    fn pool_fp_valid(fp: &str) -> bool {
        !fp.is_empty()
            && fp.len() <= 32
            && fp.bytes()
                .all(|b| b.is_ascii_alphanumeric() || b == b'-')
    }

    /// 新名默认池（2026-11-26 改名批 2）。
    const NEW_DEFAULT: (&str, &str) = ("opfs-moment", ".opfs-moment");

    /// 改名前默认池候选（存量连续性）：(vfs 名, 目录名)。
    /// ① `.opfs-sahpool-default`：现网用户当前库所在——
    /// 主线程写回的池 id "default" 此前被当作指纹拼后缀
    /// （映射错误），现网池实际是这个后缀目录而非 crate
    /// 默认目录；② crate 默认 `.opfs-sahpool`：指纹机制
    /// 上线前（阶段三窗口期）的库所在。改名解析依次探
    /// 两池、先探到的有库者整池搬运到新名池（见
    /// resolve_pool / migrate_into）。
    const LEGACY_DEFAULT_CANDIDATES: [(&str, &str); 2] = [
        ("opfs-sahpool-default", ".opfs-sahpool-default"),
        ("opfs-sahpool", ".opfs-sahpool"),
    ];

    fn cfg_for(vfs_name: &str, directory: &str) -> OpfsSAHPoolCfg {
        OpfsSAHPoolCfgBuilder::new()
            .vfs_name(vfs_name)
            .directory(directory)
            .build()
    }

    /// 旧池/异池候选：db_name 为池内库文件名；
    /// delete_source=搬运校验后删源（改名旧池）；
    /// merge_recovery=当前池已有库时仍探此池、把缺失
    /// 篇并回（指纹池孤儿化默认池的恢复面，源池保留
    /// 不删）。默认池候选恒 merge_recovery 且不删源。
    struct PoolCandidate {
        vfs: String,
        dir: String,
        db_name: &'static str,
        delete_source: bool,
        merge_recovery: bool,
    }

    enum PoolInstall {
        Ready {
            pool: String,
            pool_dir: String,
            /// 本次 init 发生了改名搬运时为旧池目录名，
            /// 随 ready 回复带回主线程记 Diag。
            renamed_from: Option<String>,
        },
        Failed(InstallFailure),
    }

    fn set_pool(util: OpfsSAHPoolUtil, pool: &str, pool_dir: &str) {
        POOL.with(|p| *p.borrow_mut() = Some(util));
        POOL_META.with(|m| {
            *m.borrow_mut() = Some((pool.to_string(), pool_dir.to_string()));
        });
    }

    /// 池解析单装口径（线 O2 根治自占用）：选定新名池
    /// 只 install 一次（默认 VFS 身份）并全程持有 util——
    /// 探库、旧池搬运落点、最终 POOL 同一 util。旧形态
    /// probe_pool 装池读毕 pause 释放、install_chosen 同
    /// Worker 重装同池：WebKit pause 后同步句柄释放滞后
    /// （同 Worker 拿不到已释放句柄，wait_ready 注有真机
    /// 实证），重装即 handle 步锁冲突名误判「另一标签
    /// 占用」，reset_bridge 换新 Worker 后探-停-重装同序
    /// 复演、单标签永卡占用页（用户 2026-12-11 fir 真机
    /// 两报）。旧池只装探/搬运、毕 pause，不再重装，故
    /// 不入此环。任一 install 失败按分类收口（handle 步
    /// 锁冲突名 = 该池真被他标签持有）。
    async fn resolve_pool(
        new_cfg: &OpfsSAHPoolCfg,
        pool: &str,
        new_dir: &str,
        legacy_candidates: &[PoolCandidate],
    ) -> PoolInstall {
        let util = match install_opfs_sahpool::<ffi::WasmOsCallback>(new_cfg, true).await {
            Ok(u) => u,
            Err(e) => return PoolInstall::Failed(classify_install_error(&e)),
        };
        let has = match pool_has_library(&util, new_cfg, DB_NAME) {
            Ok(h) => h,
            Err(f) => {
                let _ = util.pause_vfs();
                return PoolInstall::Failed(f);
            }
        };
        if has {
            // 恢复合并（fir 只显 2 篇定因）：指纹池已
            // 有部分库（样本未落盘期单篇 delta 造的
            // 部分库/追加篇）而默认池仍存完整存量时，
            // 把默认池缺失篇并回当前池，源池保留不删。
            let mut recovered_from = None;
            for cand in legacy_candidates.iter().filter(|c| c.merge_recovery) {
                match recover_merge(&util, new_cfg, cand).await {
                    Ok(true) => recovered_from = Some(cand.dir.clone()),
                    Ok(false) => {}
                    Err(f) => {
                        let _ = util.pause_vfs();
                        return PoolInstall::Failed(f);
                    }
                }
            }
            // 改名已完成态：顺手清理仍带库的旧名池残留
            // （只清 delete_source 候选，默认池永不删）。
            cleanup_legacy(legacy_candidates).await;
            set_pool(util, pool, new_dir);
            return PoolInstall::Ready {
                pool: pool.to_string(),
                pool_dir: new_dir.to_string(),
                renamed_from: recovered_from,
            };
        }
        for cand in legacy_candidates {
            let legacy_cfg = cfg_for(&cand.vfs, &cand.dir);
            let legacy_util =
                match install_opfs_sahpool::<ffi::WasmOsCallback>(&legacy_cfg, false).await {
                    Ok(u) => u,
                    Err(e) => {
                        let _ = util.pause_vfs();
                        return PoolInstall::Failed(classify_install_error(&e));
                    }
                };
            let legacy_has = pool_has_library(&legacy_util, &legacy_cfg, cand.db_name);
            let outcome = match legacy_has {
                Ok(true) => Some(
                    migrate_into(&legacy_util, &legacy_cfg, cand.db_name, cand.delete_source, &util, new_cfg).await,
                ),
                Ok(false) => None,
                Err(f) => Some(Err(f)),
            };
            let _ = legacy_util.pause_vfs();
            match outcome {
                Some(Ok(())) => {
                    set_pool(util, pool, new_dir);
                    return PoolInstall::Ready {
                        pool: pool.to_string(),
                        pool_dir: new_dir.to_string(),
                        renamed_from: Some(cand.dir.clone()),
                    };
                }
                Some(Err(f)) => {
                    let _ = util.pause_vfs();
                    return PoolInstall::Failed(f);
                }
                None => {}
            }
        }
        set_pool(util, pool, new_dir);
        PoolInstall::Ready {
            pool: pool.to_string(),
            pool_dir: new_dir.to_string(),
            renamed_from: None,
        }
    }

    fn pool_has_library(
        util: &OpfsSAHPoolUtil,
        cfg: &OpfsSAHPoolCfg,
        db_name: &str,
    ) -> Result<bool, InstallFailure> {
        match util.exists(db_name) {
            Ok(true) => {}
            Ok(false) => return Ok(false),
            Err(e) => return Err(classify_install_error(&e)),
        }
        let store = Store::open_with_vfs(Path::new(db_name), &cfg.vfs_name).map_err(|e| {
            InstallFailure {
                step: "open",
                err_name: String::new(),
                err_msg: format!("{e}"),
            }
        })?;
        let has = store
            .get_meta("migration_stamp")
            .map(|s| s.is_some())
            .unwrap_or(false)
            || store
                .get_meta("has_library")
                .map(|v| v.as_deref() == Some("1"))
                .unwrap_or(false);
        Ok(has)
    }

    /// 整池改名搬运：旧池 mynote.db 原始字节 export 后
    /// import 进已持有的新池 util、改名 moment.db 落盘
    /// ——字节级搬运，库内容/迁移戳/has_library 逐字不
    /// 变。校验 = 两池篇数与 memo_hashes 聚合哈希逐项相
    /// 等；通过才删旧池库文件。任一步失败回 Err（旧池
    /// 原样保留、下次启动重试）；两 util 的 pause 归调用
    /// 方（新池成功后转 POOL 持有、不 pause）。
    async fn migrate_into(
        legacy_util: &OpfsSAHPoolUtil,
        legacy_cfg: &OpfsSAHPoolCfg,
        legacy_db: &str,
        delete_source: bool,
        new_util: &OpfsSAHPoolUtil,
        new_cfg: &OpfsSAHPoolCfg,
    ) -> Result<(), InstallFailure> {
        let open_err = |e: moment_storage::StoreError| InstallFailure {
            step: "open",
            err_name: String::new(),
            err_msg: format!("{e}"),
        };
        let legacy_store =
            Store::open_with_vfs(Path::new(legacy_db), &legacy_cfg.vfs_name)
                .map_err(open_err)?;
        let legacy_count = legacy_store.memo_count().map_err(open_err)?;
        let legacy_hash = library_hash(&legacy_store.memo_hashes().map_err(open_err)?);
        drop(legacy_store);
        let bytes = legacy_util
            .export_db(legacy_db)
            .map_err(|e| classify_install_error(&e))?;
        if new_util
            .exists(DB_NAME)
            .map_err(|e| classify_install_error(&e))?
        {
            // 新池已有同名文件（中断残留的空库等）：先删再导入。
            new_util
                .delete_db(DB_NAME)
                .map_err(|e| classify_install_error(&e))?;
        }
        new_util
            .import_db(DB_NAME, &bytes)
            .map_err(|e| classify_install_error(&e))?;
        let new_store =
            Store::open_with_vfs(Path::new(DB_NAME), &new_cfg.vfs_name).map_err(open_err)?;
        let new_count = new_store.memo_count().map_err(open_err)?;
        let new_hash = library_hash(&new_store.memo_hashes().map_err(open_err)?);
        if new_count != legacy_count || new_hash != legacy_hash {
            return Err(InstallFailure {
                step: "open",
                err_name: String::new(),
                err_msg: "rename migration verify mismatch".to_string(),
            });
        }
        drop(new_store);
        if delete_source {
            legacy_util
                .delete_db(legacy_db)
                .map_err(|e| classify_install_error(&e))?;
        }
        Ok(())
    }

    /// 旧名池残留清理（新名池已探得有库后调用）：旧候选
    /// 池若仍带 mynote.db（搬运删尾失败等），装池删其库
    /// 文件。全程尽力而为——装池失败（被他标签持有等）
    /// 即跳过，不影响已就绪的新名池。
    async fn cleanup_legacy(candidates: &[PoolCandidate]) {
        for cand in candidates.iter().filter(|c| c.delete_source) {
            let cfg = cfg_for(&cand.vfs, &cand.dir);
            if let Ok(util) = install_opfs_sahpool::<ffi::WasmOsCallback>(&cfg, false).await {
                if util.exists(cand.db_name).unwrap_or(false) {
                    let _ = util.delete_db(cand.db_name);
                }
                let _ = util.pause_vfs();
            }
        }
    }

    /// 默认池恢复候选集：新名默认池（moment.db，
    /// 保留源）+ 改名前旧名池（mynote.db，搬运删源）。
    fn default_pool_candidates() -> Vec<PoolCandidate> {
        let mut v = vec![PoolCandidate {
            vfs: NEW_DEFAULT.0.to_string(),
            dir: NEW_DEFAULT.1.to_string(),
            db_name: DB_NAME,
            delete_source: false,
            merge_recovery: true,
        }];
        v.extend(LEGACY_DEFAULT_CANDIDATES.iter().map(|(vfs, dir)| {
            PoolCandidate {
                vfs: vfs.to_string(),
                dir: dir.to_string(),
                db_name: LEGACY_DB_NAME,
                delete_source: true,
                merge_recovery: false,
            }
        }));
        v
    }

    /// 恢复合并：当前池已有库时探恢复候选池，候选有
    /// 库且含当前池缺失篇 → 并集写回当前池（同 id 以
    /// 当前池为准、种子旗 OR、manifest/avatars 当前
    /// 优先），源池保留不删。无缺失篇零动作回 false。
    /// 候选装池失败（被他标签持有等）零动作回 false
    /// ——恢复是增益面，不阻断当前池就绪。
    async fn recover_merge(
        util: &OpfsSAHPoolUtil,
        cfg: &OpfsSAHPoolCfg,
        cand: &PoolCandidate,
    ) -> Result<bool, InstallFailure> {
        let cand_cfg = cfg_for(&cand.vfs, &cand.dir);
        let cand_util =
            match install_opfs_sahpool::<ffi::WasmOsCallback>(&cand_cfg, false).await {
                Ok(u) => u,
                Err(_) => return Ok(false),
            };
        let outcome = (|| -> Result<bool, InstallFailure> {
            if !pool_has_library(&cand_util, &cand_cfg, cand.db_name)? {
                return Ok(false);
            }
            let open_err = |e: moment_storage::StoreError| InstallFailure {
                step: "open",
                err_name: String::new(),
                err_msg: format!("{e}"),
            };
            let cand_store =
                Store::open_with_vfs(Path::new(cand.db_name), &cand_cfg.vfs_name)
                    .map_err(open_err)?;
            let (cand_memos, _) =
                cand_store.list_memos_tolerant().map_err(open_err)?;
            let cand_manifest = cand_store
                .get_meta("manifest_json")
                .map_err(open_err)?
                .unwrap_or_default();
            let flag = |s: &Store, k: &str| {
                s.get_meta(k).ok().flatten().as_deref() == Some("1")
            };
            let cand_flags = (
                flag(&cand_store, moment_storage::SEED_DEMO_BACKFILL_KEY),
                flag(&cand_store, moment_storage::SEED_MIX_KEY),
                flag(&cand_store, moment_storage::SEED_STUDIO_KEY),
            );
            drop(cand_store);
            let mut cur_store =
                Store::open_with_vfs(Path::new(DB_NAME), &cfg.vfs_name)
                    .map_err(open_err)?;
            let (cur_memos, _) =
                cur_store.list_memos_tolerant().map_err(open_err)?;
            let cur_ids: std::collections::HashSet<String> =
                cur_memos.iter().map(|m| m.id.to_string()).collect();
            let missing: Vec<_> = cand_memos
                .into_iter()
                .filter(|m| !cur_ids.contains(&m.id.to_string()))
                .collect();
            if missing.is_empty() {
                return Ok(false);
            }
            let cur_manifest = cur_store
                .get_meta("manifest_json")
                .map_err(open_err)?
                .unwrap_or_default();
            let avatars: Option<Value> = cur_store
                .get_meta("avatars_json")
                .map_err(open_err)?
                .and_then(|s| serde_json::from_str(&s).ok())
                .filter(|v: &Value| !v.is_null());
            let mut memos = cur_memos;
            memos.extend(missing);
            let backup = BackupFile {
                version: 2,
                exported_at: None,
                memos,
                avatars,
                seed_demo_backfilled: cand_flags.0
                    || flag(&cur_store, moment_storage::SEED_DEMO_BACKFILL_KEY),
                seed_mix_appended: cand_flags.1
                    || flag(&cur_store, moment_storage::SEED_MIX_KEY),
                seed_studio_appended: cand_flags.2
                    || flag(&cur_store, moment_storage::SEED_STUDIO_KEY),
            };
            let manifest = if cur_manifest.is_empty() {
                cand_manifest
            } else {
                cur_manifest
            };
            cur_store
                .replace_library(
                    &backup,
                    Some(manifest.as_str()),
                    &[("has_library", "1"), (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH)],
                )
                .map_err(open_err)?;
            Ok(true)
        })();
        let _ = cand_util.pause_vfs();
        let _ = util;
        outcome
    }

    /// 池安装总入口：默认池与指纹池同走 resolve_pool 单
    /// 装解析（新名有库即用、旧名有库整池搬运、皆无库
    /// 新名开新库）。本 Worker 生命周期内池身份只定一次
    /// （POOL 在位即短路回既定身份）。
    async fn ensure_pool(raw: Option<&str>) -> PoolInstall {
        if POOL.with(|p| p.borrow().is_some()) {
            let (pool, pool_dir) = POOL_META
                .with(|m| m.borrow().clone())
                .unwrap_or_else(|| ("default".to_string(), ".opfs-moment".to_string()));
            return PoolInstall::Ready {
                pool,
                pool_dir,
                renamed_from: None,
            };
        }
        let fp = raw
            .filter(|s| *s != "default")
            .filter(|s| pool_fp_valid(s));
        match fp {
            Some(fp) => {
                let new_dir = format!(".opfs-moment-{fp}");
                let new_cfg = cfg_for(&format!("opfs-moment-{fp}"), &new_dir);
                // 指纹池候选：同指纹旧名池（改名搬运）
                // + 默认池全候选（恢复面：LS/IDB 分家
                // 铸指纹孤儿化默认池存量时，空池整池
                // 搬运、部分库缺失篇并回，源池保留）。
                let mut legacy = vec![PoolCandidate {
                    vfs: format!("opfs-sahpool-{fp}"),
                    dir: format!(".opfs-sahpool-{fp}"),
                    db_name: LEGACY_DB_NAME,
                    delete_source: true,
                    merge_recovery: false,
                }];
                legacy.extend(default_pool_candidates());
                resolve_pool(&new_cfg, fp, &new_dir, &legacy).await
            }
            None => {
                let new_cfg = cfg_for(NEW_DEFAULT.0, NEW_DEFAULT.1);
                let legacy: Vec<PoolCandidate> = LEGACY_DEFAULT_CANDIDATES
                    .iter()
                    .map(|(v, d)| PoolCandidate {
                        vfs: v.to_string(),
                        dir: d.to_string(),
                        db_name: LEGACY_DB_NAME,
                        delete_source: true,
                        merge_recovery: false,
                    })
                    .collect();
                resolve_pool(&new_cfg, "default", NEW_DEFAULT.1, &legacy).await
            }
        }
    }

    /// 开库（含 SAHPool 安装与开库整库重归一；重归一逐
    /// 篇隔离、其失败降级记 Diag 不阻断 ready，见函数
    /// 内注）。install
    /// 失败回结构化分类（见 classify_install_error）：
    /// status=occupied 仅当失败在 handle 步（真锁冲突），
    /// 其余步位 status=unavailable（本上下文存储不可用，
    /// 主线程据此分流会话降级/阻断，不再无限等待接管）。
    /// 池分区（payload.pool）：合法指纹用后缀目录的独立
    /// 池（浏览器分区边界对齐）；"default"/缺失/非法走默
    /// 认池探用解析（存量连续性，见 resolve_pool）。
    async fn cmd_init(payload: &JsValue) -> Result<Value, String> {
        if STORE.with(|s| s.borrow().is_some()) {
            let (pool, pool_dir) = POOL_META
                .with(|m| m.borrow().clone())
                .unwrap_or_else(|| ("default".to_string(), ".opfs-moment".to_string()));
            return Ok(json!({
                "status": "ready",
                "already": true,
                "pool": pool,
                "pool_dir": pool_dir,
            }));
        }
        let raw_pool = js_sys::Reflect::get(payload, &JsValue::from_str("pool"))
            .ok()
            .and_then(|v| v.as_string());
        let (pool, pool_dir, renamed_from) = match ensure_pool(raw_pool.as_deref()).await {
            PoolInstall::Ready {
                pool,
                pool_dir,
                renamed_from,
            } => (pool, pool_dir, renamed_from),
            PoolInstall::Failed(f) => return Ok(f.to_json()),
        };
        let mut store = Store::open(Path::new(DB_NAME)).map_err(|e| format!("open: {e}"))?;
        // 开库重归一失败不阻断启动（B-4 根治）：坏篇已由
        // renormalize_library 逐篇隔离、不再是失败源；残
        // 余失败（IO/写回）只随 ready 回复带回主线程记
        // Diag、本轮不升戳，下个冷启重试——「整页打不
        // 开」从 init 路径上消失。降级形收口 storage 单
        // 点 renormalize_on_open（C3-4，与原生 ffi open
        // 共用同一机制）。
        let report = store.renormalize_on_open();
        let (renormalized, renormalize_quarantined, renormalize_error) = (
            report.outcome.changes,
            report.outcome.quarantined,
            report.error,
        );
        let memos = store.memo_count().map_err(|e| format!("count: {e}"))?;
        let migrated = store
            .get_meta("migration_stamp")
            .map_err(|e| format!("stamp: {e}"))?
            .is_some();
        STORE.with(|s| *s.borrow_mut() = Some(store));
        let mut reply = json!({
            "status": "ready",
            "memos": memos,
            "migrated": migrated,
            "renormalized": renormalized,
            "renormalize_quarantined": renormalize_quarantined,
            "pool": pool,
            "pool_dir": pool_dir,
        });
        if let Some(err) = renormalize_error {
            reply["renormalize_error"] = json!(err);
        }
        if let Some(from) = renamed_from {
            reply["renamed_from"] = json!(from);
        }
        Ok(reply)
    }

    fn with_store<R>(f: impl FnOnce(&mut Store) -> Result<R, String>) -> Result<R, String> {
        STORE.with(|s| {
            let mut slot = s.borrow_mut();
            let store = slot.as_mut().ok_or("store not initialized")?;
            f(store)
        })
    }

    fn payload_str(payload: &JsValue, key: &str) -> Result<String, String> {
        let v = js_sys::Reflect::get(payload, &JsValue::from_str(key))
            .map_err(|_| format!("payload.{key} unreadable"))?;
        v.as_string().ok_or_else(|| format!("payload.{key} missing"))
    }

    fn node_total(backup: &Value) -> usize {
        backup
            .get("memos")
            .and_then(|m| m.as_array())
            .map(|memos| {
                memos
                    .iter()
                    .map(|m| {
                        m.get("doc")
                            .and_then(|d| d.as_array())
                            .map(|doc| moment_core::migrate::count_nodes_value(doc))
                            .unwrap_or(0)
                    })
                    .sum()
            })
            .unwrap_or(0)
    }

    /// 迁移：IDB 存量（memos_json 原文 + manifest_raw）
    /// → SQLite。与主线程加载期归一（run_stock_migration）
    /// 同校验纪律：Value 层归一（方案 (b) 写路径归一）、
    /// 节点守恒 + 篇数守恒校验、严格解析，全过才单事务
    /// 换库并回读逐篇哈希对账；任一步失败整笔放弃，
    /// SQLite 与 IDB 两侧都保持原状（可重入续跑）。
    fn cmd_migrate(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let memos_json = payload_str(payload, "memos_json")?;
        let manifest_raw = payload_str(payload, "manifest_raw").unwrap_or_default();
        let mut raw: Value =
            serde_json::from_str(&memos_json).map_err(|e| format!("source parse: {e}"))?;
        let before_nodes = node_total(&raw);
        let before_memos = raw
            .get("memos")
            .and_then(|m| m.as_array())
            .map(|a| a.len())
            .unwrap_or(0);
        let stats = moment_core::normalize_value(&mut raw);
        // 校验口径与主线程 run_stock_migration 逐项一致：
        // 归一后节点数 = 归一前 - gallery 影子 children 清
        // 除数，且严格解析后篇数守恒；不过整笔放弃。
        let expected_nodes = before_nodes - stats.gallery_children_removed;
        if node_total(&raw) != expected_nodes {
            return Err("migration validation failed, source untouched".into());
        }
        let backup: BackupFile = match serde_json::from_value::<BackupFile>(raw) {
            Ok(b) if b.memos.len() == before_memos => b,
            Ok(_) => return Err("migration validation failed, source untouched".into()),
            Err(e) => return Err(format!("migration validation failed: {e}")),
        };
        // 源侧逐篇哈希（归一后模型序列化口径，与落库的
        // memo_json 同形态）。
        let mut per_memo: Vec<(String, u64)> = Vec::new();
        for m in &backup.memos {
            let s = serde_json::to_string(m).map_err(|e| format!("hash ser: {e}"))?;
            per_memo.push((m.id.to_string(), fnv1a_64(s.as_bytes())));
        }
        let agg = library_hash(&per_memo);
        let stamp = json!({
            "source": "idb",
            "memos": backup.memos.len(),
            "hash": agg.to_string(),
            "at": now_ms() as i64,
        })
        .to_string();
        let manifest_opt = if manifest_raw.is_empty() {
            None
        } else {
            Some(manifest_raw.as_str())
        };
        with_store(|store| {
            store
                .replace_library(
                    &backup,
                    manifest_opt,
                    &[
                        ("migration_stamp", &stamp),
                        (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                    ],
                )
                .map_err(|e| format!("replace: {e}"))?;
            // 回读对账：篇数与聚合哈希须与源侧逐值相等。
            let back = store.memo_hashes().map_err(|e| format!("readback: {e}"))?;
            if back.len() != per_memo.len() || library_hash(&back) != agg {
                return Err("reconcile mismatch after write".into());
            }
            Ok(json!({
                "memos": backup.memos.len(),
                "hash": agg.to_string(),
                "mig_summary": stats.summary(),
                "mig_census": stats.census_summary(),
                "mig_changes": stats.total_changes(),
                "ms": now_ms() - t0,
            }))
        })
    }

    fn cmd_load_all() -> Result<Value, String> {
        with_store(|store| {
            // 逐篇容错（audit_full_20261129 E-3）：
            // 旧形态严格 list_memos 单篇坏即整批
            // 失败、Web 首启全灭——与原生加载链的
            // tolerant + 隔离口径对齐；坏行数随结
            // 果带回，消费面记 Diag（隔离原文由
            // storage 侧落 quarantine_json）。
            let (memos, quarantined) = store
                .list_memos_tolerant()
                .map_err(|e| format!("list: {e}"))?;
            let n = memos.len();
            let avatars: Option<Value> = store
                .get_meta("avatars_json")
                .map_err(|e| format!("avatars: {e}"))?
                .and_then(|s| serde_json::from_str(&s).ok())
                .filter(|v: &Value| !v.is_null());
            // 种子收口标记随库读出（库内 meta → 模型
            // 字段）：Web 加载判定只认模型字段，标记的
            // 物理居所（SQLite meta / IDB 信封）在此单
            // 点桥接（fix_demo_backfill_after_import）。
            let seed_demo_backfilled = store
                .get_meta(moment_storage::SEED_DEMO_BACKFILL_KEY)
                .map_err(|e| format!("seed flag: {e}"))?
                .as_deref()
                == Some("1");
            let seed_mix_appended = store
                .get_meta(moment_storage::SEED_MIX_KEY)
                .map_err(|e| format!("seed mix flag: {e}"))?
                .as_deref()
                == Some("1");
            let seed_studio_appended = store
                .get_meta(moment_storage::SEED_STUDIO_KEY)
                .map_err(|e| format!("seed studio flag: {e}"))?
                .as_deref()
                == Some("1");
            let backup = BackupFile {
                version: 2,
                exported_at: None,
                memos,
                avatars,
                seed_demo_backfilled,
                seed_mix_appended,
                seed_studio_appended,
            };
            let memos_json =
                serde_json::to_string(&backup).map_err(|e| format!("ser: {e}"))?;
            let manifest_raw = store
                .get_meta("manifest_json")
                .map_err(|e| format!("manifest: {e}"))?
                .unwrap_or_default();
            // has_library：本库已被正式使用过（迁移完成或
            // 任一写路径落过数）——门面据此区分「空库首启
            // 走种子」与「用户已删空的真库」。
            let has_library = store
                .get_meta("migration_stamp")
                .map_err(|e| format!("stamp: {e}"))?
                .is_some()
                || store
                    .get_meta("has_library")
                    .map_err(|e| format!("has_library: {e}"))?
                    .as_deref()
                    == Some("1");
            Ok(json!({
                "memos_json": memos_json,
                "manifest_raw": manifest_raw,
                "memos": n,
                "quarantined": quarantined,
                "has_library": has_library,
            }))
        })
    }

    fn cmd_save_sync(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let memos_json = payload_str(payload, "memos_json")?;
        let backup: BackupFile =
            serde_json::from_str(&memos_json).map_err(|e| format!("parse: {e}"))?;
        with_store(|store| {
            // sync 是全量收敛：落盘后库内容即应用当前
            // 库——has_library 与现行纪元随 sync 同一
            // 事务落盘（audit_perf_data F8；旧形态提交
            // 后另起两笔 set_meta 补盖，两笔间被杀即
            // 内容新戳记旧、纪元门判旧强制重迁）。
            let stats = store
                .sync_library(
                    &backup,
                    &[
                        ("has_library", "1"),
                        (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                    ],
                )
                .map_err(|e| format!("sync: {e}"))?;
            Ok(json!({
                "upserted": stats.upserted,
                "deleted": stats.deleted,
                "unchanged": stats.unchanged,
                "ms": now_ms() - t0,
            }))
        })
    }

    /// 单篇差量保存（B-1/B-7 根治后编辑保存链的落点）：
    /// payload 字段——memo_json（upsert 的单篇，可缺）、
    /// delete_id（显式删除的篇 id，可缺）、avatars_json
    /// （信封变更时传全值，可缺）、seed_backfilled
    /// （收口戳随附）。三者至多其一为主操作（信封笔三
    /// 者皆缺、只落 meta）。落库走 storage 的
    /// apply_memo_delta 单事务：has_library 与现行纪元
    /// 随本笔同事务盖戳（F8 同口径）。
    fn cmd_save_memo(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let memo: Option<moment_core::Memo> = match payload_str(payload, "memo_json") {
            Ok(s) => Some(
                serde_json::from_str(&s).map_err(|e| format!("memo parse: {e}"))?,
            ),
            Err(_) => None,
        };
        let delete_id = payload_str(payload, "delete_id").ok();
        let avatars_json = payload_str(payload, "avatars_json").ok();
        let seed_backfilled = js_sys::Reflect::get(
            payload,
            &JsValue::from_str("seed_backfilled"),
        )
        .ok()
        .and_then(|v| v.as_bool())
        .unwrap_or(false);
        let seed_mix_appended = js_sys::Reflect::get(
            payload,
            &JsValue::from_str("seed_mix_appended"),
        )
        .ok()
        .and_then(|v| v.as_bool())
        .unwrap_or(false);
        let seed_studio_appended = js_sys::Reflect::get(
            payload,
            &JsValue::from_str("seed_studio_appended"),
        )
        .ok()
        .and_then(|v| v.as_bool())
        .unwrap_or(false);
        with_store(|store| {
            let reclaim = store
                .apply_memo_delta(
                    memo.as_ref(),
                    delete_id.as_deref(),
                    avatars_json.as_deref(),
                    seed_backfilled,
                    &{
                        let mut extra = vec![
                            ("has_library", "1"),
                            (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                        ];
                        if seed_mix_appended {
                            extra.push((
                                moment_storage::SEED_MIX_KEY,
                                "1",
                            ));
                        }
                        if seed_studio_appended {
                            extra.push((
                                moment_storage::SEED_STUDIO_KEY,
                                "1",
                            ));
                        }
                        extra
                    },
                )
                .map_err(|e| format!("save_memo: {e}"))?;
            Ok(json!({
                "upserted": if memo.is_some() { 1 } else { 0 },
                "deleted": if delete_id.is_some() { 1 } else { 0 },
                "reclaimed": reclaim.map(|r| r.ids.len()).unwrap_or(0),
                "ms": now_ms() - t0,
            }))
        })
    }

    fn cmd_import_library(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let memos_json = payload_str(payload, "memos_json")?;
        let manifest_raw = payload_str(payload, "manifest_raw").unwrap_or_default();
        let backup: BackupFile =
            serde_json::from_str(&memos_json).map_err(|e| format!("parse: {e}"))?;
        let n = backup.memos.len();
        with_store(|store| {
            // 整库替换即全量写入面：has_library 与现
            // 行纪元经 extra_meta 随 replace 同一事务
            // 落盘（同 cmd_save_sync 口径，F8）。
            store
                .replace_library(
                    &backup,
                    if manifest_raw.is_empty() { None } else { Some(&manifest_raw) },
                    &[
                        ("has_library", "1"),
                        (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                    ],
                )
                .map_err(|e| format!("replace: {e}"))?;
            Ok(json!({ "memos": n, "ms": now_ms() - t0 }))
        })
    }

    fn cmd_save_manifest(payload: &JsValue) -> Result<Value, String> {
        let manifest_raw = payload_str(payload, "manifest_raw")?;
        with_store(|store| {
            store
                .set_meta("manifest_json", &manifest_raw)
                .map_err(|e| format!("set_meta: {e}"))?;
            Ok(json!({}))
        })
    }

    fn cmd_search(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let query = payload_str(payload, "query")?;
        with_store(|store| {
            let ids = store.search(&query).map_err(|e| format!("search: {e}"))?;
            Ok(json!({ "ids": ids, "ms": now_ms() - t0 }))
        })
    }

    fn cmd_memo_hashes() -> Result<Value, String> {
        let t0 = now_ms();
        with_store(|store| {
            let pairs = store.memo_hashes().map_err(|e| format!("hashes: {e}"))?;
            // u64 超出 JS 安全整数：哈希一律十进制字符串回传，
            // 桥侧 JSON 往返不丢精度（对账口径见 persist）。
            let mut map = serde_json::Map::with_capacity(pairs.len());
            for (id, h) in pairs {
                map.insert(id, Value::String(h.to_string()));
            }
            Ok(json!({ "hashes": Value::Object(map), "ms": now_ms() - t0 }))
        })
    }

    fn cmd_bench_import_zip(payload: &JsValue) -> Result<Value, String> {
        let t0 = now_ms();
        let v = js_sys::Reflect::get(payload, &JsValue::from_str("bytes"))
            .map_err(|_| "payload.bytes unreadable".to_string())?;
        let arr: js_sys::Uint8Array = v
            .dyn_into()
            .map_err(|_| "payload.bytes is not a Uint8Array".to_string())?;
        let bytes = arr.to_vec();
        with_store(|store| {
            // 活库闸：整库替换只许落在未建立的空库上
            // （判读口径与 migration_status 的
            // established 同式），防演练/误调用把生产
            // 活库整库换掉。拒绝时不读包、不动库。
            let stamp = store
                .get_meta("migration_stamp")
                .map_err(|e| format!("stamp: {e}"))?;
            let has_library = store
                .get_meta("has_library")
                .map_err(|e| format!("has_library: {e}"))?;
            let established =
                stamp.is_some() || has_library.as_deref() == Some("1");
            let memo_count = store.memo_count().map_err(|e| format!("count: {e}"))?;
            if !bench_import_allowed(established, memo_count) {
                return Err(format!(
                    "bench_import_zip refused: live library established \
                     (established={established}, memos={memo_count}); \
                     reset the drill OPFS pool first"
                ));
            }
            let (stats, mig) = store
                .import_backup_bytes(&bytes, false)
                .map_err(|e| format!("import: {e}"))?;
            Ok(json!({
                "memos": stats.memos,
                "attachments": stats.attachments,
                "mig_changes": mig.total_changes(),
                "ms": now_ms() - t0,
            }))
        })
    }

    pub async fn dispatch(cmd: &str, payload: &JsValue) -> Result<Value, String> {
        match cmd {
            "init" => cmd_init(payload).await,
            "migration_status" => with_store(|store| {
                let stamp = store
                    .get_meta("migration_stamp")
                    .map_err(|e| format!("stamp: {e}"))?;
                let has_library = store
                    .get_meta("has_library")
                    .map_err(|e| format!("has_library: {e}"))?;
                let epoch = store
                    .get_meta(LIBRARY_EPOCH_KEY)
                    .map_err(|e| format!("library_epoch: {e}"))?;
                // done 语义（阶段三）：迁移戳在位，或库已由
                // 导入/保存路径建立（has_library）——后者同
                // 为「迁移已无待办」状态，避免种子首存后次
                // 启把自有库再当存量迁一遍。
                // epoch_stale（口径恢复门）：库已建立而纪
                // 元非现行 = 恢复前旧库，done 照旧回报、
                // 由门面据 epoch_stale 强制重迁（见文件头
                // LIBRARY_EPOCH 注）。
                let established =
                    stamp.is_some() || has_library.as_deref() == Some("1");
                Ok(json!({
                    "done": established,
                    "stamp": stamp,
                    "has_library": has_library,
                    "epoch_stale": library_epoch_stale(
                        established,
                        epoch.as_deref(),
                    ),
                    // 存量纪元原值（观察期计数面 dualwatch
                    // 落账用；既有消费方不读此字段，加字段
                    // 不改变 done/epoch_stale 判读）。
                    "epoch": epoch,
                }))
            }),
            "memo_hashes" => cmd_memo_hashes(),
            "migrate" => cmd_migrate(payload),
            "load_all" => cmd_load_all(),
            "save_sync" => cmd_save_sync(payload),
            "save_memo" => cmd_save_memo(payload),
            "import_library" => cmd_import_library(payload),
            "save_manifest" => cmd_save_manifest(payload),
            "search" => cmd_search(payload),
            "bench_import_zip" => cmd_bench_import_zip(payload),
            "stats" => with_store(|store| {
                Ok(json!({
                    "memos": store.memo_count().map_err(|e| format!("count: {e}"))?,
                    "attachments": store
                        .attachment_count()
                        .map_err(|e| format!("att count: {e}"))?,
                    "normalize_version": store
                        .get_meta("normalize_version")
                        .map_err(|e| format!("nv: {e}"))?,
                }))
            }),
            other => Err(format!("unknown cmd {other}")),
        }
    }
}

#[cfg(test)]
mod caliber_epoch_tests {
    use super::*;
    use moment_core::{BackupFile, Memo};

    fn memo(id: &str, title: &str) -> Memo {
        serde_json::from_value(serde_json::json!({
            "id": id,
            "title": title,
            "createdAt": "2026-01-01T00:00:00.000Z",
            "updatedAt": "2026-01-01T00:00:00.000Z",
            "doc": [{ "type": "paragraph", "children": [{ "text": "x" }] }]
        }))
        .unwrap()
    }

    fn backup(memos: Vec<Memo>) -> BackupFile {
        BackupFile {
            version: 2,
            exported_at: None,
            memos,
            avatars: None,
            seed_demo_backfilled: false,
            seed_mix_appended: false,
            seed_studio_appended: false,
        }
    }

    /// status 判读入参复算（与 dispatch 的
    /// migration_status 同口径：established 与纪元值
    /// 都取自 meta 实读）。
    fn stale_of(store: &Store) -> bool {
        let stamp = store.get_meta("migration_stamp").unwrap();
        let has_library = store.get_meta("has_library").unwrap();
        let epoch = store.get_meta(LIBRARY_EPOCH_KEY).unwrap();
        let established = stamp.is_some() || has_library.as_deref() == Some("1");
        library_epoch_stale(established, epoch.as_deref())
    }

    #[test]
    fn epoch_predicate() {
        assert!(library_epoch_stale(true, None));
        assert!(library_epoch_stale(true, Some("0")));
        assert!(library_epoch_stale(true, Some("garbage")));
        assert!(!library_epoch_stale(true, Some(LIBRARY_EPOCH)));
        assert!(!library_epoch_stale(false, None));
        assert!(!library_epoch_stale(false, Some("0")));
    }

    /// bench 活库闸：未建立空库放行（演练正路）；已
    /// 建立（哪怕 0 篇）与未建立但有篇目（bench 已灌
    /// 入/残留）皆拒——负对照锁整库替换不落活库。
    #[test]
    fn bench_gate_predicate() {
        assert!(bench_import_allowed(false, 0));
        assert!(!bench_import_allowed(true, 0));
        assert!(!bench_import_allowed(true, 300));
        assert!(!bench_import_allowed(false, 1));
    }

    /// 夹具：旧戳 SQLite 库（窗口期迁移落盘形态：只有
    /// migration_stamp、无纪元，内容冻结在旧态）+ 其
    /// 后 IDB 续写的新态——门判旧 → 按 cmd_migrate 同
    /// 口径（replace + stamp/纪元同笔）重迁 → 读到的
    /// 必须是 IDB 侧新内容、纪元盖现行、再判不旧。
    #[test]
    fn stale_library_is_remigrated_from_idb() {
        let mut store = Store::open_in_memory().unwrap();
        let old_stamp =
            "{\"source\":\"idb\",\"memos\":1,\"hash\":\"111\",\"at\":1764000000000}";
        store
            .replace_library(
                &backup(vec![memo("m-old", "旧篇")]),
                None,
                &[("migration_stamp", old_stamp)],
            )
            .unwrap();
        assert!(stale_of(&store), "旧戳库必须判旧");
        // IDB 当前态：旧篇已改题 + 新增一篇（默认构建
        // 期 IDB 单写续写）。
        let idb_now = backup(vec![memo("m-old", "旧篇改"), memo("m-new", "新篇")]);
        let new_stamp =
            "{\"source\":\"idb\",\"memos\":2,\"hash\":\"222\",\"at\":1764600000000}";
        store
            .replace_library(
                &idb_now,
                None,
                &[
                    ("migration_stamp", new_stamp),
                    (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                ],
            )
            .unwrap();
        let memos_now = store.list_memos().unwrap();
        let titles: Vec<&str> = memos_now
            .iter()
            .map(|m| m.title.as_deref().unwrap_or(""))
            .collect();
        assert!(
            titles.contains(&"新篇"),
            "重迁后必须读到 IDB 新内容: {titles:?}"
        );
        assert!(
            titles.contains(&"旧篇改"),
            "IDB 侧改题必须生效: {titles:?}"
        );
        assert!(
            !titles.contains(&"旧篇"),
            "冻结旧态不得残留: {titles:?}"
        );
        assert!(!stale_of(&store), "重迁盖戳后不得再判旧");
    }

    /// 导入建立的库（无迁移戳、has_library=1、无纪
    /// 元）同判旧；全量收敛盖纪元后判不旧。
    #[test]
    fn import_established_library_stale_until_stamped() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .replace_library(&backup(vec![memo("m-imp", "导入篇")]), None, &[])
            .unwrap();
        store.set_meta("has_library", "1").unwrap();
        assert!(stale_of(&store));
        // cmd_save_sync 现行口径（F8）：纪元与
        // has_library 随 sync 同一事务落盘、一笔
        // 到位，不再有提交后补盖的两笔窗口。
        store
            .sync_library(
                &backup(vec![memo("m-imp", "导入篇")]),
                &[
                    ("has_library", "1"),
                    (LIBRARY_EPOCH_KEY, LIBRARY_EPOCH),
                ],
            )
            .unwrap();
        assert!(!stale_of(&store));
    }

    /// 全新库（什么都没有）不判旧。
    #[test]
    fn fresh_store_not_stale() {
        let store = Store::open_in_memory().unwrap();
        assert!(!stale_of(&store));
    }
}

/// RPC 入口（worker.js 分发）：payload 为 JS 对象
/// （字段随 cmd 而定），返回 JSON 值；错误以字符串拒。
#[wasm_bindgen]
pub async fn rpc(cmd: String, payload: JsValue) -> Result<JsValue, JsValue> {
    #[cfg(all(target_family = "wasm", target_os = "unknown"))]
    {
        match imp::dispatch(&cmd, &payload).await {
            Ok(v) => Ok(serde_json::to_string(&v)
                .map(|s| JsValue::from_str(&s))
                .unwrap_or_else(|_| JsValue::from_str("{}"))),
            Err(e) => Err(JsValue::from_str(&e)),
        }
    }
    #[cfg(not(all(target_family = "wasm", target_os = "unknown")))]
    {
        let _ = (cmd, payload);
        Err(JsValue::from_str("storage worker is wasm-only"))
    }
}

#[cfg(test)]
mod install_status_tests {
    use super::install_status;

    #[test]
    fn install_status_lock_names() {
        // 真锁冲突双引擎名 → occupied。
        assert_eq!(install_status("handle", "NoModificationAllowedError"), "occupied");
        assert_eq!(install_status("handle", "InvalidStateError"), "occupied");
        // 负对照：handle 步非锁名 = 本上下文不可用，不误报占用。
        assert_eq!(install_status("handle", "NotSupportedError"), "unavailable");
        assert_eq!(install_status("handle", "SecurityError"), "unavailable");
        assert_eq!(install_status("handle", ""), "unavailable");
        // 非 handle 步即使同名也不判占用。
        assert_eq!(install_status("directory", "InvalidStateError"), "unavailable");
    }
}
