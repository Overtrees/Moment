//! Markdown 源段落解析（分类 / 块级解析 / 行内解析）：
//! 与原版 editor.md.js 等价的 marked 子集实现，原住 Web 应用
//! crate 的 blocks.rs，2026-11-26 下沉至 core 供 Web 与原生
//! （FFI）共用同一口径。纯文本处理、无运行时依赖；量测与
//! 缓存由调用方（Web 侧 blocks.rs）包装，本层不直调 diag。
//!
//! 模型口径：代码块/列表/Callout 在文档里都是
//! type=paragraph、children[0].text 存 Markdown 源码，渲染
//! 时经本层分类/解析成预览结构（MdBlock / InlineSeg 树）。

use serde::Serialize;

use crate::mathml::{has_math_syntax, scan_math_at, split_math, MathScan, MathSegment};

/// encodeURIComponent 等价的百分号编码。
pub fn url_encode(s: &str) -> String {
    let mut out = String::with_capacity(s.len() * 2);
    for &b in s.as_bytes() {
        let c = b as char;
        if c.is_ascii_alphanumeric() || "-_.!~*'()".contains(c) {
            out.push(c);
        } else {
            out.push_str(&format!("%{:02X}", b));
        }
    }
    out
}

/// hashtag 标签字符（标签文法单点）：字母数字（`char::
/// is_alphanumeric`，含 CJK 表意字）+ `_` + `-`。与 Web
/// list.rs 旧 scan_tags、原生 HashtagScan 逐字同口径——
/// 三处原各持一份手写扫描，2026-12-05 行内派生收敛线
/// （web-editor-text-run S1）收敛到本函数为唯一文法点，
/// list 侧与编辑面涂装一律经此派生，不再各写扫描。
fn is_tag_char(c: char) -> bool {
    c.is_alphanumeric() || c == '_' || c == '-' || ('\u{4e00}' <= c && c <= '\u{9fa5}')
}

/// 纯文本中的 #标签 跨度：返回字符下标对 [start, end)
/// （含 `#` 本体），按出现序。文法与卡面标签派生完全
/// 一致：`#` 出现在任意位置，其后连续 ≥1 个标签字符即
/// 成标签；孤立 `#`、`#` 后为空格/标点不成。编辑面胶囊
/// 涂装（inline_editor 派生）与卡面标签列（list.rs）共
/// 用本函数——正文与卡面同源派生、永不分叉。
pub fn tag_spans(plain: &str) -> Vec<(usize, usize)> {
    let chars: Vec<char> = plain.chars().collect();
    let mut out = Vec::new();
    let mut i = 0;
    while i < chars.len() {
        if chars[i] == '#' {
            let mut j = i + 1;
            while j < chars.len() && is_tag_char(chars[j]) {
                j += 1;
            }
            if j > i + 1 {
                out.push((i, j));
                i = j;
                continue;
            }
        }
        i += 1;
    }
    out
}

/// Markdown 源段落（原版模型实证，use-slash.js:518-545）：
/// 代码块/列表/Callout 在文档里都是 type=paragraph、children[0].text
/// 存 Markdown 源码，渲染时成 md-preview；点击回源码编辑。
/// 这里是与原版 editor.md.js 等价的分类器（只覆盖块级三类）。
#[derive(Clone, PartialEq)]
pub enum MdKind {
    /// 代码围栏/缩进代码：lang 为围栏 info 首词归一
    /// （normalize_code_lang 单源，缩进形恒 None），
    /// 升格/forge 收语言不丢（I2）。
    Code {
        lang: Option<String>,
        code: String,
    },
    /// 含合法 wiki 链接的普通段落（原版 looksLikeMarkdown 含
    /// [[…]] 模式，此类段落进 md 预览、链接成锚点可点）。
    Rich(String),
    Callout {
        style: &'static str,
        title: String,
        body: Vec<String>,
    },
    List {
        ordered: bool,
        items: Vec<String>,
    },
    /// 表格（GFM）：表头 / 对齐（0 左 1 中 2 右）/ 行
    Table {
        head: Vec<String>,
        align: Vec<u8>,
        rows: Vec<Vec<String>>,
    },
    /// 单行 md 标题段（# … ######）
    Heading {
        level: u8,
        text: String,
    },
    /// 引用块：全部行以 > 起（非 Callout），段落已分好
    Quote(Vec<String>),
    /// 分隔线段（--- / *** / ___）
    Divider,
}

/// Callout 细分类型的样式归一 + **标题 i18n 键**（P3-3）。
///
/// 键形 `md.callout.<type>`，15 个细分类型各一键，由渲染端
/// 查语言包（Web `i18n::t` / 原生 `Lang.t`，两者未命中均回
/// 落入参原文）。此前与 editor.md.js `CALLOUT_TITLE` 逐字移
/// 植成硬编码中文——五语界面下 Callout 标题穿帮（中文题头
/// 压在日/韩/英正文上），故改为键。调用方只在 `title` 带
/// `md.callout.` 前缀时查表：未知类型（[!FOO]）回退的是类型
/// 原文（C-21），不带前缀、直出，不会误查。
fn callout_style_title(raw: &str) -> (&'static str, Option<&'static str>) {
    // C-21：未知类型标题回退类型原文（rawType），故标题以
    // Option 返回——None 时调用方用原文（保留大小写）兜底；
    // 此前恒返回「笔记」，[!FOO] 的标题被吞。
    match raw {
        "note" => ("note", Some("md.callout.note")),
        "info" => ("note", Some("md.callout.info")),
        "todo" => ("note", Some("md.callout.todo")),
        "abstract" => ("note", Some("md.callout.abstract")),
        "quote" => ("note", Some("md.callout.quote")),
        "tip" => ("tip", Some("md.callout.tip")),
        "success" => ("tip", Some("md.callout.success")),
        "example" => ("tip", Some("md.callout.example")),
        "question" => ("warning", Some("md.callout.question")),
        "warning" => ("warning", Some("md.callout.warning")),
        "important" => ("important", Some("md.callout.important")),
        "failure" => ("important", Some("md.callout.failure")),
        "bug" => ("important", Some("md.callout.bug")),
        "caution" => ("caution", Some("md.callout.caution")),
        "danger" => ("caution", Some("md.callout.danger")),
        _ => ("note", None),
    }
}

/// 表格行拆分：去掉首尾的 | 后按 | 切分；\| 是转义竖线、
/// 不作分隔（marked 口径，预言机实测表头 `a \| b` 为一格），
/// 保留 `\|` 原样留待 parse_inlines 的反斜杠转义解成 '|'。
fn split_table_row(line: &str) -> Vec<String> {
    split_table_row_spans(line)
        .into_iter()
        .map(|(_, c)| c)
        .collect()
}

/// split_table_row 的跨度版：返回 (格首字符在原行中的字
/// 符偏移, 格文本) 序列，格文本与 split_table_row 同一扫
/// 描逐字同产（行先 trim、首尾 | 剥离、\| 不成界）。
fn split_table_row_spans(line: &str) -> Vec<(usize, String)> {
    let lead = line.chars().count()
        - line.trim_start().chars().count();
    let t = line.trim();
    let (t, off) = match t.strip_prefix('|') {
        Some(r) => (r, lead + 1),
        None => (t, lead),
    };
    let t = if t.ends_with('|') && !t.ends_with("\\|") {
        &t[..t.len() - 1]
    } else {
        t
    };
    let mut cells = Vec::new();
    let mut cur = String::new();
    let mut cell_start = off;
    let mut idx = 0usize;
    let mut it = t.chars();
    while let Some(c) = it.next() {
        if c == '\\' {
            cur.push(c);
            idx += 1;
            if let Some(nc) = it.next() {
                cur.push(nc);
                idx += 1;
            }
        } else if c == '|' {
            cells.push((cell_start, std::mem::take(&mut cur)));
            idx += 1;
            cell_start = off + idx;
        } else {
            cur.push(c);
            idx += 1;
        }
    }
    cells.push((cell_start, cur));
    cells
}


pub fn md_classify(text: &str) -> Option<MdKind> {
    let trimmed = text.trim_matches('\n');
    if trimmed.is_empty() {
        return None;
    }
    // R3 guard：单行纯 ``` 不转预览（原版失焦 guard 字面
    // 口径；无闭合围栏的孤 ``` 在 parse 侧会成空代码块，
    // 分类层先行挡下，与 C-23 空围栏 guard 同族）。
    if trimmed.trim() == "```" {
        return None;
    }
    let lines: Vec<&str> = trimmed.split('\n').collect();
    // 代码围栏：首行 ``` 或 ~~~ 起；闭合行同字符、长度 ≥ 开围栏，
    // 可缺省（未闭合按 marked 口径取到段尾）。原版分类见 M4。
    if lines.len() >= 2 {
        let f0 = lines[0].trim_start();
        let fc = if f0.starts_with("```") {
            Some('`')
        } else if f0.starts_with("~~~") {
            Some('~')
        } else {
            None
        };
        if let Some(fc) = fc {
            let open_len = f0.chars().take_while(|c| *c == fc).count();
            let mut close_idx: Option<usize> = None;
            for (k, l) in lines.iter().enumerate().skip(1) {
                let t = l.trim();
                if !t.is_empty() && t.len() >= open_len && t.chars().all(|c| c == fc) {
                    close_idx = Some(k);
                    break;
                }
            }
            // C-23 guard：空围栏不转预览（原版失焦 guard：
            // text 剥尽 ``` 后无内容即跳过，如 "```\n```"）。
            if fc == '`' && trimmed.replace("```", "").trim().is_empty() {
                return None;
            }
            let inner = match close_idx {
                Some(k) => lines[1..k].join("\n"),
                None => lines[1..].join("\n"),
            };
            let lang = crate::inline_atom::normalize_code_lang(Some(
                f0[open_len..].trim(),
            ));
            return Some(MdKind::Code { lang, code: inner });
        }
    }
    // C-23 失焦 guards（原版 md-blocks.js renderSingleParagraph
    // 的 guards 仅失焦路径；Rust 无状态渲染以分类层为等价
    // 单点）：引用正文（剥首行 ^>\s* 后全文）<2 字符不转
    // 预览；> [! 未以 \[!\w+\] 闭合不转预览。此前无等价物，
    // `> a` 这类极短引用失焦即被转成预览块。
    {
        let t = trimmed.trim_start();
        if t.starts_with('>') {
            let after_gt = t[1..].trim_start();
            if after_gt.starts_with("[!") {
                let valid = after_gt[2..]
                    .find(']')
                    .map(|e| {
                        let raw = &after_gt[2..2 + e];
                        !raw.is_empty()
                            && raw
                                .chars()
                                .all(|c| c.is_ascii_alphanumeric() || c == '_')
                    })
                    .unwrap_or(false);
                if !valid {
                    return None;
                }
            } else if after_gt.chars().count() < 2 {
                return None;
            }
        }
    }
    // Callout：首行 > [!TYPE] 可带折叠符 +/- 与自定义标题，
    // 其余行 > 前缀。折叠符不是标题（M5：原版 preprocessCallouts
    // 的正则 \[!(\w+)\]([+-]?)(?:[ \t]+title)? ）。
    if let Some(first) = lines.first() {
        let f = first.trim_start();
        if let Some(rest) = f.strip_prefix("> [!") {
            if let Some(end) = rest.find(']') {
                let raw_orig = &rest[..end];
                let raw = raw_orig.to_lowercase();
                let mut tail = &rest[end + 1..];
                if tail.starts_with('+') || tail.starts_with('-') {
                    tail = &tail[1..];
                }
                // R9：标题口径与 callout_header 单点对齐
                // ——尾巴须以空格/制表符起才作标题，无空
                // 格紧贴（如 > [!NOTE]标题）不算（parse
                // 侧同口径，此前 classify 独自 trim 认
                // 标题，两路呈现分叉）。
                let custom = if tail.starts_with(' ')
                    || tail.starts_with('\t')
                {
                    tail.trim().to_string()
                } else {
                    String::new()
                };
                let has_custom = !custom.is_empty();
                let (style, default_title) = callout_style_title(&raw);
                // C-21：未知类型标题回退类型原文（保留大小写）
                let title = if !custom.is_empty() {
                    custom
                } else if let Some(dt) = default_title {
                    dt.to_string()
                } else {
                    raw_orig.to_string()
                };
                // 完整骨架才转预览（286 全面审计）：
                // > [!NOTE] 无正文无标题不完整，
                // 恒普通文本不产空 callout 面。
                let has_body = lines[1..].iter().any(|l| {
                    let t = l.trim_start();
                    !t.strip_prefix('>')
                        .map(|r| r.trim())
                        .unwrap_or_else(|| t.trim())
                        .is_empty()
                });
                if !has_body && !has_custom {
                    return None;
                }
                let body: Vec<String> = lines[1..]
                    .iter()
                    .map(|l| {
                        let t = l.trim_start();
                        t.strip_prefix('>')
                            .map(|r| r.strip_prefix(' ').unwrap_or(r).to_string())
                            .unwrap_or_else(|| l.to_string())
                    })
                    .collect();
                return Some(MdKind::Callout { style, title, body });
            }
        }
    }
    // C-28 缩进代码块：全部非空行 ≥4 缩进（须在 List 分支
    // 之前——"    - x" 此前被 trim 后误判 List，marked 给
    // 代码块）。
    {
        let ne: Vec<&&str> = lines.iter().filter(|l| !l.trim().is_empty()).collect();
        if !ne.is_empty() && ne.iter().all(|l| is_code_indented(l)) {
            let text = lines
                .iter()
                .map(|l| dedent4(l))
                .collect::<Vec<_>>()
                .join("\n")
                .trim_end()
                .to_string();
            return Some(MdKind::Code {
                lang: None,
                code: text,
            });
        }
    }
    // 列表：全部非空行同为 - 或 N. 前缀
    let non_empty: Vec<&&str> = lines.iter().filter(|l| !l.trim().is_empty()).collect();
    if !non_empty.is_empty() {
        // 空体列表（"- " / "- [ ] "）不完整恒
        // 普通文本（286）；含任一非空项照常。
        if non_empty.iter().all(|l| l.trim_start().starts_with("- "))
            && non_empty.iter().any(|l| {
                let it = l.trim_start()[2..].trim();
                !it.is_empty()
                    && !matches!(it, "[ ]" | "[x]" | "[X]")
            })
        {
            return Some(MdKind::List {
                ordered: false,
                items: non_empty
                    .iter()
                    .map(|l| l.trim_start()[2..].to_string())
                    .collect(),
            });
        }
        let is_num = |l: &str| -> Option<String> {
            let t = l.trim_start();
            let dot = t.find(". ")?;
            if t[..dot].chars().all(|c| c.is_ascii_digit()) && dot > 0 {
                Some(t[dot + 2..].to_string())
            } else {
                None
            }
        };
        if non_empty.iter().all(|l| is_num(l).is_some())
            && non_empty
                .iter()
                .any(|l| !is_num(l).unwrap().trim().is_empty())
        {
            return Some(MdKind::List {
                ordered: true,
                items: non_empty.iter().map(|l| is_num(l).unwrap()).collect(),
            });
        }
    }
    // 分隔线：整段就是 ---（3 个以上）。*** / ___ 独占段在原版
    // 门控 looksLikeMarkdown 下不转换（M8），不归入此类。
    {
        let t = trimmed.trim();
        if t.len() >= 3 && t.chars().all(|c| c == '-') {
            return Some(MdKind::Divider);
        }
    }
    // 单行标题：# ~ ###### + 空格
    if lines.len() == 1 {
        let t = lines[0].trim_start();
        let hashes = t.chars().take_while(|c| *c == '#').count();
        // 空标题（"# "）不完整恒普通文本（286）。
        if (1..=6).contains(&hashes)
            && t[hashes..].starts_with(' ')
            && !t[hashes + 1..].trim().is_empty()
        {
            return Some(MdKind::Heading {
                level: hashes as u8,
                text: t[hashes + 1..].trim().to_string(),
            });
        }
    }
    // 表格：语法完整性即门控（2026-12-11 用户裁定
    // 裁定1取最优、自然衔接优先，取代原版
    // looksLikeMarkdown 行内信号门控）：表头含 |、
    // 分隔行每格严格 :?-+:?、表头与分隔行列数相等、
    // 表头至少一格非空——完整性判定单源
    // table_aligns（解析层同判据）。普通文本含 |
    // 而无对齐分隔行不误判；单元格无行内信号的纯
    // 表格照常渲染成表，不再裸源码。
    if lines.len() >= 2 {
        if let Some(align) = table_aligns(lines[0], lines[1]) {
            return Some(MdKind::Table {
                head: split_table_row(lines[0])
                    .iter()
                    .map(|c| c.trim().to_string())
                    .collect(),
                align,
                rows: lines[2..]
                    .iter()
                    .filter(|l| !l.trim().is_empty())
                    .map(|l| {
                        split_table_row(l)
                            .iter()
                            .map(|c| c.trim().to_string())
                            .collect()
                    })
                    .collect(),
            });
        }
    }
    // 引用块：全部非空行以 > 起（Callout 已先行处理）
    if !non_empty.is_empty()
        && non_empty.iter().all(|l| l.trim_start().starts_with('>'))
    {
        let mut paras: Vec<String> = Vec::new();
        let mut cur: Vec<String> = Vec::new();
        for l in &lines {
            let t = l.trim_start();
            let body = t
                .strip_prefix('>')
                .map(|r| r.strip_prefix(' ').unwrap_or(r))
                .unwrap_or("");
            if body.trim().is_empty() {
                if !cur.is_empty() {
                    paras.push(cur.join(" "));
                    cur = Vec::new();
                }
            } else {
                cur.push(body.trim().to_string());
            }
        }
        if !cur.is_empty() {
            paras.push(cur.join(" "));
        }
        if !paras.is_empty() {
            return Some(MdKind::Quote(paras));
        }
    }
    // 其余可转换段落（纯行内 md、混合结构、脚注、上下标等）：
    // 原版门控 looksLikeMarkdown 命中即转预览，归 Rich（M1/M3）。
    if looks_like_markdown(text) {
        return Some(MdKind::Rich(text.to_string()));
    }
    None
}

/// 原版 looksLikeMarkdown（editor.md.js:330-335）的手写等价：
/// 行首结构模式 + 全文行内模式任一命中即判定为 Markdown。
/// 数学公式门控（hasMathSyntax）由 core::mathml 提供（行为
/// 规格对齐原版：$$ 成对、$ 成对且内容过启发式）。
pub fn looks_like_markdown(text: &str) -> bool {
    let s = text.trim();
    if s.is_empty() {
        return false;
    }
    // 行首模式：(^|\n)#{1,6}\s / [-*+]\s / \d+\.\s / >\s / ---+ 整行
    for line in s.split('\n') {
        let lc: Vec<char> = line.chars().collect();
        let mut h = 0;
        while h < lc.len() && lc[h] == '#' {
            h += 1;
        }
        // 行首骨架须带正文才算信号（286 完整
        // 骨架才触发样式）：空体骨架行不完整，
        // 不翻 rich 预览、恒普通文本。
        let body_nonempty = |from: usize| {
            lc[from..].iter().any(|c| !c.is_whitespace())
        };
        if (1..=6).contains(&h)
            && h < lc.len()
            && lc[h].is_whitespace()
            && body_nonempty(h)
        {
            return true;
        }
        if lc.len() >= 2
            && matches!(lc[0], '-' | '*' | '+')
            && lc[1].is_whitespace()
            && body_nonempty(1)
            && line.trim() != "- [ ]"
            && line.trim() != "- [x]"
            && line.trim() != "- [X]"
        {
            return true;
        }
        let mut d = 0;
        while d < lc.len() && lc[d].is_ascii_digit() {
            d += 1;
        }
        if d >= 1
            && d + 1 < lc.len()
            && lc[d] == '.'
            && lc[d + 1].is_whitespace()
            && body_nonempty(d + 1)
        {
            return true;
        }
        if lc.len() >= 2
            && lc[0] == '>'
            && lc[1].is_whitespace()
            && body_nonempty(1)
        {
            return true;
        }
        if line.len() >= 3 && line.chars().all(|c| c == '-') {
            return true;
        }
    }
    // 完整表格（表头+对齐分隔行，table_aligns 单
    // 源判定）本身即 Markdown 信号：混排段（前/后
    // 文夹纯表格）经 Rich 通道进解析层渲染成表，
    // 与纯表格段同口径（2026-12-11 裁定1）。
    {
        let ls: Vec<&str> = s.split('\n').collect();
        for w in ls.windows(2) {
            if table_aligns(w[0], w[1]).is_some() {
                return true;
            }
        }
    }
    let chars: Vec<char> = s.chars().collect();
    let n = chars.len();
    // 行内代码须成对带内容才算信号（286 完整
    // 骨架才触发样式）：孤反引号/空 `` 不完整
    // 恒普通文本，不翻 rich 预览。
    {
        let mut i = 0;
        while i < n {
            if chars[i] == '`' {
                let mut j = i + 1;
                while j < n && chars[j] != '`' && chars[j] != '\n' {
                    j += 1;
                }
                if j < n && chars[j] == '`' && j > i + 1 {
                    return true;
                }
                i = j;
            }
            i += 1;
        }
    }
    let span = |open: &[char], close: &[char], forbid: &[char]| -> bool {
        scan_span(&chars, 0, open, close, forbid).is_some()
    };
    // \*\*[^*]+\*\* / __[^_]+__ / ~~[^~]+~~ / ==[^=]+==
    if span(&['*', '*'], &['*', '*'], &['*']) {
        return true;
    }
    if span(&['_', '_'], &['_', '_'], &['_']) {
        return true;
    }
    if span(&['~', '~'], &['~', '~'], &['~', '\n']) {
        return true;
    }
    if span(&['=', '='], &['=', '='], &['=', '\n']) {
        return true;
    }
    // \[[^\]]+\]\] 与 \[\^[^\]]+\]
    if span(&['[', '['], &[']', ']'], &[']']) {
        return true;
    }
    if span(&['[', '^'], &[']'], &[']']) {
        return true;
    }
    // \^\([^\n]+\)\^ / ~\([^\n]+\)~
    if span(&['^', '('], &[')', '^'], &['(', ')', '\n']) {
        return true;
    }
    if span(&['~', '('], &[')', '~'], &['(', ')', '\n']) {
        return true;
    }
    // !\[[^\]]*\]\([^)]+\) 与 \[[^\]]+\]\([^)]+\)
    if find_md_link(&chars, true).is_some() || find_md_link(&chars, false).is_some() {
        return true;
    }
    // (^|[^*])\*[^*\n]+\*($|[^*])
    {
        let mut i = 0;
        while i < n {
            if chars[i] == '*' && (i == 0 || chars[i - 1] != '*') {
                let mut j = i + 1;
                while j < n && chars[j] != '*' && chars[j] != '\n' {
                    j += 1;
                }
                if j < n && chars[j] == '*' && j > i + 1 && (j + 1 >= n || chars[j + 1] != '*') {
                    return true;
                }
            }
            i += 1;
        }
    }
    // \^[A-Za-z0-9][A-Za-z0-9,+-]*\^
    {
        let mut i = 0;
        while i + 1 < n {
            if chars[i] == '^' && is_sup_char(chars[i + 1], true) {
                let mut j = i + 1;
                while j < n && is_sup_char(chars[j], false) {
                    j += 1;
                }
                if j < n && chars[j] == '^' && j > i + 1 {
                    return true;
                }
            }
            i += 1;
        }
    }
    // (^|[^~])~[A-Za-z0-9][A-Za-z0-9,+-]*~(?!~)
    {
        let mut i = 0;
        while i + 1 < n {
            if chars[i] == '~'
                && (i == 0 || chars[i - 1] != '~')
                && is_sup_char(chars[i + 1], true)
            {
                let mut j = i + 1;
                while j < n && is_sup_char(chars[j], false) {
                    j += 1;
                }
                if j < n && chars[j] == '~' && j > i + 1 && (j + 1 >= n || chars[j + 1] != '~')
                {
                    return true;
                }
            }
            i += 1;
        }
    }
    // 数学公式门控（hasMathSyntax 等价，core::mathml）。
    has_math_syntax(s)
}

/// 上下标裸形字符集 [A-Za-z0-9,+-]；first=true 时只许字母数字起手。
fn is_sup_char(c: char, first: bool) -> bool {
    if c.is_ascii_alphanumeric() {
        true
    } else {
        !first && matches!(c, ',' | '+' | '-')
    }
}

/// 在 chars[from..] 中找 open…close 跨度：open 后至少一个不含
/// forbid 的字符再接 close。命中返回 (内容, close 之后下标)。
fn scan_span(
    chars: &[char],
    from: usize,
    open: &[char],
    close: &[char],
    forbid: &[char],
) -> Option<(String, usize)> {
    let n = chars.len();
    let mut i = from;
    while i + open.len() <= n {
        if chars[i..i + open.len()] == *open {
            let start = i + open.len();
            let mut j = start;
            loop {
                if j + close.len() <= n && chars[j..j + close.len()] == *close {
                    if j > start {
                        return Some((chars[start..j].iter().collect(), j + close.len()));
                    }
                    break;
                }
                if j >= n || forbid.contains(&chars[j]) {
                    break;
                }
                j += 1;
            }
        }
        i += 1;
    }
    None
}

/// 找 [text](href)（image=true 时找 ![alt](href)）的第一处命中，
/// 返回 (文本字符, href, 结束下标)。
fn find_md_link(chars: &[char], image: bool) -> Option<(Vec<char>, String, usize)> {
    let n = chars.len();
    let mut i = 0;
    while i < n {
        let open = if image {
            if chars[i] == '!' && i + 1 < n && chars[i + 1] == '[' {
                Some(i + 1)
            } else {
                None
            }
        } else if chars[i] == '[' {
            Some(i)
        } else {
            None
        };
        if let Some(o) = open {
            if let Some(res) = parse_md_link_at(chars, o) {
                if image || !res.0.is_empty() {
                    return Some(res);
                }
            }
        }
        i += 1;
    }
    None
}

/// 在 chars[start]=='[' 处解析 [text](href)：text 取首个 ']'，
/// 其后须紧跟 '('，href 取首个 ')'（空格后的 "title" 部分丢弃）。
fn parse_md_link_at(
    chars: &[char],
    start: usize,
) -> Option<(Vec<char>, String, usize)> {
    let n = chars.len();
    let mut close = start + 1;
    while close < n {
        if chars[close] == '\\' && close + 1 < n {
            // 转义对整体跳过：`\]` 是字面右方括号，不作收口
            //（CommonMark 口径；此前 alt 含 `\]` 的图片整条
            // 解析失败、退化成裸文本）。
            close += 2;
            continue;
        }
        if chars[close] == ']' {
            break;
        }
        close += 1;
    }
    if close >= n {
        return None;
    }
    if close + 1 >= n || chars[close + 1] != '(' {
        return None;
    }
    // 目的地括号配平（CommonMark/marked 口径）：`(` 加深、
    // `)` 减深，深度 0 的 `)` 才是收口。此前取首个 `)`，
    // `[x](https://a.com/p_(1))` 在 `(1)` 的 `)` 处提前
    // 关闭、尾部多出一个 `)` 字面。
    let mut end = close + 2;
    let mut depth = 0usize;
    while end < n {
        if chars[end] == '\\' && end + 1 < n {
            end += 2;
            continue;
        }
        match chars[end] {
            '(' => depth += 1,
            ')' => {
                if depth == 0 {
                    break;
                }
                depth -= 1;
            }
            _ => {}
        }
        end += 1;
    }
    if end >= n {
        return None;
    }
    let raw_href: String = chars[close + 2..end].iter().collect();
    // R5：角括号 href（marked 支持）——<...> 内可含空
    // 格，整体作 href；普通形仍取首个空白前段（余下是
    // title，现口径丢弃）。
    let t = raw_href.trim();
    let href = if let Some(rest) = t.strip_prefix('<') {
        rest.split('>').next().unwrap_or("").to_string()
    } else {
        t.split_whitespace()
            .next()
            .unwrap_or("")
            .to_string()
    };
    if href.is_empty() {
        return None;
    }
    Some((chars[start + 1..close].to_vec(), href, end + 1))
}

/// GFM 裸链接 autolink 扫描（chars[i] 为 ASCII 字母数字）：
/// 命中返回 (显示文本, href, 结束下标)。口径（marked gfm +
/// 双边预言机实测）：
/// - http:// / https:// / ftp://（大小写不敏感）与 www. 开头
///   （www. 的主机段须再含一个 '.'；href 补 http://）；
/// - URL 吞到空白或 '<' 为止，尾部标点（?!.,:*_~'）与不配平
///   的 ')' / ']' 剥除；
/// - 邮箱 local@domain.tld（TLD ≥1 位纯字母；a@b 无点不算，
///   a@b.c 算——预言机实测）→ mailto:；
/// - 起点前一字符为 ASCII 字母数字或 '.'/'/'/'@'/'_' 时不
///   触发（词中/路径中不算新链接起点）；CJK 前字不挡（原版
///   marked 在 CJK 后照样起链接、且把后续 CJK 吞进 URL，
///   本实现吞入规则与之相同，仅 href 不做百分号编码）。
fn scan_autolink(chars: &[char], i: usize) -> Option<(String, String, usize)> {
    let n = chars.len();
    if i > 0 {
        let p = chars[i - 1];
        if p.is_ascii_alphanumeric() || matches!(p, '.' | '/' | '@' | '_') {
            return None;
        }
    }
    let rest: String = chars[i..].iter().collect();
    let lower = rest.to_ascii_lowercase();
    // URL 形
    let (prefix_len, is_www) = if lower.starts_with("https://") {
        (8, false)
    } else if lower.starts_with("http://") {
        (7, false)
    } else if lower.starts_with("ftp://") {
        (6, false)
    } else if lower.starts_with("www.") {
        (4, true)
    } else {
        (0, false)
    };
    if prefix_len > 0 {
        let mut j = i;
        while j < n && !chars[j].is_whitespace() && chars[j] != '<' {
            j += 1;
        }
        let mut end = j;
        // 尾部标点与不配平括号剥除（GFM 口径）
        loop {
            if end <= i + prefix_len {
                break;
            }
            let last = chars[end - 1];
            if matches!(last, '?' | '!' | '.' | ',' | ':' | '*' | '_' | '~' | '\'') {
                end -= 1;
                continue;
            }
            if last == ')' || last == ']' {
                let (open, close) = if last == ')' { ('(', ')') } else { ('[', ']') };
                let opens = chars[i..end].iter().filter(|c| **c == open).count();
                let closes = chars[i..end].iter().filter(|c| **c == close).count();
                if closes > opens {
                    end -= 1;
                    continue;
                }
            }
            break;
        }
        if end <= i + prefix_len {
            return None;
        }
        if is_www {
            // 主机段（首个 '/' 前）除 www. 外须再含一个 '.'
            let host: String = chars[i + 4..end]
                .iter()
                .take_while(|c| **c != '/')
                .collect();
            if !host.contains('.') {
                return None;
            }
        }
        let label: String = chars[i..end].iter().collect();
        let href = if is_www {
            format!("http://{label}")
        } else {
            label.clone()
        };
        return Some((label, href, end));
    }
    // 邮箱形：local@domain.tld
    let mut j = i;
    while j < n
        && (chars[j].is_ascii_alphanumeric() || matches!(chars[j], '.' | '_' | '%' | '+' | '-'))
    {
        j += 1;
    }
    if j == i || j >= n || chars[j] != '@' {
        return None;
    }
    let mut k = j + 1;
    while k < n
        && (chars[k].is_ascii_alphanumeric() || matches!(chars[k], '.' | '-'))
    {
        k += 1;
    }
    let mut end = k;
    while end > j + 1 && matches!(chars[end - 1], '.' | '-') {
        end -= 1;
    }
    let domain: String = chars[j + 1..end].iter().collect();
    let dot = domain.rfind('.')?;
    let tld = &domain[dot + 1..];
    if dot == 0 || tld.is_empty() || !tld.chars().all(|c| c.is_ascii_alphabetic()) {
        return None;
    }
    let label: String = chars[i..end].iter().collect();
    Some((label.clone(), format!("mailto:{label}"), end))
}

/// `==` 开定界符是否可作高亮（P3-4）。
///
/// 两条约束：
/// 1. **内容紧贴**：开定界符后紧跟空白或行尾，不成高亮
///    （通行 mark 扩展 / Obsidian 口径）。`a == b == c` 因此
///    整句回落字面——此前把 ` b ` 高亮、`==` 两对凭空消失。
/// 2. **比较运算保护**：`==` 两侧都是 ASCII 操作数（标识
///    符 / 数字 / 右括号）时判二元比较符（`1==2==3`、
///    `x==y`），即使两侧紧贴也不作高亮定界符。
///
/// 闭合侧同样要求紧贴（无尾随空白），见调用点。
/// `~~` 无双义（无语言以 `~~` 作二元比较），故只对 `==`
/// 加此约束。
fn eq_open_ok(chars: &[char], i: usize) -> bool {
    match chars.get(i + 2).copied() {
        None => return false,
        Some(c) if c.is_whitespace() => return false,
        _ => {}
    }
    let operand = |c: char| {
        c.is_ascii_alphanumeric() || matches!(c, ')' | ']' | '}' | '"' | '\'')
    };
    let left = i.checked_sub(1).and_then(|k| chars.get(k)).copied();
    let right = chars.get(i + 2).copied();
    !(left.is_some_and(operand) && right.is_some_and(operand))
}

/// 高亮跨度闭合侧校验：内容末尾不可为空白（与开侧紧贴同规）。
/// `end` 是跨度末尾（闭定界符之后一字符），闭定界符占
/// `end - 2..end`，其前一字符即内容末字。
fn eq_close_tight(chars: &[char], end: usize) -> bool {
    end >= 3 && !chars[end - 3].is_whitespace()
}

/// scan_span 的锚定版：open 必须恰在 from 处（行内解析用，
/// 避免本处不成跨度时误吞后文的同类跨度）。
fn scan_span_at(
    chars: &[char],
    from: usize,
    open: &[char],
    close: &[char],
    forbid: &[char],
) -> Option<(String, usize)> {
    let n = chars.len();
    if from + open.len() > n || chars[from..from + open.len()] != *open {
        return None;
    }
    let start = from + open.len();
    let mut j = start;
    loop {
        if j + close.len() <= n && chars[j..j + close.len()] == *close {
            if j > start {
                return Some((chars[start..j].iter().collect(), j + close.len()));
            }
            return None;
        }
        if j >= n || forbid.contains(&chars[j]) {
            return None;
        }
        j += 1;
    }
}

// ===== 行内 Markdown 解析（marked 子集 + 此刻扩展语法） =====
//
// 优先级按原版管线：代码段先保护（protectCodeSegments），
// 扩展语法（~~/==/上下标/wiki/脚注）在 marked 之前 stash，
// 其内容不再二次解析；**/__ 粗体、*/_ 斜体、链接文本递归解析。

#[derive(Clone, PartialEq, Serialize)]
pub enum InlineSeg {
    Text(String),
    Code(String),
    Strong(Vec<InlineSeg>),
    Em(Vec<InlineSeg>),
    /// 原始 HTML <u> 下划线（C-28）：md 语法无对应定界符，
    /// 仅 HTML 通道产生，子段递归解析（marked 口径）。
    Underline(Vec<InlineSeg>),
    /// ~~删除~~：原版 stash 直出 HTML，内容不解析
    Del(String),
    /// ==高亮==：同上
    Highlight(String),
    Sup(String),
    Sub(String),
    Link {
        href: String,
        children: Vec<InlineSeg>,
    },
    Image {
        src: String,
        alt: String,
    },
    Wiki {
        target: String,
        label: String,
    },
    FootRef {
        id: String,
        ref_id: String,
        number: usize,
    },
    /// 行内原子（core::inline_atom 全集）：MD 扩展语
    /// 法 `[[moment-<slug>:…]]` 的解析形。kind 为存储
    /// 型名（quote/callout/codeBlock/heading/todo/
    /// bulleted-list/numbered-list/mathBlock/divider/
    /// image/imageTextRow/gallery/formula，及列表结
    /// 构子型 list-item），callout_type 仅 callout 在
    /// 位（已白名单归一），attrs 为三期型头 JSON 对象
    /// （节点字段面：attrs/url/caption 等；quote 恒空对
    /// 象、codeBlock 带语言时为 {"attrs":{"lang":…}} 头
    /// 形），children 为内文行内段；字面型
    /// （codeBlock/mathBlock/formula）内文是字面量，
    /// children 恒单个 Text 段（不作 MD 解析）；列表
    /// 型 children 为 list-item 原子段列。
    /// 序列化形 `{"Atom":{kind,callout_type,attrs,
    /// children}}`（serde 外部标签同族），双端预览据
    /// 此出原子面。
    Atom {
        kind: String,
        callout_type: Option<String>,
        attrs: serde_json::Value,
        children: Vec<InlineSeg>,
    },
    /// 数学公式（$…$ / $$…$$）：预览层经 core::mathml 渲染
    /// MathML；渲染硬错误时回退红色原码（.math-source）。
    Math {
        tex: String,
        display: bool,
        /// 源区间（字符偏移、半开 [start, end)，含双侧定
        /// 界符）：相对 parse_md_document 输入全文——抽取
        /// 层行映射、引用/标注/列表子块与脚注体的行基址
        /// 均已折算回全文坐标，全树同口径。源文本在
        /// [start, end) 处逐字等于定界符 + tex + 定界符，
        /// 供呈现层点按公式时把光标精确落回 TeX 区间
        /// （开定界符长 = display ? 2 : 1）。
        start: usize,
        end: usize,
    },
    Break,
}

/// 脚注定义（原版 preprocessFootnotes 的逐段等价实现）。
struct FootnoteDef {
    label: String,
    body: String,
    original: String,
    id: String,
    number: usize,
    /// body 各行首字符在原文全文中的字符偏移（与 body
    /// 按 '\n' 切分的行序对齐）：body 递归解析时作行基
    /// 址，Math 源区间得以折算回全文坐标（抽取层在组
    /// 装 body 时按源行后缀差逐行记账，trim 后按行映射
    /// 校正）。
    body_line_bases: Vec<usize>,
}

/// 行内解析上下文：脚注定义表 + 引用计数（编号按定义顺序，
/// 与原版 order.indexOf 口径一致）。
struct InlineCtx {
    /// 小写 label → 定义下标
    def_map: std::collections::HashMap<String, usize>,
    defs: Vec<FootnoteDef>,
    /// 定义下标 → 已出现的 ref id 列表（文档顺序）
    ref_ids: std::collections::HashMap<usize, Vec<String>>,
    counts: std::collections::HashMap<usize, usize>,
    /// 正在解析链接文本：其内不再触发裸链接 autolink
    /// （marked 不在链接文本内再套链接）。
    in_link: bool,
    /// C-28 引用式链接定义：归一 label（小写、内部空白折叠）
    /// → href，由 parse_md_document 在块解析前装填。
    link_defs: std::collections::HashMap<String, String>,
    /// 本文档已解析的引用式链接数 / 原始 HTML 标签数（Diag）
    ref_links_used: usize,
    html_tags_used: usize,
}

impl InlineCtx {
    fn empty() -> Self {
        InlineCtx {
            def_map: std::collections::HashMap::new(),
            defs: Vec::new(),
            ref_ids: std::collections::HashMap::new(),
            counts: std::collections::HashMap::new(),
            in_link: false,
            link_defs: std::collections::HashMap::new(),
            ref_links_used: 0,
            html_tags_used: 0,
        }
    }
    fn foot_ref(&mut self, label: &str) -> Option<InlineSeg> {
        let idx = *self.def_map.get(&label.to_lowercase())?;
        let def = &self.defs[idx];
        let (id, number) = (def.id.clone(), def.number);
        let c = {
            let e = self.counts.entry(idx).or_insert(0);
            *e += 1;
            *e
        };
        let ref_id = format!("{id}-ref-{c}");
        self.ref_ids.entry(idx).or_default().push(ref_id.clone());
        Some(InlineSeg::FootRef {
            id,
            ref_id,
            number,
        })
    }
}

/// encodeURIComponent 后 %→_、再把 [^A-Za-z0-9_-] 换 _（原版 footnoteId）。
fn footnote_id(label: &str) -> String {
    let enc = url_encode(label.trim());
    let mut out = String::from("fn-");
    for c in enc.chars() {
        if c == '%' {
            out.push('_');
        } else if c.is_ascii_alphanumeric() || c == '-' || c == '_' {
            out.push(c);
        } else {
            out.push('_');
        }
    }
    out
}

/// 抽出脚注定义行（含缩进续行），返回 (剩余文本, 定义表)。
/// 定义顺序即编号顺序；重复 label 只取首个（原版口径）。
/// 引用行剥前缀（`> [^1]: x` / `>[^1]: x` → 余下）；
/// 非引用行返回 None。R4：定义抽取的引用变体入口
/// ——原版 preprocess 是全文级，写在引用内的脚注/链
/// 接定义同样生效、脚注区仍归文末。
fn unquote_line(line: &str) -> Option<&str> {
    let t = line.trim_start_matches(' ');
    let r = t.strip_prefix('>')?;
    Some(r.strip_prefix(' ').unwrap_or(r))
}

/// 脚注定义体组装：chunks 以 '\n' 拼接后整体 trim，返回
/// (trim 后文本, 各行行首的全文字符偏移)。chunks[k] 恒
/// 为其源行的后缀（定界/缩进剥离后），chunk_bases[k] 为
/// 其首字符在全文中的字符偏移；trim 去掉的前导空白按拼
/// 接坐标落回对应 chunk 行校正，行基址与 trim 后行序对齐。
fn assemble_def_body(
    chunks: &[String],
    chunk_bases: &[usize],
) -> (String, Vec<usize>) {
    let joined = chunks.join("\n");
    let body = joined.trim().to_string();
    let mut unit_starts: Vec<usize> = Vec::new();
    let mut acc = 0usize;
    for c in chunks {
        unit_starts.push(acc);
        acc += c.chars().count() + 1;
    }
    let front = joined.chars().count()
        - joined.trim_start().chars().count();
    let mut bases = Vec::new();
    let mut off = front;
    for line in body.split('\n') {
        let mut k = 0;
        for (idx, u) in unit_starts.iter().enumerate() {
            if *u <= off {
                k = idx;
            } else {
                break;
            }
        }
        bases.push(chunk_bases[k] + (off - unit_starts[k]));
        off += line.chars().count() + 1;
    }
    (body, bases)
}

/// 抽取脚注定义，返回 (剩余文本, 定义表, 剩余行 → 原文
/// 行下标映射)：剩余行恒为原文行的逐字切片，行映射供块
/// 解析把行基址折算回全文坐标（Math 源区间口径）。
fn extract_footnotes(
    text: &str,
) -> (String, Vec<FootnoteDef>, Vec<usize>) {
    fn def_line(line: &str) -> Option<(String, String)> {
        let b = line.as_bytes();
        let mut i = 0;
        while i < b.len() && b[i] == b' ' && i < 3 {
            i += 1;
        }
        let rest = &line[i..];
        let rest = rest.strip_prefix("[^")?;
        let close = rest.find("]:")?;
        let label = &rest[..close];
        if label.is_empty() || label.chars().any(|c| c.is_whitespace() || c == ']') {
            return None;
        }
        let body = rest[close + 2..].trim_start_matches([' ', '\t']);
        Some((label.to_string(), body.to_string()))
    }
    fn continuation(line: &str) -> Option<String> {
        if let Some(r) = line.strip_prefix('\t') {
            return Some(r.to_string());
        }
        let spaces = line.chars().take_while(|c| *c == ' ').count();
        if spaces >= 2 {
            return Some(line[spaces..].to_string());
        }
        None
    }
    let lines: Vec<&str> = text.split('\n').collect();
    // 各行行首在全文中的字符偏移（行基址账）。
    let mut line_starts: Vec<usize> = Vec::with_capacity(lines.len());
    {
        let mut acc = 0usize;
        for l in &lines {
            line_starts.push(acc);
            acc += l.chars().count() + 1;
        }
    }
    let mut kept: Vec<&str> = Vec::new();
    let mut kept_map: Vec<usize> = Vec::new();
    let mut defs: Vec<FootnoteDef> = Vec::new();
    let mut seen: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut fence: Option<(char, usize)> = None;
    // R4：引用内围栏状态（与顶层围栏分开跟踪）。
    let mut qfence: Option<(char, usize)> = None;
    let mut i = 0;
    while i < lines.len() {
        // 围栏内的定义形行是代码内容，不抽（原版先
        // stash 围栏同口径；审计 D-R2）。
        if let Some((fc, flen)) = fence {
            kept.push(lines[i]);
            kept_map.push(i);
            if fence_close(lines[i], fc, flen) {
                fence = None;
            }
            i += 1;
            continue;
        }
        if let Some((fc, flen, _)) = fence_start(lines[i]) {
            fence = Some((fc, flen));
            kept.push(lines[i]);
            kept_map.push(i);
            i += 1;
            continue;
        }
        // R4：引用变体——剥 > 前缀后命中定义形的同样
        // 抽取（引用内围栏由 qfence 挡：unquote 后命中
        // 围栏起止的行只维护状态不抽）。
        let plain = def_line(lines[i]);
        let in_quote = plain.is_none();
        let hit = match plain {
            Some(h) => Some(h),
            None => {
                let u = unquote_line(lines[i]);
                match u {
                    Some(u) if qfence.is_none()
                        && fence_start(u).is_none() =>
                    {
                        def_line(u)
                    }
                    _ => None,
                }
            }
        };
        if in_quote {
            if let Some(u) = unquote_line(lines[i]) {
                if let Some((fc, flen)) = qfence {
                    if fence_close(u, fc, flen) {
                        qfence = None;
                    }
                } else if let Some((fc, flen, _)) =
                    fence_start(u)
                {
                    qfence = Some((fc, flen));
                }
            }
        }
        if let Some((label, first)) = hit {
            // body 各 chunk 恒为其源行的后缀：首字符的
            // 全文偏移 = 行首 +（行长 − chunk 长）。
            let mut chunk_bases = vec![
                line_starts[i]
                    + (lines[i].chars().count()
                        - first.chars().count()),
            ];
            let mut body = vec![first];
            let mut original = vec![lines[i].to_string()];
            let mut j = i + 1;
            while j < lines.len() {
                let c = if in_quote {
                    unquote_line(lines[j])
                        .and_then(continuation)
                } else {
                    continuation(lines[j])
                };
                match c {
                    Some(c) => {
                        chunk_bases.push(
                            line_starts[j]
                                + (lines[j].chars().count()
                                    - c.chars().count()),
                        );
                        body.push(c);
                        original.push(lines[j].to_string());
                        j += 1;
                    }
                    None => break,
                }
            }
            if seen.insert(label.to_lowercase()) {
                let number = defs.len() + 1;
                let (body_text, body_line_bases) =
                    assemble_def_body(&body, &chunk_bases);
                defs.push(FootnoteDef {
                    id: footnote_id(&label),
                    label,
                    body: body_text,
                    original: original.join("\n"),
                    number,
                    body_line_bases,
                });
            }
            i = j;
        } else {
            kept.push(lines[i]);
            kept_map.push(i);
            i += 1;
        }
    }
    (kept.join("\n"), defs, kept_map)
}

/// 引用 label 归一（marked 口径）：内部空白折叠为单空格、
/// 去首尾空白、转小写。
fn normalize_ref_label(label: &str) -> String {
    label.split_whitespace().collect::<Vec<_>>().join(" ").to_lowercase()
}

/// C-28：抽出链接引用定义行 `[label]: href "title"`（marked
/// 词法层吞行、正文不渲染），返回 (剩余文本, 定义表, 剩余
/// 行 → 输入行下标映射)（行映射用途同 extract_footnotes）。
/// href 可用 <> 包裹，其后标题部分丢弃；同 label 只取首个
/// 定义。围栏内的定义形行不抽（与脚注抽取同口径，D-R2）。
fn extract_link_defs(
    text: &str,
) -> (String, Vec<(String, String)>, Vec<usize>) {
    fn def_line(line: &str) -> Option<(String, String)> {
        let bytes = line.as_bytes();
        let mut i = 0;
        while i < bytes.len() && i < 3 && bytes[i] == b' ' {
            i += 1;
        }
        let rest = line[i..].strip_prefix('[')?;
        // 脚注定义已先行抽走，此处防御性排除
        if rest.starts_with('^') {
            return None;
        }
        let close = rest.find("]:")?;
        let label_raw = &rest[..close];
        if label_raw.is_empty() {
            return None;
        }
        let after = rest[close + 2..].trim_start();
        if after.is_empty() {
            return None;
        }
        let href = if let Some(h) = after.strip_prefix('<') {
            let e = h.find('>')?;
            h[..e].to_string()
        } else {
            after.split_whitespace().next()?.to_string()
        };
        if href.is_empty() {
            return None;
        }
        Some((normalize_ref_label(label_raw), href))
    }
    let lines: Vec<&str> = text.split('\n').collect();
    let mut kept: Vec<&str> = Vec::new();
    let mut kept_map: Vec<usize> = Vec::new();
    let mut defs: Vec<(String, String)> = Vec::new();
    let mut fence: Option<(char, usize)> = None;
    let mut qfence: Option<(char, usize)> = None;
    for (li, line) in lines.iter().enumerate() {
        let line = *line;
        if let Some((fc, flen)) = fence {
            kept.push(line);
            kept_map.push(li);
            if fence_close(line, fc, flen) {
                fence = None;
            }
            continue;
        }
        if let Some((fc, flen, _)) = fence_start(line) {
            fence = Some((fc, flen));
            kept.push(line);
            kept_map.push(li);
            continue;
        }
        // R4：引用变体同脚注路径（qfence 挡引用内围栏）。
        let hit = match def_line(line) {
            Some(h) => Some(h),
            None => {
                let u = unquote_line(line);
                if let Some(u) = u {
                    if let Some((fc, flen)) = qfence {
                        if fence_close(u, fc, flen) {
                            qfence = None;
                        }
                    } else if let Some((fc, flen, _)) =
                        fence_start(u)
                    {
                        qfence = Some((fc, flen));
                    }
                }
                match u {
                    Some(u) if qfence.is_none()
                        && fence_start(u).is_none() =>
                    {
                        def_line(u)
                    }
                    _ => None,
                }
            }
        };
        match hit {
            Some((label, href)) => {
                if !defs.iter().any(|(l, _)| *l == label) {
                    defs.push((label, href));
                }
            }
            None => {
                kept.push(line);
                kept_map.push(li);
            }
        }
    }
    (kept.join("\n"), defs, kept_map)
}

/// C-28 引用式链接/图片解析：chars[start]=='[' 处依次试
/// 全引用 [text][label]、折叠引用 [text][]、快捷引用
/// [label]。命中 ctx.link_defs 才消费；未命中返回 None
/// （调用方按字面处理）。返回 (文本字符, href, 结束下标)。
fn parse_ref_link_at(
    chars: &[char],
    start: usize,
    ctx: &InlineCtx,
) -> Option<(Vec<char>, String, usize)> {
    let n = chars.len();
    if start >= n || chars[start] != '[' {
        return None;
    }
    let mut j = start + 1;
    while j < n && chars[j] != ']' {
        j += 1;
    }
    if j >= n || j == start + 1 {
        return None;
    }
    let text: Vec<char> = chars[start + 1..j].to_vec();
    if j + 1 < n && chars[j + 1] == '[' {
        let mut k = j + 2;
        while k < n && chars[k] != ']' {
            k += 1;
        }
        if k >= n {
            return None;
        }
        let label_raw: String = if k == j + 2 {
            text.iter().collect()
        } else {
            chars[j + 2..k].iter().collect()
        };
        let href = ctx.link_defs.get(&normalize_ref_label(&label_raw))?;
        return Some((text, href.clone(), k + 1));
    }
    // 快捷引用：其后紧跟 ( 时归行内链接形态，不半消费
    if j + 1 < n && chars[j + 1] == '(' {
        return None;
    }
    let label_raw: String = text.iter().collect();
    let href = ctx.link_defs.get(&normalize_ref_label(&label_raw))?;
    Some((text, href.clone(), j + 1))
}

/// 行内解析入口：text 为段落/单元格/列表项的原始行内文本。
/// 返回段的 Math 源区间为 text 内的字符偏移（单元坐标），
/// 块解析调用点经 remap_seg_ranges 按单元行映射折算回全文
/// 坐标（见 InlineSeg::Math 源区间口径）。
fn parse_inlines(text: &str, ctx: &mut InlineCtx) -> Vec<InlineSeg> {
    let chars: Vec<char> = text.chars().collect();
    parse_inline_chars(&chars, 0, ctx)
}

/// Math 源区间折算（单元坐标 → 全文坐标）：line_map 为
/// (单元内行首偏移, 全文行首偏移) 序列（按单元行序）；
/// 任一偏移按其所属单元行平移（多行公式双端点各自按所
/// 在行折算，逐行前缀剥离量不同仍精确）。递归子段
/// （粗/斜/下划线/链接文本）同折。
fn remap_seg_ranges(
    segs: &mut [InlineSeg],
    line_map: &[(usize, usize)],
) {
    fn map_off(line_map: &[(usize, usize)], off: usize) -> usize {
        let mut k = 0;
        for (idx, (u, _)) in line_map.iter().enumerate() {
            if *u <= off {
                k = idx;
            } else {
                break;
            }
        }
        line_map[k].1 + (off - line_map[k].0)
    }
    for s in segs.iter_mut() {
        match s {
            InlineSeg::Math { start, end, .. } => {
                *start = map_off(line_map, *start);
                *end = map_off(line_map, *end);
            }
            InlineSeg::Strong(v)
            | InlineSeg::Em(v)
            | InlineSeg::Underline(v) => {
                remap_seg_ranges(v, line_map)
            }
            InlineSeg::Link { children, .. } => {
                remap_seg_ranges(children, line_map)
            }
            InlineSeg::Atom { children, .. } => {
                remap_seg_ranges(children, line_map)
            }
            _ => {}
        }
    }
}

/// 行内解析入口（结构优先）：公式是行内 token 之一，
/// 在字符级解析的 $ 处经 scan_math_at 成式——链接目
/// 标/图片 alt/代码段/裸链接 URL 由各自结构先行整
/// 体消费、其内 $ 不成式，链接文本/粗斜体/HTML 子段
/// 递归经本入口、其内公式照常成式。此前先经 split_
/// math 全文预切分再逐段解析：预切分上下文盲，公式
/// 在链接文本/粗体内把结构撕成字面括号/星号，HTML
/// 链接内公式则因 raw 递归不切分而字面不渲染（公式
/// 与链接同段的解析边界缺陷）。split_math 保留给块
/// 级 $$ 判定与导出面（无行内结构语境）。
/// base = chars[0] 在所属行内单元文本中的字符偏移，
/// Math 源区间 = base + 本层下标（递归子段同折）。
fn parse_inline_chars(
    chars: &[char],
    base: usize,
    ctx: &mut InlineCtx,
) -> Vec<InlineSeg> {
    parse_inline_chars_raw(chars, base, ctx, true)
}

/// C-28 原始 HTML：一个标签的解析结果（属性只保留 href/
/// src/alt 等渲染所需项的原始串，消毒在渲染层过闸）。
struct HtmlTag {
    name: String,
    closing: bool,
    self_closing: bool,
    attrs: Vec<(String, String)>,
    end: usize,
}

/// data: 图片源归一：折行导出形（线 AL）的
/// base64 载荷含换行，入段前剥全部 ASCII
/// 空白（data URI 空白无语义、严格解码器
/// 拒收），非 data 源原样。
fn normalize_image_src(src: &str) -> String {
    if src
        .get(..5)
        .is_some_and(|p| p.eq_ignore_ascii_case("data:"))
    {
        src.chars()
            .filter(|c| !c.is_ascii_whitespace())
            .collect()
    } else {
        src.to_string()
    }
}

fn html_tag_attr<'a>(tag: &'a HtmlTag, name: &str) -> Option<&'a str> {
    tag.attrs
        .iter()
        .find(|(k, _)| k == name)
        .map(|(_, v)| v.as_str())
}

fn is_void_html(name: &str) -> bool {
    matches!(
        name,
        "area" | "base" | "br" | "col" | "embed" | "hr" | "img" | "input" | "link" | "meta"
            | "param" | "source" | "track" | "wbr"
    )
}

/// 连内容一并丢弃的标签（DOMPurify 对 script/style 等的
/// DROP_CONTENT 口径）。svg/math 在 DOMPurify 白名单内，
/// 但段模型无对应结构——丢弃并在提交信息注明此取舍。
fn is_drop_content_html(name: &str) -> bool {
    matches!(
        name,
        "script" | "style" | "title" | "iframe" | "object" | "textarea" | "xmp" | "noscript"
            | "template" | "svg" | "math" | "head" | "noembed" | "noframes" | "frame"
            | "frameset" | "applet"
    )
}

/// 解析 chars[start]=='<' 处的一个标签：属性值可含引号内
/// 的 '>'；形态不合（无标签名、未闭合等）返回 None，调用
/// 方按字面处理。
fn parse_html_tag(chars: &[char], start: usize) -> Option<HtmlTag> {
    let n = chars.len();
    let mut i = start + 1;
    let mut closing = false;
    if i < n && chars[i] == '/' {
        closing = true;
        i += 1;
    }
    if i >= n || !chars[i].is_ascii_alphabetic() {
        return None;
    }
    let name_start = i;
    while i < n && (chars[i].is_ascii_alphanumeric() || chars[i] == '-') {
        i += 1;
    }
    let name: String = chars[name_start..i]
        .iter()
        .collect::<String>()
        .to_lowercase();
    let mut attrs: Vec<(String, String)> = Vec::new();
    loop {
        while i < n && chars[i].is_whitespace() {
            i += 1;
        }
        if i >= n {
            return None;
        }
        if chars[i] == '>' {
            return Some(HtmlTag {
                name,
                closing,
                self_closing: false,
                attrs,
                end: i + 1,
            });
        }
        if chars[i] == '/' {
            if i + 1 < n && chars[i + 1] == '>' {
                return Some(HtmlTag {
                    name,
                    closing,
                    self_closing: true,
                    attrs,
                    end: i + 2,
                });
            }
            return None;
        }
        let a_start = i;
        while i < n
            && !chars[i].is_whitespace()
            && chars[i] != '='
            && chars[i] != '>'
            && chars[i] != '/'
        {
            i += 1;
        }
        if i == a_start {
            return None;
        }
        let a_name: String = chars[a_start..i]
            .iter()
            .collect::<String>()
            .to_lowercase();
        while i < n && chars[i].is_whitespace() {
            i += 1;
        }
        let mut a_val = String::new();
        if i < n && chars[i] == '=' {
            i += 1;
            while i < n && chars[i].is_whitespace() {
                i += 1;
            }
            if i < n && (chars[i] == '"' || chars[i] == '\'') {
                let q = chars[i];
                i += 1;
                let v_start = i;
                while i < n && chars[i] != q {
                    i += 1;
                }
                if i >= n {
                    return None;
                }
                a_val = chars[v_start..i].iter().collect();
                i += 1;
            } else {
                let v_start = i;
                while i < n && !chars[i].is_whitespace() && chars[i] != '>' {
                    i += 1;
                }
                a_val = chars[v_start..i].iter().collect();
            }
        }
        attrs.push((a_name, a_val));
    }
}

/// 同名嵌套计数地找闭合标签：返回 (内容结束下标, 闭合标
/// 签之后下标)；无闭合返回 None（调用方取到输入尾）。
fn scan_html_close(chars: &[char], from: usize, name: &str) -> Option<(usize, usize)> {
    let n = chars.len();
    let mut depth = 1usize;
    let mut j = from;
    while j < n {
        if chars[j] == '<' {
            if let Some(t) = parse_html_tag(chars, j) {
                if t.name == name {
                    if t.closing {
                        depth -= 1;
                        if depth == 0 {
                            return Some((j, t.end));
                        }
                    } else if !t.self_closing && !is_void_html(&t.name) {
                        depth += 1;
                    }
                }
                j = t.end;
                continue;
            }
        }
        j += 1;
    }
    None
}

/// 段列拍平为纯文本（Del/Highlight/Sub/Sup/Code 等 String
/// 载荷段的内层口径，与 marked 渲染后取文本一致）。
fn segs_plain_text(segs: &[InlineSeg]) -> String {
    let mut s = String::new();
    for seg in segs {
        match seg {
            InlineSeg::Text(t) | InlineSeg::Code(t) | InlineSeg::Del(t)
            | InlineSeg::Highlight(t) => s.push_str(t),
            InlineSeg::Strong(c) | InlineSeg::Em(c) | InlineSeg::Underline(c) => {
                s.push_str(&segs_plain_text(c))
            }
            InlineSeg::Link { children, .. } => s.push_str(&segs_plain_text(children)),
            InlineSeg::Sub(t) | InlineSeg::Sup(t) => s.push_str(t),
            InlineSeg::Image { alt, .. } => s.push_str(alt),
            InlineSeg::Math { tex, .. } => s.push_str(tex),
            InlineSeg::Wiki { label, target } => {
                s.push_str(if label.is_empty() { target } else { label })
            }
            InlineSeg::Atom { children, .. } => {
                s.push_str(&segs_plain_text(children))
            }
            InlineSeg::FootRef { .. } | InlineSeg::Break => {}
        }
    }
    s
}

/// C-28：chars[start]=='<' 处的原始 HTML 处理（原版
/// marked + DOMPurify 白名单面的段模型等价）：可映射标签
/// 转结构段，其余白名单标签剥标签留子段，DROP_CONTENT
/// 集连内容丢弃，危险 href/src 在渲染层经 C-30 的
/// safe_http_url / safe_image_url 过闸（此处不裸放行）。
/// 非标签形态返回 None（调用方回落 autolink / 字面）。
fn handle_html_at(
    chars: &[char],
    start: usize,
    base: usize,
    ctx: &mut InlineCtx,
    math_enabled: bool,
) -> Option<(Vec<InlineSeg>, usize)> {
    let n = chars.len();
    // 注释 <!-- … -->：闭合才吞，未闭合按字面
    if chars[start + 1..].starts_with(&['!', '-', '-']) {
        let mut j = start + 4;
        while j + 2 < n {
            if chars[j] == '-' && chars[j + 1] == '-' && chars[j + 2] == '>' {
                ctx.html_tags_used += 1;
                return Some((Vec::new(), j + 3));
            }
            j += 1;
        }
        return None;
    }
    // <!…> / <?…> 声明：跳到 '>'
    if start + 1 < n && (chars[start + 1] == '!' || chars[start + 1] == '?') {
        let mut j = start + 1;
        while j < n && chars[j] != '>' {
            j += 1;
        }
        if j >= n {
            return None;
        }
        ctx.html_tags_used += 1;
        return Some((Vec::new(), j + 1));
    }
    let tag = parse_html_tag(chars, start)?;
    // 游离闭标签直接丢弃（DOMPurify 同口径）
    if tag.closing {
        ctx.html_tags_used += 1;
        return Some((Vec::new(), tag.end));
    }
    ctx.html_tags_used += 1;
    let name = tag.name.as_str();
    if is_void_html(name) {
        return Some((
            match name {
                "br" | "hr" => vec![InlineSeg::Break],
                "img" => vec![InlineSeg::Image {
                    src: normalize_image_src(
                        html_tag_attr(&tag, "src").unwrap_or(""),
                    ),
                    alt: html_tag_attr(&tag, "alt").unwrap_or("").to_string(),
                }],
                _ => Vec::new(),
            },
            tag.end,
        ));
    }
    // 容器内容范围：自闭合为空；无闭合取到输入尾
    let (inner, after): (Vec<char>, usize) = if tag.self_closing {
        (Vec::new(), tag.end)
    } else if let Some((inner_end, close_end)) = scan_html_close(chars, tag.end, name) {
        (chars[tag.end..inner_end].to_vec(), close_end)
    } else {
        (chars[tag.end..].to_vec(), n)
    };
    if is_drop_content_html(name) {
        return Some((Vec::new(), after));
    }
    // code/kbd 内容按原文（不二次解析）
    if name == "code" || name == "kbd" {
        return Some((
            vec![InlineSeg::Code(inner.iter().collect())],
            after,
        ));
    }
    if name == "a" {
        let saved = ctx.in_link;
        ctx.in_link = true;
        let children = parse_inline_chars_raw(
            &inner,
            base + tag.end,
            ctx,
            math_enabled,
        );
        ctx.in_link = saved;
        return Some((
            vec![InlineSeg::Link {
                href: html_tag_attr(&tag, "href").unwrap_or("").to_string(),
                children,
            }],
            after,
        ));
    }
    // s/del/mark/sup/sub 内容按 stash 口径不二次解析
    // （公式保持字面，与 MD ~~…~~/==…== 同界）；其余
    // 标签子段递归行内解析、公式成式。
    let child_math = math_enabled
        && !matches!(
            name,
            "s" | "del" | "strike" | "mark" | "sup" | "sub"
        );
    let children = parse_inline_chars_raw(
        &inner,
        base + tag.end,
        ctx,
        child_math,
    );
    let segs = match name {
        "b" | "strong" => vec![InlineSeg::Strong(children)],
        "i" | "em" => vec![InlineSeg::Em(children)],
        "u" | "ins" => vec![InlineSeg::Underline(children)],
        "s" | "del" | "strike" => vec![InlineSeg::Del(segs_plain_text(&children))],
        "mark" => vec![InlineSeg::Highlight(segs_plain_text(&children))],
        "sup" => vec![InlineSeg::Sup(segs_plain_text(&children))],
        "sub" => vec![InlineSeg::Sub(segs_plain_text(&children))],
        // 其余白名单/未知标签：剥标签，子段直接拼入
        _ => children,
    };
    Some((segs, after))
}

fn parse_inline_chars_raw(
    chars: &[char],
    base: usize,
    ctx: &mut InlineCtx,
    math_enabled: bool,
) -> Vec<InlineSeg> {
    let n = chars.len();
    let mut out: Vec<InlineSeg> = Vec::new();
    let mut buf = String::new();
    let flush = |buf: &mut String, out: &mut Vec<InlineSeg>| {
        if !buf.is_empty() {
            out.push(InlineSeg::Text(std::mem::take(buf)));
        }
    };
    let mut i = 0;
    while i < n {
        let c = chars[i];
        // 硬换行：行尾 2+ 空格 + \n（marked 口径）
        if c == ' ' && i + 1 < n && chars[i + 1] == ' ' {
            let mut j = i;
            while j < n && chars[j] == ' ' {
                j += 1;
            }
            if j < n && chars[j] == '\n' {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Break);
                i = j + 1;
                continue;
            }
        }
        // 软换行：原版 marked 以 breaks:true 渲染（markdown-
        // bridge setOptions），段内单个 \n 即 <br>（双边预言机
        // 实测：多行段落/引用懒续行/列表项续行皆然）。
        if c == '\n' {
            flush(&mut buf, &mut out);
            out.push(InlineSeg::Break);
            i += 1;
            continue;
        }
        // 行末反斜杠 = 硬换行（CommonMark：`\` 紧跟行尾是
        // line break，不产出字面 `\`）。此前落到普通字符
        // 分支、行末 `\` 原样留在正文（P3-1：CommonMark 与
        // marked 皆不保留该字符）。
        if c == '\\'
            && (i + 1 == n || matches!(chars[i + 1], '\n' | '\r'))
        {
            flush(&mut buf, &mut out);
            out.push(InlineSeg::Break);
            i += 1;
            if i < n && chars[i] == '\r' {
                i += 1;
            }
            if i < n && chars[i] == '\n' {
                i += 1;
            }
            continue;
        }
        // 反斜杠转义 ASCII 标点
        if c == '\\' && i + 1 < n && chars[i + 1].is_ascii_punctuation() {
            buf.push(chars[i + 1]);
            i += 2;
            continue;
        }
        // 代码段（等长反引号串闭合）
        if c == '`' {
            let mut run = 1;
            while i + run < n && chars[i + run] == '`' {
                run += 1;
            }
            match find_code_close(chars, i + run, run) {
                Some((content, end)) => {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Code(code_content(&content)));
                    i = end;
                }
                None => {
                    for _ in 0..run {
                        buf.push('`');
                    }
                    i += run;
                }
            }
            continue;
        }
        // 公式 token（结构优先，见 parse_inline_chars）：
        // 成式出 Math 段；不成式整对字面跳过、内文按
        // 无公式行内解析（强/链接等结构仍成形，闭定界
        // 符不被误配为下一式开定界——价格句口径不变）。
        if c == '$' && math_enabled {
            let prev_is_dollar = i > 0 && chars[i - 1] == '$';
            match scan_math_at(chars, i, prev_is_dollar) {
                MathScan::Math { tex, display, end } => {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Math {
                        tex,
                        display,
                        start: base + i,
                        end: base + end,
                    });
                    i = end;
                }
                MathScan::Literal { end } => {
                    flush(&mut buf, &mut out);
                    out.extend(parse_inline_chars_raw(
                        &chars[i..end],
                        base + i,
                        ctx,
                        false,
                    ));
                    i = end;
                }
            }
            continue;
        }
        // 图片 ![alt](src)
        if c == '!' && i + 1 < n && chars[i + 1] == '[' {
            if let Some((alt_chars, href, end)) = parse_md_link_at(chars, i + 1) {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Image {
                    src: normalize_image_src(&href),
                    alt: alt_chars.iter().collect(),
                });
                i = end;
                continue;
            }
            // C-28 引用式图片 ![alt][label]
            if let Some((alt_chars, href, end)) = parse_ref_link_at(chars, i + 1, ctx) {
                flush(&mut buf, &mut out);
                ctx.ref_links_used += 1;
                out.push(InlineSeg::Image {
                    src: normalize_image_src(&href),
                    alt: alt_chars.iter().collect(),
                });
                i = end;
                continue;
            }
        }
        if c == '[' {
            // 行内原子扩展语法 [[moment-<slug>:…]]
            // （先于 wiki：前缀 moment- 为保留族，见
            // inline_atom）。文本型内文递归行内解析
            // （标记/链接/公式同面，列表内文为
            // list-item 子语法同路递归）；字面型
            // （codeBlock/mathBlock/formula）内文是字
            // 面量、恒单个 Text 段。内文再现原子形会
            // 成嵌套段——模型校验报账（原子不嵌原
            // 子，列表项结构除外），读面不拒、不吞字。
            if i + 1 < n && chars[i + 1] == '[' {
                if let Some((kind, header, inner, end)) =
                    crate::inline_atom::scan_atom_md_at(chars, i)
                {
                    flush(&mut buf, &mut out);
                    let children =
                        if crate::inline_atom::is_literal_atom_type(kind) {
                            vec![InlineSeg::Text(inner)]
                        } else {
                            let inner_chars: Vec<char> =
                                inner.chars().collect();
                            parse_inline_chars(
                                &inner_chars,
                                base + i,
                                ctx,
                            )
                        };
                    let (callout_type, attrs) = if kind == "callout" {
                        (header, serde_json::json!({}))
                    } else if crate::inline_atom::atom_md_has_header(kind)
                        || (kind == "codeBlock" && header.is_some())
                    {
                        let attrs = header
                            .as_deref()
                            .and_then(|h| {
                                serde_json::from_str::<
                                    serde_json::Value,
                                >(h)
                                .ok()
                            })
                            .unwrap_or_else(|| serde_json::json!({}));
                        (None, attrs)
                    } else {
                        (None, serde_json::json!({}))
                    };
                    out.push(InlineSeg::Atom {
                        kind: kind.to_string(),
                        callout_type,
                        attrs,
                        children,
                    });
                    i += end;
                    continue;
                }
            }
            // wiki 链接 [[目标|标签]]
            if i + 1 < n && chars[i + 1] == '[' {
                if let Some((target, label, end)) = parse_wiki_at(chars, i) {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Wiki { target, label });
                    i = end;
                    continue;
                }
            }
            // 脚注引用 [^label]
            if i + 1 < n && chars[i + 1] == '^' {
                let mut j = i + 2;
                while j < n && chars[j] != ']' {
                    j += 1;
                }
                if j < n && j > i + 2 {
                    let label: String = chars[i + 2..j].iter().collect();
                    // R8：label 含空白不算脚注引用（原版
                    // 正则 \[\^([^\]\s]+)\] 口径），保持字
                    // 面；此前 trim 后命中属误报。
                    if !label.chars().any(|c| c.is_whitespace()) {
                        if let Some(seg) = ctx.foot_ref(&label) {
                            flush(&mut buf, &mut out);
                            out.push(seg);
                            i = j + 1;
                            continue;
                        }
                    }
                }
            }
            // 普通链接 [text](href)
            if let Some((text_chars, href, end)) = parse_md_link_at(chars, i) {
                flush(&mut buf, &mut out);
                let saved = ctx.in_link;
                ctx.in_link = true;
                let children =
                    parse_inline_chars(&text_chars, base + i + 1, ctx);
                ctx.in_link = saved;
                out.push(InlineSeg::Link { href, children });
                i = end;
                continue;
            }
            // C-28 引用式链接 [text][label] / [text][] / [label]
            if let Some((text_chars, href, end)) = parse_ref_link_at(chars, i, ctx) {
                flush(&mut buf, &mut out);
                ctx.ref_links_used += 1;
                let saved = ctx.in_link;
                ctx.in_link = true;
                let children =
                    parse_inline_chars(&text_chars, base + i + 1, ctx);
                ctx.in_link = saved;
                out.push(InlineSeg::Link { href, children });
                i = end;
                continue;
            }
        }
        // 原始 HTML（C-28，先于 autolink）与角标 autolink
        // <https://…>
        if c == '<' {
            if let Some((segs, end)) = handle_html_at(chars, i, base, ctx, math_enabled) {
                flush(&mut buf, &mut out);
                out.extend(segs);
                i = end;
                continue;
            }
            let mut j = i + 1;
            while j < n && chars[j] != '>' && chars[j] != '\n' {
                j += 1;
            }
            if j < n && chars[j] == '>' {
                let inner: String = chars[i + 1..j].iter().collect();
                if inner.starts_with("http://") || inner.starts_with("https://") {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Link {
                        href: inner.clone(),
                        children: vec![InlineSeg::Text(inner)],
                    });
                    i = j + 1;
                    continue;
                }
            }
        }
        // GFM 裸链接 / 邮箱 autolink（marked gfm 口径，双边
        // 预言机实测：https://…、www.…、me@example.com 成
        // 链接；a@b 不成）。链接文本内不触发（ctx.in_link）。
        if !ctx.in_link && c.is_ascii_alphanumeric() {
            if let Some((label, href, end)) = scan_autolink(chars, i) {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Link {
                    href,
                    children: vec![InlineSeg::Text(label)],
                });
                i = end;
                continue;
            }
        }
        // ~~删除~~（内容不二次解析）
        if c == '~' && i + 1 < n && chars[i + 1] == '~' {
            if let Some((content, end)) =
                scan_span_at(chars, i, &['~', '~'], &['~', '~'], &['~', '\n'])
            {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Del(content));
                i = end;
                continue;
            }
        }
        // ==高亮==（内容不二次解析）
        if c == '='
            && i + 1 < n
            && chars[i + 1] == '='
            && eq_open_ok(chars, i)
        {
            if let Some((content, end)) =
                scan_span_at(chars, i, &['=', '='], &['=', '='], &['=', '\n'])
            {
                // 闭侧紧贴校验（P3-4）：`==高亮 ==` 不收口。
                if eq_close_tight(chars, end) {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Highlight(content));
                    i = end;
                    continue;
                }
            }
        }
        // ^(上标)^ / ~(下标)~
        if c == '^' && i + 1 < n && chars[i + 1] == '(' {
            if let Some((content, end)) =
                scan_span_at(chars, i, &['^', '('], &[')', '^'], &['(', ')', '\n'])
            {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Sup(content));
                i = end;
                continue;
            }
        }
        if c == '~' && i + 1 < n && chars[i + 1] == '(' {
            if let Some((content, end)) =
                scan_span_at(chars, i, &['~', '('], &[')', '~'], &['(', ')', '\n'])
            {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Sub(content));
                i = end;
                continue;
            }
        }
        // ^裸上标^
        if c == '^' && i + 1 < n && is_sup_char(chars[i + 1], true) {
            let mut j = i + 1;
            while j < n && is_sup_char(chars[j], false) {
                j += 1;
            }
            if j < n && chars[j] == '^' && j > i + 1 {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Sup(chars[i + 1..j].iter().collect()));
                i = j + 1;
                continue;
            }
        }
        // ~裸下标~（前字符非 ~、闭合 ~ 后非 ~）
        if c == '~'
            && (i == 0 || chars[i - 1] != '~')
            && i + 1 < n
            && is_sup_char(chars[i + 1], true)
        {
            let mut j = i + 1;
            while j < n && is_sup_char(chars[j], false) {
                j += 1;
            }
            if j < n && chars[j] == '~' && j > i + 1 && (j + 1 >= n || chars[j + 1] != '~')
            {
                flush(&mut buf, &mut out);
                out.push(InlineSeg::Sub(chars[i + 1..j].iter().collect()));
                i = j + 1;
                continue;
            }
        }
        // 三连定界 ***x*** / ___x___：原版 marked 渲染为
        // <em><strong>x</strong></em>（双边预言机实测）。
        if (c == '*' || c == '_')
            && i + 3 < n
            && chars[i + 1] == c
            && chars[i + 2] == c
            && !chars[i + 3].is_whitespace()
        {
            let word_inner = c == '_' && i > 0 && chars[i - 1].is_alphanumeric();
            if !word_inner {
                let mut k = i + 3;
                let mut closed = None;
                while k + 2 < n {
                    if chars[k] == c && chars[k + 1] == c && chars[k + 2] == c {
                        if k > i + 3 && !chars[k - 1].is_whitespace() {
                            closed = Some(k);
                        }
                        break;
                    }
                    k += 1;
                }
                if let Some(k) = closed {
                    let inner: Vec<char> = chars[i + 3..k].to_vec();
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Em(vec![InlineSeg::Strong(
                        parse_inline_chars(&inner, base + i + 3, ctx),
                    )]));
                    i = k + 3;
                    continue;
                }
            }
        }
        // 粗体 ** / __（__ 不在词内触发；开定界后不得是空白，
        // marked flanking 口径：`** 粗 **` 保持字面）
        if (c == '*' || c == '_')
            && i + 2 < n
            && chars[i + 1] == c
            && !chars[i + 2].is_whitespace()
        {
            let word_inner = c == '_' && i > 0 && chars[i - 1].is_alphanumeric();
            if !word_inner {
                if let Some((inner, end)) = scan_delim(chars, i + 2, c, true) {
                    flush(&mut buf, &mut out);
                    out.push(InlineSeg::Strong(parse_inline_chars(
                        &inner,
                        base + i + 2,
                        ctx,
                    )));
                    i = end;
                    continue;
                }
            }
        }
        // 斜体 * / _（开定界后不得是空白，同上；当前符若是
        // 双符 run 的起点则不作单符斜体——那是粗体/三连的
        // 领地，粗体因 flanking 失败时原版保持字面，如
        // `** 粗**` 不得退化成斜体吞掉第二个 *）
        if (c == '*' || c == '_')
            && i + 1 < n
            && chars[i + 1] != c
            && !chars[i + 1].is_whitespace()
        {
            let word_inner = c == '_' && i > 0 && chars[i - 1].is_alphanumeric();
            if !word_inner {
                if let Some((inner, end)) = scan_delim(chars, i + 1, c, false) {
                    // _ 斜体闭合后不得紧跟字母数字（词内不触发）
                    let after_ok = c == '*'
                        || end >= n
                        || !chars[end].is_alphanumeric();
                    if after_ok {
                        flush(&mut buf, &mut out);
                        out.push(InlineSeg::Em(parse_inline_chars(
                            &inner,
                            base + i + 1,
                            ctx,
                        )));
                        i = end;
                        continue;
                    }
                }
            }
        }
        buf.push(c);
        i += 1;
    }
    flush(&mut buf, &mut out);
    // 相邻 Text 归一：字面公式对/HTML 子段拼接产生的
    // 碎 Text 段合并回一段（呈现等价，段形与预切分
    // 时代一致，消费方不因机制替换见碎段）。
    let mut merged: Vec<InlineSeg> = Vec::with_capacity(out.len());
    for seg in out {
        match (merged.last_mut(), seg) {
            (Some(InlineSeg::Text(prev)), InlineSeg::Text(t)) => {
                prev.push_str(&t);
            }
            (_, seg) => merged.push(seg),
        }
    }
    merged
}

/// 找等长反引号闭合串，返回 (内容字符, 闭合串之后下标)。
fn find_code_close(
    chars: &[char],
    from: usize,
    run: usize,
) -> Option<(Vec<char>, usize)> {
    let n = chars.len();
    let mut j = from;
    while j < n {
        if chars[j] == '`' {
            let mut r = 0;
            while j + r < n && chars[j + r] == '`' {
                r += 1;
            }
            if r == run {
                return Some((chars[from..j].to_vec(), j + r));
            }
            j += r;
        } else {
            j += 1;
        }
    }
    None
}

/// marked 代码段内容规范化：换行变空格；首尾各一个空格且
/// 内容非全空格时各剥一个。
fn code_content(raw: &[char]) -> String {
    let mut s: String = raw
        .iter()
        .map(|c| if *c == '\n' { ' ' } else { *c })
        .collect();
    if s.len() > 1 && s.starts_with(' ') && s.ends_with(' ') && !s.trim().is_empty() {
        s.remove(0);
        s.pop();
    }
    s
}

/// 在 chars[start]=='[' 且 chars[start+1]=='[' 处解析
/// [[目标|标签]]（规则同 parse_wiki 注释），返回
/// (target, label, 结束下标)。
fn parse_wiki_at(chars: &[char], start: usize) -> Option<(String, String, usize)> {
    let n = chars.len();
    let mut j = start + 2;
    let mut close = None;
    while j < n {
        if chars[j] == '\n' || chars[j] == '\r' {
            return None;
        }
        if chars[j] == ']' {
            if j + 1 < n && chars[j + 1] == ']' {
                close = Some(j);
            }
            break;
        }
        j += 1;
    }
    let close = close?;
    let inner: String = chars[start + 2..close].iter().collect();
    let mut parts = inner.splitn(2, '|');
    let target_raw = parts.next().unwrap_or("");
    let label_raw = parts.next();
    if target_raw.is_empty() {
        return None;
    }
    if let Some(l) = label_raw {
        if l.is_empty() {
            return None;
        }
    }
    let target = target_raw.trim().to_string();
    if target.is_empty() {
        return None;
    }
    let label = label_raw
        .map(|l| l.trim().to_string())
        .filter(|l| !l.is_empty())
        .unwrap_or(target.clone());
    Some((target, label, close + 2))
}

/// 在 chars[j..]（定界符 run 起点）找一段完整的双字符定界
/// 跨度（**…** / __…__，内容首尾非空白），返回跨度之后下标。
/// 单字符定界扫描遇到双符 run 时用它整段跳过内层粗体。
fn skip_strong_span(chars: &[char], j: usize, delim: char) -> Option<usize> {
    let n = chars.len();
    let mut run = 0;
    while j + run < n && chars[j + run] == delim {
        run += 1;
    }
    if run < 2 {
        return None;
    }
    let start = j + run;
    let mut k = start;
    while k < n {
        if chars[k] == delim {
            let mut r2 = 0;
            while k + r2 < n && chars[k + r2] == delim {
                r2 += 1;
            }
            if r2 >= 2
                && k > start
                && !chars[start].is_whitespace()
                && !chars[k - 1].is_whitespace()
            {
                return Some(k + r2);
            }
            k += r2;
        } else {
            k += 1;
        }
    }
    None
}

/// 找粗/斜体闭合定界：double=true 找双字符定界，否则单字符。
/// 按 marked（CommonMark 定界栈）的近似口径：开定界后首字符
/// 与闭定界前末字符都不得是空白（`** 粗 **`、`* 3 *` 在原版
/// 保持字面）；闭合候选若内容以空白结尾则跳过继续找；同定
/// 界的嵌套开定界（前空白、后非空白）计深度，深度归零处才
/// 是外层闭合（`*a *b* c*`、`**a **b** c**` 的嵌套形）。
/// 单字符扫描遇到双符 run 时，若其构成完整粗体跨度则整段
/// 跳过（`*斜 **粗** 斜*`）。
fn scan_delim(
    chars: &[char],
    from: usize,
    delim: char,
    double: bool,
) -> Option<(Vec<char>, usize)> {
    let n = chars.len();
    let unit = if double { 2 } else { 1 };
    let mut depth = 1usize;
    let mut j = from;
    while j < n {
        if chars[j] != delim {
            j += 1;
            continue;
        }
        let mut run = 0;
        while j + run < n && chars[j + run] == delim {
            run += 1;
        }
        if !double && run >= 2 {
            if let Some(after) = skip_strong_span(chars, j, delim) {
                j = after;
                continue;
            }
        }
        if double && run < 2 {
            j += run;
            continue;
        }
        // 闭合候选：定界前一字符（即内容末字符）非空白
        let can_close = j > from && !chars[j - 1].is_whitespace();
        if can_close {
            if depth == 1 {
                return Some((chars[from..j].to_vec(), j + unit));
            }
            depth -= 1;
            j += run;
            continue;
        }
        // 不能闭合：若是嵌套开定界（前空白、run 后非空白）计深度
        let after = j + run;
        let can_open = after < n
            && !chars[after].is_whitespace()
            && (j == 0 || chars[j - 1].is_whitespace());
        if can_open {
            depth += 1;
        }
        j += run;
    }
    None
}

/// 行内分段渲染：wiki 段经 WikiNav 上报导航，其余按
/// marked 元素形状输出。

// ===== 块级 Markdown 解析（marked 子集） =====
//
// 把一个 md 源段落的全文解析为块序列：混合结构段（标题+正文、
// 正文+列表、setext）按 marked 的块语法逐行切分，不再要求整段
// 同型（M3）。行内文本在切分时即经 parse_inlines 解析为分段。

#[derive(Clone, PartialEq, Serialize)]
pub enum MdBlock {
    Code {
        lang: Option<String>,
        code: String,
    },
    Heading {
        level: u8,
        segs: Vec<InlineSeg>,
        /// 源区间（字符偏移、半开）：start/end = 标题
        /// 构造在全文中的起止（ATX = 标题行内起点至
        /// 行尾，引用/列表子块内为剥前缀后的内行起
        /// 点；setext = 正文首行起点至下划线行尾），
        /// body_start/body_end = 标题正文源区间（ATX
        /// 剥 # 前缀与闭合 #、setext 正文行区）。与
        /// InlineSeg::Math 源区间同坐标系（全文字符
        /// 偏移），供编辑态逐行涂装按解析树真值放大
        /// 标题正文——多行混合段 classify 只给 Rich、
        /// 整段 kind 无法定位标题行，此前编辑态正文
        /// 不放大、提交预览才放大（几何跳变）。骨架
        /// 区 = [start, body_start) ∪ [body_end, end)。
        start: usize,
        end: usize,
        body_start: usize,
        body_end: usize,
    },
    Para {
        segs: Vec<InlineSeg>,
    },
    /// 独占段落的块级公式（$$…$$）：居中成块渲染。
    Math {
        tex: String,
    },
    Quote {
        blocks: Vec<MdBlock>,
    },
    Callout {
        style: &'static str,
        title: String,
        folding: Option<char>,
        blocks: Vec<MdBlock>,
    },
    List {
        ordered: bool,
        start: u64,
        items: Vec<MdItem>,
    },
    Table {
        head: Vec<Vec<InlineSeg>>,
        align: Vec<u8>,
        rows: Vec<Vec<Vec<InlineSeg>>>,
    },
    Divider,
    Footnotes {
        items: Vec<FnItem>,
    },
}

#[derive(Clone, PartialEq, Serialize)]
pub struct MdItem {
    pub checked: Option<bool>,
    pub segs: Vec<InlineSeg>,
    /// 缩进子块（嵌套列表等）：原版 marked 把 `- 父项` 下
    /// 缩进的 `- 子项` 渲染为 li 内的嵌套 ul/ol（预言机实测），
    /// 旧实现把它拍平成同级项。
    pub sub: Vec<MdBlock>,
}

#[derive(Clone, PartialEq, Serialize)]
pub struct FnItem {
    pub id: String,
    pub ref_ids: Vec<String>,
    pub blocks: Vec<MdBlock>,
}

#[derive(Clone, PartialEq)]
enum Marker {
    Bullet(char),
    Ordered(u64, char),
}

fn leading_spaces(line: &str) -> usize {
    line.chars().take_while(|c| *c == ' ').count()
}

/// C-28 缩进代码判定：≥4 空格或行首 tab（marked 按 4 列宽
/// 折算 tab）。
fn is_code_indented(line: &str) -> bool {
    leading_spaces(line) >= 4 || line.starts_with('\t')
}

/// 剥一层代码缩进：4 空格或 1 tab。
fn dedent4(line: &str) -> String {
    if let Some(r) = line.strip_prefix("    ") {
        r.to_string()
    } else if let Some(r) = line.strip_prefix('\t') {
        r.to_string()
    } else {
        line.to_string()
    }
}

/// 围栏起始行（≤3 空格 + 3 个以上 ` 或 ~），返回 (字符, 长度, info)。
fn fence_start(line: &str) -> Option<(char, usize, String)> {
    let sp = leading_spaces(line);
    if sp > 3 {
        return None;
    }
    let rest = &line[sp..];
    let fc = rest.chars().next()?;
    if fc != '`' && fc != '~' {
        return None;
    }
    let len = rest.chars().take_while(|c| *c == fc).count();
    if len < 3 {
        return None;
    }
    let info = rest[len..].trim().to_string();
    if fc == '`' && info.contains('`') {
        return None;
    }
    Some((fc, len, info))
}

fn fence_close(line: &str, fc: char, open_len: usize) -> bool {
    let sp = leading_spaces(line);
    if sp > 3 {
        return false;
    }
    let rest = line[sp..].trim_end();
    !rest.is_empty() && rest.len() >= open_len && rest.chars().all(|c| c == fc)
}

/// ATX 标题行，返回 (级别, 文本)。闭合 # 序列按 marked 剥除。
/// ATX 标题：返回 (级别, 文本, 文本首字符在行内的字符
/// 偏移)。文本恒为行的连续子串（trim 与尾随 # 剥离只动
/// 两端），偏移 = 前导空格 + # 数 + after 的左 trim 量，
/// 供 Math 源区间的行映射定位。
fn atx_heading(line: &str) -> Option<(u8, String, usize)> {
    let sp = leading_spaces(line);
    if sp > 3 {
        return None;
    }
    let rest = &line[sp..];
    let hashes = rest.chars().take_while(|c| *c == '#').count();
    if hashes == 0 || hashes > 6 {
        return None;
    }
    let after = &rest[hashes..];
    if after.is_empty() {
        return Some((hashes as u8, String::new(), sp + hashes));
    }
    if !after.starts_with(' ') && !after.starts_with('\t') {
        return None;
    }
    let col = sp + hashes + (after.chars().count()
        - after.trim_start().chars().count());
    let mut text = after.trim().to_string();
    if text.ends_with('#') {
        let stripped = text.trim_end_matches('#');
        if stripped.len() < text.len()
            && (stripped.is_empty() || stripped.ends_with(' ') || stripped.ends_with('\t'))
        {
            text = stripped.trim().to_string();
        }
    }
    Some((hashes as u8, text, col))
}

fn setext_level(line: &str) -> Option<u8> {
    let sp = leading_spaces(line);
    if sp > 3 {
        return None;
    }
    let t = line[sp..].trim();
    if t.is_empty() {
        return None;
    }
    if t.chars().all(|c| c == '=') {
        Some(1)
    } else if t.chars().all(|c| c == '-') {
        Some(2)
    } else {
        None
    }
}

fn is_thematic_break(line: &str) -> bool {
    let sp = leading_spaces(line);
    if sp > 3 {
        return false;
    }
    let rest: String = line[sp..]
        .chars()
        .filter(|c| *c != ' ' && *c != '\t')
        .collect();
    if rest.len() < 3 {
        return false;
    }
    let fc = rest.chars().next().unwrap();
    matches!(fc, '-' | '*' | '_') && rest.chars().all(|c| c == fc)
}

/// 引用行剥前缀（≤3 空格 + > + 可选一空格），非引用行返回 None。
fn quote_strip(line: &str) -> Option<String> {
    let sp = leading_spaces(line);
    if sp > 3 {
        return None;
    }
    let r = line[sp..].strip_prefix('>')?;
    Some(r.strip_prefix(' ').unwrap_or(r).to_string())
}

/// 列表标记行，返回 (标记, 项文本)。标记后须有空格/制表符。
fn list_marker(line: &str) -> Option<(Marker, String)> {
    let sp = leading_spaces(line);
    if sp > 3 {
        return None;
    }
    let rest = &line[sp..];
    let c0 = rest.chars().next()?;
    if matches!(c0, '-' | '*' | '+') {
        let after = &rest[1..];
        if after.starts_with(' ') || after.starts_with('\t') {
            return Some((Marker::Bullet(c0), after[1..].to_string()));
        }
        return None;
    }
    if c0.is_ascii_digit() {
        let digits: String = rest.chars().take_while(|c| c.is_ascii_digit()).collect();
        if digits.len() > 9 {
            return None;
        }
        let after_digits = &rest[digits.len()..];
        let delim = after_digits.chars().next()?;
        if delim != '.' && delim != ')' {
            return None;
        }
        let after = &after_digits[1..];
        if after.starts_with(' ') || after.starts_with('\t') {
            let num: u64 = digits.parse().ok()?;
            return Some((Marker::Ordered(num, delim), after[1..].to_string()));
        }
    }
    None
}

/// 该行是否打断段落收集（围栏/引用/标题/分隔线/列表；
/// 有序列表仅 1. 可打断，marked 口径）。
fn interrupts_paragraph(line: &str) -> bool {
    if fence_start(line).is_some()
        || quote_strip(line).is_some()
        || atx_heading(line).is_some()
        || is_thematic_break(line)
    {
        return true;
    }
    match list_marker(line) {
        Some((Marker::Bullet(_), _)) => true,
        Some((Marker::Ordered(num, _), _)) => num == 1,
        None => false,
    }
}

/// 表格语法完整性判定单源（分类门控、解析层、
/// looks_like_markdown 混排信号共用）：表头含 |、
/// 表头至少一格非空、分隔行列数与表头相等、每格
/// 严格 :?-+:?（冒号至多首尾各一、连字符至少一；
/// `-:-`/`-::` 等伪分隔不认）。完整即表格意图，
/// 不再要求单元格带行内信号（2026-12-11 裁定1）；
/// 普通文本含 | 而缺对齐分隔行恒不命中。
fn table_aligns(header: &str, sep: &str) -> Option<Vec<u8>> {
    if !header.contains('|') {
        return None;
    }
    let head = split_table_row(header);
    let cells = split_table_row(sep);
    if head.is_empty()
        || head.len() != cells.len()
        || head.iter().all(|c| c.trim().is_empty())
    {
        return None;
    }
    let mut aligns = Vec::new();
    for c in &cells {
        let c = c.trim();
        let core = c.strip_prefix(':').unwrap_or(c);
        let core = core.strip_suffix(':').unwrap_or(core);
        if core.is_empty() || !core.chars().all(|ch| ch == '-') {
            return None;
        }
        aligns.push(if c.starts_with(':') && c.ends_with(':') {
            1
        } else if c.ends_with(':') {
            2
        } else {
            0
        });
    }
    Some(aligns)
}

/// Callout 首行头解析：[!TYPE] + 可选折叠符 + 可选标题
/// （原版 preprocessCallouts 正则口径；无空格的尾巴不作标题）。
fn callout_header(line: &str) -> Option<(String, String, Option<char>, String)> {
    let rest = line.strip_prefix("[!")?;
    let end = rest.find(']')?;
    let raw_type = &rest[..end];
    if raw_type.is_empty()
        || !raw_type
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '_')
    {
        return None;
    }
    let mut tail = &rest[end + 1..];
    let mut folding = None;
    if tail.starts_with('+') || tail.starts_with('-') {
        folding = Some(tail.chars().next().unwrap());
        tail = &tail[1..];
    }
    let custom = if tail.is_empty() {
        String::new()
    } else if tail.starts_with(' ') || tail.starts_with('\t') {
        tail.trim().to_string()
    } else {
        String::new()
    };
    // C-21：除小写形外同时返回类型原文，未知类型标题兜底用
    Some((raw_type.to_lowercase(), raw_type.to_string(), folding, custom))
}

/// 引用块组装：bases[k] = inner[k] 首字符在全文中的字符
/// 偏移（调用点按每行剥离量折算），递归解析同帧传递。
fn md_quote_block(
    inner: Vec<String>,
    bases: Vec<usize>,
    ctx: &mut InlineCtx,
) -> MdBlock {
    if let Some(first) = inner.first() {
        if let Some((raw, raw_orig, folding, custom)) = callout_header(first) {
            let (style, default_title) = callout_style_title(&raw);
            // C-21：未知类型标题回退类型原文（保留大小写）
            let title = if !custom.is_empty() {
                custom
            } else if let Some(dt) = default_title {
                dt.to_string()
            } else {
                raw_orig
            };
            let body_text = inner[1..].join("\n");
            let blocks = if body_text.trim().is_empty() {
                Vec::new()
            } else {
                let blines: Vec<&str> = body_text.split('\n').collect();
                parse_md_blocks(&blines, &bases[1..], ctx)
            };
            return MdBlock::Callout {
                style,
                title,
                folding,
                blocks,
            };
        }
    }
    let text = inner.join("\n");
    let lines: Vec<&str> = text.split('\n').collect();
    MdBlock::Quote {
        blocks: parse_md_blocks(&lines, &bases, ctx),
    }
}

/// 任务项拆分：[ ] / [x] / [X] 前缀（后接空格、NBSP、或直接接正文）。
fn task_split(text: &str) -> (Option<bool>, String) {
    // contenteditable 常把骨架尾空格收成 NBSP；打字时也可能
    // 把 `[ ] ` 与正文粘成 `[ ]正文`（无空格）。两种都须
    // 识别为任务项，否则双态待办提交后预览只剩字面
    // `[ ]…`、无 checkbox（W2/visual 待办「不渲染」根因之一）。
    let text = text.replace('\u{00a0}', " ");
    for (pat, val) in [
        ("[ ] ", false),
        ("[x] ", true),
        ("[X] ", true),
    ] {
        if let Some(rest) = text.strip_prefix(pat) {
            return (Some(val), rest.to_string());
        }
    }
    for (pat, val) in [("[ ]", false), ("[x]", true), ("[X]", true)] {
        if let Some(rest) = text.strip_prefix(pat) {
            return (Some(val), rest.to_string());
        }
    }
    (None, text.to_string())
}

/// MD 预览态任务勾选翻转结果（Phase 3b A5 单源）：
/// 新源文本 + 翻转字符在原文中的字符（Unicode 标
/// 量）偏移 + 翻后勾选态。消费方据 flip_at 同步平
/// 台侧派生面（iOS runs 同位改写），据 done 记
/// Diag，不再各自从文本反推。
#[derive(Clone, PartialEq, Debug)]
pub struct MdTaskToggle {
    pub text: String,
    pub flip_at: usize,
    pub done: bool,
}

/// 逐层剥引用前缀（core quote_strip 同规：每层 ≤3
/// 空格 + `>` + 可选一空格），返回余文与已消费字
/// 符数。双端旧扫描各持一份且不设空格上限——
/// `    > - [ ]` 在解析面是缩进代码、非引用任务，
/// 旧扫描误计；现取 core 口径不剥。
fn quote_stripped_all(line: &str) -> (String, usize) {
    let mut cur = line.to_string();
    let mut used = 0usize;
    while let Some(s) = quote_strip(&cur) {
        used += cur.chars().count() - s.chars().count();
        cur = s;
    }
    (cur, used)
}

/// 任务行勾选字符在（引用剥后）行内的字符偏移；
/// 非任务行 None。判定直用解析原语 list_marker +
/// task_split，不另立文法：缩进 ≤3、子弹 -/*/+ 或
/// 有序 ASCII 数字 ≤9 位 + `./)`、标记后一空格/
/// 制表符，内容以 `[ ]`/`[x]`/`[X]` 起首（后接空
/// 格、NBSP、制表符、正文或行尾均认，task_split
/// 口径）。有序 N>1 仅在块边界成项（num==1 恒可
/// 打断段落，interrupts_paragraph 同界）。
fn task_marker_offset(
    inner: &str,
    ordered_at_boundary: bool,
) -> Option<usize> {
    let (marker, content) = list_marker(inner)?;
    if let Marker::Ordered(num, _) = marker {
        if num != 1 && !ordered_at_boundary {
            return None;
        }
    }
    let (checked, _) = task_split(&content);
    checked?;
    // content 恒为 inner 后缀，勾选字符在 `[` 后一位。
    Some(inner.chars().count() - content.chars().count() + 1)
}

/// 本行之后是否为块边界（有序 N>1 成项门喂值）：
/// 空行、引用行、ATX 标题行、分隔线行之后恒为
/// 边界；列表标记行仅在自身成项时置边界（子弹
/// 恒成项、有序 num==1 或已在边界才成项——段落
/// 续行吸收的 `2.` 不是列表、其后 `3.` 仍是段
/// 落文本，旧 iOS 扫描无条件置边界误计、旧 Web
/// 扫描从不置边界漏计有序续项，现取 core 口
/// 径）；纯文本续行不是。标题/分隔线直用
/// atx_heading/is_thematic_break——旧双端以 `#`
/// 起首/全 `-` 近似，`#无空格`、`#######` 误置
/// 边界、`- - -`/`***` 漏置，现取 core 口径。
fn is_block_boundary_line(
    inner: &str,
    used: usize,
    ordered_at_boundary: bool,
) -> bool {
    if used > 0
        || inner.trim().is_empty()
        || atx_heading(inner).is_some()
        || is_thematic_break(inner)
    {
        return true;
    }
    match list_marker(inner) {
        Some((Marker::Bullet(_), _)) => true,
        Some((Marker::Ordered(num, _), _)) => {
            num == 1 || ordered_at_boundary
        }
        None => false,
    }
}

/// 脚注定义行判定（与 extract_footnotes def_line 同
/// 规：≤3 空格 + `[^label]:`，label 非空无空白/]）。
/// 翻转扫描跳过定义区：脚注体呈现归文末脚注区、序
/// 号与源行序不一致，区内任务形计入会错位误翻——
/// 收窄为 miss 不误翻（近似面收窄，2026-12-08）。
fn is_footnote_def_line(inner: &str) -> bool {
    let sp = leading_spaces(inner);
    if sp > 3 {
        return false;
    }
    let Some(rest) = inner[sp..].strip_prefix("[^") else {
        return false;
    };
    let Some(close) = rest.find("]:") else {
        return false;
    };
    let label = &rest[..close];
    !label.is_empty()
        && !label.chars().any(|c| c.is_whitespace() || c == ']')
}

/// 脚注定义续行（extract_footnotes continuation 同
/// 规：制表符起首或 ≥2 空格缩进）。
fn is_footnote_continuation(inner: &str) -> bool {
    inner.starts_with('\t') || leading_spaces(inner) >= 2
}

/// MD 预览态任务勾选翻转单源（Phase 3b A5：Web
/// `md_toggle_task_text` 与 iOS `toggleMdTaskItem`
/// 行扫描副本下沉至此，双端删副本）：在源文本中
/// 按解析树先序（= 源文本行序）找到第 `ordinal`
/// 个任务标记，只翻标记字符一位（`[ ]`→`[x]`、
/// `[x]`/`[X]`→`[ ]`）；序号越界或非任务源返回
/// None。围栏（fence_start/fence_close 原语，含引
/// 用内围栏）与块级 `$$` 独占行区内的伪任务行不
/// 计。分叉裁定（双端旧扫描互异处一律取 core 解
/// 析口径）：无空格/NBSP/制表符尾随的任务形计入
/// （iOS 旧漏计）；有序续项 1./2./3. 逐项计入
/// （Web 旧边界口径只计首项）；围栏缩进 ≤3、反
/// 引号围栏 info 含反引号不成围栏、波浪围栏
/// info 含 `~~~` 仍成围栏（旧双端 trim+自闭合近
/// 似）；`$$x` 起行不入数学区（仅 `$$` 独占行，
/// 与块级公式接管形同界）；有序数字只认 ASCII
/// （iOS 旧 isNumber 认全角等）；引用剥层每层
/// ≤3 空格（旧双端无上限）。近似面收窄
/// （2026-12-08）：脚注定义区（定义行+缩进续行）
/// 整区跳过不计（呈现归文末、序号错位面 miss 不
/// 误翻）；setext `===` 下划线置块边界（其后有序
/// N>1 成项，与解析面标题后成列表同界）；列表语境
/// 内 ≥4 缩进子任务计入（parse_md_list 缩进子列表
/// 同界，旧扫描漏计致后续序号错位），段落语境
/// ≥4 缩进仍是代码行不计。
pub fn md_toggle_task(
    text: &str,
    ordinal: usize,
) -> Option<MdTaskToggle> {
    let mut seen = 0usize;
    let mut pos = 0usize;
    let mut fence: Option<(char, usize)> = None;
    let mut in_math = false;
    let mut in_footnote = false;
    let mut in_list = false;
    let mut prev_para = false;
    let mut block_boundary = true;
    for line in text.split('\n') {
        let (inner, used) = quote_stripped_all(line);
        if let Some((fc, flen)) = fence {
            if fence_close(&inner, fc, flen) {
                fence = None;
            }
            block_boundary = true;
            prev_para = false;
        } else if in_math {
            if inner.trim() == "$$" {
                in_math = false;
            }
            block_boundary = true;
            prev_para = false;
        } else if in_footnote
            && is_footnote_continuation(&inner)
        {
            // 脚注续行整行跳过（区内任务形不计）。
            block_boundary = true;
            prev_para = false;
        } else if let Some((fc, flen, _)) = fence_start(&inner) {
            in_footnote = false;
            fence = Some((fc, flen));
            block_boundary = true;
            prev_para = false;
        } else if inner.trim() == "$$" {
            in_footnote = false;
            in_math = true;
            block_boundary = true;
            prev_para = false;
        } else if is_footnote_def_line(&inner) {
            in_footnote = true;
            block_boundary = true;
            prev_para = false;
            in_list = false;
        } else {
            in_footnote = false;
            // 深缩进子任务：列表语境内 ≥4 缩进剥至
            // 标记面判定（偏移按剥离量折算）；语境外
            // 不剥（代码行负对照保留）。
            let deep = in_list && leading_spaces(&inner) >= 4;
            let (cand, cand_off) = if deep {
                let sp = leading_spaces(&inner);
                (inner[sp..].to_string(), sp)
            } else {
                (inner.clone(), 0)
            };
            if let Some(off) =
                task_marker_offset(&cand, block_boundary || deep)
            {
                if seen == ordinal {
                    let at = pos + used + cand_off + off;
                    let mut cs: Vec<char> =
                        text.chars().collect();
                    let done = cs[at] == ' ';
                    cs[at] = if done { 'x' } else { ' ' };
                    return Some(MdTaskToggle {
                        text: cs.into_iter().collect(),
                        flip_at: at,
                        done,
                    });
                }
                seen += 1;
            }
            // setext 下划线（=== 形，--- 已由 thematic
            // 覆盖）：前行段落时本行成标题、置边界。
            let setext = prev_para
                && !inner.trim().is_empty()
                && inner.trim().chars().all(|c| c == '=');
            in_list = list_marker(&cand).is_some()
                || (in_list
                    && (leading_spaces(&inner) >= 2
                        || inner.starts_with('\t')));
            prev_para = !inner.trim().is_empty()
                && !setext
                && list_marker(&inner).is_none()
                && atx_heading(&inner).is_none()
                && !is_thematic_break(&inner);
            block_boundary = setext
                || is_block_boundary_line(
                    &inner,
                    used,
                    block_boundary,
                );
        }
        pos += line.chars().count() + 1;
    }
    None
}

fn parse_md_list(
    lines: &[&str],
    bases: &[usize],
    start: usize,
    first: &Marker,
    ctx: &mut InlineCtx,
) -> (MdBlock, usize) {
    let ordered = matches!(first, Marker::Ordered(..));
    let start_num = match first {
        Marker::Ordered(num, _) => *num,
        _ => 1,
    };
    let same_kind = |m: &Marker| -> bool {
        match (first, m) {
            (Marker::Bullet(a), Marker::Bullet(b)) => a == b,
            (Marker::Ordered(_, a), Marker::Ordered(_, b)) => a == b,
            _ => false,
        }
    };
    let mut items: Vec<MdItem> = Vec::new();
    let mut i = start;
    while i < lines.len() {
        match list_marker(lines[i]) {
            Some((m, content)) if same_kind(&m) => {
                let mut text = content;
                // 项文本行账：(text 内行首偏移, 全文行首
                // 偏移)——首行 content 恒为源行后缀；续行
                // 以 trim_start 拼入、按剥离量折算。task_
                // split 的前缀剥离在组装后统一平移（见下）。
                let mut item_lines: Vec<(usize, usize)> =
                    vec![(
                        0,
                        bases[i]
                            + (lines[i].chars().count()
                                - text.chars().count()),
                    )];
                let mut sub: Vec<MdBlock> = Vec::new();
                let mut j = i + 1;
                while j < lines.len() {
                    let l = lines[j];
                    if l.trim().is_empty() {
                        break;
                    }
                    let indented = l.starts_with("  ") || l.starts_with('\t');
                    if !indented {
                        break;
                    }
                    let stripped = l.trim_start();
                    if list_marker(stripped).is_some() {
                        // 缩进列表行 = 嵌套子列表：连续的缩进
                        // 行整体去缩进后递归解析（marked 口径）。
                        let mut sublines: Vec<&str> = Vec::new();
                        let mut sub_bases: Vec<usize> = Vec::new();
                        while j < lines.len() {
                            let sl = lines[j];
                            if sl.trim().is_empty()
                                || !(sl.starts_with("  ") || sl.starts_with('\t'))
                            {
                                break;
                            }
                            let s = sl.trim_start();
                            sub_bases.push(
                                bases[j]
                                    + (sl.chars().count()
                                        - s.chars().count()),
                            );
                            sublines.push(s);
                            j += 1;
                        }
                        sub.extend(parse_md_blocks(
                            &sublines, &sub_bases, ctx,
                        ));
                    } else if fence_start(stripped).is_some()
                        || stripped.starts_with('>')
                    {
                        // R7：项内块级内容——缩进围栏/引用
                        // 整体去缩进递归进 sub（与子列表同
                        // 路；此前被当续行文本拼入行内）。
                        // 围栏收集允许中间空行、收到闭合
                        // 为止；引用只收连续 > 行。
                        let fence = fence_start(stripped);
                        let mut sublines: Vec<&str> =
                            Vec::new();
                        let mut sub_bases: Vec<usize> =
                            Vec::new();
                        while j < lines.len() {
                            let sl = lines[j];
                            if sl.trim().is_empty() {
                                if fence.is_some() {
                                    // 围栏内空行：源行即空行，
                                    // 基址取其行首（无内容可
                                    // 定位，公式不落此行）。
                                    sub_bases.push(bases[j]);
                                    sublines.push("");
                                    j += 1;
                                    continue;
                                }
                                break;
                            }
                            if !(sl.starts_with("  ")
                                || sl.starts_with('\t'))
                            {
                                break;
                            }
                            let s = sl.trim_start();
                            if fence.is_none()
                                && !s.starts_with('>')
                            {
                                break;
                            }
                            sub_bases.push(
                                bases[j]
                                    + (sl.chars().count()
                                        - s.chars().count()),
                            );
                            sublines.push(s);
                            j += 1;
                            if let Some((fc, flen, _)) = fence {
                                if fence_close(s, fc, flen) {
                                    break;
                                }
                            }
                        }
                        sub.extend(parse_md_blocks(
                            &sublines, &sub_bases, ctx,
                        ));
                    } else {
                        item_lines.push((
                            text.chars().count() + 1,
                            bases[j]
                                + (l.chars().count()
                                    - stripped.chars().count()),
                        ));
                        text.push('\n');
                        text.push_str(stripped);
                        j += 1;
                    }
                }
                let (checked, item_text) = task_split(&text);
                // task 前缀剥离使 item_text 相对 text 整体
                // 左移 prefix_len：首行单元侧恒 0、全文侧
                // 前移 prefix_len；续行单元侧同量平移。
                let prefix_len = text.chars().count()
                    - item_text.chars().count();
                let item_map: Vec<(usize, usize)> = item_lines
                    .iter()
                    .enumerate()
                    .map(|(k, (u, r))| {
                        if k == 0 {
                            (0, r + prefix_len)
                        } else {
                            (u - prefix_len, *r)
                        }
                    })
                    .collect();
                let mut segs = parse_inlines(&item_text, ctx);
                remap_seg_ranges(&mut segs, &item_map);
                items.push(MdItem {
                    checked,
                    segs,
                    sub,
                });
                i = j;
            }
            _ => {
                // R6 loose：空行后紧跟同类列表行则续
                // 并为同一列表（marked loose 口径；有
                // 序列表编号因此不断行）。异类/非列表
                // 行仍结束本列表。
                if lines[i].trim().is_empty() {
                    let mut k = i;
                    while k < lines.len()
                        && lines[k].trim().is_empty()
                    {
                        k += 1;
                    }
                    if k < lines.len() {
                        if let Some((m, _)) =
                            list_marker(lines[k])
                        {
                            if same_kind(&m) {
                                i = k;
                                continue;
                            }
                        }
                    }
                }
                break;
            }
        }
    }
    (
        MdBlock::List {
            ordered,
            start: start_num,
            items,
        },
        i,
    )
}

/// 块解析：bases[k] = lines[k] 首字符在 parse_md_document
/// 输入全文中的字符偏移，与 lines 同长同序（调用方恒保
/// 证）。各块的行内解析经 remap_seg_ranges 把 Math 源区
/// 间折回全文坐标。
fn parse_md_blocks(
    lines: &[&str],
    bases: &[usize],
    ctx: &mut InlineCtx,
) -> Vec<MdBlock> {
    let n = lines.len();
    let mut blocks: Vec<MdBlock> = Vec::new();
    let mut i = 0;
    while i < n {
        let line = lines[i];
        if line.trim().is_empty() {
            i += 1;
            continue;
        }
        // C-28 缩进代码块：≥4 空格（或 1 tab）缩进的连续行
        // （marked 口径：缩进代码不能中断段落，故仅块首判
        // 定；段内缩进行由段落收集作续行）。空行可夹在块
        // 内，尾部空行裁掉；每行剥 4 空格 / 1 tab。
        if is_code_indented(line) {
            let mut code_lines: Vec<String> = Vec::new();
            while i < n {
                let l = lines[i];
                if l.trim().is_empty() {
                    code_lines.push(String::new());
                    i += 1;
                    continue;
                }
                if is_code_indented(l) {
                    code_lines.push(dedent4(l));
                    i += 1;
                    continue;
                }
                break;
            }
            while code_lines.last().is_some_and(|s| s.is_empty()) {
                code_lines.pop();
            }
            if !code_lines.is_empty() {
                blocks.push(MdBlock::Code {
                    lang: None,
                    code: code_lines.join("\n"),
                });
                continue;
            }
        }
        // 围栏代码（闭合可缺省，未闭合取到段尾）
        if let Some((fc, flen, info)) = fence_start(line) {
            let mut j = i + 1;
            let mut code_lines: Vec<&str> = Vec::new();
            while j < n {
                if fence_close(lines[j], fc, flen) {
                    break;
                }
                code_lines.push(lines[j]);
                j += 1;
            }
            let lang =
                crate::inline_atom::normalize_code_lang(Some(&info));
            blocks.push(MdBlock::Code {
                lang,
                code: code_lines.join("\n"),
            });
            i = if j < n { j + 1 } else { j };
            continue;
        }
        // 块级公式围栏（$$ 独占行成对）：与代码围栏同层
        // 原子消费。此前 $$ 围栏对只经段落收集 + 整段
        // split_math 单式匹配成块，围栏内含空行时段落
        // 收集按空行断段、围栏对被撕成字面 $$ 段——斜
        // 杠公式块的产出形 $$\n\n$$ 正中此形态，含空行
        // 的多行公式同病。接管条件钉死：整段围栏文本
        // 经 split_math 恰切成单个 display 公式段才成
        // Math 块；未闭合 / 段内另有公式外内容时不接
        // 管、落回段落原路（与此前行为逐字一致）。
        if line.trim() == "$$" {
            let mut j = i + 1;
            let mut close = None;
            while j < n {
                if lines[j].trim() == "$$" {
                    close = Some(j);
                    break;
                }
                j += 1;
            }
            if let Some(cl) = close {
                let joined = lines[i..=cl].join("\n");
                if let [MathSegment::Math {
                    tex,
                    display: true,
                }] = split_math(&joined).as_slice()
                {
                    blocks.push(MdBlock::Math {
                        tex: tex.clone(),
                    });
                    i = cl + 1;
                    continue;
                }
            }
        }
        // 引用 / Callout（含懒续行）
        if quote_strip(line).is_some() {
            let mut inner: Vec<String> = Vec::new();
            let mut inner_bases: Vec<usize> = Vec::new();
            let mut j = i;
            while j < n {
                if let Some(s) = quote_strip(lines[j]) {
                    // s 恒为源行后缀：基址按剥离量折算。
                    inner_bases.push(
                        bases[j]
                            + (lines[j].chars().count()
                                - s.chars().count()),
                    );
                    inner.push(s);
                    j += 1;
                } else if !lines[j].trim().is_empty()
                    && !inner
                        .last()
                        .map(|s| s.trim().is_empty())
                        .unwrap_or(true)
                    && !interrupts_paragraph(lines[j])
                {
                    // 懒续行：整行入内，基址即行首。
                    inner_bases.push(bases[j]);
                    inner.push(lines[j].to_string());
                    j += 1;
                } else {
                    break;
                }
            }
            blocks.push(md_quote_block(inner, inner_bases, ctx));
            i = j;
            continue;
        }
        // ATX 标题
        if let Some((level, text, col)) = atx_heading(line) {
            let mut segs = parse_inlines(&text, ctx);
            remap_seg_ranges(&mut segs, &[(0, bases[i] + col)]);
            blocks.push(MdBlock::Heading {
                level,
                segs,
                start: bases[i],
                end: bases[i] + line.chars().count(),
                body_start: bases[i] + col,
                body_end: bases[i] + col + text.chars().count(),
            });
            i += 1;
            continue;
        }
        // 表格
        if line.contains('|') && i + 1 < n {
            if let Some(align) = table_aligns(line, lines[i + 1]) {
                // 单元格解析后按格首列 + 左 trim 量把
                // Math 区间折回全文坐标（单行映射）。
                let mut parse_cell = |row_base: usize,
                                  col: usize,
                                  c: &str|
                 -> Vec<InlineSeg> {
                    let cell = c.trim();
                    let mut segs = parse_inlines(cell, ctx);
                    let root = row_base + col
                        + (c.chars().count()
                            - c.trim_start().chars().count());
                    remap_seg_ranges(&mut segs, &[(0, root)]);
                    segs
                };
                let head_cells = split_table_row_spans(line);
                let width = head_cells.len();
                let head: Vec<Vec<InlineSeg>> = head_cells
                    .iter()
                    .map(|(col, c)| parse_cell(bases[i], *col, c))
                    .collect();
                let mut rows: Vec<Vec<Vec<InlineSeg>>> = Vec::new();
                let mut j = i + 2;
                while j < n && !lines[j].trim().is_empty() {
                    let mut cells: Vec<Vec<InlineSeg>> =
                        split_table_row_spans(lines[j])
                            .iter()
                            .map(|(col, c)| {
                                parse_cell(bases[j], *col, c)
                            })
                            .collect();
                    cells.truncate(width);
                    while cells.len() < width {
                        cells.push(Vec::new());
                    }
                    rows.push(cells);
                    j += 1;
                }
                blocks.push(MdBlock::Table { head, align, rows });
                i = j;
                continue;
            }
        }
        // 分隔线
        if is_thematic_break(line) {
            blocks.push(MdBlock::Divider);
            i += 1;
            continue;
        }
        // 列表
        if let Some((marker, _)) = list_marker(line) {
            let (list, j) =
                parse_md_list(lines, bases, i, &marker, ctx);
            blocks.push(list);
            i = j;
            continue;
        }
        // 段落收集（setext 下划线行在此吸收为标题）
        let mut para_lines: Vec<&str> = vec![line];
        let mut setext: Option<u8> = None;
        let mut j = i + 1;
        while j < n {
            let l = lines[j];
            if l.trim().is_empty() {
                break;
            }
            if let Some(lv) = setext_level(l) {
                setext = Some(lv);
                j += 1;
                break;
            }
            if interrupts_paragraph(l) {
                break;
            }
            if l.contains('|') && j + 1 < n && table_aligns(l, lines[j + 1]).is_some()
            {
                break;
            }
            para_lines.push(l);
            j += 1;
        }
        let text = para_lines.join("\n");
        // 段落行账：text 由 para_lines 以 '\n' 拼接，单元
        // 行首按各行字符数累计，全文侧取各行 bases。
        let para_map: Vec<(usize, usize)> = {
            let mut map = Vec::with_capacity(para_lines.len());
            let mut u = 0usize;
            for (k, pl) in para_lines.iter().enumerate() {
                map.push((u, bases[i + k]));
                u += pl.chars().count() + 1;
            }
            map
        };
        match setext {
            Some(lv) => {
                let mut segs = parse_inlines(&text, ctx);
                remap_seg_ranges(&mut segs, &para_map);
                blocks.push(MdBlock::Heading {
                    level: lv,
                    segs,
                    start: bases[i],
                    // j 已越过下划线行（j-1），end = 其行尾
                    end: bases[j - 1] + lines[j - 1].chars().count(),
                    body_start: bases[i],
                    body_end: bases[i + para_lines.len() - 1]
                        + para_lines[para_lines.len() - 1].chars().count(),
                });
            }
            None => {
                // 独占段落的块级公式 → Math 块（居中成块）。
                let trimmed = text.trim();
                match split_math(trimmed).as_slice() {
                    [MathSegment::Math { tex, display: true }] => {
                        blocks.push(MdBlock::Math { tex: tex.clone() });
                    }
                    _ => {
                        let mut segs = parse_inlines(&text, ctx);
                        remap_seg_ranges(&mut segs, &para_map);
                        blocks.push(MdBlock::Para { segs });
                    }
                }
            }
        }
        i = j;
    }
    blocks
}

/// 文档级解析结果：块序列 + C-28 解析面计数（引用式
/// 链接数 / 原始 HTML 标签数，供调用方量测层落 Diag）。
pub struct MdParseOutcome {
    pub blocks: Vec<MdBlock>,
    pub ref_links_used: usize,
    pub html_tags_used: usize,
}

/// 文档级解析：先抽脚注定义，块序列解析后把已引用定义组装为
/// 脚注区（定义顺序）。未引用定义：原版 preprocess 把原文回填
/// 文末后，marked 的词法会把 `[^x]: 单token` 形整行当作链接
/// 定义吞掉（不渲染），正文含空白时才以字面段落出现（双边
/// 预言机实测 U1/U2）——此处按同一口径分流。
pub fn parse_md_document(text: &str) -> Vec<MdBlock> {
    parse_md_document_counted(text).blocks
}

pub fn parse_md_document_counted(text: &str) -> MdParseOutcome {
    // 导出文件头 UTF-8 BOM（线 AO 编码可探测）：
    // 解析入口剥离、回读等价（BOM 非内容）。
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    let (kept, defs, fn_line_map) = extract_footnotes(text);
    // C-28：链接引用定义在脚注定义抽走后抽取（定义行不渲染）
    let (kept, link_defs, link_line_map) = extract_link_defs(&kept);
    let mut ctx = InlineCtx::empty();
    for (idx, d) in defs.iter().enumerate() {
        ctx.def_map.insert(d.label.to_lowercase(), idx);
    }
    ctx.defs = defs;
    for (label, href) in link_defs {
        ctx.link_defs.insert(label, href);
    }
    // 顶层行基址：原文各行行首字符偏移，经脚注抽取与链
    // 接定义抽取两层行映射组合落到剩余行（Math 源区间
    // 折算回 parse_md_document 输入全文坐标）。
    let orig_starts: Vec<usize> = {
        let mut v = Vec::new();
        let mut acc = 0usize;
        for l in text.split('\n') {
            v.push(acc);
            acc += l.chars().count() + 1;
        }
        v
    };
    let lines: Vec<&str> = kept.split('\n').collect();
    let bases: Vec<usize> = (0..lines.len())
        .map(|k| orig_starts[fn_line_map[link_line_map[k]]])
        .collect();
    let mut blocks = parse_md_blocks(&lines, &bases, &mut ctx);
    // C-28 新解析面计数（引用式链接数 / 原始 HTML 标签数）
    // 随结果带出，由调用方取走落 Diag——解析层不直调 diag。
    let ref_links_used = ctx.ref_links_used;
    let html_tags_used = ctx.html_tags_used;
    let mut fn_items: Vec<FnItem> = Vec::new();
    let mut unused: Vec<String> = Vec::new();
    for (idx, def) in ctx.defs.iter().enumerate() {
        match ctx.ref_ids.get(&idx) {
            Some(ref_ids) => {
                let mut ectx = InlineCtx::empty();
                let blines: Vec<&str> = def.body.split('\n').collect();
                let body_blocks = if def.body.trim().is_empty() {
                    Vec::new()
                } else {
                    parse_md_blocks(
                        &blines,
                        &def.body_line_bases,
                        &mut ectx,
                    )
                };
                fn_items.push(FnItem {
                    id: def.id.clone(),
                    ref_ids: ref_ids.clone(),
                    blocks: body_blocks,
                });
            }
            None => {
                // marked 链接定义吞行口径：不渲染（组件层记 RENDER 日志）
                let first_body = def.body.lines().next().unwrap_or("");
                if first_body.chars().any(|c| c.is_whitespace()) {
                    unused.push(def.original.clone());
                }
            }
        }
    }
    if !fn_items.is_empty() {
        blocks.push(MdBlock::Footnotes { items: fn_items });
    }
    for u in unused {
        blocks.push(MdBlock::Para {
            segs: vec![InlineSeg::Text(u)],
        });
    }
    MdParseOutcome {
        blocks,
        ref_links_used,
        html_tags_used,
    }
}

/// 该 md 源文本渲染成块级预览（.md-preview.block）而非行内
/// 预览：parse 后不止一个块，或唯一的块不是普通段落。与
/// MdPreview 的分支判定同源，供编辑器块流决定尾随空段
/// （原版 ensureTrailingParagraphBlock 只跟块级预览）。
pub fn md_is_block_preview(text: &str) -> bool {
    let blocks = parse_md_document(text);
    !(blocks.len() == 1 && matches!(blocks[0], MdBlock::Para { .. }))
}

#[cfg(test)]
mod md_render_tests {
    use super::*;

    #[test]
    fn tag_spans_grammar_matches_card_scan() {
        // 与卡面 scan_tags / 原生 HashtagScan 逐字同口径：
        // 任意位置 # + 标签字符（CJK/字母数字/_/-）。
        assert_eq!(tag_spans("周末 #露营 好天气"), vec![(3, 6)]);
        assert_eq!(tag_spans("#独行"), vec![(0, 3)]);
        assert_eq!(tag_spans("trip #travel2024 end"), vec![(5, 16)]);
        assert_eq!(tag_spans("a#b_c-d 两枚 #其二"), vec![(1, 7), (11, 14)]);
        // 分段拼接形（§75 病史）：拼接后的全文扫描命中完整值。
        assert_eq!(tag_spans("#爬山 笔记"), vec![(0, 3)]);
        // 负对照：孤立 #、# 后空格（标题前缀形）、## 首井。
        assert_eq!(tag_spans("价格 # 5 元"), Vec::<(usize, usize)>::new());
        assert_eq!(tag_spans("# 标题"), Vec::<(usize, usize)>::new());
        assert_eq!(tag_spans("##双井"), vec![(1, 4)]);
        assert_eq!(tag_spans(""), Vec::<(usize, usize)>::new());
        assert_eq!(tag_spans("无标签纯文本"), Vec::<(usize, usize)>::new());
    }

    /// A5 翻转单源：基本形、序号、勾选字符与负对照
    /// （非任务形恒 None、不误翻）。flip_at/done 随
    /// 结果出，消费方不反推。
    #[test]
    fn md_toggle_task_basic_and_negative() {
        let out = md_toggle_task("- [ ] 买菜", 0).unwrap();
        assert_eq!(out.text, "- [x] 买菜");
        assert_eq!(out.flip_at, 3);
        assert!(out.done);
        let out = md_toggle_task(&out.text, 0).unwrap();
        assert_eq!(out.text, "- [ ] 买菜");
        assert!(!out.done);
        // [X] 翻回空格；整项恰为标记本身亦成任务。
        assert_eq!(md_toggle_task("- [X] 甲", 0).unwrap().text, "- [ ] 甲");
        assert_eq!(md_toggle_task("- [ ]", 0).unwrap().text, "- [x]");
        // */+ 子弹与缩进 ≤3 认、≥4 不认（代码行）。
        assert_eq!(md_toggle_task("* [ ] 甲", 0).unwrap().text, "* [x] 甲");
        assert_eq!(md_toggle_task("+ [x] 甲", 0).unwrap().text, "+ [ ] 甲");
        assert_eq!(
            md_toggle_task("   - [ ] 甲", 0).unwrap().text,
            "   - [x] 甲"
        );
        assert!(md_toggle_task("    - [ ] 甲", 0).is_none());
        // 负对照：普通列表、[]、[o]、双空格内容、序号越界。
        assert!(md_toggle_task("- 普通", 0).is_none());
        assert!(md_toggle_task("- [] 甲", 0).is_none());
        assert!(md_toggle_task("- [o] 甲", 0).is_none());
        assert!(md_toggle_task("-  [ ] 甲", 0).is_none());
        assert!(md_toggle_task("- [ ] 甲", 1).is_none());
        assert!(md_toggle_task("", 0).is_none());
        // flip_at 为标量偏移：星平面 + 组合记号在前不漂移。
        let src = "😀 e\u{301}\n- [ ] 甲";
        let out = md_toggle_task(src, 0).unwrap();
        assert_eq!(out.flip_at, src.chars().count() - 4);
        assert_eq!(out.text, "😀 e\u{301}\n- [x] 甲");
    }

    /// A5 分叉裁定·勾选字符尾随：task_split 口径——
    /// `[ ]` 后接正文/NBSP/制表符均计入（iOS 旧扫描
    /// 只认空格尾随或整项标记，呈现有勾选而点之
    /// miss/错位）；翻转只动标记一位、尾随逐字保留。
    #[test]
    fn md_toggle_task_marker_tail_fork() {
        assert_eq!(
            md_toggle_task("- [ ]探针", 0).unwrap().text,
            "- [x]探针"
        );
        assert_eq!(
            md_toggle_task("- [ ]\u{a0}甲", 0).unwrap().text,
            "- [x]\u{a0}甲"
        );
        assert_eq!(
            md_toggle_task("- [x]\t甲", 0).unwrap().text,
            "- [ ]\t甲"
        );
        // 无空格伪任务不吞序号：其后真任务序号顺延一位。
        let src = "- [ ]无空格\n- [ ] 乙";
        assert_eq!(
            md_toggle_task(src, 1).unwrap().text,
            "- [ ]无空格\n- [x] 乙"
        );
    }

    /// A5 分叉裁定·序号口径：有序续项逐项计入（Web
    /// 旧边界口径列表行不置边界、2./3. 恒漏计）；段
    /// 落续行里的 N>1 不计、1. 打断段落计；标题/分
    /// 隔线边界取 atx/thematic 原语（#无空格不置、
    /// - - - 置）；有序数字只认 ASCII（iOS 旧
    /// isNumber 认全角）。
    #[test]
    fn md_toggle_task_ordinal_fork() {
        let src = "1. [ ] 甲\n2. [ ] 乙\n3. [x] 丙";
        assert_eq!(
            md_toggle_task(src, 1).unwrap().text,
            "1. [ ] 甲\n2. [x] 乙\n3. [x] 丙"
        );
        assert_eq!(
            md_toggle_task(src, 2).unwrap().text,
            "1. [ ] 甲\n2. [ ] 乙\n3. [ ] 丙"
        );
        // 子弹后有序 N>1 成新列表、计入。
        assert_eq!(
            md_toggle_task("- [ ] 甲\n2. [ ] 乙", 1).unwrap().text,
            "- [ ] 甲\n2. [x] 乙"
        );
        // 负对照：段落续行 2. 不计，其后 1. 为序 0。
        let src = "段落\n2. [ ] 伪\n1. [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "段落\n2. [ ] 伪\n1. [x] 真"
        );
        assert!(md_toggle_task(src, 1).is_none());
        // 负对照：段落吸收的 2. 后 3. 仍是段落文本、
        // 不计且不吞其后真任务序号（旧 iOS 误计）。
        let src = "段落\n2. [ ] 伪\n3. [ ] 亦伪\n\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "段落\n2. [ ] 伪\n3. [ ] 亦伪\n\n- [x] 真"
        );
        // 边界原语：真标题/间隔分隔线后 2. 计入；
        // #无空格只是段落、其后 2. 不计（负对照）。
        assert_eq!(
            md_toggle_task("# 题\n2. [ ] 甲", 0).unwrap().text,
            "# 题\n2. [x] 甲"
        );
        assert_eq!(
            md_toggle_task("- - -\n2. [ ] 甲", 0).unwrap().text,
            "- - -\n2. [x] 甲"
        );
        assert!(md_toggle_task("#无空格\n2. [ ] 甲", 0).is_none());
        assert!(md_toggle_task("####### 题\n2. [ ] 甲", 0).is_none());
        // 全角数字非有序标记（负对照），不吞序号。
        let src = "２. [ ] 伪\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "２. [ ] 伪\n- [x] 真"
        );
    }

    /// A5 分叉裁定·围栏/数学跳过：fence_start/
    /// fence_close 原语（缩进 ≤3、info 含反引号不成
    /// 围栏、波浪 info 含 ~~~ 仍成围栏、闭行缩进
    /// ≤3 且只 trim 尾）；$$ 仅独占行入区（$$x 起
    /// 行不入，旧双端 starts_with 误入）；引用内围
    /// 栏/任务同界，引用剥层每层 ≤3 空格。
    #[test]
    fn md_toggle_task_fence_math_quote_fork() {
        // 围栏内伪任务不计（双端旧形共同口径保留）。
        let src = "- [ ] 甲\n```\n- [ ] 伪\n```\n- [ ] 乙";
        assert_eq!(
            md_toggle_task(src, 1).unwrap().text,
            "- [ ] 甲\n```\n- [ ] 伪\n```\n- [x] 乙"
        );
        let src = "~~~\n- [ ] 伪\n~~~\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "~~~\n- [ ] 伪\n~~~\n- [x] 真"
        );
        // 闭行须 ≥ 开长：短闭不关、长闭关。
        let src = "````\n- [ ] 伪\n```\n- [ ] 亦伪\n````\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "````\n- [ ] 伪\n```\n- [ ] 亦伪\n````\n- [x] 真"
        );
        // 负对照：4 缩进 ``` 非围栏（缩进代码），其后
        // 任务照常计入（旧双端 trim 近似误跳）。
        let src = "    ```\n- [ ] 甲\n    ```\n- [ ] 乙";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "    ```\n- [x] 甲\n    ```\n- [ ] 乙"
        );
        // 负对照：反引号围栏 info 含反引号不成围栏。
        let src = "```x``\n- [ ] 甲";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "```x``\n- [x] 甲"
        );
        // 波浪围栏 info 含 ~~~ 仍成围栏、区内不计
        // （旧双端自闭合近似误计）。
        assert!(md_toggle_task("~~~x~~~\n- [ ] 伪", 0).is_none());
        // 闭行 tab 缩进不关围栏（fence_close 同界）。
        assert!(
            md_toggle_task("```\n- [ ] 伪\n\t```\n- [ ] 亦伪", 0)
                .is_none()
        );
        // $$ 独占行区内不计；$$x 起行/$$x$$ 单行不入区。
        let src = "$$\n- [ ] 伪\n$$\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "$$\n- [ ] 伪\n$$\n- [x] 真"
        );
        assert_eq!(
            md_toggle_task("$$x\n- [ ] 甲\n$$", 0).unwrap().text,
            "$$x\n- [x] 甲\n$$"
        );
        assert_eq!(
            md_toggle_task("$$x$$\n- [ ] 甲", 0).unwrap().text,
            "$$x$$\n- [x] 甲"
        );
        // 引用内任务计入且偏移落准；引用内围栏跳过。
        assert_eq!(
            md_toggle_task("> > - [ ] 甲", 0).unwrap().text,
            "> > - [x] 甲"
        );
        let src = "> ```\n> - [ ] 伪\n> ```\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "> ```\n> - [ ] 伪\n> ```\n- [x] 真"
        );
        // 负对照：4 空格 + > 非引用（缩进代码），不计
        // 且不吞序号（旧双端剥层无上限误计）。
        let src = "    > - [ ] 伪\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "    > - [ ] 伪\n- [x] 真"
        );
    }

    /// 近似面收窄（2026-12-08）：脚注定义区跳过、
    /// setext 边界、深缩进子任务计入——错向恒落
    /// miss 不误翻、漏计面补齐不吞序号。
    #[test]
    fn md_toggle_task_approx_narrowing() {
        // 脚注定义行与缩进续行内任务形不计、不吞序
        // 号；定义区后真任务为序 0。
        let src = "[^1]: 注\n  - [ ] 伪\n\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "[^1]: 注\n  - [ ] 伪\n\n- [x] 真"
        );
        assert!(md_toggle_task(src, 1).is_none());
        // 引用内脚注定义同跳过。
        let src = "> [^1]: 注\n>   - [ ] 伪\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "> [^1]: 注\n>   - [ ] 伪\n- [x] 真"
        );
        // 负对照：脚注引用形 [^1] 非定义、其后任务
        // 照常计入。
        let src = "正文[^1]\n- [ ] 甲";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "正文[^1]\n- [x] 甲"
        );
        // setext === 标题后有序 N>1 成项计入；无前段
        // 落的 === 行不置边界（负对照，2. 仍段落续行
        // 口径不计）。
        assert_eq!(
            md_toggle_task("标题\n===\n2. [ ] 甲", 0)
                .unwrap()
                .text,
            "标题\n===\n2. [x] 甲"
        );
        assert!(md_toggle_task("===\n2. [ ] 甲", 0).is_none());
        // 深缩进子任务（列表语境 ≥4）计入且序号顺延；
        // 段落语境 ≥4 缩进仍代码行不计（负对照）。
        let src = "- [ ] 甲\n    - [ ] 子\n- [ ] 乙";
        assert_eq!(
            md_toggle_task(src, 1).unwrap().text,
            "- [ ] 甲\n    - [x] 子\n- [ ] 乙"
        );
        assert_eq!(
            md_toggle_task(src, 2).unwrap().text,
            "- [ ] 甲\n    - [ ] 子\n- [x] 乙"
        );
        let src = "段落\n    - [ ] 伪\n- [ ] 真";
        assert_eq!(
            md_toggle_task(src, 0).unwrap().text,
            "段落\n    - [ ] 伪\n- [x] 真"
        );
    }

    fn seg_dump(segs: &[InlineSeg]) -> String {
        segs.iter()
            .map(|s| match s {
                InlineSeg::Text(t) => format!("T({t:?})"),
                InlineSeg::Code(t) => format!("C({t:?})"),
                InlineSeg::Strong(c) => format!("B[{}]", seg_dump(c)),
                InlineSeg::Em(c) => format!("I[{}]", seg_dump(c)),
                InlineSeg::Underline(c) => format!("U[{}]", seg_dump(c)),
                InlineSeg::Del(t) => format!("D({t:?})"),
                InlineSeg::Highlight(t) => format!("H({t:?})"),
                InlineSeg::Sup(t) => format!("Sup({t:?})"),
                InlineSeg::Sub(t) => format!("Sub({t:?})"),
                InlineSeg::Link { href, children } => {
                    format!("A({href})[{}]", seg_dump(children))
                }
                InlineSeg::Image { src, alt } => format!("Img({src},{alt:?})"),
                InlineSeg::Wiki { target, label } => format!("W({target}|{label})"),
                InlineSeg::FootRef { id, ref_id, number } => {
                    format!("Fn({id},{ref_id},{number})")
                }
                InlineSeg::Math { tex, display, .. } => format!("M({tex},{display})"),
                InlineSeg::Atom { kind, callout_type, children, .. } => format!(
                    "Atom({kind},{})[{}]",
                    callout_type.as_deref().unwrap_or("-"),
                    seg_dump(children)
                ),
                InlineSeg::Break => "BR".to_string(),
            })
            .collect::<Vec<_>>()
            .join(" ")
    }

    fn block_dump(blocks: &[MdBlock]) -> String {
        blocks
            .iter()
            .map(|b| match b {
                MdBlock::Code { lang, code } => {
                    format!("Code({})[{code:?}]", lang.as_deref().unwrap_or("-"))
                }
                MdBlock::Heading { level, segs, .. } => {
                    format!("H{level}[{}]", seg_dump(segs))
                }
                MdBlock::Para { segs } => format!("P[{}]", seg_dump(segs)),
                MdBlock::Math { tex } => format!("MathBlk({tex})"),
                MdBlock::Quote { blocks } => {
                    format!("Q{{{}}}", block_dump(blocks))
                }
                MdBlock::Callout {
                    style,
                    title,
                    folding,
                    blocks,
                } => format!(
                    "Callout({style},{title:?},{}){{{}}}",
                    folding
                        .map(|c| format!("Some({c})"))
                        .unwrap_or_else(|| "None".into()),
                    block_dump(blocks)
                ),
                MdBlock::List {
                    ordered,
                    start,
                    items,
                } => {
                    let its: Vec<String> = items
                        .iter()
                        .map(|it| {
                            format!(
                                "({})[{}]sub{{{}}}",
                                it.checked
                                    .map(|c| c.to_string())
                                    .unwrap_or_else(|| "-".into()),
                                seg_dump(&it.segs),
                                block_dump(&it.sub)
                            )
                        })
                        .collect();
                    format!(
                        "List({},{})[{}]",
                        if *ordered { "ol" } else { "ul" },
                        start,
                        its.join(" ")
                    )
                }
                MdBlock::Table { head, align, rows } => {
                    let h: Vec<String> = head.iter().map(|c| seg_dump(c)).collect();
                    let r: Vec<String> = rows
                        .iter()
                        .map(|row| {
                            row.iter()
                                .map(|c| seg_dump(c))
                                .collect::<Vec<_>>()
                                .join("/")
                        })
                        .collect();
                    format!("Tbl({align:?})[{}]{{{}}}", h.join("/"), r.join(";"))
                }
                MdBlock::Divider => "HR".to_string(),
                MdBlock::Footnotes { items } => {
                    let its: Vec<String> = items
                        .iter()
                        .map(|it| {
                            format!(
                                "FnItem({},{:?}){{{}}}",
                                it.id,
                                it.ref_ids,
                                block_dump(&it.blocks)
                            )
                        })
                        .collect();
                    format!("Fns[{}]", its.join(" "))
                }
            })
            .collect::<Vec<_>>()
            .join(" | ")
    }

    fn dump(text: &str) -> String {
        block_dump(&parse_md_document(text))
    }

    /// Math 源区间收集器：递归全树（段落/标题/引用/标注/
    /// 列表项与子块/表格单元格/脚注体）按遍历序收集
    /// (start, end, tex, display)。
    fn math_ranges(
        blocks: &[MdBlock],
    ) -> Vec<(usize, usize, String, bool)> {
        fn walk_segs(
            segs: &[InlineSeg],
            out: &mut Vec<(usize, usize, String, bool)>,
        ) {
            for s in segs {
                match s {
                    InlineSeg::Math {
                        tex,
                        display,
                        start,
                        end,
                    } => out.push((*start, *end, tex.clone(), *display)),
                    InlineSeg::Strong(v)
                    | InlineSeg::Em(v)
                    | InlineSeg::Underline(v) => walk_segs(v, out),
                    InlineSeg::Link { children, .. } => {
                        walk_segs(children, out)
                    }
                    _ => {}
                }
            }
        }
        fn walk_blocks(
            blocks: &[MdBlock],
            out: &mut Vec<(usize, usize, String, bool)>,
        ) {
            for b in blocks {
                match b {
                    MdBlock::Para { segs }
                    | MdBlock::Heading { segs, .. } => {
                        walk_segs(segs, out)
                    }
                    MdBlock::Quote { blocks }
                    | MdBlock::Callout { blocks, .. } => {
                        walk_blocks(blocks, out)
                    }
                    MdBlock::List { items, .. } => {
                        for it in items {
                            walk_segs(&it.segs, out);
                            walk_blocks(&it.sub, out);
                        }
                    }
                    MdBlock::Table { head, rows, .. } => {
                        for c in head {
                            walk_segs(c, out);
                        }
                        for r in rows {
                            for c in r {
                                walk_segs(c, out);
                            }
                        }
                    }
                    MdBlock::Footnotes { items } => {
                        for it in items {
                            walk_blocks(&it.blocks, out);
                        }
                    }
                    _ => {}
                }
            }
        }
        let mut out = Vec::new();
        walk_blocks(blocks, &mut out);
        out
    }

    /// Math 源区间契约：逐段断言 [start,end) 切片逐字 =
    /// 定界符 + tex + 定界符；全部区间按 start 排序后两
    /// 两不重叠；同文两次解析结果恒等（往返恒等）。
    fn assert_math_contract(text: &str, expect: &[(&str, bool)]) {
        let chars: Vec<char> = text.chars().collect();
        let ranges = math_ranges(&parse_md_document(text));
        assert_eq!(
            ranges.len(),
            expect.len(),
            "Math 段数不符: {text:?} → {ranges:?}"
        );
        for ((start, end, tex, display), (etex, edisp)) in
            ranges.iter().zip(expect.iter())
        {
            assert_eq!(tex, etex, "tex 不符: {text:?}");
            assert_eq!(display, edisp, "display 不符: {text:?}");
            let d = if *display { "$$" } else { "$" };
            let want = format!("{d}{etex}{d}");
            let got: String = chars[*start..*end].iter().collect();
            assert_eq!(got, want, "切片逐字不符: {text:?}");
        }
        let mut sorted = ranges.clone();
        sorted.sort_by_key(|r| r.0);
        for w in sorted.windows(2) {
            assert!(
                w[0].1 <= w[1].0,
                "区间重叠: {text:?} → {sorted:?}"
            );
        }
        assert_eq!(
            ranges,
            math_ranges(&parse_md_document(text)),
            "往返不恒等: {text:?}"
        );
    }

    #[test]
    fn math_src_ranges_contract() {
        // 纯段落行内式
        assert_math_contract("前 $a+b$ 后", &[("a+b", false)]);
        // display 与行内同 tex：区间互异、逐字对齐
        let ranges =
            math_ranges(&parse_md_document("首 $$x$$ 与 $x$ 同行"));
        assert_eq!(
            ranges,
            vec![
                (2, 7, "x".to_string(), true),
                (10, 13, "x".to_string(), false),
            ]
        );
        assert_math_contract(
            "首 $$x$$ 与 $x$ 同行",
            &[("x", true), ("x", false)],
        );
        // 标题
        assert_math_contract("# 标 $h$ 题", &[("h", false)]);
        // 列表：续行式 + 任务前缀剥离平移
        assert_math_contract(
            "- 项 $a$\n  续 $b$ 行",
            &[("a", false), ("b", false)],
        );
        assert_math_contract("- [ ] 任务 $t$", &[("t", false)]);
        // 嵌套列表子项
        assert_math_contract("- 外\n  - 内 $z$", &[("z", false)]);
        // 引用（含嵌套引用）
        assert_math_contract(
            "> 引 $q$\n> > 嵌 $n$",
            &[("q", false), ("n", false)],
        );
        // Callout 体（bases[1..] 路）
        assert_math_contract("> [!NOTE]\n> 体 $c$ 文", &[("c", false)]);
        // 表格头/体单元格
        assert_math_contract(
            "| $h$ | b |\n| --- | --- |\n| $c$ | d |",
            &[("h", false), ("c", false)],
        );
        // Strong 嵌套
        assert_math_contract("**粗 $s$ 毕**", &[("s", false)]);
        // 脚注定义行在正文之前：抽取位移下定义体与正文
        // 两处区间都须逐字对齐（遍历序 = 正文先、脚注后）
        assert_math_contract(
            "[^1]: 注 $f$ 文\n\n正文[^1] 与 $b$",
            &[("b", false), ("f", false)],
        );
        // 链接定义位移：定义行抽走后段落区间不漂移
        assert_math_contract("[t]: /x\n\n段 $m$ 文", &[("m", false)]);
        // 代码段内的 $ 不成段
        assert_math_contract("码 `$x$` 与 $y$", &[("y", false)]);
    }

    fn gate(text: &str) -> &'static str {
        match md_classify(text) {
            Some(MdKind::Code { .. }) => "Code",
            Some(MdKind::Rich(_)) => "Rich",
            Some(MdKind::Callout { .. }) => "Callout",
            Some(MdKind::List { .. }) => "List",
            Some(MdKind::Table { .. }) => "Table",
            Some(MdKind::Heading { .. }) => "Heading",
            Some(MdKind::Quote(_)) => "Quote",
            Some(MdKind::Divider) => "Divider",
            None => "None",
        }
    }

    #[test]
    fn m1_inline_and_nesting() {
        assert_eq!(
            dump("这是 **粗体** 和 *斜体* 与 ~~删除~~ 和 `代码` 以及 [外链](https://example.com) 混合"),
            "P[T(\"这是 \") B[T(\"粗体\")] T(\" 和 \") I[T(\"斜体\")] T(\" 与 \") D(\"删除\") T(\" 和 \") C(\"代码\") T(\" 以及 \") A(https://example.com)[T(\"外链\")] T(\" 混合\")]"
        );
        // 嵌套强调：原版 em>strong / strong 内 em / 同定界嵌套
        assert_eq!(dump("*斜 **粗** 斜*"), "P[I[T(\"斜 \") B[T(\"粗\")] T(\" 斜\")]]");
        assert_eq!(dump("**粗 *斜* 粗**"), "P[B[T(\"粗 \") I[T(\"斜\")] T(\" 粗\")]]");
        assert_eq!(dump("*a *b* c* 嵌套"), "P[I[T(\"a \") I[T(\"b\")] T(\" c\")] T(\" 嵌套\")]");
        assert_eq!(dump("**a **b** c** 嵌套"), "P[B[T(\"a \") B[T(\"b\")] T(\" c\")] T(\" 嵌套\")]");
        // 三连定界 = em 包 strong（* 与 _ 皆然）
        assert_eq!(dump("***粗斜*** 文字"), "P[I[B[T(\"粗斜\")]] T(\" 文字\")]");
        assert_eq!(
            dump("***粗斜*** 与 ___粗斜___ 尾"),
            "P[I[B[T(\"粗斜\")]] T(\" 与 \") I[B[T(\"粗斜\")]] T(\" 尾\")]"
        );
        // flanking：定界贴空白即字面（乘法星号、** 粗 **）
        assert_eq!(dump("计算 2 * 3 * 4 结果"), "P[T(\"计算 2 * 3 * 4 结果\")]");
        assert_eq!(dump("a ** 粗 ** b"), "P[T(\"a ** 粗 ** b\")]");
        assert_eq!(dump("a *b * c"), "P[T(\"a *b * c\")]");
        assert_eq!(
            dump("** 粗** 与 **粗 ** 混 **粗**"),
            "P[T(\"** 粗** 与 **粗 ** 混 \") B[T(\"粗\")]]"
        );
        assert_eq!(dump("*a * b*"), "P[I[T(\"a * b\")]]");
        // 软换行 = <br>（marked breaks:true）
        assert_eq!(
            dump("第一行 **粗**\n第二行普通"),
            "P[T(\"第一行 \") B[T(\"粗\")] BR T(\"第二行普通\")]"
        );
    }

    #[test]
    fn m1_autolink() {
        assert_eq!(
            dump("看 https://example.com/path?q=1 这个链接 **粗**"),
            "P[T(\"看 \") A(https://example.com/path?q=1)[T(\"https://example.com/path?q=1\")] T(\" 这个链接 \") B[T(\"粗\")]]"
        );
        assert_eq!(
            dump("- 访问 https://example.com 详情"),
            "List(ul,1)[(-)[T(\"访问 \") A(https://example.com)[T(\"https://example.com\")] T(\" 详情\")]sub{}]"
        );
        assert_eq!(
            dump("访问 www.example.com/path 看看 **粗**"),
            "P[T(\"访问 \") A(http://www.example.com/path)[T(\"www.example.com/path\")] T(\" 看看 \") B[T(\"粗\")]]"
        );
        assert_eq!(
            dump("联系 me@example.com 邮箱 **粗**"),
            "P[T(\"联系 \") A(mailto:me@example.com)[T(\"me@example.com\")] T(\" 邮箱 \") B[T(\"粗\")]]"
        );
        assert_eq!(
            dump("(https://example.com/a) 尾 **粗**"),
            "P[T(\"(\") A(https://example.com/a)[T(\"https://example.com/a\")] T(\") 尾 \") B[T(\"粗\")]]"
        );
        // a@b 无点不成邮箱；链接文本内不套 autolink
        assert_eq!(dump("价格 a@b 不是邮箱 **粗**"), "P[T(\"价格 a@b 不是邮箱 \") B[T(\"粗\")]]");
        assert_eq!(
            dump("[https://a.com](https://b.com) 与 **粗**"),
            "P[A(https://b.com)[T(\"https://a.com\")] T(\" 与 \") B[T(\"粗\")]]"
        );
    }

    #[test]
    fn m2_inline_inside_blocks() {
        assert_eq!(
            dump("- 项 **粗** 与 `代码` 与 [链接](https://a.com)"),
            "List(ul,1)[(-)[T(\"项 \") B[T(\"粗\")] T(\" 与 \") C(\"代码\") T(\" 与 \") A(https://a.com)[T(\"链接\")]]sub{}]"
        );
        assert_eq!(
            dump("| 名 | 值 |\n| --- | ---: |\n| **粗** | `码` |"),
            "Tbl([0, 2])[T(\"名\")/T(\"值\")]{B[T(\"粗\")]/C(\"码\")}"
        );
        assert_eq!(
            dump("> [!warning] 注意\n> - 项一\n> - 项二"),
            "Callout(warning,\"注意\",None){List(ul,1)[(-)[T(\"项一\")]sub{} (-)[T(\"项二\")]sub{}]}"
        );
        assert_eq!(
            dump("# 标题 **粗** `码`"),
            "H1[T(\"标题 \") B[T(\"粗\")] T(\" \") C(\"码\")]"
        );
        // 表格转义竖线不成多格
        assert_eq!(
            dump("| a \\| b | c |\n| --- | --- |\n| 1 | 2 |"),
            "Tbl([0, 0])[T(\"a | b\")/T(\"c\")]{T(\"1\")/T(\"2\")}"
        );
    }

    #[test]
    fn m3_mixed_structures() {
        assert_eq!(dump("# 标题行\n后面一行正文"), "H1[T(\"标题行\")] | P[T(\"后面一行正文\")]");
        assert_eq!(
            dump("前一行\n- 列表项\n- 第二项"),
            "P[T(\"前一行\")] | List(ul,1)[(-)[T(\"列表项\")]sub{} (-)[T(\"第二项\")]sub{}]"
        );
        assert_eq!(dump("文字上\n---\n文字下"), "H2[T(\"文字上\")] | P[T(\"文字下\")]");
        assert_eq!(dump("> 引用首行\n懒续行"), "Q{P[T(\"引用首行\") BR T(\"懒续行\")]}");
        assert_eq!(
            dump("> 第一段\n>\n> 第二段"),
            "Q{P[T(\"第一段\")] | P[T(\"第二段\")]}"
        );
        // 表格混排：解析层能切分（门控另测）；后随普通行按
        // marked 口径并入表格行（补空单元格）
        assert_eq!(
            dump("前文说明\n| a | b |\n| - | - |\n| 1 | 2 |\n后文行"),
            "P[T(\"前文说明\")] | Tbl([0, 0])[T(\"a\")/T(\"b\")]{T(\"1\")/T(\"2\");T(\"后文行\")/}"
        );
    }

    #[test]
    fn m4_fences() {
        assert_eq!(dump("```js\nconst a = 1;\n```"), "Code(js)[\"const a = 1;\"]");
        assert_eq!(dump("~~~js\nconst a = 1;\n~~~"), "Code(js)[\"const a = 1;\"]");
        assert_eq!(dump("```\n未闭合代码"), "Code(-)[\"未闭合代码\"]");
        assert_eq!(dump("````\na```b\n````"), "Code(-)[\"a```b\"]");
    }

    #[test]
    fn math_fence_blank_lines() {
        // $$ 围栏原子消费（与代码围栏同层）：围栏内空行
        // 不撕段。斜杠公式块产出形 $$\n\n$$ 修复前被段
        // 落收集撕成两段字面 $$。
        assert_eq!(dump("$$\n\n$$"), "MathBlk(\n\n)");
        assert_eq!(dump("$$\na+b\n\nc+d\n$$"), "MathBlk(\na+b\n\nc+d\n)");
        assert_eq!(
            dump("$$\n\n$$\n紧随文字"),
            "MathBlk(\n\n) | P[T(\"紧随文字\")]"
        );
        // 无空行的既有形态逐字不变（整段单式匹配旧路）。
        assert_eq!(dump("$$\nx^2\n$$"), "MathBlk(\nx^2\n)");
        assert_eq!(dump("$$x^2$$"), "MathBlk(x^2)");
        // 负对照：未闭合不接管（落回段落原路、字面呈现）。
        assert_eq!(
            dump("$$\n未闭合\n\n后续段落"),
            "P[T(\"$$\") BR T(\"未闭合\")] | P[T(\"后续段落\")]"
        );
        // 负对照：围栏内另有公式外内容（char 级先闭合）
        // 时不接管——split_math 非单式即回退段落路，呈
        // 现与修复前逐字一致（段内 display 段 + 字面 $$）。
        assert_eq!(
            dump("$$\na $$ b\n\n$$"),
            "P[M(\na ,true) T(\" b\")] | P[T(\"$$\")]"
        );
        // 段中 display 公式仍走段内切分（不被围栏分支吞）。
        assert_eq!(
            dump("行内 $$a+b$$ 块式混排"),
            "P[T(\"行内 \") M(a+b,true) T(\" 块式混排\")]"
        );
        // 文档流中前后有段：围栏块居中独立、两段守恒。
        assert_eq!(
            dump("普通段落\n\n$$\nE=mc^2\n$$\n\n结尾段落"),
            "P[T(\"普通段落\")] | MathBlk(\nE=mc^2\n) | P[T(\"结尾段落\")]"
        );
    }

    #[test]
    fn slash_math_placeholder_contract() {
        // 斜杠行内公式占位契约（原生 applyInlineSlash 依
        // 赖）：$x$ 恒过内容门控（单 ASCII 字母）→ 插入
        // 即渲染。占位选 $x$ 的口径不随门控放宽而变（插
        // 入即渲染的确定性不依赖放宽面）。
        assert_eq!(gate("$x$"), "Rich");
        assert_eq!(
            dump("$x$"),
            "P[M(x,false)]"
        );
        // 选区包裹真实公式同路渲染（同一门控、非插入路
        // 径特判）。
        assert_eq!(gate("质能方程 $E=mc^2$ 很有名"), "Rich");
        // 门控全表（改判，2026-11-30 用户裁定）：旧规各条
        // （单字母 / 命令 / 数字 / 运算符 / 希腊字母）逐项
        // 保留，新增「整串全由 Unicode 字母构成即认定」
        // 一条——纯字母词形 $abc$、$jdjdjdj$、CJK 词
        // $文字$ 均渲染，与原版 looksLikeMathExpression
        // 有意分叉（本测原「与原版逐项同规」锁就此改判
        // 为新谓词全表锁；用户明知成对 $词…$词 误判面
        // 并接受）。边界负例：含空格、纯标点仍不认定。
        assert_eq!(gate("$jdjdjdj$"), "Rich");
        assert_eq!(gate("$abc$"), "Rich");
        assert_eq!(dump("$abc$"), "P[M(abc,false)]");
        assert_eq!(gate("$文字$"), "Rich");
        assert_eq!(gate("选中 $文字$ 保持"), "Rich");
        assert_eq!(gate("$a-b$"), "Rich");
        assert_eq!(gate("$3$"), "Rich");
        assert_eq!(gate("$hello world$"), "None");
        assert_eq!(gate("$!!!$"), "None");
        // display 公式不经内容门控（原版 preprocess-
        // Math 同形）：任意非空内容成 Math 块——含 &
        // 的测试串由此路渲染，& 的转义由 mathml 侧
        // escape 单点守（escape.rs 既有测 + 下方渲染锁）。
        assert_eq!(gate("$$&:&:&$$"), "Rich");
        assert_eq!(dump("$$&:&:&$$"), "MathBlk(&:&:&)");
    }

    #[test]
    fn split_products_preserve_atomic_segs() {
        // 结构编辑往返保全锁（fix_inline_math_enter_
        // vanish）：编辑器回车分裂 = 文本在光标处切两
        // 块、各自独立重解析。原子段（行内公式/高亮/
        // 链接/块级公式）在本层的身份只存于文本——切
        // 点落在段外时整段归一侧、重解析恒还原；切点
        // 落在定界符内侧时两半皆字面（数据不丢、并块
        // 拼接即还原）。本表逐位置锁此契约：保全侧的
        // 解析形态、切断侧的字面形态（负对照）、合并
        // 还原形态。原生编辑器 splitBlock 与 Web
        // op_split 同依此契约（裸文本切分、重解析派
        // 生），任一侧改派生口径先红于此。
        // 行内公式：整段与混合段的段外切分。
        assert_eq!(dump("$jdjdjdj$"), "P[M(jdjdjdj,false)]");
        assert_eq!(gate("前 "), "None");
        assert_eq!(dump("$x$ 后"), "P[M(x,false) T(\" 后\")]");
        assert_eq!(dump("前 $x$"), "P[T(\"前 \") M(x,false)]");
        assert_eq!(gate(" 后"), "None");
        // 行内公式：切点在定界符内侧——两半皆字面、
        // 分类 None（负对照：任一半被误认公式即红）。
        for half in ["$jdj", "djdj$", "$", "x$"] {
            assert_eq!(gate(half), "None", "half {half}");
        }
        assert_eq!(dump("$jdj"), "P[T(\"$jdj\")]");
        assert_eq!(dump("djdj$"), "P[T(\"djdj$\")]");
        // 并块拼接还原（退格合并的文本形态）。
        assert_eq!(
            dump(&format!("{}{}", "$jdj", "djdj$")),
            "P[M(jdjdjdj,false)]"
        );
        // 高亮同族：段外保全、内侧切断、拼接还原。
        assert_eq!(dump("==高亮=="), "P[H(\"高亮\")]");
        assert_eq!(dump("前 ==高亮=="), "P[T(\"前 \") H(\"高亮\")]");
        for half in ["==高", "亮=="] {
            assert_eq!(gate(half), "None", "half {half}");
        }
        assert_eq!(
            dump(&format!("{}{}", "==高", "亮==")),
            "P[H(\"高亮\")]"
        );
        // 块级公式（$$ 围栏段）：整段成 MathBlk；回车
        // 切在围栏内侧时两半皆字面段（未闭合围栏不
        // 成块，负对照）、拼接还原。
        assert_eq!(
            dump("$$\nE=mc^2\n$$"),
            "MathBlk(\nE=mc^2\n)"
        );
        assert_eq!(gate("$$\nE=mc^2"), "None");
        assert_eq!(gate("mc^2\n$$"), "None");
        assert_eq!(
            dump(&format!("{}{}", "$$\nE=mc^2", "\n$$")),
            "MathBlk(\nE=mc^2\n)"
        );
    }

    #[test]
    fn r3_lone_fence_and_r9_callout_title() {
        // R3：单行纯 ``` 不分类（不转空代码预览）
        assert_eq!(gate("```"), "None");
        assert_eq!(gate("```\n"), "None");
        // R9：无空格紧贴的尾巴不作标题——classify 与
        // parse 同口径（parse 侧 m5 的带空格形对照）。
        match md_classify("> [!note]标题紧贴\n> 正文") {
            Some(MdKind::Callout { title, .. }) => {
                // 默认标题走 callout_style_title（note 的键）
                assert_eq!(title, "md.callout.note")
            }
            _ => panic!("expected Callout"),
        }
        match md_classify("> [!note] 我的标题\n> 正文") {
            Some(MdKind::Callout { title, .. }) => {
                assert_eq!(title, "我的标题")
            }
            _ => panic!("expected Callout"),
        }
    }

    #[test]
    fn m5_callout_folding() {
        assert_eq!(
            dump("> [!TIP]-\n> 折叠内容"),
            "Callout(tip,\"md.callout.tip\",Some(-)){P[T(\"折叠内容\")]}"
        );
        assert_eq!(
            dump("> [!TIP]+\n> 展开内容"),
            "Callout(tip,\"md.callout.tip\",Some(+)){P[T(\"展开内容\")]}"
        );
        assert_eq!(
            dump("> [!note] 我的标题\n> 正文 **粗**"),
            "Callout(note,\"我的标题\",None){P[T(\"正文 \") B[T(\"粗\")]]}"
        );
    }

    #[test]
    fn m6_lists() {
        assert_eq!(
            dump("- [ ] 未完任务\n- [x] 已完任务"),
            "List(ul,1)[(false)[T(\"未完任务\")]sub{} (true)[T(\"已完任务\")]sub{}]"
        );
        assert_eq!(
            dump("2. 第二项\n3. 第三项"),
            "List(ol,2)[(-)[T(\"第二项\")]sub{} (-)[T(\"第三项\")]sub{}]"
        );
        assert_eq!(
            dump("- 无序一\n- 无序二\n\n1. 有序一"),
            "List(ul,1)[(-)[T(\"无序一\")]sub{} (-)[T(\"无序二\")]sub{}] | List(ol,1)[(-)[T(\"有序一\")]sub{}]"
        );
        // 嵌套列表进父项 sub（原版 li 内嵌 ul）
        assert_eq!(
            dump("- 父项\n  - 子项"),
            "List(ul,1)[(-)[T(\"父项\")]sub{List(ul,1)[(-)[T(\"子项\")]sub{}]}]"
        );
        // 项续行 = 项内 <br>
        assert_eq!(
            dump("- 项一\n  续行内容"),
            "List(ul,1)[(-)[T(\"项一\") BR T(\"续行内容\")]sub{}]"
        );
    }

    #[test]
    fn r5_angle_href_and_r8_foot_label_space() {
        // R5：角括号 href 整体作链（内含空格不截断）
        assert_eq!(
            dump("[文档](<https://example.com/a b>)"),
            "P[A(https://example.com/a b)[T(\"文档\")]]"
        );
        // R8：[^ 1] 含空格不命中脚注，保持字面；定义
        // 本身仍被抽取（无引用命中则脚注区不呈现由渲
        // 染层口径决定，此处只断引用侧字面）。
        let d = dump("注[^ 1] 文\n\n[^1]: 出处");
        assert!(
            d.contains("[^ 1]"),
            "R8 字面保持未见于 dump：{d}"
        );
        assert!(!d.contains("Fn("), "R8 不应产生脚注引用：{d}");
    }

    #[test]
    fn r4_defs_inside_quote() {
        // R4：引用内的脚注定义被抽取、引用可命中，
        // 脚注区归文末（与顶层定义同形态）。
        assert_eq!(
            dump("> 引文[^1]\n>\n> [^1]: 出处"),
            "Q{P[T(\"引文\") Fn(fn-1,fn-1-ref-1,1)]} | Fns[FnItem(fn-1,[\"fn-1-ref-1\"]){P[T(\"出处\")]}]"
        );
        // 引用内的链接定义同样生效。
        let d = dump("> 见[文档][d]\n>\n> [d]: https://example.com");
        assert!(
            d.contains("A(https://example.com)"),
            "R4 引用内链接定义未生效：{d}"
        );
    }

    #[test]
    fn r6_loose_list_merges() {
        // R6：项间空行不拆列表（marked loose 口径）。
        assert_eq!(
            dump("- 甲\n\n- 乙"),
            "List(ul,1)[(-)[T(\"甲\")]sub{} (-)[T(\"乙\")]sub{}]"
        );
        // 有序同理合并、编号连续（start 保持首项）。
        assert_eq!(
            dump("1. 甲\n\n2. 乙"),
            "List(ol,1)[(-)[T(\"甲\")]sub{} (-)[T(\"乙\")]sub{}]"
        );
        // 空行后是异类行仍分家。
        assert_eq!(
            dump("- 甲\n\n1. 乙"),
            "List(ul,1)[(-)[T(\"甲\")]sub{}] | List(ol,1)[(-)[T(\"乙\")]sub{}]"
        );
    }

    #[test]
    fn r7_item_block_content() {
        // R7：列表项内缩进围栏成项内代码块（进 sub），
        // 不再被拼成续行文本。
        let d = dump("- 项\n\n  ```\n  code\n  ```");
        assert!(d.contains("Code"), "R7 围栏未成块：{d}");
        // 无空行直续的项内围栏（走 sub 路径的确证：
        // 语言标记 rust 只可能来自围栏解析）。
        let d1 = dump("- 项\n  ```rust\n  let x = 1;\n  ```");
        assert!(d1.contains("Code(rust)"),
            "R7 项内围栏未走 sub：{d1}");
        // 项内引用同理成块。
        let d2 = dump("- 项\n  > 引言");
        assert!(d2.contains("Q{"), "R7 引用未成块：{d2}");
        // 普通缩进续行仍是文本（不回归）。
        let d3 = dump("- 项一\n  续行内容");
        assert!(d3.contains("续行内容"), "续行丢失：{d3}");
        assert!(!d3.contains("Code"), "续行误成块：{d3}");
    }

    #[test]
    fn m7_footnotes_and_scripts() {
        assert_eq!(
            dump("正文带脚注[^1] 结尾\n\n[^1]: 脚注内容 **粗**"),
            "P[T(\"正文带脚注\") Fn(fn-1,fn-1-ref-1,1) T(\" 结尾\")] | Fns[FnItem(fn-1,[\"fn-1-ref-1\"]){P[T(\"脚注内容 \") B[T(\"粗\")]]}]"
        );
        assert_eq!(
            dump("公式 x^2^ 与水 H~2~O 及 ^(n+1)^ 和 ~(i)~ 形"),
            "P[T(\"公式 x\") Sup(\"2\") T(\" 与水 H\") Sub(\"2\") T(\"O 及 \") Sup(\"n+1\") T(\" 和 \") Sub(\"i\") T(\" 形\")]"
        );
        // 未引用定义：单 token 正文被 marked 链接定义吞行；
        // 含空白正文则字面回填
        assert_eq!(dump("正文无引用\n\n[^9]: 未用定义"), "P[T(\"正文无引用\")]");
        assert_eq!(
            dump("正文无引用\n\n[^9]: 未用 定义 内容"),
            "P[T(\"正文无引用\")] | P[T(\"[^9]: 未用 定义 内容\")]"
        );
    }

    #[test]
    fn m8_and_gate_parity() {
        // *** / ___ 独占段：原版门控不转（解析层虽出 HR）
        assert_eq!(gate("***"), "None");
        assert_eq!(gate("___"), "None");
        // --- 独占段两边都转
        assert_eq!(gate("---"), "Divider");
        // setext === 独占信号：原版门控不转
        assert_eq!(gate("标题文\n==="), "None");
        // 纯表格（单元格无行内信号）：2026-12-11
        // 裁定1改判——语法完整即渲染成表（旧断言锁
        // 原版门控不转，血统：editor_full_audit
        // 裁定1取最优、自然衔接优先）。
        assert_eq!(gate("| a | b |\n| - | - |\n| 1 | 2 |"), "Table");
        // 单元格带信号的表格（审计 e08 形）照转
        assert_eq!(gate("| 列一 | 列二 |\n| --- | --- |\n| **粗** | `代码` |"), "Table");
        // 混排完整表格（前/后文无信号）：经 Rich
        // 通道渲染成表，不裸源码（同裁定改判）。
        assert_eq!(gate("前文说明\n| a | b |\n| - | - |\n| 1 | 2 |\n后文行"), "Rich");
        // 硬换行/有序括号形：原版门控不转
        assert_eq!(gate("行一  \n行二"), "None");
        assert_eq!(gate("1) 第一\n2) 第二"), "None");
    }

    /// 裁定1 表格完整性门控行为锁：完整表格无行
    /// 内信号照转；普通文本含 | 的各伪表格形恒不
    /// 误判（列数不等/伪分隔格/空表头/无分隔行）。
    #[test]
    fn pure_table_completeness_gate() {
        // 正例：对齐三式、单列、无数据行、无首尾竖线
        assert_eq!(gate("| 名 | 值 | 备注 |\n| :--- | :-: | ---: |\n| 甲 | 1 | x |"), "Table");
        assert_eq!(gate("| 名 |\n| --- |\n| 甲 |"), "Table");
        assert_eq!(gate("| 名 | 值 |\n| --- | --- |"), "Table");
        assert_eq!(gate("名 | 值\n--- | ---\n甲 | 1"), "Table");
        // 负对照：含 | 普通文本、无分隔行
        assert_eq!(gate("选项 a | b 二选一\n就这么定"), "None");
        assert_eq!(gate("a | b\nc | d"), "None");
        // 负对照：列数不等（表头2/分隔1、表头1/分隔2）
        assert_eq!(gate("| a | b |\n| --- |\n| 1 | 2 |"), "None");
        assert_eq!(gate("| a |\n| --- | --- |\n| 1 | 2 |"), "None");
        // 负对照：伪分隔格 -:- / -:: / 纯冒号
        assert_eq!(gate("| a | b |\n| -:- | --- |\n| 1 | 2 |"), "None");
        assert_eq!(gate("| a | b |\n| -:: | --- |\n| 1 | 2 |"), "None");
        assert_eq!(gate("| a | b |\n| : | --- |\n| 1 | 2 |"), "None");
        // 负对照：表头全空、分隔行是普通文本
        assert_eq!(gate("|  |  |\n| --- | --- |\n| 1 | 2 |"), "None");
        assert_eq!(gate("| a | b |\n| 甲 | 乙 |\n| 1 | 2 |"), "None");
        // 混排负对照：前文 + 列数不等伪表格不转
        assert_eq!(gate("前文\n| a | b |\n| --- |\n| 1 | 2 |"), "None");
    }

    #[test]
    fn defs_skip_fences() {
        // D-R2：围栏内的定义形行是代码内容，不抽取。
        assert_eq!(
            dump("```\n[^1]: 不是脚注\n```"),
            "Code(-)[\"[^1]: 不是脚注\"]"
        );
        assert_eq!(
            dump("```\n[ex]: https://example.com\n```\n\n[点此][ex]"),
            "Code(-)[\"[ex]: https://example.com\"] | P[T(\"[点此][ex]\")]"
        );
        // 围栏外的定义照常抽取。
        assert_eq!(
            dump("正文[^1]\n\n[^1]: 真脚注"),
            "P[T(\"正文\") Fn(fn-1,fn-1-ref-1,1)] | Fns[FnItem(fn-1,[\"fn-1-ref-1\"]){P[T(\"真脚注\")]}]"
        );
    }

    #[test]
    fn batch3_parser_additions() {
        // C-28 引用式链接：全引用 / 折叠 / 快捷 / 引用图片；
        // 定义行不渲染；未命中定义保持字面
        assert_eq!(
            dump("[点此][ex]\n\n[ex]: https://example.com"),
            "P[A(https://example.com)[T(\"点此\")]]"
        );
        assert_eq!(
            dump("[Example][]\n\n[example]: https://example.com"),
            "P[A(https://example.com)[T(\"Example\")]]"
        );
        assert_eq!(
            dump("见 [Example] 页\n\n[example]: https://example.com"),
            "P[T(\"见 \") A(https://example.com)[T(\"Example\")] T(\" 页\")]"
        );
        assert_eq!(
            dump("![图][im]\n\n[im]: https://example.com/a.png"),
            "P[Img(https://example.com/a.png,\"图\")]"
        );
        assert_eq!(dump("[无此定义][nope]"), "P[T(\"[无此定义][nope]\")]");
        // C-28 行内原始 HTML：映射 / 剥标签留子段 /
        // DROP_CONTENT 连内容丢弃（相邻 Text 归一合并，
        // 2026-12-09 公式结构优先批改判：旧期望锁碎段
        // 形 T(" ") T("x") T(" b")，行为等价）
        assert_eq!(
            dump("a <b>粗</b> <u>下划</u> <span>x</span> b"),
            "P[T(\"a \") B[T(\"粗\")] T(\" \") U[T(\"下划\")] T(\" x b\")]"
        );
        assert_eq!(
            dump("前 <script>alert(1)</script> 后"),
            "P[T(\"前  后\")]"
        );
        assert_eq!(
            dump("<a href=\"https://example.com\">链</a>"),
            "P[A(https://example.com)[T(\"链\")]]"
        );
        assert_eq!(
            dump("<del>删</del> <mark>亮</mark>"),
            "P[D(\"删\") T(\" \") H(\"亮\")]"
        );
        // C-28 缩进代码块（解析层 + 分类层）
        assert_eq!(
            dump("    let a = 1;\n    let b = 2;"),
            "Code(-)[\"let a = 1;\\nlet b = 2;\"]"
        );
        assert_eq!(gate("    - 不是列表"), "Code");
        // C-21 未知 Callout 类型：标题回退类型原文；
        // 已知类型 note 仍走标题表（笔记）
        assert_eq!(
            dump("> [!FOO]\n> 正文"),
            "Callout(note,\"FOO\",None){P[T(\"正文\")]}"
        );
        assert_eq!(
            dump("> [!NOTE]\n> 正文"),
            "Callout(note,\"md.callout.note\",None){P[T(\"正文\")]}"
        );
        // C-23 失焦 guards（分类层）：极短引用 / 未闭合
        // Callout / 空围栏均不转预览
        assert_eq!(gate("> a"), "None");
        assert_eq!(gate("> [!NOTE 未闭合"), "None");
        assert_eq!(gate("```\n```"), "None");
        // 286 完整骨架才触发样式：不完整/空体骨架
        // 恒普通文本（">" 单字负对照——真机破损
        // 引用 chip 同类全查）。
        for incomplete in [
            ">", "> ", "> 甲", "#", "# ", "- ", "- [ ] ",
            "1. ", "> [!NOTE] ", "> [!] 正文", "``",
            "```", "$$$$", "--", "**", "****", "[]()",
            "[text]()", "[](url)", "#tagx",
        ] {
            let g = gate(incomplete);
            if incomplete == "#tagx" {
                continue; // 标签面另账（hashtag 涂装）
            }
            assert_eq!(g, "None", "{incomplete:?} -> {g}");
        }
        // 完整骨架照常转预览（正对照）。
        for (complete, want) in [
            ("> 正文内容", "Quote"),
            ("# 标题", "Heading"),
            ("- 项目", "List"),
            ("- [ ] 事项", "List"),
            ("1. 第一", "List"),
            ("> [!NOTE] 正文", "Callout"),
            ("---", "Divider"),
        ] {
            assert_eq!(gate(complete), want, "{complete:?}");
        }
        // C-03 标题缺省级 = 2（渲染层经 heading_level 读
        // 取，此处以分类层无关——见探针 DOM 断言）
    }

    #[test]
    fn link_href_parens_balanced_and_alt_escape() {
        // 目的地括号配平（CommonMark/marked）：`(1)` 内的 `)`
        // 不作收口，行尾不再残留一个 `)` 字面。
        assert_eq!(
            block_dump(&parse_md_document("[x](https://a.com/p_(1))")),
            "P[A(https://a.com/p_(1))[T(\"x\")]]"
        );
        // alt 内转义右方括号：`\]` 不提前收口，整条仍解析为
        // 图片（此前退化成裸文本 + autolink）。
        let d = block_dump(&parse_md_document(
            "![a\\]b](https://a.com/i.png)",
        ));
        assert!(d.starts_with("P[Img(https://a.com/i.png,"), "{d}");
        assert!(d.contains('a') && d.contains('b'), "{d}");
    }

    #[test]
    fn p3_trailing_backslash_and_eq_comparison() {
        // P3-1：行末 `\` 是硬换行（CommonMark / marked 口径），
        // 不留在正文里当字面——此前 `甲\` 的 `\` 原样上屏。
        assert_eq!(dump("甲\\\n乙"), "P[T(\"甲\") BR T(\"乙\")]");
        // 行中 `\` 后接标点仍是转义（回归对照）。
        assert_eq!(dump("a\\*b*"), "P[T(\"a*b*\")]");
        // P3-4：`==` 两侧是 ASCII 操作数时判比较运算、不当
        // 高亮定界符（`a == b == c` 此前把 ` b ` 高亮）。
        assert_eq!(dump("a == b == c"), "P[T(\"a == b == c\")]");
        assert_eq!(dump("x==1"), "P[T(\"x==1\")]");
        // 高亮形态不受影响：左邻非操作数 / 右邻非 ASCII。
        assert_eq!(dump("==重点=="), "P[H(\"重点\")]");
        assert_eq!(
            dump("注意 ==重点== 这里"),
            "P[T(\"注意 \") H(\"重点\") T(\" 这里\")]"
        );
    }

    /// 标题源区间契约（多行 heading 编辑涂装真值）：
    /// body 区间切片逐字 = 标题正文，骨架区 = 前缀 +
    /// 闭合尾；围栏/列表项/缩进代码内的 # 不成标题
    /// （负对照），引用内标题区间折回全文坐标。
    #[test]
    fn heading_src_ranges_contract() {
        fn heads(text: &str) -> Vec<(u8, usize, usize, usize, usize)> {
            fn walk(
                blocks: &[MdBlock],
                out: &mut Vec<(u8, usize, usize, usize, usize)>,
            ) {
                for b in blocks {
                    match b {
                        MdBlock::Heading {
                            level,
                            start,
                            end,
                            body_start,
                            body_end,
                            ..
                        } => out.push((
                            *level, *start, *end, *body_start, *body_end,
                        )),
                        MdBlock::Quote { blocks }
                        | MdBlock::Callout { blocks, .. } => {
                            walk(blocks, out)
                        }
                        MdBlock::List { items, .. } => {
                            for it in items {
                                walk(&it.sub, out);
                            }
                        }
                        MdBlock::Footnotes { items } => {
                            for it in items {
                                walk(&it.blocks, out);
                            }
                        }
                        _ => {}
                    }
                }
            }
            let mut out = Vec::new();
            walk(&parse_md_document(text), &mut out);
            out
        }
        let slice = |text: &str, a: usize, b: usize| -> String {
            text.chars().skip(a).take(b - a).collect()
        };
        // 多行混合：classify 只给 Rich，标题行靠源区间定位
        let t = "# 标题\n正文一行";
        assert_eq!(gate(t), "Rich");
        assert_eq!(heads(t), vec![(1, 0, 4, 2, 4)]);
        assert_eq!(slice(t, 2, 4), "标题");
        // 非首行标题 + 闭合 # 尾入骨架区
        let t = "正文\n## 乙题 ##\n尾";
        assert_eq!(heads(t), vec![(2, 3, 11, 6, 8)]);
        assert_eq!(slice(t, 6, 8), "乙题");
        // setext：正文行区 + 下划线行入骨架区
        let t = "甲题\n===\n正文";
        assert_eq!(heads(t), vec![(1, 0, 6, 0, 2)]);
        // 引用内标题：区间为全文坐标（> 前缀在 start 前）
        let t = "> # 引题\n> 正文";
        assert_eq!(heads(t), vec![(1, 2, 6, 4, 6)]);
        assert_eq!(slice(t, 4, 6), "引题");
        // 负对照：围栏/列表项/缩进代码内的 # 不成标题
        assert!(heads("```\n# 不是标题\n```").is_empty());
        assert!(heads("- # 不是标题\n- 乙").is_empty());
        assert!(heads("    # 不是标题").is_empty());
        assert!(heads("#无空格").is_empty());
    }

    /// 公式与链接同段（结构优先解析边界）：分离同段
    /// 双序、公式在链接文本/粗体/HTML 链接内均成式且
    /// 结构不撕；目标/alt/代码/裸链接 URL 内的 $ 不
    /// 成式（负对照），价格句防误判口径不变。
    #[test]
    fn math_link_structural_boundary() {
        assert_eq!(
            dump("$a+b$ [链接](https://example.com)"),
            "P[M(a+b,false) T(\" \") A(https://example.com)[T(\"链接\")]]"
        );
        assert_eq!(
            dump("[链接](https://example.com) $a+b$"),
            "P[A(https://example.com)[T(\"链接\")] T(\" \") M(a+b,false)]"
        );
        // 公式在链接文本内：链接与公式同成形（此前预
        // 切分撕成字面括号 + 裸链接）
        assert_eq!(
            dump("[公式 $a+b$](https://example.com)"),
            "P[A(https://example.com)[T(\"公式 \") M(a+b,false)]]"
        );
        assert_eq!(
            dump("**粗 $a+b$** 与 [链接](https://example.com)"),
            "P[B[T(\"粗 \") M(a+b,false)] T(\" 与 \") A(https://example.com)[T(\"链接\")]]"
        );
        // HTML 链接内公式（此前 raw 递归不切分、字面）
        assert_eq!(
            dump("<a href=\"https://example.com\">$a+b$</a>"),
            "P[A(https://example.com)[M(a+b,false)]]"
        );
        // 负对照：目标/alt/代码段/裸链接 URL 内的 $ 字面
        assert_eq!(
            dump("[链接](https://example.com/?q=$x$) $a+b$"),
            "P[A(https://example.com/?q=$x$)[T(\"链接\")] T(\" \") M(a+b,false)]"
        );
        assert_eq!(
            dump("![图 $a+b$](https://example.com/a.png)"),
            "P[Img(https://example.com/a.png,\"图 $a+b$\")]"
        );
        assert_eq!(
            dump("`$a+b$` [链接](https://example.com)"),
            "P[C(\"$a+b$\") T(\" \") A(https://example.com)[T(\"链接\")]]"
        );
        // 价格句：整对字面跳过、后文真公式仍成式
        assert_eq!(
            dump("价格 $5 和 $10 元，公式 $a+b$"),
            "P[T(\"价格 $5 和 $10 元，公式 \") M(a+b,false)]"
        );
        // 删除/高亮 stash 内容不二次解析（公式字面）
        assert_eq!(dump("~~删 $a+b$~~"), "P[D(\"删 $a+b$\")]");
    }


}
