// Moment 扩展插件作者签名工具（阶段四）。
// 用法：
//   node sign-plugin.mjs keygen
//     生成 Ed25519 密钥对（私钥只打印一次，
//     自行保管，切勿提交仓库）。
//   MOMENT_PLUGIN_PRIVATE_KEY=<私钥b64> \
//     node sign-plugin.mjs sign <plugin.mplugin>
//   node sign-plugin.mjs sign <plugin.mplugin> \
//     --key-file <私钥文件>
//   node sign-plugin.mjs sign <plugin.mplugin> \
//     --key-stdin   （私钥 b64 经 stdin 传入）
//     私钥不经 argv（一期契约：argv 可见于
//     进程表与 shell 历史）；读入带 manifest
//     头的插件源（publicKey/signature 可为
//     空），填入公钥与签名后原地写回。
//   node sign-plugin.mjs validate <plugin.mplugin>
//     只查声明值域（config/configLayout/命令位/
//     触发/AI），
//     不验签不改文件（三期作者工具链面）。
//   node sign-plugin.mjs verify <plugin.mplugin>
//     按宿主同口径验签（载荷定义见
//     MomentBridgePlugin.swift 文件头）。
// 单签名全载荷（2026-12-28 用户裁定退役双
// 签名兼容）：signature 认含 cfgL 段的全载荷，
// 骨架前旧宿主不再兼容（等新包再更新带
// layout 的插件）；manifest 不再带第二签名
// 字段。sign/verify/publish 通用此机制。
import { generateKeyPairSync, createPrivateKey,
  createPublicKey, createHash, sign, verify }
  from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
// net 声明校验/规范段认契约单源（NET.md
// §2），作者工具不另抄判定防三端漂移；
// 签名段序 ui/net/share/cfg/cfgL/cardL/themeL/noteL/expT/iconP/blockL/live/prev/wid/att/p3/icon/net2。
import { validateNetDeclaration,
  canonicalNetSegment }
  from "../contract/net-contract.mjs";

const HEADER = "/* moment-plugin";

function parse(source) {
  if (!source.startsWith(HEADER)) {
    throw new Error("manifest header missing");
  }
  const close = source.indexOf("*/");
  if (close < 0) throw new Error("manifest not closed");
  const header = source.slice(HEADER.length, close);
  const json = header.slice(
    header.indexOf("{"), header.lastIndexOf("}") + 1);
  return {
    manifest: JSON.parse(json),
    body: source.slice(close + 2),
  };
}

// config 声明校验与规范形（二期契约段）：
// 与 Web host.js / iOS 同式，不合规拒签/拒验
// （宿主回 invalid_params /
// "plugin config declaration invalid"）。
// 规范形按 key 排序，每行 key|type|label|
// required(1/0)|options 以 \u001f 连接或 -|
// default 在位回 =规范值、缺省回 -（防 text
// default "-" 与缺省撞形），行以 \n 连接；default
// 字符串原文、布尔 true/false、number 最短
// 十进制（String(n)）。规范形以 |、\u001f、
// \n 分隔，故 label/options 与 text/select
// 的 default 字符串值一律禁含 | 与控制字符
// （<0x20、0x7f），防不同 schema 撞同一
// 规范形；三端同式同回码。schema 哈希 =
// sha256(规范形 UTF-8) 小写 hex，载荷 cfg 段
// 在 share 后、att/p3/icon/net2 前（段序
// ui/net/share/cfg/cfgL/cardL/themeL/noteL/expT/iconP/blockL/live/prev/wid/att/p3/icon/net2）；
// 缺省载荷逐字节不变。
// 可选 min/max/placeholder（2026-12-28 天气
// 根治，与 iOS/Web 同形）：min/max 仅
// number、有限且 min≤max，default 在位须落
// 范围内；placeholder 仅 text/number/
// secret、≤80 字且禁分隔符。规范形只在字段
// 带新键任一时行尾追加
// |min=<n或->|max=<n或->|ph=<text或-> 三段
// 齐追加，存量包规范形逐字节不变、签名不
// 破。天气宿主托管 secret 键 qweatherKey/
// caiyunKey 为 key 形态唯一例外（仅 secret
// 型，与双端宿主同口径），余 key 恒
// ^[a-z][a-z0-9_]{0,63}$。
const CONFIG_TYPES = ["text", "secret", "number",
  "boolean", "select"];
const CONFIG_KEYS = ["key", "type", "label",
  "required", "options", "default",
  "min", "max", "placeholder"];
const hasControl = (s) => [...s].some((c) => {
  const v = c.codePointAt(0);
  return v < 0x20 || v === 0x7f;
});
const hasCanonicalSeparator = (s) =>
  hasControl(s) || s.includes("|");
function validateConfig(raw) {
  const bad = () => {
    throw new Error(
      "plugin config declaration invalid");
  };
  if (raw === undefined) return [];
  if (!Array.isArray(raw) || raw.length > 32) bad();
  const seen = new Set();
  return raw.map((item) => {
    if (!item || typeof item !== "object"
        || Array.isArray(item)) bad();
    for (const k of Object.keys(item))
      if (!CONFIG_KEYS.includes(k)) bad();
    const { key, type, label } = item;
    if (typeof key !== "string"
        || (!/^[a-z][a-z0-9_]{0,63}$/.test(key)
          && !((key === "qweatherKey"
              || key === "caiyunKey")
            && type === "secret"))
        || seen.has(key)) bad();
    seen.add(key);
    if (!CONFIG_TYPES.includes(type)) bad();
    if (typeof label !== "string" || !label
        || [...label].length > 80
        || hasCanonicalSeparator(label)) bad();
    if (item.required !== undefined
        && typeof item.required !== "boolean") bad();
    const out = { key, type, label,
      required: item.required === true };
    if (type === "select") {
      const options = item.options;
      if (!Array.isArray(options)
          || options.length < 2
          || options.length > 32) bad();
      const optSeen = new Set();
      for (const v of options) {
        if (typeof v !== "string" || !v
            || [...v].length > 80
            || hasCanonicalSeparator(v)
            || optSeen.has(v)) bad();
        optSeen.add(v);
      }
      out.options = [...options];
    } else if (item.options !== undefined) bad();
    if (item.default !== undefined) {
      const d = item.default;
      if (type === "secret") bad();
      else if (type === "text"
          && (typeof d !== "string"
            || hasCanonicalSeparator(d))) bad();
      else if (type === "select"
          && (typeof d !== "string"
            || hasCanonicalSeparator(d)
            || !out.options.includes(d))) bad();
      else if (type === "number"
          && (typeof d !== "number"
            || !Number.isFinite(d))) bad();
      else if (type === "boolean"
          && typeof d !== "boolean") bad();
      out.default = d;
    }
    for (const bound of ["min", "max"]) {
      if (item[bound] === undefined) continue;
      if (type !== "number"
          || typeof item[bound] !== "number"
          || !Number.isFinite(item[bound]))
        bad();
      out[bound] = item[bound];
    }
    if (out.min !== undefined
        && out.max !== undefined
        && out.min > out.max) bad();
    if (item.placeholder !== undefined) {
      if ((type !== "text" && type !== "number"
            && type !== "secret")
          || typeof item.placeholder !== "string"
          || !item.placeholder
          || [...item.placeholder].length > 80
          || hasCanonicalSeparator(
            item.placeholder)) bad();
      out.placeholder = item.placeholder;
    }
    if (out.default !== undefined
        && (out.min !== undefined
          || out.max !== undefined)) {
      const n = type === "number"
        ? out.default
        : Number(String(out.default).trim());
      if (!Number.isFinite(n)
          || (out.min !== undefined
            && n < out.min)
          || (out.max !== undefined
            && n > out.max)) bad();
    }
    return out;
  });
}
function configCanonical(config) {
  return [...config]
    .sort((a, b) => (a.key < b.key ? -1 : 1))
    .map((f) => [f.key, f.type, f.label,
      f.required ? "1" : "0",
      f.type === "select"
        ? f.options.join("\u001f") : "-",
      f.default === undefined ? "-"
        : "=" + String(f.default),
      ...(f.min === undefined
          && f.max === undefined
          && f.placeholder === undefined
        ? [] : [
          "min=" + (f.min === undefined
            ? "-" : String(f.min)),
          "max=" + (f.max === undefined
            ? "-" : String(f.max)),
          "ph=" + (f.placeholder === undefined
            ? "-" : f.placeholder)]),
    ].join("|")).join("\n");
}

// ── configLayout 配置骨架（声明式布局）──
// manifest 可选 configLayout:{version:1,
// sections:[{id,title?,titleI18n?,collapsed?,
// rows:[{row:"field",field,control?,
// visibleWhen?}|{row:"pair",fields:[a,b],
// visibleWhen?}|{row:"action",action,style?,
// visibleWhen?}|{row:"note",text?,textI18n?,
// visibleWhen?}|{row:"divider"}]}]}，
// visibleWhen:{field,equals|notEquals|
// truthy:true} 纯数据谓词。布局只排结构与
// 顺序，视觉认宿主令牌，插件不带样式值。
// 分工：工具严、宿主宽——本段为签名/
// validate/conformance 严格面，未知键/行/
// 控件/动作、超限、坏引用一律拒签拒验，
// 商店审核面据此静态收口；宿主渲染面宽容
// 降级（未知 version/row/control/action
// 跳行或回默认控件、整表不可解析回字段序
// 单组、未排字段自动追加末组，永不白屏），
// 宿主宽容不反推工具放行。签名绑定：cfg
// 段后追加 \ncfgL:<sha256(规范 JSON)>，
// 规范 JSON = 递归键排序（UTF-16 码元序）、
// 数组保序、JSON.stringify 式无空格转义，
// UTF-8 哈希小写 hex；缺省不占位，存量
// 载荷逐字节不变。规范化先行：collapsed
// 仅 true 入形（false 与缺省同形），余键
// 原样保序入形（键序由规范 JSON 收口）。
// secret 红线：控件仅 secretBox 或缺省
// （不可降级明文），visibleWhen 不得以
// secret 字段为谓词（防侧信道探值）。
const LAYOUT_LOCALES = ["zh-CN", "zh-TW",
  "en-US", "ja-JP", "ko-KR"];
const LAYOUT_CONTROLS = {
  text: ["input", "textarea"],
  number: ["input", "stepper", "slider"],
  select: ["segmented", "menu"],
  boolean: ["switch"],
  secret: ["secretBox"],
};
const LAYOUT_ACTIONS = ["useCurrentLocation",
  "pickNote", "pickDate"];
const layoutObject = (v) => !!v
  && typeof v === "object" && !Array.isArray(v);
const layoutKeysOnly = (v, allowed) =>
  Object.keys(v).every((k) => allowed.includes(k));
// 文本限长（码点计）禁控制字符与孤代理
// （孤代理在各端 JSON 转义口径不一，防
// 规范 JSON 跨端漂移）；竖线不禁（规范形
// 为 JSON 自带引号转义，无撞形面）。
const layoutText = (s, max) => typeof s === "string"
  && !!s && [...s].length <= max && !hasControl(s)
  && !/[\uD800-\uDBFF](?![\uDC00-\uDFFF])/.test(s)
  && !/(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/.test(s);
function validateConfigLayout(manifest) {
  const bad = () => {
    throw new Error(
      "plugin config layout declaration invalid");
  };
  const raw = (manifest || {}).configLayout;
  if (raw === undefined) return null;
  const fields = new Map(validateConfig(
    (manifest || {}).config).map((f) => [f.key, f]));
  const i18n = (v, max) => {
    if (!layoutObject(v)
        || !layoutKeysOnly(v, LAYOUT_LOCALES)
        || !Object.keys(v).length) bad();
    const out = {};
    for (const k of Object.keys(v)) {
      if (!layoutText(v[k], max)) bad();
      out[k] = v[k];
    }
    return out;
  };
  const visibleWhen = (v) => {
    if (v === undefined) return undefined;
    if (!layoutObject(v)
        || !layoutKeysOnly(v,
          ["field", "equals", "notEquals",
            "truthy"])) bad();
    const preds = ["equals", "notEquals", "truthy"]
      .filter((k) => v[k] !== undefined);
    const target = fields.get(v.field);
    if (preds.length !== 1 || !target
        || target.type === "secret") bad();
    const pred = preds[0];
    if (pred === "truthy") {
      if (v.truthy !== true) bad();
    } else {
      const want = v[pred];
      // 谓词值须与字段类型同型（select 认
      // 字符串面，不强绑 options：选项改名
      // 时旧谓词恒假由宿主降级，工具不拒；
      // text 空串谓词合法，不套非空限）。
      if (target.type === "boolean"
          ? typeof want !== "boolean"
          : target.type === "number"
            ? typeof want !== "number"
              || !Number.isFinite(want)
            : typeof want !== "string"
              || [...want].length > 80
              || hasControl(want)
              || (want && !layoutText(want, 80)))
        bad();
    }
    return { field: v.field, [pred]: v[pred] };
  };
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw, ["version", "sections"])
      || raw.version !== 1
      || !Array.isArray(raw.sections)
      || raw.sections.length < 1
      || raw.sections.length > 8) bad();
  const sectionIds = new Set();
  const placed = new Set();
  let rowTotal = 0;
  const place = (key) => {
    const f = fields.get(key);
    if (!f || placed.has(key)) bad();
    placed.add(key);
    return f;
  };
  const sections = raw.sections.map((section) => {
    if (!layoutObject(section)
        || !layoutKeysOnly(section,
          ["id", "title", "titleI18n",
            "collapsed", "rows"])
        || typeof section.id !== "string"
        || !/^[a-z][a-z0-9_-]{0,31}$/
            .test(section.id)
        || sectionIds.has(section.id)
        || (section.title !== undefined
            && !layoutText(section.title, 60))
        || (section.collapsed !== undefined
            && typeof section.collapsed
              !== "boolean")
        || !Array.isArray(section.rows)
        || section.rows.length < 1) bad();
    sectionIds.add(section.id);
    rowTotal += section.rows.length;
    if (rowTotal > 40) bad();
    const out = { id: section.id };
    if (section.title !== undefined)
      out.title = section.title;
    if (section.titleI18n !== undefined)
      out.titleI18n = i18n(section.titleI18n, 60);
    if (section.collapsed === true)
      out.collapsed = true;
    out.rows = section.rows.map((row) => {
      if (!layoutObject(row)) bad();
      const vw = () => visibleWhen(row.visibleWhen);
      const withVw = (o) => {
        const v = vw();
        if (v !== undefined) o.visibleWhen = v;
        return o;
      };
      if (row.row === "field") {
        if (!layoutKeysOnly(row,
            ["row", "field", "control",
              "visibleWhen"])) bad();
        const f = place(row.field);
        if (row.control !== undefined
            && (!LAYOUT_CONTROLS[f.type]
                .includes(row.control)
              || (row.control === "segmented"
                && f.options.length > 3))) bad();
        return withVw({ row: "field",
          field: row.field,
          ...(row.control !== undefined
            ? { control: row.control } : {}) });
      }
      if (row.row === "pair") {
        if (!layoutKeysOnly(row,
            ["row", "fields", "visibleWhen"])
            || !Array.isArray(row.fields)
            || row.fields.length !== 2) bad();
        row.fields.forEach(place);
        return withVw({ row: "pair",
          fields: [...row.fields] });
      }
      if (row.row === "action") {
        if (!layoutKeysOnly(row,
            ["row", "action", "style",
              "visibleWhen"])
            || !LAYOUT_ACTIONS.includes(row.action)
            || (row.style !== undefined
              && !["capsule", "plain"]
                  .includes(row.style))) bad();
        return withVw({ row: "action",
          action: row.action,
          ...(row.style !== undefined
            ? { style: row.style } : {}) });
      }
      if (row.row === "note") {
        if (!layoutKeysOnly(row,
            ["row", "text", "textI18n",
              "visibleWhen"])
            || (row.text === undefined
              && row.textI18n === undefined)
            || (row.text !== undefined
              && !layoutText(row.text, 200)))
          bad();
        return withVw({ row: "note",
          ...(row.text !== undefined
            ? { text: row.text } : {}),
          ...(row.textI18n !== undefined
            ? { textI18n: i18n(row.textI18n, 200) }
            : {}) });
      }
      if (row.row === "divider") {
        if (!layoutKeysOnly(row, ["row"])) bad();
        return { row: "divider" };
      }
      return bad();
    });
    return out;
  });
  return { version: 1, sections };
}
// 规范 JSON：递归键排序、数组保序、
// JSON.stringify 式无空格（字符串/数字
// 转义认 JS 语义，宿主同式复刻）。
function layoutCanonical(value) {
  if (value === null
      || typeof value !== "object")
    return JSON.stringify(value);
  if (Array.isArray(value))
    return "[" + value.map(layoutCanonical)
      .join(",") + "]";
  return "{" + Object.keys(value).sort()
    .map((k) => JSON.stringify(k) + ":"
      + layoutCanonical(value[k])).join(",")
    + "}";
}

// ── cardLayout 卡片样式（docs/CARD-LAYOUT.md）──
// 工具严：未知键/令牌、超限 variants>16 拒；
// 宿主宽：逐字段降级默认骨架（口径不变，
// 未知令牌/字段宿主忽略降级、永不拒包）。
// cardL 段紧随 cfgL，认规范 JSON 全量哈希
// （含 version/variants/preview 全字段，v2
// 新词自动入绑，签名段无需改）。
// v2（2026-12-31）：version 认 1|2；v2 变体
// 增 badgeStyle/badgePosition/
// coverSize/titleLines（数字 1|2|3）/
// subtitlePosition/spacing 六词，严格值域；
// disc 已退役（2026-12-31 来源项已体现、
// 封面不叠图标）：新声明携 disc 按未知
// 字段拒，存量包宿主忽略不拒包。
// v1 声明带 v2 词按未知字段拒（版本门，
// 宿主侧同门忽略不生效）。
const CARD_TOKENS = {
  layout: ["top", "row", "compact", "overlay"],
  coverRatio: ["2.4", "16:9", "1:1"],
  source: ["tail", "badge", "hidden"],
  radius: ["s", "m", "l"],
  density: ["compact", "regular", "roomy"],
  tone: ["neutral", "platform", "dark"],
};
const CARD_TOKENS_V2 = {
  badgeStyle: ["full", "compact", "textOnly",
    "hidden"],
  badgePosition: ["coverTopLeading",
    "coverBottomLeading", "tail"],
  coverSize: ["s", "m", "l"],
  subtitlePosition: ["belowTitle", "aboveTitle",
    "hidden"],
  spacing: ["compact", "regular", "roomy"],
};
function validateCardLayout(manifest) {
  const bad = () => { throw new Error(
    "plugin card layout declaration invalid"); };
  const raw = (manifest || {}).cardLayout;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", "variants", "preview"])
      || (raw.version !== 1 && raw.version !== 2)
      || !Array.isArray(raw.variants)
      || raw.variants.length < 1
      || raw.variants.length > 16) bad();
  const tokens = raw.version === 2
    ? { ...CARD_TOKENS, ...CARD_TOKENS_V2 }
    : CARD_TOKENS;
  for (const v of raw.variants) {
    if (!layoutObject(v) || !layoutKeysOnly(v,
        ["apply", ...Object.keys(tokens),
          ...(raw.version === 2
            ? ["titleLines"] : [])])) bad();
    for (const [k, allowed] of Object.entries(tokens))
      if (v[k] !== undefined && !allowed.includes(v[k])) bad();
    if (v.titleLines !== undefined
        && ![1, 2, 3].includes(v.titleLines)) bad();
    if (v.apply !== undefined) {
      if (!layoutObject(v.apply) || !layoutKeysOnly(
          v.apply, ["cardTypes", "hosts"])) bad();
      const ct = v.apply.cardTypes;
      if (ct !== undefined && (!Array.isArray(ct)
          || ct.some((x) => !["musicCard", "link-card"]
              .includes(x)))) bad();
      const hs = v.apply.hosts;
      if (hs !== undefined && (!Array.isArray(hs)
          || hs.length > 32 || hs.some((x) =>
              typeof x !== "string"
              || !/^[a-z0-9.-]+$/.test(x)))) bad();
    }
  }
  // preview 子声明严格面（宿主宽容降级、工具
  // 严，界与宿主 parsePreview 同值）：version 1、
  // samples 1..4，逐样本键集/cardType/文本界/
  // cover 值域；cardL 哈希认含 preview 全量。
  if (raw.preview !== undefined) {
    const p = raw.preview;
    const textOk = (v, max, req) =>
      v === undefined ? !req
        : typeof v === "string" && v.length <= max
          && (!req || v.length > 0)
          && !/[\u0000-\u001f\u007f]/.test(v);
    if (!layoutObject(p)
        || !layoutKeysOnly(p, ["version", "samples"])
        || p.version !== 1
        || !Array.isArray(p.samples)
        || p.samples.length < 1
        || p.samples.length > 4) bad();
    for (const s of p.samples) {
      if (!layoutObject(s)
          || !layoutKeysOnly(s, ["cardType", "host",
            "title", "subtitle", "source", "cover"])
          || !["musicCard", "link-card"]
            .includes(s.cardType)
          || !textOk(s.title, 80, true)
          || !textOk(s.host, 100, false)
          || !textOk(s.subtitle, 80, false)
          || !textOk(s.source, 40, false)
          || (s.cover !== undefined
            && !["photo", "gradient", "solid", "none"]
              .includes(s.cover))) bad();
    }
  }
  return raw;
}

// ── themeLayout 主题令牌包（docs/THEME-LAYOUT.md）──
// 工具严：version 只认 1、字段集只认四词+version、
// 四词只认宿主预置色板枚举（裸色值/未知令牌拒）；
// 宿主宽：逐字段降级缺省四档、永不拒包。
// themeL 段认签名全序（见文件头段序），规范 JSON 全量哈希。
const THEME_TOKENS = {
  accent: ["classicBlue", "warmAmber",
    "inkGreen", "deepViolet"],
  rootBackground: ["mistBlue", "warmPaper",
    "inkMist", "deepSpace"],
  glass: ["clear", "standard", "frosted"],
  iconPalette: ["classic", "warm",
    "inkGreen", "deepSpace"],
};
function validateThemeLayout(manifest) {
  const bad = () => { throw new Error(
    "plugin theme layout declaration invalid"); };
  const raw = (manifest || {}).themeLayout;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", "live",
          ...Object.keys(THEME_TOKENS)])
      || raw.version !== 1) bad();
  for (const [k, allowed] of Object.entries(THEME_TOKENS))
    if (raw[k] !== undefined
        && !allowed.includes(raw[k])) bad();
  // 岛面样式段（themeLayout.live）：嵌段随
  // themeL 全量哈希绑定；工具严认四词枚举。
  if (raw.live !== undefined) {
    const LIVE_TOKENS = {
      tint: ["category", "accent", "mono"],
      background: ["tinted", "plain", "deep"],
      glyph: ["filled", "outline"],
      weight: ["bold", "regular"],
      progress: ["ring", "bar", "dots"],
      textSize: ["compact", "standard", "large"],
      finish: ["check", "pulse", "still"],
    };
    if (!layoutObject(raw.live)
        || !layoutKeysOnly(raw.live,
          Object.keys(LIVE_TOKENS))) bad();
    for (const [k, allowed]
        of Object.entries(LIVE_TOKENS))
      if (raw.live[k] !== undefined
          && !allowed.includes(raw.live[k])) bad();
  }
  return raw;
}

// ── noteCardLayout 首页笔记卡样式 ──
// （docs/NOTE-CARD-LAYOUT.md）：照 cardLayout
// 纯数据声明，单样式无变体表。工具严：未知
// 键/令牌、titleLines 非数字 1|2|3 拒；宿主
// 宽：未知令牌逐字段回缺省、未知 version
// 整表回默认骨架，永不拒包。noteL 段紧随
// cardL，认规范 JSON 全量哈希（含未知字段，
// 新词自动入绑）。缺省全贴现行卡面：radius
// l/density regular/coverRatio 16:9/meta
// show/pinPosition leading，titleLines 缺省
// 认面别现行（行卡 1/方文卡 3/方图卡 1）。
const NOTE_CARD_TOKENS = {
  radius: ["s", "m", "l"],
  density: ["compact", "regular", "roomy"],
  coverRatio: ["2.4", "16:9", "1:1"],
  meta: ["show", "hidden"],
  pinPosition: ["leading", "trailing",
    "corner", "hidden"],
};
function validateNoteCardLayout(manifest) {
  const bad = () => { throw new Error(
    "plugin note card layout declaration invalid"); };
  const raw = (manifest || {}).noteCardLayout;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", "titleLines",
          ...Object.keys(NOTE_CARD_TOKENS)])
      || raw.version !== 1) bad();
  for (const [k, allowed]
      of Object.entries(NOTE_CARD_TOKENS))
    if (raw[k] !== undefined
        && !allowed.includes(raw[k])) bad();
  if (raw.titleLines !== undefined
      && ![1, 2, 3].includes(raw.titleLines)) bad();
  return raw;
}

// ── exportTheme 导出主题（docs/EXPORT-THEME.md）──
// 工具严：未知键/令牌、version≠1 拒；宿主宽：
// 未知令牌逐字段降级默认文档、未知 version
// 整表默认，永不拒包。expT 段认签名全序，认
// 规范 JSON 全量哈希（含未知字段）。
const EXPORT_THEME_TOKENS = {
  palette: ["paper", "sepia", "ink", "forest"],
  typeScale: ["compact", "regular", "large"],
  margin: ["narrow", "regular", "wide"],
};
function validateExportTheme(manifest) {
  const bad = () => { throw new Error(
    "plugin export theme declaration invalid"); };
  const raw = (manifest || {}).exportTheme;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", ...Object.keys(EXPORT_THEME_TOKENS)])
      || raw.version !== 1) bad();
  for (const [k, allowed]
      of Object.entries(EXPORT_THEME_TOKENS))
    if (raw[k] !== undefined
        && !allowed.includes(raw[k])) bad();
  return raw;
}

// ── iconPack 图标包（docs/ICON-PACK.md）──
// 工具严：未知/禁替换槽位、危险字形、未知
// 键、坏 symbol/tint、超限拒；宿主宽：逐槽
// 丢弃回默认（口径不变，永不拒包）。iconP
// 段紧随 cardL，认规范 JSON 全量哈希（含
// 未知字段）。不收 SVG/路径/裸色值：symbol
// 只认 SF Symbol 名形态，tint 只认宿主档位。
const ICON_PACK_SLOTS = [
  "search", "pin", "unpin", "edit", "share",
  "import", "photo", "gallery", "camera",
  "music", "video", "link", "attach", "note",
  "tag", "calendar", "bell", "globe",
  "palette", "plugin", "guide", "backup",
  "weather", "columns", "checklist", "quote",
  "table", "formula", "undo", "redo"];
const ICON_PACK_TINTS = ["ops", "diag",
  "create", "connector", "neutral"];
// 锁/权限/危险字形禁冒充普通槽位（整名或
// 点分段前缀命中即拒，宿主同表丢弃）。
const ICON_PACK_FORBIDDEN_SYMBOL = [
  "lock", "trash", "exclamationmark",
  "xmark.octagon", "shield", "faceid",
  "touchid"];
const iconPackSymbolOk = (s) =>
  typeof s === "string" && s.length <= 64
  && /^[a-z][a-z0-9]*(\.[a-z0-9]+)*$/.test(s)
  && !ICON_PACK_FORBIDDEN_SYMBOL.some(
    (f) => s === f || s.startsWith(f + "."));
function validateIconPack(manifest) {
  const bad = () => { throw new Error(
    "plugin icon pack declaration invalid"); };
  const raw = (manifest || {}).iconPack;
  if (raw === undefined || raw === null)
    return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw, ["version", "slots"])
      || raw.version !== 1
      || !layoutObject(raw.slots)) bad();
  const keys = Object.keys(raw.slots);
  if (keys.length < 1
      || keys.length > ICON_PACK_SLOTS.length)
    bad();
  for (const k of keys) {
    if (!ICON_PACK_SLOTS.includes(k)) bad();
    const v = raw.slots[k];
    if (!layoutObject(v)
        || !layoutKeysOnly(v, ["symbol", "tint"])
        || !iconPackSymbolOk(v.symbol)
        || (v.tint !== undefined
          && !ICON_PACK_TINTS.includes(v.tint)))
      bad();
  }
  return raw;
}

// ── blockLayout 编辑器块样式（docs/BLOCK-LAYOUT.md）──
// 工具严：未知键/令牌/块型、超限 variants>16 拒；
// 宿主宽：逐字段降级默认、永不拒包。blockL 段
// 紧随 cardL，认规范 JSON 全量哈希（含未知字段）。
const BLOCK_TOKENS = {
  calloutTone: ["soft", "vivid", "neutral"],
  todoMarker: ["circle", "square", "diamond"],
  quoteEdge: ["mark", "bar", "none"],
  codeSurface: ["subtle", "contrast", "tinted"],
  tableDensity: ["compact", "regular", "roomy"],
};
const BLOCK_TYPES = ["callout", "todo", "quote",
  "codeBlock", "table"];
function validateBlockLayout(manifest) {
  const bad = () => { throw new Error(
    "plugin block layout declaration invalid"); };
  const raw = (manifest || {}).blockLayout;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw, ["version", "variants"])
      || raw.version !== 1
      || !Array.isArray(raw.variants)
      || raw.variants.length < 1
      || raw.variants.length > 16) bad();
  for (const v of raw.variants) {
    if (!layoutObject(v) || !layoutKeysOnly(v,
        ["apply", ...Object.keys(BLOCK_TOKENS)])) bad();
    for (const [k, allowed] of
        Object.entries(BLOCK_TOKENS))
      if (v[k] !== undefined
          && !allowed.includes(v[k])) bad();
    if (v.apply !== undefined) {
      if (!layoutObject(v.apply) || !layoutKeysOnly(
          v.apply, ["blockTypes"])) bad();
      const bt = v.apply.blockTypes;
      if (bt !== undefined && (!Array.isArray(bt)
          || bt.some((x) => !BLOCK_TYPES.includes(x))
          || new Set(bt).size !== bt.length)) bad();
    }
  }
  return raw;
}

function validateNet(manifest) {
  const decl = validateNetDeclaration(manifest);
  if (!decl.ok)
    throw new Error(
      "plugin net declaration invalid");
  return decl.entries;
}
// ── 三期声明（命令位/触发/AI 契约段）──
// manifest 可选 contributes.commands /
// triggers / ai，规格真源 bridge/contract/
// PHASE3.md。本段只做声明校验、规范形哈希
// 进签名载荷 p3 段与索引对账；宿主渲染、
// 调度与 moment.ai 注入未落地，
// features.commands/triggers/ai 恒 false
// 不虚报，存量包零行为变更。校验与规范形
// 与 iOS/Web host.js 同式：
// 不合规整包拒 invalid_params。规范形行：
// cmd|id|title|placements(\u001f 连接)|
// icon 或 -|keywords(\u001f 连接或 -)；
// trg|id|kind|commandId 或 -|confirmPolicy|
// everyMinutes 或 -|dailyAt 或 -|topic 或 -；
// ai|modes(\u001f 连接)|credentialSlot 或 -|
// host 或 -|model 或 -。命令/触发按 id
// 排序、集合字段排序、行 \n 连接，sha256
// 小写 hex 进 p3 段（cfg/att 后、icon 前）；
// 三面全缺省不占位，存量载荷逐字节不变。
// 字符串值禁 | 与控制字符防规范形撞形。
const COMMAND_PLACEMENTS = ["slash", "toolbar",
  "noteMenu", "home"];
const TRIGGER_KINDS = ["schedule", "event",
  "shortcut"];
const CONFIRM_POLICIES = ["skip", "defer",
  "preauthorized"];
const AI_MODES = ["on-device", "byok", "mcp"];
const phase3Id = (s) => typeof s === "string"
  && /^[a-z][a-z0-9_-]{0,63}$/.test(s);
const phase3Text = (s, max) => typeof s === "string"
  && !!s && [...s].length <= max
  && !hasCanonicalSeparator(s);
const phase3Set = (raw, allowed, max) =>
  Array.isArray(raw) && raw.length >= 1
  && raw.length <= max
  && raw.every((v) => allowed.includes(v))
  && new Set(raw).size === raw.length;
function validatePhase3(manifest, opts) {
  const bad = () => {
    throw new Error(
      "plugin phase3 declaration invalid");
  };
  const m = manifest || {};
  // 命令位：contributes 只许 commands 一键，
  // ≤16 件，id 唯一，placements 非空子集。
  let commands = [];
  if (m.contributes != null) {
    const c = m.contributes;
    if (!c || typeof c !== "object"
        || Array.isArray(c)
        || Object.keys(c).some(
          (k) => k !== "commands")
        || !Array.isArray(c.commands)
        || c.commands.length > 16) bad();
    const seen = new Set();
    commands = c.commands.map((item) => {
      if (!item || typeof item !== "object"
          || Array.isArray(item)
          || Object.keys(item).some((k) =>
            !["id", "title", "placements",
              "icon", "keywords"].includes(k))
          || !phase3Id(item.id)
          || seen.has(item.id)
          || !phase3Text(item.title, 60)
          || !phase3Set(item.placements,
              COMMAND_PLACEMENTS, 4)) bad();
      seen.add(item.id);
      if (item.icon !== undefined
          && (typeof item.icon !== "string"
            || !/^[a-z0-9.]{1,64}$/
                .test(item.icon))) bad();
      let keywords = [];
      if (item.keywords !== undefined) {
        if (!Array.isArray(item.keywords)
            || item.keywords.length > 8
            || item.keywords.some(
              (k) => !phase3Text(k, 30))
            || new Set(item.keywords).size
                !== item.keywords.length) bad();
        keywords = [...item.keywords].sort();
      }
      return { id: item.id, title: item.title,
        placements: [...item.placements].sort(),
        icon: item.icon || "", keywords };
    });
  }
  // 触发：≤8 件，id 唯一；commandId 在位须
  // 指向已声明命令；schedule 恰一时形态，
  // event 只认 notes.changed，shortcut 为
  // 用户手势不带确认策略与时形态。
  let triggers = [];
  if (m.triggers != null) {
    if (!Array.isArray(m.triggers)
        || m.triggers.length > 8) bad();
    const seen = new Set();
    const cmdIds = new Set(
      commands.map((c) => c.id));
    triggers = m.triggers.map((item) => {
      if (!item || typeof item !== "object"
          || Array.isArray(item)
          || Object.keys(item).some((k) =>
            !["id", "kind", "commandId",
              "confirmPolicy", "everyMinutes",
              "dailyAt", "topic"].includes(k))
          || !phase3Id(item.id)
          || seen.has(item.id)
          || !TRIGGER_KINDS.includes(item.kind)
          || (item.commandId !== undefined
            && !cmdIds.has(item.commandId))
          || (item.confirmPolicy !== undefined
            && !CONFIRM_POLICIES.includes(
              item.confirmPolicy))) bad();
      seen.add(item.id);
      const out = { id: item.id, kind: item.kind,
        commandId: item.commandId || "",
        confirmPolicy:
          item.confirmPolicy || "defer",
        everyMinutes: 0, dailyAt: "",
        topic: "" };
      if (item.kind === "schedule") {
        const hasEvery =
          item.everyMinutes !== undefined;
        const hasDaily =
          item.dailyAt !== undefined;
        if (hasEvery === hasDaily
            || item.topic !== undefined) bad();
        if (hasEvery) {
          if (!Number.isInteger(
                item.everyMinutes)
              || item.everyMinutes < 15
              || item.everyMinutes > 10080)
            bad();
          out.everyMinutes = item.everyMinutes;
        } else {
          if (typeof item.dailyAt !== "string"
              || !/^([01]\d|2[0-3]):[0-5]\d$/
                  .test(item.dailyAt)) bad();
          out.dailyAt = item.dailyAt;
        }
      } else if (item.kind === "event") {
        if (item.topic !== "notes.changed"
            || item.everyMinutes !== undefined
            || item.dailyAt !== undefined) bad();
        out.topic = item.topic;
      } else if (item.topic !== undefined
          || item.everyMinutes !== undefined
          || item.dailyAt !== undefined
          || item.confirmPolicy !== undefined)
        bad();
      return out;
    });
  }
  // AI：modes 非空子集；byok 必带凭据槽与
  // 精确域名，槽须指向 config secret 字段、
  // 域名须在 network 声明内（密钥与去向
  // 双绑定）；无 byok 禁带槽/域名，model
  // 只许 byok/mcp 声明。
  let ai = null;
  if (m.ai != null) {
    const a = m.ai;
    if (!a || typeof a !== "object"
        || Array.isArray(a)
        || Object.keys(a).some((k) =>
          !["modes", "credentialSlot", "host",
            "model"].includes(k))
        || !phase3Set(a.modes, AI_MODES, 3))
      bad();
    const modes = [...a.modes].sort();
    const byok = modes.includes("byok");
    if (byok) {
      // 索引条目不承载 config：条目侧只查槽名
      // 形态，槽指向 secret 字段由 manifest
      // 侧全核（对账认规范形相等）。
      const secretKeys = new Set(
        validateConfig(m.config)
          .filter((f) => f.type === "secret")
          .map((f) => f.key));
      if (typeof a.credentialSlot !== "string"
          || !/^[a-z][a-z0-9_]{0,63}$/
              .test(a.credentialSlot)
          || (!(opts && opts.indexEntry)
            && !secretKeys.has(a.credentialSlot))
          || typeof a.host !== "string"
          || !(m.network || [])
              .includes(a.host)) bad();
    } else if (a.credentialSlot !== undefined
        || a.host !== undefined) bad();
    if (a.model !== undefined
        && (!phase3Text(a.model, 64)
          || (!byok && !modes.includes("mcp"))))
      bad();
    ai = { modes,
      credentialSlot: a.credentialSlot || "",
      host: a.host || "",
      model: a.model || "" };
  }
  return { commands, triggers, ai };
}
function phase3Canonical(p3) {
  const rows = [];
  for (const c of [...p3.commands]
      .sort((a, b) => (a.id < b.id ? -1 : 1)))
    rows.push(["cmd", c.id, c.title,
      c.placements.join("\u001f"),
      c.icon || "-",
      c.keywords.length
        ? c.keywords.join("\u001f") : "-",
    ].join("|"));
  for (const t of [...p3.triggers]
      .sort((a, b) => (a.id < b.id ? -1 : 1)))
    rows.push(["trg", t.id, t.kind,
      t.commandId || "-", t.confirmPolicy,
      t.everyMinutes ? String(t.everyMinutes)
        : "-",
      t.dailyAt || "-", t.topic || "-",
    ].join("|"));
  if (p3.ai)
    rows.push(["ai", p3.ai.modes.join("\u001f"),
      p3.ai.credentialSlot || "-",
      p3.ai.host || "-",
      p3.ai.model || "-"].join("|"));
  return rows.join("\n");
}
// ── liveOps 岛面声明（开发者面 2027-01-01）──
// 插件自报步名/计数总量/图标，严校验同 iOS
// BridgePluginLiveOpsDecl；live 段规范 JSON
// 全量哈希绑定，段序 blockL 后 att 前。
function validateLiveOps(manifest) {
  const bad = () => { throw new Error(
    "plugin liveOps declaration invalid"); };
  const raw = (manifest || {}).liveOps;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", "step", "total", "icon",
          "tint"])
      || raw.version !== 1) bad();
  if (raw.step !== undefined
      && (typeof raw.step !== "string"
        || !raw.step || raw.step.length > 40
        || /[\u0000-\u001f\u007f]/.test(raw.step)))
    bad();
  if (raw.total !== undefined
      && (!Number.isInteger(raw.total)
        || raw.total < 1 || raw.total > 100000))
    bad();
  if (raw.icon !== undefined
      && (typeof raw.icon !== "string"
        || !raw.icon || raw.icon.length > 60
        || !/^[a-z0-9.]+$/.test(raw.icon))) bad();
  if (raw.tint !== undefined
      && !["ops", "diag", "create", "connector"]
        .includes(raw.tint)) bad();
  if ((raw.icon === undefined)
      !== (raw.tint === undefined)) bad();
  return raw;
}

// ── preview 预览声明（2027-01-02）──
// 插件声明数据源句柄/字段序/版式令牌/状态
// 文案键，宿主通用解释器渲染；prev 段规范
// JSON 全量哈希绑定，段序 live 后 att 前。
// 数据源扩 recent/pinned/todo（宿主快照只
// 读、锁定篇不入源、权限不新增）：字段认
// title/excerpt/detail/count，checked 只认
// todo 勾选态；版式 list/hero/compact 与
// widget 声明同名同义，weather 认既有
// inline/stacked/widgetMedium。status/retry
// 只认 weather（取数状态面），非天气携之拒。
const PREVIEW_SOURCES = {
  weather: {
    fields: ["city", "temp", "condition",
      "high", "low", "hourly"],
    layouts: ["inline", "stacked", "widgetMedium"] },
  recent: {
    fields: ["title", "excerpt", "detail", "count"],
    layouts: ["inline", "stacked", "list",
      "hero", "compact"] },
  pinned: {
    fields: ["title", "excerpt", "detail", "count"],
    layouts: ["inline", "stacked", "list",
      "hero", "compact"] },
  todo: {
    fields: ["title", "detail",
      "count", "checked"],
    layouts: ["inline", "stacked", "list",
      "hero", "compact"] } };
function validatePreview(manifest) {
  const bad = () => { throw new Error(
    "plugin preview declaration invalid"); };
  const raw = (manifest || {}).preview;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw,
        ["version", "source", "layout",
          "fields", "status", "empty", "retry"])
      || raw.version !== 1
      || !Object.hasOwn(PREVIEW_SOURCES,
          raw.source)) bad();
  const spec = PREVIEW_SOURCES[raw.source];
  if (raw.layout !== undefined
      && !spec.layouts.includes(raw.layout))
    bad();
  if (raw.fields !== undefined) {
    if (!Array.isArray(raw.fields)
        || !raw.fields.length
        || new Set(raw.fields).size
          !== raw.fields.length
        || raw.fields.some((f) =>
          !spec.fields.includes(f))) bad();
  }
  if (raw.source !== "weather"
      && (raw.status !== undefined
        || raw.retry === true)) bad();
  const langKey = (v) => typeof v === "string"
    && v.length <= 80
    && /^bridge\.[A-Za-z0-9_.]+$/.test(v);
  if (raw.status !== undefined) {
    if (!layoutObject(raw.status)) bad();
    for (const [k, v] of Object.entries(raw.status)) {
      if (!["system", "qweather", "caiyun",
            "updated", "stale", "last",
            "customKey", "retry"].includes(k)
          || !langKey(v)) bad();
    }
  }
  if (raw.empty !== undefined && !langKey(raw.empty))
    bad();
  if (raw.retry !== undefined
      && typeof raw.retry !== "boolean") bad();
  return raw;
}
// ── widget 小组件声明（2027-01-02 开放骨架）──
// 型/内容源/版式/字段纯数据声明，宿主通用
// 解释、插件不进 appex 执行；作者工具严校验
// （宿主宽容降级不适用此处），wid 段规范 JSON
// 全量哈希绑定，段序 live/prev 后 att 前。
// 字段合法组合按 source 与双端宿主同表。
const WIDGET_FIELDS = {
  recent: ["title", "excerpt", "detail", "count"],
  pinned: ["title", "excerpt", "detail", "count"],
  todo: ["title", "detail", "count"],
  weather: ["title", "temp", "condition",
    "high", "low", "hourly", "detail"] };
function validateWidget(manifest) {
  const bad = () => { throw new Error(
    "plugin widget declaration invalid"); };
  const raw = (manifest || {}).widget;
  if (raw === undefined || raw === null) return null;
  if (!layoutObject(raw)
      || !layoutKeysOnly(raw, ["version", "kinds"])
      || raw.version !== 1
      || !Array.isArray(raw.kinds)
      || !raw.kinds.length || raw.kinds.length > 4)
    bad();
  const seen = new Set();
  for (const k of raw.kinds) {
    if (!layoutObject(k)
        || !layoutKeysOnly(k,
          ["id", "title", "description", "icon",
            "source", "layout", "fields", "sizes"]))
      bad();
    if (typeof k.id !== "string"
        || !/^[a-z0-9][a-z0-9_-]{0,31}$/.test(k.id)
        || seen.has(k.id)) bad();
    seen.add(k.id);
    const text = (v, max) => typeof v === "string"
      && v.trim() && [...v.trim()].length <= max
      && !/[\u0000-\u001f\u007f]/.test(v);
    if (!text(k.title, 40)) bad();
    if (k.description !== undefined
        && !text(k.description, 120)) bad();
    if (k.icon !== undefined
        && (typeof k.icon !== "string"
          || !/^[a-z0-9.]{1,60}$/.test(k.icon)))
      bad();
    if (!Object.hasOwn(WIDGET_FIELDS, k.source))
      bad();
    if (k.layout !== undefined
        && !["list", "hero", "compact"]
          .includes(k.layout)) bad();
    if (k.fields !== undefined) {
      if (!Array.isArray(k.fields) || !k.fields.length
          || new Set(k.fields).size !== k.fields.length
          || k.fields.some((f) =>
            !WIDGET_FIELDS[k.source].includes(f)))
        bad();
    }
    if (k.sizes !== undefined) {
      if (!Array.isArray(k.sizes) || !k.sizes.length
          || new Set(k.sizes).size !== k.sizes.length
          || k.sizes.some((z) =>
            !["small", "medium", "large", "accessory"]
              .includes(z))) bad();
    }
  }
  return raw;
}
// payload = 全载荷（含 cfgL，signature 认
// 此，唯一签名路）。layout 严格校验，坏声明
// 不产签名。
function payload(manifest, body) {
  const config = validateConfig(manifest.config);
  const layout = validateConfigLayout(manifest);
  const cardLayout = validateCardLayout(manifest);
  const themeLayout = validateThemeLayout(manifest);
  const noteCardLayout =
    validateNoteCardLayout(manifest);
  const exportTheme = validateExportTheme(manifest);
  const iconPack = validateIconPack(manifest);
  const blockLayout = validateBlockLayout(manifest);
  const liveOps = validateLiveOps(manifest);
  const preview = validatePreview(manifest);
  const widget = validateWidget(manifest);
  const netEntries = validateNet(manifest);
  const phase3Rows = phase3Canonical(
    validatePhase3(manifest));
  const head = [
    "moment-plugin-v1", manifest.id, manifest.name,
    manifest.version, manifest.apiVersion,
    manifest.author, manifest.publicKey,
    [...manifest.tools].sort().join(","),
  ].join("\n")
    + ((manifest.uiDrive || []).length
      ? "\nui:" + [...manifest.uiDrive].sort()
          .join(",")
      : "")
    + ((manifest.network || []).length
      ? "\nnet:" + [...manifest.network].sort()
          .join(",")
      : "")
    + ((manifest.share || []).length
      ? "\nshare:" + [...manifest.share].sort()
          .join(",")
      : "")
    + (config.length
      ? "\ncfg:" + createHash("sha256")
          .update(configCanonical(config), "utf8")
          .digest("hex")
      : "")
    + (layout
      ? "\ncfgL:" + createHash("sha256")
          .update(layoutCanonical(layout), "utf8")
          .digest("hex")
      : "")
    + (cardLayout
      ? "\ncardL:" + createHash("sha256")
          .update(layoutCanonical(cardLayout), "utf8")
          .digest("hex")
      : "")
    + (themeLayout
      ? "\nthemeL:" + createHash("sha256")
          .update(layoutCanonical(themeLayout), "utf8")
          .digest("hex")
      : "")
    + (noteCardLayout
      ? "\nnoteL:" + createHash("sha256")
          .update(layoutCanonical(noteCardLayout),
            "utf8")
          .digest("hex")
      : "")
    + (exportTheme
      ? "\nexpT:" + createHash("sha256")
          .update(layoutCanonical(exportTheme), "utf8")
          .digest("hex")
      : "")
    + (iconPack
      ? "\niconP:" + createHash("sha256")
          .update(layoutCanonical(iconPack), "utf8")
          .digest("hex")
      : "")
    + (blockLayout
      ? "\nblockL:" + createHash("sha256")
          .update(layoutCanonical(blockLayout), "utf8")
          .digest("hex")
      : "")
    + (liveOps
      ? "\nlive:" + createHash("sha256")
          .update(layoutCanonical(liveOps), "utf8")
          .digest("hex")
      : "")
    + (preview
      ? "\nprev:" + createHash("sha256")
          .update(layoutCanonical(preview), "utf8")
          .digest("hex")
      : "")
    + (widget
      ? "\nwid:" + createHash("sha256")
          .update(layoutCanonical(widget), "utf8")
          .digest("hex")
      : "")
    + (manifest.attachments === true
      ? "\natt:1" : "")
    + (manifest.notify === true
      ? "\nntf:1" : "")
    + (phase3Rows
      ? "\np3:" + createHash("sha256")
          .update(phase3Rows, "utf8")
          .digest("hex")
      : "")
    + (manifest.icon
      ? "\nicon=" + manifest.icon.symbol + ":"
          + manifest.icon.tint
      : "")
    + canonicalNetSegment(netEntries) + "\n";
  return Buffer.concat(
    [Buffer.from(head, "utf8"), Buffer.from(body, "utf8")]);
}

// 验签判定单点（verify/publish/conformance
// 共用）：signature 认全载荷（含 cfgL）；
// 残留第二签名段视为旧双签包拒。任一不合
// 回 false，不分级放行。
function verifySignature(manifest, body) {
  validateConfigLayout(manifest);
  validateCardLayout(manifest);
  validateThemeLayout(manifest);
  validateNoteCardLayout(manifest);
  validateExportTheme(manifest);
  validateIconPack(manifest);
  validateBlockLayout(manifest);
  if (!manifest.publicKey || !manifest.signature)
    return false;
  if (manifest.signatureV2) return false;
  let pub;
  try {
    pub = pubKeyObject(manifest.publicKey);
  } catch (_) { return false; }
  const sigOk = (data, b64) => {
    try {
      const sig = Buffer.from(b64, "base64");
      return sig.length === 64
        && verify(null, data, pub, sig);
    } catch (_) { return false; }
  };
  return sigOk(payload(manifest, body),
      manifest.signature);
}

// Ed25519 raw 32B 公钥 <-> SPKI DER 互转（固定前缀）。
const SPKI_PREFIX = Buffer.from(
  "302a300506032b6570032100", "hex");
function pubKeyObject(rawB64) {
  return createPublicKey({
    key: Buffer.concat(
      [SPKI_PREFIX, Buffer.from(rawB64, "base64")]),
    format: "der", type: "spki",
  });
}
function rawPubB64(keyObject) {
  const der = keyObject.export(
    { format: "der", type: "spki" });
  return der.subarray(der.length - 32)
    .toString("base64");
}

export { parse, payload,
  verifySignature, validateConfig,
  configCanonical, validateConfigLayout, validateCardLayout,
  validateThemeLayout,
  validateNoteCardLayout,
  validateExportTheme,
  validateIconPack, ICON_PACK_SLOTS,
  validateBlockLayout, validateWidget,
  validatePreview, PREVIEW_SOURCES,
  layoutCanonical, validateNet,
  validatePhase3, phase3Canonical };
const isMain = process.argv[1]
  && import.meta.url
    === pathToFileURL(process.argv[1]).href;
const [cmd, file, ...rest] = isMain
  ? process.argv.slice(2) : [];
// 私钥来源单点：env / --key-file / --key-stdin，
// argv 位置参数带私钥一律拒绝（不回显其值）。
function privateKeyB64() {
  let keyFile = null;
  let keyStdin = false;
  for (let i = 0; i < rest.length; i++) {
    if (rest[i] === "--key-file" && rest[i + 1]) {
      keyFile = rest[++i];
    } else if (rest[i] === "--key-stdin") {
      keyStdin = true;
    } else {
      console.error("私钥不得经 argv 传入；用 "
        + "MOMENT_PLUGIN_PRIVATE_KEY 环境变量、"
        + "--key-file <文件> 或 --key-stdin");
      process.exit(2);
    }
  }
  let raw = "";
  if (keyFile) raw = readFileSync(keyFile, "utf8");
  else if (keyStdin) raw = readFileSync(0, "utf8");
  else raw = process.env.MOMENT_PLUGIN_PRIVATE_KEY || "";
  const m = raw.match(
    /privateKey:\s*([A-Za-z0-9+/=]+)/)
    || raw.trim().match(/^([A-Za-z0-9+/=]+)$/m);
  if (!m) {
    console.error("未取得私钥：设 "
      + "MOMENT_PLUGIN_PRIVATE_KEY 或用 "
      + "--key-file/--key-stdin");
    process.exit(2);
  }
  return m[1];
}
// 后缀口径（2026-12-26 裁定 .mplugin）：
// sign/verify 认 .mplugin；旧
// .moment-plugin.js 兼容一版可验可签，
// 提示改名（内容与签名不受文件名影响）。
if (file && !file.toLowerCase().endsWith(".mplugin")) {
  if (file.toLowerCase().endsWith(".moment-plugin.js")) {
    console.error("提示：旧后缀兼容一版，"
      + "建议改名为 .mplugin 后再分发。");
  } else if (cmd === "sign" || cmd === "verify") {
    console.error("插件文件后缀须为 .mplugin");
    process.exit(2);
  }
}
if (!isMain) {
  // 被 import（conformance 向量）时不执行 CLI。
} else if (cmd === "keygen") {
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const privDer = privateKey.export(
    { format: "der", type: "pkcs8" });
  console.log("publicKey:  " + rawPubB64(publicKey));
  console.log("privateKey: " +
    privDer.subarray(privDer.length - 32)
      .toString("base64"));
  console.log("私钥只打印这一次，自行保管。");
} else if (cmd === "sign") {
  const privB64 = privateKeyB64();
  const source = readFileSync(file, "utf8");
  const { manifest, body } = parse(source);
  // 私钥 raw 32B -> PKCS8 DER（固定前缀）。
  const priv = createPrivateKey({
    key: Buffer.concat([
      Buffer.from("302e020100300506032b657004220420", "hex"),
      Buffer.from(privB64, "base64"),
    ]),
    format: "der", type: "pkcs8",
  });
  manifest.publicKey = rawPubB64(createPublicKey(priv));
  // 单签全载荷；删残留第二签名段。
  validateConfigLayout(manifest);
  manifest.signature = sign(
    null, payload(manifest, body), priv)
    .toString("base64");
  delete manifest.signatureV2;
  const out = HEADER + "\n"
    + JSON.stringify(manifest) + "\n*/" + body;
  writeFileSync(file, out);
  console.log("signed " + manifest.id
    + " " + manifest.version);
} else if (cmd === "validate") {
  // 作者工具链校验面：只查声明值域
  // （config/configLayout 严格面 + 命令位/
  // 触发/AI），不验签不改文件；坏声明同
  // 文案拒绝（宿主渲染宽容降级不适用此处）。
  const { manifest } = parse(
    readFileSync(file, "utf8"));
  let p3, layout;
  try {
    validateConfig(manifest.config);
    layout = validateConfigLayout(manifest);
    validateCardLayout(manifest);
    validateThemeLayout(manifest);
    validateNoteCardLayout(manifest);
    validateExportTheme(manifest);
    validateIconPack(manifest);
    validateBlockLayout(manifest);
    validateWidget(manifest);
    validatePreview(manifest);
    p3 = validatePhase3(manifest);
  } catch (e) {
    console.error("declarations INVALID: "
      + (e.message || e));
    process.exit(1);
  }
  console.log("declarations ok commands="
    + p3.commands.length + " triggers="
    + p3.triggers.length + " ai="
    + (p3.ai ? p3.ai.modes.join(",") : "none")
    + " configLayout="
    + (layout
      ? layout.sections.length + "组/"
        + layout.sections.reduce(
            (n, s) => n + s.rows.length, 0) + "行"
      : "none"));
} else if (cmd === "verify") {
  const { manifest, body } =
    parse(readFileSync(file, "utf8"));
  let ok = false;
  try {
    ok = verifySignature(manifest, body);
  } catch (_) { ok = false; }
  console.log(ok ? "signature ok" : "signature INVALID");
  process.exit(ok ? 0 : 1);
} else {
  console.error(
    "usage: sign-plugin.mjs keygen|sign|verify|validate ...");
  process.exit(2);
}
