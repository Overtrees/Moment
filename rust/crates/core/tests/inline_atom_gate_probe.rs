//! 任务 30 止损门探针（只测不落产品码）：旧版本（main 7ac2fc5f）
//! 读含行内原子文档的降级行为。构造段落 =
//! 文本 + quote 原子 + 文本 + callout 原子 + 文本，逐面打印证据。
//! 断言只锁「文本不丢」面；节点保真面以打印输出判读（预期丢）。

use std::collections::HashMap;

use moment_core::{
    editor_html_to_inlines, export_paragraph_html,
    inlines_to_editor_html_painted, inlines_to_html,
    memo_to_markdown, search_matches, ExportMdLabels, Memo,
};

const DOC_JSON: &str = r#"{
  "id": "atomgate1",
  "title": "原子门探针",
  "createdAt": "2026-12-09T00:00:00.000Z",
  "updatedAt": "2026-12-09T00:00:00.000Z",
  "doc": [
    {"id": "p1", "type": "paragraph", "children": [
      {"text": "前文甲"},
      {"id": "q1", "type": "quote", "children": [{"text": "引用乙独有词"}]},
      {"text": "中段丙"},
      {"id": "c1", "type": "callout", "calloutType": "warning",
       "children": [{"text": "标注丁独有词"}]},
      {"text": "尾文戊"}
    ]}
  ]
}"#;

fn memo() -> Memo {
    serde_json::from_str(DOC_JSON).expect("deserialize atom doc")
}

#[test]
fn atom_gate_core_surfaces() {
    let m = memo();

    // 1) 反序列化 → 再序列化：原子节点是否还在。
    let reser = serde_json::to_string(&m).unwrap();
    println!("[reserialize] {reser}");
    assert!(reser.contains("\"quote\""), "quote atom lost in core roundtrip");
    assert!(reser.contains("\"callout\""), "callout atom lost in core roundtrip");
    assert!(reser.contains("warning"), "calloutType lost in core roundtrip");

    // 2) plain_text / 搜索。
    let plain = m.plain_text();
    println!("[plain_text] {plain}");
    assert_eq!(plain, "前文甲引用乙独有词中段丙标注丁独有词尾文戊");
    for q in ["引用乙独有词", "标注丁独有词", "甲引用", "词中段", "词尾文"] {
        println!("[search] {q} -> {}", search_matches(&m, q));
        assert!(search_matches(&m, q), "search misses {q}");
    }
    // 负对照：不存在的词不命中。
    assert!(!search_matches(&m, "不存在的词组"));

    // 3) MD 导出（core 整链）。
    let doc_value: serde_json::Value =
        serde_json::from_str(DOC_JSON).unwrap();
    let labels = ExportMdLabels {
        image_named: "[图片：{name}]".into(),
        image_plain: "[图片]".into(),
        img_alt: "图片".into(),
        att_name: "附件".into(),
        caption: "说明：{caption}".into(),
        ..Default::default()
    };
    let md = memo_to_markdown(
        "原子门探针",
        &doc_value["doc"],
        &HashMap::new(),
        &HashMap::new(),
        &labels,
    );
    println!("[export_md]\n{md}");
    assert!(md.contains("引用乙独有词"), "md export drops quote atom text");
    assert!(md.contains("标注丁独有词"), "md export drops callout atom text");

    // 4) HTML 导出行内面（Web block_html 同消费点：
    //    inlines_to_html(children) + export_paragraph_html）。
    let kids = m.doc[0].children.as_deref().unwrap_or(&[]);
    let inner = inlines_to_html(kids);
    let html = export_paragraph_html("note-text note-paragraph", &inner);
    println!("[export_html] {html}");
    assert!(html.contains("引用乙独有词"), "html export drops quote atom text");
    assert!(html.contains("标注丁独有词"), "html export drops callout atom text");

    // 5) Web 编辑面往返（RunLine/EditableDiv 填充 →
    //    editor_html_to_inlines 回收）：文本在否、节点在否。
    let editor_html = inlines_to_editor_html_painted(kids);
    println!("[editor_html] {editor_html}");
    let back = editor_html_to_inlines(&editor_html);
    let back_json = serde_json::to_string(&back).unwrap();
    println!("[editor_roundtrip_children] {back_json}");
    let back_text: String =
        back.iter().map(|n| n.plain_text()).collect();
    println!("[editor_roundtrip_text] {back_text}");
    assert_eq!(
        back_text, "前文甲引用乙独有词中段丙标注丁独有词尾文戊",
        "editor roundtrip drops atom text"
    );
    // 节点保真判读（不 assert，打印定性）：quote/callout
    // type 与 calloutType 是否还在回收结果里。
    println!(
        "[editor_roundtrip_nodes] quote={} callout={} calloutType={}",
        back_json.contains("\"quote\""),
        back_json.contains("\"callout\""),
        back_json.contains("warning")
    );
}
