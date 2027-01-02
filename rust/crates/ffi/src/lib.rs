//! Moment 原生 FFI 缝（UniFFI）：Swift/Kotlin 侧只经本层
//! 调用 Rust Core 与存储层。边界纪律：
//! - 备忘数据一律以 JSON 字符串过界（格式事实源在
//!   moment-core 模型，绑定层不另立模型、不做字段映射）；
//! - 其余只过标量（计数、哈希、路径、查询词）；
//! - 错误统一收敛为 FfiError 的 message 文本。

use std::path::Path;
use std::sync::{Arc, Mutex};

use moment_core::model::Node;
use moment_core::Memo;
use moment_storage::Store;

uniffi::setup_scaffolding!();

#[derive(Debug, uniffi::Error)]
pub enum FfiError {
    Store { message: String },
    Json { message: String },
}

impl std::fmt::Display for FfiError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            FfiError::Store { message } => write!(f, "store: {message}"),
            FfiError::Json { message } => write!(f, "json: {message}"),
        }
    }
}

impl std::error::Error for FfiError {}

impl From<moment_storage::StoreError> for FfiError {
    fn from(e: moment_storage::StoreError) -> Self {
        FfiError::Store {
            message: e.to_string(),
        }
    }
}

impl From<serde_json::Error> for FfiError {
    fn from(e: serde_json::Error) -> Self {
        FfiError::Json {
            message: e.to_string(),
        }
    }
}

/// MD 资产包 zip 读入 + core 计划解析（线 AM
/// 两段共用：plan 只读计数、commit 重解析落库，
/// 确认面与落库同源不漂移）。
fn read_md_import_plan(
    zip_path: &str,
) -> Result<moment_core::MdImportPlan, FfiError> {
    let bytes = std::fs::read(zip_path).map_err(|e| {
        FfiError::Store {
            message: e.to_string(),
        }
    })?;
    let name = Path::new(zip_path)
        .file_name()
        .map(|n| n.to_string_lossy().to_string())
        .unwrap_or_else(|| "bundle.zip".to_string());
    moment_core::parse_md_import_files(vec![
        moment_core::MdImportFile {
            path: name,
            bytes,
        },
    ])
    .map_err(|message| FfiError::Store { message })
}

/// 原生侧的库句柄：内部持有一份打开的 Store（互斥保护，
/// UniFFI 对象本身是 Send+Sync 要求）。
#[derive(uniffi::Object)]
pub struct MomentLibrary {
    store: Mutex<Store>,
}

impl MomentLibrary {
    /// 存储锁单点（audit_perf_data_20261130 K-3）：
    /// 任一 FFI 调用在持锁期 panic 即毒化 Mutex，
    /// 旧形态各调用点 expect/unwrap 混用——毒化后
    /// 其后每次 FFI 调用跟着 panic，数据层整场死
    /// 亡至进程重启。改毒化恢复：取回内部 Store
    /// 继续服务（rusqlite 事务由其 guard 的 drop
    /// 回滚、Store 本体无半态不变量，恢复安全；
    /// 与本仓「降级不死」口径一致）。本 impl 块
    /// 不带 uniffi::export、不入导出面与 checksum。
    fn lock_store(&self) -> std::sync::MutexGuard<'_, Store> {
        match self.store.lock() {
            Ok(guard) => guard,
            Err(poisoned) => {
                eprintln!(
                    "moment-ffi: store mutex poisoned, recovering"
                );
                poisoned.into_inner()
            }
        }
    }
}

#[uniffi::export]
impl MomentLibrary {
    /// 在 path（.sqlite3 文件路径）打开或新建库。
    #[uniffi::constructor]
    pub fn open(path: String) -> Result<Arc<Self>, FfiError> {
        let mut store = Store::open(Path::new(&path))?;
        // 开库整库重归一（C3-4）：与 Web Worker cmd_init
        // 共用 storage 单点降级形——戳过期时逐篇归一/
        // 隔离并升戳，失败不阻断开库。报告落库内 meta
        // （既有 get_meta 面，Swift 开库后读回记 Diag；
        // 不新增导出面、checksum 不动）。报告写失败只
        // eprintln，不反转开库成败。
        let report = store.renormalize_on_open();
        if let Some(err) = &report.error {
            eprintln!("moment-ffi: renormalize on open failed, startup continues: {err}");
        }
        if let Err(e) = store.set_meta("renormalize_last_report", &report.to_line()) {
            eprintln!("moment-ffi: renormalize report meta write failed: {e}");
        }
        Ok(Arc::new(Self {
            store: Mutex::new(store),
        }))
    }

    /// 只读打开既有库（自救 S4）：SQLite READ_ONLY
    /// 方式，不建表、不写盘；库不存在、WAL 未收尾
    /// 或非 Moment 库时报错——Swift 门面据此回退副
    /// 本模式。句柄的写方法在 SQLite 层即失败，门
    /// 面另设拒写层给用户可读告知。
    #[uniffi::constructor]
    pub fn open_readonly(path: String) -> Result<Arc<Self>, FfiError> {
        let store = Store::open_readonly(Path::new(&path))?;
        Ok(Arc::new(Self {
            store: Mutex::new(store),
        }))
    }

    pub fn memo_count(&self) -> Result<u64, FfiError> {
        let store = self.lock_store();
        Ok(store.memo_count()? as u64)
    }

    /// 全库备忘（逐篇容错）：包装形
    /// `{"memos":[...],"quarantined":n}`——memos 为 core
    /// 模型序列化数组（与 Web 版备份/存量同一格式）；
    /// quarantined 为本次发现的损坏篇数，其原文已由
    /// storage 隔离进 meta `quarantine_json`（导出备
    /// 份时随包附出）。签名不变，Swift 侧双形兼容解析。
    pub fn list_memos_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        let (memos, quarantined) = store.list_memos_tolerant()?;
        Ok(serde_json::json!({
            "memos": memos,
            "quarantined": quarantined,
        })
        .to_string())
    }

    /// 写入一篇备忘（JSON 为 core 模型形，须已归一——原生
    /// 写入方自产规范形；存量旧形走导入通道归一）。
    pub fn upsert_memo_json(&self, json: String) -> Result<(), FfiError> {
        let memo: Memo = serde_json::from_str(&json)?;
        let mut store = self.lock_store();
        store.upsert_memo(&memo)?;
        Ok(())
    }

    /// 删除一篇备忘（定删唯一漏斗）：storage 在同
    /// 一事务内删行并回收孤儿附件（fix_orphan_
    /// attachment_gc）。返回回收统计行（import 统
    /// 计行同形，Swift 按键扫描）：`reclaimed=N
    /// bytes=B skipped=S ids=a,b,c`——ids 为回收的
    /// 附件 id 逗号表（空时为空串），Swift 据此清
    /// 派生缩略图并记 Diag 账；skipped=1 表示引用
    /// 扫描未成、本次零回收（删除本身已落定）。
    pub fn remove_memo(&self, id: String) -> Result<String, FfiError> {
        let mut store = self.lock_store();
        let stats = store.remove_memo(&id)?;
        Ok(format!(
            "reclaimed={} bytes={} skipped={} ids={}",
            stats.ids.len(),
            stats.bytes,
            if stats.skipped { 1 } else { 0 },
            stats.ids.join(",")
        ))
    }

    /// 孤儿兜底扫（feat_orphan_reclamation）：
    /// 与 remove_memo 同一回收子程的独立入口——
    /// 不删任何备忘，只回收已失引用的附件字节/
    /// 清单条目与死篇头像条目（编辑内删块/换图
    /// 等不经定删漏斗的路径靠它收口，端侧在启
    /// 动后调度）。返回统计行与 remove_memo 同
    /// 形并尾加 avatars/avbytes/avskip 三键（死
    /// 篇头像摘除数/字节/头像面跳过旗）。
    pub fn reclaim_orphans(&self) -> Result<String, FfiError> {
        let mut store = self.lock_store();
        let stats = store.reclaim_orphans()?;
        Ok(format!(
            "reclaimed={} bytes={} skipped={} ids={} \
             avatars={} avbytes={} avskip={}",
            stats.ids.len(),
            stats.bytes,
            if stats.skipped { 1 } else { 0 },
            stats.ids.join(","),
            stats.avatars,
            stats.avatar_bytes,
            if stats.avatars_skipped { 1 } else { 0 }
        ))
    }

    /// 单个附件原始字节（图片块渲染）；不存在返回空 vec。
    pub fn attachment_data(&self, id: String) -> Result<Vec<u8>, FfiError> {
        let store = self.lock_store();
        Ok(store.attachment_data(&id)?.unwrap_or_default())
    }

    /// 写入/覆盖一个附件（添加图片/文件入口）。name
    /// 为真实文件名（选图器/文件导入给出），非空时同
    /// 步登记进附件清单——清单是文件名的唯一真值源，
    /// 图片页标题按此查名；空串 = 无名不登记。
    pub fn put_attachment(
        &self,
        id: String,
        data: Vec<u8>,
        name: String,
    ) -> Result<(), FfiError> {
        let store = self.lock_store();
        store.put_attachment(&id, &data, Some(name.as_str()))?;
        Ok(())
    }

    /// 附件入店漏斗（ios_sync 双端同规，策略单
    /// 源 core::attach）：无单文件门 → 内
    /// 容去重（同 hash/size/name/type 回读复核复
    /// 用既有 fid）→ 新存 + manifest 登记指纹。
    /// 原生新增入口恒经本口；put_attachment 直写
    /// 面保留给导入/种子既有 fid 落位。返回结局
    /// 行：`new:<fid>` / `reused:<fid>` /
    /// `storage_full`（介质满、库零改动，Swift
    /// 据此投 attach.storage_full 用户面）。
    pub fn store_attachment(
        &self,
        new_id: String,
        data: Vec<u8>,
        name: String,
        mime: String,
    ) -> Result<String, FfiError> {
        use moment_storage::StoreAttachmentOutcome;
        let store = self.lock_store();
        Ok(
            match store.store_attachment(
                &new_id, &data, &name, &mime,
            )? {
                StoreAttachmentOutcome::New(fid) => {
                    format!("new:{fid}")
                }
                StoreAttachmentOutcome::Reused(fid) => {
                    format!("reused:{fid}")
                }
                StoreAttachmentOutcome::StorageFull => {
                    "storage_full".to_string()
                }
            },
        )
    }

    /// 文件流式入店（任务36 真流式）：源文件
    /// 分块读入 spool+增量指纹+去重双流复核+
    /// zeroblob 增量写，不整文件驻留。结局行
    /// 与 store_attachment 同形。文件选择器
    /// 入口恒经本口（安全域内调用）。
    pub fn store_attachment_file(
        &self,
        new_id: String,
        path: String,
        name: String,
        mime: String,
    ) -> Result<String, FfiError> {
        use moment_storage::StoreAttachmentOutcome;
        let mut file = std::fs::File::open(&path)
            .map_err(|e| FfiError::Store {
                message: e.to_string(),
            })?;
        let store = self.lock_store();
        Ok(
            match store.store_attachment_stream(
                &new_id, &mut file, &name, &mime,
            )? {
                StoreAttachmentOutcome::New(fid) => {
                    format!("new:{fid}")
                }
                StoreAttachmentOutcome::Reused(fid) => {
                    format!("reused:{fid}")
                }
                StoreAttachmentOutcome::StorageFull => {
                    "storage_full".to_string()
                }
            },
        )
    }

    /// MD 资产包导入计划（线 AM）：只解析 zip 出
    /// 确认计数 JSON `{documents:[{title, sourceName,
    /// images, missing}], assets, missingRefs,
    /// warnings}`，不落库。解析拒绝（无 MD 文档 /
    /// 路径穿越 / 重复路径 / 非 UTF-8）回 Store
    /// 错误、message 为 core 拒绝因。
    pub fn md_import_plan_zip_json(
        &self,
        zip_path: String,
    ) -> Result<String, FfiError> {
        let plan = read_md_import_plan(&zip_path)?;
        let documents: Vec<serde_json::Value> = plan
            .documents
            .iter()
            .map(|d| {
                serde_json::json!({
                    "title": d.title,
                    "sourceName": d.source_name,
                    "images": d.image_count,
                    "missing": d.missing_count,
                })
            })
            .collect();
        Ok(serde_json::json!({
            "documents": documents,
            "assets": plan.assets.len(),
            "missingRefs": plan.missing_refs,
            "warnings": plan.warnings,
        })
        .to_string())
    }

    /// MD 资产包导入落库（线 AM）：重解析 zip →
    /// 逐资产经入店漏斗去重入店 → 改写临时
    /// fileId → 逐篇 upsert 新增笔记（永不替换/
    /// 合并整库）。资产入店存储不足整笔中止、不
    /// 建篇（已入店资产成孤儿待回收扫）。回统计
    /// 行 `notes=N images=M missing=K assets=A`。
    pub fn import_md_bundle_zip(
        &self,
        zip_path: String,
        now_ms: i64,
    ) -> Result<String, FfiError> {
        use moment_storage::StoreAttachmentOutcome;
        let plan = read_md_import_plan(&zip_path)?;
        let ts = moment_core::Timestamp::from_millis(now_ms)
            .ok_or_else(|| FfiError::Store {
                message: "invalid timestamp".to_string(),
            })?;
        let store = self.lock_store();
        let mut map: std::collections::HashMap<String, String> =
            std::collections::HashMap::new();
        for (idx, asset) in plan.assets.iter().enumerate() {
            let new_id = format!("att-md-{now_ms}-{idx}");
            let fid = match store.store_attachment(
                &new_id,
                &asset.bytes,
                &asset.name,
                &asset.mime,
            )? {
                StoreAttachmentOutcome::New(fid)
                | StoreAttachmentOutcome::Reused(fid) => fid,
                StoreAttachmentOutcome::StorageFull => {
                    return Err(FfiError::Store {
                        message: "storage full: md import"
                            .to_string(),
                    });
                }
            };
            map.insert(asset.temp_id.clone(), fid);
        }
        let mut store = store;
        let mut missing_total = 0usize;
        for (idx, doc) in plan.documents.iter().enumerate() {
            missing_total += doc.missing_count;
            let mut nodes = doc.doc.clone();
            moment_core::rewrite_md_import_file_ids(
                &mut nodes,
                &map,
            );
            let hash = moment_core::fnv1a_64(
                doc.title.as_bytes(),
            );
            let memo = Memo {
                id: moment_core::Id(format!(
                    "m-md-{now_ms}-{idx}-{:08x}",
                    (hash & 0xffff_ffff) as u32
                )),
                title: if doc.title.trim().is_empty() {
                    None
                } else {
                    Some(doc.title.clone())
                },
                pinned: None,
                locked: None,
                created_at: ts.clone(),
                updated_at: ts.clone(),
                doc: nodes,
                layout: None,
                deleted_at: None,
                bg_color: None,
                bg_image: None,
            };
            store.upsert_memo(&memo)?;
        }
        Ok(format!(
            "notes={} images={} missing={} assets={}",
            plan.documents.len(),
            plan.documents
                .iter()
                .map(|d| d.image_count)
                .sum::<usize>(),
            missing_total,
            plan.assets.len()
        ))
    }

    /// 附件流式落文件（分享/导出回读面）：
    /// blob 增量写出，不整份驻留。附件不存在
    /// 回 false 且不建文件。
    pub fn attachment_to_file(
        &self,
        id: String,
        path: String,
    ) -> Result<bool, FfiError> {
        let store = self.lock_store();
        // 先探存在再建文件，缺失不留空文件尾巴。
        if store.attachment_sizes()?.get(&id).is_none() {
            return Ok(false);
        }
        let mut file =
            std::fs::File::create(&path).map_err(|e| {
                FfiError::Store {
                    message: e.to_string(),
                }
            })?;
        let ok = store.attachment_copy_to(&id, &mut file)?;
        use std::io::Write as _;
        file.flush().map_err(|e| FfiError::Store {
            message: e.to_string(),
        })?;
        Ok(ok)
    }

    /// 附件清单文件名表（fid → name）的 JSON 对象：
    /// 图片页标题等查名入口（Web 清单口径）。
    pub fn attachment_names_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        Ok(serde_json::to_string(&store.attachment_names()?)?)
    }

    /// 附件清单 MIME 表（fid → type）的 JSON 对象：
    /// 条目 type 非空才入表。判图清单优先（Web
    /// att_file_is_image_raw）：type 在位时 image/
    /// 开头即图、非图否决，缺失才回落扩展名判定。
    pub fn attachment_types_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        Ok(serde_json::to_string(&store.attachment_types()?)?)
    }

    /// 单篇备忘头像的原始字节（头像值字符串的 UTF-8 字节，
    /// 现行为 data URL，与备份 ZIP 的 avatars 通道同口径）；
    /// 无头像返回空 vec。
    pub fn avatar_data(&self, memo_id: String) -> Result<Vec<u8>, FfiError> {
        let store = self.lock_store();
        Ok(store.get_avatar(&memo_id)?.unwrap_or_default())
    }

    /// 写入/覆盖单篇备忘头像；空 vec = 删除该篇头像。
    pub fn set_avatar(&self, memo_id: String, data: Vec<u8>) -> Result<(), FfiError> {
        let mut store = self.lock_store();
        if data.is_empty() {
            store.set_avatar(&memo_id, None)?;
        } else {
            store.set_avatar(&memo_id, Some(data))?;
        }
        Ok(())
    }

    /// 全部附件 id 的 JSON 数组。
    pub fn attachment_ids_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        Ok(serde_json::to_string(&store.attachment_ids()?)?)
    }

    /// 全部附件实占字节的 JSON 对象（fid → 字节数）：
    /// 回收页容量感知的体积源，只读 length 不取字节
    /// 本体（impl_recycle_autopurge）。
    pub fn attachment_sizes_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        Ok(serde_json::to_string(&store.attachment_sizes()?)?)
    }

    /// 全部备忘内容载荷字节的 JSON 对象（id → 字
    /// 节数）：回收页占用的内容面体积源——只计实
    /// 际内容载荷（口径在 core
    /// Memo::content_payload_bytes：文本/卡片载
    /// 荷，结构包装与附件引用不计、空篇恰为
    /// 0），与 attachment_sizes_json 的附件面合
    /// 成总占用（fix_recycle_footprint_content）。
    pub fn memo_content_sizes_json(&self) -> Result<String, FfiError> {
        let store = self.lock_store();
        Ok(serde_json::to_string(&store.memo_content_sizes()?)?)
    }

    /// 中文子串检索（FTS5 trigram，短词回退 LIKE），返回
    /// 命中备忘 id 的 JSON 数组。
    pub fn search_ids_json(&self, query: String) -> Result<String, FfiError> {
        let store = self.lock_store();
        let ids = store.search(&query)?;
        Ok(serde_json::to_string(&ids)?)
    }

    /// 只校验备份 ZIP（走 core 迁移通道全量解析校验，
    /// 不落库），返回统计行 `memos=N attachments=M
    /// expanded=B`（expanded = 解压字节总量计账，只记
    /// 不拦）。导入确认流程先校验、后确认、再导入的口
    /// 径需要它。解析走文件流式读 + 计数 sink：整包不
    /// 驻留、附件边解边计数即弃（fix_backup_zip_cap
    /// §六），桥快照回读计数同走本面（自产专用面已随
    /// 无体积门裁定整组退役）。
    pub fn validate_backup(&self, zip_path: String) -> Result<String, FfiError> {
        let file = std::fs::File::open(&zip_path).map_err(|e| {
            FfiError::Store { message: e.to_string() }
        })?;
        let mut sink = moment_core::CountingSink::default();
        let (pkg, _mig) = moment_core::read_backup_zip_migrated_from(
            std::io::BufReader::new(file),
            &mut sink,
        )
        .map_err(|e| FfiError::Store {
            message: e.to_string(),
        })?;
        // 覆盖门与导入同口径（B-2）：声明附件缺条目的
        // 包在校验段即拒，确认流程不会放行一个导入必
        // 失败的包。
        pkg.require_complete().map_err(|e| FfiError::Store {
            message: e.to_string(),
        })?;
        Ok(format!(
            "memos={} attachments={} expanded={}",
            pkg.backup.memos.len(),
            pkg.attachments.len(),
            pkg.stats.expanded_bytes
        ))
    }

    /// 导入备份 ZIP（整包校验后单事务替换），返回统计行
    /// `memos=N attachments=M expanded=B`。
    pub fn import_backup(&self, zip_path: String) -> Result<String, FfiError> {
        let mut store = self.lock_store();
        let (stats, mig) = store.import_backup(Path::new(&zip_path))?;
        // 迁移回执并入结果串（audit_perf_data
        // C-5）：mig_changes = 迁移通道总改动数，
        // mig_dropped = 被剔除条目数（gallery 无
        // 效条目 + manifest 无效条目）——旧形态迁
        // 移统计在 storage 层被弃、导入方对剔除
        // 恒无感。Swift parseStats 按键扫描、未
        // 知键自忽略，新键不扰既有消费。
        let dropped =
            mig.gallery_items_dropped + mig.manifest_entries_dropped;
        Ok(format!(
            "memos={} attachments={} expanded={} mig_changes={} mig_dropped={}",
            stats.memos,
            stats.attachments,
            stats.expanded_bytes,
            mig.total_changes(),
            dropped
        ))
    }

    /// 合并导入预览（P-05）：流式解析校验备份 ZIP
    /// 并与现库分类对账，返回 MergePreview 的 JSON
    /// （新增篇/相同计数/冲突逐篇含副本 id 与标题/
    /// 附件三分类）。只读不落库；计划挂 store 待决
    /// 面，须经 apply_merge_backup 落库或
    /// cancel_merge_backup 取消。copy_title_suffix
    /// 为副本标题的本地化来源标记（如「（来自备
    /// 份）」），由调用方按当前语言传入。
    pub fn preview_merge_backup(
        &self,
        zip_path: String,
        copy_title_suffix: String,
    ) -> Result<String, FfiError> {
        let mut store = self.lock_store();
        let (preview, _mig) =
            store.preview_merge_backup(Path::new(&zip_path), &copy_title_suffix)?;
        Ok(serde_json::to_string(&preview)?)
    }

    /// 落库待决合并计划（单事务），返回统计行
    /// `added= identical= copies= already=
    /// atts_added= atts_dup= atts_conflict=
    /// mig_changes= mig_dropped=`（键义与
    /// import_backup 的 mig 并入口径一致）。
    pub fn apply_merge_backup(&self) -> Result<String, FfiError> {
        let mut store = self.lock_store();
        let (stats, mig) = store.apply_merge_backup()?;
        let dropped =
            mig.gallery_items_dropped + mig.manifest_entries_dropped;
        Ok(format!(
            "added={} identical={} copies={} already={} atts_added={} atts_dup={} atts_conflict={} mig_changes={} mig_dropped={}",
            stats.added,
            stats.identical,
            stats.copies,
            stats.already_merged,
            stats.attachments_added,
            stats.attachments_duplicate,
            stats.attachments_conflicting,
            mig.total_changes(),
            dropped
        ))
    }

    /// 取消待决合并计划：暂存回收、活库零触碰；
    /// 无待决计划时为空操作。
    pub fn cancel_merge_backup(&self) -> Result<(), FfiError> {
        let mut store = self.lock_store();
        store.cancel_merge_backup();
        Ok(())
    }

    /// 导出备份 ZIP 到 zip_path（与 Web 版同格式互通）。
    pub fn export_backup(&self, zip_path: String) -> Result<(), FfiError> {
        let store = self.lock_store();
        store.export_backup(Path::new(&zip_path))?;
        Ok(())
    }

    /// 全库聚合哈希（逐篇 FNV-1a 串联，跨端对账口径）。
    pub fn library_hash(&self) -> Result<u64, FfiError> {
        let store = self.lock_store();
        Ok(store.library_hash()?)
    }

    /// 库内 meta 读（storage.get_meta 的逐字透传）：
    /// 与库同生共死的状态面——种子生命周期标记
    /// （fix_demo_backfill_after_import）自此只存库
    /// 内 meta，判定经本方法读，不再读设备级偏好
    /// 存储（旧 UserDefaults 标记仅作收编来源）。
    pub fn get_meta(&self, key: String) -> Result<Option<String>, FfiError> {
        let store = self.lock_store();
        Ok(store.get_meta(&key)?)
    }

    /// 库内 meta 写（storage.set_meta 的逐字透传）。
    pub fn set_meta(&self, key: String, value: String) -> Result<(), FfiError> {
        let mut store = self.lock_store();
        store.set_meta(&key, &value)?;
        Ok(())
    }

    /// 库内 meta 删（storage.remove_meta 的逐字透
    /// 传）：欠账旗的清除面。
    pub fn remove_meta(&self, key: String) -> Result<(), FfiError> {
        let mut store = self.lock_store();
        store.remove_meta(&key)?;
        Ok(())
    }
}

/// md 源段落分类（core::md 单点口径，与 Web 预览门控同一
/// 判据）：返回分类标识字符串——none（不转预览）/ code /
/// rich / callout / list / table / heading / quote /
/// divider，供原生编辑器决定段落是否进 md 预览。
#[uniffi::export]
pub fn md_classify(text: String) -> String {
    match moment_core::md::md_classify(&text) {
        None => "none",
        Some(moment_core::md::MdKind::Code { .. }) => "code",
        Some(moment_core::md::MdKind::Rich(_)) => {
            // 公式段回车续行、空行提交（2026-12-08
            // 改判，双端同规）：含公式语法归 formula，
            // 原生 mdEnterRoute 与代码同走分界。
            if moment_core::has_math_syntax(&text) {
                "formula"
            } else {
                "rich"
            }
        }
        Some(moment_core::md::MdKind::Callout { .. }) => "callout",
        Some(moment_core::md::MdKind::List { .. }) => "list",
        Some(moment_core::md::MdKind::Table { .. }) => "table",
        Some(moment_core::md::MdKind::Heading { .. }) => "heading",
        Some(moment_core::md::MdKind::Quote(_)) => "quote",
        Some(moment_core::md::MdKind::Divider) => "divider",
    }
    .to_string()
}

/// 该 md 源文本是否渲染成块级预览（而非行内预览）：
/// 解析后不止一个块，或唯一的块不是普通段落。
#[uniffi::export]
pub fn md_is_block_preview(text: String) -> bool {
    moment_core::md::md_is_block_preview(&text)
}

/// md 源文本的完整解析树 JSON（core::md 的 MdBlock /
/// InlineSeg 序列化形，serde 外部标签枚举表示），供原生
/// 侧解码后以原生组件渲染预览。序列化失败回 "[]"。
/// InlineSeg 的 Math 段除 tex/display 外带 start/end 源
/// 区间：字符偏移、相对 text 全文、半开 [start, end)、
/// 含双侧定界符（切片逐字 = 定界符 + tex + 定界符）；
/// 原生侧据此为行内/display 公式挂点按面，点之落 TeX
/// 源区间（start + 定界符长）进编辑态。
#[uniffi::export]
pub fn md_parse_json(text: String) -> String {
    let blocks = moment_core::md::parse_md_document(&text);
    serde_json::to_string(&blocks).unwrap_or_else(|_| "[]".to_string())
}

/// 行内标记跨度 JSON（线 I3 文法单源）：core
/// mark_grammar 跨度列（kind/start/end/inner_start/
/// inner_end/depth/href/label，字符偏移），物化/
/// 涂装/骨架弱化/导出剥定界共读，整替原生
/// inlineMarkSpans 第二份文法。序列化失败回 "[]"。
#[uniffi::export]
pub fn inline_mark_spans_json(text: String) -> String {
    let spans = moment_core::inline_mark_spans(&text);
    serde_json::to_string(&spans).unwrap_or_else(|_| "[]".to_string())
}

/// 标记 children JSON（线 I3）：字面 MD 正文经
/// core marked_children 落带标记 children 节点列，
/// 升格正文标记不丢（整替 stripDelims 剥定界）。
/// highlight_field=true 时 == 落 highlight 键
/// （iOS children 已有位；Web 字段归 I1）。
#[uniffi::export]
pub fn marked_children_json(text: String, highlight_field: bool) -> String {
    let kids = moment_core::marked_children(&text, highlight_field);
    serde_json::to_string(&kids).unwrap_or_else(|_| "[]".to_string())
}

/// 链接协议白名单（C-30 单源直出）：Web 渲染层对每个
/// href 过 moment_core::safe_http_url（blocks.rs 六处消费），
/// 原生长按/点按链接此前直接交 UIApplication.open——协议
/// 面两端不等价（javascript:/data:/file: 在 Web 被置空、
/// 在 iOS 仍进 open）。本函数把同一判定原样过界，原生
/// 点按前先过此门、空串即不打开：规则单源，不另写第二份。
#[uniffi::export]
pub fn safe_http_url(url: String) -> String {
    moment_core::safe_http_url(&url)
}

/// 公式内容启发式单源直出（重构 C1）：core
/// `looks_like_math_expression` 为唯一实现——Web 渲染
/// 门控与摘要剥除直接消费 core，原生首页摘要剥除
/// （MomentHomeDerive.stripLooksLikeMath）此前是第三
/// 份同规移植（Unicode 字母类与字素切分口径与 Rust
/// 有细差），现改经本函数消费，规则只此一份。
#[uniffi::export]
pub fn looks_like_math_expression(expr: String) -> bool {
    moment_core::looks_like_math_expression(&expr)
}

/// 三替身判定单源直出（core::substitute）：段首
/// run-in 与键值 chip，iOS 呈现消费同一规则。
#[uniffi::export]
pub fn is_runin_lead_text(lead: String, next: String) -> bool {
    moment_core::substitute::is_runin_lead_text(&lead, &next)
}

#[uniffi::export]
pub fn is_kv_chip(text: String) -> bool {
    moment_core::substitute::is_kv_chip(&text)
}

/// 斜杠规格表单源直出（重构 C1）：core `SLASH_SPECS`
/// 逐项序列化为 JSON 数组（字段 act/oid/ty/titleKey/
/// subKey/shortcut/group/kw/py/kind/sourceShape/
/// sourcePrefix/sourceSuffix/seedKey，项序即面板默认
/// 序）。Web 直接消费 core 表，原生 SlashCmds.all 解
/// 码本 JSON 派生（图标名平台映射留在原生侧）。序列
/// 化失败回 "[]"（消费方据此走空表兜底并记 Diag）。
#[uniffi::export]
pub fn slash_specs_json() -> String {
    let rows: Vec<serde_json::Value> = moment_core::SLASH_SPECS
        .iter()
        .zip(moment_core::SLASH_SOURCE_SPECS)
        .map(|(s, src)| {
            serde_json::json!({
                "act": s.act,
                "oid": s.oid,
                "ty": s.ty,
                "titleKey": s.title_key,
                "subKey": s.sub_key,
                "shortcut": s.shortcut,
                "group": s.group,
                "kw": s.kw,
                "py": s.py,
                "kind": src.kind,
                "sourceShape": src.source_shape,
                "sourcePrefix": src.source_prefix,
                "sourceSuffix": src.source_suffix,
                "seedKey": src.seed_key,
            })
        })
        .collect();
    serde_json::to_string(&rows).unwrap_or_else(|_| "[]".to_string())
}

/// 回收定删裁定单源直出（Phase 4 消融批）：core
/// `recycle::commit_verdict` 为唯一实现——Web 直调
/// core，原生 PendingDeletionCore.commitVerdict 改经
/// 本函数消费。返回 "commit" / "absent" / "stale"。
#[uniffi::export]
pub fn recycle_commit_verdict(registered_at: Option<i64>, armed_at: i64) -> String {
    match moment_core::recycle::commit_verdict(registered_at, armed_at) {
        moment_core::recycle::CommitVerdict::Commit => "commit",
        moment_core::recycle::CommitVerdict::Absent => "absent",
        moment_core::recycle::CommitVerdict::Stale => "stale",
    }
    .to_string()
}

/// 回收最近一篇单源直出（Phase 4 消融批）：core
/// `recycle::latest_id_marks` 为唯一实现。ids/ats 为
/// 标记集的平行数组（同长、同序对应），返回最近一
/// 篇 id（空集 None）；同值取 id 升序首。
#[uniffi::export]
pub fn recycle_latest_id(ids: Vec<String>, ats: Vec<i64>) -> Option<String> {
    let marks: Vec<(String, i64)> = ids.into_iter().zip(ats).collect();
    moment_core::recycle::latest_id_marks(&marks)
}

/// 回收登记序单源直出（Phase 4 消融批）：core
/// `recycle::registration_order_marks` 为唯一实现。
/// ids/ats 为标记集平行数组，返回登记序（atMs 升
/// 序、同值 id 升序）的 JSON 数组 `[[id, atMs], …]`
/// （保重复 id 的逐条时刻，不经 id 回查丢形）；序列
/// 化失败回 "[]"。
#[uniffi::export]
pub fn recycle_registration_order(ids: Vec<String>, ats: Vec<i64>) -> String {
    let marks: Vec<(String, i64)> = ids.into_iter().zip(ats).collect();
    let rows: Vec<serde_json::Value> =
        moment_core::recycle::registration_order_marks(&marks)
            .into_iter()
            .map(|(id, at)| serde_json::json!([id, at]))
            .collect();
    serde_json::to_string(&rows).unwrap_or_else(|_| "[]".to_string())
}

/// 回收自动清理计划单源直出（Phase 4 消融批）：core
/// `recycle::autopurge_plan` 为唯一实现（阈值 30 天
/// 严格大于、开关关为空、计划序 = 登记序）。ids/ats
/// 为标记集平行数组，返回到期 id 数组（登记序）。
#[uniffi::export]
pub fn recycle_autopurge_plan(
    enabled: bool,
    ids: Vec<String>,
    ats: Vec<i64>,
    now_ms: i64,
) -> Vec<String> {
    let marks: Vec<(String, i64)> = ids.into_iter().zip(ats).collect();
    moment_core::recycle::autopurge_plan(&marks, enabled, now_ms)
        .into_iter()
        .map(|(id, _)| id)
        .collect()
}

/// HTML 文本转义单源直出（Phase 3 A1）：core
/// escape_text 为唯一实现——Web 直消费 core，原生
/// ExportEsc.text 副本退役改经本函数。
#[uniffi::export]
pub fn escape_text(text: String) -> String {
    moment_core::escape_text(&text)
}

/// HTML 属性转义单源直出（Phase 3 A1）：core
/// escape_attr 为唯一实现，原生 ExportEsc.attr
/// 副本退役改经本函数。
#[uniffi::export]
pub fn escape_attr(text: String) -> String {
    moment_core::escape_attr(&text)
}

/// 图片 src 白名单单源直出（Phase 3 A1）：core
/// safe_image_url 为唯一实现，原生
/// ExportURLGuard.safeImage / MemoItem.safeCoverURL
/// 双副本退役改经本函数（空串 = 不放行）。口径取
/// core ASCII base64 字符集，堵 Unicode 字母放行。
#[uniffi::export]
pub fn safe_image_url(url: String) -> String {
    moment_core::safe_image_url(&url)
}

/// ==高亮== 切分单源直出（Phase 3 A1）：core
/// split_highlight 逐段序列化为 JSON 数组
/// [{"highlight":bool,"text":string}]，未闭合 ==
/// 原样保留在非高亮段。原生 splitHighlight 移植
/// 退役改解码本 JSON。序列化失败回 "[]"。
#[uniffi::export]
pub fn split_highlight_json(text: String) -> String {
    let rows: Vec<serde_json::Value> =
        moment_core::split_highlight(&text)
            .into_iter()
            .map(|(hi, seg)| {
                serde_json::json!({
                    "highlight": hi,
                    "text": seg,
                })
            })
            .collect();
    serde_json::to_string(&rows)
        .unwrap_or_else(|_| "[]".to_string())
}

/// 首页摘要预览剥除单源直出（Phase 3 A2）：core
/// strip_markdown_preview（strip_markdown 全链 →
/// strip_tag_tokens → Unicode 标量截断 max_len）。
/// fence_label 为围栏占位词、由原生传
/// slash.code_block 本地化词承接 i18n。空结果回退
/// 序单源在 summary_fallback。
#[uniffi::export]
pub fn strip_markdown_preview(
    text: String,
    fence_label: String,
    max_len: u64,
) -> String {
    moment_core::strip_markdown_preview(
        &text,
        &fence_label,
        max_len as usize,
    )
}

/// 摘要回退序单源直出（Phase 3 §二.10 分叉收敛）：
/// core summary_fallback——剥后非空直出、为空回首
/// 标签（剥 #）、无标签回注入空文案；段落全空以空
/// cut 传入同路（旧 iOS 直回空文案分叉消除）。
#[uniffi::export]
pub fn summary_fallback(
    cut: String,
    first_tag: Option<String>,
    empty_label: String,
) -> String {
    moment_core::summary_fallback(
        &cut,
        first_tag.as_deref(),
        &empty_label,
    )
}

/// #标签 跨度 UTF-16 区间单源直出（Phase 3 A2）：
/// core tag_spans_utf16 序列化为 JSON 数组
/// [[start,end],...]（半开、含 # 本体、出现序），
/// 供原生 HashtagScan 以 NSRange 涂装。文法单点在
/// core md::tag_spans。序列化失败回 "[]"。
#[uniffi::export]
pub fn tag_spans_utf16_json(text: String) -> String {
    let rows: Vec<(usize, usize)> =
        moment_core::tag_spans_utf16(&text);
    serde_json::to_string(&rows)
        .unwrap_or_else(|_| "[]".to_string())
}

/// 折叠计数缩写单源直出（Phase 3 A3）：core
/// compact_for 为唯一实现，lang 为当前生效语言码；
/// 原生 ExpandCountCore 副本退役。负值防御留在
/// Swift 适配层（本面只过非负计数）。
#[uniffi::export]
pub fn compact_for(n: u64, lang: String) -> String {
    moment_core::compact_for(n, &lang)
}

/// 诊断条数紧缩单源直出（Phase 3 A3）：core
/// count_label 为唯一实现，原生 Fmt.count 副本
/// 退役改经本函数。
#[uniffi::export]
pub fn count_label(n: u64) -> String {
    moment_core::count_label(n)
}

/// 字节数格式单源直出（Phase 3 A3）：core
/// format_bytes 为唯一实现，原生
/// ExportFormat.bytes 副本退役改经本函数。
#[uniffi::export]
pub fn format_bytes(bytes: u64) -> String {
    moment_core::format_bytes(bytes)
}

/// 导出文件名单源直出（Phase 3 A3）：core
/// export_filename 为唯一实现，fallback 为空标题
/// 回退词（原生传 editor.untitled 本地化词）。
#[uniffi::export]
pub fn export_filename(
    title: String,
    ext: String,
    fallback: String,
) -> String {
    moment_core::export_filename(&title, &ext, &fallback)
}

/// 条目名去重单源直出（Phase 3 A3）：入参为成品名
/// JSON 数组字符串，返回去重后同序 JSON 数组串；
/// core dedupe_filenames 为唯一实现。入参非法 JSON
/// 回 "[]"（消费方据此回退原名序）。
#[uniffi::export]
pub fn dedupe_filenames_json(names_json: String) -> String {
    let names: Vec<String> =
        serde_json::from_str(&names_json).unwrap_or_default();
    let out = moment_core::dedupe_filenames(names);
    serde_json::to_string(&out)
        .unwrap_or_else(|_| "[]".to_string())
}

/// MD 合并导出单源直出（Phase 3 A3）：入参为逐篇
/// 文档 JSON 数组字符串，返回 core merged_markdown
/// 拼接结果（篇间 --- 分隔、文末一换行）。入参
/// 非法 JSON 回空串。
#[uniffi::export]
pub fn merged_markdown_json(documents_json: String) -> String {
    let docs: Vec<String> =
        serde_json::from_str(&documents_json)
            .unwrap_or_default();
    moment_core::merged_markdown(&docs)
}

/// Markdown 图片 alt 转义单源直出（Phase 3 A3）：
/// core md_alt 为唯一实现。
#[uniffi::export]
pub fn md_alt(value: String) -> String {
    moment_core::md_alt(&value)
}

/// Markdown 链接 URL 处理单源直出（Phase 3 A3）：
/// core md_url 为唯一实现（任意 Unicode 空白 →
/// %20，取 Web 口径）。
#[uniffi::export]
pub fn md_url(value: String) -> String {
    moment_core::md_url(&value)
}

/// MD 围栏长度单源直出（Phase 3 A3）：core
/// md_fence 为唯一实现（最长反引号串 + 1、下限 3）。
#[uniffi::export]
pub fn md_fence(body: String) -> String {
    moment_core::md_fence(&body)
}

/// Markdown 链接文字转义单源直出（Phase 3 A3）：
/// core md_link_text 为唯一实现。
#[uniffi::export]
pub fn md_link_text(text: String) -> String {
    moment_core::md_link_text(&text)
}

/// 导出文档标题转义单源直出（Phase 3 A3）：core
/// md_heading_escape 为唯一实现，空白标题回空串。
#[uniffi::export]
pub fn md_heading_escape(title: String) -> String {
    moment_core::md_heading_escape(&title)
}

/// MD 导出整链单源直出（导出整链下沉批）：core
/// `export_md::memo_to_markdown` 为唯一实现——
/// Web 直消费 core，原生 ExportMarkdown 门面改
/// 经本函数。doc_json 为块 JSON 数组串；files_json
/// 为 fid → {name,mime,dataUrl} 对象串；
/// att_names_json 为 fid → 名对象串；labels_json
/// 为 {imageNamed,imagePlain,imgAlt,attName,
/// caption} 本地化文案对象串（卡臂已下沉 core，
/// 平台预渲染注入面退役，见 core export_md 模
/// 块头）。任一入参非法 JSON 回空串（合法文档
/// 恒非空、至少一个换行，空串可判失败，门面
/// 记 Diag）。
#[uniffi::export]
pub fn export_markdown_json(
    title: String,
    doc_json: String,
    files_json: String,
    att_names_json: String,
    labels_json: String,
    options_json: String,
) -> String {
    let Ok(doc) =
        serde_json::from_str::<serde_json::Value>(&doc_json)
    else {
        return String::new();
    };
    let Ok(files) = serde_json::from_str::<
        std::collections::HashMap<
            String,
            moment_core::ExportMdFile,
        >,
    >(&files_json) else {
        return String::new();
    };
    let Ok(att_names) = serde_json::from_str::<
        std::collections::HashMap<String, String>,
    >(&att_names_json) else {
        return String::new();
    };
    let Ok(labels) = serde_json::from_str::<
        moment_core::ExportMdLabels,
    >(&labels_json) else {
        return String::new();
    };
    moment_core::memo_to_markdown_with_options(
        &title,
        &doc,
        &files,
        &att_names,
        &labels,
        moment_core::ExportImageOptions::from_json(&options_json),
    )
}

/// 导出图片 data URL 重压缩单点直出（线 AS）：
/// HTML 臂图片发出面消费（MD 面经整链选项
/// 同单点）；选项 JSON 同形
/// `{"tier":"off|high|compact","format":"jpeg|webp"}`，
/// 关时原文直回。PDF 路径不经本点（恒原图）。
#[uniffi::export]
pub fn export_image_data_url(
    data_url: String,
    options_json: String,
) -> String {
    moment_core::recompress_data_url(
        &data_url,
        moment_core::ExportImageOptions::from_json(&options_json),
    )
}

/// 单文件 MD 体积估算（线 AO 面板引导单源）：
/// core `estimate_single_file_md_bytes` +
/// `md_recommend_bundle` 为唯一实现。doc_json
/// 为块 JSON 数组串；sizes_json 为 fid → 字节
/// 数对象串（平台 attachmentSizesJson 同形，
/// 只读长度不取字节）。回 JSON
/// `{bytes, recommendBundle}`；任一入参非法
/// 回空串（门面按无引导回落并记 Diag）。
#[uniffi::export]
pub fn md_single_file_estimate_json(
    doc_json: String,
    sizes_json: String,
) -> String {
    let Ok(doc) =
        serde_json::from_str::<serde_json::Value>(&doc_json)
    else {
        return String::new();
    };
    let Ok(sizes) = serde_json::from_str::<
        std::collections::HashMap<String, u64>,
    >(&sizes_json) else {
        return String::new();
    };
    let bytes =
        moment_core::estimate_single_file_md_bytes(&doc, &sizes);
    serde_json::json!({
        "bytes": bytes,
        "recommendBundle": moment_core::md_recommend_bundle(bytes),
    })
    .to_string()
}

/// MD 资产包导出单源直出（线 AM）：core
/// `memo_to_markdown_asset_bundle_prefixed` 为唯一
/// 实现。回 JSON `{markdown, assets:[{path, name,
/// mime, dataBase64}]}`；任一入参非法 JSON 回空串
/// （门面记 Diag）。asset_prefix 为资产相对前缀
/// （单篇 `assets/`、合并包 `assets/note-<n>/`）。
#[uniffi::export]
pub fn export_markdown_asset_bundle_json(
    title: String,
    doc_json: String,
    files_json: String,
    att_names_json: String,
    labels_json: String,
    asset_prefix: String,
    options_json: String,
) -> String {
    let Ok(doc) =
        serde_json::from_str::<serde_json::Value>(&doc_json)
    else {
        return String::new();
    };
    let Ok(files) = serde_json::from_str::<
        std::collections::HashMap<
            String,
            moment_core::ExportMdFile,
        >,
    >(&files_json) else {
        return String::new();
    };
    let Ok(att_names) = serde_json::from_str::<
        std::collections::HashMap<String, String>,
    >(&att_names_json) else {
        return String::new();
    };
    let Ok(labels) = serde_json::from_str::<
        moment_core::ExportMdLabels,
    >(&labels_json) else {
        return String::new();
    };
    let bundle =
        moment_core::memo_to_markdown_asset_bundle_prefixed_with_options(
            &title,
            &doc,
            &files,
            &att_names,
            &labels,
            &asset_prefix,
            moment_core::ExportImageOptions::from_json(
                &options_json,
            ),
        );
    let assets: Vec<serde_json::Value> = bundle
        .assets
        .iter()
        .map(|a| {
            serde_json::json!({
                "path": a.path,
                "name": a.name,
                "mime": a.mime,
                "dataBase64": moment_core::base64::encode(&a.bytes),
            })
        })
        .collect();
    serde_json::json!({
        "markdown": bundle.markdown,
        "assets": assets,
    })
    .to_string()
}

/// 行内原子 MD 导入单源直出（一期 core 路）：整行
/// MD（含 [[moment-quote:…]] / [[moment-callout:
/// variant:…]] 扩展语法）→ 段落 children JSON 数组
/// （节点形见 core::inline_atom 模块头接口约定）。
/// 原生导入/粘贴落节点经此消费，不另写解析。序列化
/// 失败回 "[]"。
#[uniffi::export]
pub fn inline_atom_md_line_children_json(line: String) -> String {
    let children = moment_core::md_line_to_children(&line);
    serde_json::to_string(&children).unwrap_or_else(|_| "[]".to_string())
}

/// 段落摘要/标签取材单源直出（一期 core 路）：入参
/// 段落节点 JSON，出 {"summary":…,"tags":…}——首子
/// 递归下钻（段首原子不空摘要）+ 直属文本与原子下
/// 钻（原子内标签可检），口径见 core::inline_atom。
/// 入参非法回双空对象（调用方走既有回退）。
#[uniffi::export]
pub fn paragraph_sources_json(node_json: String) -> String {
    let node: moment_core::Node =
        serde_json::from_str(&node_json).unwrap_or_default();
    serde_json::json!({
        "summary": moment_core::paragraph_summary_source(&node),
        "tags": moment_core::paragraph_tag_source(&node),
    })
    .to_string()
}

/// MD 任务勾选翻转单源直出（Phase 3b A5）：core
/// md_toggle_task 为唯一实现，结果序列化为 JSON
/// 对象 {"text":string,"flipAt":number,"done":
/// bool}（flipAt 为翻转字符的标量偏移）；序号越
/// 界或非任务源回 None。围栏跳过、序号与勾选字
/// 符口径以 core 解析原语为准，原生层只做 runs
/// 同位改写与 Diag 适配。
#[uniffi::export]
pub fn md_toggle_task_json(
    text: String,
    ordinal: u32,
) -> Option<String> {
    let out =
        moment_core::md_toggle_task(&text, ordinal as usize)?;
    serde_json::to_string(&serde_json::json!({
        "text": out.text,
        "flipAt": out.flip_at,
        "done": out.done,
    }))
    .ok()
}

/// 附件判图单源直出（Phase 3 A7）：core
/// att_is_image 为唯一实现——mime_type 非空以其为
/// 准（image/ 开头即图、非图否决），缺失/空回落
/// 按名扩展名。清单查表留在原生层。
#[uniffi::export]
pub fn att_is_image(
    name: String,
    mime_type: Option<String>,
) -> bool {
    moment_core::att_is_image(&name, mime_type.as_deref())
}

/// 斜杠命中高亮切分单源直出（Phase 3 A7）：core
/// slash_hl_parts（raw_query 内含 trim + 小写规范
/// 化）序列化为 JSON 对象 {"pre":string,"mid":
/// string|null,"post":string}。小写取 core 标量
/// 口径。序列化失败回整串归 pre 的同形 JSON。
#[uniffi::export]
pub fn slash_hl_parts_json(
    text: String,
    raw_query: String,
) -> String {
    let (pre, mid, post) =
        moment_core::slash_hl_parts(&text, &raw_query);
    serde_json::to_string(&serde_json::json!({
        "pre": pre,
        "mid": mid,
        "post": post,
    }))
    .unwrap_or_else(|_| {
        serde_json::json!({
            "pre": text,
            "mid": null,
            "post": "",
        })
        .to_string()
    })
}

/// 斜杠面板行构成单源直出（低风险消融下沉）：core
/// slash_spec::slash_rows 为唯一实现（过滤/分组/
/// 最近置顶与排除），原生 SlashCmds.rows 副本退役。
/// 入参：raw_query 原查询、recent_oids_json 最近
/// oid JSON 数组、titles_json 与规格表同序对齐的
/// 本地化 [标题,副标题] JSON 数组。返回 JSON 对象
/// {"grouped":bool,"rows":[...]}：grouped 真 =
/// 空查询分组形（行序即呈现序）；假 = 查询命中形，
/// 命令行带 prefix 标记，原生须做稳定排序（prefix
/// 降序、再标题 zh-Hans-CN collation——collation
/// 留端侧）。行形：{"head":语言包键} 或
/// {"act":string,"recent":bool,"prefix":bool}。
/// 入参非法 JSON 按空表计；序列化失败回空行表。
#[uniffi::export]
pub fn slash_rows_json(
    raw_query: String,
    recent_oids_json: String,
    titles_json: String,
) -> String {
    use moment_core::slash_spec::SlashRow;
    let recent: Vec<String> =
        serde_json::from_str(&recent_oids_json)
            .unwrap_or_default();
    let titles: Vec<(String, String)> =
        serde_json::from_str(&titles_json)
            .unwrap_or_default();
    let grouped =
        moment_core::slash_spec::slash_norm_query(&raw_query)
            .is_empty();
    let rows: Vec<serde_json::Value> =
        moment_core::slash_spec::slash_rows(
            &raw_query, &recent, &titles,
        )
        .into_iter()
        .map(|r| match r {
            SlashRow::Head(key) => {
                serde_json::json!({ "head": key })
            }
            SlashRow::Cmd {
                spec,
                recent,
                prefix,
                ..
            } => serde_json::json!({
                "act": spec.act,
                "recent": recent,
                "prefix": prefix,
            }),
        })
        .collect();
    serde_json::to_string(&serde_json::json!({
        "grouped": grouped,
        "rows": rows,
    }))
    .unwrap_or_else(|_| {
        "{\"grouped\":true,\"rows\":[]}".to_string()
    })
}

/// 斜杠最近使用登记单源直出（低风险消融下沉）：
/// core slash_spec::slash_recent_record 为唯一实
/// 现（删旧置顶、截 6）。入参现登记 oid JSON 数
/// 组 + act；返回新登记 JSON 数组，未知 act 回
/// "null"（原生不写存储）。存储读写留原生。
#[uniffi::export]
pub fn slash_recent_record_json(
    ids_json: String,
    act: String,
) -> String {
    let ids: Vec<String> =
        serde_json::from_str(&ids_json).unwrap_or_default();
    match moment_core::slash_spec::slash_recent_record(
        &ids, &act,
    ) {
        Some(out) => serde_json::to_string(&out)
            .unwrap_or_else(|_| "null".to_string()),
        None => "null".to_string(),
    }


}

/// HTML 导出标题臂单源直出（导出分臂批）：core
/// export_heading_html 为唯一实现，level 钳 1..6，
/// css_class 承接 typed/MD 树形，inner 为已渲染
/// 行内 HTML。
#[uniffi::export]
pub fn export_heading_html(
    level: i64,
    css_class: String,
    inner: String,
) -> String {
    moment_core::export_heading_html(level, &css_class, &inner)
}

/// HTML 导出段落臂单源直出（导出分臂批）：core
/// export_paragraph_html 为唯一实现。
#[uniffi::export]
pub fn export_paragraph_html(
    css_class: String,
    inner: String,
) -> String {
    moment_core::export_paragraph_html(&css_class, &inner)
}

/// HTML 导出引用臂单源直出（导出分臂批）：core
/// export_quote_html 为唯一实现，wrapped 承接
/// MD 树嵌套形。
#[uniffi::export]
pub fn export_quote_html(
    inner: String,
    wrapped: bool,
) -> String {
    moment_core::export_quote_html(&inner, wrapped)
}

/// HTML 导出待办臂单源直出（导出分臂批）：core
/// export_todo_html 为唯一实现，check_html 承接
/// 双端勾形分叉。
#[uniffi::export]
pub fn export_todo_html(
    checked: bool,
    check_html: String,
    inner: String,
) -> String {
    moment_core::export_todo_html(checked, &check_html, &inner)
}

/// HTML 导出装饰分隔线臂单源直出（导出分臂批）：
/// core export_decorative_divider_html 为唯一实现。
#[uniffi::export]
pub fn export_decorative_divider_html(text: String) -> String {
    moment_core::export_decorative_divider_html(&text)
}

/// HTML 导出列表臂单源直出（导出分臂批）：core
/// export_list_html 为唯一实现，items 为逐项已
/// 渲染内容。
#[uniffi::export]
pub fn export_list_html(
    ordered: bool,
    start: i64,
    items: Vec<String>,
) -> String {
    moment_core::export_list_html(ordered, start, &items)
}

/// HTML 导出图片元素单源直出（导出分臂批）：core
/// export_img_html 为唯一实现，src 为已净化值。
#[uniffi::export]
pub fn export_img_html(
    css_class: String,
    src: String,
    alt: String,
) -> String {
    moment_core::export_img_html(&css_class, &src, &alt)
}

/// HTML 导出媒体占位单源直出（导出分臂批）：core
/// export_media_placeholder_html 为唯一实现。
#[uniffi::export]
pub fn export_media_placeholder_html(label: String) -> String {
    moment_core::export_media_placeholder_html(&label)
}

/// HTML 导出标注变体卡单源直出（导出分臂批）：
/// core export_callout_html 为唯一实现，variant
/// 须已过白名单。
#[uniffi::export]
pub fn export_callout_html(
    variant: String,
    title: String,
    inner: String,
) -> String {
    moment_core::export_callout_html(&variant, &title, &inner)
}

/// HTML 导出代码块臂单源直出（导出分臂批）：core
/// export_code_block_html 为唯一实现，nested_code
/// 承接双端分叉。
#[uniffi::export]
pub fn export_code_block_html(
    text: String,
    nested_code: bool,
) -> String {
    // lang 暂不入 FFI 签名（改签名须 bindgen 重生
    // bindings + checksum 表，登记 I2 报告 FFI 账；
    // iOS 导出侧有界注入 data-lang 同形）。
    moment_core::export_code_block_html(&text, nested_code, None)
}

/// HTML 导出分隔线臂单源直出（导出分臂批）：core
/// export_divider_html 为唯一实现。
#[uniffi::export]
pub fn export_divider_html(
    note_class: bool,
    wrapped: bool,
) -> String {
    moment_core::export_divider_html(note_class, wrapped)
}

/// HTML 导出 figure 包裹单源直出（导出分臂批）：
/// core export_figure_html 为唯一实现。
#[uniffi::export]
pub fn export_figure_html(
    css_class: String,
    inner: String,
) -> String {
    moment_core::export_figure_html(&css_class, &inner)
}

/// HTML 导出画廊网格包裹单源直出（导出分臂批）：
/// core export_gallery_html 为唯一实现。
#[uniffi::export]
pub fn export_gallery_html(
    aria_label: String,
    inner: String,
) -> String {
    moment_core::export_gallery_html(&aria_label, &inner)
}

/// HTML 导出链接/音乐卡臂单源直出（下沉 A）：
/// core export_link_card_html 为唯一实现（哔哩
/// 哔哩隐/has-cover 统一），meta 字段与本地化
/// 回退标签由原生派生面喂参；未解析骨架判定
/// 先行（music_card_export_is_skeleton）。
#[uniffi::export]
#[allow(clippy::too_many_arguments)]
pub fn export_link_card_html(
    is_music: bool,
    url: String,
    meta_title: String,
    meta_name: String,
    subtitle: String,
    source: String,
    meta_type: String,
    cover: String,
    music_label: String,
    web_label: String,
) -> String {
    moment_core::export_link_card_html(
        is_music,
        &url,
        &meta_title,
        &meta_name,
        &subtitle,
        &source,
        &meta_type,
        &cover,
        &music_label,
        &web_label,
    )
}

/// HTML 导出链接/音乐卡认 cardLayout 声明
/// （二期）：card_layouts_json 为已装启用插件
/// manifest.cardLayout 数组串，core styled 臂
/// 单源解析令牌挂类；无声明逐字默认。
#[uniffi::export]
#[allow(clippy::too_many_arguments)]
pub fn export_link_card_html_styled(
    is_music: bool,
    url: String,
    meta_title: String,
    meta_name: String,
    subtitle: String,
    source: String,
    meta_type: String,
    cover: String,
    music_label: String,
    web_label: String,
    card_layouts_json: String,
) -> String {
    moment_core::export_link_card_html_styled(
        is_music,
        &url,
        &meta_title,
        &meta_name,
        &subtitle,
        &source,
        &meta_type,
        &cover,
        &music_label,
        &web_label,
        &card_layouts_json,
    )
}

/// cardLayout 导出变体 CSS 单源直出（core
/// EXPORT_CARD_LAYOUT_CSS，HTML/PDF-print 共用）。
#[uniffi::export]
pub fn export_card_layout_css() -> String {
    moment_core::EXPORT_CARD_LAYOUT_CSS.to_string()
}

/// cardLayout 令牌解析 JSON（PDF 自绘几何消费：
/// layout/coverRatio/source/radius/density/
/// tone，未知令牌 core 降级默认）。
#[uniffi::export]
pub fn card_layout_tokens_json(
    card_layouts_json: String,
    card_type: String,
    url: String,
) -> String {
    moment_core::resolve_card_layouts_json(
        &card_layouts_json,
        &card_type,
        &moment_core::card_layout_host(&url),
    )
    .to_json()
}

/// HTML 导出文件卡臂单源直出（下沉 A）：core
/// export_file_card_html 为唯一实现（meta 拼
/// 法统一），文件表查取与节点名由原生喂参。
#[uniffi::export]
#[allow(clippy::too_many_arguments)]
pub fn export_file_card_html(
    has_file: bool,
    file_name: String,
    mime: String,
    size: i64,
    data_url: String,
    node_name: String,
    fallback_name: String,
    download_label: String,
) -> String {
    moment_core::export_file_card_html(
        has_file,
        &file_name,
        &mime,
        size,
        &data_url,
        &node_name,
        &fallback_name,
        &download_label,
    )
}

/// HTML 导出图文卡/行臂单源直出（下沉 A）：
/// core export_img_text_html 为唯一实现（文件
/// →URL→占位链统一），文件与 URL 原始串由原
/// 生派生面喂参。
#[uniffi::export]
#[allow(clippy::too_many_arguments)]
pub fn export_img_text_html(
    is_row: bool,
    text: String,
    empty_label: String,
    img_failed_label: String,
    file_data_url: String,
    file_name: String,
    url: String,
) -> String {
    moment_core::export_img_text_html(
        is_row,
        &text,
        &empty_label,
        &img_failed_label,
        &file_data_url,
        &file_name,
        &url,
    )
}

/// HTML 导出视频臂单源直出（下沉 A）：core
/// export_video_html 为唯一实现（文件优先 +
/// http(s) 白名单 + preload/aria-label）。
#[uniffi::export]
pub fn export_video_html(
    has_file: bool,
    file_name: String,
    data_url: String,
    url: String,
    placeholder_label: String,
) -> String {
    moment_core::export_video_html(
        has_file,
        &file_name,
        &data_url,
        &url,
        &placeholder_label,
    )
}

/// 音乐卡未解析骨架导出判定单源直出（用户
/// 2026-12-09 裁定）：core
/// music_card_export_is_skeleton 为唯一实现，
/// iOS HTML/PDF 导出与 Web 共消费同一判。
#[uniffi::export]
pub fn music_card_export_is_skeleton(
    status: String,
    meta_title: String,
    url: String,
    has_file: bool,
) -> bool {
    moment_core::music_card_export_is_skeleton(
        &status, &meta_title, &url, has_file,
    )
}

/// 音乐卡未解析骨架导出模板单源直出（用户
/// 2026-12-09 裁定）：core
/// export_music_skeleton_html 为唯一实现，与
/// 编辑页骨架同构、双端导出逐字一致。
#[uniffi::export]
pub fn export_music_skeleton_html(url: String) -> String {
    moment_core::export_music_skeleton_html(&url)
}

/// Wiki 反链派生单源直出（Phase 3b A4）：入参为候选
/// 备忘 JSON 数组字符串（只读 id/doc 两键，doc 按
/// core Node 模型解析、单篇解析失败按空 doc 计，缺
/// id 条目跳过），返回 core wiki_backlink_ids 派生
/// 的命中 id JSON 数组串（候选序、排除 exclude_id、
/// 「无标题」/空键回空集）。入参非法 JSON 回 "[]"。
/// 候选集过滤与呈现留在原生层。
#[uniffi::export]
pub fn wiki_backlink_ids_json(
    memos_json: String,
    title: String,
    exclude_id: String,
) -> String {
    let candidates = parse_wiki_doc_candidates(&memos_json);
    let ids = moment_core::wiki_backlink_ids(
        candidates
            .iter()
            .map(|(id, doc)| (id.as_str(), doc.as_slice())),
        &title,
        &exclude_id,
    );
    serde_json::to_string(&ids)
        .unwrap_or_else(|_| "[]".to_string())
}

/// Wiki 导航命中单源直出（Phase 3b A4）：入参为候选
/// 备忘 JSON 数组字符串（只读 id/title 两键，缺
/// title 按空串计、缺 id 条目跳过），返回 core
/// wiki_nav_match_id 派生的首篇命中 id，未命中/目标
/// 键空/入参非法 JSON 回 None。候选集过滤与未命中
/// 处置留在原生层。
#[uniffi::export]
pub fn wiki_nav_match_id_json(
    memos_json: String,
    target: String,
) -> Option<String> {
    let value: serde_json::Value =
        serde_json::from_str(&memos_json).ok()?;
    let candidates: Vec<(String, String)> = value
        .as_array()?
        .iter()
        .filter_map(|item| {
            let id = item.get("id")?.as_str()?.to_string();
            let title = item
                .get("title")
                .and_then(|t| t.as_str())
                .unwrap_or("")
                .to_string();
            Some((id, title))
        })
        .collect();
    moment_core::wiki_nav_match_id(
        candidates
            .iter()
            .map(|(id, title)| (id.as_str(), title.as_str())),
        &target,
    )
}

/// 反链候选解析（FFI 边界容错单点，非导出面）：顶层
/// 非数组/非法 JSON 回空集；单篇 doc 缺失或与 core
/// Node 模型不合时按空 doc 计（该篇无目标、不误伤
/// 其余候选）。
fn parse_wiki_doc_candidates(
    memos_json: &str,
) -> Vec<(String, Vec<Node>)> {
    let Ok(value) =
        serde_json::from_str::<serde_json::Value>(memos_json)
    else {
        return Vec::new();
    };
    let Some(items) = value.as_array() else {
        return Vec::new();
    };
    items
        .iter()
        .filter_map(|item| {
            let id = item.get("id")?.as_str()?.to_string();
            let doc = item
                .get("doc")
                .and_then(|d| {
                    serde_json::from_value::<Vec<Node>>(
                        d.clone(),
                    )
                    .ok()
                })
                .unwrap_or_default();
            Some((id, doc))
        })
        .collect()
}

/// 彩云 skycon 状况键单源直出（A6 天气下沉）：core
/// weather::caiyun_condition_key 为唯一实现，原生
/// condKey 副本退役。未命中回 None（调用方透传
/// skycon 原文）。
#[uniffi::export]
pub fn weather_cond_key(skycon: String) -> Option<String> {
    moment_core::weather::caiyun_condition_key(&skycon)
        .map(|k| k.to_string())
}

/// 城市英转中单源直出（A6 天气下沉）：core
/// weather::city_to_cn 为唯一实现（60 条），原生
/// cityToCn 副本退役。未命中回原文；中文语言门在
/// 调用方。
#[uniffi::export]
pub fn weather_city_to_cn(name: String) -> String {
    moment_core::weather::city_to_cn(&name).to_string()
}

/// 和风 lang 参数单源直出（A6 天气下沉）：core
/// weather::qweather_lang 为唯一实现，原生
/// qweatherLang 副本退役。入参为当前应用语言码。
#[uniffi::export]
pub fn weather_qweather_lang(app_lang: String) -> String {
    moment_core::weather::qweather_lang(&app_lang).to_string()
}

/// 城市名合成单源直出（A6 天气下沉）：core
/// weather::compose_city 为唯一实现（同名去重、
/// en-US 空格连接、CJK 直连），原生 composeCity
/// 副本退役。
#[uniffi::export]
pub fn weather_compose_city(
    adm2: String,
    name: String,
    app_lang: String,
) -> String {
    moment_core::weather::compose_city(&adm2, &name, &app_lang)
}

/// 彩云 JSONP 载荷解析单源直出（A6 天气下沉）：
/// core weather::parse_caiyun 为唯一实现，返回
/// JSON——成功 {"kind":"ok","temp":n,"condKey":
/// string|null,"condition":string}；服务端拒
/// {"kind":"rejected"}（status 非 ok，自填 key 拒
/// 绝账据此）；不可解析 {"kind":"invalid"}。网络
/// 与 key 注入留原生。
#[uniffi::export]
pub fn weather_parse_caiyun(raw: String) -> String {
    use moment_core::weather::CaiyunParse;
    let v = match moment_core::weather::parse_caiyun(&raw) {
        CaiyunParse::Ok { temp, cond_key, condition, forecast } => {
            serde_json::json!({
                "kind": "ok", "temp": temp,
                "condKey": cond_key, "condition": condition,
                "forecast": forecast_json(&forecast),
            })
        }
        CaiyunParse::Rejected => {
            serde_json::json!({ "kind": "rejected" })
        }
        CaiyunParse::Invalid => {
            serde_json::json!({ "kind": "invalid" })
        }
    };
    v.to_string()
}

/// 预报 JSON 形态单点（彩云同载荷/和风双载荷
/// 共用）：{high,low,hourly:[{hour,temp,condKey,
/// condition}]}，缺席 null/空数组。
fn forecast_json(
    f: &moment_core::weather::Forecast,
) -> serde_json::Value {
    serde_json::json!({
        "high": f.high, "low": f.low,
        "hourly": f.hourly.iter().map(|h| serde_json::json!({
            "hour": h.hour, "temp": h.temp,
            "condKey": h.cond_key,
            "condition": h.condition,
        })).collect::<Vec<_>>(),
    })
}

/// 和风预报解析单源直出（C 档高低温/逐时）：
/// 入参 3d 与 24h 两响应 JSON 串，返回预报
/// JSON（形态同 forecast_json）；任一载荷失败
/// 只空该面不拖垮 now 温度链。
#[uniffi::export]
pub fn weather_parse_qweather_forecast(
    daily_json: String,
    hourly_json: String,
) -> String {
    let daily: serde_json::Value =
        serde_json::from_str(&daily_json)
            .unwrap_or(serde_json::Value::Null);
    let hourly: serde_json::Value =
        serde_json::from_str(&hourly_json)
            .unwrap_or(serde_json::Value::Null);
    forecast_json(&moment_core::weather::parse_qweather_forecast(
        &daily, &hourly,
    ))
    .to_string()
}

/// 和风 now 载荷解析单源直出（A6 天气下沉）：入参
/// 为响应 JSON 串，core weather::parse_qweather_
/// now 为唯一实现，返回 JSON——成功 {"kind":"ok",
/// "temp":n,"condition":string}；失败 kind 为
/// rejected（code 401/403，拒绝账据此）/ badCode /
/// missingNow / badText / badTemp。入参非法 JSON
/// 回 badCode。
#[uniffi::export]
pub fn weather_parse_qweather_now(json: String) -> String {
    use moment_core::weather::QweatherNowParse;
    let parsed: serde_json::Value =
        serde_json::from_str(&json).unwrap_or(serde_json::Value::Null);
    let v = match moment_core::weather::parse_qweather_now(&parsed) {
        QweatherNowParse::Ok { temp, condition } => {
            serde_json::json!({
                "kind": "ok", "temp": temp,
                "condition": condition,
            })
        }
        QweatherNowParse::Rejected => {
            serde_json::json!({ "kind": "rejected" })
        }
        QweatherNowParse::BadCode => {
            serde_json::json!({ "kind": "badCode" })
        }
        QweatherNowParse::MissingNow => {
            serde_json::json!({ "kind": "missingNow" })
        }
        QweatherNowParse::BadText => {
            serde_json::json!({ "kind": "badText" })
        }
        QweatherNowParse::BadTemp => {
            serde_json::json!({ "kind": "badTemp" })
        }
    };
    v.to_string()
}

/// 和风 geo 反查载荷解析单源直出（A6 天气下沉）：
/// 入参为响应 JSON 串与当前应用语言码，core
/// weather::parse_qweather_geo 为唯一实现，返回
/// JSON {"city":string|null,"code":string}
/// （code 为响应原文、缺失回 "-"，供 citysrc 落
/// 败记行）。入参非法 JSON 回 city null、code "-"。
#[uniffi::export]
pub fn weather_parse_qweather_geo(
    json: String,
    app_lang: String,
) -> String {
    let parsed: serde_json::Value =
        serde_json::from_str(&json).unwrap_or(serde_json::Value::Null);
    let (city, code) =
        moment_core::weather::parse_qweather_geo(&parsed, &app_lang);
    serde_json::json!({ "city": city, "code": code }).to_string()
}

/// ipapi 定位载荷解析单源直出（A6 天气下沉）：入
/// 参为响应 JSON 串，core weather::parse_ipapi 为
/// 唯一实现，返回 JSON {"city":string,"lat":
/// number|null,"lng":number|null}（city 为原文合
/// 成，英转中应用点留原生）。入参非法 JSON 回空
/// 城市与空坐标。
#[uniffi::export]
pub fn weather_parse_ipapi(json: String) -> String {
    let parsed: serde_json::Value =
        serde_json::from_str(&json).unwrap_or(serde_json::Value::Null);
    let out = moment_core::weather::parse_ipapi(&parsed);
    let (lat, lng) = match out.coords {
        Some((a, o)) => (Some(a), Some(o)),
        None => (None, None),
    };
    serde_json::json!({
        "city": out.city, "lat": lat, "lng": lng,
    })
    .to_string()
}

/// 多选导出 ZIP 容器单源直出（A6 导出整链评估 +
/// 导出整链合流销账）：core zip_store::build_zip
/// 为唯一实现（STORED 确定性口径、UTF-8 名旗、
/// 1980-01-01 钉死时间戳，同输入同字节，条目序
/// = 入参序；低风险线 multi_export_zip 重复面已
/// 删、统一本形），原生 MultiExportCore 自持
/// STORED 写出与 CRC 表退役。names/datas 为平行
/// 数组（同长同序对应），不等长或写失败抛错（不
/// 产半包）。
#[uniffi::export]
pub fn build_zip(
    names: Vec<String>,
    datas: Vec<Vec<u8>>,
) -> Result<Vec<u8>, FfiError> {
    if names.len() != datas.len() {
        return Err(FfiError::Json {
            message: format!(
                "build_zip names/datas length mismatch: {} vs {}",
                names.len(),
                datas.len()
            ),
        });
    }
    let entries: Vec<(String, Vec<u8>)> =
        names.into_iter().zip(datas).collect();
    moment_core::zip_store::build_zip(&entries)
        .map_err(|message| FfiError::Store { message })
}

/// 行内标记折字面包裹单源直出（A6 导出整链评
/// 估）：core md_wrap_marks 为唯一实现（包裹序
/// 粗→斜→删→码、行内码反引号升级、空回空），原
/// 生 wrapMarks 副本退役。
#[uniffi::export]
pub fn md_wrap_marks(
    text: String,
    bold: bool,
    italic: bool,
    strikethrough: bool,
    code: bool,
) -> String {
    moment_core::md_wrap_marks(
        &text,
        bold,
        italic,
        strikethrough,
        code,
    )
}

/// 引用逐行前缀单源直出（A6 导出整链评估）：core
/// md_quote_lines 为唯一实现，原生 quote/callout
/// 两处逐行拼接副本退役。
#[uniffi::export]
pub fn md_quote_lines(text: String) -> String {
    moment_core::md_quote_lines(&text)
}

/// MD 文档拼装尾规单源直出（A6 导出整链评估）：
/// 入参为逐块 JSON 数组字符串，core
/// join_md_document 为唯一实现（\n\n 连接、去尾
/// 空白、文末恰一换行）。入参非法 JSON 回单个换
/// 行（空集同形）。
#[uniffi::export]
pub fn join_md_document_json(parts_json: String) -> String {
    let parts: Vec<String> =
        serde_json::from_str(&parts_json).unwrap_or_default();
    moment_core::join_md_document(&parts)
}

/// 卡链收紧白名单单源直出（A6 导出整链评估）：
/// core safe_http_only_url 为唯一实现（safe_http_
/// url 全集再收紧仅 http(s)），原生 linkCardHTML
/// 本地收紧判定退役。空串 = 不成卡链。
#[uniffi::export]
pub fn safe_http_only_url(url: String) -> String {
    moment_core::safe_http_only_url(&url)
}

#[cfg(test)]
mod tests {
    #[test]
    fn md_ffi_surface() {
        // 分类标识与 Web 门控口径一致
        assert_eq!(super::md_classify("普通一段话".into()), "none");
        assert_eq!(super::md_classify("# 标题".into()), "heading");
        assert_eq!(super::md_classify("- 甲\n- 乙".into()), "list");
        assert_eq!(super::md_classify("```\nx\n```".into()), "code");
        assert_eq!(super::md_classify("$x$ 与 $y".into()), "formula");
        assert_eq!(super::md_classify("$$\nE=mc^2\n$$".into()), "formula");
        // 块级/行内预览区分：单 Para = 行内（false）
        assert!(!super::md_is_block_preview("**粗**".into()));
        assert!(super::md_is_block_preview("# 标题".into()));
        // 解析 JSON：外部标签枚举形，可被 serde_json 回读
        let json = super::md_parse_json("# 题\n\n- **粗** 项".into());
        let v: serde_json::Value = serde_json::from_str(&json).unwrap();
        let arr = v.as_array().unwrap();
        assert_eq!(arr.len(), 2);
        assert!(arr[0].get("Heading").is_some());
        assert!(arr[1].get("List").is_some());
    }

    #[test]
    fn md_parse_json_math_src_range() {
        // Math 段 JSON 带 start/end 源区间（原生点按面
        // 数据源）：「前 $a+b$ 后」中 $ 在字符下标 2、
        // 段长 5 → [2, 7)；display 段同理 [0, 7)。
        let json = super::md_parse_json("前 $a+b$ 后".into());
        let v: serde_json::Value = serde_json::from_str(&json).unwrap();
        let segs = v[0]["Para"]["segs"].as_array().unwrap();
        let math = segs
            .iter()
            .find_map(|s| s.get("Math"))
            .expect("Math 段应在 JSON 中");
        assert_eq!(math["tex"], "a+b");
        assert_eq!(math["display"], false);
        assert_eq!(math["start"], 2);
        assert_eq!(math["end"], 7);
        let json = super::md_parse_json("首 $$x$$ 尾".into());
        let v: serde_json::Value = serde_json::from_str(&json).unwrap();
        let segs = v[0]["Para"]["segs"].as_array().unwrap();
        let math = segs
            .iter()
            .find_map(|s| s.get("Math"))
            .expect("Math 段应在 JSON 中");
        assert_eq!(math["display"], true);
        assert_eq!(math["start"], 2);
        assert_eq!(math["end"], 7);
    }

    #[test]
    fn list_memos_json_wrapped_shape() {
        // 数据契约（批 A 定案）：输出恒为包装形
        // {"memos":[...],"quarantined":n}——Swift 侧
        // parse 按此形解析（双形兼容仅为存量兜底），
        // 改回裸数组形即在此红。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-wrap-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("t.db").to_string_lossy().into_owned();
        let lib = super::MomentLibrary::open(path).unwrap();
        lib.upsert_memo_json(
            r#"{"id":"m1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#
                .into(),
        )
        .unwrap();
        let json = lib.list_memos_json().unwrap();
        let v: serde_json::Value =
            serde_json::from_str(&json).unwrap();
        assert!(v.is_object(), "包装形应为对象：{json}");
        assert_eq!(v["memos"].as_array().unwrap().len(), 1);
        assert_eq!(v["quarantined"], 0);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn music_card_fields_roundtrip_through_upsert_and_list() {
        // 字段保全（fix_music_card_hydrate）：musicCard
        // 的 url/status/meta 经 FFI 写入 → core 模型往
        // 返 → 读回 → 再覆写 → 再读回，逐字段逐值不
        // 变。逐字段独立断言即负对照形态：任一字段被
        // 归一/剥离，对应断言恰红。meta null 与键缺失
        // 等价（模型 Option 承载、消费面同读），只许
        // 两形、不得变成他值。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-musiccard-{}",
            std::process::id()
        ));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("t.db").to_string_lossy().into_owned();
        let lib = super::MomentLibrary::open(path).unwrap();
        let doc = r#"{"id":"demo_music","title":"最近在听的歌","pinned":false,"createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[
            {"id":"dm3","type":"musicCard","url":"https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns","meta":null,"status":"loading"},
            {"id":"dm5","type":"musicCard","url":"https://music.apple.com/cn/album/x/914664926?i=914664941","meta":{"title":"月亮代表谁的心","subtitle":"陶喆","source":"Apple Music","type":"music"},"status":"ready"}
        ]}"#;
        lib.upsert_memo_json(doc.into()).unwrap();
        // 读回后整篇再覆写（模拟打开→保存的第二次往返）。
        let json = lib.list_memos_json().unwrap();
        let v: serde_json::Value =
            serde_json::from_str(&json).unwrap();
        lib.upsert_memo_json(v["memos"][0].to_string())
            .unwrap();
        let json2 = lib.list_memos_json().unwrap();
        let v2: serde_json::Value =
            serde_json::from_str(&json2).unwrap();
        let nodes = v2["memos"][0]["doc"].as_array().unwrap();
        assert_eq!(nodes.len(), 2);
        let dm3 = &nodes[0];
        assert_eq!(
            dm3["url"],
            "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns"
        );
        assert_eq!(dm3["status"], "loading");
        assert!(dm3
            .get("meta")
            .map(|m| m.is_null())
            .unwrap_or(true));
        let dm5 = &nodes[1];
        assert_eq!(
            dm5["url"],
            "https://music.apple.com/cn/album/x/914664926?i=914664941"
        );
        assert_eq!(dm5["status"], "ready");
        assert_eq!(dm5["meta"]["title"], "月亮代表谁的心");
        assert_eq!(dm5["meta"]["subtitle"], "陶喆");
        assert_eq!(dm5["meta"]["source"], "Apple Music");
        assert_eq!(dm5["meta"]["type"], "music");
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn reclaim_orphans_sweep_line_and_effect() {
        // feat_orphan_reclamation：FFI 兜底扫——统计
        // 行同形 + avatars 三键在位，且回收实落
        // （孤儿字节消失、死篇头像条目摘除）。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-sweep-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("t.db").to_string_lossy().into_owned();
        let lib = super::MomentLibrary::open(path).unwrap();
        lib.upsert_memo_json(
            r#"{"id":"m1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#
                .into(),
        )
        .unwrap();
        lib.put_attachment(
            "att-o".into(), b"orphan".to_vec(), "o.png".into())
            .unwrap();
        lib.set_avatar(
            "m-ghost".into(), b"data:image/png;base64,G".to_vec())
            .unwrap();

        let line = lib.reclaim_orphans().unwrap();
        assert!(
            line.starts_with("reclaimed=1 bytes=6 skipped=0 ids=att-o"),
            "统计行同形: {line}"
        );
        assert!(line.contains("avatars=1"), "头像摘除计数: {line}");
        assert!(line.contains("avskip=0"), "头像面未跳过: {line}");
        assert!(!lib.attachment_ids_json().unwrap().contains("att-o"));
        assert!(lib.avatar_data("m-ghost".into()).unwrap().is_empty());
        // 幂等：第二扫全零。
        let line2 = lib.reclaim_orphans().unwrap();
        assert!(line2.starts_with("reclaimed=0 bytes=0 skipped=0 ids= "));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn safe_http_url_ffi_contract() {
        // 链接白名单双端消费锁（重构 C1）：规则单源在
        // core safe_http_url，Web 渲染层直消费 core、
        // 原生经本 FFI 消费——本测锁 FFI 面与 core 面
        // 逐值相等（防 FFI 层日后加第二份规则/预处理
        // 分叉），并以正/负对照表锁白名单语义本身。
        for (input, expect) in [
            ("https://example.com/a?b=c", "https://example.com/a?b=c"),
            ("HTTP://EXAMPLE.COM", "HTTP://EXAMPLE.COM"),
            ("  https://example.com  ", "https://example.com"),
            ("mailto:a@b.c", "mailto:a@b.c"),
            ("/docs/page.html", "/docs/page.html"),
            ("#section", "#section"),
            ("//example.com/x", "//example.com/x"),
            ("", ""),
            // 负对照：危险协议一律置空（双端同判）。
            ("javascript:alert(1)", ""),
            ("JaVaScRiPt:alert(1)", ""),
            ("java\tscript:alert(1)", ""),
            ("data:text/html;base64,PHNjcmlwdD4=", ""),
            ("vbscript:msgbox(1)", ""),
            ("file:///etc/passwd", ""),
            ("tel:12345", ""),
        ] {
            assert_eq!(super::safe_http_url(input.to_string()), expect, "{input}");
            assert_eq!(
                super::safe_http_url(input.to_string()),
                moment_core::safe_http_url(input),
                "FFI 与 core 分叉: {input}"
            );
        }
    }

    #[test]
    fn looks_like_math_ffi_contract() {
        // 公式启发式单源锁（重构 C1）：FFI 面与 core
        // 面逐值相等，正/负对照覆盖放宽条与旧规各条
        // （原生摘要剥除改消费本面后与 Web 同判）。
        for (input, expect) in [
            ("x", true),
            ("the", true),
            ("文字", true),
            ("αβγ", true),
            ("E=mc^2", true),
            ("\\alpha", true),
            ("3.14", true),
            ("2x", true),
            ("", false),
            ("  ", false),
            ("a b", false),
            ("!!!", false),
            ("5 和 ", false),
            ("5 USD", false),
        ] {
            assert_eq!(
                super::looks_like_math_expression(input.to_string()),
                expect,
                "{input}"
            );
            assert_eq!(
                super::looks_like_math_expression(input.to_string()),
                moment_core::looks_like_math_expression(input),
                "FFI 与 core 分叉: {input}"
            );
        }
    }

    #[test]
    fn slash_specs_json_ffi_contract() {
        // 斜杠规格单源锁（重构 C1）：FFI JSON 与 core
        // 表逐项逐字段相等（原生 SlashCmds.all 由此派
        // 生、Web 直消费 core 表，双端同源同序）。
        let v: serde_json::Value =
            serde_json::from_str(&super::slash_specs_json()).unwrap();
        let rows = v.as_array().unwrap();
        assert_eq!(rows.len(), moment_core::SLASH_SPECS.len());
        assert_eq!(rows.len(), 26); // 表格项补入（2026-12-09）
        for (row, (spec, src)) in rows
            .iter()
            .zip(moment_core::SLASH_SPECS.iter().zip(moment_core::SLASH_SOURCE_SPECS))
        {
            assert_eq!(row["act"], spec.act);
            assert_eq!(row["oid"], spec.oid);
            assert_eq!(row["ty"], spec.ty);
            assert_eq!(row["titleKey"], spec.title_key);
            assert_eq!(row["subKey"], spec.sub_key);
            assert_eq!(row["shortcut"], spec.shortcut);
            assert_eq!(row["group"], spec.group);
            assert_eq!(row["kw"], spec.kw);
            assert_eq!(row["py"], spec.py);
            assert_eq!(row["kind"], src.kind);
            assert_eq!(row["sourceShape"], src.source_shape);
            assert_eq!(row["sourcePrefix"], src.source_prefix);
            assert_eq!(row["sourceSuffix"], src.source_suffix);
            assert_eq!(row["seedKey"], src.seed_key);
        }
        // 负对照：表内无旧漂移 act 名、hashtag 落位在
        // highlight 与 codeBlock 之间（项序即面板序）。
        let acts: Vec<&str> =
            rows.iter().map(|r| r["act"].as_str().unwrap()).collect();
        assert!(!acts.contains(&"mathInline"));
        let pos = |a: &str| acts.iter().position(|x| *x == a).unwrap();
        assert!(pos("highlight") < pos("hashtag") && pos("hashtag") < pos("codeBlock"));
    }

    #[test]
    fn recycle_ffi_contract() {
        // 回收纯逻辑单源锁（Phase 4 消融批）：FFI 面与
        // core recycle 面逐值相等，正/负对照覆盖三态
        // 裁定、最近一篇同值定序、登记序、自动清理边
        // 界（恰 30 天不 due、+1ms due、关开关空）。
        assert_eq!(super::recycle_commit_verdict(None, 5), "absent");
        assert_eq!(super::recycle_commit_verdict(Some(5), 5), "commit");
        assert_eq!(super::recycle_commit_verdict(Some(9), 5), "stale");
        let ids = || vec!["b".to_string(), "a".to_string(), "c".to_string()];
        let ats = || vec![100i64, 100, 50];
        assert_eq!(super::recycle_latest_id(ids(), ats()).as_deref(), Some("a"));
        assert_eq!(super::recycle_latest_id(vec![], vec![]), None);
        assert_eq!(
            super::recycle_registration_order(ids(), ats()),
            r#"[["c",50],["a",100],["b",100]]"#
        );
        let day: i64 = 86_400_000;
        let now: i64 = 100 * day;
        assert!(super::recycle_autopurge_plan(
            true,
            vec!["edge".to_string()],
            vec![now - 30 * day],
            now
        )
        .is_empty());
        assert_eq!(
            super::recycle_autopurge_plan(
                true,
                vec!["due".to_string()],
                vec![now - 30 * day - 1],
                now
            ),
            vec!["due".to_string()]
        );
        assert!(super::recycle_autopurge_plan(
            false,
            vec!["due".to_string()],
            vec![0],
            now
        )
        .is_empty());
        // 与 core 面逐值相等（防 FFI 层第二份规则）。
        let marks: Vec<(String, i64)> =
            ids().into_iter().zip(ats()).collect();
        assert_eq!(
            super::recycle_latest_id(ids(), ats()),
            moment_core::recycle::latest_id_marks(&marks)
        );
        let rows: Vec<serde_json::Value> = serde_json::from_str(
            &super::recycle_registration_order(ids(), ats()),
        )
        .unwrap();
        let core_rows: Vec<serde_json::Value> =
            moment_core::recycle::registration_order_marks(&marks)
                .into_iter()
                .map(|(id, at)| serde_json::json!([id, at]))
                .collect();
        assert_eq!(rows, core_rows);
    }

    #[test]
    fn export_markdown_ffi_contract() {
        // MD 导出整链单源锁（导出整链下沉批）：FFI
        // 面与 core export_md 面逐字相等（含卡臂
        // core 单源、文件表/文案注入）；非法 JSON
        // 任一面回空串负对照（合法文档恒非空）。
        let doc = serde_json::json!([
            {"type":"heading","attrs":{"level":2},
             "children":[{"text":"题","bold":true}]},
            {"type":"image","attrs":{"fileId":"img1"}},
            {"type":"link-card","url":"https://example.com",
             "meta":{"title":"示例站"}}
        ]);
        let mut files = std::collections::HashMap::new();
        files.insert(
            "img1".to_string(),
            moment_core::ExportMdFile {
                name: "图.png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,AAA=".into(),
            },
        );
        let labels = moment_core::ExportMdLabels {
            image_named: "[图片：{name}]".into(),
            image_plain: "[图片]".into(),
            img_alt: "图片".into(),
            att_name: "附件".into(),
            caption: "说明：{caption}".into(),
            ..Default::default()
        };
        let expect = moment_core::memo_to_markdown(
            "篇题",
            &doc,
            &files,
            &std::collections::HashMap::new(),
            &labels,
        );
        let got = super::export_markdown_json(
            "篇题".into(),
            doc.to_string(),
            r#"{"img1":{"name":"图.png","mime":"image/png","dataUrl":"data:image/png;base64,AAA="}}"#
                .into(),
            "{}".into(),
            r#"{"imageNamed":"[图片：{name}]","imagePlain":"[图片]","imgAlt":"图片","attName":"附件","caption":"说明：{caption}"}"#
                .into(),
            "{}".into(),
        );
        assert_eq!(got, expect);
        assert!(got.contains("## **题**"), "{got}");
        // 线 AL：单文件 data 图出折行 HTML img
        // （「文件」预览行长守卫），不再是 MD 图片式。
        assert!(
            got.contains("<img src=\"data:image/png;base64,")
                && got.contains("alt=\"图.png\""),
            "{got}"
        );
        assert!(got.contains("[示例站](https://example.com)"), "{got}");
        for bad in [
            ("x", "{}", "{}", "{}"),
            ("[]", "x", "{}", "{}"),
            ("[]", "{}", "x", "{}"),
            ("[]", "{}", "{}", "x"),
        ] {
            assert_eq!(
                super::export_markdown_json(
                    "".into(),
                    bad.0.into(),
                    bad.1.into(),
                    bad.2.into(),
                    bad.3.into(),
                    "{}".into(),
                ),
                ""
            );
        }
        // 空文档合法面恒 BOM+一换行（线 AO），与
        // 失败空串可区分。
        assert_eq!(
            super::export_markdown_json(
                "".into(),
                "[]".into(),
                "{}".into(),
                "{}".into(),
                "{}".into(),
                "{}".into(),
            ),
            "\u{feff}\n"
        );
    }

    #[test]
    fn export_image_options_ffi_contract() {
        // 线 AS：选项 JSON 经 FFI 生效——关时与
        // core 默认逐字节等价、体积优先档产物
        // 更小且 data URL 面正确；非法选项回关。
        let (w, h) = (800usize, 600usize);
        let mut px = vec![0u8; w * h * 3];
        for y in 0..h {
            for x in 0..w {
                let i = (y * w + x) * 3;
                px[i] = ((x * 200) / w) as u8;
                px[i + 1] = ((y * 180) / h) as u8;
                px[i + 2] = 128;
            }
        }
        let mut jpg = Vec::new();
        jpeg_encoder::Encoder::new(&mut jpg, 98)
            .encode(
                &px,
                w as u16,
                h as u16,
                jpeg_encoder::ColorType::Rgb,
            )
            .unwrap();
        let url = format!(
            "data:image/jpeg;base64,{}",
            moment_core::base64::encode(&jpg)
        );
        assert_eq!(
            super::export_image_data_url(url.clone(), "{}".into()),
            url
        );
        assert_eq!(
            super::export_image_data_url(
                url.clone(),
                "bad json".into()
            ),
            url
        );
        let out = super::export_image_data_url(
            url.clone(),
            r#"{"tier":"compact","format":"webp"}"#.into(),
        );
        assert!(out.starts_with("data:image/webp;base64,"), "{out:.60}");
        assert!(out.len() < url.len());
    }

    #[test]
    fn md_single_file_estimate_ffi_contract() {
        // 线 AO：估算 JSON 与 core 面同谓词；非法
        // 入参回空串。
        let doc = serde_json::json!([
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}}
        ]);
        let got = super::md_single_file_estimate_json(
            doc.to_string(),
            "{\"a\":3500000}".into(),
        );
        let v: serde_json::Value =
            serde_json::from_str(&got).unwrap();
        assert_eq!(v["recommendBundle"], true, "{got}");
        assert!(v["bytes"].as_u64().unwrap() > 10_000_000);
        assert_eq!(
            super::md_single_file_estimate_json(
                "bad".into(),
                "{}".into()
            ),
            ""
        );
    }

    #[test]
    fn md_asset_bundle_ffi_contract() {
        // 线 AM：资产包 JSON 与 core 面逐值相等；
        // 导入 plan/commit 临时库往返（资产入店、
        // 笔记新增、fileId 改写）。
        let png: Vec<u8> = {
            let mut v =
                vec![0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A];
            v.extend_from_slice(&[5u8; 12]);
            v
        };
        let data_url = format!(
            "data:image/png;base64,{}",
            moment_core::base64::encode(&png)
        );
        let doc = serde_json::json!([
            {"type":"paragraph","children":[{"text":"正文"}]},
            {"type":"image","attrs":{"fileId":"f1"}}
        ]);
        let files_json = serde_json::json!({
            "f1": {"name": "图.png", "mime": "image/png", "dataUrl": data_url}
        })
        .to_string();
        let labels_json = r#"{"imageNamed":"[图片：{name}]","imagePlain":"[图片]","imgAlt":"图片","attName":"附件","caption":"说明：{caption}"}"#;
        let got = super::export_markdown_asset_bundle_json(
            "资产篇".into(),
            doc.to_string(),
            files_json,
            "{}".into(),
            labels_json.into(),
            "assets/".into(),
            "{}".into(),
        );
        let parsed: serde_json::Value =
            serde_json::from_str(&got).expect("bundle json");
        let md = parsed["markdown"].as_str().expect("markdown");
        assert!(md.contains("](assets/img-"), "{md}");
        let assets = parsed["assets"].as_array().expect("assets");
        assert_eq!(assets.len(), 1);
        assert_eq!(
            assets[0]["dataBase64"].as_str().unwrap(),
            moment_core::base64::encode(&png)
        );
        assert_eq!(
            super::export_markdown_asset_bundle_json(
                "".into(),
                "x".into(),
                "{}".into(),
                "{}".into(),
                "{}".into(),
                "assets/".into(),
                "{}".into(),
            ),
            ""
        );
        // 导入往返：资产包 zip → 临时库。
        let dir = std::env::temp_dir().join(format!(
            "moment-mdasset-ffi-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("bundle.zip");
        let mut entries: Vec<(String, Vec<u8>)> =
            vec![("资产篇.md".into(), md.as_bytes().to_vec())];
        entries.push((
            assets[0]["path"].as_str().unwrap().to_string(),
            png.clone(),
        ));
        std::fs::write(
            &zip_path,
            moment_core::zip_store::build_zip(&entries).unwrap(),
        )
        .unwrap();
        let db_path = dir.join("lib.sqlite3");
        let lib = super::MomentLibrary::open(
            db_path.to_string_lossy().to_string(),
        )
        .expect("open lib");
        let plan_json = lib
            .md_import_plan_zip_json(
                zip_path.to_string_lossy().to_string(),
            )
            .expect("plan");
        let plan: serde_json::Value =
            serde_json::from_str(&plan_json).unwrap();
        assert_eq!(plan["documents"].as_array().unwrap().len(), 1);
        assert_eq!(plan["assets"].as_u64().unwrap(), 1);
        let stats = lib
            .import_md_bundle_zip(
                zip_path.to_string_lossy().to_string(),
                1_700_000_000_000,
            )
            .expect("commit");
        assert!(stats.contains("notes=1"), "{stats}");
        assert!(stats.contains("assets=1"), "{stats}");
        let list = lib.list_memos_json().expect("list");
        assert!(list.contains("资产篇"), "{list}");
        assert!(list.contains("att-md-1700000000000-0"), "{list}");
        assert!(!list.contains("mdasset-asset-"), "{list}");
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn text_sink_ffi_contract() {
        // Phase 3 文本下沉契约锁：19 个新导出逐值 ==
        // core 面（防 FFI 层加第二份规则/预处理分叉），
        // 并以正/负对照锁分叉裁定例（safe_image ASCII
        // 收紧、md_url Unicode 空白、摘要标量截断、
        // 斜杠小写标量口径）。
        for s in ["a&b<c>d\"e'f", "", "纯文本", "&lt;"] {
            assert_eq!(
                super::escape_text(s.into()),
                moment_core::escape_text(s)
            );
            assert_eq!(
                super::escape_attr(s.into()),
                moment_core::escape_attr(s)
            );
        }
        for (input, expect) in [
            ("https://x.y/a.png", "https://x.y/a.png"),
            ("data:image/png;base64,iVBORw0=", "data:image/png;base64,iVBORw0="),
            ("file:///etc/passwd", ""),
            ("data:image/svg+xml;base64,PHN2Zz4=", ""),
            // 分叉裁定：Unicode 字母 base64 载荷收紧
            // 置空（iOS 旧 ExportURLGuard isLetter 放行）。
            ("data:image/png;base64,éé", ""),
            ("javascript:alert(1)", ""),
        ] {
            assert_eq!(super::safe_image_url(input.into()), expect, "{input}");
            assert_eq!(
                super::safe_image_url(input.into()),
                moment_core::safe_image_url(input)
            );
        }
        let v: serde_json::Value = serde_json::from_str(
            &super::split_highlight_json("甲==重点==乙==未闭".into()),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!([
                {"highlight": false, "text": "甲"},
                {"highlight": true, "text": "重点"},
                {"highlight": false, "text": "乙==未闭"},
            ])
        );
        assert_eq!(
            super::strip_markdown_preview(
                "# 标题 #标签 ```x``` 尾".into(),
                "代码块".into(),
                80
            ),
            moment_core::strip_markdown_preview(
                "# 标题 #标签 ```x``` 尾",
                "代码块",
                80
            )
        );
        assert_eq!(
            super::strip_markdown_preview(
                "e\u{301}xy".into(),
                "代码块".into(),
                1
            ),
            "e",
            "标量截断裁定例"
        );
        // 摘要回退序契约（§二.10 收敛）：FFI == core，
        // 段落全空（空 cut）回首标签、非空直出负对照。
        for (cut, tag) in [
            ("正文", Some("#签")),
            ("", Some("#露营")),
            ("", Some("露营")),
            ("", None),
        ] {
            assert_eq!(
                super::summary_fallback(
                    cut.into(),
                    tag.map(String::from),
                    "无更多".into()
                ),
                moment_core::summary_fallback(
                    cut, tag, "无更多"
                )
            );
        }
        assert_eq!(
            super::summary_fallback(
                "".into(),
                Some("露营".into()),
                "无更多".into()
            ),
            "露营"
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::tag_spans_utf16_json("😀 #签 x".into()),
        )
        .unwrap();
        assert_eq!(v, serde_json::json!([[3, 5]]));
        for (n, lang) in [(0u64, "zh-CN"), (10000, "zh-CN"), (999950, "en-US")] {
            assert_eq!(
                super::compact_for(n, lang.into()),
                moment_core::compact_for(n, lang)
            );
        }
        assert_eq!(super::count_label(999950), "1M");
        assert_eq!(super::format_bytes(1536), "1.5 KB");
        assert_eq!(
            super::export_filename("".into(), "md".into(), "笔记".into()),
            "笔记.md"
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::dedupe_filenames_json(
                "[\"a.md\",\"a.md\"]".into(),
            ),
        )
        .unwrap();
        assert_eq!(v, serde_json::json!(["a.md", "a (2).md"]));
        assert_eq!(
            super::dedupe_filenames_json("not json".into()),
            "[]"
        );
        assert_eq!(
            super::merged_markdown_json(
                "[\"# 甲\\n\",\"# 乙\\n\"]".into()
            ),
            "# 甲\n\n---\n\n# 乙\n"
        );
        assert_eq!(super::merged_markdown_json("x".into()), "");
        assert_eq!(super::md_alt("a[b]".into()), "a\\[b\\]");
        assert_eq!(
            super::md_url("a\u{a0}b".into()),
            "a%20b",
            "md_url Unicode 空白裁定例"
        );
        assert_eq!(super::md_fence("a ``` b".into()), "````");
        assert_eq!(super::md_link_text("a[b".into()), "a\\[b");
        assert_eq!(
            super::md_heading_escape("题 #1".into()),
            "题 \\#1"
        );
        assert!(super::att_is_image(
            "a.bin".into(),
            Some("image/png".into())
        ));
        assert!(!super::att_is_image(
            "a.png".into(),
            Some("application/pdf".into())
        ));
        assert!(super::att_is_image("a.heic".into(), None));
        let v: serde_json::Value = serde_json::from_str(
            &super::slash_hl_parts_json(
                "Code Block".into(),
                " BLOCK ".into(),
            ),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({
                "pre": "Code ",
                "mid": "Block",
                "post": "",
            })
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::slash_hl_parts_json(
                "İstanbul".into(),
                "i".into(),
            ),
        )
        .unwrap();
        assert_eq!(v["mid"], serde_json::Value::Null);
        // 斜杠行 FFI 面与 core 面同形：空查询分组 +
        // 最近置顶、查询命中 prefix 标记、登记规则。
        let titles: Vec<(String, String)> =
            moment_core::SLASH_SPECS
                .iter()
                .map(|s| {
                    (s.title_key.to_string(), s.sub_key.to_string())
                })
                .collect();
        let titles_json =
            serde_json::to_string(&titles).unwrap();
        let v: serde_json::Value = serde_json::from_str(
            &super::slash_rows_json(
                "".into(),
                "[\"image\",\"heading\"]".into(),
                titles_json.clone(),
            ),
        )
        .unwrap();
        assert_eq!(v["grouped"], true);
        assert_eq!(v["rows"][0]["head"], "slash.recent");
        assert_eq!(v["rows"][1]["act"], "image");
        assert_eq!(v["rows"][1]["recent"], true);
        assert_eq!(v["rows"][2]["act"], "heading1");
        let v: serde_json::Value = serde_json::from_str(
            &super::slash_rows_json(
                "bt".into(),
                "[]".into(),
                titles_json,
            ),
        )
        .unwrap();
        assert_eq!(v["grouped"], false);
        let hit_acts: Vec<&str> = v["rows"]
            .as_array()
            .unwrap()
            .iter()
            .map(|r| r["act"].as_str().unwrap())
            .collect();
        assert_eq!(hit_acts, ["heading1", "heading2", "heading3"]);
        assert!(v["rows"]
            .as_array()
            .unwrap()
            .iter()
            .all(|r| r["prefix"] == true));
        assert_eq!(
            super::slash_recent_record_json(
                "[\"image\",\"heading\"]".into(),
                "heading1".into(),
            ),
            "[\"heading\",\"image\"]"
        );
        assert_eq!(
            super::slash_recent_record_json(
                "[]".into(),
                "nope".into(),
            ),
            "null"
        );
    }

    #[test]
    fn export_html_ffi_contract() {
        // 导出分臂批契约：FFI 面与 core 面逐值相等
        // （13 臂全覆盖），金值以 core 单测为准。
        assert_eq!(
            super::export_heading_html(9, "note-text note-heading".into(), "题".into()),
            moment_core::export_heading_html(9, "note-text note-heading", "题")
        );
        assert_eq!(
            super::export_paragraph_html("md-para".into(), "文".into()),
            moment_core::export_paragraph_html("md-para", "文")
        );
        assert_eq!(
            super::export_quote_html("引".into(), false),
            moment_core::export_quote_html("引", false)
        );
        assert_eq!(
            super::export_todo_html(true, "✓".into(), "办".into()),
            moment_core::export_todo_html(true, "✓", "办")
        );
        assert_eq!(
            super::export_decorative_divider_html("节".into()),
            moment_core::export_decorative_divider_html("节")
        );
        assert_eq!(
            super::export_list_html(true, 3, vec!["甲".into()]),
            moment_core::export_list_html(true, 3, &["甲".to_string()])
        );
        assert_eq!(
            super::export_img_html("gallery-image".into(), "data:,".into(), "图".into()),
            moment_core::export_img_html("gallery-image", "data:,", "图")
        );
        assert_eq!(
            super::export_media_placeholder_html("占位".into()),
            moment_core::export_media_placeholder_html("占位")
        );
        assert_eq!(
            super::export_callout_html("tip".into(), "提示".into(), "文".into()),
            moment_core::export_callout_html("tip", "提示", "文")
        );
        assert_eq!(
            super::export_code_block_html("a<b".into(), true),
            moment_core::export_code_block_html("a<b", true, None)
        );
        assert_eq!(
            super::export_divider_html(true, false),
            moment_core::export_divider_html(true, false)
        );
        assert_eq!(
            super::export_figure_html("note-media note-image".into(), "<img>".into()),
            moment_core::export_figure_html("note-media note-image", "<img>")
        );
        assert_eq!(
            super::export_gallery_html("画廊".into(), "<img>".into()),
            moment_core::export_gallery_html("画廊", "<img>")
        );
        // 未解析音乐骨架（2026-12-09 裁定）：判定
        // 与模板 FFI 面 == core 面；种子形正例 +
        // 已解析负对照。
        assert!(super::music_card_export_is_skeleton(
            "loading".into(),
            "".into(),
            "https://163cn.tv/7ceoWN8".into(),
            false
        ));
        assert!(!super::music_card_export_is_skeleton(
            "loading".into(),
            "歌名".into(),
            "https://163cn.tv/7ceoWN8".into(),
            false
        ));
        assert_eq!(
            super::export_music_skeleton_html(
                "https://163cn.tv/7ceoWN8".into()
            ),
            moment_core::export_music_skeleton_html(
                "https://163cn.tv/7ceoWN8"
            )
        );
    }

    #[test]
    fn wiki_ffi_contract() {
        // Phase 3b A4 wiki 下沉契约锁：两新导出逐值
        // == core 派生（防 FFI 层加第二份规则/预处理
        // 分叉），并以正/负对照锁分叉裁定例（# 首位
        // 键空、无标题导航可命中、标题 A#B 不被 [[A]]
        // 命中、code 子树不计、单篇 doc 坏值容错）。
        let memos_json = serde_json::json!([
            {"id": "self", "title": "目标", "doc": [
                {"type": "paragraph", "children": [{"text": "见 [[目标]]"}]}
            ]},
            {"id": "a", "title": "来源", "doc": [
                {"type": "paragraph", "children": [{"text": "见 [[目标|别名]] 与 `[[代码内]]`"}]},
                {"type": "code", "children": [{"text": "[[目标]]"}]}
            ]},
            {"id": "b", "title": "坏 doc", "doc": "not-a-doc"},
            {"title": "缺 id", "doc": [
                {"type": "paragraph", "children": [{"text": "[[目标]]"}]}
            ]},
            {"id": "c", "title": "A#B", "doc": []},
            {"id": "d", "title": "无标题", "doc": []},
        ])
        .to_string();
        let ids: serde_json::Value = serde_json::from_str(
            &super::wiki_backlink_ids_json(
                memos_json.clone(),
                "目标".into(),
                "self".into(),
            ),
        )
        .unwrap();
        assert_eq!(ids, serde_json::json!(["a"]));
        // FFI == core：同候选同派生逐值相等。
        let candidates =
            super::parse_wiki_doc_candidates(&memos_json);
        assert_eq!(
            ids,
            serde_json::json!(moment_core::wiki_backlink_ids(
                candidates.iter().map(|(id, doc)| {
                    (id.as_str(), doc.as_slice())
                }),
                "目标",
                "self",
            ))
        );
        // 守卫/非法入参负对照。
        assert_eq!(
            super::wiki_backlink_ids_json(
                memos_json.clone(),
                "无标题".into(),
                "self".into(),
            ),
            "[]"
        );
        assert_eq!(
            super::wiki_backlink_ids_json(
                "not json".into(),
                "目标".into(),
                "self".into(),
            ),
            "[]"
        );
        // 导航：分叉裁定例 + FFI == core。
        assert_eq!(
            super::wiki_nav_match_id_json(
                memos_json.clone(),
                "无标题".into(),
            ),
            Some("d".to_string())
        );
        assert_eq!(
            super::wiki_nav_match_id_json(
                memos_json.clone(),
                "A".into(),
            ),
            None
        );
        assert_eq!(
            super::wiki_nav_match_id_json(
                memos_json.clone(),
                "#x".into(),
            ),
            None
        );
        assert_eq!(
            super::wiki_nav_match_id_json(
                memos_json,
                "目标#锚".into(),
            ),
            Some("self".to_string())
        );
        assert_eq!(
            super::wiki_nav_match_id_json(
                "not json".into(),
                "目标".into(),
            ),
            None
        );
    }

    #[test]
    fn md_toggle_task_ffi_contract() {
        // Phase 3b A5 契约锁：FFI 面逐值 == core 面
        // （防 FFI 层加第二份扫描/预处理分叉），正/负
        // 对照锁分叉裁定例（无空格任务计入、有序续
        // 项逐项计、围栏内伪任务不计、miss 回 None）。
        for (text, ordinal) in [
            ("- [ ] 买菜", 0u32),
            ("- [ ]探针", 0),
            ("1. [ ] 甲\n2. [ ] 乙", 1),
            ("```\n- [ ] 伪\n```\n- [ ] 真", 0),
            ("> - [X] 甲", 0),
            ("- 普通", 0),
            ("- [ ] 甲", 5),
        ] {
            let ffi = super::md_toggle_task_json(
                text.into(),
                ordinal,
            );
            let core = moment_core::md_toggle_task(
                text,
                ordinal as usize,
            );
            match (ffi, core) {
                (None, None) => {}
                (Some(json), Some(out)) => {
                    let v: serde_json::Value =
                        serde_json::from_str(&json).unwrap();
                    assert_eq!(v["text"], out.text, "{text}");
                    assert_eq!(
                        v["flipAt"].as_u64().unwrap(),
                        out.flip_at as u64,
                        "{text}"
                    );
                    assert_eq!(v["done"], out.done, "{text}");
                }
                (ffi, core) => panic!(
                    "FFI/core 分叉 {text} ord={ordinal}: \
                     ffi={ffi:?} core={core:?}"
                ),
            }
        }
        // 裁定例逐字锚（不只与 core 自比）。
        let v: serde_json::Value = serde_json::from_str(
            &super::md_toggle_task_json(
                "1. [ ] 甲\n2. [ ] 乙".into(),
                1,
            )
            .unwrap(),
        )
        .unwrap();
        assert_eq!(v["text"], "1. [ ] 甲\n2. [x] 乙");
        assert_eq!(v["done"], true);
        assert!(super::md_toggle_task_json(
            "- [] 甲".into(),
            0
        )
        .is_none());
    }

    #[test]
    fn weather_export_ffi_contract() {
        // A6 天气下沉 + 导出可达件契约锁：13 个新导出
        // 逐值 == core 面（防 FFI 层第二份规则），正/
        // 负对照锁分叉裁定例（彩云 trim、和风 text 缺
        // 失/浮点 temp、卡链收紧、ZIP 往返）。
        assert_eq!(
            super::weather_cond_key("CLEAR_DAY".into()).as_deref(),
            Some("weather.cond.clear")
        );
        assert_eq!(super::weather_cond_key("NOPE".into()), None);
        assert_eq!(super::weather_city_to_cn("Beijing".into()), "北京");
        assert_eq!(super::weather_city_to_cn("Paris".into()), "Paris");
        assert_eq!(super::weather_qweather_lang("zh-TW".into()), "zh-hant");
        assert_eq!(super::weather_qweather_lang("zh-CN".into()), "zh");
        assert_eq!(
            super::weather_compose_city(
                "广州".into(),
                "天河".into(),
                "zh-CN".into()
            ),
            moment_core::weather::compose_city("广州", "天河", "zh-CN")
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_caiyun(
                " MYCALLBACK({\"status\":\"ok\",\"result\":{\"realtime\":{\"temperature\":-12.5,\"skycon\":\"LIGHT_SNOW\"}}}) "
                    .into(),
            ),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({
                "kind": "ok", "temp": -12,
                "condKey": "weather.cond.light_snow",
                "condition": "",
                "forecast": {
                    "high": null, "low": null, "hourly": [],
                },
            }),
            "彩云 trim + Math.round 裁定例"
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_caiyun(
                "MYCALLBACK({\"status\":\"failed\"})".into(),
            ),
        )
        .unwrap();
        assert_eq!(v, serde_json::json!({ "kind": "rejected" }));
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_caiyun("garbage".into()),
        )
        .unwrap();
        assert_eq!(v, serde_json::json!({ "kind": "invalid" }));
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_qweather_now(
                "{\"code\":\"200\",\"now\":{\"temp\":\"12\",\"text\":\"晴\"}}"
                    .into(),
            ),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({
                "kind": "ok", "temp": 12, "condition": "晴",
            })
        );
        for (json, kind) in [
            ("{\"code\":\"403\"}", "rejected"),
            ("{\"code\":\"500\"}", "badCode"),
            ("{\"code\":\"200\"}", "missingNow"),
            // 分叉裁定：text 缺失判 badText。
            ("{\"code\":\"200\",\"now\":{\"temp\":\"12\"}}", "badText"),
            // 分叉裁定：浮点 temp 判 badTemp。
            (
                "{\"code\":\"200\",\"now\":{\"temp\":12.7,\"text\":\"晴\"}}",
                "badTemp",
            ),
            ("not json", "badCode"),
        ] {
            let v: serde_json::Value = serde_json::from_str(
                &super::weather_parse_qweather_now(json.into()),
            )
            .unwrap();
            assert_eq!(v["kind"], kind, "{json}");
        }
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_qweather_geo(
                "{\"code\":\"200\",\"location\":[{\"name\":\"天河\",\"adm2\":\"广州\"}]}"
                    .into(),
                "zh-CN".into(),
            ),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({ "city": "广州天河", "code": "200" })
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_qweather_geo(
                "{\"code\":\"404\"}".into(),
                "zh-CN".into(),
            ),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({ "city": null, "code": "404" })
        );
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_ipapi(
                "{\"city\":\"Guangzhou\",\"region\":\"Guangdong\",\"latitude\":23.1,\"longitude\":113.2}"
                    .into(),
            ),
        )
        .unwrap();
        assert_eq!(v["city"], "Guangzhou Guangdong");
        assert_eq!(v["lat"], 23.1);
        assert_eq!(v["lng"], 113.2);
        let v: serde_json::Value = serde_json::from_str(
            &super::weather_parse_ipapi("{}".into()),
        )
        .unwrap();
        assert_eq!(
            v,
            serde_json::json!({ "city": "", "lat": null, "lng": null })
        );
        // ZIP：FFI 产物与 core 直调逐字节相等（同入参
        // 同字节），不等长抛错（负对照）。
        let names = vec!["甲.md".to_string(), "b.html".to_string()];
        let datas = vec![b"# \xe7\x94\xb2\n".to_vec(), b"<p>x</p>".to_vec()];
        let via_ffi =
            super::build_zip(names.clone(), datas.clone()).unwrap();
        let entries: Vec<(String, Vec<u8>)> =
            names.into_iter().zip(datas).collect();
        assert_eq!(
            via_ffi,
            moment_core::zip_store::build_zip(&entries).unwrap()
        );
        assert!(super::build_zip(
            vec!["a.md".into()],
            vec![]
        )
        .is_err());
        assert_eq!(
            super::md_wrap_marks("文".into(), true, false, false, true),
            moment_core::md_wrap_marks("文", true, false, false, true)
        );
        assert_eq!(super::md_wrap_marks("".into(), true, true, true, true), "");
        assert_eq!(super::md_quote_lines("甲\n乙".into()), "> 甲\n> 乙");
        assert_eq!(
            super::join_md_document_json("[\"# 题\",\"正文\"]".into()),
            "# 题\n\n正文\n"
        );
        assert_eq!(super::join_md_document_json("x".into()), "\n");
        assert_eq!(
            super::safe_http_only_url("https://example.com".into()),
            "https://example.com"
        );
        assert_eq!(super::safe_http_only_url("mailto:a@b.c".into()), "");
        assert_eq!(
            super::safe_http_only_url("/rel".into()),
            moment_core::safe_http_only_url("/rel")
        );
    }

    #[test]
    fn checksum_contract_matches_bindings() {
        // UniFFI 契约（防回归）：库侧 checksum 必须与
        // apps/ios/bindings/moment_ffi.swift 内的期望值
        // 逐个相等。UniFFI 的 checksum 把导出函数的文
        // 档注释也计入哈希——改签名、改参数、哪怕只改
        // 注释，都会变；bindings 不重生，真机首次 FFI
        // 调用即在 uniffiEnsureInitialized 断言闪退
        // （0.9.17 真机实证）。改本 crate 导出面后须重
        // 跑 bindgen 回拷 bindings，并同步更新此表。
        // 血统：md_parse_json 31673 → 49460（2026-12-05
        // 公式源区间线：仅其文档注释补 start/end 字段说
        // 明，签名不变；bindgen 实测新值回填）。
        // 2026-12-07 P2 链接协议白名单线：新增
        // safe_http_url（60498）一条，其余 32 项逐值
        // 不变（同一导出面重生成、零漂移实证）。
        // 2026-12-07 重构 C1 规则单源线：新增
        // looks_like_math_expression / slash_specs_json
        // 两条（合计 35 项），其余 33 项逐值不变。
        // 2026-12-07 Phase 3 文本下沉：新增 19 条
        // （A1 转义/图片白名单/高亮切分 4、A2 摘要/
        // 标签区间 2、A3 格式化/导出小件 11、A7 判图/
        // 斜杠高亮 2），合计 52 项，其余 33 项逐值不
        // 变（bindgen 重生 diff 零删除实证）。
        // 2026-12-07 波次 2 退役清零：删公式 MathML
        // 过桥函数（iOS 已走 MathJax、零调用，core
        // 本体 Web 仍消费）与阶段 0 自检链（生产与
        // Bridge 零调用）两条，合计 33 项，其余逐值
        // 不变（bindgen 重生实证）。
        // 2026-12-08 Phase 3b A5 任务翻转下沉：新增
        // md_toggle_task_json 一条，合计 57 项，其余
        // 56 项逐值不变（bindgen 重生实证）。
        // 2026-12-07 Phase 4 消融合流：新增回收四函
        // 数（recycle_commit_verdict/latest_id/
        // registration_order/autopurge_plan；格式化
        // 两函数已由 Phase 3 先行、本批重复实现合流
        // 销账），合计 56 项，其余 52 项逐值不变
        // （bindgen 重生实证）。
        // 2026-12-08 Phase 3b A4 wiki +2、A5 任务
        // 翻转 +1、A6 天气八+导出五 +13，56→72；
        // ios_sync store_attachment +1、摘要回退
        // summary_fallback +1 至 74。
        // 2026-12-08 导出整链合流：MD 整链
        // export_markdown_json +1、斜杠行/登记
        // slash_rows_json/slash_recent_record_json
        // 2026-12-09 任务36 真流式：新增
        // store_attachment_file/attachment_to_file
        // 两条，90→92，其余逐值不变（bindgen
        // 重生 diff 纯新增实证）。
        // 2026-12-09 未解析音乐骨架：新增
        // music_card_export_is_skeleton（46873）/
        // export_music_skeleton_html（23514）两
        // 条，92→94，其余逐值不变（bindgen 重生
        // diff 纯新增实证）。
        // 2026-12-17 导出下沉 A：新增卡臂四函数
        // （export_link_card_html 51445 /
        // export_file_card_html 9966 /
        // export_img_text_html 27106 /
        // export_video_html 20781），100→104；
        // export_markdown_json 签名瘦身（删
        // card_blocks_json 注入参）checksum
        // 30654→6272，其余逐值不变（bindgen 重
        // 生 diff 纯增量 + 本项实证）。
        // 2026-12-14 线 I3 标记文法单源：新增
        // inline_mark_spans_json（42690）/
        // marked_children_json（51582）两条，94→96，
        // 其余逐值不变（bindgen 重生 diff 纯新增实证）。
        // +2 至 76（低风险线 ZIP 重复面
        // multi_export_zip 销账删除、统一 main
        // build_zip 形，core 取 STORED 确定性口
        // 径）；HTML 导出块模板十三 +13 至 90。
        // 2026-12-19 线 AM MD 资产包：新增
        // export_markdown_asset_bundle_json
        // （27759）/ import_md_bundle_zip（34207）/
        // md_import_plan_zip_json（59264）三条，
        // 104→107，其余逐值不变（bindgen 重生 diff
        // 纯新增实证）。2026-12-19 线 AO 单文件
        // 估算：新增 md_single_file_estimate_json
        // （51711），107→108。
        unsafe {
            use crate::*;
            assert_eq!(uniffi_moment_ffi_checksum_func_md_classify(), 9200);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_is_block_preview(), 52026);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_parse_json(), 49460);
            assert_eq!(uniffi_moment_ffi_checksum_func_inline_mark_spans_json(), 42690);
            assert_eq!(uniffi_moment_ffi_checksum_func_marked_children_json(), 51582);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_toggle_task_json(), 8607);
            assert_eq!(uniffi_moment_ffi_checksum_func_safe_http_url(), 60498);
            assert_eq!(uniffi_moment_ffi_checksum_func_looks_like_math_expression(), 21206);
            assert_eq!(uniffi_moment_ffi_checksum_func_slash_specs_json(), 61043);
            assert_eq!(uniffi_moment_ffi_checksum_func_recycle_commit_verdict(), 33558);
            assert_eq!(uniffi_moment_ffi_checksum_func_recycle_latest_id(), 45635);
            assert_eq!(uniffi_moment_ffi_checksum_func_recycle_registration_order(), 33217);
            assert_eq!(uniffi_moment_ffi_checksum_func_recycle_autopurge_plan(), 1516);
            assert_eq!(uniffi_moment_ffi_checksum_func_att_is_image(), 36810);
            assert_eq!(uniffi_moment_ffi_checksum_func_compact_for(), 17486);
            assert_eq!(uniffi_moment_ffi_checksum_func_count_label(), 34581);
            assert_eq!(uniffi_moment_ffi_checksum_func_dedupe_filenames_json(), 19103);
            assert_eq!(uniffi_moment_ffi_checksum_func_escape_attr(), 20495);
            assert_eq!(uniffi_moment_ffi_checksum_func_escape_text(), 46407);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_filename(), 10377);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_callout_html(), 10338);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_code_block_html(), 31404);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_decorative_divider_html(), 25492);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_divider_html(), 55359);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_figure_html(), 22783);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_gallery_html(), 54838);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_music_skeleton_html(), 23514);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_link_card_html(), 51445);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_link_card_html_styled(), 10086);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_card_layout_css(), 59954);
            assert_eq!(uniffi_moment_ffi_checksum_func_card_layout_tokens_json(), 21403);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_file_card_html(), 9966);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_img_text_html(), 27106);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_video_html(), 20781);
            assert_eq!(uniffi_moment_ffi_checksum_func_music_card_export_is_skeleton(), 46873);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_heading_html(), 46531);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_img_html(), 52138);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_list_html(), 14468);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_media_placeholder_html(), 40149);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_paragraph_html(), 1795);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_quote_html(), 56903);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_todo_html(), 52028);
            assert_eq!(uniffi_moment_ffi_checksum_func_format_bytes(), 1634);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_alt(), 20066);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_fence(), 59776);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_heading_escape(), 1498);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_link_text(), 1462);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_url(), 13825);
            assert_eq!(uniffi_moment_ffi_checksum_func_merged_markdown_json(), 6934);
            assert_eq!(uniffi_moment_ffi_checksum_func_safe_image_url(), 3141);
            assert_eq!(uniffi_moment_ffi_checksum_func_slash_hl_parts_json(), 54531);
            assert_eq!(uniffi_moment_ffi_checksum_func_slash_rows_json(), 55388);
            assert_eq!(uniffi_moment_ffi_checksum_func_slash_recent_record_json(), 10708);
            assert_eq!(uniffi_moment_ffi_checksum_func_split_highlight_json(), 39192);
            assert_eq!(uniffi_moment_ffi_checksum_func_strip_markdown_preview(), 58999);
            assert_eq!(uniffi_moment_ffi_checksum_func_summary_fallback(), 2933);
            assert_eq!(uniffi_moment_ffi_checksum_func_tag_spans_utf16_json(), 59640);
            assert_eq!(uniffi_moment_ffi_checksum_func_wiki_backlink_ids_json(), 7006);
            assert_eq!(uniffi_moment_ffi_checksum_func_wiki_nav_match_id_json(), 65033);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_cond_key(), 4545);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_city_to_cn(), 2203);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_qweather_lang(), 36812);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_compose_city(), 28761);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_parse_caiyun(), 59350);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_parse_qweather_now(), 2258);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_parse_qweather_forecast(), 27965);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_parse_qweather_geo(), 28931);
            assert_eq!(uniffi_moment_ffi_checksum_func_weather_parse_ipapi(), 38409);
            assert_eq!(uniffi_moment_ffi_checksum_func_build_zip(), 63974);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_markdown_json(), 45916);
            assert_eq!(uniffi_moment_ffi_checksum_func_export_markdown_asset_bundle_json(), 61758);
            // 线 AS：两导出函数增 options_json 参
            // + 新增 export_image_data_url，108→109。
            assert_eq!(uniffi_moment_ffi_checksum_func_export_image_data_url(), 26895);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_single_file_estimate_json(), 51711);
            // 2026-12-09 行内原子一期 core：新增
            // inline_atom_md_line_children_json/
            // paragraph_sources_json 两条，94→96，
            // 其余逐值不变。
            assert_eq!(uniffi_moment_ffi_checksum_func_inline_atom_md_line_children_json(), 54084);
            assert_eq!(uniffi_moment_ffi_checksum_func_paragraph_sources_json(), 52095);
            assert_eq!(uniffi_moment_ffi_checksum_func_is_kv_chip(), 60130);
            assert_eq!(uniffi_moment_ffi_checksum_func_is_runin_lead_text(), 42556);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_wrap_marks(), 11226);
            assert_eq!(uniffi_moment_ffi_checksum_func_md_quote_lines(), 22300);
            assert_eq!(uniffi_moment_ffi_checksum_func_join_md_document_json(), 59500);
            assert_eq!(uniffi_moment_ffi_checksum_func_safe_http_only_url(), 40097);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_data(), 25960);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_to_file(), 50541);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_names_json(), 62152);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_types_json(), 51632);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_ids_json(), 4235);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_attachment_sizes_json(), 48777);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_avatar_data(), 12219);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_apply_merge_backup(), 39874);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_cancel_merge_backup(), 58975);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_export_backup(), 8333);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_get_meta(), 56715);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_import_backup(), 981);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_import_md_bundle_zip(), 34207);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_library_hash(), 36935);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_list_memos_json(), 24023);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_md_import_plan_zip_json(), 59264);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_memo_content_sizes_json(), 21746);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_memo_count(), 6449);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_preview_merge_backup(), 23702);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_put_attachment(), 48503);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_reclaim_orphans(), 16230);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_remove_meta(), 52231);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_remove_memo(), 26537);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_search_ids_json(), 39728);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_set_avatar(), 26285);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_set_meta(), 6558);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_store_attachment(), 27467);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_store_attachment_file(), 25823);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_upsert_memo_json(), 56811);
            assert_eq!(uniffi_moment_ffi_checksum_method_momentlibrary_validate_backup(), 63050);
            assert_eq!(uniffi_moment_ffi_checksum_constructor_momentlibrary_open(), 39671);
            assert_eq!(uniffi_moment_ffi_checksum_constructor_momentlibrary_open_readonly(), 7751);
        }
    }

    #[test]
    fn merge_trio_roundtrip_via_ffi() {
        // 合并三方法往返（P-05）：预览 JSON 形态与
        // Swift Decodable 对齐（camelCase 字段）、
        // apply 统计行键齐、cancel 后 apply 报错。
        use std::collections::BTreeMap;
        fn pkg(titles: Vec<(&str, &str)>) -> Vec<u8> {
            let memos: Vec<moment_core::Memo> = titles
                .into_iter()
                .map(|(id, body)| moment_core::Memo {
                    id: moment_core::Id(id.to_string()),
                    title: Some(format!("T-{id}")),
                    created_at: moment_core::Timestamp(
                        "2026-01-01T00:00:00.000Z".to_string(),
                    ),
                    updated_at: moment_core::Timestamp(
                        "2026-01-01T00:00:00.000Z".to_string(),
                    ),
                    doc: vec![moment_core::Node {
                        text: Some(body.to_string()),
                        ..Default::default()
                    }],
                    ..Default::default()
                })
                .collect();
            let backup = moment_core::BackupFile {
                version: 2,
                exported_at: None,
                memos,
                avatars: None,
                seed_demo_backfilled: false,
                seed_mix_appended: false,
                seed_studio_appended: false,
            };
            let manifest = moment_core::Manifest {
                version: 1,
                attachments: BTreeMap::new(),
            };
            // 流式写出单点（主干合并批：整包 API 已退役）
            moment_core::write_backup_zip_to(
                std::io::Cursor::new(Vec::new()),
                &backup,
                &manifest,
                None,
                &mut BTreeMap::new(),
            )
            .unwrap()
            .into_inner()
        }
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-merge-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let db = dir.join("lib.sqlite3");
        let _ = std::fs::remove_file(&db);
        let lib = super::MomentLibrary::open(db.to_string_lossy().into_owned()).unwrap();
        let cur_zip = dir.join("cur.zip");
        std::fs::write(&cur_zip, pkg(vec![("a", "cur-a"), ("b", "shared")])).unwrap();
        lib.import_backup(cur_zip.to_string_lossy().into_owned()).unwrap();
        let bak_zip = dir.join("bak.zip");
        std::fs::write(
            &bak_zip,
            pkg(vec![("a", "bak-a"), ("b", "shared"), ("c", "new-c")]),
        )
        .unwrap();

        let preview_json = lib
            .preview_merge_backup(
                bak_zip.to_string_lossy().into_owned(),
                "(from backup)".to_string(),
            )
            .unwrap();
        let v: serde_json::Value =
            serde_json::from_str(&preview_json).unwrap();
        assert_eq!(v["newMemos"][0]["id"], "c");
        assert_eq!(v["identicalCount"], 1);
        assert_eq!(v["conflicts"][0]["id"], "a");
        assert_eq!(v["conflicts"][0]["copyTitle"], "T-a(from backup)");

        let stats = lib.apply_merge_backup().unwrap();
        assert!(stats.contains("added=1"), "{stats}");
        assert!(stats.contains("copies=1"), "{stats}");
        assert!(stats.contains("identical=1"), "{stats}");
        assert_eq!(lib.memo_count().unwrap(), 4);

        // 取消路径：再预览后 cancel，apply 如实报错。
        lib.preview_merge_backup(
            bak_zip.to_string_lossy().into_owned(),
            "(from backup)".to_string(),
        )
        .unwrap();
        lib.cancel_merge_backup().unwrap();
        assert!(lib.apply_merge_backup().is_err());
        assert_eq!(lib.memo_count().unwrap(), 4);
        drop(lib);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn meta_roundtrip_via_ffi() {
        // 库内 meta 三方法往返（种子标记的原生判定
        // 面）：缺失读 None、写后读回、删后回 None。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-meta-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let db = dir.join("meta.sqlite3");
        let _ = std::fs::remove_file(&db);
        let lib = super::MomentLibrary::open(db.to_string_lossy().into_owned()).unwrap();
        let key = "moment_seed_demo_backfill_v1".to_string();
        assert_eq!(lib.get_meta(key.clone()).unwrap(), None);
        lib.set_meta(key.clone(), "1".to_string()).unwrap();
        assert_eq!(lib.get_meta(key.clone()).unwrap(), Some("1".to_string()));
        lib.remove_meta(key.clone()).unwrap();
        assert_eq!(lib.get_meta(key).unwrap(), None);
        drop(lib);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn readonly_constructor_opens_existing_db() {
        // S4 只读句柄：既有库可读回计数/列表，写经
        // SQLite 层失败；不存在路径如实报错（Swift
        // 门面据此回退副本模式）。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-ro-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("t.db").to_string_lossy().into_owned();
        let lib = super::MomentLibrary::open(path.clone()).unwrap();
        lib.upsert_memo_json(
            r#"{"id":"m1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#
                .into(),
        )
        .unwrap();
        drop(lib);
        let ro = super::MomentLibrary::open_readonly(path).unwrap();
        assert_eq!(ro.memo_count().unwrap(), 1);
        assert!(ro.list_memos_json().unwrap().contains("m1"));
        assert!(ro
            .upsert_memo_json(
                r#"{"id":"m2","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#
                    .into(),
            )
            .is_err());
        let missing = dir.join("nope.db").to_string_lossy().into_owned();
        assert!(super::MomentLibrary::open_readonly(missing).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn open_renormalizes_stale_stamp_and_reports() {
        // C3-4 负对照：原生开库须做整库重归一——戳落后
        // 的库经 MomentLibrary::open 后戳升至现行、报告
        // 落 meta 供 Swift 记 Diag。旧形态 ffi open 不归
        // 一，戳永停旧值。
        let dir = std::env::temp_dir().join(format!(
            "moment-ffi-renorm-{}",
            std::process::id()
        ));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let db = dir.join("lib.sqlite3");
        {
            let mut store = moment_storage::Store::open(&db).unwrap();
            let memo: moment_core::Memo = serde_json::from_str(
                r#"{"id":"m1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
            )
            .unwrap();
            store.upsert_memo(&memo).unwrap();
            store.set_meta("normalize_version", "0").unwrap();
        }
        let lib = super::MomentLibrary::open(
            db.to_string_lossy().into_owned(),
        )
        .unwrap();
        assert_eq!(
            lib.get_meta("normalize_version".to_string())
                .unwrap()
                .as_deref(),
            Some(
                moment_storage::NORMALIZE_VERSION
                    .to_string()
                    .as_str()
            ),
            "开库归一须升戳"
        );
        let report = lib
            .get_meta("renormalize_last_report".to_string())
            .unwrap()
            .expect("renormalize report in meta");
        assert!(report.contains("changes="), "{report}");
        assert!(report.contains("quarantined="), "{report}");
        assert!(!report.contains("error="), "{report}");
        assert_eq!(lib.memo_count().unwrap(), 1);
        drop(lib);
        let _ = std::fs::remove_dir_all(&dir);
    }

}

