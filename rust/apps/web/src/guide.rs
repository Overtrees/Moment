//! 使用指南页（Web，四组+搜索，2026-12-26 指南
//! 审计并入方案 A）：编辑与排版/导出与分享/
//! Moment 扩展/快捷与手势；搜索认标题+正文五语；
//! 图标无框分类色与 iOS 同体系。Web 专属文案键
//! （guide.s5_web_body 等）如实 Web 形态保留。

use dioxus::prelude::*;

use crate::diag;
use crate::i18n;
use crate::icons;
use crate::settings::GESTURE_ROWS;

/// 条目语义色（2026-12-27 全页适配，与 iOS
/// GuideCatalog entryColor 同账）：认功能本色，
/// 给语义色类名（base.css .icon-tone-*）不走内联。
fn guide_icon_color(anchor: &str) -> &'static str {
    match anchor {
        "backup" | "queue" | "continued" => "icon-tone-data",
        "recycle" | "slash" | "quick" => "icon-tone-diag",
        "note-lock" | "first" => "icon-tone-safe",
        "cards" => "icon-tone-plugin",
        "columns" => "icon-tone-data",
        "extensions" | "shortcuts" | "notify"
        | "offline-shortcuts" => "icon-tone-connect",
        "official-plugins" => "icon-tone-plugin",
        "plugin-permissions" | "uidrive-diag" => "icon-tone-warn",
        _ => "icon-tone-create",
    }
}

#[component]
pub(crate) fn GuideView(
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
    let mut query = use_signal(String::new);
    // 四组目录（锚点 id, 图标名, 标题键, 正文键）；
    // 第四组尾接手势行（GESTURE_ROWS 单源）。
    let groups: [(&str, &[(&str, &str, &str, &str)]); 4] = [
        (
            "guide.g1_title",
            &[
                ("first", "edit", "guide.first_title", "guide.first_body"),
                ("edit", "edit", "guide.s1_title", "guide.s1_body"),
                ("slash", "keyboard", "guide.s2_title", "guide.s2_body"),
                ("cards", "image", "guide.s3_title", "guide.s3_body"),
                ("columns", "columns", "guide.s4_title", "guide.s4_body"),
            ],
        ),
        (
            "guide.g2_title",
            &[
                ("export-card", "export", "guide.s5_title", "guide.s5_web_body"),
                ("backup", "export", "guide.backup_title", "guide.backup_body"),
                ("recycle", "del", "guide.recycle_title", "guide.recycle_body"),
                ("note-lock", "lock", "guide.lock_title", "guide.lock_body"),
            ],
        ),
        (
            "guide.g3_title",
            &[
                ("extensions", "link", "guide.s6_title", "guide.s6_web_body"),
                ("plugin-permissions", "lock", "guide.s6b_title", "guide.s6b_web_body"),
                ("official-plugins", "code", "guide.s6c_title", "guide.s6c_body"),
                ("queue", "clock", "guide.queue_title", "guide.queue_web_body"),
                ("shortcuts", "clock", "guide.shortcuts_title", "guide.shortcuts_web_body"),
                ("notify", "clock", "guide.notify_title", "guide.notify_web_body"),
                ("continued", "clock", "guide.continued_title", "guide.continued_web_body"),
                ("offline-shortcuts", "link", "guide.s6d_title", "guide.s6d_web_body"),
                ("uidrive-diag", "lock", "guide.s6e_title", "guide.s6e_web_body"),
            ],
        ),
        (
            "guide.g4_title",
            &[("quick", "search", "guide.s7_title", "guide.s7_web_body")],
        ),
    ];
    let q = query().trim().to_lowercase();
    let matches = |title_key: &str, body_key: &str| {
        q.is_empty()
            || i18n::t(title_key).to_lowercase().contains(&q)
            || i18n::t(body_key).to_lowercase().contains(&q)
    };
    rsx! {
        div { class: "guide-page",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_back.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div {
                class: "page-title compact",
                "{i18n::t(\"guide.title\")}"
            }
            div { class: "{content_class} cq",
                div { class: "guide-search",
                    input {
                        placeholder: "{i18n::t(\"guide.search_placeholder\")}",
                        value: "{query()}",
                        oninput: move |e| query.set(e.value()),
                    }
                }
                for (gi, (group_key, rows)) in groups.iter().enumerate() {
                    {
                        let visible: Vec<_> = rows.iter()
                            .filter(|(_, _, t, b)| matches(t, b))
                            .collect();
                        let gesture_visible: Vec<_> = if gi == 3 {
                            GESTURE_ROWS.iter()
                                .filter(|(_, t, b, _)| matches(t, b))
                                .collect()
                        } else {
                            Vec::new()
                        };
                        let group_count = rows.len()
                            + if gi == 3 { GESTURE_ROWS.len() } else { 0 };
                        if visible.is_empty() && gesture_visible.is_empty() {
                            rsx! {}
                        } else {
                            rsx! {
                                div { key: "{group_key}", class: "guide-group",
                                    h2 { class: "section-header section-head-tight",
                                        "{i18n::t(group_key)}"
                                        span { class: "guide-count", "{group_count}" }
                                    }
                                    div { class: "backup-card guide-grid",
                                        for (i, (anchor, icon, title_key, body_key)) in visible.iter().enumerate() {
                                            if i > 0 {
                                                div { class: "about-div" }
                                            }
                                            div { id: "guide-{anchor}", class: "gesture-row guide-row",
                                                span { class: "gesture-icon guide-icon-frameless {guide_icon_color(anchor)}", aria_hidden: "true",
                                                    dangerous_inner_html: "{icons::svg_markup(icon, 20, \"2.5\", \"currentColor\")}" }
                                                div { class: "item-left",
                                                    h3 { class: "gesture-name", "{i18n::t(title_key)}" if *anchor == "first" { span { class: "guide-gesture-marker", "{i18n::t(\"guide.level_beginner\")}" } } }
                                                    div { class: "gesture-desc", "{i18n::t(body_key)}" }
                                                }
                                            }
                                        }
                                        for (icon, name_key, desc_key, color) in gesture_visible.iter() {
                                            div { class: "about-div" }
                                            div { class: "gesture-row guide-row",
                                                span { class: "gesture-icon guide-icon-frameless {color}", aria_hidden: "true",
                                                    dangerous_inner_html: "{icons::svg_markup(icon, 20, \"2.5\", \"currentColor\")}" }
                                                div { class: "item-left",
                                                    div { class: "gesture-name",
                                                        "{i18n::t(name_key)}"
                                                        span { class: "guide-gesture-marker", "{i18n::t(\"guide.gesture_marker\")}" }
                                                    }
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
                if !q.is_empty()
                    && groups.iter().all(|(_, rows)| {
                        rows.iter().all(|(_, _, t, b)| !matches(t, b))
                    })
                    && GESTURE_ROWS.iter().all(|(_, t, b, _)| !matches(t, b))
                {
                    // 搜索空态入卡（双列 S+M）：裸文案
                    // 收进 backup-card，宽档收一列宽。
                    div { class: "backup-card guide-empty-card",
                        div { class: "guide-empty", "{i18n::t(\"guide.no_results\")}" }
                    }
                }
            }
        }
    }
}
