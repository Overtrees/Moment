//! Web 持久层门面（纯 SQLite 默认，用户 2026-12-08 裁定
//! 提前切换：双写观察期出口判据未达成即切，停 IDB 镜像
//! 写与冷启备忘对账；IDB 只留 OPFS 不可用会话降级与
//! ?backend=idb 救援/回滚入口，idb.rs 不删）。
//! 消费面与 idb.rs 的分条口径逐项对齐，三种后端形态由运
//! 行时开关 `moment_backend_v1`（localStorage）+ URL 参数
//! `?backend=` 决定（救援面板可改、改完重启即生效、回滚
//! 不需重新部署）；构建层由 `sqlite-backend` feature 决定
//! 是否带 Worker 后端（无 feature 时恒 IDB、行为与阶段三
//! 之前逐字一致）。
//!
//! 形态语义（ARCHITECTURE.md 三·存储门面与三态后端）：
//! - Idb：纯 IDB 分条（?backend=idb / stored 显式救援
//!   与回滚入口；读的是停镜像时刻的旧镜像，不再更新）。
//! - Dual：SQLite 主写 + IDB 差量镜像 + 冷启逐篇哈希对
//!   账（仅 ?backend=dual / stored 显式值可达，默认与
//!   stored-auto 不再落此形态；观察期计数面随之停计）。
//! - Sqlite（现行默认）：纯 SQLite，停镜像写与冷启备忘
//!   对账（附件孤儿回收仍异步跑、非镜像面）；OPFS 不可
//!   用 / Worker 硬失败 → 会话 IDB 降级可写 + 横幅（无
//!   痕路径不破，降级期写入经标记在 SQLite 恢复后冷启
//!   再迁移回库）。
//!
//! install 失败分类（2026-11-25 无痕定案）：Worker 按
//! SAHPool 步位回结构化失败——handle 步（同步句柄创建）
//! = 真锁冲突 → Occupied 等待接管；其余步位 = 本上下文
//! 存储不可用（无痕/易失会话在 directory 步被 WebKit
//! 政策性拒绝为典型）→ Unavailable 分流：Dual/Sqlite
//! 均进会话 IDB 降级（本会话全量走 IDB 读写 + 横幅，
//! 落降级标记待 SQLite 恢复后冷启再迁移）。
//! 定案证据口径（2026-12-01 根治）：隐私签名是政策性
//! 拒绝、重探必同果，仍立即分流；其余签名的 Unavailable
//! 与桥层 Failed 先以全新 Worker 有界重探（分类每次重
//! 估）、连续失败达上限才算本启实证失败——旧形态首次
//! 失败一票定案，正常模式一次瞬时抖动（他标签关闭瞬间
//! 句柄释放未落定、OPFS 瞬时错误、探池多路放大）即整
//! 会话降级，属假阳。判定单点在 wait_ready，再探决策
//! 为纯函数 unavailable_should_reprobe /
//! init_failed_should_reprobe（单测守边界）。
//!
//! 桥口径表（消费面 → sqlite 落点；dual 显式形态另加
//! IDB 镜像段）：
//!   load_state        → Worker load_all（迁移编排后）
//!   save_memo_delta   → Worker save_memo（dual 另加 IDB 分条单篇镜像）
//!   save_backup_full  → Worker save_sync（dual 另加 IDB 分条全量镜像）
//!   save_all          → Worker import_library + IDB 附件段（dual 为全量镜像，两段提交）
//!   save_manifest     → Worker save_manifest（dual 另加 IDB kv 镜像同写）
//!   put/get/attachment_ids → IDB attachments（文件式，两形态同）
//!   blob_url*         → idb.rs 纯函数（不经门面）
//!
//! 迁移编排（dual/sqlite 首启、IDB 有存量而 SQLite 无库
//! 时）：迁移源 = idb 组装读（分条/旧全量两形态都经
//! idb::load_state 收敛）；入 Worker 前先在主线程过
//! core::migrate 存量归一（逐篇隔离通道与加载路径同一
//! 套），隔离原文先落 idb 隔离区成功才迁（顺序红线同主
//! 加载路径）；迁移后以 load_all 结果走 IDB 分条全量写
//! 回作收敛镜像。quarantine_json 是 IDB 侧独立 kv 键，不
//! 进 SQLite、任何写回都不触碰。

use wasm_bindgen::prelude::*;

use std::cell::RefCell;
#[cfg(feature = "sqlite-backend")]
use std::collections::HashMap;
#[cfg(feature = "sqlite-backend")]
use std::rc::Rc;
#[cfg(feature = "sqlite-backend")]
use std::sync::atomic::{AtomicBool, Ordering};

/// 后端形态（运行时开关解析结果）。Dual/Sqlite 仅在
/// sqlite-backend 构建里可达（默认构建恒 Idb）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Backend {
    Idb,
    Dual,
    Sqlite,
}

#[cfg(feature = "sqlite-backend")]
thread_local! {
    /// 本会话解析出的后端形态与来源（url/stored/default/
    /// build）：启动时解析一次，运行中不变（切换靠重启）。
    static MODE: RefCell<Option<(Backend, &'static str)>> = const { RefCell::new(None) };
}

#[cfg(feature = "sqlite-backend")]
fn resolve_backend() -> (Backend, &'static str) {
    // URL 参数优先（救援/回滚的一次性入口，设计稿 §4）。
    if let Some(w) = web_sys::window() {
        if let Ok(search) = w.location().search() {
            for pair in search.trim_start_matches('?').split('&') {
                if let Some(v) = pair.strip_prefix("backend=") {
                    if let Some(b) = parse_backend_value(v) {
                        return (b, "url");
                    }
                }
            }
        }
        if let Ok(Some(storage)) = w.local_storage() {
            if let Ok(Some(v)) = storage.get_item("moment_backend_v1") {
                match parse_backend_value(&v) {
                    Some(b) => return (b, "stored"),
                    // "auto"/未识别值 → 构建默认。
                    None => return (auto_backend(), "stored-auto"),
                }
            }
        }
    }
    (auto_backend(), "default")
}

/// 构建默认形态（纯函数，可单测）：用户 2026-12-08
/// 裁定提前切纯 SQLite——默认与 stored-auto 均落
/// Sqlite；URL/stored 显式值（idb/dual/sqlite）不变。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn auto_backend() -> Backend {
    Backend::Sqlite
}

/// OPFS 不可用 / Worker 硬失败时的会话降级政策（纯函
/// 数，可单测）：Dual 与 Sqlite 均落会话 IDB 降级可写
/// （无痕路径不破）；Idb 形态本就不经 Worker、无此分
/// 流。旧 Sqlite 阻断姿态随切换退役为不可达防御面
/// （呈现/写门保留，见 UNAVAILABLE 注）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn session_fallback_on_unavailable(backend: Backend) -> bool {
    matches!(backend, Backend::Dual | Backend::Sqlite)
}

/// 当前后端形态。无 sqlite-backend feature 的构建恒 Idb。
pub fn backend() -> Backend {
    #[cfg(not(feature = "sqlite-backend"))]
    {
        Backend::Idb
    }
    #[cfg(feature = "sqlite-backend")]
    {
        MODE.with(|m| {
            let mut slot = m.borrow_mut();
            if let Some((b, _)) = *slot {
                return b;
            }
            let resolved = resolve_backend();
            *slot = Some(resolved);
            resolved.0
        })
    }
}

#[cfg(feature = "sqlite-backend")]
fn backend_source() -> &'static str {
    backend();
    MODE.with(|m| m.borrow().map(|(_, s)| s).unwrap_or("default"))
}

/// 启动时记一行后端形态（Diag 观察期判读面）；IDB 构建
/// 不记（行为与阶段三之前一致）。
fn log_backend_mode_once() {
    #[cfg(feature = "sqlite-backend")]
    {
        static LOGGED: AtomicBool = AtomicBool::new(false);
        if !LOGGED.swap(true, Ordering::Relaxed) {
            crate::diag::log(
                "SQLITE",
                &format!(
                    "backend mode={} source={}",
                    match backend() {
                        Backend::Idb => "idb",
                        Backend::Dual => "dual",
                        Backend::Sqlite => "sqlite",
                    },
                    backend_source(),
                ),
            );
        }
    }
}

/// 存储是否正被另一标签独占（呈现经 set_state_listener
/// 回调推送；本读取面供 notify 组装三值，IDB 形态恒
/// false）。
#[cfg(feature = "sqlite-backend")]
static OCCUPIED: AtomicBool = AtomicBool::new(false);
/// 提示态「立即重试」催促经 tab_lock 唤醒通道直达独占
/// 等待循环（事件唤醒、尝试在途时闩锁留存），不再有
/// tick 轮询查标记的催促标记。
/// dual 硬失败降级只读标记（本会话）：数据面为 IDB 镜
/// 像，写路径一律拒绝，防与 SQLite 恢复后分叉。
#[cfg(feature = "sqlite-backend")]
static READONLY: AtomicBool = AtomicBool::new(false);
/// 硬失败阻断标记（本会话）：纯 SQLite 切换后
/// unavailable/硬失败改走会话 IDB 降级，本标记无置位
/// 点、为保留的防御呈现面（写门/对账守卫仍认它）。
#[cfg(feature = "sqlite-backend")]
static UNAVAILABLE: AtomicBool = AtomicBool::new(false);
/// 只读打开来源标记（B-5 续项，用户 2026-12-03 裁定；
/// 数据面 2026-12-09 裁定改读 SQLite 真值）：本会话的
/// READONLY 是经占用页「只读打开」进入的（数据面 = 持
/// 有标签供数的 SQLite 真值快照、持有标签仍独占写），
/// 与 dual 硬失败
/// 降级只读（READONLY 单置）来源分立——呈现横幅文案按
/// 本标记分流，写门不分来源一律拒绝。
#[cfg(feature = "sqlite-backend")]
static READONLY_OPEN: AtomicBool = AtomicBool::new(false);
/// 只读打开请求标记：占用页点「只读打开」置位，独占等
/// 待循环（sqlite::wait_ready）在其 250ms 节拍内消费，
/// 以 ReadonlyOpen 结局退出等待——请求与等待的交接只
/// 经本标记，不改等待/重试主链。
#[cfg(feature = "sqlite-backend")]
static READONLY_OPEN_REQ: AtomicBool = AtomicBool::new(false);
/// 接管可用标记（只读打开会话）：后台看守探得持有标
/// 签已释放（本标签探针 init 成功）后置位，呈现经状态
/// 回调推送，横幅出「以可写方式重新打开」（整页重载走
/// 正常可写加载路径）。
#[cfg(feature = "sqlite-backend")]
static TAKEOVER_READY: AtomicBool = AtomicBool::new(false);
/// 持有者标记（占用快照供数资格，用户 2026-12-09 裁
/// 定占用改读 SQLite）：本标签 SQLite 加载收口（实持
/// SAHPool 且迁移编排已毕、load_all 成功或双空）后置
/// 位——唯持有者经
/// occupied_snapshot 通道向占用标签供 SQLite 真值；
/// 占用/只读/会话降级标签恒假、永不应答（其数据面非
/// 真值，供数即冒充）。
#[cfg(feature = "sqlite-backend")]
static HOLDER_READY: AtomicBool = AtomicBool::new(false);
/// 只读打开失败序号（快照无应答/被拒时递增）：呈现经
/// 状态回调据此复位忙碌态并出失败文案——失败后占用层
/// 不卸载（回等待接管），无此信号钮将永久停在「正在
/// 打开…」。
#[cfg(feature = "sqlite-backend")]
static READONLY_OPEN_FAIL_SEQ: std::sync::atomic::AtomicU32 =
    std::sync::atomic::AtomicU32::new(0);
/// 镜像写失败待对账修复标记（Diag 已记行，本标记供对账
/// 触发判断与后续观测）。
#[cfg(feature = "sqlite-backend")]
static MIRROR_DIRTY: AtomicBool = AtomicBool::new(false);
/// 本会话发生过迁移/导入（刚做完全量对齐，冷启对账跳过）。
#[cfg(feature = "sqlite-backend")]
static SESSION_ALIGNED: AtomicBool = AtomicBool::new(false);
/// 会话 IDB 降级标记（本会话、不落盘）：dual 形态下
/// SQLite install 在非 handle 步失败（本上下文存储不可
/// 用，如无痕/易失会话 OPFS 被拒）时进入——门面全量改
/// 走 IDB 臂读写（数据在本分区 IDB、会话语义不变），不
/// 置 READONLY（可写）也不置 UNAVAILABLE（不阻断）。
#[cfg(feature = "sqlite-backend")]
static SESSION_IDB_ONLY: AtomicBool = AtomicBool::new(false);
/// 会话降级的隐私签名标记：失败签名命中无痕/易失会话
/// 特征（UnknownError「unknown transient reason」或
/// directory 步 SecurityError）时为真，横幅走 ephemeral
/// 文案支（数据不会保存）；其余不可用走 session 文案支。
#[cfg(feature = "sqlite-backend")]
static SESSION_EPHEMERAL: AtomicBool = AtomicBool::new(false);

/// 本会话是否处于 IDB 会话降级（门面路由判据）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn session_idb_only() -> bool {
    #[cfg(feature = "sqlite-backend")]
    {
        SESSION_IDB_ONLY.load(Ordering::Relaxed)
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        false
    }
}

/// 会话降级横幅支别（呈现经状态回调推送）：Some
/// ("ephemeral") = 隐私签名支、Some("session") = 一般
/// 不可用支、None = 未降级。
#[cfg(feature = "sqlite-backend")]
fn session_banner_kind() -> Option<&'static str> {
    if !SESSION_IDB_ONLY.load(Ordering::Relaxed) {
        return None;
    }
    if SESSION_EPHEMERAL.load(Ordering::Relaxed) {
        Some("ephemeral")
    } else {
        Some("session")
    }
}

// 存储状态呈现回调（App 启动时注册一次）：七值任一
// 变化经 notify_state 以最新值（独占 / 只读降级 /
// 阻断 / 会话降级横幅支别 / 只读来源 / 接管可用 / 只
// 读打开失败序号）同步
// 调用，把状态推给呈现信号——取代旧 500ms 轮询同步
// （标记清除到呈现消失曾有至多 500ms 滞后）。回调只
// 写呈现信号，不得回调 persist 写路径：notify 在置
// 位点内同步触发，WASM 单线程下重入写路径会与独占
// 等待循环纠缠。
#[cfg(feature = "sqlite-backend")]
thread_local! {
    static STATE_LISTENER: RefCell<
        Option<
            Box<
                dyn FnMut(
                    bool,
                    bool,
                    bool,
                    Option<&'static str>,
                    Option<&'static str>,
                    bool,
                    u32,
                ),
            >,
        >,
    > = const { RefCell::new(None) };
}

/// 注册存储状态呈现回调（见 STATE_LISTENER 注）。无
/// sqlite-backend 的构建各标记恒定、注册即忽略。
pub fn set_state_listener(
    listener: impl FnMut(
            bool,
            bool,
            bool,
            Option<&'static str>,
            Option<&'static str>,
            bool,
            u32,
        ) + 'static,
) {
    #[cfg(feature = "sqlite-backend")]
    {
        STATE_LISTENER.with(|l| *l.borrow_mut() = Some(Box::new(listener)));
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        let _ = listener;
    }
}

/// 只读来源支别（呈现经状态回调推送）：Some
/// ("occupied") = 占用页只读打开进入、Some("fallback")
/// = dual 硬失败降级只读、None = 非只读。横幅文案按
/// 支别分流（两来源的成因与恢复路径不同，不许混淆）。
#[cfg(feature = "sqlite-backend")]
fn readonly_source_kind() -> Option<&'static str> {
    if !READONLY.load(Ordering::Relaxed) {
        return None;
    }
    if READONLY_OPEN.load(Ordering::Relaxed) {
        Some("occupied")
    } else {
        Some("fallback")
    }
}

/// 七值统一 notify 入口：各置位点经 set_* 写原子后调
/// 用，以最新七值触发已注册回调（未注册时静默，标记
/// 本身仍可经 is_* 读取）。
#[cfg(feature = "sqlite-backend")]
fn notify_state() {
    let values = (
        is_occupied(),
        is_readonly(),
        is_unavailable(),
        session_banner_kind(),
        readonly_source_kind(),
        TAKEOVER_READY.load(Ordering::Relaxed),
        READONLY_OPEN_FAIL_SEQ.load(Ordering::Relaxed),
    );
    STATE_LISTENER.with(|l| {
        if let Some(f) = &mut *l.borrow_mut() {
            f(
                values.0, values.1, values.2, values.3, values.4, values.5, values.6,
            );
        }
    });
}

/// 置位点收口（set_occupied / set_readonly）：值真变化才 notify——接管成功路径
/// 在未曾独占时也写 false，无变化不打扰呈现。
#[cfg(feature = "sqlite-backend")]
fn set_occupied(v: bool) {
    if OCCUPIED.swap(v, Ordering::Relaxed) != v {
        notify_state();
    }
}

#[cfg(feature = "sqlite-backend")]
fn set_readonly(v: bool) {
    if READONLY.swap(v, Ordering::Relaxed) != v {
        notify_state();
    }
}

/// 接管可用置位点（只读打开看守探得接管后调用一次）：
/// 值真变化才 notify——呈现横幅据此追加重开钮。
#[cfg(feature = "sqlite-backend")]
fn set_takeover_ready(v: bool) {
    if TAKEOVER_READY.swap(v, Ordering::Relaxed) != v {
        notify_state();
    }
}

/// 占用页「只读打开」请求入口（B-5 续项）：呈现层点
/// 钮时调用——只置请求标记并记决策行，独占等待循环在
/// 其节拍内消费并向持有标签请求 SQLite 真值快照进入
/// 只读（进入点记 enter_readonly 行；无应答回等待并递
/// 增失败序号）。非占用态调用无落点（等待循环
/// 不在跑），标记滞留亦无消费方——下次进入占用等待时
/// wait_ready 入口先清陈旧请求（见 sqlite::wait_ready）。
pub fn request_readonly_open() {
    #[cfg(feature = "sqlite-backend")]
    {
        READONLY_OPEN_REQ.store(true, Ordering::Relaxed);
        crate::diag::log("SQLITE", "readonly_open requested while occupied src=persist");
        crate::tab_lock::wake("readonly-open");
    }
}

/// 进入会话 IDB 降级（置位点收口）：置 SESSION_IDB_ONLY
/// 与隐私签名支别后 notify——呈现出常驻横幅，门面自此
/// 全量走 IDB 臂。仅进入时调用一次（会话内不退出）。
#[cfg(feature = "sqlite-backend")]
fn set_session_fallback(ephemeral: bool) {
    SESSION_EPHEMERAL.store(ephemeral, Ordering::Relaxed);
    if !SESSION_IDB_ONLY.swap(true, Ordering::Relaxed) {
        notify_state();
    }
}

#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn is_occupied() -> bool {
    #[cfg(feature = "sqlite-backend")]
    {
        OCCUPIED.load(Ordering::Relaxed)
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        false
    }
}

/// 占用页「立即重试」催促：经 tab_lock 唤醒通道即刻打
/// 断独占等待的兜底睡眠（尝试在途时闩锁留存、下一轮
/// 等待立即消费），决策记行供 Diag 判读点击是否落地。
pub fn nudge_retry() {
    #[cfg(feature = "sqlite-backend")]
    {
        crate::diag::log("SQLITE", "occupied retry requested (nudge) src=persist");
        crate::tab_lock::wake("nudge");
    }
}

/// dual 硬失败降级只读中（App 出常驻横幅）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn is_readonly() -> bool {
    #[cfg(feature = "sqlite-backend")]
    {
        READONLY.load(Ordering::Relaxed)
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        false
    }
}

/// sqlite 形态硬失败阻断中（App 出阻断提示）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn is_unavailable() -> bool {
    #[cfg(feature = "sqlite-backend")]
    {
        UNAVAILABLE.load(Ordering::Relaxed)
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        false
    }
}

#[cfg(feature = "sqlite-backend")]
fn writes_blocked() -> bool {
    let ro = READONLY.load(Ordering::Relaxed);
    let un = UNAVAILABLE.load(Ordering::Relaxed);
    if ro || un {
        // 拒写决策记行（feat_web_diag_decision_coverage；
        // B-5 续项改判记名 write_blocked 并带来源）：本
        // 函数是全部写门的单点收口，门面六写面与各臂内
        // 闸的拒写都在此留一行（log_once 按姿态+来源组
        // 合去重，热路径稳态零新增行）；此前拒写只能靠
        // 更早的姿态行反推。
        let source = if READONLY_OPEN.load(Ordering::Relaxed) {
            "occupied-open"
        } else {
            "posture"
        };
        crate::diag::log_once(
            &format!("write-blocked-{ro}-{un}-{source}"),
            "SQLITE",
            &format!("write_blocked: readonly={ro} unavailable={un} source={source} src=persist"),
        );
    }
    ro || un
}

/// 门面路由形态：会话 IDB 降级中恒 Idb（数据面与写路
/// 径全量走 IDB 臂，本会话不再触 Worker）；否则为启动
/// 解析的后端形态。
fn route_backend() -> Backend {
    if session_idb_only() {
        return Backend::Idb;
    }
    backend()
}

pub async fn load_state() -> Option<(String, String)> {
    log_backend_mode_once();
    install_truth_face_once();
    #[cfg(feature = "sqlite-backend")]
    if backend() != Backend::Idb {
        // 占用快照供数通道先行安装（占用标签发请求前
        // 本页须已在通道内监听）；供数资格由持有者标记
        // 把门，未持锁标签安装亦永不应答。
        sqlite::install_snapshot_server();
    }
    match route_backend() {
        Backend::Idb => crate::idb::load_state().await,
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => sqlite::load_state().await,
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::load_state().await,
    }
}

/// 向持有标签请求 SQLite 真值快照（占用出口单点：
/// 只读打开与占用导出共用，用户 2026-12-09 裁定占用
/// 改读 SQLite）。无应答/被拒回 None——调用方回落占
/// 用等待或导出失败，绝不回退旧 IDB 镜像。无
/// sqlite-backend 构建无占用形态，恒 None。
pub async fn request_holder_snapshot() -> Option<(String, String)> {
    #[cfg(feature = "sqlite-backend")]
    {
        sqlite::request_holder_snapshot().await
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        None
    }
}

/// 只读真值快照（探针读通道改判，纯 SQLite 切换前置）：
/// 直读现行后端落盘真值（SQLite load_all / IDB 组装读），
/// 无迁移/对账/收敛副作用，与 load_state 的启动编排分开。
/// 附件字节两形态同居 IDB attachments 店，不在此面内。
pub async fn truth_snapshot() -> Option<(String, String)> {
    match route_backend() {
        Backend::Idb => crate::idb::load_state().await,
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => sqlite::truth_snapshot().await,
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::load_state().await,
    }
}

/// 探针真值面安装（门控）：仅当 localStorage
/// moment_truth_v1=1（探针 profile 预置）时注册
/// window.__mnTruth（async，返回 {memos_json,
/// manifest_raw} JSON 串或 null），普通用户会话零注册、
/// 零行为变化；安装与每次读取均记 Diag 留痕。理由：
/// 纯 SQLite 后 IDB 镜像停更，探针原直读镜像断言落盘
/// 真值无等价现成面（Diag 无正文、导出面需离页导航
/// 破坏场景态、Worker RPC 对象不外露、OPFS 池文件为
/// SAHPool 哈希名无解析面），此面即 SQLite 桥只读面。
fn install_truth_face_once() {
    use std::sync::atomic::{AtomicBool, Ordering};
    static INSTALLED: AtomicBool = AtomicBool::new(false);
    if INSTALLED.swap(true, Ordering::Relaxed) {
        return;
    }
    let Some(window) = web_sys::window() else { return };
    let enabled = window
        .local_storage()
        .ok()
        .flatten()
        .and_then(|s| s.get_item("moment_truth_v1").ok().flatten())
        .as_deref()
        == Some("1");
    if !enabled {
        return;
    }
    let cb = Closure::wrap(Box::new(|| {
        wasm_bindgen_futures::future_to_promise(async {
            crate::diag::log("SQLITE", "truth face read src=persist");
            let out = match truth_snapshot().await {
                Some((memos_json, manifest_raw)) => serde_json::json!({
                    "memos_json": memos_json,
                    "manifest_raw": manifest_raw,
                })
                .to_string(),
                None => "null".to_string(),
            };
            Ok(JsValue::from_str(&out))
        })
    }) as Box<dyn FnMut() -> js_sys::Promise>);
    let _ = js_sys::Reflect::set(
        &window,
        &JsValue::from_str("__mnTruth"),
        cb.as_ref().unchecked_ref(),
    );
    cb.forget();
    crate::diag::log("SQLITE", "truth face installed (moment_truth_v1=1) src=persist");
}

/// 信封现值（BackupFile 去 memos 的字段集）：保存链自
/// 数据状态只读信封字段构造，不克隆 memos。
#[derive(Clone)]
pub struct Envelope {
    pub version: u32,
    pub exported_at: Option<moment_core::model::Timestamp>,
    pub avatars: Option<serde_json::Value>,
    pub seed_demo_backfilled: bool,
    pub seed_mix_appended: bool,
    pub seed_studio_appended: bool,
}

impl Envelope {
    pub fn of(backup: &moment_core::BackupFile) -> Self {
        Envelope {
            version: backup.version,
            exported_at: backup.exported_at.clone(),
            avatars: backup.avatars.clone(),
            seed_demo_backfilled: backup.seed_demo_backfilled,
            seed_mix_appended: backup.seed_mix_appended,
            seed_studio_appended: backup.seed_studio_appended,
        }
    }

    /// IDB 信封 meta 字节（与 idb 全量写同单点构造）。
    fn meta_json(&self) -> String {
        crate::idb::envelope_meta(
            self.version,
            self.exported_at.as_ref(),
            self.seed_demo_backfilled,
            self.seed_mix_appended,
            self.seed_studio_appended,
            self.avatars.as_ref(),
        )
    }

    /// SQLite avatars_json meta 值（信封变更笔专用）。
    fn avatars_json(&self) -> String {
        self.avatars
            .as_ref()
            .map(|a| a.to_string())
            .unwrap_or_else(|| "null".to_string())
    }
}

/// 单篇差量（保存链统一入参，B-1/B-7 根治）：至多一
/// 篇 upsert 或一篇 delete + 信封现值——整库 BackupFile
/// 不再进保存链。avatars_changed = 本笔含 avatars 变
/// 更（SQLite 侧据此落 avatars meta；IDB 侧信封恒经
/// meta 比对落盘，不看本旗）。delete 笔的删除由调用
/// 方显式给出（透传至存储层定删），不靠全量差集反推。
pub struct MemoDelta {
    pub upsert: Option<moment_core::Memo>,
    pub delete: Option<String>,
    pub avatars_changed: bool,
    pub envelope: Envelope,
}

/// 单篇克隆（保存链单篇构造的共用件）：自总数据只读
/// 借用中按 id 取一篇的克隆，调用方在克隆上变更后经
/// save_memo_delta 落盘 + 写回数据信号。
pub fn memo_clone(backup: &moment_core::BackupFile, id: &str) -> Option<moment_core::Memo> {
    backup.memos.iter().find(|m| m.id.to_string() == id).cloned()
}

// ---- 新建未编辑不保存门（用户 2026-12-15）----
// 机制：新建延迟落盘（创建只进内存 + 登记创建指纹，不
// 写库），本门是 save_memo_delta / save_backup_full 两
// 写面的单点漏斗守卫——全部 upsert 路径（自动保存、标
// 题提交、背景、双栏落锚、wiki 换篇、退出保存）必经此
// 处，逐路设防必漏，故收口漏斗：
// - upsert 指纹与创建指纹等值：未编辑/删空回初始——从
//   未落盘则整笔跳过（刷新关页自然无此条），曾落盘则
//   改道 delete 定删（不进回收页）；
// - upsert 指纹偏离：照常落盘并记 persisted（首笔偏离
//   即新建篇的首次落盘，含只改背景/双栏等旁路笔；只改
//   头像走信封笔无 upsert，由编辑器指纹守望补首笔）；
// - delete 笔透传并清 persisted 记账。
// 登记生命周期：创建时 register，退出编辑页结算（保
// 存收口或丢弃）时 clear（main.rs on_close / wiki 换篇
// 结算）；登记在册期间备忘恒在编辑会话内，列表面操作
// （置顶/软删）够不着，不存在误拦存量篇的窗口。判据单
// 源在 crate::new_note（指纹字段全集与规范化登记）。
struct NewNoteGate {
    initial: crate::new_note::Fingerprint,
    persisted: bool,
}

thread_local! {
    static NEW_NOTE_GATES: RefCell<HashMap<String, NewNoteGate>> =
        RefCell::new(HashMap::new());
}

/// 创建登记：初始指纹入册（persisted=false，延迟落盘）。
pub fn register_new_note_gate(id: &str, initial: crate::new_note::Fingerprint) {
    NEW_NOTE_GATES.with(|g| {
        g.borrow_mut().insert(
            id.to_string(),
            NewNoteGate {
                initial,
                persisted: false,
            },
        );
    });
}

/// 退出结算摘登记（保存收口/丢弃两路同摘；摘后该篇即
/// 存量口径，后续打开退出不删）。
pub fn clear_new_note_gate(id: &str) {
    NEW_NOTE_GATES.with(|g| {
        g.borrow_mut().remove(id);
    });
}

/// 该新建篇是否已落盘（编辑器守望判首笔补写用）。
pub fn new_note_persisted(id: &str) -> bool {
    NEW_NOTE_GATES.with(|g| g.borrow().get(id).map(|s| s.persisted).unwrap_or(false))
}

/// 漏斗判定：返回 Some(delta) 为改道后的落盘笔，None
/// 为整笔跳过（等值且从未落盘）。非登记篇原样透传。
fn gate_memo_delta(delta: &MemoDelta) -> Option<MemoDelta> {
    if let Some(del_id) = &delta.delete {
        NEW_NOTE_GATES.with(|g| {
            if let Some(s) = g.borrow_mut().get_mut(del_id) {
                s.persisted = false;
            }
        });
        return Some(MemoDelta {
            upsert: None,
            delete: delta.delete.clone(),
            avatars_changed: delta.avatars_changed,
            envelope: delta.envelope.clone(),
        });
    }
    let Some(memo) = &delta.upsert else {
        return Some(MemoDelta {
            upsert: None,
            delete: None,
            avatars_changed: delta.avatars_changed,
            envelope: delta.envelope.clone(),
        });
    };
    let id = memo.id.to_string();
    let avatar = delta
        .envelope
        .avatars
        .as_ref()
        .and_then(|a| a.get(&id))
        .and_then(|v| v.as_str());
    let now = crate::new_note::Fingerprint::of_memo(memo, avatar);
    let verdict = NEW_NOTE_GATES.with(|g| {
        let mut gates = g.borrow_mut();
        let gate = gates.get_mut(&id)?;
        if now == gate.initial {
            let was = gate.persisted;
            gate.persisted = false;
            Some((true, was, Vec::new()))
        } else {
            let first = !gate.persisted;
            gate.persisted = true;
            Some((false, first, now.diff_fields(&gate.initial)))
        }
    });
    let Some((equal, flag, diff)) = verdict else {
        // 非登记篇：原样透传（克隆信封，delta 本体借用）。
        return Some(MemoDelta {
            upsert: delta.upsert.clone(),
            delete: None,
            avatars_changed: delta.avatars_changed,
            envelope: delta.envelope.clone(),
        });
    };
    if equal {
        if flag {
            crate::diag::log(
                "EDIT",
                &format!("new note discard: fingerprint equal, persisted copy deleted id={id} src=new-note"),
            );
            Some(MemoDelta {
                upsert: None,
                delete: Some(id),
                avatars_changed: delta.avatars_changed,
                envelope: delta.envelope.clone(),
            })
        } else {
            crate::diag::trace(
                "EDIT",
                &format!("new note upsert skipped: fingerprint equal id={id}"),
            );
            None
        }
    } else {
        if flag {
            crate::diag::log(
                "EDIT",
                &format!(
                    "new note first persist id={id} diff={} src=new-note",
                    diff.join(",")
                ),
            );
        }
        Some(MemoDelta {
            upsert: delta.upsert.clone(),
            delete: None,
            avatars_changed: delta.avatars_changed,
            envelope: delta.envelope.clone(),
        })
    }
}

/// 全量写回过滤：登记在册且指纹等值的新建篇不入全量快
/// 照（防加载期归一/种子等全量笔把未编辑新建篇带落盘，
/// 刷新后成存量空篇）；其头像条目同摘（等值即头像未
/// 改，条目只可能是残留）。无命中时原样借用零克隆。
fn gate_backup_full(
    backup: &moment_core::BackupFile,
) -> Option<moment_core::BackupFile> {
    let drop_ids: Vec<String> = NEW_NOTE_GATES.with(|g| {
        let gates = g.borrow();
        if gates.is_empty() {
            return Vec::new();
        }
        backup
            .memos
            .iter()
            .filter(|m| {
                let id = m.id.to_string();
                gates.get(&id).is_some_and(|gate| {
                    let avatar = backup
                        .avatars
                        .as_ref()
                        .and_then(|a| a.get(&id))
                        .and_then(|v| v.as_str());
                    crate::new_note::Fingerprint::of_memo(m, avatar) == gate.initial
                })
            })
            .map(|m| m.id.to_string())
            .collect()
    });
    if drop_ids.is_empty() {
        return None;
    }
    crate::diag::log(
        "EDIT",
        &format!(
            "new note discard: stripped from full save ids={} src=new-note",
            drop_ids.join(",")
        ),
    );
    let mut filtered = backup.clone();
    filtered
        .memos
        .retain(|m| !drop_ids.contains(&m.id.to_string()));
    if let Some(avatars) = filtered.avatars.as_mut().and_then(|a| a.as_object_mut()) {
        for id in &drop_ids {
            avatars.remove(id);
        }
    }
    Some(filtered)
}

// ---- C2 保存世代适配层（core::save_gen 单源语义）----
// 门面六写面全经本串行队列落地：四整表面（memo/
// manifest 普通笔同键排队合并、连打只落终态；full/
// import 屏障作废排队旧笔、旧会话不复活）+ 附件
// put/delete 保序笔（不合并、屏障不作废、FIFO 保序，
// attachq 批收口 C2 遗留）。旧形态附件绕队列直写 IDB：
// put 可在导入清店后落地复活孤儿、delete 可在导入替
// 换后落地删掉导入字节、写删交错终态由 IDB 事务创建
// 序（open_db 时序）而非提交序决定——本层根治该竞速。
// 等待方以 Promise 挂起，推进/作废由状态机裁决唤醒；
// 作废笔按 Ok 收口（已被更新笔/屏障覆盖，非失败）；
// 保序笔永不作废，等待即真实落地。
// 取消守卫（A3，2026-12-11）：票据自提交起由 SeqGuard
// 持有跨全部 await（排队等待 + 落盘写），写面 future
// 被组件卸载取消（Dioxus spawn 随卸载 drop，editor.rs
// 出场注已实证此形态）时守卫 Drop 以 core cancel 推进
// /摘除本笔并记 Diag cancel-advance 断点——旧形态六
// 写面只靠正常路径 seq_finish 推进，取消即运行位永久
// 占用、后续保存整会话静默不落盘且 Diag 无断点。正常
// 落地经 guard.finish() 解除武装后推进，不记取消行；
// 已作废笔守卫 Drop 为 Absent 无-op，不误推队列。
#[cfg(not(feature = "sqlite-backend"))]
use std::collections::HashMap;

struct SeqState {
    machine: moment_core::SaveGenMachine,
    waiters: HashMap<u64, js_sys::Function>,
}

thread_local! {
    static SEQ: RefCell<SeqState> = RefCell::new(SeqState {
        machine: moment_core::SaveGenMachine::new(),
        waiters: HashMap::new(),
    });
}

enum Turn {
    Run(SeqGuard),
    Superseded,
}

/// 票据取消守卫：持票跨排队/落盘全部 await，正常落
/// 地 finish() 解除武装并推进队列；future 被卸载取消
/// 时 Drop 以 cancel 推进/摘除本笔（见适配层头注）。
struct SeqGuard {
    ticket: moment_core::SaveTicket,
    armed: bool,
}

impl SeqGuard {
    /// 正常落地收口：解除武装后推进队首（不记取消
    /// 行）；本守卫随即 Drop 为无-op。
    fn finish(mut self) {
        self.armed = false;
        seq_finish(&self.ticket);
    }
}

impl Drop for SeqGuard {
    fn drop(&mut self) {
        if self.armed {
            seq_cancel(&self.ticket);
        }
    }
}

/// 队列笔类（core::save_gen 三提交面单点映射）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum SeqKind {
    Normal,
    Barrier,
    Ordered,
}

fn seq_wake(state: &mut SeqState, id: u64, run: bool) {
    if let Some(f) = state.waiters.remove(&id) {
        let _ = f.call1(&JsValue::UNDEFINED, &JsValue::from_bool(run));
    }
}

async fn seq_acquire(key: &str, kind: SeqKind) -> Turn {
    let (ticket, run_now) = SEQ.with(|s| {
        let mut state = s.borrow_mut();
        let outcome = match kind {
            SeqKind::Normal => state.machine.submit(key),
            SeqKind::Barrier => state.machine.submit_barrier(key),
            SeqKind::Ordered => state.machine.submit_ordered(key),
        };
        // 决策记行：合并/作废是世代裁决点，常开记行；
        // 直跑/排队走 trace（热路径流水）。
        match &outcome.decision {
            moment_core::SubmitDecision::Coalesced { replaced } => {
                crate::diag::log(
                    "SAVE",
                    &format!(
                        "savegen coalesce key={key} gen={} replaced_gen={} src=persist",
                        outcome.ticket.gen, replaced.gen
                    ),
                );
                seq_wake(&mut state, replaced.id, false);
            }
            moment_core::SubmitDecision::Run => {
                crate::diag::trace(
                    "SAVE",
                    &format!(
                        "savegen run key={key} gen={} epoch={} kind={kind:?}",
                        outcome.ticket.gen, outcome.ticket.epoch
                    ),
                );
            }
            moment_core::SubmitDecision::Queued => {
                crate::diag::trace(
                    "SAVE",
                    &format!(
                        "savegen queue key={key} gen={} epoch={} kind={kind:?}",
                        outcome.ticket.gen, outcome.ticket.epoch
                    ),
                );
            }
        }
        for inv in &outcome.invalidated {
            crate::diag::log(
                "SAVE",
                &format!(
                    "savegen invalidate key={} gen={} epoch={} by_barrier_gen={}",
                    inv.key, inv.gen, inv.epoch, outcome.ticket.gen
                ),
            );
            seq_wake(&mut state, inv.id, false);
        }
        let run_now = matches!(outcome.decision, moment_core::SubmitDecision::Run);
        (outcome.ticket, run_now)
    });
    // 守卫自提交起武装：排队等待 await 点被取消时
    // Drop 摘除本笔，落盘 await 点被取消时 Drop 推进
    // 队首，两取消面同守卫收口。
    let guard = SeqGuard {
        ticket,
        armed: true,
    };
    if run_now {
        return Turn::Run(guard);
    }
    let id = guard.ticket.id;
    let promise = js_sys::Promise::new(&mut |resolve, _reject| {
        SEQ.with(|s| {
            s.borrow_mut().waiters.insert(id, resolve);
        });
    });
    match wasm_bindgen_futures::JsFuture::from(promise).await {
        Ok(v) if v.as_bool() == Some(true) => Turn::Run(guard),
        // 已被合并/屏障作废：守卫在此 Drop，cancel 为
        // Absent 无-op（作废裁决已记行，不重复记取消）。
        _ => Turn::Superseded,
    }
}

fn seq_finish(ticket: &moment_core::SaveTicket) {
    SEQ.with(|s| {
        let mut state = s.borrow_mut();
        if let Some(next) = state.machine.complete(ticket.id) {
            seq_wake(&mut state, next.id, true);
        }
    });
}

/// 取消推进（SeqGuard Drop 单点）：运行笔取消推进队
/// 首并唤醒、排队笔取消摘除并清等待方，Diag 常开记
/// cancel-advance 决策行（堵死断点可读：key/gen/state/
/// next_gen）；Absent（已作废/已完成）静默无-op。
/// try_borrow 防 Drop 重入 panic（panic=abort 下守卫
/// Drop 本不执行，本守卫只覆盖 future 取消面）；借用
/// 冲突理论不可达（唤醒只 resolve Promise、回调走微
/// 任务不重入），真发生时记 warn 断点不静默堵死。
fn seq_cancel(ticket: &moment_core::SaveTicket) {
    SEQ.with(|s| {
        let Ok(mut state) = s.try_borrow_mut() else {
            crate::diag::log_warn(
                "SAVE",
                &format!(
                    "savegen cancel-advance borrow-conflict key={} gen={} src=persist",
                    ticket.key, ticket.gen
                ),
            );
            return;
        };
        match state.machine.cancel(ticket.id) {
            moment_core::CancelOutcome::Advanced(next) => {
                crate::diag::log(
                    "SAVE",
                    &format!(
                        "savegen cancel-advance key={} gen={} epoch={} state=running next_gen={} src=persist",
                        ticket.key,
                        ticket.gen,
                        ticket.epoch,
                        next.as_ref()
                            .map(|t| t.gen.to_string())
                            .unwrap_or_else(|| "-".to_string())
                    ),
                );
                if let Some(next) = next {
                    seq_wake(&mut state, next.id, true);
                }
            }
            moment_core::CancelOutcome::RemovedQueued => {
                state.waiters.remove(&ticket.id);
                crate::diag::log(
                    "SAVE",
                    &format!(
                        "savegen cancel-advance key={} gen={} epoch={} state=queued src=persist",
                        ticket.key, ticket.gen, ticket.epoch
                    ),
                );
            }
            moment_core::CancelOutcome::Absent => {}
        }
    });
}

/// 保存失败用户面（G3）：实际落盘失败投失败 toast
/// （failtoast 通道，文案复用双端同键
/// failtoast.save_write）+ Diag 决策行。只读/阻断姿态
/// 的拒写不经此（常驻横幅已是用户面，防 toast 刷屏）；
/// save_all 失败调用方已有 toast，亦不经此。
fn report_save_failure(what: &str, err: &JsValue) {
    crate::diag::log(
        "SAVE",
        &format!("save failed user-notified what={what} err={err:?} src=persist"),
    );
    crate::failtoast::notice_warn(
        &crate::i18n::t("failtoast.save_write"),
        Some(&format!("{err:?}")),
    );
}

/// 编辑保存（单篇差量口径）。dual：SQLite 主写成功即
/// 成功，镜像失败只记行 + 置待对账标记，不让保存报错
/// （设计稿 §1.1）；sqlite 主写失败则整体失败（镜像不
/// 单独写，防分叉）。
pub async fn save_memo_delta(delta: &MemoDelta) -> Result<(), JsValue> {
    // 新建未编辑门（见 gate_memo_delta）：等值未落盘整笔
    // 跳过（Ok 收口，非失败）；等值曾落盘改道 delete。
    let gated;
    let delta = match gate_memo_delta(delta) {
        Some(d) => {
            gated = d;
            &gated
        }
        None => return Ok(()),
    };
    // 门面单点写门（B-5 续项收口）：只读/阻断姿态下在
    // 路由之前短路拒绝——不分后端形态、不落任何一臂，
    // 拒写记行在 writes_blocked 单点。各臂内同名闸保留
    // 作纵深（同一判据函数、非第二判据）。本门面原挂
    // 旧全量 delta 门面，B-7 保存链单篇化后由
    // save_memo_delta 继任（2026-12-03 合流批二轮对账）。
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    // C2 世代排队：同篇排队笔合并、异篇 FIFO；被合并
    // 作废按 Ok 收口（终态由更新笔落地）。
    let key = delta
        .upsert
        .as_ref()
        .map(|m| m.id.to_string())
        .or_else(|| delta.delete.clone())
        .unwrap_or_else(|| "envelope".to_string());
    let Turn::Run(guard) = seq_acquire(&key, SeqKind::Normal).await else {
        return Ok(());
    };
    let result = match route_backend() {
        Backend::Idb => crate::idb::save_memo_delta(
            delta.upsert.as_ref(),
            delta.delete.as_deref(),
            &delta.envelope.meta_json(),
        )
        .await
        .map(|_| ()),
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => sqlite::save_memo_delta(delta).await,
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::save_memo_delta(
            delta.upsert.as_ref(),
            delta.delete.as_deref(),
            &delta.envelope.meta_json(),
        )
        .await
        .map(|_| ()),
    };
    guard.finish();
    if let Err(e) = &result {
        report_save_failure("memo_delta", e);
    }
    result
}

/// 全量写回（加载期归一收敛）。dual 同 delta 的主写 +
/// 全量镜像口径。
pub async fn save_backup_full(backup: &moment_core::BackupFile) -> Result<(), JsValue> {
    // 新建未编辑门全量面（见 gate_backup_full）。
    let gated;
    let backup = match gate_backup_full(backup) {
        Some(b) => {
            gated = b;
            &gated
        }
        None => backup,
    };
    // 门面单点写门（同 save_memo_delta 注）。
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    // C2 屏障：全量写回作废排队旧笔（其内容已被全量
    // 快照覆盖），运行笔后落地。
    let Turn::Run(guard) = seq_acquire("full", SeqKind::Barrier).await else {
        return Ok(());
    };
    let result = match route_backend() {
        Backend::Idb => crate::idb::save_backup_full(backup).await.map(|_| ()),
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => sqlite::save_full(backup).await,
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::save_backup_full(backup).await.map(|_| ()),
    };
    guard.finish();
    if let Err(e) = &result {
        report_save_failure("backup_full", e);
    }
    result
}

/// 本会话附件在途登记注册表（纯逻辑，可单测）：三面
/// 同源持有——在途附件集（引用计数）、已回收集、清单
/// 已触计数。登记时机 = 门面写提交时（排队笔亦登记：
/// 冷启对账并发时其落地内容不得被回收/覆盖，判据见
/// reconcile_attachments 三重守卫）；C2 世代队列作废
/// 的笔（同键合并 / 屏障作废）永不落地，其登记必须
/// 随作废释放——否则作废笔的在途 id 与清单已触残留
/// 整会话，对账回收被误顺延到下次冷启（合并后
/// probe_kill_inflight ④ 孤儿红的登记面根因）。落地
/// 笔的在途 id 登记会话内不摘除（引用保存可能尚未
/// 落入对账快照，顺延下次冷启再判）；清单已触计数
/// 只计在途笔（提交未落地/未作废），落地即释放——
/// 已落地清单写会被对账双读复核看见，整会话保留只
/// 会让冷启期任一清单写（autopurge 定删 / 插入登记）
/// 把孤儿回收误顺延整会话（凭据生命周期缺口）。
#[derive(Default)]
struct SessionRegistry {
    /// 在途附件 id → 登记引用计数（put_attachment_blob 插入
    /// / save_all 导入登记；多笔同 id 叠加，作废释放只
    /// 减自己那一份）。
    inflight: Vec<(String, u32)>,
    /// 本会话冷启对账已回收的附件 id：呈现层 manifest
    /// 信号可能仍持有旧清单，后续插入以旧信号整表
    /// save_manifest 会把已摘条目复活——门面 save_manifest
    /// 落盘前按本集过滤。id 若被重新写入（put/save_all）
    /// 即摘除本集、恢复正常登记；登记笔被作废时恢复
    /// 其摘除的条目（该笔未落地、旧清单仍须过滤）。
    pruned: Vec<String>,
    /// 清单在途写计数（插入登记 / 导入 / 定删回收摘除
    /// 的 save_manifest / save_all 已提交未落地）：冷启
    /// 对账的清单摘除若与在途清单写交错，整表回写会
    /// 覆盖新登记——对账见计数非零即把本轮回收（字节
    /// + 清单条目同笔）顺延下次冷启，绝不只删字节留
    /// 清单条目（导出包会声明缺失附件）。作废与落地
    /// 都释放其计数（落地内容由双读复核看见）。
    manifest_touches: u32,
}

/// 一笔门面写的登记凭据：作废时凭此精确释放本笔登记
/// （在途 id 集、本笔自已回收集摘除的 id、是否触清单）。
struct SessionRegistration {
    inflight_ids: Vec<String>,
    pruned_removed: Vec<String>,
    manifest_touch: bool,
}

impl SessionRegistry {
    fn register(
        &mut self,
        ids: &[String],
        manifest_touch: bool,
    ) -> SessionRegistration {
        let mut pruned_removed = Vec::new();
        for id in ids {
            match self.inflight.iter_mut().find(|(x, _)| x == id) {
                Some((_, n)) => *n += 1,
                None => self.inflight.push((id.clone(), 1)),
            }
            if let Some(pos) = self.pruned.iter().position(|x| x == id) {
                self.pruned.remove(pos);
                pruned_removed.push(id.clone());
            }
        }
        if manifest_touch {
            self.manifest_touches += 1;
        }
        SessionRegistration {
            inflight_ids: ids.to_vec(),
            pruned_removed,
            manifest_touch,
        }
    }

    /// 作废笔登记释放：只减本笔份额；同 id 仍有其他笔
    /// 登记时在途身份保留。已回收集只恢复本笔摘除的
    /// 条目（未摘除过的 id 不入集，防误摘存续声明）。
    fn release(&mut self, reg: SessionRegistration) {
        for id in &reg.inflight_ids {
            if let Some(pos) = self.inflight.iter().position(|(x, _)| x == id) {
                self.inflight[pos].1 = self.inflight[pos].1.saturating_sub(1);
                if self.inflight[pos].1 == 0 {
                    self.inflight.remove(pos);
                }
            }
        }
        for id in reg.pruned_removed {
            if !self.pruned.contains(&id) {
                self.pruned.push(id);
            }
        }
        if reg.manifest_touch {
            self.manifest_touches = self.manifest_touches.saturating_sub(1);
        }
    }

    /// 落地笔登记收口：只释放清单在途计数（其内容已
    /// 落盘、对账双读复核可见，不再构成顺延因）；在途
    /// id 与已回收集摘除保留（引用保存可能未落入快照、
    /// 重新声明的 id 不再过滤，皆会话内口径不变）。
    fn release_landed(&mut self, reg: SessionRegistration) {
        if reg.manifest_touch {
            self.manifest_touches = self.manifest_touches.saturating_sub(1);
        }
    }

    fn inflight_ids(&self) -> Vec<String> {
        self.inflight.iter().map(|(id, _)| id.clone()).collect()
    }

    fn manifest_touched(&self) -> bool {
        self.manifest_touches > 0
    }

    fn note_pruned(&mut self, ids: &[String]) {
        for id in ids {
            if !self.pruned.contains(id) {
                self.pruned.push(id.clone());
            }
        }
    }
}

thread_local! {
    static SESSION_REGISTRY: RefCell<SessionRegistry> =
        const { RefCell::new(SessionRegistry {
            inflight: Vec::new(),
            pruned: Vec::new(),
            manifest_touches: 0,
        }) };
}

/// 在途登记单点（put_attachment_blob / save_all / save_manifest
/// 提交时调用）：返回凭据，C2 作废时凭据全释放（见
/// release_session_registration），落地时凭据收口（见
/// settle_session_registration），save_all/save_manifest
/// 凭据由 RegistrationGuard 持有、取消时 Drop 收口；
/// put 保序笔永不作废、凭据丢弃会话内保留。
fn note_session_registration(
    ids: &[String],
    manifest_touch: bool,
) -> SessionRegistration {
    SESSION_REGISTRY.with(|s| s.borrow_mut().register(ids, manifest_touch))
}

/// 作废笔登记释放 + Diag 决策行（登记面断点可读：作废
/// 笔不再误顺延对账回收）。
fn release_session_registration(reg: SessionRegistration, what: &str) {
    let atts = reg.inflight_ids.len();
    let touch = reg.manifest_touch;
    SESSION_REGISTRY.with(|s| s.borrow_mut().release(reg));
    crate::diag::log(
        "SAVE",
        &format!(
            "session registration released (superseded) what={what} atts={atts} manifest_touch={touch}"
        ),
    );
}

/// 落地笔登记收口 + Diag trace 行（清单在途计数释放，
/// 在途 id 保留；失败笔同收口——未落地内容由双读复核
/// 按真源判，失败残留不得误顺延回收整会话）。
fn settle_session_registration(reg: SessionRegistration, what: &str) {
    let touch = reg.manifest_touch;
    SESSION_REGISTRY.with(|s| s.borrow_mut().release_landed(reg));
    crate::diag::trace(
        "SAVE",
        &format!(
            "session registration released (landed) what={what} manifest_touch={touch}"
        ),
    );
}

/// 取消笔登记收口 + Diag 决策行：写面 future 被卸载
/// 取消时本笔可能已部分落地（与作废笔确定未落地不
/// 同），按落地口径只释放清单在途计数——不回滚在途
/// id 与已回收集摘除（保守顺延回收至下次冷启），但
/// manifest_touches 不得残留整会话误顺延对账（A3 登
/// 记面同洞）。
fn cancel_session_registration(reg: SessionRegistration, what: &str) {
    let touch = reg.manifest_touch;
    SESSION_REGISTRY.with(|s| s.borrow_mut().release_landed(reg));
    crate::diag::log(
        "SAVE",
        &format!(
            "session registration released (cancelled) what={what} manifest_touch={touch} src=persist"
        ),
    );
}

/// 登记凭据守卫（save_all / save_manifest）：持凭据跨
/// 排队/落盘 await，作废/落地显式收口解除武装；future
/// 被卸载取消时 Drop 按取消口径收口（见上），与
/// SeqGuard 同批解堵、不留登记残账。
struct RegistrationGuard {
    reg: Option<SessionRegistration>,
    what: &'static str,
}

impl RegistrationGuard {
    fn superseded(mut self) {
        if let Some(reg) = self.reg.take() {
            release_session_registration(reg, self.what);
        }
    }

    fn landed(mut self) {
        if let Some(reg) = self.reg.take() {
            settle_session_registration(reg, self.what);
        }
    }
}

impl Drop for RegistrationGuard {
    fn drop(&mut self) {
        if let Some(reg) = self.reg.take() {
            cancel_session_registration(reg, self.what);
        }
    }
}

#[cfg(feature = "sqlite-backend")]
fn session_inflight_atts() -> Vec<String> {
    SESSION_REGISTRY.with(|s| s.borrow().inflight_ids())
}

#[cfg(feature = "sqlite-backend")]
fn session_manifest_touched() -> bool {
    SESSION_REGISTRY.with(|s| s.borrow().manifest_touched())
}

#[cfg(feature = "sqlite-backend")]
fn note_session_atts_pruned(ids: &[String]) {
    SESSION_REGISTRY.with(|s| s.borrow_mut().note_pruned(ids));
}

/// save_manifest 落盘前过滤本会话已回收条目（防旧信号
/// 整表回写复活）；无已回收集或无命中时原文直通。
fn strip_session_pruned(raw: &str) -> String {
    SESSION_REGISTRY.with(|s| {
        crate::recycle::prune_manifest(raw, &s.borrow().pruned)
            .unwrap_or_else(|| raw.to_string())
    })
}

/// 导入（两段提交，设计稿 §5.6）：SQLite import_library
/// 与 IDB 侧落盘无法同事务——dual 的 IDB 段是全量镜像，
/// sqlite 的 IDB 段只是附件替换；任一段失败分别记 Diag，
/// 半成品由下次冷启对账（dual）收敛。附件按引用取调用
/// 方的解析产物图（BTreeMap），全链不再复制第二份
/// （B-8 根治，fix_b5_b8 报告）。
pub async fn save_all(
    memos_json: &str,
    manifest_raw: &str,
    attachments: &std::collections::BTreeMap<String, web_sys::Blob>,
) -> Result<(), JsValue> {
    // 门面单点写门（同 save_memo_delta 注）。
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    // 导入在途登记（提交时）：附件集与清单整表写入属在
    // 途面，冷启对账并发时不得回收/覆盖（判据见
    // SessionRegistry）；本笔若被后续屏障作废永不落地，
    // 登记随作废释放、不误顺延回收。
    let registration = RegistrationGuard {
        reg: Some(note_session_registration(
            &attachments.keys().cloned().collect::<Vec<_>>(),
            true,
        )),
        what: "import",
    };
    // C2 屏障：导入替换作废排队旧会话笔（旧篇不复
    // 活），运行笔后落地。失败用户面归调用方 toast。
    let Turn::Run(guard) = seq_acquire("import", SeqKind::Barrier).await else {
        registration.superseded();
        return Ok(());
    };
    let result = match route_backend() {
        Backend::Idb => crate::idb::save_all(memos_json, manifest_raw, attachments).await,
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => {
            sqlite::save_all(memos_json, manifest_raw, attachments).await
        }
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::save_all(memos_json, manifest_raw, attachments).await,
    };
    guard.finish();
    registration.landed();
    result
}

pub async fn save_manifest(manifest_raw: &str) -> Result<(), JsValue> {
    // 门面单点写门（同 save_memo_delta 注）。
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    // 清单在途登记（提交时）+ 已回收条目过滤（判据见
    // SessionRegistry）；本笔若被同键合并/屏障作废永不
    // 落地，登记随作废释放、不误顺延回收。
    let registration = RegistrationGuard {
        reg: Some(note_session_registration(&[], true)),
        what: "manifest",
    };
    let manifest_raw = strip_session_pruned(manifest_raw);
    let Turn::Run(guard) = seq_acquire("manifest", SeqKind::Normal).await else {
        registration.superseded();
        return Ok(());
    };
    let result = match route_backend() {
        Backend::Idb => crate::idb::save_manifest(&manifest_raw).await,
        #[cfg(feature = "sqlite-backend")]
        Backend::Dual | Backend::Sqlite => sqlite::save_manifest(&manifest_raw).await,
        #[cfg(not(feature = "sqlite-backend"))]
        _ => crate::idb::save_manifest(&manifest_raw).await,
    };
    guard.finish();
    registration.landed();
    if let Err(e) = &result {
        report_save_failure("manifest", e);
    }
    result
}

pub async fn put_attachment_blob(id: &str, blob: &web_sys::Blob) -> Result<(), JsValue> {
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    // 插入在途登记（提交时）：引用篇目保存未落盘前杀
    // 页，字节 + 清单登记成孤儿由下次冷启对账回收；本
    // 会话对账并发时本 id 不得被当孤儿删（判据见
    // SessionRegistry）。保序笔永不作废，登记凭据丢
    // 弃、会话内保留（同旧口径）。
    let _ = note_session_registration(&[id.to_string()], false);
    // C2 保序排队（attachq）：与四整表面同队 FIFO——
    // 本笔提交在导入屏障前即在清店前落地（随后被整表
    // 替换收口，不复活孤儿），提交在屏障后即在替换后
    // 落地；与同 id delete 的终态由提交序决定。等待即
    // 真实落地，Superseded 不可能发生（机制保证，防御
    // 支按失败收口不撒谎）。失败用户面归调用方既有
    // attach.*_save_failed toast（文案行为锁在位），本
    // 门面只记 Diag 决策行不重复投 toast。
    let Turn::Run(guard) =
        seq_acquire(&format!("attach:{id}"), SeqKind::Ordered).await
    else {
        crate::diag::log_warn(
            "SAVE",
            &format!("attach put superseded (mechanism violation) id={id}"),
        );
        return Err(JsValue::from_str("attach put superseded"));
    };
    let result = crate::idb::put_attachment_blob(id, blob).await;
    guard.finish();
    if let Err(e) = &result {
        crate::diag::log(
            "SAVE",
            &format!("attach put failed id={id} err={e:?} src=persist"),
        );
    }
    result
}

pub async fn get_attachment_blob(id: &str) -> Option<web_sys::Blob> {
    crate::idb::get_attachment_blob(id).await
}

/// 附件在册 id 清单（回收漏斗的孤儿普查输入）：附件
/// 字节恒在 IDB 店（两形态同，见 persist 头注），直通。
pub async fn attachment_ids() -> Vec<String> {
    crate::idb::attachment_ids().await
}

/// 批量删除附件字节（回收页定删漏斗的孤儿回收）：
/// 与 put_attachment_blob 同门同队——附件恒走 IDB 店，保序
/// 笔 FIFO：提交在导入屏障前即在替换前落地（不误删
/// 导入字节），与同 id put 的终态由提交序决定。失败
/// 此前被调用方 `let _ =` 静默吞（字节残留无用户
/// 面），现同四整表面口径投 failtoast.save_write。
pub async fn delete_attachments(ids: &[String]) -> Result<(), JsValue> {
    #[cfg(feature = "sqlite-backend")]
    {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
    }
    if ids.is_empty() {
        return Ok(());
    }
    let key = format!("attach-del:{}+{}", ids[0], ids.len());
    let Turn::Run(guard) = seq_acquire(&key, SeqKind::Ordered).await else {
        crate::diag::log_warn(
            "SAVE",
            &format!("attach delete superseded (mechanism violation) n={}", ids.len()),
        );
        return Err(JsValue::from_str("attach delete superseded"));
    };
    let result = crate::idb::delete_attachments(ids).await;
    guard.finish();
    if let Err(e) = &result {
        report_save_failure("attach_delete", e);
    }
    result
}

/// [218] 附件字节数（不取字节本体）：回收站容量口径
/// 专用，走 idb 单点（与 get_attachment_blob 同店双读）。
pub async fn attachment_size(id: &str) -> Option<usize> {
    crate::idb::attachment_size(id).await
}

/// 冷启对账范围（纯决策，可单测）：备忘面与附件面
/// 分开裁决——备忘哈希对账只属 Dual 且本会话未对齐时
/// 执行；附件孤儿回收在一切可写姿态都必须有路径，
/// 真源随会话实际读写面走（SQLite 可达认 SQLite 存续
/// 引用集，IDB 降级 / Idb 形态认 IDB 组装引用集）。
/// 旧口径把会话已对齐 / 会话 IDB 降级 / Idb 形态整面
/// 跳过：迁移/导入对齐的会话、Worker 硬失败降级的会
/// 话（库 malformed 时每启皆降级）与 Idb 形态下，杀
/// 页孤儿字节 + 清单声明永无回收路径、跨冷启静默泄
/// 漏（合并后 probe_kill_inflight ④ 红的对账面根因：
/// Diag 实证 reconcile skipped: session-idb-only 而孤
/// 儿键存续）。只读/不可用仍整面跳过（无写权限不动
/// 刀），reason 为 Diag 记行口径（首个命中因）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum ReconcileScope {
    /// Dual 未对齐：备忘哈希收敛 + 附件集（SQLite 真源）。
    Full,
    /// 仅附件集，SQLite 真源（Sqlite 形态 / Dual 已对齐：
    /// 备忘面已对齐不冒充附件面已对齐，同 C3-2 口径）。
    AttachmentsOnly,
    /// 仅附件集，IDB 真源（会话 IDB 降级 / Idb 形态：
    /// 本会话读写面即 IDB，引用集以 IDB 组装为准）。
    AttachmentsOnlyIdb,
    Skip(&'static str),
}

#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn reconcile_scope(
    backend: Backend,
    readonly: bool,
    unavailable: bool,
    session_aligned: bool,
    session_idb_only: bool,
) -> ReconcileScope {
    if readonly {
        return ReconcileScope::Skip("readonly");
    }
    if unavailable {
        return ReconcileScope::Skip("unavailable");
    }
    // 会话实际读写面优先于配置形态：降级会话的真源是
    // IDB（SQLite 不可达，认其引用集无从执行）。
    if session_idb_only || backend == Backend::Idb {
        return ReconcileScope::AttachmentsOnlyIdb;
    }
    if session_aligned || backend == Backend::Sqlite {
        return ReconcileScope::AttachmentsOnly;
    }
    ReconcileScope::Full
}

/// 冷启对账（设计稿 §2）：列表首绘后由 App 异步调用。
/// 范围裁决见 reconcile_scope（备忘面与附件面分开，
/// 附件回收在一切可写姿态都有路径）。备忘收敛方向只有
/// SQLite → IDB；附件孤儿回收另摘 manifest 登记（见
/// sqlite::reconcile_attachments 判据）。返回本轮已摘除
/// 的 manifest 条目 id，调用方据此同步呈现层清单信号
/// （防旧信号导出/回写复活已回收条目）。
pub async fn reconcile_if_needed() -> Vec<String> {
    #[cfg(feature = "sqlite-backend")]
    {
        sqlite::reconcile().await
    }
    #[cfg(not(feature = "sqlite-backend"))]
    {
        Vec::new()
    }
}

/// 开关值解析（纯函数，可单测）：localStorage / URL 参
/// 数共用口径。无法识别 → None（调用方走构建默认）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn parse_backend_value(v: &str) -> Option<Backend> {
    match v {
        "idb" => Some(Backend::Idb),
        "dual" => Some(Backend::Dual),
        "sqlite" => Some(Backend::Sqlite),
        _ => None,
    }
}

/// Unavailable 定案前的有界重探次数（另计首次尝试，
/// 即非隐私签名在本启最多 4 次 init 尝试才定案）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub const UNAVAILABLE_REPROBES: u32 = 3;
/// 桥层 Failed 定案前的有界重探次数（另计首次尝试）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub const INIT_FAILED_REPROBES: u32 = 1;

/// Unavailable 再探决策（纯函数，可单测）：隐私签名
/// （政策性拒绝、重探必同果）永不再探——无痕支即时分
/// 流口径不变；其余签名在连续失败次数 strikes（本启
/// 已失败次数，≥1）未过上限时以全新 Worker 再探，吸
/// 收瞬时失败（见文件头定案证据口径）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn unavailable_should_reprobe(ephemeral: bool, strikes: u32) -> bool {
    !ephemeral && strikes <= UNAVAILABLE_REPROBES
}

/// 占用矛盾探活判据（纯函数）：本标签已持 Web Lock
/// （无现行版本持有者）却 SAH 占用——持有者只可能
/// 是旧版本标签或旧标签关闭后未释放的残留句柄/引
/// 擎拒绝。首轮重试即探活一次（旧口径等 3 轮只拖
/// 长误判占用呈现）：快照有应答 = 旧版持有者真在
/// 位，自动进只读；无应答 = 残留句柄假占用，记
/// Diag 并保留占用页即时出口，不冒充真值降级。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn occupied_contradiction_probe(
    claim_held: bool,
    retries: u32,
    probed: bool,
) -> bool {
    claim_held && retries >= 1 && !probed
}

/// 持有者心跳过期判据（纯函数）：心跳由持有标签每
/// 4s 写 localStorage，隐藏标签计时器被节流至约
/// 1 次/分钟，故过期阈值取 120s——阈内恒判存活不
/// 误杀后台持有者；无心跳（旧版本持有者/从未写）
/// 不判过期（证据不足不下结论，负对照）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn holder_heartbeat_stale(hb_ts_ms: Option<i64>, now_ms: i64) -> bool {
    match hb_ts_ms {
        Some(ts) => now_ms - ts > 120_000,
        None => false,
    }
}

/// 存量残留自愈探活判据（纯函数）：心跳过期即持有者
/// 已死/冻结（旧浏览器未释放锁的存量残留），不论本标
/// 签 Web Lock 排队与否都探活一次——旧口径过期只记
/// Diag 不接消费方、排队面永不探活，残留只能干等。
/// 有应答 = 持有者真在位进只读；无应答 = 清过期心跳
/// 键并以全新 Worker 继续接管重试（句柄真释放即自愈，
/// 不冒充真值降级）。无心跳不触发（负对照同上）。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn holder_stale_probe(hb_stale: bool, probed: bool) -> bool {
    hb_stale && !probed
}

/// 桥层 Failed 再探决策（纯函数，可单测）：首次失败
/// 先以全新 Worker 再探一次（部署切换期资产不一致、
/// spawn 瞬时失败等只坏一次的形态），连续两次失败才
/// 定案硬失败姿态。
#[cfg_attr(not(feature = "sqlite-backend"), allow(dead_code))]
pub fn init_failed_should_reprobe(strikes: u32) -> bool {
    strikes <= INIT_FAILED_REPROBES
}

/// 对账漂移计数（纯函数，可单测）：put = SQLite 有而镜
/// 像缺失或哈希不同；del = 镜像有而 SQLite 已无。
#[cfg(feature = "sqlite-backend")]
fn drift_counts(
    sqlite_hashes: &HashMap<String, u64>,
    idb_hashes: &HashMap<String, u64>,
) -> (usize, usize) {
    let mut put = 0usize;
    let mut del = 0usize;
    for (id, h) in sqlite_hashes {
        match idb_hashes.get(id) {
            Some(ih) if ih == h => {}
            _ => put += 1,
        }
    }
    for id in idb_hashes.keys() {
        if !sqlite_hashes.contains_key(id) {
            del += 1;
        }
    }
    (put, del)
}

/// 附件对账计划（纯函数，可单测；与原生孤儿回收
/// storage::reclaim_orphans_tx 同判据）：真源 = 存续备
/// 忘引用集 referenced（含回收集内篇的引用）；manifest
/// 声明不是真源——插入链先写字节 + 清单登记、后存引
/// 用篇目，保存未落盘即杀页时清单已声明而引用不存在，
/// 旧判据（真源 = 清单 ∪ 引用）把该孤儿当真源永久泄
/// 漏。missing = 被引用而字节缺（无从恢复，记账待补
/// 导入）；孤儿候选 = （字节店 ∪ 清单声明）− 引用集，
/// 其中本会话在途集 inflight（插入/导入登记、引用保存
/// 可能未落入快照）顺延 deferred、其余 reclaim（字节
/// 与清单条目同笔摘除）。三集均升序。
#[cfg(feature = "sqlite-backend")]
#[cfg_attr(test, derive(Debug, PartialEq, Eq))]
struct AttachmentReconcilePlan {
    missing: Vec<String>,
    reclaim: Vec<String>,
    deferred: Vec<String>,
}

/// 升序 id 集成员判定（三集入参均为升序去重 Vec）。
#[cfg(feature = "sqlite-backend")]
fn sorted_contains(set: &[String], id: &str) -> bool {
    set.binary_search_by(|x| x.as_str().cmp(id)).is_ok()
}

#[cfg(feature = "sqlite-backend")]
fn attachment_reconcile_plan(
    referenced: &[String],
    manifest_keys: &[String],
    actual_ids: &[String],
    inflight: &[String],
) -> AttachmentReconcilePlan {
    let missing: Vec<String> = referenced
        .iter()
        .filter(|id| !sorted_contains(actual_ids, id))
        .cloned()
        .collect();
    let mut reclaim: Vec<String> = Vec::new();
    let mut deferred: Vec<String> = Vec::new();
    for id in actual_ids.iter().chain(
        manifest_keys
            .iter()
            .filter(|id| !sorted_contains(actual_ids, id)),
    ) {
        if sorted_contains(referenced, id) {
            continue;
        }
        if inflight.contains(id) {
            deferred.push(id.clone());
        } else {
            reclaim.push(id.clone());
        }
    }
    reclaim.sort();
    deferred.sort();
    AttachmentReconcilePlan {
        missing,
        reclaim,
        deferred,
    }
}

/// 附件集指纹（Diag 记账用）：(id, 哈希）升序拼接后
/// 再 FNV——同一附件集在任何会话复算同值，分叉前后
/// 各留一枚即可在 Diag 里对账。
#[cfg(feature = "sqlite-backend")]
fn attachment_set_fingerprint(actual: &[(String, u64)]) -> u64 {
    let mut sorted: Vec<&(String, u64)> = actual.iter().collect();
    sorted.sort();
    let mut acc = String::new();
    for (id, h) in sorted {
        acc.push_str(id);
        acc.push(':');
        acc.push_str(&h.to_string());
        acc.push('\n');
    }
    moment_core::fnv1a_64(acc.as_bytes())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn auto_backend_is_sqlite_and_fallback_policy() {
        // 用户 2026-12-08 裁定提前切纯 SQLite：默认与
        // stored-auto 落 Sqlite（显式值解析不变，见下测）；
        // OPFS 不可用/硬失败时 Dual 与 Sqlite 均会话 IDB
        // 降级（无痕不破），Idb 不经此分流（负对照）。
        assert_eq!(auto_backend(), Backend::Sqlite);
        assert!(session_fallback_on_unavailable(Backend::Sqlite));
        assert!(session_fallback_on_unavailable(Backend::Dual));
        assert!(!session_fallback_on_unavailable(Backend::Idb));
    }

    #[test]
    fn backend_value_parsing() {
        assert_eq!(parse_backend_value("idb"), Some(Backend::Idb));
        assert_eq!(parse_backend_value("dual"), Some(Backend::Dual));
        assert_eq!(parse_backend_value("sqlite"), Some(Backend::Sqlite));
        assert_eq!(parse_backend_value("auto"), None);
        assert_eq!(parse_backend_value(""), None);
    }

    #[test]
    fn reconcile_scope_decision() {
        // 备忘面与附件面分开裁决：Dual 未对齐全对账；
        // Sqlite / 已对齐只对附件集（SQLite 真源，C3-2
        // 口径：备忘已对齐不冒充附件已对齐）；IDB 降级 /
        // Idb 形态只对附件集（IDB 真源，孤儿回收不得整
        // 面跳过——库 malformed 每启降级时旧口径永不回
        // 收）；只读/不可用负对照仍整面跳过且优先于形态。
        assert_eq!(
            reconcile_scope(Backend::Dual, false, false, false, false),
            ReconcileScope::Full
        );
        assert_eq!(
            reconcile_scope(Backend::Sqlite, false, false, false, false),
            ReconcileScope::AttachmentsOnly
        );
        assert_eq!(
            reconcile_scope(Backend::Dual, false, false, true, false),
            ReconcileScope::AttachmentsOnly
        );
        assert_eq!(
            reconcile_scope(Backend::Idb, false, false, false, false),
            ReconcileScope::AttachmentsOnlyIdb
        );
        assert_eq!(
            reconcile_scope(Backend::Dual, false, false, false, true),
            ReconcileScope::AttachmentsOnlyIdb
        );
        // 降级优先于已对齐（会话读写面即 IDB）。
        assert_eq!(
            reconcile_scope(Backend::Dual, false, false, true, true),
            ReconcileScope::AttachmentsOnlyIdb
        );
        assert_eq!(
            reconcile_scope(Backend::Sqlite, true, false, false, false),
            ReconcileScope::Skip("readonly")
        );
        assert_eq!(
            reconcile_scope(Backend::Dual, false, true, false, true),
            ReconcileScope::Skip("unavailable")
        );
    }

    #[test]
    fn session_registration_release_on_supersede() {
        // C2 作废笔登记释放（合并回归锁）：作废的导入/
        // 清单笔永不落地，其在途 id 与清单已触不得残留
        // 误顺延对账回收；同 id 其他笔登记仍在时在途身
        // 份保留（负对照）；已回收集只恢复作废笔摘除的
        // 条目，未摘除过的存续 id 不被误入集。
        let mut reg = SessionRegistry::default();
        reg.note_pruned(&["gone".to_string()]);
        let import = reg.register(&["gone".to_string(), "new".to_string()], true);
        assert!(reg.manifest_touched());
        assert_eq!(reg.inflight_ids().len(), 2);
        assert!(reg.pruned.is_empty());
        reg.release(import);
        assert!(!reg.manifest_touched());
        assert!(reg.inflight_ids().is_empty());
        assert_eq!(reg.pruned, vec!["gone".to_string()]);

        // 负对照：put 登记同 id 后导入笔作废，put 的在
        // 途身份与清单在途计数（另一未落地笔）不被误释。
        let _put = reg.register(&["kept".to_string()], false);
        let landed = reg.register(&[], true);
        let import2 = reg.register(&["kept".to_string()], true);
        reg.release(import2);
        assert_eq!(reg.inflight_ids(), vec!["kept".to_string()]);
        assert!(reg.manifest_touched());

        // 落地收口：清单在途计数释放（已落地写由双读
        // 复核看见、不得误顺延回收整会话），在途 id 身
        // 份保留（引用保存可能未落入快照，负对照）。
        reg.release_landed(landed);
        assert!(!reg.manifest_touched());
        assert_eq!(reg.inflight_ids(), vec!["kept".to_string()]);
    }

    #[test]
    fn unavailable_reprobe_decision() {
        // 隐私签名：政策性拒绝、重探必同果——任何次数
        // 都不再探（无痕支即时分流的负对照面）。
        assert!(!unavailable_should_reprobe(true, 1));
        assert!(!unavailable_should_reprobe(true, 99));
        // 一般签名：上限内再探（吸收瞬时失败），首次与
        // 末次再探边界逐值钉死，过限即定案。
        assert!(unavailable_should_reprobe(false, 1));
        assert!(unavailable_should_reprobe(false, UNAVAILABLE_REPROBES));
        assert!(!unavailable_should_reprobe(false, UNAVAILABLE_REPROBES + 1));
    }

    #[test]
    fn occupied_contradiction_probe_decision() {
        assert!(occupied_contradiction_probe(true, 1, false));
        assert!(occupied_contradiction_probe(true, 9, false));
        // 负对照：排队中（真持有者）/首轮未重试/已探过不探。
        assert!(!occupied_contradiction_probe(false, 9, false));
        assert!(!occupied_contradiction_probe(true, 0, false));
        assert!(!occupied_contradiction_probe(true, 9, true));
    }

    #[test]
    fn holder_heartbeat_stale_decision() {
        // 节流窗内（≤120s）恒存活，过阈才判过期。
        assert!(!holder_heartbeat_stale(Some(0), 120_000));
        assert!(holder_heartbeat_stale(Some(0), 120_001));
        // 负对照：无心跳不判过期（旧版持有者证据不足）。
        assert!(!holder_heartbeat_stale(None, 9_999_999));
        // 过期即探活一次（排队面同触发），已探不重复；
        // 未过期不探（负对照）。
        assert!(holder_stale_probe(true, false));
        assert!(!holder_stale_probe(true, true));
        assert!(!holder_stale_probe(false, false));
    }

    #[test]
    fn init_failed_reprobe_decision() {
        // 桥层失败只再探一次：首次再探、第二次定案。
        assert!(init_failed_should_reprobe(1));
        assert!(!init_failed_should_reprobe(2));
    }

    #[cfg(feature = "sqlite-backend")]
    #[test]
    fn fnv1a_matches_core_vectors() {
        // 与 moment_core::fnv1a_64（对账哈希单点）同口径
        // 的已知向量；实现已收口 core，本测守 web 消费面
        // 引用的就是单点（补丁债 B-9）。
        assert_eq!(moment_core::fnv1a_64(b""), 0xcbf2_9ce4_8422_2325);
        assert_eq!(moment_core::fnv1a_64(b"a"), 0xaf63_dc4c_8601_ec8c);
    }

    #[cfg(feature = "sqlite-backend")]
    #[test]
    fn drift_counting() {
        let mut s: HashMap<String, u64> = HashMap::new();
        let mut i: HashMap<String, u64> = HashMap::new();
        s.insert("a".into(), 1);
        s.insert("b".into(), 2);
        i.insert("a".into(), 1);
        i.insert("b".into(), 2);
        assert_eq!(drift_counts(&s, &i), (0, 0));
        // 内容漂移 → put。
        i.insert("b".into(), 99);
        assert_eq!(drift_counts(&s, &i), (1, 0));
        // 镜像缺失 → put；镜像多出 → del。
        i.remove("b");
        i.insert("ghost".into(), 7);
        assert_eq!(drift_counts(&s, &i), (1, 1));
        // 镜像全缺 → 全部 put。
        i.clear();
        assert_eq!(drift_counts(&s, &i), (2, 0));
    }

    #[cfg(feature = "sqlite-backend")]
    #[test]
    fn attachment_reconcile_plan_decision() {
        let set = |ids: &[&str]| -> Vec<String> {
            let mut v: Vec<String> =
                ids.iter().map(|s| s.to_string()).collect();
            v.sort();
            v
        };
        let none: Vec<String> = Vec::new();
        let empty = AttachmentReconcilePlan {
            missing: Vec::new(),
            reclaim: Vec::new(),
            deferred: Vec::new(),
        };
        // 引用/清单/字节三面一致 → 无动作。
        assert_eq!(
            attachment_reconcile_plan(
                &set(&["a1", "a2"]),
                &set(&["a1", "a2"]),
                &set(&["a1", "a2"]),
                &none,
            ),
            empty
        );
        // 被引用而字节缺 → missing（B-2 分叉形态），
        // 清单声明不改变判读。
        assert_eq!(
            attachment_reconcile_plan(
                &set(&["a1", "a2"]),
                &set(&["a1", "a2"]),
                &set(&["a1"]),
                &none,
            )
            .missing,
            vec!["a2".to_string()]
        );
        // 杀页孤儿负对照：字节已写、清单已声明、引用篇
        // 目保存未落盘 → reclaim（旧判据真源含清单声明
        // 时此形态恒被当真源、永久泄漏）。
        assert_eq!(
            attachment_reconcile_plan(
                &set(&["a1"]),
                &set(&["a1", "orphan"]),
                &set(&["a1", "orphan"]),
                &none,
            )
            .reclaim,
            vec!["orphan".to_string()]
        );
        // 清单孤儿条目（字节已无）→ reclaim 摘条目，
        // 不得计 missing（否则 dirty 永不清除）。
        let plan = attachment_reconcile_plan(
            &set(&["a1"]),
            &set(&["a1", "stale"]),
            &set(&["a1"]),
            &none,
        );
        assert_eq!(plan.reclaim, vec!["stale".to_string()]);
        assert!(plan.missing.is_empty());
        // 店有旧库残留（清单未声明）→ reclaim。
        assert_eq!(
            attachment_reconcile_plan(
                &set(&["a1"]),
                &set(&["a1"]),
                &set(&["a1", "ghost"]),
                &none,
            )
            .reclaim,
            vec!["ghost".to_string()]
        );
        // 被引用、字节在、清单未声明 → 保留（名册缺失
        // 不回收活附件）。
        assert_eq!(
            attachment_reconcile_plan(
                &set(&["a1"]),
                &set(&[]),
                &set(&["a1"]),
                &none,
            ),
            empty
        );
        // 本会话在途候选 → deferred 顺延，不得 reclaim；
        // 非在途候选同轮照常回收。
        let inflight: Vec<String> = vec!["fresh".to_string()];
        let plan = attachment_reconcile_plan(
            &set(&["a1"]),
            &set(&["a1", "fresh", "orphan"]),
            &set(&["a1", "fresh", "orphan"]),
            &inflight,
        );
        assert_eq!(plan.deferred, vec!["fresh".to_string()]);
        assert_eq!(plan.reclaim, vec!["orphan".to_string()]);
        // 指纹与输入序无关、同集同值。
        let shuffled: Vec<(String, u64)> =
            vec![("a2".to_string(), 22), ("a1".to_string(), 11)];
        let ordered: Vec<(String, u64)> =
            vec![("a1".to_string(), 11), ("a2".to_string(), 22)];
        assert_eq!(
            attachment_set_fingerprint(&shuffled),
            attachment_set_fingerprint(&ordered)
        );
    }

    #[test]
    fn prune_manifest_decision() {
        let raw = r#"{"version":1,"attachments":{"a1":{"name":"x"},"orphan":{"name":"y"}},"extra":true}"#;
        // 摘孤儿条目、其余字段原样保留。
        let pruned = crate::recycle::prune_manifest(raw, &["orphan".to_string()])
            .expect("prune hits");
        let v: serde_json::Value = serde_json::from_str(&pruned).unwrap();
        assert!(v["attachments"].get("orphan").is_none());
        assert!(v["attachments"].get("a1").is_some());
        assert_eq!(v["extra"], serde_json::json!(true));
        // 无命中 / 空集 / 坏形 → None 不写回。
        assert!(crate::recycle::prune_manifest(raw, &["nope".to_string()]).is_none());
        assert!(crate::recycle::prune_manifest(raw, &[]).is_none());
        assert!(crate::recycle::prune_manifest("not json", &["a1".to_string()]).is_none());
    }
}

#[cfg(feature = "sqlite-backend")]
mod sqlite {
    use super::*;

    /// 在途请求条目：resolve/reject 与超时句柄同存——
    /// 回复到达先摘超时、超时先到则摘条目并 reject，
    /// 两路互斥由「谁先从在途表 remove 成功谁落地」守恒。
    struct PendingCall {
        resolve: js_sys::Function,
        reject: js_sys::Function,
        timeout_id: i32,
    }

    /// 存储桥核心（B-3 根治，fix_b3_rpc_reliability_
    /// 20261203）：Worker 句柄、在途表与存活标记同居一
    /// 处——onerror / onmessageerror / 超时回调只持本核
    /// 心即可完成「全量 reject 在途 + 终止句柄 + 标记死
    /// 亡」，桥的死亡与重建是机制而非调用方约定。旧形
    /// 态三缺口在此一并消解：rpc 无超时（Worker 被浏览
    /// 器回收/终止后在途请求永久挂起）、错误事件无人接
    /// （挂死队列无事件可观测）、bridge() 只判存在不判
    /// 存活（死桥被反复递交新请求）。
    struct Bridge {
        worker: RefCell<Option<web_sys::Worker>>,
        pending: Rc<RefCell<HashMap<u32, PendingCall>>>,
        next_id: std::cell::Cell<u32>,
        /// 死亡标记：onerror / onmessageerror / 任一在途
        /// 超时置位；bridge() 见死桥先拆净再全新 spawn。
        dead: std::cell::Cell<bool>,
        /// 待 init 标记：每次 spawn 置位，init 回 ready
        /// 清除。死桥重建出的新 Worker 尚未开库——非
        /// init 的 rpc 先经 rpc() 内的 re-init 门补跑
        /// bridge_init 才放行本条，杜绝「新桥未 init、
        /// 后续请求全灭」。
        needs_init: std::cell::Cell<bool>,
        /// 就绪戳：spawn 时刻与最近一次收到回复的时刻
        /// （Date::now 口径）——存活判读与 Diag 对账面。
        born_ms: f64,
        last_reply_ms: std::cell::Cell<f64>,
    }

    thread_local! {
        static BRIDGE: RefCell<Option<Rc<Bridge>>> =
            const { RefCell::new(None) };
    }

    /// RPC 超时分级（毫秒）：init = spawn + SAHPool
    /// install 步位；读面（结果有界、慢即异常）；写面
    /// （整库序列化与落盘在 Worker 内、量级随库规模）。
    /// 超时是死亡判据而非失败猜测：Worker 失联后不再
    /// 回任何消息，唯有超时能把「永久挂起」变成「有界
    /// 失败 + Diag 有账 + 整桥拆除重建」。
    fn rpc_timeout_ms(cmd: &str) -> i32 {
        match cmd {
            "init" => 30_000,
            "load_all" | "memo_hashes" | "migration_status" => 20_000,
            _ => 60_000,
        }
    }

    /// 全量 reject 在途请求（桥死亡/拆除的统一落点）：
    /// 逐条摘超时、以同一错误原文 reject，返回条数供
    /// Diag 记账。在途请求永不静默孤儿化。
    fn reject_all_pending(bridge: &Bridge, err: &str) -> usize {
        let drained: Vec<PendingCall> = bridge
            .pending
            .borrow_mut()
            .drain()
            .map(|(_, call)| call)
            .collect();
        let n = drained.len();
        if let Some(w) = web_sys::window() {
            for call in &drained {
                w.clear_timeout_with_handle(call.timeout_id);
            }
        }
        let err = JsValue::from_str(err);
        for call in drained {
            let _ = call.reject.call1(&JsValue::UNDEFINED, &err);
        }
        n
    }

    /// 桥拆除（死亡收口单点）：置死亡标记 → 全量
    /// reject 在途 → 终止 Worker 句柄 → Diag 记行。已
    /// 死则幂等返回（onerror 与超时可能同命中一座桥）。
    /// 全局槽不在此清——bridge() 下次调用见死拆净重
    /// 建，或 reset_bridge 先行取走。
    fn teardown_bridge(bridge: &Rc<Bridge>, reason: &str) {
        if bridge.dead.replace(true) {
            return;
        }
        let n = reject_all_pending(bridge, &format!("storage bridge dead: {reason}"));
        if let Some(w) = bridge.worker.borrow_mut().take() {
            w.terminate();
        }
        crate::diag::log_warn(
            "SQLITE",
            &format!(
                "bridge teardown: {reason} pending_rejected={n} alive_ms={:.0}",
                js_sys::Date::now() - bridge.born_ms
            ),
        );
    }

    async fn sleep_ms(ms: i32) {
        let promise = js_sys::Promise::new(&mut |resolve, _| {
            let window = web_sys::window().expect("window");
            let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(&resolve, ms);
        });
        let _ = wasm_bindgen_futures::JsFuture::from(promise).await;
    }

    fn bridge() -> Result<Rc<Bridge>, String> {
        let existing = BRIDGE.with(|b| b.borrow().clone());
        if let Some(b) = existing {
            if !b.dead.get() {
                return Ok(b);
            }
            // 存活检查：死桥先拆净再重建——在途已在置死
            // 时全量 reject，此处只终止残句柄并清槽，绝
            // 不把新请求递给已知死亡的 Worker。
            if let Some(w) = b.worker.borrow_mut().take() {
                w.terminate();
            }
            BRIDGE.with(|slot| *slot.borrow_mut() = None);
        }
        // 预热接管（fix_web_boot_perf）：dist 外壳脚本在
        // index 解析期已 spawn 存储 Worker（其 wasm 下载/
        // 编译与主 wasm 并行，不再串行等 App 挂载后才起
        // 步），句柄挂 window.__mnStorageWorker；此处认领
        // 并清槽。预热期已报错（__mnStorageWorkerError 在
        // 位）或槽缺失/形态不符 → 全新 spawn，行为与预热
        // 前逐字一致。认领只发生在首座桥（重建走 spawn：
        // 槽已被清）。
        let prewarmed = web_sys::window().and_then(|w| {
            let err = js_sys::Reflect::get(&w, &JsValue::from_str("__mnStorageWorkerError"))
                .map(|v| v.is_truthy())
                .unwrap_or(false);
            let slot = js_sys::Reflect::get(&w, &JsValue::from_str("__mnStorageWorker")).ok()?;
            let _ = js_sys::Reflect::set(
                &w,
                &JsValue::from_str("__mnStorageWorker"),
                &JsValue::NULL,
            );
            if err {
                crate::diag::log(
                    "SQLITE",
                    "storage worker prewarm error, spawning fresh src=persist",
                );
                return None;
            }
            if slot.is_null() || slot.is_undefined() {
                return None;
            }
            slot.dyn_into::<web_sys::Worker>().ok()
        });
        let worker = match prewarmed {
            Some(w) => {
                crate::diag::log("SQLITE", "storage worker prewarm adopted src=persist");
                w
            }
            None => {
                let opts = web_sys::WorkerOptions::new();
                opts.set_type(web_sys::WorkerType::Module);
                web_sys::Worker::new_with_options("./storage-worker/worker.js", &opts)
                    .map_err(|e| format!("spawn worker: {e:?}"))?
            }
        };
        let now = js_sys::Date::now();
        let bridge = Rc::new(Bridge {
            worker: RefCell::new(None),
            pending: Rc::new(RefCell::new(HashMap::new())),
            next_id: std::cell::Cell::new(0),
            dead: std::cell::Cell::new(false),
            needs_init: std::cell::Cell::new(true),
            born_ms: now,
            last_reply_ms: std::cell::Cell::new(now),
        });
        let pending = bridge.pending.clone();
        let alive = bridge.clone();
        let onmessage = Closure::<dyn FnMut(web_sys::MessageEvent)>::new(
            move |e: web_sys::MessageEvent| {
                alive.last_reply_ms.set(js_sys::Date::now());
                let data = e.data();
                let id = js_sys::Reflect::get(&data, &JsValue::from_str("id"))
                    .ok()
                    .and_then(|v| v.as_f64())
                    .map(|v| v as u32);
                let Some(id) = id else { return };
                let slot = pending.borrow_mut().remove(&id);
                let Some(call) = slot else { return };
                if let Some(w) = web_sys::window() {
                    w.clear_timeout_with_handle(call.timeout_id);
                }
                let ok = js_sys::Reflect::get(&data, &JsValue::from_str("ok"))
                    .ok()
                    .and_then(|v| v.as_bool())
                    .unwrap_or(false);
                if ok {
                    let result = js_sys::Reflect::get(&data, &JsValue::from_str("result"))
                        .unwrap_or(JsValue::NULL);
                    let _ = call.resolve.call1(&JsValue::UNDEFINED, &result);
                } else {
                    let err = js_sys::Reflect::get(&data, &JsValue::from_str("error"))
                        .unwrap_or(JsValue::from_str("worker error"));
                    let _ = call.reject.call1(&JsValue::UNDEFINED, &err);
                }
            },
        );
        worker.set_onmessage(Some(onmessage.as_ref().unchecked_ref()));
        onmessage.forget();
        // 错误事件统一走桥拆除：Worker 崩溃/脚本加载失
        // 败（onerror）与消息结构化克隆失败（onmessage-
        // error）都意味着在途请求永无回复——当场全量
        // reject 并置死，后续请求经 bridge() 存活检查
        // 走新桥，不留挂死队列。
        let err_bridge = bridge.clone();
        // 事件面收 Event 不收 ErrorEvent：Worker 脚本
        // 加载失败时 Chromium 派发无 message 属性的
        // 通用 Event，ErrorEvent::message() 的胶水读
        // undefined.length 直接抛错、拆除回调永不执
        // 行、启动卡死开屏（线 BX 部署事故实证）——
        // message 经 Reflect 安全读，缺失回退占位。
        let onerror = Closure::<dyn FnMut(web_sys::Event)>::new(
            move |e: web_sys::Event| {
                let msg = js_sys::Reflect::get(
                    &e,
                    &JsValue::from_str("message"),
                )
                .ok()
                .and_then(|v| v.as_string())
                .filter(|s| !s.is_empty())
                .unwrap_or_else(|| "worker error event".to_string());
                teardown_bridge(&err_bridge, &format!("worker onerror: {msg}"));
            },
        );
        worker.set_onerror(Some(onerror.as_ref().unchecked_ref()));
        onerror.forget();
        let merr_bridge = bridge.clone();
        let onmessageerror = Closure::<dyn FnMut(web_sys::MessageEvent)>::new(
            move |_e: web_sys::MessageEvent| {
                teardown_bridge(&merr_bridge, "worker onmessageerror");
            },
        );
        worker.set_onmessageerror(Some(
            onmessageerror.as_ref().unchecked_ref(),
        ));
        onmessageerror.forget();
        *bridge.worker.borrow_mut() = Some(worker);
        BRIDGE.with(|b| *b.borrow_mut() = Some(bridge.clone()));
        Ok(bridge)
    }

    async fn rpc(cmd: &str, payload: JsValue) -> Result<serde_json::Value, String> {
        let bridge = bridge()?;
        // re-init 门：死桥重建后首条非 init 请求先补跑
        // init 握手（分类/打点走 bridge_init 单点），未
        // ready 即以确定性错误拒绝本条——新 Worker 未开
        // 库时任何存储命令都只会回协议错误，不如在桥层
        // 先收口。init 本身与首启 wait_ready 路径不受门
        // 影响（ready 后标记已清）。
        if cmd != "init" && bridge.needs_init.get() {
            crate::diag::log(
                "SQLITE",
                &format!("bridge re-init before {cmd} (post-teardown respawn)"),
            );
            // Box::pin 打破 rpc → bridge_init → rpc 的
            // async 递归环（E0733）。
            match Box::pin(bridge_init()).await {
                InitOutcome::Ready => {}
                InitOutcome::Occupied(info) => {
                    return Err(format!(
                        "bridge re-init occupied {}",
                        info.diag_tail()
                    ));
                }
                InitOutcome::Unavailable(info) => {
                    return Err(format!(
                        "bridge re-init unavailable {}",
                        info.diag_tail()
                    ));
                }
                InitOutcome::Failed(e) => {
                    return Err(format!("bridge re-init failed: {e}"));
                }
            }
        }
        let id = bridge.next_id.get() + 1;
        bridge.next_id.set(id);
        let msg = js_sys::Object::new();
        let _ = js_sys::Reflect::set(&msg, &JsValue::from_str("id"), &JsValue::from_f64(id as f64));
        let _ = js_sys::Reflect::set(&msg, &JsValue::from_str("cmd"), &JsValue::from_str(cmd));
        let _ = js_sys::Reflect::set(&msg, &JsValue::from_str("payload"), &payload);
        let timeout_ms = rpc_timeout_ms(cmd);
        let pending = bridge.pending.clone();
        let timeout_bridge = bridge.clone();
        let cmd_owned = cmd.to_string();
        let promise = js_sys::Promise::new(&mut |resolve, reject| {
            // 超时回调（一次性）：条目仍在在途表才算数
            // （回复先到已摘除并清超时）——摘除、记
            // Diag、reject 本条，再整桥拆除：单条超时即
            // Worker 失联实证，余下在途同命由拆除全量
            // reject，后续请求走新桥。执行器是 FnMut，
            // 先克隆再 move 进 FnOnce 回调。
            let timeout_bridge = timeout_bridge.clone();
            let cmd_owned = cmd_owned.clone();
            let on_timeout = Closure::once_into_js(move || {
                let call = timeout_bridge.pending.borrow_mut().remove(&id);
                if let Some(call) = call {
                    crate::diag::log_warn(
                        "SQLITE",
                        &format!(
                            "rpc timeout cmd={cmd_owned} id={id} after {timeout_ms}ms src=persist"
                        ),
                    );
                    let err = JsValue::from_str(&format!(
                        "rpc timeout: {cmd_owned} after {timeout_ms}ms"
                    ));
                    let _ = call.reject.call1(&JsValue::UNDEFINED, &err);
                    teardown_bridge(
                        &timeout_bridge,
                        &format!("rpc timeout cmd={cmd_owned}"),
                    );
                }
            });
            let timeout_id = web_sys::window()
                .and_then(|w| {
                    w.set_timeout_with_callback_and_timeout_and_arguments_0(
                        on_timeout.unchecked_ref(),
                        timeout_ms,
                    )
                    .ok()
                })
                .unwrap_or(0);
            pending.borrow_mut().insert(
                id,
                PendingCall {
                    resolve,
                    reject,
                    timeout_id,
                },
            );
        });
        let posted = {
            let wb = bridge.worker.borrow();
            match wb.as_ref() {
                Some(w) => w.post_message(&JsValue::from(msg)),
                None => Err(JsValue::UNDEFINED),
            }
        };
        if let Err(e) = posted {
            // 发送失败：条目与超时一并回收，不留孤儿。
            if let Some(call) = bridge.pending.borrow_mut().remove(&id) {
                if let Some(w) = web_sys::window() {
                    w.clear_timeout_with_handle(call.timeout_id);
                }
            }
            return Err(format!("post {cmd}: {e:?}"));
        }
        match wasm_bindgen_futures::JsFuture::from(promise).await {
            Ok(v) => {
                let v = serde_wasm_json(v);
                if cmd == "init"
                    && v.get("status").and_then(|s| s.as_str()) == Some("ready")
                {
                    bridge.needs_init.set(false);
                }
                Ok(v)
            }
            Err(e) => Err(e.as_string().unwrap_or_else(|| format!("{e:?}"))),
        }
    }

    /// Worker 回的结果是 JS 对象（worker.js 已把 rpc 的
    /// JSON 字符串解析回对象），经 JSON 往返转 serde 值。
    fn serde_wasm_json(v: JsValue) -> serde_json::Value {
        let s = js_sys::JSON::stringify(&v)
            .ok()
            .and_then(|s| s.as_string())
            .unwrap_or_else(|| "null".to_string());
        serde_json::from_str(&s).unwrap_or(serde_json::Value::Null)
    }

    fn obj_payload(pairs: &[(&str, JsValue)]) -> JsValue {
        let obj = js_sys::Object::new();
        for (k, v) in pairs {
            let _ = js_sys::Reflect::set(&obj, &JsValue::from_str(k), v);
        }
        obj.into()
    }

    // —— 池分区指纹（存储阻断第 5 项）——
    // SQLite 池命名对齐浏览器分区边界：localStorage 键
    // moment_pool_v1 存本分区的池 id——同分区各标签同值
    // （同池、独占口径不变）；异分区异值（异池、永不互
    // 挡，无痕侧得自有临时数据集）。Worker 无 localStorage
    // 访问权，指纹在主线程解析、经 init 载荷下传。
    // 存量不孤儿：键缺失时先看 IDB 存量——有存量回退现行
    // 默认池并写回 "default"（观察期现网用户的池就是默认
    // 名，首启升级不换池）；无存量才生成随机指纹写回。
    // 指纹只用随机值、不含设备/账号信息；Diag 只记指纹
    // 哈希前 4 位、不记全值。
    const POOL_KEY: &str = "moment_pool_v1";

    thread_local! {
        static POOL_ID: RefCell<Option<String>> = const { RefCell::new(None) };
    }

    fn pool_fp_valid(fp: &str) -> bool {
        !fp.is_empty()
            && fp.len() <= 32
            && fp.bytes()
                .all(|b| b.is_ascii_alphanumeric() || b == b'-')
    }

    fn random_pool_fp() -> String {
        let mut buf = [0u8; 8];
        let filled = web_sys::window()
            .and_then(|w| w.crypto().ok())
            .and_then(|c| c.get_random_values_with_u8_array(&mut buf).ok())
            .is_some();
        if !filled {
            for b in buf.iter_mut() {
                *b = (js_sys::Math::random() * 256.0) as u8;
            }
        }
        buf.iter().map(|b| format!("{b:02x}")).collect()
    }

    fn pool_fp_hash4(fp: &str) -> String {
        use std::collections::hash_map::DefaultHasher;
        use std::hash::{Hash, Hasher};
        let mut h = DefaultHasher::new();
        fp.hash(&mut h);
        format!("{:016x}", h.finish())[..4].to_string()
    }

    /// 池 id 解析（每页会话一次、结果缓存——Worker 重建
    /// 必须回到同一个池）。返回 "default" 或分区指纹。
    /// 解析临界区（读 LS → 探 IDB → 写回 LS）在支持 Web
    /// Locks 的浏览器以锁串行化（两标签同分区首启并发
    /// 时防双铸指纹分叉开池）；锁不可用/失败则直行解析
    /// （行为不回退）。default 的 Diag 行不在此记——实
    /// 际池目录由 Worker 探用后定，bridge_init 拿到回复
    /// 时以 `pool resolved: default dir=…` 记行。
    async fn resolve_pool_id() -> String {
        if let Some(id) = POOL_ID.with(|c| c.borrow().clone()) {
            return id;
        }
        if !run_pool_resolution_locked().await {
            resolve_pool_id_inner().await;
        }
        POOL_ID
            .with(|c| c.borrow().clone())
            .unwrap_or_else(|| "default".to_string())
    }

    /// 以 Web Locks（navigator.locks）串行执行池 id 解析
    /// 临界区；API 不存在/调用失败返回 false。经 js_sys
    /// 反射直调（web-sys 的 LockManager 是 unstable 面，
    /// 不为此开 cfg）；回调返回的 Promise 即临界区边界，
    /// 锁持有至解析完成。
    async fn run_pool_resolution_locked() -> bool {
        let Some(window) = web_sys::window() else {
            return false;
        };
        let nav = window.navigator();
        let locks = match js_sys::Reflect::get(&nav, &JsValue::from_str("locks")) {
            Ok(v) if !v.is_undefined() && !v.is_null() => v,
            _ => return false,
        };
        let request_fn: js_sys::Function =
            match js_sys::Reflect::get(&locks, &JsValue::from_str("request")) {
                Ok(f) if f.is_function() => f.unchecked_into(),
                _ => return false,
            };
        let cb = Closure::once(move |_lock: JsValue| {
            wasm_bindgen_futures::future_to_promise(async move {
                resolve_pool_id_inner().await;
                Ok(JsValue::UNDEFINED)
            })
        });
        let args = js_sys::Array::new();
        args.push(&JsValue::from_str("moment-pool-resolve"));
        args.push(cb.as_ref());
        let promise = match request_fn.apply(&locks, &args) {
            Ok(p) => js_sys::Promise::from(p),
            Err(_) => return false,
        };
        let out = wasm_bindgen_futures::JsFuture::from(promise).await;
        // 回调由引擎持有至锁释放，Rust 侧不提前 drop。
        cb.forget();
        out.is_ok()
    }

    /// 池 id 解析本体（临界区内执行，结果写缓存）。
    async fn resolve_pool_id_inner() {
        if POOL_ID.with(|c| c.borrow().is_some()) {
            return;
        }
        let ls = web_sys::window()
            .and_then(|w| w.local_storage().ok().flatten());
        let stored = ls
            .as_ref()
            .and_then(|s| s.get_item(POOL_KEY).ok().flatten());
        let id = match stored.as_deref() {
            Some("default") => "default".to_string(),
            Some(fp) if pool_fp_valid(fp) => fp.to_string(),
            _ => {
                if crate::idb::has_library_data().await {
                    if let Some(s) = &ls {
                        let _ = s.set_item(POOL_KEY, "default");
                    }
                    "default".to_string()
                } else {
                    let fp = random_pool_fp();
                    if let Some(s) = &ls {
                        let _ = s.set_item(POOL_KEY, &fp);
                    }
                    fp
                }
            }
        };
        if id != "default" {
            crate::diag::trace(
                "SQLITE",
                &format!("pool resolved: fp hash={}", pool_fp_hash4(&id)),
            );
        }
        POOL_ID.with(|c| *c.borrow_mut() = Some(id));
    }

    /// Worker init 的结构化失败信息（步位 + DOMException
    /// 名/原文）：分流与 Diag 打点的唯一依据，步位口径见
    /// storage-worker 的 classify_install_error（主线程不
    /// 再对错误文案做子串匹配）。
    #[derive(Clone)]
    struct InstallInfo {
        step: String,
        name: String,
        msg: String,
    }

    impl InstallInfo {
        fn from_reply(v: &serde_json::Value) -> Self {
            let get = |k: &str| {
                v.get(k)
                    .and_then(|s| s.as_str())
                    .unwrap_or_default()
                    .to_string()
            };
            InstallInfo {
                step: get("step"),
                name: get("err_name"),
                msg: get("err_msg"),
            }
        }

        /// Diag 行尾摘要（msg 截 160 字，与既有打点口径同）。
        fn diag_tail(&self) -> String {
            let cut: String = self.msg.chars().take(160).collect();
            format!("step={} name={} msg=\"{cut}\"", self.step, self.name)
        }

        /// 隐私/易失会话签名：无痕 OPFS 拒绝的实证形态
        /// （UnknownError + transient 话术，或 directory
        /// 步的 SecurityError）——横幅文案支别的判据。
        fn is_ephemeral_signature(&self) -> bool {
            (self.name == "UnknownError" && self.msg.contains("unknown transient reason"))
                || (self.name == "SecurityError" && self.step == "directory")
        }
    }

    enum InitOutcome {
        Ready,
        /// 真锁冲突（install 失败在 handle 步）。
        Occupied(InstallInfo),
        /// 本上下文存储不可用（install 失败在非 handle 步）。
        Unavailable(InstallInfo),
        /// 桥/协议层失败（spawn/post/回复形态异常）。
        Failed(String),
    }

    /// OPFS directory 步主线程预探（2026-12-23 无痕冷启
    /// 根治）：Worker install 第①步即 getDirectory，易失
    /// 上下文（无痕）在此必拒——此前须先下载+编译存储
    /// wasm（gz 约 0.9MB）才知道回落，与主 wasm 争抢
    /// 带宽/CPU，慢段大头。主线程同 API 预探（WebKit
    /// 易失上下文实测同签名 UnknownError 拒绝、Chromium
    /// 正常上下文通过）：拒绝即构造与 Worker 回报同形
    /// 的 InstallInfo（step=directory）直进会话降级，
    /// 不 spawn Worker；通过或 API 缺失则照常走 Worker
    /// （SAHPool 后续步仍由 Worker 定案，语义不变）。
    async fn opfs_directory_probe() -> Option<InstallInfo> {
        let window = web_sys::window()?;
        let nav = window.navigator();
        let storage = js_sys::Reflect::get(&nav, &JsValue::from_str("storage")).ok()?;
        if storage.is_undefined() || storage.is_null() {
            return None;
        }
        let get_dir = js_sys::Reflect::get(&storage, &JsValue::from_str("getDirectory"))
            .ok()
            .filter(|f| f.is_function())?;
        let promise = js_sys::Reflect::apply(
            &get_dir.unchecked_into::<js_sys::Function>(),
            &storage,
            &js_sys::Array::new(),
        )
        .ok()?;
        match wasm_bindgen_futures::JsFuture::from(js_sys::Promise::from(promise)).await {
            Ok(_) => None,
            Err(e) => {
                let name = js_sys::Reflect::get(&e, &JsValue::from_str("name"))
                    .ok()
                    .and_then(|v| v.as_string())
                    .unwrap_or_else(|| "UnknownError".to_string());
                let msg = js_sys::Reflect::get(&e, &JsValue::from_str("message"))
                    .ok()
                    .and_then(|v| v.as_string())
                    .unwrap_or_default();
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "opfs directory probe rejected name={name}, session fallback without worker spawn src=persist"
                    ),
                );
                Some(InstallInfo {
                    step: "directory".to_string(),
                    name,
                    msg,
                })
            }
        }
    }

    async fn bridge_init() -> InitOutcome {
        let pool = resolve_pool_id().await;
        let payload = obj_payload(&[("pool", JsValue::from_str(&pool))]);
        match rpc("init", payload).await {
            Ok(v) => match v.get("status").and_then(|s| s.as_str()) {
                Some("ready") => {
                    // 默认池的实际目录由 Worker 探用后定，
                    // 回复带回时在此记行（每会话一次）。
                    if pool == "default" {
                        log_default_pool_dir(&v);
                    }
                    log_pool_renamed(&v);
                    log_renormalize_outcome(&v);
                    // 预 init 命中记行（fix_web_boot_under_3s）：
                    // Worker 解析期已 install+开库+预载，本次
                    // init 取缓存回复——真机 Diag 凭此行与
                    // boot load segments 的 init_ms 对账尾段
                    // 是否已并行吃掉。
                    if v.get("preloaded").and_then(|b| b.as_bool()) == Some(true) {
                        crate::diag::log(
                            "SQLITE",
                            "storage worker preinit hit (install+preload parallel)",
                        );
                    }
                    InitOutcome::Ready
                }
                Some("occupied") => InitOutcome::Occupied(InstallInfo::from_reply(&v)),
                Some("unavailable") => {
                    InitOutcome::Unavailable(InstallInfo::from_reply(&v))
                }
                _ => InitOutcome::Failed(format!("unexpected init reply: {v}")),
            },
            Err(e) => InitOutcome::Failed(e),
        }
    }

    /// 默认池探用结果行：`pool resolved: default dir=…`
    /// （实际目录名由 Worker 回传，见 storage-worker 的
    /// resolve_default_pool）。
    fn log_default_pool_dir(v: &serde_json::Value) {
        static LOGGED: AtomicBool = AtomicBool::new(false);
        if LOGGED.swap(true, Ordering::Relaxed) {
            return;
        }
        let dir = v.get("pool_dir").and_then(|s| s.as_str()).unwrap_or("?");
        crate::diag::trace("SQLITE", &format!("pool resolved: default dir={dir}"));
    }

    /// 改名搬运留痕：Worker 本次 init 发生了整池搬运时
    /// 回复带 renamed_from（旧池目录），记
    /// `pool renamed: <旧目录> -> <新目录>`（每会话一次）。
    fn log_pool_renamed(v: &serde_json::Value) {
        static LOGGED: AtomicBool = AtomicBool::new(false);
        if LOGGED.swap(true, Ordering::Relaxed) {
            return;
        }
        if let Some(from) = v.get("renamed_from").and_then(|s| s.as_str()) {
            let dir = v.get("pool_dir").and_then(|s| s.as_str()).unwrap_or("?");
            crate::diag::log("SQLITE", &format!("pool renamed: {from} -> {dir}"));
        }
    }

    /// 开库重归一留痕（B-4）：Worker init 回复带回隔离
    /// 数与降级错误——隔离在位记行（原文在 SQLite 的
    /// quarantine_json），降级失败记 warn 行（本轮未升
    /// 戳、下个冷启重试，启动本身已继续）。每会话一次。
    fn log_renormalize_outcome(v: &serde_json::Value) {
        static LOGGED: AtomicBool = AtomicBool::new(false);
        if LOGGED.swap(true, Ordering::Relaxed) {
            return;
        }
        if let Some(err) = v.get("renormalize_error").and_then(|s| s.as_str()) {
            crate::diag::log_warn(
                "SQLITE",
                &format!("renormalize failed, startup continues: {err} src=persist"),
            );
        }
        let quarantined = v
            .get("renormalize_quarantined")
            .and_then(|n| n.as_u64())
            .unwrap_or(0);
        if quarantined > 0 {
            crate::diag::log(
                "SQLITE",
                &format!(
                    "renormalize quarantined={quarantined} (originals in sqlite quarantine_json)"
                ),
            );
        }
    }

    /// 终止并丢弃当前存储 Worker（接管重试专用，见
    /// wait_ready）：下一次 rpc 经 bridge() 全新 spawn。
    /// 「terminate 不孤儿化在途请求」由机制守恒而非调
    /// 用点约定：拆除经 teardown_bridge 单点——在途非
    /// 空先记 contract violation 行、再全量 reject 后
    /// 终止句柄；调用方无需自证无 RPC 在飞（B-3 根治，
    /// 旧形态此处直接 terminate 且靠注释约定）。
    /// 持有者心跳键（按池隔离，与 Web Lock 同界）。
    fn holder_hb_key(pool: &str) -> String {
        format!("moment_holder_hb_v1:{pool}")
    }

    fn read_holder_heartbeat(pool: &str) -> Option<i64> {
        web_sys::window()?
            .local_storage()
            .ok()
            .flatten()?
            .get_item(&holder_hb_key(pool))
            .ok()
            .flatten()?
            .parse::<i64>()
            .ok()
    }

    thread_local! {
        static HOLDER_HB_STARTED: std::cell::Cell<bool> =
            const { std::cell::Cell::new(false) };
    }

    /// 持有者心跳 + pagehide 确定性释放（占用锁残留根
    /// 治，用户 2026-12-22）：旧口径关页只广播、SAH 同
    /// 步句柄靠引擎回收，WebKit 残留未释放即让新标签
    /// 单标签误判占用。现持有期每 4s 写心跳（占用方
    /// 据此判持有者存活/冻结），pagehide 同拍清心跳并
    /// 终止存储 Worker——句柄随 Worker 死亡确定性释
    /// 放，不等引擎回收。进 bfcache 同触发：返回后首
    /// 条 RPC 经 re-init 门重建 Worker，不丢数据面。
    fn start_holder_heartbeat(pool: &str) {
        if HOLDER_HB_STARTED.with(|c| c.replace(true)) {
            return;
        }
        let pool_owned = pool.to_string();
        wasm_bindgen_futures::spawn_local(async move {
            loop {
                if let Some(ls) = web_sys::window()
                    .and_then(|w| w.local_storage().ok().flatten())
                {
                    let _ = ls.set_item(
                        &holder_hb_key(&pool_owned),
                        &(js_sys::Date::now() as i64).to_string(),
                    );
                }
                sleep_ms(4_000).await;
            }
        });
        let pool_hide = pool.to_string();
        let on_hide = Closure::<dyn FnMut()>::new(move || {
            if let Some(ls) = web_sys::window()
                .and_then(|w| w.local_storage().ok().flatten())
            {
                let _ = ls.remove_item(&holder_hb_key(&pool_hide));
            }
            let old = BRIDGE.with(|b| b.borrow_mut().take());
            if let Some(b) = old {
                teardown_bridge(&b, "pagehide holder release");
            }
            crate::diag::log(
                "SQLITE",
                "holder pagehide: heartbeat cleared, storage worker terminated (SAH released) src=persist",
            );
        });
        if let Some(w) = web_sys::window() {
            let _ = w.add_event_listener_with_callback(
                "pagehide",
                on_hide.as_ref().unchecked_ref(),
            );
        }
        on_hide.forget();
    }

    fn reset_bridge() {
        let old = BRIDGE.with(|b| b.borrow_mut().take());
        if let Some(b) = old {
            if !b.pending.borrow().is_empty() {
                crate::diag::log_warn(
                    "SQLITE",
                    "reset_bridge with rpc in flight (contract violation)",
                );
            }
            teardown_bridge(&b, "reset_bridge");
        }
    }

    /// 就绪等待的结局：Ready 之外两种退出都不再等待，
    /// 姿态由 load_state 按形态分流。Unavailable 携带
    /// 定案签名与本启尝试总次数（Diag 记账：定案是经
    /// 有界重探的连续失败、还是隐私签名一次定案）。
    enum WaitOutcome {
        Ready,
        Unavailable(InstallInfo, u32),
        /// 桥层失败（原文已在 wait_ready 内记 Diag 行）。
        Failed,
        /// 占用等待中用户点「只读打开」（B-5 续项）：暂
        /// 离等待向持有标签请求 SQLite 真值快照进入只读
        /// 姿态（落点 readonly_open_state；无应答回等待）。
        ReadonlyOpen,
    }

    /// 就绪等待：分类在每次 init 尝试都重新评估。
    /// 入口先经 tab_lock claim 持有者仲裁（Web Locks）：
    /// 持有者关页/崩溃时浏览器自动释放锁，排队者 grant
    /// 即事件唤醒——释放解除不再靠轮询探测（旧 tick 串
    /// 行睡眠在后台节流下把探测推迟到分钟级、催促点击
    /// 同样卡在 tick 之后，见 tab_lock 模块注）。
    /// Occupied（handle 步真锁冲突）置 OCCUPIED 呈现并等
    /// 待接管：每轮先重建 Worker 再试——同 Worker 实例反
    /// 复 install 在 WebKit 拿不到已释放句柄（2026-11-25
    /// 真机实证：等十几秒不接管、刷新换新 Worker 立即
    /// 成功）；等待为单次兜底睡眠（前 8 轮 2s、其后 5s
    /// 退避）与唤醒通道竞速——lock grant / 释放广播 /
    /// 立即重试 / 只读打开 / 页面可见任一到达即刻重试，
    /// 唤醒原因逐轮记 Diag。接管成功记结果行后返回，
    /// 并装持有者释放广播（混版/无锁引擎的第二事件面）。
    /// Unavailable / Failed 的定案须过有界重探（见文件
    /// 头定案证据口径）：等待中签名变 Unavailable 不再
    /// 立即转轨——先按再探决策重探，重探中转 Occupied
    /// 即并入接管等待、转 Ready 即正常继续，连续失败达
    /// 上限才退出分流；退出且不成为持有者时撤队/放锁，
    /// 不挡后续标签的事件唤醒。
    async fn wait_ready() -> WaitOutcome {
        // 陈旧只读打开请求与唤醒闩锁先清：请求只在占用
        // 呈现期可发（钮在占用页上），进入本次等待前的
        // 滞留值无消费语义，清后本轮从零起算。
        READONLY_OPEN_REQ.store(false, Ordering::Relaxed);
        crate::tab_lock::clear_latch();
        let pool = resolve_pool_id().await;
        let claim = crate::tab_lock::claim(&pool).await;
        let mut announced = false;
        let mut retries = 0u32;
        // 回退定案的连续失败计数（分类变化即清零）：旧
        // 形态首次失败一票定案是正常模式误降级的假阳源
        // （见文件头），故 Unavailable（非隐私签名）与桥
        // 层 Failed 在定案前先以全新 Worker 重探——同实
        // 例重试在 WebKit 拿不到已释放状态，重建口径与
        // 接管路径一致（reset_bridge）。
        let mut contradiction_probed = false;
        let mut unavail_strikes = 0u32;
        let mut failed_strikes = 0u32;
        loop {
            match bridge_init().await {
                InitOutcome::Ready => {
                    if announced {
                        crate::diag::log(
                            "SQLITE",
                            &format!("takeover ok after {retries} retries"),
                        );
                    }
                    if unavail_strikes > 0 || failed_strikes > 0 {
                        crate::diag::log(
                            "SQLITE",
                            &format!(
                                "sqlite init recovered after re-probes (unavailable={unavail_strikes} failed={failed_strikes}) src=persist"
                            ),
                        );
                    }
                    // 本标签已实持 SAH：装 pagehide 释放广
                    // 播；Web Lock 未在手（排队中抢先接管/
                    // 混版 split）时记行明示，占用方靠广
                    // 播+轮询兜底、grant 到达后自愈持有。
                    crate::tab_lock::announce_release_on_pagehide(&pool);
                    start_holder_heartbeat(&pool);
                    if !crate::tab_lock::is_held() {
                        crate::diag::log(
                            "SQLITE",
                            &format!(
                                "tab lock not held at ready claim={claim:?} (broadcast+poll fallback for waiters) src=persist"
                            ),
                        );
                    }
                    crate::tab_lock::clear_latch();
                    set_occupied(false);
                    return WaitOutcome::Ready;
                }
                InitOutcome::Occupied(info) => {
                    unavail_strikes = 0;
                    failed_strikes = 0;
                    if !announced {
                        announced = true;
                        set_occupied(true);
                        // 占用行带结构化分类（步位/错误名/
                        // 原文摘要）：「占用」是实证不是猜测。
                        let hb = read_holder_heartbeat(&pool);
                        let hb_stale = holder_heartbeat_stale(
                            hb,
                            js_sys::Date::now() as i64,
                        );
                        crate::diag::log_warn(
                            "SQLITE",
                            &format!(
                                "storage occupied by another tab; waiting for takeover; claim={claim:?} holder_hb={} hb_stale={} install {} src=persist",
                                hb.map(|v| v.to_string())
                                    .unwrap_or_else(|| "none".to_string()),
                                hb_stale as u8,
                                info.diag_tail()
                            ),
                        );
                    }
                    // 终止旧 Worker，下一轮在全新实例里
                    // 重试（在途不变量由 reset_bridge 的机
                    // 制守恒，见其注）。
                    reset_bridge();
                    // 心跳每轮复读：等待中跨过 120s 过期阈
                    // 即触发存量残留探活（首轮 announced 时
                    // 的一次性读数不作全程判据）。
                    let hb_now = read_holder_heartbeat(&pool);
                    let hb_stale_now = holder_heartbeat_stale(
                        hb_now,
                        js_sys::Date::now() as i64,
                    );
                    if occupied_contradiction_probe(
                        claim == crate::tab_lock::Claim::Held,
                        retries,
                        contradiction_probed,
                    ) || holder_stale_probe(hb_stale_now, contradiction_probed)
                    {
                        contradiction_probed = true;
                        crate::diag::log_warn(
                            "SQLITE",
                            &format!(
                                "occupied but web lock held (no current holder); occupied probe: claim={claim:?} holder_hb={} hb_stale={} probing holder snapshot src=persist",
                                hb_now.map(|v| v.to_string())
                                    .unwrap_or_else(|| "none".to_string()),
                                hb_stale_now as u8
                            ),
                        );
                        let snap = crate::occupied_snapshot::request_with_timeout(
                            &pool, 3_000,
                        )
                        .await;
                        if snap.is_some() {
                            crate::diag::log(
                                "SQLITE",
                                "contradiction probe: legacy holder alive, entering readonly src=persist",
                            );
                            return WaitOutcome::ReadonlyOpen;
                        }
                        if hb_stale_now {
                            // 过期心跳键清掉：残留标记不跨
                            // 会话误导后续判读；接管重试以
                            // 全新 Worker 继续，句柄释放即
                            // 自愈进可编辑。
                            if let Some(ls) = web_sys::window()
                                .and_then(|w| w.local_storage().ok().flatten())
                            {
                                let _ = ls.remove_item(&holder_hb_key(&pool));
                            }
                        }
                        crate::diag::log_warn(
                            "SQLITE",
                            "contradiction probe: no holder response, false-occupied suspected (stale handle or engine refusal); exits shown immediately; stale heartbeat cleared, takeover retry continues src=persist",
                        );
                    }
                    // 只读打开请求可能在尝试在途时到达：
                    // 先消费再等待，不让请求等满兜底节拍。
                    if READONLY_OPEN_REQ.swap(false, Ordering::Relaxed) {
                        crate::tab_lock::release_queue();
                        return WaitOutcome::ReadonlyOpen;
                    }
                    // 事件等待：单次兜底睡眠与唤醒通道竞
                    // 速（grant/广播/催促/只读打开/可见），
                    // 唤醒原因逐轮记行——释放解除与重试落
                    // 地都可判读，不再静默轮询。
                    let reason = crate::tab_lock::wait_wake(
                        crate::tab_lock::poll_interval_ms(retries),
                    )
                    .await;
                    crate::diag::log(
                        "SQLITE",
                        &format!(
                            "occupied wait wake reason={reason} retries={retries} src=persist"
                        ),
                    );
                    if READONLY_OPEN_REQ.swap(false, Ordering::Relaxed) {
                        crate::tab_lock::release_queue();
                        return WaitOutcome::ReadonlyOpen;
                    }
                    retries += 1;
                }
                InitOutcome::Unavailable(info) => {
                    failed_strikes = 0;
                    unavail_strikes += 1;
                    if unavailable_should_reprobe(
                        info.is_ephemeral_signature(),
                        unavail_strikes,
                    ) {
                        crate::diag::log(
                            "SQLITE",
                            &format!(
                                "sqlite unavailable strike {unavail_strikes}/{UNAVAILABLE_REPROBES}, re-probing with fresh worker; install {} src=persist",
                                info.diag_tail()
                            ),
                        );
                        // 本轮尝试已回、无 RPC 在飞：终止
                        // 旧 Worker，全新实例再探（同接管
                        // 路径的重建口径）。
                        reset_bridge();
                        sleep_ms(400).await;
                        continue;
                    }
                    // 会话降级不成为持有者：撤队/放锁，
                    // 不挡后续标签的事件唤醒。
                    crate::tab_lock::release_all();
                    set_occupied(false);
                    return WaitOutcome::Unavailable(info, unavail_strikes);
                }
                InitOutcome::Failed(e) => {
                    unavail_strikes = 0;
                    failed_strikes += 1;
                    if init_failed_should_reprobe(failed_strikes) {
                        crate::diag::log(
                            "SQLITE",
                            &format!(
                                "worker init failed, re-probing with fresh worker: {e} src=persist"
                            ),
                        );
                        reset_bridge();
                        sleep_ms(400).await;
                        continue;
                    }
                    crate::diag::log("SQLITE", &format!("worker init failed: {e} src=persist"));
                    crate::tab_lock::release_all();
                    set_occupied(false);
                    return WaitOutcome::Failed;
                }
            }
        }
    }

    /// Unavailable 分流（install 非 handle 步失败、本上
    /// 下文存储不可用）：Dual/Sqlite 均会话 IDB 降级——
    /// 置会话标记（门面全量改走 IDB 臂读写）、出常驻横
    /// 幅（支别由失败签名定）、IDB kv 落降级时刻标记
    /// （供 SQLite 恢复后的冷启再迁移判读）；数据面 =
    /// IDB 组装读。纯 SQLite 默认下此即无痕/OPFS 不可用
    /// 的唯一降级面（用户 2026-12-08 裁定 IDB 只留此面
    /// 与 ?backend=idb 救援）。attempts = 本启 init 尝试
    /// 总次数（经有界重探定案时 >1、隐私签名一次定案时
    /// =1），随定案行入 Diag 供审计。政策判据单点 =
    /// session_fallback_on_unavailable（纯函数单测守）。
    async fn unavailable_state(
        info: &InstallInfo,
        attempts: u32,
    ) -> Option<(String, String)> {
        debug_assert!(session_fallback_on_unavailable(backend()));
        set_session_fallback(info.is_ephemeral_signature());
        crate::diag::log_warn(
            "SQLITE",
            &format!(
                "session idb fallback: sqlite unavailable {} attempts={attempts} src=persist",
                info.diag_tail()
            ),
        );
        let ts = js_sys::Date::now() as i64;
        if let Err(e) = crate::idb::save_fallback_marker(ts).await {
            crate::diag::log_warn(
                "SQLITE",
                &format!("session fallback marker save failed: {e:?} src=persist"),
            );
        }
        crate::idb::load_state().await
    }

    /// 硬失败落点：Dual/Sqlite 均会话 IDB 降级可写（与
    /// Unavailable 同口径；桥层 Failed 含 WebKit 无 OPFS
    /// getDirectory 时旧只读路径会挡加载期 pin/guide 写
    /// 回，内存已换盘上未换——probe_pin_guide B）。返回
    /// IDB 组装读结果作呈现数据。
    async fn hard_failure_state() -> Option<(String, String)> {
        debug_assert!(session_fallback_on_unavailable(backend()));
        set_session_fallback(false);
        crate::diag::log_warn(
            "SQLITE",
            "session idb fallback: sqlite hard-failure src=persist",
        );
        let ts = js_sys::Date::now() as i64;
        if let Err(e) = crate::idb::save_fallback_marker(ts).await {
            crate::diag::log_warn(
                "SQLITE",
                &format!("session fallback marker save failed: {e:?} src=persist"),
            );
        }
        crate::idb::load_state().await
    }

    /// 占用快照供数安装（持有者侧，用户 2026-12-09
    /// 裁定占用改读 SQLite）：回调三态——非持有者/异池
    /// 不应答（None）、持有者真值不可达应答拒绝
    /// （Some(None)）、真值在手应答快照（Some(Some)）。
    /// 供数面 = truth_snapshot（Worker load_all 直读，
    /// 无迁移/对账副作用）；决策行记 memos/fnv 供与请
    /// 求侧 enter_readonly 行对账。
    pub fn install_snapshot_server() {
        crate::occupied_snapshot::install_server(|pool: String| async move {
            if !HOLDER_READY.load(Ordering::Relaxed)
                || session_idb_only()
                || is_readonly()
            {
                return None;
            }
            let mine = resolve_pool_id().await;
            if pool != mine {
                crate::diag::trace(
                    "SQLITE",
                    "snapshot request declined: alien pool",
                );
                return None;
            }
            let snapshot = truth_snapshot().await;
            match &snapshot {
                Some((memos_json, _)) => {
                    let n = memo_count_of(memos_json);
                    let fnv = moment_core::fnv1a_64(memos_json.as_bytes());
                    crate::diag::log(
                        "SQLITE",
                        &format!("snapshot served memos={n} fnv={fnv:016x} src=persist"),
                    );
                }
                None => {
                    crate::diag::log_warn(
                        "SQLITE",
                        "snapshot refused: holder truth unavailable src=persist",
                    );
                }
            }
            Some(snapshot)
        });
    }

    /// memos_json 篇数（Diag 记账口径，解析失败记 0）。
    fn memo_count_of(memos_json: &str) -> usize {
        serde_json::from_str::<serde_json::Value>(memos_json)
            .ok()
            .and_then(|v| {
                v.get("memos")
                    .and_then(|m| m.as_array())
                    .map(|a| a.len())
            })
            .unwrap_or(0)
    }

    /// 向持有标签请求真值快照（占用侧）：池 id 与持有
    /// 者同值才应答；超时/拒绝回 None 并记决策行，调用
    /// 方回落（等待/导出失败），不读旧镜像。
    pub async fn request_holder_snapshot() -> Option<(String, String)> {
        let pool = resolve_pool_id().await;
        crate::diag::log(
            "SQLITE",
            "snapshot requested from holder (sqlite truth) src=persist",
        );
        let snapshot = crate::occupied_snapshot::request(&pool).await;
        if snapshot.is_none() {
            crate::diag::log_warn(
                "SQLITE",
                "snapshot unavailable: holder did not respond src=persist",
            );
        }
        snapshot
    }

    /// 只读打开落点（B-5 续项，用户 2026-12-03 裁定接
    /// 线、2026-12-09 裁定数据面改读 SQLite 真值）：占
    /// 用等待中用户选择只读打开——先向持有标签请求真值
    /// 快照（占用层在请求期保持呈现、钮呈忙碌态），得
    /// 快照才置只读姿态（来源标记先行、使同拍 notify
    /// 携带 occupied 支别）、清占用呈现、起接管看守；
    /// 无应答/被拒递增失败序号（呈现复位忙碌 + 失败文
    /// 案）并回 None，调用方回占用等待——绝不以旧 IDB
    /// 镜像或空库冒充真值。所有权语义不变：持有标签仍
    /// 是唯一写者，本标签全部写路径经门面单点写门拒绝
    /// （writes_blocked）；快照只在内存呈现、零落盘。
    async fn readonly_open_state() -> Option<(String, String)> {
        let Some((memos_json, manifest_raw)) = request_holder_snapshot().await
        else {
            READONLY_OPEN_FAIL_SEQ.fetch_add(1, Ordering::Relaxed);
            notify_state();
            crate::diag::log_warn(
                "SQLITE",
                "readonly_open aborted: no holder snapshot, staying occupied src=persist",
            );
            return None;
        };
        READONLY_OPEN.store(true, Ordering::Relaxed);
        set_readonly(true);
        set_occupied(false);
        spawn_takeover_watcher();
        let n = memo_count_of(&memos_json);
        let fnv = moment_core::fnv1a_64(memos_json.as_bytes());
        crate::diag::log(
            "SQLITE",
            &format!(
                "enter_readonly source=occupied memos={n} fnv={fnv:016x} via=holder-sqlite src=persist"
            ),
        );
        Some((memos_json, manifest_raw))
    }

    /// 接管看守（只读打开会话）：先 claim 持有者仲裁排
    /// 队，持有标签释放时 grant/广播事件即刻唤醒探
    /// init，5s 单次睡眠只作混版/无锁兜底节拍——探针
    /// init 成功即本标签已实得 SAH 锁：记行 + 置接管可
    /// 用标记（呈现横幅出重开钮，整页重载走正常可写加
    /// 载）。占用未解（Occupied）与瞬时失败
    /// （Unavailable/Failed）都继续看守（持有方状态未
    /// 定、判读只认 Ready 一义）。探针口径与 wait_ready
    /// 的重建重试同源（reset_bridge + bridge_init），只
    /// 读会话内桥无其他消费方（写面已被门面挡、读面为
    /// 入场快照），看守独占桥不与业务 RPC 相争。会话退
    /// 出（页卸载）随 JS 上下文消亡，Web Lock 由浏览器
    /// 自动释放，无需显式停表。
    fn spawn_takeover_watcher() {
        wasm_bindgen_futures::spawn_local(async move {
            let pool = resolve_pool_id().await;
            let _ = crate::tab_lock::claim(&pool).await;
            loop {
                let reason = crate::tab_lock::wait_wake(5000).await;
                if !READONLY_OPEN.load(Ordering::Relaxed) {
                    return;
                }
                crate::diag::log(
                    "SQLITE",
                    &format!("takeover watcher wake reason={reason} src=persist"),
                );
                reset_bridge();
                if let InitOutcome::Ready = bridge_init().await {
                    crate::diag::log(
                        "SQLITE",
                        "readonly takeover available: holder released, probe init ready src=persist",
                    );
                    set_takeover_ready(true);
                    return;
                }
            }
        });
    }

    /// 存量归一（迁移入参通道，设计稿 §5.2）：与主加载
    /// 路径 run_stock_migration 同算法——克隆上逐篇归一
    /// + 隔离，候选可严格解析才采用；失败返回 None（调
    /// 用方放弃迁移、原文回退 IDB 加载，归一与隔离由主
    /// 加载路径照旧处理）。
    fn normalize_stock(
        memos_json: &str,
    ) -> Option<(
        String,
        moment_core::migrate::MigrationStats,
        Vec<serde_json::Value>,
        usize,
    )> {
        let raw: serde_json::Value = serde_json::from_str(memos_json).ok()?;
        let before_memos = raw
            .get("memos")
            .and_then(|m| m.as_array())
            .map(|a| a.len())
            .unwrap_or(0);
        let mut candidate = raw;
        let outcome = moment_core::migrate::normalize_stock_value(&mut candidate);
        let kept = candidate
            .get("memos")
            .and_then(|m| m.as_array())
            .map(|a| a.len())
            .unwrap_or(0);
        let valid = serde_json::from_value::<moment_core::BackupFile>(candidate.clone())
            .map(|b| b.memos.len() == kept)
            .unwrap_or(false);
        if !valid {
            return None;
        }
        let json = serde_json::to_string(&candidate).ok()?;
        Some((json, outcome.stats, outcome.quarantined, before_memos))
    }

    /// 迁移执行结果（load_state 迁移段收口，常规迁移与
    /// 降级恢复的强制再迁移共用同一实现）。
    enum MigrateFlow {
        /// 迁移完成（migrated=实际执行了迁移）或 IDB 无
        /// 存量、无事可迁。
        Done { migrated: bool },
        /// 校验不过/落盘失败放弃迁移：调用方回退 IDB 直
        /// 读（存量原样，下轮冷启重试）。
        FallbackIdb,
    }

    /// IDB 存量 → SQLite 迁移本体：入参先过存量归一（坏
    /// 篇走隔离通道、不整库失败；隔离原文先落盘成功才
    /// 迁，顺序红线），Worker replace 式换库 + 回读对账。
    async fn run_migration(idb_state: &Option<(String, String)>) -> MigrateFlow {
        let Some((memos_json, manifest_raw)) = idb_state else {
            return MigrateFlow::Done { migrated: false };
        };
        // 迁移入参先过存量归一（坏篇走隔离通道，不整库
        // 失败）；归一校验不过 → 放弃迁移、原文回退（主
        // 加载路径照旧归一/隔离）。
        let Some((clean_json, stats, quarantined, before_memos)) =
            normalize_stock(memos_json)
        else {
            crate::diag::log(
                "SQLITE",
                "migrate skipped: stock normalization validation failed, idb load src=persist",
            );
            return MigrateFlow::FallbackIdb;
        };
        // 隔离原文先落盘（顺序红线）：失败则本轮不迁移，
        // 盘上存量原样、下轮重试。
        if !quarantined.is_empty() {
            let existing = crate::idb::load_quarantine().await;
            let (doc, total) =
                moment_core::migrate::merge_quarantine(existing.as_deref(), &quarantined);
            match crate::idb::save_quarantine(&doc).await {
                Ok(()) => {
                    crate::diag::log(
                        "APP",
                        &format!(
                            "QUARANTINE isolated={} of {before_memos} -> idb kv {} (originals preserved)",
                            quarantined.len(),
                            crate::idb::QUARANTINE_KEY
                        ),
                    );
                    crate::diag::log(
                        "APP",
                        &format!(
                            "QUARANTINE stored total={total} key={}",
                            crate::idb::QUARANTINE_KEY
                        ),
                    );
                }
                Err(_) => {
                    crate::diag::log(
                        "SQLITE",
                        "migrate skipped: quarantine store failed, idb load src=persist",
                    );
                    return MigrateFlow::FallbackIdb;
                }
            }
        }
        if stats.total_changes() > 0 {
            crate::diag::log("APP", &format!("MIGRATE d3 {}", stats.summary()));
            crate::diag::trace("APP", &format!("MIGRATE census {}", stats.census_summary()));
        }
        let payload = obj_payload(&[
            ("memos_json", JsValue::from_str(&clean_json)),
            ("manifest_raw", JsValue::from_str(manifest_raw)),
        ]);
        match rpc("migrate", payload).await {
            Ok(rep) => {
                SESSION_ALIGNED.store(true, Ordering::Relaxed);
                let atts_idb = crate::idb::attachment_ids().await.len();
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "migrate ok memos={} hash={} atts_idb={} {:.0}ms",
                        rep.get("memos").and_then(|v| v.as_u64()).unwrap_or(0),
                        rep.get("hash").and_then(|v| v.as_str()).unwrap_or("?"),
                        atts_idb,
                        rep.get("ms").and_then(|v| v.as_f64()).unwrap_or(0.0),
                    ),
                );
                MigrateFlow::Done { migrated: true }
            }
            Err(e) => {
                crate::diag::log("SQLITE", &format!("migrate failed: {e} src=persist"));
                MigrateFlow::FallbackIdb
            }
        }
    }

    pub async fn load_state() -> Option<(String, String)> {
        // 开屏分段计时（fix_web_boot_perf）：init（Worker
        // spawn/预热接管 + SAHPool install）/ status+marker
        // / idb 全读（稳态跳过记 skip）/ load_all 四段入
        // Diag Info 行，真机开屏慢可直接读段定因（trace
        // 默认关、SPLASH pace 行常态不可见）。
        let t_boot = js_sys::Date::now();
        // 降级标记读与 Worker init 并行（fix_web_boot_
        // slow_hang）：标记读只依赖 IDB、与桥无关，此前
        // 串行排在 init+status 之后，IDB 慢/挂整段叠加
        // 在开屏门前。现入口即起、消费点有界等（标记读
        // 本身经 idb open 4s 超时封顶）。
        let marker_cell: std::rc::Rc<std::cell::RefCell<Option<Option<i64>>>> =
            std::rc::Rc::new(std::cell::RefCell::new(None));
        {
            let cell = marker_cell.clone();
            wasm_bindgen_futures::spawn_local(async move {
                let v = crate::idb::load_fallback_marker().await;
                *cell.borrow_mut() = Some(v);
            });
        }
        // OPFS directory 预探：易失上下文不 spawn 存储
        // Worker 直进会话降级（见 opfs_directory_probe）。
        if let Some(info) = opfs_directory_probe().await {
            crate::tab_lock::release_all();
            set_occupied(false);
            let state = unavailable_state(&info, 1).await;
            crate::diag::log(
                "SQLITE",
                &format!(
                    "boot load segments branch=fallback-opfs-probe total_ms={:.0} src=persist",
                    js_sys::Date::now() - t_boot
                ),
            );
            return state;
        }
        loop {
            match wait_ready().await {
                WaitOutcome::Ready => break,
                WaitOutcome::Unavailable(info, attempts) => {
                    let state = unavailable_state(&info, attempts).await;
                    crate::diag::log(
                        "SQLITE",
                        &format!(
                            "boot load segments branch=fallback-unavailable total_ms={:.0} src=persist",
                            js_sys::Date::now() - t_boot
                        ),
                    );
                    return state;
                }
                WaitOutcome::Failed => {
                    let state = hard_failure_state().await;
                    crate::diag::log(
                        "SQLITE",
                        &format!(
                            "boot load segments branch=fallback-hard-failure total_ms={:.0} src=persist",
                            js_sys::Date::now() - t_boot
                        ),
                    );
                    return state;
                }
                // 只读打开无快照（持有者无应答）：回占用
                // 等待——接管与再次只读打开两出口都保留，
                // 不以旧镜像/空库冒充真值呈现。
                WaitOutcome::ReadonlyOpen => {
                    if let Some(state) = readonly_open_state().await {
                        return Some(state);
                    }
                }
            }
        }
        let t_init = js_sys::Date::now();
        let status = match rpc("migration_status", JsValue::UNDEFINED).await {
            Ok(v) => v,
            Err(e) => {
                // RPC 失败记行（feat_web_diag_decision_coverage）：
                // 此前失败被 Null 吞、以 migrated=false 触发迁移，
                // Diag 分不出「未迁移」与「状态不可达」。
                crate::diag::log_warn(
                    "SQLITE",
                    &format!("migration_status rpc failed: {e}, treating as not migrated src=persist"),
                );
                serde_json::Value::Null
            }
        };
        let migrated = status.get("done").and_then(|v| v.as_bool()).unwrap_or(false);
        let epoch_stale = status
            .get("epoch_stale")
            .and_then(|v| v.as_bool())
            .unwrap_or(false);
        // 会话降级恢复判读：IDB kv 有降级标记且标记新于
        // SQLite 迁移戳 → 降级期写入只在 IDB，必须先
        // replace 式再迁移回 SQLite 再直读（否则那些写
        // 入被孤儿）；标记不新于库戳 = 已被更新的库覆
        // 盖，过期即清。
        let marker = {
            // 有界等并行标记读（open 超时 4s 封顶，此处
            // 5s 兜底防 spawn 异常永挂；超时按无标记判读
            // 并记行——标记真在而读不到时下启 IDB 恢复后
            // 仍可再迁移，不在本启冒充已判读）。
            let t_wait = js_sys::Date::now();
            loop {
                if let Some(v) = *marker_cell.borrow() {
                    break v;
                }
                if js_sys::Date::now() - t_wait > 5000.0 {
                    crate::diag::log_warn(
                        "SQLITE",
                        "fallback marker read timeout, treating as none this boot src=persist",
                    );
                    break None;
                }
                sleep_ms(10).await;
            }
        };
        let mut force_migrate = false;
        let mut marker_forced = false;
        if let Some(marker_ts) = marker {
            let stamp_at = status
                .get("stamp")
                .and_then(|s| s.as_str())
                .and_then(|raw| serde_json::from_str::<serde_json::Value>(raw).ok())
                .and_then(|j| j.get("at").and_then(|a| a.as_i64()))
                .unwrap_or(0);
            if marker_ts > stamp_at {
                force_migrate = true;
                marker_forced = true;
            } else {
                let _ = crate::idb::clear_fallback_marker().await;
                crate::diag::log("SQLITE", "session fallback marker stale, cleared src=persist");
            }
        }
        // IDB 全量组装读按需（fix_web_boot_perf）：稳态
        // （已迁移、无降级标记强制、无纪元判旧）SQLite 即
        // 真源，IDB 镜像全读对呈现零贡献却串行挡在开屏
        // 门前（300 篇实测整段含组装+解析）——只在迁移/
        // 再迁移/纪元门真需要源数据时才全读；空库判定在
        // load_all 后按需补读（见下），语义与全读版逐项
        // 等价。marker 小键读保留（判读必需）。
        let need_idb = !migrated || marker_forced || epoch_stale;
        let t_status = js_sys::Date::now();
        let mut idb_loaded = false;
        let mut idb_state: Option<(String, String)> = None;
        if need_idb {
            idb_state = crate::idb::load_state().await;
            idb_loaded = true;
        }
        let t_idb = js_sys::Date::now();
        // 口径恢复门（2026-11-28 定案，见
        // docs/reports/fix_sqlite_caliber_restore.md）：
        // 库已建立而纪元非现行 = 恢复带旗标前的旧库
        // （2026-11-25~28 窗口期落盘、内容冻结，其后
        // 生产默认构建纯 IDB 单写、IDB 续写至今）——
        // 与降级标记同落点：强制以 IDB 为源重迁，绝不
        // 凭旧戳直读（直读后冷启对账以 SQLite 为准，
        // 会把 IDB 向下收敛到旧库 = 静默回滚窗口后全
        // 部编辑）。IDB 无存量时无源可迁，保留旧库直
        // 读并留痕（站点数据同清口径下此态不可达，仅
        // 防御）。
        let mut epoch_forced = false;
        if epoch_stale {
            if idb_state.is_some() {
                epoch_forced = true;
                force_migrate = true;
                crate::diag::log_warn(
                    "SQLITE",
                    "caliber gate: pre-restore library epoch stale, force re-migrate from idb src=persist",
                );
            } else {
                crate::diag::log_warn(
                    "SQLITE",
                    "caliber gate: library epoch stale but idb empty, keeping sqlite library src=persist",
                );
            }
        }
        let mut migrated_now = false;
        if !migrated || force_migrate {
            match run_migration(&idb_state).await {
                MigrateFlow::Done { migrated: did } => {
                    migrated_now = did;
                    if did && marker_forced {
                        let _ = crate::idb::clear_fallback_marker().await;
                        crate::diag::log(
                            "SQLITE",
                            "session fallback recovered: idb re-migrated to sqlite src=persist",
                        );
                    }
                    if !did && marker_forced {
                        // 标记在位而 IDB 无存量（run_migration
                        // 仅在此形态回 Done{false}）：降级期
                        // 无写入可恢复，标记使命已尽——清除
                        // 并记行，免其后每冷启重复强制判读
                        // 空转、标记永久滞留无账。
                        let _ = crate::idb::clear_fallback_marker().await;
                        crate::diag::log(
                            "SQLITE",
                            "session fallback marker cleared: no idb state to recover src=persist",
                        );
                    }
                    if did && epoch_forced {
                        crate::diag::log(
                            "SQLITE",
                            "caliber gate recovered: idb re-migrated to sqlite src=persist",
                        );
                    }
                }
                MigrateFlow::FallbackIdb => {
                    if marker_forced {
                        // 恢复再迁移本轮未成（校验不过/落
                        // 盘失败，原因行已在 run_migration
                        // 内记）：标记保留待下启重试，此处
                        // 补恢复延期结果行，免审计面只见失
                        // 败不见处置。
                        crate::diag::log_warn(
                            "SQLITE",
                            "session fallback recovery deferred: migration fell back to idb load, marker kept src=persist",
                        );
                    }
                    return idb_state;
                }
            }
        }
        let t_pre_loadall = js_sys::Date::now();
        match rpc("load_all", JsValue::UNDEFINED).await {
            Ok(v) => {
                let memos_json = v
                    .get("memos_json")
                    .and_then(|s| s.as_str())
                    .unwrap_or_default()
                    .to_string();
                let manifest_raw = v
                    .get("manifest_raw")
                    .and_then(|s| s.as_str())
                    .unwrap_or_default()
                    .to_string();
                let has_library =
                    v.get("has_library").and_then(|b| b.as_bool()).unwrap_or(false);
                let n = v.get("memos").and_then(|x| x.as_u64()).unwrap_or(0);
                if !has_library && n == 0 && !idb_loaded {
                    // 空库判定补读：稳态跳读后此处才需要
                    // 知道 IDB 是否有存量（有则不走种子路，
                    // 与全读版同判据）。
                    idb_state = crate::idb::load_state().await;
                    idb_loaded = true;
                }
                if !has_library && n == 0 && idb_state.is_none() {
                    // 两后端皆空：与 IDB 形态同口径返回
                    // None，应用走种子样本。决策记行
                    // （feat_web_diag_decision_coverage）。
                    crate::diag::log(
                        "SQLITE",
                        "load decision: both backends empty, no persisted state (seed path) src=persist",
                    );
                    // 双空亦为真值收口：持有者供空快照诚
                    // 实（种子由持有者播种落盘后快照自含）。
                    HOLDER_READY.store(true, Ordering::Relaxed);
                    return None;
                }
                if migrated_now && backend() == Backend::Dual {
                    // 迁移后收敛镜像（设计稿 §5.4，仅 dual
                    // 显式形态；纯 SQLite 默认停镜像写）：归一
                    // 后形态走 IDB 分条全量写回，IDB 副本
                    // 保持为有效镜像；quarantine_json 键不
                    // 在写回面内、不受触碰。失败只记行——
                    // 主库已在 SQLite，镜像由对账兜底。
                    match serde_json::from_str::<moment_core::BackupFile>(&memos_json) {
                        Ok(parsed) => match crate::idb::save_backup_full(&parsed).await {
                            Ok(_) => crate::diag::log(
                                "SQLITE",
                                "idb mirror converged after migrate",
                            ),
                            Err(e) => crate::diag::log_warn(
                                "SQLITE",
                                &format!("idb mirror converge failed after migrate: {e:?} src=persist"),
                            ),
                        },
                        Err(e) => crate::diag::log_warn(
                            "SQLITE",
                            &format!("idb mirror converge parse failed: {e} src=persist"),
                        ),
                    }
                }
                // 隔离计数随行（audit_full_20261129
                // E-3）：load_all 已改逐篇容错，坏行
                // 数在此入 Diag、不再整批失败。
                let quarantined =
                    v.get("quarantined").and_then(|x| x.as_u64()).unwrap_or(0);
                if quarantined > 0 {
                    crate::diag::log_warn(
                        "SQLITE",
                        &format!("load_all quarantined={quarantined}"),
                    );
                }
                crate::diag::log("SQLITE", &format!("load source=sqlite memos={n}"));
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "boot load segments init_ms={:.0} status_ms={:.0} idb_ms={} migrate_ms={:.0} load_all_ms={:.0} total_ms={:.0}",
                        t_init - t_boot,
                        t_status - t_init,
                        if idb_loaded {
                            format!("{:.0}", t_idb - t_status)
                        } else {
                            "skip".to_string()
                        },
                        t_pre_loadall - t_idb,
                        js_sys::Date::now() - t_pre_loadall,
                        js_sys::Date::now() - t_boot
                    ),
                );
                // 加载收口置持有者标记：自此向占用标签
                // 供 SQLite 真值（迁移回退 IDB/降级/只读
                // 落点均不置——其数据面非 SQLite 真值）。
                HOLDER_READY.store(true, Ordering::Relaxed);
                Some((memos_json, manifest_raw))
            }
            Err(e) => {
                crate::diag::log("SQLITE", &format!("load_all failed: {e} src=persist"));
                hard_failure_state().await
            }
        }
    }

    /// 只读真值快照：直走 load_all RPC，不经迁移编排
    /// （truth_snapshot 门面消费，探针读通道）。
    pub async fn truth_snapshot() -> Option<(String, String)> {
        let v = rpc("load_all", JsValue::UNDEFINED).await.ok()?;
        Some((
            v.get("memos_json")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string(),
            v.get("manifest_raw")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string(),
        ))
    }

    async fn save_sync_rpc(memos_json: &str) -> Result<serde_json::Value, String> {
        let payload = obj_payload(&[("memos_json", JsValue::from_str(memos_json))]);
        rpc("save_sync", payload).await
    }

    fn sync_counts(rep: &serde_json::Value) -> (u64, u64, u64, f64) {
        (
            rep.get("upserted").and_then(|v| v.as_u64()).unwrap_or(0),
            rep.get("deleted").and_then(|v| v.as_u64()).unwrap_or(0),
            rep.get("unchanged").and_then(|v| v.as_u64()).unwrap_or(0),
            rep.get("ms").and_then(|v| v.as_f64()).unwrap_or(0.0),
        )
    }

    /// 全量写回的主写 + 镜像落点：SQLite save_sync 成功
    /// 后，dual 再落 IDB 全量镜像，结果段拼进同一条
    /// SQLITE save_sync 行（设计稿 §1.1）；镜像失败不报
    /// 错、置 MIRROR_DIRTY 待对账。save_sync 是全量收敛
    /// 专用面（加载期归一收敛），其差集删除带 storage
    /// 层收缩安全闸；单篇保存走 save_memo_delta，不经
    /// 本函数。
    async fn save_with_mirror(backup: &moment_core::BackupFile) -> Result<(), JsValue> {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
        let json = serde_json::to_string(backup).map_err(|e| {
            // 主写失败记行（feat_web_diag_decision_coverage）：
            // 此前主写失败只有 Err 上抛、与镜像失败记行不对称。
            crate::diag::log_warn("SQLITE", &format!("save_sync serialize failed: {e} src=persist"));
            JsValue::from_str(&format!("save serialize: {e}"))
        })?;
        let rep = save_sync_rpc(&json).await.map_err(|e| {
            crate::diag::log_warn("SQLITE", &format!("save_sync failed: {e} src=persist"));
            JsValue::from_str(&e)
        })?;
        let (up, del, un, ms) = sync_counts(&rep);
        let base = format!("save_sync upserted={up} deleted={del} unchanged={un} {ms:.0}ms");
        match backend() {
            Backend::Dual => {
                match crate::idb::save_backup_full(backup)
                    .await
                    .map(|s| (s.upserts, s.deletes))
                {
                    Ok((mu, md)) => {
                        crate::diag::log(
                            "SQLITE",
                            &format!("{base} mirror=ok up={mu} del={md}"),
                        );
                    }
                    Err(e) => {
                        MIRROR_DIRTY.store(true, Ordering::Relaxed);
                        crate::diag::log_warn(
                            "SQLITE",
                            &format!("{base} mirror=fail {e:?}"),
                        );
                    }
                }
            }
            _ => {
                crate::diag::log("SQLITE", &base);
            }
        }
        Ok(())
    }

    pub async fn save_full(backup: &moment_core::BackupFile) -> Result<(), JsValue> {
        save_with_mirror(backup).await
    }

    /// 单篇差量主写 + 镜像：Worker save_memo 成功后，
    /// dual 再落 IDB 分条单篇镜像（与 save_with_mirror
    /// 同政策：镜像失败不报错、置 MIRROR_DIRTY 待对账；
    /// 主写失败整体失败）。
    pub async fn save_memo_delta(delta: &MemoDelta) -> Result<(), JsValue> {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
        let memo_json = match &delta.upsert {
            Some(m) => Some(
                serde_json::to_string(m)
                    .map_err(|e| JsValue::from_str(&format!("save_memo serialize: {e}")))?,
            ),
            None => None,
        };
        let avatars_json = if delta.avatars_changed {
            Some(delta.envelope.avatars_json())
        } else {
            None
        };
        let mut pairs: Vec<(&str, JsValue)> = Vec::new();
        if let Some(j) = &memo_json {
            pairs.push(("memo_json", JsValue::from_str(j)));
        }
        if let Some(d) = &delta.delete {
            pairs.push(("delete_id", JsValue::from_str(d)));
        }
        if let Some(a) = &avatars_json {
            pairs.push(("avatars_json", JsValue::from_str(a)));
        }
        pairs.push((
            "seed_backfilled",
            JsValue::from_bool(delta.envelope.seed_demo_backfilled),
        ));
        pairs.push((
            "seed_mix_appended",
            JsValue::from_bool(delta.envelope.seed_mix_appended),
        ));
        pairs.push((
            "seed_studio_appended",
            JsValue::from_bool(delta.envelope.seed_studio_appended),
        ));
        let rep = rpc("save_memo", obj_payload(&pairs))
            .await
            .map_err(|e| JsValue::from_str(&e))?;
        let up = rep.get("upserted").and_then(|v| v.as_u64()).unwrap_or(0);
        let del = rep.get("deleted").and_then(|v| v.as_u64()).unwrap_or(0);
        let ms = rep.get("ms").and_then(|v| v.as_f64()).unwrap_or(0.0);
        let base = format!("save_memo upserted={up} deleted={del} {ms:.0}ms");
        match backend() {
            Backend::Dual => {
                match crate::idb::save_memo_delta(
                    delta.upsert.as_ref(),
                    delta.delete.as_deref(),
                    &delta.envelope.meta_json(),
                )
                .await
                {
                    Ok(st) => {
                        crate::diag::log(
                            "SQLITE",
                            &format!("{base} mirror=ok up={} del={}", st.upserts, st.deletes),
                        );
                    }
                    Err(e) => {
                        MIRROR_DIRTY.store(true, Ordering::Relaxed);
                        crate::diag::log_warn(
                            "SQLITE",
                            &format!("{base} mirror=fail {e:?}"),
                        );
                    }
                }
            }
            _ => {
                crate::diag::log("SQLITE", &base);
            }
        }
        Ok(())
    }

    /// ATTACH_DIRTY 置位点收口（B-2）：置位走 idb kv 落
    /// 盘（跨冷启存续、对账复查的入口条件）。置位本身
    /// 失败只记行——对账的附件集比对不依赖本标记也会
    /// 重新检出分叉并补置，不静默丢失。
    async fn mark_attach_dirty(reason: &str) {
        match crate::idb::save_attach_dirty().await {
            Ok(()) => crate::diag::log_warn(
                "SQLITE",
                &format!("attach dirty set: {reason}"),
            ),
            Err(e) => crate::diag::log_warn(
                "SQLITE",
                &format!("attach dirty set failed: {e:?} src=persist"),
            ),
        }
    }

    /// ATTACH_DIRTY 清除点收口：仅已置位时动作，清除记
    /// 行——置位/清除成对入账，分叉生命周期在 Diag 里
    /// 闭合可审计。
    async fn clear_attach_dirty(reason: &str) {
        if !crate::idb::load_attach_dirty().await {
            return;
        }
        match crate::idb::clear_attach_dirty().await {
            Ok(()) => crate::diag::log(
                "SQLITE",
                &format!("attach dirty cleared: {reason}"),
            ),
            Err(e) => crate::diag::log_warn(
                "SQLITE",
                &format!("attach dirty clear failed: {e:?} src=persist"),
            ),
        }
    }

    pub async fn save_all(
        memos_json: &str,
        manifest_raw: &str,
        attachments: &std::collections::BTreeMap<String, web_sys::Blob>,
    ) -> Result<(), JsValue> {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
        let payload = obj_payload(&[
            ("memos_json", JsValue::from_str(memos_json)),
            ("manifest_raw", JsValue::from_str(manifest_raw)),
        ]);
        rpc("import_library", payload)
            .await
            .map_err(|e| JsValue::from_str(&e))?;
        // 第二段（IDB 侧）：dual = 全量镜像（基线重对
        // 齐）；sqlite = 仅附件（备忘不镜像）。两段无法
        // 同事务：本段失败记 warn 行，下次冷启对账收敛
        // （dual）；首段已提交，导入不回滚。
        let seg = match backend() {
            Backend::Dual => crate::idb::save_all(memos_json, manifest_raw, attachments)
                .await
                .map(|_| "idb mirrored"),
            _ => crate::idb::replace_attachments(attachments)
                .await
                .map(|_| "attachments idb"),
        };
        match seg {
            Ok(how) => {
                SESSION_ALIGNED.store(true, Ordering::Relaxed);
                // 附件面已随本段全量落齐：先前的分叉标记
                // 由本次成功导入终结（B-2）。
                clear_attach_dirty("import seg2 ok").await;
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "import_library ok memos_json={}B atts={} ({how})",
                        memos_json.len(),
                        attachments.len()
                    ),
                );
            }
            Err(e) => {
                crate::diag::log_warn(
                    "SQLITE",
                    &format!(
                        "import_library ok memos_json={}B atts={} mirror=fail {e:?}",
                        memos_json.len(),
                        attachments.len()
                    ),
                );
                // 第二段失败 = 附件面与已提交的新库分叉
                // （备忘收敛救不了附件）：置落盘标记，冷
                // 启对账必复查附件集（B-2）。
                mark_attach_dirty("import seg2 failed").await;
            }
        }
        Ok(())
    }

    pub async fn save_manifest(manifest_raw: &str) -> Result<(), JsValue> {
        if writes_blocked() {
            return Err(JsValue::from_str("storage readonly/unavailable"));
        }
        let payload = obj_payload(&[("manifest_raw", JsValue::from_str(manifest_raw))]);
        rpc("save_manifest", payload)
            .await
            .map_err(|e| JsValue::from_str(&e))?;
        if backend() == Backend::Dual {
            // meta 镜像同写（设计稿 §1.3）：失败只记行，
            // manifest 不属对账面（篇哈希），由导入/迁移
            // 的全量镜像兜底重对齐。
            if let Err(e) = crate::idb::save_manifest(manifest_raw).await {
                crate::diag::log_warn("SQLITE", &format!("manifest mirror=fail {e:?}"));
            }
        }
        Ok(())
    }

    /// 冷启对账本体（门面 reconcile_if_needed 的 sqlite
    /// 实现）：逐篇哈希比对 SQLite vs IDB 镜像，漂移以
    /// load_all 全量镜像写回收敛（漂移应为少数事件，全
    /// 量写回只在有漂移时发生）。
    pub async fn reconcile() -> Vec<String> {
        let scope = reconcile_scope(
            backend(),
            READONLY.load(Ordering::Relaxed),
            UNAVAILABLE.load(Ordering::Relaxed),
            SESSION_ALIGNED.load(Ordering::Relaxed),
            SESSION_IDB_ONLY.load(Ordering::Relaxed),
        );
        match scope {
            ReconcileScope::Skip(reason) => {
                // 对账跳过记行（feat_web_diag_decision_
                // coverage）：跳过因可由 Diag 直接读出。
                crate::diag::log(
                    "SQLITE",
                    &format!("reconcile skipped: {reason} src=persist"),
                );
                return Vec::new();
            }
            ReconcileScope::AttachmentsOnly
            | ReconcileScope::AttachmentsOnlyIdb => {
                // 备忘面无可对（Sqlite 形态无镜像 / 本会话
                // 已对齐 / IDB 降级或 Idb 形态），只对附件
                // 集（真源随会话读写面，判据见
                // reconcile_attachments）；不计 dualwatch
                // 观察计数（观察期口径只属 Dual 全对账）。
                let truth = if scope == ReconcileScope::AttachmentsOnlyIdb {
                    AttachTruth::Idb
                } else {
                    AttachTruth::Sqlite
                };
                let t0 = js_sys::Date::now();
                match reconcile_attachments(None, truth).await {
                    Ok(pruned) => {
                        crate::diag::log(
                            "SQLITE",
                            &format!(
                                "reconcile attachments-only ok truth={} ms={:.0}",
                                truth.label(),
                                js_sys::Date::now() - t0
                            ),
                        );
                        return pruned;
                    }
                    Err(e) if e.starts_with("skipped:") => crate::diag::log_warn(
                        "SQLITE",
                        &format!(
                            "reconcile attachments-only skipped truth={} {e} src=persist",
                            truth.label()
                        ),
                    ),
                    Err(e) => crate::diag::log_warn(
                        "SQLITE",
                        &format!(
                            "reconcile attachments-only fail truth={} {e}",
                            truth.label()
                        ),
                    ),
                }
                return Vec::new();
            }
            ReconcileScope::Full => {}
        }
        let t0 = js_sys::Date::now();
        // 观察期计数面（dualwatch）：三结局各记一笔，
        // 计数与结果绑定（漂移/失败不得计全等），计数
        // 失败不影响对账结论——记账在结论之后、吞错。
        let epoch = watch_epoch().await;
        match run_reconcile().await {
            Ok((n, 0, 0, pruned)) => {
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "reconcile ok memos={n} ms={:.0}",
                        js_sys::Date::now() - t0
                    ),
                );
                crate::dualwatch::record_reconcile(
                    crate::dualwatch::ReconcileOutcome::Equal,
                    epoch,
                );
                pruned
            }
            Ok((_, put, del, pruned)) => {
                crate::diag::log(
                    "SQLITE",
                    &format!(
                        "reconcile drift put={put} del={del} ms={:.0}",
                        js_sys::Date::now() - t0
                    ),
                );
                crate::dualwatch::record_reconcile(
                    crate::dualwatch::ReconcileOutcome::Drift,
                    epoch,
                );
                pruned
            }
            Err(e) => {
                crate::diag::log_warn("SQLITE", &format!("reconcile fail {e}"));
                crate::dualwatch::record_reconcile(
                    crate::dualwatch::ReconcileOutcome::Fail,
                    epoch,
                );
                Vec::new()
            }
        }
    }

    /// 计数面用的库纪元现值：migration_status 回报的
    /// 存量 library_epoch（不可达 → None，计数面保留
    /// 上次已知值，不以未知覆盖）。
    async fn watch_epoch() -> Option<String> {
        match rpc("migration_status", JsValue::UNDEFINED).await {
            Ok(v) => v
                .get("epoch")
                .and_then(|e| e.as_str())
                .map(|s| s.to_string()),
            Err(_) => None,
        }
    }

    async fn run_reconcile() -> Result<(usize, usize, usize, Vec<String>), String> {
        let rep = rpc("memo_hashes", JsValue::UNDEFINED).await?;
        let mut sqlite_hashes: HashMap<String, u64> = HashMap::new();
        if let Some(obj) = rep.get("hashes").and_then(|v| v.as_object()) {
            for (id, h) in obj {
                if let Some(hv) = h.as_str().and_then(|s| s.parse::<u64>().ok()) {
                    sqlite_hashes.insert(id.clone(), hv);
                }
            }
        }
        // IDB 镜像侧哈希：组装读 → 模型解析 → 逐篇以
        // typed 序列化复算（与 SQLite 落盘形同口径；分条
        // 条目是 Value 形字节，不能直接对原文哈希）。
        let mut idb_hashes: HashMap<String, u64> = HashMap::new();
        if let Some((memos_json, _)) = crate::idb::load_state().await {
            let backup: moment_core::BackupFile =
                serde_json::from_str(&memos_json).map_err(|e| format!("idb parse: {e}"))?;
            for m in &backup.memos {
                let typed = serde_json::to_string(m).map_err(|e| format!("reserialize: {e}"))?;
                idb_hashes.insert(m.id.to_string(), moment_core::fnv1a_64(typed.as_bytes()));
            }
        }
        let (put, del) = drift_counts(&sqlite_hashes, &idb_hashes);
        // SQLite 真源对（备忘全量 + manifest 原文）：备忘
        // 收敛与附件面对账共用同一次 load_all 回读。
        let mut source: Option<(String, String)> = None;
        if put + del > 0 {
            // 收敛：SQLite 全量 → IDB 分条全量镜像写回
            // （对 SQLite 只读；写回不动 quarantine 键）。
            let la = rpc("load_all", JsValue::UNDEFINED).await?;
            let memos_json = la
                .get("memos_json")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string();
            let manifest_raw = la
                .get("manifest_raw")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string();
            let backup: moment_core::BackupFile =
                serde_json::from_str(&memos_json).map_err(|e| format!("sqlite parse: {e}"))?;
            crate::idb::save_backup_full(&backup)
                .await
                .map_err(|e| format!("converge write: {e:?}"))?;
            if MIRROR_DIRTY.swap(false, Ordering::Relaxed) {
                crate::diag::log("SQLITE", "mirror dirty cleared by reconcile");
            }
            source = Some((memos_json, manifest_raw));
        }
        // 附件面对账（B-2）：备忘全等不再冒充整库全等，
        // 附件集独立比对收敛（见 reconcile_attachments）。
        let pruned = reconcile_attachments(source, AttachTruth::Sqlite).await?;
        Ok((sqlite_hashes.len(), put, del, pruned))
    }

    /// load_all 回读真源对（备忘全量 + manifest 原文）。
    async fn load_all_pair() -> Result<(String, String), String> {
        let la = rpc("load_all", JsValue::UNDEFINED).await?;
        Ok((
            la.get("memos_json")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string(),
            la.get("manifest_raw")
                .and_then(|s| s.as_str())
                .unwrap_or_default()
                .to_string(),
        ))
    }

    /// 附件对账真源快照：引用集 + 清单声明集。
    struct AttachSnapshot {
        referenced: Vec<String>,
        manifest_keys: Vec<String>,
    }

    /// 快照解析：引用集走 core 全树递归单点
    /// attachment_refs_in_memo_json（含回收集内篇的引
    /// 用——软删篇仍在备忘集内）。manifest/memos 任一
    /// 解析不成 → None 并记跳过因（判据不全不动刀，
    /// 同原生回收的跳过口径）。
    fn parse_attach_snapshot(
        memos_json: &str,
        manifest_raw: &str,
    ) -> Option<AttachSnapshot> {
        let Some(manifest) = moment_core::manifest_parse_lenient(manifest_raw)
        else {
            crate::diag::log_warn(
                "SQLITE",
                "attach reconcile skipped: manifest unparseable src=persist",
            );
            return None;
        };
        let backup: moment_core::BackupFile = match serde_json::from_str(memos_json) {
            Ok(b) => b,
            Err(e) => {
                crate::diag::log_warn(
                    "SQLITE",
                    &format!("attach reconcile skipped: memos parse {e} src=persist"),
                );
                return None;
            }
        };
        let mut referenced: Vec<String> = Vec::new();
        for m in &backup.memos {
            if let Ok(v) = serde_json::to_value(m) {
                referenced.extend(moment_core::attachment_refs_in_memo_json(&v));
            }
        }
        referenced.sort();
        referenced.dedup();
        Some(AttachSnapshot {
            referenced,
            manifest_keys: manifest.attachments.keys().cloned().collect(),
        })
    }

    /// 附件对账真源面：随会话实际读写面走（范围裁决见
    /// reconcile_scope）。Sqlite = Worker load_all 回读
    /// （备忘 + manifest 原文），摘清单走 sqlite 臂主写
    /// + Dual 镜像；Idb = IDB 组装读（会话降级 / Idb 形
    /// 态的读写面即 IDB），摘清单直写 IDB kv。
    #[derive(Clone, Copy, PartialEq, Eq)]
    enum AttachTruth {
        Sqlite,
        Idb,
    }

    impl AttachTruth {
        fn label(self) -> &'static str {
            match self {
                AttachTruth::Sqlite => "sqlite",
                AttachTruth::Idb => "idb",
            }
        }
    }

    /// 真源对回读单点（首读与双读复核共用，防两处口径
    /// 漂移）：(备忘全量 JSON, manifest 原文)。
    async fn load_truth_pair(
        truth: AttachTruth,
    ) -> Result<(String, String), String> {
        match truth {
            AttachTruth::Sqlite => load_all_pair().await,
            AttachTruth::Idb => crate::idb::load_state()
                .await
                .ok_or_else(|| "idb load_state none".to_string()),
        }
    }

    /// 冷启附件面对账 + 孤儿回收（B-2，判据与原生
    /// storage::reclaim_orphans_tx 同源）：真源 = 会话读
    /// 写面存续备忘引用集（SQLite 或 IDB，见 AttachTruth）；
    /// manifest 声明不是真源——插入链
    /// 先写字节 + 清单登记、后存引用篇目，保存未落盘
    /// 杀页即成「清单已声明、无引用」孤儿，旧判据（真
    /// 源 = 清单 ∪ 引用）永不回收、字节永久泄漏。孤儿
    /// 候选 = （IDB 字节店 ∪ 清单声明）− 引用集。
    /// 动刀前三重在途守卫，任一命中顺延下次冷启：
    /// ①候选属本会话在途集（put_attachment_blob / save_all
    /// 登记，引用保存或导入第二段可能未落入快照）；
    /// ②本会话清单写在途（插入 / 导入 / 定删摘除已提
    /// 交未落地，整表摘除回写会覆盖新登记）——整笔顺延，绝
    /// 不只删字节留清单条目（导出包会声明缺失附件）；
    /// ③双读复核：回收前重读真源 + 字节店，候选在复
    /// 读中仍无引用且非在途才回收（原生双读对账的
    /// Web 形态，复读间落盘的引用 / 登记在此被看见）。
    /// 回收同笔：删字节 + 摘 manifest 条目（真源面落
    /// 盘：SQLite 主写 + Dual 镜像 / IDB kv 直写），
    /// 返回已摘条目 id 供呈现层同步
    /// 清单信号。missing（被引用而字节缺）无从恢复：
    /// 置 ATTACH_DIRTY + WARN 逐 id 记账，待补导入后
    /// 由本面对账清除，绝不静默当作全等。
    async fn reconcile_attachments(
        source: Option<(String, String)>,
        truth: AttachTruth,
    ) -> Result<Vec<String>, String> {
        let (memos_json, manifest_raw) = match source {
            Some(pair) => pair,
            None => load_truth_pair(truth).await?,
        };
        let Some(snap) = parse_attach_snapshot(&memos_json, &manifest_raw) else {
            // 跳过与 ok 分开记（2026-12-23）：快照解析不成
            // 时对账未真跑，此前回 Ok 令调用方记
            // attachments-only ok，假阳性。回 Err 带
            // skipped 前缀，调用方按跳过记行。
            return Err("skipped: snapshot unparseable".to_string());
        };
        // 字节店实有集（id + 字节 FNV 哈希）：指纹只需
        // 哈希、不整包驻留；取不到字节的个别 id 不入账
        // （与旧口径「只带回取到的」一致），其清单条目
        // 仍可经候选集摘除。
        let mut actual: Vec<(String, u64)> = Vec::new();
        for id in crate::idb::attachment_ids().await {
            // 指纹流式增量（任务36）：Blob 逐块喂哈希、
            // 不整读；读失败 id 不入账（旧口径同）。
            if let Some(blob) = crate::idb::get_attachment_blob(&id).await {
                if let Some(h) = crate::blobio::hash_blob_u64(&blob).await {
                    actual.push((id, h));
                }
            }
        }
        let fp = attachment_set_fingerprint(&actual);
        let mut actual_ids: Vec<String> =
            actual.iter().map(|(id, _)| id.clone()).collect();
        actual_ids.sort();
        let plan = attachment_reconcile_plan(
            &snap.referenced,
            &snap.manifest_keys,
            &actual_ids,
            &session_inflight_atts(),
        );
        let mut missing = plan.missing;
        let mut deferred = plan.deferred;
        // 顺延分因记账（Diag 决策行可读断点：守卫①在途
        // 集 / 守卫②清单在途写 / 守卫③双读复核变化）。
        let defer_inflight = deferred.len();
        let mut defer_manifest = 0usize;
        let mut defer_recheck = 0usize;
        let mut reclaimed: Vec<String> = Vec::new();
        let mut bytes_removed = 0usize;
        let mut pruned: Vec<String> = Vec::new();
        if !plan.reclaim.is_empty() {
            if session_manifest_touched() {
                // 守卫②：清单在途写，整笔顺延。
                defer_manifest += plan.reclaim.len();
                deferred.extend(plan.reclaim);
            } else {
                // 守卫③：双读复核（真源 + 字节店重读）。
                let (memos2, manifest2) = load_truth_pair(truth).await?;
                match parse_attach_snapshot(&memos2, &manifest2) {
                    None => {
                        defer_recheck += plan.reclaim.len();
                        deferred.extend(plan.reclaim);
                    }
                    Some(snap2) => {
                        let mut actual2 = crate::idb::attachment_ids().await;
                        actual2.sort();
                        // missing 以复读为准（复读间补齐的
                        // 字节 / 新落盘引用在此收敛）。
                        missing = snap2
                            .referenced
                            .iter()
                            .filter(|id| !sorted_contains(&actual2, id))
                            .cloned()
                            .collect();
                        let inflight = session_inflight_atts();
                        let mut still: Vec<String> = Vec::new();
                        for id in plan.reclaim {
                            let present = sorted_contains(&actual2, &id)
                                || sorted_contains(&snap2.manifest_keys, &id);
                            if present
                                && !sorted_contains(&snap2.referenced, &id)
                                && !inflight.contains(&id)
                            {
                                still.push(id);
                            } else {
                                defer_recheck += 1;
                                deferred.push(id);
                            }
                        }
                        if !still.is_empty() && session_manifest_touched() {
                            // 复读期间清单写在途：整笔顺延。
                            defer_manifest += still.len();
                            deferred.extend(still);
                        } else if !still.is_empty() {
                            let byte_ids: Vec<String> = still
                                .iter()
                                .filter(|id| sorted_contains(&actual2, id))
                                .cloned()
                                .collect();
                            // 先登记已回收集再删字节/摘清单：
                            // 删字节 await 期间并发插入以旧信
                            // 号整表回写时门面过滤防复活
                            // （SessionRegistry.pruned）。
                            note_session_atts_pruned(&still);
                            if !byte_ids.is_empty() {
                                // 对账删字节不经保序队列（attachq
                                // 登记）：本笔是快照裁决（三重守
                                // 卫+双读复核刚完成），入队延后落
                                // 地只放大快照陈旧窗口（期间导入
                                // 屏障先行则删到导入字节）；直写
                                // 与复核同拍收口。用户面同理不投
                                // toast——失败记账下次冷启重试。
                                crate::idb::delete_attachments(&byte_ids)
                                    .await
                                    .map_err(|e| {
                                        format!("attach converge delete: {e:?}")
                                    })?;
                                bytes_removed = byte_ids.len();
                            }
                            pruned = still
                                .iter()
                                .filter(|id| sorted_contains(&snap2.manifest_keys, id))
                                .cloned()
                                .collect();
                            if !pruned.is_empty() {
                                // 删字节期间有清单写提交：摘除
                                // 基底重读真源（已落地登记不被
                                // 整表回写覆盖；未落地笔提交时
                                // 已按已回收集过滤、落地不复活）。
                                let base = if session_manifest_touched() {
                                    load_truth_pair(truth)
                                        .await
                                        .map(|(_, m)| m)
                                        .unwrap_or_else(|_| manifest2.clone())
                                } else {
                                    manifest2.clone()
                                };
                                match crate::recycle::prune_manifest(&base, &pruned)
                                {
                                    Some(next) => {
                                        // 摘清单落真源面（非门面：
                                        // 本轮摘除本身不属在途清
                                        // 单写，条目已摘、无需再
                                        // 过滤；IDB 真源直写 kv，
                                        // 不触不可达的 Worker）。
                                        let written = match truth {
                                            AttachTruth::Sqlite => {
                                                save_manifest(&next).await
                                            }
                                            AttachTruth::Idb => {
                                                crate::idb::save_manifest(&next)
                                                    .await
                                            }
                                        };
                                        if let Err(e) = written {
                                            crate::diag::log_warn(
                                                "SQLITE",
                                                &format!(
                                                    "attach reconcile manifest prune failed: {e:?} (retry next launch) src=persist"
                                                ),
                                            );
                                        }
                                    }
                                    // 基底重读后无命中 = 并发清单
                                    // 写已按已回收集过滤摘除，非
                                    // 失败；原基底无命中才是坏形。
                                    None if base != manifest2 => crate::diag::log(
                                        "SQLITE",
                                        "attach reconcile manifest prune already applied by concurrent write",
                                    ),
                                    None => crate::diag::log_warn(
                                        "SQLITE",
                                        "attach reconcile manifest prune skipped: raw form (retry next launch) src=persist",
                                    ),
                                }
                            }
                            reclaimed = still;
                        }
                    }
                }
            }
        }
        deferred.sort();
        deferred.dedup();
        let deferred_note = if deferred.is_empty() {
            String::new()
        } else {
            let mut reasons: Vec<String> = Vec::new();
            if defer_inflight > 0 {
                reasons.push(format!("inflight:{defer_inflight}"));
            }
            if defer_manifest > 0 {
                reasons.push(format!("manifest:{defer_manifest}"));
            }
            if defer_recheck > 0 {
                reasons.push(format!("recheck:{defer_recheck}"));
            }
            format!(
                " defer={} [{}] defer_reason={}",
                deferred.len(),
                deferred.join(","),
                reasons.join(",")
            )
        };
        if missing.is_empty() && reclaimed.is_empty() {
            crate::diag::log(
                "SQLITE",
                &format!(
                    "attach reconcile ok atts={} refs={} manifest={} setfp={fp:016x}{deferred_note}",
                    actual.len(),
                    snap.referenced.len(),
                    snap.manifest_keys.len()
                ),
            );
            clear_attach_dirty("attach reconcile converged").await;
        } else if missing.is_empty() {
            crate::diag::log(
                "SQLITE",
                &format!(
                    "attach reconcile drift extra={bytes_removed} converged reclaim={} [{}] pruned={}{deferred_note} setfp={fp:016x} src=persist",
                    reclaimed.len(),
                    reclaimed.join(","),
                    pruned.len(),
                ),
            );
            clear_attach_dirty("attach reconcile converged").await;
        } else {
            crate::diag::log_warn(
                "SQLITE",
                &format!(
                    "attach reconcile drift missing={} [{}] extra_removed={bytes_removed} reclaim={} [{}] pruned={}{deferred_note} setfp={fp:016x} src=persist",
                    missing.len(),
                    missing.join(","),
                    reclaimed.len(),
                    reclaimed.join(","),
                    pruned.len(),
                ),
            );
            mark_attach_dirty("attach reconcile missing").await;
        }
        Ok(pruned)
    }
}
