// 跨端契约一致性检查（阶段五，docs/MCP-BRIDGE-
// UPGRADE.md §五跨端共享三层之协议契约面）。
// node bridge/contract/conformance.mjs 直接跑，
// exit code 判绿（0 全过 / 1 有 FAIL）。
//
// 实读判定、不硬编工具数：iOS 清单与 relay 清单
// 逐项对账，阶段五新工具（export_note/events_*
// 等）任一端先落码而另一端未跟，本脚本即 FAIL
// 并点名差异——这是预期行为，不是脚本过时。
// 清单件数只判下限 ≥52（阶段三后基线），件数
// 本身只报不判。
//
// 检查面：
//   iOS MomentBridgeProtocol.swift toolNames
//   relay worker.js TOOLS 名集 + WRITE/OPS/
//     UITEST scope 集
//   iOS MomentBridgeTools.swift scope 集 +
//     bridgeTestTools 测试专用集
//   iOS MomentBridgeCrypto.swift
//     BridgeE2E.requiredTools（强制加密帧集）
//   bridge/plugins/index.json 条目（字段、
//     sha256 与本地示例文件对账、tools ⊆ 清单
//     且非测试专用、条目与 manifest 一致、
//     Ed25519 验签）
import { createHash, createPublicKey, verify }
  from "node:crypto";
import { existsSync, readFileSync, readdirSync }
  from "node:fs";
import { basename, dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(
  dirname(fileURLToPath(import.meta.url)), "..", "..");
const read = (rel) => readFileSync(join(ROOT, rel), "utf8");

let failures = 0;
function check(label, ok, detail = "") {
  console.log((ok ? "PASS " : "FAIL ") + label
    + (detail ? " — " + detail : ""));
  if (!ok) failures++;
}
function diff(a, b) {
  return [...a].filter((x) => !b.has(x)).sort();
}
function checkSetEq(label, a, b, aName, bName) {
  const onlyA = diff(a, b);
  const onlyB = diff(b, a);
  check(label, onlyA.length === 0 && onlyB.length === 0,
    onlyA.length || onlyB.length
      ? `${aName} 独有 [${onlyA.join(", ")}]；`
        + `${bName} 独有 [${onlyB.join(", ")}]`
      : `${a.size} 件一致`);
}
function checkSubset(label, sub, sup, subName, supName) {
  const extra = diff(sub, sup);
  check(label, extra.length === 0,
    extra.length
      ? `${subName} 超出 ${supName}: [${extra.join(", ")}]`
      : `${sub.size} 件 ⊆ ${supName}`);
}

// ---------- 解析：iOS Swift ----------
function swiftSet(src, name) {
  const at = src.indexOf("static let " + name);
  if (at < 0) throw new Error("swift set not found: " + name);
  const open = src.indexOf("[", src.indexOf("=", at));
  const close = src.indexOf("]", open);
  const body = src.slice(open, close)
    .split("\n")
    .map((line) => line.replace(/\/\/.*$/, ""))
    .join("\n");
  return [...body.matchAll(/"([a-z0-9_]+)"/g)]
    .map((m) => m[1]);
}

const protoSrc = read("rust/apps/ios/app/MomentBridgeProtocol.swift");
const toolsSrc = read("rust/apps/ios/app/MomentBridgeTools.swift");
const cryptoSrc = read("rust/apps/ios/app/MomentBridgeCrypto.swift");

const iosTools = swiftSet(protoSrc, "toolNames");
const iosWrite = new Set(swiftSet(toolsSrc, "writeScopeTools"));
const iosOps = new Set(swiftSet(toolsSrc, "opsScopeTools"));
const iosUiTest = new Set(swiftSet(toolsSrc, "uiTestScopeTools"));
const iosTestOnly = new Set(swiftSet(toolsSrc, "bridgeTestTools"));
const e2eRequired = new Set(swiftSet(cryptoSrc, "requiredTools"));
const iosProtoVer = protoSrc.match(
  /protocolVersion = "([^"]+)"/)?.[1];

// ---------- 解析：relay worker.js ----------
const workerSrc = read("bridge/relay/worker.js");
const toolsSeg = workerSrc
  .split("const TOOLS = [")[1].split("\n];")[0];
const relayTools = [...toolsSeg
  .matchAll(/name: "([a-z0-9_]+)"/g)].map((m) => m[1]);
function workerSet(name) {
  const m = workerSrc.match(new RegExp(
    "const " + name + " = new Set\\(\\[([\\s\\S]*?)\\]\\)"));
  if (!m) throw new Error("worker set not found: " + name);
  return new Set([...m[1].matchAll(/"([a-z0-9_]+)"/g)]
    .map((x) => x[1]));
}
const relayWrite = workerSet("WRITE_SCOPE_TOOLS");
const relayOps = workerSet("OPS_SCOPE_TOOLS");
const relayUiTest = workerSet("UITEST_SCOPE_TOOLS");
const relayProtoVer = workerSrc.match(
  /PROTOCOL_PREFERRED = "([^"]+)"/)?.[1];

// ---------- 工具清单对账 ----------
const iosSet = new Set(iosTools);
const relaySet = new Set(relayTools);
console.log(`清单件数: iOS ${iosTools.length}`
  + ` / relay ${relayTools.length}（只报不判，下限 52）`);
check("清单件数 ≥52（阶段三基线）", iosSet.size >= 52,
  `iOS ${iosSet.size} 件`);
check("iOS toolNames 无重复", iosTools.length === iosSet.size);
check("relay TOOLS 无重复",
  relayTools.length === relaySet.size);
checkSetEq("工具名集 iOS == relay", iosSet, relaySet,
  "iOS", "relay");
check("protocolVersion iOS == relay",
  iosProtoVer === relayProtoVer,
  `iOS ${iosProtoVer} / relay ${relayProtoVer}`);

const manifestHash = (names, ver) => createHash("sha256")
  .update(ver + "|" + [...names].sort().join(","))
  .digest("hex");
const iosHash = manifestHash(iosSet, iosProtoVer);
const relayHash = manifestHash(relaySet, relayProtoVer);
check("manifestHash 两端复算一致", iosHash === relayHash,
  iosHash.slice(0, 8) + "… / " + relayHash.slice(0, 8) + "…");

// ---------- scope 集对账 ----------
checkSetEq("write scope 集 iOS == relay",
  iosWrite, relayWrite, "iOS", "relay");
checkSetEq("ops scope 集 iOS == relay",
  iosOps, relayOps, "iOS", "relay");
checkSetEq("uitest scope 集 iOS == relay",
  iosUiTest, relayUiTest, "iOS", "relay");
for (const [label, set] of [
  ["write", iosWrite], ["ops", iosOps],
  ["uitest", iosUiTest], ["测试专用", iosTestOnly],
]) {
  checkSubset(`${label} 集 ⊆ 工具清单`, set, iosSet,
    label, "清单");
}
const overlap = (a, b) => [...a].filter((x) => b.has(x));
check("write ∩ ops = ∅",
  overlap(iosWrite, iosOps).length === 0,
  overlap(iosWrite, iosOps).join(", "));
check("write ∩ uitest = ∅",
  overlap(iosWrite, iosUiTest).length === 0,
  overlap(iosWrite, iosUiTest).join(", "));
check("ops ∩ uitest = ∅（uitest 单列、层归 ops）",
  overlap(iosOps, iosUiTest).length === 0,
  overlap(iosOps, iosUiTest).join(", "));
checkSubset("uitest ⊆ 测试专用集", iosUiTest, iosTestOnly,
  "uitest", "bridgeTestTools");

// ---------- 强制加密帧集 ----------
checkSubset("BridgeE2E.requiredTools ⊆ 工具清单",
  e2eRequired, iosSet, "requiredTools", "清单");
// requiredTools 不判 scope 层归属：正文写在
// write 层、事件订阅在 read 层（订阅参数含
// 客户端公钥故强制帧），层归属由 scope 集对账
// 单独钉，此处只报构成。
console.log("requiredTools 构成: ["
  + [...e2eRequired].sort().join(", ") + "]");
// relay 侧对应工具的 inputSchema 须带 _e2e 帧形，
// 否则客户端按描述符组不出加密帧。
const chunks = toolsSeg.split(/name: "([a-z0-9_]+)"/);
const schemaByName = {};
for (let i = 1; i < chunks.length; i += 2) {
  schemaByName[chunks[i]] = chunks[i + 1] || "";
}
const noE2eSchema = [...e2eRequired]
  .filter((n) => !(schemaByName[n] || "").includes("_e2e"));
check("requiredTools 在 relay 描述符带 _e2e 帧形",
  noE2eSchema.length === 0,
  noE2eSchema.length
    ? "缺 _e2e: [" + noE2eSchema.join(", ") + "]"
    : e2eRequired.size + " 件齐");

// ---------- Web 宿主注册表（首波四方对账）----------
const webSrc = read("rust/apps/web/plugin-host/host.js");
function webSet(name) {
  const m = webSrc.match(new RegExp(name + ": \\[([^\\]]*)\\]"));
  if (!m) throw new Error("web set not found: " + name);
  return new Set([...m[1].matchAll(/"([a-z0-9_]+)"/g)]
    .map((x) => x[1]));
}
checkSetEq("工具名集 iOS == Web 宿主", iosSet,
  webSet("tools"), "iOS", "Web");
checkSetEq("write scope 集 iOS == Web", iosWrite,
  webSet("write"), "iOS", "Web");
checkSetEq("ops scope 集 iOS == Web", iosOps,
  webSet("ops"), "iOS", "Web");
checkSetEq("测试专用集 iOS == Web", iosTestOnly,
  webSet("testOnly"), "iOS", "Web");
checkSubset("Web implemented ⊆ 工具清单",
  webSet("implemented"), iosSet, "implemented", "清单");
check("Web implemented 与测试专用无交集",
  overlap(webSet("implemented"), iosTestOnly).length === 0);

// ---------- 插件索引条目 ----------
const index = JSON.parse(read("bridge/plugins/index.json"));
check("插件索引 version == 1", index.version === 1,
  "version=" + index.version);
check("插件索引 updatedAt 在位",
  typeof index.updatedAt === "string"
  && !Number.isNaN(Date.parse(index.updatedAt)),
  String(index.updatedAt));
const seenIds = new Set();
for (const entry of index.plugins || []) {
  const tag = `插件 ${entry.id || "(无 id)"}`;
  const fields = ["id", "name", "version", "apiVersion",
    "author", "description", "tools", "publicKey",
    "url", "sha256"];
  const missing = fields.filter((f) => entry[f] === undefined
    || entry[f] === "");
  check(`${tag} 字段齐`, missing.length === 0,
    missing.length ? "缺 " + missing.join(", ") : "");
  check(`${tag} id 不重复`, !seenIds.has(entry.id));
  seenIds.add(entry.id);
  check(`${tag} version 为 semver`,
    /^\d+\.\d+\.\d+$/.test(entry.version || ""),
    entry.version);
  // 后缀口径（2026-12-26 裁定 .mplugin）：
  // 商店索引条目恒新后缀，旧
  // .moment-plugin.js 只在导入/已装存储
  // 兼容一版、不进索引（负对照：索引回
  // 旧后缀即 FAIL）。
  check(`${tag} url 后缀 .mplugin`,
    basename(entry.url || "")
      .toLowerCase().endsWith(".mplugin"),
    entry.url);
  const declared = new Set(entry.tools || []);
  checkSubset(`${tag} tools ⊆ 工具清单`, declared, iosSet,
    "声明", "清单");
  const testDeclared = overlap(declared, iosTestOnly);
  check(`${tag} tools 非测试专用`,
    testDeclared.length === 0, testDeclared.join(", "));
  // uiDrive 第四层声明值域（tap/scroll/input
  // 子集，未知能力拒绝；与宿主解析同口径）。
  const uiDeclared = new Set(entry.uiDrive || []);
  checkSubset(`${tag} uiDrive ⊆ tap/scroll/input`,
    uiDeclared, new Set(["tap", "scroll", "input"]),
    "uiDrive", "能力集");

  // network 域白名单值域（小写域名形态，
  // 与宿主解析同口径）。
  check(`${tag} network 域值域`,
    (entry.network || []).every((d) =>
      /^[a-z0-9-]+(\.[a-z0-9-]+)+$/.test(d)),
    JSON.stringify(entry.network || []));
  // 五语展示名/说明必备（2026-12-27 补齐全件
  // 后由可选升必备）：每件五语齐非空，zh-CN
  // 与 name/description 逐字一致，宿主按当前
  // 语言取文回落 zh-CN。负对照：删任一语或
  // zh-CN 与本体漂移即 FAIL。
  for (const field of ["nameI18n", "descriptionI18n"]) {
    const codes = ["zh-CN", "zh-TW", "en-US",
      "ja-JP", "ko-KR"];
    const missingCodes = codes.filter(
      (c) => !((entry[field] || {})[c] || "").trim());
    check(`${tag} ${field} 五语齐`,
      missingCodes.length === 0,
      missingCodes.length
        ? "缺 " + missingCodes.join(", ") : "");
    const base = field === "nameI18n"
      ? entry.name : entry.description;
    check(`${tag} ${field} zh-CN 与本体一致`,
      (entry[field] || {})["zh-CN"] === base);
  }
  // 用户面描述禁用内部话术（2026-12-27 连接器
  // 族改用户话后锁）：打样/宿主面/载荷类内部
  // 说法回潮即 FAIL，五语同查。
  const banned = ["打样", "打樣", "宿主", "载荷",
    "載荷", "payload", "ペイロード", "페이로드",
    "prototype", "プロトタイプ", "프로토타입",
    "网络代理", "網路代理", "network proxy",
    "ネットワーク代理", "네트워크 프록시"];
  const userText = [entry.name, entry.description,
    ...Object.values(entry.nameI18n || {}),
    ...Object.values(entry.descriptionI18n || {})]
    .join("\n");
  const hitBanned = banned.filter((w) =>
    userText.toLowerCase().includes(w.toLowerCase()));
  check(`${tag} 描述无内部话术`,
    hitBanned.length === 0, hitBanned.join(", "));
  // 本地文件对账：url 指向本仓 examples 时实算。
  const localRel = "bridge/plugins/examples/"
    + basename(entry.url || "");
  if (!existsSync(join(ROOT, localRel))) {
    console.log(`INFO ${tag} url 非本地示例文件，`
      + "sha256/验签跳过本地对账");
    continue;
  }
  const bytes = readFileSync(join(ROOT, localRel));
  const sha = createHash("sha256").update(bytes).digest("hex");
  check(`${tag} sha256 与本地文件对账`,
    sha === entry.sha256,
    sha === entry.sha256 ? sha.slice(0, 8) + "…"
      : `索引 ${entry.sha256} / 实算 ${sha}`);

  const source = bytes.toString("utf8");
  const close = source.indexOf("*/");
  const header = source.slice(0, close);
  const manifest = JSON.parse(header.slice(
    header.indexOf("{"), header.lastIndexOf("}") + 1));
  const body = source.slice(close + 2);
  const mismatched = ["id", "name", "version", "apiVersion",
    "author", "publicKey"]
    .filter((f) => manifest[f] !== entry[f]);
  if (JSON.stringify([...manifest.tools].sort())
      !== JSON.stringify([...declared].sort())) {
    mismatched.push("tools");
  }
  if (JSON.stringify(
        [...(manifest.uiDrive || [])].sort())
      !== JSON.stringify([...uiDeclared].sort())) {
    mismatched.push("uiDrive");
  }
  if (JSON.stringify(
        [...(manifest.network || [])].sort())
      !== JSON.stringify(
        [...(entry.network || [])].sort())) {
    mismatched.push("network");
  }
  if (JSON.stringify(manifest.icon || null)
      !== JSON.stringify(entry.icon || null)) {
    mismatched.push("icon");
  }
  check(`${tag} icon 声明值域`,
    !!entry.icon
    && /^[a-z0-9.]+$/.test(entry.icon.symbol || "")
    && ["ops", "diag", "create", "connector"]
        .includes(entry.icon.tint),
    JSON.stringify(entry.icon || null));
  check(`${tag} 条目与 manifest 一致`,
    mismatched.length === 0,
    mismatched.length ? "不一致: " + mismatched.join(", ") : "");

  const payload = Buffer.concat([
    Buffer.from([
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
      + (manifest.icon
        ? "\nicon=" + manifest.icon.symbol + ":"
            + manifest.icon.tint + "\n"
        : "\n"), "utf8"),
    Buffer.from(body, "utf8"),
  ]);
  const pub = createPublicKey({
    key: Buffer.concat([
      Buffer.from("302a300506032b6570032100", "hex"),
      Buffer.from(manifest.publicKey, "base64"),
    ]),
    format: "der", type: "spki",
  });
  check(`${tag} Ed25519 验签`,
    verify(null, payload, pub,
      Buffer.from(manifest.signature, "base64")));
}

// Web 宿主实跑（2026-12-27 宿主 API 一期）：
// 直接加载 host.js 本体，验签函数验全部示例包
// （带 icon/network 段载荷与 iOS 逐字同义）、
// 篡改负对照、capabilities 形状、read 门。
// 负对照：改 icon tint / 加 network 域 / 改正文
// 一字节，Web 验签必拒（漏段实现会在此红）。
{
  (0, eval)(webSrc);
  const H = globalThis.MomentPluginHost;
  check("Web 宿主本体可加载", !!H);
  const files = readdirSync(join(ROOT,
    "bridge/plugins/examples"))
    .filter((f) => f.endsWith(".mplugin")).sort();
  let verified = 0;
  const verifyFails = [];
  for (const f of files) {
    const src = read("bridge/plugins/examples/" + f);
    try {
      await H.verifyPackage(H.parsePackage(src));
      verified++;
    } catch (e) { verifyFails.push(f + ":" + e.code); }
  }
  check(`Web 验签实跑示例包全过 (${verified}/${files.length})`,
    verified === files.length && files.length > 0,
    verifyFails.join(", "));
  const sample = read(
    "bridge/plugins/examples/batch-tag.mplugin");
  const tamperCode = async (src) => {
    try {
      await H.verifyPackage(H.parsePackage(src));
      return "ok";
    } catch (e) { return e.code; }
  };
  check("Web 验签负对照 icon 篡改必拒",
    await tamperCode(sample.replace(
      '"tint":"create"', '"tint":"ops"'))
      === "plugin_signature_invalid");
  check("Web 验签负对照 network 增声明必拒",
    await tamperCode(sample.replace(
      '"icon":', '"network":["evil.example.com"],"icon":'))
      === "plugin_signature_invalid");
  check("Web 验签负对照正文一字节必拒",
    await tamperCode(sample + " ")
      === "plugin_signature_invalid");
  // capabilities 形状：hostVersion/features/limits
  // 在位，缺面回 false 不缺键，tools 只回真可调集
  // （声明∩授权含 read∩实现）。
  const capMan = { id: "x.cap", tools: ["notes_list",
    "notes_create", "ops_refresh", "uitest_run"] };
  const caps = H.capabilities(capMan,
    { read: true, write: false, ops: false }, {});
  check("capabilities hostVersion/features/limits 在位",
    typeof caps.hostVersion === "string"
    && caps.features.net === false
    && caps.features.share === false
    && caps.features.config === false
    && caps.features.ai === false
    && caps.features.call === true
    && caps.limits.resultBytes > 0
    && caps.limits.scriptBytes > 0);
  check("capabilities tools 只回真可调集",
    JSON.stringify(caps.tools) === '["notes_list"]'
    && caps.declaredTools.length === 4
    && JSON.stringify(caps.layers.read)
      === '["notes_list"]',
    JSON.stringify(caps.tools));
  const capsNoRead = H.capabilities(capMan,
    { read: false, write: true, ops: true }, {});
  check("capabilities 未授 read 有效集无只读件",
    !capsNoRead.tools.includes("notes_list")
    && capsNoRead.tools.includes("notes_create"));
  // read 门强制：未授 read 分发器拒只读工具，
  // 授 read 放行（负对照成对）。
  const snap = { memos: [], md: {}, html: {}, diag: [] };
  const dNo = H.makeDispatcher(snap,
    { read: false, write: true, ops: true }, {});
  let readGateCode = "ok";
  try { await dNo.call(capMan, "notes_list", {}); }
  catch (e) { readGateCode = e.code; }
  const dYes = H.makeDispatcher(snap,
    { read: true }, {});
  const listed = await dYes.call(capMan, "notes_list", {});
  check("Web read 门强制（未授拒/授后行）",
    readGateCode === "scope_denied"
    && Array.isArray(listed.items));
  // events owner 核验：A 订阅，B poll 回空、B
  // unsubscribe 不删、A 仍可 poll/unsubscribe。
  const manA = { id: "x.owner-a",
    tools: H.REGISTRY.implemented };
  const manB = { id: "x.owner-b",
    tools: H.REGISTRY.implemented };
  const dA = H.makeDispatcher(snap,
    { read: true, write: true, ops: true }, {});
  const subA = await dA.call(manA, "events_subscribe",
    { topics: ["notes.changed"] });
  const pollB = await dA.call(manB, "events_poll",
    { subscriptionId: subA.subscriptionId, afterSeq: 0 });
  const unsubB = await dA.call(manB,
    "events_unsubscribe",
    { subscriptionId: subA.subscriptionId });
  const unsubA = await dA.call(manA,
    "events_unsubscribe",
    { subscriptionId: subA.subscriptionId });
  check("events poll/unsubscribe 核 owner",
    pollB.events.length === 0
    && unsubB.removed === false
    && unsubA.removed === true);
  // 队列闭环：入队封存（落盘无明文标记）、owner
  // 隔离 list/result、排空真执行、破坏性 fresh
  // confirm 取消零写/确认执行、授权撤销排空拒。
  const qSnap = { memos: [{ id: "m1", title: "甲",
      createdAt: "2026-01-01T00:00:00Z",
      updatedAt: "2026-01-01T00:00:00Z",
      doc: [{ id: "m1-b0", type: "paragraph",
        children: [{ text: "正文" }] }] }],
    md: {}, html: {}, diag: [] };
  const qMan = { id: "x.queue", name: "QueueProbe",
    tools: ["notes_create", "notes_soft_delete",
      "queue_list", "queue_result"] };
  const qGrants = { read: true, write: true };
  const dQ = H.makeDispatcher(qSnap, qGrants, {});
  const enq = await dQ.call(qMan, "notes_create",
    { title: "排队篇SECRET-MARKER", blocks: [],
      idempotencyKey: "conf-q1",
      _queue: { ttlMs: 60000 } });
  const rawEntry = H.queueSnapshot()
    .find((e) => e.queueId === enq.queueId);
  check("队列参数封存不明文落盘",
    !!rawEntry && !!rawEntry.sealedArgs
    && !JSON.stringify(rawEntry)
        .includes("SECRET-MARKER")
    && rawEntry.owner === "x.queue");
  const listB = await dQ.call(manB, "queue_list", {});
  let crossCode = "ok";
  try {
    await dQ.call(manB, "queue_result",
      { queueId: enq.queueId });
  } catch (e) { crossCode = e.code; }
  check("队列 list/result 核 owner",
    !listB.items.some((i) => i.queueId === enq.queueId)
    && crossCode === "queue_not_found");
  const drained = await H.drainQueue({
    snapshot: qSnap, grants: qGrants,
    resolveManifest: (id) =>
      id === qMan.id ? qMan : null,
    hooks: { confirm: () => true } });
  const qResult = await dQ.call(qMan, "queue_result",
    { queueId: enq.queueId });
  check("队列排空真执行并回结果",
    drained.results.some((r) =>
      r.queueId === enq.queueId && r.status === "done")
    && drained.memos.some(
      (m) => m.title === "排队篇SECRET-MARKER")
    && qResult.status === "done"
    && !!qResult.result.targetId);
  // 破坏性：取消 fresh confirm 零写，确认才删。
  const enqDel = await dQ.call(qMan, "notes_soft_delete",
    { memoId: "m1", idempotencyKey: "conf-q2",
      _queue: true });
  const drainDeclined = await H.drainQueue({
    snapshot: qSnap, grants: qGrants,
    resolveManifest: () => qMan,
    hooks: { confirm: () => false } });
  check("队列破坏性取消 fresh confirm 零写",
    drainDeclined.results.some((r) =>
      r.queueId === enqDel.queueId
      && r.status === "failed"
      && r.code === "confirmation_declined")
    && !drainDeclined.memos
        .find((m) => m.id === "m1").deletedAt);
  const enqDel2 = await dQ.call(qMan,
    "notes_soft_delete",
    { memoId: "m1", idempotencyKey: "conf-q3",
      _queue: true });
  const drainAccepted = await H.drainQueue({
    snapshot: qSnap, grants: qGrants,
    resolveManifest: () => qMan,
    hooks: { confirm: () => true } });
  check("队列破坏性确认后执行",
    drainAccepted.results.some((r) =>
      r.queueId === enqDel2.queueId
      && r.status === "done")
    && !!drainAccepted.memos
        .find((m) => m.id === "m1").deletedAt);
  // 授权撤销后排空重核拒绝，不执行。
  const enqRevoked = await dQ.call(qMan, "notes_create",
    { title: "不应创建", blocks: [],
      idempotencyKey: "conf-q4", _queue: true });
  const drainRevoked = await H.drainQueue({
    snapshot: qSnap, grants: { read: true },
    resolveManifest: () => qMan,
    hooks: { confirm: () => true } });
  check("队列排空重核授权（撤销即拒）",
    drainRevoked.results.some((r) =>
      r.queueId === enqRevoked.queueId
      && r.status === "failed"
      && r.code === "scope_denied")
    && !drainRevoked.memos
        .some((m) => m.title === "不应创建"));
  // 超限回码不静默：export 内容 300KiB 在
  // exportBytes 内、超 resultBytes，插件面必回
  // plugin_result_too_large（不截断报成功）；
  // capabilities limits 暴露双上限供插件预判。
  const bigSnap = { memos: [{ id: "big", title: "大",
      createdAt: "2026-01-01T00:00:00Z",
      updatedAt: "2026-01-01T00:00:00Z", doc: [] }],
    md: { big: "x".repeat(300000) }, html: {}, diag: [] };
  const dBig = H.makeDispatcher(bigSnap,
    { read: true }, {});
  let bigCode = "ok";
  try {
    await dBig.call({ id: "x.big",
      tools: ["export_note"] }, "export_note",
      { id: "big", format: "md" });
  } catch (e) { bigCode = e.code; }
  const capLimits = H.capabilities(capMan,
    { read: true }, {}).limits;
  check("超限回码不静默截断 + limits 双上限暴露",
    bigCode === "plugin_result_too_large"
    && capLimits.exportBytes > capLimits.resultBytes
    && capLimits.confirmMaxMs === 180000
    && capLimits.confirmMaxPerRun > 0
    && capLimits.logMaxPerRun > 0);
  // 索引全字段对账：真条目全过，逐字段变异必
  // 点名（负对照覆盖 tools/icon/network/i18n）。
  const entry0 = index.plugins[0];
  const man0 = H.parsePackage(read(
    "bridge/plugins/examples/"
    + basename(entry0.url))).manifest;
  check("索引全字段对账真条目通过",
    H.indexEntryMismatch(entry0, man0).length === 0,
    H.indexEntryMismatch(entry0, man0).join(","));
  const mutations = [
    ["tools", { ...entry0,
      tools: [...entry0.tools, "notes_search"] }],
    ["icon", { ...entry0,
      icon: { ...entry0.icon, tint: "ops" } }],
    ["network", { ...entry0,
      network: ["evil.example.com"] }],
    ["author", { ...entry0, author: "别人" }],
    ["nameI18n", { ...entry0,
      nameI18n: { ...entry0.nameI18n,
        "zh-CN": "漂移" } }],
  ];
  const mutationFails = mutations.filter(
    ([field, mutated]) =>
      !H.indexEntryMismatch(mutated, man0)
        .includes(field));
  check("索引对账逐字段变异点名",
    mutationFails.length === 0,
    mutationFails.map(([f]) => f).join(","));
  // 安全面注册表静态扫描：六面登记齐，DOM 面
  // 标记在 panel/layers 在位，驱动钩子认
  // data-safety；删标记变异必红（负对照）。
  const panelSrc = read(
    "rust/apps/web/plugin-host/panel.js");
  const layersSrc = read(
    "rust/apps/web/src/editor/layers.rs");
  const pluginHostSrc = read(
    "rust/apps/web/src/plugin_host.rs");
  const scanSafety = (panel, layers, hook) => {
    const missing = [];
    for (const surf of H.SAFETY_SURFACES) {
      if (surf.kind === "native") continue;
      if (!panel.includes(surf.marker)
          && !layers.includes(surf.marker))
        missing.push(surf.id);
    }
    if (!hook.includes("[data-safety]"))
      missing.push("hook");
    return missing;
  };
  check("安全面注册表六面齐",
    H.SAFETY_SURFACES.length === 6
    && ["install", "pairing", "revoke", "config",
        "share", "confirm"].every((id) =>
      H.SAFETY_SURFACES.some((x) => x.id === id)));
  check("安全面标记静态扫描通过",
    scanSafety(panelSrc, layersSrc,
      pluginHostSrc).length === 0,
    scanSafety(panelSrc, layersSrc,
      pluginHostSrc).join(","));
  check("安全面扫描负对照删标记必红",
    scanSafety(
      panelSrc.replaceAll("moment.safety.config", ""),
      layersSrc, pluginHostSrc).includes("config")
    && scanSafety(panelSrc, layersSrc,
      pluginHostSrc.replaceAll("[data-safety]", ""))
        .includes("hook"));
}

// 批量打标签确认行为锁（2026-12-27 补确认）：
// 假宿主实跑插件本体，取消零写、确认才写；
// 负对照即取消路径本身（旧版无 confirm 直接
// 写会在此红）。
{
  const src = read(
    "bridge/plugins/examples/batch-tag.mplugin");
  const body = src.slice(src.indexOf("*/") + 2);
  const runBatch = (confirmOk) => {
    const writes = [];
    const items = [
      { id: "a", title: "甲", tags: [], docHash: "h1" },
      { id: "b", title: "乙", tags: ["x"], docHash: "h2" },
      { id: "c", title: "丙", tags: [], docHash: "h3" },
    ];
    const moment = {
      call: (tool, args) => {
        if (tool === "notes_list") return { items };
        writes.push([tool, args]);
        return {};
      },
      confirm: () => confirmOk,
      log: () => {},
    };
    globalThis.moment = moment;
    const out = eval(body);
    delete globalThis.moment;
    return { writes, out: JSON.parse(out) };
  };
  const declined = runBatch(false);
  check("批量打标签取消零写",
    declined.writes.length === 0
    && declined.out.declined === true
    && declined.out.planned === 2,
    JSON.stringify(declined.out));
  const accepted = runBatch(true);
  check("批量打标签确认后逐篇写",
    accepted.writes.length === 2
    && accepted.out.tagged === 2
    && accepted.out.skipped === 1,
    JSON.stringify(accepted.out));
}

console.log(failures === 0
  ? "conformance: ALL PASS"
  : `conformance: ${failures} FAIL`);
process.exit(failures === 0 ? 0 : 1);
