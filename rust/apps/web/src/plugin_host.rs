//! Web 插件宿主入口（feat/web-plugin-host 首波）：
//! 设置页行打开商店/已安装面板（plugin-host/host.js
//! + panel.js 懒加载，不进冷启关键路径）；快照面
//! 分发（memos 落盘态 + core MD 导出同源），写面
//! ops 回主线程落盘：快照未被并发编辑改动才应用，
//! 否则拒绝并记 Diag（不静默覆盖）。
use dioxus::prelude::*;
use moment_core::BackupFile;

use crate::diag;
use crate::persist;

fn snapshot_json(data: &BackupFile) -> String {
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
    serde_json::json!({
        "memos": data.memos,
        "md": md,
        "diag": [],
    }).to_string()
}

pub(crate) fn open(mut data: Signal<BackupFile>) {
    let snapshot = snapshot_json(&data.read());
    let snapshot_memos = serde_json::to_string(&data.read().memos)
        .unwrap_or_default();
    let lang = crate::i18n::current();
    diag::log("PLUGIN",
        &format!("panel open memos={} src=plugin",
            data.read().memos.len()));
    spawn(async move {
        let script = format!(
            r#"(async () => {{
              try {{
                if (!window.MomentPluginHost) {{
                  const h = await (await fetch('./plugin-host.js')).text();
                  (0, eval)(h);
                  const p = await (await fetch('./plugin-panel.js')).text();
                  (0, eval)(p);
                }}
                window.MomentPluginPanel.openPanel({{
                  snapshot: {snapshot},
                  lang: {lang:?},
                  onLog: (msg) => dioxus.send({{type:'log', msg}}),
                  onApply: async (memos, ops) => {{
                    dioxus.send({{type:'apply', memos, ops}});
                  }},
                  onClose: () => dioxus.send({{type:'closed'}}),
                }});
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
                Some("apply") => {
                    let current = serde_json::to_string(
                        &data.read().memos).unwrap_or_default();
                    if current != snapshot_memos {
                        diag::log_warn("PLUGIN",
                            "apply rejected concurrent edit src=plugin");
                        continue;
                    }
                    let Some(memos) = msg.get("memos")
                        .cloned()
                        .and_then(|v| serde_json::from_value::<
                            Vec<moment_core::Memo>>(v).ok())
                    else {
                        diag::log_warn("PLUGIN",
                            "apply rejected bad memos src=plugin");
                        continue;
                    };
                    let n_ops = msg.get("ops")
                        .and_then(|v| v.as_array())
                        .map(|a| a.len()).unwrap_or(0);
                    data.write().memos = memos;
                    let backup = data.read().clone();
                    match persist::save_backup_full(&backup).await {
                        Ok(()) => diag::log("PLUGIN",
                            &format!("apply ok ops={n_ops} src=plugin")),
                        Err(e) => diag::log_warn("PLUGIN",
                            &format!("apply save failed {e:?} src=plugin")),
                    }
                }
                _ => break,
            }
        }
    });
}
