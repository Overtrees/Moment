// Moment 扩展作者工具链 CLI（三期 §7）：
//   node plugin-cli.mjs init <目录> [--id a.b.c]
//     [--name 展示名] [--author 作者]
//     脚手架：manifest 三面声明示例 + 脚本
//     模板（命令位/触发/AI，能力探针先行）。
//   node plugin-cli.mjs simulate <插件.mplugin>
//     [--kind manual|command|trigger|shortcut]
//     [--command id] [--placement slash|toolbar|
//       noteMenu|home] [--trigger id]
//     [--slot <ISO|ms>] [--seq n] [--query 文]
//     [--selection 文] [--locked]
//     [--foreground|--background]
//     [--policy skip|defer|preauthorized]
//     [--ai on-device,byok] [--record 文件]
//     [--replay 文件] [--now <ISO|ms>]
//     确定性假宿主（phase3-host.mjs）：固定
//     夹具与时钟、命令位呈现判定、触发确认
//     策略与预授权动作类、invocation 注入、
//     调用录制回放。开关在模拟中显式开启，
//     不冒充真机宿主已启用。
//   node plugin-cli.mjs publish <插件.mplugin>
//     [--url https://…/x.mplugin]
//     [--description 一句话] [--index index.json]
//     [--prev 旧插件.mplugin] [--write-index]
//     自动生成索引条目 + 权限 diff 呈现；
//     只收已签名包（验签认 sign-plugin 同式），
//     默认只呈现不写索引，--write-index 才落。
// 签名/校验仍走 sign-plugin.mjs
// keygen|sign|verify|validate，声明校验与
// 宿主同式同文案（phase3-host 复用之）。
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync,
  readFileSync, unlinkSync, writeFileSync }
  from "node:fs";
import { basename, dirname, join } from "node:path";
import { buildPages }
  from "./gen-index-pages.mjs";
import { parse, verifySignature,
  validateConfig, validateConfigLayout,
  validateIconPack, validatePhase3,
  validatePreview }
  from "./sign-plugin.mjs";
import { buildInvocation, confirmPolicyDecision,
  createFakeHost, indexEntry, permissionDiff,
  triggerRunId, visibleCommands }
  from "./phase3-host.mjs";

const fail = (msg) => {
  console.error(msg);
  process.exit(2);
};
function opts(argv) {
  const out = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a.startsWith("--")) {
      const k = a.slice(2);
      if (["locked", "foreground", "background",
          "write-index"].includes(k))
        out[k] = true;
      else out[k] = argv[++i];
    } else out._.push(a);
  }
  return out;
}
const parseTime = (v, dflt) => {
  if (v === undefined) return dflt;
  const n = /^\d+$/.test(v) ? Number(v)
    : Date.parse(v);
  if (Number.isNaN(n)) fail("时间形态无效: " + v);
  return n;
};

// ---------- init ----------
function scaffold(id, name, author) {
  const manifest = {
    id, name, version: "0.1.0", apiVersion: "1.0",
    tools: ["notes_list", "notes_create"],
    author, publicKey: "", signature: "",
    icon: { symbol: "sparkles", tint: "create" },
    network: ["api.openai.com"],
    config: [
      { key: "mode", type: "select",
        label: "服务模式",
        options: ["自动", "手动"], default: "自动" },
      { key: "endpoint", type: "text",
        label: "服务地址",
        placeholder: "https://api.example.com" },
      { key: "ai_key", type: "secret",
        label: "AI 密钥", required: false },
    ],
    // 配置骨架示例：分组/分段控件/条件显隐/
    // 折叠密钥组只声明结构，视觉认宿主令牌；
    // 无 configLayout 时宿主退化单组字段序。
    configLayout: { version: 1, sections: [
      { id: "general", title: "通用", rows: [
        { row: "field", field: "mode",
          control: "segmented" },
        { row: "field", field: "endpoint",
          visibleWhen: { field: "mode",
            equals: "手动" } },
        { row: "note",
          text: "手动模式下才需要填写服务地址。" },
      ] },
      { id: "keys", title: "密钥",
        collapsed: true, rows: [
          { row: "field", field: "ai_key",
            control: "secretBox" },
        ] },
    ] },
    contributes: { commands: [
      { id: "summarize", title: "总结本篇",
        placements: ["slash", "noteMenu"],
        icon: "text.bubble",
        keywords: ["摘要", "总结"] },
      { id: "daily", title: "今日回顾",
        placements: ["home", "toolbar"] },
    ] },
    triggers: [
      { id: "morning", kind: "schedule",
        dailyAt: "08:30", commandId: "daily",
        confirmPolicy: "defer" },
      { id: "on-change", kind: "event",
        topic: "notes.changed",
        confirmPolicy: "preauthorized" },
      { id: "quick", kind: "shortcut",
        commandId: "summarize" },
    ],
    ai: { modes: ["on-device", "byok"],
      credentialSlot: "ai_key",
      host: "api.openai.com", model: "gpt-x" },
  };
  // 脚手架先过工具严格面校验，坏模板不落盘。
  validateConfig(manifest.config);
  validateConfigLayout(manifest);
  validatePhase3(manifest);
  const body = `
// ${name}：三期三面示例（命令位/触发/AI）。
// 类型声明见 bridge/plugins/moment.d.ts；
// 开关默认关，先探 capabilities 再用新面，
// 旧宿主/未授权时回落手动入口不报错。
(function () {
  var caps = moment.capabilities();
  var inv = moment.invocation || { kind: "manual" };
  var page = moment.call("notes_list",
    { limit: 20 });
  var titles = (page.items || [])
    .filter(function (n) { return !n.locked; })
    .map(function (n) { return n.title; });
  // 命令位/快捷指令带选区时优先总结选区；
  // 后台触发永不带选区，只认标题清单。
  var source = inv.selectionText
    || titles.join("\\n");
  if (caps.features.ai && moment.ai) {
    try {
      var out = moment.ai.generate({
        prompt: "用一句话总结：\\n" + source,
        maxOutputTokens: 256 });
      return { kind: inv.kind,
        commandId: inv.commandId || null,
        summary: out.text, mode: out.mode };
    } catch (e) {
      // ai_not_granted 等回码如实回落，
      // 不静默改走云端、不假成功。
      return { kind: inv.kind,
        aiError: e.code || "ai_failed",
        titles: titles };
    }
  }
  return { kind: inv.kind,
    commandId: inv.commandId || null,
    titles: titles };
})()
`;
  return "/* moment-plugin\n"
    + JSON.stringify(manifest) + "\n*/" + body;
}
function cmdInit(o) {
  const dir = o._[0] || fail("usage: init <目录>");
  const id = o.id || "com.example.my-plugin";
  if (!/^[a-z0-9]+(\.[a-z0-9-]+)+$/.test(id))
    fail("id 须反向域名式: " + id);
  const name = o.name || "我的扩展";
  const author = o.author || "佚名";
  const file = join(dir,
    id.split(".").pop() + ".mplugin");
  if (existsSync(file))
    fail("已存在，不覆盖: " + file);
  mkdirSync(dir, { recursive: true });
  writeFileSync(file, scaffold(id, name, author));
  console.log("created " + file);
  console.log("下一步：");
  console.log("  node sign-plugin.mjs validate "
    + file);
  console.log("  node plugin-cli.mjs simulate "
    + file + " --kind command"
    + " --command summarize --placement slash"
    + " --ai on-device");
  console.log("  node sign-plugin.mjs keygen"
    + "  # 私钥自持，不进仓库");
  console.log("  MOMENT_PLUGIN_PRIVATE_KEY=…"
    + " node sign-plugin.mjs sign " + file);
  console.log("  node plugin-cli.mjs publish "
    + file + " --description \"一句话说明\"");
}

// ---------- simulate ----------
function cmdSimulate(o) {
  const file = o._[0]
    || fail("usage: simulate <插件.mplugin>");
  const { manifest, body } = parse(
    readFileSync(file, "utf8"));
  validateConfig(manifest.config);
  validateConfigLayout(manifest);
  validateIconPack(manifest);
  validatePreview(manifest);
  const p3 = validatePhase3(manifest);
  const kind = o.kind || "manual";
  const now = parseTime(o.now, 1767225600000);
  const foreground = o.background !== true;
  let invocation;
  let preauthorized = false;
  if (kind === "command") {
    const placement = o.placement || "slash";
    const visible = visibleCommands(manifest, {
      granted: true, enabled: true, placement,
      locked: o.locked === true, query: o.query });
    console.log("visible[" + placement + "]: "
      + (visible.map((c) => c.id).join(",")
        || "(none)"));
    const cmd = visible.find(
      (c) => c.id === o.command)
      || (!o.command && visible[0]);
    if (!cmd) {
      console.log("not presented: "
        + (o.command || "(no command)")
        + (o.locked ? " (locked)" : ""));
      process.exit(3);
    }
    invocation = buildInvocation({
      kind, commandId: cmd.id, placement,
      runId: "sim:" + manifest.id + ":"
        + cmd.id + ":" + now,
      noteId: o.note || "note-1",
      selectionText: o.selection,
      locked: o.locked === true });
  } else if (kind === "trigger"
      || kind === "shortcut") {
    const trigger = p3.triggers.find(
      (t) => t.id === o.trigger)
      || p3.triggers.find((t) => kind === "shortcut"
        ? t.kind === "shortcut"
        : t.kind !== "shortcut")
      || fail("无可用触发声明");
    const slotStartMs = parseTime(o.slot, now);
    const runId = triggerRunId(manifest.id,
      trigger.id, trigger.kind === "event"
        ? { kind: "event",
            seq: Number(o.seq || 1) }
        : { kind: "schedule", slotStartMs });
    const decision = confirmPolicyDecision({
      trigger, userPolicy: o.policy,
      foreground, now, dueAt: slotStartMs,
      userTapped: o.tapped === "true" });
    console.log("trigger " + trigger.id
      + " policy=" + (decision.policy
        || trigger.confirmPolicy)
      + " decision=" + decision.action
      + " (" + decision.reason + ")"
      + " runId=" + runId);
    if (decision.action !== "run") {
      console.log("not run: " + decision.action
        + "（记账口径见 PHASE3.md §4）");
      return;
    }
    preauthorized = !foreground
      && decision.reason === "preauthorized";
    invocation = buildInvocation({
      kind: trigger.kind === "shortcut"
        ? "shortcut" : "trigger",
      triggerId: trigger.id,
      commandId: trigger.commandId || undefined,
      runId,
      selectionText: o.selection,
      locked: o.locked === true,
      event: trigger.kind === "event"
        ? { topic: "notes.changed",
            memoId: o.note || "note-1",
            changeKind: "updated" }
        : undefined });
  } else if (kind === "manual") {
    invocation = buildInvocation({
      kind, runId: "sim:" + manifest.id
        + ":manual:" + now,
      noteId: o.note, selectionText: o.selection,
      locked: o.locked === true });
  } else fail("kind 未知: " + kind);
  console.log("invocation: "
    + JSON.stringify(invocation));
  const aiModes = o.ai
    ? o.ai.split(",").filter(Boolean) : [];
  const replay = o.replay
    ? JSON.parse(readFileSync(o.replay, "utf8"))
    : null;
  const host = createFakeHost({
    manifest, now, invocation, preauthorized,
    replay,
    features: { commands: true, triggers: true,
      ai: aiModes.length > 0 },
    aiGrantedModes: aiModes,
    aiPreference: aiModes,
  });
  let result, error = null;
  try {
    result = new Function("moment",
      "return (" + body.trim() + ");")(host.moment);
  } catch (e) {
    error = e;
  }
  for (const c of host.calls)
    console.log("call " + c.seq + " "
      + c.surface + "/" + c.name + " "
      + JSON.stringify(c.args)
      + (c.error ? " -> ERROR " + c.error
        : " -> " + JSON.stringify(c.result)));
  if (o.record) {
    writeFileSync(o.record,
      JSON.stringify(host.calls, null, 2) + "\n");
    console.log("recorded " + host.calls.length
      + " calls -> " + o.record);
  }
  if (replay)
    console.log("replay consumed "
      + host.replayConsumed() + "/"
      + replay.length + " calls");
  if (error) {
    console.log("result: ERROR "
      + (error.code || "internal") + ": "
      + error.message);
    process.exit(1);
  }
  console.log("result: " + JSON.stringify(result));
}

// ---------- publish ----------
function cmdPublish(o) {
  const file = o._[0]
    || fail("usage: publish <插件.mplugin>");
  const bytes = readFileSync(file);
  const { manifest, body } = parse(
    bytes.toString("utf8"));
  validateConfig(manifest.config);
  validateConfigLayout(manifest);
  validateIconPack(manifest);
  validatePreview(manifest);
  validatePhase3(manifest);
  // minHost 门形态与 apiVersion 同账（新宿主
  // 能力件标门，旧宿主明示不装）；形态坏拒发。
  if (o["min-host"] !== undefined
      && !/^\d+\.\d+$/.test(o["min-host"]))
    fail("--min-host 形态须为 主.次，如 1.4");
  if (!manifest.publicKey || !manifest.signature)
    fail("未签名包不进索引：先 sign-plugin.mjs"
      + " sign（私钥不经 argv）");
  // 单签判定认 sign-plugin 单点：signature
  // 认含 cfgL 全载荷。
  if (!verifySignature(manifest, body))
    fail("signature INVALID，不发布");
  const sha256 = createHash("sha256")
    .update(bytes).digest("hex");
  // 旧条目先读：indexEntry 携带清单认 prev
  // 兜底 minHost/i18n/description，整替不丢。
  let prev = null, index = null, prevEntry = null;
  if (o.prev) {
    prev = parse(readFileSync(o.prev, "utf8"))
      .manifest;
  } else if (o.index && existsSync(o.index)) {
    index = JSON.parse(
      readFileSync(o.index, "utf8"));
    prevEntry = (index.plugins || []).find(
      (p) => p.id === manifest.id) || null;
    prev = prevEntry;
  }
  const entry = indexEntry(manifest, {
    description: o.description || "",
    prev: prevEntry,
    minHost: o["min-host"],
    url: o.url || ("https://raw.githubusercontent"
      + ".com/Overtrees/Moment/main/bridge/"
      + "plugins/examples/" + basename(file)),
    sha256 });
  if (!entry.description)
    console.error("提示：--description 未给，"
      + "条目 description 为空，入册前须补。");
  const diff = permissionDiff(prev, manifest);
  console.log("index entry:");
  console.log(JSON.stringify(entry, null, 2));
  console.log("permission diff vs "
    + (prev ? (prev.version || "prev")
      : "(new plugin)"));
  for (const [label, list] of [["added",
      diff.added], ["removed", diff.removed],
      ["changed", diff.changed]])
    for (const line of list)
      console.log("  " + label + " " + line);
  if (!diff.added.length && !diff.removed.length
      && !diff.changed.length)
    console.log("  (no permission change)");
  else
    console.log("  声明变更须安装/更新确认页"
      + "呈现并重勾授权，旧授权不沿用。");
  if (o["write-index"]) {
    if (!o.index) fail("--write-index 须带"
      + " --index <index.json>");
    index = index || (existsSync(o.index)
      ? JSON.parse(readFileSync(o.index, "utf8"))
      : { version: 1, plugins: [] });
    const at = index.plugins.findIndex(
      (p) => p.id === manifest.id);
    if (at >= 0) index.plugins[at] = entry;
    else index.plugins.push(entry);
    index.updatedAt = new Date()
      .toISOString().replace(/\.\d+Z$/, "+00:00");
    writeFileSync(o.index,
      JSON.stringify(index, null, 2) + "\n");
    console.log("index written: " + o.index
      + " (" + index.plugins.length + " entries)");
    // 分页派生面同批再生（真分页单源：条目
    // 变更不再生即客户端拉到陈旧页，锁
    // [473] 核重构一致）。
    const indexDir = dirname(o.index) || ".";
    const pageFiles = buildPages(index);
    for (const [name, obj] of pageFiles)
      writeFileSync(join(indexDir, name),
        JSON.stringify(obj, null, 2) + "\n");
    for (const name of readdirSync(indexDir))
      if (/^index-(meta|p\d+|cat-[a-z]+-p\d+)\.json$/
            .test(name) && !pageFiles.has(name))
        unlinkSync(join(indexDir, name));
    console.log("index pages regenerated: "
      + pageFiles.size + " files");
  }
}

const [cmd, ...rest] = process.argv.slice(2);
const o = opts(rest);
try {
  if (cmd === "init") cmdInit(o);
  else if (cmd === "simulate") cmdSimulate(o);
  else if (cmd === "publish") cmdPublish(o);
  else fail("usage: plugin-cli.mjs "
    + "init|simulate|publish ...");
} catch (e) {
  console.error("error: " + (e.code
    ? e.code + ": " : "") + (e.message || e));
  process.exit(1);
}
