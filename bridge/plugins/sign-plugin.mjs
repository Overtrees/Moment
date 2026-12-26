// Moment 扩展插件作者签名工具（阶段四）。
// 用法：
//   node sign-plugin.mjs keygen
//     生成 Ed25519 密钥对（私钥只打印一次，
//     自行保管，切勿提交仓库）。
//   node sign-plugin.mjs sign <plugin.js> <私钥b64>
//     读入带 manifest 头的插件源（publicKey/
//     signature 可为空），填入公钥与签名后
//     原地写回。
//   node sign-plugin.mjs verify <plugin.js>
//     按宿主同口径验签（载荷定义见
//     MomentBridgePlugin.swift 文件头）。
import { generateKeyPairSync, createPrivateKey,
  createPublicKey, sign, verify } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";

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

const [cmd, file, privB64] = process.argv.slice(2);
if (cmd === "keygen") {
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
