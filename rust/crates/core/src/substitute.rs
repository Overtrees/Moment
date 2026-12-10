//! 三替身判定单源（2026-12-10 用户批准）：标题/表格/
//! 块公式维持块级，不做真行内原子；以标准 MD 语法
//! 触发行内替身呈现，零新节点、零迁移、导出恒标准
//! 语法（他家工具读作普通粗体/行内代码/行内公式，
//! 内容不丢）。
//! - 段首标题 run-in：段落以短粗体领起 + 空格/冒号
//!   分隔 + 正文（`**结论** 本次量测…`），呈现为段首
//!   标题面（accent 粗体领起），非结构标题、不入大纲。
//! - 迷你键值 chip：行内代码承载键值对串
//!   （`` `宽 466 · 高 678` ``，≥2 对、`·` 分隔、
//!   每对「键 值」），呈现为参数胶囊；普通行内代码
//!   不命中（负对照：单对/无分隔/代码形）。
//! - 行内公式加面：`$…$` 呈现加 MdFace 面（双端
//!   呈现层兑现，本模块只定类名口径常量）。
//! 双端呈现消费本判定，不各写一份规则。

use crate::md::InlineSeg;

/// run-in 领起词上限（字符）：超长粗体是正文强调，
/// 不是段首标题。
pub const RUNIN_MAX_CHARS: usize = 12;

/// 段首是否为 run-in 标题：首段 Strong 纯文本
/// （1..=12 字、无句读结尾）+ 次段文本以空格或
/// 冒号（中英）起头且其后有正文。
pub fn is_runin_lead(segs: &[InlineSeg]) -> bool {
    let Some(InlineSeg::Strong(children)) = segs.first() else {
        return false;
    };
    let mut lead = String::new();
    for c in children {
        match c {
            InlineSeg::Text(t) => lead.push_str(t),
            _ => return false,
        }
    }
    let next = match segs.get(1) {
        Some(InlineSeg::Text(t)) => t.as_str(),
        _ => return false,
    };
    is_runin_lead_text(&lead, next)
}

/// run-in 判定文本形（FFI/iOS 消费同一规则）。
pub fn is_runin_lead_text(lead_raw: &str, next: &str) -> bool {
    let lead = lead_raw.trim();
    let n = lead.chars().count();
    if n == 0 || n > RUNIN_MAX_CHARS {
        return false;
    }
    if lead.ends_with(['。', '！', '？', '.', '!', '?', '，', ',']) {
        return false;
    }
    (next.starts_with(' ') || next.starts_with('：') || next.starts_with(':'))
        && next.trim().chars().count() >= 2
}

/// 行内代码文本是否为迷你键值串：`·` 分隔 ≥2 对，
/// 每对恰「键 值」（键 1..=6 字、值非空、无代码
/// 标点），整串 ≤48 字。
pub fn is_kv_chip(text: &str) -> bool {
    let text = text.trim();
    if text.chars().count() > 48 || !text.contains('·') {
        return false;
    }
    let pairs: Vec<&str> = text.split('·').map(str::trim).collect();
    if pairs.len() < 2 || pairs.len() > 4 {
        return false;
    }
    pairs.iter().all(|p| {
        let mut it = p.splitn(2, char::is_whitespace);
        let (Some(key), Some(val)) = (it.next(), it.next()) else {
            return false;
        };
        let val = val.trim();
        (1..=6).contains(&key.chars().count())
            && !val.is_empty()
            && !key.contains(['(', ')', '=', ';', '{', '}', '<', '>'])
            && !val.contains(['(', ')', ';', '{', '}', '<', '>'])
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::md::parse_md_document;
    use crate::md::MdBlock;

    fn para_segs(md: &str) -> Vec<InlineSeg> {
        match &parse_md_document(md)[0] {
            MdBlock::Para { segs } => segs.clone(),
            _ => panic!("not para"),
        }
    }

    #[test]
    fn runin_lead_rules() {
        assert!(is_runin_lead(&para_segs("**结论** 本次量测达标")));
        assert!(is_runin_lead(&para_segs("**Note** see below")));
        assert!(is_runin_lead(&para_segs("**结论**：本次量测达标")));
        // 负对照：段中粗体/超长/句读结尾/无正文/纯粗体段
        assert!(!is_runin_lead(&para_segs("前文 **结论** 后文")));
        assert!(!is_runin_lead(&para_segs(
            "**这是一个超过十二个字的段首粗体标题** 正文内容"
        )));
        assert!(!is_runin_lead(&para_segs("**结论。** 本次量测")));
        assert!(!is_runin_lead(&para_segs("**结论**")));
        assert!(!is_runin_lead(&para_segs("普通段落正文")));
    }

    #[test]
    fn kv_chip_rules() {
        assert!(is_kv_chip("宽 466 · 高 678"));
        assert!(is_kv_chip("宽 466 · 高 678 · 重 12g"));
        assert!(is_kv_chip("w 466 · h 678"));
        // 负对照：单对/普通代码/函数形/超对数
        assert!(!is_kv_chip("宽 466"));
        assert!(!is_kv_chip("let x = 1"));
        assert!(!is_kv_chip("f(x) · g(y)"));
        assert!(!is_kv_chip("a 1 · b 2 · c 3 · d 4 · e 5"));
        assert!(!is_kv_chip(""));
    }
}
