//! 文本判定小件单源（Phase 3 文本下沉 A7）：附件判图
//! att_is_image（原 Web blocks::att_file_is_image_raw
//! 判定核 + iOS MemoItem.attIsImage/attNameIsImage 双
//! 份）与斜杠面板命中高亮切分 slash_hl_parts（原 Web
//! render::slash_hl_parts + iOS SlashCmds.hlParts 双
//! 份）归一至此。Web 直消费、iOS 经 FFI 消费；清单
//! 查表（manifest → name/type）留平台层。
//!
//! 分叉裁定（注账）：
//! - 判图 type/扩展名小写取 ASCII 口径（Web 旧
//!   to_ascii_lowercase）；iOS 旧 lowercased() 为
//!   Unicode 小写，Kelvin 符号等个别码位旧判与新判
//!   可异，MIME/扩展名域内无实际差。
//! - 斜杠高亮小写取 core 标量口径：查询 trim +
//!   Unicode 小写（Web 旧 to_lowercase），文本逐标量
//!   小写须恰为单标量；iOS 旧为字素簇 lowercased
//!   且计数，组合字簇旧判不命中、新判按首标量可命
//!   中（切分仍按标量界，双端逐字一致）。

/// 附件是否为图片类文件：清单 type 非空时以其为准
/// （trim + ASCII 小写后 image/ 开头即图、非图直接
/// 否决，不再看名）；type 缺失/空才回落按名判图——
/// 扩展名取最后一个点后段（无点取全名），集合 =
/// png/jpg/jpeg/gif/webp/bmp/svg/avif/heic/heif。
pub fn att_is_image(name: &str, mime_type: Option<&str>) -> bool {
    if let Some(t) = mime_type {
        let t = t.trim();
        if !t.is_empty() {
            return t
                .to_ascii_lowercase()
                .starts_with("image/");
        }
    }
    let ext = name
        .rsplit('.')
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    matches!(
        ext.as_str(),
        "png" | "jpg" | "jpeg" | "gif" | "webp" | "bmp"
            | "svg" | "avif" | "heic" | "heif"
    )
}

/// 斜杠行命中高亮切分（D-4，原版 slash-panel.js hl
/// 口径）：raw_query 先 trim + 小写规范化，在 text 中
/// 找首个大小写不敏感命中，切成（命中前，命中段，
/// 命中后）；无命中/空查询时命中段为 None、整串归前
/// 段。文本字符的小写形须恰为单标量且与查询对应标
/// 量全等（İ 等小写展开为多标量者不命中其展开形，
/// 与 Web 旧口径逐字一致）。
pub fn slash_hl_parts(
    text: &str,
    raw_query: &str,
) -> (String, Option<String>, String) {
    let q = raw_query.trim().to_lowercase();
    let miss = || (text.to_string(), None, String::new());
    if q.is_empty() || text.is_empty() {
        return miss();
    }
    let t: Vec<char> = text.chars().collect();
    let p: Vec<char> = q.chars().collect();
    if p.is_empty() || p.len() > t.len() {
        return miss();
    }
    'outer: for i in 0..=(t.len() - p.len()) {
        for (j, qc) in p.iter().enumerate() {
            let mut low = t[i + j].to_lowercase();
            if low.next() != Some(*qc) || low.next().is_some() {
                continue 'outer;
            }
        }
        return (
            t[..i].iter().collect(),
            Some(t[i..i + p.len()].iter().collect()),
            t[i + p.len()..].iter().collect(),
        );
    }
    miss()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn att_is_image_mime_first() {
        // type 在位以 type 为准（名扩展不翻案，负对照）。
        assert!(att_is_image("a.bin", Some("image/png")));
        assert!(att_is_image("a.png", Some("IMAGE/JPEG")));
        assert!(att_is_image("a.png", Some(" image/webp ")));
        assert!(!att_is_image("a.png", Some("application/pdf")));
        assert!(!att_is_image("a.jpg", Some("text/plain")));
        // type 缺失/空/纯空白回落按名。
        assert!(att_is_image("a.png", None));
        assert!(att_is_image("a.png", Some("")));
        assert!(att_is_image("a.png", Some("  ")));
        assert!(!att_is_image("a.pdf", None));
    }

    #[test]
    fn att_is_image_by_name() {
        for name in [
            "a.png", "a.JPG", "a.jpeg", "a.gif", "a.webp",
            "a.bmp", "a.svg", "a.avif", "a.heic", "a.heif",
            "a.tar.png", "png",
        ] {
            assert!(att_is_image(name, None), "{name}");
        }
        for name in [
            "a.pdf", "a.png.bak", "a.", "", "a.mp4",
            "a.png ", ".hidden",
        ] {
            assert!(!att_is_image(name, None), "{name}");
        }
    }

    #[test]
    fn slash_hl_parts_rules() {
        assert_eq!(
            slash_hl_parts("Code Block", "code"),
            ("".into(), Some("Code".into()), " Block".into())
        );
        // raw 查询规范化：trim + 小写（调用方不再预处理）。
        assert_eq!(
            slash_hl_parts("Code Block", "  BLOCK "),
            ("Code ".into(), Some("Block".into()), "".into())
        );
        // 首个命中（不取后续）。
        assert_eq!(
            slash_hl_parts("aaa", "aa"),
            ("".into(), Some("aa".into()), "a".into())
        );
        // 无命中/空查询/查询长于文本：整串归前段。
        assert_eq!(
            slash_hl_parts("Code", "xyz"),
            ("Code".into(), None, "".into())
        );
        assert_eq!(
            slash_hl_parts("Code", "  "),
            ("Code".into(), None, "".into())
        );
        assert_eq!(
            slash_hl_parts("Co", "code"),
            ("Co".into(), None, "".into())
        );
        assert_eq!(
            slash_hl_parts("", "code"),
            ("".into(), None, "".into())
        );
        // CJK 命中与大小写不敏感混合。
        assert_eq!(
            slash_hl_parts("插入代码块", "代码"),
            ("插入".into(), Some("代码".into()), "块".into())
        );
        // 分叉裁定例：İ 小写展开为 i+U+0307 两标量，
        // 文本 İ 不命中查询 i（单标量门），查询 İ 规范
        // 化为两标量后亦不命中单字 İ——Web 旧口径同。
        assert_eq!(
            slash_hl_parts("İstanbul", "i"),
            ("İstanbul".into(), None, "".into())
        );
        assert_eq!(
            slash_hl_parts("İstanbul", "İ"),
            ("İstanbul".into(), None, "".into())
        );
        // 组合字标量切分：e+U+0301 中查询 e 命中首标量。
        assert_eq!(
            slash_hl_parts("e\u{301}clair", "e"),
            ("".into(), Some("e".into()), "\u{301}clair".into())
        );
    }
}
