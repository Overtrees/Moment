//! 三期原子扩集 core 止损门（用户 2026-12-12 裁定
//! 除表格外全型同行混排）：heading/todo/双列表/
//! mathBlock/divider/image/imageTextRow/gallery/
//! formula 与一二期 quote/callout/codeBlock 同段混
//! 排，逐面锁行为——模型往返、validate、MD 扩展语
//! 法对称往返、HTML 面、plain/搜索/摘要/标签下钻、
//! 附件引用认段内嵌套、旧端不透明占位往返、存量块
//! 级双读。负对照：table/imgTextCard/musicCard 不入
//! 集、逐型 inner 约束违例报账、未知 typed 不吞字。

use std::collections::HashMap;

use moment_core::{
    attachment_refs_in_memo_json, editor_html_to_inlines,
    inlines_to_editor_html_painted, inlines_to_html, is_inline_atom_type,
    make_divider_atom, make_formula_atom, make_gallery_atom,
    make_heading_atom, make_image_atom, make_image_text_row_atom,
    make_list_atom, make_list_item, make_math_block_atom, make_todo_atom,
    md_line_to_children, memo_to_markdown, normalize_value,
    paragraph_summary_source, paragraph_tag_source, parse_md_document,
    search_matches, strip_markdown, validate_inline_atoms,
    ExportMdLabels, GalleryEntry, InlineSeg, MdBlock, Memo, Node,
    INLINE_ATOM_TYPES,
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

fn export_doc(doc: &serde_json::Value) -> String {
    memo_to_markdown(
        "",
        doc,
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

/// 全型混排段 children（构造器规范形）。
fn mixed_children() -> Vec<Node> {
    vec![
        text("前文甲"),
        make_heading_atom(Some("h1".into()), 2, vec![bold("标题乙 #题签")]),
        text("中段丙"),
        make_todo_atom(Some("t1".into()), true, vec![text("待办丁 #办签")]),
        make_list_atom(
            Some("l1".into()),
            false,
            1,
            vec![
                make_list_item(
                    Some("i1".into()),
                    vec![
                        text("无序项一 #项签"),
                        make_list_atom(
                            None,
                            true,
                            3,
                            vec![make_list_item(None, vec![text("子项三")])],
                        ),
                    ],
                ),
                make_list_item(Some("i2".into()), vec![text("无序项二")]),
            ],
        ),
        make_list_atom(
            Some("l2".into()),
            true,
            5,
            vec![make_list_item(None, vec![text("有序项五")])],
        ),
        make_math_block_atom(Some("m1".into()), "E=mc^2 #式签"),
        make_divider_atom(Some("d1".into())),
        make_image_atom(
            Some("im1".into()),
            Some("att-atom-img".into()),
            None,
        ),
        make_image_text_row_atom(
            Some("r1".into()),
            Some("att-atom-row".into()),
            vec![text("图文行戊 #行签")],
        ),
        make_gallery_atom(
            Some("g1".into()),
            vec![
                GalleryEntry {
                    file_id: Some("att-atom-g1".into()),
                    url: None,
                },
                GalleryEntry {
                    file_id: None,
                    url: Some("https://example.com/g.png".into()),
                },
            ],
        ),
        make_formula_atom(Some("f1".into()), "x^2 #函签"),
        text("尾文己 #尾签"),
    ]
}

fn mixed_doc() -> Vec<Node> {
    vec![Node {
        node_type: Some("paragraph".into()),
        id: Some("p1".into()),
        children: Some(mixed_children()),
        ..Default::default()
    }]
}

#[test]
fn whitelist_expanded_negative_set_held() {
    assert_eq!(INLINE_ATOM_TYPES.len(), 13);
    for ty in [
        "quote",
        "callout",
        "codeBlock",
        "heading",
        "todo",
        "bulleted-list",
        "numbered-list",
        "mathBlock",
        "divider",
        "image",
        "imageTextRow",
        "gallery",
        "formula",
    ] {
        assert!(is_inline_atom_type(ty), "{ty} must be atom");
    }
    // 表格维持块级、卡块冻结、未入扩集清单维持块级。
    for ty in [
        "table",
        "imgTextCard",
        "musicCard",
        "video",
        "attachment",
        "link-card",
        "embedCard",
        "decorative_divider",
        "link",
        "list-item",
        "paragraph",
    ] {
        assert!(!is_inline_atom_type(ty), "{ty} must stay block-level");
    }
}

#[test]
fn mixed_atoms_model_validate_plain_search_tags() {
    let doc = mixed_doc();
    assert!(validate_inline_atoms(&doc).is_empty());
    // 模型 JSON 往返逐节点恒等（零迁移）。
    let v = serde_json::to_value(&doc).unwrap();
    let back: Vec<Node> = serde_json::from_value(v.clone()).unwrap();
    assert_eq!(back, doc);
    // 迁移通道对规范形零命中（存量归一不改写原子）。
    let mut backup = json!({"version":2,"memos":[{
        "id":"mx","createdAt":"2026-12-12T00:00:00.000Z",
        "updatedAt":"2026-12-12T00:00:00.000Z","doc":v}]});
    let before = backup.clone();
    let stats = normalize_value(&mut backup);
    assert_eq!(stats.total_changes(), 0, "{}", stats.summary());
    assert_eq!(backup, before);

    let plain = doc[0].plain_text();
    for needle in [
        "前文甲",
        "标题乙",
        "待办丁",
        "无序项一",
        "子项三",
        "有序项五",
        "E=mc^2",
        "图文行戊",
        "x^2",
        "尾文己",
    ] {
        assert!(plain.contains(needle), "plain missing {needle}: {plain}");
    }
    assert_eq!(paragraph_summary_source(&doc[0]), plain);
    // 标签：文本型原子下钻，字面型 tex 内 # 不成标签。
    let tags = paragraph_tag_source(&doc[0]);
    for needle in ["#题签", "#办签", "#项签", "#行签", "#尾签"] {
        assert!(tags.contains(needle), "tag missing {needle}: {tags}");
    }
    for banned in ["#式签", "#函签"] {
        assert!(!tags.contains(banned), "literal tag leaked {banned}");
    }
    let memo: Memo = serde_json::from_value(json!({
        "id":"mx","title":"扩集篇",
        "createdAt":"2026-12-12T00:00:00.000Z",
        "updatedAt":"2026-12-12T00:00:00.000Z",
        "doc": serde_json::to_value(&doc).unwrap()
    }))
    .unwrap();
    for q in ["标题乙", "子项三", "图文行戊", "甲标题", "#函签尾文"] {
        assert!(search_matches(&memo, q), "search misses {q}");
    }
    assert!(!search_matches(&memo, "不存在的词组"));
}

#[test]
fn mixed_atoms_md_roundtrip_symmetric_idempotent() {
    let doc = mixed_doc();
    let v = serde_json::to_value(&doc).unwrap();
    let md = export_doc(&v);
    for slug in [
        "[[moment-heading:",
        "[[moment-todo:",
        "[[moment-bullet-list:",
        "[[moment-number-list:",
        "[[moment-math-block:",
        "[[moment-divider:",
        "[[moment-image:",
        "[[moment-image-text-row:",
        "[[moment-gallery:",
        "[[moment-formula:",
        "[[moment-list-item:",
    ] {
        assert!(md.contains(slug), "md missing {slug}: {md}");
    }
    // 附件引用随头 JSON 往返（fileId 不丢）。
    for fid in ["att-atom-img", "att-atom-row", "att-atom-g1"] {
        assert!(md.contains(fid), "md missing ref {fid}: {md}");
    }
    let line = md.trim_end();
    let back = md_line_to_children(line);
    let kinds: Vec<Option<&str>> =
        back.iter().map(|n| n.block_type()).collect();
    assert_eq!(
        kinds,
        vec![
            None,
            Some("heading"),
            None,
            Some("todo"),
            Some("bulleted-list"),
            Some("numbered-list"),
            Some("mathBlock"),
            Some("divider"),
            Some("image"),
            Some("imageTextRow"),
            Some("gallery"),
            Some("formula"),
            None,
        ],
        "{back:?}"
    );
    assert_eq!(back[1].attrs.level, Some(2));
    assert_eq!(back[1].plain_text(), "标题乙 #题签");
    assert_eq!(
        back[1].children.as_ref().unwrap()[0].bold,
        Some(true),
        "标题内文标记保真"
    );
    assert_eq!(back[3].attrs.checked, Some(true));
    // 列表：项序、子列表型与 start 守恒。
    let items = back[4].children.as_ref().unwrap();
    assert_eq!(items.len(), 2);
    assert_eq!(items[0].block_type(), Some("list-item"));
    let sub = items[0]
        .children
        .as_ref()
        .unwrap()
        .iter()
        .find(|n| n.block_type() == Some("numbered-list"))
        .expect("sublist preserved");
    assert_eq!(sub.attrs.start, Some(3));
    assert_eq!(sub.plain_text(), "子项三");
    assert_eq!(back[5].attrs.start, Some(5));
    assert_eq!(back[6].plain_text(), "E=mc^2 #式签");
    assert!(back[7].children.is_none(), "divider 无 children 键");
    assert_eq!(back[8].attrs.file_id.as_deref(), Some("att-atom-img"));
    assert_eq!(back[9].attrs.file_id.as_deref(), Some("att-atom-row"));
    assert_eq!(back[9].plain_text(), "图文行戊 #行签");
    let gitems = back[10].attrs.items.as_ref().unwrap();
    assert_eq!(gitems.len(), 2);
    assert_eq!(gitems[0].file_id.as_deref(), Some("att-atom-g1"));
    assert_eq!(
        gitems[1].url.as_deref(),
        Some("https://example.com/g.png")
    );
    assert_eq!(back[11].plain_text(), "x^2 #函签");
    assert_eq!(back[0].plain_text(), "前文甲");
    assert_eq!(back[12].plain_text(), "尾文己 #尾签");
    assert!(validate_inline_atoms(&[Node {
        node_type: Some("paragraph".into()),
        children: Some(back.clone()),
        ..Default::default()
    }])
    .is_empty());
    // 再导出逐字幂等。
    let md2 = export_doc(&json!([{"type":"paragraph","children":
        serde_json::to_value(&back).unwrap()}]));
    assert_eq!(md2, md);
    // 预览段：Atom kind/attrs 在位，头 JSON 不入文本面。
    let blocks = parse_md_document(line);
    let MdBlock::Para { segs } = &blocks[0] else {
        panic!("not para");
    };
    assert!(segs.iter().any(|s| matches!(
        s,
        InlineSeg::Atom { kind, attrs, .. }
        if kind == "heading"
            && attrs["attrs"]["level"] == json!(2)
    )));
    assert!(segs.iter().any(|s| matches!(
        s,
        InlineSeg::Atom { kind, children, .. }
        if kind == "formula"
            && matches!(&children[..], [InlineSeg::Text(t)] if t == "x^2 #函签")
    )));
    // 摘要剥离：内文在、语法与头字段不在。
    let stripped = strip_markdown(line, "代码");
    for needle in ["标题乙", "待办丁", "无序项一", "子项三", "图文行戊"] {
        assert!(stripped.contains(needle), "strip missing {needle}: {stripped}");
    }
    for banned in ["moment-", "att-atom", "attrs", "fileId"] {
        assert!(!stripped.contains(banned), "strip leaked {banned}: {stripped}");
    }
}

#[test]
fn mixed_atoms_html_faces() {
    let kids = mixed_children();
    let html = inlines_to_html(&kids);
    for needle in [
        "data-moment-atom=\"heading\"",
        "data-level=\"2\"",
        "data-moment-atom=\"todo\"",
        "data-checked=\"true\"",
        "data-moment-atom=\"bulleted-list\"",
        "data-moment-atom=\"numbered-list\"",
        "<ol start=\"5\">",
        "<ol start=\"3\">",
        "data-moment-atom=\"mathBlock\"",
        "data-moment-atom=\"divider\"",
        "role=\"separator\"",
        "data-moment-atom=\"image\"",
        "data-file-id=\"att-atom-img\"",
        "data-moment-atom=\"imageTextRow\"",
        "data-file-id=\"att-atom-row\"",
        "data-moment-atom=\"gallery\"",
        "data-file-id=\"att-atom-g1\"",
        "https://example.com/g.png",
        "data-moment-atom=\"formula\"",
        "标题乙",
        "图文行戊",
    ] {
        assert!(html.contains(needle), "html missing {needle}: {html}");
    }
}

#[test]
fn old_end_opaque_roundtrip_and_attachment_refs() {
    let kids = mixed_children();
    // 旧端编辑面：不透明占位往返全节点保真（含 id 与
    // 附件引用），尾追加字不丢原子（止损面）。
    let editor_html = inlines_to_editor_html_painted(&kids);
    let edited = editor_html.replace("尾文己", "尾文己Z");
    let recovered = editor_html_to_inlines(&edited);
    let mut expected = kids.clone();
    let last = expected.len() - 1;
    expected[last].text = Some("尾文己Z #尾签".into());
    assert_eq!(recovered, expected);

    // 附件引用普查认段内嵌套：image/row/gallery 三面。
    let memo_json = json!({"id":"mx","doc":
        serde_json::to_value(mixed_doc()).unwrap()});
    let refs = attachment_refs_in_memo_json(&memo_json);
    assert_eq!(
        refs.iter().map(String::as_str).collect::<Vec<_>>(),
        vec!["att-atom-g1", "att-atom-img", "att-atom-row"]
    );
    // 复制段：引用集不变（去重）；删段：引用清零可回收。
    let mut copied = mixed_doc();
    copied.push(copied[0].clone());
    let refs2 = attachment_refs_in_memo_json(
        &json!({"id":"mx","doc":serde_json::to_value(&copied).unwrap()}),
    );
    assert_eq!(refs2, refs);
    let refs3 = attachment_refs_in_memo_json(
        &json!({"id":"mx","doc":[{"type":"paragraph",
            "children":[{"text":"已删段"}]}]}),
    );
    assert!(refs3.is_empty());
}

#[test]
fn stock_block_level_dual_read_unchanged() {
    // 存量块级同型 + MD 源形公式段：双读保留、不强制
    // 迁移，导出仍块级形，validate 不报。
    let doc = json!([
        {"type":"heading","attrs":{"level":1},"children":[{"text":"块级题"}]},
        {"type":"todo","attrs":{"checked":false},"children":[{"text":"块级办"}]},
        {"type":"bulleted-list","children":[
            {"type":"list-item","children":[{"text":"块级项"}]}]},
        {"type":"divider"},
        {"type":"image","attrs":{"fileId":"att-block-img"}},
        {"type":"gallery","attrs":{"items":[{"fileId":"att-block-g"}]}},
        {"type":"paragraph","children":[{"text":"$$E=mc^2$$"}]},
        {"type":"paragraph","children":[{"text":"行内 $x^2$ 公式"}]}
    ]);
    let nodes: Vec<Node> = serde_json::from_value(doc.clone()).unwrap();
    assert!(validate_inline_atoms(&nodes).is_empty());
    let md = export_doc(&doc);
    for needle in [
        "# 块级题",
        "- [ ] 块级办",
        "- 块级项",
        "---",
        "$$E=mc^2$$",
        "$x^2$",
    ] {
        assert!(md.contains(needle), "block md missing {needle}: {md}");
    }
    assert!(!md.contains("moment-heading"), "block heading atomized: {md}");
    assert!(!md.contains("moment-divider"), "block divider atomized: {md}");
}

#[test]
fn validate_reports_per_type_violations() {
    let bad: Vec<Node> = serde_json::from_value(json!([
        {"type":"paragraph","children":[
            {"type":"heading","attrs":{"level":5},"children":[{"text":"五级"}]},
            {"type":"heading","children":[{"text":"无级"}]},
            {"type":"todo","children":[{"text":"无勾"}]},
            {"type":"bulleted-list","attrs":{"start":2},"children":[
                {"type":"todo","attrs":{"checked":true},
                 "children":[{"text":"错项"}]}]},
            {"type":"numbered-list","attrs":{"start":0},"children":[
                {"type":"list-item","children":[{"text":"零始"}]}]},
            {"type":"mathBlock","children":[{"text":"a\nb"}]},
            {"type":"formula","children":[{"text":""}]},
            {"type":"divider","children":[{"text":"多余"}]},
            {"type":"image","attrs":{}},
            {"type":"gallery","attrs":{"items":[{}]}},
            {"type":"quote","children":[
                {"type":"todo","attrs":{"checked":true},
                 "children":[{"text":"嵌套"}]}]}
        ]}
    ]))
    .unwrap();
    let issues = validate_inline_atoms(&bad);
    // heading×2 + todo + bullet start + 错项 + start0 +
    // math 多行 + formula 空 + divider children +
    // image 无引用 + gallery 空条目 + 嵌套 = 12。
    assert_eq!(issues.len(), 12, "{issues:?}");
    // 读面保真：违例节点 plain 不丢字。
    assert!(bad[0].plain_text().contains("五级"));
    assert!(bad[0].plain_text().contains("嵌套"));
}

#[test]
fn table_and_unknown_nested_not_swallowed() {
    // table 维持块级：段内出现走不透明占位，validate
    // 不报、plain/导出不吞格文（拆段由编辑端承接）。
    let doc: Vec<Node> = serde_json::from_value(json!([
        {"type":"paragraph","children":[
            {"text":"表前"},
            {"type":"table","children":[
                {"type":"table-row","children":[
                    {"type":"table-cell","children":[{"text":"格甲"}]},
                    {"type":"table-cell","children":[{"text":"格乙"}]}
                ]}
            ]},
            {"text":"表后"},
            {"type":"futureThing","children":[{"text":"未知字"}]}
        ]}
    ]))
    .unwrap();
    assert!(validate_inline_atoms(&doc).is_empty());
    assert_eq!(doc[0].plain_text(), "表前格甲格乙表后未知字");
    let md = export_doc(&serde_json::to_value(&doc).unwrap());
    for needle in ["表前", "格甲", "格乙", "表后", "未知字"] {
        assert!(md.contains(needle), "md swallowed {needle}: {md}");
    }
    assert!(!md.contains("moment-table"), "{md}");
    // 编辑面占位往返保 table 节点本体。
    let kids = doc[0].children.as_deref().unwrap();
    let recovered =
        editor_html_to_inlines(&inlines_to_editor_html_painted(kids));
    assert_eq!(recovered, kids);
}

#[test]
fn bad_header_syntax_stays_literal() {
    // 头 JSON 坏形/未知 slug 不成立原子、按字面保字。
    for line in [
        "甲[[moment-heading:notjson\\n题]]乙",
        "甲[[moment-heading:[1]\\n题]]乙",
        "甲[[moment-unknown:{}]]乙",
        "甲[[moment-table:{}]]乙",
    ] {
        let back = md_line_to_children(line);
        assert!(
            back.iter().all(|n| n.block_type().is_none()),
            "{line} -> {back:?}"
        );
        assert!(back.iter().map(|n| n.plain_text()).collect::<String>().contains('甲'));
    }
}

#[test]
fn large_mixed_doc_linear_surfaces() {
    // 性能止损面：千原子段 validate/导出/导入计数守
    // 恒（线性扫描，不设墙钟断言防抖）。
    let mut kids = Vec::new();
    for i in 0..1000 {
        kids.push(text("段"));
        kids.push(make_todo_atom(None, i % 2 == 0, vec![text("办")]));
        kids.push(make_divider_atom(None));
    }
    let doc = vec![Node {
        node_type: Some("paragraph".into()),
        children: Some(kids),
        ..Default::default()
    }];
    assert!(validate_inline_atoms(&doc).is_empty());
    let md = export_doc(&serde_json::to_value(&doc).unwrap());
    assert_eq!(md.matches("[[moment-todo:").count(), 1000);
    assert_eq!(md.matches("[[moment-divider:").count(), 1000);
    let back = md_line_to_children(md.trim_end());
    assert_eq!(
        back.iter()
            .filter(|n| n.block_type() == Some("todo"))
            .count(),
        1000
    );
}

#[test]
fn wiki_targets_drill_text_atoms_skip_literal() {
    let doc = vec![Node {
        node_type: Some("paragraph".into()),
        children: Some(vec![
            make_heading_atom(None, 1, vec![text("见 [[标题目标]]")]),
            make_formula_atom(None, "[[公式目标]]"),
            make_math_block_atom(None, "[[块式目标]]"),
            make_todo_atom(None, false, vec![text("办 [[待办目标]]")]),
        ]),
        ..Default::default()
    }];
    let targets = moment_core::wiki_targets(&doc);
    assert!(targets.contains("标题目标"), "{targets:?}");
    assert!(targets.contains("待办目标"), "{targets:?}");
    assert!(!targets.contains("公式目标"), "{targets:?}");
    assert!(!targets.contains("块式目标"), "{targets:?}");
}

#[test]
fn literal_tex_and_caption_escape_roundtrip() {
    // tex/caption 含 ]] 与反斜杠：载荷转义往返逐字。
    let mut img = make_image_atom(None, Some("att-x".into()), None);
    img.caption = Some("题]]注\\尾".into());
    let doc = vec![Node {
        node_type: Some("paragraph".into()),
        children: Some(vec![
            make_formula_atom(None, "a]]b\\c"),
            img,
            text("尾"),
        ]),
        ..Default::default()
    }];
    let md = export_doc(&serde_json::to_value(&doc).unwrap());
    let back = md_line_to_children(md.trim_end());
    assert_eq!(back[0].plain_text(), "a]]b\\c");
    assert_eq!(back[1].caption.as_deref(), Some("题]]注\\尾"));
    assert_eq!(back[1].attrs.file_id.as_deref(), Some("att-x"));
}
