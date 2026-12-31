//! 设置与备份页（对齐原版 components/SettingsView.js、
//! BackupView.js 的文件分工）：设置页、备份页与导入/导出处理。

use dioxus::prelude::*;
use moment_core::{
    read_backup_zip_migrated_from, BackupFile, CountingSink, Timestamp,
};

// 应用权限声明表（分期二骨架化）：与 iOS
// PermItem.table 同表同序，独立应用权限页
// 只呈有浏览器真权限面的支持行（通知/
// 定位），平台无对应物行表内标注不假行。
// 表为设置面子模块（唯一消费方在本文件）。
#[path = "permissions.rs"]
pub(crate) mod permissions;

use crate::backup::BackupProvider;
use crate::diag;
use crate::i18n;
use crate::icons;
use crate::persist;

/// 原版文字大小映射（MynoteTokens.fontSizeMap）：小 14 / 中 16 /
/// 大 19（px），存 localStorage sj_fontsize（与原版同键）。
pub(crate) fn font_px(key: &str) -> &'static str {
    match key {
        "small" => "14px",
        "large" => "19px",
        _ => "16px",
    }
}

fn local_get(key: &str) -> Option<String> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| s.get_item(key).ok().flatten())
}

fn local_set(key: &str, val: &str) {
    if let Some(s) = web_sys::window().and_then(|w| w.local_storage().ok().flatten()) {
        let _ = s.set_item(key, val);
    }
}

/// 键盘高监听（设置审计批三）：指南搜索/锁定
/// PIN 在编辑器外，--mn-kb-h 无写者、软键盘
/// 覆盖底表与搜索结果。装 visualViewport 监听
/// 写同编辑器变量（core.js syncKbVar 同口径：
/// kb = innerHeight − vv 带底，iOS 设备面 kb≥120
/// 加附件栏预留 56），消费面 panels.css 指南
/// 底距/base.css 锁定遮罩上抬；卸载撤监听清
/// 变量。引用计数防指南与锁定门叠开互撤。
pub(crate) fn kb_watch(on: bool) {
    let js = if on {
        "window.__mnKbRefs = (window.__mnKbRefs || 0) + 1; \
         if (!window.__mnKbWatch && window.visualViewport) { \
           const vv = window.visualViewport; \
           const f = () => { const kb = Math.max(0, \
             innerHeight - (vv.height + vv.offsetTop)); \
             const ua = navigator.userAgent || ''; \
             const plat = navigator.platform || ''; \
             const ios = /iPhone|iPad|iPod/.test(ua + plat) \
               || (/Macintosh|MacIntel/.test(ua + plat) \
                 && (navigator.maxTouchPoints || 0) > 1); \
             const h = kb + (kb >= 120 && ios ? 56 : 0); \
             if (h > 0) document.documentElement.style \
               .setProperty('--mn-kb-h', h + 'px'); \
             else document.documentElement.style \
               .removeProperty('--mn-kb-h'); }; \
           f(); vv.addEventListener('resize', f); \
           vv.addEventListener('scroll', f); \
           window.__mnKbWatch = () => { \
             vv.removeEventListener('resize', f); \
             vv.removeEventListener('scroll', f); \
             document.documentElement.style \
               .removeProperty('--mn-kb-h'); \
             window.__mnKbWatch = null; }; } \
         dioxus.send(null);"
    } else {
        "window.__mnKbRefs = Math.max(0, \
           (window.__mnKbRefs || 0) - 1); \
         if (!window.__mnKbRefs && window.__mnKbWatch) \
           window.__mnKbWatch(); dioxus.send(null);"
    };
    spawn(async move {
        let mut eval = document::eval(js);
        let _ = eval.recv::<serde_json::Value>().await;
    });
}

/// 可点 div 行键盘激活判据（批三）：Enter/Space
/// 与点按同动作，Space 防页面滚动。设置族各
/// role=button 行共用单点。
pub(crate) fn is_activate_key(e: &Event<KeyboardData>) -> bool {
    matches!(e.key(), Key::Enter)
        || e.key() == Key::Character(" ".to_string())
}

/// 页面过渡时长（原版 getPageTransitionMs 口径）：reduced-
/// motion 为 0；编辑器为 320（出场字面 280ms + 原版 +40
/// 余量，与 editor.js handleClose 的等待同值）；其余页读根
/// 元素 --motion-page-transition 计算值、缺失/异常回落 280。
/// 同步直读（web_sys），供 App 统一交接的提交计时复用
/// ——关闭走 Nav::go_back：本页本体以 closing 在流内出
/// 场、提交与卸载归 App 状态机（Nav），组件不自管延时。
pub(crate) fn page_transition_ms(editor: bool) -> u32 {
    let Some(w) = web_sys::window() else {
        return if editor { 320 } else { 280 };
    };
    let reduced = w
        .match_media("(prefers-reduced-motion: reduce)")
        .ok()
        .flatten()
        .map(|m| m.matches())
        .unwrap_or(false);
    if reduced {
        return 0;
    }
    if editor {
        return 320;
    }
    let var_ms = (|| {
        let el = w.document()?.document_element()?;
        let style = w.get_computed_style(&el).ok()??;
        let raw = style.get_property_value("--motion-page-transition").ok()?;
        raw.trim()
            .trim_end_matches("ms")
            .trim()
            .parse::<f64>()
            .ok()
    })();
    match var_ms {
        Some(v) if v.is_finite() && v >= 0.0 => v.round() as u32,
        _ => 280,
    }
}

/// 全局 toast（备份页专用；原版 BackupView.showStatus
/// 口径，审计 G1/G2/G3 根治。编辑页成功提示共用此形
/// 态，失败走 failtoast 通道）：类型由调用点显式给出——success 3s、
/// error 6s、info 6s 后自动消失并卸载 DOM（原版 info 类是
/// 进行中提示、无自动消失，靠下一条状态覆盖；此处给 info
/// 同设 6s 上限属有意调优，避免待定类提示永久驻留）。
/// 每次 show 自增 seq 并以 seq 作渲染 key：同文案重复触发
/// 也会重挂、入场动画重启，不再「第二次起不可见」；计时器
/// 回调按 seq 校验，旧计时器不会误关后来的 toast。
#[derive(Clone, Copy)]
pub(crate) struct Toast {
    pub(crate) msg: Signal<String>,
    pub(crate) seq: Signal<u64>,
    pub(crate) kind: Signal<&'static str>,
    /// Diag 标签（备份页 BACKUP / 编辑页 EDIT），show 时记一行。
    pub(crate) tag: &'static str,
}

/// 让出一帧（线 BP）：进行中条落帧后再进生成
/// 段——同步快段（无附件小笔记）与 show_progress
/// 同批会使进行中态无帧可落、用户仍看不到提示。
pub(crate) async fn yield_frame() {
    let mut eval = document::eval(
        "setTimeout(() => dioxus.send(null), 30);",
    );
    let _ = eval.recv::<serde_json::Value>().await;
}

impl Toast {
    /// 进行中态（线 BP 导出可视化进度）：info 形
    /// （spinner）不设自动消失——长任务真进行中、
    /// 不假进度，由完成态 show(success) 或失败
    /// 路径 dismiss()+failtoast 顶替；seq 自增使
    /// 旧计时器同值校验失效、不误关本条。Diag
    /// 记 toast progress 行（探针认序）。
    pub(crate) fn show_progress(self, text: String) {
        let mut seq = self.seq;
        let n = seq() + 1;
        seq.set(n);
        let mut kind_sig = self.kind;
        kind_sig.set("info");
        let mut msg = self.msg;
        msg.set(text);
        // 决策行走 log（info 常开、落持久缓冲供
        // 探针与真机对账认序；trace 不落缓冲）。
        diag::log(self.tag, &format!("toast progress #{n} src=export"));
    }

    /// 收起当前条（失败路径先收进行中条、再由
    /// failtoast 呈现失败，避免双条叠显）。
    pub(crate) fn dismiss(self) {
        let mut msg = self.msg;
        if !msg.peek().is_empty() {
            diag::log(self.tag, "toast dismiss src=export");
            msg.set(String::new());
        }
    }

    pub(crate) fn show(self, kind: &'static str, text: String) {
        let mut seq = self.seq;
        let n = seq() + 1;
        seq.set(n);
        let mut kind_sig = self.kind;
        kind_sig.set(kind);
        let mut msg = self.msg;
        msg.set(text);
        diag::trace(self.tag, &format!("toast {kind} #{n}"));
        let ms: u32 = if kind == "success" { 3000 } else { 6000 };
        spawn(async move {
            let mut eval = document::eval(&format!(
                "setTimeout(() => dioxus.send(null), {ms});"
            ));
            let _ = eval.recv::<serde_json::Value>().await;
            if seq() == n {
                msg.set(String::new());
            } else {
                // 计时弃置记行（feat_web_diag_decision_coverage）：
                // 旧 toast 计时到时发现 seq 已被新 toast 顶替、
                // 不误关，此前静默。
                diag::trace(self.tag, &format!("toast dismiss discarded #{n} (superseded)"));
            }
        });
    }
}

/// 备份操作历史（原版 BackupView 的「最近操作」，本地保存）。
/// 条目带 detail（原版 addHistoryEntry 的 detail：导出/恢复成功
/// 时为文件名，失败时为空），成功与失败都记（审计 S5）。
/// 注：历史键与原版 `memos_backup_history` 不互通一项只评估
/// 不迁移——两版部署在不同 origin，localStorage 本就不共享，
/// 且条目 schema 不同（原版 {type,status,message,detail,
/// timestamp}），强行迁移无实际收益。
/// 备份新鲜度决策核（P-U8，纯函数可单测）：输入最近一次
/// 成功导出的时刻、全部备忘的最近编辑时刻与现在，输出距
/// 今天数与是否警示。警示口径（proposals U8）：距上次成功
/// 导出 >7 天**且**期间有编辑——只旧不新（无编辑）不扰民，
/// 只新不久（≤7 天）不提醒。
pub(crate) fn freshness_state(
    last_export_ms: Option<i64>,
    latest_edit_ms: Option<i64>,
    now_ms: i64,
) -> (Option<i64>, bool) {
    let Some(last) = last_export_ms else {
        return (None, false);
    };
    let days = (now_ms - last).max(0) / 86_400_000;
    let edited_since = latest_edit_ms.map(|e| e > last).unwrap_or(false);
    (Some(days), days > 7 && edited_since)
}

/// 新鲜度呈现组装（设置行副文案 + 备份页横幅共用）：最近
/// 成功导出取 history 首条 type=export && ok（history 新
/// 在前）；从未成功导出 → 「尚未」文案、无警示。
pub(crate) struct BackupFreshness {
    pub label: String,
    pub stale: bool,
}

pub(crate) fn backup_freshness(data: &BackupFile) -> BackupFreshness {
    let history: Vec<serde_json::Value> = local_get("moment_backup_history")
        .and_then(|raw| serde_json::from_str(&raw).ok())
        .unwrap_or_default();
    let last_iso = history
        .iter()
        .find(|h| {
            h.get("type").and_then(|v| v.as_str()) == Some("export")
                && h.get("ok").and_then(|v| v.as_bool()) == Some(true)
        })
        .and_then(|h| h.get("at").and_then(|v| v.as_str()))
        .map(|s| s.to_string());
    let last_ms = last_iso.as_deref().map(|iso| {
        js_sys::Date::new(&wasm_bindgen::JsValue::from_str(iso)).get_time() as i64
    });
    let latest_edit_ms = data
        .memos
        .iter()
        .filter(|m| !crate::list::is_pending_deleted(m))
        .filter_map(|m| m.updated_at.to_millis())
        .max();
    let now_ms = js_sys::Date::now() as i64;
    let (days, stale) = freshness_state(last_ms, latest_edit_ms, now_ms);
    let label = match (&last_iso, days) {
        (Some(iso), Some(d)) => {
            let mut s = i18n::tf(
                "settings.backup_fresh",
                &[("when", &format_last_backup(iso))],
            );
            // 今天/昨天已在 format_last_backup 文案内，≥2 天
            // 再补距今天数（U8「时间/距今天数」双呈现）。
            if d >= 2 {
                s.push_str(" · ");
                s.push_str(&i18n::tf(
                    "settings.backup_days_ago",
                    &[("n", &d.to_string())],
                ));
            }
            s
        }
        _ => i18n::t("settings.backup_never"),
    };
    BackupFreshness { label, stale }
}

fn push_history(kind: &str, ok: bool, title: &str, detail: &str) {
    let raw = local_get("moment_backup_history").unwrap_or_else(|| "[]".to_string());
    let mut arr: Vec<serde_json::Value> =
        serde_json::from_str(&raw).unwrap_or_default();
    arr.insert(
        0,
        serde_json::json!({
            "type": kind,
            "ok": ok,
            "title": title,
            "detail": detail,
            "at": crate::timeutil::now_iso(),
        }),
    );
    arr.truncate(20);
    if let Ok(s) = serde_json::to_string(&arr) {
        local_set("moment_backup_history", &s);
    }
    diag::log("BACKUP", &format!("history {kind} ok={ok} {title}"));
}

/// 设置页（2026-12-27 十二条重构，用户裁定与 iOS 同值）：
/// 无分组标题标签、无副标题描述，只保留卡片状态文本
/// （标题标签只用于二级子页）。四卡：界面视觉+语言 /
/// 扩展+应用权限（应用权限入口行在扩展项下方、行尾
/// 摘要认支持行真状态计数，点入独立权限页）/ 数据 /
/// 指南+版本号+联系。编辑分组卡片去除（双栏开关只在
/// 编辑页更多菜单、窄屏隐藏，设置不重复放，功能不
/// 丢）；诊断日志入口去除（诊断页本体保留，扩展面板
/// 记录面承接调用记录）；AI 四层授权只在扩展面板
/// 2×2 格。Web 无照片/相机等系统权限面，权限页不
/// 假行（与 iOS 差异登记）。
/// 浏览器通知权限现值：granted/denied/default/
/// unavailable（无 Notification API 如实标注）。
fn notification_permission() -> String {
    js_sys::eval(
        "(()=>{try{return ('Notification' in window)?Notification.permission:'unavailable'}catch(e){return 'unavailable'}})()",
    )
    .ok()
    .and_then(|v| v.as_string())
    .unwrap_or_else(|| "unavailable".to_string())
}

/// 权限状态显示名（通知/定位共用单点）。
fn perm_state_label(state: &str) -> String {
    i18n::t(match state {
        "granted" => "perm.status_on",
        "denied" => "perm.status_off_word",
        "unavailable" => "perm.status_unavailable_word",
        // 定位异步现读未回显检查中，不闪未请求。
        "unknown" => "perm.status_checking",
        _ => "perm.status_not_requested",
    })
}

/// 权限摘要句单点（设置根页应用权限行状态与
/// 权限页摘要 hero 共用，iOS permSummary/
/// summaryCard 同口径）：计数认
/// permissions::summary_counts 支持行集，
/// 有拒绝换 denied 句。
fn perm_summary_text<'a>(
    states: impl Iterator<Item = &'a str>,
) -> String {
    let (ok, total, denied) =
        permissions::summary_counts(states);
    if total == 0 {
        // 全部真值未回（unknown 不入分母）：
        // 摘要显检查中，不造 0/0 假计数。
        return i18n::t("perm.status_checking");
    }
    if denied > 0 {
        i18n::tf(
            "perm.summary_denied",
            &[
                ("ok", &ok.to_string()),
                ("total", &total.to_string()),
                ("denied", &denied.to_string()),
            ],
        )
    } else {
        i18n::tf(
            "perm.summary_ok",
            &[
                ("ok", &ok.to_string()),
                ("total", &total.to_string()),
            ],
        )
    }
}

/// 支持行真状态单点（设置根页摘要与权限页
/// 共用）：通知认 Notification.permission
/// 同步现读；定位认 permissions.query 异步
/// 现读（无 API 回 unavailable 如实呈现）。
/// 返回 (通知, 定位) 信号，表序同
/// supported_rows。
fn use_perm_states() -> (Signal<String>, Signal<String>) {
    let notif_state = use_signal(notification_permission);
    let mut geo_state = use_signal(|| "unknown".to_string());
    use_hook(move || {
        spawn(async move {
            let mut eval = document::eval(
                "(async()=>{try{const r=await navigator.permissions.query({name:'geolocation'});dioxus.send(r.state)}catch(e){dioxus.send('unavailable')}})()",
            );
            if let Ok(v) = eval.recv::<String>().await {
                geo_state.set(v);
            }
        });
    });
    (notif_state, geo_state)
}

/// 设置子页行骨架声明表 settingsRows（骨架分期四，
/// skeletonVersion=1，与 iOS SettingsSkeleton 同键
/// 同序，锁 [391] 对账）：设置根页及全部子页卡序/
/// 行序/行型/标题键/图标/分类色/状态源/平台适用
/// 全认本表，渲染按表迭代、宿主只供状态真值与动
/// 作分发；增行/改序只改表行。未知行键跳过并留
/// Diag 决策行 src=skeleton。平台差异行以
/// platform 标明（无对应物不假行）。
pub(crate) struct SettingsRowDecl {
    pub section: &'static str,
    pub page: &'static str,
    pub column: &'static str,
    pub key: &'static str,
    pub kind: &'static str,
    pub title_key: &'static str,
    pub meta_key: &'static str,
    pub icon: &'static str,
    pub tone: &'static str,
    pub status: &'static str,
    pub platform: &'static str,
}
const fn srow(section: &'static str, page: &'static str, column: &'static str,
    key: &'static str, kind: &'static str, title_key: &'static str,
    icon: &'static str, tone: &'static str, status: &'static str,
    platform: &'static str) -> SettingsRowDecl {
    SettingsRowDecl { section, page, column, key, kind, title_key,
        meta_key: "", icon, tone, status, platform }
}
pub(crate) const SETTINGS_SKELETON_VERSION: u32 = 1;
pub(crate) const SETTINGS_ROWS: &[SettingsRowDecl] = &[
    srow("visual","root","left","visual","nav","settings.visual","eye","create","background","both"),
    srow("visual","root","left","language","nav","settings.language","globe","connect","language","both"),
    srow("extensions","root","left","extensions","nav","settings.extensions","hub","connect","bridge","both"),
    srow("extensions","root","left","appPermissions","nav","perm.app_title","shield","data","permSummary","both"),
    srow("data","root","right","backup","nav","settings.backup","export","data","backupFresh","both"),
    srow("data","root","right","recycle","nav","recycle.title","del","diag","recycleMeta","both"),
    srow("data","root","right","lockManage","nav","lock.manage_title","lock","safe","lockStatus","web"),
    srow("data","root","right","storage","status","settings.storage_usage","attach","warn","storage","both"),
    srow("other","root","right","guide","nav","guide.title","book","create","guideTopics","both"),
    srow("other","root","right","version","version","settings.version","info","diag","version","both"),
    srow("other","root","right","contact","contact","settings.contact","mail","connect","none","both"),
    srow("visualBackground","visual","left","background","segmented","settings.background","eye","create","background","both"),
    srow("visualText","visual","right","textSize","textSize","settings.font_size","","connect","none","both"),
    srow("languageList","language","single","followSystem","choice","lang.follow_system","globe","connect","none","ios"),
    srow("languageList","language","single","languageChoices","choiceList","lang.title","","connect","none","both"),
    srow("backupStatus","backup","left","backupHero","hero","settings.backup","","data","backupFresh","both"),
    SettingsRowDecl { section: "backupActions", page: "backup", column: "left",
        key: "export", kind: "action", title_key: "backup.export_title",
        meta_key: "backup.export_desc", icon: "export", tone: "data",
        status: "none", platform: "both" },
    SettingsRowDecl { section: "backupActions", page: "backup", column: "left",
        key: "import", kind: "action", title_key: "backup.import_title",
        meta_key: "backup.import_desc", icon: "import", tone: "data",
        status: "none", platform: "both" },
    SettingsRowDecl { section: "backupActions", page: "backup", column: "left",
        key: "mdImport", kind: "action", title_key: "backup.md_import_title",
        meta_key: "backup.md_import_desc", icon: "attach", tone: "data",
        status: "none", platform: "both" },
    srow("backupHistory","backup","right","history","history","backup.history","","connect","none","both"),
    srow("recycleMain","recycle","single","autopurge","autopurge","recycle.autopurge","","connect","none","both"),
    srow("recycleMain","recycle","single","recycleList","list","recycle.title","","diag","none","both"),
];
/// 本平台适用行（表序不变，ios 专属行不入 Web 渲染）。
pub(crate) fn settings_rows(page: &str, section: &str)
    -> Vec<&'static SettingsRowDecl> {
    SETTINGS_ROWS.iter().filter(|r| {
        r.page == page && r.section == section && r.platform != "ios"
    }).collect()
}
/// 段序（表内首次出现序去重）。
pub(crate) fn settings_sections(page: &str) -> Vec<&'static str> {
    let mut out: Vec<&'static str> = Vec::new();
    for r in SETTINGS_ROWS.iter().filter(|r| r.page == page) {
        if !out.contains(&r.section) { out.push(r.section); }
    }
    out
}
pub(crate) fn settings_tone_color(tone: &str) -> &'static str {
    match tone {
        "create" => "var(--icon-create)",
        "data" => "var(--icon-data)",
        "diag" => "var(--icon-diag)",
        "warn" => "var(--icon-warn)",
        "safe" => "var(--icon-safe)",
        "plugin" => "var(--icon-plugin)",
        "weather" => "var(--icon-weather)",
        "danger" => "var(--icon-danger)",
        _ => "var(--icon-connect)",
    }
}
pub(crate) fn settings_note_unknown(key: &str, page: &str) {
    diag::log_once(
        &format!("skeleton-unknown-settings-{page}-{key}"),
        "SKELETON",
        &format!("unknown_section key={key} surface=settings-{page} version={SETTINGS_SKELETON_VERSION} src=skeleton"),
    );
}

/// 设置行前导正式符号（无框分类色，槽宽认令牌）。
#[component]
fn SetRowIcon(name: &'static str, color: &'static str) -> Element {
    rsx! {
        span { class: "set-row-icon", style: "color:{color};", aria_hidden: "true",
            dangerous_inner_html: "{icons::svg_markup(name, 22, \"2.2\", \"currentColor\")}" }
    }
}

#[component]
pub(crate) fn SettingsView(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    font_size: Signal<String>,
    /// 离页态（Nav::go_back 出场窗口）：为 true 时本实例
    /// 正在出场——内容层挂 slideOut、本页仍为当前页，提
    /// 交与卸载归 App 状态机（页面状态提交前不变）。
    closing: bool,
    on_back: EventHandler<()>,
    on_backup: EventHandler<()>,
    on_recycle: EventHandler<()>,
    on_language: EventHandler<()>,
    on_visual: EventHandler<()>,
    on_guide: EventHandler<()>,
    on_permissions: EventHandler<()>,
) -> Element {
    let cur_lang_native = i18n::LANGS
        .iter()
        .find(|l| l.code == i18n::current())
        .map(|l| l.native)
        .unwrap_or("");
    // 界面视觉行状态文本：背景色现值 + 文字大小现值
    // （单源 theme_pref / font_size 信号，改值在二级页）。
    let visual_sub = format!(
        "{} · {}",
        i18n::t(match crate::theme_pref() {
            "light" => "settings.theme_light",
            "dark" => "settings.theme_dark",
            _ => "settings.theme_system",
        }),
        i18n::t(match font_size.read().as_str() {
            "small" => "settings.font_small",
            "large" => "settings.font_large",
            _ => "settings.font_medium",
        })
    );
    // 回收行计数：与回收页行集同源（回收集派生单点
    // recycle::recycle_count），集空不显数字。
    let recycle_n = crate::recycle::recycle_count(&data.read().memos);
    // 锁定凭据管理行（批二）：状态认 note_lock 单源，
    // 点行开管理面（改 PIN/重登记/移除）。
    let mut lock_manage_open = use_signal(|| false);
    let lock_status = i18n::t(crate::note_lock::credential_status_key());
    // P-U8：备份新鲜度（数据取现成 history，不加新存储）。
    let fresh = backup_freshness(&data.read());
    let backup_fresh_label = fresh.label.clone();
    let backup_fresh_stale = fresh.stale;
    if backup_fresh_stale {
        diag::log_once(
            &format!("backup-stale:{}", backup_fresh_label),
            "BACKUP",
            &format!("freshness stale shown: {backup_fresh_label} src=settings"),
        );
    }
    // 应用权限行状态摘要（扩展项下方入口行）：
    // 真状态认 use_perm_states 单点，摘要句认
    // perm_summary_text（与权限页 hero 同源，
    // 分母只认支持行集不假充 12 项）。
    let (notif_state, geo_state) = use_perm_states();
    let perm_summary = perm_summary_text(
        [notif_state.read().as_str(), geo_state.read().as_str()]
            .into_iter(),
    );
    // 存储占用（数据卡，与 iOS 同口径）：笔记
    // 载荷 JSON 字节 + 附件 IDB 实占字节 + 篇
    // 数，文案明示含附件。附件尺寸异步现读，
    // 未落定显占位不拿笔记单项冒充总量。
    let memo_bytes: usize = data
        .read()
        .memos
        .iter()
        .map(|m| {
            serde_json::to_string(m)
                .map(|j| j.len())
                .unwrap_or(0)
        })
        .sum();
    let mut attachment_bytes = use_signal(|| Option::<usize>::None);
    use_hook(move || {
        spawn(async move {
            let mut total = 0usize;
            for fid in crate::persist::attachment_ids().await {
                if let Some(n) =
                    crate::persist::attachment_size(&fid).await
                {
                    total += n;
                }
            }
            attachment_bytes.set(Some(total));
        });
    });
    let storage_size = match *attachment_bytes.read() {
        Some(att) => moment_core::format_bytes(
            (memo_bytes + att) as u64,
        ),
        None => "…".to_string(),
    };
    let storage_n = data.read().memos.len().to_string();
    let storage_sub = i18n::tf(
        "settings.storage_usage_sub",
        &[("size", &storage_size), ("n", &storage_n)],
    );
    // 回收站副标题带自动清理状态（开关单源
    // recycle::autopurge_enabled，与原生同规）。
    let recycle_sub = format!(
        "{} · {}",
        i18n::t("recycle.autopurge"),
        i18n::t(if crate::recycle::autopurge_enabled() {
            "perm.status_on"
        } else {
            "perm.status_off_word"
        })
    );
    // 进/出场（原版 SettingsView 口径）：动画只挂内容层，
    // 根层、返回钮与标题胶囊不滑动。出场由 Nav::go_back
    // 以 closing prop 驱动（本页本体在流内），本组件不再
    // 自管 closing 信号与延时卸载。
    use_hook(move || {
        if !closing {
            diag::trace("SET", "settings enter slideIn");
        }
    });
    // 根页四卡认 settingsRows 声明表迭代（骨架分期四）：
    // 卡序/行序/标题/图标/分类色/状态源认表，宿主只供
    // 状态真值与动作分发；未知行键跳过留决策行。
    // 扩展/指南行状态文本（批四参差收敛）：
    // 扩展认已安装插件真计数（localStorage
    // moment_web_plugins_v1 键数），指南认
    // 主题总数；两行不再无状态单行参差。
    let plugin_n = local_get("moment_web_plugins_v1")
        .and_then(|raw| {
            serde_json::from_str::<serde_json::Value>(&raw).ok()
        })
        .and_then(|v| v.as_object().map(|o| o.len()))
        .unwrap_or(0);
    let extensions_sub = if plugin_n > 0 {
        i18n::tf(
            "settings.extensions_installed",
            &[("n", &plugin_n.to_string())],
        )
    } else {
        i18n::t("settings.extensions_none")
    };
    let guide_sub = i18n::tf(
        "settings.guide_topics",
        &[("n", &crate::guide::GUIDE_TOPIC_COUNT.to_string())],
    );
    let status_text = |row: &SettingsRowDecl| -> String {
        match row.status {
            "background" => visual_sub.clone(),
            "language" => cur_lang_native.to_string(),
            "backupFresh" => backup_fresh_label.clone(),
            "recycleMeta" => recycle_sub.clone(),
            "lockStatus" => lock_status.clone(),
            "permSummary" => perm_summary.clone(),
            "storage" => storage_sub.clone(),
            "bridge" => extensions_sub.clone(),
            "guideTopics" => guide_sub.clone(),
            _ => String::new(),
        }
    };
    // 双列认声明 column（批四）：段归栏认段首
    // 行 column 字段，左/右栏显式组装，不再
    // 平衡多列流排；窄档两栏纵序即声明序。
    let mut left_elements: Vec<Element> = Vec::new();
    let mut right_elements: Vec<Element> = Vec::new();
    for section in settings_sections("root") {
        let group_class = match section {
            "visual" => "set-group set-g-general",
            "extensions" => "set-group set-g-extensions",
            "data" => "set-group set-g-data",
            _ => "set-group set-g-other",
        };
        let mut row_elements: Vec<Element> = Vec::new();
        for (idx, row) in settings_rows("root", section).into_iter().enumerate() {
            if idx > 0 {
                row_elements.push(rsx! { div { class: "about-div" } });
            }
            let title = i18n::t(row.title_key);
            let meta = status_text(row);
            let icon = row.icon;
            let color = settings_tone_color(row.tone);
            match row.key {
                "visual" | "language" | "extensions" | "backup"
                | "recycle" | "guide" | "lockManage"
                | "appPermissions" => {
                    let key = row.key;
                    // 键盘可达（批三）：整行 role=button
                    // 入 Tab 序，Enter/Space 与点按同
                    // 动作单点 activate。
                    let mut activate = move || match key {
                        "visual" => on_visual.call(()),
                        "language" => on_language.call(()),
                        "extensions" => crate::plugin_host::open(data, manifest),
                        "backup" => on_backup.call(()),
                        "recycle" => on_recycle.call(()),
                        "guide" => on_guide.call(()),
                        "appPermissions" => on_permissions.call(()),
                        _ => lock_manage_open.set(true),
                    };
                    row_elements.push(rsx! {
                        div { class: "set-row",
                            role: "button",
                            tabindex: "0",
                            onclick: move |_| { let mut a = activate; a(); },
                            onkeydown: move |e: Event<KeyboardData>| {
                                if is_activate_key(&e) {
                                    e.prevent_default();
                                    let mut a = activate; a();
                                }
                            },
                            SetRowIcon { name: icon, color }
                            div { class: "item-left",
                                div { class: "item-title",
                                    span { class: "item-title-text", "{title}" }
                                }
                                if !meta.is_empty() {
                                    div { class: "item-meta",
                                        "{meta}"
                                        if key == "backup" && backup_fresh_stale {
                                            span { class: "backup-stale-inline", " {i18n::t(\"settings.backup_stale_warn\")}" }
                                        }
                                        if key == "recycle" && recycle_n > 0 { " · {recycle_n}" }
                                    }
                                }
                            }
                            crate::icons::RowChevron {}
                        }
                    });
                }
                "storage" => {
                    row_elements.push(rsx! {
                        div { class: "set-row list-item-static",
                            SetRowIcon { name: icon, color }
                            div { class: "item-left",
                                div { class: "item-title",
                                    span { class: "item-title-text", "{title}" }
                                }
                                div { class: "item-meta", "{meta}" }
                            }
                        }
                    });
                }
                "version" => {
                    row_elements.push(rsx! {
                        div { class: "about-row",
                            SetRowIcon { name: icon, color }
                            div { class: "item-left",
                                div { class: "item-title", "{title}" }
                            }
                            span { class: "about-val", "{env!(\"MOMENT_VERSION\")}" }
                        }
                    });
                }
                "contact" => {
                    row_elements.push(rsx! {
                        div { class: "about-row about-contact",
                            SetRowIcon { name: icon, color }
                            div { class: "item-left",
                                div { class: "item-title", "{title}" }
                            }
                            a { class: "about-contact-link",
                                href: "mailto:overcanopies@gmail.com",
                                "overcanopies@gmail.com" }
                        }
                    });
                }
                _ => settings_note_unknown(row.key, "root"),
            }
        }
        let column = settings_rows("root", section)
            .first()
            .map(|r| r.column)
            .unwrap_or("left");
        let group = rsx! {
            div { class: "{group_class}",
                div { class: "backup-card", {row_elements.into_iter()} }
            }
        };
        if column == "right" {
            right_elements.push(group);
        } else {
            left_elements.push(group);
        }
    }
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    rsx! {
        div { style: "background:var(--primary-bg);min-height:100vh;",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_back.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div {
                class: "page-title compact",
                style: "visibility:visible;opacity:1;pointer-events:none;",
                "{i18n::t(\"settings.title\")}"
            }
            div { class: "{content_class} cq",
                div { class: "set-groups",
                    div { class: "set-col set-col-left", {left_elements.into_iter()} }
                    div { class: "set-col set-col-right", {right_elements.into_iter()} }
                }
                div { class: "settings-footer", "{i18n::t(\"settings.footer\")}" }
            }
            if *lock_manage_open.read() {
                crate::note_lock_admin::CredentialManage {
                    on_close: move |_| lock_manage_open.set(false),
                }
            }
        }
    }
}

/// 权限行（独立权限页行形态，与 iOS row 同义）：
/// 图标+标题+行注（已拒绝换后果句）+状态词；
/// 请求组行整行可点请求并带 chevron，正在被
/// 使用行静态无动作。
#[component]
fn PermStateRow(
    prow: &'static permissions::PermRow,
    state: String,
    actionable: bool,
    on_request: EventHandler<&'static str>,
) -> Element {
    // 行注认真状态：已拒绝换 Web 口径后果句
    // （浏览器站点设置，不说去系统设置——Web
    // 无此入口）；不可用明说此浏览器不支持；
    // 检查中/未请求/已开启显用途注。
    let note = i18n::t(match state.as_str() {
        "denied" => match prow.id {
            "notifications" => {
                "perm.consequence_notifications_web"
            }
            _ => "perm.consequence_location_web",
        },
        "unavailable" => "perm.note_unavailable_web",
        _ => prow.note_key,
    });
    let label = perm_state_label(&state);
    let state_class = match state.as_str() {
        "granted" => "set-row-state perm-state-on",
        "denied" => "set-row-state perm-state-denied",
        _ => "set-row-state",
    };
    let row_class = if actionable {
        "set-row"
    } else {
        "set-row list-item-static"
    };
    rsx! {
        div { class: "{row_class}",
            // 可请求行键盘可达（批三）；静态行不入
            // Tab 序、不冒充按钮。
            role: if actionable { "button" } else { "" },
            tabindex: if actionable { "0" } else { "-1" },
            onclick: move |_| {
                if actionable {
                    on_request.call(prow.id);
                }
            },
            onkeydown: move |e: Event<KeyboardData>| {
                if actionable && is_activate_key(&e) {
                    e.prevent_default();
                    on_request.call(prow.id);
                }
            },
            SetRowIcon { name: prow.icon.unwrap_or_default(), color: prow.tone.icon_color() }
            div { class: "item-left",
                div { class: "item-title",
                    span { class: "item-title-text", "{i18n::t(prow.title_key)}" }
                }
                div { class: "item-meta perm-row-note", "{note}" }
            }
            span { class: "{state_class}", "{label}" }
            if actionable {
                crate::icons::RowChevron {}
            }
        }
    }
}

/// 独立应用权限页（对齐 iOS PermissionsView）：
/// 摘要 hero（计数句+互链句+正在被使用）+
/// 权限请求组（只留未授权支持行）；已声明组
/// 两行与余 10 项平台无对应物，不呈组不假行。
/// 互链句内「Moment 扩展」成链开扩展面板，
/// 反向句在扩展面板 AI 权限卡底直达本页。
/// 请求点按才索取（通知 requestPermission、
/// 定位 getCurrentPosition），进页只真读状态。
#[component]
pub(crate) fn PermissionsView(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let (mut notif_state, mut geo_state) = use_perm_states();
    use_hook(move || {
        if !closing {
            diag::trace("SET", "permissions enter slideIn");
        }
    });
    // 行集认声明表支持行（表序通知→定位，状态
    // 按行 id 取现读真值；无对应物不入渲染）。
    let perm_view: Vec<(&'static permissions::PermRow, String)> =
        permissions::supported_rows()
            .map(|row| {
                let state = match row.id {
                    "notifications" => notif_state.read().clone(),
                    _ => geo_state.read().clone(),
                };
                (row, state)
            })
            .collect();
    let summary = perm_summary_text(
        perm_view.iter().map(|(_, state)| state.as_str()),
    );
    let in_use: Vec<_> = perm_view
        .iter()
        .filter(|(_, state)| permissions::is_in_use(state))
        .collect();
    let requesting: Vec<_> = perm_view
        .iter()
        .filter(|(_, state)| !permissions::is_in_use(state))
        .collect();
    // 互链句分段认 crosslink_parts 单点：链接段
    // 为句内子串才成链，不成立整句纯文字。
    let split_line = i18n::t("perm.split_line");
    let bridge_name = i18n::t("settings.bridge");
    let (link_pre, link_mid, link_post) =
        permissions::crosslink_parts(&split_line, &bridge_name);
    let (link_pre, link_mid, link_post) = (
        link_pre.to_string(),
        link_mid.to_string(),
        link_post.to_string(),
    );
    let on_request = move |id: &'static str| match id {
        "notifications" => {
            spawn(async move {
                let mut eval = document::eval(
                    "(async()=>{try{if(!('Notification' in window)){dioxus.send('unavailable');return}dioxus.send(await Notification.requestPermission())}catch(e){dioxus.send('unavailable')}})()",
                );
                if let Ok(v) = eval.recv::<String>().await {
                    diag::log("SET", &format!("notification permission {v} src=settings-perm"));
                    notif_state.set(v);
                }
            });
        }
        "location" => {
            spawn(async move {
                let mut eval = document::eval(
                    "(async()=>{try{await new Promise((res,rej)=>navigator.geolocation.getCurrentPosition(res,rej,{timeout:5000}));dioxus.send('granted')}catch(e){try{const r=await navigator.permissions.query({name:'geolocation'});dioxus.send(r.state)}catch(_){dioxus.send('unavailable')}}})()",
                );
                if let Ok(v) = eval.recv::<String>().await {
                    diag::log("SET", &format!("geolocation permission {v} src=settings-perm"));
                    geo_state.set(v);
                }
            });
        }
        _ => {}
    };
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    rsx! {
        div { class: "page-root",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_back.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div {
                class: "page-title compact page-title-static",
                "{i18n::t(\"perm.title\")}"
            }
            div { class: "{content_class} cq",
                // 宽档双列（批四）：左摘要 hero、右
                // 请求组；请求组空（全已授）右栏空
                // 态卡常驻，版式不随状态跳变。
                div { class: "perm-groups",
                div { class: "perm-col perm-col-left",
                div { class: "perm-hero",
                    div { class: "perm-hero-summary", "{summary}" }
                    if link_mid.is_empty() {
                        div { class: "perm-crosslink", "{split_line}" }
                    } else {
                        button {
                            class: "perm-crosslink",
                            aria_label: "{split_line}",
                            onclick: move |_| crate::plugin_host::open(data, manifest),
                            "{link_pre}"
                            span { class: "perm-crosslink-link", "{link_mid}" }
                            "{link_post}"
                        }
                    }
                    div { class: "section-header section-head-tight perm-inuse-head",
                        "{i18n::t(\"perm.in_use_title\")}"
                    }
                    if in_use.is_empty() {
                        div { class: "perm-inuse-none", "{i18n::t(\"perm.in_use_none\")}" }
                    } else {
                        for (idx, (prow, state)) in in_use.iter().enumerate() {
                            if idx > 0 {
                                div { class: "about-div" }
                            }
                            PermStateRow {
                                prow: *prow,
                                state: state.clone(),
                                actionable: false,
                                on_request,
                            }
                        }
                    }
                }
                }
                div { class: "perm-col perm-col-right",
                div { class: "section-header section-head-tight", "{i18n::t(\"perm.group_request\")}" }
                if requesting.is_empty() {
                    div { class: "backup-card perm-empty-card", "{i18n::t(\"perm.request_none\")}" }
                } else {
                    div { class: "backup-card",
                        for (idx, (prow, state)) in requesting.iter().enumerate() {
                            if idx > 0 {
                                div { class: "about-div" }
                            }
                            PermStateRow {
                                prow: *prow,
                                state: state.clone(),
                                // 只有未请求可点弹授权；
                                // 拒绝/不可用/检查中整行
                                // 静态不假可点。
                                actionable: permissions::is_actionable(state),
                                on_request,
                            }
                        }
                    }
                }
                }
                }
            }
        }
    }
}

/// 界面视觉二级页（条12）：背景色与文字大小各自
/// 独立卡（276 布局恢复，2026-12-28；Web 本无
/// 编辑卡组），标题标签只在此二级页出现。背景色三项
/// 跟随系统/浅色/深色行内选择（单源 theme_pref /
/// apply_theme_pref，落地属性+持久+广播）；文字大小
/// 三档行内选择（sj_fontsize 持久 + font_size 信号）。
#[component]
pub(crate) fn VisualView(
    mut font_size: Signal<String>,
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let fs = font_size.read().clone();
    let mut theme = use_signal(|| crate::theme_pref().to_string());
    let theme_now = theme.read().clone();
    use_hook(move || {
        if !closing {
            diag::trace("SET", "visual enter slideIn");
        }
    });
    // 界面视觉页认 settingsRows 表迭代（骨架分期四）。
    // 双列认声明 column：背景 left、文字
    // right（批四），窄档纵序不变。
    let mut visual_left: Vec<Element> = Vec::new();
    let mut visual_right: Vec<Element> = Vec::new();
    for section in settings_sections("visual") {
        for row in settings_rows("visual", section) {
            let title = i18n::t(row.title_key);
            match row.key {
                "background" => {
                    let theme_now = theme_now.clone();
                    visual_left.push(rsx! {
                        div { class: "set-group set-g-visual-bg",
                            div { class: "backup-card",
                                div { class: "set-row list-item-static",
                                    div { class: "item-left",
                                        div { class: "item-title",
                                            span { class: "item-title-text", "{title}" }
                                        }
                                    }
                                    // 分段 aria（批三）：组认
                                    // 行标题、选中态认
                                    // aria-pressed，不只靠色。
                                    div { class: "seg-row", role: "group", aria_label: "{title}",
                                        for (key, label) in [("system", "settings.theme_system"), ("light", "settings.theme_light"), ("dark", "settings.theme_dark")] {
                                            button {
                                                class: if theme_now == key { "seg-btn sel" } else { "seg-btn" },
                                                key: "{key}",
                                                aria_pressed: if theme_now == key { "true" } else { "false" },
                                                "data-theme-pref": "{key}",
                                                onclick: move |_| {
                                                    crate::apply_theme_pref(key, true);
                                                    theme.set(key.to_string());
                                                },
                                                "{i18n::t(label)}"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    });
                }
                "textSize" => {
                    let fs = fs.clone();
                    visual_right.push(rsx! {
                        div { class: "set-group set-g-visual-font",
                            div { class: "backup-card",
                                div { class: "set-row list-item-static",
                                    div { class: "item-left",
                                        div { class: "item-title",
                                            span { class: "item-title-text", "{title}" }
                                        }
                                    }
                                    div { class: "seg-row", role: "group", aria_label: "{title}",
                                        for (key, label, cls) in [("small", "settings.font_small", "seg-font-s"), ("medium", "settings.font_medium", "seg-font-m"), ("large", "settings.font_large", "seg-font-l")] {
                                            button {
                                                class: if fs == key { "seg-btn sel {cls}" } else { "seg-btn {cls}" },
                                                key: "{key}",
                                                aria_pressed: if fs == key { "true" } else { "false" },
                                                onclick: move |_| {
                                                    local_set("sj_fontsize", key);
                                                    font_size.set(key.to_string());
                                                    diag::trace("SET", &format!("font size {key}"));
                                                },
                                                "{i18n::t(label)}"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    });
                }
                _ => settings_note_unknown(row.key, "visual"),
            }
        }
    }
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    rsx! {
        div { class: "page-root",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_back.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div {
                class: "page-title compact page-title-static",
                "{i18n::t(\"settings.visual\")}"
            }
            div { class: "{content_class} cq",
                div { class: "set-groups",
                    div { class: "set-col set-col-left", {visual_left.into_iter()} }
                    div { class: "set-col set-col-right", {visual_right.into_iter()} }
                }
            }
        }
    }
}

/// 手势行单源（图标名, 名称键, 说明键, 语义色）：
/// 使用指南第四组唯一消费（2026-12-30 孤儿手势
/// 预览页退役并指南，与 iOS 同口径；桌面快捷键
/// 说明并入指南 guide.s7_web_body）。行序：左滑→
/// 长按多选→长按拖拽→长按换头像→斜杠→双栏→搜索。
pub(crate) const GESTURE_ROWS: [(&str, &str, &str, &str); 7] = [
    ("swipe", "gestures.swipe_name", "gestures.swipe_desc", "icon-tone-connect"),
    ("todo", "gestures.multiselect_name", "gestures.multiselect_desc", "icon-tone-safe"),
    ("press", "gestures.longpress_name", "gestures.longpress_desc", "icon-tone-create"),
    ("avatar", "gestures.avatar_name", "gestures.avatar_desc", "icon-tone-plugin"),
    ("keyboard", "gestures.slash_name", "gestures.slash_desc", "icon-tone-diag"),
    ("columns", "gestures.columns_name", "gestures.columns_desc", "icon-tone-data"),
    ("search", "gestures.search_name", "gestures.search_desc", "icon-tone-diag"),
];

/// 整库备份组包启动（确认钮直达与含锁定验证通过
/// 共用）：导出排除待删项（两态模型口径），回收集
/// 内的备忘不进 ZIP。
fn start_backup_export(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    toast: Toast,
    mut busy: Signal<bool>,
) {
    // 防重复：忙碌期二次启动直接拒（确认钮/验证门
    // 连点不叠组包），忙碌位由本单点置位与回收。
    if *busy.read() {
        return;
    }
    busy.set(true);
    let mut backup = data.read().clone();
    backup
        .memos
        .retain(|m| !crate::list::is_pending_deleted(m));
    let manifest_json = manifest.read().clone();
    spawn(async move {
        handle_export(backup, manifest_json, toast).await;
        busy.set(false);
    });
}

/// 关备份确认表单点：取消钮/Esc/点遮罩共用——关表
/// 并清全部暂存（与原取消钮同口径）；忙碌期不关
/// （在飞动作确认面已摘除，此处只防误触清暂存）。
fn close_backup_modal(
    mut modal: Signal<Option<String>>,
    mut pending: Signal<Option<Vec<u8>>>,
    mut pending_pkg: Signal<Option<moment_core::BackupPackage<web_sys::Blob>>>,
    mut pending_plan: Signal<Option<moment_core::MergePlan>>,
    mut pending_md_plan: Signal<Option<moment_core::MdImportPlan>>,
    busy: Signal<bool>,
) {
    if *busy.read() {
        return;
    }
    diag::log_modal("backup", "close");
    modal.set(None);
    pending.set(None);
    pending_pkg.set(None);
    pending_plan.set(None);
    pending_md_plan.set(None);
}

/// 备份页（原版 BackupView 复刻）：状态总览 hero + 本地备份
/// 卡（导出/导入，带确认弹窗）+ 最近操作。谷歌云备份入口已按
/// 用户拍板（2026-11-22）移除；iCloud 不另设机制——现有导出
/// （分享面板「存储到文件」）与导入（文件选择器）本就可达
/// iCloud Drive；静态说明行 2026-12-14 用户裁定去除（导出弹窗
/// 描述已覆盖），不加按钮/管线。
#[component]
pub(crate) fn BackupView(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    mut status: Signal<String>,
    gen: Signal<u32>,
    /// 离页态（Nav::go_back 出场窗口），语义同 SettingsView 的 closing。
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    // 计数排除待删项（两态模型：回收集内的备忘对用户
    // 已不存在，hero 计数与导出组装同口径）。
    let memo_count = data
        .read()
        .memos
        .iter()
        .filter(|m| !crate::list::is_pending_deleted(m))
        .count();
    // 附件计数口径对齐原版 BackupView.js:74-96（审计 S9）：
    // 遍历全部备忘 doc 顶层 attachment 块的 fileId 去重计数，
    // 而非 manifest.attachments 键数——manifest 含未被引用的
    // 孤儿附件时旧口径会多计。
    let attach_count = {
        let mut ids = std::collections::HashSet::new();
        for memo in data
            .read()
            .memos
            .iter()
            .filter(|m| !crate::list::is_pending_deleted(m))
        {
            for node in memo.doc.iter() {
                if node.node_type.as_deref() == Some("attachment") {
                    if let Some(fid) = crate::blocks::file_id(node) {
                        ids.insert(fid);
                    }
                }
            }
        }
        ids.len()
    };
    let history: Vec<serde_json::Value> = local_get("moment_backup_history")
        .and_then(|raw| serde_json::from_str(&raw).ok())
        .unwrap_or_default();
    // 「上次备份」口径：从历史中取最近一条 type=export 且
    // 成功的时间并格式化（今天/昨天 HH:MM 或 M/D HH:MM），
    // 未备份过即「暂无」。原版此处取 type=upload（Google 云端
    // 上传成功）；谷歌入口已移除、导出是仅剩的备份动作，
    // 故改取 export（此前取 upload 时该值恒为「暂无」）。
    let last_backup = history
        .iter()
        .find(|h| {
            h.get("type").and_then(|v| v.as_str()) == Some("export")
                && h.get("ok").and_then(|v| v.as_bool()) == Some(true)
        })
        .and_then(|h| h.get("at").and_then(|v| v.as_str()))
        .map(format_last_backup)
        .unwrap_or_else(|| i18n::t("backup.never"));
    // P-U8：超期 + 期间有编辑 → 备份页顶部轻横幅（与设置行
    // 警示同一 backup_freshness 判定）。
    let fresh = backup_freshness(&data.read());
    let backup_stale = fresh.stale;
    // modal: None | "export" | "import"（导入时已暂存校验过的包）
    let mut modal = use_signal(|| Option::<String>::None);
    // 备份忙碌位（导出/校验/导入/MD 导入全程）：置位
    // 期操作行与文件入口禁用、确认钮禁用，防连点叠
    // 跑；进度认 toast show_progress 进行中条。
    let mut busy = use_signal(|| false);
    // 整库备份含锁定先验证：锁定计数认 note_lock
    // 单源，确认导出时含锁定先过验证门再组包。
    let locked_n = crate::note_lock::count_locked_live(data.read().memos.iter());
    let mut export_auth = use_signal(|| false);
    let mut pending = use_signal(|| Option::<Vec<u8>>::None);
    // 暂存包的文件名（历史条目 detail 用，原版 restore 条目
    // detail = file.name）
    let mut pending_name = use_signal(|| String::new());
    // 合并导入暂存（P-05）：校验通过后以收集形态重解析
    // 的包 + 与现库对账出的合并计划。计划非空时确认弹
    // 窗呈合并/替换双钮；为空（预览解析失败回落，包本
    // 身已过流式校验）呈替换单钮——预览不反转校验成败。
    let mut pending_pkg =
        use_signal(|| Option::<moment_core::BackupPackage<web_sys::Blob>>::None);
    let mut pending_plan =
        use_signal(|| Option::<moment_core::MergePlan>::None);
    // MD 资产包导入暂存（线 AM）：core 计划解析
    // 结果，确认弹窗呈新增计数；与备份暂存互斥
    // （任一暂存落位时清另一面）。
    let mut pending_md_plan =
        use_signal(|| Option::<moment_core::MdImportPlan>::None);
    let md_plan_snap = pending_md_plan.read().clone();
    let md_import_msg_text = match &md_plan_snap {
        Some(p) => i18n::tf(
            "backup.md_import_msg",
            &[
                ("n", &p.documents.len().to_string()),
                (
                    "m",
                    &p.documents
                        .iter()
                        .map(|d| d.image_count)
                        .sum::<usize>()
                        .to_string(),
                ),
                (
                    "k",
                    &p.documents
                        .iter()
                        .map(|d| d.missing_count)
                        .sum::<usize>()
                        .to_string(),
                ),
            ],
        ),
        None => String::new(),
    };
    // 确认弹窗的合并呈现快照（渲染期读，handler 内以
    // 信号本体为准）：摘要计数 + 冲突标题清单（呈现截
    // 6 条、余数折行，与原生底表同口径）。
    let plan_snap = pending_plan.read().clone();
    let import_msg_text = match &plan_snap {
        Some(p) => i18n::tf(
            "backup.merge_summary",
            &[
                ("a", &p.preview.new_memos.len().to_string()),
                ("s", &p.preview.identical_count.to_string()),
                ("c", &p.preview.conflicts.len().to_string()),
            ],
        ),
        None => i18n::t("backup.import_msg"),
    };
    let conflict_rows: Vec<String> = plan_snap
        .as_ref()
        .map(|p| {
            p.preview
                .conflicts
                .iter()
                .map(|c| {
                    c.title
                        .clone()
                        .unwrap_or_else(|| i18n::t("list.untitled"))
                })
                .collect()
        })
        .unwrap_or_default();
    let conflict_extra = conflict_rows.len().saturating_sub(6);
    // 进/出场（原版 BackupView 口径，同 SettingsView）：
    // 动画只挂内容层；备份弹窗与 toast 挂在根层，不参与
    // 滑动。出场由 Nav::go_back 以 closing prop 驱动。
    use_hook(move || {
        if !closing {
            diag::trace("BACKUP", "backup enter slideIn");
        }
    });
    let content_class = if closing {
        "page-content cq page-content-wide page-slide-out"
    } else {
        "page-content cq page-content-wide page-slide-in"
    };
    let toast = Toast {
        msg: status,
        seq: use_signal(|| 0u64),
        kind: use_signal(|| "info"),
        tag: "BACKUP",
    };
    let toast_seq = *toast.seq.read();
    let toast_kind = *toast.kind.read();
    let status_text = toast.msg.read().clone();
    let backup_busy = *busy.read();

    rsx! {
        div { style: "background:var(--primary-bg);min-height:100vh;",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_back.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div {
                class: "page-title compact",
                style: "visibility:visible;opacity:1;pointer-events:none;",
                "{i18n::t(\"settings.backup\")}"
            }
            div { class: "{content_class}",
                // 双栏分组：左主操作（hero/横幅/导出导入/
                // 风险注）、右操作历史；容器查询双列网格
                // 拉伸（panels.css .backup-groups），窄档
                // 单列顺序不变。历史为空右栏空态卡常驻。
                div { class: "backup-groups",
                div { class: "backup-main",
                div { class: "backup-hero",
                    div { class: "backup-hero-top",
                        div { class: "backup-hero-title", "{i18n::t(\"backup.hero_title\")}" }
                    }
                    div { class: "backup-desc",
                        span { "{i18n::t(\"backup.last\")} {last_backup}" }
                        span { style: "opacity:0.3;", "·" }
                        span { "{memo_count} {i18n::t(\"backup.memos\")} · {attach_count} {i18n::t(\"backup.attachments\")}" }
                    }
                }
                if backup_stale {
                    div { class: "backup-stale-banner", "{i18n::t(\"backup.stale_banner\")}" }
                }
                div { class: "backup-card",
                    // 操作行认 settingsRows backupActions 段迭代（骨架分期四）。
                    for row in settings_rows("backup", "backupActions") {
                        if row.key == "export" {
                    div {
                        class: "set-row backup-set-row",
                        role: "button",
                        tabindex: "0",
                        aria_disabled: "{backup_busy}",
                        onclick: move |_| {
                            if !*busy.read() {
                                modal.set(Some("export".to_string()));
                            }
                        },
                        onkeydown: move |e: Event<KeyboardData>| {
                            if is_activate_key(&e) {
                                e.prevent_default();
                                if !*busy.read() {
                                    modal.set(Some("export".to_string()));
                                }
                            }
                        },
                        SetRowIcon { name: row.icon, color: settings_tone_color(row.tone) }
                        div { class: "backup-row-left",
                            div { class: "backup-row-title", "{i18n::t(row.title_key)}" }
                            div { class: "backup-row-desc", "{i18n::t(row.meta_key)}" }
                        }
                        div { class: "backup-row-right",
                            crate::icons::RowChevron {}
                        }
                    }
                        } else if row.key == "import" {
                    label { class: "set-row backup-set-row no-border",
                        SetRowIcon { name: row.icon, color: settings_tone_color(row.tone) }
                        div { class: "backup-row-left",
                            div { class: "backup-row-title", "{i18n::t(row.title_key)}" }
                            div { class: "backup-row-desc", "{i18n::t(row.meta_key)}" }
                        }
                        div { class: "backup-row-right",
                            crate::icons::RowChevron {}
                        }
                        // 键盘可达（批三）：视觉隐藏但
                        // 入 Tab 序，环呈整行
                        // （panels.css .file-input-kb）。
                        input {
                            id: "file-import",
                            class: "file-input-kb",
                            r#type: "file",
                            accept: ".zip",
                            aria_label: "{i18n::t(row.title_key)}",
                            disabled: backup_busy,
                            onchange: move |_| {
                                if *busy.read() {
                                    return;
                                }
                                busy.set(true);
                                toast.show_progress(i18n::t("status.import_validating"));
                                spawn(async move {
                                    yield_frame().await;
                                    if let Some((name, bytes)) = crate::backup::current().fetch().await {
                                        diag::log("IMPORT", &format!("zip {}B staged", bytes.len()));
                                        // 校验面走流式读 + 计数 sink：附件边解边
                                        // 计数即弃、校验不驻留附件（core 流式
                                        // 口径，fix_backup_zip_cap §六）。输入
                                        // bytes 本体是浏览器文件 API 的驻留形
                                        // 态（平台形态，口径差登记见报告 §六）。
                                        let mut vsink = CountingSink::default();
                                        match read_backup_zip_migrated_from(std::io::Cursor::new(bytes.as_slice()), &mut vsink) {
                                            Ok((vpkg, _)) if !vpkg.missing_attachments.is_empty() => {
                                                // 覆盖门（B-2）：声明附件缺条目在
                                                // 校验段即拒，不进确认弹窗——落库
                                                // 只会留悬空引用。
                                                diag::log("IMPORT", &format!("validate incomplete attachments missing={} ids={} src=settings", vpkg.missing_attachments.len(), vpkg.missing_attachments.join(",")));
                                                push_history("restore", false, &i18n::t("backup.hist_import_failed"), &name);
                                                toast.show("error", i18n::t("status.import_incomplete"));
                                            }
                                            Ok((vpkg, _)) => {
                                                diag::log("IMPORT", &format!("validate ok entries={} expanded={}", vpkg.stats.entries, vpkg.stats.expanded_bytes));
                                                // 差异预览（P-05）：收集形态
                                                // 重解析 + 与现库对账——逐篇
                                                // 按模型全等分类、附件同 id
                                                // 比字节全等。失败只记 Diag
                                                // 并回落替换单钮（包已过校
                                                // 验，预览不反转成败）。
                                                let mut csink = crate::blobio::BlobSink;
                                                match read_backup_zip_migrated_from(std::io::Cursor::new(bytes.as_slice()), &mut csink) {
                                                    Ok((pkg2, _mig2)) => {
                                                        let cur = data.read().clone();
                                                        let current: std::collections::BTreeMap<String, moment_core::Memo> =
                                                            cur.memos.iter().map(|mm| (mm.id.to_string(), mm.clone())).collect();
                                                        // 现库附件面走逐份取（2026-12-03
                                                        // Web 合流批改写：get_all_
                                                        // attachments 已随线F 流式化退
                                                        // 役，id 集经 attachment_ids、
                                                        // 字节只对交集逐个取比）。键在
                                                        // 册但字节取不到时不算现库已有
                                                        // （与旧全量取只带回取到者同
                                                        // 口径），让备份字节可补入。
                                                        let mut current_atts: std::collections::BTreeSet<String> =
                                                            persist::attachment_ids().await.into_iter().collect();
                                                        let incoming_atts: std::collections::BTreeSet<String> =
                                                            pkg2.attachments.keys().cloned().collect();
                                                        let mut same_atts = std::collections::BTreeSet::new();
                                                        let mut unreadable_atts = Vec::new();
                                                        for id in incoming_atts.intersection(&current_atts) {
                                                            // 同 id 字节全等走双流逐块
                                                            // 比对（任务36），不整读。
                                                            match persist::get_attachment_blob(id).await {
                                                                Some(cur_blob) => {
                                                                    let same = match pkg2.attachments.get(id) {
                                                                        Some(in_blob) => crate::blobio::blobs_equal(&cur_blob, in_blob).await.unwrap_or(false),
                                                                        None => false,
                                                                    };
                                                                    if same {
                                                                        same_atts.insert(id.clone());
                                                                    }
                                                                }
                                                                None => {
                                                                    unreadable_atts.push(id.clone())
                                                                }
                                                            }
                                                        }
                                                        for id in unreadable_atts {
                                                            current_atts.remove(&id);
                                                        }
                                                        let plan = moment_core::plan_merge(
                                                            &current,
                                                            &pkg2.backup,
                                                            &current_atts,
                                                            &incoming_atts,
                                                            &same_atts,
                                                            &i18n::t("backup.merge_copy_suffix"),
                                                        );
                                                        diag::log("IMPORT", &format!(
                                                            "merge preview new={} identical={} conflicts={} atts_new={}",
                                                            plan.preview.new_memos.len(),
                                                            plan.preview.identical_count,
                                                            plan.preview.conflicts.len(),
                                                            plan.preview.new_attachment_ids.len()));
                                                        pending_pkg.set(Some(pkg2));
                                                        pending_plan.set(Some(plan));
                                                    }
                                                    Err(e) => {
                                                        diag::log("IMPORT", &format!("merge preview err: {e}"));
                                                    }
                                                }
                                                pending.set(Some(bytes));
                                                pending_name.set(name);
                                                pending_md_plan.set(None);
                                                // 进确认表先收进度条：
                                                // 取消后不复现进行中态。
                                                toast.dismiss();
                                                modal.set(Some("import".to_string()));
                                            }
                                            Err(e) => {
                                                diag::log("IMPORT", &format!("validate err: {e}"));
                                                // 用户文案不带内部错误
                                                // 原文（审计 S7）：原始
                                                // 错误只进 Diag。
                                                push_history("restore", false, &i18n::t("backup.hist_import_failed"), &name);
                                                toast.show("error", i18n::t("status.import_invalid"));
                                            }
                                        }
                                    } else {
                                        toast.dismiss();
                                    }
                                    busy.set(false);
                                });
                            },
                        }
                    }
                        } else if row.key == "mdImport" {
                    label { class: "set-row backup-set-row no-border",
                        SetRowIcon { name: row.icon, color: settings_tone_color(row.tone) }
                        div { class: "backup-row-left",
                            div { class: "backup-row-title", "{i18n::t(row.title_key)}" }
                            div { class: "backup-row-desc", "{i18n::t(row.meta_key)}" }
                        }
                        div { class: "backup-row-right",
                            crate::icons::RowChevron {}
                        }
                        input {
                            id: "md-file-import",
                            class: "file-input-kb",
                            r#type: "file",
                            accept: ".zip,.md,.markdown,image/*",
                            aria_label: "{i18n::t(row.title_key)}",
                            multiple: true,
                            disabled: backup_busy,
                            onchange: move |_| {
                                if *busy.read() {
                                    return;
                                }
                                busy.set(true);
                                toast.show_progress(i18n::t("status.import_validating"));
                                spawn(async move {
                                    yield_frame().await;
                                    let files = crate::backup::fetch_md_import_files().await;
                                    if files.is_empty() {
                                        toast.dismiss();
                                        busy.set(false);
                                        return;
                                    }
                                    match moment_core::parse_md_import_files(files) {
                                        Ok(plan) => {
                                            diag::log("IMPORT", &format!(
                                                "md import plan notes={} assets={} missing={} src=md-import",
                                                plan.documents.len(),
                                                plan.assets.len(),
                                                plan.documents.iter().map(|d| d.missing_count).sum::<usize>()));
                                            pending.set(None);
                                            pending_pkg.set(None);
                                            pending_plan.set(None);
                                            pending_md_plan.set(Some(plan));
                                            toast.dismiss();
                                            modal.set(Some("md-import".to_string()));
                                        }
                                        Err(e) => {
                                            diag::log("IMPORT", &format!("md import plan rejected: {e} src=md-import"));
                                            toast.show("error", i18n::t("status.md_import_invalid"));
                                        }
                                    }
                                    busy.set(false);
                                });
                            },
                        }
                    }
                        } else {
                            { settings_note_unknown(row.key, "backup"); rsx! {} }
                        }
                    }
                }
                // P-04 常驻数据风险提示：站点数据即全部
                // 笔记，此前该警示只在救援层边界文案里、
                // 故障时才可见；现常驻于导出/导入区下方，
                // 警示色走 .warn 变体（iCloud 说明段 2026-12-14
                // 用户裁定去除，导出弹窗描述已覆盖）。
                div { class: "backup-note warn", "{i18n::t(\"backup.data_risk_note\")}" }
                }
                if history.is_empty() {
                    // 历史为空右栏空态卡常驻（线 CV，对齐 iOS
                    // 205 双列常驻）：宽屏双列版式不随历史有
                    // 无跳变；窄档单列下同呈节标题+空态卡。
                    div { class: "backup-history",
                    div { class: "section-header", "{i18n::t(\"backup.history\")}" }
                    div { class: "backup-card backup-history-empty", "{i18n::t(\"backup.history_empty\")}" }
                    }
                }
                if !history.is_empty() {
                    div { class: "backup-history",
                    div { class: "section-header", "{i18n::t(\"backup.history\")}" }
                    div { class: "backup-card backup-history-card",
                        // 条目形态对齐原版 BackupView 渲染段（审计
                        // S5）：状态色点（成功 success / 失败
                        // danger-bright）+ 标题与类型徽章 + 时间戳
                        // （YYYY-MM-DD HH:MM）与 detail，只渲染
                        // 前 6 条（存储上限仍为 20）。
                        for (i, h) in history.iter().take(6).enumerate() {
                            {
                                let kind = h.get("type").and_then(|v| v.as_str()).unwrap_or("");
                                let kind_label = match kind {
                                    "export" => i18n::t("backup.kind_export"),
                                    "restore" => i18n::t("backup.kind_restore"),
                                    "merge" => i18n::t("backup.import_merge"),
                                    _ => i18n::t("backup.kind_export"),
                                };
                                let ok = h.get("ok").and_then(|v| v.as_bool()).unwrap_or(true);
                                let title = h.get("title").and_then(|v| v.as_str()).unwrap_or("").to_string();
                                let detail = h.get("detail").and_then(|v| v.as_str()).unwrap_or("").to_string();
                                let at = h.get("at").and_then(|v| v.as_str()).unwrap_or("").to_string();
                                let ts = format_history_ts(&at);
                                let shown = history.len().min(6);
                                let row_class = if i + 1 < shown {
                                    "backup-history-row divided"
                                } else {
                                    "backup-history-row"
                                };
                                rsx! {
                                    div {
                                        key: "{i}",
                                        class: "{row_class}",
                                        span { class: if ok { "backup-history-dot ok" } else { "backup-history-dot bad" } }
                                        div { class: "backup-history-main",
                                            div { class: "backup-history-title",
                                                span { "{title}" }
                                                span { class: "backup-history-kind", "{kind_label}" }
                                            }
                                            div { class: "backup-history-meta",
                                                span { "{ts}" }
                                                if !detail.is_empty() {
                                                    span { "·" }
                                                    span { "{detail}" }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        if history.len() > 6 {
                            div { class: "backup-history-more",
                                "{i18n::tf(\"backup.history_more\", &[(\"shown\", \"6\"), (\"total\", &history.len().to_string())])}"
                            }
                        }
                    }
                    }
                }
                }
            }
            if let Some(m) = modal.read().as_ref() {
                div { class: "backup-modal-scrim",
                    // 点遮罩/Esc 关闭（与取消钮同口径
                    // 清暂存）；内层 stop_propagation
                    // 防误关，Esc 焦点在表内钮时冒泡至
                    // 遮罩同收口（批一清暂存+批三可达）。
                    onclick: move |_| close_backup_modal(
                        modal, pending, pending_pkg,
                        pending_plan, pending_md_plan, busy),
                    onkeydown: move |e: Event<KeyboardData>| {
                        if e.key() == Key::Escape {
                            close_backup_modal(
                                modal, pending, pending_pkg,
                                pending_plan, pending_md_plan, busy);
                        }
                    },
                    // MODAL 量测（审计 §6 第 0 步）：
                    // 挂载后记 open 行（根色快照 + 整屏层普
                    // 查）；导出/导入两模式共用此挂载点。关
                    // 闭在确认/取消 handler 摘除前记 close。
                    onmounted: move |_| {
                        diag::log_modal("backup", "open");
                        let _ = document::eval(
                            "const el = document.querySelector('.backup-modal'); if (el) el.focus();",
                        );
                    },
                    // 无压暗登记：本层为透明遮罩（原版
                    // fixedOverlay 口径）——2026-11-23 用户
                    // 裁定 C 撤掉 0.28 压暗呈现，根色不随本
                    // 层改写；旧压暗栈基础设施已于 2026-11-
                    // 24 随图片页化整删（见 main.rs 根色模
                    // 型注）。
                    div { class: "backup-modal",
                        role: "alertdialog",
                        aria_modal: "true",
                        aria_label: if m == "export" { i18n::t("backup.sheet_export_title") } else if m == "md-import" { i18n::t("backup.md_import_title") } else { i18n::t("backup.sheet_import_title") },
                        tabindex: -1,
                        onclick: move |e| e.stop_propagation(),
                        onkeydown: move |e: Event<KeyboardData>| {
                            if e.key() == Key::Escape {
                                e.prevent_default();
                                e.stop_propagation();
                                close_backup_modal(
                                    modal, pending, pending_pkg,
                                    pending_plan, pending_md_plan, busy);
                            }
                        },
                        div { class: "backup-modal-title",
                            if m == "export" { "{i18n::t(\"backup.sheet_export_title\")}" } else if m == "md-import" { "{i18n::t(\"backup.md_import_title\")}" } else { "{i18n::t(\"backup.sheet_import_title\")}" }
                        }
                        div { class: "backup-modal-msg",
                            if m == "export" { "{i18n::t(\"backup.export_msg\")}" } else if m == "md-import" { "{md_import_msg_text}" } else { "{import_msg_text}" }
                            if m == "export" && locked_n > 0 {
                                div { class: "backup-locked-note",
                                    "{i18n::tf(\"lock.backup_locked_note\", &[(\"n\", &locked_n.to_string())])}"
                                }
                            }
                        }
                        if m != "export" && !conflict_rows.is_empty() {
                            // 冲突逐篇清单（P-05 差异预览）：
                            // 标题呈现（无标题以 id 兜底），
                            // 超 6 篇折余数行，与原生底表同口径。
                            div { class: "merge-conflicts",
                                div { class: "merge-conflicts-title", "{i18n::t(\"backup.merge_conflicts_title\")}" }
                                for (ci, t) in conflict_rows.iter().take(6).enumerate() {
                                    div { key: "{ci}", class: "merge-conflict-item", "· {t}" }
                                }
                                if conflict_extra > 0 {
                                    div { class: "merge-conflict-extra", "· +{conflict_extra}" }
                                }
                            }
                        }
                        // 按钮序对齐原版确认表（审计 S3）：确认
                        // （primary）在上、取消在下。
                        div { class: "backup-modal-actions",
                            button {
                                // 危险分级：无合并计划时主钮即
                                // 整库替换（不可撤销）恒实红；
                                // 导出/MD 新增/合并主钮保持蓝。
                                class: if m == "import" && plan_snap.is_none() {
                                    "backup-btn danger-solid"
                                } else {
                                    "backup-btn primary"
                                },
                                disabled: backup_busy,
                                onclick: move |_| {
                                    if *busy.read() {
                                        return;
                                    }
                                    // 整库备份含锁定先验证：门在
                                    // 确认表之上，取消回确认表、
                                    // 通过才关表组包。
                                    if modal.read().as_deref() == Some("export")
                                        && locked_n > 0
                                    {
                                        diag::log("BACKUP", &format!("backup export auth gate locked={locked_n} src=note-lock"));
                                        export_auth.set(true);
                                        return;
                                    }
                                    diag::log_modal("backup", "close");
                                    let kind = modal.read().clone();
                                    modal.set(None);
                                    // 合并暂存先克隆出守卫作用域
                                    // （if-let 临时守卫会活到块尾、
                                    // 与块内 set 借用冲突）。
                                    let pend_pkg = pending_pkg.read().clone();
                                    let pend_plan = pending_plan.read().clone();
                                    if kind.as_deref() == Some("md-import") {
                                        // MD 资产包导入（线 AM）：
                                        // 只新增笔记，落库在
                                        // apply_md_import。
                                        let plan = pending_md_plan.read().clone();
                                        pending_md_plan.set(None);
                                        if let Some(plan) = plan {
                                            busy.set(true);
                                            spawn(async move {
                                                apply_md_import(plan, data, manifest, toast, gen).await;
                                                busy.set(false);
                                            });
                                        }
                                    } else if kind.as_deref() == Some("export") {
                                        start_backup_export(data, manifest, toast, busy);
                                    } else if let (Some(pkg), Some(plan)) =
                                        (pend_pkg, pend_plan) {
                                        // 合并导入（P-05 主钮）：
                                        // 计划在预览时已与现库对
                                        // 账，落盘组装在
                                        // apply_merge_import。
                                        pending.set(None);
                                        pending_pkg.set(None);
                                        pending_plan.set(None);
                                        let fname = pending_name.read().clone();
                                        busy.set(true);
                                        spawn(async move {
                                            apply_merge_import(pkg, plan, fname, data, manifest, toast, gen).await;
                                            busy.set(false);
                                        });
                                    } else {
                                        let pend = pending.read().clone();
                                        if let Some(bytes) = pend {
                                            pending.set(None);
                                            pending_pkg.set(None);
                                            pending_plan.set(None);
                                            let fname = pending_name.read().clone();
                                            busy.set(true);
                                            spawn(async move {
                                                apply_import(bytes, fname, data, manifest, toast, gen).await;
                                                busy.set(false);
                                            });
                                        }
                                    }
                                },
                                if m == "export" { "{i18n::t(\"backup.confirm_export\")}" } else if m == "md-import" { "{i18n::t(\"backup.md_import_confirm\")}" } else if plan_snap.is_some() { "{i18n::t(\"backup.import_merge\")}" } else { "{i18n::t(\"backup.confirm_import\")}" }
                            }
                            if m != "export" && plan_snap.is_some() {
                                // 替换副钮（P-05 两模式并列）：
                                // 整库覆盖、走现行替换链，计
                                // 划与收集包一并清。
                                div { class: "backup-danger-note", "{i18n::t(\"backup.replace_consequence\")}" }
                                button {
                                    class: "backup-btn danger",
                                    disabled: backup_busy,
                                    onclick: move |_| {
                                        if *busy.read() {
                                            return;
                                        }
                                        diag::log_modal("backup", "close");
                                        modal.set(None);
                                        let pend = pending.read().clone();
                                        pending.set(None);
                                        pending_pkg.set(None);
                                        pending_plan.set(None);
                                        if let Some(bytes) = pend {
                                            let fname = pending_name.read().clone();
                                            busy.set(true);
                                            spawn(async move {
                                                apply_import(bytes, fname, data, manifest, toast, gen).await;
                                                busy.set(false);
                                            });
                                        }
                                    },
                                    "{i18n::t(\"backup.import_replace\")}"
                                }
                            }
                            button {
                                class: "backup-btn secondary",
                                disabled: backup_busy,
                                onclick: move |_| close_backup_modal(
                                    modal, pending, pending_pkg,
                                    pending_plan, pending_md_plan, busy),
                                "{i18n::t(\"action.cancel\")}"
                            }
                        }
                    }
                }
            }
            if *export_auth.read() {
                crate::note_lock::AuthGate {
                    danger: false,
                    title: i18n::t("lock.backup_verify_title"),
                    subtitle: i18n::tf(
                        "lock.backup_locked_msg",
                        &[("n", &locked_n.to_string())],
                    ),
                    on_success: move |_| {
                        export_auth.set(false);
                        diag::log_modal("backup", "close");
                        modal.set(None);
                        start_backup_export(data, manifest, toast, busy);
                    },
                    // 取消保留确认表态（与 iOS 同档）：
                    // 只关门、modal/暂存不动，可重试。
                    on_cancel: move |_| {
                        export_auth.set(false);
                        diag::log("BACKUP", "backup export auth cancel retained src=note-lock");
                    },
                }
            }
            // 确认弹窗呈现期间底栏 toast 隐藏（线 BS
            // 同谓词：底悬浮层与确认面互斥）。
            if !status_text.is_empty() && modal.read().is_none() {
                // key = seq（非文案）：同文案重触发也重挂
                // （审计 G1）；计时到点由 Toast::show 卸载
                // （审计 G3）；形态为原版全宽条（审计 G2）。
                div { key: "{toast_seq}", class: "backup-toast",
                    role: if toast_kind == "error" { "alert" } else { "status" },
                    if toast_kind == "info" {
                        span { class: "backup-toast-spinner" }
                    } else if toast_kind == "success" {
                        span { class: "backup-toast-icon", dangerous_inner_html: "{crate::icons::svg_markup(\"check-circle\", 19, \"2.5\", \"var(--color-success-fg)\")}" }
                    } else {
                        span { class: "backup-toast-icon", dangerous_inner_html: "{crate::icons::svg_markup(\"x-circle\", 19, \"2.5\", \"var(--color-danger-fg)\")}" }
                    }
                    span { class: "backup-toast-text", "{status_text}" }
                }
            }
        }
    }
}

/// 确认后执行导入：全量替换（原版恢复语义）。用户可见的失败
/// 文案一律本地化、不带内部错误原文（审计 S7），原文只进
/// Diag；成败都记历史（审计 S5），成功条目 detail = 文件名
/// （原版 addHistoryEntry('restore','success',…, file.name)）。
async fn apply_import(
    bytes: Vec<u8>,
    file_name: String,
    mut data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    toast: Toast,
    mut gen: Signal<u32>,
) {
    toast.show_progress(i18n::t("status.importing"));
    yield_frame().await;
    // 解析走 core 流式读 + Blob 组装 sink（任务36）：
    // 逐条目增量解码、附件逐块合成 Blob，落库时
    // persist::save_all 按引用取 pkg.attachments 的
    // Blob 句柄直落 IDB，附件字节不整份驻留。
    let mut sink = crate::blobio::BlobSink;
    match read_backup_zip_migrated_from(std::io::Cursor::new(bytes.as_slice()), &mut sink) {
        Ok((pkg, _)) if !pkg.missing_attachments.is_empty() => {
            // 覆盖门（B-2）：与校验段同判据的落库前最后一
            // 道——声明附件缺条目整包拒绝、现有数据未动。
            diag::log("IMPORT", &format!("incomplete attachments missing={} ids={} src=settings", pkg.missing_attachments.len(), pkg.missing_attachments.join(",")));
            push_history("restore", false, &i18n::t("backup.hist_import_failed"), &file_name);
            toast.show("error", i18n::t("status.import_incomplete"));
        }
        Ok((mut pkg, mig)) => {
            // 导入即收口（fix_demo_backfill_after_import）：
            // 换入的库恰为备份内容，demo 补入问题由导入
            // 动作本身终结——序列化落盘前强制置真，随库
            // 同行（IDB 信封 / SQLite meta 双面），冷启
            // 永不在导入库上回填演示篇（与导入包自带旗
            // 无关：旧备份无此键同样收口）。
            pkg.backup.seed_demo_backfilled = true;
            // 混搭/同行追加同口径收口（fix_web_seed_
            // import_toast）：替换导入换入的库恰为备份
            // 内容，mix/studio 追加问题由导入动作本身
            // 终结——旧备份无此二键（旗恒假）时若只在
            // 空库盖戳，非空旧备份冷启会被追加两篇种
            // 子、把导入篇顶进折叠组（probe_seed_
            // placeholder 实测）。与 demo 旗同为无条
            // 件盖戳；存量库（非导入）追加路不变。
            pkg.backup.seed_mix_appended = true;
            pkg.backup.seed_studio_appended = true;
            // 导入经一次性迁移通道归一（去兼容第三步 D2、
            // 第四步收紧）：read_backup_zip_migrated_from 在
            // 模型解析前以原始 JSON 过 core::migrate，旧备
            // 份的旧形态字段在入口一次转原生形，落库与应用
            // 的都是归一后数据；avatars 等功能数据通道不触
            // 碰。命中才记 Diag。
            if mig.total_changes() > 0 {
                diag::log("IMPORT", &format!("migrated {}", mig.summary()));
            }
            diag::log("IMPORT", &format!("parsed entries={} expanded={}", pkg.stats.entries, pkg.stats.expanded_bytes));
            let memos_json = match serde_json::to_string(&pkg.backup) {
                Ok(s) => s,
                Err(e) => {
                    diag::log("IMPORT", &format!("serialize err: {e}"));
                    push_history("restore", false, &i18n::t("backup.hist_import_failed"), "");
                    toast.show("error", i18n::t("status.import_error"));
                    return;
                }
            };
            // manifest 落库的是模型序列化（原生形，第五步
            // 建模）：pkg.manifest 已在通道读入时归一，存量
            // 从此只有原生形，不再存导入原文。
            let manifest_json = serde_json::to_string(&pkg.manifest)
                .unwrap_or_else(|_| "{\"version\":1,\"attachments\":{}}".to_string());
            let (n, m) = (pkg.backup.memos.len(), pkg.attachments.len());
            if let Err(e) = persist::save_all(&memos_json, &manifest_json, &pkg.attachments).await {
                diag::log("IMPORT", &format!("save err: {e:?}"));
                push_history("restore", false, &i18n::t("backup.hist_import_failed"), "");
                // 存储不足明确报错（无上限口径：约束
                // 只来自介质，落盘单事务不半截）。
                toast.show("error", i18n::t(
                    if moment_core::attach::is_storage_full_msg(&format!("{e:?}")) {
                        "status.import_storage_full"
                    } else {
                        "status.import_error"
                    },
                ));
                return;
            }
            data.set(pkg.backup.clone());
            manifest.set(manifest_json);
            gen.set(gen() + 1);
            diag::log("IMPORT", &format!("ok memos={n} atts={m}"));
            push_history("restore", true, &i18n::t("backup.hist_restored"), &file_name);
            toast.show("success", i18n::tf("status.imported", &[("n", &n.to_string()), ("m", &m.to_string())]));
        }
        Err(e) => {
            diag::log("IMPORT", &format!("err: {e}"));
            push_history("restore", false, &i18n::t("backup.hist_import_failed"), &file_name);
            toast.show("error", i18n::t("status.import_invalid"));
        }
    }
}

/// MD 资产包导入落库（线 AM）：逐资产经入店漏斗
/// 去重入店 → 改写临时 fileId → 逐篇新增笔记
/// （永不替换/合并整库）。资产入店存储不足整笔
/// 中止、不建篇（已入店资产成孤儿待回收）。
/// 空库导入置 seed 旗防演示回填（与替换导入
/// 同纪律）。
async fn apply_md_import(
    plan: moment_core::MdImportPlan,
    mut data: Signal<BackupFile>,
    manifest: Signal<String>,
    toast: Toast,
    mut gen: Signal<u32>,
) {
    toast.show_progress(i18n::t("status.md_importing"));
    yield_frame().await;
    let now_ms = js_sys::Date::now() as i64;
    let Some(ts) = moment_core::Timestamp::from_millis(now_ms) else {
        diag::log("IMPORT", "md import invalid timestamp src=md-import");
        toast.show("error", i18n::t("status.md_import_invalid"));
        return;
    };
    let mut map: std::collections::HashMap<String, String> =
        std::collections::HashMap::new();
    for (idx, asset) in plan.assets.iter().enumerate() {
        let arr = js_sys::Uint8Array::from(asset.bytes.as_slice());
        let parts = js_sys::Array::new();
        parts.push(&arr);
        let opts = web_sys::BlobPropertyBag::new();
        opts.set_type(&asset.mime);
        let blob = match web_sys::Blob::new_with_u8_array_sequence_and_options(&parts, &opts) {
            Ok(b) => b,
            Err(e) => {
                diag::log("IMPORT", &format!("md import blob failed: {e:?} src=md-import"));
                toast.show("error", i18n::t("status.import_error"));
                return;
            }
        };
        let new_fid = format!("att-md-{now_ms}-{idx}");
        match crate::attach::store_attachment(manifest, &asset.name, &asset.mime, &blob, new_fid).await {
            Ok(stored) => {
                map.insert(asset.temp_id.clone(), stored.fid().to_string());
            }
            Err(crate::attach::StoreErr::StorageFull) => {
                diag::log("IMPORT", "md import storage full, aborted src=md-import");
                toast.show("error", i18n::t("status.import_storage_full"));
                return;
            }
            Err(e) => {
                let detail = match e {
                    crate::attach::StoreErr::Read(v) => format!("{v:?}"),
                    crate::attach::StoreErr::Put(v) => format!("{v:?}"),
                    crate::attach::StoreErr::StorageFull => "storage full".to_string(),
                };
                diag::log("IMPORT", &format!("md import store failed: {detail} src=md-import"));
                toast.show("error", i18n::t("status.import_error"));
                return;
            }
        }
    }
    let was_empty = data.read().memos.is_empty();
    let mut new_memos: Vec<moment_core::Memo> = Vec::new();
    let mut missing_total = 0usize;
    for (idx, doc) in plan.documents.iter().enumerate() {
        missing_total += doc.missing_count;
        let mut nodes = doc.doc.clone();
        moment_core::rewrite_md_import_file_ids(&mut nodes, &map);
        new_memos.push(moment_core::Memo {
            id: moment_core::Id(format!("{}", now_ms + idx as i64)),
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
        });
    }
    // 先落盘后入内存：保存失败不留内存/磁盘漂移。
    let mut envelope = persist::Envelope::of(&data.read());
    if was_empty {
        envelope.seed_demo_backfilled = true;
        envelope.seed_mix_appended = true;
        envelope.seed_studio_appended = true;
    }
    for memo in &new_memos {
        let delta = persist::MemoDelta {
            upsert: Some(memo.clone()),
            delete: None,
            avatars_changed: false,
            envelope: envelope.clone(),
        };
        if let Err(e) = persist::save_memo_delta(&delta).await {
            diag::log("IMPORT", &format!("md import save failed: {e:?} src=md-import"));
            toast.show("error", i18n::t(
                if moment_core::attach::is_storage_full_msg(&format!("{e:?}")) {
                    "status.import_storage_full"
                } else {
                    "status.import_error"
                },
            ));
            return;
        }
    }
    {
        let mut backup = data.write();
        backup.memos.extend(new_memos.iter().cloned());
        if was_empty {
            backup.seed_demo_backfilled = true;
            backup.seed_mix_appended = true;
            backup.seed_studio_appended = true;
        }
    }
    gen.set(gen() + 1);
    let images: usize = plan.documents.iter().map(|d| d.image_count).sum();
    diag::log("IMPORT", &format!(
        "md import ok notes={} images={} missing={} assets={} src=md-import",
        new_memos.len(),
        images,
        missing_total,
        plan.assets.len()
    ));
    if missing_total > 0 {
        toast.show("success", i18n::tf("status.md_imported_missing", &[
            ("n", &new_memos.len().to_string()),
            ("m", &images.to_string()),
            ("k", &missing_total.to_string()),
        ]));
    } else {
        toast.show("success", i18n::tf("status.md_imported", &[
            ("n", &new_memos.len().to_string()),
            ("m", &images.to_string()),
        ]));
    }
}

/// 导出组包（流式写面）：组装器定型条目先行，附件逐
/// id 取出喂入、喂完即弃。id 列出后取不到的个别附件
/// 跳过并记 Diag——旧 get_all_attachments 口径同样只
/// 带回取到的，语义不变。
async fn build_export_zip(
    backup: &BackupFile,
    manifest: &moment_core::Manifest,
    quarantine_raw: Option<&str>,
    att_ids: &[String],
) -> Result<Vec<u8>, moment_core::BackupZipError> {
    let mut writer = moment_core::BackupZipWriter::new(
        std::io::Cursor::new(Vec::new()),
        backup,
        manifest,
        quarantine_raw,
    )?;
    for id in att_ids {
        match persist::get_attachment_blob(id).await {
            Some(blob) => {
                // Blob stream 分块喂 writer（任务36）：
                // 逐块有界缓冲推入，附件不整份驻留；
                // 流读失败整笔导出失败（不产缺字节的
                // 半截包冒充成功）。
                writer.begin_attachment(id)?;
                let mut reader = crate::blobio::BlobReader::new(&blob);
                loop {
                    match reader.next().await {
                        Ok(Some(chunk)) => {
                            writer.write_attachment_chunk(&chunk)?;
                        }
                        Ok(None) => break,
                        Err(e) => {
                            diag::log(
                                "EXPORT",
                                &format!("attachment {id} stream read err: {e:?}"),
                            );
                            return Err(moment_core::BackupZipError::Io(
                                std::io::Error::new(
                                    std::io::ErrorKind::Other,
                                    format!("attachment stream read failed: {id}"),
                                ),
                            ));
                        }
                    }
                }
            }
            None => {
                diag::log(
                    "EXPORT",
                    &format!("attachment {id} listed but unreadable, skipped src=settings"),
                );
            }
        }
    }
    Ok(writer.finish()?.into_inner())
}

/// 确认后执行合并导入（P-05）：现库为底 + 计划插入
/// 篇/附件并入，清单与头像走 core 合并单点，合并后
/// 整份快照经 persist::save_all 落盘（与替换导入同
/// 一落盘面、双写镜像同路）。冲突篇现库版本不动、
/// 备份版以副本（新 id + 来源标记标题，计划内已变
/// 换）并入；附件字节冲突保留现库（计划不含其 id、
/// 并集以现库为底）。种子收口与替换导入同纪律：
/// 现库旗保留、合并前空库且有篇并入时置真。成败/
/// 历史/toast 口径与 apply_import 同形，历史
/// type = merge、标题走 backup.hist_merged。
async fn apply_merge_import(
    pkg: moment_core::BackupPackage<web_sys::Blob>,
    plan: moment_core::MergePlan,
    file_name: String,
    mut data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    toast: Toast,
    mut gen: Signal<u32>,
) {
    toast.show_progress(i18n::t("status.importing"));
    yield_frame().await;
    // 覆盖门（C3-6）：合并落库前同 require_complete 判
    // 据复核——校验段（validate incomplete）已拦一道，
    // 本门使 apply 本体不依赖调用方先行校验的约定，
    // 与 storage preview_merge_backup 单点同口径。缺口
    // 整笔拒绝、现库零改动。
    if !pkg.missing_attachments.is_empty() {
        diag::log(
            "IMPORT",
            &format!(
                "merge incomplete attachments missing={} ids={} src=settings",
                pkg.missing_attachments.len(),
                pkg.missing_attachments.join(",")
            ),
        );
        push_history(
            "merge",
            false,
            &i18n::t("backup.hist_import_failed"),
            &file_name,
        );
        toast.show("error", i18n::t("status.import_incomplete"));
        return;
    }
    let cur = data.read().clone();
    let mut merged = cur.clone();
    // 插入篇 id 与现库不重（计划口径）——seen 守卫
    // 只作呈现组装的防线，命中即跳过不覆盖现库。
    let mut seen: std::collections::BTreeSet<String> =
        merged.memos.iter().map(|m| m.id.to_string()).collect();
    for m in &plan.insert_memos {
        if seen.insert(m.id.to_string()) {
            merged.memos.push(m.clone());
        }
    }
    if cur.memos.is_empty() && !plan.insert_memos.is_empty() {
        merged.seed_demo_backfilled = true;
    }
    merged.seed_mix_appended =
        cur.seed_mix_appended || pkg.backup.seed_mix_appended;
    merged.seed_studio_appended =
        cur.seed_studio_appended || pkg.backup.seed_studio_appended;
    merged.avatars = moment_core::merged_avatars(
        cur.avatars.as_ref(),
        pkg.backup.avatars.as_ref(),
        &plan.avatar_rekeys,
    );
    let cur_manifest =
        moment_core::manifest_parse_lenient(&manifest.read())
            .unwrap_or_default();
    let merged_manifest =
        moment_core::merged_manifest(&cur_manifest, &pkg.manifest, &plan);
    // 附件并集：现库全量为底（字节冲突 id 因此保留
    // 现库字节），计划新 id 逐个补入（entry 不覆写）。
    // 现库全量经逐份取组装（2026-12-03 Web 合流批改
    // 写：get_all_attachments 已随线F 流式化退役）。
    // 并集以 Blob 句柄组装（任务36）：现库 Blob 直
    // 引、导入 Blob 直引，落库单事务直落本体。
    let mut att_map: std::collections::BTreeMap<String, web_sys::Blob> =
        std::collections::BTreeMap::new();
    for id in persist::attachment_ids().await {
        if let Some(b) = persist::get_attachment_blob(&id).await {
            att_map.insert(id, b);
        }
    }
    for id in &plan.insert_attachment_ids {
        if let Some(b) = pkg.attachments.get(id) {
            att_map.entry(id.clone()).or_insert_with(|| b.clone());
        }
    }
    let memos_json = match serde_json::to_string(&merged) {
        Ok(s) => s,
        Err(e) => {
            diag::log("IMPORT", &format!("merge serialize err: {e}"));
            push_history(
                "merge",
                false,
                &i18n::t("backup.hist_import_failed"),
                "",
            );
            toast.show("error", i18n::t("status.import_error"));
            return;
        }
    };
    let manifest_json = serde_json::to_string(&merged_manifest)
        .unwrap_or_else(|_| {
            "{\"version\":1,\"attachments\":{}}".to_string()
        });
    // 落盘按 B-8 引用化签名直传字节图（合流批并入
    // B-5/B-8 时改判：旧 Vec 收集转换退役）。
    if let Err(e) =
        persist::save_all(&memos_json, &manifest_json, &att_map).await
    {
        diag::log("IMPORT", &format!("merge save err: {e:?}"));
        push_history(
            "merge",
            false,
            &i18n::t("backup.hist_import_failed"),
            "",
        );
        toast.show("error", i18n::t(
            if moment_core::attach::is_storage_full_msg(&format!("{e:?}")) {
                "status.import_storage_full"
            } else {
                "status.import_error"
            },
        ));
        return;
    }
    let (a, c, m) = (
        plan.preview.new_memos.len(),
        plan.preview.conflicts.len(),
        plan.preview.new_attachment_ids.len(),
    );
    data.set(merged);
    manifest.set(manifest_json);
    gen.set(gen() + 1);
    diag::log(
        "IMPORT",
        &format!(
            "merge ok added={a} copies={c} identical={} atts_added={m}",
            plan.preview.identical_count
        ),
    );
    push_history(
        "merge",
        true,
        &i18n::t("backup.hist_merged"),
        &file_name,
    );
    toast.show(
        "success",
        i18n::tf(
            "status.merged",
            &[
                ("a", &a.to_string()),
                ("c", &c.to_string()),
                ("m", &m.to_string()),
            ],
        ),
    );
}

async fn handle_export(
    mut backup: BackupFile,
    manifest_json: String,
    toast: Toast,
) {
    toast.show_progress(i18n::t("export.exporting"));
    yield_frame().await;
    backup.exported_at = Some(Timestamp(crate::timeutil::now_iso()));
    // avatars 只在本篇头像功能写过时带出（editor pick_avatar 写
    // backup.avatars[memoId]，导入时随 BackupFile 整体落库，见
    // apply_import）。旧口径曾为与原版 buildBackupPayload 互通在
    // 无头像时强制填 {}——ZIP 转原生（D1 已拍板）后删除该强制键
    // （去兼容笔5）；avatars 字段与 storage 往返是头像功能的数据
    // 通道，不属兼容层，保留。
    // 流式组包（impl_backup_streaming_write）：附件 id
    // 先行列出（排序后与旧 BTreeMap 收集的条目序逐项一
    // 致），逐份取出喂入组装器、喂完即弃——附件不再全
    // 量驻留与整包字节同存；整包字节单份驻留是送出边
    // 界（Blob/分享）的固有形态。
    let mut att_ids = persist::attachment_ids().await;
    att_ids.sort();
    // manifest 模型直出（第五步）：应用内字符串应为导入/编辑
    // 写下的原生形，直解即中；旧版本存量原文经迁移通道宽容
    // 解析兜底，全坏回退空清单——导出不因清单存量形态失败。
    let manifest = match moment_core::manifest_parse_lenient(&manifest_json) {
        Some(m) => m,
        None => {
            // 清单回落记行（feat_web_diag_decision_coverage）：
            // 此前全坏回落空清单恒静默，导出缺附件登记读不出因。
            diag::log("EXPORT", "manifest parse failed, exporting with empty manifest src=settings");
            Default::default()
        }
    };
    // 隔离区原文附带导出（抢救路径）：存量加载隔离出的坏
    // 篇原文不在主库内，导出时以 quarantine.json 条目随包
    // 附带（导入侧忽略该条目、不放宽严格口径），原文因此
    // 能随备份离开设备。隔离区为空/坏形时不附带。
    let quarantine_raw = crate::idb::load_quarantine().await.filter(|s| {
        serde_json::from_str::<serde_json::Value>(s)
            .map(|v| v.as_array().map(|a| !a.is_empty()).unwrap_or(false))
            .unwrap_or(false)
    });
    let zip_result =
        build_export_zip(&backup, &manifest, quarantine_raw.as_deref(), &att_ids).await;
    match zip_result {
        Ok(bytes) => {
            diag::log("EXPORT", &format!("ok {}B atts={}", bytes.len(), att_ids.len()));
            if let Some(q) = &quarantine_raw {
                let n = serde_json::from_str::<serde_json::Value>(q)
                    .ok()
                    .and_then(|v| v.as_array().map(|a| a.len()))
                    .unwrap_or(0);
                diag::log(
                    "EXPORT",
                    &format!(
                        "quarantine.json attached entries={n} (isolated originals ride along)"
                    ),
                );
            }
            // 送出经备份 provider 边界（backup::BackupProvider，
            // 当前 FileProvider：优先系统分享面板，不支持/失败
            // 回落下载，用户取消则不送出）。成功记 type=export
            // 历史，「上次备份」取最近一条成功导出（谷歌 upload
            // 口径已随谷歌入口移除，见 BackupView 的
            // last_backup 推导）。
            let filename = export_filename();
            let provider = crate::backup::current();
            match provider.store(&filename, &bytes).await {
                crate::backup::StoreOutcome::Shared => {
                    // 原版条目：message「文件已分享」+ detail 文件名
                    push_history("export", true, &i18n::t("status.shared"), &filename);
                    toast.show("success", i18n::t("status.shared"));
                }
                crate::backup::StoreOutcome::Cancelled => {
                    diag::log("EXPORT", "share cancelled by user");
                    toast.dismiss();
                }
                crate::backup::StoreOutcome::Downloaded => {
                    // 原版条目：message「备份已下载」+ detail 文件名
                    push_history("export", true, &i18n::t("backup.hist_downloaded"), &filename);
                    toast.show("success", i18n::t("status.exported"));
                }
            }
        }
        Err(e) => {
            diag::log("EXPORT", &format!("err: {e}"));
            // 失败也记历史（审计 S5）；detail 不放内部错误原文
            push_history("export", false, &i18n::t("backup.hist_export_failed"), "");
            diag::log("BACKUP", &format!("export failed src=backup {e}")); toast.show("error", i18n::t("failtoast.export_failed"));
        }
    }
}

/// 占用出口：导出持有标签的 SQLite 真值快照（B-5 出
/// 口，用户 2026-12-09 裁定占用改读 SQLite——旧 IDB
/// 镜像导出随镜像停更退役）。场景 = 本标签被另一标签
/// 独占、应用未加载：经 persist 向持有标签请求真值快
/// 照（occupied_snapshot 通道），归一只在内存候选上
/// 做、不写回，把快照按现行备份包形制导出留底——不
/// 打开应用、不呈现可编辑面。与设置页常规导出的口径
/// 差：快照逐字导出（含回收中待删篇），不做待删过
/// 滤——产物是真值快照而非备份语义。成功回 (篇数,
/// 附件数, 包字节数)，失败回用户无关的短因串（原文
/// 只进 Diag）。持有者无应答回 Err（导出失败态，可重
/// 试）；回 Ok(None) = 快照篇数为零（持有者库为空）：
/// 空库不产出假备份，调用方以专属文案告知、与失败分
/// 开，不让用户误以为数据损坏。
pub async fn export_occupied_snapshot() -> Result<Option<(usize, usize, usize)>, String> {
    let Some((memos_json, manifest_json)) =
        crate::persist::request_holder_snapshot().await
    else {
        return Err("holder snapshot unavailable".to_string());
    };
    let hash = moment_core::fnv1a_64(memos_json.as_bytes());
    // 归一只在内存候选上做（与加载路径 normalize_stock_
    // value 同口径），坏篇隔离后严格解析；校验不过即失
    // 败，快照原文一行不动。
    let mut raw: serde_json::Value = serde_json::from_str(&memos_json)
        .map_err(|e| format!("snapshot parse: {e}"))?;
    let outcome = moment_core::migrate::normalize_stock_value(&mut raw);
    let mut backup: BackupFile =
        serde_json::from_value(raw).map_err(|e| format!("snapshot model: {e}"))?;
    if !outcome.quarantined.is_empty() {
        diag::log(
            "EXPORT",
            &format!(
                "snapshot export isolated={} (originals stay in holder library)",
                outcome.quarantined.len()
            ),
        );
    }
    backup.exported_at = Some(Timestamp(crate::timeutil::now_iso()));
    // 附件面随线F 流式化对正（合流批并入 B-5 时改判）：
    // get_all_attachments 已退役，改走在册 id 清单逐份
    // 探取（附件字节恒在 IDB 店、占用态可达）；取不到
    // 的个别附件不入包（旧整表口径同样只带回取到的，
    // 语义不变），计数以实取为准。
    let mut att_ids: Vec<String> = Vec::new();
    for id in persist::attachment_ids().await {
        if persist::get_attachment_blob(&id).await.is_some() {
            att_ids.push(id);
        }
    }
    let manifest = moment_core::manifest_parse_lenient(&manifest_json).unwrap_or_default();
    let mut quarantine_entries: Vec<serde_json::Value> = crate::idb::load_quarantine()
        .await
        .and_then(|s| serde_json::from_str::<serde_json::Value>(&s).ok())
        .and_then(|v| v.as_array().cloned())
        .unwrap_or_default();
    // 本次内存归一新隔离的坏篇原文一并随包（与存量隔离
    // 区同形合并）：真值快照不静默丢篇，原文以
    // quarantine.json 条目离开设备（导入侧忽略该条目）。
    quarantine_entries.extend(outcome.quarantined.iter().cloned());
    let quarantine_raw = if quarantine_entries.is_empty() {
        None
    } else {
        Some(serde_json::to_string(&quarantine_entries).unwrap_or_default())
    };
    // 空库快照不产假备份（Ok(None) 专属态，见头注）。
    if backup.memos.is_empty() {
        diag::log("EXPORT", "snapshot empty: holder library has no memos");
        return Ok(None);
    }
    // 组包走线F 流式写面（build_export_zip 与设置页常
    // 规导出同点）：定型条目 + 隔离区原文 + 附件逐份喂
    // 入；旧整包 write_backup_zip(_with_quarantine) 已
    // 随线F 退役，产物条目序/压缩口径同形。
    let bytes = build_export_zip(
        &backup,
        &manifest,
        quarantine_raw.as_deref(),
        &att_ids,
    )
    .await
    .map_err(|e| format!("snapshot zip: {e}"))?;
    let (n, m, size) = (backup.memos.len(), att_ids.len(), bytes.len());
    let filename = export_filename();
    let provider = crate::backup::current();
    match provider.store(&filename, &bytes).await {
        crate::backup::StoreOutcome::Shared | crate::backup::StoreOutcome::Downloaded => {
            diag::log(
                "EXPORT",
                &format!("snapshot ok memos={n} atts={m} bytes={size} fnv={hash:016x}"),
            );
            Ok(Some((n, m, size)))
        }
        crate::backup::StoreOutcome::Cancelled => {
            diag::log("EXPORT", "snapshot share cancelled by user");
            Err("cancelled".to_string())
        }
    }
}

/// 历史条目时间戳格式（原版 BackupView 渲染段）：本地时间
/// YYYY-MM-DD HH:MM，月/日/时/分补零。
fn format_history_ts(iso: &str) -> String {
    if iso.is_empty() {
        return String::new();
    }
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_str(iso));
    crate::timeutil::format_local_datetime(&d)
}

/// 导出文件名（批四本地化）：前缀认五语
/// backup.export_filename_prefix，日期认
/// 本地日期（旧 UTC 日期在东八区凌晨差一天
/// +中文前缀恒定退役）。同日多次同名不去重。
fn export_filename() -> String {
    let d = js_sys::Date::new_0();
    format!(
        "{}_{:04}-{:02}-{:02}.zip",
        i18n::t("backup.export_filename_prefix"),
        d.get_full_year() as i64,
        d.get_month() + 1,
        d.get_date()
    )
}

/// 「上次备份」时间格式化（原版 BackupView.js:83-110）：
/// 今天/昨天 + 时间，或 M/D + 时间；时间部分 24h 制 HH:MM
/// （时分补零）、12h 制 上午/下午 h:MM。
fn format_last_backup(iso: &str) -> String {
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_str(iso));
    let now = js_sys::Date::new_0();
    let day_of = |dt: &js_sys::Date| {
        crate::timeutil::days_from_civil(
            dt.get_full_year() as i64,
            dt.get_month() as i64 + 1,
            dt.get_date() as i64,
        )
    };
    let diff = day_of(&now) - day_of(&d);
    let h = d.get_hours();
    let min = d.get_minutes();
    let time = if crate::list::is_24h() {
        format!("{h:02}:{min:02}")
    } else {
        let (ampm, h12) = if h < 12 {
            (i18n::t("time.am"), h % 12)
        } else {
            (i18n::t("time.pm"), h % 12)
        };
        let h12 = if h12 == 0 { 12 } else { h12 };
        format!("{ampm} {h12}:{min:02}")
    };
    if diff <= 0 {
        format!("{} {time}", i18n::t("group.today"))
    } else if diff == 1 {
        format!("{} {time}", i18n::t("group.yesterday"))
    } else {
        format!("{}/{} {time}", d.get_month() + 1, d.get_date())
    }
}

#[cfg(test)]
mod freshness_tests {
    use super::freshness_state;

    const DAY: i64 = 86_400_000;

    #[test]
    fn never_exported_no_stale() {
        assert_eq!(freshness_state(None, Some(100 * DAY), 200 * DAY), (None, false));
    }

    #[test]
    fn recent_export_not_stale() {
        // 3 天前导出、其后有编辑：未超 7 天不警示
        assert_eq!(
            freshness_state(Some(97 * DAY), Some(99 * DAY), 100 * DAY),
            (Some(3), false)
        );
    }

    #[test]
    fn old_export_without_edits_not_stale() {
        // 30 天前导出、其后无编辑（编辑时刻早于导出）：不扰民
        assert_eq!(
            freshness_state(Some(70 * DAY), Some(60 * DAY), 100 * DAY),
            (Some(30), false)
        );
    }

    #[test]
    fn old_export_with_edits_is_stale() {
        assert_eq!(
            freshness_state(Some(90 * DAY), Some(99 * DAY), 100 * DAY),
            (Some(10), true)
        );
    }

    #[test]
    fn boundary_seven_days_not_stale_eight_is() {
        assert_eq!(
            freshness_state(Some(93 * DAY), Some(99 * DAY), 100 * DAY),
            (Some(7), false)
        );
        assert_eq!(
            freshness_state(Some(92 * DAY), Some(99 * DAY), 100 * DAY),
            (Some(8), true)
        );
    }
}
