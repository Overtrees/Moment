//! 图标包生效派生（iconPack v1，
//! docs/ICON-PACK.md）：语义槽位 30 槽声明
//! SF Symbol+tint 档，宿主字形渲染、不收
//! SVG；锁/权限/危险面不设槽位且危险字形
//! 禁冒充。槽位/默认符号/tint 档与 iOS
//! MomentIconPack.swift、Web JS icon-pack.js
//! 同表同判（[456] 锁）；生效只认选择键所指
//! 且已装、启用、声明有效的件（同
//! card_layout_hosts 口径），仅安装不生效，
//! 停用/卸载/坏声明回落默认字形。
use serde_json::Value;
use std::collections::BTreeMap;

/// 选择键单源（与 iOS IconPackSelection.key /
/// Web icon-pack.js SELECTION_KEY 逐字同值）。
pub const SELECTION_KEY: &str =
    "moment.iconPack.selectedPluginId.v1";
/// 已装插件账键（plugin-host/host.js
/// LS_PLUGINS 同键）。
pub const INSTALLED_KEY: &str =
    "moment_web_plugins_v1";

/// 30 语义槽位 [槽位, 默认 SF Symbol,
/// Web 默认字形]（iOS defaults 同表）。
pub const SLOTS: [(&str, &str, &str); 30] = [
    ("search", "magnifyingglass", "search"),
    ("pin", "pin", "pin"),
    ("unpin", "pin.slash", "pin-off"),
    ("edit", "pencil", "edit"),
    ("share", "square.and.arrow.up", "export"),
    ("import", "square.and.arrow.down", "import"),
    ("photo", "photo", "image"),
    ("gallery", "photo.on.rectangle.angled",
     "gallery"),
    ("camera", "camera", "camera"),
    ("music", "music.note", "music"),
    ("video", "play.rectangle", "video"),
    ("link", "link", "link"),
    ("attach", "paperclip", "attach"),
    ("note", "note.text", "file-text"),
    ("tag", "number", "hashtag"),
    ("calendar", "calendar", "calendar"),
    ("bell", "bell", "bell"),
    ("globe", "globe", "globe"),
    ("palette", "paintpalette", "palette"),
    ("plugin", "puzzlepiece.extension.fill",
     "puzzle"),
    ("guide", "lightbulb", "bulb"),
    ("backup", "archivebox", "export-zip"),
    ("weather", "cloud.sun", "cloud"),
    ("columns", "rectangle.split.2x1", "columns"),
    ("checklist", "checklist", "todo"),
    ("quote", "quote.opening", "quote"),
    ("table", "tablecells", "table"),
    ("formula", "function", "formula"),
    ("undo", "arrow.uturn.backward", "undo"),
    ("redo", "arrow.uturn.forward", "redo"),
];

pub const TINTS: [&str; 5] = [
    "ops", "diag", "create", "connector", "neutral",
];

/// 锁/权限/危险字形前缀（整名或点分段前缀
/// 命中即丢弃，工具同表严拒）。
const FORBIDDEN_SYMBOL: [&str; 7] = [
    "lock", "trash", "exclamationmark",
    "xmark.octagon", "shield", "faceid", "touchid",
];

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SlotDecl {
    pub symbol: String,
    pub tint: Option<String>,
}

pub type Declaration = BTreeMap<String, SlotDecl>;

/// SF Symbol 名形态：小写字母起、段以点
/// 分隔、段内小写字母/数字、全长 ≤64，
/// 且非禁替换字形（SVG/路径/大写恒拒）。
pub fn symbol_ok(s: &str) -> bool {
    if s.len() > 64
        || !s.chars().next().is_some_and(
            |c| c.is_ascii_lowercase())
    {
        return false;
    }
    if !s.split('.').all(|part| {
        !part.is_empty()
            && part.chars().all(|c| {
                c.is_ascii_lowercase()
                    || c.is_ascii_digit()
            })
    }) {
        return false;
    }
    !FORBIDDEN_SYMBOL.iter().any(|f| {
        s == *f
            || s.strip_prefix(f)
                .is_some_and(|r| r.starts_with('.'))
    })
}

/// 宽容降级解析：版本不符/结构坏回 None
/// （默认图标），未知/禁替换槽逐槽丢弃、
/// 危险字形丢弃、坏 tint 回不改色。
pub fn parse_declaration(
    raw: &Value,
) -> Option<Declaration> {
    if raw.get("version").and_then(Value::as_f64)
        != Some(1.0)
    {
        return None;
    }
    let slots = raw.get("slots")?.as_object()?;
    let mut out = Declaration::new();
    for (key, value) in slots {
        if !SLOTS.iter().any(|(name, _, _)| name == key)
        {
            continue;
        }
        let Some(symbol) =
            value.get("symbol").and_then(Value::as_str)
        else {
            continue;
        };
        if !symbol_ok(symbol) {
            continue;
        }
        let tint = value
            .get("tint")
            .and_then(Value::as_str)
            .filter(|t| TINTS.contains(t))
            .map(str::to_string);
        out.insert(
            key.clone(),
            SlotDecl {
                symbol: symbol.to_string(),
                tint,
            },
        );
    }
    (!out.is_empty()).then_some(out)
}

/// 实际生效声明单点：只认选择键所指且已装、
/// 启用、声明有效的件；仅安装未选恒 None。
/// installed 为 moment_web_plugins_v1 原文，
/// 坏账回 None。
pub fn effective_declaration(
    installed_json: &str,
    selected: Option<&str>,
) -> Option<Declaration> {
    let selected =
        selected.filter(|s| !s.is_empty())?;
    let map = serde_json::from_str::<Value>(
        installed_json,
    )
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
        else {
            continue;
        };
        if manifest.get("id").and_then(Value::as_str)
            != Some(selected)
        {
            continue;
        }
        let Some(raw) = manifest.get("iconPack")
        else {
            continue;
        };
        return parse_declaration(raw);
    }
    None
}

/// 宿主存储面生效声明（Icon 单源消费）：读
/// 已装账与选择键，认 effective_declaration
/// 单点；结果按两账原文缓存，账变即重派生。
/// 非 wasm 回 None（原生单测不触 js-sys）。
pub fn effective_from_storage()
-> Option<Declaration> {
    #[cfg(not(target_arch = "wasm32"))]
    {
        None
    }
    #[cfg(target_arch = "wasm32")]
    {
        use std::cell::RefCell;
        thread_local! {
            static CACHE: RefCell<Option<(
                String, String,
                Option<Declaration>)>> =
                const { RefCell::new(None) };
        }
        let storage = web_sys::window()
            .and_then(|w| {
                w.local_storage().ok().flatten()
            })?;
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
                    return hit.clone();
                }
            }
            let hit = effective_declaration(
                &installed,
                (!selected.is_empty())
                    .then_some(selected.as_str()),
            );
            *cache =
                Some((installed, selected, hit.clone()));
            hit
        })
    }
}

/// SF Symbol 名 -> 宿主字形（icon-pack.js
/// SYMBOL_GLYPH 同表；未知回 None，消费面
/// 回落槽位默认字形、tint 仍生效）。
pub fn symbol_glyph(symbol: &str) -> Option<&str> {
    Some(match symbol {
        "magnifyingglass" | "magnifyingglass.circle"
        | "magnifyingglass.circle.fill"
        | "doc.text.magnifyingglass" => "search",
        "pin" | "pin.fill" => "pin",
        "pin.slash" | "pin.slash.fill" => "pin-off",
        "pencil" | "pencil.circle.fill"
        | "pencil.line" => "edit",
        "square.and.arrow.up"
        | "square.and.arrow.up.fill" => "export",
        "square.and.arrow.down"
        | "square.and.arrow.down.fill" => "import",
        "photo" | "photo.fill" => "image",
        "photo.on.rectangle.angled"
        | "photo.on.rectangle.angled.fill"
        | "photo.stack" => "gallery",
        "camera" | "camera.fill" => "camera",
        "music.note" | "music.note.list" => "music",
        "play.rectangle" | "play.rectangle.fill"
        | "play.circle.fill" => "video",
        "link" | "link.circle.fill" => "link",
        "paperclip" | "paperclip.circle.fill" => {
            "attach"
        }
        "note.text" | "doc.text" => "file-text",
        "number" | "tag" | "tag.fill" => "hashtag",
        "calendar" | "calendar.fill" => "calendar",
        "bell" | "bell.fill" => "bell",
        "globe" | "globe.fill" => "globe",
        "paintpalette" | "paintpalette.fill" => {
            "palette"
        }
        "puzzlepiece.extension.fill"
        | "puzzlepiece.extension" => "puzzle",
        "lightbulb" | "lightbulb.fill" => "bulb",
        "book" | "book.fill" => "book",
        "archivebox" | "archivebox.fill"
        | "externaldrive" => "export-zip",
        "cloud.sun" | "cloud.sun.fill" => "cloud",
        "rectangle.split.2x1"
        | "rectangle.split.2x1.fill" => "columns",
        "checklist" | "checklist.fill" => "todo",
        "quote.opening" | "text.quote" => "quote",
        "quote.bubble" => "message",
        "tablecells" | "tablecells.fill" => "table",
        "function" | "sum" => "formula",
        "arrow.uturn.backward"
        | "arrow.uturn.backward.circle.fill" => {
            "undo"
        }
        "arrow.uturn.forward"
        | "arrow.uturn.forward.circle.fill" => "redo",
        "doc.on.doc" => "copy",
        "clock" => "clock",
        "checkmark.circle" => "check-circle",
        "list.bullet" => "list",
        "chevron.left.forwardslash.chevron.right" => {
            "code"
        }
        "text.alignleft" => "paragraph",
        "paperplane" => "navigation",
        "bolt" => "zap",
        "waveform.path.ecg" => "activity",
        "person.crop.circle" => "avatar",
        "scissors" => "scissors",
        _ => return None,
    })
}

/// tint 档 -> CSS 令牌变量（icon-pack.js
/// TINT_VAR 同表，随深浅翻转）。
pub fn tint_var(tint: &str) -> Option<&str> {
    Some(match tint {
        "ops" => "var(--color-accent-fg)",
        "diag" => "var(--icon-diag)",
        "create" => "var(--icon-create)",
        "connector" => "var(--icon-connect)",
        "neutral" => "var(--text-secondary)",
        _ => return None,
    })
}

/// 字形名 -> 槽位（Icon 单源反查；同字形
/// 多槽时认首槽，槽位默认字形互异除
/// export-zip/backup 独占）。
pub fn slot_of_glyph(glyph: &str) -> Option<&str> {
    SLOTS
        .iter()
        .find(|(_, _, g)| *g == glyph)
        .map(|(name, _, _)| *name)
}

/// 槽位解析结果：宿主字形 + tint 变量
/// （tint 未声明回 None，消费面认自身色）。
pub fn resolve_slot(
    decl: &Declaration,
    slot: &str,
) -> Option<(String, Option<String>)> {
    let (_, _, default_glyph) = SLOTS
        .iter()
        .find(|(name, _, _)| *name == slot)?;
    let declared = decl.get(slot)?;
    let glyph = symbol_glyph(&declared.symbol)
        .unwrap_or(default_glyph)
        .to_string();
    let tint = declared
        .tint
        .as_deref()
        .and_then(tint_var)
        .map(str::to_string);
    Some((glyph, tint))
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn parse_drops_forbidden_and_bad() {
        let decl = parse_declaration(&json!({
            "version": 1,
            "slots": {
                "search": {"symbol": "trash.fill"},
                "lock": {"symbol": "lock.open"},
                "pin": {"symbol": "pin.fill",
                        "tint": "#fff"},
                "music": {"symbol": "music.note.list",
                          "tint": "create"}
            }
        }))
        .unwrap();
        assert!(!decl.contains_key("search"));
        assert!(!decl.contains_key("lock"));
        assert_eq!(decl["pin"].tint, None);
        assert_eq!(
            decl["music"].tint.as_deref(),
            Some("create"));
    }

    #[test]
    fn bad_version_and_svg_default() {
        assert!(parse_declaration(&json!({
            "version": 2,
            "slots": {"pin": {"symbol": "pin.fill"}}
        }))
        .is_none());
        assert!(parse_declaration(&json!({
            "version": 1,
            "slots": {"pin": {
                "symbol": "<svg><path/></svg>"}}
        }))
        .is_none());
    }

    #[test]
    fn effective_only_selected_enabled() {
        let installed = json!({
            "a": {"enabled": true, "manifest": {
                "id": "a", "iconPack": {
                    "version": 1, "slots": {
                        "pin": {"symbol": "pin.fill"}}}}},
            "b": {"enabled": false, "manifest": {
                "id": "b", "iconPack": {
                    "version": 1, "slots": {
                        "pin": {"symbol": "pin"}}}}}
        })
        .to_string();
        // 仅安装未选恒默认。
        assert!(effective_declaration(
            &installed, None).is_none());
        assert!(effective_declaration(
            &installed, Some("a")).is_some());
        // 已选停用回落默认。
        assert!(effective_declaration(
            &installed, Some("b")).is_none());
        assert!(effective_declaration(
            &installed, Some("gone")).is_none());
    }

    #[test]
    fn resolve_unknown_symbol_falls_back_glyph() {
        let decl = parse_declaration(&json!({
            "version": 1,
            "slots": {"search": {
                "symbol": "sparkles",
                "tint": "connector"}}
        }))
        .unwrap();
        let (glyph, tint) =
            resolve_slot(&decl, "search").unwrap();
        assert_eq!(glyph, "search");
        assert_eq!(
            tint.as_deref(),
            Some("var(--icon-connect)"));
    }
}
