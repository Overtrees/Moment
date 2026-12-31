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
    // 深浅三档同口径展开（feat_web_theme_toggle）：
    // media 版加 :where(:not([data-theme="light"]))
    // 守卫、另生成 [data-theme="dark"] 强制版，色值
    // 仍只取 splash.rs 常量单源（生成物双写、源单写）。
    // 零特异性（2026-12-30 深色双色根治）：根段只持
    // 开屏首帧色，app 样式到达后须让位 base.css body
    // 根色规则。旧深色形态 html:where(...) body 特异性
    // (0,0,2) 高于 app body (0,0,1)，开屏深色 #131315
    // 常驻 body、与 html/page-root 深色根底 #000 双色
    // （浅色同特异性靠序位让位、深色漏网）。三形态全
    // 裹 :where(body) 零特异性：开屏期无竞对仍持色，
    // 开屏相位另有 apply_root_splash 内联直写同值。
    format!(
        "<style>\n  html {{ height: 100%; }}\n  :where(body) {{ background-color: {}; }}\n  @media (prefers-color-scheme: dark) {{\n    html:where(:not([data-theme=\"light\"])) :where(body) {{ background-color: {}; }}\n  }}\n  html:where([data-theme=\"dark\"]) :where(body) {{ background-color: {}; }}\n</style>",
        c.color_light, c.color_dark, c.color_dark
    )
}

/// 外壳段发射瘦身（fix_web_index_slim）：源常量保留完整
/// 注释与缩进供维护，产物剥注释 + 行首缩进 + 空行——
/// 注释约 15.5KB 原始字节随 index 每趟冷启传输与解析，
/// 剥除后行为逐字等价（字符串/正则字面量内不剥，扫描
/// 器认引号、转义、正则类与除法判别；块注释以单空格
/// 替代防 token 粘连，行注释保留换行防 ASI 形态变化）。
fn strip_shell(seg: &str, js: bool) -> String {
    let b: Vec<char> = seg.chars().collect();
    let mut out = String::with_capacity(seg.len());
    let mut i = 0;
    // 上一显著字符（正则 vs 除法判别）与上一词（return 等）。
    let mut prev: Option<char> = None;
    let mut prev_word = String::new();
    while i < b.len() {
        let c = b[i];
        let next = b.get(i + 1).copied();
        if c == '/' && next == Some('*') {
            // 块注释（JS/CSS 同）：跳到 */，以单空格替代。
            i += 2;
            while i + 1 < b.len() && !(b[i] == '*' && b[i + 1] == '/') {
                i += 1;
            }
            i = (i + 2).min(b.len());
            out.push(' ');
            continue;
        }
        if js && c == '/' && next == Some('/') {
            while i < b.len() && b[i] != '\n' {
                i += 1;
            }
            continue;
        }
        if c == '\'' || c == '"' || (js && c == '`') {
            // 字符串/模板字面量逐字保留（含转义）。
            out.push(c);
            i += 1;
            while i < b.len() {
                let d = b[i];
                out.push(d);
                i += 1;
                if d == '\\' && i < b.len() {
                    out.push(b[i]);
                    i += 1;
                } else if d == c {
                    break;
                }
            }
            prev = Some(c);
            prev_word.clear();
            continue;
        }
        if js && c == '/' {
            // 正则字面量判别：上一显著字符为运算符/开界符
            // 或 return/typeof/case 等关键字时 / 起正则，
            // 否则为除法。正则内认字符类与转义、逐字保留。
            let regex_ctx = match prev {
                None => true,
                Some(p) => {
                    "(,=:[!&|?{};+-*%<>^~".contains(p)
                        || matches!(
                            prev_word.as_str(),
                            "return" | "typeof" | "case" | "in" | "of"
                        )
                }
            };
            if regex_ctx {
                out.push(c);
                i += 1;
                let mut in_class = false;
                while i < b.len() {
                    let d = b[i];
                    out.push(d);
                    i += 1;
                    if d == '\\' && i < b.len() {
                        out.push(b[i]);
                        i += 1;
                    } else if d == '[' {
                        in_class = true;
                    } else if d == ']' {
                        in_class = false;
                    } else if d == '/' && !in_class {
                        break;
                    } else if d == '\n' {
                        break;
                    }
                }
                prev = Some('/');
                prev_word.clear();
                continue;
            }
        }
        out.push(c);
        i += 1;
        if !c.is_whitespace() {
            prev = Some(c);
            if c.is_alphanumeric() || c == '_' || c == '$' {
                prev_word.push(c);
            } else {
                prev_word.clear();
            }
        }
    }
    // 行首缩进与空行剥除（换行保留、ASI 形态不变）。
    let mut slim = String::with_capacity(out.len());
    for line in out.lines() {
        let t = line.trim_start();
        if t.is_empty() {
            continue;
        }
        slim.push_str(t);
        slim.push('\n');
    }
    slim
}

/// 深浅主题展开（feat_web_theme_toggle，与 web
/// build.rs 同机制双胞胎：外壳 CSS 暗块同口径展开，
/// 源只写一份 media 暗块）：源 CSS 只写
/// 一份 @media (prefers-color-scheme: dark) 暗块（暗值
/// 单源、不手工复制），构建期展开为两版——media 版
/// 选择器加 :where(:not([data-theme="light"])) 守卫
/// （用户强制浅色时系统深色不生效），另生成
/// [data-theme="dark"] 版（系统浅色时强制深色生效）。
/// 守卫/属性一律裹 :where() 零特异性：展开前后级联
/// 序与特异性逐值不变（body::before 暗渐变仍被其后
/// 相对色段覆写、玻璃级联序不变），只改生效条件。
/// 嵌套形态全覆盖：@supports/@media 内的暗块就地
/// 展开（dark 版留原嵌套层）；组合条件
/// (prefers-reduced-transparency) and (prefers-color-
/// scheme: dark) 的 dark 版保留残余条件。选择器改写：
/// :root/html 开头就地缀守卫，其余选择器前置
/// html 守卫祖先。字符串感知扫描（与剥注释同纪律）。
#[derive(Clone, Copy, PartialEq)]
enum ThemeVer {
    Guarded,
    ForcedDark,
}

fn theme_guard(ver: ThemeVer) -> &'static str {
    match ver {
        ThemeVer::Guarded => ":where(:not([data-theme=\"light\"]))",
        ThemeVer::ForcedDark => ":where([data-theme=\"dark\"])",
    }
}

/// 扫描一段 CSS 的顶层规则：回调 (prelude, body)，
/// body=None 为分号结尾语句（声明/@import 等）。
/// 返回逐规则重组文本由调用方拼装——此处以闭包收
/// 集输出。字符串/括号/方括号内分隔符不误判。
fn scan_rules(src: &str, mut f: impl FnMut(&str, Option<&str>) -> String) -> String {
    let b = src.as_bytes();
    let mut out = String::with_capacity(src.len());
    let mut i = 0;
    while i < b.len() {
        // 规则前导空白原样保留（minify 后段再折叠）。
        let start = i;
        let mut depth_paren = 0i32;
        let mut term = None;
        while i < b.len() {
            match b[i] {
                b'"' | b'\'' => {
                    let q = b[i];
                    i += 1;
                    while i < b.len() {
                        if b[i] == b'\\' {
                            i += 1;
                        } else if b[i] == q {
                            break;
                        }
                        i += 1;
                    }
                }
                b'(' | b'[' => depth_paren += 1,
                b')' | b']' => depth_paren -= 1,
                b'{' if depth_paren == 0 => {
                    term = Some(b'{');
                    break;
                }
                b';' if depth_paren == 0 => {
                    term = Some(b';');
                    break;
                }
                _ => {}
            }
            i += 1;
        }
        let prelude = &src[start..i];
        match term {
            Some(b';') => {
                out += &f(prelude, None);
                out.push(';');
                i += 1;
            }
            Some(b'{') => {
                // 平衡取块体（字符串感知）。
                let body_start = i + 1;
                let mut depth = 1i32;
                i += 1;
                while i < b.len() && depth > 0 {
                    match b[i] {
                        b'"' | b'\'' => {
                            let q = b[i];
                            i += 1;
                            while i < b.len() {
                                if b[i] == b'\\' {
                                    i += 1;
                                } else if b[i] == q {
                                    break;
                                }
                                i += 1;
                            }
                        }
                        b'{' => depth += 1,
                        b'}' => depth -= 1,
                        _ => {}
                    }
                    i += 1;
                }
                let body = &src[body_start..i - 1];
                out += &f(prelude, Some(body));
            }
            _ => {
                out += prelude;
                break;
            }
        }
    }
    out
}

/// 选择器表改写（逗号顶层拆分，:is()/:not() 内逗号
/// 不拆）：逐选择器缀主题守卫。
fn rewrite_selector_list(list: &str, ver: ThemeVer) -> String {
    let guard = theme_guard(ver);
    let mut parts: Vec<String> = Vec::new();
    let b = list.as_bytes();
    let mut depth = 0i32;
    let mut start = 0;
    for i in 0..b.len() {
        match b[i] {
            b'(' | b'[' => depth += 1,
            b')' | b']' => depth -= 1,
            b',' if depth == 0 => {
                parts.push(list[start..i].to_string());
                start = i + 1;
            }
            _ => {}
        }
    }
    parts.push(list[start..].to_string());
    parts
        .iter()
        .map(|sel| {
            let lead = &sel[..sel.len() - sel.trim_start().len()];
            let trail = &sel[sel.trim_end().len()..];
            let s = sel.trim();
            if s.is_empty() {
                return sel.clone();
            }
            for root in [":root", "html"] {
                if let Some(rest) = s.strip_prefix(root) {
                    if rest.is_empty()
                        || !rest
                            .chars()
                            .next()
                            .map(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_')
                            .unwrap_or(false)
                    {
                        return format!("{lead}{root}{guard}{rest}{trail}");
                    }
                }
            }
            format!("{lead}html{guard} {s}{trail}")
        })
        .collect::<Vec<_>>()
        .join(",")
}

/// 暗块块体改写为指定版：样式规则选择器缀守卫，
/// 容器 at-rule（@media/@supports/@layer/@container）
/// 递归，其余 at-rule（@keyframes/@font-face 等）与
/// 声明语句原样。
fn rewrite_dark_body(body: &str, ver: ThemeVer) -> String {
    scan_rules(body, |prelude, inner| match inner {
        None => prelude.to_string(),
        Some(inner) => {
            let head = prelude.trim_start();
            if head.starts_with('@') {
                let name: String = head[1..]
                    .chars()
                    .take_while(|c| c.is_ascii_alphanumeric() || *c == '-')
                    .collect();
                if matches!(name.as_str(), "media" | "supports" | "layer" | "container") {
                    format!("{prelude}{{{}}}", rewrite_dark_body(inner, ver))
                } else {
                    format!("{prelude}{{{inner}}}")
                }
            } else {
                format!(
                    "{}{{{}}}",
                    rewrite_selector_list(prelude, ver),
                    // 嵌套规则（CSS nesting）内的暗条件
                    // 由 expand 递归处理；声明原样。
                    expand_dark_theme(inner)
                )
            }
        }
    })
}

/// @media prelude 是否含深色条件；残余条件 = 摘除
/// (prefers-color-scheme: dark) 分量后的其余 and 分量
/// （空 = 无残余）。
fn dark_media_residual(prelude: &str) -> Option<String> {
    let head = prelude.trim_start();
    if !head.starts_with("@media") {
        return None;
    }
    let cond = head["@media".len()..].trim();
    if !cond.contains("prefers-color-scheme") || !cond.contains("dark") {
        return None;
    }
    let rest: Vec<&str> = cond
        .split(" and ")
        .filter(|p| !p.contains("prefers-color-scheme"))
        .collect();
    Some(rest.join(" and "))
}

/// 全文展开：暗 media 块 → 守卫 media 版 + 强制深版
/// （原位相邻、序不变）；其余容器递归、样式规则块体
/// 递归（嵌套暗块同口径），声明与语句原样。
fn expand_dark_theme(src: &str) -> String {
    scan_rules(src, |prelude, inner| match inner {
        None => prelude.to_string(),
        Some(inner) => {
            if let Some(residual) = dark_media_residual(prelude) {
                let guarded = rewrite_dark_body(inner, ThemeVer::Guarded);
                let forced = rewrite_dark_body(inner, ThemeVer::ForcedDark);
                if residual.is_empty() {
                    format!("{prelude}{{{guarded}}}{forced}")
                } else {
                    format!(
                        "{prelude}{{{guarded}}}@media {residual} {{{forced}}}"
                    )
                }
            } else {
                format!("{prelude}{{{}}}", expand_dark_theme(inner))
            }
        }
    })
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
    s += &expand_dark_theme(&strip_shell(shell_css::SHELL_CSS, false));
    s += "\n";
    s += &expand_dark_theme(&strip_shell(shell_css::STATIC_SPLASH_CSS, false));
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
    s += &strip_shell(shell_js::SPLASH_ANCHOR_JS, true);
    s += "</script>";
    s += "<script>";
    s += &strip_shell(shell_js::MIGRATION_JS, true);
    s += "</script>";
    s += JOINT_PRE_SWUPD;
    s += "<script>";
    s += &strip_shell(shell_js::SWUPD_JS, true);
    s += "</script>";
    s += JOINT_PRE_RESCUE;
    s += "<script>";
    s += &strip_shell(shell_js::RESCUE_JS, true);
    s += "</script>";
    s += JOINT_PRE_SLOT;
    s += "<script>";
    s += &strip_shell(shell_js::SLOT_JS, true);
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
            if !root.contains(&format!(":where(body) {{ background-color: {}; }}", consts.color_light)) {
                println!("✗ 根段 body 背景色与浅色单色常量不一致（单源对账）");
                ok = false;
            }
            if !root.contains(&format!(":where(body) {{ background-color: {}; }}", consts.color_dark)) {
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
                // 深浅三档展开后暗版双形（守卫 media 版 +
                // 强制深版，feat_web_theme_toggle 改判）。
                "html:where(:not([data-theme=\"light\"])) #mn-splash-static .mn-splash-logo-l, html:where(:not([data-theme=\"light\"])) #mn-splash .mn-splash-logo-l { display: none; }",
                "html:where(:not([data-theme=\"light\"])) #mn-splash-static .mn-splash-logo-d, html:where(:not([data-theme=\"light\"])) #mn-splash .mn-splash-logo-d { display: block; }",
                "html:where([data-theme=\"dark\"]) #mn-splash-static .mn-splash-logo-l, html:where([data-theme=\"dark\"]) #mn-splash .mn-splash-logo-l { display: none; }",
                "html:where([data-theme=\"dark\"]) #mn-splash-static .mn-splash-logo-d, html:where([data-theme=\"dark\"]) #mn-splash .mn-splash-logo-d { display: block; }",
                // 首帧主题预置（moment_theme_v1 → data-theme，
                // 根段样式生效前落定、防强制档闪色；读键经
                // 别名 g 等价瘦身，锁键名+落属性两面）。
                "'moment_theme_v1'",
                "setAttribute('data-theme',t)",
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
            // 瘦身负对照（fix_web_index_slim）：产物外壳段
            // 不得残留块注释/行首行注释（源注释只留维护面、
            // 不随冷启传输）；字符串内 // 不在此判（行首
            // 形态才算注释残留）。
            if index.contains("/*") {
                println!("✗ index 残留块注释（外壳段瘦身未生效）");
                ok = false;
            }
            if index.lines().any(|l| l.trim_start().starts_with("//")) {
                println!("✗ index 残留行注释（外壳段瘦身未生效）");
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
