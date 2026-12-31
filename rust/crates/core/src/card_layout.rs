//! 卡片样式声明 cardLayout v1 导出解释器
//! （二期导出认声明）：manifest.cardLayout
//! 纯数据声明、宿主令牌枚举，schema 契约与
//! 一期双端解释器（iOS CardLayoutSchema /
//! Web MomentCardLayout，docs/CARD-LAYOUT.md）
//! 同口径——version 须 1、variants ≤16、首个
//! apply 命中变体生效、未知令牌逐字段降级
//! 默认骨架、坏声明整表回默认，永不拒导出。
//! 无声明/全默认令牌 → 导出标记与现行默认
//! 骨架逐字不变（classes 为空串）；非默认才
//! 挂令牌类、几何由 EXPORT_CARD_LAYOUT_CSS
//! 认类渲染（与编辑面 editor.css 变体段同值
//! 同类名）。MD 导出不消费本模块（无样式）。

use serde_json::Value;

/// 令牌集（缺省 = 默认骨架 top+2.4+tail+
/// l+regular+neutral，与一期 DEFAULT 同值）。
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CardLayoutTokens {
    pub layout: &'static str,
    pub cover_ratio: &'static str,
    pub source: &'static str,
    pub radius: &'static str,
    pub density: &'static str,
    pub tone: &'static str,
}

impl Default for CardLayoutTokens {
    fn default() -> Self {
        Self {
            layout: "top",
            cover_ratio: "2.4",
            source: "tail",
            radius: "l",
            density: "regular",
            tone: "neutral",
        }
    }
}

impl CardLayoutTokens {
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }

    /// 封面宽高比数值（PDF 自绘几何消费；
    /// 未知值已在解析层降级，此处只认三值）。
    pub fn ratio_value(&self) -> f64 {
        match self.cover_ratio {
            "16:9" => 16.0 / 9.0,
            "1:1" => 1.0,
            _ => 2.4,
        }
    }

    /// 令牌类串（类名与一期 Web classes() 同
    /// 形）；全默认回空串——导出标记逐字不变
    /// 的单点保证。
    pub fn classes(&self) -> String {
        if self.is_default() {
            return String::new();
        }
        format!(
            " lkc-layout-{} lkc-ratio-{} lkc-source-{} \
             lkc-radius-{} lkc-density-{} lkc-tone-{}",
            self.layout,
            self.cover_ratio.replace(':', "-").replace('.', "-"),
            self.source,
            self.radius,
            self.density,
            self.tone,
        )
    }

    /// 令牌 JSON（PDF 自绘经 FFI 消费，键名与
    /// schema 字段同名）。
    pub fn to_json(&self) -> String {
        serde_json::json!({
            "layout": self.layout,
            "coverRatio": self.cover_ratio,
            "source": self.source,
            "radius": self.radius,
            "density": self.density,
            "tone": self.tone,
        })
        .to_string()
    }
}

const LAYOUTS: [&str; 4] = ["top", "row", "compact", "overlay"];
const RATIOS: [&str; 3] = ["2.4", "16:9", "1:1"];
const SOURCES: [&str; 3] = ["tail", "badge", "hidden"];
const RADII: [&str; 3] = ["s", "m", "l"];
const DENSITIES: [&str; 3] = ["compact", "regular", "roomy"];
const TONES: [&str; 3] = ["neutral", "platform", "dark"];
const MAX_VARIANTS: usize = 16;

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

fn str_list(v: Option<&Value>) -> Vec<&str> {
    v.and_then(Value::as_array)
        .map(|a| a.iter().filter_map(Value::as_str).collect())
        .unwrap_or_default()
}

/// 单声明解析：card_type 认 musicCard/link-card，
/// host 认域名族后缀（空 apply 集 = 全命中）；
/// version 非 1 / variants 非数组 / 无命中回默认。
pub fn resolve_card_layout(
    raw: &Value,
    card_type: &str,
    host: &str,
) -> CardLayoutTokens {
    let d = CardLayoutTokens::default();
    if raw.get("version").and_then(Value::as_i64) != Some(1) {
        return d;
    }
    let Some(variants) = raw.get("variants").and_then(Value::as_array)
    else {
        return d;
    };
    for v in variants.iter().take(MAX_VARIANTS) {
        if !v.is_object() {
            continue;
        }
        let apply = v.get("apply");
        let types = str_list(apply.and_then(|a| a.get("cardTypes")));
        if !types.is_empty() && !types.contains(&card_type) {
            continue;
        }
        let hosts = str_list(apply.and_then(|a| a.get("hosts")));
        if !hosts.is_empty()
            && !hosts.iter().any(|h| {
                host == *h
                    || host
                        .strip_suffix(h)
                        .is_some_and(|p| p.ends_with('.'))
            })
        {
            continue;
        }
        return CardLayoutTokens {
            layout: pick(v, "layout", &LAYOUTS, d.layout),
            cover_ratio: pick(v, "coverRatio", &RATIOS, d.cover_ratio),
            source: pick(v, "source", &SOURCES, d.source),
            radius: pick(v, "radius", &RADII, d.radius),
            density: pick(v, "density", &DENSITIES, d.density),
            tone: pick(v, "tone", &TONES, d.tone),
        };
    }
    d
}

/// 多声明（已装启用插件序）解析：首个解析出
/// 非默认令牌者生效（与一期 active 同口径——
/// 声明在位但不命中本卡不挡后续插件）；全
/// 默认/空表回默认。入参为声明 JSON 数组串
/// （FFI/Web 供数同形），坏 JSON 回默认。
pub fn resolve_card_layouts_json(
    layouts_json: &str,
    card_type: &str,
    host: &str,
) -> CardLayoutTokens {
    let Ok(Value::Array(list)) =
        serde_json::from_str::<Value>(layouts_json)
    else {
        return CardLayoutTokens::default();
    };
    for raw in &list {
        let t = resolve_card_layout(raw, card_type, host);
        if !t.is_default() {
            return t;
        }
    }
    CardLayoutTokens::default()
}

/// URL 主机名抽取（apply.hosts 匹配入参）：
/// 剥 scheme/路径/端口/www. 前缀并小写；
/// 非 http(s) 形回空串（hosts 非空恒不命中）。
pub fn card_layout_host(url: &str) -> String {
    let u = url.trim();
    let rest = u
        .strip_prefix("https://")
        .or_else(|| u.strip_prefix("http://"));
    let Some(rest) = rest else {
        return String::new();
    };
    let host = rest
        .split(['/', '?', '#'])
        .next()
        .unwrap_or("")
        .rsplit('@')
        .next()
        .unwrap_or("")
        .split(':')
        .next()
        .unwrap_or("")
        .to_ascii_lowercase();
    host.strip_prefix("www.")
        .map(str::to_string)
        .unwrap_or(host)
}

/// 副题只认作者（骨架契约）：与来源同词或
/// 平台占位名即空，不与来源行重复；哔哩哔哩
/// 隐（来源名/video 型 bilibili 链）同收此
/// 单点。平台集与一期编辑面同表。
pub fn card_subtitle_author_only(
    subtitle: &str,
    source: &str,
    meta_type: &str,
    url: &str,
) -> String {
    const PLATFORMS: [&str; 8] = [
        "小红书",
        "rednote.com",
        "QQ音乐",
        "QQ音乐分享",
        "抖音",
        "哔哩哔哩",
        "Bilibili",
        "微信公众号",
    ];
    if subtitle == source
        || PLATFORMS.contains(&subtitle)
        || (meta_type == "video"
            && (url.contains("bilibili") || url.contains("b23.tv")))
    {
        String::new()
    } else {
        subtitle.to_string()
    }
}

/// 导出变体 CSS（HTML/PDF-print 共用）：只认
/// 非默认令牌类，默认骨架零规则命中、逐像素
/// 不变。几何与一期编辑面 editor.css 变体段
/// 同值（row 缩略 96、badge 角标、overlay 叠
/// 字渐变、density 体垫、radius s/m 认导出
/// --radius-10/22 令牌、tone platform 认
/// --color-accent/dark 深底）；导出结构差异
/// 两处适配：flex/absolute 锚 .lkc-card（锚
/// 包裹层内）、封面图 height:100% 满幅裁切
/// （Web 兜底面 height:auto 在比例盒内溢出
/// 裁切、方图/16:9 盒高变后须满盒）。
pub const EXPORT_CARD_LAYOUT_CSS: &str = "\
.note-link-card[class*=\"lkc-layout-\"] .lkc-cover img{height:100%}\
.note-link-card.lkc-ratio-16-9 .lkc-cover{aspect-ratio:16/9}\
.note-link-card.lkc-ratio-1-1 .lkc-cover{aspect-ratio:1/1}\
.note-link-card.lkc-radius-s{border-radius:var(--radius-10)}\
.note-link-card.lkc-radius-m{border-radius:var(--radius-22)}\
.note-link-card.lkc-density-compact .lkc-body{padding:8px 10px}\
.note-link-card.lkc-density-roomy .lkc-body{padding:14px 18px 16px}\
.note-link-card.lkc-source-hidden .lkc-source{display:none}\
.note-link-card.lkc-source-badge .lkc-card{position:relative}\
.note-link-card.lkc-source-badge .lkc-source{position:absolute;top:8px;left:8px;width:fit-content;max-width:calc(100% - 16px);height:24px;box-sizing:border-box;gap:4px;margin:0;padding:5px 10px;line-height:14px;border-radius:999px;background:rgba(0,0,0,.55);border:.5px solid rgba(255,255,255,.18);box-shadow:0 2px 5px rgba(0,0,0,.18);color:#fff;font-weight:700}\
.note-link-card.lkc-source-badge .lkc-source-icon{width:14px;height:14px;justify-content:center}\
.note-link-card.lkc-source-badge .lkc-source-dot{background:#fff;opacity:.6}\
.note-link-card.lkc-source-badge .lkc-source-text{flex:0 1 auto;line-height:14px}\
.note-link-card.lkc-layout-compact .lkc-cover{display:none}\
.note-link-card.lkc-layout-row .lkc-card{display:flex;align-items:flex-start}\
.note-link-card.lkc-layout-row .lkc-cover{flex:0 0 96px;width:96px;border-radius:var(--radius-10);margin:14px 0 14px 14px}\
.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source{top:22px;left:22px;max-width:80px;height:22px;padding:4px 7px}\
.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source-icon,.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source-dot{display:none}\
.note-link-card.lkc-layout-row .lkc-body{flex:1 1 auto;min-width:0}\
.note-link-card.lkc-layout-overlay .lkc-card{position:relative}\
.note-link-card.lkc-layout-overlay .lkc-body{position:absolute;left:0;right:0;bottom:0;color:#fff;background:linear-gradient(transparent,rgba(0,0,0,.65))}\
.note-link-card.lkc-layout-overlay .lkc-title,.note-link-card.lkc-layout-overlay .lkc-subtitle,.note-link-card.lkc-layout-overlay .lkc-source{color:#fff}\
.note-link-card.lkc-tone-platform .lkc-source{color:var(--color-accent)}\
.note-link-card.lkc-tone-dark .lkc-body{background:#1c1c1e}\
.note-link-card.lkc-tone-dark .lkc-title{color:#fff}\
.note-link-card.lkc-layout-overlay.lkc-tone-dark .lkc-body{background:linear-gradient(transparent,rgba(0,0,0,.65))}";

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    /// 六变体令牌组合（docs/CARD-LAYOUT.md）：
    /// A top+2.4（默认）/B row/C compact/
    /// D overlay/E top+1:1/F top+16:9 逐项解析
    /// + 类串形态；A 全默认类串空（标记不变）。
    #[test]
    fn six_variants_resolve_and_classes() {
        let cases = [
            (json!({"layout":"top","coverRatio":"2.4"}), ""),
            (
                json!({"layout":"row"}),
                " lkc-layout-row lkc-ratio-2-4 \
                 lkc-source-tail lkc-radius-l \
                 lkc-density-regular lkc-tone-neutral",
            ),
            (
                json!({"layout":"compact","density":"compact"}),
                " lkc-layout-compact lkc-ratio-2-4 \
                 lkc-source-tail lkc-radius-l \
                 lkc-density-compact lkc-tone-neutral",
            ),
            (
                json!({"layout":"overlay","source":"hidden","tone":"dark"}),
                " lkc-layout-overlay lkc-ratio-2-4 \
                 lkc-source-hidden lkc-radius-l \
                 lkc-density-regular lkc-tone-dark",
            ),
            (
                json!({"layout":"top","coverRatio":"1:1","source":"badge","radius":"m","tone":"platform"}),
                " lkc-layout-top lkc-ratio-1-1 \
                 lkc-source-badge lkc-radius-m \
                 lkc-density-regular lkc-tone-platform",
            ),
            (
                json!({"layout":"top","coverRatio":"16:9","radius":"s","density":"roomy"}),
                " lkc-layout-top lkc-ratio-16-9 \
                 lkc-source-tail lkc-radius-s \
                 lkc-density-roomy lkc-tone-neutral",
            ),
        ];
        for (variant, want) in cases {
            let raw = json!({"version":1,"variants":[variant]});
            let t = resolve_card_layout(&raw, "musicCard", "y.qq.com");
            assert_eq!(t.classes(), want, "{raw}");
        }
    }

    /// 负对照：无声明/坏版/未知令牌/apply 不
    /// 命中/坏 JSON 逐项回默认（类串空）；未知
    /// 令牌逐字段降级不连坐已知字段。
    #[test]
    fn unknown_and_bad_declarations_degrade() {
        let d = CardLayoutTokens::default();
        for raw in [
            json!(null),
            json!({}),
            json!({"version":99,"variants":[{"layout":"row"}]}),
            json!({"version":1,"variants":"nope"}),
            json!({"version":1,"variants":[]}),
            json!({"version":1,"variants":[
                {"apply":{"cardTypes":["musicCard"]},"layout":"row"}]}),
            json!({"version":1,"variants":[
                {"apply":{"hosts":["qq.com"]},"layout":"row"}]}),
        ] {
            assert_eq!(
                resolve_card_layout(&raw, "link-card", "example.com"),
                d,
                "{raw}"
            );
        }
        // 未知令牌逐字段降级、已知字段保留。
        let t = resolve_card_layout(
            &json!({"version":1,"variants":[
                {"layout":"diagonal","coverRatio":"3:2",
                 "source":"sideways","radius":"xl",
                 "density":"cozy","tone":"neon"}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t, d);
        let t = resolve_card_layout(
            &json!({"version":1,"variants":[
                {"layout":"diagonal","coverRatio":"1:1"}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t.layout, "top");
        assert_eq!(t.cover_ratio, "1:1");
        // hosts 域名族后缀命中（含子域、剥 www）。
        let raw = json!({"version":1,"variants":[
            {"apply":{"hosts":["qq.com"]},"layout":"row"}]});
        assert_eq!(
            resolve_card_layout(&raw, "musicCard", "y.qq.com").layout,
            "row"
        );
        assert_eq!(
            card_layout_host("https://www.Y.QQ.com:443/s?x=1"),
            "y.qq.com"
        );
        assert_eq!(card_layout_host("ftp://qq.com/s"), "");
        // 多声明首个非默认生效；坏 JSON 回默认。
        let list = json!([
            {"version":1,"variants":[
                {"apply":{"cardTypes":["link-card"]},"layout":"row"}]},
            {"version":1,"variants":[{"layout":"compact"}]}
        ])
        .to_string();
        assert_eq!(
            resolve_card_layouts_json(&list, "musicCard", "y.qq.com")
                .layout,
            "compact"
        );
        assert_eq!(resolve_card_layouts_json("not json", "musicCard", ""), d);
        assert_eq!(resolve_card_layouts_json("[]", "musicCard", ""), d);
    }

    /// 副题只认作者：平台名/与来源同词/bili
    /// 链隐，作者名保留（负对照不误伤）。
    #[test]
    fn subtitle_author_only() {
        for (sub, src, ty, url) in [
            ("QQ音乐", "QQ音乐", "", "https://y.qq.com/s"),
            ("小红书", "", "", "https://xiaohongshu.com/n"),
            ("哔哩哔哩", "哔哩哔哩", "video", "https://bilibili.com/v"),
            ("某UP主", "", "video", "https://b23.tv/x"),
            ("微信公众号", "微信公众号", "", "https://mp.weixin.qq.com/s"),
        ] {
            assert_eq!(
                card_subtitle_author_only(sub, src, ty, url),
                "",
                "{sub}"
            );
        }
        assert_eq!(
            card_subtitle_author_only("周杰伦", "QQ音乐", "", "https://y.qq.com/s"),
            "周杰伦"
        );
    }

    /// 导出 CSS 锁行为：每非默认令牌有认类规
    /// 则、默认令牌无规则（逐像素不变负对照）。
    #[test]
    fn export_css_covers_non_default_tokens_only() {
        for want in [
            ".lkc-ratio-16-9 .lkc-cover{aspect-ratio:16/9}",
            ".lkc-ratio-1-1 .lkc-cover{aspect-ratio:1/1}",
            ".lkc-radius-s{border-radius:var(--radius-10)}",
            ".lkc-radius-m{border-radius:var(--radius-22)}",
            ".lkc-density-compact .lkc-body",
            ".lkc-density-roomy .lkc-body",
            ".lkc-source-hidden .lkc-source{display:none}",
            ".lkc-source-badge .lkc-source{position:absolute",
            ".lkc-layout-compact .lkc-cover{display:none}",
            ".lkc-layout-row .lkc-card{display:flex",
            ".lkc-layout-overlay .lkc-body{position:absolute",
            ".lkc-tone-platform .lkc-source{color:var(--color-accent)}",
            ".lkc-tone-dark .lkc-body{background:#1c1c1e}",
        ] {
            assert!(
                EXPORT_CARD_LAYOUT_CSS.contains(want),
                "missing {want}"
            );
        }
        for banned in [
            "lkc-layout-top{",
            "lkc-ratio-2-4",
            "lkc-source-tail",
            "lkc-radius-l",
            "lkc-density-regular",
            "lkc-tone-neutral",
        ] {
            assert!(
                !EXPORT_CARD_LAYOUT_CSS.contains(banned),
                "default token rule leaked {banned}"
            );
        }
    }
}
