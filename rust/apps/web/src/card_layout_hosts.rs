//! 卡片样式域名族匹配解析单点（cardLayout v1
//! 二期，docs/CARD-LAYOUT-HOSTS.md）：纯数据声明
//! 的 apply 命中与优先级裁定，iOS
//! MomentCardLayoutHosts.swift / Web JS
//! plugin-host/card-layout-hosts.js 同算法同向量
//! （bridge/contract/card-layout-host-vectors.json）。
//! 优先级：host 精确 > host 后缀族（长族优先）
//! > cardType > 全局；同分认插件启用序、再认
//! 变体序。无命中回 None，消费方用默认骨架
//! 逐像素不变；命中变体即使令牌全默认也生效
//! （显式默认压过低优先级变体）。坏声明
//! fail-safe 不扩围：apply 坏形 / hosts 全无效 /
//! cardTypes 全未知 → 该变体不参选。副题口径
//! 不在本模块（只认作者不回落平台名）。
use serde_json::Value;

pub const MAX_VARIANTS: usize = 16;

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
        Self { layout: "top", cover_ratio: "2.4",
               source: "tail", radius: "l",
               density: "regular", tone: "neutral" }
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CardLayoutMatch {
    pub plugin: usize,
    pub variant: usize,
    /// "exact" / "suffix" / "cardType" / "global"
    pub tier: &'static str,
    pub tokens: CardLayoutTokens,
}

/// host 规范化：小写、去 scheme/userinfo/路径/
/// 端口/尾点/前导 *. 与 .；只认 ASCII 域名或
/// IPv6 字面（Unicode 域名须声明 punycode，
/// 否则该条目无效——三端同口径不做 IDNA）。
pub fn normalize_host(raw: &str) -> Option<String> {
    let mut s = raw.trim().to_lowercase();
    if s.is_empty() { return None; }
    if let Some(i) = s.find("://") {
        s = s[i + 3..].to_string();
    } else if let Some(rest) = s.strip_prefix("//") {
        s = rest.to_string();
    } else if !s.starts_with('[') {
        // mailto:a@b 形 scheme 无 //：冒号前无点
        // 且冒号后非纯端口 → 无 host，不猜。
        if let Some(colon) = s.find(':') {
            let after = &s[colon + 1..];
            let port_like = after
                .chars().take_while(|c| c.is_ascii_digit())
                .count();
            let port_ok = port_like > 0
                && (port_like == after.len()
                    || matches!(after.as_bytes()
                        .get(port_like),
                        Some(b'/' | b'?' | b'#')));
            if colon > 0
                && !s[..colon].contains('.')
                && !port_ok { return None; }
        }
    }
    s = s.split(['/', '?', '#']).next()
        .unwrap_or("").to_string();
    if let Some(at) = s.rfind('@') {
        s = s[at + 1..].to_string();
    }
    if let Some(rest) = s.strip_prefix("*.") {
        s = rest.to_string();
    }
    if let Some(rest) = s.strip_prefix('.') {
        s = rest.to_string();
    }
    if s.starts_with('[') {
        let end = s.find(']')?;
        let inner = &s[1..end];
        return if !inner.is_empty()
            && inner.contains(':')
            && inner.chars().all(|c|
                c.is_ascii_hexdigit() || c == ':') {
            Some(inner.to_string())
        } else { None };
    }
    if s.contains("::")
        && s.chars().all(|c|
            c.is_ascii_hexdigit() || c == ':') {
        return Some(s); // 裸 IPv6 声明（::1 形）
    }
    if let Some(colon) = s.rfind(':') {
        if s[colon + 1..].is_empty()
            || !s[colon + 1..].chars()
                .all(|c| c.is_ascii_digit()) {
            return None;
        }
        s = s[..colon].to_string();
    }
    if s.ends_with('.') { s.pop(); }
    if s.is_empty() || s.len() > 253 { return None; }
    if !s.chars().all(|c| c.is_ascii_lowercase()
        || c.is_ascii_digit() || c == '.' || c == '-') {
        return None;
    }
    for label in s.split('.') {
        if label.is_empty() || label.len() > 63
            || label.starts_with('-')
            || label.ends_with('-') { return None; }
    }
    Some(s)
}

fn pick<'a>(v: &'a Value, key: &str,
            allowed: &[&'static str],
            fallback: &'static str) -> &'static str {
    match v.get(key).and_then(Value::as_str) {
        Some(s) => allowed.iter()
            .find(|a| **a == s).copied()
            .unwrap_or(fallback),
        None => fallback,
    }
}

fn tokens_of(v: &Value) -> CardLayoutTokens {
    let d = CardLayoutTokens::default();
    CardLayoutTokens {
        layout: pick(v, "layout",
            &["top", "row", "compact", "overlay"],
            d.layout),
        cover_ratio: pick(v, "coverRatio",
            &["2.4", "16:9", "1:1"], d.cover_ratio),
        source: pick(v, "source",
            &["tail", "badge", "hidden"], d.source),
        radius: pick(v, "radius",
            &["s", "m", "l"], d.radius),
        density: pick(v, "density",
            &["compact", "regular", "roomy"],
            d.density),
        tone: pick(v, "tone",
            &["neutral", "platform", "dark"], d.tone),
    }
}

/// 单变体参选判定：(tier, host_labels,
/// type_specific)，None 不参选。tier:
/// 3 精确 / 2 后缀族 / 1 cardType / 0 全局。
fn score_variant(v: &Value, card_type: &str,
                 host: Option<&str>)
    -> Option<(u8, usize, u8)> {
    let obj = v.as_object()?;
    let apply = match obj.get("apply") {
        None => None,
        Some(a) => Some(a.as_object()?),
    };
    let mut type_specific = 0u8;
    if let Some(types) = apply
        .and_then(|a| a.get("cardTypes")) {
        let list = types.as_array()?;
        let strs: Vec<&str> = list.iter()
            .filter_map(Value::as_str).collect();
        if !strs.is_empty() {
            if !strs.contains(&card_type) {
                return None;
            }
            type_specific = 1;
        }
    }
    let hosts = match apply
        .and_then(|a| a.get("hosts")) {
        None => return Some(
            (type_specific, 0, type_specific)),
        Some(h) => h.as_array()?,
    };
    if hosts.is_empty() {
        return Some((type_specific, 0, type_specific));
    }
    let declared: Vec<String> = hosts.iter()
        .filter_map(Value::as_str)
        .filter_map(normalize_host).collect();
    if declared.is_empty() { return None; }
    let host = host?;
    let mut best: Option<(u8, usize, u8)> = None;
    for d in &declared {
        let labels = d.split('.').count();
        let cand = if host == d {
            Some((3, labels, type_specific))
        } else if !host.contains(':')
            && host.len() > d.len()
            && host.ends_with(d.as_str())
            && host.as_bytes()[host.len() - d.len() - 1]
                == b'.' {
            // 后缀族认标签边界：evilqq.com 与
            // qq.com.evil.com 均不命中 qq.com。
            Some((2, labels, type_specific))
        } else { None };
        if let Some(c) = cand {
            if best.map_or(true, |b|
                (c.0, c.1) > (b.0, b.1)) {
                best = Some(c);
            }
        }
    }
    best
}

const TIER_NAMES: [&str; 4] =
    ["global", "cardType", "suffix", "exact"];

/// 解析单点：plugins 为启用序数组，元素
/// {enabled?, cardLayout}（enabled 缺省 true）；
/// url 优先、host 兜底。无命中回 None。
pub fn resolve(plugins: &[Value], card_type: &str,
               url: Option<&str>, host: Option<&str>)
    -> Option<CardLayoutMatch> {
    let host_norm = url.and_then(normalize_host)
        .or_else(|| host.and_then(normalize_host));
    let mut winner: Option<((u8, usize, u8),
        CardLayoutMatch)> = None;
    for (pi, plugin) in plugins.iter().enumerate() {
        if plugin.get("enabled")
            .and_then(Value::as_bool) == Some(false) {
            continue;
        }
        let raw = match plugin.get("cardLayout") {
            Some(r) if r.get("version")
                .and_then(Value::as_f64) == Some(1.0)
                => r,
            _ => continue,
        };
        let variants = match raw.get("variants")
            .and_then(Value::as_array) {
            Some(v) => v,
            None => continue,
        };
        for (vi, variant) in variants.iter()
            .take(MAX_VARIANTS).enumerate() {
            let score = match score_variant(
                variant, card_type,
                host_norm.as_deref()) {
                Some(s) => s,
                None => continue,
            };
            // 同分不替换：先到者胜 = 插件启用序、
            // 变体序（遍历序即裁定序）。
            if winner.as_ref().map_or(true,
                |(s, _)| score > *s) {
                winner = Some((score, CardLayoutMatch {
                    plugin: pi, variant: vi,
                    tier: TIER_NAMES[score.0 as usize],
                    tokens: tokens_of(variant),
                }));
            }
        }
    }
    winner.map(|(_, m)| m)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn vectors_all_pass() {
        let raw = include_str!(
            "../../../../bridge/contract/\
             card-layout-host-vectors.json");
        let doc: Value = serde_json::from_str(raw)
            .expect("vectors parse");
        let cases = doc["cases"].as_array().unwrap();
        assert!(cases.len() >= 30);
        for c in cases {
            let plugins = c["plugins"].as_array()
                .unwrap().clone();
            let got = resolve(&plugins,
                c["cardType"].as_str().unwrap(),
                c.get("url").and_then(Value::as_str),
                c.get("host").and_then(Value::as_str));
            let expect = &c["expect"];
            let name = c["name"].as_str().unwrap();
            match (&got, expect["winner"].as_object()) {
                (None, None) => {}
                (Some(m), Some(w)) => {
                    assert_eq!(m.plugin,
                        w["plugin"].as_u64().unwrap()
                            as usize, "{name} plugin");
                    assert_eq!(m.variant,
                        w["variant"].as_u64().unwrap()
                            as usize, "{name} variant");
                    assert_eq!(m.tier,
                        w["tier"].as_str().unwrap(),
                        "{name} tier");
                }
                _ => panic!("{name} winner mismatch: \
                             {got:?} vs {expect}"),
            }
            let t = got.map(|m| m.tokens)
                .unwrap_or_default();
            let e = &expect["tokens"];
            assert_eq!(t.layout,
                e["layout"].as_str().unwrap(), "{name}");
            assert_eq!(t.cover_ratio,
                e["coverRatio"].as_str().unwrap(),
                "{name}");
            assert_eq!(t.source,
                e["source"].as_str().unwrap(), "{name}");
            assert_eq!(t.radius,
                e["radius"].as_str().unwrap(), "{name}");
            assert_eq!(t.density,
                e["density"].as_str().unwrap(),
                "{name}");
            assert_eq!(t.tone,
                e["tone"].as_str().unwrap(), "{name}");
        }
    }

    #[test]
    fn negative_controls() {
        // 标签边界：无边界 endsWith 旧式会命中，
        // 本解析不得命中（向量同格，此处直锁）。
        let plugins = vec![serde_json::json!({
            "cardLayout": {"version": 1, "variants": [
                {"apply": {"hosts": ["qq.com"]},
                 "layout": "row"}]}})];
        assert!(resolve(&plugins, "musicCard", None,
            Some("evilqq.com")).is_none());
        assert!(resolve(&plugins, "musicCard", None,
            Some("qq.com.evil.example")).is_none());
        // 坏声明不扩围：hosts 全无效不得变全局。
        let bad = vec![serde_json::json!({
            "cardLayout": {"version": 1, "variants": [
                {"apply": {"hosts": ["!!!"]},
                 "layout": "row"}]}})];
        assert!(resolve(&bad, "musicCard", None,
            Some("y.qq.com")).is_none());
    }
}
