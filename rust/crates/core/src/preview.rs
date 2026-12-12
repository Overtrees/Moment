//! 首页摘要预览剥除单源（Phase 3 文本下沉 A2）：原 Web
//! list.rs strip_markdown 全规则链 + strip_tag_tokens 与
//! iOS MomentHomeDerive.strip* 移植双份（约 1045 行）归一
//! 至此。Web 直消费本模块、iOS 经 FFI
//! strip_markdown_preview 消费，规则只此一份。
//!
//! 分叉裁定（注账）：
//! - 围栏占位词由 fence_label 入参承接 i18n（双端传
//!   slash.code_block 本地化词）；Web 旧实现全语言硬编码
//!   「代码块」，归一后非中文随语言本地化（与 iOS 旧口径
//!   一致、行为更优），中文逐字不变。
//! - 截断统一 Unicode 标量计数（Web chars().take 旧口径）；
//!   iOS 旧 prefix 为字素簇计数，组合字/emoji 序列在界
//!   上时 iOS 摘要可多含数个标量——归一后双端逐字一致。
//! - 标签文法走 md::tag_spans 标量口径；iOS 旧手写扫描为
//!   字素簇 allSatisfy，组合记号串（如 e+U+0301）旧判整
//!   簇非标签字、新判首标量成标签，属单源收敛的既定细差。

/// 删除全部 #标签词（不限已收集标签，文法经
/// md::tag_spans 单点）；仅 trim 两端、不折叠空格。
pub fn strip_tag_tokens(text: &str) -> String {
    let chars: Vec<char> = text.chars().collect();
    let spans = crate::tag_spans(text);
    let mut out = String::new();
    let mut cur = 0usize;
    for (s, e) in spans {
        out.extend(&chars[cur..s]);
        cur = e;
    }
    out.extend(&chars[cur..]);
    out.trim().to_string()
}

/// 原版 editor.md.js stripMarkdownForPreview 的逐条移植为基底，
/// 2026-12-10 列表预览露 Markdown 修复补齐本应用自身产生/
/// 分类的全部形态（md_classify 认的 MD 源段落：callout 标记/
/// 任务勾选/嵌套列表/表格/分隔线/setext/波浪围栏/未闭合围栏，
/// 与字面行内形：原子扩展语法/引用式链接/自动链接/双反引号/
/// 嵌套强调/转义）——凡编辑面渲染为格式者，卡面摘要不得露
/// 语法原文；字面文本（无分隔行的管道、行中 ---、未闭合单行
/// 围栏等）负对照保留。全部替换用手工扫描器实现
/// （scan_replace + 各 try_* 匹配器 + 行级 pass），不引入
/// regex 引擎（体积账：+1.4MB wasm，且其不支持预查）。
/// 链序要点：原子语法最先展开（内文 MD 续走全链）；围栏先于
/// 行级 pass（代码内容里的表格/分隔行随围栏整段换占位词，
/// 不被行级规则误剥）；callout 标记先于引用剥除；转义还原
/// 最后（\$ 不被公式规则误剥、还原后显字面 $）。
pub fn strip_markdown(text: &str, fence_label: &str) -> String {
    let s = strip_atom_syntax(text);
    let s = scan_replace(&s, try_footnote_def, |_| String::new());
    let fence_text = format!(" {fence_label} ");
    let s = scan_replace(&s, try_fence, |_| fence_text.clone());
    let s = strip_tables(&s);
    let s = strip_divider_lines(&s);
    let s = strip_atx_closing(&s);
    let s = strip_link_def_lines(&s);
    let s = scan_replace(&s, try_wiki_pipe, emit_cap);
    let s = scan_replace(&s, try_wiki, emit_cap);
    let s = scan_replace(&s, try_footnote_ref, |_| String::new());
    let s = scan_replace(&s, try_math_block, emit_cap);
    let s = scan_replace(&s, try_sup_paren, emit_cap);
    let s = scan_replace(&s, try_sup, emit_cap);
    let s = scan_replace(&s, try_sub_paren, emit_cap);
    let s = strip_single_tilde_sub(&s);
    let s = scan_replace(&s, try_highlight, emit_cap);
    let s = scan_replace(&s, try_code_span, emit_cap);
    let s = scan_replace(&s, try_image, emit_cap);
    let s = scan_replace(&s, try_link, emit_cap);
    let s = scan_replace(&s, try_link_ref, emit_cap);
    let s = scan_replace(&s, try_autolink, emit_cap);
    let s = scan_replace(&s, try_callout_marker, emit_cap);
    let s = scan_replace(&s, try_heading, emit_cap);
    let s = scan_replace(&s, try_quote, emit_cap);
    let s = scan_replace(&s, try_bullet, emit_cap);
    let s = scan_replace(&s, try_numbered, emit_cap);
    let s = paired(&s, "**", '*');
    let s = paired(&s, "__", '_');
    let s = paired(&s, "*", '*');
    let s = paired(&s, "_", '_');
    let s = paired(&s, "~~", '~');
    let s = strip_math_inline(&s);
    let s = strip_escapes(&s);
    let s = collapse_newlines(&s);
    let s = collapse_spaces(&s);
    s.trim().to_string()
}

/// 行内原子扩展语法展开：`[[moment-<slug>:…]]` →
/// 内文原文（续走全链剥标记；列表内文含 list-item
/// 子语法递归展开、头 JSON 不入预览；无内文型
/// divider/image/gallery 展开为空、与 plain_text
/// 同面）。扫描单源 = inline_atom::scan_atom_md_at
/// （转义/闭合口径与导入一致）；不成立的形（未闭
/// 合/普通 wiki）原样透传、由后续 wiki 规则处置。
/// 字面文本里写出该形即保留语法，与导入识别同口
/// 径（登记在案）。
fn strip_atom_syntax(s: &str) -> String {
    if !s.contains("[[moment-") {
        return s.to_string();
    }
    let chars: Vec<char> = s.chars().collect();
    let mut out = String::with_capacity(s.len());
    let mut i = 0usize;
    while i < chars.len() {
        if chars[i] == '[' {
            if let Some((_, _, inner, consumed)) =
                crate::scan_atom_md_at(&chars, i)
            {
                out.push_str(&strip_atom_syntax(&inner));
                i += consumed;
                continue;
            }
        }
        out.push(chars[i]);
        i += 1;
    }
    out
}

/// 替换文本 = 捕获组内容（原版的 "$1"）。
fn emit_cap(cap: Option<&[char]>) -> String {
    cap.map(|c| c.iter().collect()).unwrap_or_default()
}

/// 左到右扫描替换骨架：try_match 在 char 下标 i 处尝试匹配，成功
/// 返回 (匹配总长, Option<(捕获起, 捕获止)>)（下标均相对 i）；
/// 失败则原样输出当前字符并前进 1。与正则 replace_all 的
/// 最左、非重叠语义一致。
fn scan_replace(
    s: &str,
    try_match: impl Fn(&[char], usize) -> Option<(usize, Option<(usize, usize)>)>,
    emit: impl Fn(Option<&[char]>) -> String,
) -> String {
    let chars: Vec<char> = s.chars().collect();
    let n = chars.len();
    let mut out = String::with_capacity(s.len());
    let mut i = 0usize;
    while i < n {
        match try_match(&chars, i) {
            Some((len, cap)) => {
                let slice = cap.map(|(a, b)| &chars[i + a..i + b]);
                out.push_str(&emit(slice));
                i += len.max(1);
            }
            None => {
                out.push(chars[i]);
                i += 1;
            }
        }
    }
    out
}

/// 从 j 起消费满足 pred 的字符，返回结束下标。
fn eat(chars: &[char], mut j: usize, pred: impl Fn(char) -> bool) -> usize {
    while j < chars.len() && pred(chars[j]) {
        j += 1;
    }
    j
}

/// 判定 chars[i..] 是否以 lit 开头。
fn starts(chars: &[char], i: usize, lit: &str) -> bool {
    lit.chars()
        .enumerate()
        .all(|(k, c)| chars.get(i + k) == Some(&c))
}

/// 表格行级剥除：仅当存在分隔行（`|---|---|` 形，
/// 含 `|` 且各单元格为 `:?-+:?`）时，其上下连续含
/// `|` 的行作表格块——分隔行整行删除、数据行拆格
/// 以空格拼接（`\|` 还原字面管道、边缘管道不产空
/// 格）。无分隔行的管道文本（散文「甲 | 乙」）原样
/// 保留（负对照）。行数守恒（删行以空行占位），行
/// 锚规则的坐标不漂移。
fn strip_tables(s: &str) -> String {
    if !s.contains('|') {
        return s.to_string();
    }
    let lines: Vec<&str> = s.split('\n').collect();
    let is_sep = |line: &str| -> bool {
        let t = line.trim();
        if !t.contains('|') || !t.contains('-') {
            return false;
        }
        let cells = split_table_cells(t);
        !cells.is_empty()
            && cells.iter().all(|c| {
                let c = c.trim();
                !c.is_empty()
                    && c.chars().all(|ch| ch == '-' || ch == ':')
                    && c.contains('-')
            })
    };
    let mut in_table = vec![false; lines.len()];
    let mut sep_row = vec![false; lines.len()];
    for i in 0..lines.len() {
        if is_sep(lines[i]) {
            sep_row[i] = true;
            in_table[i] = true;
            let mut j = i;
            while j > 0 && lines[j - 1].contains('|') && !lines[j - 1].trim().is_empty() {
                j -= 1;
                in_table[j] = true;
            }
            let mut k = i;
            while k + 1 < lines.len()
                && lines[k + 1].contains('|')
                && !lines[k + 1].trim().is_empty()
            {
                k += 1;
                in_table[k] = true;
            }
        }
    }
    if !sep_row.iter().any(|b| *b) {
        return s.to_string();
    }
    lines
        .iter()
        .enumerate()
        .map(|(i, line)| {
            if sep_row[i] {
                String::new()
            } else if in_table[i] {
                split_table_cells(line.trim())
                    .iter()
                    .map(|c| c.trim().replace("\\|", "|"))
                    .filter(|c| !c.is_empty())
                    .collect::<Vec<_>>()
                    .join(" ")
            } else {
                line.to_string()
            }
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// 表格行拆格：未转义 `|` 为界，首尾边缘管道产的
/// 空格丢弃（`| 甲 | 乙 |` → [甲, 乙]）。
fn split_table_cells(line: &str) -> Vec<String> {
    let mut cells: Vec<String> = Vec::new();
    let mut cur = String::new();
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        if c == '\\' && chars.peek() == Some(&'|') {
            cur.push('\\');
            cur.push(chars.next().unwrap());
        } else if c == '|' {
            cells.push(std::mem::take(&mut cur));
        } else {
            cur.push(c);
        }
    }
    cells.push(cur);
    if cells.first().is_some_and(|c| c.trim().is_empty()) {
        cells.remove(0);
    }
    if cells.last().is_some_and(|c| c.trim().is_empty()) {
        cells.pop();
    }
    cells
}

/// 分隔线/setext 下划线整行删除：行内仅 ≥3 个同字
/// 符 `-`/`*`/`_`（可带空格，含 `---` 分隔与 setext
/// 二级下划线），或 ≥2 个 `=`（setext 一级下划线）。
/// 行中出现的 `---`（散文破折）与 `--`/`=` 单符不
/// 动（负对照）。行数守恒同 strip_tables。
fn strip_divider_lines(s: &str) -> String {
    s.split('\n')
        .map(|line| {
            let t = line.trim();
            let solid: Vec<char> =
                t.chars().filter(|c| *c != ' ' && *c != '\t').collect();
            let divider = solid.len() >= 3
                && matches!(solid[0], '-' | '*' | '_')
                && solid.iter().all(|c| *c == solid[0]);
            let setext =
                solid.len() >= 2 && solid.iter().all(|c| *c == '=');
            if divider || setext {
                String::new()
            } else {
                line.to_string()
            }
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// ATX 标题收尾井号剥除：`## 标题 ##` → `## 标题`
/// （收尾须空格+井号串+行尾，且行首确为标题形；
/// 散文行尾的 `##` 不动，负对照）。
fn strip_atx_closing(s: &str) -> String {
    s.split('\n')
        .map(|line| {
            let body = line.trim_start_matches([' ', '\t']);
            if line.len() - body.len() > 3 {
                return line.to_string();
            }
            let hashes = body.chars().take_while(|c| *c == '#').count();
            if hashes == 0
                || hashes > 6
                || !matches!(body[hashes..].chars().next(), Some(' ' | '\t'))
            {
                return line.to_string();
            }
            let trimmed = line.trim_end();
            let tail = trimmed.chars().rev().take_while(|c| *c == '#').count();
            if tail == 0 || tail >= trimmed.len() {
                return line.to_string();
            }
            let before = &trimmed[..trimmed.len() - tail];
            if before.ends_with([' ', '\t'])
                && !before.trim_end().is_empty()
                && before.trim().chars().any(|c| c != '#')
            {
                before.trim_end().to_string()
            } else {
                line.to_string()
            }
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// 引用式链接定义行删除：`[id]: https://…`（可带
/// 尖角 URL 与引号标题）。URL 形门控（协议/ www./
/// mailto:/站内路径/锚点）——`[注]: 这是说明` 的散
/// 文冒号行不误删（负对照）；脚注定义另有专则先行。
fn strip_link_def_lines(s: &str) -> String {
    s.split('\n')
        .map(|line| {
            let t = line.trim_start_matches([' ', '\t']);
            if line.len() - t.len() > 3 || !t.starts_with('[') {
                return line.to_string();
            }
            let Some(close) = t.find("]:") else {
                return line.to_string();
            };
            if close <= 1 || t[1..close].starts_with('^') {
                return line.to_string();
            }
            let rest = t[close + 2..].trim();
            let url = rest
                .strip_prefix('<')
                .and_then(|r| r.split('>').next())
                .unwrap_or_else(|| rest.split_whitespace().next().unwrap_or(""));
            let url_like = url.contains("://")
                || url.starts_with("www.")
                || url.starts_with("mailto:")
                || url.starts_with('/')
                || url.starts_with('#');
            if url_like {
                String::new()
            } else {
                line.to_string()
            }
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// 反斜杠转义还原：`\` + ASCII 标点 → 标点本身
/// （字面显字）；`\` + 其他字符原样保留（Windows
/// 路径/公式命令不误伤）。链尾执行：\$ 先经公式
/// 规则判转义保留、此处还原为字面 $。
fn strip_escapes(s: &str) -> String {
    if !s.contains('\\') {
        return s.to_string();
    }
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some(n) if n.is_ascii_punctuation() => out.push(n),
                Some(n) => {
                    out.push('\\');
                    out.push(n);
                }
                None => out.push('\\'),
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// 脚注定义 ^\[\^[^\]]+\]:.*(?:\n[ \t]+.*)*$（仅行首）：整段删除。
fn try_footnote_def(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if i > 0 && chars[i - 1] != '\n' {
        return None;
    }
    if !starts(chars, i, "[^") {
        return None;
    }
    let j = eat(chars, i + 2, |c| c != ']');
    if j == i + 2 || !starts(chars, j, "]:") {
        return None;
    }
    let mut end = eat(chars, j + 2, |c| c != '\n');
    while end < chars.len()
        && chars[end] == '\n'
        && matches!(chars.get(end + 1), Some(' ' | '\t'))
    {
        let line = eat(chars, end + 1, |c| c == ' ' || c == '\t');
        end = eat(chars, line, |c| c != '\n');
    }
    Some((end - i, None))
}

/// \[\[([^\]|]+)\|([^\]]+)\]\] → $2。
fn try_wiki_pipe(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "[[") {
        return None;
    }
    let g1_end = eat(chars, i + 2, |c| c != ']' && c != '|');
    if g1_end == i + 2 || chars.get(g1_end) != Some(&'|') {
        return None;
    }
    let g2_start = g1_end + 1;
    let g2_end = eat(chars, g2_start, |c| c != ']');
    if g2_end == g2_start || !starts(chars, g2_end, "]]" ) {
        return None;
    }
    Some((g2_end + 2 - i, Some((g2_start - i, g2_end - i))))
}

/// \[\[([^\]]+)\]\] → $1。
fn try_wiki(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "[[") {
        return None;
    }
    let g_end = eat(chars, i + 2, |c| c != ']');
    if g_end == i + 2 || !starts(chars, g_end, "]]") {
        return None;
    }
    Some((g_end + 2 - i, Some((2, g_end - i))))
}

/// \[\^([^\]]+)\] → 删除。
fn try_footnote_ref(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "[^") {
        return None;
    }
    let g_end = eat(chars, i + 2, |c| c != ']');
    if g_end == i + 2 || chars.get(g_end) != Some(&']') {
        return None;
    }
    Some((g_end + 1 - i, None))
}

/// \$\$(.*?)\$\$（惰性）→ $1。
fn try_math_block(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "$$") {
        return None;
    }
    let mut k = i + 2;
    while k + 1 < chars.len() + 1 {
        if starts(chars, k, "$$") {
            return Some((k + 2 - i, Some((2, k - i))));
        }
        k += 1;
        if k >= chars.len() {
            return None;
        }
    }
    None
}

/// \^(([^()\n]+)\)\^ → $1。
fn try_sup_paren(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    paren_form(chars, i, "^(", ")^")
}

/// ~\(([^()\n]+)\)~ → $1。
fn try_sub_paren(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    paren_form(chars, i, "~(", ")~")
}

fn paren_form(
    chars: &[char],
    i: usize,
    open: &str,
    close: &str,
) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, open) {
        return None;
    }
    let body_start = i + 2;
    let body_end = eat(chars, body_start, |c| !matches!(c, '(' | ')' | '\n'));
    if body_end == body_start || !starts(chars, body_end, close) {
        return None;
    }
    Some((body_end + 2 - i, Some((2, body_end - i))))
}

/// \^([A-Za-z0-9][A-Za-z0-9,+\-]*)\^ → $1。
fn try_sup(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if chars.get(i) != Some(&'^') {
        return None;
    }
    let first = *chars.get(i + 1)?;
    if !first.is_ascii_alphanumeric() {
        return None;
    }
    let body_end = eat(chars, i + 2, |c| {
        c.is_ascii_alphanumeric() || matches!(c, ',' | '+' | '-')
    });
    if chars.get(body_end) != Some(&'^') {
        return None;
    }
    Some((body_end + 1 - i, Some((1, body_end - i))))
}

/// ==([^=]+)== → $1。
fn try_highlight(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "==") {
        return None;
    }
    let body_end = eat(chars, i + 2, |c| c != '=');
    if body_end == i + 2 || !starts(chars, body_end, "==") {
        return None;
    }
    Some((body_end + 2 - i, Some((2, body_end - i))))
}

/// ```.*?``` / ~~~.*?~~~（惰性，同字符闭合）→
/// 「 代码块 」。未闭合但多行（开围栏后有换行，
/// md_classify 同认代码块到段尾）整段换占位词；
/// 单行未闭合（```未闭合 字面）不匹配、原文保留
/// （负对照）。
fn try_fence(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    let fence = if starts(chars, i, "```") {
        "```"
    } else if starts(chars, i, "~~~") {
        "~~~"
    } else {
        return None;
    };
    let mut k = i + 3;
    loop {
        if starts(chars, k, fence) {
            return Some((k + 3 - i, None));
        }
        if k >= chars.len() {
            // 未闭合：开围栏行之后仍有行才作代码块
            // （取到文末）；单行字面保留。
            if chars[i + 3..].contains(&'\n') {
                return Some((chars.len() - i, None));
            }
            return None;
        }
        k += 1;
    }
}

/// 反引号串定界代码跨度：开串 n 个、闭串同长
/// （``双反引号 ` 内`` 形，编辑面折字面产出）→
/// 内文；内文首尾各一空格且非全空格时剥一层
/// （CommonMark 内衬口径）。无同长闭串不匹配。
fn try_code_span(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if chars.get(i) != Some(&'`') {
        return None;
    }
    let open_end = eat(chars, i, |c| c == '`');
    let n = open_end - i;
    let mut k = open_end;
    while k < chars.len() {
        if chars[k] == '`' {
            let run_end = eat(chars, k, |c| c == '`');
            if run_end - k == n && k > open_end {
                let (mut a, mut b) = (open_end, k);
                if b - a >= 2
                    && chars[a] == ' '
                    && chars[b - 1] == ' '
                    && chars[a..b].iter().any(|c| *c != ' ')
                {
                    a += 1;
                    b -= 1;
                }
                return Some((run_end - i, Some((a - i, b - i))));
            }
            k = run_end;
        } else {
            k += 1;
        }
    }
    None
}

/// !\[([^\]]*)\]\(([^\)]+)\) → $1。
fn try_image(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if !starts(chars, i, "![") {
        return None;
    }
    let alt_end = eat(chars, i + 2, |c| c != ']');
    if !starts(chars, alt_end, "](") {
        return None;
    }
    let url_end = eat(chars, alt_end + 2, |c| c != ')');
    if url_end == alt_end + 2 || chars.get(url_end) != Some(&')') {
        return None;
    }
    Some((url_end + 1 - i, Some((2, alt_end - i))))
}

/// \[([^\]]+)\]\(([^\)]+)\) → $1。
fn try_link(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if chars.get(i) != Some(&'[') {
        return None;
    }
    let text_end = eat(chars, i + 1, |c| c != ']');
    if text_end == i + 1 || !starts(chars, text_end, "](") {
        return None;
    }
    let url_end = eat(chars, text_end + 2, |c| c != ')');
    if url_end == text_end + 2 || chars.get(url_end) != Some(&')') {
        return None;
    }
    Some((url_end + 1 - i, Some((1, text_end - i))))
}

/// 引用式链接 \[([^\]]+)\]\[[^\]]*\] → $1（含折叠
/// 形 [文字][]）。图片引用形 ![图][id] 由 try_image
/// 不命中后落此：! 保留、括号剥除（图注显字）。
fn try_link_ref(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if chars.get(i) != Some(&'[') {
        return None;
    }
    let text_end = eat(chars, i + 1, |c| c != ']');
    if text_end == i + 1 || !starts(chars, text_end, "][") {
        return None;
    }
    let label_end = eat(chars, text_end + 2, |c| c != ']');
    if chars.get(label_end) != Some(&']') {
        return None;
    }
    Some((label_end + 1 - i, Some((1, text_end - i))))
}

/// 自动链接 <scheme:…> / <邮箱> → 内文。无冒号无
/// @ 的尖角形（<u>、散文 a<b>c）不匹配（负对照）。
fn try_autolink(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    if chars.get(i) != Some(&'<') {
        return None;
    }
    let end = eat(chars, i + 1, |c| !matches!(c, '>' | '<' | ' ' | '\t' | '\n'));
    if end == i + 1 || chars.get(end) != Some(&'>') {
        return None;
    }
    let inner: String = chars[i + 1..end].iter().collect();
    let scheme = inner.split_once(':').is_some_and(|(sch, rest)| {
        !rest.is_empty()
            && sch.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
            && sch
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, '+' | '-' | '.'))
    });
    let email = inner.split_once('@').is_some_and(|(user, host)| {
        !user.is_empty() && host.contains('.') && !host.starts_with('.')
    });
    if scheme || email {
        Some((end + 1 - i, Some((1, end - i))))
    } else {
        None
    }
}

/// Callout 标记行首剥除：(^|\n)[ \t]{0,3}(>[ \t]?)+
/// \[!\w+\][+-]?[ \t]? → $1（标题/正文保留、标记
/// 与折叠符不露）。行中 [!NOTE] 字面不动（负对照）。
fn try_callout_marker(
    chars: &[char],
    i: usize,
) -> Option<(usize, Option<(usize, usize)>)> {
    let (alen, body) = line_anchor(chars, i)?;
    let mut j = eat(chars, body, |c| c == ' ' || c == '\t');
    if j - body > 3 {
        return None;
    }
    let mut quotes = 0usize;
    while chars.get(j) == Some(&'>') {
        quotes += 1;
        j += 1;
        if matches!(chars.get(j), Some(' ' | '\t')) {
            j += 1;
        }
    }
    if quotes == 0 || !starts(chars, j, "[!") {
        return None;
    }
    let word_end = eat(chars, j + 2, |c| c.is_ascii_alphanumeric() || c == '_');
    if word_end == j + 2 || chars.get(word_end) != Some(&']') {
        return None;
    }
    let mut end = word_end + 1;
    if matches!(chars.get(end), Some('+' | '-')) {
        end += 1;
    }
    if matches!(chars.get(end), Some(' ' | '\t')) {
        end += 1;
    }
    Some((end - i, Some((0, alen))))
}

/// 行首锚点：返回 (锚点长度, 正文起始)。锚点本身即原版的 $1
///（起始处为空、行间为那个 \n，替换时原样保留）。
fn line_anchor(chars: &[char], i: usize) -> Option<(usize, usize)> {
    if i == 0 {
        Some((0, 0))
    } else if chars[i] == '\n' {
        Some((1, i + 1))
    } else {
        None
    }
}

/// 行首缩进跳过（空格/制表）：cap 为 Some(n) 时超
/// n 不成立（标题/引用 CommonMark ≤3，≥4 为代码
/// 缩进不剥标记）；None 不限（嵌套列表任意深度）。
fn line_indent(chars: &[char], body: usize, cap: Option<usize>) -> Option<usize> {
    let end = eat(chars, body, |c| c == ' ' || c == '\t');
    if cap.is_some_and(|n| end - body > n) {
        None
    } else {
        Some(end)
    }
}

/// 列表项后可选任务勾选 [ ]/[x]/[X] + 空格一并剥
/// 除；无勾选原样回 after。`[链接]` 形不误剥（勾
/// 选内须恰一空格/x/X，负对照）。
fn eat_task_checkbox(chars: &[char], after: usize) -> usize {
    if starts(chars, after, "[ ]")
        || starts(chars, after, "[x]")
        || starts(chars, after, "[X]")
    {
        let end = eat(chars, after + 3, |c| c == ' ' || c == '\t');
        if end > after + 3 || end == chars.len() || chars.get(end) == Some(&'\n') {
            return end;
        }
    }
    after
}

/// (^|\n)[ \t]{0,3}#{1,6}[ \t]+ → $1。空白只吃空格/
/// 制表不跨行（标记独占行时不吞下一行行锚）。
fn try_heading(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    let (alen, body) = line_anchor(chars, i)?;
    let body = line_indent(chars, body, Some(3))?;
    let hashes = eat(chars, body, |c| c == '#') - body;
    if hashes == 0 || hashes > 6 {
        return None;
    }
    let after = eat(chars, body + hashes, |c| c == ' ' || c == '\t');
    if after == body + hashes {
        return None;
    }
    Some((after - i, Some((0, alen))))
}

/// (^|\n)[ \t]{0,3}(>[ \t]?)+ → $1（嵌套引用多层
/// 一并剥；空引用行 `>` 不吞换行、下一行锚保留）。
fn try_quote(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    let (alen, body) = line_anchor(chars, i)?;
    let mut end = line_indent(chars, body, Some(3))?;
    if chars.get(end) != Some(&'>') {
        return None;
    }
    while chars.get(end) == Some(&'>') {
        end += 1;
        if matches!(chars.get(end), Some(' ' | '\t')) {
            end += 1;
        }
    }
    Some((end - i, Some((0, alen))))
}

/// (^|\n)[ \t]*[-*+][ \t]+(\[[ xX]\][ \t]+)? → $1
/// （嵌套缩进不限、任务勾选同剥）。
fn try_bullet(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    let (alen, body) = line_anchor(chars, i)?;
    let body = line_indent(chars, body, None)?;
    if !matches!(chars.get(body), Some('-' | '*' | '+')) {
        return None;
    }
    let after = eat(chars, body + 1, |c| c == ' ' || c == '\t');
    if after == body + 1 {
        return None;
    }
    Some((eat_task_checkbox(chars, after) - i, Some((0, alen))))
}

/// (^|\n)[ \t]*\d+[.)][ \t]+(\[[ xX]\][ \t]+)? → $1。
fn try_numbered(chars: &[char], i: usize) -> Option<(usize, Option<(usize, usize)>)> {
    let (alen, body) = line_anchor(chars, i)?;
    let body = line_indent(chars, body, None)?;
    let digits = eat(chars, body, |c| c.is_ascii_digit()) - body;
    if digits == 0 || !matches!(chars.get(body + digits), Some('.' | ')')) {
        return None;
    }
    let after = eat(chars, body + digits + 1, |c| c == ' ' || c == '\t');
    if after == body + digits + 1 {
        return None;
    }
    Some((eat_task_checkbox(chars, after) - i, Some((0, alen))))
}

/// 成对定界符替换：delim + 内容 + delim → 内容，覆
/// 盖 **/__/*/ _/~~ 五条。双字符定界的内容可含单
/// 个同字（**粗 *斜* 粗** 嵌套强调、***粗斜***）——
/// 找首个同形闭定界、内容非空即成立；单字符定界
/// 内容仍不含同字。无闭定界不匹配、原文保留。
fn paired(s: &str, delim: &str, excl: char) -> String {
    let dlen = delim.chars().count();
    scan_replace(
        s,
        move |chars, i| {
            if !starts(chars, i, delim) {
                return None;
            }
            if dlen == 2 {
                let mut k = i + dlen;
                while k < chars.len() {
                    if starts(chars, k, delim) {
                        if k == i + dlen {
                            return None;
                        }
                        return Some((k + dlen - i, Some((dlen, k - i))));
                    }
                    k += 1;
                }
                return None;
            }
            let body_end = eat(chars, i + dlen, |c| c != excl);
            if body_end == i + dlen || !starts(chars, body_end, delim) {
                return None;
            }
            Some((body_end + dlen - i, Some((dlen, body_end - i))))
        },
        emit_cap,
    )
}

/// $…$ 行内公式：原版带回调（未转义且像公式才剥 $），逐匹配重建。
fn strip_math_inline(s: &str) -> String {
    let chars: Vec<char> = s.chars().collect();
    let n = chars.len();
    let mut out = String::with_capacity(s.len());
    let mut i = 0usize;
    while i < n {
        if chars[i] == '$' {
            let body_end = eat(&chars, i + 1, |c| c != '$' && c != '\n');
            if body_end > i + 1 && chars.get(body_end) == Some(&'$') {
                let inner: String = chars[i + 1..body_end].iter().collect();
                let escaped = {
                    let mut count = 0usize;
                    let mut k = i;
                    while k > 0 && chars[k - 1] == '\\' {
                        count += 1;
                        k -= 1;
                    }
                    count % 2 == 1
                };
                if !escaped && crate::looks_like_math_expression(&inner) {
                    out.push_str(&inner);
                } else {
                    out.extend(&chars[i..=body_end]);
                }
                i = body_end + 1;
                continue;
            }
        }
        out.push(chars[i]);
        i += 1;
    }
    out
}

/// \n+ → 单个空格。
fn collapse_newlines(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut in_run = false;
    for c in s.chars() {
        if c == '\n' {
            if !in_run {
                out.push(' ');
                in_run = true;
            }
        } else {
            in_run = false;
            out.push(c);
        }
    }
    out
}

/// \s+ → 单个空格。
fn collapse_spaces(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut in_run = false;
    for c in s.chars() {
        if c.is_whitespace() {
            if !in_run {
                out.push(' ');
                in_run = true;
            }
        } else {
            in_run = false;
            out.push(c);
        }
    }
    out
}

/// 原版 /(^|[^~])~([A-Za-z0-9][A-Za-z0-9,+-]*)~(?!~)/ 的手工等价
/// （Rust regex 不支持负向先行断言）：~x~ 下标语法剥除波浪线，
/// 但结尾 ~ 后紧跟另一个 ~ 时不匹配。
fn strip_single_tilde_sub(s: &str) -> String {
    let chars: Vec<char> = s.chars().collect();
    let n = chars.len();
    let body_char = |c: char| c.is_ascii_alphanumeric() || matches!(c, ',' | '+' | '-');
    let mut out: Vec<char> = Vec::with_capacity(n);
    let mut pos = 0usize;
    while pos < n {
        let prefix_len = if pos == 0 {
            Some(0)
        } else if chars[pos] != '~' {
            Some(1)
        } else {
            None
        };
        let matched = prefix_len.and_then(|pl| {
            let mut j = pos + pl;
            if j >= n || chars[j] != '~' {
                return None;
            }
            j += 1;
            if j >= n || !chars[j].is_ascii_alphanumeric() {
                return None;
            }
            let start = j;
            while j < n && body_char(chars[j]) {
                j += 1;
            }
            if j >= n || chars[j] != '~' {
                return None;
            }
            if j + 1 < n && chars[j + 1] == '~' {
                return None;
            }
            Some((pl, start, j))
        });
        match matched {
            Some((pl, start, end)) => {
                out.extend_from_slice(&chars[pos..pos + pl]);
                out.extend_from_slice(&chars[start..end]);
                pos = end + 1;
            }
            None => {
                out.push(chars[pos]);
                pos += 1;
            }
        }
    }
    out.into_iter().collect()
}

/// 摘要预览单点：strip_markdown 全链 → strip_tag_tokens
/// → 按 Unicode 标量截断 max_len（文本卡 80 / 图文卡
/// 60，调用方定）。空结果回退序单源在
/// [`summary_fallback`]，i18n 空文案由调用方注入。
pub fn strip_markdown_preview(
    text: &str,
    fence_label: &str,
    max_len: usize,
) -> String {
    let stripped =
        strip_tag_tokens(&strip_markdown(text, fence_label));
    stripped.chars().take(max_len).collect()
}

/// 摘要回退序单源（Phase 3 §二.10 分叉收敛）：剥后
/// 文本非空直出；为空（含段落取材全空、调用方以空
/// 串传入）回首标签（剥 `#` 前缀，Web 标签集带 `#`、
/// iOS 已剥，两形同判）；无标签回注入的空文案。
/// 旧分叉：Web 段落全空可回首标签，iOS 段落全空
/// 直回空文案——统一取 Web 序，双端同调本函数。
pub fn summary_fallback(
    cut: &str,
    first_tag: Option<&str>,
    empty_label: &str,
) -> String {
    if !cut.is_empty() {
        return cut.to_string();
    }
    match first_tag {
        Some(tag) => tag.trim_start_matches('#').to_string(),
        None => empty_label.to_string(),
    }
}

/// #标签 跨度的 UTF-16 区间形（供原生 HashtagScan 以
/// NSRange 涂装）：文法单点仍是 md::tag_spans（字符下
/// 标），本函数只做坐标系换算——星平面字符（emoji 等）
/// 占 2 个 UTF-16 码元，区间随之平移。返回 [start, end)
/// 半开区间、含 `#` 本体、按出现序。
pub fn tag_spans_utf16(text: &str) -> Vec<(usize, usize)> {
    // 字符下标 → UTF-16 偏移表（末位哨兵 = 全长）。
    let mut offsets: Vec<usize> = Vec::with_capacity(
        text.chars().count() + 1,
    );
    let mut acc = 0usize;
    offsets.push(0);
    for c in text.chars() {
        acc += c.len_utf16();
        offsets.push(acc);
    }
    crate::tag_spans(text)
        .into_iter()
        .map(|(s, e)| (offsets[s], offsets[e]))
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn prev(text: &str) -> String {
        strip_markdown_preview(text, "代码块", 80)
    }

    #[test]
    fn strip_chain_core_rules() {
        // 标题/引用/列表行首标记剥除、行内成对标记剥除。
        assert_eq!(prev("# 标题正文"), "标题正文");
        assert_eq!(prev("> 引用文"), "引用文");
        assert_eq!(prev("- 列表项"), "列表项");
        assert_eq!(prev("1. 编号项"), "编号项");
        assert_eq!(prev("**粗**与*斜*与~~删~~"), "粗与斜与删");
        assert_eq!(prev("==高亮==文"), "高亮文");
        assert_eq!(prev("`代码`文"), "代码文");
        // 链接/图片取文字、wiki 取显示名（管道形取右段）。
        assert_eq!(prev("[文字](https://x.y)尾"), "文字尾");
        assert_eq!(prev("![图注](https://x.y/a.png)尾"), "图注尾");
        assert_eq!(prev("[[目标页]]尾"), "目标页尾");
        assert_eq!(prev("[[目标|显示]]尾"), "显示尾");
        // 脚注引用删除、定义整段删除。
        assert_eq!(prev("正文[^1]尾"), "正文尾");
        assert_eq!(prev("[^1]: 注脚定义\n正文"), "正文");
        // 上下标括号形与词形、单波浪下标。
        assert_eq!(prev("H~(2)~O 与 x^(2)^"), "H2O 与 x2");
        assert_eq!(prev("x^2^ 与 H~2~O"), "x2 与 H2O");
        // 双波浪删除线不被单波浪规则误剥（负对照）。
        assert_eq!(prev("~~删~~"), "删");
        // 公式：块形取内文；行内像公式才剥 $、不像保留
        // （价格句负对照）；转义 \$ 不剥。
        assert_eq!(prev("$$E=mc^2$$尾"), "E=mc^2尾");
        assert_eq!(prev("公式 $x$ 尾"), "公式 x 尾");
        assert_eq!(prev("价格 $5 和 $6 元"), "价格 $5 和 $6 元");
        // 转义 \$ 不作公式剥、链尾还原字面 $（旧口径
        // 连反斜杠一并露出，2026-12-10 改判）。
        assert_eq!(prev("\\$x$ 尾"), "$x$ 尾");
        // 换行与多空格折叠、两端 trim。
        assert_eq!(prev("甲\n\n乙   丙"), "甲 乙 丙");
        assert_eq!(prev("  甲  "), "甲");
        assert_eq!(prev(""), "");
        assert_eq!(prev("纯文本 plain"), "纯文本 plain");
    }

    #[test]
    fn fence_label_injected() {
        // 围栏整段换占位词（双侧空格随折叠收敛为单空格
        // 分隔）；label 由调用方 i18n 注入（分叉裁定例：
        // Web 旧硬编码中文、iOS 旧走语言包，归一后双端
        // 同传本地化词）。
        assert_eq!(
            prev("前 ```rust\nlet x = 1;\n``` 后"),
            "前 代码块 后"
        );
        assert_eq!(
            strip_markdown_preview(
                "```\nx\n```", "Code Block", 80
            ),
            "Code Block"
        );
        // 未闭合围栏不匹配、原文保留（负对照）。
        assert_eq!(prev("```未闭合"), "```未闭合");
        // 波浪围栏同换占位词；未闭合多行围栏整段换
        // 占位词（md_classify 同认代码块到段尾）。
        assert_eq!(prev("前 ~~~rust\nlet x = 1;\n~~~ 后"), "前 代码块 后");
        assert_eq!(prev("```rust\nlet x = 1;"), "代码块");
        // 围栏内表格/分隔行随围栏整段消失、不被行级
        // 规则先行误剥出残文。
        assert_eq!(prev("```\n| 甲 |\n|---|\n---\n```"), "代码块");
    }

    #[test]
    fn md_source_block_forms_stripped() {
        // MD 源段落形态（md_classify 认的块形）卡面不
        // 露语法：callout 标记/折叠符、嵌套引用、任务
        // 勾选、嵌套列表、编号括号形、表格、分隔线、
        // setext、ATX 收尾井号。
        assert_eq!(prev("> [!NOTE] 标题\n> 正文甲"), "标题 正文甲");
        assert_eq!(prev("> [!warning]- 折叠题\n> 正文乙"), "折叠题 正文乙");
        assert_eq!(prev("> [!TIP] 提前装好行李"), "提前装好行李");
        assert_eq!(prev("> > 嵌套引用文"), "嵌套引用文");
        assert_eq!(prev("> 引用甲\n>\n> 引用乙"), "引用甲 引用乙");
        assert_eq!(prev("- [ ] 待办甲\n- [x] 待办乙"), "待办甲 待办乙");
        assert_eq!(prev("- 列表甲\n  - 子项乙\n    - 孙项丙"), "列表甲 子项乙 孙项丙");
        assert_eq!(prev("1) 编号甲\n2) 编号乙"), "编号甲 编号乙");
        assert_eq!(
            prev("| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |\n| **总计** | **1070** |"),
            "项目 预算 车票 320 总计 1070"
        );
        assert_eq!(prev("甲\n\n---\n\n乙"), "甲 乙");
        assert_eq!(prev("标题甲\n===\n正文乙"), "标题甲 正文乙");
        assert_eq!(prev("## 标题 ##"), "标题");
        // 负对照：散文管道/行中分隔/行中 callout 形/
        // 列表后方括号文本原样保留。
        assert_eq!(prev("甲 | 乙"), "甲 | 乙");
        assert_eq!(prev("甲 --- 乙"), "甲 --- 乙");
        assert_eq!(prev("甲 [!NOTE] 乙"), "甲 [!NOTE] 乙");
        assert_eq!(prev("- [链接] 文"), "[链接] 文");
        assert_eq!(prev("价格 -- 优惠 = 划算"), "价格 -- 优惠 = 划算");
    }

    #[test]
    fn inline_literal_forms_stripped() {
        // 字面行内形：原子扩展语法展开内文（内文标记
        // 续剥）、引用式链接+定义行、自动链接、双反
        // 引号代码、嵌套强调、转义还原。
        assert_eq!(prev("前 [[moment-quote:引用内文]] 后"), "前 引用内文 后");
        assert_eq!(
            prev("前 [[moment-callout:warning:**标注**内文]] 后"),
            "前 标注内文 后"
        );
        assert_eq!(prev("[[moment-quote:含\\]转义]]尾"), "含]转义尾");
        assert_eq!(
            prev("[文字][1]尾\n\n[1]: https://x.y"),
            "文字尾"
        );
        assert_eq!(prev("<https://example.com>尾"), "https://example.com尾");
        assert_eq!(prev("联系 <a@b.co> 尾"), "联系 a@b.co 尾");
        assert_eq!(prev("``双反引号 ` 内``尾"), "双反引号 ` 内尾");
        assert_eq!(prev("**粗 *斜* 粗**尾"), "粗 斜 粗尾");
        assert_eq!(prev("***粗斜***尾"), "粗斜尾");
        assert_eq!(prev("转义 \\# 井号"), "转义 # 井号");
        // 负对照：未闭合原子语法/普通 wiki/尖角散文/
        // 非 URL 定义行保留字面。
        assert_eq!(prev("[[moment-quote:未闭合"), "[[moment-quote:未闭合");
        assert_eq!(prev("[[目标页]]尾"), "目标页尾");
        assert_eq!(prev("a<b>c 与 <u>文</u>"), "a<b>c 与 <u>文</u>");
        assert_eq!(prev("[注]: 这是说明"), "[注]: 这是说明");
    }

    #[test]
    fn tag_tokens_stripped() {
        // 剥标签不折叠空格：原双空格保留（旧口径）。
        assert_eq!(prev("周末 #露营 好天气"), "周末  好天气");
        assert_eq!(prev("#独行标签"), "");
        assert_eq!(prev("a#b_c-d 尾"), "a 尾");
        // 孤立 # 与 # 后空格不成标签、保留（负对照）。
        assert_eq!(prev("价格 # 5 元"), "价格 # 5 元");
        // strip_tag_tokens 本体：只 trim 两端、不折叠
        // 中间空格（Web 旧口径）。
        assert_eq!(strip_tag_tokens("甲 #签 乙"), "甲  乙");
    }

    #[test]
    fn truncation_scalar_count() {
        // 标量截断（分叉裁定例）：组合字 e+U+0301 为
        // 2 标量，max=2 恰含整簇、max=1 只含 e（iOS 旧
        // 字素 prefix(1) 会含整簇，双端归一取标量）。
        let s = "e\u{301}xy";
        assert_eq!(
            strip_markdown_preview(s, "代码块", 2),
            "e\u{301}"
        );
        assert_eq!(strip_markdown_preview(s, "代码块", 1), "e");
        assert_eq!(strip_markdown_preview(s, "代码块", 0), "");
        // 星平面字符 1 标量计 1（非 UTF-16 码元 2）。
        assert_eq!(
            strip_markdown_preview("😀😀😀", "代码块", 2),
            "😀😀"
        );
        let long = "字".repeat(100);
        assert_eq!(
            strip_markdown_preview(&long, "代码块", 80)
                .chars()
                .count(),
            80
        );
    }

    #[test]
    fn summary_fallback_order() {
        // 非空直出，不被标签/空文案覆盖（负对照）。
        assert_eq!(
            summary_fallback("正文", Some("#签"), "无更多"),
            "正文"
        );
        // 剥后为空回首标签：带 #（Web 形）与已剥
        // （iOS 形）同判；段落全空同路（旧 iOS 分叉
        // 直回空文案，现统一回首标签）。
        assert_eq!(
            summary_fallback("", Some("#露营"), "无更多"),
            "露营"
        );
        assert_eq!(
            summary_fallback("", Some("露营"), "无更多"),
            "露营"
        );
        // 无标签回注入空文案。
        assert_eq!(
            summary_fallback("", None, "无更多"),
            "无更多"
        );
    }

    #[test]
    fn tag_spans_utf16_offsets() {
        assert_eq!(tag_spans_utf16("周末 #露营 好"), vec![(3, 6)]);
        assert_eq!(tag_spans_utf16("#独行"), vec![(0, 3)]);
        assert_eq!(tag_spans_utf16(""), Vec::<(usize, usize)>::new());
        assert_eq!(
            tag_spans_utf16("价格 # 5"),
            Vec::<(usize, usize)>::new()
        );
        // 星平面前缀平移：😀 占 2 码元，标签起于 3。
        assert_eq!(tag_spans_utf16("😀 #签"), vec![(3, 5)]);
        // 标签内星平面非标签字截断：#a 后 emoji 止。
        assert_eq!(tag_spans_utf16("#a😀b"), vec![(0, 2)]);
        // 双标签保序。
        assert_eq!(
            tag_spans_utf16("#甲 x #乙"),
            vec![(0, 2), (5, 7)]
        );
        // 组合记号分叉例：标量口径 #e 成标签（iOS 旧
        // 字素扫描整簇判非、漏检）。
        assert_eq!(tag_spans_utf16("#e\u{301}"), vec![(0, 2)]);
    }

    #[test]
    fn strip_inline_math_gate_table() {
        // 摘要剥除面门控与 looks_like_math_expression 同规
        // （2026-11-30 用户裁定放宽后全表；Phase 3 随剥除
        // 链自 Web list.rs 迁入）：纯字母词形剥 $、含空格/
        // 纯标点不剥、旧规各条逐项回归。
        assert_eq!(strip_math_inline("$abc$"), "abc");
        assert_eq!(strip_math_inline("$jdjdjdj$"), "jdjdjdj");
        assert_eq!(strip_math_inline("$αβγ$"), "αβγ");
        assert_eq!(strip_math_inline("$文字$"), "文字");
        assert_eq!(strip_math_inline("$x$"), "x");
        assert_eq!(strip_math_inline("$E=mc^2$"), "E=mc^2");
        assert_eq!(strip_math_inline("$3$"), "3");
        // 负对照：含空格、纯标点、未闭合、转义原样保留。
        assert_eq!(strip_math_inline("$hello world$"), "$hello world$");
        assert_eq!(strip_math_inline("$!!!$"), "$!!!$");
        assert_eq!(strip_math_inline("$abc"), "$abc");
        assert_eq!(strip_math_inline("\\$abc$"), "\\$abc$");
    }
}
