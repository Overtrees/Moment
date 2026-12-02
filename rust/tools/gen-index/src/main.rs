//! moment-gen-index —— index 的唯一生成源（feat_web_splash_rust_page）。
//!
//! 整个 index 的维护源在此（.rs）：骨架关节（index_page）、外壳
//! CSS/JS（shell_css/shell_js）、根背景段。产物只有
//! rust/apps/web/index.html（禁手改）。
//!
//! 开屏场色码的单一事实源 = 应用侧 rust/apps/web/src/
//! splash.rs 常量（SPLASH_GRADIENT_*，端点色码形态，
//! fix_web_splash_single_file 收拢：原 splash_art.rs 已
//! 并入 splash.rs 删除、本生成器不再写它）。
//! fix_web_splash_gradient_coverage 改判后：场渐变并入
//! 开屏 SVG 单件（face::build_fragment 的场 def + 底矩
//! 形，stops 取常量端点、轴取矢量源），背板以静态片段
//! （#mn-splash-static）与根段（零背景层）产出；生成器
//! 内不另存色值；--check 断言色码形态（两端点、无中间
//! 站）+ 场端点双向对账（矢量源 ↔ 常量）+ SVG 单件全
//! 等（生成片段 ↔ SPLASH_SVG_HTML 逐字节）+ 根段零背
//! 景层 + 禁 SPLASH_JOIN 回潮（衔接色已退役）。
//!
//! 用法：
//!   moment-gen-index            打印 index.html 到 stdout
//!   moment-gen-index --apply    写入 index.html
//!   moment-gen-index --check    index 逐字节比对 + 单源/单件断言
//!   moment-gen-index --fragment 打印开屏 SVG 片段（对账素材）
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
use gradient::{edge_join, gradient_endpoints};
use index_page::*;
use vector::SplashData;

const RBEGIN: &str = "<!-- MN-ROOT-GEN:BEGIN -->";
const REND: &str = "<!-- MN-ROOT-GEN:END -->";
const BANNER: &str = "<!-- 本文件由 moment-gen-index 生成，禁手改：维护源 = rust/tools/gen-index（.rs），重生成 cargo run -p moment-gen-index -- --apply，--check 逐字节锁（verify_rustweb §51）。 -->";

/// 开屏常量组（自 splash.rs 读取的单一事实源值）。
struct SplashConsts {
    grad_light: String,
    grad_dark: String,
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
    }
}

/// 根段（fix_web_splash_gradient_coverage 改判）：开屏相位
/// 根（html/body）**不再持有任何背景层**——场渐变已并入
/// 开屏 SVG 单件（底矩形全幅承载、stops = 端点色码），
/// 背板与应用开屏页消费同一件 SVG（静态片段见
/// build_index 的 #mn-splash-static）。本段只留
/// html height:100% 满高结构件（body 满高链），无
/// background 声明、无静态 theme-color。
fn build_root_fragment() -> String {
    "<style>\n  html { height: 100%; }\n</style>".to_string()
}

fn build_index(c: &SplashConsts, light: &SplashData, dark: &SplashData) -> String {
    let head_a = HEAD_A.replacen("<head>\n", &format!("<head>\n{}\n", BANNER), 1);
    let mut s = String::new();
    s += &head_a;
    s += RBEGIN;
    s += "\n";
    s += &build_root_fragment();
    s += "\n";
    s += REND;
    s += "\n<!-- MN-APP-CONFIG:INJECT -->";
    s += HEAD_B;
    s += shell_css::BODY_RULE;
    s += "\n";
    s += shell_css::SHELL_CSS;
    s += "\n";
    s += shell_css::STATIC_SPLASH_CSS;
    s += JOINT_PRE_MIGRATION;
    // 静态开屏片段（背板首帧）：与应用开屏页同一件 SVG
    //（face::build_fragment 与 splash.rs SPLASH_SVG_HTML
    // 逐字节同源、--check 全等锁），WASM 挂载同拍由
    // SplashPage 摘除（splash.rs 挂载 effect）。
    s += &format!(
        "<div id=\"mn-splash-static\">{}</div>",
        build_fragment(
            light,
            dark,
            gradient::gradient_endpoints(&c.grad_light),
            gradient::gradient_endpoints(&c.grad_dark),
        )
    );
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
    let consts = load_splash_consts();
    if mode == "--fragment" {
        print!(
            "{}",
            build_fragment(
                &light,
                &dark,
                gradient_endpoints(&consts.grad_light),
                gradient_endpoints(&consts.grad_dark),
            )
        );
        return;
    }
    if mode == "--report" {
        for (idx, npts, all_in, margin) in containment_report(&light) {
            println!(
                "deco {}: 控制点 {}，全内={}，最小边距 {:.2} 画布单位",
                idx, npts, all_in, margin
            );
        }
        let frag = build_fragment(
            &light,
            &dark,
            gradient_endpoints(&consts.grad_light),
            gradient_endpoints(&consts.grad_dark),
        );
        println!("片段字节数: {}", frag.len());
        for (m, data) in [("light", &light), ("dark", &dark)] {
            for (edge, y) in [("top", 0.0), ("bottom", data.view_h)] {
                let (val, resid) = edge_join(&data.background, y, data.view_w);
                println!("根衔接 {} {}: {}（边缘 minimax 残差 {:.2}/通道）", m, edge, val, resid);
            }
        }
        println!("（根渐变已改端点色码单源，矢量逐段派生/Δ 量测退役；上行 minimax 仅作端点参考）");
        return;
    }
    let index = build_index(&consts, &light, &dark);
    match mode.as_str() {
        "--check" => {
            let mut ok = true;
            let cur = std::fs::read_to_string(vector::index_path())
                .expect("读 index.html");
            if cur != index {
                println!("✗ index.html 与生成器输出不一致（须重跑 --apply）");
                ok = false;
            }
            // 色码形态断言（端点色码定案）：每条渐变常量须
            // 恰两枚色码、无百分比中间站（33 段形态回潮即
            // 红）；衔接色常量禁回潮（单色值取上端点派生）。
            for (name, g) in [("LIGHT", &consts.grad_light), ("DARK", &consts.grad_dark)] {
                if g.matches('#').count() != 2 || g.contains('%') {
                    println!("✗ 渐变非常量端点色码形态（{name}：须恰两端点色码、无中间站）: {g}");
                    ok = false;
                }
            }
            let src = std::fs::read_to_string(vector::splash_rs_path()).expect("读 splash.rs");
            if src.contains("const SPLASH_JOIN") {
                println!("✗ SPLASH_JOIN 衔接色常量回潮（已退役：单色值取渐变上端点派生）");
                ok = false;
            }
            // 根段零背景层（改判）：MN-ROOT-GEN 段不得含
            // 任何 background 声明——开屏场归 SVG 单件，
            // html/body 在开屏相位不持背景层。
            let root = build_root_fragment();
            if root.contains("background") {
                println!("✗ 根段出现 background 声明（开屏相位根零背景层、场归 SVG 单件）");
                ok = false;
            }
            // 场色码双向对账：矢量源 background 端点色与
            // splash.rs 常量端点须逐值一致（任一侧漂移即
            // 红）；SVG 场 stops 取常量端点（单源）。
            for (name, data, g) in [
                ("LIGHT", &light, &consts.grad_light),
                ("DARK", &dark, &consts.grad_dark),
            ] {
                let (f, l) = gradient_endpoints(g);
                let stops = &data.background.stops;
                if stops.first().map(|s| s.color.as_str()) != Some(f)
                    || stops.last().map(|s| s.color.as_str()) != Some(l)
                {
                    println!("✗ 场端点双向对账断裂（{name}：矢量源端点与 splash.rs 常量端点不一致）");
                    ok = false;
                }
            }
            // SVG 单件全等锁：生成片段与 splash.rs 的
            // SPLASH_SVG_HTML 须逐字节一致（背板静态件与
            // 应用开屏件同为一件、场/脸同源）。
            let frag = build_fragment(
                &light,
                &dark,
                gradient_endpoints(&consts.grad_light),
                gradient_endpoints(&consts.grad_dark),
            );
            let svg_start = src
                .find("pub const SPLASH_SVG_HTML: &str = r####\"")
                .map(|i| i + "pub const SPLASH_SVG_HTML: &str = r####\"".len());
            let svg = svg_start.and_then(|st| {
                src[st..]
                    .find("\"####;")
                    .map(|e| &src[st..st + e])
            });
            match svg {
                Some(s) if s == frag => {}
                Some(_) => {
                    println!("✗ SVG 单件全等断裂（生成片段与 splash.rs SPLASH_SVG_HTML 逐字节不一致）");
                    ok = false;
                }
                None => {
                    println!("✗ splash.rs 未找到 SPLASH_SVG_HTML 常量（单件锁无从对账）");
                    ok = false;
                }
            }
            if !index.contains("id=\"mn-splash-static\"") {
                println!("✗ index 缺静态开屏片段（#mn-splash-static 背板首帧承载）");
                ok = false;
            }
            if ok {
                println!("✓ index.html 与生成器输出逐字节一致；场端点色码双向对账 + SVG 单件全等（背板=应用同件）、根段零背景层、无衔接色");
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
