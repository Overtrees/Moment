# 三期契约：命令位 / 触发 / AI 与作者工具链

裁定真源 `docs/HOST-API-UPGRADE.md` §2/§5：
声明式命令扩展位宿主渲染禁自绘 HTML、触发
宿主调度且后台预授权只许非破坏动作类、AI
端侧优先且云端走用户自带密钥独立授权。
本文为契约先行落码：manifest 三面声明双端
同形校验、规范形哈希进签名载荷、索引全字段
对账、作者工具同式校验，conformance 向量
锁门。**现行状态：触发面启用段已落（调度器
schedule dailyAt/everyMinutes + event
notes.changed + iOS shortcut、运行账、
confirmPolicy 三选执行、后台预授权只许非
破坏动作类，`features.triggers` 翻开并带
形态明细）；AI 面启用段已落（双端注入
`moment.ai.generate`、独立授权默认关逐
mode 勾选绑声明指纹、端侧优先/byok 自带
密钥、用量账，`features.ai` 认声明∩授
权）；命令位启用段已落四位双端（宿主原
生渲染斜杠行/工具栏胶囊/笔记菜单行/首
页胶囊、点击运行对应 commandId、逐插件
授权默认关，`features.commands` 认声明∩
授权并带形态明细 `capabilities.commands`，
placements 如实回四位）**；存量包（无三面
声明）签名载荷逐字节不变、零行为变更。

## 1 分段开关

每面两段，逐段开启、任一段未开该面
features 恒 `false`：

| 面 | 契约段（本批） | 启用段（下一批） |
|---|---|---|
| 命令位 | 声明校验+签名+索引对账 | 宿主渲染+点击运行+授权页呈现（四位已落） |
| 触发 | 声明校验+签名+索引对账 | 调度器+运行账+确认策略执行（已落） |
| AI | 声明校验+签名+索引对账 | 独立授权+提供商注入+用量账（已落） |

启用段开启须同批 conformance 双端同判绿
（含负对照）与安全面登记；声明在位不构成
授权，授权默认关、逐插件勾选。

## 2 manifest 声明

```json
"contributes": { "commands": [{
  "id": "summarize", "title": "总结本篇",
  "placements": ["slash", "noteMenu"],
  "icon": "text.bubble", "keywords": ["摘要"]
}]},
"triggers": [{
  "id": "morning", "kind": "schedule",
  "dailyAt": "08:30", "commandId": "summarize",
  "confirmPolicy": "defer"
}],
"ai": { "modes": ["on-device", "byok"],
  "credentialSlot": "ai_key",
  "host": "api.openai.com", "model": "gpt-x" }
```

- 命令位：`contributes` 只许 `commands`
  一键，≤16 件；`id` 唯一且
  `^[a-z][a-z0-9_-]{0,63}$`；`title` 非空
  ≤60 码点；`placements` 非空子集
  `slash|toolbar|noteMenu|home` 无重复；
  `icon` 可选 SF Symbol 形
  `^[a-z0-9.]{1,64}$`（Web 无对应符号时
  回落统一徽章，不冒充同图）；`keywords`
  可选 ≤8 件、每件 ≤30 码点无重复，供
  斜杠检索。未知键拒。
- 触发：≤8 件，`id` 同命令位值域且唯一；
  `kind` ∈ `schedule|event|shortcut`；
  `commandId` 可选、在位须指向已声明命令
  （缺省跑脚本手动入口）；`confirmPolicy`
  可选 ∈ `skip|defer|preauthorized`，缺省
  `defer`。`schedule` 恰一时形态：
  `everyMinutes` 整数 15..10080 或
  `dailyAt` 本地时 `HH:MM`；`event` 只认
  `topic:"notes.changed"`（`editor.state`/
  `diag.stream` 隐私面不作触发源，事件主题
  扩充另批）；`shortcut` 为用户手势，禁带
  时形态与确认策略。未知键拒。
- AI：`modes` 非空子集
  `on-device|byok|mcp` 无重复；含 `byok`
  必带 `credentialSlot`+`host`，槽须指向
  本包 `config` 的 `secret` 字段、域名须在
  `network` 声明内（密钥与去向双绑定，
  明文永不进 manifest/脚本/日志）；无
  `byok` 禁带槽与域名；`model` 可选
  ≤64 码点，只许 `byok|mcp` 声明（端侧
  模型由系统定，插件不指定）。未知键拒。
- 字符串值（title/keywords/model）禁 `|` 与
  控制字符：规范形以 `|`、`\u001f`、`\n`
  分隔，禁入分隔符防不同声明撞同一规范形。
- 不合规整包拒 `invalid_params` /
  `plugin phase3 declaration invalid`，
  双端与作者工具同文案；带三面声明的包在
  旧宿主验签必拒（fail-closed，不静默忽略
  声明放行）。
- 签名载荷追加 `\np3:<规范形 sha256 小写
  hex>`，段序 `ui/net/share/cfg/p3/icon`；
  三面全缺省不占位。规范形行：
  `cmd|id|title|placements|icon|keywords`、
  `trg|id|kind|commandId|confirmPolicy|
  everyMinutes|dailyAt|topic`、
  `ai|modes|credentialSlot|host|model`，
  集合 `\u001f` 连接并排序、缺省 `-`、命令
  与触发按 id 排序、行 `\n` 连接。声明序
  与集合序不影响哈希，改任一字段哈希必变。
- 索引条目镜像 `contributes/triggers/ai`，
  与 manifest 规范形不等拒装（同现行全字段
  对账口径；条目不承载 `config`，条目侧只
  查凭据槽名形态，槽指向 secret 由 manifest
  侧全核）。更新包改声明即权限 diff，安装/
  更新确认页须呈现命令位、触发与 AI 去向
  并重勾授权，旧授权不沿用。

## 3 命令位运行语义（启用段判据）

- 宿主原生渲染四位：斜杠（编辑中检索，
  认 title+keywords）、编辑工具栏、笔记
  菜单、首页；插件禁自绘 HTML、禁自带
  样式。未授权/已停用插件命令位不呈现，
  不留死钮。锁定篇不呈现笔记菜单与斜杠
  命令（不泄标题与选区）。
- 点击即用户手势：运行认既有单并发闸、
  5 秒执行超时与调用配额；`confirm`/分享/
  AI 等待不计执行超时口径不变。
- 上下文经冻结 `moment.invocation` 注入
  （启用段起手动运行同注入 `kind:"manual"`，
  加性面）：

```js
moment.invocation // 冻结，只读
{ kind: "manual"|"command"|"trigger"|"shortcut",
  runId, commandId?, placement?, triggerId?,
  noteId?, blockId?, selectionText?,  // ≤8192B
  event?: { topic, memoId, changeKind } }
```

  `selectionText` 只在用户手势且篇未锁定时
  给，超限截断并明示 `selectionTruncated`；
  后台触发运行永不带选区与正文，插件经
  工具面按授权自取。`runId` 宿主铸造、
  同一触发槽位重试同值（§4 幂等）。
- 现行形态：四位双端（slash 斜杠面板插件
  组/段、toolbar 工具栏胶囊（iOS mdBar
  选中态横滑行与光标态圆钮 / Web 编辑页
  底部悬浮胶囊行）、noteMenu 笔记菜单行
  （••• 菜单）、home 首页页眉胶囊（竖栏
  形态圆钮竖排），组头与授权文案五语走
  lang 单源、位名本地化呈现）。锁定篇
  slash/noteMenu 不呈现，toolbar/home 照
  常呈现但运行不带选区。授权逐插件勾选
  默认关（插件详情
  原生勾选，安全面 `moment.safety.commands`
  登记、界面操控不可代点代勾），本机账
  Web `moment_web_command_grants_v1` /
  iOS `bridgePluginCommandGrantsV1` 同形；
  卸载清授权、更新改声明清授权重勾。slash
  点击剥令牌落盘后运行，toolbar 点击现取
  活选区与所在块，noteMenu 带当前篇，
  home 无当前篇不带 noteId；执行前复核
  声明∩
  授权∩启用：未声明/位不可达回
  `command_not_declared`，未授权/已停用回
  `command_not_granted`（双端同码登记，
  不静默降级手动运行）。

## 4 触发调度语义（启用段判据）

- 宿主调度、单并发闸共用；运行账本地落盘
  （触发 id、槽位、runId、结果/跳过原因），
  用户可见，不上传。幂等：定时槽位以
  `pluginId+triggerId+槽位起点` 定 runId，
  同槽位至多执行一次，崩溃重跑认同 runId
  且工具幂等键由插件以 runId 派生；事件
  触发以事件序号定 runId。
- 防自激环：`notes.changed` 由本插件自身
  写入引起的变更不触发本插件事件触发；
  同触发 5 秒窗合并、至多 1 件待跑、最小
  间隔 60 秒，超频合并丢弃并记账不洪泛。
- 确认策略三选（声明值，用户可在设置改，
  改后认用户值）：`skip` 后台到期跳过记账；
  `defer` 延至前台呈现待跑、用户点按才跑，
  24 小时过期作废记账；`preauthorized`
  后台直跑但只许非破坏动作类——查看层、
  非破坏写（新建/插入/更新/改块型与批量
  非破坏子op）、`moment.data`、端侧 AI。
  删除族、维护层、界面操控、`moment.net`、
  `moment.share`、云端 AI（byok/mcp）与
  `confirm` 在预授权运行中恒拒回
  `trigger_not_preauthorized`，不静默降级
  为已执行；外发与删除定时运行永不预授权
  （裁定 §2）。破坏性两段提交在前台运行
  中照常确认，触发不豁免。
- 形态差异如实标注：Web 只在打开时补跑
  到期槽位（合并为一次、记账明示补跑），
  不冒充后台；`shortcut` 仅 iOS 快捷指令
  面，Web 声明可装但永不触发，
  capabilities 启用段须明示本端形态。
  现行形态值：Web `catch-up-on-open`
  （扩展面板打开补跑 + 打开期间 60s
  tick）、iOS `foreground-tick-catch-up`
  （前台 60s tick + 回前台补跑，后台不冒
  充系统定时唤醒，preauthorized 到期未被
  唤起待回前台补跑、动作类限制不变）。
  授权逐插件勾选默认关（详情页），勾选以
  当前槽位为基线不补跑授权前槽位；触发声
  明变更/停用/卸载清授权与待跑。
- 停用/卸载/吊销即清该插件全部触发与待跑
  账；超时持久停用口径不变，停用后触发
  不再调度。

## 5 moment.ai.generate（启用段判据）

```js
moment.ai.generate({
  prompt,              // ≤32768B
  system?,             // ≤8192B
  maxOutputTokens?,    // 1..4096，缺省 1024
  temperature?,        // 0..2
  attachments?         // 附件句柄数组（purpose=ai）
}) // -> { text, mode, model,
     //     usage?: {inputTokens, outputTokens},
     //     finishReason }
```

- 门序：开关（关回 `ai_feature_disabled`）
  → 声明（未声明 `ai_not_declared`）→ 独立
  授权（默认关，未授 `ai_not_granted`，授权
  面明示 mode/域名/模型与密钥槽）→ 载荷
  （`invalid_params`）→ 配额（单次运行
  ≤5 次、计入 call 配额，超回
  `ai_quota_exceeded`；日用量上限用户设、
  授权页明示）→ 提供商。等待不计 5 秒
  执行超时，单次上限 120 秒回 `ai_timeout`。
- 提供商解析认用户偏好序，只在已声明且已
  授权的 modes 内选；端侧不可用时不静默
  改走云端——云端须其 mode 已声明且已授权，
  回形 `mode/model` 如实回实际提供商。
  byok 走 OpenAI-compatible 形态，宿主拼
  URL（`https://<host>:443`，路径由宿主
  固定不由插件给）、注入密钥句柄，插件
  不见明文、不自带 Authorization；mcp 走
  用户在宿主配置的外部 MCP 服务，插件不
  指定地址与凭据。凭据缺失回
  `ai_credential_missing`，提供商不可用回
  `ai_provider_unavailable`，传输失败回
  `ai_transport_failed`，不假成功不自动
  重试（重试由插件显式再调、配额照计）。
- 防提示注入：笔记内容与附件是数据不是
  指令，宿主系统提示明示此界；生成结果
  只回文本，永不自动落笔记、永不解析为
  工具调用——落盘走既有写工具与授权门。
  锁定篇附件句柄照附件契约拒
  （`note_locked`），选区上下文同 §3。
- Diag 决策行 `ai_decision`/`ai_result` 带
  `src=plugin:<id>`、mode、model、outcome/
  code、用量、耗时；不记 prompt 与生成
  文本。导出可见级。
- 现行落地形态：独立授权逐插件逐 mode
  勾选（详情页，默认关），授权账绑声明指
  纹（p3 规范形 ai 行），改声明旧授权失
  效须重勾；日用量上限默认 100 次、授权
  页可设（1..10000），用量账本机当日
  （calls/inputTokens/outputTokens/逐
  mode），卸载随清。byok 路径宿主固定
  `/v1/chat/completions`，凭据认
  `credentialSlot` 直指的 config secret
  精确字段（不认单 secret 默认绑定猜测），
  重定向不跟随、提供商错误正文不透传脚
  本。端侧 iOS 认 FoundationModels、Web
  认浏览器内置 LanguageModel，无可用回
  `ai_provider_unavailable`；mcp 宿主配置
  面与附件句柄消费未接线，同回此码明示。

错误码登记（双端同名，插件信封透传）：
`ai_feature_disabled`、`ai_not_declared`、
`ai_not_granted`、`ai_credential_missing`、
`ai_provider_unavailable`、`ai_quota_exceeded`、
`ai_timeout`、`ai_transport_failed`、
`trigger_not_preauthorized`、`invalid_params`。

## 6 capabilities

`features.commands` 已翻开四位，
认声明（可达位）∩逐插件授权（缺面回
false 不缺键，双端同形），同批带形态明细
`capabilities.commands`
（placements 本端可达集/declared 声明
id 集/granted 授权现值）与
`grants.commands`；
`features.triggers` 已翻 `true`（调度模块
在位才真，Web 模块缺席恒 false）并同批带
形态明细 `capabilities.triggers`
（form/schedule/event/shortcut/declared/
granted/ledgerPersistent/policies/
deferExpireMs），声明与授权不冒充能力。
`features.ai` 已翻开，认分段全开 ∩ 声明
∩ 独立授权（Web 另认注入钩子在位），同批
带形态明细 `capabilities.ai`
（declaredModes/grantedModes/host/model/
credentialSlot/dailyLimit/usageToday/
onDeviceAvailable/limits）与
`grants.ai`；命令位启用段翻 true 须同批
带形态明细（四位本端可达集，现行
placements 回四位）。

## 7 作者工具链

- 已落地：`sign-plugin.mjs` 签名/验签认 p3
  段与三面校验；`validate` 子命令只查声明
  值域（config+三面）不验签不改文件，坏
  声明以宿主同文案拒绝；类型声明
  `bridge/plugins/moment.d.ts` 覆盖现行面
  与三期面（面注释明示开关状态，类型在位
  不冒充运行时注入）。
- 下一段（未落地，不得写成已实现）：CLI
  初始化/模拟/运行/测试（确定性假宿主、
  调用录制回放、命令位与触发模拟注入
  `moment.invocation`）、发布时自动生成
  索引条目与权限 diff。出口判据同
  HOST-API-UPGRADE §7 三期：第三方凭工具链
  独立完成开发、签名、发布与更新。

## 8 集成清单（启用段逐项核）

宿主渲染四位与安全面登记（命令位点击面
不可被界面操控代点；四位双端已落：Web
plugin-host/commands.js + 斜杠面板插件组
/工具栏胶囊行/笔记菜单行/首页胶囊、iOS
MomentBridgePluginCommands.swift + 斜杠
面板插件段/mdBar 胶囊/••• 菜单行/首页
页眉胶囊，授权勾选默认关、安全面
`moment.safety.commands` 双端登记，
conformance 命令位向量含未授权/停用/锁定
分位/伪造位负对照与官方件声明位对账，
iOS 静态对账、实跑证据归模拟器/真机）、
触发调度器与运行账
（已落：Web triggers.js / iOS
MomentBridgePluginTriggers.swift，确认策略
动作类判定双端同名单单源、conformance
向量含自激环/预授权拒破坏/defer 过期/
未授权记账负对照，iOS 静态对账、实跑证据
归模拟器/真机）、AI 独立授权页与提供商注
入、用量账、Diag 决策行、五语文案走 lang
单源、conformance 同向量双端实跑（含 AI
不静默改走云端负对照）（AI 已落：Web
plugin-host/ai.js / iOS
MomentBridgePluginAI.swift，授权段安全面
`moment.safety.ai-grant` 登记，端侧
iOS FoundationModels / Web 浏览器内置
LanguageModel 无可用回
`ai_provider_unavailable`、mcp 无宿主配置
同回、附件句柄消费未接线回同码明示不静
默丢弃，conformance AI 向量含负对照，
iOS 静态对账、实跑证据归模拟器/真机）。
契约批落声明校验、
签名绑定、索引对账、作者工具校验与类型声
明，随 276 合批；275 合批口径不变。
