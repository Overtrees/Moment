// 双端同脚本对照（一期出口判据）：同一份
// core-subset.mplugin 双端跑，摘要逐项一致
// （platform 除外）。
// Web 腿：真 host.js runPlugin（Node
// worker_threads + SAB/Atomics 垫片跑真
// Worker 代码路径，非重演）。
// iOS 腿：MOMENT_DUAL_PLUGIN_RUNNER=<命令>
// 指向模拟器/真机运行器：预置夹具篇
// core-subset-fixture（导出文本 >32KiB、
// 含 CORE-FIXTURE-END），安装并运行
// core-subset.mplugin，stdout 打印脚本返回
// 的 JSON 摘要。未设运行器时 iOS 腿记
// static-only（只核注入面与工具可用性
// 静态对账），不冒充已跑绿，退出码仍以
// Web 腿与静态对账为准并明示未验。
import { readFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { Worker as ThreadWorker }
  from "node:worker_threads";
import { execSync } from "node:child_process";
import { generateKeyPairSync, sign }
  from "node:crypto";
import { payload as signPayload, parse as signParse }
  from "../plugins/sign-plugin.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)),
  "..", "..");
const read = (p) => readFileSync(join(ROOT, p), "utf8");

// ---- Web Worker 垫片（真代码路径）----
const blobRegistry = new Map();
let blobSeq = 0;
globalThis.Blob = class Blob {
  constructor(parts) { this.text = parts.join(""); }
};
const realCreate = URL.createObjectURL?.bind(URL);
URL.createObjectURL = (blob) => {
  const id = "blob:dual-" + (++blobSeq);
  blobRegistry.set(id, blob.text);
  return id;
};
URL.revokeObjectURL = () => {};
globalThis.crossOriginIsolated = true;
globalThis.Worker = class Worker {
  constructor(url) {
    const source = blobRegistry.get(url);
    const prelude = "const { parentPort } ="
      + " require('worker_threads');\n"
      + "globalThis.self = globalThis;\n"
      + "self.postMessage = (m) =>"
      + " parentPort.postMessage(m);\n"
      + "let __onmessage = null;\n"
      + "Object.defineProperty(globalThis,"
      + " 'onmessage', { set(fn) { __onmessage = fn;"
      + " parentPort.on('message', (data) =>"
      + " __onmessage({ data })); },"
      + " get() { return __onmessage; } });\n";
    this.thread = new ThreadWorker(
      prelude + source, { eval: true });
    this.thread.on("message", (data) => {
      if (this.onmessage) this.onmessage({ data });
    });
    this.thread.on("error", (e) => {
      if (this.onerror) this.onerror(e);
    });
  }
  postMessage(msg) { this.thread.postMessage(msg); }
  terminate() { return this.thread.terminate(); }
};

eval(read("rust/apps/web/plugin-host/host.js"));
const H = globalThis.MomentPluginHost;
// 核心脚本文件保持未签模板，运行时以临时
// 密钥签名后走真 parsePackage+verifyPackage
// （iOS 运行器同法：临时签名再安装）。
const raw = read("bridge/contract/core-subset.mplugin");
const parsed = signParse(raw);
const { publicKey, privateKey } =
  generateKeyPairSync("ed25519");
const der = publicKey.export(
  { format: "der", type: "spki" });
parsed.manifest.publicKey = der
  .subarray(der.length - 32).toString("base64");
parsed.manifest.signature = sign(null,
  signPayload(parsed.manifest, parsed.body),
  privateKey).toString("base64");
const signedText = "/* moment-plugin\n"
  + JSON.stringify(parsed.manifest) + "\n*/"
  + parsed.body;
const pkg = H.parsePackage(signedText);
const fixtureBody = "夹".repeat(20000)
  + "\nCORE-FIXTURE-END\n";
const snapshot = {
  memos: [{ id: "core-fixture",
    title: "core-subset-fixture",
    createdAt: "2026-01-01T00:00:00Z",
    updatedAt: "2026-01-01T00:00:00Z",
    doc: [{ id: "cf-b0", type: "paragraph",
      children: [{ text: "fixture" }] }] }],
  md: { "core-fixture": fixtureBody },
  diag: [],
};
const hooks = {
  confirm: async () => true,
  log: () => {},
};
let webRun;
try {
  webRun = await H.runPlugin(pkg, snapshot,
    { read: true, write: true, ops: false, ui: false },
    hooks);
} catch (e) {
  console.error("dual-script Web leg FAILED:",
    e.code || e.message);
  process.exit(1);
}
const webSummary = JSON.parse(webRun.result);
console.log("dual-script web:",
  JSON.stringify(webSummary));
const expectTrue = ["capsKeys", "created",
  "idemReplay", "searchHit", "getBlocks", "batchOk",
  "fixtureFound", "exportMultiChunk", "exportMarker",
  "cleaned"];
const webBad = expectTrue.filter(
  (k) => webSummary[k] !== true);
if (webBad.length || webSummary.resultBytes !== 262144
    || webSummary.platform !== "web") {
  console.error("dual-script Web leg summary FAILED:",
    webBad.join(","));
  process.exit(1);
}
console.log("dual-script web leg: PASS");

// ---- iOS 腿 ----
const runner = process.env.MOMENT_DUAL_PLUGIN_RUNNER;
if (runner) {
  const out = execSync(runner, {
    cwd: ROOT, encoding: "utf8",
    env: { ...process.env,
      MOMENT_DUAL_PLUGIN: join(ROOT,
        "bridge/contract/core-subset.mplugin") },
  });
  const iosSummary = JSON.parse(
    out.trim().split("\n").pop());
  console.log("dual-script ios:",
    JSON.stringify(iosSummary));
  const keys = expectTrue.concat(["resultBytes"]);
  const diff = keys.filter(
    (k) => iosSummary[k] !== webSummary[k]);
  if (diff.length || iosSummary.platform !== "ios") {
    console.error("dual-script DIFF:", diff.join(","));
    process.exit(1);
  }
  console.log("dual-script dual-end: PASS");
} else {
  // 静态对账（不冒充跑绿）：iOS 注入面含
  // moment.call/capabilities/log，脚本声明
  // 工具均在 iOS 工具集且非中继专属。
  const hostSwift = read(
    "rust/apps/ios/app/MomentBridgePluginHost.swift");
  const protoSwift = read(
    "rust/apps/ios/app/MomentBridgeProtocol.swift");
  const relayOnly = ["ops_get_sources", "events_poll",
    "queue_list", "queue_result"];
  const missing = pkg.manifest.tools.filter(
    (t) => !protoSwift.includes('"' + t + '"')
      || relayOnly.includes(t));
  const surfaceOk =
    hostSwift.includes("call: function")
    && hostSwift.includes("capabilities: function")
    && hostSwift.includes("log: function");
  if (missing.length || !surfaceOk) {
    console.error("dual-script iOS static FAILED:",
      missing.join(","), "surface", surfaceOk);
    process.exit(1);
  }
  console.log("dual-script ios leg: STATIC-ONLY"
    + " (未设 MOMENT_DUAL_PLUGIN_RUNNER，"
    + "iOS 实跑未验；注入面/工具集静态对账过)");
}
