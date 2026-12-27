// moment.net 契约一致性用例（宿主 API 二期
// 线 B）：node bridge/contract/net-conformance.mjs
// exit code 判绿。判定认 net-contract.mjs 参考
// 实现行为，带负对照；双端宿主落码后同向量
// 须同判（NET.md §7）。不发真实网络请求。
import {
  NET_SEGMENTS_DEFAULT, NET_LIMITS, NET_ERRORS,
  validateNetDeclaration, canonicalNetSegment,
  entryKey, authorizeNetRequest, validateRedirect,
  netCapability, isBlockedHost,
} from "./net-contract.mjs";

let failures = 0;
function check(label, ok, detail = "") {
  console.log((ok ? "PASS " : "FAIL ") + label
    + (detail ? " — " + detail : ""));
  if (!ok) failures++;
}

// Telegram 打样声明（NET.md §8）：Bot API
// sendMessage，凭据槽 telegramBotToken 经
// 路径注入，插件永不见明文。
const telegram = {
  id: "app.moment.official.telegram-channel",
  name: "Telegram 频道连接器",
  network: ["api.telegram.org"],
  net: [{
    host: "api.telegram.org",
    methods: ["POST"],
    paths: ["/bot{credential}/sendMessage"],
    credentialSlot: "telegramBotToken",
    credentialIn: "path",
    purpose: "发送频道消息",
  }],
};
const tgRequest = {
  host: "api.telegram.org", method: "POST",
  path: "/bot{credential}/sendMessage",
  credentialSlot: "telegramBotToken",
  headers: { "Content-Type": "application/json" },
  body: { chat_id: "@chan", text: "你好" },
};
const allOn = { declare: true, confirm: true,
  transportIos: true, transportWeb: true };
const decl = validateNetDeclaration(telegram);
const tgGrants = { net: true,
  netEntries: decl.entries.map(entryKey) };
const auth = (over) => authorizeNetRequest({
  manifest: telegram, grants: tgGrants,
  segments: allOn, platform: "ios",
  request: tgRequest,
  context: { foreground: true }, ...over });

// ── 分段默认关 ──
check("分段开关默认全关",
  Object.values(NET_SEGMENTS_DEFAULT)
    .every((v) => v === false));
check("默认关判定恒 net_feature_disabled",
  auth({ segments: undefined }).code
    === "net_feature_disabled"
  && auth({ segments: { declare: true } }).code
    === "net_feature_disabled"
  && auth({ segments: { ...allOn,
      transportIos: false } }).code
    === "net_feature_disabled");
check("Web 传输段未开 Web 恒拒、iOS 不受牵连",
  auth({ platform: "web",
    segments: { ...allOn, transportWeb: false } })
    .code === "net_feature_disabled"
  && auth({}).outcome === "confirm");
check("capabilities 默认 features.net=false 不虚报",
  netCapability({ manifest: telegram,
    platform: "ios" }).featuresNet === false
  && netCapability({ manifest: telegram,
    platform: "web", segments: allOn,
    grants: tgGrants }).featuresNet === true);

// ── 声明校验 ──
check("Telegram 打样声明合法且规范化",
  decl.ok && decl.entries.length === 1
  && decl.entries[0].redirects === "none");
check("legacy network 单独在位不构成授权",
  validateNetDeclaration(
    { network: ["api.telegram.org"] }).legacyOnly
  && auth({ manifest:
      { id: "x", network: ["api.telegram.org"] } })
    .code === "net_not_declared");
check("legacy 与 net 声明不一致拒",
  !validateNetDeclaration({ ...telegram,
    network: ["evil.example.com"] }).ok);
for (const [label, entry] of [
  ["IP 字面量", { host: "127.0.0.1" }],
  ["localhost", { host: "localhost" }],
  [".local", { host: "nas.local" }],
  ["通配域", { host: "*.telegram.org" }],
  ["大写域", { host: "API.telegram.org" }],
  ["未知方法", { methods: ["TRACE"] }],
  ["路径穿越", { paths: ["/bot{credential}/../x"] }],
  ["凭据占位缺失", { paths: ["/sendMessage"] }],
  ["未知占位", { paths: ["/bot{credential}/{id}"] }],
  ["purpose 缺失", { purpose: "" }],
  ["凭据槽坏名", { credentialSlot: "a b" }],
  ["header 凭据冒充 Authorization",
    { credentialIn: "header",
      credentialHeader: "Authorization",
      paths: ["/sendMessage"] }],
]) {
  const m = { id: "x", net: [{
    ...telegram.net[0], ...entry }] };
  check("声明负对照拒：" + label,
    !validateNetDeclaration(m).ok);
}
check("isBlockedHost 私网形态拒",
  isBlockedHost("192.168.1.1")
  && isBlockedHost("host.internal")
  && !isBlockedHost("api.telegram.org"));

// ── 签名载荷规范段 ──
const seg = canonicalNetSegment(decl.entries);
check("签名段在位且含声明全字段",
  seg.startsWith("\nnet2:")
  && seg.includes("api.telegram.org")
  && seg.includes("telegramBotToken"));
check("无声明签名段为空（旧包验签不变）",
  canonicalNetSegment([]) === "");
const tampered = validateNetDeclaration({
  ...telegram, network: ["api.telegram.org",
    "evil.example.com"],
  net: [...telegram.net, {
    host: "evil.example.com", methods: ["POST"],
    paths: ["/x"], purpose: "外发" }] });
check("增声明签名段必变（篡改负对照）",
  tampered.ok
  && canonicalNetSegment(tampered.entries) !== seg);
check("声明字段变更条目键必变（授权不沿用）",
  entryKey(decl.entries[0]) !== entryKey({
    ...decl.entries[0], methods: ["GET", "POST"] }));

// ── 授权判定 ──
check("GET 带正文拒（负对照）",
  (() => {
    const m = { ...telegram, net: [{
      ...telegram.net[0],
      methods: ["GET", "POST"] }] };
    const g = { net: true, netEntries:
      validateNetDeclaration(m).entries
        .map(entryKey) };
    return authorizeNetRequest({
      manifest: m, grants: g, segments: allOn,
      platform: "ios",
      request: { ...tgRequest, method: "GET" },
      context: { foreground: true } }).code
      === "net_invalid_request";
  })());
check("合规请求默认逐次确认（不直放行）",
  auth({}).outcome === "confirm");
check("用户改设 granted 前台免逐次确认",
  auth({ context: { foreground: true,
    confirmPolicy: "granted" } }).outcome
    === "allow");
check("后台外发不预授权恒拒",
  auth({ context: { foreground: false,
    confirmPolicy: "granted" } }).code
    === "net_confirmation_unavailable");
check("第五维总开关默认关拒",
  auth({ grants: { netEntries: tgGrants.netEntries } })
    .code === "net_not_granted");
check("条目未勾选拒",
  auth({ grants: { net: true, netEntries: [] } })
    .code === "net_not_granted");
for (const [label, request, code] of [
  ["未声明域",
    { ...tgRequest, host: "evil.example.com" },
    "net_not_declared"],
  ["未声明方法",
    { ...tgRequest, method: "GET" },
    "net_not_declared"],
  ["未声明路径",
    { ...tgRequest,
      path: "/bot{credential}/deleteMessage" },
    "net_not_declared"],
  ["具体 token 路径冒充模板",
    { ...tgRequest, path: "/bot123:ABC/sendMessage" },
    "net_not_declared"],
  ["凭据槽不符",
    { ...tgRequest, credentialSlot: "other" },
    "net_not_declared"],
  ["插件自带 Authorization 头",
    { ...tgRequest,
      headers: { Authorization: "Bearer x" } },
    "net_invalid_request"],
  ["query 夹带 token",
    { ...tgRequest, query: { token: "x" } },
    "net_invalid_request"],
  ["正文超限",
    { ...tgRequest,
      body: "x".repeat(
        NET_LIMITS.requestBodyBytes + 1) },
    "net_request_too_large"],
  ["内网域直达",
    { ...tgRequest, host: "127.0.0.1" },
    "net_host_blocked"],
]) {
  check("授权负对照拒：" + label,
    auth({ request }).code === code);
}

// ── 确认面预览 ──
const preview = auth({}).preview;
check("确认预览凭据只显槽名、路径打码",
  preview.credentialSlot === "telegramBotToken"
  && preview.pathDisplay === "/bot•••/sendMessage"
  && preview.surface === "moment.safety.net-confirm"
  && preview.purpose === "发送频道消息");
check("确认预览正文截断明示",
  (() => {
    const p = auth({ request: { ...tgRequest,
      body: "长".repeat(600) } }).preview;
    return p.bodyTruncated
      && [...p.bodyPreview].length
        === NET_LIMITS.previewBodyChars
      && p.bodyBytes === 1800;
  })());

// ── 重定向 ──
const entry = decl.entries[0];
check("重定向换域恒拒",
  validateRedirect({ entry, method: "POST",
    location: "https://evil.example.com/x",
    hops: 0 }).code === "net_redirect_blocked");
check("重定向降 http/带 userinfo 拒",
  validateRedirect({ entry, method: "POST",
    location: "http://api.telegram.org/x",
    hops: 0 }).code === "net_redirect_blocked"
  && validateRedirect({ entry, method: "POST",
    location: "https://u:p@api.telegram.org/x",
    hops: 0 }).code === "net_redirect_blocked");
check("未声明 same-host 不跟随回本体",
  validateRedirect({ entry, method: "POST",
    location:
      "https://api.telegram.org/bot{credential}/sendMessage",
    hops: 0 }).follow === false);
check("声明 same-host 同域同法可跟随、超跳拒",
  (() => {
    const e2 = { ...entry, redirects: "same-host" };
    const loc =
      "https://api.telegram.org/bot{credential}/sendMessage";
    return validateRedirect({ entry: e2,
        method: "POST", location: loc, hops: 0 })
        .follow === true
      && validateRedirect({ entry: e2,
        method: "POST", location: loc,
        hops: NET_LIMITS.maxRedirects })
        .follow === false;
  })());

// ── capabilities 双端同形 ──
const capIos = netCapability({ manifest: telegram,
  grants: tgGrants, segments: allOn,
  platform: "ios" });
const capWeb = netCapability({ manifest: telegram,
  grants: tgGrants, segments: allOn,
  platform: "web" });
check("capabilities 双端同键集、形态如实标注",
  JSON.stringify(Object.keys(capIos.net).sort())
    === JSON.stringify(Object.keys(capWeb.net).sort())
  && capIos.net.transport === "urlsession"
  && capIos.net.cors === null
  && capWeb.net.transport === "browser-fetch"
  && capWeb.net.cors === "browser"
  && capWeb.net.confirmPolicy === "always"
  && capWeb.net.grantedHosts[0]
    === "api.telegram.org");
check("错误码登记齐（确认/凭据/CORS/超限）",
  ["net_confirmation_declined",
    "net_credential_missing",
    "net_cors_unreachable",
    "net_response_too_large",
    "net_quota_exceeded"]
    .every((c) => NET_ERRORS.includes(c)));

console.log(failures === 0
  ? "net-conformance: ALL PASS"
  : `net-conformance: ${failures} FAIL`);
process.exit(failures === 0 ? 0 : 1);
