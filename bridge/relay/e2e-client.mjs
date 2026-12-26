// Moment 扩展端到端加密帧参考客户端（阶段三，
// 裁定 A）。协议真源 docs/MCP-BRIDGE-UPGRADE.md
// 阶段三节；App 侧实现 MomentBridgeCrypto.swift，
// 本文件为 AI/自动化客户端的同构参考实现
// （WebCrypto，Node 18+/浏览器通用）。
//
// 帧形：arguments = {_e2e:{v:1,epk,nonce,ct}}
// （base64）；明文 = 真参数 JSON。回包
// content[0].text = {_e2e:{v,nonce,ct}}，明文 =
// 结果载荷 JSON。密钥：每调用临时 P-256 与设备
// E2E 公钥 ECDH → HKDF-SHA256（salt =
// sha256(pairingId)，info = "moment-bridge-e2e-v1"）
// → AES-256-GCM，AAD = "moment-e2e-v1|<tool>|
// <pairingId>"。设备公钥来源：pair/confirm 回带
// e2ePubKeyB64 或 bridge_status.e2ePubKeyB64。

const b64 = (bytes) => Buffer.from(bytes).toString("base64");
const unb64 = (s) => new Uint8Array(Buffer.from(s, "base64"));

async function deriveKey(ephemeralPriv, devicePubRaw,
                         pairingId) {
  const devicePub = await crypto.subtle.importKey(
    "raw", devicePubRaw,
    { name: "ECDH", namedCurve: "P-256" }, false, []);
  const shared = await crypto.subtle.deriveBits(
    { name: "ECDH", public: devicePub },
    ephemeralPriv, 256);
  const salt = await crypto.subtle.digest(
    "SHA-256", new TextEncoder().encode(pairingId));
  const hkdfKey = await crypto.subtle.importKey(
    "raw", shared, "HKDF", false, ["deriveKey"]);
  return crypto.subtle.deriveKey(
    {
      name: "HKDF", hash: "SHA-256", salt,
      info: new TextEncoder().encode(
        "moment-bridge-e2e-v1"),
    },
    hkdfKey, { name: "AES-GCM", length: 256 },
    false, ["encrypt", "decrypt"]);
}

const aad = (tool, pairingId) => new TextEncoder()
  .encode(`moment-e2e-v1|${tool}|${pairingId}`);

/// 封帧：回 {arguments, open}——arguments 入
/// tools/call；open(resultText) 解回包载荷。
export async function sealCall(
    tool, args, devicePubB64, pairingId) {
  const eph = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" },
    true, ["deriveBits"]);
  const epkRaw = new Uint8Array(
    await crypto.subtle.exportKey("raw", eph.publicKey));
  const key = await deriveKey(
    eph.privateKey, unb64(devicePubB64), pairingId);
  const nonce = crypto.getRandomValues(new Uint8Array(12));
  const ct = await crypto.subtle.encrypt(
    { name: "AES-GCM", iv: nonce,
      additionalData: aad(tool, pairingId) },
    key, new TextEncoder().encode(JSON.stringify(args)));
  const frame = {
    v: 1, epk: b64(epkRaw), nonce: b64(nonce),
    ct: b64(new Uint8Array(ct)),
  };
  return {
    arguments: { _e2e: frame },
    async open(resultText) {
      const payload = JSON.parse(resultText);
      if (!payload._e2e) return payload; // 明文错误码
      const plain = await crypto.subtle.decrypt(
        {
          name: "AES-GCM",
          iv: unb64(payload._e2e.nonce),
          additionalData: aad(tool, pairingId),
        },
        key, unb64(payload._e2e.ct));
      return JSON.parse(new TextDecoder().decode(plain));
    },
  };
}

// ── 事件订阅参考客户端（阶段五）──
// 订阅：生成持久 P-256 密钥对，公钥经
// events_subscribe 加密帧真参数 clientPubKeyB64
// 注册；事件逐件以临时密钥封帧（info =
// "moment-bridge-event-v1"，AAD =
// "moment-event-v1|<subscriptionId>|<pairingId>"），
// events_poll 拉回 sealed 后以本私钥解帧。
export async function makeEventClient(pairingId) {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" },
    true, ["deriveBits"]);
  const pubRaw = new Uint8Array(
    await crypto.subtle.exportKey("raw", pair.publicKey));
  return {
    clientPubKeyB64: b64(pubRaw),
    async openEvent(sealed, subscriptionId) {
      const epk = await crypto.subtle.importKey(
        "raw", unb64(sealed.epk),
        { name: "ECDH", namedCurve: "P-256" },
        false, []);
      const shared = await crypto.subtle.deriveBits(
        { name: "ECDH", public: epk },
        pair.privateKey, 256);
      const salt = await crypto.subtle.digest(
        "SHA-256",
        new TextEncoder().encode(pairingId));
      const hkdfKey = await crypto.subtle.importKey(
        "raw", shared, "HKDF", false, ["deriveKey"]);
      const key = await crypto.subtle.deriveKey(
        {
          name: "HKDF", hash: "SHA-256", salt,
          info: new TextEncoder().encode(
            "moment-bridge-event-v1"),
        },
        hkdfKey, { name: "AES-GCM", length: 256 },
        false, ["decrypt"]);
      const plain = await crypto.subtle.decrypt(
        {
          name: "AES-GCM",
          iv: unb64(sealed.nonce),
          additionalData: new TextEncoder().encode(
            `moment-event-v1|${subscriptionId}|${pairingId}`),
        },
        key, unb64(sealed.ct));
      return JSON.parse(new TextDecoder().decode(plain));
    },
  };
}
