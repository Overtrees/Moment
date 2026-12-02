//! 根背景渐变派生（原 gen_splash_svg.py 同名函数逐值移植）：
//! SVG userSpaceOnUse 轴 → CSS linear-gradient 仿射重映射、
//! 横边衔接值（edge_join minimax）、数值验证网格（Δ≤1）。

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

/// 把 userSpaceOnUse 轴渐变仿射重映射为 CSS linear-gradient
/// （数学与原 Python docstring 同：s = 0.5 + (t − tC)·(D/L)）。
/// 返回 (角度字符串, [(位置%字符串, 色)])——字符串即发射
/// 形态，数值验证回代同一批舍入值。
pub fn css_gradient(grad: &Gradient, w: f64, h: f64) -> (String, Vec<(String, String)>) {
    let (x1, y1) = grad.start;
    let (x2, y2) = grad.end;
    let (dx, dy) = (x2 - x1, y2 - y1);
    let d = dx.hypot(dy);
    let (ux, uy) = (dx / d, dy / d);
    let theta = (ux).atan2(-uy).to_degrees();
    let l = (w * ux).abs() + (h * uy).abs();
    let tc = ((w / 2.0 - x1) * ux + (h / 2.0 - y1) * uy) / d;
    let stops = grad
        .stops
        .iter()
        .map(|s| {
            let pos = 50.0 + (s.offset - tc) * (d / l) * 100.0;
            (format!("{:.3}", pos), s.color.clone())
        })
        .collect();
    (format!("{:.4}", theta), stops)
}

pub fn grad_css(grad: &Gradient, w: f64, h: f64) -> String {
    let (angle, stops) = css_gradient(grad, w, h);
    let body: Vec<String> = stops
        .iter()
        .map(|(p, c)| format!("{} {}%", c, p))
        .collect();
    format!("linear-gradient({}deg, {})", angle, body.join(", "))
}

/// 按浏览器语义回代 CSS 渐变（已发射的舍入角度/位置）在盒
/// 内 (x, y) 的插值色（浮点三元组）。
fn css_ramp_at(angle_s: &str, stops: &[(String, String)], w: f64, h: f64, x: f64, y: f64) -> (f64, f64, f64) {
    let th: f64 = angle_s.parse::<f64>().expect("角度").to_radians();
    let (dx, dy) = (th.sin(), -th.cos());
    let l = (w * th.sin()).abs() + (h * th.cos()).abs();
    let s = ((x - w / 2.0) * dx + (y - h / 2.0) * dy) / l + 0.5;
    let pts: Vec<(f64, (f64, f64, f64))> = stops
        .iter()
        .map(|(p, c)| (p.parse::<f64>().expect("位置") / 100.0, hex2rgb(c)))
        .collect();
    if s <= pts[0].0 {
        return pts[0].1;
    }
    for i in 1..pts.len() {
        if s <= pts[i].0 || i == pts.len() - 1 {
            let (a, b) = (&pts[i - 1], &pts[i]);
            let u = ((s - a.0) / (b.0 - a.0).max(1e-12)).clamp(0.0, 1.0);
            return (
                a.1 .0 + (b.1 .0 - a.1 .0) * u,
                a.1 .1 + (b.1 .1 - a.1 .1) * u,
                a.1 .2 + (b.1 .2 - a.1 .2) * u,
            );
        }
    }
    pts[pts.len() - 1].1
}

/// 双模式根 CSS 渐变 vs SVG 斜坡的网格最大通道差
/// （1179×2556 参考盒、含四边与四角）。
pub fn root_gradient_max_delta(light: &crate::vector::SplashData, dark: &crate::vector::SplashData) -> f64 {
    let (nx, ny) = (41, 81);
    let mut worst = 0.0f64;
    for data in [light, dark] {
        let (w, h) = (data.view_w, data.view_h);
        let (angle, stops) = css_gradient(&data.background, w, h);
        for i in 0..nx {
            for j in 0..ny {
                let x = w * i as f64 / (nx - 1) as f64;
                let y = h * j as f64 / (ny - 1) as f64;
                let a = grad_at(&data.background, x, y);
                let b = css_ramp_at(&angle, &stops, w, h, x, y);
                worst = worst
                    .max((a.0 - b.0).abs())
                    .max((a.1 - b.1).abs())
                    .max((a.2 - b.2).abs());
            }
        }
    }
    worst
}
