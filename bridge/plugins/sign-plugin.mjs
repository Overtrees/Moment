// Moment 扩展插件作者签名工具（阶段四）。
// 用法：
//   node sign-plugin.mjs keygen
//     生成 Ed25519 密钥对（私钥只打印一次，
//     自行保管，切勿提交仓库）。
//   MOMENT_PLUGIN_PRIVATE_KEY=<私钥b64> \
//     node sign-plugin.mjs sign <plugin.mplugin>
//   node sign-plugin.mjs sign <plugin.mplugin> \
//     --key-file <私钥文件>
//   node sign-plugin.mjs sign <plugin.mplugin> \
//     --key-stdin   （私钥 b64 经 stdin 传入）
//     私钥不经 argv（一期契约：argv 可见于
//     进程表与 shell 历史）；读入带 manifest
//     头的插件源（publicKey/signature 可为
//     空），填入公钥与签名后原地写回。
//   node sign-plugin.mjs verify <plugin.mplugin>
//     按宿主同口径验签（载荷定义见
//     MomentBridgePlugin.swift 文件头）。
import { generateKeyPairSync, createPrivateKey,
  createPublicKey, sign, verify } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

const HEADER = "/* moment-plugin";

function parse(source) {
  if (!source.startsWith(HEADER)) {
    throw new Error("manifest header missing");
  }
  const close = source.indexOf("*/");
  if (close < 0) throw new Error("manifest not closed");
  const header = source.slice(HEADER.length, close);
  const json = header.slice(
    header.indexOf("{"), header.lastIndexOf("}") + 1);
  return {
    manifest: JSON.parse(json),
    body: source.slice(close + 2),
  };
}

function payload(manifest, body) {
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
    + (manifest.icon
      ? "\nicon=" + manifest.icon.symbol + ":"
          + manifest.icon.tint + "\n"
      : "\n");
  return Buffer.concat(
    [Buffer.from(head, "utf8"), Buffer.from(body, "utf8")]);
}

// Ed25519 raw 32B 公钥 <-> SPKI DER 互转（固定前缀）。
const SPKI_PREFIX = Buffer.from(
  "302a300506032b6570032100", "hex");
function pubKeyObject(rawB64) {
  return createPublicKey({
    key: Buffer.concat(
      [SPKI_PREFIX, Buffer.from(rawB64, "base64")]),
    format: "der", type: "spki",
  });
}
function rawPubB64(keyObject) {
  const der = keyObject.export(
    { format: "der", type: "spki" });
  return der.subarray(der.length - 32)
    .toString("base64");
}

export { parse, payload };
const isMain = process.argv[1]
  && import.meta.url
    === pathToFileURL(process.argv[1]).href;
const [cmd, file, ...rest] = isMain
  ? process.argv.slice(2) : [];
// 私钥来源单点：env / --key-file / --key-stdin，
// argv 位置参数带私钥一律拒绝（不回显其值）。
function privateKeyB64() {
  let keyFile = null;
  let keyStdin = false;
  for (let i = 0; i < rest.length; i++) {
    if (rest[i] === "--key-file" && rest[i + 1]) {
      keyFile = rest[++i];
    } else if (rest[i] === "--key-stdin") {
      keyStdin = true;
    } else {
      console.error("私钥不得经 argv 传入；用 "
        + "MOMENT_PLUGIN_PRIVATE_KEY 环境变量、"
        + "--key-file <文件> 或 --key-stdin");
      process.exit(2);
    }
  }
  let raw = "";
  if (keyFile) raw = readFileSync(keyFile, "utf8");
  else if (keyStdin) raw = readFileSync(0, "utf8");
  else raw = process.env.MOMENT_PLUGIN_PRIVATE_KEY || "";
  const m = raw.match(
    /privateKey:\s*([A-Za-z0-9+/=]+)/)
    || raw.trim().match(/^([A-Za-z0-9+/=]+)$/m);
  if (!m) {
    console.error("未取得私钥：设 "
      + "MOMENT_PLUGIN_PRIVATE_KEY 或用 "
      + "--key-file/--key-stdin");
    process.exit(2);
  }
  return m[1];
}
// 后缀口径（2026-12-26 裁定 .mplugin）：
// sign/verify 认 .mplugin；旧
// .moment-plugin.js 兼容一版可验可签，
// 提示改名（内容与签名不受文件名影响）。
if (file && !file.toLowerCase().endsWith(".mplugin")) {
  if (file.toLowerCase().endsWith(".moment-plugin.js")) {
    console.error("提示：旧后缀兼容一版，"
      + "建议改名为 .mplugin 后再分发。");
  } else if (cmd === "sign" || cmd === "verify") {
    console.error("插件文件后缀须为 .mplugin");
    process.exit(2);
  }
}
if (!isMain) {
  // 被 import（conformance 向量）时不执行 CLI。
} else if (cmd === "keygen") {
  const { publicKey, privateKey } =
    generateKeyPairSync("ed25519");
  const privDer = privateKey.export(
    { format: "der", type: "pkcs8" });
  console.log("publicKey:  " + rawPubB64(publicKey));
  console.log("privateKey: " +
    privDer.subarray(privDer.length - 32)
      .toString("base64"));
  console.log("私钥只打印这一次，自行保管。");
} else if (cmd === "sign") {
  const privB64 = privateKeyB64();
  const source = readFileSync(file, "utf8");
  const { manifest, body } = parse(source);
  // 私钥 raw 32B -> PKCS8 DER（固定前缀）。
  const priv = createPrivateKey({
    key: Buffer.concat([
      Buffer.from("302e020100300506032b657004220420", "hex"),
      Buffer.from(privB64, "base64"),
    ]),
    format: "der", type: "pkcs8",
  });
  manifest.publicKey = rawPubB64(createPublicKey(priv));
  manifest.signature = sign(
    null, payload(manifest, body), priv)
    .toString("base64");
  const out = HEADER + "\n"
    + JSON.stringify(manifest) + "\n*/" + body;
  writeFileSync(file, out);
  console.log("signed " + manifest.id
    + " " + manifest.version);
} else if (cmd === "verify") {
  const { manifest, body } =
    parse(readFileSync(file, "utf8"));
  const ok = verify(
    null, payload(manifest, body),
    pubKeyObject(manifest.publicKey),
    Buffer.from(manifest.signature, "base64"));
  console.log(ok ? "signature ok" : "signature INVALID");
  process.exit(ok ? 0 : 1);
} else {
  console.error(
    "usage: sign-plugin.mjs keygen|sign|verify ...");
  process.exit(2);
}
