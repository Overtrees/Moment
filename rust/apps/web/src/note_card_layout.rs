//! 首页笔记卡样式解析单点（noteCardLayout
//! v1，docs/NOTE-CARD-LAYOUT.md）：照
//! cardLayout 纯数据声明，宿主骨架硬编码；
//! iOS MomentCardLayout.swift NoteCardStyle /
//! Web JS plugin-host/note-card-style.js
//! 同表同判（bridge/contract/
//! note-card-layout-vectors.json）。
//! 生效派生只认选择键所指且已装、启用、
//! 声明有效的件；仅安装不生效，未选/停用/
//! 卸载/坏声明回默认骨架逐像素不变。
//! 滚动零解析：容器类在首页根渲染单点
//! 派生一次（classes_from_storage），逐卡
//! 零解析零存储读；已装账+选择键原文作
//! 缓存键，账变即重派生、账同恒命中。
use serde_json::Value;

/// 样式选择键单源（与 iOS
/// NoteCardStyleSelection.key / Web
/// note-card-style.js SELECTION_KEY
/// 逐字同值）。
pub const SELECTION_KEY: &str =
    "moment.noteCardStyle.selectedPluginId.v1";
/// 已装插件账键（plugin-host/host.js
/// LS_PLUGINS 同键）。
pub const INSTALLED_KEY: &str =
    "moment_web_plugins_v1";

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NoteCardTokens {
    pub radius: &'static str,
    pub density: &'static str,
    pub cover_ratio: &'static str,
    pub meta: &'static str,
    /// 0 = 面别现行（行卡 1/方文卡 3/
    /// 方图卡 1），声明 1|2|3 才统一。
    pub title_lines: u8,
    pub pin_position: &'static str,
}

impl Default for NoteCardTokens {
    fn default() -> Self {
        Self { radius: "l", density: "regular",
               cover_ratio: "16:9", meta: "show",
               title_lines: 0,
               pin_position: "leading" }
    }
}

fn pick<'a>(
    raw: &'a Value, key: &str,
    allowed: &[&'static str],
    fallback: &'static str,
) -> &'static str {
    match raw.get(key).and_then(Value::as_str) {
        Some(v) => allowed.iter().copied()
            .find(|a| *a == v).unwrap_or(fallback),
        None => fallback,
    }
}

/// 宽容降级解析：版本不符/非对象回 None
/// （无样式、不入选项），未知令牌逐字段
/// 回缺省、未知字段忽略，永不拒包。
/// titleLines 只认 JSON 数字整数 1|2|3
/// （字符串/小数/越界回 0 面别现行）。
pub fn parse_declaration(
    raw: &Value,
) -> Option<NoteCardTokens> {
    if !raw.is_object()
        || raw.get("version").and_then(Value::as_f64)
            != Some(1.0)
    {
        return None;
    }
    let d = NoteCardTokens::default();
    let title_lines = match raw.get("titleLines") {
        Some(v) => match v.as_f64() {
            Some(n) if n.fract() == 0.0
                && (1.0..=3.0).contains(&n) =>
                n as u8,
            _ => 0,
        },
        None => 0,
    };
    Some(NoteCardTokens {
        radius: pick(raw, "radius",
            &["s", "m", "l"], d.radius),
        density: pick(raw, "density",
            &["compact", "regular", "roomy"],
            d.density),
        cover_ratio: pick(raw, "coverRatio",
            &["2.4", "16:9", "1:1"], d.cover_ratio),
        meta: pick(raw, "meta",
            &["show", "hidden"], d.meta),
        title_lines,
        pin_position: pick(raw, "pinPosition",
            &["leading", "trailing", "corner",
              "hidden"], d.pin_position),
    })
}

/// 实际生效令牌单点：只认选择键所指件，
/// 仅安装多件未选恒默认骨架；所选件停用/
/// 卸载/声明失效回默认、不落到其他已装件。
/// installed 为 moment_web_plugins_v1 原文
/// （{id:{enabled?,manifest:{id,
/// noteCardLayout}}}），坏账回默认。
pub fn effective_tokens(
    installed_json: &str,
    selected: Option<&str>,
) -> NoteCardTokens {
    let fallback = NoteCardTokens::default();
    let Some(selected) =
        selected.filter(|s| !s.is_empty())
    else { return fallback };
    let Ok(map) =
        serde_json::from_str::<Value>(installed_json)
    else { return fallback };
    let Some(map) = map.as_object() else {
        return fallback;
    };
    for rec in map.values() {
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
        let Some(raw) = manifest.get("noteCardLayout")
        else { return fallback };
        return parse_declaration(raw)
            .unwrap_or(fallback);
    }
    fallback
}

/// 容器令牌类（与 note-card-style.js
/// classes() 同形）：缺省类在 CSS 无规则、
/// 逐像素不变，样式只经容器后代选择器
/// 落卡面。
pub fn classes(t: &NoteCardTokens) -> String {
    format!(
        "ncl-radius-{} ncl-density-{} \
         ncl-cover-{} ncl-meta-{} \
         ncl-title-{} ncl-pin-{}",
        t.radius, t.density,
        t.cover_ratio.replace(':', "-")
            .replace('.', "-"),
        t.meta, t.title_lines, t.pin_position)
}

/// 宿主存储面容器类（首页根单点）：读已装
/// 账与选择键认 effective_tokens；结果按
/// 两账原文缓存，账变即重派生。非 wasm
/// 回缺省类（原生单测不触 js-sys）。
pub fn classes_from_storage() -> String {
    #[cfg(not(target_arch = "wasm32"))]
    {
        classes(&NoteCardTokens::default())
    }
    #[cfg(target_arch = "wasm32")]
    {
        use std::cell::RefCell;
        thread_local! {
            static CACHE: RefCell<Option<(
                String, String, String)>> =
                const { RefCell::new(None) };
        }
        let Some(storage) = web_sys::window()
            .and_then(|w| {
                w.local_storage().ok().flatten()
            })
        else {
            return classes(
                &NoteCardTokens::default());
        };
        let installed = storage
            .get_item(INSTALLED_KEY).ok().flatten()
            .unwrap_or_default();
        let selected = storage
            .get_item(SELECTION_KEY).ok().flatten()
            .unwrap_or_default();
        CACHE.with(|cache| {
            let mut cache = cache.borrow_mut();
            if let Some((i, s, hit)) = &*cache {
                if *i == installed
                    && *s == selected
                {
                    return hit.clone();
                }
            }
            let hit = classes(&effective_tokens(
                &installed,
                (!selected.is_empty())
                    .then_some(selected.as_str())));
            *cache = Some((installed, selected,
                           hit.clone()));
            hit
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn absent_and_bad_version_fallback() {
        assert_eq!(parse_declaration(&json!(null)),
                   None);
        assert_eq!(
            parse_declaration(
                &json!({"version": 99,
                        "radius": "s"})),
            None);
        assert_eq!(
            parse_declaration(&json!({"version": 1})),
            Some(NoteCardTokens::default()));
    }

    #[test]
    fn unknown_token_degrades_field() {
        let t = parse_declaration(&json!({
            "version": 1, "radius": "xl",
            "density": "compact", "meta": "dim",
            "titleLines": "2",
            "pinPosition": "corner"})).unwrap();
        assert_eq!(t.radius, "l");
        assert_eq!(t.density, "compact");
        assert_eq!(t.meta, "show");
        assert_eq!(t.title_lines, 0);
        assert_eq!(t.pin_position, "corner");
    }

    #[test]
    fn only_selected_enabled_applies() {
        let installed = json!({
            "a": {"enabled": true, "manifest": {
                "id": "a", "noteCardLayout": {
                    "version": 1,
                    "radius": "s"}}},
            "b": {"enabled": true, "manifest": {
                "id": "b", "noteCardLayout": {
                    "version": 1,
                    "radius": "m"}}},
        }).to_string();
        // 仅安装未选恒默认。
        assert_eq!(
            effective_tokens(&installed, None),
            NoteCardTokens::default());
        assert_eq!(
            effective_tokens(&installed, Some("b"))
                .radius, "m");
        // 所选停用回默认、不落其他件。
        let disabled = json!({
            "a": {"enabled": true, "manifest": {
                "id": "a", "noteCardLayout": {
                    "version": 1,
                    "radius": "s"}}},
            "b": {"enabled": false, "manifest": {
                "id": "b", "noteCardLayout": {
                    "version": 1,
                    "radius": "m"}}},
        }).to_string();
        assert_eq!(
            effective_tokens(&disabled, Some("b")),
            NoteCardTokens::default());
        assert_eq!(SELECTION_KEY,
            "moment.noteCardStyle.selectedPluginId.v1");
    }

    #[test]
    fn classes_shape() {
        assert_eq!(
            classes(&NoteCardTokens::default()),
            "ncl-radius-l ncl-density-regular \
             ncl-cover-16-9 ncl-meta-show \
             ncl-title-0 ncl-pin-leading");
    }
}
