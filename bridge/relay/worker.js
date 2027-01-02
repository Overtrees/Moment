// Moment MCP 桥中继（moment-bridge，M1 通道 + M2 工具面）
// 方案：docs/reports/plan_app_mcp_bridge.md。
// 形态：Cloudflare Worker（模块格式）+ Durable
// Object 会话室（一配对一室）。助手面 = MCP
// Streamable HTTP（POST /mcp）；设备面 = App 出站
// WSS（GET /app/connect），承载原始 MCP JSON-RPC
// 帧（自定义设备传输，非标准 MCP 传输）。
// 中继零业务明文存储：只存配对元数据（公钥、凭
// 据哈希、能力位、状态）、调用元计数与阶段五事
// 件订阅的密文环形缓冲（sealed 对中继不透明、只
// 按 subscriptionId/seq 入环）；不落笔记正文、
// Diag 正文、工具参数与结果明文。
// 与 moment-ops 完全独立（不同 Worker/凭据域）。

const PROTOCOL_PREFERRED = "2025-06-18";
const PROTOCOL_SUPPORTED = ["2025-06-18", "2025-03-26", "2025-11-25"];
const RELAY_VERSION = "1.1.0";
const PAIRING_TTL_MS = 10 * 60 * 1000;
const READ_TIMEOUT_MS = 15000;
const CONTROL_TIMEOUT_MS = 20000;
const WRITE_TIMEOUT_MS = 30000;
const RATE_WINDOW_MS = 60 * 1000;
const RATE_MAX_CALLS = 120;
// 连接稳定性（fix_bridge_stability）：authed socket
// 超过 STALE_SOCKET_MS 无任何入站帧即视为僵尸——
// App 前台心跳 20s 一帧，120s = 6 帧余量；后台挂
// 起的 App 本就无法应答，按离线处理与语义一致。
// WAIT_DEVICE_MS 是 tools/call 无可用 socket 时等
// 设备重连落地的短窗（轮询间隔 WAIT_POLL_MS），
// 使「正在重连的设备」不立刻吃 app_offline。
const STALE_SOCKET_MS = 120000;
const WAIT_DEVICE_MS = 4000;
const WAIT_POLL_MS = 200;
// 会话恢复令牌（fix_bridge_reconnect_flow R1）：
// 全量挑战握手之外开一条恢复路——welcome 下发
// 32B 令牌（明文仅此一帧），中继只存其 sha256；
// App 后续连接首帧呈递令牌，命中即免挑战直达
// welcome 并轮换新令牌（旧令牌立即失效）。滑动
// 有效期 30 天（每次成功恢复续期）；吊销/配对
// 重置同步清哈希。未命中/过期一律回
// resume_rejected，App 无感回退现行挑战路径。
const RESUME_TTL_MS = 30 * 24 * 60 * 60 * 1000;
// 阶段五事件环：每订阅 storage 键
// `events:<subscriptionId>` 存 {events,dropped,
// nextSeq}，环上限 200 件（超限丢最旧、dropped
// 计数）；events_poll 单次回至多 100 件，waitMs
// 钳 0..20000 长轮询、100ms 间隔查 storage。
const EVENT_RING_MAX = 200;
const EVENT_POLL_MAX = 100;
const EVENT_WAIT_MAX_MS = 20000;
const EVENT_POLL_INTERVAL_MS = 100;
const EVENT_SUBSCRIPTION_ID_MAX = 256;
const EVENT_SEALED_MAX_CHARS = 65536;
// 档3 指令队列（2026-12-26 裁定）：App 离线时
// 带 _queue 标记的 tools/call 入中继队列，回前
// 台 completeAuth 后顺序下发、结果留存供
// queue_result 拉取。参数原样存（含 _e2e 密文
// 帧，中继不解密）；pending 上限 50、条目总
// 上限 100（超限丢最旧终态条目，pending 满
// 回 queue_full 不静默丢）；TTL 缺省 24h、钳
// 5min..7d，过期条目标 expired 不下发。
const QUEUE_PENDING_MAX = 50;
const QUEUE_ENTRIES_MAX = 100;
const QUEUE_TTL_DEFAULT_MS = 24 * 60 * 60 * 1000;
const QUEUE_TTL_MIN_MS = 5 * 60 * 1000;
const QUEUE_TTL_MAX_MS = 7 * 24 * 60 * 60 * 1000;
// 一期契约死信：attempts 封顶 5、无回包指数
// 退避（30s 起、封顶 30min）不堵 FIFO，达限
// 转 dead 终态；isError 回包记 failed。
const QUEUE_MAX_ATTEMPTS = 5;
const QUEUE_BACKOFF_BASE_MS = 30 * 1000;
const QUEUE_BACKOFF_MAX_MS = 30 * 60 * 1000;
// 帧上限 1MiB 双向同值：超限回
// frame_too_large，不静默丢（一期契约）。
const MAX_FRAME_BYTES = 1048576;

// 工具清单（M1 只读集 + M2 落地集：设置写、删除
// 系、块级结构写、ops_validate、rescue 动作；
// U1 批入册：编辑器在席四件 + UI 自检驱动四件
// [uitest_*，归 ops 层另账]；布防批入册：
// rescue_arm_safe_mode [ops 层 + 两段提交]；
// M3a 入册：场景库三件 [scenarios_*] + 量测一
// 件 [metrics_create_settle]；U3 入册：量测一
// 件 [metrics_drag_trace]；快照恢复批入册：
// backup_restore_snapshot [ops 层 + 两段提
// 交]；M3c 入册：运维命令四件 [ops_command_*：
// preview/status 为 read 级，issue/revoke 为
// ops 层 + 两段提交] + 救援两件 [rescue_clear_
// caches / rescue_open_readonly，ops 层 + 两
// 段提交；open_readonly 仅安全模式可调、入
// App 安全模式受限集]；导出保真批入册：
// export_probe / export_fail_probe [read 级]；量测口径统一批入
// 册：metrics_open_settle / metrics_input_
// latency [read 级]，合计 47 件）。
// 场景门归属：scenarios_list / scenarios_get_
// result / metrics_create_settle /
// metrics_drag_trace / metrics_open_settle /
// metrics_input_latency 为 read 级；
// scenarios_run 不入下方任何 scope 集合——逐
// 景 scope 由 App 场景注册表声明、分发器受理
// 时验足点名（声明制，中继只转发）。
// 阶段三入册（2026-12-26，裁定 A 端到端加密
// 帧）：正文写四件 + notes_batch，write 层 +
// 强制加密帧（arguments 只带 _e2e 密文帧，中
// 继只见工具名与密文；明文调用 App 回
// e2e_required）。合计 52 件。
// 阶段五入册：export_note + 事件订阅三件
// [events_subscribe / events_unsubscribe /
// events_poll]，全 read 级——subscribe /
// unsubscribe 强制加密帧、poll 中继执行拉密文
// 环、export_note 可选加密帧。合计 56 件。
// 档3 入册：queue_list / queue_result 两件
// read 级中继执行（离线指令队列）。合计 58 件。
// 与 App 侧 MomentBridgeProtocol.swift 的 manifest
// 逐字对齐；manifestHash = sha256(
//   protocol + "|" + 工具名排序后逗号连接)。
const TOOLS = [
  {
    name: "bridge_status",
    description: "桥自身状态：开关、配对态、传输态、能力位、协议版本与清单哈希、会话 id。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "app_state",
    description: "App 状态：版本、启动模式、库状态、笔记计数、全库哈希、语言与 OPS 摘要。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "diag_tail",
    description: "回读 App 内诊断日志（尾部）。scope=today|archive，archive 时须带 archiveStamp。",
    inputSchema: {
      type: "object",
      properties: {
        scope: { type: "string", enum: ["today", "archive"] },
        archiveStamp: { type: "string" },
        limit: { type: "integer", minimum: 1, maximum: 200 },
        minLevel: { type: "string", enum: ["all", "warn", "error"] },
        beforeTs: { type: "number" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "diag_search",
    description: "在 App 内诊断日志中按字面子串（或正则）搜索，搜索在 App 内执行。",
    inputSchema: {
      type: "object",
      properties: {
        query: { type: "string" },
        scope: { type: "string", enum: ["today", "archive"] },
        archiveStamp: { type: "string" },
        limit: { type: "integer", minimum: 1, maximum: 200 },
        regex: { type: "boolean" },
      },
      required: ["query"],
      additionalProperties: false,
    },
  },
  {
    name: "export_probe",
    description: "导出保真探针：合成全块型夹具经 App 内真链生成 MD/HTML/PDF，逐项断言回传（chrome/内嵌/卡面/公式/双栏/双模式），只读、不动用户数据。",
    inputSchema: {
      type: "object",
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: "export_fail_probe",
    description: "PDF 失败支桥路探针（diag-gap S1）：受控注入并断言 PDF make create/nav failed 与 PDF draw failed 决策行，含负对照；只读、不动用户数据。",
    inputSchema: {
      type: "object",
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: "notes_list",
    description: "笔记摘要列表（id/标题/置顶/时间/块数/docHash/locked），游标分页；锁定篇只回 id/标题/locked=true，不回摘要与哈希。",
    inputSchema: {
      type: "object",
      properties: {
        limit: { type: "integer", minimum: 1, maximum: 100 },
        cursor: { type: "string" },
        includeDeleted: { type: "boolean" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "notes_search",
    description: "按 App 内搜索口径（FTS + 补充扫描）搜笔记，回摘要数组；锁定篇只认标题命中，正文命中不回。",
    inputSchema: {
      type: "object",
      properties: {
        query: { type: "string" },
        limit: { type: "integer", minimum: 1, maximum: 100 },
        cursor: { type: "string" },
      },
      required: ["query"],
      additionalProperties: false,
    },
  },
  {
    name: "notes_get",
    description: "读一篇笔记全量元信息与块（按块游标分页）；原子块只回类型与 attrs 元信息。锁定篇拒 note_locked。",
    inputSchema: {
      type: "object",
      properties: {
        id: { type: "string" },
        blockCursor: { type: "integer", minimum: 0 },
        maxBlocks: { type: "integer", minimum: 1, maximum: 100 },
        blockTextOffset: { type: "integer", minimum: 0 },
      },
      required: ["id"],
      additionalProperties: false,
    },
  },
  {
    name: "ops_get_effective",
    description: "OPS 三层回读：本次启动实际消费(bootApplied)/当前缓存/最近拉取，并列与收敛判定。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "ops_get_sources",
    description: "OPS 双源源头回读（中继执行，origin=relay）：只证明源头内容，不证明 App 已生效。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "ops_refresh",
    description: "触发 App 双源拉取 OPS 指令并落缓存；生效点为下次启动（effectiveFrom=next_launch）。需 ops 能力位。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "rescue_status",
    description: "安全模式与哨兵状态回读：启动模式、哨兵文件、救援留痕、DB 元数据、Diag 计数、桥分发器形态。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "ops_validate",
    description: "OPS 指令发布前预检（纯校验、不落盘不下发）：回被接受字段、被忽略的未知字段、非法步名、规范形与哈希。",
    inputSchema: {
      type: "object",
      properties: {
        directive: { type: "object" },
      },
      required: ["directive"],
      additionalProperties: false,
    },
  },
  {
    name: "ops_command_preview",
    description: "桥运维命令预检（M3c，read 级，纯校验不落盘不下发）：对单机限时命令的 directive 做规范化，回规范形/哈希/到期时刻、非法步名与不可 guard 的核心步、与当前合并生效集的差异（将新增禁用哪些步 / 是否新增 forceSafe）。命令只能收紧不能放松（与源头指令取并集），核心步点名不可签发。",
    inputSchema: {
      type: "object",
      properties: {
        directive: { type: "object" },
        ttlMinutes: { type: "integer", minimum: 1, maximum: 1440 },
      },
      required: ["directive"],
      additionalProperties: false,
    },
  },
  {
    name: "ops_command_issue",
    description: "签发桥运维命令（M3c，运维高危，需 ops 能力位 + 两段提交：先以 dryRun=true 取 actionToken，60 秒内回带执行）。单机限时（TTL ≤ 1440 分钟）、只能收紧：命令落 App 的 diag 域文件，永不改写 OPS 源头缓存，生效 = 源头 ∪ 命令（disableSteps 并集 / forceSafeMode 取或），会话深查即时、启动判定下次启动消费并在 LAUNCH 行留 bridgeOps 摘要。同一设备至多一条活动命令，在位时回 ops_command_active（先 revoke 再签）。",
    inputSchema: {
      type: "object",
      properties: {
        directive: { type: "object" },
        ttlMinutes: { type: "integer", minimum: 1, maximum: 1440 },
        idempotencyKey: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["directive", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "ops_command_revoke",
    description: "撤销桥运维命令（M3c，运维高危，需 ops 能力位 + 两段提交）。只认活动命令本人 commandId；安全模式内不可调（救援面禁区：远程撤销/放松只能在正常模式或改源头）。撤销后转审计留痕，status 可回读终态。",
    inputSchema: {
      type: "object",
      properties: {
        commandId: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["commandId"],
      additionalProperties: false,
    },
  },
  {
    name: "ops_command_status",
    description: "桥运维命令状态回读（M3c，read 级）：活动命令（至多一条）的内容、签发 pairing、签发/到期时刻、投递态（delivered/applied）与被启动判定消费的次数，外加最近一条终态（revoked/expired）审计。带 commandId 时附 found 三态判定。",
    inputSchema: {
      type: "object",
      properties: {
        commandId: { type: "string" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "rescue_try_normal_start",
    description: "安全模式内尝试正常启动（运维高危，需 ops 能力位 + 两段提交：先以 dryRun=true 取 actionToken，60 秒内回带执行）。仅当前处于安全模式时可调；forceSafeMode 仍在位时会在返回中明示。",
    inputSchema: {
      type: "object",
      properties: {
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "rescue_arm_safe_mode",
    description: "布防下次启动进入安全模式（运维高危，需 ops 能力位 + 两段提交：先以 dryRun=true 取 actionToken，60 秒内回带执行）。单机版 forceSafeMode：App 在 diag 域写一次性标记，下次启动判定消费恰一次后转审计留痕；App 不能被远程重启，只布防、等用户下次打开才生效。安全模式内不可调（回 safe_mode_limited），远程解除布防不存在（禁区）。",
    inputSchema: {
      type: "object",
      properties: {
        reason: { type: "string" },
        idempotencyKey: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["reason", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "rescue_clear_caches",
    description: "清除可再生缓存（M3c，运维高危，需 ops 能力位 + 两段提交：先以 dryRun=true 取 actionToken，60 秒内回带执行）。清理清单与救援页 S7 逐字一致（URLCache / Library/Caches / tmp 内本 App 残留，只读副本目录跳过），桥不扩大清单；回清前/清后字节数。安全模式内回 safe_mode_limited（本地救援页覆盖该语境）。",
    inputSchema: {
      type: "object",
      properties: {
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "rescue_open_readonly",
    description: "只读打开资料库（M3c，运维高危，需 ops 能力位 + 两段提交）。仅当前处于安全模式时可调（非安全模式回 not_in_safe_mode），走救援页 S4 同一路径：直开只读句柄（direct），失败回退副本模式（copy），源库零触碰。进入只读态后全部写工具回 read_only_mode，退出唯一路径为正常启动。本工具在 App 安全模式受限集内（出安全模式方向的救援动作）。",
    inputSchema: {
      type: "object",
      properties: {
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "settings_get",
    description: "设置状态回读：语言偏好与生效码、白名单开关现值（diagAutodel/recycleAutopurge/diagTrace）、天气 key 状态与来源（只报状态，绝不回值）。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "settings_set_language",
    description: "切换界面语言（需 write 能力位）。code 为五语码或 system（跟随系统）。",
    inputSchema: {
      type: "object",
      properties: {
        code: { type: "string" },
        idempotencyKey: { type: "string" },
      },
      required: ["code", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "settings_set_toggle",
    description: "改白名单开关（需 write 能力位）。注册表三键：diagAutodel（Diag 30 天自动删除）、recycleAutopurge（回收到期自动清理，默认开）、diagTrace（Diag trace 档，默认关）；桥自身开关/外观字号等永不入表。",
    inputSchema: {
      type: "object",
      properties: {
        key: { type: "string" },
        value: { type: "boolean" },
        idempotencyKey: { type: "string" },
      },
      required: ["key", "value", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "settings_clear_weather_key",
    description: "清除用户自填的天气 key 覆盖（需 write 能力位）；只清自填，构建注入仍在时来源回 bundle。不提供经桥写入天气 key 的工具。",
    inputSchema: {
      type: "object",
      properties: {
        provider: { type: "string", enum: ["qweather", "caiyun"] },
        idempotencyKey: { type: "string" },
      },
      required: ["provider", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "notes_soft_delete",
    description: "软删一篇笔记（需 write 能力位）：打标落盘 + 8 秒撤销窗口，与 App 内删除同一机制。写前自动快照。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        expectedDocHash: { type: "string" },
        idempotencyKey: { type: "string" },
      },
      required: ["memoId", "expectedDocHash", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "notes_restore_deleted",
    description: "恢复待删集中的任意一篇笔记（需 write 能力位）：按 memoId 恢复回收集内指定篇（与回收页恢复同路），不在待删集回 memo_not_found，锁定篇回 note_locked。写前自动快照。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        idempotencyKey: { type: "string" },
      },
      required: ["memoId", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "notes_delete_permanent",
    description: "永久删除（运维高危，需 ops 能力位 + 两段提交 + confirmMemoId 逐字回带）。仅限已软删（待删集内）的笔记；执行前强制单独快照。先以 dryRun=true 取 actionToken。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        expectedDocHash: { type: "string" },
        confirmMemoId: { type: "string" },
        idempotencyKey: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["memoId", "expectedDocHash", "confirmMemoId", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "backup_restore_snapshot",
    description: "快照恢复（运维高危，需 ops 能力位 + 两段提交 + 事前用户指令）：按 snapshotId 把全库恢复到该快照点（全库替换语义）。恢复前 App 先对当前库强制再快照（恢复可逆），校验目标快照清单与 zip 完整性后走 importBackup 换库并 verifyStore 对账；快照不存在/已被保留策略（10 份/7 天）清掉回 snapshot_not_found，校验/换库/对账失败回 snapshot_failed。先以 dryRun=true 取 actionToken。",
    inputSchema: {
      type: "object",
      properties: {
        snapshotId: { type: "string" },
        idempotencyKey: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["snapshotId", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "editor_delete_block",
    description: "删除一篇笔记中的一个块（需 write 能力位，语义级结构写）：经 App 文档路径落盘并回读校验。只删结构、不带正文参数。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        blockId: { type: "string" },
        expectedDocHash: { type: "string" },
        idempotencyKey: { type: "string" },
      },
      required: ["memoId", "blockId", "expectedDocHash", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "editor_move_block",
    description: "语义重排一个块（需 write 能力位）：beforeBlockId/afterBlockId/toIndex 三选一定位。只改文档序，不产生任何触摸/识别器事件。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        blockId: { type: "string" },
        beforeBlockId: { type: "string" },
        afterBlockId: { type: "string" },
        toIndex: { type: "integer", minimum: 0 },
        expectedDocHash: { type: "string" },
        idempotencyKey: { type: "string" },
      },
      required: ["memoId", "blockId", "expectedDocHash", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "editor_open",
    description: "经导航通道打开一篇笔记到编辑器并回在席状态（需 write 能力位）。通道错误走 nav 错误域：nav_unavailable（未接线/不在位，可重试）、nav_timeout（等落定超时，可重试）、memo_busy（他篇在席）、memo_not_found、read_only_mode。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
      },
      required: ["memoId"],
      additionalProperties: false,
    },
  },
  {
    name: "editor_get_state",
    description: "编辑器在席状态回读（只读）：在席篇 id/标题/dirty/聚焦块/块序（id+type，不含正文）+ selection{blockId,start,length,endBlockId?,endStart?}（块内字符口径，不回选区正文；无活选区为 null）。无在席回 seated=false；带 memoId 与在席不符回 memo_busy。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "editor_focus_block",
    description: "把编辑器焦点落到指定块（需 write 能力位）：caret=end（缺省）/start 两态，或 offset 块内字符口径落点（在场优先于 caret，越界回 invalid_params 不钳制）；length 选区区间长（非负、须与 offset 同给、offset+length 超块长拒不钳制，回包带 length）。无在席回 nav_unavailable，他篇在席回 memo_busy。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        blockId: { type: "string" },
        caret: { type: "string", enum: ["end", "start"] },
        offset: { type: "integer", minimum: 0 },
      },
      required: ["memoId", "blockId"],
      additionalProperties: false,
    },
  },
  {
    name: "editor_save_now",
    description: "强制当前编辑器立即落盘并回读对账（需 write 能力位）：回 docHash/libraryHash/dirty。无在席回 nav_unavailable，他篇在席回 memo_busy。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
      },
      required: ["memoId"],
      additionalProperties: false,
    },
  },
  {
    name: "uitest_list_surfaces",
    description: "UI 自检驱动（需 ops 能力位）：列出当前已注册的 UI 面（id/kind/实例/在位/帧/状态键），并报告驱动夹具残留数。只读。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "uitest_run",
    description: "UI 自检驱动（需 ops 能力位 + 两段提交：先以 dryRun=true 取 actionToken，60 秒内回带执行）：异步启动一个自检场景作业，回 runId 后用 uitest_get_result 轮询。场景 s1_title_reedit：标题胶囊二次编辑回路。",
    inputSchema: {
      type: "object",
      properties: {
        scenario: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["scenario"],
      additionalProperties: false,
    },
  },
  {
    name: "uitest_get_result",
    description: "UI 自检驱动（需 ops 能力位）：按 runId 读作业状态与结论（终态码、逐步断言、卫生链对账、复原状态）。",
    inputSchema: {
      type: "object",
      properties: {
        runId: { type: "string" },
      },
      required: ["runId"],
      additionalProperties: false,
    },
  },
  {
    name: "uitest_measure",
    description: "UI 自检驱动（需 ops 能力位）：几何探针入口。U1 仅注册壳——已知探针 id 回 invalid_params（探针随 U2 批落地），未知 id 回 invalid_params。",
    inputSchema: {
      type: "object",
      properties: {
        probe: { type: "string" },
      },
      required: ["probe"],
      additionalProperties: false,
    },
  },
  {
    name: "scenarios_list",
    description: "场景库（M3a，read 级）：列 App 内置场景注册表（声明 scope/高危/事前指令标记/参数表/证据等级）与逐景可用性——缺层以 scope_missing 在清单里现形，不等跑起来才拒。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "scenarios_run",
    description: "场景库（M3a）：受理一个内置场景并立即回 runId（异步作业，结论经 scenarios_get_result 轮询）。逐景 scope 由 App 注册表声明制裁定（中继不设集合门）：缺层回 scope_denied 并点名；含高危段的场景整场两段提交（dryRun 先行取令牌）。params 只许场景声明的标量键，表外键回 invalid_params；与 UI 自检驱动共用单 run 互斥，占用中回 run_conflict。跨重启景（ops_convergence）挂起后于下次启动自动续跑收尾。",
    inputSchema: {
      type: "object",
      properties: {
        scenario: { type: "string" },
        params: { type: "object" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
      },
      required: ["scenario"],
      additionalProperties: false,
    },
  },
  {
    name: "scenarios_get_result",
    description: "场景库（M3a，read 级）：按 runId 读 journal 证据包（状态/终态码/逐步断言/量测/结论；只含 id/哈希/计数/Diag 行，不含正文）。进程重启后仍可回读最近 10 个 run。",
    inputSchema: {
      type: "object",
      properties: {
        runId: { type: "string" },
      },
      required: ["runId"],
      additionalProperties: false,
    },
  },
  {
    name: "metrics_create_settle",
    description: "量测（M3a，read 级）：解析 Diag 中 CREATE settle 行（新建→编辑页首帧分段 create/model/dest/appear/listpass/avatar/bodypass/claim/kb），回逐段数值与原始行；只出数不出结论，基线判读在助手侧。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        limit: { type: "number" },
        sinceTs: { type: "number" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "metrics_drag_trace",
    description: "量测（U3，read 级）：归组解析 Diag 中 DRAG 拖拽轨迹行（按尝试链分组：press/pickup/converge/menu/drop/cancel 完整性 + 汇总 + 结论 + 原始行），与 drag_trace_review 景共用同一解析器；入参 sinceTs（毫秒）/blockId/limit，只出解析不出阈值结论。",
    inputSchema: {
      type: "object",
      properties: {
        blockId: { type: "string" },
        limit: { type: "number" },
        sinceTs: { type: "number" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "metrics_open_settle",
    description: "量测（量测口径统一批，read 级）：解析 Diag 中 TRANSITION 行（开篇/关联打开的转场分段 build/anim/firstblock/claim/kb，相对 push 起点），回逐段数值与原始行；firstblock 段为首块可见、与 Web 开篇「首块出现」同口径；入参 memoId/kind/sinceTs（毫秒）/limit，只出数不出结论。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        kind: { type: "string" },
        limit: { type: "number" },
        sinceTs: { type: "number" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "metrics_input_latency",
    description: "量测（量测口径统一批，read 级）：解析 Diag 中 INPUTLAT 行（输入延迟聚合窗：正文变更落模型→首个呈现帧的时间戳对，不依赖正文回传），回逐窗 n/avg/p95/max 与原始行 + 跨窗汇总（总样本/加权均值/最大值）；入参 memoId/sinceTs（毫秒）/limit，只出数不出结论。",
    inputSchema: {
      type: "object",
      properties: {
        memoId: { type: "string" },
        limit: { type: "number" },
        sinceTs: { type: "number" },
      },
      additionalProperties: false,
    },
  },
  {
    name: "notes_create",
    description: "新建笔记（需 write 能力位 + 端到端加密帧）：真参数 {title?,pinned?,blocks?:[{type,text?,level?,checked?,variant?,lang?,items?,start?,url?,title?,fileId?,fileIds?,caption?,name?}],idempotencyKey} 加密于 _e2e 内，中继不见正文。块型 18 型（文本族含 mathBlock/formula、列表、卡族 musicCard/link-card/imgTextCard/imageTextRow、媒体族 image/gallery/attachment 认已入店 fileId 引用不认字节、divider）。写前自动快照。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段三", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "editor_insert_block",
    description: "向一篇笔记插入一个块（需 write + 加密帧）：真参数 {memoId,block:{type,text?/items?/start?/url?/title?/fileId?/fileIds?/caption?/name?...}（18 型同 notes_create，媒体认已入店 fileId、空源拒）,toIndex?/beforeBlockId?/afterBlockId?（缺省文末）,expectedDocHash,idempotencyKey}。在席篇回 memo_busy。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段三", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "editor_update_block",
    description: "改一个块的正文/勾选/级别/变体/语言/列表项/卡媒体文本位（需 write + 加密帧）：真参数 {memoId,blockId,text?/checked?/level?/variant?/lang?/items?/start?/caption?/url?/title?/name?/fileId?（图文塞图）,expectedDocHash,idempotencyKey}，至少一项；媒体既有 fileId 不经本面改指。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段三", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "editor_set_block_type",
    description: "块转型（需 write + 加密帧）：真参数 {memoId,blockId,type（18 型）,level?/checked?/variant?/lang?/start?/url?/title?/fileId?/fileIds?/caption?/name?,expectedDocHash,idempotencyKey}；正文保真取材、转卡/媒体缺 url/fileId 点名拒不造空块，id 不变。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段三", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "notes_batch",
    description: "批量事务（需 write + 加密帧）：真参数 {ops:[{tool,arguments}]（1..50，限 notes_create 与块写五件）,idempotencyKey,dryRun?,actionToken?}，全成全败、失败整批回滚回 batch_rolled_back；含 editor_delete_block 的批须两段提交（先 dryRun 取 actionToken）。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段三", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "export_note",
    description: "导出笔记（read 级）：单篇 {id,format?:md|html|pdf|card（缺省 md）,metaOnly?,offset?,maxBytes?}；多篇合并 {ids:[2..50],format?:md|html} 认 UI 多选合并单源（zip/pdf/card 二进制不出桥，多篇余格回 invalid_params），回 {ids,package:merge,bytes,notes:[{id,title,docHash,missingFiles}]}。md/html 回文本（不带分块上限 512KiB，offset+maxBytes 分块续读逐块有界、nextOffset 续达全集，超限回 export_too_large），pdf/card 与 metaOnly 只回元数据；可选 _e2e 加密帧（真参数加密于内、回包同帧加密），不带 _e2e 时明文调用口径不变。锁定篇拒 note_locked（含 metaOnly、多篇任一锁定整批拒）。",
    inputSchema: { type: "object", properties: { id: { type: "string" }, ids: { type: "array", items: { type: "string" }, minItems: 2, maxItems: 50 }, format: { type: "string", enum: ["md", "html", "pdf", "card"] }, metaOnly: { type: "boolean" }, offset: { type: "integer", minimum: 0 }, maxBytes: { type: "integer", minimum: 1024, maximum: 262144 }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段五", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, anyOf: [{ required: ["id"] }, { required: ["ids"] }, { required: ["_e2e"] }], additionalProperties: false },
  },
  {
    name: "events_subscribe",
    description: "事件订阅（read 级 + 强制加密帧）：真参数 {topics:[notes.changed|editor.state|diag.stream],clientPubKeyB64}；diag.stream 为诊断决策行+异常计数聚合（去抖 2s、环上限 500），归维护（ops）层，未授 App 回 scope_denied 加密于 _e2e 内，中继不见 topics 与公钥；App 回 subscriptionId，事件以 clientPubKeyB64 封帧后入中继环形缓冲、由 events_poll 拉取。明文调用 App 回 e2e_required。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段五", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "events_unsubscribe",
    description: "取消事件订阅（read 级 + 强制加密帧）：真参数 {subscriptionId} 加密于 _e2e 内；App 停推并令中继 purge 该订阅环形缓冲。明文调用 App 回 e2e_required。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内，见 docs/MCP-BRIDGE-UPGRADE.md 阶段五", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "events_poll",
    description: "事件拉取（read 级，中继执行）：明文参数 {subscriptionId,afterSeq?（缺省 0）,waitMs?（缺省 0，钳 0..20000 长轮询）}；回 afterSeq 之后至多 100 件密文事件 {seq,ts,sealed} 与 {dropped,nextSeq,serverTs}，nextSeq 为下一轮 afterSeq 游标（末件 seq、无新事件时为 afterSeq）；未知 subscriptionId 回空事件不报错。App 离线时亦可拉已缓冲事件。",
    inputSchema: {
      type: "object",
      properties: {
        subscriptionId: { type: "string", minLength: 1, maxLength: 256 },
        afterSeq: { type: "integer", minimum: 0 },
        waitMs: { type: "integer", minimum: 0, maximum: 20000 },
      },
      required: ["subscriptionId"],
      additionalProperties: false,
    },
  },
  {
    name: "diag_stream_snapshot",
    description: "诊断聚合快照（需 ops 维护层）：参数 {limit?（1..200，缺省 100）}；回 diag.stream 同一聚合环最近决策行 {entries,ringCount,ringCap,anomalyCounts:{warn,error},droppedDiag}。诊断可能含笔记标题/标识，未授 ops 回 scope_denied；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { limit: { type: "integer", minimum: 1, maximum: 200 }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, additionalProperties: false },
  },
  {
    name: "live_style_check",
    description: "岛面样式三面自检（需 ops 维护层，宿主专属）：无参数；回 {verdict:consistent|fallback|mismatch,effective,keychain,keychainOk,liveStyle,liveOk,sessions,fallenBack}，判生效规格/共享钥匙串（小组件面）/在飞实况（灵动岛锁屏面）逐值一致与回落内建；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, additionalProperties: false },
  },
  {
    name: "queue_list",
    description: "指令队列状态（read 级，中继执行）：回离线排队条目摘要 {queueId,tool,status:pending|done|failed|expired|dead,enqueuedAt,expiresAt,executedAt?} 与计数；不含参数与结果明文。入队方式：任意工具调用 arguments 带 _queue:true（或 {ttlMs}），App 离线时入队回 {queued,queueId,expiresAt}，在线时照常即时执行。",
    inputSchema: { type: "object", properties: {}, additionalProperties: false },
  },
  {
    name: "queue_result",
    description: "拉取排队指令结果（read 级，中继执行）：参数 {queueId}；回 {queueId,tool,status,result?/error?}，result 为 App 原回包（加密帧工具仍为密文帧）。未知 queueId 回 queue_not_found。",
    inputSchema: {
      type: "object",
      properties: {
        queueId: { type: "string", minLength: 1, maxLength: 128 },
      },
      required: ["queueId"],
      additionalProperties: false,
    },
  },
  {
    name: "plugins_list",
    description: "插件盘点（read 级，宿主专属插件不可声明）：回已安装全量 {id,name,version,enabled,unsigned,signed,tools,hasConfig,updateAvailable,commands,triggers,net{declared,granted,grantedEntries},ai{declaredModes,grantedModes,granted},grants{commands,triggers,net,ai}}（授权态只读，勾选不可远程代勾）、商店索引全量、计数与 updateCount（与扩展页同源）、索引新鲜度 index{state:loaded|not_loaded|loading|failed,count,updatedAtMs?}。首调可能 not_loaded 并触发后台拉取，次调即 loaded；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, additionalProperties: false },
  },
  {
    name: "plugin_config_get",
    description: "插件配置盘点（read 级，宿主专属插件不可声明）：参数 {pluginId}；回字段声明序 {key,type,label,required,hasValue,value,options?} 与 missingRequired。secret 只回 hasValue 布尔、value 恒 null，永不回明文；未安装回 plugin_not_found；可选 _e2e 加密帧。",
    inputSchema: {
      type: "object",
      properties: {
        pluginId: { type: "string", minLength: 1, maxLength: 128 },
        _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false },
      },
      required: ["pluginId"],
      additionalProperties: false,
    },
  },
  {
    name: "plugins_run",
    description: "远程运行已安装插件+结果回读（需 ops 维护层，宿主专属插件不可声明防套娃）：{pluginId,waitMs?（0..15000，缺省 0）} 启动回 {runId,pluginId,status:running|done,ok?,result?/code?,calls,ms}，waitMs 内完成同调回结果；{runId} 轮询回读（登记保留最近 20 次，未知回 plugin_run_not_found，未安装回 plugin_not_found）。被运行插件工具仍认其声明∩配对勾选逐项门、界面操控仍认第四层勾选+逐插件声明+运行时横幅+确认面免疫，本工具不绕权限；可选 _e2e 加密帧。",
    inputSchema: {
      type: "object",
      properties: {
        pluginId: { type: "string", minLength: 1, maxLength: 128 },
        runId: { type: "string", minLength: 1, maxLength: 128 },
        waitMs: { type: "integer", minimum: 0, maximum: 15000 },
        _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false },
      },
      additionalProperties: false,
    },
  },
  {
    name: "plugins_manage",
    description: "插件管理（需 ops 维护层 + 两段提交，宿主专属插件不可声明防套娃）：参数 {op:install|update|uninstall|set_enabled|config_set|set_current,pluginId,enabled?,values?,idempotencyKey,dryRun?,actionToken?}，先 dryRun=true 取 actionToken。install/update 仅商店索引件（sha256 对账+验签+全字段对账单源），首装无基线不算权限 diff（有效集仍声明∩配对勾选，net/ai/命令/触发/界面授权默认关不随装开启）；更新任一权限面变更回 plugin_permission_diff_confirmation_required、换钥回 plugin_key_change_confirmation_required，均须扩展页 UI 确认桥面不代确认；不在索引回 plugin_not_in_index、已装同版回 plugin_already_installed、降级回 plugin_downgrade_rejected、宿主门未满足回 plugin_host_gate_unmet。config_set 只认非密字段整批校验零写入（values 值 null=清除），secret 键在场整批拒 plugin_config_secret_ui_only（密钥只 UI 写入）。set_current 样式/主题插件设为当前（current 缺省 true，false 恢复该族默认；六族 theme/block/noteCard/card/export/icon 按声明分发、选择键单源状态共享，主题族 publish 小组件/岛/锁屏三面；停用件回 plugin_disabled、无样式声明回 plugin_not_style；不走 ui 第四层、不驱动确认面）。侧载/授权勾选/开发者模式不开放。",
    inputSchema: {
      type: "object",
      properties: {
        op: { type: "string", enum: ["install", "update", "uninstall", "set_enabled", "config_set", "set_current"] },
        pluginId: { type: "string", minLength: 1, maxLength: 128 },
        enabled: { type: "boolean" },
        current: { type: "boolean" },
        values: { type: "object" },
        idempotencyKey: { type: "string" },
        dryRun: { type: "boolean" },
        actionToken: { type: "string" },
        _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false },
      },
      required: ["op", "pluginId", "idempotencyKey"],
      additionalProperties: false,
    },
  },
  {
    name: "notes_update_meta",
    description: "改标题/置顶（需 write 能力位 + 端到端加密帧）：真参数 {memoId,title?,pinned?,expectedDocHash,idempotencyKey} 加密于 _e2e 内，至少一项；守卫同正文写（docHash 乐观并发、在席回 memo_busy、锁定回 note_locked、已软删拒绝），写前自动快照，回摘要+pre/postDocHash+snapshotId。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）；真参数 JSON 加密于 ct 内", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["_e2e"], additionalProperties: false },
  },
  {
    name: "backup_snapshots_list",
    description: "快照列表（需 ops 维护层，只读）：回 {snapshots:[{id,snapshotId,atMs,reason,memoCount,bytes,libraryHash,restorable}],count,restorableCount,retention:{maxCount:10,maxAgeDays:7}}，新→旧序；zip 缺失条目 restorable=false（恢复回 snapshot_not_found）。与 backup_restore_snapshot 闭环；备份 zip 导出/导入不开放（全库外发/覆盖须 UI 手势）。",
    inputSchema: { type: "object", properties: { _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, additionalProperties: false },
  },
  {
    name: "ui_drive_tap",
    description: "直达界面点按（需配对 ui 第四层勾选+运行时横幅+安全面免疫，宿主专属插件不可声明）：{x,y} 窗口坐标点按，命中 UIControl/无障碍按钮；安全面/alert 呈现回 ui_drive_safety_surface，无目标回 ui_drive_no_target，用户横幅停止后回 ui_drive_stopped；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { x: { type: "number" }, y: { type: "number" }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["x", "y"], additionalProperties: false },
  },
  {
    name: "ui_drive_scroll",
    description: "直达界面滚动（需 ui 层+横幅+安全面同门）：{dx?,dy?} 窗口中心命中链最近滚动面偏移钳制；回码同 ui_drive_tap；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { dx: { type: "number" }, dy: { type: "number" }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, additionalProperties: false },
  },
  {
    name: "ui_drive_input",
    description: "直达界面输入（需 ui 层+横幅+安全面同门）：{text} 插入第一响应者文本输入；无第一响应者回 ui_drive_no_target；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { text: { type: "string", maxLength: 10000 }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["text"], additionalProperties: false },
  },
  {
    name: "ui_drive_compose",
    description: "直达组字模拟半拟真（需 ui 层+横幅+安全面同门）：{steps:[{marked|commit|unmark|probe}]} 对第一响应者 UITextView 驱动 setMarkedText 序列，逐拍回 sel/marked/lag/caret；半拟真不等价真 IME；可选 _e2e 加密帧。",
    inputSchema: { type: "object", properties: { steps: { type: "array", maxItems: 800, items: { type: "object" } }, _e2e: { type: "object", description: "端到端加密帧 {v:1,epk,nonce,ct}（base64）", properties: { v: { type: "integer" }, epk: { type: "string" }, nonce: { type: "string" }, ct: { type: "string" } }, required: ["v", "epk", "nonce", "ct"], additionalProperties: false } }, required: ["steps"], additionalProperties: false },
  },
];
const TOOL_NAMES = new Set(TOOLS.map((t) => t.name));
const OPS_SCOPE_TOOLS = new Set(["ops_refresh", "notes_delete_permanent", "rescue_try_normal_start", "rescue_arm_safe_mode", "backup_restore_snapshot", "ops_command_issue", "ops_command_revoke", "rescue_clear_caches", "rescue_open_readonly", "diag_stream_snapshot", "plugins_run", "plugins_manage", "backup_snapshots_list", "live_style_check"]);
const WRITE_SCOPE_TOOLS = new Set([
  "settings_set_language", "settings_set_toggle", "settings_clear_weather_key",
  "notes_soft_delete", "notes_restore_deleted",
  "editor_delete_block", "editor_move_block",
  "editor_open", "editor_focus_block", "editor_save_now",
  "notes_create", "editor_insert_block", "editor_update_block",
  "editor_set_block_type", "notes_batch", "notes_update_meta",
]);
const UITEST_SCOPE_TOOLS = new Set([
  "uitest_list_surfaces", "uitest_run", "uitest_get_result", "uitest_measure",
]);
const UI_SCOPE_TOOLS = new Set([
  "ui_drive_tap", "ui_drive_scroll",
  "ui_drive_input", "ui_drive_compose",
]);
const RELAY_TOOLS = new Set(["ops_get_sources", "events_poll", "queue_list", "queue_result"]);
// 工具所需 scope 单点判定（观察登记处置）：
// tools/call 受理门与 tools/list 可见性共用此
// 判定，清单与受理口径不分叉。null = read 级
// （read 恒授）；scenarios_run 逐景声明制、
// 中继无逐景声明表，同归 null 转发由 App 分
// 发器裁定，清单里对已配对者可见。
function requiredScope(name) {
  if (OPS_SCOPE_TOOLS.has(name) || UITEST_SCOPE_TOOLS.has(name)) {
    return "ops";
  }
  if (WRITE_SCOPE_TOOLS.has(name)) return "write";
  if (UI_SCOPE_TOOLS.has(name)) return "ui";
  return null;
}
// 阶段五事件形态校验：subscriptionId 非空有界
// 串；sealed 对中继不透明——非空串或非空普通对
// 象（封帧形态由 App/客户端契约定，中继只验有
// 界不解析），序列化超限拒入环防存储膨胀。
function isValidSubscriptionId(v) {
  return typeof v === "string" && v.length >= 1
    && v.length <= EVENT_SUBSCRIPTION_ID_MAX;
}
function isValidSealed(v) {
  if (typeof v === "string") {
    return v.length >= 1 && v.length <= EVENT_SEALED_MAX_CHARS;
  }
  if (!v || typeof v !== "object" || Array.isArray(v)) return false;
  try {
    const s = JSON.stringify(v);
    return s.length > 2 && s.length <= EVENT_SEALED_MAX_CHARS;
  } catch {
    return false;
  }
}

const OPS_SOURCES = [
  ["worker", "https://moment-ops.overtrees.workers.dev/ops.json"],
  ["github", "https://overtrees.github.io/moment-ops/ops.json"],
];

// ---------- 通用小工具 ----------

function b64encode(bytes) {
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
}
function b64decode(str) {
  const s = atob(str.replace(/-/g, "+").replace(/_/g, "/"));
  const out = new Uint8Array(s.length);
  for (let i = 0; i < s.length; i++) out[i] = s.charCodeAt(i);
  return out;
}
function b64urlEncode(bytes) {
  return b64encode(bytes).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
async function sha256hex(data) {
  const buf = typeof data === "string" ? new TextEncoder().encode(data) : data;
  const digest = await crypto.subtle.digest("SHA-256", buf);
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}
// 等长十六进制串常时比对（令牌哈希校验用，避免
// 逐字短路的时序侧信道；长度不等直接判否）。
function hashEqualHex(a, b) {
  if (typeof a !== "string" || typeof b !== "string"
      || a.length !== b.length || a.length === 0) {
    return false;
  }
  let diff = 0;
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}
// 签发/轮换恢复令牌：32B 随机，明文只经 welcome
// 一帧下发；record 只落 sha256 哈希与到期时刻。
async function issueResumeToken(rec) {
  const bytes = new Uint8Array(32);
  crypto.getRandomValues(bytes);
  const token = b64urlEncode(bytes);
  rec.resumeTokenHash = await sha256hex(token);
  rec.resumeExpMs = Date.now() + RESUME_TTL_MS;
  return token;
}
async function manifestHash() {
  const names = TOOLS.map((t) => t.name).sort().join(",");
  return sha256hex(PROTOCOL_PREFERRED + "|" + names);
}
function fingerprintOf(pubKeyBytes) {
  return sha256hex(pubKeyBytes).then((hex) =>
    hex.slice(0, 16).toUpperCase().replace(/(.{4})(?=.)/g, "$1 "));
}
function jsonResponse(obj, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { "Content-Type": "application/json", ...extraHeaders },
  });
}
function toolErrorResult(code, message, retryable = false) {
  return {
    content: [
      {
        type: "text",
        text: JSON.stringify({ code, message, retryable }),
      },
    ],
    isError: true,
  };
}
function toolOkResult(payload) {
  return { content: [{ type: "text", text: JSON.stringify(payload) }], isError: false };
}
function rpcError(id, code, message, dataCode) {
  const err = { code, message };
  if (dataCode) err.data = { code: dataCode };
  return { jsonrpc: "2.0", id: id ?? null, error: err };
}
// DER（X9.62）ECDSA 签名 → raw r||s（WebCrypto 口径）。
function derToRaw(sig) {
  if (sig.length === 64) return sig;
  if (sig[0] !== 0x30) throw new Error("bad signature encoding");
  let off = 2;
  if (sig[1] & 0x80) off += sig[1] & 0x7f;
  const readInt = () => {
    if (sig[off] !== 0x02) throw new Error("bad der int");
    const len = sig[off + 1];
    let v = sig.slice(off + 2, off + 2 + len);
    off += 2 + len;
    while (v.length > 32 && v[0] === 0) v = v.slice(1);
    const out = new Uint8Array(32);
    out.set(v, 32 - v.length);
    return out;
  };
  const r = readInt();
  const s = readInt();
  const raw = new Uint8Array(64);
  raw.set(r, 0);
  raw.set(s, 32);
  return raw;
}
function sanitizeOps(obj) {
  if (!obj || typeof obj !== "object") return null;
  const set = { version: 1, disableSteps: [], forceSafeMode: false };
  if (Number.isInteger(obj.version)) set.version = obj.version;
  if (Array.isArray(obj.disableSteps)) {
    set.disableSteps = obj.disableSteps.filter((x) => typeof x === "string");
  }
  if (typeof obj.forceSafeMode === "boolean") set.forceSafeMode = obj.forceSafeMode;
  return set;
}
function opsCanonical(set) {
  return JSON.stringify({
    version: set.version,
    disableSteps: set.disableSteps,
    forceSafeMode: set.forceSafeMode,
  });
}
function escapeHtml(s) {
  return String(s).replace(/[&<>"']/g, (c) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  }[c]));
}

// ---------- Durable Object：一配对一室 ----------

export class BridgeRoom {
  constructor(state, env) {
    this.state = state;
    this.env = env;
    this.pending = new Map(); // relayId -> {resolve, timer}
    this.seq = 0;
    this.rate = { windowStart: 0, count: 0 };
    this.eventLock = Promise.resolve(); // 事件环读改写串行链
  }

  async record() {
    return (await this.state.storage.get("pairing")) || null;
  }
  async saveRecord(rec) {
    await this.state.storage.put("pairing", rec);
  }

  // 选连接口径（fix_bridge_stability）：只认
  // authed 且未僵尸（lastSeenAt 在 STALE 窗内）的
  // socket，多条并存时取 epoch 最大（最近认证）、
  // 同 epoch 取 lastSeenAt 最新——旧实现取「第一
  // 个 authed」会把请求持续喂给先到的僵尸连接。
  deviceSocket() {
    const now = Date.now();
    let best = null;
    let bestAtt = null;
    for (const ws of this.state.getWebSockets("device")) {
      const att = ws.deserializeAttachment() || {};
      if (!att.authed) continue;
      if (now - (att.lastSeenAt || 0) > STALE_SOCKET_MS) continue;
      if (!best
          || (att.epoch || 0) > (bestAtt.epoch || 0)
          || ((att.epoch || 0) === (bestAtt.epoch || 0)
              && (att.lastSeenAt || 0) > (bestAtt.lastSeenAt || 0))) {
        best = ws;
        bestAtt = att;
      }
    }
    return best;
  }

  // 僵尸回收闹钟：把下一次检查定在最近一条连接的
  // 僵尸时刻 +1s；alarm 到点逐条关僵尸并续定。
  async ensureAlarm(fromMs) {
    const deadline = (fromMs || Date.now()) + STALE_SOCKET_MS + 1000;
    if (deadline > (this.alarmFor || 0)) {
      this.alarmFor = deadline;
      await this.state.storage.setAlarm(deadline);
    }
  }

  async alarm() {
    const now = Date.now();
    let next = Infinity;
    for (const ws of this.state.getWebSockets("device")) {
      const att = ws.deserializeAttachment() || {};
      const born = att.authed ? (att.lastSeenAt || 0)
                               : (att.connectedAt || now);
      const staleAt = born + STALE_SOCKET_MS;
      if (now > staleAt) {
        this.failPendingFor(ws);
        try { ws.close(4000, att.authed ? "stale_socket" : "auth_timeout"); }
        catch { /* noop */ }
      } else {
        next = Math.min(next, staleAt);
      }
    }
    this.alarmFor = 0;
    if (next !== Infinity) {
      this.alarmFor = next + 1000;
      await this.state.storage.setAlarm(this.alarmFor);
    }
  }

  // 只失败挂在指定 socket 上的在飞请求（按连接打
  // 标，fix_bridge_stability）：旧实现任一 authed
  // socket 关闭即冲掉全室 pending，新连接在飞的
  // 调用会被旧连接的迟到 close 误杀。
  failPendingFor(ws) {
    for (const [id, entry] of this.pending) {
      if (entry.ws === ws) {
        this.pending.delete(id);
        clearTimeout(entry.timer);
        entry.resolve(null);
      }
    }
  }

  async fetch(request) {
    const url = new URL(request.url);
    const path = url.pathname;
    if (request.headers.get("Upgrade") === "websocket") {
      return this.handleConnect(request, url);
    }
    const body = request.method === "POST" ? await request.json().catch(() => ({})) : {};
    switch (path) {
      // 路径口径（2026-11-27 定案）：Worker 转发 URL 为
      // https://room/<path>，pathname 不含 /room 前缀
      // （room 是主机名）——本表与转发侧逐字对齐，
      // 曾因多写 /room 前缀全量落 default 404
      // not_found、配对首跑即败，勿再加前缀。
      case "/pair-start": return this.pairStart(body);
      case "/pair-status": return this.pairStatus(url);
      case "/pair-confirm": return this.pairConfirm(body);
      case "/revoke": return this.revoke(body, request);
      case "/mcp": return this.mcp(body);
      default: return jsonResponse({ error: "not_found" }, 404);
    }
  }

  // ----- 配对 -----

  async pairStart(body) {
    const { pairingId, pubKeyB64, fingerprint, label, scopes, e2ePubKeyB64 } = body || {};
    if (!pairingId || !pubKeyB64 || !fingerprint) {
      return jsonResponse({ error: "bad_request" }, 400);
    }
    const existing = await this.record();
    if (existing && existing.state === "paired") {
      return jsonResponse({ error: "already_paired" }, 409);
    }
    // pending 不可覆盖（观察登记处置）：未过期
    // pending 在位时，异身份（pairingId/公钥/
    // 指纹任一不同）的 pair-start 一律拒绝
    // （409 pairing_pending），防知 pairingId 者
    // 在用户确认前换掉待确认公钥；不做排队——
    // 配对无排队消费方，拒绝即 fail-closed，
    // 等原 pending 过期（10 分钟）或确认落定
    // 后再开。同身份重试视为幂等重发：回原
    // pending 与原到期时刻、不重置记录（网络
    // 重试不丢已开的确认窗，requestedScopes/
    // label 以首发为准）。已过期 pending 与
    // revoked 记录可被新 start 覆盖（重新配
    // 对路，确认仍须指纹逐字命中）。
    if (existing && existing.state === "pending"
        && Date.now() <= existing.expiresAt) {
      if (existing.pairingId === pairingId
          && existing.pubKeyB64 === pubKeyB64
          && existing.fingerprint === fingerprint) {
        return jsonResponse(
          { state: "pending", expiresAt: existing.expiresAt });
      }
      return jsonResponse({ error: "pairing_pending" }, 409);
    }
    let pubKeyBytes;
    try {
      pubKeyBytes = b64decode(pubKeyB64);
    } catch {
      return jsonResponse({ error: "bad_pubkey" }, 400);
    }
    const fp = await fingerprintOf(pubKeyBytes);
    if (fp !== fingerprint) {
      return jsonResponse({ error: "fingerprint_mismatch" }, 400);
    }
    const now = Date.now();
    await this.saveRecord({
      pairingId,
      pubKeyB64,
      fingerprint,
      label: typeof label === "string" ? label.slice(0, 64) : "",
      requestedScopes: Array.isArray(scopes) ? scopes : ["read"],
      // 设备 E2E 公钥（阶段三）：只存公钥，confirm
      // 回带客户端封帧；旧 App 不带此键存空串。
      e2ePubKeyB64: typeof e2ePubKeyB64 === "string" ? e2ePubKeyB64.slice(0, 256) : "",
      scopes: [],
      clientKeyHash: "",
      state: "pending",
      createdAt: now,
      expiresAt: now + PAIRING_TTL_MS,
      pairedAt: 0,
      lastSeenAt: 0,
      epoch: 0,
      calls: 0,
      resumeTokenHash: "",
      resumeExpMs: 0,
    });
    return jsonResponse({ state: "pending", expiresAt: now + PAIRING_TTL_MS });
  }

  async pairStatus(url) {
    const rec = await this.record();
    if (!rec) return jsonResponse({ state: "unknown" }, 404);
    if (rec.state === "pending" && Date.now() > rec.expiresAt) {
      rec.state = "expired";
      await this.saveRecord(rec);
    }
    const out = { state: rec.state, expiresAt: rec.expiresAt };
    if (rec.state === "paired") {
      out.scopes = rec.scopes;
      out.pairedAt = rec.pairedAt;
      out.e2ePubKeyB64 = rec.e2ePubKeyB64 || "";
    }
    return jsonResponse(out);
  }

  async pairConfirm(body) {
    const { fingerprint, scopes } = body || {};
    const rec = await this.record();
    if (!rec) return jsonResponse({ error: "no_pairing" }, 404);
    if (rec.state === "revoked") return jsonResponse({ error: "revoked" }, 403);
    if (rec.state === "paired") return jsonResponse({ error: "already_paired" }, 409);
    if (rec.state !== "pending") return jsonResponse({ error: "not_pending" }, 409);
    if (Date.now() > rec.expiresAt) {
      rec.state = "expired";
      await this.saveRecord(rec);
      return jsonResponse({ error: "expired" }, 410);
    }
    if (fingerprint !== rec.fingerprint) {
      return jsonResponse({ error: "fingerprint_mismatch" }, 400);
    }
    const granted = ["read"];
    if (Array.isArray(scopes)) {
      if (scopes.includes("write")) granted.push("write");
      if (scopes.includes("ops")) granted.push("ops");
      if (scopes.includes("ui")) granted.push("ui");
      if (scopes.includes("notify")) granted.push("notify");
    }
    const secretBytes = new Uint8Array(32);
    crypto.getRandomValues(secretBytes);
    const secret = b64urlEncode(secretBytes);
    rec.clientKeyHash = await sha256hex(secret);
    rec.scopes = granted;
    rec.state = "paired";
    rec.pairedAt = Date.now();
    await this.saveRecord(rec);
    const clientKey = "mb1." + rec.pairingId + "." + secret;
    return jsonResponse({ clientKey, scopes: granted, fingerprint: rec.fingerprint, e2ePubKeyB64: rec.e2ePubKeyB64 || "", e2eVersion: 1 });
  }

  async revoke(body, request) {
    const rec = await this.record();
    if (!rec) return jsonResponse({ error: "no_pairing" }, 404);
    // 授权路径二选一：客户端凭据（Bearer）或设备签名
    // （X-Device-Signature 对 pairingId 的签名字节）。
    let ok = false;
    const auth = request.headers.get("Authorization") || "";
    if (auth.startsWith("Bearer mb1.")) {
      const secret = auth.slice("Bearer mb1.".length).split(".").slice(1).join(".");
      // secret 哈希恒时比对（观察登记处置，与
      // resume 令牌同口径 hashEqualHex，不走
      // === 逐字短路）。
      if (secret && hashEqualHex(
        await sha256hex(secret), rec.clientKeyHash)) ok = true;
    }
    const devSig = request.headers.get("X-Device-Signature");
    if (!ok && devSig) {
      ok = await this.verifyDeviceSignature(
        rec, new TextEncoder().encode("revoke:" + rec.pairingId), devSig);
    }
    if (!ok) return jsonResponse({ error: "unauthorized" }, 401);
    rec.state = "revoked";
    // 吊销同步清恢复令牌：已下发的令牌立即失效，
    // 不留「吊销后仍可恢复会话」的尾巴。
    rec.resumeTokenHash = "";
    rec.resumeExpMs = 0;
    await this.saveRecord(rec);
    // 吊销同步清指令队列：排队指令不跨配对
    // 存活（参数含加密帧亦不留）。
    await this.state.storage.delete("queue");
    const ws = this.deviceSocket();
    if (ws) {
      try {
        ws.send(JSON.stringify({ "moment.control": "revoke-notice" }));
        ws.close(4001, "revoked");
      } catch { /* 已断开 */ }
    }
    return jsonResponse({ state: "revoked" });
  }

  async verifyDeviceSignature(rec, messageBytes, sigB64) {
    try {
      const key = await crypto.subtle.importKey(
        "raw", b64decode(rec.pubKeyB64),
        { name: "ECDSA", namedCurve: "P-256" }, false, ["verify"]);
      const raw = derToRaw(b64decode(sigB64));
      return await crypto.subtle.verify(
        { name: "ECDSA", hash: "SHA-256" }, key, raw, messageBytes);
    } catch {
      return false;
    }
  }

  // ----- 设备连接（WSS） -----

  handleConnect(request, url) {
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    const nonceBytes = new Uint8Array(32);
    crypto.getRandomValues(nonceBytes);
    const nonce = b64encode(nonceBytes);
    this.state.acceptWebSocket(server, ["device"]);
    server.serializeAttachment({
      authed: false,
      nonce,
      pairingId: url.searchParams.get("pid") || "",
      connectedAt: Date.now(),
    });
    server.send(JSON.stringify({ "moment.control": "challenge", nonce }));
    return new Response(null, { status: 101, webSocket: client });
  }

  // 认证收口（挑战应答与会话恢复共用）：顶替旧
  // 连接、epoch+1、轮换恢复令牌、置 att 并回
  // welcome。welcome 先发、record 落盘随后——
  // epoch/令牌哈希的持久化移出 welcome 关键路径
  // （fix_bridge_reconnect_flow R1：恢复路径的存
  // 储成本只剩命中校验的那一次读）。
  async completeAuth(ws, att, rec) {
    // 单活连接：新连接顶旧连接；挂在旧连接上
    // 的在飞请求立即失败（不等其自身超时）。
    for (const other of this.state.getWebSockets("device")) {
      if (other !== ws) {
        const oa = other.deserializeAttachment() || {};
        if (oa.authed) {
          this.failPendingFor(other);
          try { other.close(4002, "superseded"); } catch { /* noop */ }
        }
      }
    }
    rec.epoch = (rec.epoch || 0) + 1;
    rec.lastSeenAt = Date.now();
    const resumeToken = await issueResumeToken(rec);
    att.authed = true;
    att.epoch = rec.epoch;
    att.lastSeenAt = Date.now();
    att.nonce = "";
    ws.serializeAttachment(att);
    ws.send(JSON.stringify({
      "moment.control": "welcome",
      appSessionId: "s" + rec.epoch + "-" + Date.now().toString(36),
      scopes: rec.scopes,
      resumeToken,
      resumeExpMs: rec.resumeExpMs,
    }));
    await this.saveRecord(rec);
    await this.ensureAlarm(att.lastSeenAt);
    // 档3：回前台连接落定即下发离线队列（不
    // 阻塞 welcome 关键路径，单飞闸内顺序执行）。
    this.drainQueue(ws).catch(() => {});
  }

  async webSocketMessage(ws, message) {
    const rawText = typeof message === "string"
      ? message : new TextDecoder().decode(message);
    if (new TextEncoder().encode(rawText).length
        > MAX_FRAME_BYTES) {
      // 超帧不静默丢：能取 id 时以
      // frame_too_large 结清等待者。
      const m = rawText.slice(0, 4096)
        .match(/"id"\s*:\s*"([^"]+)"/);
      if (m) {
        const entry = this.pending.get(m[1]);
        if (entry) {
          this.pending.delete(m[1]);
          clearTimeout(entry.timer);
          entry.resolve({ jsonrpc: "2.0", id: m[1],
            error: { code: -32000,
              message: "frame exceeds "
                + MAX_FRAME_BYTES + " bytes",
              data: { code: "frame_too_large" } } });
        }
      }
      return;
    }
    let msg;
    try {
      msg = JSON.parse(typeof message === "string" ? message : new TextDecoder().decode(message));
    } catch {
      return;
    }
    const att = ws.deserializeAttachment() || {};
    // 逐 socket 新鲜度（fix_bridge_stability）：
    // 任一入站帧刷新本连接 lastSeenAt（≥5s 才回写
    // attachment 防抖），deviceSocket 的僵尸判定与
    // alarm 回收都以此为准，不再靠全室共享的
    // rec.lastSeenAt（多连接并存时会互相掩盖）。
    if (att.authed) {
      const nowMs = Date.now();
      if (nowMs - (att.lastSeenAt || 0) >= 5000) {
        att.lastSeenAt = nowMs;
        ws.serializeAttachment(att);
        await this.ensureAlarm(nowMs);
      }
    }
    const control = msg["moment.control"];
    if (control) {
      if (control === "challenge_response") {
        const rec = await this.record();
        if (!rec || rec.state !== "paired") {
          try { ws.close(4003, "pairing_required"); } catch { /* noop */ }
          return;
        }
        if (att.pairingId && att.pairingId !== rec.pairingId) {
          try { ws.close(4003, "pairing_mismatch"); } catch { /* noop */ }
          return;
        }
        const okSig = await this.verifyDeviceSignature(
          rec, b64decode(att.nonce || ""), msg.signature || "");
        if (!okSig) {
          try { ws.close(4003, "unauthorized"); } catch { /* noop */ }
          return;
        }
        await this.completeAuth(ws, att, rec);
        return;
      }
      if (control === "resume") {
        // 会话恢复（fix_bridge_reconnect_flow
        // R1）：连接后首帧呈递令牌，校验 = 一次
        // record 读 + 哈希常时比对。命中直达
        // welcome（completeAuth 内轮换新令牌、
        // 旧令牌随即失效）；未命中/过期/已吊销
        // 回 resume_rejected，App 持留的
        // challenge 随即走全量路径（无感回退）。
        if (att.authed) return;
        const rec = await this.record();
        const token = typeof msg.token === "string"
          ? msg.token : "";
        let hit = false;
        if (rec && rec.state === "paired"
            && (!att.pairingId
                || att.pairingId === rec.pairingId)
            && rec.resumeTokenHash
            && (rec.resumeExpMs || 0) > Date.now()
            && token) {
          hit = hashEqualHex(
            await sha256hex(token), rec.resumeTokenHash);
        }
        if (!hit) {
          try {
            ws.send(JSON.stringify({
              "moment.control": "resume_rejected",
            }));
          } catch { /* noop */ }
          return;
        }
        await this.completeAuth(ws, att, rec);
        return;
      }
      if (control === "ping") {
        // ping 查 authed（观察登记处置）：未认证
        // 连接不回 pong——pong 是已认证会话的心
        // 跳应答，未认证探活不给在线信号、也不
        // 刷新新鲜度（入口刷新段本就只认
        // authed）。不关连接：同一连接随后仍可
        // 走 challenge_response/resume 完成认证
        // （早发 ping 的客户端不被误杀），未认
        // 证连接的回收仍归 alarm auth_timeout。
        if (!att.authed) return;
        // R2：pong 立即回，不再夹 record 读+写。
        // 新鲜度已由逐 socket attachment 承担
        // （本函数入口的刷新段），rec.lastSeenAt
        // 全仓无读方（选连/alarm 均读 att），其
        // 更新收敛到 completeAuth 一处低频写。
        try { ws.send(JSON.stringify({ "moment.control": "pong" })); } catch { /* noop */ }
        return;
      }
      if (control === "event" || control === "event_purge") {
        // 阶段五事件入环/purge：须 authed，未认证
        // 静默丢弃（不回帧、不落存储、不给存在性
        // 信号）；形态非法同样静默丢弃。sealed 不
        // 解析、ts 由服务端打。
        if (!att.authed) return;
        try {
          if (control === "event") await this.appendEvent(msg);
          else await this.purgeEvents(msg);
        } catch { /* 存储失败静默丢帧，不断连 */ }
        return;
      }
      // presence / incident_hint 等：只作在线信
      // 号，不落存储、不转发（R2 同口径删存储
      // 往返；在线时刻由入口的 att 刷新段承担）。
      return;
    }
    // JSON-RPC 响应（设备 → 中继）：按 id 回配等待者。
    if (att.authed && msg && (msg.result !== undefined || msg.error !== undefined)
        && typeof msg.id === "string") {
      const entry = this.pending.get(msg.id);
      if (entry) {
        this.pending.delete(msg.id);
        clearTimeout(entry.timer);
        entry.resolve(msg);
      }
    }
  }

  async webSocketClose(ws) {
    // 只结清挂在本连接上的在飞请求（见
    // failPendingFor 的按连接打标）。
    this.failPendingFor(ws);
  }

  async webSocketError(ws) {
    // 异常断链（无 close 握手）与 close 同处置：
    // 旧实现无此处理器，错误断链的在飞请求只能
    // 干等各自超时。
    this.failPendingFor(ws);
    try { ws.close(4000, "socket_error"); } catch { /* noop */ }
  }

  // 事件环读改写串行化：event 帧连发时逐帧
  // get→改→put 若交错会互相覆盖（丢事件/
  // dropped 计数错），以 promise 链串行 append
  // 与 purge；poll 只读不入链（长轮询不得堵入环）。
  async withEventLock(fn) {
    const prev = this.eventLock;
    let release;
    this.eventLock = new Promise((r) => { release = r; });
    await prev;
    try {
      return await fn();
    } finally {
      release();
    }
  }

  // event 控制帧入环：seq 须为 ≥1 整数且严格大
  // 于已收最大 seq（重复/倒退丢弃）；环上限
  // EVENT_RING_MAX，超限丢最旧并 dropped++；
  // ring.nextSeq 记已收最大 seq（= 下一轮 poll
  // 的 afterSeq 游标口径，见 eventsPoll）。
  async appendEvent(msg) {
    const { subscriptionId, seq, sealed } = msg || {};
    if (!isValidSubscriptionId(subscriptionId)
        || !Number.isInteger(seq) || seq < 1
        || !isValidSealed(sealed)) {
      return;
    }
    await this.withEventLock(async () => {
      const key = "events:" + subscriptionId;
      const stored = await this.state.storage.get(key);
      const ring = (stored && typeof stored === "object"
          && Array.isArray(stored.events))
        ? stored
        : { events: [], dropped: 0, nextSeq: 0 };
      if (!Number.isInteger(ring.dropped) || ring.dropped < 0) {
        ring.dropped = 0;
      }
      const lastSeq = ring.events.length
        ? (ring.events[ring.events.length - 1].seq || 0) : 0;
      const seenMax = Math.max(
        Number.isInteger(ring.nextSeq) ? ring.nextSeq : 0, lastSeq);
      if (seq <= seenMax) return; // 重复/倒退
      ring.events.push({ seq, ts: Date.now(), sealed });
      while (ring.events.length > EVENT_RING_MAX) {
        ring.events.shift();
        ring.dropped += 1;
      }
      ring.nextSeq = seq;
      await this.state.storage.put(key, ring);
    });
  }

  async purgeEvents(msg) {
    const { subscriptionId } = msg || {};
    if (!isValidSubscriptionId(subscriptionId)) return;
    await this.withEventLock(async () => {
      await this.state.storage.delete("events:" + subscriptionId);
    });
  }

  // ----- 助手面 MCP -----

  async mcp(body) {
    const { secret, rpcText } = body || {};
    const rec = await this.record();
    if (!rec) {
      return jsonResponse(rpcError(null, -32001, "pairing not found", "pairing_required"), 401);
    }
    if (rec.state === "revoked") {
      return jsonResponse(rpcError(null, -32001, "pairing revoked", "revoked"), 401);
    }
    // secret 哈希恒时比对（观察登记处置，同
    // revoke/resume 口径）。
    if (rec.state !== "paired" || !secret
        || !hashEqualHex(
          await sha256hex(secret), rec.clientKeyHash)) {
      return jsonResponse(rpcError(null, -32001, "unauthorized", "unauthorized"), 401);
    }
    let rpc;
    try {
      rpc = JSON.parse(rpcText);
    } catch {
      return jsonResponse(rpcError(null, -32700, "parse error"), 400);
    }
    const isNotification = rpc.id === undefined;
    const sessionHeaders = { "Mcp-Session-Id": "mb-" + rec.pairingId.slice(0, 8) };
    const method = rpc.method || "";
    if (method === "initialize") {
      const asked = rpc.params && rpc.params.protocolVersion;
      const version = PROTOCOL_SUPPORTED.includes(asked) ? asked : PROTOCOL_PREFERRED;
      return jsonResponse({
        jsonrpc: "2.0",
        id: rpc.id,
        result: {
          protocolVersion: version,
          capabilities: { tools: {} },
          serverInfo: { name: "moment-bridge", version: RELAY_VERSION },
        },
      }, 200, sessionHeaders);
    }
    if (isNotification) {
      return new Response(null, { status: 202 });
    }
    if (method === "ping") {
      return jsonResponse({ jsonrpc: "2.0", id: rpc.id, result: {} }, 200, sessionHeaders);
    }
    if (method === "tools/list") {
      // 清单按 scope 过滤（观察登记处置）：只
      // 列本配对实际可调的工具，与 tools/call
      // 受理门共用 requiredScope 判定——未授层
      // 工具不现形（旧口径全量列出、调时才
      // scope_denied）。manifestHash 仍按全量
      // TOOLS 表计（设备侧对账口径不变）。
      const visible = TOOLS.filter((t) => {
        const need = requiredScope(t.name);
        return !need || rec.scopes.includes(need);
      });
      return jsonResponse({
        jsonrpc: "2.0",
        id: rpc.id,
        result: { tools: visible },
      }, 200, sessionHeaders);
    }
    if (method === "tools/call") {
      const name = rpc.params && rpc.params.name;
      let args = (rpc.params && rpc.params.arguments) || {};
      if (!TOOL_NAMES.has(name)) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult("unknown_tool", "tool not in manifest: " + name),
        }, 200, sessionHeaders);
      }
      // scope 门先于限速（观察登记处置）：被拒
      // 请求不耗配额——旧口径限速计数在 scope
      // 门之前，scope_denied 也吃窗口，被拒刷
      // 量可把合法调用挤进 rate_limited。现口
      // 径：unknown_tool 与 scope_denied 均在
      // 计数前返回，只有过门（将转发/中继执
      // 行）的调用计数；配额耗尽时未授层调用
      // 仍回 scope_denied 而非 rate_limited。
      const need = requiredScope(name);
      if (need && !rec.scopes.includes(need)) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult(
            "scope_denied",
            "tool requires " + need + " scope: " + name),
        }, 200, sessionHeaders);
      }
      // 限速（按 pairing 的滚动窗口，仅过
      // scope 门的 tools/call 计数）。
      const now = Date.now();
      if (now - this.rate.windowStart > RATE_WINDOW_MS) {
        this.rate = { windowStart: now, count: 0 };
      }
      this.rate.count += 1;
      if (this.rate.count > RATE_MAX_CALLS) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult("rate_limited", "relay rate limit", true),
        }, 200, sessionHeaders);
      }
      rec.calls = (rec.calls || 0) + 1;
      rec.lastSeenAt = rec.lastSeenAt || 0;
      await this.saveRecord(rec);
      if (RELAY_TOOLS.has(name)) {
        const result = name === "events_poll"
          ? await this.eventsPoll(args)
          : name === "queue_list"
            ? await this.queueList()
            : name === "queue_result"
              ? await this.queueResult(args)
              : await this.opsGetSources();
        return jsonResponse({ jsonrpc: "2.0", id: rpc.id, result }, 200, sessionHeaders);
      }
      let ws = this.deviceSocket();
      if (!ws) {
        // 等设备短窗（fix_bridge_stability）：设
        // 备常在调用到达的同一秒内重连落地（前台
        // 探活/退避到点），立即判离线会把这类调用
        // 全数误杀；轮询至多 WAIT_DEVICE_MS，落
        // 地即照常转发，窗尽仍无才回 app_offline。
        const deadline = Date.now() + WAIT_DEVICE_MS;
        while (!ws && Date.now() < deadline) {
          await new Promise((r) => setTimeout(r, WAIT_POLL_MS));
          ws = this.deviceSocket();
        }
      }
      if (!ws) {
        // 档3 入队：带 _queue 标记离线入队（参
        // 数含加密帧原样存），无标记维持
        // app_offline 诚实回，不假装已执行。
        if (args && args._queue) {
          const result = await this.enqueueCall(
            name, args, args._queue);
          return jsonResponse(
            { jsonrpc: "2.0", id: rpc.id, result },
            200, sessionHeaders);
        }
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult("app_offline", "no live device connection", true),
        }, 200, sessionHeaders);
      }
      // 在线即时执行：_queue 标记不进设备帧。
      if (args && args._queue) {
        const clean = { ...args };
        delete clean._queue;
        args = clean;
      }
      const relayId = "r" + (++this.seq) + "-" + Date.now().toString(36);
      const timeout = (WRITE_SCOPE_TOOLS.has(name) || name === "notes_delete_permanent" || name === "rescue_try_normal_start" || name === "backup_restore_snapshot")
        ? WRITE_TIMEOUT_MS
        : OPS_SCOPE_TOOLS.has(name) ? CONTROL_TIMEOUT_MS : READ_TIMEOUT_MS;
      const deviceRpc = { jsonrpc: "2.0", id: relayId, method: "tools/call", params: { name, arguments: args } };
      const deviceText = JSON.stringify(deviceRpc);
      if (new TextEncoder().encode(deviceText).length
          > MAX_FRAME_BYTES) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult("frame_too_large",
            "frame exceeds " + MAX_FRAME_BYTES + " bytes"),
        }, 200, sessionHeaders);
      }
      const response = await new Promise((resolve) => {
        const timer = setTimeout(() => {
          this.pending.delete(relayId);
          resolve(null);
        }, timeout);
        this.pending.set(relayId, { resolve, timer, ws });
        try {
          ws.send(deviceText);
        } catch {
          clearTimeout(timer);
          this.pending.delete(relayId);
          resolve(null);
        }
      });
      if (!response) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult("app_offline", "device did not answer in time", true),
        }, 200, sessionHeaders);
      }
      if (response.error) {
        return jsonResponse({
          jsonrpc: "2.0", id: rpc.id,
          result: toolErrorResult(
            (response.error.data && response.error.data.code) || "device_error",
            response.error.message || "device error"),
        }, 200, sessionHeaders);
      }
      return jsonResponse({
        jsonrpc: "2.0", id: rpc.id, result: response.result,
      }, 200, sessionHeaders);
    }
    return jsonResponse(rpcError(rpc.id, -32601, "method not found: " + method), 200, sessionHeaders);
  }

  async opsGetSources() {
    const out = { origin: "relay", fetchedAt: Date.now() };
    let peerSets = [];
    for (const [name, base] of OPS_SOURCES) {
      const stamp = Math.floor(Date.now() / 1000);
      const url = base + "?t=" + stamp;
      try {
        const resp = await fetch(url, { headers: { "Cache-Control": "no-store" } });
        const text = await resp.text();
        let set = null;
        try { set = sanitizeOps(JSON.parse(text)); } catch { set = null; }
        if (resp.status === 200 && set) {
          out[name] = {
            ok: true,
            httpStatus: resp.status,
            set,
            hash: await sha256hex(opsCanonical(set)),
          };
          peerSets.push(set);
        } else {
          out[name] = { ok: false, httpStatus: resp.status, set: null, hash: null };
        }
      } catch (e) {
        out[name] = { ok: false, httpStatus: 0, set: null, hash: null, error: String(e).slice(0, 120) };
      }
    }
    out.peersAgree = peerSets.length === 2
      && opsCanonical(peerSets[0]) === opsCanonical(peerSets[1]);
    return toolOkResult(out);
  }

  // ----- 档3 指令队列 -----
  // 存储键 queue 存条目数组；读改写与事件环共
  // 用串行链（withEventLock）防交错覆盖。
  async queueEntries() {
    const stored = await this.state.storage.get("queue");
    return Array.isArray(stored) ? stored : [];
  }

  // 过期收敛：pending 且已过 expiresAt 标
  // expired（不下发、结果面如实回 expired）。
  queueExpire(entries, now) {
    let changed = false;
    for (const e of entries) {
      if (e.status === "pending" && e.expiresAt <= now) {
        e.status = "expired";
        changed = true;
      }
    }
    return changed;
  }

  async enqueueCall(name, args, queueOpt) {
    return this.withEventLock(async () => {
      const now = Date.now();
      const entries = await this.queueEntries();
      this.queueExpire(entries, now);
      const pending = entries.filter(
        (e) => e.status === "pending").length;
      if (pending >= QUEUE_PENDING_MAX) {
        return toolErrorResult(
          "queue_full",
          "offline queue pending limit reached", true);
      }
      const ttlRaw = queueOpt && typeof queueOpt === "object"
        ? queueOpt.ttlMs : undefined;
      const ttl = typeof ttlRaw === "number"
          && Number.isFinite(ttlRaw)
        ? Math.min(QUEUE_TTL_MAX_MS,
            Math.max(QUEUE_TTL_MIN_MS, Math.floor(ttlRaw)))
        : QUEUE_TTL_DEFAULT_MS;
      const queueId = "q" + now.toString(36) + "-"
        + (++this.seq).toString(36);
      const cleanArgs = { ...args };
      delete cleanArgs._queue;
      entries.push({
        queueId, tool: name, args: cleanArgs,
        status: "pending", enqueuedAt: now,
        expiresAt: now + ttl, attempts: 0,
      });
      while (entries.length > QUEUE_ENTRIES_MAX) {
        const idx = entries.findIndex(
          (e) => e.status !== "pending");
        if (idx < 0) break;
        entries.splice(idx, 1);
      }
      await this.state.storage.put("queue", entries);
      return toolOkResult({
        queued: true, queueId, tool: name,
        enqueuedAt: now, expiresAt: now + ttl,
        position: pending + 1,
      });
    });
  }

  async queueList() {
    return this.withEventLock(async () => {
      const entries = await this.queueEntries();
      if (this.queueExpire(entries, Date.now())) {
        await this.state.storage.put("queue", entries);
      }
      const items = entries.map((e) => ({
        queueId: e.queueId, tool: e.tool,
        status: e.status, enqueuedAt: e.enqueuedAt,
        expiresAt: e.expiresAt,
        attempts: e.attempts || 0,
        ...(e.nextAttemptAt
          ? { nextAttemptAt: e.nextAttemptAt } : {}),
        ...(e.executedAt
          ? { executedAt: e.executedAt } : {}),
      }));
      return toolOkResult({
        items,
        pending: items.filter(
          (e) => e.status === "pending").length,
        serverTs: Date.now(),
      });
    });
  }

  async queueResult(args) {
    const queueId = args && args.queueId;
    if (typeof queueId !== "string" || !queueId
        || queueId.length > 128) {
      return toolErrorResult(
        "invalid_params", "queueId must be a string");
    }
    return this.withEventLock(async () => {
      const entries = await this.queueEntries();
      if (this.queueExpire(entries, Date.now())) {
        await this.state.storage.put("queue", entries);
      }
      const e = entries.find((x) => x.queueId === queueId);
      if (!e) {
        return toolErrorResult(
          "queue_not_found", "unknown queueId: " + queueId);
      }
      return toolOkResult({
        queueId: e.queueId, tool: e.tool,
        status: e.status, enqueuedAt: e.enqueuedAt,
        expiresAt: e.expiresAt,
        attempts: e.attempts || 0,
        ...(e.nextAttemptAt
          ? { nextAttemptAt: e.nextAttemptAt } : {}),
        ...(e.executedAt
          ? { executedAt: e.executedAt } : {}),
        ...(e.result !== undefined
          ? { result: e.result } : {}),
        ...(e.error !== undefined
          ? { error: e.error } : {}),
      });
    });
  }

  queueSummary(entries) {
    const count = (s) => entries.filter(
      (e) => e.status === s).length;
    return {
      pending: count("pending"), done: count("done"),
      failed: count("failed"), expired: count("expired"),
      dead: count("dead"),
    };
  }

  // 回前台下发：completeAuth 后顺序逐条执行
  // pending（同连接、逐条等回包）；断线/超时条
  // 目留 pending 待下次连接（App 侧 _queueId
  // 去重防重复执行）；终态落盘并推 queue_status
  // 控制帧供扩展页呈现。单飞闸防重连并发双下发。
  async drainQueue(ws) {
    if (this.queueDraining) return;
    this.queueDraining = true;
    try {
      for (;;) {
        const next = await this.withEventLock(async () => {
          const entries = await this.queueEntries();
          const now = Date.now();
          const changed = this.queueExpire(entries, now);
          // 退避中条目跳过不堵 FIFO（一期契约）。
          const e = entries.find(
            (x) => x.status === "pending"
              && (x.nextAttemptAt || 0) <= now);
          if (e) e.attempts = (e.attempts || 0) + 1;
          if (changed || e) {
            await this.state.storage.put("queue", entries);
          }
          return e || null;
        });
        if (!next) break;
        if (this.deviceSocket() !== ws) break;
        const relayId = "q-" + next.queueId;
        const timeout = this._queueTimeoutOverrideMs
          || (WRITE_SCOPE_TOOLS.has(next.tool)
            ? WRITE_TIMEOUT_MS
            : OPS_SCOPE_TOOLS.has(next.tool)
              ? CONTROL_TIMEOUT_MS : READ_TIMEOUT_MS);
        const frameText = JSON.stringify({
          jsonrpc: "2.0", id: relayId,
          method: "tools/call",
          params: {
            name: next.tool,
            arguments: {
              ...next.args, _queueId: next.queueId,
            },
          },
        });
        if (new TextEncoder().encode(frameText).length
            > MAX_FRAME_BYTES) {
          // 毒丸帧：超帧上限永不可下发，直接死信。
          await this.withEventLock(async () => {
            const entries = await this.queueEntries();
            const e = entries.find(
              (x) => x.queueId === next.queueId);
            if (e && e.status === "pending") {
              e.status = "dead";
              e.executedAt = Date.now();
              e.error = { code: "frame_too_large",
                message: "queued frame exceeds "
                  + MAX_FRAME_BYTES + " bytes" };
              await this.state.storage.put(
                "queue", entries);
            }
          });
          continue;
        }
        const response = await new Promise((resolve) => {
          const timer = setTimeout(() => {
            this.pending.delete(relayId);
            resolve(null);
          }, timeout);
          this.pending.set(relayId, { resolve, timer, ws });
          try {
            ws.send(frameText);
          } catch {
            clearTimeout(timer);
            this.pending.delete(relayId);
            resolve(null);
          }
        });
        if (!response) {
          // 无回包：退避或死信，不堵 FIFO 后续
          // 到期条目（一期契约）。
          await this.withEventLock(async () => {
            const entries = await this.queueEntries();
            const e = entries.find(
              (x) => x.queueId === next.queueId);
            if (!e || e.status !== "pending") return;
            if ((e.attempts || 0) >= QUEUE_MAX_ATTEMPTS) {
              e.status = "dead";
              e.executedAt = Date.now();
              e.error = { code: "queue_dead_letter",
                message: "no device response after "
                  + e.attempts + " attempts" };
              delete e.nextAttemptAt;
            } else {
              const base = this._queueBackoffBaseMs
                || QUEUE_BACKOFF_BASE_MS;
              const backoff = Math.min(
                QUEUE_BACKOFF_MAX_MS,
                base * Math.pow(2,
                  Math.max(0, (e.attempts || 1) - 1)));
              e.nextAttemptAt = Date.now() + backoff;
              e.lastError = { code: "app_offline",
                message: "device did not answer in time" };
            }
            await this.state.storage.put("queue", entries);
          });
          if (this.deviceSocket() !== ws) break;
          continue;
        }
        await this.withEventLock(async () => {
          const entries = await this.queueEntries();
          const e = entries.find(
            (x) => x.queueId === next.queueId);
          if (!e || e.status !== "pending") return;
          e.executedAt = Date.now();
          delete e.nextAttemptAt;
          if (response.error) {
            e.status = "failed";
            e.error = {
              code: (response.error.data
                && response.error.data.code)
                || "device_error",
              message: response.error.message
                || "device error",
            };
          } else if (response.result
              && response.result.isError) {
            // isError 回包记 failed 不记 done。
            e.status = "failed";
            let code = "device_error";
            let message = "device returned isError";
            try {
              const payload = JSON.parse(
                response.result.content[0].text);
              code = payload.code || code;
              message = payload.message || message;
            } catch { /* 非 JSON 错误载荷保留缺省 */ }
            e.error = { code, message };
            e.result = response.result;
          } else {
            e.status = "done";
            e.result = response.result;
          }
          await this.state.storage.put("queue", entries);
        });
      }
      const entries = await this.queueEntries();
      try {
        ws.send(JSON.stringify({
          "moment.control": "queue_status",
          ...this.queueSummary(entries),
        }));
      } catch { /* 已断开 */ }
    } finally {
      this.queueDraining = false;
    }
  }

  // events_poll 中继执行（阶段五）：读密文环回
  // afterSeq 之后至多 EVENT_POLL_MAX 件；无新事
  // 件且 waitMs>0 时长轮询（100ms 查 storage）至
  // 有事件或超时——未知 subscriptionId 同样等满
  // 窗后回空（dropped=0、nextSeq=afterSeq，不泄
  // 漏存在性、不报错）。nextSeq = 本批末件 seq
  // （无新事件为 afterSeq），客户端原样作下一轮
  // afterSeq 不丢件（单批截断时亦然）；dropped
  // 为环累计丢弃数。参数非法回 invalid_params。
  async eventsPoll(args) {
    if (!args || typeof args !== "object" || Array.isArray(args)
        || !isValidSubscriptionId(args.subscriptionId)) {
      return toolErrorResult(
        "invalid_params", "subscriptionId must be a non-empty string");
    }
    const afterSeq = args.afterSeq === undefined ? 0 : args.afterSeq;
    if (!Number.isInteger(afterSeq) || afterSeq < 0) {
      return toolErrorResult(
        "invalid_params", "afterSeq must be an integer >= 0");
    }
    const waitRaw = args.waitMs === undefined ? 0 : args.waitMs;
    if (typeof waitRaw !== "number" || !Number.isFinite(waitRaw)) {
      return toolErrorResult(
        "invalid_params", "waitMs must be a finite number");
    }
    const waitMs = Math.min(
      EVENT_WAIT_MAX_MS, Math.max(0, Math.floor(waitRaw)));
    const { subscriptionId } = args;
    const key = "events:" + subscriptionId;
    const deadline = Date.now() + waitMs;
    for (;;) {
      const ring = await this.state.storage.get(key);
      const stored = (ring && typeof ring === "object"
          && Array.isArray(ring.events)) ? ring : null;
      const events = stored
        ? stored.events
            .filter((e) => e && Number.isInteger(e.seq)
              && e.seq > afterSeq)
            .slice(0, EVENT_POLL_MAX)
        : [];
      const remaining = deadline - Date.now();
      if (events.length > 0 || remaining <= 0) {
        return toolOkResult({
          subscriptionId,
          events,
          dropped: stored && Number.isInteger(stored.dropped)
            && stored.dropped > 0 ? stored.dropped : 0,
          nextSeq: events.length
            ? events[events.length - 1].seq : afterSeq,
          serverTs: Date.now(),
        });
      }
      await new Promise((r) => setTimeout(
        r, Math.min(EVENT_POLL_INTERVAL_MS, remaining)));
    }
  }
}

// ---------- Worker 入口 ----------

async function roomStub(env, pairingId) {
  const name = await sha256hex(pairingId);
  return env.BRIDGE_ROOM.get(env.BRIDGE_ROOM.idFromName(name));
}

function pairPage(pid, fp, error) {
  const html = `<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Moment 扩展 · 配对</title>
<style>body{font-family:-apple-system,system-ui,sans-serif;margin:24px;line-height:1.55;color:#1c1c1e}
code{background:#f2f2f7;padding:2px 6px;border-radius:6px}
.fp{font-size:20px;letter-spacing:1px;font-weight:600}
.err{color:#b00020}label{display:block;margin:8px 0}
button{font-size:16px;padding:10px 18px;border-radius:10px;border:0;background:#2379dc;color:#fff}
.note{color:#666;font-size:13px}</style></head><body>
<h2>Moment 扩展 · 配对确认</h2>
${error ? `<p class="err">${escapeHtml(error)}</p>` : ""}
<p>请核对下面指纹与 Moment App 配对页显示的<b>完全一致</b>，不一致请立即关闭本页。</p>
<p class="fp">${escapeHtml(fp || "-")}</p>
<p class="note">配对 ID：<code>${escapeHtml((pid || "").slice(0, 8))}…</code></p>
<p class="note">勾选要授予的能力。AI 助手与插件同受此勾选约束；注销后重新配对可再选。</p>
<form method="POST" action="/pair/confirm">
<input type="hidden" name="pid" value="${escapeHtml(pid || "")}">
<input type="hidden" name="fp" value="${escapeHtml(fp || "")}">
<label><input type="checkbox" checked disabled> 查看：能看状态、诊断与笔记 — 必选</label>
<label><input type="checkbox" name="scope_write" value="1"> 修改：能新建与修改笔记等内容；未勾选时 AI 助手与插件都不能改</label>
<label><input type="checkbox" name="scope_ops" value="1"> 维护：能执行维护指令（高危动作另有确认）；未勾选时 AI 助手与插件都不能执行</label>
<label><input type="checkbox" name="scope_ui" value="1"> 界面操控：插件可点按、滚动、输入界面内容（高风险，默认不勾；确认弹窗等安全面不可操控）</label>
<button type="submit">确认配对</button>
</form>
<p class="note">确认后本页将一次性显示客户端访问密钥，请将其粘贴到 Muse 的安全凭据页完成连接器注册；密钥不会再次显示。</p>
</body></html>`;
  return new Response(html, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}

function pairDonePage(clientKey, fp) {
  const html = `<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Moment 扩展 · 配对完成</title>
<style>body{font-family:-apple-system,system-ui,sans-serif;margin:24px;line-height:1.55;color:#1c1c1e}
code{background:#f2f2f7;padding:2px 6px;border-radius:6px;word-break:break-all}
.key{font-size:14px}</style></head><body>
<h2>配对完成</h2>
<p>设备指纹：<code>${escapeHtml(fp)}</code></p>
<p>客户端访问密钥（<b>只显示这一次</b>）：</p>
<p class="key"><code>${escapeHtml(clientKey)}</code></p>
<p>请把这条密钥粘贴到 Muse 的安全凭据页（连接器 moment-bridge 注册）完成接入，不要发到聊天里、不要存进仓库。</p>
</body></html>`;
  return new Response(html, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    try {
      if (path === "/health") {
        return jsonResponse({ ok: true, service: "moment-bridge", version: RELAY_VERSION });
      }
      if (path === "/pair" && request.method === "GET") {
        return pairPage(url.searchParams.get("pid") || "", url.searchParams.get("fp") || "", "");
      }
      if (path === "/pair/start" && request.method === "POST") {
        const body = await request.json().catch(() => ({}));
        if (!body.pairingId) return jsonResponse({ error: "bad_request" }, 400);
        const stub = await roomStub(env, body.pairingId);
        return stub.fetch("https://room/pair-start", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(body),
        });
      }
      if (path === "/pair/status" && request.method === "GET") {
        const pid = url.searchParams.get("pid") || "";
        if (!pid) return jsonResponse({ error: "bad_request" }, 400);
        const stub = await roomStub(env, pid);
        return stub.fetch("https://room/pair-status?pid=" + encodeURIComponent(pid));
      }
      if (path === "/pair/confirm" && request.method === "POST") {
        // App 内确认通道（JSON，fix_bridge_pairing_inapp）：
        // 与下方表单通道同入 DO pair-confirm 单点、同校验
        // （指纹/pending/过期），clientKey 只回本次 JSON
        // 响应一次；表单通道（网页配对页）逐字不变。
        if ((request.headers.get("Content-Type") || "")
            .includes("application/json")) {
          const body = await request.json().catch(() => ({}));
          const pid = String(body.pairingId || "");
          if (!pid) return jsonResponse({ error: "bad_request" }, 400);
          const stub = await roomStub(env, pid);
          return stub.fetch("https://room/pair-confirm", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
              fingerprint: String(body.fingerprint || ""),
              scopes: Array.isArray(body.scopes)
                ? body.scopes : ["read"],
            }),
          });
        }
        const form = await request.formData();
        const pid = String(form.get("pid") || "");
        const fp = String(form.get("fp") || "");
        if (!pid) return pairPage("", "", "配对参数缺失，请从 App 重新打开配对链接。");
        const scopes = ["read"];
        if (form.get("scope_write")) scopes.push("write");
        if (form.get("scope_ops")) scopes.push("ops");
        if (form.get("scope_ui")) scopes.push("ui");
        if (form.get("scope_notify")) scopes.push("notify");
        const stub = await roomStub(env, pid);
        const resp = await stub.fetch("https://room/pair-confirm", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ fingerprint: fp, scopes }),
        });
        const data = await resp.json().catch(() => ({}));
        if (!resp.ok || !data.clientKey) {
          return pairPage(pid, fp, "配对失败：" + (data.error || resp.status) + "（会话可能已过期，请在 App 内重新开始配对）");
        }
        return pairDonePage(data.clientKey, data.fingerprint || fp);
      }
      if (path === "/pair/revoke" && request.method === "POST") {
        const body = await request.json().catch(() => ({}));
        const pid = body.pairingId || "";
        if (!pid) return jsonResponse({ error: "bad_request" }, 400);
        const stub = await roomStub(env, pid);
        return stub.fetch("https://room/revoke", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "Authorization": request.headers.get("Authorization") || "",
            "X-Device-Signature": request.headers.get("X-Device-Signature") || "",
          },
          body: JSON.stringify(body),
        });
      }
      if (path === "/app/connect" && request.method === "GET") {
        const pid = url.searchParams.get("pid") || "";
        if (!pid) return jsonResponse({ error: "bad_request" }, 400);
        const stub = await roomStub(env, pid);
        return stub.fetch(request);
      }
      if (path === "/mcp") {
        if (request.method === "GET") {
          return jsonResponse(rpcError(null, -32000, "GET not supported; use POST"), 405);
        }
        const auth = request.headers.get("Authorization") || "";
        const m = auth.match(/^Bearer mb1\.([^.]+)\.(.+)$/);
        if (!m) {
          return jsonResponse(rpcError(null, -32001, "unauthorized", "unauthorized"), 401);
        }
        const [, pid, secret] = m;
        const stub = await roomStub(env, pid);
        if (request.method === "DELETE") {
          return jsonResponse({}, 200);
        }
        const rpcText = await request.text();
        return stub.fetch("https://room/mcp", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ secret, rpcText }),
        });
      }
      return jsonResponse({ error: "not_found" }, 404);
    } catch (e) {
      return jsonResponse({ error: "relay_error", detail: String(e).slice(0, 200) }, 500);
    }
  },
};
