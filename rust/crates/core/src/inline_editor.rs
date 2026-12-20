//! 行内节点 ⇄ 编辑态 HTML：全字面口径（斜杠审计 S3 的 core 互转对）。
//!
//! 行为规格是原版编辑器：模型侧一个文本块的 children 就是
//! `[{text: 整段字面}]`——格式全部以字面标记住在字符串里（斜杠
//! 行内命令的包裹对，src/app/editor/use-slash.js）：
//! 粗 `**…**`、斜 `*…*`、删除线 `~~…~~`、行内代码 `` `…` ``、
//! 高亮 `==…==`、链接 `[文字](url)`；编辑器 HTML 侧
//! renderDocToEditorHTML 对普通块只写转义后的纯文本（esc()），
//! parseEditorDOM 回读 textContent、且只认 children[0]。
//!
//! 现行渲染对（inline_html::inlines_to_html / html_to_inlines）是
//! bool 标记 ⇄ 元素口径，与编辑口径的丢失点：
//! 1. 表示分叉：同一格式按产生路径不同存成 bool 节点或字面
//!    文本；bool 节点存回后原版编辑器只读 children[0].text，
//!    多子节点段落的后段内容与全部标记语义在原版侧不可见，
//!    原版再保存即丢失。
//! 2. 写侧 split_highlight 把字面 == 切成 <mark> 元素——渲染
//!    口径正确，但编辑态里标记应保持字面（见下「与渲染对的
//!    分工」）。
//! 3. 链接节点除 url 外的 extra 字段、文本节点的未知 extra
//!    键在元素口径下无处安放，往返即丢。
//!
//! 本对的规范（编辑口径）：
//! - 写（inlines_to_editor_html）：先把 inlines 折叠成一段字面
//!   文本——bool 标记按上表折成字面包裹对（规范顺序：粗、斜、
//!   删、码；关闭序镜像），链接节点折成 `[文字](url)`（文字内
//!   `\`/`[`/`]` 反斜杠转义、换行折空格，与原版 inline_link
//!   插入口径一致；url 含 `)` 或空白时用 `[文字](<url>)` 尖角
//!   形），高亮字段同折字面 ==（存量字面原样透传）；然后整段
//!   HTML 转义、\n 写成 <br>。
//! - 例外（唯一非字面）：下划线在原版没有字面包裹对（斜杠命令
//!   与 md 预处理均无），故编辑态 HTML 里以下划线段落 `<u>…</u>`
//!   元素承载（其余标记仍折字面住在元素内的文本里），读侧还原
//!   为 underline bool 节点。此不对称是原版规格决定的，往返内
//!   无损。
//! - 读（editor_html_to_inlines）：先经渲染对的解析器归一
//!   （同义标签 strong/em/del、未知标签剥壳、实体解码、<br>→\n、
//!   <mark>→字面 ==、零宽空格剥除、相邻同标记合并），再把元素
//!   标记折回字面，输出原版形状：无下划线时恰一个纯文本节点；
//!   含下划线时下划线段为独立的 underline 节点、其余为字面
//!   文本节点。
//! - 往返性质：字面模型输入 → 写 → 读 **逐节点恒等**；bool
//!   标记输入 → 写 → 读得规范字面形，再写得同一 HTML（不
//!   动点）；编辑态 HTML → 读 → 写 → 读恒等（稳定）。
//!
//! 与渲染对的分工：只读渲染/导出继续用 inlines_to_html（== 切
//! <mark>、标记成元素）；本对只供编辑器填充/回收 contenteditable
//! 时替换调用（接线不在本模块内）。
//!
//! 已知口径差（有意，记录在案）：
//! - 软换行 \n ⇄ <br>：原版 textContent 回读会吞 <br> 的换行，
//!   本对按 Rust 编辑器既有口径保留（与渲染对一致）；唯一
//!   例外是块内唯一内容的占位 <br>（浏览器删空块的序列化
//!   伪影）读回为空文本，不以 "\n" 入模型——字面输入 "\n"
//!   经本对写→读得空形，恒等性对此一输入让位。
//! - 链接子节点带下划线时折字面会丢下划线（原版链接字面无此
//!   概念）；链接节点的 url 之外 extra、文本节点未知 extra 键
//!   折叠时丢弃——编辑口径的保留字母表就是标记 bool + url。
//! - 字面文本里用户自敲的标记字符不做反斜杠转义（与原版一
//!   致：它们在模型里是字面、在 md 预览里如何解释与原版同）。
//! - U+00A0（不换行空格）在本对内归一为普通空格（fold_text）：
//!   浏览器在行内元素边界把普通空格序列化为 &nbsp; 的编辑
//!   伪影不入模型；含 NBSP 的字面输入经本对写→读得空格形
//!   （恒等性对此一字符让位，S1 登记）。

use crate::inline_html::html_to_inlines;
use crate::md::tag_spans;
use crate::model::Node;

fn mark_of(node: &Node, key: &str) -> bool {
    let v = match key {
        "bold" => node.bold,
        "italic" => node.italic,
        "underline" => node.underline,
        "strikethrough" => node.strikethrough,
        "code" => node.code,
        "highlight" => node.highlight,
        _ => None,
    };
    v.unwrap_or(false)
}

fn is_underline(node: &Node) -> bool {
    mark_of(node, "underline")
}

/// 不透明原子判定（旧端保真，任务32）：行内序列里
/// 带 type 且非 link 的子节点（未来行内原子 quote/
/// callout 等，或任何未知 typed 节点）——本端编辑
/// 面不理解其语义，恒以占位面承载、原节点 JSON
/// 随占位往返，编辑保存不丢节点不丢字。link 与
/// 纯文本节点是已知行内形，不入此列。
pub fn is_opaque_atom(node: &Node) -> bool {
    matches!(node.block_type(), Some(t) if t != "link")
}

/// 原子占位 HTML：contenteditable=false 使其在编
/// 辑面为不可拆的整体（光标跳过、删除整删，与
/// iOS 占位 run 同口径）；呈现文本 = 原子纯文本
/// （显字不吞字），节点本体 JSON 进 data-mn-atom
/// 属性，回收侧 inline_html 解析器原样还原。
/// 文本型原子内文按 children 标记出元素面（I4：
/// 旧口径纯文本面、children 粗/斜/链接不渲染）；
/// 子编辑草稿（字面标记形，atom_body_draft 单源）
/// 进 data-mn-atom-draft 供浮层取材，草稿不再取
/// 面 textContent 压平标记。字面型/无内文型维持
/// 纯文本面。
fn atom_html(node: &Node) -> String {
    let json = serde_json::to_string(node).unwrap_or_default();
    let ty = node.block_type().unwrap_or("");
    let inner = if crate::inline_atom::is_text_atom_type(ty) {
        let kids: &[Node] = if matches!(
            ty,
            "bulleted-list" | "numbered-list" | "bulletList" | "numberList"
        ) {
            node.children
                .as_deref()
                .and_then(|c| c.first())
                .filter(|it| it.block_type() == Some("list-item"))
                .and_then(|it| it.children.as_deref())
                .unwrap_or(&[])
        } else {
            node.children.as_deref().unwrap_or(&[])
        };
        if kids.is_empty() {
            crate::escape::escape_text(&node.plain_text()).replace('\n', "<br>")
        } else {
            crate::inline_html::inlines_to_html(kids)
        }
    } else {
        crate::escape::escape_text(&node.plain_text()).replace('\n', "<br>")
    };
    format!(
        "<span class=\"mn-atom\" contenteditable=\"false\" \
         data-mn-atom=\"{}\" data-mn-atom-draft=\"{}\">{}</span>",
        crate::escape::escape_attr(&json),
        crate::escape::escape_attr(&crate::inline_atom::atom_body_draft(node)),
        inner
    )
}

/// 标记折字面的规范包裹对（下划线除外，它走 <u> 元素）。
/// 返回 (开, 闭)；顺序 高亮→粗→斜→删→码（高亮最外，
/// 与导出 MD ==**…**== 同序），闭序镜像，相邻拼接
/// （粗+斜即 ***…***）。highlight 字段经此折字面 ==
/// 入源码态、涂装 emit_painted 再派生 <mark>，读回
/// <mark>→字段→折字面恒等（I1 双读单源）。
fn literal_wraps(node: &Node, text: &str) -> (String, String) {
    let mut open = String::new();
    let mut close = String::new();
    if mark_of(node, "highlight") {
        open.push_str("==");
        close.push_str("==");
    }
    if mark_of(node, "bold") {
        open.push_str("**");
        close.insert_str(0, "**");
    }
    if mark_of(node, "italic") {
        open.push_str("*");
        close.insert_str(0, "*");
    }
    if mark_of(node, "strikethrough") {
        open.push_str("~~");
        close.insert_str(0, "~~");
    }
    if mark_of(node, "code") {
        // 定界串长认文本内最长反引号串+1（code_span_wraps
        // 单源，导出包裹同口径），保证字面可往返辨认。
        let (o, c) = crate::export_text::code_span_wraps(text);
        open.push_str(&o);
        close.insert_str(0, &c);
    }
    (open, close)
}

/// 链接文字的字面转义（原版 inline_link 口径）：`\`、`[`、`]
/// 反斜杠转义，换行折成空格。
fn escape_link_text(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        match c {
            '\\' | '[' | ']' => {
                out.push('\\');
                out.push(c);
            }
            '\n' | '\r' => out.push(' '),
            _ => out.push(c),
        }
    }
    out
}

/// 把 inlines 折成一段字面文本（不做 HTML 转义）。`in_link`
/// 为真时文本按链接文字口径转义、下划线无处安放直接并入
/// （已知口径差，见模块头）。
fn fold_literal(nodes: &[Node], in_link: bool) -> String {
    let mut out = String::new();
    for n in nodes {
        fold_node_literal(n, in_link, &mut out);
    }
    out
}

fn fold_node_literal(node: &Node, in_link: bool, out: &mut String) {
    if node.block_type() == Some("link") {
        let url = node.url.as_deref().unwrap_or("");
        let inner = fold_literal(node.children.as_deref().unwrap_or(&[]), true);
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
        let body = if in_link {
            escape_link_text(&fold_text(text))
        } else {
            fold_text(text)
        };
        let (open, close) = literal_wraps(node, &body);
        out.push_str(&open);
        out.push_str(&body);
        out.push_str(&close);
        return;
    }
    if let Some(kids) = &node.children {
        for k in kids {
            fold_node_literal(k, in_link, out);
        }
    }
}

fn any_underline(nodes: &[Node]) -> bool {
    nodes.iter().any(|n| {
        !is_opaque_atom(n)
            && ((n.text.is_some() && is_underline(n))
                || n.children.as_deref().is_some_and(any_underline))
    })
}

/// 字面段 → 编辑态 HTML 片段。paint=false 为旧口径逐字
/// （转义 + \n→<br>）；paint=true 走派生涂装（见
/// inlines_to_editor_html_painted）。
fn emit_literal(lit: &str, paint: bool) -> String {
    if paint {
        emit_painted(lit)
    } else {
        crate::escape::escape_text(lit).replace('\n', "<br>")
    }
}

fn push_escaped_chars(out: &mut String, chars: &[char]) {
    if chars.is_empty() {
        return;
    }
    let s: String = chars.iter().collect();
    out.push_str(&crate::escape::escape_text(&s).replace('\n', "<br>"));
}

/// 涂装文本段输出（带元素边界空格口径）：`after_el` 为
/// 真（刚闭合一个涂装元素）时，段首的普通空格写成
/// &nbsp;——Chrome 在行内元素后的空格文本节点边界续打
/// 会吞掉普通空格并把新字吸进元素内（S1 探针实证：
/// 蓝字段后空格消失、续字入蓝字段）；NBSP 是不可折叠的真
/// 字符、续打稳定，且读回经 fold_text 归一为普通空格
/// 不入模型、字符计数与偏移不变。其余字符照常转义。
fn push_painted_text(out: &mut String, chars: &[char], after_el: &mut bool) {
    if chars.is_empty() {
        return;
    }
    let mut rest = chars;
    if *after_el && rest[0] == ' ' {
        out.push_str("&nbsp;");
        rest = &rest[1..];
    }
    if !rest.is_empty() {
        *after_el = false;
        push_escaped_chars(out, rest);
    }
}

/// 派生涂装（行内派生收敛单点，web-editor-text-run S1）：
/// 对字面文本同遍派生行内呈现——`==…==` 包
/// `<mark class="moment-highlight">`、#标签 包
/// `<span class="mn-tag-text">`（md::tag_spans 文法单
/// 点，与卡面标签派生同源；正文面呈现为 `#` + 蓝色
/// 文本、无胶囊包裹——2026-12-05 用户裁定，卡面
/// .glass-tag 胶囊分流保留、不经本单点）、标记族
/// `**粗**`/`*斜*`/`~~删~~`/`` `码` `` 包
/// strong/em/s/code（fix_web_todo_bold_literal：
/// 打开归一把结构化 bool 标记折成字面包裹对，段落
/// 靠 MD Rich 预览再渲染、真型块（待办/标题/引用/
/// callout/列表项）无预览面，涂装不派生标记族即
/// 字面 ** 泄漏编辑面，与 iOS 结构化粗体呈现分叉；
/// 派生后双端同形）。涂装纯属显示层：读回时元素
/// 还原字面包裹对、<span> 剥壳保字（inline_html
/// 解析器既有口径），模型恒为字面文本、零迁移。
/// 成形不再依赖任何事件链——文本在、派生即在
/// （取代 JS 实时高亮的事件包元素路）。
fn emit_painted(lit: &str) -> String {
    let chars: Vec<char> = lit.chars().collect();
    let mut out = String::new();
    let mut after_el = false;
    emit_painted_range(&chars, &mut out, &mut after_el);
    out
}

/// 涂装定界符表：(开定界, 闭定界, 开标签, 闭标签,
/// 内层是否再派生)。顺序即优先级（*** 先于 ** 先于
/// *）。代码跨度不在表内：定界串长随内容最长反引号
/// 串变长（code_span_wraps 同口径），走变长串扫描。
const PAINT_WRAPS: &[(&str, &str, &str, &str, bool)] = &[
    ("***", "***", "<strong><em>", "</em></strong>", true),
    ("**", "**", "<strong>", "</strong>", true),
    ("~~", "~~", "<s>", "</s>", true),
    ("==", "==", "<mark class=\"moment-highlight\">", "</mark>", true),
    ("*", "*", "<em>", "</em>", true),
];

/// 代码跨度闭串定位：开串长 n，闭串认同长反引号串
/// （异长串为内文，与 preview::try_code_span 同口径）。
fn find_code_span_close(chars: &[char], from: usize, n: usize) -> Option<usize> {
    let mut k = from;
    while k < chars.len() {
        if chars[k] == '`' {
            let mut e = k;
            while e < chars.len() && chars[e] == '`' {
                e += 1;
            }
            if e - k == n && k > from {
                return Some(k);
            }
            k = e;
        } else {
            k += 1;
        }
    }
    None
}

fn starts_with_at(chars: &[char], at: usize, pat: &str) -> bool {
    let p: Vec<char> = pat.chars().collect();
    chars.len() - at >= p.len() && chars[at..at + p.len()] == p[..]
}

/// 在 chars[from..] 找闭定界 pat 的首个位置；单 `*`
/// 闭合须非 `**` 的一半（粗体定界不冒充斜体闭合）。
fn find_paint_close(chars: &[char], from: usize, pat: &str) -> Option<usize> {
    let plen = pat.chars().count();
    let mut i = from;
    while i + plen <= chars.len() {
        if starts_with_at(chars, i, pat) {
            if pat == "*"
                && (chars.get(i + 1) == Some(&'*')
                    || (i > 0 && chars[i - 1] == '*'))
            {
                i += 1;
                continue;
            }
            return Some(i);
        }
        i += 1;
    }
    None
}

fn emit_painted_range(chars: &[char], out: &mut String, after_el: &mut bool) {
    let mut i = 0usize;
    let mut plain_start = 0usize;
    while i < chars.len() {
        // 代码跨度：变长反引号串定界（开串 n、闭串同长），
        // 内层字面不派生、空格衬剥除同旧口径。
        if chars[i] == '`' {
            let mut open_end = i;
            while open_end < chars.len() && chars[open_end] == '`' {
                open_end += 1;
            }
            let n = open_end - i;
            if let Some(end) = find_code_span_close(chars, open_end, n) {
                push_painted_text(out, &chars[plain_start..i], after_el);
                out.push_str("<code>");
                *after_el = false;
                let inner = &chars[open_end..end];
                let inner = if inner.len() >= 2
                    && inner[0] == ' '
                    && inner[inner.len() - 1] == ' '
                    && inner.iter().any(|c| *c == '`')
                {
                    &inner[1..inner.len() - 1]
                } else {
                    inner
                };
                push_escaped_chars(out, inner);
                out.push_str("</code>");
                *after_el = true;
                i = end + n;
                plain_start = i;
                continue;
            }
        }
        // 标记族定界命中：内层非空且首尾非空白才成形
        // （** 粗 ** 一类内侧带空白的字面不渲染，与
        // 斜杠包裹选区收缩口径同源）；代码内层可带
        // 空格衬（`` ` `` 形），只要求非空。
        let mut hit: Option<(&str, &str, &str, bool, usize, usize)> = None;
        for &(open, close, otag, ctag, recurse) in PAINT_WRAPS {
            if !starts_with_at(chars, i, open) {
                continue;
            }
            let inner_start = i + open.chars().count();
            let Some(end) = find_paint_close(chars, inner_start, close) else {
                continue;
            };
            let inner = &chars[inner_start..end];
            if inner.is_empty()
                || (recurse
                    && (inner[0].is_whitespace()
                        || inner[inner.len() - 1].is_whitespace()))
            {
                continue;
            }
            hit = Some((otag, ctag, close, recurse, inner_start, end));
            break;
        }
        if let Some((otag, ctag, close, recurse, inner_start, end)) = hit {
            push_painted_text(out, &chars[plain_start..i], after_el);
            out.push_str(otag);
            *after_el = false;
            if recurse {
                emit_painted_range(&chars[inner_start..end], out, after_el);
            } else {
                // 代码内层字面：双反引号形的空格衬剥除
                // （literal_wraps 写入时内衬，读回折字面
                // 时由 editor 对同口径还原单反引号形）。
                let inner = &chars[inner_start..end];
                let inner = if inner.len() >= 2
                    && inner[0] == ' '
                    && inner[inner.len() - 1] == ' '
                    && inner.iter().any(|c| *c == '`')
                {
                    &inner[1..inner.len() - 1]
                } else {
                    inner
                };
                push_escaped_chars(out, inner);
            }
            out.push_str(ctag);
            *after_el = true;
            i = end + close.chars().count();
            plain_start = i;
            continue;
        }
        // 链接字面 [文](url) 派生 <a> 面（link×formula
        // 混排根治）：原子混排段不走 MD Rich 预览，涂装
        // 不派生则链接恒字面泄漏编辑面。读回 fold_parsed
        // 把 <a> 折回字面，模型零迁移；href 属性转义。
        if chars[i] == '[' {
            let close_bracket = (i + 1..chars.len()).find(|&j| chars[j] == ']');
            if let Some(cb) = close_bracket {
                if cb > i + 1
                    && chars.get(cb + 1) == Some(&'(')
                    && !chars[i + 1..cb].iter().any(|c| *c == '\n' || *c == '[')
                {
                    let close_paren =
                        (cb + 2..chars.len()).find(|&j| chars[j] == ')');
                    if let Some(cp) = close_paren {
                        let url: String = chars[cb + 2..cp].iter().collect();
                        if !url.is_empty()
                            && !url.chars().any(|c| c.is_whitespace())
                        {
                            push_painted_text(
                                out,
                                &chars[plain_start..i],
                                after_el,
                            );
                            out.push_str("<a href=\"");
                            out.push_str(
                                &crate::escape::escape_attr(&url),
                            );
                            out.push_str("\">");
                            *after_el = false;
                            emit_painted_range(
                                &chars[i + 1..cb],
                                out,
                                after_el,
                            );
                            out.push_str("</a>");
                            *after_el = true;
                            i = cp + 1;
                            plain_start = i;
                            continue;
                        }
                    }
                }
            }
        }
        // #标签：tag_spans 文法单点（对剩余文本求跨度，
        // 首跨度起于当前位置才命中）。
        if chars[i] == '#' {
            let rest: String = chars[i..].iter().collect();
            if let Some(&(0, e)) = tag_spans(&rest).first() {
                push_painted_text(out, &chars[plain_start..i], after_el);
                out.push_str("<span class=\"mn-tag-text\">");
                push_escaped_chars(out, &chars[i..i + e]);
                out.push_str("</span>");
                *after_el = true;
                i += e;
                plain_start = i;
                continue;
            }
        }
        i += 1;
    }
    push_painted_text(out, &chars[plain_start..], after_el);
}

/// 行内节点序列 → 编辑态 HTML（填充 contenteditable 用）。
/// 全字面：折字面后整段转义；仅下划线段以 <u> 元素承载。
pub fn inlines_to_editor_html(nodes: &[Node]) -> String {
    inlines_to_editor_html_impl(nodes, false)
}

/// 涂装版编辑态 HTML：与 inlines_to_editor_html 同折字
/// 面，唯字面段经 emit_painted 派生蓝字标签/高亮/
/// 标记族呈现。编辑
/// 面填充与同步后重涂共用本函数（派生单点）；模型侧与
/// 读回口径不变。
pub fn inlines_to_editor_html_painted(nodes: &[Node]) -> String {
    let mut html = inlines_to_editor_html_impl(nodes, true);
    // 块尾涂装元素锚（S1 探针实证）：块以蓝字标签/高亮（或
    // 下划线包裹的蓝字标签）收尾时尾附零宽空格——光标落块
    // 尾时有元素外的真实文本节点可落，续打不被吸进元
    // 素内（无锚时 Chrome 把续字并入元素、模型字面被
    // 改写）；读回经 fold 剥除不入模型，__mnPaint 的模
    // 型等价文本同口径剥除，比对与偏移均不受影响。
    if [
        "</span>",
        "</mark>",
        "</strong>",
        "</em>",
        "</s>",
        "</code>",
        "</u>",
    ]
    .iter()
    .any(|s| html.ends_with(s))
    {
        html.push('\u{200b}');
    }
    html
}

fn inlines_to_editor_html_impl(nodes: &[Node], paint: bool) -> String {
    // 原子分段：非原子连续段走既有字面/下划线路，
    // 原子逐个出占位面（顺序与位置原样）。
    let mut out = String::new();
    let mut plain: Vec<Node> = Vec::new();
    let flush = |plain: &mut Vec<Node>, out: &mut String| {
        if plain.is_empty() {
            return;
        }
        let seg = std::mem::take(plain);
        if !any_underline(&seg) {
            out.push_str(&emit_literal(
                &fold_literal(&seg, false),
                paint,
            ));
        } else {
            write_editor_nodes(&seg, out, paint);
        }
    };
    for n in nodes {
        if is_opaque_atom(n) {
            flush(&mut plain, &mut out);
            out.push_str(&atom_html(n));
        } else {
            plain.push(n.clone());
        }
    }
    flush(&mut plain, &mut out);
    out
}

fn write_editor_nodes(nodes: &[Node], out: &mut String, paint: bool) {
    // 连续的非下划线段先攒成一段字面再转义，下划线文本段单独
    // 成 <u>；链接/容器递归（其内部下划线按已知口径差并入字面）。
    let mut plain: Vec<&Node> = Vec::new();
    let flush = |plain: &mut Vec<&Node>, out: &mut String| {
        if !plain.is_empty() {
            let lit: Vec<Node> = plain.drain(..).cloned().collect();
            out.push_str(&emit_literal(&fold_literal(&lit, false), paint));
        }
    };
    for n in nodes {
        if is_opaque_atom(n) {
            flush(&mut plain, out);
            out.push_str(&atom_html(n));
        } else if n.text.is_some() && is_underline(n) {
            flush(&mut plain, out);
            let (open, close) = literal_wraps(n, n.text.as_deref().unwrap_or(""));
            let mut inner = String::new();
            inner.push_str(&open);
            inner.push_str(&fold_text(n.text.as_deref().unwrap_or("")));
            inner.push_str(&close);
            out.push_str("<u>");
            out.push_str(&emit_literal(&inner, paint));
            out.push_str("</u>");
        } else if n.text.is_some() || n.block_type() == Some("link") {
            plain.push(n);
        } else if let Some(kids) = &n.children {
            flush(&mut plain, out);
            write_editor_nodes(kids, out, paint);
        }
    }
    flush(&mut plain, out);
}

/// 编辑态 HTML → 行内节点序列（从 contenteditable 回收时用）。
/// 输出原版形状：字面文本节点序列，下划线段为 underline 节点；
/// 全空时恰一个空文本节点（与原版兜底及渲染对口径一致）。
/// 唯一内容是单个 <br> 时同归空：浏览器把删空的块序列化为
/// 占位 <br>（逐字删空与选区删空同形），它不是用户敲的软
/// 换行——原版 textContent 回读本就吞掉它，模型侧空块恒为
/// 空文本（new_block / replaceRange 结果 / iOS 同口径），不
/// 让占位伪影以 "\n" 入模型落盘。带其它文本的 <br>（含首
/// 尾软换行与双 <br> 空行）照常保留为 \n。
pub fn editor_html_to_inlines(html: &str) -> Vec<Node> {
    let parsed = highlight_to_literal_merging(html_to_inlines(html));
    let mut out: Vec<Node> = Vec::new();
    let mut buf = String::new();
    for n in &parsed {
        fold_parsed(n, &mut out, &mut buf);
    }
    flush_buf(&mut out, &mut buf);
    if out.len() == 1 && out[0].text.as_deref() == Some("\n") && !is_underline(&out[0]) {
        out = vec![empty_text()];
    }
    if out.is_empty() {
        out.push(empty_text());
    }
    out
}

/// 编辑对读侧高亮归一（I1）：解析器 <mark> 落
/// highlight 字段，源码态模型恒字面形——字段转
/// ==…== 字面并与相邻同（其余）标记文本段合并，
/// 使嵌套形 **#旅行 ==重点==** 涂装往返逐字恒等
/// （不合并则粗段被高亮段切成两对 ** 定界、模型
/// 文本无故增字）。不透明原子内字段不碰（节点
/// 身份保真）；link/容器子列递归同口径。
fn highlight_to_literal_merging(nodes: Vec<Node>) -> Vec<Node> {
    let mut out: Vec<Node> = Vec::new();
    for mut n in nodes {
        if is_opaque_atom(&n) {
            out.push(n);
            continue;
        }
        if let Some(kids) = n.children.take() {
            n.children = Some(highlight_to_literal_merging(kids));
            out.push(n);
            continue;
        }
        if n.highlight == Some(true) {
            if let Some(t) = &n.text {
                n.text = Some(format!("=={t}=="));
            }
            n.highlight = None;
        }
        if n.is_text() {
            if let Some(last) = out.last_mut() {
                let same_marks = last.is_text()
                    && last.bold == n.bold
                    && last.italic == n.italic
                    && last.underline == n.underline
                    && last.strikethrough == n.strikethrough
                    && last.code == n.code
                    && last.highlight == n.highlight;
                if same_marks {
                    if let (Some(a), Some(b)) =
                        (&mut last.text, &n.text)
                    {
                        a.push_str(b);
                        continue;
                    }
                }
            }
        }
        out.push(n);
    }
    out
}

/// 编辑器读回的文本归一：不换行空格 U+00A0 → 普通空格。
/// 浏览器在行内元素边界（蓝字标签/高亮/下划线）编辑时把普
/// 通空格序列化为 &nbsp;（与零宽空格同类的编辑伪影，
/// 非用户输入本意），折回模型前归一，防伪影入模型
/// （web-editor-text-run S1 派生涂装引入元素边界后的
/// 配套口径）。仅本编辑对读侧；渲染对/导入路
/// （html_to_inlines）不经此归一，存量 NBSP 保真不变。
fn fold_text(text: &str) -> String {
    if text.contains('\u{a0}') {
        text.replace('\u{a0}', " ")
    } else {
        text.to_string()
    }
}

fn empty_text() -> Node {
    Node {
        text: Some(String::new()),
        ..Default::default()
    }
}

fn text_node(text: String) -> Node {
    Node {
        text: Some(text),
        ..Default::default()
    }
}

fn flush_buf(out: &mut Vec<Node>, buf: &mut String) {
    if !buf.is_empty() {
        out.push(text_node(std::mem::take(buf)));
    }
}

/// 把解析器归一后的节点折进输出：文本的非下划线标记折字面进
/// buf；下划线文本段自成一个 underline 节点（其余标记折字面
/// 住进它的文本）；链接折字面进 buf；容器递归。
fn fold_parsed(node: &Node, out: &mut Vec<Node>, buf: &mut String) {
    if is_opaque_atom(node) {
        // 原子占位回收的节点原样入列（任务32）：
        // 不折字面、不压平，身份与子文本全保。
        flush_buf(out, buf);
        out.push(node.clone());
        return;
    }
    if node.block_type() == Some("link") {
        buf.push_str(&fold_literal(std::slice::from_ref(node), false));
        return;
    }
    if let Some(text) = &node.text {
        if text.is_empty() {
            return;
        }
        let text = &fold_text(text);
        let (open, close) = literal_wraps(node, text);
        if is_underline(node) {
            flush_buf(out, buf);
            out.push(Node {
                text: Some(format!("{open}{text}{close}")),
                underline: Some(true),
                ..Default::default()
            });
        } else {
            buf.push_str(&open);
            buf.push_str(text);
            buf.push_str(&close);
        }
        return;
    }
    if let Some(kids) = &node.children {
        for k in kids {
            fold_parsed(k, out, buf);
        }
    }
}
