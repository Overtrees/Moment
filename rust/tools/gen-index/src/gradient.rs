//! 开屏场色码工具：渐变端点对派生（自 splash.rs 色码常
//! 量串取首/末位色码、无第二存储，SVG 场 stops 与单色
//! 值场合共用）+ 横边 minimax 量测（edge_join，仅
//! --report 参考素材）。
//!
//! 沿革：原「SVG userSpaceOnUse 轴 → CSS linear-gradient
//! 仿射重映射逐段派生 33 段串 + Δ≤1 数值验证」整套已退
//! 役（2026-12-02 用户定案：渐变改纯端点色码表达、单源
//! = splash.rs 常量，生成器只读取派生背板、不再自矢量
//! 派生）。

use crate::vector::Gradient;

pub fn hex2rgb(s: &str) -> (f64, f64, f64) {
    let p = |i: usize| u8::from_str_radix(&s[i..i + 2], 16).expect("色值") as f64;
    (p(1), p(3), p(5))
}

/// 背景渐变在画布坐标 (x, y) 的插值色（浮点三元组）。
pub fn grad_at(grad: &Gradient, x: f64, y: f64) -> (f64, f64, f64) {
    let (x1, y1) = grad.start;
    let (x2, y2) = grad.end;
    let (dx, dy) = (x2 - x1, y2 - y1);
    let t = (((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0);
    let st = &grad.stops;
    for i in 1..st.len() {
        if t <= st[i].offset || i == st.len() - 1 {
            let (a, b) = (&st[i - 1], &st[i]);
            let u = ((t - a.offset) / (b.offset - a.offset).max(1e-9)).clamp(0.0, 1.0);
            let (ca, cb) = (hex2rgb(&a.color), hex2rgb(&b.color));
            return (
                ca.0 + (cb.0 - ca.0) * u,
                ca.1 + (cb.1 - ca.1) * u,
                ca.2 + (cb.2 - ca.2) * u,
            );
        }
    }
    let last = hex2rgb(&st[st.len() - 1].color);
    (last.0, last.1, last.2)
}

/// 画布横边（y=0 上边 / y=画布高下边）的衔接值：沿边密集
/// 采样、逐通道 midrange（minimax 平色逼近）。返回
/// (十六进制色, 最大残差/通道)。
pub fn edge_join(grad: &Gradient, y: f64, width: f64) -> (String, f64) {
    let samples = 2000;
    let vals: Vec<(f64, f64, f64)> = (0..=samples)
        .map(|i| grad_at(grad, width * i as f64 / samples as f64, y))
        .collect();
    let mut rgb = [0u8; 3];
    let mut resid = 0.0f64;
    for k in 0..3 {
        let pick = |v: &(f64, f64, f64)| [v.0, v.1, v.2][k];
        let lo = vals.iter().map(pick).fold(f64::INFINITY, f64::min);
        let hi = vals.iter().map(pick).fold(f64::NEG_INFINITY, f64::max);
        let mid = (lo + hi) / 2.0;
        rgb[k] = (mid + 0.5).floor() as u8;
        resid = resid.max(hi - mid).max(mid - lo);
    }
    (
        format!("#{:02X}{:02X}{:02X}", rgb[0], rgb[1], rgb[2]),
        resid,
    )
}

/// 渐变端点色对（首端点, 末端点）：色码串首/末位
/// #RRGGBB。SVG 场渐变 stops 取此对派生（色码单源 =
/// splash.rs 常量）；单色值场合取末端点（上端点），
/// 不另存衔接色（SPLASH_JOIN 退役）。
pub fn gradient_endpoints(grad: &str) -> (&str, &str) {
    let f = grad.find('#').expect("渐变串须含端点色码");
    let l = grad.rfind('#').expect("渐变串须含端点色码");
    (&grad[f..f + 7], &grad[l..l + 7])
}
