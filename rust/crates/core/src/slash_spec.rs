//! 斜杠命令规格表单源（重构 C1，2026-12-07）。
//!
//! 此前双端各存一份逐项移植表（Web `editor/render.rs`
//! `SLASH_CMDS`、iOS `MomentEditorModelSlashCmds.swift`
//! `SlashCmds.all`），act/oid/ty/项序靠人工对齐与门禁
//! 文本锁守（RD253-8 双表比对）。本模块把规格收为一
//! 份数据表：Web 直接消费 [`SLASH_SPECS`]，iOS 经 FFI
//! `slash_specs_json` 消费同一表派生面板行。平台呈现
//! （图标名：Web 自绘 path 名 / iOS SF Symbol 名）不入
//! 规格，由各端按 act 映射——呈现差异不是规格差异。
//!
//! `kind` 为命令族分类（数据口径，非执行路由）：
//! - `md`：MD 语法项，产出源码骨架（双态编辑/渲染）；
//! - `inline`：行内命令，就地包裹/标记选区；
//! - `link`：链接表单项；
//! - `card`：卡片块项（卡块机制冻结，本表只搬数据、
//!   不改卡块判定/呈现/编辑/拾起/菜单）；
//! - `media`：媒体占位项（图片/画廊）。
//! 执行路由的平台差异（如 Web `paragraph` 不入
//! MD_BISTATE_ACTS、iOS forge 集含之；Web `formula`
//! 不入 INLINE_ACTS、iOS 行内集含之）仍归各端执行层，
//! 本表不强行归一路由语义。
//!
//! 源码构造数据（`source_shape`/`source_prefix`/
//! `source_suffix`/`seed_key`）为骨架的规范形态：
//! - `heading`：首行前缀（`# ` 等）；
//! - `strip`：脱骨架回普通段（无前缀）；
//! - `per_line`：逐行前缀；`per_line_numbered`：逐行
//!   编号前缀（`{n}` 为行号占位）；
//! - `callout`：首行 `> [!NOTE] `、余行 `> `；
//! - `fence`：围栏开/闭行（prefix = suffix）；
//! - `constant`：整段恒为 prefix（分割线 `---`）；
//! - `inline_mark`/`inline_wrap`：选区两端标记
//!   （prefix = suffix）；`inline_prefix`：仅首加前缀；
//! - `link_form`：表单提交后挂链/插字面链接；
//! - `card_node`/`media_node`：落对应类型节点。
//! `seed_key` 为空正文/无选区占位种子文的语言包键
//! （写入时按当前语言解析、落盘纯文本）；空串 = 无
//! 种子键（`formula` 占位为字面 `$x$`、音乐卡落输入
//! 胶囊、媒体落占位块，均不走种子文）。注意
//! `editor.list_seed`/`editor.callout_seed` 现行仅 Web
//! 有写点（原生空正文保空，FS200 普查定形）——规格
//! 记录种子键归属，不改变任一端现行写点行为。执行层
//! 骨架构造（Web `md_source_for`、iOS `forgeMd`）与
//! 行内标记/种子文写点已于波次 2 改消费本表（双轨
//! 收口）：各端只留形态语义与落点换算，模板字面量
//! 只此一份。

/// 一项斜杠命令的面板规格（双端单源数据行；源码
/// 构造数据在同序对齐的 [`SLASH_SOURCE_SPECS`]——
/// 面板行不带源码模板，ffi 序列化时两表按项序合并；
/// Web 执行层直读源码表、iOS 经合并行读）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SlashSpec {
    /// 执行动作名（双端分流键）。
    pub act: &'static str,
    /// 原版 commands.js 的 id（最近使用按它持久化）。
    pub oid: &'static str,
    /// 原版 commands.js 的 type（过滤 haystack 一员）。
    pub ty: &'static str,
    /// 标题语言包键。
    pub title_key: &'static str,
    /// 副标题语言包键。
    pub sub_key: &'static str,
    /// 快捷键标记（面板行尾呈现）。
    pub shortcut: &'static str,
    /// 分组：0 基础、1 媒体。
    pub group: u8,
    /// 搜索关键词（过滤全集的一部分，含中文词）。
    pub kw: &'static str,
    /// 拼音首字母（过滤全集的一部分）。
    pub py: &'static str,
}

/// 斜杠规格表：项序即面板默认序（基础组在前、媒体
/// 组在后，组内序为原版邻位序，hashtag 居 highlight
/// 与 codeBlock 之间）。改项/增项只改本表，双端派生
/// 自动跟随；图标映射在各端按 act 补（新 act 漏映射
/// 时各端回落默认图标、门禁计数锁会红）。
pub const SLASH_SPECS: &[SlashSpec] = &[
    SlashSpec { act: "heading1", oid: "heading", ty: "heading", title_key: "slash.heading1", sub_key: "slash.heading1_sub", shortcut: "# ", group: 0, kw: "h1 heading 标题 一级", py: "bt1" },
    SlashSpec { act: "heading2", oid: "heading2", ty: "heading", title_key: "slash.heading2", sub_key: "slash.heading2_sub", shortcut: "## ", group: 0, kw: "h2 heading2 标题 二级", py: "bt2" },
    SlashSpec { act: "heading3", oid: "heading3", ty: "heading", title_key: "slash.heading3", sub_key: "slash.heading3_sub", shortcut: "### ", group: 0, kw: "h3 heading3 标题 三级", py: "bt3" },
    SlashSpec { act: "paragraph", oid: "paragraph", ty: "paragraph", title_key: "slash.paragraph", sub_key: "slash.paragraph_sub", shortcut: "", group: 0, kw: "p paragraph 文本", py: "wb" },
    SlashSpec { act: "quote", oid: "quote", ty: "quote", title_key: "slash.quote", sub_key: "slash.quote_sub", shortcut: "> ", group: 0, kw: "q quote 引用", py: "yy" },
    SlashSpec { act: "todo", oid: "todo", ty: "todo", title_key: "slash.todo", sub_key: "slash.todo_sub", shortcut: "[ ] ", group: 0, kw: "t todo 待办", py: "db" },
    SlashSpec { act: "divider", oid: "divider", ty: "divider", title_key: "slash.divider", sub_key: "slash.divider_sub", shortcut: "---", group: 0, kw: "d divider 分割线", py: "fgx" },
    SlashSpec { act: "bold", oid: "bold", ty: "inline_bold", title_key: "slash.bold", sub_key: "slash.bold_sub", shortcut: "** **", group: 0, kw: "b bold 加粗 粗体", py: "jc" },
    SlashSpec { act: "italic", oid: "italic", ty: "inline_italic", title_key: "slash.italic", sub_key: "slash.italic_sub", shortcut: "* *", group: 0, kw: "i italic 斜体 倾斜", py: "xt" },
    SlashSpec { act: "highlight", oid: "highlight", ty: "inline_highlight", title_key: "slash.highlight", sub_key: "slash.highlight_sub", shortcut: "== ==", group: 0, kw: "h highlight 高亮", py: "gl" },
    SlashSpec { act: "hashtag", oid: "hashtag", ty: "inline_hashtag", title_key: "slash.hashtag", sub_key: "slash.hashtag_sub", shortcut: "#", group: 0, kw: "tag hashtag 标签 #", py: "bq" },
    SlashSpec { act: "codeBlock", oid: "codeBlock", ty: "code_block", title_key: "slash.code_block", sub_key: "slash.code_block_sub", shortcut: "```", group: 0, kw: "code codeblock 代码块", py: "dmk" },
    SlashSpec { act: "bulletList", oid: "unorderedList", ty: "unordered_list", title_key: "slash.bullet_list", sub_key: "slash.bullet_list_sub", shortcut: "- ", group: 0, kw: "list ul 无序列表 列表", py: "wxl" },
    SlashSpec { act: "numberList", oid: "orderedList", ty: "ordered_list", title_key: "slash.number_list", sub_key: "slash.number_list_sub", shortcut: "1. ", group: 0, kw: "ol list 有序列表 列表", py: "yxl" },
    SlashSpec { act: "callout", oid: "callout", ty: "callout", title_key: "slash.callout", sub_key: "slash.callout_sub", shortcut: "> [!]", group: 0, kw: "callout note tip warning 提示 警告", py: "callout" },
    SlashSpec { act: "link", oid: "link", ty: "inline_link", title_key: "slash.link", sub_key: "slash.link_sub", shortcut: "[](url)", group: 0, kw: "l link 链接 超链接", py: "lj" },
    SlashSpec { act: "code", oid: "code", ty: "inline_code", title_key: "slash.code", sub_key: "slash.code_sub", shortcut: "` `", group: 0, kw: "c code 代码 内联", py: "dm" },
    SlashSpec { act: "strikethrough", oid: "strikethrough", ty: "inline_strike", title_key: "slash.strikethrough", sub_key: "slash.strikethrough_sub", shortcut: "~~ ~~", group: 0, kw: "s strike strikethrough 删除线", py: "scx" },
    SlashSpec { act: "formula", oid: "formula", ty: "inline_formula", title_key: "slash.formula", sub_key: "slash.formula_sub", shortcut: "$ $", group: 0, kw: "formula math tex 公式 数学", py: "gs" },
    SlashSpec { act: "mathBlock", oid: "mathBlock", ty: "math_block", title_key: "slash.math_block", sub_key: "slash.math_block_sub", shortcut: "$$", group: 0, kw: "math formula block 公式块 块级", py: "gsk" },
    SlashSpec { act: "imgTextCard", oid: "imgTextCard", ty: "imgTextCard", title_key: "slash.img_text_card", sub_key: "slash.img_text_card_sub", shortcut: "", group: 1, kw: "image text card 图文 卡片", py: "twkp" },
    SlashSpec { act: "imageTextRow", oid: "imageTextRow", ty: "imageTextRow", title_key: "slash.image_text_row", sub_key: "slash.image_text_row_sub", shortcut: "", group: 1, kw: "image text row 图文 混排 左右", py: "twhp" },
    SlashSpec { act: "musicCard", oid: "musicCard", ty: "musicCard", title_key: "slash.music_card", sub_key: "slash.music_card_sub", shortcut: "", group: 1, kw: "m music 音乐 卡片", py: "yykp" },
    SlashSpec { act: "image", oid: "image", ty: "image", title_key: "slash.image", sub_key: "slash.image_sub", shortcut: "", group: 1, kw: "i image 图片", py: "tp" },
    SlashSpec { act: "gallery", oid: "gallery", ty: "gallery", title_key: "slash.gallery", sub_key: "slash.gallery_sub", shortcut: "", group: 1, kw: "g gallery 画廊", py: "hl" },
];

/// 按 act 查规格；未知 act 返回 None（消费方据此走
/// 既有兜底，不新造默认项）。
pub fn slash_spec(act: &str) -> Option<&'static SlashSpec> {
    SLASH_SPECS.iter().find(|s| s.act == act)
}

/// 一项斜杠命令的源码构造规格（与 [`SLASH_SPECS`]
/// 同序对齐，act 逐项相等由本模块测试锁）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SlashSourceSpec {
    /// 执行动作名（与面板规格同序对齐键）。
    pub act: &'static str,
    /// 命令族：md / inline / link / card / media。
    pub kind: &'static str,
    /// 源码构造形态（见模块文档）。
    pub source_shape: &'static str,
    /// 源码骨架前缀（形态语义见模块文档）。
    pub source_prefix: &'static str,
    /// 源码骨架后缀（围栏/行内包裹的闭合标记）。
    pub source_suffix: &'static str,
    /// 占位种子文语言包键；空串 = 无种子键。
    pub seed_key: &'static str,
}

/// 源码构造规格表（与 SLASH_SPECS 同序 25 项）。
pub const SLASH_SOURCE_SPECS: &[SlashSourceSpec] = &[
    SlashSourceSpec { act: "heading1", kind: "md", source_shape: "heading", source_prefix: "# ", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "heading2", kind: "md", source_shape: "heading", source_prefix: "## ", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "heading3", kind: "md", source_shape: "heading", source_prefix: "### ", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "paragraph", kind: "md", source_shape: "strip", source_prefix: "", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "quote", kind: "md", source_shape: "per_line", source_prefix: "> ", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "todo", kind: "md", source_shape: "per_line", source_prefix: "- [ ] ", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "divider", kind: "md", source_shape: "constant", source_prefix: "---", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "bold", kind: "inline", source_shape: "inline_mark", source_prefix: "**", source_suffix: "**", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "italic", kind: "inline", source_shape: "inline_mark", source_prefix: "*", source_suffix: "*", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "highlight", kind: "inline", source_shape: "inline_wrap", source_prefix: "==", source_suffix: "==", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "hashtag", kind: "inline", source_shape: "inline_prefix", source_prefix: "#", source_suffix: "", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "codeBlock", kind: "md", source_shape: "fence", source_prefix: "```", source_suffix: "```", seed_key: "" },
    SlashSourceSpec { act: "bulletList", kind: "md", source_shape: "per_line", source_prefix: "- ", source_suffix: "", seed_key: "editor.list_seed" },
    SlashSourceSpec { act: "numberList", kind: "md", source_shape: "per_line_numbered", source_prefix: "{n}. ", source_suffix: "", seed_key: "editor.list_seed" },
    SlashSourceSpec { act: "callout", kind: "md", source_shape: "callout", source_prefix: "> [!NOTE] ", source_suffix: "", seed_key: "editor.callout_seed" },
    SlashSourceSpec { act: "link", kind: "link", source_shape: "link_form", source_prefix: "", source_suffix: "", seed_key: "editor.link_seed" },
    SlashSourceSpec { act: "code", kind: "inline", source_shape: "inline_mark", source_prefix: "`", source_suffix: "`", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "strikethrough", kind: "inline", source_shape: "inline_mark", source_prefix: "~~", source_suffix: "~~", seed_key: "editor.inline_seed" },
    SlashSourceSpec { act: "formula", kind: "inline", source_shape: "inline_wrap", source_prefix: "$", source_suffix: "$", seed_key: "" },
    SlashSourceSpec { act: "mathBlock", kind: "md", source_shape: "fence", source_prefix: "$$", source_suffix: "$$", seed_key: "" },
    SlashSourceSpec { act: "imgTextCard", kind: "card", source_shape: "card_node", source_prefix: "", source_suffix: "", seed_key: "media.imgtext_seed" },
    SlashSourceSpec { act: "imageTextRow", kind: "card", source_shape: "card_node", source_prefix: "", source_suffix: "", seed_key: "media.imgtext_row_seed" },
    SlashSourceSpec { act: "musicCard", kind: "card", source_shape: "card_node", source_prefix: "", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "image", kind: "media", source_shape: "media_node", source_prefix: "", source_suffix: "", seed_key: "" },
    SlashSourceSpec { act: "gallery", kind: "media", source_shape: "media_node", source_prefix: "", source_suffix: "", seed_key: "" },
];

/// 按 act 查源码构造规格；未知 act 返回 None。
pub fn slash_source_spec(act: &str) -> Option<&'static SlashSourceSpec> {
    SLASH_SOURCE_SPECS.iter().find(|s| s.act == act)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashSet;

    fn unique(vals: impl Iterator<Item = &'static str>) -> bool {
        let mut seen = HashSet::new();
        vals.into_iter().all(|v| seen.insert(v))
    }

    #[test]
    fn slash_spec_table_shape() {
        // 项数与分组基线（25 = 基础 20 + 媒体 5；
        // hashtag 恢复 + formula/mathBlock 补项的现行
        // 基线，增删项须同批改判本断言并注血统）。
        assert_eq!(SLASH_SPECS.len(), 25);
        assert_eq!(SLASH_SPECS.iter().filter(|s| s.group == 0).count(), 20);
        assert_eq!(SLASH_SPECS.iter().filter(|s| s.group == 1).count(), 5);
        // act/oid/title_key 全表唯一（最近使用按 oid
        // 持久化、文案键按 title_key 解析，重复即串项）。
        assert!(unique(SLASH_SPECS.iter().map(|s| s.act)));
        assert!(unique(SLASH_SPECS.iter().map(|s| s.oid)));
        assert!(unique(SLASH_SPECS.iter().map(|s| s.title_key)));
        // 负对照：篡改副本造重复 act/oid，唯一性判据
        // 必须判假（锁机制不锁文本）。
        let mut dup: Vec<SlashSpec> = SLASH_SPECS.to_vec();
        dup[1].act = dup[0].act;
        assert!(!unique(dup.iter().map(|s| s.act)));
        let mut dup_oid: Vec<SlashSpec> = SLASH_SPECS.to_vec();
        dup_oid[1].oid = dup_oid[0].oid;
        assert!(!unique(dup_oid.iter().map(|s| s.oid)));
    }

    #[test]
    fn slash_spec_order_and_lookup() {
        // 项序即面板默认序：全序快照锁（改序须同批
        // 改判，防双端面板序无声漂移）。
        let acts: Vec<&str> = SLASH_SPECS.iter().map(|s| s.act).collect();
        assert_eq!(
            acts,
            [
                "heading1", "heading2", "heading3", "paragraph", "quote",
                "todo", "divider", "bold", "italic", "highlight", "hashtag",
                "codeBlock", "bulletList", "numberList", "callout", "link",
                "code", "strikethrough", "formula", "mathBlock", "imgTextCard",
                "imageTextRow", "musicCard", "image", "gallery",
            ]
        );
        // hashtag 落位 = highlight 与 codeBlock 之间
        // （原版邻位，§68/HT224 同守）。
        let pos = |a: &str| acts.iter().position(|x| *x == a).unwrap();
        assert!(pos("highlight") < pos("hashtag") && pos("hashtag") < pos("codeBlock"));
        // 查表：命中逐字段、未命中 None（负对照）。
        let h = slash_spec("hashtag").unwrap();
        assert_eq!((h.oid, h.ty), ("hashtag", "inline_hashtag"));
        assert_eq!(slash_source_spec("hashtag").unwrap().kind, "inline");
        assert!(slash_source_spec("mathInline").is_none());
        assert!(slash_spec("mathInline").is_none());
        assert!(slash_spec("").is_none());
    }

    #[test]
    fn slash_spec_source_templates() {
        // kind/source_shape 取值域封闭（新形态须先扩
        // 模块文档语义再入表）。
        // 两表同序对齐（ffi 按项序合并的前提）。
        assert_eq!(SLASH_SPECS.len(), SLASH_SOURCE_SPECS.len());
        for (a, b) in SLASH_SPECS.iter().zip(SLASH_SOURCE_SPECS) {
            assert_eq!(a.act, b.act, "规格两表项序漂移");
        }
        for s in SLASH_SOURCE_SPECS {
            assert!(
                ["md", "inline", "link", "card", "media"].contains(&s.kind),
                "{} kind 越域: {}",
                s.act,
                s.kind
            );
            assert!(
                [
                    "heading", "strip", "per_line", "per_line_numbered",
                    "callout", "fence", "constant", "inline_mark",
                    "inline_wrap", "inline_prefix", "link_form",
                    "card_node", "media_node",
                ]
                .contains(&s.source_shape),
                "{} source_shape 越域: {}",
                s.act,
                s.source_shape
            );
        }
        for s in SLASH_SPECS {
            assert!(s.group <= 1, "{} group 越域", s.act);
            assert!(s.title_key.starts_with("slash."), "{} title_key", s.act);
            assert_eq!(s.sub_key, format!("{}_sub", s.title_key), "{} sub_key", s.act);
        }
        // 骨架模板逐项抽锁（与双端执行层现行骨架同
        // 形：md_source_for / forgeMd / SRC_MARKS）。
        let tpl = |a: &str| {
            let s = slash_source_spec(a).unwrap();
            (s.source_shape, s.source_prefix, s.source_suffix)
        };
        assert_eq!(tpl("heading2"), ("heading", "## ", ""));
        assert_eq!(tpl("todo"), ("per_line", "- [ ] ", ""));
        assert_eq!(tpl("divider"), ("constant", "---", ""));
        assert_eq!(tpl("codeBlock"), ("fence", "```", "```"));
        assert_eq!(tpl("mathBlock"), ("fence", "$$", "$$"));
        assert_eq!(tpl("callout"), ("callout", "> [!NOTE] ", ""));
        assert_eq!(tpl("bold"), ("inline_mark", "**", "**"));
        assert_eq!(tpl("hashtag"), ("inline_prefix", "#", ""));
        assert_eq!(tpl("formula"), ("inline_wrap", "$", "$"));
        // 种子键归属：行内族/链接/图文卡有键，公式与
        // 媒体无键（负对照防误填）。
        assert_eq!(slash_source_spec("bold").unwrap().seed_key, "editor.inline_seed");
        assert_eq!(slash_source_spec("link").unwrap().seed_key, "editor.link_seed");
        assert_eq!(slash_source_spec("formula").unwrap().seed_key, "");
        assert_eq!(slash_source_spec("gallery").unwrap().seed_key, "");
    }
}
