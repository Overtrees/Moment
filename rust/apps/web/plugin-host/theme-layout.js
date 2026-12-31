// 主题令牌包 Web 解释器（themeLayout v1，
// docs/THEME-LAYOUT.md）：解析单点与 core
// theme_layout.rs / iOS ThemeLayoutSchema
// 同口径（version 只认 1、未知令牌逐字段降级
// 缺省四档、裸色值不认）。选择键宿主存、仅
// 安装不生效、停用/卸载纯派生回落缺省；生效
// 面认根属性 data-theme-layout（非缺省组合
// 才挂、缺省摘属性逐像素不变），tokens.css
// 认属性覆写宿主预置色板。安全面不触。
(function (global) {
  "use strict";
  // 选择键单源：与 iOS ThemeLayoutSelection.key
  // 逐字同值。镜像键只由宿主 refresh 写（首帧
  // 预置防闪），选择键仍为真源。
  var SELECTION_KEY =
    "moment.themeLayout.selectedPluginId.v1";
  var MIRROR_KEY =
    "moment.themeLayout.effectiveAttr.v1";
  var DEFAULT = Object.freeze({
    accent: "classicBlue",
    rootBackground: "mistBlue",
    glass: "standard", iconPalette: "classic" });
  var ALLOWED = {
    accent: ["classicBlue", "warmAmber",
      "inkGreen", "deepViolet"],
    rootBackground: ["mistBlue", "warmPaper",
      "inkMist", "deepSpace"],
    glass: ["clear", "standard", "frosted"],
    iconPalette: ["classic", "warm",
      "inkGreen", "deepSpace"] };
  function kebab(s) {
    return s.replace(/[A-Z]/g, function (c) {
      return "-" + c.toLowerCase();
    });
  }
  // 宽容降级：非对象/坏版本整表缺省，未知
  // 令牌逐字段回缺省，永不拒包不白屏。
  function resolve(raw) {
    var out = Object.assign({}, DEFAULT);
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return out;
    Object.keys(ALLOWED).forEach(function (k) {
      if (ALLOWED[k].indexOf(raw[k]) >= 0)
        out[k] = raw[k];
    });
    return out;
  }
  // 声明有效性（详情段呈现/生效派生认此）：
  // 对象+version 1 才算声明在位；令牌未知
  // 仍有效（逐字段降级），同 cardLayout。
  function parseDeclaration(raw) {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return null;
    return resolve(raw);
  }
  function isDefault(t) {
    return Object.keys(DEFAULT).every(function (k) {
      return t[k] === DEFAULT[k];
    });
  }
  // 根属性值与 core attr_value 同形；全缺省
  // 空串（摘属性、逐像素不变）。
  function attrValue(t) {
    if (isDefault(t)) return "";
    // 字段前缀防跨字段撞词（inkGreen/
    // deepSpace 同名跨档），与 core 同形。
    return ["accent-" + kebab(t.accent),
      "root-" + kebab(t.rootBackground),
      "glass-" + t.glass,
      "palette-" + kebab(t.iconPalette)].join(" ");
  }
  function optionsFromInstalled(plugins) {
    return Object.values(plugins || {}).flatMap(function (rec) {
      var m = rec && rec.manifest;
      var decl = m && parseDeclaration(m.themeLayout);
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
  // 生效令牌单点：只认选择键所指已装启用件，
  // 余恒缺省四档（仅安装不生效）。
  function effective(plugins, storage) {
    var options = optionsFromInstalled(plugins);
    var id = effectiveId(
      loadSelected(storage), options);
    if (!id) return Object.assign({}, DEFAULT);
    return options.find(function (o) {
      return o.id === id;
    }).declaration;
  }
  // 根色深浅对（与 tokens.css --primary-bg
  // 四档逐值同源，verify §180 对账）：浏览器
  // 铬面 theme-color 认同一对，主题切换后顶/
  // 底栏不残留缺省雾蓝实心栏。
  var ROOT_BG = {
    mistBlue: ["#DAE3F0", "#000000"],
    warmPaper: ["#f3ead9", "#171310"],
    inkMist: ["#dce8df", "#0b1512"],
    deepSpace: ["#dde1f2", "#070812"] };
  function syncThemeColor(tokens, doc) {
    var head = doc && doc.head;
    if (!head || !doc.createElement) return;
    var pair = ROOT_BG[tokens.rootBackground]
      || ROOT_BG.mistBlue;
    // 强制深浅档双 meta 同值（同 Rust
    // distribute_theme_color 口径）。
    var forced = doc.documentElement
      && doc.documentElement.getAttribute(
        "data-theme");
    if (forced === "light") pair = [pair[0], pair[0]];
    if (forced === "dark") pair = [pair[1], pair[1]];
    [["(prefers-color-scheme: light)", pair[0]],
     ["(prefers-color-scheme: dark)", pair[1]]
    ].forEach(function (entry) {
      var meta = head.querySelector(
        'meta[name="theme-color"][media="'
        + entry[0] + '"]');
      if (!meta) {
        meta = doc.createElement("meta");
        meta.setAttribute("name", "theme-color");
        meta.setAttribute("media", entry[0]);
        head.appendChild(meta);
      }
      meta.setAttribute("content", entry[1]);
    });
  }
  // 应用到根属性 + 写首帧镜像；缺省摘属性
  // 并清镜像（回落逐像素不变）。
  function applyTokens(tokens, doc, storage) {
    var attr = attrValue(tokens);
    var el = doc && doc.documentElement;
    if (el) {
      if (attr) el.setAttribute(
        "data-theme-layout", attr);
      else el.removeAttribute("data-theme-layout");
    }
    syncThemeColor(tokens, doc);
    try {
      var ls = storage || global.localStorage;
      if (ls) {
        if (attr) ls.setItem(MIRROR_KEY, attr);
        else ls.removeItem(MIRROR_KEY);
      }
    } catch (_) { /* 镜像写失败不挡生效 */ }
    return attr;
  }
  // 宿主 refresh 单点：已装表/启停/选择任一
  // 变更后调用，重派生生效令牌并应用。
  function refresh(plugins, doc, storage) {
    return applyTokens(
      effective(plugins, storage),
      doc || global.document, storage);
  }
  global.MomentThemeLayout = {
    SELECTION_KEY: SELECTION_KEY,
    MIRROR_KEY: MIRROR_KEY,
    DEFAULT: DEFAULT, ALLOWED: ALLOWED,
    resolve: resolve,
    parseDeclaration: parseDeclaration,
    isDefault: isDefault, attrValue: attrValue,
    optionsFromInstalled: optionsFromInstalled,
    effectiveId: effectiveId,
    isFallenBack: isFallenBack,
    loadSelected: loadSelected,
    saveSelected: saveSelected,
    effective: effective,
    applyTokens: applyTokens, refresh: refresh };
})(typeof window !== "undefined" ? window : globalThis);
