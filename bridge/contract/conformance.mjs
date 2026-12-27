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
import { createHash, createPublicKey, verify,
  generateKeyPairSync, sign } from "node:crypto";
import { spawnSync } from "node:child_process";
import { payload as signPayload }
  from "../plugins/sign-plugin.mjs";
import { existsSync, readFileSync } from "node:fs";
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

// 条目↔manifest 不一致判定单点（合成负对照
// 向量共用）：任一字段漂移点名。
function entryMismatches(entry, manifest) {
  const out = ["id", "name", "version", "apiVersion",
    "author", "publicKey"]
    .filter((f) => manifest[f] !== entry[f]);
  const setEq = (a, b) => JSON.stringify(
    [...(a || [])].sort())
    === JSON.stringify([...(b || [])].sort());
  if (!setEq(manifest.tools, entry.tools))
    out.push("tools");
  if (!setEq(manifest.uiDrive, entry.uiDrive))
    out.push("uiDrive");
  if (!setEq(manifest.network, entry.network))
    out.push("network");
  if (JSON.stringify(manifest.icon || null)
      !== JSON.stringify(entry.icon || null))
    out.push("icon");
  return out;
}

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
  const mismatched = entryMismatches(entry, manifest);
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


// ---------- 一期向量（2026-12-27 契约）----------
// Web 宿主实跑：host.js 直载（Node 全局
// crypto/atob/TextEncoder 在位），行为断言
// 带负对照，不锁文本。
eval(webSrc);
const H = globalThis.MomentPluginHost;
check("Web 宿主可直载且导出一期面",
  !!(H && H.capabilitiesFor && H.signaturePayload
    && H.utf8Slice));

// 签名组合：ui/net/icon 任一组合签名后 Web
// 验签必过，篡改任一段必拒（负对照）。
{
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const der = publicKey.export(
    { format: "der", type: "spki" });
  const pubB64 = der.subarray(der.length - 32)
    .toString("base64");
  const body = "\n(function(){return 1;})()";
  const combos = [
    ["plain", {}],
    ["ui", { uiDrive: ["tap"] }],
    ["net", { network: ["api.example.com"] }],
    ["icon", { icon: { symbol: "doc.text",
      tint: "ops" } }],
    ["all", { uiDrive: ["tap", "scroll"],
      network: ["api.example.com"],
      icon: { symbol: "doc.text", tint: "ops" } }],
  ];
  for (const [name, extra] of combos) {
    const manifest = { id: "x.combo", name: "combo",
      version: "1.0.0", apiVersion: "1.0",
      author: "t", tools: ["notes_list"],
      publicKey: pubB64, ...extra };
    manifest.signature = sign(null,
      signPayload(manifest, body), privateKey)
      .toString("base64");
    let okRun = true;
    try {
      await H.verifyPackage({ manifest, body });
    } catch (_) { okRun = false; }
    check(`签名组合 ${name} Web 验签过`, okRun);
    // 负对照：改 body 一字节 / 改声明段必拒
    let tamperBody = false;
    try {
      await H.verifyPackage(
        { manifest, body: body + " " });
    } catch (_) { tamperBody = true; }
    const forged = { ...manifest,
      network: ["evil.example.com"] };
    let tamperSeg = false;
    try {
      await H.verifyPackage({ manifest: forged, body });
    } catch (_) { tamperSeg = true; }
    check(`签名组合 ${name} 篡改负对照拒`,
      tamperBody && tamperSeg);
  }
  // iOS 载荷段静态对账（行为面在 Web/sign
  // 实跑，iOS 段缺失即红）
  const pluginSwift = read(
    "rust/apps/ios/app/MomentBridgePlugin.swift");
  check("iOS 签名载荷含 ui/net/icon 三段",
    pluginSwift.includes('"\\nui:"')
    && pluginSwift.includes('"\\nnet:"')
    && pluginSwift.includes('"\\nicon="'));
}

// capabilities 形状：Web 实跑 + iOS 键集对账
{
  const caps = H.capabilitiesFor(
    { id: "x.cap", tools: ["notes_list", "notes_create"],
      uiDrive: ["tap"] },
    { read: true, write: false, ops: false, ui: true });
  const required = ["apiVersion", "platform", "tools",
    "implementedTools", "timeoutSeconds", "maxCalls",
    "uiDrive", "limits", "features", "events",
    "queue", "data"];
  check("capabilities Web 键集齐",
    required.every((k) => k in caps),
    Object.keys(caps).join(","));
  check("capabilities Web 有效集认授权交集",
    JSON.stringify(caps.tools) === '["notes_list"]'
    && caps.uiDrive.length === 1
    && caps.limits.resultBytes === 262144
    && caps.features.data === true
    && caps.queue.enqueue === true);
  const hostSwift = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const missingIos = required.filter(
    (k) => !hostSwift.includes('"' + k + '":'));
  check("capabilities iOS 键集齐（缺面回 false/null）",
    missingIos.length === 0, missingIos.join(","));
  check("capabilities 上限双端同值",
    hostSwift.includes("maxResultBytes = 256 * 1024")
    && hostSwift.includes("timeoutSeconds: TimeInterval = 5")
    && hostSwift.includes("maxCallsPerRun = 200")
    && caps.timeoutSeconds === 5
    && caps.maxCalls === 200);
}

// entry mismatch 合成负对照：逐字段漂移点名
{
  const entry = { id: "x.e", name: "E", version: "1.0.0",
    apiVersion: "1.0", author: "t",
    tools: ["notes_list"], uiDrive: ["tap"],
    network: ["api.example.com"],
    icon: { symbol: "doc.text", tint: "ops" },
    publicKey: "pk" };
  const manifest = { ...entry };
  check("entry mismatch 同值零漂移",
    entryMismatches(entry, manifest).length === 0);
  for (const field of ["version", "tools", "uiDrive",
      "network", "icon", "publicKey"]) {
    const forged = { ...manifest,
      [field]: field === "icon"
        ? { symbol: "star", tint: "ops" }
        : Array.isArray(manifest[field])
          ? [...manifest[field], "notes_search"]
          : manifest[field] + "X" };
    check(`entry mismatch ${field} 漂移点名`,
      entryMismatches(entry, forged).includes(field));
  }
}

// batch 子声明 + queue/events owner + 分块 +
// 幂等：分发器行为向量（负对照内含）
{
  const snap = { memos: [{ id: "a", title: "甲",
      createdAt: "2026-01-01T00:00:00Z",
      updatedAt: "2026-01-01T00:00:00Z",
      doc: [{ id: "a-b0", type: "paragraph",
        children: [{ text: "正文" }] }] }],
    md: { a: "甲".repeat(200000) }, diag: [] };
  const grants = { read: true, write: true, ops: true };
  const man = { id: "x.vec",
    tools: H.REGISTRY.implemented };
  const other = { id: "x.other",
    tools: H.REGISTRY.implemented };
  const d = H.makeDispatcher(snap, grants, {});
  const codeOf = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  // batch 子声明：只声明 notes_batch 不扩权
  check("batch 子声明负对照 scope_denied",
    await codeOf(d.call(
      { id: "x.b", tools: ["notes_batch"] },
      "notes_batch", { idempotencyKey: "vec-b1",
        ops: [{ tool: "notes_create",
          arguments: { title: "越权" } }] }))
      === "scope_denied");
  check("batch 子声明齐备可跑",
    await codeOf(d.call(man, "notes_batch",
      { idempotencyKey: "vec-b2", ops: [
        { tool: "notes_create",
          arguments: { title: "合规" } }] })) === "ok");
  // events owner
  const sub = await d.call(man, "events_subscribe",
    { topics: ["notes.changed"] });
  const pollOther = await d.call(other, "events_poll",
    { subscriptionId: sub.subscriptionId, afterSeq: 0 });
  const unsubOther = await d.call(other,
    "events_unsubscribe",
    { subscriptionId: sub.subscriptionId });
  check("events owner 负对照（poll 空/unsub 不删）",
    pollOther.events.length === 0
    && unsubOther.removed === false);
  // queue owner
  const enq = await d.call(man, "notes_list",
    { _queue: true });
  check("queue owner 负对照（他人不可见）",
    enq.queued === true
    && await codeOf(d.call(other, "queue_result",
        { queueId: enq.queueId })) === "queue_not_found"
    && await codeOf(d.call(man, "queue_result",
        { queueId: enq.queueId })) === "ok");
  // export 分块重组 + 码点内偏移拒
  let joined = ""; let off = 0; let guard = 0;
  for (;;) {
    const c = await d.call(man, "export_note",
      { id: "a", offset: off, maxBytes: 32768 });
    joined += c.content;
    if (c.nextOffset === undefined) break;
    off = c.nextOffset;
    if (++guard > 40) break;
  }
  check("export 分块重组全集",
    joined === snap.md.a && guard > 1);
  check("export 码点内偏移负对照拒",
    await codeOf(d.call(man, "export_note",
      { id: "a", offset: 1, maxBytes: 32768 }))
      === "invalid_params");
  // 幂等回放/冲突/异工具
  const c1 = await d.call(man, "notes_create",
    { title: "幂等", idempotencyKey: "vec-idem",
      blocks: [] });
  const c2 = await d.call(man, "notes_create",
    { title: "幂等", idempotencyKey: "vec-idem",
      blocks: [] });
  check("幂等同参回放首次结果",
    c2.idempotentReplay === true
    && c2.targetId === c1.targetId);
  check("幂等异参冲突负对照",
    await codeOf(d.call(man, "notes_create",
      { title: "异参", idempotencyKey: "vec-idem",
        blocks: [] })) === "idempotency_conflict");
  check("幂等异工具同键不干扰",
    await codeOf(d.call(man, "settings_set_toggle",
      { key: "diagAutodel", value: true,
        idempotencyKey: "vec-idem" })) === "ok");
}

// sign-plugin 私钥不经 argv（负对照：argv 带
// 密钥拒绝且不回显）
{
  const secret = "SECRETKEYMUSTNOTECHO";
  const r = spawnSync(process.execPath,
    [join(ROOT, "bridge/plugins/sign-plugin.mjs"),
     "sign", "x.mplugin", secret],
    { encoding: "utf8" });
  check("sign-plugin argv 私钥拒绝不回显",
    r.status === 2
    && !(r.stderr || "").includes(secret)
    && (r.stderr || "").includes("argv"));
}

// 探针/登记漂移销账：探针不读旧后缀示例、
// WEB-HOST 不写死过期断言数
{
  const probe = read("tests/probe_web_plugin_host.mjs");
  check("探针示例读 .mplugin（旧后缀只作兼容负测）",
    !/readFileSync\(\s*'bridge\/plugins\/examples\/[^']*\.moment-plugin\.js'/
      .test(probe)
    && probe.includes("tag-audit.mplugin"));
  const webHost = read("bridge/contract/WEB-HOST.md");
  check("WEB-HOST 无过期 32/32 登记",
    !webHost.includes("32/32"));
}

console.log(failures === 0
  ? "conformance: ALL PASS"
  : `conformance: ${failures} FAIL`);
process.exit(failures === 0 ? 0 : 1);
