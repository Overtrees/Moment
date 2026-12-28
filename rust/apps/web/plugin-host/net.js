// moment.net Web 同形面（宿主 API 二期线 B，
// 276 合批）：判定逐函数镜像契约单源
// bridge/contract/net-contract.mjs（规格
// bridge/contract/NET.md），传输认浏览器
// fetch 直连不经中继。分段开关 declare/
// confirm/transportWeb 已翻开（宿主接线
// host.js/panel.js 同批），第五维授权默认
// 关 + 按条目勾选 + 外发逐次确认仍为真门：
// 开关翻开只认能力在位，不冒充已授权。
// 凭据槽认配置密钥面句柄（opts.credential
// 注入，面板认 config.js
// resolveCredential）；缺凭据恒回
// net_credential_missing，不让用户白确认、
// 不冒充可直发。Worker 内 fetch 仍禁用，
// 网络只经宿主消息通道（kind:"net"）。
(function (global) {
  "use strict";
  // 分段开关（宿主侧）：本批三段翻开；
  // transportIos 只供双端同形对账，本端
  // 判定认 transportWeb。任一段关判定恒
  // net_feature_disabled（负对照可注入关）。
  const SEGMENTS = Object.freeze({
    declare: true, confirm: true,
    transportIos: true, transportWeb: true });
  const LIMITS = Object.freeze({
    maxEntries: 8, maxPathsPerEntry: 8,
    maxMethodsPerEntry: 5,
    requestBodyBytes: 262144,
    responseBodyBytes: 262144,
    timeoutMs: 15000, maxRequestsPerRun: 20,
    confirmWaitMs: 180000, confirmMaxPerRun: 20,
    maxRedirects: 3, purposeMaxChars: 120,
    previewBodyChars: 500 });
  const METHODS = Object.freeze(
    ["GET", "POST", "PUT", "PATCH", "DELETE"]);
  const ERRORS = Object.freeze([
    "net_feature_disabled", "net_not_declared",
    "net_not_granted", "net_confirmation_declined",
    "net_confirmation_unavailable",
    "net_invalid_request", "net_host_blocked",
    "net_redirect_blocked", "net_credential_missing",
    "net_quota_exceeded", "net_request_too_large",
    "net_response_too_large", "net_timeout",
    "net_transport_failed", "net_cors_unreachable"]);
  const CONFIRM_SURFACE = "moment.safety.net-confirm";
  const HOST_RE =
    /^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$/;
  const SLOT_RE = /^[A-Za-z][A-Za-z0-9_.-]{0,63}$/;
  const HEADER_NAME_RE = /^[A-Za-z][A-Za-z0-9-]{0,63}$/;
  const BLOCKED_SUFFIXES = [".local", ".internal",
    ".home", ".lan", ".intranet", ".corp"];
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
  function err(code, message) {
    const e = new Error(message || code);
    e.code = code;
    return e;
  }
  function isBlockedHost(host) {
    if (typeof host !== "string" || !HOST_RE.test(host))
      return true;
    if (host === "localhost"
        || BLOCKED_SUFFIXES.some(
          (s) => host.endsWith(s)))
      return true;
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
    const credCount = p.split("{credential}").length - 1;
    if (credentialIn === "path") {
      if (credCount !== 1) return false;
      const seg = segs.find(
        (s) => s.includes("{credential}"));
      if (!/^[A-Za-z0-9._~-]*\{credential\}[A-Za-z0-9._~-]*$/
          .test(seg)) return false;
    } else if (credCount !== 0) return false;
    const rest = p.replace("{credential}", "");
    if (/[{}]/.test(rest)) return false;
    const star = segs.indexOf("*");
    if (star >= 0 && star !== segs.length - 1)
      return false;
    return true;
  }
  // manifest.net 声明校验（镜像契约单源）：
  // 回 {ok,errors,entries,legacyOnly}，entries
  // 规范化（排序去重）；legacy network 只作
  // 展示镜像，同在须同集、单独不构成授权。
  function validateDeclaration(manifest) {
    const errors = [];
    const m = manifest || {};
    const raw = m.net;
    const legacy = Array.isArray(m.network)
      ? m.network : [];
    if (raw === undefined || raw === null)
      return { ok: true, errors, entries: [],
        legacyOnly: legacy.length > 0 };
    if (!Array.isArray(raw) || raw.length === 0
        || raw.length > LIMITS.maxEntries)
      return { ok: false, errors: ["net:entries"],
        entries: [] };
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
          || methods.length > LIMITS.maxMethodsPerEntry
          || methods.some((x) => !METHODS.includes(x)))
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
      if (credentialSlot && !SLOT_RE.test(credentialSlot))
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
          errors.push("net:credential-header:" + host);
      }
      const paths = Array.isArray(e.paths)
        ? [...new Set(e.paths)] : [];
      if (!paths.length
          || paths.length > LIMITS.maxPathsPerEntry
          || paths.some(
            (p) => !validPathTemplate(p, credentialIn)))
        errors.push("net:paths:" + host);
      const purpose = typeof e.purpose === "string"
        ? e.purpose : "";
      if (!purpose || hasControl(purpose)
          || [...purpose].length
            > LIMITS.purposeMaxChars)
        errors.push("net:purpose:" + host);
      const redirects = e.redirects === undefined
        ? "none" : e.redirects;
      if (!["none", "same-host"].includes(redirects))
        errors.push("net:redirects:" + host);
      const entry = { host,
        methods: [...methods].sort(),
        paths: [...paths].sort(),
        credentialSlot, credentialIn,
        credentialHeader, purpose, redirects };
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
  function entryKey(entry) {
    return [entry.host,
      [...entry.methods].sort().join("+"),
      [...entry.paths].sort().join("+"),
      entry.credentialSlot || "-",
      entry.credentialIn || "-",
      entry.credentialHeader || "-",
      entry.redirects || "none"].join("|");
  }
  // 签名载荷 net2 段（镜像契约单源）：声明
  // 在位才追加，段序 ui/net/share/cfg/icon
  // 之后、尾换行之前（host.js 同式）。
  function canonicalSegment(entries) {
    if (!entries || !entries.length) return "";
    const lines = entries.map((e) => JSON.stringify({
      host: e.host,
      methods: [...e.methods].sort(),
      paths: [...e.paths].sort(),
      credentialSlot: e.credentialSlot || "",
      credentialIn: e.credentialIn || "",
      credentialHeader: e.credentialHeader || "",
      purpose: e.purpose,
      redirects: e.redirects || "none" })).sort();
    return "\nnet2:" + lines.join(";");
  }
  function signatureSegment(manifest) {
    // 宿主规范化 manifest.net=[] 认无声明
    // （原始声明 net:[] 仍由 parse 拒）。
    if (manifest && Array.isArray(manifest.net)
        && manifest.net.length === 0) return "";
    const decl = validateDeclaration(manifest || {});
    if (!decl.ok)
      throw err("invalid_params",
        "plugin net declaration invalid");
    return canonicalSegment(decl.entries);
  }
  function pathMatches(template, path, exactOnly) {
    if (template.endsWith("/*")) {
      const prefix = template.slice(0, -1);
      return path.startsWith(prefix)
        && path.length > prefix.length
        && !path.slice(prefix.length).split("/")
          .some((s) => s === "" || s === "."
            || s === "..");
    }
    if (template === path) return true;
    if (exactOnly
        || !template.includes("{credential}"))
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
  // 确认面预览单源构造：凭据只显槽名、路径
  // 占位打码、query 只显键名、正文截断明示。
  function buildPreview(manifest, entry, request) {
    const bodyText = requestBodyText(request.body);
    const query = request.query || {};
    return { surface: CONFIRM_SURFACE,
      pluginId: manifest.id || "",
      pluginName: manifest.name || "",
      host: entry.host, method: request.method,
      pathDisplay: String(request.path || "")
        .replace("{credential}", "•••"),
      queryKeys: Object.keys(query).sort(),
      purpose: entry.purpose,
      credentialSlot: entry.credentialSlot || null,
      bodyBytes: byteLen(bodyText),
      bodyPreview: [...bodyText]
        .slice(0, LIMITS.previewBodyChars).join(""),
      bodyTruncated: [...bodyText].length
        > LIMITS.previewBodyChars };
  }
  // 授权判定单点（镜像契约单源）：分段开关
  // → 声明 → 请求形态 → 第五维授权 → 确认
  // 策略；传输层只消费 allow/confirm 后确认。
  function authorize(input) {
    const { manifest, platform, request } = input;
    const grants = input.grants || {};
    const segments = { declare: false, confirm: false,
      transportIos: false, transportWeb: false,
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
    const decl = validateDeclaration(manifest);
    if (!decl.ok || !decl.entries.length)
      return deny("net_not_declared");
    if (!request || typeof request !== "object")
      return deny("net_invalid_request");
    const { host, method, path } = request;
    if (isBlockedHost(host))
      return deny("net_host_blocked");
    if (!METHODS.includes(method)
        || typeof path !== "string"
        || !path.startsWith("/")
        || /[\s\\?#]/.test(path) || hasControl(path))
      return deny("net_invalid_request");
    const entry = decl.entries.find((e) =>
      e.host === host && e.methods.includes(method)
      && e.paths.some(
        (t) => pathMatches(t, path, true)));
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
    if (byteLen(bodyText) > LIMITS.requestBodyBytes)
      return deny("net_request_too_large");
    const grantedEntries = Array.isArray(
      grants.netEntries) ? grants.netEntries : [];
    if (grants.net !== true
        || !grantedEntries.includes(entryKey(entry)))
      return deny("net_not_granted");
    const preview = buildPreview(
      manifest, entry, request);
    if (context.foreground !== true)
      return { outcome: "deny",
        code: "net_confirmation_unavailable",
        entry, preview };
    if (context.confirmPolicy === "granted")
      return { outcome: "allow", entry, preview };
    return { outcome: "confirm", entry, preview };
  }
  function validateRedirect(input) {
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
        || hops >= LIMITS.maxRedirects
        || !entry.methods.includes(method)
        || !entry.paths.some(
          (t) => pathMatches(t, url.pathname)))
      return { follow: false, code: null };
    return { follow: true, code: null,
      path: url.pathname };
  }
  // capabilities 加性面（镜像契约单源）。
  function capability(input) {
    const { manifest, platform } = input;
    const grants = input.grants || {};
    const segments = { declare: false, confirm: false,
      transportIos: false, transportWeb: false,
      ...(input.segments || {}) };
    const transportOn = platform === "ios"
      ? segments.transportIos
      : platform === "web"
        ? segments.transportWeb : false;
    const decl = validateDeclaration(manifest);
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
          requestBodyBytes: LIMITS.requestBodyBytes,
          responseBodyBytes: LIMITS.responseBodyBytes,
          timeoutMs: LIMITS.timeoutMs,
          maxRequestsPerRun: LIMITS.maxRequestsPerRun } } };
  }
  // ── 第五维授权存储（本机账，默认全关）──
  // 形 {<pluginId>:{net,entries:[entryKey],
  // policy:{<entryKey>:"granted"}}}；插件
  // 详情 net 段经 saveGrant 写（总开关+逐
  // 条目），安装确认只明示不代勾，本模块
  // 只认现读真值，
  // 无远程开启面。卸载 clearGrant 随删。
  const LS_GRANTS = "moment_web_net_grants_v1";
  function defaultStorage() {
    try {
      return typeof localStorage !== "undefined"
        ? localStorage : null;
    } catch (_) { return null; }
  }
  function loadGrantBook(storage) {
    const store = storage || defaultStorage();
    if (!store) return {};
    try {
      const raw = store.getItem(LS_GRANTS);
      const book = raw ? JSON.parse(raw) : {};
      return book && typeof book === "object"
        && !Array.isArray(book) ? book : {};
    } catch (_) { return {}; }
  }
  function loadGrants(pluginId, storage) {
    const rec = loadGrantBook(storage)[pluginId];
    if (!rec || typeof rec !== "object")
      return { net: false, netEntries: [],
        policy: {} };
    return { net: rec.net === true,
      netEntries: Array.isArray(rec.entries)
        ? rec.entries.filter(
            (x) => typeof x === "string") : [],
      policy: rec.policy
        && typeof rec.policy === "object"
        ? rec.policy : {} };
  }
  function saveGrant(pluginId, grant, storage) {
    const store = storage || defaultStorage();
    if (!store || !pluginId) return false;
    const book = loadGrantBook(store);
    book[pluginId] = {
      net: !!(grant && grant.net === true),
      entries: grant && Array.isArray(grant.netEntries)
        ? grant.netEntries.filter(
            (x) => typeof x === "string") : [],
      policy: grant && grant.policy
        && typeof grant.policy === "object"
        ? grant.policy : {} };
    try {
      store.setItem(LS_GRANTS, JSON.stringify(book));
      return true;
    } catch (_) { return false; }
  }
  function clearGrant(pluginId, storage) {
    const store = storage || defaultStorage();
    if (!store || !pluginId) return;
    const book = loadGrantBook(store);
    if (!(pluginId in book)) return;
    delete book[pluginId];
    try {
      store.setItem(LS_GRANTS, JSON.stringify(book));
    } catch (_) { /* 账已内存删，落盘失败下次覆盖 */ }
  }
  // 凭据路径段编码：段分隔/查询/片段字符
  // 必编码，冒号保留（Telegram bot token
  // 形 <id>:<secret> 在路径段合法）。
  function encodeCredential(value) {
    return encodeURIComponent(value)
      .replace(/%3A/gi, ":");
  }
  function buildURL(entry, request, credential,
      redirectPath) {
    let path = redirectPath || request.path;
    if (entry.credentialIn === "path") {
      if (redirectPath) {
        // 跟随跳凭据按声明重注入：定位模板
        // 占位段，整段以声明形重建，不透传
        // 上一跳 Location 里的凭据原文。
        const template = entry.paths.find((t) =>
          t.includes("{credential}")
          && pathMatches(t, redirectPath));
        if (template) {
          const tSegs = template.split("/");
          const pSegs = path.split("/");
          const at = tSegs.findIndex(
            (s) => s.includes("{credential}"));
          if (at >= 0 && at < pSegs.length)
            pSegs[at] = tSegs[at].replace(
              "{credential}",
              encodeCredential(credential));
          path = pSegs.join("/");
        }
      } else {
        path = path.replace("{credential}",
          encodeCredential(credential));
      }
    }
    const url = new URL(
      "https://" + entry.host + ":443" + path);
    if (!redirectPath && request.query) {
      for (const k of Object.keys(request.query)
          .sort())
        url.searchParams.set(k, request.query[k]);
    }
    return url;
  }
  async function readBodyCapped(resp) {
    if (resp.body
        && typeof resp.body.getReader === "function") {
      const reader = resp.body.getReader();
      const chunks = [];
      let total = 0;
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        total += value.length;
        if (total > LIMITS.responseBodyBytes) {
          try { await reader.cancel(); } catch (_) {}
          throw err("net_response_too_large",
            "response body exceeds "
            + LIMITS.responseBodyBytes + " bytes");
        }
        chunks.push(value);
      }
      const buf = new Uint8Array(total);
      let off = 0;
      for (const c of chunks) {
        buf.set(c, off); off += c.length;
      }
      return new TextDecoder().decode(buf);
    }
    const text = await resp.text();
    if (byteLen(text) > LIMITS.responseBodyBytes)
      throw err("net_response_too_large",
        "response body exceeds "
        + LIMITS.responseBodyBytes + " bytes");
    return text;
  }
  // 宿主面工厂：一次运行一实例，配额/判定/
  // 凭据/确认/传输门序与 iOS 同式。opts:
  // {manifest, grants|grantsProvider, segments?,
  // confirm(preview), credential(slot),
  // fetchFn?, foreground?, onDiag?,
  // confirmTimeoutMs?, timeoutMs?}；测试注入
  // fetchFn/confirm/credential，不发真请求。
  // Diag 只记 host/method/outcome/code/
  // status/耗时，不记正文/query 值/凭据。
  function createNet(opts) {
    opts = opts || {};
    const manifest = opts.manifest || {};
    let count = 0;
    let confirmCount = 0;
    const diag = (line) => {
      if (typeof opts.onDiag === "function")
        opts.onDiag(line);
    };
    const foreground = () => {
      if (typeof opts.foreground === "function")
        return opts.foreground() === true;
      if (typeof opts.foreground === "boolean")
        return opts.foreground;
      return typeof document !== "undefined"
        && document.visibilityState === "visible";
    };
    return async function request(req) {
      count += 1;
      if (count > LIMITS.maxRequestsPerRun)
        throw err("net_quota_exceeded",
          "net request quota exceeded");
      const grants = typeof opts.grantsProvider
          === "function"
        ? opts.grantsProvider() : (opts.grants || {});
      // 确认策略认条目键：先以 always 判定取
      // entry，再认 policy[entryKey] 改设。
      const probe = authorize({ manifest,
        platform: "web", grants,
        segments: opts.segments || SEGMENTS,
        request: req,
        context: { foreground: foreground() } });
      const policy = probe.entry && grants.policy
        ? grants.policy[entryKey(probe.entry)] : null;
      const decision = policy === "granted"
        && probe.outcome === "confirm"
        ? { ...probe, outcome: "allow" } : probe;
      const host = req && typeof req.host === "string"
        ? req.host : "-";
      const method = req
        && typeof req.method === "string"
        ? req.method : "-";
      diag("PLUGIN net_decision host=" + host
        + " method=" + method
        + " outcome=" + decision.outcome
        + (decision.code
          ? " code=" + decision.code : "")
        + " src=plugin:" + (manifest.id || "-"));
      if (decision.outcome === "deny")
        throw err(decision.code, decision.code);
      const entry = decision.entry;
      // 凭据存在性确认前核（只查有无）：缺失
      // 回 net_credential_missing 不白确认。
      let credential = null;
      if (entry.credentialSlot) {
        credential = typeof opts.credential
            === "function"
          ? await opts.credential(entry.credentialSlot)
          : null;
        if (typeof credential !== "string"
            || credential === "")
          throw err("net_credential_missing",
            "credential slot not configured: "
            + entry.credentialSlot);
      }
      if (decision.outcome === "confirm") {
        confirmCount += 1;
        if (confirmCount > LIMITS.confirmMaxPerRun)
          throw err("net_quota_exceeded",
            "net confirm quota exceeded");
        if (typeof opts.confirm !== "function")
          throw err("net_confirmation_unavailable",
            "net confirmation surface unavailable");
        const waitMs = opts.confirmTimeoutMs
          || LIMITS.confirmWaitMs;
        const accepted = await Promise.race([
          Promise.resolve(
            opts.confirm(decision.preview)),
          new Promise((r) => setTimeout(
            () => r(false), waitMs))]);
        if (!accepted)
          throw err("net_confirmation_declined",
            "user declined outbound request");
      }
      const fetchFn = opts.fetchFn
        || (typeof fetch === "function" ? fetch : null);
      if (!fetchFn)
        throw err("net_transport_failed",
          "fetch unavailable");
      const bodyText = requestBodyText(req.body);
      const started = Date.now();
      let redirectPath = null;
      let hops = 0;
      for (;;) {
        const url = buildURL(entry, req, credential,
          redirectPath);
        const headers = {};
        for (const [k, v] of Object.entries(
            req.headers || {}))
          headers[k] = v;
        if (bodyText && typeof req.body !== "string"
            && !Object.keys(headers).some(
              (k) => k.toLowerCase()
                === "content-type"))
          headers["Content-Type"] = "application/json";
        if (entry.credentialIn === "bearer")
          headers.Authorization = "Bearer " + credential;
        else if (entry.credentialIn === "header")
          headers[entry.credentialHeader] = credential;
        const controller =
          typeof AbortController !== "undefined"
            ? new AbortController() : null;
        const timer = controller ? setTimeout(
          () => controller.abort(),
          opts.timeoutMs || LIMITS.timeoutMs) : null;
        let resp;
        try {
          resp = await fetchFn(url.toString(), {
            method: req.method,
            headers,
            body: bodyText === "" ? undefined
              : bodyText,
            mode: "cors", credentials: "omit",
            redirect: "manual",
            referrerPolicy: "no-referrer",
            cache: "no-store",
            signal: controller
              ? controller.signal : undefined });
        } catch (e) {
          if (timer) clearTimeout(timer);
          const code = e && e.name === "AbortError"
            ? "net_timeout" : "net_cors_unreachable";
          diag("PLUGIN net_result host=" + entry.host
            + " method=" + req.method
            + " code=" + code
            + " ms=" + (Date.now() - started)
            + " src=plugin:" + (manifest.id || "-"));
          throw err(code, code === "net_timeout"
            ? "net request timed out"
            : "target unreachable from browser "
              + "(CORS or network); not proxied");
        }
        if (timer) clearTimeout(timer);
        // 浏览器 manual 重定向回 opaqueredirect
        // （status 0、Location 不可读）：不跟随
        // 亦不冒充 3xx 本体，如实回码（NET.md
        // §7 Web 形态差异，iOS 回 3xx 本体）。
        if (resp.type === "opaqueredirect"
            || resp.status === 0)
          throw err("net_redirect_blocked",
            "browser opaque redirect not followed");
        const status = resp.status;
        const location = resp.headers
          && typeof resp.headers.get === "function"
          ? resp.headers.get("location") : null;
        if (status >= 300 && status < 400
            && location) {
          const verdict = validateRedirect({
            entry, method: req.method,
            location: new URL(location, url).toString(),
            hops });
          if (verdict.code)
            throw err(verdict.code, verdict.code);
          if (verdict.follow) {
            hops += 1;
            redirectPath = verdict.path;
            continue;
          }
        }
        const text = await readBodyCapped(resp);
        const contentType = resp.headers
          && typeof resp.headers.get === "function"
          ? resp.headers.get("content-type") : null;
        diag("PLUGIN net_result host=" + entry.host
          + " method=" + req.method
          + " status=" + status
          + " ms=" + (Date.now() - started)
          + " src=plugin:" + (manifest.id || "-"));
        return { status,
          headers: { "content-type": contentType },
          bodyText: text };
      }
    };
  }
  global.MomentPluginNet = { SEGMENTS, LIMITS,
    METHODS, ERRORS, CONFIRM_SURFACE, LS_GRANTS,
    isBlockedHost, validateDeclaration, entryKey,
    canonicalSegment, signatureSegment,
    buildPreview, authorize, validateRedirect,
    capability, loadGrants, saveGrant, clearGrant,
    createNet };
})(typeof globalThis !== "undefined" ? globalThis : this);
