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
/// 超限篇不供并在 htmlMeta 标注截断。
const HTML_MAX_MEMOS: usize = 50;
const HTML_MAX_BYTES: usize = 4 * 1024 * 1024;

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
    for memo in &data.memos {
        let doc = serde_json::to_value(&memo.doc)
            .unwrap_or(serde_json::Value::Array(Vec::new()));
        let text = moment_core::memo_to_markdown(
            memo.title.as_deref().unwrap_or(""),
            &doc,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            &labels,
        );
        md.insert(memo.id.to_string(),
            serde_json::Value::String(text));
    }
    // HTML 同源供数：manifest 经 truth_snapshot
    // 只读真源（无迁移/对账副作用）；取不到时
    // manifest 按空表，附件名/类型回落 id/默认
    // mime 并在 htmlMeta 标注 manifestMissing。
    let manifest_raw = persist::truth_snapshot().await
        .map(|(_, m)| m);
    let manifest_missing = manifest_raw.is_none();
    let manifest_raw = manifest_raw.unwrap_or_else(|| "{}".into());
    let att_names = ex::manifest_att_names(&manifest_raw);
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
        if html_bytes + page.len() > HTML_MAX_BYTES
            && !html.is_empty()
        {
            break;
        }
        html_bytes += page.len();
        html.insert(memo.id.to_string(),
            serde_json::Value::String(page));
    }
    let html_provided = html.len();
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
        // 在席信号未暴露给本模块（见文件头），
        // 如实 null，不猜测。
        "editor": null,
        "settings": {
            "language": crate::i18n::current(),
            "languagePreference": local_get("moment_lang"),
            "toggles": {
                "diagAutodel": diag::autodel_enabled(),
            },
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
                        diag::set_autodel(on);
                        diag::log("PLUGIN", &format!(
                            "op settings_set_toggle ok \
                             key=diagAutodel value={on} \
                             src=plugin"));
                    }
                    _ => diag::log_warn("PLUGIN", &format!(
                        "op settings_set_toggle rejected \
                         key={key} src=plugin")),
                }
            }
            "settings_clear_weather_key"
            | "clear_weather_key" => {
                // Web 天气 key 仅部署注入、无用户
                // 自填覆盖仓，无可清之物；注入来源
                // 不变，如实记行不假成功。
                let provider = op.get("provider")
                    .and_then(|v| v.as_str()).unwrap_or("");
                diag::log_warn("PLUGIN", &format!(
                    "op settings_clear_weather_key \
                     unavailable provider={provider} \
                     (bundle-injected only) src=plugin"));
            }
            "delete_permanent" | "notes_delete_permanent" => {
                let id = op.get("id")
                    .or_else(|| op.get("memoId"))
                    .and_then(|v| v.as_str()).unwrap_or("");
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

/// 连接面五语文案单源：lang bridge.* 键注入
/// connection.js，本文件不另立文案表。
fn connection_strings() -> serde_json::Value {
    serde_json::json!({
        "bridge.cap_view": crate::i18n::t("bridge.cap_view"),
        "bridge.cap_edit": crate::i18n::t("bridge.cap_edit"),
        "bridge.cap_maintain": crate::i18n::t("bridge.cap_maintain"),
        "bridge.cap_uidrive": crate::i18n::t("bridge.cap_uidrive"),
        "bridge.disconnect": crate::i18n::t("bridge.disconnect"),
        "bridge.disconnect_confirm": crate::i18n::t("bridge.disconnect_confirm"),
        "bridge.disconnect_note": crate::i18n::t("bridge.disconnect_note"),
        "bridge.enable": crate::i18n::t("bridge.enable"),
        "bridge.fingerprint": crate::i18n::t("bridge.fingerprint"),
        "bridge.group_permissions": crate::i18n::t("bridge.group_permissions"),
        "bridge.hero_connect_note": crate::i18n::t("bridge.hero_connect_note"),
        "bridge.hero_connect_title": crate::i18n::t("bridge.hero_connect_title"),
        "bridge.hero_enable_note": crate::i18n::t("bridge.hero_enable_note"),
        "bridge.key_copied": crate::i18n::t("bridge.key_copied"),
        "bridge.key_copy": crate::i18n::t("bridge.key_copy"),
        "bridge.key_note": crate::i18n::t("bridge.key_note"),
        "bridge.key_saved": crate::i18n::t("bridge.key_saved"),
        "bridge.key_title": crate::i18n::t("bridge.key_title"),
        "bridge.pair_cancel": crate::i18n::t("bridge.pair_cancel"),
        "bridge.pair_cap_edit_note": crate::i18n::t("bridge.pair_cap_edit_note"),
        "bridge.pair_cap_maintain_note": crate::i18n::t("bridge.pair_cap_maintain_note"),
        "bridge.pair_cap_uidrive_note": crate::i18n::t("bridge.pair_cap_uidrive_note"),
        "bridge.pair_cap_view_note": crate::i18n::t("bridge.pair_cap_view_note"),
        "bridge.pair_confirm": crate::i18n::t("bridge.pair_confirm"),
        "bridge.pair_confirm_failed": crate::i18n::t("bridge.pair_confirm_failed"),
        "bridge.pair_expired": crate::i18n::t("bridge.pair_expired"),
        "bridge.pair_expires": crate::i18n::t("bridge.pair_expires"),
        "bridge.pair_fingerprint_hint": crate::i18n::t("bridge.pair_fingerprint_hint"),
        "bridge.pair_grant_title": crate::i18n::t("bridge.pair_grant_title"),
        "bridge.pair_plugin_note": crate::i18n::t("bridge.pair_plugin_note"),
        "bridge.pair_qr_hint": crate::i18n::t("bridge.pair_qr_hint"),
        "bridge.pair_qr_or_scan": crate::i18n::t("bridge.pair_qr_or_scan"),
        "bridge.pair_qr_same_session": crate::i18n::t("bridge.pair_qr_same_session"),
        "bridge.pair_qr_show": crate::i18n::t("bridge.pair_qr_show"),
        "bridge.pair_required": crate::i18n::t("bridge.pair_required"),
        "bridge.pair_restart": crate::i18n::t("bridge.pair_restart"),
        "bridge.pair_start": crate::i18n::t("bridge.pair_start"),
        "bridge.pair_start_failed_note": crate::i18n::t("bridge.pair_start_failed_note"),
        "bridge.pair_status_expired": crate::i18n::t("bridge.pair_status_expired"),
        "bridge.pair_status_pending": crate::i18n::t("bridge.pair_status_pending"),
        "bridge.pair_waiting": crate::i18n::t("bridge.pair_waiting"),
        "bridge.permission_adjust": crate::i18n::t("bridge.permission_adjust"),
        "bridge.permission_adjust_title": crate::i18n::t("bridge.permission_adjust_title"),
        "bridge.plugin_cancel": crate::i18n::t("bridge.plugin_cancel"),
        "bridge.reason_network": crate::i18n::t("bridge.reason_network"),
        "bridge.reason_timeout": crate::i18n::t("bridge.reason_timeout"),
        "bridge.reason_unknown": crate::i18n::t("bridge.reason_unknown"),
        "bridge.revoke_confirmed": crate::i18n::t("bridge.revoke_confirmed"),
        "bridge.revoke_pending": crate::i18n::t("bridge.revoke_pending"),
        "bridge.revoke_unconfirmed": crate::i18n::t("bridge.revoke_unconfirmed"),
        "bridge.scope_editor_note": crate::i18n::t("bridge.scope_editor_note"),
        "bridge.scope_read_locked": crate::i18n::t("bridge.scope_read_locked"),
        "bridge.scope_save": crate::i18n::t("bridge.scope_save"),
        "bridge.scopes_none": crate::i18n::t("bridge.scopes_none"),
        "bridge.state_backoff": crate::i18n::t("bridge.state_backoff"),
        "bridge.state_connecting": crate::i18n::t("bridge.state_connecting"),
        "bridge.state_off": crate::i18n::t("bridge.state_off"),
        "bridge.state_pairing": crate::i18n::t("bridge.state_pairing"),
        "bridge.state_revoked": crate::i18n::t("bridge.state_revoked"),
        "bridge.state_unpaired": crate::i18n::t("bridge.state_unpaired"),
        "bridge.status_connected_caps": crate::i18n::t("bridge.status_connected_caps"),
        "bridge.status_paired_link": crate::i18n::t("bridge.status_paired_link"),
        "bridge.status_paired_off": crate::i18n::t("bridge.status_paired_off"),
        "bridge.status_unpaired": crate::i18n::t("bridge.status_unpaired")
    })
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

pub(crate) fn open(mut data: Signal<BackupFile>) {
    let lang = crate::i18n::current();
    let strings = connection_strings().to_string();
    let banner = crate::i18n::t("bridge.uidrive_banner");
    let stop = crate::i18n::t("bridge.uidrive_stop");
    diag::log("PLUGIN",
        &format!("panel open memos={} src=plugin",
            data.read().memos.len()));
    spawn(async move {
        let snapshot = snapshot_json(&data.read().clone()).await;
        let script = format!(
            r#"(async () => {{
              try {{
                if (!window.MomentPluginHost) {{
                  for (const name of ['plugin-host.js',
                      'plugin-connection.js',
                      'plugin-panel.js',
                      'plugin-relay-client.js']) {{
                    const code = await (await fetch(
                      './' + name)).text();
                    (0, eval)(code);
                  }}
                }}
                let snap = {snapshot};
                // apply 回执：落盘成功/并发拒绝回告
                // JS，调用方不假成功（AI 与插件同路）。
                window.__mnApplyWaiters =
                  window.__mnApplyWaiters || {{}};
                window.__mnApplySeq =
                  (window.__mnApplySeq || 0);
                window.__mnApplyAck = (id, ok, code) => {{
                  const w = window.__mnApplyWaiters[id];
                  if (!w) return;
                  delete window.__mnApplyWaiters[id];
                  if (ok) w.resolve();
                  else w.reject(Object.assign(
                    new Error(code || 'apply_rejected'),
                    {{code: code || 'apply_rejected'}}));
                }};
                const applyAndWait = (memos, ops, baseMemos) =>
                  new Promise((resolve, reject) => {{
                    const id = ++window.__mnApplySeq;
                    window.__mnApplyWaiters[id] =
                      {{resolve, reject}};
                    setTimeout(() => {{
                      if (window.__mnApplyWaiters[id]) {{
                        delete window.__mnApplyWaiters[id];
                        reject(Object.assign(
                          new Error('apply_timeout'),
                          {{code: 'apply_timeout'}}));
                      }}
                    }}, 10000);
                    dioxus.send({{type: 'apply', id,
                      memos, ops, baseMemos}});
                  }});
                // 快照刷新：AI 调用前向 Rust 取现值，
                // 不认面板打开时的陈旧快照。
                window.__mnSnapWaiters =
                  window.__mnSnapWaiters || {{}};
                window.__mnSnapResolve = (id, fresh) => {{
                  const w = window.__mnSnapWaiters[id];
                  if (!w) return;
                  delete window.__mnSnapWaiters[id];
                  w(fresh);
                }};
                const freshSnapshot = () =>
                  new Promise((resolve) => {{
                    const id = ++window.__mnApplySeq;
                    window.__mnSnapWaiters[id] = resolve;
                    setTimeout(() => {{
                      if (window.__mnSnapWaiters[id]) {{
                        delete window.__mnSnapWaiters[id];
                        resolve(snap);
                      }}
                    }}, 5000);
                    dioxus.send({{type: 'snapshot', id}});
                  }});
                const liveGrants = () => {{
                  const scopes = window.MomentRelayClient
                    .getState().scopes || [];
                  return {{ read: scopes.includes('read'),
                    write: scopes.includes('write'),
                    ops: scopes.includes('ops'),
                    ui: scopes.includes('ui') }};
                }};
                const relayDispatcher = async (tool, args) => {{
                  snap = await freshSnapshot();
                  const d = window.MomentPluginHost
                    .makeDispatcher(snap, liveGrants(), {{}});
                  const manifest = {{ id: 'relay',
                    tools: window.MomentPluginHost
                      .REGISTRY.implemented }};
                  const out = await d.call(manifest, tool, args);
                  const changed = JSON.stringify(d.memos)
                    !== JSON.stringify(snap.memos);
                  if (changed || d.ops.length)
                    await applyAndWait(d.memos, d.ops,
                      snap.memos);
                  snap = {{...snap, memos: d.memos}};
                  return out;
                }};
                window.MomentRelayClient.configure(
                  {{dispatcher: relayDispatcher}});
                let lastConnState = '';
                window.MomentPluginPanel.openPanel({{
                  snapshot: snap,
                  lang: {lang:?},
                  connectionStrings: {strings},
                  grantsProvider: liveGrants,
                  uiBannerText: {banner:?},
                  uiStopText: {stop:?},
                  onConnectionState: (st) => {{
                    const sig = st.state + '/' + st.reason
                      + '/' + (st.scopes || []).join(',');
                    if (sig === lastConnState) return;
                    lastConnState = sig;
                    dioxus.send({{type: 'log', msg:
                      'connection state=' + st.state
                      + ' reason=' + (st.reason || '')
                      + ' paired=' + (st.paired ? 1 : 0)
                      + ' enabled=' + (st.enabled ? 1 : 0)
                      + ' scopes='
                      + (st.scopes || []).join(',')
                      + ' src=connection'}});
                  }},
                  onUiDrive: async (action, args) => {{
                    // 安全面免疫：连接面/横幅/面板内
                    // 一律落空拒绝（同 iOS moment.safety.*）。
                    const safety = (el) => !!(el && el.closest
                      && el.closest('#mn-plugin-panel,'
                        + '#mn-uidrive-banner,'
                        + '[data-moment-safety],'
                        + '[role=alertdialog]'));
                    const noTarget = () => Object.assign(
                      new Error('ui_drive_no_target'),
                      {{code: 'ui_drive_no_target'}});
                    const safetyErr = () => Object.assign(
                      new Error('ui_drive_safety_surface'),
                      {{code: 'ui_drive_safety_surface'}});
                    if (action === 'tap') {{
                      const el = document.elementFromPoint(
                        args.x, args.y);
                      if (!el) throw noTarget();
                      if (safety(el)) throw safetyErr();
                      const target = el.closest(
                        'button,a,input,select,textarea,'
                        + 'label,[role=button]');
                      if (!target || target.disabled)
                        throw noTarget();
                      if (safety(target)) throw safetyErr();
                      target.click();
                      return {{action, ok: true}};
                    }}
                    if (action === 'scroll') {{
                      const el = document.elementFromPoint(
                        window.innerWidth / 2,
                        window.innerHeight / 2);
                      if (safety(el)) throw safetyErr();
                      let node = el;
                      while (node && node !== document.body) {{
                        const st = getComputedStyle(node);
                        if (/(auto|scroll)/.test(
                            st.overflowY + st.overflowX)
                            && (node.scrollHeight
                                > node.clientHeight
                              || node.scrollWidth
                                > node.clientWidth))
                          break;
                        node = node.parentElement;
                      }}
                      const scroller = node
                        && node !== document.body
                        ? node : document.scrollingElement;
                      if (!scroller) throw noTarget();
                      scroller.scrollBy(args.dx || 0,
                        args.dy || 0);
                      return {{action, ok: true}};
                    }}
                    if (action === 'input') {{
                      const el = document.activeElement;
                      const editable = el && (el.isContentEditable
                        || el.tagName === 'INPUT'
                        || el.tagName === 'TEXTAREA');
                      if (!editable) throw noTarget();
                      if (safety(el)) throw safetyErr();
                      el.focus();
                      if (!document.execCommand('insertText',
                          false, String(args.text || ''))) {{
                        if (el.isContentEditable)
                          el.textContent += String(args.text || '');
                        else {{
                          el.value += String(args.text || '');
                          el.dispatchEvent(new Event('input',
                            {{bubbles: true}}));
                        }}
                      }}
                      return {{action, ok: true}};
                    }}
                    throw Object.assign(
                      new Error('ui_drive_unknown'),
                      {{code: 'ui_drive_unknown'}});
                  }},
                  onLog: (msg) => dioxus.send({{type:'log', msg}}),
                  snapshotProvider: async () => {{
                    snap = await freshSnapshot();
                    return snap;
                  }},
                  onApply: async (memos, ops, baseMemos) => {{
                    await applyAndWait(memos, ops,
                      baseMemos || snap.memos);
                    snap = {{...snap, memos}};
                  }},
                  onClose: () => dioxus.send({{type:'closed'}}),
                }});
                // 已开启且已配对/待配对：开面板即
                // 恢复连接/校准（同 iOS 进页校准）。
                const st0 = window.MomentRelayClient.getState();
                if (st0.enabled && st0.paired)
                  window.MomentRelayClient.connect();
                else if (st0.enabled && st0.pending)
                  window.MomentRelayClient.revalidatePairing();
              }} catch (e) {{
                dioxus.send({{type:'log',
                  msg:'panel load failed ' + (e && e.message || e)}});
                dioxus.send({{type:'closed'}});
              }}
            }})();"#
        );
        let mut eval = document::eval(&script);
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
                                "apply rejected concurrent                                  edit src=plugin");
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
