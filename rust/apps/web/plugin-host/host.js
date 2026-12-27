// Moment Web 插件宿主首波（feat/web-plugin-host，
// 2026-12-26 用户裁定开）：按 bridge/contract/
// WEB-HOST.md 同构规格——Worker 沙箱、moment.call
// 同步语义（SharedArrayBuffer + Atomics.wait，
// 需跨源隔离）、manifest Ed25519 验签、声明∩授权
// 权限交集、商店/已安装最小面。
// 工具注册表与 iOS/relay 四方对账（conformance
// 脚本实读本文件 REGISTRY 段）；现行实现 46 件
// （全部生产工具：首波十件 + 工具分发补齐批 +
// 本批剩余 20 件 ops/rescue/settings 写/editor
// 导航/永删/快照恢复），13 件 testOnly 永不实现、
// 声明即拒。Web 本地真形态：OPS 指令/命令/救援/
// 设置状态账落 localStorage，两段提交令牌绑参数
// 哈希 60s 一次性，须宿主执行的动作（清缓存/只
// 读打开/布防/导航/恢复等）以 ops 记录回主线程、
// 无宿主通道如实回 nav_unavailable 等错误码不假
// 成功；snapshot.rescue/ops/settings/editor/
// backupSnapshots 为宿主供数面。events/queue 为
// Web 本地形态（localStorage 落盘、明文事件、无
// relay 加密帧，diag.stream 须 ops 授权），queue
// 入队写面、moment.ui（uiDrive 声明∩grants.ui∩
// hooks.uiDrive）、moment.data 插件隔离区在位，
// capabilities/bridge_status 如实标注。
(function (global) {
  "use strict";

  // ── 工具注册表（conformance 对账源，勿手改漂移）──
  const REGISTRY = {
    protocolVersion: "2025-06-18",
    apiVersion: "1.0",
    tools: ["bridge_status","app_state","diag_tail","diag_search","export_probe","export_fail_probe","notes_list","notes_search","notes_get","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_get","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","notes_delete_permanent","editor_delete_block","editor_move_block","editor_open","editor_get_state","editor_focus_block","editor_save_now","uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","backup_restore_snapshot","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","export_note","events_subscribe","events_unsubscribe","events_poll","diag_stream_snapshot","queue_list","queue_result"],
    write: ["settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","editor_delete_block","editor_move_block","editor_open","editor_focus_block","editor_save_now","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch"],
    ops: ["ops_refresh","notes_delete_permanent","rescue_try_normal_start","rescue_arm_safe_mode","backup_restore_snapshot","ops_command_issue","ops_command_revoke","rescue_clear_caches","rescue_open_readonly","diag_stream_snapshot"],
    testOnly: ["uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","export_probe","export_fail_probe"],
    implemented: ["notes_list","notes_get","export_note","app_state","bridge_status","rescue_status","diag_stream_snapshot","notes_create","editor_insert_block","notes_soft_delete","notes_batch","notes_search","diag_tail","diag_search","editor_update_block","editor_set_block_type","editor_delete_block","editor_move_block","notes_restore_deleted","settings_get","editor_get_state","events_subscribe","events_unsubscribe","events_poll","queue_list","queue_result","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_delete_permanent","editor_open","editor_focus_block","editor_save_now","backup_restore_snapshot"],
  };
  const LIMITS = { timeoutMs: 5000, maxCalls: 200,
    scriptBytes: 262144, resultBytes: 262144,
    exportBytes: 524288, payloadBytes: 261120 };
  const TOOLSET = new Set(REGISTRY.tools);
  const WRITE = new Set(REGISTRY.write);
  const OPS = new Set(REGISTRY.ops);
  const TESTONLY = new Set(REGISTRY.testOnly);
  const IMPLEMENTED = new Set(REGISTRY.implemented);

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

  // ── 包解析与验签 ──
  function parsePackage(source) {
    if (enc.encode(source).length > LIMITS.scriptBytes)
      throw err("plugin_script_too_large");
    const close = source.indexOf("*/");
    if (!source.startsWith("/* moment-plugin") || close < 0)
      throw err("plugin_bad_package", "missing manifest header");
    const header = source.slice(0, close);
    let manifest;
    try {
      manifest = JSON.parse(header.slice(
        header.indexOf("{"), header.lastIndexOf("}") + 1));
    } catch (_) { throw err("plugin_bad_package", "manifest json"); }
    for (const f of ["id","name","version","apiVersion",
        "author","tools","publicKey","signature"])
      if (manifest[f] === undefined || manifest[f] === "")
        throw err("plugin_bad_package", "missing " + f);
    return { manifest, body: source.slice(close + 2) };
  }
  function signaturePayload(manifest, body) {
    // 载荷与 iOS signingPayload / sign-plugin
    // 同式：ui/net/icon 段在位才入、缺段不
    // 占位，尾换行只由 icon 段或缺省段带。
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
      + (manifest.icon
        ? "\nicon=" + manifest.icon.symbol + ":"
          + manifest.icon.tint + "\n"
        : "\n");
    const hb = enc.encode(head); const bb = enc.encode(body);
    const out = new Uint8Array(hb.length + bb.length);
    out.set(hb); out.set(bb, hb.length);
    return out;
  }
  async function verifyPackage(pkg) {
    const key = await crypto.subtle.importKey("raw",
      b64ToBytes(pkg.manifest.publicKey),
      { name: "Ed25519" }, false, ["verify"]);
    const ok = await crypto.subtle.verify("Ed25519", key,
      b64ToBytes(pkg.manifest.signature),
      signaturePayload(pkg.manifest, pkg.body));
    if (!ok) throw err("plugin_signature_invalid");
    return true;
  }
  // 声明校验：未知/测试专用逐项点名拒绝；超授权不
  // 拒装（权限跟随授权口径），运行时 scope 门拒。
  function declarationCheck(manifest) {
    const bad = [];
    for (const t of manifest.tools || []) {
      if (!TOOLSET.has(t)) bad.push(t + ":unknown_tool");
      else if (TESTONLY.has(t)) bad.push(t + ":test_only_tool");
    }
    for (const u of manifest.uiDrive || [])
      if (!["tap","scroll","input"].includes(u))
        bad.push("uiDrive:" + u);
    if (bad.length)
      throw err("plugin_declaration_rejected", bad.join(", "));
    return true;
  }
  function effectiveTools(manifest, grants) {
    return (manifest.tools || []).filter((t) => {
      const layer = toolLayer(t);
      return layer === "read" || grants[layer] === true;
    }).sort();
  }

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

  // ── 离线队列本地形态写面：pending 上限 50、条
  // 目总上限 100（超限丢最旧终态、pending 满回
  // queue_full 不静默丢）、TTL 缺省 24h 钳
  // 5min..7d、过期 pending 读/入队时转 expired。
  // 与 relay enqueueCall 同口径，落 localStorage。
  const QUEUE_PENDING_MAX = 50;
  const QUEUE_ENTRIES_MAX = 100;
  const QUEUE_TTL_DEFAULT_MS = 24 * 3600 * 1000;
  const QUEUE_TTL_MIN_MS = 5 * 60 * 1000;
  const QUEUE_TTL_MAX_MS = 7 * 24 * 3600 * 1000;
  let queueSeq = 0;
  function loadQueueEntries() {
    const raw = lsGet(LS_QUEUE);
    const entries = Array.isArray(raw) ? raw : [];
    let changed = false;
    const now = Date.now();
    for (const e of entries)
      if (e && e.status === "pending"
          && e.expiresAt && e.expiresAt <= now) {
        e.status = "expired"; changed = true;
      }
    if (changed) lsSet(LS_QUEUE, entries);
    return entries.filter((e) => e && e.queueId);
  }
  function enqueueQueue(tool, args, ttlMs, owner) {
    if (!TOOLSET.has(tool))
      throw err("invalid_params", "unknown tool: " + tool);
    if (TESTONLY.has(tool))
      throw err("invalid_params",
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
    entries.push({ queueId, tool, args: clean,
      owner: owner || "",
      status: "pending", enqueuedAt: now,
      expiresAt: now + ttl, attempts: 0 });
    while (entries.length > QUEUE_ENTRIES_MAX) {
      const idx = entries.findIndex(
        (e) => e.status !== "pending");
      if (idx < 0) break;
      entries.splice(idx, 1);
    }
    lsSet(LS_QUEUE, entries);
    return { queued: true, queueId, tool,
      enqueuedAt: now, expiresAt: now + ttl,
      position: pending + 1, transport: "web-local" };
  }
  // 宿主执行收口：done/failed 落账供 queue_result
  // 拉取；终态条目不可重复收口。
  function completeQueue(queueId, outcome) {
    const entries = loadQueueEntries();
    const e = entries.find((x) => x.queueId === queueId);
    if (!e)
      throw err("queue_not_found",
        "unknown queueId: " + queueId);
    if (e.status !== "pending")
      throw err("invalid_params",
        "queue entry already terminal: " + e.status);
    const o = outcome || {};
    e.status = o.error ? "failed" : "done";
    e.executedAt = Date.now();
    if (o.error) e.error = o.error;
    else e.result = o.result ?? null;
    lsSet(LS_QUEUE, entries);
    return { queueId, tool: e.tool, status: e.status,
      executedAt: e.executedAt };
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
    "backup_restore_snapshot", "ops_command_issue"]);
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
    const TWO_STAGE = new Set([
      "notes_delete_permanent",
      "rescue_try_normal_start", "rescue_arm_safe_mode",
      "backup_restore_snapshot", "ops_command_issue",
      "ops_command_revoke", "rescue_clear_caches",
      "rescue_open_readonly"]);
    const actionTokens = new Map();
    async function paramsHash(args) {
      const a = { ...(args || {}) };
      delete a.dryRun; delete a.actionToken;
      delete a._queue; delete a._queueId;
      delete a.idempotencyKey;
      return sha256Hex(enc.encode(canonical(a)));
    }
    async function twoStageGate(tool, args) {
      if (!TWO_STAGE.has(tool)) return null;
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
    function requireIdemKey(args) {
      if (!args.idempotencyKey
          || typeof args.idempotencyKey !== "string")
        throw err("invalid_params",
          "idempotencyKey required");
    }
    async function summary(m) {
      const s = { id: m.id, title: m.title || "",
        pinned: !!m.pinned, createdAt: m.createdAt,
        updatedAt: m.updatedAt,
        blockCount: (m.doc || []).length,
        snippet: plainText(m).slice(0, 120),
        tags: tagsOf(m), docHash: await docHashOf(m) };
      if (m.deletedAt) s.deletedAt = m.deletedAt;
      return s;
    }
    // 单件摘要超预算：截标题/摘要/标签并明示
    // truncated，不静默截断（一期契约）。
    function fitSummary(item) {
      if (jsonBytes(item) <= LIMITS.payloadBytes)
        return item;
      const out = { ...item, snippet: "", tags: [],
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
        if (!args.id)
          throw err("invalid_params", "id required");
        const format = args.format || "md";
        if (format !== "md" && format !== "html")
          throw err("invalid_params",
            "format must be md or html");
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        const content = format === "html"
          ? (html[m.id] ?? null) : (md[m.id] ?? null);
        if (content === null)
          throw err("tool_unavailable_on_web",
            "export " + format + " not in snapshot");
        const bytes = enc.encode(content).length;
        // 分块续读（一期契约）：带 offset/maxBytes
        // 逐块有界、总长不受 512KiB 单回上限；
        // metaOnly（导出线）时不回 content，
        // 分块参数忽略——本面 md/html 先行同形。
        const chunkArgs = args.metaOnly
          ? null : parseChunkArgs(args);
        if (chunkArgs) {
          const chunk = utf8Slice(content,
            chunkArgs.offset, chunkArgs.maxBytes);
          const out = { id: m.id, title: m.title || "",
            format, content: chunk.text, bytes,
            offset: chunkArgs.offset,
            returnedBytes: chunk.returnedBytes,
            docHash: await docHashOf(m),
            missingFiles: [] };
          if (chunk.nextOffset !== null)
            out.nextOffset = chunk.nextOffset;
          return out;
        }
        if (!args.metaOnly && bytes > LIMITS.exportBytes)
          throw err("export_too_large");
        const out = { id: m.id, title: m.title || "",
          format, bytes, docHash: await docHashOf(m),
          missingFiles: [] };
        if (!args.metaOnly) out.content = content;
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
        const entries = (snapshot.diag || [])
          .slice(-limit);
        const norm = diagEntries({})
          .filter((e) => e.level !== "trace");
        return { entries, droppedDiag: 0,
          anomalyCount: entries.filter((e) =>
            /warn|error/i.test(String(e.level || ""))).length,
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
        const doc = (args.blocks || []).map((b, i) => ({
          id: id + "-b" + i, type: b.type || "paragraph",
          children: b.text !== undefined
            ? [{ text: b.text }] : (b.children || []) }));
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
        const node = { id: b.id || m.id + "-b"
            + m.doc.length + "-"
            + Date.now().toString(36),
          type: b.type || "paragraph",
          children: b.text !== undefined
            ? [{ text: b.text }] : (b.children || []) };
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
        const matched = memos.filter((m) => !m.deletedAt
          && ((m.title || "").toLowerCase().includes(needle)
            || plainText(m).toLowerCase().includes(needle)));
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
        const textTypes = ["paragraph", "heading", "todo",
          "quote", "callout", "codeBlock"];
        const listTypes = ["bulleted-list", "numbered-list"];
        let touched = false;
        if (listTypes.includes(type)
            && Array.isArray(args.items)) {
          node = { ...node, children: args.items.map(
            (it) => {
              if (typeof it?.text !== "string")
                throw err("invalid_params",
                  "list item text required");
              const item = { type: "list-item",
                children: [{ text: it.text }] };
              if (typeof it.checked === "boolean")
                item.attrs = { checked: it.checked };
              return item;
            }) };
          touched = true;
        } else if (textTypes.includes(type)) {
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
            + " (text/checked/level/variant/lang/items)");
        m.doc[idx] = node;
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "update_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, index: idx });
      },
      async editor_set_block_type(args) {
        const { m, pre } = await guardedMemo(args);
        const creatable = ["paragraph", "heading", "todo",
          "quote", "callout", "codeBlock",
          "bulleted-list", "numbered-list", "divider"];
        if (!creatable.includes(args.type))
          throw err("invalid_params",
            "type must be one of "
            + [...creatable].sort().join(","));
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        const old = m.doc[idx];
        const oldType = old.type || "";
        const listTypes = ["bulleted-list", "numbered-list"];
        let node;
        if (args.type === "divider") {
          node = { id: old.id, type: "divider" };
        } else if (listTypes.includes(args.type)) {
          const items = listTypes.includes(oldType)
            ? (old.children || []).map(
                (c) => nodeText(c))
            : [nodeText(old)];
          node = { id: old.id, type: args.type,
            children: items.map((text) => ({
              type: "list-item",
              children: [{ text }] })) };
          if (args.type === "numbered-list")
            node.attrs = {};
        } else {
          const text = listTypes.includes(oldType)
            ? (old.children || [])
                .map((c) => nodeText(c)).join("\n")
            : nodeText(old);
          node = { id: old.id, type: args.type,
            children: [{ text }] };
          if (args.type === "heading")
            node.attrs = { level: Math.min(3, Math.max(1,
              args.level || 2)) };
          if (args.type === "todo")
            node.attrs = { checked: !!args.checked };
          if (args.type === "callout") {
            const v = String(args.variant || "note")
              .toLowerCase();
            node.calloutType = ["note", "warning", "tip",
              "important", "caution"].includes(v)
              ? v : "note";
          }
          if (args.type === "codeBlock" && args.lang)
            node.attrs = { lang: args.lang };
        }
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
          const userKey = lsRaw(
            "moment_weather_key_" + name)
            || lsRaw("weatherKey_" + name);
          if (settingsLedger.weatherCleared?.[name]) {
            weather[name] = {
              state: injected ? "set" : "empty",
              source: injected ? "bundle" : "none" };
          } else if (userKey) {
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
          toggles: { diagAutodel:
            settingsLedger.toggles?.diagAutodel
            ?? snap.toggles?.diagAutodel
            ?? lsRaw("moment_diag_autodel_v1") === "1" },
          weather,
          bridge: await handlers.bridge_status({}),
        };
      },
      async editor_get_state(args) {
        const seat = snapshot.editor || null;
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
        // owner 隔离（一期契约）：他人订阅不可
        // 删，回 removed:false 不泄存在性。
        const existed = !!sub
          && (sub.owner || "") === (manifest?.id || "");
        if (existed) delete store.subs[args.subscriptionId];
        lsSet(LS_EVENTS, store);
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
          if (!sub || (sub.owner || "")
              !== (manifest?.id || ""))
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
        if (args.key !== "diagAutodel")
          throw err("invalid_params",
            "toggle not in bridge registry: "
            + args.key + " (registry: diagAutodel)");
        if (idemOnce(args)) return { deduped: true };
        settingsLedger.toggles = {
          ...(settingsLedger.toggles || {}),
          diagAutodel: args.value };
        persistSettings();
        lsSetRaw("moment_diag_autodel_v1",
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
        if (seat.focusBlockId === args.blockId)
          return { memoId, focusBlockId: args.blockId,
            caretEnd };
        ops.push({ op: "editor_focus_block",
          id: memoId, blockId: args.blockId, caretEnd });
        if (typeof hooks.editorNav === "function") {
          await hooks.editorNav("focus",
            { memoId, blockId: args.blockId, caretEnd });
          return { memoId, focusBlockId: args.blockId,
            caretEnd };
        }
        throw err("nav_unavailable",
          "navigation channel not wired "
          + "(request recorded in ops)");
      },
      async editor_save_now(args) {
        const memoId = args.memoId;
        if (!memoId)
          throw err("invalid_params", "memoId required");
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
        // owner 隔离：插件只见自有条目；relay
        // 来源（配对身份）见全集。
        const own = hooks.source === "relay"
          ? null : (manifest?.id || "");
        const entries = loadQueue().filter(
          (e) => own === null || (e.owner || "") === own);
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
        const own = hooks.source === "relay"
          ? null : (manifest?.id || "");
        const e = loadQueue().find(
          (x) => x.queueId === args.queueId
            && (own === null || (x.owner || "") === own));
        if (!e)
          throw err("queue_not_found",
            "unknown queueId: " + args.queueId);
        return { queueId: e.queueId, tool: e.tool,
          status: e.status, enqueuedAt: e.enqueuedAt,
          expiresAt: e.expiresAt,
          ...(e.executedAt
            ? { executedAt: e.executedAt } : {}),
          ...(e.result !== undefined
            ? { result: e.result } : {}),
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
    // 本地离线队列读面：入队写面见模块级
    // enqueueQueue（dispatcher.enqueue/_queue）；
    // 过期 pending 读时转 expired 并落盘。
    function loadQueue() { return loadQueueEntries(); }
    return {
      ops, memos,
      async call(manifest, tool, args) {
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (!(manifest.tools || []).includes(tool))
          throw err("scope_denied", "undeclared " + tool);
        const layer = toolLayer(tool);
        if (layer !== "read" && grants[layer] !== true)
          throw err("scope_denied", layer + " not granted");
        if (!IMPLEMENTED.has(tool))
          throw err("tool_unavailable_on_web", tool);
        const a = args || {};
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
        // _queue 标记：显式入队不即时执行，回排队
        // 回执（TTL 取 _queue.ttlMs、钳制同 relay；
        // owner 绑 manifest.id，幂等在执行时认）。
        if (a._queue) {
          const ttlMs = a._queue
              && typeof a._queue === "object"
            ? a._queue.ttlMs : undefined;
          const out = enqueueQueue(tool, a, ttlMs,
            manifest.id || "");
          hooks.onCall && hooks.onCall(tool, layer);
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
        hooks.onCall && hooks.onCall(tool, layer);
        return out;
      },
      // 宿主入队写面：ttl 可为毫秒数或 {ttlMs}。
      enqueue(tool, args, ttl, owner) {
        const ttlMs = ttl && typeof ttl === "object"
          ? ttl.ttlMs : ttl;
        return enqueueQueue(tool, args || {}, ttlMs,
          owner || "");
      },
      completeQueue(queueId, outcome) {
        return completeQueue(queueId, outcome);
      },
      // moment.ui 四门：配额共用、manifest 逐项声
      // 明、grants.ui 授权、hooks.uiDrive 宿主执行
      // （无钩子 ui_unavailable 拒，不假成功）。
      async uiDrive(manifest, action, args) {
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (!["tap", "scroll", "input"].includes(action))
          throw err("invalid_params",
            "unknown ui action: " + action);
        if (!(manifest.uiDrive || []).includes(action))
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
        const r = await hooks.uiDrive(
          action, a, manifest);
        if (!r || typeof r !== "object" || r.ok === false)
          throw err("ui_unavailable",
            "uiDrive hook returned no success receipt");
        return r;
      },
      // moment.data 隔离区：命名空间认 manifest.id，
      // 配额/键数/单值上限如实拒。
      data(manifest, op, key, value) {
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

  // capabilities 单点（一期契约形状）：双端
  // 同键集，缺面回 false/null 不缺键；数值
  // 回实际生效上限。conformance 实跑本函数。
  function capabilitiesFor(manifest, grants) {
    const g = grants || {};
    return {
      apiVersion: REGISTRY.apiVersion,
      platform: "web",
      tools: effectiveTools(manifest, g),
      implementedTools: [...IMPLEMENTED].sort(),
      timeoutSeconds: LIMITS.timeoutMs / 1000,
      maxCalls: LIMITS.maxCalls,
      uiDrive: g.ui === true
        ? [...(manifest.uiDrive || [])] : [],
      limits: { scriptBytes: LIMITS.scriptBytes,
        resultBytes: LIMITS.resultBytes,
        exportBytes: LIMITS.exportBytes,
        payloadBytes: LIMITS.payloadBytes },
      features: { confirm: true, data: true,
        queue: true, events: true },
      events: { transport: "web-local", sealed: false,
        topics: [...EVENT_TOPICS],
        queueCap: EVENT_QUEUE_CAP },
      queue: { transport: "web-local", enqueue: true,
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
        return r?r.value:undefined;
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
          call(tool,args){return unwrap(syncRequest(
            {kind:"call",tool,args:args||{}}));},
          confirm(title,message){return unwrap(syncRequest(
            {kind:"confirm",title,message}));},
          log(message){syncRequest(
            {kind:"log",message:String(message)});},
          capabilities(){return d.capabilities;},
          ui:Object.freeze({
            tap(x,y){return unwrap(syncRequest(
              {kind:"ui",action:"tap",args:{x,y}}));},
            scroll(dx,dy){return unwrap(syncRequest(
              {kind:"ui",action:"scroll",
               args:{dx,dy}}));},
            input(text){return unwrap(syncRequest(
              {kind:"ui",action:"input",
               args:{text:String(text)}}));},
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
    if (typeof SharedArrayBuffer === "undefined"
        || !global.crossOriginIsolated)
      throw err("plugin_host_unavailable",
        "cross-origin isolation required");
    declarationCheck(pkg.manifest);
    const dispatcher = makeDispatcher(snapshot, grants, hooks);
    const sab = new SharedArrayBuffer(SAB_BYTES);
    const i32 = new Int32Array(sab); const u8 = new Uint8Array(sab);
    const worker = new Worker(URL.createObjectURL(
      new Blob([workerSource()], { type: "text/javascript" })));
    running = true;
    try {
      const done = new Promise((resolve, reject) => {
        const timer = setTimeout(() => {
          worker.terminate();
          reject(err("plugin_timeout"));
        }, LIMITS.timeoutMs);
        worker.onmessage = (e) => {
          clearTimeout(timer); resolve(e.data);
        };
        worker.onerror = (e) => {
          clearTimeout(timer);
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
            else if (req.kind === "confirm")
              value = await hooks.confirm(
                pkg.manifest, req.title, req.message);
            else if (req.kind === "log") {
              hooks.log(pkg.manifest, req.message);
              value = null;
            }
            resp = { value: value === undefined ? null : value };
          } catch (ex) {
            resp = { __error: { code: ex.code || "internal",
              message: String(ex.message || ex) } };
          }
          const bytes = enc.encode(JSON.stringify(resp));
          u8.set(bytes, 8);
          Atomics.store(i32, 1, bytes.length);
          Atomics.store(i32, 0, 2);
          Atomics.notify(i32, 0);
        }
      };
      const pumpDone = pump();
      worker.postMessage({ sab, body: pkg.body,
        manifest: pkg.manifest, grants,
        capabilities: capabilitiesFor(pkg.manifest, grants),
        effectiveTools: effectiveTools(pkg.manifest, grants) });
      const out = await done;
      pumping = false;
      await pumpDone.catch(() => {});
      if (!out.ok) throw err(out.code, out.message);
      if (enc.encode(JSON.stringify(out.result)).length
          > LIMITS.resultBytes)
        throw err("plugin_result_too_large");
      return { result: out.result, ops: dispatcher.ops,
        memos: dispatcher.memos };
    } finally {
      running = false;
      worker.terminate();
    }
  }

  global.MomentPluginHost = { REGISTRY, LIMITS, parsePackage,
    verifyPackage, declarationCheck, effectiveTools,
    makeDispatcher, runPlugin, sha256Hex, docHashOf,
    toolLayer, clearPluginData, capabilitiesFor,
    signaturePayload, utf8Slice,
    DATA_LIMITS: { quotaBytes: DATA_QUOTA_BYTES,
      maxKeys: DATA_MAX_KEYS,
      valueBytes: DATA_VALUE_BYTES },
    QUEUE_LIMITS: { pendingMax: QUEUE_PENDING_MAX,
      entriesMax: QUEUE_ENTRIES_MAX,
      ttlMinMs: QUEUE_TTL_MIN_MS,
      ttlMaxMs: QUEUE_TTL_MAX_MS,
      ttlDefaultMs: QUEUE_TTL_DEFAULT_MS } };
})(typeof window !== "undefined" ? window : globalThis);
