// 触发启用段 Web 面（宿主 API 三期，规格真源
// bridge/contract/PHASE3.md §4/§6）：宿主调度
// schedule（dailyAt/everyMinutes）+ event
// （notes.changed），shortcut 本端永不触发如实
// 标注。Web 形态：只在打开时补跑到期槽位
// （多槽合并为一次、账面明示 catchUp），不冒
// 充后台；面板打开期间 60s tick 续跑。
//
// 授权：声明不构成授权，逐插件勾选默认关
// （store.grants），确认策略认用户覆盖值优先
// 于声明值。运行账本地落盘（localStorage，
// 上限 200 条）用户可见、不上传；停用/卸载/
// 声明变更清该插件触发账与待跑（clearPlugin
// 由面板钩子调用）。
//
// 预授权动作类判定单源 classifyAction：后台
// preauthorized 运行只许查看层、非破坏写、
// moment.data/config 只读、端侧 AI（AI 面未
// 启用，本判定先行登记）；删除族、维护层、
// 界面操控、net/share/confirm、云端 AI 恒拒
// trigger_not_preauthorized，不静默降级。
// iOS 同式实现 MomentBridgePluginTriggers.swift，
// conformance 双端同向量对账。
(function (global) {
  "use strict";
  // 分段开关：schedule/event 本批翻开；
  // shortcut 仅 iOS 快捷指令面，Web 恒关。
  const SEGMENTS = Object.freeze({
    schedule: true, event: true, shortcut: false });
  const LIMITS = Object.freeze({
    ledgerMax: 200, pendingMax: 64,
    deferExpireMs: 24 * 3600 * 1000,
    eventCoalesceMs: 5000,
    eventMinIntervalMs: 60000,
    tickMs: 60000 });
  const ERRORS = Object.freeze([
    "trigger_not_preauthorized",
    "trigger_shortcut_unavailable",
    "trigger_not_granted",
    "trigger_pending_expired"]);
  const POLICIES = Object.freeze(
    ["skip", "defer", "preauthorized"]);
  const LS_KEY = "moment_web_plugin_triggers_v1";

  // ── 预授权动作类判定单源 ──
  // 允许集为显式名单（新工具默认拒，不靠层推
  // 断放行）：查看层只读 + 非破坏写（新建/插
  // 入/更新/改块型/恢复已删/保存）+ batch 非
  // 破坏子 op 全集。diag/export/events/queue
  // 读面含隐私或外发面，不入预授权。
  const PREAUTH_TOOLS = new Set([
    "bridge_status", "app_state",
    "notes_list", "notes_search", "notes_get",
    "settings_get", "editor_get_state",
    "notes_create", "editor_insert_block",
    "editor_update_block", "editor_set_block_type",
    "notes_restore_deleted", "editor_save_now"]);
  const PREAUTH_BATCH_OPS = new Set([
    "notes_create", "editor_insert_block",
    "editor_update_block", "editor_set_block_type",
    "notes_restore_deleted"]);
  function classifyAction(action) {
    const a = action || {};
    const deny = (category) =>
      ({ allowed: false, category });
    const allow = (category) =>
      ({ allowed: true, category });
    switch (a.kind) {
      case "call": {
        if (a.tool === "notes_batch") {
          const ops = (a.args && a.args.ops) || [];
          return ops.length > 0 && ops.every((o) =>
            o && PREAUTH_BATCH_OPS.has(o.tool))
            ? allow("write") : deny("destructive");
        }
        if (PREAUTH_TOOLS.has(a.tool))
          return allow(a.tool.startsWith("notes_")
            && a.tool !== "notes_list"
            && a.tool !== "notes_search"
            && a.tool !== "notes_get"
            || a.tool.startsWith("editor_")
            && a.tool !== "editor_get_state"
            ? "write" : "read");
        return deny("destructive-or-maintenance");
      }
      case "data": return allow("data");
      case "config": return allow("read");
      case "log": return allow("read");
      case "notify": return allow("notify");
      case "ai":
        return a.mode === "on-device"
          ? allow("ai-on-device") : deny("ai-cloud");
      case "ui": return deny("ui-drive");
      case "net": return deny("net");
      case "share": return deny("share");
      case "confirm": return deny("confirm");
      case "attachments": return deny("attachments");
      default: return deny("unknown");
    }
  }
  const preauthorizedAllowed = (action) =>
    classifyAction(action).allowed;

  // ── 槽位与 runId（幂等单源）──
  // dailyAt 认本地时今日槽，未到认昨日槽；
  // everyMinutes 认纪元对齐槽。runId 由
  // pluginId+triggerId+槽位起点定，同槽重试
  // 同值；事件认事件序号。
  function slotFor(trigger, nowMs) {
    if (!trigger || trigger.kind !== "schedule")
      return null;
    if (trigger.dailyAt) {
      const [h, m] = trigger.dailyAt
        .split(":").map(Number);
      const d = new Date(nowMs);
      d.setHours(h, m, 0, 0);
      if (d.getTime() > nowMs)
        d.setDate(d.getDate() - 1);
      return d.getTime();
    }
    const step = (trigger.everyMinutes || 0) * 60000;
    if (!step) return null;
    return Math.floor(nowMs / step) * step;
  }
  function runIdFor(pluginId, triggerId, slotMs) {
    return "trg:" + pluginId + ":" + triggerId
      + ":" + slotMs;
  }
  function eventRunIdFor(pluginId, triggerId, seq) {
    return "trg:" + pluginId + ":" + triggerId
      + ":e" + seq;
  }

  // ── 本地账存储 ──
  // storage 可注入（conformance 内存账）；缺省
  // localStorage，无存储回落内存（不冒充落盘，
  // capability.form 明示）。
  function memoryStorage() {
    const m = new Map();
    return {
      getItem: (k) => m.has(k) ? m.get(k) : null,
      setItem: (k, v) => m.set(k, String(v)),
      removeItem: (k) => m.delete(k),
      persistent: false };
  }
  function defaultStorage() {
    try {
      const s = global.localStorage;
      if (s) { s.getItem(LS_KEY); 
        return { getItem: (k) => s.getItem(k),
          setItem: (k, v) => s.setItem(k, v),
          removeItem: (k) => s.removeItem(k),
          persistent: true }; }
    } catch (_) { /* 无存储回落内存 */ }
    return memoryStorage();
  }
  function emptyBook() {
    return { v: 1, grants: {}, ledger: [],
      pending: [], seen: {}, lastRun: {},
      eventSeq: 0 };
  }
  function createStore(storage) {
    const store = storage || defaultStorage();
    let book = emptyBook();
    try {
      const raw = store.getItem(LS_KEY);
      const parsed = raw ? JSON.parse(raw) : null;
      if (parsed && parsed.v === 1) book = {
        ...emptyBook(), ...parsed };
    } catch (_) { book = emptyBook(); }
    // 崩溃收口：running 残留结果未知，不自动
    // 重跑（同队列 outcome_unknown 口径）。
    let dirty = false;
    for (const e of book.ledger)
      if (e.status === "running") {
        e.status = "failed";
        e.reason = "outcome_unknown";
        dirty = true;
      }
    const save = () => {
      while (book.ledger.length > LIMITS.ledgerMax)
        book.ledger.shift();
      try { store.setItem(LS_KEY,
        JSON.stringify(book)); } catch (_) {}
    };
    if (dirty) save();
    return {
      persistent: store.persistent !== false,
      book: () => book,
      save,
      grantOf(pluginId) {
        const g = book.grants[pluginId];
        return { granted: !!(g && g.granted),
          policies: (g && g.policies) || {} };
      },
      // 勾选授权：开启时以当前槽位为基线，
      // 不 retroactive 补跑授权前到期槽位。
      setGrant(pluginId, granted, triggers, nowMs) {
        const g = book.grants[pluginId]
          || { granted: false, policies: {} };
        g.granted = !!granted;
        book.grants[pluginId] = g;
        if (granted && Array.isArray(triggers))
          for (const t of triggers) {
            const slot = slotFor(t, nowMs);
            if (slot !== null)
              book.seen[pluginId + ":" + t.id] = slot;
          }
        if (!granted) {
          book.pending = book.pending.filter(
            (p) => p.pluginId !== pluginId);
        }
        save();
        return this.grantOf(pluginId);
      },
      setPolicy(pluginId, triggerId, policy) {
        if (!POLICIES.includes(policy))
          throw Object.assign(
            new Error("unknown confirmPolicy"),
            { code: "invalid_params" });
        const g = book.grants[pluginId]
          || { granted: false, policies: {} };
        g.policies = g.policies || {};
        g.policies[triggerId] = policy;
        book.grants[pluginId] = g;
        save();
      },
      policyOf(pluginId, trigger) {
        const g = book.grants[pluginId];
        const user = g && g.policies
          && g.policies[trigger.id];
        return POLICIES.includes(user)
          ? user : (trigger.confirmPolicy || "defer");
      },
      // 停用/卸载/声明变更：清授权、待跑与
      // 槽位基线；运行账保留供用户可见追溯，
      // 卸载由 clearAll 连账清。
      clearPlugin(pluginId, opts) {
        delete book.grants[pluginId];
        book.pending = book.pending.filter(
          (p) => p.pluginId !== pluginId);
        for (const k of Object.keys(book.seen))
          if (k.startsWith(pluginId + ":"))
            delete book.seen[k];
        for (const k of Object.keys(book.lastRun))
          if (k.startsWith(pluginId + ":"))
            delete book.lastRun[k];
        if (opts && opts.ledger)
          book.ledger = book.ledger.filter(
            (e) => e.pluginId !== pluginId);
        save();
      },
      ledger(pluginId) {
        return book.ledger
          .filter((e) => !pluginId
            || e.pluginId === pluginId)
          .map((e) => ({ ...e }));
      },
      pending(pluginId) {
        return book.pending
          .filter((p) => !pluginId
            || p.pluginId === pluginId)
          .map((p) => ({ ...p }));
      },
    };
  }

  // ── 调度器 ──
  // listPlugins 回 [{manifest, enabled}] 现值；
  // run 执行一次插件（宿主单并发闸在 run 内，
  // busy 回 plugin_busy 记账不重试同槽）。
  function createScheduler(opts) {
    const store = opts.store || createStore();
    const now = opts.now || (() => Date.now());
    const foreground = opts.foreground
      || (() => true);
    const diag = opts.onDiag || (() => {});
    const book = () => store.book();
    // 事件合并窗：key=plugin:trigger，
    // {firstAt, memoId, changeKind, count}
    const eventQueue = new Map();
    let ticking = false;

    function record(entry) {
      const b = book();
      const at = b.ledger.findIndex(
        (e) => e.runId === entry.runId);
      if (at >= 0) b.ledger[at] = {
        ...b.ledger[at], ...entry };
      else b.ledger.push(entry);
      store.save();
      diag("trigger " + entry.status
        + " plugin=" + entry.pluginId
        + " trigger=" + entry.triggerId
        + " run=" + entry.runId
        + (entry.reason
          ? " reason=" + entry.reason : "")
        + " src=plugin:" + entry.pluginId);
      return entry;
    }
    function baseEntry(plugin, trigger, runId,
        slot, policy, extra) {
      return { runId, pluginId: plugin.manifest.id,
        triggerId: trigger.id, kind: trigger.kind,
        slot: slot ?? null, policy,
        status: "pending", reason: "",
        at: now(), finishedAt: null,
        catchUp: !!(extra && extra.catchUp),
        ...(extra && extra.event
          ? { event: extra.event } : {}) };
    }
    async function execute(plugin, trigger, entry,
        preauthorized) {
      const b = book();
      b.lastRun[plugin.manifest.id + ":"
        + trigger.id] = now();
      record({ ...entry, status: "running" });
      const invocation = {
        kind: trigger.kind === "shortcut"
          ? "shortcut" : "trigger",
        runId: entry.runId,
        triggerId: trigger.id,
        ...(trigger.commandId
          ? { commandId: trigger.commandId } : {}),
        ...(entry.event
          ? { event: entry.event } : {}) };
      try {
        await opts.run({ manifest: plugin.manifest,
          trigger, invocation, preauthorized });
        record({ ...entry, status: "ran",
          finishedAt: now() });
        return { ok: true, runId: entry.runId };
      } catch (e) {
        const code = (e && e.code) || "failed";
        record({ ...entry, status: "failed",
          reason: code, finishedAt: now() });
        return { ok: false, runId: entry.runId,
          code };
      }
    }
    // 策略执行单点：skip 后台跳过/前台直跑；
    // defer 入待跑（点按才跑，24h 过期）；
    // preauthorized 直跑且动作类受限。
    async function dispatch(plugin, trigger,
        entry) {
      const policy = entry.policy;
      if (policy === "skip" && !foreground()) {
        record({ ...entry, status: "skipped",
          reason: "background_skip",
          finishedAt: now() });
        return { ok: false, skipped: true,
          runId: entry.runId };
      }
      if (policy === "defer") {
        const b = book();
        if (b.pending.some(
            (p) => p.runId === entry.runId))
          return { ok: false, duplicate: true,
            runId: entry.runId };
        if (b.pending.length >= LIMITS.pendingMax) {
          record({ ...entry, status: "skipped",
            reason: "pending_full",
            finishedAt: now() });
          return { ok: false, skipped: true,
            runId: entry.runId };
        }
        b.pending.push({ ...entry,
          expiresAt: now() + LIMITS.deferExpireMs });
        record({ ...entry, status: "deferred" });
        return { ok: false, deferred: true,
          runId: entry.runId };
      }
      // 预授权运行无用户手势：前后台同受动作
      // 类限制（前台在场不等于逐次确认）。
      return execute(plugin, trigger, entry,
        policy === "preauthorized");
    }
    function expirePending() {
      const b = book();
      const t = now();
      const kept = [];
      for (const p of b.pending) {
        if (p.expiresAt <= t)
          record({ ...p, status: "expired",
            reason: "defer_expired",
            finishedAt: t });
        else kept.push(p);
      }
      if (kept.length !== b.pending.length) {
        b.pending = kept;
        store.save();
      }
    }
    function plugins() {
      return (opts.listPlugins() || [])
        .filter((p) => p && p.manifest
          && Array.isArray(p.manifest.triggers)
          && p.manifest.triggers.length);
    }
    // 到期槽位扫描：每触发只认最新槽位（多槽
    // 合并补跑一次）；首见只建基线不跑。
    async function tick() {
      if (ticking) return { busy: true };
      ticking = true;
      const results = [];
      try {
        expirePending();
        const t = now();
        for (const plugin of plugins()) {
          const pid = plugin.manifest.id;
          for (const trigger
              of plugin.manifest.triggers) {
            if (trigger.kind !== "schedule"
                || !SEGMENTS.schedule) continue;
            const slot = slotFor(trigger, t);
            if (slot === null) continue;
            const key = pid + ":" + trigger.id;
            const b = book();
            const seen = b.seen[key];
            if (seen === undefined) {
              b.seen[key] = slot;
              store.save();
              continue;
            }
            if (seen >= slot) continue;
            b.seen[key] = slot;
            store.save();
            const policy = store.policyOf(
              pid, trigger);
            const entry = baseEntry(plugin, trigger,
              runIdFor(pid, trigger.id, slot),
              slot, policy,
              { catchUp: t - slot > LIMITS.tickMs });
            if (b.ledger.some(
                (e) => e.runId === entry.runId
                  && e.status !== "pending"))
              continue;
            if (!plugin.enabled) {
              record({ ...entry, status: "skipped",
                reason: "plugin_disabled",
                finishedAt: t });
              continue;
            }
            if (!store.grantOf(pid).granted) {
              record({ ...entry, status: "skipped",
                reason: "trigger_not_granted",
                finishedAt: t });
              continue;
            }
            results.push(await dispatch(
              plugin, trigger, entry));
          }
        }
        results.push(...await flushEvents());
        return { results };
      } finally { ticking = false; }
    }
    // 事件入队：自激环抑制（本插件自身写入不
    // 触发本插件）、5s 窗合并、至多 1 件待跑。
    function onNotesChanged(event) {
      const e = event || {};
      for (const plugin of plugins()) {
        const pid = plugin.manifest.id;
        if (e.sourcePluginId
            && e.sourcePluginId === pid) continue;
        for (const trigger
            of plugin.manifest.triggers) {
          if (trigger.kind !== "event"
              || trigger.topic !== "notes.changed"
              || !SEGMENTS.event) continue;
          const key = pid + ":" + trigger.id;
          const cur = eventQueue.get(key);
          if (cur) {
            cur.count++;
            cur.memoId = e.memoId || cur.memoId;
            cur.changeKind = e.changeKind
              || cur.changeKind;
          } else {
            eventQueue.set(key, {
              plugin, trigger, firstAt: now(),
              memoId: e.memoId || "",
              changeKind: e.changeKind || "updated",
              count: 1 });
          }
        }
      }
    }
    async function flushEvents(force) {
      const results = [];
      const t = now();
      for (const [key, item]
          of [...eventQueue.entries()]) {
        if (!force
            && t - item.firstAt
              < LIMITS.eventCoalesceMs) continue;
        eventQueue.delete(key);
        const { plugin, trigger } = item;
        const pid = plugin.manifest.id;
        const b = book();
        const seq = ++b.eventSeq;
        store.save();
        const policy = store.policyOf(pid, trigger);
        const entry = baseEntry(plugin, trigger,
          eventRunIdFor(pid, trigger.id, seq),
          null, policy, { event: {
            topic: "notes.changed",
            memoId: item.memoId,
            changeKind: item.changeKind } });
        const last = b.lastRun[key] || 0;
        if (t - last < LIMITS.eventMinIntervalMs) {
          record({ ...entry, status: "coalesced",
            reason: "event_min_interval",
            finishedAt: t });
          continue;
        }
        if (!plugin.enabled) {
          record({ ...entry, status: "skipped",
            reason: "plugin_disabled",
            finishedAt: t });
          continue;
        }
        if (!store.grantOf(pid).granted) {
          record({ ...entry, status: "skipped",
            reason: "trigger_not_granted",
            finishedAt: t });
          continue;
        }
        results.push(await dispatch(
          plugin, trigger, entry));
      }
      return results;
    }
    // defer 待跑点按执行：用户手势，前台全动
    // 作类（破坏性两段确认照常，不豁免）。
    async function runPending(runId) {
      expirePending();
      const b = book();
      const at = b.pending.findIndex(
        (p) => p.runId === runId);
      if (at < 0)
        return { ok: false,
          code: "trigger_pending_expired" };
      const [pending] = b.pending.splice(at, 1);
      store.save();
      const plugin = plugins().find(
        (p) => p.manifest.id === pending.pluginId);
      const trigger = plugin && plugin.manifest
        .triggers.find(
          (t) => t.id === pending.triggerId);
      if (!plugin || !trigger || !plugin.enabled
          || !store.grantOf(pending.pluginId)
            .granted) {
        record({ ...pending, status: "skipped",
          reason: !plugin ? "plugin_not_installed"
            : !plugin.enabled
              ? "plugin_disabled"
              : "trigger_not_granted",
          finishedAt: now() });
        return { ok: false,
          code: "trigger_not_granted" };
      }
      return execute(plugin, trigger, pending,
        false);
    }
    function dismissPending(runId) {
      const b = book();
      const at = b.pending.findIndex(
        (p) => p.runId === runId);
      if (at < 0) return false;
      const [pending] = b.pending.splice(at, 1);
      record({ ...pending, status: "skipped",
        reason: "dismissed_by_user",
        finishedAt: now() });
      return true;
    }
    return { store, tick, onNotesChanged,
      flushEvents, runPending, dismissPending,
      expirePending,
      pending: (pid) => store.pending(pid),
      ledger: (pid) => store.ledger(pid) };
  }

  // capabilities 形态明细（PHASE3 §6）：翻
  // true 须同批带本端形态，不以声明/授权冒充。
  function capability(manifest, store) {
    const declared = (manifest
      && manifest.triggers) || [];
    return {
      featuresTriggers: SEGMENTS.schedule
        && SEGMENTS.event,
      triggers: {
        form: "catch-up-on-open",
        schedule: SEGMENTS.schedule,
        event: SEGMENTS.event,
        shortcut: SEGMENTS.shortcut,
        declared: declared.map((t) => t.id),
        granted: store && manifest
          ? store.grantOf(manifest.id).granted
          : false,
        ledgerPersistent: store
          ? store.persistent : false,
        policies: [...POLICIES],
        deferExpireMs: LIMITS.deferExpireMs,
      } };
  }

  global.MomentPluginTriggers = {
    SEGMENTS, LIMITS, ERRORS, POLICIES, LS_KEY,
    PREAUTH_TOOLS: [...PREAUTH_TOOLS].sort(),
    PREAUTH_BATCH_OPS:
      [...PREAUTH_BATCH_OPS].sort(),
    classifyAction, preauthorizedAllowed,
    slotFor, runIdFor, eventRunIdFor,
    memoryStorage, createStore, createScheduler,
    capability };
})(typeof window !== "undefined"
  ? window : globalThis);
