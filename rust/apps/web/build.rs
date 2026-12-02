//! 构建期资产瘦身（slim/wasm-equal-cut）：内嵌 CSS 与默认语言包在
//! 装载前剥除对运行时零作用的字节——CSS 注释（四模块合计
//! 43,590 B）与 zh-CN.json 的排版空白（2,066 B）。源文件保持带
//! 注释的文档形态（开发者读源），剥除只发生在 OUT_DIR 副本上。
//! 行为等价依据：CSS 注释不参与级联（剥除时以单个空格替位，
//! 保注释作为记号分隔符的语义）；JSON 空白不参与解析（消费方
//! zh_map 只取解析后的映射，逐值等价）。剥除走字符串感知的
//! 状态机：字符串字面量内的 /* 不误伤、转义不脱锚。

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

fn main() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf();
    let out = Path::new(&std::env::var("OUT_DIR").expect("OUT_DIR")).to_path_buf();
    for m in ["tokens", "base", "editor", "panels", "splash"] {
        let p = root.join(format!("styles/{m}.css"));
        println!("cargo:rerun-if-changed={}", p.display());
        let src = std::fs::read_to_string(&p).expect("读样式源");
        std::fs::write(out.join(format!("{m}.css")), strip_css_comments(&src))
            .expect("写剥注释样式副本");
    }
    let lp = root.join("lang/zh-CN.json");
    println!("cargo:rerun-if-changed={}", lp.display());
    let raw = std::fs::read_to_string(&lp).expect("读默认语言包");
    let v: serde_json::Value = serde_json::from_str(&raw).expect("默认语言包须合法 JSON");
    std::fs::write(out.join("zh-CN.json"), serde_json::to_string(&v).expect("重序列化"))
        .expect("写紧凑语言包副本");
}
