//! 格式化小件单源（Phase 3 文本下沉 A3）：折叠计数缩写
//! compact_for（原 Web countfmt.rs + iOS ExpandCountCore
//! 双份）、诊断条数紧缩 count_label（原 Web diag.rs +
//! iOS Fmt.count 双份）、字节数 format_bytes（原 Web
//! export.rs / recycle.rs 两份 + iOS ExportFormat.bytes
//! 一份）归一至此。Web 直消费、iOS 经 FFI 消费。
//!
//! 入参域：计数/字节均为非负（u64）；iOS 旧 Int 入参的
//! 负值防御（原样回串）留在 Swift 适配层，本层不承载。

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

/// 折叠计数缩写（fix_expand_count_format_20261203，
/// 用户 2026-12-03 定案）：首页时间流分组折叠态「展开
/// N 条」的 N 单点格式化。规则：缩写恒保留 1 位小数
/// （绝不两位）、整数部分最多 3 位、再大跳下一单位；
/// 四舍五入（半进、整数算术无浮点误差）；单位按语言
/// 自动——中文 万/亿、日 万/億、韩 만/억 系（×10⁴
/// 档、<10000 原样整数），英文 k/M 系（×10³ 档、
/// <1000 原样整数）。跳档一径：某档四舍五入后整数
/// 部分 ≥1000（4 位）即升档重算（999.95k →1.0M、
/// 999.9万+→亿）。语言码入参（调用方传当前生效码）。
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
    // u128 中间量防 n 近 u64 上限时 n*10 溢出（旧双
    // 份 usize/Int 算术在此域 panic/回绕，计数域不可
    // 达、归一顺手收口）。
    loop {
        let d = steps[i].0 as u128;
        let tenths = (n as u128 * 10 + d / 2) / d;
        if tenths / 10 >= 1000 && i + 1 < steps.len() {
            i += 1;
            continue;
        }
        return format!(
            "{}.{}{}",
            tenths / 10,
            tenths % 10,
            steps[i].1
        );
    }
}

/// 计数紧缩格式（日志/商店计数全端单点，
/// 2026-12-28 用户裁定标准 k/M 形式、不用
/// w）：≤999 原数；超三位紧缩为 1.2k/12k/
/// 1.2M（一位小数、.0 省略、整数算术四舍
/// 五入、无浮点；四舍五入满千升档）。五语
/// 一致，不随语言换单位。与 compact_for
/// 分工：那是折叠计数语言单位（万/億/만），
/// 本函数是日志与商店计数的标准形式。
pub fn count_label(n: u64) -> String {
    const UNITS: &[(u64, &str)] = &[
        (1_000_000_000, "B"),
        (1_000_000, "M"),
        (1_000, "k"),
    ];
    if n < 1_000 {
        return n.to_string();
    }
    let mut i = UNITS
        .iter()
        .position(|(d, _)| n >= *d)
        .unwrap_or(UNITS.len() - 1);
    loop {
        let d = UNITS[i].0 as u128;
        let t = (n as u128 * 10 + d / 2) / d;
        if t >= 10_000 && i > 0 {
            i -= 1;
            continue;
        }
        return if t % 10 == 0 {
            format!("{}{}", t / 10, UNITS[i].1)
        } else {
            format!("{}.{}{}", t / 10, t % 10, UNITS[i].1)
        };
    }
}

/// 字节数格式（原版 formatBytes 口径）：<1KB 原数 B、
/// <1MB 一位小数 KB、其余一位小数 MB（无 GB 档，
/// 大文件照出四位 MB——旧三份同规、不新造档位）。
/// 一位小数走 f64 格式化（与旧 Swift String(format:)
/// 同为 round-half-even 浮点呈现，边界值双端同出）。
pub fn format_bytes(bytes: u64) -> String {
    let b = bytes as f64;
    if bytes < 1024 {
        format!("{bytes} B")
    } else if bytes < 1024 * 1024 {
        format!("{:.1} KB", b / 1024.0)
    } else {
        format!("{:.1} MB", b / (1024.0 * 1024.0))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn eq(lang: &str, n: u64, want: &str) {
        assert_eq!(compact_for(n, lang), want, "{lang} {n}");
    }

    #[test]
    fn compact_zh_cn_boundaries() {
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
        // 未知语言码回 zh-CN（负对照：不回英文档）。
        eq("fr-FR", 10000, "1.0万");
        eq("", 9999, "9999");
    }

    #[test]
    fn compact_zh_tw_ja_ko_boundaries() {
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
    fn compact_en_us_boundaries() {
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
    fn compact_negative_shape_sweep() {
        let langs = ["zh-CN", "zh-TW", "ja-JP", "ko-KR", "en-US"];
        let sweep = [
            0u64, 1, 9, 10, 99, 100, 999, 1000, 1024, 9999,
            10000, 99999, 100000, 999949, 999950, 999999,
            1000000, 9999999, 99999999, 999999999,
            123456789, 9999999999, 999999999999,
        ];
        let forbidden = [
            "1000k", "1000M", "1000万", "1000萬", "1000亿",
            "1000億", "1000만", "1000억",
        ];
        for lang in langs {
            for n in sweep {
                let s = compact_for(n, lang);
                for f in forbidden {
                    assert!(
                        !s.contains(f),
                        "unpromoted {lang} {n} -> {s}"
                    );
                }
                if let Some(dot) = s.find('.') {
                    let int_part = &s[..dot];
                    assert!(
                        !int_part.is_empty()
                            && int_part.len() <= 3
                            && int_part
                                .bytes()
                                .all(|b| b.is_ascii_digit()),
                        "intdigits {lang} {n} -> {s}"
                    );
                    let frac = &s[dot + 1..];
                    let frac_digits = frac
                        .bytes()
                        .take_while(|b| b.is_ascii_digit())
                        .count();
                    assert_eq!(
                        frac_digits, 1,
                        "fracdigits {lang} {n} -> {s}"
                    );
                }
            }
        }
    }

    #[test]
    fn count_label_boundaries() {
        // 边界值表（2026-12-28 标准 k/M 定案）：
        // 三位内原数、超三位紧缩、.0 省略、一位
        // 小数四舍五入进位、满千升档逐值守。
        for (n, want) in [
            (0u64, "0"),
            (999, "999"),
            (1000, "1k"),
            (1234, "1.2k"),
            (9999, "10k"),
            (10000, "10k"),
            (10449, "10.4k"),
            (10499, "10.5k"),
            (12000, "12k"),
            (999949, "999.9k"),
            (999950, "1M"),
            (1234567, "1.2M"),
            (1234567890, "1.2B"),
        ] {
            assert_eq!(count_label(n), want, "count_label({n})");
        }
    }

    #[test]
    fn format_bytes_thresholds() {
        assert_eq!(format_bytes(0), "0 B");
        assert_eq!(format_bytes(1), "1 B");
        assert_eq!(format_bytes(1023), "1023 B");
        assert_eq!(format_bytes(1024), "1.0 KB");
        assert_eq!(format_bytes(1536), "1.5 KB");
        assert_eq!(format_bytes(1024 * 1024 - 1), "1024.0 KB");
        assert_eq!(format_bytes(1024 * 1024), "1.0 MB");
        assert_eq!(
            format_bytes(1536 * 1024),
            "1.5 MB"
        );
        // 无 GB 档（负对照：大值照出 MB 不升档）。
        assert_eq!(
            format_bytes(1024 * 1024 * 1024),
            "1024.0 MB"
        );
    }
}
