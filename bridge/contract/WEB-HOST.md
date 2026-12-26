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

- 插件格式同 iOS：单文件 `.moment-plugin.js` +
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

## Web 现状缺口登记（2026-12-26 实读）

以下逐项未实现，不冒充已对齐；落码后逐项销账
并附验证层级。

| 面 | 现状 | 缺口 |
|---|---|---|
| MCP 桥宿主 | Web 无 MCP 桥：无工具分发器、无配对/scope 面、无 relay 设备连接 | 全缺：工具清单/scope 门/两段提交/快照管线/Diag 记行均未建 |
| `bridge_wire` | `rust/apps/web/src/editor/hooks/bridge_wire.rs` 为编辑器内桥接线（持久化句柄、标题会话、桥消息循环等编辑器内部 hooks） | 非 MCP 面、非插件宿主，不得以其存在记 Web 桥已实现 |
| 脚本宿主 | 无 Worker 沙箱、无 `moment.call/log/capabilities` 注入 | 全缺：包解析/验签/安装确认页/启停管理/超时配额均未建 |
| 插件分发 | 无索引拉取/下载/对账/确认链 | 全缺（规范见 `bridge/plugins/INDEX.md`，客户端未落） |
| 加密帧 | 无 E2E 密钥对、无 `_e2e` 帧编解码 | 全缺：requiredTools 面 Web 不可调 |
| 事件订阅 | 无 events 三件、无订阅落盘/seq/背压 | 全缺（契约见上，Web 未接入） |
| export_note | Web 有生产导出链（产品面），无桥工具形态回传 | 工具面未建：`{id,title,format,content,bytes,docHash,missingFiles}` 形态与 512KiB 上限口径待接 |
| 一致性测试 | conformance 脚本只对账 iOS/relay/索引三面 | Web 面入册后脚本扩 Web 清单源，清单第 1 项扩为四方对账 |
