# Web 同构宿主 API 对齐规格

跨端共享三层定死（`docs/MCP-BRIDGE-UPGRADE.md`
§五）：协议契约、脚本宿主 API、一致性测试。
本文是 Web 端接入同一契约的对齐规格 + 一致性
测试清单 + 现状缺口登记。Web 按本文逐项对齐，
不另立协议、不另立插件格式。一份插件脚本双端
跑，能力差异只经 `moment.capabilities()` 探询。
宿主 API 裁定口径与分期以
`docs/HOST-API-UPGRADE.md` 为真源；本文区分
已落地与分期计划，计划面不写成已实现。

## 宿主 API（同名同义）

插件运行环境只注入冻结的 `moment` 对象。现行
已落地：iOS 注入 `call/log/confirm/capabilities/ui`，
双端均有 `data` 隔离区（一期补齐）；同名面双端同义：

```js
moment.call(tool, args)   // 同步语义，见下
moment.log(message)
moment.confirm(title, message)
moment.capabilities()     // -> {apiVersion, hostVersion,
                          //     platform, tools, layers,
                          //     grants, features, limits,
                          //     timeoutSeconds, maxCalls}
moment.ui                 // 界面操控，独立第四层授权
moment.data               // 双端隔离区同语义同配额
```

- `moment.call(tool, args)`：与 MCP 工具同路
  分发——同一工具清单、同一 scope 门、同一两段
  提交与快照/幂等/docHash 管线、同一 Diag 记行
  （`src=plugin:<id>`），不开第二条权限通道。
  成功回结果对象；失败抛 `Error`，`error.code`
  为桥错误码（如 `scope_denied`、`e2e_required`、
  `plugin_timeout`、`plugin_quota_exceeded`），
  插件以 try/catch 处理，与 iOS 同口径。
  Web 实现可用 Worker 内同步桥（SharedArrayBuffer
  + Atomics.wait）或等价机制保同步语义；若最终
  只能异步，必须先改本文与 iOS 同步口径再落码，
  不许双端语义分叉（一份脚本两端跑的前提）。
- `moment.log(message)`：记入 Diag，带
  `src=plugin:<id>`，导出可见级与 iOS 一致。
- `moment.capabilities()`：`apiVersion` 与 iOS
  同值同义（宿主 API 版本，非插件声明值）；
  `hostVersion` 为宿主 API 实现版本；
  `platform` Web 回 `"web"`（iOS 回 `"ios"`）；
  `tools` 只回真可调集（声明 ∩ 授权含 read 门
  ∩ 本端实现）排序数组，`declaredTools` 回声明
  全集、`layers` 按 read/write/ops 拆有效集；
  `features` 缺面回 `false` 不缺键（commands
  认声明∩逐插件授权、只开 slash 一面并带
  `capabilities.commands` 形态明细；
  net/share/config/attachments 认声明∩
  开关/模块/钩子）；
  `limits` 回实际生效上限全集（含 confirm/log/
  data/queue/event 上限），`timeoutSeconds`/
  `maxCalls` 兼容保留。

## 分期计划面（未落地）

以下为分期计划，现行宿主不注入、不回假成功，
`capabilities` 不得虚报：

- `moment.net`（二期，276 合批已落地）：
  精确域名与方法声明、宿主拼 URL 并注入凭据、
  HTTPS-only、防 SSRF 与重定向换域；独立第
  五维授权默认关逐条目勾选，外发逐次确认。
  Web 同形模块 `plugin-host/net.js`（判定镜
  像契约单源、fetch 直连不经中继、CORS 不
  可达回 `net_cors_unreachable`、不透明重定
  向回 `net_redirect_blocked`）；host.js/
  panel.js 注入接线同批（parsePackage 认
  net、签名 net2 段、capabilities 认分段∩
  钩子、Worker `moment.net.request` 经
  syncRequest 到 hooks.net、确认面带
  `data-safety="moment.safety.net-confirm"`，
  详见 `bridge/contract/NET.md`）。
- 配置与密钥面（二期）：声明契约、签名绑定、
  宿主原生渲染、密钥存储（iOS Keychain / Web
  WebCrypto 并明示同源风险）、脚本只读面与
  凭据槽解析已落地（见下「二期配置与密钥」
  节），`features.config` 双端回 true（Web
  认模块在位）；密钥只回句柄、永不同步。
- `moment.share`（二期）：系统分享面，用户手
  势触发、目标用户选、后台拒绝。契约与
  Web 同形模块 `plugin-host/share.js` 已落
  （manifest `share` 声明 text/url、门序/回码/
  回形与 iOS 同，`features.share` 默认开）；
  host.js/panel.js 注入接线已随 275 合批落地、
  276 翻开默认开并补面板开关行
  （parsePackage 认 share、签名载荷 share 段、
  capabilities 认本机开关、Worker `moment.share`
  经 syncRequest 到 hooks.share、面板呈现面带
  `data-safety="moment.safety.share"`；用户关
  开关时回 `share_disabled` 不虚报，详见
  `docs/HOST-API-UPGRADE.md` §4.3）。
- 附件句柄（二期线 D）：契约见
  `ATTACHMENT-HANDLES.md`，276 Web 已注入
  启用（manifest `attachments:true` 进签名
  att 段、Worker `moment.attachments`、面板
  钩子接 Rust 真存储、锁定篇默认不可读）；
  iOS 282 注入批同形翻开（JSC 注入+Library
  真存储，`features.attachments` 认开关∩
  声明）。
- 声明式命令扩展位（三期启用段 slash 已
  落）：斜杠面板宿主原生渲染插件组、点击
  运行对应 commandId、逐插件授权默认关
  （详情勾选，安全面
  `moment.safety.commands`），判定单源
  plugin-host/commands.js；工具栏/菜单/
  首页声明可装但未渲染，placements 如实
  只回 `["slash"]`。规格见 `PHASE3.md` §3。
- 触发（三期启用段已落）：后台预授权只许
  非破坏动作类，外发与删除定时运行不预授
  权；Web 只报打开时补跑（catch-up-on-open，
  面板打开补跑 + 打开期间 60s tick），不冒
  充后台，shortcut 本端永不触发。
  `features.triggers` 认 triggers.js 模块在
  位翻开并带形态明细，授权逐插件勾选默认
  关。详见 `PHASE3.md` §4。
- `moment.ai.generate`（三期启用段已落）：
  端侧优先（Web 浏览器内置 LanguageModel，
  无可用回 `ai_provider_unavailable` 不冒
  充），用户自带密钥 OpenAI-compatible
  （宿主拼 `https://<host>:443/v1/chat/
  completions`、凭据认 config secret 精确
  字段注入，插件不见明文），独立授权默认
  关逐 mode 勾选绑声明指纹、用量账本机当
  日。`features.ai` 认声明∩授权∩钩子，
  形态明细认 `capabilities.ai`。判定单源
  plugin-host/ai.js，规格见 `PHASE3.md` §5。

## 权限模型（声明 ∩ 配对）

- 插件格式同 iOS：单文件 `.mplugin` +
  头部 manifest（id/name/version/apiVersion/
  tools 逐工具声明/author/publicKey/signature），
  Ed25519 验签载荷口径同 §七，作者工具
  `bridge/plugins/sign-plugin.mjs` 双端共用。
- 安装：验签 + 声明校验（`BridgeToolDeclaration`
  三拒：未知工具/测试专用/超配对 scope 逐项点名）
  + 用户逐工具确认页；索引分发校验链同
  `bridge/plugins/INDEX.md`（拉索引→下载→
  sha256 对账→验签→声明校验→用户确认，任一
  失败拒绝）。未签名仅开发者模式可装、常驻标记，
  与 iOS 同口径。
- 运行时有效集 = 声明 ∩ 配对授权 ∩ 桥总开关，
  只收紧不放宽；read 门强制（未授 read 只读
  工具亦拒，与 iOS callableTools 同口径）；
  未声明工具宿主门与分发器声明门
  双拒（`scope_denied`）；测试专用工具（uitest/
  scenarios/metrics/export_probe 族）永不入声明
  集、永不进插件 API。现行授权四层为查看、修
  改、维护、界面操控；网络为独立第五维（二期
  落地，默认关），落地前 manifest 网络声明只作
  安装明示，不构成可外发授权。
- Web 配对面：Web 若作 MCP 设备端接入 relay，
  scope 语义与 iOS 同（read 恒授、write/ops
  配对勾选默认不授、吊销通道）；Web 本地插件
  调用不经 relay，加密帧面豁免口径同 iOS
  `localCall`（仅宿主单点传入，远程恒不豁免）。

## 沙箱隔离（Worker）

- 插件跑在专用 Web Worker：无 DOM、无页面
  全局、无 localStorage/IndexedDB 直达；宿主只
  经消息通道注入 `moment` 对象。Worker 内
  `fetch`/`importScripts`/动态 `import()` 须
  禁用或拦截（CSP + 宿主垫片双保险），脚本
  不得直连联网、不得下载第二段代码；二期网
  络面只经宿主 `moment.net` 代理，Web 不经
  中继转发，CORS 限制如实标注。
- 资源上限与 iOS 同值：执行超时 5s（Worker 可
  `terminate()` 强杀，强于 iOS deadline 门——
  语义同为回 `plugin_timeout` 且不崩宿主）、
  单次运行 `moment.call` 配额 200、脚本上限
  256KB、回包上限 256KB；单并发闸（同时只跑
  一个插件）。脚本异常隔离回
  `plugin_script_error`。
- 插件数据隔离区随卸载删除，插件间互不可见；
  存储配额与键命名空间按 plugin id 隔离。
- confirm/log/超限统一语义（同 iOS）：
  `moment.confirm` 等待不计执行超时、单次上限
  180s（超时/无呈现面回 false）、单次运行限
  10 次（超限 `plugin_quota_exceeded`，双端同值），标题
  截 80 字、正文截 2000 字；`moment.log` 单次
  运行限 100 条、单条截 512 字，超限丢弃并
  记 dropped 汇总行；工具回包/脚本返回值超
  256KB 回 `plugin_result_too_large` 不静默
  截断（export_note 512KiB 上限与回包上限双
  值经 capabilities.limits 暴露供预判）。
- 安全面注册表：安装/配对/吊销/配置/分享/
  笔记锁定验证面以
  `data-safety="moment.safety.<id>"` 标记 DOM
  （面板 + 导出面 + 锁定验证面，验证面双端
  同 id `note-lock-verify`），uiDrive 坐标
  落点命中即 `ui_drive_safety` 拒，不得代点
  验证面；确认面为原生 confirm 对话框登记
  在册。注册表单源 host.js SAFETY_SURFACES，
  conformance 静态扫描标记在位（删标记负
  对照）。
- 笔记锁定（Memo JSON `locked` 可选布尔，
  访问门非加密）：桥/插件默认不可读锁定
  正文——列表只回 id/标题/`locked:true`，
  搜索只认标题命中，正文读取/导出（含
  metaOnly）/写面/编辑器代开统一回
  `note_locked`；未锁定篇摘要带
  `locked:false`。备份不加密，锁定不改变
  备份内容形态。
- 索引对账全字段：条目与 manifest 共有字段
  （id/name/version/apiVersion/author/
  publicKey/tools/uiDrive/network/icon）逐项
  比 + 五语 zh-CN 自洽，单点
  `indexEntryMismatch` 面板安装链与
  conformance 共用，变异逐字段点名。

## 事件订阅（同契约）

与 iOS 阶段五事件面同契约，Web 作订阅方或
事件源均按此口径，不另设 Web 专有事件名：

- 工具三件：`events_subscribe` /
  `events_unsubscribe`（read 层 + 强制加密帧，
  入 `BridgeE2E.requiredTools`）、`events_poll`
  （relay 执行，明文游标参数，事件本体密文）。
- 主题集：`notes.changed`、`editor.state`；
  未知主题订阅拒绝并点名。
- 订阅真参数 `{topics, clientPubKeyB64}`；事件
  载荷以客户端公钥逐件封帧（临时 P-256 ECDH →
  HKDF，info=`moment-bridge-event-v1`，AAD 绑
  subscriptionId 与配对），relay 只见
  subscriptionId/seq 与密文。
- 背压：每订阅队列上限 200 件，超限丢最旧并
  计数 `dropped`；客户端见 `dropped>0` 或 seq
  跳变即以 `notes_list` 全量重同步，不猜补。
- 断线恢复：订阅与 seq 落盘，epoch=
  bootSessionId，跨进程 seq 续增不回退；重连
  welcome 后 flush 离线队列。桥关/未配对/吊销
  时不产事件，吊销清全部订阅。安全模式受限集
  不收事件三件（`safe_mode_limited`）。
- 如实口径：MCP 面为 HTTP 请求/响应，推送止于
  relay 环形缓冲、客户端长轮询拉取，不冒充
  端到端推送；Web 若有长连通道也只作传输优化，
  seq/dropped/重同步语义不变。

### Web 本地形态（工具分发补齐批落码）

Web 本地插件不经 relay，事件三件以本地形态
实现，与上契约的差异逐项如实标注，不冒充
relay 加密帧：

- 订阅/seq/队列落 localStorage
  （`moment_web_plugin_events_v1`），跨进程
  seq 续增不回退；每订阅队列上限 200 件，
  超限丢最旧并计数 `dropped`，`events_poll`
  回 `{events:[{seq,ts,topic,kind,memoId}],
  dropped,nextSeq,serverTs,transport:"web-local",
  sealed:false}`，未知 subscriptionId 回空
  事件不报错（与 relay poll 同口径）。
- 主题限 `notes.changed`/`editor.state`；
  未知主题（含 `diag.stream`，Web 未接、由
  `diag_stream_snapshot` 替代）订阅拒绝并
  点名 `invalid_params`。事件明文存本地，
  无 `clientPubKeyB64` 封帧、无 E2E；
  `moment.capabilities()` 与 `bridge_status`
  以 `transport:"web-local"`/`sealed:false`
  如实标注，插件据此探询。
- 事件源：宿主分发写面直发（create/insert/
  块写/软删/恢复/batch 按篇合并），插件外
  变更经宿主入口快照差分（签名比对）在下次
  宿主运行时补发给既有订阅，首见只建基线；
  编辑器在席变化同差分发 `editor.state`。
  无常驻监听，实时性止于宿主运行时刻，
  `dropped>0`/seq 跳变仍以 `notes_list`
  全量重同步。
- 离线队列本地形态闭环（2026-12-27 一期）：
  `queue_list`/`queue_result` 按 owner
  （manifest.id）隔离，跨插件不可见、未知或
  他人 queueId 回 `queue_not_found`；入队
  （`_queue` 标记）条目绑 owner，参数与结果
  AES-GCM 封存落 localStorage
  （`moment_web_plugin_queue_v1`），密钥为
  IndexedDB 不可导出 CryptoKey，不明文落盘、
  crypto 不可用拒入队不降级；排空
  `drainQueue` 面板开页触发，执行前重核插件
  仍安装 + 声明 ∩ 当前授权，破坏性 fresh
  confirm（取消即 failed 不重试），两段工具
  confirm 后现铸令牌；执行中中断转
  `outcome_unknown` 不自动重跑防双执行。
  events poll/unsubscribe 同核 owner，
  diag.stream 订阅在 ops 授权撤销后 poll
  回空。

## 一期契约（2026-12-27 用户批准）

本节为宿主 API 一期正确性契约，双端与
relay 同口径；与上文冲突时以本节为准。
出口判据：双端同脚本对照核心子集绿
（`bridge/contract/dual-script.mjs`）。

### 字节预算与分块续读

- 插件单次 `moment.call` 回包上限
  262144B（256KiB）双端同值；超限回
  `plugin_result_too_large`，不截断冒充
  成功。脚本返回值超限同码拒绝。
- 脚本回读序列化单点（锁 [410]，双端同
  口径）：字符串认原文、undefined/null
  认空值、其余（对象/数组/数字/布尔）认
  JS `JSON.stringify` 形；iOS detail 为该
  文本、远程 `plugins_run` 回读认任意顶层
  JSON（`parseAny` allowFragments）解析
  回嵌，非 JSON 认原文串。循环引用/BigInt
  使 stringify 抛错、函数/symbol 回
  undefined，均回
  `plugin_result_unserializable` 并记 Diag
  （src=plugin:<id>），不以 toString 压成
  `[object Object]` 冒充成功；256KiB 上限
  对序列化文本判。
- 读面工具载荷预算 261120B（上限减
  1KiB 信封余量）：`notes_list` /
  `notes_search` / `notes_get` 按字节裁
  页并回续读游标（`nextCursor` /
  `nextBlockCursor`），裁页不丢件——游标
  续读必达全集。`notes_search` 认
  `cursor` 入参（与 list 同形字符串偏移）。
- 单件摘要本身超预算（超长标题等）：截
  标题/摘要并置 `truncated:true` 明示，
  不静默截断；全文经 `notes_get` /
  `export_note` 分块取。
- 单块本身超预算：回文本分片形
  `{id,type,text,textTruncated:true,
  textBytes,nextTextOffset}`，以
  `blockCursor` + `blockTextOffset` 续读
  同块，读尽后 `nextBlockCursor` 进下一
  块。分片按 UTF-8 字节切、不拆码点。
- `export_note` 文本格式（md/html）分块：
  入参 `offset`（UTF-8 字节偏移，缺省
  0）+ `maxBytes`（1024..262144）；回包
  加 `offset` / `returnedBytes`，未读尽
  回 `nextOffset`，读尽不回该键。带
  `maxBytes` 时总长不受 512KiB 单回上限
  约束（逐块有界）；不带分块参数时维持
  512KiB 上限、超限 `export_too_large`。
  `offset` 落码点内或超总长回
  `invalid_params`。插件面建议
  `maxBytes≤131072`（JSON 转义膨胀余量）。
  与导出线四格式衔接：pdf/card 只回元
  数据不分块；`metaOnly:true` 时不回
  content，分块参数忽略。
- 帧上限 1MiB（1048576B）：入帧超限回
  `frame_too_large` 错误帧（能取 id 时带
  原 id）；出帧超限不静默丢——以同 id
  小错误帧 `frame_too_large` 回代。relay
  转发前同查。

### 幂等语义（双端同口径）

- 辖面：数据写工具（write 层 +
  `notes_delete_permanent` /
  `rescue_arm_safe_mode` /
  `backup_restore_snapshot` /
  `ops_command_issue`）。键由调用方给
  `idempotencyKey`，必填工具维持必填。
- 作用域 = 来源 + 工具名 + 键。来源：
  插件为 `plugin:<manifest.id>`（不用
  插件名），MCP 远程为配对身份，Web
  本地宿主为 `web-local`。同键异工具或
  异来源互不干扰、不冲突。
- 参数哈希 = sha256(规范 JSON(参数剔除
  `dryRun`/`actionToken`/`_queue`/
  `_queueId`/`idempotencyKey`))。
- 同作用域同哈希：回首次结果并置
  `idempotentReplay:true`（兼容旧消费方
  同置 `deduped:true`），不重复执行。
  同作用域异哈希：回
  `idempotency_conflict`，不执行。
- 只登记成功执行；失败不烧键，同键可
  重试。`notes_batch` 只登记批级键，
  子 op 派生键为内部账、不对外回放；
  整批回滚不留幂等登记。
- 回放表落盘：上限 200 条、TTL 7 天，
  超限丢最旧、过期不回放。结果载荷
  ≤32KiB 存全文回放；超限只存哈希与
  目标标识，回放回 `resultOmitted:true`
  明示不冒充全文。

### 声明、owner 与回执

- `notes_batch` 子 op 逐个认声明：插件
  须逐件声明所用子工具，只声明
  `notes_batch` 不扩权；未声明子 op 回
  `scope_denied` 点名。MCP 直调无声明
  集时不适用此门（scope 门照常）。
- events/queue owner 隔离：订阅与本地
  队列条目绑 `manifest.id`；跨插件
  `events_poll` 回空（不泄存在性）、
  `events_unsubscribe` 回
  `removed:false`、`queue_list` 只见自
  有条目、`queue_result` 他人条目回
  `queue_not_found`。`diag.stream` 订阅
  仍须 ops 授权。
- side-op 回执分档：`done` 只认已真执
  行；转发宿主待执行的记 `queued`，无
  通道记 `unavailable`，失败记
  `failed`。面板呈现与 Diag 同认此分档，
  转发前不得报 done。
- 签名载荷含 ui/net/share/cfg/att/p3/icon/
  net2 八段（组合任一在位即入载荷，缺段不
  占位），双端验签与作者工具同式；cfg/att
  为二期 config/attachments 声明段（见下
  节与 `ATTACHMENT-HANDLES.md`），p3 为三期
  命令位/触发/AI 声明段（见 `PHASE3.md`），
  net2 为 net 声明规范段（见 `NET.md`）。
  `sign-plugin` 私钥
  不经 argv：经环境变量
  `MOMENT_PLUGIN_PRIVATE_KEY`、私钥文件
  `--key-file` 或 stdin 传入；argv 带私
  钥一律拒绝并提示。

### capabilities 形状

双端恒回同键集，缺面回 false/null 不
缺键：`apiVersion` / `hostVersion` /
`platform` / `transport` /
`tools`（有效可调集排序）/
`declaredTools` / `layers` / `grants` /
`implementedTools`（宿主实现集排序）/
`timeoutSeconds` / `maxCalls` /
`uiDrive` / `limits{timeoutMs,maxCalls,
scriptBytes,resultBytes,exportBytes,
payloadBytes,dataQuotaBytes,dataMaxKeys,
dataValueBytes,queuePendingMax,
eventQueueCap,confirmMaxMs,
confirmMaxPerRun:10,logMaxPerRun:100,
logMaxChars:512}`（双端同值）/
`features{call,confirm,log,uiDrive,data,
events,queue,queueDrain,net,share,config,
ai,commands,triggers,attachments}`
（commands 认声明∩授权、形态明细
`commands{placements,declared,granted}`）/
`events{transport,sealed,topics,
queueCap,poll}` / `queue{transport,enqueue,
drain,pendingMax,ttlMinMs,ttlMaxMs,
ttlDefaultMs}` / `data`（隔离区配额对象
或 null）。数值回实际生效上限。

### relay 队列死信

- 设备回包 `isError:true` 记 `failed`
  不记 `done`，错误码/消息入条目供
  `queue_result` 拉取。
- 下发无回包（超时/断线）：attempts
  递增并退避（30s 起指数、封顶
  30min，`nextAttemptAt` 落盘）；退避中
  条目不堵 FIFO，后续到期条目照常下发。
- attempts 上限 5：达限转死信
  `status:"dead"`（终态），
  `queue_list`/`queue_result` 如实回，
  不再下发。过期仍转 `expired`。
## 二期配置与密钥（契约 + 实现段已落地）

配置与密钥面分段推进：契约段（声明校验 +
schema 哈希进签名载荷）随 275 合批，实现
段（渲染 + 存储 + 脚本面 + 句柄解析）随
276 合批：

| 层 | 状态 |
|---|---|
| manifest `config` 声明 + 双端校验 | 已落地 |
| schema 哈希进签名载荷（cfg 段） | 已落地 |
| 宿主原生渲染配置表单 | 已落地（双端详情面，安全标记 `moment.safety.config`） |
| 密钥存储（iOS Keychain / Web WebCrypto） | 已落地（永不同步） |
| 脚本面 `moment.config.get/has` | 已落地（只读非密，secret 恒 `null`） |
| 密钥句柄注入（供 net/AI 面消费） | 解析点已落地（`resolveCredential` 槽绑定）；net 消费随 net 面、AI 消费待 ai 面 |

渲染、存储、脚本面与句柄解析齐备，
`capabilities.features.config` 双端回
`true`（Web 认 config.js 模块在位，模块
缺席恒 `false` 不虚报）。配置面安全标记
`moment.safety.config` 已登记在册（见安全
面注册表），表单挂此标记、界面操控不可
驱动。

### 声明规格

manifest 可选 `config` 数组，≤32 项；缺省
或空数组即无配置声明。每项只许下表九键，
出现未知键整包拒：

| 键 | 必填 | 值域 |
|---|---|---|
| `key` | 是 | `^[a-z][a-z0-9_]{0,63}$`，项间唯一；天气宿主托管 secret 键 `qweatherKey`/`caiyunKey` 为唯一例外（仅 secret 型） |
| `type` | 是 | `text` / `secret` / `number` / `boolean` / `select` |
| `label` | 是 | 非空、≤80 字符、禁含 `\|` 与控制字符（<0x20、0x7f） |
| `required` | 否 | 布尔，缺省 `false` |
| `options` | select 必填 | 2..32 个唯一字符串，每项非空、≤80 字符、禁含 `\|` 与控制字符；非 select 禁带 |
| `default` | 否 | `secret` 禁带；其余须与 type 同型，select 须在 options 内；text/select 字符串值禁含 `\|` 与控制字符 |
| `min` / `max` | 否 | 仅 `number` 型，有限数且 min≤max；`default` 在位须落范围内，保存值同认此域 |
| `placeholder` | 否 | 仅 `text`/`number`/`secret` 型，非空、≤80 字符、禁含 `\|` 与控制字符；表单占位示例 |

任一不合规整包拒绝，回 `invalid_params`、
消息 `plugin config declaration invalid`，
双端同码同文案；不做部分接受或静默丢项。

### 规范形与签名载荷

schema 规范形：字段按 `key` 排序，每项一
行，行式为
`key|type|label|required|options|default`，
其中 required 回 `1`/`0`（缺省同 `false`
回 `0`），options 仅 select 以 U+001F 连接、
非 select 回 `-`，default 缺省回 `-`、在位
回 `=` + 规范值（text/select 原文、number
最短十进制、boolean `true`/`false`；`=` 前
缀防 text default 恰为 `-` 与缺省撞形）。
可选 `min`/`max`/`placeholder` 任一在位时
行尾追加三段
`|min=<n或->|max=<n或->|ph=<text或->`
（缺位回 `-`，number 回最短十进制）；三键
全缺省行与旧规范形逐字节一致，存量包签名
不破。label/options/placeholder 的 ≤80
按 Unicode 码点计，
双端同口径。行以 `\n`
连接，UTF-8 编码后 sha256 取小写 hex 为
schema 哈希。规范形以 `|`、U+001F、`\n`
为分隔，故 label/options 与 text/select
的 default 字符串值一律禁含 `|` 与控制
字符（<0x20、0x7f，含 U+001F 与换行），
防不同 schema 撞同一规范形；双端宿主与
作者工具三端同式校验、同回
`invalid_params` /
`plugin config declaration invalid`。
number 规范值双端已对齐，不另加范围限制。

签名载荷在 share 段后、att/p3/icon/net2
段前追加（段序 ui/net/share/cfg/att/p3/
icon/net2）
`\ncfg:<schema 哈希>`；config 缺省或为空
不占位，存量包载荷逐字节不变、旧签名照常
验过。声明序与 required 缺省写法不影响
哈希；篡改任一声明字段（label/default/
required/options 等）或整段增删，验签必拒
`plugin_signature_invalid`。双端验签、
作者工具 `sign-plugin.mjs` 与 conformance
载荷式同式（见一致性清单第 16 项）。


### 渲染与密钥存储（实现段已落地）

本节为实现规格与落地口径：双端详情面
原生表单 + 本机存储 + 脚本只读面 +
宿主内部句柄解析，`features.config`
双端回 `true`。

- **渲染**：宿主原生表单（禁插件自绘），
  字段按声明序；表单挂安全标记
  `moment.safety.config`，界面操控不可驱
  动。secret 掩码输入，已存只显「已设置」
  与清除入口，永不回显明文；非密 default
  预填。值校验与声明同型：select 须在
  options 内、number 须有限、text/secret
  UTF-8 ≤8192 字节，超限拒绝保存并明示。
  required 未填可安装，依赖该配置的运行/
  外发拒绝并回 `plugin_config_missing`，
  不静默以空值执行。
- **存储**：按插件 id + key 隔离。iOS
  secret 存 Keychain（ThisDeviceOnly、不
  进 iCloud 同步与备份导出），非密存本机
  插件隔离区；Web secret 以 WebCrypto
  AES-GCM 加密存本机，解密密钥
  non-extractable 存 IndexedDB，授权面明
  示同源风险（只防静态泄漏，不防同源脚本
  执行）。密钥永不同步、不进笔记备份/导
  出/诊断日志，Diag 只记 key 名与结果，
  不记值与长度。
- **生命周期**：卸载删该插件全部配置与
  密钥；更新时同 key 同 type 保留值，type
  变更或 key 消失删该项，新增 required
  提示补填；同 id 换签名钥清全部 secret
  （防冒名继承凭据），非密保留；停用/吊
  销不删，用户可在配置表单手动清除。
- **脚本面**：`moment.config.get(key)` 只
  读回非密值（未声明或未填回 `undefined`，
  secret 恒回 `null`），`has(key)` 回是否
  已填布尔；脚本永不见 secret 明文。
- **句柄注入**：`moment.net` 凭据槽
  （`NET.md` 的 `credentialSlot` 槽名）与
  `moment.ai` 凭据的值由本插件 secret 型
  config 字段供给：槽名与字段 key 是两个
  命名空间，绑定表在安装确认面呈现（槽
  名→secret 字段 label），单 secret 字段
  默认绑定全部槽，多字段由用户逐槽选
  择；宿主在外发拼装时按绑定注入，确认
  面只显槽名与目标域；未绑定/未填拒绝外
  发回 `net_credential_missing`（与
  `NET.md` 同码）。句柄不跨插件、不可序
  列化传出脚本。
- **负对照**：secret 回显/进日志/进同步、
  required 未填静默执行、换钥继承 secret、
  卸载残留、界面操控驱动配置表单、Web
  未明示同源风险，任一即红（conformance
  实现段向量 + iOS 锁 [369] / Web 锁 §164）。

### 天气插件化接口预留

现行首页天气为宿主内置数据源（设置页
天气 key + 首页卡），本段不迁移存量
key、不改内置天气行为。官方天气插件
（`app.moment.official.weather`）已认
本面：manifest config 声明 `lat`/`lon`
必填文本与 `units` 选择（default 摄氏），
脚本经 `moment.config.get` 只读非密值，
required 未填运行拒
`plugin_config_missing`。带 key 的天气
服务商插件化接口预留：config secret
字段 `qweather_key` / `caiyun_key`（均
非 required）与 net 条目凭据槽
`qweatherKey` / `caiyunKey`，宿主经
`resolveCredential` 按槽绑定解析注入
（多 secret 字段须显式绑定表，不猜），
脚本永不见 key 明文；未填槽回
`net_credential_missing`，不静默回落
内置 key。不新增 `features.weather`、
不把内置天气写成插件已实现。

## 一致性测试清单

双端同脚本对照跑 + 负对照；每项标验证层级，
未跑项不记通过。静态对账先行：
`node bridge/contract/conformance.mjs`（清单/
scope/requiredTools/插件索引实读对账 + 一期
向量：签名组合/capabilities 形状/entry
mismatch/batch 子声明/queue-events owner
负对照 + 二期 config 向量：带声明签名包
Web 解析验签实跑、篡改 schema 拒、声明
负例同拒、缺省存量载荷不变、iOS cfg 段
源码静态对账，exit code 判绿，进 CI
bridge 面）。
双端同脚本核心子集：
`node bridge/contract/dual-script.mjs`
（Web 腿实跑宿主；iOS 腿经
`MOMENT_DUAL_PLUGIN_RUNNER` 设备/模拟器
运行器，未配置时如实报 static-only、
不冒充 iOS 实跑）。

| # | 项 | 判据 |
|---|---|---|
| 1 | 工具清单哈希 | 双端 + relay 工具名集逐字相等，manifestHash = sha256(protocolVersion + "\|" + 排序名逗号连接) 三方一致；增删工具任一端未跟即红（conformance 脚本钉） |
| 2 | scope 拒绝 | write/ops 未授调用回 `scope_denied` 不静默放行；read 恒授；安全模式受限集外回 `safe_mode_limited`；只读打开态拒写 |
| 3 | 两段提交 | 高危件（永删/救援/快照恢复/ops 命令签发撤销等）无 dryRun 令牌回 `confirmation_required`；令牌绑参数哈希、60 秒过期、错参/过期/复用必拒 |
| 4 | 加密帧 | requiredTools 明文调用回 `e2e_required` 不降级；篡改/串帧回 `e2e_decrypt_failed` 不回退明文；读面带帧可选覆盖、旧客户端明文读路不变；relay 只见工具名与密文 |
| 5 | 声明越权 | 插件声明未知/测试专用/超 scope 工具安装期逐项点名拒绝；运行时调未声明工具双门拒；配对降权后超集工具经 scope 门拒；插件无权自授 |
| 6 | 签名篡改 | 改 manifest 任一字段/正文一字节验签必拒；索引条目与 manifest 不一致必拒；sha256 对账不等必拒；未签名非开发者模式必拒、开发者模式常驻标记 |
| 7 | 超时配额 | 死循环插件 5s 回 `plugin_timeout` 且宿主不崩、后续插件可跑；call 超 200 回 `plugin_quota_exceeded`；脚本/回包超 256KB 拒绝；单并发闸占位语义双端一致 |
| 8 | 事件 seq/背压/断线恢复 | seq 单调续增不回退（含跨进程）；队列超 200 丢最旧且 `dropped` 计数准；seq 跳变触发全量重同步；断线重连 flush 不丢不重（或重复可由 seq 去重）；吊销清订阅且不再产事件 |
| 9 | export_note 形态 | read 层单篇四格式 md/html/pdf/card，与生产导出同链同口径（区别于测试面 export_probe）；md/html 回传 `{id,title,format,content,bytes,docHash,missingFiles}`，pdf/card 只回元数据，`metaOnly` 只回字节/缺失附件/docHash 与 audit 完整性标记；不带分块参数上限 512KiB 超限回 `export_too_large` 不截断冒充完整；`offset`+`maxBytes` 分块续读逐块有界、`nextOffset` 续达全集、码点内偏移拒（metaOnly/pdf/card 不分块）；失败回 note_not_found/invalid_params/export_failed；加密帧可选覆盖 |
| 10 | 字节守卫与帧 | list/search/get 载荷 ≤261120B 裁页回游标、续读达全集，单件/单块超预算明示截断或文本分片；帧超 1MiB 回 `frame_too_large` 不静默丢 |
| 11 | 幂等 | 作用域=来源+工具+键；同参回放首次结果+`idempotentReplay`、异参 `idempotency_conflict`、异工具/异来源不干扰、失败不烧键、落盘 200 条/7 天 |
| 12 | owner 与子声明 | batch 子 op 逐件认声明；events/queue 跨插件不可见（poll 空/unsubscribe removed:false/queue 他人不可见） |
| 13 | relay 队列 | isError 记 failed 不记 done；无回包退避不堵 FIFO；attempts 封顶 5 转 dead 死信 |
| 14 | 双端同脚本 | core-subset 同一脚本双端跑、结果摘要逐项一致（平台字段除外）；未跑腿如实标注层级 |

| 15 | 计划面不冒充 | 三期三面启用段已落（命令位 slash 一面、触发调度、AI 注入），features 认声明∩授权/模块在位带形态明细，未开面（toolbar/noteMenu/home、shortcut 本端）不虚报；连接器只回待发载荷不冒充直发 |
| 16 | config 契约 | 带 config 声明签名包 Web 解析+验签过、换序同哈希；篡改 schema/整段增删验签拒；secret 带 default/key 重复/未知键/select options 缺失/label 与 option 含竖线/text default 含换行或竖线等负例同拒 `invalid_params`（作者工具同文案拒）；缺省 config 存量载荷逐字节不变；iOS cfg 段位置序、文案与竖线禁入源码静态对账（非 iOS 实跑）；`features.config` 实现段落地后双端回 true（Web 认模块在位） |
| 17 | config 实现 | Web config.js 实跑：非密存读/default 预填、secret AES-GCM 密文落盘无明文、脚本 get secret 恒 null/未声明 undefined、has/missingRequired、required 未填运行拒 `plugin_config_missing`、值校验负例（超 8192/select 越界/number 非有限/未声明 key 整批拒）、更新对账（type 变更删/换钥清 secret 非密保留）、卸载清全部、凭据槽绑定（单 secret 默认绑/多字段无绑 `net_credential_missing`/未填同码）、面板表单安全标记与同源风险注文案静态在位；iOS Keychain ThisDeviceOnly/表单标记/脚本面源码静态对账（非 iOS 实跑） |
| 18 | 三期契约 | 带命令位/触发/AI 声明签名包 Web 解析+验签过、换序同哈希；篡改任一面/整段增删验签拒、删 contributes 悬空引用声明拒；命令位未知位/触发隐私主题/预授权 shortcut/AI byok 缺槽或域名未声明等负例同拒 `invalid_params`（作者工具同文案拒）；缺省三面存量载荷逐字节不变；索引三面漂移点名；iOS p3 段位置序与值域字面源码静态对账（非 iOS 实跑）；启用段向量见 PHASE3 §3/§4/§5（命令位 slash 双端、触发调度、AI 注入，含负对照） |

## 一致共享审计收敛（2026-12-27）

双端逐面对照后收敛的漂移（conformance 行为
锁扩至 558 项实跑判定，含负对照）：

- Web 签名载荷缺 `net:`/`icon=` 段，索引
  28 件带 icon 插件 Web 验签全拒（旧宿主实
  测 0/28）；载荷式与 iOS/作者工具逐字对齐，
  conformance 以 Web 验签实跑全件锁。
- Web 包解析与 iOS parser 同口径同回码：字段/
  控制字符/id 字符集/apiVersion 主版本
  （`plugin_api_incompatible`）/uiDrive/
  network/icon 值域/空正文；未签名回
  `plugin_signature_required`，畸形钥/签回
  `plugin_signature_invalid`。
- Web 分发门序与 iOS 插件路同序同码：声明
  （`scope_denied`）→未知（`unknown_tool`）→
  测试面（`bridge_tests_disabled`）→安全模式
  受限集（`safe_mode_limited`，旧 Web 缺门）→
  层授权（read 亦须授，旧 Web read 恒放）→
  只读数据写（`read_only_mode`）；批量含删块
  入两段提交（旧 Web 可绕令牌直删）。
  safeLimited/twoStage/dataWrite 三集入
  REGISTRY 与 iOS 同名集 conformance 对账。
- iOS 补 `moment.data` 隔离区（旧 iOS 缺面、
  Web 独有）：同配额（256KiB/256 键/单值
  64KiB/键长 128）同回码，卸载随清，
  capabilities 双端同报 data 面。
- 导出菜单箭头语义双端一致（MD/HTML 入选项
  子面带 chevron，PDF/内容卡直接动作无）；
  MD/HTML 副标题明示「点按选形态与压缩/
  点按选压缩」自解释，五语单源 lang。

未收敛登记：Web capabilities 附加面
（implementedTools/events/queue 传输标注）为
诚实标注的加法面，iOS 无对应键；插件脚本
探询须容缺。Web 无开发者模式未签名安装面
（panel 恒验签拒绝），iOS 有；panel 错误文案
未覆盖新回码（invalid_params/
plugin_api_incompatible/
plugin_signature_required）走消息回落。

## Web 现状缺口登记（2026-12-27 宿主 API 一期合入后）
以下逐项未实现，不冒充已对齐；落码后逐项销账
并附验证层级。补齐批销账：`notes_batch`
（白名单子 op 六件、1..50、全成全败回滚回
`batch_rolled_back`）、`notes_search`（本地
子串扫描，非 FTS）、`diag_tail`/`diag_search`
（快照或 Diag localStorage 真源）、块写四件
（update/set-type/delete/move）、
`notes_restore_deleted`、`settings_get`
（语言/开关读本地真源、天气 key 只报状态）、
`editor_get_state`（快照在席面，无在席回
`seated:false`）、events/queue 本地形态
（见上节）；implemented 现行 48 件（生产面全集，61−13 测试专用；plugins_list/plugin_config_get 宿主专属，插件声明即拒）。验证层：
探针 `tests/probe_web_plugin_host.mjs`
（Playwright 本地 dist，断言数以探针输出
为准、不在本文写死；含 batch 回滚负对照、
events seq/dropped、queue 空态），conformance
四方对账 + 一期向量全绿（CI bridge 面）。

| 面 | 现状 | 缺口 |
|---|---|---|
| MCP 桥宿主 | 本地插件分发器（生产面全集）+ relay 设备端（配对/WSS/E2E 加密帧/events 封帧/queue 去重）+ 两段提交令牌 | 真 relay 联调与真浏览器 IDB 不可导出路径未验 |
| `bridge_wire` | `rust/apps/web/src/editor/hooks/bridge_wire.rs` 为编辑器内桥接线（持久化句柄、标题会话、桥消息循环等编辑器内部 hooks） | 非 MCP 面、非插件宿主，不得以其存在记 Web 桥已实现 |
| 脚本宿主 | Worker 沙箱+SAB 同步桥、验签载荷 net/icon 段与 iOS 逐字同义（28 件 Web 可验）、read 门强制、capabilities hostVersion/features/limits、confirm 暂停计时+限次/log 限速/超限回码、config 声明校验+cfg 载荷段、配置渲染/密钥存储（WebCrypto AES-GCM+IDB non-extractable 密钥）/脚本只读面/凭据槽解析（二期实现段，features.config 回 true） | uiDrive 四门 + 安全面注册表标记扫描与 moment.data 隔离区在位；双路端测（云端+内置浏览器）待部署后 |
| 插件分发 | 商店索引拉取→下载→sha256→验签→声明→确认链在位 | 链接直装/文件导入/更新检查在位（同校验链、semver 只升不降） |
| 加密帧 | 无 E2E 密钥对、无 `_e2e` 帧编解码 | relay 面 requiredTools 七件强制加密帧在位（本地插件豁免同 iOS localCall） |
| 事件订阅 | 本地形态在位（localStorage 订阅/seq/200 背压 dropped/双主题，未知主题拒） | relay 封帧与 diag.stream（ops 门）在位；本地形态常驻实时监听仍无（宿主运行时刻差分） |
| 离线队列 | 本地闭环在位（owner 隔离/封存落盘/排空重核/破坏性 fresh confirm） | 面板开页排空；常驻后台排空无（Web 形态如实） |
| export_note | MD 形态在位（core 导出同源快照，512KiB 上限，含 metaOnly audit 标记）；HTML 形态在 `snapshot.html`（id→html 映射）在位时回传；pdf/card 无对应生产链回 `tool_unavailable_on_web` 不冒充；md/html 带 `offset`/`maxBytes` 分块续读（metaOnly 时忽略分块参数） | Rust 快照供 html（最近 50 篇/4MiB 截断标注）+settings/rescue/ops/backup 供数；editor 在席信号未暴露恒 null |
| 一致性测试 | conformance 四方对账 + 一期向量 + 实跑 Web 宿主本体（28 件验签/篡改负对照/capabilities/read 门/events·queue owner/排空/索引变异/安全面扫描）+ Web 探针 + dual-script 机制（Web 腿实跑） | iOS 腿待设备/模拟器运行器实跑，未跑不记通过；探针待 dist 实跑 |
| AI 连接面（2026-12-27） | hero 唯一入口+状态合成句+启用开关+未配对引导；配对确认/二维码同会话两路、四层勾选（查看必选锁定、修改/维护/界面操控默认不勾）、过期重开/取消/失败回落、一次性客户端密钥卡；安全卡指纹+两段断开吊销+吊销结果；权限行+调整（期望∩配对上限），主页四层 2×2 格认同一有效集（已配对可原地调整期望、未配对只读呈现）；有效集单源（relay-client enabled/desired/relay cap，`relay.getState` 现读、面板 getState/state 双读回落），AI 与插件同受约束，未配对查看层亦拒、旧独立 grants 账退役；界面操控运行时横幅+一键停止（后续动作回 `ui_drive_stopped`）、坐标命中、安全面（面板/横幅/`data-moment-safety`/`data-safety` 注册表标记/alertdialog）免疫；连接面无最近动态行，高级面队列/记录/通知单处执行（插件调用账与 relay recentCalls 封顶 20 并入记录面、主页入口摘要认首条）；apply 回执+并发编辑拒绝、调用前快照刷新 | 真 relay 配对/真 AI 客户端密钥登记/真机 WebKit 未验；页面刷新后须打开扩展面板才装载宿主恢复连接（面板关闭后 socket 常驻），与 iOS 启动即连不同；iOS 系统权限页/实况活动/快捷指令在 Web 无对应物，不冒充 |
