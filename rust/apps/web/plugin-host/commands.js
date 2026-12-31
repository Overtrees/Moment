// moment 命令位 Web 同形面（宿主 API 三期
// 启用段，规格 bridge/contract/PHASE3.md
// §3/§6）：宿主渲染声明命令、点击运行对应
// commandId、授权默认关逐插件勾选。四位
// 全开：slash（编辑中检索 title+keywords）、
// toolbar（编辑工具栏胶囊）、noteMenu
// （笔记菜单行）、home（首页页眉胶囊），
// capabilities.commands.placements 如实
// 回四位。判定单源在本文件：可见集 = 声
// 明 ∩ 逐插件授权 ∩ 插件启用 ∩ 本端可达
// 位，锁定篇 slash/noteMenu 恒空、
// toolbar/home 照常不带选区；
// features.commands 认同一交集（声明在位
// 不构成授权，授权默认关）。插件禁自绘
// HTML：行面由宿主（斜杠面板/工具栏胶囊/
// 笔记菜单行/首页胶囊）原生渲染，本文件
// 只供数据与
// 判定。点击面安全标记
// moment.safety.commands，界面操控不可
// 代点（host.js SAFETY_SURFACES 登记）。
(function (global) {
  "use strict";
  // 本端可达位（启用段逐面开，扩面时同批
  // 改双端 + capabilities 形态明细）。
  const REACHABLE = Object.freeze(
    ["slash", "toolbar", "noteMenu", "home"]);
  const SAFETY_SURFACE = "moment.safety.commands";
  const SELECTION_MAX_BYTES = 8192;
  const LS_GRANTS = "moment_web_command_grants_v1";
  const enc = new TextEncoder();
  const dec = new TextDecoder();
  function err(code, message) {
    const e = new Error(message || code);
    e.code = code;
    return e;
  }
  // 声明命令规范化读：manifest 已在安装链
  // 经 host.validatePhase3 全核，此处只做
  // 形状守卫（绕安装构造的坏声明不呈现、
  // 不冒充已声明），不重演值域校验。
  function declaredCommands(manifest) {
    const raw = manifest && manifest.contributes
      && manifest.contributes.commands;
    if (!Array.isArray(raw)) return [];
    const out = [];
    const seen = new Set();
    for (const c of raw) {
      if (!c || typeof c !== "object"
          || typeof c.id !== "string" || !c.id
          || seen.has(c.id)
          || typeof c.title !== "string" || !c.title
          || !Array.isArray(c.placements)) continue;
      seen.add(c.id);
      out.push({ id: c.id, title: c.title,
        placements: c.placements.filter(
          (p) => typeof p === "string"),
        icon: typeof c.icon === "string"
          ? c.icon : "",
        keywords: Array.isArray(c.keywords)
          ? c.keywords.filter(
              (k) => typeof k === "string")
          : [] });
    }
    return out;
  }
  // ── 逐插件授权存储（本机账，默认全关）──
  // 形 {<pluginId>:{commands:bool}} 与 iOS
  // bridgePluginCommandGrantsV1 同形；详情页
  // 勾选经 saveGrant 写、卸载 clearGrant
  // 随删、更新改声明清授权不沿用（面板
  // installChain 判），无远程开启面。
  function grantBook(storage) {
    try {
      const raw = (storage || global.localStorage)
        .getItem(LS_GRANTS);
      const book = raw ? JSON.parse(raw) : null;
      return book && typeof book === "object"
        && !Array.isArray(book) ? book : {};
    } catch (_) { return {}; }
  }
  function loadGrant(pluginId, storage) {
    const rec = grantBook(storage)[pluginId];
    return { commands: !!(rec
      && rec.commands === true) };
  }
  function saveGrant(pluginId, grant, storage) {
    const book = grantBook(storage);
    book[pluginId] = { commands: !!(grant
      && grant.commands === true) };
    try {
      (storage || global.localStorage)
        .setItem(LS_GRANTS, JSON.stringify(book));
    } catch (_) {}
    return loadGrant(pluginId, storage);
  }
  function clearGrant(pluginId, storage) {
    const book = grantBook(storage);
    if (!(pluginId in book)) return;
    delete book[pluginId];
    try {
      (storage || global.localStorage)
        .setItem(LS_GRANTS, JSON.stringify(book));
    } catch (_) {}
  }
  // 斜杠检索：title+keywords 小写包含，空
  // 查询全显（与内置斜杠过滤同口径的包含
  // 判，不做拼音/前缀排序冒充）。
  function matchesQuery(command, query) {
    const q = String(query || "").trim()
      .toLowerCase();
    if (!q) return true;
    if (command.title.toLowerCase().includes(q))
      return true;
    return command.keywords.some((k) =>
      k.toLowerCase().includes(q));
  }
  // 可见集单点：plugins 为已安装账
  // {id:{manifest,enabled}}（面板 LS_PLUGINS
  // 同形）；opts.grants 可注入授权表
  // {id:{commands}}（conformance/面板现读），
  // 缺省现读本机账。锁定篇 slash/noteMenu
  // 恒空（不泄标题与选区，phase3-host 契约
  // 参照同口径），toolbar/home 与当前篇无
  // 关照常认授权、运行不带选区（buildInvo-
  // cation 锁定门）；未授权/已停用不呈现。
  function visibleCommands(plugins, opts) {
    opts = opts || {};
    const placement = opts.placement || "slash";
    if (opts.locked === true
        && (placement === "slash"
          || placement === "noteMenu")) return [];
    if (!REACHABLE.includes(placement)) return [];
    const out = [];
    for (const id of Object.keys(plugins || {})
        .sort()) {
      const rec = plugins[id];
      if (!rec || rec.enabled === false
          || !rec.manifest) continue;
      const grant = opts.grants
        ? opts.grants[id] : loadGrant(id);
      if (!grant || grant.commands !== true)
        continue;
      for (const c of declaredCommands(
          rec.manifest)) {
        if (!c.placements.includes(placement))
          continue;
        if (!matchesQuery(c, opts.query)) continue;
        out.push({ pluginId: id,
          pluginName: rec.manifest.name || id,
          commandId: c.id, title: c.title,
          icon: c.icon, keywords: c.keywords,
          placements: c.placements });
      }
    }
    return out;
  }
  // capabilities 形态（双端同形）：features
  // 认声明（本端可达位）∩授权，commands
  // 明细回可达位/声明 id 集/授权现值，
  // 声明与授权不冒充能力。grant 缺省现读
  // 本机账（同 iOS payload 现读），注入值
  // 优先（conformance 负对照）。
  function capability(manifest, grant) {
    const declared = declaredCommands(manifest);
    const granted = grant !== undefined
      ? !!(grant && (grant === true
          || grant.commands === true))
      : loadGrant(manifest && manifest.id)
          .commands;
    const reachableDeclared = declared.some((c) =>
      c.placements.some((p) =>
        REACHABLE.includes(p)));
    return {
      featuresCommands: granted
        && reachableDeclared,
      commands: {
        placements: [...REACHABLE],
        declared: declared.map((c) => c.id),
        granted,
      },
    };
  }
  // 运行门（点击后、执行前复核，不认渲染
  // 时快照）：未声明/位不可达回
  // command_not_declared，未授权/已停用回
  // command_not_granted，不静默降级为手动
  // 运行。双端同码（PHASE3.md §3 登记）。
  function assertCommandRun(manifest, commandId,
      placement, grant, enabled) {
    const cmd = declaredCommands(manifest)
      .find((c) => c.id === commandId);
    if (!cmd || !REACHABLE.includes(placement)
        || !cmd.placements.includes(placement))
      throw err("command_not_declared",
        "command not declared for placement "
        + placement + ": " + commandId);
    const granted = grant !== undefined
      ? !!(grant && (grant === true
          || grant.commands === true))
      : loadGrant(manifest && manifest.id)
          .commands;
    if (!granted || enabled === false)
      throw err("command_not_granted",
        "command placement not granted for "
        + "plugin: " + (manifest && manifest.id));
    return cmd;
  }
  // 运行上下文（冻结只读，PHASE3.md §3）：
  // 手动运行 kind:"manual"、命令点击
  // kind:"command"；selectionText 只在用户
  // 手势且篇未锁定时给，超 8192B 按 UTF-8
  // 码点边界截断并明示 selectionTruncated。
  function buildInvocation(opts) {
    opts = opts || {};
    const inv = {
      kind: opts.kind || "manual",
      runId: opts.runId || ("run-"
        + Date.now().toString(36) + "-"
        + Math.random().toString(36)
            .slice(2, 10)),
    };
    if (opts.commandId) inv.commandId
      = opts.commandId;
    if (opts.placement) inv.placement
      = opts.placement;
    if (opts.noteId) inv.noteId = opts.noteId;
    if (opts.blockId) inv.blockId = opts.blockId;
    if (typeof opts.selectionText === "string"
        && opts.selectionText
        && opts.locked !== true) {
      const bytes = enc.encode(opts.selectionText);
      if (bytes.length <= SELECTION_MAX_BYTES) {
        inv.selectionText = opts.selectionText;
      } else {
        let end = SELECTION_MAX_BYTES;
        while (end > 0
            && (bytes[end] & 0xc0) === 0x80) end--;
        inv.selectionText = dec.decode(
          bytes.subarray(0, end));
        inv.selectionTruncated = true;
      }
    }
    return Object.freeze(inv);
  }
  global.MomentPluginCommands = {
    REACHABLE, SAFETY_SURFACE,
    SELECTION_MAX_BYTES, LS_GRANTS,
    declaredCommands, loadGrant, saveGrant,
    clearGrant, matchesQuery, visibleCommands,
    capability, assertCommandRun,
    buildInvocation,
  };
})(typeof window !== "undefined" ? window
  : globalThis);
