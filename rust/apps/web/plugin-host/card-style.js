// ── 卡片样式选择（cardLayout v1 二期，Web）──
// 选择归样式插件详情宿主注入段（panel.js），
// 扩展面无独立行/子页。
// 契约真源 docs/CARD-LAYOUT.md（一期线）：manifest.cardLayout
// 纯数据声明，宿主骨架硬编码；选择存宿主设置、不写笔记
// 数据，无选择/停用/卸载/坏声明回默认骨架。令牌值域/回落
// 派生与 iOS MomentCardStyleCore.swift 同表同判（[438] 锁
// 双端键字面与值域表）；一期解释器落地后预览改认解释器
// 渲染单点，effective() 供解释器读生效声明。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS CardStyleSelection.key 逐字同值。
  const SELECTION_KEY =
    "moment.cardStyle.selectedPluginId.v1";
  const MAX_VARIANTS = 16;
  const FALLBACK = Object.freeze({
    layout: "top", coverRatio: "2.4", source: "tail",
    radius: "l", density: "regular", tone: "neutral",
    cardTypes: [], hosts: [],
  });
  // 宿主默认样本：插件 cardLayout.preview
  // 无声明/坏声明时回此（同 iOS 默认样本）。
  const SAMPLES = Object.freeze([
    Object.freeze({ cardType: "musicCard",
      host: "y.qq.com", title: "Chicago",
      subtitle: "", source: "QQ音乐",
      cover: "photo" }),
    Object.freeze({ cardType: "link-card",
      host: "xiaohongshu.com",
      title: "哈利波特三版对比，插画版",
      subtitle: "", source: "小红书",
      cover: "photo" }),
  ]);
  const MAX_SAMPLES = 4;
  // 横屏主从对比几何令牌（与 iOS
  // CardStyleCompare 同值，[438] 锁）：容器
  // 内容宽 ≥432 入对比，左列 190、容器
  // ≥892 左列 300；窄档回 0 单列逐个详情。
  const COMPARE = Object.freeze({
    minContainerWidth: 432,
    wideContainerWidth: 892,
    narrowListWidth: 190,
    wideListWidth: 300,
  });
  function compareListWidth(containerW) {
    if (!(containerW >= COMPARE.minContainerWidth))
      return 0;
    return containerW >= COMPARE.wideContainerWidth
      ? COMPARE.wideListWidth
      : COMPARE.narrowListWidth;
  }
  // 宿主风景照封面单源（与 iOS 同图，构建
  // 拷 dist/bundle；不用简单纯色）。
  const COVER_PHOTO = Object.freeze({
    musicCard: "card-cover-music.jpg",
    "link-card": "card-cover-link.jpg",
  });

  function pick(v, key, allowed, fallback) {
    return allowed.includes(v[key]) ? v[key] : fallback;
  }
  function strings(raw) {
    return Array.isArray(raw)
      ? raw.filter((x) => typeof x === "string") : [];
  }
  // 宽容降级：版本不符/结构坏回 null（无样式），
  // 未知令牌逐字段回缺省，永不拒包不白屏。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !Array.isArray(raw.variants)
        || raw.variants.length === 0
        || raw.variants.length > MAX_VARIANTS)
      return null;
    const variants = [];
    for (const v of raw.variants) {
      if (!v || typeof v !== "object"
          || Array.isArray(v)) return null;
      const apply = v.apply && typeof v.apply === "object"
        ? v.apply : {};
      variants.push({
        layout: pick(v, "layout",
          ["top", "row", "compact", "overlay"], "top"),
        coverRatio: pick(v, "coverRatio",
          ["2.4", "16:9", "1:1"], "2.4"),
        source: pick(v, "source",
          ["tail", "badge", "hidden"], "tail"),
        radius: pick(v, "radius",
          ["s", "m", "l"], "l"),
        density: pick(v, "density",
          ["compact", "regular", "roomy"], "regular"),
        tone: pick(v, "tone",
          ["neutral", "platform", "dark"], "neutral"),
        cardTypes: strings(apply.cardTypes).filter(
          (x) => x === "musicCard" || x === "link-card"),
        hosts: strings(apply.hosts)
          .map((x) => x.toLowerCase()).filter(Boolean),
      });
    }
    return { variants,
      samples: parsePreview(raw.preview) || SAMPLES };
  }
  // preview 子声明（插件声明预览样本，改样本/
  // 变体只发插件新版、宿主零改动）：
  // cardLayout.preview{version:1,samples:[{
  // cardType,host?,title,subtitle?,source?,
  // cover?}]}，cover∈photo/gradient/solid/none；
  // 无声明/版本不符/样本全坏回 null（调用方
  // 回默认样本），坏样本逐条丢弃、未知 cover
  // 回 photo（与 iOS 同判）。
  function parsePreview(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !Array.isArray(raw.samples)) return null;
    const text = (s, key, max) => {
      const v = s[key];
      return typeof v === "string" && v.length <= max
        && !/[\u0000-\u001f\u007f]/.test(v) ? v : null;
    };
    const out = [];
    for (const s of raw.samples) {
      if (out.length >= MAX_SAMPLES) break;
      if (!s || typeof s !== "object"
          || Array.isArray(s)) continue;
      const title = text(s, "title", 80);
      if ((s.cardType !== "musicCard"
            && s.cardType !== "link-card")
          || !title) continue;
      out.push({
        cardType: s.cardType,
        host: text(s, "host", 100) || "",
        title,
        subtitle: text(s, "subtitle", 80) || "",
        source: text(s, "source", 40) || "",
        cover: pick(s, "cover",
          ["photo", "gradient", "solid", "none"],
          "photo"),
      });
    }
    return out.length ? out : null;
  }
  function matches(variant, cardType, host) {
    if (variant.cardTypes.length
        && !variant.cardTypes.includes(cardType))
      return false;
    if (!variant.hosts.length) return true;
    const h = String(host || "").toLowerCase();
    return variant.hosts.some(
      (x) => h === x || h.endsWith("." + x));
  }
  function resolveVariant(decl, cardType, host) {
    if (!decl) return FALLBACK;
    return decl.variants.find(
      (v) => matches(v, cardType, host)) || FALLBACK;
  }
  // 已装样式插件选项：只收声明 cardLayout 且结构
  // 有效的件；停用件仍列出（看得见回落原因）。
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {}).flatMap((rec) => {
      const m = rec && rec.manifest;
      const decl = m && parseDeclaration(m.cardLayout);
      return decl ? [{ id: m.id, name: m.name,
        enabled: rec.enabled !== false,
        declaration: decl,
        iconSymbol: (m.icon && m.icon.symbol) || "",
        iconTint: (m.icon && m.icon.tint) || "" }]
        : [];
    });
  }
  // 生效派生：选择为空/卸载/停用恒回 null（默认
  // 骨架）；纯派生不写回，重新启用自动恢复所选。
  function effectiveId(selected, options) {
    if (!selected) return null;
    const hit = (options || []).find(
      (o) => o.id === selected);
    return hit && hit.enabled ? hit.id : null;
  }
  function isFallenBack(selected, options) {
    return !!selected
      && effectiveId(selected, options) === null;
  }
  function loadSelected(storage) {
    try {
      const ls = storage || global.localStorage;
      const raw = ls && ls.getItem(SELECTION_KEY);
      return raw || null;
    } catch (_) { return null; }
  }
  function saveSelected(id, storage) {
    try {
      const ls = storage || global.localStorage;
      if (!ls) return;
      if (id) ls.setItem(SELECTION_KEY, id);
      else ls.removeItem(SELECTION_KEY);
    } catch (_) { /* 存储不可用回默认，不抛 */ }
  }
  // 生效声明单点（一期解释器消费）：回 {id, decl}
  // 或 null=默认骨架。
  function effective(plugins, storage) {
    const options = optionsFromInstalled(plugins);
    const id = effectiveId(loadSelected(storage), options);
    if (!id) return null;
    return { id, declaration: options.find(
      (o) => o.id === id).declaration };
  }

  // 预览卡 HTML：几何映射与 iOS CardStylePreviewCard
  // 同表（radius s14/m22/l32、density 8/12/16）。
  // 颜色认宿主 CSS 变量随深浅，tone=dark 例外。
  function previewHtml(sample, variant, esc) {
    const radius = { s: 14, m: 22, l: 32 }[variant.radius];
    const pad = { compact: 8, regular: 12,
      roomy: 16 }[variant.density];
    const aspect = { "2.4": "2.4/1", "16:9": "16/9",
      "1:1": "1/1" }[variant.coverRatio];
    const platform = sample.cardType === "musicCard"
      ? "#00b873" : "#ff295c";
    const hasCover = sample.cover !== "none";
    const dark = variant.tone === "dark"
      || (variant.layout === "overlay" && hasCover);
    const bg = variant.tone === "dark" ? "#1c1c1e"
      : variant.tone === "platform"
        ? platform + "24"
        : "var(--card-bg,#fff)";
    const fg = dark ? "#fff" : "var(--text-main,#1a1a1a)";
    const sub = dark ? "rgba(255,255,255,.75)"
      : "var(--text-secondary,#626267)";
    const badge = variant.source === "badge"
      ? `<span style="position:absolute;top:8px;right:8px;
          font-size:11px;font-weight:700;color:#fff;
          background:rgba(0,0,0,.45);border-radius:999px;
          padding:3px 8px">${esc(sample.source)}</span>`
      : "";
    // 风景照封面（同 iOS）：photo/gradient
    // 原色、solid 叠平台色洗，深色压暗认
    // mn-card-cover 类（panel 样式表），
    // 不用简单纯色；图缺失时平台渐变垫底。
    const coverBg = `linear-gradient(135deg,`
      + `${platform},${platform}8c)`;
    const photo = COVER_PHOTO[sample.cardType]
      || COVER_PHOTO["link-card"];
    const cover = (extra) =>
      `<div style="position:relative;overflow:hidden;
        ${extra};background:${coverBg};
        display:flex;align-items:center;
        justify-content:center;color:rgba(255,255,255,.9);
        font-size:28px" aria-hidden="true">`
      + `<img class="mn-card-cover" src="${photo}"
          alt="" style="position:absolute;inset:0;
          width:100%;height:100%;object-fit:cover">`
      + (sample.cover === "solid"
        ? `<span style="position:absolute;inset:0;
            background:${platform};opacity:.28"></span>`
        : "")
      + `<span style="position:relative;
          text-shadow:0 2px 6px rgba(0,0,0,.35)">`
      + (sample.cardType === "musicCard" ? "♪"
        : `<svg viewBox="0 0 24 24" width="28" height="28"
            fill="none" stroke="currentColor" stroke-width="2"
            stroke-linecap="round"><path d="M10 14a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1.7 1.7"/>
            <path d="M14 10a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1.7-1.7"/></svg>`)
      + `</span>` + badge + `</div>`;
    const text = `<div style="min-width:0">
        <div style="font-size:15px;font-weight:700;
          color:${fg};line-height:1.35">
          ${esc(sample.title)}</div>`
      + (sample.subtitle
        ? `<div style="font-size:12px;color:${sub}">
            ${esc(sample.subtitle)}</div>` : "")
      + (variant.source === "tail"
        ? `<div style="font-size:12px;color:${sub};
            margin-top:3px">${esc(sample.source)}</div>`
        : "") + `</div>`;
    let inner;
    if (variant.layout === "row")
      inner = `<div style="display:flex;gap:${pad}px;
          padding:${pad}px;align-items:center">`
        + (hasCover
          ? cover(`flex:none;width:64px;height:64px;
            border-radius:${Math.max(radius - pad, 0)}px`)
          : "")
        + text + `</div>`;
    else if (variant.layout === "compact"
        || !hasCover)
      inner = `<div style="padding:${pad}px">${text}</div>`;
    else if (variant.layout === "overlay")
      inner = `<div style="position:relative">`
        + cover(`aspect-ratio:${aspect}`)
        + `<div style="position:absolute;inset:auto 0 0 0;
            padding:${pad}px;background:linear-gradient(
            transparent,rgba(0,0,0,.55))">${text}</div></div>`;
    else
      inner = cover(`aspect-ratio:${aspect}`)
        + `<div style="padding:${pad}px">${text}</div>`;
    return `<div data-card-style-preview="${sample.cardType}"
        role="img" aria-label="${esc(sample.title)}，${esc(sample.source)}"
        style="background:${bg};border-radius:${radius}px;
        overflow:hidden">${inner}</div>`;
  }

  const api = { SELECTION_KEY, FALLBACK, SAMPLES,
    COMPARE, compareListWidth, COVER_PHOTO,
    parseDeclaration, parsePreview, resolveVariant,
    optionsFromInstalled, effectiveId, isFallenBack,
    loadSelected, saveSelected, effective, previewHtml };
  global.MomentCardStyle = api;
  if (typeof module !== "undefined" && module.exports)
    module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
