// 三期启用段契约纯判定 + 确定性假宿主
// （命令位/触发/AI，规格真源
// bridge/contract/PHASE3.md §3-§5）。
//
// 本模块是作者工具链 simulate 的假宿主与
// conformance 启用段向量的契约参照实现：
// 纯判定函数无副作用、时钟与提供商全注入，
// 同输入同输出。Web 启用段 phase3.js 落地
// 后须导出同名纯判定函数（全局
// MomentPluginPhase3，接口约定见 PHASE3.md
// §8），conformance 同一向量套件对它实跑；
// 本模块的绿只证契约自洽，不冒充宿主已
// 渲染/调度/注入，features 三面开关口径
// 不变（默认关、恒 false 直至宿主接线）。
import { createHash } from "node:crypto";
import { validateConfig, validateConfigLayout,
  validateNoteCardLayout,
  validateIconPack,
  validatePhase3 } from "./sign-plugin.mjs";

export const LIMITS = {
  selectionMaxBytes: 8192,
  promptMaxBytes: 32768,
  systemMaxBytes: 8192,
  maxOutputTokensMin: 1,
  maxOutputTokensMax: 4096,
  maxOutputTokensDefault: 1024,
  temperatureMin: 0,
  temperatureMax: 2,
  aiMaxPerRun: 5,
  aiTimeoutMs: 120000,
  triggerCoalesceMs: 5000,
  triggerMinIntervalMs: 60000,
  deferExpireMs: 24 * 60 * 60 * 1000,
};

export const ERROR_CODES = [
  "ai_feature_disabled", "ai_not_declared",
  "ai_not_granted", "ai_credential_missing",
  "ai_provider_unavailable", "ai_quota_exceeded",
  "ai_timeout", "ai_transport_failed",
  "trigger_not_preauthorized", "invalid_params",
];

const enc = new TextEncoder();
const byteLen = (s) => enc.encode(s).length;
export function codedError(code, message) {
  const e = new Error(message || code);
  e.code = code;
  return e;
}

// ---------- 命令位呈现判定（§3）----------
// 未授权/已停用不呈现且不回任何声明数据
// （标题/关键词不进数据面）；锁定篇 slash 与
// noteMenu 不呈现（不泄标题与选区），toolbar/
// home 与当前篇无关照常认授权。slash 检索认
// title+keywords 子串（大小写不敏感），空
// 查询回全部 slash 命令。回形只带宿主渲染
// 所需字段，插件禁自绘 HTML 无入口。
export function visibleCommands(manifest, ctx) {
  const c = ctx || {};
  if (c.granted !== true || c.enabled === false)
    return [];
  const placement = c.placement;
  if (c.locked === true
      && (placement === "slash"
        || placement === "noteMenu"))
    return [];
  const commands = ((manifest || {}).contributes
    || {}).commands || [];
  const query = typeof c.query === "string"
    ? c.query.trim().toLowerCase() : "";
  return commands
    .filter((cmd) => cmd.placements
      .includes(placement))
    .filter((cmd) => placement !== "slash"
      || !query
      || cmd.title.toLowerCase().includes(query)
      || (cmd.keywords || []).some((k) =>
        k.toLowerCase().includes(query)))
    .map((cmd) => ({
      id: cmd.id, title: cmd.title,
      placement,
      ...(cmd.icon ? { icon: cmd.icon } : {}),
      keywords: [...(cmd.keywords || [])],
    }));
}
export function slashSearch(manifest, query, ctx) {
  return visibleCommands(manifest,
    { ...(ctx || {}), placement: "slash", query });
}

// ---------- invocation 冻结注入（§3）----------
// selectionText 只在用户手势（manual/command/
// shortcut）且篇未锁定时给，后台触发永不带
// 选区与正文（正文经工具面按授权自取）；
// 超 8192B 按 UTF-8 边界截断并明示
// selectionTruncated。回形深冻结，插件改写
// 不生效（严格模式抛错）。
function truncateUtf8(s, maxBytes) {
  if (byteLen(s) <= maxBytes)
    return { text: s, truncated: false };
  let text = s;
  while (byteLen(text) > maxBytes)
    text = text.slice(0, -1);
  return { text, truncated: true };
}
export function buildInvocation(input) {
  const i = input || {};
  const kind = i.kind || "manual";
  if (!["manual", "command", "trigger",
      "shortcut"].includes(kind)
      || typeof i.runId !== "string" || !i.runId)
    throw codedError("invalid_params",
      "invocation kind/runId invalid");
  const out = { kind, runId: i.runId };
  if (i.commandId) out.commandId = i.commandId;
  if (i.placement) out.placement = i.placement;
  if (i.triggerId) out.triggerId = i.triggerId;
  if (i.noteId) out.noteId = i.noteId;
  if (i.blockId) out.blockId = i.blockId;
  const gesture = kind !== "trigger"
    && i.userGesture !== false;
  if (gesture && i.locked !== true
      && i.noteLocked !== true
      && typeof i.selectionText === "string"
      && i.selectionText) {
    const t = truncateUtf8(i.selectionText,
      LIMITS.selectionMaxBytes);
    out.selectionText = t.text;
    if (t.truncated) out.selectionTruncated = true;
  }
  if (i.event) out.event = Object.freeze({
    topic: i.event.topic,
    memoId: i.event.memoId,
    changeKind: i.event.changeKind,
  });
  return Object.freeze(out);
}

// ---------- 触发幂等与防自激（§4）----------
// 定时槽位 runId 认 pluginId+triggerId+槽位
// 起点，同槽重试同值、异槽/异触发/异插件
// 必异；事件认事件序号。工具幂等键由插件
// 以 runId 派生，宿主只保证 runId 稳定。
export function triggerRunId(pluginId, triggerId,
    slot) {
  const s = slot || {};
  const tail = s.kind === "event"
    ? "evt:" + s.seq
    : "slot:" + s.slotStartMs;
  return "trg:" + pluginId + ":" + triggerId
    + ":" + tail;
}

// 事件触发判定（纯状态机，state 由调用方
// 持有落盘）：本插件自身写入引起的变更不
// 触发本插件（自激环）；同触发 5 秒窗合并、
// 至多 1 件待跑、最小间隔 60 秒，超频合并
// 丢弃并记账（merged/dropped 计数），不洪泛。
export function eventTriggerDecision(input) {
  const i = input || {};
  const state = {
    lastRunAt: i.state?.lastRunAt ?? null,
    pendingSince: i.state?.pendingSince ?? null,
    merged: i.state?.merged || 0,
    dropped: i.state?.dropped || 0,
  };
  const now = i.now;
  if (i.event && i.event.sourcePluginId
      && i.event.sourcePluginId === i.pluginId)
    return { action: "skip", reason: "self",
      state };
  if (state.pendingSince !== null) {
    if (now - state.pendingSince
        <= LIMITS.triggerCoalesceMs) {
      state.merged++;
      return { action: "merge",
        reason: "coalesce_window", state };
    }
    state.dropped++;
    return { action: "drop",
      reason: "pending_full", state };
  }
  if (state.lastRunAt === null
      || now - state.lastRunAt
        >= LIMITS.triggerMinIntervalMs) {
    state.lastRunAt = now;
    return { action: "run", reason: "due",
      state };
  }
  state.pendingSince = now;
  return { action: "queue",
    reason: "min_interval", state };
}
// 待跑到期判定：最小间隔满足才放行 1 件，
// 放行即清待跑并记 lastRunAt。
export function pendingTriggerDecision(input) {
  const i = input || {};
  const state = { ...(i.state || {}) };
  if (state.pendingSince == null)
    return { action: "none", state };
  if (state.lastRunAt != null
      && i.now - state.lastRunAt
        < LIMITS.triggerMinIntervalMs)
    return { action: "wait",
      reason: "min_interval", state };
  state.lastRunAt = i.now;
  state.pendingSince = null;
  return { action: "run", reason: "due", state };
}

// 确认策略三选（§4，声明值可被用户设置
// 覆盖、改后认用户值）：skip 后台跳过记账；
// defer 后台延至前台待跑、点按才跑、24 小时
// 过期作废；preauthorized 后台直跑（动作类
// 另过 preauthorizedDecision）。前台到期三
// 策略均呈现/运行；shortcut 为用户手势直跑。
export function confirmPolicyDecision(input) {
  const i = input || {};
  const trigger = i.trigger || {};
  if (trigger.kind === "shortcut")
    return { action: "run", reason: "gesture" };
  const policy = i.userPolicy
    || trigger.confirmPolicy || "defer";
  const age = i.dueAt != null && i.now != null
    ? i.now - i.dueAt : 0;
  if (policy === "defer"
      && age > LIMITS.deferExpireMs)
    return { action: "expire",
      reason: "defer_expired", policy };
  if (i.foreground === true) {
    if (policy === "defer" && i.userTapped !== true)
      return { action: "present",
        reason: "await_tap", policy };
    return { action: "run", reason: "foreground",
      policy };
  }
  if (policy === "skip")
    return { action: "skip",
      reason: "policy_skip", policy };
  if (policy === "defer")
    return { action: "defer",
      reason: "await_foreground", policy };
  return { action: "run",
    reason: "preauthorized", policy };
}

// ---------- 预授权动作类（§4）----------
// 只许非破坏动作类：查看层、非破坏写（新建/
// 插入/更新/改块型、批量非破坏子 op）、
// moment.data、端侧 AI。删除族、维护层、
// 界面操控、moment.net、moment.share、云端
// AI（byok/mcp）、confirm 恒拒
// trigger_not_preauthorized，不静默降级；
// 未枚举工具 fail-closed 同拒（新工具入列
// 须先在此登记动作类）。
export const PREAUTHORIZED_READ_TOOLS = [
  "bridge_status", "app_state", "settings_get",
  "notes_list", "notes_search", "notes_get",
  "export_note", "editor_get_state",
  "events_subscribe", "events_unsubscribe",
  "events_poll", "queue_list", "queue_result",
  "ops_get_effective", "ops_get_sources",
  "ops_validate", "ops_command_preview",
  "ops_command_status", "rescue_status",
];
export const PREAUTHORIZED_WRITE_TOOLS = [
  "notes_create", "editor_insert_block",
  "editor_update_block", "editor_set_block_type",
];
export const PREAUTHORIZED_REFUSED_TOOLS = [
  // 删除族
  "notes_soft_delete", "notes_delete_permanent",
  "editor_delete_block",
  // 维护层与隐私诊断面
  "ops_refresh", "ops_command_issue",
  "ops_command_revoke", "rescue_try_normal_start",
  "rescue_arm_safe_mode", "rescue_clear_caches",
  "rescue_open_readonly", "backup_restore_snapshot",
  "diag_tail", "diag_search",
  "diag_stream_snapshot",
  // 未枚举写面（设置/编辑器语义/恢复/移动）
  "settings_set_language", "settings_set_toggle",
  "settings_clear_weather_key",
  "notes_restore_deleted", "editor_move_block",
  "editor_open", "editor_focus_block",
  "editor_save_now",
  // 测试专用面
  "uitest_list_surfaces", "uitest_run",
  "uitest_get_result", "uitest_measure",
  "scenarios_list", "scenarios_run",
  "scenarios_get_result", "metrics_create_settle",
  "metrics_drag_trace", "metrics_open_settle",
  "metrics_input_latency", "export_probe",
  "export_fail_probe",
];
export function preauthorizedDecision(action) {
  const a = action || {};
  const refuse = (why) => ({
    allowed: false,
    code: "trigger_not_preauthorized", why });
  if (a.surface === "data")
    return { allowed: true };
  if (a.surface === "ai")
    return a.mode === "on-device"
      ? { allowed: true }
      : refuse("cloud_ai");
  if (["ui", "net", "share", "confirm"]
      .includes(a.surface))
    return refuse(a.surface);
  if (a.surface === "tool") {
    if (a.tool === "notes_batch") {
      const ops = a.ops || [];
      const bad = ops.find((op) =>
        !PREAUTHORIZED_WRITE_TOOLS.includes(
          typeof op === "string" ? op : op?.tool));
      return bad === undefined && ops.length > 0
        ? { allowed: true }
        : refuse("batch_subop");
    }
    if (PREAUTHORIZED_READ_TOOLS.includes(a.tool)
        || PREAUTHORIZED_WRITE_TOOLS
          .includes(a.tool))
      return { allowed: true };
    return refuse(
      PREAUTHORIZED_REFUSED_TOOLS.includes(a.tool)
        ? "refused_tool" : "unclassified_tool");
  }
  return refuse("unknown_surface");
}

// ---------- moment.ai 门序（§5）----------
// 门序：开关 → 声明 → 独立授权 → 载荷 →
// 配额 → 提供商。提供商只在已声明且已授权
// 的 modes 内按用户偏好序取首选；首选不可
// 用即回 ai_provider_unavailable，不顺延、
// 不静默改走云端（改走须用户改偏好序或
// 授权），绝不外发。回形 mode/model 如实回
// 实际提供商。纯判定：providers 为注入的
// 提供商状态（available/credentialPresent/
// outcome/elapsedMs/model），真调用由宿主
// 执行。与 Web phase3.js aiGenerate 同口径。
function aiPayloadValid(args) {
  if (!args || typeof args !== "object"
      || Array.isArray(args)) return false;
  const keys = ["prompt", "system",
    "maxOutputTokens", "temperature",
    "attachments"];
  if (Object.keys(args).some(
      (k) => !keys.includes(k))) return false;
  if (typeof args.prompt !== "string"
      || !args.prompt
      || byteLen(args.prompt)
        > LIMITS.promptMaxBytes) return false;
  if (args.system !== undefined
      && (typeof args.system !== "string"
        || byteLen(args.system)
          > LIMITS.systemMaxBytes)) return false;
  if (args.maxOutputTokens !== undefined
      && (!Number.isInteger(args.maxOutputTokens)
        || args.maxOutputTokens
          < LIMITS.maxOutputTokensMin
        || args.maxOutputTokens
          > LIMITS.maxOutputTokensMax)) return false;
  if (args.temperature !== undefined
      && (typeof args.temperature !== "number"
        || args.temperature < LIMITS.temperatureMin
        || args.temperature
          > LIMITS.temperatureMax)) return false;
  if (args.attachments !== undefined
      && (!Array.isArray(args.attachments)
        || args.attachments.some(
          (h) => typeof h !== "string" || !h)))
    return false;
  return true;
}
export function aiGateDecision(ctx, args) {
  const c = ctx || {};
  const fail = (code) => ({ ok: false, code });
  if (c.enabled !== true)
    return fail("ai_feature_disabled");
  const declared = c.manifest?.ai?.modes || [];
  if (!declared.length)
    return fail("ai_not_declared");
  const granted = (c.grantedModes || [])
    .filter((m) => declared.includes(m));
  if (!granted.length)
    return fail("ai_not_granted");
  if (!aiPayloadValid(args))
    return fail("invalid_params");
  if ((c.callsUsed || 0) >= LIMITS.aiMaxPerRun
      || (c.dailyLimit != null
        && (c.dailyUsed || 0) >= c.dailyLimit))
    return fail("ai_quota_exceeded");
  const preference = (c.preference?.length
    ? c.preference : granted)
    .filter((m) => granted.includes(m));
  if (!preference.length)
    return fail("ai_not_granted");
  const providers = c.providers || {};
  const mode = preference[0];
  const p = providers[mode] || {};
  if (mode === "byok"
      && p.credentialPresent === false)
    return fail("ai_credential_missing");
  if (p.available === false
      || p.outcome === "unavailable")
    return fail("ai_provider_unavailable");
  if (p.outcome === "credential_missing")
    return fail("ai_credential_missing");
  if (p.outcome === "transport_failed")
    return fail("ai_transport_failed");
  if (p.outcome === "timeout"
      || (p.elapsedMs || 0) > LIMITS.aiTimeoutMs)
    return fail("ai_timeout");
  return { ok: true, mode,
    model: p.model
      || (mode === "on-device" ? "on-device"
        : c.manifest.ai.model || mode) };
}

// ---------- 索引条目与权限 diff（§2/§7）----------
// 条目镜像 manifest 全字段（含三面声明），
// 校验认 sign-plugin.mjs 同式（config/
// configLayout 严格面+三面值域），坏声明
// 同文案拒。net/config/configLayout 镜像
// 进条目（宿主索引对账认 net 规范段与
// configLayout 规范 JSON、商店呈现认
// config 镜像；凭据槽指向 secret 仍由
// manifest 侧全核）。configLayout 只排
// 呈现结构、cardLayout 只声明样式/预览
// 样本、themeLayout 只声明主题令牌档，均不扩权限，不进 permissionDiff
// 呈现结构、cardLayout/noteCardLayout 只声明样式/预览
// 呈现结构、cardLayout/blockLayout 只声明样式/预览
// 样本，均不扩权限，不进 permissionDiff
// 样本、exportTheme 只声明导出主题，均不扩权限，不进 permissionDiff
// 样本、iconPack 只声明图标槽位，均不扩
// 权限，不进 permissionDiff
// （改排版/样式不触发重勾授权，插件更新
// 走索引独立发布即生效）。索引专属字段
// （minHost/nameI18n/descriptionI18n，
// manifest 本体不承载）认携带清单：opts
// 明示优先、manifest 次之、opts.prev 旧
// 条目兜底携带——publish 整替旧条目时不
// 丢宿主门与五语展示（2026-12-29 修）。
export function indexEntry(manifest, opts) {
  const o = opts || {};
  const prev = o.prev || {};
  validateConfig(manifest.config);
  validateConfigLayout(manifest);
  validateNoteCardLayout(manifest);
  validateIconPack(manifest);
  validatePhase3(manifest);
  const entry = {
    id: manifest.id, name: manifest.name,
    version: manifest.version,
    apiVersion: manifest.apiVersion,
    author: manifest.author,
    description: o.description
      || prev.description || "",
    tools: [...(manifest.tools || [])],
    publicKey: manifest.publicKey || "",
    url: o.url || "",
    sha256: o.sha256 || "",
  };
  for (const f of ["icon", "uiDrive", "network",
      "net", "config", "configLayout", "cardLayout",
      "themeLayout",
      "noteCardLayout",
      "exportTheme",
      "iconPack",
      "blockLayout", "liveOps", "preview", "widget",
      "share",
      "contributes", "triggers", "ai",
      "minHost", "nameI18n",
      "descriptionI18n"]) {
    const v = o[f] !== undefined ? o[f]
      : manifest[f] !== undefined ? manifest[f]
      : ["minHost", "nameI18n",
          "descriptionI18n"].includes(f)
        ? prev[f] : undefined;
    if (v !== undefined
        && !(Array.isArray(v) && !v.length))
      entry[f] = structuredClone(v);
  }
  return entry;
}

// 权限 diff：更新包改声明即呈现并重勾授权，
// 旧授权不沿用。逐面列新增/移除/变更，
// 无变化回空三集（调用方明示无权限变化）。
export function permissionDiff(before, after) {
  const a = before || {};
  const b = after || {};
  const added = [], removed = [], changed = [];
  const setDiff = (label, x, y) => {
    for (const v of y || [])
      if (!(x || []).includes(v))
        added.push(label + ": " + v);
    for (const v of x || [])
      if (!(y || []).includes(v))
        removed.push(label + ": " + v);
  };
  setDiff("tool", a.tools, b.tools);
  setDiff("uiDrive", a.uiDrive, b.uiDrive);
  setDiff("network", a.network, b.network);
  setDiff("share", a.share, b.share);
  const netKeyOf = (e) => [e.host,
    [...(e.methods || [])].sort().join("+"),
    [...(e.paths || [])].sort().join("+"),
    e.credentialSlot || "-",
    e.credentialIn || "-",
    e.credentialHeader || "-",
    e.redirects || "none"].join("|");
  setDiff("net", (a.net || []).map(netKeyOf),
    (b.net || []).map(netKeyOf));
  const byId = (list, key) => new Map(
    (list || []).map((x) => [x[key], x]));
  const idDiff = (label, x, y, key = "id") => {
    const xm = byId(x, key), ym = byId(y, key);
    for (const [id, v] of ym) {
      if (!xm.has(id)) added.push(label + ": " + id);
      else if (JSON.stringify(xm.get(id))
          !== JSON.stringify(v))
        changed.push(label + ": " + id);
    }
    for (const id of xm.keys())
      if (!ym.has(id))
        removed.push(label + ": " + id);
  };
  idDiff("command",
    a.contributes?.commands,
    b.contributes?.commands);
  idDiff("trigger", a.triggers, b.triggers);
  idDiff("config", a.config, b.config, "key");
  const aiA = a.ai || null, aiB = b.ai || null;
  if (JSON.stringify(aiA) !== JSON.stringify(aiB)) {
    if (!aiA) added.push("ai: "
      + aiB.modes.join(",")
      + (aiB.host ? " -> " + aiB.host : ""));
    else if (!aiB) removed.push("ai: "
      + aiA.modes.join(","));
    else changed.push("ai: "
      + aiA.modes.join(",") + " -> "
      + aiB.modes.join(",")
      + (aiB.host ? " -> " + aiB.host : ""));
  }
  if ((a.publicKey || "") !== (b.publicKey || "")
      && a.publicKey && b.publicKey)
    changed.push("publicKey: 换钥（须全量确认）");
  return { added, removed, changed };
}

// ---------- 确定性假宿主（simulate）----------
// 固定夹具笔记、注入时钟、调用录制；回放
// 以录制结果逐件喂回并核调用序与参数，
// 分叉即抛 replay_diverged。预授权运行中
// 动作类恒拒（同 preauthorizedDecision），
// confirm/net/share/ui 在预授权下同拒。
export const FAKE_NOTES = [
  { id: "note-1", title: "今日日记",
    locked: false },
  { id: "note-2", title: "读书笔记",
    locked: false },
  { id: "note-3", title: "私密篇",
    locked: true },
];
export function createFakeHost(opts) {
  const o = opts || {};
  const manifest = o.manifest || {};
  const now = o.now ?? 1767225600000;
  const preauthorized = o.preauthorized === true;
  const replay = o.replay || null;
  const calls = [];
  const dataStore = new Map(
    Object.entries(o.data || {}));
  let aiCalls = 0;
  let replayAt = 0;
  const guard = (action) => {
    if (!preauthorized) return;
    const d = preauthorizedDecision(action);
    if (!d.allowed)
      throw codedError(d.code,
        "preauthorized run refused: " + d.why);
  };
  const record = (surface, name, args, run) => {
    const entry = { seq: calls.length + 1,
      surface, name,
      args: structuredClone(args ?? null) };
    if (replay) {
      const want = replay[replayAt++];
      if (!want || want.surface !== surface
          || want.name !== name
          || JSON.stringify(want.args)
            !== JSON.stringify(entry.args))
        throw codedError("replay_diverged",
          "call " + entry.seq + " diverged: "
          + surface + "/" + name);
      entry.result = structuredClone(want.result);
      calls.push(entry);
      if (want.error)
        throw codedError(want.error,
          want.error);
      return entry.result;
    }
    try {
      entry.result = run();
    } catch (e) {
      entry.error = e.code || "internal";
      calls.push(entry);
      throw e;
    }
    calls.push(entry);
    return entry.result;
  };
  const moment = {
    invocation: o.invocation || buildInvocation({
      kind: "manual",
      runId: "sim:" + (manifest.id || "plugin")
        + ":" + now }),
    capabilities() {
      return {
        apiVersion: "1.0", hostVersion: "sim",
        platform: "web",
        tools: [...(manifest.tools || [])],
        declaredTools: [...(manifest.tools || [])],
        layers: { read: [], write: [], ops: [] },
        grants: { read: true, write: true,
          ops: false, ui: false },
        features: {
          call: true, confirm: true, log: true,
          uiDrive: false, data: true,
          events: false, queue: false,
          queueDrain: false, net: false,
          share: false, config: false,
          commands: o.features?.commands === true,
          triggers: o.features?.triggers === true,
          ai: o.features?.ai === true,
        },
        limits: { ...LIMITS },
        timeoutSeconds: 5, maxCalls: 200,
      };
    },
    call(tool, args) {
      return record("call", tool, args, () => {
        guard({ surface: "tool", tool,
          ops: args?.ops });
        if (!(manifest.tools || []).includes(tool))
          throw codedError("scope_denied",
            "tool not declared: " + tool);
        if (tool === "notes_list")
          return { items: FAKE_NOTES
            .slice(0, args?.limit || 100)
            .map((n) => ({ ...n })) };
        if (tool === "notes_get") {
          const n = FAKE_NOTES.find(
            (x) => x.id === args?.memoId);
          if (!n) throw codedError(
            "note_not_found", args?.memoId);
          if (n.locked) throw codedError(
            "note_locked", n.id);
          return { ...n, blocks: [] };
        }
        if (tool === "notes_create")
          return { targetId: "note-sim-"
            + createHash("sha256")
              .update(JSON.stringify(args || {}))
              .digest("hex").slice(0, 8) };
        return { ok: true, tool };
      });
    },
    log(message) {
      record("log", "log", { message },
        () => null);
    },
    confirm(title, message) {
      return record("confirm", "confirm",
        { title, message }, () => {
          guard({ surface: "confirm" });
          return o.confirm !== false;
        });
    },
    data: {
      get(key) {
        return record("data", "get", { key },
          () => dataStore.has(key)
            ? structuredClone(dataStore.get(key))
            : null);
      },
      set(key, value) {
        record("data", "set", { key, value },
          () => {
            dataStore.set(key,
              structuredClone(value));
            return null;
          });
      },
      delete(key) {
        record("data", "delete", { key },
          () => { dataStore.delete(key);
            return null; });
      },
      keys() {
        return record("data", "keys", {},
          () => [...dataStore.keys()].sort());
      },
    },
    ui: {
      tap(x, y) {
        return record("ui", "tap", { x, y },
          () => { guard({ surface: "ui" });
            return { ok: true }; });
      },
      scroll(dx, dy) {
        return record("ui", "scroll", { dx, dy },
          () => { guard({ surface: "ui" });
            return { ok: true }; });
      },
      input(text) {
        return record("ui", "input", { text },
          () => { guard({ surface: "ui" });
            return { ok: true }; });
      },
    },
    share(payload) {
      return record("share", "share", payload,
        () => { guard({ surface: "share" });
          return { presented: true,
            completed: true, target: null }; });
    },
    ai: {
      generate(args) {
        return record("ai", "generate", args,
          () => {
            const gate = aiGateDecision({
              enabled: o.features?.ai === true,
              manifest,
              grantedModes: o.aiGrantedModes || [],
              preference: o.aiPreference,
              providers: o.aiProviders || {
                "on-device": { available: true },
                byok: { available: true,
                  credentialPresent: true },
                mcp: { available: true },
              },
              callsUsed: aiCalls,
              dailyUsed: o.aiDailyUsed || 0,
              dailyLimit: o.aiDailyLimit,
            }, args);
            if (!gate.ok)
              throw codedError(gate.code, gate.code);
            if (preauthorized
                && gate.mode !== "on-device")
              throw codedError(
                "trigger_not_preauthorized",
                "cloud ai in preauthorized run");
            aiCalls++;
            return {
              text: "[sim:" + gate.mode + "] "
                + String(args.prompt).slice(0, 80),
              mode: gate.mode, model: gate.model,
              usage: { inputTokens: 1,
                outputTokens: 1 },
              finishReason: "stop",
            };
          });
      },
    },
  };
  return { moment, calls,
    replayConsumed: () => replayAt };
}
