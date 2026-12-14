//! 标记 children 构造器（线 I3）：字面 MD 正文 →
//! 带标记 children 节点列，整替升格正文
//! `stripDelims`/`strip_literal_delims` 剥定界丢
//! 语义的旧路（原子 children 此前恒单文本节点）。
//! 文法只读 mark_grammar 单源跨度；本模块只做
//! 断点切分与节点落位，不另立文法。
//!
//! 落位口径：
//! - bold/italic/boldItalic/strikethrough/code 落
//!   同名布尔键（Node 既有字段）；
//! - highlight 落键与否由调用方字段面决定
//!   （iOS runs/children 已有 highlight 键=true；
//!   Web Node 字段归 I1、未落前=false 维持字面
//!   `==` 双读不丢，I1 落地后翻开关即同源）；
//! - link 落 {type:link, url, attrs.url, children}
//!   （双写 url 位：Web 读顶层、iOS runsFrom 读
//!   attrs，两面既有分叉在此收敛不扩散）；
//!   引用式链接（href=None）/脚注/图片无字段面
//!   保字面逐字，不丢字不冒充；
//! - formula 落公式原子节点（make_formula_atom
//!   同形，id 缺省由消费方补位序身份）；
//! - escape 落被转义字面字（反斜杠不入数据）。

use crate::mark_grammar::{inline_mark_spans, MarkKind, MarkSpan};
use serde_json::{json, Map, Value};

/// 正文（可多行）→ children 节点列。
/// highlight_field 见模块头口径。
pub fn marked_children(text: &str, highlight_field: bool) -> Vec<Value> {
    let spans = inline_mark_spans(text);
    if spans.is_empty() {
        return if text.is_empty() {
            vec![json!({"text": ""})]
        } else {
            vec![json!({"text": text})]
        };
    }
    let cs: Vec<char> = text.chars().collect();
    // 断点全集：跨度 full/inner 边界。
    let mut points: Vec<usize> = vec![0, cs.len()];
    for s in &spans {
        points.extend([s.start, s.end, s.inner_start, s.inner_end]);
    }
    points.sort_unstable();
    points.dedup();

    // 字面保真型跨度（整段逐字、内文不落标记）：
    // 脚注/图片/引用式链接。嵌在标记内时外层
    // 标记仍叠加到其文本段。
    let literal = |s: &MarkSpan| {
        matches!(s.kind, MarkKind::Footnote | MarkKind::Image)
            || (s.kind == MarkKind::Link && s.href.is_none())
    };

    #[derive(PartialEq, Clone, Default)]
    struct Marks {
        bold: bool,
        italic: bool,
        strikethrough: bool,
        code: bool,
        highlight: bool,
    }
    // 段：(文本, 标记集, 链接 href)；公式段单独成节。
    enum Seg {
        Text(String, Marks, Option<String>),
        Formula(String),
    }
    let mut segs: Vec<Seg> = Vec::new();
    for w in points.windows(2) {
        let (a, b) = (w[0], w[1]);
        if a >= b {
            continue;
        }
        // 公式内文段 → 原子（定界符段丢弃）。
        if let Some(f) = spans
            .iter()
            .find(|s| s.kind == MarkKind::Formula && a >= s.inner_start && b <= s.inner_end)
        {
            if a == f.inner_start {
                let tex: String = cs[f.inner_start..f.inner_end].iter().collect();
                segs.push(Seg::Formula(tex));
            }
            continue;
        }
        let mut marks = Marks::default();
        let mut link: Option<String> = None;
        let mut drop = false;
        for s in &spans {
            let in_full = a >= s.start && b <= s.end;
            let in_inner = a >= s.inner_start && b <= s.inner_end;
            if !in_full {
                continue;
            }
            if literal(s) {
                // 整段字面：不剥定界、不落内标记；
                // 外层标记在各自跨度处叠加。
                continue;
            }
            if !in_inner {
                // 定界符段：highlight 无字段面时保
                // 字面 ==（双读），余型剥除。
                if s.kind == MarkKind::Highlight && !highlight_field {
                    continue;
                }
                if s.kind == MarkKind::Link
                    || s.kind == MarkKind::Escape
                    || s.kind == MarkKind::Formula
                    || matches!(
                        s.kind,
                        MarkKind::Bold
                            | MarkKind::Italic
                            | MarkKind::BoldItalic
                            | MarkKind::Strikethrough
                            | MarkKind::Highlight
                            | MarkKind::Code
                    )
                {
                    drop = true;
                }
                continue;
            }
            match s.kind {
                MarkKind::Bold => marks.bold = true,
                MarkKind::Italic => marks.italic = true,
                MarkKind::BoldItalic => {
                    marks.bold = true;
                    marks.italic = true;
                }
                MarkKind::Strikethrough => marks.strikethrough = true,
                MarkKind::Code => marks.code = true,
                MarkKind::Highlight => {
                    if highlight_field {
                        marks.highlight = true;
                    }
                }
                MarkKind::Link => {
                    link = s.href.clone();
                }
                _ => {}
            }
        }
        if drop {
            continue;
        }
        let t: String = cs[a..b].iter().collect();
        // 相邻同标记同链接段合并。
        match segs.last_mut() {
            Some(Seg::Text(pt, pm, pl)) if *pm == marks && *pl == link => {
                pt.push_str(&t);
            }
            _ => segs.push(Seg::Text(t, marks, link)),
        }
    }

    fn text_node(t: &str, m: &Marks) -> Value {
        let mut o = Map::new();
        o.insert("text".into(), json!(t));
        if m.bold {
            o.insert("bold".into(), json!(true));
        }
        if m.italic {
            o.insert("italic".into(), json!(true));
        }
        if m.strikethrough {
            o.insert("strikethrough".into(), json!(true));
        }
        if m.code {
            o.insert("code".into(), json!(true));
        }
        if m.highlight {
            o.insert("highlight".into(), json!(true));
        }
        Value::Object(o)
    }

    let mut out: Vec<Value> = Vec::new();
    let mut i = 0;
    while i < segs.len() {
        match &segs[i] {
            Seg::Formula(tex) => {
                out.push(json!({
                    "type": "formula",
                    "children": [{"text": tex}],
                }));
                i += 1;
            }
            Seg::Text(_, _, Some(href)) => {
                let href = href.clone();
                let mut kids = Vec::new();
                while i < segs.len() {
                    match &segs[i] {
                        Seg::Text(t, m, Some(h)) if *h == href => {
                            kids.push(text_node(t, m));
                            i += 1;
                        }
                        _ => break,
                    }
                }
                out.push(json!({
                    "type": "link",
                    "url": href,
                    "attrs": {"url": href},
                    "children": kids,
                }));
            }
            Seg::Text(t, m, None) => {
                out.push(text_node(t, m));
                i += 1;
            }
        }
    }
    if out.is_empty() {
        out.push(json!({"text": ""}));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mark_children_marks_preserved() {
        // 升格正文标记不丢：逐型落键。
        let kids = marked_children("**粗**与_斜_与***粗斜***", true);
        assert_eq!(kids[0]["text"], "粗");
        assert_eq!(kids[0]["bold"], true);
        assert_eq!(kids[2]["italic"], true);
        assert_eq!(kids[4]["bold"], true);
        assert_eq!(kids[4]["italic"], true);
        // 嵌套叠加。
        let kids = marked_children("**粗*斜*粗**", true);
        assert_eq!(kids.len(), 3);
        assert_eq!(kids[1]["bold"], true);
        assert_eq!(kids[1]["italic"], true);
        // 转义落字面、代码字面量不解析。
        let kids = marked_children("\\*星\\* `**码**`", true);
        assert_eq!(kids[0]["text"], "*星* ");
        assert_eq!(kids[1]["text"], "**码**");
        assert_eq!(kids[1]["code"], true);
    }

    #[test]
    fn mark_children_link_footnote_highlight() {
        let kids = marked_children("[**链**](https://e.com)尾", true);
        assert_eq!(kids[0]["type"], "link");
        assert_eq!(kids[0]["url"], "https://e.com");
        assert_eq!(kids[0]["attrs"]["url"], "https://e.com");
        assert_eq!(kids[0]["children"][0]["bold"], true);
        // 脚注/引用式链接保字面不丢。
        let kids = marked_children("文[^n1]与[链][r1]", true);
        assert_eq!(kids[0]["text"], "文[^n1]与[链][r1]");
        // highlight 字段面开关（I1 衔接）。
        let kids = marked_children("==亮==", true);
        assert_eq!(kids[0]["highlight"], true);
        assert_eq!(kids[0]["text"], "亮");
        let kids = marked_children("==亮==", false);
        assert_eq!(kids[0]["text"], "==亮==");
        assert!(kids[0].get("highlight").is_none());
        // 公式落原子。
        let kids = marked_children("前$x+1$后", true);
        assert_eq!(kids[1]["type"], "formula");
        assert_eq!(kids[1]["children"][0]["text"], "x+1");
    }

    #[test]
    fn mark_children_md_roundtrip() {
        // MD → children → MD（export_md 单源）逐型
        // 语义往返：定界符形态可归一（__→**、_→*），
        // 标记集与内文不丢。
        use crate::export_md::memo_to_markdown;
        use std::collections::HashMap;
        let labels = crate::export_md::ExportMdLabels {
            image_named: String::new(),
            image_plain: String::new(),
            img_alt: String::new(),
            att_name: String::new(),
        };
        for (src, want) in [
            ("**粗**", "**粗**"),
            ("__粗__", "**粗**"),
            ("*斜*", "*斜*"),
            ("_斜_", "*斜*"),
            ("~~删~~", "~~删~~"),
            ("`码`", "`码`"),
            ("==亮==", "==亮=="),
            ("[链](https://e.com)", "[链](https://e.com)"),
            ("文[^n1]尾", "文[^n1]尾"),
        ] {
            let doc = json!([{
                "type": "paragraph",
                "children": marked_children(src, true),
            }]);
            let md = memo_to_markdown(
                "",
                &doc,
                &HashMap::new(),
                &HashMap::new(),
                &labels,
                &HashMap::new(),
            );
            assert!(md.contains(want), "src={src} want={want} md={md}");
        }
        // 粗斜往返：标记集保（形态 *** 或嵌套包裹）。
        let doc = json!([{
            "type": "paragraph",
            "children": marked_children("***粗斜***", true),
        }]);
        let md = memo_to_markdown(
            "",
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels,
            &HashMap::new(),
        );
        assert!(md.contains("粗斜") && md.contains("**"), "{md}");
        // 公式往返：children 公式原子导出为原子 MD
        // 形（[[moment-formula…]]），TeX 不丢。
        let doc = json!([{
            "type": "paragraph",
            "children": marked_children("前$x+1$后", true),
        }]);
        let md = memo_to_markdown(
            "",
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels,
            &HashMap::new(),
        );
        assert!(md.contains("x+1"), "{md}");
    }
}
