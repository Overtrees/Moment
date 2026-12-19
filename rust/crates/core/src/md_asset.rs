//! MD 资产包导入解析与转换（线 AM）：把资产包 zip /
//! 散 `.md`+图片文件解析为导入计划（文档节点树 +
//! 去重资产表），平台逐资产入店后以
//! `rewrite_md_import_file_ids` 把临时 fileId 改写
//! 为真实 fid。导出侧资产收集与 data URL 严格解码
//! 同居本模块（export_md 共用嗅探/解码单源）。

use std::collections::{HashMap, HashSet};
use std::io::{Cursor, Read};

use crate::inline_atom::{
    is_literal_atom_type, make_callout_atom, make_code_atom,
    make_divider_atom, make_gallery_atom, make_image_atom,
    make_list_atom, make_list_item,
    make_math_block_atom, make_quote_atom, make_todo_atom,
};
use crate::inline_html::safe_image_url;
use crate::md::{parse_md_document, FnItem, InlineSeg, MdBlock, MdItem};
use crate::model::{GalleryEntry, Node};

/// 导入输入文件（平台读入字节后注入；path 为
/// 相对路径，散文件可只给 basename）。
#[derive(Debug, Clone)]
pub struct MdImportFile {
    pub path: String,
    pub bytes: Vec<u8>,
}

/// 导入资产（按字节全局去重）：temp_id 为文档内
/// 临时 fileId，平台入店后改写为真实 fid。
#[derive(Debug, Clone)]
pub struct MdImportAsset {
    pub temp_id: String,
    pub source_path: String,
    pub name: String,
    pub mime: String,
    pub bytes: Vec<u8>,
}

/// 导入文档（标题 + 节点树；image_count 为去重后
/// 图片引用数，missing_count 为缺失引用次数）。
#[derive(Debug, Clone)]
pub struct MdImportDocument {
    pub title: String,
    pub source_name: String,
    pub doc: Vec<Node>,
    pub image_count: usize,
    pub missing_count: usize,
}

/// 导入计划：确认面计数与落库输入同源。
#[derive(Debug, Clone, Default)]
pub struct MdImportPlan {
    pub documents: Vec<MdImportDocument>,
    pub assets: Vec<MdImportAsset>,
    pub missing_refs: Vec<String>,
    pub warnings: Vec<String>,
}

/// 图片魔数嗅探：回 (扩展名, MIME)。
pub(crate) fn sniff_image(bytes: &[u8]) -> Option<(&'static str, &'static str)> {
    if bytes.starts_with(&[0x89, b'P', b'N', b'G']) {
        return Some(("png", "image/png"));
    }
    if bytes.starts_with(&[0xFF, 0xD8, 0xFF]) {
        return Some(("jpg", "image/jpeg"));
    }
    if bytes.starts_with(b"GIF8") {
        return Some(("gif", "image/gif"));
    }
    if bytes.len() >= 12 && &bytes[..4] == b"RIFF" && &bytes[8..12] == b"WEBP" {
        return Some(("webp", "image/webp"));
    }
    if bytes.starts_with(b"BM") {
        return Some(("bmp", "image/bmp"));
    }
    if bytes.len() >= 12 && &bytes[4..8] == b"ftyp" {
        let brand = &bytes[8..12];
        if brand == b"avif" || brand == b"avis" {
            return Some(("avif", "image/avif"));
        }
        if matches!(brand, b"heic" | b"heix" | b"hevc" | b"mif1" | b"mif2") {
            return Some(("heic", "image/heic"));
        }
    }
    if bytes.starts_with(&[0x49, 0x49, 0x2A, 0x00])
        || bytes.starts_with(&[0x4D, 0x4D, 0x00, 0x2A])
    {
        return Some(("tif", "image/tiff"));
    }
    if bytes.starts_with(&[0x00, 0x00, 0x01, 0x00]) {
        return Some(("ico", "image/x-icon"));
    }
    let head: String = bytes
        .iter()
        .take(1024)
        .map(|b| *b as char)
        .collect::<String>()
        .to_ascii_lowercase();
    let head = head.trim_start_matches('\u{feff}').trim_start();
    if head.starts_with("<svg") || (head.starts_with("<?xml") && head.contains("<svg")) {
        return Some(("svg", "image/svg+xml"));
    }
    None
}

/// MIME → 资产扩展名（嗅探未中时）。
pub(crate) fn ext_for_mime(mime: &str) -> Option<&'static str> {
    let m = mime
        .split(';')
        .next()
        .unwrap_or("")
        .trim()
        .to_ascii_lowercase();
    Some(match m.as_str() {
        "image/png" => "png",
        "image/jpeg" | "image/jpg" => "jpg",
        "image/gif" => "gif",
        "image/webp" => "webp",
        "image/bmp" | "image/x-ms-bmp" => "bmp",
        "image/avif" => "avif",
        "image/heic" => "heic",
        "image/heif" => "heif",
        "image/tiff" => "tif",
        "image/svg+xml" => "svg",
        "image/x-icon" | "image/vnd.microsoft.icon" => "ico",
        _ => return None,
    })
}

/// 扩展名 → MIME（导入资产登记用）。
pub(crate) fn mime_for_ext(ext: &str) -> &'static str {
    match ext.to_ascii_lowercase().as_str() {
        "png" => "image/png",
        "jpg" | "jpeg" => "image/jpeg",
        "gif" => "image/gif",
        "webp" => "image/webp",
        "bmp" => "image/bmp",
        "avif" => "image/avif",
        "heic" => "image/heic",
        "heif" => "image/heif",
        "tif" | "tiff" => "image/tiff",
        "svg" => "image/svg+xml",
        "ico" => "image/x-icon",
        _ => "application/octet-stream",
    }
}

fn is_image_ext(ext: &str) -> bool {
    matches!(
        ext.to_ascii_lowercase().as_str(),
        "png" | "jpg" | "jpeg" | "gif" | "webp" | "bmp" | "avif" | "heic"
            | "heif" | "tif" | "tiff" | "svg" | "ico"
    )
}

/// 文件名扩展名（小写、去点）。
pub(crate) fn file_ext(name: &str) -> String {
    name.rsplit('.')
        .next()
        .filter(|e| !e.is_empty() && e.len() < name.len())
        .unwrap_or("")
        .to_ascii_lowercase()
}

/// 严格 base64 解码：字母表与填充全校验，尾部
/// 无填充 2/3 字符形接受；坏串回 None（资产
/// 落盘不走宽容解码）。
fn decode_base64_strict(payload: &str) -> Option<Vec<u8>> {
    let clean: Vec<u8> = payload
        .bytes()
        .filter(|b| !b.is_ascii_whitespace())
        .collect();
    if clean.is_empty() {
        return None;
    }
    let pad = clean.iter().rev().take_while(|b| **b == b'=').count();
    if pad > 2 {
        return None;
    }
    let body = &clean[..clean.len() - pad];
    if body.iter().any(|b| {
        !(b.is_ascii_alphanumeric() || *b == b'+' || *b == b'/')
    }) {
        return None;
    }
    if pad > 0 && clean.len() % 4 != 0 {
        return None;
    }
    if body.len() % 4 == 1 {
        return None;
    }
    let val = |b: u8| -> u32 {
        match b {
            b'A'..=b'Z' => (b - b'A') as u32,
            b'a'..=b'z' => (b - b'a' + 26) as u32,
            b'0'..=b'9' => (b - b'0' + 52) as u32,
            b'+' => 62,
            _ => 63,
        }
    };
    let mut out = Vec::with_capacity(body.len() * 3 / 4 + 3);
    let mut chunks = body.chunks_exact(4);
    for c in &mut chunks {
        let n = (val(c[0]) << 18) | (val(c[1]) << 12) | (val(c[2]) << 6) | val(c[3]);
        out.push((n >> 16) as u8);
        out.push((n >> 8) as u8);
        out.push(n as u8);
    }
    let rem = chunks.remainder();
    if rem.len() == 2 {
        let n = (val(rem[0]) << 18) | (val(rem[1]) << 12);
        out.push((n >> 16) as u8);
    } else if rem.len() == 3 {
        let n = (val(rem[0]) << 18) | (val(rem[1]) << 12) | (val(rem[2]) << 6);
        out.push((n >> 16) as u8);
        out.push((n >> 8) as u8);
    }
    if out.is_empty() {
        return None;
    }
    Some(out)
}

fn percent_decode_bytes(s: &str) -> Vec<u8> {
    let bytes = s.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    let hex = |b: u8| -> Option<u8> {
        match b {
            b'0'..=b'9' => Some(b - b'0'),
            b'a'..=b'f' => Some(b - b'a' + 10),
            b'A'..=b'F' => Some(b - b'A' + 10),
            _ => None,
        }
    };
    while i < bytes.len() {
        if bytes[i] == b'%' && i + 2 < bytes.len() {
            if let (Some(h), Some(l)) = (hex(bytes[i + 1]), hex(bytes[i + 2])) {
                out.push((h << 4) | l);
                i += 3;
                continue;
            }
        }
        out.push(bytes[i]);
        i += 1;
    }
    out
}

/// data URL 严格解码：回 (MIME, 字节)。支持
/// `;base64` 与百分号编码两形；MIME 缺省按
/// 嗅探、再缺省 text/plain（调用方判图）。
pub(crate) fn decode_data_url(url: &str) -> Option<(String, Vec<u8>)> {
    let rest = url
        .get(..5)
        .filter(|p| p.eq_ignore_ascii_case("data:"))
        .map(|_| &url[5..])?;
    let (head, payload) = rest.split_once(',')?;
    let is_b64 = head
        .rsplit(';')
        .next()
        .is_some_and(|p| p.eq_ignore_ascii_case("base64"));
    let mime = head
        .split(';')
        .next()
        .map(|m| m.trim().to_ascii_lowercase())
        .filter(|m| !m.is_empty());
    let bytes = if is_b64 {
        decode_base64_strict(payload)?
    } else {
        let b = percent_decode_bytes(payload);
        if b.is_empty() {
            return None;
        }
        b
    };
    let mime = mime
        .or_else(|| sniff_image(&bytes).map(|(_, m)| m.to_string()))
        .unwrap_or_else(|| "text/plain".to_string());
    Some((mime, bytes))
}

/// 相对路径归一：`.`/`..` 折叠，越根回 None。
fn normalize_rel_path(path: &str) -> Option<String> {
    let mut parts: Vec<&str> = Vec::new();
    for seg in path.split('/') {
        match seg {
            "" | "." => {}
            ".." => {
                parts.pop()?;
            }
            s => parts.push(s),
        }
    }
    Some(parts.join("/"))
}

fn path_dir(path: &str) -> String {
    match path.rfind('/') {
        Some(i) => path[..i].to_string(),
        None => String::new(),
    }
}

fn path_base(path: &str) -> &str {
    match path.rfind('/') {
        Some(i) => &path[i + 1..],
        None => path,
    }
}

fn file_stem(name: &str) -> String {
    let base = path_base(name);
    match base.rfind('.') {
        Some(i) if i > 0 => base[..i].to_string(),
        _ => base.to_string(),
    }
}

/// 文件名形判定（alt 优先作资产显示名时用）：
/// 含扩展名且无空白。
fn looks_like_filename(s: &str) -> bool {
    let s = s.trim();
    if s.is_empty() || s.chars().any(|c| c.is_whitespace()) {
        return false;
    }
    let ext = file_ext(s);
    (2..=5).contains(&ext.len()) && ext.chars().all(|c| c.is_ascii_alphanumeric())
}

struct AssetEntry {
    path: String,
    bytes: Vec<u8>,
}

struct AssetTable {
    entries: Vec<AssetEntry>,
}

impl AssetTable {
    fn lookup(&self, normalized: &str) -> Option<&AssetEntry> {
        if let Some(e) = self.entries.iter().find(|e| e.path == normalized) {
            return Some(e);
        }
        let lower = normalized.to_ascii_lowercase();
        let mut ci: Vec<&AssetEntry> = self
            .entries
            .iter()
            .filter(|e| e.path.to_ascii_lowercase() == lower)
            .collect();
        if ci.len() == 1 {
            return ci.pop();
        }
        let base = path_base(normalized).to_ascii_lowercase();
        let mut by_base: Vec<&AssetEntry> = self
            .entries
            .iter()
            .filter(|e| path_base(&e.path).to_ascii_lowercase() == base)
            .collect();
        if by_base.len() == 1 {
            return by_base.pop();
        }
        None
    }
}

#[derive(Default)]
struct Registry {
    assets: Vec<MdImportAsset>,
    by_bytes: HashMap<Vec<u8>, usize>,
}

impl Registry {
    fn intern(
        &mut self,
        bytes: Vec<u8>,
        source_path: &str,
        name_hint: Option<&str>,
        mime_hint: Option<&str>,
    ) -> String {
        if let Some(&idx) = self.by_bytes.get(&bytes) {
            let asset = &mut self.assets[idx];
            if let Some(hint) = name_hint {
                if looks_like_filename(hint)
                    && !looks_like_filename(&asset.name)
                {
                    asset.name = hint.trim().to_string();
                }
            }
            return asset.temp_id.clone();
        }
        let (sniff_ext, sniff_mime) = sniff_image(&bytes)
            .map(|(e, m)| (Some(e), Some(m)))
            .unwrap_or((None, None));
        let mime = sniff_mime
            .map(str::to_string)
            .or_else(|| {
                mime_hint
                    .map(|m| m.split(';').next().unwrap_or("").trim().to_ascii_lowercase())
                    .filter(|m| m.starts_with("image/"))
            })
            .unwrap_or_else(|| {
                mime_for_ext(&file_ext(source_path)).to_string()
            });
        let ext = sniff_ext
            .map(str::to_string)
            .or_else(|| ext_for_mime(&mime).map(str::to_string))
            .unwrap_or_else(|| {
                let e = file_ext(source_path);
                if e.is_empty() {
                    "bin".to_string()
                } else {
                    e
                }
            });
        let name = match name_hint {
            Some(h) if looks_like_filename(h) => h.trim().to_string(),
            _ => {
                let base = path_base(source_path);
                if looks_like_filename(base) {
                    base.to_string()
                } else if let Some(h) = name_hint.filter(|h| !h.trim().is_empty()) {
                    format!("{}.{}", h.trim(), ext)
                } else {
                    format!("image.{}", ext)
                }
            }
        };
        let temp_id = format!("mdasset-asset-{}", self.assets.len() + 1);
        self.by_bytes.insert(bytes.clone(), self.assets.len());
        self.assets.push(MdImportAsset {
            temp_id: temp_id.clone(),
            source_path: source_path.to_string(),
            name,
            mime,
            bytes,
        });
        temp_id
    }
}

enum ResolvedImage {
    Asset(String),
    Url(String),
    Missing,
}

struct Resolver<'a> {
    table: &'a AssetTable,
    doc_dir: String,
    registry: &'a mut Registry,
    missing_refs: &'a mut Vec<String>,
    warnings: &'a mut Vec<String>,
    image_keys: HashSet<String>,
    missing_count: usize,
}

impl Resolver<'_> {
    fn mark_missing(&mut self, src: &str, why: &str) -> ResolvedImage {
        self.missing_count += 1;
        let key = src.trim().to_string();
        if !key.is_empty() && !self.missing_refs.contains(&key) {
            self.missing_refs.push(key);
        }
        self.warnings
            .push(format!("image unresolved ({why}): {src}"));
        ResolvedImage::Missing
    }

    fn resolve(&mut self, src: &str, alt: &str) -> ResolvedImage {
        let raw = src.trim();
        let raw = raw
            .strip_prefix('<')
            .and_then(|s| s.strip_suffix('>'))
            .unwrap_or(raw);
        if raw.is_empty() {
            return self.mark_missing(src, "empty src");
        }
        if raw
            .get(..5)
            .is_some_and(|p| p.eq_ignore_ascii_case("data:"))
        {
            return match decode_data_url(raw) {
                Some((mime, bytes)) => {
                    if sniff_image(&bytes).is_none()
                        && !mime.starts_with("image/")
                    {
                        return self.mark_missing(src, "data url is not an image");
                    }
                    let temp = self.registry.intern(
                        bytes,
                        "data:",
                        Some(alt),
                        Some(&mime),
                    );
                    self.image_keys.insert(temp.clone());
                    ResolvedImage::Asset(temp)
                }
                None => self.mark_missing(src, "invalid data url"),
            };
        }
        if let Some(colon) = raw.find(':') {
            let scheme = &raw[..colon];
            if !scheme.is_empty()
                && scheme
                    .chars()
                    .all(|c| c.is_ascii_alphanumeric() || matches!(c, '+' | '-' | '.'))
                && scheme.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
            {
                let safe = safe_image_url(raw);
                if !safe.is_empty() {
                    self.image_keys.insert(safe.clone());
                    return ResolvedImage::Url(safe);
                }
                return self.mark_missing(src, "unsupported scheme");
            }
        }
        let decoded = String::from_utf8_lossy(&percent_decode_bytes(raw))
            .to_string();
        let joined = if let Some(stripped) = decoded.strip_prefix('/') {
            stripped.to_string()
        } else if self.doc_dir.is_empty() {
            decoded.clone()
        } else {
            format!("{}/{}", self.doc_dir, decoded)
        };
        let Some(normalized) = normalize_rel_path(&joined) else {
            return self.mark_missing(src, "path escapes package root");
        };
        let Some(entry) = self.table.lookup(&normalized) else {
            return self.mark_missing(src, "asset not found");
        };
        let entry_path = entry.path.clone();
        let entry_bytes = entry.bytes.clone();
        if sniff_image(&entry_bytes).is_none()
            && !is_image_ext(&file_ext(&entry_path))
        {
            return self.mark_missing(src, "asset is not an image");
        }
        let hint = if looks_like_filename(alt) {
            Some(alt)
        } else {
            None
        };
        let temp = self.registry.intern(
            entry_bytes,
            &entry_path,
            hint,
            None,
        );
        self.image_keys.insert(temp.clone());
        ResolvedImage::Asset(temp)
    }
}

#[derive(Default, Clone, Copy)]
struct Marks {
    bold: bool,
    italic: bool,
    underline: bool,
    strikethrough: bool,
    code: bool,
    highlight: bool,
}

fn text_node(t: String, marks: &Marks) -> Node {
    Node {
        text: Some(t),
        bold: marks.bold.then_some(true),
        italic: marks.italic.then_some(true),
        underline: marks.underline.then_some(true),
        strikethrough: marks.strikethrough.then_some(true),
        code: marks.code.then_some(true),
        highlight: marks.highlight.then_some(true),
        ..Default::default()
    }
}

fn segs_plain(segs: &[InlineSeg]) -> String {
    let mut out = String::new();
    for seg in segs {
        match seg {
            InlineSeg::Text(t)
            | InlineSeg::Code(t)
            | InlineSeg::Del(t)
            | InlineSeg::Highlight(t) => out.push_str(t),
            InlineSeg::Sup(t) | InlineSeg::Sub(t) => out.push_str(t),
            InlineSeg::Strong(c)
            | InlineSeg::Em(c)
            | InlineSeg::Underline(c) => out.push_str(&segs_plain(c)),
            InlineSeg::Link { children, .. } => {
                out.push_str(&segs_plain(children))
            }
            InlineSeg::Image { alt, .. } => out.push_str(alt),
            InlineSeg::Wiki { target, label } => {
                out.push_str(if label.is_empty() { target } else { label })
            }
            InlineSeg::FootRef { id, .. } => {
                out.push_str(&format!("[^{id}]"))
            }
            InlineSeg::Math { tex, .. } => out.push_str(tex),
            InlineSeg::Break => out.push('\n'),
            InlineSeg::Atom { children, .. } => {
                out.push_str(&segs_plain(children))
            }
        }
    }
    out
}

struct Conv<'a> {
    resolver: Resolver<'a>,
    next_id: usize,
}

impl Conv<'_> {
    fn nid(&mut self) -> String {
        self.next_id += 1;
        format!("b-md-{}", self.next_id)
    }

    fn image_node(&mut self, src: &str, alt: &str) -> Node {
        match self.resolver.resolve(src, alt) {
            ResolvedImage::Asset(temp) => {
                let mut node =
                    make_image_atom(None, Some(temp), None);
                if !alt.trim().is_empty() && !looks_like_filename(alt) {
                    node.caption = Some(alt.to_string());
                }
                node
            }
            ResolvedImage::Url(url) => {
                let mut node = make_image_atom(None, None, Some(url));
                if !alt.trim().is_empty() {
                    node.caption = Some(alt.to_string());
                }
                node
            }
            ResolvedImage::Missing => text_node(
                format!("![{alt}]({src})"),
                &Marks::default(),
            ),
        }
    }

    fn segs_to_nodes(&mut self, segs: &[InlineSeg], marks: &Marks) -> Vec<Node> {
        let mut out = Vec::new();
        for seg in segs {
            match seg {
                InlineSeg::Text(t) => {
                    if !t.is_empty() {
                        out.push(text_node(t.clone(), marks));
                    }
                }
                InlineSeg::Code(t) => {
                    let mut m = *marks;
                    m.code = true;
                    out.push(text_node(t.clone(), &m));
                }
                InlineSeg::Strong(c) => {
                    let mut m = *marks;
                    m.bold = true;
                    out.extend(self.segs_to_nodes(c, &m));
                }
                InlineSeg::Em(c) => {
                    let mut m = *marks;
                    m.italic = true;
                    out.extend(self.segs_to_nodes(c, &m));
                }
                InlineSeg::Underline(c) => {
                    let mut m = *marks;
                    m.underline = true;
                    out.extend(self.segs_to_nodes(c, &m));
                }
                InlineSeg::Del(t) => {
                    let mut m = *marks;
                    m.strikethrough = true;
                    out.push(text_node(t.clone(), &m));
                }
                InlineSeg::Highlight(t) => {
                    let mut m = *marks;
                    m.highlight = true;
                    out.push(text_node(t.clone(), &m));
                }
                InlineSeg::Sup(t) => {
                    out.push(text_node(format!("^({t})^"), marks));
                }
                InlineSeg::Sub(t) => {
                    out.push(text_node(format!("~({t})~"), marks));
                }
                InlineSeg::Link { href, children } => {
                    let kids = self.segs_to_nodes(children, marks);
                    out.push(Node {
                        node_type: Some("link".into()),
                        url: Some(href.clone()),
                        children: Some(kids),
                        ..Default::default()
                    });
                }
                InlineSeg::Image { src, alt } => {
                    out.push(self.image_node(src, alt));
                }
                InlineSeg::Wiki { target, label } => {
                    let src = if label.is_empty() || label == target {
                        format!("[[{target}]]")
                    } else {
                        format!("[[{target}|{label}]]")
                    };
                    out.push(text_node(src, marks));
                }
                InlineSeg::FootRef { id, .. } => {
                    out.push(text_node(format!("[^{id}]"), marks));
                }
                InlineSeg::Math { tex, display, .. } => {
                    let src = if *display {
                        format!("$${tex}$$")
                    } else {
                        format!("${tex}$")
                    };
                    out.push(text_node(src, marks));
                }
                InlineSeg::Break => {
                    out.push(text_node("\n".into(), marks));
                }
                InlineSeg::Atom {
                    kind,
                    callout_type,
                    attrs,
                    children,
                } => {
                    out.push(self.atom_node(
                        kind,
                        callout_type.as_deref(),
                        attrs,
                        children,
                    ));
                }
            }
        }
        out
    }

    fn atom_node(
        &mut self,
        kind: &str,
        callout_type: Option<&str>,
        attrs: &serde_json::Value,
        children: &[InlineSeg],
    ) -> Node {
        if is_literal_atom_type(kind) {
            let literal: String = children
                .iter()
                .map(|c| match c {
                    InlineSeg::Text(t) => t.as_str(),
                    _ => "",
                })
                .collect();
            if kind == "codeBlock" {
                let lang = attrs
                    .get("attrs")
                    .and_then(|a| a.get("lang"))
                    .and_then(|l| l.as_str());
                return make_code_atom(None, &literal, lang);
            }
            return Node {
                node_type: Some(kind.to_string()),
                children: Some(vec![Node {
                    text: Some(literal),
                    ..Default::default()
                }]),
                ..Default::default()
            };
        }
        let mut kids = self.segs_to_nodes(children, &Marks::default());
        if kind == "quote" {
            return make_quote_atom(None, kids);
        }
        if kind == "callout" {
            return make_callout_atom(
                None,
                callout_type.unwrap_or("note"),
                kids,
            );
        }
        if matches!(kind, "bulleted-list" | "numbered-list") {
            let mut items: Vec<Node> = Vec::new();
            let mut loose: Vec<Node> = Vec::new();
            for kid in kids {
                if matches!(
                    kid.block_type(),
                    Some("list-item" | "paragraph")
                ) {
                    if !loose.is_empty() {
                        items.push(make_list_item(
                            None,
                            std::mem::take(&mut loose),
                        ));
                    }
                    items.push(kid);
                } else {
                    loose.push(kid);
                }
            }
            if !loose.is_empty() {
                items.push(make_list_item(None, loose));
            }
            kids = items;
        }
        let mut fields = attrs.clone();
        if let Some(obj) = fields.as_object_mut() {
            for k in ["type", "id", "children", "text"] {
                obj.remove(k);
            }
            obj.insert(
                "type".into(),
                serde_json::Value::String(kind.to_string()),
            );
        }
        let mut node: Node =
            serde_json::from_value(fields).unwrap_or_else(|_| Node {
                node_type: Some(kind.to_string()),
                ..Default::default()
            });
        node.node_type = Some(kind.to_string());
        node.id = None;
        node.text = None;
        node.children = if matches!(kind, "divider" | "image" | "gallery")
            && kids.is_empty()
        {
            None
        } else {
            Some(kids)
        };
        match kind {
            "image" => self.fix_image_atom(node),
            "gallery" => self.fix_gallery_atom(node),
            "imageTextRow" => self.fix_image_text_row(node),
            _ => node,
        }
    }

    fn fix_image_atom(&mut self, mut node: Node) -> Node {
        let url = node
            .attrs
            .url
            .clone()
            .or_else(|| node.url.clone())
            .unwrap_or_default();
        let alt = node.caption.clone().unwrap_or_default();
        if !url.is_empty() {
            return match self.resolver.resolve(&url, &alt) {
                ResolvedImage::Asset(temp) => {
                    node.attrs.file_id = Some(temp);
                    node.attrs.url = None;
                    node.url = None;
                    node
                }
                ResolvedImage::Url(u) => {
                    node.attrs.file_id = None;
                    node.attrs.url = Some(u);
                    node.url = None;
                    node
                }
                ResolvedImage::Missing => text_node(
                    format!("![{alt}]({url})"),
                    &Marks::default(),
                ),
            };
        }
        if let Some(fid) = node.attrs.file_id.clone() {
            self.resolver.mark_missing(
                &fid,
                "legacy file id not in package",
            );
            return text_node(
                format!("![{alt}]({fid})"),
                &Marks::default(),
            );
        }
        text_node(format!("![{alt}]()"), &Marks::default())
    }

    fn fix_gallery_atom(&mut self, mut node: Node) -> Node {
        let items = node.attrs.items.take().unwrap_or_default();
        let mut fixed: Vec<GalleryEntry> = Vec::new();
        for item in items {
            if let Some(url) = item.url.as_deref().filter(|u| !u.is_empty()) {
                match self.resolver.resolve(url, "") {
                    ResolvedImage::Asset(temp) => fixed.push(GalleryEntry {
                        file_id: Some(temp),
                        url: None,
                    }),
                    ResolvedImage::Url(u) => fixed.push(GalleryEntry {
                        file_id: None,
                        url: Some(u),
                    }),
                    ResolvedImage::Missing => {}
                }
            } else if let Some(fid) = item.file_id.as_deref() {
                self.resolver.mark_missing(
                    fid,
                    "legacy file id not in package",
                );
            }
        }
        if fixed.is_empty() {
            return text_node("[图片]".into(), &Marks::default());
        }
        node.attrs.items = Some(fixed);
        node
    }

    fn fix_image_text_row(&mut self, mut node: Node) -> Node {
        let url = node
            .attrs
            .url
            .clone()
            .or_else(|| node.url.clone())
            .unwrap_or_default();
        if !url.is_empty() {
            match self.resolver.resolve(&url, "") {
                ResolvedImage::Asset(temp) => {
                    node.attrs.file_id = Some(temp);
                    node.attrs.url = None;
                    node.url = None;
                }
                ResolvedImage::Url(u) => {
                    node.attrs.file_id = None;
                    node.attrs.url = Some(u);
                    node.url = None;
                }
                ResolvedImage::Missing => {
                    node.attrs.file_id = None;
                    node.attrs.url = None;
                    node.url = None;
                }
            }
            return node;
        }
        if let Some(fid) = node.attrs.file_id.clone() {
            self.resolver.mark_missing(
                &fid,
                "legacy file id not in package",
            );
            node.attrs.file_id = None;
        }
        node
    }

    fn para_nodes(&mut self, segs: &[InlineSeg]) -> Vec<Node> {
        let mut images: Vec<(&str, &str)> = Vec::new();
        let mut only_images = true;
        for seg in segs {
            match seg {
                InlineSeg::Image { src, alt } => {
                    images.push((src.as_str(), alt.as_str()));
                }
                InlineSeg::Text(t) if t.trim().is_empty() => {}
                InlineSeg::Break => {}
                _ => {
                    only_images = false;
                    break;
                }
            }
        }
        if only_images && images.len() == 1 {
            let (src, alt) = images[0];
            let mut node = self.image_node(src, alt);
            if node.block_type() == Some("image") {
                node.id = Some(self.nid());
                return vec![node];
            }
            let id = self.nid();
            return vec![Node {
                node_type: Some("paragraph".into()),
                id: Some(id),
                children: Some(vec![node]),
                ..Default::default()
            }];
        }
        if only_images && images.len() >= 2 {
            let mut items: Vec<GalleryEntry> = Vec::new();
            let mut all_ok = true;
            for (src, alt) in &images {
                match self.resolver.resolve(src, alt) {
                    ResolvedImage::Asset(temp) => items.push(GalleryEntry {
                        file_id: Some(temp),
                        url: None,
                    }),
                    ResolvedImage::Url(u) => items.push(GalleryEntry {
                        file_id: None,
                        url: Some(u),
                    }),
                    ResolvedImage::Missing => {
                        all_ok = false;
                        break;
                    }
                }
            }
            if all_ok {
                let id = self.nid();
                return vec![make_gallery_atom(Some(id), items)];
            }
            // 有缺失图时回落段落形，逐图占位可见。
        }
        let kids = self.segs_to_nodes(segs, &Marks::default());
        if kids.is_empty() {
            return Vec::new();
        }
        let id = self.nid();
        vec![Node {
            node_type: Some("paragraph".into()),
            id: Some(id),
            children: Some(kids),
            ..Default::default()
        }]
    }

    fn quote_children(&mut self, blocks: &[MdBlock]) -> Vec<Node> {
        let mut out: Vec<Node> = Vec::new();
        for block in blocks {
            match block {
                MdBlock::Para { segs } => {
                    if !out.is_empty() {
                        out.push(text_node(
                            "\n\n".into(),
                            &Marks::default(),
                        ));
                    }
                    out.extend(self.segs_to_nodes(segs, &Marks::default()));
                }
                other => {
                    out.extend(self.blocks_to_nodes(std::slice::from_ref(other)));
                }
            }
        }
        out
    }

    fn item_children(&mut self, item: &MdItem) -> Vec<Node> {
        let mut kids = self.segs_to_nodes(&item.segs, &Marks::default());
        for sub in &item.sub {
            match sub {
                MdBlock::Para { segs } => {
                    kids.extend(self.segs_to_nodes(segs, &Marks::default()));
                }
                other => {
                    kids.extend(
                        self.blocks_to_nodes(std::slice::from_ref(other)),
                    );
                }
            }
        }
        kids
    }

    fn list_nodes(
        &mut self,
        ordered: bool,
        start: u64,
        items: &[MdItem],
    ) -> Vec<Node> {
        let mut out: Vec<Node> = Vec::new();
        let mut i = 0;
        while i < items.len() {
            if items[i].checked.is_some() {
                while i < items.len() && items[i].checked.is_some() {
                    let checked = items[i].checked.unwrap_or(false);
                    let kids = self.item_children(&items[i]);
                    let id = self.nid();
                    out.push(make_todo_atom(Some(id), checked, kids));
                    i += 1;
                }
            } else {
                let group_start = if ordered {
                    start + i as u64
                } else {
                    start
                };
                let mut list_items: Vec<Node> = Vec::new();
                while i < items.len() && items[i].checked.is_none() {
                    let kids = self.item_children(&items[i]);
                    let id = self.nid();
                    list_items.push(make_list_item(Some(id), kids));
                    i += 1;
                }
                let id = self.nid();
                out.push(make_list_atom(
                    Some(id),
                    ordered,
                    group_start,
                    list_items,
                ));
            }
        }
        out
    }

    fn segs_to_md_source(&mut self, segs: &[InlineSeg]) -> String {
        let mut out = String::new();
        for seg in segs {
            match seg {
                InlineSeg::Text(t) => {
                    out.push_str(&t.replace('|', "\\|"));
                }
                InlineSeg::Code(t) => {
                    out.push_str(&format!("`{t}`"));
                }
                InlineSeg::Strong(c) => {
                    out.push_str(&format!(
                        "**{}**",
                        self.segs_to_md_source(c)
                    ));
                }
                InlineSeg::Em(c) => {
                    out.push_str(&format!(
                        "*{}*",
                        self.segs_to_md_source(c)
                    ));
                }
                InlineSeg::Underline(c) => {
                    out.push_str(&format!(
                        "<u>{}</u>",
                        self.segs_to_md_source(c)
                    ));
                }
                InlineSeg::Del(t) => {
                    out.push_str(&format!("~~{t}~~"));
                }
                InlineSeg::Highlight(t) => {
                    out.push_str(&format!("=={t}=="));
                }
                InlineSeg::Sup(t) => out.push_str(&format!("^({t})^")),
                InlineSeg::Sub(t) => out.push_str(&format!("~({t})~")),
                InlineSeg::Link { href, children } => {
                    out.push_str(&format!(
                        "[{}]({})",
                        self.segs_to_md_source(children),
                        href
                    ));
                }
                InlineSeg::Image { src, alt } => {
                    match self.resolver.resolve(src, alt) {
                        ResolvedImage::Asset(temp) => {
                            let asset = self
                                .resolver
                                .registry
                                .assets
                                .iter()
                                .find(|a| a.temp_id == temp)
                                .expect("registry asset");
                            out.push_str(&format!(
                                "![{}](data:{};base64,{})",
                                alt,
                                asset.mime,
                                crate::base64::encode(&asset.bytes)
                            ));
                        }
                        ResolvedImage::Url(u) => {
                            out.push_str(&format!("![{alt}]({u})"));
                        }
                        ResolvedImage::Missing => {
                            out.push_str(&format!("![{alt}]({src})"));
                        }
                    }
                }
                InlineSeg::Wiki { target, label } => {
                    if label.is_empty() || label == target {
                        out.push_str(&format!("[[{target}]]"));
                    } else {
                        out.push_str(&format!("[[{target}|{label}]]"));
                    }
                }
                InlineSeg::FootRef { id, .. } => {
                    out.push_str(&format!("[^{id}]"));
                }
                InlineSeg::Math { tex, display, .. } => {
                    if *display {
                        out.push_str(&format!("$${tex}$$"));
                    } else {
                        out.push_str(&format!("${tex}$"));
                    }
                }
                InlineSeg::Break => out.push(' '),
                InlineSeg::Atom { children, .. } => {
                    out.push_str(&self.segs_to_md_source(children));
                }
            }
        }
        out
    }

    fn table_node(
        &mut self,
        head: &[Vec<InlineSeg>],
        align: &[u8],
        rows: &[Vec<Vec<InlineSeg>>],
    ) -> Node {
        let mut lines: Vec<String> = Vec::new();
        let head_cells: Vec<String> = head
            .iter()
            .map(|c| self.segs_to_md_source(c))
            .collect();
        lines.push(format!("| {} |", head_cells.join(" | ")));
        let seps: Vec<&str> = (0..head.len())
            .map(|i| match align.get(i) {
                Some(1) => ":---:",
                Some(2) => "---:",
                _ => "---",
            })
            .collect();
        lines.push(format!("| {} |", seps.join(" | ")));
        for row in rows {
            let cells: Vec<String> = (0..head.len())
                .map(|i| {
                    row.get(i)
                        .map(|c| self.segs_to_md_source(c))
                        .unwrap_or_default()
                })
                .collect();
            lines.push(format!("| {} |", cells.join(" | ")));
        }
        let id = self.nid();
        Node {
            node_type: Some("paragraph".into()),
            id: Some(id),
            children: Some(vec![text_node(
                lines.join("\n"),
                &Marks::default(),
            )]),
            ..Default::default()
        }
    }

    fn footnotes_node(&mut self, items: &[FnItem]) -> Node {
        let lines: Vec<String> = items
            .iter()
            .map(|item| {
                let mut texts: Vec<String> = Vec::new();
                for block in &item.blocks {
                    match block {
                        MdBlock::Para { segs } => {
                            texts.push(segs_plain(segs));
                        }
                        MdBlock::Heading { segs, .. } => {
                            texts.push(segs_plain(segs));
                        }
                        _ => {}
                    }
                }
                format!("[^{}]: {}", item.id, texts.join(" "))
            })
            .collect();
        let id = self.nid();
        Node {
            node_type: Some("paragraph".into()),
            id: Some(id),
            children: Some(vec![text_node(
                lines.join("\n"),
                &Marks::default(),
            )]),
            ..Default::default()
        }
    }

    fn blocks_to_nodes(&mut self, blocks: &[MdBlock]) -> Vec<Node> {
        let mut out: Vec<Node> = Vec::new();
        for block in blocks {
            match block {
                MdBlock::Code { lang, code } => {
                    let id = self.nid();
                    out.push(make_code_atom(
                        Some(id),
                        code,
                        lang.as_deref(),
                    ));
                }
                MdBlock::Heading { level, segs, .. } => {
                    let kids =
                        self.segs_to_nodes(segs, &Marks::default());
                    let id = self.nid();
                    out.push(Node {
                        node_type: Some("heading".into()),
                        id: Some(id),
                        attrs: crate::model::Attrs {
                            level: Some((*level as i64).clamp(1, 6)),
                            ..Default::default()
                        },
                        children: Some(kids),
                        ..Default::default()
                    });
                }
                MdBlock::Para { segs } => {
                    out.extend(self.para_nodes(segs));
                }
                MdBlock::Math { tex } => {
                    let id = self.nid();
                    out.push(make_math_block_atom(Some(id), tex));
                }
                MdBlock::Quote { blocks } => {
                    let kids = self.quote_children(blocks);
                    if !kids.is_empty() {
                        let id = self.nid();
                        out.push(make_quote_atom(Some(id), kids));
                    }
                }
                MdBlock::Callout {
                    style,
                    title,
                    blocks,
                    ..
                } => {
                    let mut kids: Vec<Node> = Vec::new();
                    if !title.is_empty()
                        && !title.starts_with("md.callout.")
                    {
                        let mut bold = Marks::default();
                        bold.bold = true;
                        kids.push(text_node(title.clone(), &bold));
                        kids.push(text_node(
                            "\n\n".into(),
                            &Marks::default(),
                        ));
                    }
                    kids.extend(self.quote_children(blocks));
                    let id = self.nid();
                    out.push(make_callout_atom(Some(id), style, kids));
                }
                MdBlock::List {
                    ordered,
                    start,
                    items,
                } => {
                    out.extend(self.list_nodes(*ordered, *start, items));
                }
                MdBlock::Table { head, align, rows } => {
                    out.push(self.table_node(head, align, rows));
                }
                MdBlock::Divider => {
                    let id = self.nid();
                    out.push(make_divider_atom(Some(id)));
                }
                MdBlock::Footnotes { items } => {
                    out.push(self.footnotes_node(items));
                }
            }
        }
        out
    }
}

fn is_md_path(path: &str) -> bool {
    matches!(
        file_ext(path).as_str(),
        "md" | "markdown" | "mdown" | "mkd"
    )
}

fn is_zip_file(file: &MdImportFile) -> bool {
    file.bytes.starts_with(b"PK\x03\x04")
        || file_ext(&file.path) == "zip"
}

fn decode_md_text(bytes: &[u8], source: &str) -> Result<String, String> {
    let text = String::from_utf8(bytes.to_vec())
        .map_err(|_| format!("markdown is not valid UTF-8: {source}"))?;
    Ok(text.strip_prefix('\u{feff}').unwrap_or(&text).to_string())
}

struct SourceDoc {
    source_name: String,
    dir: String,
    text: String,
    table_idx: usize,
}

fn expand_zip(
    bytes: &[u8],
    source: &str,
) -> Result<(Vec<(String, String)>, AssetTable), String> {
    let mut archive = zip::ZipArchive::new(Cursor::new(bytes))
        .map_err(|e| format!("invalid zip {source}: {e}"))?;
    let mut docs: Vec<(String, String)> = Vec::new();
    let mut entries: Vec<AssetEntry> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    for i in 0..archive.len() {
        let mut entry = archive
            .by_index(i)
            .map_err(|e| format!("invalid zip {source}: {e}"))?;
        if entry.is_dir() {
            continue;
        }
        let Some(enclosed) = entry.enclosed_name() else {
            return Err(format!(
                "unsafe zip path in {source}: {}",
                entry.name()
            ));
        };
        let path = enclosed
            .components()
            .map(|c| c.as_os_str().to_string_lossy().to_string())
            .collect::<Vec<_>>()
            .join("/");
        if path.starts_with("__MACOSX/")
            || path_base(&path) == ".DS_Store"
        {
            continue;
        }
        if !seen.insert(path.clone()) {
            return Err(format!(
                "duplicate zip path in {source}: {path}"
            ));
        }
        let mut data: Vec<u8> = Vec::new();
        entry
            .read_to_end(&mut data)
            .map_err(|e| format!("zip read failed {source}: {e}"))?;
        if is_md_path(&path) {
            let text = decode_md_text(&data, &path)?;
            docs.push((path, text));
        } else {
            entries.push(AssetEntry { path, bytes: data });
        }
    }
    Ok((docs, AssetTable { entries }))
}

/// 解析导入输入为计划：zip 逐个展开、散文件按
/// `.md` 文档 + 其余资产分流；无 MD 文档、zip
/// 路径穿越/重复、MD 非 UTF-8 均整笔拒绝。
pub fn parse_md_import_files(
    files: Vec<MdImportFile>,
) -> Result<MdImportPlan, String> {
    let mut tables: Vec<AssetTable> = Vec::new();
    let mut docs: Vec<SourceDoc> = Vec::new();
    let mut warnings: Vec<String> = Vec::new();
    let mut loose_entries: Vec<AssetEntry> = Vec::new();
    let mut loose_docs: Vec<(String, String)> = Vec::new();
    for file in &files {
        if is_zip_file(file) {
            let (zip_docs, mut table) = expand_zip(&file.bytes, &file.path)?;
            // 嵌套 zip 一层展开（平台把多选文件组装
            // 成暂存 zip 时内层资产包以条目形出现）：
            // 内层各自成表/文档，不留在外层资产表。
            let mut nested: Vec<AssetEntry> = Vec::new();
            table.entries.retain(|e| {
                if e.bytes.starts_with(b"PK\x03\x04")
                    && file_ext(&e.path) == "zip"
                {
                    nested.push(AssetEntry {
                        path: e.path.clone(),
                        bytes: e.bytes.clone(),
                    });
                    false
                } else {
                    true
                }
            });
            let table_idx = tables.len();
            tables.push(table);
            for (path, text) in zip_docs {
                docs.push(SourceDoc {
                    dir: path_dir(&path),
                    source_name: path,
                    text,
                    table_idx,
                });
            }
            for entry in nested {
                let (sub_docs, sub_table) =
                    expand_zip(&entry.bytes, &entry.path)?;
                let sub_idx = tables.len();
                tables.push(sub_table);
                for (path, text) in sub_docs {
                    docs.push(SourceDoc {
                        dir: path_dir(&path),
                        source_name: path,
                        text,
                        table_idx: sub_idx,
                    });
                }
            }
        } else if is_md_path(&file.path) {
            let text = decode_md_text(&file.bytes, &file.path)?;
            loose_docs.push((file.path.clone(), text));
        } else {
            let normalized = normalize_rel_path(
                &file.path.replace('\\', "/"),
            )
            .unwrap_or_else(|| path_base(&file.path).to_string());
            if loose_entries.iter().any(|e| e.path == normalized) {
                warnings.push(format!(
                    "duplicate loose asset ignored: {normalized}"
                ));
                continue;
            }
            loose_entries.push(AssetEntry {
                path: normalized,
                bytes: file.bytes.clone(),
            });
        }
    }
    if !loose_docs.is_empty() {
        let table_idx = tables.len();
        tables.push(AssetTable {
            entries: loose_entries,
        });
        for (path, text) in loose_docs {
            let normalized = normalize_rel_path(
                &path.replace('\\', "/"),
            )
            .unwrap_or_else(|| path_base(&path).to_string());
            docs.push(SourceDoc {
                dir: path_dir(&normalized),
                source_name: normalized,
                text,
                table_idx,
            });
        }
    }
    if docs.is_empty() {
        return Err("no markdown document found".to_string());
    }
    let mut registry = Registry::default();
    let mut missing_refs: Vec<String> = Vec::new();
    let mut documents: Vec<MdImportDocument> = Vec::new();
    for doc in &docs {
        let blocks = parse_md_document(&doc.text);
        let (title, body_blocks): (String, &[MdBlock]) =
            match blocks.first() {
                Some(MdBlock::Heading {
                    level: 1, segs, ..
                }) => {
                    let t = segs_plain(segs).trim().to_string();
                    if t.is_empty() {
                        (file_stem(&doc.source_name), &blocks[..])
                    } else {
                        (t, &blocks[1..])
                    }
                }
                _ => (file_stem(&doc.source_name), &blocks[..]),
            };
        let title = if title.trim().is_empty() {
            "Markdown".to_string()
        } else {
            title
        };
        let resolver = Resolver {
            table: &tables[doc.table_idx],
            doc_dir: doc.dir.clone(),
            registry: &mut registry,
            missing_refs: &mut missing_refs,
            warnings: &mut warnings,
            image_keys: HashSet::new(),
            missing_count: 0,
        };
        let mut conv = Conv {
            resolver,
            next_id: 0,
        };
        let nodes = conv.blocks_to_nodes(body_blocks);
        documents.push(MdImportDocument {
            title,
            source_name: doc.source_name.clone(),
            doc: nodes,
            image_count: conv.resolver.image_keys.len(),
            missing_count: conv.resolver.missing_count,
        });
    }
    Ok(MdImportPlan {
        documents,
        assets: registry.assets,
        missing_refs,
        warnings,
    })
}

/// 全树改写临时 fileId 为平台入店后的真实 fid
/// （attrs.fileId 与 gallery items 同面）。
pub fn rewrite_md_import_file_ids(
    doc: &mut [Node],
    map: &HashMap<String, String>,
) {
    fn walk(node: &mut Node, map: &HashMap<String, String>) {
        if let Some(fid) = node.attrs.file_id.clone() {
            if let Some(real) = map.get(&fid) {
                node.attrs.file_id = Some(real.clone());
            }
        }
        if let Some(items) = node.attrs.items.as_mut() {
            for item in items.iter_mut() {
                if let Some(fid) = item.file_id.clone() {
                    if let Some(real) = map.get(&fid) {
                        item.file_id = Some(real.clone());
                    }
                }
            }
        }
        if let Some(kids) = node.children.as_mut() {
            for kid in kids.iter_mut() {
                walk(kid, map);
            }
        }
    }
    for node in doc.iter_mut() {
        walk(node, map);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::export_md::{
        memo_to_markdown_asset_bundle, ExportMdFile, ExportMdLabels,
    };
    use serde_json::json;

    fn png_bytes(tag: u8) -> Vec<u8> {
        let mut v = vec![0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A];
        v.extend_from_slice(&[tag; 24]);
        v
    }

    fn labels() -> ExportMdLabels {
        ExportMdLabels {
            image_named: "[图片：{name}]".into(),
            image_plain: "[图片]".into(),
            img_alt: "图片".into(),
            att_name: "附件".into(),
            caption: "说明：{caption}".into(),
            callout_note: "提示".into(),
            callout_tip: "小贴士".into(),
            callout_warning: "警告".into(),
            callout_important: "重要".into(),
            callout_caution: "注意".into(),
        }
    }

    fn zip_bytes(entries: Vec<(String, Vec<u8>)>) -> Vec<u8> {
        crate::zip_store::build_zip(&entries).expect("zip")
    }

    #[test]
    fn data_url_strict_decode() {
        let (mime, bytes) =
            decode_data_url("data:image/png;base64,iVBORw0KGgo=")
                .expect("png data url");
        assert_eq!(mime, "image/png");
        assert_eq!(bytes, vec![0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A]);
        assert!(decode_data_url("data:image/png;base64,!!!").is_none());
        assert!(decode_data_url("data:image/png;base64,AAAAA").is_none());
        assert!(decode_data_url("data:image/png;base64,").is_none());
        let (_, svg) =
            decode_data_url("data:image/svg+xml,%3Csvg%3E%3C/svg%3E")
                .expect("svg percent");
        assert_eq!(svg, b"<svg></svg>".to_vec());
    }

    #[test]
    fn import_bundle_resolves_and_dedupes() {
        let png = png_bytes(7);
        let md = "# 标题甲\n\n正文。\n\n![图一](assets/a.png)\n\n![图一](assets/a.png)\n\n![远图](https://example.com/x.png)\n\n![缺图](assets/missing.png)\n";
        let zip = zip_bytes(vec![
            ("note.md".into(), md.as_bytes().to_vec()),
            ("assets/a.png".into(), png.clone()),
        ]);
        let plan = parse_md_import_files(vec![MdImportFile {
            path: "bundle.zip".into(),
            bytes: zip,
        }])
        .expect("plan");
        assert_eq!(plan.documents.len(), 1);
        let doc = &plan.documents[0];
        assert_eq!(doc.title, "标题甲");
        assert_eq!(plan.assets.len(), 1);
        assert_eq!(plan.assets[0].bytes, png);
        assert_eq!(doc.missing_count, 1);
        assert_eq!(plan.missing_refs, vec!["assets/missing.png".to_string()]);
        let json = serde_json::to_string(&doc.doc).unwrap();
        assert!(json.contains("mdasset-asset-1"), "{json}");
        assert!(json.contains("https://example.com/x.png"), "{json}");
        assert!(json.contains("![缺图](assets/missing.png)"), "{json}");
        assert!(!json.contains("\"fileId\":\"assets/"), "{json}");
    }

    #[test]
    fn import_rejects_traversal_and_no_doc() {
        let bad = zip_bytes(vec![
            ("../evil.md".into(), b"# x".to_vec()),
        ]);
        // build_zip 产出的条目名含 ../，读取侧 enclosed_name 拒。
        let err = parse_md_import_files(vec![MdImportFile {
            path: "bad.zip".into(),
            bytes: bad,
        }]);
        assert!(err.is_err(), "{err:?}");
        let err = parse_md_import_files(vec![MdImportFile {
            path: "a.png".into(),
            bytes: png_bytes(1),
        }]);
        assert!(err.is_err());
    }

    #[test]
    fn roundtrip_export_import_reexport() {
        let png = png_bytes(9);
        let data_url = format!(
            "data:image/png;base64,{}",
            crate::base64::encode(&png)
        );
        let doc = json!([
            {"type":"paragraph","id":"p1","children":[{"text":"正文甲"}]},
            {"type":"image","id":"i1","attrs":{"fileId":"f1"}},
            {"type":"todo","id":"t1","attrs":{"checked":true},"children":[{"text":"待办乙"}]},
            {"type":"gallery","id":"g1","attrs":{"items":[{"fileId":"f1"},{"url":"https://example.com/y.png"}]}}
        ]);
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        files.insert(
            "f1".into(),
            ExportMdFile {
                name: "图一.png".into(),
                mime: "image/png".into(),
                data_url,
            },
        );
        let bundle = memo_to_markdown_asset_bundle(
            "往返篇",
            &doc,
            &files,
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(bundle.assets.len(), 1, "same image deduped");
        assert!(bundle.markdown.contains("](assets/img-"), "{}", bundle.markdown);
        assert!(bundle.markdown.contains("https://example.com/y.png"));
        let mut entries: Vec<(String, Vec<u8>)> =
            vec![("往返篇.md".into(), bundle.markdown.clone().into_bytes())];
        for asset in &bundle.assets {
            entries.push((asset.path.clone(), asset.bytes.clone()));
        }
        let plan = parse_md_import_files(vec![MdImportFile {
            path: "roundtrip.zip".into(),
            bytes: zip_bytes(entries),
        }])
        .expect("import plan");
        assert_eq!(plan.assets.len(), 1);
        assert_eq!(plan.assets[0].bytes, png);
        let mut imported = plan.documents[0].doc.clone();
        let mut map: HashMap<String, String> = HashMap::new();
        map.insert(plan.assets[0].temp_id.clone(), "f1".to_string());
        rewrite_md_import_file_ids(&mut imported, &map);
        let doc_value = serde_json::to_value(&imported).unwrap();
        let bundle2 = memo_to_markdown_asset_bundle(
            &plan.documents[0].title,
            &doc_value,
            &files,
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(bundle2.assets.len(), 1);
        assert_eq!(bundle2.assets[0].bytes, png);
        assert_eq!(bundle2.markdown, bundle.markdown);
    }

    #[test]
    fn import_nested_zip_expands() {
        let png = png_bytes(4);
        let inner = zip_bytes(vec![
            ("n.md".into(), "# 内层\n\n![图](assets/a.png)\n".as_bytes().to_vec()),
            ("assets/a.png".into(), png.clone()),
        ]);
        let outer = zip_bytes(vec![("bundle.zip".into(), inner)]);
        let plan = parse_md_import_files(vec![MdImportFile {
            path: "outer.zip".into(),
            bytes: outer,
        }])
        .expect("plan");
        assert_eq!(plan.documents.len(), 1);
        assert_eq!(plan.documents[0].title, "内层");
        assert_eq!(plan.assets.len(), 1);
        assert_eq!(plan.assets[0].bytes, png);
    }

    #[test]
    fn import_blocks_matrix() {
        let md = "# 题\n\n## 节\n\n- 甲\n- 乙\n\n1. 一\n2. 二\n\n- [x] 完成\n- [ ] 未完\n\n> [!WARNING] 自定义\n> 警告正文\n\n```rust\nfn main() {}\n```\n\n| 列一 | 列二 |\n| ---: | :---: |\n| 甲 | 乙 |\n\n---\n\n脚注引用[^a]。\n\n[^a]: 脚注正文\n";
        let plan = parse_md_import_files(vec![MdImportFile {
            path: "matrix.md".into(),
            bytes: md.as_bytes().to_vec(),
        }])
        .expect("plan");
        let doc = &plan.documents[0];
        assert_eq!(doc.title, "题");
        let types: Vec<&str> = doc
            .doc
            .iter()
            .filter_map(|n| n.block_type())
            .collect();
        assert!(types.contains(&"heading"), "{types:?}");
        assert!(types.contains(&"bulleted-list"), "{types:?}");
        assert!(types.contains(&"numbered-list"), "{types:?}");
        assert!(types.contains(&"todo"), "{types:?}");
        assert!(types.contains(&"callout"), "{types:?}");
        assert!(types.contains(&"codeBlock"), "{types:?}");
        assert!(types.contains(&"divider"), "{types:?}");
        let json = serde_json::to_string(&doc.doc).unwrap();
        assert!(json.contains("自定义"), "{json}");
        assert!(json.contains("| 甲 | 乙 |"), "{json}");
        assert!(json.contains("脚注正文"), "{json}");
    }
}
