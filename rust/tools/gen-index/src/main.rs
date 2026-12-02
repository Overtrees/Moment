//! moment-gen-index —— index 的唯一生成源（feat_web_splash_rust_page）。
//!
//! 整个 index 的维护源在此（.rs）：骨架关节（index_page）、外壳
//! CSS/JS（shell_css/shell_js）、根背景段与开屏脸（自原生矢量源
//! 派生，face/gradient）。产物 rust/apps/web/index.html 与
//! rust/apps/web/src/splash_art.rs 只作构建输出、禁手改。
//!
//! 用法：
//!   moment-gen-index            打印 index.html 到 stdout
//!   moment-gen-index --apply    写入 index.html 与 splash_art.rs
//!   moment-gen-index --check    两产物逐字节比对 + 渐变数值验证
//!   moment-gen-index --report   包含性/体积/衔接值量测（报告素材）

#![allow(dead_code)]

mod face;
mod gradient;
mod index_page;
mod numfmt;
mod shell_css;
mod shell_js;
mod vector;

use face::{build_fragment, containment_report, load_pair};
use gradient::{edge_join, grad_css, root_gradient_max_delta};
use index_page::*;
use vector::SplashData;

const RBEGIN: &str = "<!-- MN-ROOT-GEN:BEGIN -->";
const REND: &str = "<!-- MN-ROOT-GEN:END -->";
const BANNER: &str = "<!-- 本文件由 moment-gen-index 生成，禁手改：维护源 = rust/tools/gen-index（.rs），重生成 cargo run -p moment-gen-index -- --apply，--check 逐字节锁（verify_rustweb §51）。 -->";

/// 根背景段（body 根模型，fix_web_splash_body_model 改判）：
/// 无静态 theme-color、无 data-mn-chrome 状态规则（交接由
/// apply_root_bg 内联 background-image:none 同拍完成）。
/// 渐变持有者 = **body**——与应用根机制同构（body 滚动、
/// body 作根页面色持有者：apply_root_bg 双写中 body 内联
/// 为根色落地面，html 无自有背景时 body 背景传播至画布、
/// 带区由根背景传播铺满）。html 只留 height:100% 结构件
/// （body 满高链）。此前背板把渐变挂 html 与应用期
/// apply_root_gradient 同病（持有者错位），真机带区恒平
/// 色 (54,148,246)，本段与应用写者同批改指 body。
fn build_root_fragment(light: &SplashData, dark: &SplashData) -> String {
    let (w, h) = (light.view_w, light.view_h);
    let join_l = edge_join(&light.background, 0.0, w).0;
    let join_d = edge_join(&dark.background, 0.0, w).0;
    format!(
        "<style>\n  html {{ height: 100%; }}\n  body {{ background-color: {}; background-image: {}; }}\n  @media (prefers-color-scheme: dark) {{ body {{ background-color: {}; background-image: {}; }} }}\n</style>",
        join_l,
        grad_css(&light.background, w, h),
        join_d,
        grad_css(&dark.background, w, h)
    )
}

fn build_index(light: &SplashData, dark: &SplashData) -> String {
    let head_a = HEAD_A.replacen("<head>\n", &format!("<head>\n{}\n", BANNER), 1);
    let mut s = String::new();
    s += &head_a;
    s += RBEGIN;
    s += "\n";
    s += &build_root_fragment(light, dark);
    s += "\n";
    s += REND;
    s += "\n<!-- MN-APP-CONFIG:INJECT -->";
    s += HEAD_B;
    s += shell_css::BODY_RULE;
    s += "\n";
    s += shell_css::SHELL_CSS;
    s += JOINT_PRE_MIGRATION;
    s += "<script>";
    s += shell_js::MIGRATION_JS;
    s += "</script>";
    s += JOINT_PRE_SWUPD;
    s += "<script>";
    s += shell_js::SWUPD_JS;
    s += "</script>";
    s += JOINT_PRE_RESCUE;
    s += "<script>";
    s += shell_js::RESCUE_JS;
    s += "</script>";
    s += JOINT_PRE_SLOT;
    s += "<script>";
    s += shell_js::SLOT_JS;
    s += "</script>";
    s += TAIL;
    s
}

fn build_splash_art(light: &SplashData, dark: &SplashData) -> String {
    let frag = build_fragment(light, dark);
    assert!(!frag.contains("\"####"), "脸片段含原始串定界冲突");
    let (w, h) = (light.view_w, light.view_h);
    format!(
        "//! 生成文件，禁手改：moment-gen-index 自原生矢量源\n//! （rust/apps/ios/app/assets/native-splash）生成，与 index.html\n//! 同批 --apply 写出、--check 逐字节锁（verify_rustweb §51）。\n//! 渐变/衔接值与外壳根背板（index MN-ROOT-GEN 段）同源同值：\n//! 开屏期 apply_root_gradient 写入根的 background-image 即此\n//! SPLASH_GRADIENT_*，背板与应用根背景只过一只手、永不换值。\n\npub const SPLASH_SVG_HTML: &str = r####\"{}\"####;\n\npub const SPLASH_GRADIENT_LIGHT: &str = \"{}\";\n\npub const SPLASH_GRADIENT_DARK: &str = \"{}\";\n\npub const SPLASH_JOIN_LIGHT: &str = \"{}\";\n\npub const SPLASH_JOIN_DARK: &str = \"{}\";\n",
        frag,
        grad_css(&light.background, w, h),
        grad_css(&dark.background, w, h),
        edge_join(&light.background, 0.0, w).0,
        edge_join(&dark.background, 0.0, w).0
    )
}

fn main() {
    let mode = std::env::args().nth(1).unwrap_or_default();
    let (light, dark) = load_pair();
    if mode == "--report" {
        for (idx, npts, all_in, margin) in containment_report(&light) {
            println!(
                "deco {}: 控制点 {}，全内={}，最小边距 {:.2} 画布单位",
                idx, npts, all_in, margin
            );
        }
        let frag = build_fragment(&light, &dark);
        println!("片段字节数: {}", frag.len());
        for (m, data) in [("light", &light), ("dark", &dark)] {
            for (edge, y) in [("top", 0.0), ("bottom", data.view_h)] {
                let (val, resid) = edge_join(&data.background, y, data.view_w);
                println!("根衔接 {} {}: {}（边缘 minimax 残差 {:.2}/通道）", m, edge, val, resid);
            }
        }
        println!(
            "根 CSS 渐变 vs SVG 斜坡网格最大通道差: {:.4}（41×81、双模式）",
            root_gradient_max_delta(&light, &dark)
        );
        return;
    }
    let index = build_index(&light, &dark);
    let art = build_splash_art(&light, &dark);
    match mode.as_str() {
        "--check" => {
            let mut ok = true;
            let cur = std::fs::read_to_string(vector::index_path())
                .expect("读 index.html");
            if cur != index {
                println!("✗ index.html 与生成器输出不一致（须重跑 --apply）");
                ok = false;
            }
            let cur_art = std::fs::read_to_string(vector::splash_art_path())
                .expect("读 splash_art.rs");
            if cur_art != art {
                println!("✗ splash_art.rs 与生成器输出不一致（须重跑 --apply）");
                ok = false;
            }
            let delta = root_gradient_max_delta(&light, &dark);
            if delta > 1.0 {
                println!("✗ 根 CSS 渐变与 SVG 斜坡数值分叉（网格最大通道差 {:.3} > 1）", delta);
                ok = false;
            }
            // 渐变单源断言：应用常量与外壳根段逐字同值。
            let root = build_root_fragment(&light, &dark);
            let gl = grad_css(&light.background, light.view_w, light.view_h);
            let gd = grad_css(&dark.background, dark.view_w, dark.view_h);
            if !root.contains(&gl) || !root.contains(&gd) || !art.contains(&gl) || !art.contains(&gd) {
                println!("✗ 渐变单源断裂（根段与 splash_art 常量不同值）");
                ok = false;
            }
            if ok {
                println!(
                    "✓ index.html + splash_art.rs 与生成器输出逐字节一致；根 CSS 渐变数值验证 Δ={:.4} ≤ 1；渐变单源同值",
                    delta
                );
            } else {
                std::process::exit(1);
            }
        }
        "--apply" => {
            std::fs::write(vector::index_path(), &index).expect("写 index.html");
            std::fs::write(vector::splash_art_path(), &art).expect("写 splash_art.rs");
            println!(
                "已写入 index.html（{} 字节）与 splash_art.rs（{} 字节）",
                index.len(),
                art.len()
            );
        }
        "" => print!("{}", index),
        other => {
            eprintln!("未知参数 {other}（--apply/--check/--report）");
            std::process::exit(2);
        }
    }
}
