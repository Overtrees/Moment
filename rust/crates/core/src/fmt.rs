//! 数字格式化单源（Phase 4 消融批，2026-12-07）：
//! format_bytes 此前 Web recycle/export 两份 + iOS
//! ExportFormat.bytes 一份；compact_for 此前 Web
//! countfmt.rs 与 iOS ExpandCountCore 各一份。现唯一
//! 实现在此，Web 直调、iOS 经 FFI 消费。行为等价证
//! 据：countfmt 边界表与 format_bytes 阈值表随迁本
//! 文件金值保全，另补舍入边界与负对照扫掠。

/// 字节数格式：<1KB 原数 B、<1MB 一位小数 KB、其
/// 余一位小数 MB（与旧 Web/iOS 三份同规；舍入为
/// Rust `{:.1}` 与 Swift `%.1f` 同为最近偶数舍入，
/// 边界金值见单测）。
pub fn format_bytes(n: u64) -> String {
    if n < 1024 {
        format!("{n} B")
    } else if n < 1024 * 1024 {
        format!("{:.1} KB", n as f64 / 1024.0)
    } else {
        format!("{:.1} MB", n as f64 / (1024.0 * 1024.0))
    }
}

// ── 折叠计数缩写（fix_expand_count_format_20261203，
// 用户 2026-12-03 定案）：首页时间流分组折叠态「展
// 开 N 条」的 N 单点格式化。规则：缩写恒保留 1 位小
// 数（绝不两位）、整数部分最多 3 位、再大跳下一单
// 位；四舍五入（半进、整数算术无浮点误差）；单位
// 按语言自动——中文 万/亿、日 万/億、韩 만/억 系
// （×10⁴ 档、<10000 原样整数），英文 k/M 系（×10³
// 档、<1000 原样整数）。跳档一径：某档四舍五入后
// 整数部分 ≥1000（4 位）即升档重算（999.95k
// →1.0M、999.9万+→亿）。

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

/// 折叠计数缩写纯函数（语言码入参，单测表驱动面）。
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

#[cfg(test)]
mod tests {
    use super::{compact_for, format_bytes};

    #[test]
    fn format_bytes_thresholds() {
        assert_eq!(format_bytes(0), "0 B");
        assert_eq!(format_bytes(1), "1 B");
        assert_eq!(format_bytes(1023), "1023 B");
        assert_eq!(format_bytes(1024), "1.0 KB");
        assert_eq!(format_bytes(1536), "1.5 KB");
        assert_eq!(format_bytes(1024 * 1024 - 1), "1024.0 KB");
        assert_eq!(format_bytes(1024 * 1024), "1.0 MB");
        assert_eq!(format_bytes(5 * 1024 * 1024), "5.0 MB");
        // 舍入边界（最近偶数）：1.25KB→1.2、1.75KB→1.8，
        // 与 Swift %.1f 同判（旧 iOS 实现金值对照）。
        assert_eq!(format_bytes(1280), "1.2 KB");
        assert_eq!(format_bytes(1792), "1.8 KB");
        assert_eq!(format_bytes(2560), "2.5 KB");
    }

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
        // 未知码回 zh-CN（与原生同判）。
        eq("fr-FR", 123456, "12.3万");
        eq("", 9999, "9999");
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
