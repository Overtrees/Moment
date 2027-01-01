//! 卡片样式声明 cardLayout v1/v2 导出解释器
//! （二期导出认声明）：manifest.cardLayout
//! 纯数据声明、宿主令牌枚举，schema 契约与
//! 一期双端解释器（iOS CardLayoutSchema /
//! Web MomentCardLayout，docs/CARD-LAYOUT.md）
//! 同口径——version 认 1|2（v2 variant 新增
//! badgeStyle/badgePosition/coverSize/
//! titleLines/subtitlePosition/spacing 六令牌，
//! 缺省全回 v1 骨架、v1 声明兼容）、variants
//! ≤16、首个
//! apply 命中变体生效、未知令牌逐字段降级
//! 默认骨架、坏声明整表回默认，永不拒导出。
//! 无声明/全默认令牌 → 导出标记与现行默认
//! 骨架逐字不变（classes 为空串）；非默认才
//! 挂令牌类、几何由 EXPORT_CARD_LAYOUT_CSS
//! 认类渲染（与编辑面 editor.css 变体段同值
//! 同类名）。MD 导出不消费本模块（无样式）。

use serde_json::Value;

/// 令牌集（缺省 = 默认骨架 top+2.4+tail+
/// l+regular+neutral，与一期 DEFAULT 同值；
/// v2 六令牌缺省 full/coverTopLeading/m/
/// 2/belowTitle/regular（封面不叠类型图标，
/// 来源项已体现，2026-12-31 用户裁定；存量
/// disc 声明宿主忽略）；titleLines 缺省 2
/// 认现行标题截断行数（editor.css .lkc-title
/// -webkit-line-clamp:2），保逐像素不变）。
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CardLayoutTokens {
    pub layout: &'static str,
    pub cover_ratio: &'static str,
    pub source: &'static str,
    pub radius: &'static str,
    pub density: &'static str,
    pub tone: &'static str,
    /// v2 来源徽章形：full/compact/textOnly/hidden。
    pub badge_style: &'static str,
    /// v2 徽章位（source=badge 时生效）：
    /// coverTopLeading/coverBottomLeading/tail。
    pub badge_position: &'static str,
    /// v2 封面尺寸档：s/m/l。
    pub cover_size: &'static str,
    /// v2 标题截断行数：1/2/3。
    pub title_lines: u8,
    /// v2 副题位：belowTitle/aboveTitle/hidden。
    pub subtitle_position: &'static str,
    /// v2 元素间距档：compact/regular/roomy。
    pub spacing: &'static str,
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
            badge_style: "full",
            badge_position: "coverTopLeading",
            cover_size: "m",
            title_lines: 2,
            subtitle_position: "belowTitle",
            spacing: "regular",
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
    /// 的单点保证。v2 类只挂非缺省值：v1 声明
    /// 类串与 v2 前逐字同形，缺省令牌在 CSS
    /// 无规则（双重保逐像素）。
    pub fn classes(&self) -> String {
        if self.is_default() {
            return String::new();
        }
        let d = Self::default();
        let mut out = format!(
            " lkc-layout-{} lkc-ratio-{} lkc-source-{} \
             lkc-radius-{} lkc-density-{} lkc-tone-{}",
            self.layout,
            self.cover_ratio.replace(':', "-").replace('.', "-"),
            self.source,
            self.radius,
            self.density,
            self.tone,
        );
        if self.badge_style != d.badge_style {
            out.push_str(&format!(
                " lkc-badge-style-{}",
                kebab(self.badge_style)
            ));
        }
        if self.badge_position != d.badge_position {
            out.push_str(&format!(
                " lkc-badge-pos-{}",
                kebab(self.badge_position)
            ));
        }
        if self.cover_size != d.cover_size {
            out.push_str(&format!(
                " lkc-cover-size-{}",
                self.cover_size
            ));
        }
        if self.title_lines != d.title_lines {
            out.push_str(&format!(
                " lkc-title-lines-{}",
                self.title_lines
            ));
        }
        if self.subtitle_position != d.subtitle_position {
            out.push_str(&format!(
                " lkc-subtitle-pos-{}",
                kebab(self.subtitle_position)
            ));
        }
        if self.spacing != d.spacing {
            out.push_str(&format!(
                " lkc-spacing-{}",
                self.spacing
            ));
        }
        out
    }

    /// 令牌 JSON（PDF 自绘经 FFI 消费，键名与
    /// schema 字段同名；titleLines 为数字）。
    pub fn to_json(&self) -> String {
        serde_json::json!({
            "layout": self.layout,
            "coverRatio": self.cover_ratio,
            "source": self.source,
            "radius": self.radius,
            "density": self.density,
            "tone": self.tone,
            "badgeStyle": self.badge_style,
            "badgePosition": self.badge_position,
            "coverSize": self.cover_size,
            "titleLines": self.title_lines,
            "subtitlePosition": self.subtitle_position,
            "spacing": self.spacing,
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
const BADGE_STYLES: [&str; 4] =
    ["full", "compact", "textOnly", "hidden"];
const BADGE_POSITIONS: [&str; 3] =
    ["coverTopLeading", "coverBottomLeading", "tail"];
const COVER_SIZES: [&str; 3] = ["s", "m", "l"];
const SUBTITLE_POSITIONS: [&str; 3] =
    ["belowTitle", "aboveTitle", "hidden"];
const SPACINGS: [&str; 3] = ["compact", "regular", "roomy"];
const MAX_VARIANTS: usize = 16;

/// camelCase 令牌值 → kebab 类名段
/// （textOnly→text-only、coverTopLeading→
/// cover-top-leading），与 Web classes() 同形。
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

fn str_list(v: Option<&Value>) -> Vec<&str> {
    v.and_then(Value::as_array)
        .map(|a| a.iter().filter_map(Value::as_str).collect())
        .unwrap_or_default()
}

/// titleLines 数字令牌：只认整数 1/2/3
/// （2.0 形同认），余值/字符串回缺省 2。
fn pick_title_lines(v: &Value) -> u8 {
    match v.get("titleLines").and_then(Value::as_f64) {
        Some(n) if n.fract() == 0.0 && (1.0..=3.0).contains(&n) => {
            n as u8
        }
        _ => CardLayoutTokens::default().title_lines,
    }
}

/// 单声明解析：card_type 认 musicCard/link-card，
/// host 认域名族后缀（空 apply 集 = 全命中）；
/// version 非 1|2 / variants 非数组 / 无命中回
/// 默认。v2 令牌逐字段降级，v1 声明缺字段全
/// 回缺省（兼容逐像素）。
pub fn resolve_card_layout(
    raw: &Value,
    card_type: &str,
    host: &str,
) -> CardLayoutTokens {
    let d = CardLayoutTokens::default();
    let version = raw.get("version").and_then(Value::as_i64);
    if !matches!(version, Some(1) | Some(2)) {
        return d;
    }
    // v2 令牌只认 version=2 声明，v1 变体携
    // v2 字段忽略回缺省（向量
    // v1-with-v2-word-ignored 同口径）。
    let v2 = version == Some(2);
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
            badge_style: if v2 {
                pick(v, "badgeStyle", &BADGE_STYLES, d.badge_style)
            } else { d.badge_style },
            badge_position: if v2 {
                pick(v, "badgePosition", &BADGE_POSITIONS,
                     d.badge_position)
            } else { d.badge_position },
            cover_size: if v2 {
                pick(v, "coverSize", &COVER_SIZES, d.cover_size)
            } else { d.cover_size },
            title_lines: if v2 {
                pick_title_lines(v)
            } else { d.title_lines },
            subtitle_position: if v2 {
                pick(v, "subtitlePosition",
                     &SUBTITLE_POSITIONS, d.subtitle_position)
            } else { d.subtitle_position },
            spacing: if v2 {
                pick(v, "spacing", &SPACINGS, d.spacing)
            } else { d.spacing },
        };
    }
    d
}

/// 声明表解析：供数面只供选择键所指实际生效
/// 件一件（详情提示/正文/导出单源，仅安装未选
/// 不供数）；表内首个非默认令牌生效、全默认/
/// 空表回默认。入参为声明 JSON 数组串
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
/// 不变。几何认 iOS CardLayoutGeometry 单点
/// 同账：density 体垫 padH/padB、spacing 元
/// 素 gap（副题 2/3/5、来源 3/4/6、无副题
/// 5/7/9、row 封面-文区 8/12/16、封面-文
/// 区上距 4/6/8 与 8/10/12）、row 缩略宽
/// s64/m96/l128、顶图/叠字 coverSize 比例
/// 缩放 s×1.25/l×0.8、胶囊定高内距（compact
/// 22/4/7、full/textOnly 24/5/10）恒白字深
/// 底（tone platform 只染尾行、叠字/深底副
/// 题来源白 0.8）、标题 clamp 认 titleLines
/// （缺省 2）、副题 clamp 2。
/// 叠字渐变载体（2026-12-31 307 真机照片：
/// 文区负边距叠进框、封面整面纯黑）：文区
/// 全高盒的 CSS 线性渐变在 WKWebView
/// 打印 formatter 面 transparent 段 alpha 被
/// 丢弃成实黑盖图（306 grid 文区仅文高、图
/// 可见文落图下，与本轮只差文区盒全高+
/// 渐变满幅；macOS 打印面渐变 transparent
/// 变实色有公开缺陷同族）。整替渐变载体：
/// 同形 alpha 坡（上半全透→底 0.65 黑）以
/// 1×128 PNG data URI 拉伸满盒，图片 alpha
/// 走 PDF SMask 合成、屏面打印同形；CSS
/// 渐变回潮由单测负对照锁。
/// 结构根治（2026-12-31 真机导出叠字文字整
/// 幅消失+经典胶囊蓝字压深底）：变体卡
/// .lkc-card 恒 block+relative 作 absolute
/// 锚（iOS 导出基础 CSS 未给 display、span
/// 内联锚致叠字文区落卡外被裁）、来源行恒
/// flex（图标/圆点/文本构成与编辑面同形，
/// 基础 CSS 的 block 形 gap/圆点全失效）、
/// overlay 只在有封面时叠字（导出面显式
/// lkc-has-cover 类门、不认 :has——打印面
/// :has 失效致文区落图下黑带，2026-12-31
/// 真机 PDF 定因；无封面回流式文区）、
/// tone-dark 深底排除 overlay（渐变恒胜）、封面胶囊无封面/compact 不渲染
/// （几何 sourcePlacement 同账，尾胶囊除
/// 外）。封面图 height:100% 满幅裁切。
/// 几何比例制（2026-12-31 真机经典 PDF
/// 未达标：文区相对小/胶囊截断、HTML 正常
/// 定因）：横向与 chrome 几何（体横垫/row
/// 封面宽/row 间距/胶囊高内距边距宽上限）
/// 以 cqw 发出（编辑页值/393），393 宽逐
/// 值相等、612 打印面同构放大；px 字面在
/// 打印面相对缩水至 64% 属导出几何漏网
/// （半径/页眉胶囊已 cqw 同账）。纵向间距
/// 与字号沿字体流保持 px（与自绘 padB/gap
/// 绝对、padH/封面宽 ×k 同账）。
pub const EXPORT_CARD_LAYOUT_CSS: &str = "\
.note-link-card[class*=\"lkc-layout-\"]{--cl-padh:3.5623cqw;--cl-padb:12px;--cl-ov-padh:6.1069cqw;--cl-ov-padb:22px;--cl-gap-ts:3px;--cl-gap-ss:4px;--cl-gap-tso:7px;--cl-rowgap:3.0534cqw;--cl-covergap:6px;--cl-covergap-big:10px}\
.note-link-card.lkc-density-compact{--cl-padh:2.5445cqw;--cl-padb:8px}\
.note-link-card.lkc-density-roomy{--cl-padh:4.5802cqw;--cl-padb:16px}\
.note-link-card.lkc-spacing-compact{--cl-gap-ts:2px;--cl-gap-ss:3px;--cl-gap-tso:5px;--cl-rowgap:2.0356cqw;--cl-covergap:4px;--cl-covergap-big:8px}\
.note-link-card.lkc-spacing-roomy{--cl-gap-ts:5px;--cl-gap-ss:6px;--cl-gap-tso:9px;--cl-rowgap:4.0712cqw;--cl-covergap:8px;--cl-covergap-big:12px}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-card{display:block;position:relative}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-cover img{height:100%}\
.note-link-card.lkc-ratio-16-9 .lkc-cover{aspect-ratio:16/9}\
.note-link-card.lkc-ratio-1-1 .lkc-cover{aspect-ratio:1/1}\
.note-link-card.lkc-ratio-16-9{--cl-ratio-eff:1.7778}\
.note-link-card.lkc-ratio-1-1{--cl-ratio-eff:1}\
.note-link-card.lkc-layout-top.lkc-ratio-2-4.lkc-cover-size-s{--cl-ratio-eff:3}\
.note-link-card.lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-s{--cl-ratio-eff:3}\
.note-link-card.lkc-layout-top.lkc-ratio-2-4.lkc-cover-size-s .lkc-cover{aspect-ratio:3/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-s .lkc-cover{aspect-ratio:3/1}\
.note-link-card.lkc-layout-top.lkc-ratio-2-4.lkc-cover-size-l{--cl-ratio-eff:1.92}\
.note-link-card.lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-l{--cl-ratio-eff:1.92}\
.note-link-card.lkc-layout-top.lkc-ratio-2-4.lkc-cover-size-l .lkc-cover{aspect-ratio:1.92/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-l .lkc-cover{aspect-ratio:1.92/1}\
.note-link-card.lkc-layout-top.lkc-ratio-16-9.lkc-cover-size-s{--cl-ratio-eff:2.2222}\
.note-link-card.lkc-layout-overlay.lkc-ratio-16-9.lkc-cover-size-s{--cl-ratio-eff:2.2222}\
.note-link-card.lkc-layout-top.lkc-ratio-16-9.lkc-cover-size-s .lkc-cover{aspect-ratio:2.2222/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-16-9.lkc-cover-size-s .lkc-cover{aspect-ratio:2.2222/1}\
.note-link-card.lkc-layout-top.lkc-ratio-16-9.lkc-cover-size-l{--cl-ratio-eff:1.4222}\
.note-link-card.lkc-layout-overlay.lkc-ratio-16-9.lkc-cover-size-l{--cl-ratio-eff:1.4222}\
.note-link-card.lkc-layout-top.lkc-ratio-16-9.lkc-cover-size-l .lkc-cover{aspect-ratio:1.4222/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-16-9.lkc-cover-size-l .lkc-cover{aspect-ratio:1.4222/1}\
.note-link-card.lkc-layout-top.lkc-ratio-1-1.lkc-cover-size-s{--cl-ratio-eff:1.25}\
.note-link-card.lkc-layout-overlay.lkc-ratio-1-1.lkc-cover-size-s{--cl-ratio-eff:1.25}\
.note-link-card.lkc-layout-top.lkc-ratio-1-1.lkc-cover-size-s .lkc-cover{aspect-ratio:1.25/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-1-1.lkc-cover-size-s .lkc-cover{aspect-ratio:1.25/1}\
.note-link-card.lkc-layout-top.lkc-ratio-1-1.lkc-cover-size-l{--cl-ratio-eff:.8}\
.note-link-card.lkc-layout-overlay.lkc-ratio-1-1.lkc-cover-size-l{--cl-ratio-eff:.8}\
.note-link-card.lkc-layout-top.lkc-ratio-1-1.lkc-cover-size-l .lkc-cover{aspect-ratio:.8/1}\
.note-link-card.lkc-layout-overlay.lkc-ratio-1-1.lkc-cover-size-l .lkc-cover{aspect-ratio:.8/1}\
.note-link-card.lkc-radius-s{border-radius:var(--radius-10)}\
.note-link-card.lkc-radius-m{border-radius:var(--radius-22)}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-body{padding:var(--cl-covergap-big) var(--cl-padh) var(--cl-padb)}\
.note-link-card.lkc-layout-top:has(.lkc-cover):has(.lkc-subtitle) .lkc-body{padding-top:var(--cl-covergap)}\
.note-link-card.lkc-layout-compact .lkc-body{padding-top:10px}\
.note-link-card.lkc-layout-compact .lkc-cover{display:none}\
.note-link-card.lkc-layout-row .lkc-card{display:flex;align-items:flex-start;padding:var(--cl-padh)}\
.note-link-card.lkc-layout-row:not(:has(.lkc-subtitle)) .lkc-card{align-items:center}\
.note-link-card.lkc-layout-row.lkc-subtitle-pos-hidden .lkc-card{align-items:center}\
.note-link-card.lkc-layout-row .lkc-cover{flex:0 0 24.4275cqw;width:24.4275cqw;border-radius:var(--radius-10);margin:0}\
.note-link-card.lkc-layout-row.lkc-cover-size-s .lkc-cover{flex-basis:16.2850cqw;width:16.2850cqw}\
.note-link-card.lkc-layout-row.lkc-cover-size-l .lkc-cover{flex-basis:32.5700cqw;width:32.5700cqw}\
.note-link-card.lkc-layout-row .lkc-body{flex:1 1 auto;min-width:0;padding:0 0 0 var(--cl-rowgap)}\
.note-link-card.lkc-layout-overlay.lkc-has-cover .lkc-body{display:flex;flex-direction:column;justify-content:flex-end;box-sizing:border-box;aspect-ratio:var(--cl-ratio-eff,2.4);margin-top:calc(-100% / var(--cl-ratio-eff,2.4));position:relative;padding:0 var(--cl-ov-padh) var(--cl-ov-padb);color:#fff;background-image:url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAACACAYAAADK+QP0AAAAHklEQVR42mNgGAWUAmYmBgYGJiZMFhUlaGLoIHAGALgHASWNi3OKAAAAAElFTkSuQmCC);background-size:100% 100%;background-repeat:no-repeat}\
.note-link-card.lkc-layout-overlay.lkc-has-cover .lkc-title{color:#fff;font-size:19px}\
.note-link-card.lkc-layout-overlay.lkc-has-cover .lkc-subtitle{color:rgba(255,255,255,.8);font-size:13.5px}\
.note-link-card.lkc-layout-overlay.lkc-has-cover:not(.lkc-source-badge) .lkc-source{color:rgba(255,255,255,.8)}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-title{display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:2;overflow:hidden}\
.note-link-card.lkc-title-lines-1 .lkc-title{-webkit-line-clamp:1}\
.note-link-card.lkc-title-lines-3 .lkc-title{-webkit-line-clamp:3}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-subtitle{display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:2;overflow:hidden;margin-top:var(--cl-gap-ts)}\
.note-link-card.lkc-subtitle-pos-hidden .lkc-subtitle{display:none}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-body{display:flex;flex-direction:column}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-subtitle{order:-1;margin-top:0}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-title{order:0;margin-top:var(--cl-gap-ts)}\
.note-link-card.lkc-subtitle-pos-above-title:not(:has(.lkc-subtitle)) .lkc-title{margin-top:0}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-source{order:1}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-source{display:flex;align-items:center;gap:1.2723cqw;min-width:0;max-width:100%;margin-top:var(--cl-gap-tso)}\
.note-link-card[class*=\"lkc-layout-\"]:has(.lkc-subtitle):not(.lkc-subtitle-pos-hidden) .lkc-source{margin-top:var(--cl-gap-ss)}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-source-icon{display:inline-flex;align-items:center;flex:none}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-source-dot{width:0.7634cqw;height:0.7634cqw;border-radius:50%;background:var(--text-secondary,#888);opacity:.4;flex:none}\
.note-link-card[class*=\"lkc-layout-\"] .lkc-source-text{flex:1 1 auto;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}\
.note-link-card.lkc-source-hidden .lkc-source{display:none}\
.note-link-card.lkc-source-badge .lkc-source{position:absolute;top:2.0356cqw;left:2.0356cqw;width:fit-content;max-width:calc(100% - 4.0712cqw);height:6.1069cqw;box-sizing:border-box;gap:1.0178cqw;margin:0;padding:1.2723cqw 2.5445cqw;line-height:3.5623cqw;border-radius:999px;background:rgba(0,0,0,.55);border:.5px solid rgba(255,255,255,.18);box-shadow:0 2px 5px rgba(0,0,0,.18);color:#fff;font-weight:700}\
.note-link-card.lkc-source-badge .lkc-source-icon{width:3.5623cqw;height:3.5623cqw;justify-content:center}\
.note-link-card.lkc-source-badge .lkc-source-dot{background:#fff;opacity:.6}\
.note-link-card.lkc-source-badge .lkc-source-text{flex:0 1 auto;line-height:3.5623cqw}\
.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source{top:calc(var(--cl-padh) + 2.0356cqw);left:calc(var(--cl-padh) + 2.0356cqw);max-width:20.3562cqw;height:5.5980cqw;padding:1.0178cqw 1.7812cqw}\
.note-link-card.lkc-layout-row.lkc-cover-size-s.lkc-source-badge .lkc-source{max-width:12.2137cqw}\
.note-link-card.lkc-layout-row.lkc-cover-size-l.lkc-source-badge .lkc-source{max-width:28.4987cqw}\
.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source-icon,.note-link-card.lkc-layout-row.lkc-source-badge .lkc-source-dot{display:none}\
.note-link-card.lkc-badge-pos-cover-bottom-leading{container-type:inline-size}\
.note-link-card.lkc-source-badge.lkc-badge-pos-cover-bottom-leading:not(.lkc-layout-row):not(.lkc-layout-compact):not(.lkc-layout-overlay) .lkc-source{top:calc(100cqw / var(--cl-ratio-eff,2.4) - 8.1425cqw)}\
.note-link-card.lkc-source-badge.lkc-badge-pos-cover-bottom-leading.lkc-badge-style-compact:not(.lkc-layout-row):not(.lkc-layout-compact):not(.lkc-layout-overlay) .lkc-source{top:calc(100cqw / var(--cl-ratio-eff,2.4) - 7.6336cqw)}\
.note-link-card.lkc-source-badge.lkc-badge-pos-tail .lkc-source{position:static;margin-top:var(--cl-gap-tso);max-width:100%;height:6.1069cqw;padding:1.2723cqw 2.5445cqw}\
.note-link-card.lkc-source-badge.lkc-badge-pos-tail:has(.lkc-subtitle):not(.lkc-subtitle-pos-hidden) .lkc-source{margin-top:var(--cl-gap-ss)}\
.note-link-card.lkc-source-badge.lkc-badge-style-compact .lkc-source{height:5.5980cqw;padding:1.0178cqw 1.7812cqw}\
.note-link-card.lkc-source-badge.lkc-badge-style-compact .lkc-source-dot{display:none}\
.note-link-card.lkc-source-badge.lkc-badge-style-text-only .lkc-source{height:6.1069cqw;padding:1.2723cqw 2.5445cqw}\
.note-link-card.lkc-source-badge.lkc-badge-style-text-only .lkc-source-icon,.note-link-card.lkc-source-badge.lkc-badge-style-text-only .lkc-source-dot{display:none}\
.note-link-card.lkc-source-badge.lkc-badge-style-hidden .lkc-source{display:none}\
.note-link-card.lkc-title-lines-1 .lkc-title{display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:1;overflow:hidden}\
.note-link-card.lkc-title-lines-3 .lkc-title{display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:3;overflow:hidden}\
.note-link-card.lkc-subtitle-pos-hidden .lkc-subtitle{display:none}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-body{display:flex;flex-direction:column}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-subtitle{order:-1;margin:0 0 3px}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-source{order:1}\
.note-link-card.lkc-spacing-compact .lkc-subtitle{margin-top:1px}\
.note-link-card.lkc-spacing-compact .lkc-source{margin-top:2px}\
.note-link-card.lkc-spacing-roomy .lkc-subtitle{margin-top:5px}\
.note-link-card.lkc-spacing-roomy .lkc-source{margin-top:6px}\
.note-link-card.lkc-badge-pos-tail.lkc-spacing-compact .lkc-source{margin-top:2px}\
.note-link-card.lkc-badge-pos-tail.lkc-spacing-roomy .lkc-source{margin-top:6px}\
.note-link-card.lkc-layout-row.lkc-spacing-compact .lkc-body{padding-left:2.0356cqw}\
.note-link-card.lkc-layout-row.lkc-spacing-roomy .lkc-body{padding-left:4.0712cqw}\
.note-link-card.lkc-source-badge:not(.lkc-badge-pos-tail) .lkc-source{margin-top:0}\
.note-link-card.lkc-subtitle-pos-above-title .lkc-subtitle{margin-top:0}\
.note-link-card.lkc-source-badge:not(.lkc-badge-pos-tail):not(.lkc-has-cover) .lkc-source{display:none}\
.note-link-card.lkc-layout-compact.lkc-source-badge:not(.lkc-badge-pos-tail) .lkc-source{display:none}\
.note-link-card[class*=\"lkc-layout-\"].lkc-source-badge:not(.lkc-badge-pos-tail) .lkc-source{margin-top:0}\
.note-link-card.lkc-tone-platform:not(.lkc-source-badge):not(.lkc-layout-overlay) .lkc-source{color:var(--color-accent)}\
.note-link-card.lkc-tone-dark:not(.lkc-layout-overlay) .lkc-body{background:#1c1c1e}\
.note-link-card.lkc-tone-dark .lkc-title{color:#fff}\
.note-link-card.lkc-tone-dark .lkc-subtitle{color:rgba(255,255,255,.8)}\
.note-link-card.lkc-tone-dark:not(.lkc-source-badge) .lkc-source{color:rgba(255,255,255,.8)}";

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

    /// v2 六令牌：version 2 全量解析+类串+
    /// to_json；仅 v2 非缺省时 v1 六类同挂；
    /// v1 声明缺字段回缺省、类串逐字不变；
    /// 未知 v2 值逐字段降级不连坐；titleLines
    /// 只认整数 1/2/3；version 3 整表回默认。
    #[test]
    fn v2_tokens_resolve_degrade_and_v1_compat() {
        let raw = json!({"version":2,"variants":[{
            "layout":"row","source":"badge",
            "badgeStyle":"textOnly",
            "badgePosition":"coverBottomLeading",
            "coverSize":"s","titleLines":1,
            "subtitlePosition":"aboveTitle",
            "spacing":"roomy"}]});
        let t = resolve_card_layout(&raw, "musicCard", "y.qq.com");
        assert_eq!(t.badge_style, "textOnly");
        assert_eq!(t.badge_position, "coverBottomLeading");
        assert_eq!(t.cover_size, "s");
        assert_eq!(t.title_lines, 1);
        assert_eq!(t.subtitle_position, "aboveTitle");
        assert_eq!(t.spacing, "roomy");
        assert_eq!(
            t.classes(),
            " lkc-layout-row lkc-ratio-2-4 \
             lkc-source-badge lkc-radius-l \
             lkc-density-regular lkc-tone-neutral \
             lkc-badge-style-text-only \
             lkc-badge-pos-cover-bottom-leading \
             lkc-cover-size-s \
             lkc-title-lines-1 \
             lkc-subtitle-pos-above-title \
             lkc-spacing-roomy"
        );
        let j: Value = serde_json::from_str(&t.to_json()).unwrap();
        assert_eq!(j["badgeStyle"], "textOnly");
        assert_eq!(j["badgePosition"], "coverBottomLeading");
        assert!(j.get("disc").is_none());
        assert_eq!(j["coverSize"], "s");
        assert_eq!(j["titleLines"], 1);
        assert_eq!(j["subtitlePosition"], "aboveTitle");
        assert_eq!(j["spacing"], "roomy");
        // 存量 disc 声明退役忽略：disc:on
        // 不再产生令牌/类串，全默认逐字不变
        // （负对照，2026-12-31 用户裁定）。
        let t = resolve_card_layout(
            &json!({"version":2,"variants":[{"disc":"on"}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t, CardLayoutTokens::default());
        assert_eq!(t.classes(), "");
        // v2 全缺省 = 全默认、类串空（逐字不变）。
        let t = resolve_card_layout(
            &json!({"version":2,"variants":[{}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t, CardLayoutTokens::default());
        assert_eq!(t.classes(), "");
        // v1 兼容：缺 v2 字段回缺省。
        let t = resolve_card_layout(
            &json!({"version":1,"variants":[{"layout":"row"}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t.title_lines, 2);
        assert_eq!(t.badge_style, "full");
        assert_eq!(
            t.classes(),
            " lkc-layout-row lkc-ratio-2-4 \
             lkc-source-tail lkc-radius-l \
             lkc-density-regular lkc-tone-neutral"
        );
        // v1 携 v2 词忽略回缺省（负对照）。
        let t = resolve_card_layout(
            &json!({"version":1,"variants":[{
                "layout":"row","source":"badge",
                "badgeStyle":"compact",
                "titleLines":1}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t.badge_style, "full");
        assert_eq!(t.title_lines, 2);
        // 未知 v2 值逐字段降级、已知保留。
        let t = resolve_card_layout(
            &json!({"version":2,"variants":[{
                "badgeStyle":"huge","badgePosition":"right",
                "coverSize":"xl",
                "subtitlePosition":"side","spacing":"wide",
                "titleLines":3}]}),
            "link-card",
            "example.com",
        );
        assert_eq!(t.badge_style, "full");
        assert_eq!(t.badge_position, "coverTopLeading");
        assert_eq!(t.cover_size, "m");
        assert_eq!(t.subtitle_position, "belowTitle");
        assert_eq!(t.spacing, "regular");
        assert_eq!(t.title_lines, 3);
        // titleLines 非 1/2/3 整数回 2（负对照）。
        for bad in [
            json!(0), json!(4), json!(2.5),
            json!("1"), json!(null), json!(true),
        ] {
            let t = resolve_card_layout(
                &json!({"version":2,"variants":[
                    {"titleLines":bad}]}),
                "link-card",
                "example.com",
            );
            assert_eq!(t.title_lines, 2, "{bad}");
        }
        // version 3 不认、整表回默认。
        assert_eq!(
            resolve_card_layout(
                &json!({"version":3,"variants":[
                    {"layout":"row"}]}),
                "link-card",
                "example.com",
            ),
            CardLayoutTokens::default()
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
            ".lkc-density-compact{--cl-padh:2.5445cqw;--cl-padb:8px}",
            ".lkc-density-roomy{--cl-padh:4.5802cqw;--cl-padb:16px}",
            ".lkc-source-hidden .lkc-source{display:none}",
            ".lkc-source-badge .lkc-source{position:absolute",
            ".lkc-layout-compact .lkc-cover{display:none}",
            ".lkc-layout-row .lkc-card{display:flex",
            ".lkc-layout-overlay.lkc-has-cover .lkc-body{display:flex;flex-direction:column;justify-content:flex-end;box-sizing:border-box;aspect-ratio:var(--cl-ratio-eff,2.4);margin-top:calc(-100% / var(--cl-ratio-eff,2.4))",
            // 叠字四轮：渐变认 alpha PNG 载体
            // （打印面 CSS 渐变 alpha 丢弃盖图）。
            "background-image:url(data:image/png;base64,",
            "background-size:100% 100%",
            "[class*=\"lkc-layout-\"] .lkc-card{display:block;position:relative}",
            "[class*=\"lkc-layout-\"] .lkc-source{display:flex",
            ".lkc-tone-platform:not(.lkc-source-badge):not(.lkc-layout-overlay) .lkc-source{color:var(--color-accent)}",
            ".lkc-tone-dark:not(.lkc-layout-overlay) .lkc-body{background:#1c1c1e}",
            ".lkc-layout-row.lkc-cover-size-s .lkc-cover{flex-basis:16.2850cqw",
            ".lkc-layout-row.lkc-cover-size-l .lkc-cover{flex-basis:32.5700cqw",
            ".lkc-badge-pos-cover-bottom-leading:not(.lkc-layout-row):not(.lkc-layout-compact):not(.lkc-layout-overlay) .lkc-source{top:calc(100cqw",
            ".lkc-badge-pos-tail .lkc-source{position:static",
            ".lkc-badge-style-compact .lkc-source{height:5.5980cqw;padding:1.0178cqw 1.7812cqw}",
            ".lkc-badge-style-text-only .lkc-source{height:6.1069cqw;padding:1.2723cqw 2.5445cqw}",
            ".lkc-source-badge:not(.lkc-badge-pos-tail):not(.lkc-has-cover) .lkc-source{display:none}",
            ".lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-l .lkc-cover{aspect-ratio:1.92/1}",
            ".lkc-badge-style-compact .lkc-source-dot{display:none}",
            ".lkc-badge-style-text-only .lkc-source-icon",
            ".lkc-source-badge.lkc-badge-style-hidden .lkc-source{display:none}",
            ".lkc-title-lines-1 .lkc-title{",
            "-webkit-line-clamp:1",
            ".lkc-title-lines-3 .lkc-title{",
            "-webkit-line-clamp:3",
            ".lkc-subtitle-pos-hidden .lkc-subtitle{display:none}",
            ".lkc-subtitle-pos-above-title .lkc-subtitle{order:-1",
            ".lkc-spacing-compact{--cl-gap-ts:2px;--cl-gap-ss:3px;--cl-gap-tso:5px",
            ".lkc-spacing-roomy{--cl-gap-ts:5px;--cl-gap-ss:6px;--cl-gap-tso:9px",
            // 叠字变体①（2027-01-01 用户选定）：
            // overlay 专用左距/底距/字号层级，
            // 与原生自绘同账（24k/22/19/13.5）。
            "--cl-ov-padh:6.1069cqw;--cl-ov-padb:22px",
            "padding:0 var(--cl-ov-padh) var(--cl-ov-padb)",
            ".lkc-layout-overlay.lkc-has-cover .lkc-title{color:#fff;font-size:19px}",
            ".lkc-subtitle{color:rgba(255,255,255,.8);font-size:13.5px}",
        ] {
            assert!(
                EXPORT_CARD_LAYOUT_CSS.contains(want),
                "missing {want}"
            );
        }
        for banned in [
            "lkc-layout-top{",
            // ratio-2-4 只许与 cover-size 组合出现，
            // 单独挂根即默认令牌规则泄漏。
            ".note-link-card.lkc-ratio-2-4",
            "lkc-source-tail",
            "lkc-radius-l",
            "lkc-density-regular",
            "lkc-tone-neutral",
            "lkc-badge-style-full",
            "lkc-badge-pos-cover-top-leading",
            "lkc-disc",
            "cover-disc",
            "lkc-cover-size-m",
            "lkc-title-lines-2",
            "lkc-subtitle-pos-below-title",
            "lkc-spacing-regular",
            // 旧坏形负对照：tone 覆盖胶囊白字、
            // overlay 无封面门、row 旧封面档。
            ".lkc-tone-platform .lkc-source{",
            ".lkc-layout-overlay .lkc-body{position:absolute",
            ":has(.lkc-cover) .lkc-body",
            ".lkc-layout-overlay.lkc-has-cover .lkc-body{position:absolute",
            // 叠字三轮负对照（2026-12-31 306 真机
            // grid 同格仍落图下）：grid/absolute
            // 叠放回潮即红，只认普通流负边距。
            "display:grid",
            "grid-area",
            // 叠字四轮负对照（307 真机封面纯
            // 黑）：CSS 渐变回潮即红。
            "linear-gradient",
            ".lkc-tone-dark .lkc-body{",
            "flex-basis:72px",
            "flex-basis:120px",
            // 经典 PDF 几何缩水负对照：横向/chrome
            // 几何 px 字面回潮即红（cqw 比例制）。
            "--cl-padh:14px",
            "--cl-rowgap:12px",
            "flex:0 0 96px",
            "max-width:80px",
            "height:22px;padding:4px 7px",
        ] {
            assert!(
                !EXPORT_CARD_LAYOUT_CSS.contains(banned),
                "default token rule leaked {banned}"
            );
        }
    }
}
