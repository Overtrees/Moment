//! MD 导出整链单源（导出整链下沉批）：语义 Markdown
//! 文档拼装唯一实现——标题行转义、逐块臂、块间
//! `\n\n` 连接、尾部单个 `\n`。原 Web
//! `editor/export.rs::memo_to_markdown` 与 iOS
//! `ExportMarkdown` 双份归一至此；Web 直消费、
//! iOS 经 FFI `export_markdown_json` 消费。导出
//! 文本小件（转义/围栏/合并）仍在 `export_text`。
//!
//! 输入面取原始块 JSON（`serde_json::Value` 数组）：
//! 双端存储形同源，原始面保住类型化模型未承载的
//! 键（行内 `mathTex`、`attrs.calloutType`
//! /`attrs.name` 等），FFI 亦以 JSON 过界、绑定层
//! 不另立模型。文件表/附件名表/本地化文案由平台
//! 注入（字节解析与语言包是平台面）；文案模板
//! `image_named` 含 `{name}` 占位。
//!
//! 卡块臂已下沉本模块（导出下沉 A，2026-12-17
//! 用户裁定）：`imgTextCard` / `imageTextRow` /
//! `link-card` / `musicCard` / `embedCard` 五型
//! 臂单源于 `card_block_md`，平台预渲染注入面
//! 退役。分叉统一：图文说明走标签模板
//! `labels.caption`（`{caption}` 占位，双端同
//! 值）；带 fileId 的 musicCard 统一 Web 文件行
//! （`📎 名`）；链接卡非 http(s) 回退与
//! embedCard 统一 core 行内折回（保标记，Web
//! 旧纯文本丢标记收口）；iOS `mdImage` 本地副
//! 本删除、统一 `export_md_image`。卡块判定/
//! 编辑/拾起机制不动。
//!
//! 分叉裁定（注账，core 口径为准）：
//! - 文本臂行内折回取 iOS 口径：heading/todo/quote/
//!   callout/paragraph/未知块一律把行内标记折回 MD
//!   源形（粗→斜→删→码包裹序、高亮 `==`、公式段
//!   原样透传、链接 `[文字](url)`）；Web 旧
//!   `plain_text` 直出丢标记（仅列表折回），归一后
//!   Web 导出保标记。MD 源段落无标记、折回恒等。
//! - 公式切分取 core `split_math`（启发式+代码段/
//!   链接目标保护）；iOS 旧 `ExportMathSplit` 简化
//!   切分（内容非空即成式）退役于 MD 面（HTML 面
//!   仍用、未动）。
//! - heading level 取 Web：缺失/非法（<1）回退 2、
//!   钳 1..6；iOS 旧 level 0 钳成 1，归一为 2。
//! - 列表取 Web：`attrs.start` 非法（<1）按 1、
//!   多个嵌套子列表全出、项自身 text 入行；iOS 旧
//!   start 0/负直出、仅首个嵌套列表，归一取 Web。
//! - 图片占位/画廊 alt 取 Web 本地化键注入；iOS
//!   旧硬编码中文占位归一为随语言包。
//! - 画廊无效条目（无 fileId 无 url）取 Web 跳过；
//!   iOS 旧出空行，归一跳过。
//! - video 取 Web：文件形出 `📎 名`（字节不入
//!   MD）、仅 http(s) URL 出链接（标签节点名或
//!   URL 本身）、其余 `📎 名`；iOS 旧文件形出
//!   data: 链接、任意 scheme 出 `[视频](url)`，
//!   归一取 Web。URL 来源取超集（`url` →
//!   `attrs.url` → `attrs.src`，iOS 旧读面）。
//! - 附件名回退取超集序：文件表名 → 附件名表 →
//!   节点 `name`（Web）→ `attrs.name`（iOS）→
//!   本地化附件词（`export.att_name` 与 iOS 旧
//!   `media.attachment` 五语同值）。
//! - 行内链接 URL 来源取超集（`url` → `attrs.href`
//!   → `attrs.url`）；iOS 旧只认 `attrs.url`、Web
//!   旧只认顶层 `url`，归一三面全认。
//! - callout 变体来源取超集（`calloutType` →
//!   `attrs.calloutType`，白名单归一同双端旧口径）。
//! - 空文本标记段不出包裹对（iOS 口径）；Web 旧
//!   列表折回对空粗体出 `****`，归一不出。
//! - 大文件行长与编码（线 AO，2026-12-19 真机
//!   实报 33MB 级单文件在「文件」乱码/打不开）：
//!   任意块型内嵌图经折行单源出行长有界形
//!   （含混排原子、URL 形 data 图、MD 源文本
//!   内 data 图行内式/<img>/引用式，文档级收
//!   口）；文件头恒 UTF-8 BOM 使编码可探测
//!   （导入入口剥离）；单文件体积估算与引导
//!   资产包谓词单源于本模块、双端面板同消费。
//! - 已落件复用（Phase 3b A6 导出可达 5 件）：
//!   包裹对 `md_wrap_marks`、引用逐行
//!   `md_quote_lines`、拼装尾规 `join_md_document`、
//!   video URL 门 `safe_http_only_url` 直接消费
//!   core 已落单源，本模块不另持副本；ZIP 写出
//!   `build_zip` 与 MD 拼装无关、不碰。

use std::cell::RefCell;
use std::collections::HashMap;

use serde::Deserialize;
use serde_json::Value;

use crate::export_text::{
    join_md_document, md_alt, md_fence, md_heading_escape,
    md_link_text, md_quote_lines, md_url, md_wrap_marks,
};
use crate::inline_html::{
    safe_http_only_url, safe_image_url, split_highlight,
};
use crate::mathml::{split_math, MathSegment};

/// 导出文件表条目（平台解析附件字节后注入：
/// 名/MIME/data: URL；Web `ExportFile` 与 iOS
/// `ExportFileEntry` 的共同面）。
#[derive(Debug, Clone, Default, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct ExportMdFile {
    pub name: String,
    pub mime: String,
    pub data_url: String,
}

/// MD 导出本地化文案（平台语言包注入；键面：
/// `export.md_image_named` 模板含 `{name}`、
/// `export.md_image_plain`、`export.img_alt`、
/// `export.att_name`、`export.md_caption` 模板
/// 含 `{caption}`）。
#[derive(Debug, Clone, Default, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct ExportMdLabels {
    pub image_named: String,
    pub image_plain: String,
    pub img_alt: String,
    pub att_name: String,
    pub caption: String,
    /// callout 五变体标题（线 AE2：行内 callout
    /// 原子标准 MD 降级面 `**标题**` 取此；空
    /// 值回变体英文名、不泄漏键名）。
    pub callout_note: String,
    pub callout_tip: String,
    pub callout_warning: String,
    pub callout_important: String,
    pub callout_caution: String,
}

/// callout 变体标题（标签注入优先、空回英文名）。
fn callout_title(labels: &ExportMdLabels, variant: &str) -> String {
    let t = match variant {
        "tip" => &labels.callout_tip,
        "warning" => &labels.callout_warning,
        "important" => &labels.callout_important,
        "caution" => &labels.callout_caution,
        _ => &labels.callout_note,
    };
    if t.is_empty() {
        match variant {
            "tip" => "Tip".to_string(),
            "warning" => "Warning".to_string(),
            "important" => "Important".to_string(),
            "caution" => "Caution".to_string(),
            _ => "Note".to_string(),
        }
    } else {
        t.clone()
    }
}

/// 卡块型全集（下沉 A 后由本模块 `card_block_md`
/// 单源承接，见模块头）。
pub const EXPORT_MD_CARD_TYPES: [&str; 5] = [
    "imgTextCard",
    "imageTextRow",
    "link-card",
    "musicCard",
    "embedCard",
];

/// 该块型是否为卡臂面（本模块分发用）。
pub fn is_export_md_card_block(ty: &str) -> bool {
    EXPORT_MD_CARD_TYPES.contains(&ty)
}

/// 语义 Markdown 文档（整链单源）：标题行（转义、
/// 空标题不插）+ 逐块臂，非空块 `\n\n` 连接，
/// 尾部空白收净后恰一个 `\n`（空文档回 `"\n"`）。
/// `doc` 为块 JSON 数组（非数组按空文档）；卡块
/// 臂由本模块 `card_block_md` 单源承接（下沉 A）。
pub fn memo_to_markdown(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
) -> String {
    memo_to_markdown_with_options(
        title,
        doc,
        files,
        att_names,
        labels,
        crate::export_image::ExportImageOptions::default(),
    )
}

/// 带图片选项版（线 AS）：选项关时与
/// `memo_to_markdown` 逐字节等价（重压缩单点
/// 关时恒原文，回归锁）；开时照片类 JPEG 经
/// `export_image` 单点降采样重编码，截图类
/// PNG 不压。
pub fn memo_to_markdown_with_options(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
    image_opts: crate::export_image::ExportImageOptions,
) -> String {
    memo_to_markdown_mode(
        title,
        doc,
        files,
        att_names,
        labels,
        None,
        image_opts,
    )
    .0
}

/// 资产包资产条目（线 AM）：path 为 zip 内相对
/// 路径（含资产前缀），name 为文件名本体。
#[derive(Debug, Clone, PartialEq)]
pub struct MdAsset {
    pub path: String,
    pub name: String,
    pub mime: String,
    pub bytes: Vec<u8>,
}

/// 资产包清单（core 单源）：正文 + 资产表，平台
/// 各自打包 zip 交付。
#[derive(Debug, Clone, Default, PartialEq)]
pub struct MdAssetBundle {
    pub markdown: String,
    pub assets: Vec<MdAsset>,
}

/// 资产包形态（线 AM）：正文图片改相对引用
/// `assets/<稳定名>`、图片原件入资产表；URL 图
/// 保持 URL，坏 data 图与缺失文件同口径出本地化
/// 占位（不产悬空引用）。
pub fn memo_to_markdown_asset_bundle(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
) -> MdAssetBundle {
    memo_to_markdown_asset_bundle_prefixed(
        title,
        doc,
        files,
        att_names,
        labels,
        "assets/",
    )
}

/// 带资产前缀版（多选合并包以 `assets/note-<n>/`
/// 分篇隔离）；前缀归一为安全相对路径，非法回落
/// `assets/`。
pub fn memo_to_markdown_asset_bundle_prefixed(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
    asset_prefix: &str,
) -> MdAssetBundle {
    memo_to_markdown_asset_bundle_prefixed_with_options(
        title,
        doc,
        files,
        att_names,
        labels,
        asset_prefix,
        crate::export_image::ExportImageOptions::default(),
    )
}

/// 带图片选项版（线 AS）：资产入表前经重压缩
/// 单点（关时逐字节等价既有账）；压缩后资产
/// 名/指纹按压缩字节计（内容哈希稳定名同源）。
pub fn memo_to_markdown_asset_bundle_prefixed_with_options(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
    asset_prefix: &str,
    image_opts: crate::export_image::ExportImageOptions,
) -> MdAssetBundle {
    let (markdown, assets) = memo_to_markdown_mode(
        title,
        doc,
        files,
        att_names,
        labels,
        Some(sanitize_asset_prefix(asset_prefix)),
        image_opts,
    );
    MdAssetBundle { markdown, assets }
}

fn sanitize_asset_prefix(prefix: &str) -> String {
    let parts: Vec<&str> = prefix
        .split('/')
        .filter(|s| !s.is_empty() && *s != "." && *s != "..")
        .collect();
    if parts.is_empty() {
        "assets/".to_string()
    } else {
        format!("{}/", parts.join("/"))
    }
}

fn memo_to_markdown_mode(
    title: &str,
    doc: &Value,
    files: &HashMap<String, ExportMdFile>,
    att_names: &HashMap<String, String>,
    labels: &ExportMdLabels,
    asset_prefix: Option<String>,
    image_opts: crate::export_image::ExportImageOptions,
) -> (String, Vec<MdAsset>) {
    let ctx = Ctx {
        files,
        att_names,
        labels,
        image_opts,
        image_cache: RefCell::new(HashMap::new()),
        assets: asset_prefix.map(|prefix| {
            RefCell::new(AssetCollector {
                prefix,
                assets: Vec::new(),
                by_bytes: HashMap::new(),
                by_name: HashMap::new(),
                image_opts,
                image_cache: HashMap::new(),
            })
        }),
    };
    let mut blocks: Vec<String> = Vec::new();
    let mut prev_todo = false;
    if let Some(nodes) = doc.as_array() {
        for node in nodes {
            let s = block_md(node, &ctx);
            if s.is_empty() {
                continue;
            }
            // 连续待办并为紧凑列表（线 AL：逐块
            // 空行连接成松散列表、复选框与文本
            // 脱节）。
            let is_todo = block_type(node) == "todo";
            if is_todo && prev_todo {
                if let Some(last) = blocks.last_mut() {
                    last.push('\n');
                    last.push_str(&s);
                    continue;
                }
            }
            prev_todo = is_todo;
            blocks.push(s);
        }
    }
    let esc = md_heading_escape(title);
    if !esc.is_empty() {
        blocks.insert(0, format!("# {esc}"));
    }
    let joined = join_md_document(&blocks);
    // 单文件模式文档级折行收口（线 AO）：MD 源
    // 文本内 data 图（行内式/<img>/引用式）与
    // 各臂已折行形同走折行单源，行长有界不因
    // 源文本形态漏网；资产模式源图已逐段外部
    // 化、不再扫（围栏/行内代码内 data 图两模
    // 式同保留原文）。
    let markdown = if ctx.asset_mode() {
        joined
    } else {
        wrap_data_images_in_document(&joined, image_opts)
    };
    // 文件头 UTF-8 BOM（线 AO）：无 BOM 时消费
    // 方（iOS「文件」文本预览等）靠采样探测编
    // 码，MB 级 ASCII 载荷主导采样面使探测失
    // 准、中文成乱码；BOM 使 UTF-8 可确定探
    // 测。导入侧 parse 入口剥 BOM 回读等价。
    let markdown =
        format!("\u{feff}{}", markdown.trim_start_matches('\u{feff}'));
    let assets = ctx
        .assets
        .map(|c| c.into_inner().assets)
        .unwrap_or_default();
    (markdown, assets)
}

/// data: URL 判定单点。
fn is_data_url(url: &str) -> bool {
    url.get(..5)
        .is_some_and(|p| p.eq_ignore_ascii_case("data:"))
}

/// data: 载荷折行单点（线 AL 定因、线 AO 收口
/// 全路）：剥既有折行空白后 76 字符折行，行长
/// 有界是内嵌图单源不变量——任意块型/源文本
/// 形态的 data 图都经此点，单行数 MB 的 data
/// URI 使 iOS「文件」文本预览空白/乱码、慢
/// 解析器数秒级卡顿。折行空白在 URL 解析与
/// 回读归一（normalize_image_src）双侧无语义。
/// `"` 百分号编码保属性形完整（data URL 解码
/// 还原，base64 字母表无此字）。
fn wrap_data_payload(payload: &str) -> String {
    let flat: String = payload
        .chars()
        .filter(|c| !matches!(c, '\n' | '\r' | '\t'))
        .collect();
    let flat = flat.replace('"', "%22");
    let mut wrapped =
        String::with_capacity(flat.len() + flat.len() / 76 + 1);
    let mut rest = flat.as_str();
    while rest.len() > 76 {
        // 76 字节切点可能落在多字节字符内（非
        // base64 载荷）：回退到字符边界。
        let mut cut = 76;
        while !rest.is_char_boundary(cut) {
            cut -= 1;
        }
        wrapped.push_str(&rest[..cut]);
        wrapped.push('\n');
        rest = &rest[cut..];
    }
    wrapped.push_str(rest);
    wrapped
}

/// 图片式单点：data: 内嵌图出 HTML <img> 且
/// 载荷折行（wrap_data_payload）；URL 图保持
/// MD 语法式。无逗号的畸形 data: 无载荷可折，
/// 回 MD 式保原文可见。
fn md_image_form(alt: &str, url: &str) -> String {
    if is_data_url(url) {
        if let Some((head, payload)) = url.split_once(',') {
            let alt_esc = crate::escape::escape_attr(alt);
            return format!(
                "<img src=\"{head},{}\" alt=\"{alt_esc}\">",
                wrap_data_payload(payload)
            );
        }
    }
    format!("![{}]({})", md_alt(alt), md_url(url))
}

/// 白名单 URL 图式：data: 形（存量 URL 图块
/// attrs.url 载 data:）同走折行单源，不得以
/// `![alt](data:…)` 单行直出（线 AO 定因路
/// 径）；http(s) 保持 MD 语法式。
fn url_image_form(alt: &str, safe_url: &str) -> String {
    if is_data_url(safe_url) {
        md_image_form(alt, safe_url)
    } else {
        format!("![{}]({})", md_alt(alt), md_url(safe_url))
    }
}

/// 行内降级换行压平：只压 <img> 标签外的换行，
/// 载荷折行（行长有界不变量）不得被压平展开
/// 成单行（线 AO 定因：混排画廊/引用/callout
/// 原子的 blanket replace 展开折行、单行达
/// 数百 KB 至 MB 级）。
fn flatten_inline(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut rest = s;
    loop {
        let lower = rest.to_ascii_lowercase();
        let Some(pos) = lower.find("<img") else {
            out.push_str(&rest.replace('\n', " "));
            return out;
        };
        out.push_str(&rest[..pos].replace('\n', " "));
        // 标签终点：引号感知扫到 '>'。
        let tag = &rest[pos..];
        let mut quote: Option<char> = None;
        let mut end = tag.len();
        for (i, c) in tag.char_indices() {
            match quote {
                Some(q) if c == q => quote = None,
                Some(_) => {}
                None if c == '"' || c == '\'' => quote = Some(c),
                None if c == '>' => {
                    end = i + 1;
                    break;
                }
                _ => {}
            }
        }
        out.push_str(&tag[..end]);
        rest = &tag[end..];
    }
}

/// 单文件 MD 引导资产包阈值（线 AO）：真机
/// 实证 33MB 级单文件 MD 在系统文本预览打不
/// 开/乱码，5MB 级同形态可开；阈值取 10MB
/// （数量级低于实证失效面、高于日常单图文
/// 件），仅作面板引导谓词、非正确性门——超
/// 阈值仍可导出单文件，面板文案引导改资产包。
pub const MD_SINGLE_FILE_BUNDLE_RECOMMEND_BYTES: u64 = 10_000_000;

/// 单文件 MD 体积估算（面板引导单源，双端同
/// 谓词）：递归走块 JSON——fileId 引用按文件
/// 字节 base64 膨胀计（同文件多引用逐次计，
/// 与单文件逐次内嵌同口径）、字符串按字节长
/// 计（源文本 data 图载荷在字符串内同计）。
/// 估算为引导量级、不锁精确值：不变量为加图
/// 严格递增且增量不低于该图 base64 载荷长。
pub fn estimate_single_file_md_bytes(
    doc: &Value,
    file_sizes: &HashMap<String, u64>,
) -> u64 {
    fn walk(v: &Value, sizes: &HashMap<String, u64>, acc: &mut u64) {
        match v {
            Value::Object(map) => {
                for (k, val) in map {
                    if k == "fileId" {
                        if let Some(id) = val.as_str().filter(|s| !s.is_empty()) {
                            if let Some(&size) = sizes.get(id) {
                                let b64 = size.div_ceil(3) * 4;
                                *acc += b64 + b64 / 76 + 64;
                            }
                        }
                    }
                    walk(val, sizes, acc);
                }
            }
            Value::Array(items) => {
                for it in items {
                    walk(it, sizes, acc);
                }
            }
            Value::String(s) => *acc += s.len() as u64,
            _ => {}
        }
    }
    let mut acc = 0u64;
    walk(doc, file_sizes, &mut acc);
    acc
}

/// 面板引导谓词单点：估算超阈值即引导资产包。
pub fn md_recommend_bundle(estimate: u64) -> bool {
    estimate > MD_SINGLE_FILE_BUNDLE_RECOMMEND_BYTES
}

/// 单个附件的 Markdown 图片式（有文件出
/// 内嵌图式、无文件出本地化占位）；卡臂
/// （图文卡）平台侧同消费本点，图片式不双份。
pub fn export_md_image(
    file: Option<&ExportMdFile>,
    fallback_name: Option<&str>,
    labels: &ExportMdLabels,
) -> String {
    export_md_image_with_options(
        file,
        fallback_name,
        labels,
        crate::export_image::ExportImageOptions::default(),
    )
}

/// 带图片选项版（线 AS）：平台卡臂同消费本点，
/// 压缩经 `export_image` 单点（关时逐字节等价）。
pub fn export_md_image_with_options(
    file: Option<&ExportMdFile>,
    fallback_name: Option<&str>,
    labels: &ExportMdLabels,
    image_opts: crate::export_image::ExportImageOptions,
) -> String {
    match file {
        Some(f) => md_image_form(
            &f.name,
            &crate::export_image::recompress_data_url(
                &f.data_url,
                image_opts,
            ),
        ),
        None => match fallback_name {
            Some(n) if !n.is_empty() => {
                labels
                    .image_named
                    .replace("{name}", &md_alt(n))
            }
            _ => labels.image_plain.clone(),
        },
    }
}

struct AssetCollector {
    prefix: String,
    assets: Vec<MdAsset>,
    by_bytes: HashMap<Vec<u8>, usize>,
    by_name: HashMap<String, usize>,
    /// 图片重压缩选项（线 AS）：入表前经单点
    /// 变换，去重与稳定名按变换后字节计。
    image_opts: crate::export_image::ExportImageOptions,
    /// 原字节指纹 → 变换结果缓存（同图多引用
    /// 不重复编解码）。
    image_cache: HashMap<u64, Option<(Vec<u8>, &'static str)>>,
}

impl AssetCollector {
    /// 字节入表回相对引用路径：内容哈希稳定名、
    /// 同字节去重、同名异字节序数消歧。
    fn ref_for_bytes(
        &mut self,
        bytes: Vec<u8>,
        mime_hint: &str,
        name_hint: &str,
    ) -> String {
        if let Some(&idx) = self.by_bytes.get(&bytes) {
            return self.assets[idx].path.clone();
        }
        let (sniff_ext, sniff_mime) =
            crate::md_asset::sniff_image(&bytes)
                .map(|(e, m)| (Some(e), Some(m)))
                .unwrap_or((None, None));
        let mime = sniff_mime
            .map(str::to_string)
            .unwrap_or_else(|| {
                let m = mime_hint
                    .split(';')
                    .next()
                    .unwrap_or("")
                    .trim()
                    .to_ascii_lowercase();
                if m.starts_with("image/") {
                    m
                } else {
                    crate::md_asset::mime_for_ext(
                        &crate::md_asset::file_ext(name_hint),
                    )
                    .to_string()
                }
            });
        let ext = sniff_ext
            .map(str::to_string)
            .or_else(|| {
                crate::md_asset::ext_for_mime(&mime)
                    .map(str::to_string)
            })
            .unwrap_or_else(|| {
                let e = crate::md_asset::file_ext(name_hint);
                let e: String = e
                    .chars()
                    .filter(|c| c.is_ascii_alphanumeric())
                    .take(5)
                    .collect();
                if e.is_empty() {
                    "bin".to_string()
                } else {
                    e
                }
            });
        let stem = format!(
            "img-{:016x}-{}",
            crate::hash::fnv1a_64(&bytes),
            bytes.len()
        );
        let mut name = format!("{stem}.{ext}");
        let mut n = 2;
        while self.by_name.contains_key(&name) {
            name = format!("{stem}-{n}.{ext}");
            n += 1;
        }
        let path = format!("{}{}", self.prefix, name);
        self.by_bytes.insert(bytes.clone(), self.assets.len());
        self.by_name.insert(name.clone(), self.assets.len());
        self.assets.push(MdAsset {
            path: path.clone(),
            name,
            mime,
            bytes,
        });
        path
    }

    fn ref_for_data_url(&mut self, url: &str) -> Option<String> {
        let (mime, bytes) = crate::md_asset::decode_data_url(url)?;
        if crate::md_asset::sniff_image(&bytes).is_none()
            && !mime.starts_with("image/")
        {
            return None;
        }
        // 重压缩单点（线 AS）：命中换压缩字节与
        // MIME 入表（扩展名随嗅探同源），未命中
        // 原字节；缓存按原字节指纹。
        if self.image_opts.compress_enabled() {
            let key = crate::hash::fnv1a_64(&bytes)
                ^ (bytes.len() as u64).rotate_left(32);
            let hit = self
                .image_cache
                .entry(key)
                .or_insert_with(|| {
                    crate::export_image::recompress_image_bytes(
                        &bytes,
                        self.image_opts,
                    )
                })
                .clone();
            if let Some((out, out_mime)) = hit {
                return Some(self.ref_for_bytes(out, out_mime, ""));
            }
        }
        Some(self.ref_for_bytes(bytes, &mime, ""))
    }
}

struct Ctx<'a> {
    files: &'a HashMap<String, ExportMdFile>,
    att_names: &'a HashMap<String, String>,
    labels: &'a ExportMdLabels,
    /// 图片重压缩选项（线 AS，单文件模式发出
    /// 面消费；资产模式由收集器同账）。
    image_opts: crate::export_image::ExportImageOptions,
    /// data URL → 重压缩结果缓存（同图多引用
    /// 不重复编解码）。
    image_cache: RefCell<HashMap<String, String>>,
    assets: Option<RefCell<AssetCollector>>,
}

impl Ctx<'_> {
    fn asset_mode(&self) -> bool {
        self.assets.is_some()
    }

    fn placeholder(&self, name: Option<&str>) -> String {
        match name {
            Some(n) if !n.is_empty() => self
                .labels
                .image_named
                .replace("{name}", &md_alt(n)),
            _ => self.labels.image_plain.clone(),
        }
    }

    /// URL 图式（模式分流）：资产模式下 data: 形
    /// URL 图同入资产表出相对引用（字节可得、包
    /// 内不留内嵌载荷，线 AO 矩阵定因）；解码失
    /// 败回折行式。内嵌模式与 http(s) 走
    /// `url_image_form`。
    /// data URL 经重压缩单点（线 AS，带缓存；
    /// 关时原文直回）。
    fn recompressed_url(&self, url: &str) -> String {
        if !self.image_opts.compress_enabled() || !is_data_url(url) {
            return url.to_string();
        }
        if let Some(hit) = self.image_cache.borrow().get(url) {
            return hit.clone();
        }
        let out = crate::export_image::recompress_data_url(
            url,
            self.image_opts,
        );
        self.image_cache
            .borrow_mut()
            .insert(url.to_string(), out.clone());
        out
    }

    fn url_image_form_ctx(&self, alt: &str, safe_url: &str) -> String {
        if let Some(collector) = &self.assets {
            if is_data_url(safe_url) {
                if let Some(p) = collector
                    .borrow_mut()
                    .ref_for_data_url(safe_url)
                {
                    return format!(
                        "![{}]({})",
                        md_alt(alt),
                        md_url(&p)
                    );
                }
            }
        }
        url_image_form(alt, &self.recompressed_url(safe_url))
    }

    /// 文件图片式（模式分流单点）：内嵌模式走既有
    /// `md_image_form`；资产模式 data 图入表出相对
    /// 引用、URL 图保持 URL、坏 data 出占位。
    fn file_image_form(
        &self,
        alt: &str,
        file: &ExportMdFile,
        fallback_name: Option<&str>,
    ) -> String {
        let Some(collector) = &self.assets else {
            return md_image_form(
                alt,
                &self.recompressed_url(&file.data_url),
            );
        };
        let is_data = file
            .data_url
            .get(..5)
            .is_some_and(|p| p.eq_ignore_ascii_case("data:"));
        if is_data {
            let path = collector
                .borrow_mut()
                .ref_for_data_url(&file.data_url);
            return match path {
                Some(p) => {
                    format!("![{}]({})", md_alt(alt), md_url(&p))
                }
                None => self.placeholder(
                    fallback_name.or(Some(file.name.as_str())),
                ),
            };
        }
        let safe = safe_image_url(&file.data_url);
        if !safe.is_empty() {
            return url_image_form(alt, &safe);
        }
        self.placeholder(fallback_name.or(Some(file.name.as_str())))
    }

    fn export_image(
        &self,
        file: Option<&ExportMdFile>,
        fallback_name: Option<&str>,
    ) -> String {
        match file {
            Some(f) => {
                self.file_image_form(&f.name, f, fallback_name)
            }
            None => self.placeholder(fallback_name),
        }
    }
}

fn block_type(node: &Value) -> &str {
    node.get("type")
        .and_then(Value::as_str)
        .unwrap_or("paragraph")
}

fn attrs<'a>(node: &'a Value) -> Option<&'a Value> {
    node.get("attrs")
}

fn attr_str<'a>(node: &'a Value, key: &str) -> Option<&'a str> {
    attrs(node)?.get(key)?.as_str()
}

fn top_str<'a>(node: &'a Value, key: &str) -> Option<&'a str> {
    node.get(key)?.as_str()
}

/// 块的附件 id（只认 `attrs.fileId`、空串视为无，
/// 与双端现行读面一致）。
fn file_id(node: &Value) -> Option<&str> {
    attr_str(node, "fileId").filter(|s| !s.is_empty())
}

/// 节点纯文本（自身 text + 子节点递归拼接）。
fn plain_text(node: &Value) -> String {
    let mut out = String::new();
    if let Some(t) = top_str(node, "text") {
        out.push_str(t);
    }
    if let Some(kids) = node.get("children").and_then(Value::as_array) {
        for k in kids {
            out.push_str(&plain_text(k));
        }
    }
    out
}

fn block_md(node: &Value, ctx: &Ctx) -> String {
    match block_type(node) {
        "heading" => {
            let lv = heading_level(node).clamp(1, 6);
            format!(
                "{} {}",
                "#".repeat(lv as usize),
                block_inline_md(node, ctx)
            )
        }
        "todo" => {
            let checked = attrs(node)
                .and_then(|a| a.get("checked"))
                .and_then(Value::as_bool)
                .unwrap_or(false);
            format!(
                "- [{}] {}",
                if checked { "x" } else { " " },
                block_inline_md(node, ctx)
            )
        }
        "quote" => md_quote_lines(&block_inline_md(node, ctx)),
        "divider" => "---".to_string(),
        "decorative_divider" => match attr_str(node, "text") {
            Some(t) if !t.is_empty() => format!("---{t}---"),
            _ => {
                let text = plain_text(node);
                if text.is_empty() {
                    "---".to_string()
                } else {
                    text
                }
            }
        },
        "bulleted-list" | "numbered-list" => {
            let mut out = String::new();
            list_md(
                node,
                ctx,
                block_type(node) == "numbered-list",
                "",
                &mut out,
            );
            while out.ends_with('\n') {
                out.pop();
            }
            out
        }
        // 块级图片与原子图片共用同一图片链：
        // 文件 → URL 白名单 → 本地化占位。旧块臂
        // 只认 fileId，存量 URL 图片块在单文件与
        // 资产包两出口都会丢图出占位（191 固定包
        // md_bundle_url_kept 定因）。
        "image" => image_node_md(node, ctx),
        "gallery" => gallery_md(node, ctx),
        "attachment" => {
            let fid = file_id(node);
            let file = fid.and_then(|id| ctx.files.get(id));
            match file {
                Some(f) if f.mime.starts_with("image/") => {
                    ctx.export_image(Some(f), None)
                }
                _ => format!("📎 {}", att_name(node, ctx)),
            }
        }
        "video" => video_md(node, ctx),
        ty if is_export_md_card_block(ty) => {
            card_block_md(node, ctx)
        }
        // 块级公式 typed 形（mathBlock 落块）：出
        // $$ 围栏保公式语义（裸 tex 直出会丢定界
        // 符、回读成普通文本）；内文已带 $$ 定界
        // 的存量形不叠围栏。
        "mathBlock" => {
            let tex = plain_text(node);
            let tex = tex.trim();
            if tex.is_empty() {
                String::new()
            } else if tex.starts_with("$$") && tex.ends_with("$$") {
                tex.to_string()
            } else {
                format!("$${tex}$$")
            }
        }
        "codeBlock" => {
            let text = plain_text(node);
            let fence = md_fence(&text);
            // 语言随围栏开行（attrs.lang 归一单源；
            // 无语言恒旧形，导入 parse 回字段往返）。
            let lang = crate::inline_atom::normalize_code_lang(
                attr_str(node, "lang"),
            )
            .unwrap_or_default();
            format!("{fence}{lang}\n{text}\n{fence}")
        }
        "callout" => {
            let variant = callout_variant(node).to_uppercase();
            format!(
                "> [!{variant}]\n{}",
                md_quote_lines(&block_inline_md(node, ctx))
            )
        }
        // paragraph 独占原子：出块级标准形（线
        // AE2）；含存 MD 源码的段/未知块行内折回
        // 即 MD 源形（无标记时恒等原文）。
        "paragraph" => match sole_atom(node) {
            Some(atom) => block_atom_md(atom, ctx),
            None => block_inline_md(node, ctx),
        },
        _ => block_inline_md(node, ctx),
    }
}

/// MD 卡臂单源（下沉 A，见模块头统一账）：图文
/// 卡图片式走 `export_md_image`、说明走标签模
/// 板；带 fileId 且文件在表的 musicCard 是音频
/// 附件文件行（`📎 名`，与 attachment 非图片
/// 形同口径）；链接/音乐卡 http(s) 出链接式
/// （标签 meta.title→meta.name→URL、`\[]`
/// 转义），非 http(s) 回落行内折回保标记；
/// embedCard 行内折回。
fn card_block_md(node: &Value, ctx: &Ctx) -> String {
    match block_type(node) {
        "imgTextCard" | "imageTextRow" => {
            let fid = file_id(node);
            // 图片链与 HTML 臂同序：文件 → URL 白名
            // 单图 → 本地化占位（URL 回退下沉 A 只
            // 补了 HTML 臂，MD 臂跨端存量 URL 图
            // 曾丢图出占位，线 AE 补齐）。
            let img = match fid.and_then(|id| ctx.files.get(id)) {
                Some(f) => ctx.export_image(Some(f), None),
                None => {
                    let raw_url = attr_str(node, "url")
                        .or_else(|| attr_str(node, "src"))
                        .unwrap_or("");
                    let safe = safe_image_url(raw_url);
                    if safe.is_empty() {
                        ctx.export_image(
                            None,
                            fid.and_then(|id| {
                                ctx.att_names.get(id)
                            })
                            .map(String::as_str),
                        )
                    } else {
                        ctx.url_image_form_ctx(&ctx.labels.img_alt, &safe)
                    }
                }
            };
            let caption = plain_text(node);
            let caption = caption.trim();
            if caption.is_empty() {
                img
            } else if ctx.labels.caption.is_empty() {
                // 标签模板缺失（旧注入面）：说明原文
                // 直出、不丢字（平台现行注入恒带模板）。
                format!("{img}\n\n{caption}")
            } else {
                format!(
                    "{img}\n\n{}",
                    ctx.labels.caption.replace("{caption}", caption)
                )
            }
        }
        // 带 fileId 的 musicCard 恒音频附件文件行
        // （编辑页文件行同判）：文件字节缺失时名
        // 走附件名回退链（清单名在位不丢），不得
        // 落链接臂——无 URL 时链接臂回落行内折回
        // 为空、整块消失（线 AE 定因）。
        "musicCard" if file_id(node).is_some() => {
            format!("📎 {}", att_name(node, ctx))
        }
        "link-card" | "musicCard" => {
            let url = top_str(node, "url").unwrap_or("").trim();
            if !(url.starts_with("http://")
                || url.starts_with("https://"))
            {
                return block_inline_md(node, ctx);
            }
            let meta = node.get("meta");
            let mget = |k: &str| {
                meta.and_then(|m| m.get(k))
                    .and_then(Value::as_str)
                    .unwrap_or("")
            };
            let label = {
                let t = mget("title");
                if !t.is_empty() {
                    t
                } else {
                    let n = mget("name");
                    if !n.is_empty() {
                        n
                    } else {
                        url
                    }
                }
            }
            .replace('\\', "\\\\")
            .replace('[', "\\[")
            .replace(']', "\\]");
            format!("[{}]({})", label, md_url(url))
        }
        _ => block_inline_md(node, ctx),
    }
}

/// heading 层级（Web 口径）：`attrs.level` 缺失/
/// 非法（<1）回退 2；钳制在消费点（1..6）。
fn heading_level(node: &Value) -> i64 {
    let lv = attrs(node)
        .and_then(|a| a.get("level"))
        .and_then(|v| {
            v.as_i64()
                .or_else(|| v.as_f64().map(|f| f as i64))
        })
        .unwrap_or(2);
    if lv < 1 {
        2
    } else {
        lv
    }
}

/// callout 变体归一（白名单外/缺失落 note）。
fn callout_variant(node: &Value) -> &'static str {
    crate::inline_atom::normalize_callout_variant(
        top_str(node, "calloutType")
            .or_else(|| attr_str(node, "calloutType")),
    )
}

fn gallery_items_md(node: &Value, ctx: &Ctx) -> Vec<String> {
    let items = attrs(node)
        .and_then(|a| a.get("items"))
        .and_then(Value::as_array);
    let Some(items) = items else {
        return Vec::new();
    };
    items
        .iter()
        .filter_map(|item| {
            if let Some(fid) = item
                .get("fileId")
                .and_then(Value::as_str)
                .filter(|s| !s.is_empty())
            {
                return Some(ctx.export_image(
                    ctx.files.get(fid),
                    ctx.att_names.get(fid).map(String::as_str),
                ));
            }
            let url = item
                .get("url")
                .and_then(Value::as_str)
                .filter(|s| !s.is_empty())?;
            let safe = safe_image_url(url);
            Some(if safe.is_empty() {
                ctx.labels
                    .image_named
                    .replace("{name}", &ctx.labels.img_alt)
            } else {
                ctx.url_image_form_ctx(&ctx.labels.img_alt, &safe)
            })
        })
        .collect()
}

fn gallery_md(node: &Value, ctx: &Ctx) -> String {
    gallery_items_md(node, ctx).join("\n")
}

/// 附件显示名回退链（超集序，见模块头裁定）。
fn att_name(node: &Value, ctx: &Ctx) -> String {
    let fid = file_id(node);
    fid.and_then(|id| ctx.files.get(id))
        .map(|f| f.name.clone())
        .or_else(|| {
            fid.and_then(|id| ctx.att_names.get(id).cloned())
        })
        .or_else(|| top_str(node, "name").map(str::to_string))
        .or_else(|| attr_str(node, "name").map(str::to_string))
        .unwrap_or_else(|| ctx.labels.att_name.clone())
}

/// video 臂（Web 口径，见模块头裁定）。
fn video_md(node: &Value, ctx: &Ctx) -> String {
    let fid = file_id(node);
    let file = fid.and_then(|id| ctx.files.get(id));
    let raw_url = top_str(node, "url")
        .or_else(|| attr_str(node, "url"))
        .or_else(|| attr_str(node, "src"))
        .unwrap_or("");
    // URL 门走已落 core safe_http_only_url（A6）：
    // trim + 大小写不敏感 http(s) + 混淆串拒绝。
    let url = safe_http_only_url(raw_url);
    if file.is_none() && !url.is_empty() {
        let label = top_str(node, "name")
            .filter(|s| !s.is_empty())
            .unwrap_or(&url)
            .replace('\\', "\\\\")
            .replace('[', "\\[")
            .replace(']', "\\]");
        format!("[{}]({})", label, md_url(&url))
    } else {
        format!("📎 {}", att_name(node, ctx))
    }
}

/// 真实列表节点的 Markdown（嵌套按深度缩进 2
/// 空格；有序编号以本节点 `attrs.start` 为初始
/// 计数、非法按 1，嵌套子列表各用自身 start）。
fn list_md(
    node: &Value,
    ctx: &Ctx,
    ordered: bool,
    indent: &str,
    out: &mut String,
) {
    let Some(items) =
        node.get("children").and_then(Value::as_array)
    else {
        return;
    };
    let start = attrs(node)
        .and_then(|a| a.get("start"))
        .and_then(|v| {
            v.as_u64()
                .or_else(|| {
                    v.as_i64()
                        .filter(|&s| s >= 1)
                        .map(|s| s as u64)
                })
                .filter(|&s| s >= 1)
        })
        .unwrap_or(1);
    for (i, item) in items.iter().enumerate() {
        let mark = if ordered {
            format!("{}.", start + i as u64)
        } else {
            "-".to_string()
        };
        out.push_str(&format!(
            "{}{} {}\n",
            indent,
            mark,
            list_item_md(item, ctx)
        ));
        // 子列表缩进认本项标记宽+1 空格（线
        // AL：有序标记 "3." 宽 3，固定 2 空格
        // 使子项被解析为同级续号）。
        let child_indent =
            format!("{}{}", indent, " ".repeat(mark.len() + 1));
        if let Some(subs) =
            item.get("children").and_then(Value::as_array)
        {
            for s in subs {
                match block_type(s) {
                    "bulleted-list" => {
                        list_md(s, ctx, false, &child_indent, out)
                    }
                    "numbered-list" => {
                        list_md(s, ctx, true, &child_indent, out)
                    }
                    _ => {}
                }
            }
        }
    }
}

/// 列表项自身行内内容的 MD 源形（子列表不在本
/// 行内、由 `list_md` 递归单独成行）。
fn list_item_md(item: &Value, ctx: &Ctx) -> String {
    let mut out = String::new();
    if item.get("text").is_some() {
        inline_node_md(item, ctx, false, &mut out);
    }
    if let Some(kids) =
        item.get("children").and_then(Value::as_array)
    {
        for k in kids {
            if matches!(
                block_type(k),
                "bulleted-list" | "numbered-list"
            ) {
                continue;
            }
            inline_node_md(k, ctx, false, &mut out);
        }
    }
    out
}

/// 块的行内面 MD 源形：自身 text（带本节点标记）
/// + 子节点逐个折回。
fn block_inline_md(node: &Value, ctx: &Ctx) -> String {
    let mut out = String::new();
    if node.get("text").is_some() {
        inline_node_md(node, ctx, false, &mut out);
    }
    if let Some(kids) =
        node.get("children").and_then(Value::as_array)
    {
        for k in kids {
            inline_node_md(k, ctx, false, &mut out);
        }
    }
    out
}

/// 段落独占原子判定：children 恰一原子节点、
/// 余者皆空白文本（自身 text 空）时回该原子。
/// 独占原子出块级标准 MD 形（引用/标注/围栏/
/// 标题/任务/列表/公式/分隔/媒体各归其块形，
/// 外部渲染与回读解析双通）。
fn sole_atom<'a>(node: &'a Value) -> Option<&'a Value> {
    if top_str(node, "text").is_some_and(|t| !t.trim().is_empty()) {
        return None;
    }
    let kids = node.get("children").and_then(Value::as_array)?;
    let mut atom: Option<&Value> = None;
    for k in kids {
        if k.get("type").is_some()
            && crate::inline_atom::is_inline_atom_type(block_type(k))
        {
            if atom.is_some() {
                return None;
            }
            atom = Some(k);
        } else if k.get("text").is_some()
            && k.get("type").is_none()
            && top_str(k, "text").is_some_and(|t| t.trim().is_empty())
        {
            continue;
        } else {
            return None;
        }
    }
    atom
}

/// 图片节点式（块级 image、image 原子与图文行
/// 共用链）：文件 → URL 白名单 → 本地化占位；
/// caption 在位作 alt（编辑面说明字不丢、转义
/// 走 md_alt 单源）。
fn image_node_md(node: &Value, ctx: &Ctx) -> String {
    let fid = file_id(node);
    let caption = top_str(node, "caption")
        .filter(|c| !c.trim().is_empty())
        .map(|c| c.to_string());
    if let Some(f) = fid.and_then(|id| ctx.files.get(id)) {
        return match caption {
            Some(c) => ctx.file_image_form(&c, f, Some(&c)),
            None => ctx.export_image(Some(f), None),
        };
    }
    let raw_url = attr_str(node, "url")
        .or_else(|| attr_str(node, "src"))
        .or_else(|| top_str(node, "url"))
        .unwrap_or("");
    let safe = safe_image_url(raw_url);
    if !safe.is_empty() {
        let alt = caption.unwrap_or_else(|| ctx.labels.img_alt.clone());
        return ctx.url_image_form_ctx(&alt, &safe);
    }
    match caption {
        // 标签形经 placeholder 单源（内含 md_alt
        // 转义，AE2 锁 ]] 与反斜杠回读不丢）。
        Some(c) => ctx.placeholder(Some(&c)),
        None => ctx.export_image(
            None,
            fid.and_then(|id| ctx.att_names.get(id))
                .map(String::as_str),
        ),
    }
}

/// 独占原子块级标准形（线 AE2：原扩展语法
/// `[[moment-…]]` 外部工具恒字面不可用，用户
/// 2026-12-18 实报改判标准形；导入侧扩展语法
/// 解析保留、旧导出文件回读不破）。
fn block_atom_md(node: &Value, ctx: &Ctx) -> String {
    match block_type(node) {
        "quote" => md_quote_lines(&block_inline_md(node, ctx)),
        "callout" => {
            let variant =
                callout_variant(node).to_uppercase();
            let inner = block_inline_md(node, ctx);
            if inner.trim().is_empty() {
                format!("> [!{variant}]")
            } else {
                format!(
                    "> [!{variant}]\n{}",
                    md_quote_lines(&inner)
                )
            }
        }
        "codeBlock" => {
            let text = plain_text(node);
            let fence = md_fence(&text);
            let lang =
                crate::inline_atom::normalize_code_lang(
                    attr_str(node, "lang"),
                )
                .unwrap_or_default();
            format!("{fence}{lang}\n{text}\n{fence}")
        }
        "heading" => {
            let lv = heading_level(node).clamp(1, 6);
            format!(
                "{} {}",
                "#".repeat(lv as usize),
                block_inline_md(node, ctx)
            )
        }
        "todo" => {
            let checked = attrs(node)
                .and_then(|a| a.get("checked"))
                .and_then(Value::as_bool)
                .unwrap_or(false);
            format!(
                "- [{}] {}",
                if checked { "x" } else { " " },
                block_inline_md(node, ctx)
            )
        }
        "bulleted-list" | "numbered-list" => {
            let mut out = String::new();
            list_md(
                node,
                ctx,
                block_type(node) == "numbered-list",
                "",
                &mut out,
            );
            while out.ends_with('\n') {
                out.pop();
            }
            out
        }
        "mathBlock" => {
            let tex = plain_text(node);
            let tex = tex.trim();
            if tex.is_empty() {
                String::new()
            } else if tex.starts_with("$$") && tex.ends_with("$$") {
                tex.to_string()
            } else {
                format!("$${tex}$$")
            }
        }
        "formula" => {
            let tex = plain_text(node);
            let tex = tex.trim();
            if tex.is_empty() {
                String::new()
            } else {
                format!("${tex}$")
            }
        }
        "divider" => "---".to_string(),
        "image" => image_node_md(node, ctx),
        "gallery" => gallery_md(node, ctx),
        "imageTextRow" => card_block_md(node, ctx),
        _ => block_inline_md(node, ctx),
    }
}

/// 列表原子行内降级：逐项 `• 项`（子项 `◦ 项`）
/// 以 `；` 连接、项序与嵌套序守恒。
fn list_atom_inline_md(node: &Value, ctx: &Ctx) -> String {
    fn collect(
        node: &Value,
        ctx: &Ctx,
        depth: usize,
        out: &mut Vec<String>,
    ) {
        let Some(items) =
            node.get("children").and_then(Value::as_array)
        else {
            return;
        };
        let ordered = block_type(node) == "numbered-list";
        let start = attrs(node)
            .and_then(|a| a.get("start"))
            .and_then(Value::as_u64)
            .filter(|&s| s >= 1)
            .unwrap_or(1);
        for (i, item) in items.iter().enumerate() {
            let mark = if ordered {
                format!("{}.", start + i as u64)
            } else if depth == 0 {
                "•".to_string()
            } else {
                "◦".to_string()
            };
            out.push(format!(
                "{mark} {}",
                list_item_md(item, ctx)
            ));
            if let Some(kids) =
                item.get("children").and_then(Value::as_array)
            {
                for k in kids {
                    if matches!(
                        block_type(k),
                        "bulleted-list" | "numbered-list"
                    ) {
                        collect(k, ctx, depth + 1, out);
                    }
                }
            }
        }
    }
    let mut parts = Vec::new();
    collect(node, ctx, 0, &mut parts);
    parts.join("；")
}

/// 混排原子行内标准降级（线 AE2）：引用出中文
/// 引号、callout 出粗体标题领起、代码出行内码
/// 段、标题出粗体、待办出勾选字形、公式出
/// $…$、分隔出破折、媒体出图片式——内容与
/// 字段全在、外部渲染可见、回读解析成文。
fn inline_atom_md(node: &Value, ctx: &Ctx) -> String {
    match block_type(node) {
        "quote" => {
            format!(
                "“{}”",
                flatten_inline(&block_inline_md(node, ctx))
            )
        }
        "callout" => {
            let title = callout_title(
                ctx.labels,
                callout_variant(node),
            );
            let inner =
                flatten_inline(&block_inline_md(node, ctx));
            if inner.trim().is_empty() {
                format!("**{title}**")
            } else {
                format!("**{title}** {inner}")
            }
        }
        "codeBlock" => md_wrap_marks(
            &plain_text(node),
            false,
            false,
            false,
            true,
        ),
        "heading" => {
            let inner = block_inline_md(node, ctx);
            // 内文已整段粗体时不叠包裹（**** 形
            // 外部渲染虽成粗体但源形不可读）。
            if inner.starts_with("**")
                && inner.ends_with("**")
                && inner.len() > 4
            {
                inner
            } else {
                format!("**{inner}**")
            }
        }
        "todo" => {
            let checked = attrs(node)
                .and_then(|a| a.get("checked"))
                .and_then(Value::as_bool)
                .unwrap_or(false);
            format!(
                "{} {}",
                if checked { "☑" } else { "☐" },
                block_inline_md(node, ctx)
            )
        }
        "bulleted-list" | "numbered-list" => {
            list_atom_inline_md(node, ctx)
        }
        "formula" => {
            let tex = plain_text(node);
            let tex = tex.trim();
            if tex.is_empty() {
                String::new()
            } else {
                format!("${tex}$")
            }
        }
        "mathBlock" => {
            let tex = plain_text(node);
            let tex = tex.trim();
            if tex.is_empty() {
                String::new()
            } else {
                format!("$${tex}$$")
            }
        }
        "divider" => "—".to_string(),
        "image" => image_node_md(node, ctx),
        // 画廊行内形：项间空格连接、各图载荷折行
        // 原样保留（blanket 压平展开折行成单行，
        // 线 AO 定因）。
        "gallery" => gallery_items_md(node, ctx).join(" "),
        "imageTextRow" => {
            let img = image_node_md(node, ctx);
            let caption = plain_text(node);
            let caption = caption.trim();
            if caption.is_empty() {
                img
            } else {
                format!("{img} {caption}")
            }
        }
        _ => block_inline_md(node, ctx),
    }
}

/// 行内节点 → MD 源形（`in_link` 时文本按链接
/// 文字口径转义）。链接节点三面 URL 来源全认；
/// 文本段带 `_link` 私有键（iOS runs 形）同按
/// 链接包裹。
fn inline_node_md(node: &Value, ctx: &Ctx, in_link: bool, out: &mut String) {
    // 行内原子（白名单全型嵌段落 children）：出
    // 标准 MD 降级面（线 AE2，用户 2026-12-18
    // 实报原扩展语法外部不可用改判；独占原子由
    // block_md 段落臂出块级形、混排在此行内
    // 降级）。导入侧扩展语法解析保留、旧导出
    // 文件回读不破（inline_atom 单源不动）。
    if node.get("type").is_some()
        && crate::inline_atom::is_inline_atom_type(block_type(node))
    {
        out.push_str(&inline_atom_md(node, ctx));
        return;
    }
    if block_type(node) == "link" && node.get("type").is_some() {
        let url = top_str(node, "url")
            .or_else(|| attr_str(node, "href"))
            .or_else(|| attr_str(node, "url"))
            .unwrap_or("");
        out.push('[');
        if node.get("text").is_some() {
            text_run_md(node, ctx, true, out);
        }
        if let Some(kids) =
            node.get("children").and_then(Value::as_array)
        {
            for k in kids {
                inline_node_md(k, ctx, true, out);
            }
        }
        out.push_str("](");
        if url.contains([')', ' ', '\t', '\n']) {
            out.push('<');
            out.push_str(url);
            out.push('>');
        } else {
            out.push_str(url);
        }
        out.push(')');
        return;
    }
    if let Some(tex) = top_str(node, "mathTex") {
        let src = format!("${tex}$");
        out.push_str(&if in_link {
            md_link_text(&src)
        } else {
            src
        });
        return;
    }
    if node.get("text").is_some() {
        if let Some(link) = top_str(node, "_link") {
            let mut label = String::new();
            text_run_md(node, ctx, true, &mut label);
            out.push('[');
            out.push_str(&label);
            out.push_str("](");
            if link.contains([')', ' ', '\t', '\n']) {
                out.push('<');
                out.push_str(link);
                out.push('>');
            } else {
                out.push_str(link);
            }
            out.push(')');
            return;
        }
        text_run_md(node, ctx, in_link, out);
        return;
    }
    if let Some(kids) =
        node.get("children").and_then(Value::as_array)
    {
        for k in kids {
            inline_node_md(k, ctx, in_link, out);
        }
    }
}

/// 源文本 data 图改写模式：资产模式换相对引用
/// （线 AM）；折行模式换折行 <img> 形（线 AO
/// 单文件文档级收口，defs 为预收集的引用式
/// data 定义表 label→URL）。
enum DataImgRewrite<'a> {
    Asset(&'a RefCell<AssetCollector>),
    Wrap(
        &'a HashMap<String, String>,
        crate::export_image::ExportImageOptions,
    ),
}

/// MD 源文本内 `data:` 图片外部化（资产模式）：
/// 扫描 `![alt](data:…)`、引用式定义与
/// `<img src="data:…">`，命中且严格解码成功者
/// 换相对引用；围栏代码与行内代码段跳过、转义
/// 尊重、坏串保留原文。
fn rewrite_data_images_in_source(text: &str, ctx: &Ctx) -> String {
    let Some(collector) = &ctx.assets else {
        return text.to_string();
    };
    rewrite_data_images(text, &DataImgRewrite::Asset(collector))
}

/// 单文件文档级 data 图折行收口（线 AO）：源
/// 文本行内式/<img>/引用式三形同走折行单源；
/// 引用式定义预收集后在使用点出 <img>、定义
/// 行删除（定义 dest 无折行合法形，留定义即
/// 单行数 MB 漏网）。围栏/行内代码内保留原文。
fn wrap_data_images_in_document(
    text: &str,
    image_opts: crate::export_image::ExportImageOptions,
) -> String {
    if !text.to_ascii_lowercase().contains("data:") {
        return text.to_string();
    }
    let defs = collect_data_link_defs(text);
    rewrite_data_images(
        text,
        &DataImgRewrite::Wrap(&defs, image_opts),
    )
}

/// 引用标签归一（CommonMark 标签匹配口径：首尾
/// 空白剥、内部空白串折一空格、大小写不敏感）。
fn normalize_link_label(raw: &str) -> String {
    raw.split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
        .to_lowercase()
}

/// 预收集引用式 data 定义（围栏内不收）：行首
/// `[label]: data:…`（尖括号形同认）。
fn collect_data_link_defs(text: &str) -> HashMap<String, String> {
    let mut defs = HashMap::new();
    let mut fence: Option<(char, usize)> = None;
    for line in text.lines() {
        let trimmed = line.trim_start_matches(' ');
        let indent = line.len() - trimmed.len();
        if indent <= 3 {
            if let Some(fc) = trimmed.chars().next() {
                if fc == '`' || fc == '~' {
                    let run = trimmed.chars().take_while(|c| *c == fc).count();
                    if run >= 3 {
                        match fence {
                            None => fence = Some((fc, run)),
                            Some((fch, flen)) if fch == fc && run >= flen => {
                                fence = None;
                            }
                            _ => {}
                        }
                        continue;
                    }
                }
            }
        }
        if fence.is_some() || indent > 3 {
            continue;
        }
        let chars: Vec<(usize, char)> = line.char_indices().collect();
        if let Some((label, dest, _)) = parse_link_def(line, &chars, 0) {
            if is_data_url(&dest) {
                defs.entry(normalize_link_label(&label)).or_insert(dest);
            }
        }
    }
    defs
}

fn rewrite_data_images(text: &str, mode: &DataImgRewrite) -> String {
    let chars: Vec<(usize, char)> = text.char_indices().collect();
    let mut out = String::with_capacity(text.len());
    let mut i = 0usize;
    let mut fence: Option<(char, usize)> = None;
    let byte_at = |idx: usize| -> usize {
        chars.get(idx).map(|(b, _)| *b).unwrap_or(text.len())
    };
    let slice = |a: usize, b: usize| -> &str {
        &text[byte_at(a)..byte_at(b)]
    };
    while i < chars.len() {
        let at_line_start =
            i == 0 || chars[i - 1].1 == '\n';
        if at_line_start {
            // 行级围栏判定与引用定义处理。
            let mut j = i;
            let mut spaces = 0;
            while j < chars.len() && chars[j].1 == ' ' && spaces < 4 {
                j += 1;
                spaces += 1;
            }
            if spaces <= 3 && j < chars.len() {
                let fc = chars[j].1;
                if fc == '`' || fc == '~' {
                    let mut k = j;
                    while k < chars.len() && chars[k].1 == fc {
                        k += 1;
                    }
                    if k - j >= 3 {
                        match fence {
                            None => fence = Some((fc, k - j)),
                            Some((fch, flen))
                                if fch == fc && k - j >= flen =>
                            {
                                fence = None;
                            }
                            _ => {}
                        }
                        let mut eol = k;
                        while eol < chars.len() && chars[eol].1 != '\n' {
                            eol += 1;
                        }
                        out.push_str(slice(i, eol));
                        i = eol;
                        continue;
                    }
                }
            }
            if fence.is_some() {
                let mut eol = i;
                while eol < chars.len() && chars[eol].1 != '\n' {
                    eol += 1;
                }
                out.push_str(slice(i, eol));
                i = eol;
                continue;
            }
            match mode {
                DataImgRewrite::Asset(collector) => {
                    if let Some((end, replaced)) =
                        try_rewrite_link_def(text, &chars, i, collector)
                    {
                        out.push_str(&replaced);
                        i = end;
                        continue;
                    }
                }
                DataImgRewrite::Wrap(defs, _) => {
                    // 已收集的 data 定义行整行删除（使
                    // 用点出折行 <img>）；非 data 定义
                    // 原样保留。
                    if let Some((label, dest, _)) =
                        parse_link_def(text, &chars, i)
                    {
                        if is_data_url(&dest)
                            && defs.contains_key(
                                &normalize_link_label(&label),
                            )
                        {
                            let mut eol = i;
                            while eol < chars.len()
                                && chars[eol].1 != '\n'
                            {
                                eol += 1;
                            }
                            i = eol;
                            continue;
                        }
                    }
                }
            }
        }
        let c = chars[i].1;
        if c == '\\' {
            out.push(c);
            if i + 1 < chars.len() {
                out.push(chars[i + 1].1);
                i += 2;
            } else {
                i += 1;
            }
            continue;
        }
        if c == '`' {
            let mut j = i;
            while j < chars.len() && chars[j].1 == '`' {
                j += 1;
            }
            let run = j - i;
            let mut k = j;
            let mut close: Option<usize> = None;
            while k < chars.len() {
                if chars[k].1 == '`' {
                    let mut m = k;
                    while m < chars.len() && chars[m].1 == '`' {
                        m += 1;
                    }
                    if m - k == run {
                        close = Some(m);
                        break;
                    }
                    k = m;
                } else {
                    k += 1;
                }
            }
            let end = close.unwrap_or(j);
            out.push_str(slice(i, end));
            i = end;
            continue;
        }
        if c == '!' && i + 1 < chars.len() && chars[i + 1].1 == '[' {
            let hit = match mode {
                DataImgRewrite::Asset(collector) => {
                    try_rewrite_inline_image(text, &chars, i, collector)
                }
                DataImgRewrite::Wrap(defs, opts) => {
                    try_rewrite_image_wrap(text, &chars, i, defs, *opts)
                }
            };
            if let Some((end, replaced)) = hit {
                out.push_str(&replaced);
                i = end;
                continue;
            }
        }
        if c == '<' {
            if let Some((end, replaced)) =
                try_rewrite_img_tag(text, &chars, i, mode)
            {
                out.push_str(&replaced);
                i = end;
                continue;
            }
        }
        out.push(c);
        i += 1;
    }
    out
}

fn char_byte(chars: &[(usize, char)], text: &str, idx: usize) -> usize {
    chars.get(idx).map(|(b, _)| *b).unwrap_or(text.len())
}

/// 解析 `(dest "title")` 的 dest 区：回
/// (dest 起, dest 止, 括号后位置)；dest 为
/// `data:` 且解码成功时由调用方替换 dest 区。
fn parse_link_dest(
    text: &str,
    chars: &[(usize, char)],
    open: usize,
) -> Option<(usize, usize, usize)> {
    let mut j = open + 1;
    while j < chars.len()
        && matches!(chars[j].1, ' ' | '\t' | '\n' | '\r')
    {
        j += 1;
    }
    if j >= chars.len() {
        return None;
    }
    let (dest_start, dest_end, mut after) = if chars[j].1 == '<' {
        let start = j + 1;
        let mut k = start;
        while k < chars.len() && chars[k].1 != '>' {
            if chars[k].1 == '\n' || chars[k].1 == '<' {
                return None;
            }
            k += 1;
        }
        if k >= chars.len() {
            return None;
        }
        (start, k, k + 1)
    } else {
        let start = j;
        let mut depth = 0i32;
        let mut k = j;
        let mut dest_end = j;
        while k < chars.len() {
            let ch = chars[k].1;
            if ch == '\\' {
                k += 2;
                continue;
            }
            if ch == '(' {
                depth += 1;
            } else if ch == ')' {
                if depth == 0 {
                    break;
                }
                depth -= 1;
            } else if ch.is_whitespace() && depth == 0 {
                dest_end = k;
                break;
            }
            k += 1;
            dest_end = k;
        }
        (start, dest_end, k)
    };
    let mut depth = 0i32;
    while after < chars.len() {
        let ch = chars[after].1;
        if ch == '\\' {
            after += 2;
            continue;
        }
        if ch == '(' {
            depth += 1;
        } else if ch == ')' {
            if depth == 0 {
                return Some((dest_start, dest_end, after + 1));
            }
            depth -= 1;
        }
        after += 1;
    }
    let _ = text;
    None
}

fn try_rewrite_inline_image(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
    collector: &RefCell<AssetCollector>,
) -> Option<(usize, String)> {
    let mut depth = 0i32;
    let mut j = start + 1;
    while j < chars.len() {
        let ch = chars[j].1;
        if ch == '\\' {
            j += 2;
            continue;
        }
        if ch == '[' {
            depth += 1;
        } else if ch == ']' {
            depth -= 1;
            if depth == 0 {
                break;
            }
        }
        j += 1;
    }
    if j >= chars.len() || depth != 0 {
        return None;
    }
    if j + 1 >= chars.len() || chars[j + 1].1 != '(' {
        return None;
    }
    let (ds, de, end) = parse_link_dest(text, chars, j + 1)?;
    let dest = &text[char_byte(chars, text, ds)..char_byte(chars, text, de)];
    if !dest
        .get(..5)
        .is_some_and(|p| p.eq_ignore_ascii_case("data:"))
    {
        return None;
    }
    let path = collector.borrow_mut().ref_for_data_url(dest)?;
    let mut replaced = String::new();
    replaced.push_str(
        &text[char_byte(chars, text, start)..char_byte(chars, text, ds)],
    );
    replaced.push_str(&path);
    replaced.push_str(
        &text[char_byte(chars, text, de)..char_byte(chars, text, end)],
    );
    Some((end, replaced))
}

/// 引用定义解析单点：行首 `[label]: dest` 回
/// (label 原文, dest 原文, dest 后位置)；dest
/// 区字节界经 char 索引回算由调用方取。
fn parse_link_def(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
) -> Option<(String, String, usize)> {
    let (label, ds, de, after) = parse_link_def_span(text, chars, start)?;
    let dest = text[char_byte(chars, text, ds)..char_byte(chars, text, de)]
        .to_string();
    Some((label, dest, after))
}

fn parse_link_def_span(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
) -> Option<(String, usize, usize, usize)> {
    let mut j = start;
    let mut spaces = 0;
    while j < chars.len() && chars[j].1 == ' ' && spaces < 4 {
        j += 1;
        spaces += 1;
    }
    if spaces > 3 || j >= chars.len() || chars[j].1 != '[' {
        return None;
    }
    let mut depth = 0i32;
    let mut k = j;
    while k < chars.len() && chars[k].1 != '\n' {
        let ch = chars[k].1;
        if ch == '\\' {
            k += 2;
            continue;
        }
        if ch == '[' {
            depth += 1;
        } else if ch == ']' {
            depth -= 1;
            if depth == 0 {
                break;
            }
        }
        k += 1;
    }
    if k >= chars.len() || depth != 0 {
        return None;
    }
    if k + 1 >= chars.len() || chars[k + 1].1 != ':' {
        return None;
    }
    let label =
        text[char_byte(chars, text, j + 1)..char_byte(chars, text, k)]
            .to_string();
    let mut m = k + 2;
    while m < chars.len() && matches!(chars[m].1, ' ' | '\t') {
        m += 1;
    }
    if m >= chars.len() {
        return None;
    }
    let (ds, de, after) = if chars[m].1 == '<' {
        let s = m + 1;
        let mut e = s;
        while e < chars.len() && chars[e].1 != '>' && chars[e].1 != '\n' {
            e += 1;
        }
        if e >= chars.len() || chars[e].1 != '>' {
            return None;
        }
        (s, e, e + 1)
    } else {
        let s = m;
        let mut e = m;
        while e < chars.len() && !chars[e].1.is_whitespace() {
            e += 1;
        }
        (s, e, e)
    };
    Some((label, ds, de, after))
}

fn try_rewrite_link_def(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
    collector: &RefCell<AssetCollector>,
) -> Option<(usize, String)> {
    let (_, ds, de, after) = parse_link_def_span(text, chars, start)?;
    let dest = &text[char_byte(chars, text, ds)..char_byte(chars, text, de)];
    if !is_data_url(dest) {
        return None;
    }
    let path = collector.borrow_mut().ref_for_data_url(dest)?;
    let mut replaced = String::new();
    replaced.push_str(
        &text[char_byte(chars, text, start)..char_byte(chars, text, ds)],
    );
    replaced.push_str(&path);
    replaced.push_str(
        &text[char_byte(chars, text, de)..char_byte(chars, text, after)],
    );
    Some((after, replaced))
}

/// alt 原文去转义（`\]`/`\[`/`\\` 还原字面），
/// 折行 <img> 的 alt 属性再经 escape_attr。
fn unescape_md_alt(raw: &str) -> String {
    let mut out = String::with_capacity(raw.len());
    let mut chars = raw.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            if let Some(n) = chars.next() {
                out.push(n);
            }
        } else {
            out.push(c);
        }
    }
    out
}

/// 折行模式图片改写：行内式 `![alt](data:…)`
/// 与引用式（全式/折叠/快捷）同出折行 <img>；
/// 非 data 或未命中定义回 None 保原文。
fn try_rewrite_image_wrap(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
    defs: &HashMap<String, String>,
    image_opts: crate::export_image::ExportImageOptions,
) -> Option<(usize, String)> {
    let mut depth = 0i32;
    let mut j = start + 1;
    while j < chars.len() {
        let ch = chars[j].1;
        if ch == '\\' {
            j += 2;
            continue;
        }
        if ch == '[' {
            depth += 1;
        } else if ch == ']' {
            depth -= 1;
            if depth == 0 {
                break;
            }
        }
        j += 1;
    }
    if j >= chars.len() || depth != 0 {
        return None;
    }
    let alt_raw =
        &text[char_byte(chars, text, start + 2)..char_byte(chars, text, j)];
    let alt = unescape_md_alt(alt_raw);
    if j + 1 < chars.len() && chars[j + 1].1 == '(' {
        let (ds, de, end) = parse_link_dest(text, chars, j + 1)?;
        let dest =
            &text[char_byte(chars, text, ds)..char_byte(chars, text, de)];
        if !is_data_url(dest) {
            return None;
        }
        return Some((
            end,
            md_image_form(
                &alt,
                &crate::export_image::recompress_data_url(
                    dest, image_opts,
                ),
            ),
        ));
    }
    if j + 1 < chars.len() && chars[j + 1].1 == '[' {
        let mut d2 = 0i32;
        let mut k = j + 1;
        while k < chars.len() {
            let ch = chars[k].1;
            if ch == '\\' {
                k += 2;
                continue;
            }
            if ch == '[' {
                d2 += 1;
            } else if ch == ']' {
                d2 -= 1;
                if d2 == 0 {
                    break;
                }
            }
            k += 1;
        }
        if k >= chars.len() || d2 != 0 {
            return None;
        }
        let label_raw =
            &text[char_byte(chars, text, j + 2)..char_byte(chars, text, k)];
        let label = if label_raw.trim().is_empty() {
            alt_raw
        } else {
            label_raw
        };
        let url = defs.get(&normalize_link_label(label))?;
        return Some((
            k + 1,
            md_image_form(
                &alt,
                &crate::export_image::recompress_data_url(
                    url, image_opts,
                ),
            ),
        ));
    }
    let url = defs.get(&normalize_link_label(alt_raw))?;
    Some((
        j + 1,
        md_image_form(
            &alt,
            &crate::export_image::recompress_data_url(
                url, image_opts,
            ),
        ),
    ))
}

fn try_rewrite_img_tag(
    text: &str,
    chars: &[(usize, char)],
    start: usize,
    mode: &DataImgRewrite,
) -> Option<(usize, String)> {
    let rest = &text[char_byte(chars, text, start)..];
    if !rest
        .get(..4)
        .is_some_and(|p| p.eq_ignore_ascii_case("<img"))
    {
        return None;
    }
    let mut j = start + 4;
    let mut quote: Option<char> = None;
    while j < chars.len() {
        let ch = chars[j].1;
        match quote {
            Some(q) if ch == q => quote = None,
            Some(_) => {}
            None if ch == '"' || ch == '\'' => quote = Some(ch),
            None if ch == '>' => break,
            _ => {}
        }
        j += 1;
    }
    if j >= chars.len() {
        return None;
    }
    let tag_end = j + 1;
    let tag = &text[char_byte(chars, text, start)..char_byte(chars, text, tag_end)];
    let lower = tag.to_ascii_lowercase();
    let mut search = 4usize;
    loop {
        let pos = lower[search..].find("src")? + search;
        let before_ok = pos == 0
            || !lower.as_bytes()[pos - 1].is_ascii_alphanumeric();
        let mut k = pos + 3;
        let bytes = tag.as_bytes();
        while k < bytes.len() && (bytes[k] as char).is_whitespace() {
            k += 1;
        }
        if before_ok && k < bytes.len() && bytes[k] == b'=' {
            k += 1;
            while k < bytes.len() && (bytes[k] as char).is_whitespace() {
                k += 1;
            }
            if k >= bytes.len() {
                return None;
            }
            let (vs, ve) = if bytes[k] == b'"' || bytes[k] == b'\'' {
                let q = bytes[k];
                let s = k + 1;
                let mut e = s;
                while e < bytes.len() && bytes[e] != q {
                    e += 1;
                }
                if e >= bytes.len() {
                    return None;
                }
                (s, e)
            } else {
                let s = k;
                let mut e = k;
                while e < bytes.len()
                    && !(bytes[e] as char).is_whitespace()
                    && bytes[e] != b'>'
                {
                    e += 1;
                }
                (s, e)
            };
            let value = &tag[vs..ve];
            if !is_data_url(value) {
                return None;
            }
            let new_value = match mode {
                DataImgRewrite::Asset(collector) => {
                    collector.borrow_mut().ref_for_data_url(value)?
                }
                DataImgRewrite::Wrap(_, opts) => {
                    // 重压缩单点在前（线 AS）：压缩
                    // 后载荷同走折行收口。
                    let value = crate::export_image::recompress_data_url(
                        value, *opts,
                    );
                    let (head, payload) = value.split_once(',')?;
                    format!("{head},{}", wrap_data_payload(payload))
                }
            };
            let mut replaced = String::new();
            replaced.push_str(&tag[..vs]);
            replaced.push_str(&new_value);
            replaced.push_str(&tag[ve..]);
            return Some((tag_end, replaced));
        }
        search = pos + 3;
        if search >= lower.len() {
            return None;
        }
    }
}

/// 文本段折回：公式段原样透传（标记不入公式内），
/// 普通段高亮切分后逐段包裹标记（高亮键整段
/// `==`、字面 `==` 切分同面）。
fn text_run_md(node: &Value, ctx: &Ctx, in_link: bool, out: &mut String) {
    let raw_text = top_str(node, "text").unwrap_or("");
    if raw_text.is_empty() {
        return;
    }
    let rewritten;
    let text: &str = if ctx.asset_mode()
        && raw_text
            .to_ascii_lowercase()
            .contains("data:")
    {
        rewritten = rewrite_data_images_in_source(raw_text, ctx);
        &rewritten
    } else {
        raw_text
    };
    for seg in split_math(text) {
        match seg {
            MathSegment::Math { tex, display } => {
                let src = if display {
                    format!("$${tex}$$")
                } else {
                    format!("${tex}$")
                };
                out.push_str(&if in_link {
                    md_link_text(&src)
                } else {
                    src
                });
            }
            MathSegment::Text(t) => {
                // 双读取或（I1）：字段整段与字面 ==
                // 切分同面，两者同在只包一层 ==。
                let field_hi = node
                    .get("highlight")
                    .and_then(Value::as_bool)
                    == Some(true);
                let segs: Vec<(bool, String)> = split_highlight(&t)
                    .into_iter()
                    .map(|(hi, s)| (hi || field_hi, s))
                    .collect();
                for (hi, s) in segs {
                    if s.is_empty() {
                        continue;
                    }
                    let body = if in_link {
                        md_link_text(&s)
                    } else {
                        s
                    };
                    let mark = |k: &str| {
                        node.get(k)
                            .and_then(Value::as_bool)
                            .unwrap_or(false)
                    };
                    let wrapped = md_wrap_marks(
                        &body,
                        mark("bold"),
                        mark("italic"),
                        mark("strikethrough"),
                        mark("code"),
                    );
                    // 高亮/下划线出 HTML 标准形
                    // （== == 与裸文本在标准渲染器
                    // 字面/丢失，线 AL 全矩阵实证；
                    // <mark>/<u> 双端回读同认）。
                    let wrapped = if hi {
                        format!("<mark>{wrapped}</mark>")
                    } else {
                        wrapped
                    };
                    let wrapped = if mark("underline") {
                        format!("<u>{wrapped}</u>")
                    } else {
                        wrapped
                    };
                    out.push_str(&wrapped);
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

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

    fn export(
        title: &str,
        doc: Value,
    ) -> String {
        memo_to_markdown(
            title,
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels(),
        )
    }

    /// 整链金值：标题转义/层级/待办/引用/分割/
    /// 代码围栏/callout 变体/段落源码恒等，一篇
    /// 逐字对账（双端旧实现同构面）。
    #[test]
    fn document_golden_all_arms() {
        let doc = json!([
            {"type":"heading","attrs":{"level":3},"children":[{"text":"三级题"}]},
            {"type":"paragraph","children":[{"text":"正文 **源码** 原样"}]},
            {"type":"todo","attrs":{"checked":true},"children":[{"text":"已办"}]},
            {"type":"todo","attrs":{"checked":false},"children":[{"text":"未办"}]},
            {"type":"quote","children":[{"text":"引\n言"}]},
            {"type":"divider"},
            {"type":"decorative_divider","attrs":{"text":"✿"}},
            {"type":"codeBlock","children":[{"text":"let s = \"```\";"}]},
            {"type":"callout","calloutType":"warning","children":[{"text":"小心\n两行"}]},
            {"type":"paragraph","children":[{"text":""}]}
        ]);
        // 文件头恒带 UTF-8 BOM（线 AO 编码可探
        // 测），金值含 BOM 前缀。
        assert_eq!(
            export("标题 #1", doc),
            "\u{feff}# 标题 \\#1\n\n### 三级题\n\n正文 **源码** 原样\n\n\
             - [x] 已办\n- [ ] 未办\n\n> 引\n> 言\n\n---\n\n\
             ---✿---\n\n````\nlet s = \"```\";\n````\n\n\
             > [!WARNING]\n> 小心\n> 两行\n"
        );
        // 空标题不插标题行、空文档 BOM 后恰一换行。
        assert_eq!(export("", json!([])), "\u{feff}\n");
        assert_eq!(export("  ", json!([{"type":"divider"}])), "\u{feff}---\n");
    }

    /// 分叉裁定例（注账面逐条锁）：文本臂标记折回
    /// （Web 旧丢标记）、高亮键/字面同面、公式段
    /// 不入标记、空标记段无包裹、heading 非法
    /// level 回退 2、链接三面 URL 来源。
    #[test]
    fn divergence_rulings_text_arms() {
        let doc = json!([
            {"type":"heading","attrs":{"level":0},"children":[
                {"text":"粗题","bold":true}]},
            {"type":"paragraph","children":[
                {"text":"高","highlight":true},
                {"text":"==字面=="},
                {"text":"==双读==","highlight":true},
                {"text":"式 $x^2$ 尾","bold":true},
                {"text":"","bold":true},
                {"type":"link","attrs":{"url":"https://a.b/c d"},
                 "children":[{"text":"链[接]"}]},
                {"type":"link","attrs":{"href":"https://a.b/h"},
                 "children":[{"text":"href链"}]},
                {"type":"link","url":"https://a.b/top",
                 "children":[{"text":"顶层链"}]}
            ]},
            {"type":"quote","children":[{"text":"粗引","bold":true}]},
            {"type":"callout","attrs":{"calloutType":"tip"},
             "children":[{"text":"诀窍"}]}
        ]);
        let md = export("", doc);
        assert!(md.contains("## **粗题**"), "{md}");
        assert!(md.contains("<mark>高</mark><mark>字面</mark><mark>双读</mark>"), "{md}");
        // 公式段原样、标记只包普通段；首尾空白移
        // 出包裹对（线 AE2，flanking 可渲染形）。
        assert!(md.contains("**式** $x^2$ **尾**"), "{md}");
        assert!(!md.contains("****"), "empty mark wraps: {md}");
        assert!(md.contains("[链\\[接\\]](<https://a.b/c d>)"), "{md}");
        assert!(md.contains("[href链](https://a.b/h)"), "{md}");
        assert!(md.contains("[顶层链](https://a.b/top)"), "{md}");
        assert!(md.contains("> **粗引**"), "{md}");
        assert!(md.contains("> [!TIP]\n> 诀窍"), "{md}");
    }

    /// 列表整链：start/嵌套多子列表/项标记折回
    /// （E-17 夹具同形）+ start 非法按 1 负对照。
    #[test]
    fn list_chain_and_start_ruling() {
        let doc = json!([
            {"type":"numbered-list","attrs":{"start":3},"children":[
                {"type":"list-item","children":[{"text":"甲项"}]},
                {"type":"list-item","children":[{"text":"乙项"}]}
            ]},
            {"type":"bulleted-list","children":[
                {"type":"list-item","children":[
                    {"text":"父项"},
                    {"text":"粗体","bold":true},
                    {"type":"link","url":"https://example.com",
                     "children":[{"text":"链接"}]},
                    {"type":"bulleted-list","children":[
                        {"type":"list-item","children":[{"text":"子项一"}]}
                    ]},
                    {"type":"numbered-list","attrs":{"start":5},"children":[
                        {"type":"list-item","children":[{"text":"内一"}]}
                    ]}
                ]},
                {"type":"list-item","children":[{"text":"次项"}]}
            ]},
            {"type":"numbered-list","attrs":{"start":0},"children":[
                {"type":"list-item","children":[{"text":"首项"}]}
            ]}
        ]);
        assert_eq!(
            export("", doc),
            "\u{feff}3. 甲项\n4. 乙项\n\n\
             - 父项**粗体**[链接](https://example.com)\n  - 子项一\n  5. 内一\n- 次项\n\n\
             1. 首项\n"
        );
    }

    /// 媒体臂：图片 data:/占位本地化、画廊
    /// file/url/被拦/无效条目跳过、附件图片形与
    /// 📎 名回退超集、video Web 口径三形。
    #[test]
    fn media_arms_and_video_ruling() {
        let mut files = HashMap::new();
        files.insert(
            "img1".to_string(),
            ExportMdFile {
                name: "图[1].png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,AAA=".into(),
            },
        );
        files.insert(
            "v1".to_string(),
            ExportMdFile {
                name: "录像.mp4".into(),
                mime: "video/mp4".into(),
                data_url: "data:video/mp4;base64,BBBB".into(),
            },
        );
        let mut att_names = HashMap::new();
        att_names.insert("gone".to_string(), "丢图.png".to_string());
        let doc = json!([
            {"type":"image","attrs":{"fileId":"img1"}},
            {"type":"image","attrs":{"fileId":"gone"}},
            {"type":"image","attrs":{"fileId":""}},
            {"type":"image","attrs":{"url":"https://example.com/block.png"}},
            {"type":"image","attrs":{"url":"javascript:alert(1)"}},
            {"type":"gallery","attrs":{"items":[
                {"fileId":"img1"},
                {"url":"https://x.y/a b.png"},
                {"url":"javascript:alert(1)"},
                {"note":"无效条目"}
            ]}},
            {"type":"attachment","attrs":{"fileId":"img1"}},
            {"type":"attachment","attrs":{"fileId":"gone2","name":"attrs名.pdf"}},
            {"type":"attachment","name":"顶层名.pdf"},
            {"type":"attachment"},
            {"type":"video","attrs":{"fileId":"v1"}},
            {"type":"video","url":"https://example.com/clip.mp4"},
            {"type":"video","url":"ftp://example.com/clip.mp4","name":"片名"}
        ]);
        let md = memo_to_markdown(
            "",
            &doc,
            &files,
            &att_names,
            &labels(),
        );
        assert_eq!(
            md,
            "\u{feff}<img src=\"data:image/png;base64,AAA=\" alt=\"图[1].png\">\n\n\
             [图片：丢图.png]\n\n[图片]\n\n\
             ![图片](https://example.com/block.png)\n\n[图片]\n\n\
             <img src=\"data:image/png;base64,AAA=\" alt=\"图[1].png\">\n\
             ![图片](https://x.y/a%20b.png)\n[图片：图片]\n\n\
             <img src=\"data:image/png;base64,AAA=\" alt=\"图[1].png\">\n\n\
             📎 attrs名.pdf\n\n📎 顶层名.pdf\n\n📎 附件\n\n\
             📎 录像.mp4\n\n\
             [https://example.com/clip.mp4](https://example.com/clip.mp4)\n\n\
             📎 片名\n"
        );
        // 负对照：video 文件形不出 data: 链接（Web 口径）。
        assert!(!md.contains("data:video"), "{md}");
    }

    /// 卡臂单源金值（下沉 A）：五型臂 core 直出
    /// ——链接卡链接式、图文卡图片式+说明模板、
    /// musicCard 带 fileId 文件行、非 http(s)
    /// 链接卡与 embedCard 行内折回保标记（统一
    /// 项负对照：旧 Web 纯文本丢标记形不得复现）。
    /// MD 导出不含样式（cardLayout 二期）：卡
    /// 臂只出链接式，令牌类/声明字段/副题平台
    /// 名零入 MD（负对照）。
    #[test]
    fn md_card_export_has_no_style() {
        let doc = json!([
            {"type":"musicCard","url":"https://y.qq.com/song/1",
             "meta":{"title":"歌名","subtitle":"QQ音乐",
                     "source":"QQ音乐",
                     "cover":"https://img.example/c.png"}}
        ]);
        let md = memo_to_markdown(
            "",
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(md, "\u{feff}[歌名](https://y.qq.com/song/1)\n");
        for banned in ["lkc-", "cardLayout", "QQ音乐", "img.example"] {
            assert!(!md.contains(banned), "leaked {banned}: {md}");
        }
    }

    #[test]
    fn card_arms_single_source() {
        let mut files = HashMap::new();
        files.insert(
            "img1".to_string(),
            ExportMdFile {
                name: "图.png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,AAA=".into(),
            },
        );
        files.insert(
            "aud1".to_string(),
            ExportMdFile {
                name: "歌.mp3".into(),
                mime: "audio/mpeg".into(),
                data_url: "data:audio/mpeg;base64,BBBB".into(),
            },
        );
        let doc = json!([
            {"type":"paragraph","children":[{"text":"前"}]},
            {"type":"link-card","url":"https://example.com",
             "meta":{"title":"示例[站]"},
             "children":[{"text":"卡文"}]},
            {"type":"imgTextCard","attrs":{"fileId":"img1"},
             "children":[{"text":" 图注 "}]},
            {"type":"imageTextRow","attrs":{"fileId":"gone"}},
            {"type":"musicCard","attrs":{"fileId":"aud1"},
             "url":"https://music.example/s"},
            {"type":"musicCard","url":"https://music.example/t",
             "meta":{"name":"歌名"}},
            {"type":"link-card","url":"ftp://example.com/x",
             "children":[{"text":"粗卡文","bold":true}]},
            {"type":"embedCard","children":[
                {"text":"嵌入","italic":true},{"text":"文"}]}
        ]);
        let md = memo_to_markdown(
            "",
            &doc,
            &files,
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(
            md,
            "\u{feff}前\n\n[示例\\[站\\]](https://example.com)\n\n\
             <img src=\"data:image/png;base64,AAA=\" alt=\"图.png\">\n\n说明：图注\n\n\
             [图片]\n\n📎 歌.mp3\n\n[歌名](https://music.example/t)\n\n\
             **粗卡文**\n\n*嵌入*文\n"
        );
        // 负对照：musicCard 文件行不出链接式、
        // 非 http 链接卡不出 [..](ftp..) 死链。
        assert!(!md.contains("data:audio"), "{md}");
        assert!(!md.contains("ftp://"), "{md}");
        // 线 AE：musicCard 带 fileId 但字节缺失
        // → 文件行出清单名（整块不消失）；图文行
        // URL 图回退与 HTML 臂同链；mathBlock 块
        // 出 $$ 围栏。负对照：缺失文件不出链接
        // 式充标题、URL 图不出占位、公式不出裸
        // tex。
        let mut att_names = HashMap::new();
        att_names.insert(
            "gone1".to_string(),
            "丢失的歌.mp3".to_string(),
        );
        let doc2 = json!([
            {"type":"musicCard","attrs":{"fileId":"gone1"}},
            {"type":"imageTextRow","attrs":{"url":"https://img.example/r.png"},
             "children":[{"text":"行图注"}]},
            {"type":"mathBlock","children":[{"text":"a^2+b^2=c^2"}]},
            {"type":"mathBlock","children":[{"text":"$$x$$"}]}
        ]);
        let md2 = memo_to_markdown(
            "",
            &doc2,
            &HashMap::new(),
            &att_names,
            &labels(),
        );
        assert_eq!(
            md2,
            "\u{feff}📎 丢失的歌.mp3\n\n\
             ![图片](https://img.example/r.png)\n\n说明：行图注\n\n\
             $$a^2+b^2=c^2$$\n\n$$x$$\n",
            "got: {:?}",
            md2
        );
        // 占位形 "[图片]" 独行不得出现（图片式
        // "![图片](url)" 不在此列）。
        assert!(!md2.contains("[图片]\n"), "{md2}");
        assert!(!md2.contains("音乐链接"), "{md2}");
        for ty in EXPORT_MD_CARD_TYPES {
            assert!(is_export_md_card_block(ty));
        }
        assert!(!is_export_md_card_block("paragraph"));
        assert!(!is_export_md_card_block("video"));
    }

    /// 往返探针：导出 MD 经 core MD 解析器回读，
    /// 块型与文本语义守恒（标题/列表 start/待办/
    /// 代码/引用/callout 源形可被消费方再解析）；
    /// 负对照：导出串不含死引用与占位键名。
    #[test]
    fn roundtrip_export_reparses() {
        let doc = json!([
            {"type":"heading","attrs":{"level":2},"children":[{"text":"往返题"}]},
            {"type":"paragraph","children":[{"text":"正文一段"}]},
            {"type":"numbered-list","attrs":{"start":3},"children":[
                {"type":"list-item","children":[{"text":"甲项"}]},
                {"type":"list-item","children":[{"text":"乙项"}]}
            ]},
            {"type":"todo","attrs":{"checked":true},"children":[{"text":"已办事项"}]},
            {"type":"codeBlock","children":[{"text":"let x = 1;"}]},
            {"type":"quote","children":[{"text":"引言一句"}]},
            {"type":"callout","calloutType":"note","children":[{"text":"提示一句"}]}
        ]);
        let md = export("往返篇", doc);
        assert!(!md.contains("attachment://"), "{md}");
        assert!(!md.contains("export."), "{md}");
        let blocks = crate::md::parse_md_document(&md);
        let joined =
            serde_json::to_string(&blocks).unwrap();
        // 标题/列表/代码/引用/callout 解析形在位，
        // 关键文本逐项回读不丢。
        for needle in [
            "往返篇", "往返题", "正文一段", "甲项", "乙项",
            "已办事项", "let x = 1;", "引言一句", "提示一句",
        ] {
            assert!(joined.contains(needle), "roundtrip lost {needle}: {joined}");
        }
        assert!(joined.contains("Heading"), "{joined}");
        assert!(joined.contains("List"), "{joined}");
        assert!(joined.contains("Code"), "{joined}");
        // 导出再导出幂等面：源段落形态回喂（paragraph
        // 存导出全文）逐字不变。
        let again = export(
            "",
            json!([{"type":"paragraph","children":[{"text": md.trim_end()}]}]),
        );
        assert_eq!(again, md);
    }

    /// 围栏语言往返（I2 止损 + 线 AE2 标准形）：
    /// 块级与独占原子 attrs.lang 随围栏开行导出、
    /// core 解析回 lang；混排原子出行内码段（语
    /// 言位行内无标准载体、内容不丢）；旧扩展语
    /// 法导入解析保留（旧导出文件回读不破）。
    #[test]
    fn code_lang_export_roundtrip() {
        let doc = json!([
            {"type":"codeBlock","attrs":{"lang":"rust"},
             "children":[{"text":"let x = 1;\nlet y = 2;"}]},
            {"type":"paragraph","children":[
                {"text":"前 "},
                {"type":"codeBlock","id":"k1","attrs":{"lang":"swift"},
                 "children":[{"text":"let a = 1"}]},
                {"text":" 后"}]},
            {"type":"paragraph","children":[
                {"type":"codeBlock","attrs":{"lang":"swift"},
                 "children":[{"text":"let b = 2"}]}]}
        ]);
        let md = export("", doc);
        assert!(md.contains("```rust\nlet x = 1;"), "{md}");
        assert!(md.contains("前 `let a = 1` 后"), "{md}");
        assert!(md.contains("```swift\nlet b = 2\n```"), "{md}");
        assert!(!md.contains("[[moment-"), "{md}");
        let blocks = crate::md::parse_md_document(&md);
        assert!(blocks.iter().any(|b| matches!(
            b,
            crate::md::MdBlock::Code { lang: Some(l), .. } if l == "rust"
        )));
        assert!(blocks.iter().any(|b| matches!(
            b,
            crate::md::MdBlock::Code { lang: Some(l), .. } if l == "swift"
        )));
        // 旧扩展语法导入兼容：旧导出文件回读仍成原子。
        let kids = crate::inline_atom::md_line_to_children(
            "前 [[moment-code:{\"attrs\":{\"lang\":\"swift\"}}\\nlet a = 1]] 后",
        );
        let atom = kids
            .iter()
            .find(|n| n.block_type() == Some("codeBlock"))
            .expect("atom");
        assert_eq!(
            crate::inline_atom::code_lang(atom).as_deref(),
            Some("swift")
        );
        // 负对照：无语言块恒旧围栏形；独占无语言
        // 原子同围栏形、混排出行内码段。
        let plain = export(
            "",
            json!([
                {"type":"codeBlock","children":[{"text":"x"}]},
                {"type":"paragraph","children":[
                    {"type":"codeBlock","children":[{"text":"y"}]}]},
                {"type":"paragraph","children":[
                    {"text":"前 "},
                    {"type":"codeBlock","children":[{"text":"z"}]},
                    {"text":" 后"}]}
            ]),
        );
        assert!(plain.contains("```\nx\n```"), "{plain}");
        assert!(plain.contains("```\ny\n```"), "{plain}");
        assert!(plain.contains("前 `z` 后"), "{plain}");
        assert!(!plain.contains("[[moment-"), "{plain}");
    }

    /// 线 AE2 MD 可用性回归：原子混排/独占、MD
    /// 源块、文本块导出后逐块标准形在位、回读
    /// 解析逐块可见（块型与文本双账）、扩展语
    /// 法零残留（负对照）。
    #[test]
    fn md_export_standard_forms_reparse_visible() {
        let doc = json!([
            {"type":"paragraph","children":[
                {"text":"普通文本 "},{"text":"粗体","bold":true},{"text":" "},
                {"text":"斜体","italic":true},{"text":" "},{"text":"code","code":true},
                {"text":" "},{"type":"link","url":"https://example.com","children":[{"text":"链接"}]},
                {"text":" 尾"}]},
            {"type":"paragraph","children":[
                {"text":"前 "},
                {"type":"quote","children":[{"text":"引用原子","bold":true}]},
                {"text":" 中 "},
                {"type":"callout","calloutType":"warning","children":[{"text":"单行提示"}]},
                {"text":" 后"}]},
            {"type":"paragraph","children":[
                {"text":"多行前 "},
                {"type":"callout","calloutType":"note","children":[{"text":"第一行\n第二行"}]},
                {"text":" 多行后"}]},
            {"type":"paragraph","children":[
                {"type":"callout","calloutType":"tip","children":[{"text":"独占提示"}]}]},
            {"type":"paragraph","children":[
                {"type":"quote","children":[{"text":"独占引用"}]}]},
            {"type":"paragraph","children":[
                {"type":"heading","attrs":{"level":2},"children":[{"text":"原子标题"}]},
                {"text":" "},
                {"type":"todo","attrs":{"checked":true},"children":[{"text":"原子待办"}]},
                {"text":" "},
                {"type":"formula","children":[{"text":"x^2"}]},
                {"text":" "},
                {"type":"mathBlock","children":[{"text":"E=mc^2"}]}]},
            {"type":"paragraph","children":[
                {"type":"bulleted-list","children":[
                    {"type":"list-item","children":[{"text":"父项"},
                        {"type":"bulleted-list","children":[
                            {"type":"list-item","children":[{"text":"子项"}]}]}]},
                    {"type":"list-item","children":[{"text":"次项"}]}]}]},
            {"type":"paragraph","children":[{"text":"| 名称 | 数值 |\n| --- | ---: |\n| 甲 | 1 |"}]},
            {"type":"paragraph","children":[{"text":"> [!NOTE] 单行源提示"}]},
            {"type":"paragraph","children":[{"text":"> [!WARNING]\n> 多行源提示一\n> 多行源提示二"}]},
            {"type":"paragraph","children":[{"text":"## 源标题\n\n源段落 **粗**"}]},
            {"type":"paragraph","children":[{"text":"- 源父项\n  - 源子项\n- 源次项"}]},
            {"type":"paragraph","children":[{"text":"```rust\nlet y = 2;\n```"}]},
            {"type":"paragraph","children":[{"text":"$$a^2+b^2=c^2$$"}]},
            {"type":"callout","calloutType":"tip","children":[{"text":"块单行提示"}]},
            {"type":"callout","calloutType":"caution","children":[{"text":"块多行一\n块多行二"}]},
            {"type":"quote","children":[{"text":"块引用"}]},
            {"type":"codeBlock","attrs":{"lang":"python"},"children":[{"text":"print(1)"}]},
            {"type":"mathBlock","children":[{"text":"\\int_0^1 x dx"}]}
        ]);
        let md = export("探针篇", doc);
        // 标准形逐项在位 + 扩展语法零残留。
        for want in [
            "普通文本 **粗体** *斜体* `code` [链接](https://example.com) 尾",
            "“**引用原子**”",
            "**警告** 单行提示",
            "**提示** 第一行 第二行",
            "> [!TIP]\n> 独占提示",
            "> 独占引用",
            "**原子标题**",
            "☑ 原子待办",
            "$x^2$",
            "$$E=mc^2$$",
            "- 父项\n  - 子项\n- 次项",
            "| 名称 | 数值 |",
            "> [!NOTE] 单行源提示",
            "> [!WARNING]\n> 多行源提示一\n> 多行源提示二",
            "## 源标题",
            "- 源父项\n  - 源子项\n- 源次项",
            "```rust\nlet y = 2;\n```",
            "$$a^2+b^2=c^2$$",
            "> [!TIP]\n> 块单行提示",
            "> [!CAUTION]\n> 块多行一\n> 块多行二",
            "> 块引用",
            "```python\nprint(1)\n```",
            "$$\\int_0^1 x dx$$",
        ] {
            assert!(md.contains(want), "missing {want}:\n{md}");
        }
        assert!(!md.contains("[[moment-"), "{md}");
        // 回读解析逐块可见：块型账 + 文本账。
        let blocks = crate::md::parse_md_document(&md);
        let dump = serde_json::to_string(&blocks).unwrap();
        for want in [
            "引用原子", "单行提示", "第一行", "第二行",
            "独占提示", "独占引用", "原子标题", "原子待办",
            "父项", "子项", "名称", "单行源提示",
            "多行源提示一", "源标题", "源父项", "源子项",
            "let y = 2;", "a^2+b^2=c^2", "块单行提示",
            "块多行一", "块引用", "print(1)",
        ] {
            assert!(dump.contains(want), "reparse missing {want}: {dump}");
        }
        assert!(blocks.iter().any(|b| matches!(
            b, crate::md::MdBlock::Table { .. }
        )));
        assert!(blocks.iter().any(|b| matches!(
            b, crate::md::MdBlock::Callout { .. }
        )));
        assert!(blocks.iter().any(|b| matches!(
            b, crate::md::MdBlock::Math { .. }
        )));
        assert!(blocks.iter().any(|b| matches!(
            b, crate::md::MdBlock::List { .. }
        )));
        // 顺序账：关键块序单调。
        let order = [
            "普通文本", "引用原子", "独占提示", "独占引用",
            "原子标题", "父项", "名称", "单行源提示",
            "源标题", "源父项", "let y = 2;", "块单行提示",
            "块引用", "print(1)",
        ];
        let mut last = 0usize;
        for w in order {
            let p = md[last..]
                .find(w)
                .map(|o| last + o)
                .unwrap_or_else(|| panic!("order {w}:\n{md}"));
            last = p;
        }
    }

    /// 线 AL 全矩阵导出转储（AL_MATRIX_DOC 入参
    /// JSON、AL_MATRIX_OUT 落盘；无 env 空跑）。
    #[test]
    fn al_matrix_dump() {
        let (Ok(doc_path), Ok(out)) = (
            std::env::var("AL_MATRIX_DOC"),
            std::env::var("AL_MATRIX_OUT"),
        ) else {
            return;
        };
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        files.insert(
            "img-small".into(),
            ExportMdFile {
                name: "小图.png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==".into(),
            },
        );
        files.insert(
            "img-big".into(),
            ExportMdFile {
                name: "大图.jpg".into(),
                mime: "image/jpeg".into(),
                data_url: "data:image/jpeg;base64,__BIGB64__".into(),
            },
        );
        files.insert(
            "doc-pdf".into(),
            ExportMdFile {
                name: "报告.pdf".into(),
                mime: "application/pdf".into(),
                data_url: "data:application/pdf;base64,JVBERi0=".into(),
            },
        );
        let doc_v: Value = serde_json::from_str(
            &std::fs::read_to_string(&doc_path).unwrap(),
        )
        .unwrap();
        let md = memo_to_markdown(
            "AL 矩阵篇",
            &doc_v,
            &files,
            &HashMap::new(),
            &labels(),
        );
        std::fs::write(&out, md).expect("write matrix md");
    }

    /// 线 AL 锁：内嵌图折行形行长有界、回读
    /// 字节等价；下划线/高亮出 HTML 标准形。
    #[test]
    fn al_wrapped_img_and_marks() {
        let payload: String = "QUJD".repeat(50_000);
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        files.insert(
            "big".into(),
            ExportMdFile {
                name: "大图.jpg".into(),
                mime: "image/jpeg".into(),
                data_url: format!("data:image/jpeg;base64,{payload}"),
            },
        );
        let doc = json!([
            {"type":"image","attrs":{"fileId":"big"}},
            {"type":"paragraph","children":[
                {"text":"下划线文","underline":true},
                {"text":"高亮文","highlight":true},
                {"text":"双标文","underline":true,"bold":true}]}
        ]);
        let md = memo_to_markdown("AL锁", &doc, &files, &HashMap::new(), &labels());
        assert!(md.lines().all(|l| l.chars().count() <= 200), "line too long");
        assert!(md.contains("<img src=\"data:image/jpeg;base64,QUJD"), "{md:.80}");
        assert!(md.contains("<u>下划线文</u>"), "{md}");
        assert!(md.contains("<mark>高亮文</mark>"), "{md}");
        assert!(md.contains("<u>**双标文**</u>"), "{md}");
        // 回读：图片段在位且 src 归一后与原载荷等。
        let blocks = crate::md::parse_md_document(&md);
        let dump = serde_json::to_string(&blocks).unwrap();
        assert!(dump.contains(&payload), "reparse payload lost");
        assert!(dump.contains("Underline"), "{dump}");
        assert!(dump.contains("Highlight"), "{dump}");
        // 有序嵌套缩进认标记宽、连续待办紧凑。
        let doc2 = json!([
            {"type":"numbered-list","attrs":{"start":3},"children":[
                {"type":"list-item","children":[{"text":"首项"},
                    {"type":"numbered-list","children":[
                        {"type":"list-item","children":[{"text":"子项"}]}]}]}]},
            {"type":"todo","attrs":{"checked":true},"children":[{"text":"办一"}]},
            {"type":"todo","attrs":{"checked":false},"children":[{"text":"办二"}]}
        ]);
        let md2 = export("", doc2);
        assert!(md2.contains("3. 首项\n   1. 子项"), "{md2}");
        assert!(md2.contains("- [x] 办一\n- [ ] 办二"), "{md2}");
    }

    /// 线 AO 锁（2026-12-19 真机实报：多图卡+
    /// 原子混排 MD 块、33MB 级单文件 MD 在
    /// 「文件」打开乱码/打不开）：任意块型内嵌
    /// 图行长有界——图文卡、URL 形 data 图块、
    /// 混排画廊/引用/callout 原子、MD 源文本
    /// 内 data 图六路同锁 ≤200；文件头带 UTF-8
    /// BOM 使编码可探测；回读图片载荷等价。
    /// 判据源于线 AL 折行单源设计意图（行长
    /// 有界是单源不变量，不锁折行宽精确值）。
    #[test]
    fn ao_large_mixed_line_bound_and_bom() {
        let payload: String = "QUJD".repeat(25_000);
        let data_url = format!("data:image/jpeg;base64,{payload}");
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        for id in ["c1", "c2", "g1", "g2"] {
            files.insert(
                id.into(),
                ExportMdFile {
                    name: format!("{id}.jpg"),
                    mime: "image/jpeg".into(),
                    data_url: data_url.clone(),
                },
            );
        }
        let doc = json!([
            {"type":"imgTextCard","attrs":{"fileId":"c1"},
             "children":[{"text":"卡一说明"}]},
            {"type":"imgTextCard","attrs":{"fileId":"c2"},
             "children":[{"text":"卡二说明"}]},
            {"type":"image","attrs":{"url":data_url}},
            {"type":"paragraph","children":[
                {"text":"混排画廊 "},
                {"type":"gallery","attrs":{"items":[
                    {"fileId":"g1"},{"fileId":"g2"}]}},
                {"text":" 尾"}]},
            {"type":"paragraph","children":[
                {"text":"混排引用 "},
                {"type":"quote","children":[
                    {"text":"引文 "},
                    {"type":"image","attrs":{"fileId":"g1"}}]}]},
            {"type":"paragraph","children":[
                {"text":"混排提示 "},
                {"type":"callout","attrs":{"calloutType":"tip"},
                 "children":[
                    {"text":"提示文 "},
                    {"type":"image","attrs":{"fileId":"g2"}}]}]},
            {"type":"paragraph","children":[
                {"text":format!("源图 ![源]({data_url}) 尾")}]},
            {"type":"paragraph","children":[
                {"text":"引用图 ![引][r1] 与快捷 ![r1] 尾"}]},
            {"type":"paragraph","children":[
                {"text":format!("[r1]: {data_url}")}]}
        ]);
        let md = memo_to_markdown(
            "AO大文件", &doc, &files, &HashMap::new(), &labels());
        let max_line = md.lines().map(|l| l.chars().count()).max().unwrap_or(0);
        assert!(max_line <= 200, "max line {max_line} > 200");
        assert!(
            md.starts_with('\u{feff}'),
            "missing UTF-8 BOM head"
        );
        // 回读：六路图片载荷归一后全在位（源图路
        // 载荷经折行 <img> 回读同认）。
        let blocks = crate::md::parse_md_document(&md);
        let dump = serde_json::to_string(&blocks).unwrap();
        let hits = dump.matches(&payload).count();
        assert!(hits >= 8, "reparse payload hits {hits} < 8");
        assert!(dump.contains("卡一说明"), "caption lost");
    }

    /// 线 AO 引导谓词锁：估算加图严格递增且增
    /// 量不低于该图 base64 载荷长（不变量，不
    /// 锁精确估算值）；真机量级（6 图共约
    /// 21MB 原始字节）估算超阈值引导资产包，
    /// 小图文档不引导。
    /// 线 AO 矩阵定因：资产包模式下 URL 形 data
    /// 图（attrs.url 载 data:）须同入资产表出相对
    /// 引用——包内不留内嵌载荷（代码围栏原文除
    /// 外）；单文件模式同图走折行式、行长有界。
    #[test]
    fn ao_bundle_externalizes_url_data_image() {
        let payload = crate::base64::encode(&vec![7u8; 60_000]);
        let url = format!("data:image/png;base64,{payload}");
        let doc = json!([
            {"type":"image","attrs":{"url":url}},
            {"type":"gallery","attrs":{"items":[{"url":url}]}},
            {"type":"imgTextCard","attrs":{"url":url},"text":"卡说明"}
        ]);
        let bundle = memo_to_markdown_asset_bundle(
            "篇",
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(bundle.assets.len(), 1, "dedupe url data");
        assert!(
            !bundle.markdown.contains("data:image"),
            "bundle kept embedded payload"
        );
        assert_eq!(
            bundle.markdown.matches("](assets/img-").count(),
            3,
            "three relative refs"
        );
        let single = memo_to_markdown(
            "篇",
            &doc,
            &HashMap::new(),
            &HashMap::new(),
            &labels(),
        );
        let max_line = single
            .split('\n')
            .map(|l| l.chars().count())
            .max()
            .unwrap_or(0);
        assert!(max_line <= 200, "max_line={max_line}");
    }

    #[test]
    fn ao_estimate_monotonic_and_threshold() {
        let mut sizes: HashMap<String, u64> = HashMap::new();
        sizes.insert("a".into(), 3_500_000);
        let one = json!([{"type":"image","attrs":{"fileId":"a"}}]);
        let two = json!([
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"imgTextCard","attrs":{"fileId":"a"},
             "children":[{"text":"注"}]}
        ]);
        let e1 = estimate_single_file_md_bytes(&one, &sizes);
        let e2 = estimate_single_file_md_bytes(&two, &sizes);
        let b64 = 3_500_000u64.div_ceil(3) * 4;
        assert!(e2 >= e1 + b64, "e1={e1} e2={e2} b64={b64}");
        assert!(!md_recommend_bundle(e1), "one 3.5MB image must not recommend");
        let six = json!([
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}},
            {"type":"image","attrs":{"fileId":"a"}}
        ]);
        let e6 = estimate_single_file_md_bytes(&six, &sizes);
        assert!(md_recommend_bundle(e6), "6x3.5MB must recommend: {e6}");
        let plain = json!([{"type":"paragraph","children":[{"text":"纯文本"}]}]);
        assert!(!md_recommend_bundle(
            estimate_single_file_md_bytes(&plain, &sizes)
        ));
    }

    /// 线 AS 夹具：真实 JPEG（照片类）+ 真实
    /// PNG（截图类）文件表。
    fn as_files() -> HashMap<String, ExportMdFile> {
        let (w, h) = (1600usize, 1200usize);
        let mut px = vec![0u8; w * h * 3];
        for y in 0..h {
            for x in 0..w {
                let i = (y * w + x) * 3;
                px[i] = ((x * 200) / w) as u8;
                px[i + 1] = ((y * 180) / h) as u8;
                px[i + 2] = 128;
            }
        }
        let mut jpg = Vec::new();
        jpeg_encoder::Encoder::new(&mut jpg, 98)
            .encode(
                &px,
                w as u16,
                h as u16,
                jpeg_encoder::ColorType::Rgb,
            )
            .unwrap();
        let mut png_bytes = Vec::new();
        {
            let mut enc =
                png::Encoder::new(&mut png_bytes, 400, 300);
            enc.set_color(png::ColorType::Rgb);
            enc.set_depth(png::BitDepth::Eight);
            let mut writer = enc.write_header().unwrap();
            writer
                .write_image_data(&vec![240u8; 400 * 300 * 3])
                .unwrap();
            writer.finish().unwrap();
        }
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        files.insert(
            "photo".into(),
            ExportMdFile {
                name: "photo.jpg".into(),
                mime: "image/jpeg".into(),
                data_url: format!(
                    "data:image/jpeg;base64,{}",
                    crate::base64::encode(&jpg)
                ),
            },
        );
        files.insert(
            "shot".into(),
            ExportMdFile {
                name: "shot.png".into(),
                mime: "image/png".into(),
                data_url: format!(
                    "data:image/png;base64,{}",
                    crate::base64::encode(&png_bytes)
                ),
            },
        );
        files
    }

    fn as_doc() -> Value {
        json!([
            {"type":"image","attrs":{"fileId":"photo"}},
            {"type":"image","attrs":{"fileId":"shot"}},
            {"type":"imgTextCard","attrs":{"fileId":"photo"},
             "children":[{"text":"卡说明"}]}
        ])
    }

    #[test]
    fn as_off_byte_identical() {
        // 关时逐字节等价（191 回归锁）：单文件
        // 与资产包两形态同锁。
        let files = as_files();
        let doc = as_doc();
        let off = crate::export_image::ExportImageOptions::default();
        assert_eq!(
            memo_to_markdown("AS", &doc, &files, &HashMap::new(), &labels()),
            memo_to_markdown_with_options(
                "AS", &doc, &files, &HashMap::new(), &labels(), off
            )
        );
        assert_eq!(
            memo_to_markdown_asset_bundle_prefixed(
                "AS", &doc, &files, &HashMap::new(), &labels(), "assets/"
            ),
            memo_to_markdown_asset_bundle_prefixed_with_options(
                "AS", &doc, &files, &HashMap::new(), &labels(), "assets/", off
            )
        );
    }

    #[test]
    fn as_compact_line_bound_bom_shrink_and_png_lossless() {
        let files = as_files();
        let doc = as_doc();
        let opts = crate::export_image::ExportImageOptions {
            tier: crate::export_image::ExportImageTier::Compact,
            format: crate::export_image::ExportImageFormat::Jpeg,
        };
        let md_off = memo_to_markdown(
            "AS", &doc, &files, &HashMap::new(), &labels());
        let md = memo_to_markdown_with_options(
            "AS", &doc, &files, &HashMap::new(), &labels(), opts);
        // 行长/BOM 不变量随压缩保持（AO 锁同面）。
        let max_line =
            md.lines().map(|l| l.chars().count()).max().unwrap_or(0);
        assert!(max_line <= 200, "max line {max_line} > 200");
        assert!(md.starts_with('\u{feff}'));
        assert!(md.len() < md_off.len());
        // 截图类 PNG → WebP 无损（mime 随转码）。
        assert!(md.contains("data:image/webp;base64,"));
        assert!(!md.contains("data:image/png;base64,"));
        // 回读：图片与卡说明全在位。
        let blocks = crate::md::parse_md_document(&md);
        let dump = serde_json::to_string(&blocks).unwrap();
        assert!(dump.contains("卡说明"));
    }

    #[test]
    fn as_bundle_webp_ext_mime_and_refs() {
        let files = as_files();
        let doc = as_doc();
        let opts = crate::export_image::ExportImageOptions {
            tier: crate::export_image::ExportImageTier::Compact,
            format: crate::export_image::ExportImageFormat::Webp,
        };
        let bundle = memo_to_markdown_asset_bundle_prefixed_with_options(
            "AS", &doc, &files, &HashMap::new(), &labels(), "assets/", opts);
        assert!(!bundle.assets.is_empty());
        for a in &bundle.assets {
            assert_eq!(a.mime, "image/webp");
            assert!(a.name.ends_with(".webp"), "{}", a.name);
            assert!(bundle.markdown.contains(&a.path));
        }
        // 去重：photo 两引用同资产一条。
        assert_eq!(bundle.assets.len(), 2);
    }

    /// 线 AM 锁：资产包相对引用、去重、URL 保
    /// 留、坏 data 占位、源文本 data 图外部化
    /// 与围栏负对照、zip 结构确定性。
    #[test]
    fn am_asset_bundle_forms() {
        let png: Vec<u8> = {
            let mut v = vec![0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A];
            v.extend_from_slice(&[3u8; 16]);
            v
        };
        let data_url = format!(
            "data:image/png;base64,{}",
            crate::base64::encode(&png)
        );
        let mut files: HashMap<String, ExportMdFile> = HashMap::new();
        files.insert(
            "f1".into(),
            ExportMdFile {
                name: "图一.png".into(),
                mime: "image/png".into(),
                data_url: data_url.clone(),
            },
        );
        files.insert(
            "bad".into(),
            ExportMdFile {
                name: "坏图.png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,!!!".into(),
            },
        );
        let src_text = format!(
            "源图 ![源]({data_url}) 与代码 `![码]({data_url})` 尾\n\n```\n![栏]({data_url})\n```"
        );
        let doc = json!([
            {"type":"image","attrs":{"fileId":"f1"}},
            {"type":"image","attrs":{"url":"https://example.com/block.png"}},
            {"type":"gallery","attrs":{"items":[{"fileId":"f1"},{"url":"https://example.com/y.png"}]}},
            {"type":"image","attrs":{"fileId":"bad"}},
            {"type":"paragraph","children":[{"text":src_text}]}
        ]);
        let bundle = memo_to_markdown_asset_bundle(
            "资产篇",
            &doc,
            &files,
            &HashMap::new(),
            &labels(),
        );
        assert_eq!(bundle.assets.len(), 1, "dedupe across arms");
        assert_eq!(bundle.assets[0].bytes, png);
        let path = &bundle.assets[0].path;
        assert!(path.starts_with("assets/img-"), "{path}");
        assert!(path.ends_with(".png"), "{path}");
        assert!(
            bundle.markdown.contains(&format!("]({path})")),
            "{}",
            bundle.markdown
        );
        assert!(!bundle.markdown.contains("data:image/png;base64,iVBORw0KGgo") || bundle.markdown.matches("data:image/png").count() == 2, "{}", bundle.markdown);
        // 坏 data 出占位、不产悬空引用。
        assert!(bundle.markdown.contains("[图片：坏图.png]"), "{}", bundle.markdown);
        // URL 图保留（块级 image 与 gallery 同链；
        // 191 固定包 md_bundle_url_kept 定因）。
        assert!(bundle.markdown.contains("https://example.com/block.png"));
        assert!(bundle.markdown.contains("https://example.com/y.png"));
        // 源文本：正文 data 图外部化，行内代码与围栏内保留原文。
        assert!(bundle.markdown.contains(&format!("![源]({path})")), "{}", bundle.markdown);
        assert!(bundle.markdown.contains("`![码](data:image/png"), "{}", bundle.markdown);
        assert!(bundle.markdown.contains("![栏](data:image/png"), "{}", bundle.markdown);
        // zip 结构：MD 在前、资产随后，确定性同字节。
        let mut entries: Vec<(String, Vec<u8>)> = vec![(
            "资产篇.md".into(),
            bundle.markdown.clone().into_bytes(),
        )];
        for asset in &bundle.assets {
            entries.push((asset.path.clone(), asset.bytes.clone()));
        }
        let zip1 = crate::zip_store::build_zip(&entries).expect("zip1");
        let zip2 = crate::zip_store::build_zip(&entries).expect("zip2");
        assert_eq!(zip1, zip2);
        let mut archive =
            zip::ZipArchive::new(std::io::Cursor::new(&zip1)).expect("archive");
        assert_eq!(archive.len(), 2);
        assert_eq!(archive.by_index(0).unwrap().name(), "资产篇.md");
        assert_eq!(archive.by_index(1).unwrap().name(), path.as_str());
        // 前缀版：合并包分篇前缀。
        let prefixed = memo_to_markdown_asset_bundle_prefixed(
            "资产篇",
            &doc,
            &files,
            &HashMap::new(),
            &labels(),
            "assets/note-2/",
        );
        assert!(prefixed.assets[0].path.starts_with("assets/note-2/img-"));
        assert!(prefixed.markdown.contains("](assets/note-2/img-"));
    }
}
