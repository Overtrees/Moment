//! Blob 流式读写单点（任务36 Web 附件真流式）：
//! 附件本体恒以 Blob 形态流转（File 即 Blob、IDB
//! attachments 店存 Blob 本体，浏览器落盘），JS/
//! WASM 堆只驻留有界块缓冲（CHUNK），整文件不
//! 再整读。本模块收口全部 Blob 字节面：
//!
//! · BlobReader：Blob.stream() reader 分块增量读
//!   （stream 不可用时回落 slice 分块读，同一有界
//!   口径）；浏览器给的块再按 CHUNK 切分拷贝，峰
//!   值一格块。指纹（hash_blob，core ContentHasher
//!   增量）、去重复核（blobs_equal 双流逐块比对）、
//!   导出 zip 喂入、data: URL 组装共用本读面。
//! · 头部探读（blob_range/blob_head）：图片尺寸/
//!   SVG 嗅探只读头部切片，JPEG SOF 深埋时按段
//!   跳读小切片走查，不整读。
//! · BlobSink：备份导入附件 sink——解码流逐块读
//!   入、增量合成 Blob（new Blob([prev, chunk])，
//!   前块引用移交浏览器 Blob 仓、JS 侧只留一格
//!   块），落 IDB 时即 Blob 本体。
//! · 构造面：blob_from_bytes（粘贴字节等已驻留
//!   来源包 Blob 后即弃字节）、blob_typed（带
//!   MIME 包装引用不拷贝）、object_url 直用 Blob。

use std::io::Read;
use wasm_bindgen::{JsCast, JsValue};
use wasm_bindgen_futures::JsFuture;

/// 有界块上限：一切流式读/喂的单格缓冲。256KiB
/// 对指纹/压缩喂入足够摊薄跨界开销，峰值内存与
/// 附件体积解耦。
pub(crate) const CHUNK: usize = 256 * 1024;

/// Blob 字节数（f64 精确整数域内；清单 size 登记
/// 与去重键取此值，与流读累积同源核对）。
pub(crate) fn blob_size(blob: &web_sys::Blob) -> u64 {
    blob.size() as u64
}

/// 已驻留字节 → Blob（粘贴图/小件构造）：字节经
/// Uint8Array 移交 Blob 仓后调用方即弃原件。
pub(crate) fn blob_from_bytes(bytes: &[u8], mime: &str) -> Option<web_sys::Blob> {
    let arr = js_sys::Uint8Array::from(bytes);
    let parts = js_sys::Array::new();
    parts.push(&arr);
    if mime.is_empty() {
        web_sys::Blob::new_with_u8_array_sequence(&parts).ok()
    } else {
        let opts = web_sys::BlobPropertyBag::new();
        opts.set_type(mime);
        web_sys::Blob::new_with_u8_array_sequence_and_options(&parts, &opts).ok()
    }
}

/// 带 MIME 包装：new Blob([blob], {type}) 只引用
/// 本体不拷贝字节（SVG 呈现/列表封面 typed 口径）。
pub(crate) fn blob_typed(blob: &web_sys::Blob, mime: &str) -> Option<web_sys::Blob> {
    if blob.type_() == mime {
        return Some(blob.clone());
    }
    let parts = js_sys::Array::new();
    parts.push(blob);
    let opts = web_sys::BlobPropertyBag::new();
    opts.set_type(mime);
    web_sys::Blob::new_with_blob_sequence_and_options(&parts.into(), &opts).ok()
}

/// Blob 本体直出对象 URL（呈现面零字节拷贝）。
pub(crate) fn object_url(blob: &web_sys::Blob) -> Option<String> {
    web_sys::Url::create_object_url_with_blob(blob).ok()
}

/// 带 MIME 的对象 URL（typed 包装后直出）。
pub(crate) fn object_url_typed(blob: &web_sys::Blob, mime: &str) -> Option<String> {
    object_url(&blob_typed(blob, mime)?)
}

/// 区间切片读（头部探读）：只物化 [start, end)
/// 一格，越界钳到本体长。
pub(crate) async fn blob_range(
    blob: &web_sys::Blob,
    start: u64,
    end: u64,
) -> Result<Vec<u8>, JsValue> {
    let size = blob_size(blob);
    let start = start.min(size);
    let end = end.min(size).max(start);
    if start == end {
        return Ok(Vec::new());
    }
    let part = blob.slice_with_f64_and_f64(start as f64, end as f64)?;
    let buf = JsFuture::from(part.array_buffer()).await?;
    Ok(js_sys::Uint8Array::new(&buf).to_vec())
}

/// 头部 n 字节（图片尺寸/SVG 嗅探入参）。
pub(crate) async fn blob_head(
    blob: &web_sys::Blob,
    n: usize,
) -> Result<Vec<u8>, JsValue> {
    blob_range(blob, 0, n as u64).await
}

/// 图片自然尺寸（Blob 形）：头部切片走 imgsize
/// 解析器；JPEG SOF 不在头窗内时按段头小切片跳
/// 读走查（段长跳过、只读段头与 SOF 字段），全
/// 程有界。解析失败回 None（呈现面无预留回退，
/// 与字节形口径同）。
pub(crate) async fn image_size_blob(blob: &web_sys::Blob) -> Option<(u32, u32)> {
    let head = blob_head(blob, 64 * 1024).await.ok()?;
    if let Some(sz) = crate::imgsize::parse_image_size(&head) {
        return Some(sz);
    }
    // JPEG 深埋 SOF：头窗未中且确为 JPEG 时段走查。
    if head.len() < 2 || head[0] != 0xFF || head[1] != 0xD8 {
        return None;
    }
    let size = blob_size(blob);
    let mut i: u64 = 2;
    // 段数上限防坏形死循环（真实 JPEG 段数远小于此）。
    for _ in 0..4096 {
        let seg = blob_range(blob, i, i + 4).await.ok()?;
        if seg.len() < 2 || seg[0] != 0xFF {
            return None;
        }
        let mut j = 1usize;
        while seg.get(j) == Some(&0xFF) {
            j += 1;
            if j >= seg.len() {
                // 填充 FF 跨窗：推进一格重读。
                i += 1;
                break;
            }
        }
        if j >= seg.len() {
            continue;
        }
        let marker = seg[j];
        let after_marker = i + (j as u64) + 1;
        if marker == 0xD8 || marker == 0xD9 || marker == 0x01
            || (0xD0..=0xD7).contains(&marker)
        {
            i = after_marker;
            if i >= size {
                return None;
            }
            continue;
        }
        let len_bytes = blob_range(blob, after_marker, after_marker + 2)
            .await
            .ok()?;
        if len_bytes.len() < 2 {
            return None;
        }
        let seg_len =
            u16::from_be_bytes([len_bytes[0], len_bytes[1]]) as u64;
        if seg_len < 2 {
            return None;
        }
        if matches!(
            marker,
            0xC0 | 0xC1 | 0xC2 | 0xC3 | 0xC5 | 0xC6 | 0xC7 | 0xC9
                | 0xCA | 0xCB | 0xCD | 0xCE | 0xCF
        ) {
            let sof = blob_range(blob, after_marker + 2, after_marker + 7)
                .await
                .ok()?;
            if sof.len() < 5 {
                return None;
            }
            let h = u16::from_be_bytes([sof[1], sof[2]]) as u32;
            let w = u16::from_be_bytes([sof[3], sof[4]]) as u32;
            // SOF 为存储尺寸：EXIF 方向在头窗 APP1
            // 内（恒在文件头段），以头窗定向与整头
            // 解析同口径（线 Q：定向后尺寸单源）。
            let oriented = match crate::imgsize::jpeg_head_orientation(&head) {
                Some(5..=8) => (h, w),
                _ => (w, h),
            };
            return (w > 0 && h > 0).then_some(oriented);
        }
        i = after_marker + seg_len;
        if i >= size {
            return None;
        }
    }
    None
}

/// Blob 分块读器：stream() reader 优先（浏览器
/// 落盘流式），不可用回落 slice 分块（旧 Safari
/// 等）。next() 每格 ≤CHUNK 字节，读尽回 None；
/// 读错回 Err（调用方按读失败面投递，不半截当
/// 成功）。
pub(crate) struct BlobReader {
    blob: web_sys::Blob,
    reader: Option<web_sys::ReadableStreamDefaultReader>,
    /// stream 给的待切块（Uint8Array 视图 + 已切
    /// 偏移，切分拷贝有界）。
    pending: Option<js_sys::Uint8Array>,
    pending_off: u32,
    /// slice 回落游标。
    cursor: u64,
    done: bool,
}

impl BlobReader {
    pub(crate) fn new(blob: &web_sys::Blob) -> Self {
        // stream() 在无此 API 的环境会抛/缺失：以
        // Reflect 探活，缺失即 slice 回落并记决策行。
        let has_stream = js_sys::Reflect::get(
            blob.as_ref(),
            &JsValue::from_str("stream"),
        )
        .map(|v| v.is_function())
        .unwrap_or(false);
        let reader = if has_stream {
            blob.stream()
                .get_reader()
                .dyn_into::<web_sys::ReadableStreamDefaultReader>()
                .ok()
        } else {
            None
        };
        if reader.is_none() {
            crate::diag::log_once(
                "blob-stream-fallback",
                "ATTACH",
                "blob stream unavailable, slice-chunk read fallback src=blobio",
            );
        }
        Self {
            blob: blob.clone(),
            reader,
            pending: None,
            pending_off: 0,
            cursor: 0,
            done: false,
        }
    }

    pub(crate) async fn next(&mut self) -> Result<Option<Vec<u8>>, JsValue> {
        loop {
            if let Some(arr) = &self.pending {
                let len = arr.length();
                if self.pending_off < len {
                    let take = (len - self.pending_off).min(CHUNK as u32);
                    let view =
                        arr.subarray(self.pending_off, self.pending_off + take);
                    let out = view.to_vec();
                    self.pending_off += take;
                    if self.pending_off >= len {
                        self.pending = None;
                        self.pending_off = 0;
                    }
                    return Ok(Some(out));
                }
                self.pending = None;
                self.pending_off = 0;
            }
            if self.done {
                return Ok(None);
            }
            match &self.reader {
                Some(reader) => {
                    let res = JsFuture::from(reader.read()).await?;
                    let done = js_sys::Reflect::get(
                        &res,
                        &JsValue::from_str("done"),
                    )
                    .ok()
                    .and_then(|v| v.as_bool())
                    .unwrap_or(true);
                    if done {
                        self.done = true;
                        return Ok(None);
                    }
                    let value = js_sys::Reflect::get(
                        &res,
                        &JsValue::from_str("value"),
                    )?;
                    let arr: js_sys::Uint8Array = value.unchecked_into();
                    if arr.length() == 0 {
                        continue;
                    }
                    self.pending = Some(arr);
                    self.pending_off = 0;
                }
                None => {
                    let size = blob_size(&self.blob);
                    if self.cursor >= size {
                        self.done = true;
                        return Ok(None);
                    }
                    let end = (self.cursor + CHUNK as u64).min(size);
                    let out = blob_range(&self.blob, self.cursor, end).await?;
                    self.cursor = end;
                    if out.is_empty() {
                        self.done = true;
                        return Ok(None);
                    }
                    return Ok(Some(out));
                }
            }
        }
    }
}

/// 流式指纹：逐块喂 core ContentHasher，交回
/// (hash 十六进制, 实际读出字节数)。读错整笔
/// Err，不产半截指纹。
pub(crate) async fn hash_blob(
    blob: &web_sys::Blob,
) -> Result<(String, u64), JsValue> {
    let mut hasher = moment_core::attach::ContentHasher::new();
    let mut reader = BlobReader::new(blob);
    while let Some(chunk) = reader.next().await? {
        hasher.update(&chunk);
    }
    Ok((hasher.finish_hex(), hasher.size()))
}

/// 流式指纹 u64 形（对账附件集指纹消费）。
pub(crate) async fn hash_blob_u64(blob: &web_sys::Blob) -> Option<u64> {
    let mut hasher = moment_core::attach::ContentHasher::new();
    let mut reader = BlobReader::new(blob);
    loop {
        match reader.next().await {
            Ok(Some(chunk)) => hasher.update(&chunk),
            Ok(None) => return Some(hasher.finish_u64()),
            Err(_) => return None,
        }
    }
}

/// 双流逐块全等复核（去重）：长度先判（异长不
/// 读），同长双读器对齐块界逐字节比，任一读错
/// 回 Err（调用方按不等/读失败分流）。峰值两格
/// 块缓冲。
pub(crate) async fn blobs_equal(
    a: &web_sys::Blob,
    b: &web_sys::Blob,
) -> Result<bool, JsValue> {
    if blob_size(a) != blob_size(b) {
        return Ok(false);
    }
    let mut ra = BlobReader::new(a);
    let mut rb = BlobReader::new(b);
    let mut buf_a: Vec<u8> = Vec::new();
    let mut buf_b: Vec<u8> = Vec::new();
    let mut off_a = 0usize;
    let mut off_b = 0usize;
    loop {
        if off_a >= buf_a.len() {
            match ra.next().await? {
                Some(c) => {
                    buf_a = c;
                    off_a = 0;
                }
                None => {
                    // a 读尽：b 须同步读尽才全等（长度
                    // 已同判，此为流长漂移兜底）。
                    if off_b < buf_b.len() {
                        return Ok(false);
                    }
                    return Ok(rb.next().await?.is_none());
                }
            }
        }
        if off_b >= buf_b.len() {
            match rb.next().await? {
                Some(c) => {
                    buf_b = c;
                    off_b = 0;
                }
                None => return Ok(false),
            }
        }
        let take = (buf_a.len() - off_a).min(buf_b.len() - off_b);
        if buf_a[off_a..off_a + take] != buf_b[off_b..off_b + take] {
            return Ok(false);
        }
        off_a += take;
        off_b += take;
    }
}

/// 备份导入附件 sink（core AttachmentSink 的 Web
/// 落点）：解码流逐块（CHUNK）读入、增量合成
/// Blob——new Blob([prev, chunk]) 把已合成部分
/// 以引用移交浏览器 Blob 仓，JS 堆只驻留当前
/// 块；交回的 Blob 直接落 IDB attachments 店。
/// 合成失败（构造抛错）以 io::Error 上抛，整包
/// 解析失败、现库未动（落库在解析全过之后）。
#[derive(Default)]
pub(crate) struct BlobSink;

impl moment_core::AttachmentSink for BlobSink {
    type Output = web_sys::Blob;

    fn store(
        &mut self,
        _id: &str,
        reader: &mut dyn Read,
    ) -> moment_core::BackupZipResult<web_sys::Blob> {
        let mut blob: Option<web_sys::Blob> = None;
        let mut buf = vec![0u8; CHUNK];
        loop {
            let n = reader.read(&mut buf)?;
            if n == 0 {
                break;
            }
            let arr = js_sys::Uint8Array::from(&buf[..n]);
            let parts = js_sys::Array::new();
            if let Some(prev) = &blob {
                parts.push(prev);
            }
            parts.push(&arr);
            blob = Some(
                web_sys::Blob::new_with_blob_sequence(&parts.into()).map_err(
                    |e| {
                        std::io::Error::new(
                            std::io::ErrorKind::Other,
                            format!("blob compose failed: {e:?}"),
                        )
                    },
                )?,
            );
        }
        match blob {
            Some(b) => Ok(b),
            None => web_sys::Blob::new().map_err(|e| {
                moment_core::BackupZipError::Io(std::io::Error::new(
                    std::io::ErrorKind::Other,
                    format!("blob compose failed: {e:?}"),
                ))
            }),
        }
    }
}
