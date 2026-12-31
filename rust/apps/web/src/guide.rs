//! 使用指南页（Web，四组+搜索，2026-12-26 指南
//! 审计并入方案 A）：编辑与排版/导出与分享/
//! Moment 扩展/快捷与手势；搜索认标题+正文五语；
//! 图标无框分类色与 iOS 同体系。Web 专属文案键
//! （guide.s5_web_body 等）如实 Web 形态保留。
//! 内容块骨架化（2026-12-28 分期四）：组/条目
//! 认 CONTENT_BLOCKS 声明表（块型 entry/gesture、
//! 语义色调类、层级入表，与 iOS GuideSkeleton
//! 同组序同锚点），宿主只排版；手势块认
//! GESTURE_ROWS 单源派生不双写；增删改序只改
//! 表行，未知块型跳过留痕 src=skeleton。

use dioxus::prelude::*;

use crate::diag;
use crate::i18n;
use crate::icons;
use crate::settings::GESTURE_ROWS;

/// 内容块声明（kind 块型键 entry/gesture；
/// tone 为语义色类名 base.css .icon-tone-*，
/// 与 iOS GuideTone 同名同账不走内联）。
#[derive(Clone, Copy)]
struct GuideContentBlock {
    kind: &'static str,
    anchor: &'static str,
    icon: &'static str,
    title_key: &'static str,
    body_key: &'static str,
    level: &'static str,
    tone: &'static str,
}

struct GuideContentGroup {
    title_key: &'static str,
    blocks: &'static [GuideContentBlock],
}

const fn entry(
    anchor: &'static str,
    icon: &'static str,
    title_key: &'static str,
    body_key: &'static str,
    tone: &'static str,
) -> GuideContentBlock {
    GuideContentBlock {
        kind: "entry",
        anchor,
        icon,
        title_key,
        body_key,
        level: "daily",
        tone,
    }
}

/// 指南内容块声明表（skeletonVersion=1）。
const CONTENT_BLOCKS: [GuideContentGroup; 4] = [
    GuideContentGroup {
        title_key: "guide.g1_title",
        blocks: &[
            GuideContentBlock {
                level: "beginner",
                ..entry("first", "edit", "guide.first_title", "guide.first_body", "icon-tone-safe")
            },
            entry("edit", "edit", "guide.s1_title", "guide.s1_body", "icon-tone-create"),
            entry("slash", "keyboard", "guide.s2_title", "guide.s2_body", "icon-tone-diag"),
            entry("cards", "image", "guide.s3_title", "guide.s3_body", "icon-tone-plugin"),
            entry("card-style", "palette", "guide.cardstyle_title", "guide.cardstyle_body", "icon-tone-plugin"),
            entry("columns", "columns", "guide.s4_title", "guide.s4_body", "icon-tone-data"),
        ],
    },
    GuideContentGroup {
        title_key: "guide.g2_title",
        blocks: &[
            entry("export-card", "export", "guide.s5_title", "guide.s5_web_body", "icon-tone-create"),
            entry("backup", "export", "guide.backup_title", "guide.backup_body", "icon-tone-data"),
            entry("recycle", "del", "guide.recycle_title", "guide.recycle_body", "icon-tone-diag"),
            entry("note-lock", "lock", "guide.lock_title", "guide.lock_body", "icon-tone-safe"),
        ],
    },
    GuideContentGroup {
        title_key: "guide.g3_title",
        blocks: &[
            entry("extensions", "link", "guide.s6_title", "guide.s6_web_body", "icon-tone-connect"),
            entry("plugin-permissions", "lock", "guide.s6b_title", "guide.s6b_web_body", "icon-tone-warn"),
            entry("official-plugins", "code", "guide.s6c_title", "guide.s6c_body", "icon-tone-plugin"),
            entry("queue", "clock", "guide.queue_title", "guide.queue_web_body", "icon-tone-data"),
            entry("shortcuts", "clock", "guide.shortcuts_title", "guide.shortcuts_web_body", "icon-tone-connect"),
            entry("notify", "clock", "guide.notify_title", "guide.notify_web_body", "icon-tone-connect"),
            entry("continued", "clock", "guide.continued_title", "guide.continued_web_body", "icon-tone-data"),
            entry("offline-shortcuts", "link", "guide.s6d_title", "guide.s6d_web_body", "icon-tone-connect"),
            entry("uidrive-diag", "lock", "guide.s6e_title", "guide.s6e_web_body", "icon-tone-warn"),
        ],
    },
    GuideContentGroup {
        title_key: "guide.g4_title",
        blocks: &[entry(
            "quick", "search", "guide.s7_title", "guide.s7_web_body", "icon-tone-diag",
        )],
    },
];

/// 手势块派生（GESTURE_ROWS 单源转块型，
/// 锚点认标题键尾段不另造 id）。
fn gesture_blocks() -> Vec<GuideContentBlock> {
    GESTURE_ROWS
        .iter()
        .map(|(icon, name_key, desc_key, color)| GuideContentBlock {
            kind: "gesture",
            anchor: name_key,
            icon,
            title_key: name_key,
            body_key: desc_key,
            level: "daily",
            tone: color,
        })
        .collect()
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
    // 键盘避让（批三）：搜索聚焦软键盘覆盖结果
    // 区，装键盘高监听写 --mn-kb-h 撑底距。
    use_hook(move || crate::settings::kb_watch(true));
    use_drop(move || crate::settings::kb_watch(false));
    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };
    let mut query = use_signal(String::new);
    // 四组认 CONTENT_BLOCKS 声明表；第四组尾接
    // 手势块（GESTURE_ROWS 单源派生）。
    let gestures = gesture_blocks();
    let q = query().trim().to_lowercase();
    let matches = |block: &GuideContentBlock| {
        q.is_empty()
            || i18n::t(block.title_key)
                .to_lowercase()
                .contains(&q)
            || i18n::t(block.body_key)
                .to_lowercase()
                .contains(&q)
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
                        r#type: "search",
                        aria_label: "{i18n::t(\"guide.search_placeholder\")}",
                        placeholder: "{i18n::t(\"guide.search_placeholder\")}",
                        value: "{query()}",
                        oninput: move |e| query.set(e.value()),
                    }
                }
                for (gi, group) in CONTENT_BLOCKS.iter().enumerate() {
                    {
                        let mut all: Vec<GuideContentBlock> =
                            group.blocks.to_vec();
                        if gi == 3 {
                            all.extend(gestures.iter().copied());
                        }
                        let group_count = all.len();
                        let visible: Vec<_> = all.iter()
                            .filter(|block| matches(block))
                            .collect();
                        if visible.is_empty() {
                            rsx! {}
                        } else {
                            rsx! {
                                div { key: "{group.title_key}", class: "guide-group",
                                    h2 { class: "section-header section-head-tight",
                                        "{i18n::t(group.title_key)}"
                                        span { class: "guide-count", "{group_count}" }
                                    }
                                    div { class: "backup-card guide-grid",
                                        for (i, block) in visible.iter().enumerate() {
                                            if i > 0 {
                                                div { class: "about-div" }
                                            }
                                            {
                                                // 块型分发：entry/gesture
                                                // 同行渲染，未知跳过留痕。
                                                match block.kind {
                                                    "entry" | "gesture" => rsx! {
                                                        div { id: "guide-{block.anchor}", class: "gesture-row guide-row",
                                                            span { class: "gesture-icon guide-icon-frameless {block.tone}", aria_hidden: "true",
                                                                dangerous_inner_html: "{icons::svg_markup(block.icon, 20, \"2.5\", \"currentColor\")}" }
                                                            div { class: "item-left",
                                                                if block.kind == "gesture" {
                                                                    div { class: "gesture-name",
                                                                        "{i18n::t(block.title_key)}"
                                                                        span { class: "guide-gesture-marker", "{i18n::t(\"guide.gesture_marker\")}" }
                                                                    }
                                                                } else {
                                                                    h3 { class: "gesture-name", "{i18n::t(block.title_key)}" if block.level == "beginner" { span { class: "guide-gesture-marker", "{i18n::t(\"guide.level_beginner\")}" } } }
                                                                }
                                                                div { class: "gesture-desc", "{i18n::t(block.body_key)}" }
                                                            }
                                                        }
                                                    },
                                                    other => {
                                                        diag::log_once(
                                                            &format!("skeleton-unknown-guide-{other}"),
                                                            "SKELETON",
                                                            &format!("unknown_block key={other} surface=guide version=1 src=skeleton"),
                                                        );
                                                        rsx! {}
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
                if !q.is_empty()
                    && CONTENT_BLOCKS.iter().all(|group| {
                        group.blocks.iter().all(|block| !matches(block))
                    })
                    && gestures.iter().all(|block| !matches(block))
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
