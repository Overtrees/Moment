//! 导出主题生效派生单点（exportTheme v1，
//! docs/EXPORT-THEME.md）：只认选择键所指且
//! 已装、启用、声明有效的件；仅安装多件
//! 未选恒 None（默认文档）。详情选择面
//! （plugin-host/export-theme.js effectiveId）
//! 与导出消费同认此口径。令牌解析认 core
//! export_theme 单源。
use serde_json::Value;

/// 主题选择键单源（与 iOS
/// ExportThemeSelection.key / Web
/// export-theme.js SELECTION_KEY 逐字同值）。
/// 非 wasm 原生单测不读存储、只锁字面。
#[cfg_attr(not(target_arch = "wasm32"), allow(dead_code))]
pub const SELECTION_KEY: &str =
    "moment.exportTheme.selectedPluginId.v1";
/// 已装插件账键（plugin-host/host.js 同键）。
#[cfg_attr(not(target_arch = "wasm32"), allow(dead_code))]
pub const INSTALLED_KEY: &str = "moment_web_plugins_v1";

/// 实际生效声明：installed 为已装账原文
/// （{id:{enabled?,manifest:{id,exportTheme}}}），
/// 坏账/未选/停用/卸载/声明失效回 None。
pub fn effective_declaration(
    installed_json: &str,
    selected: Option<&str>,
) -> Option<Value> {
    let selected = selected.filter(|s| !s.is_empty())?;
    let map = serde_json::from_str::<Value>(installed_json)
        .ok()?;
    let map = map.as_object()?;
    let mut ids: Vec<&String> = map.keys().collect();
    ids.sort();
    for id in ids {
        let rec = &map[id];
        if rec.get("enabled").and_then(Value::as_bool)
            == Some(false)
        {
            continue;
        }
        let Some(manifest) = rec.get("manifest") else {
            continue;
        };
        if manifest.get("id").and_then(Value::as_str)
            != Some(selected)
        {
            continue;
        }
        let Some(raw) = manifest.get("exportTheme")
        else {
            return None;
        };
        return moment_core::export_theme_declaration_valid(raw)
            .then(|| raw.clone());
    }
    None
}

/// 宿主存储面生效令牌（导出消费）：读已装账
/// 与选择键认 effective_declaration 单点；
/// 无生效件回默认令牌（逐像素不变）。非 wasm
/// 回默认（原生单测不触 js-sys）。
pub fn active_tokens() -> moment_core::ExportThemeTokens {
    #[cfg(not(target_arch = "wasm32"))]
    {
        moment_core::ExportThemeTokens::default()
    }
    #[cfg(target_arch = "wasm32")]
    {
        let Some(storage) = web_sys::window()
            .and_then(|w| w.local_storage().ok().flatten())
        else {
            return moment_core::ExportThemeTokens::default();
        };
        let installed = storage
            .get_item(INSTALLED_KEY)
            .ok()
            .flatten()
            .unwrap_or_default();
        let selected = storage
            .get_item(SELECTION_KEY)
            .ok()
            .flatten()
            .unwrap_or_default();
        match effective_declaration(
            &installed,
            (!selected.is_empty()).then_some(selected.as_str()),
        ) {
            Some(raw) => moment_core::resolve_export_theme(&raw),
            None => moment_core::ExportThemeTokens::default(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn installed() -> String {
        serde_json::json!({
            "a": {"enabled": true, "manifest": {
                "id": "app.x.sepia",
                "exportTheme": {"version": 1,
                    "palette": "sepia"}}},
            "b": {"enabled": false, "manifest": {
                "id": "app.x.ink",
                "exportTheme": {"version": 1,
                    "palette": "ink"}}},
            "c": {"enabled": true, "manifest": {
                "id": "app.x.bad",
                "exportTheme": {"version": 2,
                    "palette": "ink"}}}
        })
        .to_string()
    }

    #[test]
    fn effective_only_selected_enabled_valid() {
        let s = installed();
        // 仅安装未选恒 None（负对照）。
        assert_eq!(effective_declaration(&s, None), None);
        assert_eq!(effective_declaration(&s, Some("")), None);
        // 所选启用有效件生效。
        let hit =
            effective_declaration(&s, Some("app.x.sepia"))
                .unwrap();
        assert_eq!(hit["palette"], "sepia");
        // 停用/坏声明/卸载回落 None。
        assert_eq!(
            effective_declaration(&s, Some("app.x.ink")),
            None
        );
        assert_eq!(
            effective_declaration(&s, Some("app.x.bad")),
            None
        );
        assert_eq!(
            effective_declaration(&s, Some("app.x.gone")),
            None
        );
        assert_eq!(
            effective_declaration("not json", Some("app.x.sepia")),
            None
        );
    }
}
