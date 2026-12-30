// 卡片骨架插件样式 Web 解释器（cardLayout v1，
// docs/CARD-LAYOUT.md）：解析单点与 iOS
// CardLayoutSchema 同口径（conformance 向量锁）；
// DOM 面给 ready 卡挂令牌类，CSS 认类渲染。
// 无声明/未知令牌回默认骨架逐像素不变。
(function (global) {
  "use strict";
  var DEFAULT = { layout: "top", coverRatio: "2.4",
    source: "tail", radius: "l", density: "regular",
    tone: "neutral" };
  var ALLOWED = {
    layout: ["top", "row", "compact", "overlay"],
    coverRatio: ["2.4", "16:9", "1:1"],
    source: ["tail", "badge", "hidden"],
    radius: ["s", "m", "l"],
    density: ["compact", "regular", "roomy"],
    tone: ["neutral", "platform", "dark"] };
  function pick(v, k) {
    return ALLOWED[k].indexOf(v[k]) >= 0
      ? v[k] : DEFAULT[k];
  }
  function resolve(raw, cardType, host) {
    if (!raw || raw.version !== 1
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
      Object.keys(DEFAULT).forEach(function (k) {
        out[k] = pick(v, k);
      });
      return out;
    }
    return Object.assign({}, DEFAULT);
  }
  function classes(t) {
    return ["lkc-layout-" + t.layout,
      "lkc-ratio-" + t.coverRatio.replace(":", "-")
        .replace(".", "-"),
      "lkc-source-" + t.source,
      "lkc-radius-" + t.radius,
      "lkc-density-" + t.density,
      "lkc-tone-" + t.tone].join(" ");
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
          .replace(/\blkc-(layout|ratio|source|radius|density|tone)-[\w-]+/g, "")
          .trim() + " " + classes(t);
        n++;
      });
    return n;
  }
  global.MomentCardLayout = {
    DEFAULT: DEFAULT, resolve: resolve,
    classes: classes, applyToDom: applyToDom };
})(typeof window !== "undefined" ? window : globalThis);
