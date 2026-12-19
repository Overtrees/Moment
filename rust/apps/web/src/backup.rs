//! 备份 provider 边界：备份包（格式冻结的 ZIP，见
//! moment_core 的 BackupZipWriter / read_backup_zip_from）的送出
//! 与取回通道。备份页（settings::BackupView）只经此边界与
//! 通道打交道：导出把包字节交给 provider.store，导入从
//! provider.fetch 取回包字节；包的生成/校验/落库、确认底
//! 表、toast 与历史仍归备份页，provider 只搬运字节。
//!
//! 现有 provider：
//! - FileProvider（ProviderId::File）：本地文件通道。送出 =
//!   系统分享面板（可存「文件」App / iCloud Drive 等），
//!   不支持或失败回落浏览器下载；取回 = 备份页隐藏文件
//!   input 已选定的文件（选择动作由导入行 label 原生触发，
//!   fetch 只读已选文件，与旧 pick_file_bytes 同行为）。
//!
//! 预留 provider（只留接口位与类型，无实现、无 UI 入口）：
//! - CloudKitProvider（ProviderId::CloudKit）：接入条件 =
//!   用户本人 Apple Developer Program 会员与 CloudKit JS
//!   容器就绪；届时为其实现 BackupProvider 并在 current()
//!   处按配置切换，备份页与备份包格式不动。

use wasm_bindgen::JsCast;
use wasm_bindgen_futures::JsFuture;

use crate::diag;

/// 备份通道标识（Diag 口径用）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum ProviderId {
    File,
    CloudKit,
}

impl ProviderId {
    pub(crate) fn as_str(&self) -> &'static str {
        match self {
            ProviderId::File => "file",
            ProviderId::CloudKit => "cloudkit",
        }
    }
}

/// provider.store 的结果：经分享面板送达 / 用户在分享面板
/// 取消（什么都不做）/ 已回落下载送达。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum StoreOutcome {
    Shared,
    Cancelled,
    Downloaded,
}

/// 备份 provider 边界。store/fetch 只搬运备份包字节，不碰
/// 包格式与数据落库。
pub(crate) trait BackupProvider {
    fn id(&self) -> ProviderId;
    /// 送出一个备份包（导出方向）。
    async fn store(&self, filename: &str, bytes: &[u8]) -> StoreOutcome;
    /// 取回一个备份包（恢复方向）：(文件名, 字节)；用户
    /// 取消或来源无数据返回 None。
    async fn fetch(&self) -> Option<(String, Vec<u8>)>;
}

/// 当前启用的 provider（文件通道）。CloudKit 接入后在此按
/// 配置切换，调用方不变。
pub(crate) fn current() -> FileProvider {
    FileProvider
}

/// 本地文件通道（见模块头）。
pub(crate) struct FileProvider;

impl BackupProvider for FileProvider {
    fn id(&self) -> ProviderId {
        ProviderId::File
    }

    async fn store(&self, filename: &str, bytes: &[u8]) -> StoreOutcome {
        let outcome = match try_share_zip(bytes, filename).await {
            ShareOutcome::Shared => StoreOutcome::Shared,
            ShareOutcome::Cancelled => StoreOutcome::Cancelled,
            ShareOutcome::Fallback => {
                crate::share::download_bytes(bytes, filename, "application/zip");
                StoreOutcome::Downloaded
            }
        };
        diag::log(
            "EXPORT",
            &format!(
                "provider={} store {filename} -> {outcome:?}",
                self.id().as_str()
            ),
        );
        outcome
    }

    async fn fetch(&self) -> Option<(String, Vec<u8>)> {
        let got = pick_file_bytes().await;
        if got.is_none() {
            // 无文件回落记行（feat_web_diag_decision_coverage）：
            // 取消/无文件此前静默 None，与「没点导入」不可分。
            diag::log(
                "IMPORT",
                &format!("provider={} fetch -> none (cancelled or no file) src=backup", self.id().as_str()),
            );
        }
        if let Some((name, bytes)) = &got {
            diag::log(
                "IMPORT",
                &format!(
                    "provider={} fetch {name} {}B",
                    self.id().as_str(),
                    bytes.len()
                ),
            );
        }
        got
    }
}

/// CloudKit provider 的接口位：类型先行，实现待接入（接入
/// 条件与切换点见模块头与 current()）。刻意不实现
/// BackupProvider、无 UI 入口，避免出现假通道。
#[allow(dead_code)]
pub(crate) struct CloudKitProvider;

enum ShareOutcome {
    Shared,
    Cancelled,
    Fallback,
}

/// 系统分享（crate::share 单点）：字节 → File →
/// canShare 判定 → 系统分享。返回 shared/cancelled/
/// fallback。旧实现走 JS eval 串在 JS 侧 fetch Blob
/// URL 重建 File（文件名经 JSON 转义拼进脚本串），与
/// 其余两处分享链同形态不同实现；B-3 收口后改调单点
/// 的 Rust 链，结局口径不变（拒绝非取消 → fallback
/// 走下载）。
async fn try_share_zip(bytes: &[u8], filename: &str) -> ShareOutcome {
    let Some(file) = crate::share::make_js_file(bytes, filename, "application/zip") else {
        return ShareOutcome::Fallback;
    };
    let Some(window) = web_sys::window() else {
        return ShareOutcome::Fallback;
    };
    let Some(promise) = crate::share::begin_share_file(&window.navigator(), &file, filename)
    else {
        return ShareOutcome::Fallback;
    };
    match crate::share::share_outcome(promise).await {
        crate::share::ShareOutcome::Shared => ShareOutcome::Shared,
        crate::share::ShareOutcome::Cancelled => ShareOutcome::Cancelled,
        crate::share::ShareOutcome::Failed(en) => {
            // 回落原因记行（feat_web_diag_decision_coverage）：
            // 此前异常名在此被丢弃、回落下载原因不可读。
            diag::log(
                "EXPORT",
                &format!("share failed ({en}), falling back to download src=backup"),
            );
            ShareOutcome::Fallback
        }
    }
}

/// 导入 input 复位单点（同文件重选须先清值，
/// 否则 change 不触发）：备份与 MD 两导入面共用。
fn reset_import_input(input: &web_sys::HtmlInputElement) {
    input.set_value("");
}

/// 读导入文件：返回 (文件名, 字节)。文件名供历史条目 detail
/// （原版 restore 条目 detail = file.name）。
async fn pick_file_bytes() -> Option<(String, Vec<u8>)> {
    let window = web_sys::window()?;
    let doc = window.document()?;
    let input: web_sys::HtmlInputElement = doc.get_element_by_id("file-import")?.dyn_into().ok()?;
    let file = input.files()?.get(0)?;
    let name = file.name();
    let buf = JsFuture::from(file.array_buffer()).await.ok()?;
    let arr = js_sys::Uint8Array::new(&buf);
    let bytes = arr.to_vec();
    reset_import_input(&input);
    Some((name, bytes))
}

/// MD 资产包导入取回（线 AM）：读 `md-file-import`
/// input 的全部已选文件，相对路径取
/// webkitRelativePath（文件夹选择时保目录结构，
/// 散文件回落 basename），字节逐个读入。
pub(crate) async fn fetch_md_import_files(
) -> Vec<moment_core::MdImportFile> {
    let mut out: Vec<moment_core::MdImportFile> = Vec::new();
    let Some(window) = web_sys::window() else {
        return out;
    };
    let Some(doc) = window.document() else {
        return out;
    };
    let Some(input) = doc
        .get_element_by_id("md-file-import")
        .and_then(|el| el.dyn_into::<web_sys::HtmlInputElement>().ok())
    else {
        return out;
    };
    let Some(files) = input.files() else {
        return out;
    };
    for i in 0..files.length() {
        let Some(file) = files.get(i) else {
            continue;
        };
        let rel = js_sys::Reflect::get(
            &file,
            &wasm_bindgen::JsValue::from_str("webkitRelativePath"),
        )
        .ok()
        .and_then(|v| v.as_string())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| file.name());
        let Ok(buf) = JsFuture::from(file.array_buffer()).await else {
            diag::log(
                "IMPORT",
                &format!("md import file read failed: {rel} src=md-import"),
            );
            continue;
        };
        let bytes = js_sys::Uint8Array::new(&buf).to_vec();
        out.push(moment_core::MdImportFile {
            path: rel,
            bytes,
        });
    }
    reset_import_input(&input);
    diag::log(
        "IMPORT",
        &format!("md import fetched files={} src=md-import", out.len()),
    );
    out
}
