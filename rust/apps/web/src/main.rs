//! 此刻 · Rust Web（Dioxus / DOM 路线）：
//! 真实数据闭环——备份 ZIP 导入（core 校验）→ IndexedDB 持久
//! → 列表/搜索 → 块编辑器 → 备份 ZIP 导出。
//! 首次打开以真实样本数据播种，导入后全量替换（原版恢复语义）。
//! 页面结构与度量对原版逐项复刻（见各模块注释）。
// 种子金标 json! 全集（8 篇）宏展开深度超默认限。
#![recursion_limit = "256"]

mod attach;
mod backup;
mod blobio;
mod blocks;
// 卡片样式生效单点（选择键所指件，正文/导出
// 同认）+ 二期域名族解析（docs/CARD-LAYOUT-HOSTS.md）。
#[allow(dead_code)]
mod block_layout_hosts;
mod card_layout_hosts;
mod diag;
// 导出主题生效单点（选择键所指件，详情/导出
// 同认，docs/EXPORT-THEME.md）。
mod export_theme_hosts;
mod dualwatch;
mod editor;
mod editor_asset;
mod failtoast;
mod guide;
mod icon_pack;
mod icons;
mod idb;
mod i18n;
mod imgsize;
mod imgzoom;
mod list;
mod new_note;
// 首页笔记卡样式生效单点（选择键所指件，
// 容器类单点派生、逐卡零解析）。
mod note_card_layout;
mod note_lock;
mod note_lock_gate;
mod note_lock_admin;
mod occupied_snapshot;
mod persist;
mod plugin_host;
mod recycle;
mod settings;
mod share;
mod splash;
#[cfg(feature = "sqlite-backend")]
mod tab_lock;
mod timeutil;
mod warmup;
mod weather;
mod wiki;

use dioxus::prelude::*;
use std::collections::HashSet;
use moment_core::{BackupFile, Memo};
use wasm_bindgen::JsCast;

const EMPTY_MANIFEST: &str = "{\"version\":1,\"attachments\":{}}";

/// 样式按模块拆分（styles/ 目录，对齐原版 styles 的组织）：
/// tokens.css 设计令牌（含深色令牌组）/ base.css 基础+列表 /
/// splash.css 开屏页（Dioxus 页面，见 splash.rs）内嵌主
/// wasm；panels.css 功能页（子页首帧关键样式）同内嵌
/// ——随资产延后会致子页首入无样式跳变（真机实证）；
/// editor.css 编辑器+块渲染随 JS 桥外置指纹资产延后
/// 注入（B 件分片，见
/// editor_asset.rs，占位 style#mn-editor-css 在 App 根）。
/// 组件里禁止再堆内联样式；动态值只走 CSS 变量注入。
/// 装载走 build.rs 的 OUT_DIR 副本：源文件保留注释文档，
/// 副本已剥注释（级联语义零变，见 build.rs 与 slim 报告）。
const CSS: &str = concat!(
    include_str!(concat!(env!("OUT_DIR"), "/tokens.css")),
    include_str!(concat!(env!("OUT_DIR"), "/base.css")),
    include_str!(concat!(env!("OUT_DIR"), "/splash.css")),
    include_str!(concat!(env!("OUT_DIR"), "/panels.css")),
);

fn main() {
    // Panic 取证钩最先装：panic=abort 下钩是唯一能在
    // trap 前同步落盘 panic 出处的通道（见 diag.rs）。
    diag::install_panic_hook();
    diag::init();
    diag::log("APP", "start");
    // 清 #main 占位：dioxus::launch 只往 #main 追加根节点、
    // 不清已有子节点（开屏页化后 #main 出厂为空、本清为
    // 宿主残留防御，行为不变）。
    if let Some(el) = web_sys::window()
        .and_then(|w| w.document())
        .and_then(|d| d.get_element_by_id("main"))
    {
        el.set_inner_html("");
    }
    dioxus::launch(App);
}

/// 安全区探针：用一个临时元素的 env() padding 读四边 inset，
/// 连同 inner/vv 尺寸与 standalone 态打进 Diag（标签 SAFE）。
/// 列表滚动监听的一次性注册（见 App 内注释）：JS 侧 rAF 合并
/// 回送 window.scrollY，写回 scroll_y 信号（0.5px 去重）。
fn spawn_list_scroll_listener(mut scroll_y: Signal<f64>) {
    use dioxus::prelude::*;
    spawn(async move {
        let mut eval = document::eval(
            "if (window.__mnListScrollCleanup) window.__mnListScrollCleanup();\
             let raf = 0;\
             const onScroll = () => {\
               if (raf) return;\
               raf = requestAnimationFrame(() => { raf = 0; dioxus.send(window.scrollY); });\
             };\
             window.addEventListener('scroll', onScroll, { passive: true });\
             window.__mnListScrollCleanup = () => {\
               window.removeEventListener('scroll', onScroll);\
               if (raf) cancelAnimationFrame(raf);\
               window.__mnListScrollCleanup = null;\
             };\
             dioxus.send(window.scrollY);",
        );
        while let Ok(v) = eval.recv::<f64>().await {
            // PERF（fix_editor_scroll_perf，2026-12-11）：
            // scroll_y 唯一渲染消费是标题收缩进度
            // (y/30).clamp(0,1)，30px 后恒饱和；旧口径
            // 逐帧 set 精确值使 App 全组件随滚动重渲染。
            // 只存钳制值、仅变化时 set，进度逐值等价；
            // 滚动位恢复走 window_scroll() 直读、不经
            // 本信号。
            let eff = v.clamp(0.0, 30.0);
            if (eff - *scroll_y.peek()).abs() > 0.5 {
                scroll_y.set(eff);
            }
        }
    });
}

/// 外观偏好单源（feat_web_theme_toggle）：三档
/// system/light/dark，localStorage moment_theme_v1
/// 持久；documentElement data-theme 属性为运行时
/// 真值（light/dark 在位、system 缺席）——CSS 暗块
/// 经 build.rs 展开认此属性（守卫版+强制深版），
/// index 首帧脚本同键预置防闪。设置页分段经
/// set_theme_pref 落地并广播 mn-theme-change，
/// App/编辑器 scheme 监听同路 bump 重派生。
pub(crate) fn theme_pref() -> &'static str {
    let stored = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| s.get_item("moment_theme_v1").ok().flatten());
    match stored.as_deref() {
        Some("light") => "light",
        Some("dark") => "dark",
        _ => "system",
    }
}

/// 偏好落地：属性 + 持久 + 广播（不广播版供启动
/// 对齐 index 预置与存量值，监听尚未注册）。
pub(crate) fn apply_theme_pref(pref: &str, broadcast: bool) {
    let Some(w) = web_sys::window() else { return };
    if let Some(el) = w.document().and_then(|d| d.document_element()) {
        match pref {
            "light" | "dark" => {
                let _ = el.set_attribute("data-theme", pref);
            }
            _ => {
                let _ = el.remove_attribute("data-theme");
            }
        }
    }
    if let Some(s) = w.local_storage().ok().flatten() {
        let _ = s.set_item("moment_theme_v1", pref);
    }
    if broadcast {
        if let Ok(ev) = web_sys::Event::new("mn-theme-change") {
            let _ = w.dispatch_event(&ev);
        }
        diag::log("APP", &format!("theme pref={pref} src=settings"));
    }
}

/// 当前生效配色（data-theme 优先于系统，与 editor::
/// is_dark_mode 同口径单源在此）。根色派生输入摘要、
/// 开屏/列表/插件深浅判定全认此口径。
pub(crate) fn scheme_is_dark() -> bool {
    let Some(w) = web_sys::window() else {
        return false;
    };
    if let Some(el) = w.document().and_then(|d| d.document_element()) {
        match el.get_attribute("data-theme").as_deref() {
            Some("dark") => return true,
            Some("light") => return false,
            _ => {}
        }
    }
    w.match_media("(prefers-color-scheme: dark)")
        .ok()
        .flatten()
        .map(|m| m.matches())
        .unwrap_or(false)
}

/// 深浅模式监听（App 生命周期常驻）：系统深浅切换时 bump
/// scheme_tick，驱动根背景重派生（编辑器自定义色深色下压暗）
/// 与相关重渲染。App 永不卸载，spawn 依附 App 作用域安全。
fn spawn_scheme_listener(mut scheme_tick: Signal<u32>) {
    use dioxus::prelude::*;
    // 启动对齐：index 首帧脚本已按 moment_theme_v1
    // 预置 data-theme，此处同值重申（旧 index 缓存
    // 无预置时由应用补齐，属性与持久恒一致）。
    apply_theme_pref(theme_pref(), false);
    spawn(async move {
        let mut eval = document::eval(
            "const mq = window.matchMedia('(prefers-color-scheme: dark)'); \
             mq.addEventListener('change', () => dioxus.send('scheme')); \
             window.addEventListener('mn-theme-change', () => dioxus.send('scheme')); \
             dioxus.send('ready');",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            // 只对真实翻转 bump：'ready' 是注册回执，不算一次
            // 方案变化（误 bump 会让玻璃胶囊在启动后无谓重挂载
            // 一次）。翻转时 bump 触发 App 重渲染（渲染体消费
            // scheme_gen）+ 根背景 effect 重派生，同帧完成。
            if msg == "scheme" {
                let next = scheme_tick.read().wrapping_add(1);
                scheme_tick.set(next);
                diag::log("APP", &format!("scheme flip gen={next} (glass remount)"));
            }
        }
    });
}

/// 网格形态监听（线 CW）：谓词与 base.css 网格媒体
/// 同源（≥600 或横屏高≤560），翻转时驱动首页折叠
/// 机制整替——网格形态不折叠（折叠是列表密度呈现，
/// 网格方卡已是紧凑面，折叠把整组压成一格使宽屏
/// 网格退化单列左置）；列表形态折叠口径不变。
/// Diag 决策行记翻转（grid 判定 → 折叠去向）。
fn spawn_grid_mode_listener(mut grid_mode: Signal<bool>) {
    use dioxus::prelude::*;
    spawn(async move {
        let mut eval = document::eval(
            "const mq = window.matchMedia('(min-width: 600px), (orientation: landscape) and (max-height: 560px)'); \
             dioxus.send('grid=' + mq.matches); \
             mq.addEventListener('change', (e) => dioxus.send('grid=' + e.matches));",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            if let Some(v) = msg.strip_prefix("grid=") {
                let on = v == "true";
                if on != *grid_mode.peek() {
                    grid_mode.set(on);
                    diag::log(
                        "HOME",
                        &format!(
                            "grid mode={} fold={} verdict={} why=wide-grid-density src=boot",
                            if on { "grid" } else { "list" },
                            if on { "off" } else { "on" },
                            if on { "groups-expand" } else { "groups-fold" }
                        ),
                    );
                }
            }
        }
    });
}

/// 方案代际重挂载边界（深色切换玻璃根治的收敛形态）：四个独立
/// 玻璃胶囊各自做成边界组件——组件自身订阅 scheme_tick，翻转时
/// 只有该组件重渲染，并以代际为键重挂其根节点，玻璃背板层在新
/// 方案下首次合成。键只出现在各组件自己的模板内，不进 App 根
/// 片段：根片段挂键曾使翻转连带重挂载整棵列表子树、重置左滑
/// 开启态（探针 expando 实证：翻转后行与按钮节点全部换新；
/// 原版列表不随方案翻转重渲染、开启态保持）。边界组件不产生
/// 额外 DOM 节点，结构与原口径逐一对应。
#[component]
fn CompactTitle(
    scheme_tick: Signal<u32>,
    on_open_settings: EventHandler<()>,
    compact: bool,
) -> Element {
    let gen = *scheme_tick.read();
    let vis = if compact { "visible" } else { "hidden" };
    let op = if compact { 1.0 } else { 0.0 };
    rsx! {
        // 单元素键控迭代：key 只在动态节点位置生效，静态单根
        // 模板上挂 key 不重挂（探针实证——同批的 SearchCapsule/
        // AvatarContent 因根带条件分支属动态位置而生效）；以
        // once(gen) 把根放进键控列表位置，代际变化即换新节点。
        for g in std::iter::once(gen) {
            div {
                key: "{g}",
                class: "page-title compact",
                style: "visibility:{vis};opacity:{op};pointer-events:auto;cursor:pointer;width:fit-content;margin:0 auto;",
                onclick: move |_| on_open_settings.call(()),
                "{i18n::t(\"app.title\")}"
            }
        }
    }
}

/// 标题头像边界：把方案代际传给 AvatarContent，由其落键到根
/// 元素重挂（组件调用处挂键不重挂子组件根节点，见 list.rs
/// AvatarContent 注释），不引入额外节点。
#[component]
fn KeyedAvatar(
    scheme_tick: Signal<u32>,
    avatar_gen: Signal<u32>,
) -> Element {
    let gen = *scheme_tick.read();
    let src_gen = *avatar_gen.read();
    rsx! {
        list::AvatarContent { remount_gen: gen, src_gen }
    }
}

/// 横屏贴键盘胶囊的键盘高监听（用户 2026-12-11
/// 按 iOS 手机横屏同款）：仅手机横屏媒体命中且
/// 面板展开时装 visualViewport 监听写 --search-kb，
/// 收起即卸监听清变量；竖屏原地展开恒不写入
/// （线 D 负对照口径保留）。软键盘在 Web 无原生
/// 键盘帧事件，visualViewport 是能力边界内同款
/// 语义（胶囊底距键盘顶 1px）。附件栏预留与编辑器
/// vvBand 同口径（2026-12-23 系统对齐收敛：裸 vv
/// 不扣预留时胶囊压进 iOS 附件栏；kb≥120 且 iOS
/// 设备面预留 56，与 core.js accessoryReserve 同值）。
fn search_kb_watch(on: bool) {
    let js = if on {
        "const mq = matchMedia('(orientation: landscape) and (max-height: 560px) and (pointer: coarse)'); \
         if (mq.matches && window.visualViewport && !window.__mnSearchKb) { \
           const vv = window.visualViewport; \
           const f = () => { const kb = Math.max(0, innerHeight - (vv.height + vv.offsetTop)); \
             const ua = navigator.userAgent || ''; const plat = navigator.platform || ''; \
             const ios = /iPhone|iPad|iPod/.test(ua + plat) \
               || (/Macintosh|MacIntel/.test(ua + plat) && (navigator.maxTouchPoints || 0) > 1); \
             document.documentElement.style.setProperty('--search-kb', \
               (kb + (kb >= 120 && ios ? 56 : 0)) + 'px'); }; \
           f(); vv.addEventListener('resize', f); vv.addEventListener('scroll', f); \
           window.__mnSearchKb = () => { vv.removeEventListener('resize', f); \
             vv.removeEventListener('scroll', f); \
             document.documentElement.style.removeProperty('--search-kb'); \
             window.__mnSearchKb = null; }; \
           dioxus.send('landscape'); } else { dioxus.send('inline'); }"
    } else {
        "if (window.__mnSearchKb) window.__mnSearchKb(); dioxus.send(null);"
    };
    spawn(async move {
        let mut eval = document::eval(js);
        if let Ok(form) = eval.recv::<String>().await {
            diag::trace("HOME", &format!("search form={form} (web)"));
        }
    });
}

/// 搜索面板外轻点收起（线 N，2026-12-11 内置浏览器
/// 竖屏实测：Esc 可收、点空白不收）。原收起只靠
/// input onblur——Chromium 点空白移焦触发 blur，
/// iOS Safari/WebKit 点非可聚焦空白不移焦、无 blur，
/// 两环境不一致。收起判定改指针落点单源：面板外
/// pointerdown→up 位移 ≤10px 的轻点即收起（拖动
/// 滚动位移超阈不收、不抢滚动手势；面板内交互
/// 不误伤；卡片点按的 click 照常到达）。onblur
/// 保留作键盘移焦路，两路同收口 search_open。
fn spawn_search_outside_dismiss(mut search_open: Signal<bool>) {
    spawn(async move {
        let mut eval = document::eval(
            "if (window.__mnSearchDismissCleanup) window.__mnSearchDismissCleanup();\
             let down = null;\
             const outside = (e) => { const p = document.querySelector('.glass-search-panel');\
               return !!p && !(e.target instanceof Element && e.target.closest('.glass-search-panel')); };\
             const onDown = (e) => { down = outside(e)\
               ? { id: e.pointerId, x: e.clientX, y: e.clientY, t: performance.now() } : null; };\
             const onUp = (e) => { if (!down || e.pointerId !== down.id) return;\
               const tap = Math.hypot(e.clientX - down.x, e.clientY - down.y) <= 10\
                 && performance.now() - down.t <= 600 && outside(e);\
               down = null; if (tap) dioxus.send('outside-tap'); };\
             const onCancel = () => { down = null; };\
             document.addEventListener('pointerdown', onDown, true);\
             document.addEventListener('pointerup', onUp, true);\
             document.addEventListener('pointercancel', onCancel, true);\
             window.__mnSearchDismissCleanup = () => {\
               document.removeEventListener('pointerdown', onDown, true);\
               document.removeEventListener('pointerup', onUp, true);\
               document.removeEventListener('pointercancel', onCancel, true);\
               window.__mnSearchDismissCleanup = null;\
             };",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            if msg == "outside-tap" && *search_open.read() {
                search_kb_watch(false);
                search_open.set(false);
                diag::trace("HOME", "search dismiss=outside-tap (web)");
            }
        }
    });
}

/// 搜索胶囊边界（面板/触发二态）：根节点以代际为键重挂。
/// 静态声明已归 .glass-search-panel/.glass-search-trigger 类
/// 规则（base.css），内联只留随滚动折叠态变化的
/// opacity/visibility。
#[component]
fn SearchCapsule(
    scheme_tick: Signal<u32>,
    mut search_open: Signal<bool>,
    mut query: Signal<String>,
    compact: bool,
) -> Element {
    use_hook(move || spawn_search_outside_dismiss(search_open));
    let gen = *scheme_tick.read();
    let open = *search_open.read();
    let vis_h = if compact { "hidden" } else { "visible" };
    let op_nc = if compact { 0.0 } else { 1.0 };
    rsx! {
        if open {
            div {
                key: "{gen}",
                class: "glass-search-panel",
                style: "opacity:{op_nc};visibility:{vis_h};",
                span { dangerous_inner_html: "{icons::search_markup(18)}" }
                input {
                    class: "glass-search-input",
                    placeholder: "{i18n::t(\"search.placeholder\")}",
                    value: "{query}",
                    oninput: move |e| query.set(e.value()),
                    onblur: move |_| {
                        search_kb_watch(false);
                        search_open.set(false);
                    },
                    onkeydown: move |e| {
                        if e.key() == Key::Escape {
                            search_kb_watch(false);
                            search_open.set(false);
                        }
                    },
                    onmounted: move |e| {
                        search_kb_watch(true);
                        spawn(async move {
                            let _ = e.set_focus(true).await;
                        });
                    },
                }
            }
        } else {
            button {
                key: "{gen}",
                class: "glass-search-trigger",
                r#type: "button",
                onclick: move |_| search_open.set(true),
                style: "opacity:{op_nc};visibility:{vis_h};",
                span { dangerous_inner_html: "{icons::search_markup(20)}" }
                span { style: "font-size:var(--font-14);color:var(--glass-label-color);letter-spacing:-0.1px;", "{i18n::t(\"search.trigger\")}" }
            }
        }
    }
}

/// 颜色字符串 → "r,g,b" 三元组（#rgb/#rrggbb/rgb()/rgba()）。
/// effective_bg 的输出恒为 #rrggbb；导入数据里的 bgColor 若为
/// 其他写法也尽量解析，解析不了返回 None（渐变层回落方案默认）。
fn color_to_rgb_triplet(color: &str) -> Option<String> {
    let c = color.trim();
    if let Some(h) = c.strip_prefix('#') {
        let ch = |s: &str| u8::from_str_radix(s, 16).ok();
        return match h.len() {
            6 if h.chars().all(|x| x.is_ascii_hexdigit()) => Some(format!(
                "{},{},{}",
                ch(&h[0..2])?,
                ch(&h[2..4])?,
                ch(&h[4..6])?
            )),
            3 if h.chars().all(|x| x.is_ascii_hexdigit()) => {
                let mut it = h.chars();
                let (r, g, b) = (it.next()?, it.next()?, it.next()?);
                Some(format!(
                    "{},{},{}",
                    ch(&r.to_string().repeat(2))?,
                    ch(&g.to_string().repeat(2))?,
                    ch(&b.to_string().repeat(2))?
                ))
            }
            _ => None,
        };
    }
    let inner = c
        .strip_prefix("rgba(")
        .or_else(|| c.strip_prefix("rgb("))?
        .strip_suffix(')')?;
    let parts: Vec<&str> = inner.split(',').collect();
    if parts.len() >= 3 {
        let v: Option<Vec<u8>> = parts[..3]
            .iter()
            .map(|p| p.trim().parse::<u8>().ok())
            .collect();
        return v.map(|v| format!("{},{},{}", v[0], v[1], v[2]));
    }
    None
}

/// 根背景单次写入（web_sys 同步直调，无异步面）。写入分两
/// 路：【权威路径】html 与 body 的内联 style.backgroundColor
/// 直写（原版 editor.js:617-636 同款机制：设值直写、清理置
/// ''）——画布与视口外带区由浏览器按根元素背景绘制，内联
/// 样式变更是设备实证能触发带区重绘的路径；仅经 CSS 变量
/// 驱动根背景时 WebKit 不重绘带区、锁存陈旧采样（2026-11-23
/// 真机定案：变量撤净、html/body computed 均已回落列表色、
/// VARMUT/LATE 无任何复写，眼见顶部实心栏仍为编辑色——栏
/// 不在文档内，是带区对变量驱动变更的陈旧采样）。【同步镜
/// 像】:root 变量 --mn-root-bg（及 --mn-root-rgb 三元组）同
/// 值写入：base.css 的 html/body 规则以它为内联未设时的默
/// 认层，验收探针与 Diag 亦读它作页内同步与量测面；内联在
/// 场时以内联为准（优先级更高），两路同值不存在分叉。
/// 【铬面分发】写入后同拍 distribute_theme_color()：
/// 读 body 计算底（即本次落地真值）创建/写入 theme-
/// color meta——铬面三面（html/body/theme-color）自此
/// 只有本函数一个值源（分发职责原在外壳管理器，
/// feat_web_splash_rust_page 收编入应用；开屏期本函数
/// 不被调用、meta 保持缺席，根单色由 apply_root_splash
/// 直写并经画布传播承载）。
/// body::before 顶带渐隐是 base.css 基础规则，相对色
/// 消费本变量（页面色即时应用、只改 alpha，无深浅分支；
/// 不支持相对色时回落恒白/恒黑兜底段）；编辑器曾另有
/// #body-before-bg
/// 改写装置消费 --mn-root-rgb，已整套移除（见 editor.rs
/// scheme effect 注）。
/// None = 两路全清：内联 backgroundColor 清空、变量撤除，
/// 各层回落 var(--primary-bg)（根页面色）。
/// 调用方：App 派生 effect（权威/兜底：页面状态一变必然重派
/// 生，无清理步可失效）+ 各转变的发起任务同步先行写入同一值
/// （打开备忘 open_memo、关闭 on_close、编辑页换色 set_bg、
/// 深浅切换的编辑器 scheme 处理）——发起任务里先写、渲染与
/// effect 随后重申同值，慢设备上渲染分帧也不会闪旧色。
/// 返回列表顶部白带的根治在 Nav 的提交语义（编辑器离页窗
/// 口内页面状态不提交、根色与离页层自有底同值），不在写入
/// 时机，见 App 派生 effect 长注的定案段。
/// 根色写入失败留痕（ROOTERR）：apply_root_bg 的 set/remove
/// 原以 `let _ =` 吞错——写入失败时根色静默不动、日志却记成
/// 功，是「意图与实值脱节」的一类盲区；现仅失败时记一行。
fn root_err<T>(res: Result<T, wasm_bindgen::JsValue>, op: &str, val: &str) {
    if let Err(e) = res {
        let msg = js_sys::Reflect::get(&e, &"message".into())
            .ok()
            .and_then(|m| m.as_string())
            .unwrap_or_else(|| "js error".to_string());
        diag::log("APP", &format!("ROOTERR {op} val={val} err={msg}"));
    }
}

/// 根页面色令牌双值（tokens.css --primary-bg 浅/深，
/// verify_rustweb 锁逐值对账）：根色 None（回落根页面
/// 色）时 theme-color 按 media 分值写入——浏览器按当前
/// scheme 取生效者，scheme 翻转即时生效、不靠 change
/// 事件重分发（fir 等 WebKit 壳 change 事件不达时旧双
/// meta 同值形态顶/底栏停旧色、刷新才正，用户
/// 2026-12-11 真机占用页实报）。
const ROOT_BG_LIGHT: &str = "#DAE3F0";
const ROOT_BG_DARK: &str = "#000000";

/// theme-color 分发（feat_web_splash_rust_page 收编，原外壳
/// __mnChrome.claim 的分发职责）：apply_root_bg 落地同拍在
/// 此创建/写入 theme-color meta——index 已无静态 meta（开屏
/// 期保持缺席、根单色经画布传播承载），单值根色存在时才由
/// 本函数落地（这即 claim 的结构定义）。分发值 = body 计算
/// 底回读（getComputedStyle 强制同步重算：其输入——body 内
/// 联 backgroundColor 与 --mn-root-bg 变量——均由
/// apply_root_bg 在同任务内先行写定，回读即落地真值；外壳
/// 时代的次帧重分发守的是 data-mn-chrome 属性规则级联，
/// 该级联已随外壳退役，无异步输入残留，故单拍同步分发即
/// 完备）。双 meta 按 media 分工（light/dark 同值写入，与
/// 旧 claim 的双 meta 形态同），浏览器按当前 scheme 取生
/// 效者；scheme 翻转经 scheme_tick 重派生再分发。
fn distribute_theme_color(color: Option<&str>) {
    let Some(w) = web_sys::window() else { return };
    let Some(d) = w.document() else { return };
    let Some(body) = d.body() else { return };
    let body_el: &web_sys::Element = body.as_ref();
    let Ok(Some(cs)) = w.get_computed_style(body_el) else {
        return;
    };
    let Ok(bgc) = cs.get_property_value("background-color") else {
        return;
    };
    let Some(hex) = rgb_str_to_hex(&bgc) else { return };
    // None（根页面色）：跟随系统双 meta 分值、强制
    // 档双 meta 同强制值（浏览器按系统 media 取生效
    // 者，强制档下两路同值才不被系统盖回）；Some
    // （单值根色，已按当前 scheme 派生）双 meta 同值。
    let pair: [(&str, &str); 2] = match color {
        None => match theme_pref() {
            "light" => [
                ("(prefers-color-scheme: light)", ROOT_BG_LIGHT),
                ("(prefers-color-scheme: dark)", ROOT_BG_LIGHT),
            ],
            "dark" => [
                ("(prefers-color-scheme: light)", ROOT_BG_DARK),
                ("(prefers-color-scheme: dark)", ROOT_BG_DARK),
            ],
            _ => [
                ("(prefers-color-scheme: light)", ROOT_BG_LIGHT),
                ("(prefers-color-scheme: dark)", ROOT_BG_DARK),
            ],
        },
        Some(_) => [
            ("(prefers-color-scheme: light)", hex.as_str()),
            ("(prefers-color-scheme: dark)", hex.as_str()),
        ],
    };
    let Some(head) = d.head() else { return };
    for (media, value) in pair {
        let found = d
            .query_selector_all("meta[name=\"theme-color\"]")
            .ok()
            .and_then(|list| {
                (0..list.length()).find_map(|i| {
                    let el = list.item(i)?.dyn_into::<web_sys::Element>().ok()?;
                    if el.get_attribute("media").as_deref() == Some(media) {
                        Some(el)
                    } else {
                        None
                    }
                })
            });
        let el = match found {
            Some(el) => el,
            None => {
                let Ok(el) = d.create_element("meta") else {
                    continue;
                };
                let _ = el.set_attribute("name", "theme-color");
                let _ = el.set_attribute("media", media);
                let _ = head.append_child(&el);
                el
            }
        };
        let _ = el.set_attribute("content", value);
    }
}

/// "rgb(r, g, b)"/"rgba(r, g, b, a)" 计算色串 → #RRGGBB
/// （alpha 不入 theme 值，与旧 claim 的 toHex 同口径）；
/// 解析不出三通道整数时 None（不写 meta、保持现状）。
fn rgb_str_to_hex(s: &str) -> Option<String> {
    let mut nums = s
        .split(|c: char| !(c.is_ascii_digit()))
        .filter(|t| !t.is_empty())
        .map(|t| t.parse::<u32>().ok());
    let r = nums.next()??;
    let g = nums.next()??;
    let b = nums.next()??;
    Some(format!("#{:02X}{:02X}{:02X}", r.min(255), g.min(255), b.min(255)))
}

pub(crate) fn apply_root_bg(color: Option<&str>) {
    let Some(w) = web_sys::window() else { return };
    let Some(d) = w.document() else { return };
    let Some(el) = d.document_element() else { return };
    let Ok(html) = el.dyn_into::<web_sys::HtmlElement>() else {
        return;
    };
    let style = html.style();
    let body_style = d.body().map(|b| b.style());
    // 交接同拍压图像层（feat_web_splash_rust_page）：根上
    // 字面一层是全站口径——应用 claim 后 html 级联里的任
    // 何 background-image 必须同拍压住，内联
    // background-image:none 写在两分支共同前置段（Some/
    // None 同），防单值根色之下来源不明的图像层透出
    // （旧 data-mn-chrome 状态规则的职责收编至此）。
    // body 无 image 源、置 none 仅为镜像一致。
    root_err(
        style.set_property("background-image", "none"),
        "set html background-image",
        "none",
    );
    if let Some(bs) = &body_style {
        root_err(
            bs.set_property("background-image", "none"),
            "set body background-image",
            "none",
        );
    }
    match color {
        Some(c) => {
            // 权威路径：html/body 内联 backgroundColor 直写。
            root_err(
                style.set_property("background-color", c),
                "set html background-color",
                c,
            );
            if let Some(bs) = &body_style {
                root_err(
                    bs.set_property("background-color", c),
                    "set body background-color",
                    c,
                );
            }
            // 同步镜像：变量同值（默认层与量测面）。
            root_err(style.set_property("--mn-root-bg", c), "set --mn-root-bg", c);
            match color_to_rgb_triplet(c) {
                Some(t) => {
                    root_err(style.set_property("--mn-root-rgb", &t), "set --mn-root-rgb", &t);
                }
                None => {
                    root_err(style.remove_property("--mn-root-rgb"), "remove --mn-root-rgb", "");
                }
            }
        }
        None => {
            // 两路全清：内联清空（原版置 '' 口径）+ 变量撤除。
            root_err(
                style.remove_property("background-color"),
                "clear html background-color",
                "",
            );
            if let Some(bs) = &body_style {
                root_err(
                    bs.remove_property("background-color"),
                    "clear body background-color",
                    "",
                );
            }
            root_err(style.remove_property("--mn-root-bg"), "remove --mn-root-bg", "");
            root_err(style.remove_property("--mn-root-rgb"), "remove --mn-root-rgb", "");
        }
    }
    // 落地同拍分发 theme-color（值 = 本次落地真值回读，
    // 见 distribute_theme_color 注）。
    distribute_theme_color(color);
}

/// 根色模型（现行，2026-11-24 收口）：根背景 = 页面
/// 状态的纯函数——编辑页打开时为该篇有效背景
/// （effective_bg），其余页面（列表/设置/图片页等）
/// 为 None、回落根页面色（--primary-bg）。计算只在
/// App 派生 effect 一处；编辑器内的换色/scheme 先行
/// 写入直写同值（effective_bg），只提前生效时点、不
/// 另立口径。旧压暗栈与浮层在场派生输入已随其功能
/// 退役整删（压暗栈恒无注册者、派生恒等），根色无
/// 第二计算者。

/// 离页条目（组件页）：返回导航（Nav::go_back）的出场
/// 窗口——name 为正在出场的当前页、dest 为提交目标、gen
/// 为代际（提交计时到时须校验仍属本代，前进顶替/重复返
/// 回推进代际后旧计时自行作废）。窗口内页面状态不变、
/// 本页本体以 closing 在流内播 slideOut（与编辑器离页同
/// 语义，见 Nav 注释）；不再有快照重挂与冻结包裹。
#[derive(Clone)]
struct LeavingPage {
    name: &'static str,
    dest: &'static str,
    gen: u32,
}

/// 离页条目（编辑器）：编辑器不快照重挂——桥、根渐变、
/// __mn* 全局监听等单例机器都挂在实例上，重挂一份快照会
/// 与原实例的卸载清理竞态（本仓有清理永不执行的前科）。
/// 关闭时同一实例留在编辑器槽位内翻 closing prop，以当
/// 前页身份在流内原地播出场（串行交换，见 Nav 注释），
/// 本条目记 id（槽位键）、代际与列表滚动恢复值（提交
/// 点执行，基线时序）；窗口内实例渲染由槽位持
/// 有（selected 未清前由 selected、空备忘关闭即删除后由
/// 本条目兜底），不依赖 data 查得此备忘。
#[derive(Clone)]
struct LeavingEditor {
    id: String,
    gen: u32,
    restore: f64,
}

/// 导航状态机（App 层页面交接）：全应用一套机制（2026
/// -11-24 顶栏确诊后收敛，diagnose_settings_topbar.md）。
/// 前进导航（go）即刻挂载新页、同提交卸载旧页，与打开
/// 编辑器（open_memo）同形——自列表进入时先存列表滚动
/// 并回顶。返回导航（go_back）与编辑器离页同语义：页面
/// 状态保持到出场播完，提交计时到时在同一任务内清离页
/// 条目、翻转页面状态、恢复目标滚动（回列表走
/// list_restore、图片页返回走 img_restore），并打
/// committed + POST/CENSUS/LATE 提交普查。旧栈式快照交
/// 接（组件页即刻提交 + fixed 离页层重挂 closing 快照、
/// 滚动不管理、提交无打点）整套退役：其设置页往返后列
/// 表滚动停在浏览器钳制残值（真机实测 ~110pt、顶栏被
/// 截断）为确诊缺陷本体。
/// 编辑器→列表走串行同帧交换（2026-11-23 审计恢复集
/// (a)，audit_band_diff_45b5b46.md）：出场窗口内文档只
/// 有编辑器一层、编辑器以当前页身份在流内播出场，列表
/// 不预挂载；320ms 提交帧内编辑器卸载、列表挂载、根色
/// 翻转三者同帧——恢复基线 45b5b46 时序。此路曾用重叠
/// 交接（列表点击同帧预挂载为上层进入层），其结构差
/// （列表挂载与根色翻转解耦、挂载发生在根色仍为编辑色
/// 的时刻）为返回列表顶部白带的唯一结构差异，审计裁定
/// 恢复串行；串行下新页进场动画起步冻结（4x 节流 84ms）
/// 在此路随之回归，为用户知情接受的代价。编辑器同实例
/// 留槽翻 closing（见 LeavingEditor），不快照重挂。
/// 列表不入栈（有据偏离：前进导航的入页根层全不透明、
/// 挂载即全屏覆盖，交换提交前浏览器保持最后一帧即列表
/// 本身，无空白帧可填）。
/// 卸载计时走 web_sys setTimeout + 代际校验，不用 spawn：
/// 导航多由子页/编辑器的异步任务里触发，spawn 依附发起
/// 方作用域、其卸载会连带取消计时（本仓有同类前科，见
/// 编辑器 on_close 处理旧注）。
#[derive(Clone, Copy)]
struct Nav {
    page: Signal<&'static str>,
    selected: Signal<Option<String>>,
    leaving_page: Signal<Option<LeavingPage>>,
    leaving_editor: Signal<Option<LeavingEditor>>,
    gen: Signal<u32>,
    editor_closing: Signal<bool>,
    /// 图片页请求（ImgPage context 的信号本体）：图片页
    /// 返回提交点清除（出场窗口内本页本体仍靠它渲染）。
    img_req: Signal<Option<crate::blocks::ImgView>>,
    /// 日志视窗页请求（Diag 页点归档胶囊/当天卡写入）：
    /// 与 img_req 同口径，返回提交点清除。
    diag_view: Signal<Option<diag::LogViewReq>>,
    /// 列表滚动保存槽（与 App 的 list_scroll_restore 同一
    /// 句柄）：前进离开列表时存、返回提交点恢复。
    list_restore: Signal<f64>,
    /// 图片页进页前的编辑器滚动保存槽（与 App 的
    /// img_restore 同一信号）：图片页返回提交点恢复。
    img_restore: Signal<f64>,
}

impl Nav {
    /// 子页布局档位决策记行（线 CV 整替）：进子页
    /// （go 前进 / go_back 返回目标为子页）时记
    /// tier 与令牌实值——子页封顶/列宽下限/
    /// chrome 倍率回读 CSS 令牌单源（tokens.css
    /// --subpage-cap/--subpage-col-min），Rust
    /// 侧不复刻档位常数防双源漂移；tier 名同
    /// iOS SubpageTier 窗宽谓词（600/1000，
    /// compact/regular/large）派生供读账。决
    /// 策行走 log 常开（非 trace 流水）。
    fn log_subpage_layout(page: &str) {
        if page.is_empty() {
            return;
        }
        let Some(raw) = diag::batch(
            "(()=>{const cs=getComputedStyle(document.documentElement);\
             return [innerWidth,innerHeight,\
             cs.getPropertyValue('--subpage-cap').trim(),\
             cs.getPropertyValue('--subpage-col-min').trim(),\
             cs.getPropertyValue('--chrome-scale').trim()].join(' ');})()",
        ) else {
            return;
        };
        let mut it = raw.split_whitespace();
        let vw: i64 = it.next().and_then(|v| v.parse().ok()).unwrap_or(0);
        let vh = it.next().unwrap_or("?");
        let col = it.next().unwrap_or("?");
        let wide = it.next().unwrap_or("?");
        let scale = it.next().unwrap_or("?");
        let tier = if vw >= 1000 {
            "large"
        } else if vw >= 600 {
            "regular"
        } else {
            "compact"
        };
        diag::log(
            "APP",
            &format!(
                "subpage layout tier={tier} page={page} vw={vw} vh={vh} cap={col} colmin={wide} scale={scale} src=boot"
            ),
        );
    }

    fn next_gen(mut self) -> u32 {
        let g = self.gen.read().wrapping_add(1);
        self.gen.set(g);
        g
    }

    fn window_scroll() -> f64 {
        web_sys::window()
            .and_then(|w| w.scroll_y().ok())
            .unwrap_or(0.0)
    }

    /// 离页卸载计时：到时且条目仍属本代才撤（顶替/重开
    /// 已把代际推进，旧计时自行作废）。编辑器路的到时动作
    /// 是**提交**而不只是卸载：离页条目清除、selected 清
    /// 除（仍指向离页备忘时）、editor_closing 复位在同一
    /// 任务内完成——页面状态自此才从编辑器翻到列表，编辑
    /// 器卸载、列表挂载、根色翻转同属随后一次渲染提交
    /// （基线同帧交换）；列表滚动恢复也在此提交点以双
    /// rAF 执行（基线 on_close 时序：窗口内文档只有编辑
    /// 器，恢复须等列表挂载后落地；发起任务内先行恢复会
    /// 把在流内的编辑器拽到列表滚动位）。
    fn arm_unload(self, g: u32, editor: bool) {
        let ms = settings::page_transition_ms(editor);
        let Some(w) = web_sys::window() else {
            return;
        };
        let mut leaving_page = self.leaving_page;
        let mut leaving_editor = self.leaving_editor;
        let mut selected = self.selected;
        let mut editor_closing = self.editor_closing;
        let mut page = self.page;
        let mut img_req = self.img_req;
        let mut diag_view = self.diag_view;
        let list_restore = self.list_restore;
        let img_restore = self.img_restore;
        let cb = wasm_bindgen::closure::Closure::once_into_js(move || {
            if editor {
                let hit = leaving_editor.peek().as_ref().and_then(|le| {
                    if le.gen == g {
                        Some((le.id.clone(), le.restore))
                    } else {
                        None
                    }
                });
                if hit.is_none() {
                    // 代际弃置记行（feat_web_diag_decision_coverage）：
                    // 旧计时到时发现条目已被顶替/清走，此前静默
                    // 作废，TRANS 只有命中行、读不出弃置发生过。
                    diag::log(
                        "APP",
                        &format!("TRANS editor unload discarded: stale gen={g} src=trans"),
                    );
                }
                if let Some((id, restore)) = hit {
                    leaving_editor.set(None);
                    if selected.peek().as_deref() == Some(id.as_str()) {
                        selected.set(None);
                    }
                    editor_closing.set(false);
                    diag::log(
                        "APP",
                        &format!("TRANS editor {id} -> committed gen={g}"),
                    );
                    // 列表滚动恢复（原版 closeEditor，memo-list
                    // .js:247-258：双 rAF 后 scrollTo 保存值；保
                    // 存值为 0 时不处理）。落点在提交点而非发
                    // 起任务：串行窗口内文档只有在流内的编辑
                    // 器，先行恢复会拽动编辑器自身（见本函数
                    // 注释）；双 rAF 闭包不依附任何组件作用
                    // 域，提交后列表已挂载、恢复必落地。
                    if restore > 0.0 {
                        diag::trace(
                            "APP",
                            &format!("close editor, restore list scroll {restore:.0}"),
                        );
                        if let Some(w) = web_sys::window() {
                            let w_inner = w.clone();
                            let inner = wasm_bindgen::closure::Closure::once_into_js(
                                move || {
                                    w_inner.scroll_to_with_x_and_y(0.0, restore);
                                },
                            );
                            let w_outer = w.clone();
                            let outer = wasm_bindgen::closure::Closure::once_into_js(
                                move || {
                                    let _ = w_outer
                                        .request_animation_frame(inner.unchecked_ref());
                                },
                            );
                            let _ = w.request_animation_frame(outer.unchecked_ref());
                        }
                    }
                    // 结果侧实测（诊断覆盖补齐）：提交点同任务取
                    // computed 与节点普查（此刻渲染尚未跟进、变
                    // 量仍为提交前值——与 LATE 的落定值对照成时
                    // 间线）；300/1000/3000ms 三发延迟重采样抓
                    // 提交后的晚到写入/监听回写。
                    diag::log_probe("APP", "POST");
                    diag::log_census("APP");
                    if let Some(w2) = web_sys::window() {
                        for delay in [300u32, 1000, 3000] {
                            let late = wasm_bindgen::closure::Closure::once_into_js(
                                move || diag::log_late(delay),
                            );
                            let _ = w2
                                .set_timeout_with_callback_and_timeout_and_arguments_0(
                                    late.unchecked_ref(),
                                    delay as i32,
                                );
                        }
                    }
                }
            } else {
                // 组件页路的到时动作同编辑器路：**提交**而非
                // 只是卸载——清离页条目、翻页面状态在同一任
                // 务内完成，离页页卸载、目标页挂载、根色翻
                // 转同属随后一次渲染提交；目标滚动恢复（回
                // 列表走 list_restore、图片页返回走
                // img_restore）也在此提交点以双 rAF 执行
                // （发起任务内先行恢复会拽动仍在流内的离页
                // 页自身，同编辑器路注）。图片页请求在提交
                // 点才清：出场窗口内本页本体仍靠它渲染。
                let hit = leaving_page.peek().as_ref().and_then(|l| {
                    if l.gen == g {
                        Some((l.name, l.dest))
                    } else {
                        None
                    }
                });
                if hit.is_none() {
                    // 代际弃置记行（feat_web_diag_decision_coverage）。
                    diag::log(
                        "APP",
                        &format!("TRANS page unload discarded: stale gen={g} src=trans"),
                    );
                }
                if let Some((name, dest)) = hit {
                    leaving_page.set(None);
                    page.set(dest);
                    if name == "image" {
                        img_req.set(None);
                    }
                    if name == "diaglog" {
                        diag_view.set(None);
                    }
                    diag::log(
                        "APP",
                        &format!("TRANS {name} -> committed gen={g}"),
                    );
                    let restore = if name == "image" {
                        *img_restore.peek()
                    } else if dest.is_empty() {
                        *list_restore.peek()
                    } else {
                        0.0
                    };
                    if restore > 0.0 {
                        diag::trace(
                            "APP",
                            &format!("commit, restore scroll {restore:.0}"),
                        );
                        if let Some(w) = web_sys::window() {
                            let w_inner = w.clone();
                            let inner = wasm_bindgen::closure::Closure::once_into_js(
                                move || {
                                    w_inner.scroll_to_with_x_and_y(0.0, restore);
                                },
                            );
                            let w_outer = w.clone();
                            let outer = wasm_bindgen::closure::Closure::once_into_js(
                                move || {
                                    let _ = w_outer
                                        .request_animation_frame(inner.unchecked_ref());
                                },
                            );
                            let _ = w.request_animation_frame(outer.unchecked_ref());
                        }
                    }
                    // 结果侧实测（与编辑器路同口径）：POST +
                    // CENSUS + LATE 三发，抓提交后的晚到写入。
                    diag::log_probe("APP", "POST");
                    diag::log_census("APP");
                    if let Some(w2) = web_sys::window() {
                        for delay in [300u32, 1000, 3000] {
                            let late = wasm_bindgen::closure::Closure::once_into_js(
                                move || diag::log_late(delay),
                            );
                            let _ = w2
                                .set_timeout_with_callback_and_timeout_and_arguments_0(
                                    late.unchecked_ref(),
                                    delay as i32,
                                );
                        }
                    }
                }
            }
        });
        let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
            cb.unchecked_ref(),
            ms as i32,
        );
    }

    /// 前进导航（列表→组件页、组件页→其子页、编辑器→图
    /// 片页）：即刻挂载新页、同提交卸载旧页（与 open_memo
    /// 同形）。本页若正在出场（返回窗口内被前进顶替），
    /// 先作废离页条目与旧计时。自列表进入时先存列表滚动
    /// 并回顶（open_memo 同形）；编辑器在场时不经此处理
    /// （图片页进页 effect 已自存编辑器滚动并回顶）。
    fn go(mut self, target: &'static str) {
        if *self.page.peek() == target {
            // 导航早退记行（feat_web_diag_decision_coverage）。
            diag::log_once(
                &format!("nav-go-noop-{target}"),
                "APP",
                &format!("nav go noop: already on {target} src=boot"),
            );
            return;
        }
        if self.leaving_page.peek().is_some() {
            self.next_gen();
            let mut lp = self.leaving_page;
            lp.set(None);
        }
        if self.page.peek().is_empty() && self.selected.peek().is_none() {
            let y = Self::window_scroll();
            let mut lr = self.list_restore;
            lr.set(y);
            if let Some(w) = web_sys::window() {
                w.scroll_to_with_x_and_y(0.0, 0.0);
            }
            diag::trace(
                "APP",
                &format!("go page {target} (list scroll {y:.0} saved)"),
            );
        }
        self.page.set(target);
        Self::log_subpage_layout(target);
    }

    /// 返回导航（组件页的全部 on_back 收敛于此）：与编辑
    /// 器离页同语义——页面状态**不在此处提交**：记离页
    /// 条目，当前页本体随之以 closing 在流内播 slideOut，
    /// 目标页不预挂载；提交计时到时在同一任务内清条目、
    /// 翻 page、恢复目标滚动并打提交普查（arm_unload）。
    fn go_back(self, dest: &'static str) {
        let cur = *self.page.peek();
        if cur.is_empty() || cur == dest {
            // 导航早退记行（feat_web_diag_decision_coverage）。
            diag::log_once(
                &format!("nav-back-noop-{dest}"),
                "APP",
                &format!("nav go_back noop: cur={cur} dest={dest} src=boot"),
            );
            return;
        }
        let g = self.next_gen();
        let mut lp = self.leaving_page;
        lp.set(Some(LeavingPage {
            name: cur,
            dest,
            gen: g,
        }));
        diag::log(
            "APP",
            &format!("TRANS {cur} -> leaving gen={g}"),
        );
        Self::log_subpage_layout(dest);
        self.arm_unload(g, false);
    }

    /// 编辑器离页（关闭回列表）：记离页条目并翻
    /// editor_closing——槽位内的同一实例随之以当前页身份
    /// 在流内播 slideOut，列表不预挂载（串行同帧交换，
    /// 2026-11-23 审计恢复集 (a)，见 Nav 注释）。
    /// 提交点语义（保留）：编辑器的页面状态**不在此处提
    /// 交**——selected 保留到卸载计时到时才在同一任务内
    /// 清除（arm_unload），离页窗口内当前页仍是编辑器，
    /// 根色派生继续给编辑底；提交帧内条目清除、selected
    /// 清除、closing 复位同任务完成，编辑器卸载、列表挂
    /// 载、根色翻转随同一次渲染提交同帧发生（与基线
    /// 45b5b46 的 on_close 同任务形态一致）。restore 为
    /// 打开该备忘时保存的列表滚动位，提交点双 rAF 恢复
    /// （arm_unload），不在此先行。
    /// 组件页返回（go_back）同走此提交点语义（2026-11
    /// -24 收敛）：窗口内当前页仍是离页页本体、根色派生
    /// 继续给其页面底，提交帧同任务翻转。
    fn begin_editor_leaving(self, id: &str, restore: f64) {
        let g = self.next_gen();
        let scroll = Self::window_scroll();
        let mut le = self.leaving_editor;
        le.set(Some(LeavingEditor {
            id: id.to_string(),
            gen: g,
            restore,
        }));
        let mut ec = self.editor_closing;
        ec.set(true);
        diag::log(
            "APP",
            &format!("TRANS editor {id} -> leaving gen={g} scroll={scroll:.0}"),
        );
        self.arm_unload(g, true);
    }

    /// 打开编辑器前清离页编辑器条目并复位 closing：同 id
    /// 快速重开时实例留在槽位、closing 翻回 false 续用
    /// （会话状态不丢）；异 id 时槽位换键重挂。旧条目计时
    /// 靠代际校验自行作废，此处须同步推进代际。
    fn clear_editor_leaving(self) {
        if self.leaving_editor.peek().is_some() {
            self.next_gen();
            let mut le = self.leaving_editor;
            le.set(None);
        }
        let mut ec = self.editor_closing;
        ec.set(false);
    }
}

fn spawn_safe_probe() {
    use dioxus::prelude::*;
    spawn(async move {
        let mut eval = document::eval(
            "const d = document.createElement('div');\
             d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom);padding-left:env(safe-area-inset-left);padding-right:env(safe-area-inset-right)';\
             document.body.appendChild(d);\
             const cs = getComputedStyle(d);\
             const r = { t: cs.paddingTop, b: cs.paddingBottom, l: cs.paddingLeft, r: cs.paddingRight, iw: innerWidth, ih: innerHeight, vv: visualViewport ? Math.round(visualViewport.height) : -1, standalone: (navigator.standalone === true) || matchMedia('(display-mode: standalone)').matches };\
             d.remove();\
             dioxus.send(JSON.stringify(r));",
        );
        if let Ok(s) = eval.recv::<String>().await {
            diag::log("SAFE", &s);
        }
    });
}

/// 根色变更监视（VARMUT，诊断覆盖补齐）：App 挂载时给
/// documentElement 与 body 的 style 装 MutationObserver
/// （window 标志防重复装，App 常驻不卸故不摘）。监视面 =
/// apply_root_bg 的全部写入：--mn-root-bg / --mn-root-rgb
/// 变量与 html/body 内联 backgroundColor——任一被改即记一
/// 行（新值 + performance.now 相对时刻）。apply_root_bg
/// 是唯一合法写者，任何晚到写入（残留监听回写、竞速的异
/// 步写）在此必留痕，与 POST/LATE 的时点采样互为印证。
/// font-size 等其他内联样式变更不触监视面、不成行。
fn spawn_varmut_observer() {
    use dioxus::prelude::*;
    spawn(async move {
        let mut eval = document::eval(
            "if (!window.__mnVarMut) { \
               const de = document.documentElement; \
               const bd = document.body; \
               let pb = de.style.getPropertyValue('--mn-root-bg'); \
               let pr = de.style.getPropertyValue('--mn-root-rgb'); \
               let ph = de.style.backgroundColor; \
               let py = bd ? bd.style.backgroundColor : ''; \
               const obs = new MutationObserver(() => { \
                 const b = de.style.getPropertyValue('--mn-root-bg'); \
                 const r = de.style.getPropertyValue('--mn-root-rgb'); \
                 const h = de.style.backgroundColor; \
                 const y = bd ? bd.style.backgroundColor : ''; \
                 if (b !== pb || r !== pr || h !== ph || y !== py) { \
                   dioxus.send('bg=' + (b || '(unset)') + ' rgb=' + (r || '(unset)') + ' inl=' + (h || '(unset)') + '/' + (y || '(unset)') + ' t=' + Math.round(performance.now())); \
                   pb = b; pr = r; ph = h; py = y; \
                 } \
               }); \
               obs.observe(de, { attributes: true, attributeFilter: ['style'] }); \
               if (bd) obs.observe(bd, { attributes: true, attributeFilter: ['style'] }); \
               window.__mnVarMut = obs; \
             }",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            diag::log("APP", &format!("VARMUT {msg}"));
        }
    });
}

/// 常驻横幅在场量测与编辑页避让标记（2026-12-07
/// fix_ephemeral_banner）：只读/会话横幅
/// （.storage-readonly-banner）常驻底部时编辑页末段被
/// 压住（.editor-pad 原底部内距仅 safe+32，横幅两行
/// ≈65px、更新条同场抬升后更高）。本观察器是横幅在场
/// 的单一量测点：实测横幅 offsetHeight（与外壳底部槽
/// 位协调器同口径、动画无关的落定高）写入 :root
/// --mn-banner-h 并给 body 加 mn-banner-present 类，
/// editor.css 据此给 .editor-pad 追加 横幅高 + lift +
/// 16 的底部内距（lift 由 CSS 直接消费协调器的
/// --mn-bottom-slot-lift，协调器逻辑不动）；横幅撤场时
/// 类与变量同撤、内距回落原值。触发面：DOM 在场/身份
/// 变化（MutationObserver，横幅内部变更——如接管重开
/// 钮追加——强制重量）、横幅高度变化（ResizeObserver）、
/// 窗口 resize；lift 变化不经本观察器（CSS 直消费协调
/// 器变量、无 JS 决策）。在场高未变不写不记，防应用
/// 重演期反复强制回流（与协调器同守卫）。
/// Diag 分级（用户裁定）：只记 L1 决策点——在场判定
/// 翻转 / 横幅高真变（避让量决策）各一行：event（触发
/// 路）→ present/bannerH/lift/avoid（判定量，lift 为
/// 决策时点值）→ verdict（editor-pad 去向）+ why（原
/// 因）。无横幅的 init、lift 涨落等健康流水不记。横幅
/// 在场却无对应行 = 观察器未装/已死，行在而 avoid 与
/// 几何不符 = 量测或 CSS 消费面断，断点可从日志直接
/// 读出。标记（body 类 / --mn-banner-h）被外部摘除而
/// 量测未变时，签名守卫不吞、强制重写并记
/// event=*-repair 行——失败路径自愈且留痕。
fn spawn_banner_avoid_observer() {
    use dioxus::prelude::*;
    spawn(async move {
        let mut eval = document::eval(
            "if (!window.__mnBannerAvoid) { \
               const de = document.documentElement; \
               let lastH = 0; \
               let lastEls = []; \
               let watched = []; \
               const ro = ('ResizeObserver' in window) \
                 ? new ResizeObserver(() => sync('banner-resize', true)) : null; \
               function sync(reason, force) { \
                 const els = Array.from(document.querySelectorAll('.storage-readonly-banner')); \
                 const same = els.length === lastEls.length && els.every((e, i) => e === lastEls[i]); \
                 if (ro) { \
                   for (const e of els) if (watched.indexOf(e) < 0) { watched.push(e); ro.observe(e); } \
                   for (let i = watched.length - 1; i >= 0; i--) \
                     if (els.indexOf(watched[i]) < 0) { ro.unobserve(watched[i]); watched.splice(i, 1); } \
                 } \
                 if (same && !force) return; \
                 lastEls = els; \
                 let h = 0; \
                 for (const e of els) h = Math.max(h, e.offsetHeight); \
                 const varNow = de.style.getPropertyValue('--mn-banner-h'); \
                 const markOk = h > 0 \
                   ? (document.body.classList.contains('mn-banner-present') && varNow === h + 'px') \
                   : (!document.body.classList.contains('mn-banner-present') && varNow === ''); \
                 if (h === lastH && markOk) return; \
                 const repaired = h === lastH; \
                 lastH = h; \
                 if (h > 0) { \
                   de.style.setProperty('--mn-banner-h', h + 'px'); \
                   document.body.classList.add('mn-banner-present'); \
                 } else { \
                   de.style.removeProperty('--mn-banner-h'); \
                   document.body.classList.remove('mn-banner-present'); \
                 } \
                 const lift = parseFloat(getComputedStyle(de).getPropertyValue('--mn-bottom-slot-lift')) || 0; \
                 dioxus.send('event=' + reason + (repaired ? '-repair' : '') + ' present=' + (h > 0) \
                   + ' bannerH=' + h + ' lift=' + lift \
                   + ' avoid=' + (h > 0 ? h + lift + 16 : 0) \
                   + ' verdict=' + (h > 0 ? 'editor-pad-bottom+=bannerH+lift+16' : 'editor-pad-bottom=base') \
                   + ' why=' + (h > 0 ? 'resident-banner-occludes-editor-tail' : 'no-resident-banner')); \
               } \
               new MutationObserver((muts) => { \
                 let inner = false; \
                 for (const m of muts) { \
                   const t = m.target; \
                   if (t && t.closest && t.closest('.storage-readonly-banner')) { inner = true; break; } \
                 } \
                 sync('dom', inner); \
               }).observe(document.body, { childList: true, subtree: true }); \
               new MutationObserver(() => { \
                 const varNow = de.style.getPropertyValue('--mn-banner-h'); \
                 const varOk = lastH > 0 ? varNow === lastH + 'px' : varNow === ''; \
                 if (!varOk) sync('marker', true); \
               }).observe(de, { attributes: true, attributeFilter: ['style'] }); \
               new MutationObserver(() => { \
                 const present = document.body.classList.contains('mn-banner-present'); \
                 if (present !== (lastH > 0)) sync('marker', true); \
               }).observe(document.body, { attributes: true, attributeFilter: ['class'] }); \
               window.addEventListener('resize', () => sync('window-resize', true)); \
               window.__mnBannerAvoid = true; \
               sync('init', true); \
             }",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            diag::log("BANNER", &msg);
        }
    });
}

/// 首次播种 = 原版内置示例数据（demo-memos.js 的数据口径移植：
/// 同标题、同正文、同结构；时间按原版相对今天生成——今天 /
/// 昨天 / 3 天前 / 7 天前 / 14 天前；heading 的 level 与 todo
/// 的 checked 按原版节点工厂放 attrs）。原先的静态样本是真实
/// 备忘的骨架（正文为空、图片附件无字节），首屏会出现一整张
/// 空白图片卡，与原版首屏完全两样，故废弃。
fn sample_data() -> BackupFile {
    sample_data_at(js_sys::Date::now() as i64)
}

/// 种子本体：直接构造 BackupFile/Memo/Node 类型值（去兼容
/// 第一步——不再拼旧格式 JSON 走 from_value，字段写错由编译
/// 期兜住）。与旧拼装形态的逐值等价由 seed_tests 金标锁死。
fn sample_data_at(now: i64) -> BackupFile {
    use moment_core::model::{Id, Timestamp};
    use moment_core::Node;
    use serde_json::Value;

    let day: i64 = 86_400_000;
    let text_node = |text: &str| Node {
        text: Some(text.to_string()),
        ..Default::default()
    };
    let block = |id: &str, ty: &str, children: Vec<Node>| Node {
        node_type: Some(ty.to_string()),
        id: Some(id.to_string()),
        children: Some(children),
        ..Default::default()
    };
    // 种子正文常规粗体（2026-12-09 用户裁定全集）：
    // 正文段落/待办恒正文字号粗体，标题块保留标题。
    let p = |id: &str, text: &str| {
        let mut child = text_node(text);
        child.bold = Some(true);
        block(id, "paragraph", vec![child])
    };
    let heading = |id: &str, text: &str| {
        let mut n = block(id, "heading", vec![text_node(text)]);
        n.attrs.level = Some(2);
        n
    };
    // 指南小节标题（2026-12-09 用户裁定）：不用标题
    // 块大字，改正文字号粗体段落（跟随系统字体常规
    // 粗体）；其余种子篇标题块不变。
    let bold_p = |id: &str, text: &str| {
        let mut child = text_node(text);
        child.bold = Some(true);
        block(id, "paragraph", vec![child])
    };
    // 待办种子与 /待办同构（2026-12-10 用户裁定）：
    // MD 源码段 "- [ ] "/"- [x] "，点击进 Md 编辑态；
    // 真型 todo 块点击只打勾、进不了编辑，种子禁用。
    // MD 源码段（块混搭种子篇，feat_seed_mix_note）：
    // 与 / 插入同构——段落 children 单文本节点承载
    // MD 源码（标题/引用/代码/callout/公式/表格/
    // 分隔线），渲染走 md_classify 同路，不另造呈现
    // 形态；不带 bold（/ 产物同口径）。
    let md = |id: &str, text: &str| {
        block(id, "paragraph", vec![text_node(text)])
    };
    // 行内原子（同行混排种子篇，feat_seed_studio_
    // note）：与 / 引用、callout、短代码落同行时
    // 的产物同构——core make_*_atom 规范形嵌段落
    // children，与普通文本节点同行混排；原子内文
    // 常规粗体与正文段同口径。
    let bold_text = |text: &str| {
        let mut child = text_node(text);
        child.bold = Some(true);
        child
    };
    let quote_atom = |id: &str, text: &str| {
        moment_core::make_quote_atom(
            Some(id.to_string()),
            vec![text_node(text)],
        )
    };
    let callout_atom = |id: &str, variant: &str, text: &str| {
        moment_core::make_callout_atom(
            Some(id.to_string()),
            variant,
            vec![text_node(text)],
        )
    };
    let code_atom = |id: &str, text: &str| {
        moment_core::make_code_atom(Some(id.to_string()), text, None)
    };
    // musicCard 无 children 键（旧形态即如此），单独构造。
    let music = |id: &str, url: &str| Node {
        node_type: Some("musicCard".to_string()),
        id: Some(id.to_string()),
        children: None,
        url: Some(url.to_string()),
        meta: Some(Value::Null),
        status: Some("loading".to_string()),
        ..Default::default()
    };
    let memo = |id: &str, title: &str, pinned: bool, at: i64, doc: Vec<Node>| Memo {
        id: Id(id.to_string()),
        title: Some(title.to_string()),
        pinned: Some(pinned),
        // 时间戳只产 ISO 形（第四步单形化）：毫秒经 core 唯一
        // 入口换算，与原版种子 toISOString 口径一致。
        created_at: Timestamp::from_millis(at).expect("seed timestamp in range"),
        updated_at: Timestamp::from_millis(at).expect("seed timestamp in range"),
        doc,
        ..Default::default()
    };
    BackupFile {
        version: 2,
        exported_at: None,
        // 种子集本体即全集：出生即收口，永不触发补入。
        seed_demo_backfilled: true,
        // 混搭篇出生即在集内、追加已收口。
        seed_mix_appended: true,
        // 同行混排篇出生即在集内、追加已收口。
        seed_studio_appended: true,
        memos: vec![
            // 使用指南（2027-01-02 精简保留裁定）：双端
            // 同文 6 块欢迎+试一试清单+指路设置使用指
            // 南，只写不易变手势不枚举功能；置顶保留，
            // 存量旧形刷新见 seed_guide_refresh。
            memo("demo_guide", "使用指南", true, now, vec![
                bold_p("dg1", "欢迎来到此刻"),
                p("dg2", "这篇可以边看边试，下面的操作都能直接在本篇上练。"),
                md("dg3", "- [ ] 试一试：在空段落输入 / ，插入一块"),
                md("dg4", "- [ ] 试一试：长按一张卡片进入编辑态，再点按添加图片"),
                md("dg5", "- [ ] 试一试：长按列表里任意一篇笔记进入多选"),
                p("dg6", "完整说明在设置 → 使用指南。这篇试完删掉也没关系。"),
            ]),
            memo("demo_mix", "周末小旅行计划", false, now, vec![
                p("mx1", "把想去的地方、要带的东西和预算写在同一页里，各种块混在一起排版。#旅行"),
                md("mx2", "## 出发前"),
                md("mx3", "> 旅行不是赶路，是把日子过成值得回看的样子。"),
                md("mx4", "- [x] 订好往返车票，靠窗座"),
                md("mx5", "- [ ] 相机电池充满，存储卡清空"),
                md("mx6", "- [ ] 查好目的地周末天气，决定带不带伞"),
                md("mx7", "> [!TIP] 提前一天把行李装好，第二天早上只管出门。"),
                md("mx8", "### 预算"),
                md("mx9", "| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |\n| 住宿 | 450 |\n| 吃喝 | 300 |\n| **总计** | **1070** |"),
                md("mx10", "$$\n320 + 450 + 300 = 1070\n$$"),
                md("mx11", "```text\n周六 09:12 出发 → 11:40 到达\n周日 17:05 返程 → 19:33 到家\n```"),
                md("mx12", "---"),
                p("mx13", "回来之后把照片和票根补进这一页，==这一趟就完整了==。"),
            ]),
            // 同行混排种子篇（feat_seed_studio_note，
            // 用户 2026-12-11 裁定新增）：同页块与块
            // （标题/待办/引用/callout/表格/公式/
            // 代码/列表/分隔线）、块与块同行（引用+
            // callout+短代码原子同段）、普通文本与块
            // 混排（文本节点与原子同行、普通段夹块
            // 间），块形态与 / 功能产物同构（MD 源码
            // 段 + 行内原子规范形），不另造呈现。存
            // 量库经 seed_studio_append 一次性追加，
            // 双端同 id 同文（iOS studioSeedMemo）。
            memo("demo_studio", "阳台小花园手记", false, now, vec![
                p("st1", "阳台上这几盆是今年春天开始养的，照料的节奏和踩过的坑都记在这一页。#阳台"),
                md("st2", "## 本周照料"),
                block("st3", "paragraph", vec![
                    text_node("早上先摸土，干了再浇；记住 "),
                    quote_atom("st3q", "见干见湿"),
                    text_node("，别一高兴就浇透。"),
                ]),
                block("st4", "paragraph", vec![
                    callout_atom("st4c", "tip", "新芽怕晒"),
                    text_node("，"),
                    code_atom("st4k", "dry?water:wait"),
                    text_node("贴盆边"),
                ]),
                md("st5", "- [x] 薄荷掐了顶，侧芽已经冒出来"),
                md("st6", "- [ ] 给番茄搭架子，绑的时候别勒太紧"),
                md("st7", "> 植物不会说话，但叶子会把答案写在脸上。"),
                md("st8", "> [!WARNING] 连着阴雨就停肥，盆底积水先倒掉。"),
                md("st9", "### 浇水记录"),
                md("st10", "| 植物 | 频率 |\n| --- | ---: |\n| 薄荷 | 2 天 |\n| 番茄 | 3 天 |\n| 多肉 | **10 天** |"),
                md("st11", "$$\n2 + 3 + 10 = 15\n$$"),
                md("st12", "```text\n周一 浇水 + 转盆\n周四 查虫 + 掐顶\n周日 拍照记长势\n```"),
                md("st13", "- 工具：小铲、喷壶、园艺剪\n- 肥料：缓释肥一小把\n- 备用：陶粒垫盆底"),
                md("st14", "1. 先看土\n2. 再看叶\n3. 最后才动手"),
                md("st15", "这周的重点是**控水**和*通风*，==新芽长势不错==，~~天天浇~~的习惯改掉，行内公式 $h = 12\\,cm$ 记一下。"),
                md("st16", "---"),
                p("st17", "等番茄红了，把第一颗果子的照片补进这一页，==这个夏天就完整了==。"),
            ]),
            memo("demo_exhibit", "周末看展记录", false, now, vec![
                p("de1", "今天去了 UCCA 的「非物质再现」展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。"),
                p("de2", "想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带=="),
                heading("de3", "实用信息"),
                p("de4", "地址：798 艺术区 UCCA。票价 100 元。"),
            ]),
            memo("demo_home", "装修踩坑清单", false, now - day, vec![
                md("dh1", "- [x] 厨房插座至少留 6 个，台面要带开关"),
                md("dh2", "- [x] 卫生间防水刷到 1.8m，闭水试验做满 48h"),
                md("dh3", "- [ ] 地板和瓷砖之间用极窄收边条，不要过门石"),
                md("dh4", "- [ ] 衣柜做到顶，不要成品柜，顶部积灰严重"),
            ]),
            memo("demo_tools", "好用的工具网站", false, now - 3 * day, vec![
                p("dt1", "几个日常高频用到的小工具，免费无广告。"),
                p("dt2", "Excalidraw — 画架构图和流程图最顺手的白板。"),
                p("dt3", "Carbon — 把代码生成漂亮的分享图，支持 20+ 主题。"),
            ]),
            memo("demo_book", "读书笔记｜设计的觉醒", false, now - 7 * day, vec![
                p("db1", "田中一光的随笔集，断断续续读了一个月。"),
                p("db2", "「设计不是一种技能，而是捕捉事物本质的感觉和洞察力。」"),
                p("db3", "「整理、排布、思考——设计的本质就是这三件事的循环。」"),
            ]),
            memo("demo_music", "最近在听的歌", false, now - 14 * day, vec![
                heading("dm1", "上周循环最多的几首"),
                p("dm2", "She Her Her Hers — Arrows — 吉他前奏一响整个人都松下来了。适合下雨天窝在沙发上单曲循环。"),
                music("dm3", "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns"),
                p("dm4", "陶喆 — 月亮代表谁的心 — 晚上十一点半的地铁上听到这首歌，老歌新唱居然听出了不一样的味道。原来有些旋律不管过多少年都不会过期。"),
                music("dm5", "https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941"),
                p("dm6", "黑裙子 — Our Own Summer — 前奏的鼓点一出来就感觉回到了某个无所事事的夏天傍晚，风吹在脸上是热的，但心里是凉的。"),
                music("dm7", "https://163cn.tv/7ceoWN8"),
                p("dm8", "落日飞车 — My Jinji — 适合晚上开车听，吉他音色软软的，像夏天的风从车窗缝里吹进来。"),
                music("dm9", "https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg"),
            ]),
        ],
        avatars: None,
    }
}

#[cfg(test)]
mod seed_tests {
    /// 种子原生化等价金标：类型直构的序列化值须与旧裸 JSON
    /// 拼装形态逐值一致（篇目、文本、结构全等；时间戳口径
    /// 随第四步单形化为 ISO 串，与原版种子 toISOString 一致，
    /// 不再是旧 Rust 种子的毫秒数）。
    #[test]
    fn seed_matches_legacy_json_shape() {
        let now: i64 = 1_700_000_000_000;
        let day: i64 = 86_400_000;
        let iso = |ms: i64| {
            moment_core::model::Timestamp::from_millis(ms)
                .expect("test timestamp in range")
                .as_str()
                .to_string()
        };
        let p = |id: &str, text: &str| {
            serde_json::json!({ "id": id, "type": "paragraph",
                "children": [{ "text": text, "bold": true }] })
        };
        let legacy = serde_json::json!({
            "version": 2,
            // 种子集本体出生即收口（fix_demo_backfill_
            // after_import）：序列化自带收口键，金标同
            // 步（键的语义与缺省口径由 core seed_flag_
            // tests 锁）。
            "seedDemoBackfilled": true,
            "seedMixAppended": true,
            "seedStudioAppended": true,
            "memos": [
                { "id": "demo_guide", "title": "使用指南", "pinned": true,
                  "createdAt": iso(now), "updatedAt": iso(now),
                  "doc": [
                    { "id": "dg1", "type": "paragraph", "children": [{ "text": "欢迎来到此刻", "bold": true }] },
                    p("dg2", "这篇可以边看边试，下面的操作都能直接在本篇上练。"),
                    { "id": "dg3", "type": "paragraph", "children": [{ "text": "- [ ] 试一试：在空段落输入 / ，插入一块" }] },
                    { "id": "dg4", "type": "paragraph", "children": [{ "text": "- [ ] 试一试：长按一张卡片进入编辑态，再点按添加图片" }] },
                    { "id": "dg5", "type": "paragraph", "children": [{ "text": "- [ ] 试一试：长按列表里任意一篇笔记进入多选" }] },
                    p("dg6", "完整说明在设置 → 使用指南。这篇试完删掉也没关系。")
                  ] },
                                { "id": "demo_mix", "title": "周末小旅行计划", "pinned": false,
                  "createdAt": iso(now), "updatedAt": iso(now),
                  "doc": [
                    p("mx1", "把想去的地方、要带的东西和预算写在同一页里，各种块混在一起排版。#旅行"),
                    { "id": "mx2", "type": "paragraph", "children": [{ "text": "## 出发前" }] },
                    { "id": "mx3", "type": "paragraph", "children": [{ "text": "> 旅行不是赶路，是把日子过成值得回看的样子。" }] },
                    { "id": "mx4", "type": "paragraph", "children": [{ "text": "- [x] 订好往返车票，靠窗座" }] },
                    { "id": "mx5", "type": "paragraph", "children": [{ "text": "- [ ] 相机电池充满，存储卡清空" }] },
                    { "id": "mx6", "type": "paragraph", "children": [{ "text": "- [ ] 查好目的地周末天气，决定带不带伞" }] },
                    { "id": "mx7", "type": "paragraph", "children": [{ "text": "> [!TIP] 提前一天把行李装好，第二天早上只管出门。" }] },
                    { "id": "mx8", "type": "paragraph", "children": [{ "text": "### 预算" }] },
                    { "id": "mx9", "type": "paragraph", "children": [{ "text": "| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |\n| 住宿 | 450 |\n| 吃喝 | 300 |\n| **总计** | **1070** |" }] },
                    { "id": "mx10", "type": "paragraph", "children": [{ "text": "$$\n320 + 450 + 300 = 1070\n$$" }] },
                    { "id": "mx11", "type": "paragraph", "children": [{ "text": "```text\n周六 09:12 出发 → 11:40 到达\n周日 17:05 返程 → 19:33 到家\n```" }] },
                    { "id": "mx12", "type": "paragraph", "children": [{ "text": "---" }] },
                    p("mx13", "回来之后把照片和票根补进这一页，==这一趟就完整了==。")
                  ] },
                { "id": "demo_studio", "title": "阳台小花园手记", "pinned": false,
                  "createdAt": iso(now), "updatedAt": iso(now),
                  "doc": [
                    p("st1", "阳台上这几盆是今年春天开始养的，照料的节奏和踩过的坑都记在这一页。#阳台"),
                    { "id": "st2", "type": "paragraph", "children": [{ "text": "## 本周照料" }] },
                    { "id": "st3", "type": "paragraph", "children": [
                        { "text": "早上先摸土，干了再浇；记住 " },
                        { "id": "st3q", "type": "quote", "children": [{ "text": "见干见湿" }] },
                        { "text": "，别一高兴就浇透。" } ] },
                    { "id": "st4", "type": "paragraph", "children": [
                        { "id": "st4c", "type": "callout", "calloutType": "tip", "children": [{ "text": "新芽怕晒" }] },
                        { "text": "，" },
                        { "id": "st4k", "type": "codeBlock", "children": [{ "text": "dry?water:wait" }] },
                        { "text": "贴盆边" } ] },
                    { "id": "st5", "type": "paragraph", "children": [{ "text": "- [x] 薄荷掐了顶，侧芽已经冒出来" }] },
                    { "id": "st6", "type": "paragraph", "children": [{ "text": "- [ ] 给番茄搭架子，绑的时候别勒太紧" }] },
                    { "id": "st7", "type": "paragraph", "children": [{ "text": "> 植物不会说话，但叶子会把答案写在脸上。" }] },
                    { "id": "st8", "type": "paragraph", "children": [{ "text": "> [!WARNING] 连着阴雨就停肥，盆底积水先倒掉。" }] },
                    { "id": "st9", "type": "paragraph", "children": [{ "text": "### 浇水记录" }] },
                    { "id": "st10", "type": "paragraph", "children": [{ "text": "| 植物 | 频率 |\n| --- | ---: |\n| 薄荷 | 2 天 |\n| 番茄 | 3 天 |\n| 多肉 | **10 天** |" }] },
                    { "id": "st11", "type": "paragraph", "children": [{ "text": "$$\n2 + 3 + 10 = 15\n$$" }] },
                    { "id": "st12", "type": "paragraph", "children": [{ "text": "```text\n周一 浇水 + 转盆\n周四 查虫 + 掐顶\n周日 拍照记长势\n```" }] },
                    { "id": "st13", "type": "paragraph", "children": [{ "text": "- 工具：小铲、喷壶、园艺剪\n- 肥料：缓释肥一小把\n- 备用：陶粒垫盆底" }] },
                    { "id": "st14", "type": "paragraph", "children": [{ "text": "1. 先看土\n2. 再看叶\n3. 最后才动手" }] },
                    { "id": "st15", "type": "paragraph", "children": [{ "text": "这周的重点是**控水**和*通风*，==新芽长势不错==，~~天天浇~~的习惯改掉，行内公式 $h = 12\\,cm$ 记一下。" }] },
                    { "id": "st16", "type": "paragraph", "children": [{ "text": "---" }] },
                    p("st17", "等番茄红了，把第一颗果子的照片补进这一页，==这个夏天就完整了==。")
                  ] },
                { "id": "demo_exhibit", "title": "周末看展记录", "pinned": false,
                  "createdAt": iso(now), "updatedAt": iso(now),
                  "doc": [
                    p("de1", "今天去了 UCCA 的「非物质再现」展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。"),
                    p("de2", "想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带=="),
                    { "id": "de3", "type": "heading", "attrs": { "level": 2 }, "children": [{ "text": "实用信息" }] },
                    p("de4", "地址：798 艺术区 UCCA。票价 100 元。")
                  ] },
                { "id": "demo_home", "title": "装修踩坑清单", "pinned": false,
                  "createdAt": iso(now - day), "updatedAt": iso(now - day),
                  "doc": [
                    { "id": "dh1", "type": "paragraph", "children": [{ "text": "- [x] 厨房插座至少留 6 个，台面要带开关" }] },
                    { "id": "dh2", "type": "paragraph", "children": [{ "text": "- [x] 卫生间防水刷到 1.8m，闭水试验做满 48h" }] },
                    { "id": "dh3", "type": "paragraph", "children": [{ "text": "- [ ] 地板和瓷砖之间用极窄收边条，不要过门石" }] },
                    { "id": "dh4", "type": "paragraph", "children": [{ "text": "- [ ] 衣柜做到顶，不要成品柜，顶部积灰严重" }] }
                  ] },
                { "id": "demo_tools", "title": "好用的工具网站", "pinned": false,
                  "createdAt": iso(now - 3 * day), "updatedAt": iso(now - 3 * day),
                  "doc": [
                    p("dt1", "几个日常高频用到的小工具，免费无广告。"),
                    p("dt2", "Excalidraw — 画架构图和流程图最顺手的白板。"),
                    p("dt3", "Carbon — 把代码生成漂亮的分享图，支持 20+ 主题。")
                  ] },
                { "id": "demo_book", "title": "读书笔记｜设计的觉醒", "pinned": false,
                  "createdAt": iso(now - 7 * day), "updatedAt": iso(now - 7 * day),
                  "doc": [
                    p("db1", "田中一光的随笔集，断断续续读了一个月。"),
                    p("db2", "「设计不是一种技能，而是捕捉事物本质的感觉和洞察力。」"),
                    p("db3", "「整理、排布、思考——设计的本质就是这三件事的循环。」")
                  ] },
                { "id": "demo_music", "title": "最近在听的歌", "pinned": false,
                  "createdAt": iso(now - 14 * day), "updatedAt": iso(now - 14 * day),
                  "doc": [
                    { "id": "dm1", "type": "heading", "attrs": { "level": 2 }, "children": [{ "text": "上周循环最多的几首" }] },
                    p("dm2", "She Her Her Hers — Arrows — 吉他前奏一响整个人都松下来了。适合下雨天窝在沙发上单曲循环。"),
                    { "id": "dm3", "type": "musicCard", "url": "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns", "meta": null, "status": "loading" },
                    p("dm4", "陶喆 — 月亮代表谁的心 — 晚上十一点半的地铁上听到这首歌，老歌新唱居然听出了不一样的味道。原来有些旋律不管过多少年都不会过期。"),
                    { "id": "dm5", "type": "musicCard", "url": "https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941", "meta": null, "status": "loading" },
                    p("dm6", "黑裙子 — Our Own Summer — 前奏的鼓点一出来就感觉回到了某个无所事事的夏天傍晚，风吹在脸上是热的，但心里是凉的。"),
                    { "id": "dm7", "type": "musicCard", "url": "https://163cn.tv/7ceoWN8", "meta": null, "status": "loading" },
                    p("dm8", "落日飞车 — My Jinji — 适合晚上开车听，吉他音色软软的，像夏天的风从车窗缝里吹进来。"),
                    { "id": "dm9", "type": "musicCard", "url": "https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg", "meta": null, "status": "loading" }
                  ] }
            ]
        });
        assert_eq!(
            serde_json::to_value(super::sample_data_at(now)).unwrap(),
            legacy
        );
    }
}

/// 列表口径排序（置顶在前、其余按更新时间倒序，稳定排序）：
/// 只排引用且排序键每条只算一次——旧实现每次 App 渲染都克隆
/// 全部备忘，并在每次比较里重复解析 ISO 时间戳（to_millis），
/// 300 篇量测下滚动每帧触发全量重算（Lane T 实测热点）。
fn sorted_refs(data: &BackupFile) -> Vec<&Memo> {
    let mut refs: Vec<&Memo> = data.memos.iter().collect();
    refs.sort_by_cached_key(|m| {
        (
            std::cmp::Reverse(m.pinned.unwrap_or(false)),
            std::cmp::Reverse(m.updated_at.to_millis().unwrap_or(0)),
        )
    });
    refs
}

/// 加载期归一的产物：实数据是否被换入（归一/隔离造成
/// 变更、须写回收敛）+ 本次隔离出的坏篇原文（调用方须先
/// 落隔离区保全，才可写回主库收敛）。
struct StockLoadOutcome {
    changed: bool,
    quarantined: Vec<serde_json::Value>,
}

/// 加载期归一（去兼容第三步 D3 的迁移通道，refactor_remove_
/// compat §4；第四步起作用于模型解析前的原始 JSON（Value））：
/// 持久存量在严格解析前先经迁移通道（core::migrate，与 D2
/// 共用同一套转换函数）逐篇归一 + 结构隔离（见
/// core::migrate::normalize_stock_value：单篇结构坏行整篇
/// 隔离保全、不整库判死；导入路径不走隔离、维持整包严
/// 格），校验（隔离后可被模型严格解析 + 篇数与候选一致）
/// 通过才换入实数据（validate-then-swap）；校验失败原数
/// 据一行不动、调用方照旧对原文严格解析（真损坏走既有
/// 失败态，不因归一失败额外判死）。
///
/// **每次加载都跑、不设完成标记**（2026-11-24 生产故障根
/// 治）：原设计以 localStorage 标记只跑一次，但标记在归一
/// 函数内同步置位、归一写回是其后独立的异步 save——真机
/// 首启归一完成后写回被同秒的 wasm trap 打断（Diag 有
/// MIGRATE 行、无 persisted state applied），标记已落、盘
/// 上存量仍是旧形；单形化后的构建见标记跳过归一、直接严
/// 格解析未归一存量，首个旧形整数（数字 id/毫秒时间戳）
/// 即整库加载失败。归一本身幂等且只在克隆上进行：已归一
/// 的存量命中数为零、不触发写回，逐启重跑的成本只有一次
/// 克隆与遍历——以此换取「任何旧形存量、无论标记状态如
/// 何，都能读起来并收敛写回」。命中统计仅在真有变更时落
/// Diag（MIGRATE 行），避免逐启刷屏。
fn run_stock_migration(raw: &mut serde_json::Value) -> StockLoadOutcome {
    let memo_total = |b: &serde_json::Value| -> usize {
        b.get("memos")
            .and_then(|m| m.as_array())
            .map(|a| a.len())
            .unwrap_or(0)
    };
    let before_memos = memo_total(raw);
    let mut candidate = raw.clone();
    let outcome = moment_core::migrate::normalize_stock_value(&mut candidate);
    let stats = &outcome.stats;
    // 校验：逐篇隔离后的候选须可被模型严格解析、篇数与
    // 候选一致（节点守恒已在通道内逐篇校验，守不住的篇
    // 已被隔离保全，不在此重复整库口径）。
    let kept_memos = memo_total(&candidate);
    let valid = serde_json::from_value::<BackupFile>(candidate.clone())
        .map(|b| b.memos.len() == kept_memos)
        .unwrap_or(false);
    if !valid {
        diag::log(
            "APP",
            "MIGRATE d3 aborted: validation failed, stock untouched src=migrate",
        );
        return StockLoadOutcome {
            changed: false,
            quarantined: Vec::new(),
        };
    }
    let changed = stats.total_changes() > 0;
    if changed {
        *raw = candidate;
        diag::log("APP", &format!("MIGRATE d3 {}", stats.summary()));
        diag::trace("APP", &format!("MIGRATE census {}", stats.census_summary()));
    }
    if !outcome.quarantined.is_empty() {
        diag::log(
            "APP",
            &format!(
                "QUARANTINE isolated={} of {before_memos} -> idb kv {} (originals preserved)",
                outcome.quarantined.len(),
                idb::QUARANTINE_KEY
            ),
        );
    }
    StockLoadOutcome {
        changed,
        quarantined: outcome.quarantined,
    }
}

/// 旧版指南 dg3 段文案（8 秒撤销窗模型时代）：存量
/// guide 与旧种子原形的逐值对账锚——仅 seed_guide_
/// refresh 构造旧原形时用，新种子文案见 sample_data_at。
const LEGACY_DG3_TEXT: &str =
    "在备忘列表里左滑任意一行，可以置顶或删除。删除后 8 秒内，点屏幕底部提示里的「撤销」可以恢复。";

/// 种子指南文案一次性刷新（feat_web_recycle_bin；原
/// 生 guide-refresh 的 Web 等值，立项见 docs/reports/
/// feat_web_recycle_bin.md）：删除模型改回收页两态后，
/// 种子 guide 的 dg3 段文案随新种子更新；存量 guide
/// 只在首启播种、盘上仍是旧文案。本函数在加载期把
/// 「未被用户动过」的存量 guide 原地换新文，条件与
/// seed_pin_swap 同口径保守（数据主权红线）：
///   · demo_guide 在册且非待删（在回收页里的 guide
///     不碰——与原生 refresh 的 absent 口径对齐）；
///   · 标题与正文与「旧种子原形」逐值一致（旧原形 =
///     新种子 doc 把 dg3 段文本换回 LEGACY_DG3_TEXT；
///     用户改过任一字即视为已表态、整项跳过）；
///   · 时间戳不动（日期分组与显示时间不变）。
/// 状态自止天然幂等：刷新后 doc 即新种子原形、不再
/// 等于旧原形，逐启重跑零命中、无完成标记（与
/// seed_pin_swap 同口径）。须在 seed_pin_swap 之前跑：
/// pin 互换的前提含 guide 与（新）种子原形逐值一致，
/// 先刷新才不挡存量库的置顶互换。返回 true 供调用方
/// 并入写回收敛并记 Diag。
/// 精简前种子指南旧 doc（13 块，2027-01-02 精简
/// 保留裁定换 6 块试一试清单）：刷新判据参照系，
/// 只读、永不播种。构造口径与旧 sample_data 逐值
/// 一致（p/bold_p/md 同形）。
fn legacy_guide_doc() -> Vec<moment_core::Node> {
    use moment_core::Node;
    let text_node = |text: &str| Node {
        text: Some(text.to_string()),
        ..Default::default()
    };
    let block = |id: &str, children: Vec<Node>| Node {
        node_type: Some("paragraph".to_string()),
        id: Some(id.to_string()),
        children: Some(children),
        ..Default::default()
    };
    let p = |id: &str, text: &str| {
        let mut child = text_node(text);
        child.bold = Some(true);
        block(id, vec![child])
    };
    let md = |id: &str, text: &str| {
        block(id, vec![text_node(text)])
    };
    vec![
        p("dg1", "这篇备忘演示常用手势与操作，边看边试，试完删掉即可。"),
        p("dg2", "左滑一行"),
        p("dg3", "在备忘列表里左滑任意一行，可以置顶或删除。删除的备忘会进入设置页的回收页：点底部提示里的「撤销」可马上恢复，之后也能在回收页里恢复或彻底删除。"),
        p("dg4", "长按拖拽排序"),
        p("dg5", "在编辑页长按任意一块（约半秒）把它拾起，拖到目标位置放下即可排序。正在编辑的块长按是选择文字，不会拾起。"),
        md("dg6", "- [ ] 试一试：长按这行，把它拖到最上面"),
        p("dg7", "斜杠插入"),
        p("dg8", "在空段落里输入 / ，可以插入标题、待办、图片、卡片等各种块。"),
        p("dg9", "双栏"),
        p("dg10", "宽屏下打开编辑页菜单里的双栏开关，左右两栏可以各自混排、独立滚动。"),
        p("dg11", "搜索与备份"),
        p("dg12", "点列表顶部的搜索胶囊，可以按标题和正文搜索；到设置页可以导出 ZIP 备份，换设备时再导入恢复。"),
        md("dg13", "- [ ] 试一试：长按列表里任意一篇笔记进入多选，勾选几篇一起导出或删除"),
    ]
}

fn seed_guide_refresh(data: &mut BackupFile) -> bool {
    let reference = sample_data_at(1_700_000_000_000);
    let Some(guide_seed) = reference
        .memos
        .iter()
        .find(|m| m.id.to_string() == "demo_guide")
    else {
        return false;
    };
    // 旧种子原形集：新种子 doc 逐项回退历次演进——
    // 小节粗体段落回退 H2 标题块（2026-12-09 常规粗
    // 体改判前的紧邻旧形）、dg3 段文本换回旧文案、
    // 去 dg13（多选试行条加入前）。种子演进多次后仅
    // 认紧邻旧形会使更早存量 guide 永久不被刷新、连
    // 带 pin 互换前提不满足（2026-12-06 双态合流分
    // 诊实证），故旧原形集全认：{H2 形, H2+旧 dg3,
    // H2+旧 dg3 去 dg13}，命中任一即整 doc 换新种
    // 子原形。
    let heading_form = |doc: &[moment_core::Node]| {
        let mut d = doc.to_vec();
        for n in d.iter_mut() {
            if matches!(
                n.id.as_deref(),
                Some("dg2" | "dg4" | "dg7" | "dg9" | "dg11")
            ) {
                n.node_type = Some("heading".to_string());
                n.attrs.level = Some(2);
                if let Some(child) =
                    n.children.as_mut().and_then(|c| c.first_mut())
                {
                    child.bold = None;
                }
            }
        }
        d
    };
    // 全剥粗体变体（线 BX 定因）：2026-12-09 常规粗
    // 体改判前种子 p 段不带 bold，老存量 guide 子项
    // bold 全缺席；只剥标题子项的旧原形与之逐值不
    // 等、刷新永不命中。三基形各派生全剥变体并认。
    let strip_all_bold = |doc: &[moment_core::Node]| {
        let mut d = doc.to_vec();
        for n in d.iter_mut() {
            if let Some(children) = n.children.as_mut() {
                for child in children.iter_mut() {
                    child.bold = None;
                }
            }
        }
        d
    };
    let legacy_base = legacy_guide_doc();
    let legacy_doc = heading_form(&legacy_base);
    let mut legacy_dg3_doc = legacy_doc.clone();
    let mut swapped = false;
    for n in legacy_dg3_doc.iter_mut() {
        if n.id.as_deref() == Some("dg3") {
            if let Some(child) = n.children.as_mut().and_then(|c| c.first_mut()) {
                child.text = Some(LEGACY_DG3_TEXT.to_string());
                swapped = true;
            }
        }
    }
    if !swapped {
        return false;
    }
    let legacy_doc_pre_dg13: Vec<_> = legacy_dg3_doc
        .iter()
        .filter(|n| n.id.as_deref() != Some("dg13"))
        .cloned()
        .collect();
    // dg6 演进回退（线 BX 定因）：dg6 曾为真 todo 节点
    // （attrs.checked=false、正文无「- [ ] 」前缀），
    // 后随种子 MD 源形改判为 paragraph「- [ ] …」——旧
    // 原形集缺此回退时，老存量 guide（todo 形 dg6）永
    // 不命中刷新、连带 pin 互换前提不满足。三基形各
    // 派生 dg6-todo 变体一并认账。
    let dg6_todo_form = |doc: &[moment_core::Node]| {
        let mut d = doc.to_vec();
        for n in d.iter_mut() {
            if n.id.as_deref() == Some("dg6") {
                if let Some(child) =
                    n.children.as_mut().and_then(|c| c.first_mut())
                {
                    if let Some(t) = child.text.as_deref() {
                        if let Some(rest) = t.strip_prefix("- [ ] ") {
                            child.text = Some(rest.to_string());
                            n.node_type = Some("todo".to_string());
                            n.attrs.checked = Some(false);
                        }
                    }
                }
            }
        }
        d
    };
    let legacy_forms = [
        legacy_base.clone(),
        legacy_doc.clone(),
        legacy_dg3_doc.clone(),
        legacy_doc_pre_dg13.clone(),
        dg6_todo_form(&legacy_doc),
        dg6_todo_form(&legacy_dg3_doc),
        dg6_todo_form(&legacy_doc_pre_dg13),
        strip_all_bold(&legacy_doc),
        strip_all_bold(&legacy_dg3_doc),
        strip_all_bold(&legacy_doc_pre_dg13),
        dg6_todo_form(&strip_all_bold(&legacy_doc)),
        dg6_todo_form(&strip_all_bold(&legacy_dg3_doc)),
        dg6_todo_form(&strip_all_bold(&legacy_doc_pre_dg13)),
    ];
    for m in data.memos.iter_mut() {
        if m.id.to_string() == "demo_guide"
            && m.deleted_at.is_none()
            && m.title == guide_seed.title
            && legacy_forms.iter().any(|f| &m.doc == f)
        {
            m.doc = guide_seed.doc.clone();
            return true;
        }
    }
    false
}

/// 种子 demo 篇正文常规粗体刷新（2026-12-09 用户
/// 裁定种子全集）：存量 demo 五篇未被改动（doc 与
/// 旧种子原形逐值一致，旧原形 = 新种子 doc 剥除
/// 段落/待办粗体标记派生）才原地换新 doc；改过/
/// 待删不碰。状态自止幂等、无完成标记（与
/// seed_guide_refresh 同口径）。返回换新篇数。
fn seed_demo_bold_refresh(data: &mut BackupFile) -> usize {
    let reference = sample_data_at(1_700_000_000_000);
    let mut changed = 0;
    for seed in reference.memos.iter().filter(|m| {
        matches!(
            m.id.to_string().as_str(),
            "demo_exhibit"
                | "demo_home"
                | "demo_tools"
                | "demo_book"
                | "demo_music"
        )
    }) {
        let mut legacy_doc = seed.doc.clone();
        for n in legacy_doc.iter_mut() {
            // meta 规范化（线 BX 定因）：存量 JSON 的
            // "meta":null 反序列化为 None，种子直构
            // 为 Some(Null)——逐值比对前归一，否则
            // demo_music 永不命中粗体刷新。
            if matches!(n.meta, Some(serde_json::Value::Null)) {
                n.meta = None;
            }
            if matches!(n.node_type.as_deref(), Some("paragraph" | "todo")) {
                if let Some(children) = n.children.as_mut() {
                    for c in children.iter_mut() {
                        c.bold = None;
                    }
                }
            }
        }
        if legacy_doc == seed.doc {
            continue;
        }
        for m in data.memos.iter_mut() {
            // 存量侧同归一 meta（直构 Some(Null) 与反
            // 序列化 None 同认）。
            let mut stock_doc = m.doc.clone();
            for n in stock_doc.iter_mut() {
                if matches!(n.meta, Some(serde_json::Value::Null)) {
                    n.meta = None;
                }
            }
            if m.id == seed.id
                && m.deleted_at.is_none()
                && m.title == seed.title
                && stock_doc == legacy_doc
            {
                m.doc = seed.doc.clone();
                changed += 1;
            }
        }
    }
    changed
}

/// demo_music dm3 QQ 死短链定向修复
/// （fix_qq_card_url_extract，2026-12-31；iOS
/// repairDemoMusicDm3 等值）：种子 dm3 原为 QQ
/// 分享短链、已过期失效，种子改存标准长链
/// songDetail/MID。存量 demo_music 已被用户改
/// 过时 seed_demo_bold_refresh 未改动才换的口
/// 径救不了，故定向修复只认 dm3 节点恰为旧死
/// 短链一格：换长链 + status=loading +
/// meta=null，其余节点/标题/时间戳零触碰；缺
/// 篇/待删/已换/用户已改链不碰。状态自止幂等、
/// 无完成标记（与 seed_guide_refresh 同口径，
/// 修复后 url 不再等于旧死链、逐启零命中）。
/// 旧死链字面仅此一处为判据残留。
fn seed_dm3_qq_repair(data: &mut BackupFile) -> bool {
    const DEAD: &str =
        "https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO";
    const LONG: &str =
        "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns";
    for m in data.memos.iter_mut() {
        if m.id.to_string() != "demo_music" || m.deleted_at.is_some() {
            continue;
        }
        for n in m.doc.iter_mut() {
            if n.id.as_deref() == Some("dm3") && n.url.as_deref() == Some(DEAD) {
                n.url = Some(LONG.to_string());
                n.status = Some("loading".to_string());
                n.meta = Some(serde_json::Value::Null);
                return true;
            }
        }
    }
    false
}

/// 种子待办 MD 化刷新（2026-12-10 用户裁定）：
/// 种子待办原为真型 todo 块，点击只打勾/取消、
/// 进不了 Md 编辑态；现行种子改与 /待办同构的
/// MD 源码段。存量 guide/mix/home 未被改动（doc
/// 与旧原形逐值一致，旧原形 = 新种子 doc 把 MD
/// 待办段回退真型 todo，含粗体/无粗体两形）才
/// 原地换新 doc；改过/待删不碰。状态自止幂等。
fn seed_todo_md_refresh(data: &mut BackupFile) -> usize {
    let reference = sample_data_at(1_700_000_000_000);
    let mut changed = 0;
    for seed in reference.memos.iter().filter(|m| {
        matches!(
            m.id.to_string().as_str(),
            "demo_guide" | "demo_mix" | "demo_home"
        )
    }) {
        let legacy = |bold: bool| {
            let mut doc = seed.doc.clone();
            for n in doc.iter_mut() {
                let Some(child) =
                    n.children.as_mut().and_then(|c| c.first_mut())
                else { continue };
                let Some(text) = child.text.clone() else { continue };
                let (checked, rest) =
                    if let Some(r) = text.strip_prefix("- [x] ") {
                        (true, r)
                    } else if let Some(r) = text.strip_prefix("- [ ] ") {
                        (false, r)
                    } else { continue };
                n.node_type = Some("todo".to_string());
                n.attrs.checked = Some(checked);
                child.text = Some(rest.to_string());
                child.bold = if bold { Some(true) } else { None };
            }
            doc
        };
        let (legacy_bold, legacy_plain) = (legacy(true), legacy(false));
        // 指南更早旧形：小节 H2 标题块 + 真型待办。
        let mut legacy_guide = legacy_bold.clone();
        for n in legacy_guide.iter_mut() {
            if matches!(
                n.id.as_deref(),
                Some("dg2" | "dg4" | "dg7" | "dg9" | "dg11")
            ) {
                n.node_type = Some("heading".to_string());
                n.attrs.level = Some(2);
                if let Some(c) =
                    n.children.as_mut().and_then(|c| c.first_mut())
                {
                    c.bold = None;
                }
            }
        }
        for m in data.memos.iter_mut() {
            if m.id == seed.id
                && m.deleted_at.is_none()
                && m.title == seed.title
                && (m.doc == legacy_bold
                    || m.doc == legacy_plain
                    || m.doc == legacy_guide)
            {
                m.doc = seed.doc.clone();
                changed += 1;
            }
        }
    }
    changed
}

/// 种子置顶一次性调整（pin-guide）：种子置顶篇由 demo_home
/// 改为 demo_guide 后，存量库里仍是旧安排（种子只在首启写
/// 入、存量早已落盘）。加载期在模型层做一次性互换，条件
/// 保守（数据主权红线——绝不强改用户的置顶选择）：
///   · 两篇都按种子 id 在册，且都不是待删（deletedAt）项；
///   · demo_home 仍为置顶、demo_guide 仍未置顶（用户若已
///     自行取消 demo_home 的置顶，视为已表态，不干预）；
///   · 两篇标题与正文都与种子原形逐值一致（标题字符串 +
///     doc 节点全等比对；时间戳不参与——存量时间戳是用户
///     首启时刻，与种子构造时刻天然不同）。
/// 任一不满足即整项跳过。满足才互换 pinned（时间戳不动，
/// 免改两篇的日期分组与显示时间），返回 true 供调用方并
/// 入写回收敛并记 Diag。无完成标记：互换后的状态本身不
/// 再满足触发条件，逐启重跑天然幂等（与 run_stock_migration
/// 同口径，见其 2026-11-24 故障根治说明）。
fn seed_pin_swap(data: &mut BackupFile) -> bool {
    // 种子原形参照：只取标题与正文，构造时刻任意（时间
    // 戳不参与比对），用金标同款固定时刻保证恒在合法域。
    let reference = sample_data_at(1_700_000_000_000);
    let seed_form = |id: &str| reference.memos.iter().find(|m| m.id.to_string() == id);
    let is_seed_form = |m: &Memo, seed: &Memo| {
        m.deleted_at.is_none() && m.title == seed.title && m.doc == seed.doc
    };
    let (Some(home_seed), Some(guide_seed)) =
        (seed_form("demo_home"), seed_form("demo_guide"))
    else {
        return false;
    };
    let home_ok = data.memos.iter().any(|m| {
        m.id.to_string() == "demo_home"
            && m.pinned.unwrap_or(false)
            && is_seed_form(m, home_seed)
    });
    let guide_ok = data.memos.iter().any(|m| {
        m.id.to_string() == "demo_guide"
            && !m.pinned.unwrap_or(false)
            && is_seed_form(m, guide_seed)
    });
    if !home_ok || !guide_ok {
        return false;
    }
    for m in data.memos.iter_mut() {
        match m.id.to_string().as_str() {
            "demo_home" => m.pinned = Some(false),
            "demo_guide" => m.pinned = Some(true),
            _ => {}
        }
    }
    true
}

/// 空库播种（2026-12-03 用户改判，supersede
/// 2026-12-02 的「记录为零即播」）：播种门 =
/// 记录为零 且 收口标记缺失。标记
/// （seed_demo_backfilled）语义 = 「本库已完成
/// 初始化」：播种收口、出生数据、导入 apply 强
/// 制置真、存量非空加载盖戳四路同归（[208] 居
/// 所机制不变——IDB 信封 / SQLite meta 双桥同
/// 行）。故：真首启/全新数据（标记缺失）才整集
/// 播种（种子集 = sample_data_at 的 8 篇：使用
/// 指南 + 块混搭 + 同行混排 + 原版示例 5 条；《第一篇备忘》从未入
/// Web 种子集、原生侧同批退出，双端同集）；
/// 删光后逐篇定删、导入空备份替换全库等「空库
/// + 标记在位」情形零重播；清站点数据后标记随
/// 数据全清、属真首启可再播（语义登记见
/// fix_seed_replant_gate_20261203）。非空库绝不
/// 播种：不按 id 补缺（[208] 的导入零回填由触
/// 发面与导入收口双保证）。回收页里的待删篇仍
/// 是记录——全数待删不算空库、不重播。只换
/// memos：avatars 等其余字段逐字不动。返回是
/// 否播种，供调用方并入写回收敛并记 Diag。
fn plant_seed_if_empty(data: &mut BackupFile, now: i64) -> bool {
    if !data.memos.is_empty() || data.seed_demo_backfilled {
        return false;
    }
    let seed = sample_data_at(now);
    data.memos = seed.memos;
    data.seed_demo_backfilled = true;
    data.seed_mix_appended = true;
    data.seed_studio_appended = true;
    true
}

/// 块混搭种子篇存量一次性追加（feat_seed_mix_note，
/// 用户 2026-12-09 裁定纳入种子集）：种子集新增
/// demo_mix 一篇，存量非空库加载期幂等追加一次。
/// 与「非空零播种」不冲突——那条管首灌整集，本函
/// 数只追加这一篇新种子且以库内标记收口：
///   · 标记在位 → 零动作（删篇后不复活）；
///   · 空库 → 零动作（首灌整集自带 / 删光定删 /
///     导入空库均不单独追加）；
///   · id 在册（含待删/用户改过）→ 只盖戳，
///     绝不覆盖、绝不复活；
///   · id 缺失 → 追加种子原形（时间戳取追加时刻）
///     并盖戳。
/// 返回是否有变更（追加或盖戳），供调用方并入写
/// 回收敛并记 Diag 决策行。
fn seed_mix_append(data: &mut BackupFile, now: i64) -> bool {
    if data.seed_mix_appended || data.memos.is_empty() {
        return false;
    }
    data.seed_mix_appended = true;
    if data.memos.iter().any(|m| m.id.to_string() == "demo_mix") {
        return true;
    }
    let seed = sample_data_at(now);
    if let Some(mix) = seed
        .memos
        .into_iter()
        .find(|m| m.id.to_string() == "demo_mix")
    {
        data.memos.push(mix);
    }
    true
}

/// 同行混排种子篇存量一次性追加
/// （feat_seed_studio_note，用户 2026-12-11
/// 裁定新增）：口径同 seed_mix_append——标记
/// 在位/空库零动作，id 在册（含待删/改过）
/// 只盖戳，缺失追加种子原形并盖戳。返回是
/// 否有变更，供调用方并入写回收敛并记 Diag。
fn seed_studio_append(data: &mut BackupFile, now: i64) -> bool {
    if data.seed_studio_appended || data.memos.is_empty() {
        return false;
    }
    data.seed_studio_appended = true;
    if data.memos.iter().any(|m| m.id.to_string() == "demo_studio") {
        return true;
    }
    let seed = sample_data_at(now);
    if let Some(studio) = seed
        .memos
        .into_iter()
        .find(|m| m.id.to_string() == "demo_studio")
    {
        data.memos.push(studio);
    }
    true
}

/// 旧设备级补入标记（localStorage）——历史遗留：
/// [208] 时代作收编来源读（设备标记与库分家曾使
/// 导入库被误判未补、冷启回填演示篇——本案定
/// 因）；2026-12-02 改判后播种判定只认库内记录
/// 数、本键与判定彻底脱钩，加载面在位即退役清
/// 理（见 retire_legacy_seed_demo_backfill_
/// mark）。新代码禁止再写本键（verify [208]
/// DB208 锁）。
fn legacy_seed_demo_backfill_marked() -> bool {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| {
            s.get_item("moment_seed_demo_backfill_v1")
                .ok()
                .flatten()
        })
        .is_some()
}

/// 退役旧设备级补入标记：判定已与本键脱钩，加载
/// 面见在位即删除（一次性清理遗留）。
fn retire_legacy_seed_demo_backfill_mark() {
    if let Some(s) = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
    {
        let _ = s.remove_item("moment_seed_demo_backfill_v1");
    }
}

#[cfg(test)]
mod seed_plant_tests {
    use super::*;

    const NOW: i64 = 1_763_961_600_000;

    fn ids(b: &BackupFile) -> Vec<String> {
        b.memos.iter().map(|m| m.id.to_string()).collect()
    }

    /// 种子集恰 8 篇（2026-12-11 同行混排篇纳入）：id 与标题
    /// 逐项锁，且全集无《第一篇备忘》/welcome（退
    /// 出面负对照——任一回潮恰红）。
    #[test]
    fn seed_set_is_exactly_eight_without_first_memo() {
        let seed = sample_data_at(NOW);
        assert_eq!(
            ids(&seed),
            vec![
                "demo_guide".to_string(),
                "demo_mix".to_string(),
                "demo_studio".to_string(),
                "demo_exhibit".to_string(),
                "demo_home".to_string(),
                "demo_tools".to_string(),
                "demo_book".to_string(),
                "demo_music".to_string(),
            ]
        );
        let titles: Vec<String> = seed
            .memos
            .iter()
            .map(|m| m.title.clone().unwrap_or_default())
            .collect();
        assert_eq!(
            titles,
            vec![
                "使用指南".to_string(),
                "周末小旅行计划".to_string(),
                "阳台小花园手记".to_string(),
                "周末看展记录".to_string(),
                "装修踩坑清单".to_string(),
                "好用的工具网站".to_string(),
                "读书笔记｜设计的觉醒".to_string(),
                "最近在听的歌".to_string(),
            ]
        );
        assert!(!titles.iter().any(|t| t == "第一篇备忘"));
        assert!(!ids(&seed).iter().any(|i| i == "welcome"));
    }

    /// 空库播种：记录为零且标记缺失（真首启）→
    /// 整集落入且与同刻种子逐值一致（相对时间分
    /// 布 0/−1/−3/−7/−14 天随参照构造一并锁住）、
    /// 收口记账落字段；再跑幂等（已非空、零动作、
    /// 全库逐值不变）。
    #[test]
    fn plant_seeds_empty_library_with_full_set() {
        let mut stock = sample_data_at(NOW);
        stock.memos.clear();
        stock.seed_demo_backfilled = false;
        assert!(plant_seed_if_empty(&mut stock, NOW));
        assert_eq!(
            serde_json::to_value(&stock).unwrap(),
            serde_json::to_value(sample_data_at(NOW)).unwrap()
        );
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!plant_seed_if_empty(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
    }

    /// 负对照（非空零播种）：只有一篇用户篇的存量
    /// 库——哪怕缺全部 demo、且收口字段未落——逐
    /// 值不变（旧一次性补入形态在此恰红）。
    #[test]
    fn plant_never_touches_nonempty_library() {
        let mut stock = sample_data_at(NOW);
        stock.memos.retain(|m| m.id.to_string() == "demo_guide");
        stock.memos[0].id =
            moment_core::model::Id("user-1".to_string());
        stock.memos[0].title = Some("我的备忘".to_string());
        stock.seed_demo_backfilled = false;
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!plant_seed_if_empty(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
    }

    /// 负对照（待删不算空）：全篇都在回收页（待删
    /// 标记）时记录仍在册——不重播、逐值不变。
    #[test]
    fn plant_counts_pending_deleted_as_records() {
        let mut stock = sample_data_at(NOW);
        for m in stock.memos.iter_mut() {
            m.deleted_at = Some(NOW);
        }
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!plant_seed_if_empty(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
    }

    /// 新门核心负对照（2026-12-03 改判）：记录为
    /// 零但收口标记在位（删光定删后重启 / 导入空备
    /// 份的库内形态）→ 零重播、逐值不变。旧「空库
    /// 即播」形态在此恰红。
    #[test]
    fn plant_skips_empty_library_with_marker() {
        let mut stock = sample_data_at(NOW);
        stock.memos.clear();
        stock.seed_demo_backfilled = true;
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!plant_seed_if_empty(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
    }

    /// 混搭篇存量追加（feat_seed_mix_note）：非空
    /// 未收口库追加恰一篇种子原形并盖戳；再跑幂
    /// 等零动作。负对照：标记在位不追加（删篇不
    /// 复活）、空库不单独追加、id 在册改过只盖戳
    /// 不覆盖、待删在册只盖戳不复活。
    #[test]
    fn seed_mix_append_stock_once_and_idempotent() {
        let mut stock = sample_data_at(NOW);
        stock.memos.retain(|m| m.id.to_string() != "demo_mix");
        stock.seed_mix_appended = false;
        assert!(seed_mix_append(&mut stock, NOW));
        assert!(stock.seed_mix_appended);
        let mix: Vec<_> = stock
            .memos
            .iter()
            .filter(|m| m.id.to_string() == "demo_mix")
            .collect();
        assert_eq!(mix.len(), 1);
        let reference = sample_data_at(NOW);
        let seed_mix = reference
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_mix")
            .unwrap();
        assert_eq!(mix[0].doc, seed_mix.doc);
        assert_eq!(mix[0].title, seed_mix.title);
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!seed_mix_append(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
    }

    /// 混搭篇块形态锁（feat_seed_mix_note）：每块
    /// MD 源码须被 core md_classify 认成预期型
    /// （与 / 产物同构的机器判据），待办为真型
    /// 节点，标签/高亮住正文文本。
    #[test]
    fn seed_mix_blocks_classify_as_slash_products() {
        use moment_core::MdKind;
        let seed = sample_data_at(NOW);
        let mix = seed
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_mix")
            .unwrap();
        let text_of = |id: &str| {
            mix.doc
                .iter()
                .find(|n| n.id.as_deref() == Some(id))
                .and_then(|n| n.children.as_ref())
                .and_then(|c| c.first())
                .and_then(|c| c.text.clone())
                .unwrap()
        };
        assert!(matches!(
            moment_core::md_classify(&text_of("mx2")),
            Some(MdKind::Heading { level: 2, .. })
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("mx3")),
            Some(MdKind::Quote(_))
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("mx7")),
            Some(MdKind::Callout { .. })
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("mx8")),
            Some(MdKind::Heading { level: 3, .. })
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("mx9")),
            Some(MdKind::Table { .. })
        ));
        // 块公式/代码围栏同为 Code 分类面（公式经
        // mathml 渲染、代码经 pre 渲染，源码形态锁
        // 围栏本身）。
        assert!(text_of("mx10").starts_with("$$\n"));
        assert!(text_of("mx11").starts_with("```text\n"));
        assert!(matches!(
            moment_core::md_classify(&text_of("mx12")),
            Some(MdKind::Divider)
        ));
        for id in ["mx4", "mx5", "mx6"] {
            let n = mix
                .doc
                .iter()
                .find(|n| n.id.as_deref() == Some(id))
                .unwrap();
            // /待办同构 MD 源码段（2026-12-10 改判，
            // 真型 todo 点击进不了 Md 编辑态）。
            assert_eq!(n.node_type.as_deref(), Some("paragraph"));
            assert!(matches!(
                moment_core::md_classify(&text_of(id)),
                Some(MdKind::List { .. })
            ));
        }
        assert!(text_of("mx1").contains("#旅行"));
        assert!(text_of("mx13").contains("==这一趟就完整了=="));
    }

    #[test]
    fn seed_mix_append_negative_controls() {
        // 标记在位且篇已删净：不复活。
        let mut stock = sample_data_at(NOW);
        stock.memos.retain(|m| m.id.to_string() != "demo_mix");
        assert!(stock.seed_mix_appended);
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!seed_mix_append(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
        // 空库未收口：不单独追加（首灌/删光语义）。
        let mut empty = sample_data_at(NOW);
        empty.memos.clear();
        empty.seed_mix_appended = false;
        assert!(!seed_mix_append(&mut empty, NOW));
        assert!(empty.memos.is_empty());
        assert!(!empty.seed_mix_appended);
        // id 在册且用户改过：只盖戳、不覆盖。
        let mut edited = sample_data_at(NOW);
        edited.seed_mix_appended = false;
        for m in edited.memos.iter_mut() {
            if m.id.to_string() == "demo_mix" {
                m.title = Some("我改过的标题".to_string());
            }
        }
        assert!(seed_mix_append(&mut edited, NOW));
        assert!(edited.seed_mix_appended);
        let mix = edited
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_mix")
            .unwrap();
        assert_eq!(mix.title.as_deref(), Some("我改过的标题"));
        // 待删在册：只盖戳、不复活不新增。
        let mut recycled = sample_data_at(NOW);
        recycled.seed_mix_appended = false;
        for m in recycled.memos.iter_mut() {
            if m.id.to_string() == "demo_mix" {
                m.deleted_at = Some(NOW);
            }
        }
        let n = recycled.memos.len();
        assert!(seed_mix_append(&mut recycled, NOW));
        assert_eq!(recycled.memos.len(), n);
        assert!(recycled
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_mix")
            .unwrap()
            .deleted_at
            .is_some());
    }

    /// 同行混排篇存量追加（feat_seed_studio_note）：
    /// 非空未收口库追加恰一篇种子原形并盖戳、再跑
    /// 幂等；负对照：标记在位删篇不复活、空库不
    /// 单独追加、id 在册改过只盖戳不覆盖、待删在
    /// 册只盖戳不复活。
    #[test]
    fn seed_studio_append_stock_once_and_negative_controls() {
        let mut stock = sample_data_at(NOW);
        stock.memos.retain(|m| m.id.to_string() != "demo_studio");
        stock.seed_studio_appended = false;
        assert!(seed_studio_append(&mut stock, NOW));
        assert!(stock.seed_studio_appended);
        let studio: Vec<_> = stock
            .memos
            .iter()
            .filter(|m| m.id.to_string() == "demo_studio")
            .collect();
        assert_eq!(studio.len(), 1);
        let reference = sample_data_at(NOW);
        let seed_studio = reference
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_studio")
            .unwrap();
        assert_eq!(studio[0].doc, seed_studio.doc);
        let before = serde_json::to_value(&stock).unwrap();
        assert!(!seed_studio_append(&mut stock, NOW));
        assert_eq!(serde_json::to_value(&stock).unwrap(), before);
        // 标记在位且篇已删净：不复活。
        let mut gone = sample_data_at(NOW);
        gone.memos.retain(|m| m.id.to_string() != "demo_studio");
        assert!(gone.seed_studio_appended);
        let before = serde_json::to_value(&gone).unwrap();
        assert!(!seed_studio_append(&mut gone, NOW));
        assert_eq!(serde_json::to_value(&gone).unwrap(), before);
        // 空库未收口：不单独追加。
        let mut empty = sample_data_at(NOW);
        empty.memos.clear();
        empty.seed_studio_appended = false;
        assert!(!seed_studio_append(&mut empty, NOW));
        assert!(empty.memos.is_empty() && !empty.seed_studio_appended);
        // id 在册改过 / 待删：只盖戳不覆盖不复活。
        for deleted in [false, true] {
            let mut stock = sample_data_at(NOW);
            stock.seed_studio_appended = false;
            for m in stock.memos.iter_mut() {
                if m.id.to_string() == "demo_studio" {
                    m.title = Some("我改过的标题".to_string());
                    if deleted {
                        m.deleted_at = Some(NOW);
                    }
                }
            }
            let n = stock.memos.len();
            assert!(seed_studio_append(&mut stock, NOW));
            assert!(stock.seed_studio_appended);
            assert_eq!(stock.memos.len(), n);
            let m = stock
                .memos
                .iter()
                .find(|m| m.id.to_string() == "demo_studio")
                .unwrap();
            assert_eq!(m.title.as_deref(), Some("我改过的标题"));
            assert_eq!(m.deleted_at.is_some(), deleted);
        }
    }

    /// 同行混排篇块形态锁（feat_seed_studio_note）：
    /// 同页块与块（MD 源码段经 md_classify 认预期
    /// 型）、块与块同行（callout+短代码原子同段）、
    /// 普通文本与块混排（文本节点与引用原子同
    /// 段）；原子合规 validate 零报账。
    #[test]
    fn seed_studio_blocks_classify_and_atoms_same_line() {
        use moment_core::MdKind;
        let seed = sample_data_at(NOW);
        let studio = seed
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_studio")
            .unwrap();
        assert_eq!(studio.doc.len(), 17);
        assert!(moment_core::validate_inline_atoms(&studio.doc).is_empty());
        let node = |id: &str| {
            studio
                .doc
                .iter()
                .find(|n| n.id.as_deref() == Some(id))
                .unwrap()
        };
        let text_of = |id: &str| {
            node(id).children.as_ref().unwrap()[0]
                .text
                .clone()
                .unwrap()
        };
        // 同页块与块：/ 产物 MD 源码段逐型认账。
        assert!(matches!(
            moment_core::md_classify(&text_of("st2")),
            Some(MdKind::Heading { level: 2, .. })
        ));
        for id in ["st5", "st6", "st13", "st14"] {
            assert!(matches!(
                moment_core::md_classify(&text_of(id)),
                Some(MdKind::List { .. })
            ), "{id}");
        }
        assert!(matches!(
            moment_core::md_classify(&text_of("st7")),
            Some(MdKind::Quote(_))
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("st8")),
            Some(MdKind::Callout { .. })
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("st9")),
            Some(MdKind::Heading { level: 3, .. })
        ));
        assert!(matches!(
            moment_core::md_classify(&text_of("st10")),
            Some(MdKind::Table { .. })
        ));
        assert!(text_of("st11").starts_with("$$\n"));
        assert!(text_of("st12").starts_with("```text\n"));
        assert!(matches!(
            moment_core::md_classify(&text_of("st16")),
            Some(MdKind::Divider)
        ));
        // 普通文本与块同行：文本-引用原子-文本。
        let kinds = |id: &str| {
            node(id)
                .children
                .as_ref()
                .unwrap()
                .iter()
                .map(|c| {
                    c.node_type
                        .clone()
                        .unwrap_or_else(|| "text".to_string())
                })
                .collect::<Vec<_>>()
        };
        assert_eq!(kinds("st3"), vec!["text", "quote", "text"]);
        // 块与块同行：callout 原子-文本-短代码原子-文本。
        assert_eq!(
            kinds("st4"),
            vec!["callout", "text", "codeBlock", "text"]
        );
        let st4 = node("st4").children.as_ref().unwrap();
        assert_eq!(st4[0].callout_type.as_deref(), Some("tip"));
        assert_eq!(
            st4[2].children.as_ref().unwrap()[0].text.as_deref(),
            Some("dry?water:wait")
        );
        assert!(text_of("st1").contains("#阳台"));
        assert!(text_of("st15").contains("**控水**"));
        assert!(text_of("st17").contains("==这个夏天就完整了=="));
    }

    /// guide 刷新旧形变体（2026-12-06 分诊）：dg13
    /// 加入前且 dg3 为旧文案的存量 guide 须被刷新到
    /// 新种子原形，且随后 pin 互换前提成立；用户改过
    /// 任一字则不刷新（负对照）。
    #[test]
    fn guide_refresh_recognizes_pre_dg13_legacy() {
        let mut stock = sample_data_at(NOW);
        for m in stock.memos.iter_mut() {
            match m.id.to_string().as_str() {
                "demo_guide" => {
                    m.pinned = Some(false);
                    m.doc = legacy_guide_doc();
                    m.doc.retain(|n| n.id.as_deref() != Some("dg13"));
                    for n in m.doc.iter_mut() {
                        // 旧原形全集无粗体（与
                        // heading_form 同口径）。
                        for c in n.children.as_mut().unwrap().iter_mut() {
                            c.bold = None;
                        }
                        if matches!(
                            n.id.as_deref(),
                            Some("dg2" | "dg4" | "dg7" | "dg9" | "dg11")
                        ) {
                            n.node_type = Some("heading".to_string());
                            n.attrs.level = Some(2);
                        }
                        if n.id.as_deref() == Some("dg3") {
                            n.children.as_mut().unwrap()[0].text =
                                Some(LEGACY_DG3_TEXT.to_string());
                        }
                    }
                }
                "demo_home" => m.pinned = Some(true),
                _ => {}
            }
        }
        assert!(seed_guide_refresh(&mut stock));
        assert!(seed_pin_swap(&mut stock));
        let guide = stock
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_guide")
            .unwrap();
        assert_eq!(guide.pinned, Some(true));
        assert_eq!(guide.doc.len(), 6);
        // 负对照：改过一字的旧形不刷新
        let mut stock2 = sample_data_at(NOW);
        for m in stock2.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.doc = legacy_guide_doc();
                m.doc.retain(|n| n.id.as_deref() != Some("dg13"));
                for n in m.doc.iter_mut() {
                    if n.id.as_deref() == Some("dg3") {
                        n.children.as_mut().unwrap()[0].text =
                            Some(format!("{LEGACY_DG3_TEXT}改"));
                    }
                }
            }
        }
        assert!(!seed_guide_refresh(&mut stock2));
        // dg6 真 todo 旧形（线 BX）：H2 + 旧 dg3 + 去
        // dg13 + dg6 todo 节点（checked=false、正文无
        // 前缀）须命中刷新并连带 pin 互换。
        let mut stock3 = sample_data_at(NOW);
        for m in stock3.memos.iter_mut() {
            match m.id.to_string().as_str() {
                "demo_guide" => {
                    m.pinned = Some(false);
                    m.doc = legacy_guide_doc();
                    m.doc.retain(|n| n.id.as_deref() != Some("dg13"));
                    for n in m.doc.iter_mut() {
                        for c in n.children.as_mut().unwrap().iter_mut() {
                            c.bold = None;
                        }
                        if matches!(
                            n.id.as_deref(),
                            Some("dg2" | "dg4" | "dg7" | "dg9" | "dg11")
                        ) {
                            n.node_type = Some("heading".to_string());
                            n.attrs.level = Some(2);
                        }
                        if n.id.as_deref() == Some("dg3") {
                            n.children.as_mut().unwrap()[0].text =
                                Some(LEGACY_DG3_TEXT.to_string());
                        }
                        if n.id.as_deref() == Some("dg6") {
                            n.node_type = Some("todo".to_string());
                            n.attrs.checked = Some(false);
                            let child = &mut n.children.as_mut().unwrap()[0];
                            child.text = Some(
                                child
                                    .text
                                    .as_deref()
                                    .unwrap()
                                    .strip_prefix("- [ ] ")
                                    .unwrap()
                                    .to_string(),
                            );
                        }
                    }
                }
                "demo_home" => m.pinned = Some(true),
                _ => {}
            }
        }
        assert!(seed_guide_refresh(&mut stock3));
        assert!(seed_pin_swap(&mut stock3));
    }

    /// 标记回落（2026-12-03 改判）：收口字段缺失
    /// （旧备份反序列化默认 false）且记录为零 →
    /// 按真首启播种并落标记——标记损坏/缺失不堵
    /// 首启，自愈收口。
    #[test]
    fn plant_falls_back_when_marker_missing() {
        let mut stock = sample_data_at(NOW);
        stock.memos.clear();
        stock.seed_demo_backfilled = false;
        assert!(plant_seed_if_empty(&mut stock, NOW));
        assert!(stock.seed_demo_backfilled);
        assert_eq!(stock.memos.len(), 8);
    }
}

#[cfg(test)]
mod seed_pin_tests {
    use super::*;

    const NOW: i64 = 1_763_961_600_000;

    /// 旧存量形态：现行种子构造后把 pinned 翻回旧安排
    /// （guide 未置顶 / home 置顶），其余逐字不动。
    fn old_stock() -> BackupFile {
        let mut b = sample_data_at(NOW);
        for m in b.memos.iter_mut() {
            match m.id.to_string().as_str() {
                "demo_guide" => m.pinned = Some(false),
                "demo_home" => m.pinned = Some(true),
                _ => {}
            }
        }
        b
    }

    fn pin_of(b: &BackupFile, id: &str) -> Option<bool> {
        b.memos
            .iter()
            .find(|m| m.id.to_string() == id)
            .and_then(|m| m.pinned)
    }

    fn as_value(b: &BackupFile) -> serde_json::Value {
        serde_json::to_value(b).unwrap()
    }

    #[test]
    fn swap_applies_to_pristine_old_stock() {
        let mut stock = old_stock();
        assert!(seed_pin_swap(&mut stock));
        assert_eq!(pin_of(&stock, "demo_guide"), Some(true));
        assert_eq!(pin_of(&stock, "demo_home"), Some(false));
        // 除两篇 pinned 外全库逐值不变（时间戳、正文、其余
        // 篇目全等）：期望形态 = 旧存量只翻两处 pinned。
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
        // 幂等：互换后状态不再满足触发条件。
        assert!(!seed_pin_swap(&mut stock));
    }

    #[test]
    fn swap_skips_when_user_unpinned_home() {
        let mut stock = old_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_home" {
                m.pinned = Some(false);
            }
        }
        let before = as_value(&stock);
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(as_value(&stock), before);
        assert_eq!(pin_of(&stock, "demo_guide"), Some(false));
    }

    #[test]
    fn swap_skips_when_guide_missing() {
        let mut stock = old_stock();
        stock.memos.retain(|m| m.id.to_string() != "demo_guide");
        let before = as_value(&stock);
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(as_value(&stock), before);
        assert_eq!(pin_of(&stock, "demo_home"), Some(true));
    }

    #[test]
    fn swap_skips_when_guide_retitled() {
        let mut stock = old_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.title = Some("我的指南".to_string());
            }
        }
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(pin_of(&stock, "demo_home"), Some(true));
        assert_eq!(pin_of(&stock, "demo_guide"), Some(false));
    }

    #[test]
    fn swap_skips_when_home_doc_edited() {
        let mut stock = old_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_home" {
                m.doc.pop();
            }
        }
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(pin_of(&stock, "demo_home"), Some(true));
        assert_eq!(pin_of(&stock, "demo_guide"), Some(false));
    }

    #[test]
    fn swap_skips_when_guide_pending_deleted() {
        let mut stock = old_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.deleted_at = Some(NOW);
            }
        }
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(pin_of(&stock, "demo_home"), Some(true));
    }

    #[test]
    fn swap_noop_on_new_seed_stock() {
        let mut stock = sample_data_at(NOW);
        let before = as_value(&stock);
        assert!(!seed_pin_swap(&mut stock));
        assert_eq!(as_value(&stock), before);
    }

    /// 旧文案存量：新种子原形的 dg3 段换回旧文案。
    fn legacy_guide_stock() -> BackupFile {
        let mut b = heading_form_stock();
        for m in b.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                for n in m.doc.iter_mut() {
                    if n.id.as_deref() == Some("dg3") {
                        n.children.as_mut().unwrap()[0].text =
                            Some(LEGACY_DG3_TEXT.to_string());
                    }
                }
            }
        }
        b
    }

    /// 紧邻旧形存量：新种子原形的小节粗体段落回退
    /// H2 标题块（2026-12-09 常规粗体改判前形态）。
    fn heading_form_stock() -> BackupFile {
        let mut b = sample_data_at(NOW);
        for m in b.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.doc = legacy_guide_doc();
                for n in m.doc.iter_mut() {
                    if matches!(
                        n.id.as_deref(),
                        Some("dg2" | "dg4" | "dg7" | "dg9" | "dg11")
                    ) {
                        n.node_type = Some("heading".to_string());
                        n.attrs.level = Some(2);
                        n.children.as_mut().unwrap()[0].bold = None;
                    }
                }
            }
        }
        b
    }

    #[test]
    fn demo_bold_refresh_pristine_and_edited() {
        // 旧形存量：demo 五篇剥粗体、指南不动。
        let mut stock = sample_data_at(NOW);
        for m in stock.memos.iter_mut() {
            if !matches!(m.id.to_string().as_str(), "demo_guide" | "demo_mix" | "demo_studio") {
                for n in m.doc.iter_mut() {
                    if let Some(children) = n.children.as_mut() {
                        for c in children.iter_mut() {
                            c.bold = None;
                        }
                    }
                }
            }
        }
        // demo_home 待办已 MD 化无粗体可剥，余四篇。
        assert_eq!(seed_demo_bold_refresh(&mut stock), 4);
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
        assert_eq!(seed_demo_bold_refresh(&mut stock), 0);
        // 改过一篇：该篇不换、余篇照换。
        let mut edited = sample_data_at(NOW);
        for m in edited.memos.iter_mut() {
            if !matches!(m.id.to_string().as_str(), "demo_guide" | "demo_mix" | "demo_studio") {
                for n in m.doc.iter_mut() {
                    if let Some(children) = n.children.as_mut() {
                        for c in children.iter_mut() {
                            c.bold = None;
                        }
                    }
                }
            }
            if m.id.to_string() == "demo_music" {
                m.doc[1].children.as_mut().unwrap()[0].text =
                    Some("改过".to_string());
            }
        }
        assert_eq!(seed_demo_bold_refresh(&mut edited), 3);
    }

    #[test]
    fn dm3_qq_repair_targeted_and_idempotent() {
        // fix_qq_card_url_extract：用户已改 demo_music
        // （加新卡/改文）仍只换 dm3 死链一格，其余零
        // 触碰；幂等；待删/已改链不碰。
        let mut stock = sample_data_at(NOW);
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_music" {
                m.doc[1].children.as_mut().unwrap()[0].text =
                    Some("用户改过".to_string());
                for n in m.doc.iter_mut() {
                    if n.id.as_deref() == Some("dm3") {
                        n.url = Some(
                            "https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO"
                                .to_string(),
                        );
                        n.status = Some("error".to_string());
                        n.meta = Some(serde_json::json!({"title": "QQ音乐分享"}));
                    }
                }
            }
        }
        assert!(seed_dm3_qq_repair(&mut stock));
        let music = stock
            .memos
            .iter()
            .find(|m| m.id.to_string() == "demo_music")
            .unwrap();
        let dm3 = music.doc.iter().find(|n| n.id.as_deref() == Some("dm3")).unwrap();
        assert_eq!(
            dm3.url.as_deref(),
            Some("https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns")
        );
        assert_eq!(dm3.status.as_deref(), Some("loading"));
        assert_eq!(dm3.meta, Some(serde_json::Value::Null));
        // 用户改动保留。
        assert_eq!(
            music.doc[1].children.as_ref().unwrap()[0].text.as_deref(),
            Some("用户改过")
        );
        // 幂等：再跑零命中。
        assert!(!seed_dm3_qq_repair(&mut stock));
        // 负对照：现行种子（长链）不命中。
        let mut fresh = sample_data_at(NOW);
        assert!(!seed_dm3_qq_repair(&mut fresh));
    }

#[test]
    fn seed_todo_md_refresh_pristine_and_edited() {
        // 旧形存量：guide/mix/home 待办回退真型。
        let mut stock = sample_data_at(NOW);
        for m in stock.memos.iter_mut() {
            if matches!(m.id.to_string().as_str(),
                "demo_guide" | "demo_mix" | "demo_home") {
                for n in m.doc.iter_mut() {
                    let c = &mut n.children.as_mut().unwrap()[0];
                    let t = c.text.clone().unwrap();
                    if let Some(r) = t.strip_prefix("- [x] ") {
                        n.node_type = Some("todo".into());
                        n.attrs.checked = Some(true);
                        c.text = Some(r.into()); c.bold = Some(true);
                    } else if let Some(r) = t.strip_prefix("- [ ] ") {
                        n.node_type = Some("todo".into());
                        n.attrs.checked = Some(false);
                        c.text = Some(r.into()); c.bold = Some(true);
                    }
                }
            }
        }
        assert_eq!(seed_todo_md_refresh(&mut stock), 3);
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
        assert_eq!(seed_todo_md_refresh(&mut stock), 0);
        // 改过 home 一字：该篇不换。
        let mut edited = stock.clone();
        for m in edited.memos.iter_mut() {
            if m.id.to_string() == "demo_home" {
                m.doc[0].node_type = Some("todo".into());
                m.doc[0].attrs.checked = Some(true);
                let c = &mut m.doc[0].children.as_mut().unwrap()[0];
                c.text = Some("改过".into()); c.bold = Some(true);
            }
        }
        assert_eq!(seed_todo_md_refresh(&mut edited), 0);
    }

    #[test]
    fn guide_refresh_applies_to_heading_form_stock() {
        let mut stock = heading_form_stock();
        assert!(seed_guide_refresh(&mut stock));
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
        assert!(!seed_guide_refresh(&mut stock));
        // 负对照：H2 形改过一字不刷新。
        let mut edited = heading_form_stock();
        for m in edited.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.doc[0].children.as_mut().unwrap()[0].text =
                    Some("改过".to_string());
            }
        }
        let before = as_value(&edited);
        assert!(!seed_guide_refresh(&mut edited));
        assert_eq!(as_value(&edited), before);
    }

    #[test]
    fn guide_refresh_applies_to_pristine_legacy_stock() {
        let mut stock = legacy_guide_stock();
        assert!(seed_guide_refresh(&mut stock));
        // 刷新后全库与新种子原形逐值一致（同 NOW 构造）。
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
        // 幂等：已是新文案不再触发。
        assert!(!seed_guide_refresh(&mut stock));
    }

    #[test]
    fn guide_refresh_skips_when_guide_edited() {
        let mut stock = legacy_guide_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                // 改一字模拟用户编辑（原 pop 末段在 dg13
                // 旧形变体入集后与合法旧形不可分，2026-12-06
                // 分诊改判编辑模拟方式，判据不变）。
                if let Some(n) = m.doc.iter_mut().find(|n| n.id.as_deref() == Some("dg3")) {
                    n.children.as_mut().unwrap()[0].text =
                        Some(format!("{LEGACY_DG3_TEXT}改"));
                }
            }
        }
        let before = as_value(&stock);
        assert!(!seed_guide_refresh(&mut stock));
        assert_eq!(as_value(&stock), before);
    }

    #[test]
    fn guide_refresh_skips_when_guide_pending_deleted() {
        let mut stock = legacy_guide_stock();
        for m in stock.memos.iter_mut() {
            if m.id.to_string() == "demo_guide" {
                m.deleted_at = Some(NOW);
            }
        }
        assert!(!seed_guide_refresh(&mut stock));
    }

    #[test]
    fn guide_refresh_then_pin_swap_still_applies() {
        // 旧存量全形（置顶旧安排 + guide 旧文案）：先刷
        // 新、后互换，两步都生效，终态 = 新种子全形——
        // 刷新不挡 pin 互换的逐值前提。
        let mut stock = legacy_guide_stock();
        for m in stock.memos.iter_mut() {
            match m.id.to_string().as_str() {
                "demo_guide" => m.pinned = Some(false),
                "demo_home" => m.pinned = Some(true),
                _ => {}
            }
        }
        assert!(seed_guide_refresh(&mut stock));
        assert!(seed_pin_swap(&mut stock));
        assert_eq!(as_value(&stock), as_value(&sample_data_at(NOW)));
    }
}

/// 删除模型 = 回收页两态模型（feat_web_recycle_bin）：
/// 软删/恢复/定删漏斗与回收页组件在 recycle 模块（原生
/// 对齐真值源见该模块头注）。旧 8 秒撤销窗机制（到期
/// 真删一族）已整套退役、零残留。

async fn sleep_ms(ms: u32) {
    let mut eval = document::eval(&format!("setTimeout(() => dioxus.send(null), {ms});"));
    let _ = eval.recv::<serde_json::Value>().await;
}

#[component]
fn App() -> Element {
    let mut data = use_signal(sample_data);
    let mut manifest = use_signal(|| EMPTY_MANIFEST.to_string());
    // 状态 toast 只报用户动作的结果（导入/导出等），启动不弹
    // （原版首开无 toast）；种子/已加载只记诊断日志。
    let status = use_signal(String::new);
    // 撤销 toast 呈现值（两态模型）：(备忘 id, deletedAt
    // 时刻)——toast 纯反馈 + 快捷撤销，呈现与收起零状态
    // 副作用；回收集本体由 deletedAt 标记集派生（见
    // recycle 模块），本信号只管 toast 呈现。
    let mut undo_toast = use_signal(|| Option::<(String, i64)>::None);
    // 批量软删的撤销组（impl_list_multiselect）：多
    // 选删除一次提交的全部篇 id（提交序）；toast 撤
    // 销据此整组恢复。单篇软删恒空组。组随 toast 同
    // 生命周期（下方 effect：toast 退场即组散）。
    let mut undo_group = use_signal(Vec::<String>::new);
    use_effect(move || {
        if undo_toast.read().is_none() && !undo_group.peek().is_empty() {
            undo_group.set(Vec::new());
        }
    });
    // 列表多选（impl_list_multiselect）：模式/勾选
    // 集/导出面板阶段（0 无 1 格式 2 打包）/已选格
    // 式/导出完成 toast——行长按进入、底部操作栏
    // 承担导出与删除，与原生同定案同口径。
    let mut multi_active = use_signal(|| false);
    let mut multi_sel = use_signal(std::collections::HashSet::<String>::new);
    let mut multi_stage = use_signal(|| 0u8);
    // 笔记锁定（feat_note_lock）：切后台重锁守望装一次；
    // 多选导出含锁定篇时先过验证门（门开合信号）。
    use_hook(note_lock::spawn_relock_watch);
    let mut multi_auth_open = use_signal(|| false);
    // 锁定/移除验证门（锁定批三）：Some((target, ids))
    // = 多选栏/左滑锁定动作待验证，一次验证覆盖
    // 全部 ids，成功同笔翻标记落盘。
    let mut lock_auth = use_signal(|| Option::<(bool, Vec<String>, bool)>::None);
    let mut multi_format = use_signal(|| "md".to_string());
    // 多选导出 toast（线 BP）：与编辑页同 Toast
    // 三态（进行中 spinner/完成勾选/失败走
    // failtoast），不再是无图标纯文案条。
    let multi_toast = crate::settings::Toast {
        msg: use_signal(String::new),
        seq: use_signal(|| 0u64),
        kind: use_signal(|| "info"),
        tag: "APP",
    };
    // 持久数据加载失败（P-U2）：memos_json 在库但解析失败
    // 时置真——列表改显加载失败空状态（重试 + 诊断引导），
    // 不再把种子样本冒充用户数据呈现。
    let mut load_failed = use_signal(|| false);
    // 存储被另一标签独占（SQLite 后端，SAHPool 单连接）：
    // persist 侧置位、经状态回调推送本信号，覆盖层出提示态。
    let mut storage_blocked = use_signal(|| false);
    // dual 硬失败降级只读（阶段三姿态）：persist 置位、
    // 回调推送，出常驻横幅；数据面为 IDB 镜像、写路径已
    // 在门面侧拒绝。
    let mut storage_readonly = use_signal(|| false);
    // 只读来源支别（B-5 续项）：Some("occupied") = 占用
    // 页只读打开进入（横幅走专属文案）、Some("fallback")
    // = 硬失败降级（横幅走既有兼容模式文案）；persist 回
    // 调与 storage_readonly 同拍推送。
    let mut storage_readonly_source = use_signal(|| Option::<String>::None);
    // 接管可用（只读打开会话）：持有标签释放后 persist
    // 看守置位、回调推送——只读横幅追加「以可写方式重
    // 新打开」钮（整页重载走正常可写加载路径）。
    let mut takeover_ready = use_signal(|| false);
    // sqlite 形态硬失败阻断：persist 置位、回调推送，出
    // 阻断提示（重试 = 整页重载）。
    let mut storage_unavailable = use_signal(|| false);
    // 会话 IDB 降级横幅（dual + SQLite 本上下文不可用）：
    // persist 回调推支别——Some("ephemeral") = 无痕/临时
    // 会话支（数据不保存）、Some("session") = 一般不可
    // 用支（已切备用存储）；与只读横幅同槽位同玻璃口径，
    // 姿态互斥不同时在场。
    let mut storage_session_banner = use_signal(|| Option::<String>::None);
    // 阻断页「立即重试」忙碌态（点击反馈）：点后置真、
    // 约 1.2s 自动回落（期间接管成功则整层已卸载）；忙
    // 碌期按钮变暗且不重复触发——点击从此有可见回应，
    // 不再是点了没反应。
    let mut retry_busy = use_signal(|| false);
    // 占用出口（B-5）：导出/只读打开钮占用即呈现——旧
    // 120s 长等待阈值使单标签假占用/持有者无应答时只
    // 剩重试钮（2026-12-11 fir 单标签实报），出口即时
    // 在场不改变等待/接管主链。
    // 快照导出反馈态：0 待导出 / 1 导出中 / 2 已导出 /
    // 3 失败 / 4 空库（文案随态切换，阻断页无 toast 槽
    // 位，就地呈现于按钮本身）。
    let mut snapshot_export_state = use_signal(|| 0u8);
    // 只读打开失败态：快照无应答时 persist 递增失败序
    // 号经监听推送，本信号据此复位忙碌并切换钮文案为
    // 失败重试（占用层不卸载、长等待出口保留）。
    let mut readonly_open_failed = use_signal(|| false);
    let mut readonly_open_fail_seen = use_signal(|| 0u32);
    // 只读打开忙碌态（B-5 续项）：点钮后置真至占用层卸
    // 载（进入只读呈现即整层消失），防重复点与无反馈。
    let mut readonly_open_busy = use_signal(|| false);
    use_effect(move || {
        if !*storage_blocked.read() {
            snapshot_export_state.set(0);
            readonly_open_busy.set(false);
            readonly_open_failed.set(false);
        }
    });
    // 编辑器首次手势提示（P-U1）：localStorage 一次性标记
    // moment_hint_editor_v1，点「知道了」落标记后永不再显。
    let mut gesture_hint_seen = use_signal(|| {
        web_sys::window()
            .and_then(|w| w.local_storage().ok().flatten())
            .and_then(|s| s.get_item("moment_hint_editor_v1").ok().flatten())
            .is_some()
    });
    let mut query = use_signal(String::new);
    let mut selected = use_signal(|| Option::<String>::None);
    // 本会话新建备忘登记（列表新建 / wiki 新建时登记创建
    // 指纹，退出编辑页结算后注销）：供「新建未编辑不保
    // 存」判据（指纹单源 new_note，漏斗门 persist）。
    // 创建只进内存延迟落盘——首笔指纹偏离才写库，刷新/
    // 关页时未编辑新建篇自然不存在（标记清理方案需第二
    // 存储真值 + 冷启清扫 + 多标签仲裁，延迟落盘无此账）。
    let mut new_ids =
        use_signal(std::collections::HashMap::<String, new_note::Fingerprint>::new);
    let mut gen = use_signal(|| 0u32);
    // 子页面："" 列表/编辑 | settings 设置 | backup 备份 |
    // recycle 回收页（设置页数据区进入，与 backup 同级）
    // | language 语言 | diag 诊断（扩展主页记录与诊断进入）
    // | image 图片页（编辑器内点图进入，与上列同级）
    // | diaglog 日志视窗页（Diag 页点归档胶囊/当天卡进入，
    // 与 image 同级、返回回 diag）
    let mut page = use_signal(|| "");
    // 子页样式 panels.css 已内嵌主 wasm 首帧在位，不再
    // 触发编辑器资产；资产仅编辑器开路由 open_memo 门控。
    // 页面交接状态（统一机制，见 Nav）：离页条目
    // （组件页/编辑器各一槽）+ 代际 + 编辑器离页翻转信号。
    let leaving_page = use_signal(|| Option::<LeavingPage>::None);
    let leaving_editor = use_signal(|| Option::<LeavingEditor>::None);
    let nav_gen = use_signal(|| 0u32);
    let editor_closing = use_signal(|| false);
    // 图片页请求（ImgPage context）：编辑器内图片点击
    // 写入、App 监听打开图片页（见下方进页 effect）；
    // img_restore 为进页前的编辑器窗口滚动位，返回时
    // 恢复（编辑器实例不卸载、状态保留，滚动属窗口须
    // 单独存还）。
    let mut img_req = use_signal(|| Option::<crate::blocks::ImgView>::None);
    use_context_provider(|| crate::blocks::ImgPage(img_req));
    // 编辑页输入态（编辑器维护）：无痕提示条输入态隐藏、
    // 预览态显示的判据单源。
    let editor_input = use_signal(|| false);
    use_context_provider(|| crate::blocks::EditorInput(editor_input));
    // 日志视窗页请求（Diag 页写入、App 切页渲染，返回
    // 提交点由 Nav 清除——与 img_req 同口径）。
    let mut diag_view = use_signal(|| Option::<diag::LogViewReq>::None);
    // 天气（W-3 补回）：初值取新鲜缓存（原版 useState 初值
    // 同口径）；列表可见时挂载后 1500ms 拉一次（原版
    // view=='list' 效应 + 计时器口径），fetch_weather 内
    // 先查缓存、并发去重，重复触发无额外请求。
    let mut weather = use_signal(|| weather::cached());
    // 天气插件配置保存后刷新首页卡（变更
    // 事件监听单点在 weather.rs，世代守卫）。
    use_hook(move || weather::spawn_config_listener(weather));
    use_effect(move || {
        let list_visible_now = page.read().is_empty() && selected.read().is_none();
        if list_visible_now {
            spawn(async move {
                // 冷启压 3s：天气拉取等开屏退场（原挂载后
                // 1500ms 恰落开屏退出/首渲染窗，与首帧抢
                // 主线程与网络）；缓存初值照常首帧呈现。
                warmup::wait_splash_gone().await;
                weather::sleep_ms(300).await;
                if let Some(w) = weather::fetch_weather().await {
                    weather.set(Some(w));
                }
            });
        }
    });
    let mut img_restore = use_signal(|| 0f64);
    // 列表滚动保存槽（原版 scrollRestoreRef，memo-list.js
    // :184）：打开备忘/前进离开列表前存当前 scrollY 并回
    // 顶，返回提交点双 rAF 恢复（S1）。Nav 持同一句柄
    // （组件页前进/返回共用此槽，与编辑器路同值同点）。
    let mut list_scroll_restore = use_signal(|| 0f64);
    let nav = Nav {
        page,
        selected,
        leaving_page,
        leaving_editor,
        gen: nav_gen,
        editor_closing,
        img_req,
        diag_view,
        list_restore: list_scroll_restore,
        img_restore,
    };
    // 扩展面板反向互链直达宿主页（面板 JS 派
    // moment-open-permissions / moment-open-diag
    // 事件）：应用权限与记录与诊断（DiagView，
    // 同 iOS 扩展主页 .diag）只在设置族页面响
    // 应，其余页面事件弃置记行不误跳；后台任
    // 务保留面板运行状态面不经此链。监听认同
    // 步事件闭包单点（同 onclick 写者面）：经
    // document::eval 异步任务写 page/请求信号
    // 触发同步重渲染 panic（wasm unreachable，
    // 点击弹回设置根页，2026-12-30 实测两路
    // 均复现），异步 eval 监听整替退役。
    use_hook(move || {
        let Some(w) = web_sys::window() else {
            return;
        };
        // 闭包回调不在 Dioxus 运行时内：捕获
        // runtime+App scope，回调 in_scope 进入
        // （同 onclick 写者上下文），否则信号写
        // 触发重渲染 panic。
        let runtime = dioxus::dioxus_core::Runtime::current();
        let scope = runtime.current_scope_id();
        for (event, target) in [
            ("moment-open-permissions", "permissions"),
            ("moment-open-diag", "diag"),
        ] {
            let runtime = runtime.clone();
            let cb = wasm_bindgen::closure::Closure::wrap(Box::new(
                move |_: web_sys::Event| {
                    // 先绑定释放 peek 借用再导航：
                    // match 直认 peek 时借用贯穿
                    // 分支，nav.go 写 page 必撞
                    // AlreadyBorrowed panic。
                    let cur = *page.peek();
                    runtime.in_scope(scope, || match cur {
                    "settings" => nav.go(target),
                    cur if cur == target => {}
                    other => diag::log(
                        "APP",
                        &format!(
                            "open-{target} ignored page={other} src=plugin-panel"
                        ),
                    ),
                    })
                },
            )
                as Box<dyn FnMut(web_sys::Event)>);
            let _ = w.add_event_listener_with_callback(
                event,
                cb.as_ref().unchecked_ref(),
            );
            cb.forget();
        }
    });
    // 折叠展开的子组集合（键 "{label}-img" / "{label}-txt"，原版口径）
    let mut expanded = use_signal(HashSet::<String>::new);
    // 网格形态（线 CW）：≥600/横屏矮窗为网格，折叠机制
    // 只在列表形态生效；初值 false，监听首帧回送校正。
    let mut grid_mode = use_signal(|| false);
    use_hook(move || spawn_grid_mode_listener(grid_mode));
    // 列表滚动位置（驱动标题收缩与紧凑胶囊，原版 TITLE_THRESHOLD=30）
    let mut scroll_y = use_signal(|| 0f64);
    // 个人头像（impl_home_avatar_20261204）：编辑代际
    // （写入/清除递增、头像面订阅重派生）+ 编辑态/选择
    // 面/按压计时代际/进入时刻（长按 480ms 进编辑态、
    // 收尾点击 300ms 吞噬，与原生 HomeAvatarButton
    // 同口径；派生单点在 list::home_avatar_source）。
    let mut profile_avatar_gen = use_signal(|| 0u32);
    let mut profile_edit = use_signal(|| false);
    let mut profile_menu = use_signal(|| false);
    let mut profile_press_gen = use_signal(|| 0u32);
    let mut profile_edit_at = use_signal(|| 0f64);
    let mut search_open = use_signal(|| false);
    // 非关键观察器延开屏退场后装（冷启压 3s）：SAFE 探针、
    // VARMUT 根色监视、横幅在场量测均非常驻首帧必需——
    // 横幅避让只影响编辑页尾距，开屏期无编辑面；三者
    // MutationObserver/eval 片段在挂载期与首渲染抢主线程。
    use_hook(|| {
        spawn(async move {
            warmup::wait_splash_gone().await;
            spawn_safe_probe();
            spawn_varmut_observer();
            spawn_banner_avoid_observer();
            diag::trace("PERF", "deferred observers installed after splash");
        });
    });
    // 列表滚动监听：App 生命周期内只注册一次、常驻（原版
    // memo-list.js:190-211 的监听随 MemoList 组件常驻——该组件
    // 渲染 Editor 时自身不卸载，监听跨编辑器往返存活；JS 侧
    // rAF 合并，每帧最多回送一次最新 scrollY）。
    // 曾按 S5 改为随列表页启停（use_effect 依 selected/page
    // 注销/重注册），实测根治前故障：编辑器往返后 effect 的
    // 重注册永不落地（window.__mnListScrollCleanup 恒为 null、
    // scroll_y 冻结在打开备忘时的值），搜索胶囊与标题永久卡在
    // 当时的紧凑态——滚动≥30 打开备忘再返回，胶囊在列表顶部
    // 仍隐藏且不随滚动恢复（偶发渲染异常的根因）；设置页往返
    // 则一切正常。改回常驻注册后，scroll_y 的消费仍只在列表
    // 渲染时读取（见下方 list_visible），编辑/设置/备份/诊断页
    // 滚动不订阅该信号、不触发 App 重渲染，S5 的消费收敛保留。
    use_hook(|| spawn_list_scroll_listener(scroll_y));
    // 深浅模式信号（App 常驻监听）：供根背景派生在系统深浅
    // 切换时重算（编辑器自定义色深色压暗口径）。
    let mut scheme_tick = use_signal(|| 0u32);
    use_hook(move || spawn_scheme_listener(scheme_tick));
    // 开屏页状态机（feat_web_splash_rust_page）：splash_phase
    // 0 = 开屏页在场（首页不挂载、根背景 = 渐变）、1 = 退出拍
    // （首页同拍挂载、派生翻根色、开屏层淡出中）、2 = 开屏
    // 已卸载（纯应用态）。boot_ready = 持久状态加载 effect
    // 收尾置位（成功/失败/无存量三结局同点），开屏退出门 =
    // 动效结束 ∧ boot_ready（见 splash.rs）。
    let mut boot_ready = use_signal(|| false);
    let mut splash_phase = use_signal(|| 0u8);
    // 开屏停滞门（正常模式卡开屏根治）：持久加载链任一
    // 段长挂（存储 Worker init 超时重探、句柄残留占用
    // 等）时 boot_ready 久不置位、开屏无界困住用户。
    // 看门狗有界：6s 未就绪即退开屏并出「存储启动较
    // 久」阻断面（明示等待中、可整页重试），加载真收尾
    // 后阻断面自撤、数据照常应用——不以种子冒充真值、
    // 不放行编辑。无痕走 IDB 即时分流不触发本门。
    let mut boot_stalled = use_signal(|| false);
    let mut boot_gate = use_signal(|| false);
    use_hook(move || {
        spawn(async move {
            sleep_ms(6_000).await;
            if !*boot_ready.peek() {
                boot_stalled.set(true);
                diag::log_warn(
                    "APP",
                    "boot stall gate: persisted load not ready in 6s, splash released to stall surface src=boot",
                );
            }
        });
    });
    use_effect(move || {
        let gate = *boot_ready.read() || *boot_stalled.read();
        if *boot_gate.peek() != gate {
            boot_gate.set(gate);
        }
        if *boot_ready.read() && *boot_stalled.peek() {
            boot_stalled.set(false);
            diag::log("APP", "boot stall recovered: persisted load ready src=boot");
        }
    });
    // 派生交接记账：根背景上一拍是否为开屏单色形态
    // （takeover 相位行只在开屏色 → 页面根色的真交接拍
    // 记一次）。
    let mut root_was_splash = use_signal(|| false);
    // 冷开预热（列表页空闲期以合成数据预跑编辑器纯渲染 /
    // wiki 提取纯函数路径，把首次执行成本前移到空闲期，
    // 见 warmup 模块）：App 挂载注册一次，离开列表即中止。
    use_hook(move || warmup::spawn_idle_warmup(page, selected));
    // 存储状态呈现回调（启动注册一次、常驻）：persist 四
    // 值（独占 / 只读降级 / 阻断 / 会话降级横幅支别）变
    // 化即推本组件信号，取代旧 500ms 轮询同步——接管完
    // 成到提示层消失不再有轮询滞后。回调只 set 信号、不
    // 回调用 persist 写路径。
    use_hook(move || {
        persist::set_state_listener(move |occ, ro, un, banner, ro_source, takeover, ro_fail_seq| {
            storage_blocked.set(occ);
            storage_readonly.set(ro);
            storage_unavailable.set(un);
            storage_session_banner.set(banner.map(str::to_string));
            storage_readonly_source.set(ro_source.map(str::to_string));
            takeover_ready.set(takeover);
            if ro_fail_seq > *readonly_open_fail_seen.peek() {
                // 只读打开快照无应答（序号增量判读，旧序
                // 号的后续 notify 不回置）：复位忙碌 + 失
                // 败文案，占用层与长等待出口保留可重试。
                readonly_open_fail_seen.set(ro_fail_seq);
                readonly_open_busy.set(false);
                readonly_open_failed.set(true);
            }
            if !occ {
                // 接管成功整层卸载：重试忙碌态同步复位，
                // 不留陈旧忙碌给下一次占用集。
                retry_busy.set(false);
            }
            if occ {
                // 占用即启动终局（B-5 线实证）：SAHPool 独占未
                // 得时 persist init 在锁等待里 pend，持久状态加
                // 载 effect 永不到达收尾，boot_ready 无人置位，
                // 开屏退出门（动效结束 ∧ boot_ready）永不开，
                // 占用页连同其上出口被开屏层永久覆盖。此处按
                // 「全结局同点置位」不变式补齐这一结局：占用
                // 呈现本身就是本页的就绪形态。接管成功后 occ
                // 回 false、加载 effect 正常收尾，不受影响。
                boot_ready.set(true);
            }
        });
    });
    // 根背景派生（页面色泄漏根治 + 同步根治）：全站根级颜色
    // 状态在此按当前页面状态响应式派生，经 apply_root_bg 双
    // 写落地（html/body 内联 backgroundColor 为画布/带区权威
    // 路径，:root 变量同值镜像）——编辑页打开（page 空且有选中备忘，与渲染
    // 分支同条件）时 = 该备忘的有效背景（editor::effective_bg，
    // 自定义色优先、深色压暗，与编辑器内口径同一实现）；其他
    // 一切页面 = 撤变量、回落 CSS --primary-bg（根页面色）。
    // 取代旧的编辑器「进入时写、退出时清」命令式配对：旧清理
    // 放在 use_drop 的 spawn+eval 里，卸载即被取消、从未执行，
    // 编辑色永久残留在根上，列表/设置/备份页顶底带全染编辑色
    // （探针实证）。派生式无清理可失效：页面状态一变，effect
    // 随 App 重渲染同步重派生（权威/兜底）。各转变的发起任务
    // （open_memo/on_close/set_bg/scheme 处理）另同步先行写入
    // 同一派生值——同值重申无副作用，只把生效时点提前到发起
    // 任务内，消除慢设备渲染分帧时带区闪旧色（见 apply_root_bg）。
    // 返回列表顶部白带（2026-11-23 用户真机报告）定案：与上
    // 述泄漏异源——设备 Diag 实读与 box 实测均证实返回序列终
    // 点为 (root default)、其后无晚到写者，本派生的静止态取
    // 值正确（分界证据见 TESTING.md 过渡行登记）。产生异色
    // 的状态在呈现侧：#14 栈式交接的离页窗口内，页面状态已
    // 切列表、根色已派生为列表色，但离页编辑器仍以
    // #editor-root 自有底色（effective_bg 内联）作全屏不透
    // 明底留在下层——页面底色出现根色之外的第二来源（违背
    // 背景层级模型：根页面是唯一背景色源、上层不自带底
    // 色），浏览器带区锁存该自有底色、交接后无重采。
    // 根治（同日终版，用户「彻底根治」指令）：不动本派生
    // （保持页面状态纯函数、输入不变、无离页特例），改
    // Nav 的提交语义——编辑器离页窗口内页面状态不提交，
    // selected 保留至卸载计时到时与实例卸载同一任务清除
    // （见 Nav::begin_editor_leaving/arm_unload），与原版
    // 串行语义同构（出场期间当前页即编辑器）。于是窗口内
    // 本派生继续给出编辑底，与 #editor-root 自有底同值
    // （同一备忘、同一 effective_bg）——不透明层不再是异
    // 色第二来源，编辑器以自身底色出场、衬底不透列表色；
    // 提交帧状态翻转、实例卸载与根色翻值同属一次渲染提
    // 交，带区只在此帧翻一次且与编辑器消失同帧。曾试两
    // 版均回退：①「撤色后移卸载点 + 派生对象改在屏编辑
    // 器」——状态已提交列表却让派生输出编辑色（派生对状
    // 态撒谎），用户裁定为补丁；②「closing 时 #editor-root
    // 改 transparent」——带区虽正，离页层衬底透出列表色
    // （#FAFAFA→#F2F2F7，8 色阶，280ms），属交换式残差，
    // 用户不接受。本版与 ① 的分界：改的是状态机提交点而
    // 非颜色管线，派生自始至终只读当前页面状态。
    // 续（2026-11-23 晚，构建 1af457fdd4 真机复测仍 FAIL
    // 后的逐项对比审计，audit_band_diff_45b5b46.md）：上
    // 述提交点语义保留，但呈现侧结构与基线 45b5b46 的唯
    // 一差异被定罪——重叠交接下列表在点击同帧即预挂载，
    // 其挂载发生的时刻根色仍为编辑值，列表挂载与根色翻
    // 转解耦。恢复集 (a) 已落：编辑→列表恢复基线同帧交
    // 换的层结构——窗口内列表不挂载、编辑器不进 fixed
    // 离页层而以当前页身份在流内出场，提交帧编辑器卸
    // 载、列表挂载、根色翻转同帧。本派生与提交点语义一
    // 字未动，变的只是层的结构与挂载时刻。
    // 续（2026-12-05，fix_web_bg_root_single）：过滚接缝
    // 终判推翻「#editor-root 自有底与根同值即无害」在过
    // 滚面的成立——元素层底边恰在文档底、过滚被拉入视
    // 口与画布填充成同值界面线（H-A2，真机 SCROLLTRACE
    // 实证）。#editor-root 自有底就此退役、本节点改透明
    // （见 editor.rs 根节点注），整屏背景收敛为本派生单
    // 源：窗口内页面状态未提交、本派生恒给编辑色，出场
    // 衬底即根色同值，白带定案的时序前提（提交点后移 +
    // 同帧交换）一字未动，撤的只是冗余的元素层本体。
    // 派生输入至此收口为页面状态本身（page/selected/
    // scheme）：旧压暗栈与浮层在场输入已随其功能退役整
    // 删（见 apply_root_bg 后根色模型注）。
    let mut root_bg_last = use_signal(|| Option::<String>::None);
    use_effect(move || {
        let _ = scheme_tick.read();
        // 开屏页在场（phase 0）：根单色形态（只认开屏
        // 相位、与页面状态无关）——开屏根页面色 = 单色
        // （splash.rs SPLASH_COLOR_*），只过
        // splash::apply_root_splash 一只手以 apply_root_bg
        // 同口径直写；进首页（phase ≥1）同拍落回下方单
        // 值色派生，交接拍记 takeover（开屏色 → 页面根
        // 色的唯一翻转点）。
        if *splash_phase.read() == 0 {
            splash::apply_root_splash();
            if !*root_was_splash.peek() {
                root_was_splash.set(true);
            }
            diag::log_probe("APP", "ROOTSET");
            return;
        }
        if *root_was_splash.peek() {
            root_was_splash.set(false);
            diag::trace(
                "SPLASH",
                &format!(
                    "phase takeover t={} claimed=1",
                    web_sys::window()
                        .and_then(|w| w.performance())
                        .map(|p| p.now() as i64)
                        .unwrap_or(0)
                ),
            );
        }
        let mut bgc_seen: Option<Option<String>> = None;
        let base: Option<String> = if page.read().is_empty() {
            selected.read().clone().map(|id| {
                // selected 查无此备忘只可能来自空备忘关闭即
                // 删的离页窗口（删除前提含无自定义背景，见
                // editor.rs go_back 的 empty 判定）：其有效
                // 背景恒为默认，回落 effective_bg(&None) 是
                // 事实值而非近似。
                let bgc = data
                    .read()
                    .memos
                    .iter()
                    .find(|m| m.id.to_string() == id)
                    .and_then(|m| m.bg_color.clone());
                bgc_seen = Some(bgc.clone());
                editor::effective_bg(&bgc)
            })
        } else {
            None
        };
        // 派生值即 base 本身（页面状态纯函数，见根色模
        // 型注）：编辑页 = 有效背景、其余页 = None 回落
        // 根页面色。各先行写入点（open_memo / set_bg /
        // scheme 分支）直写 effective_bg 同值，先行值与
        // 派生值同源、不会异口径竞速。
        let target = base.clone();
        // 派生输入摘要（Diag 回溯）：target 变化行同附
        // ——「为什么写这个值」可回溯、与量测时点的 DOM
        // 实值可对照。
        let page_desc = if !page.read().is_empty() {
            (*page.read()).to_string()
        } else if base.is_some() {
            "editor".to_string()
        } else {
            "list".to_string()
        };
        let bgc_disp = match &bgc_seen {
            Some(Some(c)) => c.clone(),
            Some(None) => "none".to_string(),
            None => "-".to_string(),
        };
        let summary = format!(
            "inputs page={page_desc} sel={} scheme={} bgc={bgc_disp} base={} target={}",
            selected.read().clone().unwrap_or_else(|| "none".to_string()),
            if scheme_is_dark() { "dark" } else { "light" },
            base.as_deref().unwrap_or("(root)"),
            target.as_deref().unwrap_or("(root)"),
        );
        if *root_bg_last.peek() != target {
            diag::log(
                "APP",
                &format!(
                    "root bg -> {} | {summary}",
                    target.as_deref().unwrap_or("(root default)")
                ),
            );
            root_bg_last.set(target.clone());
        }
        apply_root_bg(target.as_deref());
        // 写后回读（ROOTSET）：派生意图落 DOM 后的实值，与
        // 「root bg ->」意图行成对，脱节即在此显形。
        diag::log_probe("APP", "ROOTSET");
    });
    // 图片页进页（ImgPage context 监听）：编辑器内点图
    // 写入请求 → 存当前窗口滚动位（编辑器滚动）、回顶、
    // 切图片页。走 Nav 组件页同路但不入栈：编辑器不走
    // 栈式快照（见 Nav 注释），实例留在槽位内由 stage
    // 显示开关隐藏、状态与会话原样保留，返回时恢复滚
    // 动位。effect 只订阅 img_req 本身。
    use_effect(move || {
        if img_req.read().is_some() {
            img_restore.set(Nav::window_scroll());
            if let Some(w) = web_sys::window() {
                w.scroll_to_with_x_and_y(0.0, 0.0);
            }
            nav.go("image");
        }
    });
    let mut font_size = use_signal(|| {
        web_sys::window()
            .and_then(|w| w.local_storage().ok().flatten())
            .and_then(|s| s.get_item("sj_fontsize").ok().flatten())
            .unwrap_or_else(|| "medium".to_string())
    });
    // 文字大小 = 原版 applyFontSize：改根字号（rem 全局缩放）
    use_effect(move || {
        let px = settings::font_px(font_size.read().as_str());
        spawn(async move {
            let _ = document::eval(&format!(
                "document.documentElement.style.fontSize = '{px}';"
            ))
            .await;
        });
    });

    // 启动：恢复语言选择（缓存即时应用 + 后台刷新语言包）
    use_effect(move || {
        spawn(async move {
            i18n::init_lang().await;
        });
    });

    // 启动：IndexedDB 有持久数据则覆盖样本
    use_effect(move || {
        spawn(async move {
            match persist::load_state().await {
                Some((memos_json, manifest_raw)) => {
                    match serde_json::from_str::<serde_json::Value>(&memos_json) {
                        Ok(mut raw) => {
                            // 加载期归一（D3 通道）：存量旧形态
                            // 先在 Value 层归一（模型单形化后旧
                            // 形态在模型解析期即被拒，归一必须
                            // 先行），校验通过才换入；换入则与
                            // 尾巴恢复共用一次回写落盘。每次加载
                            // 都跑、不看完成标记（见函数注释的
                            // 2026-11-24 故障根治说明）。
                            let stock = run_stock_migration(&mut raw);
                            match serde_json::from_value::<BackupFile>(raw) {
                                Ok(mut parsed) => {
                            diag::log("APP", &format!("loaded persisted memos={}", parsed.memos.len()));
                            // 待发尾巴恢复（批 4 链尾产品红根
                            // 治）：整页卸载前桥存入 localStorage
                            // 保险丝的未落模型键入，逐篇按块 id
                            // 落回并回写落盘——赶在 data 应用与
                            // 深链打开之前，持久副本即刻含尾巴。
                            let mut recovered = 0usize;
                            for m in parsed.memos.iter_mut() {
                                recovered +=
                                    crate::editor::recover_pending_input(&mut m.doc, &m.updated_at.0.clone());
                            }
                            // 回收集再水化（两态模型）：盘上
                            // deletedAt 标记集即回收集本体——
                            // 加载零迁移、零到期判定（无自动
                            // 真删），全量保留进回收页；仅记
                            // 计数行供对账。旧窗模型时代落盘
                            // 的标记同口径承接（标记语义不
                            // 变、只是不再有到期真删）。
                            let held = recycle::recycle_count(&parsed.memos);
                            if held > 0 {
                                diag::trace(
                                    "APP",
                                    &format!("recycle bin holds {held} memos on load"),
                                );
                            }
                            let now_ms = js_sys::Date::now() as i64;
                            // 种子指南文案一次性刷新（guide-
                            // refresh）：删除模型改回收页后
                            // dg3 段文案换新——未被用户动过的
                            // 存量 guide 原地换新文（条件见
                            // seed_guide_refresh）。须在下方
                            // pin 互换之前：互换前提含 guide
                            // 与新种子原形逐值一致。
                            let guide_refreshed = seed_guide_refresh(&mut parsed);
                            if guide_refreshed {
                                diag::log(
                                    "APP",
                                    "seed guide text refreshed (recycle bin model)",
                                );
                            } else {
                                // 种子守卫跳过记行（feat_web_diag_decision_coverage）：
                                // 此前三守卫只有命中行，跳过原因读不出；
                                // 与命中行同位（调用点）记，原因按在册
                                // 状态分三类。
                                let guide_state = parsed
                                    .memos
                                    .iter()
                                    .find(|m| m.id.to_string() == "demo_guide");
                                let reason = match guide_state {
                                    None => "guide not in library",
                                    Some(m) if m.deleted_at.is_some() => {
                                        "guide in recycle bin"
                                    }
                                    Some(_) => "guide modified or already refreshed",
                                };
                                diag::log(
                                    "APP",
                                    &format!("seed guide refresh skipped: {reason} src=seed"),
                                );
                            }
                            // 种子置顶一次性调整（pin-guide）：
                            // 旧存量里种子置顶仍是 demo_home 时，
                            // 在两篇均为种子原形且用户未自行改
                            // 过置顶的前提下互换为 demo_guide
                            // （条件与不干预口径见 seed_pin_
                            // swap）；生效则并入下方写回收敛。
                            let demo_bold_refreshed =
                                seed_demo_bold_refresh(&mut parsed);
                            if demo_bold_refreshed > 0 {
                                diag::log(
                                    "APP",
                                    &format!(
                                        "seed demo bold refreshed n={demo_bold_refreshed}"
                                    ),
                                );
                            }
                            // dm3 QQ 死短链定向修复
                            // （fix_qq_card_url_extract）：
                            // 只认 dm3 恰旧死链一格，
                            // 状态自止幂等。
                            let dm3_qq_repaired =
                                seed_dm3_qq_repair(&mut parsed);
                            if dm3_qq_repaired {
                                diag::log(
                                    "APP",
                                    "seed dm3 qq repair state=repaired src=seed",
                                );
                            }
                            let seed_todo_md_refreshed =
                                seed_todo_md_refresh(&mut parsed);
                            if seed_todo_md_refreshed > 0 {
                                diag::log(
                                    "APP",
                                    &format!(
                                        "seed todo md refreshed n={seed_todo_md_refreshed}"
                                    ),
                                );
                            }
                            let pin_swapped = seed_pin_swap(&mut parsed);
                            if pin_swapped {
                                diag::log(
                                    "APP",
                                    "seed pin retargeted: demo_guide pinned, demo_home unpinned",
                                );
                            } else {
                                // 跳过记行（feat_web_diag_decision_coverage）。
                                diag::log(
                                    "APP",
                                    "seed pin swap skipped: preconditions unmet src=seed",
                                );
                            }
                            // 种子播种判定（2026-12-03
                            // 改判，plant_seed_if_empty）：
                            // 记录为零且收口标记缺失才播
                            // 种，非空绝不播种。判定输入
                            // 逐趟记行（SEED gate），播与
                            // 不播可审计。收口字段 = 本库
                            // 初始化标记（导入在 apply
                            // 处强制置真、SQLite 侧经 meta
                            // 桥接、IDB 侧经信封同行——
                            // [208] 居所机制不变），判定
                            // 读它；旧 localStorage 标记
                            // 与判定脱钩，在位即退役清理。
                            if legacy_seed_demo_backfill_marked() {
                                retire_legacy_seed_demo_backfill_mark();
                            }
                            diag::log(
                                "APP",
                                &format!(
                                    "seed gate memos={} settled={} src=seed",
                                    parsed.memos.len(),
                                    parsed.seed_demo_backfilled
                                ),
                            );
                            // 存量盖戳（2026-12-03 配套）：
                            // 非空而标记缺失（旧库存量信
                            // 封无戳的残面）→ 本趟盖戳并
                            // 入写回收敛：本库已有存量、
                            // 按定义不是真首启，盖后日后
                            // 删光也不重播。只置字段、不
                            // 动备忘。
                            let seed_stamp_stock = if !parsed.memos.is_empty()
                                && !parsed.seed_demo_backfilled
                            {
                                parsed.seed_demo_backfilled = true;
                                diag::log(
                                    "APP",
                                    "seed gate stamped stock library (marker migration) src=seed",
                                );
                                true
                            } else {
                                false
                            };
                            let seed_planted =
                                plant_seed_if_empty(&mut parsed, now_ms);
                            if seed_planted {
                                diag::log(
                                    "APP",
                                    "seed planted (empty library, 8 memos) src=boot",
                                );
                            }
                            // 块混搭种子篇存量一次性追加
                            // （feat_seed_mix_note）：判定
                            // 输入与结局逐趟记行，追加/
                            // 盖戳/跳过可审计。
                            let mix_present = parsed
                                .memos
                                .iter()
                                .any(|m| m.id.to_string() == "demo_mix");
                            let seed_mix_changed =
                                seed_mix_append(&mut parsed, now_ms);
                            diag::log(
                                "APP",
                                &format!(
                                    "seed mix append changed={} present={} settled={} src=boot",
                                    seed_mix_changed,
                                    mix_present,
                                    parsed.seed_mix_appended
                                ),
                            );
                            let studio_present = parsed
                                .memos
                                .iter()
                                .any(|m| m.id.to_string() == "demo_studio");
                            let seed_studio_changed =
                                seed_studio_append(&mut parsed, now_ms);
                            diag::log(
                                "APP",
                                &format!(
                                    "seed studio append changed={} present={} settled={} src=boot",
                                    seed_studio_changed,
                                    studio_present,
                                    parsed.seed_studio_appended
                                ),
                            );
                            data.set(parsed.clone());
                            if recovered > 0 {
                                diag::log(
                                    "APP",
                                    &format!("pending input recovered ({recovered} blocks)"),
                                );
                            }
                            // 隔离区落盘（顺序红线）：本次有隔
                            // 离篇时，先把原文合并落隔离区，
                            // 成功才允许下方写回收敛主库——隔
                            // 离未落盘前写回会把坏篇原文从盘上
                            // 抹掉。落盘失败则本轮不写回（盘
                            // 上存量原样，下轮加载重试），好
                            // 篇本轮照常可用。
                            let mut quarantine_blocked = false;
                            // 隔离区读按需（fix_web_boot_perf）：
                            // 本次无隔离篇时读它只为可见性计数
                            // 行，不挡开屏门——延后异步记行；
                            // 有隔离篇时顺序红线不变、同步先
                            // 落盘才允许写回。
                            let existing_quarantine = if stock.quarantined.is_empty() {
                                spawn(async move {
                                    if let Some(raw_q) = idb::load_quarantine().await {
                                        let holds = serde_json::from_str::<serde_json::Value>(&raw_q)
                                            .ok()
                                            .and_then(|v| v.as_array().map(|a| a.len()))
                                            .unwrap_or(0);
                                        if holds > 0 {
                                            diag::log(
                                                "APP",
                                                &format!(
                                                    "QUARANTINE holds {holds} entries key={} src=quarantine",
                                                    idb::QUARANTINE_KEY
                                                ),
                                            );
                                        }
                                    }
                                });
                                None
                            } else {
                                idb::load_quarantine().await
                            };
                            if !stock.quarantined.is_empty() {
                                let (doc, total) = moment_core::migrate::merge_quarantine(
                                    existing_quarantine.as_deref(),
                                    &stock.quarantined,
                                );
                                match idb::save_quarantine(&doc).await {
                                    Ok(()) => diag::log(
                                        "APP",
                                        &format!(
                                            "QUARANTINE stored total={total} key={}",
                                            idb::QUARANTINE_KEY
                                        ),
                                    ),
                                    Err(_) => {
                                        quarantine_blocked = true;
                                        diag::log(
                                            "APP",
                                            "QUARANTINE store failed; stock write-back skipped src=quarantine",
                                        );
                                    }
                                }
                            }
                            if !quarantine_blocked
                                && (stock.changed
                                    || recovered > 0
                                    || guide_refreshed
                                    || dm3_qq_repaired
                                    || demo_bold_refreshed > 0
                                    || seed_todo_md_refreshed > 0
                                    || pin_swapped
                                    || seed_stamp_stock
                                    || seed_planted
                                    || seed_mix_changed
                                    || seed_studio_changed)
                            {
                                let _saved = persist::save_backup_full(
                                    &parsed)
                                    .await;
                                // 播种与数据同载荷落盘（种
                                // 子集就在 parsed 内）；写回
                                // 失败则盘上仍是空库、下轮
                                // 加载重播（整集构造、天然
                                // 幂等）。
                            }
                            if !manifest_raw.is_empty() {
                                manifest.set(manifest_raw);
                            }
                            diag::log("APP", "persisted state applied");
                            // 冷启对账（纯 SQLite 默认下只对附
                            // 件集；dual 显式形态才全对账）：
                            // 列表数据已应用、首绘在即，异步
                            // 对账不阻塞呈现；门面内按形态/
                            // 会话标记决定是否真跑。对账回收
                            // 孤儿附件摘除的清单条目同步回呈
                            // 现信号（防旧信号导出声明缺失附
                            // 件 / 整表回写复活已摘条目；只摘
                            // 指定 id，并发插入的新登记保留）。
                            spawn(async move {
                                let pruned =
                                    persist::reconcile_if_needed().await;
                                if !pruned.is_empty() {
                                    let raw = manifest.read().clone();
                                    if let Some(next) =
                                        recycle::prune_manifest(&raw, &pruned)
                                    {
                                        let mut manifest = manifest;
                                        manifest.set(next);
                                    }
                                }
                            });
                        }
                                Err(e) => {
                                    diag::log("APP", &format!("persisted memos_json parse err: {e}"));
                                    load_failed.set(true);
                                }
                            }
                        }
                        Err(e) => {
                            diag::log("APP", &format!("persisted memos_json parse err: {e}"));
                            load_failed.set(true);
                        }
                    }
                }
                None => {
                    diag::log("APP", "no persisted state, seed sample");
                    // 种子样本整集落盘（fir 正常模式只显
                    // 2 篇定因）：旧形态样本只在内存呈现、
                    // 永不落盘，首笔单篇 delta（新建/编辑/
                    // 置顶/删除任一）即在空库上造出只含被
                    // 触篇的部分库，冷启后未触种子全消失、
                    // 只剩被触篇与追加篇。样本即本库初始
                    // 真值，呈现同趟全量落盘收口；写门拒
                    // 绝（只读/不可用）时记行不冒充已落。
                    let seed = data.read().clone();
                    match persist::save_backup_full(&seed).await {
                        Ok(()) => diag::log(
                            "APP",
                            &format!("seed sample persisted memos={}", seed.memos.len()),
                        ),
                        Err(e) => diag::log_warn(
                            "APP",
                            &format!("seed sample persist failed: {e:?} src=seed"),
                        ),
                    }
                }
            }
            // [218] 回收自动清理：持久态已应用后检查
            // （计划/执行/记行收敛在 recycle 单点，
            // 与原生启动挂点同位）。冷启压 3s：延开屏
            // 退场后异步跑，不占 boot_ready 前的主线程；
            // 定删裁定值键控，延后不改变计划语义。
            spawn(async move {
                warmup::wait_splash_gone().await;
                recycle::autopurge_at_launch(data, manifest, undo_toast);
            });
            // ?open= 深链（原版 tryOpenNote）：id 精确或标题
            // 包含匹配，第一篇命中即打开
            if let Some(open) = web_sys::window()
                .and_then(|w| w.location().search().ok())
                .and_then(|q| {
                    q.trim_start_matches('?')
                        .split('&')
                        .find_map(|kv| kv.strip_prefix("open="))
                        .map(|v| {
                            js_sys::decode_uri_component(v)
                                .map(|j| j.as_string().unwrap_or_default())
                                .unwrap_or_default()
                        })
                })
                .filter(|v| !v.is_empty())
            {
                let hit = data
                    .read()
                    .memos
                    .iter()
                    .find(|m| {
                        !list::is_pending_deleted(m)
                            && (m.id.to_string() == open
                                || m.title.as_deref().unwrap_or("").contains(&open))
                    })
                    .map(|m| m.id.to_string());
                if hit.is_none() {
                    // 深链未命中记行（feat_web_diag_decision_coverage）：
                    // 此前静默（含命中篇在回收集被排除的情形）。
                    diag::log(
                        "APP",
                        &format!("deep link open={open} -> miss (not found or recycled) src=boot"),
                    );
                }
                if let Some(id) = hit {
                    diag::log("APP", &format!("deep link open={open} -> {id} src=boot"));
                    // 与 open_memo 同口径（S1）：存当前滚动位置
                    //（启动时为 0）并回顶，再打开
                    let y = web_sys::window()
                        .and_then(|w| w.scroll_y().ok())
                        .unwrap_or(0.0);
                    list_scroll_restore.set(y);
                    if let Some(w) = web_sys::window() {
                        w.scroll_to_with_x_and_y(0.0, 0.0);
                    }
                    selected.set(Some(id));
                }
            }
            // 开屏就绪门（feat_web_splash_rust_page）：持久
            // 状态加载的全结局（命中/无存量/解析失败）在本
            // effect 收尾同点置位——开屏退出 = 动效结束 ∧
            // 本标记，数据未到不开屏不退、失败结局照常进
            // 应用（失败空状态在列表呈现）。
            boot_ready.set(true);
        });
    });

    // 总数排除待删项（两态模型）：回收集内的备忘对列表
    // 与空态判定都不存在。
    let all_count = data
        .read()
        .memos
        .iter()
        .filter(|m| !list::is_pending_deleted(m))
        .count();
    // 分组结果 memo 化（Lane T 实测根治）：排序+搜索过滤+分组
    // 只依赖 data 与 query 两个信号，收进 use_memo 后滚动
    // （scroll_y）、标题收缩等无关信号变化不再触发全量重算——
    // 旧实现挂在 App 函数体里，每次渲染（含每个滚动帧）都重跑
    // 一遍 300 篇的克隆/排序/分组。PERF 日志保留：每次真重算
    // 记一行耗时，供后续真机回溯。
    let groups_memo = use_memo(move || {
        // 加载失败时列表整体让位给失败空状态（P-U2）。
        if *load_failed.read() {
            return Vec::new();
        }
        let t0 = js_sys::Date::now();
        let backup = data.read();
        let q = query.read().trim().to_string();
        let filtered: Vec<&Memo> = sorted_refs(&backup)
            .into_iter()
            .filter(|m| !list::is_pending_deleted(m))
            .filter(|m| list::matches_search(m, &q))
            .collect();
        let groups = list::build_groups(&filtered, &manifest.read());
        diag::trace(
            "PERF",
            &format!(
                "list groups recompute memos={} in {:.1}ms",
                backup.memos.len(),
                js_sys::Date::now() - t0
            ),
        );
        groups
    });
    let groups = groups_memo.read();
    // 首页笔记卡样式容器类（根渲染单点派生
    // 一次、逐卡零解析守帧线；账变重派生
    // 认 note_card_layout 缓存键）。
    let note_card_cls =
        crate::note_card_layout::classes_from_storage();
    // 空状态呈现打点（P-U2）：种类变化时记一行（去重信号
    // 防无关重渲染重复记；与三态呈现条件同口径）。
    let mut last_empty_kind = use_signal(|| "");
    use_effect(move || {
        let kind = if *load_failed.read() {
            "load-error"
        } else if data
            .read()
            .memos
            .iter()
            .filter(|m| !list::is_pending_deleted(m))
            .count()
            == 0
            && query.read().trim().is_empty()
        {
            "empty-library"
        } else if !query.read().trim().is_empty() && groups_memo.read().is_empty() {
            "search-none"
        } else {
            ""
        };
        if kind != *last_empty_kind.read() {
            last_empty_kind.set(kind);
            if !kind.is_empty() {
                diag::trace("APP", &format!("empty state shown: {kind}"));
            }
        }
    });
    let sel_id = selected.read().clone();

    // 编辑器槽位：当前编辑（selected）优先——离页窗口内
    // selected 保留至提交帧（见 Nav 提交语义），槽位全程
    // 由 selected 持有；无当前编辑而有离页条目时才由离页
    // 条目兜底持有——同一位置、同一键，实例不卸载（见
    // LeavingEditor）。new_note_fp 只供 go_back 的新建丢弃判定，
    // 离页渲染不读。列表渲染与列表可见性一律以槽位是否
    // 在场为准（editor_slot.is_none()）：窗口内槽位在场
    // 即不挂列表——新建未编辑丢弃后 data 已无此备忘，
    // 以 data 查有无（旧 sel_memo 口径）判会误挂列表，
    // 串行时序下列表只能在提交帧随槽位释放同帧出现。
    let leaving_ed = leaving_editor.read().clone();
    let editor_slot: Option<String> = sel_id.clone().or_else(|| {
        if *editor_closing.read() {
            leaving_ed.as_ref().map(|le| le.id.clone())
        } else {
            None
        }
    });
    // 离页态 = 槽位正由离页条目所指实例占用且 closing 在场
    // （提交点后移后窗口内 selected 未清，不能再以
    // sel_id.is_none() 判离页）。
    let editor_is_leaving = match (&editor_slot, &leaving_ed) {
        (Some(slot), Some(le)) => *editor_closing.read() && *slot == le.id,
        _ => false,
    };
    // 编辑器槽位类名（单串计算，见槽位 div 注）：leaving
    // 标离页态；stage-hidden 在图片页在场时隐藏槽位。
    let stage_class = match (editor_is_leaving, *page.read() == "image") {
        (true, true) => "editor-stage leaving stage-hidden",
        (true, false) => "editor-stage leaving",
        (false, true) => "editor-stage stage-hidden",
        (false, false) => "editor-stage",
    };
    // 离页编辑器无冻结包裹：串行形态下它在流内以当前页
    // 身份出场，文档滚动即其自身滚动、无层可冻结（旧重
    // 叠形态的 fixed 离页层靠内层 translateY(-scroll) 冻
    // 结滚动姿态，已随恢复集 (a) 退役）。
    // 组件页出场态：离页条目所指的当前页本体以 closing
    // 渲染（在流内播 slideOut，页面状态提交前不变——与
    // 编辑器离页同语义，见 Nav::go_back）。旧快照重挂渲
    // 染与 fixed 离页层已随栈式交接整套退役（2026-11-24
    // 收敛）。
    let closing_name = leaving_page.read().as_ref().map(|l| l.name);

    // 方案代际（深色切换玻璃根治）：渲染体不再消费 scheme_tick
    // ——四个独立玻璃胶囊（紧凑标题胶囊、标题头像、搜索触发、
    // 搜索面板）各自是边界组件（CompactTitle/KeyedAvatar/
    // SearchCapsule），由其自身订阅代际并重挂载。App 根片段曾
    // 直接挂代际键，翻转时整棵列表子树被连带重挂载、左滑开启
    // 态被重置，故收敛到组件边界；根背景派生仍由上方 effect
    // 消费 scheme_tick，不受影响。

    // scroll_y 只在列表页可见时读取：其他页面滚动不订阅该信号，
    // 不触发 App 重渲染（S5 消费收敛）。可见 = 无组件页在
    // 场且编辑器槽位空（串行时序下离页窗口内列表尚未挂
    // 载，不属可见，编辑器滚动不驱动列表标题进度）。
    let list_visible = editor_slot.is_none() && page.read().is_empty();
    // 多选实存勾选数（impl_list_multiselect）：计数
    // 与动作目标集恒以本派生为准（已删/已恢复篇自
    // 动不在内），不读 multi_sel 原始集。
    let multi_live_count = {
        let sel_now = multi_sel.read().clone();
        data.read()
            .memos
            .iter()
            .filter(|m| sel_now.contains(&m.id.to_string()) && m.deleted_at.is_none())
            .count()
    };
    // 多选锁定计划派生（锁定批三，与 iOS 同口
    // 径）：全锁定→移除全部；否则锁定未锁定篇。
    let multi_lock_plan: (bool, Vec<String>) = {
        let sel_now = multi_sel.read().clone();
        let live: Vec<(String, bool)> = data
            .read()
            .memos
            .iter()
            .filter(|m| sel_now.contains(&m.id.to_string()) && m.deleted_at.is_none())
            .map(|m| (m.id.to_string(), m.is_locked()))
            .collect();
        if !live.is_empty() && live.iter().all(|(_, l)| *l) {
            (false, live.into_iter().map(|(id, _)| id).collect())
        } else {
            (
                true,
                live.into_iter()
                    .filter(|(_, l)| !*l)
                    .map(|(id, _)| id)
                    .collect(),
            )
        }
    };
    // 单文件 MD 体积引导（线 AO）：多选面板打开
    // 时经 core 估算单源判定（选中篇合计），MD
    // 行明细文案据此引导资产包；判定记 Diag。
    let mut multi_md_recommend = use_signal(|| false);
    {
        let data_sig = data;
        let sel_sig = multi_sel;
        use_effect(move || {
            if *multi_stage.read() == 1 {
                let sel_now = sel_sig.read().clone();
                let docs: Vec<Vec<moment_core::Node>> = data_sig
                    .read()
                    .memos
                    .iter()
                    .filter(|m| {
                        sel_now.contains(&m.id.to_string())
                            && m.deleted_at.is_none()
                    })
                    .map(|m| m.doc.clone())
                    .collect();
                spawn(async move {
                    let (bytes, recommend) =
                        crate::editor::export::md_single_file_recommend_docs(
                            &docs,
                        )
                        .await;
                    crate::diag::log(
                        "APP",
                        &format!(
                            "export md estimate bytes={bytes} recommend={} src=home-multi",
                            if recommend { "bundle" } else { "single" }
                        ),
                    );
                    multi_md_recommend.set(recommend);
                });
            }
        });
    }
    let multi_md_detail_text = i18n::t("export.md_detail");
    // 多选导出子面板（线 AS）：MD/HTML 进选项
    // 段（形态/压缩/格式），选项与编辑面板同
    // 源持久化；超阈值形态默认资产包。
    let mut multi_img_opts = use_signal(|| {
        crate::editor::export::load_export_image_options()
    });
    let mut multi_md_form_bundle = use_signal(|| false);
    let mut multi_md_form_user = use_signal(|| false);
    let mut set_multi_img_opts =
        move |opts: moment_core::ExportImageOptions| {
            crate::editor::export::store_export_image_options(opts);
            multi_img_opts.set(opts);
        };
    // 空状态呈现判定（P-U2）：本帧快照，rsx 与打点口径一致。
    let load_failed_now = *load_failed.read();
    let query_now = query.read().trim().to_string();
    let progress = if list_visible {
        (*scroll_y.read() / 30.0).clamp(0.0, 1.0)
    } else {
        0.0
    };
    let is_compact = progress >= 1.0;
    let title_scale = 1.0 - progress * 0.45;
    let title_ty = progress * -4.0;
    let title_op = 1.0 - progress * 0.3;
    let vis_h = if is_compact { "hidden" } else { "visible" };
    let op_title = if is_compact { 0.0 } else { title_op };

    // 单篇变更落盘（单篇差量）：只带变更篇本体 + 信封
    // 现值，整库不进保存链；篇序由存储层增量维护（新
    // 篇追加尾部，与下方 memos.push 语义一致）。
    let persist = move |memo: Memo, envelope: persist::Envelope| {
        spawn(async move {
            let delta = persist::MemoDelta {
                upsert: Some(memo),
                delete: None,
                avatars_changed: false,
                envelope,
            };
            let _ = persist::save_memo_delta(&delta).await;
        });
    };

    // 撤销删除（toast 按钮）：走回收页恢复同核心
    // （recycle::restore_pending_deletion）——摘标记落
    // 盘 + 收起 toast，与回收页恢复、（原生）桥恢复同
    // 一条路径，不另起第二实现。读值先落 owned 再调
    // 恢复：if let scrutinee 的读借临时存活至整个
    // if 体，恢复内 set 同信号必撞借 panic（probe_
    // delete_undo ② 实证，栈 = App handler → restore
    // → Signal::set unwrap_failed）；基线撤销同走
    // let 落值口径。
    let undo_delete = move |_| {
        // 批量软删（多选删除）时撤销组非空：整组逐
        // 篇恢复（逆提交序，与原生 restoreUndoToast-
        // Group 同口径）；单篇路径逐字不变。
        let group = undo_group.read().clone();
        if group.len() > 1 {
            let mut restored = 0usize;
            for id in group.iter().rev() {
                if recycle::restore_pending_deletion(data, undo_toast, id) {
                    restored += 1;
                }
            }
            undo_group.set(Vec::new());
            diag::log("APP", &format!("multi undo restore n={restored}/{}", group.len()));
            return;
        }
        let target = undo_toast.read().clone();
        if let Some((id, _)) = target {
            recycle::restore_pending_deletion(data, undo_toast, &id);
        }
    };

    // 多选删除（操作栏）：目标集取实存勾选派生（库
    // 序）→ 退出多选（栏先退场）→ soft_delete_memos
    // 逐篇走标记单点 + 一次撤销 toast（整组可撤销）。
    let multi_delete_click = move |_| {
        let ids: Vec<String> = {
            let sel_now = multi_sel.read().clone();
            data.read()
                .memos
                .iter()
                .filter(|m| sel_now.contains(&m.id.to_string()) && m.deleted_at.is_none())
                .map(|m| m.id.to_string())
                .collect()
        };
        if ids.is_empty() {
            return;
        }
        list::multi_exit(multi_active, multi_sel, multi_stage);
        recycle::soft_delete_memos(data, undo_toast, undo_group, ids);
    };

    // 打开备忘的统一入口（原版 openEditor，memo-list.js:240-246）：
    // 先存当前滚动位置并回顶，再切换编辑器（S1）。新建备忘
    //（handleNew :275 先存 scrollRestoreRef）与 Wiki 跳转命中
    //（openWikiTarget 走 openEditor）在原版同样先存滚动位置，
    // 故全部入口收敛到这里。
    let open_memo_now = move |mid: String| {
        // 栈式交接：若有编辑器正在离页（如关闭后快速重开），
        // 先清离页条目并复位 closing——同 id 时槽位实例续用、
        // 异 id 时换键重挂（见 Nav::clear_editor_leaving）。
        nav.clear_editor_leaving();
        let y = web_sys::window()
            .and_then(|w| w.scroll_y().ok())
            .unwrap_or(0.0);
        let mut restore = list_scroll_restore;
        restore.set(y);
        if let Some(w) = web_sys::window() {
            w.scroll_to_with_x_and_y(0.0, 0.0);
        }
        diag::log("APP", &format!("open memo {mid} (list scroll {y:.0} saved)"));
        // 根背景在发起任务内同步先行写入（背景同步根治）：等
        // 渲染/effect 派生在慢设备上分帧时，顶底带会先闪根色；
        // 这里与 App 派生同口径先写同值，effect 随后重申无变化。
        let bgc = data
            .read()
            .memos
            .iter()
            .find(|m| m.id.to_string() == mid)
            .map(|m| m.bg_color.clone());
        if let Some(bgc) = bgc {
            // 先行值即该篇有效背景，与 App 派生同值（派
            // 生已是页面状态纯函数，见根色模型注）。
            let t = editor::effective_bg(&bgc);
            apply_root_bg(Some(&t));
        }
        let mut sel = selected;
        sel.set(Some(mid));
    };
    // 编辑器资产门控（B 件分片）：资产同代在位同步直开
    // （稳态行为逐字不变）；未注入先有界 fetch 注入、
    // 成功才开，失败已 toast 且不开无桥编辑器。滚动保
    // 存与根色先行都在 open_memo_now 内、等待后执行，
    // 等待期列表形态与滚动原样。
    let open_memo = move |mid: String| {
        if editor_asset::is_loaded() {
            open_memo_now(mid);
        } else {
            spawn(async move {
                if editor_asset::ensure_loaded("open-editor").await {
                    open_memo_now(mid);
                }
            });
        }
    };

    // 新建备忘并打开（NewCard 与空库空状态按钮共用同一路，
    // 原为 NewCard on_new 内联体，P-U2 抽出；须在 open_memo
    // 之后定义以捕获之）。
    let mut create_memo = move || {
        let now = js_sys::Date::now() as i64;
        // 首段必须带 id（与 editor::gen_id 同配方）：无 id 时
        // 桥消息的 bid 为空、find_loc 永不命中，拆合/撤销
        // 焦点恢复在新备忘首段上整体失效。
        let first_bid = format!("b{:x}", (js_sys::Math::random() * 1e12) as u64);
        let memo = Memo {
            id: moment_core::model::Id(now.to_string()),
            title: None,
            pinned: None,
            created_at: moment_core::model::Timestamp::from_millis(now)
                .expect("Date::now millis in range"),
            updated_at: moment_core::model::Timestamp::from_millis(now)
                .expect("Date::now millis in range"),
            doc: vec![moment_core::Node {
                text: None,
                node_type: Some("paragraph".to_string()),
                id: Some(first_bid),
                children: Some(vec![moment_core::Node {
                    text: Some(String::new()),
                    node_type: None,
                    id: None,
                    children: None,
                    ..Default::default()
                }]),
                ..Default::default()
            }],
            ..Default::default()
        };
        // 新建延迟落盘（用户 2026-12-15）：只进内存 + 登记
        // 创建指纹，不写库；首笔编辑偏离指纹时经 persist
        // 漏斗门首落盘，未编辑退出/刷新即无此条。
        let initial = new_note::Fingerprint::of_memo(&memo, None);
        data.write().memos.push(memo);
        new_ids.write().insert(now.to_string(), initial.clone());
        persist::register_new_note_gate(&now.to_string(), initial);
        diag::log(
            "APP",
            &format!("new memo id={now} deferred persist (discard if unedited) src=new-note"),
        );
        open_memo(now.to_string());
    };

    // 桌面快捷键（批 12 P-U6）。冲突表（先行核定，无冲突
    // 才落）：
    //   - 编辑器键位（桥内选区键/斜杠面板导航/标题 Esc/菜
    //     单 Esc）全在编辑器内闭环 → 编辑器在场时本层整体
    //     不介入（on_list 判定含 selected 为空）；
    //   - 列表行 Enter/Space 打开（MemoRow/NewCard 既有
    //     onkeydown）与 j/k 只移焦点不触发，不冲突；
    //   - 搜索输入内 Esc 收起（SearchCapsule 既有）由 JS
    //     守卫排除（输入聚焦 = typing，根本不发本层）；
    //   - 修饰键组合（桥内撤销等为 Ctrl/Cmd 系）由 JS 守
    //     卫排除（带 meta/ctrl/alt 一律不发）。
    // 键位：/ 聚焦搜索、n 新建、j/k 行焦点移行、Esc 关搜
    // 索（列表页）/子页返回。JS 侧守卫 = 输入框/可编辑区
    // 聚焦或带修饰键时不触发；命中键 Rust 侧再按页面判定。
    use_effect(move || {
        spawn(async move {
            let mut eval = document::eval(
                r#"if (!window.__mnShortcuts) {
                    window.__mnShortcuts = true;
                    document.addEventListener('keydown', (e) => {
                        const t = e.target;
                        if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)) return;
                        if (e.metaKey || e.ctrlKey || e.altKey) return;
                        const k = e.key;
                        if (k === '/' || k === 'n' || k === 'j' || k === 'k' || k === 'Escape') {
                            e.preventDefault();
                            dioxus.send(k);
                        }
                    });
                }"#,
            );
            while let Ok(key) = eval.recv::<String>().await {
                let on_list = page.read().is_empty() && selected.read().is_none();
                match key.as_str() {
                    "/" if on_list => {
                        search_open.set(true);
                        diag::trace("APP", "shortcut / -> focus search");
                    }
                    "n" if on_list => {
                        diag::log("APP", "shortcut n -> new memo");
                        create_memo();
                    }
                    "j" | "k" if on_list => {
                        let dir: i32 = if key == "j" { 1 } else { -1 };
                        let _ = document::eval(&format!(
                            r#"(() => {{
                                const rows = [...document.querySelectorAll('.container .list-item[tabindex="0"], .container .img-card[tabindex="0"]')];
                                if (!rows.length) return;
                                const i = rows.indexOf(document.activeElement);
                                const n = i < 0 ? ({dir} > 0 ? 0 : rows.length - 1) : Math.min(rows.length - 1, Math.max(0, i + {dir}));
                                rows[n].focus();
                                rows[n].scrollIntoView({{ block: 'nearest' }});
                            }})()"#
                        ));
                        diag::trace("APP", &format!("shortcut {key} -> row focus"));
                    }
                    "Escape" => {
                        if on_list && *search_open.read() {
                            search_open.set(false);
                            diag::log("APP", "shortcut esc -> close search");
                        } else if !page.read().is_empty() {
                            let cur = page.read().clone();
                            diag::log("APP", "shortcut esc -> back");
                            nav.go_back(if cur == "diaglog" {
                                "diag"
                            } else if cur == "diag" {
                                // 扩展融合：诊断入口在扩
                                // 展主页记录与诊断，返回设置。
                                "settings"
                            } else if cur == "settings" || cur == "image" {
                                ""
                            } else {
                                "settings"
                            });
                        }
                    }
                    _ => {}
                }
            }
        });
    });

    rsx! {
        document::Style { {CSS} }
        // 编辑器资产 CSS 占位（B 件分片）：资产注入时填
        // editor CSS，级联序在内嵌样式之后。
        style { id: "mn-editor-css" }
        // 开屏页（首页前的正式状态，feat_web_splash_rust_
        // page）：首页同拍挂载于其下（与外壳时代结构同——
        // 应用在覆盖层下完成首帧与数据加载），开屏层只持
        // 内容（脸/动效）、背景归根机制；退出拍派生翻根色
        // + 本层淡出，卸载后本节点消失（phase 2）。
        if *splash_phase.read() < 2 {
            splash::SplashPage {
                ready: boot_gate,
                on_exit_start: move |_| splash_phase.set(1),
                on_done: move |_| splash_phase.set(2),
            }
        }
        // 开屏期（phase 0）整页不绘（feat_web_splash_
        // rust_page 结构对账）：开屏结构定案为「根持背
        // 景、内容层透明、首页挂载于开屏之下完成首帧与
        // 加载」——页面层若照常绘制，首页容器的根色铺
        // 底会整幅盖住开屏根色（S1/S10b 像素实证），容器
        // 内的列表卡/玻璃件也会透过透明开屏脸显形
        // （S11 网格实证），与开屏的独立场景形态（原
        // 生/外壳时代脸不透明、首页不可见）不符。抑制
        // 落在本层（页面总容器、无自有动画、布局保留、
        // 量测不受 opacity 影响）：组 opacity 子代不可
        // 覆盖（visibility 会被标题 h1 的内联折叠值穿
        // 透、page-enter 本层的 slideIn 动画播放期又会
        // 覆盖其内联 opacity——两路均已实证漏窗，故抑
        // 制只落此单点）；退出拍（phase 1、与 claim 同
        // 拍）恢复、与开屏淡出成交叉淡入。
        div { class: "page-current", style: if *splash_phase.read() == 0 { "opacity:0;pointer-events:none;" } else { "opacity:1;pointer-events:auto;" },
            // 存储独占提示（阶段二多标签口径）：覆盖层复用
            // 三态空状态呈现，第一标签关闭后由 persist 的
            // 等待循环自动接管、本层随标记清除而消失；「立
            // 即重试」只催促重试，不触碰数据库。
            if *boot_stalled.read() && !*boot_ready.read() {
                div {
                    class: "storage-blocked",
                    list::EmptyState {
                        icon: "clock".to_string(),
                        title: i18n::t("storage.boot_stall_title"),
                        sub: i18n::t("storage.boot_stall_sub"),
                        action_label: i18n::t("storage.boot_stall_retry"),
                        on_action: move |_| {
                            if let Some(w) = web_sys::window() {
                                let _ = w.location().reload();
                            }
                        },
                    }
                }
            }
            if *storage_blocked.read() {
                div {
                    class: if *retry_busy.read() { "storage-blocked is-retrying" } else { "storage-blocked" },
                    list::EmptyState {
                        icon: "clock".to_string(),
                        title: i18n::t("storage.occupied_title"),
                        sub: i18n::t("storage.occupied_sub"),
                        action_label: i18n::t("storage.retry"),
                        on_action: move |_| {
                            if *retry_busy.read() {
                                return;
                            }
                            retry_busy.set(true);
                            persist::nudge_retry();
                            spawn(async move {
                                sleep_ms(1200).await;
                                retry_busy.set(false);
                            });
                        },
                    }
                    // 占用出口（B-5）：占用即出现；
                    // 导出持有标签 SQLite 真值快照留底，不
                    // 打开应用、不改等待/重试主链。只读打开
                    // 已于 B-5 续项经用户裁定（2026-12-03）
                    // 接线：同阈值出现的第二出口——以持有
                    // 者真值快照为数据面进入只读呈现（明示
                    // 横幅 + 门面零写；数据面 2026-12-09 裁
                    // 定由旧 IDB 镜像改读 SQLite 真值）。
                        button {
                            class: "empty-state-btn storage-snapshot-export-btn",
                            disabled: *snapshot_export_state.read() == 1,
                            onclick: move |_| {
                                if *snapshot_export_state.read() == 1 {
                                    return;
                                }
                                snapshot_export_state.set(1);
                                spawn(async move {
                                    match crate::settings::export_occupied_snapshot().await {
                                        Ok(Some(_)) => snapshot_export_state.set(2),
                                        // 快照空库不是失败：专
                                        // 属态 4 文案，不让用户
                                        // 误读为数据损坏。
                                        Ok(None) => snapshot_export_state.set(4),
                                        Err(e) => {
                                            diag::log("EXPORT", &format!("snapshot failed: {e} src=export"));
                                            snapshot_export_state.set(3);
                                        }
                                    }
                                });
                            },
                            {
                                match *snapshot_export_state.read() {
                                    1 => i18n::t("storage.occupied_exporting"),
                                    2 => i18n::t("storage.occupied_export_done"),
                                    3 => i18n::t("storage.occupied_export_failed"),
                                    4 => i18n::t("storage.occupied_export_empty"),
                                    _ => i18n::t("storage.occupied_export"),
                                }
                            }
                        }
                        // 只读打开出口（B-5 续项）：占用即
                        // 出现；点后只向 persist 发请求
                        // 标记，等待循环消费后整层卸载、进
                        // 入只读呈现（数据面、写门与接管看
                        // 守全在 persist 侧，本层不碰存储）。
                        button {
                            class: "empty-state-btn storage-readonly-open-btn",
                            disabled: *readonly_open_busy.read(),
                            onclick: move |_| {
                                if *readonly_open_busy.read() {
                                    return;
                                }
                                readonly_open_busy.set(true);
                                readonly_open_failed.set(false);
                                persist::request_readonly_open();
                            },
                            {
                                if *readonly_open_busy.read() {
                                    i18n::t("storage.occupied_readonly_opening")
                                } else if *readonly_open_failed.read() {
                                    i18n::t("storage.occupied_readonly_failed")
                                } else {
                                    i18n::t("storage.occupied_readonly_open")
                                }
                            }
                        }
                }
            }
            // sqlite 形态硬失败阻断（阶段三姿态）：镜像已
            // 停写，只读呈现会误导，故阻断 + 重试（整页重
            // 载）；抢救走救援面板（导出/切兼容模式）。
            if *storage_unavailable.read() {
                div { class: "storage-blocked",
                    list::EmptyState {
                        icon: "warning".to_string(),
                        title: i18n::t("storage.unavailable_title"),
                        sub: i18n::t("storage.unavailable_sub"),
                        action_label: i18n::t("storage.retry"),
                        on_action: move |_| {
                            if let Some(w) = web_sys::window() {
                                let _ = w.location().reload();
                            }
                        },
                    }
                }
            }
            if *page.read() == "diag" {
                DiagView {
                    closing: closing_name == Some("diag"),
                    // 扩展融合：诊断入口单一在扩展
                    // 主页记录与诊断，返回设置页。
                    on_back: move |_| nav.go_back("settings"),
                    on_open_log: move |req| {
                        diag_view.set(Some(req));
                        nav.go("diaglog");
                    },
                }
            } else if *page.read() == "diaglog" {
                // 日志视窗页（与图片页同级）：内容取当前
                // 请求；返回 = 回 Diag 页，走统一返回导航
                // （go_back）：本页本体出场、提交点翻
                // page、清请求，全部在 arm_unload 提交任
                // 务内完成。
                match diag_view.read().clone() {
                    Some(req) => rsx! {
                        DiagLogPage {
                            req,
                            closing: closing_name == Some("diaglog"),
                            on_back: move |_| nav.go_back("diag"),
                        }
                    },
                    None => rsx! {},
                }
            } else if *page.read() == "language" {
                LanguageView { closing: closing_name == Some("language"), on_back: move |_| nav.go_back("settings") }
            } else if *page.read() == "visual" {
                settings::VisualView {
                    font_size,
                    closing: closing_name == Some("visual"),
                    on_back: move |_| nav.go_back("settings"),
                }
            } else if *page.read() == "backup" {
                settings::BackupView {
                    data,
                    manifest,
                    status,
                    gen,
                    closing: closing_name == Some("backup"),
                    on_back: move |_| nav.go_back("settings"),
                }
            } else if *page.read() == "recycle" {
                recycle::RecycleBinView {
                    data,
                    manifest,
                    gen,
                    undo_toast,
                    closing: closing_name == Some("recycle"),
                    on_back: move |_| nav.go_back("settings"),
                }
            } else if *page.read() == "guide" {
                guide::GuideView {
                    closing: closing_name == Some("guide"),
                    on_back: move |_| nav.go_back("settings"),
                }
            } else if *page.read() == "permissions" {
                settings::PermissionsView {
                    data,
                    manifest,
                    closing: closing_name == Some("permissions"),
                    on_back: move |_| nav.go_back("settings"),
                }
            } else if *page.read() == "settings" {
                settings::SettingsView {
                    data,
                    manifest,
                    font_size,
                    closing: closing_name == Some("settings"),
                    on_back: move |_| nav.go_back(""),
                    on_backup: move |_| nav.go("backup"),
                    on_recycle: move |_| nav.go("recycle"),
                    on_language: move |_| nav.go("language"),
                    on_visual: move |_| nav.go("visual"),
                    on_guide: move |_| nav.go("guide"),
                    on_permissions: move |_| nav.go("permissions"),
                }
            } else if *page.read() == "image" {
                // 图片页（与设置等页同级）：内容取当前请
                // 求；返回 = 回编辑页，走统一返回导航
                // （go_back）：本页本体出场、提交点翻 page
                // （编辑器槽位随之恢复显示）、清请求、按
                // 进页时存的滚动位双 rAF 恢复编辑器滚动，
                // 全部在 arm_unload 提交任务内完成。
                match img_req.read().clone() {
                    Some(req) => rsx! {
                        ImagePage {
                            req,
                            manifest,
                            closing: closing_name == Some("image"),
                            on_back: move |_| nav.go_back(""),
                        }
                    },
                    None => rsx! {},
                }
            } else if editor_slot.is_none() {
                CompactTitle { scheme_tick, on_open_settings: move |_| nav.go("settings"), compact: is_compact }
                div { class: "page-enter", style: "position:relative;background-color:var(--primary-bg);",
                    header { class: "main-header",
                        div { class: "header-actions" }
                    }
                    div { style: "position:relative;",
                        h1 {
                            class: "page-title",
                            style: "transform:scale({title_scale}) translateY({title_ty}px);opacity:{op_title};visibility:{vis_h};transform-origin:left center;pointer-events:auto;cursor:pointer;display:inline-block;width:fit-content;",
                            onclick: move |_| nav.go("settings"),
                            // 个人头像（impl_home_avatar
                            // _20261204）：常态点击冒泡回
                            // h1 进设置（既有行为）；长按
                            // 480ms 进编辑态（蓝环），编
                            // 辑态点击才走换图链（有编辑
                            // 头像出选择面、无则直达选
                            // 图），与原生 HomeAvatar
                            // Button 同门禁同口径。
                            div {
                                class: if *profile_edit.read() { "home-avatar-wrap editing" } else { "home-avatar-wrap" },
                                onpointerdown: move |_| {
                                    let g = *profile_press_gen.read() + 1;
                                    profile_press_gen.set(g);
                                    spawn(async move {
                                        sleep_ms(480).await;
                                        if *profile_press_gen.read() == g {
                                            if *profile_edit.read() {
                                                // 编辑态内再长按 = 退出（Web 页眉常驻、无选图面关闭/离树面，以再长按收口）。
                                                profile_edit.set(false);
                                                profile_menu.set(false);
                                                diag::trace("HOME", "avatar edit exit (web longpress)");
                                            } else {
                                                profile_edit.set(true);
                                                profile_edit_at.set(js_sys::Date::now());
                                                diag::trace("HOME", "avatar edit enter (web)");
                                            }
                                        }
                                    });
                                },
                                onpointerup: move |_| {
                                    let g = *profile_press_gen.read() + 1;
                                    profile_press_gen.set(g);
                                },
                                onpointerleave: move |_| {
                                    let g = *profile_press_gen.read() + 1;
                                    profile_press_gen.set(g);
                                },
                                onclick: move |evt| {
                                    if !*profile_edit.read() {
                                        return;
                                    }
                                    evt.stop_propagation();
                                    // 进入收尾点击吞噬（300ms，与原生时戳口径同值）。
                                    if js_sys::Date::now() - *profile_edit_at.read() < 300.0 {
                                        return;
                                    }
                                    if *profile_menu.read() {
                                        profile_menu.set(false);
                                        profile_edit.set(false);
                                        diag::trace("HOME", "avatar edit exit (web dismiss)");
                                    } else if list::local_storage_item("profile_avatar")
                                        .filter(|v| !v.is_empty())
                                        .is_some()
                                    {
                                        profile_menu.set(true);
                                    } else {
                                        spawn(async move {
                                            let mut eval = document::eval(
                                                "const i = document.getElementById('file-profile-avatar'); if (i) i.click(); dioxus.send(null);",
                                            );
                                            let _ = eval.recv::<serde_json::Value>().await;
                                        });
                                    }
                                },
                                KeyedAvatar { scheme_tick, avatar_gen: profile_avatar_gen }
                                if *profile_menu.read() {
                                    div { class: "home-avatar-menu",
                                        button {
                                            onclick: move |evt| {
                                                evt.stop_propagation();
                                                profile_menu.set(false);
                                                spawn(async move {
                                                    let mut eval = document::eval(
                                                        "const i = document.getElementById('file-profile-avatar'); if (i) i.click(); dioxus.send(null);",
                                                    );
                                                    let _ = eval.recv::<serde_json::Value>().await;
                                                });
                                            },
                                            "{i18n::t(\"editor.avatar_change\")}"
                                        }
                                        button {
                                            class: "danger",
                                            onclick: move |evt| {
                                                evt.stop_propagation();
                                                list::set_local_storage_item("profile_avatar", None);
                                                let g = *profile_avatar_gen.read() + 1;
                                                profile_avatar_gen.set(g);
                                                profile_menu.set(false);
                                                profile_edit.set(false);
                                                diag::log("HOME", "avatar edited reset (web)");
                                            },
                                            "{i18n::t(\"editor.avatar_reset\")}"
                                        }
                                        button {
                                            onclick: move |evt| {
                                                evt.stop_propagation();
                                                profile_menu.set(false);
                                            },
                                            "{i18n::t(\"action.cancel\")}"
                                        }
                                    }
                                }
                                input {
                                    id: "file-profile-avatar",
                                    r#type: "file",
                                    accept: "image/*",
                                    class: "hidden-input",
                                    onchange: move |_| {
                                        spawn(async move {
                                            let mut eval = document::eval(
                                                "const f = document.getElementById('file-profile-avatar'); const file = f && f.files && f.files[0]; if (f) { f.value = ''; } if (!file) { dioxus.send(''); } else { const r = new FileReader(); r.onload = () => dioxus.send(String(r.result || '')); r.onerror = () => dioxus.send(''); r.readAsDataURL(file); }",
                                            );
                                            if let Ok(url) = eval.recv::<String>().await {
                                                if !url.is_empty() {
                                                    list::set_local_storage_item("profile_avatar", Some(&url));
                                                    let g = *profile_avatar_gen.read() + 1;
                                                    profile_avatar_gen.set(g);
                                                    profile_edit.set(false);
                                                    diag::log("HOME", "avatar edited set (web)");
                                                }
                                            }
                                        });
                                    },
                                }
                            }
                        }
                        // home 位插件命令胶囊
                        // （PHASE3 §3，页眉内；
                        // 无可见命令不呈现）。
                        plugin_host::PluginCommandBar {
                            data, manifest,
                            placement: "home".to_string(),
                            memo_id: String::new(),
                            locked: false,
                        }
                        SearchCapsule { scheme_tick, search_open, query, compact: is_compact }
                    }
                    div { class: "container {note_card_cls}",
                        if !load_failed_now {
                            div { class: "list-group",
                                list::NewCard {
                                    weather: weather.read().clone(),
                                    on_new: move |_| create_memo(),
                                }
                            }
                        }
                        // 三态空状态（P-U2）：加载失败 / 空库 /
                        // 搜索零结果，互斥呈现（判定口径与
                        // 「empty state shown」打点一致）。
                        if load_failed_now {
                            list::EmptyState {
                                icon: "warning".to_string(),
                                title: i18n::t("empty.load_error_title"),
                                sub: i18n::t("empty.load_error_sub"),
                                action_label: i18n::t("empty.retry"),
                                on_action: move |_| {
                                    let _ = document::eval("location.reload();");
                                },
                            }
                        } else if all_count == 0 && query_now.is_empty() {
                            list::EmptyState {
                                icon: "file-text".to_string(),
                                title: i18n::t("empty.library_title"),
                                sub: i18n::t("list.empty_tip"),
                                action_label: i18n::t("empty.new_memo"),
                                on_action: move |_| create_memo(),
                            }
                        } else if !query_now.is_empty() && groups.is_empty() {
                            list::EmptyState {
                                icon: "search".to_string(),
                                title: i18n::t("empty.search_title").replace("{q}", &query_now),
                                sub: i18n::t("empty.search_sub"),
                                action_label: i18n::t("empty.clear_search"),
                                on_action: move |_| query.set(String::new()),
                            }
                        }
                        for group in groups.iter() {
                            div { key: "g-{group.label}",
                                div { class: "section-header", "{group.label}" }
                                {
                                    let render_sub = |kind: &'static str, sub: Vec<Memo>| {
                                        if sub.is_empty() {
                                            return rsx! {};
                                        }
                                        let fold_key = format!("{}-{}", group.label, kind);
                                        let is_expanded = expanded.read().contains(&fold_key);
                                        let total = sub.len();
                                        // 线 CW：网格形态不折叠——折叠
                                        // 是列表密度呈现，网格下方卡
                                        // 已紧凑，整组压一格使宽屏
                                        // 网格单列左置；列表形态
                                        // 折叠口径逐值不变。
                                        let collapsed = total > 2 && !is_expanded && !*grid_mode.read();
                                        rsx! {
                                            div { class: "list-group",
                                                if collapsed {
                                                    // 折叠态点首卡 = 展开该组（原版
                                                    // memo-list.js 折叠段：文本行
                                                    // onOpen 为空操作、仅 wrapper
                                                    // 单次 toggle 展开）。此前
                                                    // wrapper 的 toggle 与 MemoRow
                                                    // on_open 的 insert 对同一次
                                                    // 点击各翻一次互相抵消成死
                                                    // 点击；现只保留 on_open 的
                                                    // insert 一条路径，wrapper
                                                    // 不再挂 onclick。
                                                    div {
                                                        class: "card-expand-wrapper",
                                                        list::MemoRow {
                                                            memo: sub[0].clone(),
                                                            expand_text: Some(i18n::tf("list.expand_n", &[("n", &moment_core::compact_for(total as u64, &i18n::current()))])),
                                                            on_open: {
                                                                let fold_key = fold_key.clone();
                                                                move |mid: String| {
                                                                    // 多选态点按 = 切换勾选（不展开、
                                                                    // 不打开），与原生同定案。
                                                                    if *multi_active.read() {
                                                                        list::multi_toggle(multi_sel, &mid);
                                                                        return;
                                                                    }
                                                                    let mut s = expanded.read().clone();
                                                                    s.insert(fold_key.clone());
                                                                    expanded.set(s);
                                                                }
                                                            },
                                                            on_pin: move |mid: String| {
                                                                let memo = {
                                                                    let mut d = data.write();
                                                                    let mut out = None;
                                                                    if let Some(m) = d.memos.iter_mut().find(|m| m.id.to_string() == mid) {
                                                                        let cur = m.pinned.unwrap_or(false);
                                                                        m.pinned = Some(!cur);
                                                                        // 原版 togglePin（memo-list.js:302-308）：
                                                                        // 翻 pinned 的同时刷新 updatedAt，
                                                                        // 组内排序与落库口径随之对齐
                                                                        m.updated_at = moment_core::model::Timestamp(
                                                                            crate::timeutil::now_iso(),
                                                                        );
                                                                        out = Some(m.clone());
                                                                    }
                                                                    out
                                                                };
                                                                diag::log("APP", &format!("pin toggle {mid}"));
                                                                if let Some(memo) = memo {
                                                                    let envelope = persist::Envelope::of(&data.read());
                                                                    persist(memo, envelope);
                                                                }
                                                            },
                                                            on_delete: move |mid: String| {
                                                                recycle::soft_delete_memo(data, undo_toast, undo_group, mid);
                                                            },
                                                            on_lock: move |mid: String| {
                                                                let locked_now = data.read().memos.iter().find(|m| m.id.to_string() == mid).map(|m| m.is_locked()).unwrap_or(false);
                                                                lock_auth.set(Some((!locked_now, vec![mid], false)));
                                                            },
                                                            on_expand: {
                                                                let fold_key = fold_key.clone();
                                                                move |_| {
                                                                    let mut s = expanded.read().clone();
                                                                    if !s.remove(&fold_key) { s.insert(fold_key.clone()); }
                                                                    expanded.set(s);
                                                                }
                                                            },
                                                            on_longpress: move |mid: String| {
                                                                list::multi_enter(multi_active, multi_sel, &mid);
                                                            },
                                                            multi_active: *multi_active.read(),
                                                            multi_selected: multi_sel.read().contains(&sub[0].id.to_string()),
                                                            gen,
                                                            manifest,
                                                        }
                                                    }
                                                } else {
                                                    for (i, memo) in sub.iter().enumerate() {
                                                        list::MemoRow {
                                                            memo: memo.clone(),
                                                            key: "{memo.id}",
                                                            expand_text: if total > 2 && i == total - 1 && !*grid_mode.read() { Some(i18n::t("list.collapse")) } else { None },
                                                            on_open: move |mid: String| {
                                                                // 多选态点按 = 切换勾选，不打开。
                                                                if *multi_active.read() {
                                                                    list::multi_toggle(multi_sel, &mid);
                                                                } else {
                                                                    open_memo(mid);
                                                                }
                                                            },
                                                            on_pin: move |mid: String| {
                                                                let memo = {
                                                                    let mut d = data.write();
                                                                    let mut out = None;
                                                                    if let Some(m) = d.memos.iter_mut().find(|m| m.id.to_string() == mid) {
                                                                        let cur = m.pinned.unwrap_or(false);
                                                                        m.pinned = Some(!cur);
                                                                        // 原版 togglePin（memo-list.js:302-308）：
                                                                        // 翻 pinned 的同时刷新 updatedAt，
                                                                        // 组内排序与落库口径随之对齐
                                                                        m.updated_at = moment_core::model::Timestamp(
                                                                            crate::timeutil::now_iso(),
                                                                        );
                                                                        out = Some(m.clone());
                                                                    }
                                                                    out
                                                                };
                                                                diag::log("APP", &format!("pin toggle {mid}"));
                                                                if let Some(memo) = memo {
                                                                    let envelope = persist::Envelope::of(&data.read());
                                                                    persist(memo, envelope);
                                                                }
                                                            },
                                                            on_delete: move |mid: String| {
                                                                recycle::soft_delete_memo(data, undo_toast, undo_group, mid);
                                                            },
                                                            on_lock: move |mid: String| {
                                                                let locked_now = data.read().memos.iter().find(|m| m.id.to_string() == mid).map(|m| m.is_locked()).unwrap_or(false);
                                                                lock_auth.set(Some((!locked_now, vec![mid], false)));
                                                            },
                                                            on_expand: {
                                                                let fold_key = fold_key.clone();
                                                                move |_| {
                                                                    let mut s = expanded.read().clone();
                                                                    if !s.remove(&fold_key) { s.insert(fold_key.clone()); }
                                                                    expanded.set(s);
                                                                }
                                                            },
                                                            on_longpress: move |mid: String| {
                                                                list::multi_enter(multi_active, multi_sel, &mid);
                                                            },
                                                            multi_active: *multi_active.read(),
                                                            multi_selected: multi_sel.read().contains(&memo.id.to_string()),
                                                            gen,
                                                            manifest,
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    };
                                    rsx! {
                                        {render_sub("img", group.images.clone())}
                                        if !group.images.is_empty() && !group.texts.is_empty() {
                                            div { class: "gap-16" }
                                        }
                                        {render_sub("txt", group.texts.clone())}
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        // 编辑器槽位：当前与离页共用同一位置——关闭时实例
        // 不卸载，App 翻 closing 在槽位内以当前页身份在流
        // 内播出场（.editor-stage.leaving 仅标离页态、不再
        // 切 fixed 下层；串行同帧交换，见 Nav 注释），计时
        // 到点才真正卸载、列表同帧挂载。链内不再有编辑器
        // 分支：编辑器打开时 .page-current 的 if/else 链无
        // 分支命中、自然落空；离页窗口内槽位在场、列表分
        // 支同样不命中，文档只有编辑器一层（基线形态）。
        // 实例身份 = 备忘 id（键控重挂，wiki 换篇数据损坏根
        // 治）：Editor 落在单元素键控迭代内——模板静态位置
        // 的 key 不参与组件 diff（dioxus-core 对模板动态节
        // 点按下标 + render_fn 判定、换 prop 只重渲不重挂，
        // CompactTitle 处有同款实证），只有迭代子节点按 key
        // 匹配。此前静态位置渲染时，编辑器内换篇（wiki/反
        // 链经 open_memo 改 selected）只把 prop 换成新 id，
        // 旧实例的 doc/title 等挂载期状态仍属旧篇，persist
        // 遂以新 id 写旧内容、覆盖目标篇存量（实证损坏）。
        // 键 = 备忘 id：同 id（含离页留槽、关闭后快速重开
        // 同篇）键不变、实例续用、会话状态不丢；异 id 键变
        // 即卸旧挂新，状态生命周期与备忘身份严格绑定。卸
        // 挂次序无双注册窗口：旧作用域在 diff 内被同步
        // drop（use_drop 同步直调 sync_editor_cleanup 摘桥
        // 全局登记），新实例的桥安装在提交后 effect 才跑、
        // 且安装入口先调上一代清理——任意时刻至多一套桥
        // 监听存活。
        if let Some(slot_id) = editor_slot.clone() {
            div {
                class: "{stage_class}",
                // 图片页在场时隐藏编辑器槽位：.page-current
                // 与 stage 是同级流内兄弟（页在前、编辑器在
                // 后同流排布），图片页须独占文档流与窗口滚
                // 动，故显式隐藏而非任编辑器随流排在其下。
                // 实例不卸载——编辑状态/会话/桥监听全部保
                // 留，返回时恢复显示与滚动位（进页 effect
                // 存位、返回处理恢复）。隐藏走 class 而非
                // style 属性：style 由 "display:none;" 改回
                // 空串的更新不落地（box 探针实证：返回后
                // page 已翻、根色已恢复，style 仍粘
                // display:none、编辑器不可见），class 通
                // 道在本 div 上有 leaving 切换的既有实证。
                div {
                    for sid in std::iter::once(slot_id) {
                        editor::Editor {
                            key: "{sid}",
                            memo_id: sid.clone(),
                            data,
                            manifest,
                            gen,
                            new_note_fp: new_ids.read().get(&sid).cloned(),
                            closing: *editor_closing.read(),
                            on_close: {
                                let close_id = sid.clone();
                                move |_| {
                                    // 退出结算完成（go_back 已判
                                    // 丢弃/保存）：摘新建登记与
                                    // 漏斗门，该篇此后存量口径。
                                    new_ids.write().remove(&close_id);
                                    persist::clear_new_note_gate(&close_id);
                                    // 串行同帧交换 + 提交点后移：登记
                                    // 离页条目并翻 closing——本实例留
                                    // 在槽位内以当前页身份在流内播
                                    // slideOut，列表不在窗口内预挂载；
                                    // selected 不在此清除、根色不在此
                                    // 撤除——页面状态在离页窗口内仍为
                                    // 编辑器（派生继续给编辑底、与本
                                    // 实例自有底同值），清除与卸载由
                                    // Nav 卸载计时在提交帧同一任务完
                                    // 成（见 Nav 提交语义）。列表滚动
                                    // 恢复值随条目登记、提交点由
                                    // arm_unload 双 rAF 执行（基线时
                                    // 序）：窗口内文档只有在流内的编
                                    // 辑器，此处先行恢复会拽动编辑器
                                    // 自身（旧重叠形态下进入层须在窗
                                    // 口内落位才先行，已随串行退役）。
                                    let saved = *list_scroll_restore.read();
                                    nav.begin_editor_leaving(&close_id, saved);
                            }
                        },
                        on_open_wiki: move |target: String| {
                            // 原版 openWikiTarget：剥 # → trim → 第一篇
                            // 标题全等者打开；未命中 → 新建同名备忘并打开。
                            // 请求串/命中派生单源在 core wiki（A4 下沉）；
                            // 待删排除与未命中新建为平台处置，留此。
                            let requested = moment_core::wiki_nav_requested(&target);
                            if requested.is_empty() {
                                return;
                            }
                            // 换篇即退出当前篇（路由切换面）：
                            // 源篇是本次新建时在此结算——调用
                            // 方（wiki 链接/反向链接）已先
                            // persist 把 doc/title 写回总数
                            // 据，指纹读总数据现值完整。等值
                            // 未编辑整条丢弃（不进回收），偏
                            // 离保存收口摘登记（此后存量口
                            // 径）。旧口径换篇不结算：未编辑
                            // 新建篇留在列表、且重开后初始快
                            // 照漂移会误删只改标题的篇。
                            if let Some(src) = selected.read().clone() {
                                let initial =
                                    new_ids.read().get(&src).cloned();
                                if let Some(initial) = initial {
                                    let now_fp = {
                                        let d = data.read();
                                        d.memos
                                            .iter()
                                            .find(|m| m.id.to_string() == src)
                                            .map(|m| {
                                                let avatar = d
                                                    .avatars
                                                    .as_ref()
                                                    .and_then(|a| a.get(&src))
                                                    .and_then(|v| v.as_str());
                                                new_note::Fingerprint::of_memo(
                                                    m, avatar,
                                                )
                                            })
                                    };
                                    new_ids.write().remove(&src);
                                    match now_fp {
                                        Some(fp) if fp == initial => {
                                            diag::log(
                                                "EDIT",
                                                &format!(
                                                    "new note discard via=wiki-nav id={src} fingerprint equal src=new-note"
                                                ),
                                            );
                                            let envelope = {
                                                let mut d = data.write();
                                                d.memos.retain(|m| {
                                                    m.id.to_string() != src
                                                });
                                                if let Some(av) = d
                                                    .avatars
                                                    .as_mut()
                                                    .and_then(|a| {
                                                        a.as_object_mut()
                                                    })
                                                {
                                                    av.remove(&src);
                                                }
                                                persist::Envelope::of(&d)
                                            };
                                            // 摘门延到 delete 落地后：
                                            // 换篇前排队的等值 upsert
                                            // 笔仍受门拦截，不复活已
                                            // 丢弃篇（同键队列 delete
                                            // 居后亦保终态）。
                                            spawn(async move {
                                                let delta =
                                                    persist::MemoDelta {
                                                        upsert: None,
                                                        delete: Some(src.clone()),
                                                        avatars_changed: true,
                                                        envelope,
                                                    };
                                                let _ =
                                                    persist::save_memo_delta(
                                                        &delta,
                                                    )
                                                    .await;
                                                persist::clear_new_note_gate(
                                                    &src,
                                                );
                                            });
                                        }
                                        Some(fp) => {
                                            diag::log(
                                                "EDIT",
                                                &format!(
                                                    "new note keep via=wiki-nav id={src} diff={} src=new-note",
                                                    fp.diff_fields(&initial)
                                                        .join(",")
                                                ),
                                            );
                                            persist::clear_new_note_gate(&src);
                                        }
                                        None => {
                                            persist::clear_new_note_gate(&src);
                                        }
                                    }
                                }
                            }
                            let hit = {
                                let data = data.read();
                                let candidates: Vec<(&str, &str)> = data
                                    .memos
                                    .iter()
                                    .filter(|m| !list::is_pending_deleted(m))
                                    .map(|m| {
                                        (m.id.as_str(), m.title.as_deref().unwrap_or(""))
                                    })
                                    .collect();
                                moment_core::wiki_nav_match_id(candidates, &target)
                            };
                            if let Some(id) = hit {
                                diag::log("WIKI", &format!("open '{requested}' -> {id}"));
                                open_memo(id);
                            } else {
                                let now = js_sys::Date::now() as i64;
                                let memo = Memo {
                                    id: moment_core::model::Id(now.to_string()),
                                    title: Some(requested.clone()),
                                    pinned: None,
                                    created_at: moment_core::model::Timestamp::from_millis(now)
                                        .expect("Date::now millis in range"),
                                    updated_at: moment_core::model::Timestamp::from_millis(now)
                                        .expect("Date::now millis in range"),
                                    doc: vec![moment_core::Node {
                                        text: None,
                                        node_type: Some("paragraph".to_string()),
                                        id: None,
                                        children: Some(vec![moment_core::Node {
                                            text: Some(String::new()),
                                            node_type: None,
                                            id: None,
                                            children: None,
                                            ..Default::default()
                                        }]),
                                        ..Default::default()
                                    }],
                                    ..Default::default()
                                };
                                // wiki 新建同延迟落盘口径（标题即
                                // 创建指纹的一部分，未编辑退出
                                // 同样不保存）。
                                let initial =
                                    new_note::Fingerprint::of_memo(&memo, None);
                                data.write().memos.push(memo);
                                new_ids
                                    .write()
                                    .insert(now.to_string(), initial.clone());
                                persist::register_new_note_gate(
                                    &now.to_string(),
                                    initial,
                                );
                                diag::log(
                                    "WIKI",
                                    &format!(
                                        "create '{requested}' id={now} deferred persist (discard if unedited) src=new-note"
                                    ),
                                );
                                open_memo(now.to_string());
                            }
                            },
                        }
                    }
                }
            }
        }
        // 常驻横幅挂 App 根层、编辑器槽位之后（fix_banner_
        // editor_stack，2026-12-07）：横幅原在 .page-current
        // 内——该层与 .editor-stage 同为 position:relative +
        // z-index:1 的层叠上下文、编辑器 DOM 在后，整层压住
        // 横幅，其 z-index:3900 被困在父上下文内，编辑页正文
        // 遂盖在横幅之上呈透明叠字（其他页内容与横幅同在
        // .page-current 内、3900 正常居上，故唯独编辑页
        // 异常）。横幅是应用级常驻浮层，与 toast 同挂根
        // 层；开屏层 z 5900 仍盖其上，开屏期不显形。
        // 只读横幅（常驻底部）：来源两支文案分流——
        // occupied = 占用页只读打开（B-5 续项：成因
        // 是另一标签在用、数据为最近保存副本，接管
        // 可用后追加重开钮）；fallback = dual 硬失败
        // 降级（既有兼容模式文案）。两支同为数据可看
        // 可导出、写路径已在门面拒绝。
        if *storage_readonly.read() {
            div { class: "storage-readonly-banner", role: "alert",
                span {
                    {
                        if storage_readonly_source.read().as_deref() == Some("occupied") {
                            i18n::t("storage.readonly_open_banner")
                        } else {
                            i18n::t("storage.readonly_banner")
                        }
                    }
                }
                if *takeover_ready.read() {
                    button {
                        class: "storage-readonly-reload-btn",
                        onclick: move |_| {
                            if let Some(w) = web_sys::window() {
                                let _ = w.location().reload();
                            }
                        },
                        {i18n::t("storage.readonly_reload")}
                    }
                }
            }
        }
        // 会话 IDB 降级横幅（SQLite 本上下文不可用、
        // 已切 IDB 会话存储）：与只读横幅同槽位同玻
        // 璃口径；支别由 persist 按失败签名推定——
        // ephemeral = 无痕/临时会话（数据不保存），
        // session = 一般不可用（下次启动自动恢复）。
        // 无痕提示条显隐（用户 2026-12-22）：编辑页输入
        // 态自动隐藏（不压光标行/键盘面），预览态才显
        // 示；非编辑页恒显示。session 支同槽同口径。
        if let Some(kind) = storage_session_banner
            .read()
            .as_deref()
            .filter(|_| !*editor_input.read())
        {
            div { class: "storage-readonly-banner", role: "alert",
                span {
                    {
                        if kind == "ephemeral" {
                            i18n::t("storage.ephemeral_banner")
                        } else {
                            i18n::t("storage.session_banner")
                        }
                    }
                }
            }
        }
        // 删除撤销 toast（两态模型）：纯反馈 + 快捷撤销
        // ——列表可见且待删标记仍在才渲染（恢复摘标记 /
        // 呈现计时到点收起，两路都让本块消失；收起不触
        // 删除状态，备忘恒在回收页）。形态复用 .backup-
        // toast 全宽条 + has-action 开命中（基类
        // pointer-events:none 是给无动作的状态 toast 的）。
        if list_visible {
            if let Some((del_id, del_at)) = undo_toast.read().clone() {
                if data.read().memos.iter().any(|m| m.id.to_string() == del_id && list::pending_deleted_at(m) == Some(del_at)) {
                    div {
                        key: "undo-{del_id}-{del_at}",
                        class: "backup-toast has-action",
                        span { class: "backup-toast-icon", dangerous_inner_html: "{icons::svg_markup(\"del\", 19, \"2.5\", \"currentColor\")}" }
                        span { class: "backup-toast-text", if undo_group.read().len() > 1 { "{i18n::tf(\"list.deleted_toast_n\", &[(\"n\", &undo_group.read().len().to_string())])}" } else { "{i18n::t(\"list.deleted_toast\")}" } }
                        button {
                            class: "undo-toast-btn",
                            onclick: undo_delete,
                            "{i18n::t(\"action.undo\")}"
                        }
                    }
                }
            }
        }
        // 多选导出 toast（impl_list_multiselect +
        // 线 BP 进行中态）：与编辑页同 Toast 三态
        // 呈现（进行中 spinner/完成勾选），形态复
        // 用 .backup-toast，key=seq 同文重挂。
        if list_visible && !multi_toast.msg.read().is_empty() {
            div {
                key: "{multi_toast.seq.read()}",
                class: "backup-toast",
                if *multi_toast.kind.read() == "info" {
                    span { class: "backup-toast-spinner" }
                } else if *multi_toast.kind.read() == "success" {
                    span { class: "backup-toast-icon", dangerous_inner_html: "{icons::svg_markup(\"check-circle\", 19, \"2.5\", \"var(--color-success-fg)\")}" }
                } else {
                    span { class: "backup-toast-icon", dangerous_inner_html: "{icons::svg_markup(\"x-circle\", 19, \"2.5\", \"var(--color-danger-fg)\")}" }
                }
                span { class: "backup-toast-text", "{multi_toast.msg.read()}" }
            }
        }
        // 多选操作栏（impl_list_multiselect）：多选态
        // 在场时底部固定条——取消/计数/导出/删除；进
        // 出动画在 base.css .multi-bar（上滑 + 淡入，
        // 与 toast/底表同族）。删除不二次确认——软删
        // + 撤销窗即现行确认/撤销反馈链（定案）。
        if list_visible && *multi_active.read() {
            div { class: "multi-bar",
                button {
                    class: "multi-bar-btn",
                    onclick: move |_| list::multi_exit(multi_active, multi_sel, multi_stage),
                    "{i18n::t(\"action.cancel\")}"
                }
                span { class: "multi-bar-count",
                    "{i18n::tf(\"list.multi_selected_n\", &[(\"n\", &multi_live_count.to_string())])}"
                }
                div { class: "multi-bar-spacer" }
                button {
                    class: "multi-bar-btn accent",
                    disabled: multi_lock_plan.1.is_empty(),
                    onclick: {
                        let plan = multi_lock_plan.clone();
                        move |_| lock_auth.set(Some((plan.0, plan.1.clone(), true)))
                    },
                    if multi_lock_plan.0 { "{i18n::t(\"lock.bar_lock\")}" } else { "{i18n::t(\"lock.bar_remove\")}" }
                }
                button {
                    class: "multi-bar-btn accent",
                    disabled: multi_live_count == 0,
                    onclick: move |_| {
                        // 多选导出先验证（feat_note_lock）：
                        // 勾选含锁定篇先过验证门，通过才进
                        // 格式面板（PDF 同页打印帧不依赖弹窗激活）。
                        let needs_auth = note_lock::selection_needs_auth(
                            data.read().memos.iter(),
                            &multi_sel.read(),
                        );
                        // 导出免二次（与 iOS 同档）：会话
                        // 解锁 ≤30s 或 60s 票据覆盖直通。
                        let locked_ids: std::collections::HashSet<String> = data
                            .read()
                            .memos
                            .iter()
                            .filter(|m| {
                                multi_sel.read().contains(&m.id.to_string())
                                    && m.is_locked()
                                    && m.deleted_at.is_none()
                            })
                            .map(|m| m.id.to_string())
                            .collect();
                        if needs_auth && !note_lock::export_skip(&locked_ids) {
                            diag::log("APP", "multi export auth gate src=note-lock");
                            multi_auth_open.set(true);
                        } else {
                            multi_stage.set(1);
                        }
                    },
                    "{i18n::t(\"action.export\")}"
                }
                button {
                    class: "multi-bar-btn danger",
                    disabled: multi_live_count == 0,
                    onclick: multi_delete_click,
                    "{i18n::t(\"action.delete\")}"
                }
            }
        }
        // 多选导出面板（两段：格式 → 多篇打包）：底
        // 表形态，进出过渡在 base.css .multi-sheet 系
        // （250ms 系，与现行底表同族）；打包段仅多篇
        // 到达（单篇选格式即直出）。Web 平台分叉：
        // PDF 经同页打印帧生成、无文件产物，ZIP 打包对
        // PDF 不成立——打包段 PDF 时 ZIP 行禁用并以
        // export.pdf_note 说明（合并打印为 PDF 多篇
        // 的 Web 口径，报告登记）。
        if list_visible && *multi_stage.read() > 0 {
            div {
                class: "multi-sheet-scrim",
                onclick: move |_| multi_stage.set(0),
                div {
                    class: "multi-sheet",
                    onclick: move |e| e.stop_propagation(),
                    if *multi_stage.read() == 1 {
                        div { class: "multi-sheet-title", "{i18n::t(\"export.title\")}" }
                        button {
                            class: "multi-row",
                            onclick: move |_| {
                                multi_md_form_bundle.set(*multi_md_recommend.read());
                                multi_md_form_user.set(false);
                                multi_stage.set(3);
                            },
                            span { class: "multi-glyph cat-diag", dangerous_inner_html: "{crate::icons::svg_markup(\"export-markdown\", 22, \"2\", \"currentColor\")}" }
                            span { class: "multi-row-main",
                                span { class: "multi-row-title", "{i18n::t(\"export.md\")}" }
                                span { class: "multi-row-detail", "{multi_md_detail_text}" }
                            }
                        }
                        button {
                            class: "multi-row",
                            onclick: move |_| multi_stage.set(4),
                            span { class: "multi-glyph cat-connector", dangerous_inner_html: "{crate::icons::svg_markup(\"export-html\", 22, \"2\", \"currentColor\")}" }
                            span { class: "multi-row-main",
                                span { class: "multi-row-title", "{i18n::t(\"export.html\")}" }
                                span { class: "multi-row-detail", "{i18n::t(\"export.html_detail\")}" }
                            }
                        }
                        button {
                            class: "multi-row",
                            onclick: move |_| {
                                multi_format.set("pdf".to_string());
                                if multi_live_count > 1 {
                                    multi_stage.set(2);
                                } else {
                                    list::multi_export_go(data, manifest, multi_active, multi_sel, multi_stage, multi_toast, "pdf".to_string(), "single", moment_core::ExportImageOptions::default());
                                }
                            },
                            span { class: "multi-glyph cat-create", dangerous_inner_html: "{crate::icons::svg_markup(\"export-pdf\", 22, \"2\", \"currentColor\")}" }
                            span { class: "multi-row-main",
                                span { class: "multi-row-title", "{i18n::t(\"export.pdf\")}" }
                                span { class: "multi-row-detail", "{i18n::t(\"export.pdf_detail\")}" }
                            }
                        }
                    } else if *multi_stage.read() == 3 || *multi_stage.read() == 4 {
                        div { class: "multi-sheet-title",
                            if *multi_stage.read() == 3 { "{i18n::t(\"export.md\")}" } else { "{i18n::t(\"export.html\")}" }
                        }
                        if *multi_stage.read() == 3 && *multi_md_recommend.read() {
                            span { class: "export-opt-guide", "{i18n::t(\"export.large_guide\")}" }
                        }
                        if *multi_stage.read() == 3 {
                        div { class: "export-opt-group",
                            div { class: "seg-row export-seg-wrap",
                                button {
                                    class: if !*multi_md_form_bundle.read() { "seg-btn sel" } else { "seg-btn" },
                                    onclick: move |_| { multi_md_form_bundle.set(false); multi_md_form_user.set(true); },
                                    "{i18n::t(\"export.form_single\")}"
                                }
                                button {
                                    class: if *multi_md_form_bundle.read() { "seg-btn sel" } else { "seg-btn" },
                                    onclick: move |_| { multi_md_form_bundle.set(true); multi_md_form_user.set(true); },
                                    "{i18n::t(\"export.form_bundle\")}"
                                }
                            }
                            span { class: "export-opt-detail",
                                if *multi_md_form_bundle.read() { "{i18n::t(\"export.form_bundle_detail\")}" } else { "{i18n::t(\"export.form_single_detail\")}" }
                            }
                        }
                        }
                        div { class: "export-opt-group",
                            span { class: "export-opt-title", "{i18n::t(\"export.compress\")}" }
                            div { class: "seg-row export-seg-wrap",
                                button {
                                    class: if multi_img_opts.read().tier == moment_core::ExportImageTier::Off { "seg-btn sel" } else { "seg-btn" },
                                    onclick: move |_| { let format = multi_img_opts.read().format; set_multi_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::Off, format }); },
                                    "{i18n::t(\"export.compress_off\")}"
                                }
                                button {
                                    class: if multi_img_opts.read().tier == moment_core::ExportImageTier::HighFidelity { "seg-btn sel" } else { "seg-btn" },
                                    onclick: move |_| set_multi_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::HighFidelity, format: moment_core::ExportImageTier::HighFidelity.default_format() }),
                                    "{i18n::t(\"export.compress_high\")}"
                                }
                                button {
                                    class: if multi_img_opts.read().tier == moment_core::ExportImageTier::Compact { "seg-btn sel" } else { "seg-btn" },
                                    onclick: move |_| set_multi_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::Compact, format: moment_core::ExportImageTier::Compact.default_format() }),
                                    "{i18n::t(\"export.compress_compact\")}"
                                }
                            }
                            span { class: "export-opt-detail",
                                match multi_img_opts.read().tier {
                                    moment_core::ExportImageTier::Off => i18n::t("export.compress_off_detail"),
                                    moment_core::ExportImageTier::HighFidelity => i18n::t("export.compress_high_detail"),
                                    moment_core::ExportImageTier::Compact => i18n::t("export.compress_compact_detail"),
                                }
                            }
                        }
                        div { class: "export-opt-group",
                            div { class: "seg-row export-seg-wrap",
                                button {
                                    class: if multi_img_opts.read().format == moment_core::ExportImageFormat::Jpeg { "seg-btn sel" } else { "seg-btn" },
                                    disabled: !multi_img_opts.read().compress_enabled(),
                                    onclick: move |_| { let tier = multi_img_opts.read().tier; set_multi_img_opts(moment_core::ExportImageOptions { tier, format: moment_core::ExportImageFormat::Jpeg }); },
                                    "JPEG"
                                }
                                button {
                                    class: if multi_img_opts.read().format == moment_core::ExportImageFormat::Webp { "seg-btn sel" } else { "seg-btn" },
                                    disabled: !multi_img_opts.read().compress_enabled(),
                                    onclick: move |_| { let tier = multi_img_opts.read().tier; set_multi_img_opts(moment_core::ExportImageOptions { tier, format: moment_core::ExportImageFormat::Webp }); },
                                    "WebP"
                                }
                            }
                            span { class: "export-opt-detail", "{i18n::t(\"export.format_webp_note\")}" }
                            span { class: "export-opt-detail", "{i18n::t(\"export.compress_scope\")}" }
                        }
                        button { class: "export-go",
                            onclick: move |_| {
                                let opts = *multi_img_opts.read();
                                if *multi_stage.read() == 3 {
                                    let form = if *multi_md_form_bundle.read() { "md-bundle" } else { "md" };
                                    crate::diag::log("APP", &format!("export md form={} src={} tier={} format={} src=home-multi", if *multi_md_form_bundle.read() { "bundle" } else { "single" }, if *multi_md_form_user.read() { "user" } else { "default" }, opts.tier.as_str(), opts.format.as_str()));
                                    multi_format.set(form.to_string());
                                    if multi_live_count > 1 {
                                        multi_stage.set(2);
                                    } else {
                                        list::multi_export_go(data, manifest, multi_active, multi_sel, multi_stage, multi_toast, form.to_string(), "single", opts);
                                    }
                                } else {
                                    crate::diag::log("APP", &format!("export html form=html tier={} format={} src=home-multi", opts.tier.as_str(), opts.format.as_str()));
                                    multi_format.set("html".to_string());
                                    if multi_live_count > 1 {
                                        multi_stage.set(2);
                                    } else {
                                        list::multi_export_go(data, manifest, multi_active, multi_sel, multi_stage, multi_toast, "html".to_string(), "single", opts);
                                    }
                                }
                            },
                            "{i18n::t(\"export.go\")}"
                        }
                    } else {
                        div { class: "multi-sheet-title", "{i18n::t(\"list.multi_package\")}" }
                        button {
                            class: "multi-row",
                            disabled: multi_format.read().as_str() == "pdf",
                            onclick: move |_| {
                                let f = multi_format.read().clone();
                                list::multi_export_go(data, manifest, multi_active, multi_sel, multi_stage, multi_toast, f, "zip", *multi_img_opts.read());
                            },
                            span { class: "multi-glyph cat-ops", dangerous_inner_html: "{crate::icons::svg_markup(\"export-zip\", 22, \"2\", \"currentColor\")}" }
                            span { class: "multi-row-main",
                                span { class: "multi-row-title", "{i18n::t(\"list.multi_zip\")}" }
                                span { class: "multi-row-detail",
                                    if multi_format.read().as_str() == "pdf" { "{i18n::t(\"export.pdf_note\")}" } else if multi_format.read().as_str() == "md-bundle" { "{i18n::t(\"list.multi_md_bundle_zip_detail\")}" } else { "{i18n::t(\"list.multi_zip_detail\")}" }
                                }
                            }
                        }
                        button {
                            class: "multi-row",
                            onclick: move |_| {
                                let f = multi_format.read().clone();
                                list::multi_export_go(data, manifest, multi_active, multi_sel, multi_stage, multi_toast, f, "merge", *multi_img_opts.read());
                            },
                            span { class: "multi-glyph cat-safe", dangerous_inner_html: "{crate::icons::svg_markup(\"export-merge\", 22, \"2\", \"currentColor\")}" }
                            span { class: "multi-row-main",
                                span { class: "multi-row-title", "{i18n::t(\"list.multi_merge\")}" }
                                span { class: "multi-row-detail",
                                    if multi_format.read().as_str() == "md-bundle" { "{i18n::t(\"list.multi_md_bundle_merge_detail\")}" } else { "{i18n::t(\"list.multi_merge_detail\")}" }
                                }
                            }
                        }
                    }
                }
            }
        }
        if *multi_auth_open.read() {
            note_lock::AuthGate {
                danger: false,
                title: i18n::t("lock.export_verify_title"),
                subtitle: i18n::tf(
                    "lock.reason_export",
                    &[(
                        "n",
                        &data
                            .read()
                            .memos
                            .iter()
                            .filter(|m| {
                                multi_sel.read().contains(&m.id.to_string())
                                    && m.is_locked()
                                    && m.deleted_at.is_none()
                            })
                            .count()
                            .to_string(),
                    )],
                ),
                on_success: move |_| {
                    multi_auth_open.set(false);
                    let locked_ids: std::collections::HashSet<String> = data
                        .read()
                        .memos
                        .iter()
                        .filter(|m| {
                            multi_sel.read().contains(&m.id.to_string())
                                && m.is_locked()
                                && m.deleted_at.is_none()
                        })
                        .map(|m| m.id.to_string())
                        .collect();
                    note_lock::issue_export_ticket(locked_ids);
                    multi_stage.set(1);
                },
                on_cancel: move |_| multi_auth_open.set(false),
            }
        }
        if let Some((target, ids, from_multi)) = lock_auth.read().clone() {
            note_lock::AuthGate {
                danger: !target,
                title: i18n::t(if target { "lock.menu_lock" } else { "lock.menu_remove" }),
                subtitle: format!(
                    "{} · {}",
                    i18n::t(if target {
                        "lock.reason_lock"
                    } else {
                        "lock.reason_remove"
                    }),
                    ids.len()
                ),
                on_success: move |_| {
                    lock_auth.set(None);
                    // 一次验证覆盖 N 篇（锁定批三）：
                    // 同笔翻标记、逐篇差量落盘；列表
                    // 面锁定不入会话解锁集（卡面立即
                    // 遮蔽），移除清会话条目。
                    let mut changed: Vec<moment_core::Memo> = Vec::new();
                    {
                        let mut d = data.write();
                        for m in d.memos.iter_mut() {
                            if ids.contains(&m.id.to_string()) && m.deleted_at.is_none() {
                                m.locked = if target { Some(true) } else { None };
                                changed.push(m.clone());
                            }
                        }
                    }
                    let n = changed.len();
                    for m in changed {
                        if !target {
                            note_lock::session_relock(&m.id.to_string(), "remove-lock");
                        }
                        let envelope = persist::Envelope::of(&data.read());
                        persist(m, envelope);
                    }
                    diag::log("APP", &format!("note lock set n={n} locked={target} src=home-lock"));
                    multi_toast.show(
                        "success",
                        i18n::tf(
                            if target { "lock.done_locked_n" } else { "lock.done_removed_n" },
                            &[("n", &n.to_string())],
                        ),
                    );
                    if from_multi {
                        list::multi_exit(multi_active, multi_sel, multi_stage);
                    }
                },
                on_cancel: move |_| lock_auth.set(None),
            }
        }
        // 编辑器首次手势提示（P-U1）：编辑器在场且一次性
        // 标记未落时，在编辑器上层显固定提示条（形态同
        // toast 暗条 + 强调按钮）；点「知道了」落标记并
        // 记 Diag，此后永不再显。
        if editor_slot.is_some() && !*gesture_hint_seen.read() {
            div { class: "gesture-hint",
                span { class: "gesture-hint-text", "{i18n::t(\"hint.editor_gestures\")}" }
                button {
                    class: "undo-toast-btn",
                    onclick: move |_| {
                        if let Some(s) = web_sys::window()
                            .and_then(|w| w.local_storage().ok().flatten())
                        {
                            let _ = s.set_item("moment_hint_editor_v1", "1");
                        }
                        diag::trace("APP", "editor gesture hint dismissed");
                        gesture_hint_seen.set(true);
                    },
                    "{i18n::t(\"hint.dismiss\")}"
                }
            }
        }
        // 失败 toast（failtoast，用户 2026-12-08 裁定去
        // 除原错误徽章浮点）：全局浮层挂 App 根、与页面
        // 同级，有条目才渲染、约 4 秒自动消失。
        failtoast::FailToastOverlay {}
        // 失焦遮屏（锁定批二）：不透明盖全屏，挂 App
        // 根与页面同级、层级最高。
        note_lock_admin::IdleWarnBanner {}
        note_lock_admin::ShieldOverlay {}
    }
}

/// 子页面页头（原版功能页共用：editor-fab 返回 + 紧凑标题胶囊）。
#[component]
fn PageHead(title: String, on_back: EventHandler<()>) -> Element {
    rsx! {
        button {
            class: "editor-fab left",
            // 图标钮无障碍名（批 12 P-U7）：与编辑器返回钮
            // 同键 editor.back_aria。
            aria_label: "{i18n::t(\"editor.back_aria\")}",
            onclick: move |_| on_back.call(()),
            span { dangerous_inner_html: "{icons::back_markup()}" }
        }
        div {
            class: "page-title compact",
            style: "visibility:visible;opacity:1;pointer-events:none;",
            "{title}"
        }
    }
}

/// 图片页（2026-11-24 由编辑页浮层改独立页面，用户拍
/// 板）：与列表/编辑/设置同级——页头复用 PageHead（返
/// 回钮样式/位置、标题位置与其它页一致），标题 = 图
/// 片文件名（按 fileId 查附件清单真实名；无名/无附件
/// 来源时兜底 imgpage.untitled）。尺寸口径（用户
/// 2026-11-24 14:05 真机改判，覆盖同日早先的自然尺寸
/// 1:1 口径）：按相册/系统备忘录的 fit 口径——整图
/// contain 适配进页头以下的可用区（根层 flex 列定
/// 高、内容区 flex:1），大图只缩小、小图不放大，区
/// 内居中、不变形不裁切，几何全在 panels.css 的
/// .img-page/.img-page-content/.img-page-img 三规则。
/// 根色与其它页同口径：本页在场时 App 派生为
/// None、回落根页面色。进出打点 IMGPAGE：open 行带
/// 文件名与自然尺寸（图就绪后回读 naturalWidth/
/// Height），close 行在返回钮点击时记（出场态
/// closing 渲染不重复记）。
/// 缩放查看（用户 2026-11-26 裁定、2026-11-30 明
/// 确含 Web，与原生 ZoomableImageView 同规）：默
/// 认呈现不变（上段 contain 口径），双击/捏合只在
/// 用户手动时触发缩放、缩放后可拖移、再双击/换
/// 图/视口变化/离页复位；状态机单点在 imgzoom.rs，
/// 本组件只接线（量测 eval 回读自然尺寸 + 内容盒
/// 几何、pointer 事件整串入机、transform 呈现）。
/// GIF 走原图 <img> 直呈、浏览器原生播放（imgzoom::
/// is_gif 仅判读打点，不参与呈现分支）。
#[component]
fn ImagePage(
    req: crate::blocks::ImgView,
    manifest: Signal<String>,
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let title_full = crate::blocks::att_name_in_manifest(
        &manifest.read(),
        req.file_id.as_deref().unwrap_or(""),
    )
    .filter(|s| !s.trim().is_empty())
    .unwrap_or_else(|| i18n::t("imgpage.untitled"));
    // 标题呈现截断（用户 2026-11-26 定规、原生已
    // 落；audit_full_20261129 F-1 Web 补齐）：真实
    // 文件名超 12 字只显前 12 字 + …（仅呈现、单
    // 行不折行）；IMGPAGE open 行记全名（下方 hook
    // 内的 title_full 克隆），与原生逐值对齐。置
    // 于 hook 前（纯计算、无依赖；§39 F-1 的段窗
    // 口径亦要求其落在函数前段）。
    let title = if title_full.chars().count() > 12 {
        let mut s: String = title_full.chars().take(12).collect();
        s.push('…');
        s
    } else {
        title_full.clone()
    };
    // 缩放状态机（imgzoom.rs 单点）与内容盒原点
    // （client 坐标 → 视口坐标的换算基点，随量测
    // 通道更新）。
    let mut zoom = use_signal(crate::imgzoom::ImgZoom::new);
    let mut view_origin = use_signal(|| (0.0, 0.0));
    // 双击切换的过渡动画开关（手势连续缩放/拖移
    // 时关、双击落定时开，见 panels.css .zoom-anim）。
    let mut zoom_anim = use_signal(|| false);
    {
        let title = title_full.clone();
        let gif_src = req.src.clone();
        use_hook(move || {
            if closing {
                return;
            }
            spawn(async move {
                let mut eval = document::eval(
                    "const img = document.querySelector('.img-page-img'); \
                     const box = document.querySelector('.img-page-content'); \
                     if (!img || !box) { dioxus.send(JSON.stringify({t:'none'})); } \
                     else { \
                       const view = () => { const r = box.getBoundingClientRect(); return {vw: box.clientWidth, vh: box.clientHeight, ox: r.left, oy: r.top}; }; \
                       const sendView = () => { if (!document.contains(img)) { window.removeEventListener('resize', sendView); return; } dioxus.send(JSON.stringify(Object.assign({t:'view'}, view()))); }; \
                       const sendGeo = () => dioxus.send(JSON.stringify(Object.assign({t:'geo', nat:[img.naturalWidth, img.naturalHeight]}, view()))); \
                       if (img.complete && img.naturalWidth > 0) { sendGeo(); } \
                       else { img.addEventListener('load', sendGeo, { once: true }); \
                              img.addEventListener('error', () => dioxus.send(JSON.stringify({t:'error'})), { once: true }); } \
                       window.addEventListener('resize', sendView); \
                     }",
                );
                // open 打点只记一次（首个终局消息：
                // geo/error/none，与旧单次 recv 的
                // nat=WxH/error/none 逐值同口径）；
                // 其后 geo/view 消息只喂状态机几何。
                let mut logged = false;
                let mut nat = (0.0, 0.0);
                loop {
                    let Ok(msg) = eval.recv::<String>().await else {
                        break;
                    };
                    // 自产固定协议的定形解析（img-
                    // zoom::parse_geo_msg，不引通用
                    // JSON 解析）；协议外消息跳过。
                    let Some(g) = crate::imgzoom::parse_geo_msg(&msg) else {
                        continue;
                    };
                    match g.kind {
                        crate::imgzoom::GeoKind::Geo => {
                            if let Some(n) = g.nat {
                                nat = n;
                            }
                            view_origin.set((g.ox, g.oy));
                            zoom.write().set_geometry(g.vw, g.vh, nat.0, nat.1);
                            if !logged {
                                logged = true;
                                diag::trace(
                                    "IMGPAGE",
                                    &format!(
                                        "open name={title} nat={}x{}",
                                        nat.0 as i64, nat.1 as i64
                                    ),
                                );
                                if crate::imgzoom::is_gif(&title, &gif_src) {
                                    diag::trace(
                                        "IMGPAGE",
                                        &format!("gif name={title}"),
                                    );
                                }
                            }
                        }
                        crate::imgzoom::GeoKind::View => {
                            view_origin.set((g.ox, g.oy));
                            zoom.write().set_geometry(g.vw, g.vh, nat.0, nat.1);
                        }
                        crate::imgzoom::GeoKind::Error
                        | crate::imgzoom::GeoKind::NoImg => {
                            if !logged {
                                logged = true;
                                let kind = if g.kind == crate::imgzoom::GeoKind::Error {
                                    "error"
                                } else {
                                    "none"
                                };
                                diag::trace(
                                    "IMGPAGE",
                                    &format!("open name={title} nat={kind}"),
                                );
                            }
                        }
                        crate::imgzoom::GeoKind::Other => {}
                    }
                }
            });
        });
    }
    let content_class = if closing {
        "page-content page-slide-out page-content-standard img-page-content"
    } else {
        "page-content page-slide-in page-content-standard img-page-content"
    };
    let content_class = if *zoom_anim.read() {
        format!("{content_class} zoom-anim")
    } else {
        content_class.to_string()
    };
    // 双击切换的回效消费（过渡动画 + 打点）；连
    // 续手势回 None 不经此路。
    let mut apply_fx = move |fx: crate::imgzoom::Fx| match fx {
        crate::imgzoom::Fx::ZoomIn => {
            zoom_anim.set(true);
            diag::trace("IMGPAGE", &format!("zoom in z={:.2}", zoom.read().z()));
        }
        crate::imgzoom::Fx::Reset => {
            zoom_anim.set(true);
            diag::trace("IMGPAGE", "zoom reset");
        }
        crate::imgzoom::Fx::None => {}
    };
    rsx! {
        div { class: "img-page",
            PageHead {
                title,
                on_back: move |_| {
                    if !closing {
                        diag::trace("IMGPAGE", "close");
                    }
                    on_back.call(());
                },
            }
            div {
                class: "{content_class}",
                // 手势整串单入口：pointer 事件（触摸
                // 与鼠标同路）全入状态机；浏览器侧由
                // .img-page-content 的 touch-action:
                // none 掐断自身捏合/滚动与兼容回声，
                // 双击识别在状态机内以点按链判定（不
                // 依赖 dblclick 合成）。
                onpointerdown: move |e: Event<PointerData>| {
                    zoom_anim.set(false);
                    // client 坐标 → 视口坐标（减内
                    // 容盒原点，与 imgzoom 口径对齐；
                    // 下同）。
                    let (ox, oy) = *view_origin.read();
                    let p = e.data.client_coordinates();
                    zoom.write().pointer_down(
                        e.data.pointer_id(),
                        p.x - ox,
                        p.y - oy,
                        js_sys::Date::now(),
                    );
                },
                onpointermove: move |e: Event<PointerData>| {
                    let (ox, oy) = *view_origin.read();
                    let p = e.data.client_coordinates();
                    zoom.write().pointer_move(
                        e.data.pointer_id(),
                        p.x - ox,
                        p.y - oy,
                    );
                },
                onpointerup: move |e: Event<PointerData>| {
                    let (ox, oy) = *view_origin.read();
                    let p = e.data.client_coordinates();
                    let fx = zoom.write().pointer_up(
                        e.data.pointer_id(),
                        p.x - ox,
                        p.y - oy,
                        js_sys::Date::now(),
                    );
                    apply_fx(fx);
                },
                onpointercancel: move |e: Event<PointerData>| {
                    zoom.write().pointer_cancel(e.data.pointer_id());
                },
                // 鼠标拖移时掐浏览器原生图片拖拽
                // （幽灵图会打断 pointer 链）。
                ondragstart: move |e: Event<DragData>| e.prevent_default(),
                img {
                    class: "img-page-img",
                    src: "{req.src}",
                    style: format!("transform:{};", zoom.read().transform()),
                }
            }
        }
    }
}

/// 日志分类的显示名（Diag 页分类行现值、分类选
/// 项与当日摘要行共用）：title_key 认 diag 分类
/// 表行（CATEGORY_TABLE 单源），渲染不自持键表。
fn diag_category_label(f: diag::CategoryFilter) -> String {
    i18n::t(f.title_key())
}

/// 诊断页（2026-11-25 改版；2026-12-27 用户四条）：
/// 本页自上而下：设置卡（自动删除行+说明；日志分类
/// 行——全部/应用/扩展/警告/错误五档，存偏好、统一
/// 控当日摘要/当天预览/视窗页显示过滤，预览胶囊已
/// 删；详细日志行+说明；导出全部日志行，详细日志
/// 项下方同卡）、当日摘要卡（全部显四分类数量与最
/// 近新增，选分类只显该分类）、当天日志卡（绿字黑
/// 底，整卡可点进视窗页）、历史归档区（日期卡点进
/// 视窗页）。离页态口径与同级页一致（内容层 slide、
/// 根层与 PageHead 静止，D-1 收敛）。
#[component]
fn DiagView(
    closing: bool,
    on_back: EventHandler<()>,
    on_open_log: EventHandler<diag::LogViewReq>,
) -> Element {
    let mut autodel = use_signal(diag::autodel_enabled);
    // 开启自动删除确认态：Some(将立即删除的过期归
    // 档份数)；关闭不确认、开启先报份数再落偏好。
    let mut autodel_confirm = use_signal(|| Option::<usize>::None);
    // trace 流水档开关（波次 2 Diag 分级，默认关）：
    // 与自动删除行同形态，切换经 set_trace_enabled
    // 落偏好 + 记决策行（原生 Diag 页同行）。
    let mut trace_on = use_signal(diag::trace_enabled);
    // 日志分类单维（全部/应用/扩展/警告/错误）：
    // 同一引擎筛选，偏好与视窗页共用，预览不再
    // 另设胶囊。
    let mut category = use_signal(diag::category_filter);
    let mut category_open = use_signal(|| false);
    // 归档表/当天正文的刷新计次：开关切换（可能清归
    // 档）与分类切换后自增，驱动本页重算快照。
    let mut tick = use_signal(|| 0u32);
    let _ = tick.read();
    let autodel_on = *autodel.read();
    let trace_is_on = *trace_on.read();
    let cur_category = *category.read();
    let category_name = diag_category_label(cur_category);
    let archives = diag::archives();
    let all_today = diag::lines();
    let summaries = diag::category_summaries(&all_today, cur_category);
    let today_lines = diag::filter_lines_category(
        &all_today, cur_category);
    // 当天卡只呈摘要预览（末 8 行）：全文进
    // 视窗页；卡面不整卡可点，滚动/选字手势
    // 不被抢，打开认显式按钮。
    let today_text = if today_lines.is_empty() {
        i18n::t("diag.empty")
    } else {
        let start = today_lines.len().saturating_sub(8);
        today_lines[start..].join("\n")
    };
    let today_count = today_lines.len().to_string();
    let content_class = if closing {
        "page-content cq page-content-terminal page-slide-out"
    } else {
        "page-content cq page-content-terminal page-slide-in"
    };
    rsx! {
        div { class: "diag-page",
            PageHead { title: i18n::t("diag.title"), on_back }
            div { class: "{content_class}",
                // 双栏分组（线 AI）：左设置卡+当天、右历史；容器查询
                // 平衡多列（panels.css .diag-groups，线 CV），窄档单列不变。
                div { class: "diag-groups",
                div { class: "diag-main",
                // 设置卡：自动删除行 + 说明、等级行 +
                // 展开的四档选项（行/卡形态全走设置页既
                // 有 .backup-card/.set-row/.seg-btn 口径）。
                div { class: "backup-card",
                    div { class: "set-row",
                        div { class: "item-left",
                            div { class: "item-title",
                                span { class: "item-title-text", "{i18n::t(\"diag.autodel\")}" }
                            }
                        }
                        button {
                            class: "editor-column-toggle-track",
                            role: "switch",
                            aria_checked: "{autodel_on}",
                            aria_label: "{i18n::t(\"diag.autodel\")}",
                            onclick: move |_| {
                                let on = !*autodel.read();
                                if on {
                                    autodel_confirm
                                        .set(Some(diag::autodel_expired_count()));
                                    return;
                                }
                                diag::set_autodel(on);
                                autodel.set(on);
                                let t = *tick.read();
                                tick.set(t.wrapping_add(1));
                            },
                            span { class: "editor-column-toggle-knob" }
                        }
                    }
                    div { class: "diag-note", "{i18n::t(\"diag.autodel_note\")}" }
                    div { class: "about-div" }
                    div {
                        class: "set-row",
                        role: "button",
                        tabindex: "0",
                        aria_expanded: if *category_open.read() { "true" } else { "false" },
                        onclick: move |_| {
                            let open = *category_open.read();
                            category_open.set(!open);
                        },
                        onkeydown: move |e: Event<KeyboardData>| {
                            if crate::settings::is_activate_key(&e) {
                                e.prevent_default();
                                let open = *category_open.read();
                                category_open.set(!open);
                            }
                        },
                        div { class: "item-left",
                            div { class: "item-title",
                                span { class: "item-title-text", "{i18n::t(\"diag.category\")}" }
                            }
                        }
                        span { class: "diag-category-value", "{category_name}" }
                        crate::icons::RowChevron { expanded: *category_open.read() }
                    }
                    if *category_open.read() {
                        div { class: "diag-category-opts",
                            div { class: "seg-row", role: "group", aria_label: "{i18n::t(\"diag.category\")}",
                                for f in diag::CategoryFilter::all() {
                                    button {
                                        class: if cur_category == f { "seg-btn sel" } else { "seg-btn" },
                                        key: "{f.key()}",
                                        aria_pressed: if cur_category == f { "true" } else { "false" },
                                        onclick: move |_| {
                                            diag::set_category_filter(f);
                                            category.set(f);
                                            category_open.set(false);
                                            let t = *tick.read();
                                            tick.set(t.wrapping_add(1));
                                        },
                                        "{diag_category_label(f)}"
                                    }
                                }
                            }
                        }
                    }
                    div { class: "about-div" }
                    div { class: "set-row",
                        div { class: "item-left",
                            div { class: "item-title",
                                span { class: "item-title-text", "{i18n::t(\"diag.trace\")}" }
                            }
                        }
                        button {
                            class: "editor-column-toggle-track",
                            role: "switch",
                            aria_checked: "{trace_is_on}",
                            aria_label: "{i18n::t(\"diag.trace\")}",
                            onclick: move |_| {
                                let on = !*trace_on.read();
                                diag::set_trace_enabled(on);
                                trace_on.set(on);
                                let t = *tick.read();
                                tick.set(t.wrapping_add(1));
                            },
                            span { class: "editor-column-toggle-knob" }
                        }
                    }
                    div { class: "diag-note", "{i18n::t(\"diag.trace_note\")}" }
                    div { class: "about-div" }
                    // 导出全部日志行（用户四条之二）：
                    // 并入自动删除同卡、详细日志项下方；
                    // 导出恒全量不认分类（diag::export_all）。
                    div { class: "set-row",
                        role: "button",
                        tabindex: "0",
                        onclick: move |_| diag::export_all(),
                        onkeydown: move |e: Event<KeyboardData>| {
                            if crate::settings::is_activate_key(&e) {
                                e.prevent_default();
                                diag::export_all();
                            }
                        },
                        div { class: "item-left",
                            div { class: "item-title",
                                span { class: "item-title-text", "{i18n::t(\"diag.export_all\")}" }
                            }
                            div { class: "item-meta", "{i18n::t(\"diag.export_all_sub\")}" }
                        }
                        span { class: "diag-category-value", "{i18n::t(\"diag.export\")}" }
                    }
                }
                div { class: "page-gap" }
                div { class: "section-header diag-today-head", "{i18n::t(\"diag.today\")}" }
                // 当日摘要卡（用户四条之三）：认日志
                // 分类——全部四行详情，选分类只一行；
                // 每行数量 + 最近新增时刻（无行显
                // 暂无新增，不造时刻）。
                div { class: "backup-card diag-summary-card",
                    for sum in summaries.iter() {
                        div { class: "set-row diag-summary-row",
                            key: "{sum.category.key()}",
                            div { class: "item-left",
                                div { class: "item-title",
                                    span { class: "item-title-text", "{diag_category_label(sum.category)}" }
                                }
                            }
                            span { class: "diag-category-value",
                                if let Some(when) = &sum.latest {
                                    "{i18n::tf(\"diag.summary_detail\", &[(\"count\", &sum.count.to_string()), (\"when\", when)])}"
                                } else {
                                    "{i18n::tf(\"diag.summary_detail_none\", &[(\"count\", &sum.count.to_string())])}"
                                }
                            }
                        }
                    }
                }
                div { class: "page-gap" }
                // 当天卡摘要：绿字黑底末行预览 + 条数
                // + 显式查看按钮；卡面可滚动选字、不
                // 整卡可点抢手势。空态加 is-empty。
                div {
                    class: if today_lines.is_empty() { "diag-body diag-today is-empty" } else { "diag-body diag-today" },
                    "{today_text}"
                }
                div { class: "diag-today-foot",
                    span { class: "diag-category-value",
                        "{i18n::tf(\"diag.today_summary\", &[(\"count\", &today_count)])}"
                    }
                    button {
                        class: "diag-open-btn",
                        onclick: move |_| {
                            on_open_log.call(diag::LogViewReq {
                                stamp: diag::now_stamp(),
                                lines: diag::lines(),
                            });
                        },
                        "{i18n::t(\"diag.open_log\")}"
                    }
                }
                }
                div { class: "diag-side",
                div { class: "page-gap" }
                div { class: "section-header diag-history-head", "{i18n::t(\"diag.history\")}" }
                if archives.is_empty() {
                    // 历史空态入卡（双列 S+M）：裸文案
                    // 收进 backup-card，与归档日期卡
                    // 同面同列宽。
                    div { class: "backup-card diag-empty-card",
                        div { class: "diag-empty", "{i18n::t(\"diag.empty\")}" }
                    }
                } else {
                    // 日期卡片纵列（feat_diag_archive_
                    // date_cards，用户 2026-11-29 改判，
                    // 取代胶囊流）：一行一卡，新→旧（存
                    // 储序倒置）——左 = 冻结时刻「YYYY-
                    // MM-DD HH:mm」、右 = 当日总计条数
                    // （core count_label 紧缩单点，与计
                    // 数同源 a.lines.len()）；点入视窗页
                    // 语义不变（req 同 a）。
                    div { class: "diag-archives",
                        for a in archives.iter().rev() {
                            button {
                                class: "diag-archive-card",
                                key: "{a.at}",
                                onclick: {
                                    let req = diag::LogViewReq {
                                        stamp: diag::stamp_of(a.at),
                                        lines: a.lines.clone(),
                                    };
                                    move |_| on_open_log.call(req.clone())
                                },
                                span { class: "diag-archive-date", "{diag::stamp_of(a.at)}" }
                                span { class: "diag-archive-count", "{moment_core::count_label(a.lines.len() as u64)}" }
                            }
                        }
                    }
                }
                }
                }
            }
            if let Some(n) = *autodel_confirm.read() {
                div { class: "backup-modal-scrim",
                    onclick: move |_| autodel_confirm.set(None),
                    onmounted: move |_| {
                        let _ = document::eval(
                            "const el = document.querySelector('.backup-modal'); if (el) el.focus();",
                        );
                    },
                    div { class: "backup-modal",
                        role: "alertdialog",
                        aria_modal: "true",
                        tabindex: -1,
                        onclick: move |e| e.stop_propagation(),
                        onkeydown: move |e: Event<KeyboardData>| {
                            if e.key() == Key::Escape {
                                e.prevent_default();
                                autodel_confirm.set(None);
                            }
                        },
                        div { class: "backup-modal-title",
                            "{i18n::t(\"diag.autodel\")}"
                        }
                        div { class: "backup-modal-msg",
                            "{i18n::tf(\"diag.autodel_confirm\", &[(\"n\", &n.to_string())])}"
                        }
                        div { class: "backup-modal-actions",
                            button {
                                class: "backup-btn danger-solid",
                                onclick: move |_| {
                                    autodel_confirm.set(None);
                                    diag::set_autodel(true);
                                    autodel.set(true);
                                    let t = *tick.read();
                                    tick.set(t.wrapping_add(1));
                                },
                                "{i18n::t(\"diag.autodel_confirm_btn\")}"
                            }
                            button {
                                class: "backup-btn secondary",
                                onclick: move |_| autodel_confirm.set(None),
                                "{i18n::t(\"action.cancel\")}"
                            }
                        }
                    }
                }
            }
        }
    }
}

/// 日志视窗页（2026-11-25 新增，与图片页同级）：顶部
/// 区 = 返回钮 + 标题「YYYY-MM-DD HH:mm.log」+ 导出钮
/// （PageHead 承担返回与标题、导出钮同位右上，走
/// panels.css 全局类）；正文 = 该份日志全量行经日志
/// 分类过滤后的绿字黑底终端卡（与当天卡同款 .diag-
/// body、纵向撑满可滚动）。导出走系统分享链（diag::
/// export_log：File → canShare → share、下载兜底、结
/// 局记 DIAG export 结果行），导出内容为全量行、不
/// 受分类过滤（取证口径）。返回经 go_back 回 Diag 页
/// （DiagView 重挂时自偏好与存储现读现算，状态自洽）。
#[component]
fn DiagLogPage(
    req: diag::LogViewReq,
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    // 视窗页搜索/复制：搜索在分类过滤之上按
    // 子串筛行（不分大小写），复制认当前显
    // 示行；导出恒全量不受两者影响（页内明
    // 说）。正文可滚动选字、不抢手势。
    let mut query = use_signal(String::new);
    let mut copied = use_signal(|| false);
    let q = query.read().trim().to_lowercase();
    let shown: Vec<String> = diag::filter_lines_category(
        &req.lines, diag::category_filter())
        .into_iter()
        .filter(|line| {
            q.is_empty() || line.to_lowercase().contains(&q)
        })
        .collect();
    let body = if shown.is_empty() {
        if q.is_empty() {
            i18n::t("diag.empty")
        } else {
            i18n::t("diag.search_empty")
        }
    } else {
        shown.join("\n")
    };
    let copy_text = shown.join("\n");
    let title = format!("{}.log", req.stamp);
    let export_stamp = req.stamp.clone();
    let export_lines = req.lines.clone();
    let content_class = if closing {
        "page-content page-slide-out page-content-terminal diag-log-content"
    } else {
        "page-content page-slide-in page-content-terminal diag-log-content"
    };
    rsx! {
        div { class: "diag-log-page",
            PageHead { title, on_back }
            button {
                class: "diag-export-btn",
                // 图标钮无障碍名：文本退场后 diag.export
                // 只作 aria-label（与返回钮同口径）。
                aria_label: "{i18n::t(\"diag.export\")}",
                onclick: move |_| diag::export_log(&export_stamp, &export_lines),
                // 复用图标集既有 export（编辑器导出菜单
                // 同名同形），不新增图标。
                icons::Icon {
                    name: "export".to_string(),
                    size: 22,
                    stroke_width: "2.2".to_string(),
                    stroke: "currentColor".to_string(),
                }
            }
            div { class: "{content_class}",
                div { class: "diag-toolbar",
                    div { class: "guide-search diag-search",
                        input {
                            r#type: "search",
                            placeholder: "{i18n::t(\"tool.diag_search\")}",
                            aria_label: "{i18n::t(\"tool.diag_search\")}",
                            value: "{query}",
                            oninput: move |e| {
                                query.set(e.value());
                                copied.set(false);
                            },
                        }
                    }
                    button {
                        class: "diag-open-btn",
                        disabled: shown.is_empty(),
                        onclick: move |_| {
                            let text = copy_text.clone();
                            spawn(async move {
                                let js = format!(
                                    "navigator.clipboard.writeText({}).then(()=>dioxus.send(true)).catch(()=>dioxus.send(false))",
                                    serde_json::to_string(&text)
                                        .unwrap_or_else(|_| "\"\"".to_string())
                                );
                                let mut eval = document::eval(&js);
                                if let Ok(true) =
                                    eval.recv::<bool>().await
                                {
                                    copied.set(true);
                                }
                            });
                        },
                        if *copied.read() {
                            "{i18n::t(\"diag.copied\")}"
                        } else {
                            "{i18n::t(\"edit.copy\")}"
                        }
                    }
                }
                div { class: "diag-note diag-export-note",
                    "{i18n::t(\"diag.export_full_note\")}"
                }
                div {
                    class: if shown.is_empty() { "diag-body diag-fill is-empty" } else { "diag-body diag-fill" },
                    "{body}"
                }
            }
        }
    }
}

/// 语言设置（仿 Telegram）：点选语言 → 按需下载语言包 →
/// 立即应用；内置 zh-CN 不需下载；已下载的包缓存在本机。
/// 行结构沿用原版设置页的 .list-item。
#[component]
fn LanguageView(
    /// 离页态（Nav::go_back 出场窗口），语义同 DiagView 的 closing。
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let mut busy = use_signal(|| Option::<String>::None);
    let mut failed = use_signal(|| false);
    let cur = i18n::current();
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    rsx! {
        div { class: "page-root",
            PageHead { title: i18n::t("lang.title"), on_back }
            div { class: "{content_class} cq",
                div { class: "list-group lang-group",
                    // 行序认 settingsRows languageList 段（骨架分期四）：
                    // followSystem 为原生独有行 Web 不假行，
                    // languageChoices 逐语言展开。
                    for srow in crate::settings::settings_rows("language", "languageList") {
                    if srow.kind == "choiceList" {
                    for lang in i18n::LANGS {
                        {
                            let code = lang.code.to_string();
                            let is_cur = code == cur;
                            let state = if is_cur {
                                i18n::t("lang.active")
                            } else if busy.read().as_deref() == Some(code.as_str()) {
                                i18n::t("lang.downloading")
                            } else if code == i18n::DEFAULT_LANG {
                                i18n::t("lang.builtin")
                            } else if i18n::is_downloaded(&code) {
                                i18n::t("lang.downloaded")
                            } else {
                                i18n::t("lang.download")
                            };
                            // 键盘可达（批三）：整行
                            // role=button 入 Tab 序，
                            // Enter/Space 与点按同动作；
                            // 当前语言 aria-current。
                            let activate = {
                                let code = code.clone();
                                move || {
                                    // 防并发（批四）：下载在飞
                                    // 时其余行不另起下载，busy
                                    // 单写者不被覆盖（点按/键盘同门）。
                                    if busy.read().is_some() {
                                        return;
                                    }
                                    if i18n::current() == code {
                                        // 同语言跳过记行（feat_web_diag_decision_coverage）。
                                        diag::log("LANG", &format!("apply {code} skipped: already current src=i18n"));
                                        return;
                                    }
                                    failed.set(false);
                                    busy.set(Some(code.clone()));
                                    let code2 = code.clone();
                                    spawn(async move {
                                        match i18n::apply_lang(&code2).await {
                                            Ok(()) => busy.set(None),
                                            Err(_) => {
                                                // 失败记行在 apply_lang
                                                // 单点（i18n.rs），此处
                                                // 只管 UI 态，不双写。
                                                busy.set(None);
                                                failed.set(true);
                                            }
                                        }
                                    });
                                }
                            };
                            let act_click = activate.clone();
                            let row_busy = busy.read().is_some();
                            rsx! {
                                div {
                                    class: if row_busy && busy.read().as_deref() != Some(code.as_str()) { "list-item lang-row-busy" } else { "list-item" },
                                    key: "{code}",
                                    role: "button",
                                    tabindex: "0",
                                    aria_current: if is_cur { "true" } else { "false" },
                                    onclick: move |_| { let mut a = act_click.clone(); a(); },
                                    onkeydown: move |e: Event<KeyboardData>| {
                                        if crate::settings::is_activate_key(&e) {
                                            e.prevent_default();
                                            let mut a = activate.clone(); a();
                                        }
                                    },
                                    span { class: "lang-badge lang-badge-{lang.badge}", aria_hidden: "true", "{lang.badge}" }
                                    div { class: "item-left",
                                        div { class: "item-title",
                                            span { class: "item-title-text", style: "max-width:100%;", "{lang.native}" }
                                        }
                                        div { class: "item-meta", "{lang.english}" }
                                    }
                                    div { class: if is_cur { "lang-state cur" } else { "lang-state" },
                                        if busy.read().as_deref() == Some(code.as_str()) {
                                            span { class: "lang-spinner", aria_hidden: "true" }
                                        }
                                        "{state}"
                                    }
                                }
                            }
                        }
                    }
                    } else {
                        { crate::settings::settings_note_unknown(srow.key, "language"); rsx! {} }
                    }
                    }
                }
                if *failed.read() {
                    div { class: "empty-tip", "{i18n::t(\"lang.failed\")}" }
                }
            }
        }
    }
}
