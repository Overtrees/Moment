// Moment Web 插件宿主首波（feat/web-plugin-host，
// 2026-12-26 用户裁定开）：按 bridge/contract/
// WEB-HOST.md 同构规格——Worker 沙箱、moment.call
// 同步语义（SharedArrayBuffer + Atomics.wait，
// 需跨源隔离）、manifest Ed25519 验签、声明∩授权
// 权限交集、商店/已安装最小面。
// 工具注册表与 iOS/relay 四方对账（conformance
// 脚本实读本文件 REGISTRY 段）；现行实现 52 件
// （全部生产工具：首波十件 + 工具分发补齐批 +
// 本批剩余 20 件 ops/rescue/settings 写/editor
// 导航/永删/快照恢复 + 宿主四件 plugins_list/
// plugin_config_get/plugins_run/plugins_manage），
// 13 件 testOnly 永不实现、声明即拒；
// ui_drive 四件（清单 69）入注册表+
// hostOnly 与 iOS 对账，Web 未实现
// （不入 implemented，调用回
// tool_unavailable_on_web 不假成功）。Web 本地真形态：OPS 指令/命令/救援/
// 设置状态账落 localStorage，两段提交令牌绑参数
// 哈希 60s 一次性，须宿主执行的动作（清缓存/只
// 读打开/布防/导航/恢复等）以 ops 记录回主线程、
// 无宿主通道如实回 nav_unavailable 等错误码不假
// 成功；snapshot.rescue/ops/settings/editor/
// backupSnapshots 为宿主供数面。events/queue 为
// Web 本地形态（localStorage 落盘、明文事件、无
// relay 加密帧，diag.stream 须 ops 授权），queue
// 入队写面、moment.ui（uiDrive 声明∩grants.ui∩
// hooks.uiDrive）、moment.data 插件隔离区、
// moment.share（share 声明∩本机开关默认开、
// hooks.share 呈现）、moment.attachments
// （attachments 声明∩授权、hooks.attachments
// 面板接真实存储，锁定篇不可读）、moment.net
// （net 声明∩第五维授权默认关∩逐次确认，
// net.js 判定+fetch 传输、hooks.net 呈现
// 确认面）、moment.ai（ai 声明∩独立授权
// 默认关，ai.js 判定+端侧/byok 传输、
// hooks.ai 注入）、moment.config（config
// 声明、脚本只读非密）在位，
// capabilities/bridge_status 如实标注。
(function (global) {
  "use strict";

  // ── 工具注册表（conformance 对账源，勿手改漂移）──
  const REGISTRY = {
    protocolVersion: "2025-06-18",
    apiVersion: "1.4",
    tools: ["bridge_status","app_state","diag_tail","diag_search","export_probe","export_fail_probe","notes_list","notes_search","notes_get","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_get","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","notes_delete_permanent","editor_delete_block","editor_move_block","editor_open","editor_get_state","editor_focus_block","editor_save_now","uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","backup_restore_snapshot","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","export_note","events_subscribe","events_unsubscribe","events_poll","diag_stream_snapshot","queue_list","queue_result","plugins_list","plugin_config_get","plugins_run","plugins_manage","notes_update_meta","backup_snapshots_list","ui_drive_tap","ui_drive_scroll","ui_drive_input","ui_drive_compose","live_style_check"],
    hostOnly: ["plugins_list","plugin_config_get","plugins_run","plugins_manage","ui_drive_tap","ui_drive_scroll","ui_drive_input","ui_drive_compose","live_style_check"],
    write: ["settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","editor_delete_block","editor_move_block","editor_open","editor_focus_block","editor_save_now","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","notes_update_meta"],
    ops: ["ops_refresh","notes_delete_permanent","rescue_try_normal_start","rescue_arm_safe_mode","backup_restore_snapshot","ops_command_issue","ops_command_revoke","rescue_clear_caches","rescue_open_readonly","diag_stream_snapshot","plugins_run","plugins_manage","backup_snapshots_list","live_style_check"],
    testOnly: ["uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","export_probe","export_fail_probe"],
    implemented: ["notes_list","notes_get","export_note","app_state","bridge_status","rescue_status","diag_stream_snapshot","notes_create","editor_insert_block","notes_soft_delete","notes_batch","notes_search","diag_tail","diag_search","editor_update_block","editor_set_block_type","editor_delete_block","editor_move_block","notes_restore_deleted","settings_get","editor_get_state","events_subscribe","events_unsubscribe","events_poll","queue_list","queue_result","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_delete_permanent","editor_open","editor_focus_block","editor_save_now","backup_restore_snapshot","plugins_list","plugin_config_get","plugins_run","plugins_manage","notes_update_meta","backup_snapshots_list"],
    // 以下三集与 iOS BridgeDispatcher 同名集逐字
    // 对账（conformance 实读）：安全模式受限集、
    // 两段提交集、数据写集。分发门认此三集单源，
    // 不在消费处另抄清单。
    safeLimited: ["bridge_status","app_state","diag_tail","diag_search","ops_get_effective","ops_refresh","rescue_status","rescue_try_normal_start","rescue_open_readonly"],
    twoStage: ["notes_delete_permanent","rescue_try_normal_start","rescue_arm_safe_mode","backup_restore_snapshot","uitest_run","ops_command_issue","ops_command_revoke","rescue_clear_caches","rescue_open_readonly","plugins_manage"],
    dataWrite: ["settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","editor_delete_block","editor_move_block","editor_open","editor_focus_block","editor_save_now","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","notes_update_meta","notes_delete_permanent","rescue_arm_safe_mode","backup_restore_snapshot","ops_command_issue","plugins_manage"],
  };
  const LIMITS = { timeoutMs: 5000, maxCalls: 200,
    scriptBytes: 262144, resultBytes: 262144,
    exportBytes: 524288, payloadBytes: 261120,
    // confirm/log 统一语义（双端同值）：confirm
    // 等待不计执行超时、单次上限 180s、单次运行
    // 限 10 次；log 单次运行限速 + 单条截断。
    confirmMaxMs: 180000, confirmMaxPerRun: 10,
    logMaxPerRun: 100, logMaxChars: 512 };
  // 宿主 API 实现版本（capabilities.hostVersion；
  // 与 apiVersion 同步演进，非 App 营销版本）。
  const HOST_VERSION = "1.4";
  const TOOLSET = new Set(REGISTRY.tools);
  const WRITE = new Set(REGISTRY.write);
  const OPS = new Set(REGISTRY.ops);
  const TESTONLY = new Set(REGISTRY.testOnly);
  const IMPLEMENTED = new Set(REGISTRY.implemented);
  const HOST_ONLY = new Set(REGISTRY.hostOnly);
  const SAFE_LIMITED = new Set(REGISTRY.safeLimited);
  const TWO_STAGE = new Set(REGISTRY.twoStage);
  const DATA_WRITE = new Set(REGISTRY.dataWrite);

  function toolLayer(tool) {
    if (WRITE.has(tool)) return "write";
    if (OPS.has(tool)) return "ops";
    return "read";
  }
  function err(code, message) {
    const e = new Error(message || code); e.code = code;
    return e;
  }
  const enc = new TextEncoder();
  const dec = new TextDecoder();
  const hasControl = (s) => [...s].some((c) => {
    const v = c.codePointAt(0);
    return v < 0x20 || v === 0x7f;
  });
  function b64ToBytes(s) {
    const bin = atob(s); const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  }
  async function sha256Hex(bytes) {
    const h = await crypto.subtle.digest("SHA-256", bytes);
    return [...new Uint8Array(h)]
      .map((b) => b.toString(16).padStart(2, "0")).join("");
  }
  // 规范 JSON（键排序，与 iOS BridgeCanonical 同口径）
  function canonical(v) {
    if (v === null || typeof v !== "object")
      return JSON.stringify(v);
    if (Array.isArray(v))
      return "[" + v.map(canonical).join(",") + "]";
    return "{" + Object.keys(v).sort().map((k) =>
      JSON.stringify(k) + ":" + canonical(v[k])).join(",") + "}";
  }
  async function docHashOf(memo) {
    return sha256Hex(enc.encode(canonical(memo)));
  }
  // ── 字节守卫与分块（一期契约）──
  function jsonBytes(v) {
    return enc.encode(JSON.stringify(v)).length;
  }
  // UTF-8 字节分片：offset 须落在码点边界，
  // 切片尾不拆码点；回 {text,returnedBytes,
  // nextOffset|null}，非法偏移抛 invalid_params。
  function utf8Slice(str, offset, maxBytes) {
    const bytes = enc.encode(str);
    if (!Number.isInteger(offset) || offset < 0
        || offset > bytes.length)
      throw err("invalid_params",
        "offset out of range: " + offset);
    if (offset > 0 && offset < bytes.length
        && (bytes[offset] & 0xc0) === 0x80)
      throw err("invalid_params",
        "offset inside a UTF-8 code point: " + offset);
    let end = Math.min(bytes.length, offset + maxBytes);
    while (end > offset && end < bytes.length
        && (bytes[end] & 0xc0) === 0x80) end--;
    return { text: dec.decode(bytes.subarray(offset, end)),
      returnedBytes: end - offset,
      nextOffset: end < bytes.length ? end : null,
      totalBytes: bytes.length };
  }
  function parseChunkArgs(args) {
    const hasMax = args.maxBytes !== undefined;
    const hasOff = args.offset !== undefined;
    if (!hasMax && !hasOff) return null;
    const maxBytes = hasMax ? args.maxBytes : 131072;
    if (!Number.isInteger(maxBytes)
        || maxBytes < 1024 || maxBytes > 262144)
      throw err("invalid_params",
        "maxBytes must be an integer 1024...262144");
    const offset = hasOff ? args.offset : 0;
    if (!Number.isInteger(offset) || offset < 0)
      throw err("invalid_params",
        "offset must be an integer >= 0");
    return { offset, maxBytes };
  }

  // ── config 声明（二期契约段）──
  // manifest 可选 config 数组 ≤32 项，本文件
  // 做声明校验与 schema 哈希进签名载荷；
  // 宿主原生渲染/密钥存储/脚本面认
  // config.js（MomentPluginConfig 先于本
  // 文件装载，features.config 认模块在位）。
  // 校验与
  // 规范形与 iOS/作者工具 sign-plugin.mjs 同式：
  // 不合规整包拒 invalid_params。规范形按 key
  // 排序，每行 key|type|label|required(1/0)|
  // options 以 \u001f 连接或 -|default 在位回
  // =规范值、缺省回 -（防 text default "-"
  // 与缺省撞形），行以 \n 连接；default 原文、
  // 布尔 true/false、number 最短十进制
  // （String(n)）。schema 哈希 =
  // sha256(规范形 UTF-8) 小写 hex。规范形
  // 以 |、\u001f、\n 分隔，故 label/options
  // 与 text/select 的 default 字符串值一律
  // 禁含 | 与控制字符（<0x20、0x7f），防
  // 不同 schema 撞同一规范形；三端同式
  // 同回 invalid_params。
  // 可选 min/max/placeholder（2026-12-28
  // 天气根治，与 iOS 同形）：min/max 仅
  // number、有限且 min≤max，default 在位
  // 须落范围内；placeholder 仅
  // text/number/secret、≤80 字且禁分隔符。
  // 规范形只在字段带新键任一时行尾追加
  // |min=<n或->|max=<n或->|ph=<text或->
  // 三段齐追加，存量包规范形逐字节不变、
  // 签名不破。天气宿主托管 secret 键
  // qweatherKey/caiyunKey 由 manifest 声明，
  // 为 key 形态唯一例外（仅 secret 型，与
  // iOS/作者工具同口径），余 key 恒小写式。
  const CONFIG_TYPES = ["text", "secret", "number",
    "boolean", "select"];
  const CONFIG_KEYS = ["key", "type", "label",
    "required", "options", "default",
    "min", "max", "placeholder"];
  const hasCanonicalSeparator = (s) =>
    hasControl(s) || s.includes("|");
  function validateConfig(raw) {
    const bad = () => {
      throw err("invalid_params",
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
  // ── 三期声明（命令位/触发/AI 契约段）──
  // manifest 可选 contributes.commands /
  // triggers / ai，规格真源 bridge/contract/
  // PHASE3.md。本段做声明校验、规范形哈希
  // 进签名载荷 p3 段与索引对账；触发启用段
  // （调度/运行账/确认策略/预授权动作类）认
  // triggers.js，features.triggers 随模块在
  // 位翻开；AI 启用段认 ai.js（独立授权+
  // 提供商注入+用量账），features.ai 认声
  // 明∩授权；命令位四位双端已启用
  // （commands.js 判定单源，features 认
  // 声明∩授权），存
  // 量包零行为变更。校验与规范形
  // 与 iOS/作者工具 sign-plugin.mjs 同式：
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
      throw err("invalid_params",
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
  // 同步 SHA-256（config/p3 规范形哈希用）：
  // signaturePayload 是同步导出面（conformance
  // 与面板同读），crypto.subtle 只有异步面，
  // 载荷函数改异步会破同步契约并与 iOS/作者
  // 工具的同步载荷分叉；输入为 ≤32 字段小
  // 载荷，纯 JS 同步实现保三端同式。正确性
  // 以自验向量对 node:crypto 对账（空串语义
  // 外的多块/填充边界/Unicode 规范形）。
  function sha256HexSync(bytes) {
    const K = [
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
      0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
      0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
      0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
      0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
      0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2];
    let h0 = 0x6a09e667, h1 = 0xbb67ae85;
    let h2 = 0x3c6ef372, h3 = 0xa54ff53a;
    let h4 = 0x510e527f, h5 = 0x9b05688c;
    let h6 = 0x1f83d9ab, h7 = 0x5be0cd19;
    const bitLen = bytes.length * 8;
    const padded = new Uint8Array(
      ((bytes.length + 9 + 63) >> 6) << 6);
    padded.set(bytes);
    padded[bytes.length] = 0x80;
    const dv = new DataView(padded.buffer);
    dv.setUint32(padded.length - 4, bitLen >>> 0);
    dv.setUint32(padded.length - 8,
      Math.floor(bitLen / 4294967296));
    const w = new Uint32Array(64);
    const rotr = (x, n) => (x >>> n) | (x << (32 - n));
    for (let off = 0; off < padded.length; off += 64) {
      for (let i = 0; i < 16; i++)
        w[i] = dv.getUint32(off + i * 4);
      for (let i = 16; i < 64; i++) {
        const s0 = rotr(w[i - 15], 7)
          ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        const s1 = rotr(w[i - 2], 17)
          ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) | 0;
      }
      let a = h0, b = h1, c = h2, d = h3;
      let e = h4, f = h5, g = h6, h = h7;
      for (let i = 0; i < 64; i++) {
        const t1 = (h + (rotr(e, 6) ^ rotr(e, 11)
            ^ rotr(e, 25)) + ((e & f) ^ (~e & g))
          + K[i] + w[i]) | 0;
        const t2 = ((rotr(a, 2) ^ rotr(a, 13)
            ^ rotr(a, 22))
          + ((a & b) ^ (a & c) ^ (b & c))) | 0;
        h = g; g = f; f = e; e = (d + t1) | 0;
        d = c; c = b; b = a; a = (t1 + t2) | 0;
      }
      h0 = (h0 + a) | 0; h1 = (h1 + b) | 0;
      h2 = (h2 + c) | 0; h3 = (h3 + d) | 0;
      h4 = (h4 + e) | 0; h5 = (h5 + f) | 0;
      h6 = (h6 + g) | 0; h7 = (h7 + h) | 0;
    }
    return [h0, h1, h2, h3, h4, h5, h6, h7]
      .map((x) => (x >>> 0).toString(16)
        .padStart(8, "0")).join("");
  }

  // ── 包解析与验签 ──
  // 与 iOS BridgePluginPackageParser 同口径同回码
  // （conformance 行为锁逐项负对照）：字段完整性、
  // 控制字符禁入、id 字符集、apiVersion 主版本、
  // uiDrive/network/share/attachments/icon/
  // config 值域、
  // 正文非空。未签名
  // 包可解析（publicKey/signature 空），验签面
  // 回 plugin_signature_required，不降级放行。
  function parsePackage(source) {
    if (typeof source !== "string"
        || enc.encode(source).length > LIMITS.scriptBytes)
      throw err("plugin_script_too_large");
    const close = source.indexOf("*/");
    if (!source.startsWith("/* moment-plugin") || close < 0)
      throw err("invalid_params",
        "plugin manifest header missing");
    const header = source.slice(0, close);
    let manifest;
    try {
      manifest = JSON.parse(header.slice(
        header.indexOf("{"), header.lastIndexOf("}") + 1));
    } catch (_) {
      throw err("invalid_params",
        "plugin manifest json invalid");
    }
    if (!manifest || typeof manifest !== "object"
        || Array.isArray(manifest))
      throw err("invalid_params",
        "plugin manifest json invalid");
    const str = (k) => typeof manifest[k] === "string"
      ? manifest[k] : "";
    const strList = (k) => Array.isArray(manifest[k])
      ? manifest[k].filter((x) => typeof x === "string")
      : [];
    manifest = { ...manifest,
      id: str("id"), name: str("name"),
      version: str("version"),
      apiVersion: str("apiVersion"),
      author: str("author"),
      publicKey: str("publicKey"),
      signature: str("signature"),
      hasLegacySecondSignature:
        manifest.signatureV2 !== undefined,
      tools: strList("tools"),
      uiDrive: strList("uiDrive"),
      network: strList("network"),
      share: strList("share") };
    // net 声明（二期线 B）：判定认 net.js 单源
    // （MomentPluginNet 先于本文件装载）；模块
    // 缺席而声明在位整包拒（fail-closed，旧
    // 宿主不静默忽略声明放行，NET.md §2）。
    const netDecl = global.MomentPluginNet
      ? global.MomentPluginNet
          .validateDeclaration(manifest)
      : (manifest.net === undefined
          || manifest.net === null
        ? { ok: true, entries: [] }
        : { ok: false, entries: [] });
    if (!netDecl.ok)
      throw err("invalid_params",
        "plugin net declaration invalid");
    manifest.net = netDecl.entries;
    const fields = [manifest.id, manifest.name,
      manifest.version, manifest.apiVersion,
      manifest.author];
    if (fields.some((f) => !f || hasControl(f))
        || manifest.tools.length === 0
        || !/^[\p{L}\p{N}._-]+$/u.test(manifest.id))
      throw err("invalid_params",
        "plugin manifest fields invalid");
    if (!/^\d+\.\d+\.\d+$/.test(manifest.version))
      throw err("invalid_params",
        "plugin version not semver");
    if (manifest.apiVersion.split(".")[0]
        !== REGISTRY.apiVersion.split(".")[0])
      throw err("plugin_api_incompatible",
        "plugin apiVersion " + manifest.apiVersion
        + " not supported by host "
        + REGISTRY.apiVersion);
    if (manifest.uiDrive.some(
        (u) => !["tap","scroll","input","compose"].includes(u)))
      throw err("invalid_params",
        "plugin uiDrive capability unknown");
    if (manifest.network.some((d) =>
        !/^[a-z0-9-]+(\.[a-z0-9-]+)+$/.test(d)))
      throw err("invalid_params",
        "plugin network domain invalid");
    // share 值域：text/url 子集且无重复（重复使
    // 签名段与解析集分叉），与 iOS parse /
    // share.js validateManifest 同回码。
    if (manifest.share.some((k) =>
        !["text", "url"].includes(k))
        || new Set(manifest.share).size
            !== manifest.share.length)
      throw err("invalid_params",
        "plugin share declaration invalid");
    // attachments 声明只认布尔（true 进签名
    // att 段；非布尔整包拒不静默归一）。
    if (manifest.attachments !== undefined
        && typeof manifest.attachments !== "boolean")
      throw err("invalid_params",
        "plugin attachments declaration invalid");
    manifest.attachments =
      manifest.attachments === true;
    const icon = manifest.icon
      && typeof manifest.icon === "object"
      ? manifest.icon : null;
    const iconSymbol = icon
      && typeof icon.symbol === "string"
      ? icon.symbol : "";
    const iconTint = icon
      && typeof icon.tint === "string" ? icon.tint : "";
    if ((iconSymbol === "") !== (iconTint === "")
        || !/^[a-z0-9.]*$/.test(iconSymbol)
        || (iconTint !== "" && !["ops","diag","create",
            "connector"].includes(iconTint)))
      throw err("invalid_params",
        "plugin icon declaration invalid");
    manifest.icon = iconSymbol
      ? { symbol: iconSymbol, tint: iconTint } : null;
    manifest.config = validateConfig(manifest.config);
    // configLayout 原文保留（签名 cfgL 段覆
    // 盖、解释器宽容降级），解析面不校验不
    // 拒包，结构坏回字段序渲染。
    // 三期声明校验（命令位/触发/AI）：只校验
    // 不回填规范形（manifest 保作者原文，签名
    // p3 段与索引对账各自规范化同认一式）；
    // 启用段 features 各认其面（见
    // PHASE3.md 分段开关）。
    validatePhase3(manifest);
    const body = source.slice(close + 2);
    if (!body.trim())
      throw err("invalid_params", "plugin body empty");
    return { manifest, body };
  }
  // configLayout 签名段（三端同式）：声明
  // 在位（非 null/undefined，不论结构好坏）
  // 即进载荷，值为 sha256(规范 JSON) 小写
  // hex；规范 JSON 认本文件 canonical 单源
  // （递归键排序、数组保序、键值无空格、
  // 数字 JS 式）。规范化先行同作者工具
  // sign-plugin.mjs：section collapsed 仅
  // true 入形（false 与缺省同形），余键
  // 原样入形。结构坏只在解释器降级回字段
  // 序（config.js layoutSections），签名
  // 覆盖不拒包。
  function configLayoutHash(layout) {
    let norm = layout;
    if (layout && typeof layout === "object"
        && !Array.isArray(layout)
        && Array.isArray(layout.sections))
      norm = { ...layout,
        sections: layout.sections.map((s) => {
          if (!s || typeof s !== "object"
              || Array.isArray(s)
              || s.collapsed === true) return s;
          const { collapsed, ...rest } = s;
          return rest;
        }) };
    return sha256HexSync(
      enc.encode(canonical(norm)));
  }
  // 签名载荷与 iOS signingPayload / 作者工具
  // sign-plugin.mjs 逐字同式：ui/net/share/
  // cfg/cfgL/cardL/expT/att/p3/icon/net2 段非空才追加
  // （cfg 在 share 后、值为 config schema
  // 哈希；cfgL 紧随 cfg 后、值为
  // configLayout 规范 JSON 哈希，config 缺
  // 席而 layout 在位时 cfgL 仍占此位；att
  // 在 cfgL 后，attachments:true
  // 追加 att:1；p3 在 att 后 icon 前、值为
  // 三期声明规范形哈希；net2 为
  // manifest.net 声明规范段、在 icon 后尾
  // 换行前，NET.md §2）；config/attachments/
  // 三期声明/net 全缺省时载荷逐字节不变。
  // 缺段即全件带 icon 插件
  // 验签必拒（2026-12-27 一致共享审计定因，
  // conformance 以 Web 验签实跑索引全件锁此）。
  // 单签名全载荷（2026-12-28 退役双签名）：
  // signaturePayload 含 cfgL，signature 认此，
  // 唯一签名路。
  function signaturePayload(manifest, body) {
    // config 先校验再规范形哈希：绕过
    // parsePackage 直调本函数的不合规声明
    // 同样整包拒，不产出 undefined 规范形。
    const config = validateConfig(manifest.config);
    // net2 段认 net.js 单源；声明在位而模块
    // 缺席拒产载荷（不静默漏段验签放行）。
    let netSegment = "";
    if (manifest.net !== undefined
        && manifest.net !== null
        && !(Array.isArray(manifest.net)
            && manifest.net.length === 0)) {
      if (!global.MomentPluginNet)
        throw err("invalid_params",
          "plugin net declaration invalid");
      netSegment = global.MomentPluginNet
        .signatureSegment(manifest);
    }
    const phase3 = validatePhase3(manifest);
    const phase3Rows = phase3Canonical(phase3);
    const head = ["moment-plugin-v1", manifest.id,
      manifest.name, manifest.version, manifest.apiVersion,
      manifest.author, manifest.publicKey,
      [...manifest.tools].sort().join(",")].join("\n")
      + ((manifest.uiDrive || []).length
        ? "\nui:" + [...manifest.uiDrive].sort().join(",")
        : "")
      + ((manifest.network || []).length
        ? "\nnet:" + [...manifest.network].sort().join(",")
        : "")
      + ((manifest.share || []).length
        ? "\nshare:" + [...manifest.share].sort().join(",")
        : "")
      + (config.length
        ? "\ncfg:" + sha256HexSync(
            enc.encode(configCanonical(config)))
        : "")
      + (manifest.configLayout !== undefined
            && manifest.configLayout !== null
        ? "\ncfgL:" + configLayoutHash(
            manifest.configLayout)
        : "")
      + (manifest.cardLayout !== undefined
            && manifest.cardLayout !== null
        ? "\ncardL:" + sha256HexSync(enc.encode(
            canonical(manifest.cardLayout)))
        : "")
      + (manifest.themeLayout !== undefined
            && manifest.themeLayout !== null
        ? "\nthemeL:" + sha256HexSync(enc.encode(
            canonical(manifest.themeLayout)))
        : "")
      + (manifest.noteCardLayout !== undefined
            && manifest.noteCardLayout !== null
        ? "\nnoteL:" + sha256HexSync(enc.encode(
            canonical(manifest.noteCardLayout)))
        : "")
      + (manifest.exportTheme !== undefined
            && manifest.exportTheme !== null
        ? "\nexpT:" + sha256HexSync(enc.encode(
            canonical(manifest.exportTheme)))
        : "")
      + (manifest.iconPack !== undefined
            && manifest.iconPack !== null
        ? "\niconP:" + sha256HexSync(enc.encode(
            canonical(manifest.iconPack)))
        : "")
      + (manifest.blockLayout !== undefined
            && manifest.blockLayout !== null
        ? "\nblockL:" + sha256HexSync(enc.encode(
            canonical(manifest.blockLayout)))
        : "")
      + (manifest.liveOps !== undefined
            && manifest.liveOps !== null
        ? "\nlive:" + sha256HexSync(enc.encode(
            canonical(manifest.liveOps)))
        : "")
      + (manifest.preview !== undefined
            && manifest.preview !== null
        ? "\nprev:" + sha256HexSync(enc.encode(
            canonical(manifest.preview)))
        : "")
      + (manifest.widget !== undefined
            && manifest.widget !== null
        ? "\nwid:" + sha256HexSync(enc.encode(
            canonical(manifest.widget)))
        : "")
      + (manifest.attachments === true
        ? "\natt:1" : "")
      + (manifest.notify === true
        ? "\nntf:1" : "")
      + (phase3Rows
        ? "\np3:" + sha256HexSync(
            enc.encode(phase3Rows))
        : "")
      + (manifest.icon
        ? "\nicon=" + manifest.icon.symbol + ":"
            + manifest.icon.tint
        : "")
      + netSegment + "\n";
    const hb = enc.encode(head); const bb = enc.encode(body);
    const out = new Uint8Array(hb.length + bb.length);
    out.set(hb); out.set(bb, hb.length);
    return out;
  }
  // 开发模式（插件页已安装组下方开关）开启时
  // 未签名包放行并由面板常驻标记；默认（无
  // opts/关）恒拒，已签名包恒验签不降级。
  // 单签判定：signature 认全载荷（含 cfgL）；
  // 残留第二签名段拒（旧双签包不混入）。
  async function verifyPackage(pkg, opts) {
    const m = pkg.manifest;
    if (!m.publicKey || !m.signature) {
      if (opts && opts.allowUnsigned) return;
      throw err("plugin_signature_required",
        "unsigned plugin requires developer mode");
    }
    if (m.hasLegacySecondSignature
        || m.signatureV2 !== undefined)
      throw err("plugin_signature_invalid",
        "plugin signature verification failed");
    let pub, sig;
    try {
      pub = b64ToBytes(m.publicKey);
      sig = b64ToBytes(m.signature);
    } catch (_) {
      throw err("plugin_signature_invalid",
        "plugin public key or signature malformed");
    }
    if (pub.length !== 32 || sig.length !== 64)
      throw err("plugin_signature_invalid",
        "plugin public key or signature malformed");
    // 载荷在 crypto try 外算：config 不合规的
    // invalid_params 不被掩成验签失败回码。
    const fullBytes = signaturePayload(m, pkg.body);
    let ok = false;
    try {
      const key = await crypto.subtle.importKey("raw",
        pub, { name: "Ed25519" }, false, ["verify"]);
      ok = await crypto.subtle.verify("Ed25519", key,
        sig, fullBytes);
    } catch (_) { ok = false; }
    if (!ok)
      throw err("plugin_signature_invalid",
        "plugin signature verification failed");
    return true;
  }
  // 声明校验：未知/测试专用逐项点名拒绝；超授权不
  // 拒装（权限跟随授权口径），运行时 scope 门拒。
  function declarationCheck(manifest) {
    const bad = [];
    for (const t of manifest.tools || []) {
      if (!TOOLSET.has(t)) bad.push(t + ":unknown_tool");
      else if (TESTONLY.has(t)) bad.push(t + ":test_only_tool");
      else if (HOST_ONLY.has(t))
        bad.push(t + ":host_only_tool");
    }
    for (const u of manifest.uiDrive || [])
      if (!["tap","scroll","input","compose"].includes(u))
        bad.push("uiDrive:" + u);
    // network 域值域与 icon 值域同 iOS 解析：
    // 小写域名形态、symbol 字符集 + tint 分类集，
    // 半声明（只给一字段）拒，不静默回落。
    for (const d of manifest.network || [])
      if (!/^[a-z0-9-]+(\.[a-z0-9-]+)+$/.test(d))
        bad.push("network:" + d);
    // share 值域同 parsePackage（绕解析构造的
    // manifest 在运行门同拒，不静默放行）。
    // net 声明同 parsePackage（绕解析构造的
    // manifest 在运行门同拒；模块缺席而声明
    // 在位同拒，不静默放行）。
    if (manifest.net !== undefined
        && manifest.net !== null
        && !(Array.isArray(manifest.net)
            && manifest.net.length === 0)
        && (!global.MomentPluginNet
            || !global.MomentPluginNet
                .validateDeclaration(manifest).ok))
      bad.push("net:invalid");
    const shareDecl = manifest.share || [];
    if (!Array.isArray(shareDecl)
        || shareDecl.some((k) =>
            !["text", "url"].includes(k))
        || new Set(shareDecl).size !== shareDecl.length)
      bad.push("share:invalid");
    // config 声明同 parsePackage（绕解析
    // 构造的 manifest 在运行门同拒）。
    try { validateConfig(manifest.config); }
    catch (_) { bad.push("config:invalid"); }
    if (manifest.attachments !== undefined
        && typeof manifest.attachments !== "boolean")
      bad.push("attachments:invalid");
    // 三期声明值域同 parsePackage（绕解析构造
    // 的 manifest 在运行门同拒）。
    try { validatePhase3(manifest); }
    catch (_) { bad.push("phase3:invalid"); }
    if (manifest.icon !== undefined
        && manifest.icon !== null) {
      const icon = manifest.icon;
      if (typeof icon !== "object"
          || !/^[a-z0-9.]+$/.test(icon.symbol || "")
          || !["ops","diag","create","connector"]
              .includes(icon.tint))
        bad.push("icon:invalid");
    }
    if (bad.length)
      throw err("plugin_declaration_rejected", bad.join(", "));
    return true;
  }
  // 有效集 = 声明 ∩ 配对授权（四层同门，read
  // 亦须 grants.read：未配对 grants 全假、只读
  // 工具亦拒，与 iOS callableTools 同口径）
  // ∩ 本端真实现集；测试专用永不入集、声明去重。
  // capabilities.tools 只回此集，不虚报。
  function effectiveTools(manifest, grants) {
    grants = grants || {};
    return [...new Set(manifest.tools || [])]
      .filter((t) => TOOLSET.has(t) && !TESTONLY.has(t)
        && !HOST_ONLY.has(t)
        && IMPLEMENTED.has(t)
        && grants[toolLayer(t)] === true)
      .sort();
  }
  // capabilities 单点（Worker 注入与 conformance
  // 同读此函数）：hostVersion/features/limits
  // 加性扩展，缺面回 false 不缺键；tools 只回真
  // 可调集（声明∩授权∩实现），declaredTools 回
  // 声明全集供插件自查差集；layers 按层拆有效集。
  function capabilities(manifest, grants, hooks) {
    grants = grants || {}; hooks = hooks || {};
    const tools = effectiveTools(manifest, grants);
    const layers = { read: [], write: [], ops: [] };
    for (const t of tools) layers[toolLayer(t)].push(t);
    const uiDeclared = [...(manifest.uiDrive || [])];
    const uiUsable = grants.ui === true
      && uiDeclared.length > 0
      && typeof hooks.uiDrive === "function";
    // features.share 认本机开关（hooks.shareEnabled，
    // 面板认 localStorage 默认开，同 iOS
    // BridgePluginShare.enabled）∩ share 声明非空
    // ∩ hooks.share 呈现钩子在位；缺一回 false
    // 不虚报（capabilitiesFor 无钩子恒 false）。
    const shareUsable = hooks.shareEnabled === true
      && (manifest.share || []).length > 0
      && typeof hooks.share === "function";
    // features.config 认 config.js 模块在位
    // （渲染/密钥存储/脚本面齐备，二期实现
    // 段）；模块缺席恒 false 不虚报。
    const configUsable =
      !!global.MomentPluginConfig;
    // features.net 认分段开关全开（net.js
    // SEGMENTS，本批翻开）∩ hooks.net 传输钩
    // 子在位；授权/声明另行如实回 grants.net
    // 与 net 对象，不以授权冒充能力（NET.md
    // §6）。模块/钩子缺席恒 false 不虚报。
    const netMod = global.MomentPluginNet;
    const netCap = netMod
      ? netMod.capability({ manifest,
          platform: "web",
          grants: hooks.netGrants || {},
          segments: netMod.SEGMENTS })
      : null;
    const netUsable = !!(netCap
      && netCap.featuresNet
      && typeof hooks.net === "function");
    // features.attachments 认声明∩面板钩子
    // （276 Web 启用；iOS 未注入恒 false 如实
    // 分端）；逐 op 授权/锁定门在注册表核。
    const attUsable = manifest.attachments === true
      && typeof hooks.attachments === "function";
    // features.commands 认声明（本端可达位
    // slash）∩逐插件授权（默认关，commands.js
    // 单点判定）；模块缺席恒 false 不虚报。
    const cmdMod = global.MomentPluginCommands;
    const cmdCap = cmdMod
      ? cmdMod.capability(manifest,
          hooks.commandGrant)
      : null;
    // features.triggers 认 triggers.js 调度模
    // 块在位（schedule/event 翻开、shortcut 本
    // 端恒关，形态 catch-up-on-open 如实标注，
    // PHASE3 §6）；授权另回 triggers.granted，
    // 不以声明/授权冒充能力。模块缺席恒 false。
    const trgMod = global.MomentPluginTriggers;
    const trgCap = trgMod
      ? trgMod.capability(manifest,
          hooks.triggerStore || null)
      : null;
    // features.ai 认 ai.js 分段全开 ∩ 声明
    // ∩ 独立授权（默认关、绑声明指纹）∩
    // hooks.ai 注入钩子在位；缺一回 false
    // 不虚报（capabilitiesFor 无钩子恒
    // false）。授权/用量另回 ai 对象。
    const aiMod = global.MomentPluginAI;
    const aiCap = aiMod
      ? aiMod.capability({ manifest,
          platform: "web",
          grant: hooks.aiGrant
            || aiMod.loadGrant(manifest.id),
          usage: aiMod.loadUsage(manifest.id),
          segments: aiMod.SEGMENTS })
      : null;
    const aiUsable = !!(aiCap
      && aiCap.featuresAi
      && typeof hooks.ai === "function");
    return {
      apiVersion: REGISTRY.apiVersion,
      hostVersion: HOST_VERSION,
      platform: "web",
      transport: "web-local",
      tools,
      declaredTools: [...(manifest.tools || [])].sort(),
      layers,
      grants: { read: grants.read === true,
        write: grants.write === true,
        ops: grants.ops === true,
        ui: grants.ui === true,
        net: !!(netCap && netCap.grantsNet),
        ai: !!(aiCap && aiCap.grantsAi),
        commands: !!(cmdCap
          && cmdCap.commands.granted) },
      timeoutSeconds: LIMITS.timeoutMs / 1000,
      maxCalls: LIMITS.maxCalls,
      limits: { timeoutMs: LIMITS.timeoutMs,
        maxCalls: LIMITS.maxCalls,
        scriptBytes: LIMITS.scriptBytes,
        resultBytes: LIMITS.resultBytes,
        exportBytes: LIMITS.exportBytes,
        payloadBytes: LIMITS.payloadBytes,
        dataQuotaBytes: DATA_QUOTA_BYTES,
        dataMaxKeys: DATA_MAX_KEYS,
        dataValueBytes: DATA_VALUE_BYTES,
        queuePendingMax: QUEUE_PENDING_MAX,
        eventQueueCap: EVENT_QUEUE_CAP,
        confirmMaxMs: LIMITS.confirmMaxMs,
        confirmMaxPerRun: LIMITS.confirmMaxPerRun,
        logMaxPerRun: LIMITS.logMaxPerRun,
        logMaxChars: LIMITS.logMaxChars,
        attachmentChunkBytes: 65536,
        attachmentMaxBytes: 33554432,
        attachmentHandleTtlMs: 300000,
        attachmentMaxHandles: 16,
        attachmentMaxUploads: 4 },
      features: { call: true, confirm: true, log: true,
        uiDrive: uiUsable, data: true, events: true,
        queue: true, queueDrain: true,
        net: netUsable, share: shareUsable,
        config: configUsable,
        ai: aiUsable,
        commands: !!(cmdCap
          && cmdCap.featuresCommands),
        triggers: !!(trgCap
          && trgCap.featuresTriggers),
        attachments: attUsable },
      uiDrive: grants.ui === true ? uiDeclared : [],
      commands: cmdCap ? cmdCap.commands : {
        placements: [], declared: [],
        granted: false },
      triggers: trgCap ? trgCap.triggers : {
        form: "catch-up-on-open", schedule: false,
        event: false, shortcut: false,
        declared: [], granted: false,
        ledgerPersistent: false,
        policies: ["skip", "defer",
          "preauthorized"],
        deferExpireMs: 86400000 },
      net: netCap ? netCap.net : {
        declared: [], grantedHosts: [],
        confirmPolicy: "always",
        transport: "browser-fetch", cors: "browser",
        limits: { requestBodyBytes: 262144,
          responseBodyBytes: 262144,
          timeoutMs: 15000, maxRequestsPerRun: 20 } },
      ai: aiCap ? aiCap.ai : {
        declaredModes: [], grantedModes: [],
        host: null, model: null,
        credentialSlot: null, dailyLimit: 100,
        usageToday: null, onDeviceAvailable: null,
        limits: { promptBytes: 32768,
          systemBytes: 8192,
          maxOutputTokens: 4096, maxPerRun: 5,
          timeoutMs: 120000 } },
      implementedTools: [...IMPLEMENTED].sort(),
      events: { transport: "web-local", sealed: false,
        topics: [...EVENT_TOPICS],
        queueCap: EVENT_QUEUE_CAP, poll: true },
      queue: { transport: "web-local", enqueue: true,
        drain: true, sealedAtRest: true,
        pendingMax: QUEUE_PENDING_MAX,
        ttlMinMs: QUEUE_TTL_MIN_MS,
        ttlMaxMs: QUEUE_TTL_MAX_MS,
        ttlDefaultMs: QUEUE_TTL_DEFAULT_MS },
      data: { namespace: "plugin",
        quotaBytes: DATA_QUOTA_BYTES,
        maxKeys: DATA_MAX_KEYS,
        valueBytes: DATA_VALUE_BYTES },
    };
  }

  // 索引条目全字段对账单点（面板安装链与
  // conformance 共用）：条目与 manifest 共有字段
  // 逐项比（集合字段排序比、icon 逐字段比），
  // 条目内五语 zh-CN 与本体一致性同查。回不一
  // 致字段名数组，空 = 全对账通过。description
  // 为索引独有展示字段、无 manifest 对应物，
  // 只查其 i18n 自洽，不冒充双源对账。
  function indexEntryMismatch(entry, manifest) {
    const bad = [];
    const e = entry || {}; const m = manifest || {};
    for (const f of ["id", "name", "version",
        "apiVersion", "author", "publicKey"])
      if (e[f] !== m[f]) bad.push(f);
    const setEq = (a, b) => JSON.stringify(
      [...(a || [])].sort())
      === JSON.stringify([...(b || [])].sort());
    if (!setEq(e.tools, m.tools)) bad.push("tools");
    if (!setEq(e.uiDrive, m.uiDrive)) bad.push("uiDrive");
    if (!setEq(e.network, m.network)) bad.push("network");
    if (!setEq(e.share, m.share)) bad.push("share");
    // net 条目对账认规范段同式（条目与
    // manifest 声明逐字段同集才过；任一侧
    // 声明坏形态亦点名，不静默回落）。
    const netSegOf = (x) => {
      if (!global.MomentPluginNet) return "absent";
      try {
        return global.MomentPluginNet
          .signatureSegment(x || {});
      } catch (_) { return "invalid"; }
    };
    if (netSegOf(e) !== netSegOf(m)) bad.push("net");
    if ((e.attachments === true)
        !== (m.attachments === true))
      bad.push("attachments");
    // 三期声明对账认规范形：条目与 manifest
    // 任一面不合规或规范形不等即点名该面
    // （声明序/集合序差异不误报）。
    const p3Of = (x, isEntry) => {
      try {
        return phase3Canonical(validatePhase3(x,
          isEntry ? { indexEntry: true } : null));
      } catch (_) { return null; }
    };
    const p3Entry = p3Of(e, true);
    const p3Man = p3Of(m, false);
    if (p3Entry === null || p3Man === null
        || p3Entry !== p3Man) {
      const rowsOf = (x, prefix, isEntry) => {
        try {
          return phase3Canonical(validatePhase3(x,
              isEntry ? { indexEntry: true } : null))
            .split("\n")
            .filter((r) => r.startsWith(prefix))
            .join("\n");
        } catch (_) { return null; }
      };
      if (rowsOf(e, "cmd|", true)
          !== rowsOf(m, "cmd|", false))
        bad.push("contributes");
      if (rowsOf(e, "trg|", true)
          !== rowsOf(m, "trg|", false))
        bad.push("triggers");
      if (rowsOf(e, "ai|", true)
          !== rowsOf(m, "ai|", false))
        bad.push("ai");
    }
    const ei = e.icon || null; const mi = m.icon || null;
    if ((ei === null) !== (mi === null)
        || (ei && (ei.symbol !== mi.symbol
            || ei.tint !== mi.tint)))
      bad.push("icon");
    // iconPack 条目镜像认规范 JSON 对账
    // （键序无关；一侧缺席即漂移，同
    // conformance 口径）。
    const iconPackOf = (x) => x.iconPack
      === undefined ? null
      : canonical(x.iconPack);
    if (iconPackOf(e) !== iconPackOf(m))
      bad.push("iconPack");
    if (e.nameI18n
        && e.nameI18n["zh-CN"] !== e.name)
      bad.push("nameI18n");
    if (e.descriptionI18n
        && e.descriptionI18n["zh-CN"] !== e.description)
      bad.push("descriptionI18n");
    return bad;
  }
  // 安全面注册表（uiDrive 不可驱动面单源）：
  // 安装/配对/吊销/配置/分享/网络确认/锁定面
  // 以 data-safety=moment.safety.<id> 标记
  // DOM，驱动钩子命中即拒（plugin_host.rs）；
  // 确认面为自研弹窗 DOM（data-safety=
  // moment.safety.confirm），驱动命中即拒。
  // conformance
  // 静态扫描标记在位。锁定验证面整面标记，
  // 界面操控不得代点验证面（与 iOS 同 id）。
  const SAFETY_SURFACES = [
    { id: "install", kind: "dom",
      marker: "moment.safety.install" },
    { id: "pairing", kind: "dom",
      marker: "moment.safety.pairing" },
    { id: "revoke", kind: "dom",
      marker: "moment.safety.revoke" },
    { id: "config", kind: "dom",
      marker: "moment.safety.config" },
    { id: "share", kind: "dom",
      marker: "moment.safety.share" },
    { id: "net-confirm", kind: "dom",
      marker: "moment.safety.net-confirm" },
    { id: "ai-grant", kind: "dom",
      marker: "moment.safety.ai-grant" },
    { id: "net-grant", kind: "dom",
      marker: "moment.safety.net-grant" },
    { id: "commands", kind: "dom",
      marker: "moment.safety.commands" },
    { id: "confirm", kind: "dom",
      marker: "moment.safety.confirm" },
    { id: "note-lock-verify", kind: "dom",
      marker: "moment.safety.note-lock-verify" },
  ];

  // ── 分发器（快照面，写面记录 ops 待宿主落盘）──
  function plainText(memo) {
    const parts = [];
    const walk = (nodes) => {
      for (const n of nodes || []) {
        if (typeof n.text === "string") parts.push(n.text);
        if (n.children) walk(n.children);
      }
    };
    walk(memo.doc);
    return parts.join(" ");
  }
  function tagsOf(memo) {
    const found = new Set();
    for (const m of plainText(memo)
        .matchAll(/#([\p{L}\p{N}_-]+)/gu)) found.add(m[1]);
    return [...found];
  }
  // ── 本地落盘（events/queue）：localStorage 为真源，
  // 无 localStorage 环境（无头单测）回落内存账；
  // localStorage 在位时恒以其为准，不读内存缓存。
  const LS_EVENTS = "moment_web_plugin_events_v1";
  const LS_QUEUE = "moment_web_plugin_queue_v1";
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
    memStore[key] = value;
    try {
      if (global.localStorage)
        global.localStorage.setItem(key,
          JSON.stringify(value));
    } catch (_) { /* 内存账已留 */ }
  }
  const memRaw = {};
  function lsRaw(key) {
    try {
      if (global.localStorage)
        return global.localStorage.getItem(key);
    } catch (_) { /* 落内存账 */ }
    return memRaw[key] ?? null;
  }
  // 原生字符串键写面（moment_lang 等宿主真键）；
  // value=null 删键。无 localStorage 回落内存账。
  function lsSetRaw(key, value) {
    if (value === null) delete memRaw[key];
    else memRaw[key] = String(value);
    try {
      if (global.localStorage) {
        if (value === null)
          global.localStorage.removeItem(key);
        else
          global.localStorage.setItem(key, String(value));
      }
    } catch (_) { /* 内存账已留 */ }
  }
  // ── 插件商店/已安装单源（面板与桥只读工
  // 具 plugins_list 共用，计数不双算）──
  // 真分页（2026-12-31 插件页进入卡根治）：
  // 后端静态派生 index-meta.json（total/counts/
  // pages+slim 账）+ index-p{n}.json（全部）+
  // index-cat-{cat}-p{n}.json（分类），页长 16；
  // 进页只拉 meta+当前分类第 1 页，滚动近底懒
  // 加载下一页，永不全量拉索引（61 条全量
  // DOM/玻璃绘制是进入卡定因，解析仅
  // 0.73ms）。旧全量进页路整退役。
  const PLUGIN_INDEX_BASE =
    "https://raw.githubusercontent.com/"
    + "Overtrees/Moment/main/bridge/plugins/";
  const PLUGIN_CATEGORIES = ["all", "ops", "diag",
    "create", "connector"];
  const LS_PLUGINS = "moment_web_plugins_v1";
  const parseSemver = (v) => {
    const m = /^(\d+)\.(\d+)\.(\d+)$/
      .exec(String(v || ""));
    return m ? [+m[1], +m[2], +m[3]] : null;
  };
  const compareVersion = (a, b) => {
    const pa = parseSemver(a), pb = parseSemver(b);
    if (!pa || !pb) return null;
    for (let i = 0; i < 3; i++)
      if (pa[i] !== pb[i])
        return pa[i] < pb[i] ? -1 : 1;
    return 0;
  };
  // 分页缓存单源：meta（总数/计数/页数/slim）
  // + loadedPages（分类→页号→已校验条目）+
  // entries（已加载条目并集，按 id 去重，详情/
  // 安装定位与 plugins_list 已加载字段认此）；
  // hasMore(cat) 认 meta.pages 与已加载最大页。
  const pluginIndexCache = { meta: null,
    entries: [], loadedPages: {},
    state: "not_loaded", updatedAtMs: null,
    hasMore(category) {
      const pages = this.meta && this.meta.pages
        ? this.meta.pages[category] : null;
      if (!Number.isInteger(pages)) return false;
      const loaded = Object.keys(
        this.loadedPages[category] || {})
        .map(Number);
      const through = loaded.length
        ? Math.max(...loaded) : 0;
      return through < pages;
    },
  };
  // 条目过滤校验单源（复用旧全量 filter 口径）：
  // id/name/semver/https url/sha256 64hex 齐才
  // 入账；分类页另认 icon.tint 与分类一致。
  const validStoreEntry = (p, category) => !!(p
    && p.id && p.name && parseSemver(p.version)
    && typeof p.url === "string"
    && p.url.startsWith("https://")
    && /^[0-9a-f]{64}$/.test(p.sha256 || "")
    && (category === "all"
      || (p.icon && p.icon.tint) === category));
  const metaSignature = (meta) => JSON.stringify(
    [meta.total, meta.counts, meta.pages,
     meta.slim]);
  let metaInFlight = null;
  // 页账世代：meta 变更清账时递增，在飞旧页
  // 迟到不回填新账（条目仍回调用方自判）。
  let pageGeneration = 0;
  async function fetchPluginMeta(force) {
    if (pluginIndexCache.meta && !force)
      return pluginIndexCache.meta;
    if (metaInFlight) return metaInFlight;
    pluginIndexCache.state = "loading";
    metaInFlight = (async () => {
      try {
        const resp = await fetch(
          PLUGIN_INDEX_BASE + "index-meta.json");
        if (!resp.ok)
          throw err("plugin_index_fetch_failed");
        const meta = await resp.json();
        const slimOk = meta && Array.isArray(meta.slim)
          && meta.slim.every((s) => s && s.id
            && s.name && parseSemver(s.version)
            && Number.isInteger(s.page) && s.page >= 1);
        if (!meta || meta.version !== 1
            || !Number.isInteger(meta.total)
            || meta.total < 0 || !slimOk
            || meta.slim.length !== meta.total
            || !meta.counts
            || typeof meta.counts !== "object"
            || !meta.pages
            || typeof meta.pages !== "object"
            || PLUGIN_CATEGORIES.some((cat) =>
              !Number.isInteger(meta.pages[cat])
              || meta.pages[cat] < 0
              || !Number.isInteger(meta.counts[cat])
              || meta.counts[cat] < 0))
          throw err("plugin_index_invalid");
        // meta 变更（条目/版本/分页任一变）即清
        // 已加载页账，旧页条目不与新 meta 混账；
        // 未变更保留已加载页（刷新不重拉已加载）。
        // 首拉 meta 与第 1 页并行时页可能先到：
        // 无旧 meta 不整清，只剔与 slim id/version
        // 对不上的条目及其所在页（防并行竞态丢页）。
        if (pluginIndexCache.meta
            && metaSignature(pluginIndexCache.meta)
              !== metaSignature(meta)) {
          pluginIndexCache.loadedPages = {};
          pluginIndexCache.entries = [];
          pageGeneration++;
        } else if (!pluginIndexCache.meta
            && pluginIndexCache.entries.length) {
          const slimById = new Map(meta.slim.map(
            (s) => [s.id, s.version]));
          const keep = (p) =>
            slimById.get(p.id) === p.version;
          pluginIndexCache.entries =
            pluginIndexCache.entries.filter(keep);
          for (const cat of Object.keys(
              pluginIndexCache.loadedPages)) {
            const pages =
              pluginIndexCache.loadedPages[cat];
            for (const pg of Object.keys(pages))
              if (!pages[pg].every(keep))
                delete pages[pg];
          }
        }
        pluginIndexCache.meta = meta;
        pluginIndexCache.state = "loaded";
        pluginIndexCache.updatedAtMs = Date.now();
        return meta;
      } catch (ex) {
        pluginIndexCache.state =
          pluginIndexCache.meta ? "loaded" : "failed";
        throw ex;
      } finally { metaInFlight = null; }
    })();
    return metaInFlight;
  }
  const pageInFlight = new Map();
  async function fetchPluginPage(category, page) {
    if (!PLUGIN_CATEGORIES.includes(category)
        || !Number.isInteger(page) || page < 1)
      throw err("plugin_index_invalid");
    const cached = (pluginIndexCache
      .loadedPages[category] || {})[page];
    if (cached) return cached;
    const key = category + ":" + page;
    if (pageInFlight.has(key))
      return pageInFlight.get(key);
    const generation = pageGeneration;
    const task = (async () => {
      const name = category === "all"
        ? "index-p" + page + ".json"
        : "index-cat-" + category + "-p" + page
          + ".json";
      const resp = await fetch(
        PLUGIN_INDEX_BASE + name);
      if (!resp.ok)
        throw err("plugin_index_fetch_failed");
      const data = await resp.json();
      // 坏页整页拒：结构/页号/分类任一不符不入
      // 账（不以部分条目冒充一页）；条目级仍认
      // validStoreEntry 过滤口径。
      if (!data || data.version !== 1
          || data.page !== page
          || !Array.isArray(data.plugins)
          || (category !== "all"
            && data.category !== category))
        throw err("plugin_index_invalid");
      const seen = new Set();
      const entries = data.plugins.filter((p) => {
        if (!validStoreEntry(p, category)
            || seen.has(p.id)) return false;
        seen.add(p.id);
        return true;
      });
      if (generation === pageGeneration) {
        if (!pluginIndexCache.loadedPages[category])
          pluginIndexCache.loadedPages[category] = {};
        pluginIndexCache.loadedPages[category][page] =
          entries;
        for (const p of entries) {
          const at = pluginIndexCache.entries
            .findIndex((e) => e.id === p.id);
          if (at >= 0)
            pluginIndexCache.entries[at] = p;
          else pluginIndexCache.entries.push(p);
        }
      }
      if (pluginIndexCache.meta)
        pluginIndexCache.state = "loaded";
      return entries;
    })();
    pageInFlight.set(key, task);
    try { return await task; }
    finally { pageInFlight.delete(key); }
  }
  // 按 id 定位完整条目（plugins_manage 安装/更
  // 新与面板更新共用）：已加载直接认；未加载认
  // slim.page 只拉该页定位，不全量。slim 无此
  // id 且 meta 是旧缓存时强制刷 meta 一次再判，
  // 不拿陈账误拒新上架件。
  async function fetchStoreEntryById(id) {
    const loaded = pluginIndexCache.entries
      .find((p) => p.id === id);
    if (loaded) return loaded;
    const hadMeta = !!pluginIndexCache.meta;
    let meta = await fetchPluginMeta(false);
    let slim = meta.slim.find((s) => s.id === id);
    if (!slim && hadMeta) {
      meta = await fetchPluginMeta(true);
      slim = meta.slim.find((s) => s.id === id);
    }
    if (!slim) return null;
    const entries = await fetchPluginPage(
      "all", slim.page);
    return entries.find((p) => p.id === id) || null;
  }
  const pluginStore = {
    INDEX_BASE: PLUGIN_INDEX_BASE, LS_PLUGINS,
    parseSemver, compareVersion,
    loadInstalled: () => lsGet(LS_PLUGINS) || {},
    indexCache: pluginIndexCache,
    fetchMeta: fetchPluginMeta,
    fetchPage: fetchPluginPage,
    fetchEntryById: fetchStoreEntryById,
    // 更新判定只认 slim（id/version 即够），不
    // 认已加载条目：未滚动到的插件更新不漏报。
    updatesOf(slim, installed) {
      const updates = {};
      for (const p of slim || []) {
        const cur = (installed || {})[p.id];
        if (cur && compareVersion(p.version,
            cur.manifest.version) > 0)
          updates[p.id] = p;
      }
      return updates;
    },
  };
  function lsBytes() {
    let n = 0;
    try {
      const ls = global.localStorage;
      if (ls) for (let i = 0; i < ls.length; i++) {
        const k = ls.key(i);
        n += enc.encode(k + (ls.getItem(k) || "")).length;
      }
    } catch (_) { /* 量测失败回 0 */ }
    return n;
  }

  // ── OPS 指令本地账：步名集与 iOS LaunchStep/
  // OpsStep 逐字同源（knownOpsSteps/guardable 拆
  // 集同 MomentBridgeOps）；sanitize 同
  // OpsDirectives.sanitize（白名单三字段、至少一
  // 已知键才算指令包）；effectiveScope 同
  // effectiveScopeDict 双轴口径。账落 localStorage
  // （bootApplied/cache/lastFetch + 桥命令活动/
  // 记账/终态审计），snapshot.ops 供数覆盖读面。
  const OPS_KNOWN_STEPS = ["开库","开库·FFI","读数据·列表",
    "读数据·解析","写种子","再水化·待删","附件名表","附件类型",
    "首帧","会话中","场景·首页","场景·编辑页","Diag冻结写盘",
    "天气自动刷新","公式预热","MCP桥","看门狗"];
  const OPS_GUARDABLE_STEPS = ["附件类型","Diag冻结写盘",
    "天气自动刷新","公式预热","MCP桥","看门狗"];
  const OPS_UNGUARDED_STEPS = OPS_KNOWN_STEPS.filter(
    (s) => !OPS_GUARDABLE_STEPS.includes(s));
  const OPS_SOURCES = [
    ["worker",
      "https://moment-ops.overtrees.workers.dev/ops.json"],
    ["github",
      "https://overtrees.github.io/moment-ops/ops.json"],
  ];
  const LS_OPS = "moment_web_plugin_ops_v1";
  const LS_RESCUE = "moment_web_plugin_rescue_v1";
  const LS_SETTINGS = "moment_web_plugin_settings_v1";
  function emptyOpsSet() {
    return { version: 1, disableSteps: [],
      forceSafeMode: false };
  }
  function sanitizeOps(obj) {
    if (!obj || typeof obj !== "object"
        || Array.isArray(obj)) return null;
    if (!("version" in obj) && !("disableSteps" in obj)
        && !("forceSafeMode" in obj)) return null;
    const set = emptyOpsSet();
    if (Number.isInteger(obj.version))
      set.version = obj.version;
    if (Array.isArray(obj.disableSteps))
      set.disableSteps = obj.disableSteps.filter(
        (x) => typeof x === "string");
    if (typeof obj.forceSafeMode === "boolean")
      set.forceSafeMode = obj.forceSafeMode;
    return set;
  }
  // 指令集规范串与 relay opsCanonical 逐字同形
  // （version/disableSteps/forceSafeMode 序），
  // 哈希跨端可对账。
  function opsCanonical(set) {
    return JSON.stringify({ version: set.version,
      disableSteps: set.disableSteps,
      forceSafeMode: set.forceSafeMode });
  }
  function opsSetEqual(a, b) {
    return opsCanonical(a) === opsCanonical(b);
  }
  function effectiveScope() {
    return { launchDecision: "next_launch",
      stepGuards: "immediate",
      dispatcherTightening: "immediate",
      bridgeStartGate: "next_bridge_start",
      steps: { "附件类型": "immediate",
        "Diag冻结写盘": "immediate",
        "天气自动刷新": "immediate",
        "公式预热": "immediate", "MCP桥": "mixed",
        "看门狗": "next_launch" } };
  }
  function loadLedger(key) {
    const raw = lsGet(key);
    return (raw && typeof raw === "object"
      && !Array.isArray(raw)) ? raw : {};
  }
  // 活动桥命令（未到期）；到期在此收口转审计，
  // 与 iOS BridgeOpsCommandStore.active 同口径。
  function activeOpsCommand(ledger) {
    const cmd = ledger.command || null;
    if (!cmd) return null;
    if (Date.now() >= cmd.expiresAtMs) {
      ledger.commandAudit = {
        commandId: cmd.commandId,
        terminalState: "expired", atMs: Date.now(),
        appliedLaunches:
          ledger.commandBook?.appliedLaunches || 0 };
      ledger.command = null; ledger.commandBook = null;
      lsSet(LS_OPS, ledger);
      return null;
    }
    return cmd;
  }
  function opsCommandStatusDict(ledger) {
    const dict = { active: false };
    const cmd = activeOpsCommand(ledger);
    if (cmd) {
      const book = ledger.commandBook;
      const launches = book?.commandId === cmd.commandId
        ? (book.appliedLaunches || 0) : 0;
      dict.active = true;
      dict.command = { commandId: cmd.commandId,
        pairingId: cmd.pairingId,
        issuedAtMs: cmd.issuedAtMs,
        expiresAtMs: cmd.expiresAtMs,
        directive: cmd.directive,
        deliveryState: launches > 0
          ? "applied" : "delivered",
        appliedLaunches: launches,
        lastAppliedAtMs: book?.commandId === cmd.commandId
          ? (book.lastAppliedAtMs || 0) : 0 };
    }
    if (ledger.commandAudit) {
      const a = ledger.commandAudit;
      dict.lastTerminal = { commandId: a.commandId,
        state: a.terminalState, atMs: a.atMs,
        appliedLaunches: a.appliedLaunches || 0 };
    }
    return dict;
  }
  // 合并单点：生效 = 源头 ∪ 命令（只能收紧）。
  function mergedOpsSet(source, cmd) {
    if (!cmd) return source;
    const out = { version: source.version,
      disableSteps: [...source.disableSteps],
      forceSafeMode: source.forceSafeMode
        || cmd.directive.forceSafeMode };
    for (const s of cmd.directive.disableSteps)
      if (!out.disableSteps.includes(s))
        out.disableSteps.push(s);
    return out;
  }
  function validateDirective(raw) {
    const set = sanitizeOps(raw);
    if (!set) return null;
    return { set,
      invalid: set.disableSteps.filter(
        (s) => !OPS_KNOWN_STEPS.includes(s)),
      unguarded: set.disableSteps.filter(
        (s) => OPS_UNGUARDED_STEPS.includes(s)) };
  }

  // ── 离线队列本地形态：pending 上限 50、条目
  // 总上限 100（超限丢最旧终态、pending 满回
  // queue_full 不静默丢）、TTL 缺省 24h 钳
  // 5min..7d、过期 pending 读/入队时转 expired。
  // owner 隔离：条目绑 manifest.id，list/result/
  // drain 全核 owner，跨插件不可见。参数与结果
  // 不明文落盘：AES-GCM 封存，密钥为 IndexedDB
  // 内不可导出 CryptoKey（无 IDB 环境回落内存
  // 钥，跨进程不可解即 fail-closed）；crypto
  // 不可用拒入队，不降级明文。排空闭环见
  // drainQueue（执行前重核声明∩授权、破坏性
  // fresh confirm、两段令牌现铸）。
  const QUEUE_PENDING_MAX = 50;
  const QUEUE_ENTRIES_MAX = 100;
  const QUEUE_TTL_DEFAULT_MS = 24 * 3600 * 1000;
  const QUEUE_TTL_MIN_MS = 5 * 60 * 1000;
  const QUEUE_TTL_MAX_MS = 7 * 24 * 3600 * 1000;
  const QUEUE_EXECUTING_STALE_MS = 10 * 60 * 1000;
  // 两段提交工具集单源（分发器与队列排空共用）。
  const TWO_STAGE_TOOLS = new Set([
    "notes_delete_permanent",
    "rescue_try_normal_start", "rescue_arm_safe_mode",
    "backup_restore_snapshot", "ops_command_issue",
    "ops_command_revoke", "rescue_clear_caches",
    "rescue_open_readonly", "plugins_manage"]);
  // 两段令牌账模块级单源（2026-12-28 根治）：
  // relay 每调新建 dispatcher，实例内 Map
  // 使 dryRun 令牌下一调即失、既有高危件经
  // relay 两段不可达；提升模块级后插件/relay
  // 两路共账，绑工具+参数哈希/60s/一次性口
  // 径不变。
  const ACTION_TOKENS = new Map();
  // plugins_run 运行登记模块级（保留最近
  // 20 次，与 iOS 同口径）：relay 每调新建
  // dispatcher，登记驻实例则 runId 轮询
  // 跨调即失。
  const PLUGIN_RUNS = new Map();
  // 权限 diff 面（plugins_manage 更新门，
  // 与 iOS permissionDiffFaces 同面）：任
  // 一面变更回码拒须扩展页 UI 确认，桥面
  // 不代确认。首装无基线不算 diff（有效
  // 集声明∩配对勾选，各面授权默认关）。
  function permissionDiffFaces(oldM, newM) {
    const faces = [];
    const setEq = (a, b) => JSON.stringify(
      [...(a || [])].sort())
      === JSON.stringify([...(b || [])].sort());
    if (!setEq(oldM.tools, newM.tools))
      faces.push("tools");
    if (!setEq(oldM.uiDrive, newM.uiDrive))
      faces.push("uiDrive");
    if (!setEq(oldM.network, newM.network))
      faces.push("network");
    if (!setEq(oldM.share, newM.share))
      faces.push("share");
    const netSeg = (m) => {
      if (!global.MomentPluginNet) return "absent";
      try {
        return global.MomentPluginNet
          .signatureSegment(m || {});
      } catch (_) { return "invalid"; }
    };
    if (netSeg(oldM) !== netSeg(newM))
      faces.push("net");
    if ((oldM.attachments === true)
        !== (newM.attachments === true))
      faces.push("attachments");
    const p3 = (m) => {
      try {
        return phase3Canonical(validatePhase3(m));
      } catch (_) { return null; }
    };
    if (p3(oldM) !== p3(newM)) faces.push("phase3");
    const cfg = (m) => JSON.stringify(
      (m.config || []).map((f) => [f.key, f.type,
        !!f.required]));
    if (cfg(oldM) !== cfg(newM)) faces.push("config");
    return faces;
  }
  // 破坏性集：排空执行前须 fresh confirm。
  const QUEUE_DESTRUCTIVE = new Set([
    ...TWO_STAGE_TOOLS, "notes_soft_delete",
    "editor_delete_block"]);
  let queueSeq = 0;
  function bytesToB64(bytes) {
    let bin = "";
    for (const b of bytes) bin += String.fromCharCode(b);
    return btoa(bin);
  }
  let sealKeyPromise = null;
  function queueSealKey() {
    if (sealKeyPromise) return sealKeyPromise;
    sealKeyPromise = (async () => {
      if (!global.crypto?.subtle)
        throw err("queue_unavailable",
          "WebCrypto unavailable; refusing plaintext queue");
      const gen = () => crypto.subtle.generateKey(
        { name: "AES-GCM", length: 256 }, false,
        ["encrypt", "decrypt"]);
      try {
        if (typeof indexedDB === "undefined")
          return await gen();
        const db = await new Promise((resolve, reject) => {
          const req = indexedDB.open(
            "moment-plugin-host", 1);
          req.onupgradeneeded = () =>
            req.result.createObjectStore("keys");
          req.onsuccess = () => resolve(req.result);
          req.onerror = () => reject(req.error);
        });
        const store = () => db.transaction(
          "keys", "readwrite").objectStore("keys");
        const existing = await new Promise(
          (resolve, reject) => {
            const req = store().get("queue-seal-v1");
            req.onsuccess = () => resolve(req.result);
            req.onerror = () => reject(req.error);
          });
        if (existing) return existing;
        const key = await gen();
        await new Promise((resolve, reject) => {
          const req = store().put(key, "queue-seal-v1");
          req.onsuccess = () => resolve();
          req.onerror = () => reject(req.error);
        });
        return key;
      } catch (e) {
        if (e && e.code) throw e;
        return gen();
      }
    })();
    return sealKeyPromise;
  }
  async function sealQueueValue(value) {
    const key = await queueSealKey();
    const iv = crypto.getRandomValues(new Uint8Array(12));
    const ct = await crypto.subtle.encrypt(
      { name: "AES-GCM", iv }, key,
      enc.encode(JSON.stringify(value ?? null)));
    return { v: 1, iv: bytesToB64(iv),
      ct: bytesToB64(new Uint8Array(ct)) };
  }
  async function unsealQueueValue(sealed) {
    if (!sealed || sealed.v !== 1)
      throw err("queue_unseal_failed",
        "queue entry has no sealed payload");
    const key = await queueSealKey();
    try {
      const plain = await crypto.subtle.decrypt(
        { name: "AES-GCM", iv: b64ToBytes(sealed.iv) },
        key, b64ToBytes(sealed.ct));
      return JSON.parse(dec.decode(plain));
    } catch (_) {
      throw err("queue_unseal_failed",
        "queue entry cannot be unsealed on this device");
    }
  }
  function loadQueueEntries() {
    const raw = lsGet(LS_QUEUE);
    const entries = Array.isArray(raw) ? raw : [];
    let changed = false;
    const now = Date.now();
    for (const e of entries) {
      if (!e) continue;
      if (e.status === "pending"
          && e.expiresAt && e.expiresAt <= now) {
        e.status = "expired"; changed = true;
      } else if (e.status === "executing"
          && now - (e.startedAt || 0)
            > QUEUE_EXECUTING_STALE_MS) {
        // 执行中崩溃/关页：结果未知，不自动重跑
        // （防破坏性动作双执行），如实终态。
        e.status = "failed";
        e.error = { code: "outcome_unknown",
          message: "queue execution interrupted; "
            + "outcome unknown, not retried" };
        e.executedAt = now; changed = true;
      }
    }
    if (changed) lsSet(LS_QUEUE, entries);
    return entries.filter((e) => e && e.queueId);
  }
  function saveQueueEntries(entries) {
    while (entries.length > QUEUE_ENTRIES_MAX) {
      const idx = entries.findIndex(
        (e) => e.status !== "pending"
          && e.status !== "executing");
      if (idx < 0) break;
      entries.splice(idx, 1);
    }
    lsSet(LS_QUEUE, entries);
  }
  async function enqueueQueue(tool, args, ttlMs, owner) {
    if (!owner || typeof owner !== "string")
      throw err("invalid_params",
        "queue owner (plugin id) required");
    if (!TOOLSET.has(tool))
      throw err("unknown_tool",
        "tool not in manifest: " + tool);
    if (TESTONLY.has(tool))
      throw err("bridge_tests_disabled",
        "test-only tool cannot be queued: " + tool);
    const entries = loadQueueEntries();
    const pending = entries.filter(
      (e) => e.status === "pending").length;
    if (pending >= QUEUE_PENDING_MAX)
      throw err("queue_full",
        "offline queue pending limit reached");
    const ttl = typeof ttlMs === "number"
        && Number.isFinite(ttlMs)
      ? Math.min(QUEUE_TTL_MAX_MS,
          Math.max(QUEUE_TTL_MIN_MS, Math.floor(ttlMs)))
      : QUEUE_TTL_DEFAULT_MS;
    const now = Date.now();
    const queueId = "q" + now.toString(36) + "-"
      + (++queueSeq).toString(36)
      + Math.random().toString(36).slice(2, 6);
    const clean = { ...(args || {}) };
    delete clean._queue;
    // 两段令牌 60s 必过期，不入队携带；排空时
    // fresh confirm 后现铸（见 drainQueue）。
    delete clean.actionToken;
    delete clean.dryRun;
    const sealedArgs = await sealQueueValue(clean);
    entries.push({ queueId, owner, tool, sealedArgs,
      status: "pending", enqueuedAt: now,
      expiresAt: now + ttl, attempts: 0 });
    saveQueueEntries(entries);
    return { queued: true, queueId, tool,
      enqueuedAt: now, expiresAt: now + ttl,
      position: pending + 1, transport: "web-local" };
  }
  // 宿主执行收口：done/failed 落账供 queue_result
  // 拉取（结果封存）；终态条目不可重复收口。
  async function completeQueue(queueId, outcome) {
    const entries = loadQueueEntries();
    const e = entries.find((x) => x.queueId === queueId);
    if (!e)
      throw err("queue_not_found",
        "unknown queueId: " + queueId);
    if (e.status !== "pending" && e.status !== "executing")
      throw err("invalid_params",
        "queue entry already terminal: " + e.status);
    const o = outcome || {};
    e.status = o.error ? "failed" : "done";
    e.executedAt = Date.now();
    delete e.args; delete e.result;
    if (o.error)
      e.error = { code: o.error.code || "internal",
        message: String(o.error.message || o.error)
          .slice(0, 512) };
    else e.sealedResult =
      await sealQueueValue(o.result ?? null);
    saveQueueEntries(entries);
    return { queueId, tool: e.tool, status: e.status,
      executedAt: e.executedAt };
  }
  // 排空闭环：FIFO 逐条执行 pending。执行前重核
  // owner 插件仍安装（resolveManifest）+ 声明∩
  // 当前授权（经分发器同门）；破坏性 fresh
  // confirm（hooks.confirm，取消即 failed 不重
  // 试）；两段工具 confirm 后现铸令牌执行。
  // 单条失败不挡后续；回逐条账 + ops/memos 供
  // 宿主落盘（与 runPlugin 同形）。
  let draining = false;
  async function drainQueue(opts) {
    opts = opts || {};
    if (draining)
      return { drained: 0, busy: true, results: [],
        ops: [], memos: opts.snapshot?.memos || [] };
    draining = true;
    try {
      const grants = opts.grants || {};
      const hooks = opts.hooks || {};
      const dispatcher = makeDispatcher(
        opts.snapshot || { memos: [] }, grants, hooks);
      const pending = loadQueueEntries()
        .filter((e) => e.status === "pending")
        .sort((a, b) => a.enqueuedAt - b.enqueuedAt);
      const results = [];
      for (const entry of pending) {
        const fail = async (code, message) => {
          await completeQueue(entry.queueId,
            { error: { code, message } })
            .catch(() => {});
          results.push({ queueId: entry.queueId,
            tool: entry.tool, status: "failed", code });
        };
        const manifest = entry.owner
          && typeof opts.resolveManifest === "function"
          ? opts.resolveManifest(entry.owner) : null;
        if (!manifest) {
          await fail("plugin_not_installed",
            "queue owner plugin not installed: "
            + (entry.owner || "(none)"));
          continue;
        }
        if (!(manifest.tools || []).includes(entry.tool)) {
          await fail("scope_denied",
            entry.tool + " not in declared tool set");
          continue;
        }
        if (grants[toolLayer(entry.tool)] !== true) {
          await fail("scope_denied",
            toolLayer(entry.tool) + " not granted");
          continue;
        }
        let args;
        try {
          args = await unsealQueueValue(entry.sealedArgs);
        } catch (e) {
          await fail(e.code || "queue_unseal_failed",
            e.message);
          continue;
        }
        if (QUEUE_DESTRUCTIVE.has(entry.tool)
            || (entry.tool === "notes_batch"
              && (args.ops || []).some((o) =>
                o && o.tool === "editor_delete_block"))) {
          const ok = typeof hooks.confirm === "function"
            ? await hooks.confirm(manifest,
                "Queued action",
                entry.tool + " queued by "
                + manifest.name
                + " will run now. Continue?")
            : false;
          if (!ok) {
            await fail("confirmation_declined",
              "destructive queued action declined "
              + "at drain time");
            continue;
          }
        }
        // 占位落盘后执行：崩溃由 stale 规则收口
        // outcome_unknown，不双执行。
        const entries = loadQueueEntries();
        const live = entries.find(
          (x) => x.queueId === entry.queueId);
        if (!live || live.status !== "pending") continue;
        live.status = "executing";
        live.startedAt = Date.now();
        live.attempts = (live.attempts || 0) + 1;
        saveQueueEntries(entries);
        try {
          let out;
          if (TWO_STAGE_TOOLS.has(entry.tool)) {
            const dry = await dispatcher.call(manifest,
              entry.tool, { ...args, dryRun: true });
            out = await dispatcher.call(manifest,
              entry.tool,
              { ...args, actionToken: dry.actionToken });
          } else {
            out = await dispatcher.call(
              manifest, entry.tool, args);
          }
          await completeQueue(entry.queueId,
            { result: out });
          results.push({ queueId: entry.queueId,
            tool: entry.tool, status: "done" });
        } catch (e) {
          await fail(e.code || "internal",
            String(e.message || e));
        }
      }
      return { drained: results.length, results,
        ops: dispatcher.ops, memos: dispatcher.memos };
    } finally {
      draining = false;
    }
  }

  // ── 幂等回放账（一期契约）：作用域=来源+
  // 工具+键，落 localStorage，上限 200 条、
  // TTL 7 天；只登记成功，结果 ≤32KiB 存全
  // 文、超限只存哈希与目标标识明示省略。
  const LS_IDEM = "moment_web_plugin_idem_v1";
  const IDEM_MAX_ENTRIES = 200;
  const IDEM_TTL_MS = 7 * 24 * 3600 * 1000;
  const IDEM_RESULT_BYTES = 32768;
  const IDEM_TOOLS = new Set([...WRITE,
    "notes_delete_permanent", "rescue_arm_safe_mode",
    "backup_restore_snapshot", "ops_command_issue",
    "plugins_manage"]);
  function loadIdem() {
    const raw = lsGet(LS_IDEM);
    const entries = Array.isArray(raw) ? raw : [];
    const now = Date.now();
    return entries.filter((e) => e && e.scope
      && now - (e.ts || 0) <= IDEM_TTL_MS);
  }
  function idemScope(source, tool, key) {
    return source + "\u0000" + tool + "\u0000" + key;
  }
  function idemLookup(scope, hash) {
    const e = loadIdem().find((x) => x.scope === scope);
    if (!e) return null;
    if (e.hash !== hash)
      throw err("idempotency_conflict",
        "same idempotencyKey with different params");
    if (e.result !== undefined)
      return { ...e.result, deduped: true,
        idempotentReplay: true };
    return { deduped: true, idempotentReplay: true,
      resultOmitted: true,
      ...(e.targetId ? { targetId: e.targetId } : {}) };
  }
  function idemRecord(scope, hash, result) {
    const entries = loadIdem()
      .filter((e) => e.scope !== scope);
    const entry = { scope, hash, ts: Date.now() };
    if (result && typeof result === "object"
        && jsonBytes(result) <= IDEM_RESULT_BYTES)
      entry.result = result;
    else if (result && result.targetId)
      entry.targetId = result.targetId;
    entries.push(entry);
    while (entries.length > IDEM_MAX_ENTRIES)
      entries.shift();
    lsSet(LS_IDEM, entries);
  }

  // ── 插件数据隔离区（moment.data）：按 plugin id
  // 命名空间落 localStorage，单插件配额 256KiB/
  // 256 键、单值 64KiB、键长 1..128；卸载清理
  // clearPluginData 导出供面板调用。
  const DATA_QUOTA_BYTES = 262144;
  const DATA_MAX_KEYS = 256;
  const DATA_VALUE_BYTES = 65536;
  const LS_DATA_PREFIX = "moment_web_plugin_data_v1:";
  function pluginDataKey(pluginId) {
    return LS_DATA_PREFIX + pluginId;
  }
  function loadPluginData(pluginId) {
    const raw = lsGet(pluginDataKey(pluginId));
    return (raw && typeof raw === "object"
      && !Array.isArray(raw)) ? raw : {};
  }
  function clearPluginData(pluginId) {
    if (!pluginId || typeof pluginId !== "string")
      throw err("invalid_params", "pluginId required");
    const before = loadPluginData(pluginId);
    const bytes = enc.encode(
      JSON.stringify(before)).length;
    const existed = Object.keys(before).length > 0
      || lsRaw(pluginDataKey(pluginId)) !== null;
    lsSet(pluginDataKey(pluginId), {});
    lsSetRaw(pluginDataKey(pluginId), null);
    delete memStore[pluginDataKey(pluginId)];
    return { pluginId, removed: existed, bytes };
  }

  // ── 事件本地形态：订阅/seq/队列落 localStorage，
  // 主题 notes.changed/editor.state/diag.stream
  // （diag.stream 含隐私面、须 ops 授权，未授
  // scope_denied 不静默剔主题；未知主题拒并点
  // 名）；事件明文存本地，不冒充 relay 加密帧。
  // 每订阅队列上限 200，超限丢最旧并计数
  // dropped；seq 单调、跨进程续增。diag.stream
  // 产出：宿主入口对 Diag 条目差分聚合一件 batch
  // （info/warn/error、trace 不入、文本截 300 字、
  // 异常计数、环上限 500 语义同 iOS），首见只建
  // 基线不洪泛。
  const EVENT_TOPICS = ["notes.changed", "editor.state",
    "diag.stream"];
  const DIAG_RING_CAP = 500;
  const EVENT_QUEUE_CAP = 200;
  const EVENT_MAX_SUBS = 8;
  const EVENT_TTL_MS = 7 * 24 * 3600 * 1000;
  function loadEvents() {
    const raw = lsGet(LS_EVENTS);
    const store = (raw && typeof raw === "object")
      ? raw : {};
    if (!store.epoch)
      store.epoch = "web-" + Date.now().toString(36)
        + "-" + Math.random().toString(36).slice(2, 8);
    if (!store.subs || typeof store.subs !== "object")
      store.subs = {};
    const now = Date.now();
    for (const [id, sub] of Object.entries(store.subs))
      if (!sub || now - (sub.createdAt || 0) > EVENT_TTL_MS)
        delete store.subs[id];
    return store;
  }
  function emitEvent(store, topic, payload) {
    for (const sub of Object.values(store.subs)) {
      if (!(sub.topics || []).includes(topic)) continue;
      sub.seq = (sub.seq || 0) + 1;
      sub.queue = sub.queue || [];
      sub.queue.push({ seq: sub.seq, ts: Date.now(),
        topic, ...payload });
      while (sub.queue.length > EVENT_QUEUE_CAP) {
        sub.queue.shift();
        sub.dropped = (sub.dropped || 0) + 1;
      }
    }
  }
  function memoSig(m) {
    return [m.updatedAt || "", m.deletedAt || 0,
      (m.doc || []).length, m.title || ""].join("|");
  }
  function signaturesOf(memos) {
    const out = {};
    for (const m of memos) out[m.id] = memoSig(m);
    return out;
  }

  function makeDispatcher(snapshot, grants, hooks) {
    grants = grants || {}; hooks = hooks || {};
    // snapshot: {memos:[memo...], md:{id:md}, html:{id:html},
    //   diag:[...]}；memo 为落盘态 JSON。
    const memos = JSON.parse(JSON.stringify(snapshot.memos || []));
    const md = snapshot.md || {}; const html = snapshot.html || {};
    const ops = [];
    let calls = 0;
    const byId = (id) => memos.find((m) => m.id === id);
    // 本地状态账（ops/rescue/settings）：账为真源
    // 落 localStorage，snapshot 同名面为宿主供数
    // 覆盖读面；动作改账 + ops 记录回主线程执行。
    const opsLedger = loadLedger(LS_OPS);
    const rescueLedger = loadLedger(LS_RESCUE);
    const settingsLedger = loadLedger(LS_SETTINGS);
    const snapOps = snapshot.ops || {};
    const snapRescue = snapshot.rescue || {};
    const rescueState = {
      safeMode: snapRescue.safeMode
        ?? rescueLedger.safeMode ?? false,
      readOnly: snapRescue.readOnly
        ?? snapRescue.readOnlyOpen
        ?? rescueLedger.readOnly ?? false,
      arm: snapRescue.safeModeArm?.armed
        ? snapRescue.safeModeArm
        : (rescueLedger.arm || null),
      armAudit: rescueLedger.armAudit || null,
      lastAction: snapRescue.lastRescueAction
        ?? rescueLedger.lastAction ?? "",
      lastActionAtMs: snapRescue.lastRescueAtMs
        ?? rescueLedger.lastActionAtMs ?? 0,
    };
    function persistRescue() {
      rescueLedger.safeMode = rescueState.safeMode;
      rescueLedger.readOnly = rescueState.readOnly;
      rescueLedger.arm = rescueState.arm;
      rescueLedger.armAudit = rescueState.armAudit;
      rescueLedger.lastAction = rescueState.lastAction;
      rescueLedger.lastActionAtMs =
        rescueState.lastActionAtMs;
      lsSet(LS_RESCUE, rescueLedger);
    }
    function persistSettings() {
      lsSet(LS_SETTINGS, settingsLedger);
    }
    function persistOps() { lsSet(LS_OPS, opsLedger); }
    // OPS 三层读面：snapshot.ops 供数优先，缺省读
    // 本地账，再缺省空指令集（如实 exists=false）。
    function opsLayers() {
      const boot = sanitizeOps(snapOps.bootApplied)
        || sanitizeOps(opsLedger.bootApplied)
        || emptyOpsSet();
      const cacheSet = sanitizeOps(
          snapOps.currentCache?.set || snapOps.cache)
        || sanitizeOps(opsLedger.cache?.set)
        || emptyOpsSet();
      const cacheExists = snapOps.currentCache?.exists
        ?? !!opsLedger.cache;
      const lastSet = sanitizeOps(snapOps.lastFetch?.set)
        || sanitizeOps(opsLedger.lastFetch?.set)
        || cacheSet;
      return { boot, cacheSet, cacheExists,
        cacheMtimeMs: snapOps.currentCache?.mtimeMs
          ?? opsLedger.cache?.mtimeMs ?? null,
        lastSet,
        lastSource: snapOps.lastFetch?.source
          ?? opsLedger.lastFetch?.source ?? "" };
    }
    // 两段提交令牌（同 iOS：绑工具名+参数哈希、
    // 60s、一次性；缺/错参/过期/复用一律
    // confirmation_required）。令牌只驻内存。
    const TWO_STAGE = TWO_STAGE_TOOLS;
    const actionTokens = ACTION_TOKENS;
    async function paramsHash(args) {
      const a = { ...(args || {}) };
      delete a.dryRun; delete a.actionToken;
      delete a._queue; delete a._queueId;
      delete a.idempotencyKey;
      return sha256Hex(enc.encode(canonical(a)));
    }
    async function twoStageGate(tool, args) {
      // 批量含删块同入两段（与 iOS
      // containsDestructive 同口径）：dryRun 只
      // 回令牌不回预览执行面，缺令牌必拒。
      const batchDestructive = tool === "notes_batch"
        && Array.isArray(args.ops)
        && args.ops.some(
          (o) => o && o.tool === "editor_delete_block");
      if (!TWO_STAGE.has(tool) && !batchDestructive)
        return null;
      const hash = await paramsHash(args);
      if (args.dryRun === true) {
        const token = "at-"
          + Math.random().toString(36).slice(2, 12)
          + "-" + Date.now().toString(36);
        actionTokens.set(token, { tool, hash,
          expiresAt: Date.now() + 60000 });
        return { dryRun: true, tool,
          actionToken: token, paramsHash: hash,
          expiresInSec: 60 };
      }
      const rec = typeof args.actionToken === "string"
        ? actionTokens.get(args.actionToken) : null;
      if (rec && Date.now() >= rec.expiresAt)
        actionTokens.delete(args.actionToken);
      if (!rec || rec.tool !== tool || rec.hash !== hash
          || Date.now() >= rec.expiresAt)
        throw err("confirmation_required",
          "two-stage confirmation required: dryRun "
          + "first to obtain an actionToken bound "
          + "to these params");
      actionTokens.delete(args.actionToken);
      return null;
    }
    // 预授权动作类门（PHASE3 §4）：后台预授
    // 权运行只许非破坏类，判定单源
    // triggers.js classifyAction；模块缺席而
    // 预授权运行一律拒（fail-closed，不静默
    // 放行破坏动作）。前台/手动/defer 点按运
    // 行 hooks.preauthorized 假，本门不介入，
    // 破坏性两段确认照常。
    function preauthGate(action) {
      if (!hooks.preauthorized) return;
      const T = global.MomentPluginTriggers;
      if (!T || !T.preauthorizedAllowed(action))
        throw err("trigger_not_preauthorized",
          "action not allowed in preauthorized "
          + "trigger run: "
          + (action.tool || action.kind));
    }
    function requireIdemKey(args) {
      if (!args.idempotencyKey
          || typeof args.idempotencyKey !== "string")
        throw err("invalid_params",
          "idempotencyKey required");
    }
    // 样式族单点（set_current/plugins_list
    // 共用，与 iOS 同形）：七族认各模块
    // optionsFromInstalled 声明有效口径，
    // 选择键认各模块 loadSelected 单源；
    // widget 族同式（小组件声明设为当前，
    // Web 无系统面、选择键与 iOS 同字面）。
    const STYLE_FAMILIES = [
      ["theme", "MomentThemeLayout"],
      ["block", "MomentBlockLayout"],
      ["noteCard", "MomentNoteCardStyle"],
      ["card", "MomentCardStyle"],
      ["export", "MomentExportTheme"],
      ["icon", "MomentIconPack"],
      ["widget", "MomentWidget"],
    ];
    function styleFamiliesOf(pluginId, installedMap) {
      return STYLE_FAMILIES.filter(([, mod]) => {
        const M = global[mod];
        return M && M.optionsFromInstalled(
          installedMap).some((o) => o.id === pluginId);
      }).map(([fam]) => fam);
    }
    function styleSelectedId(fam) {
      const hit = STYLE_FAMILIES.find(
        ([f]) => f === fam);
      const M = hit && global[hit[1]];
      return M ? M.loadSelected() : null;
    }
    // 笔记锁定（Memo JSON locked 可选布尔，
    // 访问门非加密）：桥/插件默认不可读锁定
    // 正文，列表只回 id+标题+锁定标记，正文
    // 读取/导出/写面统一拒 note_locked。
    const isLocked = (m) => m?.locked === true;
    // 拒读 toast 聚合账（锁定批三，与 iOS 同
    // 口径）：10s 窗内被拒锁定篇 id 集，经
    // moment:lock-refused 事件交主线程 toast
    // 明示 N 篇未被读取。文案认 removes the
    // lock——会话解锁不放行桥面。
    const refused = { ids: new Set(), start: 0 };
    function requireUnlocked(m) {
      if (isLocked(m)) {
        const now = Date.now();
        if (now - refused.start > 10000) {
          refused.ids.clear();
          refused.start = now;
        }
        refused.ids.add(m.id);
        try {
          global.dispatchEvent(new CustomEvent(
            "moment:lock-refused",
            { detail: { n: refused.ids.size } }));
        } catch (e) { /* 无 DOM 面静默 */ }
        throw err("note_locked",
          "note " + m.id + " is locked; "
          + "bridge/plugin access to its body "
          + "is refused until the user "
          + "removes the lock in the app "
          + "(session unlock does not grant "
          + "bridge access)");
      }
    }
    async function summary(m) {
      if (isLocked(m))
        return { id: m.id, title: m.title || "",
          locked: true };
      const s = { id: m.id, title: m.title || "",
        pinned: !!m.pinned, createdAt: m.createdAt,
        updatedAt: m.updatedAt,
        blockCount: (m.doc || []).length,
        snippet: plainText(m).slice(0, 120),
        tags: tagsOf(m), docHash: await docHashOf(m),
        locked: false };
      if (m.deletedAt) s.deletedAt = m.deletedAt;
      return s;
    }
    // 单件摘要超预算：截标题/摘要/标签并明示
    // truncated，不静默截断（一期契约）。
    function fitSummary(item) {
      if (jsonBytes(item) <= LIMITS.payloadBytes)
        return item;
      const out = item.locked === true
        ? { ...item, truncated: true }
        : { ...item, snippet: "", tags: [],
            truncated: true };
      let title = out.title || "";
      while (title && jsonBytes(out)
          > LIMITS.payloadBytes) {
        title = utf8Slice(title, 0,
          Math.max(0, enc.encode(title).length
            - (jsonBytes(out) - LIMITS.payloadBytes)
            - 16)).text;
        out.title = title;
        if (!title) break;
      }
      return out;
    }
    // 列表页字节裁页：至少留 1 件，裁掉的经
    // nextCursor 续读不丢件。
    function trimPage(items, makeOut) {
      const page = [...items];
      while (page.length > 1
          && jsonBytes(makeOut(page))
            > LIMITS.payloadBytes) page.pop();
      if (page.length === 1) page[0] = fitSummary(page[0]);
      return page;
    }
    function checkHash(m, args) {
      return docHashOf(m).then((h) => {
        if (args.expectedDocHash
            && args.expectedDocHash !== h)
          throw err("doc_hash_mismatch");
        return h;
      });
    }
    // 幂等收口在 dispatcher.call（作用域+
    // 哈希+落盘回放）；handler 内旧 idemOnce
    // 调用点保留形、恒不拦截——失败不烧键，
    // 成功由分发器登记。
    function idemOnce(_args) { return false; }
    // 事件产出：写面直发 + 宿主入口快照差分（插件
    // 外变更在下次宿主运行时补发给既有订阅；首见
    // 只建基线不洪泛，与 iOS attach 基线同口径）。
    // batch 内抑制逐 op 发，成功后按篇合并发。
    let emitDepth = 0;
    function emitNotes(kind, memoId) {
      if (emitDepth > 0) return;
      const store = loadEvents();
      emitEvent(store, "notes.changed", { kind, memoId });
      store.signatures = signaturesOf(memos);
      lsSet(LS_EVENTS, store);
      // 触发事件源：写面变更标本插件来源
      // （hooks.sourcePluginId 由运行钩子供，
      // 调度器据此抑制自激环）；外部差分变更
      // 在 diffOnEntry 另行上报无来源。
      if (typeof hooks.onNotesChanged
          === "function")
        hooks.onNotesChanged({ memoId,
          changeKind: kind,
          sourcePluginId:
            hooks.sourcePluginId || null });
    }
    (function diffOnEntry() {
      const store = loadEvents();
      const now = signaturesOf(memos);
      if (store.signatures
          && typeof store.signatures === "object") {
        const before = store.signatures;
        for (const m of memos) {
          if (before[m.id] === undefined)
            emitEvent(store, "notes.changed",
              { kind: m.deletedAt ? "trashed" : "created",
                memoId: m.id });
          else if (before[m.id] !== now[m.id]) {
            const wasDeleted =
              Number(before[m.id].split("|")[1]) > 0;
            emitEvent(store, "notes.changed", {
              kind: m.deletedAt && !wasDeleted ? "trashed"
                : !m.deletedAt && wasDeleted ? "restored"
                : "updated", memoId: m.id });
          }
        }
        for (const id of Object.keys(before))
          if (now[id] === undefined)
            emitEvent(store, "notes.changed",
              { kind: "deleted", memoId: id });
      }
      store.signatures = now;
      const seat = snapshot.editor?.memoId || null;
      if (store.editorSeen && store.editorSeat !== seat)
        emitEvent(store, "editor.state",
          { kind: seat ? "seated" : "unseated",
            memoId: seat });
      store.editorSeen = true;
      store.editorSeat = seat;
      // diag.stream 差分：与上次基线尾键比对，新
      // 条目（trace 不入、截 300 字）聚合一件
      // batch；首见只建基线。异常计数为本批
      // warn/error 数 + 基线累计。
      try {
        const entries = diagEntries({})
          .filter((e) => e.level !== "trace");
        const keyOf = (e) =>
          (e.ts ?? "") + "|" + e.level + "|" + e.text;
        const prev = store.diagBaseline;
        if (prev && typeof prev === "object") {
          let idx = -1;
          for (let i = entries.length - 1; i >= 0; i--)
            if (keyOf(entries[i]) === prev.lastKey) {
              idx = i; break;
            }
          const fresh = idx >= 0
            ? entries.slice(idx + 1)
            : (entries.length
                && keyOf(entries[entries.length - 1])
                  !== prev.lastKey
              ? entries.slice(-DIAG_RING_CAP) : []);
          if (fresh.length) {
            const batch = fresh.slice(-DIAG_RING_CAP)
              .map((e) => ({ ts: e.ts, level: e.level,
                text: e.text.slice(0, 300) }));
            const warn = batch.filter(
              (e) => e.level === "warn").length;
            const error = batch.filter(
              (e) => e.level === "error").length;
            store.diagWarnTotal =
              (store.diagWarnTotal || 0) + warn;
            store.diagErrorTotal =
              (store.diagErrorTotal || 0) + error;
            store.diagDropped = (store.diagDropped || 0)
              + Math.max(0, fresh.length - DIAG_RING_CAP);
            emitEvent(store, "diag.stream", {
              kind: "batch", entries: batch,
              anomalyCounts: {
                warn: store.diagWarnTotal,
                error: store.diagErrorTotal },
              droppedDiag: store.diagDropped,
              ringCap: DIAG_RING_CAP });
          }
        }
        store.diagBaseline = { count: entries.length,
          lastKey: entries.length
            ? keyOf(entries[entries.length - 1]) : "" };
      } catch (_) { /* Diag 源异常不挡分发 */ }
      lsSet(LS_EVENTS, store);
    })();
    // 块写共用守卫：篇在册 + 未软删 + docHash +
    // 幂等；回 {m, pre}（pre 为写前 docHash）。
    async function guardedMemo(args) {
      const m = byId(args.memoId || args.id);
      if (!m) throw err("note_not_found");
      requireUnlocked(m);
      if (m.deletedAt)
        throw err("invalid_params",
          "memo is soft-deleted: " + m.id);
      const pre = await checkHash(m, args);
      return { m, pre };
    }
    function blockIndex(m, blockId) {
      if (!blockId)
        throw err("invalid_params", "blockId required");
      const idx = (m.doc || []).findIndex(
        (b) => b.id === blockId);
      if (idx < 0)
        throw err("block_not_found",
          "no block with id " + blockId);
      return idx;
    }
    async function blockWriteResult(m, pre, extra) {
      const post = await docHashOf(m);
      return { memoId: m.id, targetId: m.id,
        blockOrder: (m.doc || []).map((b) => b.id),
        docHash: post, preDocHash: pre,
        postDocHash: post, ...extra };
    }
    function nodeText(node) {
      const parts = [];
      const walk = (n) => {
        if (typeof n.text === "string") parts.push(n.text);
        for (const c of n.children || []) walk(c);
      };
      walk(node || {});
      return parts.join(" ");
    }
    // 块型面与 iOS BridgeBodyTools.makeNode
    // 同账（2026-12-28 census 线 J/K Web 同
    // 步）：18 型 creatable，媒体族认已入店
    // fileId 引用不认字节、空源拒不造死块；
    // 引用校验认锁定篇独占拒（在店清单
    // snapshot.attachmentIds 在场才判，缺供
    // 不把故障伪装成不存在，与 iOS 同口径）。
    const TEXT_TYPES = ["paragraph", "heading",
      "todo", "quote", "callout", "codeBlock",
      "mathBlock", "formula"];
    const LIST_TYPES = ["bulleted-list",
      "numbered-list"];
    const CARD_TYPES = ["musicCard", "link-card",
      "imgTextCard", "imageTextRow"];
    const MEDIA_TYPES = ["image", "gallery",
      "attachment"];
    const CREATABLE_TYPES = [...TEXT_TYPES,
      ...LIST_TYPES, ...CARD_TYPES,
      ...MEDIA_TYPES, "divider"];
    function fileRefsIn(value, out = new Set()) {
      if (Array.isArray(value)) {
        for (const v of value) fileRefsIn(v, out);
      } else if (value
          && typeof value === "object") {
        for (const [k, v] of Object.entries(value)) {
          if (k === "fileId"
              && typeof v === "string" && v)
            out.add(v);
          else fileRefsIn(v, out);
        }
      }
      return out;
    }
    function validateMediaRefs(node) {
      const refs = fileRefsIn(node);
      if (!refs.size) return;
      const stored = snapshot.attachmentIds;
      if (Array.isArray(stored)) {
        for (const fid of [...refs].sort())
          if (!stored.includes(fid))
            throw err("attachment_not_found",
              "attachment not in store: " + fid);
      }
      for (const fid of [...refs].sort()) {
        let lockedRef = false;
        let openRef = false;
        for (const m of memos) {
          if (!fileRefsIn(m.doc || []).has(fid))
            continue;
          if (isLocked(m)) lockedRef = true;
          else openRef = true;
        }
        if (lockedRef && !openRef)
          throw err("note_locked",
            "attachment is only referenced by "
            + "a locked note: " + fid);
      }
    }
    function makeBlockNode(spec, fallbackId) {
      const type = spec?.type;
      if (!CREATABLE_TYPES.includes(type))
        throw err("invalid_params",
          "block type must be one of "
          + [...CREATABLE_TYPES].sort().join(","));
      const id = (typeof spec.id === "string"
        && spec.id) ? spec.id : fallbackId;
      if (type === "divider")
        return { id, type };
      if (LIST_TYPES.includes(type)) {
        let items;
        if (Array.isArray(spec.items)) {
          items = spec.items.map((it) => {
            if (typeof it?.text !== "string")
              throw err("invalid_params",
                "list item text required");
            const n = { type: "list-item",
              children: [{ text: it.text }] };
            if (typeof it.checked === "boolean")
              n.attrs = { checked: it.checked };
            return n;
          });
        } else if (typeof spec.text === "string") {
          items = [{ type: "list-item",
            children: [{ text: spec.text }] }];
        }
        if (!items?.length)
          throw err("invalid_params",
            "list block requires items or text");
        const node = { id, type, children: items };
        if (type === "numbered-list") {
          node.attrs = {};
          if (Number.isInteger(spec.start)
              && spec.start > 1)
            node.attrs.start = spec.start;
        }
        return node;
      }
      if (MEDIA_TYPES.includes(type)) {
        if (type === "gallery") {
          let fids = [];
          if (Array.isArray(spec.fileIds))
            fids = spec.fileIds.filter((x) =>
              typeof x === "string" && x);
          else if (Array.isArray(spec.items))
            fids = spec.items.map((x) => x?.fileId)
              .filter((x) =>
                typeof x === "string" && x);
          if (!fids.length)
            throw err("invalid_params",
              "gallery block requires fileIds "
              + "(stored attachment ids)");
          const node = { id, type,
            attrs: { items: fids.map((fileId) =>
              ({ fileId })) },
            children: [] };
          if (typeof spec.caption === "string"
              && spec.caption)
            node.caption = spec.caption;
          return node;
        }
        const fid = spec.fileId;
        if (typeof fid !== "string" || !fid)
          throw err("invalid_params",
            type + " block requires fileId "
            + "(stored attachment id)");
        if (type === "image") {
          const node = { id, type,
            attrs: { fileId: fid }, children: [] };
          if (typeof spec.caption === "string"
              && spec.caption)
            node.caption = spec.caption;
          return node;
        }
        const attrs = { fileId: fid,
          name: (typeof spec.name === "string"
            && spec.name) ? spec.name : fid };
        if (Number.isInteger(spec.size)
            && spec.size >= 0)
          attrs.size = spec.size;
        return { id, type, attrs, children: [] };
      }
      if (CARD_TYPES.includes(type)) {
        if (type === "musicCard"
            || type === "link-card") {
          const url = spec.url;
          if (typeof url !== "string"
              || !(url.startsWith("http://")
                || url.startsWith("https://")))
            throw err("invalid_params",
              "card block requires http(s) url");
          const node = { id, type, url,
            status: "loading" };
          if (typeof spec.title === "string"
              && spec.title)
            node.title = spec.title;
          return node;
        }
        return { id, type,
          text: typeof spec.text === "string"
            ? spec.text : "" };
      }
      if (typeof spec.text !== "string")
        throw err("invalid_params",
          "block text required");
      const node = { id, type,
        children: [{ text: spec.text }] };
      if (type === "heading")
        node.attrs = { level: Math.min(3,
          Math.max(1, spec.level || 2)) };
      if (type === "todo")
        node.attrs = { checked: !!spec.checked };
      if (type === "callout") {
        const v = String(spec.variant || "note")
          .toLowerCase();
        node.calloutType = ["note", "warning",
          "tip", "important", "caution"]
          .includes(v) ? v : "note";
      }
      if (type === "codeBlock" && spec.lang)
        node.attrs = { lang: spec.lang };
      return node;
    }
    const handlers = {
      async notes_list(args) {
        let items = memos.filter((m) =>
          args.includeDeleted || !m.deletedAt);
        const limit = Math.min(100, Math.max(1,
          args.limit || 20));
        const offset = Math.max(0,
          parseInt(args.cursor || "0", 10) || 0);
        const slice = items.slice(offset, offset + limit);
        const summaries = await Promise.all(
          slice.map(summary));
        const page = trimPage(summaries, (pg) => ({
          items: pg, total: items.length,
          nextCursor: String(offset + pg.length) }));
        const out = { items: page, total: items.length };
        if (offset + page.length < items.length)
          out.nextCursor = String(offset + page.length);
        return out;
      },
      async notes_get(args) {
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        const s = fitSummary(await summary(m));
        const all = m.doc || [];
        const offset = Math.max(0,
          Number.isInteger(args.blockCursor)
            ? args.blockCursor : 0);
        const maxBlocks = Math.min(100, Math.max(1,
          args.maxBlocks || 50));
        const textOffset = Math.max(0,
          Number.isInteger(args.blockTextOffset)
            ? args.blockTextOffset : 0);
        s.totalBlocks = all.length;
        // 单块文本续读：blockTextOffset>0 或首块
        // 本身超预算时回文本分片形（一期契约）。
        const first = all[offset];
        if (first && (textOffset > 0
            || jsonBytes({ ...s, blocks: [first] })
              > LIMITS.payloadBytes)) {
          const text = nodeText(first);
          const chunk = utf8Slice(text, textOffset,
            Math.max(1024, LIMITS.payloadBytes - 4096));
          const block = { id: first.id,
            type: first.type || "", index: offset,
            text: chunk.text, textTruncated: true,
            textBytes: chunk.totalBytes };
          if (chunk.nextOffset !== null) {
            block.nextTextOffset = chunk.nextOffset;
            s.blocks = [block];
            s.nextBlockCursor = offset;
            s.nextBlockTextOffset = chunk.nextOffset;
          } else {
            s.blocks = [block];
            if (offset + 1 < all.length)
              s.nextBlockCursor = offset + 1;
          }
          return s;
        }
        let page = all.slice(offset, offset + maxBlocks);
        while (page.length > 1 && jsonBytes(
            { ...s, blocks: page,
              nextBlockCursor: offset + page.length })
            > LIMITS.payloadBytes) page.pop();
        s.blocks = page;
        if (offset + page.length < all.length)
          s.nextBlockCursor = offset + page.length;
        return s;
      },
      async export_note(args) {
        // 多篇 ids 合并（2026-12-28，与 iOS
        // 同形）：md/html 认 snapshot 逐篇
        // 内容按 ids 序合并，任一缺供如实回
        // tool_unavailable_on_web 不部分
        // 导出；上限/分块/metaOnly 同单篇。
        if (args.ids !== undefined) {
          const ids = args.ids;
          if (!Array.isArray(ids) || ids.length < 2
              || ids.length > 50
              || ids.some((x) => !x
                || typeof x !== "string")
              || new Set(ids).size !== ids.length)
            throw err("invalid_params",
              "ids must be 2...50 unique memo ids");
          const format = args.format || "md";
          if (!["md", "html"].includes(format))
            throw err("invalid_params",
              "multi-note export format must be "
              + "md or html (zip/pdf/card binary "
              + "does not cross the bridge)");
          const parts = [];
          const notes = [];
          for (const id of ids) {
            const m = byId(id);
            if (!m) throw err("note_not_found",
              "no memo with id " + id);
            requireUnlocked(m);
            const c = format === "html"
              ? (html[m.id] ?? null)
              : (md[m.id] ?? null);
            if (c === null)
              throw err("tool_unavailable_on_web",
                "export " + format
                + " not in snapshot for " + id);
            parts.push(c);
            notes.push({ id: m.id,
              title: m.title || "",
              docHash: await docHashOf(m),
              missingFiles: [] });
          }
          const content = parts.join(
            format === "md" ? "\n\n---\n\n" : "\n");
          const bytes = enc.encode(content).length;
          const metaOnly = !!args.metaOnly;
          const out = { ids, format,
            package: "merge", bytes, notes,
            audit: {
              nonEmpty: content.trim().length > 0,
              noDeadRef: !content.includes(
                "attachment://"),
              hasBom:
                content.charCodeAt(0) === 0xFEFF,
            } };
          const chunkArgs = metaOnly
            ? null : parseChunkArgs(args);
          if (chunkArgs) {
            const chunk = utf8Slice(content,
              chunkArgs.offset, chunkArgs.maxBytes);
            out.content = chunk.text;
            out.offset = chunkArgs.offset;
            out.returnedBytes = chunk.returnedBytes;
            if (chunk.nextOffset !== null)
              out.nextOffset = chunk.nextOffset;
            return out;
          }
          if (!metaOnly
              && bytes > LIMITS.exportBytes)
            throw err("export_too_large");
          if (!metaOnly) out.content = content;
          return out;
        }
        if (!args.id)
          throw err("invalid_params", "id required");
        const format = args.format || "md";
        if (!["md", "html", "pdf", "card"]
            .includes(format))
          throw err("invalid_params",
            "format must be md, html, pdf or card");
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        // pdf/card 宿主面 Web 无对应生产链（打印/
        // 原生合成），诚实回平台不可用不冒充核对。
        if (format === "pdf" || format === "card")
          throw err("tool_unavailable_on_web",
            "export " + format
            + " not available on web host");
        const content = format === "html"
          ? (html[m.id] ?? null) : (md[m.id] ?? null);
        if (content === null)
          throw err("tool_unavailable_on_web",
            "export " + format + " not in snapshot");
        const bytes = enc.encode(content).length;
        const metaOnly = !!args.metaOnly;
        const audit = {
          nonEmpty: content.trim().length > 0,
          noDeadRef:
            !content.includes("attachment://"),
          hasBom: content.charCodeAt(0) === 0xFEFF,
          hasChrome: content.includes(
            "moment-export-header"),
        };
        // 分块续读（一期契约）：带 offset/maxBytes
        // 逐块有界、总长不受 512KiB 单回上限；
        // metaOnly 时不回 content，分块参数忽略。
        const chunkArgs = metaOnly
          ? null : parseChunkArgs(args);
        if (chunkArgs) {
          const chunk = utf8Slice(content,
            chunkArgs.offset, chunkArgs.maxBytes);
          const out = { id: m.id, title: m.title || "",
            format, content: chunk.text, bytes,
            offset: chunkArgs.offset,
            returnedBytes: chunk.returnedBytes,
            docHash: await docHashOf(m),
            missingFiles: [], audit };
          if (chunk.nextOffset !== null)
            out.nextOffset = chunk.nextOffset;
          return out;
        }
        if (!metaOnly && bytes > LIMITS.exportBytes)
          throw err("export_too_large");
        const out = { id: m.id, title: m.title || "",
          format, bytes, docHash: await docHashOf(m),
          missingFiles: [], audit };
        if (!metaOnly) out.content = content;
        return out;
      },
      async app_state() {
        const active = memos.filter((m) => !m.deletedAt);
        return { platform: "web", memoCount: active.length,
          pendingDeletionCount: memos.length - active.length,
          libraryHash: await sha256Hex(enc.encode(
            memos.map((m) => m.id).sort().join(","))),
          dbOpen: true, loadFailed: false };
      },
      async bridge_status() {
        return { platform: "web", enabled: true,
          paired: false, localHost: true,
          protocolVersion: REGISTRY.protocolVersion,
          tools: REGISTRY.tools.length,
          implementedTools: [...IMPLEMENTED].sort(),
          implementedCount: IMPLEMENTED.size,
          testOnlyTools: [...TESTONLY].sort(),
          eventsTransport: "web-local",
          eventSealing: false,
          eventTopics: [...EVENT_TOPICS],
          queueTransport: "web-local",
          queueEnqueue: true,
          queueDrain: true,
          queueSealedAtRest: true,
          queuePendingMax: QUEUE_PENDING_MAX,
          uiDriveAvailable: typeof hooks.uiDrive
            === "function",
          dataQuotaBytes: DATA_QUOTA_BYTES };
      },
      async rescue_status() {
        const arm = rescueState.arm;
        return { platform: "web",
          safeMode: !!rescueState.safeMode,
          readOnly: !!rescueState.readOnly,
          readOnlyOpen: !!rescueState.readOnly,
          bootMode: snapRescue.bootMode || {
            mode: rescueState.safeMode
              ? "safe" : "normal",
            safe: !!rescueState.safeMode },
          safeModeArm: arm
            ? { armed: true,
                commandId: arm.commandId || "",
                armedAtMs: arm.armedAtMs || 0,
                reason: arm.reason || "" }
            : { armed: false,
                ...(rescueState.armAudit
                  ? { lastAudit: rescueState.armAudit }
                  : {}) },
          sentinel: snapRescue.sentinel || {
            exists: false, busy: false, step: "",
            streak: 0,
            lastRescueAction: rescueState.lastAction,
            lastRescueAtMs: rescueState.lastActionAtMs },
          dbOpen: snapRescue.dbOpen ?? true,
          diagTodayCount: snapRescue.diagTodayCount
            ?? diagEntries({}).length,
          diagArchiveCount: snapRescue.diagArchiveCount
            ?? (lsGet("moment_diag_archives_v1")
              || []).length,
          dispatcherForm: "web-local" };
      },
      async diag_stream_snapshot(args) {
        const limit = Math.min(200, Math.max(1,
          args.limit || 100));
        // entries 认 diagEntries 真源（snapshot
        // 无 diag 时回落 LS 当天账、同 diag_tail）：
        // 归一 {ts,level,text}、trace 不入、文本
        // 截 300 同 diag.stream batch；旧认快照
        // 原始切片致空供/字符串条目消费方全空。
        const norm = diagEntries({})
          .filter((e) => e.level !== "trace");
        const entries = byteGuard(norm.slice(-limit)
          .map((e) => ({ ts: e.ts, level: e.level,
            text: e.text.slice(0, 300) })));
        return { entries,
          droppedDiag: Math.max(0,
            norm.length - DIAG_RING_CAP),
          anomalyCount: entries.filter((e) =>
            e.level === "warn"
              || e.level === "error").length,
          ringCount: Math.min(norm.length, DIAG_RING_CAP),
          ringCap: DIAG_RING_CAP,
          anomalyCounts: {
            warn: norm.filter(
              (e) => e.level === "warn").length,
            error: norm.filter(
              (e) => e.level === "error").length } };
      },
      async notes_create(args) {
        if (idemOnce(args)) return { deduped: true };
        const now = new Date().toISOString();
        const id = "m-" + Math.random().toString(36).slice(2, 10)
          + "-" + Date.now().toString(36);
        const doc = (args.blocks || []).map((b, i) =>
          makeBlockNode(
            { type: "paragraph", ...b },
            id + "-b" + i));
        for (const n of doc) validateMediaRefs(n);
        const memo = { id, title: args.title || "",
          createdAt: now, updatedAt: now, doc };
        memos.unshift(memo);
        ops.push({ op: "create", id });
        emitNotes("created", id);
        return { targetId: id, docHash: await docHashOf(memo) };
      },
      async editor_insert_block(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        const b = args.block || {};
        m.doc = m.doc || [];
        const node = makeBlockNode(
          { type: "paragraph", ...b },
          m.id + "-b" + m.doc.length + "-"
            + Date.now().toString(36));
        validateMediaRefs(node);
        if (m.doc.some((x) => x.id === node.id))
          throw err("invalid_params",
            "block id already exists: " + node.id);
        let insertAt = m.doc.length;
        if (typeof args.toIndex === "number")
          insertAt = Math.min(Math.max(0, args.toIndex),
            m.doc.length);
        else if (args.beforeBlockId)
          insertAt = blockIndex(m, args.beforeBlockId);
        else if (args.afterBlockId)
          insertAt = blockIndex(m, args.afterBlockId) + 1;
        m.doc.splice(insertAt, 0, node);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "insert_block", id: m.id });
        emitNotes("updated", m.id);
        return { targetId: m.id, blockId: node.id,
          index: insertAt, docHash: await docHashOf(m) };
      },
      async notes_soft_delete(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        m.deletedAt = Date.now();
        ops.push({ op: "soft_delete", id: m.id });
        emitNotes("trashed", m.id);
        return { targetId: m.id };
      },
      async notes_search(args) {
        const query = String(args.query || "").trim();
        if (!query)
          throw err("invalid_params", "query required");
        const needle = query.toLowerCase();
        // 锁定篇只认标题命中，正文命中不回
        // （防查询词探正文侧信道）。
        const matched = memos.filter((m) => !m.deletedAt
          && ((m.title || "").toLowerCase().includes(needle)
            || (!isLocked(m)
              && plainText(m).toLowerCase()
                  .includes(needle))));
        const limit = Math.min(100, Math.max(1,
          args.limit || 20));
        const offset = Math.max(0,
          parseInt(args.cursor || "0", 10) || 0);
        const summaries = await Promise.all(matched
          .slice(offset, offset + limit).map(summary));
        const page = trimPage(summaries, (pg) => ({
          items: pg, totalMatched: matched.length,
          nextCursor: String(offset + pg.length) }));
        const out = { items: page,
          totalMatched: matched.length };
        if (offset + page.length < matched.length)
          out.nextCursor = String(offset + page.length);
        return out;
      },
      async diag_tail(args) {
        const all = diagEntries(args);
        const minRank = levelRank(args.minLevel || "all");
        let filtered = all.filter(
          (e) => levelRank(e.level) >= minRank);
        if (typeof args.beforeTs === "number")
          filtered = filtered.filter(
            (e) => e.ts === null || e.ts < args.beforeTs);
        const limit = Math.min(200, Math.max(1,
          args.limit || 50));
        const page = byteGuard(filtered.slice(-limit));
        const out = { scope: args.scope || "today",
          entries: page, returned: page.length };
        if (page.length < filtered.length && page.length
            && page[0].ts !== null)
          out.nextBeforeTs = page[0].ts;
        if (args.archiveStamp)
          out.archiveStamp = args.archiveStamp;
        return out;
      },
      async diag_search(args) {
        const query = args.query;
        if (!query || typeof query !== "string")
          throw err("invalid_params", "query required");
        const all = diagEntries(args);
        let matched;
        if (args.regex) {
          let re;
          try {
            if (query.length > 200) throw new Error("long");
            re = new RegExp(query);
          } catch (_) {
            throw err("invalid_params", "bad regex");
          }
          matched = all.filter((e) => re.test(e.text));
        } else {
          matched = all.filter(
            (e) => e.text.includes(query));
        }
        const limit = Math.min(200, Math.max(1,
          args.limit || 50));
        const page = byteGuard(matched.slice(-limit));
        return { scope: args.scope || "today", query,
          totalMatched: matched.length,
          entries: page, returned: page.length };
      },
      async editor_update_block(args) {
        const { m, pre } = await guardedMemo(args);
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        let node = m.doc[idx];
        const type = node.type || "";
        let touched = false;
        if (LIST_TYPES.includes(type)
            && Array.isArray(args.items)) {
          node = makeBlockNode({ type,
            id: args.blockId, items: args.items,
            start: args.start }, args.blockId);
          touched = true;
        } else if (type === "numbered-list"
            && Number.isInteger(args.start)) {
          node = { ...node,
            attrs: { ...(node.attrs || {}) } };
          if (args.start > 1)
            node.attrs.start = args.start;
          else delete node.attrs.start;
          touched = true;
        } else if (CARD_TYPES.includes(type)
            || MEDIA_TYPES.includes(type)) {
          node = { ...node,
            attrs: { ...(node.attrs || {}) } };
          if (type === "imgTextCard"
              || type === "imageTextRow") {
            if (typeof args.text === "string") {
              node.text = args.text;
              touched = true;
            }
            if (typeof args.fileId === "string"
                && args.fileId) {
              node.attrs.fileId = args.fileId;
              touched = true;
            }
          }
          if (type === "attachment"
              && typeof args.name === "string"
              && args.name) {
            node.attrs.name = args.name;
            touched = true;
          }
          if ((type === "image"
              || type === "gallery")
              && typeof args.caption === "string") {
            if (args.caption)
              node.caption = args.caption;
            else delete node.caption;
            touched = true;
          }
          if (type === "musicCard"
              || type === "link-card") {
            if (typeof args.url === "string") {
              if (!(args.url.startsWith("http://")
                  || args.url
                    .startsWith("https://")))
                throw err("invalid_params",
                  "card url must be http(s)");
              node.url = args.url;
              node.status = "loading";
              touched = true;
            }
            if (typeof args.title === "string") {
              node.title = args.title;
              touched = true;
            }
          }
          if (!Object.keys(node.attrs).length)
            delete node.attrs;
          if (touched && args.fileId !== undefined)
            validateMediaRefs(node);
        } else if (TEXT_TYPES.includes(type)) {
          node = { ...node,
            attrs: { ...(node.attrs || {}) } };
          if (typeof args.text === "string") {
            node.children = [{ text: args.text }];
            touched = true;
          }
          if (type === "todo"
              && typeof args.checked === "boolean") {
            node.attrs.checked = args.checked;
            touched = true;
          }
          if (type === "heading"
              && typeof args.level === "number") {
            node.attrs.level =
              Math.min(3, Math.max(1, args.level));
            touched = true;
          }
          if (type === "codeBlock" && "lang" in args) {
            if (args.lang) node.attrs.lang = args.lang;
            else delete node.attrs.lang;
            touched = true;
          }
          if (!Object.keys(node.attrs).length)
            delete node.attrs;
          if (type === "callout"
              && typeof args.variant === "string") {
            const v = args.variant.toLowerCase();
            node.calloutType = ["note", "warning", "tip",
              "important", "caution"].includes(v)
              ? v : "note";
            touched = true;
          }
        }
        if (!touched)
          throw err("invalid_params",
            "no updatable field for block type " + type
            + " (text/checked/level/variant/lang/"
            + "items/start/caption/url/title/name/"
            + "fileId)");
        m.doc[idx] = node;
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "update_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, index: idx });
      },
      async editor_set_block_type(args) {
        const { m, pre } = await guardedMemo(args);
        if (!CREATABLE_TYPES.includes(args.type))
          throw err("invalid_params",
            "type must be one of "
            + [...CREATABLE_TYPES].sort().join(","));
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        const old = m.doc[idx];
        const oldType = old.type || "";
        const spec = { type: args.type, id: old.id };
        if (LIST_TYPES.includes(args.type)) {
          if (LIST_TYPES.includes(oldType))
            spec.items = (old.children || []).map(
              (c) => ({ text: nodeText(c) }));
          else spec.text = nodeText(old);
          if (args.start !== undefined)
            spec.start = args.start;
        } else if (args.type !== "divider") {
          spec.text = LIST_TYPES.includes(oldType)
            ? (old.children || [])
                .map((c) => nodeText(c)).join("\n")
            : nodeText(old);
          for (const k of ["level", "checked",
              "variant", "lang", "url", "title",
              "start", "fileId", "fileIds",
              "items", "caption", "name"])
            if (args[k] !== undefined)
              spec[k] = args[k];
        }
        const node = makeBlockNode(spec, old.id);
        validateMediaRefs(node);
        m.doc[idx] = node;
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "set_block_type", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, fromType: oldType,
            toType: args.type, index: idx });
      },
      async editor_delete_block(args) {
        const { m, pre } = await guardedMemo(args);
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        const [removed] = m.doc.splice(idx, 1);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "delete_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre, {
          deletedBlock: { id: args.blockId,
            type: removed.type || "", index: idx } });
      },
      async editor_move_block(args) {
        const { m, pre } = await guardedMemo(args);
        const from = blockIndex(m, args.blockId);
        if (typeof args.toIndex !== "number"
            && !args.beforeBlockId && !args.afterBlockId)
          throw err("invalid_params",
            "one of toIndex/beforeBlockId/"
            + "afterBlockId is required");
        if (idemOnce(args)) return { deduped: true };
        const [moving] = m.doc.splice(from, 1);
        let insertAt;
        try {
          if (typeof args.toIndex === "number")
            insertAt = Math.min(Math.max(0, args.toIndex),
              m.doc.length);
          else if (args.beforeBlockId)
            insertAt = blockIndex(m, args.beforeBlockId);
          else
            insertAt = blockIndex(m, args.afterBlockId) + 1;
        } catch (e) {
          m.doc.splice(from, 0, moving);
          throw e;
        }
        m.doc.splice(insertAt, 0, moving);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "move_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, fromIndex: from,
            index: insertAt });
      },
      async notes_restore_deleted(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        if (!m.deletedAt)
          throw err("invalid_params",
            "memo is not soft-deleted: " + m.id);
        if (idemOnce(args)) return { deduped: true };
        delete m.deletedAt;
        ops.push({ op: "restore_deleted", id: m.id });
        emitNotes("restored", m.id);
        const s = await summary(m);
        s.targetId = m.id;
        s.postDocHash = s.docHash;
        return s;
      },
      async plugins_list() {
        const installedMap =
          pluginStore.loadInstalled();
        // 只补拉 meta（计数/store 行/更新判定认
        // slim），不为列表全量拉页；已加载条目仅
        // 给 store 行补 description/apiVersion。
        if (!pluginIndexCache.meta
            && pluginIndexCache.state !== "loading")
          fetchPluginMeta(false).catch(() => {});
        const meta = pluginIndexCache.meta;
        const slim = meta ? meta.slim : [];
        const loadedById = new Map(
          pluginIndexCache.entries.map(
            (p) => [p.id, p]));
        const updates = pluginStore.updatesOf(
          slim, installedMap);
        const installed = Object.values(installedMap)
          .map((rec) => {
            const m = rec.manifest || {};
            const up = updates[m.id];
            const row = { id: m.id, name: m.name,
              version: m.version, author: m.author,
              apiVersion: m.apiVersion,
              enabled: rec.enabled !== false,
              unsigned: !m.publicKey,
              signed: !!m.publicKey,
              tools: m.tools || [],
              hasConfig: !!(m.config || []).length,
              configFieldCount:
                (m.config || []).length,
              updateAvailable: !!up };
            if (up) row.storeVersion = up.version;
            // 授权态只读扩（2026-12-28 缺口
            // 补齐，与 iOS 同形）：声明+授权现
            // 读各面单源，勾选不可远程代勾。
            const Cmd = global.MomentPluginCommands;
            const Trg = global.MomentPluginTriggers;
            const Net = global.MomentPluginNet;
            const AI = global.MomentPluginAI;
            row.commands = Cmd
              ? Cmd.declaredCommands(m).map((c) => ({
                  id: c.id, title: c.title,
                  placements: c.placements }))
              : [];
            const trgGrant = Trg
              ? Trg.createStore().grantOf(m.id)
              : { granted: false, policies: {} };
            row.triggers = (m.triggers || [])
              .map((t) => ({ id: t.id,
                kind: t.kind,
                commandId: t.commandId || null,
                confirmPolicy:
                  trgGrant.policies?.[t.id]
                  || t.confirmPolicy || null }));
            const netDecl = Net
              ? Net.validateDeclaration(m).entries
              : [];
            const netGrant = Net
              ? Net.loadGrants(m.id)
              : { net: false, netEntries: [] };
            row.net = {
              declared: netDecl.map((e) => ({
                host: e.host, methods: e.methods,
                paths: e.paths,
                credentialSlot:
                  e.credentialSlot || null,
                entryKey: Net.entryKey(e) })),
              granted: !!netGrant.net,
              grantedEntries: netGrant.netEntries,
            };
            const aiDecl = AI
              ? AI.declarationOf(m) : null;
            const aiGrant = AI
              ? AI.loadGrant(m.id)
              : { ai: false, modes: [] };
            const grantedModes = AI
              ? AI.effectiveModes(m, aiGrant) : [];
            row.ai = {
              declaredModes: aiDecl
                ? aiDecl.modes : [],
              grantedModes,
              granted: grantedModes.length > 0,
            };
            row.grants = {
              commands: Cmd
                ? !!Cmd.loadGrant(m.id).commands
                : false,
              triggers: !!trgGrant.granted,
              net: !!netGrant.net,
              ai: grantedModes.length > 0,
            };
            const fams = styleFamiliesOf(
              m.id, installedMap);
            if (fams.length) row.style = {
              families: fams,
              current: fams.filter(
                (f) => styleSelectedId(f) === m.id),
            };
            return row;
          });
        // store 行认 slim（id/name/version+
        // installed/updateAvailable，与 iOS 同
        // 形）；description/apiVersion 仅该条目
        // 已加载（滚动到/定位过）才带，未加载不
        // 造空值冒充。
        const store = slim.map((p) => {
          const cur = installedMap[p.id];
          const row = { id: p.id, name: p.name,
            version: p.version,
            installed: !!cur,
            updateAvailable: !!updates[p.id] };
          const loaded = loadedById.get(p.id);
          if (loaded) {
            row.description = loaded.description || "";
            row.apiVersion = loaded.apiVersion;
          }
          if (cur)
            row.installedVersion =
              cur.manifest.version;
          return row;
        });
        const index = { state:
            pluginIndexCache.state,
          count: meta ? meta.total : 0 };
        if (pluginIndexCache.updatedAtMs)
          index.updatedAtMs =
            pluginIndexCache.updatedAtMs;
        return { installed, store,
          counts: { installed: installed.length,
            enabled: installed
              .filter((r) => r.enabled).length,
            store: meta ? meta.total : 0,
            updates: Object.keys(updates).length },
          updateCount: Object.keys(updates).length,
          index };
      },
      async plugin_config_get(args) {
        if (!args.pluginId)
          throw err("invalid_params",
            "pluginId required");
        const rec = pluginStore
          .loadInstalled()[args.pluginId];
        if (!rec)
          throw err("plugin_not_found",
            "plugin not installed: "
            + args.pluginId);
        const m = rec.manifest || {};
        const C = global.MomentPluginConfig;
        const fields = C ? C.fieldStates(m)
          .map((st) => {
            const row = { key: st.key,
              type: st.type, label: st.label,
              required: st.required,
              hasValue: st.hasValue,
              value: st.type === "secret"
                ? null
                : (st.value === undefined
                  ? null : st.value) };
            if (st.options) row.options = st.options;
            return row;
          }) : [];
        return { pluginId: m.id, name: m.name,
          version: m.version,
          enabled: rec.enabled !== false,
          fields,
          missingRequired: C
            ? C.missingRequired(m) : [] };
      },
      // ── plugins_run 远程运行（2026-12-28
      // 缺口补齐 implemented 缺）：认已安装记
      // 录 parse+verify 后调 runPlugin 单源，
      // 内层 memos/ops 并回外层（同快照派生
      // 整体替换/追加，apply 认差分落盘）。
      // hooks 只透传外层既有面：confirm 缺钩
      // 子默认拒不假确认；net/ai/attachments
      // 钩子面板专属，relay 路径缺席即该面
      // 不可用回码不虚报。runId 登记模块级
      // 保留 20 次。
      async plugins_run(args) {
        if (args.runId) {
          const rec = PLUGIN_RUNS.get(args.runId);
          if (!rec)
            throw err("plugin_run_not_found",
              "unknown runId: " + args.runId);
          return { ...rec };
        }
        const pluginId = args.pluginId;
        if (!pluginId || typeof pluginId !== "string")
          throw err("invalid_params",
            "pluginId or runId required");
        const waitMs = args.waitMs === undefined
          ? 0 : args.waitMs;
        if (!Number.isInteger(waitMs)
            || waitMs < 0 || waitMs > 15000)
          throw err("invalid_params",
            "waitMs must be 0...15000");
        const rec = pluginStore
          .loadInstalled()[pluginId];
        if (!rec)
          throw err("plugin_not_found",
            "plugin not installed: " + pluginId);
        if (rec.enabled === false)
          throw err("plugin_disabled",
            "plugin disabled: " + pluginId);
        const pkg = parsePackage(rec.source);
        await verifyPackage(pkg, {
          allowUnsigned:
            lsGet("moment_web_dev_mode_v1") === true,
        });
        const runId = "run-"
          + Date.now().toString(36) + "-"
          + Math.random().toString(36).slice(2, 8);
        const started = Date.now();
        const entry = { runId, pluginId,
          status: "running", calls: 0 };
        PLUGIN_RUNS.set(runId, entry);
        while (PLUGIN_RUNS.size > 20)
          PLUGIN_RUNS.delete(
            PLUGIN_RUNS.keys().next().value);
        const task = (async () => {
          try {
            const out = await runPlugin(
              pkg, snapshot, grants, {
                ...hooks,
                onCall: () => { entry.calls++; },
                sourcePluginId: pluginId,
              });
            memos.splice(0, memos.length,
              ...out.memos);
            ops.push(...out.ops);
            Object.assign(entry, { status: "done",
              ok: true, result: out.result,
              ms: Date.now() - started });
          } catch (e) {
            Object.assign(entry, { status: "done",
              ok: false,
              code: e.code || "plugin_run_failed",
              message: e.message || String(e),
              ms: Date.now() - started });
          }
          return entry;
        })();
        if (waitMs > 0)
          await Promise.race([task,
            new Promise((r) =>
              setTimeout(r, waitMs))]);
        return { ...entry };
      },
      // ── plugins_manage（ops+两段+hostOnly，
      // 2026-12-28 缺口补齐）：install/update
      // 仅索引件，下载 sha 对账/parse/verify/
      // declarationCheck/indexEntryMismatch
      // 认面板 installChain 同校验链单源件，
      // 只不复用其 UI confirm 步——权限 diff/
      // 换钥回码拒须扩展页确认。config_set
      // 非密认 config.js save 整批校验，
      // secret 键在场整批拒。侧载/授权勾选/
      // 开发者模式不开放。
      async plugins_manage(args) {
        const op = args.op;
        const pluginId = args.pluginId;
        if (!["install", "update", "uninstall",
              "set_enabled", "config_set",
              "set_current"]
            .includes(op)
            || !pluginId
            || typeof pluginId !== "string")
          throw err("invalid_params",
            "op and pluginId required");
        requireIdemKey(args);
        if (idemOnce(args)) return { deduped: true };
        const installed = pluginStore.loadInstalled();
        const existing = installed[pluginId];
        const saveInstalled = () =>
          lsSet(LS_PLUGINS, installed);
        if (op === "uninstall") {
          if (!existing)
            throw err("plugin_not_found",
              "plugin not installed: " + pluginId);
          // 清理认面板卸载同集：各面授权/配
          // 置与 secret/数据隔离区，零残留。
          global.MomentPluginNet?.clearGrant(pluginId);
          if (global.MomentPluginAI) {
            global.MomentPluginAI.clearGrant(pluginId);
            global.MomentPluginAI.clearUsage(pluginId);
          }
          global.MomentPluginCommands
            ?.clearGrant(pluginId);
          global.MomentPluginConfig
            ?.clearPlugin(pluginId);
          clearPluginData(pluginId);
          delete installed[pluginId];
          saveInstalled();
          return { op, pluginId, uninstalled: true };
        }
        if (op === "set_enabled") {
          if (!existing)
            throw err("plugin_not_found",
              "plugin not installed: " + pluginId);
          if (typeof args.enabled !== "boolean")
            throw err("invalid_params",
              "enabled(bool) required");
          existing.enabled = args.enabled;
          saveInstalled();
          return { op, pluginId,
            enabled: args.enabled };
        }
        if (op === "set_current") {
          // 样式/主题设为当前（ops+两段同门，
          // 不走 ui 第四层）：只写各族选择键
          // 单源，旧件自动回未设置；主题族
          // refresh 重派生根属性。current 缺省
          // true，false=恢复该族默认。
          if (!existing)
            throw err("plugin_not_found",
              "plugin not installed: " + pluginId);
          const want = args.current === undefined
            ? true : args.current;
          if (typeof want !== "boolean")
            throw err("invalid_params",
              "current(bool) required");
          const fams = styleFamiliesOf(
            pluginId, installed);
          if (!fams.length)
            throw err("plugin_not_style",
              "plugin declares no style family: "
              + pluginId);
          if (want && existing.enabled === false)
            throw err("plugin_disabled",
              "disabled plugin cannot be current: "
              + pluginId);
          for (const fam of fams) {
            const mod = STYLE_FAMILIES.find(
              ([f]) => f === fam)[1];
            global[mod].saveSelected(
              want ? pluginId : null);
          }
          if (fams.includes("theme")
              && global.MomentThemeLayout)
            global.MomentThemeLayout.refresh(
              installed);
          const selected = {};
          for (const fam of fams)
            selected[fam] = styleSelectedId(fam);
          return { op, pluginId, families: fams,
            current: want, selected };
        }
        if (op === "config_set") {
          if (!existing)
            throw err("plugin_not_found",
              "plugin not installed: " + pluginId);
          const values = args.values;
          if (!values || typeof values !== "object"
              || Array.isArray(values)
              || !Object.keys(values).length)
            throw err("invalid_params",
              "values object required");
          const m = existing.manifest || {};
          const fields = new Map(
            (m.config || []).map((f) => [f.key, f]));
          for (const key of Object.keys(values)) {
            const f = fields.get(key);
            if (!f)
              throw err("invalid_params",
                "plugin config key undeclared: "
                + key);
            if (f.type === "secret")
              throw err(
                "plugin_config_secret_ui_only",
                "secret config is UI-only: " + key);
          }
          const C = global.MomentPluginConfig;
          if (!C)
            throw err("tool_unavailable_on_web",
              "config module unavailable");
          const r = await C.save(m, values);
          return { op, pluginId, saved: r.saved,
            cleared: r.cleared,
            missingRequired: C.missingRequired(m) };
        }
        // install / update：仅索引件。
        if (op === "update" && !existing)
          throw err("plugin_not_found",
            "plugin not installed: " + pluginId);
        // 按 id 定位：已加载直接认，未加载认
        // slim.page 只拉该页（fetchEntryById 单
        // 源），不全量拉索引；已加载时后台刷
        // meta 保更新账新鲜（同旧口径不阻塞）。
        const entry =
          await fetchStoreEntryById(pluginId);
        if (entry)
          fetchPluginMeta(true).catch(() => {});
        if (!entry)
          throw err("plugin_not_in_index",
            "plugin not in store index (index-only "
            + "install): " + pluginId);
        if (existing) {
          const cmp = compareVersion(entry.version,
            existing.manifest.version);
          if (cmp === 0)
            throw err("plugin_already_installed",
              "already installed at "
              + entry.version);
          if (cmp !== null && cmp < 0)
            throw err("plugin_downgrade_rejected",
              "index version " + entry.version
              + " older than installed "
              + existing.manifest.version);
        }
        const resp = await fetch(entry.url);
        if (!resp.ok)
          throw err("plugin_download_failed",
            "download failed: HTTP " + resp.status);
        const source = await resp.text();
        const bytes = enc.encode(source);
        if (bytes.length > LIMITS.scriptBytes)
          throw err("plugin_script_too_large");
        if (await sha256Hex(bytes) !== entry.sha256)
          throw err("plugin_sha_mismatch",
            "sha256 mismatch with index entry");
        const pkg = parsePackage(source);
        const m = pkg.manifest;
        await verifyPackage(pkg, {
          allowUnsigned:
            lsGet("moment_web_dev_mode_v1") === true,
        });
        declarationCheck(m);
        const mismatch = indexEntryMismatch(entry, m);
        if (mismatch.length)
          throw err("plugin_index_mismatch",
            mismatch.join(","));
        if (existing
            && existing.manifest.publicKey
              !== m.publicKey)
          throw err(
            "plugin_key_change_confirmation_required",
            "signing key changed; confirm the new "
            + "fingerprint in the extensions page");
        if (existing) {
          const faces = permissionDiffFaces(
            existing.manifest, m);
          if (faces.length)
            throw err(
              "plugin_permission_diff_confirmation_required",
              "permission declaration changed ("
              + faces.join(",")
              + "); confirm in the extensions page");
        }
        if (global.MomentPluginConfig)
          global.MomentPluginConfig.reconcile(
            existing ? existing.manifest : null, m,
            { keyChanged: false });
        installed[pluginId] = { manifest: m, source,
          display: { name: entry.name,
            description: entry.description,
            nameI18n: entry.nameI18n,
            descriptionI18n: entry.descriptionI18n,
            icon: entry.icon || null },
          enabled: existing
            ? existing.enabled !== false : true };
        saveInstalled();
        return { op, pluginId, version: m.version,
          installed: true,
          enabled: installed[pluginId].enabled,
          update: !!existing };
      },
      // ── notes_update_meta（write，2026-12-28
      // 缺口补齐）：title/pinned 至少一项，
      // 守卫同正文写（锁定拒/docHash/幂等/
      // 已软删拒），落盘认 memos 差分。
      async notes_update_meta(args) {
        const memoId = args.memoId;
        if (!memoId)
          throw err("invalid_params",
            "memoId required");
        requireIdemKey(args);
        const m = byId(memoId);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        if (m.deletedAt)
          throw err("invalid_params",
            "memo is in recycle bin: " + memoId);
        if (args.title === undefined
            && args.pinned === undefined)
          throw err("invalid_params",
            "title or pinned required");
        if (args.title !== undefined
            && (typeof args.title !== "string"
              || hasControl(args.title)))
          throw err("invalid_params",
            "title must be a string without "
            + "control characters");
        if (args.pinned !== undefined
            && typeof args.pinned !== "boolean")
          throw err("invalid_params",
            "pinned must be a boolean");
        const preDocHash = await docHashOf(m);
        if (!args.expectedDocHash)
          throw err("invalid_params",
            "expectedDocHash required");
        if (args.expectedDocHash !== preDocHash)
          throw err("revision_conflict",
            "expectedDocHash mismatch");
        if (idemOnce(args)) return { deduped: true };
        if (args.title !== undefined)
          m.title = args.title;
        if (args.pinned !== undefined) {
          m.pinned = args.pinned;
          if (args.pinned)
            m.pinnedAt = new Date().toISOString();
          else delete m.pinnedAt;
        }
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "notes_update_meta",
          id: memoId });
        return { id: m.id, title: m.title || "",
          pinned: !!m.pinned, targetId: memoId,
          preDocHash, postDocHash: await docHashOf(m) };
      },
      // ── backup_snapshots_list（ops 只读）：
      // 认 snapshot.backupSnapshots 供数面；
      // Web 无可恢复快照仓时回空清单如实标
      // 注，不虚报可恢复。
      async backup_snapshots_list() {
        const list = Array.isArray(
          snapshot.backupSnapshots)
          ? snapshot.backupSnapshots : [];
        const items = list.map((s) => ({
          id: s.id || s.snapshotId,
          snapshotId: s.snapshotId || s.id,
          atMs: s.atMs ?? null,
          reason: s.reason || "",
          memoCount: s.memoCount ?? null,
          bytes: s.bytes ?? null,
          libraryHash: s.libraryHash
            ?? s.preHash ?? null,
          restorable: s.restorable !== false,
        }));
        return { snapshots: items,
          count: items.length,
          restorableCount: items
            .filter((s) => s.restorable).length,
          retention: { maxCount: 10,
            maxAgeDays: 7 } };
      },
      async settings_get() {
        const snap = snapshot.settings || {};
        const stored = lsRaw("moment_lang");
        const snapLang = typeof snap.language === "string"
          ? { preference: snap.language,
              resolved: snap.language }
          : (snap.language || {});
        const preference = settingsLedger.language
          ?.preference ?? snapLang.preference
          ?? stored ?? "zh-CN";
        const resolved = settingsLedger.language
          ?.resolved ?? snapLang.resolved
          ?? stored ?? "zh-CN";
        const weather = {};
        for (const [name, field] of [
            ["qweather", "QWEATHER_API_KEY"],
            ["caiyun", "CAIYUN_API_KEY"]]) {
          const injected = !!global.__APP_CONFIG__?.[field];
          // 自填 key 认天气插件 secret 配置仓
          // （qweather_key/caiyun_key 与 camel
          // 拼写双认，只判在位不读密文）与旧
          // 明文存量（迁移前）；自填在位优先
          // 于已清账（清后重填如实报 user）。
          let secretSet = false;
          try {
            const raw = lsRaw(
              "moment_web_plugin_secret_v1:"
              + "app.moment.official.weather");
            const bag = raw ? JSON.parse(raw) : null;
            secretSet = !!(bag
              && (bag[name + "_key"]
                || bag[name + "Key"]));
          } catch (_) {}
          const userKey = secretSet || lsRaw(
            "moment_weather_key_" + name)
            || lsRaw("weatherKey_" + name);
          if (userKey) {
            weather[name] = { state: "set",
              source: "user" };
          } else if (snap.weather?.[name]) {
            weather[name] = snap.weather[name];
          } else {
            weather[name] = {
              state: injected ? "set" : "empty",
              source: injected ? "bundle" : "none" };
          }
        }
        return {
          language: { preference, resolved },
          // diagAutodel 现值只认快照/LS 真源：
          // 账本影子值确认门后不写、陈旧值会
          // 报假状态或绕确认门，不入判据。
          toggles: { diagAutodel:
            snap.toggles?.diagAutodel
            ?? lsRaw("moment_diag_autodel_v1") === "1",
            // 两键扩读（2026-12-28）：真源键
            // moment_recycle_autopurge_v1 缺
            // 失默认开、moment_diag_trace_v1
            // 默认关，snapshot 供数优先。
            recycleAutopurge:
            settingsLedger.toggles?.recycleAutopurge
            ?? snap.toggles?.recycleAutopurge
            ?? lsRaw("moment_recycle_autopurge_v1")
              !== "0",
            diagTrace:
            settingsLedger.toggles?.diagTrace
            ?? snap.toggles?.diagTrace
            ?? lsRaw("moment_diag_trace_v1")
              === "1" },
          weather,
          bridge: await handlers.bridge_status({}),
        };
      },
      async editor_get_state(args) {
        if (args.memoId) requireUnlocked(
          byId(args.memoId));
        const seat = snapshot.editor || null;
        if (seat?.memoId) requireUnlocked(
          byId(seat.memoId));
        if (!seat?.memoId) {
          if (args.memoId)
            throw err("nav_unavailable",
              "no editor is open");
          return { seated: false };
        }
        if (args.memoId && args.memoId !== seat.memoId)
          throw err("memo_busy",
            "memo " + seat.memoId
            + " is open in the editor, not " + args.memoId);
        const m = byId(seat.memoId);
        const out = { seated: true, memoId: seat.memoId,
          title: seat.title ?? m?.title ?? "",
          focusBlockId: seat.focusBlockId ?? null,
          editingBlockId: seat.editingBlockId ?? null,
          draggingId: seat.draggingId ?? null,
          blocks: (seat.blocks
            || (m?.doc || []).map(
              (b) => ({ id: b.id, type: b.type }))),
          columnsActive: !!seat.columnsActive };
        if (typeof seat.dirty === "boolean")
          out.dirty = seat.dirty;
        // 选区读面（2026-12-28）：snapshot
        // 供数在位才回 offsets 形，缺席回
        // null 不猜测（Web 在席信号未暴露时
        // 如实，iOS 同形）。
        out.selection = seat.selection
          && typeof seat.selection === "object"
          ? seat.selection : null;
        return out;
      },
      async notes_batch(args) {
        const allowed = ["notes_create",
          "editor_insert_block", "editor_update_block",
          "editor_set_block_type", "editor_delete_block",
          "editor_move_block"];
        if (!args.idempotencyKey)
          throw err("invalid_params",
            "idempotencyKey required");
        const list = args.ops;
        if (!Array.isArray(list) || list.length < 1
            || list.length > 50)
          throw err("invalid_params",
            "ops required (1...50)");
        for (const [i, op] of list.entries())
          if (!allowed.includes(op?.tool))
            throw err("invalid_params",
              "op " + i + " tool not allowed in batch: "
              + (op?.tool || "?"));
        const targetIds = [];
        for (const [i, op] of list.entries()) {
          if (op.tool === "notes_create") continue;
          const mid = op.arguments?.memoId;
          if (!mid)
            throw err("invalid_params",
              "op " + i + " memoId required");
          if (!byId(mid)) throw err("note_not_found");
          if (!targetIds.includes(mid)) targetIds.push(mid);
        }
        if (args.dryRun)
          return { dryRun: true, opCount: list.length,
            tools: list.map((o) => o.tool), targetIds,
            destructive: list.some(
              (o) => o.tool === "editor_delete_block") };
        // 全成全败：批前深拷贝，任一失败整批回滚
        // （memos/ops 同回，事件不发；批级幂等
        // 由分发器在整批成功后登记，失败不留账）。
        const backupMemos =
          JSON.parse(JSON.stringify(memos));
        const backupOps = ops.length;
        const results = []; const createdIds = [];
        const affected = new Map();
        emitDepth++;
        try {
          for (const [i, op] of list.entries()) {
            const a = { ...(op.arguments || {}),
              idempotencyKey:
                args.idempotencyKey + ":" + i };
            let r;
            try {
              r = await handlers[op.tool](a);
            } catch (e) {
              throw err("batch_rolled_back",
                "op " + i + " (" + op.tool + ") failed ["
                + (e.code || "internal") + "] "
                + (e.message || e)
                + "; whole batch rolled back");
            }
            results.push(r);
            if (op.tool === "notes_create" && r.targetId) {
              createdIds.push(r.targetId);
              affected.set(r.targetId, "created");
            } else if (a.memoId) {
              affected.set(a.memoId, "updated");
            }
          }
        } catch (e) {
          memos.length = 0;
          memos.push(...backupMemos);
          ops.length = backupOps;
          throw e;
        } finally {
          emitDepth--;
        }
        for (const [id, kind] of affected)
          emitNotes(kind, id);
        return { targetId: targetIds[0]
            || createdIds[0] || "",
          opCount: list.length, results, createdIds };
      },
      async events_subscribe(args, manifest) {
        const topics = [...new Set(
          Array.isArray(args.topics) ? args.topics : [])];
        const unknown = topics.filter(
          (t) => !EVENT_TOPICS.includes(t));
        if (!topics.length || unknown.length)
          throw err("invalid_params",
            "topics must be a non-empty subset of "
            + EVENT_TOPICS.join("/")
            + (unknown.length
              ? "; unknown: " + unknown.join(",") : ""));
        if (topics.includes("diag.stream")
            && grants.ops !== true)
          throw err("scope_denied",
            "diag.stream requires ops scope");
        const store = loadEvents();
        const owner = manifest?.id || "";
        const sorted = [...topics].sort();
        const existing = Object.values(store.subs).find(
          (s) => s.owner === owner
            && JSON.stringify([...s.topics].sort())
              === JSON.stringify(sorted));
        if (existing) {
          lsSet(LS_EVENTS, store);
          return subPayload(store, existing);
        }
        if (Object.keys(store.subs).length
            >= EVENT_MAX_SUBS)
          throw err("subscription_limit",
            "too many event subscriptions (max "
            + EVENT_MAX_SUBS + ")");
        const sub = { id: "sub-"
            + Math.random().toString(36).slice(2, 10)
            + "-" + Date.now().toString(36),
          owner, topics: sorted, seq: 0, dropped: 0,
          queue: [], createdAt: Date.now() };
        store.subs[sub.id] = sub;
        lsSet(LS_EVENTS, store);
        return subPayload(store, sub);
      },
      async events_unsubscribe(args, manifest) {
        if (!args.subscriptionId)
          throw err("invalid_params",
            "subscriptionId required");
        const store = loadEvents();
        const sub = store.subs[args.subscriptionId];
        // owner 核验：他人订阅不可退、不泄露存在性。
        const existed = !!sub
          && sub.owner === (manifest?.id || "");
        if (existed) {
          delete store.subs[args.subscriptionId];
          lsSet(LS_EVENTS, store);
        }
        return { subscriptionId: args.subscriptionId,
          removed: existed };
      },
      async events_poll(args, manifest) {
        if (!args.subscriptionId
            || typeof args.subscriptionId !== "string"
            || args.subscriptionId.length > 256)
          throw err("invalid_params",
            "subscriptionId must be a non-empty string");
        const afterSeq = args.afterSeq ?? 0;
        if (!Number.isInteger(afterSeq) || afterSeq < 0)
          throw err("invalid_params",
            "afterSeq must be an integer >= 0");
        const read = () => {
          const store = loadEvents();
          const sub = store.subs[args.subscriptionId];
          // owner 核验：跨插件 poll 回空（不泄露
          // 事件/dropped）；diag.stream 订阅在 ops
          // 授权撤销后同样回空。
          if (!sub
              || sub.owner !== (manifest?.id || "")
              || ((sub.topics || [])
                    .includes("diag.stream")
                  && grants.ops !== true))
            return { subscriptionId: args.subscriptionId,
              events: [], dropped: 0, nextSeq: afterSeq,
              serverTs: Date.now(),
              transport: "web-local", sealed: false };
          const events = (sub.queue || [])
            .filter((e) => e.seq > afterSeq).slice(0, 100);
          return { subscriptionId: args.subscriptionId,
            events, dropped: sub.dropped || 0,
            nextSeq: events.length
              ? events[events.length - 1].seq : afterSeq,
            serverTs: Date.now(),
            transport: "web-local", sealed: false };
        };
        let out = read();
        const waitMs = Math.min(4000,
          Math.max(0, args.waitMs || 0));
        if (!out.events.length && waitMs > 0) {
          await new Promise((r) => setTimeout(r, waitMs));
          out = read();
        }
        return out;
      },
      // ── OPS 八件（本地账形态）──
      async ops_get_effective() {
        const L = opsLayers();
        const cacheInfo = { exists: L.cacheExists,
          set: L.cacheSet };
        if (L.cacheMtimeMs)
          cacheInfo.mtimeMs = L.cacheMtimeMs;
        if (L.cacheExists)
          cacheInfo.sha256 = await sha256Hex(
            enc.encode(opsCanonical(L.cacheSet)));
        return { platform: "web", origin: "web-local",
          bootApplied: L.boot,
          currentCache: cacheInfo,
          lastFetch: { set: L.lastSet,
            source: L.lastSource },
          converged: opsSetEqual(L.boot, L.cacheSet)
            && opsSetEqual(L.cacheSet, L.lastSet),
          effectiveScope: effectiveScope(),
          bridgeCommand: opsCommandStatusDict(opsLedger),
          effectiveMerged: mergedOpsSet(L.cacheSet,
            activeOpsCommand(opsLedger)) };
      },
      async ops_get_sources() {
        // 宿主供数优先；否则真拉双源（同 relay
        // opsGetSources 形态，origin 如实 web）。
        if (snapOps.sources
            && typeof snapOps.sources === "object") {
          const out = { origin: "web-local",
            fetchedAt: Date.now() };
          const peerSets = [];
          for (const [name] of OPS_SOURCES) {
            const s = snapOps.sources[name];
            const set = s?.ok ? sanitizeOps(s.set) : null;
            out[name] = set
              ? { ok: true,
                  httpStatus: s.httpStatus ?? 200, set,
                  hash: await sha256Hex(enc.encode(
                    opsCanonical(set))) }
              : { ok: false,
                  httpStatus: s?.httpStatus ?? 0,
                  set: null, hash: null };
            if (set) peerSets.push(set);
          }
          out.peersAgree = peerSets.length === 2
            && opsSetEqual(peerSets[0], peerSets[1]);
          return out;
        }
        const out = { origin: "web",
          fetchedAt: Date.now() };
        const peerSets = [];
        for (const [name, base] of OPS_SOURCES) {
          const r = await fetchOpsSource(base);
          if (r.set) {
            out[name] = { ok: true,
              httpStatus: r.httpStatus, set: r.set,
              hash: await sha256Hex(enc.encode(
                opsCanonical(r.set))) };
            peerSets.push(r.set);
          } else {
            out[name] = { ok: false,
              httpStatus: r.httpStatus, set: null,
              hash: null,
              ...(r.error ? { error: r.error } : {}) };
          }
        }
        out.peersAgree = peerSets.length === 2
          && opsSetEqual(peerSets[0], peerSets[1]);
        return out;
      },
      async ops_refresh() {
        // 双源顺序拉取、首成落缓存账；全失败如实
        // successSource="" + 逐源失败签名，缓存不动。
        const failures = [];
        let successSource = ""; let fetched = null;
        if (snapOps.refreshSet) {
          fetched = sanitizeOps(snapOps.refreshSet);
          if (fetched)
            successSource = snapOps.refreshSource
              || "snapshot";
        }
        if (!fetched) {
          for (const [name, base] of OPS_SOURCES) {
            const r = await fetchOpsSource(base);
            if (r.set) {
              fetched = r.set; successSource = name;
              break;
            }
            failures.push(name + ":" + r.failure);
          }
        }
        const payload = { successSource, failures,
          effectiveFrom: "next_launch",
          effectiveScope: effectiveScope() };
        if (fetched) {
          const now = Date.now();
          opsLedger.cache = { set: fetched,
            mtimeMs: now };
          opsLedger.lastFetch = { set: fetched,
            source: successSource, atMs: now };
          persistOps();
          payload.cacheSha256 = await sha256Hex(
            enc.encode(opsCanonical(fetched)));
          ops.push({ op: "ops_refresh",
            successSource });
        }
        return payload;
      },
      async ops_validate(args) {
        const raw = args.directive;
        if (!raw || typeof raw !== "object"
            || Array.isArray(raw))
          throw err("invalid_params",
            "directive object required");
        const v = validateDirective(raw);
        if (!v) return { valid: false,
          reason: "unparseable directive" };
        const whitelist = ["version", "disableSteps",
          "forceSafeMode"];
        const keys = Object.keys(raw);
        const payload = {
          valid: !v.invalid.length && !v.unguarded.length,
          acceptedFields: keys.filter(
            (k) => whitelist.includes(k)).sort(),
          ignoredFields: keys.filter(
            (k) => !whitelist.includes(k)).sort(),
          invalidSteps: v.invalid,
          unguardedSteps: v.unguarded,
          normalized: v.set,
          sha256: await sha256Hex(enc.encode(
            canonical(v.set))) };
        if (v.unguarded.length)
          payload.note = "core steps cannot be "
            + "disabled by directives "
            + "(unguardedSteps are never skipped)";
        return payload;
      },
      async ops_command_preview(args) {
        const raw = args.directive;
        if (!raw || typeof raw !== "object"
            || Array.isArray(raw))
          throw err("invalid_params",
            "directive object required");
        const ttl = commandTtl(args);
        const v = validateDirective(raw);
        if (!v) return { valid: false,
          reason: "unparseable directive" };
        const current = mergedOpsSet(opsLayers().cacheSet,
          activeOpsCommand(opsLedger));
        return {
          valid: !v.invalid.length && !v.unguarded.length,
          normalized: v.set,
          sha256: await sha256Hex(enc.encode(
            canonical(v.set))),
          expiresAtMs: Date.now() + ttl * 60000,
          invalidSteps: v.invalid,
          unguardedSteps: v.unguarded,
          newlyDisabledSteps: v.set.disableSteps.filter(
            (s) => !current.disableSteps.includes(s)),
          forceSafeModeNew: v.set.forceSafeMode
            && !current.forceSafeMode,
          activeCommandId: activeOpsCommand(opsLedger)
            ?.commandId ?? null };
      },
      async ops_command_issue(args, manifest) {
        const raw = args.directive;
        if (!raw || typeof raw !== "object"
            || Array.isArray(raw))
          throw err("invalid_params",
            "directive object required");
        requireIdemKey(args);
        const ttl = commandTtl(args);
        const v = validateDirective(raw);
        if (!v)
          throw err("invalid_params",
            "unparseable directive");
        if (v.invalid.length)
          throw err("invalid_params",
            "unknown steps: " + v.invalid.join(","));
        if (v.unguarded.length)
          throw err("invalid_params",
            "core steps cannot be disabled: "
            + v.unguarded.join(","));
        if (rescueState.safeMode)
          throw err("safe_mode_limited",
            "ops_command_issue is not available "
            + "in safe mode");
        const existing = activeOpsCommand(opsLedger);
        if (existing)
          throw err("ops_command_active",
            "an ops command is already active: "
            + existing.commandId
            + "; revoke it before issuing another");
        if (idemOnce(args)) return { deduped: true };
        const now = Date.now();
        const cmd = { commandId: "bcmd-"
            + Math.random().toString(36).slice(2, 14),
          pairingId: manifest?.id || "web-local",
          issuedAtMs: now,
          expiresAtMs: now + ttl * 60000,
          directive: v.set,
          idempotencyKey: args.idempotencyKey };
        opsLedger.command = cmd;
        opsLedger.commandBook = {
          commandId: cmd.commandId,
          deliveredAtMs: now, appliedLaunches: 0,
          lastAppliedAtMs: 0 };
        persistOps();
        ops.push({ op: "ops_command_issue",
          commandId: cmd.commandId });
        return { commandId: cmd.commandId,
          issuedAtMs: cmd.issuedAtMs,
          expiresAtMs: cmd.expiresAtMs,
          deliveryState: "delivered",
          normalized: v.set,
          sha256: await sha256Hex(enc.encode(
            canonical(v.set))) };
      },
      async ops_command_revoke(args) {
        if (!args.commandId
            || typeof args.commandId !== "string")
          throw err("invalid_params",
            "commandId required");
        if (rescueState.safeMode)
          throw err("safe_mode_limited",
            "ops_command_revoke is not available "
            + "in safe mode");
        const cmd = activeOpsCommand(opsLedger);
        if (!cmd || cmd.commandId !== args.commandId)
          throw err("command_not_found",
            "no active ops command with id "
            + args.commandId);
        const launches =
          opsLedger.commandBook?.appliedLaunches || 0;
        opsLedger.commandAudit = {
          commandId: args.commandId,
          terminalState: "revoked", atMs: Date.now(),
          appliedLaunches: launches };
        opsLedger.command = null;
        opsLedger.commandBook = null;
        persistOps();
        ops.push({ op: "ops_command_revoke",
          commandId: args.commandId });
        return { revoked: true,
          commandId: args.commandId,
          appliedLaunches: launches };
      },
      async ops_command_status(args) {
        const payload = opsCommandStatusDict(opsLedger);
        if (args.commandId) {
          const activeId = activeOpsCommand(opsLedger)
            ?.commandId;
          const auditId =
            opsLedger.commandAudit?.commandId;
          payload.queriedId = args.commandId;
          payload.found = activeId === args.commandId
            ? "active"
            : auditId === args.commandId
              ? "terminal" : "none";
        }
        return payload;
      },
      // ── rescue 四件（状态账 + ops 回主线程）──
      async rescue_try_normal_start() {
        if (!rescueState.safeMode)
          throw err("not_in_safe_mode",
            "rescue_try_normal_start is only "
            + "callable in safe mode");
        const L = opsLayers();
        const forceArmed = L.boot.forceSafeMode
          || L.cacheSet.forceSafeMode;
        rescueState.safeMode = false;
        rescueState.readOnly = false;
        rescueState.lastAction = "normal-retry";
        rescueState.lastActionAtMs = Date.now();
        persistRescue();
        ops.push({ op: "rescue_try_normal_start" });
        const payload = { attempted: true,
          normalLoadSemantics: true,
          forceSafeStillArmed: forceArmed,
          hostApply: "ops_queue",
          appState: await handlers.app_state({}) };
        if (forceArmed)
          payload.note = "forceSafeMode still armed "
            + "(bootApplied or cache); the next "
            + "launch returns to safe mode";
        return payload;
      },
      async rescue_arm_safe_mode(args) {
        const reason = String(args.reason || "").trim();
        if (!reason || reason.length > 120)
          throw err("invalid_params",
            "reason required (1-120 chars)");
        requireIdemKey(args);
        if (rescueState.safeMode)
          throw err("safe_mode_limited",
            "rescue_arm_safe_mode is not available "
            + "in safe mode");
        if (idemOnce(args)) return { deduped: true };
        const previous = rescueState.arm;
        const arm = { commandId: args.idempotencyKey,
          armedAtMs: Date.now(), reason };
        rescueState.arm = arm;
        rescueState.lastAction = "arm-safe-mode";
        rescueState.lastActionAtMs = arm.armedAtMs;
        persistRescue();
        ops.push({ op: "rescue_arm_safe_mode",
          commandId: arm.commandId, reason });
        const payload = { armed: true,
          commandId: arm.commandId,
          armedAtMs: arm.armedAtMs,
          effectiveFrom: "next_launch",
          note: "takes effect at the next app "
            + "launch; the app cannot be "
            + "restarted remotely",
          sentinel: snapRescue.sentinel
            ? { busy: !!snapRescue.sentinel.busy,
                step: snapRescue.sentinel.step || "",
                streak: snapRescue.sentinel.streak || 0 }
            : { busy: false, step: "", streak: 0 } };
        if (previous?.commandId)
          payload.replacedCommandId = previous.commandId;
        return payload;
      },
      async rescue_clear_caches() {
        if (rescueState.safeMode)
          throw err("safe_mode_limited",
            "rescue_clear_caches is not available "
            + "in safe mode");
        const beforeBytes = snapRescue.cacheBytes
          ?? lsBytes();
        let cleared = false;
        const scope = ["CacheStorage", "host-ops"];
        if (typeof hooks.rescueClearCaches
            === "function") {
          const r = await hooks.rescueClearCaches();
          cleared = r?.cleared !== false;
          if (r && typeof r === "object")
            return { cleared, beforeBytes,
              afterBytes: r.afterBytes ?? lsBytes(),
              freedBytes: beforeBytes
                - (r.afterBytes ?? lsBytes()),
              scope: r.scope || scope };
        }
        // Web 真形态：Cache Storage 为可再生缓存
        // 真清；localStorage 用户数据不动，余项以
        // ops 记录回宿主执行。
        try {
          if (global.caches?.keys) {
            const names = await global.caches.keys();
            for (const n of names)
              await global.caches.delete(n);
            cleared = names.length > 0;
          }
        } catch (_) { /* 宿主 ops 兜底 */ }
        rescueState.lastAction = "cache-clear";
        rescueState.lastActionAtMs = Date.now();
        persistRescue();
        ops.push({ op: "rescue_clear_caches" });
        const afterBytes = snapRescue.cacheBytes != null
          ? beforeBytes : lsBytes();
        return { cleared, queued: true,
          hostApply: "ops_queue",
          beforeBytes, afterBytes,
          freedBytes: Math.max(0,
            beforeBytes - afterBytes), scope };
      },
      async rescue_open_readonly() {
        if (!rescueState.safeMode)
          throw err("not_in_safe_mode",
            "rescue_open_readonly is only "
            + "callable in safe mode");
        let mode = "web-local";
        if (typeof hooks.rescueOpenReadonly
            === "function") {
          const r = await hooks.rescueOpenReadonly();
          if (r?.mode) mode = r.mode;
        }
        rescueState.readOnly = true;
        rescueState.lastAction = "readonly";
        rescueState.lastActionAtMs = Date.now();
        persistRescue();
        ops.push({ op: "rescue_open_readonly" });
        return { opened: true, mode,
          readOnlyOpen: true, hostApply: "ops_queue",
          note: "library is now open read-only; "
            + "write tools return read_only_mode "
            + "until a normal start" };
      },
      // ── settings 写三件（落 localStorage + ops）──
      async settings_set_language(args) {
        const code = args.code;
        if (!code || typeof code !== "string")
          throw err("invalid_params", "code required");
        requireIdemKey(args);
        const codes = ["zh-CN", "zh-TW", "en-US",
          "ja-JP", "ko-KR"];
        let resolved;
        if (code === "system") {
          const nav = String(
            global.navigator?.language || "zh-CN");
          resolved = codes.includes(nav) ? nav
            : codes.find((c) =>
                c.startsWith(nav.slice(0, 2))) || "zh-CN";
        } else if (codes.includes(code)) {
          resolved = code;
        } else {
          throw err("invalid_params",
            "unknown language code: " + code);
        }
        if (idemOnce(args)) return { deduped: true };
        settingsLedger.language = {
          preference: code, resolved };
        persistSettings();
        lsSetRaw("moment_lang", resolved);
        ops.push({ op: "settings_set_language",
          code, resolved });
        return { preference: code, resolved };
      },
      async settings_set_toggle(args) {
        if (!args.key || typeof args.value !== "boolean")
          throw err("invalid_params",
            "key and value(bool) required");
        requireIdemKey(args);
        const TOGGLE_KEYS = {
          diagAutodel: "moment_diag_autodel_v1",
          recycleAutopurge:
            "moment_recycle_autopurge_v1",
          diagTrace: "moment_diag_trace_v1",
        };
        if (!(args.key in TOGGLE_KEYS))
          throw err("invalid_params",
            "toggle not in bridge registry: "
            + args.key + " (registry: diagAutodel, "
            + "recycleAutopurge, diagTrace)");
        if (idemOnce(args)) return { deduped: true };
        // 同门根治：diagAutodel 关→开即刻删过期
        // 归档，与诊断页 UI 同确认门。工具层是最
        // 早写者——确认前不写账本/LS（旧形先写
        // 后转发，panel 无从拦、下次启动即 purge
        // 绕确认），只排 op 待 panel 确认面裁定；
        // 回执如实 pendingConfirm 不假报已生效。
        const autodelCur =
          snapshot.settings?.toggles?.diagAutodel
          ?? lsRaw("moment_diag_autodel_v1") === "1";
        if (args.key === "diagAutodel" && args.value
            && !autodelCur) {
          ops.push({ op: "settings_set_toggle",
            key: args.key, value: args.value,
            confirmRequired: "diagAutodel" });
          return { key: args.key, value: args.value,
            pendingConfirm: true };
        }
        settingsLedger.toggles = {
          ...(settingsLedger.toggles || {}),
          [args.key]: args.value };
        persistSettings();
        lsSetRaw(TOGGLE_KEYS[args.key],
          args.value ? "1" : "0");
        ops.push({ op: "settings_set_toggle",
          key: args.key, value: args.value });
        return { key: args.key, value: args.value };
      },
      async settings_clear_weather_key(args) {
        if (!["qweather", "caiyun"]
            .includes(args.provider))
          throw err("invalid_params",
            "provider must be qweather or caiyun");
        requireIdemKey(args);
        if (idemOnce(args)) return { deduped: true };
        lsSetRaw("moment_weather_key_" + args.provider,
          null);
        lsSetRaw("weatherKey_" + args.provider, null);
        // 天气插件 secret 配置同清（双拼写），
        // 清后首页天气回部署注入内置链并刷新。
        try {
          const storeKey =
            "moment_web_plugin_secret_v1:"
            + "app.moment.official.weather";
          const raw = lsRaw(storeKey);
          const bag = raw ? JSON.parse(raw) : null;
          if (bag && typeof bag === "object") {
            delete bag[args.provider + "_key"];
            delete bag[args.provider + "Key"];
            lsSetRaw(storeKey,
              Object.keys(bag).length
                ? JSON.stringify(bag) : null);
          }
          lsSetRaw("weather_cache", null);
          if (global.dispatchEvent)
            global.dispatchEvent(new CustomEvent(
              "moment-weather-config-changed"));
        } catch (_) {}
        settingsLedger.weatherCleared = {
          ...(settingsLedger.weatherCleared || {}),
          [args.provider]: true };
        persistSettings();
        ops.push({ op: "settings_clear_weather_key",
          provider: args.provider });
        const field = args.provider === "qweather"
          ? "QWEATHER_API_KEY" : "CAIYUN_API_KEY";
        const injected = !!global.__APP_CONFIG__?.[field];
        return { provider: args.provider,
          state: injected ? "set" : "empty",
          source: injected ? "bundle" : "none" };
      },
      // ── 永删（两段 + confirmMemoId）──
      async notes_delete_permanent(args) {
        const id = args.memoId || args.id;
        if (!id)
          throw err("invalid_params", "memoId required");
        requireIdemKey(args);
        if (args.confirmMemoId !== id)
          throw err("confirmation_required",
            "confirmMemoId must repeat memoId verbatim");
        const m = byId(id);
        if (!m) throw err("note_not_found");
        requireUnlocked(m);
        if (!m.deletedAt)
          throw err("invalid_params",
            "memo is active; permanent delete only "
            + "accepts memos already soft-deleted "
            + "(pending set)");
        if (!args.expectedDocHash)
          throw err("invalid_params",
            "expectedDocHash required");
        const pre = await docHashOf(m);
        if (args.expectedDocHash !== pre)
          throw err("revision_conflict",
            "expectedDocHash mismatch; re-read the "
            + "pending memo first");
        if (idemOnce(args)) return { deduped: true };
        memos.splice(memos.indexOf(m), 1);
        ops.push({ op: "delete_permanent", id });
        emitNotes("deleted", id);
        return { id, targetId: id, deleted: true,
          snapshotId: null, preDocHash: pre,
          postDocHash: "" };
      },
      // ── editor 导航三件（snapshot.editor + ops
      // 导航请求；无宿主通道 nav_unavailable）──
      async editor_open(args) {
        const memoId = args.memoId;
        if (!memoId)
          throw err("invalid_params", "memoId required");
        const m = byId(memoId);
        if (!m || m.deletedAt)
          throw err("memo_not_found",
            "no memo with id " + memoId
            + " (or soft-deleted / pending)");
        requireUnlocked(m);
        const seat = snapshot.editor || null;
        if (seat?.memoId === memoId)
          return handlers.editor_get_state({ memoId });
        if (seat?.memoId)
          throw err("memo_busy",
            "memo " + seat.memoId
            + " is open in the editor");
        if (rescueState.readOnly)
          throw err("read_only_mode",
            "library is open read-only; editor "
            + "cannot persist");
        ops.push({ op: "editor_open", id: memoId });
        if (typeof hooks.editorNav === "function") {
          const r = await hooks.editorNav(
            "open", { memoId });
          if (r && typeof r === "object") return r;
          // 钩子无回执不假报已入席（side-op
          // 回执分档）：如实回 nav_unavailable。
          throw err("nav_unavailable",
            "navigation hook returned no receipt");
        }
        throw err("nav_unavailable",
          "navigation channel not wired "
          + "(request recorded in ops)");
      },
      async editor_focus_block(args) {
        const memoId = args.memoId;
        if (!memoId)
          throw err("invalid_params", "memoId required");
        if (!args.blockId)
          throw err("invalid_params", "blockId required");
        requireUnlocked(byId(memoId));
        const seat = requireEditorSeat(memoId);
        const caretEnd = args.caret === undefined
            || args.caret === "end" ? true
          : args.caret === "start" ? false : null;
        if (caretEnd === null)
          throw err("invalid_params",
            "caret must be end or start");
        const known = (seat.blocks
          || (byId(memoId)?.doc || [])).some(
          (b) => b.id === args.blockId);
        if (!known)
          throw err("block_not_found",
            "no block with id " + args.blockId
            + " in the open memo");
        // offset 块内字符落点（2026-12-28，
        // 与 iOS 同口径）：校验后透传 ops/
        // hook，不假报已落焦。length 选区区
        // 间设置同批：非负、须与 offset 同
        // 给、offset+length 超块长拒不钳制。
        let offset;
        let length;
        const blk = (byId(memoId)?.doc || [])
          .find((b) => b.id === args.blockId);
        const blkText = blk?.text ?? blk?.content
          ?? (Array.isArray(blk?.children)
            ? blk.children.map((c) =>
                typeof c?.text === "string"
                  ? c.text : "").join("")
            : undefined);
        if (args.offset !== undefined) {
          if (!Number.isInteger(args.offset)
              || args.offset < 0)
            throw err("invalid_params",
              "offset must be a non-negative "
              + "integer");
          if (typeof blkText === "string"
              && args.offset > [...blkText].length)
            throw err("invalid_params",
              "offset beyond block text length");
          offset = args.offset;
        }
        if (args.length !== undefined) {
          if (!Number.isInteger(args.length)
              || args.length < 0)
            throw err("invalid_params",
              "length must be a non-negative "
              + "integer");
          if (offset === undefined)
            throw err("invalid_params",
              "length requires offset");
          if (typeof blkText === "string"
              && offset + args.length
                > [...blkText].length)
            throw err("invalid_params",
              "offset+length beyond block "
              + "text length");
          length = args.length;
        }
        const focusOut = { memoId,
          focusBlockId: args.blockId,
          caretEnd: offset === undefined
            && caretEnd };
        if (offset !== undefined)
          focusOut.offset = offset;
        if (length !== undefined)
          focusOut.length = length;
        if (seat.focusBlockId === args.blockId
            && offset === undefined)
          return focusOut;
        ops.push({ op: "editor_focus_block",
          id: memoId, blockId: args.blockId,
          caretEnd: focusOut.caretEnd,
          ...(offset !== undefined
            ? { offset } : {}),
          ...(length !== undefined
            ? { length } : {}) });
        if (typeof hooks.editorNav === "function") {
          await hooks.editorNav("focus",
            { memoId, blockId: args.blockId,
              caretEnd: focusOut.caretEnd,
              ...(offset !== undefined
                ? { offset } : {}),
              ...(length !== undefined
                ? { length } : {}) });
          return focusOut;
        }
        throw err("nav_unavailable",
          "navigation channel not wired "
          + "(request recorded in ops)");
      },
      async editor_save_now(args) {
        const memoId = args.memoId;
        if (!memoId)
          throw err("invalid_params", "memoId required");
        requireUnlocked(byId(memoId));
        const seat = requireEditorSeat(memoId);
        const m = byId(memoId);
        if (!m) throw err("memo_not_found",
          "no memo with id " + memoId);
        if (seat.dirty !== false) {
          ops.push({ op: "editor_save_now",
            id: memoId });
          if (typeof hooks.editorNav !== "function")
            throw err("nav_unavailable",
              "navigation channel not wired "
              + "(request recorded in ops)");
          await hooks.editorNav("save", { memoId });
        }
        return { memoId, targetId: memoId,
          docHash: await docHashOf(m),
          libraryHash: await sha256Hex(enc.encode(
            memos.map((x) => x.id).sort().join(","))),
          dirty: false };
      },
      // ── 快照恢复（两段 + backupSnapshots 校验
      // + ops 恢复请求）──
      async backup_restore_snapshot(args) {
        const snapshotId = args.snapshotId;
        if (!snapshotId)
          throw err("invalid_params",
            "snapshotId required");
        requireIdemKey(args);
        const list = Array.isArray(
          snapshot.backupSnapshots)
          ? snapshot.backupSnapshots : [];
        const rec = list.find((s) => s
          && (s.id === snapshotId
            || s.snapshotId === snapshotId));
        if (!rec)
          throw err("snapshot_not_found",
            "no snapshot with id " + snapshotId
            + " (unknown or already pruned)");
        const seat = snapshot.editor || null;
        if (seat?.memoId)
          throw err("memo_busy",
            "memo " + seat.memoId
            + " is open in the editor; close the "
            + "editor before a full-library restore");
        if (idemOnce(args)) return { deduped: true };
        ops.push({ op: "backup_restore_snapshot",
          snapshotId });
        const preLibraryHash = await sha256Hex(
          enc.encode(
            memos.map((x) => x.id).sort().join(",")));
        const base = { snapshotId,
          targetId: snapshotId, fullReplace: true,
          preLibraryHash,
          expectedMemoCount: rec.memoCount ?? null,
          expectedLibraryHash: rec.preHash
            ?? rec.libraryHash ?? null };
        if (typeof hooks.backupRestore === "function") {
          const r = await hooks.backupRestore(
            snapshotId, rec);
          return { ...base,
            ...(r && typeof r === "object" ? r : {}),
            restored: true };
        }
        return { ...base, restored: false,
          queued: true, hostApply: "ops_queue",
          note: "restore request recorded in ops "
            + "for host execution" };
      },
      async queue_list(args, manifest) {
        const entries = loadQueueEntries().filter(
          (e) => e.owner === (manifest?.id || ""));
        const items = entries.map((e) => ({
          queueId: e.queueId, tool: e.tool,
          status: e.status, enqueuedAt: e.enqueuedAt,
          expiresAt: e.expiresAt,
          ...(e.executedAt
            ? { executedAt: e.executedAt } : {}) }));
        return { items,
          pending: items.filter(
            (e) => e.status === "pending").length,
          serverTs: Date.now(), transport: "web-local" };
      },
      async queue_result(args, manifest) {
        if (!args.queueId
            || typeof args.queueId !== "string"
            || args.queueId.length > 128)
          throw err("invalid_params",
            "queueId must be a string");
        const e = loadQueueEntries().find(
          (x) => x.queueId === args.queueId
            && x.owner === (manifest?.id || ""));
        if (!e)
          throw err("queue_not_found",
            "unknown queueId: " + args.queueId);
        return { queueId: e.queueId, tool: e.tool,
          status: e.status, enqueuedAt: e.enqueuedAt,
          expiresAt: e.expiresAt,
          ...(e.executedAt
            ? { executedAt: e.executedAt } : {}),
          ...(e.sealedResult !== undefined
            ? { result: await unsealQueueValue(
                e.sealedResult) } : {}),
          ...(e.error !== undefined
            ? { error: e.error } : {}) };
      },
    };
    function commandTtl(args) {
      if (args.ttlMinutes === undefined) return 1440;
      const v = args.ttlMinutes;
      if (!Number.isInteger(v) || v < 1 || v > 1440)
        throw err("invalid_params",
          "ttlMinutes must be 1...1440");
      return v;
    }
    function requireEditorSeat(memoId) {
      const seat = snapshot.editor || null;
      if (!seat?.memoId)
        throw err("nav_unavailable",
          "no editor is open");
      if (seat.memoId !== memoId)
        throw err("memo_busy",
          "memo " + seat.memoId
          + " is open in the editor, not " + memoId);
      return seat;
    }
    // OPS 单源拉取（有界 4s）：失败签名同 iOS
    // <源>:net|http<码>|parse 口径的 failure 段。
    async function fetchOpsSource(base) {
      if (typeof global.fetch !== "function")
        return { set: null, httpStatus: 0,
          failure: "net", error: "fetch unavailable" };
      try {
        const ctrl = typeof AbortController
            !== "undefined" ? new AbortController() : null;
        const timer = ctrl
          ? setTimeout(() => ctrl.abort(), 4000) : null;
        const resp = await global.fetch(
          base + "?t=" + Math.floor(Date.now() / 1000),
          { headers: { "Cache-Control": "no-store" },
            ...(ctrl ? { signal: ctrl.signal } : {}) });
        if (timer) clearTimeout(timer);
        const text = await resp.text();
        let set = null;
        try { set = sanitizeOps(JSON.parse(text)); }
        catch (_) { set = null; }
        if (resp.status === 200 && set)
          return { set, httpStatus: resp.status };
        return { set: null, httpStatus: resp.status,
          failure: resp.status === 200
            ? "parse" : "http" + resp.status };
      } catch (e) {
        return { set: null, httpStatus: 0,
          failure: "net",
          error: String(e).slice(0, 120) };
      }
    }
    function subPayload(store, sub) {
      return { subscriptionId: sub.id,
        topics: [...sub.topics].sort(),
        nextSeq: sub.seq || 0, epoch: store.epoch,
        pollTool: "events_poll",
        queueCap: EVENT_QUEUE_CAP,
        transport: "web-local", sealed: false };
    }
    // Diag 条目源：快照在位用快照，否则读 Web
    // Diag localStorage 真源（moment_diag_v1 行串 /
    // moment_diag_archives_v1 归档），不回空假象。
    function levelRank(level) {
      return { trace: -1, all: -1, warn: 1,
        error: 2 }[level] ?? 0;
    }
    function normalizeDiag(raw, day) {
      if (raw && typeof raw === "object")
        return { ts: raw.ts ?? null,
          level: raw.level || "info",
          text: String(raw.text ?? "") };
      const text = String(raw);
      const m = text.match(
        /^\[(\d{2}):(\d{2}):(\d{2})(?: ([WET]))?\]/);
      const level = !m ? "info"
        : m[4] === "W" ? "warn" : m[4] === "E" ? "error"
        : m[4] === "T" ? "trace" : "info";
      let ts = null;
      if (m) {
        const d = day ? new Date(day + "T00:00:00")
          : new Date();
        d.setHours(+m[1], +m[2], +m[3], 0);
        ts = d.getTime();
      }
      return { ts, level, text };
    }
    function diagEntries(args) {
      const scope = args.scope || "today";
      if (scope === "archive") {
        const stamp = args.archiveStamp;
        if (!stamp)
          throw err("invalid_params",
            "archiveStamp required");
        const archives = snapshot.diagArchives
          || lsGet("moment_diag_archives_v1") || [];
        const arc = (Array.isArray(archives)
          ? archives : []).find((a) => a
            && (a.day === stamp || a.stamp === stamp
              || String(a.at) === stamp));
        if (!arc)
          throw err("invalid_params", "archive not found");
        return (arc.lines || arc.entries || []).map(
          (e) => normalizeDiag(e, arc.day));
      }
      if (scope !== "today")
        throw err("invalid_params",
          "scope must be today or archive");
      const raw = (snapshot.diag || []).length
        ? snapshot.diag
        : lsGet("moment_diag_v1") || [];
      return (Array.isArray(raw) ? raw : []).map(
        (e) => normalizeDiag(e));
    }
    function byteGuard(entries) {
      const out = [...entries];
      while (out.length > 1 && enc.encode(
          JSON.stringify({ entries: out })).length
          > LIMITS.resultBytes - 1024)
        out.shift();
      return out;
    }
    // 本地离线队列读面认模块级 loadQueueEntries
    // （过期 pending 读时转 expired 并落盘）。
    return {
      ops, memos,
      async call(manifest, tool, args) {
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        // 门序与 iOS 插件路同序同码：宿主声明门
        // 先行（未声明一律 scope_denied，含未知
        // 工具），再分发器未知→测试面隔离→安全
        // 模式受限集→层授权（read 亦须授）。
        if (!(manifest.tools || []).includes(tool))
          throw err("scope_denied", "undeclared " + tool);
        if (!TOOLSET.has(tool))
          throw err("unknown_tool",
            "tool not in manifest: " + tool);
        if (TESTONLY.has(tool))
          throw err("bridge_tests_disabled",
            "bridge test tools are not compiled "
            + "into this build");
        const limited = rescueState.safeMode
          || mergedOpsSet(
              opsLayers().cacheSet,
              activeOpsCommand(opsLedger)).forceSafeMode;
        if (limited && !SAFE_LIMITED.has(tool))
          throw err("safe_mode_limited",
            "safe mode: tool not in the limited "
            + "dispatcher set");
        const layer = toolLayer(tool);
        // read 门强制（同 iOS callableTools）：未授
        // read 只读工具亦拒，不恒授放行。
        if (grants[layer] !== true)
          throw err("scope_denied", layer + " not granted");
        if (!IMPLEMENTED.has(tool))
          throw err("tool_unavailable_on_web", tool);
        if (DATA_WRITE.has(tool) && rescueState.readOnly)
          throw err("read_only_mode",
            "library is open read-only; write tools "
            + "are unavailable");
        const a = { ...(args || {}) };
        // 插件自检探针保留标记：剥离后不入调用
        // 记录（故意失败路径验回码，同 iOS）。
        const isProbe = a._probe === true;
        delete a._probe;
        // batch 子 op 逐件认声明（一期契约）：
        // 只声明 notes_batch 不扩权到子工具。
        if (tool === "notes_batch"
            && Array.isArray(a.ops)) {
          for (const [i, op] of a.ops.entries())
            if (op && op.tool
                && !(manifest.tools || [])
                  .includes(op.tool))
              throw err("scope_denied",
                "batch op " + i + " tool not declared: "
                + op.tool);
        }
        preauthGate({ kind: "call", tool, args: a });
        // _queue 标记：显式入队不即时执行，回排队
        // 回执（TTL 取 _queue.ttlMs、钳制同 relay；
        // owner 绑 manifest.id，幂等在执行时认）。
        if (a._queue) {
          const ttlMs = a._queue
              && typeof a._queue === "object"
            ? a._queue.ttlMs : undefined;
          const out = await enqueueQueue(
            tool, a, ttlMs, manifest.id);
          if (!isProbe) hooks.onCall && hooks.onCall(tool, layer);
          return out;
        }
        const dry = await twoStageGate(tool, a);
        if (dry) return dry;
        // 幂等回放（一期契约）：作用域=来源+
        // 工具+键；同参回首次结果、异参冲突；
        // 只登记成功，失败不烧键。
        let idemCtx = null;
        if (IDEM_TOOLS.has(tool)
            && typeof a.idempotencyKey === "string"
            && a.idempotencyKey) {
          const source = hooks.source
            || (manifest.id
              ? "plugin:" + manifest.id : "web-local");
          const scope = idemScope(source, tool,
            a.idempotencyKey);
          const hash = await paramsHash(a);
          const replay = idemLookup(scope, hash);
          if (replay) return replay;
          idemCtx = { scope, hash };
        }
        const out = await handlers[tool](a, manifest);
        if (idemCtx)
          idemRecord(idemCtx.scope, idemCtx.hash, out);
        if (enc.encode(JSON.stringify(out)).length
            > LIMITS.resultBytes)
          throw err("plugin_result_too_large");
        if (!isProbe) hooks.onCall && hooks.onCall(tool, layer);
        return out;
      },
      // 宿主入队写面：ttl 可为毫秒数或 {ttlMs}。
      enqueue(tool, args, ttl, owner) {
        const ttlMs = ttl && typeof ttl === "object"
          ? ttl.ttlMs : ttl;
        return enqueueQueue(tool, args || {}, ttlMs, owner);
      },
      completeQueue(queueId, outcome) {
        return completeQueue(queueId, outcome);
      },
      // moment.ui 四门：配额共用、manifest 逐项声
      // 明、grants.ui 授权、hooks.uiDrive 宿主执行
      // （无钩子 ui_unavailable 拒，不假成功）；
      // 横幅一键停止后后续动作全拒 ui_drive_stopped
      // （即时断，不依赖插件配合，同 iOS 引擎）。
      async uiDrive(manifest, action, args) {
        preauthGate({ kind: "ui", action });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (typeof hooks.uiStopped === "function"
            && hooks.uiStopped())
          throw err("ui_drive_stopped",
            "stopped by user from banner");
        if (!["tap", "scroll", "input", "compose"].includes(action))
          throw err("invalid_params",
            "unknown ui action: " + action);
        if (!(manifest.uiDrive || []).includes(action)
            && !(action === "compose"
              && (manifest.uiDrive || [])
                .includes("input")))
          throw err("scope_denied",
            "uiDrive " + action + " not declared");
        if (grants.ui !== true)
          throw err("scope_denied",
            "ui scope not granted");
        if (typeof hooks.uiDrive !== "function")
          throw err("ui_unavailable",
            "no host uiDrive hook wired");
        const a = args || {};
        if (action === "tap"
            && (typeof a.x !== "number"
              || typeof a.y !== "number"))
          throw err("invalid_params",
            "tap requires numeric x/y");
        if (action === "scroll"
            && (typeof a.dx !== "number"
              || typeof a.dy !== "number"))
          throw err("invalid_params",
            "scroll requires numeric dx/dy");
        if (action === "input"
            && typeof a.text !== "string")
          throw err("invalid_params",
            "input requires text string");
        if (action === "compose"
            && !Array.isArray(a.steps))
          throw err("invalid_params",
            "compose requires steps array");
        const r = await hooks.uiDrive(
          action, a, manifest);
        if (!r || typeof r !== "object" || r.ok === false)
          throw err("ui_unavailable",
            "uiDrive hook returned no success receipt");
        return r;
      },
      // moment.share：配额计入 call 共用账（同
      // iOS callCount），开关/声明/载荷/呈现门序
      // 认 hooks.share（面板以 share.js createShare
      // 构造，门序同 iOS）；无钩子回 share_disabled
      // 不假成功（features.share 同认此钩子）。
      // moment.notify：声明 notify 才可发，
      // 认浏览器 Notification 授权（未授权回
      // notify_not_granted 不假成功）；标题带
      // 插件名防冒充，单次运行限 3 条。
      async notify(manifest, payload) {
        preauthGate({ kind: "notify" });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (manifest.notify !== true)
          throw err("notify_not_declared",
            "manifest does not declare notify");
        if (!payload || !payload.title)
          throw err("invalid_params",
            "notify payload needs title");
        if (typeof Notification === "undefined"
            || Notification.permission !== "granted")
          throw err("notify_not_granted",
            "browser notification not granted");
        new Notification(
          manifest.name + " · "
            + String(payload.title).slice(0, 80),
          { body: String(payload.body || "")
              .slice(0, 200) });
        return { posted: true };
      },
      async share(manifest, payload) {
        preauthGate({ kind: "share" });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (typeof hooks.share !== "function")
          throw err("share_disabled",
            "moment.share is disabled");
        return hooks.share(manifest, payload);
      },
      // moment.net：配额计入 call 共用账（同
      // iOS callCount），判定/授权/确认/传输
      // 认 hooks.net（面板以 net.js createNet
      // 构造，门序同 iOS）；无钩子回
      // net_feature_disabled 不假成功
      // （features.net 同认此钩子）。
      async net(manifest, payload) {
        preauthGate({ kind: "net" });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (typeof hooks.net !== "function")
          throw err("net_feature_disabled",
            "moment.net is disabled");
        return hooks.net(manifest, payload);
      },
      // moment.ai：配额计入 call 共用账（同
      // iOS callCount），判定/独立授权/提供
      // 商/用量账认 hooks.ai（面板以 ai.js
      // createAI 构造，门序同 iOS）；预授权
      // 运行云端恒拒认 ai.js authorize 的
      // mode 过滤（classifyAction 同口径，
      // 本面不另判 mode）；无钩子回
      // ai_feature_disabled 不假成功
      // （features.ai 同认此钩子）。
      async ai(manifest, payload) {
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (typeof hooks.ai !== "function")
          throw err("ai_feature_disabled",
            "moment.ai is disabled");
        return hooks.ai(manifest, payload);
      },
      // moment.config 只读面：非密回有效值、
      // secret 恒 null、未声明/未填 undefined；
      // 配额计入 call 共用账。config.js 缺席
      // 回 plugin_config_unavailable 不假成功
      // （features.config 同认模块在位）。
      config(manifest, op, key) {
        preauthGate({ kind: "config", op });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        const C = global.MomentPluginConfig;
        if (!C)
          throw err("plugin_config_unavailable",
            "moment.config is unavailable");
        if (op === "get")
          return C.scriptGet(manifest, key);
        if (op === "has")
          return C.scriptHas(manifest, key);
        throw err("invalid_params",
          "unknown config op: " + op);
      },
      // moment.attachments：配额计入 call 共用
      // 账；声明/授权/属主/锁定/配额门认面板
      // 钩子内 attachment-handles 注册表（与
      // iOS 同形状态机）；无钩子回
      // attachment_feature_disabled 不假成功。
      async attachments(manifest, op, args) {
        preauthGate({ kind: "attachments", op });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (typeof hooks.attachments !== "function")
          throw err("attachment_feature_disabled",
            "moment.attachments is disabled");
        return hooks.attachments(manifest, op, args);
      },
      // moment.data 隔离区：命名空间认 manifest.id，
      // 配额/键数/单值上限如实拒。
      data(manifest, op, key, value) {
        preauthGate({ kind: "data", op });
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        const pluginId = manifest?.id;
        if (!pluginId)
          throw err("invalid_params",
            "plugin id required");
        const store = loadPluginData(pluginId);
        if (op === "keys")
          return Object.keys(store).sort();
        if (!key || typeof key !== "string"
            || key.length > 128)
          throw err("invalid_params",
            "key must be a string of 1...128 chars");
        if (op === "get")
          return key in store ? store[key] : null;
        if (op === "delete") {
          const existed = key in store;
          delete store[key];
          lsSet(pluginDataKey(pluginId), store);
          return { key, deleted: existed };
        }
        if (op === "set") {
          let serialized;
          try { serialized = JSON.stringify(value); }
          catch (_) {
            throw err("invalid_params",
              "value must be JSON-serializable");
          }
          if (serialized === undefined)
            throw err("invalid_params",
              "value must be JSON-serializable");
          const valueBytes = enc.encode(serialized).length;
          if (valueBytes > DATA_VALUE_BYTES)
            throw err("plugin_data_quota_exceeded",
              "value exceeds " + DATA_VALUE_BYTES
              + " bytes");
          if (!(key in store)
              && Object.keys(store).length
                >= DATA_MAX_KEYS)
            throw err("plugin_data_quota_exceeded",
              "too many keys (max " + DATA_MAX_KEYS
              + ")");
          const next = { ...store, [key]: value };
          const totalBytes = enc.encode(
            JSON.stringify(next)).length;
          if (totalBytes > DATA_QUOTA_BYTES)
            throw err("plugin_data_quota_exceeded",
              "plugin data quota exceeded ("
              + DATA_QUOTA_BYTES + " bytes)");
          lsSet(pluginDataKey(pluginId), next);
          return { key, bytes: valueBytes, totalBytes };
        }
        throw err("invalid_params",
          "unknown data op: " + op);
      },
    };
  }

  // capabilitiesFor 为 conformance/旧消费方别名，
  // 单源认 capabilities（双端同键集同值）。
  function capabilitiesFor(manifest, grants) {
    return capabilities(manifest, grants, {});
  }

  // ── Worker 沙箱（SAB 同步桥）──
  // 布局：Int32[0]=状态(0空闲1请求2响应) [1]=字节长；
  // 字节区偏移 8 起，容量 1MiB。
  const SAB_BYTES = 8 + 1048576;
  let running = false;
  function workerSource() {
    return `
      let sab=null,i32=null,u8=null,manifest=null,grants=null;
      const enc=new TextEncoder(),dec=new TextDecoder();
      function syncRequest(payload){
        const bytes=enc.encode(JSON.stringify(payload));
        if(bytes.length>1048576)throw Object.assign(
          new Error("plugin_result_too_large"),
          {code:"plugin_result_too_large"});
        u8.set(bytes,8);
        Atomics.store(i32,1,bytes.length);
        Atomics.store(i32,0,1);
        Atomics.notify(i32,0);
        while(Atomics.load(i32,0)!==2)
          Atomics.wait(i32,0,1,1000);
        const len=Atomics.load(i32,1);
        const out=dec.decode(u8.slice(8,8+len));
        Atomics.store(i32,0,0);Atomics.notify(i32,0);
        return JSON.parse(out);
      }
      function unwrap(r){
        if(r&&r.__error)throw Object.assign(
          new Error(r.__error.message||r.__error.code),
          {code:r.__error.code});
        return r&&r.undefined?undefined
          :(r?r.value:undefined);
      }
      // 沙箱收紧：无网络、无第二段代码、无存储直达。
      for(const k of ["fetch","importScripts","XMLHttpRequest",
          "WebSocket","EventSource","indexedDB","caches"])
        try{Object.defineProperty(self,k,
          {value:undefined,configurable:false});}catch(_){}
      self.onmessage=(e)=>{
        const d=e.data;
        sab=d.sab;i32=new Int32Array(sab);
        u8=new Uint8Array(sab);
        manifest=d.manifest;grants=d.grants;
        const moment=Object.freeze({
          invocation:Object.freeze(d.invocation||{kind:"manual"}),
          call(tool,args){return unwrap(syncRequest(
            {kind:"call",tool,args:args||{}}));},
          confirm(title,message){return unwrap(syncRequest(
            {kind:"confirm",title,message}));},
          log(message){syncRequest(
            {kind:"log",message:String(message)});},
          capabilities(){return d.capabilities;},
          share(payload){return unwrap(syncRequest(
            {kind:"share",payload:payload||{}}));},
          notify(payload){return unwrap(syncRequest(
            {kind:"notify",payload:payload||{}}));},
          net:Object.freeze({
            request(payload){return unwrap(syncRequest(
              {kind:"net",payload:payload||{}}));},
          }),
          ai:Object.freeze({
            generate(payload){return unwrap(syncRequest(
              {kind:"ai",payload:payload||{}}));},
          }),
          config:Object.freeze({
            get(key){return unwrap(syncRequest(
              {kind:"config",op:"get",key}));},
            has(key){return unwrap(syncRequest(
              {kind:"config",op:"has",key}));},
          }),
          attachments:Object.freeze({
            open(args){return unwrap(syncRequest(
              {kind:"attachments",op:"open",
               args:args||{}}));},
            stat(handle){return unwrap(syncRequest(
              {kind:"attachments",op:"stat",
               args:{handle}}));},
            readChunk(handle,args){return unwrap(
              syncRequest({kind:"attachments",
                op:"readChunk",
                args:{handle,...(args||{})}}));},
            close(handle){return unwrap(syncRequest(
              {kind:"attachments",op:"close",
               args:{handle}}));},
            beginWrite(args){return unwrap(
              syncRequest({kind:"attachments",
                op:"beginWrite",args:args||{}}));},
            writeChunk(uploadId,args){return unwrap(
              syncRequest({kind:"attachments",
                op:"writeChunk",
                args:{uploadId,...(args||{})}}));},
            commitWrite(uploadId){return unwrap(
              syncRequest({kind:"attachments",
                op:"commitWrite",args:{uploadId}}));},
            abortWrite(uploadId){return unwrap(
              syncRequest({kind:"attachments",
                op:"abortWrite",args:{uploadId}}));},
          }),
          ui:Object.freeze({
            tap(x,y){return unwrap(syncRequest(
              {kind:"ui",action:"tap",args:{x,y}}));},
            scroll(dx,dy){return unwrap(syncRequest(
              {kind:"ui",action:"scroll",
               args:{dx,dy}}));},
            input(text){return unwrap(syncRequest(
              {kind:"ui",action:"input",
               args:{text:String(text)}}));},
            compose(steps){return unwrap(syncRequest(
              {kind:"ui",action:"compose",
               args:{steps:steps||[]}}));},
          }),
          data:Object.freeze({
            get(key){return unwrap(syncRequest(
              {kind:"data",op:"get",key}));},
            set(key,value){return unwrap(syncRequest(
              {kind:"data",op:"set",key,value}));},
            delete(key){return unwrap(syncRequest(
              {kind:"data",op:"delete",key}));},
            keys(){return unwrap(syncRequest(
              {kind:"data",op:"keys"}));},
          }),
        });
        try{
          const fn=new Function("moment","body",
            '"use strict";return eval(body);');
          let result=fn(moment,d.body);
          // 回读序列化口径同 iOS（锁 [410]）：
          // 字符串原文、undefined/null 空值、
          // 其余须 JSON 可序列化；循环/BigInt/
          // 函数回 plugin_result_unserializable
          // 不冒充成功（结构化克隆会静默带过
          // BigInt/函数须在此单点判）。
          if(result!==undefined&&result!==null
              &&typeof result!=="string"){
            let text;
            try{text=JSON.stringify(result);}
            catch(_){text=undefined;}
            if(text===undefined){
              const e=new Error(
                "plugin result is not "
                +"JSON-serializable");
              e.code="plugin_result_unserializable";
              throw e;
            }
          }
          self.postMessage({ok:true,
            result:result===undefined?null:result});
        }catch(ex){
          self.postMessage({ok:false,code:ex.code||
            "plugin_script_error",
            message:String(ex.message||ex)});
        }
      };`;
  }
  async function runPlugin(pkg, snapshot, grants, hooks) {
    if (running) throw err("plugin_busy");
    declarationCheck(pkg.manifest);
    // required 配置未填拒运行（可安装、不
    // 静默以空值执行）；config.js 缺席而
    // 声明 required 同拒不放行。门序在宿主
    // 可用性之前：配置缺失是插件态问题，
    // 先于环境问题点名。
    const cfgMissing = global.MomentPluginConfig
      ? global.MomentPluginConfig
          .missingRequired(pkg.manifest)
      : (pkg.manifest.config || [])
          .filter((f) => f.required
            && f.default === undefined)
          .map((f) => f.key);
    if (cfgMissing.length)
      throw err("plugin_config_missing",
        "plugin config missing: "
        + cfgMissing.join(","));
    if (typeof SharedArrayBuffer === "undefined"
        || !global.crossOriginIsolated)
      throw err("plugin_host_unavailable",
        "cross-origin isolation required");
    hooks = hooks || {};
    // 界面操控运行时横幅（四门之三）：声明
    // uiDrive 的插件运行期间根层常驻，停止键
    // 真实点按即时断后续驱动；横幅自身安全面
    // 标记，驱动落点命中一律拒（宿主钩子判）。
    let uiStopped = false;
    let banner = null;
    if ((pkg.manifest.uiDrive || []).length
        && typeof document !== "undefined") {
      const text = (hooks.uiBannerText
        || "Plugin is controlling the interface")
        .replace("{name}", pkg.manifest.name
          || pkg.manifest.id || "");
      banner = document.createElement("div");
      banner.id = "mn-uidrive-banner";
      banner.setAttribute("role", "status");
      banner.setAttribute("data-moment-safety",
        "uidrive-banner");
      // 横幅收敛全局浮层令牌（同 .multi-bar 玻璃
      // overlay 族），不自持底色/圆角/阴影数值。
      banner.style.cssText = "position:fixed;"
        + "top:calc(env(safe-area-inset-top) + 8px);"
        + "left:50%;transform:translateX(-50%);"
        + "z-index:var(--z-top);display:flex;gap:12px;"
        + "align-items:center;padding:14px 16px;"
        + "border-radius:var(--radius-28);max-width:92vw;"
        + "background:var(--glass-overlay-bg);"
        + "backdrop-filter:var(--glass-overlay-filter);"
        + "-webkit-backdrop-filter:"
        + "var(--glass-overlay-filter);"
        + "border:.5px solid var(--glass-overlay-border);"
        + "color:var(--text-main);"
        + "box-shadow:var(--glass-shadow);"
        + "font-size:var(--font-13);"
        + "font-weight:var(--font-weight-bold)";
      const label = document.createElement("span");
      label.textContent = text;
      const stop = document.createElement("button");
      stop.type = "button";
      stop.textContent = hooks.uiStopText || "Stop";
      stop.setAttribute("data-act", "uidrive-stop");
      stop.style.cssText = "font:inherit;cursor:pointer;"
        + "min-height:44px;padding:6px 14px;"
        + "border-radius:var(--radius-999);"
        + "background:var(--glass-control-bg);"
        + "border:.5px solid var(--glass-control-border);"
        + "color:var(--color-danger-fg)";
      stop.onclick = () => {
        uiStopped = true;
        label.textContent = text;
        stop.disabled = true;
        if (hooks.onUiStop) hooks.onUiStop(pkg.manifest);
        if (hooks.log) hooks.log(pkg.manifest,
          "uiDrive stopped_by_user");
      };
      banner.append(label, stop);
    }
    const dispatcher = makeDispatcher(snapshot, grants, {
      ...hooks, uiStopped: () => uiStopped });
    const sab = new SharedArrayBuffer(SAB_BYTES);
    const i32 = new Int32Array(sab); const u8 = new Uint8Array(sab);
    const worker = new Worker(URL.createObjectURL(
      new Blob([workerSource()], { type: "text/javascript" })));
    running = true;
    // 执行超时账：confirm 等待期暂停计时（用户
    // 思考不计执行超时，同 iOS deadline 顺延），
    // 其余时间照常累计强杀。
    let remainMs = LIMITS.timeoutMs;
    let armStart = 0;
    let timer = null;
    let rejectDone = null;
    let confirmCount = 0;
    let logCount = 0;
    let logDropped = 0;
    const armTimer = () => {
      armStart = Date.now();
      timer = setTimeout(() => {
        worker.terminate();
        if (rejectDone) rejectDone(err("plugin_timeout"));
      }, Math.max(0, remainMs));
    };
    const pauseTimer = () => {
      if (timer) clearTimeout(timer);
      timer = null;
      remainMs -= Date.now() - armStart;
    };
    try {
      if (banner) document.body.appendChild(banner);
      const done = new Promise((resolve, reject) => {
        rejectDone = reject;
        armTimer();
        worker.onmessage = (e) => {
          if (timer) clearTimeout(timer);
          resolve(e.data);
        };
        worker.onerror = (e) => {
          if (timer) clearTimeout(timer);
          reject(err("plugin_script_error",
            String(e.message || e)));
        };
      });
      // 主线程请求泵：waitAsync 可用则用，否则轮询。
      let pumping = true;
      const pump = async () => {
        while (pumping) {
          if (Atomics.load(i32, 0) !== 1) {
            await new Promise((r) => setTimeout(r, 2));
            continue;
          }
          const len = Atomics.load(i32, 1);
          const req = JSON.parse(dec.decode(u8.slice(8, 8 + len)));
          let resp;
          try {
            let value;
            if (req.kind === "call")
              value = await dispatcher.call(
                pkg.manifest, req.tool, req.args);
            else if (req.kind === "ui")
              value = await dispatcher.uiDrive(
                pkg.manifest, req.action, req.args);
            else if (req.kind === "data")
              value = dispatcher.data(
                pkg.manifest, req.op, req.key,
                req.value);
            else if (req.kind === "config")
              value = dispatcher.config(
                pkg.manifest, req.op, req.key);
            else if (req.kind === "notify")
              value = await dispatcher.notify(
                pkg.manifest, req.payload);
            else if (req.kind === "share") {
              // 分享等待不计执行超时（同 confirm
              // 顺延），单次上限认 confirmMaxMs
              // （180s，与 share waitMaxMs 同值）；
              // 超时回 share_unavailable 不挂泵。
              pauseTimer();
              try {
                value = await Promise.race([
                  dispatcher.share(pkg.manifest,
                    req.payload),
                  new Promise((_, reject) =>
                    setTimeout(() => reject(err(
                      "share_unavailable",
                      "system share sheet unavailable "
                      + "(background or no presenter)")),
                      LIMITS.confirmMaxMs)),
                ]);
              } finally {
                armTimer();
              }
            }
            else if (req.kind === "net") {
              // 确认+网络等待不计执行超时（同
              // confirm 顺延）；单次上限认确认
              // 180s + 传输 15s×(1+3 跳) 上界，
              // 超时回 net_timeout 不挂泵。
              pauseTimer();
              try {
                value = await Promise.race([
                  dispatcher.net(pkg.manifest,
                    req.payload),
                  new Promise((_, reject) =>
                    setTimeout(() => reject(err(
                      "net_timeout",
                      "net request timed out")),
                      LIMITS.confirmMaxMs + 60000)),
                ]);
              } finally {
                armTimer();
              }
            }
            else if (req.kind === "ai") {
              // AI 等待不计执行超时（PHASE3
              // §5，同 confirm 顺延）；单次上限
              // 120s 认 ai.js，泵侧上界留余量
              // 回 ai_timeout 不挂泵。
              pauseTimer();
              try {
                value = await Promise.race([
                  dispatcher.ai(pkg.manifest,
                    req.payload),
                  new Promise((_, reject) =>
                    setTimeout(() => reject(err(
                      "ai_timeout",
                      "ai generation timed out")),
                      125000)),
                ]);
              } finally {
                armTimer();
              }
            }
            else if (req.kind === "attachments")
              value = await dispatcher.attachments(
                pkg.manifest, req.op, req.args);
            else if (req.kind === "confirm") {
              // 预授权运行 confirm 恒拒（PHASE3
              // §4），不弹窗不降级为已确认。
              if (hooks.preauthorized)
                throw err(
                  "trigger_not_preauthorized",
                  "confirm not allowed in "
                  + "preauthorized trigger run");
              if (++confirmCount
                  > LIMITS.confirmMaxPerRun)
                throw err("plugin_quota_exceeded",
                  "confirm limit "
                  + LIMITS.confirmMaxPerRun
                  + " per run exceeded");
              pauseTimer();
              try {
                // 单次上限 180s、无呈现面回 false
                // （默认拒绝，同 iOS）；标题/正文
                // 截断防冒充刷屏（80/2000 同 iOS）。
                value = typeof hooks.confirm
                    === "function"
                  ? await Promise.race([
                      Promise.resolve(hooks.confirm(
                        pkg.manifest,
                        String(req.title || "")
                          .slice(0, 80),
                        String(req.message || "")
                          .slice(0, 2000))),
                      new Promise((r) => setTimeout(
                        () => r(false),
                        LIMITS.confirmMaxMs)),
                    ])
                  : false;
              } finally {
                armTimer();
              }
              value = !!value;
            } else if (req.kind === "log") {
              if (++logCount > LIMITS.logMaxPerRun)
                logDropped++;
              else if (typeof hooks.log === "function")
                hooks.log(pkg.manifest,
                  String(req.message)
                    .slice(0, LIMITS.logMaxChars));
              value = null;
            }
            resp = value === undefined
              ? { value: null, undefined: true }
              : { value };
          } catch (ex) {
            resp = { __error: { code: ex.code || "internal",
              message: String(ex.message || ex) } };
          }
          let bytes = enc.encode(JSON.stringify(resp));
          // 回包超 SAB 容量回码不静默截断/不挂泵。
          if (bytes.length > 1048576)
            bytes = enc.encode(JSON.stringify({
              __error: {
                code: "plugin_result_too_large",
                message: "tool result exceeds host "
                  + "channel capacity" } }));
          u8.set(bytes, 8);
          Atomics.store(i32, 1, bytes.length);
          Atomics.store(i32, 0, 2);
          Atomics.notify(i32, 0);
        }
      };
      const pumpDone = pump();
      worker.postMessage({ sab, body: pkg.body,
        manifest: pkg.manifest, grants,
        // 调用上下文冻结注入（PHASE3 §3）：手
        // 动运行 kind:"manual"，触发运行认调度
        // 器 invocation（runId/triggerId/event，
        // 后台永不带选区与正文）。
        invocation: hooks.invocation
          || { kind: "manual",
               runId: "manual-" + Date.now()
                 .toString(36) },
        capabilities: capabilities(
          pkg.manifest, grants, hooks) });
      const out = await done;
      pumping = false;
      if (logDropped > 0
          && typeof hooks.log === "function")
        hooks.log(pkg.manifest,
          "log rate limited dropped=" + logDropped);
      await pumpDone.catch(() => {});
      if (!out.ok) {
        if (out.code
            === "plugin_result_unserializable"
            && typeof hooks.log === "function")
          hooks.log(pkg.manifest,
            "result_unserializable id="
            + pkg.manifest.id
            + " src=plugin:" + pkg.manifest.id);
        throw err(out.code, out.message);
      }
      if (enc.encode(typeof out.result==="string"
            ? out.result
            : JSON.stringify(out.result) || "").length
          > LIMITS.resultBytes)
        throw err("plugin_result_too_large");
      return { result: out.result, ops: dispatcher.ops,
        memos: dispatcher.memos };
    } finally {
      running = false;
      worker.terminate();
      if (banner) banner.remove();
    }
  }

  global.MomentPluginHost = { REGISTRY, LIMITS, HOST_VERSION,
    parsePackage, signaturePayload,
    validateConfig, configCanonical,
    configLayoutHash,
    validatePhase3, phase3Canonical,
    verifyPackage, declarationCheck, effectiveTools,
    capabilities, capabilitiesFor,
    indexEntryMismatch, SAFETY_SURFACES,
    makeDispatcher, runPlugin, drainQueue,
    queueSnapshot: () => loadQueueEntries()
      .map((e) => ({ ...e })),
    sha256Hex, docHashOf, utf8Slice, pluginStore,
    toolLayer, clearPluginData,
    DATA_LIMITS: { quotaBytes: DATA_QUOTA_BYTES,
      maxKeys: DATA_MAX_KEYS,
      valueBytes: DATA_VALUE_BYTES },
    QUEUE_LIMITS: { pendingMax: QUEUE_PENDING_MAX,
      entriesMax: QUEUE_ENTRIES_MAX,
      ttlMinMs: QUEUE_TTL_MIN_MS,
      ttlMaxMs: QUEUE_TTL_MAX_MS,
      ttlDefaultMs: QUEUE_TTL_DEFAULT_MS } };
})(typeof window !== "undefined" ? window : globalThis);
