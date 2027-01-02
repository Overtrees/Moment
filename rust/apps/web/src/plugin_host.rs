//! Web 插件宿主入口（feat/web-plugin-host 首波）：
//! 设置页行打开商店/已安装面板（plugin-host/host.js
//! + panel.js 懒加载，不进冷启关键路径）；快照面
//! 分发（memos 落盘态 + core MD 导出同源 + HTML
//! 导出同源 + settings/rescue/ops/backup 供数），
//! 写面 ops 回主线程落盘：快照未被并发编辑改动
//! 才应用，否则拒绝并记 Diag（不静默覆盖）。
//!
//! 快照供数口径（如实标注，不假供）：
//! - html：与单篇 HTML 导出同一函数
//!   editor::export::doc_to_html（模型渲染支，
//!   附件经 collect_export_files + manifest 真源
//!   truth_snapshot 只读取得）；大库只供最近
//!   HTML_MAX_MEMOS 篇（updatedAt 降序）且总量
//!   ≤ HTML_MAX_BYTES，htmlMeta 标注 provided/
//!   total/truncated，未供篇 export_note 回
//!   tool_unavailable_on_web（host 既有口径）。
//! - editor：面板仅从设置页打开，open() 只收
//!   data 信号；编辑器在席信号（main.rs App 的
//!   selected）未向本模块暴露，取不到 → null
//!   （host 回 seated:false），不猜测在席。
//! - settings：language 现值/偏好、toggles
//!   （diagAutodel 真源 diag::autodel_enabled）、
//!   weather 只报注入状态与来源，绝不回 key 值
//!   （只 eval 布尔在位判定）。
//! - rescue：Web 无安全模式机制，safeMode 恒
//!   false 如实；readOnly/occupied/unavailable
//!   取 persist 真值，rescueLogPending 为外壳
//!   救援日志键在位判定。
//! - ops：Web 无 OPS 指令系统，supported:false、
//!   各面 null，不冒充已生效。
//! - backupSnapshots：Web 无可恢复快照仓（备份
//!   面只有文件导出/导入 + moment_backup_history
//!   历史），恒空数组 + backupHistory 实供历史
//!   条目，backup_restore_snapshot 如实不可用。
use dioxus::prelude::*;
use moment_core::BackupFile;

use crate::diag;
use crate::editor::export as ex;
use crate::persist;

/// HTML 快照体积门：最近篇数与总量双上限，
/// 超限篇不供并在 htmlMeta 标注截断。总量门
/// 对首篇同等生效（2026-12-30 真机点扩展
/// Web 重进：旧判据首篇豁免、且先整页生成
/// 后才量体积，大附件篇的 dataURL 页无界
/// 进快照脚本串，Safari 标签内存峰值被打
/// 爆重载走开屏）；生成前先以 manifest 附件
/// size 估算 base64 体积，超剩余预算整篇
/// 跳过不生成，后续小篇仍供。
const HTML_MAX_MEMOS: usize = 50;
const HTML_MAX_BYTES: usize = 4 * 1024 * 1024;
/// MD 快照总量门（同因）：全库 MD 无界进
/// 快照串同为峰值源，超限篇不供、mdMeta
/// 标注截断，export_note 缺供如实回
/// tool_unavailable_on_web 不部分导出。
const MD_MAX_BYTES: usize = 4 * 1024 * 1024;

/// 快照体积裁定纯核心（锁行为单测面）：
/// 估算体积超剩余预算即不供（首篇不豁免）。
fn snapshot_fits(used: usize, est: usize,
                 max: usize) -> bool {
    used <= max && est <= max - used
}

fn local_get(key: &str) -> Option<String> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| s.get_item(key).ok().flatten())
}

/// 天气 key 注入在位判定：只回布尔，key 值不
/// 进 Rust 内存、不进快照（与 weather.rs 注入
/// 口径同源：__APP_CONFIG__ 次选 MynoteConstants）。
fn weather_injected(field: &str) -> bool {
    let js = format!(
        "(()=>{{try{{var a=window.__APP_CONFIG__||{{}};\
         var b=window.MynoteConstants||{{}};\
         return !!(a.{field}||b.{field})}}catch(e){{return false}}}})()"
    );
    js_sys::eval(&js)
        .ok()
        .and_then(|v| v.as_bool())
        .unwrap_or(false)
}

fn weather_state(field: &str) -> serde_json::Value {
    if weather_injected(field) {
        serde_json::json!({"state": "set", "source": "bundle"})
    } else {
        serde_json::json!({"state": "empty", "source": "none"})
    }
}

async fn snapshot_json(data: &BackupFile) -> String {
    let labels = moment_core::ExportMdLabels {
        image_named: crate::i18n::t("export.md_image_named"),
        image_plain: crate::i18n::t("export.md_image_plain"),
        img_alt: crate::i18n::t("export.img_alt"),
        att_name: crate::i18n::t("export.att_name"),
        caption: crate::i18n::t("export.md_caption"),
        callout_note: crate::i18n::t("callout.note"),
        callout_tip: crate::i18n::t("callout.tip"),
        callout_warning: crate::i18n::t("callout.warning"),
        callout_important: crate::i18n::t("callout.important"),
        callout_caution: crate::i18n::t("callout.caution"),
    };
    let mut md = serde_json::Map::new();
    let mut md_bytes = 0usize;
    for memo in &data.memos {
        if md_bytes >= MD_MAX_BYTES { break; }
        let doc = serde_json::to_value(&memo.doc)
            .unwrap_or(serde_json::Value::Array(Vec::new()));
        let text = moment_core::memo_to_markdown(
            memo.title.as_deref().unwrap_or(""),
            &doc,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            &labels,
        );
        if !snapshot_fits(md_bytes, text.len(),
                          MD_MAX_BYTES) {
            continue;
        }
        md_bytes += text.len();
        md.insert(memo.id.to_string(),
            serde_json::Value::String(text));
    }
    let md_provided = md.len();
    // HTML 同源供数：manifest 经 truth_snapshot
    // 只读真源（无迁移/对账副作用）；取不到时
    // manifest 按空表，附件名/类型回落 id/默认
    // mime 并在 htmlMeta 标注 manifestMissing。
    let manifest_raw = persist::truth_snapshot().await
        .map(|(_, m)| m);
    let manifest_missing = manifest_raw.is_none();
    let manifest_raw = manifest_raw.unwrap_or_else(|| "{}".into());
    let att_names = ex::manifest_att_names(&manifest_raw);
    // 附件 size 表（生成前估算门）：manifest
    // 缺 size 的附件按未知处理——估算只作下
    // 界，生成后实量门兜底（首篇同门）。
    let att_sizes: std::collections::HashMap<String, u64> =
        serde_json::from_str::<serde_json::Value>(
            &manifest_raw)
            .ok()
            .and_then(|v| v.get("attachments")
                .and_then(|a| a.as_object()).cloned())
            .map(|obj| obj.iter().filter_map(|(id, e)| {
                e.get("size").and_then(|s| s.as_u64())
                    .map(|s| (id.clone(), s))
            }).collect())
            .unwrap_or_default();
    let mut recent: Vec<&moment_core::Memo> =
        data.memos.iter().collect();
    recent.sort_by_key(|m| {
        std::cmp::Reverse(m.updated_at.to_millis().unwrap_or(0))
    });
    let mut html = serde_json::Map::new();
    let mut html_bytes = 0usize;
    for memo in recent.iter().take(HTML_MAX_MEMOS) {
        let title = memo.title.clone().unwrap_or_default();
        let subtitle = format!(
            "{} · {}",
            crate::list::time_ago(&memo.updated_at),
            crate::i18n::tf(
                "editor.words",
                &[("n", &ex::export_char_count(&memo.doc)
                    .to_string())],
            )
        );
        let avatar = data.avatars.as_ref()
            .and_then(|a| a.get(&memo.id.to_string()))
            .and_then(|v| v.as_str())
            .map(|s| s.to_string());
        // 生成前估算门：附件 base64 膨胀 4/3 +
        // 头像 dataURL + 页骨架余量，超剩余预
        // 算整篇跳过不生成（不先把大页造出来
        // 再丢弃，峰值在生成期）。
        let att_est: usize = ex::export_doc_file_ids(
                &memo.doc).iter()
            .filter_map(|id| att_sizes.get(id))
            .map(|s| (*s as usize) * 4 / 3 + 64)
            .sum();
        let est = att_est
            + avatar.as_ref().map(|a| a.len())
                .unwrap_or(0)
            + 64 * 1024;
        if !snapshot_fits(html_bytes, est,
                          HTML_MAX_BYTES) {
            continue;
        }
        let files = ex::collect_export_files(
            &memo.doc, &manifest_raw).await;
        let assets = ex::ExportAssets {
            css: String::new(),
            snapshot_html: None,
            chrome_html: None,
            header_height: 0.0,
            dark: crate::scheme_is_dark(),
            vars: Vec::new(),
            root_font_size: String::new(),
            layout: "single".to_string(),
        };
        let page = ex::doc_to_html(
            &title,
            &memo.doc,
            &subtitle,
            avatar.as_deref(),
            &crate::editor::effective_bg(&memo.bg_color),
            &assets,
            &files,
            &att_names,
            memo.layout.as_ref(),
            moment_core::ExportImageOptions::default(),
        );
        // 生成后实量门（估算下界的兜底）：首
        // 篇同门不豁免，超限跳过本篇、后续
        // 小篇仍供（旧 break 令一超限全断供）。
        if !snapshot_fits(html_bytes, page.len(),
                          HTML_MAX_BYTES) {
            continue;
        }
        html_bytes += page.len();
        html.insert(memo.id.to_string(),
            serde_json::Value::String(page));
    }
    let html_provided = html.len();
    // 快照体积决策行（分叉点留痕）：重进再现
    // 时一行分清快照峰值面与面板装载面。
    diag::log("PLUGIN", &format!(
        "snapshot memos={} md={}/{}B html={}/{}B \
         src=plugin",
        data.memos.len(), md_provided, md_bytes,
        html_provided, html_bytes));
    let backup_history: Vec<serde_json::Value> =
        local_get("moment_backup_history")
            .and_then(|raw| serde_json::from_str(&raw).ok())
            .unwrap_or_default();
    serde_json::json!({
        "generatedAt": js_sys::Date::now() as i64,
        "memos": data.memos,
        "md": md,
        "html": html,
        "htmlMeta": {
            "provided": html_provided,
            "total": data.memos.len(),
            "truncated": html_provided < data.memos.len(),
            "order": "updatedAt desc",
            "maxMemos": HTML_MAX_MEMOS,
            "maxBytes": HTML_MAX_BYTES,
            "bytes": html_bytes,
            "manifestMissing": manifest_missing,
        },
        "mdMeta": {
            "provided": md_provided,
            "total": data.memos.len(),
            "truncated": md_provided < data.memos.len(),
            "maxBytes": MD_MAX_BYTES,
            "bytes": md_bytes,
        },
        // 在席信号未暴露给本模块（见文件头），
        // 如实 null，不猜测。
        "editor": null,
        "settings": {
            "language": crate::i18n::current(),
            "languagePreference": local_get("moment_lang"),
            "toggles": {
                "diagAutodel": diag::autodel_enabled(),
                // 2026-12-28 缺口补齐两键真源：
                // 回收自动清理默认开、diag trace
                // 默认关（与 iOS 白名单同集）。
                "recycleAutopurge":
                    crate::recycle::autopurge_enabled(),
                "diagTrace": diag::trace_enabled(),
            },
            // 开启自动删除确认面报数供数（与诊断页
            // UI 确认同判据 diag::autodel_expired_count，
            // panel 插件面确认同门同数）。
            "diagAutodelExpired":
                diag::autodel_expired_count(),
            "fontSize": local_get("sj_fontsize"),
            "weather": {
                "qweather": weather_state("QWEATHER_API_KEY"),
                "caiyun": weather_state("CAIYUN_API_KEY"),
            },
        },
        "rescue": {
            "platform": "web",
            "safeMode": false,
            "readOnly": persist::is_readonly(),
            "occupied": persist::is_occupied(),
            "unavailable": persist::is_unavailable(),
            "rescueLogPending":
                local_get("moment_rescue_log_v1").is_some(),
        },
        "ops": {
            "platform": "web",
            "supported": false,
            "bootApplied": null,
            "cached": null,
            "lastFetchedAt": null,
            "converged": null,
        },
        "backupSnapshots": [],
        "backupHistory": backup_history,
        "backupMeta": {
            "restorable": false,
            "reason": "web has no snapshot store; \
                backup is file export/import only",
        },
        "diag": [],
    }).to_string()
}

/// apply 侧 ops 真执行（panel 转发、memos 落盘
/// 成功后逐项执行并记 Diag）：settings 写走
/// 既有真源（i18n::apply_lang / diag::set_autodel）；
/// delete_permanent 走回收定删唯一漏斗
/// recycle::commit_pending_deletion（panel 须把
/// 待删篇保留在 memos 内转发，漏斗负责摘行 +
/// 孤儿附件回收）；其余（editor 导航/rescue
/// 动作/backup 恢复/ops 命令/weather 清 key）
/// Web 能力不足或无此机制，逐项记 warn 如实
/// 呈现，不假成功。
async fn apply_side_ops(
    data: Signal<BackupFile>,
    ops: &[serde_json::Value],
) {
    for op in ops {
        let name = op.get("op")
            .and_then(|v| v.as_str()).unwrap_or("");
        match name {
            "settings_set_language" | "set_language" => {
                let code = op.get("code")
                    .or_else(|| op.get("language"))
                    .and_then(|v| v.as_str()).unwrap_or("");
                if !crate::i18n::LANGS.iter()
                    .any(|l| l.code == code)
                {
                    diag::log_warn("PLUGIN", &format!(
                        "op settings_set_language rejected \
                         code={code} src=plugin"));
                    continue;
                }
                match crate::i18n::apply_lang(code).await {
                    Ok(()) => diag::log("PLUGIN", &format!(
                        "op settings_set_language ok \
                         code={code} src=plugin")),
                    Err(e) => diag::log_warn("PLUGIN",
                        &format!("op settings_set_language \
                            failed code={code} err={e} \
                            src=plugin")),
                }
            }
            "settings_set_toggle" | "set_toggle" => {
                let key = op.get("key")
                    .and_then(|v| v.as_str()).unwrap_or("");
                let value = op.get("value")
                    .and_then(|v| v.as_bool());
                match (key, value) {
                    ("diagAutodel", Some(on)) => {
                        // 同门根治：开启（关→开）即刻
                        // purge 过期归档，与诊断页 UI
                        // 同确认门——panel 确认后 op 带
                        // confirmed:true 才执行；直注
                        // op 绕 panel 无确认恒拒。关闭
                        // 与已开重设不确认（UI 同口径）。
                        let confirmed = op.get("confirmed")
                            .and_then(|v| v.as_bool())
                            .unwrap_or(false);
                        if on && !diag::autodel_enabled()
                            && !confirmed
                        {
                            diag::log_warn("PLUGIN",
                                "op settings_set_toggle \
                                 rejected key=diagAutodel \
                                 (confirm required) \
                                 src=plugin");
                            continue;
                        }
                        diag::set_autodel(on);
                        diag::log("PLUGIN", &format!(
                            "op settings_set_toggle ok \
                             key=diagAutodel value={on} \
                             src=plugin"));
                    }
                    ("recycleAutopurge", Some(on)) => {
                        let ok = crate::recycle::
                            set_autopurge_enabled(on);
                        diag::log("PLUGIN", &format!(
                            "op settings_set_toggle ok \
                             key=recycleAutopurge \
                             value={on} persisted={ok} \
                             src=plugin"));
                    }
                    ("diagTrace", Some(on)) => {
                        diag::set_trace_enabled(on);
                        diag::log("PLUGIN", &format!(
                            "op settings_set_toggle ok \
                             key=diagTrace value={on} \
                             src=plugin"));
                    }
                    _ => diag::log_warn("PLUGIN", &format!(
                        "op settings_set_toggle rejected \
                         key={key} src=plugin")),
                }
            }
            "settings_clear_weather_key"
            | "clear_weather_key" => {
                // 自填 key 仓在天气插件 secret
                // 配置，host.js 已清本地仓并派发
                // 首页刷新；部署注入来源不变，
                // 此处只记账不重复清。
                let provider = op.get("provider")
                    .and_then(|v| v.as_str()).unwrap_or("");
                diag::log("PLUGIN", &format!(
                    "op settings_clear_weather_key \
                     provider={provider} \
                     (plugin secret cleared, bundle \
                     unchanged) src=plugin"));
            }
            "delete_permanent" | "notes_delete_permanent" => {
                let id = op.get("id")
                    .or_else(|| op.get("memoId"))
                    .and_then(|v| v.as_str()).unwrap_or("");
                // 锁定篇定删须用户验证，插件面无验证门
                // ——直接拒绝（回收页手动定删先验证）。
                if data.read().memos.iter()
                    .any(|m| m.id.to_string() == id && m.is_locked())
                {
                    diag::log_warn("PLUGIN", &format!(
                        "op delete_permanent rejected \
                         id={id} (locked, auth required) src=plugin"));
                    continue;
                }
                let armed_at = data.read().memos.iter()
                    .find(|m| m.id.to_string() == id)
                    .and_then(|m| m.deleted_at);
                let Some(armed_at) = armed_at else {
                    diag::log_warn("PLUGIN", &format!(
                        "op delete_permanent rejected \
                         id={id} (absent or not \
                         soft-deleted) src=plugin"));
                    continue;
                };
                // 定删漏斗需 manifest/undo 信号：
                // manifest 取只读真源现值建信号，
                // undo 本面无 toast 恒 None。
                let manifest_raw = persist::truth_snapshot()
                    .await.map(|(_, m)| m)
                    .unwrap_or_else(|| "{}".into());
                let manifest = Signal::new(manifest_raw);
                let undo = Signal::new(None);
                let ok = crate::recycle::commit_pending_deletion(
                    data, manifest, undo, id, armed_at);
                if ok {
                    diag::log("PLUGIN", &format!(
                        "op delete_permanent ok id={id} \
                         src=plugin"));
                } else {
                    diag::log_warn("PLUGIN", &format!(
                        "op delete_permanent skipped \
                         id={id} src=plugin"));
                }
            }
            "editor_open" | "editor_focus_block"
            | "editor_save_now" | "open_editor" => {
                // 导航信号（main.rs selected）未向
                // 本模块暴露，opts.onNavigate 由
                // 主线注入时 panel 侧执行；转发到
                // 此处即未接线，如实记行。
                diag::log_warn("PLUGIN", &format!(
                    "op {name} unavailable \
                     (nav not wired) src=plugin"));
            }
            "backup_restore_snapshot"
            | "restore_snapshot" => {
                let sid = op.get("snapshotId")
                    .and_then(|v| v.as_str()).unwrap_or("");
                diag::log_warn("PLUGIN", &format!(
                    "op backup_restore_snapshot \
                     unavailable snapshotId={sid} \
                     (no snapshot store on web) \
                     src=plugin"));
            }
            _ if name.starts_with("rescue_")
                || name.starts_with("ops_") =>
            {
                diag::log_warn("PLUGIN", &format!(
                    "op {name} unavailable on web \
                     src=plugin"));
            }
            _ => {}
        }
    }
}

/// 规范 JSON 串（键排序+数字归一）：apply 并发
/// 守卫比对现值与调用方基准，JS 往返不误判。
fn canonical_json(v: &serde_json::Value) -> String {
    match v {
        serde_json::Value::Object(map) => {
            let mut keys: Vec<&String> = map.keys().collect();
            keys.sort();
            let inner: Vec<String> = keys.iter()
                .map(|k| format!("{:?}:{}",
                    k, canonical_json(&map[*k])))
                .collect();
            format!("{{{}}}", inner.join(","))
        }
        serde_json::Value::Array(items) => format!(
            "[{}]",
            items.iter().map(canonical_json)
                .collect::<Vec<_>>().join(",")),
        serde_json::Value::Number(n) => n.as_f64()
            .map(|f| format!("{f}"))
            .unwrap_or_else(|| n.to_string()),
        other => other.to_string(),
    }
}

/// 附件单件上限（与 attachment-handles.js
/// LIMITS.attachmentMaxBytes / iOS 同值，
/// conformance 对账）。
const ATTACHMENT_MAX_BYTES: u64 = 33554432;

/// 附件 resolve 真存储面（276）：篇属主校验
/// （附件须被该篇文档引用）+ 锁定篇只回
/// locked 不回名/字节 + manifest 名/类型 +
/// IDB 字节 base64。不存在回 null（面板注册
/// 表回 attachment_not_found），超限回码。
async fn attachment_resolve(
    data: Signal<BackupFile>,
    note_id: &str,
    attachment_id: &str,
) -> Result<serde_json::Value, &'static str> {
    let (locked, owned) = {
        let backup = data.read();
        let Some(memo) = backup.memos.iter()
            .find(|m| m.id.to_string() == note_id)
        else {
            return Ok(serde_json::Value::Null);
        };
        (memo.is_locked(),
         ex::export_doc_file_ids(&memo.doc)
            .iter().any(|id| id == attachment_id))
    };
    if locked {
        return Ok(serde_json::json!({"locked": true}));
    }
    if !owned {
        return Ok(serde_json::Value::Null);
    }
    let manifest_raw = persist::truth_snapshot().await
        .map(|(_, m)| m).unwrap_or_else(|| "{}".into());
    let manifest: serde_json::Value =
        serde_json::from_str(&manifest_raw)
            .unwrap_or(serde_json::Value::Null);
    let entry = manifest.get("attachments")
        .and_then(|a| a.get(attachment_id));
    let name = entry.and_then(|e| e.get("name"))
        .and_then(|v| v.as_str())
        .unwrap_or(attachment_id).to_string();
    let mime = entry.and_then(|e| e.get("type"))
        .and_then(|v| v.as_str())
        .unwrap_or("application/octet-stream")
        .to_string();
    let Some(blob) =
        persist::get_attachment_blob(attachment_id).await
    else {
        return Ok(serde_json::Value::Null);
    };
    if crate::blobio::blob_size(&blob)
        > ATTACHMENT_MAX_BYTES
    {
        return Err("attachment_too_large");
    }
    let buf = wasm_bindgen_futures::JsFuture::from(
        blob.array_buffer()).await
        .map_err(|_| "attachment_not_found")?;
    let bytes = js_sys::Uint8Array::new(&buf).to_vec();
    Ok(serde_json::json!({
        "locked": false, "name": name, "mime": mime,
        "dataB64": moment_core::base64::encode(&bytes),
    }))
}

/// 附件 commit 真落块（276）：锁定篇拒、字节
/// 经入店漏斗（去重+manifest 登记）落 IDB、
/// 附件块追加篇末并落盘；落盘失败回滚内存
/// 篇集不假成功。回 {attachmentId, blockId}。
async fn attachment_commit(
    mut data: Signal<BackupFile>,
    manifest: Signal<String>,
    note_id: &str,
    name: &str,
    mime: &str,
    data_b64: &str,
) -> Result<serde_json::Value, &'static str> {
    let locked = {
        let backup = data.read();
        let Some(memo) = backup.memos.iter()
            .find(|m| m.id.to_string() == note_id)
        else {
            return Err("attachment_not_found");
        };
        memo.is_locked()
    };
    if locked {
        return Err("note_locked");
    }
    let bytes = moment_core::base64::decode(data_b64);
    if moment_core::base64::encode(&bytes) != data_b64 {
        return Err("invalid_params");
    }
    if bytes.len() as u64 > ATTACHMENT_MAX_BYTES {
        return Err("attachment_too_large");
    }
    let Some(blob) =
        crate::blobio::blob_from_bytes(&bytes, mime)
    else {
        return Err("invalid_params");
    };
    let stamp = js_sys::Date::now() as u64;
    let rand = (js_sys::Math::random() * 1e9) as u64;
    let new_fid = format!("att-plugin-{stamp}-{rand}");
    let fid = match crate::attach::store_attachment(
        manifest, name, mime, &blob, new_fid).await
    {
        Ok(stored) => stored.fid().to_string(),
        Err(crate::attach::StoreErr::StorageFull) =>
            return Err("plugin_quota_exceeded"),
        Err(_) => return Err("invalid_params"),
    };
    let block_id = format!("blk-plugin-{stamp}-{rand}");
    let node_json = if mime.starts_with("image/") {
        serde_json::json!({"type": "image",
            "id": block_id, "children": [],
            "attrs": {"fileId": fid}})
    } else {
        serde_json::json!({"type": "attachment",
            "id": block_id, "children": [],
            "attrs": {"fileId": fid},
            "name": name, "status": "done",
            "image": false})
    };
    let node: moment_core::Node =
        serde_json::from_value(node_json)
            .map_err(|_| "invalid_params")?;
    let prior = data.read().clone();
    {
        let mut backup = data.write();
        let Some(memo) = backup.memos.iter_mut()
            .find(|m| m.id.to_string() == note_id)
        else {
            return Err("attachment_not_found");
        };
        memo.doc.push(node);
    }
    let backup = data.read().clone();
    if persist::save_backup_full(&backup).await.is_err() {
        data.set(prior);
        return Err("invalid_params");
    }
    diag::log("PLUGIN", &format!(
        "attachment commit note={note_id} fid={fid} \
         bytes={} src=plugin", bytes.len()));
    Ok(serde_json::json!({
        "attachmentId": fid, "blockId": block_id }))
}

pub(crate) fn open(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
) {
    launch(data, manifest, None);
}

/// 插件命令可见集单点（PHASE3 §3 四位）：
/// 读已安装账与逐插件授权账（commands.js
/// 同键同形），声明位 ∩ 授权开 ∩ 插件启用
/// ∩ title/keywords 检索（slash 检索、余位
/// 空查询全显）；锁定篇 slash/noteMenu 恒
/// 空、toolbar/home 照常（phase3-host 契约
/// 参照同口径）。判定单源 commands.js
/// visibleCommands，本层读同一本机账镜像
/// 渲染（宿主原生行，插件禁自绘）。
/// 回 (pluginId, pluginName, commandId, title)。
pub(crate) fn command_rows(
    placement: &str,
    filter: &str,
    locked: bool,
) -> Vec<(String, String, String, String)> {
    if locked
        && (placement == "slash"
            || placement == "noteMenu")
    {
        return Vec::new();
    }
    let ls = |key: &str| -> Option<serde_json::Value> {
        let raw = web_sys::window()?
            .local_storage().ok()??
            .get_item(key).ok()??;
        serde_json::from_str(&raw).ok()
    };
    let (Some(plugins), grants) = (
        ls("moment_web_plugins_v1"),
        ls("moment_web_command_grants_v1")
            .unwrap_or(serde_json::Value::Null),
    ) else {
        return Vec::new();
    };
    let q = filter.trim().to_lowercase();
    let mut out = Vec::new();
    let Some(plugins) = plugins.as_object() else {
        return out;
    };
    let mut ids: Vec<&String> = plugins.keys().collect();
    ids.sort();
    for id in ids {
        let rec = &plugins[id];
        if rec.get("enabled")
            .and_then(|v| v.as_bool()) == Some(false)
        {
            continue;
        }
        if grants.get(id)
            .and_then(|g| g.get("commands"))
            .and_then(|v| v.as_bool()) != Some(true)
        {
            continue;
        }
        let manifest = &rec["manifest"];
        let pname = manifest.get("name")
            .and_then(|v| v.as_str())
            .unwrap_or(id.as_str()).to_string();
        let Some(cmds) = manifest
            .pointer("/contributes/commands")
            .and_then(|v| v.as_array())
        else {
            continue;
        };
        for c in cmds {
            let (Some(cid), Some(title)) = (
                c.get("id").and_then(|v| v.as_str()),
                c.get("title").and_then(|v| v.as_str()),
            ) else {
                continue;
            };
            let placed = c.get("placements")
                .and_then(|v| v.as_array())
                .map(|ps| ps.iter().any(
                    |p| p.as_str() == Some(placement)))
                .unwrap_or(false);
            if !placed {
                continue;
            }
            let hit = q.is_empty()
                || title.to_lowercase().contains(&q)
                || c.get("keywords")
                    .and_then(|v| v.as_array())
                    .map(|ks| ks.iter().any(|k| {
                        k.as_str().map(|k| {
                            k.to_lowercase().contains(&q)
                        }).unwrap_or(false)
                    }))
                    .unwrap_or(false);
            if hit {
                out.push((id.clone(), pname.clone(),
                    cid.to_string(), title.to_string()));
            }
        }
    }
    out
}

/// 命令位点击运行（PHASE3 §3 四位）：同懒
/// 加载 + env 通道，面板 headless 只跑不
/// 呈现；命令门（声明∩授权∩启用）在面板
/// runInstalled 执行前复核。placement 认
/// 点击面，home 无当前篇 note/block 空串，
/// 锁定篇不带选区（connection 建 invocation
/// 时锁定门再守）。
#[allow(clippy::too_many_arguments)]
pub(crate) fn run_command(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    plugin_id: String,
    command_id: String,
    placement: String,
    note_id: String,
    block_id: String,
    selection_text: String,
    locked: bool,
) {
    launch(data, manifest,
        Some((plugin_id, command_id, placement,
            note_id, block_id, selection_text,
            locked)));
}

#[allow(clippy::type_complexity)]
fn launch(
    mut data: Signal<BackupFile>,
    manifest: Signal<String>,
    command: Option<(
        String, String, String, String, String,
        String, bool)>,
) {
    let lang = crate::i18n::current();
    diag::log("PLUGIN",
        &format!("panel open memos={} command={} src=plugin",
            data.read().memos.len(),
            command.as_ref().map(|c| c.1.as_str())
                .unwrap_or("-")));
    let entry = match &command {
        None => "await window.MomentConnection.bootstrap"
            .to_string(),
        Some(_) => "await window.MomentConnection.runCommand"
            .to_string(),
    };
    let cmd_args = match &command {
        None => String::new(),
        Some((pid, cid, place, nid, bid, sel,
              locked)) => format!(
            ", pluginId: {}, commandId: {}, \
             placement: {}, noteId: {}, \
             blockId: {}, selectionText: {}, \
             locked: {}",
            serde_json::to_string(pid)
                .unwrap_or_default(),
            serde_json::to_string(cid)
                .unwrap_or_default(),
            serde_json::to_string(place)
                .unwrap_or_default(),
            serde_json::to_string(nid)
                .unwrap_or_default(),
            serde_json::to_string(bid)
                .unwrap_or_default(),
            serde_json::to_string(sel)
                .unwrap_or_default(),
            locked),
    };
    // 首点即时反馈 + 防重入（2026-12-31 双路实证
    // 首点延迟/未跳转、次点才进）：旧链先生成全库
    // 快照、再串行 fetch 19 脚本（约 870KB）才挂
    // 面板，首点全程无任何呈现。现点击同步段即挂
    // 加载壳（同 id，openPanel 挂载时整替），脚本
    // 并行 fetch 后按声明序 eval，快照生成与脚本
    // 加载并发（见 spawn 内）；在飞重入直接拒，
    // 不叠开两轮 bootstrap。
    let mut shell_eval = if command.is_none() {
        let title = serde_json::to_string(
            &crate::i18n::t("settings.extensions"))
            .unwrap_or_default();
        let loading = serde_json::to_string(
            &crate::i18n::t("media.loading"))
            .unwrap_or_default();
        Some(document::eval(&format!(
            "if (window.__mnPanelLaunching \
               || document.getElementById('mn-plugin-panel')) \
               {{ dioxus.send(0); }} else {{ \
               window.__mnPanelLaunching = true; \
               const root = document.createElement('div'); \
               root.id = 'mn-plugin-panel'; \
               root.setAttribute('role', 'dialog'); \
               root.setAttribute('aria-busy', 'true'); \
               root.dataset.mnLoading = '1'; \
               root.style.cssText = 'position:fixed;inset:0;' \
                 + 'z-index:var(--z-plugin-panel);' \
                 + 'background:var(--mn-root-bg,var(--primary-bg));' \
                 + 'display:flex;flex-direction:column;' \
                 + 'align-items:center;justify-content:center;' \
                 + 'gap:12px;color:var(--glass-label-color);'; \
               const titleEl = document.createElement('div'); \
               titleEl.textContent = {title}; \
               titleEl.style.cssText = 'font-size:16px;' \
                 + 'font-weight:var(--font-weight-bold);'; \
               const loadEl = document.createElement('div'); \
               loadEl.textContent = {loading}; \
               loadEl.style.cssText = 'font-size:13px;'; \
               root.append(titleEl, loadEl); \
               document.body.appendChild(root); \
               dioxus.send(1); }}"
        )))
    } else {
        None
    };
    spawn(async move {
        if let Some(ev) = shell_eval.as_mut() {
            if ev.recv::<i64>().await.unwrap_or(0) == 0 {
                diag::log("PLUGIN",
                    "panel open deduped in-flight src=plugin");
                return;
            }
        }
        let script = format!(
            r#"(async () => {{
              window.__mnLaunchSnapshot = new Promise(
                (r) => {{ window.__mnLaunchSnapshotResolve = r; }});
              try {{
                if (!window.MomentPluginHost) {{
                  const names = ['plugin-share.js',
                      'plugin-config.js',
                      'plugin-card-layout-hosts.js',
                      'plugin-net.js',
                      'plugin-attachment-handles.js',
                      'plugin-commands.js',
                      'plugin-triggers.js',
                      'plugin-ai.js',
                      'plugin-host.js',
                      'plugin-card-layout.js',
                      'plugin-connection.js',
                      'plugin-card-style.js',
                      'plugin-theme-layout.js',
                      'plugin-note-card-style.js',
                      'plugin-export-theme.js',
                      'plugin-icon-pack.js',
                      'plugin-block-layout.js',
                      'plugin-widget.js',
                      'plugin-panel.js',
                      'plugin-relay-client.js'];
                  const codes = await Promise.all(names.map(
                    async (name) => await (await fetch(
                      './' + name)).text()));
                  for (const code of codes) (0, eval)(code);
                  dioxus.send({{type:'log',
                    msg:'panel scripts loaded'}});
                }}
                // 安全面注册表识别（host.js
                // SAFETY_SURFACES）：安装/配对/吊销/
                // 配置/分享/锁定验证以 data-safety
                // 标记，界面操控落点命中即拒。连接
                // 面 bootstrap 钩子判面板整面/横幅/
                // data-moment-safety/alertdialog，
                // 此处包裹 openPanel 补注册表标记
                // 识别，两判据并集不互替。
                const panelApi = window.MomentPluginPanel;
                if (panelApi && !panelApi.__mnSafetyWrapped) {{
                  const origOpen = panelApi.openPanel;
                  panelApi.openPanel = (opts) => {{
                    const inner = opts.onUiDrive;
                    return origOpen({{ ...opts,
                      onUiDrive: async (action, args) => {{
                        const el = action === 'input'
                          ? document.activeElement
                          : (args
                              && typeof args.x === 'number'
                              && typeof args.y === 'number')
                            ? document.elementFromPoint(
                                args.x, args.y)
                            : action === 'scroll'
                              ? document.elementFromPoint(
                                  window.innerWidth / 2,
                                  window.innerHeight / 2)
                              : null;
                        if (el && el.closest
                            && el.closest('[data-safety]'))
                          throw Object.assign(
                            new Error(
                              'ui_drive_safety_surface'),
                            {{code:
                              'ui_drive_safety_surface'}});
                        if (!inner) throw Object.assign(
                          new Error('ui_drive_unknown'),
                          {{code: 'ui_drive_unknown'}});
                        return inner(action, args);
                      }} }});
                  }};
                  panelApi.__mnSafetyWrapped = true;
                }}
                dioxus.send({{type:'log',
                  msg:'panel bootstrap dispatch'}});
                const snapshot =
                  await window.__mnLaunchSnapshot;
                {entry}({{
                  snapshot,
                  lang: {lang:?},
                  send: (m) => dioxus.send(m){cmd_args},
                }});
              }} catch (e) {{
                const shell = document
                  .getElementById('mn-plugin-panel');
                if (shell && shell.dataset.mnLoading)
                  shell.remove();
                dioxus.send({{type:'log',
                  msg:'panel load failed '
                    + (e && e.message || e)}});
                dioxus.send({{type:'closed'}});
              }} finally {{
                window.__mnPanelLaunching = false;
              }}
            }})();"#
        );
        // 脚本加载与快照生成并发：eval 创建即起 fetch，
        // 快照随后生成并 resolve 注入，不再串行排队。
        let mut eval = document::eval(&script);
        let snapshot = snapshot_json(&data.read().clone()).await;
        let _ = document::eval(&format!(
            "window.__mnLaunchSnapshotResolve({snapshot}); \
             dioxus.send(null);"
        ));
        loop {
            let Ok(msg) = eval.recv::<serde_json::Value>().await
            else { break };
            match msg.get("type").and_then(|v| v.as_str()) {
                Some("log") => {
                    let text = msg.get("msg")
                        .and_then(|v| v.as_str()).unwrap_or("");
                    diag::log("PLUGIN",
                        &format!("{text} src=plugin"));
                }
                Some("snapshot") => {
                    let id = msg.get("id")
                        .and_then(|v| v.as_u64()).unwrap_or(0);
                    let data2 = data;
                    spawn(async move {
                        let fresh = snapshot_json(
                            &data2.read().clone()).await;
                        let _ = document::eval(&format!(
                            "window.__mnSnapResolve({id},{fresh})"));
                    });
                }
                Some("attachmentResolve") => {
                    let id = msg.get("id")
                        .and_then(|v| v.as_u64()).unwrap_or(0);
                    let note_id = msg.get("noteId")
                        .and_then(|v| v.as_str())
                        .unwrap_or("").to_string();
                    let att_id = msg.get("attachmentId")
                        .and_then(|v| v.as_str())
                        .unwrap_or("").to_string();
                    let data2 = data;
                    spawn(async move {
                        let (ok, value, code) = match
                            attachment_resolve(
                                data2, &note_id, &att_id)
                                .await
                        {
                            Ok(v) => (true, v, ""),
                            Err(c) => (false,
                                serde_json::Value::Null, c),
                        };
                        let _ = document::eval(&format!(
                            "window.__mnAttResolve({id},\
                             {ok},{value},{code:?})"));
                    });
                }
                Some("attachmentCommit") => {
                    let id = msg.get("id")
                        .and_then(|v| v.as_u64()).unwrap_or(0);
                    let field = |k: &str| msg.get(k)
                        .and_then(|v| v.as_str())
                        .unwrap_or("").to_string();
                    let (note_id, name, mime, b64) = (
                        field("noteId"), field("name"),
                        field("mime"), field("dataB64"));
                    let data2 = data;
                    spawn(async move {
                        let (ok, value, code) = match
                            attachment_commit(data2, manifest,
                                &note_id, &name, &mime, &b64)
                                .await
                        {
                            Ok(v) => (true, v, ""),
                            Err(c) => (false,
                                serde_json::Value::Null, c),
                        };
                        let _ = document::eval(&format!(
                            "window.__mnAttResolve({id},\
                             {ok},{value},{code:?})"));
                    });
                }
                Some("apply") => {
                    let id = msg.get("id")
                        .and_then(|v| v.as_u64()).unwrap_or(0);
                    let ack = |ok: bool, code: &str| {
                        let _ = document::eval(&format!(
                            "window.__mnApplyAck({id},{ok},                             {code:?})"));
                    };
                    // 并发守卫：现值与调用方基准
                    // （快照刷新时刻 memos）规范比对，
                    // 第三方改动即拒不静默覆盖。
                    let Some(memos) = msg.get("memos")
                        .cloned()
                        .and_then(|v| serde_json::from_value::<
                            Vec<moment_core::Memo>>(v).ok())
                    else {
                        diag::log_warn("PLUGIN",
                            "apply rejected bad memos src=plugin");
                        ack(false, "apply_bad_memos");
                        continue;
                    };
                    if let Some(base) = msg.get("baseMemos") {
                        let current = serde_json::to_value(
                            &data.read().memos)
                            .unwrap_or_default();
                        if canonical_json(&current)
                            != canonical_json(base)
                        {
                            diag::log_warn("PLUGIN",
                                "apply rejected concurrent edit src=plugin");
                            ack(false, "concurrent_edit");
                            continue;
                        }
                    }
                    let ops: Vec<serde_json::Value> = msg
                        .get("ops")
                        .and_then(|v| v.as_array())
                        .cloned().unwrap_or_default();
                    data.write().memos = memos;
                    let backup = data.read().clone();
                    match persist::save_backup_full(&backup).await {
                        Ok(()) => {
                            diag::log("PLUGIN", &format!(
                                "apply ok ops={} src=plugin",
                                ops.len()));
                            apply_side_ops(data, &ops).await;
                            ack(true, "");
                        }
                        Err(e) => {
                            diag::log_warn("PLUGIN",
                                &format!("apply save failed {e:?} src=plugin"));
                            ack(false, "apply_save_failed");
                        }
                    }
                }
                _ => break,
            }
        }
    });
}

#[cfg(test)]
mod tests {
    use super::snapshot_fits;

    #[test]
    fn snapshot_budget_first_page_not_exempt() {
        // 首篇（used=0）超总量门即不供——旧
        // 豁免判据在此必红（负对照）。
        assert!(!snapshot_fits(0, 5_000_000,
                               4 * 1024 * 1024));
        // 恰达上限供、超一字节不供。
        assert!(snapshot_fits(0, 4 * 1024 * 1024,
                              4 * 1024 * 1024));
        assert!(!snapshot_fits(4 * 1024 * 1024, 1,
                               4 * 1024 * 1024));
        // 大篇跳过后小篇仍供（used 不被大篇
        // 污染）：预算内小篇恒 fits。
        assert!(snapshot_fits(3_000_000, 500_000,
                              4 * 1024 * 1024));
        // 溢出不回绕误供。
        assert!(!snapshot_fits(usize::MAX, 1,
                               usize::MAX));
    }
}

/// toolbar/home 位插件命令面（PHASE3 §3）：
/// 宿主原生胶囊行（图标+标题），无可见命
/// 令整面不呈现；toolbar 挂编辑页底部悬浮
/// （Web 无 mdBar 对应物，本面即工具栏
/// 位），home 挂首页页眉。点击现取选区与
/// 所在块（toolbar，锁定不带选区），运行
/// 认 run_command 单点、面板复核门。安全
/// 面标记 moment.safety.commands 不可代点。
#[component]
pub(crate) fn PluginCommandBar(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    placement: String,
    memo_id: String,
    locked: bool,
) -> Element {
    let rows = command_rows(&placement, "", locked);
    if rows.is_empty() {
        return rsx! {};
    }
    let cls = if placement == "toolbar" {
        "plugin-toolbar"
    } else {
        "plugin-home-commands"
    };
    rsx! {
        div { class: "{cls}",
            role: "toolbar",
            "aria-label": "{crate::i18n::t(\"bridge.plugin_commands\")}",
            for (pid, pname, cid, ctitle) in rows {
                button {
                    class: "plugin-command-capsule",
                    "data-safety": "moment.safety.commands",
                    "data-plugin-command": "{pid}:{cid}",
                    "aria-label": "{ctitle}，{pname}",
                    onclick: {
                        let placement = placement.clone();
                        let memo_id = memo_id.clone();
                        move |_| {
                            // 选区/块现取（toolbar
                            // 用户手势面）：选区认
                            // window.getSelection，
                            // 块认锚点最近 data-bid；
                            // home 无当前篇恒空。
                            let (mut block_id, mut sel) =
                                (String::new(),
                                 String::new());
                            if placement == "toolbar"
                                && !locked
                            {
                                if let Some(win) =
                                    web_sys::window()
                                {
                                    if let Ok(Some(s)) =
                                        win.get_selection()
                                    {
                                        sel = s
                                            .to_string()
                                            .as_string()
                                            .unwrap_or_default();
                                        if let Some(node) =
                                            s.anchor_node()
                                        {
                                            use wasm_bindgen::JsCast;
                                            let el = node
                                                .clone()
                                                .dyn_into::<web_sys::Element>()
                                                .ok()
                                                .or_else(|| node
                                                    .parent_element());
                                            if let Some(el) = el {
                                                if let Ok(Some(host)) =
                                                    el.closest("[data-bid]")
                                                {
                                                    block_id = host
                                                        .get_attribute("data-bid")
                                                        .unwrap_or_default();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            diag::log("PLUGIN",
                                &format!(
                                "command click plugin={pid} \
                                 command={cid} \
                                 placement={placement} \
                                 note={memo_id} \
                                 src=plugin-{placement}"));
                            run_command(
                                data, manifest,
                                pid.clone(), cid.clone(),
                                placement.clone(),
                                memo_id.clone(),
                                block_id, sel, locked);
                        }
                    },
                    span { class: "icon-tone-plugin",
                        crate::icons::Icon { name: "hub".to_string(), size: 16, stroke_width: "1.9".to_string(), stroke: "currentColor".to_string() }
                    }
                    span { "{ctitle}" }
                }
            }
        }
    }
}
