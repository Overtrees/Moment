//! 使用指南页（Web 落地，对齐 iOS MomentUserGuide
//! 三组目录）：设置「使用技巧」组入口进入，三组
//! （编辑与排版/数据与扩展/快捷与手势）纯文本行 +
//! 手势行并入第三组。扩展/导出/快捷三节走 Web 专
//! 属文案键（guide.s5_web_body 等）如实 Web 形态：
//! 本机插件宿主无配对/队列/界面操控，不照搬原生
//! 配对四层口径。宽屏双列卡网格、compact 单列卡
//! （panels.css .guide-grid 容器查询，封顶双列）。

use dioxus::prelude::*;

use crate::diag;
use crate::i18n;
use crate::icons;
use crate::settings::GESTURE_ROWS;

#[component]
pub(crate) fn GuideView(
    /// 离页态（Nav::go_back 出场窗口），语义同 SettingsView。
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    use_hook(move || {
        if !closing {
            diag::log("SET", "guide enter src=settings");
        }
    });
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    // 三组目录（图标名, 标题键, 正文键）；第三组尾接
    // 手势行（与手势速览页同源 GESTURE_ROWS）。
    let groups: [(&str, &[(&str, &str, &str)]); 3] = [
        (
            "guide.g1_title",
            &[
                ("edit", "guide.s1_title", "guide.s1_body"),
                ("keyboard", "guide.s2_title", "guide.s2_body"),
                ("image", "guide.s3_title", "guide.s3_body"),
                ("columns", "guide.s4_title", "guide.s4_body"),
            ],
        ),
        (
            "guide.g2_title",
            &[
                ("export", "guide.s5_title", "guide.s5_web_body"),
                ("link", "guide.s6_title", "guide.s6_web_body"),
            ],
        ),
        (
            "guide.g3_title",
            &[("search", "guide.s7_title", "guide.s7_web_body")],
        ),
    ];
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
                "{i18n::t(\"guide.title\")}"
            }
            div { class: "{content_class} cq",
                for (gi, (group_key, rows)) in groups.iter().enumerate() {
                    div { key: "{group_key}", class: "guide-group",
                        div { class: "section-header section-head-tight", "{i18n::t(group_key)}" }
                        div { class: "backup-card guide-grid",
                            for (i, (icon, title_key, body_key)) in rows.iter().enumerate() {
                                if i > 0 {
                                    div { class: "about-div" }
                                }
                                div { class: "gesture-row guide-row",
                                    span { class: "gesture-icon", dangerous_inner_html: "{icons::svg_markup(*icon, 25, \"2.5\", \"currentColor\")}" }
                                    div { class: "item-left",
                                        div { class: "gesture-name", "{i18n::t(title_key)}" }
                                        div { class: "gesture-desc", "{i18n::t(body_key)}" }
                                    }
                                }
                            }
                            if gi == 2 {
                                for (icon, name_key, desc_key) in GESTURE_ROWS.iter() {
                                    div { class: "about-div" }
                                    div { class: "gesture-row guide-row",
                                        span { class: "gesture-icon", dangerous_inner_html: "{icons::svg_markup(*icon, 25, \"2.5\", \"currentColor\")}" }
                                        div { class: "item-left",
                                            div { class: "gesture-name", "{i18n::t(name_key)}" }
                                            div { class: "gesture-desc", "{i18n::t(desc_key)}" }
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
}
