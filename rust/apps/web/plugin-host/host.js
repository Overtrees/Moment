// Moment Web 插件宿主首波（feat/web-plugin-host，
// 2026-12-26 用户裁定开）：按 bridge/contract/
// WEB-HOST.md 同构规格——Worker 沙箱、moment.call
// 同步语义（SharedArrayBuffer + Atomics.wait，
// 需跨源隔离）、manifest Ed25519 验签、声明∩授权
// 权限交集、商店/已安装最小面。
// 工具注册表与 iOS/relay 四方对账（conformance
// 脚本实读本文件 REGISTRY 段）；现行实现 26 件
// （首波十件 + 工具分发补齐批：batch/search/diag/
// 块写四件/restore/settings/editor 状态/events 与
// queue 本地形态），其余声明工具运行时回
// tool_unavailable_on_web，不假成功。events/queue
// 为 Web 本地形态（localStorage 落盘、明文事件、
// 无 relay 加密帧），capabilities 如实标注。
(function (global) {
  "use strict";

  // ── 工具注册表（conformance 对账源，勿手改漂移）──
  const REGISTRY = {
    protocolVersion: "2025-06-18",
    apiVersion: "1.0",
    tools: ["bridge_status","app_state","diag_tail","diag_search","export_probe","export_fail_probe","notes_list","notes_search","notes_get","ops_get_effective","ops_get_sources","ops_refresh","ops_validate","ops_command_preview","ops_command_issue","ops_command_revoke","ops_command_status","rescue_status","rescue_try_normal_start","rescue_arm_safe_mode","rescue_clear_caches","rescue_open_readonly","settings_get","settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","notes_delete_permanent","editor_delete_block","editor_move_block","editor_open","editor_get_state","editor_focus_block","editor_save_now","uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","backup_restore_snapshot","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch","export_note","events_subscribe","events_unsubscribe","events_poll","diag_stream_snapshot","queue_list","queue_result"],
    write: ["settings_set_language","settings_set_toggle","settings_clear_weather_key","notes_soft_delete","notes_restore_deleted","editor_delete_block","editor_move_block","editor_open","editor_focus_block","editor_save_now","notes_create","editor_insert_block","editor_update_block","editor_set_block_type","notes_batch"],
    ops: ["ops_refresh","notes_delete_permanent","rescue_try_normal_start","rescue_arm_safe_mode","backup_restore_snapshot","ops_command_issue","ops_command_revoke","rescue_clear_caches","rescue_open_readonly","diag_stream_snapshot"],
    testOnly: ["uitest_list_surfaces","uitest_run","uitest_get_result","uitest_measure","scenarios_list","scenarios_run","scenarios_get_result","metrics_create_settle","metrics_drag_trace","metrics_open_settle","metrics_input_latency","export_probe","export_fail_probe"],
    implemented: ["notes_list","notes_get","export_note","app_state","bridge_status","rescue_status","diag_stream_snapshot","notes_create","editor_insert_block","notes_soft_delete","notes_batch","notes_search","diag_tail","diag_search","editor_update_block","editor_set_block_type","editor_delete_block","editor_move_block","notes_restore_deleted","settings_get","editor_get_state","events_subscribe","events_unsubscribe","events_poll","queue_list","queue_result"],
  };
  const LIMITS = { timeoutMs: 5000, maxCalls: 200,
    scriptBytes: 262144, resultBytes: 262144,
    exportBytes: 524288 };
  const TOOLSET = new Set(REGISTRY.tools);
  const WRITE = new Set(REGISTRY.write);
  const OPS = new Set(REGISTRY.ops);
  const TESTONLY = new Set(REGISTRY.testOnly);
  const IMPLEMENTED = new Set(REGISTRY.implemented);

  function toolLayer(tool) {
    if (WRITE.has(tool)) return "write";
    if (OPS.has(tool)) return "ops";
    return "read";
  }
  function err(code, message) {
    const e = new Error(message || code); e.code = code;
    return e;
  }
  const enc = new TextEncoder();
  const dec = new TextDecoder();
  function b64ToBytes(s) {
    const bin = atob(s); const out = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
    return out;
  }
  async function sha256Hex(bytes) {
    const h = await crypto.subtle.digest("SHA-256", bytes);
    return [...new Uint8Array(h)]
      .map((b) => b.toString(16).padStart(2, "0")).join("");
  }
  // 规范 JSON（键排序，与 iOS BridgeCanonical 同口径）
  function canonical(v) {
    if (v === null || typeof v !== "object")
      return JSON.stringify(v);
    if (Array.isArray(v))
      return "[" + v.map(canonical).join(",") + "]";
    return "{" + Object.keys(v).sort().map((k) =>
      JSON.stringify(k) + ":" + canonical(v[k])).join(",") + "}";
  }
  async function docHashOf(memo) {
    return sha256Hex(enc.encode(canonical(memo)));
  }

  // ── 包解析与验签 ──
  function parsePackage(source) {
    if (enc.encode(source).length > LIMITS.scriptBytes)
      throw err("plugin_script_too_large");
    const close = source.indexOf("*/");
    if (!source.startsWith("/* moment-plugin") || close < 0)
      throw err("plugin_bad_package", "missing manifest header");
    const header = source.slice(0, close);
    let manifest;
    try {
      manifest = JSON.parse(header.slice(
        header.indexOf("{"), header.lastIndexOf("}") + 1));
    } catch (_) { throw err("plugin_bad_package", "manifest json"); }
    for (const f of ["id","name","version","apiVersion",
        "author","tools","publicKey","signature"])
      if (manifest[f] === undefined || manifest[f] === "")
        throw err("plugin_bad_package", "missing " + f);
    return { manifest, body: source.slice(close + 2) };
  }
  function signaturePayload(manifest, body) {
    const head = ["moment-plugin-v1", manifest.id,
      manifest.name, manifest.version, manifest.apiVersion,
      manifest.author, manifest.publicKey,
      [...manifest.tools].sort().join(",")].join("\n")
      + ((manifest.uiDrive || []).length
        ? "\nui:" + [...manifest.uiDrive].sort().join(",") + "\n"
        : "\n");
    const hb = enc.encode(head); const bb = enc.encode(body);
    const out = new Uint8Array(hb.length + bb.length);
    out.set(hb); out.set(bb, hb.length);
    return out;
  }
  async function verifyPackage(pkg) {
    const key = await crypto.subtle.importKey("raw",
      b64ToBytes(pkg.manifest.publicKey),
      { name: "Ed25519" }, false, ["verify"]);
    const ok = await crypto.subtle.verify("Ed25519", key,
      b64ToBytes(pkg.manifest.signature),
      signaturePayload(pkg.manifest, pkg.body));
    if (!ok) throw err("plugin_signature_invalid");
    return true;
  }
  // 声明校验：未知/测试专用逐项点名拒绝；超授权不
  // 拒装（权限跟随授权口径），运行时 scope 门拒。
  function declarationCheck(manifest) {
    const bad = [];
    for (const t of manifest.tools || []) {
      if (!TOOLSET.has(t)) bad.push(t + ":unknown_tool");
      else if (TESTONLY.has(t)) bad.push(t + ":test_only_tool");
    }
    for (const u of manifest.uiDrive || [])
      if (!["tap","scroll","input"].includes(u))
        bad.push("uiDrive:" + u);
    if (bad.length)
      throw err("plugin_declaration_rejected", bad.join(", "));
    return true;
  }
  function effectiveTools(manifest, grants) {
    return (manifest.tools || []).filter((t) => {
      const layer = toolLayer(t);
      return layer === "read" || grants[layer] === true;
    }).sort();
  }

  // ── 分发器（快照面，写面记录 ops 待宿主落盘）──
  function plainText(memo) {
    const parts = [];
    const walk = (nodes) => {
      for (const n of nodes || []) {
        if (typeof n.text === "string") parts.push(n.text);
        if (n.children) walk(n.children);
      }
    };
    walk(memo.doc);
    return parts.join(" ");
  }
  function tagsOf(memo) {
    const found = new Set();
    for (const m of plainText(memo)
        .matchAll(/#([\p{L}\p{N}_-]+)/gu)) found.add(m[1]);
    return [...found];
  }
  // ── 本地落盘（events/queue）：localStorage 为真源，
  // 无 localStorage 环境（无头单测）回落内存账；
  // localStorage 在位时恒以其为准，不读内存缓存。
  const LS_EVENTS = "moment_web_plugin_events_v1";
  const LS_QUEUE = "moment_web_plugin_queue_v1";
  const memStore = {};
  function lsGet(key) {
    try {
      if (global.localStorage) {
        const v = global.localStorage.getItem(key);
        return v ? JSON.parse(v) : null;
      }
    } catch (_) { /* 落内存账 */ }
    return memStore[key] ?? null;
  }
  function lsSet(key, value) {
    memStore[key] = value;
    try {
      if (global.localStorage)
        global.localStorage.setItem(key,
          JSON.stringify(value));
    } catch (_) { /* 内存账已留 */ }
  }
  function lsRaw(key) {
    try {
      return global.localStorage
        ? global.localStorage.getItem(key) : null;
    } catch (_) { return null; }
  }

  // ── 事件本地形态：订阅/seq/队列落 localStorage，
  // 主题限 notes.changed/editor.state（diag.stream
  // 未接、未知主题拒并点名）；事件明文存本地，不
  // 冒充 relay 加密帧。每订阅队列上限 200，超限
  // 丢最旧并计数 dropped；seq 单调、跨进程续增。
  const EVENT_TOPICS = ["notes.changed", "editor.state"];
  const EVENT_QUEUE_CAP = 200;
  const EVENT_MAX_SUBS = 8;
  const EVENT_TTL_MS = 7 * 24 * 3600 * 1000;
  function loadEvents() {
    const raw = lsGet(LS_EVENTS);
    const store = (raw && typeof raw === "object")
      ? raw : {};
    if (!store.epoch)
      store.epoch = "web-" + Date.now().toString(36)
        + "-" + Math.random().toString(36).slice(2, 8);
    if (!store.subs || typeof store.subs !== "object")
      store.subs = {};
    const now = Date.now();
    for (const [id, sub] of Object.entries(store.subs))
      if (!sub || now - (sub.createdAt || 0) > EVENT_TTL_MS)
        delete store.subs[id];
    return store;
  }
  function emitEvent(store, topic, payload) {
    for (const sub of Object.values(store.subs)) {
      if (!(sub.topics || []).includes(topic)) continue;
      sub.seq = (sub.seq || 0) + 1;
      sub.queue = sub.queue || [];
      sub.queue.push({ seq: sub.seq, ts: Date.now(),
        topic, ...payload });
      while (sub.queue.length > EVENT_QUEUE_CAP) {
        sub.queue.shift();
        sub.dropped = (sub.dropped || 0) + 1;
      }
    }
  }
  function memoSig(m) {
    return [m.updatedAt || "", m.deletedAt || 0,
      (m.doc || []).length, m.title || ""].join("|");
  }
  function signaturesOf(memos) {
    const out = {};
    for (const m of memos) out[m.id] = memoSig(m);
    return out;
  }

  function makeDispatcher(snapshot, grants, hooks) {
    // snapshot: {memos:[memo...], md:{id:md}, html:{id:html},
    //   diag:[...]}；memo 为落盘态 JSON。
    const memos = JSON.parse(JSON.stringify(snapshot.memos || []));
    const md = snapshot.md || {}; const html = snapshot.html || {};
    const ops = []; const idem = new Set();
    let calls = 0;
    const byId = (id) => memos.find((m) => m.id === id);
    async function summary(m) {
      const s = { id: m.id, title: m.title || "",
        pinned: !!m.pinned, createdAt: m.createdAt,
        updatedAt: m.updatedAt,
        blockCount: (m.doc || []).length,
        snippet: plainText(m).slice(0, 120),
        tags: tagsOf(m), docHash: await docHashOf(m) };
      if (m.deletedAt) s.deletedAt = m.deletedAt;
      return s;
    }
    function checkHash(m, args) {
      return docHashOf(m).then((h) => {
        if (args.expectedDocHash
            && args.expectedDocHash !== h)
          throw err("doc_hash_mismatch");
        return h;
      });
    }
    function idemOnce(args) {
      if (!args.idempotencyKey) return false;
      if (idem.has(args.idempotencyKey)) return true;
      idem.add(args.idempotencyKey); return false;
    }
    // 事件产出：写面直发 + 宿主入口快照差分（插件
    // 外变更在下次宿主运行时补发给既有订阅；首见
    // 只建基线不洪泛，与 iOS attach 基线同口径）。
    // batch 内抑制逐 op 发，成功后按篇合并发。
    let emitDepth = 0;
    function emitNotes(kind, memoId) {
      if (emitDepth > 0) return;
      const store = loadEvents();
      emitEvent(store, "notes.changed", { kind, memoId });
      store.signatures = signaturesOf(memos);
      lsSet(LS_EVENTS, store);
    }
    (function diffOnEntry() {
      const store = loadEvents();
      const now = signaturesOf(memos);
      if (store.signatures
          && typeof store.signatures === "object") {
        const before = store.signatures;
        for (const m of memos) {
          if (before[m.id] === undefined)
            emitEvent(store, "notes.changed",
              { kind: m.deletedAt ? "trashed" : "created",
                memoId: m.id });
          else if (before[m.id] !== now[m.id]) {
            const wasDeleted =
              Number(before[m.id].split("|")[1]) > 0;
            emitEvent(store, "notes.changed", {
              kind: m.deletedAt && !wasDeleted ? "trashed"
                : !m.deletedAt && wasDeleted ? "restored"
                : "updated", memoId: m.id });
          }
        }
        for (const id of Object.keys(before))
          if (now[id] === undefined)
            emitEvent(store, "notes.changed",
              { kind: "deleted", memoId: id });
      }
      store.signatures = now;
      const seat = snapshot.editor?.memoId || null;
      if (store.editorSeen && store.editorSeat !== seat)
        emitEvent(store, "editor.state",
          { kind: seat ? "seated" : "unseated",
            memoId: seat });
      store.editorSeen = true;
      store.editorSeat = seat;
      lsSet(LS_EVENTS, store);
    })();
    // 块写共用守卫：篇在册 + 未软删 + docHash +
    // 幂等；回 {m, pre}（pre 为写前 docHash）。
    async function guardedMemo(args) {
      const m = byId(args.memoId || args.id);
      if (!m) throw err("note_not_found");
      if (m.deletedAt)
        throw err("invalid_params",
          "memo is soft-deleted: " + m.id);
      const pre = await checkHash(m, args);
      return { m, pre };
    }
    function blockIndex(m, blockId) {
      if (!blockId)
        throw err("invalid_params", "blockId required");
      const idx = (m.doc || []).findIndex(
        (b) => b.id === blockId);
      if (idx < 0)
        throw err("block_not_found",
          "no block with id " + blockId);
      return idx;
    }
    async function blockWriteResult(m, pre, extra) {
      const post = await docHashOf(m);
      return { memoId: m.id, targetId: m.id,
        blockOrder: (m.doc || []).map((b) => b.id),
        docHash: post, preDocHash: pre,
        postDocHash: post, ...extra };
    }
    function nodeText(node) {
      const parts = [];
      const walk = (n) => {
        if (typeof n.text === "string") parts.push(n.text);
        for (const c of n.children || []) walk(c);
      };
      walk(node || {});
      return parts.join(" ");
    }
    const handlers = {
      async notes_list(args) {
        let items = memos.filter((m) =>
          args.includeDeleted || !m.deletedAt);
        const limit = Math.min(100, Math.max(1,
          args.limit || 20));
        const offset = Math.max(0,
          parseInt(args.cursor || "0", 10) || 0);
        const page = items.slice(offset, offset + limit);
        const out = { items: await Promise.all(page.map(summary)),
          total: items.length };
        if (offset + page.length < items.length)
          out.nextCursor = String(offset + page.length);
        return out;
      },
      async notes_get(args) {
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        const s = await summary(m);
        s.blocks = m.doc || [];
        return s;
      },
      async export_note(args) {
        if (!args.id)
          throw err("invalid_params", "id required");
        const format = args.format || "md";
        if (format !== "md" && format !== "html")
          throw err("invalid_params",
            "format must be md or html");
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        const content = format === "html"
          ? (html[m.id] ?? null) : (md[m.id] ?? null);
        if (content === null)
          throw err("tool_unavailable_on_web",
            "export " + format + " not in snapshot");
        const bytes = enc.encode(content).length;
        if (bytes > LIMITS.exportBytes)
          throw err("export_too_large");
        return { id: m.id, title: m.title || "", format,
          content, bytes, docHash: await docHashOf(m),
          missingFiles: [] };
      },
      async app_state() {
        const active = memos.filter((m) => !m.deletedAt);
        return { platform: "web", memoCount: active.length,
          pendingDeletionCount: memos.length - active.length,
          libraryHash: await sha256Hex(enc.encode(
            memos.map((m) => m.id).sort().join(","))),
          dbOpen: true, loadFailed: false };
      },
      async bridge_status() {
        return { platform: "web", enabled: true,
          paired: false, localHost: true,
          protocolVersion: REGISTRY.protocolVersion,
          tools: REGISTRY.tools.length,
          implementedTools: [...IMPLEMENTED].sort(),
          eventsTransport: "web-local",
          eventSealing: false,
          queueTransport: "web-local" };
      },
      async rescue_status() {
        return { platform: "web", safeMode: false,
          readOnly: false };
      },
      async diag_stream_snapshot() {
        const entries = (snapshot.diag || []).slice(-100);
        return { entries, droppedDiag: 0,
          anomalyCount: entries.filter((e) =>
            /warn|error/i.test(String(e.level || ""))).length };
      },
      async notes_create(args) {
        if (idemOnce(args)) return { deduped: true };
        const now = new Date().toISOString();
        const id = "m-" + Math.random().toString(36).slice(2, 10)
          + "-" + Date.now().toString(36);
        const doc = (args.blocks || []).map((b, i) => ({
          id: id + "-b" + i, type: b.type || "paragraph",
          children: b.text !== undefined
            ? [{ text: b.text }] : (b.children || []) }));
        const memo = { id, title: args.title || "",
          createdAt: now, updatedAt: now, doc };
        memos.unshift(memo);
        ops.push({ op: "create", id });
        emitNotes("created", id);
        return { targetId: id, docHash: await docHashOf(memo) };
      },
      async editor_insert_block(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        const b = args.block || {};
        m.doc = m.doc || [];
        const node = { id: b.id || m.id + "-b"
            + m.doc.length + "-"
            + Date.now().toString(36),
          type: b.type || "paragraph",
          children: b.text !== undefined
            ? [{ text: b.text }] : (b.children || []) };
        if (m.doc.some((x) => x.id === node.id))
          throw err("invalid_params",
            "block id already exists: " + node.id);
        let insertAt = m.doc.length;
        if (typeof args.toIndex === "number")
          insertAt = Math.min(Math.max(0, args.toIndex),
            m.doc.length);
        else if (args.beforeBlockId)
          insertAt = blockIndex(m, args.beforeBlockId);
        else if (args.afterBlockId)
          insertAt = blockIndex(m, args.afterBlockId) + 1;
        m.doc.splice(insertAt, 0, node);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "insert_block", id: m.id });
        emitNotes("updated", m.id);
        return { targetId: m.id, blockId: node.id,
          index: insertAt, docHash: await docHashOf(m) };
      },
      async notes_soft_delete(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        m.deletedAt = Date.now();
        ops.push({ op: "soft_delete", id: m.id });
        emitNotes("trashed", m.id);
        return { targetId: m.id };
      },
      async notes_search(args) {
        const query = String(args.query || "").trim();
        if (!query)
          throw err("invalid_params", "query required");
        const needle = query.toLowerCase();
        const matched = memos.filter((m) => !m.deletedAt
          && ((m.title || "").toLowerCase().includes(needle)
            || plainText(m).toLowerCase().includes(needle)));
        const limit = Math.min(100, Math.max(1,
          args.limit || 20));
        return { items: await Promise.all(
            matched.slice(0, limit).map(summary)),
          totalMatched: matched.length };
      },
      async diag_tail(args) {
        const all = diagEntries(args);
        const minRank = levelRank(args.minLevel || "all");
        let filtered = all.filter(
          (e) => levelRank(e.level) >= minRank);
        if (typeof args.beforeTs === "number")
          filtered = filtered.filter(
            (e) => e.ts === null || e.ts < args.beforeTs);
        const limit = Math.min(200, Math.max(1,
          args.limit || 50));
        const page = byteGuard(filtered.slice(-limit));
        const out = { scope: args.scope || "today",
          entries: page, returned: page.length };
        if (page.length < filtered.length && page.length
            && page[0].ts !== null)
          out.nextBeforeTs = page[0].ts;
        if (args.archiveStamp)
          out.archiveStamp = args.archiveStamp;
        return out;
      },
      async diag_search(args) {
        const query = args.query;
        if (!query || typeof query !== "string")
          throw err("invalid_params", "query required");
        const all = diagEntries(args);
        let matched;
        if (args.regex) {
          let re;
          try {
            if (query.length > 200) throw new Error("long");
            re = new RegExp(query);
          } catch (_) {
            throw err("invalid_params", "bad regex");
          }
          matched = all.filter((e) => re.test(e.text));
        } else {
          matched = all.filter(
            (e) => e.text.includes(query));
        }
        const limit = Math.min(200, Math.max(1,
          args.limit || 50));
        const page = byteGuard(matched.slice(-limit));
        return { scope: args.scope || "today", query,
          totalMatched: matched.length,
          entries: page, returned: page.length };
      },
      async editor_update_block(args) {
        const { m, pre } = await guardedMemo(args);
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        let node = m.doc[idx];
        const type = node.type || "";
        const textTypes = ["paragraph", "heading", "todo",
          "quote", "callout", "codeBlock"];
        const listTypes = ["bulleted-list", "numbered-list"];
        let touched = false;
        if (listTypes.includes(type)
            && Array.isArray(args.items)) {
          node = { ...node, children: args.items.map(
            (it) => {
              if (typeof it?.text !== "string")
                throw err("invalid_params",
                  "list item text required");
              const item = { type: "list-item",
                children: [{ text: it.text }] };
              if (typeof it.checked === "boolean")
                item.attrs = { checked: it.checked };
              return item;
            }) };
          touched = true;
        } else if (textTypes.includes(type)) {
          node = { ...node,
            attrs: { ...(node.attrs || {}) } };
          if (typeof args.text === "string") {
            node.children = [{ text: args.text }];
            touched = true;
          }
          if (type === "todo"
              && typeof args.checked === "boolean") {
            node.attrs.checked = args.checked;
            touched = true;
          }
          if (type === "heading"
              && typeof args.level === "number") {
            node.attrs.level =
              Math.min(3, Math.max(1, args.level));
            touched = true;
          }
          if (type === "codeBlock" && "lang" in args) {
            if (args.lang) node.attrs.lang = args.lang;
            else delete node.attrs.lang;
            touched = true;
          }
          if (!Object.keys(node.attrs).length)
            delete node.attrs;
          if (type === "callout"
              && typeof args.variant === "string") {
            const v = args.variant.toLowerCase();
            node.calloutType = ["note", "warning", "tip",
              "important", "caution"].includes(v)
              ? v : "note";
            touched = true;
          }
        }
        if (!touched)
          throw err("invalid_params",
            "no updatable field for block type " + type
            + " (text/checked/level/variant/lang/items)");
        m.doc[idx] = node;
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "update_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, index: idx });
      },
      async editor_set_block_type(args) {
        const { m, pre } = await guardedMemo(args);
        const creatable = ["paragraph", "heading", "todo",
          "quote", "callout", "codeBlock",
          "bulleted-list", "numbered-list", "divider"];
        if (!creatable.includes(args.type))
          throw err("invalid_params",
            "type must be one of "
            + [...creatable].sort().join(","));
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        const old = m.doc[idx];
        const oldType = old.type || "";
        const listTypes = ["bulleted-list", "numbered-list"];
        let node;
        if (args.type === "divider") {
          node = { id: old.id, type: "divider" };
        } else if (listTypes.includes(args.type)) {
          const items = listTypes.includes(oldType)
            ? (old.children || []).map(
                (c) => nodeText(c))
            : [nodeText(old)];
          node = { id: old.id, type: args.type,
            children: items.map((text) => ({
              type: "list-item",
              children: [{ text }] })) };
          if (args.type === "numbered-list")
            node.attrs = {};
        } else {
          const text = listTypes.includes(oldType)
            ? (old.children || [])
                .map((c) => nodeText(c)).join("\n")
            : nodeText(old);
          node = { id: old.id, type: args.type,
            children: [{ text }] };
          if (args.type === "heading")
            node.attrs = { level: Math.min(3, Math.max(1,
              args.level || 2)) };
          if (args.type === "todo")
            node.attrs = { checked: !!args.checked };
          if (args.type === "callout") {
            const v = String(args.variant || "note")
              .toLowerCase();
            node.calloutType = ["note", "warning", "tip",
              "important", "caution"].includes(v)
              ? v : "note";
          }
          if (args.type === "codeBlock" && args.lang)
            node.attrs = { lang: args.lang };
        }
        m.doc[idx] = node;
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "set_block_type", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, fromType: oldType,
            toType: args.type, index: idx });
      },
      async editor_delete_block(args) {
        const { m, pre } = await guardedMemo(args);
        const idx = blockIndex(m, args.blockId);
        if (idemOnce(args)) return { deduped: true };
        const [removed] = m.doc.splice(idx, 1);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "delete_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre, {
          deletedBlock: { id: args.blockId,
            type: removed.type || "", index: idx } });
      },
      async editor_move_block(args) {
        const { m, pre } = await guardedMemo(args);
        const from = blockIndex(m, args.blockId);
        if (typeof args.toIndex !== "number"
            && !args.beforeBlockId && !args.afterBlockId)
          throw err("invalid_params",
            "one of toIndex/beforeBlockId/"
            + "afterBlockId is required");
        if (idemOnce(args)) return { deduped: true };
        const [moving] = m.doc.splice(from, 1);
        let insertAt;
        try {
          if (typeof args.toIndex === "number")
            insertAt = Math.min(Math.max(0, args.toIndex),
              m.doc.length);
          else if (args.beforeBlockId)
            insertAt = blockIndex(m, args.beforeBlockId);
          else
            insertAt = blockIndex(m, args.afterBlockId) + 1;
        } catch (e) {
          m.doc.splice(from, 0, moving);
          throw e;
        }
        m.doc.splice(insertAt, 0, moving);
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "move_block", id: m.id });
        emitNotes("updated", m.id);
        return blockWriteResult(m, pre,
          { blockId: args.blockId, fromIndex: from,
            index: insertAt });
      },
      async notes_restore_deleted(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        if (!m.deletedAt)
          throw err("invalid_params",
            "memo is not soft-deleted: " + m.id);
        if (idemOnce(args)) return { deduped: true };
        delete m.deletedAt;
        ops.push({ op: "restore_deleted", id: m.id });
        emitNotes("restored", m.id);
        const s = await summary(m);
        s.targetId = m.id;
        s.postDocHash = s.docHash;
        return s;
      },
      async settings_get() {
        const snap = snapshot.settings || {};
        const stored = lsRaw("moment_lang");
        const lang = snap.language || stored || "zh-CN";
        const weather = {};
        for (const [name, field] of [
            ["qweather", "QWEATHER_API_KEY"],
            ["caiyun", "CAIYUN_API_KEY"]]) {
          if (snap.weather?.[name]) {
            weather[name] = snap.weather[name];
          } else {
            const injected = !!global.__APP_CONFIG__?.[field];
            weather[name] = {
              state: injected ? "set" : "empty",
              source: injected ? "bundle" : "none" };
          }
        }
        return {
          language: { preference: lang, resolved: lang },
          toggles: { diagAutodel:
            snap.toggles?.diagAutodel
            ?? lsRaw("moment_diag_autodel_v1") === "1" },
          weather,
          bridge: await handlers.bridge_status({}),
        };
      },
      async editor_get_state(args) {
        const seat = snapshot.editor || null;
        if (!seat?.memoId) {
          if (args.memoId)
            throw err("nav_unavailable",
              "no editor is open");
          return { seated: false };
        }
        if (args.memoId && args.memoId !== seat.memoId)
          throw err("memo_busy",
            "memo " + seat.memoId
            + " is open in the editor, not " + args.memoId);
        const m = byId(seat.memoId);
        const out = { seated: true, memoId: seat.memoId,
          title: seat.title ?? m?.title ?? "",
          focusBlockId: seat.focusBlockId ?? null,
          editingBlockId: seat.editingBlockId ?? null,
          draggingId: seat.draggingId ?? null,
          blocks: (seat.blocks
            || (m?.doc || []).map(
              (b) => ({ id: b.id, type: b.type }))),
          columnsActive: !!seat.columnsActive };
        if (typeof seat.dirty === "boolean")
          out.dirty = seat.dirty;
        return out;
      },
      async notes_batch(args) {
        const allowed = ["notes_create",
          "editor_insert_block", "editor_update_block",
          "editor_set_block_type", "editor_delete_block",
          "editor_move_block"];
        if (!args.idempotencyKey)
          throw err("invalid_params",
            "idempotencyKey required");
        const list = args.ops;
        if (!Array.isArray(list) || list.length < 1
            || list.length > 50)
          throw err("invalid_params",
            "ops required (1...50)");
        for (const [i, op] of list.entries())
          if (!allowed.includes(op?.tool))
            throw err("invalid_params",
              "op " + i + " tool not allowed in batch: "
              + (op?.tool || "?"));
        const targetIds = [];
        for (const [i, op] of list.entries()) {
          if (op.tool === "notes_create") continue;
          const mid = op.arguments?.memoId;
          if (!mid)
            throw err("invalid_params",
              "op " + i + " memoId required");
          if (!byId(mid)) throw err("note_not_found");
          if (!targetIds.includes(mid)) targetIds.push(mid);
        }
        if (args.dryRun)
          return { dryRun: true, opCount: list.length,
            tools: list.map((o) => o.tool), targetIds,
            destructive: list.some(
              (o) => o.tool === "editor_delete_block") };
        if (idem.has(args.idempotencyKey))
          return { deduped: true };
        // 全成全败：批前深拷贝，任一失败整批回滚
        // （memos/ops/幂等账同回，事件不发）。
        const backupMemos =
          JSON.parse(JSON.stringify(memos));
        const backupOps = ops.length;
        const backupIdem = new Set(idem);
        const results = []; const createdIds = [];
        const affected = new Map();
        emitDepth++;
        try {
          for (const [i, op] of list.entries()) {
            const a = { ...(op.arguments || {}),
              idempotencyKey:
                args.idempotencyKey + ":" + i };
            let r;
            try {
              r = await handlers[op.tool](a);
            } catch (e) {
              throw err("batch_rolled_back",
                "op " + i + " (" + op.tool + ") failed ["
                + (e.code || "internal") + "] "
                + (e.message || e)
                + "; whole batch rolled back");
            }
            results.push(r);
            if (op.tool === "notes_create" && r.targetId) {
              createdIds.push(r.targetId);
              affected.set(r.targetId, "created");
            } else if (a.memoId) {
              affected.set(a.memoId, "updated");
            }
          }
        } catch (e) {
          memos.length = 0;
          memos.push(...backupMemos);
          ops.length = backupOps;
          idem.clear();
          for (const k of backupIdem) idem.add(k);
          throw e;
        } finally {
          emitDepth--;
        }
        idem.add(args.idempotencyKey);
        for (const [id, kind] of affected)
          emitNotes(kind, id);
        return { targetId: targetIds[0]
            || createdIds[0] || "",
          opCount: list.length, results, createdIds };
      },
      async events_subscribe(args, manifest) {
        const topics = [...new Set(
          Array.isArray(args.topics) ? args.topics : [])];
        const unknown = topics.filter(
          (t) => !EVENT_TOPICS.includes(t));
        if (!topics.length || unknown.length)
          throw err("invalid_params",
            "topics must be a non-empty subset of "
            + EVENT_TOPICS.join("/")
            + (unknown.length
              ? "; unknown: " + unknown.join(",") : ""));
        const store = loadEvents();
        const owner = manifest?.id || "";
        const sorted = [...topics].sort();
        const existing = Object.values(store.subs).find(
          (s) => s.owner === owner
            && JSON.stringify([...s.topics].sort())
              === JSON.stringify(sorted));
        if (existing) {
          lsSet(LS_EVENTS, store);
          return subPayload(store, existing);
        }
        if (Object.keys(store.subs).length
            >= EVENT_MAX_SUBS)
          throw err("subscription_limit",
            "too many event subscriptions (max "
            + EVENT_MAX_SUBS + ")");
        const sub = { id: "sub-"
            + Math.random().toString(36).slice(2, 10)
            + "-" + Date.now().toString(36),
          owner, topics: sorted, seq: 0, dropped: 0,
          queue: [], createdAt: Date.now() };
        store.subs[sub.id] = sub;
        lsSet(LS_EVENTS, store);
        return subPayload(store, sub);
      },
      async events_unsubscribe(args) {
        if (!args.subscriptionId)
          throw err("invalid_params",
            "subscriptionId required");
        const store = loadEvents();
        const existed = !!store.subs[args.subscriptionId];
        delete store.subs[args.subscriptionId];
        lsSet(LS_EVENTS, store);
        return { subscriptionId: args.subscriptionId,
          removed: existed };
      },
      async events_poll(args) {
        if (!args.subscriptionId
            || typeof args.subscriptionId !== "string"
            || args.subscriptionId.length > 256)
          throw err("invalid_params",
            "subscriptionId must be a non-empty string");
        const afterSeq = args.afterSeq ?? 0;
        if (!Number.isInteger(afterSeq) || afterSeq < 0)
          throw err("invalid_params",
            "afterSeq must be an integer >= 0");
        const read = () => {
          const store = loadEvents();
          const sub = store.subs[args.subscriptionId];
          if (!sub)
            return { subscriptionId: args.subscriptionId,
              events: [], dropped: 0, nextSeq: afterSeq,
              serverTs: Date.now(),
              transport: "web-local", sealed: false };
          const events = (sub.queue || [])
            .filter((e) => e.seq > afterSeq).slice(0, 100);
          return { subscriptionId: args.subscriptionId,
            events, dropped: sub.dropped || 0,
            nextSeq: events.length
              ? events[events.length - 1].seq : afterSeq,
            serverTs: Date.now(),
            transport: "web-local", sealed: false };
        };
        let out = read();
        const waitMs = Math.min(4000,
          Math.max(0, args.waitMs || 0));
        if (!out.events.length && waitMs > 0) {
          await new Promise((r) => setTimeout(r, waitMs));
          out = read();
        }
        return out;
      },
      async queue_list() {
        const entries = loadQueue();
        const items = entries.map((e) => ({
          queueId: e.queueId, tool: e.tool,
          status: e.status, enqueuedAt: e.enqueuedAt,
          expiresAt: e.expiresAt,
          ...(e.executedAt
            ? { executedAt: e.executedAt } : {}) }));
        return { items,
          pending: items.filter(
            (e) => e.status === "pending").length,
          serverTs: Date.now(), transport: "web-local" };
      },
      async queue_result(args) {
        if (!args.queueId
            || typeof args.queueId !== "string"
            || args.queueId.length > 128)
          throw err("invalid_params",
            "queueId must be a string");
        const e = loadQueue().find(
          (x) => x.queueId === args.queueId);
        if (!e)
          throw err("queue_not_found",
            "unknown queueId: " + args.queueId);
        return { queueId: e.queueId, tool: e.tool,
          status: e.status, enqueuedAt: e.enqueuedAt,
          expiresAt: e.expiresAt,
          ...(e.executedAt
            ? { executedAt: e.executedAt } : {}),
          ...(e.result !== undefined
            ? { result: e.result } : {}),
          ...(e.error !== undefined
            ? { error: e.error } : {}) };
      },
    };
    function subPayload(store, sub) {
      return { subscriptionId: sub.id,
        topics: [...sub.topics].sort(),
        nextSeq: sub.seq || 0, epoch: store.epoch,
        pollTool: "events_poll",
        queueCap: EVENT_QUEUE_CAP,
        transport: "web-local", sealed: false };
    }
    // Diag 条目源：快照在位用快照，否则读 Web
    // Diag localStorage 真源（moment_diag_v1 行串 /
    // moment_diag_archives_v1 归档），不回空假象。
    function levelRank(level) {
      return { trace: -1, all: -1, warn: 1,
        error: 2 }[level] ?? 0;
    }
    function normalizeDiag(raw, day) {
      if (raw && typeof raw === "object")
        return { ts: raw.ts ?? null,
          level: raw.level || "info",
          text: String(raw.text ?? "") };
      const text = String(raw);
      const m = text.match(
        /^\[(\d{2}):(\d{2}):(\d{2})(?: ([WET]))?\]/);
      const level = !m ? "info"
        : m[4] === "W" ? "warn" : m[4] === "E" ? "error"
        : m[4] === "T" ? "trace" : "info";
      let ts = null;
      if (m) {
        const d = day ? new Date(day + "T00:00:00")
          : new Date();
        d.setHours(+m[1], +m[2], +m[3], 0);
        ts = d.getTime();
      }
      return { ts, level, text };
    }
    function diagEntries(args) {
      const scope = args.scope || "today";
      if (scope === "archive") {
        const stamp = args.archiveStamp;
        if (!stamp)
          throw err("invalid_params",
            "archiveStamp required");
        const archives = snapshot.diagArchives
          || lsGet("moment_diag_archives_v1") || [];
        const arc = (Array.isArray(archives)
          ? archives : []).find((a) => a
            && (a.day === stamp || a.stamp === stamp
              || String(a.at) === stamp));
        if (!arc)
          throw err("invalid_params", "archive not found");
        return (arc.lines || arc.entries || []).map(
          (e) => normalizeDiag(e, arc.day));
      }
      if (scope !== "today")
        throw err("invalid_params",
          "scope must be today or archive");
      const raw = (snapshot.diag || []).length
        ? snapshot.diag
        : lsGet("moment_diag_v1") || [];
      return (Array.isArray(raw) ? raw : []).map(
        (e) => normalizeDiag(e));
    }
    function byteGuard(entries) {
      const out = [...entries];
      while (out.length > 1 && enc.encode(
          JSON.stringify({ entries: out })).length
          > LIMITS.resultBytes - 1024)
        out.shift();
      return out;
    }
    // 本地离线队列：只读查询面（入队写面未建，
    // 条目由宿主侧写入 localStorage）；过期 pending
    // 读时转 expired 并落盘，空队列如实回空。
    function loadQueue() {
      const raw = lsGet(LS_QUEUE);
      const entries = Array.isArray(raw) ? raw : [];
      let changed = false;
      const now = Date.now();
      for (const e of entries)
        if (e && e.status === "pending"
            && e.expiresAt && e.expiresAt < now) {
          e.status = "expired"; changed = true;
        }
      if (changed) lsSet(LS_QUEUE, entries);
      return entries.filter((e) => e && e.queueId);
    }
    return {
      ops, memos,
      async call(manifest, tool, args) {
        if (++calls > LIMITS.maxCalls)
          throw err("plugin_quota_exceeded");
        if (!(manifest.tools || []).includes(tool))
          throw err("scope_denied", "undeclared " + tool);
        const layer = toolLayer(tool);
        if (layer !== "read" && grants[layer] !== true)
          throw err("scope_denied", layer + " not granted");
        if (!IMPLEMENTED.has(tool))
          throw err("tool_unavailable_on_web", tool);
        const out = await handlers[tool](args || {}, manifest);
        if (enc.encode(JSON.stringify(out)).length
            > LIMITS.resultBytes)
          throw err("plugin_result_too_large");
        hooks.onCall && hooks.onCall(tool, layer);
        return out;
      },
    };
  }

  // ── Worker 沙箱（SAB 同步桥）──
  // 布局：Int32[0]=状态(0空闲1请求2响应) [1]=字节长；
  // 字节区偏移 8 起，容量 1MiB。
  const SAB_BYTES = 8 + 1048576;
  let running = false;
  function workerSource() {
    return `
      let sab=null,i32=null,u8=null,manifest=null,grants=null;
      const enc=new TextEncoder(),dec=new TextDecoder();
      function syncRequest(payload){
        const bytes=enc.encode(JSON.stringify(payload));
        if(bytes.length>1048576)throw Object.assign(
          new Error("plugin_result_too_large"),
          {code:"plugin_result_too_large"});
        u8.set(bytes,8);
        Atomics.store(i32,1,bytes.length);
        Atomics.store(i32,0,1);
        Atomics.notify(i32,0);
        while(Atomics.load(i32,0)!==2)
          Atomics.wait(i32,0,1,1000);
        const len=Atomics.load(i32,1);
        const out=dec.decode(u8.slice(8,8+len));
        Atomics.store(i32,0,0);Atomics.notify(i32,0);
        return JSON.parse(out);
      }
      function unwrap(r){
        if(r&&r.__error)throw Object.assign(
          new Error(r.__error.message||r.__error.code),
          {code:r.__error.code});
        return r?r.value:undefined;
      }
      // 沙箱收紧：无网络、无第二段代码、无存储直达。
      for(const k of ["fetch","importScripts","XMLHttpRequest",
          "WebSocket","EventSource","indexedDB","caches"])
        try{Object.defineProperty(self,k,
          {value:undefined,configurable:false});}catch(_){}
      self.onmessage=(e)=>{
        const d=e.data;
        sab=d.sab;i32=new Int32Array(sab);
        u8=new Uint8Array(sab);
        manifest=d.manifest;grants=d.grants;
        const moment=Object.freeze({
          call(tool,args){return unwrap(syncRequest(
            {kind:"call",tool,args:args||{}}));},
          confirm(title,message){return unwrap(syncRequest(
            {kind:"confirm",title,message}));},
          log(message){syncRequest(
            {kind:"log",message:String(message)});},
          capabilities(){return {
            apiVersion:${JSON.stringify(REGISTRY.apiVersion)},
            platform:"web",
            tools:d.effectiveTools,
            timeoutSeconds:${LIMITS.timeoutMs / 1000},
            maxCalls:${LIMITS.maxCalls},
            events:{transport:"web-local",sealed:false,
              topics:${JSON.stringify(EVENT_TOPICS)},
              queueCap:${EVENT_QUEUE_CAP}},
            queue:{transport:"web-local",
              enqueue:false}};},
        });
        try{
          const fn=new Function("moment","body",
            '"use strict";return eval(body);');
          let result=fn(moment,d.body);
          self.postMessage({ok:true,
            result:result===undefined?null:result});
        }catch(ex){
          self.postMessage({ok:false,code:ex.code||
            "plugin_script_error",
            message:String(ex.message||ex)});
        }
      };`;
  }
  async function runPlugin(pkg, snapshot, grants, hooks) {
    if (running) throw err("plugin_busy");
    if (typeof SharedArrayBuffer === "undefined"
        || !global.crossOriginIsolated)
      throw err("plugin_host_unavailable",
        "cross-origin isolation required");
    declarationCheck(pkg.manifest);
    const dispatcher = makeDispatcher(snapshot, grants, hooks);
    const sab = new SharedArrayBuffer(SAB_BYTES);
    const i32 = new Int32Array(sab); const u8 = new Uint8Array(sab);
    const worker = new Worker(URL.createObjectURL(
      new Blob([workerSource()], { type: "text/javascript" })));
    running = true;
    try {
      const done = new Promise((resolve, reject) => {
        const timer = setTimeout(() => {
          worker.terminate();
          reject(err("plugin_timeout"));
        }, LIMITS.timeoutMs);
        worker.onmessage = (e) => {
          clearTimeout(timer); resolve(e.data);
        };
        worker.onerror = (e) => {
          clearTimeout(timer);
          reject(err("plugin_script_error",
            String(e.message || e)));
        };
      });
      // 主线程请求泵：waitAsync 可用则用，否则轮询。
      let pumping = true;
      const pump = async () => {
        while (pumping) {
          if (Atomics.load(i32, 0) !== 1) {
            await new Promise((r) => setTimeout(r, 2));
            continue;
          }
          const len = Atomics.load(i32, 1);
          const req = JSON.parse(dec.decode(u8.slice(8, 8 + len)));
          let resp;
          try {
            let value;
            if (req.kind === "call")
              value = await dispatcher.call(
                pkg.manifest, req.tool, req.args);
            else if (req.kind === "confirm")
              value = await hooks.confirm(
                pkg.manifest, req.title, req.message);
            else if (req.kind === "log") {
              hooks.log(pkg.manifest, req.message);
              value = null;
            }
            resp = { value: value === undefined ? null : value };
          } catch (ex) {
            resp = { __error: { code: ex.code || "internal",
              message: String(ex.message || ex) } };
          }
          const bytes = enc.encode(JSON.stringify(resp));
          u8.set(bytes, 8);
          Atomics.store(i32, 1, bytes.length);
          Atomics.store(i32, 0, 2);
          Atomics.notify(i32, 0);
        }
      };
      const pumpDone = pump();
      worker.postMessage({ sab, body: pkg.body,
        manifest: pkg.manifest, grants,
        effectiveTools: effectiveTools(pkg.manifest, grants) });
      const out = await done;
      pumping = false;
      await pumpDone.catch(() => {});
      if (!out.ok) throw err(out.code, out.message);
      if (enc.encode(JSON.stringify(out.result)).length
          > LIMITS.resultBytes)
        throw err("plugin_result_too_large");
      return { result: out.result, ops: dispatcher.ops,
        memos: dispatcher.memos };
    } finally {
      running = false;
      worker.terminate();
    }
  }

  global.MomentPluginHost = { REGISTRY, LIMITS, parsePackage,
    verifyPackage, declarationCheck, effectiveTools,
    makeDispatcher, runPlugin, sha256Hex, docHashOf,
    toolLayer };
})(typeof window !== "undefined" ? window : globalThis);
