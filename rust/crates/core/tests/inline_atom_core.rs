//! 行内原子一期 core 行为锁：导出 MD 扩展语法 ↔
//! 导入落节点往返、HTML 保真面、plain/搜索下钻、
//! 块级形态不回退（负对照）。锁行为不锁实现细节：
//! 断言语义（节点型/变体/文本/标记），不断言内部函数。
use std::collections::HashMap;

use moment_core::{
    inlines_to_html, make_callout_atom, make_quote_atom, md_line_to_children, memo_to_markdown,
    parse_md_document, search_matches, ExportMdLabels, InlineSeg, MdBlock, Memo, Node,
};
use serde_json::json;

fn labels() -> ExportMdLabels {
    ExportMdLabels {
        image_named: "[图片：{name}]".into(),
        image_plain: "[图片]".into(),
        img_alt: "图片".into(),
        att_name: "附件".into(),
        caption: "说明：{caption}".into(),
    }
}

fn export_doc(doc: serde_json::Value) -> String {
    memo_to_markdown(
        "",
        &doc,
        &HashMap::new(),
        &HashMap::new(),
        &labels(),
    )
}

fn text(t: &str) -> Node {
    Node {
        text: Some(t.into()),
        ..Default::default()
    }
}

fn bold(t: &str) -> Node {
    Node {
        bold: Some(true),
        ..text(t)
    }
}

/// 导出保真：混排段落出扩展语法（引用/callout 变体/
/// 内文标记全在），不再压平；块级 quote/callout 仍出
/// 块级形（负对照，块级形态保留）。
#[test]
fn export_md_atoms_use_extension_syntax() {
    let doc = json!([
        {"type":"paragraph","children":[
            {"text":"前文甲"},
            {"type":"quote","id":"q1","children":[
                {"text":"引用乙","bold":true}]},
            {"text":"中段丙"},
            {"type":"callout","id":"c1","calloutType":"warning",
             "children":[{"text":"标注丁"}]},
            {"text":"尾文戊"}]},
        {"type":"quote","children":[{"text":"块级引"}]},
        {"type":"callout","calloutType":"tip",
         "children":[{"text":"块级注"}]}
    ]);
    let md = export_doc(doc);
    assert!(
        md.contains("前文甲[[moment-quote:**引用乙**]]中段丙"),
        "{md}"
    );
    assert!(
        md.contains("[[moment-callout:warning:标注丁]]尾文戊"),
        "{md}"
    );
    assert!(md.contains("> 块级引"), "{md}");
    assert!(md.contains("> [!TIP]"), "{md}");
    // attrs.calloutType 旧形读面兼容（导出归一顶层语义）。
    let legacy = export_doc(json!([{"type":"paragraph","children":[
        {"type":"callout","attrs":{"calloutType":"caution"},
         "children":[{"text":"旧形"}]}]}]));
    assert!(
        legacy.contains("[[moment-callout:caution:旧形]]"),
        "{legacy}"
    );
}

/// 往返保真：导出行 → md_line_to_children 回节点，
/// 原子型/变体/内文标记/外层文本语义守恒；再导出
/// 逐字幂等。内文含 `]]` 与多行同样往返。
#[test]
fn md_roundtrip_children_semantics_and_idempotent() {
    let children = vec![
        text("前文甲"),
        make_quote_atom(None, vec![bold("引用乙"), text("含]]与\n两行")]),
        text("中段丙"),
        make_callout_atom(None, "warning", vec![text("标注丁")]),
        text("尾文戊"),
    ];
    let doc = json!([{"type":"paragraph","children":
        serde_json::to_value(&children).unwrap()}]);
    let md = export_doc(doc);
    let line = md.trim_end();
    let back = md_line_to_children(line);
    let kinds: Vec<Option<&str>> = back.iter().map(|n| n.block_type()).collect();
    assert_eq!(
        kinds,
        vec![None, Some("quote"), None, Some("callout"), None],
        "{back:?}"
    );
    assert_eq!(back[1].plain_text(), "引用乙含]]与\n两行");
    assert_eq!(
        back[1].children.as_ref().unwrap()[0].bold,
        Some(true),
        "内文粗体标记保真"
    );
    assert_eq!(back[3].callout_type.as_deref(), Some("warning"));
    assert_eq!(back[3].plain_text(), "标注丁");
    assert_eq!(back[0].plain_text(), "前文甲");
    assert_eq!(back[4].plain_text(), "尾文戊");
    // 再导出幂等（语义往返闭合）。
    let md2 = export_doc(json!([{"type":"paragraph","children":
        serde_json::to_value(&back).unwrap()}]));
    assert_eq!(md2, md);
}

/// MD 源预览路：parse_md_document 识别扩展语法为
/// InlineSeg::Atom（kind/变体/内文段），wiki 链接
/// 不被吞（负对照），未闭合形回落字面不丢字。
#[test]
fn md_preview_seg_atom_and_wiki_untouched() {
    let blocks = parse_md_document("甲[[moment-callout:tip:**乙**]]丙[[目标页]]丁");
    let MdBlock::Para { segs } = &blocks[0] else {
        panic!("not para");
    };
    assert!(
        segs.iter().any(|s| matches!(
            s,
            InlineSeg::Atom { kind, callout_type, children, .. }
            if kind == "callout"
                && callout_type.as_deref() == Some("tip")
                && matches!(&children[..],
                    [InlineSeg::Strong(c)]
                    if matches!(&c[..], [InlineSeg::Text(t)] if t == "乙"))
        )),
        "seg mismatch"
    );
    assert!(
        segs.iter().any(|s| matches!(
            s,
            InlineSeg::Wiki { target, .. } if target == "目标页"
        )),
        "seg mismatch"
    );
    let broken = parse_md_document("甲[[moment-quote:未闭合乙");
    let joined = serde_json::to_string(&broken).unwrap();
    assert!(joined.contains("未闭合乙"), "{joined}");
    assert!(!joined.contains("\"Atom\""), "{joined}");
}

/// HTML 导出保真面：原子出 span 面（类名+data 属性
/// 标型/变体、内文标记在），未知 typed 节点仍压平
/// 显字（负对照，任务 32 口径不变）。
#[test]
fn html_export_atom_face_and_unknown_flattens() {
    let kids = vec![
        text("前"),
        make_quote_atom(None, vec![bold("引")]),
        make_callout_atom(None, "warning", vec![text("注")]),
        Node {
            node_type: Some("futureThing".into()),
            children: Some(vec![text("未知字")]),
            ..Default::default()
        },
    ];
    let html = inlines_to_html(&kids);
    assert!(
        html.contains(
            "<span class=\"mn-atom-inline mn-atom-quote\" \
             data-moment-atom=\"quote\"><b>引</b></span>"
        ),
        "{html}"
    );
    assert!(html.contains("mn-atom-callout-warning"), "{html}");
    assert!(html.contains("data-callout-type=\"warning\""), "{html}");
    assert!(html.contains("未知字"), "{html}");
    assert!(!html.contains("futureThing"), "{html}");
}

/// plain_text/搜索下钻：原子文本在序、独有词与跨
/// 原子边界短语可搜；不存在词负对照不命中。
#[test]
fn plain_and_search_drill_into_atoms() {
    let memo: Memo = serde_json::from_value(json!({
        "id":"m1","title":"原子篇",
        "createdAt":"2026-12-09T00:00:00.000Z",
        "updatedAt":"2026-12-09T00:00:00.000Z",
        "doc":[{"type":"paragraph","children":[
            {"text":"前文甲"},
            {"type":"quote","children":[{"text":"引用乙独有词"}]},
            {"text":"中段丙"},
            {"type":"callout","calloutType":"warning",
             "children":[{"text":"标注丁独有词"}]},
            {"text":"尾文戊"}]}]
    }))
    .unwrap();
    assert_eq!(
        memo.plain_text(),
        "前文甲引用乙独有词中段丙标注丁独有词尾文戊"
    );
    for q in ["引用乙独有词", "标注丁独有词", "甲引用", "词尾文"] {
        assert!(search_matches(&memo, q), "{q}");
    }
    assert!(!search_matches(&memo, "不存在词"));
}
