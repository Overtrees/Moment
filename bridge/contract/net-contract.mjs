// moment.net 契约参考实现（宿主 API 二期线 B，
// 2026-12-27）。规格真源 bridge/contract/NET.md，
// 裁定口径 docs/HOST-API-UPGRADE.md §2/§4：
// 独立第五维授权默认关、外发默认逐次确认、
// Telegram 打样、Web 不经中继代理。
//
// 本文件是双端同形的纯判定单源：manifest 网络
// 声明校验、签名载荷规范段、授权判定（分段开关
// ∩ 声明 ∩ 第五维授权 ∩ 确认策略）、确认面预览
// 构造、重定向校验。无网络 I/O、无平台依赖；
// iOS/Web 宿主落码时逐函数镜像本判定，传输层
// （URLSession / fetch）只消费 outcome=allow 的
// 判定结果，不得另立放行路。features 分段默认
// 全关：任一分段未开，判定恒 deny，宿主不注入
// moment.net、capabilities.features.net 恒 false，
// 不冒充已落地。

export const NET_SEGMENTS_DEFAULT = Object.freeze({
  // 分段开关（宿主侧，默认全关，逐段开启）：
  // declare   解析/呈现 manifest.net 声明
  // confirm   确认面接口在位（安全面登记）
  // transportIos / transportWeb  本端传输在位
  declare: false,
  confirm: false,
  transportIos: false,
  transportWeb: false,
});

export const NET_LIMITS = Object.freeze({
  maxEntries: 8,
  maxPathsPerEntry: 8,
  maxMethodsPerEntry: 5,
  requestBodyBytes: 262144,
  responseBodyBytes: 262144,
  timeoutMs: 15000,
  maxRequestsPerRun: 20,
  confirmWaitMs: 180000,
  confirmMaxPerRun: 20,
  maxRedirects: 3,
  purposeMaxChars: 120,
  previewBodyChars: 500,
});

export const NET_METHODS = Object.freeze(
  ["GET", "POST", "PUT", "PATCH", "DELETE"]);

export const NET_ERRORS = Object.freeze([
  "net_feature_disabled",
  "net_not_declared",
  "net_not_granted",
  "net_confirmation_declined",
  "net_confirmation_unavailable",
  "net_invalid_request",
  "net_host_blocked",
  "net_redirect_blocked",
  "net_credential_missing",
  "net_quota_exceeded",
  "net_request_too_large",
  "net_response_too_large",
  "net_timeout",
  "net_transport_failed",
  "net_cors_unreachable",
]);

// 确认面安全面 id（双端同值）：界面操控永不可
// 驱动，登记入安全面注册表（NET.md §5）。
export const NET_CONFIRM_SURFACE =
  "moment.safety.net-confirm";

const HOST_RE =
  /^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$/;
const SLOT_RE = /^[A-Za-z][A-Za-z0-9_.-]{0,63}$/;
const HEADER_NAME_RE = /^[A-Za-z][A-Za-z0-9-]{0,63}$/;
const BLOCKED_SUFFIXES = [".local", ".internal",
  ".home", ".lan", ".intranet", ".corp"];
// 插件自带头白名单：凭据/路由类头永不由插件给，
// 只由宿主按声明注入（NET.md §3）。
const PLUGIN_HEADERS = new Set(
  ["accept", "content-type", "accept-language"]);
const CREDENTIAL_QUERY_RE =
  /^(access_?token|api_?key|apikey|token|secret|password|auth|authorization|key)$/i;

const enc = new TextEncoder();
const byteLen = (s) => enc.encode(s).length;
const hasControl = (s) => [...s].some((c) => {
  const v = c.codePointAt(0);
  return v < 0x20 || v === 0x7f;
});

export function isBlockedHost(host) {
  if (typeof host !== "string" || !HOST_RE.test(host))
    return true;
  if (host === "localhost"
      || BLOCKED_SUFFIXES.some((s) => host.endsWith(s)))
    return true;
  // IP 字面量（v4 形态）拒：声明只认精确域名，
  // 防 SSRF 直达内网地址；DNS 解析后私网校验
  // 属传输层（NET.md §6）。
  if (/^\d+\.\d+\.\d+\.\d+$/.test(host)) return true;
  const tld = host.split(".").pop();
  if (!/^[a-z]{2,}$/.test(tld)
      && !tld.startsWith("xn--")) return true;
  return false;
}

function validPathTemplate(p, credentialIn) {
  if (typeof p !== "string" || !p.startsWith("/")
      || p.length > 512 || hasControl(p)
      || /[\s\\?#]/.test(p)) return false;
  const segs = p.split("/").slice(1);
  if (segs.some((s) => s === "" || s === "."
      || s === "..")) return false;
  // 凭据占位恰一处，可在段内带字面前后缀
  // （Telegram /bot{credential}/sendMessage）。
  const credCount = p.split("{credential}").length - 1;
  if (credentialIn === "path") {
    if (credCount !== 1) return false;
    const seg = segs.find((s) =>
      s.includes("{credential}"));
    if (!/^[A-Za-z0-9._~-]*\{credential\}[A-Za-z0-9._~-]*$/
        .test(seg)) return false;
  } else if (credCount !== 0) return false;
  // 其余花括号占位不开放（防模板注入扩权）；
  // 前缀通配只许末段 /*。
  const rest = p.replace("{credential}", "");
  if (/[{}]/.test(rest)) return false;
  const star = segs.indexOf("*");
  if (star >= 0 && star !== segs.length - 1)
    return false;
  return true;
}

// manifest.net 声明校验。回 {ok, errors, entries}
// entries 为规范化形（排序去重），校验失败逐项
// 点名不静默回落。legacy network（域名数组）
// 只作展示镜像：与 net 声明同在时须同集，单独
// 在位不构成任何网络授权。
export function validateNetDeclaration(manifest) {
  const errors = [];
  const m = manifest || {};
  const raw = m.net;
  const legacy = Array.isArray(m.network)
    ? m.network : [];
  if (raw === undefined || raw === null) {
    return { ok: true, errors, entries: [],
      legacyOnly: legacy.length > 0 };
  }
  if (!Array.isArray(raw)
      || raw.length === 0
      || raw.length > NET_LIMITS.maxEntries) {
    return { ok: false,
      errors: ["net:entries"], entries: [] };
  }
  const entries = [];
  const seen = new Set();
  for (const e of raw) {
    if (!e || typeof e !== "object"
        || Array.isArray(e)) {
      errors.push("net:entry"); continue;
    }
    const host = typeof e.host === "string"
      ? e.host : "";
    if (isBlockedHost(host))
      errors.push("net:host:" + host);
    const methods = Array.isArray(e.methods)
      ? [...new Set(e.methods)] : [];
    if (!methods.length
        || methods.length
          > NET_LIMITS.maxMethodsPerEntry
        || methods.some((x) =>
          !NET_METHODS.includes(x)))
      errors.push("net:methods:" + host);
    const credentialSlot =
      typeof e.credentialSlot === "string"
        ? e.credentialSlot : "";
    const credentialIn =
      typeof e.credentialIn === "string"
        ? e.credentialIn : "";
    if ((credentialSlot === "")
        !== (credentialIn === ""))
      errors.push("net:credential-pair:" + host);
    if (credentialSlot
        && !SLOT_RE.test(credentialSlot))
      errors.push("net:credential-slot:" + host);
    if (credentialIn
        && !["bearer", "header", "path"]
          .includes(credentialIn))
      errors.push("net:credential-in:" + host);
    let credentialHeader = "";
    if (credentialIn === "header") {
      credentialHeader =
        typeof e.credentialHeader === "string"
          ? e.credentialHeader : "";
      if (!HEADER_NAME_RE.test(credentialHeader)
          || /^(authorization|cookie|host)$/i
            .test(credentialHeader))
        errors.push(
          "net:credential-header:" + host);
    }
    const paths = Array.isArray(e.paths)
      ? [...new Set(e.paths)] : [];
    if (!paths.length
        || paths.length
          > NET_LIMITS.maxPathsPerEntry
        || paths.some((p) =>
          !validPathTemplate(p, credentialIn)))
      errors.push("net:paths:" + host);
    const purpose = typeof e.purpose === "string"
      ? e.purpose : "";
    if (!purpose || hasControl(purpose)
        || [...purpose].length
          > NET_LIMITS.purposeMaxChars)
      errors.push("net:purpose:" + host);
    const redirects = e.redirects === undefined
      ? "none" : e.redirects;
    if (!["none", "same-host"].includes(redirects))
      errors.push("net:redirects:" + host);
    const entry = {
      host,
      methods: [...methods].sort(),
      paths: [...paths].sort(),
      credentialSlot, credentialIn,
      credentialHeader, purpose, redirects,
    };
    const key = entryKey(entry);
    if (seen.has(key))
      errors.push("net:duplicate:" + host);
    seen.add(key);
    entries.push(entry);
  }
  if (legacy.length) {
    const declaredHosts = [...new Set(
      entries.map((e) => e.host))].sort();
    const legacySorted = [...new Set(legacy)].sort();
    if (JSON.stringify(declaredHosts)
        !== JSON.stringify(legacySorted))
      errors.push("net:legacy-network-mismatch");
  }
  entries.sort((a, b) =>
    entryKey(a) < entryKey(b) ? -1 : 1);
  return { ok: errors.length === 0, errors, entries,
    legacyOnly: false };
}

// 条目键：第五维授权按条目勾选绑此键；声明
// 任一字段变更（更新包扩权）键即变，旧授权
// 不自动沿用，须重新确认（NET.md §2）。
export function entryKey(entry) {
  return [entry.host,
    [...entry.methods].sort().join("+"),
    [...entry.paths].sort().join("+"),
    entry.credentialSlot || "-",
    entry.credentialIn || "-",
    entry.credentialHeader || "-",
    entry.redirects || "none",
  ].join("|");
}

// 签名载荷规范段：net 声明在位才追加，缺段
// 不占位（旧包验签不变）；段内逐条目规范
// JSON 排序连接，篡改任一字段载荷必变。
// 宿主/作者工具在现行 ui/net/icon 段之后、
// 尾换行之前插入本段（NET.md §2）。
export function canonicalNetSegment(entries) {
  if (!entries || !entries.length) return "";
  const lines = entries.map((e) => JSON.stringify({
    host: e.host,
    methods: [...e.methods].sort(),
    paths: [...e.paths].sort(),
    credentialSlot: e.credentialSlot || "",
    credentialIn: e.credentialIn || "",
    credentialHeader: e.credentialHeader || "",
    purpose: e.purpose,
    redirects: e.redirects || "none",
  })).sort();
  return "\nnet2:" + lines.join(";");
}

function pathMatches(template, path, exactOnly) {
  if (template.endsWith("/*")) {
    const prefix = template.slice(0, -1);
    return path.startsWith(prefix)
      && path.length > prefix.length
      && !path.slice(prefix.length)
        .split("/").some((s) =>
          s === "" || s === "." || s === "..");
  }
  if (template === path) return true;
  // 凭据已注入的真实路径（重定向 Location）
  // 按占位段通配匹配，插件面仍须传模板原文。
  if (exactOnly || !template.includes("{credential}"))
    return false;
  const re = new RegExp("^" + template
    .replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
    .replace("\\{credential\\}", "[^/]+") + "$");
  return re.test(path);
}

function requestBodyText(body) {
  if (body === undefined || body === null) return "";
  if (typeof body === "string") return body;
  return JSON.stringify(body);
}

// 确认面预览：宿主原生渲染的唯一入参。凭据只
// 显槽名、路径占位显 •••、正文截断预览；
// 明文凭据永不进预览/日志/插件可见面。
export function buildConfirmationPreview(
    manifest, entry, request) {
  const bodyText = requestBodyText(request.body);
  const query = request.query || {};
  return {
    surface: NET_CONFIRM_SURFACE,
    pluginId: manifest.id || "",
    pluginName: manifest.name || "",
    host: entry.host,
    method: request.method,
    pathDisplay: String(request.path || "")
      .replace("{credential}", "•••"),
    queryKeys: Object.keys(query).sort(),
    purpose: entry.purpose,
    credentialSlot: entry.credentialSlot || null,
    bodyBytes: byteLen(bodyText),
    bodyPreview: [...bodyText]
      .slice(0, NET_LIMITS.previewBodyChars)
      .join(""),
    bodyTruncated: [...bodyText].length
      > NET_LIMITS.previewBodyChars,
  };
}

// 授权判定单点。入参：
//   manifest  插件 manifest（含 net 声明）
//   grants    {net:bool, netEntries:[entryKey]}
//             第五维授权，默认 {net:false}
//   segments  分段开关（缺省全关）
//   platform  "ios" | "web"
//   request   {host, method, path, query?,
//              headers?, body?, credentialSlot?}
//   context   {foreground:bool,
//              confirmPolicy:"always"|"granted"}
// 回 {outcome:"allow"|"confirm"|"deny", code?,
//     entry?, preview?}。confirm 表示须经确认面
// 逐次确认后才可传输；deny 带错误码，宿主以
// 该码抛给插件，不静默降级、不入离线队列。
export function authorizeNetRequest(input) {
  const { manifest, platform, request } = input;
  const grants = input.grants || {};
  const segments = { ...NET_SEGMENTS_DEFAULT,
    ...(input.segments || {}) };
  const context = input.context || {};
  const deny = (code) => ({ outcome: "deny", code });

  const transportOn = platform === "ios"
    ? segments.transportIos
    : platform === "web"
      ? segments.transportWeb : false;
  if (!segments.declare || !segments.confirm
      || !transportOn)
    return deny("net_feature_disabled");

  const decl = validateNetDeclaration(manifest);
  if (!decl.ok || !decl.entries.length)
    return deny("net_not_declared");
  if (!request || typeof request !== "object")
    return deny("net_invalid_request");
  const { host, method, path } = request;
  if (isBlockedHost(host))
    return deny("net_host_blocked");
  if (!NET_METHODS.includes(method)
      || typeof path !== "string"
      || !path.startsWith("/")
      || /[\s\\?#]/.test(path) || hasControl(path))
    return deny("net_invalid_request");
  const entry = decl.entries.find((e) =>
    e.host === host
    && e.methods.includes(method)
    && e.paths.some((t) =>
      pathMatches(t, path, true)));
  if (!entry) return deny("net_not_declared");
  if ((request.credentialSlot || "")
      !== (entry.credentialSlot || ""))
    return deny("net_not_declared");
  const query = request.query || {};
  if (typeof query !== "object"
      || Array.isArray(query)
      || Object.entries(query).some(([k, v]) =>
        CREDENTIAL_QUERY_RE.test(k)
        || typeof v !== "string"
        || hasControl(k) || hasControl(v)))
    return deny("net_invalid_request");
  const headers = request.headers || {};
  if (typeof headers !== "object"
      || Array.isArray(headers)
      || Object.entries(headers).some(([k, v]) =>
        !PLUGIN_HEADERS.has(k.toLowerCase())
        || typeof v !== "string" || hasControl(v)))
    return deny("net_invalid_request");
  let bodyText;
  try { bodyText = requestBodyText(request.body); }
  catch (_) { return deny("net_invalid_request"); }
  if (method === "GET" && bodyText !== "")
    return deny("net_invalid_request");
  if (byteLen(bodyText)
      > NET_LIMITS.requestBodyBytes)
    return deny("net_request_too_large");

  // 第五维授权：总开关默认关 + 按条目勾选，
  // 两者皆须在位（声明 ∩ 授权，只收紧）。
  const grantedEntries = Array.isArray(
    grants.netEntries) ? grants.netEntries : [];
  if (grants.net !== true
      || !grantedEntries.includes(entryKey(entry)))
    return deny("net_not_granted");

  const preview = buildConfirmationPreview(
    manifest, entry, request);
  // 外发不预授权：后台/无确认面恒拒（跳过或
  // 延前台由宿主调度面决定，不在此放行）。
  if (context.foreground !== true)
    return { outcome: "deny",
      code: "net_confirmation_unavailable",
      entry, preview };
  // 默认逐次确认；"granted" 为用户对该条目
  // 显式改设的免逐次确认（前台限定），
  // 缺省/未知值一律按 always。
  if (context.confirmPolicy === "granted")
    return { outcome: "allow", entry, preview };
  return { outcome: "confirm", entry, preview };
}

// 重定向校验：换域恒拒；同域仅声明
// redirects:"same-host" 且方法不变、跳数
// 未超上限才许跟随，其余回 3xx 本体给插件。
export function validateRedirect(input) {
  const { entry, method, location, hops } = input;
  let url;
  try { url = new URL(location); }
  catch (_) {
    return { follow: false,
      code: "net_redirect_blocked" };
  }
  if (url.protocol !== "https:"
      || url.username || url.password
      || (url.port && url.port !== "443")
      || url.hostname !== entry.host
      || isBlockedHost(url.hostname))
    return { follow: false,
      code: "net_redirect_blocked" };
  if (entry.redirects !== "same-host"
      || hops >= NET_LIMITS.maxRedirects
      || !entry.methods.includes(method)
      || !entry.paths.some((t) =>
        pathMatches(t, url.pathname)))
    return { follow: false, code: null };
  return { follow: true, code: null,
    path: url.pathname };
}

// capabilities 加性面（双端同形）：features.net
// 只认分段全开（declare+confirm+本端传输），
// 授权与声明另行如实回，不以授权冒充能力、
// 不以声明冒充授权。Web 另回 cors:"browser"
// 明示跨源限制由浏览器裁定、不可达回
// net_cors_unreachable，不经中继代理。
export function netCapability(input) {
  const { manifest, platform } = input;
  const grants = input.grants || {};
  const segments = { ...NET_SEGMENTS_DEFAULT,
    ...(input.segments || {}) };
  const transportOn = platform === "ios"
    ? segments.transportIos
    : platform === "web"
      ? segments.transportWeb : false;
  const decl = validateNetDeclaration(manifest);
  const grantedEntries = Array.isArray(
    grants.netEntries) ? grants.netEntries : [];
  const effective = decl.entries.filter((e) =>
    grants.net === true
    && grantedEntries.includes(entryKey(e)));
  return {
    featuresNet: !!(segments.declare
      && segments.confirm && transportOn),
    grantsNet: grants.net === true,
    net: {
      declared: decl.entries.map((e) => ({
        host: e.host, methods: e.methods,
        paths: e.paths,
        credentialSlot: e.credentialSlot || null,
        purpose: e.purpose })),
      grantedHosts: [...new Set(
        effective.map((e) => e.host))].sort(),
      confirmPolicy: "always",
      transport: platform === "web"
        ? "browser-fetch" : "urlsession",
      cors: platform === "web" ? "browser" : null,
      limits: {
        requestBodyBytes:
          NET_LIMITS.requestBodyBytes,
        responseBodyBytes:
          NET_LIMITS.responseBodyBytes,
        timeoutMs: NET_LIMITS.timeoutMs,
        maxRequestsPerRun:
          NET_LIMITS.maxRequestsPerRun,
      },
    },
  };
}
