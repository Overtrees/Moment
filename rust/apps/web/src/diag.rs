//! 诊断日志（全模块硬规矩）：任何模块、页面都经 Diag 记一笔，
//! 方便后续定位修复与运维。内存环形缓冲（上限 2000 行）+
//! localStorage 持久（键 moment_diag_v1，字符串数组，与
//! Flutter 版同形），刷新/重启不丢。诊断视图在顶栏「诊断」。

use std::collections::HashSet;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Mutex, OnceLock};

use wasm_bindgen::JsCast;

const KEY: &str = "moment_diag_v1";
/// 当天环上限（源口径）：2026-11-28 用户裁定由 300
/// 扩容至 2000，原生 DiagLog 裁剪点同值镜像，双端
/// 同值由 verify_rustweb §20 与 verify_ios [12]
/// J12-2 双锁（定案 diag_reachback_attribution.md）。
const CAP: usize = 2000;

/// 历史归档键（2026-11-25 改版）：日志按天冻结——写
/// 入时发现跨日，把上一日缓冲整份冻进归档表（{at 冻
/// 结时刻 epoch ms, day 归属日 YYYY-MM-DD, lines[]}），
/// 当天缓冲清空续写。归档上限 MAX_ARCHIVES 份（超出丢
/// 最旧并记 WARN 行），防长年累积膨胀 localStorage。
const ARCHIVES_KEY: &str = "moment_diag_archives_v1";
/// 当天缓冲的归属日（YYYY-MM-DD，本地时区）：行内只有
/// [HH:MM:SS] 无日期，跨日判定靠此键与内存 CUR_DAY。
/// 键缺失（改版前存量）时缓冲整体视为当天日志、不冻结。
const DAY_KEY: &str = "moment_diag_day_v1";
const MAX_ARCHIVES: usize = 60;
/// 自动删除偏好键（"1" 开，缺失/其余 = 关，默认关）：
/// 开启时（偏好打开瞬间 + 每次 init）删除冻结时刻超
/// 过 AUTODEL_DAYS 天的归档。
const AUTODEL_KEY: &str = "moment_diag_autodel_v1";
const AUTODEL_DAYS: i64 = 30;
/// 日志分类偏好键（all/app/ext/warn/error，缺失 =
/// all，与原生 DiagViewFilter rawValue 同值）：只控
/// Diag 页当日摘要/预览与日志视窗页的显示过滤，原文
/// 不删。旧等级/来源双键只作迁移读（见 category_
/// filter），新写只落本键。
const CATEGORY_KEY: &str = "moment_diag_category_v1";
const LEGACY_LEVEL_KEY: &str = "moment_diag_level_v1";
const LEGACY_SOURCE_KEY: &str = "moment_diag_source_v1";
/// trace 档开关偏好键（"1" 开，缺失/其余 = 关，默认关；
/// 波次 2 Diag 分级，审计 §4.2）：流水类记行（相位/呈现/
/// 开合/焦点/几何/量测）迁 trace 档，关时零记行、决策点
/// 与 warn/error/once 常开。双端同规：原生 DiagLog.trace
/// 开关偏好键 diagTrace、行格式同为 [HH:MM:SS T]。
const TRACE_KEY: &str = "moment_diag_trace_v1";

/// 外壳 SW 更新提示的事件暂存键（index.html 内联脚本写）：
/// 提示在应用之外展示/点击，事件先落此键，启动时由
/// drain_swupd_events 读入 Diag 并清除。
const SWUPD_PENDING_KEY: &str = "moment_swupd_pending_v1";

/// 外壳救援层的日志键（index.html 内联脚本写）：每次加载
/// 的状态快照（只记元数据）与救援动作（导出/修复）都落
/// 此键，启动时由 drain_rescue_log 折入 Diag 并清除。
const RESCUE_LOG_KEY: &str = "moment_rescue_log_v1";

/// 旧外壳开屏退出管理器的相位暂存键（历史键，
/// feat_web_splash_replica 时代 index.html 内联脚本写）：
/// 开屏页化（feat_web_splash_rust_page）后相位由 splash.rs
/// 直接记行、本键不再有写者；drain 保留一个版本周期，折
/// 入升级前最后一次外壳开屏的遗留相位后清除。
const SPLASH_PENDING_KEY: &str = "moment_splash_pending_v1";

/// Panic 取证键：panic 钩同步直写（见 install_panic_hook），
/// 启动时由 drain_panic_log 折入 Diag 并清除。
const PANIC_KEY: &str = "moment_panic_v1";

/// Panic 取证钩（2026-11-24 点击死亡故障定因）：本应用为
/// panic=abort，任一 Rust panic 都以 wasm trap 呈现，外壳
/// 只能记到 `Unreachable code` 而无出处。钩在 abort 之前
/// 同步执行，把 payload 与源码位置（file:line:col）直写
/// localStorage——不走 Diag 内存环与节流落盘（崩溃现场两
/// 者都可能已不可用），两处落点：专用键 moment_panic_v1
/// （下次启动 drain 成 PANIC 行）+ Diag 键当场追加一行
/// （救援导出即刻可见）。钩内绝不 unwrap/索引，任何一步
/// 失败静默放弃，禁止二次 panic。若 trap 时专用键无新记
/// 录，即证明 trap 不是 Rust panic 本体、而是已 drop 闭
/// 包的 bindgen unreachable 桩被 JS 迟发调用——两形态以
/// 此一刀切分。main() 最先安装（先于 diag::init）。
pub fn install_panic_hook() {
    std::panic::set_hook(Box::new(|info| {
        let loc = info
            .location()
            .map(|l| format!("{}:{}:{}", l.file(), l.line(), l.column()))
            .unwrap_or_default();
        let payload = if let Some(s) = info.payload().downcast_ref::<&str>() {
            s.to_string()
        } else if let Some(s) = info.payload().downcast_ref::<String>() {
            s.clone()
        } else {
            "<non-string payload>".to_string()
        };
        let line = format!("[{}] PANIC {} @ {}", clock(), payload, loc);
        let Some(storage) = web_sys::window()
            .and_then(|w| w.local_storage().ok())
            .flatten()
        else {
            return;
        };
        let mut arr: Vec<String> = storage
            .get_item(PANIC_KEY)
            .ok()
            .flatten()
            .and_then(|s| serde_json::from_str(&s).ok())
            .unwrap_or_default();
        arr.push(line.clone());
        if arr.len() > 20 {
            arr.drain(..arr.len() - 20);
        }
        if let Ok(j) = serde_json::to_string(&arr) {
            let _ = storage.set_item(PANIC_KEY, &j);
        }
        let mut dl: Vec<String> = storage
            .get_item(KEY)
            .ok()
            .flatten()
            .and_then(|s| serde_json::from_str(&s).ok())
            .unwrap_or_default();
        dl.push(line);
        if dl.len() > CAP {
            dl.drain(..dl.len() - CAP);
        }
        if let Ok(j) = serde_json::to_string(&dl) {
            let _ = storage.set_item(KEY, &j);
        }
    }));
}

/// 折入上次会话的 panic 记录（init 调用，与 SWUPD/RESCUE
/// 同口径：读入成 PANIC 行、清键防重复折入）。
fn drain_panic_log() {
    let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    else {
        return;
    };
    let Ok(Some(json)) = storage.get_item(PANIC_KEY) else {
        return;
    };
    let _ = storage.remove_item(PANIC_KEY);
    if let Ok(rows) = serde_json::from_str::<Vec<String>>(&json) {
        for row in rows {
            // 存储行自带「[时刻] PANIC 」前缀，drain 时剥掉
            // 再以 PANIC 标签重记，避免导出里出现 PANIC 套
            // PANIC 的嵌套回声；原时刻已在行内、剥后不丢信息
            // （log 另加当前时刻前缀，双时刻仍可对读）。
            let body = row
                .split_once("] ")
                .map(|(_, rest)| rest.strip_prefix("PANIC ").unwrap_or(rest))
                .unwrap_or(&row);
            log("PANIC", body);
        }
        flush_persist();
    }
}

/// 「应用已活」标记（救援层看门狗读）：init 后 2s 由存活
/// 闭包写（见 init）。若应用在数据加载/首帧前后
/// panic=abort，闭包随 wasm 实例死亡、标记永不更新，
/// 外壳 12s 看门狗据此出救援条。值 = {"t": epoch ms}。
const BOOT_OK_KEY: &str = "moment_boot_ok";

static LINES: Mutex<Vec<String>> = Mutex::new(Vec::new());
static ARCHIVES: Mutex<Vec<DiagArchive>> = Mutex::new(Vec::new());
/// 当天缓冲归属日（与 DAY_KEY 同步）：空 = 尚未由
/// init/首行写入播种，首行时以今日播种（不冻结）。
static CUR_DAY: Mutex<String> = Mutex::new(String::new());

/// 一份按天冻结的历史归档：at = 冻结时刻（epoch ms，
/// 胶囊与视窗页标题取它格式化），day = 行的归属日，
/// lines = 冻结时的当天缓冲全量（上限 CAP 行）。存
/// 储走 serde_json::Value 手工组装/解析（web crate 无
/// serde 直依赖，与全仓 Value 口径一致）。
#[derive(Clone)]
pub struct DiagArchive {
    pub at: i64,
    pub day: String,
    pub lines: Vec<String>,
}

impl DiagArchive {
    fn to_json(&self) -> serde_json::Value {
        serde_json::json!({
            "at": self.at,
            "day": self.day,
            "lines": self.lines,
        })
    }

    /// 坏条目（字段缺失/类型不合）整份丢弃：归档只是
    /// 历史留存，宁缺勿假。
    fn from_json(v: &serde_json::Value) -> Option<DiagArchive> {
        Some(DiagArchive {
            at: v.get("at")?.as_i64()?,
            day: v.get("day")?.as_str()?.to_string(),
            lines: v
                .get("lines")?
                .as_array()?
                .iter()
                .filter_map(|l| l.as_str().map(str::to_string))
                .collect(),
        })
    }
}

/// 日志视窗页请求（Diag 页点归档胶囊/当天卡时构造）：
/// stamp = 标题基串「YYYY-MM-DD HH:mm」（归档取冻结
/// 时刻、当天取打开时刻），lines = 打开时刻的行快照
/// （归档本已冻结；当天取现行缓冲全量，视窗页内按等
/// 级门槛过滤显示、导出走全量）。
#[derive(Clone, PartialEq)]
pub struct LogViewReq {
    pub stamp: String,
    pub lines: Vec<String>,
}

fn seen() -> &'static Mutex<HashSet<String>> {
    static SEEN: OnceLock<Mutex<HashSet<String>>> = OnceLock::new();
    SEEN.get_or_init(|| Mutex::new(HashSet::new()))
}

fn clock() -> String {
    let d = js_sys::Date::new_0();
    format!(
        "{:02}:{:02}:{:02}",
        d.get_hours(),
        d.get_minutes(),
        d.get_seconds()
    )
}

fn now_ms() -> i64 {
    js_sys::Date::now() as i64
}

/// 今日日期串（本地时区 YYYY-MM-DD）：跨日归档判定与
/// 归档 day 字段的唯一出处。
fn today_str() -> String {
    let d = js_sys::Date::new_0();
    format!(
        "{:04}-{:02}-{:02}",
        d.get_full_year(),
        d.get_month() + 1,
        d.get_date()
    )
}

/// 时刻格式化（本地时区「YYYY-MM-DD HH:mm」）：归档
/// 胶囊文本与视窗页标题的统一口径。
pub fn stamp_of(ms: i64) -> String {
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(ms as f64));
    crate::timeutil::format_local_datetime(&d)
}

/// 当前时刻的 stamp（当天卡打开视窗页时取标题用）。
pub fn now_stamp() -> String {
    stamp_of(now_ms())
}

#[cfg(test)]
mod trace_level_tests {
    use super::{
        category_summaries, expired_count, filter_lines_category,
        is_sanitized_external_error, line_is_extension, line_level,
        CategoryFilter, Level,
    };

    /// 自动删除报数判据：截止前计入、恰截止与之后
    /// 不计（负对照防 off-by-one 多删一份）。
    #[test]
    fn autodel_expired_count_boundary() {
        assert_eq!(expired_count([10, 99, 100, 101].into_iter(), 100), 2);
        assert_eq!(expired_count([100, 101].into_iter(), 100), 0);
        assert_eq!(expired_count([].into_iter(), 100), 0);
    }

    /// 跨源脱敏形判别锁（2026-12-30）：三字段全中才
    /// 判外部；负对照任一不中（有文件名/有 error 对
    /// 象/文案不同）按 app 错误照常 toast，不误吞。
    #[test]
    fn sanitized_external_classify() {
        assert!(is_sanitized_external_error("Script error.", "", false));
        assert!(!is_sanitized_external_error(
            "Script error.",
            "https://canopies-moment.pages.dev/plugin-host.js",
            false
        ));
        assert!(!is_sanitized_external_error("Script error.", "", true));
        assert!(!is_sanitized_external_error("Error: boom", "", false));
    }

    /// trace 档负对照（波次 2 Diag 分级）：T 标记行解析
    /// 为 Trace；全部/应用分类含流水行，警告分类只含
    /// warn+error、错误分类不含 warn——分类过滤不吞
    /// 决策链、也不把 warn 误升 error。
    #[test]
    fn trace_parse_and_filter() {
        assert_eq!(line_level("[01:02:03 T] SPLASH phase show"), Level::Trace);
        assert_eq!(line_level("[01:02:03] EDIT md apply"), Level::Info);
        assert_eq!(line_level("[01:02:03 W] DIAG cap"), Level::Warn);
        assert_eq!(line_level("[01:02:03 E] ERR boom"), Level::Error);
        let lines: Vec<String> = [
            "[01:02:03 T] SPLASH phase show",
            "[01:02:04] EDIT md apply",
            "[01:02:05 W] DIAG cap",
            "[01:02:06] ERR boom",
        ]
        .iter()
        .map(|s| s.to_string())
        .collect();
        assert_eq!(filter_lines_category(&lines, CategoryFilter::All).len(), 4);
        assert_eq!(filter_lines_category(&lines, CategoryFilter::App).len(), 4);
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::Extension).len(), 0);
        let warn = filter_lines_category(&lines, CategoryFilter::Warn);
        assert_eq!(warn.len(), 2);
        assert!(warn.iter().all(|l| !l.contains(" T]")));
        let err = filter_lines_category(&lines, CategoryFilter::Error);
        assert_eq!(err.len(), 1);
        assert!(err[0].contains("ERR boom"));
    }

    /// 来源分视图负对照（扩展融合 + 双端同表
    /// [352]）：扩展行只进扩展视图、应用行只进
    /// 应用视图，全部并集不丢行；行首族带应用
    /// src 仍归扩展，ops-rescue/正文内嵌 src=
    /// /无 src 存量行归应用不误入扩展。
    #[test]
    fn category_splits_app_extension() {
        let lines: Vec<String> = [
            "[01:02:03] EDIT md apply src=editor",
            "[01:02:04] PLUGIN apply ok src=plugin",
            "[01:02:05 W] QUEUE retry src=queue",
            "[01:02:06] BACKUP export ok",
            "[01:02:07] BRIDGE connect src=diag-view",
            "[01:02:08] OPS suite done src=ops",
            "[01:02:09] INTENT fetch src=intent",
            "[01:02:10] RELAY poll src=relay",
            "[01:02:11] RESCUE cache-clear src=ops-rescue",
            "[01:02:12] EDIT note src=bridge quoted src=editor",
            "[01:02:13] BRIDGEOPS tick",
            "[01:02:14] LIVE end src=liveops",
        ]
        .iter()
        .map(|s| s.to_string())
        .collect();
        let expect_ext = [
            false, true, true, false, true, true, true, true,
            false, false, true, true,
        ];
        for (line, want) in lines.iter().zip(expect_ext) {
            assert_eq!(line_is_extension(line), want, "{line}");
        }
        let app = filter_lines_category(&lines, CategoryFilter::App);
        let ext = filter_lines_category(&lines, CategoryFilter::Extension);
        assert_eq!(app.len(), 4);
        assert_eq!(ext.len(), 8);
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::All).len(), 12);
        // 警告分类含扩展 warn 行（QUEUE W），不含 info
        // 扩展行；错误分类为空（负对照：来源不冒充等级）。
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::Warn).len(), 1);
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::Error).len(), 0);
    }

    /// 当日摘要负对照：全部给四分类详情（数量+最近
    /// 新增时刻，警告含错误、应用+扩展=总量），选
    /// 分类只给该分类一行，空分类最近为 None 不造时
    /// 刻；旧双键迁移认来源优先于等级、info 回全部。
    #[test]
    fn category_summary_and_legacy_migration() {
        let lines: Vec<String> = [
            "[01:00:01] EDIT a src=editor",
            "[01:00:02] PLUGIN a src=plugin",
            "[01:00:03 W] EDIT slow src=editor",
            "[01:00:04] ERR boom",
            "[01:00:05] PLUGIN b src=plugin",
        ]
        .iter()
        .map(|s| s.to_string())
        .collect();
        let all = category_summaries(&lines, CategoryFilter::All);
        assert_eq!(all.len(), 4);
        let got: Vec<(CategoryFilter, usize, Option<&str>)> = all
            .iter()
            .map(|s| (s.category, s.count, s.latest.as_deref()))
            .collect();
        assert_eq!(got, vec![
            (CategoryFilter::App, 3, Some("01:00:04")),
            (CategoryFilter::Extension, 2, Some("01:00:05")),
            (CategoryFilter::Warn, 2, Some("01:00:04")),
            (CategoryFilter::Error, 1, Some("01:00:04")),
        ]);
        let one = category_summaries(&lines, CategoryFilter::Extension);
        assert_eq!(one.len(), 1);
        assert_eq!(one[0].count, 2);
        let empty = category_summaries(&lines[..1], CategoryFilter::Error);
        assert_eq!(empty.len(), 1);
        assert_eq!(empty[0].count, 0);
        assert_eq!(empty[0].latest, None);
        assert_eq!(
            CategoryFilter::from_legacy(Some("extension"), Some("warn")),
            CategoryFilter::Extension);
        assert_eq!(
            CategoryFilter::from_legacy(Some("all"), Some("error")),
            CategoryFilter::Error);
        assert_eq!(
            CategoryFilter::from_legacy(None, Some("info")),
            CategoryFilter::All);
        assert_eq!(CategoryFilter::from_key("ext"), CategoryFilter::Extension);
        assert_eq!(CategoryFilter::from_key("bogus"), CategoryFilter::All);
    }

    /// 分类表骨架负对照（分期二）：渲染序/key/
    /// title_key/判据全认 CATEGORY_TABLE，具名
    /// 值与表行同 id，摘要详情 = 表行去 All 判
    /// 据行；level 集认表（warn 含 error 不含
    /// info、error 只含 error），旧别名
    /// extension 落 ext 行不造新行。
    #[test]
    fn category_table_is_single_source() {
        use super::{CategoryKind, CATEGORY_TABLE};
        let ids: Vec<&str> =
            CategoryFilter::all().map(|c| c.key()).collect();
        assert_eq!(ids, ["all", "app", "ext", "warn", "error"]);
        assert_eq!(
            ids,
            CATEGORY_TABLE.iter().map(|r| r.id).collect::<Vec<_>>());
        for c in CategoryFilter::all() {
            assert_eq!(CategoryFilter::from_key(c.key()), c);
            assert!(c.title_key().starts_with("diag."));
        }
        assert_eq!(CategoryFilter::All.key(), "all");
        assert_eq!(CategoryFilter::App.key(), "app");
        assert_eq!(CategoryFilter::Extension.key(), "ext");
        assert_eq!(CategoryFilter::Warn.key(), "warn");
        assert_eq!(CategoryFilter::Error.key(), "error");
        assert_eq!(
            CategoryFilter::from_key("extension"),
            CategoryFilter::Extension);
        assert_eq!(CategoryFilter::Warn.kind(), CategoryKind::Levels);
        let lines: Vec<String> = [
            "[01:00:01] EDIT a src=editor",
            "[01:00:02 W] EDIT slow src=editor",
            "[01:00:03] ERR boom",
        ]
        .iter()
        .map(|s| s.to_string())
        .collect();
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::Warn).len(), 2);
        assert_eq!(
            filter_lines_category(&lines, CategoryFilter::Error).len(), 1);
        let detail: Vec<&str> = category_summaries(&lines, CategoryFilter::All)
            .iter()
            .map(|s| s.category.key())
            .collect();
        assert_eq!(detail, ["app", "ext", "warn", "error"]);
    }
}

fn storage() -> Option<web_sys::Storage> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
}

fn persist(lines: &[String]) {
    if let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    {
        if let Ok(json) = serde_json::to_string(&lines) {
            let _ = storage.set_item(KEY, &json);
        }
    }
}

// ── 节流合并落盘（批 10 T-F）──────────────────────────
// 旧实现 log 每行同步全量序列化 300 行环写 localStorage：
// 标题帧行是输入期最高频来源，主线程代价随行数线性涨。
// 改为欠账标记 + 1s 窗口合并：log 只置标记并挂一次定时
// 刷，窗口内后续行并入同一次全量写。内存环即时更新、不
// 丢行；落盘至多滞后 1s，pagehide 时兜底刷出（init 装），
// ERR 行走 flush_persist 立即刷（含欠账行）——跨会话持
// 久语义与键/环容量不变。
static PERSIST_OWED: AtomicBool = AtomicBool::new(false);

fn schedule_persist() {
    if PERSIST_OWED.swap(true, Ordering::SeqCst) {
        return; // 窗口内已挂，本行并入同一次写
    }
    if let Some(w) = web_sys::window() {
        let cb = wasm_bindgen::closure::Closure::once_into_js(flush_persist);
        let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
            cb.unchecked_ref(),
            1000,
        );
    }
}

/// 立即落盘（含节流窗口内的欠账行）；无欠账时不写。
pub fn flush_persist() {
    if !PERSIST_OWED.swap(false, Ordering::SeqCst) {
        return;
    }
    let lines = LINES.lock().unwrap();
    persist(&lines);
}

// ── 全局错误捕获（批 10 P-D8）────────────────────────
// window error / unhandledrejection 统一记 ERR 行：此前
// 未捕获异常在 Diag 里毫无踪迹，崩溃/白屏类问题只能靠猜。
// 只旁路记录、不干预——不调 preventDefault、不吞事件，
// 页面原有的错误表现行为不变。ERR 行立即落盘（含节流欠
// 账行）：错误常是崩溃前兆，等 1s 合并窗口可能永远等不
// 到。同文错误每会话只记一次（复用 log_once 的 seen 集，
// clear 后重置），防 rAF 循环抛错类场景刷屏 + 反复写盘。

/// ERR 行：记一行并立即落盘；同文每会话去重。
pub fn log_err(msg: &str) {
    log_err_full("RENDER", msg, msg, "", "");
}

/// 带失败 toast 投递的 ERR 行：全局错误监听在记录的同
/// 时把异常投进失败 toast（failtoast::notice_error，
/// 用户 2026-12-08 裁定去除原错误徽章浮点）——kind 为
/// RENDER/PROMISE，toast_msg 为呈现文案、loc/stack 只
/// 入 FAILTOAST 行 detail（与 Diag ERR 行文案分开，ERR
/// 行保留既有格式）。去重与 Diag 共用同一 seen 集：同
/// 文错误每会话只记一行、也只投一条（防刷屏）。
pub fn log_err_full(kind: &'static str, msg: &str, toast_msg: &str, loc: &str, stack: &str) {
    let fresh = seen()
        .lock()
        .unwrap()
        .insert(format!("err:{msg}"));
    if fresh {
        log("ERR", msg);
        flush_persist();
        crate::failtoast::notice_error(kind, toast_msg, loc, stack);
    }
}

/// 跨源脱敏错误形态判别（2026-12-30 真机「Script
/// error.」定因）：浏览器对跨源脚本（无 CORS）抛错
/// 只给 message="Script error."、filename 空、error
/// 对象缺席——本地 WebKit 注错对照实证五形态中唯
/// 跨源 <script> 呈此形（同源/eval/blob worker/拒
/// 绝皆带真文案与 loc）。生产包脚本清单逐件同源
/// （index 内联+module、plugin-*.js fetch+eval、
/// storage-worker 同源、天气 fetch 文本非 script
/// 标签），app 无跨源脚本可抛此形；此形即外部注入
/// 脚本（扩展/内容拦截/边缘注入）异常，非 app 本
/// 体。处置：只入 Diag 决策行带判别字段、不投用户
/// 面 toast（无可行动信息、压卡纯噪音）；其余错误
/// 照常 toast。判别三字段须全中，任一不中按 app
/// 错误处理（负对照见单测）。
pub fn is_sanitized_external_error(msg: &str, filename: &str, has_error: bool) -> bool {
    msg == "Script error." && filename.is_empty() && !has_error
}

/// 只入 Diag 不投 toast 的 ERR 行（外部脱敏形专用）：
/// 去重同 log_err_full，行带 src 分类供真机日志逐
/// 面读断点。
pub fn log_err_diag_only(msg: &str) {
    let fresh = seen()
        .lock()
        .unwrap()
        .insert(format!("err:{msg}"));
    if fresh {
        log("ERR", msg);
        flush_persist();
    }
}

fn js_str(obj: &wasm_bindgen::JsValue, key: &str) -> String {
    js_sys::Reflect::get(obj, &wasm_bindgen::JsValue::from_str(key))
        .ok()
        .and_then(|v| v.as_string())
        .unwrap_or_default()
}

fn trunc(s: &str, n: usize) -> String {
    if s.chars().count() > n {
        format!("{}…", s.chars().take(n).collect::<String>())
    } else {
        s.to_string()
    }
}

/// rejection reason 文本化：字符串直用；Error 取
/// name/message；其余 JSON 化兜底（循环结构失败再退回
/// Debug 摘要）。上限 300 字，防巨行撑爆环。
fn reason_text(v: &wasm_bindgen::JsValue) -> String {
    if let Some(s) = v.as_string() {
        return trunc(&s, 300);
    }
    let msg = js_str(v, "message");
    if !msg.is_empty() {
        let name = js_str(v, "name");
        return trunc(
            &(if name.is_empty() {
                msg
            } else {
                format!("{name}: {msg}")
            }),
            300,
        );
    }
    let json = js_sys::JSON::stringify(v)
        .ok()
        .and_then(|s| s.as_string());
    trunc(json.as_deref().unwrap_or("(unprintable reason)"), 300)
}

static HOOKS_INSTALLED: AtomicBool = AtomicBool::new(false);

/// 全局错误钩（init 调一次，幂等）：error / unhandled-
/// rejection 两路。资源加载类 error 事件无 message 字段，
/// 跳过不记（非 JS 异常、避免噪声行）。
fn install_error_hooks() {
    if HOOKS_INSTALLED.swap(true, Ordering::SeqCst) {
        return;
    }
    let Some(w) = web_sys::window() else { return };
    let on_error = wasm_bindgen::closure::Closure::wrap(Box::new(move |e: web_sys::Event| {
        let ev: &wasm_bindgen::JsValue = e.as_ref();
        let msg = js_str(ev, "message");
        if msg.is_empty() {
            return;
        }
        let file = js_str(ev, "filename");
        let mut s = format!("window.onerror {msg}");
        // toast detail 字段：loc = 文件名（去路径）:行
        // 号，stack = e.error 的堆栈。
        let mut loc = String::new();
        if !file.is_empty() {
            let line = js_sys::Reflect::get(ev, &wasm_bindgen::JsValue::from_str("lineno"))
                .ok()
                .and_then(|v| v.as_f64())
                .map(|n| n as i64)
                .unwrap_or(0);
            s.push_str(&format!(" @ {file}:{line}"));
            loc = format!(
                "{}:{}",
                file.rsplit('/').next().unwrap_or(&file),
                line
            );
        }
        let err_obj = js_sys::Reflect::get(ev, &wasm_bindgen::JsValue::from_str("error"))
            .unwrap_or(wasm_bindgen::JsValue::UNDEFINED);
        let has_error = !err_obj.is_null() && !err_obj.is_undefined();
        let stack = js_str(&err_obj, "stack");
        // 判别字段入行（分叉点决策行）：colno/has_error
        // 使真机日志能分清 app 异常与跨源脱敏形。
        let col = js_sys::Reflect::get(ev, &wasm_bindgen::JsValue::from_str("colno"))
            .ok()
            .and_then(|v| v.as_f64())
            .map(|n| n as i64)
            .unwrap_or(0);
        if is_sanitized_external_error(&msg, &file, has_error) {
            log_err_diag_only(&format!(
                "window.onerror {msg} col={col} has_error=0 file=empty \
                 class=sanitized-external src=window-error-external"
            ));
            return;
        }
        s.push_str(&format!(" col={col} has_error={} src=window-error", has_error as u8));
        log_err_full("RENDER", &trunc(&s, 300), &msg, &loc, &stack);
    }) as Box<dyn FnMut(web_sys::Event)>);
    let _ = w.add_event_listener_with_callback("error", on_error.as_ref().unchecked_ref());
    on_error.forget();
    let on_rej = wasm_bindgen::closure::Closure::wrap(Box::new(move |e: web_sys::Event| {
        let ev: &wasm_bindgen::JsValue = e.as_ref();
        if let Ok(reason) = js_sys::Reflect::get(ev, &wasm_bindgen::JsValue::from_str("reason")) {
            let text = reason_text(&reason);
            let stack = js_str(&reason, "stack");
            log_err_full(
                "PROMISE",
                &format!("unhandledrejection {text}"),
                &text,
                "",
                &stack,
            );
        }
    }) as Box<dyn FnMut(web_sys::Event)>);
    let _ = w.add_event_listener_with_callback(
        "unhandledrejection",
        on_rej.as_ref().unchecked_ref(),
    );
    on_rej.forget();
    // 桥错误回传口的收端（批 10 P-D8）：bridge.rs 的
    // __mnErr 以 mn-bridge-err 事件（detail.where/msg）
    // 回传桥内被捕获的异常，此处统一记 ERR 行。走事件而
    // 非桥 op 通道：op 的处理端在 editor.rs，本口收端自
    // 洽于 diag，不依赖编辑器消息循环存活。
    let on_bridge = wasm_bindgen::closure::Closure::wrap(Box::new(move |e: web_sys::Event| {
        let ev: &wasm_bindgen::JsValue = e.as_ref();
        let Ok(detail) = js_sys::Reflect::get(ev, &wasm_bindgen::JsValue::from_str("detail"))
        else {
            return;
        };
        let where_ = js_str(&detail, "where");
        let msg = js_str(&detail, "msg");
        if msg.is_empty() {
            return;
        }
        log_err(&trunc(
            &format!(
                "bridge {}: {msg}",
                if where_.is_empty() { "?" } else { &where_ }
            ),
            300,
        ));
    }) as Box<dyn FnMut(web_sys::Event)>);
    let _ = w.add_event_listener_with_callback(
        "mn-bridge-err",
        on_bridge.as_ref().unchecked_ref(),
    );
    on_bridge.forget();
}

/// 外壳 SW 更新提示的暂存事件读入（init 调一次）：条目
/// {e: shown|clicked|direct|activated|fallback, v: 新代 VERSION
/// 戳, t: HH:MM:SS}（direct=在线 __mnupd 直通导航、
/// activated=离线激活落定后普通重载、fallback=离线激
/// 活 6s 未落定停留本页，2026-12-27 连升定因决策
/// 行），
/// 逐条转 SWUPD 行（行文走 log() 与现行格式一致）。键无
/// 论解析成败都先清除，防坏值每次启动反复重试；应用异
/// 常未启动时事件留在键里不丢、下次启动补记。
fn drain_swupd_events() {
    let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    else {
        return;
    };
    let Ok(Some(json)) = storage.get_item(SWUPD_PENDING_KEY) else {
        return;
    };
    let _ = storage.remove_item(SWUPD_PENDING_KEY);
    let Ok(events) = serde_json::from_str::<Vec<serde_json::Value>>(&json) else {
        return;
    };
    for ev in &events {
        let what = match ev.get("e").and_then(|v| v.as_str()) {
            Some("shown") => "prompt shown",
            Some("clicked") => "update clicked",
            Some("direct") => "src=shell online direct-nav",
            Some("activated") => "src=shell offline activated-then-reload",
            Some("fallback") => "src=shell offline activation-timeout stay-alive",
            _ => continue,
        };
        let ver = ev.get("v").and_then(|v| v.as_str()).unwrap_or("");
        let at = ev.get("t").and_then(|v| v.as_str()).unwrap_or("");
        log("SWUPD", &format!("{what} ver={ver} at={at}"));
    }
}

/// 旧外壳开屏的遗留相位事件读入（init 调一次）：条目
/// {e: show|data|timeline|exit|end|skip|degraded, t:
/// performance.now() 毫秒, d/tl: exit 行的就绪/时间线
/// 对账时刻, r: skip/degraded 的原因}，逐条转 SPLASH 行
/// （与 splash.rs 现行直接记行同格）。开屏页化后本通道
/// 只折升级遗留、写者已退役（见 SPLASH_PENDING_KEY 注）。
/// 键无论解析成败都先清除，防坏值每次启动反复重试。
fn drain_splash_events() {
    let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    else {
        return;
    };
    let Ok(Some(json)) = storage.get_item(SPLASH_PENDING_KEY) else {
        return;
    };
    let _ = storage.remove_item(SPLASH_PENDING_KEY);
    let Ok(events) = serde_json::from_str::<Vec<serde_json::Value>>(&json) else {
        return;
    };
    for ev in &events {
        let at = ev.get("t").and_then(|v| v.as_i64()).unwrap_or(-1);
        match ev.get("e").and_then(|v| v.as_str()) {
            Some("show") => trace("SPLASH", &format!("phase show t={at}")),
            Some("data") => trace("SPLASH", &format!("phase data t={at}")),
            Some("timeline") => trace("SPLASH", &format!("phase timeline t={at}")),
            Some("exit") => {
                let d = ev.get("d").and_then(|v| v.as_i64()).unwrap_or(-1);
                let tl = ev.get("tl").and_then(|v| v.as_i64()).unwrap_or(-1);
                trace(
                    "SPLASH",
                    &format!("phase exit t={at} data={d} timeline={tl}"),
                );
            }
            Some("takeover") => {
                let claimed = ev.get("claimed").and_then(|v| v.as_i64()).unwrap_or(-1);
                trace(
                    "SPLASH",
                    &format!("phase takeover t={at} claimed={claimed}"),
                );
            }
            Some("end") => trace("SPLASH", &format!("phase end t={at}")),
            Some("skip") => {
                let r = ev.get("r").and_then(|v| v.as_str()).unwrap_or("");
                trace("SPLASH", &format!("phase skip t={at} reason={r}"));
            }
            Some("degraded") => {
                let r = ev.get("r").and_then(|v| v.as_str()).unwrap_or("");
                trace("SPLASH", &format!("phase degraded t={at} reason={r}"));
            }
            _ => continue,
        }
    }
}

/// 外壳救援层的日志读入（init 调一次）：条目 kind =
/// snapshot（每次加载的状态快照，只记元数据）/ export /
/// repair（面板动作）。纯快照只是导出备料，健康启动静默
/// 清除、不刷 Diag 环；含动作条目时逐条转 RESCUE 行，并
/// 给最新快照一行摘要作回执（救援后现场状态有据可查）。
/// 键无论解析成败都先清除，防坏值每次启动反复重试。
fn drain_rescue_log() {
    let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    else {
        return;
    };
    let Ok(Some(json)) = storage.get_item(RESCUE_LOG_KEY) else {
        return;
    };
    let _ = storage.remove_item(RESCUE_LOG_KEY);
    let Ok(entries) = serde_json::from_str::<Vec<serde_json::Value>>(&json) else {
        return;
    };
    fn kind_of<'a>(e: &'a serde_json::Value) -> &'a str {
        e.get("kind").and_then(|v| v.as_str()).unwrap_or("")
    }
    // backend/watchdog/panel 一并算动作（feat_web_diag_decision_coverage）：
    // 此前 has_action 只认 repair/export，backend 开关条目
    // 永不折入、且仅有 backend+快照时整表被静默清除——
    // 动作发生过却零痕（RS6 定案）。
    let has_action = entries.iter().any(|e| {
        matches!(
            kind_of(e),
            "repair" | "export" | "backend" | "watchdog" | "panel"
        )
    });
    if !has_action {
        return;
    }
    for e in &entries {
        let at = e.get("t").and_then(|v| v.as_str()).unwrap_or("");
        match kind_of(e) {
            "repair" => {
                // 修复结局入行：外壳自 2026-12-02 起在条目里
                // 带 outcome/sw/caches 三字段，行尾如实拼；
                // 旧条目无字段时保持原文。
                let outcome = e.get("outcome").and_then(|v| v.as_str());
                match outcome {
                    Some(o) => {
                        let sw = e.get("sw").and_then(|v| v.as_str()).unwrap_or("?");
                        let caches =
                            e.get("caches").and_then(|v| v.as_str()).unwrap_or("?");
                        log(
                            "RESCUE",
                            &format!(
                                "repair boot at={at} (sw unregistered, caches cleared) outcome={o} sw={sw} caches={caches} src=rescue"
                            ),
                        );
                    }
                    None => log(
                        "RESCUE",
                        &format!("repair boot at={at} (sw unregistered, caches cleared) src=rescue"),
                    ),
                }
            }
            "export" => log("RESCUE", &format!("diagnostics exported at={at}")),
            "backend" => {
                let v = e.get("v").and_then(|v| v.as_str()).unwrap_or("");
                log("RESCUE", &format!("backend switch at={at} v={v} src=rescue"));
            }
            "watchdog" => {
                let v = e.get("v").and_then(|v| v.as_str()).unwrap_or("");
                log("RESCUE", &format!("watchdog {v} at={at} src=rescue"));
            }
            "panel" => {
                let v = e.get("v").and_then(|v| v.as_str()).unwrap_or("");
                log("RESCUE", &format!("panel opened at={at} via={v} src=rescue"));
            }
            _ => {}
        }
    }
    if let Some(snap) = entries.iter().rev().find(|e| kind_of(e) == "snapshot") {
        let count = |k: &str| {
            snap.get(k)
                .and_then(|v| v.as_array())
                .map(|a| a.len())
                .unwrap_or(0)
        };
        let at = snap.get("t").and_then(|v| v.as_str()).unwrap_or("");
        let after = snap
            .get("afterRepair")
            .and_then(|v| v.as_bool())
            .unwrap_or(false);
        // SW 态与缓存代名入行（2026-12-23 启动慢判别）：
        // 此前只记计数，等待代/缓存代切换无从判读。
        let sw_states = snap
            .get("sw")
            .and_then(|v| v.as_array())
            .map(|arr| {
                arr.iter()
                    .filter_map(|s| s.get("state").and_then(|v| v.as_str()))
                    .collect::<Vec<_>>()
                    .join(",")
            })
            .unwrap_or_default();
        let cache_names = snap
            .get("caches")
            .and_then(|v| v.as_array())
            .map(|arr| {
                arr.iter()
                    .filter_map(|v| v.as_str())
                    .collect::<Vec<_>>()
                    .join(",")
            })
            .unwrap_or_default();
        log(
            "RESCUE",
            &format!(
                "snapshot at={at} sw={} sw_states=[{sw_states}] caches={} cache_names=[{cache_names}] idb={} ls={} afterRepair={after} src=rescue",
                count("sw"),
                count("caches"),
                count("idb"),
                count("ls")
            ),
        );
    }
}

/// 写启动进度标记（救援层看门狗两段判据，fix_web_e2e_
/// banner_slash_click）：init 段在 init 收尾即写——wasm
/// 已实例化、main 已走到 init，是「在推进」的证据，外壳
/// 据此把判死截止锚到 init 时刻而非页面解析时刻（慢网
/// wasm 11s 才到、应用健康却被 12s 固定截止误报救援条，
/// 2026-12-12 生产域端到端实报 + 本地慢启复现）；ready
/// 段由 init 后 2s 存活闭包写——闭包能被调到说明实例
/// 活到了这一刻，若此前 panic=abort，标记停在 init 段、
/// 外壳在 init 后 12s 仍出救援条，真死不被掩盖。
fn mark_boot_ok(stage: &str) {
    if let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    {
        let t = js_sys::Date::now() as i64;
        let _ = storage.set_item(BOOT_OK_KEY, &format!("{{\"t\":{t},\"s\":\"{stage}\"}}"));
    }
}

/// 启动时间线决策行（L1 启动面，2026-12-23 无痕冷启
/// 慢根治）：init 时刻回读 performance 资源计时，把
/// init 前段构成（导航→外壳→胶水→主 wasm 下载/流式
/// 编译）与 SW 控制态一次入 Diag——此前慢段全在 init
/// 之前、日志零构成，只能靠外推。字段：nav_ms=导航
/// 响应结束、glue_ms/wasm_ms=资源结束时刻（相对导航
/// 起点）、wasm_transfer=传输字节（重复下载时资源条
/// 目多条、取最大单条并记 wasm_entries 条数）、
/// sw=controller 态、init_ms=本行时刻。src=boot。
fn log_boot_timeline() {
    use wasm_bindgen::JsCast;
    let Some(window) = web_sys::window() else {
        return;
    };
    let perf = match js_sys::Reflect::get(&window, &wasm_bindgen::JsValue::from_str("performance")) {
        Ok(p) if !p.is_undefined() && !p.is_null() => p,
        _ => return,
    };
    let now = js_sys::Reflect::get(&perf, &wasm_bindgen::JsValue::from_str("now"))
        .ok()
        .and_then(|f| f.dyn_into::<js_sys::Function>().ok())
        .and_then(|f| f.call0(&perf).ok())
        .and_then(|v| v.as_f64())
        .unwrap_or(-1.0);
    let entries = |kind: &str| -> Vec<wasm_bindgen::JsValue> {
        let Ok(f) = js_sys::Reflect::get(
            &perf,
            &wasm_bindgen::JsValue::from_str("getEntriesByType"),
        ) else {
            return Vec::new();
        };
        let Ok(f) = f.dyn_into::<js_sys::Function>() else {
            return Vec::new();
        };
        let Ok(arr) = f.call1(&perf, &wasm_bindgen::JsValue::from_str(kind)) else {
            return Vec::new();
        };
        js_sys::Array::from(&arr).iter().collect()
    };
    let num = |e: &wasm_bindgen::JsValue, k: &str| -> f64 {
        js_sys::Reflect::get(e, &wasm_bindgen::JsValue::from_str(k))
            .ok()
            .and_then(|v| v.as_f64())
            .unwrap_or(-1.0)
    };
    let nav_entry = entries("navigation").into_iter().next();
    let nav_ms = nav_entry
        .as_ref()
        .map(|e| num(e, "responseEnd"))
        .unwrap_or(-1.0);
    let nav_ttfb_ms = nav_entry
        .as_ref()
        .map(|e| num(e, "responseStart"))
        .unwrap_or(-1.0);
    let mut glue_ms = -1.0f64;
    let mut wasm_ms = -1.0f64;
    let mut wasm_transfer = 0.0f64;
    let mut wasm_entries = 0usize;
    // wasm 段细拆（2026-12-23 真机无痕 wasm 段 43.5s：
    // 单路已生效但构成不明——排队/TTFB/吞吐/编译须分开
    // 判读）：fetch 起、请求发出、首字节、下载完四时刻
    // + 编码字节 + 协议，init_ms 与 wasm_ms 差即下载后
    // 编译/实例化尾段（流式编译重叠时应近零）。
    let mut wasm_fetch_ms = -1.0f64;
    let mut wasm_req_ms = -1.0f64;
    let mut wasm_ttfb_ms = -1.0f64;
    let mut wasm_encoded = 0.0f64;
    let mut wasm_proto = String::from("?");
    for e in entries("resource") {
        let name = js_sys::Reflect::get(&e, &wasm_bindgen::JsValue::from_str("name"))
            .ok()
            .and_then(|v| v.as_string())
            .unwrap_or_default();
        if name.contains("moment-web") && name.ends_with(".js") {
            glue_ms = glue_ms.max(num(&e, "responseEnd"));
        }
        if name.contains("moment-web") && name.ends_with("_bg.wasm") {
            wasm_entries += 1;
            if num(&e, "responseEnd") >= wasm_ms {
                wasm_ms = num(&e, "responseEnd");
                wasm_fetch_ms = num(&e, "fetchStart");
                wasm_req_ms = num(&e, "requestStart");
                wasm_ttfb_ms = num(&e, "responseStart");
                wasm_encoded = num(&e, "encodedBodySize");
                wasm_proto = js_sys::Reflect::get(
                    &e,
                    &wasm_bindgen::JsValue::from_str("nextHopProtocol"),
                )
                .ok()
                .and_then(|v| v.as_string())
                .unwrap_or_else(|| "?".to_string());
            }
            wasm_transfer = wasm_transfer.max(num(&e, "transferSize"));
        }
    }
    let sw_state = js_sys::Reflect::get(&window.navigator(), &wasm_bindgen::JsValue::from_str("serviceWorker"))
        .ok()
        .and_then(|sw| {
            js_sys::Reflect::get(&sw, &wasm_bindgen::JsValue::from_str("controller")).ok()
        })
        .map(|c| {
            if c.is_null() || c.is_undefined() {
                "none"
            } else {
                js_sys::Reflect::get(&c, &wasm_bindgen::JsValue::from_str("state"))
                    .ok()
                    .and_then(|v| v.as_string())
                    .map(|s| match s.as_str() {
                        "activated" => "activated",
                        "activating" => "activating",
                        "installed" => "installed",
                        "installing" => "installing",
                        _ => "other",
                    })
                    .unwrap_or("other")
            }
        })
        .unwrap_or("absent");
    log(
        "BOOT",
        &format!(
            "timeline nav_ms={nav_ms:.0} nav_ttfb_ms={nav_ttfb_ms:.0} glue_ms={glue_ms:.0} wasm_fetch_ms={wasm_fetch_ms:.0} wasm_req_ms={wasm_req_ms:.0} wasm_ttfb_ms={wasm_ttfb_ms:.0} wasm_ms={wasm_ms:.0} wasm_entries={wasm_entries} wasm_transfer={wasm_transfer:.0} wasm_encoded={wasm_encoded:.0} wasm_proto={wasm_proto} sw={sw_state} init_ms={now:.0} src=boot"
        ),
    );
}

/// 启动时从 localStorage 读回历史日志（main 里调一次）。
pub fn init() {
    if let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    {
        let mut init_notes: Vec<String> = Vec::new();
        if let Ok(Some(json)) = storage.get_item(KEY) {
            match serde_json::from_str::<Vec<String>>(&json) {
                Ok(saved) => {
                    let mut lines = LINES.lock().unwrap();
                    *lines = saved.into_iter().rev().take(CAP).rev().collect();
                }
                Err(_) => {
                    // 坏值丢弃记账（feat_web_diag_decision_coverage）：
                    // 此前整表静默丢弃，启动后日志凭空消失无因。
                    init_notes.push("init: stored log parse failed, discarded".to_string());
                }
            }
        }
        // 归档表读回（改版存储升级）：坏值当空表，不挡
        // 启动（归档只是历史留存，丢了不伤当天日志）。
        if let Ok(Some(json)) = storage.get_item(ARCHIVES_KEY) {
            match serde_json::from_str::<serde_json::Value>(&json) {
                Ok(serde_json::Value::Array(arr)) => {
                    *ARCHIVES.lock().unwrap() =
                        arr.iter().filter_map(DiagArchive::from_json).collect();
                }
                _ => {
                    init_notes.push("init: archives parse failed, discarded".to_string());
                }
            }
        }
        for note in init_notes {
            log("DIAG", &note);
        }
        // 归属日播种：有存量键用存量（随后 rotate 判定
        // 是否跨日冻结）；无键 = 改版前存量，缓冲整体
        // 视为当天日志（用户口径），以今日播种不冻结。
        match storage.get_item(DAY_KEY).ok().flatten() {
            Some(day) => *CUR_DAY.lock().unwrap() = day,
            None => {
                *CUR_DAY.lock().unwrap() = today_str();
                persist_day();
            }
        }
    }
    // 跨日冻结（上一日缓冲 → 归档 + archived 结果行，
    // 须在各 drain 之前：drain 行属今天、入新缓冲）。
    rotate_if_needed();
    // 自动删除（偏好开时每次启动清一遍过期归档）。
    if autodel_enabled() {
        purge_old_archives();
    }
    drain_swupd_events();
    drain_splash_events();
    drain_rescue_log();
    drain_panic_log();
    log_boot_timeline();
    // boot 进度标记两段（救援层看门狗）：init 段即时写
    // （推进证据、截止锚点），ready 段 init 后 2s 存活闭
    // 包写（与节流落盘同款 once 闭包 + set_timeout）。
    mark_boot_ok("init");
    if let Some(w) = web_sys::window() {
        let cb = wasm_bindgen::closure::Closure::once_into_js(|| mark_boot_ok("ready"));
        let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
            cb.unchecked_ref(),
            2000,
        );
    }
    // 节流落盘的兜底（批 10 T-F）：页面隐藏/卸载时把窗口
    // 内的欠账行刷出，刷新/切后台不丢最近 1s 的日志。
    if let Some(w) = web_sys::window() {
        let on_hide = wasm_bindgen::closure::Closure::wrap(Box::new(flush_persist)
            as Box<dyn FnMut()>);
        let _ = w.add_event_listener_with_callback(
            "pagehide",
            on_hide.as_ref().unchecked_ref(),
        );
        on_hide.forget();
    }
    install_error_hooks();
    install_scrolltrace();
}

// ── 等级维（2026-11-25 改版）────────────────────────
// 行格式兼容口径：info 行与旧格式逐字一致
// 「[HH:MM:SS] TAG msg」——全仓探针以 includes('TAG '
// + 正文前缀) 与 '] ERR ' 匹配既有行，此二式必须不失
// 效。warn/error（显式等级、非 ERR 通道）把等级标记
// 编进方括号内时刻之后：「[HH:MM:SS W] TAG msg」/
// 「[HH:MM:SS E] TAG msg」——'] TAG ' 子串与行首 '['
// 均不变，探针口径零影响。读侧分级（line_level）：
// 括号内 W/E 标记优先；无标记时 ERR/PANIC 两标签本身
// 即错误通道、归 error；其余（含全部旧存量行）归
// info（用户口径：无等级标记按 info 读）。
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Level {
    Trace,
    Info,
    Warn,
    Error,
}

fn format_line(level: Level, tag: &str, msg: &str) -> String {
    match level {
        Level::Trace => format!("[{} T] {} {}", clock(), tag, msg),
        Level::Info => format!("[{}] {} {}", clock(), tag, msg),
        Level::Warn => format!("[{} W] {} {}", clock(), tag, msg),
        Level::Error => format!("[{} E] {} {}", clock(), tag, msg),
    }
}

/// 一行的等级（显示过滤的判定出处，规则见上注）。
pub fn line_level(line: &str) -> Level {
    let Some(end) = line.find(']') else {
        return Level::Info;
    };
    let head = &line[..end];
    if head.ends_with(" T") {
        return Level::Trace;
    }
    if head.ends_with(" W") {
        return Level::Warn;
    }
    if head.ends_with(" E") {
        return Level::Error;
    }
    if let Some(rest) = line.get(end + 2..) {
        let tag = rest.split(' ').next().unwrap_or("");
        if tag == "ERR" || tag == "PANIC" {
            return Level::Error;
        }
    }
    Level::Info
}

/// 日志分类（用户 2026-12-27 四条之一；分期二骨
/// 架化）：旧等级行与来源胶囊双维收敛为单维五
/// 档——全部/应用/扩展/警告/错误，改声明表单
/// 源：每行 {id,title_key,判据类型,level 集}，
/// 与 iOS diagCategoryTable 同表同序（锁 [352]
/// 对账）；渲染/筛选/摘要全认表，新增分类只加
/// 表行（+五语文案）不改逻辑。判据类型：All 全
/// 量、App 非扩展面、Ext 扩展面、Levels 认
/// level 集（警告含 warn+error、错误只含
/// error）；只滤呈现，导出恒全量。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CategoryKind {
    All,
    App,
    Ext,
    Levels,
}

#[derive(Debug, PartialEq, Eq)]
pub struct CategoryRow {
    pub id: &'static str,
    pub title_key: &'static str,
    pub kind: CategoryKind,
    pub levels: &'static [Level],
}

pub const CATEGORY_TABLE: [CategoryRow; 5] = [
    CategoryRow {
        id: "all",
        title_key: "diag.level_all",
        kind: CategoryKind::All,
        levels: &[],
    },
    CategoryRow {
        id: "app",
        title_key: "diag.filter_app",
        kind: CategoryKind::App,
        levels: &[],
    },
    CategoryRow {
        id: "ext",
        title_key: "diag.filter_ext",
        kind: CategoryKind::Ext,
        levels: &[],
    },
    CategoryRow {
        id: "warn",
        title_key: "diag.level_warn",
        kind: CategoryKind::Levels,
        levels: &[Level::Warn, Level::Error],
    },
    CategoryRow {
        id: "error",
        title_key: "diag.level_error",
        kind: CategoryKind::Levels,
        levels: &[Level::Error],
    },
];

/// 分类值 = 表行引用：key/title_key/判据全认
/// 行；具名值只作入口面种子与旧键迁移落点，
/// 认表序下标（表序锁 [352] 对账）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct CategoryFilter {
    row: &'static CategoryRow,
}

#[allow(non_upper_case_globals)]
impl CategoryFilter {
    pub const All: CategoryFilter = CategoryFilter {
        row: &CATEGORY_TABLE[0],
    };
    pub const App: CategoryFilter = CategoryFilter {
        row: &CATEGORY_TABLE[1],
    };
    pub const Extension: CategoryFilter = CategoryFilter {
        row: &CATEGORY_TABLE[2],
    };
    pub const Warn: CategoryFilter = CategoryFilter {
        row: &CATEGORY_TABLE[3],
    };
    pub const Error: CategoryFilter = CategoryFilter {
        row: &CATEGORY_TABLE[4],
    };

    /// 全部分类认表序（渲染选项单源）。
    pub fn all() -> impl Iterator<Item = CategoryFilter> {
        CATEGORY_TABLE
            .iter()
            .map(|row| CategoryFilter { row })
    }

    pub fn key(self) -> &'static str {
        self.row.id
    }

    pub fn title_key(self) -> &'static str {
        self.row.title_key
    }

    pub fn kind(self) -> CategoryKind {
        self.row.kind
    }

    pub fn from_key(s: &str) -> CategoryFilter {
        // "extension" 为旧来源键别名，非表行 id。
        if s == "extension" {
            return CategoryFilter::Extension;
        }
        CATEGORY_TABLE
            .iter()
            .find(|r| r.id == s)
            .map(|row| CategoryFilter { row })
            .unwrap_or(CategoryFilter::All)
    }

    /// 旧双键迁移：来源已选应用/扩展时认来源（入口
    /// 预置面），否则认旧等级 warn/error，info/all/
    /// 缺失回全部（info 与全部同效全显）。
    fn from_legacy(source: Option<&str>, level: Option<&str>) -> CategoryFilter {
        match source {
            Some("app") => return CategoryFilter::App,
            Some("extension") => return CategoryFilter::Extension,
            _ => {}
        }
        match level {
            Some("warn") => CategoryFilter::Warn,
            Some("error") => CategoryFilter::Error,
            _ => CategoryFilter::All,
        }
    }
}

/// 当前日志分类偏好（每次现读，Diag 页与视窗页同
/// 值）；新键缺失时按旧双键迁移读，不写回（用户改
/// 选时才落新键）。
pub fn category_filter() -> CategoryFilter {
    let Some(s) = storage() else {
        return CategoryFilter::All;
    };
    if let Ok(Some(v)) = s.get_item(CATEGORY_KEY) {
        return CategoryFilter::from_key(&v);
    }
    let source = s.get_item(LEGACY_SOURCE_KEY).ok().flatten();
    let level = s.get_item(LEGACY_LEVEL_KEY).ok().flatten();
    CategoryFilter::from_legacy(source.as_deref(), level.as_deref())
}

/// 设日志分类：落偏好 + 记结果行（分类变更属用户
/// 动作，按硬规矩留痕）。
pub fn set_category_filter(f: CategoryFilter) {
    if let Some(s) = storage() {
        let _ = s.set_item(CATEGORY_KEY, f.key());
    }
    log("DIAG", &format!("category {} src=diag-view", f.key()));
}

/// 一行是否属某分类：筛选解释器只认表行判据
/// 类型与 level 集，新分类加行即生效。
pub fn line_in_category(line: &str, f: CategoryFilter) -> bool {
    match f.row.kind {
        CategoryKind::All => true,
        CategoryKind::App => !line_is_extension(line),
        CategoryKind::Ext => line_is_extension(line),
        CategoryKind::Levels => f.row.levels.contains(&line_level(line)),
    }
}

/// 按分类过滤出行列（原文不动，只影响呈现；Diag
/// 页预览与视窗页共用同一引擎）。
pub fn filter_lines_category(
    lines: &[String],
    f: CategoryFilter,
) -> Vec<String> {
    lines
        .iter()
        .filter(|l| line_in_category(l, f))
        .cloned()
        .collect()
}

/// 扩展来源判据（扩展融合 2026-12-27）：同一日志引
/// 擎分视图筛选应用/扩展，不双写不双存。判据表邻
/// 单源双端同值（iOS diagExt* 镜像，锁 [352] 对
/// 账）：行
/// 首族 BRIDGE/BRIDGEOPS/PLUGIN/OPS/QUEUE/INTENT
/// 优先（带应用 src 亦归扩展），否则末位 src= 认
/// bridge/plugin/queue/intent/relay 前缀或
/// ops/continued/liveops 精确值（ops-rescue 救援行
/// 归应用）；其余（含无 src 存量行）归应用。
pub const EXT_TAGS: [&str; 6] = [
    "BRIDGE", "BRIDGEOPS", "PLUGIN", "OPS", "QUEUE", "INTENT",
];
pub const EXT_SRC_PREFIXES: [&str; 5] = [
    "bridge", "plugin", "queue", "intent", "relay",
];
pub const EXT_SRC_EXACT: [&str; 3] = ["ops", "continued", "liveops"];

/// 一行是否扩展来源（判据见上注）。
pub fn line_is_extension(line: &str) -> bool {
    let Some(end) = line.find(']') else { return false };
    let rest = line.get(end + 2..).unwrap_or("");
    let tag = rest.split(' ').next().unwrap_or("");
    if EXT_TAGS.contains(&tag) {
        return true;
    }
    let Some(pos) = rest.rfind(" src=") else { return false };
    let src: String = rest[pos + 5..]
        .chars()
        .take_while(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .collect();
    EXT_SRC_PREFIXES.iter().any(|p| src.starts_with(p))
        || EXT_SRC_EXACT.contains(&src.as_str())
}

/// 当日摘要一分类详情：数量 + 最近新增时刻
/// （HH:MM:SS，无行 None 不造时刻）。
pub struct CategorySummary {
    pub category: CategoryFilter,
    pub count: usize,
    pub latest: Option<String>,
}

fn line_clock(line: &str) -> Option<String> {
    line.strip_prefix('[')
        .and_then(|r| r.split(']').next())
        .map(|h| h.trim_end_matches([' ', 'T', 'W', 'E']).to_string())
        .filter(|h| !h.is_empty())
}

/// 当日摘要按分类筛选（用户四条之三）：选 All 判
/// 据行显示其余表行详情（数量、最近新增，表
/// 序），选分类只显示该分类；计数认
/// line_in_category 同一判据（警告含错误、应用+
/// 扩展=总量），不另造分账口径。
pub fn category_summaries(
    lines: &[String],
    selected: CategoryFilter,
) -> Vec<CategorySummary> {
    let cats: Vec<CategoryFilter> = if selected.kind() == CategoryKind::All {
        CategoryFilter::all()
            .filter(|c| c.kind() != CategoryKind::All)
            .collect()
    } else {
        vec![selected]
    };
    cats.iter()
        .map(|&category| {
            let mut count = 0usize;
            let mut latest = None;
            for line in lines {
                if line_in_category(line, category) {
                    count += 1;
                    latest = line_clock(line).or(latest);
                }
            }
            CategorySummary { category, count, latest }
        })
        .collect()
}

/// 今日预览摘要（设置扩展组诊断行副标题）：最近一行
/// 时刻 + 等级名键；无行回 None（调用方显静态副标题）。
pub fn today_summary() -> Option<(String, &'static str)> {
    let all = lines();
    let last = all.last()?;
    let when = line_clock(last).unwrap_or_default();
    let level_key = match line_level(last) {
        Level::Error => "diag.level_error",
        Level::Warn => "diag.level_warn",
        _ => "diag.level_info",
    };
    Some((when, level_key))
}

fn persist_archives() {
    let arch = ARCHIVES.lock().unwrap();
    if let Some(s) = storage() {
        let arr: Vec<serde_json::Value> = arch.iter().map(DiagArchive::to_json).collect();
        if let Ok(json) = serde_json::to_string(&arr) {
            let _ = s.set_item(ARCHIVES_KEY, &json);
        }
    }
}

fn persist_day() {
    let day = CUR_DAY.lock().unwrap().clone();
    if let Some(s) = storage() {
        let _ = s.set_item(DAY_KEY, &day);
    }
}

/// 冻结一份归档并落盘；超上限丢最旧（丢弃在落盘后以
/// WARN 行留痕——归档静默消失会让「日志不见了」无从
/// 定位，属降级事件、归 warn）。
fn push_archive(a: DiagArchive) {
    let mut dropped: Option<String> = None;
    {
        let mut arch = ARCHIVES.lock().unwrap();
        arch.push(a);
        while arch.len() > MAX_ARCHIVES {
            dropped = Some(arch.remove(0).day);
        }
    }
    persist_archives();
    if let Some(day) = dropped {
        log_warn("DIAG", &format!("archive cap, dropped oldest day={day} src=diag"));
    }
}

/// 跨日轮转（每行写入前查一次，日期串比较、代价可
/// 忽略）：归属日与今日不同且缓冲非空 → 整份冻结为
/// 归档（冻结时刻 = 此刻）、缓冲清空、归属日推进，
/// 并在新缓冲首记 archived 结果行。缓冲为空只推进
/// 归属日、不产空归档。CUR_DAY 未播种（init 前的零
/// 星调用）时以今日播种、不冻结（存量视为当天）。
fn rotate_if_needed() {
    let today = today_str();
    let cur = CUR_DAY.lock().unwrap().clone();
    if cur.is_empty() {
        *CUR_DAY.lock().unwrap() = today;
        persist_day();
        return;
    }
    if cur == today {
        return;
    }
    let old: Vec<String> = {
        let mut lines = LINES.lock().unwrap();
        std::mem::take(&mut *lines)
    };
    *CUR_DAY.lock().unwrap() = today;
    persist_day();
    if old.is_empty() {
        return;
    }
    let n = old.len();
    push_archive(DiagArchive {
        at: now_ms(),
        day: cur.clone(),
        lines: old,
    });
    let note = format_line(Level::Info, "DIAG", &format!("archived {cur} lines={n}"));
    let mut lines = LINES.lock().unwrap();
    lines.push(note);
    drop(lines);
    schedule_persist();
}

fn push_line(line: String) {
    rotate_if_needed();
    let mut lines = LINES.lock().unwrap();
    lines.push(line);
    if lines.len() > CAP {
        // 超限丢行记账（feat_web_diag_decision_coverage）：
        // 此前 drain 静默丢最旧行，日志缺口读不出因；丢弃
        // 后在行尾补一条 WARN 记账行（补行本身再挤掉一行
        // 最旧，账面 dropped 含该行、总量恒 ≤ CAP）。
        let excess = lines.len() - CAP;
        lines.drain(..excess);
        lines.drain(..1);
        lines.push(format_line(
            Level::Warn,
            "DIAG",
            &format!("cap: dropped {} oldest lines", excess + 1),
        ));
    }
    drop(lines);
    schedule_persist();
}

pub fn log(tag: &str, msg: &str) {
    push_line(format_line(Level::Info, tag, msg));
}

/// WARN 行：降级/兜底/重试类事件（功能未失败但走了
/// 次优路径，后续筛选「警告」档即为看这一类）。error
/// 档不另设入口：全局错误走 log_err 的 ERR 通道、模
/// 块级失败同样归 ERR/PANIC 标签（line_level 按标签
/// 归 error），显式 E 标记只留给格式层（format_line）
/// 与读侧解析，不造无调用方的 API。
pub fn log_warn(tag: &str, msg: &str) {
    push_line(format_line(Level::Warn, tag, msg));
}

/// trace 档开关现值（默认关）：原子缓存 + 偏好播种，热
/// 路径只读原子、不碰 localStorage。Diag 页开关与桥远程
/// 开都经 set_trace_enabled 单点。
static TRACE_ON: AtomicBool = AtomicBool::new(false);
static TRACE_SEEDED: AtomicBool = AtomicBool::new(false);

pub fn trace_enabled() -> bool {
    if !TRACE_SEEDED.swap(true, Ordering::SeqCst) {
        let on = storage()
            .and_then(|s| s.get_item(TRACE_KEY).ok().flatten())
            .map(|v| v == "1")
            .unwrap_or(false);
        TRACE_ON.store(on, Ordering::SeqCst);
    }
    TRACE_ON.load(Ordering::SeqCst)
}

/// 设 trace 开关：落偏好 + 记决策行（开关变更本身常开
/// 留痕，关档后仍能读出流水为何缺席）。
pub fn set_trace_enabled(on: bool) {
    TRACE_SEEDED.store(true, Ordering::SeqCst);
    TRACE_ON.store(on, Ordering::SeqCst);
    if let Some(s) = storage() {
        let _ = s.set_item(TRACE_KEY, if on { "1" } else { "0" });
    }
    log("DIAG", &format!("trace {}", if on { "on" } else { "off" }));
}

/// trace 行：流水类记行专用（相位/呈现/开合/焦点/几何/
/// 量测）。开关关时零记行（不入环、不落盘）；决策点、
/// 否决/回落/失败一律走 log/log_warn/log_once 常开，
/// 不得迁入本档（Diag 决策链可读性不降，审计 §4.2.3）。
pub fn trace(tag: &str, msg: &str) {
    if trace_enabled() {
        push_line(format_line(Level::Trace, tag, msg));
    }
}

/// 同一 key 只记一次（渲染降级、附件缺失这类会反复触发的点）。
pub fn log_once(key: &str, tag: &str, msg: &str) {
    let fresh = seen().lock().unwrap().insert(key.to_string());
    if fresh {
        log(tag, msg);
    }
}

// ── 结果侧量测（2026-11-23 补齐，诊断覆盖红线）──────────
// 上面的 log 记的是派生/写入的「意图」；带区类问题定案需要
// DOM 实值——computed 颜色、变量实值、节点存亡、晚到写入。
// 以下量测一律 js_sys::eval 一次性批量脚本：同步直取、同任
// 务成行，不 spawn、不改任何现有行为与时序。脚本失败（无
// window 等）静默跳过，诊断不得反噬功能。

/// 同步批量 eval：脚本须以返回字符串的 IIFE 为形。
pub fn batch(script: &str) -> Option<String> {
    js_sys::eval(script).ok()?.as_string()
}

/// GEO 片段（POST 用口径，脚本内联展开）：临时探针元素
/// 实测 env(safe-area-inset-top)（与 SAFE 行同法）。
/// det/doc 两字段（fix_web_editor_scroll_bg_seam 补，红线
/// 9 背景层决策记行）：det = 编辑页整页包裹 .detail 的
/// 实高（不在编辑页为 -1）、doc = 文档总高——真机判读
/// 「整页高是否随滚动/工具栏伸缩而变」的一手量测：修复
/// 后 det/doc 在同一编辑会话内应恒定（.detail 已收敛
/// 100vh 稳定口径），若再随 vv 变化即病灶复活。
/// thm/erb 两字段（feat_web_scrolltrace_diag 补，过滚接缝
/// 二次定因 Diag 缺口，判据 diag_web_bg_seam_redux §六）：
/// thm = theme-color meta 当前 content（双 meta 按当前
/// scheme 取生效者、无则 (absent)）——验铬面值与根色同
/// 步（过滚画布填充若取铬面值、其当值须先有账）；erb =
/// #editor-root 下缘的文档坐标（offsetTop 链累加 +
/// offsetHeight，不在编辑页为 na）——与 doc 之差即文档
/// 底 body 条宽，供判读界面线落在 erb 处还是 doc 处。
const PROBE_JS: &str = r#"(() => {
  const de = document.documentElement, bd = document.body;
  const cs = getComputedStyle(de), bs = getComputedStyle(bd);
  const p = document.createElement('div');
  p.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;padding-top:env(safe-area-inset-top)';
  bd.appendChild(p); const sat = getComputedStyle(p).paddingTop; p.remove();
  const vv = window.visualViewport;
  const det = document.querySelector('.detail');
  const dt = document.documentElement.getAttribute('data-theme'); const dark = dt === 'dark' ? true : dt === 'light' ? false : (window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)').matches : false);
  let thm = '(absent)';
  document.querySelectorAll('meta[name="theme-color"]').forEach((m) => {
    const md = m.getAttribute('media') || '';
    if ((dark && md.indexOf('dark') >= 0) || (!dark && md.indexOf('light') >= 0)) {
      thm = m.getAttribute('content') || '(absent)';
    }
  });
  const er = document.getElementById('editor-root');
  let erb = 'na';
  if (er) {
    let y = 0, n = er;
    while (n) { y += n.offsetTop; n = n.offsetParent; }
    erb = String(y + er.offsetHeight);
  }
  const nc = s => s.replace(/\s/g, '');
  return 'html=' + nc(cs.backgroundColor) + ' body=' + nc(bs.backgroundColor)
    + ' var=' + (cs.getPropertyValue('--mn-root-bg').trim() || '(unset)')
    + ' rgb=' + (cs.getPropertyValue('--mn-root-rgb').trim() || '(unset)')
    + ' inl=' + (nc(de.style.backgroundColor) || '(unset)') + '/' + (nc(bd.style.backgroundColor) || '(unset)')
    + ' vv=' + (vv ? Math.round(vv.height) + '/' + Math.round(vv.offsetTop) : '-')
    + ' sy=' + Math.round(window.scrollY || 0) + ' sat=' + sat
    + ' det=' + (det ? det.offsetHeight : -1) + ' doc=' + de.scrollHeight
    + ' thm=' + thm + ' erb=' + erb;
})()"#;

/// 残留普查：交接/清理类节点的存亡计数 + body 直接子节点。
/// bbbg = #body-before-bg 在否——编辑器渐变改写装置移除后
/// 应恒 false，是其「恒不存在」的长期证据。leaving =
/// .page-leaving 计数——该层已随栈式快照交接整套退役
/// （2026-11-24 统一机制收敛），恒 0 为其「不复活」哨兵。
/// imgp = .img-
/// page 计数（图片页，2026-11-24 由浮层改独立页面）：卸
/// 载/提交点普查须能直接断言「图片页残留 = 0」。
const CENSUS_JS: &str = r#"(() => {
  const q = s => document.querySelectorAll(s).length;
  const kids = Array.from(document.body.children).map(e => e.tagName + (e.id ? '#' + e.id : '')).join(',');
  return 'stage=' + q('.editor-stage') + ' eroot=' + q('#editor-root') + ' leaving=' + q('.page-leaving')
    + ' imgp=' + q('.img-page')
    + ' bbbg=' + (!!document.getElementById('body-before-bg')) + ' kids=[' + kids + ']';
})()"#;

/// 延迟重采样：只取根色诸项（computed/变量/内联原值），
/// 抓提交后的晚到写入/回写。
const LATE_JS: &str = r#"(() => {
  const de = document.documentElement;
  const cs = getComputedStyle(de);
  return 'html=' + cs.backgroundColor.replace(/\s/g, '')
    + ' var=' + (cs.getPropertyValue('--mn-root-bg').trim() || '(unset)')
    + ' inl=' + (de.style.backgroundColor.replace(/\s/g, '') || '(unset)')
    + ' bbbg=' + (!!document.getElementById('body-before-bg'));
})()"#;

/// 根色 computed 实测一行（kind = POST 提交点 / ROOTSET 写后回读）。
pub fn log_probe(tag: &str, kind: &str) {
    if !trace_enabled() {
        return;
    }
    if let Some(s) = batch(PROBE_JS) {
        trace(tag, &format!("{kind} {s}"));
    }
}

/// 残留普查一行（tag 随打点处：APP 提交点 / EDIT 清理后）。
pub fn log_census(tag: &str) {
    if !trace_enabled() {
        return;
    }
    if let Some(s) = batch(CENSUS_JS) {
        trace(tag, &format!("CENSUS {s}"));
    }
}

/// 延迟重采样一行（提交闭包挂 300/1000/3000ms 三发）。
pub fn log_late(delay_ms: u32) {
    if !trace_enabled() {
        return;
    }
    if let Some(s) = batch(LATE_JS) {
        trace("APP", &format!("LATE {delay_ms} {s}"));
    }
}

/// 弹窗整屏层普查：computed position=fixed 且 rect 覆盖视口
/// 九成的层（tag#id.class@z 序）+ 弹窗/底表主节点的 rect 与
/// computed 背景。备份弹窗底部实心栏排查的第 0 步仪器（审
/// 计 audit_confirm_bottom_bar §6）：此前备份弹窗 open/close
/// 零 Diag、过渡点外的整屏层清单与开后根色回读全缺，本普
/// 查与 log_modal 的延迟重采样补齐这三处。
const MODAL_JS: &str = r#"(() => {
  const vw = window.innerWidth, vh = window.innerHeight;
  const nc = s => s.replace(/\s/g, '');
  const nm = e => e.tagName + (e.id ? '#' + e.id : '') + (typeof e.className === 'string' && e.className ? '.' + e.className.trim().split(/\s+/)[0] : '');
  const full = [];
  document.querySelectorAll('body *').forEach(e => {
    const cs = getComputedStyle(e);
    if (cs.position !== 'fixed') return;
    const r = e.getBoundingClientRect();
    if (r.width >= vw * 0.9 && r.height >= vh * 0.9) full.push(nm(e) + '@' + cs.zIndex);
  });
  const det = sel => {
    const e = document.querySelector(sel);
    if (!e) return sel + '=none';
    const r = e.getBoundingClientRect();
    return sel + '=' + Math.round(r.left) + ',' + Math.round(r.top) + ' ' + Math.round(r.width) + 'x' + Math.round(r.height)
      + ' bg=' + nc(getComputedStyle(e).backgroundColor);
  };
  return 'full=[' + full.join(',') + '] '
    + det('.backup-modal-scrim') + ' ' + det('.backup-modal') + ' '
    + det('.sheet-scrim') + ' ' + det('.bg-sheet') + ' '
    + det('.image-text-sheet-backdrop') + ' ' + det('.image-text-sheet');
})()"#;

/// 弹窗延迟重采样一行（LATE 同形态、标弹窗 tag）。
fn log_modal_late(tag: &str, delay_ms: u32) {
    if !trace_enabled() {
        return;
    }
    if let Some(s) = batch(LATE_JS) {
        trace("MODAL", &format!("{tag} LATE {delay_ms} {s}"));
    }
}

/// 弹窗一行（tag = backup/sheet-bg/sheet-media，phase =
/// open/close）：根色快照（PROBE 同字段：html/body computed、
/// 变量、内联、GEO）+ 整屏层普查同行。open 另挂 300/1000ms
/// 两发延迟重采样抓开后晚到变化；close 由调用方在元素摘除
/// 前调用，快照含尚在场的弹窗节点。
pub fn log_modal(tag: &str, phase: &str) {
    if !trace_enabled() {
        return;
    }
    let probe = batch(PROBE_JS);
    let layers = batch(MODAL_JS);
    if probe.is_some() || layers.is_some() {
        trace(
            "MODAL",
            &format!(
                "{tag} {phase} {} {}",
                probe.as_deref().unwrap_or(""),
                layers.as_deref().unwrap_or("")
            ),
        );
    }
    if phase == "open" {
        if let Some(w) = web_sys::window() {
            for delay in [300u32, 1000] {
                let t = tag.to_string();
                let late = wasm_bindgen::closure::Closure::once_into_js(move || {
                    log_modal_late(&t, delay)
                });
                let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
                    late.unchecked_ref(),
                    delay as i32,
                );
            }
        }
    }
}

// ── 过滚接缝滚动采样（feat_web_scrolltrace_diag，2026-12-05）──
// 背景：批六 §74 首诊（.detail 100dvh→100vh）上线后用户真
// 机两报接缝依旧，二次定因（docs/reports/diag_web_bg_seam_
// redux_20261205.md）坐实形态 = 只在底部 rubber-band 过滚
// 时出现、正常滚动无——既有 Diag 对过滚瞬间零采样（ROOTSET
// 只在根色写入点发射、det/doc 恒定与画布绘制不在同一量
// 面），本采样补此缺口：拉动全程 det/doc/vvh/vvot/ih 是否
// 真恒定，须有行可查，应用侧才可结案或回滚定因。
// 形态：init 装配一次（幂等）、全页在场（编辑页/设置子
// 页/首页同装，判读须跨页对照、行内 pg= 自带页面签名）；
// 事件源 = window scroll + visualViewport resize/scroll；
// 节流 = 前缘 100ms 直采 + 尾缘补采一发（过滚峰值不丢、
// 静止后不空转）；去重 = 采样串与上行逐字同则不记行；
// 上限 = 每页面段（pg 签名变化即新段）60 行，超出停记
// 并补一行 capped 记账（每段至多一行）。
// 性能口径：事件处理只做一次时刻比较，采样至多每 100ms
// 一次同步批量 eval（与 PROBE_JS 同量级、亚毫秒），记行
// 仅在值变化时发生——滚动热路径无布局写、无额外重排请
// 求（offsetHeight/scrollHeight 为读量测，与既有探针同级）。
const SCROLLTRACE_CAP: usize = 60;
const SCROLLTRACE_THROTTLE_MS: f64 = 100.0;

/// 采样脚本：返回「pg= sy= vvh= vvot= ov= ih= det= doc=」
/// 一行串（t= 由记行侧补 performance.now）。ov = 过滚标
/// 志（sy<0 或 sy+ih>doc+1 时 1）；pg = 页面签名（edit/
/// recycle/diag/imgpage/settings/home 粗分，够
/// 跨页对照与分段封顶）。
const SCROLLTRACE_JS: &str = r#"(() => {
  const de = document.documentElement;
  const vv = window.visualViewport;
  const det = document.querySelector('.detail');
  const sy = Math.round(window.scrollY || 0);
  const ih = window.innerHeight;
  const doc = de.scrollHeight;
  const ov = (sy < 0 || sy + ih > doc + 1) ? 1 : 0;
  let pg = 'home';
  if (det) pg = 'edit';
  else if (document.querySelector('.recycle-page')) pg = 'recycle';
  else if (document.querySelector('.diag-page')) pg = 'diag';
  else if (document.querySelector('.img-page')) pg = 'imgpage';
  else if (document.querySelector('.page-content')) pg = 'settings';
  return 'pg=' + pg + ' sy=' + sy
    + ' vvh=' + (vv ? Math.round(vv.height) : -1)
    + ' vvot=' + (vv ? Math.round(vv.offsetTop) : -1)
    + ' ov=' + ov + ' ih=' + ih
    + ' det=' + (det ? det.offsetHeight : -1) + ' doc=' + doc;
})()"#;

#[derive(Default)]
struct ScrollTraceState {
    /// 上一行采样串（去重比对；含 pg 前缀）。
    last_key: String,
    /// 当前页面段签名与段内已记行数（封顶分段）。
    page: String,
    count: usize,
    capped: bool,
    /// 节流账：上次采样时刻与尾缘补采是否已挂。
    last_sample_ms: f64,
    trailing_armed: bool,
}

fn scrolltrace_state() -> &'static Mutex<ScrollTraceState> {
    static ST: OnceLock<Mutex<ScrollTraceState>> = OnceLock::new();
    ST.get_or_init(|| Mutex::new(ScrollTraceState::default()))
}

fn perf_now_ms() -> f64 {
    web_sys::window()
        .and_then(|w| w.performance())
        .map(|p| p.now())
        .unwrap_or(0.0)
}

/// 采一发：值无变化不记行；页面段变化重置封顶计数；段
/// 内超 60 行停记并补 capped 记账行（每段一行）。
fn scrolltrace_sample() {
    if !trace_enabled() {
        return;
    }
    let Some(s) = batch(SCROLLTRACE_JS) else {
        return;
    };
    let mut emit: Option<String> = None;
    let mut emit_capped = false;
    {
        let mut st = scrolltrace_state().lock().unwrap();
        if s == st.last_key {
            return;
        }
        st.last_key = s.clone();
        let pg = s.split(' ').next().unwrap_or("").to_string();
        if pg != st.page {
            st.page = pg;
            st.count = 0;
            st.capped = false;
        }
        if st.count >= SCROLLTRACE_CAP {
            if !st.capped {
                st.capped = true;
                emit_capped = true;
            }
        } else {
            st.count += 1;
            emit = Some(s);
        }
    }
    if emit_capped {
        trace("APP", "SCROLLTRACE capped");
    }
    if let Some(s) = emit {
        let t = perf_now_ms() as i64;
        trace("APP", &format!("SCROLLTRACE t={t} {s}"));
    }
}

/// 事件入口（节流）：距上次采样 ≥100ms 直采；否则至多
/// 挂一发尾缘补采（到点重采最终态），保证过滚峰值与回
/// 弹终态不丢、又不在滚动中高频 eval。
fn scrolltrace_on_event() {
    if !trace_enabled() {
        return;
    }
    let now = perf_now_ms();
    let arm_delay: Option<i32> = {
        let mut st = scrolltrace_state().lock().unwrap();
        if now - st.last_sample_ms >= SCROLLTRACE_THROTTLE_MS {
            st.last_sample_ms = now;
            None
        } else if !st.trailing_armed {
            st.trailing_armed = true;
            Some((SCROLLTRACE_THROTTLE_MS - (now - st.last_sample_ms)).ceil() as i32)
        } else {
            return;
        }
    };
    match arm_delay {
        None => scrolltrace_sample(),
        Some(delay) => {
            if let Some(w) = web_sys::window() {
                let cb = wasm_bindgen::closure::Closure::once_into_js(move || {
                    {
                        let mut st = scrolltrace_state().lock().unwrap();
                        st.trailing_armed = false;
                        st.last_sample_ms = perf_now_ms();
                    }
                    scrolltrace_sample();
                });
                let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
                    cb.unchecked_ref(),
                    delay.max(0),
                );
            } else {
                scrolltrace_state().lock().unwrap().trailing_armed = false;
            }
        }
    }
}

static SCROLLTRACE_INSTALLED: AtomicBool = AtomicBool::new(false);

/// 滚动采样装配（init 调一次，幂等）：window scroll +
/// visualViewport resize/scroll 三源同入口；装配后先采
/// 一发静止基线行（判读的静止对照端）。
fn install_scrolltrace() {
    if SCROLLTRACE_INSTALLED.swap(true, Ordering::SeqCst) {
        return;
    }
    let Some(w) = web_sys::window() else { return };
    let on_event = wasm_bindgen::closure::Closure::wrap(Box::new(move |_: web_sys::Event| {
        scrolltrace_on_event();
    }) as Box<dyn FnMut(web_sys::Event)>);
    let cb: &js_sys::Function = on_event.as_ref().unchecked_ref();
    let _ = w.add_event_listener_with_callback("scroll", cb);
    if let Some(vv) = w.visual_viewport() {
        let target: web_sys::EventTarget = vv.unchecked_into();
        let _ = target.add_event_listener_with_callback("resize", cb);
        let _ = target.add_event_listener_with_callback("scroll", cb);
    }
    on_event.forget();
    scrolltrace_sample();
}

pub fn lines() -> Vec<String> {
    LINES.lock().unwrap().clone()
}

/// 归档表快照（存储序 = 冻结先后，旧→新；Diag 页显
/// 示时倒序为新→旧）。
pub fn archives() -> Vec<DiagArchive> {
    ARCHIVES.lock().unwrap().clone()
}

/// 自动删除偏好现值（默认关）。
pub fn autodel_enabled() -> bool {
    storage()
        .and_then(|s| s.get_item(AUTODEL_KEY).ok().flatten())
        .map(|v| v == "1")
        .unwrap_or(false)
}

/// 设自动删除偏好：落盘 + 记结果行；开启瞬间即清一
/// 遍过期归档（不等下次启动，用户开了就该立刻生效）。
pub fn set_autodel(on: bool) {
    if let Some(s) = storage() {
        let _ = s.set_item(AUTODEL_KEY, if on { "1" } else { "0" });
    }
    log("DIAG", &format!("autodel {}", if on { "on" } else { "off" }));
    if on {
        purge_old_archives();
    }
}

/// 开启自动删除将立即删除的过期归档份数（确认面
/// 报数与 purge 同判据单点：冻结时刻早于截止）。
pub fn autodel_expired_count() -> usize {
    let cutoff = now_ms() - AUTODEL_DAYS * 86_400_000;
    expired_count(
        ARCHIVES.lock().unwrap().iter().map(|a| a.at),
        cutoff,
    )
}

fn expired_count(ats: impl Iterator<Item = i64>, cutoff: i64) -> usize {
    ats.filter(|at| *at < cutoff).count()
}

/// 删除冻结时刻超过 AUTODEL_DAYS 天的归档；删了才记
/// 结果行（无可删不记，免每次启动刷一行空转记录）。
pub fn purge_old_archives() {
    let cutoff = now_ms() - AUTODEL_DAYS * 86_400_000;
    let n = {
        let mut arch = ARCHIVES.lock().unwrap();
        let before = arch.len();
        arch.retain(|a| a.at >= cutoff);
        before - arch.len()
    };
    if n > 0 {
        persist_archives();
        log("DIAG", &format!("autodel purged {n}"));
    }
}

// ── 视窗页导出（系统分享链）──────────────────────────
// 分享/下载链走 crate::share 单点（与附件打开同链）：
// 点击手势内同步构造 File → canShare 通过走系统分享，
// Promise 结局异步回记；API 缺失/canShare 不过 → 同步
// 降级 <a download>。导出内容 = 该份日志全量行（不按
// 等级门槛过滤——导出是取证动作，过滤只是呈现）。结
// 局一律记 DIAG export 结果行（ok/cancelled/err），
// 不静默。

pub fn export_log(stamp: &str, lines: &[String]) {
    let fname = format!("{stamp}.log");
    let body = lines.join("\n");
    let bytes = body.as_bytes();
    let Some(file) = crate::share::make_js_file(bytes, &fname, "text/plain") else {
        log("DIAG", &format!("export err {fname} file-construct"));
        return;
    };
    let size = bytes.len();
    let Some(window) = web_sys::window() else {
        log("DIAG", &format!("export err {fname} no-window"));
        return;
    };
    if let Some(promise) = crate::share::begin_share_file(&window.navigator(), &file, &fname) {
        let fname2 = fname.clone();
        dioxus::prelude::spawn(async move {
            match crate::share::share_outcome(promise).await {
                crate::share::ShareOutcome::Shared => {
                    log("DIAG", &format!("export ok {fname2} {size}B"))
                }
                crate::share::ShareOutcome::Cancelled => {
                    log("DIAG", &format!("export cancelled {fname2}"))
                }
                crate::share::ShareOutcome::Failed(en) => {
                    log("DIAG", &format!("export err {fname2} {en}"))
                }
            }
        });
        return;
    }
    // 下载兜底（share::download_blob 单点）。
    let delivered = crate::share::download_blob(file.unchecked_ref(), &fname);
    if delivered {
        log("DIAG", &format!("export ok {fname} {size}B (download)"));
    } else {
        log("DIAG", &format!("export err {fname} download-failed src=diag"));
    }
}

/// 导出全部日志（用户四条之二，Diag 页设置卡详细
/// 日志项下方）：归档旧→新逐段带冻结戳头 + 当天段，
/// 一文件走 export_log 同链；导出恒全量、不认分类
/// 筛选（取证口径，与原生 exportEverything 同语义，
/// 段头认日期戳不写死语种文案）。
pub fn export_all() {
    let arch = archives();
    let today = lines();
    log(
        "DIAG",
        &format!(
            "export-all archives={} today={} src=diag-view",
            arch.len(),
            today.len()
        ),
    );
    let mut out: Vec<String> = Vec::new();
    for a in &arch {
        out.push(format!("==== {} ====", stamp_of(a.at)));
        out.extend(a.lines.iter().cloned());
    }
    out.push(format!("==== {} ====", today_str()));
    out.extend(today);
    export_log(&format!("{}-diag", today_str()), &out);
}
