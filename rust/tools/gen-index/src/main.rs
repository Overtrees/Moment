//! moment-gen-index —— index 的唯一生成源（feat_web_splash_rust_page）。
//!
//! 整个 index 的维护源在此（.rs）：骨架关节（index_page）、外壳
//! CSS/JS（shell_css/shell_js）、根背景段。产物只有
//! rust/apps/web/index.html（禁手改）。
//!
//! 开屏根页面色的单一事实源 = 应用侧 rust/apps/web/src/
//! splash.rs 常量（SPLASH_COLOR_*，单色形态，
//! fix_web_splash_single_file 收拢：原 splash_art.rs 已
//! 并入 splash.rs 删除、本生成器不再写它）。
//! fix_web_splash_single_color 改判后：开屏根页面色 =
//! 单色——根段以 body background-color 持开屏单色（深
//! 浅由根段内 @media prefers-color-scheme 分工，html
//! 不指定 background、传播门开），背板静态片段
//! （#mn-splash-static）只承载 fg SVG（场已退出 SVG、
//! face::build_fragment 不再产场 def/底矩形）；生成器
//! 内不另存色值；--check 断言单色形态（恰一枚 #RRGGBB）
//! + 根段取值与常量逐值同 + SVG 全等（生成片段 ↔
//! SPLASH_SVG_HTML 逐字节）+ SVG 无场形态（mn-splash-
//! field-* 禁在位）+ 禁 SPLASH_JOIN 回潮（衔接色已退役）。
//!
//! 用法：
//!   moment-gen-index            打印 index.html 到 stdout
//!   moment-gen-index --apply    写入 index.html
//!   moment-gen-index --check    index 逐字节比对 + 单源/单件断言
//!   moment-gen-index --fragment 打印开屏 SVG 片段（对账素材）
//!   moment-gen-index --report   包含性/体积量测（报告素材）

#![allow(dead_code)]

mod face;
mod index_page;
mod numfmt;
mod shell_css;
mod shell_js;
mod vector;

use face::{build_fragment, containment_report, load_pair};
use index_page::*;
use vector::SplashData;

const RBEGIN: &str = "<!-- MN-ROOT-GEN:BEGIN -->";
const REND: &str = "<!-- MN-ROOT-GEN:END -->";
const BANNER: &str = "<!-- 本文件由 moment-gen-index 生成，禁手改：维护源 = rust/tools/gen-index（.rs），重生成 cargo run -p moment-gen-index -- --apply，--check 逐字节锁（verify_rustweb §51）。 -->";

/// 开屏常量组（自 splash.rs 读取的单一事实源值）。
struct SplashConsts {
    color_light: String,
    color_dark: String,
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
        color_light: read_splash_const(&src, "SPLASH_COLOR_LIGHT"),
        color_dark: read_splash_const(&src, "SPLASH_COLOR_DARK"),
    }
}

/// 根段（fix_web_splash_single_color 改判）：开屏相位根
/// 页面色 = 单色，与其它页面同一种东西——html/body 持
/// 有的一个 background-color。本段背板形态：body 规则
/// 持开屏单色（取值自 splash.rs 常量单源、生成器不另
/// 存），深浅由段内 @media (prefers-color-scheme:
/// dark) 分工；html 只留 height:100% 结构件、**不指定
/// background**——传播门保持开（html 计算背景为
/// transparent/none 时 body 背景向 canvas 传播、涂满
/// 含 Safari 上下 chrome 区，与其它页面根色同机制）。
/// 无 background-image、无静态 theme-color（开屏期
/// meta 缺席沿既有结构、claim 归应用期 apply_root_bg）。
fn build_root_fragment(c: &SplashConsts) -> String {
    format!(
        "<style>\n  html {{ height: 100%; }}\n  body {{ background-color: {}; }}\n  @media (prefers-color-scheme: dark) {{\n    body {{ background-color: {}; }}\n  }}\n</style>",
        c.color_light, c.color_dark
    )
}

fn build_index(c: &SplashConsts, light: &SplashData, dark: &SplashData) -> String {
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
    s += "\n";
    s += shell_css::STATIC_SPLASH_CSS;
    s += JOINT_PRE_MIGRATION;
    // 静态开屏片段（背板首帧）：与应用开屏页同一件 SVG
    //（face::build_fragment 与 splash.rs SPLASH_SVG_HTML
    // 逐字节同源、--check 全等锁），WASM 挂载同拍由
    // SplashPage 摘除（splash.rs 挂载 effect）。本件只
    // 承载 fg，场色在根段 body 单色（见 build_root_fragment）。
    s += &format!(
        "<div id=\"mn-splash-static\">{}</div>",
        build_fragment(light, dark)
    );
    // 节奏锚点（opt_web_splash_pacing）：片段后同步记
    // 背板首帧时刻，应用读此锚对齐呼吸相位/驻留门。
    s += "<script>";
    s += shell_js::SPLASH_ANCHOR_JS;
    s += "</script>";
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
        print!("{}", build_fragment(&light, &dark));
        return;
    }
    if mode == "--report" {
        for (idx, npts, all_in, margin) in containment_report(&light) {
            println!(
                "deco {}: 控制点 {}，全内={}，最小边距 {:.2} 画布单位",
                idx, npts, all_in, margin
            );
        }
        let frag = build_fragment(&light, &dark);
        println!("片段字节数: {}", frag.len());
        println!(
            "开屏根页面色（单源 splash.rs 常量）: 浅 {} / 深 {}",
            consts.color_light, consts.color_dark
        );
        println!("（根色已改单色单源，场渐变/衔接 minimax 量测整套退役）");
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
            // 单色形态断言（单色定案）：每条根色常量须恰
            // 一枚 #RRGGBB、无第二色码（渐变形态回潮即
            // 红）；衔接色常量禁回潮。
            for (name, col) in [("LIGHT", &consts.color_light), ("DARK", &consts.color_dark)] {
                let hex_ok = col.len() == 7
                    && col.starts_with('#')
                    && col[1..].chars().all(|ch| ch.is_ascii_hexdigit());
                if !hex_ok {
                    println!("✗ 根色非常量单色形态（{name}：须恰一枚 #RRGGBB）: {col}");
                    ok = false;
                }
            }
            let src = std::fs::read_to_string(vector::splash_rs_path()).expect("读 splash.rs");
            if src.contains("const SPLASH_JOIN") {
                println!("✗ SPLASH_JOIN 衔接色常量回潮（已退役：开屏根色为单色常量、无衔接值）");
                ok = false;
            }
            if src.contains("SPLASH_GRADIENT") {
                println!("✗ SPLASH_GRADIENT 渐变常量回潮（已退役：开屏根色为 SPLASH_COLOR 单色常量）");
                ok = false;
            }
            // 根段单色对账（改判）：根段 body 背景色须与
            // splash.rs 单色常量逐值同（浅 = color_light、
            // 深色 media 内 = color_dark），且 html 规则不
            // 指定 background（传播门开）、段内无
            // background-image（根上字面一层）。
            let root = build_root_fragment(&consts);
            if !root.contains(&format!("body {{ background-color: {}; }}", consts.color_light)) {
                println!("✗ 根段 body 背景色与浅色单色常量不一致（单源对账）");
                ok = false;
            }
            if !root.contains(&format!("body {{ background-color: {}; }}", consts.color_dark)) {
                println!("✗ 根段深色 body 背景色与深色单色常量不一致（单源对账）");
                ok = false;
            }
            if root.contains("background-image") || root.contains("html { background") {
                println!("✗ 根段出现 background-image 或 html 背景指定（单色一层 + html 不指定、传播门开）");
                ok = false;
            }
            // SVG 全等锁：生成片段与 splash.rs 的
            // SPLASH_SVG_HTML 须逐字节一致（背板静态件与
            // 应用开屏件同为一件、fg 同源）。
            let frag = build_fragment(&light, &dark);
            if frag.contains("mn-splash-field") {
                println!("✗ 生成片段含场形态 mn-splash-field（场已退出 SVG、根色归 body 单色）");
                ok = false;
            }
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
            if !index.contains("window.__mnSplashT0 = performance.now();") {
                println!("✗ index 缺节奏锚点脚本（__mnSplashT0：驻留/呼吸自背板首帧起算的单点）");
                ok = false;
            }
            if !index.contains("#mn-splash-static .mn-splash-art-logo, #mn-splash .mn-splash-art-logo { transform-origin: 50% 43.56%; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }") {
                println!("✗ 静态开屏 CSS 缺背板呼吸规则（呼吸须挂 svg 元素本体 .mn-splash-art-logo、与应用件同参同播、相位由锚点接续）");
                ok = false;
            }
            // 图标竞态锁（fix_web_splash_icon_race）：外壳
            // CSS 须双罩静态与应用两容器——应用 CSS 经
            // queue_effect 延迟插入，竞态帧只靠外壳规则
            // 按 scheme 显隐 logo（浅藏深、深藏浅），缺一
            // 即偶发错图标（浅色深图标实报）。
            for token in [
                "#mn-splash-static .mn-splash-logo-d, #mn-splash .mn-splash-logo-d { display: none; }",
                "#mn-splash-static .mn-splash-logo-l, #mn-splash .mn-splash-logo-l { display: none; }",
                "#mn-splash-static .mn-splash-logo-d, #mn-splash .mn-splash-logo-d { display: block; }",
            ] {
                if !index.contains(token) {
                    println!("✗ 外壳开屏 CSS 未双罩两容器（图标竞态锁）: {token}");
                    ok = false;
                }
            }
            if index.contains("mn-splash-breath-") {
                println!("✗ 静态片段/CSS 回潮组上呼吸类 mn-splash-breath-*（呼吸承载已迁 svg 元素本体、组上动画在 WebKit 主线程吞帧）");
                ok = false;
            }
            if ok {
                println!("✓ index.html 与生成器输出逐字节一致；根段单色与 splash.rs 常量逐值对账 + SVG 全等（背板=应用同件、只承载 fg）、SVG 无场形态、无衔接色");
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
