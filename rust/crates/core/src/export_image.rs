//! 导出图片重压缩单源（线 AS）：MD/HTML 导出
//! 资产发出单点消费——选项开时照片类（JPEG
//! 源）降采样长边 2048 + q80 重编码，截图类
//! （PNG 源）不压保小字清晰；默认关时全路逐
//! 字节不变（回归锁）。PDF 路径不经本单点
//! （终稿形态恒原图保真，面板文案明示压缩
//! 仅作用于 MD/HTML）。
//!
//! 取舍口径（AO §七量测 + 用户 21:14 目视
//! 裁定）：重压缩为导出副本有损降质，笔记
//! 原图不动；正常观看近无差、放大细看与打
//! 印吃亏，故默认关、用户主动开。EXIF 方向
//! 在重编码时烘焙进像素（解码器不认 EXIF，
//! 不烘焙则竖拍照片导出后横倒）。

/// 体积优先档目标长边（px）。
pub const EXPORT_IMAGE_MAX_EDGE: u32 = 2048;
/// 体积优先档质量。
pub const EXPORT_IMAGE_COMPACT_QUALITY: u8 = 80;
/// 高保真档质量（不缩放；合成样本集 PSNR
/// ≥40dB 区间锁，逐像素误差 <1% 量级）。
/// WebP q92 在硬纹理样本 PSNR 38.2dB 不达
/// 锁、q95 达标（线 AS 实测改判，体积约
/// 原图六成仍在「约减半」口径内）。
pub const EXPORT_IMAGE_HIGH_QUALITY_JPEG: u8 = 95;
pub const EXPORT_IMAGE_HIGH_QUALITY_WEBP: u8 = 95;

/// 图片压缩档位（面板三选一，默认关）：
/// - Off：原图导出，逐字节不变。
/// - HighFidelity：不缩放 q92，画质近原图、
///   体积约减半（默认 WebP，兼容回落 JPEG）。
/// - Compact：q80 + 长边 2048，体积最小、
///   放大细看有损（默认 JPEG）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum ExportImageTier {
    #[default]
    Off,
    HighFidelity,
    Compact,
}

impl ExportImageTier {
    pub fn as_str(self) -> &'static str {
        match self {
            ExportImageTier::Off => "off",
            ExportImageTier::HighFidelity => "high",
            ExportImageTier::Compact => "compact",
        }
    }

    pub fn from_str(s: &str) -> Self {
        match s {
            "high" => ExportImageTier::HighFidelity,
            "compact" => ExportImageTier::Compact,
            _ => ExportImageTier::Off,
        }
    }

    /// 档位默认格式：高保真默认 WebP（同质
    /// 体积更小）、体积优先默认 JPEG（兼容面
    /// 最广）；用户可在面板改选。
    pub fn default_format(self) -> ExportImageFormat {
        match self {
            ExportImageTier::HighFidelity => ExportImageFormat::Webp,
            _ => ExportImageFormat::Jpeg,
        }
    }

    pub fn quality(self) -> u8 {
        self.quality_for(ExportImageFormat::Jpeg)
    }

    pub fn quality_for(self, format: ExportImageFormat) -> u8 {
        match (self, format) {
            (ExportImageTier::HighFidelity, ExportImageFormat::Webp) => {
                EXPORT_IMAGE_HIGH_QUALITY_WEBP
            }
            (ExportImageTier::HighFidelity, ExportImageFormat::Jpeg) => {
                EXPORT_IMAGE_HIGH_QUALITY_JPEG
            }
            _ => EXPORT_IMAGE_COMPACT_QUALITY,
        }
    }
}

/// 重压缩输出格式（面板小选；WebP 体积更小
/// 但老旧 MD App 支持参差，文案明示）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum ExportImageFormat {
    #[default]
    Jpeg,
    Webp,
}

impl ExportImageFormat {
    pub fn mime(self) -> &'static str {
        match self {
            ExportImageFormat::Jpeg => "image/jpeg",
            ExportImageFormat::Webp => "image/webp",
        }
    }

    pub fn as_str(self) -> &'static str {
        match self {
            ExportImageFormat::Jpeg => "jpeg",
            ExportImageFormat::Webp => "webp",
        }
    }
}

/// 导出图片选项（双端面板同源，持久化状态
/// 由平台持有、导出时注入）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct ExportImageOptions {
    pub tier: ExportImageTier,
    pub format: ExportImageFormat,
}

impl ExportImageOptions {
    pub fn compress_enabled(self) -> bool {
        self.tier != ExportImageTier::Off
    }

    /// JSON 注入面解析（FFI/平台同形
    /// `{"tier":"off|high|compact","format":"jpeg|webp"}`）；
    /// 非法或缺省回默认关（不静默开压缩）。
    pub fn from_json(s: &str) -> Self {
        let Ok(v) = serde_json::from_str::<serde_json::Value>(s)
        else {
            return Self::default();
        };
        let tier = ExportImageTier::from_str(
            v.get("tier")
                .and_then(serde_json::Value::as_str)
                .unwrap_or("off"),
        );
        let format = match v
            .get("format")
            .and_then(serde_json::Value::as_str)
        {
            Some("webp") => ExportImageFormat::Webp,
            Some("jpeg") => ExportImageFormat::Jpeg,
            _ => tier.default_format(),
        };
        Self { tier, format }
    }

    pub fn to_json(self) -> String {
        serde_json::json!({
            "tier": self.tier.as_str(),
            "format": self.format.as_str(),
        })
        .to_string()
    }
}

/// 照片类判定单点：JPEG 源走有损重压缩；
/// PNG 源（截图类）走 WebP 无损转码（像素
/// 全等、反增保留原图）；其余形态原样发出。
fn is_jpeg_source(bytes: &[u8]) -> bool {
    bytes.starts_with(&[0xFF, 0xD8, 0xFF])
}

fn is_png_source(bytes: &[u8]) -> bool {
    bytes.starts_with(&[0x89, b'P', b'N', b'G'])
}

/// EXIF Orientation 读取（JPEG APP1 最小
/// TIFF 解析）：无 EXIF/解析失败回 1（正向）。
fn exif_orientation(bytes: &[u8]) -> u16 {
    let mut i = 2usize;
    while i + 4 <= bytes.len() {
        if bytes[i] != 0xFF {
            break;
        }
        let marker = bytes[i + 1];
        if marker == 0xDA || marker == 0xD9 {
            break;
        }
        let len =
            u16::from_be_bytes([bytes[i + 2], bytes[i + 3]]) as usize;
        if len < 2 || i + 2 + len > bytes.len() {
            break;
        }
        let seg = &bytes[i + 4..i + 2 + len];
        if marker == 0xE1 && seg.starts_with(b"Exif\0\0") {
            return parse_tiff_orientation(&seg[6..]).unwrap_or(1);
        }
        i += 2 + len;
    }
    1
}

fn parse_tiff_orientation(tiff: &[u8]) -> Option<u16> {
    let le = match tiff.get(..2)? {
        b"II" => true,
        b"MM" => false,
        _ => return None,
    };
    let u16_at = |off: usize| -> Option<u16> {
        let b = tiff.get(off..off + 2)?;
        Some(if le {
            u16::from_le_bytes([b[0], b[1]])
        } else {
            u16::from_be_bytes([b[0], b[1]])
        })
    };
    let u32_at = |off: usize| -> Option<u32> {
        let b = tiff.get(off..off + 4)?;
        Some(if le {
            u32::from_le_bytes([b[0], b[1], b[2], b[3]])
        } else {
            u32::from_be_bytes([b[0], b[1], b[2], b[3]])
        })
    };
    if u16_at(2)? != 42 {
        return None;
    }
    let ifd = u32_at(4)? as usize;
    let count = u16_at(ifd)? as usize;
    for n in 0..count {
        let e = ifd + 2 + n * 12;
        if u16_at(e)? == 0x0112 {
            // SHORT 型值在值区前两字节。
            return u16_at(e + 8);
        }
    }
    None
}

/// 按 EXIF Orientation 烘焙方向（RGB8 像素）：
/// 2 水平翻、3 旋 180、4 垂直翻、5 转置、
/// 6 顺时针 90、7 横转置、8 逆时针 90。
fn apply_orientation(
    px: &[u8],
    w: usize,
    h: usize,
    orientation: u16,
) -> (Vec<u8>, usize, usize) {
    if orientation <= 1 || orientation > 8 {
        return (px.to_vec(), w, h);
    }
    let swap = orientation >= 5;
    let (nw, nh) = if swap { (h, w) } else { (w, h) };
    let mut out = vec![0u8; nw * nh * 3];
    let src = |x: usize, y: usize| -> (usize, usize) {
        match orientation {
            2 => (w - 1 - x, y),
            3 => (w - 1 - x, h - 1 - y),
            4 => (x, h - 1 - y),
            5 => (y, x),
            6 => (y, h - 1 - x),
            7 => (w - 1 - y, h - 1 - x),
            _ => (w - 1 - y, x), // 8
        }
    };
    for y in 0..nh {
        for x in 0..nw {
            let (sx, sy) = src(x, y);
            let si = (sy * w + sx) * 3;
            let di = (y * nw + x) * 3;
            out[di..di + 3].copy_from_slice(&px[si..si + 3]);
        }
    }
    (out, nw, nh)
}

/// 双线性降采样（仅缩小）：长边压到上限、
/// 短边等比（四舍五入、至少 1）。
fn downscale_bilinear(
    px: &[u8],
    w: usize,
    h: usize,
    max_edge: u32,
) -> (Vec<u8>, usize, usize) {
    let long = w.max(h) as u32;
    if long <= max_edge {
        return (px.to_vec(), w, h);
    }
    let scale = f64::from(max_edge) / f64::from(long);
    let nw = ((w as f64 * scale).round() as usize).max(1);
    let nh = ((h as f64 * scale).round() as usize).max(1);
    let mut out = vec![0u8; nw * nh * 3];
    for y in 0..nh {
        let sy = ((y as f64 + 0.5) / scale - 0.5)
            .clamp(0.0, (h - 1) as f64);
        let y0 = sy.floor() as usize;
        let y1 = (y0 + 1).min(h - 1);
        let fy = sy - y0 as f64;
        for x in 0..nw {
            let sx = ((x as f64 + 0.5) / scale - 0.5)
                .clamp(0.0, (w - 1) as f64);
            let x0 = sx.floor() as usize;
            let x1 = (x0 + 1).min(w - 1);
            let fx = sx - x0 as f64;
            for c in 0..3 {
                let p = |xx: usize, yy: usize| {
                    f64::from(px[(yy * w + xx) * 3 + c])
                };
                let v = p(x0, y0) * (1.0 - fx) * (1.0 - fy)
                    + p(x1, y0) * fx * (1.0 - fy)
                    + p(x0, y1) * (1.0 - fx) * fy
                    + p(x1, y1) * fx * fy;
                out[(y * nw + x) * 3 + c] = v.round() as u8;
            }
        }
    }
    (out, nw, nh)
}

fn encode_jpeg(
    px: &[u8],
    w: usize,
    h: usize,
    quality: u8,
) -> Option<Vec<u8>> {
    let mut out = Vec::new();
    let enc = jpeg_encoder::Encoder::new(&mut out, quality);
    enc.encode(
        px,
        u16::try_from(w).ok()?,
        u16::try_from(h).ok()?,
        jpeg_encoder::ColorType::Rgb,
    )
    .ok()?;
    Some(out)
}

/// WebP 编码努力面随档位：高保真默认档
/// （环路滤波保 PSNR）、体积优先 2 档（约
/// 半时、体积同账——导出耗时面，线 AS 量测）。
fn encode_webp_tier(
    px: &[u8],
    w: usize,
    h: usize,
    opts: ExportImageOptions,
) -> Option<Vec<u8>> {
    let w32 = u32::try_from(w).ok()?;
    let h32 = u32::try_from(h).ok()?;
    let method = match opts.tier {
        ExportImageTier::Compact => 2,
        _ => 4,
    };
    let enc_opts = oxideav_webp::EncodeOptions::new()
        .with_quality(f32::from(opts.tier.quality_for(ExportImageFormat::Webp)))
        .with_method(method)
        .with_metadata(false, false, false);
    oxideav_webp::encode_rgb8(w32, h32, px, &enc_opts).ok()
}

/// JPEG 源重压缩（照片类）：高保真不缩放
/// q92、体积优先降采样 2048 + q80；EXIF 方
/// 向烘焙；产物不更小回 None。
fn recompress_jpeg(
    bytes: &[u8],
    opts: ExportImageOptions,
) -> Option<(Vec<u8>, &'static str)> {
    let mut dec = zune_jpeg::JpegDecoder::new(bytes);
    let options = zune_jpeg::zune_core::options::DecoderOptions::new_safe()
        .jpeg_set_out_colorspace(zune_jpeg::zune_core::colorspace::ColorSpace::RGB);
    dec.set_options(options);
    let px = dec.decode().ok()?;
    let info = dec.info()?;
    let (w, h) = (info.width as usize, info.height as usize);
    if w == 0 || h == 0 || px.len() < w * h * 3 {
        return None;
    }
    let (px, w, h) = apply_orientation(
        &px[..w * h * 3],
        w,
        h,
        exif_orientation(bytes),
    );
    let (px, w, h) = match opts.tier {
        ExportImageTier::Compact => {
            downscale_bilinear(&px, w, h, EXPORT_IMAGE_MAX_EDGE)
        }
        _ => (px, w, h),
    };
    let quality = opts.tier.quality_for(opts.format);
    let out = match opts.format {
        ExportImageFormat::Jpeg => encode_jpeg(&px, w, h, quality)?,
        ExportImageFormat::Webp => encode_webp_tier(&px, w, h, opts)?,
    };
    if out.len() >= bytes.len() {
        return None;
    }
    Some((out, opts.format.mime()))
}

/// PNG 源无损转码（截图类）：WebP 无损像素
/// 全等（小字不糊）；16 位深 PNG 跳过（8 位
/// 化即有损、保像素等价口径）；产物不更小
/// 回 None（保留原 PNG）。
fn transcode_png_lossless(
    bytes: &[u8],
) -> Option<(Vec<u8>, &'static str)> {
    let decoder = png::Decoder::new(std::io::Cursor::new(bytes));
    let mut reader = decoder.read_info().ok()?;
    if reader.info().bit_depth == png::BitDepth::Sixteen {
        return None;
    }
    let mut buf = vec![0u8; reader.output_buffer_size()?];
    let info = reader.next_frame(&mut buf).ok()?;
    let (w, h) = (info.width, info.height);
    let data = &buf[..info.buffer_size()];
    let opts = oxideav_webp::EncodeOptions::new()
        .with_lossless()
        .with_metadata(false, false, false);
    let out = match info.color_type {
        png::ColorType::Rgb => {
            oxideav_webp::encode_rgb8(w, h, data, &opts).ok()?
        }
        png::ColorType::Rgba => {
            oxideav_webp::encode_rgba8(w, h, data, &opts).ok()?
        }
        png::ColorType::Grayscale => {
            let rgb: Vec<u8> =
                data.iter().flat_map(|&g| [g, g, g]).collect();
            oxideav_webp::encode_rgb8(w, h, &rgb, &opts).ok()?
        }
        png::ColorType::GrayscaleAlpha => {
            let rgba: Vec<u8> = data
                .chunks_exact(2)
                .flat_map(|p| [p[0], p[0], p[0], p[1]])
                .collect();
            oxideav_webp::encode_rgba8(w, h, &rgba, &opts).ok()?
        }
        // 调色板型由 png 解码器展开面处理外
        // 的形态不强转（原样发出）。
        _ => return None,
    };
    if out.len() >= bytes.len() {
        return None;
    }
    Some((out, "image/webp"))
}

/// 图片字节重压缩：命中回 (新字节, MIME)，
/// 否则 None（调用方原样发出——重压缩失败
/// 不丢图、不涨体积）。JPEG 源按档位有损
/// 重编码；PNG 源 WebP 无损转码（两档同，
/// 截图保真口径不随档位降质）。
pub fn recompress_image_bytes(
    bytes: &[u8],
    opts: ExportImageOptions,
) -> Option<(Vec<u8>, &'static str)> {
    if !opts.compress_enabled() {
        return None;
    }
    if is_jpeg_source(bytes) {
        recompress_jpeg(bytes, opts)
    } else if is_png_source(bytes) {
        transcode_png_lossless(bytes)
    } else {
        None
    }
}

/// HTML 快照 data 图重压缩（Web DOM 快照导
/// 出面）：只替换 `src="data:image/…;base64,…"`
/// 属性值（附件下载 href 不动——下载语义恒
/// 原文件）；载荷按 base64 字母表极大串提取，
/// 命中换新 data URL，未命中原文保留。
pub fn recompress_html_data_images(
    html: &str,
    opts: ExportImageOptions,
) -> String {
    if !opts.compress_enabled() {
        return html.to_string();
    }
    let mut out = String::with_capacity(html.len());
    let mut rest = html;
    loop {
        let Some(pos) = rest.find("src=\"data:image/") else {
            out.push_str(rest);
            return out;
        };
        let value_start = pos + 5;
        let after = &rest[value_start..];
        let Some(comma) = after.find(',') else {
            out.push_str(rest);
            return out;
        };
        let payload_start = value_start + comma + 1;
        let payload_len = rest[payload_start..]
            .bytes()
            .take_while(|b| {
                b.is_ascii_alphanumeric()
                    || matches!(b, b'+' | b'/' | b'=')
            })
            .count();
        let payload_end = payload_start + payload_len;
        let url = &rest[value_start..payload_end];
        out.push_str(&rest[..value_start]);
        out.push_str(&recompress_data_url(url, opts));
        rest = &rest[payload_end..];
    }
}

/// data: URL 重压缩：命中回新 data URL，未命
/// 中（非 data/非 JPEG/解码失败/产物不更小）
/// 回原文逐字节不变。
pub fn recompress_data_url(
    url: &str,
    opts: ExportImageOptions,
) -> String {
    if !opts.compress_enabled() {
        return url.to_string();
    }
    let Some((_mime, bytes)) =
        crate::md_asset::decode_data_url(url)
    else {
        return url.to_string();
    };
    match recompress_image_bytes(&bytes, opts) {
        Some((out, mime)) => format!(
            "data:{mime};base64,{}",
            crate::base64::encode(&out)
        ),
        None => url.to_string(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 测试像素夹具：照片类近似（平滑渐变 +
    /// 相关纹理 + 轻噪声 + 锐边块，与父代理
    /// 4032 照片样本同构造面；逐像素白噪声非
    /// 照片面、不入保真锁样本集）。
    fn photo_pixels(w: usize, h: usize) -> Vec<u8> {
        let mut px = vec![0u8; w * h * 3];
        let mut seed = 0x1234_5678u32;
        let mut rnd = move || {
            seed = seed
                .wrapping_mul(1_664_525)
                .wrapping_add(1_013_904_223);
            ((seed >> 24) % 29) as i32 - 14
        };
        for y in 0..h {
            for x in 0..w {
                let i = (y * w + x) * 3;
                // 平滑渐变 + 软形块 + 轻噪声（与
                // 父代理 4032 照片样本同构造面）。
                let blob = if ((x / 140) + (y / 110)) % 2 == 0 {
                    22
                } else {
                    0
                };
                let n = rnd();
                let clamp = |v: i32| v.clamp(0, 255) as u8;
                px[i] = clamp(
                    120 + ((x * 100) / w.max(1)) as i32 + blob + n,
                );
                px[i + 1] = clamp(
                    90 + ((y * 80) / h.max(1)) as i32 + blob / 2 + n,
                );
                px[i + 2] = clamp(
                    160 - ((x * 90) / w.max(1)) as i32 + n,
                );
            }
        }
        px
    }

    fn jpeg_fixture(w: usize, h: usize, quality: u8) -> Vec<u8> {
        let px = photo_pixels(w, h);
        let mut out = Vec::new();
        jpeg_encoder::Encoder::new(&mut out, quality)
            .encode(
                &px,
                w as u16,
                h as u16,
                jpeg_encoder::ColorType::Rgb,
            )
            .unwrap();
        out
    }

    fn png_fixture(w: u32, h: u32) -> Vec<u8> {
        // 截图类近似：大面积纯色 + 文字状条纹
        // （无损编码友好面）。
        let mut px = vec![240u8; (w * h * 3) as usize];
        for y in 0..h as usize {
            for x in 0..w as usize {
                if y % 24 < 3 && x % 7 < 4 {
                    let i = (y * w as usize + x) * 3;
                    px[i] = 30;
                    px[i + 1] = 30;
                    px[i + 2] = 30;
                }
            }
        }
        let mut out = Vec::new();
        {
            let mut enc =
                png::Encoder::new(&mut out, w, h);
            enc.set_color(png::ColorType::Rgb);
            enc.set_depth(png::BitDepth::Eight);
            let mut writer = enc.write_header().unwrap();
            writer.write_image_data(&px).unwrap();
            writer.finish().unwrap();
        }
        out
    }

    fn decode_jpeg_rgb(bytes: &[u8]) -> (Vec<u8>, usize, usize) {
        let mut dec = zune_jpeg::JpegDecoder::new(bytes);
        let options =
            zune_jpeg::zune_core::options::DecoderOptions::new_safe()
                .jpeg_set_out_colorspace(
                    zune_jpeg::zune_core::colorspace::ColorSpace::RGB,
                );
        dec.set_options(options);
        let px = dec.decode().unwrap();
        let info = dec.info().unwrap();
        (px, info.width as usize, info.height as usize)
    }

    fn decode_webp_rgb(bytes: &[u8]) -> (Vec<u8>, usize, usize) {
        let img = oxideav_webp::decode_rgb8(bytes).unwrap();
        (img.data, img.width as usize, img.height as usize)
    }

    fn psnr_db(a: &[u8], b: &[u8]) -> f64 {
        assert_eq!(a.len(), b.len());
        let mse: f64 = a
            .iter()
            .zip(b.iter())
            .map(|(&x, &y)| {
                let d = f64::from(x) - f64::from(y);
                d * d
            })
            .sum::<f64>()
            / a.len() as f64;
        if mse == 0.0 {
            return f64::INFINITY;
        }
        10.0 * (255.0f64 * 255.0 / mse).log10()
    }

    fn dims(bytes: &[u8]) -> (usize, usize) {
        let mut dec = zune_jpeg::JpegDecoder::new(bytes);
        dec.decode_headers().unwrap();
        let info = dec.info().unwrap();
        (info.width as usize, info.height as usize)
    }

    fn opts(
        tier: ExportImageTier,
        format: ExportImageFormat,
    ) -> ExportImageOptions {
        ExportImageOptions { tier, format }
    }

    #[test]
    fn as_recompress_off_is_identity() {
        let jpg = jpeg_fixture(64, 48, 95);
        let url = format!(
            "data:image/jpeg;base64,{}",
            crate::base64::encode(&jpg)
        );
        assert_eq!(
            recompress_data_url(&url, ExportImageOptions::default()),
            url
        );
        assert!(recompress_image_bytes(
            &jpg,
            ExportImageOptions::default()
        )
        .is_none());
        let png = png_fixture(64, 48);
        assert!(recompress_image_bytes(
            &png,
            ExportImageOptions::default()
        )
        .is_none());
    }

    #[test]
    fn as_compact_shrinks_and_bounds_edge() {
        let jpg = jpeg_fixture(3000, 2000, 95);
        let (out, mime) = recompress_image_bytes(
            &jpg,
            opts(ExportImageTier::Compact, ExportImageFormat::Jpeg),
        )
        .expect("命中压缩");
        assert_eq!(mime, "image/jpeg");
        assert!(out.len() < jpg.len());
        let (w, h) = dims(&out);
        assert!(w.max(h) <= EXPORT_IMAGE_MAX_EDGE as usize);
        assert_eq!((w, h), (2048, 1365));
    }

    #[test]
    fn as_high_fidelity_no_scale_psnr_floor() {
        // 高保真档行为锁：不缩放（尺寸等价）+
        // PSNR ≥40dB 区间（逐像素误差 <1% 量
        // 级），双格式同锁。源图取相机级 q98
        // （q95 源同质重编码不更小、回落原图
        // 属既定行为，另有不涨体积锁）。
        let jpg = jpeg_fixture(1200, 900, 98);
        let (src_px, sw, sh) = decode_jpeg_rgb(&jpg);
        for format in
            [ExportImageFormat::Webp, ExportImageFormat::Jpeg]
        {
            let (out, mime) = recompress_image_bytes(
                &jpg,
                opts(ExportImageTier::HighFidelity, format),
            )
            .expect("命中压缩");
            assert_eq!(mime, format.mime());
            assert!(out.len() < jpg.len());
            let (px, w, h) = match format {
                ExportImageFormat::Jpeg => decode_jpeg_rgb(&out),
                ExportImageFormat::Webp => decode_webp_rgb(&out),
            };
            assert_eq!((w, h), (sw, sh));
            let psnr = psnr_db(&src_px, &px);
            assert!(
                psnr >= 40.0,
                "{format:?} PSNR {psnr:.1}dB < 40dB"
            );
        }
    }

    #[test]
    fn as_compact_webp_format_and_mime() {
        let jpg = jpeg_fixture(1200, 900, 95);
        let (out, mime) = recompress_image_bytes(
            &jpg,
            opts(ExportImageTier::Compact, ExportImageFormat::Webp),
        )
        .expect("命中压缩");
        assert_eq!(mime, "image/webp");
        assert!(out.len() < jpg.len());
        assert_eq!(
            crate::md_asset::sniff_image(&out),
            Some(("webp", "image/webp"))
        );
        let url = recompress_data_url(
            &format!(
                "data:image/jpeg;base64,{}",
                crate::base64::encode(&jpg)
            ),
            opts(ExportImageTier::Compact, ExportImageFormat::Webp),
        );
        assert!(url.starts_with("data:image/webp;base64,"));
    }

    #[test]
    fn as_png_screenshot_lossless_pixel_equal() {
        // 截图类行为锁：WebP 无损转码像素全等
        // （解回逐像素等价），产物更小才命中。
        let png = png_fixture(800, 600);
        let (out, mime) = recompress_image_bytes(
            &png,
            opts(ExportImageTier::HighFidelity, ExportImageFormat::Webp),
        )
        .expect("无损转码应命中（截图类友好面）");
        assert_eq!(mime, "image/webp");
        assert!(out.len() < png.len());
        let (px, w, h) = decode_webp_rgb(&out);
        assert_eq!((w, h), (800, 600));
        // 与源 PNG 解码像素逐一等价。
        let mut reader =
            png::Decoder::new(std::io::Cursor::new(&png))
                .read_info()
                .unwrap();
        let mut buf =
            vec![0u8; reader.output_buffer_size().unwrap()];
        let info = reader.next_frame(&mut buf).unwrap();
        assert_eq!(&buf[..info.buffer_size()], &px[..]);
    }

    #[test]
    fn as_png_undecodable_untouched() {
        let png = [
            0x89u8, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3,
        ];
        assert!(recompress_image_bytes(
            &png,
            opts(ExportImageTier::Compact, ExportImageFormat::Jpeg)
        )
        .is_none());
    }

    #[test]
    fn as_recompress_small_jpeg_never_grows() {
        let jpg = jpeg_fixture(32, 32, 80);
        for tier in
            [ExportImageTier::Compact, ExportImageTier::HighFidelity]
        {
            if let Some((out, _)) = recompress_image_bytes(
                &jpg,
                opts(tier, ExportImageFormat::Jpeg),
            ) {
                assert!(out.len() < jpg.len());
            }
        }
    }

    #[test]
    fn as_exif_orientation_baked() {
        let jpg = jpeg_fixture(64, 32, 95);
        let mut with_exif = Vec::new();
        with_exif.extend_from_slice(&jpg[..2]);
        let mut app1 = Vec::new();
        app1.extend_from_slice(b"Exif\0\0");
        app1.extend_from_slice(b"II");
        app1.extend_from_slice(&42u16.to_le_bytes());
        app1.extend_from_slice(&8u32.to_le_bytes());
        app1.extend_from_slice(&1u16.to_le_bytes());
        app1.extend_from_slice(&0x0112u16.to_le_bytes());
        app1.extend_from_slice(&3u16.to_le_bytes());
        app1.extend_from_slice(&1u32.to_le_bytes());
        app1.extend_from_slice(&6u16.to_le_bytes());
        app1.extend_from_slice(&[0, 0]);
        app1.extend_from_slice(&0u32.to_le_bytes());
        let seg_len = (app1.len() + 2) as u16;
        with_exif.extend_from_slice(&[0xFF, 0xE1]);
        with_exif.extend_from_slice(&seg_len.to_be_bytes());
        with_exif.extend_from_slice(&app1);
        with_exif.extend_from_slice(&jpg[2..]);
        assert_eq!(exif_orientation(&with_exif), 6);
        let (out, _) = recompress_image_bytes(
            &with_exif,
            opts(ExportImageTier::Compact, ExportImageFormat::Jpeg),
        )
        .expect("命中压缩");
        assert_eq!(dims(&out), (32, 64));
    }

    #[test]
    fn as_options_json_roundtrip_and_safe_default() {
        let o = ExportImageOptions::from_json(
            r#"{"tier":"high","format":"webp"}"#,
        );
        assert_eq!(o.tier, ExportImageTier::HighFidelity);
        assert_eq!(o.format, ExportImageFormat::Webp);
        assert_eq!(ExportImageOptions::from_json(&o.to_json()), o);
        // 格式缺省随档位默认（高保真 WebP）。
        let o2 =
            ExportImageOptions::from_json(r#"{"tier":"high"}"#);
        assert_eq!(o2.format, ExportImageFormat::Webp);
        assert_eq!(
            ExportImageOptions::from_json("not json"),
            ExportImageOptions::default()
        );
        assert_eq!(
            ExportImageOptions::from_json("{}"),
            ExportImageOptions::default()
        );
    }
}
