// ── 首页笔记卡样式选择（noteCardLayout
// v1，Web）──
// 契约真源 docs/NOTE-CARD-LAYOUT.md：
// manifest.noteCardLayout 纯数据声明，
// 宿主骨架硬编码；选择存宿主设置、不写
// 笔记数据，无选择/停用/卸载/坏声明回
// 默认骨架逐像素不变。令牌值域/回落派生
// 与 iOS MomentCardLayout.swift
// NoteCardStyle 同表同判（锁 [456] 双端
// 键字面与值域表）。首页消费认 Rust
// note_card_layout.rs 同口径解析（容器
// 类单点、逐卡零解析）；本文件认详情
// 注入段预览与选择写者。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS
  // NoteCardStyleSelection.key 逐字同值。
  const SELECTION_KEY =
    "moment.noteCardStyle.selectedPluginId.v1";
  // 缺省全贴现行卡面；titleLines 0=面别
  // 现行（行卡 1/方文卡 3/方图卡 1），
  // 声明 1|2|3 才统一各面行数上限。
  const FALLBACK = Object.freeze({
    radius: "l", density: "regular",
    coverRatio: "16:9", meta: "show",
    titleLines: 0, pinPosition: "leading",
  });
  const DOMAINS = {
    radius: ["s", "m", "l"],
    density: ["compact", "regular", "roomy"],
    coverRatio: ["2.4", "16:9", "1:1"],
    meta: ["show", "hidden"],
    titleLines: [1, 2, 3],
    pinPosition: ["leading", "trailing",
      "corner", "hidden"],
  };
  function pick(raw, key) {
    return DOMAINS[key].includes(raw[key])
      ? raw[key] : FALLBACK[key];
  }
  // 宽容降级：版本不符/非对象回 null
  // （无样式、不入选项），未知令牌逐
  // 字段回缺省、未知字段忽略，永不拒包
  // 不白屏（工具严面认 sign-plugin）。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return null;
    const out = {};
    for (const k of Object.keys(DOMAINS))
      out[k] = pick(raw, k);
    return out;
  }
  // 已装样式插件选项：只收声明
  // noteCardLayout 且结构有效的件；停用
  // 件仍列出（看得见回落原因）。
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {})
      .flatMap((rec) => {
        const m = rec && rec.manifest;
        const decl = m
          && parseDeclaration(m.noteCardLayout);
        return decl ? [{ id: m.id, name: m.name,
          enabled: rec.enabled !== false,
          declaration: decl,
          iconSymbol: (m.icon && m.icon.symbol)
            || "",
          iconTint: (m.icon && m.icon.tint)
            || "" }] : [];
      });
  }
  // 生效派生：只认选择键所指且已装、启用、
  // 声明有效的件；仅安装不生效。选择为空/
  // 卸载/停用恒回 null（默认骨架）；纯派生
  // 不写回，重新启用自动恢复所选。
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
  function effective(plugins, storage) {
    const options = optionsFromInstalled(plugins);
    const id = effectiveId(
      loadSelected(storage), options);
    if (!id) return null;
    return { id, declaration: options.find(
      (o) => o.id === id).declaration };
  }
  // 容器令牌类（与 Rust classes() 同形）：
  // 缺省类在 CSS 无规则、逐像素不变。
  function classes(t) {
    return ["ncl-radius-" + t.radius,
      "ncl-density-" + t.density,
      "ncl-cover-" + t.coverRatio
        .replace(":", "-").replace(".", "-"),
      "ncl-meta-" + t.meta,
      "ncl-title-" + t.titleLines,
      "ncl-pin-" + t.pinPosition].join(" ");
  }
  // 预览样本卡 HTML：文本卡+图文卡两面，
  // 几何映射与 iOS NoteCardStylePreview
  // 同表（行卡半径 s10/m22/l32、密度垫
  // compact 10/12、regular 14/16、
  // roomy 18/20；封面比例认声明；meta
  // hidden 整行不渲染；置顶圆点认位）。
  // 颜色认宿主 CSS 变量随深浅。
  function previewHtml(style, esc, labels) {
    const L = labels || {};
    const radius = { s: 10, m: 22, l: 32 }
      [style.radius];
    const pad = { compact: "10px 12px",
      regular: "14px 16px",
      roomy: "18px 20px" }[style.density];
    const aspect = { "2.4": "2.4/1",
      "16:9": "16/9", "1:1": "1/1" }
      [style.coverRatio];
    const lines = style.titleLines || 1;
    const pin = `<span aria-hidden="true"
      style="flex:none;width:6px;height:6px;
      border-radius:50%;
      background:var(--color-warning-fg,#f5a623)">
      </span>`;
    const pinLead = style.pinPosition === "leading"
      ? pin : "";
    const pinTrail = style.pinPosition === "trailing"
      ? pin : "";
    const pinCorner = style.pinPosition === "corner"
      ? `<span aria-hidden="true"
          style="position:absolute;top:10px;
          right:10px;width:7px;height:7px;
          border-radius:50%;
          background:var(--color-warning-fg,#f5a623)">
          </span>` : "";
    const meta = style.meta === "hidden" ? ""
      : `<div style="font-size:12px;margin-top:4px;
          color:var(--text-secondary,#626267)">
          ${esc(L.meta || "刚刚  摘要预览文字")}</div>`;
    const title = (text) =>
      `<div style="display:flex;align-items:center;
          gap:6px">${pinLead}
        <span style="flex:1;min-width:0;
          font-size:15px;font-weight:700;
          color:var(--text-main,#1a1a1a);
          line-height:1.35;display:-webkit-box;
          -webkit-box-orient:vertical;
          -webkit-line-clamp:${lines};
          overflow:hidden">${esc(text)}</span>
        ${pinTrail}</div>`;
    const card = (inner) =>
      `<div role="img" style="position:relative;
          background:var(--card-bg,#fff);
          border:.5px solid var(--border-color,#ddd);
          border-radius:${radius}px;overflow:hidden">
        ${pinCorner}${inner}</div>`;
    const textCard = card(
      `<div style="padding:${pad}">`
      + title(L.title || "首页笔记卡标题预览")
      + meta + `</div>`);
    const imageCard = card(
      `<div aria-hidden="true"
          style="aspect-ratio:${aspect};
          background:linear-gradient(135deg,
            var(--color-accent,#0a84ff),
            var(--color-accent,#0a84ff)8c)">
        </div><div style="padding:${pad}">`
      + title(L.coverTitle || "带封面的笔记标题预览")
      + meta + `</div>`);
    return textCard + imageCard;
  }

  const api = { SELECTION_KEY, FALLBACK,
    parseDeclaration, optionsFromInstalled,
    effectiveId, isFallenBack, loadSelected,
    saveSelected, effective, classes,
    previewHtml };
  global.MomentNoteCardStyle = api;
  if (typeof module !== "undefined" && module.exports)
    module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
