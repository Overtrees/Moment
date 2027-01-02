// 小组件声明 Web 解释器（widget v1，
// 2027-01-02 用户裁定开放骨架）：manifest
// 纯数据声明小组件型/内容源/版式/字段，
// 宿主通用解释；插件代码不进 appex，内容
// 只读宿主数据源快照（recent/pinned/todo/
// weather）。Web 无系统小组件面，本模块认
// 声明解析/降级/选择键/详情预览数据，与
// iOS BridgePluginWidgetSchema 同口径：
// 未知源/版式丢该型、非法字段逐个丢弃、
// 全型皆坏声明无效，永不拒包不白屏。
// 生效认样式单源机制：仅安装不生效、设为
// 当前才生效、跨插件共享明示当前名；声明
// 不新增权限。
(function (global) {
  "use strict";
  var SELECTION_KEY =
    "moment.widget.selectedPluginId.v1";
  var SOURCES = ["recent", "pinned", "todo",
    "weather"];
  var LAYOUTS = ["list", "hero", "compact"];
  var SIZES = ["small", "medium", "large",
    "accessory"];
  // 字段合法组合按 source（子集序认声明序）：
  // 笔记源认标题/摘要/细节/计数，待办无摘要，
  // 天气认城市标题/温度/状况/高低温/逐时/细节。
  var FIELDS = {
    recent: ["title", "excerpt", "detail",
      "count"],
    pinned: ["title", "excerpt", "detail",
      "count"],
    todo: ["title", "detail", "count"],
    weather: ["title", "temp", "condition",
      "high", "low", "hourly", "detail"] };
  var DEFAULT_FIELDS = {
    recent: ["title", "excerpt", "detail",
      "count"],
    pinned: ["title", "excerpt", "detail",
      "count"],
    todo: ["title", "count"],
    weather: ["title", "temp", "condition",
      "high", "low", "hourly"] };
  function cleanText(v, max) {
    if (typeof v !== "string") return null;
    var s = v.trim();
    if (!s || [...s].length > max) return null;
    for (var i = 0; i < s.length; i++) {
      var c = s.charCodeAt(i);
      if (c < 0x20 || c === 0x7f) return null;
    }
    return s;
  }
  // 单型宽容降级：结构坏/未知源/未知版式回
  // null 丢该型；字段非法逐个丢、去重保序，
  // 丢空回该源缺省字段序；sizes 同式。
  function resolveKind(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw)) return null;
    var id = typeof raw.id === "string"
      && /^[a-z0-9][a-z0-9_-]{0,31}$/.test(raw.id)
      ? raw.id : null;
    var title = cleanText(raw.title, 40);
    if (!id || !title) return null;
    if (SOURCES.indexOf(raw.source) < 0)
      return null;
    var layout = raw.layout === undefined
      ? "list" : raw.layout;
    if (LAYOUTS.indexOf(layout) < 0) return null;
    var icon = typeof raw.icon === "string"
      && /^[a-z0-9.]{1,60}$/.test(raw.icon)
      ? raw.icon : "";
    var description = cleanText(
      raw.description, 120) || "";
    var allowed = FIELDS[raw.source];
    var fields = [];
    if (Array.isArray(raw.fields)) {
      raw.fields.forEach(function (f) {
        if (allowed.indexOf(f) >= 0
            && fields.indexOf(f) < 0)
          fields.push(f);
      });
    }
    if (!fields.length)
      fields = DEFAULT_FIELDS[raw.source].slice();
    var sizes = [];
    if (Array.isArray(raw.sizes)) {
      raw.sizes.forEach(function (s) {
        if (SIZES.indexOf(s) >= 0
            && sizes.indexOf(s) < 0)
          sizes.push(s);
      });
    }
    if (!sizes.length) sizes = SIZES.slice();
    return { id: id, title: title,
      description: description, icon: icon,
      source: raw.source, layout: layout,
      fields: fields, sizes: sizes };
  }
  // 声明有效性：对象+version 1+kinds 非空且
  // 至少一型降级后在位、型 id 去重（重 id
  // 后者丢）；余恒 null 不显详情段。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !Array.isArray(raw.kinds)
        || !raw.kinds.length || raw.kinds.length > 4)
      return null;
    var kinds = [], seen = {};
    raw.kinds.forEach(function (k) {
      var r = resolveKind(k);
      if (r && !seen[r.id]) {
        seen[r.id] = 1; kinds.push(r);
      }
    });
    return kinds.length ? { kinds: kinds } : null;
  }
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {})
      .flatMap(function (rec) {
        var m = rec && rec.manifest;
        var decl = m && parseDeclaration(m.widget);
        return decl ? [{ id: m.id, name: m.name,
          enabled: rec.enabled !== false,
          declaration: decl }] : [];
      });
  }
  function effectiveId(selected, options) {
    if (!selected) return null;
    var hit = (options || []).find(function (o) {
      return o.id === selected;
    });
    return hit && hit.enabled ? hit.id : null;
  }
  function isFallenBack(selected, options) {
    return !!selected
      && effectiveId(selected, options) === null;
  }
  function loadSelected(storage) {
    try {
      var ls = storage || global.localStorage;
      var raw = ls && ls.getItem(SELECTION_KEY);
      return raw || null;
    } catch (_) { return null; }
  }
  function saveSelected(id, storage) {
    try {
      var ls = storage || global.localStorage;
      if (!ls) return;
      if (id) ls.setItem(SELECTION_KEY, id);
      else ls.removeItem(SELECTION_KEY);
    } catch (_) { /* 存储不可用回默认，不抛 */ }
  }
  // 生效声明单点：只认选择键所指已装启用件
  // （仅安装不生效、停用/卸载回落无声明）。
  function effective(plugins, storage) {
    var options = optionsFromInstalled(plugins);
    var id = effectiveId(
      loadSelected(storage), options);
    if (!id) return null;
    return options.find(function (o) {
      return o.id === id;
    });
  }
  global.MomentWidget = {
    SELECTION_KEY: SELECTION_KEY,
    SOURCES: SOURCES, LAYOUTS: LAYOUTS,
    SIZES: SIZES, FIELDS: FIELDS,
    resolveKind: resolveKind,
    parseDeclaration: parseDeclaration,
    optionsFromInstalled: optionsFromInstalled,
    effectiveId: effectiveId,
    isFallenBack: isFallenBack,
    loadSelected: loadSelected,
    saveSelected: saveSelected,
    effective: effective };
})(typeof window !== "undefined" ? window : globalThis);
