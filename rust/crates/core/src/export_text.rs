//! 导出文本小件单源（Phase 3 文本下沉 A3 + A6 导出
//! 整链评估可达件）：导出文件名 export_filename /
//! 条目名去重 dedupe_filenames / MD 合并
//! merged_markdown / Markdown 转义族 md_alt /
//! md_url / md_fence / md_link_text /
//! md_heading_escape / 行内标记包裹 md_wrap_marks /
//! 引用逐行前缀 md_quote_lines / MD 文档拼装尾规
//! join_md_document。原 Web editor/export.rs 实现与
//! iOS ExportFormat / MultiExportCore /
//! ExportMarkdown 副本双份归一至此；Web 直消费、
//! iOS 经 FFI 消费。导出整链（块臂拼装）已由导出
//! 整链下沉批下沉 `export_md` 单源（原始块 JSON
//! 输入模型 + 分叉裁定，卡臂冻结登记双端预渲染
//! 注入），本模块小件由其直接消费。
//!
//! 分叉裁定（注账）：
//! - md_url 空白口径取 Web：任意 Unicode 空白
//!   （char::is_whitespace）→ %20；iOS 旧实现只认
//!   空格/制表/换行/回车四字，归一后 NBSP 等亦编码。
//! - export_filename 空回退词由 fallback 入参承接
//!   （Web 传「笔记」旧硬编码、iOS 传 editor.untitled
//!   本地化词），双端呈现不变。
//! - trim 口径取 Rust（Pattern_White_Space）；iOS 旧
//!   CharacterSet.whitespacesAndNewlines 在 U+0085 等
//!   个别码位有细差，归一取 core。

/// 导出文件名（原版 toFilename 口径）：非法字符
/// （\ / : * ? " < > | 与控制字符 <0x20）转 _、去尾部
/// 点/空格、按 UTF-16 码元截 80（原版 JS slice(0,80)
/// 口径，跨界星平面字符整字丢弃）、空则 fallback。
pub fn export_filename(
    title: &str,
    ext: &str,
    fallback: &str,
) -> String {
    let mut base: String = title
        .trim()
        .chars()
        .map(|c| {
            if matches!(
                c,
                '\\' | '/' | ':' | '*' | '?' | '"'
                    | '<' | '>' | '|'
            ) || (c as u32) < 0x20
            {
                '_'
            } else {
                c
            }
        })
        .collect();
    while base.ends_with(['.', ' ']) {
        base.pop();
    }
    let mut units = 0usize;
    let mut truncated = String::new();
    for c in base.chars() {
        let w = c.len_utf16();
        if units + w > 80 {
            break;
        }
        units += w;
        truncated.push(c);
    }
    let base = if truncated.is_empty() {
        fallback.to_string()
    } else {
        truncated
    };
    format!("{base}.{ext}")
}

/// 批量导出条目名去重（多选 ZIP 清单）：输入为已过
/// export_filename 的成品名（含扩展名）；首个同名原
/// 样，其后同名在扩展名前插「 (2)」「 (3)」…，与已
/// 用名冲突继续递增——输出与输入同序、同数、互异。
/// 扩展名切分 = 最后一个点（点在首位或无点时整体为
/// base、无扩展名）。
pub fn dedupe_filenames(names: Vec<String>) -> Vec<String> {
    let mut used = std::collections::HashSet::new();
    let mut out: Vec<String> = Vec::with_capacity(names.len());
    for name in names {
        if used.insert(name.clone()) {
            out.push(name);
            continue;
        }
        let (base, ext) = match name.rfind('.') {
            Some(idx) if idx > 0 => (
                name[..idx].to_string(),
                name[idx..].to_string(),
            ),
            _ => (name.clone(), String::new()),
        };
        let mut n = 2;
        let mut candidate = format!("{base} ({n}){ext}");
        while !used.insert(candidate.clone()) {
            n += 1;
            candidate = format!("{base} ({n}){ext}");
        }
        out.push(candidate);
    }
    out
}

/// MD 合并导出：逐篇完整文档 trim 后去空、顺序拼接，
/// 篇间 --- 分隔行，文末恰一个换行；全空回空串。
pub fn merged_markdown(documents: &[String]) -> String {
    let parts: Vec<&str> = documents
        .iter()
        .map(|d| d.trim())
        .filter(|s| !s.is_empty())
        .collect();
    if parts.is_empty() {
        return String::new();
    }
    parts.join("\n\n---\n\n") + "\n"
}

/// Markdown 图片 alt 转义（原版 markdownAlt）：换行折
/// 空格、\ [ ] 反斜杠转义、两端 trim。
pub fn md_alt(value: &str) -> String {
    value
        .replace(['\r', '\n'], " ")
        .replace('\\', "\\\\")
        .replace('[', "\\[")
        .replace(']', "\\]")
        .trim()
        .to_string()
}

/// Markdown 链接 URL 处理（原版 markdownUrl）：任意
/// Unicode 空白转 %20、()<> 百分号编码（分叉裁定见
/// 模块头：取 Web 全空白口径）。
pub fn md_url(value: &str) -> String {
    let mut out = String::new();
    for c in value.chars() {
        match c {
            c if c.is_whitespace() => out.push_str("%20"),
            '(' => out.push_str("%28"),
            ')' => out.push_str("%29"),
            '<' => out.push_str("%3C"),
            '>' => out.push_str("%3E"),
            _ => out.push(c),
        }
    }
    out
}

/// MD 围栏长度规则：正文最长连续反引号串 + 1、下限 3。
pub fn md_fence(body: &str) -> String {
    let longest = body
        .split(|c| c != '`')
        .map(|s| s.chars().count())
        .max()
        .unwrap_or(0);
    "`".repeat((longest + 1).max(3))
}

/// 链接文字的字面转义（原版 inline_link 口径）：\ [ ]
/// 反斜杠转义，换行折成空格（不 trim）。
pub fn md_link_text(text: &str) -> String {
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

/// 行内标记折字面包裹对（A6 下沉）：包裹序
/// 粗→斜→删→码、闭序镜像；下划线无字面包裹对、
/// 不在此列（双端已知口径差同式）。行内码文本含
/// 反引号时升级双反引号定界、首尾贴反引号/空格时
/// 内衬空格。空文本回空串（iOS wrapMarks 口径；
/// Web 旧 md_wraps 不查空、调用方空文本早退不达，
/// 归一取空回空）。原 Web md_wraps 与 iOS
/// wrapMarks 双份归一至此。
/// 代码跨度定界对（CommonMark 口径单源）：定界串长 =
/// 文本内最长反引号串 + 1（内含双反引号时双定界会被
/// 内串提前闭合、文本错位）；文本含反引号且首尾贴反
/// 引号/空格时内衬一个空格，解析回读剥衬恒等。
pub fn code_span_wraps(text: &str) -> (String, String) {
    let mut longest = 0usize;
    let mut run = 0usize;
    for c in text.chars() {
        if c == '`' {
            run += 1;
            longest = longest.max(run);
        } else {
            run = 0;
        }
    }
    let delim = "`".repeat(longest + 1);
    let pad = longest > 0
        && (text.starts_with(['`', ' ']) || text.ends_with(['`', ' ']));
    if pad {
        (format!("{delim} "), format!(" {delim}"))
    } else {
        (delim.clone(), delim)
    }
}

pub fn md_wrap_marks(
    text: &str,
    bold: bool,
    italic: bool,
    strikethrough: bool,
    code: bool,
) -> String {
    if text.is_empty() {
        return String::new();
    }
    // 首尾空白移出包裹对（线 AE2：`** 粗 **` 首尾
    // 空白贴定界符不满足 CommonMark flanking、
    // 外部渲染恒字面；空白在外语义恒等、解析
    // 回读仍成标记）。纯空白段不包裹。
    if bold || italic || strikethrough {
        let lead_len = text.len() - text.trim_start().len();
        let trail_len = text.len() - text.trim_end().len();
        if lead_len + trail_len >= text.len() {
            return text.to_string();
        }
        if lead_len > 0 || trail_len > 0 {
            let (lead, rest) = text.split_at(lead_len);
            let (core, trail) =
                rest.split_at(rest.len() - trail_len);
            return format!(
                "{lead}{}{trail}",
                md_wrap_marks(
                    core,
                    bold,
                    italic,
                    strikethrough,
                    code
                )
            );
        }
    }
    let mut open = String::new();
    let mut close = String::new();
    if bold {
        open.push_str("**");
        close.insert_str(0, "**");
    }
    if italic {
        open.push('*');
        close.insert(0, '*');
    }
    if strikethrough {
        open.push_str("~~");
        close.insert_str(0, "~~");
    }
    if code {
        let (o, c) = code_span_wraps(text);
        open.push_str(&o);
        close.insert_str(0, &c);
    }
    format!("{open}{text}{close}")
}

/// 引用逐行前缀（A6 下沉）：每行加「> 」、行间
/// \n 连接，尾空段保留（split('\n') 口径，与
/// Swift split omittingEmptySubsequences:false
/// 同形）。quote / callout 正文双端四处同规归一。
pub fn md_quote_lines(text: &str) -> String {
    text.split('\n')
        .map(|l| format!("> {l}"))
        .collect::<Vec<_>>()
        .join("\n")
}

/// MD 文档拼装尾规（A6 下沉）：逐块 \n\n 连接、
/// 去尾部空格/换行/制表/回车、文末恰一个 \n；空
/// 块集回单个 \n（双端旧同）。标题行由调用方作为
/// 首块入参（Web 旧后插、iOS 旧先入，结果同）。
pub fn join_md_document(parts: &[String]) -> String {
    let mut out = parts.join("\n\n");
    while out.ends_with([' ', '\n', '\t', '\r']) {
        out.pop();
    }
    out.push('\n');
    out
}

/// 导出文档标题转义：trim、换行折空格、Markdown 标点
/// 集 \ ` * _ { } [ ] ( ) # + . ! | > ~ - 逐字反斜杠
/// 转义。空白标题回空串（调用方据此不插标题行）。
pub fn md_heading_escape(title: &str) -> String {
    let heading = title.trim();
    if heading.is_empty() {
        return String::new();
    }
    let flat = heading.replace(['\r', '\n'], " ");
    let mut esc = String::with_capacity(flat.len());
    for c in flat.chars() {
        if "\\`*_{}[]()#+.!|>~-".contains(c) {
            esc.push('\\');
        }
        esc.push(c);
    }
    esc
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn export_filename_rules() {
        let f = |t: &str| export_filename(t, "md", "笔记");
        assert_eq!(f("我的笔记"), "我的笔记.md");
        assert_eq!(f("  标题  "), "标题.md");
        // 非法字符与控制字符转 _。
        assert_eq!(f("a/b:c*d?e\"f<g>h|i\\j"), "a_b_c_d_e_f_g_h_i_j.md");
        assert_eq!(f("a\tb\u{1}c"), "a_b_c.md");
        // 尾部点/空格去净（中间点保留）。
        assert_eq!(f("标题..."), "标题.md");
        assert_eq!(f("v1.2 标题. "), "v1.2 标题.md");
        // 空/纯空白/纯尾点回 fallback（入参承接分叉例：
        // Web 传「笔记」、iOS 传本地化未命名词）。
        assert_eq!(f(""), "笔记.md");
        assert_eq!(f("   "), "笔记.md");
        assert_eq!(f("..."), "笔记.md");
        assert_eq!(
            export_filename("", "html", "Untitled"),
            "Untitled.html"
        );
        // UTF-16 码元截 80：80 个 BMP 字恰满、81 截去；
        // 星平面字占 2 码元、跨界整字丢弃。
        assert_eq!(
            f(&"字".repeat(81)),
            format!("{}.md", "字".repeat(80))
        );
        assert_eq!(
            f(&format!("{}😀", "字".repeat(79))),
            format!("{}.md", "字".repeat(79))
        );
        assert_eq!(
            f(&format!("{}😀x", "字".repeat(78))),
            format!("{}😀.md", "字".repeat(78))
        );
    }

    #[test]
    fn dedupe_filenames_rules() {
        assert_eq!(
            dedupe_filenames(vec![
                "a.md".into(),
                "b.md".into(),
                "a.md".into(),
                "a.md".into(),
            ]),
            vec!["a.md", "b.md", "a (2).md", "a (3).md"]
        );
        // 已用名冲突继续递增（a (2).md 已在场）。
        assert_eq!(
            dedupe_filenames(vec![
                "a.md".into(),
                "a (2).md".into(),
                "a.md".into(),
            ]),
            vec!["a.md", "a (2).md", "a (3).md"]
        );
        // 无扩展名 / 点在首位：整体为 base。
        assert_eq!(
            dedupe_filenames(vec!["x".into(), "x".into()]),
            vec!["x", "x (2)"]
        );
        assert_eq!(
            dedupe_filenames(vec![".md".into(), ".md".into()]),
            vec![".md", ".md (2)"]
        );
        assert_eq!(
            dedupe_filenames(vec![]),
            Vec::<String>::new()
        );
        // 多点名只切最后一个点。
        assert_eq!(
            dedupe_filenames(vec![
                "a.tar.gz".into(),
                "a.tar.gz".into()
            ]),
            vec!["a.tar.gz", "a.tar (2).gz"]
        );
    }

    #[test]
    fn merged_markdown_rules() {
        assert_eq!(
            merged_markdown(&[
                "# 甲\n\n正文\n".into(),
                "# 乙\n".into()
            ]),
            "# 甲\n\n正文\n\n---\n\n# 乙\n"
        );
        // 空篇剔除、单篇文末恰一换行。
        assert_eq!(
            merged_markdown(&["".into(), " 甲 ".into(), "  ".into()]),
            "甲\n"
        );
        assert_eq!(merged_markdown(&[]), "");
        assert_eq!(merged_markdown(&["".into(), " \n".into()]), "");
    }

    #[test]
    fn md_escape_family() {
        assert_eq!(md_alt(" 图[1]\\注\n尾 "), "图\\[1\\]\\\\注 尾");
        assert_eq!(md_alt(""), "");
        assert_eq!(
            md_url("https://x.y/a b(c)<d>"),
            "https://x.y/a%20b%28c%29%3Cd%3E"
        );
        // 分叉裁定例：NBSP/全角空格等 Unicode 空白亦
        // 编码（iOS 旧四字集会原样放行）。
        assert_eq!(md_url("a\u{a0}b\u{3000}c"), "a%20b%20c");
        assert_eq!(md_url("a\tb\nc\rd"), "a%20b%20c%20d");
        assert_eq!(md_url("data:image/png;base64,AAA="),
                   "data:image/png;base64,AAA=");
        assert_eq!(md_fence("无反引号"), "```");
        assert_eq!(md_fence("a `` b"), "```");
        assert_eq!(md_fence("a ``` b ```` c"), "`````");
        assert_eq!(md_fence(""), "```");
        assert_eq!(
            md_link_text("文[字]\\链\n接"),
            "文\\[字\\]\\\\链 接"
        );
        assert_eq!(md_link_text(" 保留两端 "), " 保留两端 ");
        assert_eq!(
            md_heading_escape(" 标题 #1 *重要* "),
            "标题 \\#1 \\*重要\\*"
        );
        assert_eq!(md_heading_escape("a\nb\rc"), "a b c");
        assert_eq!(md_heading_escape("   "), "");
        assert_eq!(md_heading_escape(""), "");
        // 标点集逐字：集外标点不转义（负对照）。
        assert_eq!(md_heading_escape("a,b;c:d?e"), "a,b;c:d?e");
        assert_eq!(
            md_heading_escape("\\`*_{}[]()#+.!|>~-"),
            "\\\\\\`\\*\\_\\{\\}\\[\\]\\(\\)\\#\\+\\.\\!\\|\\>\\~\\-"
        );
    }

    #[test]
    fn md_wrap_marks_rules() {
        // 包裹序粗→斜→删→码、闭序镜像。
        assert_eq!(md_wrap_marks("文", true, false, false, false), "**文**");
        assert_eq!(md_wrap_marks("文", false, true, false, false), "*文*");
        assert_eq!(md_wrap_marks("文", false, false, true, false), "~~文~~");
        assert_eq!(md_wrap_marks("文", false, false, false, true), "`文`");
        assert_eq!(
            md_wrap_marks("文", true, true, true, true),
            "***~~`文`~~***"
        );
        // 行内码含反引号升级双定界；首尾贴反引号/空格
        // 内衬空格。
        assert_eq!(
            md_wrap_marks("a`b", false, false, false, true),
            "``a`b``"
        );
        assert_eq!(
            md_wrap_marks("`a", false, false, false, true),
            "`` `a ``"
        );
        assert_eq!(
            md_wrap_marks("a` ", false, false, false, true),
            "`` a`  ``"
        );
        // 不含反引号时尾空格不触发内衬（单定界直包）。
        assert_eq!(
            md_wrap_marks("a ", false, false, false, true),
            "`a `"
        );
        // 内含双反引号串：定界三串（双定界会被内串提前
        // 闭合）；纯反引号文本定界长于内串并内衬空格。
        assert_eq!(
            md_wrap_marks("a``b", false, false, false, true),
            "```a``b```"
        );
        assert_eq!(
            md_wrap_marks("``", false, false, false, true),
            "``` `` ```"
        );
        // 负对照：无标记原样、空文本回空（不产空包裹）。
        assert_eq!(md_wrap_marks("文", false, false, false, false), "文");
        assert_eq!(md_wrap_marks("", true, true, true, true), "");
    }

    #[test]
    fn md_quote_and_join_rules() {
        assert_eq!(md_quote_lines("甲\n乙"), "> 甲\n> 乙");
        // 尾空段保留、空串出一行引用前缀（双端旧同）。
        assert_eq!(md_quote_lines("甲\n"), "> 甲\n> ");
        assert_eq!(md_quote_lines(""), "> ");
        assert_eq!(
            join_md_document(&["# 题".into(), "正文\n".into()]),
            "# 题\n\n正文\n"
        );
        // 尾规：去尾空白集、文末恰一换行；空集回单换行。
        assert_eq!(join_md_document(&["甲 \t\r\n".into()]), "甲\n");
        assert_eq!(join_md_document(&[]), "\n");
        assert_eq!(join_md_document(&["".into()]), "\n");
    }
}
