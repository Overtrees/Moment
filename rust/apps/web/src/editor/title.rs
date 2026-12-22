//! 标题胶囊：显示口径、静态壳与返回前的标题失焦接线。
//!
//! 标题编辑会话（文本、胶囊宽、光标、提交）全归
//! title_controller::TitleController 所有。本文件的
//! TitleCapsule 只是挂载壳：props 只有备忘 id、初始标题、
//! meta 文案与两个会话回调（提交/会话开关）；挂载后标题
//! 子树退出 VDOM 托管——无动态 class、无 Dioxus 合成事
//! 件，标题元素是原生 <input type="text">（用户口径重
//! 构，见 title_controller 模块注）。input 的 value 绝
//! 不进 vnode：壳因 meta 文案变化重执行时，框架解释器
//! 会把 vnode 的 value 按挂载快照重写进元素（setAttribute
//! 路径实测踩到：编辑提交后点正文，显示被打回旧标题），
//! 故初始显示值由 Controller 在 attach 时写入、其后全
//! 归控制器就地读写，vnode 只管结构与静态属性。壳以
//! memo_id 为 key（调用点），换篇即整壳重挂、控制器随
//! 之新建。

use super::title_controller::TitleController;
use super::*;

/// 标题截断位数（大屏动态尺寸，用户 2026-12-09 裁定
/// 与 iOS 同逻辑）：与 tokens.css --chrome-scale 分档
/// 同谓词同值——窗宽 ≥1000 且高 ≥560 为 18、≥700
/// 且高 ≥560 为 14、其余 10（iOS titleLimit 同账）。
pub(super) fn title_limit() -> usize {
    let (w, h) = web_sys::window()
        .map(|win| {
            (
                win.inner_width().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
                win.inner_height().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
            )
        })
        .unwrap_or((0.0, 0.0));
    if w >= 1000.0 && h >= 560.0 {
        18
    } else if w >= 700.0 && h >= 560.0 {
        14
    } else {
        10
    }
}

/// 标题显示口径（原版 editor.js）：空标题显示「无标题」，
/// 超截断位数加省略号（仅非编辑态显示用，位数见
/// title_limit 大屏分档）。
pub(super) fn display_title_of(raw: &str) -> String {
    let limit = title_limit();
    if raw.is_empty() {
        crate::i18n::t("editor.untitled")
    } else if raw.chars().count() > limit {
        format!("{}…", raw.chars().take(limit).collect::<String>())
    } else {
        raw.to_string()
    }
}

/// 返回/菜单动作前同步拉取标题提交（标题不保存根治）：
/// 旧路靠 blur() 派发事件间接提交，WKWebView 焦点/相位
/// 脱同步时 typed 文本永不进标题信号。现直接读 DOM
/// input 现值（仅聚焦编辑态，Idle 展示值截断/占位不
/// 读），trim 后交调用方写标题信号——保存不依赖平台
/// 焦点事件时序。空值写空串，字面量「无标题」只作展
/// 示、永不入数据。返回 None = 非编辑态无待提交文本。
pub(super) fn flush_title_dom() -> Option<String> {
    let doc = web_sys::window().and_then(|w| w.document())?;
    let el = doc.get_element_by_id("editor-title-text")?;
    let active = doc.active_element()?;
    if active != el {
        return None;
    }
    let input: &web_sys::HtmlInputElement = el.unchecked_ref();
    let v = input.value().trim().to_string();
    crate::diag::log(
        "EDIT",
        &format!("title flush len={} src=title", v.chars().count()),
    );
    let html: &web_sys::HtmlElement = el.unchecked_ref();
    let _ = html.blur();
    Some(v)
}

/// 标题坞静态壳：胶囊/输入/meta 的一次性渲染 +
/// Controller 的挂载/卸载接线。input 不带 value 属性渲
/// 染（见模块注），初始显示值由 Controller attach 时按
/// 显示口径写入。
#[component]
pub(super) fn TitleCapsule(
    memo_id: String,
    initial_title: String,
    meta_line: String,
    on_commit: EventHandler<String>,
    on_session: EventHandler<bool>,
) -> Element {
    let _ = &memo_id; // key 在调用点消费，本字段仅作 props 完整性
    let holder = use_hook(|| std::rc::Rc::new(std::cell::RefCell::new(None::<TitleController>)));
    {
        let holder = holder.clone();
        let committed0 = initial_title.clone();
        use_effect(move || {
            let c = TitleController::attach(committed0.clone(), on_commit, on_session);
            *holder.borrow_mut() = c;
        });
    }
    use_drop({
        let holder = holder.clone();
        move || {
            if let Some(c) = holder.borrow_mut().take() {
                c.detach();
            }
        }
    });
    rsx! {
        div { class: "editor-title-capsule",
            input {
                id: "editor-title-text",
                class: "editor-title-input",
                r#type: "text",
                "aria-label": "{crate::i18n::t(\"editor.untitled\")}",
                "enterkeyhint": "done",
                autocomplete: "off",
                spellcheck: "false",
            }
            div { class: "editor-title-meta", "{meta_line}" }
        }
    }
}
