//! 图片自然尺寸 + 几何预留（D-22 续项，用户 2026-11-24
//! 立项）：批 11 已给编辑页图片落 loading="lazy" /
//! decoding="async"，但全块同帧挂载 + 图片零预留高度，
//! 赋 src 时全图挤在懒加载阈值内、属性被击穿（20 图长
//! 备忘开页仍 20/20 解码）。本模块是编辑页全部图片呈现
//! 共用的唯一预留机制（BlobMedia / URL 形 image 块 /
//! gallery Url 项 / MdPreview 行内图共同消费）：
//!   - 附件图：取字节时从字节头解析自然尺寸（PNG /
//!     JPEG / GIF / WebP 纯 Rust 小解析器，异常字节安全
//!     失败、无预留回退现行行为），并按 fileId 回填缓存；
//!   - URL 图：尺寸缓存（键 = URL，localStorage 持久），
//!     首次由元素 load 事件回填（track_img_load），再次
//!     进入即有预留；data: 图直接解析其 base64 头部、
//!     不入缓存；blob: 不缓存（会话内临时地址）；
//!   - 预留样式按呈现上下文的现行 CSS 几何分三型
//!     （Reserve），目标是占位盒几何 == 载入后最终几何、
//!     载入零位移。几何实证（box，应用真实 CSS）：
//!     width/height 属性与单独 aspect-ratio 均被现行规则
//!     （全局 height:auto 等）压成 0 盒，只有内联
//!     width + aspect-ratio 能预留；高图还需在 width 里
//!     以 calc 把 max-height 上限折算成宽度上限。

use std::cell::RefCell;
use std::collections::HashMap;
use std::sync::atomic::{AtomicU32, Ordering};

/// 预留样式型：与各呈现上下文现行 CSS 的最终几何对应。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Reserve {
    /// 独立图片块（.atomic[data-type=image] > img）：
    /// width auto、max-width 100%、max-height 668px、
    /// object-fit contain、margin auto。
    Capped,
    /// MD 行内图（.markdown-render img）：width auto、
    /// max-width 100%、无高度上限。
    Natural,
    /// 宽 100% 型（附件图 / 图文卡 / gallery / 图文行）：
    /// 宽度由 CSS 定死，只需 aspect-ratio 定高；高度被
    /// CSS 定死处（gallery 366px、图文行 100%）aspect
    /// 自动失效、无副作用。
    Fill,
}

/// 独立图片块的高度上限（editor.css
/// .atomic[data-type="image"] > img 的 max-height，与
/// 该规则同值；改那条规则须同步改这里）。
const STANDALONE_MAX_H: u32 = 668;

/// 按型生成预留内联样式；尺寸未知返回空串（无预留、
/// 与现行行为一致）。载入后同一元素同一式样：内联
/// width 的 min() 三项（自然宽 / 容器宽 / 高度上限折
/// 算宽）与样式表最终几何逐项同值（box 实证大图
/// 1200x900、高图 900x2000、小图 200x150 三形载入前
/// 后盒逐字一致）。
pub fn reserve_style(mode: Reserve, size: Option<(u32, u32)>) -> String {
    let Some((w, h)) = size.filter(|(w, h)| *w > 0 && *h > 0) else {
        return String::new();
    };
    match mode {
        Reserve::Capped => format!(
            "width:min({w}px,100%,calc({STANDALONE_MAX_H}px * {w} / {h}));aspect-ratio:{w}/{h};"
        ),
        Reserve::Natural => format!("width:min({w}px,100%);aspect-ratio:{w}/{h};"),
        Reserve::Fill => format!("aspect-ratio:{w}/{h};"),
    }
}

// ── 字节头解析（纯函数，异常输入安全失败）────────────

fn be32(b: &[u8], off: usize) -> Option<u32> {
    Some(u32::from_be_bytes(b.get(off..off + 4)?.try_into().ok()?))
}

fn le16(b: &[u8], off: usize) -> Option<u16> {
    Some(u16::from_le_bytes(b.get(off..off + 2)?.try_into().ok()?))
}

fn le24(b: &[u8], off: usize) -> Option<u32> {
    let s = b.get(off..off + 3)?;
    Some(s[0] as u32 | (s[1] as u32) << 8 | (s[2] as u32) << 16)
}

/// 从图片字节头解析自然尺寸（宽，高）。只读头部元数
/// 据、不解码；任何签名不符 / 越界 / 零尺寸都返回
/// None（调用方回退无预留）。
pub fn parse_image_size(bytes: &[u8]) -> Option<(u32, u32)> {
    let size = parse_png(bytes)
        .or_else(|| parse_gif(bytes))
        .or_else(|| parse_jpeg(bytes))
        .or_else(|| parse_webp(bytes))?;
    if size.0 == 0 || size.1 == 0 {
        None
    } else {
        Some(size)
    }
}

/// EXIF 方向（TIFF IFD0 标签 0x0112）：手机竖拍
/// JPEG 的 SOF 存的是未旋转像素尺寸、显示尺寸由
/// EXIF 方向决定（5–8 宽高互换）。字节解析若只认
/// SOF，预留宽高比与浏览器 naturalWidth/Height
/// （已定向）相反——Fill 型 cover 裁成横条、Capped/
/// Natural 型盒高错位（线 Q 实证：EXIF6 竖图卡高
/// 202px 裁切 vs 无 EXIF 同像素 642px）。解析器统
/// 一返回定向后尺寸，与 track_img_load 的 natural
/// 回填同源同值。TIFF 入参为 TIFF 头起始字节
/// （JPEG APP1 的 `Exif\0\0` 之后 / PNG eXIf 块 /
/// WebP EXIF 块）；任何结构不符安全回 None。
fn exif_orientation(tiff: &[u8]) -> Option<u16> {
    let le = match tiff.get(0..2)? {
        b"II" => true,
        b"MM" => false,
        _ => return None,
    };
    let u16at = |off: usize| -> Option<u16> {
        let s = tiff.get(off..off + 2)?;
        Some(if le {
            u16::from_le_bytes([s[0], s[1]])
        } else {
            u16::from_be_bytes([s[0], s[1]])
        })
    };
    let u32at = |off: usize| -> Option<u32> {
        let s = tiff.get(off..off + 4)?;
        Some(if le {
            u32::from_le_bytes([s[0], s[1], s[2], s[3]])
        } else {
            u32::from_be_bytes([s[0], s[1], s[2], s[3]])
        })
    };
    if u16at(2)? != 42 {
        return None;
    }
    let ifd = u32at(4)? as usize;
    let count = u16at(ifd)? as usize;
    // 条数上限防坏形越界走查（真实 IFD0 条数远小于此）。
    if count > 512 {
        return None;
    }
    for n in 0..count {
        let e = ifd + 2 + n * 12;
        if u16at(e)? == 0x0112 {
            // type SHORT(3) count 1：值在条目值域前
            // 2 字节（按 TIFF 字节序读即得方向值）。
            if u16at(e + 2)? == 3 && u32at(e + 4)? >= 1 {
                let v = u16at(e + 8)?;
                if (1..=8).contains(&v) {
                    return Some(v);
                }
            }
            return None;
        }
    }
    None
}

/// 按 EXIF 方向把存储尺寸换算为显示尺寸：方向
/// 5–8 为转置族（90°/270° 旋转），宽高互换；
/// 1–4 与无方向恒等。
fn orient_size(size: (u32, u32), orientation: Option<u16>) -> (u32, u32) {
    match orientation {
        Some(5..=8) => (size.1, size.0),
        _ => size,
    }
}

/// JPEG 头窗内的 EXIF 方向（段走查 APP1）：深埋
/// SOF 的 Blob 走查路（blobio）以此把走查所得存
/// 储尺寸定向，与整头解析同口径。
pub(crate) fn jpeg_head_orientation(b: &[u8]) -> Option<u16> {
    if b.len() < 4 || b[0] != 0xFF || b[1] != 0xD8 {
        return None;
    }
    let mut i = 2usize;
    loop {
        if b.get(i)? != &0xFF {
            return None;
        }
        let mut j = i + 1;
        while b.get(j) == Some(&0xFF) {
            j += 1;
        }
        let marker = *b.get(j)?;
        i = j + 1;
        if marker == 0xD8 || marker == 0xD9 || marker == 0x01 || (0xD0..=0xD7).contains(&marker) {
            continue;
        }
        // SOS 起为熵编码数据，段走查到此为止。
        if marker == 0xDA {
            return None;
        }
        let seg_len = u16::from_be_bytes([*b.get(i)?, *b.get(i + 1)?]) as usize;
        if seg_len < 2 {
            return None;
        }
        if marker == 0xE1 {
            if let Some(payload) = b.get(i + 2..i + seg_len) {
                if let Some(tiff) = payload.strip_prefix(b"Exif\0\0") {
                    return exif_orientation(tiff);
                }
            }
        }
        i += seg_len;
    }
}

fn parse_png(b: &[u8]) -> Option<(u32, u32)> {
    if b.len() < 24 || b.get(0..8)? != b"\x89PNG\r\n\x1a\n" || b.get(12..16)? != b"IHDR" {
        return None;
    }
    let size = (be32(b, 16)?, be32(b, 20)?);
    // eXIf 块（IHDR 后逐块走查，块长 u32be 含数
    // 据不含长/型/CRC）：命中即定向，与 JPEG 同口径。
    let mut off = 8usize;
    loop {
        // 头窗截断（块头不全）：已得 IHDR 尺寸即
        // 落定，不因尾部缺失整图失败。
        let Some(len) = be32(b, off) else { return Some(size) };
        let len = len as usize;
        let Some(ty) = b.get(off + 4..off + 8) else { return Some(size) };
        if ty == b"eXIf" {
            let Some(data) = b.get(off + 8..off + 8 + len) else { return Some(size) };
            return Some(orient_size(size, exif_orientation(data)));
        }
        if ty == b"IEND" || ty == b"IDAT" {
            return Some(size);
        }
        off += 12 + len;
    }
}

fn parse_gif(b: &[u8]) -> Option<(u32, u32)> {
    let sig = b.get(0..6)?;
    if sig != b"GIF87a" && sig != b"GIF89a" {
        return None;
    }
    Some((le16(b, 6)? as u32, le16(b, 8)? as u32))
}

fn parse_jpeg(b: &[u8]) -> Option<(u32, u32)> {
    if b.len() < 4 || b[0] != 0xFF || b[1] != 0xD8 {
        return None;
    }
    // 段走查：FF <marker> <len:u16be（含自身 2 字节）>
    // <payload len-2>；SOFn 段 payload 首 5 字节为
    // precision(1) + height(2) + width(2)。SOF 给存
    // 储尺寸、APP1 EXIF 给方向，两者齐备（或走查
    // 到 SOS）才落定定向后尺寸——EXIF 段序在 SOF
    // 前后皆可，单认 SOF 即返会漏定向（线 Q）。
    let mut i = 2usize;
    let mut sof: Option<(u32, u32)> = None;
    let mut orientation: Option<u16> = None;
    loop {
        // 头窗截断/段界不齐：已得 SOF 即落定，
        // 不因尾部缺失整图失败。
        match b.get(i) {
            Some(&0xFF) => {}
            _ => return sof.map(|s| orient_size(s, orientation)),
        }
        let mut j = i + 1;
        while b.get(j) == Some(&0xFF) {
            j += 1;
        }
        let Some(&marker) = b.get(j) else {
            return sof.map(|s| orient_size(s, orientation));
        };
        i = j + 1;
        // 无长度字段的独立标记：SOI / EOI / TEM / RSTn
        if marker == 0xD8 || marker == 0xD9 || marker == 0x01 || (0xD0..=0xD7).contains(&marker) {
            continue;
        }
        // SOS 起为熵编码数据：走查止于此，已得 SOF
        // 即以现行方向落定。
        if marker == 0xDA {
            return sof.map(|s| orient_size(s, orientation));
        }
        let (Some(&l0), Some(&l1)) = (b.get(i), b.get(i + 1)) else {
            return sof.map(|s| orient_size(s, orientation));
        };
        let seg_len = u16::from_be_bytes([l0, l1]) as usize;
        if seg_len < 2 {
            return sof.map(|s| orient_size(s, orientation));
        }
        if matches!(
            marker,
            0xC0 | 0xC1 | 0xC2 | 0xC3 | 0xC5 | 0xC6 | 0xC7 | 0xC9 | 0xCA | 0xCB | 0xCD | 0xCE | 0xCF
        ) {
            let h = u16::from_be_bytes([*b.get(i + 3)?, *b.get(i + 4)?]) as u32;
            let w = u16::from_be_bytes([*b.get(i + 5)?, *b.get(i + 6)?]) as u32;
            sof = Some((w, h));
            if orientation.is_some() {
                return Some(orient_size((w, h), orientation));
            }
        } else if marker == 0xE1 && orientation.is_none() {
            if let Some(payload) = b.get(i + 2..i + seg_len) {
                if let Some(tiff) = payload.strip_prefix(b"Exif\0\0") {
                    orientation = exif_orientation(tiff);
                    if let Some(s) = sof {
                        return Some(orient_size(s, orientation));
                    }
                }
            }
        }
        i += seg_len;
    }
}

fn parse_webp(b: &[u8]) -> Option<(u32, u32)> {
    if b.get(0..4)? != b"RIFF" || b.get(8..12)? != b"WEBP" {
        return None;
    }
    let size = match b.get(12..16)? {
        b"VP8X" => (le24(b, 24)? + 1, le24(b, 27)? + 1),
        b"VP8 " => {
            if b.get(23..26)? != b"\x9d\x01\x2a" {
                return None;
            }
            let w = (le16(b, 26)? & 0x3FFF) as u32;
            let h = (le16(b, 28)? & 0x3FFF) as u32;
            (w, h)
        }
        b"VP8L" => {
            if b.get(20)? != &0x2F {
                return None;
            }
            let v = u32::from_le_bytes(b.get(21..25)?.try_into().ok()?);
            ((v & 0x3FFF) + 1, ((v >> 14) & 0x3FFF) + 1)
        }
        _ => return None,
    };
    // EXIF 块定向（与 JPEG/PNG 同口径）：RIFF 块
    // 走查（型 4 + 长 u32le，数据奇数长补 1 字节
    // 对齐）；EXIF 块数据为 TIFF 头（个别写出方带
    // `Exif\0\0` 前缀，两形皆认）。
    let mut off = 12usize;
    loop {
        // 头窗截断：已得尺寸即落定（与 PNG/JPEG 同口径）。
        let Some(ty) = b.get(off..off + 4) else { return Some(size) };
        let Some(lenb) = b.get(off + 4..off + 8) else { return Some(size) };
        let len = u32::from_le_bytes(lenb.try_into().ok()?) as usize;
        if ty == b"EXIF" {
            let Some(data) = b.get(off + 8..off + 8 + len) else { return Some(size) };
            let tiff = data.strip_prefix(b"Exif\0\0").unwrap_or(data);
            return Some(orient_size(size, exif_orientation(tiff)));
        }
        off += 8 + len + (len % 2);
    }
}

/// SVG 字节嗅探：SVG 是文本格式、无二进制签名，
/// parse_image_size 对它恒失败；且无 MIME 类型的 Blob
/// URL 在 <img> 中不会被当作 SVG 解码（浏览器不嗅探
/// 文本格式，实证见 fix_web_imgtext_fill）——BlobMedia
/// 据此为 SVG 字节改走带类型 Blob URL（idb.rs
/// blob_url_typed 的 D-21 口径，此前只惠及列表封面）。
/// 判定：去 BOM 与前导空白后以 `<svg` 起头，或以
/// `<?xml` 起头且前 1024 字节内含 `<svg` 标签。
pub fn is_svg(bytes: &[u8]) -> bool {
    let b = if bytes.starts_with(&[0xEF, 0xBB, 0xBF]) {
        &bytes[3..]
    } else {
        bytes
    };
    let start = b
        .iter()
        .position(|c| !matches!(c, b' ' | b'\t' | b'\r' | b'\n'))
        .unwrap_or(b.len());
    let b = &b[start..];
    let tag_at = |s: &[u8]| -> bool {
        // `<svg` 后须紧跟空白 / > / /，防 <svgx 类伪命中
        s.starts_with(b"<svg")
            && matches!(s.get(4), Some(b' ' | b'\t' | b'\r' | b'\n' | b'>' | b'/'))
    };
    if tag_at(b) {
        return true;
    }
    if b.starts_with(b"<?xml") {
        let head = &b[..b.len().min(1024)];
        return head.windows(5).any(|w| tag_at(w));
    }
    false
}

/// data:image/*;base64 图：解码头部前缀（≤1024 个
/// base64 字符 ≈ 768 字节，覆盖 PNG/GIF/WebP 定长头
/// 与绝大多数 JPEG 的 SOF 位置）后走同一解析器。
pub fn parse_data_uri_size(uri: &str) -> Option<(u32, u32)> {
    let rest = uri.strip_prefix("data:image/")?;
    let (_, b64) = rest.split_once(";base64,")?;
    let take = b64.len().min(1024) / 4 * 4;
    let bytes = moment_core::base64::decode_prefix(b64.get(..take)?)?;
    parse_image_size(&bytes)
}

// ── 尺寸缓存（URL / fileId 双键，localStorage 持久）──

// v2（线 Q）：v1 表内 EXIF 图存的是未定向尺寸，
// 与定向后解析口径冲突，换键整表重建（尺寸可由
// 载入/字节解析随时重建，只损失一次预留机会）。
const CACHE_KEY: &str = "moment_imgsize_v2";
/// 条数上限：超限整表清空自愈（尺寸可随时由 load /
/// 字节解析重建，清表只损失一次预留机会）。
const CACHE_CAP: usize = 400;
/// 键长上限：异常长 URL 不入表。
const KEY_MAX: usize = 2048;

thread_local! {
    static CACHE: RefCell<Option<HashMap<String, (u32, u32)>>> =
        const { RefCell::new(None) };
}

fn fid_key(fid: &str) -> String {
    format!("fid:{fid}")
}

fn with_cache<R>(f: impl FnOnce(&mut HashMap<String, (u32, u32)>) -> R) -> R {
    CACHE.with(|c| {
        let mut slot = c.borrow_mut();
        if slot.is_none() {
            let map = load_cache();
            if !map.is_empty() {
                crate::diag::trace(
                    "IMGSIZE",
                    &format!("size cache restored: {} entries", map.len()),
                );
            }
            *slot = Some(map);
        }
        f(slot.as_mut().expect("cache initialized"))
    })
}

/// URL 图的已知尺寸：data: 直读头部（不查缓存）、
/// blob: 恒无、http(s) 查缓存。
pub fn size_for_url(url: &str) -> Option<(u32, u32)> {
    if url.starts_with("data:") {
        return parse_data_uri_size(url);
    }
    if url.starts_with("blob:") || url.is_empty() {
        return None;
    }
    with_cache(|c| c.get(url).copied())
}

/// 附件图的已知尺寸（此前任一次取字节解析过即有）。
pub fn size_for_fid(fid: &str) -> Option<(u32, u32)> {
    with_cache(|c| c.get(&fid_key(fid)).copied())
}

fn record(key: &str, w: u32, h: u32) {
    if w == 0 || h == 0 || key.len() > KEY_MAX {
        return;
    }
    with_cache(|c| {
        if c.get(key) == Some(&(w, h)) {
            return;
        }
        if c.len() >= CACHE_CAP && !c.contains_key(key) {
            // 整表清空自愈记行（feat_web_diag_decision_coverage）：
            // 此前清表决策无行，尺寸预留突然全失时读不出原因。
            crate::diag::log(
                "IMGSIZE",
                &format!("size cache full ({}), cleared src=imgsize", CACHE_CAP),
            );
            c.clear();
        }
        c.insert(key.to_string(), (w, h));
        persist_cache(c);
    });
}

/// URL 图载入后回填（track_img_load 调用）：只收
/// http(s)——data: 渲染时直读、blob: 会话临时地址。
pub fn record_url_size(url: &str, w: u32, h: u32) {
    if url.starts_with("http://") || url.starts_with("https://") {
        record(url, w, h);
    }
}

/// 附件图取字节解析后回填（BlobMedia 调用）。
pub fn record_fid_size(fid: &str, w: u32, h: u32) {
    record(&fid_key(fid), w, h);
}

#[cfg(target_arch = "wasm32")]
fn load_cache() -> HashMap<String, (u32, u32)> {
    let raw = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
        .and_then(|s| s.get_item(CACHE_KEY).ok())
        .flatten();
    match raw {
        Some(json) => match serde_json::from_str::<HashMap<String, (u32, u32)>>(&json) {
            Ok(m) => m,
            Err(_) => {
                // 解析失败回空表记行（feat_web_diag_decision_coverage）。
                crate::diag::log("IMGSIZE", "size cache parse failed, starting empty src=imgsize");
                HashMap::new()
            }
        },
        None => HashMap::new(),
    }
}

#[cfg(not(target_arch = "wasm32"))]
fn load_cache() -> HashMap<String, (u32, u32)> {
    HashMap::new()
}

#[cfg(target_arch = "wasm32")]
fn persist_cache(map: &HashMap<String, (u32, u32)>) {
    if let Some(storage) = web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
    {
        if let Ok(json) = serde_json::to_string(map) {
            let _ = storage.set_item(CACHE_KEY, &json);
        }
    }
}

#[cfg(not(target_arch = "wasm32"))]
fn persist_cache(_map: &HashMap<String, (u32, u32)>) {}

// ── Diag 抽样（结果侧：真实解析到的尺寸）────────────

static PARSED_COUNT: AtomicU32 = AtomicU32::new(0);

/// 附件字节解析成功时回记：每 20 次抽样落一行 Diag，
/// 防长文档开页刷屏；计数本身即结果侧量测。
pub fn note_parsed(fid: &str, w: u32, h: u32) {
    let n = PARSED_COUNT.fetch_add(1, Ordering::Relaxed) + 1;
    if n % 20 == 1 {
        crate::diag::trace("IMGSIZE", &format!("parsed {fid} {w}x{h} (#{n})"));
    }
}

static PARSE_FAIL_COUNT: AtomicU32 = AtomicU32::new(0);

/// 解析失败回记（feat_web_diag_decision_coverage）：与成功
/// 抽样同口径每 20 次一行——此前失败恒无行、失败率不可
/// 读，调用方回退无预留时 Diag 读不出是字节坏了还是没取到。
pub fn note_parse_failed(fid: &str) {
    let n = PARSE_FAIL_COUNT.fetch_add(1, Ordering::Relaxed) + 1;
    if n % 20 == 1 {
        crate::diag::log("IMGSIZE", &format!("parse failed {fid} (#{n}) src=imgsize"));
    }
}

// ── URL 图 load 回填（元素级监听）────────────────────

/// URL 图挂载后调用：元素已 complete 则当场回填，
/// 否则装 load 监听，元素每次载入完成按其当时 src
/// 回填（编辑中改 URL 也能跟上）。监听闭包随元素生
/// 命周期存活（forget），每元素一份、量级可忽略。
#[cfg(target_arch = "wasm32")]
pub fn track_img_load(evt: dioxus::prelude::MountedEvent) {
    use dioxus::web::WebEventExt;
    use wasm_bindgen::JsCast;
    let Some(el) = evt.data().try_as_web_event() else {
        return;
    };
    let Ok(img) = el.dyn_into::<web_sys::HtmlImageElement>() else {
        return;
    };
    if record_from_img(&img) {
        return;
    }
    let img2 = img.clone();
    let cb = wasm_bindgen::closure::Closure::<dyn FnMut()>::new(move || {
        record_from_img(&img2);
    });
    let _ = img.add_event_listener_with_callback(
        "load",
        cb.as_ref().unchecked_ref(),
    );
    cb.forget();
}

#[cfg(not(target_arch = "wasm32"))]
pub fn track_img_load(_evt: dioxus::prelude::MountedEvent) {}

#[cfg(target_arch = "wasm32")]
fn record_from_img(img: &web_sys::HtmlImageElement) -> bool {
    let w = img.natural_width();
    let h = img.natural_height();
    if w == 0 || h == 0 {
        return false;
    }
    // 键与渲染侧查询同串：src 属性原值优先，绝对化后
    // 的 current_src 兜底（两者不同时各记一份）。
    let attr = img.get_attribute("src").unwrap_or_default();
    let current = img.current_src();
    record_url_size(&attr, w, h);
    if current != attr {
        record_url_size(&current, w, h);
    }
    true
}

#[cfg(test)]
mod tests {
    use super::*;

    fn png_bytes(w: u32, h: u32) -> Vec<u8> {
        let mut v = Vec::new();
        v.extend_from_slice(b"\x89PNG\r\n\x1a\n");
        v.extend_from_slice(&13u32.to_be_bytes());
        v.extend_from_slice(b"IHDR");
        v.extend_from_slice(&w.to_be_bytes());
        v.extend_from_slice(&h.to_be_bytes());
        v.extend_from_slice(&[8, 2, 0, 0, 0]);
        v
    }

    #[test]
    fn png_header() {
        assert_eq!(parse_image_size(&png_bytes(1200, 900)), Some((1200, 900)));
        assert_eq!(parse_image_size(&png_bytes(1, 1)), Some((1, 1)));
    }

    #[test]
    fn gif_header() {
        let mut v = b"GIF89a".to_vec();
        v.extend_from_slice(&640u16.to_le_bytes());
        v.extend_from_slice(&480u16.to_le_bytes());
        assert_eq!(parse_image_size(&v), Some((640, 480)));
        let mut v87 = b"GIF87a".to_vec();
        v87.extend_from_slice(&3u16.to_le_bytes());
        v87.extend_from_slice(&2u16.to_le_bytes());
        assert_eq!(parse_image_size(&v87), Some((3, 2)));
    }

    fn jpeg_with_sof(sof: u8, app_payload: usize, w: u16, h: u16) -> Vec<u8> {
        let mut v = vec![0xFF, 0xD8];
        // APP0 段（长度含自身 2 字节）
        v.extend_from_slice(&[0xFF, 0xE0]);
        v.extend_from_slice(&((app_payload + 2) as u16).to_be_bytes());
        v.extend(std::iter::repeat(0u8).take(app_payload));
        // SOF 段
        v.extend_from_slice(&[0xFF, sof]);
        v.extend_from_slice(&17u16.to_be_bytes());
        v.push(8);
        v.extend_from_slice(&h.to_be_bytes());
        v.extend_from_slice(&w.to_be_bytes());
        v
    }

    #[test]
    fn jpeg_sof0_and_progressive() {
        assert_eq!(
            parse_image_size(&jpeg_with_sof(0xC0, 14, 800, 600)),
            Some((800, 600))
        );
        assert_eq!(
            parse_image_size(&jpeg_with_sof(0xC2, 200, 1024, 768)),
            Some((1024, 768))
        );
    }

    fn exif_tiff(orientation: u16, le: bool) -> Vec<u8> {
        // TIFF 头 + IFD0 单条目（0x0112 SHORT 1）
        let mut v = Vec::new();
        let u16b = |x: u16| if le { x.to_le_bytes() } else { x.to_be_bytes() };
        let u32b = |x: u32| if le { x.to_le_bytes() } else { x.to_be_bytes() };
        v.extend_from_slice(if le { b"II" } else { b"MM" });
        v.extend_from_slice(&u16b(42));
        v.extend_from_slice(&u32b(8));
        v.extend_from_slice(&u16b(1));
        v.extend_from_slice(&u16b(0x0112));
        v.extend_from_slice(&u16b(3));
        v.extend_from_slice(&u32b(1));
        v.extend_from_slice(&u16b(orientation));
        v.extend_from_slice(&u16b(0));
        v.extend_from_slice(&u32b(0));
        v
    }

    fn jpeg_with_exif(orientation: u16, le: bool, w: u16, h: u16, exif_first: bool) -> Vec<u8> {
        let mut app1 = vec![0xFF, 0xE1];
        let mut payload = b"Exif\0\0".to_vec();
        payload.extend_from_slice(&exif_tiff(orientation, le));
        app1.extend_from_slice(&((payload.len() + 2) as u16).to_be_bytes());
        app1.extend_from_slice(&payload);
        let mut sof = vec![0xFF, 0xC0];
        sof.extend_from_slice(&17u16.to_be_bytes());
        sof.push(8);
        sof.extend_from_slice(&h.to_be_bytes());
        sof.extend_from_slice(&w.to_be_bytes());
        sof.extend_from_slice(&[0u8; 10]);
        let mut v = vec![0xFF, 0xD8];
        if exif_first {
            v.extend_from_slice(&app1);
            v.extend_from_slice(&sof);
        } else {
            v.extend_from_slice(&sof);
            v.extend_from_slice(&app1);
        }
        v.extend_from_slice(&[0xFF, 0xDA]);
        v
    }

    #[test]
    fn jpeg_exif_orientation_orients_size() {
        // 存储 1600x900 + 方向 6（转置族）→ 显示 900x1600，
        // 与浏览器 naturalWidth/Height 同值（线 Q 锁）。
        assert_eq!(
            parse_image_size(&jpeg_with_exif(6, true, 1600, 900, true)),
            Some((900, 1600))
        );
        // 大端 TIFF + EXIF 在 SOF 之后：同落定。
        assert_eq!(
            parse_image_size(&jpeg_with_exif(8, false, 1600, 900, false)),
            Some((900, 1600))
        );
        // 方向 3（180°，非转置）：尺寸恒等。
        assert_eq!(
            parse_image_size(&jpeg_with_exif(3, true, 1600, 900, true)),
            Some((1600, 900))
        );
        // 方向 1：恒等。
        assert_eq!(
            parse_image_size(&jpeg_with_exif(1, true, 800, 600, true)),
            Some((800, 600))
        );
        // 头窗方向单点（blobio 深埋 SOF 路同口径）。
        assert_eq!(
            jpeg_head_orientation(&jpeg_with_exif(6, true, 1600, 900, true)),
            Some(6)
        );
        assert_eq!(jpeg_head_orientation(&jpeg_with_sof(0xC0, 14, 800, 600)), None);
    }

    #[test]
    fn png_exif_chunk_orients_size() {
        let mut v = png_bytes(1600, 900);
        // 补 IHDR CRC 位（解析器不验 CRC，占位 4 字节）
        v.extend_from_slice(&[0, 0, 0, 0]);
        let tiff = exif_tiff(6, true);
        v.extend_from_slice(&(tiff.len() as u32).to_be_bytes());
        v.extend_from_slice(b"eXIf");
        v.extend_from_slice(&tiff);
        v.extend_from_slice(&[0, 0, 0, 0]);
        v.extend_from_slice(&0u32.to_be_bytes());
        v.extend_from_slice(b"IEND");
        assert_eq!(parse_image_size(&v), Some((900, 1600)));
        // 无 eXIf：恒等。
        assert_eq!(parse_image_size(&png_bytes(1600, 900)), Some((1600, 900)));
    }

    #[test]
    fn webp_variants() {
        // VP8X：宽高各为 LE24 的值 +1
        let mut x = Vec::new();
        x.extend_from_slice(b"RIFF");
        x.extend_from_slice(&30u32.to_le_bytes());
        x.extend_from_slice(b"WEBP");
        x.extend_from_slice(b"VP8X");
        x.extend_from_slice(&10u32.to_le_bytes());
        x.extend_from_slice(&[0, 0, 0, 0]);
        x.extend_from_slice(&[0x83, 0x03, 0x00]); // 900-1
        x.extend_from_slice(&[0x57, 0x02, 0x00]); // 600-1
        assert_eq!(parse_image_size(&x), Some((900, 600)));
        // VP8（有损）：帧标记 + 9D 01 2A + 14 位宽高
        let mut l = Vec::new();
        l.extend_from_slice(b"RIFF");
        l.extend_from_slice(&30u32.to_le_bytes());
        l.extend_from_slice(b"WEBP");
        l.extend_from_slice(b"VP8 ");
        l.extend_from_slice(&20u32.to_le_bytes());
        l.extend_from_slice(&[0, 0, 0]); // frame tag
        l.extend_from_slice(&[0x9D, 0x01, 0x2A]);
        l.extend_from_slice(&320u16.to_le_bytes());
        l.extend_from_slice(&240u16.to_le_bytes());
        assert_eq!(parse_image_size(&l), Some((320, 240)));
        // VP8L：0x2F 签名 + 打包位域
        let mut ll = Vec::new();
        ll.extend_from_slice(b"RIFF");
        ll.extend_from_slice(&25u32.to_le_bytes());
        ll.extend_from_slice(b"WEBP");
        ll.extend_from_slice(b"VP8L");
        ll.extend_from_slice(&5u32.to_le_bytes());
        ll.push(0x2F);
        let packed: u32 = (500 - 1) | ((300 - 1) << 14);
        ll.extend_from_slice(&packed.to_le_bytes());
        assert_eq!(parse_image_size(&ll), Some((500, 300)));
    }

    #[test]
    fn malformed_inputs_fail_safely() {
        assert_eq!(parse_image_size(&[]), None);
        assert_eq!(parse_image_size(&[0xFF, 0xD8]), None);
        assert_eq!(parse_image_size(b"not an image at all........"), None);
        // 截断的 PNG
        assert_eq!(parse_image_size(&png_bytes(10, 10)[..16]), None);
        // 零尺寸
        assert_eq!(parse_image_size(&png_bytes(0, 10)), None);
        assert_eq!(parse_image_size(&png_bytes(10, 0)), None);
        // JPEG 段长造假（<2）
        assert_eq!(parse_image_size(&[0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x01]), None);
        // JPEG 无 SOF 走到尽头
        assert_eq!(
            parse_image_size(&[0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x04, 0xAA, 0xBB]),
            None
        );
    }

    #[test]
    fn data_uri_png() {
        // 用已知 base64：PNG 头部（1x1 透明 PNG 的前 24+
        // 字节即可定 IHDR）——直接由 png_bytes 现场编码
        // 等价断言走解析器：这里用手工拼的最小样本。
        let raw = png_bytes(48, 32);
        let b64 = moment_core::base64::encode(&raw);
        let uri = format!("data:image/png;base64,{b64}");
        assert_eq!(parse_data_uri_size(&uri), Some((48, 32)));
        assert_eq!(parse_data_uri_size("data:image/png;base64,@@@"), None);
        assert_eq!(parse_data_uri_size("https://x/y.png"), None);
    }

    #[test]
    fn svg_sniff() {
        assert!(is_svg(b"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"8\" height=\"6\"></svg>"));
        assert!(is_svg(b"  \n<svg></svg>"));
        assert!(is_svg(b"\xEF\xBB\xBF<svg></svg>"));
        assert!(is_svg(b"<?xml version=\"1.0\"?>\n<svg></svg>"));
        assert!(is_svg(b"<svg/>"));
        assert!(!is_svg(b"<svgx></svgx>"));
        assert!(!is_svg(b"<?xml version=\"1.0\"?><html></html>"));
        assert!(!is_svg(&png_bytes(10, 10)));
        assert!(!is_svg(b""));
        assert!(!is_svg(b"<sv"));
    }

    #[test]
    fn reserve_styles() {
        assert_eq!(reserve_style(Reserve::Fill, None), "");
        assert_eq!(reserve_style(Reserve::Fill, Some((0, 5))), "");
        assert_eq!(
            reserve_style(Reserve::Fill, Some((1200, 900))),
            "aspect-ratio:1200/900;"
        );
        assert_eq!(
            reserve_style(Reserve::Natural, Some((1200, 900))),
            "width:min(1200px,100%);aspect-ratio:1200/900;"
        );
        assert_eq!(
            reserve_style(Reserve::Capped, Some((900, 2000))),
            "width:min(900px,100%,calc(668px * 900 / 2000));aspect-ratio:900/2000;"
        );
    }
}
