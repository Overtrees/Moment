//! 二期短代码行内原子 core 止损门探针：构造五段
//! 文本 + codeBlock 原子（单行短代码）+ 文本 +
//! quote 原子（一期共存）+ 文本，逐面断言保真。
//! 代码内文是字面量：含 `]]`、`**`、`<` 均不得被
//! MD/HTML 解析改写。负对照：块级 codeBlock 仍出
//! 围栏、table/卡块不入白名单、多行代码原子
//! validate 报账、未知 typed 节点 HTML 仍压平。

use std::collections::HashMap;

use moment_core::{
    editor_html_to_inlines, inlines_to_editor_html_painted, inlines_to_html, is_inline_atom_type,
    md_line_to_children, memo_to_markdown, paragraph_summary_source, paragraph_tag_source,
    parse_md_document, search_matches, validate_inline_atoms, ExportMdLabels, InlineSeg, MdBlock,
    Memo, Node,
};
use serde_json::json;

const CODE: &str = "let x = a]]b; // **代码独有词** <tag> #码签";

fn doc_json() -> serde_json::Value {
    json!([
        {"id":"p1","type":"paragraph","children":[
            {"text":"前文甲"},
            {"id":"k1","type":"codeBlock","children":[{"text":CODE}]},
            {"text":"中段丙"},
            {"id":"q1","type":"quote","children":[{"text":"引用丁 #引签"}]},
            {"text":"尾文戊 #尾签"}
        ]},
        {"id":"k2","type":"codeBlock","children":[{"text":"let block = 1;"}]}
    ])
}

fn labels() -> ExportMdLabels {
    ExportMdLabels {
        image_named: "[图片：{name}]".into(),
        image_plain: "[图片]".into(),
        img_alt: "图片".into(),
        att_name: "附件".into(),
        caption: "说明：{caption}".into(),
    }
}

fn export_doc(doc: &serde_json::Value) -> String {
    memo_to_markdown(
        "",
        doc,
        &HashMap::new(),
        &HashMap::new(),
        &labels(),
    )
}

#[test]
fn code_atom_gate_core_five_segments() {
    let doc = doc_json();
    let memo: Memo = serde_json::from_value(json!({
        "id":"codegate1","title":"短代码原子门探针",
        "createdAt":"2026-12-10T00:00:00.000Z",
        "updatedAt":"2026-12-10T00:00:00.000Z",
        "doc": doc.clone()
    }))
    .unwrap();

    // 白名单：codeBlock 入二期，table/卡块仍块级
    // （heading/todo 三期已入集，扩集锁见
    // inline_atom_expand.rs）。
    assert!(is_inline_atom_type("codeBlock"));
    assert!(is_inline_atom_type("quote"));
    assert!(is_inline_atom_type("callout"));
    for ty in [
            "table",
            "imgTextCard",
            "musicCard",
            "video",
            "attachment",
            "link",
            "list-item",
        ] {
        assert!(!is_inline_atom_type(ty), "{ty} must stay block-level");
    }
    assert!(validate_inline_atoms(&memo.doc).is_empty());

    // 1) 反序列化 → 再序列化五段逐节点恒等。
    let reser = serde_json::to_value(&memo.doc).unwrap();
    assert_eq!(reser, doc);
    println!("[reserialize] {reser}");

    // 2) plain / 搜索 / 摘要下钻；标签不钻代码字面。
    let plain = memo.doc[0].plain_text();
    assert_eq!(plain, format!("前文甲{CODE}中段丙引用丁 #引签尾文戊 #尾签"));
    for q in ["代码独有词", "甲let", "签中段", "签尾文"] {
        assert!(search_matches(&memo, q), "search misses {q}");
    }
    assert!(!search_matches(&memo, "不存在的词组"));
    assert_eq!(paragraph_summary_source(&memo.doc[0]), plain);
    let tags = paragraph_tag_source(&memo.doc[0]);
    assert!(tags.contains("#引签") && tags.contains("#尾签"), "{tags}");
    assert!(!tags.contains("#码签"), "code literal tag leaked: {tags}");

    // 3) MD 导出：代码原子出扩展语法（字面转义）、
    // 一期 quote 共存；块级 codeBlock 仍围栏（负对照）。
    let md = export_doc(&doc);
    println!("[export_md]\n{md}");
    assert!(
        md.contains("前文甲[[moment-code:let x = a\\]\\]b; // **代码独有词** <tag> #码签]]中段丙"),
        "{md}"
    );
    assert!(md.contains("[[moment-quote:引用丁 #引签]]尾文戊"), "{md}");
    assert!(md.contains("```\nlet block = 1;\n```"), "{md}");

    // 4) MD 导入落节点：五段型序/代码字面逐字回，
    // 再导出幂等；预览段 Atom kind=codeBlock 且内文
    // 为字面 Text（** 不成 Strong）。
    let line = md.lines().next().unwrap();
    let back = md_line_to_children(line);
    let kinds: Vec<Option<&str>> = back.iter().map(|n| n.block_type()).collect();
    assert_eq!(
        kinds,
        vec![None, Some("codeBlock"), None, Some("quote"), None],
        "{back:?}"
    );
    assert_eq!(back[1].plain_text(), CODE);
    assert_eq!(back[0].plain_text(), "前文甲");
    assert_eq!(back[2].plain_text(), "中段丙");
    assert_eq!(back[3].plain_text(), "引用丁 #引签");
    let md2 = export_doc(&json!([{"type":"paragraph","children":
        serde_json::to_value(&back).unwrap()}]));
    assert_eq!(md2.trim_end(), line);

    let blocks = parse_md_document(line);
    let MdBlock::Para { segs } = &blocks[0] else {
        panic!("not para");
    };
    assert!(
        segs.iter().any(|s| matches!(
            s,
            InlineSeg::Atom { kind, callout_type, children, .. }
            if kind == "codeBlock"
                && callout_type.is_none()
                && matches!(&children[..],
                    [InlineSeg::Text(t)] if t == CODE)
        )),
        "code atom seg mismatch"
    );

    // 5) HTML 导出保真面：span 标型 + code 字面转义；
    // 未知 typed 仍压平（负对照）。
    let kids = memo.doc[0].children.as_deref().unwrap_or(&[]);
    let html = inlines_to_html(kids);
    println!("[export_html] {html}");
    assert!(
        html.contains(
            "<span class=\"mn-atom-inline mn-atom-code\" \
             data-moment-atom=\"codeBlock\"><code>let x = a]]b; \
             // **代码独有词** &lt;tag&gt; #码签</code></span>"
        ),
        "{html}"
    );
    assert!(html.contains("mn-atom-quote"), "{html}");

    // 6) 编辑面不透明占位往返 + 尾追加字：五段节点
    // 全保（旧端保存止损面，一期同机制）。
    let editor_html = inlines_to_editor_html_painted(kids);
    println!("[editor_html] {editor_html}");
    let edited = editor_html.replace("尾文戊", "尾文戊Z");
    let recovered = editor_html_to_inlines(&edited);
    let recovered_json = serde_json::to_value(&recovered).unwrap();
    println!("[editor_roundtrip] {recovered_json}");
    let rkinds: Vec<Option<&str>> = recovered.iter().map(|n| n.block_type()).collect();
    assert_eq!(
        rkinds,
        vec![None, Some("codeBlock"), None, Some("quote"), None],
        "{recovered:?}"
    );
    assert_eq!(recovered[1].id.as_deref(), Some("k1"));
    assert_eq!(recovered[1].plain_text(), CODE);
    assert_eq!(recovered[4].plain_text(), "尾文戊Z #尾签");
}

/// 负对照：多行/空/带标记子节点的代码原子 validate
/// 逐项报账（读面保真不拒读，合规面不冒充）。
#[test]
fn code_atom_validate_reports_non_single_line_shapes() {
    let bad: Vec<Node> = serde_json::from_value(json!([
        {"type":"paragraph","children":[
            {"type":"codeBlock","children":[{"text":"let a = 1;\nlet b = 2;"}]},
            {"type":"codeBlock","children":[{"text":""}]},
            {"type":"codeBlock","children":[{"text":"let c = 3;","bold":true}]}
        ]}
    ]))
    .unwrap();
    let issues = validate_inline_atoms(&bad);
    println!("[validate] {issues:?}");
    assert_eq!(issues.len(), 3, "{issues:?}");
    assert!(
        issues.iter().any(|s| s.contains("single-line")),
        "{issues:?}"
    );
}
