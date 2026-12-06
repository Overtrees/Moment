//! 渲染组（批 14 P-D5 自 editor.rs 拆出）：斜杠命令表与
//! 最近使用、合并列表预览、块组件（EditorBlock/EditableDiv/
//! 音乐输入胶囊）与斜杠面板。只做文件组织，行为不变。

use super::*;

/// 动作 / 图标名 / 标题键 / 副标题键 / 快捷键标记 / 分组
/// （0 基础、1 媒体）。行内命令（bold 等）由 JS 桥就地执行。
pub(super) struct SlashCmd {
    pub(super) act: &'static str,
    /// 原版 commands.js 的 id（最近使用按它存 localStorage）
    pub(super) oid: &'static str,
    /// 原版 commands.js 的 type（过滤 haystack 的一员，
    /// 原版 slash-model.js 口径：title+sub+kw+type+拼音）
    pub(super) ty: &'static str,
    pub(super) icon: &'static str,
    pub(super) title: &'static str,
    pub(super) sub: &'static str,
    pub(super) shortcut: &'static str,
    pub(super) group: u8,
    /// 原版 keywords（搜索全集的一部分，含中文词）
    pub(super) kw: &'static str,
    /// 原版 pinyin 首字母
    pub(super) py: &'static str,
}
pub(super) const SLASH_CMDS: &[SlashCmd] = &[
    SlashCmd { act: "heading1", icon: "heading", title: "slash.heading1", sub: "slash.heading1_sub", shortcut: "# ", group: 0, oid: "heading", ty: "heading", kw: "h1 heading 标题 一级", py: "bt1" },
    SlashCmd { act: "heading2", icon: "heading2", title: "slash.heading2", sub: "slash.heading2_sub", shortcut: "## ", group: 0, oid: "heading2", ty: "heading", kw: "h2 heading2 标题 二级", py: "bt2" },
    SlashCmd { act: "heading3", icon: "heading3", title: "slash.heading3", sub: "slash.heading3_sub", shortcut: "### ", group: 0, oid: "heading3", ty: "heading", kw: "h3 heading3 标题 三级", py: "bt3" },
    SlashCmd { act: "paragraph", icon: "paragraph", title: "slash.paragraph", sub: "slash.paragraph_sub", shortcut: "", group: 0, oid: "paragraph", ty: "paragraph", kw: "p paragraph 文本", py: "wb" },
    SlashCmd { act: "quote", icon: "quote", title: "slash.quote", sub: "slash.quote_sub", shortcut: "> ", group: 0, oid: "quote", ty: "quote", kw: "q quote 引用", py: "yy" },
    SlashCmd { act: "todo", icon: "todo", title: "slash.todo", sub: "slash.todo_sub", shortcut: "[ ] ", group: 0, oid: "todo", ty: "todo", kw: "t todo 待办", py: "db" },
    SlashCmd { act: "divider", icon: "divider", title: "slash.divider", sub: "slash.divider_sub", shortcut: "---", group: 0, oid: "divider", ty: "divider", kw: "d divider 分割线", py: "fgx" },
    SlashCmd { act: "bold", icon: "bold", title: "slash.bold", sub: "slash.bold_sub", shortcut: "** **", group: 0, oid: "bold", ty: "inline_bold", kw: "b bold 加粗 粗体", py: "jc" },
    SlashCmd { act: "italic", icon: "italic", title: "slash.italic", sub: "slash.italic_sub", shortcut: "* *", group: 0, oid: "italic", ty: "inline_italic", kw: "i italic 斜体 倾斜", py: "xt" },
    SlashCmd { act: "highlight", icon: "highlight", title: "slash.highlight", sub: "slash.highlight_sub", shortcut: "== ==", group: 0, oid: "highlight", ty: "inline_highlight", kw: "h highlight 高亮", py: "gl" },
    SlashCmd { act: "hashtag", icon: "hashtag", title: "slash.hashtag", sub: "slash.hashtag_sub", shortcut: "#", group: 0, oid: "hashtag", ty: "inline_hashtag", kw: "tag hashtag 标签 #", py: "bq" },
    SlashCmd { act: "codeBlock", icon: "codeBlock", title: "slash.code_block", sub: "slash.code_block_sub", shortcut: "```", group: 0, oid: "codeBlock", ty: "code_block", kw: "code codeblock 代码块", py: "dmk" },
    SlashCmd { act: "bulletList", icon: "list", title: "slash.bullet_list", sub: "slash.bullet_list_sub", shortcut: "- ", group: 0, oid: "unorderedList", ty: "unordered_list", kw: "list ul 无序列表 列表", py: "wxl" },
    SlashCmd { act: "numberList", icon: "olist", title: "slash.number_list", sub: "slash.number_list_sub", shortcut: "1. ", group: 0, oid: "orderedList", ty: "ordered_list", kw: "ol list 有序列表 列表", py: "yxl" },
    SlashCmd { act: "callout", icon: "callout", title: "slash.callout", sub: "slash.callout_sub", shortcut: "> [!]", group: 0, oid: "callout", ty: "callout", kw: "callout note tip warning 提示 警告", py: "callout" },
    SlashCmd { act: "link", icon: "link", title: "slash.link", sub: "slash.link_sub", shortcut: "[](url)", group: 0, oid: "link", ty: "inline_link", kw: "l link 链接 超链接", py: "lj" },
    SlashCmd { act: "code", icon: "code", title: "slash.code", sub: "slash.code_sub", shortcut: "` `", group: 0, oid: "code", ty: "inline_code", kw: "c code 代码 内联", py: "dm" },
    SlashCmd { act: "strikethrough", icon: "strikethrough", title: "slash.strikethrough", sub: "slash.strikethrough_sub", shortcut: "~~ ~~", group: 0, oid: "strikethrough", ty: "inline_strike", kw: "s strike strikethrough 删除线", py: "scx" },
    SlashCmd { act: "formula", icon: "formula", title: "slash.formula", sub: "slash.formula_sub", shortcut: "$ $", group: 0, oid: "formula", ty: "inline_formula", kw: "formula math tex 公式 数学", py: "gs" },
    SlashCmd { act: "mathBlock", icon: "formula", title: "slash.math_block", sub: "slash.math_block_sub", shortcut: "$$", group: 0, oid: "mathBlock", ty: "math_block", kw: "math formula block 公式块 块级", py: "gsk" },
    SlashCmd { act: "imgTextCard", icon: "imgTextCard", title: "slash.img_text_card", sub: "slash.img_text_card_sub", shortcut: "", group: 1, oid: "imgTextCard", ty: "imgTextCard", kw: "image text card 图文 卡片", py: "twkp" },
    SlashCmd { act: "imageTextRow", icon: "imageTextRow", title: "slash.image_text_row", sub: "slash.image_text_row_sub", shortcut: "", group: 1, oid: "imageTextRow", ty: "imageTextRow", kw: "image text row 图文 混排 左右", py: "twhp" },
    SlashCmd { act: "musicCard", icon: "music", title: "slash.music_card", sub: "slash.music_card_sub", shortcut: "", group: 1, oid: "musicCard", ty: "musicCard", kw: "m music 音乐 卡片", py: "yykp" },
    SlashCmd { act: "image", icon: "image", title: "slash.image", sub: "slash.image_sub", shortcut: "", group: 1, oid: "image", ty: "image", kw: "i image 图片", py: "tp" },
    SlashCmd { act: "gallery", icon: "gallery", title: "slash.gallery", sub: "slash.gallery_sub", shortcut: "", group: 1, oid: "gallery", ty: "gallery", kw: "g gallery 画廊", py: "hl" },
];

/// 标题排序（D-3，原版 slash-model.js:20 的
/// `a.title.localeCompare(b.title, 'zh-Hans-CN')`）：直调
/// 浏览器 JS String.prototype.localeCompare，与原版同为
/// 浏览器 ICU collation、零偏差（预计算拼音键难与 ICU
/// 全等价，不取）。调用失败兜底字节序。
pub(super) fn slash_title_cmp(a: &str, b: &str) -> std::cmp::Ordering {
    use std::cmp::Ordering;
    use wasm_bindgen::{JsCast, JsValue};
    let sa: JsValue = js_sys::JsString::from(a).into();
    let f = js_sys::Reflect::get(&sa, &JsValue::from_str("localeCompare"))
        .ok()
        .and_then(|f| f.dyn_into::<js_sys::Function>().ok());
    if let Some(f) = f {
        let args = js_sys::Array::new();
        args.push(&JsValue::from_str(b));
        args.push(&JsValue::from_str("zh-Hans-CN"));
        if let Ok(v) = f.apply(&sa, &args) {
            if let Some(n) = v.as_f64() {
                return if n < 0.0 {
                    Ordering::Less
                } else if n > 0.0 {
                    Ordering::Greater
                } else {
                    Ordering::Equal
                };
            }
        }
    }
    a.cmp(b)
}

/// 最近使用（原版 use-slash.js 口径）：localStorage
/// memos_slash_recent_v1 存原版 id 数组，最多 6 条，最新在前。
pub(super) fn slash_recent_ids() -> Vec<String> {
    let raw = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|st| st.get_item("memos_slash_recent_v1").ok().flatten())
        .unwrap_or_default();
    let mut ids: Vec<String> = serde_json::from_str::<Vec<String>>(&raw).unwrap_or_default();
    ids.truncate(6);
    ids
}

pub(super) fn slash_record_recent(act: &str) {
    let Some(cmd) = SLASH_CMDS.iter().find(|c| c.act == act) else {
        return;
    };
    let mut ids = slash_recent_ids();
    ids.retain(|i| i != cmd.oid);
    ids.insert(0, cmd.oid.to_string());
    ids.truncate(6);
    if let Some(st) = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
    {
        let _ = st.set_item(
            "memos_slash_recent_v1",
            &serde_json::to_string(&ids).unwrap_or_default(),
        );
    }
    diag::log("EDIT", &format!("slash recent <- {}", cmd.oid));
}

/// 合并列表预览（M6）：组内各段修剪文本 join('\n') 后走
/// 同一个 MdPreview（任务 checkbox、有序 start 在组内口径
/// 下由 marked 子集解析器自然成立）。点击 = 原版还原口
/// 径：模型里把组员合并回首块（首块 id 与位置保留，文本
/// 为合并源码），其余块删除，进源码编辑态、光标落合并
/// 源码末尾（原版 use-editor-dom.js:117-135 对块级预览统
/// 一 collapse(false) 落末尾；点击位置不参与落点，M9 审
/// 计的「点击处附近」系元素偏移误读，第八批双边复测证伪）。
#[component]
pub(super) fn MergedListPreview(
    bids: Vec<String>,
    text: String,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
) -> Element {
    let md_ctx = try_use_context::<crate::blocks::MdEdit>();
    let bids_attr = bids.join(",");
    let bids_key = bids.clone();
    let bids_click = bids.clone();
    let bids_attr_click = bids_attr.clone();
    let bids_attr_key = bids_attr.clone();
    // 点击/键盘两个 move 闭包各持一份 persist 克隆（句柄
    // 本体被任一闭包移入即不可再用）。
    let persist_click = persist.clone();
    let persist_key = persist;
    rsx! {
        div {
            class: "md-hit",
            "data-bids": "{bids_attr}",
            // MD 双态（web-md-bistate-view）：渲染态标记，
            // 与单块预览同值；点击/回车/空格同入源码编辑
            // （merged_list_enter 单点）。勾选钮空格/回车
            // 翻勾、不进编辑。
            "data-mdstate": "render",
            tabindex: "0",
            onclick: move |e: Event<MouseData>| {
                let coords = e.data().client_coordinates();
                if let Some(ord) =
                    checkbox_hit_ordinal(&bids_attr_click, coords.x, coords.y)
                {
                    toggle_md_task_in_bids(
                        doc, title, data, persist_click.clone(), &bids_click, ord,
                    );
                    return;
                }
                merged_list_enter(md_ctx, doc, title, data, persist_click.clone(), &bids_click);
            },
            onkeydown: move |e: Event<KeyboardData>| {
                if let Some(ord) = focused_checkbox_ordinal(&bids_attr_key) {
                    if md_task_key(&e) {
                        toggle_md_task_in_bids(
                            doc, title, data, persist_key.clone(), &bids_key, ord,
                        );
                    }
                    return;
                }
                if md_enter_key(&e) {
                    merged_list_enter(md_ctx, doc, title, data, persist_key.clone(), &bids_key);
                }
            },
            crate::blocks::MdPreview { text }
        }
    }
}

/// 列表组渲染态 → 源码编辑态的进入单点（点击与键盘共用，
/// 自 MergedListPreview 的 onclick 原样抽出，行为不变）：
/// 成员仍紧邻同序时先合并回首块（存储形态不变、首块 id
/// 与位置保留），再置 MdEdit 进源码编辑、落点合并源码末
/// 尾；成员对不上就只进首块源码编辑。
fn merged_list_enter(
    ctx: Option<crate::blocks::MdEdit>,
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
    bids: &[String],
) {
    let Some(c) = ctx else { return };
    let first = bids.first().cloned().unwrap_or_default();
    let mut d = doc.read().clone();
    // 成员须仍是紧邻的顶层段落且顺序一致（渲染后
    // 文档可能已变）；对不上就只进首块源码编辑。
    let mut ok = false;
    if let Some(Loc::Top(top)) = find_loc(&d, &first) {
        let mut idxs = Vec::new();
        for (k, b) in bids.iter().enumerate() {
            match d.get(top + k) {
                Some(n)
                    if n.id.as_deref() == Some(b.as_str())
                        && n.block_type() == Some("paragraph") =>
                {
                    idxs.push(top + k);
                }
                _ => break,
            }
        }
        if idxs.len() == bids.len() && idxs.len() >= 2 {
            let joined: String = idxs
                .iter()
                .map(|&ix| d[ix].plain_text().trim().to_string())
                .collect::<Vec<_>>()
                .join("\n");
            let n0 = node_at_mut(&mut d, Loc::Top(top));
            n0.children = Some(vec![text_node(&joined)]);
            for &ix in idxs[1..].iter().rev() {
                d.remove(ix);
            }
            ok = true;
        }
    }
    if ok {
        doc.set(d.clone());
        persist.call(d, title.read().clone(), data);
    }
    let mut s = c.0;
    s.set(Some(first.clone()));
    diag::log(
        "EDIT",
        &format!(
            "md preview -> source edit {first} form=list-group caret=end offset={} (merged={ok}, {} blocks)",
            doc.read()
                .iter()
                .find(|n| n.id.as_deref() == Some(first.as_str()))
                .map(|n| n.plain_text().encode_utf16().count())
                .unwrap_or(0),
            bids.len()
        ),
    );
    // 落点 = 合并源码末尾（原版 use-editor-dom.js:117-135
    // 对 .md-preview.block 还原后 selectNodeContents +
    // collapse(false)；M9 审计的 focusOffset 1 是元素
    // 节点偏移=唯一文本子节点之后，即末尾，复测见
    // 第八批探针）。同步武装桥的挂载守卫（本组件随即
    // 卸载，spawn/eval 与旧 setTimeout 60ms 均在此竞
    // 速丢失，见 sync_arm_md_focus）。
    sync_arm_md_focus(&first);
}

/// 渲染段（web-editor-text-run S2，设计 §2.1）：顶层块序
/// 按游程划分——连续文本块合一宿主（Text）、列表块自成
/// 宿主（List）、md 列表组预览（ListGroup，与旧 flow_runs
/// 同口径）、其余单块断游程（Single：codeBlock/mdsrc/
/// md 预览段/musicInput/原子岛，形态不变）。
#[derive(Clone, Debug, PartialEq)]
pub(super) enum RunSeg {
    Text(Vec<usize>),
    List(usize),
    ListGroup(Vec<usize>),
    Single(usize),
}

impl RunSeg {
    pub(super) fn idxs(&self) -> &[usize] {
        match self {
            RunSeg::Text(v) | RunSeg::ListGroup(v) => v,
            RunSeg::List(i) | RunSeg::Single(i) => std::slice::from_ref(i),
        }
    }
}

/// 文本游程成员判定（设计 §2.1）：heading/quote/todo/
/// callout 恒入游程；paragraph 入游程 ⟺ 非源码编辑态
///（mdsrc 断）且非「未聚焦的 md 分类段」（预览断，R-1
/// MD 段恒断游程）——聚焦中的 md 分类段呈普通段落形、
/// 入游程，失焦转预览时成员资格随渲染重分。
fn is_text_run_member(
    node: &Node,
    para_md: bool,
    editing_id: Option<&str>,
    active_id: Option<&str>,
) -> bool {
    match node.block_type() {
        Some("heading") | Some("quote") | Some("todo") | Some("callout") => true,
        Some("paragraph") => {
            let bid = node.id.as_deref().unwrap_or("");
            if editing_id == Some(bid) {
                return false;
            }
            if para_md && active_id != Some(bid) {
                return false;
            }
            true
        }
        _ => false,
    }
}

/// 游程划分单点（设计 §2.1，取代 flow_runs）：把
/// [range] 区间的块序切成渲染段。双栏时在分栏 ranges
/// 内各自划分、不跨栏（与 flow_runs 分栏口径一致）；
/// 列表组组员判定与 flow_runs 同源（is_list_group_member）。
pub(super) fn text_runs(
    doc: &[Node],
    range: std::ops::Range<usize>,
    kinds: &[bool],
    editing_id: Option<&str>,
    active_id: Option<&str>,
) -> Vec<RunSeg> {
    let mut runs = Vec::new();
    let mut i = range.start;
    while i < range.end {
        if is_list_group_member(&doc[i], kinds[i], editing_id, active_id) {
            let mut j = i + 1;
            while j < range.end
                && is_list_group_member(&doc[j], kinds[j], editing_id, active_id)
            {
                j += 1;
            }
            if j - i >= 2 {
                runs.push(RunSeg::ListGroup((i..j).collect()));
            } else {
                runs.push(RunSeg::Single(i));
            }
            i = j;
        } else if is_text_run_member(&doc[i], kinds[i], editing_id, active_id) {
            let mut j = i + 1;
            while j < range.end
                && is_text_run_member(&doc[j], kinds[j], editing_id, active_id)
            {
                j += 1;
            }
            runs.push(RunSeg::Text((i..j).collect()));
            i = j;
        } else if matches!(doc[i].block_type(), Some("bulleted-list") | Some("numbered-list")) {
            runs.push(RunSeg::List(i));
            i += 1;
        } else {
            runs.push(RunSeg::Single(i));
            i += 1;
        }
    }
    runs
}

/// 游程段落行（EditableDiv 的宿主内对应物）：非受控口径
/// 同 EditableDiv（use_hook 锁初始涂装 HTML、此后内容归
/// 浏览器、模型同步走桥），唯不自带 contenteditable——
/// 可编辑性由宿主（.run-host / .list-wrap）统辖，段落元
/// 素 isContentEditable 继承为 true。data-bid/data-btype
/// 恒在本元素上（其 innerHTML == 块行内 HTML，设计 §2.2）。
#[component]
pub(super) fn RunLine(node: Node, cls: String) -> Element {
    let bid = node.id.clone().unwrap_or_default();
    let btype = node.block_type().unwrap_or("paragraph").to_string();
    let initial = use_hook(|| {
        inlines_to_editor_html_painted(node.children.as_deref().unwrap_or(&[]))
    });
    rsx! {
        div {
            class: "{cls}",
            "data-bid": "{bid}",
            "data-btype": "{btype}",
            dangerous_inner_html: "{initial}",
        }
    }
}

/// 游程段落（设计 §2.2）：外层形状与 EditorBlock 对应分
/// 支逐项同形（blk-p/blk-h/blockquote/todo-row/callout），
/// 内层承载行内 HTML 的元素换 RunLine。成员恒非源码编辑
/// 态/非预览态（划分已排除），故不读 MdEdit/ActiveEdit
/// 上下文。
#[component]
pub(super) fn RunPara(
    node: Node,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
) -> Element {
    let ty = node.block_type().unwrap_or("").to_string();
    match ty.as_str() {
        "heading" => {
            let lv = crate::blocks::heading_level(&node);
            let cls = format!("blk-h{lv} ed-line");
            rsx! { RunLine { node, cls } }
        }
        "quote" => {
            rsx! {
                blockquote { class: "blk-quote",
                    RunLine { node, cls: "ed-line".to_string() }
                }
            }
        }
        "callout" => {
            let variant = node
                .callout_type
                .as_deref()
                .unwrap_or("note")
                .to_lowercase();
            let title_key = match variant.as_str() {
                "warning" => "callout.warning",
                "tip" => "callout.tip",
                "important" => "callout.important",
                "caution" => "callout.caution",
                _ => "callout.note",
            };
            let vcls = if matches!(
                variant.as_str(),
                "note" | "warning" | "tip" | "important" | "caution"
            ) {
                variant.clone()
            } else {
                "note".to_string()
            };
            let icon = crate::icons::callout_icon_markup(&vcls);
            rsx! {
                div { class: "callout callout-{vcls}",
                    div { class: "callout-header",
                        span { class: "callout-icon", dangerous_inner_html: "{icon}" }
                        span { class: "callout-title", "{crate::i18n::t(title_key)}" }
                    }
                    RunLine { node, cls: "callout-body ed-line".to_string() }
                }
            }
        }
        "todo" => {
            let done = crate::blocks::todo_checked(&node);
            let bid = node.id.clone().unwrap_or_default();
            let label = node.plain_text();
            rsx! {
                div { class: if done { "todo-row done" } else { "todo-row" },
                    button {
                        class: if done { "todo-checkbox on" } else { "todo-checkbox" },
                        role: "checkbox",
                        "aria-checked": "{done}",
                        "aria-label": "{label}",
                        onclick: {
                            let bid = bid.clone();
                            let mut doc = doc;
                            let persist = persist.clone();
                            move |_| {
                                let mut d = doc.read().clone();
                                if let Some(loc) = find_loc(&d, &bid) {
                                    let n = node_at_mut(&mut d, loc);
                                    let cur = crate::blocks::todo_checked(n);
                                    set_attr(n, "checked", json!(!cur));
                                    doc.set(d.clone());
                                    persist.call(d, title.read().clone(), data);
                                    diag::log("EDIT", &format!("todo toggle {bid} -> {}", !cur));
                                }
                            }
                        },
                    }
                    RunLine { node, cls: "todo-text ed-line".to_string() }
                }
            }
        }
        _ => {
            rsx! { RunLine { node, cls: "blk-p ed-line".to_string() } }
        }
    }
}

/// 文本游程宿主（设计 §2.2）：一个 contenteditable div
/// 统辖段内全部段落；样式中性（CSS .run-host margin/
/// padding/border 全 0），段落间距仍由段落自身 margin
/// 承担（与逐块宿主时代的兄弟折叠同值）。段落以 bid
/// 为 key：成员增删时存活段落的 DOM 节点不重挂。
#[component]
pub(super) fn RunHost(
    nodes: Vec<Node>,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
) -> Element {
    rsx! {
        div { class: "run-host", contenteditable: "true",
            for node in nodes.iter() {
                RunPara {
                    key: "{node.id.clone().unwrap_or_default()}",
                    node: node.clone(),
                    doc,
                    title,
                    data,
                    persist: persist.clone(),
                }
            }
        }
    }
}

/// 渲染段分发（editor.rs 三处装配点共用）：Text → RunHost、
/// List → EditorBlock 列表分支（.list-wrap 自身为宿主）、
/// ListGroup → MergedListPreview、Single → EditorBlock。
#[component]
pub(super) fn RunSegView(
    seg: RunSeg,
    nodes: Vec<Node>,
    gen: Signal<u32>,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
    media_req: Signal<Option<MediaReq>>,
    para_md: bool,
) -> Element {
    match seg {
        RunSeg::Text(_) => rsx! {
            RunHost { nodes, doc, title, data, persist: persist.clone() }
        },
        RunSeg::List(_) => {
            let node = nodes.into_iter().next().unwrap_or_default();
            rsx! {
                EditorBlock { node, gen, doc, title, data, persist: persist.clone(), media_req, para_md: false }
            }
        }
        RunSeg::ListGroup(_) => {
            let gtext = nodes
                .iter()
                .map(|n| n.plain_text().trim().to_string())
                .collect::<Vec<_>>()
                .join("\n");
            let gbids: Vec<String> = nodes
                .iter()
                .map(|n| n.id.clone().unwrap_or_default())
                .collect();
            rsx! {
                MergedListPreview { bids: gbids, text: gtext, doc, title, data, persist: persist.clone() }
            }
        }
        RunSeg::Single(_) => {
            let node = nodes.into_iter().next().unwrap_or_default();
            rsx! {
                EditorBlock { node, gen, doc, title, data, persist: persist.clone(), media_req, para_md }
            }
        }
    }
}

// 尾随空段已模型化（见 materialize_trails）：尾随位置在
// 打开备忘时即补成真实空段落块、会话内由物化 effect 续
// 补，渲染走普通 EditorBlock 路径，不再有视图层占位。

/// 音乐输入胶囊（原版 editor.render.js musicCard input 分支）：
/// 可编辑的玻璃胶囊，占位文案是真实文本（聚焦后光标落其末
/// 尾）；粘贴/输入/回车由桥的 musicInput 链复检全文，命中
/// URL 即整节点转 loading——本组件随之卸载、骨架接棒，焦
/// 点自然消失（加载期无光标，原版 removeAllRanges 口径）。
/// 独立组件：保证每次进入 input 态都以占位文案全新挂载，
/// 不复用其他块编辑组件的初始 HTML 状态。
#[component]
pub(super) fn MusicInputPill(bid: String) -> Element {
    let init_html = use_hook(|| {
        moment_core::escape_text(&crate::i18n::t("media.music_paste_hint"))
    });
    rsx! {
        div {
            class: "music-input-pill",
            "data-bid": "{bid}",
            "data-btype": "musicInput",
            contenteditable: "true",
            spellcheck: "false",
            dangerous_inner_html: "{init_html}",
        }
    }
}

#[component]
pub(super) fn EditorBlock(
    node: Node,
    gen: Signal<u32>,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
    media_req: Signal<Option<MediaReq>>,
    /// 批 11 MD-P2：段落 md 分类有无预判（父级每渲染趟单
    /// 点计算，与 text_runs 组员判定同源）；仅段落分支
    /// 消费，非段落传 false。
    para_md: bool,
) -> Element {
    let ty = node.block_type().unwrap_or("").to_string();
    // 上下文钩子必须无条件、同序地在组件顶部调用：块类型转换会让
    // 同一实例在 match 分支间切换，分支内调用 try_use_context 会让
    // 钩子槽位类型错位（MdEdit 槽被 SelBlock 读）直接 panic——斜杠
    // 转分割线时实测崩溃。分支内只许用这里算好的 editing / sel。
    let md_ctx = try_use_context::<crate::blocks::MdEdit>();
    let sel_ctx = try_use_context::<crate::blocks::SelBlock>();
    let act_ctx = try_use_context::<crate::blocks::ActiveEdit>();
    let bid0 = node.id.clone().unwrap_or_default();
    let editing = md_ctx
        .as_ref()
        .map(|c| c.0.read().as_deref() == Some(bid0.as_str()))
        .unwrap_or(false);
    // 聚焦编辑中：即使文本已像 Markdown 也保持可编辑形态，
    // 失焦后才按分类转预览（原版 blur 转换口径，见 ActiveEdit）
    let active = act_ctx
        .as_ref()
        .map(|c| c.0.read().as_deref() == Some(bid0.as_str()))
        .unwrap_or(false);
    let sel = sel_ctx
        .as_ref()
        .map(|c| c.0.read().as_deref() == Some(bid0.as_str()))
        .unwrap_or(false);
    // 卡片交互专项：编辑态（描边 + 子区域门禁的渲染侧标
    // 记，桥凭 card-editing 类分流点按）。同为顶部无条件
    // 读取（钩子铁律同上）。
    let cedit_ctx = try_use_context::<crate::blocks::CardEdit>();
    let card_editing = cedit_ctx
        .as_ref()
        .map(|c| c.0.read().as_deref() == Some(bid0.as_str()))
        .unwrap_or(false);
    match ty.as_str() {
        "paragraph" => {
            // md 源段落：预览态（点回源码编辑）/ 源码编辑态。
            // 编辑态优先于分类结果：源码打字中间态（如只打了「-」）
            // 暂时不构成合法 md，若按分类切换分支会把编辑区重挂载
            // 成普通段落、丢掉 mdsrc 语义——原版源码段落编辑期间
            // 始终是普通 <p>，同理编辑态必须稳定不 flicker。
            let plain = node.plain_text();
            let bid = node.id.clone().unwrap_or_default();
            // 批 11 MD-P2：门控用父级预判 para_md（与
            // text_runs 同一趟分类），不在此重跑 md_classify。
            if editing || (!active && para_md) {
                if editing {
                    let esc = md_source_painted_html(&plain);
                    rsx! {
                        EditableDiv {
                            node,
                            cls: "blk-p ed-line".to_string(),
                            force_btype: "mdsrc".to_string(),
                            initial_html: esc,
                            mdkind: md_kind_name(&plain).to_string(),
                            // MD 双态：编辑态标记（渲染态为两处
                            // .md-hit 的 data-mdstate="render"）。
                            mdstate: "edit".to_string(),
                        }
                    }
                } else {
                    let ctx = md_ctx;
                    let plain_off = plain.encode_utf16().count();
                    // 块级形态（代码/表格/多块）预览自身无可聚焦
                    // 子元素，热区本体挂 tabindex 承接键盘进入；
                    // 行内形态由内层 p（tabindex=0）承接、键入
                    // 冒泡到本 onkeydown（web-md-bistate-view）。
                    let block_form = crate::blocks::md_is_block_preview(&plain);
                    let bid_key = bid.clone();
                    let bid_key_cb = bid.clone();
                    let persist_click = persist.clone();
                    let persist_key = persist.clone();
                    rsx! {
                        div {
                            class: "md-hit",
                            "data-bids": "{bid}",
                            // MD 双态：渲染态标记（与列表组同值），
                            // 点击/回车/空格同入源码编辑
                            // （enter_md_source 单点）。勾选钮
                            // 空格/回车翻勾、不进编辑。
                            "data-mdstate": "render",
                            tabindex: if block_form { Some("0") } else { None },
                            onclick: move |e: Event<MouseData>| {
                                let coords = e.data().client_coordinates();
                                let bids_attr = bid.clone();
                                if let Some(ord) =
                                    checkbox_hit_ordinal(&bids_attr, coords.x, coords.y)
                                {
                                    toggle_md_task_in_bids(
                                        doc,
                                        title,
                                        data,
                                        persist_click.clone(),
                                        &[bids_attr],
                                        ord,
                                    );
                                    return;
                                }
                                enter_md_source(ctx, &bid, "single", plain_off);
                            },
                            onkeydown: move |e: Event<KeyboardData>| {
                                if let Some(ord) = focused_checkbox_ordinal(&bid_key_cb) {
                                    if md_task_key(&e) {
                                        toggle_md_task_in_bids(
                                            doc,
                                            title,
                                            data,
                                            persist_key.clone(),
                                            &[bid_key_cb.clone()],
                                            ord,
                                        );
                                    }
                                    return;
                                }
                                if md_enter_key(&e) {
                                    enter_md_source(ctx, &bid_key, "single", plain_off);
                                }
                            },
                            crate::blocks::MdPreview { text: plain }
                        }
                    }
                }
            } else {
                rsx! { EditableDiv { node, cls: "blk-p ed-line".to_string() } }
            }
        }
        "heading" => {
            let lv = crate::blocks::heading_level(&node);
            let cls = format!("blk-h{lv} ed-line");
            rsx! { EditableDiv { node, cls } }
        }
        "quote" => {
            // C-04：结构对齐原版 blockquote > div——.blk-quote
            // 类挂 blockquote 外层，EditableDiv 只留 ed-line
            rsx! {
                blockquote { class: "blk-quote",
                    EditableDiv { node, cls: "ed-line".to_string() }
                }
            }
        }
        "callout" => {
            let variant = node
                .callout_type
                .as_deref()
                .unwrap_or("note")
                .to_lowercase();
            let title_key = match variant.as_str() {
                "warning" => "callout.warning",
                "tip" => "callout.tip",
                "important" => "callout.important",
                "caution" => "callout.caution",
                _ => "callout.note",
            };
            let vcls = if matches!(
                variant.as_str(),
                "note" | "warning" | "tip" | "important" | "caution"
            ) {
                variant.clone()
            } else {
                "note".to_string()
            };
            // 图标与 MD Callout 共用 icons::callout_icon_markup
            // 单一出处（C-17/D-23 统一，独立块弃 emoji）。
            let icon = crate::icons::callout_icon_markup(&vcls);
            rsx! {
                div { class: "callout callout-{vcls}",
                    div { class: "callout-header",
                        span { class: "callout-icon", dangerous_inner_html: "{icon}" }
                        span { class: "callout-title", "{crate::i18n::t(title_key)}" }
                    }
                    EditableDiv { node, cls: "callout-body ed-line".to_string() }
                }
            }
        }
        "codeBlock" => {
            rsx! { EditableDiv { node, cls: "blk-code ed-line".to_string() } }
        }
        "todo" => {
            let done = crate::blocks::todo_checked(&node);
            let bid = node.id.clone().unwrap_or_default();
            let label = node.plain_text();
            rsx! {
                div { class: if done { "todo-row done" } else { "todo-row" },
                    button {
                        class: if done { "todo-checkbox on" } else { "todo-checkbox" },
                        // C-05：原版为真 checkbox input 带
                        // aria-checked 与 aria-label=待办文本；
                        // button 形态以 role=checkbox 等价补齐
                        role: "checkbox",
                        "aria-checked": "{done}",
                        "aria-label": "{label}",
                        onclick: {
                            let bid = bid.clone();
                            let mut doc = doc;
                            let persist = persist.clone();
                            move |_| {
                                let mut d = doc.read().clone();
                                if let Some(loc) = find_loc(&d, &bid) {
                                    let n = node_at_mut(&mut d, loc);
                                    let cur = crate::blocks::todo_checked(n);
                                    set_attr(n, "checked", json!(!cur));
                                    doc.set(d.clone());
                                    persist.call(d, title.read().clone(), data);
                                    diag::log("EDIT", &format!("todo toggle {bid} -> {}", !cur));
                                }
                            }
                        },
                    }
                    EditableDiv { node, cls: "todo-text ed-line".to_string() }
                }
            }
        }
        "bulleted-list" | "numbered-list" => {
            // 列表游程（S2，设计 §2.1）：.list-wrap 本身为
            // contenteditable 宿主、项即段落（RunLine 不自
            // 带可编辑属性，继承宿主）——与文本游程同构，
            // 项间原生选区/落点由宿主统辖。本分支只经
            // RunSeg::List 到达。
            let ordered = ty == "numbered-list";
            let start = list_start(&node);
            let kids = node.children.clone().unwrap_or_default();
            rsx! {
                div { class: "list-wrap", contenteditable: "true",
                    for (j, item) in kids.iter().enumerate() {
                        div { key: "{item.id.clone().unwrap_or_default()}", class: "list-row",
                            span { class: "list-marker",
                                if ordered { "{start + j as u64}." } else { "•" }
                            }
                            RunLine { node: item.clone(), cls: "ed-line".to_string() }
                        }
                    }
                }
            }
        }
        "imgTextCard" | "imageTextRow" => {
            let bid = node.id.clone().unwrap_or_default();
            let cls = match (sel, card_editing) {
                (true, true) => "blk-wrap sel card-editing",
                (true, false) => "blk-wrap sel",
                (false, true) => "blk-wrap card-editing",
                (false, false) => "blk-wrap",
            };
            rsx! {
                div { class: "{cls}", "data-wrapbid": "{bid}", "data-wtype": "{ty}",
                    BlockView { node, gen }
                }
            }
        }
        "musicCard" => {
            let bid = node.id.clone().unwrap_or_default();
            let status = node.status.as_deref().unwrap_or("").to_string();
            let cls = match (sel, card_editing) {
                (true, true) => "blk-wrap blk-music sel card-editing",
                (true, false) => "blk-wrap blk-music sel",
                (false, true) => "blk-wrap blk-music card-editing",
                (false, false) => "blk-wrap blk-music",
            };
            if status == "input" {
                // 输入态与成品态同走 blk-wrap（块级统一机制
                // 接入）：桥的拾起命中、卡片菜单（编辑/删除）、
                // 右键菜单、选中态都以 wrap 为命中面——胶囊旧
                // 形态裸挂编辑区直子时三路全够不着（菜单删除
                // 无路，而键盘删块收口 K4 明文「删胶囊走卡片
                // 菜单」是死路；长按拾起被归类为文本块又恒被
                // 自身光标挡下）。胶囊本体仍是 contenteditable
                // 输入面：桥 unitKind 对「内层可编辑区与 wrap
                // 同 id」的单元按文本块分类，光标在胶囊内时
                // 长按仍是文本选择/粘贴（既有文本块口径），
                // 光标不在时拾起与菜单同原子块无异。
                rsx! {
                    div { class: "{cls}", "data-wrapbid": "{bid}", "data-wtype": "{ty}",
                        MusicInputPill { bid: bid.clone() }
                    }
                }
            } else {
                rsx! {
                    div { class: "{cls}", "data-wrapbid": "{bid}", "data-wtype": "{ty}",
                        BlockView { node, gen }
                    }
                }
            }
        }
        _ => {
            let bid = node.id.clone().unwrap_or_default();
            let cls = match (sel, card_editing) {
                (true, true) => "blk-wrap sel card-editing",
                (true, false) => "blk-wrap sel",
                (false, true) => "blk-wrap card-editing",
                (false, false) => "blk-wrap",
            };
            rsx! {
                div { class: "{cls}", "data-wrapbid": "{bid}", "data-wtype": "{ty}",
                    BlockView { node, gen }
                }
            }
        }
    }
}

/// 非受控可编辑区：初始 HTML 只在挂载时写一次（use_hook 锁定），
/// 此后内容归浏览器，模型同步走 JS 桥消息。data-btype 供桥区分
/// 代码块（回车不分块、斜杠不触发）。填充走编辑对涂装版
/// （inlines_to_editor_html_painted：字面文本 + #标签胶囊/
/// ==高亮== 的派生呈现，web-editor-text-run S1）、回收走
/// editor_html_to_inlines（涂装读回无损、全字面口径，斜杠
/// 审计 S3）；只读渲染与导出仍走渲染对。
#[component]
pub(super) fn EditableDiv(
    node: Node,
    cls: String,
    force_btype: Option<String>,
    initial_html: Option<String>,
    /// MD 双态契约（甲线 §三）：源码编辑态块的分类名
    /// （md_kind_name 取值），桥回车分界判定用；非
    /// mdsrc 块恒不传（属性缺席）。
    mdkind: Option<String>,
    /// MD 双态编辑态标记（web-md-bistate-view）：仅源码编
    /// 辑态传 Some("edit")——组件据此挂 data-mdstate 属性
    /// 与 .md-src 呈现类（编辑态视觉分界）；其余编辑面不
    /// 传，两者皆缺席、DOM 逐字不变。
    mdstate: Option<String>,
) -> Element {
    let bid = node.id.clone().unwrap_or_default();
    let btype = force_btype
        .clone()
        .unwrap_or_else(|| node.block_type().unwrap_or("paragraph").to_string());
    let initial = use_hook(|| {
        initial_html
            .clone()
            .unwrap_or_else(|| inlines_to_editor_html_painted(node.children.as_deref().unwrap_or(&[])))
    });
    let cls = if mdstate.is_some() {
        format!("{cls} md-src")
    } else {
        cls
    };
    rsx! {
        div {
            class: "{cls}",
            "data-bid": "{bid}",
            "data-btype": "{btype}",
            "data-mdkind": mdkind,
            "data-mdstate": mdstate,
            contenteditable: "true",
            dangerous_inner_html: "{initial}",
        }
    }
}

/// 斜杠行命中高亮切分（D-4，原版 slash-panel.js hl 口径）：
/// 在 text 中找 q（已 trim+小写）的首个大小写不敏感命中，
/// 切成（命中前，命中段，命中后）；无命中时命中段为 None。
pub(super) fn slash_hl_parts(text: &str, q: &str) -> (String, Option<String>, String) {
    let miss = || (text.to_string(), None, String::new());
    if q.is_empty() || text.is_empty() {
        return miss();
    }
    let t: Vec<char> = text.chars().collect();
    let p: Vec<char> = q.chars().collect();
    if p.is_empty() || p.len() > t.len() {
        return miss();
    }
    'outer: for i in 0..=(t.len() - p.len()) {
        for (j, qc) in p.iter().enumerate() {
            let mut low = t[i + j].to_lowercase();
            if low.next() != Some(*qc) || low.next().is_some() {
                continue 'outer;
            }
        }
        return (
            t[..i].iter().collect(),
            Some(t[i..i + p.len()].iter().collect()),
            t[i + p.len()..].iter().collect(),
        );
    }
    miss()
}

/// 斜杠行文字（D-4）：命中段包 <mark class="slash-match">。
#[component]
pub(super) fn SlashHl(text: String, q: String) -> Element {
    let (pre, mid, post) = slash_hl_parts(&text, &q);
    rsx! {
        "{pre}"
        if let Some(m) = mid {
            mark { class: "slash-match", "{m}" }
        }
        "{post}"
    }
}

/// 链接表单提交（D-10）：校验与原版口径一致（URL 解析 +
/// http/https 协议白名单），不过置 err、通过置 link_click
/// 触发桥 __mnApplyLink。提交按钮点击与输入框 Enter 共用
/// 此一条路径（原版为 form onSubmit 统一承接）。
pub(super) fn submit_slash_link(
    url: Signal<String>,
    mut err: Signal<bool>,
    mut link_click: Signal<Option<(String, String)>>,
    bid: &str,
) {
    let u = url.read().trim().to_string();
    let ok = web_sys::Url::new(&u)
        .map(|p| p.protocol() == "http:" || p.protocol() == "https:")
        .unwrap_or(false);
    if !ok {
        err.set(true);
        return;
    }
    link_click.set(Some((bid.to_string(), u)));
}

/// 骨架段追加（md_source_painted_html 内部）：非空才
/// 包 span，空段不产空元素。
fn push_skel_span(out: &mut String, s: &str) {
    if s.is_empty() {
        return;
    }
    out.push_str("<span class=\"md-skel\">");
    out.push_str(&moment_core::escape_text(s));
    out.push_str("</span>");
}

/// 正文行装饰追加：$…$ 定界符与表格竖线包骨架
/// span，其余逐字转义。只加包裹、正文逐字不变；$
/// 无同行闭合对时按普通字符处理。
fn push_source_body(out: &mut String, s: &str) {
    let bytes = s.as_bytes();
    let mut i = 0usize;
    let mut plain_start = 0usize;
    while i < bytes.len() {
        let ch = s[i..].chars().next().unwrap_or(' ');
        if ch == '$' {
            if let Some(rel) = s[i + 1..].find('$') {
                if plain_start < i {
                    out.push_str(&moment_core::escape_text(&s[plain_start..i]));
                }
                push_skel_span(out, "$");
                if rel > 0 {
                    out.push_str(&moment_core::escape_text(&s[i + 1..i + 1 + rel]));
                }
                push_skel_span(out, "$");
                i = i + 1 + rel + 1;
                plain_start = i;
                continue;
            }
        }
        if ch == '|' {
            if plain_start < i {
                out.push_str(&moment_core::escape_text(&s[plain_start..i]));
            }
            push_skel_span(out, "|");
            i += 1;
            plain_start = i;
            continue;
        }
        i += ch.len_utf8();
    }
    if plain_start < s.len() {
        out.push_str(&moment_core::escape_text(&s[plain_start..]));
    }
}

/// Callout 首行头切分："> [!TYPE]" + 可选折叠符 +
/// 可选一个空格为骨架，返回标题起的余串；非此形返
/// 回 None（落通用引用前缀）。
fn callout_head_rest(t: &str) -> Option<&str> {
    let after = t.strip_prefix("> [!")?;
    let end = after.find(']')?;
    let mut rest = &after[end + 1..];
    if rest.starts_with('+') || rest.starts_with('-') {
        rest = &rest[1..];
    }
    Some(rest.strip_prefix(' ').unwrap_or(rest))
}

/// 行首骨架前缀切分（标题/待办/无序/有序/引用，与
/// md_source_for 的产出形态对齐）：返回（骨架,
/// 余串）；无骨架返回 None。
fn line_skeleton_prefix(t: &str) -> Option<(&str, &str)> {
    let hashes = t.chars().take_while(|c| *c == '#').count();
    if (1..=6).contains(&hashes) && t[hashes..].starts_with(' ') {
        return Some((&t[..hashes + 1], &t[hashes + 1..]));
    }
    for p in ["- [ ] ", "- [x] ", "- [X] ", "- [] "] {
        if let Some(r) = t.strip_prefix(p) {
            return Some((p, r));
        }
    }
    if let Some(r) = t.strip_prefix("- ") {
        return Some(("- ", r));
    }
    let digits = t.chars().take_while(|c| c.is_ascii_digit()).count();
    if digits > 0 && t[digits..].starts_with(". ") {
        return Some((&t[..digits + 2], &t[digits + 2..]));
    }
    if let Some(r) = t.strip_prefix("> ") {
        return Some(("> ", r));
    }
    if t == ">" {
        return Some((">", ""));
    }
    None
}

/// MD 源码骨架弱化涂装（双态套用批 §2.8④）：编辑态
/// 初值 HTML 的构造单点——逐行把骨架（标题 #、引用
/// >、callout [!TYPE] 头、列表/待办标记、代码围栏
/// 行、分隔线）包 <span class="md-skel">（CSS 以次
/// 级色弱化、正文为视觉主体），正文经
/// push_source_body 同路弱化 $ 定界符与表格竖线。
/// 涂装只加 span 包裹、正文逐字不变：span 对
/// innerText 透明，mdText 同步、斜杠令牌切分、
/// editor_html_to_inlines 读回三路均按纯文本口径，
/// 与 S1 派生涂装 span 同性质。只在挂载初值生效——
/// 打字中新生的骨架字符在下次进入编辑态时才弱化：
/// 活 DOM 逐键重涂会与光标/组字打架，此为与纯文
/// 本编辑模型相容的登记边界。
pub(super) fn md_source_painted_html(src: &str) -> String {
    let mut out = String::new();
    let mut in_fence = false;
    for (idx, line) in src.split('\n').enumerate() {
        if idx > 0 {
            out.push_str("<br>");
        }
        let t = line.trim_start();
        let indent = &line[..line.len() - t.len()];
        if !indent.is_empty() {
            out.push_str(&moment_core::escape_text(indent));
        }
        if t.starts_with("```") {
            in_fence = !in_fence;
            push_skel_span(&mut out, t);
            continue;
        }
        if in_fence {
            out.push_str(&moment_core::escape_text(t));
            continue;
        }
        let tt = t.trim_end();
        if tt.len() >= 3
            && (tt.chars().all(|c| c == '-')
                || tt.chars().all(|c| c == '*')
                || tt.chars().all(|c| c == '_'))
        {
            push_skel_span(&mut out, tt);
            continue;
        }
        let mut rest = t;
        if let Some(r) = callout_head_rest(t) {
            let head = &t[..t.len() - r.len()];
            push_skel_span(&mut out, head);
            rest = r;
        } else if let Some((head, r)) = line_skeleton_prefix(t) {
            push_skel_span(&mut out, head);
            rest = r;
        }
        push_source_body(&mut out, rest);
    }
    out
}

/// 斜杠面板：21 条命令（基础/媒体两组）+ 链接表单态。定位用
/// 桥传来的光标矩形（fixed），靠下时上翻避免溢出屏幕。
#[component]
pub(super) fn SlashPanel(
    bid: String,
    filter: String,
    anchor_x: f64,
    anchor_top: f64,
    anchor_bottom: f64,
    mut panel: Signal<Option<(String, String, f64, f64, f64)>>,
    mut slash_click: Signal<Option<(String, String)>>,
    mut link_for: Signal<Option<String>>,
    mut link_pos: Signal<(f64, f64, f64)>,
    mut link_click: Signal<Option<(String, String)>>,
) -> Element {
    // 定位/宽度 = 原版 use-slash.js 公式逐项移植：宽度由命令标题
    // 启发式估算（title 字数×16 + shortcut×8 + 固定 56，分组 +20），
    // min(360, max(220, 内容宽+12, 视口宽-24))；left 钳制在视口内
    // 12px 边距；top = 锚底 + 10，放不下（高 260 估算）则上翻。
    // 视口量以 visualViewport 为准（原版公式口径）：真机软
    // 键盘弹起时 vv 的 offset/height 与 inner* 分叉，只用
    // inner* 定位会把面板放到键盘下方的不可见区（真机
    // 「下半部输入、面板跑到上半部」的主因，代码级定性）；
    // vv 缺失时 fallback inner*、偏移为 0。
    let (vx, vy, vw, vh) = web_sys::window()
        .map(|w| {
            let iw = w.inner_width().ok().and_then(|v| v.as_f64()).unwrap_or(0.0);
            let ih = w.inner_height().ok().and_then(|v| v.as_f64()).unwrap_or(0.0);
            match w.visual_viewport() {
                Some(vp) => (vp.offset_left(), vp.offset_top(), vp.width(), vp.height()),
                None => (0.0, 0.0, iw, ih),
            }
        })
        .unwrap_or((0.0, 0.0, 0.0, 0.0));
    let mut max_content_w: f64 = 240.0;
    for c in SLASH_CMDS.iter() {
        let title_w = crate::i18n::t(c.title).chars().count() as f64 * 16.0;
        let short_w = c.shortcut.chars().count() as f64 * 8.0;
        let mut row_w = 24.0 + 10.0 + title_w + (if short_w > 0.0 { 8.0 + short_w } else { 0.0 }) + 22.0;
        if c.group > 0 {
            row_w += 20.0;
        }
        if row_w > max_content_w {
            max_content_w = row_w;
        }
    }
    let width = 360.0f64.min((max_content_w + 12.0).max(220.0).max(vw - 24.0));
    let left = (vx + vw - width - 12.0).min(anchor_x - 8.0).max(vx + 12.0);
    let mut top = anchor_bottom + 10.0;
    if top + 260.0 > vy + vh - 8.0 {
        top = (anchor_top - 260.0 - 10.0).max(vy + 76.0);
    }
    // 动态限高（原版 slash-panel 内联口径）：上限随锚点位
    // 置收紧、面板永不溢出视口底——下半部带靠收缩而非翻
    // 转解决；CSS 的静态 max-height:320 只作兜底。
    let style = format!(
        "left:{left}px;top:{top}px;width:{width}px;max-height:min(320px,calc(100dvh - {}px))",
        top + 16.0
    );
    if link_for.read().as_deref() == Some(bid.as_str()) {
        // 链接表单（斜杠审计 S8，原版口径）：预填 https:// 并
        // 聚焦全选；取消只退回命令列表（面板不关）；校验走 URL
        // 解析 + 协议白名单，不再是 starts_with 粗判。
        let mut url = use_signal(|| "https://".to_string());
        let mut err = use_signal(|| false);
        return rsx! {
            div { id: "slash-panel", class: "slash-panel", style: "{style}",
                role: "dialog",
                "aria-label": "{crate::i18n::t(\"slash.link_dialog_label\")}",
                "aria-orientation": "vertical",
                div { class: "slash-link-form",
                    div { class: "slash-link-title", "{crate::i18n::t(\"slash.link_form_title\")}" }
                    input {
                        class: "slash-link-input",
                        id: "moment-slash-link-url",
                        r#type: "url",
                        inputmode: "url",
                        autocomplete: "url",
                        required: true,
                        placeholder: "https://example.com",
                        value: "{url}",
                        "aria-invalid": if *err.read() { "true" } else { "false" },
                        "aria-describedby": if *err.read() { Some("moment-slash-link-error") } else { None },
                        onmounted: move |_| {
                            spawn(async move {
                                let mut eval = document::eval(
                                    "const i = document.querySelector('.slash-link-input'); if (i) { i.focus(); i.select(); } dioxus.send(null);",
                                );
                                let _ = eval.recv::<Value>().await;
                            });
                        },
                        oninput: move |e| {
                            err.set(false);
                            url.set(e.value());
                        },
                        // D-10：焦点在输入框时桥面板 keydown 不
                        // 接管（其 editableOf 门），Enter/Esc 在
                        // 此承接（原版 form onSubmit + input
                        // onKeyDown Esc）：Enter 走与提交按钮同
                        // 一校验路径、Esc 取消回命令列表。
                        onkeydown: {
                            let bid = bid.clone();
                            move |e: Event<KeyboardData>| {
                                if e.key() == Key::Enter {
                                    submit_slash_link(url, err, link_click, &bid);
                                } else if e.key() == Key::Escape {
                                    link_for.set(None);
                                }
                            }
                        },
                    }
                    if *err.read() {
                        div {
                            class: "slash-link-error",
                            id: "moment-slash-link-error",
                            role: "alert",
                            "{crate::i18n::t(\"slash.link_invalid\")}"
                        }
                    }
                    div { class: "slash-link-actions",
                        button {
                            onclick: move |_| {
                                link_for.set(None);
                            },
                            "{crate::i18n::t(\"action.cancel\")}"
                        }
                        button {
                            class: "slash-link-submit",
                            onclick: {
                                let bid = bid.clone();
                                move |_| submit_slash_link(url, err, link_click, &bid)
                            },
                            "{crate::i18n::t(\"slash.link_insert\")}"
                        }
                    }
                }
            }
        };
    }
    // 过滤/分组逐项对原版 slash-model.js filter：
    // 有查询 → 全串（本地化标题+副标题+keywords+type+拼音）
    // 小写包含匹配，前缀命中（标题+keywords 或拼音以查询
    // 开头）优先，其余按标题排序，无分组头；
    // 无查询 → 「最近使用」组置顶（按存储顺序，行尾带
    // 「最近」胶囊），其余命令按基础/媒体分组且排除已在
    // 最近组里的。
    let q = filter.trim().to_lowercase();
    struct SRow {
        head: Option<String>,
        cmd: Option<&'static SlashCmd>,
        sel: bool,
        recent: bool,
        /// 命令行序号（D-6：行 id moment-slash-option-{cidx}
        /// 与面板 aria-activedescendant 的指向，原版口径）
        cidx: usize,
        /// 行 aria-label（标题，副标题，快捷键 X；原版口径）
        aria: String,
    }
    fn slash_row_aria(c: &SlashCmd) -> String {
        let mut parts = vec![crate::i18n::t(c.title), crate::i18n::t(c.sub)];
        if !c.shortcut.is_empty() {
            parts.push(format!(
                "{} {}",
                crate::i18n::t("slash.shortcut_hint"),
                c.shortcut
            ));
        }
        parts.join("，")
    }
    let mut rows: Vec<SRow> = Vec::new();
    let mut next_cidx = 0usize;
    if !q.is_empty() {
        let mut hits: Vec<&'static SlashCmd> = SLASH_CMDS
            .iter()
            .filter(|c| {
                let hay = format!(
                    "{} {} {} {} {}",
                    crate::i18n::t(c.title),
                    crate::i18n::t(c.sub),
                    c.kw,
                    c.ty,
                    c.py
                )
                .to_lowercase();
                hay.contains(&q)
            })
            .collect();
        hits.sort_by(|a, b| {
            let starts = |c: &SlashCmd| {
                let tk = format!("{} {}", crate::i18n::t(c.title), c.kw).to_lowercase();
                (tk.starts_with(&q) || c.py.starts_with(&q)) as u8
            };
            starts(b)
                .cmp(&starts(a))
                .then_with(|| slash_title_cmp(&crate::i18n::t(a.title), &crate::i18n::t(b.title)))
        });
        for (i, c) in hits.into_iter().enumerate() {
            rows.push(SRow { head: None, cmd: Some(c), sel: i == 0, recent: false, cidx: next_cidx, aria: slash_row_aria(c) });
            next_cidx += 1;
        }
    } else {
        let recent_ids = slash_recent_ids();
        let recent_cmds: Vec<&'static SlashCmd> = recent_ids
            .iter()
            .filter_map(|oid| SLASH_CMDS.iter().find(|c| &c.oid == oid))
            .collect();
        let mut first = true;
        if !recent_cmds.is_empty() {
            rows.push(SRow {
                head: Some(crate::i18n::t("slash.recent")),
                cmd: None,
                sel: false,
                recent: false,
                cidx: 0,
                aria: String::new(),
            });
            for c in &recent_cmds {
                rows.push(SRow { head: None, cmd: Some(c), sel: first, recent: true, cidx: next_cidx, aria: slash_row_aria(c) });
                next_cidx += 1;
                first = false;
            }
        }
        for g in [0u8, 1u8] {
            let items: Vec<&'static SlashCmd> = SLASH_CMDS
                .iter()
                .filter(|c| c.group == g && !recent_ids.iter().any(|oid| oid == c.oid))
                .collect();
            if items.is_empty() {
                continue;
            }
            rows.push(SRow {
                head: Some(crate::i18n::t(if g == 0 {
                    "slash.group_basic"
                } else {
                    "slash.group_media"
                })),
                cmd: None,
                sel: false,
                recent: false,
                cidx: 0,
                aria: String::new(),
            });
            for c in items {
                rows.push(SRow { head: None, cmd: Some(c), sel: first, recent: false, cidx: next_cidx, aria: slash_row_aria(c) });
                next_cidx += 1;
                first = false;
            }
        }
    }
    let any = rows.iter().any(|r| r.cmd.is_some());
    rsx! {
        div { id: "slash-panel", class: "slash-panel", style: "{style}",
            role: "listbox",
            "aria-label": "{crate::i18n::t(\"slash.panel_label\")}",
            "aria-orientation": "vertical",
            "aria-activedescendant": any.then(|| "moment-slash-option-0".to_string()),
            for row in rows {
                if let Some(label) = row.head {
                    div { class: "slash-section-heading", "{label}" }
                }
                if let Some(c) = row.cmd {
                    button {
                        class: if row.sel { "slash-row sel" } else { "slash-row" },
                        id: "moment-slash-option-{row.cidx}",
                        role: "option",
                        "data-act": "{c.act}",
                        "aria-selected": if row.sel { "true" } else { "false" },
                        "aria-label": "{row.aria}",
                        onclick: {
                            let act = c.act;
                            let bid = bid.clone();
                            move |_| {
                                if act == "link" {
                                    // 与键盘 slashLink 路径一致化：
                                    // 进表单的同时以面板现值锚定
                                    // link_pos，不再借面板分支残留
                                    // 锚点渲染（潜伏不一致收口）。
                                    link_pos.set((anchor_x, anchor_top, anchor_bottom));
                                    link_for.set(Some(bid.clone()));
                                } else {
                                    panel.set(None);
                                    slash_click.set(Some((bid.clone(), act.to_string())));
                                }
                            }
                        },
                        span { class: "slash-row-icon",
                            crate::icons::Icon { name: c.icon.to_string(), size: 20, stroke_width: "1.9".to_string(), stroke: "currentColor".to_string() }
                        }
                        span { class: "slash-row-copy",
                            span { class: "slash-row-title",
                                span { class: "slash-row-title-text",
                                    SlashHl { text: crate::i18n::t(c.title), q: q.clone() }
                                }
                                if row.recent {
                                    span { class: "slash-recent-pill", "aria-label": "{crate::i18n::t(\"slash.recent\")}", "{crate::i18n::t(\"slash.recent_pill\")}" }
                                }
                            }
                            span { class: "slash-row-subtitle",
                                SlashHl { text: crate::i18n::t(c.sub), q: q.clone() }
                            }
                        }
                        if !c.shortcut.is_empty() {
                            span { class: "slash-shortcut", "{c.shortcut}" }
                        }
                    }
                }
            }
            if !any {
                // 空态（D-5，原版 slash-panel.js 全形）：28px
                // 搜索图标 + 未找到匹配命令 + 拼音 kbd 提示行，
                // role=status。
                div { class: "slash-empty-state", role: "status",
                    svg {
                        width: "28",
                        height: "28",
                        view_box: "0 0 20 20",
                        fill: "none",
                        stroke: "currentColor",
                        stroke_width: "1.5",
                        stroke_linecap: "round",
                        stroke_linejoin: "round",
                        "aria-hidden": "true",
                        circle { cx: "8.5", cy: "8.5", r: "5.5" }
                        line { x1: "12.5", y1: "12.5", x2: "17", y2: "17" }
                    }
                    div { "{crate::i18n::t(\"slash.no_match\")}" }
                    div { class: "slash-empty-hint",
                        "{crate::i18n::t(\"slash.empty_hint_lead\")}"
                        kbd { "bt" }
                        " {crate::i18n::t(\"slash.empty_hint_1\")} · "
                        kbd { "tp" }
                        " {crate::i18n::t(\"slash.empty_hint_2\")} · "
                        kbd { "yykp" }
                        " {crate::i18n::t(\"slash.empty_hint_3\")}"
                    }
                }
            }
        }
    }
}

/// 选区套用浮条（双态套用批三入口矩阵入口②）：有
/// 选区时由桥 mdBar 消息唤起（锚 = 选区矩形），项
/// 集与斜杠面板同源——SLASH_CMDS 中可套用子集
/// （段级双态项 + 公式 + 普通文本，谓词读 ops 的
/// 双态集单点）。按钮 pointerdown 先行
/// preventDefault：点按不夺焦、不收拢原生选区，
/// 分发经桥 __mnMdApply 以当时的选区快照走
/// mdApply op（op 与态机仍单点、本组件只承接呈现
/// 与触发）。定位：选区上方优先、空间不足落下
/// 方，横向按条宽钳制在视口内。
#[component]
pub(super) fn MdApplyBar(
    anchor_x: f64,
    anchor_top: f64,
    anchor_bottom: f64,
    mut md_bar: Signal<Option<(f64, f64, f64)>>,
) -> Element {
    let (vx, vy, vw) = web_sys::window()
        .map(|w| {
            let iw = w.inner_width().ok().and_then(|v| v.as_f64()).unwrap_or(0.0);
            match w.visual_viewport() {
                Some(vp) => (vp.offset_left(), vp.offset_top(), vp.width()),
                None => (0.0, 0.0, iw),
            }
        })
        .unwrap_or((0.0, 0.0, 0.0));
    let items: Vec<&SlashCmd> = SLASH_CMDS
        .iter()
        .filter(|c| {
            super::ops::MD_BISTATE_ACTS.contains(&c.act)
                || c.act == "formula"
                || c.act == "paragraph"
        })
        .collect();
    // 窄视口（手机 393）单行 11 项会溢出，CSS flex-wrap
    // 折行；几何按折后宽高落点，避免末项（公式）落在
    // viewport 外（MB-F Playwright 点不中）。
    let raw_w = items.len() as f64 * 38.0 + 8.0;
    let bar_w = raw_w.min(vw - 16.0);
    let cols = ((bar_w - 8.0) / 38.0).floor().max(1.0);
    let rows = ((items.len() as f64) / cols).ceil().max(1.0);
    let bar_h = rows * 38.0 + 8.0;
    let left = (anchor_x - bar_w / 2.0)
        .max(vx + 8.0)
        .min((vx + vw - bar_w - 8.0).max(vx + 8.0));
    let mut top = anchor_top - bar_h - 8.0;
    if top < vy + 70.0 {
        top = anchor_bottom + 8.0;
    }
    let style = format!("left:{left}px;top:{top}px");
    rsx! {
        div {
            class: "md-apply-bar",
            style: "{style}",
            role: "toolbar",
            "aria-label": "{crate::i18n::t(\"editor.md_menu_aria\")}",
            for c in items {
                button {
                    class: "md-apply-btn",
                    "data-act": "{c.act}",
                    title: "{crate::i18n::t(c.title)}",
                    "aria-label": "{crate::i18n::t(c.title)}",
                    onpointerdown: {
                        let act = c.act;
                        move |e: Event<PointerData>| {
                            e.prevent_default();
                            // 勿先卸浮条：卸载触重渲会收拢选区，
                            // 异步 __mnMdApply 读不到跨段端点（MB-A）。
                            // 卸条由 mdApply / mdBarClose 负责。
                            spawn(async move {
                                let js = format!(
                                    "window.__mnMdApply && window.__mnMdApply({}); dioxus.send(null);",
                                    serde_json::to_string(act).unwrap_or_default()
                                );
                                let mut eval = document::eval(&js);
                                let _ = eval.recv::<Value>().await;
                            });
                        }
                    },
                    crate::icons::Icon { name: c.icon.to_string(), size: 18, stroke_width: "1.9".to_string(), stroke: "currentColor".to_string() }
                }
            }
        }
    }
}

/// MD 渲染态 → 源码编辑态的进入单点（单块预览的点击与
/// 键盘共用，web-md-bistate-view）：置 MdEdit 上下文 +
/// 同步武装桥的挂载落点守卫。落点 = 源码末尾（原版同行
/// 为：use-editor-dom.js:117-135 块级预览与 183-238 通用
/// 还原均为 selectNodeContents + collapse(false)，表格
/// 分行时落最后一行末尾——单块模型下即全文末尾；点击位
/// 置不参与落点）。双态状态机本体（编辑态的回车生效、
/// 提交后落点处置）归双态重构甲线，本函数只承接呈现面
/// 的「进入」动作，进入机制与既有点击路逐字同。
/// `.md-hit` 内 checkbox 热区命中：用点击客户坐标对照
/// 各 `input[type=checkbox]` 的 bounding rect。命中返回序号。
fn checkbox_hit_ordinal(bids_attr: &str, x: f64, y: f64) -> Option<usize> {
    use wasm_bindgen::JsCast;
    let document = web_sys::window()?.document()?;
    let sel = format!(".md-hit[data-bids=\"{bids_attr}\"]");
    let hit = document.query_selector(&sel).ok()??;
    let list = hit.query_selector_all("input[type=checkbox]").ok()?;
    for i in 0..list.length() {
        let Some(node) = list.get(i) else { continue };
        let Ok(el) = node.dyn_into::<web_sys::Element>() else { continue };
        let r = el.get_bounding_client_rect();
        // 略扩热区，贴近触控友好
        let pad = 4.0;
        if x >= r.left() - pad
            && x <= r.right() + pad
            && y >= r.top() - pad
            && y <= r.bottom() + pad
        {
            return Some(i as usize);
        }
    }
    None
}

/// 单块或多块（合并列表预览）上翻转第 ordinal 个 MD 任务项。
fn toggle_md_task_in_bids(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
    bids: &[String],
    ordinal: usize,
) -> bool {
    // 跨块累计任务序号，落在某块内则只改该块源码。
    let mut remaining = ordinal;
    let d0 = doc.read().clone();
    for bid in bids {
        let Some(loc) = find_loc(&d0, bid) else { continue };
        let plain = node_at(&d0, loc).plain_text();
        // 数本块任务数：尝试从 0 递增直到 miss
        let mut n = 0usize;
        while super::ops::md_toggle_task_text(&plain, n).is_some() {
            n += 1;
        }
        if remaining < n {
            if super::ops::op_md_toggle_task(&mut doc, bid, remaining) {
                persist.call(doc.read().clone(), title.read().clone(), data);
                return true;
            }
            return false;
        }
        remaining -= n;
    }
    false
}


/// 当前焦点落在该 `.md-hit` 内的任务勾选时，返回组内序号。
/// 去 disabled 后勾选可聚焦；空格/回车应翻勾而非进编辑。
fn focused_checkbox_ordinal(bids_attr: &str) -> Option<usize> {
    use wasm_bindgen::JsCast;
    let document = web_sys::window()?.document()?;
    let active = document.active_element()?;
    let input = active.dyn_into::<web_sys::HtmlInputElement>().ok()?;
    if input.type_() != "checkbox" {
        return None;
    }
    let sel = format!(".md-hit[data-bids=\"{bids_attr}\"]");
    let hit = document.query_selector(&sel).ok()??;
    if !hit.contains(Some(input.as_ref())) {
        return None;
    }
    let list = hit.query_selector_all("input[type=checkbox]").ok()?;
    for i in 0..list.length() {
        let Some(node) = list.get(i) else { continue };
        if node.is_same_node(Some(input.as_ref())) {
            return Some(i as usize);
        }
    }
    None
}

/// 勾选钮上的翻勾键（空格/回车）；与 md_enter_key 同键，
/// 但只在 focused_checkbox_ordinal 命中时使用。
fn md_task_key(e: &Event<KeyboardData>) -> bool {
    if e.key() == Key::Enter || e.key() == Key::Character(" ".to_string()) {
        e.prevent_default();
        true
    } else {
        false
    }
}

pub(super) fn enter_md_source(
    ctx: Option<crate::blocks::MdEdit>,
    bid: &str,
    form: &str,
    caret_off: usize,
) {
    let Some(c) = ctx else { return };
    let mut s = c.0;
    s.set(Some(bid.to_string()));
    diag::log(
        "EDIT",
        &format!("md preview -> source edit {bid} form={form} caret=end offset={caret_off}"),
    );
    // 同步武装（不再 setTimeout 硬等，与 list-group 同路，
    // 见 sync_arm_md_focus）。
    sync_arm_md_focus(bid);
}

/// MD 渲染态的键盘进入口径（与点击同入）：回车/空格视
/// 为激活（行内预览 p 的 aria-label 承诺「按回车或空格
/// 编辑」，此前只有点击接线、键盘激活无路）。空格拦截
/// 默认滚动；其余键不干预（Tab 焦点移动等原生行为保留）。
pub(super) fn md_enter_key(e: &Event<KeyboardData>) -> bool {
    if e.key() == Key::Enter || e.key() == Key::Character(" ".to_string()) {
        e.prevent_default();
        true
    } else {
        false
    }
}

/// 同步武装 md 源码落点守卫（window.__mnFocusAtMount，桥内
/// MutationObserver 守候目标挂载后经 __mnFocus 落点，
/// usize::MAX 由其钳到文本长）。必须同步直调而非 spawn
/// eval：MergedListPreview 在编辑态置位后立即卸载，其
/// spawn 任务随组件作用域取消、eval 永不执行（第八批时间
/// 线探针实测 ARM 未达）；EditorBlock 单块入口不卸载故旧
/// spawn 偶能存活。未安装时跳过（桥随编辑器挂载先行安装）。
/// off 变体（sync_arm_md_focus_at）供斜杠 MD 应用路以
/// 换算落点武装（甲线 §2.5），末尾口径经无参版沿用。

/// MD 源码套用后回写非受控 mdsrc DOM（web-md-bistate）：
/// EditableDiv 用 use_hook 锁初始 HTML，同块换骨架（标题→
/// 引用等）模型已变但活 DOM 不重挂——只靠 sync_arm_md_focus
/// 会表现为「只剥 /、骨架不换」（MB-C，2026-12-06）。
/// 与智能前缀 / 粘贴同路走 dom_set → __mnSetHtml。
pub(super) fn push_md_src_dom(
    dom_set: &mut Signal<Option<(String, String, usize)>>,
    bid: &str,
    src: &str,
    off: usize,
) {
    dom_set.set(Some((bid.to_string(), md_source_painted_html(src), off)));
}

pub(super) fn sync_arm_md_focus_at(bid: &str, off: usize) {
    let Some(w) = web_sys::window() else { return };
    let wv: &wasm_bindgen::JsValue = w.as_ref();
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnFocusAtMount".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = func.call2(
                wv,
                &wasm_bindgen::JsValue::from_str(bid),
                &wasm_bindgen::JsValue::from_f64(off as f64),
            );
        }
    }
}

fn sync_arm_md_focus(bid: &str) {
    sync_arm_md_focus_at(bid, usize::MAX);
}

/// md 分类 → 桥侧 kind 名（甲线契约 data-mdkind 的取值
/// 单点）：编辑态块挂载时按当前源码分类下传，桥的回
/// 车分界判定（mdEnterRoute）据此选表（code/list 特殊
/// 规、余者 generic 提交）。编辑中模型文本逐键更新、
/// 本值随重渲染刷新。
pub(super) fn md_kind_name(plain: &str) -> &'static str {
    match crate::blocks::md_classify(plain) {
        Some(crate::blocks::MdKind::Code(_)) => "code",
        Some(crate::blocks::MdKind::List { .. }) => "list",
        Some(crate::blocks::MdKind::Callout { .. }) => "callout",
        Some(crate::blocks::MdKind::Heading { .. }) => "heading",
        Some(crate::blocks::MdKind::Quote(_)) => "quote",
        Some(crate::blocks::MdKind::Divider) => "divider",
        Some(crate::blocks::MdKind::Table { .. }) => "table",
        Some(crate::blocks::MdKind::Rich(_)) => {
            // 块级公式 `$$…$$` 与代码围栏同走空行提交 /
            // 非空续行（editor.js mdEnterRoute kind=code），
            // 避免归 rich 后回车即整块提交、无法多行编辑。
            if is_math_block_source(plain) {
                "code"
            } else {
                "rich"
            }
        }
        None => "none",
    }
}

/// 源码是否为块级公式围栏（开行/闭行 `$$`）。
fn is_math_block_source(plain: &str) -> bool {
    let t = plain.trim_matches('\n');
    let lines: Vec<&str> = t.split('\n').collect();
    lines.len() >= 2 && lines[0].trim() == "$$" && lines[lines.len() - 1].trim() == "$$"
}
