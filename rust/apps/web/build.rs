//! 构建期资产瘦身（slim/wasm-equal-cut + govern_wasm_size）：
//! 内嵌 CSS 与默认语言包在装载前剥除对运行时零作用的字节——
//! CSS 注释剥除与串外空白折叠（五模块 tokens/base/editor/
//! panels/splash，空白折叠 2026-12-04 实测合计省 15,239 B）
//! 与 zh-CN.json 的排版空白
//! （2,066 B）。源文件保持带注释的文档形态（开发者读源），
//! 加工只发生在 OUT_DIR 副本上。
//! 行为等价依据：CSS 注释不参与级联（剥除时以单个空格替位，
//! 保注释作为记号分隔符的语义）；空白折叠只把记号间的空白串
//! 压成单个空格、并摘除与 {};, 相邻的空格及 } 前的 ;——需要
//! 空白作分隔符处（后代组合器、值列表、calc 的 +/- 两侧）恒
//! 保留单个空格，级联语义不变；JSON 空白不参与解析（消费方
//! zh_map 只取解析后的映射，逐值等价）。加工走字符串感知的
//! 状态机：字符串字面量内的 /* 与空白不误伤、转义不脱锚。

use std::path::Path;

/// 剥除 CSS /* */ 注释（每处以单个空格替位）；字符串字面量
/// （单/双引号、含反斜杠转义）内原样保留。
fn strip_css_comments(src: &str) -> String {
    let b = src.as_bytes();
    let mut out = Vec::with_capacity(b.len());
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'"' | b'\'' => {
                let q = b[i];
                out.push(b[i]);
                i += 1;
                while i < b.len() {
                    out.push(b[i]);
                    if b[i] == b'\\' && i + 1 < b.len() {
                        i += 1;
                        out.push(b[i]);
                    } else if b[i] == q {
                        i += 1;
                        break;
                    }
                    i += 1;
                }
            }
            b'/' if i + 1 < b.len() && b[i + 1] == b'*' => {
                // 注释：跳到 */ 为止（含），原位留一个空格。
                i += 2;
                while i + 1 < b.len() && !(b[i] == b'*' && b[i + 1] == b'/') {
                    i += 1;
                }
                i = (i + 2).min(b.len());
                out.push(b' ');
            }
            c => {
                out.push(c);
                i += 1;
            }
        }
    }
    String::from_utf8(out).expect("CSS 剥注释后仍须合法 UTF-8")
}

/// 空白折叠（在剥注释结果上施行）：字符串外的空白串压成单个
/// 空格；与 `{`、`}`、`;`、`,` 相邻的空格摘除；`}` 前的 `;`
/// 摘除（末声明分号对级联无义）。字符串字面量内原样保留。
/// 与 Python 双胞胎实现（govern_wasm_size 报告）在五模块上
/// 逐字节对账一致。
fn minify_css(src: &str) -> String {
    let b = src.as_bytes();
    let mut out: Vec<u8> = Vec::with_capacity(b.len());
    let mut i = 0;
    let mut pending_space = false;
    // 待发空格的落点判定：前后任一侧是 {};, 即不发（该处空白
    // 非记号分隔符）；输出为空（文首）亦不发。
    fn emit_space(out: &mut Vec<u8>, next: u8) {
        if let Some(&last) = out.last() {
            if !matches!(last, b'{' | b'}' | b';' | b',')
                && !matches!(next, b'{' | b'}' | b';' | b',')
            {
                out.push(b' ');
            }
        }
    }
    while i < b.len() {
        match b[i] {
            b'"' | b'\'' => {
                if pending_space {
                    emit_space(&mut out, b[i]);
                    pending_space = false;
                }
                let q = b[i];
                out.push(b[i]);
                i += 1;
                while i < b.len() {
                    out.push(b[i]);
                    if b[i] == b'\\' && i + 1 < b.len() {
                        i += 1;
                        out.push(b[i]);
                    } else if b[i] == q {
                        i += 1;
                        break;
                    }
                    i += 1;
                }
            }
            c if c.is_ascii_whitespace() => {
                pending_space = true;
                i += 1;
            }
            b';' => {
                pending_space = false;
                out.push(b';');
                i += 1;
            }
            b'}' => {
                pending_space = false;
                if out.last() == Some(&b';') {
                    out.pop();
                }
                out.push(b'}');
                i += 1;
            }
            c => {
                if pending_space {
                    emit_space(&mut out, c);
                    pending_space = false;
                }
                out.push(c);
                i += 1;
            }
        }
    }
    String::from_utf8(out).expect("CSS 折叠后仍须合法 UTF-8")
}

/// 深浅主题展开（feat_web_theme_toggle）：源 CSS 只写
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

fn main() {
    // 编辑器资产指纹名（B 件分片）：build.sh 生成资产
    // 后经环境变量注入；无注入落 dev 名（资产缺失走
    // 失败提示面）。env 变化须重编以换世代锁定。
    println!("cargo:rerun-if-env-changed=MOMENT_EDITOR_ASSET");
    let asset = std::env::var("MOMENT_EDITOR_ASSET")
        .unwrap_or_else(|_| "editor-asset.dev.js".to_string());
    println!("cargo:rustc-env=MOMENT_EDITOR_ASSET={asset}");
    // 产品版本单源：iOS 构建尾段 Info.plist
    // CFBundleShortVersionString，Web 设置页
    // 版本行读构建注入、不写死（设置族批）。
    let tail = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../ios/app/build-app2.d/10-tail.sh");
    println!("cargo:rerun-if-changed={}", tail.display());
    let tail_src = std::fs::read_to_string(&tail)
        .unwrap_or_default();
    let version = tail_src
        .split("CFBundleShortVersionString</key><string>")
        .nth(1)
        .and_then(|r| r.split("</string>").next())
        .unwrap_or("dev");
    println!("cargo:rustc-env=MOMENT_VERSION={version}");
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf();
    let out = Path::new(&std::env::var("OUT_DIR").expect("OUT_DIR")).to_path_buf();
    for m in ["tokens", "base", "editor", "panels", "splash"] {
        let p = root.join(format!("styles/{m}.css"));
        println!("cargo:rerun-if-changed={}", p.display());
        let src = std::fs::read_to_string(&p).expect("读样式源");
        std::fs::write(
            out.join(format!("{m}.css")),
            minify_css(&expand_dark_theme(&strip_css_comments(&src))),
        )
        .expect("写加工后样式副本");
    }
    let lp = root.join("lang/zh-CN.json");
    println!("cargo:rerun-if-changed={}", lp.display());
    let raw = std::fs::read_to_string(&lp).expect("读默认语言包");
    let v: serde_json::Value = serde_json::from_str(&raw).expect("默认语言包须合法 JSON");
    std::fs::write(out.join("zh-CN.json"), serde_json::to_string(&v).expect("重序列化"))
        .expect("写紧凑语言包副本");
}
