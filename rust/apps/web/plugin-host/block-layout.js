// ── 编辑器块样式（blockLayout v1，Web）──
// 契约真源 docs/BLOCK-LAYOUT.md：manifest.blockLayout
// 纯数据声明，宿主骨架硬编码；选择存宿主设置、
// 不写笔记数据，无选择/停用/卸载/坏声明回默认。
// 令牌值域/逐型解析/回落派生与 iOS
// MomentBlockLayout.swift、core block_layout.rs、
// conformance 参考解析同表同判同向量。选择归
// 块样式插件详情宿主注入段（panel.js），与卡片
// 样式选择键独立。编辑面令牌类由 Rust
// block_layout_hosts 缓存派生（热路径零解析），
// 本文件认详情/选择面。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS BlockStyleSelection.key
  // 逐字同值。
  const SELECTION_KEY =
    "moment.blockStyle.selectedPluginId.v1";
  const MAX_VARIANTS = 16;
  const BLOCK_TYPES = ["callout", "todo", "quote",
    "codeBlock", "table"];
  const DEFAULT = Object.freeze({
    calloutTone: "soft", todoMarker: "circle",
    quoteEdge: "mark", codeSurface: "subtle",
    tableDensity: "regular",
  });
  const ALLOWED = {
    calloutTone: ["soft", "vivid", "neutral"],
    todoMarker: ["circle", "square", "diamond"],
    quoteEdge: ["mark", "bar", "none"],
    codeSurface: ["subtle", "contrast", "tinted"],
    tableDensity: ["compact", "regular", "roomy"],
  };
  function pick(v, k) {
    return ALLOWED[k].includes(v[k])
      ? v[k] : DEFAULT[k];
  }
  // 宽容降级：版本不符/结构坏回 null（无样式），
  // 未知令牌逐字段回缺省，永不拒包不白屏。
  // 入列严格面与 core block_declaration_valid
  // 同判：variants 1..=16 且逐条为对象。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !Array.isArray(raw.variants)
        || raw.variants.length === 0
        || raw.variants.length > MAX_VARIANTS
        || raw.variants.some((v) => !v
            || typeof v !== "object"
            || Array.isArray(v)))
      return null;
    return { variants: raw.variants.map((v) => {
      const apply = v.apply
        && typeof v.apply === "object"
        ? v.apply : {};
      const out = {};
      for (const k of Object.keys(DEFAULT))
        out[k] = pick(v, k);
      // 未知块型保留原文恒不命中、不得过滤
      // 成空=全型。
      out.blockTypes = Array.isArray(
        apply.blockTypes)
        ? apply.blockTypes.filter(
            (x) => typeof x === "string" && x)
        : [];
      return out;
    }) };
  }
  function resolveVariant(decl, blockType) {
    if (!decl) return DEFAULT;
    return decl.variants.find((v) =>
      !v.blockTypes.length
      || v.blockTypes.includes(blockType))
      || DEFAULT;
  }
  // 原始声明逐型解析（conformance 向量同判面）。
  function resolve(raw, blockType) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !Array.isArray(raw.variants))
      return { ...DEFAULT };
    const hit = raw.variants.slice(0, MAX_VARIANTS)
      .find((v) => {
        if (!v || typeof v !== "object"
            || Array.isArray(v)) return false;
        const bt = v.apply && v.apply.blockTypes;
        return !(Array.isArray(bt) && bt.length
          && !bt.includes(blockType));
      });
    if (!hit) return { ...DEFAULT };
    const out = {};
    for (const k of Object.keys(DEFAULT))
      out[k] = pick(hit, k);
    return out;
  }
  // 五型生效令牌集（逐型独立首命中）。
  function resolveSet(decl) {
    return {
      callout: resolveVariant(decl, "callout"),
      todo: resolveVariant(decl, "todo"),
      quote: resolveVariant(decl, "quote"),
      codeBlock: resolveVariant(decl, "codeBlock"),
      table: resolveVariant(decl, "table"),
    };
  }
  // 逐型令牌类（与 core class_for 同形）；
  // 缺省回空串、默认标记逐字不变。
  function classFor(set, blockType) {
    const t = set && set[blockType];
    if (!t) return "";
    switch (blockType) {
      case "callout":
        return t.calloutTone !== DEFAULT.calloutTone
          ? " bls-callout-" + t.calloutTone : "";
      case "todo":
        return t.todoMarker !== DEFAULT.todoMarker
          ? " bls-todo-" + t.todoMarker : "";
      case "quote":
        return t.quoteEdge !== DEFAULT.quoteEdge
          ? " bls-quote-" + t.quoteEdge : "";
      case "codeBlock":
        return t.codeSurface !== DEFAULT.codeSurface
          ? " bls-code-" + t.codeSurface : "";
      case "table":
        return t.tableDensity !== DEFAULT.tableDensity
          ? " bls-table-" + t.tableDensity : "";
      default: return "";
    }
  }
  // 已装块样式插件选项：只收声明 blockLayout
  // 且结构有效的件；停用件仍列出。
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {})
      .flatMap((rec) => {
        const m = rec && rec.manifest;
        const decl = m
          && parseDeclaration(m.blockLayout);
        return decl ? [{ id: m.id, name: m.name,
          enabled: rec.enabled !== false,
          declaration: decl,
          iconSymbol: (m.icon && m.icon.symbol)
            || "",
          iconTint: (m.icon && m.icon.tint) || "" }]
          : [];
      });
  }
  // 生效派生：只认选择键所指且已装、启用、
  // 声明有效的件；仅安装不生效。纯派生不
  // 写回，重新启用自动恢复所选。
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
  // 五型样本行预览（详情段）：认本件声明
  // 令牌类、editor.css bls- 段同渲染。
  function previewHtml(decl, esc) {
    const set = resolveSet(decl);
    const e = esc || ((s) => String(s));
    return '<div class="bls-preview">'
      + '<div class="callout callout-note'
      + classFor(set, "callout") + '">'
      + '<div class="callout-title">'
      + e("Note") + "</div></div>"
      + '<div class="todo-row'
      + classFor(set, "todo") + '">'
      + '<span class="todo-checkbox on"></span>'
      + '<span class="todo-checkbox"></span>'
      + '<span class="todo-text">Todo</span></div>'
      + '<blockquote class="blk-quote'
      + classFor(set, "quote") + '">'
      + "<div>Quote</div></blockquote>"
      + '<pre class="blk-code'
      + classFor(set, "codeBlock")
      + '">let style = true</pre>'
      + '<div class="md-table-wrap'
      + classFor(set, "table") + '"><table><tr>'
      + "<td>Cell</td><td>Cell</td><td>Cell</td>"
      + "</tr></table></div></div>";
  }
  global.MomentBlockLayout = {
    SELECTION_KEY, BLOCK_TYPES, DEFAULT, ALLOWED,
    parseDeclaration, resolve, resolveVariant,
    resolveSet, classFor, optionsFromInstalled,
    effectiveId, isFallenBack, loadSelected,
    saveSelected, effective, previewHtml,
  };
})(typeof window !== "undefined" ? window : globalThis);
