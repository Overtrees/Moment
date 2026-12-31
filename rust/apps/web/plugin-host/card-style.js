// ── 卡片样式选择（cardLayout v1/v2 二期，Web）──
// version 认 1|2、v2 七令牌缺省回 v1 骨架
// （与 core card_layout.rs 同口径）。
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
    badgeStyle: "full",
    badgePosition: "coverTopLeading", disc: "off",
    coverSize: "m", titleLines: 2,
    subtitlePosition: "belowTitle",
    spacing: "regular",
    // 声明版本（默认骨架认 1，同 iOS fallback）：
    // 预览圆徽章 v1 恒显保逐像素，见 previewHtml。
    version: 1,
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
        || Array.isArray(raw)
        || (raw.version !== 1 && raw.version !== 2)
        || !Array.isArray(raw.variants)
        || raw.variants.length === 0
        || raw.variants.length > MAX_VARIANTS)
      return null;
    const variants = [];
    // v2 令牌只认 version=2，v1 变体携 v2
    // 字段忽略回缺省（向量同口径）。
    const v2 = raw.version === 2;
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
        badgeStyle: v2 ? pick(v, "badgeStyle",
          ["full", "compact", "textOnly", "hidden"],
          "full") : "full",
        badgePosition: v2 ? pick(v, "badgePosition",
          ["coverTopLeading", "coverBottomLeading",
            "tail"], "coverTopLeading")
          : "coverTopLeading",
        // disc 缺省 off（正文现无圆徽章、v2
        // disc:on 才加）；v1 携 disc 忽略回 off，
        // 预览恒显认 version 门（previewHtml）。
        disc: v2 ? pick(v, "disc", ["on", "off"], "off")
          : "off",
        coverSize: v2 ? pick(v, "coverSize",
          ["s", "m", "l"], "m") : "m",
        // titleLines 数字 1/2/3、缺省 2 认现行
        // 标题截断行数（editor.css line-clamp:2）。
        titleLines: v2 ? pick(v, "titleLines",
          [1, 2, 3], 2) : 2,
        subtitlePosition: v2
          ? pick(v, "subtitlePosition",
            ["belowTitle", "aboveTitle", "hidden"],
            "belowTitle") : "belowTitle",
        spacing: v2 ? pick(v, "spacing",
          ["compact", "regular", "roomy"], "regular")
          : "regular",
        version: raw.version,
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
  // v2 同步：badgeStyle/Position、disc、
  // coverSize（只认 row 48/64/80，顶图认整宽
  // 比例）、titleLines clamp、subtitlePosition
  // 序/隐、spacing gap；缺省全回现行预览形
  // （标题 clamp 2 认 editor 现行截断）。
  function previewHtml(sample, variant, esc) {
    const radius = { s: 14, m: 22, l: 32 }[variant.radius];
    const pad = { compact: 8, regular: 12,
      roomy: 16 }[variant.density];
    const aspect = { "2.4": "2.4/1", "16:9": "16/9",
      "1:1": "1/1" }[variant.coverRatio];
    const gap = { compact: { sub: 0, src: 2, row: 8 },
      regular: { sub: 0, src: 3, row: pad },
      roomy: { sub: 2, src: 5, row: 16 }
    }[variant.spacing];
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
    // 来源角标恒右上，与类型徽章对角不撞
    // 位（与 iOS 预览同表）：64 小封面认
    // 紧凑档纯文本（圆徽章已表类型），
    // inset 4、左右 7/上下 4、定高 22，
    // nowrap 单行截断不换行、宽上限封面
    // 减 8，纵向避让左下圆徽章；大封面
    // inset 8、左右 10/上下 5、定高 24，
    // 宽上限避让左上圆徽章。底衬深玻璃
    // .55+描边投影与正文同值。
    // v2：badgeStyle hidden 隐、badgePosition
    // tail 回文区尾（text 段渲染胶囊）、
    // coverBottomLeading 贴封面底（row 小封面
    // 恒顶、与 editor 同口径）、compact 缩档；
    // textOnly 预览徽章本即纯文本。
    const badgeBottom = variant.badgePosition
      === "coverBottomLeading"
      && variant.layout !== "row"
      && variant.layout !== "overlay";
    const badge = (small) =>
      variant.source === "badge"
        && variant.badgeStyle !== "hidden"
        && variant.badgePosition !== "tail"
      ? `<span style="position:absolute;
          ${badgeBottom
            ? `bottom:${small ? 4 : 8}px`
            : `top:${small ? 4 : 8}px`};
          right:${small ? 4 : 8}px;
          max-width:${small
            ? "calc(100% - 8px)"
            : "calc(100% - 96px)"};
          height:${variant.badgeStyle === "full"
            ? (small ? 22 : 24) : 22}px;
          box-sizing:border-box;white-space:nowrap;
          overflow:hidden;text-overflow:ellipsis;
          font-size:11px;font-weight:700;color:#fff;
          line-height:14px;
          background:rgba(0,0,0,.55);
          border:.5px solid rgba(255,255,255,.18);
          box-shadow:0 2px 5px rgba(0,0,0,.18);
          border-radius:999px;
          padding:${variant.badgeStyle === "compact"
            ? "4px 8px"
            : variant.badgeStyle === "textOnly"
              ? "4px 7px"
              : (small ? "4px 7px" : "5px 10px")}"
          >${esc(sample.source)}</span>`
      : "";
    // 风景照封面（同 iOS）：photo/gradient
    // 原色、solid 叠平台色洗，深色压暗认
    // mn-card-cover 类（panel 样式表），
    // 不用简单纯色；图缺失时平台渐变垫底。
    // 类型图标认玻璃圆徽章（mn-card-cover-disc
    // 类认 glass-control 令牌随深浅/降低透明
    // 度翻转，非正方形包裹）：大封面左上
    // inset 10、直径 clamp(36px,封面宽 16%,
    // 56px)、图标直径 50%；row 64 小封面
    // 自适应档左下 inset 5、直径 28、图标 14
    // （来源角标右上纵向错开）。几何与 iOS
    // CardStylePreviewCard.cover 同表。
    const coverBg = `linear-gradient(135deg,`
      + `${platform},${platform}8c)`;
    const photo = COVER_PHOTO[sample.cardType]
      || COVER_PHOTO["link-card"];
    const glyph = sample.cardType === "musicCard"
      ? `<svg viewBox="0 0 24 24" width="50%" height="50%"
          fill="currentColor"><path d="M9 18.6A3.4 3.4 0 1 1 5.6 15.2c.5 0 .98.12 1.4.33V5.2l11-2v11.4a3.4 3.4 0 1 1-2-3.07V6.15L9 7.55z"/></svg>`
      : `<svg viewBox="0 0 24 24" width="50%" height="50%"
          fill="none" stroke="currentColor" stroke-width="2"
          stroke-linecap="round"><path d="M10 14a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1.7 1.7"/>
          <path d="M14 10a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1.7-1.7"/></svg>`;
    const cover = (extra, small) =>
      `<div style="position:relative;overflow:hidden;
        ${extra};background:${coverBg}" aria-hidden="true">`
      + `<img class="mn-card-cover" src="${photo}"
          alt="" style="position:absolute;inset:0;
          width:100%;height:100%;object-fit:cover">`
      + (sample.cover === "solid"
        ? `<span style="position:absolute;inset:0;
            background:${platform};opacity:.28"></span>`
        : "")
      // 预览圆徽章：v1 声明恒显保逐像素
      // （disc 令牌缺省 off 只认正文/导出面），
      // v2 认 disc:on 才显（同 iOS 预览面门）。
      + (!(variant.version === 1
            || variant.disc === "on") ? ""
        : `<span class="mn-card-cover-disc" style="position:absolute;
          ${small
            ? "left:5px;bottom:5px;width:28px;height:28px"
            : "left:10px;top:10px;width:clamp(36px,16%,56px);"
              + "aspect-ratio:1"}">`
          + glyph + `</span>`)
      + badge(small) + `</div>`;
    const titleHtml =
      `<div style="font-size:15px;font-weight:700;
          color:${fg};line-height:1.35;
          display:-webkit-box;-webkit-box-orient:vertical;
          -webkit-line-clamp:${variant.titleLines};
          overflow:hidden">
          ${esc(sample.title)}</div>`;
    const subtitleHtml = sample.subtitle
        && variant.subtitlePosition !== "hidden"
      ? `<div style="font-size:12px;color:${sub};
            margin-top:${variant.subtitlePosition
              === "aboveTitle" ? 0 : gap.sub}px;
            margin-bottom:${variant.subtitlePosition
              === "aboveTitle" ? 3 : 0}px">
            ${esc(sample.subtitle)}</div>` : "";
    const tailPill = variant.source === "badge"
      && variant.badgePosition === "tail"
      && variant.badgeStyle !== "hidden";
    // badgeStyle hidden 只隐胶囊，文区尾行
    // （source=tail）不受影响（iOS 同账）。
    const sourceHtml = tailPill
        ? `<div style="margin-top:${gap.src}px">
            <span style="display:inline-block;
            height:${variant.badgeStyle === "compact"
              ? 22 : 24}px;box-sizing:border-box;
            white-space:nowrap;overflow:hidden;
            text-overflow:ellipsis;max-width:100%;
            font-size:11px;font-weight:700;color:#fff;
            line-height:14px;background:rgba(0,0,0,.55);
            border:.5px solid rgba(255,255,255,.18);
            box-shadow:0 2px 5px rgba(0,0,0,.18);
            border-radius:999px;
            padding:${variant.badgeStyle === "compact"
              ? "4px 7px" : "5px 10px"}"
            >${esc(sample.source)}</span></div>`
        : variant.source === "tail"
          ? `<div style="font-size:12px;color:${sub};
              margin-top:${gap.src}px">
              ${esc(sample.source)}</div>`
          : "";
    const text = `<div style="min-width:0">`
      + (variant.subtitlePosition === "aboveTitle"
        ? subtitleHtml + titleHtml
        : titleHtml + subtitleHtml)
      + sourceHtml + `</div>`;
    let inner;
    if (variant.layout === "row") {
      const thumb = { s: 48, m: 64, l: 80 }
        [variant.coverSize];
      inner = `<div style="display:flex;gap:${gap.row}px;
          padding:${pad}px;align-items:center">`
        + (hasCover
          ? cover(`flex:none;width:${thumb}px;
            height:${thumb}px;
            border-radius:${Math.max(radius - pad, 0)}px`,
            true)
          : "")
        + text + `</div>`;
    }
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
