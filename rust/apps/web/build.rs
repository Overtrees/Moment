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
            minify_css(&strip_css_comments(&src)),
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
