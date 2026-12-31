//! 块样式选择与生效令牌缓存（blockLayout v1，
//! docs/BLOCK-LAYOUT.md）：只认选择键所指且
//! 已装、启用、声明有效的件，仅安装不生效；
//! 停用/卸载/坏声明回默认令牌集。解析认 core
//! block_layout 单点；结果按已装账+选择键
//! 原文缓存，账变才重解析——编辑热路径只读
//! 缓存令牌集、零解析（与 card_layout_hosts
//! 同式）。导出不消费本模块。
use moment_core::{
    block_declaration_valid, resolve_block_style_set,
    BlockStyleSet,
};
use serde_json::Value;

/// 选择键单源（与 iOS BlockStyleSelection.key /
/// Web block-layout.js SELECTION_KEY 逐字同值）。
pub const SELECTION_KEY: &str =
    "moment.blockStyle.selectedPluginId.v1";
/// 已装插件账键（plugin-host/host.js LS_PLUGINS
/// 同键，card_layout_hosts 同值）。
pub const INSTALLED_KEY: &str = "moment_web_plugins_v1";

/// 实际生效声明单点：installed 为
/// moment_web_plugins_v1 原文（{id:{enabled?,
/// manifest:{id,blockLayout}}}），坏账回 None。
pub fn effective_declaration(
    installed_json: &str,
    selected: Option<&str>,
) -> Option<Value> {
    let selected = selected.filter(|s| !s.is_empty())?;
    let map =
        serde_json::from_str::<Value>(installed_json)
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
        let Some(manifest) = rec.get("manifest")
        else { continue };
        if manifest.get("id").and_then(Value::as_str)
            != Some(selected)
        {
            continue;
        }
        let Some(raw) = manifest.get("blockLayout")
        else { return None };
        return block_declaration_valid(raw)
            .then(|| raw.clone());
    }
    None
}

/// 生效令牌集派生（纯函数，单测同判）：无
/// 生效件回默认集。
pub fn effective_set(
    installed_json: &str,
    selected: Option<&str>,
) -> BlockStyleSet {
    effective_declaration(installed_json, selected)
        .map(|raw| resolve_block_style_set(&raw))
        .unwrap_or_default()
}

/// 宿主存储面生效令牌集（编辑面共用）：读
/// 已装账与选择键，认 effective_set 单点；
/// 按两账原文缓存，账变即重派生。非 wasm
/// 回默认集（原生单测不触 js-sys）。
pub fn effective_set_from_storage() -> BlockStyleSet {
    #[cfg(not(target_arch = "wasm32"))]
    {
        BlockStyleSet::default()
    }
    #[cfg(target_arch = "wasm32")]
    {
        use std::cell::RefCell;
        thread_local! {
            static CACHE: RefCell<Option<(
                String, String, BlockStyleSet)>> =
                const { RefCell::new(None) };
        }
        let Some(storage) = web_sys::window()
            .and_then(|w| {
                w.local_storage().ok().flatten()
            })
        else {
            return BlockStyleSet::default();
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
        CACHE.with(|cache| {
            let mut cache = cache.borrow_mut();
            if let Some((i, s, hit)) = &*cache {
                if *i == installed && *s == selected {
                    return *hit;
                }
            }
            let hit = effective_set(
                &installed,
                (!selected.is_empty())
                    .then_some(selected.as_str()),
            );
            *cache = Some((installed, selected, hit));
            hit
        })
    }
}

/// 逐型令牌类（编辑面单点）：只认缓存生效
/// 集，缺省回空串默认逐字不变。
pub fn block_style_class(block_type: &str) -> String {
    effective_set_from_storage().class_for(block_type)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn installed(enabled: bool) -> String {
        format!(
            r#"{{"p1":{{"enabled":{enabled},
              "manifest":{{"id":"p1","blockLayout":
                {{"version":1,"variants":[
                  {{"apply":{{"blockTypes":["todo"]}},
                    "todoMarker":"square",
                    "calloutTone":"vivid"}},
                  {{"calloutTone":"neutral"}}]}}}}}}}}"#
        )
    }

    #[test]
    fn selection_fallback_matrix() {
        // 未选/选他人/停用/坏账恒默认（仅安装
        // 不生效、回落单点）。
        for (json, sel) in [
            (installed(true), None),
            (installed(true), Some("other")),
            (installed(false), Some("p1")),
            ("not-json".to_string(), Some("p1")),
            (installed(true), Some("")),
        ] {
            assert_eq!(
                effective_set(&json, sel),
                BlockStyleSet::default()
            );
        }
        let set = effective_set(
            &installed(true),
            Some("p1"),
        );
        assert_eq!(
            set.class_for("todo"),
            " bls-todo-square"
        );
        assert_eq!(
            set.class_for("callout"),
            " bls-callout-neutral"
        );
        assert_eq!(set.class_for("quote"), "");
        assert_eq!(
            SELECTION_KEY,
            "moment.blockStyle.selectedPluginId.v1"
        );
    }
}
