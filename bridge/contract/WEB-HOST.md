# Web 同构宿主 API 对齐规格（阶段五）

跨端共享三层定死（`docs/MCP-BRIDGE-UPGRADE.md`
§五）：协议契约、脚本宿主 API、一致性测试。
本文是 Web 端接入同一契约的对齐规格 + 一致性
测试清单 + 现状缺口登记。iOS 侧为现行参照实现
（阶段三/四/五落码），Web 按本文逐项对齐，不另
立协议、不另立插件格式。一份插件脚本双端跑，
能力差异只经 `moment.capabilities()` 探询。

## 宿主 API（同名同义）

插件运行环境只注入冻结的 `moment` 对象，三件
与 iOS `MomentBridgePluginHost` 逐字同义：

```js
moment.call(tool, args)   // 同步语义，见下
moment.log(message)
moment.capabilities()     // -> {apiVersion, platform,
                          //     tools, timeoutSeconds,
                          //     maxCalls}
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
  `platform` Web 回 `"web"`（iOS 回 `"ios"`）；
  `tools` 为本插件当前有效工具集排序数组；
  `timeoutSeconds`/`maxCalls` 回实际生效上限，
  不回名义值。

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
  只收紧不放宽；未声明工具宿主门与分发器声明门
  双拒（`scope_denied`）；测试专用工具（uitest/
  scenarios/metrics/export_probe 族）永不入声明
  集、永不进插件 API。
- Web 配对面：Web 若作 MCP 设备端接入 relay，
  scope 语义与 iOS 同（read 恒授、write/ops
  配对勾选默认不授、吊销通道）；Web 本地插件
  调用不经 relay，加密帧面豁免口径同 iOS
  `localCall`（仅宿主单点传入，远程恒不豁免）。

## 沙箱隔离（Worker）

- 插件跑在专用 Web Worker：无 DOM、无页面
  全局、无 localStorage/IndexedDB 直达；宿主只
  经消息通道注入 `moment` 三件。Worker 内
  `fetch`/`importScripts`/动态 `import()` 须
  禁用或拦截（CSP + 宿主垫片双保险），脚本
  不得联网、不得下载第二段代码。
- 资源上限与 iOS 同值：执行超时 5s（Worker 可
  `terminate()` 强杀，强于 iOS deadline 门——
  语义同为回 `plugin_timeout` 且不崩宿主）、
  单次运行 `moment.call` 配额 200、脚本上限
  256KB、回包上限 256KB；单并发闸（同时只跑
  一个插件）。脚本异常隔离回
  `plugin_script_error`。
- 插件数据隔离区随卸载删除，插件间互不可见；
  存储配额与键命名空间按 plugin id 隔离。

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
- 离线队列两件同为本地形态：`queue_list`/
  `queue_result` 只读 localStorage
  （`moment_web_plugin_queue_v1`）条目，
  空队列如实回 `{items:[],pending:0}`，
  未知 queueId 回 `queue_not_found`，过期
  pending 读时转 `expired`；入队写面
  （`_queue` 标记）Web 未建，capabilities
  以 `queue.enqueue:false` 标注。

## 一致性测试清单

双端同脚本对照跑 + 负对照；每项标验证层级，
未跑项不记通过。静态对账先行：
`node bridge/contract/conformance.mjs`（清单/
scope/requiredTools/插件索引实读对账，exit code
判绿）。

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
| 9 | export_note 形态 | read 层单篇 MD/HTML 回传 `{id,title,format,content,bytes,docHash,missingFiles}`；上限 512KiB 超限回 `export_too_large` 不截断冒充完整；与生产导出同链同口径（区别于测试面 export_probe）；加密帧可选覆盖 |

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

## Web 现状缺口登记（2026-12-26 工具分发补齐批后）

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
（见上节）；implemented 现行 46 件（生产面全集，59−13 测试专用）。验证层：
探针 `tests/probe_web_plugin_host.mjs` 32/32
（Playwright 本地 dist，含 batch 回滚负对照、
events seq/dropped、queue 空态），conformance
四方对账全绿。

| 面 | 现状 | 缺口 |
|---|---|---|
| MCP 桥宿主 | 本地插件分发器 46 件 + relay 设备端（配对/WSS/E2E 加密帧/events 封帧/queue 去重）+ 两段提交令牌 | 真 relay 联调与真浏览器 IDB 不可导出路径未验 |
| `bridge_wire` | `rust/apps/web/src/editor/hooks/bridge_wire.rs` 为编辑器内桥接线（持久化句柄、标题会话、桥消息循环等编辑器内部 hooks） | 非 MCP 面、非插件宿主，不得以其存在记 Web 桥已实现 |
| 脚本宿主 | Worker 沙箱+SAB 同步桥、验签/声明/超时配额/confirm/log/capabilities 在位 | uiDrive 四门（声明∩grants.ui∩宿主钩子，安全面拒）与 moment.data 隔离区在位 |
| 插件分发 | 商店索引拉取→下载→sha256→验签→声明→确认链在位 | 链接直装/文件导入/更新检查在位（同校验链、semver 只升不降） |
| 加密帧 | 无 E2E 密钥对、无 `_e2e` 帧编解码 | relay 面 requiredTools 七件强制加密帧在位（本地插件豁免同 iOS localCall） |
| 事件订阅 | 本地形态在位（localStorage 订阅/seq/200 背压 dropped/双主题，未知主题拒） | relay 封帧与 diag.stream（ops 门）在位；本地形态常驻实时监听仍无（宿主运行时刻差分） |
| 离线队列 | 本地形态只读查询在位（queue_list/queue_result，空队列如实回） | 入队写面在位（pending 上限 50/TTL 钳制/过期） |
| export_note | MD 形态在位（core 导出同源快照，512KiB 上限）；HTML 形态在 `snapshot.html`（id→html 映射）在位时回传 | Rust 快照供 html（最近 50 篇/4MiB 截断标注）+settings/rescue/ops/backup 供数；editor 在席信号未暴露恒 null |
| 一致性测试 | conformance 四方对账（iOS/relay/Web/索引）+ Web 探针 32/32 | 双端同脚本对照跑未建 |
