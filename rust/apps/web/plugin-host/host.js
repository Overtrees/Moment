// Moment Web 插件宿主首波（feat/web-plugin-host，
// 2026-12-26 用户裁定开）：按 bridge/contract/
// WEB-HOST.md 同构规格——Worker 沙箱、moment.call
// 同步语义（SharedArrayBuffer + Atomics.wait，
// 需跨源隔离）、manifest Ed25519 验签、声明∩授权
// 权限交集、商店/已安装最小面。
// 工具注册表与 iOS/relay 四方对账（conformance
// 脚本实读本文件 REGISTRY 段）；首波实现十件
// （官方十二件声明全集），其余声明工具运行时回
// tool_unavailable_on_web，不假成功。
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
    implemented: ["notes_list","notes_get","export_note","app_state","bridge_status","rescue_status","diag_stream_snapshot","notes_create","editor_insert_block","notes_soft_delete"],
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
        const m = byId(args.id);
        if (!m) throw err("note_not_found");
        const format = args.format || "md";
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
          implementedTools: [...IMPLEMENTED].sort() };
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
        return { targetId: id, docHash: await docHashOf(memo) };
      },
      async editor_insert_block(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        const b = args.block || {};
        m.doc = m.doc || [];
        m.doc.push({ id: m.id + "-b" + m.doc.length + "-"
            + Date.now().toString(36),
          type: b.type || "paragraph",
          children: b.text !== undefined
            ? [{ text: b.text }] : (b.children || []) });
        m.updatedAt = new Date().toISOString();
        ops.push({ op: "insert_block", id: m.id });
        return { targetId: m.id, docHash: await docHashOf(m) };
      },
      async notes_soft_delete(args) {
        const m = byId(args.memoId || args.id);
        if (!m) throw err("note_not_found");
        await checkHash(m, args);
        if (idemOnce(args)) return { deduped: true };
        m.deletedAt = Date.now();
        ops.push({ op: "soft_delete", id: m.id });
        return { targetId: m.id };
      },
    };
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
        const out = await handlers[tool](args || {});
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
            maxCalls:${LIMITS.maxCalls}};},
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
