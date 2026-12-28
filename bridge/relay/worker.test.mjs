// Moment MCP 桥中继行为单测（W-c G9）：锁行为不锁文本。
// 运行：node --test bridge/relay/worker.test.mjs
// 覆盖：配对全路、scope 负测全集（read-only 调
// write/ops/uitest 逐件 scope_denied 且零转发）、
// 层间不互含、转发/错误透传、设备挑战签名、
// resume 轮换、revoke、限速、Worker 入口。
// 观察登记五项（refactor_behavior_wc §3）：
// secret 恒时比对（行为面：近似 secret 全拒）、
// 限速在 scope 门后、tools/list 按 scope 过滤、
// pending 不可覆盖、ping 查 authed，逐项有测。
// 阶段五：export_note/events_* 四件入册（read
// 可见、subscribe/unsubscribe 强制 _e2e 形态）、
// 事件入环/poll 拉取/环上限丢弃/未 authed 丢
// 弃/purge/未知订阅空回/长轮询。
// 不覆盖：device 不应答超时（READ 15s，登记）、
// ops_get_sources 真外网（fetch 打桩测 sanitize）。
import { test } from "node:test";
import assert from "node:assert/strict";
import worker, { BridgeRoom } from "./worker.js";
import { sealCall } from "./e2e-client.mjs";

// ---- 夹具 ----
function makeRoom() {
  const store = new Map();
  const sockets = [];
  const state = {
    storage: {
      get: async (k) => store.get(k),
      put: async (k, v) => store.set(k, v),
      delete: async (k) => store.delete(k),
      setAlarm: async () => {},
    },
    getWebSockets: () => sockets,
    acceptWebSocket: (ws) => sockets.push(ws),
  };
  return { room: new BridgeRoom(state, {}), store, sockets };
}
function fakeWs(room, sockets, att = {}) {
  const ws = {
    att: { authed: false, lastSeenAt: Date.now(), ...att },
    sent: [], closed: null, responder: null,
    serializeAttachment(a) { this.att = a; },
    deserializeAttachment() { return this.att; },
    send(text) {
      this.sent.push(JSON.parse(text));
      const msg = JSON.parse(text);
      if (msg.method === "tools/call" && this.responder) {
        const reply = this.responder(msg);
        if (reply) queueMicrotask(() =>
          room.webSocketMessage(this, JSON.stringify(reply)));
      }
    },
    close(code, reason) { this.closed = { code, reason }; },
  };
  sockets.push(ws);
  return ws;
}
const b64 = (bytes) => Buffer.from(bytes).toString("base64");
async function makeDeviceKey() {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]);
  const raw = new Uint8Array(
    await crypto.subtle.exportKey("raw", pair.publicKey));
  const digest = await crypto.subtle.digest("SHA-256", raw);
  const hex = [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, "0")).join("");
  const fingerprint = hex.slice(0, 16).toUpperCase()
    .replace(/(.{4})(?=.)/g, "$1 ");
  return { pair, pubKeyB64: b64(raw), fingerprint };
}
async function post(room, path, body, headers = {}) {
  const resp = await room.fetch(new Request("https://room" + path, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...headers },
    body: JSON.stringify(body),
  }));
  return { status: resp.status, data: await resp.json().catch(() => null) };
}
let pidSeq = 0;
async function pair(room, scopes) {
  const key = await makeDeviceKey();
  const pairingId = "pid-" + (++pidSeq) + "-abcdefgh";
  const start = await post(room, "/pair-start", {
    pairingId, pubKeyB64: key.pubKeyB64,
    fingerprint: key.fingerprint, label: "test", scopes,
  });
  assert.equal(start.status, 200, JSON.stringify(start.data));
  const confirm = await post(room, "/pair-confirm",
    { fingerprint: key.fingerprint, scopes });
  assert.equal(confirm.status, 200, JSON.stringify(confirm.data));
  const secret = confirm.data.clientKey.split(".").slice(2).join(".");
  return { key, pairingId, secret, granted: confirm.data.scopes };
}
async function mcp(room, secret, rpc) {
  const { status, data } = await post(room, "/mcp",
    { secret, rpcText: JSON.stringify(rpc) });
  return { status, data };
}
const call = (name, args = {}) => ({
  jsonrpc: "2.0", id: 1, method: "tools/call",
  params: { name, arguments: args },
});
const toolCode = (data) =>
  JSON.parse(data.result.content[0].text).code;
function attachAuthed(room, sockets, responder) {
  const ws = fakeWs(room, sockets, { authed: true, epoch: 1 });
  ws.responder = responder || ((msg) => ({
    jsonrpc: "2.0", id: msg.id,
    result: { content: [{ type: "text", text: '{"ok":true}' }],
              isError: false },
  }));
  return ws;
}

// ---- 配对 ----
test("配对：缺字段/指纹不匹配拒绝，正常 pending→paired", async () => {
  const { room } = makeRoom();
  assert.equal((await post(room, "/pair-start", {})).status, 400);
  const key = await makeDeviceKey();
  const bad = await post(room, "/pair-start", {
    pairingId: "p1", pubKeyB64: key.pubKeyB64, fingerprint: "0000 0000",
  });
  assert.deepEqual([bad.status, bad.data.error],
    [400, "fingerprint_mismatch"]);
  const { granted } = await pair(room, ["read"]);
  assert.deepEqual(granted, ["read"]);
  // 已 paired 再 start / 再 confirm 均 409
  const again = await post(room, "/pair-start", {
    pairingId: "p2", pubKeyB64: key.pubKeyB64,
    fingerprint: key.fingerprint,
  });
  assert.deepEqual([again.status, again.data.error],
    [409, "already_paired"]);
  const reconfirm = await post(room, "/pair-confirm",
    { fingerprint: key.fingerprint, scopes: ["read", "write", "ops"] });
  assert.equal(reconfirm.status, 409);
});

test("配对：confirm 指纹错拒绝；过期 410；未知 status 404", async () => {
  const { room, store } = makeRoom();
  const key = await makeDeviceKey();
  await post(room, "/pair-start", {
    pairingId: "p1", pubKeyB64: key.pubKeyB64,
    fingerprint: key.fingerprint,
  });
  const wrong = await post(room, "/pair-confirm",
    { fingerprint: "FFFF FFFF", scopes: ["read", "ops"] });
  assert.deepEqual([wrong.status, wrong.data.error],
    [400, "fingerprint_mismatch"]);
  store.get("pairing").expiresAt = Date.now() - 1;
  const expired = await post(room, "/pair-confirm",
    { fingerprint: key.fingerprint, scopes: ["read"] });
  assert.deepEqual([expired.status, expired.data.error], [410, "expired"]);
  const { room: empty } = makeRoom();
  const resp = await empty.fetch(
    new Request("https://room/pair-status?pid=x"));
  assert.equal(resp.status, 404);
});

test("配对：授予集只认 write/ops 字面，read 恒授、杂项不授", async () => {
  const { room } = makeRoom();
  const { granted } = await pair(room, ["admin", "write", "WRITE", 42]);
  assert.deepEqual(granted, ["read", "write"]);
});

// ---- scope 负测（G9 核心）----
const WRITE_TOOLS = ["settings_set_language", "settings_set_toggle",
  "settings_clear_weather_key", "notes_soft_delete",
  "notes_restore_deleted", "editor_delete_block", "editor_move_block",
  "editor_open", "editor_focus_block", "editor_save_now",
  "notes_create", "editor_insert_block", "editor_update_block",
  "editor_set_block_type", "notes_batch", "notes_update_meta"];
const OPS_TOOLS = ["ops_refresh", "notes_delete_permanent",
  "rescue_try_normal_start", "rescue_arm_safe_mode",
  "backup_restore_snapshot", "ops_command_issue", "ops_command_revoke",
  "rescue_clear_caches", "rescue_open_readonly", "diag_stream_snapshot",
  "plugins_run", "plugins_manage", "backup_snapshots_list"];
const UITEST_TOOLS = ["uitest_list_surfaces", "uitest_run",
  "uitest_get_result", "uitest_measure"];

test("scope 负测：read-only 调 write/ops/uitest 全集逐件拒绝且零转发", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  for (const name of [...WRITE_TOOLS, ...OPS_TOOLS, ...UITEST_TOOLS]) {
    const { data } = await mcp(room, secret, call(name));
    assert.equal(data.result.isError, true, name);
    assert.equal(toolCode(data), "scope_denied", name);
  }
  assert.equal(ws.sent.length, 0, "被拒调用不得转发到设备");
});

test("scope 负测：层间不互含（write-only 无 ops、ops-only 无 write）", async () => {
  for (const [scopes, denied] of [
    [["read", "write"], [...OPS_TOOLS, ...UITEST_TOOLS]],
    [["read", "ops"], WRITE_TOOLS],
  ]) {
    const { room, sockets } = makeRoom();
    const { secret } = await pair(room, scopes);
    const ws = attachAuthed(room, sockets);
    for (const name of denied) {
      const { data } = await mcp(room, secret, call(name));
      assert.equal(toolCode(data), "scope_denied",
        scopes.join("+") + " -> " + name);
    }
    assert.equal(ws.sent.length, 0);
  }
});

test("scope 正路：read 工具与 scenarios_run（声明制）在 read-only 下转发", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  for (const name of ["app_state", "notes_list", "scenarios_run"]) {
    const { data } = await mcp(room, secret, call(name));
    assert.equal(data.result.isError, false, name);
  }
  assert.equal(ws.sent.length, 3);
  // write 授后 write 工具转发
  const { room: r2, sockets: s2 } = makeRoom();
  const p2 = await pair(r2, ["read", "write", "ops"]);
  attachAuthed(r2, s2);
  for (const name of [...WRITE_TOOLS, ...OPS_TOOLS, ...UITEST_TOOLS]) {
    const { data } = await mcp(r2, p2.secret, call(name));
    assert.equal(data.result.isError, false, name);
  }
});

// ---- 转发与拒绝路径 ----
test("转发：设备 error 码透传；unknown_tool；错 secret 401", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  attachAuthed(room, sockets, (msg) => ({
    jsonrpc: "2.0", id: msg.id,
    error: { code: -32000, message: "nope",
             data: { code: "memo_not_found" } },
  }));
  const { data } = await mcp(room, secret, call("notes_get", { id: "x" }));
  assert.equal(toolCode(data), "memo_not_found");
  const unknown = await mcp(room, secret, call("notes_bogus_tool"));
  assert.equal(toolCode(unknown.data), "unknown_tool");
  const unauth = await mcp(room, "wrong-secret", call("app_state"));
  assert.equal(unauth.status, 401);
  assert.equal(unauth.data.error.data.code, "unauthorized");
});

test("转发：无设备 app_offline（等窗后）；僵尸 socket 不被选中", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const stale = fakeWs(room, sockets,
    { authed: true, epoch: 9, lastSeenAt: Date.now() - 121000 });
  const { data } = await mcp(room, secret, call("app_state"));
  assert.equal(toolCode(data), "app_offline");
  assert.equal(stale.sent.length, 0);
});

test("转发：多连接取 epoch 最大者", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const old = attachAuthed(room, sockets);
  old.att.epoch = 1;
  const fresh = attachAuthed(room, sockets);
  fresh.att.epoch = 2;
  await mcp(room, secret, call("app_state"));
  assert.equal(old.sent.length, 0);
  assert.equal(fresh.sent.length, 1);
});

test("限速：第 121 次 tools/call 回 rate_limited", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  attachAuthed(room, sockets);
  let last;
  for (let i = 0; i < 121; i++) {
    last = await mcp(room, secret, call("app_state"));
  }
  assert.equal(toolCode(last.data), "rate_limited");
});

test("MCP 面：initialize 协商、tools/list、ping、通知 202、未知方法", async () => {
  const { room } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const init = await mcp(room, secret, {
    jsonrpc: "2.0", id: 1, method: "initialize",
    params: { protocolVersion: "1999-01-01" },
  });
  assert.equal(init.data.result.protocolVersion, "2025-06-18");
  const list = await mcp(room, secret,
    { jsonrpc: "2.0", id: 2, method: "tools/list" });
  const names = list.data.result.tools.map((t) => t.name);
  // 血统改判（观察登记③）：旧断言 read-only
  // 清单全量 >=40，现口径按 scope 过滤——只
  // 剩 read 级，逐层全集断言见下方专测。
  assert.ok(names.includes("app_state"));
  assert.ok(!names.includes("ops_refresh")
    && !names.includes("settings_set_language")
    && names.length < 40);
  const ping = await mcp(room, secret,
    { jsonrpc: "2.0", id: 3, method: "ping" });
  assert.deepEqual(ping.data.result, {});
  const notif = await post(room, "/mcp", {
    secret, rpcText: JSON.stringify({ jsonrpc: "2.0", method: "x" }),
  });
  assert.equal(notif.status, 202);
  const bad = await mcp(room, secret,
    { jsonrpc: "2.0", id: 4, method: "resources/list" });
  assert.equal(bad.data.error.code, -32601);
});

// ---- 设备认证 / resume / revoke ----
async function challengeAuth(room, sockets, key, pairingId) {
  const nonce = b64(crypto.getRandomValues(new Uint8Array(32)));
  const ws = fakeWs(room, sockets, { nonce, pairingId });
  const sig = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" }, key.pair.privateKey,
    Buffer.from(nonce, "base64"));
  await room.webSocketMessage(ws, JSON.stringify({
    "moment.control": "challenge_response", signature: b64(new Uint8Array(sig)),
  }));
  return ws;
}

test("设备认证：签名对→welcome 带 resumeToken；错签名→close 4003", async () => {
  const { room, sockets } = makeRoom();
  const { key, pairingId } = await pair(room, ["read", "write"]);
  const ws = await challengeAuth(room, sockets, key, pairingId);
  const welcome = ws.sent.find((m) => m["moment.control"] === "welcome");
  assert.ok(welcome && welcome.resumeToken);
  assert.deepEqual(welcome.scopes, ["read", "write"]);
  const bad = fakeWs(room, sockets,
    { nonce: b64(new Uint8Array(32)), pairingId });
  await room.webSocketMessage(bad, JSON.stringify({
    "moment.control": "challenge_response",
    signature: b64(new Uint8Array(64)),
  }));
  assert.equal(bad.closed.code, 4003);
});

test("resume：命中轮换、旧令牌失效、错令牌拒绝不断连", async () => {
  const { room, sockets } = makeRoom();
  const { key, pairingId } = await pair(room, ["read"]);
  const ws1 = await challengeAuth(room, sockets, key, pairingId);
  const token1 = ws1.sent.find(
    (m) => m["moment.control"] === "welcome").resumeToken;
  const ws2 = fakeWs(room, sockets, { pairingId });
  await room.webSocketMessage(ws2, JSON.stringify(
    { "moment.control": "resume", token: "bogus" }));
  assert.equal(ws2.sent.at(-1)["moment.control"], "resume_rejected");
  assert.equal(ws2.closed, null);
  await room.webSocketMessage(ws2, JSON.stringify(
    { "moment.control": "resume", token: token1 }));
  const welcome2 = ws2.sent.find((m) => m["moment.control"] === "welcome");
  assert.ok(welcome2 && welcome2.resumeToken !== token1);
  const ws3 = fakeWs(room, sockets, { pairingId });
  await room.webSocketMessage(ws3, JSON.stringify(
    { "moment.control": "resume", token: token1 }));
  assert.equal(ws3.sent.at(-1)["moment.control"], "resume_rejected");
});

test("revoke：错 Bearer 401；对 Bearer 吊销后 mcp/resume 全拒", async () => {
  const { room, sockets } = makeRoom();
  const { key, pairingId, secret } = await pair(room, ["read"]);
  const ws = await challengeAuth(room, sockets, key, pairingId);
  const token = ws.sent.find(
    (m) => m["moment.control"] === "welcome").resumeToken;
  const wrong = await post(room, "/revoke", { pairingId },
    { Authorization: "Bearer mb1." + pairingId + ".nope" });
  assert.equal(wrong.status, 401);
  const ok = await post(room, "/revoke", { pairingId },
    { Authorization: "Bearer mb1." + pairingId + "." + secret });
  assert.equal(ok.status, 200);
  const after = await mcp(room, secret, call("app_state"));
  assert.equal(after.status, 401);
  assert.equal(after.data.error.data.code, "revoked");
  const ws2 = fakeWs(room, sockets, { pairingId });
  await room.webSocketMessage(ws2, JSON.stringify(
    { "moment.control": "resume", token }));
  assert.equal(ws2.sent.at(-1)["moment.control"], "resume_rejected");
});

// ---- relay 自执行工具 + Worker 入口 ----
test("ops_get_sources：中继执行、双源 sanitize 后 peersAgree", async () => {
  const { room } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const realFetch = globalThis.fetch;
  globalThis.fetch = async () => new Response(JSON.stringify({
    version: 3, disableSteps: ["a", 42], forceSafeMode: true,
    evil: "drop",
  }), { status: 200 });
  try {
    const { data } = await mcp(room, secret, call("ops_get_sources"));
    const payload = JSON.parse(data.result.content[0].text);
    assert.equal(payload.origin, "relay");
    assert.equal(payload.peersAgree, true);
    assert.deepEqual(payload.worker.set,
      { version: 3, disableSteps: ["a"], forceSafeMode: true });
  } finally { globalThis.fetch = realFetch; }
});

test("Worker 入口：health/404/mcp 无凭据 401/GET 405/全链 initialize", async () => {
  const { room } = makeRoom();
  const env = { BRIDGE_ROOM: {
    idFromName: (n) => n, get: () => ({ fetch: (u, o) =>
      room.fetch(new Request(u, o)) }),
  } };
  const health = await worker.fetch(
    new Request("https://x/health"), env);
  assert.equal((await health.json()).ok, true);
  assert.equal((await worker.fetch(
    new Request("https://x/nope"), env)).status, 404);
  assert.equal((await worker.fetch(new Request("https://x/mcp", {
    method: "POST", body: "{}",
  }), env)).status, 401);
  assert.equal((await worker.fetch(
    new Request("https://x/mcp"), env)).status, 405);
  const { pairingId, secret } = await pair(room, ["read"]);
  const init = await worker.fetch(new Request("https://x/mcp", {
    method: "POST",
    headers: { Authorization: `Bearer mb1.${pairingId}.${secret}` },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method: "initialize",
      params: { protocolVersion: "2025-03-26" } }),
  }), env);
  assert.equal((await init.json()).result.protocolVersion, "2025-03-26");
});

// ---- 观察登记五项处置（refactor_behavior_wc §3）----
test("观察① secret 比对：近似 secret 全拒、正确放行（mcp+revoke）", async () => {
  // 恒时性本身不可行为测（时序量测噪声不可
  // 靠），本测锁比对语义：恒时实现（hashEqualHex
  // 单点）不得放宽或收紧接受集——首/尾字翻
  // 转、截断、延长、空串全拒，逐字正确才放行。
  const { room, sockets } = makeRoom();
  const { pairingId, secret } = await pair(room, ["read"]);
  attachAuthed(room, sockets);
  const flip = (s, i) =>
    s.slice(0, i) + (s[i] === "A" ? "B" : "A") + s.slice(i + 1);
  const nearMisses = [
    flip(secret, 0), flip(secret, secret.length - 1),
    secret.slice(0, -1), secret + "x", "",
  ];
  for (const bad of nearMisses) {
    const { status, data } = await mcp(room, bad, call("app_state"));
    assert.equal(status, 401, JSON.stringify(bad));
    assert.equal(data.error.data.code, "unauthorized");
  }
  const ok = await mcp(room, secret, call("app_state"));
  assert.equal(ok.data.result.isError, false);
  // revoke 同口径：近似 Bearer 拒且不吊销
  const badRevoke = await post(room, "/revoke", { pairingId },
    { Authorization: "Bearer mb1." + pairingId + "."
        + flip(secret, secret.length - 1) });
  assert.equal(badRevoke.status, 401);
  const still = await mcp(room, secret, call("app_state"));
  assert.equal(still.data.result.isError, false, "误拒不得顺带吊销");
  const goodRevoke = await post(room, "/revoke", { pairingId },
    { Authorization: "Bearer mb1." + pairingId + "." + secret });
  assert.equal(goodRevoke.status, 200);
});

test("观察② 限速在 scope 门后：被拒洪泛不耗配额", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  // 130 次未授层调用（> 窗口上限 120）：逐次
  // 恒 scope_denied，不得在第 121 次变
  // rate_limited（旧口径被拒也计数即如此）。
  for (let i = 0; i < 130; i++) {
    const { data } = await mcp(room, secret, call("ops_refresh"));
    assert.equal(toolCode(data), "scope_denied", "第 " + (i + 1) + " 次");
  }
  assert.equal(ws.sent.length, 0);
  // 配额未被被拒请求吃掉：合法调用照常转发
  const ok = await mcp(room, secret, call("app_state"));
  assert.equal(ok.data.result.isError, false);
  assert.equal(ws.sent.length, 1);
});

test("观察③ tools/list 按 scope 过滤：逐层清单与受理门同口径", async () => {
  const lists = {};
  for (const [label, scopes] of [
    ["read", ["read"]],
    ["write", ["read", "write"]],
    ["ops", ["read", "ops"]],
    ["full", ["read", "write", "ops"]],
  ]) {
    const { room } = makeRoom();
    const { secret } = await pair(room, scopes);
    const { data } = await mcp(room, secret,
      { jsonrpc: "2.0", id: 1, method: "tools/list" });
    lists[label] = data.result.tools.map((t) => t.name);
  }
  const full = new Set(lists.full);
  const minus = (...sets) => new Set(
    [...full].filter((n) => !sets.flat().includes(n)));
  assert.deepEqual(new Set(lists.read),
    minus(WRITE_TOOLS, OPS_TOOLS, UITEST_TOOLS));
  assert.deepEqual(new Set(lists.write),
    minus(OPS_TOOLS, UITEST_TOOLS));
  assert.deepEqual(new Set(lists.ops), minus(WRITE_TOOLS));
  // read 级与声明制 scenarios_run 对已配对者恒可见
  for (const names of Object.values(lists)) {
    assert.ok(names.includes("app_state"));
    assert.ok(names.includes("ops_get_sources"));
    assert.ok(names.includes("scenarios_run"));
  }
});

test("观察④ pending 不可覆盖：异身份拒绝、同身份幂等、过期/吊销可重开", async () => {
  const { room, store } = makeRoom();
  const keyA = await makeDeviceKey();
  const keyB = await makeDeviceKey();
  const startA = await post(room, "/pair-start", {
    pairingId: "pid-a", pubKeyB64: keyA.pubKeyB64,
    fingerprint: keyA.fingerprint, scopes: ["read"],
  });
  assert.equal(startA.status, 200);
  // 异公钥同 pairingId、异 pairingId 均拒绝
  for (const body of [
    { pairingId: "pid-a", pubKeyB64: keyB.pubKeyB64,
      fingerprint: keyB.fingerprint },
    { pairingId: "pid-b", pubKeyB64: keyB.pubKeyB64,
      fingerprint: keyB.fingerprint },
  ]) {
    const hijack = await post(room, "/pair-start", body);
    assert.deepEqual([hijack.status, hijack.data.error],
      [409, "pairing_pending"]);
  }
  // 同身份重试幂等：原到期时刻与首发
  // requestedScopes 不被重置
  const retry = await post(room, "/pair-start", {
    pairingId: "pid-a", pubKeyB64: keyA.pubKeyB64,
    fingerprint: keyA.fingerprint, scopes: ["read", "ops"],
  });
  assert.equal(retry.status, 200);
  assert.equal(retry.data.expiresAt, startA.data.expiresAt);
  assert.deepEqual(store.get("pairing").requestedScopes, ["read"]);
  // 原 pending 完好：A 指纹可确认、B 指纹不可
  const wrongConfirm = await post(room, "/pair-confirm",
    { fingerprint: keyB.fingerprint, scopes: ["read"] });
  assert.equal(wrongConfirm.status, 400);
  const confirmA = await post(room, "/pair-confirm",
    { fingerprint: keyA.fingerprint, scopes: ["read"] });
  assert.equal(confirmA.status, 200);
  // 过期 pending 可被新 start 覆盖
  const { room: r2, store: s2 } = makeRoom();
  await post(r2, "/pair-start", {
    pairingId: "pid-a", pubKeyB64: keyA.pubKeyB64,
    fingerprint: keyA.fingerprint,
  });
  s2.get("pairing").expiresAt = Date.now() - 1;
  const reopen = await post(r2, "/pair-start", {
    pairingId: "pid-b", pubKeyB64: keyB.pubKeyB64,
    fingerprint: keyB.fingerprint,
  });
  assert.equal(reopen.status, 200);
  const confirmB = await post(r2, "/pair-confirm",
    { fingerprint: keyB.fingerprint, scopes: ["read"] });
  assert.equal(confirmB.status, 200);
  // revoked 记录可重开配对（确认仍须指纹命中）
  const { room: r3 } = makeRoom();
  const p3 = await pair(r3, ["read"]);
  await post(r3, "/revoke", { pairingId: p3.pairingId },
    { Authorization: "Bearer mb1." + p3.pairingId + "." + p3.secret });
  const restart = await post(r3, "/pair-start", {
    pairingId: p3.pairingId, pubKeyB64: keyB.pubKeyB64,
    fingerprint: keyB.fingerprint,
  });
  assert.equal(restart.status, 200);
});

test("观察⑤ ping 查 authed：未认证不回 pong 且不断连，认证后回 pong", async () => {
  const { room, sockets } = makeRoom();
  const { key, pairingId } = await pair(room, ["read"]);
  const nonce = b64(crypto.getRandomValues(new Uint8Array(32)));
  const staleSeen = Date.now() - 60000;
  const ws = fakeWs(room, sockets,
    { nonce, pairingId, lastSeenAt: staleSeen });
  await room.webSocketMessage(ws, JSON.stringify(
    { "moment.control": "ping" }));
  assert.equal(ws.sent.length, 0, "未认证 ping 不得回 pong");
  assert.equal(ws.closed, null, "未认证 ping 不关连接");
  assert.equal(ws.att.lastSeenAt, staleSeen,
    "未认证 ping 不刷新新鲜度");
  // 同一连接随后仍可完成挑战认证
  const sig = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" }, key.pair.privateKey,
    Buffer.from(nonce, "base64"));
  await room.webSocketMessage(ws, JSON.stringify({
    "moment.control": "challenge_response",
    signature: b64(new Uint8Array(sig)),
  }));
  assert.ok(ws.sent.some((m) => m["moment.control"] === "welcome"));
  await room.webSocketMessage(ws, JSON.stringify(
    { "moment.control": "ping" }));
  assert.equal(ws.sent.at(-1)["moment.control"], "pong");
});

// ---- 阶段三：端到端加密帧 ----
test("e2e：confirm 回带设备公钥；密文帧转发不透明、回包可解", async () => {
  const { room, sockets } = makeRoom();
  // 设备 E2E 密钥对（模拟 App 侧）
  const dev = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" }, true, ["deriveBits"]);
  const devPubRaw = new Uint8Array(
    await crypto.subtle.exportKey("raw", dev.publicKey));
  const key = await makeDeviceKey();
  const pairingId = "pid-e2e-abcdefgh";
  const start = await post(room, "/pair-start", {
    pairingId, pubKeyB64: key.pubKeyB64,
    fingerprint: key.fingerprint, label: "test",
    scopes: ["read", "write"], e2ePubKeyB64: b64(devPubRaw),
  });
  assert.equal(start.status, 200);
  const confirm = await post(room, "/pair-confirm",
    { fingerprint: key.fingerprint, scopes: ["read", "write"] });
  assert.equal(confirm.data.e2ePubKeyB64, b64(devPubRaw));
  assert.equal(confirm.data.e2eVersion, 1);
  const secret = confirm.data.clientKey.split(".").slice(2).join(".");
  // 设备侧模拟：解帧→回加密结果（与 App 同协议）
  let seenPlain = null;
  attachAuthed(room, sockets, (msg) => {
    const frame = msg.params.arguments._e2e;
    assert.ok(frame && frame.v === 1, "转发帧须为密文帧");
    assert.ok(!JSON.stringify(msg).includes("机密正文"),
      "relay 转发面不得见正文");
    return (async () => {
      const epk = await crypto.subtle.importKey(
        "raw", Buffer.from(frame.epk, "base64"),
        { name: "ECDH", namedCurve: "P-256" }, false, []);
      const shared = await crypto.subtle.deriveBits(
        { name: "ECDH", public: epk }, dev.privateKey, 256);
      const salt = await crypto.subtle.digest(
        "SHA-256", new TextEncoder().encode(pairingId));
      const hk = await crypto.subtle.importKey(
        "raw", shared, "HKDF", false, ["deriveKey"]);
      const aes = await crypto.subtle.deriveKey(
        { name: "HKDF", hash: "SHA-256", salt,
          info: new TextEncoder().encode("moment-bridge-e2e-v1") },
        hk, { name: "AES-GCM", length: 256 }, false,
        ["encrypt", "decrypt"]);
      const aad = new TextEncoder().encode(
        "moment-e2e-v1|notes_create|" + pairingId);
      const plain = await crypto.subtle.decrypt(
        { name: "AES-GCM",
          iv: Buffer.from(frame.nonce, "base64"),
          additionalData: aad },
        aes, Buffer.from(frame.ct, "base64"));
      seenPlain = JSON.parse(new TextDecoder().decode(plain));
      const nonce = crypto.getRandomValues(new Uint8Array(12));
      const ct = await crypto.subtle.encrypt(
        { name: "AES-GCM", iv: nonce, additionalData: aad },
        aes, new TextEncoder().encode(
          JSON.stringify({ id: "m-test", ok: true })));
      return {
        jsonrpc: "2.0", id: msg.id,
        result: { content: [{ type: "text", text: JSON.stringify({
          _e2e: { v: 1, nonce: b64(nonce),
                  ct: b64(new Uint8Array(ct)) } }) }],
          isError: false },
      };
    })();
  });
  // responder 异步回帧：fakeWs 同步 responder 形态
  // 不支持 Promise，改手动驱动——上行帧捕获后
  // 由测试直接回注设备响应。
  const sealed = await sealCall("notes_create",
    { title: "机密正文", idempotencyKey: "k1" },
    confirm.data.e2ePubKeyB64, pairingId);
  const pending = mcp(room, secret,
    call("notes_create", sealed.arguments));
  // 等转发帧落到 socket 后回注响应
  const ws = sockets[sockets.length - 1];
  for (let i = 0; i < 50 && ws.sent.length === 0; i++) {
    await new Promise((r) => setTimeout(r, 10));
  }
  assert.equal(ws.sent.length, 1);
  const fwd = ws.sent[0];
  assert.ok(!JSON.stringify(fwd).includes("机密正文"));
  // 用 responder 逻辑产出响应帧回注
  const reply = await ws.responder(fwd);
  await room.webSocketMessage(ws, JSON.stringify(reply));
  const { data } = await pending;
  assert.equal(data.result.isError, false);
  const payload = await sealed.open(
    data.result.content[0].text);
  assert.deepEqual(payload, { id: "m-test", ok: true });
  assert.equal(seenPlain.title, "机密正文");
});

test("e2e：篡改密文在设备侧解密必败（AAD/标签校验）", async () => {
  const dev = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" }, true, ["deriveBits"]);
  const devPubRaw = new Uint8Array(
    await crypto.subtle.exportKey("raw", dev.publicKey));
  const sealed = await sealCall("notes_create",
    { title: "x", idempotencyKey: "k" },
    b64(devPubRaw), "pid-tamper");
  const frame = { ...sealed.arguments._e2e };
  const ct = Buffer.from(frame.ct, "base64");
  ct[0] ^= 0xff;
  frame.ct = ct.toString("base64");
  const epk = await crypto.subtle.importKey(
    "raw", Buffer.from(frame.epk, "base64"),
    { name: "ECDH", namedCurve: "P-256" }, false, []);
  const shared = await crypto.subtle.deriveBits(
    { name: "ECDH", public: epk }, dev.privateKey, 256);
  const salt = await crypto.subtle.digest(
    "SHA-256", new TextEncoder().encode("pid-tamper"));
  const hk = await crypto.subtle.importKey(
    "raw", shared, "HKDF", false, ["deriveKey"]);
  const aes = await crypto.subtle.deriveKey(
    { name: "HKDF", hash: "SHA-256", salt,
      info: new TextEncoder().encode("moment-bridge-e2e-v1") },
    hk, { name: "AES-GCM", length: 256 }, false, ["decrypt"]);
  await assert.rejects(crypto.subtle.decrypt(
    { name: "AES-GCM", iv: Buffer.from(frame.nonce, "base64"),
      additionalData: new TextEncoder().encode(
        "moment-e2e-v1|notes_create|pid-tamper") },
    aes, Buffer.from(frame.ct, "base64")));
});

// ---- 阶段五：export_note + 事件订阅 ----
const payloadOf = (data) => JSON.parse(data.result.content[0].text);
async function sendControl(room, ws, frame) {
  await room.webSocketMessage(ws, JSON.stringify(frame));
}
async function sendEvent(room, ws, subscriptionId, seq, sealed) {
  await sendControl(room, ws, {
    "moment.control": "event", subscriptionId, seq,
    sealed: sealed ?? { v: 1, nonce: "n" + seq, ct: "c" + seq },
  });
}
async function pollEvents(room, secret, args) {
  const { data } = await mcp(room, secret, call("events_poll", args));
  assert.equal(data.result.isError, false, JSON.stringify(data));
  return payloadOf(data);
}

test("阶段五清单：四新工具 read 配对可见、形态与受理口径", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  const { data } = await mcp(room, secret,
    { jsonrpc: "2.0", id: 1, method: "tools/list" });
  const tools = data.result.tools;
  const byName = new Map(tools.map((t) => [t.name, t]));
  for (const name of ["export_note", "events_subscribe",
                      "events_unsubscribe", "events_poll"]) {
    assert.ok(byName.has(name), name + " 须对 read 配对可见");
  }
  // 全量 65 件（plugins_manage/backup_snapshots_list ops 层、notes_update_meta write 层入册，
  // read 配对不可见）read 配对可见 32
  assert.equal(tools.length, 32);
  for (const name of ["plugins_list",
      "plugin_config_get"]) {
    assert.ok(byName.has(name),
      name + " 须对 read 配对可见");
    assert.ok(byName.get(name)
      .inputSchema.properties._e2e,
      name + " 须带可选 _e2e");
  }
  const exp = byName.get("export_note").inputSchema;
  // 一期+导出线改判：四格式 + metaOnly/分块
  // 参数入 schema（旧断言只认 md/html）。
  assert.deepEqual(exp.properties.format.enum,
    ["md", "html", "pdf", "card"]);
  assert.ok(exp.properties.id && exp.properties._e2e
    && exp.properties.metaOnly && exp.properties.offset
    && exp.properties.maxBytes,
    "export_note 须带 id/可选 _e2e/metaOnly/分块参数");
  for (const name of ["events_subscribe", "events_unsubscribe"]) {
    const schema = byName.get(name).inputSchema;
    assert.deepEqual(Object.keys(schema.properties), ["_e2e"], name);
    assert.deepEqual(schema.required, ["_e2e"], name);
    assert.deepEqual(schema.properties._e2e.required,
      ["v", "epk", "nonce", "ct"], name);
  }
  const pollSchema = byName.get("events_poll").inputSchema;
  assert.deepEqual(Object.keys(pollSchema.properties).sort(),
    ["afterSeq", "subscriptionId", "waitMs"]);
  assert.deepEqual(pollSchema.required, ["subscriptionId"]);
  // read 级受理：export/subscribe/unsubscribe 转发设备，
  // events_poll 中继执行零转发（无事件亦空回不报错）
  const frame = { _e2e: { v: 1, epk: "e", nonce: "n", ct: "c" } };
  for (const [name, args] of [
    ["export_note", { id: "m1", format: "md" }],
    ["events_subscribe", frame],
    ["events_unsubscribe", frame],
  ]) {
    const { data: d } = await mcp(room, secret, call(name, args));
    assert.equal(d.result.isError, false, name);
  }
  assert.equal(ws.sent.length, 3);
  const empty = await pollEvents(room, secret,
    { subscriptionId: "sub-none", afterSeq: 0, waitMs: 0 });
  assert.deepEqual(empty.events, []);
  assert.equal(ws.sent.length, 3, "events_poll 不得转发到设备");
});

test("事件：入环后 poll 按 afterSeq 拉取，重复/倒退/非法帧丢弃", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  const before = Date.now();
  for (const seq of [1, 2, 3]) await sendEvent(room, ws, "sub-a", seq);
  // 负对照：重复 seq、倒退 seq、seq=0、sealed 空、空订阅 id
  await sendEvent(room, ws, "sub-a", 3,
    { v: 1, nonce: "dup", ct: "dup" });
  await sendEvent(room, ws, "sub-a", 2);
  await sendEvent(room, ws, "sub-a", 0);
  await sendControl(room, ws, { "moment.control": "event",
    subscriptionId: "sub-a", seq: 4, sealed: null });
  await sendEvent(room, ws, "", 1);
  const all = await pollEvents(room, secret,
    { subscriptionId: "sub-a", afterSeq: 0, waitMs: 0 });
  assert.equal(all.subscriptionId, "sub-a");
  assert.deepEqual(all.events.map((e) => e.seq), [1, 2, 3]);
  assert.deepEqual(all.events[2].sealed,
    { v: 1, nonce: "n3", ct: "c3" }, "重复帧不得覆盖原事件");
  assert.ok(all.events.every((e) =>
    typeof e.ts === "number" && e.ts >= before
    && e.ts <= Date.now()), "ts 由服务端打");
  assert.equal(all.dropped, 0);
  assert.equal(all.nextSeq, 3);
  assert.ok(typeof all.serverTs === "number");
  const tail = await pollEvents(room, secret,
    { subscriptionId: "sub-a", afterSeq: 1 });
  assert.deepEqual(tail.events.map((e) => e.seq), [2, 3]);
  assert.equal(tail.nextSeq, 3);
  const none = await pollEvents(room, secret,
    { subscriptionId: "sub-a", afterSeq: 3 });
  assert.deepEqual(none.events, []);
  assert.equal(none.nextSeq, 3, "无新事件 nextSeq 停在 afterSeq");
  assert.equal(ws.sent.length, 0, "poll 中继执行、零转发");
});

test("事件：环上限 200 丢最旧计数，poll 单批 100 续拉不丢件", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  for (let seq = 1; seq <= 205; seq++) {
    await sendEvent(room, ws, "sub-ring", seq);
  }
  const first = await pollEvents(room, secret,
    { subscriptionId: "sub-ring", afterSeq: 0 });
  assert.equal(first.events.length, 100, "单批上限 100");
  assert.equal(first.events[0].seq, 6, "最旧 5 件已被环丢弃");
  assert.equal(first.events.at(-1).seq, 105);
  assert.equal(first.dropped, 5);
  assert.equal(first.nextSeq, 105);
  const second = await pollEvents(room, secret,
    { subscriptionId: "sub-ring", afterSeq: first.nextSeq });
  assert.equal(second.events.length, 100);
  assert.equal(second.events[0].seq, 106);
  assert.equal(second.events.at(-1).seq, 205);
  assert.equal(second.dropped, 5);
  assert.equal(second.nextSeq, 205);
});

test("事件：未 authed 的 event/purge 静默丢弃", async () => {
  const { room, sockets, store } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const authed = attachAuthed(room, sockets);
  const anon = fakeWs(room, sockets, { authed: false });
  await sendEvent(room, authed, "sub-b", 1);
  await sendEvent(room, anon, "sub-b", 2);
  await sendEvent(room, anon, "sub-anon", 1);
  await sendControl(room, anon, { "moment.control": "event_purge",
    subscriptionId: "sub-b" });
  assert.equal(anon.sent.length, 0, "未 authed 帧不回任何信号");
  assert.equal(anon.closed, null, "未 authed 事件帧不断连");
  assert.ok(!store.has("events:sub-anon"));
  const got = await pollEvents(room, secret,
    { subscriptionId: "sub-b", afterSeq: 0 });
  assert.deepEqual(got.events.map((e) => e.seq), [1],
    "未 authed 入环/purge 均不得生效");
});

test("事件：purge 后 poll 空且 seq 可从头入环", async () => {
  const { room, sockets, store } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  for (const seq of [1, 2, 3]) await sendEvent(room, ws, "sub-c", seq);
  await sendControl(room, ws, { "moment.control": "event_purge",
    subscriptionId: "sub-c" });
  assert.ok(!store.has("events:sub-c"));
  const empty = await pollEvents(room, secret,
    { subscriptionId: "sub-c", afterSeq: 3 });
  assert.deepEqual(empty.events, []);
  assert.equal(empty.dropped, 0);
  assert.equal(empty.nextSeq, 3);
  await sendEvent(room, ws, "sub-c", 1);
  const again = await pollEvents(room, secret,
    { subscriptionId: "sub-c", afterSeq: 0 });
  assert.deepEqual(again.events.map((e) => e.seq), [1]);
});

test("事件：poll 未知订阅空回不报错；参数非法 invalid_params", async () => {
  const { room } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const unknown = await pollEvents(room, secret,
    { subscriptionId: "sub-unknown", afterSeq: 7, waitMs: 0 });
  assert.deepEqual(unknown.events, []);
  assert.equal(unknown.dropped, 0);
  assert.equal(unknown.nextSeq, 7);
  assert.ok(typeof unknown.serverTs === "number");
  for (const args of [
    { subscriptionId: "", afterSeq: 0 },
    { afterSeq: 0 },
    { subscriptionId: "sub-x", afterSeq: -1 },
    { subscriptionId: "sub-x", afterSeq: 1.5 },
    { subscriptionId: "sub-x", waitMs: "soon" },
  ]) {
    const { data } = await mcp(room, secret, call("events_poll", args));
    assert.equal(data.result.isError, true, JSON.stringify(args));
    assert.equal(toolCode(data), "invalid_params", JSON.stringify(args));
  }
  // waitMs 负值钳到 0：未知订阅立即空回不长等
  const t0 = Date.now();
  const clamped = await pollEvents(room, secret,
    { subscriptionId: "sub-unknown", afterSeq: 0, waitMs: -5000 });
  assert.deepEqual(clamped.events, []);
  assert.ok(Date.now() - t0 < 1000, "waitMs 负值须钳 0");
});

test("事件：长轮询等到事件提前回，超时空回", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  const t0 = Date.now();
  const pending = pollEvents(room, secret,
    { subscriptionId: "sub-live", afterSeq: 0, waitMs: 3000 });
  setTimeout(() => { void sendEvent(room, ws, "sub-live", 1); }, 150);
  const got = await pending;
  const elapsed = Date.now() - t0;
  assert.deepEqual(got.events.map((e) => e.seq), [1]);
  assert.equal(got.nextSeq, 1);
  assert.ok(elapsed >= 100 && elapsed < 3000,
    "长轮询须等到事件且提前回，实测 " + elapsed + "ms");
  const t1 = Date.now();
  const timedOut = await pollEvents(room, secret,
    { subscriptionId: "sub-live", afterSeq: 1, waitMs: 250 });
  assert.deepEqual(timedOut.events, []);
  assert.equal(timedOut.nextSeq, 1);
  assert.ok(Date.now() - t1 >= 200, "无事件须等满 waitMs 窗");
});

// ---- 档3 指令队列 ----
const parseTool = (data) =>
  JSON.parse(data.result.content[0].text);

test("队列：离线入队→回前台下发→结果拉取；无标记仍 app_offline", async () => {
  const { room, sockets, store } = makeRoom();
  const { secret } = await pair(room, ["read", "write"]);
  // 无 _queue 标记离线诚实回 app_offline（等窗 4s）
  const off = await mcp(room, secret, call("bridge_status"));
  assert.equal(toolCode(off.data), "app_offline");
  const enq = await mcp(room, secret, call("notes_create",
    { _e2e: { v: 1, epk: "x", nonce: "y", ct: "z" },
      _queue: true }));
  const receipt = parseTool(enq.data);
  assert.equal(receipt.queued, true);
  assert.ok(receipt.queueId);
  assert.ok(receipt.expiresAt > Date.now());
  const list = parseTool((await mcp(
    room, secret, call("queue_list"))).data);
  assert.equal(list.pending, 1);
  assert.equal(list.items[0].tool, "notes_create");
  assert.equal(list.items[0].args, undefined,
    "queue_list 不回参数");
  // 回前台：completeAuth 触发下发，设备回包落终态
  const ws = attachAuthed(room, sockets);
  const rec = store.get("pairing");
  await room.completeAuth(ws, ws.att, rec);
  await new Promise((r) => setTimeout(r, 50));
  const sent = ws.sent.filter((m) => m.method === "tools/call");
  assert.equal(sent.length, 1);
  assert.equal(sent[0].params.arguments._queueId,
    receipt.queueId);
  assert.equal(sent[0].params.arguments._queue, undefined);
  assert.equal(sent[0].params.arguments._e2e.ct, "z",
    "加密帧原样下发");
  const got = parseTool((await mcp(room, secret,
    call("queue_result", { queueId: receipt.queueId }))).data);
  assert.equal(got.status, "done");
  assert.ok(got.result);
  const missing = await mcp(room, secret,
    call("queue_result", { queueId: "q-nope" }));
  assert.equal(toolCode(missing.data), "queue_not_found");
});

test("队列：过期不下发、pending 满回 queue_full、吊销清队列", async () => {
  const { room, sockets, store } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const now = Date.now();
  store.set("queue", [
    { queueId: "q-exp", tool: "bridge_status", args: {},
      status: "pending", enqueuedAt: now - 1000,
      expiresAt: now - 1, attempts: 0 },
    ...Array.from({ length: 49 }, (_, i) => ({
      queueId: "q-p" + i, tool: "bridge_status", args: {},
      status: "pending", enqueuedAt: now,
      expiresAt: now + 60000, attempts: 0 })),
  ]);
  // 过期条目收敛后 pending=49，再入一条满 50
  const enq = await room.enqueueCall(
    "bridge_status", {}, true);
  assert.equal(parseTool({ result: enq }).queued, true);
  const full = await room.enqueueCall(
    "bridge_status", {}, true);
  assert.equal(parseTool({ result: full }).code, "queue_full");
  const list = parseTool({ result: await room.queueList() });
  assert.equal(list.items.find(
    (e) => e.queueId === "q-exp").status, "expired");
  // 吊销清队列
  const rec = store.get("pairing");
  const resp = await post(room, "/revoke",
    { pairingId: rec.pairingId },
    { Authorization: "Bearer mb1." + rec.pairingId + "." + secret });
  assert.equal(resp.status, 200, JSON.stringify(resp.data));
  assert.equal(store.get("queue"), undefined);
  void sockets;
});

test("队列一期：isError 记 failed 不记 done", async () => {
  const { room, sockets, store } = makeRoom();
  await pair(room, ["read"]);
  const now = Date.now();
  store.set("queue", [{
    queueId: "q-err", tool: "bridge_status", args: {},
    status: "pending", enqueuedAt: now,
    expiresAt: now + 60000, attempts: 0 }]);
  const ws = attachAuthed(room, sockets, (msg) => ({
    jsonrpc: "2.0", id: msg.id,
    result: { content: [{ type: "text",
      text: JSON.stringify({ code: "scope_denied",
        message: "no" }) }], isError: true },
  }));
  await room.drainQueue(ws);
  const e = store.get("queue")[0];
  assert.equal(e.status, "failed");
  assert.equal(e.error.code, "scope_denied");
});

test("队列一期：毒丸退避不堵 FIFO、attempts 封顶死信", async () => {
  const { room, sockets, store } = makeRoom();
  await pair(room, ["read"]);
  room._queueTimeoutOverrideMs = 30;
  room._queueBackoffBaseMs = 60000;
  const now = Date.now();
  store.set("queue", [
    { queueId: "q-poison", tool: "bridge_status",
      args: {}, status: "pending", enqueuedAt: now,
      expiresAt: now + 3600000, attempts: 4 },
    { queueId: "q-next", tool: "bridge_status",
      args: {}, status: "pending", enqueuedAt: now,
      expiresAt: now + 3600000, attempts: 0 },
  ]);
  // 设备只回 q-next，毒丸不应答
  const ws = attachAuthed(room, sockets, (msg) =>
    msg.id === "q-q-next" ? {
      jsonrpc: "2.0", id: msg.id,
      result: { content: [{ type: "text",
        text: '{"ok":true}' }], isError: false },
    } : null);
  await room.drainQueue(ws);
  let entries = store.get("queue");
  // attempts 4+1=5 达封顶 → dead；后续条目照常 done
  assert.equal(entries[0].status, "dead");
  assert.equal(entries[0].error.code, "queue_dead_letter");
  assert.equal(entries[1].status, "done");
  // 退避中条目不堵 FIFO
  store.set("queue", [
    { queueId: "q-backoff", tool: "bridge_status",
      args: {}, status: "pending", enqueuedAt: now,
      expiresAt: now + 3600000, attempts: 1,
      nextAttemptAt: now + 60000 },
    { queueId: "q-after", tool: "bridge_status",
      args: {}, status: "pending", enqueuedAt: now,
      expiresAt: now + 3600000, attempts: 0 },
  ]);
  const ws2 = attachAuthed(room, sockets);
  await room.drainQueue(ws2);
  entries = store.get("queue");
  assert.equal(entries[0].status, "pending");
  assert.equal(entries[1].status, "done");
  const summary = room.queueSummary(entries);
  assert.equal(summary.dead, 0);
  assert.equal(summary.pending, 1);
});

test("帧一期：出帧超限回 frame_too_large 不下发", async () => {
  const { room, sockets } = makeRoom();
  const { secret } = await pair(room, ["read"]);
  const ws = attachAuthed(room, sockets);
  const big = "x".repeat(1100000);
  const { data } = await mcp(room, secret,
    call("notes_search", { query: big }));
  assert.equal(toolCode(data), "frame_too_large");
  assert.equal(ws.sent.filter(
    (m) => m.method === "tools/call").length, 0);
});
