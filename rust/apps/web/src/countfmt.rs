//! 折叠计数缩写（fix_expand_count_format_20261203，用户
//! 2026-12-03 定案）：首页时间流分组折叠态「展开 N 条」的
//! N 单点格式化，与原生 ExpandCountCore
//! （MomentHomeRows.swift）逐项同义、全仓只此一份。
//! 规则：缩写恒保留 1 位小数（绝不两位）、整数部分最多
//! 3 位、再大跳下一单位；四舍五入（半进、整数算术无浮
//! 点误差）；单位按语言自动——中文 万/亿、日 万/億、
//! 韩 만/억 系（×10⁴ 档、<10000 原样整数），英文 k/M
//! 系（×10³ 档、<1000 原样整数）。跳档一径：某档四舍
//! 五入后整数部分 ≥1000（4 位）即升档重算（999.95k
//! →1.0M、999.9万+→亿）。边界集由本文件单测与
//! verify_rustweb §65 锁。

use crate::i18n;

const ZH_CN: &[(u64, &str)] = &[
    (1, ""),
    (10_000, "万"),
    (100_000_000, "亿"),
    (1_000_000_000_000, "兆"),
];
const ZH_TW: &[(u64, &str)] = &[
    (1, ""),
    (10_000, "萬"),
    (100_000_000, "億"),
    (1_000_000_000_000, "兆"),
];
const JA_JP: &[(u64, &str)] = &[
    (1, ""),
    (10_000, "万"),
    (100_000_000, "億"),
    (1_000_000_000_000, "兆"),
];
const KO_KR: &[(u64, &str)] = &[
    (1, ""),
    (10_000, "만"),
    (100_000_000, "억"),
    (1_000_000_000_000, "조"),
];
const EN_US: &[(u64, &str)] = &[
    (1, ""),
    (1_000, "k"),
    (1_000_000, "M"),
    (1_000_000_000, "B"),
    (1_000_000_000_000, "T"),
];

/// 语言 →（档位表（除数, 后缀）自小到大, 原样整数
/// 上限）。未知码回 zh-CN（底包同源，与原生同判）。
fn table(lang: &str) -> (&'static [(u64, &'static str)], u64) {
    match lang {
        "zh-TW" => (ZH_TW, 10_000),
        "ja-JP" => (JA_JP, 10_000),
        "ko-KR" => (KO_KR, 10_000),
        "en-US" => (EN_US, 1_000),
        _ => (ZH_CN, 10_000),
    }
}

/// 纯函数本体（语言码入参，单测表驱动面）。
pub fn compact_for(n: u64, lang: &str) -> String {
    let (steps, plain_below) = table(lang);
    if n < plain_below {
        return n.to_string();
    }
    // 起始档 = 除数 ≤ n 的最大档（n ≥ 首缩写档除数
    // 恒成立，下限锁在首缩写档）。
    let mut i = steps.len() - 1;
    while i > 1 && steps[i].0 > n {
        i -= 1;
    }
    // tenths = (n*10 + 除数/2) / 除数（整数除法 =
    // 四舍五入到 1 位小数）；整数部分 ≥1000 即升档
    // 重算，最高档无处可升时原样出（计数域不可达）。
    loop {
        let d = steps[i].0;
        let tenths = (n * 10 + d / 2) / d;
        if tenths / 10 >= 1000 && i + 1 < steps.len() {
            i += 1;
            continue;
        }
        return format!("{}.{}{}", tenths / 10, tenths % 10, steps[i].1);
    }
}

/// 消费面门面：语言取 i18n 当前生效码。
pub fn compact(n: u64) -> String {
    compact_for(n, &i18n::current())
}

#[cfg(test)]
mod tests {
    use super::compact_for;

    fn eq(lang: &str, n: u64, want: &str) {
        assert_eq!(compact_for(n, lang), want, "{lang} {n}");
    }

    #[test]
    fn zh_cn_boundaries() {
        eq("zh-CN", 0, "0");
        eq("zh-CN", 7, "7");
        eq("zh-CN", 999, "999");
        eq("zh-CN", 1000, "1000");
        eq("zh-CN", 9999, "9999");
        eq("zh-CN", 10000, "1.0万");
        eq("zh-CN", 123456, "12.3万");
        eq("zh-CN", 999949, "100.0万");
        eq("zh-CN", 999950, "100.0万");
        eq("zh-CN", 9999999, "0.1亿");
        eq("zh-CN", 99999999, "1.0亿");
        eq("zh-CN", 100000000, "1.0亿");
        eq("zh-CN", 123456789, "1.2亿");
        eq("zh-CN", 999999999, "10.0亿");
    }

    #[test]
    fn zh_tw_ja_ko_boundaries() {
        eq("zh-TW", 9999, "9999");
        eq("zh-TW", 10000, "1.0萬");
        eq("zh-TW", 123456, "12.3萬");
        eq("zh-TW", 100000000, "1.0億");
        eq("ja-JP", 10000, "1.0万");
        eq("ja-JP", 123456, "12.3万");
        eq("ja-JP", 100000000, "1.0億");
        eq("ko-KR", 10000, "1.0만");
        eq("ko-KR", 123456, "12.3만");
        eq("ko-KR", 100000000, "1.0억");
    }

    #[test]
    fn en_us_boundaries() {
        eq("en-US", 0, "0");
        eq("en-US", 7, "7");
        eq("en-US", 999, "999");
        eq("en-US", 1000, "1.0k");
        eq("en-US", 9999, "10.0k");
        eq("en-US", 10000, "10.0k");
        eq("en-US", 123456, "123.5k");
        eq("en-US", 999949, "999.9k");
        eq("en-US", 999950, "1.0M");
        eq("en-US", 1500000, "1.5M");
        eq("en-US", 999999999, "1.0B");
    }

    /// 负对照扫掠：任一语言任一量级，缩写形必须恰
    /// 「整数 1–3 位 + '.' + 恰 1 位小数 + 单位」，
    /// 绝不出现两位小数 / 四位整数 / 未跳档串。
    #[test]
    fn negative_shape_sweep() {
        let langs = ["zh-CN", "zh-TW", "ja-JP", "ko-KR", "en-US"];
        let sweep = [
            0u64, 1, 9, 10, 99, 100, 999, 1000, 1024, 9999, 10000, 99999, 100000, 999949,
            999950, 999999, 1000000, 9999999, 99999999, 999999999, 123456789, 9999999999,
            999999999999,
        ];
        let forbidden = [
            "1000k", "1000M", "1000万", "1000萬", "1000亿", "1000億", "1000만", "1000억",
        ];
        for lang in langs {
            for n in sweep {
                let s = compact_for(n, lang);
                for f in forbidden {
                    assert!(!s.contains(f), "unpromoted {lang} {n} -> {s}");
                }
                if let Some(dot) = s.find('.') {
                    let int_part = &s[..dot];
                    assert!(
                        !int_part.is_empty()
                            && int_part.len() <= 3
                            && int_part.bytes().all(|b| b.is_ascii_digit()),
                        "intdigits {lang} {n} -> {s}"
                    );
                    let frac = &s[dot + 1..];
                    let frac_digits = frac.bytes().take_while(|b| b.is_ascii_digit()).count();
                    assert_eq!(frac_digits, 1, "fracdigits {lang} {n} -> {s}");
                }
            }
        }
    }
}
