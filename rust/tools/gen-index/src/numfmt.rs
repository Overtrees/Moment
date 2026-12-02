//! 浮点发射格式（与原 Python 生成器逐值同形）：
//! fmt = 定点 nd 位后去尾零；fmt_exact = 最短往返形
//! （整数值带 .0，与 Python repr(float) 同形）。

pub fn fmt(v: f64, nd: usize) -> String {
    if v == v.trunc() && v.abs() < 1e15 {
        return format!("{}", v as i64);
    }
    let s = format!("{:.*}", nd, v);
    let s = s.trim_end_matches('0').trim_end_matches('.');
    s.to_string()
}

pub fn fmt_exact(v: f64) -> String {
    if v == v.trunc() && v.abs() < 1e16 {
        format!("{:.1}", v)
    } else {
        format!("{}", v)
    }
}
