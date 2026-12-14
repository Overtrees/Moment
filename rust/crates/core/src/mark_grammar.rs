//! 行内标记文法单源（线 I3，2026-12-14）：物化/涂装/
//! 骨架弱化/导出剥定界四面共读同一跨度解析，整替
//! iOS `inlineMarkSpans` 与 Web `literal_mark_spans`
//! 两份同规移植及其文法盲区（`__`/`_`/`***`、嵌套、
//! 转义、链接/脚注跨度）。
//!
//! 为何不复用 `md::parse_md_document` 的 InlineSeg：
//! 预览解析树除 Math 外不带源跨度，物化/涂装要的是
//! 定界符+内文区间；且预览语义与物化文法分叉
//! （`~~`/`==` stash 内容不递归、链接定义/脚注编号
//! 依赖全文上下文、HTML 通道），侵入 4952 行 md.rs
//! 补跨度会把预览回归面与物化面耦合。本模块只产
//! 跨度、不产渲染树，与 md.rs 预览文法在型集上对齐
//! （**/__ 粗、*/_ 斜、~~ 删、== 高亮、` 码、$ 公式、
//! 链接/图片/脚注引用），分叉点逐项登记于报告。
//!
//! 坐标：字符偏移（Unicode scalar），半开区间。
//! 跨度含嵌套（depth 记层级，外层在前、同层位置序）；
//! 消费方按断点切分叠加标记，不假设互不重叠。
//! highlight 只产跨度：字段落位归消费方
//! （I1 合流后 Web Node.highlight 与 iOS runs
//! 键同名落位，存量字面 `==` 双读不丢）。

use serde::Serialize;
use std::collections::HashMap;

/// 标记型。序列化为消费方既有 kind 字符串
/// （boldItalic 为 `***`/`___` 粗斜同跨度单型，
/// 消费方映射双标记，不产两条同区间跨度）。
#[derive(Clone, Copy, PartialEq, Eq, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum MarkKind {
    Bold,
    Italic,
    BoldItalic,
    Strikethrough,
    Highlight,
    Code,
    Formula,
    Link,
    Image,
    Footnote,
    Escape,
}

impl MarkKind {
    pub fn as_str(self) -> &'static str {
        match self {
            MarkKind::Bold => "bold",
            MarkKind::Italic => "italic",
            MarkKind::BoldItalic => "boldItalic",
            MarkKind::Strikethrough => "strikethrough",
            MarkKind::Highlight => "highlight",
            MarkKind::Code => "code",
            MarkKind::Formula => "formula",
            MarkKind::Link => "link",
            MarkKind::Image => "image",
            MarkKind::Footnote => "footnote",
            MarkKind::Escape => "escape",
        }
    }
    /// 内文不递归解析型（字面量/标签面）。
    pub fn is_opaque(self) -> bool {
        matches!(
            self,
            MarkKind::Code
                | MarkKind::Formula
                | MarkKind::Footnote
                | MarkKind::Image
                | MarkKind::Escape
        )
    }
}

/// 一条标记跨度：full 含定界符、inner 为内文。
/// link/image 的 href 为目标（引用式链接无定义表
/// 上下文，href=None、label=引用标签，消费方保
/// 字面不物化）；footnote 的 label 为脚注标签。
#[derive(Clone, PartialEq, Debug, Serialize)]
pub struct MarkSpan {
    pub kind: MarkKind,
    pub start: usize,
    pub end: usize,
    pub inner_start: usize,
    pub inner_end: usize,
    pub depth: usize,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub href: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub label: Option<String>,
}

const MAX_DEPTH: usize = 8;

struct Parser {
    cs: Vec<char>,
    /// 定界符 → 已证无闭合的起始下界（性能守卫：
    /// 密布未闭合定界符的长段不逐个扫到段尾，
    /// 复杂度由 O(n²) 降为近线性；见模块测）。
    no_close_from: HashMap<&'static str, usize>,
}

/// 全文跨度：逐行扫描，围栏/$$ 块内跳过
/// （与旧 iOS inlineMarkSpans 同口径）。
pub fn inline_mark_spans(text: &str) -> Vec<MarkSpan> {
    let mut out = Vec::new();
    let mut offset = 0usize;
    let mut in_fence = false;
    let mut math_block = false;
    for line in text.split('\n') {
        let len = line.chars().count();
        let trimmed = line.trim();
        if trimmed.starts_with("```") || trimmed.starts_with("~~~") {
            in_fence = !in_fence;
        } else if trimmed == "$$" {
            math_block = !math_block;
        } else if !in_fence && !math_block {
            for mut sp in inline_mark_spans_line(line) {
                sp.start += offset;
                sp.end += offset;
                sp.inner_start += offset;
                sp.inner_end += offset;
                out.push(sp);
            }
        }
        offset += len + 1;
    }
    out
}

/// 单行跨度（物化逐行消费面）。
pub fn inline_mark_spans_line(line: &str) -> Vec<MarkSpan> {
    let mut p = Parser {
        cs: line.chars().collect(),
        no_close_from: HashMap::new(),
    };
    let n = p.cs.len();
    let mut out = Vec::new();
    p.parse_range(0, n, 0, false, &mut out);
    out
}

fn is_ascii_punct(c: char) -> bool {
    c.is_ascii_punctuation()
}

impl Parser {
    fn parse_range(
        &mut self,
        start: usize,
        end: usize,
        depth: usize,
        in_link: bool,
        out: &mut Vec<MarkSpan>,
    ) {
        let mut i = start;
        while i < end {
            match self.try_at(i, end, depth, in_link, out) {
                Some(next) => i = next,
                None => i += 1,
            }
        }
    }

    /// 在 i 处试一种构造；命中产跨度（含嵌套内文
    /// 递归）并回 full 末端，未命中回 None 前进一字。
    fn try_at(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        in_link: bool,
        out: &mut Vec<MarkSpan>,
    ) -> Option<usize> {
        let c = self.cs[i];
        // 转义：\ + ASCII 标点，内文为被转义字。
        if c == '\\' && i + 1 < end && is_ascii_punct(self.cs[i + 1]) {
            out.push(MarkSpan {
                kind: MarkKind::Escape,
                start: i,
                end: i + 2,
                inner_start: i + 1,
                inner_end: i + 2,
                depth,
                href: None,
                label: None,
            });
            return Some(i + 2);
        }
        if depth >= MAX_DEPTH {
            return None;
        }
        match c {
            '`' => self.try_code(i, end, depth, out),
            '$' => self.try_formula(i, end, depth, out),
            '[' if !in_link => self.try_link(i, end, depth, out, false),
            '!' if !in_link && i + 1 < end && self.cs[i + 1] == '[' => {
                self.try_link(i, end, depth, out, true)
            }
            '*' | '_' => self.try_emphasis(i, end, depth, in_link, out),
            '~' | '=' => self.try_pair(i, end, depth, in_link, out),
            _ => None,
        }
    }

    fn push_nested(&mut self, span: MarkSpan, in_link: bool, out: &mut Vec<MarkSpan>) -> usize {
        let next = span.end;
        let (is, ie, d) = (span.inner_start, span.inner_end, span.depth);
        let opaque = span.kind.is_opaque();
        out.push(span);
        if !opaque {
            self.parse_range(is, ie, d + 1, in_link, out);
        }
        next
    }

    fn try_code(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        out: &mut Vec<MarkSpan>,
    ) -> Option<usize> {
        let run = self.run_len(i, end, '`');
        let inner_start = i + run;
        let mut j = inner_start;
        while j < end {
            if self.cs[j] == '`' {
                let r = self.run_len(j, end, '`');
                if r == run && j > inner_start {
                    let span = MarkSpan {
                        kind: MarkKind::Code,
                        start: i,
                        end: j + r,
                        inner_start,
                        inner_end: j,
                        depth,
                        href: None,
                        label: None,
                    };
                    return Some(self.push_nested(span, false, out));
                }
                j += r;
            } else {
                j += 1;
            }
        }
        None
    }

    fn try_formula(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        out: &mut Vec<MarkSpan>,
    ) -> Option<usize> {
        // $$…$$ 展示形同产 formula 跨度（定界长 2，
        // 旧文法漏检后内层 $x$ 误成跨度）；单行
        // $$ 块由全文口径跳过、物化行升格 mathBlock
        // 在前，本跨度只承段内展示公式。
        let take = if i + 1 < end && self.cs[i + 1] == '$' {
            2
        } else {
            1
        };
        let inner_start = i + take;
        if inner_start >= end || self.cs[inner_start].is_whitespace() {
            return None;
        }
        let mut j = inner_start;
        while j < end {
            match self.cs[j] {
                '\\' => j += 2,
                '$' => {
                    if take == 2 && !(j + 1 < end && self.cs[j + 1] == '$') {
                        j += 1;
                        continue;
                    }
                    if j > inner_start && !self.cs[j - 1].is_whitespace() {
                        let span = MarkSpan {
                            kind: MarkKind::Formula,
                            start: i,
                            end: j + take,
                            inner_start,
                            inner_end: j,
                            depth,
                            href: None,
                            label: None,
                        };
                        return Some(self.push_nested(span, false, out));
                    }
                    return None;
                }
                _ => j += 1,
            }
        }
        None
    }

    /// 链接/图片/脚注：[文](url) / ![alt](src) /
    /// [^label] / [文][label] / [文][]。
    fn try_link(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        out: &mut Vec<MarkSpan>,
        image: bool,
    ) -> Option<usize> {
        let open = if image { i + 1 } else { i };
        // 脚注引用 [^label]：label 非空无空白/]。
        if !image && open + 1 < end && self.cs[open + 1] == '^' {
            let ls = open + 2;
            let mut j = ls;
            while j < end && !self.cs[j].is_whitespace() && self.cs[j] != ']' {
                j += 1;
            }
            if j > ls && j < end && self.cs[j] == ']' {
                // 定义行 [^label]: … 不是引用跨度。
                if j + 1 < end && self.cs[j + 1] == ':' {
                    return None;
                }
                let label: String = self.cs[ls..j].iter().collect();
                let span = MarkSpan {
                    kind: MarkKind::Footnote,
                    start: i,
                    end: j + 1,
                    inner_start: ls,
                    inner_end: j,
                    depth,
                    href: None,
                    label: Some(label),
                };
                return Some(self.push_nested(span, false, out));
            }
            return None;
        }
        // 链接文：平衡括号、转义跳过；文内不套链接。
        let text_start = open + 1;
        let mut j = text_start;
        let mut nest = 0usize;
        let text_end = loop {
            if j >= end {
                return None;
            }
            match self.cs[j] {
                '\\' => j += 2,
                '[' => {
                    nest += 1;
                    j += 1;
                }
                ']' => {
                    if nest == 0 {
                        break j;
                    }
                    nest -= 1;
                    j += 1;
                }
                _ => j += 1,
            }
        };
        if text_end == text_start && !image {
            // 空链接文不成跨度（种子 [文字](url) 有文）。
            // 图片 alt 可空。
            if !(text_end + 1 < end && self.cs[text_end + 1] == '(') {
                return None;
            }
        }
        let after = text_end + 1;
        if after < end && self.cs[after] == '(' {
            let (href, close) = self.parse_dest(after, end)?;
            let span = MarkSpan {
                kind: if image {
                    MarkKind::Image
                } else {
                    MarkKind::Link
                },
                start: i,
                end: close,
                inner_start: text_start,
                inner_end: text_end,
                depth,
                href: Some(href),
                label: None,
            };
            return Some(self.push_nested(span, true, out));
        }
        if !image && after < end && self.cs[after] == '[' {
            // 引用式 [文][label] / [文][]：无定义表
            // 上下文只产跨度、href=None 保字面。
            let ls = after + 1;
            let mut k = ls;
            while k < end && self.cs[k] != ']' {
                if self.cs[k] == '[' {
                    return None;
                }
                k += 1;
            }
            if k < end {
                let label: String = if k == ls {
                    self.cs[text_start..text_end].iter().collect()
                } else {
                    self.cs[ls..k].iter().collect()
                };
                let span = MarkSpan {
                    kind: MarkKind::Link,
                    start: i,
                    end: k + 1,
                    inner_start: text_start,
                    inner_end: text_end,
                    depth,
                    href: None,
                    label: Some(label),
                };
                return Some(self.push_nested(span, true, out));
            }
        }
        None
    }

    /// (dest "title") / (<dest>)：回 (href, full 末端)。
    fn parse_dest(&self, open: usize, end: usize) -> Option<(String, usize)> {
        let mut j = open + 1;
        while j < end && self.cs[j] == ' ' {
            j += 1;
        }
        let href: String;
        if j < end && self.cs[j] == '<' {
            let s = j + 1;
            let mut k = s;
            while k < end && self.cs[k] != '>' {
                if self.cs[k] == '<' {
                    return None;
                }
                k += 1;
            }
            if k >= end {
                return None;
            }
            href = self.cs[s..k].iter().collect();
            j = k + 1;
        } else {
            let s = j;
            let mut nest = 0usize;
            while j < end {
                match self.cs[j] {
                    '\\' if j + 1 < end => j += 2,
                    '(' => {
                        nest += 1;
                        j += 1;
                    }
                    ')' => {
                        if nest == 0 {
                            break;
                        }
                        nest -= 1;
                        j += 1;
                    }
                    c if c.is_whitespace() => break,
                    _ => j += 1,
                }
            }
            href = self.cs[s..j]
                .iter()
                .collect::<String>()
                .replace("\\(", "(")
                .replace("\\)", ")");
        }
        // 可选 title："…" / '…' / (…) 后须 )。
        while j < end && self.cs[j] == ' ' {
            j += 1;
        }
        if j < end && (self.cs[j] == '"' || self.cs[j] == '\'') {
            let q = self.cs[j];
            j += 1;
            while j < end && self.cs[j] != q {
                j += 1;
            }
            if j >= end {
                return None;
            }
            j += 1;
            while j < end && self.cs[j] == ' ' {
                j += 1;
            }
        }
        if j < end && self.cs[j] == ')' {
            Some((href, j + 1))
        } else {
            None
        }
    }

    fn run_len(&self, i: usize, end: usize, c: char) -> usize {
        let mut j = i;
        while j < end && self.cs[j] == c {
            j += 1;
        }
        j - i
    }

    /// */_ 强调族：*** 粗斜、** 粗、* 斜（_ 同理）。
    /// _ 族词内不触发（a_b_c 不成斜，CommonMark
    /// intraword 口径；* 族词内可触发、旧文法同）。
    fn try_emphasis(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        in_link: bool,
        out: &mut Vec<MarkSpan>,
    ) -> Option<usize> {
        let c = self.cs[i];
        let run = self.run_len(i, end, c);
        let (take, kind) = if run >= 3 {
            (3, MarkKind::BoldItalic)
        } else if run == 2 {
            (2, MarkKind::Bold)
        } else {
            (1, MarkKind::Italic)
        };
        // 词内判据只认 ASCII 字母数字：CJK 邻接
        // （与_斜_与）是中文正文常态，不算词内。
        if c == '_' && i > 0 && self.cs[i - 1].is_ascii_alphanumeric() {
            return None;
        }
        let delim: &'static str = match (c, take) {
            ('*', 3) => "***",
            ('*', 2) => "**",
            ('*', _) => "*",
            ('_', 3) => "___",
            ('_', 2) => "__",
            _ => "_",
        };
        let close = self.find_close(i, end, c, take, delim)?;
        let span = MarkSpan {
            kind,
            start: i,
            end: close + take,
            inner_start: i + take,
            inner_end: close,
            depth,
            href: None,
            label: None,
        };
        Some(self.push_nested(span, in_link, out))
    }

    /// ~~/== 成对族（单 ~ 上标不在本型集，旧文法同）。
    fn try_pair(
        &mut self,
        i: usize,
        end: usize,
        depth: usize,
        in_link: bool,
        out: &mut Vec<MarkSpan>,
    ) -> Option<usize> {
        let c = self.cs[i];
        if i + 1 >= end || self.cs[i + 1] != c {
            return None;
        }
        let (delim, kind) = if c == '~' {
            ("~~", MarkKind::Strikethrough)
        } else {
            ("==", MarkKind::Highlight)
        };
        let close = self.find_close(i, end, c, 2, delim)?;
        let span = MarkSpan {
            kind,
            start: i,
            end: close + 2,
            inner_start: i + 2,
            inner_end: close,
            depth,
            href: None,
            label: None,
        };
        Some(self.push_nested(span, in_link, out))
    }

    /// 找闭合定界符：内文非空、首尾非空白；跳过
    /// 转义/代码段/链接文括号；同定界符嵌套以
    /// 「前空白后非空白=内层开、前非空白=闭」计数
    /// （**a **b** c** 嵌套、**a** **b** 两段分立）。
    /// 斜体单 * 闭合扫描跳过 ** 串（内嵌粗体）。
    fn find_close(
        &mut self,
        open: usize,
        end: usize,
        c: char,
        take: usize,
        delim: &'static str,
    ) -> Option<usize> {
        let inner_start = open + take;
        if inner_start >= end || self.cs[inner_start].is_whitespace() {
            return None;
        }
        if let Some(&from) = self.no_close_from.get(delim) {
            if open >= from {
                return None;
            }
        }
        let mut j = inner_start;
        let mut nest = 0usize;
        let mut saw_candidate = false;
        while j < end {
            let ch = self.cs[j];
            if ch == '\\' && j + 1 < end {
                j += 2;
                continue;
            }
            if ch == '`' {
                // 代码段内定界符不计数。
                let r = self.run_len(j, end, '`');
                let mut k = j + r;
                let mut closed = None;
                while k < end {
                    if self.cs[k] == '`' && self.run_len(k, end, '`') == r {
                        closed = Some(k + r);
                        break;
                    }
                    k += 1;
                }
                j = closed.unwrap_or(j + r);
                continue;
            }
            if ch == c {
                let run = self.run_len(j, end, c);
                if take == 1 && run >= 2 && (c == '*' || c == '_') {
                    // 内嵌粗体/粗斜串整跳（其闭合串同理），
                    // 单字闭合不落在串内。
                    j += run;
                    continue;
                }
                if run >= take {
                    let prev_ok = j > inner_start && !self.cs[j - 1].is_whitespace();
                    let next = j + take;
                    let next_ok = next < end && !self.cs[next].is_whitespace();
                    let underscore_close_ok =
                        c != '_' || next >= end || !self.cs[next].is_ascii_alphanumeric();
                    if prev_ok && underscore_close_ok {
                        saw_candidate = true;
                        if nest == 0 {
                            // 闭合串长于 take 时只取尾部
                            // take 字（*a** 斜体闭于末字，
                            // 与 CommonMark 右对齐同向）。
                            return Some(j + run - take);
                        }
                        nest -= 1;
                        j += take;
                        continue;
                    }
                    if next_ok && (j == inner_start || self.cs[j - 1].is_whitespace()) {
                        // 内层开（同型嵌套）。
                        nest += 1;
                        j += take;
                        continue;
                    }
                    j += run;
                    continue;
                }
                j += run;
                continue;
            }
            j += 1;
        }
        if !saw_candidate {
            let e = self.no_close_from.entry(delim).or_insert(usize::MAX);
            *e = (*e).min(open);
        }
        None
    }
}

/// 行内面编辑回写单源（2026-12-14 面板统一裁定）：
/// 预览面单击开编辑框面板，保存按「型 + 同型序位 +
/// 旧内文」三重身份定位源码跨度，只换内文、定界符/
/// 头/变体/url 全保。型集：bold/italic/boldItalic/
/// strikethrough/highlight/code/formula/link/
/// footnote/hashtag/wiki/atom:<type>。定位不到或旧
/// 文对不上回 None（消费方不落盘、记 Diag），绝不
/// 猜测改写。空新文 = 删该面全跨度（与原子子编辑
/// 空删同口径；脚注空删只删引用、定义留存）。
/// 脚注改标签时引用与定义行同步换标。
pub fn replace_inline_face(
    text: &str,
    kind: &str,
    occurrence: usize,
    old_inner: &str,
    new_inner: &str,
) -> Option<String> {
    let cs: Vec<char> = text.chars().collect();
    let slice = |a: usize, b: usize| -> String { cs[a..b].iter().collect() };
    let splice = |a: usize, b: usize, mid: &str| -> String {
        let mut out = slice(0, a);
        out.push_str(mid);
        out.push_str(&slice(b, cs.len()));
        out
    };
    if let Some(ty) = kind.strip_prefix("atom:") {
        let mut seen = 0usize;
        let mut i = 0usize;
        while i < cs.len() {
            if cs[i] == '[' {
                if let Some((t, header, inner, consumed)) =
                    crate::inline_atom::scan_atom_md_at(&cs, i)
                {
                    if t == ty {
                        if seen == occurrence {
                            if inner != old_inner {
                                return None;
                            }
                            if new_inner.is_empty() {
                                return Some(splice(i, i + consumed, ""));
                            }
                            let rebuilt = crate::inline_atom::atom_to_md(
                                ty,
                                header.as_deref(),
                                new_inner,
                            );
                            return Some(splice(i, i + consumed, &rebuilt));
                        }
                        seen += 1;
                    }
                    i += consumed;
                    continue;
                }
            }
            i += 1;
        }
        return None;
    }
    if kind == "hashtag" {
        let spans = crate::md::tag_spans(text);
        let &(a, b) = spans.get(occurrence)?;
        if slice(a, b) != old_inner {
            return None;
        }
        return Some(splice(a, b, new_inner));
    }
    if kind == "wiki" {
        // [[目标|标签]] / [[目标]]：内文 = 显示标签
        // （无标签时为目标本身）；改标签保目标。
        let mut seen = 0usize;
        let mut i = 0usize;
        while i + 1 < cs.len() {
            if cs[i] == '[' && cs[i + 1] == '['
                && crate::inline_atom::scan_atom_md_at(&cs, i).is_none()
            {
                if let Some(rel) = cs[i + 2..]
                    .windows(2)
                    .position(|w| w == [']', ']'])
                {
                    let inner = slice(i + 2, i + 2 + rel);
                    let label = inner
                        .split_once('|')
                        .map(|(_, l)| l.to_string())
                        .unwrap_or_else(|| inner.clone());
                    if seen == occurrence {
                        if label != old_inner {
                            return None;
                        }
                        if new_inner.is_empty() {
                            return Some(splice(i, i + 2 + rel + 2, ""));
                        }
                        let target = inner
                            .split_once('|')
                            .map(|(t, _)| t.to_string())
                            .unwrap_or_else(|| inner.clone());
                        let rebuilt = if target == new_inner {
                            format!("[[{target}]]")
                        } else {
                            format!("[[{target}|{new_inner}]]")
                        };
                        return Some(splice(i, i + 2 + rel + 2, &rebuilt));
                    }
                    seen += 1;
                    i += 2 + rel + 2;
                    continue;
                }
            }
            i += 1;
        }
        return None;
    }
    let spans: Vec<MarkSpan> = inline_mark_spans(text)
        .into_iter()
        .filter(|sp| sp.kind.as_str() == kind)
        .collect();
    let sp = spans.get(occurrence)?;
    let inner = slice(sp.inner_start, sp.inner_end);
    if kind == "footnote" {
        let label = sp.label.clone().unwrap_or_else(|| inner.clone());
        if label != old_inner && inner != old_inner {
            return None;
        }
        if new_inner.is_empty() {
            return Some(splice(sp.start, sp.end, ""));
        }
        // 引用与定义行同步换标（定义形 [^label]:）。
        let mut out = splice(sp.inner_start, sp.inner_end, new_inner);
        let def_old = format!("[^{label}]:");
        if let Some(pos) = out.find(&def_old) {
            out.replace_range(
                pos..pos + def_old.len(),
                &format!("[^{new_inner}]:"),
            );
        }
        return Some(out);
    }
    if inner != old_inner {
        return None;
    }
    if new_inner.is_empty() {
        return Some(splice(sp.start, sp.end, ""));
    }
    Some(splice(sp.inner_start, sp.inner_end, new_inner))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn kinds(text: &str) -> Vec<(&'static str, usize, usize)> {
        inline_mark_spans_line(text)
            .iter()
            .map(|s| (s.kind.as_str(), s.inner_start, s.inner_end))
            .collect()
    }

    #[test]
    fn mark_grammar_types() {
        assert_eq!(kinds("**粗**"), vec![("bold", 2, 3)]);
        assert_eq!(kinds("__粗__"), vec![("bold", 2, 3)]);
        assert_eq!(kinds("*斜*"), vec![("italic", 1, 2)]);
        assert_eq!(kinds("_斜_"), vec![("italic", 1, 2)]);
        assert_eq!(kinds("***粗斜***"), vec![("boldItalic", 3, 5)]);
        assert_eq!(kinds("___粗斜___"), vec![("boldItalic", 3, 5)]);
        assert_eq!(kinds("~~删~~"), vec![("strikethrough", 2, 3)]);
        assert_eq!(kinds("==亮=="), vec![("highlight", 2, 3)]);
        assert_eq!(kinds("`码`"), vec![("code", 1, 2)]);
        assert_eq!(kinds("``a`b``"), vec![("code", 2, 5)]);
        assert_eq!(kinds("$x+1$"), vec![("formula", 1, 4)]);
        let link = inline_mark_spans_line("[文](https://e.com/a_(b))");
        assert_eq!(link.len(), 1);
        assert_eq!(link[0].kind, MarkKind::Link);
        assert_eq!(link[0].href.as_deref(), Some("https://e.com/a_(b)"));
        let foot = inline_mark_spans_line("文[^n1]尾");
        assert_eq!(foot[0].kind, MarkKind::Footnote);
        assert_eq!(foot[0].label.as_deref(), Some("n1"));
        let img = inline_mark_spans_line("![图](https://e.com/i.png)");
        assert_eq!(img[0].kind, MarkKind::Image);
    }

    #[test]
    fn mark_grammar_nested_and_escape() {
        // 异型嵌套：外 bold 内 italic，depth 记账。
        let s = inline_mark_spans_line("**粗*斜*粗**");
        assert_eq!(s.len(), 2);
        assert_eq!((s[0].kind, s[0].depth), (MarkKind::Bold, 0));
        assert_eq!((s[1].kind, s[1].depth), (MarkKind::Italic, 1));
        // 同型嵌套与两段分立不混。
        let s = inline_mark_spans_line("**a **b** c**");
        assert_eq!(s.len(), 2);
        assert_eq!(s[1].depth, 1);
        let s = inline_mark_spans_line("**a** **b**");
        assert_eq!(s.len(), 2);
        assert!(s.iter().all(|x| x.depth == 0));
        // 链接文内标记嵌套、链接内不套链接。
        let s = inline_mark_spans_line("[**粗**](https://e.com)");
        assert_eq!(s.len(), 2);
        assert_eq!(s[1].kind, MarkKind::Bold);
        // 转义定界符不成标记、产 escape 跨度。
        let s = inline_mark_spans_line("\\*非斜\\*");
        assert_eq!(s.len(), 2);
        assert!(s.iter().all(|x| x.kind == MarkKind::Escape));
        // 代码/公式内定界符不解析。
        assert_eq!(kinds("`**粗**`").len(), 1);
        assert_eq!(kinds("$**x**$").len(), 1);
        // 粗体内代码含 ** 不误闭。
        let s = inline_mark_spans_line("**a `**` b**");
        assert_eq!(s[0].kind, MarkKind::Bold);
        assert_eq!(s[0].inner_end, 10);
    }

    #[test]
    fn mark_grammar_negative() {
        // 散星/空内文/首尾空白/词内下划线不成标记。
        assert!(kinds("a * b").is_empty());
        assert!(kinds("****").is_empty());
        assert!(kinds("** 粗 **").is_empty());
        assert!(kinds("a_b_c").is_empty());
        assert!(kinds("a__b__c").is_empty());
        assert!(kinds("== ==").is_empty());
        assert!(kinds("$ x $").is_empty());
        assert_eq!(kinds("$$x$$"), vec![("formula", 2, 3)]);
        assert!(kinds("[文] (https://e.com)").is_empty());
        assert!(kinds("[^1]: 定义").is_empty());
        assert!(kinds("未闭 **粗").is_empty());
        // 围栏/$$ 块内跳过（全文口径）。
        assert!(inline_mark_spans("```\n**粗**\n```").is_empty());
        assert!(inline_mark_spans("$$\n**粗**\n$$").is_empty());
        assert_eq!(inline_mark_spans("**粗**\n*斜*").len(), 2);
    }

    #[test]
    fn mark_grammar_perf_long_line() {
        // 长段：2 万组标记 + 密布未闭合定界符，
        // 断言产出正确且不超时（no_close 守卫）。
        let mut s = String::new();
        for _ in 0..20_000 {
            s.push_str("**粗**文*斜* ");
        }
        let spans = inline_mark_spans_line(&s);
        assert_eq!(spans.len(), 40_000);
        let mut t = String::new();
        for _ in 0..50_000 {
            t.push_str("**a ");
        }
        // 未闭合串不成标记、字面保真，不爆栈不挂死
        // （no_close 守卫使全程近线性）。
        let spans = inline_mark_spans_line(&t);
        assert!(spans.is_empty());
        let mut u = String::new();
        for _ in 0..50_000 {
            u.push_str("** ");
        }
        assert!(inline_mark_spans_line(&u).is_empty());
    }
    #[test]
    fn replace_inline_face_marks() {
        let t = "Ttt **文字**==文字== #标签 [^7]\n\n[^7]: 注";
        assert_eq!(
            replace_inline_face(t, "bold", 0, "文字", "粗文").unwrap(),
            "Ttt **粗文**==文字== #标签 [^7]\n\n[^7]: 注"
        );
        assert_eq!(
            replace_inline_face(t, "highlight", 0, "文字", "亮文").unwrap(),
            "Ttt **文字**==亮文== #标签 [^7]\n\n[^7]: 注"
        );
        assert_eq!(
            replace_inline_face(t, "hashtag", 0, "#标签", "#新标").unwrap(),
            "Ttt **文字**==文字== #新标 [^7]\n\n[^7]: 注"
        );
        assert_eq!(
            replace_inline_face(t, "footnote", 0, "7", "9").unwrap(),
            "Ttt **文字**==文字== #标签 [^9]\n\n[^9]: 注"
        );
        // 旧文对不上 / 序位越界 / 型不存在：不改写。
        assert!(replace_inline_face(t, "bold", 0, "别文", "x").is_none());
        assert!(replace_inline_face(t, "bold", 1, "文字", "x").is_none());
        assert!(replace_inline_face(t, "italic", 0, "文字", "x").is_none());
        // 空新文删面保邻文。
        assert_eq!(
            replace_inline_face(t, "bold", 0, "文字", "").unwrap(),
            "Ttt ==文字== #标签 [^7]\n\n[^7]: 注"
        );
        // 同文同型序位定位第二处，不串第一处。
        let t2 = "**同** 与 **同**";
        assert_eq!(
            replace_inline_face(t2, "bold", 1, "同", "异").unwrap(),
            "**同** 与 **异**"
        );
        // 链接保 url、代码/公式保定界。
        assert_eq!(
            replace_inline_face("[文](https://e.com) `7` $x$", "link", 0, "文", "新")
                .unwrap(),
            "[新](https://e.com) `7` $x$"
        );
        assert_eq!(
            replace_inline_face("[文](https://e.com) `7` $x$", "code", 0, "7", "8")
                .unwrap(),
            "[文](https://e.com) `8` $x$"
        );
        assert_eq!(
            replace_inline_face("[文](https://e.com) `7` $x$", "formula", 0, "x", "y")
                .unwrap(),
            "[文](https://e.com) `7` $y$"
        );
    }

    #[test]
    fn replace_inline_face_atoms() {
        let t = "前 [[moment-quote:The most]] [[moment-callout:warning:提示]] 后";
        assert_eq!(
            replace_inline_face(t, "atom:quote", 0, "The most", "引文").unwrap(),
            "前 [[moment-quote:引文]] [[moment-callout:warning:提示]] 后"
        );
        // callout 变体保真。
        assert_eq!(
            replace_inline_face(t, "atom:callout", 0, "提示", "警示").unwrap(),
            "前 [[moment-quote:The most]] [[moment-callout:warning:警示]] 后"
        );
        assert!(replace_inline_face(t, "atom:quote", 0, "别文", "x").is_none());
        // wiki 改标签保目标。
        assert_eq!(
            replace_inline_face("见 [[目标页|旧标]]", "wiki", 0, "旧标", "新标")
                .unwrap(),
            "见 [[目标页|新标]]"
        );
    }
}
