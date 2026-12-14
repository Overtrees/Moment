//! HTML 导出块渲染模板单源（导出整链分臂批）：
//! 双端逐字等价的块臂模板归一至此——Web
//! editor/export.rs block_html 直消费、iOS
//! MomentExportBlocks 经 FFI 消费。模板只收
//! 已渲染的 inner（行内 HTML 由各端行内面产出：
//! Web inlines_to_html / iOS ExportInlines）与
//! 已本地化的标签词，块派生（level / checked /
//! 变体白名单 / 文件表 / 语言键）留在各端。
//!
//! 分叉登记（参数承接、呈现逐字不变，统一须另行
//! 裁定）：
//! - todo 勾形：Web 裸「✓」、iOS
//!   span.todo-check 包裹——check_html 入参承接；
//!   正文 Web 纯文本+<br>、iOS runs 行内，inner
//!   入参承接。
//! - codeBlock：Web <pre> 直包、iOS <pre><code>
//!   ——nested_code 入参承接。
//! - divider：Web 裸 <hr>、iOS hr.note-divider
//!   渐变类——note_class 入参承接；MD 树嵌套形
//!   无外层 div——wrapped 入参承接。
//! - quote 正文同 todo 分叉，inner 承接；MD 树
//!   嵌套形无外层 div，wrapped 承接。
//! - callout 变体卡模板现仅 iOS 双消费（typed 臂
//!   与 MD 树臂各一份副本归一）；Web callout 仍
//!   note-markdown 臂，未统一、登记待裁。
//! - 卡块臂（link-card / musicCard / imgTextCard /
//!   imageTextRow / attachment 卡 / video）冻结，
//!   不在本模块，登记见导出分臂报告。唯一例外
//!   （用户 2026-12-09 裁定「按建议处理」）：
//!   musicCard 未解析（loading 骨架）态的导出
//!   判定与骨架模板下沉本模块单源——编辑页呈
//!   骨架而导出出 URL 卡的形态分叉由此收口；
//!   已解析卡臂与卡块判定/编辑/拾起机制不动。

use crate::escape::{escape_attr, escape_text};

/// 标题臂：div 包 hN，level 钳 1..6（双端同钳；
/// 缺省 level 由各端派生面给：Web heading_level /
/// iOS BlockState.level 均缺省 2）。class 承接
/// typed 形（note-text note-heading）与 MD 树形
/// （顶层加 md-tree、嵌套仅 md-tree）。
pub fn export_heading_html(
    level: i64,
    class: &str,
    inner: &str,
) -> String {
    let lv = level.clamp(1, 6);
    format!("<div class=\"{class}\"><h{lv}>{inner}</h{lv}></div>")
}

/// 段落臂：div 包 inner。空 inner 是否出壳由调用
/// 方裁（Web 恒出、iOS 空跳过）；class 承接
/// typed 形（note-text note-paragraph）与 MD 树
/// 嵌套形（md-para）。
pub fn export_paragraph_html(
    class: &str,
    inner: &str,
) -> String {
    format!("<div class=\"{class}\">{inner}</div>")
}

/// 引用臂：blockquote 包 inner，wrapped 时再包
/// div.note-text（typed / MD 树顶层形），嵌套形
/// 裸 blockquote。
pub fn export_quote_html(
    inner: &str,
    wrapped: bool,
) -> String {
    if wrapped {
        format!(
            "<div class=\"note-text\"><blockquote>{inner}</blockquote></div>"
        )
    } else {
        format!("<blockquote>{inner}</blockquote>")
    }
}

/// 待办臂：勾选圆 + 正文。check_html 为已办时的
/// 勾形（分叉见模块头），未办恒空、不读入参。
pub fn export_todo_html(
    checked: bool,
    check_html: &str,
    inner: &str,
) -> String {
    let c = if checked { " is-checked" } else { "" };
    let mark = if checked { check_html } else { "" };
    format!(
        "<div class=\"note-text note-todo{c}\"><span class=\"todo-checkbox{c}\" aria-hidden=\"true\">{mark}</span><span class=\"todo-text\">{inner}</span></div>"
    )
}

/// 装饰分隔线臂：hr + 中央文字（text 在此转义；
/// 文字派生——attrs.text 与横线剥除回退——留在
/// 各端，两端口径有细差、登记未统一）。
pub fn export_decorative_divider_html(
    text: &str,
) -> String {
    format!(
        "<div class=\"note-text note-decorative-divider\"><hr><span>{}</span></div>",
        escape_text(text)
    )
}

/// 列表臂：ol 的 start>1 出 start 属性（marked
/// 口径，start=1/缺失只出 <ol>）；items 为逐项
/// 已渲染内容（行内 HTML，iOS 另含嵌套子列表
/// 递归结果），逐项 li 包裹。
pub fn export_list_html(
    ordered: bool,
    start: i64,
    items: &[String],
) -> String {
    let tag = if ordered { "ol" } else { "ul" };
    let mut s = if ordered && start > 1 {
        format!("<ol start=\"{start}\">")
    } else {
        format!("<{tag}>")
    };
    for item in items {
        s.push_str("<li>");
        s.push_str(item);
        s.push_str("</li>");
    }
    s.push_str(&format!("</{tag}>"));
    s
}

/// 图片元素：src 为已净化值原样入位（data: 内嵌
/// 或过白名单并转义后的 URL，由调用方承接——双
/// 端现行口径如此），alt 在此属性转义。
pub fn export_img_html(
    class: &str,
    src: &str,
    alt: &str,
) -> String {
    format!(
        "<img class=\"{class}\" src=\"{src}\" alt=\"{}\">",
        escape_attr(alt)
    )
}

/// 媒体占位：label 为已本地化文案，在此转义。
pub fn export_media_placeholder_html(
    label: &str,
) -> String {
    format!(
        "<div class=\"media-placeholder\">{}</div>",
        escape_text(label)
    )
}

/// 标注变体卡（iOS typed / MD 树双消费归一）：
/// variant 须已过五变体白名单（各端派生面承接），
/// title 在此转义，inner 为已渲染正文。
pub fn export_callout_html(
    variant: &str,
    title: &str,
    inner: &str,
) -> String {
    format!(
        "<div class=\"note-callout\" style=\"background:var(--callout-{variant}-bg)\"><div class=\"callout-title\">{}</div><div>{inner}</div></div>",
        escape_text(title)
    )
}

/// 代码块臂：text 在此转义；nested_code 承接
/// 双端分叉（见模块头）。lang 归一后落 pre
/// data-lang（CSS chip 单源 pre[data-lang]::after）
/// + language- 类（高亮器面）；无语言恒旧形逐字
/// 不变。FFI 旧签名暂传 None（bindgen 批加参，
/// iOS 侧有界注入同形、登记见 I2 报告）。
pub fn export_code_block_html(
    text: &str,
    nested_code: bool,
    lang: Option<&str>,
) -> String {
    let lang = crate::inline_atom::normalize_code_lang(lang);
    match (nested_code, lang) {
        (true, Some(l)) => format!(
            "<pre data-lang=\"{l}\"><code class=\"language-{l}\">{}</code></pre>",
            escape_text(text)
        ),
        (false, Some(l)) => format!(
            "<pre data-lang=\"{l}\" class=\"language-{l}\">{}</pre>",
            escape_text(text)
        ),
        (true, None) => {
            format!("<pre><code>{}</code></pre>", escape_text(text))
        }
        (false, None) => format!("<pre>{}</pre>", escape_text(text)),
    }
}

/// 分隔线臂：note_class / wrapped 承接双端与
/// MD 树嵌套分叉（见模块头）。
pub fn export_divider_html(
    note_class: bool,
    wrapped: bool,
) -> String {
    let hr = if note_class {
        "<hr class=\"note-divider\">"
    } else {
        "<hr>"
    };
    if wrapped {
        format!("<div class=\"note-text\">{hr}</div>")
    } else {
        hr.to_string()
    }
}

/// figure 包裹（图片块 note-media note-image
/// 双端同形；卡面 figure 冻结不在此列）。
pub fn export_figure_html(
    class: &str,
    inner: &str,
) -> String {
    format!("<figure class=\"{class}\">{inner}</figure>")
}

/// 画廊网格包裹：aria_label 为已本地化文案、在
/// 此属性转义（双端语言键不同、入参承接）；inner
/// 为逐图元素或空占位（条目派生留在各端）。
pub fn export_gallery_html(
    aria_label: &str,
    inner: &str,
) -> String {
    format!(
        "<div class=\"note-media gallery-grid\" aria-label=\"{}\">{inner}</div>",
        escape_attr(aria_label)
    )
}

/// musicCard 未解析（骨架）态导出判定单源
/// （用户 2026-12-09 裁定）：与编辑页骨架面同
/// 判——status=loading ∧ meta.title 空（未解
/// 析出标题；name 兜底不算解析、编辑页 ready
/// 面只认 title）∧ url 非空 ∧ 无 fileId（带
/// fileId 是音频附件文件行）。已解析（title
/// 非空）恒假、导出走既有卡臂不回退；error /
/// input / 空态胶囊等其余未解析面不在本判、
/// 维持既有导出臂（本裁定只对齐骨架面）。
/// 双端导出（Web block_html / iOS HTML+PDF
/// 自绘）共消费本判，不各写一份。
pub fn music_card_export_is_skeleton(
    status: &str,
    meta_title: &str,
    url: &str,
    has_file: bool,
) -> bool {
    !has_file
        && status == "loading"
        && meta_title.is_empty()
        && !url.trim().is_empty()
}

/// musicCard 未解析骨架导出模板单源：与编辑
/// 页骨架（Web blocks.rs .link-card-skeleton /
/// iOS CardBlockView.skeleton）逐项同构——
/// 2.4:1 封面占位面（接缝发丝线由 CSS 承担）
/// + 三行字形占位 75%/50%/35%、体垫
/// 10/14/12、行高 12、行距 8（几何在各端导
/// 出 CSS 同值落点）；无 URL 文本、无标题、
/// 无来源行（旧臂以 URL 充标题即本裁定要收
/// 的分叉）。链接本体不丢：安全 http(s) URL
/// 以整卡锚保留（视觉无字、点按/注释仍达，
/// 与已解析卡整卡链同口径）；URL 不过白名单
/// 则纯骨架无锚。脉冲动画不入导出（静态文
/// 档，编辑页 1.4s 脉冲为活面动效）。
pub fn export_music_skeleton_html(url: &str) -> String {
    let skeleton = "<span class=\"link-card-skeleton\">\
        <span class=\"link-card-skeleton-cover\"></span>\
        <span class=\"link-card-skeleton-body\">\
        <span class=\"link-card-skeleton-line\" style=\"width:75%\"></span>\
        <span class=\"link-card-skeleton-line\" style=\"width:50%\"></span>\
        <span class=\"link-card-skeleton-line\" style=\"width:35%\"></span>\
        </span></span>";
    let safe = crate::inline_html::safe_http_only_url(url.trim());
    let inner = if safe.is_empty() {
        skeleton.to_string()
    } else {
        format!(
            "<a class=\"lkc-link\" href=\"{}\" target=\"_blank\" rel=\"noopener noreferrer\" aria-label=\"{}\">{skeleton}</a>",
            escape_attr(&safe),
            escape_attr(&safe)
        )
    };
    format!(
        "<div class=\"note-media note-link-card note-music-card\">{inner}</div>"
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 金值表：逐臂与下沉前双端模板逐字对照
    /// （Web block_html / iOS ExportBlocks 现行形）。
    #[test]
    fn arm_templates_golden() {
        assert_eq!(
            export_heading_html(3, "note-text note-heading", "标题"),
            "<div class=\"note-text note-heading\"><h3>标题</h3></div>"
        );
        // level 钳 1..6 双向。
        assert_eq!(
            export_heading_html(9, "note-text note-heading", "超界"),
            "<div class=\"note-text note-heading\"><h6>超界</h6></div>"
        );
        assert_eq!(
            export_heading_html(0, "md-tree", "低"),
            "<div class=\"md-tree\"><h1>低</h1></div>"
        );
        assert_eq!(
            export_paragraph_html("note-text note-paragraph", "正文"),
            "<div class=\"note-text note-paragraph\">正文</div>"
        );
        assert_eq!(
            export_paragraph_html("md-para", "嵌套"),
            "<div class=\"md-para\">嵌套</div>"
        );
        assert_eq!(
            export_quote_html("引<br>言", true),
            "<div class=\"note-text\"><blockquote>引<br>言</blockquote></div>"
        );
        assert_eq!(
            export_quote_html("嵌套引", false),
            "<blockquote>嵌套引</blockquote>"
        );
        // todo 双勾形分叉参数承接；未办不读 check_html。
        assert_eq!(
            export_todo_html(true, "✓", "待办"),
            "<div class=\"note-text note-todo is-checked\"><span class=\"todo-checkbox is-checked\" aria-hidden=\"true\">✓</span><span class=\"todo-text\">待办</span></div>"
        );
        assert_eq!(
            export_todo_html(
                true,
                "<span class=\"todo-check\">✓</span>",
                "待办"
            ),
            "<div class=\"note-text note-todo is-checked\"><span class=\"todo-checkbox is-checked\" aria-hidden=\"true\"><span class=\"todo-check\">✓</span></span><span class=\"todo-text\">待办</span></div>"
        );
        assert_eq!(
            export_todo_html(false, "✓", "未办"),
            "<div class=\"note-text note-todo\"><span class=\"todo-checkbox\" aria-hidden=\"true\"></span><span class=\"todo-text\">未办</span></div>"
        );
        assert_eq!(
            export_decorative_divider_html("节<一>"),
            "<div class=\"note-text note-decorative-divider\"><hr><span>节&lt;一&gt;</span></div>"
        );
        assert_eq!(
            export_list_html(true, 3, &["甲".into(), "乙".into()]),
            "<ol start=\"3\"><li>甲</li><li>乙</li></ol>"
        );
        assert_eq!(
            export_list_html(true, 1, &["首".into()]),
            "<ol><li>首</li></ol>"
        );
        assert_eq!(
            export_list_html(false, 5, &[]),
            "<ul></ul>"
        );
        assert_eq!(
            export_img_html(
                "standalone-image",
                "data:image/png;base64,AAA=",
                "图\"1\".png"
            ),
            "<img class=\"standalone-image\" src=\"data:image/png;base64,AAA=\" alt=\"图&quot;1&quot;.png\">"
        );
        assert_eq!(
            export_media_placeholder_html("图片未能导出"),
            "<div class=\"media-placeholder\">图片未能导出</div>"
        );
        assert_eq!(
            export_callout_html("warning", "警告", "正文"),
            "<div class=\"note-callout\" style=\"background:var(--callout-warning-bg)\"><div class=\"callout-title\">警告</div><div>正文</div></div>"
        );
        // code / divider 分叉双形；lang 落 data-lang
        // chip + language- 类，无语言/非法恒旧形。
        assert_eq!(
            export_code_block_html("a<b", false, None),
            "<pre>a&lt;b</pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, None),
            "<pre><code>a&lt;b</code></pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, Some("rust")),
            "<pre data-lang=\"rust\"><code class=\"language-rust\">a&lt;b</code></pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", false, Some("rust ignore")),
            "<pre data-lang=\"rust\" class=\"language-rust\">a&lt;b</pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, Some("`x`")),
            "<pre><code>a&lt;b</code></pre>"
        );
        assert_eq!(
            export_divider_html(false, true),
            "<div class=\"note-text\"><hr></div>"
        );
        assert_eq!(
            export_divider_html(true, true),
            "<div class=\"note-text\"><hr class=\"note-divider\"></div>"
        );
        assert_eq!(
            export_divider_html(true, false),
            "<hr class=\"note-divider\">"
        );
        assert_eq!(
            export_figure_html(
                "note-media note-image",
                "<img class=\"standalone-image\" src=\"data:,\" alt=\"\">"
            ),
            "<figure class=\"note-media note-image\"><img class=\"standalone-image\" src=\"data:,\" alt=\"\"></figure>"
        );
        assert_eq!(
            export_gallery_html("画廊", "<img>"),
            "<div class=\"note-media gallery-grid\" aria-label=\"画廊\"><img></div>"
        );
    }

    /// 种子音乐卡未解析骨架（用户 2026-12-09 裁
    /// 定）：判定锁行为——种子形（loading +
    /// meta 空 + URL）恒骨架；已解析（title 在）
    /// / error / input / fileId / 无 URL 逐项负
    /// 对照不入骨架（已解析不回退、其余面维持
    /// 既有臂）。模板锁形态：封面占位 + 三行
    /// 75/50/35 与编辑页骨架逐项同构，URL 只
    /// 入锚属性、不作标题文本出现（旧 URL 卡
    /// 分叉的负对照）。
    #[test]
    fn music_skeleton_predicate_and_template() {
        // 种子四卡形（dm3/dm5/dm7/dm9 同构）。
        assert!(music_card_export_is_skeleton(
            "loading",
            "",
            "https://163cn.tv/7ceoWN8",
            false
        ));
        for (status, title, url, has_file) in [
            // 已解析：title 在、哪怕 status 仍
            // loading 也不回退骨架。
            ("loading", "月亮代表谁的心", "https://x.example/s", false),
            ("ready", "歌名", "https://x.example/s", false),
            // 其余未解析面不入本判。
            ("error", "", "https://x.example/s", false),
            ("input", "", "https://x.example/s", false),
            ("", "", "https://x.example/s", false),
            // 无 URL / 音频附件文件行。
            ("loading", "", "", false),
            ("loading", "", "  ", false),
            ("loading", "", "https://x.example/s", true),
        ] {
            assert!(
                !music_card_export_is_skeleton(
                    status, title, url, has_file
                ),
                "{status}/{title}/{url}/{has_file}"
            );
        }
        let html = export_music_skeleton_html(
            "https://163cn.tv/7ceoWN8",
        );
        for want in [
            "note-media note-link-card note-music-card",
            "link-card-skeleton-cover",
            "link-card-skeleton-body",
            "style=\"width:75%\"",
            "style=\"width:50%\"",
            "style=\"width:35%\"",
            "href=\"https://163cn.tv/7ceoWN8\"",
        ] {
            assert!(html.contains(want), "missing {want}: {html}");
        }
        assert_eq!(
            html.matches("link-card-skeleton-line").count(),
            3,
            "{html}"
        );
        // 负对照：无标题/来源/URL 文本面（旧 URL
        // 卡形态复现即红）；URL 只在锚属性出现。
        for banned in ["lkc-title", "lkc-source", "🎵", ">https://"] {
            assert!(!html.contains(banned), "leaked {banned}: {html}");
        }
        // 不安全 URL：纯骨架无锚（白名单同卡臂）。
        let bad = export_music_skeleton_html("javascript:alert(1)");
        assert!(bad.contains("link-card-skeleton"), "{bad}");
        assert!(!bad.contains("<a "), "{bad}");
        assert!(!bad.contains("javascript:"), "{bad}");
    }

    /// 往返探针（cargo 面）：行内渲染 → 块模板 →
    /// 行内回读，标记与文本不丢；模板壳不吞 inner
    /// （负对照：inner 原样出现在输出中恰一次）。
    #[test]
    fn inner_roundtrip_through_templates() {
        let nodes: Vec<crate::model::Node> =
            serde_json::from_str(
                r#"[{"text":"普通 "},{"text":"加粗","bold":true},{"text":" 尾"}]"#,
            )
            .unwrap();
        let inner = crate::inline_html::inlines_to_html(&nodes);
        for html in [
            export_heading_html(2, "note-text note-heading", &inner),
            export_paragraph_html("note-text note-paragraph", &inner),
            export_quote_html(&inner, true),
            export_todo_html(true, "✓", &inner),
            export_list_html(false, 1, std::slice::from_ref(&inner)),
        ] {
            assert_eq!(html.matches(&inner).count(), 1, "{html}");
        }
        let back = crate::inline_html::html_to_inlines(&inner);
        let text: String = back
            .iter()
            .filter_map(|n| n.text.clone())
            .collect();
        assert_eq!(text, "普通 加粗 尾");
        assert!(back.iter().any(|n| n.bold == Some(true)));
    }
}
