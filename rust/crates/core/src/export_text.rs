//! 导出文本小件单源（Phase 3 文本下沉 A3）：导出文件名
//! export_filename / 条目名去重 dedupe_filenames / MD
//! 合并 merged_markdown / Markdown 转义族 md_alt /
//! md_url / md_fence / md_link_text / md_heading_escape。
//! 原 Web editor/export.rs 实现与 iOS ExportFormat /
//! MultiExportCore / ExportMarkdown 副本双份归一至此；
//! Web 直消费、iOS 经 FFI 消费。导出整链（文档拼装）
//! 已由导出整链下沉批下沉 `export_md` 单源（卡臂
//! 冻结登记、双端预渲染注入）。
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
}
