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
import { payload as signPayload,
  verifySignature as signVerify,
  validateCardLayout as signValidateCardLayout,
  validateThemeLayout as signValidateThemeLayout,
  validateNoteCardLayout
    as signValidateNoteCardLayout,
  validateExportTheme as signValidateExportTheme,
  validateIconPack as signValidateIconPack,
  validateBlockLayout as signValidateBlockLayout,
  validateWidget as signValidateWidget,
  validatePreview as signValidatePreview,
  validateConfigLayout as signValidateLayout,
  layoutCanonical as signLayoutCanonical,
  validatePhase3 as signValidatePhase3,
  phase3Canonical as signPhase3Canonical }
  from "../plugins/sign-plugin.mjs";
import { visibleCommands as p3Visible,
  triggerRunId as p3RunId,
  indexEntry as p3IndexEntry,
  permissionDiff as p3PermissionDiff }
  from "../plugins/phase3-host.mjs";
import { validateNetDeclaration,
  canonicalNetSegment } from "./net-contract.mjs";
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
const toolsSrc = read("rust/apps/ios/app/MomentBridgeTools.swift")
  + read("rust/apps/ios/app/MomentBridgeToolSets.swift");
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
// 宿主专属集双端对账（plugins_list/
// plugin_config_get 插件不可声明）。
const iosHostOnly = new Set(
  [...read("rust/apps/ios/app/MomentBridgeCrypto.swift")
    .match(/hostOnlyTools: Set<String> = \[([^\]]*)\]/)[1]
    .matchAll(/"([a-z0-9_]+)"/g)].map((x) => x[1]));
checkSetEq("hostOnly 集 iOS == Web",
  iosHostOnly, webSet("hostOnly"), "iOS", "Web");
checkSubset("hostOnly 集 ⊆ 工具清单",
  iosHostOnly, iosSet, "hostOnly", "清单");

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
  if (!setEq(manifest.share, entry.share))
    out.push("share");
  if (JSON.stringify(manifest.icon || null)
      !== JSON.stringify(entry.icon || null))
    out.push("icon");
  // net 条目对账认规范段（与双端宿主同式：
  // 条目缺 net 而 manifest 声明即漂移）。
  const netSegOf = (x) => {
    const decl = validateNetDeclaration(x || {});
    return decl.ok
      ? canonicalNetSegment(decl.entries)
      : "invalid";
  };
  if (netSegOf(entry) !== netSegOf(manifest))
    out.push("net");
  // config 条目镜像在位时认规范形对账（含
  // min/max/placeholder 段）；条目不承载
  // config 时不冒充漂移（宿主不认条目侧）。
  if (entry.config !== undefined
      && configCanonical(entry.config || [])
        !== configCanonical(manifest.config || []))
    out.push("config");
  // configLayout 条目镜像认规范 JSON 对账
  // （键序无关、数组保序；一侧缺席即漂移，
  // publish 镜像面已同步产出）。
  const layoutOf = (x) => x.configLayout
    === undefined ? null
    : signLayoutCanonical(x.configLayout);
  if (layoutOf(entry) !== layoutOf(manifest))
    out.push("configLayout");
  // cardLayout 条目镜像同式对账（样式/预览
  // 样本声明随索引独立发布，一侧缺席即漂移；
  // publish 镜像面已同步产出）。
  const cardOf = (x) => x.cardLayout
    === undefined ? null
    : signLayoutCanonical(x.cardLayout);
  if (cardOf(entry) !== cardOf(manifest))
    out.push("cardLayout");
  // themeLayout 条目镜像同式对账（一侧缺席
  // 即漂移；publish 镜像面已同步产出）。
  const themeOf = (x) => x.themeLayout
    === undefined ? null
    : signLayoutCanonical(x.themeLayout);
  if (themeOf(entry) !== themeOf(manifest))
    out.push("themeLayout");
  // noteCardLayout 条目镜像同式对账（首页
  // 笔记卡样式随索引独立发布，一侧缺席即
  // 漂移）。
  const noteCardOf = (x) => x.noteCardLayout
    === undefined ? null
    : signLayoutCanonical(x.noteCardLayout);
  if (noteCardOf(entry) !== noteCardOf(manifest))
    out.push("noteCardLayout");
  // exportTheme 条目镜像同式对账（一侧缺席
  // 即漂移；publish 镜像面已同步产出）。
  const exportThemeOf = (x) => x.exportTheme
    === undefined ? null
    : signLayoutCanonical(x.exportTheme);
  if (exportThemeOf(entry) !== exportThemeOf(manifest))
    out.push("exportTheme");
  // iconPack 条目镜像同式对账（图标槽位声明
  // 随索引独立发布，一侧缺席即漂移；publish
  // 镜像面已同步产出）。
  const iconPackOf = (x) => x.iconPack
    === undefined ? null
    : signLayoutCanonical(x.iconPack);
  if (iconPackOf(entry) !== iconPackOf(manifest))
    out.push("iconPack");
  // blockLayout 条目镜像同式对账（块样式声明
  // 随索引独立发布，一侧缺席即漂移）。
  const blockOf = (x) => x.blockLayout
    === undefined ? null
    : signLayoutCanonical(x.blockLayout);
  if (blockOf(entry) !== blockOf(manifest))
    out.push("blockLayout");
  // liveOps 条目镜像同式对账（岛面声明随
  // 索引独立发布，一侧缺席即漂移）。
  const liveOf = (x) => x.liveOps
    === undefined ? null
    : signLayoutCanonical(x.liveOps);
  if (liveOf(entry) !== liveOf(manifest))
    out.push("liveOps");
  const prevOf = (x) => x.preview
    === undefined ? null
    : signLayoutCanonical(x.preview);
  if (prevOf(entry) !== prevOf(manifest))
    out.push("preview");
  const widOf = (x) => x.widget
    === undefined ? null
    : signLayoutCanonical(x.widget);
  if (widOf(entry) !== widOf(manifest))
    out.push("widget");
  // 三期声明对账认规范形（条目侧不承载
  // config，只查槽名形态）。
  const rowsOf = (x, prefix, isEntry) => {
    try {
      return signPhase3Canonical(
        signValidatePhase3(x,
          isEntry ? { indexEntry: true } : null))
        .split("\n")
        .filter((r) => r.startsWith(prefix))
        .join("\n");
    } catch (_) { return null; }
  };
  if (rowsOf(entry, "cmd|", true)
      !== rowsOf(manifest, "cmd|", false))
    out.push("contributes");
  if (rowsOf(entry, "trg|", true)
      !== rowsOf(manifest, "trg|", false))
    out.push("triggers");
  if (rowsOf(entry, "ai|", true)
      !== rowsOf(manifest, "ai|", false))
    out.push("ai");
  return out;
}

// ---------- config 契约（二期本段）----------
// manifest 可选 config 声明的规范形与签名载荷
// cfg 段，与双端宿主同式（规格真源
// docs/HOST-API-UPGRADE.md §4.1、
// bridge/contract/WEB-HOST.md 配置契约节）：
// 字段按 key 排序，行
// key|type|label|1/0|options(\u001f 连接或 -)|
// default 在位回 =规范值、缺省回 -（防
// text default "-" 与缺省撞形），\n 连接后
// sha256 小写
// hex；载荷 net 段后、icon 段前追加
// \ncfg:<hex>（段序 ui/net/share/cfg/cfgL/att/
// p3/icon/net2）。
// config 缺省或空数组不占位，
// 存量包载荷逐字节不变。default 规范值：
// text/select 原文、number 最短十进制、
// boolean true/false；secret 禁带 default
// （校验在宿主解析面，本函数只做规范形）。
// 可选 min/max/placeholder（2026-12-28）任一
// 在位行尾追加 |min=<n或->|max=<n或->|
// ph=<text或-> 三段齐追加，全缺省行与旧
// 规范形逐字节一致。
function configCanonical(config) {
  const rows = [...config]
    .sort((a, b) => (a.key < b.key ? -1 : 1))
    .map((item) => [
      item.key, item.type, item.label,
      item.required ? "1" : "0",
      item.type === "select"
        ? item.options.join("\u001f") : "-",
      item.default === undefined
        ? "-" : "=" + String(item.default),
      ...(item.min === undefined
          && item.max === undefined
          && item.placeholder === undefined
        ? [] : [
          "min=" + (item.min === undefined
            ? "-" : String(item.min)),
          "max=" + (item.max === undefined
            ? "-" : String(item.max)),
          "ph=" + (item.placeholder === undefined
            ? "-" : item.placeholder)]),
    ].join("|"));
  return rows.join("\n");
}
function configHash(config) {
  return createHash("sha256")
    .update(configCanonical(config), "utf8")
    .digest("hex");
}
// 三期声明规范形（conformance 自有式，与
// 双端/作者工具逐字节对账在三期向量块）：
// cmd/trg/ai 行，集合排序 \u001f 连接、
// 缺省 -、按 id 排序，sha256 进 p3 段
// （cfg 后、icon 前）；全缺省不占位。
function phase3Canonical(manifest) {
  const rows = [];
  const cmds = [...((manifest.contributes || {})
    .commands || [])]
    .sort((a, b) => (a.id < b.id ? -1 : 1));
  for (const c of cmds)
    rows.push(["cmd", c.id, c.title,
      [...c.placements].sort().join("\u001f"),
      c.icon || "-",
      (c.keywords || []).length
        ? [...c.keywords].sort().join("\u001f")
        : "-"].join("|"));
  const trgs = [...(manifest.triggers || [])]
    .sort((a, b) => (a.id < b.id ? -1 : 1));
  for (const t of trgs)
    rows.push(["trg", t.id, t.kind,
      t.commandId || "-",
      t.confirmPolicy || "defer",
      t.everyMinutes ? String(t.everyMinutes)
        : "-",
      t.dailyAt || "-", t.topic || "-"]
      .join("|"));
  if (manifest.ai) {
    const a = manifest.ai;
    rows.push(["ai",
      [...a.modes].sort().join("\u001f"),
      a.credentialSlot || "-", a.host || "-",
      a.model || "-"].join("|"));
  }
  return rows.join("\n");
}
function p3Segment(manifest) {
  const rows = phase3Canonical(manifest);
  return rows ? "\np3:" + createHash("sha256")
    .update(rows, "utf8").digest("hex") : "";
}
function cfgSegment(manifest) {
  return (manifest.config || []).length
    ? "\ncfg:" + configHash(manifest.config) : "";
}
// configLayout 骨架段（conformance 自有式，
// 与作者工具逐字节对账在骨架向量块）：
// cfg 后追加 \ncfgL:<sha256(规范 JSON)>，
// 规范 JSON 递归键排序、数组保序、无空格；
// collapsed:false 与缺省同形（规范化先行
// 剥除），缺省不占位。严格校验认作者工具
// validateConfigLayout（工具严），宿主
// 渲染宽容降级不在本段判定。
function layoutCanonicalOwn(value) {
  if (Array.isArray(value))
    return "[" + value.map(layoutCanonicalOwn)
      .join(",") + "]";
  if (value && typeof value === "object")
    return "{" + Object.keys(value).sort()
      .map((k) => JSON.stringify(k) + ":"
        + layoutCanonicalOwn(value[k]))
      .join(",") + "}";
  return JSON.stringify(value);
}
function cfgLayoutSegment(manifest) {
  const layout = manifest.configLayout;
  if (!layout) return "";
  const normalized = { ...layout,
    sections: (layout.sections || []).map((s) => {
      const { collapsed, ...rest } = s;
      return collapsed === true
        ? { ...rest, collapsed: true } : rest;
    }) };
  return "\ncfgL:" + createHash("sha256")
    .update(layoutCanonicalOwn(normalized),
      "utf8").digest("hex");
}
// conformance 自有载荷式（索引验签与 config
// 向量共用；与作者工具 sign-plugin.mjs 载荷
// 逐字节对账在 config 向量块）。全载荷含
// cfgL，signature 认此（单签口径见
// sign-plugin 头）。
function contractPayload(manifest, body) {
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
    + cfgSegment(manifest)
    + cfgLayoutSegment(manifest)
    + (manifest.cardLayout
      ? "\ncardL:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.cardLayout),
            "utf8").digest("hex")
      : "")
    + (manifest.themeLayout
      ? "\nthemeL:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.themeLayout),
            "utf8").digest("hex")
      : "")
    + (manifest.noteCardLayout
      ? "\nnoteL:" + createHash("sha256")
          .update(layoutCanonicalOwn(
            manifest.noteCardLayout),
            "utf8").digest("hex")
      : "")
    + (manifest.exportTheme
      ? "\nexpT:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.exportTheme),
            "utf8").digest("hex")
      : "")
    + (manifest.iconPack
      ? "\niconP:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.iconPack),
            "utf8").digest("hex")
      : "")
    + (manifest.blockLayout
      ? "\nblockL:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.blockLayout),
            "utf8").digest("hex")
      : "")
    + (manifest.liveOps
      ? "\nlive:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.liveOps),
            "utf8").digest("hex")
      : "")
    + (manifest.preview
      ? "\nprev:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.preview),
            "utf8").digest("hex")
      : "")
    + (manifest.widget
      ? "\nwid:" + createHash("sha256")
          .update(layoutCanonicalOwn(manifest.widget),
            "utf8").digest("hex")
      : "")
    + (manifest.attachments === true
      ? "\natt:1" : "")
    + p3Segment(manifest)
    + (manifest.icon
      ? "\nicon=" + manifest.icon.symbol + ":"
          + manifest.icon.tint
      : "")
    + canonicalNetSegment(
        validateNetDeclaration(manifest).entries)
    + "\n";
  return Buffer.concat([
    Buffer.from(head, "utf8"),
    Buffer.from(body, "utf8")]);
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
  // uiDrive 第四层声明值域（tap/scroll/input/
  // compose 子集，未知能力拒绝；与宿主解析
  // 同口径）。
  const uiDeclared = new Set(entry.uiDrive || []);
  checkSubset(`${tag} uiDrive ⊆ tap/scroll/input/compose`,
    uiDeclared,
    new Set(["tap", "scroll", "input", "compose"]),
    "uiDrive", "能力集");
  // minHost 宿主能力门（2026-12-28 独立发布
  // 口径）：标门件 apiVersion 须 ≥ minHost，
  // 门形态 \d+.\d+；无门不判（旧件照跑）。
  if (entry.minHost !== undefined) {
    const ver = (v) => String(v || "").split(".")
      .map((x) => parseInt(x, 10) || 0);
    const [a1, a2] = ver(entry.apiVersion);
    const [m1, m2] = ver(entry.minHost);
    check(`${tag} minHost 门形态与 apiVersion 同账`,
      /^\d+\.\d+$/.test(entry.minHost)
      && (a1 > m1 || (a1 === m1 && a2 >= m2)),
      `minHost=${entry.minHost} apiVersion=${entry.apiVersion}`);
  }

  // network 域白名单值域（小写域名形态，
  // 与宿主解析同口径）。
  // share 声明值域（text/url 子集无重复，
  // 与宿主解析同口径）。
  check(`${tag} share 声明值域`,
    (entry.share || []).every((k) =>
      ["text", "url"].includes(k))
    && new Set(entry.share || []).size
      === (entry.share || []).length,
    JSON.stringify(entry.share || []));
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
    "ネットワーク代理", "네트워크 프록시",
    // 2026-12-28 描述全面用户向后扩锁：开发术语
    // 与模糊说法（回码/决策行/幂等/骨架/种子/
    // 字符集/新鲜度/暂不/待逐）回潮即 FAIL。
    "回码", "決策行", "决策行", "幂等", "冪等",
    "骨架", "落点", "落點", "种子", "種子",
    "字符集", "新鲜度", "新鮮度", "摘要面",
    "块面", "塊面", "孤儿嫌疑", "孤兒嫌疑",
    "暂不", "暫不", "待逐", "idempotent",
    "charset", "seed-based"];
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

  const pub = createPublicKey({
    key: Buffer.concat([
      Buffer.from("302a300506032b6570032100", "hex"),
      Buffer.from(manifest.publicKey, "base64"),
    ]),
    format: "der", type: "spki",
  });
  // 单签全件判定：signature 认全载荷（含
  // cfgL）；残留第二签名段拒。作者工具判定
  // 单点同判（防三式漂移）。
  const sigOk = (data, b64) => !!b64
    && verify(null, data, pub,
      Buffer.from(b64, "base64"));
  check(`${tag} Ed25519 单签验签`,
    sigOk(contractPayload(manifest, body),
        manifest.signature)
    && !manifest.signatureV2
    && signVerify(manifest, body),
    "全载荷单签");
}

// Web 宿主实跑（2026-12-27 宿主 API 一期）：
// 直接加载 host.js 本体，验签函数验全部示例包
// （带 icon/network 段载荷与 iOS 逐字同义）、
// 篡改负对照、capabilities 形状、read 门。
// 负对照：改 icon tint / 加 network 域 / 改正文
// 一字节，Web 验签必拒（漏段实现会在此红）。
{
  // config.js/net.js 先于 host.js 装载（同
  // 生产 plugin_host.rs 懒加载序），
  // features.config 认模块在位，net 声明
  // 解析认 net.js 单源（缺席 fail-closed，
  // 带 net 声明的官方天气包须先载 net.js）。
  (0, eval)(read(
    "rust/apps/web/plugin-host/config.js"));
  (0, eval)(read(
    "rust/apps/web/plugin-host/net.js"));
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
    "bridge/plugins/examples/tag-audit.mplugin");
  const tamperCode = async (src) => {
    try {
      await H.verifyPackage(H.parsePackage(src));
      return "ok";
    } catch (e) { return e.code; }
  };
  check("Web 验签负对照 icon 篡改必拒",
    await tamperCode(sample.replace(
      '"tint":"ops"', '"tint":"create"'))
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
    && caps.features.config === true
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
  // 回读序列化口径（锁 [410]）：iOS execute
  // 单点 isString 原文/其余 JSON.stringify、
  // 不可序列化同码、runPayload parseAny 全
  // 顶层；Web Worker 同码判。负对照：
  // value.toString() 无条件回潮即红（只许
  // isString 分支一处）。
  const iosHost = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const iosExec = iosHost.split("func execute()")[1]
    .split("private func injectMoment")[0];
  const iosTools = read(
    "rust/apps/ios/app/MomentBridgePluginTools.swift");
  const iosProto = read(
    "rust/apps/ios/app/MomentBridgeProtocol.swift");
  const webHost = read(
    "rust/apps/web/plugin-host/host.js");
  check("回读序列化单点/不可序列化同码/parseAny",
    iosExec.includes("value.isString")
    && iosExec.includes('"stringify"')
    && iosExec.includes(
      "plugin_result_unserializable")
    && iosExec.split("value.toString()").length === 2
    && iosExec.indexOf("value.isString")
      < iosExec.indexOf("value.toString()")
    && iosTools.includes("parseAny(r.detail)")
    && iosProto.includes(".allowFragments")
    && webHost.includes(
      "plugin_result_unserializable"));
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
      icon: { ...entry0.icon,
        tint: entry0.icon.tint === "ops" ? "create" : "ops" } }],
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
  // 安全面注册表静态扫描：八面登记齐（含笔记
  // 锁定验证面），DOM 面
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
  // 血统：命令位启用段加 commands 面、
  // AI 段加 ai-grant 面、net 授权段加
  // net-grant 面，八面改判十一面。
  check("安全面注册表十一面齐",
    H.SAFETY_SURFACES.length === 11
    && ["install", "pairing", "revoke", "config",
        "share", "net-confirm", "ai-grant",
        "net-grant", "commands", "confirm",
        "note-lock-verify"]
      .every((id) =>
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
        .includes("hook")
    && scanSafety(panelSrc,
      layersSrc.replaceAll(
        "moment.safety.note-lock-verify", ""),
      pluginHostSrc).includes("note-lock-verify"));
  // 笔记锁定桥读拒绝行为锁：锁定篇列表只回
  // id+标题+locked，搜索正文命中不回、标题
  // 命中回最小形，notes_get/export/写/代开
  // 统一 note_locked；负对照未锁定篇同路全通
  // （恒拒实现会在此红）。
  const lockSnap = { memos: [
    { id: "lk", title: "锁题", locked: true,
      createdAt: "2026-01-01T00:00:00Z",
      updatedAt: "2026-01-01T00:00:00Z",
      doc: [{ id: "lk-b0", type: "paragraph",
        children: [{ text: "秘文XYZ" }] }] },
    { id: "op", title: "开题",
      createdAt: "2026-01-01T00:00:00Z",
      updatedAt: "2026-01-01T00:00:00Z",
      doc: [{ id: "op-b0", type: "paragraph",
        children: [{ text: "明文XYZ" }] }] }],
    md: { lk: "秘文XYZ", op: "明文XYZ" },
    html: {}, diag: [] };
  const lockMan = { id: "x.lock",
    tools: H.REGISTRY.implemented };
  const dLock = H.makeDispatcher(lockSnap,
    { read: true, write: true, ops: true }, {});
  const codeOfLock = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  const lockList = await dLock.call(
    lockMan, "notes_list", { limit: 10 });
  const lkItem = lockList.items
    .find((i) => i.id === "lk");
  const opItem = lockList.items
    .find((i) => i.id === "op");
  check("锁定列表只回标题与锁定标记",
    JSON.stringify(Object.keys(lkItem).sort())
      === '["id","locked","title"]'
    && lkItem.locked === true
    && lkItem.title === "锁题"
    && opItem.locked === false
    && typeof opItem.snippet === "string");
  const bodySearch = await dLock.call(
    lockMan, "notes_search", { query: "秘文XYZ" });
  const titleSearch = await dLock.call(
    lockMan, "notes_search", { query: "锁题" });
  check("锁定搜索正文命中不回/标题命中最小形",
    bodySearch.items.length === 0
    && titleSearch.items.length === 1
    && titleSearch.items[0].locked === true
    && !("snippet" in titleSearch.items[0]));
  check("锁定正文读取/导出/写/代开拒 note_locked",
    await codeOfLock(dLock.call(
      lockMan, "notes_get", { id: "lk" }))
      === "note_locked"
    && await codeOfLock(dLock.call(
      lockMan, "export_note",
      { id: "lk", format: "md" })) === "note_locked"
    && await codeOfLock(dLock.call(
      lockMan, "export_note",
      { id: "lk", format: "md", metaOnly: true }))
      === "note_locked"
    && await codeOfLock(dLock.call(
      lockMan, "notes_soft_delete",
      { memoId: "lk", idempotencyKey: "lk-1" }))
      === "note_locked"
    && await codeOfLock(dLock.call(
      lockMan, "editor_open", { memoId: "lk" }))
      === "note_locked"
    && !lockSnap.memos.find((m) => m.id === "lk")
        .deletedAt);
  const opGet = await dLock.call(
    lockMan, "notes_get", { id: "op" });
  const opExport = await dLock.call(
    lockMan, "export_note",
    { id: "op", format: "md" });
  check("未锁定负对照读取/导出照常",
    JSON.stringify(opGet).includes("明文XYZ")
    && opExport.content.includes("明文XYZ"));
  // iOS 同门静态锁：读/写/编辑器三面均认
  // note_locked 单点，注册表含验证面；删码
  // 变异必红（负对照）。
  const iosLockSrc = [
    "MomentBridgeReadTools.swift",
    "MomentBridgeWriteTools.swift",
    "MomentBridgeEditorTools.swift",
    "MomentBridgeUIDrive.swift",
  ].map((f) => read("rust/apps/ios/app/" + f))
    .join("\n");
  const iosLockOk = (src) =>
    src.includes('"note_locked"')
    && src.includes("lockedError")
    && src.includes("lockedRefusal")
    && src.includes(
      '"moment.safety.note-lock-verify"');
  check("iOS 锁定拒绝与验证面注册表在位",
    iosLockOk(iosLockSrc));
  check("iOS 锁定锁负对照删码必红",
    !iosLockOk(iosLockSrc.replaceAll(
      "note_locked", ""))
    && !iosLockOk(iosLockSrc.replaceAll(
      "moment.safety.note-lock-verify", "")));
}

// ---------- cardLayout 向量（v1+v2 同判）----------
// 向量真源 card-layout-vectors.json（规格
// docs/CARD-LAYOUT.md）：本段以宿主宽容口径
// 参考解析逐格同判 expect（坏版本/未知令牌/
// 未知字段逐字段降级默认骨架、v1 声明带 v2
// 词按版本门忽略），并以作者工具严格口径
// 同判 tool 标记（accept 过 validate、
// reject 必拒）；覆盖账锁 v2 六词全值域至少
// 一格 + 未知降级格 + v1 兼容格在位，删格
// 即红。cardL 段认规范 JSON 全量哈希，v2
// 词自动入绑：合成签名后篡改任一 v2 词
// verify 必红（负对照），签名段无需改。
{
  const vec = JSON.parse(read(
    "bridge/contract/card-layout-vectors.json"));
  const CARD_DEFAULT = {
    layout: "top", coverRatio: "2.4",
    source: "tail", radius: "l",
    density: "regular", tone: "neutral",
    badgeStyle: "full",
    badgePosition: "coverTopLeading",
    coverSize: "m", titleLines: 2,
    subtitlePosition: "belowTitle",
    spacing: "regular",
  };
  const CARD_DOMAINS = {
    layout: ["top", "row", "compact", "overlay"],
    coverRatio: ["2.4", "16:9", "1:1"],
    source: ["tail", "badge", "hidden"],
    radius: ["s", "m", "l"],
    density: ["compact", "regular", "roomy"],
    tone: ["neutral", "platform", "dark"],
    badgeStyle: ["full", "compact", "textOnly",
      "hidden"],
    badgePosition: ["coverTopLeading",
      "coverBottomLeading", "tail"],
    coverSize: ["s", "m", "l"],
    titleLines: [1, 2, 3],
    subtitlePosition: ["belowTitle",
      "aboveTitle", "hidden"],
    spacing: ["compact", "regular", "roomy"],
  };
  const V2_KEYS = ["badgeStyle", "badgePosition",
    "coverSize", "titleLines",
    "subtitlePosition", "spacing"];
  // 宿主宽容参考解析：apply 认 cardTypes/hosts
  // 子集（空=全），首个命中变体逐字段取值，
  // 值域外/版本门外字段回缺省。
  const resolveCard = (cl, cardType, host) => {
    if (!cl || typeof cl !== "object"
        || Array.isArray(cl)
        || (cl.version !== 1 && cl.version !== 2)
        || !Array.isArray(cl.variants))
      return { ...CARD_DEFAULT };
    const hit = cl.variants.find((v) => {
      if (!v || typeof v !== "object") return false;
      const a = v.apply || {};
      const ct = a.cardTypes;
      if (Array.isArray(ct) && ct.length
          && !ct.includes(cardType)) return false;
      const hs = a.hosts;
      if (Array.isArray(hs) && hs.length
          && !hs.some((h) => host === h
            || String(host || "")
              .endsWith("." + h))) return false;
      return true;
    });
    if (!hit) return { ...CARD_DEFAULT };
    const out = { ...CARD_DEFAULT };
    for (const [k, allowed] of
        Object.entries(CARD_DOMAINS)) {
      if (cl.version === 1 && V2_KEYS.includes(k))
        continue;
      if (allowed.includes(hit[k])) out[k] = hit[k];
    }
    return out;
  };
  check("cardLayout 向量 default 与参考缺省同值",
    JSON.stringify(vec.default)
      === JSON.stringify(CARD_DEFAULT),
    "version=" + vec.version
      + " cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolveCard(
      c.cardLayout, c.cardType, c.host);
    const badKeys = Object.keys(c.expect || {})
      .filter((k) => got[k] !== c.expect[k]);
    check(`cardLayout 向量 ${c.name} 宿主同判`,
      badKeys.length === 0
        && Object.keys(c.expect || {}).length
          === Object.keys(CARD_DEFAULT).length,
      badKeys.join(","));
    let toolOk = true;
    try {
      signValidateCardLayout(
        { cardLayout: c.cardLayout });
    } catch (_) { toolOk = false; }
    check(`cardLayout 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  // 覆盖账：v2 六词全值域在 accept 格中至少
  // 声明一次，未知降级/v1 兼容格在位。
  const declared = {};
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.cardLayout
        || c.cardLayout.version !== 2) continue;
    for (const v of c.cardLayout.variants || [])
      for (const k of V2_KEYS)
        (declared[k] ||= new Set()).add(v[k]);
  }
  const uncovered = V2_KEYS.flatMap((k) =>
    CARD_DOMAINS[k]
      .filter((val) => !(declared[k] || new Set())
        .has(val))
      .map((val) => k + "=" + val));
  const names = new Set(
    (vec.cases || []).map((c) => c.name));
  check("cardLayout v2 六词全值域覆盖"
    + "+未知降级+v1兼容格",
    uncovered.length === 0
      && names.has("v2-unknown-token-degrades")
      && names.has("v1-compat-v2-defaults"),
    uncovered.join(","));
  // 工具严格面直判：titleLines 型/界、未知
  // 字段、v1 带 v2 词、坏版本必拒（负对照）。
  const strictBad = [
    { version: 2, variants: [{ titleLines: "2" }] },
    { version: 2, variants: [{ titleLines: 0 }] },
    { version: 2, variants: [{ titleLines: 4 }] },
    { version: 2, variants: [{ titleLines: 1.5 }] },
    { version: 2, variants: [{ glow: "on" }] },
    { version: 2, variants: [{ disc: "on" }] },
    { version: 1, variants: [{ badgeStyle: "compact" }] },
    { version: 3, variants: [{}] },
  ];
  check("cardLayout 工具严格负对照全拒",
    strictBad.every((cl) => {
      try {
        signValidateCardLayout({ cardLayout: cl });
        return false;
      } catch (_) { return true; }
    }));
  // cardL 全量绑定：合成 v2 包签名后篡改
  // badgeStyle，verify 必红（段式不变）。
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.card-v2",
    name: "card-v2", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    cardLayout: { version: 2, variants: [{
      layout: "row", source: "badge",
      badgeStyle: "compact",
      badgePosition: "coverTopLeading",
      coverSize: "m", titleLines: 2,
      subtitlePosition: "belowTitle",
      spacing: "compact" }] },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.cardLayout.variants[0].badgeStyle
    = "full";
  check("cardLayout v2 cardL 全量绑定"
    + "（篡改 v2 词验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false);
}

// ---------- themeLayout 向量（v1 同判）----------
// 向量真源 theme-layout-vectors.json（规格
// docs/THEME-LAYOUT.md）：宿主宽容参考解析逐格
// 同判 expect（坏版本整表缺省、未知令牌/裸色值
// 逐字段降级），作者工具严格同判 tool 标记；
// 覆盖账锁四词全值域 + 降级格在位，删格即红。
// themeL 段全量绑定：合成签名后篡改任一词
// verify 必红（负对照）。
{
  const vec = JSON.parse(read(
    "bridge/contract/theme-layout-vectors.json"));
  const THEME_DEFAULT = {
    accent: "classicBlue",
    rootBackground: "mistBlue",
    glass: "standard", iconPalette: "classic",
  };
  const THEME_DOMAINS = {
    accent: ["classicBlue", "warmAmber",
      "inkGreen", "deepViolet"],
    rootBackground: ["mistBlue", "warmPaper",
      "inkMist", "deepSpace"],
    glass: ["clear", "standard", "frosted"],
    iconPalette: ["classic", "warm",
      "inkGreen", "deepSpace"],
  };
  const resolveTheme = (tl) => {
    const out = { ...THEME_DEFAULT };
    if (!tl || typeof tl !== "object"
        || Array.isArray(tl) || tl.version !== 1)
      return out;
    for (const [k, allowed] of
        Object.entries(THEME_DOMAINS))
      if (allowed.includes(tl[k])) out[k] = tl[k];
    return out;
  };
  check("themeLayout 向量 default 与参考缺省同值",
    JSON.stringify(vec.default)
      === JSON.stringify(THEME_DEFAULT),
    "version=" + vec.version
      + " cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolveTheme(c.themeLayout);
    const badKeys = Object.keys(c.expect || {})
      .filter((k) => got[k] !== c.expect[k]);
    check(`themeLayout 向量 ${c.name} 宿主同判`,
      badKeys.length === 0
        && Object.keys(c.expect || {}).length
          === Object.keys(THEME_DEFAULT).length,
      badKeys.join(","));
    let toolOk = true;
    try {
      signValidateThemeLayout(
        { themeLayout: c.themeLayout });
    } catch (_) { toolOk = false; }
    check(`themeLayout 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  const declared = {};
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.themeLayout
        || typeof c.themeLayout !== "object")
      continue;
    for (const k of Object.keys(THEME_DOMAINS))
      (declared[k] ||= new Set()).add(c.themeLayout[k]);
  }
  const uncovered = Object.keys(THEME_DOMAINS)
    .flatMap((k) => THEME_DOMAINS[k]
      .filter((val) => !(declared[k] || new Set())
        .has(val))
      .map((val) => k + "=" + val));
  const names = new Set(
    (vec.cases || []).map((c) => c.name));
  check("themeLayout 四词全值域覆盖+降级格",
    uncovered.length === 0
      && names.has("unknown-token-degrades-field")
      && names.has("bare-color-degrades"),
    uncovered.join(","));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.theme-v1",
    name: "theme-v1", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    themeLayout: { version: 1,
      accent: "warmAmber",
      rootBackground: "warmPaper",
      glass: "frosted", iconPalette: "warm" },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.themeLayout.accent = "inkGreen";
  check("themeLayout themeL 全量绑定"
    + "（篡改 accent 验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false);
}

// ---------- noteCardLayout 向量 ----------
// 向量真源 note-card-layout-vectors.json
// （规格 docs/NOTE-CARD-LAYOUT.md）：宿主
// 宽容参考解析逐格同判（未知令牌逐字段
// 回缺省、未知 version/非对象整表默认、
// titleLines 缺省 0=面别现行），作者工具
// 严格同判 tool 标记；覆盖账锁六词全
// 值域 + 未知降级格。noteL 段认规范
// JSON 全量哈希：合成签名后篡改任一词
// verify 必红（负对照）。
{
  const vec = JSON.parse(read(
    "bridge/contract/note-card-layout-vectors.json"));
  const NOTE_DEFAULT = {
    radius: "l", density: "regular",
    coverRatio: "16:9", meta: "show",
    titleLines: 0, pinPosition: "leading",
  };
  const NOTE_DOMAINS = {
    radius: ["s", "m", "l"],
    density: ["compact", "regular", "roomy"],
    coverRatio: ["2.4", "16:9", "1:1"],
    meta: ["show", "hidden"],
    titleLines: [1, 2, 3],
    pinPosition: ["leading", "trailing",
      "corner", "hidden"],
  };
  const resolveNote = (raw) => {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return { ...NOTE_DEFAULT };
    const out = { ...NOTE_DEFAULT };
    for (const [k, allowed]
        of Object.entries(NOTE_DOMAINS))
      if (allowed.includes(raw[k])) out[k] = raw[k];
    return out;
  };
  check("noteCardLayout 向量 default 与参考缺省同值",
    Object.keys(vec.default || {}).length
      === Object.keys(NOTE_DEFAULT).length
      && Object.entries(NOTE_DEFAULT).every(
        ([k, v]) => vec.default[k] === v),
    "version=" + vec.version
      + " cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolveNote(c.noteCardLayout);
    const badKeys = Object.keys(c.expect || {})
      .filter((k) => got[k] !== c.expect[k]);
    check(`noteCardLayout 向量 ${c.name} 宿主同判`,
      badKeys.length === 0
        && Object.keys(c.expect || {}).length
          === Object.keys(NOTE_DEFAULT).length,
      badKeys.join(","));
    let toolOk = true;
    try {
      signValidateNoteCardLayout(
        { noteCardLayout: c.noteCardLayout });
    } catch (_) { toolOk = false; }
    check(`noteCardLayout 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  const declared = {};
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.noteCardLayout
        || typeof c.noteCardLayout !== "object")
      continue;
    for (const k of Object.keys(NOTE_DOMAINS))
      (declared[k] ||= new Set())
        .add(c.noteCardLayout[k]);
  }
  const uncovered = Object.keys(NOTE_DOMAINS)
    .flatMap((k) => NOTE_DOMAINS[k]
      .filter((val) => !(declared[k] || new Set())
        .has(val))
      .map((val) => k + "=" + val));
  const names = new Set(
    (vec.cases || []).map((c) => c.name));
  check("noteCardLayout 六词全值域覆盖"
    + "+未知降级格",
    uncovered.length === 0
      && names.has("unknown-token-degrades-field")
      && names.has("bad-version-default"),
    uncovered.join(","));
  const strictBad = [
    { version: 1, titleLines: "2" },
    { version: 1, titleLines: 0 },
    { version: 1, titleLines: 4 },
    { version: 1, glow: "on" },
    { version: 1, pinPosition: "center" },
    { version: 2, radius: "s" },
  ];
  check("noteCardLayout 工具严格负对照全拒",
    strictBad.every((raw) => {
      try {
        signValidateNoteCardLayout(
          { noteCardLayout: raw });
        return false;
      } catch (_) { return true; }
    }));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.note-card",
    name: "note-card", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    noteCardLayout: { version: 1, radius: "s",
      density: "compact", coverRatio: "2.4",
      meta: "hidden", titleLines: 1,
      pinPosition: "corner" },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.noteCardLayout.meta = "show";
  check("noteCardLayout noteL 全量绑定"
    + "（篡改 meta 验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false
      && contractPayload(manifest, "// body")
        .equals(signPayload(manifest, "// body")));
}

// ---------- exportTheme 向量（v1 同判）----------
// 向量真源 export-theme-vectors.json（规格
// docs/EXPORT-THEME.md）：宿主宽容参考解析
// 逐格同判 expect（未知令牌逐字段降级、坏
// 版本整表默认），作者工具严格面同判 tool
// 标记；覆盖账锁三词全值域至少一格。expT
// 段认规范 JSON 全量哈希：合成签名后篡改
// palette，verify 必红（负对照）。
{
  const vec = JSON.parse(read(
    "bridge/contract/export-theme-vectors.json"));
  const THEME_DEFAULT = { palette: "paper",
    typeScale: "regular", margin: "regular" };
  const THEME_DOMAINS = {
    palette: ["paper", "sepia", "ink", "forest"],
    typeScale: ["compact", "regular", "large"],
    margin: ["narrow", "regular", "wide"] };
  const resolveTheme = (raw) => {
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1)
      return { ...THEME_DEFAULT };
    const out = { ...THEME_DEFAULT };
    for (const [k, allowed]
        of Object.entries(THEME_DOMAINS))
      if (allowed.includes(raw[k])) out[k] = raw[k];
    return out;
  };
  check("exportTheme 向量 default 与参考缺省同值",
    JSON.stringify(vec.default)
      === JSON.stringify(THEME_DEFAULT),
    "cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolveTheme(c.exportTheme);
    check(`exportTheme 向量 ${c.name} 宿主同判`,
      JSON.stringify(got) === JSON.stringify(c.expect));
    let toolOk = true;
    try {
      signValidateExportTheme(
        { exportTheme: c.exportTheme });
    } catch (_) { toolOk = false; }
    check(`exportTheme 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  const declared = {};
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.exportTheme
        || typeof c.exportTheme !== "object") continue;
    for (const k of Object.keys(THEME_DOMAINS))
      (declared[k] ||= new Set()).add(c.exportTheme[k]);
  }
  const uncovered = Object.entries(THEME_DOMAINS)
    .flatMap(([k, vals]) => vals
      .filter((v) => !(declared[k] || new Set()).has(v))
      .map((v) => k + "=" + v));
  check("exportTheme 三词全值域覆盖",
    uncovered.length === 0, uncovered.join(","));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.export-theme",
    name: "export-theme", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    exportTheme: { version: 1, palette: "sepia",
      typeScale: "large", margin: "wide" },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.exportTheme.palette = "ink";
  check("exportTheme expT 全量绑定"
    + "（篡改 palette 验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false);
}

// ---------- iconPack 向量（v1 同判）----------
// 向量真源 icon-pack-vectors.json（规格
// docs/ICON-PACK.md）：宿主宽容参考解析逐格
// 同判 expect（未知/禁替换槽逐槽丢弃、危险
// 字形丢弃、坏 tint 逐字段回不改色、坏版本
// 整表默认），作者工具严格口径同判 tool
// 标记；覆盖账锁 30 槽全在 accept 格声明、
// 禁替换与 SVG 负对照格在位，删格即红。
// iconP 段认规范 JSON 全量哈希：合成签名后
// 篡改任一槽 symbol，verify 必红（负对照）。
{
  const vec = JSON.parse(read(
    "bridge/contract/icon-pack-vectors.json"));
  const SLOT_NAMES = Object.keys(vec.slots || {});
  const FORBIDDEN_SYMBOL = ["lock", "trash",
    "exclamationmark", "xmark.octagon",
    "shield", "faceid", "touchid"];
  const symbolOk = (sym) =>
    typeof sym === "string" && sym.length <= 64
    && /^[a-z][a-z0-9]*(\.[a-z0-9]+)*$/.test(sym)
    && !FORBIDDEN_SYMBOL.some(
      (f) => sym === f || sym.startsWith(f + "."));
  const resolvePack = (raw) => {
    const out = {};
    if (!raw || typeof raw !== "object"
        || Array.isArray(raw) || raw.version !== 1
        || !raw.slots || typeof raw.slots !== "object"
        || Array.isArray(raw.slots)) return out;
    for (const [k, v] of Object.entries(raw.slots)) {
      if (!SLOT_NAMES.includes(k) || !v
          || typeof v !== "object"
          || Array.isArray(v)
          || !symbolOk(v.symbol)) continue;
      out[k] = { symbol: v.symbol,
        tint: (vec.tints || []).includes(v.tint)
          ? v.tint : null };
    }
    return out;
  };
  check("iconPack 向量槽位表 30 槽",
    SLOT_NAMES.length === 30,
    "cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolvePack(c.iconPack);
    check(`iconPack 向量 ${c.name} 宿主同判`,
      signLayoutCanonical(got)
        === signLayoutCanonical(c.expect || {}),
      JSON.stringify(got));
    let toolOk = true;
    try {
      signValidateIconPack(
        { iconPack: c.iconPack });
    } catch (_) { toolOk = false; }
    check(`iconPack 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  const declared = new Set();
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.iconPack) continue;
    for (const k of Object.keys(
        c.iconPack.slots || {})) declared.add(k);
  }
  const names = new Set(
    (vec.cases || []).map((c) => c.name));
  check("iconPack 30 槽全覆盖+禁替换/SVG 格",
    SLOT_NAMES.every((k) => declared.has(k))
      && names.has("forbidden-lock-slot")
      && names.has("danger-symbol-disguise")
      && names.has("svg-symbol-rejected"));
  const strictBad = [
    { version: 1, slots: { lock: {
      symbol: "lock.open" } } },
    { version: 1, slots: { search: {
      symbol: "trash" } } },
    { version: 1, slots: { search: {
      symbol: "lock.fill" } } },
    { version: 1, slots: { search: {
      symbol: "magnifyingglass",
      tint: "danger" } } },
    { version: 1, slots: { search: {
      symbol: "magnifyingglass", path: "M0 0" } } },
    { version: 2, slots: { search: {
      symbol: "magnifyingglass" } } },
  ];
  check("iconPack 工具严格负对照全拒",
    strictBad.every((ip) => {
      try {
        signValidateIconPack({ iconPack: ip });
        return false;
      } catch (_) { return true; }
    }));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.icon-pack",
    name: "icon-pack", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    iconPack: { version: 1, slots: {
      search: { symbol: "magnifyingglass.circle",
        tint: "connector" } } },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.iconPack.slots.search.symbol
    = "magnifyingglass";
  check("iconPack iconP 全量绑定"
    + "（篡改槽位验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false);
}

// ---------- blockLayout 向量（v1 同判）----------
// 向量真源 block-layout-vectors.json（规格
// docs/BLOCK-LAYOUT.md）：宿主宽容参考解析逐格
// 同判 expect（坏版本/未知令牌/未知块型逐字段
// 降级默认、逐块型首个 apply 命中），作者工具
// 严格面同判 tool 标记；覆盖账锁五词全值域+
// 逐型 apply+未知降级格在位，删格即红。
// blockL 段认规范 JSON 全量哈希：合成签名后
// 篡改任一令牌 verify 必红（负对照）。
{
  const vec = JSON.parse(read(
    "bridge/contract/block-layout-vectors.json"));
  const BLOCK_DEFAULT = {
    calloutTone: "soft", todoMarker: "circle",
    quoteEdge: "mark", codeSurface: "subtle",
    tableDensity: "regular",
  };
  const BLOCK_DOMAINS = {
    calloutTone: ["soft", "vivid", "neutral"],
    todoMarker: ["circle", "square", "diamond"],
    quoteEdge: ["mark", "bar", "none"],
    codeSurface: ["subtle", "contrast", "tinted"],
    tableDensity: ["compact", "regular", "roomy"],
  };
  const resolveBlock = (bl, blockType) => {
    if (!bl || typeof bl !== "object"
        || Array.isArray(bl) || bl.version !== 1
        || !Array.isArray(bl.variants))
      return { ...BLOCK_DEFAULT };
    const hit = bl.variants.slice(0, 16).find((v) => {
      if (!v || typeof v !== "object"
          || Array.isArray(v)) return false;
      const bt = v.apply && v.apply.blockTypes;
      return !(Array.isArray(bt) && bt.length
        && !bt.includes(blockType));
    });
    if (!hit) return { ...BLOCK_DEFAULT };
    const out = { ...BLOCK_DEFAULT };
    for (const [k, allowed] of
        Object.entries(BLOCK_DOMAINS))
      if (allowed.includes(hit[k])) out[k] = hit[k];
    return out;
  };
  check("blockLayout 向量 default 与参考缺省同值",
    JSON.stringify(vec.default)
      === JSON.stringify(BLOCK_DEFAULT),
    "cases=" + (vec.cases || []).length);
  for (const c of vec.cases || []) {
    const got = resolveBlock(c.blockLayout, c.blockType);
    const badKeys = Object.keys(c.expect || {})
      .filter((k) => got[k] !== c.expect[k]);
    check(`blockLayout 向量 ${c.name} 宿主同判`,
      badKeys.length === 0
        && Object.keys(c.expect || {}).length
          === Object.keys(BLOCK_DEFAULT).length,
      badKeys.join(","));
    let toolOk = true;
    try {
      signValidateBlockLayout(
        { blockLayout: c.blockLayout });
    } catch (_) { toolOk = false; }
    check(`blockLayout 向量 ${c.name} 工具`
      + (c.tool === "reject" ? "严拒" : "放行"),
      toolOk === (c.tool !== "reject"));
  }
  const declared = {};
  for (const c of vec.cases || []) {
    if (c.tool === "reject" || !c.blockLayout)
      continue;
    for (const v of c.blockLayout.variants || [])
      for (const k of Object.keys(BLOCK_DOMAINS))
        (declared[k] ||= new Set()).add(v[k]);
  }
  const uncovered = Object.keys(BLOCK_DOMAINS)
    .flatMap((k) => BLOCK_DOMAINS[k]
      .filter((val) => !(declared[k] || new Set())
        .has(val))
      .map((val) => k + "=" + val));
  const names = new Set(
    (vec.cases || []).map((c) => c.name));
  check("blockLayout 五词全值域覆盖"
    + "+逐型apply+未知降级格",
    uncovered.length === 0
      && names.has("apply-per-type-hit")
      && names.has("apply-per-type-miss-falls-next")
      && names.has("unknown-token-degrades"),
    uncovered.join(","));
  const strictBad = [
    { version: 1, variants: [{ calloutTone: "neon" }] },
    { version: 1, variants: [{ glow: "on" }] },
    { version: 1, variants: [{ apply:
      { blockTypes: ["heading"] } }] },
    { version: 1, variants: [{ apply:
      { blockTypes: ["todo", "todo"] } }] },
    { version: 2, variants: [{}] },
    { version: 1, variants: [] },
  ];
  check("blockLayout 工具严格负对照全拒",
    strictBad.every((bl) => {
      try {
        signValidateBlockLayout({ blockLayout: bl });
        return false;
      } catch (_) { return true; }
    }));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const pubDer = publicKey.export(
    { format: "der", type: "spki" });
  const manifest = {
    id: "app.moment.conformance.block-v1",
    name: "block-v1", version: "1.0.0",
    apiVersion: "1.1", author: "conformance",
    tools: ["notes_list"],
    publicKey: pubDer
      .subarray(pubDer.length - 32)
      .toString("base64"),
    blockLayout: { version: 1, variants: [{
      calloutTone: "vivid", todoMarker: "square",
      quoteEdge: "bar", codeSurface: "contrast",
      tableDensity: "compact" }] },
  };
  manifest.signature = sign(null,
    signPayload(manifest, "// body"), privateKey)
    .toString("base64");
  const tampered = structuredClone(manifest);
  tampered.blockLayout.variants[0].calloutTone
    = "neutral";
  check("blockLayout blockL 全量绑定"
    + "（篡改令牌验签必红）",
    signVerify(manifest, "// body") === true
      && signVerify(tampered, "// body") === false);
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
  // SZ216 拆分合读：data 配额常量随
  // BridgePluginDataStore 迁 MomentBridgePluginData，
  // 只读 Plugin 本体配额三正则全失配 NaN 误红
  // （ae9df4188 拆分漏迁本读源、309 首推全跑暴露；
  // verify_ios [342] 同拆分已合读）。合读两件，
  // maxSourceBytes/hostApiVersion 仍在 Plugin 本体。
  const pluginSwift = read(
    "rust/apps/ios/app/MomentBridgePlugin.swift")
    + read(
    "rust/apps/ios/app/MomentBridgePluginData.swift");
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
  // 配额常量在存储层（MomentBridgePluginData，
  // SZ216 自 MomentBridgePlugin 拆出），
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
      "compose", "get", "set", "delete", "keys"]) {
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
    "bridge/plugins/examples/tag-audit.mplugin");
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
  // 宿主专属三件（含 plugins_run 防套娃）：
  // 声明即拒、有效集剔除、pluginStore 更新
  // 判定与面板同源。
  check("hostOnly 声明拒 + 有效集剔除",
    (() => {
      let rejected = false;
      try {
        H.declarationCheck(
          { tools: ["plugins_run"] });
      } catch (e) {
        rejected = String(e.message)
          .includes("host_only_tool");
      }
      return rejected
        && !H.effectiveTools(
            { tools: ["plugins_list",
              "plugin_config_get", "plugins_run",
              "notes_list"] },
            { read: true, ops: true })
          .some((t) => t.startsWith("plugin"));
    })());
  check("pluginStore 更新判定同源",
    H.pluginStore.compareVersion("1.1.0", "1.0.0") > 0
    && Object.keys(H.pluginStore.updatesOf(
        [{ id: "a", version: "1.1.0" },
         { id: "b", version: "1.0.0" }],
        { a: { manifest: { version: "1.0.0" } },
          b: { manifest: { version: "1.0.0" } } }))
      .join() === "a");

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
    // 子 op 逐件认声明（一期契约）：批量含删块
    // 须声明 editor_delete_block 才进两段门，
    // 未声明先 scope_denied（声明门在两段前）。
    const man = { tools: ["notes_delete_permanent",
      "notes_batch", "editor_delete_block"] };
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
    // 队列 owner 绑 manifest.id（一期契约），
    // 夹具带 id 与真实 manifest 同形。
    const man = { id: "conf.queue",
      tools: ["notes_list",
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
    try {
      await d.enqueue("nope_tool", {}, undefined,
        "conf.queue");
    }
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

// 陈旧批量清理确认行为锁（2026-12-27 续批，
// 示例退役后行为锁改认本件）：假宿主实跑插件
// 本体，取消零删、确认才删；负对照即取消路径
// 本身（无 confirm 直接删会在此红）。
{
  const src = read(
    "bridge/plugins/examples/stale-batch-cleanup.mplugin");
  const body = src.slice(src.indexOf("*/") + 2);
  const DAY = 86400000, now = Date.now();
  const runBatch = (confirmOk) => {
    const writes = [];
    const items = [
      { id: "a", title: "甲", pinned: false,
        updatedAt: now - 200 * DAY, docHash: "h1" },
      { id: "b", title: "乙", pinned: true,
        updatedAt: now - 200 * DAY, docHash: "h2" },
      { id: "c", title: "丙", pinned: false,
        updatedAt: now - 10 * DAY, docHash: "h3" },
      { id: "d", title: "丁", pinned: false,
        updatedAt: now - 300 * DAY, docHash: "h4" },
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
  check("陈旧批量清理取消零删",
    declined.writes.length === 0
    && declined.out.declined === true
    && declined.out.candidates === 2,
    JSON.stringify(declined.out));
  const accepted = runBatch(true);
  check("陈旧批量清理确认后逐篇软删",
    accepted.writes.length === 2
    && accepted.writes.every(
      (w) => w[0] === "notes_soft_delete")
    && accepted.out.deleted === 2,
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
    ["share", { share: ["text", "url"] }],
    ["all", { uiDrive: ["tap", "scroll"],
      network: ["api.example.com"],
      share: ["url"],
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
    // share 段 Web host.js 已接线（275 合批）：
    // 带 share 组合与余组合同走 Web 验签实跑。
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
      network: ["evil.example.com"],
      share: ["text"] };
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
  check("iOS 签名载荷含 ui/net/share/icon 四段",
    pluginSwift.includes('"\\nui:"')
    && pluginSwift.includes('"\\nnet:"')
    && pluginSwift.includes('"\\nshare:"')
    && pluginSwift.includes('"\\nicon="'));
}

// capabilities 形状：Web 实跑 + iOS 键集对账
{
  const caps = H.capabilitiesFor(
    { id: "x.cap", tools: ["notes_list", "notes_create"],
      uiDrive: ["tap"] },
    { read: true, write: false, ops: false, ui: true });
  const required = ["apiVersion", "hostVersion",
    "platform", "transport", "tools", "declaredTools",
    "layers", "grants", "implementedTools",
    "timeoutSeconds", "maxCalls",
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
    "rust/apps/ios/app/MomentBridgePluginHost.swift")
    + read(
      "rust/apps/ios/app/MomentBridgePluginIndex.swift");
  const missingIos = required.filter(
    (k) => !hostSwift.includes('"' + k + '":'));
  check("capabilities iOS 键集齐（缺面回 false/null）",
    missingIos.length === 0, missingIos.join(","));
  check("capabilities 上限双端同值",
    hostSwift.includes("maxResultBytes = 256 * 1024")
    && hostSwift.includes("timeoutSeconds: TimeInterval = 5")
    && hostSwift.includes("maxCallsPerRun = 200")
    && hostSwift.includes("maxConfirmsPerRun = 10")
    && hostSwift.includes("maxLogsPerRun = 100")
    && hostSwift.includes("confirmWaitSeconds: TimeInterval = 180")
    && caps.timeoutSeconds === 5
    && caps.maxCalls === 200
    && caps.limits.confirmMaxPerRun === 10
    && caps.limits.confirmMaxMs === 180000
    && caps.limits.logMaxPerRun === 100
    && caps.limits.logMaxChars === 512
    && caps.limits.payloadBytes === 261120
    && caps.features.net === false
    && caps.features.share === false
    && caps.features.ai === false);
}

// entry mismatch 合成负对照：逐字段漂移点名
{
  const entry = { id: "x.e", name: "E", version: "1.0.0",
    apiVersion: "1.0", author: "t",
    tools: ["notes_list"], uiDrive: ["tap"],
    network: ["api.example.com"], share: ["text"],
    icon: { symbol: "doc.text", tint: "ops" },
    publicKey: "pk" };
  const manifest = { ...entry };
  check("entry mismatch 同值零漂移",
    entryMismatches(entry, manifest).length === 0);
  for (const field of ["version", "tools", "uiDrive",
      "network", "share", "icon", "publicKey"]) {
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

// 附件句柄（二期线 D，契约 ATTACHMENT-HANDLES.md，
// 276 Web 注入翻开）：Web 模块实跑向量 + host/
// panel/connection/Rust 接线 + iOS 常量/错误码/
// 声明对账（iOS 注入未落地 features 恒 false）。
// 负对照：开关关/未声明/未授/跨属主/purpose 错/
// 锁定/过期/超块/写入未齐，逐项必拒且不泄字节。
{
  (0, eval)(read(
    "rust/apps/web/plugin-host/attachment-handles.js"));
  const A = globalThis.MomentAttachmentHandles;
  const codeOf = (fn) => {
    try { fn(); return "ok"; }
    catch (e) { return e.code; }
  };
  const payload = new Uint8Array(150000);
  for (let i = 0; i < payload.length; i++)
    payload[i] = i % 251;
  let locked = false;
  let clock = 1000000;
  const committed = [];
  const mk = (enabled) => A.createRegistry({
    enabled, now: () => clock,
    resolve: (noteId, attId) => attId === "a1"
      ? { name: "报告.pdf", mime: "application/pdf",
          bytes: payload, locked }
      : null,
    noteLocked: () => locked,
    commitWrite: (noteId, name, mime, bytes) => {
      committed.push({ noteId, name, mime, bytes });
      return { attachmentId: "a2", blockId: "b2" };
    },
  });
  const ctx = { pluginId: "x.att", runId: "r1",
    declared: true, grants: { read: true, write: true } };
  const openArgs = { noteId: "n1", attachmentId: "a1",
    purpose: "read" };
  check("附件句柄开关翻开且关时不查存在性",
    A.FEATURE_ENABLED === true
    && A.capabilitiesFragment().features.attachments
      === true
    && codeOf(() => mk(false).open(ctx,
      { ...openArgs, attachmentId: "nope" }))
      === "attachment_feature_disabled");
  const reg = mk(true);
  check("附件句柄未声明/未授双拒",
    codeOf(() => reg.open({ ...ctx, declared: false },
      openArgs)) === "scope_denied"
    && codeOf(() => reg.open(
      { ...ctx, grants: { write: true } }, openArgs))
      === "scope_denied");
  const opened = reg.open(ctx, openArgs);
  check("附件句柄不透明且只回元数据",
    /^att_[0-9a-f]{32}$/.test(opened.handle)
    && !opened.handle.includes("n1")
    && opened.bytes === payload.length
    && !("dataB64" in opened));
  const parts = [];
  let off = 0;
  for (let guard = 0; guard < 10; guard++) {
    const c = reg.readChunk(ctx, opened.handle,
      { offset: off });
    parts.push(Buffer.from(c.dataB64, "base64"));
    if (c.nextOffset === undefined) break;
    off = c.nextOffset;
  }
  check("附件分块续读重组全集",
    Buffer.concat(parts).equals(Buffer.from(payload)));
  check("附件超块/越界负对照拒",
    codeOf(() => reg.readChunk(ctx, opened.handle,
      { offset: 0, maxBytes: 65537 }))
      === "attachment_chunk_too_large"
    && codeOf(() => reg.readChunk(ctx, opened.handle,
      { offset: payload.length + 1 }))
      === "invalid_params");
  check("附件跨属主/跨运行不泄存在性",
    codeOf(() => reg.stat(
      { ...ctx, pluginId: "x.other" }, opened.handle))
      === "attachment_handle_not_found"
    && codeOf(() => reg.stat(
      { ...ctx, runId: "r2" }, opened.handle))
      === "attachment_handle_not_found");
  const netH = reg.open(ctx,
    { ...openArgs, purpose: "net" });
  check("附件 purpose 绑定（read 拒/net 消费行）",
    codeOf(() => reg.readChunk(ctx, netH.handle, {}))
      === "attachment_purpose_mismatch"
    && reg.consume(ctx, netH.handle, "net")
      .attachmentId === "a1"
    && codeOf(() => reg.consume(ctx, netH.handle,
      "share")) === "attachment_purpose_mismatch");
  locked = true;
  check("锁定篇附件默认不可读且吊销句柄",
    codeOf(() => reg.open(ctx, openArgs))
      === "note_locked"
    && codeOf(() => reg.stat(ctx, opened.handle))
      === "note_locked"
    && codeOf(() => reg.stat(ctx, opened.handle))
      === "attachment_handle_not_found");
  locked = false;
  const expH = reg.open(ctx, openArgs);
  clock += A.LIMITS.attachmentHandleTtlMs;
  check("附件句柄过期拒并清除",
    codeOf(() => reg.stat(ctx, expH.handle))
      === "attachment_handle_expired"
    && codeOf(() => reg.stat(ctx, expH.handle))
      === "attachment_handle_not_found");
  clock = 1000000;
  const up = reg.beginWrite(ctx,
    { noteId: "n1", name: "图.png", mime: "image/png",
      totalBytes: 5 });
  check("附件写入乱序/未齐 commit 不落块",
    codeOf(() => reg.writeChunk(ctx, up.uploadId,
      { seq: 1, dataB64: "aGk=" })) === "invalid_params"
    && reg.writeChunk(ctx, up.uploadId,
      { seq: 0, dataB64: "aGVs" }).receivedBytes === 3
    && codeOf(() => reg.commitWrite(ctx, up.uploadId))
      === "attachment_upload_incomplete"
    && committed.length === 0);
  reg.writeChunk(ctx, up.uploadId,
    { seq: 1, dataB64: "bG8=" });
  const done = reg.commitWrite(ctx, up.uploadId);
  check("附件写入 commit 原子落块",
    done.attachmentId === "a2"
    && committed.length === 1
    && Buffer.from(committed[0].bytes)
      .toString() === "hello");
  const up2 = reg.beginWrite(ctx,
    { noteId: "n1", name: "x", totalBytes: 1 });
  check("附件 revokeAll 全清句柄与上传",
    reg.revokeAll("x.att") >= 1
    && codeOf(() => reg.writeChunk(ctx, up2.uploadId,
      { seq: 0, dataB64: "aGk=" }))
      === "attachment_upload_not_found");
  const swift = read(
    "rust/apps/ios/app/MomentBridgeToolSets.swift")
    + read(
      "rust/apps/ios/app/MomentBridgePluginIndex.swift");
  const contract = read(
    "bridge/contract/ATTACHMENT-HANDLES.md");
  check("附件句柄 iOS 同形（注入已落地开关开/上限/错误码）",
    swift.includes("static let featureEnabled = true")
    && swift.includes('"attachments":')
    && A.ERRORS.every((c) => swift.includes(
      '"' + c + '"') && contract.includes(c))
    && Object.values(A.LIMITS).every((v) =>
      swift.includes("= " + v)));
  // Web 注入（276）：manifest attachments 声明
  // 值域、签名 att 段序、capabilities 认声明∩
  // 钩子+limits 同值、dispatcher 委托/无钩子拒、
  // 索引对账漂移、面板/连接/Rust/资产接线。
  const srcAtt = (att) => "/* moment-plugin\n"
    + JSON.stringify({ id: "x.att", name: "a",
        version: "1.0.0", apiVersion: "1.0",
        author: "t", tools: ["notes_list"],
        attachments: att })
    + "\n*/\n(function(){return 1;})()";
  const parseAtt = (att) => {
    try {
      return H.parsePackage(srcAtt(att))
        .manifest.attachments;
    } catch (e) { return e.code; }
  };
  check("附件 Web parsePackage 认声明拒非布尔",
    parseAtt(true) === true
    && parseAtt(false) === false
    && parseAtt("yes") === "invalid_params"
    && parseAtt(1) === "invalid_params");
  const attPayload = new TextDecoder().decode(
    H.signaturePayload({ id: "x.att", name: "a",
      version: "1.0.0", apiVersion: "1.0",
      author: "t", publicKey: "pk",
      tools: ["notes_list"], uiDrive: [],
      network: [], share: ["text"],
      attachments: true,
      icon: { symbol: "doc.text", tint: "ops" } },
      "body"));
  const attPayloadOff = new TextDecoder().decode(
    H.signaturePayload({ id: "x.att", name: "a",
      version: "1.0.0", apiVersion: "1.0",
      author: "t", publicKey: "pk",
      tools: ["notes_list"], uiDrive: [],
      network: [], share: ["text"],
      attachments: false,
      icon: { symbol: "doc.text", tint: "ops" } },
      "body"));
  check("附件 Web 签名 att 段序 share 后 icon 前",
    attPayload.includes(
      "\nshare:text\natt:1\nicon=")
    && !attPayloadOff.includes("att:"));
  const attHook = async () => ({});
  const capAtt = (manifest, hooks) =>
    H.capabilities(manifest, { read: true }, hooks);
  check("附件 Web capabilities 认声明∩钩子+limits",
    capAtt({ tools: ["notes_list"],
        attachments: true },
      { attachments: attHook })
        .features.attachments === true
    && capAtt({ tools: ["notes_list"],
        attachments: true }, {})
        .features.attachments === false
    && capAtt({ tools: ["notes_list"],
        attachments: false },
      { attachments: attHook })
        .features.attachments === false
    && H.capabilitiesFor({ tools: ["notes_list"],
        attachments: true }, { read: true })
        .features.attachments === false
    && Object.entries(A.LIMITS).every(([k, v]) =>
      capAtt({ tools: ["notes_list"] }, {})
        .limits[k] === v));
  const attDisp = H.makeDispatcher({ memos: [] },
    { read: true }, { attachments:
      async (m, op, args) => ({ op,
        echo: args.noteId }) });
  const attDispOut = await attDisp.attachments(
    { id: "x.att", attachments: true }, "open",
    { noteId: "n1" });
  const attNoHook = H.makeDispatcher({ memos: [] },
    { read: true }, {});
  let attNoHookCode = "ok";
  try {
    await attNoHook.attachments(
      { id: "x.att", attachments: true }, "open", {});
  } catch (e) { attNoHookCode = e.code; }
  check("附件 Web dispatcher 委托与无钩子拒",
    attDispOut.op === "open"
    && attDispOut.echo === "n1"
    && attNoHookCode
      === "attachment_feature_disabled");
  check("附件 Web 索引对账漂移点名",
    H.indexEntryMismatch(
      { id: "x.att", attachments: true },
      { id: "x.att", attachments: false })
      .includes("attachments")
    && !H.indexEntryMismatch(
      { id: "x.att", attachments: true },
      { id: "x.att", attachments: true })
      .includes("attachments"));
  check("附件 Web 面板/连接/Rust/Worker 接线在位",
    read("rust/apps/web/plugin-host/panel.js")
      .includes("makeAttachmentsHook")
    && read("rust/apps/web/plugin-host/panel.js")
      .includes("onAttachmentResolve")
    && read("rust/apps/web/plugin-host/connection.js")
      .includes("attachmentResolve")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("attachment_resolve")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("attachment_commit")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("plugin-attachment-handles.js")
    && webSrc.includes('kind:"attachments"')
    && webSrc.includes("attachments:Object.freeze"));
  check("附件 Web 资产装载衔接",
    read("rust/apps/web/build.sh").includes(
      "cp plugin-host/attachment-handles.js "
      + "dist/plugin-attachment-handles.js"));
  // iOS 声明/签名对账：manifest attachments
  // 字段、att 段、索引对账在位（注入未落地）。
  const iosPlugin = read(
    "rust/apps/ios/app/MomentBridgePlugin.swift");
  check("附件 iOS 声明与 att 签名段对账",
    iosPlugin.includes("let attachments: Bool")
    && iosPlugin.includes('"\\natt:1"')
    && swift.includes("m.attachments")
    && read("bridge/plugins/sign-plugin.mjs")
      .includes("att:1"));
}

// moment.share 二期向量（features.share 默认
// 开，276 翻开）：Web share.js 实跑全门 + 负
// 对照，iOS 常量/门序/安全面/开关行静态对账
// （行为面在 Web 实跑，iOS 段缺失即红）。
{
  eval(read("rust/apps/web/plugin-host/share.js"));
  const S = globalThis.MomentPluginShare;
  const codeOf = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  check("share 模块导出齐",
    !!(S && S.createShare && S.validatePayload
      && S.present && S.signatureSegment));
  // 模块门：未传 enabled / enabled 非 true 恒拒
  // （宿主默认开由面板/iOS 开关现读传入），且
  // 开关门先于声明/载荷门（门序锁）。
  check("share 未启用 share_disabled（负对照）",
    await codeOf(S.createShare(
      { declared: ["text"] })({ text: "hi" }))
      === "share_disabled"
    && await codeOf(S.createShare(
      { enabled: "yes", declared: [] })({}))
      === "share_disabled");
  // 声明门：未声明字段 scope_denied。
  const on = (declared, presenter) => S.createShare(
    { enabled: true, declared, presenter });
  const okPresenter = async () => (
    { presented: true, completed: true,
      target: null });
  check("share 未声明 scope_denied（负对照）",
    await codeOf(on(["url"], okPresenter)
      ({ text: "hi" })) === "scope_denied"
    && await codeOf(on([], okPresenter)
      ({ url: "https://example.com" }))
      === "scope_denied");
  // 载荷门：空/title 单独/未知键/类型/坏 URL/
  // 内嵌凭据/超限逐项 invalid_params。
  const badPayloads = [{}, { title: "t" },
    { text: "hi", files: [] }, { text: 1 },
    { url: "ftp://example.com" },
    { url: "https://u:p@example.com" },
    { url: "not a url" },
    { text: "x".repeat(32769) },
    { title: "t".repeat(201), text: "hi" }];
  let badAll = true;
  for (const bp of badPayloads) {
    if (await codeOf(on(["text", "url"],
        okPresenter)(bp)) !== "invalid_params")
      badAll = false;
  }
  check("share 载荷负对照全 invalid_params", badAll);
  // 成功/取消回形同 iOS。
  check("share 成功回形 presented/completed/target",
    JSON.stringify(await on(["text", "url"],
      okPresenter)({ title: "t", text: "hi",
        url: "https://example.com" }))
      === JSON.stringify({ presented: true,
        completed: true, target: null }));
  check("share 取消 completed=false 不抛错",
    (await S.present({ title: "", text: "hi",
        url: "" },
      { navigator: { share: async () => {
          const e = new Error("abort");
          e.name = "AbortError"; throw e; } },
        document: { visibilityState: "visible" } }))
      .completed === false);
  // 后台/无呈现面 share_unavailable。
  check("share 后台拒绝（负对照）",
    await codeOf(S.present(
      { title: "", text: "hi", url: "" },
      { navigator: { share: async () => {} },
        document: { visibilityState: "hidden" } }))
      === "share_unavailable"
    && await codeOf(S.present(
      { title: "", text: "hi", url: "" },
      { navigator: {}, document:
        { visibilityState: "visible" } }))
      === "share_unavailable");
  // 配额：单次运行限 maxPerRun，超限拒。
  const quotaShare = on(["text"], okPresenter);
  for (let i = 0; i < S.LIMITS.maxPerRun; i++)
    await quotaShare({ text: "hi" });
  check("share 配额超限 plugin_quota_exceeded",
    await codeOf(quotaShare({ text: "hi" }))
      === "plugin_quota_exceeded");
  // manifest 值域 + 签名段式。
  const manifestCode = (m) => {
    try { S.validateManifest(m); return "ok"; }
    catch (e) { return e.code; }
  };
  check("share manifest 值域（未知/重复拒）",
    manifestCode({ share: ["text", "url"] }) === "ok"
    && manifestCode({ share: ["files"] })
      === "invalid_params"
    && manifestCode({ share: ["text", "text"] })
      === "invalid_params"
    && S.signatureSegment({ share: ["url", "text"] })
      === "\nshare:text,url"
    && S.signatureSegment({}) === "");
  // iOS 对账：常量同值、开关默认开、注入面与
  // 安全面标记在位、capabilities 认开关。
  const iosShare = read(
    "rust/apps/ios/app/MomentBridgePluginIndex.swift");
  const iosHost = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const num = (name) => {
    const m = iosShare.match(new RegExp(
      name + " = ([0-9]+)"));
    return m ? Number(m[1]) : null;
  };
  check("share 双端常量同值",
    num("maxPerRun") === S.LIMITS.maxPerRun
    && num("titleMaxChars") === S.LIMITS.titleMaxChars
    && num("textMaxBytes") === S.LIMITS.textMaxBytes
    && num("urlMaxChars") === S.LIMITS.urlMaxChars
    && iosShare.includes('kinds = ["text", "url"]'));
  check("share iOS 开关默认开 + 注入 + 安全面",
    iosShare.includes(
      'forKey: "bridgePluginShareEnabled")')
    && iosShare.includes("as? Bool ?? true")
    && read("rust/apps/ios/app/"
        + "MomentBridgePluginSettings.swift")
      .includes("BridgePluginShare.enabled")
    && iosShare.includes("BridgePluginShare.enabled")
    && iosHost.includes("__momentShare")
    && iosHost.includes("share: function")
    && iosShare.includes('"moment.safety.share"')
    && iosShare.includes("UIActivityViewController"));
  // Web host/panel 接线（275 合批）：parsePackage
  // 认 share 值域、签名段序、capabilities 认开关
  // 四格、dispatcher.share 委托/无钩子拒、索引
  // 对账 share 漂移、面板安全标记与 Worker 注入。
  const srcOf = (share) => "/* moment-plugin\n"
    + JSON.stringify({ id: "x.share", name: "s",
        version: "1.0.0", apiVersion: "1.0",
        author: "t", tools: ["notes_list"], share })
    + "\n*/\n(function(){return 1;})()";
  const parseCode = (share) => {
    try {
      return H.parsePackage(srcOf(share))
        .manifest.share.join(",");
    } catch (e) { return e.code; }
  };
  check("share Web parsePackage 认声明拒坏值域",
    parseCode(["text", "url"]) === "text,url"
    && parseCode([]) === ""
    && parseCode(["files"]) === "invalid_params"
    && parseCode(["text", "text"])
      === "invalid_params");
  const payloadText = new TextDecoder().decode(
    H.signaturePayload({ id: "x.share", name: "s",
      version: "1.0.0", apiVersion: "1.0",
      author: "t", publicKey: "pk",
      tools: ["notes_list"], uiDrive: ["tap"],
      network: ["api.example.com"],
      share: ["url", "text"],
      icon: { symbol: "doc.text", tint: "ops" } },
      "body"));
  check("share Web 签名段序 net 后 icon 前",
    payloadText.includes(
      "\nnet:api.example.com\nshare:text,url\nicon="));
  const capShare = (manifest, hooks) =>
    H.capabilities(manifest, { read: true }, hooks)
      .features.share;
  const shareHook = async () => ({});
  check("share Web capabilities 认开关四格",
    capShare({ tools: ["notes_list"],
        share: ["text"] },
      { share: shareHook, shareEnabled: true })
      === true
    && capShare({ tools: ["notes_list"],
        share: ["text"] },
      { share: shareHook, shareEnabled: false })
      === false
    && capShare({ tools: ["notes_list"],
        share: ["text"] },
      { shareEnabled: true }) === false
    && capShare({ tools: ["notes_list"], share: [] },
      { share: shareHook, shareEnabled: true })
      === false
    && H.capabilitiesFor({ tools: ["notes_list"],
        share: ["text"] }, { read: true })
        .features.share === false);
  const disp = H.makeDispatcher({ memos: [] },
    { read: true }, { share: async (m, p) => ({
      presented: true, completed: true,
      target: null, echo: p.text }) });
  const dispOut = await disp.share(
    { id: "x.share", share: ["text"] },
    { text: "hi" });
  const dispNoHook = H.makeDispatcher({ memos: [] },
    { read: true }, {});
  check("share Web dispatcher 委托与无钩子拒",
    dispOut.completed === true
    && dispOut.echo === "hi"
    && await codeOf(dispNoHook.share(
        { id: "x.share", share: ["text"] },
        { text: "hi" })) === "share_disabled");
  check("share Web 索引对账漂移点名",
    H.indexEntryMismatch(
      { id: "x.share", share: ["text"] },
      { id: "x.share", share: ["url"] })
      .includes("share")
    && !H.indexEntryMismatch(
      { id: "x.share", share: ["text"] },
      { id: "x.share", share: ["text"] })
      .includes("share"));
  check("share Web 面板标记/默认开开关行与 Worker 注入在位",
    read("rust/apps/web/plugin-host/panel.js")
      .includes('data-safety="moment.safety.share"')
    && read("rust/apps/web/plugin-host/panel.js")
      .includes('data-act="share-mode"')
    && read("rust/apps/web/plugin-host/panel.js")
      .includes("shareOn()")
    && webSrc.includes('kind:"share"')
    && webSrc.includes("share(payload)"));
  // Web 装载衔接：build 拷贝 + 懒加载清单在位。
  check("share Web 资产装载衔接",
    read("rust/apps/web/build.sh").includes(
      "cp plugin-host/share.js dist/plugin-share.js")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("'plugin-share.js'"));
}

// ---------- 二期 config 契约向量 ----------
// 带 config 签名包双端同判：Web parse+验签
// 实跑；iOS 无本地运行器，以源码静态对账
// cfg 段位置序/规范形分隔/错误文案同式
// （证据层如实标注，不冒充 iOS 实跑）。
// 实现段向量在本块后段：渲染数据面/密钥
// 存储/脚本面/对账/卸载/凭据槽实跑 +
// 负对照，features.config 翻 true 在此锁。
{
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const der = publicKey.export(
    { format: "der", type: "spki" });
  const pubB64 = der.subarray(der.length - 32)
    .toString("base64");
  const body = "\n(function(){return 1;})()";
  // 五类型全覆盖；声明序故意非 key 序，
  // 规范形按 key 排序后哈希。
  const config = [
    { key: "token", type: "secret",
      label: "访问令牌", required: true },
    { key: "endpoint", type: "text",
      label: "服务地址",
      default: "https://api.example.com" },
    { key: "retries", type: "number",
      label: "重试次数", default: 3 },
    { key: "ratio", type: "number",
      label: "比例", default: 1.5 },
    { key: "enabled", type: "boolean",
      label: "启用", default: true },
    { key: "mode", type: "select", label: "模式",
      options: ["fast", "safe"], default: "safe" },
  ];
  const base = { id: "x.cfg", name: "cfg",
    version: "1.0.0", apiVersion: "1.0",
    author: "t", tools: ["notes_list"],
    network: ["api.example.com"],
    icon: { symbol: "doc.text", tint: "ops" },
    publicKey: pubB64 };
  const signedSource = (manifest) => {
    const m = { ...manifest };
    // 坏声明负例无规范形可签：占位签名即可，
    // 判定认解析面精确回码，不认签名面。
    let payload;
    try { payload = contractPayload(m, body); }
    catch (_) { payload = Buffer.from(body, "utf8"); }
    m.signature = sign(null, payload, privateKey)
      .toString("base64");
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + body;
  };
  const runCode = async (source) => {
    try {
      await H.verifyPackage(H.parsePackage(source));
      return "ok";
    } catch (e) {
      return e.code + ":" + (e.message || "");
    }
  };
  const cfgSource = signedSource({ ...base, config });
  check("config 带声明签名包 Web 解析+验签过",
    await runCode(cfgSource) === "ok");
  // 规范形不认声明序与 required 缺省写法：
  // 换序 + 显式 required:false 后同一签名
  // 仍过（哈希只认规范形）。
  const reordered = JSON.parse(cfgSource.slice(
    cfgSource.indexOf("{"), cfgSource.indexOf("\n*/")));
  reordered.config = [...config].reverse().map(
    (item) => ({ required: false, ...item }));
  check("config 换序/required 缺省规范形同哈希",
    await runCode("/* moment-plugin\n"
      + JSON.stringify(reordered) + "\n*/" + body)
      === "ok");
  // 篡改 schema 任一字段验签必拒；删 config
  // 或给存量包加 config 同拒（cfg 段真绑定，
  // 非装饰段）。
  const tamper = (mutate) => {
    const m = JSON.parse(cfgSource.slice(
      cfgSource.indexOf("{"), cfgSource.indexOf("\n*/")));
    mutate(m);
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + body;
  };
  const sigInvalid = "plugin_signature_invalid";
  check("config 篡改 label 验签拒",
    (await runCode(tamper((m) => {
      m.config[0].label = "别的令牌";
    }))).startsWith(sigInvalid));
  check("config 篡改 default 验签拒",
    (await runCode(tamper((m) => {
      m.config.find((i) => i.key === "mode")
        .default = "fast";
    }))).startsWith(sigInvalid));
  check("config 篡改 required 验签拒",
    (await runCode(tamper((m) => {
      m.config[0].required = false;
    }))).startsWith(sigInvalid));
  // default "-" 在位与缺省规范形必异
  // （= 前缀）：删 default 验签拒，防
  // 两 schema 撞同一哈希。
  const dashSource = signedSource({ ...base,
    config: [{ key: "note", type: "text",
      label: "备注", default: "-" }] });
  check("config default 横线包验签过",
    await runCode(dashSource) === "ok");
  const dashTamper = JSON.parse(dashSource.slice(
    dashSource.indexOf("{"), dashSource.indexOf("\n*/")));
  delete dashTamper.config[0].default;
  check("config default 横线删改验签拒",
    (await runCode("/* moment-plugin\n"
      + JSON.stringify(dashTamper) + "\n*/" + body))
      .startsWith(sigInvalid));
  check("config 整段删除验签拒",
    (await runCode(tamper((m) => {
      delete m.config;
    }))).startsWith(sigInvalid));
  const plainSource = signedSource(base);
  check("config 存量包加声明验签拒",
    (await runCode(plainSource.replace(
      '"publicKey":',
      '"config":' + JSON.stringify(config)
        + ',"publicKey":'))).startsWith(sigInvalid));
  // 存量不变：无 config 载荷与旧式逐字节等，
  // 且 Web 验签过；config:[] 同缺省不占位。
  const legacyHead = [
    "moment-plugin-v1", base.id, base.name,
    base.version, base.apiVersion, base.author,
    base.publicKey, "notes_list",
  ].join("\n")
    + "\nnet:api.example.com"
    + "\nicon=doc.text:ops\n";
  check("config 缺省存量载荷逐字节不变",
    contractPayload(base, body).equals(Buffer.concat([
      Buffer.from(legacyHead, "utf8"),
      Buffer.from(body, "utf8")]))
    && contractPayload({ ...base, config: [] }, body)
        .equals(contractPayload(base, body)));
  check("config 缺省存量包 Web 验签过",
    await runCode(plainSource) === "ok");
  // 作者工具载荷同式：带/不带 config 均与
  // conformance 载荷逐字节等（负对照即上
  // 篡改组，段缺失会在此先红）。
  check("config 作者工具载荷同式",
    signPayload({ ...base, config }, body)
      .equals(contractPayload({ ...base, config }, body))
    && signPayload(base, body)
        .equals(contractPayload(base, body)));
  // min/max/placeholder 段（2026-12-28）：
  // 带新键签名包 Web 验签过、作者工具同式；
  // 篡改任一新键验签拒；全缺省字段规范形
  // 与旧式逐字节同（存量不破，正对照即上）。
  const rangedConfig = [
    { key: "lat", type: "number", label: "纬度",
      required: true, min: -90, max: 90,
      placeholder: "31.2304" },
    { key: "qweatherKey", type: "secret",
      label: "和风密钥", required: false },
    { key: "note", type: "text", label: "备注",
      placeholder: "示例" },
  ];
  const rangedSource = signedSource(
    { ...base, config: rangedConfig });
  check("config min/max/placeholder 包 Web 验签过",
    await runCode(rangedSource) === "ok"
    && signPayload({ ...base, config: rangedConfig },
        body)
      .equals(contractPayload(
        { ...base, config: rangedConfig }, body)));
  const rangedTamper = (mutate) => {
    const m = JSON.parse(rangedSource.slice(
      rangedSource.indexOf("{"),
      rangedSource.indexOf("\n*/")));
    mutate(m);
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + body;
  };
  check("config 篡改 min/max/placeholder 验签拒",
    (await runCode(rangedTamper((m) => {
      m.config[0].max = 91;
    }))).startsWith(sigInvalid)
    && (await runCode(rangedTamper((m) => {
      delete m.config[0].placeholder;
    }))).startsWith(sigInvalid)
    && (await runCode(rangedTamper((m) => {
      m.config[2].placeholder = "别的示例";
    }))).startsWith(sigInvalid));
  // 声明负例同拒：invalid_params +
  // "plugin config declaration invalid"，
  // 作者工具 signPayload 同文案拒签/拒验。
  // 指定四例（secret 带 default / key 重复 /
  // 未知键 / select options 缺失）加规格
  // 其余值域扩例，含规范形分隔符歧义组
  // （label/option 含 |、text default 含
  // 换行/竖线——规范形以 |、\u001f、\n
  // 分隔，字符串值禁含 | 与控制字符，防
  // 不同 schema 撞同一规范形），正对照
  // 即上带声明包过。
  const invalid = "invalid_params:"
    + "plugin config declaration invalid";
  const badConfigs = [
    ["secret 带 default",
      [{ key: "token", type: "secret",
        label: "令牌", default: "x" }]],
    ["key 重复",
      [{ key: "a", type: "text", label: "甲" },
       { key: "a", type: "text", label: "乙" }]],
    ["未知键",
      [{ key: "a", type: "text", label: "甲",
        hint: "x" }]],
    ["min 非 number 型",
      [{ key: "a", type: "text", label: "甲",
        min: 0 }]],
    ["max 非有限数",
      [{ key: "a", type: "number", label: "甲",
        max: "90" }]],
    ["min 大于 max",
      [{ key: "a", type: "number", label: "甲",
        min: 2, max: 1 }]],
    ["default 越 min/max 域",
      [{ key: "a", type: "number", label: "甲",
        min: -90, max: 90, default: 91 }]],
    ["placeholder 非 text/number/secret 型",
      [{ key: "a", type: "boolean", label: "甲",
        placeholder: "x" }]],
    ["placeholder 含竖线",
      [{ key: "a", type: "number", label: "甲",
        placeholder: "1|2" }]],
    ["placeholder 空",
      [{ key: "a", type: "secret", label: "甲",
        placeholder: "" }]],
    ["天气键非 secret 型",
      [{ key: "qweatherKey", type: "text",
        label: "甲" }]],
    ["select options 缺失",
      [{ key: "a", type: "select", label: "甲" }]],
    ["key 形态坏",
      [{ key: "Bad-Key", type: "text", label: "甲" }]],
    ["type 未知",
      [{ key: "a", type: "date", label: "甲" }]],
    ["label 码点超80（组合字符）",
      [{ key: "a", type: "text",
        label: "e\u0301".repeat(41) }]],
    ["label 空",
      [{ key: "a", type: "text", label: "" }]],
    ["label 控制字符",
      [{ key: "a", type: "text", label: "甲\u0001乙" }]],
    ["label 含竖线",
      [{ key: "a", type: "text", label: "甲|乙" }]],
    ["option 含竖线",
      [{ key: "a", type: "select", label: "甲",
        options: ["x|y", "z"] }]],
    ["text default 含换行",
      [{ key: "a", type: "text", label: "甲",
        default: "x\ny" }]],
    ["text default 含竖线",
      [{ key: "a", type: "text", label: "甲",
        default: "x|y" }]],
    ["text default 含控制字符",
      [{ key: "a", type: "text", label: "甲",
        default: "x\u001fy" }]],
    ["required 非布尔",
      [{ key: "a", type: "text", label: "甲",
        required: "yes" }]],
    ["非 select 带 options",
      [{ key: "a", type: "text", label: "甲",
        options: ["x", "y"] }]],
    ["select options 重复",
      [{ key: "a", type: "select", label: "甲",
        options: ["x", "x"] }]],
    ["select default 不在 options",
      [{ key: "a", type: "select", label: "甲",
        options: ["x", "y"], default: "z" }]],
    ["default 异型",
      [{ key: "a", type: "number", label: "甲",
        default: "3" }]],
    ["超 32 项",
      Array.from({ length: 33 }, (_, i) => ({
        key: "k" + i, type: "text", label: "项" + i }))],
    ["config 非数组", { key: "a" }],
  ];
  for (const [name, bad] of badConfigs) {
    check(`config 负例 ${name} 同拒`,
      await runCode(signedSource(
        { ...base, config: bad })) === invalid);
    let signMsg = "ok";
    try { signPayload({ ...base, config: bad }, body); }
    catch (e) { signMsg = e.message || ""; }
    check(`config 负例 ${name} 作者工具同拒`,
      signMsg
        === "plugin config declaration invalid");
  }
  // ── configLayout 骨架向量（工具严格面）──
  // 合法 layout 载荷段 cfg 后 cfgL、作者工具
  // 与 conformance 自有式逐字节等、篡改验签
  // 拒（负对照）；规范 JSON 键序无关、数组
  // 保序（换行序必异）；负例未知行/坏引用/
  // secret 谓词/超限等 validate 与 sign 同拒。
  // 宿主渲染宽容降级不在此判（双端宿主面）。
  const layout = { version: 1, sections: [
    { id: "main", title: "主组",
      titleI18n: { "zh-CN": "主组",
        "en-US": "Main" },
      rows: [
        { row: "pair",
          fields: ["retries", "ratio"] },
        { row: "field", field: "mode",
          control: "segmented" },
        { row: "field", field: "endpoint",
          control: "textarea",
          visibleWhen: { field: "mode",
            equals: "fast" } },
        { row: "field", field: "enabled",
          control: "switch" },
        { row: "note",
          textI18n: { "zh-CN": "脚注一句。",
            "en-US": "A note." } },
        { row: "divider" },
        { row: "action", action: "pickNote",
          style: "capsule",
          visibleWhen: { field: "enabled",
            truthy: true } },
      ] },
    { id: "keys", title: "密钥",
      collapsed: true, rows: [
        { row: "field", field: "token",
          control: "secretBox" },
      ] },
  ] };
  const layoutMan = { ...base, config,
    configLayout: layout };
  const layoutHead = signPayload(layoutMan, body)
    .toString("utf8");
  const cfgAt = layoutHead.indexOf("\ncfg:");
  const cfgLAt = layoutHead.indexOf("\ncfgL:");
  const iconAtL = layoutHead.indexOf("\nicon=");
  check("configLayout 合法载荷段 cfg 后 cfgL",
    cfgAt >= 0 && cfgLAt > cfgAt
    && iconAtL > cfgLAt
    && /\ncfgL:[0-9a-f]{64}\n/.test(layoutHead)
    && layoutHead.slice(cfgLAt + 6, cfgLAt + 70)
      === createHash("sha256").update(
          signLayoutCanonical(
            signValidateLayout(layoutMan)), "utf8")
        .digest("hex")
    && signPayload(layoutMan, body).equals(
        contractPayload(layoutMan, body))
    && !signPayload({ ...base, config }, body)
        .toString("utf8").includes("cfgL:"));
  const layoutSig = sign(null,
    signPayload(layoutMan, body), privateKey);
  const pubObj = createPublicKey({
    key: Buffer.concat([
      Buffer.from("302a300506032b6570032100",
        "hex"),
      Buffer.from(pubB64, "base64")]),
    format: "der", type: "spki" });
  const tamperedLayout = structuredClone(layoutMan);
  tamperedLayout.configLayout.sections[0].title
    = "别组";
  check("configLayout 篡改标题验签拒（负对照）",
    verify(null, signPayload(layoutMan, body),
      pubObj, layoutSig)
    && !verify(null,
        signPayload(tamperedLayout, body),
        pubObj, layoutSig));
  const reverseKeys = (v) => Array.isArray(v)
    ? v.map(reverseKeys)
    : v && typeof v === "object"
      ? Object.fromEntries(Object.entries(v)
          .reverse()
          .map(([k, x]) => [k, reverseKeys(x)]))
      : v;
  const swappedRows = structuredClone(layout);
  [swappedRows.sections[0].rows[0],
    swappedRows.sections[0].rows[1]]
    = [swappedRows.sections[0].rows[1],
      swappedRows.sections[0].rows[0]];
  check("configLayout 规范JSON键序无关/数组保序",
    signLayoutCanonical(reverseKeys(layout))
      === signLayoutCanonical(layout)
    && signPayload({ ...layoutMan,
        configLayout: reverseKeys(layout) }, body)
        .equals(signPayload(layoutMan, body))
    && signLayoutCanonical(swappedRows)
        !== signLayoutCanonical(layout));
  const collapsedFalse = structuredClone(layout);
  collapsedFalse.sections[0].collapsed = false;
  check("configLayout collapsed:false 与缺省同形",
    signPayload({ ...layoutMan,
        configLayout: collapsedFalse }, body)
        .equals(signPayload(layoutMan, body))
    && contractPayload({ ...layoutMan,
        configLayout: collapsedFalse }, body)
        .equals(contractPayload(layoutMan, body)));
  // publish 索引镜像带 configLayout；只改
  // 排版不进权限 diff（不触发重勾授权），
  // 负对照：改工具声明 diff 必报。
  const layoutEntry = p3IndexEntry(layoutMan,
    { description: "d", url: "u", sha256: "s" });
  const layoutDiff = p3PermissionDiff(
    { ...layoutMan, configLayout: undefined },
    layoutMan);
  check("configLayout publish 镜像/排版不扩权",
    signLayoutCanonical(layoutEntry.configLayout)
      === signLayoutCanonical(layout)
    && !layoutDiff.added.length
    && !layoutDiff.removed.length
    && !layoutDiff.changed.length
    && p3PermissionDiff(layoutMan,
        { ...layoutMan,
          tools: ["notes_list", "notes_create"] })
        .added.length === 1);
  // indexEntry 携带清单：prev 旧条目兜底
  // minHost/i18n/description 不丢，opts 明
  // 示优先；无 prev 不 fabricate 宿主门。
  const carryEntry = p3IndexEntry(layoutMan, {
    url: "u", sha256: "s",
    prev: { minHost: "1.1",
      nameI18n: { "zh-CN": layoutMan.name },
      descriptionI18n: { "zh-CN": "旧述" },
      description: "旧述" } });
  const bareEntry = p3IndexEntry(layoutMan,
    { url: "u", sha256: "s" });
  check("indexEntry prev 携带 minHost/i18n",
    carryEntry.minHost === "1.1"
    && carryEntry.nameI18n["zh-CN"]
      === layoutMan.name
    && carryEntry.descriptionI18n["zh-CN"] === "旧述"
    && carryEntry.description === "旧述"
    && bareEntry.minHost === undefined
    && p3IndexEntry(layoutMan, { url: "u",
        sha256: "s", minHost: "1.2",
        prev: { minHost: "1.1" } }).minHost
      === "1.2");
  check("configLayout text 空串谓词合法",
    !!signValidateLayout({ ...base, config,
      configLayout: { version: 1, sections: [
        { id: "s1", rows: [{ row: "note",
            text: "注", visibleWhen:
              { field: "endpoint",
                equals: "" } }] }] } }));
  const layoutInvalid
    = "plugin config layout declaration invalid";
  const layoutWith = (sections, cfg = config) =>
    ({ ...base, config: cfg,
      configLayout: { version: 1, sections } });
  const oneSection = (rows, extra = {}) =>
    layoutWith([{ id: "s1", rows, ...extra }]);
  const badLayouts = [
    ["version 非1",
      { ...layoutMan,
        configLayout: { version: 2,
          sections: layout.sections } }],
    ["未知行", oneSection([{ row: "grid" }])],
    ["layout 未知键",
      { ...layoutMan, configLayout:
        { ...layout, theme: "dark" } }],
    ["section 未知键",
      oneSection([{ row: "divider" }],
        { color: "red" })],
    ["row 未知键",
      oneSection([{ row: "field",
        field: "mode", width: 2 }])],
    ["超8组", layoutWith(Array.from(
      { length: 9 }, (_, i) => ({ id: "s" + i,
        rows: [{ row: "divider" }] })))],
    ["超40行", oneSection(Array.from(
      { length: 41 },
      () => ({ row: "divider" })))],
    ["section id 形态坏",
      layoutWith([{ id: "Bad Id",
        rows: [{ row: "divider" }] }])],
    ["section id 重复", layoutWith([
      { id: "s1", rows: [{ row: "divider" }] },
      { id: "s1", rows: [{ row: "divider" }] }])],
    ["title 超60",
      oneSection([{ row: "divider" }],
        { title: "题".repeat(61) })],
    ["title 控制字符",
      oneSection([{ row: "divider" }],
        { title: "甲\u0001乙" })],
    ["titleI18n 未知语种",
      oneSection([{ row: "divider" }],
        { titleI18n: { "fr-FR": "Titre" } })],
    ["note 超200",
      oneSection([{ row: "note",
        text: "注".repeat(201) }])],
    ["note 无文本", oneSection([{ row: "note" }])],
    ["field 坏引用",
      oneSection([{ row: "field",
        field: "nope" }])],
    ["field 重复排", oneSection([
      { row: "field", field: "mode" },
      { row: "pair",
        fields: ["mode", "enabled"] }])],
    ["pair 非恰2",
      oneSection([{ row: "pair",
        fields: ["retries"] }])],
    ["pair 同字段两次",
      oneSection([{ row: "pair",
        fields: ["retries", "retries"] }])],
    ["text 控件不兼容",
      oneSection([{ row: "field",
        field: "endpoint", control: "stepper" }])],
    ["secret 降级明文控件",
      oneSection([{ row: "field",
        field: "token", control: "input" }])],
    ["boolean 控件不兼容",
      oneSection([{ row: "field",
        field: "enabled", control: "input" }])],
    ["segmented 超3项", layoutWith(
      [{ id: "s1", rows: [{ row: "field",
          field: "mode", control: "segmented" }] }],
      [{ key: "mode", type: "select",
         label: "模式",
         options: ["a", "b", "c", "d"] }])],
    ["action 未知",
      oneSection([{ row: "action",
        action: "openUrl" }])],
    ["action style 未知",
      oneSection([{ row: "action",
        action: "pickDate", style: "neon" }])],
    ["visibleWhen secret 谓词",
      oneSection([{ row: "note", text: "注",
        visibleWhen: { field: "token",
          truthy: true } }])],
    ["visibleWhen 坏字段",
      oneSection([{ row: "note", text: "注",
        visibleWhen: { field: "nope",
          truthy: true } }])],
    ["visibleWhen 双谓词",
      oneSection([{ row: "note", text: "注",
        visibleWhen: { field: "mode",
          equals: "fast", truthy: true } }])],
    ["visibleWhen truthy 非 true",
      oneSection([{ row: "note", text: "注",
        visibleWhen: { field: "enabled",
          truthy: false } }])],
    ["visibleWhen equals 异型",
      oneSection([{ row: "note", text: "注",
        visibleWhen: { field: "retries",
          equals: "3" } }])],
    ["divider 带 visibleWhen",
      oneSection([{ row: "divider",
        visibleWhen: { field: "enabled",
          truthy: true } }])],
    ["sections 空",
      { ...layoutMan,
        configLayout: { version: 1,
          sections: [] } }],
    ["rows 空", layoutWith([{ id: "s1",
      rows: [] }])],
  ];
  for (const [name, bad] of badLayouts) {
    let validateMsg = "ok", signMsg = "ok";
    try { signValidateLayout(bad); }
    catch (e) { validateMsg = e.message || ""; }
    try { signPayload(bad, body); }
    catch (e) { signMsg = e.message || ""; }
    check(`configLayout 负例 ${name} 同拒`,
      validateMsg === layoutInvalid
      && signMsg === layoutInvalid);
  }
  // 天气迁移对账：manifest/index 同版同骨架
  // （sha256/签名待主线重签回填，不在此判），
  // 条目漂移负对照必点名 configLayout。
  const weatherSrc = read(
    "bridge/plugins/examples/weather-official.mplugin");
  const weatherLayoutMan = JSON.parse(weatherSrc.slice(
    weatherSrc.indexOf("{"),
    weatherSrc.indexOf("\n*/")));
  const weatherLayoutEntry = index.plugins.find(
    (p) => p.id === weatherLayoutMan.id);
  const weatherLayoutForged = structuredClone(
    weatherLayoutEntry);
  weatherLayoutForged.configLayout.sections[0].title
    = "别处";
  check("configLayout 天气1.4.0三组五语+preview中卡对账",
    weatherLayoutMan.version === "1.4.0"
    && weatherLayoutEntry.version === "1.4.0"
    && weatherLayoutMan.preview.layout
      === "widgetMedium"
    && weatherLayoutEntry.preview.layout
      === "widgetMedium"
    && weatherLayoutEntry.minHost === "1.3"
    && signLayoutCanonical(
        signValidateLayout(weatherLayoutMan))
      === signLayoutCanonical(
        signValidateLayout(weatherLayoutEntry))
    && weatherLayoutMan.configLayout.sections
        .map((s) => s.id).join(",")
      === "location,display,keys"
    && weatherLayoutMan.configLayout.sections.every(
        (s) => ["zh-CN", "zh-TW", "en-US",
          "ja-JP", "ko-KR"].every(
          (c) => s.titleI18n[c]))
    && !entryMismatches(weatherLayoutEntry, weatherLayoutMan)
        .includes("configLayout")
    && entryMismatches(weatherLayoutForged, weatherLayoutMan)
        .includes("configLayout"));
  // ── 单签名向量（2026-12-28 退役双签名）──
  // 带 layout 包 signature 认全载荷（含 cfgL）；
  // Web 宿主实跑单验。负对照：篡改 layout、
  // 旧双签形态（signature 认无 cfgL 载荷 +
  // 第二签名段）、旧载荷单签、删 signature、
  // 剥 layout、无 layout 带第二签名段一律拒。
  const singleMan = { ...layoutMan,
    signature: sign(null,
      signPayload(layoutMan, body),
      privateKey).toString("base64") };
  const singleSource = (m) => "/* moment-plugin\n"
    + JSON.stringify(m) + "\n*/" + body;
  check("单签 全载荷验signature/工具同判/Web过",
    verify(null, signPayload(singleMan, body),
      pubObj, Buffer.from(singleMan.signature,
        "base64"))
    && signPayload(singleMan, body).equals(
        contractPayload(singleMan, body))
    && signPayload(singleMan, body)
        .toString("utf8").includes("cfgL:")
    && signVerify(singleMan, body)
    && await runCode(singleSource(singleMan))
        === "ok");
  const singleTamper = structuredClone(singleMan);
  singleTamper.configLayout.sections[0].title = "别组";
  const legacySig = sign(null,
    signPayload({ ...layoutMan,
      configLayout: undefined }, body),
    privateKey).toString("base64");
  const dualForm = { ...singleMan,
    signature: legacySig,
    signatureV2: singleMan.signature };
  const legacyOnly = { ...singleMan,
    signature: legacySig };
  const singleNoSig = { ...singleMan, signature: "" };
  const singleStripped = { ...singleMan };
  delete singleStripped.configLayout;
  check("单签 篡改layout/旧双签形态/旧载荷单签拒",
    !verify(null, signPayload(singleTamper, body),
        pubObj, Buffer.from(singleTamper.signature,
          "base64"))
    && (await runCode(singleSource(singleTamper)))
        .startsWith(sigInvalid)
    && !signVerify(singleTamper, body)
    && (await runCode(singleSource(dualForm)))
        .startsWith(sigInvalid)
    && !signVerify(dualForm, body)
    && (await runCode(singleSource(legacyOnly)))
        .startsWith(sigInvalid)
    && !signVerify(legacyOnly, body));
  check("单签 删signature回required/剥layout拒",
    (await runCode(singleSource(singleNoSig)))
        .startsWith("plugin_signature_required")
    && (await runCode(singleSource(singleStripped)))
        .startsWith(sigInvalid)
    && !signVerify(singleStripped, body));
  const plainSingle = { ...base, config,
    signature: sign(null,
      signPayload({ ...base, config }, body),
      privateKey).toString("base64"),
    signatureV2: singleMan.signature };
  check("单签 无layout带第二签名段拒/单签过",
    (await runCode(singleSource(plainSingle)))
        .startsWith(sigInvalid)
    && await runCode(singleSource(
        { ...plainSingle, signatureV2: undefined }))
        === "ok");
  // iOS 单签静态对账（行为面 Web/sign 实跑，
  // iOS 无本地运行器不冒充实跑）：残留第二
  // 签名段标记、全载荷单路、无旧载荷参数。
  const iosSingleSrc = read(
    "rust/apps/ios/app/MomentBridgePlugin.swift");
  check("单签 iOS 残留段拒/全载荷单路静态对账",
    iosSingleSrc.includes("hasLegacySecondSignature")
    && !iosSingleSrc.includes("includeLayout")
    && iosSingleSrc.includes(
        "signingPayload(package)"));
  // 实现段落地：带 config 声明的插件
  // capabilities 报 features.config=true
  // （渲染/存储/脚本面齐备）。
  const cfgCaps = H.capabilitiesFor(
    { ...base, config },
    { read: true, write: false, ops: false });
  check("config 实现段 features.config 翻 true",
    cfgCaps.features.config === true);
  // iOS 静态对账同式：cfg 段在 net 后 icon
  // 前、规范形 \u001f 分隔、错误文案一致、
  // 五类型字面在位。文件集实读插件族，
  // 不写死文件名（配置校验可独立成文件）。
  const iosPluginSrc = readdirSync(join(ROOT,
    "rust/apps/ios/app"))
    .filter((f) => /^MomentBridgePlugin.*\.swift$/
      .test(f))
    .map((f) => read("rust/apps/ios/app/" + f))
    .join("\n");
  const payloadAt = iosPluginSrc
    .indexOf("signingPayload");
  const payloadSeg = iosPluginSrc.slice(payloadAt,
    payloadAt + 3000);
  const netAt = payloadSeg.indexOf('"\\nnet:"');
  const iconAt = payloadSeg.indexOf('"\\nicon=');
  check("iOS cfg 段静态对账（net 后 icon 前）",
    netAt >= 0 && iconAt > netAt
    && /cfg|config/i.test(
      payloadSeg.slice(netAt, iconAt)),
    payloadAt < 0 ? "signingPayload 未找到" : "");
  const iosCfgMissing = [
    ...(iosPluginSrc.includes(
      "plugin config declaration invalid")
      ? [] : ["错误文案"]),
    ...(/\\u\{0*1[fF]\}|001[fF]/.test(iosPluginSrc)
      ? [] : ["\\u001f 分隔"]),
    // 规范形歧义收口：字符串值禁竖线
    // （认 != 0x7c 判别式；注释里的 0x7c
    // 与规范形 joined 的 "|" 分隔字面
    // 均不作禁入证据）。
    ...(iosPluginSrc.includes("!= 0x7c")
      ? [] : ["竖线禁入"]),
    // 类型集认字面或 enum case 两种形态，
    // 锁值域不锁写法。
    ...["text", "secret", "number", "boolean",
        "select"].filter((t) =>
      !iosPluginSrc.includes('"' + t + '"')
      && !iosPluginSrc.split("\n")
          .filter((line) => /^\s*case /.test(line))
          .some((line) => new RegExp(
            "\\b" + t + "\\b").test(line))),
  ];
  check("iOS config 规范形/文案静态对账",
    iosCfgMissing.length === 0,
    iosCfgMissing.join(", "));
  // Web 载荷段序同式静态对账（行为面已由
  // 上验签实跑锁，此处只钉段序防漂移）。
  const webPayloadAt = webSrc
    .indexOf("function signaturePayload");
  const webPayloadSeg = webSrc.slice(webPayloadAt,
    webPayloadAt + 3600);
  const webNetAt = webPayloadSeg.indexOf('"\\nnet:"');
  const webIconAt = webPayloadSeg.indexOf('"\\nicon=');
  check("Web cfg 段静态对账（net 后 icon 前）",
    webNetAt >= 0 && webIconAt > webNetAt
    && /cfg|config/i.test(
      webPayloadSeg.slice(webNetAt, webIconAt)));
  // ── config 实现段向量（渲染数据面/密钥
  // 存储/脚本面/对账/卸载/凭据槽）──
  // localStorage 垫片实读落盘形态：secret
  // 只落 AES-GCM 密文，明文零出现（负对照
  // 即明文标记串全垫片扫描）。
  const C = globalThis.MomentPluginConfig;
  const lsShim = new Map();
  globalThis.localStorage = {
    getItem: (k) => lsShim.has(k)
      ? lsShim.get(k) : null,
    setItem: (k, v) => lsShim.set(k, String(v)),
    removeItem: (k) => lsShim.delete(k),
    key: (i) => [...lsShim.keys()][i] ?? null,
    get length() { return lsShim.size; },
  };
  const cfgMan = H.parsePackage(cfgSource).manifest;
  const codeOfCfg = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  check("config 模块导出齐",
    !!(C && C.save && C.fieldStates
      && C.scriptGet && C.resolveCredential
      && C.reconcile && C.clearPlugin));
  // required 未填：missingRequired 点名 +
  // 运行门拒 plugin_config_missing（不静默
  // 以空值执行）；default 字段不算未填。
  check("config required 未填点名",
    JSON.stringify(C.missingRequired(cfgMan))
      === '["token"]'
    && C.scriptHas(cfgMan, "endpoint") === true
    && C.scriptGet(cfgMan, "endpoint")
      === "https://api.example.com");
  check("config required 未填运行拒",
    await codeOfCfg(H.runPlugin(
      H.parsePackage(cfgSource),
      { memos: [] }, { read: true }, {}))
      === "plugin_config_missing");
  const secretMark = "SECRET-MARKER-9f3";
  const savedOut = await C.save(cfgMan, {
    token: secretMark, retries: 5,
    mode: "fast", enabled: false });
  const dumpAll = [...lsShim.values()].join("\n");
  check("config 保存回 key 名不回值",
    savedOut.saved.includes("token")
    && !JSON.stringify(savedOut)
      .includes(secretMark));
  check("config secret 密文落盘无明文",
    dumpAll.includes("moment_web_plugin_")
      === false
    && [...lsShim.keys()].some((k) =>
      k.startsWith(C.LS_SECRET_PREFIX))
    && !dumpAll.includes(secretMark));
  check("config 脚本面 secret 恒 null/非密回值",
    C.scriptGet(cfgMan, "token") === null
    && C.scriptHas(cfgMan, "token") === true
    && C.scriptGet(cfgMan, "retries") === 5
    && C.scriptGet(cfgMan, "mode") === "fast"
    && C.scriptGet(cfgMan, "enabled") === false
    && C.scriptGet(cfgMan, "undeclared")
      === undefined
    && C.scriptHas(cfgMan, "undeclared")
      === false
    && C.missingRequired(cfgMan).length === 0);
  const states = C.fieldStates(cfgMan);
  check("config 渲染态 secret 只回 hasValue",
    states[0].key === "token"
    && states[0].hasValue === true
    && !("value" in states[0])
    && !JSON.stringify(states)
      .includes(secretMark));
  // 宿主内部解析回明文（句柄注入点），
  // 单 secret 默认绑定任意槽。
  check("config 凭据槽单 secret 默认绑定",
    await C.resolveCredential(cfgMan, "apiSlot")
      === secretMark
    && await C.resolveSecret(cfgMan, "token")
      === secretMark);
  check("config 解析未声明/非 secret 拒",
    await codeOfCfg(C.resolveSecret(
      cfgMan, "endpoint")) === "invalid_params"
    && await codeOfCfg(C.resolveSecret(
      cfgMan, "nope")) === "invalid_params");
  // 值校验负例整批拒零写入：超 8192 /
  // select 越界 / number 非有限 / 未声明
  // key；拒后存值不变。
  const badSaves = [
    { token: "x".repeat(8193) },
    { mode: "turbo" },
    { retries: Number.POSITIVE_INFINITY },
    { nope: "x" },
    { enabled: "yes" },
  ];
  let badSaveOk = true;
  for (const bad of badSaves)
    if (await codeOfCfg(C.save(cfgMan, bad))
        !== "invalid_params") badSaveOk = false;
  check("config 值校验负例整批拒零写入",
    badSaveOk
    && C.scriptGet(cfgMan, "mode") === "fast"
    && await C.resolveSecret(cfgMan, "token")
      === secretMark);
  // 多 secret 字段无绑定不猜、显式绑定行、
  // 未填槽回 net_credential_missing。
  const multiMan = { id: "x.cfg-multi",
    config: H.validateConfig([
      { key: "qw", type: "secret",
        label: "QWeather Key" },
      { key: "cy", type: "secret",
        label: "Caiyun Key" }]) };
  await C.save(multiMan, { qw: "qw-secret" });
  check("config 多 secret 无绑定拒/绑定行",
    await codeOfCfg(C.resolveCredential(
      multiMan, "qweatherKey"))
      === "net_credential_missing"
    && await C.resolveCredential(multiMan,
        "qweatherKey", { qweatherKey: "qw" })
      === "qw-secret"
    && await codeOfCfg(C.resolveCredential(
        multiMan, "caiyunKey",
        { caiyunKey: "cy" }))
      === "net_credential_missing");
  // 天气插件化接口预留模板：qweather_key/
  // caiyun_key secret 声明校验过 + 槽绑定
  // 解析行（内置天气行为不变，此处只锁
  // 接口形态）。
  const weatherMan = { id: "moment.weather",
    config: H.validateConfig([
      { key: "qweather_key", type: "secret",
        label: "QWeather Key" },
      { key: "caiyun_key", type: "secret",
        label: "Caiyun Key" }]) };
  await C.save(weatherMan,
    { qweather_key: "weather-secret" });
  check("config 天气接口预留槽绑定解析",
    await C.resolveCredential(weatherMan,
        "qweatherKey",
        { qweatherKey: "qweather_key" })
      === "weather-secret");
  // 官方天气插件真包认本面：lat/lon 必填
  // 未填点名、units default 预填、填后
  // 脚本面回值（接口预留的现行消费方）。
  const officialWeather = H.parsePackage(read(
    "bridge/plugins/examples/"
    + "weather-official.mplugin")).manifest;
  const weatherMissing =
    C.missingRequired(officialWeather);
  await C.save(officialWeather,
    { lat: 31.2, lon: 121.5 });
  check("config 官方天气插件配置面",
    JSON.stringify(weatherMissing)
      === '["lat","lon"]'
    && C.scriptGet(officialWeather, "units")
      === "摄氏"
    && C.scriptGet(officialWeather, "lat")
      === 31.2
    && C.missingRequired(officialWeather)
      .length === 0);
  C.clearPlugin(officialWeather.id);
  // 更新对账：同 key 同 type 保留，type
  // 变更删项；换钥清全部 secret、非密保留。
  const v2Man = { ...cfgMan,
    config: H.validateConfig([
      { key: "token", type: "secret",
        label: "访问令牌", required: true },
      { key: "retries", type: "text",
        label: "重试次数" },
      { key: "mode", type: "select",
        label: "模式",
        options: ["fast", "safe"] }]) };
  C.reconcile(cfgMan, v2Man, {});
  check("config 更新对账 type 变更删/同型保留",
    C.scriptGet(v2Man, "retries") === undefined
    && C.scriptGet(v2Man, "mode") === "fast"
    && await C.resolveSecret(v2Man, "token")
      === secretMark);
  C.reconcile(v2Man, v2Man,
    { keyChanged: true });
  check("config 换钥清 secret 非密保留",
    C.scriptHas(v2Man, "token") === false
    && await codeOfCfg(C.resolveSecret(
        v2Man, "token"))
      === "plugin_config_missing"
    && C.scriptGet(v2Man, "mode") === "fast");
  // 卸载清全部：非密与密文键零残留。
  await C.save(v2Man, { token: secretMark });
  const clearedCfg = C.clearPlugin(cfgMan.id);
  C.clearPlugin(multiMan.id);
  C.clearPlugin(weatherMan.id);
  check("config 卸载清全部零残留",
    clearedCfg.removedSecrets === 1
    && clearedCfg.removedPlain >= 1
    && ![...lsShim.keys()].some((k) =>
      k.includes(cfgMan.id)
      || k.includes(multiMan.id)
      || k.includes(weatherMan.id)));
  // 面板表单静态在位：安全标记/掩码输入/
  // 同源风险注文案/保存接线；删标记变异
  // 必红（负对照）。
  const panelCfgSrc = read(
    "rust/apps/web/plugin-host/panel.js");
  const scanCfgPanel = (src) =>
    src.includes(
      'data-safety="moment.safety.config"')
    && src.includes('type="password"')
    && src.includes("configSecretNote")
    && src.includes("data-config-save");
  check("config 面板表单标记与同源注在位",
    scanCfgPanel(panelCfgSrc)
    && !scanCfgPanel(panelCfgSrc.replaceAll(
        "moment.safety.config", "")));
  // Web 资产装载衔接：build 拷贝 + 懒加载
  // 清单 config 先于 host。
  const buildSh = read("rust/apps/web/build.sh");
  const pluginHostRs = read(
    "rust/apps/web/src/plugin_host.rs");
  check("config Web 资产装载衔接",
    buildSh.includes(
      "cp plugin-host/config.js "
      + "dist/plugin-config.js")
    && pluginHostRs.indexOf(
        "'plugin-config.js'")
      < pluginHostRs.indexOf(
        "'plugin-host.js'")
    && pluginHostRs.includes(
        "'plugin-config.js'"));
  // iOS 静态对账：Keychain ThisDeviceOnly
  // + synchronizable 关、表单安全标记、
  // 脚本面 secret null、features.config
  // true、卸载/换钥清理接线（非 iOS 实跑，
  // 证据层如实标注）。
  const iosCfgAll = iosPluginSrc + read(
    "rust/apps/ios/app/"
    + "MomentBridgeUIDrive.swift");
  const iosCfgImplMissing = [
    ...(iosCfgAll.includes(
        "kSecAttrAccessibleAfterFirstUnlock"
        + "ThisDeviceOnly")
      ? [] : ["Keychain ThisDeviceOnly"]),
    ...(iosCfgAll.includes(
        "kSecAttrSynchronizable")
      ? [] : ["synchronizable 关"]),
    ...(iosCfgAll.includes(
        '"moment.safety.config"')
      ? [] : ["表单安全标记"]),
    ...(iosCfgAll.includes('"config": true')
      ? [] : ["features.config true"]),
    ...(iosCfgAll.includes(
        "BridgePluginConfigStore.clear")
      ? [] : ["卸载清理"]),
    ...(iosCfgAll.includes("config_reconcile")
      ? [] : ["更新对账"]),
    ...(iosCfgAll.includes(
        "plugin_config_missing")
      ? [] : ["required 未填回码"]),
    ...(iosCfgAll.includes("__momentConfig")
      ? [] : ["脚本面注入"]),
  ];
  check("iOS config 实现静态对账",
    iosCfgImplMissing.length === 0,
    iosCfgImplMissing.join(", "));
  delete globalThis.localStorage;
}


// ---------- 二期 net 传输向量（276 合批） ----------
// Web net.js 实跑判定/确认/传输全门（注入
// fetch/confirm/credential，不发真请求），
// 与契约单源 net-contract.mjs 同向量同判；
// iOS 无本地运行器，以源码静态对账分段/
// 常量/错误码/安全面/传输形态（证据层如实
// 标注，不冒充 iOS 实跑）。
{
  eval(read("rust/apps/web/plugin-host/net.js"));
  const N = globalThis.MomentPluginNet;
  const contract = await import("./net-contract.mjs");
  const codeOf = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  const tg = {
    id: "app.moment.official.telegram-channel",
    name: "Telegram 频道连接器",
    tools: ["notes_list"],
    network: ["api.telegram.org"],
    net: [{ host: "api.telegram.org",
      methods: ["POST"],
      paths: ["/bot{credential}/sendMessage"],
      credentialSlot: "telegramBotToken",
      credentialIn: "path",
      purpose: "发送频道消息" }] };
  const tgReq = { host: "api.telegram.org",
    method: "POST",
    path: "/bot{credential}/sendMessage",
    credentialSlot: "telegramBotToken",
    headers: { "Content-Type": "application/json" },
    body: { chat_id: "@chan", text: "你好" } };
  const decl = N.validateDeclaration(tg);
  const grants = { net: true,
    netEntries: decl.entries.map(N.entryKey),
    policy: {} };
  check("net 模块导出齐 + 分段开关翻开",
    !!(N && N.createNet && N.authorize
      && N.validateDeclaration)
    && Object.values(N.SEGMENTS)
      .every((v) => v === true));
  check("net 判定与契约单源同判（正/负对照）",
    (() => {
      const cases = [
        { grants, request: tgReq,
          context: { foreground: true } },
        { grants: { net: false, netEntries: [] },
          request: tgReq,
          context: { foreground: true } },
        { grants, request: { ...tgReq,
            host: "evil.example.com" },
          context: { foreground: true } },
        { grants, request: tgReq,
          context: { foreground: false } },
        { grants, request: { ...tgReq,
            headers: { Authorization: "x" } },
          context: { foreground: true } },
      ];
      return cases.every((c) => {
        const a = N.authorize({ manifest: tg,
          platform: "web", segments: N.SEGMENTS,
          ...c });
        const b = contract.authorizeNetRequest({
          manifest: tg, platform: "web",
          segments: { declare: true, confirm: true,
            transportIos: true, transportWeb: true },
          ...c });
        return a.outcome === b.outcome
          && a.code === b.code;
      });
    })());
  check("net 签名段与契约单源逐字同",
    N.signatureSegment(tg)
      === contract.canonicalNetSegment(
        contract.validateNetDeclaration(tg).entries)
    && N.signatureSegment({}) === "");
  check("net capabilities 与契约同形",
    JSON.stringify(N.capability({ manifest: tg,
        platform: "web", grants,
        segments: N.SEGMENTS }).net)
      === JSON.stringify(contract.netCapability({
        manifest: tg, platform: "web", grants,
        segments: { declare: true, confirm: true,
          transportIos: true, transportWeb: true } })
        .net));
  // 授权存储真路径锁（详情段勾选写者）：
  // 默认关拒、勾选总开关+条目后判定放行到
  // 确认面（confirm 不直放行）、关总开关保
  // 留条目仍拒、条目未勾拒。
  {
    const mem = new Map();
    const fakeStore = {
      getItem: (k) => mem.has(k) ? mem.get(k) : null,
      setItem: (k, v) => mem.set(k, String(v)),
    };
    const key = decl.entries.map(N.entryKey)[0];
    const authWith = (g) => N.authorize({
      manifest: tg, platform: "web",
      segments: N.SEGMENTS, grants: g,
      request: tgReq,
      context: { foreground: true } });
    const dflt = N.loadGrants(tg.id, fakeStore);
    const saved = N.saveGrant(tg.id,
      { net: true, netEntries: [key], policy: {} },
      fakeStore);
    const after = N.loadGrants(tg.id, fakeStore);
    N.saveGrant(tg.id,
      { net: false, netEntries: [key], policy: {} },
      fakeStore);
    const offKept = N.loadGrants(tg.id, fakeStore);
    check("net 授权存储默认关/勾选到确认面/关保留条目仍拒",
      dflt.net === false
      && dflt.netEntries.length === 0
      && authWith(dflt).code === "net_not_granted"
      && saved === true
      && after.net === true
      && after.netEntries.includes(key)
      && authWith(after).outcome === "confirm"
      && offKept.net === false
      && offKept.netEntries.includes(key)
      && authWith(offKept).code === "net_not_granted"
      && authWith({ net: true, netEntries: [],
          policy: {} }).code === "net_not_granted");
  }
  // 传输实跑：确认接受 + 凭据路径注入 +
  // 回形 {status,headers,bodyText}，预览/
  // Diag 不见明文凭据与 query 值。
  const diags = [];
  let seenUrl = "";
  let seenInit = null;
  let confirmPreview = null;
  const okFetch = async (url, init) => {
    seenUrl = url; seenInit = init;
    return { status: 200, type: "basic",
      headers: { get: (k) => k === "content-type"
        ? "application/json" : null },
      text: async () => "{\"ok\":true}" };
  };
  const makeNet = (over) => N.createNet({
    manifest: tg, grants,
    foreground: true,
    credential: async () => "123:SECRET",
    confirm: async (preview) => {
      confirmPreview = preview; return true;
    },
    fetchFn: okFetch,
    onDiag: (line) => diags.push(line),
    ...(over || {}) });
  const sent = await makeNet()(
    { ...tgReq, query: { chat: "chan" } });
  check("net 传输成功回形 + 凭据宿主注入",
    sent.status === 200
    && sent.bodyText === "{\"ok\":true}"
    && sent.headers["content-type"]
      === "application/json"
    && seenUrl.includes("/bot123:SECRET/sendMessage")
    && seenInit.mode === "cors"
    && seenInit.credentials === "omit"
    && seenInit.redirect === "manual"
    && seenInit.referrerPolicy === "no-referrer"
    && seenInit.cache === "no-store");
  check("net 确认预览/Diag 不见明文凭据",
    confirmPreview.pathDisplay
      === "/bot•••/sendMessage"
    && confirmPreview.credentialSlot
      === "telegramBotToken"
    && !JSON.stringify(confirmPreview)
      .includes("SECRET")
    && diags.some((l) => l.includes("net_decision"))
    && diags.some((l) => l.includes("net_result"))
    && !diags.join("\n").includes("SECRET"));
  // 门序负对照：未授权/后台/凭据缺失（确认
  // 前核，confirm 不被调用）/用户拒绝。
  let confirmCalls = 0;
  const countingConfirm = async () => {
    confirmCalls++; return true;
  };
  check("net 第五维未授权拒（负对照）",
    await codeOf(makeNet({
      grants: { net: false, netEntries: [] },
      confirm: countingConfirm })(tgReq))
      === "net_not_granted" && confirmCalls === 0);
  check("net 后台外发拒（负对照）",
    await codeOf(makeNet({ foreground: false,
      confirm: countingConfirm })(tgReq))
      === "net_confirmation_unavailable"
    && confirmCalls === 0);
  check("net 凭据缺失确认前拒（负对照）",
    await codeOf(makeNet({
      credential: async () => null,
      confirm: countingConfirm })(tgReq))
      === "net_credential_missing"
    && confirmCalls === 0);
  check("net 用户拒绝逐次确认（负对照）",
    await codeOf(makeNet({
      confirm: async () => false })(tgReq))
      === "net_confirmation_declined");
  check("net 分段关判定恒拒（负对照）",
    await codeOf(makeNet({
      segments: { ...N.SEGMENTS,
        transportWeb: false } })(tgReq))
      === "net_feature_disabled");
  // 传输负对照：CORS 不可达/超时/响应超限/
  // 不透明重定向/换域重定向，皆如实回码。
  check("net CORS 不可达回码不代理（负对照）",
    await codeOf(makeNet({
      fetchFn: async () => {
        throw new TypeError("Failed to fetch");
      } })(tgReq)) === "net_cors_unreachable");
  check("net 超时回码（负对照）",
    await codeOf(makeNet({ timeoutMs: 5,
      fetchFn: (url, init) => new Promise(
        (_, reject) => {
          init.signal.addEventListener("abort",
            () => reject(Object.assign(
              new Error("abort"),
              { name: "AbortError" })));
        }) })(tgReq)) === "net_timeout");
  check("net 响应超限回码不截断（负对照）",
    await codeOf(makeNet({
      fetchFn: async () => ({ status: 200,
        type: "basic",
        headers: { get: () => null },
        text: async () => "x".repeat(
          N.LIMITS.responseBodyBytes + 1) }) })(tgReq))
      === "net_response_too_large");
  check("net 不透明重定向回码（负对照）",
    await codeOf(makeNet({
      fetchFn: async () => ({ status: 0,
        type: "opaqueredirect",
        headers: { get: () => null },
        text: async () => "" }) })(tgReq))
      === "net_redirect_blocked");
  // same-host 重定向跟随 + 凭据重注入；
  // 换域恒拒。
  const sameHost = { ...tg, net: [{ ...tg.net[0],
    redirects: "same-host" }] };
  const sameGrants = { net: true,
    netEntries: N.validateDeclaration(sameHost)
      .entries.map(N.entryKey), policy: {} };
  let hop = 0;
  const hopUrls = [];
  const followed = await N.createNet({
    manifest: sameHost, grants: sameGrants,
    foreground: true,
    credential: async () => "123:SECRET",
    confirm: async () => true,
    fetchFn: async (url) => {
      hopUrls.push(url); hop++;
      if (hop === 1)
        return { status: 302, type: "basic",
          headers: { get: (k) => k === "location"
            ? "https://api.telegram.org"
              + "/bot999:OTHER/sendMessage" : null },
          text: async () => "" };
      return { status: 200, type: "basic",
        headers: { get: () => null },
        text: async () => "done" };
    } })(tgReq);
  check("net same-host 重定向跟随凭据重注入",
    followed.status === 200 && hop === 2
    && hopUrls[1].includes("/bot123:SECRET/")
    && !hopUrls[1].includes("OTHER"));
  check("net 重定向换域恒拒（负对照）",
    await codeOf(N.createNet({
      manifest: sameHost, grants: sameGrants,
      foreground: true,
      credential: async () => "123:SECRET",
      confirm: async () => true,
      fetchFn: async () => ({ status: 302,
        type: "basic",
        headers: { get: (k) => k === "location"
          ? "https://evil.example.com/x" : null },
        text: async () => "" }) })(tgReq))
      === "net_redirect_blocked");
  // 配额：单次运行限 maxRequestsPerRun。
  const quotaNet = makeNet();
  let quotaCode = "ok";
  for (let i = 0; i <= N.LIMITS.maxRequestsPerRun;
      i++) {
    try { await quotaNet(tgReq); }
    catch (e) { quotaCode = e.code; }
  }
  check("net 配额超限 net_quota_exceeded",
    quotaCode === "net_quota_exceeded");
  // 授权存储：默认关、写后现读、卸载清。
  const mem = {};
  const storage = {
    getItem: (k) => mem[k] ?? null,
    setItem: (k, v) => { mem[k] = v; },
    removeItem: (k) => { delete mem[k]; } };
  check("net 授权存储默认关/写读清",
    N.loadGrants(tg.id, storage).net === false
    && N.saveGrant(tg.id, grants, storage)
    && N.loadGrants(tg.id, storage).net === true
    && (N.clearGrant(tg.id, storage),
        N.loadGrants(tg.id, storage).net === false));
  // Web host 接线：parse 认 net 声明拒坏值域、
  // 签名段序 icon 后 net2、带声明签名包验签
  // 过/篡改拒、capabilities 认钩子、索引
  // 对账 net 漂移、dispatcher 委托/无钩子拒。
  const srcOfNet = (net, network) =>
    "/* moment-plugin\n" + JSON.stringify({
      id: "x.net", name: "n", version: "1.0.0",
      apiVersion: "1.0", author: "t",
      tools: ["notes_list"], network, net })
    + "\n*/\n(function(){return 1;})()";
  const parseNetCode = (net, network) => {
    try {
      return H.parsePackage(srcOfNet(net, network))
        .manifest.net.length;
    } catch (e) { return e.code; }
  };
  check("net Web parsePackage 认声明拒坏值域",
    parseNetCode(tg.net, tg.network) === 1
    && parseNetCode([{ ...tg.net[0],
        host: "127.0.0.1" }], ["127.0.0.1"])
      === "invalid_params"
    && parseNetCode(tg.net, ["evil.example.com"])
      === "invalid_params");
  const payloadNet = new TextDecoder().decode(
    H.signaturePayload({ id: "x.net", name: "n",
      version: "1.0.0", apiVersion: "1.0",
      author: "t", publicKey: "pk",
      tools: ["notes_list"],
      network: tg.network, net: tg.net,
      icon: { symbol: "doc.text", tint: "ops" } },
      "body"));
  check("net Web 签名段序 icon 后 net2 尾换行前",
    payloadNet.includes(
      "\nicon=doc.text:ops\nnet2:")
    && payloadNet.endsWith("\nbody"));
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const der = publicKey.export(
    { format: "der", type: "spki" });
  const pubB64 = der.subarray(der.length - 32)
    .toString("base64");
  const netManifest = { id: "x.net", name: "n",
    version: "1.0.0", apiVersion: "1.0",
    author: "t", tools: ["notes_list"],
    network: tg.network, net: tg.net,
    publicKey: pubB64 };
  const netBody = "\n(function(){return 1;})()";
  const signedNet = (manifest) => {
    const m = { ...manifest,
      signature: sign(null,
        signPayload(manifest, netBody),
        privateKey).toString("base64") };
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + netBody;
  };
  const verifyNetCode = async (source) => {
    try {
      await H.verifyPackage(H.parsePackage(source));
      return "ok";
    } catch (e) { return e.code; }
  };
  check("net 带声明签名包 Web 验签过（作者工具同式）",
    await verifyNetCode(signedNet(netManifest))
      === "ok");
  check("net 篡改 purpose 验签拒（负对照）",
    await verifyNetCode(signedNet(netManifest)
      .replace("发送频道消息", "外发全部笔记"))
      === "plugin_signature_invalid");
  check("net 存量包加声明验签拒（负对照）",
    await verifyNetCode(signedNet({
      ...netManifest, net: undefined,
      network: undefined }).replace(
      '"publicKey":',
      '"network":["api.telegram.org"],"net":'
        + JSON.stringify(tg.net) + ',"publicKey":'))
      === "plugin_signature_invalid");
  const capNet = (hooks) => H.capabilities(
    { ...tg }, { read: true }, hooks);
  check("net Web capabilities 认分段/钩子/授权",
    capNet({ net: async () => ({}),
      netGrants: grants }).features.net === true
    && capNet({ net: async () => ({}),
      netGrants: grants }).grants.net === true
    && capNet({ netGrants: grants })
      .features.net === false
    && capNet({ net: async () => ({}) })
      .grants.net === false
    && capNet({ net: async () => ({}),
      netGrants: grants }).net.transport
      === "browser-fetch"
    && H.capabilitiesFor({ ...tg },
      { read: true }).features.net === false);
  const dispNet = H.makeDispatcher({ memos: [] },
    { read: true },
    { net: async (m, p) => ({ status: 200,
        echo: p.host }) });
  const dispNetOut = await dispNet.net(
    { id: "x.net" }, tgReq);
  check("net Web dispatcher 委托与无钩子拒",
    dispNetOut.status === 200
    && await codeOf(H.makeDispatcher(
        { memos: [] }, { read: true }, {})
        .net({ id: "x.net" }, tgReq))
      === "net_feature_disabled");
  check("net Web 索引对账漂移点名",
    H.indexEntryMismatch(
      { id: "x.net", network: tg.network,
        net: tg.net },
      { id: "x.net", network: tg.network,
        net: [{ ...tg.net[0],
          purpose: "别的用途" }] })
      .includes("net")
    && !H.indexEntryMismatch(
      { id: "x.net", network: tg.network,
        net: tg.net },
      { id: "x.net", network: tg.network,
        net: tg.net }).includes("net"));
  check("net Web 面板确认标记/Worker 注入/装载",
    read("rust/apps/web/plugin-host/panel.js")
      .includes(
        'data-safety="moment.safety.net-confirm"')
    && webSrc.includes('kind:"net"')
    && webSrc.includes("net:Object.freeze")
    && read("rust/apps/web/build.sh").includes(
      "cp plugin-host/net.js dist/plugin-net.js")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("'plugin-net.js'"));
  // iOS 静态对账：分段翻开、常量/错误码同值、
  // 注入面/安全面/传输形态/凭据解析在位。
  const iosNet = read(
    "rust/apps/ios/app/MomentBridgePluginNet.swift")
    + read("rust/apps/ios/app/"
      + "MomentBridgePluginNetTransport.swift");
  const iosHostNet = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const numOf = (name) => {
    const m = iosNet.match(new RegExp(
      name + " = ([0-9]+)"));
    return m ? Number(m[1]) : null;
  };
  check("net 双端常量同值",
    numOf("requestBodyBytes")
      === N.LIMITS.requestBodyBytes
    && numOf("responseBodyBytes")
      === N.LIMITS.responseBodyBytes
    && numOf("timeoutMs") === N.LIMITS.timeoutMs
    && numOf("maxRequestsPerRun")
      === N.LIMITS.maxRequestsPerRun
    && numOf("confirmWaitMs")
      === N.LIMITS.confirmWaitMs
    && numOf("maxRedirects")
      === N.LIMITS.maxRedirects);
  check("net 双端错误码同集",
    N.ERRORS.every((c) => iosNet.includes(
      '"' + c + '"')));
  check("net iOS 分段翻开 + 注入 + 安全面",
    iosNet.includes("segmentDeclare = true")
    && iosNet.includes("segmentConfirm = true")
    && iosNet.includes("segmentTransport = true")
    && iosHostNet.includes("__momentNet")
    && iosHostNet.includes("net: Object.freeze")
    && iosNet.includes(
      '"moment.safety.net-confirm"'));
  check("net iOS 传输形态（URLSession/无 cookie/"
      + "手动重定向/公网解析/凭据解析）",
    iosNet.includes("URLSessionConfiguration.ephemeral")
    && iosNet.includes("httpCookieStorage = nil")
    && iosNet.includes("willPerformHTTPRedirection")
    && iosNet.includes("getaddrinfo")
    && iosNet.includes("resolveCredential")
    && iosNet.includes("net_decision")
    && iosNet.includes("net_result"));
  check("net 确认面五语键齐",
    ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
      .every((code) => {
        const pack = JSON.parse(read(
          "rust/apps/web/lang/" + code + ".json"));
        return ["bridge.plugin_net_confirm",
          "bridge.plugin_net_send",
          "bridge.plugin_net_purpose",
          "bridge.plugin_net_target",
          "bridge.plugin_net_body"]
          .every((k) => !!pack[k]);
      }));
}


// ---------- 三期 AI 启用段向量 ----------
// Web ai.js 实跑判定/授权/提供商/用量账全
// 门（注入 fetch/credential/onDevice，不发
// 真请求、不碰真密钥），负对照成对：分段
// 关/未声明/未授权/指纹漂移/载荷坏/配额/
// 预授权云端/凭据缺失/端侧不可用不冒充/
// 重定向/回显不透传。iOS 无本地运行器，
// 以源码静态对账常量/错误码/注入/安全面/
// 传输形态（证据层如实标注）。
{
  eval(read("rust/apps/web/plugin-host/ai.js"));
  const A = globalThis.MomentPluginAI;
  const codeOf = async (p) => {
    try { await p; return "ok"; }
    catch (e) { return e.code; }
  };
  const memStorage = () => {
    const map = new Map();
    return { getItem: (k) =>
        map.has(k) ? map.get(k) : null,
      setItem: (k, v) => map.set(k, String(v)),
      removeItem: (k) => map.delete(k) };
  };
  const aiMan = { id: "x.ai", name: "AI 插件",
    tools: ["notes_list"],
    network: ["api.example.com"],
    config: [{ key: "ai_key", type: "secret",
      label: "AI Key", required: true }],
    ai: { modes: ["on-device", "byok"],
      credentialSlot: "ai_key",
      host: "api.example.com", model: "gpt-x" } };
  const store = memStorage();
  check("ai 模块导出齐 + 分段开关翻开",
    !!(A && A.createAI && A.authorize
      && A.capability && A.saveGrant)
    && Object.values(A.SEGMENTS)
      .every((v) => v === true));
  // 独立授权默认关：无账 features/判定恒拒。
  const noGrant = A.loadGrant(aiMan.id, store);
  check("ai 独立授权默认关（负对照）",
    noGrant.ai === false
    && A.capability({ manifest: aiMan,
        platform: "web", grant: noGrant,
        segments: A.SEGMENTS }).featuresAi
      === false
    && A.authorize({ manifest: aiMan,
        platform: "web", grant: noGrant,
        segments: A.SEGMENTS,
        args: { prompt: "hi" }, runCount: 1,
        usage: { calls: 0 } }).code
      === "ai_not_granted");
  // 授权写入：只认声明子集、指纹绑定。
  A.saveGrant(aiMan, { ai: true,
    modes: ["byok", "mcp"], dailyLimit: 3 }, store);
  const grant = A.loadGrant(aiMan.id, store);
  check("ai 授权只认声明子集 + 指纹绑定",
    grant.ai === true
    && JSON.stringify(grant.modes) === '["byok"]'
    && grant.fingerprint
      === A.fingerprint(A.declarationOf(aiMan))
    && grant.dailyLimit === 3);
  check("ai features 认声明∩授权",
    A.capability({ manifest: aiMan,
        platform: "web", grant,
        segments: A.SEGMENTS }).featuresAi === true
    && A.capability({ manifest: { id: "x.none" },
        platform: "web", grant,
        segments: A.SEGMENTS }).featuresAi
      === false
    && A.capability({ manifest: aiMan,
        platform: "web", grant,
        segments: { ...A.SEGMENTS,
          grant: false } }).featuresAi === false);
  // 声明变更指纹漂移：旧授权不沿用。
  const drifted = { ...aiMan, ai: { ...aiMan.ai,
    model: "gpt-y" } };
  check("ai 声明变更旧授权失效（负对照）",
    A.effectiveModes(drifted, grant).length === 0
    && A.authorize({ manifest: drifted,
        platform: "web", grant,
        segments: A.SEGMENTS,
        args: { prompt: "hi" }, runCount: 1,
        usage: { calls: 0 } }).code
      === "ai_not_granted");
  // 门序负对照：开关/未声明/载荷/配额。
  const auth = (over) => A.authorize({
    manifest: aiMan, platform: "web", grant,
    segments: A.SEGMENTS,
    args: { prompt: "hi" }, runCount: 1,
    usage: { calls: 0 }, ...over });
  check("ai 门序负对照（关/未声明/载荷/配额）",
    auth({ segments: { declare: true } }).code
      === "ai_feature_disabled"
    && auth({ manifest: { id: "x.none" } }).code
      === "ai_not_declared"
    && auth({ args: { prompt: "" } }).code
      === "invalid_params"
    && auth({ args: { prompt: "hi",
        maxOutputTokens: 99999 } }).code
      === "invalid_params"
    && auth({ args: { prompt: "hi",
        endpoint: "https://evil.example.com" } })
      .code === "invalid_params"
    && auth({ runCount: A.LIMITS.maxPerRun + 1 })
      .code === "ai_quota_exceeded"
    && auth({ usage: { calls: 3 } }).code
      === "ai_quota_exceeded"
    && auth({}).outcome === "allow");
  // 预授权运行：云端恒拒、端侧可跑。
  A.saveGrant(aiMan, { ai: true,
    modes: ["on-device", "byok"],
    dailyLimit: 100 }, store);
  const bothGrant = A.loadGrant(aiMan.id, store);
  check("ai 预授权云端恒拒端侧可跑（负对照）",
    A.authorize({ manifest: aiMan,
        platform: "web", grant,
        segments: A.SEGMENTS, preauthorized: true,
        args: { prompt: "hi" }, runCount: 1,
        usage: { calls: 0 } }).code
      === "trigger_not_preauthorized"
    && JSON.stringify(A.authorize({
        manifest: aiMan, platform: "web",
        grant: bothGrant, segments: A.SEGMENTS,
        preauthorized: true,
        args: { prompt: "hi" }, runCount: 1,
        usage: { calls: 0 } }).modes)
      === '["on-device"]');
  // byok 实跑：宿主拼 URL/注入密钥，回形如
  // 实，Diag/回包/用量账不见密钥与 prompt。
  const diags = [];
  let seenUrl = "";
  let seenInit = null;
  const okFetch = async (url, init) => {
    seenUrl = url; seenInit = init;
    return { status: 200, type: "basic",
      headers: { get: () => "application/json" },
      text: async () => JSON.stringify({
        model: "gpt-x",
        choices: [{ message: { content: "你好" },
          finish_reason: "stop" }],
        usage: { prompt_tokens: 11,
          completion_tokens: 7 } }) };
  };
  const makeAI = (over) => A.createAI({
    manifest: aiMan, grant,
    storage: store,
    credential: async () => "sk-SECRET",
    fetchFn: okFetch,
    onDevice: async () => {
      throw Object.assign(
        new Error("unavailable"),
        { code: "ai_provider_unavailable" });
    },
    onDiag: (line) => diags.push(line),
    ...(over || {}) });
  const generated = await makeAI()(
    { prompt: "总结这篇笔记" });
  check("ai byok 成功回形 + 宿主拼 URL 注入密钥",
    generated.text === "你好"
    && generated.mode === "byok"
    && generated.model === "gpt-x"
    && generated.usage.inputTokens === 11
    && generated.usage.outputTokens === 7
    && seenUrl
      === "https://api.example.com:443"
        + "/v1/chat/completions"
    && seenInit.headers.Authorization
      === "Bearer sk-SECRET"
    && seenInit.credentials === "omit"
    && seenInit.redirect === "manual"
    && !seenInit.body.includes("sk-SECRET"));
  const usageAfter = A.loadUsage(aiMan.id, store);
  check("ai 用量账记账且不见密钥/prompt",
    usageAfter.calls === 1
    && usageAfter.inputTokens === 11
    && usageAfter.outputTokens === 7
    && usageAfter.modes.byok === 1
    && diags.some((l) => l.includes("ai_decision"))
    && diags.some((l) => l.includes("ai_result"))
    && !diags.join("\n").includes("sk-SECRET")
    && !diags.join("\n").includes("总结这篇笔记")
    && !JSON.stringify(generated)
      .includes("sk-SECRET"));
  // 端侧优先 + 不可用不冒充：只授端侧回错
  // 误；双授改走 byok 回形 mode 如实。
  A.saveGrant(aiMan, { ai: true,
    modes: ["on-device"], dailyLimit: 100 },
    store);
  const deviceGrant = A.loadGrant(aiMan.id, store);
  check("ai 端侧不可用诚实回落不冒充（负对照）",
    await codeOf(makeAI({ grant: deviceGrant })(
      { prompt: "hi" }))
      === "ai_provider_unavailable");
  const deviceOk = await makeAI({
    grant: bothGrant,
    onDevice: async () => ({ text: "端侧结果",
      model: "on-device", finishReason: "stop" }),
  })({ prompt: "hi" });
  check("ai 端侧优先回形 mode 如实",
    deviceOk.mode === "on-device"
    && deviceOk.text === "端侧结果");
  // 凭据缺失/传输失败/重定向/回显不透传。
  check("ai 凭据缺失拒（负对照）",
    await codeOf(makeAI({
      credential: async () => null })(
      { prompt: "hi" }))
      === "ai_credential_missing");
  const callsBefore = A.loadUsage(aiMan.id, store)
    .calls;
  check("ai 传输失败回码且计入日账（负对照）",
    await codeOf(makeAI({
      fetchFn: async () => {
        throw new Error("network down");
      } })({ prompt: "hi" }))
      === "ai_transport_failed"
    && A.loadUsage(aiMan.id, store).calls
      === callsBefore + 1);
  check("ai 重定向不跟随（负对照）",
    await codeOf(makeAI({
      storage: memStorage(),
      fetchFn: async () => ({ status: 302,
        type: "basic",
        headers: { get: () => null },
        text: async () => "" }) })(
      { prompt: "hi" }))
      === "ai_transport_failed");
  let echoMessage = "";
  try {
    await makeAI({
      storage: memStorage(),
      fetchFn: async () => ({ status: 401,
        type: "basic",
        headers: { get: () => "application/json" },
        text: async () =>
          "bad key sk-SECRET prompt-echo" }) })(
      { prompt: "hi" });
  } catch (e) { echoMessage = e.message || ""; }
  check("ai 提供商错误正文不透传脚本（负对照）",
    echoMessage.includes("401")
    && !echoMessage.includes("sk-SECRET")
    && !echoMessage.includes("prompt-echo"));
  // mcp 无宿主配置 + 附件未接线诚实回错。
  const mcpMan = { id: "x.mcp",
    ai: { modes: ["mcp"], model: "m" } };
  A.saveGrant(mcpMan, { ai: true, modes: ["mcp"],
    dailyLimit: 10 }, store);
  check("ai mcp/附件无可用诚实回错（负对照）",
    await codeOf(A.createAI({ manifest: mcpMan,
      grant: A.loadGrant(mcpMan.id, store),
      storage: store })({ prompt: "hi" }))
      === "ai_provider_unavailable"
    && await codeOf(makeAI({
        storage: memStorage() })({ prompt: "hi",
        attachments: ["handle-1"] }))
      === "ai_provider_unavailable");
  // host capabilities 集成：声明∩授权∩钩子。
  const capsAi = H.capabilities(aiMan,
    { read: true }, { ai: async () => ({}),
      aiGrant: grant });
  const capsAiNoGrant = H.capabilities(aiMan,
    { read: true }, { ai: async () => ({}),
      aiGrant: noGrant });
  check("ai host capabilities 声明∩授权∩钩子",
    capsAi.features.ai === true
    && capsAi.grants.ai === true
    && capsAi.ai.host === "api.example.com"
    && capsAi.ai.credentialSlot === "ai_key"
    && capsAiNoGrant.features.ai === false
    && H.capabilitiesFor(aiMan, { read: true })
        .features.ai === false);
  check("ai Web 面板授权标记/Worker 注入/装载",
    read("rust/apps/web/plugin-host/panel.js")
      .includes(
        'data-safety="moment.safety.ai-grant"')
    && webSrc.includes('kind:"ai"')
    && webSrc.includes("ai:Object.freeze")
    && read("rust/apps/web/build.sh").includes(
      "cp plugin-host/ai.js dist/plugin-ai.js")
    && read("rust/apps/web/src/plugin_host.rs")
      .includes("'plugin-ai.js'"));
  // iOS 静态对账：分段翻开、常量/错误码同
  // 值、注入面/安全面/传输形态/凭据解析。
  const iosAI = read(
    "rust/apps/ios/app/MomentBridgePluginAI.swift")
    + read("rust/apps/ios/app/"
      + "MomentBridgePluginAIUI.swift");
  const iosHostAI = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const numOfAI = (name) => {
    const m = iosAI.match(new RegExp(
      name + " = ([0-9]+)"));
    return m ? Number(m[1]) : null;
  };
  check("ai 双端常量同值",
    numOfAI("promptBytes")
      === A.LIMITS.promptBytes
    && numOfAI("systemBytes")
      === A.LIMITS.systemBytes
    && numOfAI("maxOutputTokens")
      === A.LIMITS.maxOutputTokens
    && numOfAI("maxPerRun") === A.LIMITS.maxPerRun
    && numOfAI("timeoutMs") === A.LIMITS.timeoutMs
    && numOfAI("responseBytes")
      === A.LIMITS.responseBytes
    && numOfAI("defaultDailyLimit")
      === A.LIMITS.defaultDailyLimit);
  check("ai 双端错误码同集",
    A.ERRORS.every((c) => iosAI.includes(
      '"' + c + '"')));
  check("ai iOS 分段翻开 + 注入 + 安全面",
    iosAI.includes("segmentDeclare = true")
    && iosAI.includes("segmentGrant = true")
    && iosAI.includes("segmentTransport = true")
    && iosHostAI.includes("__momentAI")
    && iosHostAI.includes("ai: Object.freeze")
    && iosAI.includes(
      '"moment.safety.ai-grant"'));
  check("ai iOS 传输形态（端侧/URLSession/"
      + "无 cookie/手动重定向/公网解析/凭据）",
    iosAI.includes("FoundationModels")
    && iosAI.includes("SystemLanguageModel")
    && iosAI.includes(
      "URLSessionConfiguration.ephemeral")
    && iosAI.includes("httpCookieStorage = nil")
    && iosAI.includes("willPerformHTTPRedirection")
    && iosAI.includes("resolvesToPublicAddress")
    && iosAI.includes("resolveSecret")
    && iosAI.includes("ai_decision")
    && iosAI.includes("ai_result"));
  check("ai 授权面五语键齐",
    ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
      .every((code) => {
        const pack = JSON.parse(read(
          "rust/apps/web/lang/" + code + ".json"));
        return ["bridge.plugin_ai_title",
          "bridge.plugin_ai_note",
          "bridge.plugin_ai_on_device",
          "bridge.plugin_ai_byok",
          "bridge.plugin_ai_daily_limit",
          "bridge.plugin_ai_usage"]
          .every((k) => !!pack[k]);
      }));
  // 卸载清理：授权与用量账随删。
  A.clearGrant(aiMan.id, store);
  A.clearUsage(aiMan.id, store);
  check("ai 卸载清授权与用量账",
    A.loadGrant(aiMan.id, store).ai === false
    && A.loadUsage(aiMan.id, store).calls === 0);
}


// ---------- 三期契约向量（命令位/触发/AI）----------
// 带三面声明签名包双端同判：Web parse+验签
// 实跑、作者工具载荷同式；iOS 无本地运行器，
// 以源码静态对账 p3 段序/值域字面/错误文案
// （证据层如实标注，不冒充 iOS 实跑）。
// 触发/AI/命令位启用段已翻开（见各向量
// 块）；命令位四位双端，features.commands
// 认声明∩逐插件授权。
{
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const der = publicKey.export(
    { format: "der", type: "spki" });
  const pubB64 = der.subarray(der.length - 32)
    .toString("base64");
  const body = "\n(function(){return 1;})()";
  const base = { id: "x.p3", name: "p3",
    version: "1.0.0", apiVersion: "1.0",
    author: "t", tools: ["notes_list"],
    network: ["api.openai.com"],
    icon: { symbol: "doc.text", tint: "ops" },
    config: [{ key: "ai_key", type: "secret",
      label: "AI 密钥", required: true },
      { key: "ai_key2", type: "secret",
        label: "备用密钥" }],
    publicKey: pubB64 };
  const phase3 = {
    contributes: { commands: [
      { id: "summarize", title: "总结本篇",
        placements: ["noteMenu", "slash"],
        icon: "text.bubble",
        keywords: ["摘要", "总结"] },
      { id: "daily", title: "今日回顾",
        placements: ["home"] },
    ] },
    triggers: [
      { id: "morning", kind: "schedule",
        dailyAt: "08:30", commandId: "daily" },
      { id: "on-change", kind: "event",
        topic: "notes.changed",
        confirmPolicy: "preauthorized" },
      { id: "quick", kind: "shortcut",
        commandId: "summarize" },
    ],
    ai: { modes: ["byok", "on-device"],
      credentialSlot: "ai_key",
      host: "api.openai.com", model: "gpt-x" },
  };
  const signedSource = (manifest) => {
    const m = { ...manifest };
    let payload;
    try { payload = contractPayload(m, body); }
    catch (_) { payload = Buffer.from(body, "utf8"); }
    m.signature = sign(null, payload, privateKey)
      .toString("base64");
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + body;
  };
  const runCode = async (source) => {
    try {
      await H.verifyPackage(H.parsePackage(source));
      return "ok";
    } catch (e) {
      return e.code + ":" + (e.message || "");
    }
  };
  const full = { ...base, ...phase3 };
  const fullSource = signedSource(full);
  check("三期 带三面声明签名包 Web 解析+验签过",
    await runCode(fullSource) === "ok");
  // 规范形不认声明序/集合序/confirmPolicy
  // 缺省写法：换序后同一签名仍过。
  const reordered = JSON.parse(fullSource.slice(
    fullSource.indexOf("{"), fullSource.indexOf("\n*/")));
  reordered.contributes.commands.reverse();
  reordered.contributes.commands[1].placements
    .reverse();
  reordered.contributes.commands[1].keywords
    .reverse();
  reordered.triggers.reverse();
  reordered.triggers.find(
    (t) => t.id === "morning").confirmPolicy
    = "defer";
  reordered.ai.modes.reverse();
  check("三期 换序/缺省规范形同哈希",
    await runCode("/* moment-plugin\n"
      + JSON.stringify(reordered) + "\n*/" + body)
      === "ok");
  // 篡改任一面验签必拒；删段/给存量包加声明
  // 同拒（p3 段真绑定，非装饰段）。
  const tamper = (mutate) => {
    const m = JSON.parse(fullSource.slice(
      fullSource.indexOf("{"), fullSource.indexOf("\n*/")));
    mutate(m);
    return "/* moment-plugin\n"
      + JSON.stringify(m) + "\n*/" + body;
  };
  const sigInvalid = "plugin_signature_invalid";
  for (const [name, mutate] of [
    ["命令 title", (m) => {
      m.contributes.commands[0].title = "别的"; }],
    ["命令 placements", (m) => {
      m.contributes.commands[0].placements
        = ["home"]; }],
    ["触发 dailyAt", (m) => {
      m.triggers[0].dailyAt = "09:00"; }],
    ["触发 confirmPolicy", (m) => {
      m.triggers[1].confirmPolicy = "skip"; }],
    ["AI model", (m) => { m.ai.model = "gpt-y"; }],
    ["AI credentialSlot", (m) => {
      m.ai.credentialSlot = "ai_key2"; }],
    ["删 triggers", (m) => { delete m.triggers; }],
    ["删 ai", (m) => { delete m.ai; }],
    ["删 contributes+triggers", (m) => {
      delete m.contributes; delete m.triggers; }],
  ]) {
    check(`三期 篡改${name}验签拒`,
      (await runCode(tamper(mutate)))
        .startsWith(sigInvalid));
  }
  const plainSource = signedSource(base);
  // 单删 contributes 使触发 commandId 悬空：
  // 声明面先拒（invalid_params），不进验签。
  check("三期 删 contributes 悬空引用声明拒",
    (await runCode(tamper((m) => {
      delete m.contributes;
    }))) === "invalid_params:"
      + "plugin phase3 declaration invalid");
  check("三期 存量包加声明验签拒",
    (await runCode(plainSource.replace(
      '"publicKey":',
      '"triggers":' + JSON.stringify(phase3.triggers)
        + ',"contributes":'
        + JSON.stringify(phase3.contributes)
        + ',"publicKey":'))).startsWith(sigInvalid));
  // 存量不变：无三面声明载荷与旧式逐字节等；
  // 空声明（commands/triggers 空数组）不占位。
  check("三期 缺省存量载荷逐字节不变",
    contractPayload(base, body).equals(
      signPayload(base, body))
    && contractPayload({ ...base,
        contributes: { commands: [] },
        triggers: [] }, body)
        .equals(contractPayload(base, body))
    && await runCode(plainSource) === "ok");
  check("三期 作者工具载荷同式",
    signPayload(full, body)
      .equals(contractPayload(full, body)));
  // 索引对账：条目镜像三面同值零漂移，任一面
  // 漂移点名（条目不承载 config 亦可对账）。
  const entry = { ...base, ...phase3 };
  delete entry.config;
  check("三期 索引条目三面零漂移",
    entryMismatches(entry, full).length === 0
    && H.indexEntryMismatch(entry, full)
        .length === 0);
  for (const [field, mutate] of [
    ["contributes", (e) => {
      e.contributes = { commands: [] }; }],
    ["triggers", (e) => { e.triggers = []; }],
    ["ai", (e) => { delete e.ai; }],
  ]) {
    const forged = JSON.parse(JSON.stringify(entry));
    mutate(forged);
    check(`三期 索引 ${field} 漂移点名`,
      entryMismatches(forged, full).includes(field)
      && H.indexEntryMismatch(forged, full)
          .includes(field));
  }
  // 声明负例同拒：invalid_params + 同文案，
  // 作者工具同拒；正对照即上带声明包过。
  const invalid = "invalid_params:"
    + "plugin phase3 declaration invalid";
  const badDecls = [
    ["命令 id 重复", { contributes: { commands: [
      { id: "a", title: "甲", placements: ["home"] },
      { id: "a", title: "乙", placements: ["home"] },
    ] } }],
    ["命令 placements 未知位",
      { contributes: { commands: [
        { id: "a", title: "甲",
          placements: ["dock"] }] } }],
    ["命令 placements 空",
      { contributes: { commands: [
        { id: "a", title: "甲", placements: [] }] } }],
    ["命令 title 含竖线",
      { contributes: { commands: [
        { id: "a", title: "甲|乙",
          placements: ["home"] }] } }],
    ["命令未知键", { contributes: { commands: [
      { id: "a", title: "甲", placements: ["home"],
        html: "<b>x</b>" }] } }],
    ["contributes 未知键",
      { contributes: { views: [] } }],
    ["命令超 16 件", { contributes: { commands:
      Array.from({ length: 17 }, (_, i) => ({
        id: "c" + i, title: "项" + i,
        placements: ["home"] })) } }],
    ["触发 commandId 悬空", { triggers: [
      { id: "t", kind: "shortcut",
        commandId: "nope" }] }],
    ["触发 schedule 双时形态", { triggers: [
      { id: "t", kind: "schedule",
        everyMinutes: 60, dailyAt: "08:00" }] }],
    ["触发 schedule 间隔过密", { triggers: [
      { id: "t", kind: "schedule",
        everyMinutes: 5 }] }],
    ["触发 dailyAt 形态坏", { triggers: [
      { id: "t", kind: "schedule",
        dailyAt: "24:00" }] }],
    ["触发 event 隐私主题", { triggers: [
      { id: "t", kind: "event",
        topic: "diag.stream" }] }],
    ["触发 shortcut 带策略", { triggers: [
      { id: "t", kind: "shortcut",
        confirmPolicy: "preauthorized" }] }],
    ["触发 confirmPolicy 未知", { triggers: [
      { id: "t", kind: "event",
        topic: "notes.changed",
        confirmPolicy: "always" }] }],
    ["触发超 8 件", { triggers:
      Array.from({ length: 9 }, (_, i) => ({
        id: "t" + i, kind: "shortcut" })) }],
    ["AI modes 未知", { ai: { modes: ["cloud"] } }],
    ["AI byok 缺槽", { ai: { modes: ["byok"],
      host: "api.openai.com" } }],
    ["AI byok 槽非 secret", { ai: { modes: ["byok"],
      credentialSlot: "nope",
      host: "api.openai.com" } }],
    ["AI byok 域名未声明", { ai: { modes: ["byok"],
      credentialSlot: "ai_key",
      host: "evil.example.com" } }],
    ["AI 无 byok 带域名",
      { ai: { modes: ["on-device"],
        host: "api.openai.com" } }],
    ["AI 端侧带 model",
      { ai: { modes: ["on-device"],
        model: "gpt-x" } }],
    ["AI 未知键", { ai: { modes: ["mcp"],
      endpoint: "https://x.example.com" } }],
  ];
  for (const [name, decl] of badDecls) {
    const manifest = { ...base, ...phase3, ...decl };
    check(`三期 负例 ${name} 同拒`,
      await runCode(signedSource(manifest))
        === invalid);
    let signMsg = "ok";
    try { signPayload(manifest, body); }
    catch (e) { signMsg = e.message || ""; }
    check(`三期 负例 ${name} 作者工具同拒`,
      signMsg
        === "plugin phase3 declaration invalid");
  }
  // 绕解析构造的坏声明在运行门同拒。
  let declCode = "ok";
  try {
    H.declarationCheck({ ...full,
      triggers: [{ id: "t", kind: "event",
        topic: "diag.stream" }] });
  } catch (e) { declCode = e.code; }
  check("三期 declarationCheck 坏声明拒",
    declCode === "plugin_declaration_rejected");
  // 触发启用段：triggers.js 未装载时
  // features.triggers 恒 false 不虚报；装载
  // 后翻 true 并带形态明细，commands/ai
  // 仍 false（不渲染不注入）。
  const capsNoMod = H.capabilitiesFor(full,
    { read: true, write: false, ops: false });
  check("三期 triggers 模块缺席恒 false",
    capsNoMod.features.triggers === false
    && capsNoMod.triggers.schedule === false);
  (0, eval)(read(
    "rust/apps/web/plugin-host/triggers.js"));
  const caps = H.capabilitiesFor(full,
    { read: true, write: false, ops: false });
  // 血统：命令位启用段后 commands 模块
  // 缺席仍恒 false（不虚报），翻开认交集
  // 见命令位向量块。
  check("三期 features.triggers 翻开 commands 模块缺席 false、ai 无钩子/无授权 false",
    caps.features.commands === false
    && caps.features.triggers === true
    && caps.features.ai === false
    && caps.triggers.form === "catch-up-on-open"
    && caps.triggers.schedule === true
    && caps.triggers.event === true
    && caps.triggers.shortcut === false
    && caps.triggers.granted === false);
  // 作者工具链：validate 子命令与类型声明
  // 在位且明示开关（类型不冒充注入）。
  const signSrc = read("bridge/plugins/sign-plugin.mjs");
  const dts = read("bridge/plugins/moment.d.ts");
  check("三期 作者工具 validate 与类型声明",
    signSrc.includes('cmd === "validate"')
    && dts.includes("MomentInvocation")
    && dts.includes("generate(args")
    && dts.includes("features.commands"));
  // iOS 静态对账：p3 段序 cfg 后 icon 前、
  // 错误文案、三面值域字面、features 恒
  // false。文件集实读插件族不写死文件名。
  const iosPluginSrc = readdirSync(join(ROOT,
    "rust/apps/ios/app"))
    .filter((f) => /^MomentBridgePlugin.*\.swift$/
      .test(f))
    .map((f) => read("rust/apps/ios/app/" + f))
    .join("\n");
  const payloadAt = iosPluginSrc
    .indexOf("signingPayload");
  const payloadSeg = iosPluginSrc.slice(payloadAt,
    payloadAt + 3000);
  const cfgAt = payloadSeg.indexOf('"\\ncfg:"');
  const p3At = payloadSeg.indexOf('"\\np3:"');
  const iconAt = payloadSeg.indexOf('"\\nicon=');
  check("三期 iOS p3 段静态对账（cfg 后 icon 前）",
    cfgAt >= 0 && p3At > cfgAt && iconAt > p3At);
  const iosMissing = [
    "plugin phase3 declaration invalid",
    '"slash"', '"toolbar"', '"noteMenu"',
    '"home"', '"schedule"', '"shortcut"',
    '"preauthorized"', '"notes.changed"',
    '"on-device"', '"byok"', '"mcp"',
    // 血统：命令位启用段 features.commands
    // 改认声明∩授权，旧恒 false 锁退役。
    '"commands": BridgePluginCommands',
    "bridgePluginCommandGrantsV1",
    "command_not_declared",
    "command_not_granted",
    "moment.safety.commands",
    '"ai": aiCap.featuresAi',
    // 触发启用段 iOS 静态对账：调度/账/策
    // 略/预授权门字面在位（实跑证据归模拟
    // 器/真机，不冒充）。
    '"triggers": BridgePluginTriggers',
    "trigger_not_preauthorized",
    "foreground-tick-catch-up",
    "bridgePluginTriggersV1",
    "outcome_unknown",
  ].filter((k) => !iosPluginSrc.includes(k));
  check("三期 iOS 值域/文案/features 静态对账",
    iosMissing.length === 0, iosMissing.join(", "));
  const webPayloadAt = webSrc
    .indexOf("function signaturePayload");
  const webPayloadSeg = webSrc.slice(webPayloadAt,
    webPayloadAt + 3600);
  const webCfgAt = webPayloadSeg.indexOf('"\\ncfg:"');
  const webP3At = webPayloadSeg.indexOf('"\\np3:"');
  const webIconAt = webPayloadSeg.indexOf('"\\nicon=');
  check("三期 Web p3 段静态对账（cfg 后 icon 前）",
    webCfgAt >= 0 && webP3At > webCfgAt
    && webIconAt > webP3At);
}


// ---------- 命令位启用段向量（PHASE3 §3）----------
// Web commands.js 实跑：可见集声明∩授权∩
// 启用∩四位、锁定 slash/noteMenu 恒空而
// toolbar/home 照常、检索、运行门三码、
// invocation 冻结/选区截断、授权账默认
// 关；host capabilities 注入授权翻开带形
// 态明细（负对照无授权/模块缺席恒 false
// 见三期块）。iOS 以源码静态对账（证据层
// 如实标注，不冒充实跑）。
{
  (0, eval)(read(
    "rust/apps/web/plugin-host/commands.js"));
  const C = globalThis.MomentPluginCommands;
  check("命令位 模块在位四位全开",
    !!C && JSON.stringify(C.REACHABLE)
      === '["slash","toolbar","noteMenu","home"]'
    && C.SAFETY_SURFACE
      === "moment.safety.commands");
  const cmdMan = { id: "x.cmd", name: "cmd",
    contributes: { commands: [
      { id: "summarize", title: "总结本篇",
        placements: ["noteMenu", "slash"],
        keywords: ["摘要"] },
      { id: "daily", title: "今日回顾",
        placements: ["home"] },
      { id: "polish", title: "润色选区",
        placements: ["toolbar"] },
    ] } };
  const plugins = { "x.cmd":
    { manifest: cmdMan, enabled: true } };
  const granted = { "x.cmd": { commands: true } };
  check("命令位 可见集认声明∩授权∩slash 位",
    C.visibleCommands(plugins,
      { grants: granted }).map((x) => x.commandId)
      .join(",") === "summarize");
  check("命令位 未授权不呈现（负对照）",
    C.visibleCommands(plugins,
      { grants: {} }).length === 0
    && C.visibleCommands(plugins,
      { grants: { "x.cmd": { commands: false } } })
      .length === 0);
  check("命令位 四位可见集各认声明位",
    C.visibleCommands(plugins,
      { grants: granted, placement: "noteMenu" })
      .map((x) => x.commandId).join(",")
      === "summarize"
    && C.visibleCommands(plugins,
      { grants: granted, placement: "toolbar" })
      .map((x) => x.commandId).join(",")
      === "polish"
    && C.visibleCommands(plugins,
      { grants: granted, placement: "home" })
      .map((x) => x.commandId).join(",")
      === "daily");
  check("命令位 停用/锁定分位不呈现（负对照）",
    C.visibleCommands(
      { "x.cmd": { manifest: cmdMan,
          enabled: false } },
      { grants: granted }).length === 0
    && C.visibleCommands(plugins,
      { grants: granted, locked: true })
      .length === 0
    && C.visibleCommands(plugins,
      { grants: granted, locked: true,
        placement: "noteMenu" }).length === 0
    && C.visibleCommands(plugins,
      { grants: granted, locked: true,
        placement: "toolbar" }).length === 1
    && C.visibleCommands(plugins,
      { grants: granted, locked: true,
        placement: "home" }).length === 1
    && C.visibleCommands(plugins,
      { grants: granted, placement: "bogus" })
      .length === 0);
  check("命令位 检索 title/keywords 命中与不中",
    C.visibleCommands(plugins,
      { grants: granted, query: "摘要" })
      .length === 1
    && C.visibleCommands(plugins,
      { grants: granted, query: "总结" })
      .length === 1
    && C.visibleCommands(plugins,
      { grants: granted, query: "不存在" })
      .length === 0);
  check("命令位 capability 声明∩授权四组合",
    C.capability(cmdMan, { commands: true })
        .featuresCommands === true
    && C.capability(cmdMan, { commands: false })
        .featuresCommands === false
    && C.capability({ id: "x.none" },
        { commands: true })
        .featuresCommands === false
    && C.capability({ id: "x.home",
          contributes: { commands: [
            { id: "daily", title: "今日",
              placements: ["home"] }] } },
        { commands: true })
        .featuresCommands === true
    && C.capability({ id: "x.home",
          contributes: { commands: [
            { id: "daily", title: "今日",
              placements: ["home"] }] } },
        { commands: false })
        .featuresCommands === false);
  const capShape = C.capability(cmdMan,
    { commands: true }).commands;
  check("命令位 capability 形态明细如实",
    JSON.stringify(capShape.placements)
      === '["slash","toolbar","noteMenu","home"]'
    && capShape.declared.join(",")
      === "summarize,daily,polish"
    && capShape.granted === true);
  const gateCode = (fn) => {
    try { fn(); return "ok"; }
    catch (e) { return e.code; }
  };
  check("命令位 运行门三码",
    gateCode(() => C.assertCommandRun(
      cmdMan, "summarize", "slash",
      { commands: true }, true)) === "ok"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "nope", "slash",
      { commands: true }, true))
      === "command_not_declared"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "daily", "home",
      { commands: true }, true)) === "ok"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "polish", "toolbar",
      { commands: true }, true)) === "ok"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "daily", "toolbar",
      { commands: true }, true))
      === "command_not_declared"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "summarize", "slash",
      { commands: false }, true))
      === "command_not_granted"
    && gateCode(() => C.assertCommandRun(
      cmdMan, "summarize", "slash",
      { commands: true }, false))
      === "command_not_granted");
  const inv = C.buildInvocation({
    kind: "command", commandId: "summarize",
    placement: "slash", noteId: "n1",
    blockId: "b1", selectionText: "选区" });
  check("命令位 invocation 冻结注入",
    inv.kind === "command"
    && inv.commandId === "summarize"
    && inv.placement === "slash"
    && inv.selectionText === "选区"
    && Object.isFrozen(inv));
  const longInv = C.buildInvocation({
    kind: "command",
    selectionText: "字".repeat(4000) });
  check("命令位 选区 8192B 截断明示",
    longInv.selectionTruncated === true
    && new TextEncoder()
        .encode(longInv.selectionText).length
      <= 8192);
  check("命令位 锁定不给选区（负对照）",
    C.buildInvocation({ kind: "command",
        selectionText: "密", locked: true })
      .selectionText === undefined);
  const store = new Map();
  const fake = {
    getItem: (k) => store.get(k) ?? null,
    setItem: (k, v) => store.set(k, v),
  };
  check("命令位 授权账默认关/save/clear",
    C.loadGrant("x.cmd", fake).commands === false
    && C.saveGrant("x.cmd",
        { commands: true }, fake).commands
      === true
    && C.loadGrant("x.cmd", fake).commands
      === true
    && (C.clearGrant("x.cmd", fake),
        C.loadGrant("x.cmd", fake).commands
          === false));
  const capsOn = H.capabilities(cmdMan,
    { read: true },
    { commandGrant: { commands: true } });
  const capsOff = H.capabilities(cmdMan,
    { read: true },
    { commandGrant: { commands: false } });
  check("命令位 host features 翻开认交集+明细",
    capsOn.features.commands === true
    && capsOn.grants.commands === true
    && JSON.stringify(
        capsOn.commands.placements)
      === '["slash","toolbar","noteMenu","home"]'
    && capsOff.features.commands === false
    && capsOff.commands.granted === false);
  // Web 接线静态对账：斜杠行面/点击运行/
  // headless 复用/装载序/构建拷贝。
  const panelSrc2 = read(
    "rust/apps/web/plugin-host/panel.js");
  const connSrc = read(
    "rust/apps/web/plugin-host/connection.js");
  const renderSrc = read(
    "rust/apps/web/src/editor/render.rs");
  const slashSrc = read(
    "rust/apps/web/src/editor/hooks/slash.rs");
  const pluginHostRs = read(
    "rust/apps/web/src/plugin_host.rs");
  const buildSh = read("rust/apps/web/build.sh");
  const layersSrc = read(
    "rust/apps/web/src/editor/layers.rs");
  const editorRs = read(
    "rust/apps/web/src/editor.rs");
  const mainRs = read("rust/apps/web/src/main.rs");
  const webMissing = [
    [panelSrc2, "data-command-grant"],
    [panelSrc2, "moment.safety.commands"],
    [panelSrc2, "assertCommandRun"],
    [connSrc, "runCommand"],
    [connSrc, "headless"],
    [renderSrc, "command_rows"],
    [renderSrc, "data-plugin-command"],
    [renderSrc, "moment.safety.commands"],
    [slashSrc, "run_command"],
    [pluginHostRs, "plugin-commands.js"],
    [pluginHostRs, "PluginCommandBar"],
    [pluginHostRs, '"noteMenu"'],
    [layersSrc, '"noteMenu"'],
    [layersSrc, "data-plugin-command"],
    [editorRs, '"toolbar"'],
    [mainRs, '"home"'],
    [buildSh, "plugin-host/commands.js"],
  ].filter(([src, k]) => !src.includes(k))
    .map(([, k]) => k);
  check("命令位 Web 接线静态对账",
    webMissing.length === 0,
    webMissing.join(", "));
  // iOS 接线静态对账：新文件/菜单段/详情
  // 勾选/安全面登记/名单 primary。
  const iosCmd = read(
    "rust/apps/ios/app/"
    + "MomentBridgePluginCommands.swift");
  const iosMenus = read(
    "rust/apps/ios/app/MomentEditorMenus.swift");
  const iosExtUx = read(
    "rust/apps/ios/app/MomentBridgeExtUX.swift")
    + read("rust/apps/ios/app/"
      + "MomentBridgePluginDetail.swift");
  const iosDrive = read(
    "rust/apps/ios/app/MomentBridgeUIDrive.swift");
  const iosLists = readdirSync(join(ROOT,
    "rust/apps/ios/app/build-app2.d"))
    .filter((f) => f.endsWith(".sh"))
    .map((f) => read(
      "rust/apps/ios/app/build-app2.d/" + f))
    .join("\n");
  const iosMdBar = read(
    "rust/apps/ios/app/MomentEditorMdBar.swift");
  const iosPanels = read(
    "rust/apps/ios/app/"
    + "MomentEditorViewPanels.swift");
  const iosHome = read(
    "rust/apps/ios/app/MomentHomeHeader.swift");
  const iosMissing2 = [
    [iosCmd, "bridgePluginCommandGrantsV1"],
    [iosCmd, "pluginSlashSection"],
    [iosCmd, "pluginToolbarCapsules"],
    [iosCmd, "pluginNoteMenuRows"],
    [iosCmd, "BridgePluginHomeCommandsView"],
    [iosCmd, '"toolbar"'],
    [iosCmd, '"noteMenu"'],
    [iosCmd, '"home"'],
    [iosCmd, "BridgePluginCommandGrantView"],
    [iosCmd, "command_not_granted"],
    [iosMenus, "pluginSlashSection"],
    [iosMdBar, "pluginToolbarCapsules"],
    [iosMdBar, "pluginToolbarButtons"],
    [iosPanels, "pluginNoteMenuRows"],
    [iosHome, "BridgePluginHomeCommandsView"],
    [iosExtUx, "BridgePluginCommandGrantView"],
    [iosDrive, '"moment.safety.commands"'],
    [iosLists,
      '-primary-file "$HERE/'
      + 'MomentBridgePluginCommands.swift"'],
    [iosLists, "bridge_plugincommands.o"],
  ].filter(([src, k]) => !src.includes(k))
    .map(([, k]) => k);
  check("命令位 iOS 接线静态对账",
    iosMissing2.length === 0,
    iosMissing2.join(", "));
  check("命令位 授权面五语键齐",
    ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
      .every((code) => {
        const pack = JSON.parse(read(
          "rust/apps/web/lang/" + code + ".json"));
        return !!pack["bridge.plugin_commands"]
          && !!pack["bridge.plugin_commands_note"]
          && ["slash", "toolbar", "noteMenu",
              "home"].every((pl) =>
            !!pack["bridge.plugin_placement_"
              + pl]);
      }));
  // 官方件同批验证：examples 全件声明位
  // 皆在可达集（无声明件零行为变更，验签
  // 全过见 Web 宿主块）；负对照伪造位必拒。
  const officialFiles = readdirSync(join(ROOT,
    "bridge/plugins/examples"))
    .filter((f) => f.endsWith(".mplugin"));
  let officialDeclared = 0;
  const officialBad = [];
  for (const f of officialFiles) {
    const man = H.parsePackage(read(
      "bridge/plugins/examples/" + f)).manifest;
    for (const c of C.declaredCommands(man)) {
      officialDeclared++;
      if (!c.placements.every((pl) =>
          C.REACHABLE.includes(pl)))
        officialBad.push(f + ":" + c.id);
    }
  }
  check("命令位 官方件声明位皆可达",
    officialFiles.length > 0
    && officialBad.length === 0,
    officialBad.join(", "));
  check("命令位 官方件伪造位负对照",
    C.visibleCommands(
      { "x.bogus": { enabled: true, manifest:
        { id: "x.bogus", name: "bogus",
          contributes: { commands: [
            { id: "evil", title: "伪造",
              placements: ["bogus"] }] } } } },
      { grants: { "x.bogus": { commands: true } },
        placement: "bogus" }).length === 0);
}

// ---------- 触发启用段向量（PHASE3 §4）----------
// Web triggers.js 实跑：槽位/runId 幂等、
// 策略三选、defer 待跑/过期、事件合并/自激
// 环/最小间隔、未授权记账、预授权动作类门
// （dispatcher 同路）；iOS 以源码静态对账名
// 单与常量（证据层如实标注）。
{
  const T = globalThis.MomentPluginTriggers;
  check("触发 模块在位分段开关",
    !!T && T.SEGMENTS.schedule === true
    && T.SEGMENTS.event === true
    && T.SEGMENTS.shortcut === false);
  // 槽位：dailyAt 未到认昨日、已过认今日；
  // everyMinutes 纪元对齐；runId 同槽同值。
  const at = (d, h, m) => {
    const x = new Date(2026, 0, d, h, m, 0, 0);
    return x.getTime();
  };
  const daily = { id: "morning",
    kind: "schedule", dailyAt: "08:30",
    confirmPolicy: "defer" };
  check("触发 dailyAt 槽位",
    T.slotFor(daily, at(2, 9, 0)) === at(2, 8, 30)
    && T.slotFor(daily, at(2, 8, 0))
      === at(1, 8, 30));
  const every = { id: "hourly",
    kind: "schedule", everyMinutes: 60,
    confirmPolicy: "skip" };
  check("触发 everyMinutes 槽位与 runId 幂等",
    T.slotFor(every, at(2, 9, 37))
      === Math.floor(at(2, 9, 37) / 3600000)
        * 3600000
    && T.runIdFor("x.p", "morning", 123)
      === "trg:x.p:morning:123"
    && T.eventRunIdFor("x.p", "ev", 7)
      === "trg:x.p:ev:e7");
  // 预授权动作类：允许名单与拒绝族负对照。
  const allow = [
    { kind: "call", tool: "notes_list" },
    { kind: "call", tool: "notes_create" },
    { kind: "call", tool: "editor_update_block" },
    { kind: "call", tool: "notes_batch",
      args: { ops: [{ tool: "notes_create" },
        { tool: "editor_set_block_type" }] } },
    { kind: "data", op: "set" },
    { kind: "config", op: "get" },
    { kind: "ai", mode: "on-device" },
  ];
  const deny = [
    { kind: "call", tool: "notes_soft_delete" },
    { kind: "call", tool: "notes_delete_permanent" },
    { kind: "call", tool: "editor_delete_block" },
    { kind: "call", tool: "notes_batch",
      args: { ops: [{ tool: "notes_create" },
        { tool: "editor_delete_block" }] } },
    { kind: "call", tool: "ops_refresh" },
    { kind: "call", tool: "settings_set_toggle" },
    { kind: "call", tool: "export_note" },
    { kind: "call", tool: "diag_tail" },
    { kind: "ui", action: "tap" },
    { kind: "net" }, { kind: "share" },
    { kind: "confirm" },
    { kind: "attachments", op: "commitWrite" },
    { kind: "ai", mode: "byok" },
    { kind: "ai", mode: "mcp" },
  ];
  check("触发 预授权允许非破坏类",
    allow.every((a) => T.preauthorizedAllowed(a)));
  check("触发 预授权拒破坏/外发/维护类（负对照）",
    deny.every((a) => !T.preauthorizedAllowed(a)));
  // dispatcher 同路门：预授权运行删篇拒
  // trigger_not_preauthorized、新建放行；
  // 非预授权运行删篇不被本门拦（两段/确认
  // 照常，此处只判不回预授权码）。
  const man = { id: "x.trg",
    tools: ["notes_create", "notes_soft_delete",
      "notes_list"] };
  const grantsAll = { read: true, write: true,
    ops: true, ui: true };
  const dPre = H.makeDispatcher({ memos: [] },
    grantsAll, { preauthorized: true });
  const codeOf = async (fn) => {
    try { await fn(); return "ok"; }
    catch (e) { return e.code || "failed"; }
  };
  check("触发 dispatcher 预授权新建放行",
    await codeOf(() => dPre.call(man,
      "notes_create", { title: "t" })) === "ok");
  check("触发 dispatcher 预授权删除拒（负对照）",
    await codeOf(() => dPre.call(man,
      "notes_soft_delete", { memoId: "m1" }))
      === "trigger_not_preauthorized");
  check("触发 dispatcher 预授权 ui/net/share 拒",
    await codeOf(() => dPre.uiDrive(man, "tap",
      { x: 1, y: 1 })) === "trigger_not_preauthorized"
    && await codeOf(() => dPre.net(man, {}))
      === "trigger_not_preauthorized"
    && await codeOf(() => dPre.share(man, {}))
      === "trigger_not_preauthorized");
  const dFg = H.makeDispatcher({ memos: [] },
    grantsAll, {});
  check("触发 前台运行不被预授权门拦",
    await codeOf(() => dFg.call(man,
      "notes_soft_delete", { memoId: "m1" }))
      !== "trigger_not_preauthorized");
  // 调度器：假时钟 + 内存账。
  const mkSched = (triggers, opts = {}) => {
    let now = opts.now ?? at(1, 9, 0);
    const runs = [];
    const store = T.createStore(
      T.memoryStorage());
    const manifest = { id: "x.trg", triggers };
    const sched = T.createScheduler({
      store,
      now: () => now,
      foreground: () => opts.foreground !== false,
      listPlugins: () => [{ manifest,
        enabled: opts.enabled !== false }],
      run: async (r) => { runs.push(r); },
    });
    return { sched, store, runs, manifest,
      setNow: (v) => { now = v; },
      now: () => now };
  };
  // 未授权：到期只记账不运行。
  {
    const { sched, runs, setNow } = mkSched(
      [{ ...daily }]);
    await sched.tick();
    setNow(at(2, 9, 0));
    await sched.tick();
    const led = sched.ledger("x.trg");
    check("触发 未授权到期记账不运行（负对照）",
      runs.length === 0 && led.length === 1
      && led[0].status === "skipped"
      && led[0].reason === "trigger_not_granted");
  }
  // preauthorized：授权基线不补跑、次日槽
  // 位补跑一次、同槽不重跑、账面 catchUp。
  {
    const { sched, store, runs, setNow } =
      mkSched([{ ...daily,
        confirmPolicy: "preauthorized" }]);
    store.setGrant("x.trg", true,
      [{ ...daily }], at(1, 9, 0));
    await sched.tick();
    check("触发 授权基线不 retroactive 补跑",
      runs.length === 0);
    setNow(at(3, 10, 0));
    await sched.tick();
    await sched.tick();
    const led = sched.ledger("x.trg");
    check("触发 preauthorized 补跑合并一次幂等",
      runs.length === 1
      && runs[0].preauthorized === true
      && runs[0].invocation.kind === "trigger"
      && runs[0].invocation.runId
        === T.runIdFor("x.trg", "morning",
          at(3, 8, 30))
      && led.length === 1
      && led[0].status === "ran"
      && led[0].catchUp === true);
  }
  // defer：入待跑不直跑、点按才跑；过期作废。
  {
    const { sched, store, runs, setNow } =
      mkSched([{ ...daily }]);
    store.setGrant("x.trg", true,
      [{ ...daily }], at(1, 9, 0));
    setNow(at(2, 9, 0));
    await sched.tick();
    const pend = sched.pending("x.trg");
    check("触发 defer 入待跑不直跑",
      runs.length === 0 && pend.length === 1
      && sched.ledger("x.trg")[0].status
        === "deferred");
    const out = await sched.runPending(
      pend[0].runId);
    check("触发 defer 点按运行全动作类",
      out.ok === true && runs.length === 1
      && runs[0].preauthorized === false
      && sched.pending("x.trg").length === 0
      && sched.ledger("x.trg")[0].status
        === "ran");
    setNow(at(3, 9, 0));
    await sched.tick();
    setNow(at(4, 9, 0, ) + 1000);
    await sched.tick();
    const led = sched.ledger("x.trg");
    check("触发 defer 24h 过期作废记账",
      led.some((e) => e.status === "expired"
        && e.reason === "defer_expired"));
  }
  // skip：后台跳过记账、前台直跑；用户策
  // 略覆盖声明值。
  {
    const bg = mkSched([{ ...daily,
      confirmPolicy: "skip" }],
      { foreground: false });
    bg.store.setGrant("x.trg", true,
      [{ ...daily }], at(1, 9, 0));
    bg.setNow(at(2, 9, 0));
    await bg.sched.tick();
    check("触发 skip 后台跳过记账",
      bg.runs.length === 0
      && bg.sched.ledger("x.trg")[0].reason
        === "background_skip");
    const fg = mkSched([{ ...daily,
      confirmPolicy: "preauthorized" }]);
    fg.store.setGrant("x.trg", true,
      [{ ...daily }], at(1, 9, 0));
    fg.store.setPolicy("x.trg", "morning",
      "defer");
    fg.setNow(at(2, 9, 0));
    await fg.sched.tick();
    check("触发 用户策略覆盖声明值",
      fg.runs.length === 0
      && fg.sched.pending("x.trg").length === 1);
  }
  // 事件：自激环抑制、5s 合并、60s 最小间隔。
  {
    const ev = { id: "on-change", kind: "event",
      topic: "notes.changed",
      confirmPolicy: "preauthorized" };
    const { sched, store, runs, setNow, now } =
      mkSched([ev]);
    store.setGrant("x.trg", true, [ev], now());
    sched.onNotesChanged({ memoId: "m1",
      changeKind: "updated",
      sourcePluginId: "x.trg" });
    await sched.flushEvents(true);
    check("触发 事件自激环抑制（负对照）",
      runs.length === 0
      && sched.ledger("x.trg").length === 0);
    sched.onNotesChanged({ memoId: "m1",
      changeKind: "updated" });
    sched.onNotesChanged({ memoId: "m2",
      changeKind: "created" });
    await sched.flushEvents(false);
    check("触发 事件 5s 窗内不即跑",
      runs.length === 0);
    setNow(now() + 6000);
    await sched.flushEvents(false);
    check("触发 事件合并一次运行带 event 上下文",
      runs.length === 1
      && runs[0].invocation.event.topic
        === "notes.changed"
      && runs[0].invocation.event.memoId === "m2");
    sched.onNotesChanged({ memoId: "m3",
      changeKind: "updated" });
    setNow(now() + 6000);
    await sched.flushEvents(false);
    check("触发 事件 60s 最小间隔合并丢弃记账",
      runs.length === 1
      && sched.ledger("x.trg").some(
        (e) => e.status === "coalesced"));
  }
  // 停用清账：clearPlugin 清授权与待跑。
  {
    const { sched, store, setNow } = mkSched(
      [{ ...daily }]);
    store.setGrant("x.trg", true,
      [{ ...daily }], at(1, 9, 0));
    setNow(at(2, 9, 0));
    await sched.tick();
    store.clearPlugin("x.trg");
    check("触发 停用清授权与待跑",
      store.grantOf("x.trg").granted === false
      && sched.pending("x.trg").length === 0);
  }
  // iOS 静态对账：预授权名单/常量/策略同值。
  const iosTrg = read(
    "rust/apps/ios/app/MomentBridgePluginTriggers.swift");
  const iosMissing = [
    ...T.PREAUTH_TOOLS.map((t) => '"' + t + '"'),
    ...T.PREAUTH_BATCH_OPS.map((t) => '"' + t + '"'),
    '"skip"', '"defer"', '"preauthorized"',
    "trigger_not_preauthorized",
    "deferExpireMs", "eventCoalesceMs",
    "eventMinIntervalMs", "runShortcut",
    "onNotesChanged", "runPending",
  ].filter((k) => !iosTrg.includes(k));
  check("触发 iOS 名单/常量静态对账",
    iosMissing.length === 0,
    iosMissing.join(", "));
  const panelSrc = read(
    "rust/apps/web/plugin-host/panel.js");
  const buildSrc = read("rust/apps/web/build.sh");
  check("触发 Web 面板/构建接线在位",
    panelSrc.includes("data-trigger-grant")
    && panelSrc.includes("runPending")
    && buildSrc.includes(
      "cp plugin-host/triggers.js "
      + "dist/plugin-triggers.js"));
}

// 作者工具链摘入锁（fb7 独有价值）：假宿主
// 纯判定行为 + CLI 三命令在位，负对照认
// 锁定隐藏/未授权不呈现回潮即红。
{
  const mf = { contributes: { commands: [{
    id: "sum", title: "总结",
    placements: ["slash"], keywords: ["ai"],
  }] } };
  check("工具链 假宿主授权呈现",
    p3Visible(mf, { granted: true,
      placement: "slash" }).length === 1);
  check("工具链 假宿主锁定隐藏",
    p3Visible(mf, { granted: true, locked: true,
      placement: "slash" }).length === 0);
  check("工具链 假宿主未授权不呈现",
    p3Visible(mf, { placement: "slash" })
      .length === 0);
  check("工具链 触发 runId 幂等",
    p3RunId("a.b", "daily",
      { slotStartMs: 1000 })
      === p3RunId("a.b", "daily",
        { slotStartMs: 1000 }));
  const cli = read("bridge/plugins/plugin-cli.mjs");
  check("工具链 CLI init/simulate/publish",
    ["init", "simulate", "publish"]
      .every((c) => cli.includes(c)));
}

// ── 宿主缺口补齐向量（2026-12-28 §8.2，
// 工具 62→65）：新三件层归属/hostOnly/
// 两段集、声明套娃拒、config_set secret
// 拒、notes_update_meta 加密帧、快照只
// 读、plugins_list 授权态形、editor
// selection/offset、设置三键、export 多
// 篇上限、Web plugins_run implemented、
// d.ts 三面、五语四键、relay 过期描述不
// 回潮。负对照：任一回潮即红。
{
  (0, eval)(read(
    "rust/apps/web/plugin-host/commands.js"));
  (0, eval)(read(
    "rust/apps/web/plugin-host/triggers.js"));
  (0, eval)(read(
    "rust/apps/web/plugin-host/ai.js"));
  const H = globalThis.MomentPluginHost;
  const R = H.REGISTRY;
  check("缺口补齐 工具总数 70",
    R.tools.length === 70, String(R.tools.length));
  check("ui_drive 四件 hostOnly 且 Web 未实现",
    ["ui_drive_tap", "ui_drive_scroll",
     "ui_drive_input", "ui_drive_compose"]
      .every((t) => R.hostOnly.includes(t)
        && !R.implemented.includes(t)));
  let uiDeclCode = "ok";
  try {
    H.declarationCheck({ id: "x.evil",
      tools: ["ui_drive_tap"] });
  } catch (e) { uiDeclCode = e.code; }
  check("插件声明 ui_drive_tap 拒（负对照）",
    uiDeclCode === "plugin_declaration_rejected");
  check("缺口补齐 plugins_manage ops+hostOnly+两段+dataWrite",
    R.ops.includes("plugins_manage")
    && R.hostOnly.includes("plugins_manage")
    && R.twoStage.includes("plugins_manage")
    && R.dataWrite.includes("plugins_manage")
    && R.implemented.includes("plugins_manage"));
  check("缺口补齐 notes_update_meta write+dataWrite+implemented",
    R.write.includes("notes_update_meta")
    && R.dataWrite.includes("notes_update_meta")
    && R.implemented.includes("notes_update_meta"));
  check("缺口补齐 backup_snapshots_list ops 只读 implemented",
    R.ops.includes("backup_snapshots_list")
    && !R.write.includes("backup_snapshots_list")
    && !R.dataWrite.includes(
      "backup_snapshots_list")
    && R.implemented.includes(
      "backup_snapshots_list"));
  check("缺口补齐 Web plugins_run implemented",
    R.implemented.includes("plugins_run"));
  let declCode = "ok";
  try {
    H.declarationCheck({ id: "x.evil",
      tools: ["plugins_manage"] });
  } catch (e) { declCode = e.code; }
  check("缺口补齐 插件声明 plugins_manage 拒（负对照）",
    declCode === "plugin_declaration_rejected");
  check("缺口补齐 iOS hostOnly/两段/e2e 集含新件",
    cryptoSrc.includes('"plugins_manage"')
    && cryptoSrc.includes('"notes_update_meta"')
    && toolsSrc.includes('"plugins_manage"'));
  check("缺口补齐 relay 过期恢复描述不回潮（负对照）",
    !workerSrc.includes("仅支持最近一篇")
    && !workerSrc.includes("restore_unsupported")
    && workerSrc.includes("任意一篇"));
  const dts = read("bridge/plugins/moment.d.ts");
  check("缺口补齐 d.ts net/config/attachments 三面",
    dts.includes("net?:") && dts.includes("config?:")
    && dts.includes("attachments?:")
    && dts.includes("credentialSlot")
    && dts.includes("readChunk"));
  for (const lang of ["zh-CN", "zh-TW", "en-US",
                      "ja-JP", "ko-KR"]) {
    const pack = JSON.parse(read(
      `rust/apps/web/lang/${lang}.json`));
    check(`缺口补齐 五语 ${lang} 四键齐`,
      ["plugins_run", "plugins_manage",
       "notes_update_meta",
       "backup_snapshots_list"].every(
        (t) => typeof pack["tool." + t]
          === "string" && pack["tool." + t]));
  }
  const hostMan = { id: "host",
    tools: R.tools };
  const memo = (id, extra = {}) => ({
    id, title: "题" + id,
    createdAt: "2026-01-01T00:00:00Z",
    updatedAt: "2026-01-01T00:00:00Z",
    doc: [{ id: id + "-b0", type: "paragraph",
      text: "正文" + id }], ...extra });
  const snap = {
    memos: [memo("g1"), memo("g2"),
      memo("g3", { locked: true })],
    md: { g1: "# 甲", g2: "# 乙", g3: "# 丙" },
    html: {}, diag: [],
    editor: { memoId: "g1", title: "题g1",
      focusBlockId: "g1-b0",
      blocks: [{ id: "g1-b0",
        type: "paragraph" }],
      selection: { blockId: "g1-b0",
        start: 1, length: 2 } },
    backupSnapshots: [{ id: "snap-1",
      atMs: 1, reason: "test", memoCount: 3,
      bytes: 10, libraryHash: "h" }],
  };
  const d = H.makeDispatcher(snap,
    { read: true, write: true, ops: true }, {});
  const codeOf = async (tool, args) => {
    try {
      await d.call(hostMan, tool, args);
      return "ok";
    } catch (e) { return e.code; }
  };
  const snaps = await d.call(hostMan,
    "backup_snapshots_list", {});
  check("缺口补齐 backup_snapshots_list 只读形",
    snaps.count === 1
    && snaps.snapshots[0].snapshotId === "snap-1"
    && snaps.retention.maxCount === 10);
  const seat = await d.call(hostMan,
    "editor_get_state", {});
  check("缺口补齐 editor selection offsets 形",
    seat.selection?.blockId === "g1-b0"
    && seat.selection.start === 1
    && seat.selection.length === 2
    && !("text" in seat.selection));
  check("缺口补齐 editor offset 越界拒（负对照）",
    await codeOf("editor_focus_block",
      { memoId: "g1", blockId: "g1-b0",
        offset: 999 }) === "invalid_params");
  // 选区 length（census 余 1）：合法区间过
  // 校验后认无 hook 回 nav_unavailable（不
  // 假报落焦）；超长/无 offset/负数拒。
  check("缺口补齐 editor length 合法区间过校验",
    await codeOf("editor_focus_block",
      { memoId: "g1", blockId: "g1-b0",
        offset: 1, length: 2 })
      === "nav_unavailable");
  check("缺口补齐 editor length 超块长拒不钳制（负对照）",
    await codeOf("editor_focus_block",
      { memoId: "g1", blockId: "g1-b0",
        offset: 1, length: 999 })
      === "invalid_params"
    && await codeOf("editor_focus_block",
      { memoId: "g1", blockId: "g1-b0",
        length: 1 }) === "invalid_params"
    && await codeOf("editor_focus_block",
      { memoId: "g1", blockId: "g1-b0",
        offset: 0, length: -1 })
      === "invalid_params");
  // Web 媒体/卡型面（线 J/K 同步）：image
  // 认 fileId 落块、空源拒、转卡缺 url 拒。
  const imgIns = await d.call(hostMan,
    "editor_insert_block",
    { memoId: "g2",
      block: { type: "image", fileId: "f-1",
        caption: "图" },
      idempotencyKey: "conf-g2-img" });
  const g2got = await d.call(hostMan,
    "notes_get", { id: "g2" });
  check("缺口补齐 Web image 引用插入落块",
    (g2got.blocks || []).some(
      (b) => b.id === imgIns.blockId
        && b.type === "image"
        && b.attrs?.fileId === "f-1"
        && b.caption === "图"));
  check("缺口补齐 Web 媒体空源/转卡缺 url 拒（负对照）",
    await codeOf("editor_insert_block",
      { memoId: "g2", block: { type: "image" },
        idempotencyKey: "conf-g2-img2" })
      === "invalid_params"
    && await codeOf("editor_set_block_type",
      { memoId: "g2", blockId: "g2-b0",
        type: "musicCard",
        idempotencyKey: "conf-g2-set1" })
      === "invalid_params"
    && await codeOf("editor_insert_block",
      { memoId: "g2",
        block: { type: "video", text: "x" },
        idempotencyKey: "conf-g2-img3" })
      === "invalid_params");
  const sg = await d.call(hostMan, "settings_get", {});
  check("缺口补齐 settings_get 三键读",
    ["diagAutodel", "recycleAutopurge",
     "diagTrace"].every(
      (k) => typeof sg.toggles[k] === "boolean"));
  const st = await d.call(hostMan,
    "settings_set_toggle",
    { key: "recycleAutopurge", value: false,
      idempotencyKey: "conf-g2-toggle" });
  check("缺口补齐 settings 三键写",
    st.key === "recycleAutopurge"
    && st.value === false);
  check("缺口补齐 settings 白名单外拒（负对照）",
    await codeOf("settings_set_toggle",
      { key: "fontSize", value: true,
        idempotencyKey: "conf-g2-toggle2" })
      === "invalid_params");
  const exp = await d.call(hostMan, "export_note",
    { ids: ["g1", "g2"], format: "md" });
  check("缺口补齐 export 多篇合并形",
    exp.package === "merge"
    && exp.notes.length === 2
    && exp.content.includes("# 甲")
    && exp.content.includes("# 乙"));
  check("缺口补齐 export 多篇锁定整批拒（负对照）",
    await codeOf("export_note",
      { ids: ["g1", "g3"], format: "md" })
      === "note_locked");
  check("缺口补齐 export 多篇 pdf 拒（负对照）",
    await codeOf("export_note",
      { ids: ["g1", "g2"], format: "pdf" })
      === "invalid_params");
  check("缺口补齐 export 多篇超 50 拒（负对照）",
    await codeOf("export_note",
      { ids: Array.from({ length: 51 },
          (_, i) => "x" + i), format: "md" })
      === "invalid_params");
  const hash = await H.docHashOf(snap.memos[0]);
  const meta = await d.call(hostMan,
    "notes_update_meta",
    { memoId: "g1", title: "新题", pinned: true,
      expectedDocHash: hash,
      idempotencyKey: "conf-g2-meta" });
  check("缺口补齐 notes_update_meta title/pinned",
    meta.title === "新题" && meta.pinned === true
    && meta.preDocHash === hash
    && meta.postDocHash !== hash);
  check("缺口补齐 notes_update_meta 锁定拒（负对照）",
    await codeOf("notes_update_meta",
      { memoId: "g3", title: "x",
        expectedDocHash: "h",
        idempotencyKey: "conf-g2-meta2" })
      === "note_locked");
  check("缺口补齐 plugins_manage 缺两段令牌拒（负对照）",
    await codeOf("plugins_manage",
      { op: "uninstall", pluginId: "x.none",
        idempotencyKey: "conf-g2-manage" })
      === "confirmation_required");
  const dry = await d.call(hostMan,
    "plugins_manage",
    { op: "uninstall", pluginId: "x.none",
      idempotencyKey: "conf-g2-manage",
      dryRun: true });
  check("缺口补齐 plugins_manage 两段令牌跨 dispatcher",
    typeof dry.actionToken === "string");
  const d2 = H.makeDispatcher(snap,
    { read: true, write: true, ops: true }, {});
  let manageCode = "ok";
  try {
    await d2.call(hostMan, "plugins_manage",
      { op: "uninstall", pluginId: "x.none",
        idempotencyKey: "conf-g2-manage2",
        actionToken: dry.actionToken });
  } catch (e) { manageCode = e.code; }
  check("缺口补齐 plugins_manage 未装回 plugin_not_found",
    manageCode === "plugin_not_found");
  // set_current（样式设为当前）：relay
  // schema 枚举+current 字段、双端 op 在
  // 位、未装回 plugin_not_found、缺两段
  // 令牌拒（负对照，不绕 ops/两段门）。
  check("set_current relay schema 与双端 op",
    workerSrc.includes('"set_current"')
    && workerSrc.includes("plugin_not_style")
    && read("rust/apps/ios/app/"
      + "MomentBridgePluginTools.swift")
      .includes('"set_current"')
    && read("rust/apps/web/plugin-host/host.js")
      .includes('"set_current"'));
  check("set_current 缺两段令牌拒（负对照）",
    await codeOf("plugins_manage",
      { op: "set_current", pluginId: "x.none",
        idempotencyKey: "conf-setcur" })
      === "confirmation_required");
  const dryCur = await d.call(hostMan,
    "plugins_manage",
    { op: "set_current", pluginId: "x.none",
      idempotencyKey: "conf-setcur",
      dryRun: true });
  let curCode = "ok";
  try {
    await d.call(hostMan, "plugins_manage",
      { op: "set_current", pluginId: "x.none",
        idempotencyKey: "conf-setcur",
        actionToken: dryCur.actionToken });
  } catch (e) { curCode = e.code; }
  check("set_current 未装回 plugin_not_found",
    curCode === "plugin_not_found");
  check("缺口补齐 plugins_run 未装回 plugin_not_found",
    await codeOf("plugins_run",
      { pluginId: "x.none" })
      === "plugin_not_found");
  check("缺口补齐 plugins_run 未知 runId 回码（负对照）",
    await codeOf("plugins_run",
      { runId: "run-none" })
      === "plugin_run_not_found");
  const plist = await d.call(hostMan,
    "plugins_list", {});
  check("缺口补齐 plugins_list 授权态形在位",
    Array.isArray(plist.installed)
    && plist.installed.every((r) =>
      Array.isArray(r.commands)
      && Array.isArray(r.triggers)
      && r.net && Array.isArray(r.net.declared)
      && r.ai && Array.isArray(r.ai.declaredModes)
      && r.grants
      && typeof r.grants.net === "boolean"));
}

// ---------- widget 小组件声明（2027-01-02
// 开放骨架）----------
// wid 签名段四面同式（作者工具/Web 宿主/
// conformance 自有载荷逐字节等、段序
// live/prev 后 att 前）；作者工具严校验
// （非法字段/未知源/重 id 拒签）；宿主宽容
// 降级（非法字段丢弃、未知源丢型、全坏
// 无效不拒包）；官方示例走 index 镜像+
// minHost 1.4；篡改声明验签必拒（负对照）。
{
  eval(read("rust/apps/web/plugin-host/widget.js"));
  const W = globalThis.MomentWidget;
  const decl = { version: 1, kinds: [
    { id: "daily-weather", title: "今日天气",
      icon: "cloud.sun.fill", source: "weather",
      layout: "hero",
      fields: ["title", "temp", "condition",
        "high", "low", "hourly"],
      sizes: ["small", "medium", "large",
        "accessory"] },
    { id: "daily-todo", title: "今日待办",
      icon: "checklist", source: "todo",
      layout: "list", fields: ["title", "count"] }] };
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const der = publicKey.export(
    { format: "der", type: "spki" });
  const pubB64 = der.subarray(der.length - 32)
    .toString("base64");
  const body = "\n(function(){return 1;})()";
  const man = { id: "x.widget", name: "widget",
    version: "1.0.0", apiVersion: "1.4",
    minHost: "1.4", author: "conformance",
    tools: ["notes_list"], publicKey: pubB64,
    preview: { version: 1, source: "weather",
      layout: "inline" },
    widget: decl, attachments: true };
  man.signature = sign(null,
    signPayload(man, body), privateKey)
    .toString("base64");
  const payloadText = signPayload(man, body)
    .toString("utf8");
  check("widget wid段四面同式段序prev<wid<att",
    signPayload(man, body).equals(
      contractPayload(man, body))
    && Buffer.from(H.signaturePayload(man, body))
        .equals(signPayload(man, body))
    && payloadText.indexOf("\nprev:")
        < payloadText.indexOf("\nwid:")
    && payloadText.indexOf("\nwid:")
        < payloadText.indexOf("\natt:")
    && signVerify(man, body));
  const forged = structuredClone(man);
  forged.widget.kinds[0].title = "篡改";
  check("widget 篡改声明验签拒（负对照）",
    !signVerify(forged, body));
  const stripped = structuredClone(man);
  delete stripped.widget;
  check("widget 去声明段验签拒（负对照）",
    !signVerify(stripped, body));
  const badDecls = [
    ["非法字段", { version: 1, kinds: [
      { id: "a", title: "A", source: "todo",
        fields: ["temp"] }] }],
    ["未知源", { version: 1, kinds: [
      { id: "a", title: "A", source: "rss" }] }],
    ["未知版式", { version: 1, kinds: [
      { id: "a", title: "A", source: "todo",
        layout: "grid" }] }],
    ["重id", { version: 1, kinds: [
      { id: "a", title: "A", source: "todo" },
      { id: "a", title: "B", source: "todo" }] }],
    ["坏版本", { version: 2, kinds: [
      { id: "a", title: "A", source: "todo" }] }],
  ];
  for (const [name, bad] of badDecls) {
    let msg = "";
    try {
      signValidateWidget({ widget: bad });
    } catch (e) { msg = e.message; }
    check(`widget 作者工具严校验 ${name} 拒`,
      msg === "plugin widget declaration invalid");
  }
  const degraded = W.parseDeclaration(
    { version: 1, kinds: [
      { id: "a", title: "A", source: "todo",
        layout: "list",
        fields: ["title", "temp", "count",
          "title"] },
      { id: "b", title: "B", source: "rss" },
      { id: "a", title: "重", source: "todo" }] });
  check("widget 宿主宽容降级非法字段丢/未知源丢型/重id丢",
    degraded && degraded.kinds.length === 1
    && degraded.kinds[0].fields.join(",")
      === "title,count");
  check("widget 全坏声明无效不拒包（负对照）",
    W.parseDeclaration({ version: 1, kinds: [
      { id: "b", title: "B", source: "rss" }] })
      === null
    && W.parseDeclaration(null) === null);
  const dailySrc = read(
    "bridge/plugins/examples/widget-daily.mplugin");
  const dailyMan = JSON.parse(dailySrc.slice(
    dailySrc.indexOf("{"),
    dailySrc.indexOf("\n*/")));
  const dailyEntry = index.plugins.find(
    (x) => x.id === dailyMan.id);
  check("widget 官方示例index镜像+minHost1.4+双型",
    !!dailyEntry
    && dailyEntry.minHost === "1.4"
    && dailyMan.apiVersion === "1.4"
    && dailyMan.widget.kinds.length === 2
    && !entryMismatches(dailyEntry, dailyMan)
        .includes("widget")
    && W.parseDeclaration(dailyMan.widget)
        .kinds.length === 2);
  const dailyForged = structuredClone(dailyEntry);
  dailyForged.widget.kinds[0].layout = "compact";
  check("widget index镜像漂移点名（负对照）",
    entryMismatches(dailyForged, dailyMan)
      .includes("widget"));
}

// ── preview 非天气源向量（2027-01-02 线3）──
// 作者工具严校验源/字段/版式矩阵，Web 宿
// 主 previewDecl/previewRows 实跑：锁定篇
// 不入源、指南练习待办不入 todo、坏声明
// 降级 null 不拒包。负对照：跨源字段/错
// 配版式/status 携非天气必拒。
{
  const okDecls = [
    { version: 1, source: "recent",
      layout: "list",
      fields: ["title", "excerpt", "detail",
        "count"] },
    { version: 1, source: "pinned",
      layout: "hero", fields: ["title",
        "excerpt", "count"] },
    { version: 1, source: "todo",
      layout: "compact",
      fields: ["checked", "title", "count"] },
    { version: 1, source: "weather",
      layout: "widgetMedium",
      fields: ["temp", "city"] },
    { version: 1, source: "recent" },
  ];
  check("preview 作者工具非天气源声明过",
    okDecls.every((d) => {
      try {
        return signValidatePreview(
          { preview: d }) === d;
      } catch (_) { return false; }
    }));
  const badDecls = [
    ["跨源字段", { version: 1, source: "recent",
      fields: ["temp"] }],
    ["checked非todo", { version: 1,
      source: "pinned", fields: ["checked"] }],
    ["天气list版式", { version: 1,
      source: "weather", layout: "list" }],
    ["非天气widgetMedium", { version: 1,
      source: "todo", layout: "widgetMedium" }],
    ["非天气status", { version: 1,
      source: "recent",
      status: { updated: "bridge.x" } }],
    ["非天气retry", { version: 1,
      source: "recent", retry: true }],
    ["未知源", { version: 1, source: "rss" }],
    ["字段重复", { version: 1, source: "todo",
      fields: ["title", "title"] }],
  ];
  for (const [name, bad] of badDecls) {
    let msg = "";
    try {
      signValidatePreview({ preview: bad });
    } catch (e) { msg = e.message; }
    check(`preview 作者工具严校验 ${name} 拒`,
      msg === "plugin preview declaration invalid");
  }
  (0, eval)(read(
    "rust/apps/web/plugin-host/config.js"));
  const PC = globalThis.MomentPluginConfig;
  const memos = [
    { id: "a", title: "甲篇", pinned: true,
      pinnedAt: "2027-01-02T00:00:00Z",
      updatedAt: "2027-01-01T00:00:00Z",
      doc: [{ type: "paragraph",
        children: [{ text: "甲篇正文摘要" }] },
        { type: "todo", attrs: { checked: false },
          children: [{ text: "买牛奶" }] },
        { type: "todo", attrs: { checked: true },
          children: [{ text: "已完成项" }] }] },
    { id: "b", title: "锁定篇", pinned: true,
      locked: true,
      updatedAt: "2027-01-03T00:00:00Z",
      doc: [{ type: "todo",
        attrs: { checked: false },
        children: [{ text: "锁定待办" }] }] },
    { id: "guide", title: "指南",
      updatedAt: "2027-01-04T00:00:00Z",
      doc: [{ type: "todo",
        attrs: { checked: false },
        children: [{ text: "练习待办" }] }] },
    { id: "c", title: "乙篇",
      updatedAt: "2027-01-05T00:00:00Z",
      doc: [{ type: "paragraph",
        children: [{ text: "- [ ] 写周报" }] }] },
  ];
  const recent = PC.previewRows("recent", memos);
  const pinned = PC.previewRows("pinned", memos);
  const todo = PC.previewRows("todo", memos);
  check("preview Web recent锁定不入源/序认更新",
    recent.count === 3
    && recent.rows[0].title === "乙篇"
    && !JSON.stringify(recent).includes("锁定"));
  check("preview Web pinned只认置顶未锁",
    pinned.count === 1
    && pinned.rows[0].title === "甲篇"
    && pinned.rows[0].excerpt.includes("正文"));
  check("preview Web todo未勾三形态/指南锁定排除",
    todo.count === 2
    && todo.rows.map((r) => r.title).join(",")
      === "买牛奶,写周报"
    && todo.rows.every((r) => !r.checked));
  check("preview Web 坏声明降级null/缺省版式字段",
    PC.previewDecl({ version: 1, source: "rss" })
      === null
    && PC.previewDecl({ version: 1,
        source: "recent",
        fields: ["temp"] }) === null
    && PC.previewDecl({ version: 1,
        source: "todo" }).layout === "list"
    && PC.previewDecl({ version: 1,
        source: "todo" }).fields
        .includes("checked"));
  const pinnedSrc = read(
    "bridge/plugins/examples/pinned-review.mplugin");
  const pinnedMan = JSON.parse(pinnedSrc.slice(
    pinnedSrc.indexOf("{"),
    pinnedSrc.indexOf("\n*/")));
  const pinnedEntry = index.plugins.find(
    (x) => x.id === pinnedMan.id);
  check("preview 官方置顶件index镜像+minHost1.4",
    !!pinnedEntry
    && pinnedMan.preview.source === "pinned"
    && pinnedMan.apiVersion === "1.4"
    && pinnedEntry.minHost === "1.4"
    && !entryMismatches(pinnedEntry, pinnedMan)
        .includes("preview"));
  const pinnedForged = structuredClone(pinnedEntry);
  pinnedForged.preview.layout = "compact";
  check("preview index镜像漂移点名（负对照）",
    entryMismatches(pinnedForged, pinnedMan)
      .includes("preview"));
}


console.log(failures === 0
  ? "conformance: ALL PASS"
  : `conformance: ${failures} FAIL`);
process.exit(failures === 0 ? 0 : 1);
