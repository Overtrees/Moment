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

// ---------- 一致共享行为锁（2026-12-27）----------
// 静态集对账之外，Web 宿主实跑行为：验签全件、
// 解析负对照、分发门序回码、两段（含批量删
// 块）、队列语义、有效集交集。iOS 侧同口径以
// 集/常量对账钉（safeLimited/twoStage/dataWrite
// 三集、限额、apiVersion、moment 面键集）。
{
  const iosSafe = new Set(
    swiftSet(toolsSrc, "safeLimitedTools"));
  const iosTwoStage = new Set(
    swiftSet(toolsSrc, "twoStageTools"));
  // dataWriteTools = writeScopeTools ∪ 四件字面
  const dwSeg = toolsSrc.split(
    "static let dataWriteTools")[1].split("])")[0];
  const iosDataWrite = new Set([...iosWrite,
    ...[...dwSeg.matchAll(/"([a-z0-9_]+)"/g)]
      .map((m) => m[1])]);
  checkSetEq("safeLimited 集 iOS == Web", iosSafe,
    webSet("safeLimited"), "iOS", "Web");
  checkSetEq("twoStage 集 iOS == Web", iosTwoStage,
    webSet("twoStage"), "iOS", "Web");
  checkSetEq("dataWrite 集 iOS == Web", iosDataWrite,
    webSet("dataWrite"), "iOS", "Web");

  const hostSwift = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const pluginSwift = read(
    "rust/apps/ios/app/MomentBridgePlugin.swift");
  const num = (src, re) => Number(src.match(re)?.[1]);
  const evalBytes = (s) => s.split("*")
    .map((x) => Number(x.trim()))
    .reduce((a, b) => a * b, 1);
  const iosTimeout = num(hostSwift,
    /timeoutSeconds: TimeInterval = (\d+)/);
  const iosMaxCalls = num(hostSwift,
    /maxCallsPerRun = (\d+)/);
  const iosResultBytes = evalBytes(hostSwift.match(
    /maxResultBytes = ([\d *]+)/)[1]);
  const iosSourceBytes = evalBytes(pluginSwift.match(
    /maxSourceBytes = ([\d *]+)/)[1]);
  const iosApi = pluginSwift.match(
    /hostApiVersion = "([^"]+)"/)[1];
  // Web 宿主实载（内存账回落，无 localStorage）
  (0, eval)(webSrc);
  const H = globalThis.MomentPluginHost;
  check("限额 timeout/maxCalls iOS == Web",
    H.LIMITS.timeoutMs === iosTimeout * 1000
    && H.LIMITS.maxCalls === iosMaxCalls,
    `${iosTimeout}s/${iosMaxCalls}`);
  check("限额 script/result 字节 iOS == Web",
    H.LIMITS.scriptBytes === iosSourceBytes
    && H.LIMITS.resultBytes === iosResultBytes,
    `${iosSourceBytes}/${iosResultBytes}`);
  check("apiVersion/protocolVersion iOS == Web",
    H.REGISTRY.apiVersion === iosApi
    && H.REGISTRY.protocolVersion === iosProtoVer,
    `${iosApi}/${iosProtoVer}`);
  // 配额常量在存储层（MomentBridgePlugin），
  // 宿主沙箱文件恒无 FS 原语（CC304）。
  const iosDataQuota = num(pluginSwift,
    /static let quotaBytes = (\d+)/);
  const iosDataKeys = num(pluginSwift,
    /static let maxKeys = (\d+)/);
  const iosDataValue = num(pluginSwift,
    /static let valueBytes = (\d+)/);
  check("moment.data 配额 iOS == Web",
    H.DATA_LIMITS.quotaBytes === iosDataQuota
    && H.DATA_LIMITS.maxKeys === iosDataKeys
    && H.DATA_LIMITS.valueBytes === iosDataValue,
    `${iosDataQuota}/${iosDataKeys}/${iosDataValue}`);
  // moment 面键集双端同面（call/log/confirm/
  // capabilities/ui/data；ui 三件、data 四件）
  for (const key of ["call", "log", "confirm",
      "capabilities", "ui", "data"]) {
    check(`moment.${key} 双端在位`,
      hostSwift.includes(key + ": function")
      && webSrc.includes(key + "(")
      || (key === "ui" || key === "data")
        && hostSwift.includes(key + ": Object.freeze")
        && webSrc.includes(key + ":Object.freeze"));
  }
  for (const key of ["tap", "scroll", "input",
      "get", "set", "delete", "keys"]) {
    check(`moment 子面 ${key} 双端在位`,
      hostSwift.includes(key + ": function")
      && webSrc.includes(key + "("));
  }

  // Web 验签实跑索引全件（带 icon/network 段
  // 载荷；旧 Web 载荷缺段全件必拒为负对照血统）
  let verified = 0;
  for (const entry of index.plugins || []) {
    const rel = "bridge/plugins/examples/"
      + basename(entry.url || "");
    if (!existsSync(join(ROOT, rel))) continue;
    const pkg = H.parsePackage(read(rel));
    await H.verifyPackage(pkg);
    verified++;
  }
  check("Web 验签索引全件通过",
    verified === (index.plugins || []).length,
    `${verified} 件`);
  // 篡改正文一字节必拒；未签名回 required
  const sample = read(
    "bridge/plugins/examples/batch-tag.mplugin");
  const tampered = H.parsePackage(sample + "\n//x");
  let code = "";
  try { await H.verifyPackage(tampered); }
  catch (e) { code = e.code; }
  check("Web 验签篡改必拒",
    code === "plugin_signature_invalid", code);
  const unsignedSrc = sample.replace(
    /"publicKey":\s*"[^"]*"/, '"publicKey": ""')
    .replace(/"signature":\s*"[^"]*"/,
      '"signature": ""');
  code = "";
  try {
    await H.verifyPackage(H.parsePackage(unsignedSrc));
  } catch (e) { code = e.code; }
  check("Web 未签名回 plugin_signature_required",
    code === "plugin_signature_required", code);
  // 解析负对照（与 iOS parser 同回码）
  const parseCode = (mutate) => {
    try { H.parsePackage(mutate(sample)); return ""; }
    catch (e) { return e.code; }
  };
  check("解析 apiVersion 主版本不符拒",
    parseCode((s) => s.replace(
      /"apiVersion":\s*"1\.0"/,
      '"apiVersion": "2.0"'))
      === "plugin_api_incompatible");
  check("解析 network 域坏形态拒",
    parseCode((s) => s.replace(
      /"tools":/, '"network": ["Bad_Domain"], "tools":'))
      === "invalid_params");
  check("解析 icon 半声明拒",
    parseCode((s) => s.replace(
      /"tint":\s*"[a-z]+"/, '"tint": ""'))
      === "invalid_params");
  check("解析 id 路径字符拒",
    parseCode((s) => s.replace(
      /"id":\s*"[^"]*"/, '"id": "../x"'))
      === "invalid_params");
  check("解析 version 非 semver 拒",
    parseCode((s) => s.replace(
      /"version":\s*"[^"]*"/, '"version": "1.0"'))
      === "invalid_params");
  check("解析空正文拒",
    parseCode((s) => s.slice(0, s.indexOf("*/") + 2))
      === "invalid_params");

  // 有效集 = 声明 ∩ 授权（read 亦须授、测试
  // 专用永不入集）
  const effManifest = { tools: ["notes_list",
    "notes_create", "notes_delete_permanent",
    "uitest_run"] };
  check("有效集 read 未授剔 read 层（层门独立）",
    JSON.stringify(H.effectiveTools(effManifest,
      { read: false, write: true, ops: true }))
      === JSON.stringify(["notes_create",
        "notes_delete_permanent"]));
  check("有效集交集且剔测试专用",
    JSON.stringify(H.effectiveTools(effManifest,
      { read: true, write: true, ops: false }))
      === JSON.stringify(
        ["notes_create", "notes_list"]));

  // 分发门序回码（声明→未知→测试面→安全模式
  // →层授权→两段），负对照逐门
  const memo = { id: "m1", title: "甲",
    createdAt: 1, updatedAt: 1,
    doc: [{ id: "b1", type: "paragraph",
      children: [{ text: "正文" }] }] };
  const snap = () => ({ memos: [structuredClone(memo)],
    md: {}, html: {}, diag: [] });
  const hooks = { confirm: async () => true,
    log: () => {}, onCall: () => {} };
  const callCode = async (manifest, grants, tool,
      args = {}, snapshot = snap()) => {
    const d = H.makeDispatcher(snapshot, grants, hooks);
    try {
      const out = await d.call(manifest, tool, args);
      return { out };
    } catch (e) { return { code: e.code }; }
  };
  const allGrants = { read: true, write: true,
    ops: true, ui: false };
  check("门 未声明 scope_denied",
    (await callCode({ tools: [] }, allGrants,
      "notes_list")).code === "scope_denied");
  check("门 未声明未知工具仍 scope_denied（宿主门先行）",
    (await callCode({ tools: [] }, allGrants,
      "nope_tool")).code === "scope_denied");
  check("门 已声明未知工具 unknown_tool",
    (await callCode({ tools: ["nope_tool"] },
      allGrants, "nope_tool")).code === "unknown_tool");
  check("门 测试专用 bridge_tests_disabled",
    (await callCode({ tools: ["uitest_run"] },
      allGrants, "uitest_run")).code
      === "bridge_tests_disabled");
  check("门 read 未授 scope_denied",
    (await callCode({ tools: ["notes_list"] },
      { read: false, write: true, ops: true },
      "notes_list")).code === "scope_denied");
  check("门 write 未授 scope_denied",
    (await callCode({ tools: ["notes_create"] },
      { read: true, write: false, ops: false },
      "notes_create", { title: "x" })).code
      === "scope_denied");
  const safeSnap = snap();
  safeSnap.rescue = { safeMode: true };
  check("门 安全模式集外 safe_mode_limited",
    (await callCode({ tools: ["notes_list"] },
      allGrants, "notes_list", {}, safeSnap)).code
      === "safe_mode_limited");
  check("门 安全模式集内放行",
    !!(await callCode({ tools: ["bridge_status"] },
      allGrants, "bridge_status", {}, safeSnap)).out);
  const roSnap = snap();
  roSnap.rescue = { readOnly: true };
  check("门 只读打开态数据写 read_only_mode",
    (await callCode({ tools: ["notes_create"] },
      allGrants, "notes_create", { title: "x" },
      roSnap)).code === "read_only_mode");
  // 两段：高危缺令牌必拒、dryRun 令牌执行通、
  // 令牌复用必拒；批量含删块同门（旧 Web 绕过
  // 为负对照血统）
  {
    const d = H.makeDispatcher(snap(), allGrants, hooks);
    const man = { tools: ["notes_delete_permanent",
      "notes_batch"] };
    let c = "";
    try {
      await d.call(man, "notes_delete_permanent",
        { memoId: "m1" });
    } catch (e) { c = e.code; }
    check("两段 高危缺令牌 confirmation_required",
      c === "confirmation_required", c);
    const dry = await d.call(man,
      "notes_delete_permanent",
      { memoId: "m1", dryRun: true });
    check("两段 dryRun 回令牌",
      dry.dryRun === true && !!dry.actionToken);
    // 首执行过两段门后由 handler 参数门拒
    // （invalid_params）亦消费令牌；复用必拒。
    try {
      await d.call(man, "notes_delete_permanent",
        { memoId: "m1",
          actionToken: dry.actionToken });
    } catch (_) { /* handler 门 */ }
    c = "";
    try {
      await d.call(man, "notes_delete_permanent",
        { memoId: "m1",
          actionToken: dry.actionToken });
    } catch (e) { c = e.code; }
    check("两段 令牌复用必拒",
      c === "confirmation_required", c);
    c = "";
    try {
      await d.call(man, "notes_batch", {
        idempotencyKey: "k1",
        ops: [{ tool: "editor_delete_block",
          arguments: { memoId: "m1",
            blockId: "b1" } }] });
    } catch (e) { c = e.code; }
    check("两段 批量含删块缺令牌必拒",
      c === "confirmation_required", c);
  }
  // 队列语义：入队回执/TTL 钳制/未知回码/
  // queue_result 未知 queue_not_found
  {
    const d = H.makeDispatcher(snap(), allGrants, hooks);
    const man = { tools: ["notes_list",
      "queue_list", "queue_result"] };
    const q = await d.call(man, "notes_list",
      { _queue: { ttlMs: 1 } });
    check("队列 入队回执+TTL 下钳",
      q.queued === true && !!q.queueId
      && q.expiresAt - q.enqueuedAt
        === H.QUEUE_LIMITS.ttlMinMs,
      JSON.stringify(q));
    const list = await d.call(man, "queue_list", {});
    check("队列 queue_list 见 pending",
      list.items.some((i) => i.queueId === q.queueId
        && i.status === "pending"));
    check("队列 queue_result 未知 queue_not_found",
      (await callCode(man, allGrants, "queue_result",
        { queueId: "nope" })).code
        === "queue_not_found");
    let c = "";
    try { d.enqueue("nope_tool", {}); }
    catch (e) { c = e.code; }
    check("队列 未知工具 unknown_tool",
      c === "unknown_tool", c);
  }
  // 队列限额 relay == Web（pending/条目/TTL）
  {
    const relayNum = (name) => {
      const m = workerSrc.match(new RegExp(
        "const " + name + " = ([^;]+);"));
      return Function("return " + m[1])();
    };
    check("队列限额 relay == Web",
      H.QUEUE_LIMITS.pendingMax
        === relayNum("QUEUE_PENDING_MAX")
      && H.QUEUE_LIMITS.entriesMax
        === relayNum("QUEUE_ENTRIES_MAX")
      && H.QUEUE_LIMITS.ttlDefaultMs
        === relayNum("QUEUE_TTL_DEFAULT_MS")
      && H.QUEUE_LIMITS.ttlMinMs
        === relayNum("QUEUE_TTL_MIN_MS")
      && H.QUEUE_LIMITS.ttlMaxMs
        === relayNum("QUEUE_TTL_MAX_MS"));
  }
  // moment.data 行为（Web 面；iOS 同配额常量
  // 对账在上，行为待模拟器/真机）
  {
    const d = H.makeDispatcher(snap(), allGrants, hooks);
    const man = { id: "conf.data", tools: [] };
    d.data(man, "set", "k", { v: 1 });
    check("data get/keys 往返",
      d.data(man, "get", "k").v === 1
      && d.data(man, "keys").includes("k"));
    let c = "";
    try {
      d.data(man, "set", "big",
        "x".repeat(H.DATA_LIMITS.valueBytes));
    } catch (e) { c = e.code; }
    check("data 单值超限 plugin_data_quota_exceeded",
      c === "plugin_data_quota_exceeded", c);
    check("data delete 回执",
      d.data(man, "delete", "k").deleted === true);
    H.clearPluginData("conf.data");
  }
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
