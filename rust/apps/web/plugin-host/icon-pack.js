// ── 图标包选择与预览（iconPack v1，Web）──
// 契约真源 docs/ICON-PACK.md：manifest.iconPack
// 纯数据声明按语义槽位替换 SF Symbol+tint 档，
// 宿主渲染、不收 SVG；锁/权限/危险面不设槽位
// 且危险字形禁冒充。选择归图标包插件详情宿主
// 注入段（panel.js），扩展面无独立行/子页。
// 槽位/默认符号/tint 档/回落派生与 iOS
// MomentIconPack.swift 同表同判（[456] 锁双端
// 键字面与槽位表）；主面生效认 Rust icon_pack
// 同口径派生（选择键+已装账），本文件认详情
// 预览与选择写键。字形路径恒宿主自有
// （icons.rs 同路径），插件只给 SF Symbol 名。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS IconPackSelection.key
  // 逐字同值。
  const SELECTION_KEY =
    "moment.iconPack.selectedPluginId.v1";
  // 30 语义槽位 [槽位, 默认 SF Symbol,
  // Web 默认字形]（iOS defaults 同表）。
  const SLOTS = [
    ["search", "magnifyingglass", "search"],
    ["pin", "pin", "pin"],
    ["unpin", "pin.slash", "pin-off"],
    ["edit", "pencil", "edit"],
    ["share", "square.and.arrow.up", "export"],
    ["import", "square.and.arrow.down", "import"],
    ["photo", "photo", "image"],
    ["gallery", "photo.on.rectangle.angled", "gallery"],
    ["camera", "camera", "camera"],
    ["music", "music.note", "music"],
    ["video", "play.rectangle", "video"],
    ["link", "link", "link"],
    ["attach", "paperclip", "attach"],
    ["note", "note.text", "file-text"],
    ["tag", "number", "hashtag"],
    ["calendar", "calendar", "calendar"],
    ["bell", "bell", "bell"],
    ["globe", "globe", "globe"],
    ["palette", "paintpalette", "palette"],
    ["plugin", "puzzlepiece.extension.fill", "puzzle"],
    ["guide", "lightbulb", "bulb"],
    ["backup", "archivebox", "export-zip"],
    ["weather", "cloud.sun", "cloud"],
    ["columns", "rectangle.split.2x1", "columns"],
    ["checklist", "checklist", "todo"],
    ["quote", "quote.opening", "quote"],
    ["table", "tablecells", "table"],
    ["formula", "function", "formula"],
    ["undo", "arrow.uturn.backward", "undo"],
    ["redo", "arrow.uturn.forward", "redo"]];
  const SLOT_NAMES = SLOTS.map((s) => s[0]);
  const TINTS = ["ops", "diag", "create",
    "connector", "neutral"];
  const FORBIDDEN_SYMBOL = ["lock", "trash",
    "exclamationmark", "xmark.octagon",
    "shield", "faceid", "touchid"];
  // SF Symbol 名 -> 宿主字形（未知符号回落
  // 槽位默认字形，tint 仍生效）。
  const SYMBOL_GLYPH = {
    "archivebox": "export-zip",
    "archivebox.fill": "export-zip",
    "arrow.uturn.backward": "undo",
    "arrow.uturn.backward.circle.fill": "undo",
    "arrow.uturn.backward.fill": "undo",
    "arrow.uturn.forward": "redo",
    "arrow.uturn.forward.circle.fill": "redo",
    "arrow.uturn.forward.fill": "redo",
    "bell": "bell",
    "bell.fill": "bell",
    "bolt": "zap",
    "book": "book",
    "calendar": "calendar",
    "calendar.fill": "calendar",
    "camera": "camera",
    "camera.fill": "camera",
    "checklist": "todo",
    "checklist.fill": "todo",
    "checkmark.circle": "check-circle",
    "chevron.left.forwardslash.chevron.right": "code",
    "clock": "clock",
    "cloud.sun": "cloud",
    "cloud.sun.fill": "cloud",
    "doc.on.doc": "copy",
    "doc.text": "file-text",
    "doc.text.magnifyingglass": "search",
    "externaldrive": "export-zip",
    "function": "formula",
    "function.fill": "formula",
    "globe": "globe",
    "globe.fill": "globe",
    "lightbulb": "bulb",
    "lightbulb.fill": "bulb",
    "link": "link",
    "link.circle.fill": "link",
    "link.fill": "link",
    "list.bullet": "list",
    "magnifyingglass": "search",
    "magnifyingglass.circle": "search",
    "magnifyingglass.circle.fill": "search",
    "magnifyingglass.fill": "search",
    "music.note": "music",
    "music.note.fill": "music",
    "music.note.list": "music",
    "note.text": "file-text",
    "note.text.fill": "file-text",
    "number": "hashtag",
    "number.fill": "hashtag",
    "paintpalette": "palette",
    "paintpalette.fill": "palette",
    "paperclip": "attach",
    "paperclip.circle.fill": "attach",
    "paperclip.fill": "attach",
    "paperplane": "navigation",
    "pencil": "edit",
    "pencil.circle.fill": "edit",
    "pencil.fill": "edit",
    "pencil.line": "edit",
    "person.crop.circle": "avatar",
    "photo": "image",
    "photo.fill": "image",
    "photo.on.rectangle.angled": "gallery",
    "photo.on.rectangle.angled.fill": "gallery",
    "photo.stack": "gallery",
    "pin": "pin",
    "pin.fill": "pin",
    "pin.slash": "pin-off",
    "pin.slash.fill": "pin-off",
    "play.circle.fill": "video",
    "play.rectangle": "video",
    "play.rectangle.fill": "video",
    "puzzlepiece.extension": "puzzle",
    "puzzlepiece.extension.fill": "puzzle",
    "puzzlepiece.extension.fill.fill": "puzzle",
    "quote.bubble": "message",
    "quote.opening": "quote",
    "quote.opening.fill": "quote",
    "rectangle.split.2x1": "columns",
    "rectangle.split.2x1.fill": "columns",
    "scissors": "scissors",
    "square.and.arrow.down": "import",
    "square.and.arrow.down.fill": "import",
    "square.and.arrow.up": "export",
    "square.and.arrow.up.fill": "export",
    "sum": "formula",
    "tablecells": "table",
    "tablecells.fill": "table",
    "tag": "hashtag",
    "tag.fill": "hashtag",
    "text.alignleft": "paragraph",
    "text.quote": "quote",
    "waveform.path.ecg": "activity"};
  // 宿主字形路径（icons.rs 同路径对账 [456]）。
  const GLYPHS = {
    "activity": "M22 12h-4l-3 9L9 3l-3 9H2",
    "attach": "M8.2 11.8l4.9-4.9a3 3 0 1 1 4.2 4.2l-6.5 6.5a5 5 0 1 1-7.1-7.1l7.1-7.1",
    "avatar": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5Z|M7.3 17.8a5.2 5.2 0 0 1 9.4 0",
    "bell": "M18 8a6 6 0 1 0-12 0c0 7-3 9-3 9h18s-3-2-3-9|M13.7 21a2 2 0 0 1-3.4 0",
    "book": "M4 19.5A2.5 2.5 0 0 1 6.5 17H20V2H6.5A2.5 2.5 0 0 0 4 4.5z|M4 19.5A2.5 2.5 0 0 0 6.5 22H20v-5",
    "bulb": "M9 18h6|M10 22h4|M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z",
    "calendar": "M5 5h14v15H5z|M5 10h14|M9 3v4|M15 3v4",
    "camera": "M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2Z|M12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z",
    "check-circle": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M9 12l2 2 4-4",
    "clock": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 7v5l3 2",
    "cloud": "M17.5 19a4.5 4.5 0 0 0 .4-8.98 6 6 0 0 0-11.6 1.4A4 4 0 0 0 7 19z",
    "code": "m8 8-4 4 4 4|m16 8 4 4-4 4",
    "columns": "M3 4h18v16H3z|M12 4v16",
    "copy": "M9 9h11v11H9z|M5 15H4V4h11v1",
    "edit": "M17 3a2.828 2.828 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z",
    "export": "M12 15V3m0 0 4 4m-4-4-4 4|M5 17v3h14v-3",
    "export-zip": "M4 9v11h16V9|M3 4h18v5H3z|M10 13h4",
    "file-text": "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z|M14 2v6h6|M16 13H8|M16 17H8|M10 9H8",
    "formula": "M18 5H8l6 7-6 7h10",
    "gallery": "M5 7h15v14H5z|M4 17H3V3h15v2",
    "globe": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M3 12h18|M12 3a15 15 0 0 1 0 18|M12 3a15 15 0 0 0 0 18",
    "hashtag": "M4 9h16|M4 15h16|M10 3l-2 18|M16 3l-2 18",
    "image": "M4 5h16v14H4z|M8 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z|m4 16 5-5 3 3 3-4 5 6",
    "import": "M12 3v12m0 0 4-4m-4 4-4-4|M5 17v3h14v-3",
    "link": "M10 13a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1.7 1.7|M14 11a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1.7-1.7",
    "list": "M9 6h12|M9 12h12|M9 18h12|M4 6h.01|M4 12h.01|M4 18h.01",
    "message": "M21 12a8 8 0 0 1-8 8H4l2-3a8 8 0 1 1 15-5z",
    "music": "M8 19a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M17 17a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M10.5 16V5l9-2v11",
    "navigation": "M22 2 11 13|M22 2l-7 20-4-9-9-4z",
    "palette": "M12 3.5a8.5 8.5 0 1 0 8.5 8.5c0-1.1-.9-2-2-2h-1.6a1.8 1.8 0 0 1-1.8-1.8V6.5A3 3 0 0 0 12 3.5Z",
    "paragraph": "M10 6h10|M4 10h16|M4 14h16|M4 18h8",
    "pin": "M12 17v5|M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z",
    "pin-off": "M12 17v5|M15 9.34V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0-1.35.52|m2 2 20 20|M9 9v1.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V17h11.76",
    "puzzle": "M14 7V4a2 2 0 0 0-4 0v3H7a2 2 0 0 0-2 2v3H2a2 2 0 0 0 0 4h3v3a2 2 0 0 0 2 2h3v-3a2 2 0 0 0 4 0v3h3a2 2 0 0 0 2-2v-3h3a2 2 0 0 0 0-4h-3V9a2 2 0 0 0-2-2z",
    "quote": "M6 17h5v-6H7v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6zm8 0h5v-6h-4v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6z",
    "redo": "M23 4v6h-6|M20.49 15a9 9 0 1 1-2.12-9.36L23 10",
    "scissors": "M6 6a3 3 0 1 0 0.01 0z|M6 18a3 3 0 1 0 0.01 0z|M8.5 7.5 20 19|M8.5 16.5 20 5",
    "search": "M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16Z|M21 21l-4.35-4.35",
    "table": "M4 4h16v16H4z|M4 9h16|M4 15h16|M12 4v16",
    "todo": "M5 5h14v14H5z|m8 12 3 3 5-6",
    "undo": "M1 4v6h6|M3.51 15a9 9 0 1 0 2.13-9.36L1 10",
    "video": "M14 5H3a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2Z|M23 7l-7 5 7 5Z",
    "zap": "M13 2 4 14h6l-1 8 9-12h-6z"};
  const TINT_VAR = {
    ops: "var(--color-accent-fg)",
    diag: "var(--icon-diag)",
    create: "var(--icon-create)",
    connector: "var(--icon-connect)",
    neutral: "var(--text-secondary)",
  };
  function symbolOk(s) {
    return typeof s === "string" && s.length <= 64
      && /^[a-z][a-z0-9]*(\.[a-z0-9]+)*$/.test(s)
      && !FORBIDDEN_SYMBOL.some(
        (f) => s === f || s.startsWith(f + "."));
  }
  // 宽容降级：版本不符/结构坏回 null（默认
  // 图标），未知/禁替换槽逐槽丢弃、危险字形
  // 丢弃、坏 tint 回不改色，永不拒包不白屏。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !raw.slots || typeof raw.slots !== "object"
        || Array.isArray(raw.slots)) return null;
    const slots = {};
    for (const [k, v] of Object.entries(raw.slots)) {
      if (!SLOT_NAMES.includes(k) || !v
          || typeof v !== "object"
          || Array.isArray(v)
          || !symbolOk(v.symbol)) continue;
      slots[k] = { symbol: v.symbol,
        tint: TINTS.includes(v.tint)
          ? v.tint : null };
    }
    return Object.keys(slots).length
      ? { slots } : null;
  }
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {}).flatMap(
      (rec) => {
        const m = rec && rec.manifest;
        const decl = m && parseDeclaration(m.iconPack);
        return decl ? [{ id: m.id, name: m.name,
          enabled: rec.enabled !== false,
          declaration: decl }] : [];
      });
  }
  // 生效派生：选择为空/卸载/停用恒回 null
  // （默认图标）；纯派生不写回，重新启用
  // 自动恢复所选。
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
  // 槽位字形解析：声明符号认宿主映射，未知
  // 回落槽位默认字形；tint 档认令牌变量。
  function slotGlyph(decl, slot) {
    const row = SLOTS.find((s) => s[0] === slot);
    if (!row) return null;
    const declared = decl && decl.slots[slot];
    const glyph = declared
      ? (SYMBOL_GLYPH[declared.symbol] || row[2])
      : row[2];
    return { glyph,
      tint: declared ? declared.tint : null,
      symbol: declared ? declared.symbol : row[1] };
  }
  function glyphSvg(glyph, tint, size) {
    const d = GLYPHS[glyph] || "";
    const paths = d.split("|").map((seg) =>
      `<path d="${seg}"/>`).join("");
    const color = tint && TINT_VAR[tint]
      ? TINT_VAR[tint] : "var(--text-secondary)";
    return `<svg viewBox="0 0 24 24" width="${size}"`
      + ` height="${size}" fill="none"`
      + ` stroke="${color}" stroke-width="2"`
      + ` stroke-linecap="round"`
      + ` stroke-linejoin="round"`
      + ` aria-hidden="true">${paths}</svg>`;
  }
  // 30 槽预览网格（详情段）：声明符号+tint
  // 档宿主渲染，未声明槽默认字形次级色，
  // 槽名小字明示语义。
  function previewHtml(decl, esc) {
    const cells = SLOTS.map(([slot]) => {
      const r = slotGlyph(decl, slot);
      return `<div style="display:flex;`
        + `flex-direction:column;align-items:center;`
        + `gap:4px;padding:6px 2px;border-radius:12px;`
        + `background:color-mix(in srgb,`
        + `var(--card-bg) 50%,transparent)">`
        + glyphSvg(r.glyph, r.tint, 22)
        + `<span style="font-size:10px;`
        + `color:var(--text-secondary);`
        + `max-width:100%;overflow:hidden;`
        + `text-overflow:ellipsis;`
        + `white-space:nowrap">${esc(slot)}</span>`
        + `</div>`;
    }).join("");
    return `<div data-icon-pack-preview`
      + ` style="display:grid;gap:8px;`
      + `grid-template-columns:repeat(auto-fill,`
      + `minmax(64px,1fr))">${cells}</div>`;
  }
  const api = { SELECTION_KEY, SLOTS, SLOT_NAMES,
    TINTS, SYMBOL_GLYPH, GLYPHS, TINT_VAR,
    symbolOk, parseDeclaration,
    optionsFromInstalled, effectiveId,
    isFallenBack, loadSelected, saveSelected,
    effective, slotGlyph, glyphSvg, previewHtml };
  global.MomentIconPack = api;
  if (typeof module !== "undefined" && module.exports)
    module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
