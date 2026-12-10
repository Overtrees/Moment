//! 行内原子 core 单源（一期引用 + callout；二期短代码
//! codeBlock，限单行；标题/表格不做，维持块级）。
//! 用户批准开三路的前提：
//! Web 止损门补跑过门 11/11（报告分支
//! docs/atom-gate-web-report 22774b7f）；旧端覆盖前提
//! ≥0.9.133-fix（iOS）/ 第五合流生产戳起（Web）——更旧
//! 版本编辑含原子段落仍按任务 30 结论损毁（iOS 连文本
//! 删），原子落盘后同步到未升级设备并被编辑的风险由
//! 产品认账，见 docs/reports/inline_atom_core_20261209.md。
//!
//! ## 节点 JSON 形状（Web/iOS 路接口约定，零迁移）
//! 原子就是既有块节点形嵌进段落 children，与文本/link
//! 节点混排，不新增字段、不改格式版本：
//! - 引用原子：`{"type":"quote","id":"<可选>","children":
//!   [<行内节点>…]}`（children 为文本/link 节点，同块级
//!   quote 的 children 形；无 text 字段）。
//! - callout 原子：`{"type":"callout","id":"<可选>",
//!   "calloutType":"note|tip|important|warning|caution",
//!   "children":[<行内节点>…]}`（calloutType 顶层键为
//!   规范形；读面兼容 attrs.calloutType 旧形，写面只产
//!   顶层键；白名单外归一 note）。
//! - 短代码原子（二期）：`{"type":"codeBlock","id":
//!   "<可选>","children":[{"text":"<单行代码>"}]}`，与
//!   块级 codeBlock 同形（无语言字段，块级亦无）；内文
//!   是字面量不是 MD——标记/链接形逐字保真、不解析、
//!   不带标记位。多行代码维持块级：validate 对多行/
//!   空/带标记子节点的代码原子报账，读面仍保真不拒读
//!   （同「报账不改写」口径），插入面（双端路）只产
//!   单行。
//! - 宿主：`{"type":"paragraph","children":[文本, 原子,
//!   文本…]}`。原子内不再嵌原子（validate 报账）；未知
//!   typed 子节点仍走任务 32 不透明占位保真，不在本白
//!   名单内、不被本模块改写。
//! - 呈现/编辑（双端路）：原子为不可拆整体（光标整格
//!   跨越、删除整删、点按进子编辑改 children）；core 只
//!   定模型/往返/派生取材，不定几何。
//!
//! ## MD 扩展语法（导出/导入保真）
//! 标准 MD 无行内引用/callout 语法，自家扩展（与 wiki
//! `[[目标]]` 族以 `moment-` 前缀区分，他家工具显字面
//! 量、内容不丢）：
//! - `[[moment-quote:<内文 MD>]]`
//! - `[[moment-callout:<variant>:<内文 MD>]]`
//! - `[[moment-code:<单行代码字面>]]`（映射 codeBlock
//!   原子；内文字面不作 MD 解析）
//! quote/callout 内文为行内 MD 源形（标记折回同导出
//! 面），code 内文为代码字面；内文中的
//! `\`、`]`、换行、回车以 `\\`、`\]`、`\n`、`\r` 转义，
//! 故内文可含 `]]`/多行/字面反斜杠无损往返。未闭合/
//! 变体非法（白名单外按 note 收、非小写字母形不收）
//! 的形不成立原子、按字面文本处理。保留语法：普通文
//! 本字面写出该形会被导入识别为原子（同 wiki 保留
//! 语义，登记在案）。
//! 导入两路同源：MD 源段预览经 `md::InlineSeg::Atom`
//! （parse_md_document 行内解析识别）；落节点经
//! [`md_line_to_children`]（整行 MD → 段落 children，
//! 外层标记一并解析为标记文本节点）。
//!
//! ## 导出压平/保真口径
//! - MD 导出：原子出扩展语法（保真），不再压平。
//! - HTML 导出（inlines_to_html）：原子出
//!   `<span class="mn-atom-inline mn-atom-quote"
//!   data-moment-atom="quote">内文 HTML</span>` /
//!   callout 加 `mn-atom-callout-<variant>` 类与
//!   `data-callout-type="<variant>"` / codeBlock 出
//!   `mn-atom-code` 类、`data-moment-atom="codeBlock"`
//!   且内文包 `<code>` 字面转义（保真面，双端样式消费
//!   同一类名；未知 typed 节点仍压平显字）。
//! - plain_text/搜索：递归已通（Node::plain_text /
//!   search haystack），原子文本在序、可跨边界命中。
//! - 摘要/标签取材：[`paragraph_summary_source`] 全段
//!   递归纯文本（文本/link/原子按序全含——首子口径在
//!   原子混排下截断原子后内容、段首原子 Web 侧空摘
//!   要，2026-12-10 列表预览修复整替）、
//!   [`paragraph_tag_source`] 直属文本 + quote/callout
//!   原子下钻（原子内标签可检；codeBlock 内文是代码
//!   字面、`#` 不成标签，不下钻；link 仍不下钻，旧
//!   口径不变）。双端
//!   路改消费这两点，不再各持首子/直属取材。

use crate::md::InlineSeg;
use crate::model::Node;

/// 行内原子白名单（一期引用 + callout，二期短代码
/// codeBlock 限单行；标题/表格明确不做）。
pub const INLINE_ATOM_TYPES: [&str; 3] = ["quote", "callout", "codeBlock"];

/// callout 变体白名单（与块级 callout 同集）。
pub const CALLOUT_VARIANTS: [&str; 5] = ["note", "tip", "important", "warning", "caution"];

pub fn is_inline_atom_type(ty: &str) -> bool {
    INLINE_ATOM_TYPES.contains(&ty)
}

/// 该节点是否为已知行内原子（quote/callout/codeBlock）。
/// 与 `inline_editor::is_opaque_atom`（任意 typed 非
/// link，含未知型）分工：本判定是语义白名单，彼判定
/// 是保真占位面——已知原子在编辑面仍可走占位往返，
/// 呈现/子编辑由双端路接管。
pub fn is_inline_atom(node: &Node) -> bool {
    matches!(node.block_type(), Some(t) if is_inline_atom_type(t))
}

/// callout 变体归一单源（白名单外/缺失 → note；
/// 大小写不敏感）。导出 MD/HTML、MD 语法解析共用。
pub fn normalize_callout_variant(raw: Option<&str>) -> &'static str {
    let lower = raw.unwrap_or("note").to_lowercase();
    CALLOUT_VARIANTS
        .iter()
        .find(|v| **v == lower)
        .copied()
        .unwrap_or("note")
}

/// 节点的 callout 变体（顶层 calloutType 规范形；
/// attrs 无此键建模，Value 面旧形由导出层承接）。
pub fn atom_callout_variant(node: &Node) -> &'static str {
    normalize_callout_variant(node.callout_type.as_deref())
}

/// 构造引用原子（规范形：type + 可选 id + children，
/// 无 text）。id 由调用方按双端 id 生成口径供给，
/// None 时不落 id 键。
pub fn make_quote_atom(id: Option<String>, children: Vec<Node>) -> Node {
    Node {
        node_type: Some("quote".into()),
        id,
        children: Some(children),
        ..Default::default()
    }
}

/// 构造 callout 原子（calloutType 顶层键、变体先归一）。
pub fn make_callout_atom(id: Option<String>, variant: &str, children: Vec<Node>) -> Node {
    Node {
        node_type: Some("callout".into()),
        id,
        callout_type: Some(normalize_callout_variant(Some(variant)).into()),
        children: Some(children),
        ..Default::default()
    }
}

/// 构造短代码原子（规范形：type=codeBlock + 可选 id
/// + 单个纯文本子节点，无语言字段）。不截断不改写：
/// 多行/空内文由 validate 报账、插入面只产单行。
pub fn make_code_atom(id: Option<String>, code: &str) -> Node {
    Node {
        node_type: Some("codeBlock".into()),
        id,
        children: Some(vec![Node {
            text: Some(code.into()),
            ..Default::default()
        }]),
        ..Default::default()
    }
}

/// 模型校验（报账不改写）：原子嵌原子、原子带 text、
/// callout 变体非白名单原值、原子 children 缺失/为空、
/// codeBlock 原子多行/空内文/子节点非纯文本。
/// 未知 typed 子节点不报（不透明保真面，任务 32）。
/// 返回问题描述列，空 = 合规。双端落盘前/导入后可
/// 消费作 Diag 账，core 不据此拒读（读面恒保真）。
pub fn validate_inline_atoms(doc: &[Node]) -> Vec<String> {
    let mut issues = Vec::new();
    for (bi, block) in doc.iter().enumerate() {
        validate_children(block, bi, false, &mut issues);
    }
    issues
}

fn validate_children(node: &Node, block_idx: usize, inside_atom: bool, issues: &mut Vec<String>) {
    let Some(kids) = &node.children else { return };
    for kid in kids {
        if is_inline_atom(kid) {
            let ty = kid.block_type().unwrap_or("");
            if inside_atom {
                issues.push(format!("block {block_idx}: {ty} atom nested inside atom"));
            }
            if kid.text.is_some() {
                issues.push(format!("block {block_idx}: {ty} atom carries text field"));
            }
            match &kid.children {
                None => issues.push(format!("block {block_idx}: {ty} atom missing children")),
                Some(c) if c.is_empty() => {
                    issues.push(format!("block {block_idx}: {ty} atom empty children"))
                }
                _ => {}
            }
            if ty == "codeBlock" {
                let plain = kid.plain_text();
                if plain.is_empty() {
                    issues.push(format!(
                        "block {block_idx}: codeBlock atom empty code"
                    ));
                } else if plain.contains(['\n', '\r']) {
                    issues.push(format!(
                        "block {block_idx}: codeBlock atom not single-line \
                         (multiline code stays block-level)"
                    ));
                }
                if let Some(c) = &kid.children {
                    let marked = c.iter().any(|n| {
                        n.node_type.is_some()
                            || n.bold == Some(true)
                            || n.italic == Some(true)
                            || n.underline == Some(true)
                            || n.strikethrough == Some(true)
                            || n.code == Some(true)
                    });
                    if marked {
                        issues.push(format!(
                            "block {block_idx}: codeBlock atom children \
                             must be plain text (code is literal)"
                        ));
                    }
                }
            }
            if ty == "callout" {
                if let Some(raw) = &kid.callout_type {
                    if !CALLOUT_VARIANTS.contains(&raw.as_str()) {
                        issues.push(format!(
                            "block {block_idx}: callout variant {raw:?} \
                             outside whitelist (reads as note)"
                        ));
                    }
                }
            }
            validate_children(kid, block_idx, true, issues);
        } else {
            validate_children(kid, block_idx, inside_atom, issues);
        }
    }
}

/// 摘要取材（段落）：全段递归纯文本——直属文本、
/// link 子文本、行内原子（quote/callout）内文与未
/// 知 typed 子节点文本按文档序全含，与 plain_text/
/// 搜索 haystack 同面（显字不吞字）。旧首子口径
/// （含一期「首子递归下钻」）在混排段落截断首子之
/// 后全部内容：[文本, 原子, 文本] 只剩原子前文本、
/// 段首原子在 Web 首子 text 取材下整段丢失——列表
/// 预览原子后截断即此。字面 MD 标记仍在文本内，
/// 由 preview::strip_markdown_preview 剥除；调用方
/// trim/判空口径不变。
pub fn paragraph_summary_source(node: &Node) -> String {
    node.plain_text()
}

/// 标签扫描取材（段落）：直属文本顺序拼接 + quote/
/// callout 原子树下钻（原子内 #标签 可检）；codeBlock
/// 内文是代码字面（`#` 不成标签）与 link 等其他容器
/// 不下钻（旧口径不变，避免误检标签）。
pub fn paragraph_tag_source(node: &Node) -> String {
    let mut out = String::new();
    if let Some(kids) = &node.children {
        for kid in kids {
            if let Some(t) = &kid.text {
                out.push_str(t);
            } else if is_inline_atom(kid)
                && kid.block_type() != Some("codeBlock")
            {
                out.push_str(&kid.plain_text());
            }
        }
    }
    out
}

// ===== MD 扩展语法编解码 =====

fn escape_atom_inner(inner_md: &str) -> String {
    let mut out = String::with_capacity(inner_md.len());
    for c in inner_md.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            ']' => out.push_str("\\]"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            _ => out.push(c),
        }
    }
    out
}

fn unescape_atom_inner(escaped: &str) -> String {
    let mut out = String::with_capacity(escaped.len());
    let mut chars = escaped.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some('\\') => out.push('\\'),
                Some(']') => out.push(']'),
                Some('n') => out.push('\n'),
                Some('r') => out.push('\r'),
                Some(other) => {
                    out.push('\\');
                    out.push(other);
                }
                None => out.push('\\'),
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// 原子 → MD 扩展语法串。`inner_md` 为内文行内 MD
/// 源形（导出层折回后传入）；variant 先归一。
pub fn atom_to_md(ty: &str, variant: Option<&str>, inner_md: &str) -> String {
    let body = escape_atom_inner(inner_md);
    match ty {
        "codeBlock" => format!("[[moment-code:{body}]]"),
        "callout" => format!(
            "[[moment-callout:{}:{body}]]",
            normalize_callout_variant(variant)
        ),
        _ => format!("[[moment-quote:{body}]]"),
    }
}

/// chars[i..] 处解析原子扩展语法：成立回
/// (type, variant, 内文 MD 原文[已反转义], 消费字符数)；
/// 不成立回 None（调用方按字面处理）。md 行内解析与
/// 落节点导入共用此扫描单源。
pub fn scan_atom_md_at(
    chars: &[char],
    i: usize,
) -> Option<(&'static str, Option<&'static str>, String, usize)> {
    let rest: String = chars[i..].iter().collect();
    let (ty, variant, head_len) = if rest.starts_with("[[moment-code:") {
        ("codeBlock", None, "[[moment-code:".len())
    } else if let Some(tail) = rest.strip_prefix("[[moment-quote:") {
        let _ = tail;
        ("quote", None, "[[moment-quote:".len())
    } else if let Some(tail) = rest.strip_prefix("[[moment-callout:") {
        // 变体段：小写字母串 + ':'；白名单外归一 note
        // 仍成立（与块级 callout 读面同口径），形态
        // 非法（空/含非字母）不成立。
        let vlen = tail
            .chars()
            .take_while(|c| c.is_ascii_lowercase())
            .map(|c| c.len_utf8())
            .sum::<usize>();
        if vlen == 0 || !tail[vlen..].starts_with(':') {
            return None;
        }
        let variant = normalize_callout_variant(Some(&tail[..vlen]));
        (
            "callout",
            Some(variant),
            "[[moment-callout:".len() + vlen + 1,
        )
    } else {
        return None;
    };
    // 内文扫描：转义对整对跳过，未转义 `]]` 收口；
    // 裸换行不成立（导出恒转义，裸形按字面保字）。
    let body_chars: Vec<char> = rest[head_len..].chars().collect();
    let mut j = 0;
    let mut escaped = String::new();
    while j < body_chars.len() {
        let c = body_chars[j];
        if c == '\\' && j + 1 < body_chars.len() {
            escaped.push(c);
            escaped.push(body_chars[j + 1]);
            j += 2;
            continue;
        }
        if c == '\n' || c == '\r' {
            return None;
        }
        if c == ']' && body_chars.get(j + 1) == Some(&']') {
            let consumed = rest[..head_len].chars().count() + j + 2;
            return Some((ty, variant, unescape_atom_inner(&escaped), consumed));
        }
        escaped.push(c);
        j += 1;
    }
    None
}

/// 整行 MD → 段落 children（导入落节点）：原子语法
/// 成原子节点，其余行内 MD 解析为标记文本/link 节点
/// （经 parse_md_document 行内段转换，与预览同源）。
/// 空行回空列。原子 id 不生成（导入方按其 id 口径
/// 补，或留空——模型 id 可选）。
pub fn md_line_to_children(line: &str) -> Vec<Node> {
    let blocks = crate::md::parse_md_document(line);
    let mut out = Vec::new();
    for block in &blocks {
        if let crate::md::MdBlock::Para { segs } = block {
            segs_to_nodes(segs, &mut out, &Marks::default());
        }
    }
    out
}

#[derive(Clone, Default)]
struct Marks {
    bold: bool,
    italic: bool,
    underline: bool,
    strikethrough: bool,
    code: bool,
}

fn text_node(text: String, marks: &Marks) -> Node {
    Node {
        text: Some(text),
        bold: marks.bold.then_some(true),
        italic: marks.italic.then_some(true),
        underline: marks.underline.then_some(true),
        strikethrough: marks.strikethrough.then_some(true),
        code: marks.code.then_some(true),
        ..Default::default()
    }
}

/// InlineSeg 列 → 行内节点列（标记下推到文本节点，
/// 与落盘标记形同构；高亮回 `==…==` 字面形、公式回
/// `$…$` 源形、wiki 回 `[[…]]` 源形——均为既有行内
/// 源形约定，往返恒等）。
fn segs_to_nodes(segs: &[InlineSeg], out: &mut Vec<Node>, marks: &Marks) {
    for seg in segs {
        match seg {
            InlineSeg::Text(t) => {
                if !t.is_empty() {
                    out.push(text_node(t.clone(), marks));
                }
            }
            InlineSeg::Code(t) => {
                let mut m = marks.clone();
                m.code = true;
                out.push(text_node(t.clone(), &m));
            }
            InlineSeg::Strong(c) => {
                let mut m = marks.clone();
                m.bold = true;
                segs_to_nodes(c, out, &m);
            }
            InlineSeg::Em(c) => {
                let mut m = marks.clone();
                m.italic = true;
                segs_to_nodes(c, out, &m);
            }
            InlineSeg::Underline(c) => {
                let mut m = marks.clone();
                m.underline = true;
                segs_to_nodes(c, out, &m);
            }
            InlineSeg::Del(t) => {
                let mut m = marks.clone();
                m.strikethrough = true;
                out.push(text_node(t.clone(), &m));
            }
            InlineSeg::Highlight(t) => {
                out.push(text_node(format!("=={t}=="), marks));
            }
            InlineSeg::Sup(t) => {
                out.push(text_node(format!("^({t})^"), marks));
            }
            InlineSeg::Sub(t) => {
                out.push(text_node(format!("~({t})~"), marks));
            }
            InlineSeg::Link { href, children } => {
                let mut kids = Vec::new();
                segs_to_nodes(children, &mut kids, marks);
                out.push(Node {
                    node_type: Some("link".into()),
                    url: Some(href.clone()),
                    children: Some(kids),
                    ..Default::default()
                });
            }
            InlineSeg::Image { src, alt } => {
                out.push(text_node(format!("![{alt}]({src})"), marks));
            }
            InlineSeg::Wiki { target, label } => {
                let src = if label.is_empty() || label == target {
                    format!("[[{target}]]")
                } else {
                    format!("[[{target}|{label}]]")
                };
                out.push(text_node(src, marks));
            }
            InlineSeg::FootRef { .. } => {}
            InlineSeg::Math { tex, display, .. } => {
                let src = if *display {
                    format!("$${tex}$$")
                } else {
                    format!("${tex}$")
                };
                out.push(text_node(src, marks));
            }
            InlineSeg::Break => out.push(text_node("\n".into(), marks)),
            InlineSeg::Atom {
                kind,
                callout_type,
                children,
            } => {
                if kind == "codeBlock" {
                    // 代码内文是字面：预览段恒单个 Text，
                    // 直落纯文本子节点、不经标记转换。
                    let code: String = children
                        .iter()
                        .map(|c| match c {
                            InlineSeg::Text(t) => t.as_str(),
                            _ => "",
                        })
                        .collect();
                    out.push(make_code_atom(None, &code));
                } else {
                    let mut kids = Vec::new();
                    segs_to_nodes(children, &mut kids, &Marks::default());
                    out.push(if kind == "callout" {
                        make_callout_atom(
                            None,
                            callout_type.as_deref().unwrap_or("note"),
                            kids,
                        )
                    } else {
                        make_quote_atom(None, kids)
                    });
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    fn para(children: Vec<Node>) -> Node {
        Node {
            node_type: Some("paragraph".into()),
            id: Some("p1".into()),
            children: Some(children),
            ..Default::default()
        }
    }
    fn text(t: &str) -> Node {
        Node {
            text: Some(t.into()),
            ..Default::default()
        }
    }

    /// 模型形状：构造器产规范 JSON（顶层 calloutType、
    /// 无 text、无新字段），序列化往返逐节点恒等；
    /// 二期 codeBlock 入白名单；负对照 heading/table 不入。
    #[test]
    fn atom_node_shape_zero_migration() {
        let doc = vec![para(vec![
            text("前文甲"),
            make_quote_atom(Some("q1".into()), vec![text("引用乙")]),
            text("中段丙"),
            make_callout_atom(Some("c1".into()), "warning", vec![text("标注丁")]),
            text("尾文戊"),
        ])];
        let v = serde_json::to_value(&doc).unwrap();
        assert_eq!(
            v,
            json!([{"type":"paragraph","id":"p1","children":[
                {"text":"前文甲"},
                {"type":"quote","id":"q1","children":[{"text":"引用乙"}]},
                {"text":"中段丙"},
                {"type":"callout","id":"c1","calloutType":"warning",
                 "children":[{"text":"标注丁"}]},
                {"text":"尾文戊"}]}])
        );
        let back: Vec<Node> = serde_json::from_value(v).unwrap();
        assert_eq!(back, doc);
        assert!(is_inline_atom_type("codeBlock"));
        assert_eq!(
            serde_json::to_value(make_code_atom(Some("k1".into()), "let x = 1;"))
                .unwrap(),
            json!({"type":"codeBlock","id":"k1",
                   "children":[{"text":"let x = 1;"}]})
        );
        for ty in ["heading", "table", "todo", "link"] {
            assert!(!is_inline_atom_type(ty), "{ty} must stay block-level");
        }
        // 变体归一：白名单外/大小写 → note/小写。
        assert_eq!(normalize_callout_variant(Some("WARNING")), "warning");
        assert_eq!(normalize_callout_variant(Some("bogus")), "note");
        assert_eq!(normalize_callout_variant(None), "note");
    }

    /// 校验报账：嵌套原子/带 text/空 children/非法
    /// 变体逐项报；合规文档与未知 typed 节点不报。
    #[test]
    fn validate_reports_shape_violations_only() {
        let good = vec![para(vec![
            text("甲"),
            make_quote_atom(None, vec![text("乙")]),
            Node {
                node_type: Some("futureThing".into()),
                children: Some(vec![text("丙")]),
                ..Default::default()
            },
        ])];
        assert!(validate_inline_atoms(&good).is_empty());
        let bad = vec![para(vec![
            make_quote_atom(
                None,
                vec![make_callout_atom(None, "note", vec![text("嵌")])],
            ),
            Node {
                text: Some("带字".into()),
                ..make_quote_atom(None, vec![])
            },
            Node {
                callout_type: Some("bogus".into()),
                ..make_callout_atom(None, "note", vec![text("丁")])
            },
        ])];
        let issues = validate_inline_atoms(&bad);
        assert_eq!(issues.len(), 4, "{issues:?}");
    }

    /// 摘要/标签下钻：摘要全段按序（段首原子非空、
    /// 原子后文本不截断、多 run 全含——旧首子口径
    /// 改判，2026-12-10 列表预览原子后截断修复）；
    /// 负对照：link 内标签仍不下钻（标签面），但
    /// link 文本入摘要面（显字不吞字）。
    #[test]
    fn summary_and_tag_sources_drill_into_atoms() {
        let head_atom = para(vec![
            make_quote_atom(None, vec![text("引首 #原子签")]),
            text("尾 #尾签"),
        ]);
        assert_eq!(
            paragraph_summary_source(&head_atom),
            "引首 #原子签尾 #尾签"
        );
        assert_eq!(paragraph_tag_source(&head_atom), "引首 #原子签尾 #尾签");
        // 原子居中：原子前后文本与原子内文全含（旧
        // 首子口径只剩「前文甲」）。
        let mid_atom = para(vec![
            text("前文甲"),
            make_callout_atom(None, "note", vec![text("标注乙")]),
            text("后文丙"),
        ]);
        assert_eq!(
            paragraph_summary_source(&mid_atom),
            "前文甲标注乙后文丙"
        );
        let plain = para(vec![text("首 run"), text("次 run")]);
        assert_eq!(paragraph_summary_source(&plain), "首 run次 run");
        let with_link = para(vec![
            text("甲"),
            Node {
                node_type: Some("link".into()),
                url: Some("https://example.com".into()),
                children: Some(vec![text("#链签")]),
                ..Default::default()
            },
        ]);
        assert_eq!(paragraph_tag_source(&with_link), "甲");
        assert_eq!(paragraph_summary_source(&with_link), "甲#链签");
        assert_eq!(paragraph_summary_source(&para(vec![])), "");
    }

    /// MD 语法编解码：内文含 `]]`/反斜杠/多行/字面
    /// `\n` 无损；未闭合/裸换行/变体形态非法不成立。
    #[test]
    fn atom_md_syntax_escape_roundtrip() {
        for inner in ["普通", "含]]闭", "反\\斜", "两\n行", "字面\\n形", "]单"] {
            let md = atom_to_md("quote", None, inner);
            let chars: Vec<char> = md.chars().collect();
            let (ty, variant, back, consumed) = scan_atom_md_at(&chars, 0).expect("scan");
            assert_eq!(ty, "quote");
            assert_eq!(variant, None);
            assert_eq!(back, inner);
            assert_eq!(consumed, chars.len());
        }
        let md = atom_to_md("callout", Some("bogus"), "正文");
        assert_eq!(md, "[[moment-callout:note:正文]]");
        for bad in [
            "[[moment-quote:未闭合",
            "[[moment-quote:裸\n行]]",
            "[[moment-callout::正文]]",
            "[[moment-callout:Warning:正文]]",
            "[[wiki目标]]",
        ] {
            let chars: Vec<char> = bad.chars().collect();
            assert!(scan_atom_md_at(&chars, 0).is_none(), "{bad}");
        }
    }
}
