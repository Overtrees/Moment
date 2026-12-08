//! 双写观察期计数面（dual 显式形态专用；2026-12-08
//! 纯 SQLite 默认后默认停计，机制保留供显式 dual）。
//!
//! 背景：观察期出口判据（≥14 天且 ≥30 次冷启对账全
//! 等、零降级）此前无代码内计数器——计数只存于设备
//! Diag 环、靠人工读 `SQLITE reconcile ok/drift/fail`
//! 行累计（fix_sqlite_caliber_restore.md §六：自
//! 2026-11-28 口径恢复部署日起重新累计）。本模块把
//! 计数落码：persist 冷启对账每次完成（或失败）经
//! `record_reconcile` 记一笔结构化计数，落
//! localStorage `moment_dualwatch_v1`（救援层快照直
//! 读、见 index.html）+ Diag 一行现值（诊断面直读出
//! 口距离）。
//!
//! 绑定红线：计数递增与对账结果严格绑定——只有零
//! 漂移的完成对账计 total+equal；漂移完成计 total+
//! drift（不得计全等）；失败不计 total/equal（对账
//! 未完成）、只计 fail 并更新最近结果。出口 ready =
//! 天数 ≥14 且 equal ≥30 且 drift/fail 皆零（链未断）。
//!
//! 计数面是纯观测：读写全在对账完成之后，任何失败
//! （localStorage 不可达/坏值）一律吞掉回落默认态，
//! 绝不阻断启动、绝不改变双写主链行为。

/// localStorage 计数键（救援层 index.html 快照同名
/// 直读，两处键名由 verify §56 锁对齐）。
pub const WATCH_KEY: &str = "moment_dualwatch_v1";
/// 出口判据：观察天数下限（2026-11-28 定案）。
pub const EXIT_MIN_DAYS: i64 = 14;
/// 出口判据：全等对账次数下限（2026-11-28 定案）。
pub const EXIT_MIN_EQUAL: u32 = 30;
const DAY_MS: i64 = 86_400_000;

/// 单次冷启对账结果（与 persist reconcile 的三结局
/// 一一对应：ok 零漂移 / drift 已收敛但查时不等 /
/// fail 未完成）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum ReconcileOutcome {
    Equal,
    Drift,
    Fail,
}

impl ReconcileOutcome {
    pub fn as_str(&self) -> &'static str {
        match self {
            ReconcileOutcome::Equal => "equal",
            ReconcileOutcome::Drift => "drift",
            ReconcileOutcome::Fail => "fail",
        }
    }
}

/// 计数状态（落盘 JSON 形态即此结构）。
#[derive(Clone, PartialEq, Eq, Debug, serde::Serialize, serde::Deserialize)]
pub struct WatchState {
    /// 已完成对账次数（equal + drift）。
    pub total: u32,
    /// 全等（零漂移）次数——出口判据的计数主体。
    pub equal: u32,
    /// 查时漂移次数（已收敛，但不计全等）。
    pub drift: u32,
    /// 对账失败次数（未完成，不计 total）。
    pub fail: u32,
    /// 首次计数时刻 epoch ms（观察天数起算点；0 = 尚
    /// 未计数）。
    pub since: i64,
    /// 最近一次对账时刻 epoch ms。
    pub last_at: i64,
    /// 最近一次结果："equal" | "drift" | "fail" |
    /// ""（未计数）。
    pub last_result: String,
    /// 最近一次计数时库的 library_epoch（Worker
    /// migration_status 回报的存量值；不可达时为
    /// None、落盘为 null）。
    pub epoch: Option<String>,
}

impl Default for WatchState {
    fn default() -> Self {
        WatchState {
            total: 0,
            equal: 0,
            drift: 0,
            fail: 0,
            since: 0,
            last_at: 0,
            last_result: String::new(),
            epoch: None,
        }
    }
}

/// 落盘值解析（纯函数）：缺失/坏 JSON/字段坏值一律
/// 回默认态——计数面宁可从零重计，不让坏值卡死。
pub fn parse_state(raw: Option<&str>) -> WatchState {
    match raw {
        Some(s) => serde_json::from_str(s).unwrap_or_default(),
        None => WatchState::default(),
    }
}

/// 记一笔（纯函数，结果绑定规则的唯一实现点）：
/// - Equal：total+1、equal+1
/// - Drift：total+1、drift+1（equal 不动——不等不
///   得计全等）
/// - Fail：fail+1（total/equal 不动——未完成不对账
///   计数面充数）
/// since 只在首次计数时落（后续不覆盖）；last_at /
/// last_result / epoch 每笔更新（epoch=None 表示本
/// 次不可达，保留上次已知值，不以未知覆盖已知）。
pub fn record(
    mut state: WatchState,
    outcome: ReconcileOutcome,
    now_ms: i64,
    epoch: Option<String>,
) -> WatchState {
    if state.since == 0 {
        state.since = now_ms;
    }
    match outcome {
        ReconcileOutcome::Equal => {
            state.total += 1;
            state.equal += 1;
        }
        ReconcileOutcome::Drift => {
            state.total += 1;
            state.drift += 1;
        }
        ReconcileOutcome::Fail => {
            state.fail += 1;
        }
    }
    state.last_at = now_ms;
    state.last_result = outcome.as_str().to_string();
    if epoch.is_some() {
        state.epoch = epoch;
    }
    state
}

/// 出口现值（纯函数）：救援层 JS 镜像同式计算（常
/// 量 14/30 两处由 verify §56 锁对齐）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct ExitStatus {
    /// 自首次计数起的整天数。
    pub days: i64,
    /// 距全等下限还差几次（已达为 0）。
    pub remaining_equal: u32,
    /// 计数链是否未断（drift 与 fail 皆零）。
    pub chain_intact: bool,
    /// 出口判据全合（天数 + 全等数 + 链未断）。
    pub ready: bool,
}

pub fn exit_status(state: &WatchState, now_ms: i64) -> ExitStatus {
    let days = if state.since > 0 {
        (now_ms - state.since).max(0) / DAY_MS
    } else {
        0
    };
    let remaining_equal = EXIT_MIN_EQUAL.saturating_sub(state.equal);
    let chain_intact = state.drift == 0 && state.fail == 0;
    ExitStatus {
        days,
        remaining_equal,
        chain_intact,
        ready: days >= EXIT_MIN_DAYS && remaining_equal == 0 && chain_intact,
    }
}

/// Diag 现值行（诊断面直读出口距离）：每次计数后由
/// record_reconcile 记一行 SQLITE 段。
pub fn diag_line(state: &WatchState, now_ms: i64) -> String {
    let ex = exit_status(state, now_ms);
    format!(
        "dualwatch total={} equal={} drift={} fail={} last={} epoch={} exit remaining_equal={} days={}/{} chain_intact={} ready={}",
        state.total,
        state.equal,
        state.drift,
        state.fail,
        if state.last_result.is_empty() {
            "none"
        } else {
            &state.last_result
        },
        state.epoch.as_deref().unwrap_or("?"),
        ex.remaining_equal,
        ex.days,
        EXIT_MIN_DAYS,
        ex.chain_intact,
        ex.ready,
    )
}

/// 落盘 + Diag 记行（观测面收口）：persist 冷启对账
/// 三结局各调一次。全程失败吞掉——localStorage 不可
/// 达时只记一行 Diag（Diag 本身再失败则彻底静默），
/// 绝不向上抛错、不影响对账结论与启动。
#[cfg(feature = "sqlite-backend")]
pub fn record_reconcile(outcome: ReconcileOutcome, epoch: Option<String>) {
    let now = js_sys::Date::now() as i64;
    let storage = web_sys::window().and_then(|w| w.local_storage().ok().flatten());
    let raw = storage
        .as_ref()
        .and_then(|s| s.get_item(WATCH_KEY).ok().flatten());
    let next = record(parse_state(raw.as_deref()), outcome, now, epoch);
    if let Some(s) = &storage {
        if let Ok(json) = serde_json::to_string(&next) {
            let _ = s.set_item(WATCH_KEY, &json);
        }
    }
    crate::diag::log("SQLITE", &diag_line(&next, now));
}

#[cfg(test)]
mod tests {
    use super::*;

    const T0: i64 = 1_800_000_000_000;

    #[test]
    fn equal_increments_total_and_equal() {
        let s = record(WatchState::default(), ReconcileOutcome::Equal, T0, None);
        assert_eq!((s.total, s.equal, s.drift, s.fail), (1, 1, 0, 0));
        assert_eq!(s.since, T0);
        assert_eq!(s.last_at, T0);
        assert_eq!(s.last_result, "equal");
    }

    #[test]
    fn drift_never_counts_equal() {
        // 绑定红线负对照：漂移完成只进 total/drift。
        let s = record(WatchState::default(), ReconcileOutcome::Drift, T0, None);
        assert_eq!((s.total, s.equal, s.drift, s.fail), (1, 0, 1, 0));
        assert_eq!(s.last_result, "drift");
        // 全等链里混一笔漂移后，equal 只认全等笔数。
        let mut s = WatchState::default();
        for _ in 0..30 {
            s = record(s, ReconcileOutcome::Equal, T0, None);
        }
        s = record(s, ReconcileOutcome::Drift, T0, None);
        assert_eq!((s.total, s.equal), (31, 30));
        assert!(!exit_status(&s, T0 + 14 * DAY_MS).ready);
        assert!(!exit_status(&s, T0 + 14 * DAY_MS).chain_intact);
    }

    #[test]
    fn fail_counts_neither_total_nor_equal() {
        // 绑定红线负对照：失败未完成，不给计数面充数。
        let s = record(WatchState::default(), ReconcileOutcome::Fail, T0, None);
        assert_eq!((s.total, s.equal, s.drift, s.fail), (0, 0, 0, 1));
        assert_eq!(s.last_result, "fail");
        // 30 全等后一笔失败：ready 被链断否决。
        let mut s = WatchState::default();
        for _ in 0..30 {
            s = record(s, ReconcileOutcome::Equal, T0, None);
        }
        s = record(s, ReconcileOutcome::Fail, T0, None);
        assert!(!exit_status(&s, T0 + 14 * DAY_MS).ready);
    }

    #[test]
    fn exit_boundaries() {
        // 29 次全等 + 满 14 天：差 1 次，不 ready。
        let mut s = WatchState::default();
        for _ in 0..29 {
            s = record(s, ReconcileOutcome::Equal, T0, None);
        }
        let ex = exit_status(&s, T0 + 14 * DAY_MS);
        assert_eq!(ex.remaining_equal, 1);
        assert!(!ex.ready);
        // 30 次全等 + 13 天：天数不足，不 ready。
        s = record(s, ReconcileOutcome::Equal, T0, None);
        assert!(!exit_status(&s, T0 + 13 * DAY_MS).ready);
        // 30 次全等 + 恰 14 天整：ready。
        let ex = exit_status(&s, T0 + 14 * DAY_MS);
        assert_eq!((ex.days, ex.remaining_equal), (14, 0));
        assert!(ex.ready);
    }

    #[test]
    fn since_sticks_and_epoch_keeps_last_known() {
        let mut s = record(
            WatchState::default(),
            ReconcileOutcome::Equal,
            T0,
            Some("1".to_string()),
        );
        s = record(s, ReconcileOutcome::Equal, T0 + 1000, None);
        assert_eq!(s.since, T0);
        assert_eq!(s.last_at, T0 + 1000);
        assert_eq!(s.epoch.as_deref(), Some("1"));
    }

    #[test]
    fn parse_corrupt_falls_back_to_default() {
        assert_eq!(parse_state(None), WatchState::default());
        assert_eq!(parse_state(Some("not json")), WatchState::default());
        assert_eq!(parse_state(Some("{\"total\":\"x\"}")), WatchState::default());
        let s = record(WatchState::default(), ReconcileOutcome::Equal, T0, None);
        let json = serde_json::to_string(&s).unwrap();
        assert_eq!(parse_state(Some(&json)), s);
    }

    #[test]
    fn diag_line_carries_exit_readout() {
        let s = record(WatchState::default(), ReconcileOutcome::Equal, T0, None);
        let line = diag_line(&s, T0);
        assert!(line.contains("dualwatch total=1 equal=1"));
        assert!(line.contains("remaining_equal=29"));
        assert!(line.contains("days=0/14"));
        assert!(line.contains("ready=false"));
    }
}
