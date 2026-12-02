//! moment-gen-index —— index 的唯一生成源（feat_web_splash_rust_page）。
//!
//! 整个 index 的维护源在此（.rs）：骨架关节（index_page）、外壳
//! CSS/JS（shell_css/shell_js）、根背景段。产物只有
//! rust/apps/web/index.html（禁手改）。
//!
//! 开屏渐变/衔接值的单一事实源 = 应用侧 rust/apps/web/src/
//! splash.rs 常量（SPLASH_GRADIENT_*/SPLASH_JOIN_*，
//! fix_web_splash_single_file 收拢：原 splash_art.rs 已并入
//! splash.rs 删除、本生成器不再写它）：根背景段自 splash.rs
//! 常量**读取派生**，生成器内不另存数值；--check 另以原生
//! 矢量源派生值与 splash.rs 常量逐字对账（任一侧漂移即红）
//! + 根 CSS 渐变数值验证 Δ≤1。
//!
//! 用法：
//!   moment-gen-index            打印 index.html 到 stdout
//!   moment-gen-index --apply    写入 index.html
//!   moment-gen-index --check    index 逐字节比对 + 渐变单源断言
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

const RBEGIN: &str = "<!-- MN-ROOT-GEN:BEGIN -->";
const REND: &str = "<!-- MN-ROOT-GEN:END -->";
const BANNER: &str = "<!-- 本文件由 moment-gen-index 生成，禁手改：维护源 = rust/tools/gen-index（.rs），重生成 cargo run -p moment-gen-index -- --apply，--check 逐字节锁（verify_rustweb §51）。 -->";

/// 开屏常量组（自 splash.rs 读取的单一事实源值）。
struct SplashConsts {
    grad_light: String,
    grad_dark: String,
    join_light: String,
    join_dark: String,
}

/// 自 splash.rs 提取 `pub const NAME: &str = "…";` 的字面量
/// 值（常量均为单行、无转义，提取即逐字值）。缺失即 panic
/// ——单源断裂在生成期就停，不带病产出。
fn read_splash_const(src: &str, name: &str) -> String {
    let pat = format!("pub const {name}: &str = \"");
    let start = src
        .find(&pat)
        .unwrap_or_else(|| panic!("splash.rs 缺常量 {name}（单源断裂）"))
        + pat.len();
    let end = src[start..]
        .find('"')
        .unwrap_or_else(|| panic!("splash.rs 常量 {name} 未闭合"))
        + start;
    src[start..end].to_string()
}

fn load_splash_consts() -> SplashConsts {
    let src = std::fs::read_to_string(vector::splash_rs_path()).expect("读 splash.rs");
    SplashConsts {
        grad_light: read_splash_const(&src, "SPLASH_GRADIENT_LIGHT"),
        grad_dark: read_splash_const(&src, "SPLASH_GRADIENT_DARK"),
        join_light: read_splash_const(&src, "SPLASH_JOIN_LIGHT"),
        join_dark: read_splash_const(&src, "SPLASH_JOIN_DARK"),
    }
}

/// 根背景段（body 根模型，fix_web_splash_body_model 改判）：
/// 无静态 theme-color、无 data-mn-chrome 状态规则（交接由
/// apply_root_bg 内联 background-image:none 同拍完成）。
/// 渐变持有者 = **body**——与应用根机制同构（body 滚动、
/// body 作根页面色持有者：apply_root_bg 双写中 body 内联
/// 为根色落地面，html 无自有背景时 body 背景传播至画布、
/// 带区由根背景传播铺满）。html 只留 height:100% 结构件
/// （body 满高链）。渐变/衔接值自 splash.rs 常量读取
/// （单源），本函数不自带数值。
fn build_root_fragment(c: &SplashConsts) -> String {
    format!(
        "<style>\n  html {{ height: 100%; }}\n  body {{ background-color: {}; background-image: {}; }}\n  @media (prefers-color-scheme: dark) {{ body {{ background-color: {}; background-image: {}; }} }}\n</style>",
        c.join_light, c.grad_light, c.join_dark, c.grad_dark
    )
}

fn build_index(c: &SplashConsts) -> String {
    let head_a = HEAD_A.replacen("<head>\n", &format!("<head>\n{}\n", BANNER), 1);
    let mut s = String::new();
    s += &head_a;
    s += RBEGIN;
    s += "\n";
    s += &build_root_fragment(c);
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
    let consts = load_splash_consts();
    let index = build_index(&consts);
    match mode.as_str() {
        "--check" => {
            let mut ok = true;
            let cur = std::fs::read_to_string(vector::index_path())
                .expect("读 index.html");
            if cur != index {
                println!("✗ index.html 与生成器输出不一致（须重跑 --apply）");
                ok = false;
            }
            let delta = root_gradient_max_delta(&light, &dark);
            if delta > 1.0 {
                println!("✗ 根 CSS 渐变与 SVG 斜坡数值分叉（网格最大通道差 {:.3} > 1）", delta);
                ok = false;
            }
            // 渐变单源断言：splash.rs 常量（背板取数源）与原生
            // 矢量源派生值逐字同值——任一侧改值未同步另一侧即
            // 红；根段（自常量派生）含常量本身为构造同值。
            let gl = grad_css(&light.background, light.view_w, light.view_h);
            let gd = grad_css(&dark.background, dark.view_w, dark.view_h);
            let jl = edge_join(&light.background, 0.0, light.view_w).0;
            let jd = edge_join(&dark.background, 0.0, dark.view_w).0;
            if consts.grad_light != gl || consts.grad_dark != gd
                || consts.join_light != jl || consts.join_dark != jd
            {
                println!("✗ 渐变单源断裂（splash.rs 常量与原生矢量源派生值不同值）");
                ok = false;
            }
            let root = build_root_fragment(&consts);
            if !root.contains(&consts.grad_light) || !root.contains(&consts.grad_dark) {
                println!("✗ 渐变单源断裂（根段未含 splash.rs 常量）");
                ok = false;
            }
            if ok {
                println!(
                    "✓ index.html 与生成器输出逐字节一致；根 CSS 渐变数值验证 Δ={:.4} ≤ 1；渐变单源同值（splash.rs 常量）",
                    delta
                );
            } else {
                std::process::exit(1);
            }
        }
        "--apply" => {
            std::fs::write(vector::index_path(), &index).expect("写 index.html");
            println!("已写入 index.html（{} 字节）", index.len());
        }
        "" => print!("{}", index),
        other => {
            eprintln!("未知参数 {other}（--apply/--check/--report）");
            std::process::exit(2);
        }
    }
}
