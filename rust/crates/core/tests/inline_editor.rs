//! 编辑态全字面互转对验收（斜杠审计 S3）：
//! 字面模型输入往返逐节点恒等；bool 标记输入规范化为字面形
//! 且再写不动点；编辑态 HTML 读→写→读稳定；浏览器风格元素
//! （strong/em/del/mark/a/u/未知标签/实体）折字面正确。

use moment_core::{
    editor_html_to_inlines, inlines_to_editor_html, inlines_to_editor_html_painted, Node,
};

fn text(s: &str, marks: &[&str]) -> Node {
    let mut n = Node {
        text: Some(s.to_string()),
        ..Default::default()
    };
    for m in marks {
        match *m {
            "bold" => n.bold = Some(true),
            "italic" => n.italic = Some(true),
            "underline" => n.underline = Some(true),
            "strikethrough" => n.strikethrough = Some(true),
            "code" => n.code = Some(true),
            "highlight" => n.highlight = Some(true),
            other => panic!("unknown mark {other}"),
        }
    }
    n
}

fn plain(s: &str) -> Node {
    text(s, &[])
}

fn link(url: &str, kids: Vec<Node>) -> Node {
    Node {
        node_type: Some("link".into()),
        children: Some(kids),
        url: Some(url.to_string()),
        ..Default::default()
    }
}

/// 字面模型：写→读逐节点恒等。
fn literal_identity(nodes: Vec<Node>) {
    let html = inlines_to_editor_html(&nodes);
    let back = editor_html_to_inlines(&html);
    assert_eq!(back, nodes, "literal identity via html: {html}");
}

/// 涂装版字面模型：涂装写→读逐节点恒等（涂装不入模型）。
fn literal_identity_painted(nodes: Vec<Node>) {
    let html = inlines_to_editor_html_painted(&nodes);
    let back = editor_html_to_inlines(&html);
    assert_eq!(back, nodes, "painted literal identity via html: {html}");
}

/// 任意输入：写→读→写 不动点（第二次的 HTML 与第一次相同）。
fn fixed_point(nodes: Vec<Node>) {
    let html1 = inlines_to_editor_html(&nodes);
    let back = editor_html_to_inlines(&html1);
    let html2 = inlines_to_editor_html(&back);
    assert_eq!(html1, html2, "fixed point: {html1} vs {html2}");
}

/// 编辑态 HTML：读→写→读 恒等（稳定）。
fn html_stable(html: &str) {
    let a = editor_html_to_inlines(html);
    let b = editor_html_to_inlines(&inlines_to_editor_html(&a));
    assert_eq!(a, b, "html stable: {html}");
}

#[test]
fn plain_text_identity() {
    literal_identity(vec![plain("冬日里的实用技巧")]);
}

#[test]
fn literal_markers_stay_literal() {
    // 原版数据形态：格式全是字面标记，编辑态不得把它们变成
    // 元素、也不得切分节点
    let nodes = vec![plain("前**粗**中*斜*与`码`、~~删~~、==亮==尾")];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "前**粗**中*斜*与`码`、~~删~~、==亮==尾");
    literal_identity(nodes);
}

#[test]
fn highlight_field_folds_to_literal_and_paints_mark() {
    // I1：字段节点编辑态折字面 ==（源码态同 bold
    // 折 **），涂装派生 <mark>，读回字面恒等；
    // 字段+粗最外层 == 包裹序与导出 MD 同序。
    let nodes = vec![
        plain("前"),
        text("重点", &["highlight"]),
        plain("后"),
    ];
    assert_eq!(inlines_to_editor_html(&nodes), "前==重点==后");
    let painted = inlines_to_editor_html_painted(&nodes);
    assert!(
        painted.contains("<mark class=\"moment-highlight\">重点</mark>"),
        "painted: {painted}"
    );
    assert_eq!(
        editor_html_to_inlines(&painted),
        vec![plain("前==重点==后")]
    );
    assert_eq!(
        inlines_to_editor_html(&[text("粗亮", &["bold", "highlight"])]),
        "==**粗亮**=="
    );
    fixed_point(nodes);
}

#[test]
fn highlight_is_not_split_into_mark() {
    // 与渲染对的分工：编辑态 == 保持字面，不写 <mark>
    let html = inlines_to_editor_html(&[plain("==重点==")]);
    assert!(!html.contains("<mark"), "html: {html}");
    assert_eq!(html, "==重点==");
}

#[test]
fn entities_and_angle_brackets_identity() {
    literal_identity(vec![plain("a<b & \"c\" > d、e&f<'g'>")]);
    let html = inlines_to_editor_html(&[plain("a<b")]);
    assert_eq!(html, "a&lt;b");
}

#[test]
fn soft_break_identity() {
    literal_identity(vec![plain("首行\n次行")]);
    assert_eq!(inlines_to_editor_html(&[plain("首行\n次行")]), "首行<br>次行");
    assert_eq!(editor_html_to_inlines("首行<br>次行"), vec![plain("首行\n次行")]);
}

#[test]
fn sole_placeholder_br_reads_as_empty() {
    // 浏览器把删空的块序列化为占位 <br>（逐字删空/选区删空
    // 同形）：读回须为空文本节点，不以 "\n" 入模型落盘
    // （probe_slash_anchor K5b 全选删空本段实证）。
    assert_eq!(editor_html_to_inlines("<br>"), vec![plain("")]);
    assert_eq!(editor_html_to_inlines("<br/>"), vec![plain("")]);
    // 负对照：带文本的软换行（含首尾）与双 <br> 空行是真
    // 内容，照常保留 \n，不被占位归一误吞。
    assert_eq!(editor_html_to_inlines("首行<br>"), vec![plain("首行\n")]);
    assert_eq!(editor_html_to_inlines("<br>次行"), vec![plain("\n次行")]);
    assert_eq!(editor_html_to_inlines("<br><br>"), vec![plain("\n\n")]);
}

#[test]
fn bool_marks_fold_to_literal() {
    let nodes = vec![
        text("粗", &["bold"]),
        text("斜", &["italic"]),
        text("粗斜", &["bold", "italic"]),
        text("删", &["strikethrough"]),
        text("码", &["code"]),
        plain("普通"),
    ];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "**粗***斜****粗斜***~~删~~`码`普通");
    // 读回得规范字面形：恰一个纯文本节点
    assert_eq!(
        editor_html_to_inlines(&html),
        vec![plain("**粗***斜****粗斜***~~删~~`码`普通")]
    );
    fixed_point(nodes);
}

#[test]
fn code_with_backtick_upgrades_delimiter() {
    let nodes = vec![text("a`b", &["code"])];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "``a`b``");
    fixed_point(nodes);
    let nodes2 = vec![text("`x`", &["code"])];
    assert_eq!(inlines_to_editor_html(&nodes2), "`` `x` ``");
    fixed_point(nodes2);
}

#[test]
fn code_with_backtick_run_uses_longer_delimiter() {
    // 内含双反引号串：定界须三串，否则内串提前闭合、
    // 文本错位（块兼容夹具 codeBlock 游程实证）。
    let nodes = vec![text("let s = \"``\";", &["code"])];
    assert_eq!(
        inlines_to_editor_html(&nodes),
        "```let s = &quot;``&quot;;```"
    );
    fixed_point(nodes.clone());
    // 涂装版同口径：<code> 内文逐字保真、读回恒等。
    let painted = inlines_to_editor_html_painted(&nodes);
    assert_eq!(painted, "<code>let s = &quot;``&quot;;</code>\u{200b}");
    literal_identity_painted(vec![plain("```let s = \"``\";```")]);
    // 三反引号串内含：定界四串。
    let nodes3 = vec![text("a```b", &["code"])];
    assert_eq!(inlines_to_editor_html(&nodes3), "````a```b````");
    fixed_point(nodes3);
    // 纯反引号文本：定界长于内串且内衬空格往返恒等。
    let nodes4 = vec![text("``", &["code"])];
    assert_eq!(inlines_to_editor_html(&nodes4), "``` `` ```");
    fixed_point(nodes4);
}

#[test]
fn underline_rides_u_element_and_roundtrips() {
    let nodes = vec![plain("前"), text("线", &["underline"]), plain("后")];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "前<u>线</u>后");
    // 下划线是唯一保持 bool 的标记：读回逐节点恒等
    assert_eq!(editor_html_to_inlines(&html), nodes);
    fixed_point(nodes);
}

#[test]
fn underline_with_other_marks_folds_inside() {
    let nodes = vec![text("粗线", &["underline", "bold"])];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "<u>**粗线**</u>");
    assert_eq!(
        editor_html_to_inlines(&html),
        vec![text("**粗线**", &["underline"])]
    );
    fixed_point(nodes);
}

#[test]
fn link_node_folds_to_literal() {
    let nodes = vec![
        plain("看"),
        link("https://example.com/?a=1&b=2", vec![plain("站点")]),
        plain("完"),
    ];
    let html = inlines_to_editor_html(&nodes);
    assert_eq!(html, "看[站点](https://example.com/?a=1&amp;b=2)完");
    assert_eq!(
        editor_html_to_inlines(&html),
        vec![plain("看[站点](https://example.com/?a=1&b=2)完")]
    );
    fixed_point(nodes);
}

#[test]
fn link_children_marks_fold_inside_brackets() {
    let nodes = vec![link("https://x.dev", vec![text("粗链", &["bold"])])];
    assert_eq!(
        inlines_to_editor_html(&nodes),
        "[**粗链**](https://x.dev)"
    );
    fixed_point(nodes);
}

#[test]
fn link_url_with_paren_uses_angle_form() {
    let nodes = vec![link("https://x.dev/a_(b)", vec![plain("链")])];
    // 尖角是字面文本的一部分，写进 HTML 时与其它 < > 一样转义，
    // 显示与回读都还是 (<url>) 字面形
    assert_eq!(
        inlines_to_editor_html(&nodes),
        "[链](&lt;https://x.dev/a_(b)&gt;)"
    );
    fixed_point(nodes);
}

#[test]
fn browser_elements_fold_to_literal() {
    // 浏览器/execCommand 风格 HTML 回收：元素折字面成原版形状
    let nodes = editor_html_to_inlines(
        "<strong>粗</strong>与<em>斜</em>、<del>删</del>、<code>码</code>、<mark class=\"moment-highlight\">亮</mark>",
    );
    assert_eq!(nodes, vec![plain("**粗**与*斜*、~~删~~、`码`、==亮==")]);
}

#[test]
fn browser_link_element_folds_to_literal() {
    let nodes = editor_html_to_inlines("看<a href=\"https://example.com\">站点</a>完");
    assert_eq!(nodes, vec![plain("看[站点](https://example.com)完")]);
}

#[test]
fn browser_u_element_becomes_underline_node() {
    let nodes = editor_html_to_inlines("前<u>线</u>后");
    assert_eq!(
        nodes,
        vec![plain("前"), text("线", &["underline"]), plain("后")]
    );
}

#[test]
fn nested_elements_fold_per_run() {
    // 正常嵌套：内层斜体段 = 粗+斜双标记折 ***，尾字在 b 之外
    let nodes = editor_html_to_inlines("<b>粗<i>斜</i></b>尾");
    assert_eq!(nodes, vec![plain("**粗*****斜***尾")]);
    html_stable("<b>粗<i>斜</i></b>尾");
}

#[test]
fn unknown_tags_strip_and_entities_decode() {
    // 期望改判（web-editor-text-run S1，R51）：&nbsp; 的
    // 实体解码本身不变（解析层 unescape 仍产 \u{a0}），
    // 但编辑对读侧自 S1 起把 U+00A0 归一为普通空格
    // （浏览器元素边界编辑伪影不入模型，见 inline_editor
    // fold_text）；旧期望「\u{a0} 直达模型」随口径废止。
    let nodes = editor_html_to_inlines("<span style=\"x\">净</span>a&lt;b&nbsp;c");
    assert_eq!(nodes, vec![plain("净a<b c")]);
}

#[test]
fn zwsp_placeholders_stripped() {
    let nodes = editor_html_to_inlines("前\u{200b}后<mark>亮\u{200b}</mark>");
    assert_eq!(nodes, vec![plain("前后==亮==")]);
    assert_eq!(
        editor_html_to_inlines("<mark class=\"moment-highlight\">\u{200b}</mark>"),
        vec![plain("")]
    );
}

#[test]
fn empty_inputs() {
    assert_eq!(inlines_to_editor_html(&[]), "");
    assert_eq!(editor_html_to_inlines(""), vec![plain("")]);
    literal_identity(vec![plain("")]);
}

#[test]
fn unclosed_markers_stay_literal() {
    literal_identity(vec![plain("只有**开头和==半截")]);
}

#[test]
fn multi_node_literal_concatenates_to_single() {
    // 多个纯文本节点（旧数据/合并残形）写读后归一为单节点，
    // 与原版 children[0] 形状对齐
    let nodes = vec![plain("甲"), plain("乙")];
    let back = editor_html_to_inlines(&inlines_to_editor_html(&nodes));
    assert_eq!(back, vec![plain("甲乙")]);
    fixed_point(nodes);
}

/// 涂装派生（S1）：蓝字标签/高亮由文本派生、读回逐节点
/// 恒等（涂装不入模型）；未涂装版保持纯字面（对照）。
#[test]
fn painted_derivation_roundtrip() {
    let nodes = vec![plain("周末 #露营 与 ==重点== 完毕")];
    let html = inlines_to_editor_html_painted(&nodes);
    // 涂装元素后的首个空格写 &nbsp;（元素边界续打口径，
    // 见 emit_painted/push_painted_text）；读回归一为
    // 普通空格、下方恒等断言即其证。
    assert_eq!(
        html,
        "周末 <span class=\"mn-tag-text\">#露营</span>&nbsp;与 <mark class=\"moment-highlight\">重点</mark>&nbsp;完毕"
    );
    // 读回恒等：span 剥壳、mark 还原字面 ==。
    assert_eq!(editor_html_to_inlines(&html), nodes);
    // 未涂装版无任何元素（行为对照不变）。
    assert_eq!(
        inlines_to_editor_html(&nodes),
        "周末 #露营 与 ==重点== 完毕"
    );
    // 高亮内的标签：mark 外层、span 内层。
    let nested = vec![plain("==#标签==外")];
    let html = inlines_to_editor_html_painted(&nested);
    assert_eq!(
        html,
        "<mark class=\"moment-highlight\"><span class=\"mn-tag-text\">#标签</span></mark>外"
    );
    assert_eq!(editor_html_to_inlines(&html), nested);
    // 下划线段内的标签同样涂装、往返保下划线节点；
    // 块尾即涂装元素（</span></u>）→ 尾附零宽锚。
    let u = vec![text("#线", &["underline"])];
    let html = inlines_to_editor_html_painted(&u);
    assert_eq!(
        html,
        "<u><span class=\"mn-tag-text\">#线</span></u>\u{200b}"
    );
    assert_eq!(editor_html_to_inlines(&html), u);
}

/// 涂装负对照：孤立 # 不成蓝字标签；用户字面敲入的
/// span 形文本只作转义文本、不成真元素。
#[test]
fn painted_block_end_element_gets_zwsp_anchor() {
    // 块尾涂装元素锚：蓝字标签/高亮收尾时尾附零宽空格，
    // 读回剥除、字面恒等不破。
    let nodes = vec![plain("#标签")];
    assert_eq!(
        inlines_to_editor_html_painted(&nodes),
        "<span class=\"mn-tag-text\">#标签</span>\u{200b}"
    );
    literal_identity_painted(nodes);
    let nodes = vec![plain("前 ==亮==")];
    assert_eq!(
        inlines_to_editor_html_painted(&nodes),
        "前 <mark class=\"moment-highlight\">亮</mark>\u{200b}"
    );
    literal_identity_painted(nodes);
    // 元素不在块尾则不附锚。
    let nodes = vec![plain("#标签 后")];
    assert_eq!(
        inlines_to_editor_html_painted(&nodes),
        "<span class=\"mn-tag-text\">#标签</span>&nbsp;后"
    );
    literal_identity_painted(nodes);
}

/// 标记族涂装（fix_web_todo_bold_literal）：结构化
/// bool 粗体（种子待办同形）与存量字面 ** 同派生
/// strong、不显字面；斜/删/码/粗斜同族；读回恒
/// 字面模型（涂装不入模型）。
#[test]
fn painted_mark_family_no_literal_leak() {
    // 种子待办形：children 单节点 bold bool。
    let seed_todo = vec![text("厨房插座至少留 6 个", &["bold"])];
    let html = inlines_to_editor_html_painted(&seed_todo);
    assert_eq!(html, "<strong>厨房插座至少留 6 个</strong>\u{200b}");
    assert!(!html.contains("**"), "literal leak: {html}");
    // 读回归一字面形（打开归一同形），再涂装不动点。
    let back = editor_html_to_inlines(&html);
    assert_eq!(back, vec![plain("**厨房插座至少留 6 个**")]);
    assert_eq!(inlines_to_editor_html_painted(&back), html);
    // 存量字面形同派生。
    literal_identity_painted(vec![plain("**粗**与*斜*与~~删~~与`码`")]);
    assert_eq!(
        inlines_to_editor_html_painted(&[plain("**粗**与*斜*与~~删~~与`码`")]),
        "<strong>粗</strong>与<em>斜</em>与<s>删</s>与<code>码</code>\u{200b}"
    );
    // 粗斜 *** 与嵌套标签/高亮。
    literal_identity_painted(vec![plain("***粗斜***")]);
    assert_eq!(
        inlines_to_editor_html_painted(&[plain("**#旅行 ==重点==**外")]),
        "<strong><span class=\"mn-tag-text\">#旅行</span>&nbsp;<mark class=\"moment-highlight\">重点</mark></strong>外"
    );
    literal_identity_painted(vec![plain("**#旅行 ==重点==**外")]);
    // 负对照：未闭合/内侧带空白不成形，字面保留。
    for s in ["**未闭合", "** 粗 **", "价 * 3 * 元", "a ~~ b"] {
        assert_eq!(
            inlines_to_editor_html_painted(&[plain(s)]),
            s,
            "negative control: {s}"
        );
    }
}

#[test]
fn painted_negative_controls() {
    let nodes = vec![plain("价格 # 5 元")];
    assert_eq!(
        inlines_to_editor_html_painted(&nodes),
        "价格 # 5 元"
    );
    let typed = vec![plain("<span class=\"mn-tag-text\">#假</span>")];
    let html = inlines_to_editor_html_painted(&typed);
    assert!(!html.contains("<span class=\"mn-tag-text\">#假</span>") || html.contains("&lt;span"));
    assert!(html.contains("&lt;span"));
    // 字面文本里的 #假 仍按文法派生真蓝字标签（与上行不冲突：
    // 派生只认文本 #、不认用户敲的元素形）。
    assert_eq!(editor_html_to_inlines(&html), typed);
}

/// NBSP 归一（S1）：浏览器在元素边界生成的 &nbsp; 折
/// 回为普通空格、不入模型；涂装读回同口径。
#[test]
fn nbsp_folded_to_space() {
    let back = editor_html_to_inlines("记：<span class=\"mn-tag-text\">#旅行</span>&nbsp;再");
    assert_eq!(back, vec![plain("记：#旅行 再")]);
    // 含 NBSP 的字面输入经写→读得空格形（登记口径差）。
    let back = editor_html_to_inlines(&inlines_to_editor_html(&[plain("甲\u{a0}乙")]));
    assert_eq!(back, vec![plain("甲 乙")]);
}

#[test]
fn html_stability_matrix() {
    for html in [
        "纯文本",
        "<b>粗</b>与<i>斜</i>",
        "<u>线</u>**字面粗**",
        "<a href=\"https://x.dev\">链</a>==亮==",
        "首行<br>次行",
        "<mark>亮</mark><code>码</code>",
        "前<u>**粗线**</u>后",
    ] {
        html_stable(html);
    }
}

/// 旧端保真（任务32）：未知 typed 行内节点（行内
/// 原子 quote/callout）经编辑对写→读五段全保——
/// 节点身份、calloutType、子文本、序位全在；编辑
/// 尾追加字后回收同保。负对照：坏 data-mn-atom
/// 属性回落剥壳保字、不伪造节点。
#[test]
fn opaque_atom_roundtrip_fidelity() {
    let atom = |ty: &str, s: &str| Node {
        node_type: Some(ty.into()),
        children: Some(vec![plain(s)]),
        ..Default::default()
    };
    let mut callout = atom("callout", "标注丁独有词");
    callout.callout_type = Some("warning".into());
    let kids = vec![
        plain("前文甲"),
        atom("quote", "引用乙独有词"),
        plain("中段丙"),
        callout,
        plain("尾文戊"),
    ];
    for html in [
        inlines_to_editor_html(&kids),
        inlines_to_editor_html_painted(&kids),
    ] {
        assert!(html.contains("mn-atom"), "{html}");
        assert!(html.contains("引用乙独有词"), "{html}");
        let back = editor_html_to_inlines(&html);
        assert_eq!(back, kids, "{html}");
        // 编辑尾追加：占位面外键入 Z，回收五段全保。
        let edited = format!("{html}Z");
        let back = editor_html_to_inlines(&edited);
        assert_eq!(back.len(), 5);
        assert_eq!(back[1].block_type(), Some("quote"));
        assert_eq!(back[3].block_type(), Some("callout"));
        assert_eq!(back[3].callout_type.as_deref(), Some("warning"));
        assert_eq!(back[4].text.as_deref(), Some("尾文戊Z"));
    }
    // 负对照：伪造/损坏原子属性不造节点，文本保。
    let back = editor_html_to_inlines(
        "<span class=\"mn-atom\" data-mn-atom=\"{bad\">保字</span>",
    );
    assert_eq!(back, vec![plain("保字")]);
    let back = editor_html_to_inlines(
        "<span data-mn-atom=\"{&quot;type&quot;:&quot;link&quot;}\">保字</span>",
    );
    assert_eq!(back, vec![plain("保字")]);
}

#[test]
fn painted_link_literal_derives_anchor_and_roundtrips() {
    // link×formula 混排：链接字面涂装派生 <a> 面，读回
    // 折字面恒等；非链接方括号字面不派生（负对照）。
    let kids = vec![plain("前文甲[链接文字](https://example.com)后文乙")];
    let html = inlines_to_editor_html_painted(&kids);
    assert!(
        html.contains("<a href=\"https://example.com\">链接文字</a>"),
        "{html}"
    );
    assert_eq!(editor_html_to_inlines(&html), kids);
    let plain_brackets = vec![plain("前文[注]后文")];
    let html = inlines_to_editor_html_painted(&plain_brackets);
    assert!(!html.contains("<a "), "{html}");
    assert_eq!(editor_html_to_inlines(&html), plain_brackets);
}

/// 选区含既有原子套标记保身份（I4）：高亮/链接/
/// 粗体元素罩住原子面时回收——原子节点逐字保留
/// （id/type/children 不改、不吞），文本段照常套
/// 标记；无文原子（divider）罩高亮不消失。
#[test]
fn mark_wrap_over_atom_preserves_identity() {
    let mut quote = Node {
        node_type: Some("quote".into()),
        id: Some("q1".into()),
        children: Some(vec![text("引粗", &["bold"])]),
        ..Default::default()
    };
    quote.callout_type = None;
    let divider = Node {
        node_type: Some("divider".into()),
        id: Some("d1".into()),
        ..Default::default()
    };
    let kids = vec![plain("甲"), quote.clone(), plain("丙"), divider.clone()];
    let html = inlines_to_editor_html(&kids);
    // 面内标记渲染 + 草稿属性（子编辑字面草稿单源）。
    assert!(html.contains("<b>引粗</b>"), "{html}");
    assert!(html.contains("data-mn-atom-draft=\"**引粗**\""), "{html}");
    for wrap in [
        format!("<mark>{html}</mark>"),
        format!("<b>{html}</b>"),
        format!("<a href=\"https://example.com\">{html}</a>"),
    ] {
        let back = editor_html_to_inlines(&wrap);
        let atoms: Vec<&Node> = back
            .iter()
            .filter(|n| matches!(n.block_type(), Some(t) if t != "link"))
            .collect();
        assert_eq!(atoms.len(), 2, "{wrap} -> {back:?}");
        assert_eq!(atoms[0], &quote, "quote 身份/children 不改");
        assert_eq!(atoms[1], &divider, "divider 不吞");
    }
    // 高亮文本段 == 落字面、原子子文本不被改写。
    let back = editor_html_to_inlines(&format!("<mark>{html}</mark>"));
    let joined: String = back.iter().map(|n| n.plain_text()).collect();
    assert!(joined.contains("==甲=="), "{back:?}");
    assert!(joined.contains("==丙=="), "{back:?}");
    assert_eq!(back[1].children.as_deref(), quote.children.as_deref());
}
