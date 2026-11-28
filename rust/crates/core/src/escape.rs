//! HTML 转义单点（补丁债 B-1 收口）：全仓 HTML/XML 输出
//! 面只许经此两函数——文本面 escape_text、属性面
//! escape_attr。此前四份本地实现（inline_html /
//! inline_editor / mathml / web export）+ web 编辑器四处
//! 内联 replace 链并存，引号处理分叉已致导出行高塌陷
//! 实害（属性面漏引号）；再新增加转义一律改调本模块，
//! 不得本地复刻。
//!
//! 口径出处 = 原版 escapeHTML 全集：文本面转 & < > "，
//! 属性面再加 '（&#39;）。文本面含双引号是原版单函数
//! 时代的既定形态：文本内容里 &quot; 与 " 解析恒等，
//! 而两份 core 旧实现（inline_html / inline_editor）
//! 本就如此，收口保持逐字节不变；mathml / export 的
//! 文本面旧实现不转双引号，收口后文本中双引号改出
//! &quot;——HTML/XML 文本内容解析恒等、渲染不变。

/// 文本内容转义：& < > "。
pub fn escape_text(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            _ => out.push(c),
        }
    }
    out
}

/// 属性值转义（双引号定界）：& < > " '。
pub fn escape_attr(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            '\'' => out.push_str("&#39;"),
            _ => out.push(c),
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn text_full_set() {
        assert_eq!(escape_text("a&b<c>d\"e'f"), "a&amp;b&lt;c&gt;d&quot;e'f");
        assert_eq!(escape_text(""), "");
        assert_eq!(escape_text("纯文本 plain"), "纯文本 plain");
    }

    #[test]
    fn attr_full_set() {
        assert_eq!(
            escape_attr("a&b<c>d\"e'f"),
            "a&amp;b&lt;c&gt;d&quot;e&#39;f"
        );
        assert_eq!(escape_attr(""), "");
    }

    /// & 必须先于其余转义生效（输入已含实体形态时按字面
    /// 再转，不许被当作已转义放行）。
    #[test]
    fn amp_first_no_double_escape_hole() {
        assert_eq!(escape_text("&lt;"), "&amp;lt;");
        assert_eq!(escape_attr("&quot;"), "&amp;quot;");
    }
}
