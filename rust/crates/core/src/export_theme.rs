//! 导出主题声明 exportTheme v1 解释器
//! （docs/EXPORT-THEME.md）：manifest.
//! exportTheme 纯数据声明、宿主令牌枚举——
//! palette（paper/sepia/ink/forest）/
//! typeScale（compact/regular/large）/
//! margin（narrow/regular/wide），缺省全回
//! 现行默认文档。未知 version 整表默认、
//! 未知令牌逐字段降级、坏形回默认，永不
//! 拒导出；iOS MomentExportStyles.swift /
//! Web plugin-host/export-theme.js 同表同判
//! （bridge/contract/export-theme-vectors.json
//! 向量口径）。色板数值与倍率宿主单源在本
//! 模块，插件不带裸颜色/尺寸。MD 不消费。

use serde_json::Value;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ExportThemeTokens {
    pub palette: &'static str,
    pub type_scale: &'static str,
    pub margin: &'static str,
}

impl Default for ExportThemeTokens {
    fn default() -> Self {
        Self {
            palette: "paper",
            type_scale: "regular",
            margin: "regular",
        }
    }
}

impl ExportThemeTokens {
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }

    /// 字阶倍率（认现行字号梯为基准）。
    pub fn type_factor(&self) -> f64 {
        match self.type_scale {
            "compact" => 0.9,
            "large" => 1.125,
            _ => 1.0,
        }
    }

    /// 页边距倍率（认现行文档边距为基准：
    /// HTML shell 横向内距 / PDF 纸面边距）。
    pub fn margin_factor(&self) -> f64 {
        match self.margin {
            "narrow" => 0.6,
            "wide" => 1.6,
            _ => 1.0,
        }
    }

    /// 色板页底（paper 回 None=现行页底不变）。
    pub fn page_bg(&self, dark: bool) -> Option<&'static str> {
        palette_colors(self.palette, dark).map(|c| c.bg)
    }

    /// 色板变量覆写表（键认双端导出变量并集；
    /// paper 回空表=逐像素不变）。宿主在变量
    /// 生成单点覆写同名键，不靠 CSS 层叠
    /// （变量钉 html 内联样式、样式表覆写
    /// 不胜内联）。
    pub fn palette_vars(
        &self,
        dark: bool,
    ) -> Vec<(&'static str, &'static str)> {
        let Some(c) = palette_colors(self.palette, dark)
        else {
            return Vec::new();
        };
        vec![
            ("--page-bg", c.bg),
            ("--primary-bg", c.bg),
            ("--text-main", c.text),
            ("--text-secondary", c.secondary),
            ("--text-muted", c.secondary),
            ("--md-text-muted", c.secondary),
            ("--border-color", c.border),
            ("--glass-content-border", c.border),
            ("--md-face-border", c.border),
            ("--glass-content-bg", c.surface),
            ("--md-face-bg", c.surface),
            ("--fill-subtle", c.surface),
            ("--code-bg", c.surface),
            ("--md-face-code-bg", c.surface),
            ("--md-face-math-bg", c.surface),
            ("--md-face-inline-code-bg", c.surface),
            ("--md-face-tag-bg", c.surface),
            ("--color-accent", c.accent),
            ("--label-accent", c.accent),
            ("--glass-label-accent", c.accent),
        ]
    }

    pub fn to_json(&self) -> String {
        serde_json::json!({
            "palette": self.palette,
            "typeScale": self.type_scale,
            "margin": self.margin,
        })
        .to_string()
    }
}

struct PaletteColors {
    bg: &'static str,
    text: &'static str,
    secondary: &'static str,
    accent: &'static str,
    border: &'static str,
    surface: &'static str,
}

/// 色板数值单源（浅/深两套；paper 无表=
/// 现行令牌解析不变）。iOS/Web 同表、锁对账。
fn palette_colors(
    palette: &str,
    dark: bool,
) -> Option<PaletteColors> {
    Some(match (palette, dark) {
        ("sepia", false) => PaletteColors {
            bg: "#f7f0e3", text: "#3d2f23",
            secondary: "#7a6a58", accent: "#a35d2a",
            border: "#e0d2ba", surface: "#fffaf0",
        },
        ("sepia", true) => PaletteColors {
            bg: "#241c14", text: "#efe3d0",
            secondary: "#b8a68c", accent: "#e0a05c",
            border: "#4a3a28", surface: "#32271a",
        },
        ("ink", false) => PaletteColors {
            bg: "#f4f4f2", text: "#17181a",
            secondary: "#5c5f66", accent: "#24407c",
            border: "#d8d8d2", surface: "#ffffff",
        },
        ("ink", true) => PaletteColors {
            bg: "#101114", text: "#eceef2",
            secondary: "#a7abb6", accent: "#8fb0ff",
            border: "#2c2f36", surface: "#1a1c20",
        },
        ("forest", false) => PaletteColors {
            bg: "#f2f6ef", text: "#1e2b1f",
            secondary: "#5d6f5e", accent: "#2e7d4f",
            border: "#d3dfcd", surface: "#fbfdf8",
        },
        ("forest", true) => PaletteColors {
            bg: "#121a13", text: "#e4efe2",
            secondary: "#a9bda6", accent: "#7fc98f",
            border: "#2b3a2c", surface: "#1b261c",
        },
        _ => return None,
    })
}

fn pick(
    raw: &Value,
    key: &str,
    allowed: &[&'static str],
    fallback: &'static str,
) -> &'static str {
    raw.get(key)
        .and_then(Value::as_str)
        .and_then(|v| allowed.iter().find(|a| **a == v))
        .copied()
        .unwrap_or(fallback)
}

/// 声明有效性（入列/生效门，与双端详情同判）：
/// 对象且 version==1（数字整数形；字符串形
/// 不认）。令牌坏值不失效、逐字段降级。
pub fn export_theme_declaration_valid(raw: &Value) -> bool {
    raw.is_object()
        && raw.get("version").and_then(Value::as_f64)
            == Some(1.0)
}

/// 宽容解析单点：坏形/未知 version 回默认
/// 令牌，未知令牌逐字段回缺省。
pub fn resolve_export_theme(raw: &Value) -> ExportThemeTokens {
    if !export_theme_declaration_valid(raw) {
        return ExportThemeTokens::default();
    }
    ExportThemeTokens {
        palette: pick(
            raw,
            "palette",
            &["paper", "sepia", "ink", "forest"],
            "paper",
        ),
        type_scale: pick(
            raw,
            "typeScale",
            &["compact", "regular", "large"],
            "regular",
        ),
        margin: pick(
            raw,
            "margin",
            &["narrow", "regular", "wide"],
            "regular",
        ),
    }
}

/// 页边距属性 CSS（HTML/PDF 打印共用）：
/// 只认非默认档属性，基准内距认各宿主现行
/// shell 横向内距的倍率（iOS 4.0712%、
/// Web 16px——两面基准不同、倍率同账，
/// 规则以宿主基准变量 --export-margin-base
/// 注入、缺省回 iOS 基准）。无属性逐像素
/// 不变。打印面同规则（@media print 内
/// shell 内距同认本属性，宿主打印段须同
/// 引用变量或本规则特异性胜出）。
pub const EXPORT_THEME_CSS: &str = "\
html[data-export-theme-margin=\"narrow\"] \
.moment-export-shell{padding-inline:\
calc(var(--export-margin-base,4.0712%)*0.6)}\
html[data-export-theme-margin=\"wide\"] \
.moment-export-shell{padding-inline:\
calc(var(--export-margin-base,4.0712%)*1.6)}";

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn resolve_defaults_and_degrades() {
        // 缺席/坏形/未知 version 整表默认（负对照）。
        for raw in [
            json!(null),
            json!("sepia"),
            json!({"version": 2, "palette": "sepia"}),
            json!({"version": "1", "palette": "sepia"}),
            json!({"palette": "sepia"}),
        ] {
            assert_eq!(
                resolve_export_theme(&raw),
                ExportThemeTokens::default(),
                "{raw}"
            );
            assert!(!export_theme_declaration_valid(&raw));
        }
        // 全值域解析。
        let t = resolve_export_theme(&json!({
            "version": 1, "palette": "forest",
            "typeScale": "large", "margin": "wide"
        }));
        assert_eq!(t.palette, "forest");
        assert_eq!(t.type_factor(), 1.125);
        assert_eq!(t.margin_factor(), 1.6);
        assert!(!t.is_default());
        // 未知令牌逐字段降级不连坐。
        let t = resolve_export_theme(&json!({
            "version": 1, "palette": "neon",
            "typeScale": "huge", "margin": "narrow",
            "glow": "on"
        }));
        assert_eq!(t.palette, "paper");
        assert_eq!(t.type_scale, "regular");
        assert_eq!(t.margin, "narrow");
        assert_eq!(t.margin_factor(), 0.6);
        // 显式全默认 = 默认（逐像素不变单点）。
        let t = resolve_export_theme(&json!({
            "version": 1, "palette": "paper",
            "typeScale": "regular", "margin": "regular"
        }));
        assert!(t.is_default());
        assert!(t.palette_vars(false).is_empty());
        assert_eq!(t.page_bg(true), None);
    }

    #[test]
    fn palette_vars_both_modes() {
        for palette in ["sepia", "ink", "forest"] {
            let t = resolve_export_theme(&json!({
                "version": 1, "palette": palette
            }));
            for dark in [false, true] {
                let vars = t.palette_vars(dark);
                assert!(vars.len() >= 15, "{palette} {dark}");
                assert!(vars.iter().all(|(_, v)| {
                    v.starts_with('#') && v.len() == 7
                }));
                assert_eq!(
                    t.page_bg(dark),
                    vars.iter()
                        .find(|(k, _)| *k == "--page-bg")
                        .map(|(_, v)| *v)
                );
            }
            // 浅深色板不同（模式不串）。
            assert_ne!(t.page_bg(false), t.page_bg(true));
        }
        // 边距 CSS 只认非默认档、倍率同账。
        assert!(EXPORT_THEME_CSS
            .contains("data-export-theme-margin=\"narrow\""));
        assert!(EXPORT_THEME_CSS.contains("*0.6"));
        assert!(EXPORT_THEME_CSS.contains("*1.6"));
        assert!(!EXPORT_THEME_CSS.contains("regular"));
    }
}
