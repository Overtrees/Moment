//! 分享/下载兜底链单点（补丁债 B-3 收口）：附件打开
//!（blocks）、Diag 视窗导出（diag）、备份导出
//!（backup）三处此前各写一份同形态链——canShare 判定
//! → share 发起 → 结局分级、File → 对象 URL →
//! a[download] 点击 → revoke 的下载兜底，js_error_name
//! 更是逐字两份；其中备份路还走 JS eval 串在 JS 侧重建
//! File（文件名经 JSON 转义拼进脚本串）。手势激活时序
//! 敏感：share 发起必须在手势调用栈内同步完成，故本
//! 模块把「发起」与「等结局」拆两段——begin_share_file
//! 同步发起并交还 Promise，share_outcome 异步收结局；
//! 发起不跨 await 的口径与旧三处一致。新分享/下载入口
//! 一律经本模块，不得本地复刻。

use wasm_bindgen::JsCast;
use wasm_bindgen_futures::JsFuture;

/// JS 异常的 name 字段（share 拒绝分级：AbortError =
/// 用户取消、NotAllowedError = 激活失效/未授权，其余
/// 原名记录）。
pub(crate) fn js_error_name(e: &wasm_bindgen::JsValue) -> String {
    js_sys::Reflect::get(e, &wasm_bindgen::JsValue::from_str("name"))
        .ok()
        .and_then(|v| v.as_string())
        .unwrap_or_else(|| "Error".to_string())
}

/// 附件字节 → web_sys::File（原版 dataURLtoBlob + new
/// File 的等价构造）。mime 空时不设 type，File.type 为
/// 空串、canShare 与分享目标按文件名扩展兜底（原版
/// fi.type 缺省走 application/octet-stream 的终态等
/// 价）。
pub(crate) fn make_js_file(bytes: &[u8], name: &str, mime: &str) -> Option<web_sys::File> {
    let arr = js_sys::Uint8Array::from(bytes);
    let parts = js_sys::Array::new();
    parts.push(&arr);
    let opts = web_sys::FilePropertyBag::new();
    if !mime.is_empty() {
        opts.set_type(mime);
    }
    let f = web_sys::File::new_with_u8_array_sequence_and_options(&parts, name, &opts).ok();
    if f.is_none() {
        // 构造失败记行（feat_web_diag_decision_coverage）：
        // 此前 backup 路静默、blocks 路才有 file-error 行。
        crate::diag::log("EXPORT", &format!("make file failed: {name} src=share"));
    }
    f
}

/// 附件 Blob → web_sys::File（任务36）：Blob 本体
/// 以引用入 File 构造、零字节拷贝；name/mime 语义
/// 与 make_js_file 同（mime 空不设 type）。
pub(crate) fn make_js_file_from_blob(
    blob: &web_sys::Blob,
    name: &str,
    mime: &str,
) -> Option<web_sys::File> {
    let parts = js_sys::Array::new();
    parts.push(blob);
    let opts = web_sys::FilePropertyBag::new();
    if !mime.is_empty() {
        opts.set_type(mime);
    }
    let f = web_sys::File::new_with_blob_sequence_and_options(
        &parts.into(),
        name,
        &opts,
    )
    .ok();
    if f.is_none() {
        crate::diag::log("EXPORT", &format!("make file failed: {name} src=share"));
    }
    f
}

/// 分享结局（发起成功后由 share_outcome 收口）：Failed
/// 携带 JS 异常名，供调用方记结果行；发起本身失败
///（API 缺失/canShare 不过）不经本枚举——begin 返回
/// None，调用方走下载兜底。
pub(crate) enum ShareOutcome {
    Shared,
    Cancelled,
    Failed(String),
}

/// 同步发起分享：share/canShare 双 API 在场且
/// canShare({files}) 通过才调 share 并交还其 Promise；
/// 任一不满足返回 None（调用方同步降级下载）。本函数
/// 不跨 await，须在手势调用栈内直调。
fn nav_has_fn(nav: &web_sys::Navigator, key: &str) -> bool {
    let nav_js: wasm_bindgen::JsValue = nav.clone().into();
    js_sys::Reflect::get(&nav_js, &wasm_bindgen::JsValue::from_str(key))
        .map(|v| v.is_function())
        .unwrap_or(false)
}

pub(crate) fn begin_share_file(
    nav: &web_sys::Navigator,
    file: &web_sys::File,
    title: &str,
) -> Option<js_sys::Promise> {
    if nav_has_fn(nav, "share") && nav_has_fn(nav, "canShare") {
        let data = web_sys::ShareData::new();
        let files = js_sys::Array::new();
        files.push(file);
        data.set_files(&wasm_bindgen::JsValue::from(files));
        data.set_title(title);
        if nav.can_share_with_data(&data) {
            return Some(nav.share_with_data(&data));
        }
    }
    None
}

/// 等分享 Promise 结局并分级：resolve = Shared；
/// AbortError = Cancelled（用户取消）；其余拒绝 =
/// Failed(异常名)。
pub(crate) async fn share_outcome(promise: js_sys::Promise) -> ShareOutcome {
    match JsFuture::from(promise).await {
        Ok(_) => ShareOutcome::Shared,
        Err(e) => {
            let en = js_error_name(&e);
            if en == "AbortError" {
                ShareOutcome::Cancelled
            } else {
                ShareOutcome::Failed(en)
            }
        }
    }
}

/// 内容卡摘要（导出面「内容卡」）：正文各块纯文本以
/// 空格拼合、空白折叠，截 140 字（含省略号）——卡块
/// 无文本子节点自然不入摘要，链接/图片 URL 不外泄进
/// 分享文本。纯函数，单测锁截断与折叠。
pub(crate) fn content_card_summary(doc: &[moment_core::Node]) -> String {
    let joined = doc
        .iter()
        .map(|n| {
            // MD 源码块 plain_text 带标记（**加粗**/# 标题/
            // - 列表），内容卡是纯文本面，剥标记留文字。
            let raw = n.plain_text();
            let line = raw.trim().trim_start_matches(['#', '>', '-', '*', ' ']);
            line.replace("**", "")
                .replace("__", "")
                .replace("~~", "")
                .replace('`', "")
        })
        .collect::<Vec<_>>()
        .join(" ");
    let folded = joined.split_whitespace().collect::<Vec<_>>().join(" ");
    if folded.chars().count() <= 140 {
        folded
    } else {
        let head: String = folded.chars().take(139).collect();
        format!("{}…", head.trim_end())
    }
}

/// 内容卡纯文本组装：标题 + 摘要 + 来源，段间空行；
/// 摘要空时只留标题与来源（不留空段）。
pub(crate) fn content_card_text(title: &str, summary: &str, source: &str) -> String {
    if summary.trim().is_empty() {
        format!("{title}\n\n{source}")
    } else {
        format!("{title}\n\n{summary}\n\n{source}")
    }
}

/// 同步发起纯文本分享（内容卡）：share/canShare 双
/// API 在场且 canShare({title,text}) 通过才调 share；
/// 任一不满足返回 None，调用方同步回落剪贴板。须在
/// 手势调用栈内直调（同 begin_share_file 口径）。
pub(crate) fn begin_share_text(
    nav: &web_sys::Navigator,
    title: &str,
    text: &str,
) -> Option<js_sys::Promise> {
    if nav_has_fn(nav, "share") && nav_has_fn(nav, "canShare") {
        let data = web_sys::ShareData::new();
        data.set_title(title);
        data.set_text(text);
        if nav.can_share_with_data(&data) {
            return Some(nav.share_with_data(&data));
        }
    }
    None
}

/// 同步发起剪贴板写入（内容卡回落）：clipboard API
/// 缺失返回 None；Promise 结局由 copy_outcome 收口。
/// 须在手势调用栈内直调保用户激活。
pub(crate) fn begin_copy_text(
    nav: &web_sys::Navigator,
    text: &str,
) -> Option<js_sys::Promise> {
    let nav_js: wasm_bindgen::JsValue = nav.clone().into();
    let has_clipboard = js_sys::Reflect::get(
        &nav_js,
        &wasm_bindgen::JsValue::from_str("clipboard"),
    )
    .map(|v| !v.is_undefined() && !v.is_null())
    .unwrap_or(false);
    if has_clipboard {
        return Some(nav.clipboard().write_text(text));
    }
    None
}

/// 等剪贴板 Promise 结局：Ok 或 Err(异常名)。
pub(crate) async fn copy_outcome(
    promise: js_sys::Promise,
) -> Result<(), String> {
    JsFuture::from(promise)
        .await
        .map(|_| ())
        .map_err(|e| js_error_name(&e))
}

/// 下载兜底（原版 att-hint 分支的 else 路径）：Blob →
/// 对象 URL → a[download] 程序化点击 → 即刻 revoke。
/// 返回是否投递成功（点击已发起）。
pub(crate) fn download_blob(blob: &web_sys::Blob, name: &str) -> bool {
    // 投递失败记行（feat_web_diag_decision_coverage）：本
    // 函数是下载兜底的单点，此前各失败支静默回 false 且
    // 调用方多不查返回值——下载实际未投递时 Diag 还呈
    // 成功象；失败因在此收口记一行。
    let Some(window) = web_sys::window() else {
        crate::diag::log("EXPORT", &format!("download failed {name}: no window src=share"));
        return false;
    };
    let Some(doc) = window.document() else {
        crate::diag::log("EXPORT", &format!("download failed {name}: no document src=share"));
        return false;
    };
    let Ok(url) = web_sys::Url::create_object_url_with_blob(blob) else {
        crate::diag::log("EXPORT", &format!("download failed {name}: object url src=share"));
        return false;
    };
    let mut delivered = false;
    if let Ok(el) = doc.create_element("a") {
        let a: web_sys::HtmlAnchorElement = el.unchecked_into();
        a.set_href(&url);
        a.set_download(name);
        a.click();
        delivered = true;
    } else {
        crate::diag::log("EXPORT", &format!("download failed {name}: anchor create src=share"));
    }
    let _ = web_sys::Url::revoke_object_url(&url);
    delivered
}

/// 字节直下载：建 Blob 后走 download_blob（备份 zip
/// 路口径，MIME 由调用方给）。
pub(crate) fn download_bytes(bytes: &[u8], name: &str, mime: &str) -> bool {
    let arr = js_sys::Uint8Array::from(bytes);
    let parts = js_sys::Array::new();
    parts.push(&arr);
    let opts = web_sys::BlobPropertyBag::new();
    opts.set_type(mime);
    match web_sys::Blob::new_with_u8_array_sequence_and_options(&parts, &opts) {
        Ok(blob) => download_blob(&blob, name),
        Err(_) => {
            crate::diag::log("EXPORT", &format!("download failed {name}: blob construct src=share"));
            false
        }
    }
}

#[cfg(test)]
mod card_tests {
    use super::*;

    fn para(text: &str) -> moment_core::Node {
        moment_core::Node {
            node_type: Some("paragraph".to_string()),
            children: Some(vec![moment_core::Node {
                text: Some(text.to_string()),
                ..Default::default()
            }]),
            ..Default::default()
        }
    }

    #[test]
    fn summary_folds_whitespace_and_joins_blocks() {
        let doc = vec![para("第一段\n  多行"), para(""), para("第二段")];
        assert_eq!(content_card_summary(&doc), "第一段 多行 第二段");
    }

    #[test]
    fn summary_strips_markdown_markers() {
        let doc = vec![para("**加粗**开头"), para("# 标题"), para("- [ ] 待办")];
        assert_eq!(content_card_summary(&doc), "加粗开头 标题 [ ] 待办");
    }

    #[test]
    fn summary_caps_at_140_chars_with_ellipsis() {
        let doc = vec![para(&"字".repeat(200))];
        let s = content_card_summary(&doc);
        assert_eq!(s.chars().count(), 140);
        assert!(s.ends_with('…'));
        // 负对照：恰 140 字不截、不加省略号。
        let exact = vec![para(&"字".repeat(140))];
        assert_eq!(content_card_summary(&exact).chars().count(), 140);
        assert!(!content_card_summary(&exact).ends_with('…'));
    }

    #[test]
    fn card_text_sections_and_empty_summary() {
        assert_eq!(
            content_card_text("标题", "摘要", "来自 Moment"),
            "标题\n\n摘要\n\n来自 Moment"
        );
        assert_eq!(
            content_card_text("标题", "  ", "来自 Moment"),
            "标题\n\n来自 Moment"
        );
    }
}
