// ── 卡片样式域名族匹配解析单点（cardLayout
// v1/v2 二期，docs/CARD-LAYOUT-HOSTS.md）：
// version 认 1|2、v2 七令牌缺省回 v1 骨架
// （与 core card_layout.rs 同口径）；纯数据声明
// 的 apply 命中与优先级裁定，iOS
// MomentCardLayoutHosts.swift / Web Rust
// card_layout_hosts.rs 同算法同向量
// （bridge/contract/card-layout-host-vectors.json）。
// 优先级：host 精确 > host 后缀族（长族优先）
// > cardType > 全局；同分认插件启用序、再认
// 变体序。无命中回 null，消费方用默认骨架
// 逐像素不变；命中变体即使令牌全默认也生效
// （显式默认压过低优先级变体）。坏声明
// fail-safe 不扩围：apply 坏形 / hosts 全无效 /
// cardTypes 全未知 → 该变体不参选，永不因
// 写错而变全局。副题口径不在本模块（只认
// 作者不回落平台名，骨架面既有规则不变）。
(function (global) {
  "use strict";
  const DEFAULT_TOKENS = {
    layout: "top", coverRatio: "2.4",
    source: "tail", radius: "l",
    density: "regular", tone: "neutral",
    badgeStyle: "full",
    badgePosition: "coverTopLeading", disc: "off",
    coverSize: "m", titleLines: 2,
    subtitlePosition: "belowTitle",
    spacing: "regular",
  };
  const ALLOWED = {
    layout: ["top", "row", "compact", "overlay"],
    coverRatio: ["2.4", "16:9", "1:1"],
    source: ["tail", "badge", "hidden"],
    radius: ["s", "m", "l"],
    density: ["compact", "regular", "roomy"],
    tone: ["neutral", "platform", "dark"],
    badgeStyle: ["full", "compact", "textOnly",
      "hidden"],
    badgePosition: ["coverTopLeading",
      "coverBottomLeading", "tail"],
    disc: ["on", "off"],
    coverSize: ["s", "m", "l"],
    titleLines: [1, 2, 3],
    subtitlePosition: ["belowTitle", "aboveTitle",
      "hidden"],
    spacing: ["compact", "regular", "roomy"],
  };
  const MAX_VARIANTS = 16;

  // host 规范化：小写、去 scheme/userinfo/路径/
  // 端口/尾点/前导 *. 与 .；只认 ASCII 域名或
  // IPv6 字面（Unicode 域名须声明 punycode，
  // 否则该条目无效不参选——三端同口径不做
  // IDNA 转换）。无效回 null。
  function normalizeHost(raw) {
    if (typeof raw !== "string") return null;
    let s = raw.trim().toLowerCase();
    if (!s) return null;
    const scheme = s.indexOf("://");
    if (scheme >= 0) s = s.slice(scheme + 3);
    else if (s.startsWith("//")) s = s.slice(2);
    else {
      // mailto:a@b 形 scheme 无 //：冒号前无点
      // 且冒号后非纯端口 → 无 host，不猜。
      const colon = s.indexOf(":");
      if (colon > 0 && !s.slice(0, colon).includes(".")
          && !/^\d+([/?#]|$)/.test(s.slice(colon + 1))
          && !s.startsWith("[")) return null;
    }
    s = s.split(/[/?#]/)[0];
    const at = s.lastIndexOf("@");
    if (at >= 0) s = s.slice(at + 1);
    if (s.startsWith("*.")) s = s.slice(2);
    if (s.startsWith(".")) s = s.slice(1);
    if (s.startsWith("[")) {
      const end = s.indexOf("]");
      if (end < 0) return null;
      const inner = s.slice(1, end);
      return /^[0-9a-f:]+$/.test(inner)
        && inner.includes(":") ? inner : null;
    }
    if (/^[0-9a-f:]+$/.test(s) && s.includes("::"))
      return s; // 裸 IPv6 声明（::1 形）
    const colon = s.lastIndexOf(":");
    if (colon >= 0) {
      if (!/^\d+$/.test(s.slice(colon + 1)))
        return null;
      s = s.slice(0, colon);
    }
    if (s.endsWith(".")) s = s.slice(0, -1);
    if (!s || s.length > 253) return null;
    if (!/^[a-z0-9.-]+$/.test(s)) return null;
    for (const label of s.split(".")) {
      if (!label || label.length > 63
          || label.startsWith("-")
          || label.endsWith("-")) return null;
    }
    return s;
  }

  // 卡面 host 真值：url 优先、host 兜底，
  // 认同一规范化（消费方只传其一亦可）。
  function hostOf(card) {
    if (!card) return null;
    return normalizeHost(card.url)
      ?? normalizeHost(card.host);
  }

  // v2 令牌只认 version=2，v1 变体携 v2
  // 字段忽略回缺省（向量同口径）。
  const V1_KEYS = ["layout", "coverRatio", "source",
    "radius", "density", "tone"];
  function pickTokens(variant, version) {
    const out = { ...DEFAULT_TOKENS };
    for (const key of Object.keys(ALLOWED)) {
      if (version !== 2 && !V1_KEYS.includes(key))
        continue;
      const v = variant[key];
      if (ALLOWED[key].includes(v)) out[key] = v;
    }
    return out;
  }

  // 单变体参选判定：回 {tier, hostLabels,
  // typeSpecific} 或 null 不参选。tier:
  // 3 精确 / 2 后缀族 / 1 cardType / 0 全局。
  function scoreVariant(variant, cardType, host) {
    if (!variant || typeof variant !== "object"
        || Array.isArray(variant)) return null;
    const apply = variant.apply;
    if (apply !== undefined
        && (typeof apply !== "object"
          || apply === null
          || Array.isArray(apply))) return null;
    const a = apply || {};
    let typeSpecific = 0;
    if (a.cardTypes !== undefined) {
      if (!Array.isArray(a.cardTypes)) return null;
      const types = a.cardTypes
        .filter((t) => typeof t === "string");
      if (types.length > 0) {
        if (!types.includes(cardType)) return null;
        typeSpecific = 1;
      }
    }
    if (a.hosts === undefined) {
      return { tier: typeSpecific ? 1 : 0,
        hostLabels: 0, typeSpecific };
    }
    if (!Array.isArray(a.hosts)) return null;
    if (a.hosts.length === 0) {
      return { tier: typeSpecific ? 1 : 0,
        hostLabels: 0, typeSpecific };
    }
    const declared = a.hosts
      .map(normalizeHost).filter(Boolean);
    if (declared.length === 0) return null;
    if (!host) return null;
    let best = null;
    for (const d of declared) {
      const labels = d.split(".").length;
      if (host === d) {
        const cand = { tier: 3, hostLabels: labels,
          typeSpecific };
        if (!best || cand.tier > best.tier
            || cand.hostLabels > best.hostLabels)
          best = cand;
      } else if (!host.includes(":")
          && host.endsWith("." + d)) {
        // 后缀族认标签边界：evilqq.com 与
        // qq.com.evil.com 均不命中 qq.com。
        const cand = { tier: 2, hostLabels: labels,
          typeSpecific };
        if (!best || cand.tier > best.tier
            || (cand.tier === best.tier
              && cand.hostLabels > best.hostLabels))
          best = cand;
      }
    }
    return best;
  }

  const TIER_NAMES = ["global", "cardType",
    "suffix", "exact"];

  // 解析单点：plugins 为启用序数组，元素
  // {enabled?, cardLayout}（enabled 缺省 true）；
  // card {cardType, url?, host?}。回
  // {plugin, variant, tier, tokens} 或 null。
  function resolve(plugins, card) {
    const host = hostOf(card);
    const cardType = card && card.cardType;
    let winner = null;
    (plugins || []).forEach((plugin, pi) => {
      if (!plugin || plugin.enabled === false) return;
      const raw = plugin.cardLayout;
      if (!raw || typeof raw !== "object"
          || (raw.version !== 1 && raw.version !== 2)
          || !Array.isArray(raw.variants)) return;
      raw.variants.slice(0, MAX_VARIANTS)
        .forEach((variant, vi) => {
          const s = scoreVariant(variant,
            cardType, host);
          if (!s) return;
          const cand = { ...s, plugin: pi,
            variant: vi,
            tokens: pickTokens(variant, raw.version) };
          if (!winner
              || cand.tier > winner.tier
              || (cand.tier === winner.tier
                && (cand.hostLabels
                    > winner.hostLabels
                  || (cand.hostLabels
                      === winner.hostLabels
                    && cand.typeSpecific
                      > winner.typeSpecific))))
            winner = cand;
          // 同分不替换：先到者胜 = 插件启用序、
          // 变体序（遍历序即裁定序）。
        });
    });
    if (!winner) return null;
    return { plugin: winner.plugin,
      variant: winner.variant,
      tier: TIER_NAMES[winner.tier],
      tokens: winner.tokens };
  }

  const api = { DEFAULT_TOKENS, MAX_VARIANTS,
    normalizeHost, hostOf, resolve };
  global.MomentCardLayoutHosts = api;
  if (typeof module !== "undefined"
      && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
