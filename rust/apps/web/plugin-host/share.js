// moment.share Web 同形面（宿主 API 二期，
// features.share 默认开）：与 iOS
// BridgePluginShare（MomentBridgePluginIndex.swift）
// 同契约——manifest share 声明 text/url 子集、
// 门序（配额 → 开关 → 声明/载荷校验 → 前台
// 呈现）、错误码、回形 {presented,completed,
// target} 逐项同。系统分享面经 navigator.share
// 拉起、目标由用户选，后台/无呈现面回
// share_unavailable 不冒充直发；无发布 API 的
// 平台只做分享拉起。契约真源
// docs/HOST-API-UPGRADE.md §4.3，conformance
// 向量锁本模块行为与 iOS 常量对账。
// 宿主接线已随 275 合批落地：host.js
// parsePackage 认 share 字段、signaturePayload
// 追加 share 段、capabilities features.share 认
// 本机开关∩声明∩hooks.share、Worker 注入
// moment.share 经 syncRequest kind:"share" 到
// 主线程 hooks.share（panel 以本模块 createShare
// 构造），面板呈现面带
// data-safety="moment.safety.share"。
(function (global) {
  "use strict";
  const KINDS = ["text", "url"];
  const LIMITS = { maxPerRun: 3, titleMaxChars: 200,
    textMaxBytes: 32768, urlMaxChars: 2048,
    waitMaxMs: 180000 };
  const enc = new TextEncoder();
  function err(code, message) {
    const e = new Error(message || code); e.code = code;
    return e;
  }
  // 开关只认宿主显式传入 enabled===true（面板
  // 认本机开关默认开 276 翻开），无远程开启面
  // （与 iOS 本机 UserDefaults 同义）。
  function enabled(opts) {
    return !!(opts && opts.enabled === true);
  }
  // manifest share 声明校验：text/url 子集且无
  // 重复（重复使签名段与解析集分叉），与 iOS
  // parse 同回码 invalid_params。
  function validateManifest(manifest) {
    const share = (manifest && manifest.share) || [];
    if (!Array.isArray(share)
        || share.some((k) => typeof k !== "string"
            || !KINDS.includes(k))
        || new Set(share).size !== share.length)
      throw err("invalid_params",
        "plugin share declaration invalid");
    return [...share];
  }
  // 签名载荷 share 段（与 iOS signingPayload /
  // sign-plugin 同式：非空才追加，序在 net 段后、
  // icon 段前）。
  function signatureSegment(manifest) {
    const share = (manifest && manifest.share) || [];
    return share.length
      ? "\nshare:" + [...share].sort().join(",") : "";
  }
  // 载荷校验单点：未知键/类型错/空载荷/超限/
  // 坏 URL 回 invalid_params；字段超出声明回
  // scope_denied。URL 只认 http/https 且禁内嵌
  // 凭据。title 伴随 text/url，单独不成立。
  function validatePayload(declared, payload) {
    const bad = (m) => { throw err("invalid_params", m); };
    if (!payload || typeof payload !== "object"
        || Array.isArray(payload))
      bad("share payload must be a JSON object");
    if (Object.keys(payload).some(
        (k) => !["title", "text", "url"].includes(k)))
      bad("share keys invalid");
    const field = (k) => {
      if (payload[k] === undefined) return "";
      if (typeof payload[k] !== "string")
        bad("share fields must be strings");
      return payload[k];
    };
    const title = field("title");
    const text = field("text");
    const url = field("url");
    const hasText = text.trim().length > 0;
    const hasURL = url.length > 0;
    if (!hasText && !hasURL)
      bad("share text or url required");
    if (hasText && !declared.includes("text"))
      throw err("scope_denied",
        "share text not declared");
    if (hasURL && !declared.includes("url"))
      throw err("scope_denied",
        "share url not declared");
    if ([...title].length > LIMITS.titleMaxChars
        || enc.encode(text).length > LIMITS.textMaxBytes
        || url.length > LIMITS.urlMaxChars)
      bad("share payload too large");
    if (hasURL) {
      let u;
      try { u = new URL(url); } catch (_) {
        bad("share url invalid");
      }
      if ((u.protocol !== "http:"
            && u.protocol !== "https:")
          || !u.hostname || u.username || u.password)
        bad("share url invalid");
    }
    return { title, text: hasText ? text : "", url };
  }
  // 系统分享面衔接单点：navigator.share 拉起。
  // 后台（visibilityState 非 visible）/无
  // navigator.share/canShare 不过回
  // share_unavailable；用户取消（AbortError）回
  // completed=false 不抛错；NotAllowedError（无
  // 手势激活等）回 share_unavailable。target
  // Web 无对应物回 null（与 iOS 同形不虚报）。
  async function present(payload, env) {
    env = env || {};
    const nav = env.navigator
      || (typeof navigator !== "undefined"
        ? navigator : null);
    const doc = env.document
      || (typeof document !== "undefined"
        ? document : null);
    if (doc && doc.visibilityState
        && doc.visibilityState !== "visible")
      throw err("share_unavailable",
        "system share sheet unavailable "
        + "(background or no presenter)");
    const data = {};
    if (payload.title) data.title = payload.title;
    if (payload.text) data.text = payload.text;
    if (payload.url) data.url = payload.url;
    if (!nav || typeof nav.share !== "function"
        || (typeof nav.canShare === "function"
            && !nav.canShare(data)))
      throw err("share_unavailable",
        "system share sheet unavailable "
        + "(background or no presenter)");
    try {
      await nav.share(data);
    } catch (e) {
      if (e && e.name === "AbortError")
        return { presented: true, completed: false,
          target: null };
      throw err("share_unavailable",
        "system share sheet unavailable "
        + "(background or no presenter)");
    }
    return { presented: true, completed: true,
      target: null };
  }
  // 宿主面工厂：一次运行一实例，配额/开关/声明
  // 门序与 iOS PluginRunSession.share 同式。
  // opts: {enabled, declared, presenter?, env?,
  // onDiag?}；presenter 可注入（面板钩子/测试），
  // 缺省认 navigator.share。Diag 只记
  // completed/code，不记正文与 URL。
  function createShare(opts) {
    opts = opts || {};
    const declared = validateManifest(
      { share: opts.declared || [] });
    let count = 0;
    const diag = (line) => {
      if (typeof opts.onDiag === "function")
        opts.onDiag(line);
    };
    return async function share(payload) {
      count += 1;
      if (count > LIMITS.maxPerRun)
        throw err("plugin_quota_exceeded",
          "share quota exceeded");
      if (!enabled(opts)) {
        diag("PLUGIN share_refused "
          + "code=share_disabled");
        throw err("share_disabled",
          "moment.share is disabled");
      }
      const valid = validatePayload(declared, payload);
      const presenter = typeof opts.presenter
          === "function"
        ? opts.presenter
        : (p) => present(p, opts.env);
      let outcome;
      try {
        outcome = await presenter(valid);
      } catch (e) {
        diag("PLUGIN share_refused code="
          + ((e && e.code) || "share_unavailable"));
        throw e;
      }
      diag("PLUGIN share_result completed="
        + (outcome.completed ? 1 : 0));
      return outcome;
    };
  }
  global.MomentPluginShare = { KINDS, LIMITS, enabled,
    validateManifest, signatureSegment,
    validatePayload, present, createShare };
})(typeof globalThis !== "undefined" ? globalThis : this);
