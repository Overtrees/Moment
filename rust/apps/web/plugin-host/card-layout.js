// 卡片骨架插件样式 Web 解释器（cardLayout
// v1/v2，docs/CARD-LAYOUT.md）：解析单点与
// core card_layout.rs 同口径（version 认 1|2、
// v2 七令牌缺省回 v1 骨架、未知逐字段降级）；
// DOM 面给 ready 卡挂令牌类，CSS 认类渲染。
// 无声明/未知令牌回默认骨架逐像素不变。
(function (global) {
  "use strict";
  // titleLines 缺省 2 认现行标题截断行数
  // （editor.css .lkc-title line-clamp:2）。
  var DEFAULT = { layout: "top", coverRatio: "2.4",
    source: "tail", radius: "l", density: "regular",
    tone: "neutral", badgeStyle: "full",
    badgePosition: "coverTopLeading", disc: "off",
    coverSize: "m", titleLines: 2,
    subtitlePosition: "belowTitle",
    spacing: "regular" };
  var ALLOWED = {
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
    spacing: ["compact", "regular", "roomy"] };
  function pick(v, k) {
    return ALLOWED[k].indexOf(v[k]) >= 0
      ? v[k] : DEFAULT[k];
  }
  function kebab(s) {
    return s.replace(/[A-Z]/g, function (c) {
      return "-" + c.toLowerCase();
    });
  }
  function resolve(raw, cardType, host) {
    if (!raw || (raw.version !== 1 && raw.version !== 2)
        || !Array.isArray(raw.variants))
      return Object.assign({}, DEFAULT);
    for (var i = 0; i < Math.min(raw.variants.length, 16); i++) {
      var v = raw.variants[i] || {};
      var apply = v.apply || {};
      var types = apply.cardTypes || [];
      if (types.length && types.indexOf(cardType) < 0)
        continue;
      var hosts = apply.hosts || [];
      if (hosts.length && !hosts.some(function (h) {
        return host === h || host.endsWith("." + h);
      })) continue;
      var out = {};
      // v2 令牌只认 version=2，v1 变体携 v2
      // 字段忽略回缺省（向量同口径）。
      var v1Keys = ["layout", "coverRatio", "source",
        "radius", "density", "tone"];
      Object.keys(DEFAULT).forEach(function (k) {
        out[k] = raw.version === 2
          || v1Keys.indexOf(k) >= 0
          ? pick(v, k) : DEFAULT[k];
      });
      return out;
    }
    return Object.assign({}, DEFAULT);
  }
  // 类名与 core classes() 同形；JS 面恒挂全
  // 令牌类（缺省类在 CSS 无规则、逐像素不变），
  // core 面全默认回空串、v2 只挂非缺省。
  function classes(t) {
    return ["lkc-layout-" + t.layout,
      "lkc-ratio-" + t.coverRatio.replace(":", "-")
        .replace(".", "-"),
      "lkc-source-" + t.source,
      "lkc-radius-" + t.radius,
      "lkc-density-" + t.density,
      "lkc-tone-" + t.tone,
      "lkc-badge-style-" + kebab(t.badgeStyle),
      "lkc-badge-pos-" + kebab(t.badgePosition),
      "lkc-disc-" + t.disc,
      "lkc-cover-size-" + t.coverSize,
      "lkc-title-lines-" + t.titleLines,
      "lkc-subtitle-pos-" + kebab(t.subtitlePosition),
      "lkc-spacing-" + t.spacing].join(" ");
  }
  // 给已渲染 ready 卡挂令牌类：卡型认
  // music-card-link 类、域名认 data-url/href。
  function applyToDom(root, raw) {
    if (!root || !root.querySelectorAll) return 0;
    var n = 0;
    root.querySelectorAll(".link-card-block")
      .forEach(function (el) {
        var url = el.getAttribute("data-url")
          || el.getAttribute("href") || "";
        var host = "";
        try { host = new URL(url).hostname
          .replace(/^www\./, ""); } catch (_) {}
        var type = el.classList
          .contains("music-card-link")
          ? "musicCard" : "link-card";
        var t = resolve(raw, type, host);
        el.className = el.className
          .replace(/\blkc-(layout|ratio|source|radius|density|tone|badge-style|badge-pos|disc|cover-size|title-lines|subtitle-pos|spacing)-[\w-]+/g, "")
          .trim() + " " + classes(t);
        n++;
      });
    return n;
  }
  global.MomentCardLayout = {
    DEFAULT: DEFAULT, resolve: resolve,
    classes: classes, applyToDom: applyToDom };
})(typeof window !== "undefined" ? window : globalThis);
