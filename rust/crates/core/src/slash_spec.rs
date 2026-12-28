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
//! - `table`：GFM 表格骨架（表头种子双列 + 分隔行 +
//!   空数据行，构造单点 [`slash_table_source`]）；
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
    /// 快捷键标记（面板行尾呈现）：恒为可照抄直打的
    /// 真实源码形（286 根治：todo/callout/table/link
    /// 旧形照抄打不出，与源码构造规格同账；行内项
    /// 带 text 占位、公式 $x$、标签 #tag，照抄即成形）。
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
    SlashSpec { act: "heading1", oid: "heading", ty: "heading", title_key: "slash.heading1", sub_key: "", shortcut: "# ", group: 0, kw: "h1 heading 标题 一级", py: "bt1" },
    SlashSpec { act: "heading2", oid: "heading2", ty: "heading", title_key: "slash.heading2", sub_key: "", shortcut: "## ", group: 0, kw: "h2 heading2 标题 二级", py: "bt2" },
    SlashSpec { act: "heading3", oid: "heading3", ty: "heading", title_key: "slash.heading3", sub_key: "", shortcut: "### ", group: 0, kw: "h3 heading3 标题 三级", py: "bt3" },
    SlashSpec { act: "paragraph", oid: "paragraph", ty: "paragraph", title_key: "slash.paragraph", sub_key: "", shortcut: "", group: 0, kw: "p paragraph 文本", py: "wb" },
    SlashSpec { act: "quote", oid: "quote", ty: "quote", title_key: "slash.quote", sub_key: "", shortcut: "> ", group: 0, kw: "q quote 引用", py: "yy" },
    SlashSpec { act: "todo", oid: "todo", ty: "todo", title_key: "slash.todo", sub_key: "", shortcut: "- [ ] ", group: 0, kw: "t todo 待办", py: "db" },
    SlashSpec { act: "divider", oid: "divider", ty: "divider", title_key: "slash.divider", sub_key: "", shortcut: "---", group: 0, kw: "d divider 分割线", py: "fgx" },
    SlashSpec { act: "bold", oid: "bold", ty: "inline_bold", title_key: "slash.bold", sub_key: "slash.bold_sub", shortcut: "**text**", group: 0, kw: "b bold 加粗 粗体", py: "jc" },
    SlashSpec { act: "italic", oid: "italic", ty: "inline_italic", title_key: "slash.italic", sub_key: "slash.italic_sub", shortcut: "*text*", group: 0, kw: "i italic 斜体 倾斜", py: "xt" },
    SlashSpec { act: "highlight", oid: "highlight", ty: "inline_highlight", title_key: "slash.highlight", sub_key: "slash.highlight_sub", shortcut: "==text==", group: 0, kw: "h highlight 高亮", py: "gl" },
    SlashSpec { act: "hashtag", oid: "hashtag", ty: "inline_hashtag", title_key: "slash.hashtag", sub_key: "slash.hashtag_sub", shortcut: "#tag", group: 0, kw: "tag hashtag 标签 #", py: "bq" },
    SlashSpec { act: "codeBlock", oid: "codeBlock", ty: "code_block", title_key: "slash.code_block", sub_key: "", shortcut: "```", group: 0, kw: "code codeblock 代码块", py: "dmk" },
    SlashSpec { act: "bulletList", oid: "unorderedList", ty: "unordered_list", title_key: "slash.bullet_list", sub_key: "slash.bullet_list_sub", shortcut: "- ", group: 0, kw: "list ul 无序列表 列表", py: "wxl" },
    SlashSpec { act: "numberList", oid: "orderedList", ty: "ordered_list", title_key: "slash.number_list", sub_key: "slash.number_list_sub", shortcut: "1. ", group: 0, kw: "ol list 有序列表 列表", py: "yxl" },
    SlashSpec { act: "callout", oid: "callout", ty: "callout", title_key: "slash.callout", sub_key: "slash.callout_sub", shortcut: "> [!NOTE] ", group: 0, kw: "callout note tip warning 提示 警告", py: "callout" },
    SlashSpec { act: "link", oid: "link", ty: "inline_link", title_key: "slash.link", sub_key: "slash.link_sub", shortcut: "[text](url)", group: 0, kw: "l link 链接 超链接", py: "lj" },
    SlashSpec { act: "code", oid: "code", ty: "inline_code", title_key: "slash.code", sub_key: "slash.code_sub", shortcut: "`text`", group: 0, kw: "c code 代码 内联", py: "dm" },
    SlashSpec { act: "strikethrough", oid: "strikethrough", ty: "inline_strike", title_key: "slash.strikethrough", sub_key: "slash.strikethrough_sub", shortcut: "~~text~~", group: 0, kw: "s strike strikethrough 删除线", py: "scx" },
    SlashSpec { act: "formula", oid: "formula", ty: "inline_formula", title_key: "slash.formula", sub_key: "slash.formula_sub", shortcut: "$x$", group: 0, kw: "formula math tex 公式 数学", py: "gs" },
    SlashSpec { act: "mathBlock", oid: "mathBlock", ty: "math_block", title_key: "slash.math_block", sub_key: "slash.math_block_sub", shortcut: "$$", group: 0, kw: "math formula block 公式块 块级", py: "gsk" },
    SlashSpec { act: "table", oid: "table", ty: "table", title_key: "slash.table", sub_key: "", shortcut: "| **A** | **B** |", group: 0, kw: "table grid 表格", py: "bg" },
    SlashSpec { act: "imgTextCard", oid: "imgTextCard", ty: "imgTextCard", title_key: "slash.img_text_card", sub_key: "slash.img_text_card_sub", shortcut: "", group: 1, kw: "image text card 图文 卡片", py: "twkp" },
    SlashSpec { act: "imageTextRow", oid: "imageTextRow", ty: "imageTextRow", title_key: "slash.image_text_row", sub_key: "slash.image_text_row_sub", shortcut: "", group: 1, kw: "image text row 图文 混排 左右", py: "twhp" },
    SlashSpec { act: "musicCard", oid: "musicCard", ty: "musicCard", title_key: "slash.music_card", sub_key: "slash.music_card_sub", shortcut: "", group: 1, kw: "m music 音乐 卡片", py: "yykp" },
    SlashSpec { act: "image", oid: "image", ty: "image", title_key: "slash.image", sub_key: "", shortcut: "", group: 1, kw: "i image 图片", py: "tp" },
    SlashSpec { act: "gallery", oid: "gallery", ty: "gallery", title_key: "slash.gallery", sub_key: "", shortcut: "", group: 1, kw: "g gallery 画廊", py: "hl" },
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

/// 源码构造规格表（与 SLASH_SPECS 同序 26 项）。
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
    SlashSourceSpec { act: "table", kind: "md", source_shape: "table", source_prefix: "| **", source_suffix: "** |", seed_key: "editor.table_col1" },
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

/// 最近使用上限（原版 use-slash.js 口径：最多 6 条，
/// 最新在前；双端存储键各自持有、规则单源在此）。
pub const SLASH_RECENT_MAX: usize = 6;

/// 查询规范化单源：trim + 小写（Web 原
/// `filter.trim().to_lowercase()`、iOS 原 normQuery
/// 同义归一至此；hl 切分 slash_hl_parts 内含同口径
/// 规范化，Phase 3 A7 已单源）。
pub fn slash_norm_query(raw_query: &str) -> String {
    raw_query.trim().to_lowercase()
}

/// 斜杠面板行（过滤/分组单源，低风险消融下沉）：
/// 组头行带语言包键（端侧解析文案）；命令行带规格
/// 与其在 [`SLASH_SPECS`] 的下标（端侧取本地化标题/
/// 图标）、最近标记与前缀命中标记。命令行序（cidx/
/// 选中态）由端侧按最终呈现序枚举——有查询时端侧
/// 还须做标题 collation 排序（见 [`slash_rows`]），
/// 故 cidx 不在本层定死。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SlashRow {
    Head(&'static str),
    Cmd {
        spec: &'static SlashSpec,
        index: usize,
        recent: bool,
        prefix: bool,
    },
}

/// 面板行构成单源（原 Web render.rs SlashPanel 过滤/
/// 分组段 + iOS SlashCmds.rows 双实现退役，逐项对
/// 原版 slash-model.js filter）：
/// - 有查询 → 全串（本地化标题+副标题+keywords+
///   type+拼音）小写包含匹配，无分组头；`prefix`
///   标记前缀命中（标题+keywords 或拼音以查询开
///   头）。命中序为规格序，**标题 collation 排序留
///   端侧**（Web 浏览器 ICU localeCompare / iOS
///   Foundation compare，zh-Hans-CN——平台 collation
///   无跨端等价物）：端侧对命令行做稳定排序，键 =
///   prefix 降序、再标题 collation，与原双端
///   sort_by/sort 复合键逐项等价（同题同 prefix 时
///   稳定序 = 规格序，两端原排序亦稳定）。
/// - 无查询 → 「最近使用」组置顶（按存储顺序，上限
///   [`SLASH_RECENT_MAX`] 条、未知 oid 跳过、重复
///   oid 逐条保留，与原双端同形），其余命令按基
///   础/媒体分组且排除已在最近组里的（按 oid 排
///   除，取 Web 口径；iOS 原按 act 排除，act/oid
///   一一对应故等价）。空组不产组头。
///
/// `titles` 为与 [`SLASH_SPECS`] 同序对齐的本地化
/// （标题，副标题）表（语言包在端侧）；缺项按空串
/// 计（不 panic、不丢行）。`recent_oids` 为端侧存储
/// 的原版 id 数组（最新在前），本层截上限——iOS 原
/// 读侧不截、仅写侧截，存量超 6 条时新口径与 Web
/// 一致只呈现前 6（口径同步登记）。
pub fn slash_rows(
    raw_query: &str,
    recent_oids: &[String],
    titles: &[(String, String)],
) -> Vec<SlashRow> {
    let q = slash_norm_query(raw_query);
    let title_of = |i: usize| -> (&str, &str) {
        titles
            .get(i)
            .map(|(t, s)| (t.as_str(), s.as_str()))
            .unwrap_or(("", ""))
    };
    let mut rows: Vec<SlashRow> = Vec::new();
    if !q.is_empty() {
        for (i, spec) in SLASH_SPECS.iter().enumerate() {
            let (title, sub) = title_of(i);
            let hay = format!("{title} {sub} {} {} {}", spec.kw, spec.ty, spec.py)
                .to_lowercase();
            if !hay.contains(&q) {
                continue;
            }
            let tk = format!("{title} {}", spec.kw).to_lowercase();
            let prefix = tk.starts_with(&q) || spec.py.starts_with(&q);
            rows.push(SlashRow::Cmd {
                spec,
                index: i,
                recent: false,
                prefix,
            });
        }
        return rows;
    }
    let recent_oids = &recent_oids[..recent_oids.len().min(SLASH_RECENT_MAX)];
    let recent_cmds: Vec<(usize, &'static SlashSpec)> = recent_oids
        .iter()
        .filter_map(|oid| {
            SLASH_SPECS
                .iter()
                .enumerate()
                .find(|(_, s)| &s.oid == oid)
        })
        .collect();
    if !recent_cmds.is_empty() {
        rows.push(SlashRow::Head("slash.recent"));
        for (i, spec) in &recent_cmds {
            rows.push(SlashRow::Cmd {
                spec,
                index: *i,
                recent: true,
                prefix: false,
            });
        }
    }
    for (g, key) in [(0u8, "slash.group_basic"), (1u8, "slash.group_media")] {
        let items: Vec<(usize, &'static SlashSpec)> = SLASH_SPECS
            .iter()
            .enumerate()
            .filter(|(_, s)| {
                s.group == g && !recent_oids.iter().any(|oid| oid == s.oid)
            })
            .collect();
        if items.is_empty() {
            continue;
        }
        rows.push(SlashRow::Head(key));
        for (i, spec) in items {
            rows.push(SlashRow::Cmd {
                spec,
                index: i,
                recent: false,
                prefix: false,
            });
        }
    }
    rows
}


/// 表格骨架构造单点（双端共用）：空正文落双列种子
/// 表头（粗体种子作表头强调呈现；2026-12-11 裁定1
/// 后完整表格不再靠行内信号过门控，粗体只留呈现
/// 义）；有正文首行作表头首格（粗体包裹同呈现义）、
/// 余行逐行作数据行首格，竖线转义防破格。返回
/// (源码, 落点字符偏移, 选中长)：空正文落点在首列
/// 种子起点且选中种子（打字替换，与列表/callout
/// 种子选中同口径）；有正文落点在表头首格起点、
/// 不选中用户文本。
pub fn slash_table_source(body: &str, seed1: &str, seed2: &str) -> (String, usize, usize) {
    let esc = |t: &str| t.replace('|', "\\|");
    if body.trim().is_empty() {
        let src = format!("| **{seed1}** | **{seed2}** |\n| --- | --- |\n|  |  |");
        return (src, 4, seed1.chars().count());
    }
    let mut lines = body.split('\n');
    let head = esc(lines.next().unwrap_or("").trim());
    let mut src = format!("| **{head}** | **{seed2}** |\n| --- | --- |");
    let rest: Vec<&str> = lines.collect();
    if rest.is_empty() {
        src.push_str("\n|  |  |");
    } else {
        for l in rest {
            src.push_str(&format!("\n| {} |  |", esc(l.trim())));
        }
    }
    (src, 4, 0)
}

/// 最近使用登记单源（原 Web slash_record_recent +
/// iOS SlashCmds.recordRecent 双实现退役）：按 act
/// 查 oid，旧登记同 oid 全删、新登记置顶、截上限。
/// 未知 act 返回 None（端侧不写存储，与原双端同
/// 形）。存储读写（localStorage / UserDefaults）留
/// 端侧，本函数只算新登记表。
pub fn slash_recent_record(ids: &[String], act: &str) -> Option<Vec<String>> {
    let cmd = slash_spec(act)?;
    let mut out: Vec<String> =
        ids.iter().filter(|i| i.as_str() != cmd.oid).cloned().collect();
    out.insert(0, cmd.oid.to_string());
    out.truncate(SLASH_RECENT_MAX);
    Some(out)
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
        // 项数与分组基线（26 = 基础 21 + 媒体 5（2026-12-09 表格项补入）；
        // hashtag 恢复 + formula/mathBlock 补项的现行
        // 基线，增删项须同批改判本断言并注血统）。
        assert_eq!(SLASH_SPECS.len(), 26);
        assert_eq!(SLASH_SPECS.iter().filter(|s| s.group == 0).count(), 21);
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
                "code", "strikethrough", "formula", "mathBlock", "table", "imgTextCard",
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
                    "callout", "fence", "constant", "table", "inline_mark",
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
            assert!(
                s.sub_key.is_empty()
                    || s.sub_key == format!("{}_sub", s.title_key),
                "{} sub_key",
                s.act
            );
        }
        // 副标题撤行锁（2026-12-27 用户裁定）：复述
        // 标题的 11 项 sub_key 为空、其余保留；负对
        // 照为任一撤行项回填副标题即红。
        let trimmed: Vec<&str> = SLASH_SPECS
            .iter()
            .filter(|s| s.sub_key.is_empty())
            .map(|s| s.act)
            .collect();
        assert_eq!(
            trimmed,
            [
                "heading1", "heading2", "heading3", "paragraph",
                "quote", "todo", "divider", "codeBlock", "table",
                "image", "gallery",
            ]
        );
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
        // shortcut 照抄直打锁（286）：面板右侧骨架恒
        // 真实源码形，负对照旧形（[ ] /> [!]/| |/
        // [](url)）回潮即红。
        let sc = |a: &str| slash_spec(a).unwrap().shortcut;
        assert_eq!(sc("todo"), "- [ ] ");
        assert_eq!(sc("callout"), "> [!NOTE] ");
        assert_eq!(sc("table"), "| **A** | **B** |");
        assert_eq!(sc("link"), "[text](url)");
        assert_eq!(sc("bold"), "**text**");
        assert_eq!(sc("formula"), "$x$");
        // 种子键归属：行内族/链接/图文卡有键，公式与
        // 媒体无键（负对照防误填）。
        assert_eq!(slash_source_spec("bold").unwrap().seed_key, "editor.inline_seed");
        assert_eq!(slash_source_spec("link").unwrap().seed_key, "editor.link_seed");
        assert_eq!(slash_source_spec("formula").unwrap().seed_key, "");
        assert_eq!(slash_source_spec("gallery").unwrap().seed_key, "");
        // 表格骨架：空正文种子选中首列、表头粗体
        // 呈现；有正文首行表头余行数据行、竖线转义
        // （完整性门控在 md 层 table_aligns）。
        let (src, off, sel) = slash_table_source("", "列一", "列二");
        assert_eq!(src, "| **列一** | **列二** |\n| --- | --- |\n|  |  |");
        assert_eq!((off, sel), (4, 2));
        let (src, off, sel) = slash_table_source("项目\n车票|320", "列一", "列二");
        assert_eq!(src, "| **项目** | **列二** |\n| --- | --- |\n| 车票\\|320 |  |");
        assert_eq!((off, sel), (4, 0));
    }

    /// 本地化标题表夹具：默认中文题，个别项给英文题
    /// 验前缀口径（与规格表同序对齐）。
    fn titles_fixture() -> Vec<(String, String)> {
        SLASH_SPECS
            .iter()
            .map(|s| match s.act {
                "heading1" => ("标题 1".into(), "一级标题".into()),
                "codeBlock" => ("Code Block".into(), "代码块".into()),
                "code" => ("Code".into(), "内联代码".into()),
                "image" => ("图片".into(), "插入图片".into()),
                _ => (format!("题{}", s.act), format!("副{}", s.act)),
            })
            .collect()
    }

    fn acts(rows: &[SlashRow]) -> Vec<&'static str> {
        rows.iter()
            .filter_map(|r| match r {
                SlashRow::Cmd { spec, .. } => Some(spec.act),
                SlashRow::Head(_) => None,
            })
            .collect()
    }

    fn heads(rows: &[SlashRow]) -> Vec<&'static str> {
        rows.iter()
            .filter_map(|r| match r {
                SlashRow::Head(k) => Some(*k),
                SlashRow::Cmd { .. } => None,
            })
            .collect()
    }

    #[test]
    fn slash_rows_empty_query_groups() {
        let titles = titles_fixture();
        // 无最近：基础/媒体两组头，26 命令规格序。
        let rows = slash_rows("", &[], &titles);
        assert_eq!(heads(&rows), ["slash.group_basic", "slash.group_media"]);
        assert_eq!(acts(&rows).len(), 26);
        assert_eq!(acts(&rows)[0], "heading1");
        assert_eq!(acts(&rows)[25], "gallery");
        // 纯空白查询同空查询（规范化 trim）。
        assert_eq!(slash_rows("  \t ", &[], &titles), rows);
        // 最近置顶：存储序、未知 oid 跳过、重复逐条
        // 保留、组内按 oid 排除（heading=heading1）。
        let recent: Vec<String> =
            ["image", "nope", "heading", "image"].iter().map(|s| s.to_string()).collect();
        let rows = slash_rows("", &recent, &titles);
        assert_eq!(
            heads(&rows),
            ["slash.recent", "slash.group_basic", "slash.group_media"]
        );
        assert_eq!(&acts(&rows)[..3], ["image", "heading1", "image"]);
        assert_eq!(acts(&rows).iter().filter(|a| **a == "image").count(), 2);
        assert_eq!(acts(&rows).iter().filter(|a| **a == "heading1").count(), 1);
        let recent_flags: Vec<bool> = rows
            .iter()
            .filter_map(|r| match r {
                SlashRow::Cmd { recent, .. } => Some(*recent),
                _ => None,
            })
            .collect();
        assert_eq!(&recent_flags[..4], [true, true, true, false]);
        // 最近上限 6：存量 8 条只呈现前 6，第 7 条回
        // 到分组（Web 读侧截断口径同步，负对照）。
        let many: Vec<String> = SLASH_SPECS[..8]
            .iter()
            .map(|s| s.oid.to_string())
            .collect();
        let rows = slash_rows("", &many, &titles);
        let n_recent = rows
            .iter()
            .filter(|r| matches!(r, SlashRow::Cmd { recent: true, .. }))
            .count();
        assert_eq!(n_recent, SLASH_RECENT_MAX);
        assert!(acts(&rows).contains(&SLASH_SPECS[6].act));
    }

    #[test]
    fn slash_rows_query_filter_and_prefix() {
        let titles = titles_fixture();
        // 拼音前缀命中：bt → 标题三项（py bt1/bt2/
        // bt3），prefix 全真、无组头。
        let rows = slash_rows("bt", &[], &titles);
        assert_eq!(acts(&rows), ["heading1", "heading2", "heading3"]);
        assert!(heads(&rows).is_empty());
        assert!(rows.iter().all(|r| matches!(
            r,
            SlashRow::Cmd { prefix: true, recent: false, .. }
        )));
        // 大小写/空白规范化 + 标题前缀：CODE →
        // codeBlock/code 前缀命中（英文题），规格序
        // 产出（collation 排序归端侧）。
        let rows = slash_rows("  CODE ", &[], &titles);
        assert_eq!(acts(&rows), ["codeBlock", "code"]);
        assert!(rows.iter().all(|r| matches!(
            r,
            SlashRow::Cmd { prefix: true, .. }
        )));
        // 中文包含非前缀：代码 命中 codeBlock（副题
        // 代码块）/code（副题内联代码、kw 代码），
        // 标题+kw 不以代码开头 → prefix 假（code 的
        // kw 含代码但不在串首）。
        let rows = slash_rows("代码", &[], &titles);
        assert_eq!(acts(&rows), ["codeBlock", "code"]);
        assert!(rows.iter().all(|r| matches!(
            r,
            SlashRow::Cmd { prefix: false, .. }
        )));
        // haystack 全字段：ty 命中、副标题命中。
        assert_eq!(acts(&slash_rows("inline_code", &[], &titles)), ["code"]);
        assert_eq!(acts(&slash_rows("插入图片", &[], &titles)), ["image"]);
        // 无命中回空（负对照：不回退全表）。
        assert!(slash_rows("zzzznope", &[], &titles).is_empty());
        // titles 缺项不丢行：空表时 kw/py 仍可命中。
        assert_eq!(acts(&slash_rows("bt", &[], &[])), [
            "heading1", "heading2", "heading3"
        ]);
        // 下标与规格表对齐（端侧取标题/图标的键）。
        let rows = slash_rows("bt", &[], &titles);
        for r in &rows {
            if let SlashRow::Cmd { spec, index, .. } = r {
                assert_eq!(SLASH_SPECS[*index].act, spec.act);
            }
        }
    }

    #[test]
    fn slash_recent_record_rules() {
        let ids: Vec<String> =
            ["image", "heading", "quote"].iter().map(|s| s.to_string()).collect();
        // 已登记项再登记：删旧置顶、不重复。
        assert_eq!(
            slash_recent_record(&ids, "heading1").unwrap(),
            ["heading", "image", "quote"]
        );
        // 新项置顶；上限截断（6 条满时尾项掉出）。
        let full: Vec<String> = SLASH_SPECS[..6]
            .iter()
            .map(|s| s.oid.to_string())
            .collect();
        let out = slash_recent_record(&full, "gallery").unwrap();
        assert_eq!(out.len(), SLASH_RECENT_MAX);
        assert_eq!(out[0], "gallery");
        assert!(!out.contains(&SLASH_SPECS[5].oid.to_string()));
        // 未知 act 回 None（负对照：端侧不写存储）。
        assert!(slash_recent_record(&ids, "nope").is_none());
        assert!(slash_recent_record(&ids, "").is_none());
        // 规范化单源。
        assert_eq!(slash_norm_query("  CoDe\t"), "code");
    }
}
