// ── 导出主题选择（exportTheme v1，Web）──
// 契约真源 docs/EXPORT-THEME.md：manifest.
// exportTheme 纯数据声明（palette/typeScale/
// margin），宿主定版令牌与数值；选择存宿主
// 设置、不写笔记数据，无选择/停用/卸载/坏
// 声明回默认文档。令牌值域/回落派生与 iOS
// MomentExportStyles.swift、core export_theme.rs
// 同表同判（锁对账）；导出消费认 Web Rust
// export_theme_hosts 生效单点，本模块供详情
// 选择面与预览。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS ExportThemeSelection.key
  // 逐字同值。
  const SELECTION_KEY =
    "moment.exportTheme.selectedPluginId.v1";
  const FALLBACK = Object.freeze({
    palette: "paper", typeScale: "regular",
    margin: "regular" });
  const DOMAINS = {
    palette: ["paper", "sepia", "ink", "forest"],
    typeScale: ["compact", "regular", "large"],
    margin: ["narrow", "regular", "wide"] };
  // 色板数值（浅/深，与 core/iOS 同表；paper
  // 无表=现行令牌）。预览认浅色套。
  const PALETTES = Object.freeze({
    sepia: { light: { bg: "#f7f0e3", text: "#3d2f23",
        secondary: "#7a6a58", accent: "#a35d2a",
        border: "#e0d2ba", surface: "#fffaf0" },
      dark: { bg: "#241c14", text: "#efe3d0",
        secondary: "#b8a68c", accent: "#e0a05c",
        border: "#4a3a28", surface: "#32271a" } },
    ink: { light: { bg: "#f4f4f2", text: "#17181a",
        secondary: "#5c5f66", accent: "#24407c",
        border: "#d8d8d2", surface: "#ffffff" },
      dark: { bg: "#101114", text: "#eceef2",
        secondary: "#a7abb6", accent: "#8fb0ff",
        border: "#2c2f36", surface: "#1a1c20" } },
    forest: { light: { bg: "#f2f6ef", text: "#1e2b1f",
        secondary: "#5d6f5e", accent: "#2e7d4f",
        border: "#d3dfcd", surface: "#fbfdf8" },
      dark: { bg: "#121a13", text: "#e4efe2",
        secondary: "#a9bda6", accent: "#7fc98f",
        border: "#2b3a2c", surface: "#1b261c" } },
  });
  const TYPE_FACTOR = { compact: 0.9, regular: 1,
    large: 1.125 };
  const MARGIN_FACTOR = { narrow: 0.6, regular: 1,
    wide: 1.6 };

  // 宽容降级：版本不符/结构坏回 null（无主题），
  // 未知令牌逐字段回缺省，永不拒包不白屏。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return null;
    const out = { ...FALLBACK };
    for (const [k, allowed] of Object.entries(DOMAINS))
      if (allowed.includes(raw[k])) out[k] = raw[k];
    return out;
  }
  // 已装主题插件选项：只收声明 exportTheme 且
  // 结构有效的件；停用件仍列出（回落原因可见）。
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {}).flatMap((rec) => {
      const m = rec && rec.manifest;
      const decl = m && parseDeclaration(m.exportTheme);
      return decl ? [{ id: m.id, name: m.name,
        enabled: rec.enabled !== false,
        declaration: decl,
        iconSymbol: (m.icon && m.icon.symbol) || "",
        iconTint: (m.icon && m.icon.tint) || "" }]
        : [];
    });
  }
  // 生效派生：只认选择键所指且已装、启用、声明
  // 有效的件；仅安装不生效。纯派生不写回，
  // 重新启用自动恢复所选。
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
    const id = effectiveId(loadSelected(storage), options);
    if (!id) return null;
    return { id, declaration: options.find(
      (o) => o.id === id).declaration };
  }
  // 文档预览：色板浅色套 + 字阶/边距倍率直呈
  // （paper 认宿主变量随深浅）；样本为宿主
  // 固定文案、不读笔记。
  function previewHtml(decl, esc, t) {
    const tr = t || ((k) => k);
    const c = (PALETTES[decl.palette] || {}).light;
    const bg = c ? c.bg : "var(--card-bg,#fff)";
    const fg = c ? c.text : "var(--text-main,#1a1a1a)";
    const sub = c ? c.secondary
      : "var(--text-secondary,#626267)";
    const border = c ? c.border
      : "var(--border-color,#ddd)";
    const f = TYPE_FACTOR[decl.typeScale] || 1;
    const pad = Math.round(16
      * (MARGIN_FACTOR[decl.margin] || 1));
    return `<div data-export-theme-preview="${decl.palette}"
        role="img" aria-label="${esc(decl.palette)}"
        style="background:${bg};color:${fg};
        border:.5px solid ${border};border-radius:14px;
        padding:14px ${pad}px">
        <div style="font-size:${Math.round(17 * f)}px;
          font-weight:700;line-height:1.3">${esc(tr(
            "bridge.export_theme_preview_title"))}</div>
        <div style="font-size:${Math.round(13 * f)}px;
          line-height:1.6;margin-top:6px">${esc(tr(
            "bridge.export_theme_preview_body"))}</div>
        <div style="font-size:${Math.round(11 * f)}px;
          color:${sub};margin-top:6px">${esc(tr(
            "bridge.export_theme_preview_foot"))}</div>
      </div>`;
  }

  const api = { SELECTION_KEY, FALLBACK, DOMAINS,
    PALETTES, TYPE_FACTOR, MARGIN_FACTOR,
    parseDeclaration, optionsFromInstalled,
    effectiveId, isFallenBack, loadSelected,
    saveSelected, effective, previewHtml };
  global.MomentExportTheme = api;
  if (typeof module !== "undefined" && module.exports)
    module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
