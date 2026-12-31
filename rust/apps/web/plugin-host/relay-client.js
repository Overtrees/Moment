// Moment Web 设备端 relay 客户端（feat/web-plugin-host）。
// Web 作设备端接既有 relay，与 iOS 桥同协议：
// 真源 docs/MCP-BRIDGE-UPGRADE.md + iOS
// MomentBridge{,Pairing,Crypto,Events,Tools,
// Protocol,Transport}.swift + bridge/relay/worker.js。
// relay 基址现行值 moment-bridge.overtrees.workers.dev
// （BridgeProto.relayHost），opts.relayBase 可覆盖
// （自建/测试中继），缺省不漂移。
//
// 注入面（导出面固定五件，注入经 opts）：
//   startPairing/connect(opts) 的 opts.dispatcher
//   = async (tool, args, ctx) => payload 对象；
//   或 {call(tool,args,ctx)}；或 {tool: fn} 表。
//   抛 {code,message,retryable}（Error 带 .code
//   亦可）回工具错误。未注入时回落
//   window.MomentRelayDispatcher；仍无则工具回
//   dispatcher_unavailable（不假成功）。
//   opts.eventSource(emit) 注册事件源（回注销
//   函数可选）；亦监听 window 的
//   "moment:relay-event" CustomEvent（detail =
//   {topic, ...载荷}）。opts.onState(state) 状态
//   变更回调。opts.label 配对标签（缺省
//   "Moment Web"）。
// 配对两段（同 iOS begin/confirm 分工）：
//   startPairing() 起 pending + 轮询（自动开启
//   扩展）；用户勾选 scopes 后调
//   confirmPairing(scopes) 走 pair/confirm，
//   clientKey 一次性存内存
//   （getState().oneTimeClientKey，不落盘；
//   dismissClientKey/revoke/新一轮配对清）。
//   二维码路与 App 内确认同 pending 会话：
//   pairingUrl 供扫码页确认，轮询收敛单点。
// 授权单源（与 iOS BridgeCoordinator 同义）：
//   relayScopes=配对上限（welcome/status 回带）、
//   desiredScopes=本地期望（updateScopes 原地
//   调整）、scopes=有效集（desired∩relay，未配
//   对恒空集——未配对不可跑只读插件/AI 工具）。
//   enabled 为扩展总开关（落盘、默认关）：关即
//   断连，工具分发 fail-closed。
(function (global) {
  "use strict";

  // ── 协议常量（与 iOS BridgeProto 逐字对齐）──
  const RELAY_BASE =
    "https://moment-bridge.overtrees.workers.dev";
  const PROTOCOL_VERSION = "2025-06-18";
  const MAX_FRAME_BYTES = 1 << 20;
  const E2E_VERSION = 1;
  // 清单 69 件与 iOS toolNames/host.js REGISTRY
  // 同序同名；Web 真实现 52 件，测试专用 13
  // 与 ui_drive 四件未实现如实回码。
  const TOOLS = ["bridge_status","app_state","diag_tail","diag_search","export_probe","export_fail_probe","notes_list","notes_search","notes_get","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_get","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","notes_delete_permanent","editor_delete_block","editor_move_block","editor_open","editor_get_state","editor_focus_block","editor_save_now","uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","backup_restore_snapshot","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","export_note","events_subscribe","events_unsubscribe","events_poll","diag_stream_snapshot","queue_list","queue_result","plugins_list","plugin_config_get","plugins_run","plugins_manage","notes_update_meta","backup_snapshots_list","ui_drive_tap","ui_drive_scroll","ui_drive_input","ui_drive_compose"];
  const TOOLSET = new Set(TOOLS);
  const WRITE_TOOLS = new Set(["settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","editor_delete_block","editor_move_block","editor_open","editor_focus_block","editor_save_now","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","notes_update_meta"]);
  const OPS_TOOLS = new Set(["ops_refresh","notes_delete_permanent","rescue_try_normal_start","rescue_arm_safe_mode","backup_restore_snapshot","ops_command_issue","ops_command_revoke","rescue_clear_caches","rescue_open_readonly","diag_stream_snapshot","plugins_run","plugins_manage","backup_snapshots_list"]);
  const UITEST_TOOLS = new Set(["uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure"]);
  const UI_TOOLS = new Set(["ui_drive_tap",
    "ui_drive_scroll","ui_drive_input",
    "ui_drive_compose"]);
  const TEST_TOOLS = new Set([...UITEST_TOOLS,
    "scenarios_list","scenarios_run","scenarios_get_result",
    "metrics_create_settle","metrics_drag_trace",
    "metrics_open_settle","metrics_input_latency",
    "export_probe","export_fail_probe"]);
  // 中继执行件误达设备回 unknown_tool（iOS 同口径）。
  const RELAY_TOOLS = new Set(["ops_get_sources",
    "events_poll","queue_list","queue_result"]);
  // 强制加密帧集（BridgeE2E.requiredTools 逐字）。
  const E2E_REQUIRED = new Set(["notes_create",
    "editor_insert_block","editor_update_block",
    "editor_set_block_type","notes_batch",
    "notes_update_meta",
    "events_subscribe","events_unsubscribe"]);
  const EVENT_TOPICS = new Set(["notes.changed",
    "editor.state","diag.stream"]);
  const EVENT_QUEUE_CAP = 200;
  const EVENT_MAX_SUBS = 8;
  const EVENT_TTL_MS = 7 * 24 * 3600 * 1000;
  const QUEUE_EXECUTED_CAP = 100;
  const PAIR_TTL_MS = 600000;
  const LS_META = "moment_relay_client_v1";
  const LS_KEYS = "moment_relay_client_keys_v1";
  const IDB_NAME = "moment-relay-client";
  const IDB_STORE = "keys";

  const enc = new TextEncoder();
  const dec = new TextDecoder();
  const subtle = global.crypto && global.crypto.subtle;

  function b64(bytes) {
    let s = "";
    const u = new Uint8Array(bytes);
    for (let i = 0; i < u.length; i += 8192)
      s += String.fromCharCode(...u.subarray(i, i + 8192));
    return btoa(s);
  }
  function unb64(s) {
    const bin = atob(s);
    const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++)
      out[i] = bin.charCodeAt(i);
    return out;
  }
  // 规范 JSON 键排序（BridgeCanonical 同口径）。
  function canonical(v) {
    if (v === null || typeof v !== "object")
      return JSON.stringify(v);
    if (Array.isArray(v))
      return "[" + v.map(canonical).join(",") + "]";
    return "{" + Object.keys(v).sort().map((k) =>
      JSON.stringify(k) + ":" + canonical(v[k]))
      .join(",") + "}";
  }
  async function sha256(bytes) {
    return new Uint8Array(
      await subtle.digest("SHA-256", bytes));
  }
  function toolError(code, message, retryable) {
    const e = new Error(message || code);
    e.code = code; e.retryable = !!retryable;
    return e;
  }
  function resultOk(payload) {
    return { content: [{ type: "text",
      text: JSON.stringify(payload) }], isError: false };
  }
  function resultError(e) {
    return { content: [{ type: "text", text:
      JSON.stringify({ code: e.code,
        message: e.message,
        retryable: !!e.retryable }) }], isError: true };
  }

  // ── 状态 ──
  const bootSessionId = global.crypto.randomUUID
    ? global.crypto.randomUUID()
    : "web-" + Date.now().toString(36);
  let relayBase = RELAY_BASE;
  let dispatcher = null;
  let onState = null;
  let eventSourceOff = null;
  let linkState = "off";
  let lastReason = "";
  let lastError = null;
  let pairStartFailed = false;
  let pairConfirmError = null;
  let pairConfirming = false;
  let oneTimeClientKey = null;
  // 最近调用留痕（上限 20，同 iOS recentCalls；
  // 只供高级记录面消费，主页不设动态行）。
  let recentCalls = [];
  let revokeOutcome = null; // pending|confirmed|unconfirmed
  let appSessionId = "";
  let queueStatus = null;
  let manifestHash = null;
  // 落盘账（meta）：配对/pending/scopes/resume/
  // 队列已执行集/事件订阅。私钥不在此（见密钥段）。
  let meta = { pairingId: null, pending: null,
    scopes: [], relayScopes: [], desiredScopes: null,
    enabled: false,
    resumeToken: null, resumeExpMs: 0,
    queueExecuted: [], subs: [], keyStorage: null,
    signPubB64: "", e2ePubB64: "", fingerprint: "" };
  const SCOPE_UNIVERSE = ["read", "write", "ops", "ui"];
  // 有效集单点：未配对恒空；desired 未设认上限
  // 全集；上限未回带（空）认 desired（如实呈现
  // scopes_none 由呈现层判 relayScopes 空）。
  function effectiveScopes() {
    if (!meta.pairingId) return [];
    const cap = meta.relayScopes || [];
    const desired = meta.desiredScopes;
    if (!desired) return [...cap];
    if (!cap.length) return [...desired];
    return desired.filter((s) => cap.includes(s));
  }
  function syncScopes() {
    meta.scopes = effectiveScopes();
  }
  let signPair = null; // {privateKey, publicKey}
  let e2ePair = null;
  let ws = null;
  let wsGen = 0;
  let wantConnected = false;
  let resumeInFlight = false;
  let heldChallengeNonce = null;
  let backoffAttempt = 0;
  let reconnectTimer = null;
  let heartbeatTimer = null;
  let pollTimer = null;
  let lastPongAt = 0;
  let probeTimer = null;
  // 事件离线队列（已封帧文本，每订阅一队，内存态
  // 与 iOS 同口径；订阅与 seq 落盘）。
  const eventQueue = new Map();
  const droppedLocal = new Map();
  let emitChain = Promise.resolve();

  function setState(state, reason) {
    linkState = state; lastReason = reason || "";
    if (onState) {
      try { onState(getState()); } catch (_) {}
    }
  }
  function saveMeta() {
    try {
      global.localStorage.setItem(LS_META,
        JSON.stringify(meta));
    } catch (_) { /* 私密模式等：内存账续行 */ }
  }
  function loadMeta() {
    try {
      const raw = global.localStorage.getItem(LS_META);
      if (raw) meta = { ...meta, ...JSON.parse(raw) };
    } catch (_) {}
    const now = Date.now();
    meta.subs = (meta.subs || []).filter((s) =>
      s && now - (s.createdAtMs || 0) < EVENT_TTL_MS);
    meta.queueExecuted = meta.queueExecuted || [];
    meta.scopes = meta.scopes || [];
    meta.relayScopes = meta.relayScopes || [];
    // 存量迁移：旧账只有 scopes（配对实授），
    // 上限与期望同认该集，不放大不缩小。
    if (meta.pairingId && !meta.relayScopes.length
        && meta.scopes.length) {
      meta.relayScopes = [...meta.scopes];
      if (!meta.desiredScopes)
        meta.desiredScopes = [...meta.scopes];
    }
    meta.enabled = meta.enabled === true;
    syncScopes();
  }

  // ── 密钥：IndexedDB 不可导出优先 ──
  // generateKey(extractable=false)：私钥不可导出、
  // CryptoKey 本体结构化克隆存 IndexedDB，JS 读
  // 不出私钥材料。IndexedDB 不可用/失败才回落
  // localStorage JWK（可导出，keyStorage 标注
  // "localstorage-extractable" 如实呈现）。
  function idbOpen() {
    return new Promise((resolve, reject) => {
      if (!global.indexedDB) {
        reject(new Error("no indexedDB")); return;
      }
      const req = global.indexedDB.open(IDB_NAME, 1);
      req.onupgradeneeded = () =>
        req.result.createObjectStore(IDB_STORE);
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }
  async function idbOp(mode, fn) {
    const db = await idbOpen();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(IDB_STORE, mode);
      const req = fn(tx.objectStore(IDB_STORE));
      tx.oncomplete = () => { db.close(); resolve(req && req.result); };
      tx.onerror = () => { db.close(); reject(tx.error); };
    });
  }
  const idbGet = (k) => idbOp("readonly", (s) => s.get(k));
  const idbPut = (k, v) => idbOp("readwrite", (s) => s.put(v, k));
  const idbDel = (k) => idbOp("readwrite", (s) => s.delete(k));

  async function genPair(kind, extractable) {
    if (kind === "sign")
      return subtle.generateKey(
        { name: "ECDSA", namedCurve: "P-256" },
        extractable, ["sign", "verify"]);
    return subtle.generateKey(
      { name: "ECDH", namedCurve: "P-256" },
      extractable, ["deriveBits"]);
  }
  async function pubB64(pair) {
    return b64(await subtle.exportKey("raw", pair.publicKey));
  }
  // 指纹 = sha256(公钥 X9.63) 前 16 hex 大写四位
  // 分组（BridgeIdentity.fingerprint 逐字）。
  async function fingerprintOf(pubRawB64) {
    const h = await sha256(unb64(pubRawB64));
    const head = [...h].map((x) =>
      x.toString(16).padStart(2, "0")).join("")
      .toUpperCase().slice(0, 16);
    return head.replace(/(.{4})(?=.)/g, "$1 ");
  }
  async function refreshPubMeta() {
    meta.signPubB64 = await pubB64(signPair);
    meta.e2ePubB64 = await pubB64(e2ePair);
    meta.fingerprint =
      await fingerprintOf(meta.signPubB64);
    saveMeta();
  }
  async function loadKeysFromLs() {
    try {
      const raw = global.localStorage.getItem(LS_KEYS);
      if (!raw) return false;
      const j = JSON.parse(raw);
      const imp = (jwk, alg, usages) =>
        subtle.importKey("jwk", jwk, alg, true, usages);
      signPair = {
        privateKey: await imp(j.signPriv,
          { name: "ECDSA", namedCurve: "P-256" }, ["sign"]),
        publicKey: await imp(j.signPub,
          { name: "ECDSA", namedCurve: "P-256" }, ["verify"]),
      };
      e2ePair = {
        privateKey: await imp(j.e2ePriv,
          { name: "ECDH", namedCurve: "P-256" },
          ["deriveBits"]),
        publicKey: await imp(j.e2ePub,
          { name: "ECDH", namedCurve: "P-256" }, []),
      };
      meta.keyStorage = "localstorage-extractable";
      return true;
    } catch (_) { return false; }
  }
  async function ensureKeys() {
    if (signPair && e2ePair) return;
    // 1) IndexedDB 既有不可导出密钥。
    try {
      const [s, e] = await Promise.all(
        [idbGet("signPair"), idbGet("e2ePair")]);
      if (s && e && s.privateKey && e.privateKey) {
        signPair = s; e2ePair = e;
        meta.keyStorage = "indexeddb-nonextractable";
        await refreshPubMeta();
        return;
      }
    } catch (_) { /* 落回落链 */ }
    // 2) localStorage 既有回落密钥（身份稳定优先，
    //    不因 IndexedDB 恢复而换身份孤儿化配对）。
    if (await loadKeysFromLs()) {
      await refreshPubMeta();
      return;
    }
    // 3) 新铸：IndexedDB 不可导出优先。
    try {
      signPair = await genPair("sign", false);
      e2ePair = await genPair("e2e", false);
      await idbPut("signPair", signPair);
      await idbPut("e2ePair", e2ePair);
      meta.keyStorage = "indexeddb-nonextractable";
    } catch (_) {
      signPair = await genPair("sign", true);
      e2ePair = await genPair("e2e", true);
      const exp = (k) => subtle.exportKey("jwk", k);
      try {
        global.localStorage.setItem(LS_KEYS,
          JSON.stringify({
            signPriv: await exp(signPair.privateKey),
            signPub: await exp(signPair.publicKey),
            e2ePriv: await exp(e2ePair.privateKey),
            e2ePub: await exp(e2ePair.publicKey),
          }));
      } catch (_) { /* 内存密钥续行，标注仍回落 */ }
      meta.keyStorage = "localstorage-extractable";
    }
    await refreshPubMeta();
  }
  async function deleteKeys() {
    signPair = null; e2ePair = null;
    try { await idbDel("signPair"); } catch (_) {}
    try { await idbDel("e2ePair"); } catch (_) {}
    try { global.localStorage.removeItem(LS_KEYS); }
    catch (_) {}
    meta.keyStorage = null;
    meta.signPubB64 = ""; meta.e2ePubB64 = "";
    meta.fingerprint = "";
  }
  // ECDSA P-256/SHA-256 签名：WebCrypto 回 raw
  // r||s 64B；中继 derToRaw 对 64B 直通、DER 转
  // raw（worker.js），双形皆可验。
  async function signBytes(bytes) {
    await ensureKeys();
    return new Uint8Array(await subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      signPair.privateKey, bytes));
  }

  // ── HTTP 小工具（配对面，10s 超时同 iOS）──
  async function httpJSON(method, path, body, headers) {
    const ctrl = new AbortController();
    const t = setTimeout(() => ctrl.abort(), 10000);
    try {
      const resp = await fetch(relayBase + path, {
        method, signal: ctrl.signal,
        headers: { ...(body
          ? { "Content-Type": "application/json" } : {}),
          ...(headers || {}) },
        body: body ? JSON.stringify(body) : undefined,
      });
      let obj = null;
      try { obj = await resp.json(); } catch (_) {}
      return { status: resp.status, obj };
    } catch (_) {
      return { status: 0, obj: null };
    } finally { clearTimeout(t); }
  }

  // ── 配对 ──
  function pairingURL() {
    if (!meta.pending) return null;
    return relayBase + "/pair?pid=" +
      encodeURIComponent(meta.pending.id) + "&fp=" +
      encodeURIComponent(meta.fingerprint);
  }
  function dropPending() {
    if (pollTimer) clearInterval(pollTimer);
    pollTimer = null;
    meta.pending = null;
    saveMeta();
  }
  function finishPairing(granted) {
    const pid = meta.pending && meta.pending.id;
    dropPending();
    revokeOutcome = null;
    pairStartFailed = false;
    meta.pairingId = pid;
    // status 缺 scopes 不虚构 read（fail-closed，
    // welcome 以中继实授覆盖）——iOS 同口径。
    meta.relayScopes = Array.isArray(granted)
      ? granted.filter((s) => SCOPE_UNIVERSE.includes(s))
      : [];
    meta.desiredScopes = [...meta.relayScopes];
    syncScopes();
    saveMeta();
    if (meta.enabled) connectNow("paired");
    else setState("off", "paired");
  }
  async function queryPairingStatus() {
    const p = meta.pending;
    if (!p) return;
    const { status, obj } = await httpJSON("GET",
      "/pair/status?pid=" + encodeURIComponent(p.id));
    if (!meta.pending || meta.pending.id !== p.id)
      return; // 会话已清除/替换弃答
    if (status !== 200 || !obj || !obj.state) {
      if (status === 404) {
        dropPending();
        setState("unpaired", "pair_unknown");
      } else if (Date.now() > p.expiresAtMs) {
        // 无答复且本地过期：只停轮询、落盘保留待
        // 下次校准（不凭本地时钟判死，iOS 同口径）。
        if (pollTimer) clearInterval(pollTimer);
        pollTimer = null;
        setState("unpaired", "expired");
      }
      return;
    }
    if (obj.state === "paired") {
      finishPairing(obj.scopes);
    } else if (["expired", "revoked", "unknown"]
        .includes(obj.state)) {
      dropPending();
      setState("unpaired", "pair_" + obj.state);
    } // pending：继续轮询
  }
  function startPairingPoll() {
    if (pollTimer) clearInterval(pollTimer);
    pollTimer = setInterval(queryPairingStatus, 2500);
  }
  async function confirmPairing(selected) {
    const p = meta.pending;
    if (!p || pairConfirming) return getState();
    const granted = ["read"];
    for (const s of ["write", "ops", "ui"])
      if ((selected || []).includes(s)) granted.push(s);
    pairConfirming = true;
    pairConfirmError = null;
    if (onState) { try { onState(getState()); } catch (_) {} }
    try {
      const { status, obj } = await httpJSON("POST",
        "/pair/confirm", { pairingId: p.id,
          fingerprint: meta.fingerprint, scopes: granted });
      if (!meta.pending || meta.pending.id !== p.id)
        return getState();
      if (status === 200 && obj && obj.clientKey) {
        oneTimeClientKey = obj.clientKey; // 仅内存
        await queryPairingStatus(); // 收敛单点同轮询
        return getState();
      }
      const code = (obj && obj.error) || ("http_" + status);
      if (code === "expired") {
        dropPending();
        setState("unpaired", "pair_expired");
      } else if (code === "already_paired") {
        await queryPairingStatus();
      } else {
        pairConfirmError = code;
        setState("pairing", "pair_confirm_failed");
      }
      return getState();
    } finally {
      pairConfirming = false;
      if (onState) { try { onState(getState()); } catch (_) {} }
    }
  }
  function cancelPairing() {
    dropPending();
    pairConfirmError = null;
    pairStartFailed = false;
    setState(meta.enabled ? "unpaired" : "off",
      "pair_cancel");
    return getState();
  }
  function dismissClientKey() {
    oneTimeClientKey = null;
    if (onState) { try { onState(getState()); } catch (_) {} }
    return getState();
  }
  // 原地补授/收回（同 iOS updateScopes）：只动
  // 本地期望集，有效集认配对上限交集，不换密钥。
  function updateScopes(desired) {
    const sel = ["read"];
    for (const s of ["write", "ops", "ui"])
      if ((desired || []).includes(s)) sel.push(s);
    meta.desiredScopes = sel;
    syncScopes();
    saveMeta();
    if (onState) { try { onState(getState()); } catch (_) {} }
    return getState();
  }
  function applyOpts(opts) {
    if (!opts) return;
    if (opts.dispatcher) dispatcher = opts.dispatcher;
    if (opts.onState) onState = opts.onState;
    if (opts.relayBase)
      relayBase = String(opts.relayBase).replace(/\/$/, "");
    if (opts.eventSource && !eventSourceOff) {
      const off = opts.eventSource((ev) => emitEvent(ev));
      if (typeof off === "function") eventSourceOff = off;
    }
  }
  async function startPairing(opts) {
    applyOpts(opts);
    await ready;
    revokeOutcome = null;
    pairConfirmError = null;
    pairStartFailed = false;
    oneTimeClientKey = null;
    // 开始配对自动开启扩展（同 iOS beginPairing
    // 内 setEnabled(true)）。
    if (!meta.enabled) { meta.enabled = true; saveMeta(); }
    if (meta.pairingId) { // 已配对不冲掉旧 pid
      connectNow("begin_guard");
      return getState();
    }
    await ensureKeys();
    if (meta.pending) { // 复用同一 pid 续轮询/确认
      setState("pairing", "begin_resume");
      startPairingPoll();
      if (opts && (opts.confirmScopes || opts.confirm))
        await confirmPairing(opts.confirmScopes || []);
      else await queryPairingStatus();
      return getState();
    }
    const pid = global.crypto.randomUUID();
    meta.pending = { id: pid,
      expiresAtMs: Date.now() + PAIR_TTL_MS };
    saveMeta();
    setState("pairing", "begin");
    const { status } = await httpJSON("POST",
      "/pair/start", {
        pairingId: pid,
        pubKeyB64: meta.signPubB64,
        fingerprint: meta.fingerprint,
        label: (opts && opts.label) || "Moment Web",
        scopes: ["read"],
        e2ePubKeyB64: meta.e2ePubB64,
      });
    if (status !== 200) {
      dropPending();
      pairStartFailed = true;
      lastError = "pair_start_failed http=" + status;
      setState("unpaired", "pair_start_failed");
      return getState();
    }
    startPairingPoll();
    if (opts && (opts.confirmScopes || opts.confirm))
      await confirmPairing(opts.confirmScopes || []);
    return getState();
  }

  // ── WSS 连接 ──
  function sendFrame(obj) {
    if (!ws || ws.readyState !== WebSocket.OPEN)
      return false;
    const text = typeof obj === "string"
      ? obj : JSON.stringify(obj);
    if (enc.encode(text).length > MAX_FRAME_BYTES)
      return false;
    try { ws.send(text); return true; }
    catch (_) { return false; }
  }
  function connectNow(reason) {
    if (!meta.enabled) {
      setState("off", reason);
      return;
    }
    if (!meta.pairingId) {
      setState("unpaired", reason);
      return;
    }
    wantConnected = true;
    if (reconnectTimer) clearTimeout(reconnectTimer);
    reconnectTimer = null;
    if (reason !== "backoff") backoffAttempt = 0;
    const gen = ++wsGen;
    if (ws) { try { ws.close(); } catch (_) {} }
    resumeInFlight = false;
    heldChallengeNonce = null;
    setState("connecting", reason);
    const url = relayBase.replace(/^http/, "ws") +
      "/app/connect?pid=" +
      encodeURIComponent(meta.pairingId);
    const sock = new WebSocket(url);
    ws = sock;
    sock.onopen = () => {
      if (gen !== wsGen) return;
      // resume 首帧呈递：令牌未过期才发，challenge
      // 其间持留（中继有序裁决，iOS R1 同口径）。
      if (meta.resumeToken &&
          meta.resumeExpMs > Date.now()) {
        if (sendFrame({ "moment.control": "resume",
            token: meta.resumeToken }))
          resumeInFlight = true;
      }
    };
    sock.onmessage = (ev) => {
      if (gen !== wsGen) return;
      if (typeof ev.data !== "string") return;
      if (enc.encode(ev.data).length > MAX_FRAME_BYTES)
        return;
      let obj;
      try { obj = JSON.parse(ev.data); } catch (_) { return; }
      handleFrame(obj);
    };
    sock.onclose = () => {
      if (gen !== wsGen) return;
      handleSocketDown("close");
    };
    sock.onerror = () => {
      if (gen !== wsGen) return;
      try { sock.close(); } catch (_) {}
    };
  }
  function handleSocketDown(reason) {
    stopHeartbeat();
    if (probeTimer) clearTimeout(probeTimer);
    probeTimer = null;
    appSessionId = "";
    if (!wantConnected || !meta.pairingId
        || !meta.enabled) {
      setState(meta.enabled && meta.pairingId
        ? "unpaired" : meta.enabled ? "unpaired" : "off",
        reason);
      return;
    }
    backoffAttempt += 1;
    setState("backoff", reason);
    const base = Math.min(30,
      Math.pow(2, backoffAttempt - 1));
    const delay = (base + Math.random()) * 1000;
    reconnectTimer = setTimeout(
      () => connectNow("backoff"), delay);
  }
  function forceReconnect(reason) {
    const gen = ++wsGen; // 旧代回调全失效
    if (ws) { try { ws.close(); } catch (_) {} }
    ws = null;
    void gen;
    handleSocketDown(reason);
  }
  function startHeartbeat() {
    stopHeartbeat();
    lastPongAt = Date.now();
    heartbeatTimer = setInterval(() => {
      if (Date.now() - lastPongAt > 50000) {
        forceReconnect("heartbeat_timeout");
        return;
      }
      sendFrame({ "moment.control": "ping" });
    }, 20000);
  }
  function stopHeartbeat() {
    if (heartbeatTimer) clearInterval(heartbeatTimer);
    heartbeatTimer = null;
  }
  async function answerChallenge(nonce) {
    try {
      const sig = await signBytes(unb64(nonce));
      sendFrame({ "moment.control": "challenge_response",
        signature: b64(sig) });
    } catch (_) {
      lastError = "sign_failed where=challenge";
    }
  }
  function handleControl(control, obj) {
    switch (control) {
      case "challenge":
        if (resumeInFlight) {
          heldChallengeNonce = obj.nonce || null;
          return;
        }
        if (obj.nonce) answerChallenge(obj.nonce);
        break;
      case "resume_rejected":
        resumeInFlight = false;
        if (heldChallengeNonce) {
          const n = heldChallengeNonce;
          heldChallengeNonce = null;
          answerChallenge(n);
        }
        break;
      case "welcome": {
        resumeInFlight = false;
        heldChallengeNonce = null;
        appSessionId = obj.appSessionId || "";
        if (obj.resumeToken) {
          meta.resumeToken = obj.resumeToken;
          if (typeof obj.resumeExpMs === "number")
            meta.resumeExpMs = obj.resumeExpMs;
        }
        if (Array.isArray(obj.scopes)) {
          // welcome 回带为配对上限；有效集 =
          // 本地期望 ∩ 上限（同 iOS welcome）。
          meta.relayScopes = obj.scopes.filter(
            (s) => SCOPE_UNIVERSE.includes(s));
          if (!meta.desiredScopes
              || !meta.desiredScopes.length)
            meta.desiredScopes = [...meta.relayScopes];
          syncScopes();
        }
        saveMeta();
        backoffAttempt = 0;
        setState("connected", "welcome");
        flushEvents();
        startHeartbeat();
        break;
      }
      case "queue_status":
        // atMs 为到达时刻（同 iOS queueStatusAt），
        // 供主页后台任务行时序单选；中继排空后
        // 才推此帧，到达即队列活动完成时刻。
        queueStatus = {
          pending: obj.pending | 0, done: obj.done | 0,
          failed: obj.failed | 0, expired: obj.expired | 0,
          dead: obj.dead | 0,
          atMs: Date.now(),
        };
        if (onState) { try { onState(getState()); }
          catch (_) {} }
        break;
      case "pong":
        lastPongAt = Date.now();
        if (probeTimer) { clearTimeout(probeTimer);
          probeTimer = null; }
        break;
      case "revoke-notice":
        // 中继吊销：清配对账与订阅（密钥保留同
        // iOS，本机 revoke 才删密钥）。
        clearPairingLedger();
        stopHeartbeat();
        wantConnected = false;
        wsGen += 1;
        if (ws) { try { ws.close(); } catch (_) {} }
        ws = null;
        setState("revoked", "relay");
        break;
      default: break;
    }
  }
  function handleFrame(obj) {
    const control = obj["moment.control"];
    if (control) { handleControl(control, obj); return; }
    if (!obj.method) return; // 响应/通知帧不消费
    const id = obj.id !== undefined ? obj.id : null;
    if (obj.method === "tools/call") {
      const params = obj.params || {};
      dispatchTool(params.name || "",
        params.arguments || {})
        .then((result) => sendFrame(
          { jsonrpc: "2.0", id, result }))
        .catch(() => sendFrame({ jsonrpc: "2.0", id,
          result: resultError(toolError(
            "internal_error", "dispatch failed")) }));
    } else if (obj.id !== undefined) {
      sendFrame({ jsonrpc: "2.0", id, error: {
        code: -32601,
        message: "method not found: " + obj.method,
        data: { code: "unknown_tool" } } });
    }
  }

  // ── E2E 加密帧（BridgeE2E 逐字参数）──
  // ECDH P-256 → HKDF-SHA256（salt=sha256(pairingId)，
  // info="moment-bridge-e2e-v1"）→ AES-256-GCM，
  // AAD="moment-e2e-v1|<tool>|<pairingId>"；ct =
  // 密文‖16B tag（WebCrypto 输出即此形）。
  async function deriveE2EKey(epkRaw, pairingId) {
    await ensureKeys();
    const epk = await subtle.importKey("raw", epkRaw,
      { name: "ECDH", namedCurve: "P-256" }, false, []);
    const shared = await subtle.deriveBits(
      { name: "ECDH", public: epk },
      e2ePair.privateKey, 256);
    const hkdfKey = await subtle.importKey(
      "raw", shared, "HKDF", false, ["deriveKey"]);
    return subtle.deriveKey({
      name: "HKDF", hash: "SHA-256",
      salt: await sha256(enc.encode(pairingId)),
      info: enc.encode("moment-bridge-e2e-v1"),
    }, hkdfKey, { name: "AES-GCM", length: 256 },
    false, ["encrypt", "decrypt"]);
  }
  const e2eAad = (tool, pairingId) =>
    enc.encode("moment-e2e-v1|" + tool + "|" + pairingId);
  // 解帧：无 _e2e 回 null 由调用方按 requiredTools
  // 裁定；帧坏/篡改抛 e2e_decrypt_failed 不回退。
  async function e2eOpen(args, tool, pairingId) {
    const frame = args && args._e2e;
    if (!frame || typeof frame !== "object") return null;
    const bad = () => toolError("e2e_decrypt_failed",
      "encrypted frame rejected " +
      "(bad version/key/nonce/ciphertext)");
    try {
      if (frame.v !== E2E_VERSION) throw bad();
      const epk = unb64(frame.epk);
      const nonce = unb64(frame.nonce);
      const ct = unb64(frame.ct);
      if (nonce.length !== 12 || ct.length <= 16)
        throw bad();
      const key = await deriveE2EKey(epk, pairingId);
      const plain = await subtle.decrypt({
        name: "AES-GCM", iv: nonce,
        additionalData: e2eAad(tool, pairingId),
      }, key, ct);
      const obj = JSON.parse(dec.decode(plain));
      if (!obj || typeof obj !== "object" ||
          Array.isArray(obj)) throw bad();
      return { args: obj, key };
    } catch (e) {
      throw e && e.code ? e : bad();
    }
  }
  async function e2eSeal(payload, key, tool, pairingId) {
    const nonce = global.crypto.getRandomValues(
      new Uint8Array(12));
    const ct = await subtle.encrypt({
      name: "AES-GCM", iv: nonce,
      additionalData: e2eAad(tool, pairingId),
    }, key, enc.encode(canonical(payload)));
    return { _e2e: { v: E2E_VERSION, nonce: b64(nonce),
      ct: b64(ct) } };
  }

  // ── 事件订阅与封帧入环（BridgeEventHub 同口径）──
  function saveSubs() { saveMeta(); }
  async function subscribeEvents(args) {
    const topics = new Set((args.topics || [])
      .filter((t) => typeof t === "string"));
    if (!topics.size ||
        [...topics].some((t) => !EVENT_TOPICS.has(t)))
      throw toolError("invalid_params",
        "topics must be a non-empty subset of " +
        "notes.changed/editor.state/diag.stream");
    if (topics.has("diag.stream") &&
        !meta.scopes.includes("ops"))
      throw toolError("scope_denied",
        "diag.stream requires ops scope");
    const pubB64 = args.clientPubKeyB64;
    try {
      if (typeof pubB64 !== "string" ||
          unb64(pubB64).length !== 65) throw 0;
      await subtle.importKey("raw", unb64(pubB64),
        { name: "ECDH", namedCurve: "P-256" }, false, []);
    } catch (_) {
      throw toolError("invalid_params",
        "clientPubKeyB64 must be a P-256 X9.63 public key");
    }
    const sameTopics = (s) =>
      s.topics.length === topics.size &&
      s.topics.every((t) => topics.has(t));
    const existing = meta.subs.find((s) =>
      s.clientPubKeyB64 === pubB64 && sameTopics(s));
    if (existing) return subPayload(existing);
    if (meta.subs.length >= EVENT_MAX_SUBS)
      throw toolError("subscription_limit",
        "too many event subscriptions (max " +
        EVENT_MAX_SUBS + ")");
    const sub = { id: global.crypto.randomUUID(),
      topics: [...topics], clientPubKeyB64: pubB64,
      seq: 0, createdAtMs: Date.now() };
    meta.subs.push(sub);
    saveSubs();
    return subPayload(sub);
  }
  function subPayload(sub) {
    return { subscriptionId: sub.id,
      topics: [...sub.topics].sort(), nextSeq: sub.seq,
      epoch: bootSessionId, pollTool: "events_poll",
      queueCap: EVENT_QUEUE_CAP };
  }
  function unsubscribeEvents(args) {
    const id = args.subscriptionId;
    if (!id || typeof id !== "string")
      throw toolError("invalid_params",
        "subscriptionId required");
    const before = meta.subs.length;
    meta.subs = meta.subs.filter((s) => s.id !== id);
    const existed = meta.subs.length !== before;
    eventQueue.delete(id);
    droppedLocal.delete(id);
    saveSubs();
    if (existed)
      sendFrame({ "moment.control": "event_purge",
        subscriptionId: id });
    return { subscriptionId: id, removed: existed };
  }
  // 事件封帧：临时 ECDH 客户端公钥，info=
  // "moment-bridge-event-v1"，AAD="moment-event-v1|
  // <subscriptionId>|<pairingId>"，salt 同 E2E。
  async function sealEvent(payload, sub, pairingId) {
    const pub = await subtle.importKey("raw",
      unb64(sub.clientPubKeyB64),
      { name: "ECDH", namedCurve: "P-256" }, false, []);
    const eph = await subtle.generateKey(
      { name: "ECDH", namedCurve: "P-256" },
      true, ["deriveBits"]);
    const shared = await subtle.deriveBits(
      { name: "ECDH", public: pub }, eph.privateKey, 256);
    const hkdfKey = await subtle.importKey(
      "raw", shared, "HKDF", false, ["deriveKey"]);
    const key = await subtle.deriveKey({
      name: "HKDF", hash: "SHA-256",
      salt: await sha256(enc.encode(pairingId)),
      info: enc.encode("moment-bridge-event-v1"),
    }, hkdfKey, { name: "AES-GCM", length: 256 },
    false, ["encrypt"]);
    const nonce = global.crypto.getRandomValues(
      new Uint8Array(12));
    const ct = await subtle.encrypt({
      name: "AES-GCM", iv: nonce,
      additionalData: enc.encode(
        "moment-event-v1|" + sub.id + "|" + pairingId),
    }, key, enc.encode(canonical(payload)));
    return { v: 1,
      epk: b64(await subtle.exportKey("raw", eph.publicKey)),
      nonce: b64(nonce), ct: b64(ct) };
  }
  function emitEvent(event) {
    // 串行链保 seq 序（封帧异步不乱序入环）。
    emitChain = emitChain.then(async () => {
      if (!meta.pairingId || !event ||
          !EVENT_TOPICS.has(event.topic)) return;
      for (const sub of meta.subs) {
        if (!sub.topics.includes(event.topic)) continue;
        sub.seq += 1;
        const payload = { ...event, seq: sub.seq,
          ts: Date.now(), epoch: bootSessionId };
        if ((droppedLocal.get(sub.id) || 0) > 0) {
          payload.droppedBefore = droppedLocal.get(sub.id);
          droppedLocal.set(sub.id, 0);
        }
        let sealed;
        try {
          sealed = await sealEvent(payload, sub,
            meta.pairingId);
        } catch (_) { continue; }
        const text = JSON.stringify({
          "moment.control": "event",
          subscriptionId: sub.id, seq: sub.seq, sealed });
        const q = eventQueue.get(sub.id) || [];
        q.push(text);
        while (q.length > EVENT_QUEUE_CAP) {
          q.shift();
          droppedLocal.set(sub.id,
            (droppedLocal.get(sub.id) || 0) + 1);
        }
        eventQueue.set(sub.id, q);
      }
      saveSubs();
      flushEvents();
    }).catch(() => {});
    return emitChain;
  }
  function flushEvents() {
    if (linkState !== "connected") return;
    for (const [subId, frames] of eventQueue) {
      let sent = 0;
      for (const text of frames) {
        if (sendFrame(text)) sent += 1; else break;
      }
      eventQueue.set(subId, frames.slice(sent));
    }
  }

  // ── tools/call 分发（iOS 分发器门序对齐）──
  async function manifestHashOf() {
    if (manifestHash) return manifestHash;
    const joined = [...TOOLS].sort().join(",");
    const h = await sha256(enc.encode(
      PROTOCOL_VERSION + "|" + joined));
    manifestHash = [...h].map((x) =>
      x.toString(16).padStart(2, "0")).join("");
    return manifestHash;
  }
  function markQueueExecuted(id) {
    if (meta.queueExecuted.includes(id)) return;
    meta.queueExecuted.push(id);
    while (meta.queueExecuted.length > QUEUE_EXECUTED_CAP)
      meta.queueExecuted.shift();
    saveMeta();
  }
  async function callDispatcher(name, args, ctx) {
    const d = dispatcher || global.MomentRelayDispatcher;
    if (name === "events_subscribe")
      return subscribeEvents(args);
    if (name === "events_unsubscribe")
      return unsubscribeEvents(args);
    if (!d)
      throw toolError("dispatcher_unavailable",
        "no dispatcher injected for " + name, true);
    let out;
    if (typeof d === "function") out = await d(name, args, ctx);
    else if (typeof d.call === "function")
      out = await d.call(name, args, ctx);
    else if (typeof d[name] === "function")
      out = await d[name](args, ctx);
    else throw toolError("dispatcher_unavailable",
      "dispatcher has no handler for " + name, true);
    if (name === "bridge_status" && out &&
        typeof out === "object" && !Array.isArray(out)) {
      // 加密帧协商面由 relay 客户端单点补齐
      // （dispatcher 的本地形态值不冒充 relay 面）。
      await ensureKeys();
      out = { ...out,
        enabled: meta.enabled, linkState,
        paired: !!meta.pairingId, scopes: [...meta.scopes],
        protocolVersion: PROTOCOL_VERSION,
        manifestHash: await manifestHashOf(),
        appSessionId, bootSessionId,
        dispatcherForm: "full", opsDisabled: false,
        relayHost: relayBase.replace(/^https?:\/\//, ""),
        fingerprint: meta.fingerprint,
        e2eVersion: E2E_VERSION,
        e2ePubKeyB64: meta.e2ePubB64 };
    }
    return out;
  }
  async function dispatchTool(name, rawArgs) {
    const args0 = (rawArgs && typeof rawArgs === "object")
      ? { ...rawArgs } : {};
    // 档3 队列去重先行：剥 _queueId 查已执行集，
    // 重下发回 deduped 不重复执行（明文，iOS 同序）。
    const queueId = typeof args0._queueId === "string"
      ? args0._queueId : null;
    delete args0._queueId;
    // _probe 只认插件本地调用（自检不入记录），
    // relay AI 路剥离不生效、防藏记录（同 iOS）。
    delete args0._probe;
    if (queueId && meta.queueExecuted.includes(queueId))
      return resultOk({ queued: true, deduped: true,
        queueId });
    const pairingId = meta.pairingId || "";
    let e2eKey = null;
    const t0 = Date.now();
    const record = (code) => {
      recentCalls.unshift({ tool: name, code,
        ms: Date.now() - t0, atMs: Date.now(),
        source: "ai" });
      if (recentCalls.length > 20)
        recentCalls.length = 20;
    };
    const done = (result, code) => {
      record(code || (result && result.isError
        ? "error" : "ok"));
      if (queueId) markQueueExecuted(queueId);
      return result;
    };
    const fail = async (e) => {
      if (e2eKey) {
        try {
          const sealed = await e2eSeal(
            { code: e.code, message: e.message,
              retryable: !!e.retryable },
            e2eKey, name, pairingId);
          const r = resultOk(sealed);
          r.isError = true;
          return done(r, e.code);
        } catch (_) { /* 落明文错误码 */ }
      }
      return done(resultError(e), e.code);
    };
    try {
      if (!TOOLSET.has(name))
        return fail(toolError("unknown_tool",
          "tool not in manifest: " + name));
      if (RELAY_TOOLS.has(name))
        return fail(toolError("unknown_tool",
          name + " is relay-executed"));
      if (TEST_TOOLS.has(name))
        return fail(toolError("bridge_tests_disabled",
          "bridge test tools are not compiled " +
          "into this build"));
      // 总开关门 + 查看层 read 门（同 iOS 分发器
      // 能力门序）：未开启/未配对/有效集无 read
      // 一律明确回码，不静默放行只读工具。
      if (!meta.enabled)
        return fail(toolError("bridge_disabled",
          "Moment extensions are turned off"));
      if (!WRITE_TOOLS.has(name)
          && !OPS_TOOLS.has(name)
          && !UI_TOOLS.has(name)
          && !meta.scopes.includes("read"))
        return fail(toolError("scope_denied",
          name + " requires read scope"));
      if (WRITE_TOOLS.has(name) &&
          !meta.scopes.includes("write"))
        return fail(toolError("scope_denied",
          name + " requires write scope"));
      if ((OPS_TOOLS.has(name) || UITEST_TOOLS.has(name)) &&
          !meta.scopes.includes("ops"))
        return fail(toolError("scope_denied",
          name + " requires ops scope"));
      if (UI_TOOLS.has(name) &&
          !meta.scopes.includes("ui"))
        return fail(toolError("scope_denied",
          name + " requires ui scope"));
      // E2E 解帧在 scope 门后：带帧解真参数，
      // requiredTools 明文一律 e2e_required。
      let args = args0;
      const opened = await e2eOpen(args0, name, pairingId);
      if (opened) {
        args = opened.args;
        e2eKey = opened.key;
      } else if (E2E_REQUIRED.has(name)) {
        return fail(toolError("e2e_required",
          name + " requires an end-to-end encrypted " +
          "frame (_e2e v" + E2E_VERSION + ")"));
      }
      const ctx = { pairingId, scopes: [...meta.scopes],
        appSessionId, bootSessionId, queueId,
        e2e: !!e2eKey, platform: "web" };
      let payload = await callDispatcher(name, args, ctx);
      if (!payload || typeof payload !== "object" ||
          Array.isArray(payload))
        payload = { value: payload === undefined
          ? null : payload };
      // dispatcher 回 MCP 形结果：明文路直通；
      // 加密路拆 text 载荷再封帧（不泄明文）。
      if (Array.isArray(payload.content)) {
        if (!e2eKey) return done(payload);
        let inner = {};
        try {
          inner = JSON.parse(payload.content[0].text);
        } catch (_) {}
        const sealed = await e2eSeal(inner, e2eKey,
          name, pairingId);
        const r = resultOk(sealed);
        r.isError = !!payload.isError;
        return done(r);
      }
      payload = { ...payload, ctx: { appSessionId,
        bootSessionId, bootMode: "normal",
        manifestHash: await manifestHashOf() } };
      if (e2eKey) {
        // 封帧失败 fail-closed 只回码，不降明文
        // （较 iOS ok 路回落明文收紧一格）。
        let sealed;
        try {
          sealed = await e2eSeal(payload, e2eKey,
            name, pairingId);
        } catch (_) {
          e2eKey = null;
          return fail(toolError("e2e_seal_failed",
            "response sealing failed"));
        }
        return done(resultOk(sealed));
      }
      return done(resultOk(payload));
    } catch (e) {
      const err = e && e.code ? e : toolError(
        "internal_error",
        String((e && e.message) || e || "error"));
      return fail(err);
    }
  }

  // ── 吊销清账 ──
  function clearPairingLedger() {
    meta.pairingId = null;
    meta.scopes = [];
    meta.relayScopes = [];
    meta.desiredScopes = null;
    meta.resumeToken = null;
    meta.resumeExpMs = 0;
    meta.pending = null;
    meta.subs = [];
    meta.queueExecuted = [];
    eventQueue.clear();
    droppedLocal.clear();
    queueStatus = null;
    appSessionId = "";
    saveMeta();
  }
  async function revoke() {
    await ready;
    dropPending();
    oneTimeClientKey = null;
    stopHeartbeat();
    if (reconnectTimer) clearTimeout(reconnectTimer);
    reconnectTimer = null;
    wantConnected = false;
    const pid = meta.pairingId;
    let sigB64 = null;
    if (pid) {
      try {
        sigB64 = b64(await signBytes(
          enc.encode("revoke:" + pid)));
      } catch (_) {}
    }
    wsGen += 1;
    if (ws) { try { ws.close(); } catch (_) {} }
    ws = null;
    if (pid && sigB64) {
      revokeOutcome = "pending";
      // 本地先行清账、不等回执（iOS 同口径）；
      // 回执三态事后呈现。
      httpJSON("POST", "/pair/revoke",
        { pairingId: pid },
        { "X-Device-Signature": sigB64 })
        .then(({ status, obj }) => {
          revokeOutcome = status === 200 && obj &&
            obj.state === "revoked"
            ? "confirmed" : "unconfirmed";
          if (onState) { try { onState(getState()); }
            catch (_) {} }
        });
    } else {
      revokeOutcome = "unconfirmed";
    }
    clearPairingLedger();
    await deleteKeys();
    saveMeta();
    setState(meta.enabled ? "unpaired" : "off",
      "revoke");
    return getState();
  }

  // ── 公开面 ──
  function getState() {
    return {
      state: linkState, reason: lastReason,
      enabled: meta.enabled,
      connected: linkState === "connected",
      paired: !!meta.pairingId,
      pairingId: meta.pairingId,
      fingerprint: meta.fingerprint || null,
      pairingUrl: pairingURL(),
      pending: meta.pending ? { id: meta.pending.id,
        expiresAtMs: meta.pending.expiresAtMs } : null,
      pendingExpiresAtMs: meta.pending
        ? meta.pending.expiresAtMs : null,
      pairConfirming,
      scopes: [...meta.scopes],
      relayScopes: [...(meta.relayScopes || [])],
      desiredScopes: meta.desiredScopes
        ? [...meta.desiredScopes] : null,
      recentCalls: recentCalls.map((c) => ({ ...c })),
      appSessionId, bootSessionId,
      queueStatus, revokeOutcome,
      pairStartFailed, pairConfirmError,
      oneTimeClientKey, lastError,
      keyStorage: meta.keyStorage,
      e2eVersion: E2E_VERSION,
      e2ePubKeyB64: meta.e2ePubB64 || null,
      relayBase, protocolVersion: PROTOCOL_VERSION,
      manifestHash,
      subscriptions: meta.subs.map((s) => ({
        subscriptionId: s.id, topics: [...s.topics],
        seq: s.seq })),
    };
  }
  // 注入面登记（不连接）：dispatcher/onState
  // 单点登记，连接动作与注入解耦。
  function configure(opts) {
    applyOpts(opts);
    return getState();
  }
  async function connect(opts) {
    applyOpts(opts);
    await ready;
    if (!meta.enabled) {
      setState("off", "connect");
      return getState();
    }
    if (!meta.pairingId) {
      setState(meta.pending ? "pairing" : "unpaired",
        "connect");
      return getState();
    }
    connectNow("manual");
    return getState();
  }
  // 启用开关单点（同 iOS setEnabled）：开→已配
  // 对连接/待配对校准/未配对呈现；关→断连落
  // off（配对与授权账保留，再开恢复）。
  async function setEnabled(on) {
    await ready;
    meta.enabled = !!on;
    saveMeta();
    if (meta.enabled) {
      if (meta.pairingId) connectNow("toggle");
      else if (meta.pending) {
        setState("pairing", "toggle");
        startPairingPoll();
        await queryPairingStatus();
      } else setState("unpaired", "toggle");
    } else {
      wantConnected = false;
      stopHeartbeat();
      if (reconnectTimer) clearTimeout(reconnectTimer);
      reconnectTimer = null;
      if (probeTimer) clearTimeout(probeTimer);
      probeTimer = null;
      wsGen += 1;
      if (ws) { try { ws.close(); } catch (_) {} }
      ws = null;
      appSessionId = "";
      setState("off", "toggle");
    }
    return getState();
  }
  // 断开即关开关（无第二断开语义，与 iOS 同）。
  function disconnect() {
    meta.enabled = false;
    saveMeta();
    wantConnected = false;
    stopHeartbeat();
    if (reconnectTimer) clearTimeout(reconnectTimer);
    reconnectTimer = null;
    if (probeTimer) clearTimeout(probeTimer);
    probeTimer = null;
    wsGen += 1;
    if (ws) { try { ws.close(); } catch (_) {} }
    ws = null;
    setState("off", "disconnect");
    return getState();
  }
  // 进页校准（同 iOS revalidatePairing）：待配对
  // 会话向中继查一次按事实收敛，不凭本地时钟判死。
  async function revalidatePairing() {
    await ready;
    if (!meta.enabled || meta.pairingId
        || !meta.pending) return getState();
    await ensureKeys();
    setState("pairing", "revalidate");
    startPairingPoll();
    await queryPairingStatus();
    return getState();
  }

  // 在场/探活：切后台发 presence=background，
  // 回前台发 foreground + ping 探活 2s 判死重连
  // （iOS observeScene/probeLiveness 同口径）。
  if (global.document && global.document.addEventListener) {
    global.document.addEventListener(
      "visibilitychange", () => {
        if (!ws || ws.readyState !== WebSocket.OPEN) {
          if (!global.document.hidden && wantConnected &&
              meta.pairingId) connectNow("foreground");
          return;
        }
        if (global.document.hidden) {
          sendFrame({ "moment.control": "presence",
            state: "background" });
        } else {
          sendFrame({ "moment.control": "presence",
            state: "foreground" });
          if (linkState === "connected") {
            sendFrame({ "moment.control": "ping" });
            if (probeTimer) clearTimeout(probeTimer);
            probeTimer = setTimeout(() => {
              probeTimer = null;
              forceReconnect("probe_timeout");
            }, 2000);
          }
        }
      });
    global.addEventListener("moment:relay-event",
      (ev) => emitEvent(ev && ev.detail));
  }

  loadMeta();
  linkState = !meta.enabled ? "off"
    : meta.pairingId ? "unpaired"
    : meta.pending ? "pairing" : "unpaired";
  const ready = (async () => {
    if (!subtle) {
      lastError = "webcrypto_unavailable";
      return;
    }
    await manifestHashOf().catch(() => {});
    // 已配对/待配对才预载密钥（指纹呈现）；未配对
    // 不预铸身份，startPairing 时再铸。
    if (meta.pairingId || meta.pending)
      await ensureKeys().catch(() => {});
  })();

  global.MomentRelayClient = {
    startPairing, confirmPairing, cancelPairing,
    dismissClientKey, updateScopes, setEnabled,
    configure, revalidatePairing,
    getState, connect, disconnect, revoke,
  };
})(window);
