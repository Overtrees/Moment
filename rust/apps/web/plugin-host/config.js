// moment.config Web 同形面（宿主 API 二期
// 配置与密钥·实现段）：manifest config 声明
// 的宿主原生渲染数据面 + 值存储。非密值按
// 插件 id 隔离存本机 localStorage；secret 以
// WebCrypto AES-GCM 加密存本机，解密密钥
// non-extractable 存 IndexedDB——只防静态
// 泄漏，不防同源脚本执行（授权面明示同源
// 风险，面板注文案）。密钥永不同步、不进
// 笔记备份/导出/诊断日志：本模块零同步面、
// 零日志值面（Diag 只记 key 名由面板记）。
// 脚本面只读非密值（secret 恒 null、未声明
// 或未填 undefined），secret 明文只经宿主
// 内部 resolveSecret/resolveCredential 供
// moment.net 凭据槽与 moment.ai 注入消费，
// 永不回插件脚本。契约真源
// bridge/contract/WEB-HOST.md 二期配置节，
// iOS 同式 MomentBridgePluginConfig.swift
// （Keychain ThisDeviceOnly），conformance
// 向量锁本模块行为与负对照。
(function (global) {
  "use strict";
  const MAX_VALUE_BYTES = 8192;
  const LS_CONFIG_PREFIX =
    "moment_web_plugin_config_v1:";
  const LS_SECRET_PREFIX =
    "moment_web_plugin_secret_v1:";
  const IDB_NAME = "moment-plugin-config-v1";
  const IDB_STORE = "keys";
  const IDB_KEY = "aes-gcm";
  const enc = new TextEncoder();
  const dec = new TextDecoder();
  function err(code, message) {
    const e = new Error(message || code);
    e.code = code;
    return e;
  }
  // 本机落盘：localStorage 为真源，无
  // localStorage 环境（无头单测）回落内存账，
  // 同 host.js lsGet/lsSet 口径。存储内容只
  // 含非密值与 secret 密文，永不含明文。
  const memStore = {};
  function lsGet(key) {
    try {
      if (global.localStorage) {
        const v = global.localStorage.getItem(key);
        return v ? JSON.parse(v) : null;
      }
    } catch (_) { /* 落内存账 */ }
    return memStore[key] ?? null;
  }
  function lsSet(key, value) {
    if (value === null) delete memStore[key];
    else memStore[key] = value;
    try {
      if (global.localStorage) {
        if (value === null)
          global.localStorage.removeItem(key);
        else
          global.localStorage.setItem(key,
            JSON.stringify(value));
      }
    } catch (_) { /* 内存账已留 */ }
  }
  function fieldsOf(manifest) {
    return (manifest && manifest.config) || [];
  }
  function fieldOf(manifest, key) {
    return fieldsOf(manifest)
      .find((f) => f.key === key) || null;
  }
  function loadPlain(pluginId) {
    const raw = lsGet(LS_CONFIG_PREFIX + pluginId);
    return (raw && typeof raw === "object"
      && !Array.isArray(raw)) ? raw : {};
  }
  function loadSecrets(pluginId) {
    const raw = lsGet(LS_SECRET_PREFIX + pluginId);
    return (raw && typeof raw === "object"
      && !Array.isArray(raw)) ? raw : {};
  }
  // 值校验单点（与声明同型）：select 须在
  // options 内、number 须有限、boolean 须
  // 布尔、text/secret UTF-8 ≤8192 字节。
  // schema 可选 min/max（number 与数值型
  // text，如天气 lat/lon）保存时验范围，
  // 越界回 invalid_params 不落盘；lat/lon
  // 无 schema 范围时认地理兜底
  // -90..90 / -180..180（与面板同口径，
  // 防旧版天气包文本坐标越界落盘）。
  // 不合规回 invalid_params 明示字段，
  // 不静默截断或改型。
  const COORD_RANGE = { lat: [-90, 90],
    lon: [-180, 180] };
  function rangeOf(field) {
    const lo = typeof field.min === "number"
      && Number.isFinite(field.min)
      ? field.min : null;
    const hi = typeof field.max === "number"
      && Number.isFinite(field.max)
      ? field.max : null;
    if (lo !== null || hi !== null)
      return [lo, hi];
    return COORD_RANGE[field.key] || null;
  }
  function validateValue(field, value) {
    const bad = () => {
      throw err("invalid_params",
        "plugin config value invalid: "
        + field.key);
    };
    const range = rangeOf(field);
    const inRange = (n) => Number.isFinite(n)
      && (!range || ((range[0] === null
          || n >= range[0])
        && (range[1] === null
          || n <= range[1])));
    switch (field.type) {
      case "text":
        if (typeof value !== "string"
            || enc.encode(value).length
              > MAX_VALUE_BYTES) bad();
        if (range
            && !inRange(Number(value.trim()))
            || range && value.trim() === "")
          bad();
        break;
      case "secret":
        if (typeof value !== "string"
            || enc.encode(value).length
              > MAX_VALUE_BYTES) bad();
        break;
      case "number":
        if (typeof value !== "number"
            || !inRange(value)) bad();
        break;
      case "boolean":
        if (typeof value !== "boolean") bad();
        break;
      case "select":
        if (typeof value !== "string"
            || !(field.options || [])
              .includes(value)) bad();
        break;
      default:
        bad();
    }
    return value;
  }
  // 字段呈现态（渲染单源，同步）：声明序、
  // 非密回有效值（存值 ?? default）、secret
  // 只回 hasValue 永不回明文/密文。
  function fieldStates(manifest) {
    const plain = loadPlain(manifest.id);
    const secrets = loadSecrets(manifest.id);
    return fieldsOf(manifest).map((f) => {
      const stored = plain[f.key];
      // 天气 secret 双拼写：camel 字段呈现态
      // 认 snake 存量在位（保存时归一 camel）。
      const alias = manifest.id
          === "app.moment.official.weather"
          && f.type === "secret"
        ? { qweatherKey: "qweather_key",
            caiyunKey: "caiyun_key" }[f.key]
        : null;
      const hasStored = f.type === "secret"
        ? !!secrets[f.key]
          || !!(alias && secrets[alias])
        : !!stored && stored.type === f.type;
      const state = { key: f.key, type: f.type,
        label: f.label,
        required: f.required === true,
        hasValue: hasStored
          || f.default !== undefined };
      // schema 可选 min/max/placeholder 透传
      // 渲染面；min/max 缺省时 lat/lon 认
      // 地理兜底范围（rangeOf 单源），面板
      // 保存校验与本模块落盘校验同值。
      const range = rangeOf(f);
      if (range) {
        if (range[0] !== null) state.min = range[0];
        if (range[1] !== null) state.max = range[1];
      }
      if (typeof f.placeholder === "string"
          && f.placeholder)
        state.placeholder = f.placeholder;
      // 本地化显示声明透传（批四，防御性）：
      // 只供渲染取词，不入签名规范形。
      if (f.labelI18n
          && typeof f.labelI18n === "object")
        state.labelI18n = f.labelI18n;
      if (f.optionsI18n
          && typeof f.optionsI18n === "object")
        state.optionsI18n = f.optionsI18n;
      if (f.type === "select")
        state.options = [...(f.options || [])];
      if (f.type !== "secret")
        state.value = hasStored ? stored.value
          : f.default;
      return state;
    });
  }
  // required 未填清单：无存值且无 default
  // （secret 认密文在位）。运行/外发前宿主
  // 认此拒 plugin_config_missing，不静默以
  // 空值执行。
  function missingRequired(manifest) {
    return fieldStates(manifest)
      .filter((s) => s.required && !s.hasValue)
      .map((s) => s.key);
  }
  // 脚本面读：非密回有效值，未声明/未填回
  // undefined，secret 恒回 null（明文永不
  // 进脚本）。
  function scriptGet(manifest, key) {
    const f = fieldOf(manifest, key);
    if (!f) return undefined;
    if (f.type === "secret") return null;
    const stored = loadPlain(manifest.id)[key];
    if (stored && stored.type === f.type)
      return stored.value;
    return f.default;
  }
  function scriptHas(manifest, key) {
    const f = fieldOf(manifest, key);
    if (!f) return false;
    if (f.type === "secret")
      return !!loadSecrets(manifest.id)[key];
    const stored = loadPlain(manifest.id)[key];
    return (!!stored && stored.type === f.type)
      || f.default !== undefined;
  }
  // ── 配置骨架解释器（configLayout v1，三端
  // 同式）：manifest 可选声明分组/行型/控件/
  // 条件，宿主只认原语渲染，插件不带样式。
  // 解析宽容降级永不拒包不白屏：version≠1
  // 或顶层结构坏回 null（面板回字段序单组，
  // 现行行为）；未知行/未知动作跳过、未知
  // 控件回默认、坏字段引用跳过、重复字段
  // 首胜、未排字段追加末组（防漏排丢入口）、
  // ≤8 组 ≤40 行截断（截断组内字段转未排
  // 追加，不丢）。行型认 row 键（field/pair/
  // action/note/divider），缺 row 时按键名
  // 推断同义。secret 控件恒掩码，layout 不
  // 能降级明文；visibleWhen 不得以 secret
  // 作谓词（忽略条件恒显，防侧信道探值），
  // 谓词字段不存在则该行跳过（字段转未排
  // 追加，入口不丢）。动作白名单本端只认
  // useCurrentLocation（宿主执行回填 lat/
  // lon），pickNote/pickDate 跳过。文本只
  // 收纯字符串，面板 esc 纯文本渲染。
  const LAYOUT_LANGS = ["zh-CN", "zh-TW",
    "en-US", "ja-JP", "ko-KR"];
  const LAYOUT_MAX_SECTIONS = 8;
  const LAYOUT_MAX_ROWS = 40;
  const isPlainObj = (v) => !!v
    && typeof v === "object" && !Array.isArray(v);
  function layoutText(v, max) {
    return typeof v === "string" && v
      ? [...v].slice(0, max).join("") : null;
  }
  function layoutI18n(v, max) {
    if (!isPlainObj(v)) return null;
    const out = {};
    for (const lang of LAYOUT_LANGS) {
      const s = layoutText(v[lang], max);
      if (s) out[lang] = s;
    }
    return Object.keys(out).length ? out : null;
  }
  // 控件解析：按字段 type 约束，未知/越界
  // 回默认；select segmented 仅 ≤3 项，
  // 超限回 menu；secret 恒 secret。
  function layoutControl(field, control) {
    switch (field.type) {
      case "text":
        return control === "textarea"
          ? "textarea" : "input";
      case "number":
        return control === "stepper"
            || control === "slider"
          ? control : "input";
      case "select":
        return control === "segmented"
            && (field.options || []).length <= 3
          ? "segmented" : "menu";
      case "boolean":
        return "switch";
      case "secret":
        return "secret";
      default:
        return "input";
    }
  }
  // visibleWhen 规范化：{field, equals|
  // notEquals|truthy:true} 纯数据谓词。
  // 回 {cond} / {cond:null}（无条件或 secret
  // 谓词忽略恒显）/ {bad:true}（谓词字段
  // 不存在，行跳过）。
  function layoutCond(raw, byKey) {
    if (raw === undefined || raw === null)
      return { cond: null };
    if (!isPlainObj(raw)
        || typeof raw.field !== "string")
      return { cond: null };
    const pred = byKey.get(raw.field);
    if (!pred) return { bad: true };
    if (pred.type === "secret")
      return { cond: null };
    const scalar = (v) => v === null
      || ["string", "number", "boolean"]
        .includes(typeof v);
    if ("equals" in raw && scalar(raw.equals))
      return { cond: { field: raw.field,
        equals: raw.equals } };
    if ("notEquals" in raw
        && scalar(raw.notEquals))
      return { cond: { field: raw.field,
        notEquals: raw.notEquals } };
    if (raw.truthy === true)
      return { cond: { field: raw.field,
        truthy: true } };
    return { cond: null };
  }
  function evalVisibleWhen(cond, values) {
    if (!cond) return true;
    const v = values ? values[cond.field]
      : undefined;
    if ("equals" in cond) return v === cond.equals;
    if ("notEquals" in cond)
      return v !== cond.notEquals;
    return !!v;
  }
  // 规范化入口：回 sections 数组或 null
  // （回字段序）。section {id,title,titleI18n,
  // collapsed,rows}；row {row,visibleWhen,…}，
  // field 行带解析后 control，pair 行 fields
  // 为 [{field,control}×2]（坏引用降级单
  // field 行），action/note/divider 同名键。
  function layoutSections(manifest) {
    const layout = manifest
      && manifest.configLayout;
    if (!isPlainObj(layout)
        || layout.version !== 1
        || !Array.isArray(layout.sections)
        || !layout.sections.length)
      return null;
    const fields = fieldsOf(manifest);
    const byKey = new Map(
      fields.map((f) => [f.key, f]));
    const placed = new Set();
    const seenSection = new Set();
    let seenAction = false;
    let rowCount = 0;
    const sections = [];
    const placeField = (key, control) => {
      const f = byKey.get(key);
      if (!f || placed.has(key)) return null;
      placed.add(key);
      return { field: key,
        control: layoutControl(f, control) };
    };
    for (const rawSec of layout.sections) {
      if (sections.length
          >= LAYOUT_MAX_SECTIONS) break;
      if (!isPlainObj(rawSec)
          || !Array.isArray(rawSec.rows))
        continue;
      const id = typeof rawSec.id === "string"
        ? rawSec.id : "";
      if (id && seenSection.has(id)) continue;
      if (id) seenSection.add(id);
      const sec = { id,
        title: layoutText(rawSec.title, 120),
        titleI18n: layoutI18n(
          rawSec.titleI18n, 120),
        collapsed: rawSec.collapsed === true,
        rows: [] };
      for (const raw of rawSec.rows) {
        if (rowCount >= LAYOUT_MAX_ROWS) break;
        if (!isPlainObj(raw)) continue;
        const kind = typeof raw.row === "string"
          ? raw.row
          : Array.isArray(raw.fields) ? "pair"
          : typeof raw.field === "string"
            ? "field"
          : typeof raw.action === "string"
            ? "action"
          : raw.text !== undefined
              || raw.textI18n !== undefined
            ? "note"
          : raw.divider === true ? "divider"
          : "";
        const { cond, bad } = layoutCond(
          raw.visibleWhen, byKey);
        if (bad) continue;
        let row = null;
        if (kind === "field") {
          const one = placeField(
            raw.field, raw.control);
          if (one) row = { row: "field", ...one };
        } else if (kind === "pair") {
          const pair = [];
          for (const key of Array.isArray(
              raw.fields) ? raw.fields : []) {
            if (pair.length >= 2) break;
            const one = placeField(key, null);
            if (one) pair.push(one);
          }
          if (pair.length === 2)
            row = { row: "pair", fields: pair };
          else if (pair.length === 1)
            row = { row: "field", ...pair[0] };
        } else if (kind === "action") {
          if (raw.action
                !== "useCurrentLocation"
              || seenAction) continue;
          seenAction = true;
          row = { row: "action",
            action: raw.action,
            style: raw.style === "plain"
              ? "plain" : "capsule" };
        } else if (kind === "note") {
          const text = layoutText(raw.text, 500);
          const textI18n = layoutI18n(
            raw.textI18n, 500);
          if (!text && !textI18n) continue;
          row = { row: "note", text, textI18n };
        } else if (kind === "divider") {
          row = { row: "divider" };
        } else continue;
        if (!row) continue;
        row.visibleWhen = cond;
        sec.rows.push(row);
        rowCount++;
      }
      sections.push(sec);
    }
    if (!sections.length) return null;
    // 未排字段追加末组（声明序、默认控件）：
    // 含截断/坏引用/重复落选字段，入口不丢。
    const last = sections[sections.length - 1];
    for (const f of fields)
      if (!placed.has(f.key))
        last.rows.push({ row: "field",
          field: f.key,
          control: layoutControl(f, null),
          visibleWhen: null });
    return sections;
  }
  // i18n 文本取词：当前语 → zh-CN → 原文
  // （同面板 locName 口径），纯文本回值。
  function layoutPick(i18n, text, lang) {
    return (i18n && (i18n[lang]
        || i18n["zh-CN"])) || text || "";
  }
  // ── WebCrypto 密钥：non-extractable AES-GCM
  // 密钥存 IndexedDB（结构化克隆保不可导出），
  // 无 IDB 环境回落内存密钥（无头单测同算法
  // 实跑，不冒充 IDB 落盘）。密钥与密文同源
  // 可达是 Web 形态固有风险，面板明示。
  let memKey = null;
  function idbOpen() {
    return new Promise((resolve, reject) => {
      const req = global.indexedDB.open(IDB_NAME, 1);
      req.onupgradeneeded = () => {
        req.result.createObjectStore(IDB_STORE);
      };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }
  function idbGet(db) {
    return new Promise((resolve, reject) => {
      const req = db.transaction(IDB_STORE)
        .objectStore(IDB_STORE).get(IDB_KEY);
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }
  function idbPut(db, value) {
    return new Promise((resolve, reject) => {
      const tx = db.transaction(IDB_STORE,
        "readwrite");
      tx.objectStore(IDB_STORE).put(value, IDB_KEY);
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }
  async function cryptoKey() {
    if (!global.crypto || !global.crypto.subtle)
      throw err("plugin_config_unavailable",
        "WebCrypto unavailable");
    if (!global.indexedDB) {
      if (!memKey)
        memKey = await global.crypto.subtle
          .generateKey({ name: "AES-GCM",
            length: 256 }, false,
            ["encrypt", "decrypt"]);
      return memKey;
    }
    const db = await idbOpen();
    try {
      let key = await idbGet(db);
      if (!key) {
        key = await global.crypto.subtle
          .generateKey({ name: "AES-GCM",
            length: 256 }, false,
            ["encrypt", "decrypt"]);
        await idbPut(db, key);
      }
      return key;
    } finally { db.close(); }
  }
  const b64 = (bytes) => btoa(String.fromCharCode(
    ...new Uint8Array(bytes)));
  const unb64 = (s) => Uint8Array.from(
    atob(s), (c) => c.charCodeAt(0));
  async function encryptSecret(plain) {
    const key = await cryptoKey();
    const iv = global.crypto.getRandomValues(
      new Uint8Array(12));
    const ct = await global.crypto.subtle.encrypt(
      { name: "AES-GCM", iv }, key,
      enc.encode(plain));
    return { iv: b64(iv), ct: b64(ct) };
  }
  async function decryptSecret(record) {
    const key = await cryptoKey();
    const pt = await global.crypto.subtle.decrypt(
      { name: "AES-GCM", iv: unb64(record.iv) },
      key, unb64(record.ct));
    return dec.decode(pt);
  }
  // 保存单点：values 认 key→值，undefined
  // 保持现值、null 清除、其余校验后落盘
  // （secret 先加密再落密文）。未声明 key
  // 整批拒不部分落盘。回 {saved,cleared}
  // 只含 key 名，不回值。
  async function save(manifest, values) {
    const input = values || {};
    for (const key of Object.keys(input))
      if (!fieldOf(manifest, key))
        throw err("invalid_params",
          "plugin config key undeclared: " + key);
    const plain = loadPlain(manifest.id);
    const secrets = loadSecrets(manifest.id);
    const saved = [];
    const cleared = [];
    // 先全量校验（含加密）再落盘，任一失败
    // 零写入，不留半批状态。
    const pendingPlain = { ...plain };
    const pendingSecrets = { ...secrets };
    for (const f of fieldsOf(manifest)) {
      if (!(f.key in input)
          || input[f.key] === undefined) continue;
      const value = input[f.key];
      if (value === null) {
        if (f.type === "secret")
          delete pendingSecrets[f.key];
        else delete pendingPlain[f.key];
        cleared.push(f.key);
        continue;
      }
      validateValue(f, value);
      if (f.type === "secret")
        pendingSecrets[f.key] =
          await encryptSecret(value);
      else
        pendingPlain[f.key] =
          { type: f.type, value };
      saved.push(f.key);
    }
    // 天气 secret 保存归一 camel 键：snake
    // 存量同批删除，清除 camel 亦清 snake，
    // 双拼写不并存分叉。
    if (manifest.id
        === "app.moment.official.weather")
      for (const [camel, snake] of [
          ["qweatherKey", "qweather_key"],
          ["caiyunKey", "caiyun_key"]])
        if (camel in input)
          delete pendingSecrets[snake];
    lsSet(LS_CONFIG_PREFIX + manifest.id,
      Object.keys(pendingPlain).length
        ? pendingPlain : null);
    lsSet(LS_SECRET_PREFIX + manifest.id,
      Object.keys(pendingSecrets).length
        ? pendingSecrets : null);
    return { saved, cleared };
  }
  // 宿主内部密钥解析（句柄注入点）：只认
  // 本插件已声明 secret 字段，未填回
  // plugin_config_missing。返回值只供宿主
  // 外发拼装（net 凭据槽/ai/weather），
  // 调用方不得回传脚本或记日志。
  async function resolveSecret(manifest, key) {
    const f = fieldOf(manifest, key);
    if (!f || f.type !== "secret")
      throw err("invalid_params",
        "plugin config secret undeclared: " + key);
    const record = loadSecrets(manifest.id)[key];
    if (!record)
      throw err("plugin_config_missing",
        "plugin config missing: " + key);
    return decryptSecret(record);
  }
  // 凭据槽绑定解析（net credentialSlot /
  // weather provider 接口预留）：槽名与字段
  // key 两命名空间，bindings 认槽名→secret
  // 字段 key；单 secret 字段默认绑定全部槽，
  // 多字段无绑定回 net_credential_missing
  // 不猜。绑定指向非 secret/未声明同回此码。
  async function resolveCredential(
      manifest, slot, bindings) {
    const secrets = fieldsOf(manifest)
      .filter((f) => f.type === "secret");
    const bound = bindings && bindings[slot];
    const key = bound
      || (secrets.length === 1
        ? secrets[0].key : null);
    const f = key ? fieldOf(manifest, key) : null;
    if (!f || f.type !== "secret")
      throw err("net_credential_missing",
        "credential slot unbound: " + slot);
    try {
      return await resolveSecret(manifest, key);
    } catch (e) {
      if (e.code === "plugin_config_missing")
        throw err("net_credential_missing",
          "credential slot unfilled: " + slot);
      throw e;
    }
  }
  // 更新对账：同 key 同 type 保留值，type
  // 变更或 key 消失删该项；同 id 换签名钥
  // 清全部 secret（防冒名继承凭据），非密
  // 按新 schema 对账保留。
  function reconcile(oldManifest, newManifest,
      opts) {
    const pluginId = newManifest.id;
    const plain = loadPlain(pluginId);
    const secrets = loadSecrets(pluginId);
    const nextPlain = {};
    const nextSecrets = {};
    // 首页天气 secret 为宿主托管字段（天气
    // 插件详情「首页天气」段），manifest 未
    // 声明时更新对账不得误删；换签名钥仍
    // 清（防冒名继承，同 secret 通则）。
    if (pluginId === "app.moment.official.weather"
        && !(opts && opts.keyChanged))
      for (const k of ["qweather_key", "caiyun_key",
          "qweatherKey", "caiyunKey"])
        if (secrets[k]) nextSecrets[k] = secrets[k];
    for (const f of fieldsOf(newManifest)) {
      const old = oldManifest
        ? fieldOf(oldManifest, f.key) : null;
      if (!old || old.type !== f.type) continue;
      if (f.type === "secret") {
        if (!(opts && opts.keyChanged)
            && secrets[f.key])
          nextSecrets[f.key] = secrets[f.key];
      } else if (plain[f.key]
          && plain[f.key].type === f.type) {
        nextPlain[f.key] = plain[f.key];
      }
    }
    lsSet(LS_CONFIG_PREFIX + pluginId,
      Object.keys(nextPlain).length
        ? nextPlain : null);
    lsSet(LS_SECRET_PREFIX + pluginId,
      Object.keys(nextSecrets).length
        ? nextSecrets : null);
    return { keptPlain: Object.keys(nextPlain),
      keptSecrets: Object.keys(nextSecrets) };
  }
  // 卸载清理：删该插件全部配置与密钥密文。
  // IDB 解密密钥为全插件共享且不可导出，
  // 不随单插件卸载删除（删之使他插件密文
  // 全失效）；密文已删即无可解之物。
  function clearPlugin(pluginId) {
    const plain = loadPlain(pluginId);
    const secrets = loadSecrets(pluginId);
    lsSet(LS_CONFIG_PREFIX + pluginId, null);
    lsSet(LS_SECRET_PREFIX + pluginId, null);
    return { pluginId,
      removedPlain: Object.keys(plain).length,
      removedSecrets: Object.keys(secrets).length };
  }
  // ── 首页天气 key 归位（2026-12-28 裁定）：
  // Web 无独立天气页，宿主 key 迁入官方天气
  // 插件配置 secret 字段 qweatherKey /
  // caiyunKey（与 iOS 同键，snake 拼写
  // qweather_key/caiyun_key 双认存量）。
  // 旧明文存储
  // moment_weather_key_<provider> /
  // weatherKey_<provider> 存量迁移：插件
  // secret 已在位则旧键删除（新值优先），
  // 未在位则加密落 secret 后删旧键；加密
  // 失败保留旧键不丢 key（首页链仍可读
  // 旧键兜底，下次再迁）。迁移单点供面板
  // 打开与首页天气拉取共用，key 值不回
  // 调用方、不记日志，只回迁移计数。
  const WEATHER_PLUGIN_ID =
    "app.moment.official.weather";
  const WEATHER_SECRET_FIELDS = [
    { key: "qweatherKey", type: "secret",
      label: "qweatherKey", required: false },
    { key: "caiyunKey", type: "secret",
      label: "caiyunKey", required: false },
  ];
  const weatherManifest = () => ({
    id: WEATHER_PLUGIN_ID,
    config: WEATHER_SECRET_FIELDS });
  function legacyWeatherKey(provider) {
    try {
      if (!global.localStorage) return null;
      const raw = global.localStorage.getItem(
        "moment_weather_key_" + provider)
        || global.localStorage.getItem(
          "weatherKey_" + provider);
      if (!raw) return null;
      const v = raw.startsWith("\"")
        ? JSON.parse(raw) : raw;
      return typeof v === "string" && v.trim()
        ? v.trim() : null;
    } catch (_) { return null; }
  }
  function dropLegacyWeatherKey(provider) {
    try {
      if (!global.localStorage) return;
      global.localStorage.removeItem(
        "moment_weather_key_" + provider);
      global.localStorage.removeItem(
        "weatherKey_" + provider);
    } catch (_) {}
  }
  async function migrateLegacyWeatherKeys() {
    let migrated = 0;
    let superseded = 0;
    const secrets = loadSecrets(WEATHER_PLUGIN_ID);
    for (const [provider, field] of [
        ["qweather", "qweatherKey"],
        ["caiyun", "caiyunKey"]]) {
      const legacy = legacyWeatherKey(provider);
      if (!legacy) continue;
      if (secrets[field]
          || secrets[provider + "_key"]) {
        dropLegacyWeatherKey(provider);
        superseded++;
        continue;
      }
      try {
        await save(weatherManifest(),
          { [field]: legacy });
        dropLegacyWeatherKey(provider);
        migrated++;
      } catch (_) { /* 保留旧键，下次再迁 */ }
    }
    return { migrated, superseded };
  }
  // 首页天气 secret 解析（宿主内部）：先迁
  // 存量，再认 qweatherKey/caiyunKey 与
  // snake 拼写双认；未填回 null（调用方走
  // 部署注入内置链），解密失败亦回 null
  // 不抛（首页天气不因密钥仓损坏整链熄火，
  // Diag 由调用方记来源）。
  async function resolveWeatherSecret(provider) {
    await migrateLegacyWeatherKeys()
      .catch(() => null);
    const field = provider + "Key";
    const snake = provider + "_key";
    const secrets = loadSecrets(WEATHER_PLUGIN_ID);
    const key = secrets[field] ? field
      : secrets[snake] ? snake : null;
    if (key) {
      try {
        return await decryptSecret(secrets[key]);
      } catch (_) { return null; }
    }
    // 迁移未成（加密不可用）时旧明文仍在，
    // 本次拉取认旧键兜底不丢功能。
    return legacyWeatherKey(provider);
  }
  // ── preview 预览声明解释（双端同式）──
  // 数据源 weather/recent/pinned/todo，宿主
  // 快照只读、锁定篇不入源、权限不新增；
  // 声明坏回 null 不显不拒包。版式
  // list/hero/compact 与 widget 声明同名
  // 同义；weather 认 inline/stacked/
  // widgetMedium，非天气 widgetMedium 降级
  // list、天气 list/hero/compact 降级
  // stacked（作者工具严拒错配，宿主宽容）。
  const PREVIEW_FIELDS = {
    weather: ["city", "temp", "condition",
      "high", "low", "hourly"],
    recent: ["title", "excerpt", "detail",
      "count"],
    pinned: ["title", "excerpt", "detail",
      "count"],
    todo: ["title", "detail",
      "count", "checked"] };
  const PREVIEW_LAYOUTS = ["inline", "stacked",
    "widgetMedium", "list", "hero", "compact"];
  function previewDecl(raw) {
    if (!isPlainObj(raw) || raw.version !== 1
        || !Object.hasOwn(PREVIEW_FIELDS,
            raw.source)) return null;
    const keys = ["version", "source", "layout",
      "fields", "status", "empty", "retry"];
    if (Object.keys(raw).some(
        (k) => !keys.includes(k))) return null;
    const layout = raw.layout === undefined
      ? (raw.source === "weather"
          ? "inline" : "list")
      : raw.layout;
    if (!PREVIEW_LAYOUTS.includes(layout))
      return null;
    let fields = raw.source === "weather"
      ? [...PREVIEW_FIELDS.weather]
      : raw.source === "todo"
        ? ["checked", "title", "detail", "count"]
        : ["title", "excerpt", "detail", "count"];
    if (raw.fields !== undefined) {
      if (!Array.isArray(raw.fields)
          || !raw.fields.length
          || new Set(raw.fields).size
            !== raw.fields.length
          || raw.fields.some((f) =>
            !PREVIEW_FIELDS[raw.source]
              .includes(f))) return null;
      fields = [...raw.fields];
    }
    const langKey = (v) => typeof v === "string"
      && v.length <= 80
      && /^bridge\.[A-Za-z0-9_.]+$/.test(v);
    if (raw.empty !== undefined
        && !langKey(raw.empty)) return null;
    const status = {};
    if (raw.status !== undefined) {
      if (!isPlainObj(raw.status)) return null;
      for (const [k, v] of Object.entries(
          raw.status)) {
        if (!["system", "qweather", "caiyun",
              "updated", "stale", "last",
              "customKey", "retry"].includes(k)
            || !langKey(v)) return null;
        status[k] = v;
      }
    }
    if (raw.retry !== undefined
        && typeof raw.retry !== "boolean")
      return null;
    return { source: raw.source, layout, fields,
      status, retry: raw.retry !== false,
      empty: raw.empty || null };
  }
  // 非天气快照行派生（纯函数）：认宿主快照
  // memos 只读，待删/锁定篇不入源（锁定篇
  // 标题不露），种子指南练习待办不入 todo
  // 源（同 iOS 小组件口径）。count 认全集
  // 计数、rows 截 6 行（同 iOS 快照发布）。
  function previewRows(source, memos) {
    const visible = (Array.isArray(memos)
      ? memos : []).filter((m) => m
        && !m.deletedAt && m.locked !== true);
    const textOf = (nodes) => {
      const parts = [];
      const walk = (list) => {
        for (const n of list || []) {
          if (typeof n.text === "string")
            parts.push(n.text);
          if (n.children) walk(n.children);
        }
      };
      walk(nodes);
      return parts.join(" ")
        .replace(/\s+/g, " ").trim();
    };
    const excerptOf = (m) => {
      let s = textOf(m.doc);
      const title = (m.title || "").trim();
      if (title && s.startsWith(title))
        s = s.slice(title.length).trim();
      return s === title ? "" : s.slice(0, 80);
    };
    const byUpdated = (a, b) =>
      String(b.updatedAt || "")
        .localeCompare(String(a.updatedAt || ""));
    if (source === "recent" || source === "pinned") {
      const list = visible.filter((m) =>
        source === "recent" || m.pinned === true)
        .sort(source === "pinned"
          ? (a, b) => String(b.pinnedAt || "")
              .localeCompare(
                String(a.pinnedAt || ""))
              || byUpdated(a, b)
          : byUpdated);
      return { count: list.length,
        rows: list.slice(0, 6).map((m) => ({
          title: m.title || "",
          excerpt: excerptOf(m),
          detail: source === "recent"
            ? String(m.updatedAt || "")
                .slice(0, 10) : "",
          checked: false })) };
    }
    if (source === "todo") {
      const rows = [];
      for (const m of visible) {
        if (m.id === "guide") continue;
        for (const block of m.doc || []) {
          if (!block) continue;
          if (block.type === "todo"
              && !(block.attrs
                && block.attrs.checked)) {
            const title = textOf(block.children);
            if (title) rows.push({ title,
              excerpt: "", detail: "",
              checked: false });
          } else if (block.type === "paragraph") {
            for (const line of textOf(
                block.children).split("\n")) {
              const t = line.trim();
              if (t.startsWith("- [ ] ")
                  && t.slice(6).trim())
                rows.push({
                  title: t.slice(6).trim(),
                  excerpt: "", detail: "",
                  checked: false });
            }
            for (const child of block.children
                || []) {
              const atom = child && child._atom;
              if (atom && atom.type === "todo"
                  && !(atom.attrs
                    && atom.attrs.checked)) {
                const title = textOf(
                  atom.children);
                if (title) rows.push({ title,
                  excerpt: "", detail: "",
                  checked: false });
              }
            }
          }
        }
      }
      return { count: rows.length,
        rows: rows.slice(0, 6) };
    }
    return { count: 0, rows: [] };
  }
  global.MomentPluginConfig = {
    MAX_VALUE_BYTES,
    LS_CONFIG_PREFIX, LS_SECRET_PREFIX,
    WEATHER_PLUGIN_ID, WEATHER_SECRET_FIELDS,
    validateValue, fieldStates, missingRequired,
    layoutSections, evalVisibleWhen, layoutPick,
    LAYOUT_MAX_SECTIONS, LAYOUT_MAX_ROWS,
    scriptGet, scriptHas, save, resolveSecret,
    resolveCredential, reconcile, clearPlugin,
    migrateLegacyWeatherKeys,
    resolveWeatherSecret,
    previewDecl, previewRows, PREVIEW_FIELDS,
  };
})(typeof window !== "undefined" ? window : globalThis);
