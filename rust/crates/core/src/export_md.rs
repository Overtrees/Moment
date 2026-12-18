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
//! - 已落件复用（Phase 3b A6 导出可达 5 件）：
//!   包裹对 `md_wrap_marks`、引用逐行
//!   `md_quote_lines`、拼装尾规 `join_md_document`、
//!   video URL 门 `safe_http_only_url` 直接消费
//!   core 已落单源，本模块不另持副本；ZIP 写出
//!   `build_zip` 与 MD 拼装无关、不碰。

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
    let ctx = Ctx {
        files,
        att_names,
        labels,
    };
    let mut blocks: Vec<String> = Vec::new();
    if let Some(nodes) = doc.as_array() {
        for node in nodes {
            let s = block_md(node, &ctx);
            if !s.is_empty() {
                blocks.push(s);
            }
        }
    }
    let esc = md_heading_escape(title);
    if !esc.is_empty() {
        blocks.insert(0, format!("# {esc}"));
    }
    join_md_document(&blocks)
}

/// 单个附件的 Markdown 图片式（有文件出
/// `![名](data:)`、无文件出本地化占位）；卡臂
/// （图文卡）平台侧同消费本点，图片式不双份。
pub fn export_md_image(
    file: Option<&ExportMdFile>,
    fallback_name: Option<&str>,
    labels: &ExportMdLabels,
) -> String {
    match file {
        Some(f) => format!(
            "![{}]({})",
            md_alt(&f.name),
            md_url(&f.data_url)
        ),
        None => match fallback_name {
            Some(n) if !n.is_empty() => {
                labels.image_named.replace("{name}", n)
            }
            _ => labels.image_plain.clone(),
        },
    }
}

struct Ctx<'a> {
    files: &'a HashMap<String, ExportMdFile>,
    att_names: &'a HashMap<String, String>,
    labels: &'a ExportMdLabels,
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
                block_inline_md(node)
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
                block_inline_md(node)
            )
        }
        "quote" => md_quote_lines(&block_inline_md(node)),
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
                block_type(node) == "numbered-list",
                0,
                &mut out,
            );
            while out.ends_with('\n') {
                out.pop();
            }
            out
        }
        "image" => {
            let fid = file_id(node);
            export_md_image(
                fid.and_then(|id| ctx.files.get(id)),
                fid.and_then(|id| ctx.att_names.get(id))
                    .map(String::as_str),
                ctx.labels,
            )
        }
        "gallery" => gallery_md(node, ctx),
        "attachment" => {
            let fid = file_id(node);
            let file = fid.and_then(|id| ctx.files.get(id));
            match file {
                Some(f) if f.mime.starts_with("image/") => {
                    export_md_image(Some(f), None, ctx.labels)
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
                md_quote_lines(&block_inline_md(node))
            )
        }
        // paragraph（含存 MD 源码的段）/未知块：行内
        // 折回即 MD 源形（无标记时恒等原文）。
        _ => block_inline_md(node),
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
                Some(f) => export_md_image(Some(f), None, ctx.labels),
                None => {
                    let raw_url = attr_str(node, "url")
                        .or_else(|| attr_str(node, "src"))
                        .unwrap_or("");
                    let safe = safe_image_url(raw_url);
                    if safe.is_empty() {
                        export_md_image(
                            None,
                            fid.and_then(|id| {
                                ctx.att_names.get(id)
                            })
                            .map(String::as_str),
                            ctx.labels,
                        )
                    } else {
                        format!(
                            "![{}]({})",
                            ctx.labels.img_alt,
                            md_url(&safe)
                        )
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
                return block_inline_md(node);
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
        _ => block_inline_md(node),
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

fn gallery_md(node: &Value, ctx: &Ctx) -> String {
    let items = attrs(node)
        .and_then(|a| a.get("items"))
        .and_then(Value::as_array);
    let Some(items) = items else {
        return String::new();
    };
    items
        .iter()
        .filter_map(|item| {
            if let Some(fid) = item
                .get("fileId")
                .and_then(Value::as_str)
                .filter(|s| !s.is_empty())
            {
                return Some(export_md_image(
                    ctx.files.get(fid),
                    ctx.att_names.get(fid).map(String::as_str),
                    ctx.labels,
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
                format!(
                    "![{}]({})",
                    ctx.labels.img_alt,
                    md_url(&safe)
                )
            })
        })
        .collect::<Vec<_>>()
        .join("\n")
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
    ordered: bool,
    depth: usize,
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
            "  ".repeat(depth),
            mark,
            list_item_md(item)
        ));
        if let Some(subs) =
            item.get("children").and_then(Value::as_array)
        {
            for s in subs {
                match block_type(s) {
                    "bulleted-list" => {
                        list_md(s, false, depth + 1, out)
                    }
                    "numbered-list" => {
                        list_md(s, true, depth + 1, out)
                    }
                    _ => {}
                }
            }
        }
    }
}

/// 列表项自身行内内容的 MD 源形（子列表不在本
/// 行内、由 `list_md` 递归单独成行）。
fn list_item_md(item: &Value) -> String {
    let mut out = String::new();
    if item.get("text").is_some() {
        inline_node_md(item, false, &mut out);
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
            inline_node_md(k, false, &mut out);
        }
    }
    out
}

/// 块的行内面 MD 源形：自身 text（带本节点标记）
/// + 子节点逐个折回。
fn block_inline_md(node: &Value) -> String {
    let mut out = String::new();
    if node.get("text").is_some() {
        inline_node_md(node, false, &mut out);
    }
    if let Some(kids) =
        node.get("children").and_then(Value::as_array)
    {
        for k in kids {
            inline_node_md(k, false, &mut out);
        }
    }
    out
}

/// 原子头 JSON：节点字段面（剥 type/id/children/
/// text），键序由 serde_json Map 字典序定值、导出
/// 幂等。非对象节点回 `{}`。
fn atom_header_json(node: &Value) -> String {
    let mut obj = node.as_object().cloned().unwrap_or_default();
    for k in ["type", "id", "children", "text"] {
        obj.remove(k);
    }
    Value::Object(obj).to_string()
}

/// 列表原子内文：逐项 `[[moment-list-item:…]]` 拼
/// 接。项内文按 children 序折回——行内节点走
/// inline_node_md、子列表走原子臂递归（序守恒，
/// 不似块级 list_md 子列表另行）；项自身 text 在首。
fn list_atom_inner_md(node: &Value) -> String {
    let mut out = String::new();
    if let Some(items) = node.get("children").and_then(Value::as_array) {
        for item in items {
            let mut inner = String::new();
            if item.get("text").is_some() {
                inline_node_md(item, false, &mut inner);
            }
            if let Some(kids) =
                item.get("children").and_then(Value::as_array)
            {
                for k in kids {
                    inline_node_md(k, false, &mut inner);
                }
            }
            out.push_str(&crate::inline_atom::atom_to_md(
                "list-item",
                Some(&atom_header_json(item)),
                &inner,
            ));
        }
    }
    out
}

/// 行内节点 → MD 源形（`in_link` 时文本按链接
/// 文字口径转义）。链接节点三面 URL 来源全认；
/// 文本段带 `_link` 私有键（iOS runs 形）同按
/// 链接包裹。
fn inline_node_md(node: &Value, in_link: bool, out: &mut String) {
    // 行内原子（白名单全型嵌段落 children）：出 MD
    // 扩展语法保真（core::inline_atom 单源），不再压
    // 平为纯文本。块级同型不经此臂（block_md 分发在
    // 先，代码仍围栏、列表仍逐行、媒体仍文件表臂）；
    // heading/todo/列表项内原子同此形。字面型内文取
    // 纯文本不折标记（**/tex 逐字保真）；列表型内文
    // 逐项 list-item 子语法（子列表递归同形、项序与
    // 项内序守恒）；三期型头 JSON 为节点字段面（剥
    // type/id/children/text，attrs 与顶层键全保，附件
    // fileId/items 引用随头往返不丢）。
    if node.get("type").is_some()
        && crate::inline_atom::is_inline_atom_type(block_type(node))
    {
        let ty = block_type(node);
        let inner = if crate::inline_atom::is_literal_atom_type(ty) {
            plain_text(node)
        } else if matches!(ty, "bulleted-list" | "numbered-list") {
            list_atom_inner_md(node)
        } else {
            // 文本型与无内文型（divider/image/gallery
            // 规范形内文恒空、存量带 children 折回保字）。
            block_inline_md(node)
        };
        let header = if ty == "callout" {
            top_str(node, "calloutType")
                .or_else(|| attr_str(node, "calloutType"))
                .map(str::to_string)
        } else if crate::inline_atom::atom_md_has_header(ty) {
            Some(atom_header_json(node))
        } else if ty == "codeBlock" {
            // 带语言走头 JSON 形（只载归一 lang 位，
            // 余字段不入头）；无语言恒旧形逐字不变。
            crate::inline_atom::normalize_code_lang(attr_str(node, "lang"))
                .map(|lang| {
                    serde_json::json!({"attrs": {"lang": lang}}).to_string()
                })
        } else {
            None
        };
        out.push_str(&crate::inline_atom::atom_to_md(
            ty,
            header.as_deref(),
            &inner,
        ));
        return;
    }
    if block_type(node) == "link" && node.get("type").is_some() {
        let url = top_str(node, "url")
            .or_else(|| attr_str(node, "href"))
            .or_else(|| attr_str(node, "url"))
            .unwrap_or("");
        out.push('[');
        if node.get("text").is_some() {
            text_run_md(node, true, out);
        }
        if let Some(kids) =
            node.get("children").and_then(Value::as_array)
        {
            for k in kids {
                inline_node_md(k, true, out);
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
            text_run_md(node, true, &mut label);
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
        text_run_md(node, in_link, out);
        return;
    }
    if let Some(kids) =
        node.get("children").and_then(Value::as_array)
    {
        for k in kids {
            inline_node_md(k, in_link, out);
        }
    }
}

/// 文本段折回：公式段原样透传（标记不入公式内），
/// 普通段高亮切分后逐段包裹标记（高亮键整段
/// `==`、字面 `==` 切分同面）。
fn text_run_md(node: &Value, in_link: bool, out: &mut String) {
    let text = top_str(node, "text").unwrap_or("");
    if text.is_empty() {
        return;
    }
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
                    if hi {
                        out.push_str("==");
                        out.push_str(&wrapped);
                        out.push_str("==");
                    } else {
                        out.push_str(&wrapped);
                    }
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
        assert_eq!(
            export("标题 #1", doc),
            "# 标题 \\#1\n\n### 三级题\n\n正文 **源码** 原样\n\n\
             - [x] 已办\n\n- [ ] 未办\n\n> 引\n> 言\n\n---\n\n\
             ---✿---\n\n````\nlet s = \"```\";\n````\n\n\
             > [!WARNING]\n> 小心\n> 两行\n"
        );
        // 空标题不插标题行、空文档恰一换行。
        assert_eq!(export("", json!([])), "\n");
        assert_eq!(export("  ", json!([{"type":"divider"}])), "---\n");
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
        assert!(md.contains("==高====字面====双读=="), "{md}");
        // 公式段原样、标记只包普通段。
        assert!(md.contains("**式 **$x^2$** 尾**"), "{md}");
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
            "3. 甲项\n4. 乙项\n\n\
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
            "![图\\[1\\].png](data:image/png;base64,AAA=)\n\n\
             [图片：丢图.png]\n\n[图片]\n\n\
             ![图\\[1\\].png](data:image/png;base64,AAA=)\n\
             ![图片](https://x.y/a%20b.png)\n[图片：图片]\n\n\
             ![图\\[1\\].png](data:image/png;base64,AAA=)\n\n\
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
            "前\n\n[示例\\[站\\]](https://example.com)\n\n\
             ![图.png](data:image/png;base64,AAA=)\n\n说明：图注\n\n\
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
            "📎 丢失的歌.mp3\n\n\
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

    /// 围栏语言往返（I2 止损）：块级 attrs.lang 随围
    /// 栏开行导出、core 解析回 lang；原子带 lang 出头
    /// 形、md_line_to_children 回字段；无语言双形逐字
    /// 同存量（负对照）。
    #[test]
    fn code_lang_export_roundtrip() {
        let doc = json!([
            {"type":"codeBlock","attrs":{"lang":"rust"},
             "children":[{"text":"let x = 1;\nlet y = 2;"}]},
            {"type":"paragraph","children":[
                {"text":"前 "},
                {"type":"codeBlock","id":"k1","attrs":{"lang":"swift"},
                 "children":[{"text":"let a = 1"}]},
                {"text":" 后"}]}
        ]);
        let md = export("", doc);
        assert!(md.contains("```rust\nlet x = 1;"), "{md}");
        assert!(
            md.contains(
                "[[moment-code:{\"attrs\":{\"lang\":\"swift\"}}\\nlet a = 1]]"
            ),
            "{md}"
        );
        let blocks = crate::md::parse_md_document(&md);
        assert!(blocks.iter().any(|b| matches!(
            b,
            crate::md::MdBlock::Code { lang: Some(l), .. } if l == "rust"
        )));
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
        // 负对照：无语言块/原子导出逐字同存量形。
        let plain = export(
            "",
            json!([
                {"type":"codeBlock","children":[{"text":"x"}]},
                {"type":"paragraph","children":[
                    {"type":"codeBlock","children":[{"text":"y"}]}]}
            ]),
        );
        assert!(plain.contains("```\nx\n```"), "{plain}");
        assert!(plain.contains("[[moment-code:y]]"), "{plain}");
    }
}
