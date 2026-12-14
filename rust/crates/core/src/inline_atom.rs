//! 行内原子 core 单源（一期引用 + callout；二期短代码
//! codeBlock，限单行；三期用户 2026-12-12 裁定除表格外
//! 全型同行混排：heading/todo/列表/mathBlock/divider/
//! image/imageTextRow/gallery/formula 入集，table 维持
//! 块级、段中插入由编辑端拆段保文本；卡块 imgTextCard/
//! musicCard 冻结不入集）。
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
//!   块级 codeBlock 同形；语言位 attrs.lang（围栏 info
//!   首词归一，2026-12-14 I2 字段化，存量无键双读不迁
//!   移、无语言不落键逐字同存量）；内文
//!   是字面量不是 MD——标记/链接形逐字保真、不解析、
//!   不带标记位。多行代码维持块级：validate 对多行/
//!   空/带标记子节点的代码原子报账，读面仍保真不拒读
//!   （同「报账不改写」口径），插入面（双端路）只产
//!   单行。
//! - 三期扩集（存储型名认既有块名，不新造模型）：
//!   heading（attrs.level 1..3）/ todo（attrs.checked）/
//!   bulleted-list / numbered-list（attrs.start，children
//!   为 list-item，项内可嵌子列表——结构嵌套非原子嵌
//!   原子）/ divider（无内文）/ image（attrs.fileId|url）/
//!   gallery（attrs.items）/ imageTextRow（attrs.fileId +
//!   children 文本）与块级同形嵌段 children。mathBlock/
//!   formula 存量无 typed 块形（段内 `$$…$$`/`$…$` MD
//!   源形双读保留、不强制迁移），原子形取斜杠 act 名
//!   为 type、children 单个纯文本 tex（单行，字面不解
//!   析，同 codeBlock 口径）。存量块级与新原子双读并
//!   存；旧端对新 typed 子节点走不透明占位保真（任务
//!   32，inline_editor::is_opaque_atom 泛型判定已覆盖
//!   全型，含附件 fileId 原样往返）。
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
//!   原子；内文字面不作 MD 解析）。带语言时走头 JSON 形
//!   `[[moment-code:{"attrs":{"lang":"rust"}}\n<内文>]]`
//!   （三期头形同族；无语言恒旧形逐字不变。导入认头须
//!   首行恰为该形 JSON 对象——旧形内文首行恰为此 JSON
//!   且带续行者会被认头，登记为保留语法同族边界）
//! - 三期型：`[[moment-<slug>:<头 JSON>\n<内文>]]`
//!   （内文空时无 `\n` 与内文段），slug = heading/
//!   todo/bullet-list/number-list/math-block/formula/
//!   divider/image/gallery/image-text-row；头 JSON 为
//!   节点字段面（attrs 及 url/caption/name 等顶层键，
//!   不含 type/id/children/text），内文为行内 MD 源形
//!   （math/formula 为 tex 字面、divider/image/gallery
//!   恒空、列表为逐项 `[[moment-list-item:<头>\n<项
//!   内文>]]` 拼接、项内子列表同形递归）。头 JSON 非
//!   对象形不成立原子、按字面处理。id 不入 MD（同一
//!   期口径，导入方补 id）。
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
//! - HTML 导出（inlines_to_html）：逐型 span 面
//!   `mn-atom-inline mn-atom-<型>` +
//!   `data-moment-atom="<type>"` 与关键字段 data 属
//!   性（callout variant / heading level / todo
//!   checked / 列表 start 语义 ul-ol / 公式 MathML +
//!   data-tex / 媒体 file-id 占位或直链 img / divider
//!   separator 空面；保真面，双端样式消费同一类名；
//!   未知 typed 节点仍压平显字）。
//! - plain_text/搜索：递归已通（Node::plain_text /
//!   search haystack），原子文本在序、可跨边界命中。
//! - 摘要/标签取材：[`paragraph_summary_source`] 全段
//!   递归纯文本（文本/link/原子按序全含——首子口径在
//!   原子混排下截断原子后内容、段首原子 Web 侧空摘
//!   要，2026-12-10 列表预览修复整替）、
//!   [`paragraph_tag_source`] 直属文本 + 文本型原子
//!   下钻（原子内标签可检；字面型/无内文型不下钻，
//!   `#` 不成标签；link 仍不下钻，旧口径不变）。双端
//!   路改消费这两点，不再各持首子/直属取材。

use crate::md::InlineSeg;
use crate::model::{Attrs, GalleryEntry, Node};

/// 行内原子白名单（一期 quote/callout、二期 codeBlock
/// 限单行、三期除表格外全型：heading/todo/双列表/
/// mathBlock/divider/image/imageTextRow/gallery/
/// formula）。负集：table 维持块级；imgTextCard/
/// musicCard 卡块冻结；video/attachment/link-card 等
/// 未入扩集清单者维持块级（段内出现走不透明占位保
/// 真，不损毁）。list-item 是列表原子结构子型、非独
/// 立行内原子，不入本表。
pub const INLINE_ATOM_TYPES: [&str; 13] = [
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
];

/// 内文字面型（children 单个纯文本、不作 MD 解析、
/// 标签不下钻）：codeBlock/mathBlock/formula。
pub fn is_literal_atom_type(ty: &str) -> bool {
    matches!(ty, "codeBlock" | "mathBlock" | "formula")
}

/// callout 变体白名单（与块级 callout 同集）。
pub const CALLOUT_VARIANTS: [&str; 5] = ["note", "tip", "important", "warning", "caution"];

pub fn is_inline_atom_type(ty: &str) -> bool {
    INLINE_ATOM_TYPES.contains(&ty)
}

/// 该节点是否为已知行内原子（白名单全集）。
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

/// 代码语言归一单源（围栏 info / attrs.lang / 子编辑
/// chip / 导出围栏共用）：取首个空白分隔词（CommonMark
/// info 首词即语言、余词为属性串不入字段，与 md 解析
/// MdBlock::Code 同口径），大小写保留（chip/围栏原样
/// 回显）；空/含反引号（围栏 info 非法形）/含引号尖括
/// 号（HTML 属性面）/控制字符/超 64 字符回 None（无语
/// 言形，正文恒保不丢字）。
pub fn normalize_code_lang(raw: Option<&str>) -> Option<String> {
    let tok = raw?.split_whitespace().next()?;
    if tok.is_empty()
        || tok.chars().count() > 64
        || tok.chars().any(|c| {
            c.is_control() || matches!(c, '`' | '"' | '\'' | '<' | '>' | '&')
        })
    {
        return None;
    }
    Some(tok.to_string())
}

/// 节点的代码语言（attrs.lang 归一读；存量无键/非法
/// 值恒 None 无语言面，读面不拒不改写）。
pub fn code_lang(node: &Node) -> Option<String> {
    normalize_code_lang(node.attrs.lang.as_deref())
}

/// 子编辑语言 chip 集单源（双端面板共用序；Web 经桥
/// 注入、iOS 静态锁对账本表。集外存量语言由面板以当
/// 前值 chip 承接、不在集内强改）。
pub const CODE_LANG_CHIPS: [&str; 16] = [
    "rust", "swift", "python", "javascript", "typescript", "go", "java",
    "c", "cpp", "html", "css", "json", "markdown", "bash", "sql", "kotlin",
];

/// 构造短代码原子（规范形：type=codeBlock + 可选 id
/// + 单个纯文本子节点；lang 归一后落 attrs.lang、无语
/// 言不落 attrs 键与存量逐字一致）。不截断不改写：
/// 多行/空内文由 validate 报账、插入面只产单行。
pub fn make_code_atom(id: Option<String>, code: &str, lang: Option<&str>) -> Node {
    Node {
        node_type: Some("codeBlock".into()),
        id,
        attrs: Attrs {
            lang: normalize_code_lang(lang),
            ..Default::default()
        },
        children: Some(vec![Node {
            text: Some(code.into()),
            ..Default::default()
        }]),
        ..Default::default()
    }
}

fn atom_node(ty: &str, id: Option<String>, attrs: Attrs, children: Option<Vec<Node>>) -> Node {
    Node {
        node_type: Some(ty.into()),
        id,
        attrs,
        children,
        ..Default::default()
    }
}

fn literal_atom(ty: &str, id: Option<String>, text: &str) -> Node {
    atom_node(
        ty,
        id,
        Attrs::default(),
        Some(vec![Node {
            text: Some(text.into()),
            ..Default::default()
        }]),
    )
}

/// 构造标题原子（level 钳 1..3，插入面三档；存量
/// 4..6 级块级标题不经此构造、双读保留）。
pub fn make_heading_atom(id: Option<String>, level: i64, children: Vec<Node>) -> Node {
    atom_node(
        "heading",
        id,
        Attrs {
            level: Some(level.clamp(1, 3)),
            ..Default::default()
        },
        Some(children),
    )
}

/// 构造待办原子（checked 恒落 attrs，含 false）。
pub fn make_todo_atom(id: Option<String>, checked: bool, children: Vec<Node>) -> Node {
    atom_node(
        "todo",
        id,
        Attrs {
            checked: Some(checked),
            ..Default::default()
        },
        Some(children),
    )
}

/// 构造列表项（列表原子结构子型；children 为行内节
/// 点 + 可选嵌套列表原子，顺序即呈现序）。
pub fn make_list_item(id: Option<String>, children: Vec<Node>) -> Node {
    atom_node("list-item", id, Attrs::default(), Some(children))
}

/// 构造列表原子（ordered 决定型名；start 仅有序且
/// >1 时落 attrs，start<=1 为缺省形不落键——与块级
/// 列表写口径同源）。items 须为 list-item 节点。
pub fn make_list_atom(
    id: Option<String>,
    ordered: bool,
    start: u64,
    items: Vec<Node>,
) -> Node {
    atom_node(
        if ordered {
            "numbered-list"
        } else {
            "bulleted-list"
        },
        id,
        Attrs {
            start: (ordered && start > 1).then_some(start),
            ..Default::default()
        },
        Some(items),
    )
}

/// 构造块级公式原子（tex 单行字面，约束见 validate）。
pub fn make_math_block_atom(id: Option<String>, tex: &str) -> Node {
    literal_atom("mathBlock", id, tex)
}

/// 构造行内公式原子（$x$ 种子选中形态的 typed 形；
/// 存量 $…$ 文本段双读保留）。
pub fn make_formula_atom(id: Option<String>, tex: &str) -> Node {
    literal_atom("formula", id, tex)
}

/// 构造分割线原子（无内文、无 children 键）。
pub fn make_divider_atom(id: Option<String>) -> Node {
    atom_node("divider", id, Attrs::default(), None)
}

/// 构造图片原子（附件引用认 attrs.fileId、直链认
/// attrs.url，与块级 image 同形；空串不落键）。
pub fn make_image_atom(
    id: Option<String>,
    file_id: Option<String>,
    url: Option<String>,
) -> Node {
    atom_node(
        "image",
        id,
        Attrs {
            file_id: file_id.filter(|s| !s.is_empty()),
            url: url.filter(|s| !s.is_empty()),
            ..Default::default()
        },
        None,
    )
}

/// 构造画廊原子（items 条目 {fileId}|{url}，与块级
/// gallery 同形；附件引用普查全树递归认段内嵌套）。
pub fn make_gallery_atom(id: Option<String>, items: Vec<GalleryEntry>) -> Node {
    atom_node(
        "gallery",
        id,
        Attrs {
            items: Some(items),
            ..Default::default()
        },
        None,
    )
}

/// 构造图文行原子（attrs.fileId + children 文本，与
/// 块级 imageTextRow 同形；fileId 可空为占位态）。
pub fn make_image_text_row_atom(
    id: Option<String>,
    file_id: Option<String>,
    children: Vec<Node>,
) -> Node {
    atom_node(
        "imageTextRow",
        id,
        Attrs {
            file_id: file_id.filter(|s| !s.is_empty()),
            ..Default::default()
        },
        Some(children),
    )
}

/// 模型校验（报账不改写）：逐型 inner 约束——
/// 原子嵌原子（列表项为行宿主、项内原子与子列表
/// 结构嵌套除外）、原子带 text、children 缺失/为空
/// （divider/image/gallery 无内文型除外、反报多余
/// children）、callout 变体、字面型（codeBlock/
/// mathBlock/formula）单行非空纯文本、heading level
/// 1..3、todo checked 在位、列表项型与 start、媒体
/// 引用在位（image/gallery；imageTextRow 占位可空）。
/// 块级同型节点本身不报（双读存量），只报其 children
/// 内的原子；未知 typed 子节点不报（不透明保真面，
/// 任务 32，含 table/imgTextCard/musicCard 段内出现）。
/// 返回问题描述列，空 = 合规。双端落盘前/导入后可
/// 消费作 Diag 账，core 不据此拒读（读面恒保真）。
pub fn validate_inline_atoms(doc: &[Node]) -> Vec<String> {
    let mut issues = Vec::new();
    for (bi, block) in doc.iter().enumerate() {
        validate_children(block, bi, false, &mut issues);
    }
    issues
}

/// 文本宿主型：其 children 内的白名单型节点即行内
/// 原子（段落为正宿主，标题/待办/引用/callout/列
/// 表项/图文行同为行宿主）。
fn is_text_host(ty: Option<&str>) -> bool {
    matches!(
        ty,
        Some(
            "paragraph"
                | "heading"
                | "todo"
                | "quote"
                | "callout"
                | "list-item"
                | "imageTextRow"
        )
    )
}

fn validate_children(
    node: &Node,
    block_idx: usize,
    inside_atom: bool,
    issues: &mut Vec<String>,
) {
    let Some(kids) = &node.children else { return };
    let host = is_text_host(node.block_type());
    for kid in kids {
        if host && is_inline_atom(kid) {
            // 列表项是行宿主：项内原子不算原子嵌原子
            // （列表原子结构为 list > item > 行内混排）。
            let nested = inside_atom && node.block_type() != Some("list-item");
            validate_atom(kid, block_idx, nested, issues);
        } else {
            validate_children(kid, block_idx, inside_atom, issues);
        }
    }
}

fn validate_atom(
    kid: &Node,
    block_idx: usize,
    nested: bool,
    issues: &mut Vec<String>,
) {
    let ty = kid.block_type().unwrap_or("");
    if nested {
        issues.push(format!(
            "block {block_idx}: {ty} atom nested inside atom"
        ));
    }
    if kid.text.is_some() {
        issues.push(format!(
            "block {block_idx}: {ty} atom carries text field"
        ));
    }
    let no_inner = matches!(ty, "divider" | "image" | "gallery");
    match &kid.children {
        None if !no_inner => issues.push(format!(
            "block {block_idx}: {ty} atom missing children"
        )),
        Some(c) if c.is_empty() && !no_inner => issues.push(format!(
            "block {block_idx}: {ty} atom empty children"
        )),
        Some(c) if !c.is_empty() && no_inner => issues.push(format!(
            "block {block_idx}: {ty} atom must not carry children"
        )),
        _ => {}
    }
    match ty {
        "callout" => {
            if let Some(raw) = &kid.callout_type {
                if !CALLOUT_VARIANTS.contains(&raw.as_str()) {
                    issues.push(format!(
                        "block {block_idx}: callout variant {raw:?} \
                         outside whitelist (reads as note)"
                    ));
                }
            }
        }
        "heading" => match kid.attrs.level {
            Some(1..=3) => {}
            other => issues.push(format!(
                "block {block_idx}: heading atom level {other:?} \
                 outside 1..=3"
            )),
        },
        "todo" => {
            if kid.attrs.checked.is_none() {
                issues.push(format!(
                    "block {block_idx}: todo atom missing attrs.checked"
                ));
            }
        }
        "bulleted-list" | "numbered-list" => {
            if ty == "bulleted-list" && kid.attrs.start.is_some() {
                issues.push(format!(
                    "block {block_idx}: bulleted-list atom carries attrs.start"
                ));
            }
            if kid.attrs.start == Some(0) {
                issues.push(format!(
                    "block {block_idx}: numbered-list atom start 0"
                ));
            }
            if let Some(items) = &kid.children {
                for item in items {
                    if !matches!(
                        item.block_type(),
                        Some("list-item" | "paragraph")
                    ) {
                        issues.push(format!(
                            "block {block_idx}: {ty} atom item type {:?} \
                             is not list-item",
                            item.block_type()
                        ));
                    }
                }
            }
        }
        "divider" => {
            if kid.attrs.text.is_some() {
                issues.push(format!(
                    "block {block_idx}: divider atom carries attrs.text \
                     (decorative_divider stays block-level)"
                ));
            }
        }
        "image" => {
            let has_ref = kid
                .attrs
                .file_id
                .as_deref()
                .is_some_and(|s| !s.is_empty())
                || kid
                    .attrs
                    .url
                    .as_deref()
                    .is_some_and(|s| !s.is_empty())
                || kid.url.as_deref().is_some_and(|s| !s.is_empty());
            if !has_ref {
                issues.push(format!(
                    "block {block_idx}: image atom missing fileId/url ref"
                ));
            }
        }
        "gallery" => match &kid.attrs.items {
            None => issues.push(format!(
                "block {block_idx}: gallery atom missing attrs.items"
            )),
            Some(items) if items.is_empty() => issues.push(format!(
                "block {block_idx}: gallery atom empty attrs.items"
            )),
            Some(items) => {
                for e in items {
                    let ok = e
                        .file_id
                        .as_deref()
                        .is_some_and(|s| !s.is_empty())
                        || e.url.as_deref().is_some_and(|s| !s.is_empty());
                    if !ok {
                        issues.push(format!(
                            "block {block_idx}: gallery atom item \
                             missing fileId/url ref"
                        ));
                    }
                }
            }
        },
        "imageTextRow" => {
            if kid.attrs.file_id.as_deref() == Some("") {
                issues.push(format!(
                    "block {block_idx}: imageTextRow atom empty fileId"
                ));
            }
        }
        _ if is_literal_atom_type(ty) => {
            // 语言位只认 codeBlock 且须归一形（写面
            // normalize_code_lang 单源）；其余字面型带
            // lang/非归一值报账不改写（读面恒无语言）。
            if let Some(raw) = &kid.attrs.lang {
                if ty != "codeBlock"
                    || normalize_code_lang(Some(raw)).as_deref()
                        != Some(raw.as_str())
                {
                    issues.push(format!(
                        "block {block_idx}: {ty} atom attrs.lang {raw:?} \
                         not normalized code lang"
                    ));
                }
            }
            let plain = kid.plain_text();
            if plain.is_empty() {
                issues.push(format!(
                    "block {block_idx}: {ty} atom empty inner"
                ));
            } else if plain.contains(['\n', '\r']) {
                issues.push(format!(
                    "block {block_idx}: {ty} atom not single-line \
                     (multiline stays block-level)"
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
                        || n.highlight == Some(true)
                });
                if marked {
                    issues.push(format!(
                        "block {block_idx}: {ty} atom children \
                         must be plain text (inner is literal)"
                    ));
                }
            }
        }
        _ => {}
    }
    // 原子内再查：列表原子经 list-item 行宿主重置嵌
    // 套判定（validate_children 内处理），其余原子
    // 内白名单型即嵌套报账；子列表在项内为结构形，
    // 经 host=list-item 走 validate_atom 全约束但不
    // 报嵌套。
    if matches!(ty, "bulleted-list" | "numbered-list") {
        // 项为行宿主（list-item/paragraph 双读）：项内
        // 混排原子与子列表不报嵌套，项内原子再嵌原子
        // 仍报（validate_atom 递归 inside=true）。
        if let Some(items) = &kid.children {
            for item in items {
                validate_children(item, block_idx, false, issues);
            }
        }
    } else {
        validate_children(kid, block_idx, true, issues);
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

/// 标签扫描取材（段落）：直属文本顺序拼接 + 文本型
/// 原子树下钻（quote/callout/heading/todo/双列表/
/// imageTextRow 内 #标签 可检，列表含子项与子列表）；
/// 字面型（codeBlock/mathBlock/formula，`#` 不成标
/// 签）、无内文型（divider/image/gallery）与 link 等
/// 其他容器不下钻（旧口径不变，避免误检标签）。
pub fn paragraph_tag_source(node: &Node) -> String {
    let mut out = String::new();
    if let Some(kids) = &node.children {
        for kid in kids {
            if let Some(t) = &kid.text {
                out.push_str(t);
            } else if is_inline_atom(kid)
                && !is_literal_atom_type(kid.block_type().unwrap_or(""))
                && !matches!(
                    kid.block_type(),
                    Some("divider" | "image" | "gallery")
                )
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

/// MD slug ↔ 存储型名（list-item 为列表结构子语法，
/// 非独立原子）。quote/callout/code 为一二期旧形
/// （无头 JSON），三期型走头 JSON 形。
const ATOM_MD_SLUGS: &[(&str, &str)] = &[
    ("quote", "quote"),
    ("callout", "callout"),
    ("code", "codeBlock"),
    ("heading", "heading"),
    ("todo", "todo"),
    ("bullet-list", "bulleted-list"),
    ("number-list", "numbered-list"),
    ("math-block", "mathBlock"),
    ("formula", "formula"),
    ("divider", "divider"),
    ("image", "image"),
    ("gallery", "gallery"),
    ("image-text-row", "imageTextRow"),
    ("list-item", "list-item"),
];

fn atom_md_slug(ty: &str) -> Option<&'static str> {
    ATOM_MD_SLUGS
        .iter()
        .find(|(_, t)| *t == ty)
        .map(|(s, _)| *s)
}

/// 该型 MD 形是否带头 JSON（三期型 + list-item）。
pub fn atom_md_has_header(ty: &str) -> bool {
    !matches!(ty, "quote" | "callout" | "codeBlock")
        && atom_md_slug(ty).is_some()
}

/// 原子 → MD 扩展语法串。`header`：callout 为变体
/// （先归一）、三期型为头 JSON 串（节点字段面，缺省
/// `{}`）、codeBlock 带语言时为头 JSON（无语言/空头
/// 恒旧形逐字不变）、quote 忽略。`inner_md` 为内文行
/// 内 MD 源形（字面型为字面原文、列表为 list-item
/// 子语法拼接，导出层折回后传入）。未知型回落 quote
/// 旧形（调用方只传白名单型 + list-item）。
pub fn atom_to_md(ty: &str, header: Option<&str>, inner_md: &str) -> String {
    match ty {
        "codeBlock" => match header.filter(|h| !h.is_empty() && *h != "{}") {
            Some(head) => format!(
                "[[moment-code:{}]]",
                escape_atom_inner(&format!("{head}\n{inner_md}"))
            ),
            None => format!("[[moment-code:{}]]", escape_atom_inner(inner_md)),
        },
        "callout" => format!(
            "[[moment-callout:{}:{}]]",
            normalize_callout_variant(header),
            escape_atom_inner(inner_md)
        ),
        _ if atom_md_has_header(ty) => {
            let head = header.unwrap_or("{}");
            let payload = if inner_md.is_empty() {
                head.to_string()
            } else {
                format!("{head}\n{inner_md}")
            };
            format!(
                "[[moment-{}:{}]]",
                atom_md_slug(ty).unwrap_or("quote"),
                escape_atom_inner(&payload)
            )
        }
        _ => format!("[[moment-quote:{}]]", escape_atom_inner(inner_md)),
    }
}

/// chars[i..] 处解析原子扩展语法：成立回
/// (type, header, 内文原文[已反转义], 消费字符数)，
/// header 为 callout 变体（已归一）/三期型头 JSON 串/
/// quote 与 codeBlock 为 None；不成立回 None（调用方
/// 按字面处理）。头 JSON 非对象形不成立。md 行内解
/// 析与落节点导入共用此扫描单源。
pub fn scan_atom_md_at(
    chars: &[char],
    i: usize,
) -> Option<(&'static str, Option<String>, String, usize)> {
    let rest: String = chars[i..].iter().collect();
    let tail = rest.strip_prefix("[[moment-")?;
    let colon = tail.find(':')?;
    let slug = &tail[..colon];
    if slug.is_empty()
        || !slug
            .chars()
            .all(|c| c.is_ascii_lowercase() || c == '-')
    {
        return None;
    }
    let ty = ATOM_MD_SLUGS
        .iter()
        .find(|(s, _)| *s == slug)
        .map(|(_, t)| *t)?;
    let head_len = "[[moment-".len() + colon + 1;
    // 载荷扫描：转义对整对跳过，未转义 `]]` 收口；
    // 裸换行不成立（导出恒转义，裸形按字面保字）。
    let body_chars: Vec<char> = rest[head_len..].chars().collect();
    let mut j = 0;
    let mut escaped = String::new();
    let payload = loop {
        if j >= body_chars.len() {
            return None;
        }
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
            break unescape_atom_inner(&escaped);
        }
        escaped.push(c);
        j += 1;
    };
    let consumed = rest[..head_len].chars().count() + j + 2;
    match ty {
        "quote" => Some((ty, None, payload, consumed)),
        "codeBlock" => {
            // 带语言头形：首行恰为 {"attrs":{"lang":…}}
            // 形 JSON 对象（导出单源形）才认头，余恒旧
            // 形字面（内文首行 JSON/冒号形不误吞）。
            if let Some((head, inner)) = payload.split_once('\n') {
                if let Ok(serde_json::Value::Object(obj)) =
                    serde_json::from_str::<serde_json::Value>(head)
                {
                    let lang_ok = obj.len() == 1
                        && obj
                            .get("attrs")
                            .and_then(|a| a.as_object())
                            .is_some_and(|a| {
                                a.len() == 1
                                    && a.get("lang")
                                        .and_then(|l| l.as_str())
                                        .is_some_and(|l| {
                                            normalize_code_lang(Some(l))
                                                .is_some()
                                        })
                            });
                    if lang_ok {
                        return Some((
                            ty,
                            Some(head.to_string()),
                            inner.to_string(),
                            consumed,
                        ));
                    }
                }
            }
            Some((ty, None, payload, consumed))
        }
        "callout" => {
            // 变体段：小写字母串 + ':'；白名单外归一
            // note 仍成立（与块级 callout 读面同口
            // 径），形态非法（空/含非字母）不成立。
            let (variant, inner) = payload.split_once(':')?;
            if variant.is_empty()
                || !variant.chars().all(|c| c.is_ascii_lowercase())
            {
                return None;
            }
            Some((
                ty,
                Some(normalize_callout_variant(Some(variant)).to_string()),
                inner.to_string(),
                consumed,
            ))
        }
        _ => {
            let (head, inner) = match payload.split_once('\n') {
                Some((h, rest)) => (h, rest.to_string()),
                None => (payload.as_str(), String::new()),
            };
            // 头须为 JSON 对象（节点字段面）；坏形不
            // 成立、按字面保字不吞。
            match serde_json::from_str::<serde_json::Value>(head) {
                Ok(serde_json::Value::Object(_)) => {}
                _ => return None,
            }
            Some((ty, Some(head.to_string()), inner, consumed))
        }
    }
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

/// 文本型原子（children 为行内标记节点、子编辑草稿
/// 走字面标记口径）：字面型（codeBlock/mathBlock/
/// formula）与无内文型（divider/image/gallery）不入
/// ——其草稿恒纯文本/说明，不解标记。别名型同入
/// （双端 canonical 前的存量形）。
pub fn is_text_atom_type(ty: &str) -> bool {
    matches!(
        ty,
        "quote"
            | "callout"
            | "heading"
            | "heading1"
            | "heading2"
            | "heading3"
            | "todo"
            | "bulleted-list"
            | "numbered-list"
            | "bulletList"
            | "numberList"
            | "imageTextRow"
    )
}

/// 原子 children → 子编辑草稿（字面标记口径，与
/// inline_editor 折字面同字母表：粗 **、斜 *、删
/// ~~、码 `、下划线 <u>、链接 [文](url)、高亮
/// 字段折 ==（I1 合流对账））。旧口径草稿 =
/// plain_text、提交整段单文本节点回写——children
/// 标记（粗/斜/链接…）开一次子编辑即压平丢失，
/// 面内手打 ** 亦恒字面（登记项 I4）。草稿改字面
/// 形后标记可见可改，提交经 draft_to_atom_children
/// 物化回标记节点，手打标记同路成形。首尾空白移
/// 出包裹（** x ** 解析不认）、多行逐行包裹（草稿
/// 解析逐行），往返语义恒等。未知 typed 子节点只
/// 出纯文本（身份保真靠调用方未改草稿捷径，见
/// 双端 commitAtomEdit/atomEdit 未改不回写 children）。
pub fn atom_children_to_draft(children: &[Node]) -> String {
    let mut out = String::new();
    for n in children {
        draft_node(n, &mut out);
    }
    out
}

fn draft_node(node: &Node, out: &mut String) {
    if node.block_type() == Some("link") {
        let url = node.url.as_deref().unwrap_or("");
        let mut inner = String::new();
        for k in node.children.as_deref().unwrap_or(&[]) {
            draft_node(k, &mut inner);
        }
        if inner.is_empty() {
            inner = node.plain_text();
        }
        out.push('[');
        out.push_str(&inner);
        out.push_str("](");
        if url.contains([')', ' ', '\t', '\n']) {
            out.push('<');
            out.push_str(url);
            out.push('>');
        } else {
            out.push_str(url);
        }
        out.push(')');
        return;
    }
    if let Some(text) = &node.text {
        if text.is_empty() {
            return;
        }
        let marks = Marks {
            bold: node.bold.unwrap_or(false),
            italic: node.italic.unwrap_or(false),
            underline: node.underline.unwrap_or(false),
            strikethrough: node.strikethrough.unwrap_or(false),
            code: node.code.unwrap_or(false),
            highlight: node.highlight.unwrap_or(false),
        };
        // 逐行包裹：草稿解析逐行，跨行包裹定界符
        // 在行界断裂不成对。
        for (i, line) in text.split('\n').enumerate() {
            if i > 0 {
                out.push('\n');
            }
            draft_wrapped(line, &marks, out);
        }
        return;
    }
    if let Some(kids) = &node.children {
        for k in kids {
            draft_node(k, out);
        }
    }
}

fn draft_wrapped(line: &str, marks: &Marks, out: &mut String) {
    let core = line.trim();
    if core.is_empty() {
        out.push_str(line);
        return;
    }
    let lead = &line[..line.len() - line.trim_start().len()];
    let trail = &line[line.trim_end().len()..];
    out.push_str(lead);
    let mut open = String::new();
    let mut close = String::new();
    if marks.underline {
        open.push_str("<u>");
        close.insert_str(0, "</u>");
    }
    if marks.bold {
        open.push_str("**");
        close.insert_str(0, "**");
    }
    if marks.italic {
        open.push('*');
        close.insert(0, '*');
    }
    if marks.strikethrough {
        open.push_str("~~");
        close.insert_str(0, "~~");
    }
    if marks.highlight {
        open.push_str("==");
        close.insert_str(0, "==");
    }
    if marks.code {
        if core.contains('`') {
            let pad = core.starts_with(['`', ' ']) || core.ends_with(['`', ' ']);
            if pad {
                open.push_str("`` ");
                close.insert_str(0, " ``");
            } else {
                open.push_str("``");
                close.insert_str(0, "``");
            }
        } else {
            open.push('`');
            close.insert(0, '`');
        }
    }
    out.push_str(&open);
    out.push_str(core);
    out.push_str(&close);
    out.push_str(trail);
}

/// 原子正文草稿单点：文本型折 children 字面标记
/// （列表取首项 children，与双端子编辑单项口径
/// 同），字面型/无内文型回纯文本/说明（caption
/// 优先，与 iOS atomBodyText 同读法）。
pub fn atom_body_draft(node: &Node) -> String {
    let ty = node.block_type().unwrap_or("");
    if matches!(ty, "bulleted-list" | "numbered-list" | "bulletList" | "numberList") {
        if let Some(item) = node
            .children
            .as_deref()
            .and_then(|c| c.first())
            .filter(|it| it.block_type() == Some("list-item"))
        {
            return atom_children_to_draft(item.children.as_deref().unwrap_or(&[]));
        }
    }
    if is_text_atom_type(ty) {
        let kids = node.children.as_deref().unwrap_or(&[]);
        if !kids.is_empty() {
            return atom_children_to_draft(kids);
        }
    }
    if matches!(ty, "image" | "gallery") {
        if let Some(cap) = node.caption.as_deref().filter(|c| !c.is_empty()) {
            return cap.to_string();
        }
    }
    node.plain_text()
}

/// 子编辑草稿 → 原子 children（atom_children_to_draft
/// 逆路）：逐行经 core MD 行内解析（md_line_to_
/// children 单源，不另写文法）物化标记/link 节点，
/// 手打 **粗**/`码`/~~删~~/==高亮==/[链](url) 同
/// 路成形（== 经 MD 解析落 highlight 字段，I1）。
/// 否决逐行保字：解析出嵌套 typed 节点（草稿手打
/// [[moment-…]] 原子语法不许嵌套入原子）或整行
/// 被块骨架吞没（# 题/> 引/- 项解析为空）时该行
/// 回字面文本节点，不吞字不嵌套。行间 \n 落文本
/// 节点、相邻同标记合并。
pub fn draft_to_atom_children(draft: &str) -> Vec<Node> {
    let mut out: Vec<Node> = Vec::new();
    for (i, line) in draft.split('\n').enumerate() {
        if i > 0 {
            push_draft_text(&mut out, "\n", &Marks::default());
        }
        if line.is_empty() {
            continue;
        }
        let parsed = md_line_to_children(line);
        let nested = parsed
            .iter()
            .any(|n| matches!(n.block_type(), Some(t) if t != "link"));
        if nested || parsed.is_empty() {
            push_draft_text(&mut out, line, &Marks::default());
        } else {
            for n in parsed {
                push_draft_node(&mut out, n);
            }
        }
    }
    if out.is_empty() {
        out.push(text_node(String::new(), &Marks::default()));
    }
    out
}

fn push_draft_text(out: &mut Vec<Node>, text: &str, marks: &Marks) {
    if text.is_empty() {
        return;
    }
    if let Some(last) = out.last_mut() {
        if last.is_text()
            && last.bold.unwrap_or(false) == marks.bold
            && last.italic.unwrap_or(false) == marks.italic
            && last.underline.unwrap_or(false) == marks.underline
            && last.strikethrough.unwrap_or(false) == marks.strikethrough
            && last.code.unwrap_or(false) == marks.code
            && last.highlight.unwrap_or(false) == marks.highlight
        {
            if let Some(t) = &mut last.text {
                t.push_str(text);
                return;
            }
        }
    }
    out.push(text_node(text.to_string(), marks));
}

fn push_draft_node(out: &mut Vec<Node>, node: Node) {
    if node.is_text() {
        let marks = Marks {
            bold: node.bold.unwrap_or(false),
            italic: node.italic.unwrap_or(false),
            underline: node.underline.unwrap_or(false),
            strikethrough: node.strikethrough.unwrap_or(false),
            code: node.code.unwrap_or(false),
            highlight: node.highlight.unwrap_or(false),
        };
        push_draft_text(out, node.text.as_deref().unwrap_or(""), &marks);
    } else {
        out.push(node);
    }
}

#[derive(Clone, Default)]
struct Marks {
    bold: bool,
    italic: bool,
    underline: bool,
    strikethrough: bool,
    code: bool,
    highlight: bool,
}

fn text_node(text: String, marks: &Marks) -> Node {
    Node {
        text: Some(text),
        bold: marks.bold.then_some(true),
        italic: marks.italic.then_some(true),
        underline: marks.underline.then_some(true),
        strikethrough: marks.strikethrough.then_some(true),
        code: marks.code.then_some(true),
        highlight: marks.highlight.then_some(true),
        ..Default::default()
    }
}

/// 原子段 → 原子节点：头 JSON 字段面落节点（剥
/// type/id/children/text，id 不入 MD 同一期口径），
/// children 按型转换——字面型恒单个纯文本子节点、
/// 列表型逐项 list-item（手写内文非项段组入一项保
/// 字不吞）、无内文型空段不落 children 键、其余行
/// 内段递归转换。头字段类型不合模型时回落空节点骨
/// 架 + children（读面保字不拒）。
fn atom_seg_to_node(
    kind: &str,
    callout_type: Option<&str>,
    attrs: &serde_json::Value,
    children: &[InlineSeg],
) -> Node {
    if is_literal_atom_type(kind) {
        let literal: String = children
            .iter()
            .map(|c| match c {
                InlineSeg::Text(t) => t.as_str(),
                _ => "",
            })
            .collect();
        // 代码原子语言随头 JSON attrs.lang 落字段
        // （归一单源）；math/formula 无语言位恒无。
        if kind == "codeBlock" {
            let lang = attrs
                .get("attrs")
                .and_then(|a| a.get("lang"))
                .and_then(|l| l.as_str());
            return make_code_atom(None, &literal, lang);
        }
        return literal_atom(kind, None, &literal);
    }
    let mut kids = Vec::new();
    segs_to_nodes(children, &mut kids, &Marks::default());
    if kind == "quote" {
        return make_quote_atom(None, kids);
    }
    if kind == "callout" {
        return make_callout_atom(None, callout_type.unwrap_or("note"), kids);
    }
    if matches!(kind, "bulleted-list" | "numbered-list") {
        // 项规范化：list-item/paragraph 项原样，非项
        // 节点（手写内文）组入单个 list-item 保字。
        let mut items: Vec<Node> = Vec::new();
        let mut loose: Vec<Node> = Vec::new();
        for kid in kids {
            if matches!(kid.block_type(), Some("list-item" | "paragraph")) {
                if !loose.is_empty() {
                    items.push(make_list_item(
                        None,
                        std::mem::take(&mut loose),
                    ));
                }
                items.push(kid);
            } else {
                loose.push(kid);
            }
        }
        if !loose.is_empty() {
            items.push(make_list_item(None, loose));
        }
        kids = items;
    }
    let mut fields = attrs.clone();
    if let Some(obj) = fields.as_object_mut() {
        for k in ["type", "id", "children", "text"] {
            obj.remove(k);
        }
        obj.insert(
            "type".into(),
            serde_json::Value::String(kind.to_string()),
        );
    }
    let mut node: Node =
        serde_json::from_value(fields).unwrap_or_else(|_| Node {
            node_type: Some(kind.to_string()),
            ..Default::default()
        });
    node.node_type = Some(kind.to_string());
    node.id = None;
    node.text = None;
    node.children = if matches!(kind, "divider" | "image" | "gallery")
        && kids.is_empty()
    {
        None
    } else {
        Some(kids)
    };
    node
}

/// InlineSeg 列 → 行内节点列（标记下推到文本节点，
/// 与落盘标记形同构；高亮落 highlight 字段（I1）、公式回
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
                let mut m = marks.clone();
                m.highlight = true;
                out.push(text_node(t.clone(), &m));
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
                attrs,
                children,
            } => {
                out.push(atom_seg_to_node(
                    kind,
                    callout_type.as_deref(),
                    attrs,
                    children,
                ));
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
    /// 二期 codeBlock 入白名单；负对照 table/卡块不入
    /// （三期 heading/todo 已入集，2026-12-12 改判）。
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
            serde_json::to_value(make_code_atom(Some("k1".into()), "let x = 1;", None))
                .unwrap(),
            json!({"type":"codeBlock","id":"k1",
                   "children":[{"text":"let x = 1;"}]})
        );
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

    /// 围栏语言字段（I2 止损）：归一口径、存量无键双
    /// 读逐字不变、带 lang 落 attrs、MD 头形往返、旧形
    /// 内文不误认头（负对照）、validate 非归一报账。
    #[test]
    fn code_lang_field_roundtrip_and_stock_dual_read() {
        assert_eq!(
            normalize_code_lang(Some("rust ignore")),
            Some("rust".into())
        );
        assert_eq!(normalize_code_lang(Some("  C++ ")), Some("C++".into()));
        for bad in ["", "  ", "`rust`", "a\"b", "<x>"] {
            assert_eq!(normalize_code_lang(Some(bad)), None, "{bad}");
        }
        assert_eq!(normalize_code_lang(None), None);
        // 存量形：无 lang 不落 attrs 键，序列化逐字同旧。
        let stock: Node = serde_json::from_value(
            json!({"type":"codeBlock","id":"k0","children":[{"text":"x"}]}),
        )
        .unwrap();
        assert_eq!(code_lang(&stock), None);
        assert_eq!(
            serde_json::to_value(&stock).unwrap(),
            json!({"type":"codeBlock","id":"k0","children":[{"text":"x"}]})
        );
        // 带 lang：attrs.lang 落键、往返恒等、payload 计入。
        let atom = make_code_atom(Some("k1".into()), "let x = 1;", Some("rust"));
        assert_eq!(
            serde_json::to_value(&atom).unwrap(),
            json!({"type":"codeBlock","id":"k1","attrs":{"lang":"rust"},
                   "children":[{"text":"let x = 1;"}]})
        );
        assert_eq!(code_lang(&atom).as_deref(), Some("rust"));
        assert_eq!(atom.content_payload_bytes(), 10 + 4);
        // MD 头形往返：导出形 → md_line_to_children 回字段。
        let md = atom_to_md(
            "codeBlock",
            Some("{\"attrs\":{\"lang\":\"rust\"}}"),
            "let x = 1;",
        );
        assert_eq!(
            md,
            "[[moment-code:{\"attrs\":{\"lang\":\"rust\"}}\\nlet x = 1;]]"
        );
        let kids = md_line_to_children(&format!("前 {md} 后"));
        let back = kids
            .iter()
            .find(|n| n.block_type() == Some("codeBlock"))
            .expect("code atom back");
        assert_eq!(code_lang(back).as_deref(), Some("rust"));
        assert_eq!(back.plain_text(), "let x = 1;");
        // 无语言恒旧形；旧形导入无 lang（存量双读）。
        assert_eq!(
            atom_to_md("codeBlock", None, "x: i32"),
            "[[moment-code:x: i32]]"
        );
        let old = md_line_to_children("[[moment-code:x: i32]]");
        assert_eq!(code_lang(&old[0]), None);
        assert_eq!(old[0].plain_text(), "x: i32");
        // 负对照：内文首行 JSON 非头形/无续行不误认头。
        for inner in ["{\"a\":1}", "{\"attrs\":{\"lang\":\"rust\"}}"] {
            let md = atom_to_md("codeBlock", None, inner);
            let kids = md_line_to_children(&md);
            assert_eq!(kids[0].plain_text(), inner, "{inner}");
            assert_eq!(code_lang(&kids[0]), None, "{inner}");
        }
        // validate：归一 lang 不报、非归一/异型带 lang 报。
        let good = vec![para(vec![atom])];
        assert!(validate_inline_atoms(&good).is_empty());
        let mut bad_atom = make_code_atom(None, "x", None);
        bad_atom.attrs.lang = Some("rust ignore".into());
        let issues = validate_inline_atoms(&[para(vec![bad_atom])]);
        assert_eq!(issues.len(), 1, "{issues:?}");
    }

    /// 子编辑草稿往返（I4）：children 标记折字面草
    /// 稿、提交物化回标记节点，逐标记型语义恒等；
    /// 手打标记同路成形；骨架行/嵌套原子语法逐行
    /// 否决保字；字面型草稿不解标记。
    #[test]
    fn atom_draft_marks_roundtrip() {
        let marked = |t: &str, f: fn(&mut Node)| {
            let mut n = text(t);
            f(&mut n);
            n
        };
        let kids = vec![
            text("甲"),
            marked("粗", |n| n.bold = Some(true)),
            marked("斜", |n| n.italic = Some(true)),
            marked("删", |n| n.strikethrough = Some(true)),
            marked("码", |n| n.code = Some(true)),
            marked("下划", |n| n.underline = Some(true)),
            marked("亮", |n| n.highlight = Some(true)),
            Node {
                node_type: Some("link".into()),
                url: Some("https://example.com".into()),
                children: Some(vec![text("链")]),
                ..Default::default()
            },
            text("尾"),
        ];
        let draft = atom_children_to_draft(&kids);
        assert_eq!(
            draft,
            "甲**粗***斜*~~删~~`码`<u>下划</u>==亮==[链](https://example.com)尾"
        );
        let back = draft_to_atom_children(&draft);
        assert_eq!(back, kids, "草稿往返标记语义恒等: {back:?}");
        // 手打标记物化（面内手打不再字面）。
        let hand = draft_to_atom_children("前**粗**后 `码` ==亮==");
        assert!(hand.iter().any(|n| n.bold == Some(true)
            && n.text.as_deref() == Some("粗")));
        assert!(hand.iter().any(|n| n.code == Some(true)
            && n.text.as_deref() == Some("码")));
        assert!(hand.iter().any(|n| n.highlight == Some(true)
            && n.text.as_deref() == Some("亮")));
        // 多行 + 首尾空白标记往返。
        let multi = vec![
            marked("甲\n乙", |n| n.bold = Some(true)),
            text(" 丙 "),
        ];
        assert_eq!(
            draft_to_atom_children(&atom_children_to_draft(&multi)),
            vec![
                marked("甲", |n| n.bold = Some(true)),
                text("\n"),
                marked("乙", |n| n.bold = Some(true)),
                text(" 丙 "),
            ]
        );
        // 否决保字：骨架行不吞、原子语法不嵌套。
        for line in ["# 标题行", "> 引用行", "- 列表行", "[[moment-quote:嵌]]"] {
            let out = draft_to_atom_children(line);
            assert_eq!(out.len(), 1, "{line}: {out:?}");
            assert_eq!(out[0].text.as_deref(), Some(line));
            assert!(out[0].node_type.is_none());
        }
        // 组合标记往返（粗斜/粗码/下划粗）。
        for combo in [
            marked("粗斜", |n| {
                n.bold = Some(true);
                n.italic = Some(true);
            }),
            marked("粗码", |n| {
                n.bold = Some(true);
                n.code = Some(true);
            }),
            marked("线粗", |n| {
                n.underline = Some(true);
                n.bold = Some(true);
            }),
        ] {
            let d = atom_children_to_draft(std::slice::from_ref(&combo));
            assert_eq!(draft_to_atom_children(&d), vec![combo], "{d}");
        }
        // 型别口径：文本型草稿带标记、字面型纯文本、
        // 列表取首项。
        let quote = make_quote_atom(None, kids.clone());
        assert_eq!(atom_body_draft(&quote), draft);
        let code = make_code_atom(None, "**非粗**", None);
        assert_eq!(atom_body_draft(&code), "**非粗**");
        assert!(is_text_atom_type("quote") && !is_text_atom_type("codeBlock"));
        let list = make_list_atom(
            None,
            false,
            1,
            vec![make_list_item(None, vec![marked("项粗", |n| {
                n.bold = Some(true)
            })])],
        );
        assert_eq!(atom_body_draft(&list), "**项粗**");
    }
}
