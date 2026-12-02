//! 开屏脸 SVG 片段构建（原 gen_splash_svg.py build_fragment 逐值
//! 移植）：双模式几何恒等断言、共线点精简（垂距 ≤0.005）、tagline
//! ".0" 后缀剥除、装饰包含性量测。发射形态与旧生成器逐字节同。

use crate::numfmt::{fmt, fmt_exact};
use crate::vector::{load, Gradient, SplashData};

fn gradient_def(gid: &str, grad: &Gradient) -> String {
    let mut out = String::new();
    for s in &grad.stops {
        let extra = if s.opacity == 1.0 {
            String::new()
        } else {
            format!(" stop-opacity=\"{}\"", fmt_exact(s.opacity))
        };
        out += &format!(
            "<stop offset=\"{}\" stop-color=\"{}\"{}/>",
            fmt(s.offset, 5),
            s.color,
            extra
        );
    }
    format!(
        "<linearGradient id=\"{}\" gradientUnits=\"userSpaceOnUse\" x1=\"{}\" y1=\"{}\" x2=\"{}\" y2=\"{}\">{}</linearGradient>",
        gid,
        fmt(grad.start.0, 3),
        fmt(grad.start.1, 3),
        fmt(grad.end.0, 3),
        fmt(grad.end.1, 3),
        out
    )
}

/// 路径串中的全部数值（与 Python 正则 [-+]?(\d*\.\d+|\d+\.?\d*) 同集）。
fn scan_numbers(s: &str) -> Vec<f64> {
    let b = s.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < b.len() {
        let c = b[i] as char;
        let starts = c.is_ascii_digit()
            || (c == '.' && i + 1 < b.len() && (b[i + 1] as char).is_ascii_digit())
            || ((c == '-' || c == '+')
                && i + 1 < b.len()
                && ((b[i + 1] as char).is_ascii_digit()
                    || (b[i + 1] == b'.'
                        && i + 2 < b.len()
                        && (b[i + 2] as char).is_ascii_digit())));
        if starts {
            let start = i;
            if c == '-' || c == '+' {
                i += 1;
            }
            while i < b.len() && (b[i] as char).is_ascii_digit() {
                i += 1;
            }
            if i < b.len() && b[i] == b'.' {
                i += 1;
                while i < b.len() && (b[i] as char).is_ascii_digit() {
                    i += 1;
                }
            }
            if let Ok(v) = s[start..i].parse::<f64>() {
                out.push(v);
            }
        } else {
            i += 1;
        }
    }
    out
}

pub fn base_points(base_path: &str) -> Vec<(f64, f64)> {
    let nums = scan_numbers(base_path);
    let mut pts = Vec::new();
    let mut i = 0;
    while i + 1 < nums.len() {
        pts.push((nums[i], nums[i + 1]));
        i += 2;
    }
    pts
}

fn dist_seg(p: (f64, f64), a: (f64, f64), b: (f64, f64)) -> f64 {
    let (dx, dy) = (b.0 - a.0, b.1 - a.1);
    let l2 = dx * dx + dy * dy;
    if l2 == 0.0 {
        return (p.0 - a.0).hypot(p.1 - a.1);
    }
    let t = (((p.0 - a.0) * dx + (p.1 - a.1) * dy) / l2).clamp(0.0, 1.0);
    (p.0 - (a.0 + t * dx)).hypot(p.1 - (a.1 + t * dy))
}

pub fn reduce_collinear(pts: &[(f64, f64)], tol: f64) -> Vec<(f64, f64)> {
    let mut kept = vec![pts[0]];
    for i in 1..pts.len() - 1 {
        if dist_seg(pts[i], *kept.last().unwrap(), pts[i + 1]) > tol {
            kept.push(pts[i]);
        }
    }
    kept.push(pts[pts.len() - 1]);
    kept
}

fn path_from_points(pts: &[(f64, f64)]) -> String {
    let body: Vec<String> = pts
        .iter()
        .map(|(x, y)| format!("{} {}", fmt(*x, 2), fmt(*y, 2)))
        .collect();
    format!("M{}Z", body.join(" L"))
}

/// 删整数值的 ".0" 后缀（342.0 → 342），数值不变。
pub fn strip_dot_zero(d: &str) -> String {
    let b = d.as_bytes();
    let mut out = String::with_capacity(d.len());
    let mut i = 0;
    while i < b.len() {
        if i + 2 < b.len()
            && (b[i] as char).is_ascii_digit()
            && b[i + 1] == b'.'
            && b[i + 2] == b'0'
            && (i + 3 >= b.len()
                || (!(b[i + 3] as char).is_ascii_digit() && b[i + 3] != b'.'))
        {
            out.push(b[i] as char);
            i += 3;
        } else {
            out.push(b[i] as char);
            i += 1;
        }
    }
    out
}

enum Tok {
    Cmd(char),
    Num(f64),
}

fn tokenize_path(d: &str) -> Vec<Tok> {
    let b = d.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < b.len() {
        let c = b[i] as char;
        if c.is_ascii_alphabetic() {
            out.push(Tok::Cmd(c));
            i += 1;
        } else if c.is_ascii_digit()
            || c == '.'
            || c == '-'
            || c == '+'
        {
            let start = i;
            if c == '-' || c == '+' {
                i += 1;
            }
            while i < b.len() && ((b[i] as char).is_ascii_digit() || b[i] == b'.') {
                i += 1;
            }
            out.push(Tok::Num(d[start..i].parse().expect("路径数值")));
        } else {
            i += 1;
        }
    }
    out
}

/// M/c/z 路径解释（c 隐式重复）：返回全部控制点的画布坐标。
pub fn deco_control_points(d: &str, transform: &[f64]) -> Vec<(f64, f64)> {
    let toks = tokenize_path(d);
    let mut pts = Vec::new();
    let mut cur = (0.0f64, 0.0f64);
    let mut i = 0;
    let num_at = |toks: &Vec<Tok>, k: usize| -> f64 {
        match toks[k] {
            Tok::Num(v) => v,
            Tok::Cmd(_) => panic!("路径数值位出现命令"),
        }
    };
    while i < toks.len() {
        match toks[i] {
            Tok::Cmd('M') => {
                cur = (num_at(&toks, i + 1), num_at(&toks, i + 2));
                pts.push(cur);
                i += 3;
            }
            Tok::Cmd('c') => {
                i += 1;
                while i < toks.len() {
                    if let Tok::Cmd(_) = toks[i] {
                        break;
                    }
                    for _ in 0..3 {
                        let p = (
                            cur.0 + num_at(&toks, i),
                            cur.1 + num_at(&toks, i + 1),
                        );
                        pts.push(p);
                        i += 2;
                    }
                    cur = *pts.last().unwrap();
                }
            }
            Tok::Cmd('z') | Tok::Cmd('Z') => {
                i += 1;
            }
            Tok::Cmd(other) => panic!("deco 路径出现未预期命令 {other}"),
            Tok::Num(_) => panic!("路径命令位出现数值"),
        }
    }
    let (a, b, c, dd, tx, ty) = (
        transform[0], transform[1], transform[2], transform[3], transform[4],
        transform[5],
    );
    pts.iter()
        .map(|(x, y)| (a * x + c * y + tx, b * x + dd * y + ty))
        .collect()
}

pub fn containment_report(light: &SplashData) -> Vec<(usize, usize, bool, f64)> {
    let poly = base_points(&light.base_path);
    let n = poly.len();
    let inside = |px: f64, py: f64| -> bool {
        let mut cnt = false;
        for i in 0..n {
            let (x1, y1) = poly[i];
            let (x2, y2) = poly[(i + 1) % n];
            if (y1 > py) != (y2 > py) {
                let xin = x1 + (py - y1) * (x2 - x1) / (y2 - y1);
                if px < xin {
                    cnt = !cnt;
                }
            }
        }
        cnt
    };
    let edge_dist = |px: f64, py: f64| -> f64 {
        let mut m = f64::INFINITY;
        for i in 0..n {
            let a = poly[i];
            let b = poly[(i + 1) % n];
            m = m.min(dist_seg((px, py), a, b));
        }
        m
    };
    light
        .decoration
        .iter()
        .enumerate()
        .map(|(idx, dec)| {
            let pts = deco_control_points(&dec.d, &dec.transform);
            let all_in = pts.iter().all(|(x, y)| inside(*x, *y));
            let margin = pts
                .iter()
                .map(|(x, y)| edge_dist(*x, *y))
                .fold(f64::INFINITY, f64::min);
            (idx, pts.len(), all_in, margin)
        })
        .collect()
}

/// 双模式资源（几何恒等断言后返回 light/dark）。
pub fn load_pair() -> (SplashData, SplashData) {
    let light = load("light");
    let dark = load("dark");
    assert_eq!(light.base_path, dark.base_path, "basePath 双模式不一致");
    assert_eq!(light.tagline_d, dark.tagline_d, "tagline.d 双模式不一致");
    assert_eq!(
        light.tagline_transform, dark.tagline_transform,
        "tagline.transform 不一致"
    );
    assert_eq!(
        light.decoration.len(),
        dark.decoration.len(),
        "decoration 条数不一致"
    );
    for (a, b) in light.decoration.iter().zip(dark.decoration.iter()) {
        assert!(
            a.d == b.d && a.transform == b.transform && a.opacity == b.opacity,
            "decoration 双模式不一致"
        );
    }
    assert!(
        light.view_w == 1179.0 && light.view_h == 2556.0
            && dark.view_w == 1179.0 && dark.view_h == 2556.0,
        "viewBox 应为 1179x2556"
    );
    (light, dark)
}

/// 场渐变 def（fix_web_splash_gradient_coverage 改判）：场与
/// 脸同件——SVG 内以底矩形全幅承载场渐变。轴 = 矢量源
/// background 轴（userSpaceOnUse、与原生同值）；stops 只
/// 留端点两枚，色码取 splash.rs 常量端点（调用方传入、
/// 与矢量源端点由 --check 双向对账），33 段采样 stops
/// 不进 SVG。
fn field_gradient_def(gid: &str, grad: &Gradient, first: &str, last: &str) -> String {
    format!(
        "<linearGradient id=\"{}\" gradientUnits=\"userSpaceOnUse\" x1=\"{}\" y1=\"{}\" x2=\"{}\" y2=\"{}\"><stop offset=\"0\" stop-color=\"{}\"/><stop offset=\"1\" stop-color=\"{}\"/></linearGradient>",
        gid,
        fmt(grad.start.0, 3),
        fmt(grad.start.1, 3),
        fmt(grad.end.0, 3),
        fmt(grad.end.1, 3),
        first,
        last
    )
}

pub fn build_fragment(
    light: &SplashData,
    dark: &SplashData,
    field_light: (&str, &str),
    field_dark: (&str, &str),
) -> String {
    let base = path_from_points(&reduce_collinear(&base_points(&light.base_path), 0.005));
    let tag = strip_dot_zero(&light.tagline_d);
    let tag_matrix = format!(
        "matrix({})",
        light
            .tagline_transform
            .iter()
            .map(|v| fmt_exact(*v))
            .collect::<Vec<_>>()
            .join(" ")
    );
    let mut decos = String::new();
    for dec in &light.decoration {
        let m = format!(
            "matrix({})",
            dec.transform
                .iter()
                .map(|v| fmt_exact(*v))
                .collect::<Vec<_>>()
                .join(" ")
        );
        decos += &format!(
            "<path d=\"{}\" transform=\"{}\" fill=\"{}\" opacity=\"{}\"/>",
            dec.d,
            m,
            dec.fill,
            fmt_exact(dec.opacity)
        );
    }
    let mut frag = String::new();
    frag += "<svg class=\"mn-splash-art\" viewBox=\"0 0 1179 2556\" preserveAspectRatio=\"xMidYMid slice\" aria-hidden=\"true\" focusable=\"false\">";
    frag += "<defs>";
    frag += &gradient_def("mn-splash-logo-l", &light.logo_gradient);
    frag += &gradient_def("mn-splash-logo-d", &dark.logo_gradient);
    frag += &field_gradient_def("mn-splash-field-l", &light.background, field_light.0, field_light.1);
    frag += &field_gradient_def("mn-splash-field-d", &dark.background, field_dark.0, field_dark.1);
    frag += &format!("<path id=\"mn-splash-logo-base\" d=\"{}\"/>", base);
    frag += "<clipPath id=\"mn-splash-logo-clip\"><use href=\"#mn-splash-logo-base\"/></clipPath>";
    frag += "</defs>";
    // 场底矩形：全幅承载场渐变（slice 下盖满视口），绘于
    // 脸/标语之下——开屏视觉单件单层的场面。
    frag += "<rect class=\"mn-splash-field-l\" width=\"1179\" height=\"2556\" fill=\"url(#mn-splash-field-l)\"/>";
    frag += "<rect class=\"mn-splash-field-d\" width=\"1179\" height=\"2556\" fill=\"url(#mn-splash-field-d)\"/>";
    frag += "<g id=\"mn-splash-fg-logo\"><g clip-path=\"url(#mn-splash-logo-clip)\">";
    frag += "<g transform=\"translate(589.5 1113.5)\"><g class=\"mn-splash-breath-logo\"><g transform=\"translate(-589.5 -1113.5)\">";
    frag += "<use class=\"mn-splash-logo-l\" href=\"#mn-splash-logo-base\" fill=\"url(#mn-splash-logo-l)\"/>";
    frag += "<use class=\"mn-splash-logo-d\" href=\"#mn-splash-logo-base\" fill=\"url(#mn-splash-logo-d)\"/>";
    frag += &decos;
    frag += "</g></g></g></g></g>";
    frag += "<g id=\"mn-splash-fg-tag\"><g class=\"mn-splash-breath-tag\">";
    frag += &format!(
        "<path class=\"mn-splash-tagline\" d=\"{}\" transform=\"{}\"/>",
        tag, tag_matrix
    );
    frag += "</g></g>";
    frag += "</svg>";
    frag
}
