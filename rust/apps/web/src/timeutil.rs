//! 时间/日期基础单点（补丁债 B-4 收口）：now_iso /
//! days_from_civil / 本地时刻格式三组基础此前散在
//! settings、editor::model、list、diag 四处逐字重复
//!（日期口径已有误取前科——list W-2 组标签误取分量）。
//! 新增时间基础一律入本模块，不得本地复刻；js_sys::Date
//! 的本地时区口径与原各份一致（get_full_year 等本地
//! getter），不引入时区库。

/// 当前时刻 ISO 串（原版 new Date().toISOString() 等价）。
pub(crate) fn now_iso() -> String {
    js_sys::Date::new_0()
        .to_iso_string()
        .as_string()
        .unwrap_or_default()
}

/// 公历日序数（days-from-civil，Howard Hinnant 算法）：
/// 1970-01-01 = 0，纯算术、无时区，供本地日期差比较。
pub(crate) fn days_from_civil(y: i64, m: i64, d: i64) -> i64 {
    let y_adj = if m <= 2 { y - 1 } else { y };
    let era = if y_adj >= 0 { y_adj } else { y_adj - 399 } / 400;
    let yoe = y_adj - era * 400;
    let mp = (m + 9) % 12;
    let doy = (153 * mp + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe - 719468
}

/// 本地时刻格式「YYYY-MM-DD HH:MM」（月/日/时/分补零）：
/// diag 归档戳与设置页历史条目共用口径。
pub(crate) fn format_local_datetime(d: &js_sys::Date) -> String {
    format!(
        "{:04}-{:02}-{:02} {:02}:{:02}",
        d.get_full_year() as i64,
        d.get_month() + 1,
        d.get_date(),
        d.get_hours(),
        d.get_minutes()
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn civil_known_days() {
        assert_eq!(days_from_civil(1970, 1, 1), 0);
        assert_eq!(days_from_civil(1970, 1, 2), 1);
        assert_eq!(days_from_civil(2000, 1, 1), 10957);
        assert_eq!(days_from_civil(2000, 2, 29), 11016);
        assert_eq!(days_from_civil(1900, 3, 1), -25508);
        assert_eq!(days_from_civil(2026, 11, 28), 20785);
    }

    /// 闰年与年末边界：相邻日恒差 1（算法单调性）。
    #[test]
    fn civil_adjacent() {
        assert_eq!(days_from_civil(2024, 2, 29) - days_from_civil(2024, 2, 28), 1);
        assert_eq!(days_from_civil(2024, 3, 1) - days_from_civil(2024, 2, 29), 1);
        assert_eq!(days_from_civil(2025, 1, 1) - days_from_civil(2024, 12, 31), 1);
        assert_eq!(days_from_civil(2023, 3, 1) - days_from_civil(2023, 2, 28), 1);
    }
}
