//! 主题令牌包 themeLayout v1 解析器
//! （docs/THEME-LAYOUT.md）：manifest.themeLayout
//! 纯数据声明，只认宿主预置色板枚举
//! （accent/rootBackground/glass/iconPalette
//! 四档），不带裸色值；与 iOS
//! ThemeLayoutSchema / Web MomentThemeLayout
//! 同口径——version 只认 1、坏声明整表回缺省
//! 四档、未知令牌逐字段降级，永不拒包。
//! 缺省四档 = 现行宿主值，全缺省 is_default
//! 为真（宿主不挂主题属性、逐像素不变）。

use serde_json::Value;

/// 主题令牌集（缺省 = 现行宿主值：
/// classicBlue/mistBlue/standard/classic）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ThemeLayoutTokens {
    pub accent: &'static str,
    pub root_background: &'static str,
    pub glass: &'static str,
    pub icon_palette: &'static str,
}

impl Default for ThemeLayoutTokens {
    fn default() -> Self {
        Self {
            accent: "classicBlue",
            root_background: "mistBlue",
            glass: "standard",
            icon_palette: "classic",
        }
    }
}

impl ThemeLayoutTokens {
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }

    /// 根属性值（Web data-theme-layout / iOS
    /// 派生键同形）：全缺省回空串——宿主摘属性、
    /// 逐像素不变的单点保证；非缺省回四档
    /// kebab 连写，CSS/令牌表认此组合覆写。
    pub fn attr_value(&self) -> String {
        if self.is_default() {
            return String::new();
        }
        // 字段前缀防跨字段撞词（inkGreen/
        // deepSpace 同名跨档）。
        format!(
            "accent-{} root-{} glass-{} palette-{}",
            kebab(self.accent),
            kebab(self.root_background),
            self.glass,
            kebab(self.icon_palette),
        )
    }

    /// 令牌 JSON（键名与 schema 字段同名）。
    pub fn to_json(&self) -> String {
        serde_json::json!({
            "accent": self.accent,
            "rootBackground": self.root_background,
            "glass": self.glass,
            "iconPalette": self.icon_palette,
        })
        .to_string()
    }
}

const ACCENTS: [&str; 4] = [
    "classicBlue",
    "warmAmber",
    "inkGreen",
    "deepViolet",
];
const ROOT_BACKGROUNDS: [&str; 4] = [
    "mistBlue",
    "warmPaper",
    "inkMist",
    "deepSpace",
];
const GLASSES: [&str; 3] = ["clear", "standard", "frosted"];
const ICON_PALETTES: [&str; 4] =
    ["classic", "warm", "inkGreen", "deepSpace"];

fn kebab(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 2);
    for c in s.chars() {
        if c.is_ascii_uppercase() {
            out.push('-');
            out.push(c.to_ascii_lowercase());
        } else {
            out.push(c);
        }
    }
    out
}

fn pick(
    v: &Value,
    key: &str,
    allowed: &[&'static str],
    fallback: &'static str,
) -> &'static str {
    let s = v.get(key).and_then(Value::as_str).unwrap_or("");
    allowed
        .iter()
        .copied()
        .find(|a| *a == s)
        .unwrap_or(fallback)
}

/// 单声明解析：version 非 1 / 非对象回缺省；
/// 未知令牌（含裸色值）逐字段回缺省、不连坐
/// 已知字段；未知字段忽略（工具严拒在作者面）。
pub fn resolve_theme_layout(raw: &Value) -> ThemeLayoutTokens {
    let d = ThemeLayoutTokens::default();
    if !raw.is_object()
        || raw.get("version").and_then(Value::as_i64) != Some(1)
    {
        return d;
    }
    ThemeLayoutTokens {
        accent: pick(raw, "accent", &ACCENTS, d.accent),
        root_background: pick(
            raw,
            "rootBackground",
            &ROOT_BACKGROUNDS,
            d.root_background,
        ),
        glass: pick(raw, "glass", &GLASSES, d.glass),
        icon_palette: pick(
            raw,
            "iconPalette",
            &ICON_PALETTES,
            d.icon_palette,
        ),
    }
}

/// 生效派生（仅安装不生效）：只认选择键所指且
/// 已装、启用、声明有效的件；选择为空/已卸载/
/// 已停用/声明失效恒回缺省四档。入参为
/// (id, enabled, themeLayout 原文) 表与选择 id，
/// 纯派生不写回（停用回落、重启用恢复所选）。
pub fn effective_theme_layout(
    selected: Option<&str>,
    installed: &[(String, bool, Value)],
) -> ThemeLayoutTokens {
    let Some(selected) = selected.filter(|s| !s.is_empty())
    else {
        return ThemeLayoutTokens::default();
    };
    match installed
        .iter()
        .find(|(id, enabled, _)| id == selected && *enabled)
    {
        Some((_, _, raw)) => resolve_theme_layout(raw),
        None => ThemeLayoutTokens::default(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    /// 官方四套逐项解析 + attr 形；经典蓝全
    /// 缺省 attr 空（逐像素不变单点）。
    #[test]
    fn official_themes_resolve() {
        let classic = resolve_theme_layout(&json!({
            "version": 1, "accent": "classicBlue",
            "rootBackground": "mistBlue",
            "glass": "standard",
            "iconPalette": "classic"}));
        assert!(classic.is_default());
        assert_eq!(classic.attr_value(), "");
        let warm = resolve_theme_layout(&json!({
            "version": 1, "accent": "warmAmber",
            "rootBackground": "warmPaper",
            "glass": "frosted", "iconPalette": "warm"}));
        assert_eq!(
            warm.attr_value(),
            "accent-warm-amber root-warm-paper \
             glass-frosted palette-warm"
        );
        let ink = resolve_theme_layout(&json!({
            "version": 1, "accent": "inkGreen",
            "rootBackground": "inkMist",
            "glass": "standard",
            "iconPalette": "inkGreen"}));
        assert_eq!(
            ink.attr_value(),
            "accent-ink-green root-ink-mist \
             glass-standard palette-ink-green"
        );
        let deep = resolve_theme_layout(&json!({
            "version": 1, "accent": "deepViolet",
            "rootBackground": "deepSpace",
            "glass": "clear",
            "iconPalette": "deepSpace"}));
        assert_eq!(
            deep.attr_value(),
            "accent-deep-violet root-deep-space \
             glass-clear palette-deep-space"
        );
        let j: Value =
            serde_json::from_str(&warm.to_json()).unwrap();
        assert_eq!(j["accent"], "warmAmber");
        assert_eq!(j["rootBackground"], "warmPaper");
    }

    /// 负对照：无声明/坏版/裸色值/未知令牌/
    /// 非字符串逐项回缺省；未知逐字段降级不
    /// 连坐已知字段。
    #[test]
    fn unknown_and_bad_degrade() {
        let d = ThemeLayoutTokens::default();
        for raw in [
            json!(null),
            json!("warm"),
            json!({}),
            json!({"version": 2, "accent": "warmAmber"}),
            json!({"version": "1", "accent": "warmAmber"}),
            json!({"version": 1, "accent": "#ff0000",
                   "rootBackground": "#000000"}),
            json!({"version": 1, "accent": 7,
                   "glass": true, "iconPalette": null}),
        ] {
            assert_eq!(resolve_theme_layout(&raw), d, "{raw}");
        }
        let t = resolve_theme_layout(&json!({
            "version": 1, "accent": "neon",
            "rootBackground": "warmPaper",
            "glass": "mirror",
            "iconPalette": "rainbow",
            "font": "serif"}));
        assert_eq!(t.accent, "classicBlue");
        assert_eq!(t.root_background, "warmPaper");
        assert_eq!(t.glass, "standard");
        assert_eq!(t.icon_palette, "classic");
    }

    /// 仅安装不生效：未选/选停用件/选已卸载
    /// 恒缺省；选中启用件生效；停用回落不写回
    /// 选择（重启用恢复）。
    #[test]
    fn effective_only_selected_enabled() {
        let warm = json!({"version": 1,
            "accent": "warmAmber",
            "rootBackground": "warmPaper",
            "glass": "frosted", "iconPalette": "warm"});
        let table = vec![
            ("theme.warm".to_string(), true, warm.clone()),
            ("theme.ink".to_string(), false, json!({
                "version": 1, "accent": "inkGreen"})),
        ];
        let d = ThemeLayoutTokens::default();
        assert_eq!(effective_theme_layout(None, &table), d);
        assert_eq!(
            effective_theme_layout(Some(""), &table),
            d
        );
        assert_eq!(
            effective_theme_layout(Some("theme.ink"), &table),
            d
        );
        assert_eq!(
            effective_theme_layout(Some("theme.gone"), &table),
            d
        );
        assert_eq!(
            effective_theme_layout(Some("theme.warm"), &table)
                .accent,
            "warmAmber"
        );
        // 停用回落、重启用恢复（纯派生）。
        let off = vec![(
            "theme.warm".to_string(),
            false,
            warm.clone(),
        )];
        assert_eq!(
            effective_theme_layout(Some("theme.warm"), &off),
            d
        );
        let on = vec![("theme.warm".to_string(), true, warm)];
        assert_eq!(
            effective_theme_layout(Some("theme.warm"), &on)
                .accent,
            "warmAmber"
        );
    }

    /// conformance 向量同判（双端同向量真源）。
    #[test]
    fn conformance_vectors() {
        let raw = include_str!(
            "../../../../bridge/contract/\
             theme-layout-vectors.json"
        );
        let vec: Value = serde_json::from_str(raw).unwrap();
        for c in vec["cases"].as_array().unwrap() {
            let t = resolve_theme_layout(&c["themeLayout"]);
            let e = &c["expect"];
            assert_eq!(t.accent, e["accent"], "{}", c["name"]);
            assert_eq!(
                t.root_background, e["rootBackground"],
                "{}",
                c["name"]
            );
            assert_eq!(t.glass, e["glass"], "{}", c["name"]);
            assert_eq!(
                t.icon_palette, e["iconPalette"],
                "{}",
                c["name"]
            );
        }
    }
}
