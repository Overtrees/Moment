// ── 附件句柄（宿主 API 二期线 D，契约
// bridge/contract/ATTACHMENT-HANDLES.md）──
// 不透明句柄供 net/share/ai 面消费，字节不
// 进脚本；确需字节走 readChunk 分块，写入
// begin/chunk/commit 原子落块。276 启用批
// 翻开：FEATURE_ENABLED=true，脚本面经
// host.js Worker moment.attachments 注入、
// 面板钩子接真实存储；声明∩授权∩锁定门
// 不变，锁定篇默认不可读。宿主经回调注入
// 附件解析/落块，字节留宿主侧；本模块不
// 直达存储。
(function (global) {
  "use strict";
  const FEATURE_ENABLED = true;
  const LIMITS = Object.freeze({
    attachmentChunkBytes: 65536,
    attachmentMaxBytes: 33554432,
    attachmentHandleTtlMs: 300000,
    attachmentMaxHandles: 16,
    attachmentMaxUploads: 4,
  });
  const PURPOSES = Object.freeze(
    ["net", "share", "ai", "read"]);
  const ERRORS = Object.freeze([
    "attachment_feature_disabled", "scope_denied",
    "note_locked", "attachment_not_found",
    "attachment_handle_not_found",
    "attachment_handle_expired",
    "attachment_purpose_mismatch",
    "attachment_too_large",
    "attachment_chunk_too_large",
    "attachment_upload_not_found",
    "attachment_upload_incomplete",
    "invalid_params", "plugin_quota_exceeded",
  ]);
  function err(code, message) {
    const e = new Error(message || code);
    e.code = code;
    return e;
  }
  function randomToken(prefix) {
    const buf = new Uint8Array(16);
    global.crypto.getRandomValues(buf);
    return prefix + [...buf]
      .map((b) => b.toString(16).padStart(2, "0"))
      .join("");
  }
  function b64encode(bytes) {
    let s = "";
    for (let i = 0; i < bytes.length; i += 8192)
      s += String.fromCharCode(
        ...bytes.subarray(i, i + 8192));
    return btoa(s);
  }
  function b64decode(text) {
    if (typeof text !== "string"
        || text.length % 4 !== 0
        || /[^A-Za-z0-9+/=]/.test(text))
      throw err("invalid_params", "dataB64 malformed");
    let s;
    try { s = atob(text); }
    catch { throw err("invalid_params",
      "dataB64 malformed"); }
    const out = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++)
      out[i] = s.charCodeAt(i);
    return out;
  }
  // capabilities 片段单点：host 合并进
  // features/limits（host 另认声明∩钩子）。
  function capabilitiesFragment() {
    return {
      features: { attachments: FEATURE_ENABLED },
      limits: { ...LIMITS },
    };
  }
  // 注册表：enabled 显式开才可用（面板认
  // FEATURE_ENABLED 传入，关时回 disabled）；
  // resolve(noteId, attachmentId) 宿主回调回
  // {name,mime,bytes(Uint8Array),locked} 或
  // null；commitWrite(noteId,name,mime,bytes)
  // 原子落块回 {attachmentId,blockId}；
  // noteLocked(noteId) 写面锁定复核。
  function createRegistry(opts) {
    opts = opts || {};
    const enabled = opts.enabled === true;
    const now = opts.now || (() => Date.now());
    const handles = new Map();
    const uploads = new Map();
    function gate() {
      if (!enabled)
        throw err("attachment_feature_disabled",
          "attachments feature is off");
    }
    function checkDeclared(ctx, layer) {
      if (!ctx || typeof ctx.pluginId !== "string"
          || !ctx.pluginId)
        throw err("invalid_params", "pluginId required");
      if (ctx.declared !== true)
        throw err("scope_denied",
          "attachments not declared");
      if (!ctx.grants || ctx.grants[layer] !== true)
        throw err("scope_denied",
          layer + " grant required");
    }
    function live(map, key, ctx, notFound) {
      const rec = map.get(key);
      if (!rec || rec.pluginId !== ctx.pluginId
          || rec.runId !== (ctx.runId || ""))
        throw err(notFound, "handle not found");
      if (now() >= rec.expiresAt) {
        map.delete(key);
        throw err("attachment_handle_expired",
          "handle expired");
      }
      return rec;
    }
    function resolveLive(rec) {
      const att = opts.resolve
        ? opts.resolve(rec.noteId, rec.attachmentId)
        : null;
      if (!att)
        throw err("attachment_not_found",
          "attachment not found");
      if (att.locked === true) {
        handles.delete(rec.handle);
        throw err("note_locked",
          "note is locked; attachment unreadable");
      }
      return att;
    }
    function meta(rec, att) {
      return { handle: rec.handle, name: att.name,
        mime: att.mime, bytes: att.bytes.length,
        purpose: rec.purpose,
        expiresAt: rec.expiresAt };
    }
    return {
      open(ctx, args) {
        gate();
        checkDeclared(ctx, "read");
        args = args || {};
        if (!PURPOSES.includes(args.purpose)
            || typeof args.noteId !== "string"
            || typeof args.attachmentId !== "string")
          throw err("invalid_params",
            "noteId/attachmentId/purpose required");
        const mine = [...handles.values()].filter(
          (r) => r.pluginId === ctx.pluginId
            && r.runId === (ctx.runId || "")).length;
        if (mine >= LIMITS.attachmentMaxHandles)
          throw err("plugin_quota_exceeded",
            "too many attachment handles");
        const rec = {
          handle: randomToken("att_"),
          pluginId: ctx.pluginId,
          runId: ctx.runId || "",
          noteId: args.noteId,
          attachmentId: args.attachmentId,
          purpose: args.purpose,
          expiresAt: now()
            + LIMITS.attachmentHandleTtlMs,
        };
        const att = resolveLive(rec);
        if (att.bytes.length
            > LIMITS.attachmentMaxBytes)
          throw err("attachment_too_large",
            "attachment exceeds limit");
        handles.set(rec.handle, rec);
        return meta(rec, att);
      },
      stat(ctx, handle) {
        gate();
        checkDeclared(ctx, "read");
        const rec = live(handles, handle, ctx,
          "attachment_handle_not_found");
        return meta(rec, resolveLive(rec));
      },
      readChunk(ctx, handle, args) {
        gate();
        checkDeclared(ctx, "read");
        const rec = live(handles, handle, ctx,
          "attachment_handle_not_found");
        if (rec.purpose !== "read")
          throw err("attachment_purpose_mismatch",
            "handle purpose is " + rec.purpose);
        args = args || {};
        const offset = args.offset === undefined
          ? 0 : args.offset;
        const maxBytes = args.maxBytes === undefined
          ? LIMITS.attachmentChunkBytes
          : args.maxBytes;
        if (!Number.isInteger(offset) || offset < 0
            || !Number.isInteger(maxBytes)
            || maxBytes <= 0)
          throw err("invalid_params",
            "offset/maxBytes invalid");
        if (maxBytes > LIMITS.attachmentChunkBytes)
          throw err("attachment_chunk_too_large",
            "chunk exceeds limit");
        const att = resolveLive(rec);
        if (offset > att.bytes.length)
          throw err("invalid_params",
            "offset beyond end");
        const slice = att.bytes.subarray(
          offset, offset + maxBytes);
        const out = { dataB64: b64encode(slice),
          offset, returnedBytes: slice.length };
        if (offset + slice.length < att.bytes.length)
          out.nextOffset = offset + slice.length;
        return out;
      },
      // host-only：net/share/ai 面内部解析，
      // 不注入脚本；purpose 须与铸造一致。
      consume(ctx, handle, purpose) {
        gate();
        checkDeclared(ctx, "read");
        const rec = live(handles, handle, ctx,
          "attachment_handle_not_found");
        if (rec.purpose !== purpose)
          throw err("attachment_purpose_mismatch",
            "handle purpose is " + rec.purpose);
        const att = resolveLive(rec);
        return { noteId: rec.noteId,
          attachmentId: rec.attachmentId,
          name: att.name, mime: att.mime,
          bytes: att.bytes };
      },
      close(ctx, handle) {
        gate();
        const rec = handles.get(handle);
        if (!rec || rec.pluginId !== ctx.pluginId
            || rec.runId !== (ctx.runId || ""))
          return { closed: false };
        handles.delete(handle);
        return { closed: true };
      },
      beginWrite(ctx, args) {
        gate();
        checkDeclared(ctx, "write");
        args = args || {};
        if (typeof args.noteId !== "string"
            || typeof args.name !== "string"
            || !args.name
            || !Number.isInteger(args.totalBytes)
            || args.totalBytes < 0)
          throw err("invalid_params",
            "noteId/name/totalBytes required");
        if (args.totalBytes
            > LIMITS.attachmentMaxBytes)
          throw err("attachment_too_large",
            "attachment exceeds limit");
        if (opts.noteLocked
            && opts.noteLocked(args.noteId))
          throw err("note_locked",
            "note is locked; attachment unwritable");
        const mine = [...uploads.values()].filter(
          (r) => r.pluginId === ctx.pluginId
            && r.runId === (ctx.runId || "")).length;
        if (mine >= LIMITS.attachmentMaxUploads)
          throw err("plugin_quota_exceeded",
            "too many attachment uploads");
        const rec = {
          uploadId: randomToken("upl_"),
          pluginId: ctx.pluginId,
          runId: ctx.runId || "",
          noteId: args.noteId, name: args.name,
          mime: typeof args.mime === "string"
            ? args.mime : "application/octet-stream",
          totalBytes: args.totalBytes, nextSeq: 0,
          receivedBytes: 0, chunks: [],
          expiresAt: now()
            + LIMITS.attachmentHandleTtlMs,
        };
        uploads.set(rec.uploadId, rec);
        return { uploadId: rec.uploadId,
          expiresAt: rec.expiresAt };
      },
      writeChunk(ctx, uploadId, args) {
        gate();
        checkDeclared(ctx, "write");
        const rec = live(uploads, uploadId, ctx,
          "attachment_upload_not_found");
        args = args || {};
        if (args.seq !== rec.nextSeq)
          throw err("invalid_params",
            "chunk seq out of order");
        const bytes = b64decode(args.dataB64);
        if (bytes.length
            > LIMITS.attachmentChunkBytes)
          throw err("attachment_chunk_too_large",
            "chunk exceeds limit");
        if (rec.receivedBytes + bytes.length
            > rec.totalBytes)
          throw err("invalid_params",
            "chunk exceeds totalBytes");
        rec.chunks.push(bytes);
        rec.nextSeq += 1;
        rec.receivedBytes += bytes.length;
        return { receivedBytes: rec.receivedBytes };
      },
      commitWrite(ctx, uploadId) {
        gate();
        checkDeclared(ctx, "write");
        const rec = live(uploads, uploadId, ctx,
          "attachment_upload_not_found");
        if (rec.receivedBytes !== rec.totalBytes)
          throw err("attachment_upload_incomplete",
            "upload incomplete; nothing committed");
        if (opts.noteLocked
            && opts.noteLocked(rec.noteId)) {
          uploads.delete(uploadId);
          throw err("note_locked",
            "note is locked; attachment unwritable");
        }
        const bytes = new Uint8Array(rec.totalBytes);
        let at = 0;
        for (const c of rec.chunks) {
          bytes.set(c, at); at += c.length;
        }
        uploads.delete(uploadId);
        return opts.commitWrite(rec.noteId, rec.name,
          rec.mime, bytes);
      },
      abortWrite(ctx, uploadId) {
        gate();
        const rec = uploads.get(uploadId);
        if (!rec || rec.pluginId !== ctx.pluginId
            || rec.runId !== (ctx.runId || ""))
          return { aborted: false };
        uploads.delete(uploadId);
        return { aborted: true };
      },
      // 运行结束/停用/卸载/吊销全清。
      revokeAll(pluginId) {
        let n = 0;
        for (const [k, r] of handles)
          if (r.pluginId === pluginId) {
            handles.delete(k); n++;
          }
        for (const [k, r] of uploads)
          if (r.pluginId === pluginId) {
            uploads.delete(k); n++;
          }
        return n;
      },
    };
  }
  global.MomentAttachmentHandles = Object.freeze({
    FEATURE_ENABLED, LIMITS, PURPOSES, ERRORS,
    capabilitiesFragment, createRegistry,
  });
})(typeof window !== "undefined" ? window : globalThis);
