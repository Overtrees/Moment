//! Web 持久层：IndexedDB（库 moment-web，v2；2026-11-26
//! 改名前为 mynote-web，存量在首次开库时整库搬运，见
//! migrate_legacy_db）。
//! - kv 店：manifest_raw、backup_meta（BackupFile 去 memos 的
//!   信封 JSON）、memos_order（篇目顺序的 id 数组 JSON）。
//!   旧形态 memos_json 全量键仅作存量拆条迁移的来源，迁移
//!   成功后删除（见 load_state）。
//! - memos 店：memo id → 单篇序列化 JSON（分条存储）。编辑
//!   保存只写变更条 + 删条，消除整库序列化/写回的写放大。
//! - attachments 店：id → Blob 本体（任务36 真流式：
//!   File/导入合成 Blob 直落、浏览器落盘，JS/WASM 堆
//!   不整驻留；存量 Uint8Array 双读兼容、读时包 Blob）
//! 导入语义与原生端一致：包先经 core 完整校验，落库是横跨
//! kv+memos+attachments 三店的单事务全量替换，任一失败整
//! 体回滚（save_all）。

use moment_core::BackupFile;
use wasm_bindgen::prelude::*;
use wasm_bindgen::JsCast;
use wasm_bindgen_futures::JsFuture;
use web_sys::{
    IdbDatabase, IdbObjectStore, IdbOpenDbRequest, IdbRequest, IdbTransaction,
    IdbTransactionMode,
};

const DB_NAME: &str = "moment-web";
/// 改名前旧库名：仅作存量搬运来源，搬运成功即删库，
/// 搬运失败本会话回退用旧名（见 migrate_legacy_db）。
const LEGACY_DB_NAME: &str = "mynote-web";
const DB_VERSION: u32 = 2;
const KV: &str = "kv";
const MEMOS: &str = "memos";
const ATT: &str = "attachments";
const KEY_MANIFEST: &str = "manifest_raw";
const KEY_META: &str = "backup_meta";
const KEY_ORDER: &str = "memos_order";
const KEY_LEGACY: &str = "memos_json";

fn request_promise(req: &IdbRequest) -> js_sys::Promise {
    let req = req.clone();
    // 已完成请求先认账：批量发请求后逐个 await 时，后发
    // 请求可能在挂处理器前已派发 success（WebKit 批量
    // 派发实测：导入事务 16 请求挂死、Chromium 未复现，
    // 2026-12-20 线 AW 实证）——事件只派发一次，迟挂
    // 处理器永不触发。readyState=done 时直接取结果/错误。
    if req.ready_state() == web_sys::IdbRequestReadyState::Done {
        return match req.error() {
            Ok(Some(err)) => js_sys::Promise::reject(&JsValue::from(err)),
            _ => js_sys::Promise::resolve(&req.result().unwrap_or_default()),
        };
    }
    js_sys::Promise::new(&mut |resolve, reject| {
        let r1 = req.clone();
        let onsuccess = Closure::once_into_js(move |_: JsValue| {
            let _ = resolve.call1(&JsValue::UNDEFINED, &r1.result().unwrap_or_default());
        });
        let r2 = req.clone();
        let onerror = Closure::once_into_js(move |_: JsValue| {
            let err = r2
                .error()
                .ok()
                .flatten()
                .map(JsValue::from)
                .unwrap_or_default();
            let _ = reject.call1(&JsValue::UNDEFINED, &err);
        });
        req.set_onsuccess(Some(onsuccess.unchecked_ref()));
        req.set_onerror(Some(onerror.unchecked_ref()));
    })
}

async fn await_req(req: &IdbRequest) -> Result<JsValue, JsValue> {
    JsFuture::from(request_promise(req)).await
}

/// 开库有界等待（fix_web_boot_slow_hang）：IDB open 在
/// Safari 上可无 success/error/blocked 任一事件永久挂起
/// （登记项「IDB open 无超时」），且启动链每启必经
/// （降级标记读）——无界即开屏动效走完后无限卡死。
/// open/delete 请求统一 4s 上限 + onblocked 即刻拒绝：
/// 超时只判「本次开库不可达」走既有降级/跳过面，不判
/// 数据不存在（调用方口径不变）；写事务不设超时（超时
/// ≠ 回滚，误报失败比慢更伤数据面）。
const OPEN_TIMEOUT_MS: i32 = 4000;

async fn await_open_req(req: &IdbOpenDbRequest, what: &str) -> Result<JsValue, JsValue> {
    let req_js: &IdbRequest = req.as_ref();
    let inner = request_promise(req_js);
    let what = what.to_string();
    // 超时后迟到成功的连接必须关掉：竞速拒绝不取消底层
    // 请求，迟到连接若泄漏不关，会永久堵住同库后续
    // delete（等全部连接关闭）与排队其后的 open——
    // WebKit 实测导入附件时 legacy-probe/delete/moment-web
    // 连环超时后整会话写死（2026-12-20 线 AW 实证）。
    let timed_out = std::rc::Rc::new(std::cell::Cell::new(false));
    // 落定即清超时计时器：不清则每次成功开库 4s 后误报
    // 一行 open timeout（2026-12-20 线 AW 实证：成功开库
    // 与误报行同现，误导排查）。
    let timer_id = std::rc::Rc::new(std::cell::Cell::new(0i32));
    let raced = js_sys::Promise::new(&mut |resolve, reject| {
        let clear_timer = |id: &std::rc::Rc<std::cell::Cell<i32>>| {
            if id.get() != 0 {
                if let Some(w) = web_sys::window() {
                    w.clear_timeout_with_handle(id.get());
                }
            }
        };
        let r = resolve.clone();
        let to_ok = timed_out.clone();
        let tid_ok = timer_id.clone();
        let on_ok = Closure::once(move |v: JsValue| {
            clear_timer(&tid_ok);
            if to_ok.get() {
                if let Ok(db) = v.clone().dyn_into::<IdbDatabase>() {
                    db.close();
                }
                return;
            }
            let _ = r.call1(&JsValue::UNDEFINED, &v);
        });
        let rj = reject.clone();
        let tid_err = timer_id.clone();
        let on_err = Closure::once(move |v: JsValue| {
            clear_timer(&tid_err);
            let _ = rj.call1(&JsValue::UNDEFINED, &v);
        });
        let _ = inner.then2(&on_ok, &on_err);
        // then2 只借用闭包注册回调，须泄漏保活至回调触发
        // （once 语义触发后自释放）；不泄漏则回调时闭包
        // 已 drop、承诺永不落定（探针实证）。
        std::mem::forget(on_ok);
        std::mem::forget(on_err);
        if let Some(w) = web_sys::window() {
            let rj2 = reject.clone();
            let what2 = what.clone();
            let to2 = timed_out.clone();
            let on_timeout = Closure::once_into_js(move || {
                to2.set(true);
                crate::diag::log_warn(
                    "IDB",
                    &format!("open timeout what={what2} after {OPEN_TIMEOUT_MS}ms src=idb"),
                );
                let _ = rj2.call1(
                    &JsValue::UNDEFINED,
                    &JsValue::from_str("idb open timeout"),
                );
            });
            if let Ok(id) = w.set_timeout_with_callback_and_timeout_and_arguments_0(
                on_timeout.unchecked_ref(),
                OPEN_TIMEOUT_MS,
            ) {
                timer_id.set(id);
            }
        }
    });
    // blocked = 另一连接持旧版本不放：即刻拒绝并记行，
    // 不等满超时（连接复用后本页不再自堵，见 open_db）。
    let req_b = req.clone();
    let on_blocked = Closure::once_into_js(move |_: JsValue| {
        crate::diag::log_warn("IDB", "open blocked by another connection src=idb");
        let _ = req_b;
    });
    req.set_onblocked(Some(on_blocked.unchecked_ref()));
    JsFuture::from(raced).await
}

/// 事务完成承诺：complete resolve、abort/error reject。多店
/// 单事务的落盘点以此为准（单个 request 成功不等于已提交）。
fn tx_promise(tx: &IdbTransaction) -> js_sys::Promise {
    let tx = tx.clone();
    js_sys::Promise::new(&mut |resolve, reject| {
        let oncomplete = Closure::once_into_js(move |_: JsValue| {
            let _ = resolve.call0(&JsValue::UNDEFINED);
        });
        tx.set_oncomplete(Some(oncomplete.unchecked_ref()));
        // abort/error 以 tx.error() 原样拒绝（任务36）：
        // QuotaExceededError 等 DOMException 名须保真到
        // 调用方分类（存储不足明确报错），旧形态吞成
        // "tx aborted" 字符串使提交期配额满不可分类。
        let tx_a = tx.clone();
        let r = reject.clone();
        let onabort = Closure::once_into_js(move |_: JsValue| {
            let err = tx_a
                .error()
                .map(JsValue::from)
                .unwrap_or_else(|| JsValue::from_str("tx aborted"));
            let _ = r.call1(&JsValue::UNDEFINED, &err);
        });
        tx.set_onabort(Some(onabort.unchecked_ref()));
        let tx_e = tx.clone();
        let onerror = Closure::once_into_js(move |_: JsValue| {
            let err = tx_e
                .error()
                .map(JsValue::from)
                .unwrap_or_else(|| JsValue::from_str("tx error"));
            let _ = reject.call1(&JsValue::UNDEFINED, &err);
        });
        tx.set_onerror(Some(onerror.unchecked_ref()));
    })
}

async fn await_tx(tx: &IdbTransaction) -> Result<(), JsValue> {
    JsFuture::from(tx_promise(tx)).await.map(|_| ())
}

/// 请求批 + 事务完成同等：事务完成处理器须在 await 任一
/// 请求前挂好——逐个 await 请求后才挂 tx 处理器时，
/// WebKit 可在末请求 success 同批派发 tx complete，
/// 迟挂处理器永不触发、整笔挂死（2026-12-20 线 AW
/// 实证：导入事务 reqs 全过、tx 永不落定）。
async fn await_reqs_tx(reqs: &[IdbRequest], tx: &IdbTransaction) -> Result<(), JsValue> {
    let tx_done = tx_promise(tx);
    for r in reqs {
        await_req(r).await?;
    }
    JsFuture::from(tx_done).await.map(|_| ())
}

/// 本会话实际库名（改名搬运只跑一次）：搬运成功或无存量
/// 用新名，搬运失败回退旧名、下次启动重试。
static RESOLVED_NAME: std::sync::OnceLock<&'static str> = std::sync::OnceLock::new();

thread_local! {
    /// 连接复用单点（fix_web_boot_slow_hang）：此前每次
    /// 操作新开连接且从不 close，启动链一启串行开 3 次
    /// （旧库探针 + 标记读 + 后续操作各开），悬空连接还
    /// 会堵版本升级（blocked）。现全会话共用一条连接，
    /// versionchange 时主动关并清槽（下次操作重开）。
    static CONN: std::cell::RefCell<Option<IdbDatabase>> =
        const { std::cell::RefCell::new(None) };
    /// 开库失败冷却（负缓存）：IDB 挂起面下启动链多处
    /// 操作各自 open_db，无冷却则每处串行付满 4s 超时
    /// 叠加成数十秒（探针挂起注入实证）。失败后 30s 内
    /// 直接回错走既有降级面，冷却后允许重试自愈。
    static OPEN_FAIL_AT: std::cell::Cell<f64> = const { std::cell::Cell::new(0.0) };
    /// 开库单飞（2026-12-20 线 AW 实证）：并发 open_db
    /// 各自跑改名搬运，两路 probe/delete/open 同库排队
    /// 互堵、超时后迟到连接泄漏堵死删除队列。单飞后
    /// 后到者等首路落定再认 CONN/冷却账，不重复开库。
    static OPENING: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

async fn sleep_ms(ms: i32) {
    let p = js_sys::Promise::new(&mut |resolve, _| {
        if let Some(w) = web_sys::window() {
            let cb = Closure::once_into_js(move || {
                let _ = resolve.call0(&JsValue::UNDEFINED);
            });
            let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
                cb.unchecked_ref(),
                ms,
            );
        }
    });
    let _ = JsFuture::from(p).await;
}

/// 旧库搬运已定案标记（localStorage）：定案后每启不再
/// 探开旧库（探开会建空库再删，白付两轮 IDB 往返且在
/// Safari 挂起面内）。搬运失败不置标记、下启重试。
const LEGACY_CHECKED_KEY: &str = "moment_idb_legacy_checked_v1";

fn legacy_checked() -> bool {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| s.get_item(LEGACY_CHECKED_KEY).ok().flatten())
        .is_some()
}

fn mark_legacy_checked() {
    if let Some(s) = web_sys::window().and_then(|w| w.local_storage().ok().flatten()) {
        let _ = s.set_item(LEGACY_CHECKED_KEY, "1");
    }
}

async fn open_db() -> Result<IdbDatabase, JsValue> {
    // 单飞等待：首路开库在途时轮询等其落定（开库各步
    // 均有 4s 上限，等待有界；超界按冷却回错走降级）。
    let mut waited = 0;
    while OPENING.with(|c| c.get()) {
        if let Some(db) = CONN.with(|c| c.borrow().clone()) {
            return Ok(db);
        }
        if waited >= 20_000 {
            return Err(JsValue::from_str("idb open cooldown"));
        }
        sleep_ms(50).await;
        waited += 50;
    }
    if let Some(db) = CONN.with(|c| c.borrow().clone()) {
        return Ok(db);
    }
    let fail_at = OPEN_FAIL_AT.with(|c| c.get());
    if fail_at > 0.0 && js_sys::Date::now() - fail_at < 30_000.0 {
        return Err(JsValue::from_str("idb open cooldown"));
    }
    OPENING.with(|c| c.set(true));
    let result = open_db_once().await;
    OPENING.with(|c| c.set(false));
    result
}

async fn open_db_once() -> Result<IdbDatabase, JsValue> {
    let name = match RESOLVED_NAME.get() {
        Some(n) => *n,
        None => {
            let n = if legacy_checked() {
                DB_NAME
            } else {
                migrate_legacy_db().await
            };
            let _ = RESOLVED_NAME.set(n);
            n
        }
    };
    let db = match open_named(name).await {
        Ok(db) => db,
        Err(e) => {
            OPEN_FAIL_AT.with(|c| c.set(js_sys::Date::now()));
            return Err(e);
        }
    };
    let db_vc = db.clone();
    let on_vc = Closure::once_into_js(move |_: JsValue| {
        db_vc.close();
        CONN.with(|c| *c.borrow_mut() = None);
        crate::diag::log("IDB", "connection closed on versionchange");
    });
    db.set_onversionchange(Some(on_vc.unchecked_ref()));
    CONN.with(|c| *c.borrow_mut() = Some(db.clone()));
    Ok(db)
}

fn idb_factory() -> Result<web_sys::IdbFactory, JsValue> {
    let window = web_sys::window().ok_or_else(|| JsValue::from_str("no window"))?;
    window
        .indexed_db()?
        .ok_or_else(|| JsValue::from_str("no indexeddb"))
}

/// 改名搬运：旧库 mynote-web → 新库 moment-web。
/// - 旧库无三店任一 → 无存量（探开建出的空库顺手删掉）。
/// - 新库 kv 已有 backup_meta → 上次搬运已提交（复制是单
///   事务、要么全落要么全不落），只补删旧库，不再覆盖
///   （防把新库里已产生的新编辑回退掉）。
/// - 否则整库复制（单事务清店+写入）→ 逐店计数核对 →
///   删旧库。任一步失败回退旧名、本会话数据路径不受影响。
async fn migrate_legacy_db() -> &'static str {
    match try_migrate_legacy_db().await {
        Ok(Some((kv, memos, att))) => {
            crate::diag::log(
                "IDB",
                &format!(
                    "rename migrated {LEGACY_DB_NAME} -> {DB_NAME} kv={kv} memos={memos} att={att}"
                ),
            );
            mark_legacy_checked();
            DB_NAME
        }
        Ok(None) => {
            mark_legacy_checked();
            DB_NAME
        }
        Err(e) => {
            // 开库超时 ≠ 旧库有存量：回退旧名只会让后续
            // 每处操作再付一轮挂起超时。本会话按新库名
            // 走（定案标记不置、下启重试搬运判读）。
            let timed_out = e.as_string().as_deref() == Some("idb open timeout");
            crate::diag::log(
                "IDB",
                &format!(
                    "rename migration failed, {} this session: {e:?} src=idb",
                    if timed_out { "use new db name" } else { "keep legacy db" }
                ),
            );
            if timed_out {
                OPEN_FAIL_AT.with(|c| c.set(js_sys::Date::now()));
                DB_NAME
            } else {
                LEGACY_DB_NAME
            }
        }
    }
}

async fn try_migrate_legacy_db() -> Result<Option<(u32, u32, u32)>, JsValue> {
    let factory = idb_factory()?;
    // 探旧库：不带版本打开。不存在时会被建成无店空库，
    // 据此判无存量并删掉这个探针空库。
    let probe_req: IdbOpenDbRequest = factory.open(LEGACY_DB_NAME)?.unchecked_into();
    let legacy: IdbDatabase = await_open_req(&probe_req, "legacy-probe").await?.unchecked_into();
    let store_names = legacy.object_store_names();
    let has_stores = [KV, MEMOS, ATT].iter().any(|s| store_names.contains(*s));
    if !has_stores {
        legacy.close();
        let _ = delete_db(&factory, LEGACY_DB_NAME).await;
        // 搬运子支记行（feat_web_diag_decision_coverage）：
        // 此前 Ok(None) 静默，与「没跑搬运」不可分。
        crate::diag::log("IDB", "rename skipped: legacy db has no stores, probe db removed src=idb");
        return Ok(None);
    }
    // 新库已有信封 = 上次搬运已提交，仅补删旧库。
    let new_db = open_named(DB_NAME).await?;
    if kv_get(&new_db, KEY_META).await?.is_some() {
        new_db.close();
        legacy.close();
        delete_db(&factory, LEGACY_DB_NAME).await?;
        // 与真搬运区分（feat_web_diag_decision_coverage）：
        // 此前同记 migrated kv=0、不可分辨。
        crate::diag::log(
            "IDB",
            "rename already committed: meta present in new db, legacy removed only src=idb",
        );
        return Ok(Some((0, 0, 0)));
    }
    // 读旧库全量（键值配对）。
    let mut data: Vec<(&str, Vec<(JsValue, JsValue)>)> = Vec::new();
    for name in [KV, MEMOS, ATT] {
        let pairs = if store_names.contains(name) {
            let s = store(&legacy, name, IdbTransactionMode::Readonly)?;
            let keys = await_req(&s.get_all_keys()?).await?;
            let vals = await_req(&s.get_all()?).await?;
            let keys = js_sys::Array::from(&keys);
            let vals = js_sys::Array::from(&vals);
            keys.iter()
                .zip(vals.iter())
                .collect::<Vec<(JsValue, JsValue)>>()
        } else {
            Vec::new()
        };
        data.push((name, pairs));
    }
    let counts = (
        data[0].1.len() as u32,
        data[1].1.len() as u32,
        data[2].1.len() as u32,
    );
    // 单事务清店 + 写入新库（重试幂等）。
    {
        let (tx, stores) = tx_stores(&new_db, &[KV, MEMOS, ATT], IdbTransactionMode::Readwrite)?;
        for (idx, (_, pairs)) in data.iter().enumerate() {
            stores[idx].clear()?;
            for (k, v) in pairs {
                stores[idx].put_with_key(v, k)?;
            }
        }
        await_tx(&tx).await?;
    }
    // 逐店计数核对后才删旧库。
    let want = [counts.0, counts.1, counts.2];
    for (idx, name) in [KV, MEMOS, ATT].iter().enumerate() {
        let s = store(&new_db, name, IdbTransactionMode::Readonly)?;
        let n = await_req(&s.count()?).await?.as_f64().unwrap_or(-1.0);
        if n < 0.0 || n as u32 != want[idx] {
            return Err(JsValue::from_str("rename migration count mismatch"));
        }
    }
    new_db.close();
    legacy.close();
    delete_db(&factory, LEGACY_DB_NAME).await?;
    Ok(Some(counts))
}

async fn delete_db(factory: &web_sys::IdbFactory, name: &str) -> Result<(), JsValue> {
    let req = factory.delete_database(name)?;
    let req: IdbOpenDbRequest = req.unchecked_into();
    await_open_req(&req, "delete").await?;
    Ok(())
}

async fn open_named(name: &str) -> Result<IdbDatabase, JsValue> {
    let factory = idb_factory()?;
    let req: IdbOpenDbRequest = factory.open_with_u32(name, DB_VERSION)?.unchecked_into();
    let onup = Closure::once_into_js(move |e: web_sys::Event| {
        let target = e.target().expect("upgrade event target");
        let open_req: IdbOpenDbRequest = target.unchecked_into();
        let db: IdbDatabase = open_req.result().expect("db on upgrade").unchecked_into();
        for name in [KV, MEMOS, ATT] {
            if !db.object_store_names().contains(name) {
                db.create_object_store(name).expect("create object store");
            }
        }
    });
    req.set_onupgradeneeded(Some(onup.unchecked_ref()));
    let result = await_open_req(&req, name).await?;
    Ok(result.unchecked_into())
}

thread_local! {
    /// 附件落盘形态（会话内探一次）：部分 WebKit 构建
    /// IDB 不支持 Blob 值（put 报 UnknownError「Error
    /// preparing Blob/File data」，2026-12-20 线 AW 实证
    /// Playwright WebKit）；不支持时整会话改存 ArrayBuffer
    /// 字节（读侧存量双读本就兼容），单事务原子性不变。
    static BLOB_FORM_OK: std::cell::Cell<Option<bool>> = const { std::cell::Cell::new(None) };
}

async fn blob_form_ok(db: &IdbDatabase) -> bool {
    if let Some(ok) = BLOB_FORM_OK.with(|c| c.get()) {
        return ok;
    }
    let ok = async {
        let (tx, stores) = tx_stores(db, &[ATT], IdbTransactionMode::Readwrite).ok()?;
        let blob = web_sys::Blob::new().ok()?;
        let req = stores[0]
            .put_with_key(&blob, &JsValue::from_str("__blob_probe__"))
            .ok()?;
        let r = await_req(&req).await;
        let _ = tx.abort();
        Some(r.is_ok())
    }
    .await
    .unwrap_or(false);
    BLOB_FORM_OK.with(|c| c.set(Some(ok)));
    if !ok {
        crate::diag::log_warn(
            "IDB",
            "blob values unsupported, attachments stored as bytes src=idb",
        );
    }
    ok
}

/// 附件落盘值：Blob 形态可用直交句柄；不可用转
/// ArrayBuffer 字节（读侧双读兼容）。
async fn att_value(db: &IdbDatabase, blob: &web_sys::Blob) -> JsValue {
    if blob_form_ok(db).await {
        return blob.clone().into();
    }
    match wasm_bindgen_futures::JsFuture::from(blob.array_buffer()).await {
        Ok(buf) => buf,
        Err(_) => blob.clone().into(),
    }
}

fn store(db: &IdbDatabase, name: &str, mode: IdbTransactionMode) -> Result<IdbObjectStore, JsValue> {
    Ok(db.transaction_with_str_and_mode(name, mode)?.object_store(name)?)
}

fn tx_stores(
    db: &IdbDatabase,
    names: &[&str],
    mode: IdbTransactionMode,
) -> Result<(IdbTransaction, Vec<IdbObjectStore>), JsValue> {
    let arr = js_sys::Array::new();
    for n in names {
        arr.push(&JsValue::from_str(n));
    }
    let tx = db.transaction_with_str_sequence_and_mode(&arr, mode)?;
    let stores = names
        .iter()
        .map(|n| tx.object_store(n))
        .collect::<Result<Vec<_>, _>>()?;
    Ok((tx, stores))
}

async fn kv_get(db: &IdbDatabase, key: &str) -> Result<Option<String>, JsValue> {
    let s = store(db, KV, IdbTransactionMode::Readonly)?;
    let v = await_req(&s.get(&JsValue::from_str(key))?).await?;
    Ok(if v.is_undefined() || v.is_null() {
        None
    } else {
        v.as_string()
    })
}

async fn kv_put(db: &IdbDatabase, key: &str, value: &str) -> Result<(), JsValue> {
    let s = store(db, KV, IdbTransactionMode::Readwrite)?;
    await_req(&s.put_with_key(&JsValue::from_str(value), &JsValue::from_str(key))?).await?;
    Ok(())
}

#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
async fn kv_delete(db: &IdbDatabase, key: &str) -> Result<(), JsValue> {
    let s = store(db, KV, IdbTransactionMode::Readwrite)?;
    await_req(&s.delete(&JsValue::from_str(key))?).await?;
    Ok(())
}

// ---------- BackupFile ⇄ 分条形态（纯函数，可单测） ----------

/// 分条形态：信封（BackupFile 去 memos 的根对象 JSON）+
/// 篇目顺序 + 逐篇 (id, 单篇 JSON)。
struct SplitBackup {
    meta: String,
    order: Vec<String>,
    entries: Vec<(String, String)>,
}

/// 篇目 id 的键形：字符串原样、数字取其十进制串（与模型 Id
/// 单形化后的字符串形一致）；其余形态不可作键 → None。
fn entry_key(memo: &serde_json::Value) -> Option<String> {
    match memo.get("id")? {
        serde_json::Value::String(s) => Some(s.clone()),
        serde_json::Value::Number(n) => Some(n.to_string()),
        _ => None,
    }
}

/// 全量 JSON → 分条形态。任一篇无可用 id 即整体失败（调用
/// 方保留旧形态路径，不拆坏数据）。
fn split_backup_json(json: &str) -> Option<SplitBackup> {
    let mut root: serde_json::Value = serde_json::from_str(json).ok()?;
    let memos = root.get_mut("memos")?.take();
    let memos = memos.as_array()?;
    let mut order = Vec::with_capacity(memos.len());
    let mut entries = Vec::with_capacity(memos.len());
    for m in memos {
        let key = entry_key(m)?;
        order.push(key.clone());
        entries.push((key, serde_json::to_string(m).ok()?));
    }
    let meta = serde_json::to_string(&root).ok()?;
    Some(SplitBackup { meta, order, entries })
}

/// 分条条目的规范序列化：经 Value 中转再序列化，键序与
/// split_backup_json 的 Value 拆条恒同——同一篇无论经拆条
/// 迁移 / 全量写 / 增量写哪条路落盘，条目字节恒一致（合
/// 流全量 probe_twocol_flow_span F5 逐字节口径抓出：typed
/// 直序列化与 Value 拆条键序不同、跨写路字节漂移）。
fn memo_entry_raw(m: &moment_core::Memo) -> Result<String, serde_json::Error> {
    serde_json::to_value(m).map(|v| v.to_string())
}

/// 分条形态 → 全量 JSON（加载组装）：信封对象插入 memos
/// 数组。单篇原文解析失败时以字符串元素嵌入，令上层严格
/// 解析照旧失败（与旧形态损坏时的失败面一致，不静默吞篇）。
fn assemble_backup_json(meta: &str, ordered_entries: &[String]) -> String {
    let mut root: serde_json::Value =
        serde_json::from_str(meta).unwrap_or_else(|_| serde_json::json!({}));
    if !root.is_object() {
        root = serde_json::json!({});
    }
    let arr: Vec<serde_json::Value> = ordered_entries
        .iter()
        .map(|raw| {
            serde_json::from_str(raw)
                .unwrap_or_else(|_| serde_json::Value::String(raw.clone()))
        })
        .collect();
    root.as_object_mut()
        .expect("root object")
        .insert("memos".to_string(), serde_json::Value::Array(arr));
    root.to_string()
}

/// 信封 meta JSON（BackupFile 去 memos 的根对象）：逐
/// 字段手工组装（不走整包序列化，保存路径的序列化量只
/// 剩信封 + 变更篇）；字段次序在此定死（version →
/// exportedAt → seedDemoBackfilled → seedMixAppended →
/// seedStudioAppended
/// → avatars），全量写
/// 与单篇写共用此单点、字节口径不分叉。BackupFile 新
/// 增信封字段时须同步本函数（envelope_of 的穷举解构
/// 会编译报错提醒）。
pub fn envelope_meta(
    version: u32,
    exported_at: Option<&moment_core::model::Timestamp>,
    seed_demo_backfilled: bool,
    seed_mix_appended: bool,
    seed_studio_appended: bool,
    avatars: Option<&serde_json::Value>,
) -> String {
    let mut map = serde_json::Map::new();
    map.insert("version".to_string(), serde_json::json!(version));
    if let Some(e) = exported_at {
        if let Ok(v) = serde_json::to_value(e) {
            map.insert("exportedAt".to_string(), v);
        }
    }
    // 种子收口标记随信封同行（与模型 serde 同口径：
    // false 不产出，存量信封字节不变）。
    if seed_demo_backfilled {
        map.insert(
            "seedDemoBackfilled".to_string(),
            serde_json::json!(true),
        );
    }
    if seed_mix_appended {
        map.insert(
            "seedMixAppended".to_string(),
            serde_json::json!(true),
        );
    }
    if seed_studio_appended {
        map.insert(
            "seedStudioAppended".to_string(),
            serde_json::json!(true),
        );
    }
    if let Some(a) = avatars {
        map.insert("avatars".to_string(), a.clone());
    }
    serde_json::Value::Object(map).to_string()
}

/// 模型 → 信封 JSON + 篇目顺序（全量写专用：顺序只能
/// 自整库导出；单篇写走 save_memo_delta 的增量顺序维
/// 护，不经本函数）。
fn envelope_of(backup: &BackupFile) -> (String, Vec<String>) {
    let BackupFile {
        version,
        exported_at,
        memos,
        avatars,
        seed_demo_backfilled,
        seed_mix_appended,
        seed_studio_appended,
    } = backup;
    let meta = envelope_meta(
        *version,
        exported_at.as_ref(),
        *seed_demo_backfilled,
        *seed_mix_appended,
        *seed_studio_appended,
        avatars.as_ref(),
    );
    let order = memos.iter().map(|m| m.id.to_string()).collect();
    (meta, order)
}

thread_local! {
    /// 本会话已确立的分条信封缓存 (meta, order)：与库内
    /// 现值一致时跳过信封/顺序的重复写，并为单篇写的顺
    /// 序增量维护提供现行顺序（冷缓存时自 kv 读回）。
    /// 仅作写跳过优化，写入本身幂等，缓存错位最多多写
    /// 一次、不会少写。
    static ENVELOPE_CACHE: std::cell::RefCell<Option<(String, Vec<String>)>> =
        const { std::cell::RefCell::new(None) };
}

fn envelope_cache_get() -> Option<(String, Vec<String>)> {
    ENVELOPE_CACHE.with(|c| c.borrow().clone())
}

fn envelope_cache_set(meta: &str, order: &[String]) {
    ENVELOPE_CACHE.with(|c| {
        *c.borrow_mut() = Some((meta.to_string(), order.to_vec()));
    });
}

/// 保存结果统计（结果侧打点与验收口径）。
pub struct SaveStats {
    pub upserts: usize,
    pub deletes: usize,
    pub bytes: usize,
    pub full: bool,
}

/// 分条全量写：清 memos 店 + 逐篇写 + 信封/顺序 + 删旧全
/// 量键，单事务（kv+memos）。
async fn write_full(db: &IdbDatabase, backup: &BackupFile) -> Result<SaveStats, JsValue> {
    let (meta, order) = envelope_of(backup);
    let order_json = serde_json::to_string(&order).unwrap_or_else(|_| "[]".to_string());
    let (tx, stores) = tx_stores(db, &[KV, MEMOS], IdbTransactionMode::Readwrite)?;
    let (kv, memos) = (&stores[0], &stores[1]);
    let mut reqs = Vec::new();
    reqs.push(memos.clear()?);
    let mut bytes = 0usize;
    for m in &backup.memos {
        let raw = memo_entry_raw(m).map_err(|e| JsValue::from_str(&e.to_string()))?;
        bytes += raw.len();
        reqs.push(memos.put_with_key(
            &JsValue::from_str(&raw),
            &JsValue::from_str(&m.id.to_string()),
        )?);
    }
    reqs.push(kv.put_with_key(&JsValue::from_str(&meta), &JsValue::from_str(KEY_META))?);
    reqs.push(kv.put_with_key(&JsValue::from_str(&order_json), &JsValue::from_str(KEY_ORDER))?);
    reqs.push(kv.delete(&JsValue::from_str(KEY_LEGACY))?);
    await_reqs_tx(&reqs, &tx).await?;
    envelope_cache_set(&meta, &order);
    Ok(SaveStats {
        upserts: backup.memos.len(),
        deletes: 0,
        bytes,
        full: true,
    })
}

/// 分条单篇写（B-1 根治后 IDB 保存的唯一增量落点）：
/// 只写变更篇/删篇 + 信封或顺序有变时写信封。入参即
/// 变更篇本体（无整库 BackupFile、无按 id 全库查找）；
/// 顺序增量维护——现行顺序自会话缓存（冷时自 kv 读
/// 回），delete 摘除、upsert 既存篇不动序、新篇追加
/// 尾部（与首页新建的 memos.push 语义一致）。分条形
/// 态尚未确立（库内无 backup_meta）时以本篇为首存：
/// 信封自入参 meta、顺序自本篇起——加载链的首存全量
/// 写（种子/归一）仍走 write_full，不经本函数。
pub async fn save_memo_delta(
    upsert: Option<&moment_core::Memo>,
    delete: Option<&str>,
    meta: &str,
) -> Result<SaveStats, JsValue> {
    let db = open_db().await?;
    // 现行（信封, 顺序）：缓存优先，冷缓存自 kv 读回。
    let (cur_meta, cur_order) = match envelope_cache_get() {
        Some(pair) => (Some(pair.0), pair.1),
        None => {
            let stored_meta = kv_get(&db, KEY_META).await?;
            let stored_order: Vec<String> = kv_get(&db, KEY_ORDER)
                .await?
                .and_then(|s| serde_json::from_str(&s).ok())
                .unwrap_or_default();
            (stored_meta, stored_order)
        }
    };
    let mut order = cur_order.clone();
    if let Some(id) = delete {
        order.retain(|x| x != id);
    }
    let mut upserts = 0usize;
    let mut upsert_entry: Option<(String, String)> = None;
    if let Some(m) = upsert {
        let id = m.id.to_string();
        if !order.contains(&id) {
            order.push(id.clone());
        }
        let raw = memo_entry_raw(m).map_err(|e| JsValue::from_str(&e.to_string()))?;
        upsert_entry = Some((id, raw));
        upserts = 1;
    }
    let (tx, stores) = tx_stores(&db, &[KV, MEMOS], IdbTransactionMode::Readwrite)?;
    let (kv, memos) = (&stores[0], &stores[1]);
    let mut reqs = Vec::new();
    let mut bytes = 0usize;
    if cur_meta.as_deref() != Some(meta) {
        reqs.push(kv.put_with_key(&JsValue::from_str(meta), &JsValue::from_str(KEY_META))?);
        bytes += meta.len();
    }
    if order != cur_order {
        let order_json = serde_json::to_string(&order).unwrap_or_else(|_| "[]".to_string());
        reqs.push(kv.put_with_key(&JsValue::from_str(&order_json), &JsValue::from_str(KEY_ORDER))?);
        bytes += order_json.len();
    }
    if let Some((id, raw)) = &upsert_entry {
        reqs.push(memos.put_with_key(&JsValue::from_str(raw), &JsValue::from_str(id))?);
        bytes += raw.len();
    }
    let mut deletes = 0usize;
    if let Some(id) = delete {
        reqs.push(memos.delete(&JsValue::from_str(id))?);
        deletes = 1;
    }
    await_reqs_tx(&reqs, &tx).await?;
    envelope_cache_set(meta, &order);
    let st = SaveStats {
        upserts,
        deletes,
        bytes,
        full: false,
    };
    crate::diag::log(
        "IDB",
        &format!(
            "save_memo ok up={} del={} bytes={} full={}",
            st.upserts, st.deletes, st.bytes, st.full
        ),
    );
    Ok(st)
}

/// 全量写回（加载期归一/恢复后的规范化落盘）：整库分条
/// 重写，单事务。
pub async fn save_backup_full(backup: &BackupFile) -> Result<SaveStats, JsValue> {
    let db = open_db().await?;
    let st = write_full(&db, backup).await?;
    crate::diag::log(
        "IDB",
        &format!("save_full ok memos={} bytes={}", st.upserts, st.bytes),
    );
    Ok(st)
}

/// 存量拆条迁移：旧全量键 → 分条形态。单事务内清店、逐
/// 篇写、写信封/顺序、计数核对篇数，核对通过才删旧键并
/// 提交；任一步失败整事务中止、旧键保留（下次加载重试，
/// 本次走旧形态返回）。绝不先删后写。
async fn split_migrate(db: &IdbDatabase, split: &SplitBackup) -> Result<(), JsValue> {
    let order_json = serde_json::to_string(&split.order).unwrap_or_else(|_| "[]".to_string());
    let (tx, stores) = tx_stores(db, &[KV, MEMOS], IdbTransactionMode::Readwrite)?;
    let (kv, memos) = (&stores[0], &stores[1]);
    let mut reqs = Vec::new();
    reqs.push(memos.clear()?);
    for (id, raw) in &split.entries {
        reqs.push(memos.put_with_key(&JsValue::from_str(raw), &JsValue::from_str(id))?);
    }
    reqs.push(kv.put_with_key(&JsValue::from_str(&split.meta), &JsValue::from_str(KEY_META))?);
    reqs.push(kv.put_with_key(&JsValue::from_str(&order_json), &JsValue::from_str(KEY_ORDER))?);
    for r in &reqs {
        await_req(r).await?;
    }
    let count = await_req(&memos.count()?).await?;
    if count.as_f64() != Some(split.entries.len() as f64) {
        let _ = tx.abort();
        return Err(JsValue::from_str("split-migrate count mismatch"));
    }
    let del_req = kv.delete(&JsValue::from_str(KEY_LEGACY))?;
    await_reqs_tx(std::slice::from_ref(&del_req), &tx).await?;
    envelope_cache_set(&split.meta, &split.order);
    Ok(())
}

/// 本分区 IDB 是否已有库数据（分条信封或旧全量键任一在
/// 位）。SQLite 池分区指纹解析用：只读两键、不组装全量。
pub async fn has_library_data() -> bool {
    let Ok(db) = open_db().await else {
        // 开库失败回 false 记行（feat_web_diag_decision_coverage）：
        // 本返回值直接喂 persist 池分区决策，此前静默回落
        // 与「真无存量」不可分。
        crate::diag::log_once(
            "idb-has-library-open-failed",
            "IDB",
            "has_library_data: open failed, reporting false src=idb",
        );
        return false;
    };
    if matches!(kv_get(&db, KEY_META).await, Ok(Some(_))) {
        return true;
    }
    matches!(kv_get(&db, KEY_LEGACY).await, Ok(Some(_)))
}

/// 启动时读回持久状态：(memos_json, manifest_json)。分条
/// 形态在此组装回全量 JSON 串，上层加载语义不变（先
/// migrate 归一后严格解析）。检出旧全量键时先做一次性拆
/// 条迁移，失败保留旧键、本次仍按旧形态返回。
pub async fn load_state() -> Option<(String, String)> {
    let db = open_db().await.ok()?;
    let manifest = kv_get(&db, KEY_MANIFEST).await.ok()?.unwrap_or_default();
    if let Some(meta) = kv_get(&db, KEY_META).await.ok()? {
        // 分条形态：按顺序组装。
        let order: Vec<String> = kv_get(&db, KEY_ORDER)
            .await
            .ok()
            .flatten()
            .and_then(|s| serde_json::from_str(&s).ok())
            .unwrap_or_default();
        let s = store(&db, MEMOS, IdbTransactionMode::Readonly).ok()?;
        let keys_v = await_req(&s.get_all_keys().ok()?).await.ok()?;
        let vals_v = await_req(&s.get_all().ok()?).await.ok()?;
        let keys = js_sys::Array::from(&keys_v);
        let vals = js_sys::Array::from(&vals_v);
        let mut by_id: std::collections::HashMap<String, String> =
            std::collections::HashMap::new();
        for (k, v) in keys.iter().zip(vals.iter()) {
            if let (Some(id), Some(raw)) = (k.as_string(), v.as_string()) {
                by_id.insert(id, raw);
            }
        }
        let mut ordered: Vec<String> = Vec::with_capacity(by_id.len());
        for id in &order {
            if let Some(raw) = by_id.remove(id) {
                ordered.push(raw);
            }
        }
        // 顺序表外多出的条目（不应发生）按 id 序附后，不丢篇。
        let mut rest: Vec<(String, String)> = by_id.into_iter().collect();
        rest.sort_by(|a, b| a.0.cmp(&b.0));
        if !rest.is_empty() {
            // 附后决策记行（feat_web_diag_decision_coverage）。
            crate::diag::log(
                "IDB",
                &format!("load_state: {} entries outside order table, appended by id src=idb", rest.len()),
            );
        }
        ordered.extend(rest.into_iter().map(|(_, raw)| raw));
        envelope_cache_set(&meta, &order);
        return Some((assemble_backup_json(&meta, &ordered), manifest));
    }
    // 旧形态：全量键在则先尝试拆条迁移（一次性），无论成
    // 败本次都返回旧串（内容等价，归一/解析仍在上层）。
    let legacy = kv_get(&db, KEY_LEGACY).await.ok()??;
    match split_backup_json(&legacy) {
        Some(split) => {
            let n = split.entries.len();
            let bytes: usize = split.entries.iter().map(|(_, r)| r.len()).sum();
            match split_migrate(&db, &split).await {
                Ok(()) => crate::diag::log(
                    "IDB",
                    &format!("split-migrate ok memos={n} bytes={bytes}"),
                ),
                Err(e) => crate::diag::log(
                    "IDB",
                    &format!("split-migrate err: {e:?} (legacy kept)"),
                ),
            }
        }
        None => crate::diag::log("IDB", "split-migrate skipped (legacy unparseable) src=idb"),
    }
    Some((legacy, manifest))
}

/// 全量替换落库（导入成功后调用；包此前已经 core 校验）。
/// 横跨 kv+memos+attachments 的单事务：清附件/备忘店、
/// 写新条目/信封/顺序/manifest、删旧全量键，任一失败整
/// 体回滚，导入前状态完好。
pub async fn save_all(
    memos_json: &str,
    manifest_raw: &str,
    attachments: &std::collections::BTreeMap<String, web_sys::Blob>,
) -> Result<(), JsValue> {
    let split = split_backup_json(memos_json).ok_or_else(|| {
        // 拒绝支记行（feat_web_diag_decision_coverage）。
        crate::diag::log_warn("IDB", "save_all rejected: memos_json unsplittable src=idb");
        JsValue::from_str("save_all: memos_json unsplittable")
    })?;
    let order_json = serde_json::to_string(&split.order).unwrap_or_else(|_| "[]".to_string());
    let db = open_db().await?;
    let mut att_vals: Vec<(String, JsValue)> = Vec::new();
    for (id, blob) in attachments {
        att_vals.push((id.clone(), att_value(&db, blob).await));
    }
    let (tx, stores) = tx_stores(&db, &[KV, MEMOS, ATT], IdbTransactionMode::Readwrite)?;
    let (kv, memos, att) = (&stores[0], &stores[1], &stores[2]);
    let mut reqs = Vec::new();
    reqs.push(memos.clear()?);
    for (id, raw) in &split.entries {
        reqs.push(memos.put_with_key(&JsValue::from_str(raw), &JsValue::from_str(id))?);
    }
    reqs.push(kv.put_with_key(&JsValue::from_str(&split.meta), &JsValue::from_str(KEY_META))?);
    reqs.push(kv.put_with_key(&JsValue::from_str(&order_json), &JsValue::from_str(KEY_ORDER))?);
    reqs.push(kv.put_with_key(&JsValue::from_str(manifest_raw), &JsValue::from_str(KEY_MANIFEST))?);
    reqs.push(kv.delete(&JsValue::from_str(KEY_LEGACY))?);
    reqs.push(att.clear()?);
    // 附件 Blob 本体直落（任务36）：单事务内任一 put
    // 失败（配额满）整笔回滚、导入前状态完好，不半截。
    for (id, val) in &att_vals {
        reqs.push(att.put_with_key(val, &JsValue::from_str(id))?);
    }
    await_reqs_tx(&reqs, &tx).await?;
    envelope_cache_set(&split.meta, &split.order);
    crate::diag::log(
        "IDB",
        &format!(
            "save_all ok memos={} memos_json={}B atts={}",
            split.entries.len(),
            memos_json.len(),
            attachments.len()
        ),
    );
    Ok(())
}

/// 隔离区 kv 键：存量加载隔离出的结构坏篇原文（JSON 数组
/// 文档，合并口径见 core::migrate::merge_quarantine）。
/// 沿 kv 店整值读写惯例（与 manifest_raw 同店同式）、不新建
/// 店。合流落点（idb 分条 + 逐篇隔离双线叠合）：本键是普通
/// kv 键，与分条结构（memos 店 + backup_meta/memos_order）
/// 并存，分条迁移不触本键。
pub const QUARANTINE_KEY: &str = "quarantine_json";

/// 读回隔离区文档原文（无隔离记录时 None）。
pub async fn load_quarantine() -> Option<String> {
    let db = open_db().await.ok()?;
    kv_get(&db, QUARANTINE_KEY).await.ok()?
}

/// 写入隔离区文档（合并后的完整文档，调用方合并）。
pub async fn save_quarantine(raw: &str) -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_put(&db, QUARANTINE_KEY, raw).await
}

/// 会话降级标记 kv 键：dual 形态下 SQLite 不可用、本会
/// 话落 IDB 会话降级时写入的时刻（ms）。后续冷启 SQLite
/// 恢复时，persist 以此标记与 SQLite 迁移戳比较：标记更
/// 新 → 先把降级期 IDB 写入 replace 式再迁移回 SQLite
/// 再直读（防降级期写入被孤儿），迁移完成即清本键。
/// 普通 kv 键（与 quarantine_json 同店并存），分条迁移
/// 与任何全量写回都不触本键。仅 persist 的 sqlite 形态
/// 消费，非 sqlite 构建下为死代码（同 has_library_data
/// 口径以 cfg_attr 豁免）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub const FALLBACK_MARKER_KEY: &str = "session_fallback_ts";

/// 读回会话降级标记时刻（无标记/不可解析时 None）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn load_fallback_marker() -> Option<i64> {
    let db = open_db().await.ok()?;
    kv_get(&db, FALLBACK_MARKER_KEY)
        .await
        .ok()?
        .and_then(|s| s.parse::<i64>().ok())
}

/// 写入会话降级标记时刻。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn save_fallback_marker(ts_ms: i64) -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_put(&db, FALLBACK_MARKER_KEY, &ts_ms.to_string()).await
}

/// 清除会话降级标记（再迁移完成或标记已被更新的库戳
/// 覆盖时调用）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn clear_fallback_marker() -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_delete(&db, FALLBACK_MARKER_KEY).await
}

/// 附件分叉待复查标记 kv 键（B-2 根治）：双写导入第
/// 二段（IDB 附件面）失败、或冷启对账检出附件集与真
/// 源集分叉时置 "1"。附件字节只在本店，备忘对账再全
/// 等也证明不了附件面——本键令分叉跨冷启存续、必被
/// 对账复查：收敛全等才清，缺失条目（字节不在本机）
/// 未补齐前不清。与 MIRROR_DIRTY（会话内备忘镜像标
/// 记）的分工：彼管备忘面、本键管附件面且落盘。普通
/// kv 键，全量写回/分条迁移均不触本键。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub const ATTACH_DIRTY_KEY: &str = "attach_dirty";

/// 读回附件分叉标记（无标记/坏值同判未置位）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn load_attach_dirty() -> bool {
    let Ok(db) = open_db().await else {
        return false;
    };
    matches!(kv_get(&db, ATTACH_DIRTY_KEY).await, Ok(Some(v)) if v == "1")
}

/// 置位附件分叉标记。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn save_attach_dirty() -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_put(&db, ATTACH_DIRTY_KEY, "1").await
}

/// 清除附件分叉标记（对账复查收敛全等时调用）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn clear_attach_dirty() -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_delete(&db, ATTACH_DIRTY_KEY).await
}

/// 附件 id 清单（只读键，不读字节）：迁移对账计数用。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn attachment_ids() -> Vec<String> {
    let mut out = Vec::new();
    let Ok(db) = open_db().await else { return out };
    let Ok(s) = store(&db, ATT, IdbTransactionMode::Readonly) else {
        return out;
    };
    if let Ok(keys_v) = await_req(&s.get_all_keys().unwrap()).await {
        for k in js_sys::Array::from(&keys_v).iter() {
            if let Some(id) = k.as_string() {
                out.push(id);
            }
        }
    }
    out
}

/// 附件店全量替换（单事务）：sqlite 后端 save_all 的附件
/// 半边——备忘半边走 Worker，附件仍文件式落本店。dual 模
/// 式的导入镜像走 save_all（含备忘全量），不经本函数。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub async fn replace_attachments(
    attachments: &std::collections::BTreeMap<String, web_sys::Blob>,
) -> Result<(), JsValue> {
    let db = open_db().await?;
    let mut att_vals: Vec<(String, JsValue)> = Vec::new();
    for (id, blob) in attachments {
        att_vals.push((id.clone(), att_value(&db, blob).await));
    }
    let (tx, stores) = tx_stores(&db, &[ATT], IdbTransactionMode::Readwrite)?;
    let att = &stores[0];
    let mut reqs = Vec::new();
    reqs.push(att.clear()?);
    for (id, val) in &att_vals {
        reqs.push(att.put_with_key(val, &JsValue::from_str(id))?);
    }
    await_reqs_tx(&reqs, &tx).await
}

/// 附件 Blob 本体回读（任务36）：新形态值即 Blob、
/// 句柄直交（不物化字节）；存量 Uint8Array 双读兼
/// 容——读时包成 Blob 交回（包装拷贝只发生在存量
/// 首读面、后续消费全走 Blob 流式口径），ArrayBuffer
/// 形同理。坏形/缺失回 None。
pub async fn get_attachment_blob(id: &str) -> Option<web_sys::Blob> {
    let db = open_db().await.ok()?;
    let s = store(&db, ATT, IdbTransactionMode::Readonly).ok()?;
    let v = await_req(&s.get(&JsValue::from_str(id)).ok()?).await.ok()?;
    if v.is_undefined() || v.is_null() {
        return None;
    }
    if let Ok(blob) = v.clone().dyn_into::<web_sys::Blob>() {
        return Some(blob);
    }
    // 存量双读：Uint8Array / ArrayBuffer 包 Blob。
    let parts = js_sys::Array::new();
    parts.push(&v);
    match web_sys::Blob::new_with_blob_sequence(&parts.into()) {
        Ok(blob) => {
            crate::diag::log_once(
                "att-legacy-wrap",
                "IDB",
                "legacy attachment value wrapped as Blob on read",
            );
            Some(blob)
        }
        Err(_) => None,
    }
}

/// [218] 附件字节数（不载本体）：Blob 读 size、存量
/// Uint8Array 读 length，同店双读口径。
pub async fn attachment_size(id: &str) -> Option<usize> {
    let db = open_db().await.ok()?;
    let s = store(&db, ATT, IdbTransactionMode::Readonly).ok()?;
    let v = await_req(&s.get(&JsValue::from_str(id)).ok()?).await.ok()?;
    if v.is_undefined() || v.is_null() {
        return None;
    }
    if let Ok(blob) = v.clone().dyn_into::<web_sys::Blob>() {
        return Some(blob.size() as usize);
    }
    let arr: js_sys::Uint8Array = v.unchecked_into();
    Some(arr.length() as usize)
}

/// 附件 Blob → 对象 URL（图片/音视频渲染与下载共
/// 用，本体直出零拷贝；typed 形经 blobio 包装引用）。
pub fn blob_url(blob: &web_sys::Blob) -> Option<String> {
    crate::blobio::object_url(blob)
}

/// 附件 Blob → 带 MIME 类型的对象 URL（D-21 列表
/// 封面/SVG 用：类型取自 manifest 登记，SVG 等格式
/// 在 <img> 中需要正确 MIME 才能解码）。
pub fn blob_url_typed(blob: &web_sys::Blob, mime: &str) -> Option<String> {
    crate::blobio::object_url_typed(blob, mime)
}

/// 写入单个附件 Blob 本体（编辑器添加附件用，不动
/// 其他数据）：等事务提交才算落地——配额满在请求或
/// 提交期任一面失败都整笔回滚、错误原样上抛分类，
/// 不留半截（任务36）。
pub async fn put_attachment_blob(
    id: &str,
    blob: &web_sys::Blob,
) -> Result<(), JsValue> {
    let db = open_db().await?;
    let val = att_value(&db, blob).await;
    let (tx, stores) = tx_stores(&db, &[ATT], IdbTransactionMode::Readwrite)?;
    let req = stores[0].put_with_key(&val, &JsValue::from_str(id))?;
    await_reqs_tx(std::slice::from_ref(&req), &tx).await?;
    crate::diag::trace(
        "IDB",
        &format!("put_attachment {id} {}B", blob.size() as u64),
    );
    Ok(())
}

/// 批量删除附件（单事务）：回收页定删漏斗的孤儿附件
/// 回收落点——只摘给定 id 的字节，不动其他数据。
pub async fn delete_attachments(ids: &[String]) -> Result<(), JsValue> {
    if ids.is_empty() {
        return Ok(());
    }
    let db = open_db().await?;
    let (tx, stores) = tx_stores(&db, &[ATT], IdbTransactionMode::Readwrite)?;
    let att = &stores[0];
    let mut reqs = Vec::new();
    for id in ids {
        reqs.push(att.delete(&JsValue::from_str(id))?);
    }
    await_reqs_tx(&reqs, &tx).await?;
    crate::diag::trace("IDB", &format!("delete_attachments n={}", ids.len()));
    Ok(())
}

/// 只更新 manifest（添加附件后同步附件索引）。
pub async fn save_manifest(manifest_raw: &str) -> Result<(), JsValue> {
    let db = open_db().await?;
    kv_put(&db, "manifest_raw", manifest_raw).await
}

#[cfg(test)]
mod tests {
    use super::{assemble_backup_json, split_backup_json};

    #[test]
    fn split_assemble_roundtrip() {
        let json = r#"{"version":2,"exportedAt":"2026-01-01T00:00:00.000Z","memos":[{"id":"a","title":"t1"},{"id":"b","doc":[]}],"avatars":{"a":"data:x"}}"#;
        let split = split_backup_json(json).expect("split");
        assert_eq!(split.order, vec!["a".to_string(), "b".to_string()]);
        assert_eq!(split.entries.len(), 2);
        let raws: Vec<String> = split.entries.iter().map(|(_, r)| r.clone()).collect();
        let back = assemble_backup_json(&split.meta, &raws);
        let a: serde_json::Value = serde_json::from_str(json).unwrap();
        let b: serde_json::Value = serde_json::from_str(&back).unwrap();
        assert_eq!(a, b);
    }

    #[test]
    fn split_numeric_id_keyed_by_decimal() {
        let json = r#"{"version":2,"memos":[{"id":1795494731533,"title":"old"}]}"#;
        let split = split_backup_json(json).expect("split");
        assert_eq!(split.order, vec!["1795494731533".to_string()]);
    }

    #[test]
    fn split_rejects_missing_id() {
        let json = r#"{"version":2,"memos":[{"title":"no id"}]}"#;
        assert!(split_backup_json(json).is_none());
    }

    #[test]
    fn assemble_embeds_corrupt_entry_as_string() {
        let out = assemble_backup_json(r#"{"version":2}"#, &["{broken".to_string()]);
        let v: serde_json::Value = serde_json::from_str(&out).unwrap();
        assert_eq!(v["memos"][0], serde_json::Value::String("{broken".to_string()));
    }
}
