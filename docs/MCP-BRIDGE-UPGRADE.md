# Moment 扩展（MCP 桥）全面升级方案

定名（2026-12-26 用户裁定）：用户面名称
「Moment 扩展 / Moment Extensions」，MCP 协议
字样作副标题保留；代码标识符 MomentBridge
不动，历史账不改。

立项：2026-12-26 用户裁定——MCP 桥不再只是测试/运维，
定位自动化 + AI 接口 + 可拓展性，脚本式插件生态
（档二），桥本体作宿主 API 面。本文件记现状盘点、
目标架构与各阶段落地账；宿主 API 裁定口径、分期
与出口判据以 `docs/HOST-API-UPGRADE.md` 为真源。

裁定（2026-12-26 用户按推荐）：A 端到端加密帧
（正文写经 relay 只转发密文）；B 自有 Git 索引
分发（签名+评审、轻运营）；C 工具级声明叠三层
scope（插件逐工具申请、运行时取交集）；D 顺序
二→三→四→五。阶段二可达性已落码：桥入口提升
根设置数据组直达（高级页桥行保留同目的地）、
未配对引导卡、锁 [302]；真机直连待用户一趟
（开桥→配对→只读三工具判据）。

## 一、现状盘点

### 1.1 桥本体已在生产包（前提纠正）

桥本体 15 文件 6,177 行无门控恒编入生产包
（`MomentBridge.swift` 964 协调器、`MomentBridgeTools.swift`
762 分发器、Protocol 259、Transport 119、Pairing 432、
Settings 615、ReadTools 420、WriteTools 431、
WriteSupport 453、EditorTools 326、SettingsTools 134、
Ops 604、OpsCommand 487、Restore 143、QR 28）。
被 `MOMENT_BRIDGE_TESTS` 隔离的只有 UITest/Scenarios/
ExportProbe 测试面 55 文件 35,434 行（二进制 +1.37MB，
生产包不含）。268 包实测命中 `bridge_status`、
`notes_get`、`diag_tail` 标记。

### 1.2 47 工具能力矩阵

协议版本钉 MCP 2025-06-18，设备面承载原始 JSON-RPC
帧（自定义设备传输，非标准 MCP 传输），清单哈希
manifestHash 与中继 worker、连接器 manifest 三方对账。

| 层 | 件数 | 工具 | 生产可用性 |
|---|---:|---|---|
| read | 17 | bridge_status、app_state、diag_tail、diag_search、notes_list、notes_search、notes_get、settings_get、editor_get_state、ops_get_effective、ops_get_sources、ops_validate、ops_command_preview、ops_command_status、rescue_status、ops_refresh 等 | 配对即授 |
| write | 10 | settings_set_language、settings_set_toggle、settings_clear_weather_key、notes_soft_delete、notes_restore_deleted、editor_delete_block、editor_move_block、editor_open、editor_focus_block、editor_save_now | 配对勾选、默认不授 |
| ops | 9 | notes_delete_permanent、rescue_try_normal_start、rescue_arm_safe_mode、rescue_clear_caches、rescue_open_readonly、backup_restore_snapshot、ops_command_issue、ops_command_revoke 等 | ops scope + 多数两段提交 |
| 测试专用 | 13 | uitest_* 4、scenarios_* 3、metrics_* 4、export_probe、export_fail_probe | 生产包回 `bridge_tests_disabled` |

未入册（有意缺席，调用回 unknown_tool）：正文级写
`notes_create`、`editor_insert_block`、
`editor_update_block`、`editor_set_block_type`，
待端到端加密专项评审（`MomentBridgeProtocol.swift:28`）。
这是 AI 拓展面当前最大缺口：能读、能删、能移块，
不能新建/写正文。

### 1.3 scope 守卫与 relay 链路

- 默认关：`bridgeEnabled` 缺省 false，关时不连接。
- 配对授权：设置页显式点按确认，read 恒授、
  write/ops 默认不勾；客户端密钥一次性展示不落盘。
- relay：`moment-bridge.overtrees.workers.dev`
  （Cloudflare Worker + DO 会话室，与 moment-ops
  不同域）；WSS 出站 + challenge 签名应答 +
  resume 令牌；scopes 由 relay welcome 回带存 Keychain。
- 前台：进后台发 presence=background、socket 挂起
  不假装在线；回前台探活 2 秒判死重连；心跳
  20s/超时 50s。单帧上限 1MiB，Diag 回读上限 256KiB。
- 纵深：安全模式受限集 9 件、OPS 指令可禁桥、
  只读打开态拒写、写操作快照先行+幂等+docHash
  乐观并发、不可逆操作两段提交（dryRun 令牌绑
  参数哈希 60 秒）。

缺口：①桥入口在设置高级页深处，默认关+未配对时
AI 侧只见离线无引导；②正文写工具缺席；③metrics
隔离使真机性能量测不可达（可接受）。

### 1.4 脚本宿主可行性

- JavaScriptCore 是 iOS 系统框架（iOS 7 起），
  `JSContext` 可直接链接，无需打包引擎，体积增量
  仅宿主胶水代码。App 内现无 JSC 使用（WKWebView
  仅测试面 ExportProbe 用），属新增面。
- JSC 无 DOM、无文件系统、无网络（除非宿主注入），
  天然沙箱：脚本只能调用宿主注入的 API 对象。
  可设执行超时（watchdog 终止）、内存与调用次数
  上限、禁止 eval 嵌套下载代码。
- 宿主 API 面设计：以桥本体工具分发为单源——脚本
  内 `moment.call(tool, args)` 与 MCP 工具同路
  分发、同 scope 校验、同 Diag 记行，不开第二条
  权限通道。脚本权限 = 安装时声明的 scope 子集 ∩
  配对授权，运行时逐调用校验。
- Web 端同构：Web 本身 JS 环境，脚本插件可同格式
  运行于 Worker/隔离上下文，宿主 API 同名同义；
  双端插件一份脚本两端跑（能力差异以
  `moment.capabilities()` 探询）。

## 二、目标架构

```
AI 模型 / 自动化客户端
        │ MCP (JSON-RPC)
   relay (Worker+DO) ── 签名鉴权、scope 回带
        │ WSS
┌─ Moment App ─────────────────────────────┐
│ 桥本体 = 宿主 API 面                      │
│  ├─ 工具分发器（scope 校验、两段提交、    │
│  │   快照/幂等、Diag 记行）               │
│  ├─ MCP 工具面（47 件 + 正文写补齐）       │
│  └─ 脚本宿主（JSC 沙箱）                  │
│       └─ 插件脚本 ── moment.call() ──┐   │
│  产品模块 Library/Diag/Ops/Editor ◀───┘   │
└──────────────────────────────────────────┘
```

原则：单一分发单源（MCP 调用与脚本调用同路）、
权限只收紧不放宽（插件 scope ⊆ 配对 scope）、
测试面继续隔离（UITest/Scenarios/ExportProbe
不进生产、不进插件 API）。

### 2.1 MCP 工具面补齐

- 正文写四件入册（加密口径见 §四裁定项 A）。
- 批量/事务面：`notes_batch`（多操作一事务、
  全成全败或逐项回报）供 AI 整理场景。
- 事件订阅面：笔记变更/编辑状态事件推送
  （MCP notification），自动化免轮询。
- 导出面生产化：`export_note`（MD/HTML 文本
  回传，区别于测试用 export_probe）。

### 2.2 脚本插件格式

- 包格式：单文件 `.mplugin` + 头部
  manifest 注释块（id、name、version、apiVersion、
  scopes 声明、作者、签名）。后缀 2026-12-26
  裁定由 `.moment-plugin.js` 改 `.mplugin`；
  旧后缀兼容一版（本地导入/链接直装可读、
  已装存储自动迁新名、商店索引恒新后缀），
  下一版退役。文件头标识与签名载荷
  `moment-plugin-v1` 非后缀、不改，存量签名
  与 sha256 不受改名影响。
- 版本：apiVersion 语义版本，宿主按主版本兼容
  矩阵拒载不兼容插件并明示原因。
- 签名：Ed25519 作者签名，宿主验签后才安装；
  未签名插件仅开发者模式可装且常驻标记。
- 分发：见 §四裁定项 B（本地导入 / 自有仓库 /
  relay 分发三选）。
- 生命周期：安装（验签+scope 确认页）→ 启用 →
  触发（手动/事件/定时，定时受 iOS 后台限制
  仅前台与 BGTask 窗口）→ 停用/卸载（数据
  隔离区随删）。

### 2.3 权限模型与 scope 合流

现有 read/write/ops 三层 scope 不动，插件权限
在其上收紧：插件 manifest 声明 scopes，安装时
用户逐项确认，运行时有效权限 = 插件声明 ∩
配对授权 ∩ 桥总开关。写/ops 工具经插件调用
仍走两段提交与快照管线；插件无权自授、无权
调用测试专用工具、无权访问其他插件隔离区。
每次插件调用 Diag 记行带 plugin id（src 面
新增 `plugin:<id>`），可审计可吊销（单插件
停用不影响桥本体）。

### 2.4 安全边界

- 脚本沙箱：JSC 无 DOM/FS/网络，宿主只注入
  `moment` 对象；执行超时与调用配额硬上限；
  脚本异常不崩 App（JSContext 隔离 + 结果
  校验）。
- 数据面：notes_get/diag 经 relay 转发，relay
  为信任点；正文写入册后写面同理，加密口径
  决定 relay 可见性（§四 A）。
- 密钥面：配对密钥泄漏后 write/ops 滥用风险
  由吊销通道（disconnectAndRevoke）兜底；
  插件签名密钥与配对密钥分离。
- 耗电：桥开启且 App 前台才有 WSS+心跳；
  脚本定时触发受系统后台窗约束，不常驻。

## 三、阶段划分

| 阶段 | 内容 | 体积账 | 风险 | 验证账 |
|---|---|---|---|---|
| 一（本线） | 盘点+方案文档 | 0 | 无 | 文档核销 |
| 二 | 桥可达性：设置页桥入口提升、配对引导、真机直连复证；metrics 四件评估生产化 | 约 0（UI 文案级） | 低 | 真机配对一趟、L2 锁 |
| 三 | 正文写四件入册（按裁定 A 口径）+ export_note + 批量面 | 工具实现约 600–1,000 行，压缩增量约 30–50KB | 中（写面扩大） | L1 行为锁：快照/幂等/docHash/两段，景定向 |
| 四 | 脚本宿主：JSC 沙箱、moment.call 单源分发、插件格式/验签/安装页、权限合流 | 宿主胶水约 800–1,200 行，约 40–60KB；JSC 系统框架零打包 | 中高（新执行面） | 沙箱逃逸负对照、scope 越权负对照、超时终止锁、L1/L2 分级 |
| 五 | 事件订阅 + Web 同构宿主 + 插件分发渠道（按裁定 B） | 双端各约 500 行 | 中 | 双端同脚本对照跑、事件时序锁 |

每阶段独立合入出包，不攒批；阶段三/四触 L1
数据面，判定按 diff 定向选景，断言锁行为带
负对照（越权调用必拒、未签名必拒、超时必终止）。

## 四、裁定项（已裁定，见文首）

**A. 正文写工具加密口径**（阶段三前置）
1. 明文经 relay（现状读面同口径）：实现最简，
   relay 可见正文写内容。
2. 端到端加密帧（客户端公钥加密、relay 只转发
   密文）：relay 不可见，需密钥管理与多客户端
   分发设计，工期最长。
3. 仅本地/局域网直连写（relay 只读、写走
   本地通道）：折中，AI 云端场景受限。

**B. 脚本分发渠道**（阶段五前置，阶段四可先
本地导入）
1. 本地文件导入（分享表单/文件 App）：零运营，
   无生态发现面。
2. 自有 Git 仓库索引：作者 PR 入册，签名+评审，
   轻运营。
3. relay 分发服务：发现/更新/吊销齐全，运营与
   合规成本最高。

**C. 权限模型粒度**
1. 沿用 read/write/ops 三层（插件声明到层）。
2. 细到工具级声明（插件逐工具申请，确认页
   更长、审计更细）。

**D. 阶段顺序**：二→三→四→五 是否照此推进，
或脚本宿主（四）先于正文写（三）。

## 五、非目标与跨端共享口径（2026-12-26 裁定补记）

- 原生 dylib 插件列非目标/远期项：跨端不共享、
  ABI 绑定主包版本、安全无沙箱（加载即全权限），
  不作生态主路；脚本式（档二）为生态主路。
  高性能场景远期可加原生扩展档，逐个审核签名，
  不开放任意下载加载。
- 跨端共享三层定死：协议契约（工具清单/帧格式/
  scope 语义）、脚本宿主 API（`moment.call` 同名
  同义）、一致性测试（同脚本双端对照跑）。未来
  原生客户端按契约接入，不另立协议。
- 插件死循环进程隔离列远期项（2026-12-27
  裁定：真机小包未批准、登记远期）：现状 JSC
  无公开中断 API，纯计算死循环线程无法强杀；
  短期收口为超时即持久停用该插件、手动再启
  用，deadline 门与单并发闸占位状态明示。路
  线预研与未证项见
  `docs/PLUGIN-PROCESS-ISOLATION.md`，启动须
  另行批准；迁移时宿主 API 面不变、插件无感知。

## 六、阶段三落地账（2026-12-26）

正文写四件 + `notes_batch` 入册（清单 52 件，
write 层配对勾选默认不授），实现
`MomentBridgeBodyTools.swift`（守卫链与块级
结构写同体：docHash 乐观并发、在席 memo_busy、
快照先行、回读校验；块型限文本族/列表/
divider，媒体卡构造不在面）与
`MomentBridgeBatch.swift`（六件白名单、全成
全败、强制快照、失败整批回滚
`batch_rolled_back`、含删块批两段提交合流）。

端到端加密帧 v1（`MomentBridgeCrypto.swift`）：
设备 E2E 密钥对与签名密钥分离（P256.KeyAgreement，
私钥 Keychain、公钥 pair/start 注册、confirm
回带 + `bridge_status.e2ePubKeyB64/e2eVersion`
公布）；客户端每调用临时密钥 ECDH → HKDF →
AES-256-GCM，AAD 绑工具与配对。正文写+批量
强制帧（明文 `e2e_required`、篡改
`e2e_decrypt_failed` 不回退），读面同帧可选
覆盖、旧客户端明文读路不变；旧 App 对新工具
回 unknown_tool。relay 只见工具名与密文，
TOOLS/scope 集同批同步（清单三方对账脚本
绿）；参考客户端 `bridge/relay/e2e-client.mjs`。

工具级声明地基（裁定 C）：`BridgeToolDeclaration`
校验（未知/测试专用/超 scope 三拒）+ 分发器
`declaredTools` 门，阶段四插件宿主消费。
锁 [303] 带负对照；relay 单测含密文帧往返与
篡改拒绝。未验：真机 AI 侧写一趟（配对勾
write → 加密帧新建/插块/改块/转型/批量 →
App 内回读）、模拟器景、包体积实测（源码增
量见提交账）。

## 七、阶段四落地账（2026-12-26）

脚本宿主三文件：`MomentBridgePlugin.swift`
（包解析/Ed25519 验签/存储）、
`MomentBridgePluginHost.swift`（JSC 沙箱/
moment.call 同路分发/超时配额）、
`MomentBridgePluginSettings.swift`（管理面：
已装列表、启停、权限查看、本地导入两段
确认、手动运行；Git 索引分发归阶段五）。

包格式：单文件 `.mplugin`，头部
manifest 注释块逐工具声明，签名载荷 =
`moment-plugin-v1` + id/name/version/
apiVersion/author/publicKey/排序工具集 +
正文原文（字段 \n 分隔、禁控制字符）；
作者工具 `bridge/plugins/sign-plugin.mjs`
（keygen/sign/verify），官方插件
`bridge/plugins/examples/tag-audit.mplugin`
（标签审计，已签名，声明 notes_list）。未签名仅开发者模式
可装、常驻标记、运行须标记与开发者模式
双条件。

权限合流：安装预览走 `BridgeToolDeclaration`
三拒（未知/测试专用/超配对 scope）；运行
时有效集 = 声明 ∩ 配对可调集 ∩ 桥总开关，
未声明工具宿主门与分发器声明门双拒；写/
ops 仍走两段提交与快照管线。本地调用不
经 relay，分发器 `localCall` 豁免加密帧面
（仅宿主单点传入，远程恒 false）。

资源上限：执行超时 5s watchdog 回
`plugin_timeout`（JSC 无公开中断 API，纯
计算死循环线程无法强杀——deadline 门使超
时后一切 moment.call 必拒，单并发闸占位
至线程退出或 App 重启，utility 档位限影
响）、单次调用配额 200、脚本上限 256KB、
回包上限 256KB；脚本异常隔离回
`plugin_script_error`。Diag 记行
`src=plugin:<id>`（install/run/call 拒绝/
timeout 全记，info/warn 导出可见）。

锁 [304] 带负对照（越权声明、签名篡改、
死循环无超时、未声明工具、localCall 扩散
即红）；[302] 占位卡改判注血统。同批修复
阶段三分发调用标签不一致（args→rawArgs）。
未验：真机导入示例插件运行一趟、模拟器
景、包体积实测（源码增量见提交账，JSC
系统框架零打包）。

## 八、阶段五落地账（2026-12-26）

事件订阅三件入册（清单 56 件，read 层）：
`events_subscribe`/`events_unsubscribe` 强制
加密帧（真参数含主题集与客户端 P-256 公钥），
`events_poll` 中继执行长轮询拉取。口径如实：
MCP 面为 HTTP 请求/响应、无客户端长连，推送
止于中继环形缓冲（App 经 WSS 推、中继落环、
客户端 poll 拉），不冒充端到端推送。主题
`notes.changed`（memos 差分去抖 500ms 合并）
与 `editor.state`（在席注册表变更单点）；
事件载荷逐件以客户端公钥封帧（临时 ECDH，
info `moment-bridge-event-v1`，AAD 绑订阅与
配对），relay 只见 subscriptionId/seq 与密文。
背压双上限 200 件（设备离线队列 + 中继环），
超限丢最旧计数，`droppedBefore`/`dropped`
告知客户端以 notes_list 重同步；订阅与 seq
落盘、welcome 后 flush、幂等重订阅、吊销双
路清订阅、退订清中继环。参考客户端
`bridge/relay/e2e-client.mjs` 增
`makeEventClient`。

`export_note` 生产化（read 层）：单篇
MD/HTML 走生产导出同链（ExportContextBuilder
自备忘构建 + ExportMarkdown/ExportHtml），读
落盘态，回传上限 512KiB 超限
`export_too_large` 不截断；加密帧可选覆盖。
2026-12-27 探针数据层插件化扩面：四格式
md/html/pdf/card + `metaOnly` audit 元数据面
（pdf/card 二进制不出桥），官方导出核对升
1.2.0 抽样核对；分类账见
bridge/plugins/OFFICIAL.md 末节。

Git 索引分发（裁定 B）：`bridge/plugins/
index.json` v1 + `INDEX.md` 规范（六步校验链
拉索引→下载→sha256 对账→Ed25519 验签→声明
三拒→用户确认，任一失败整单拒绝；semver 只
升不降），首条示例插件。客户端
`MomentBridgePluginIndex.swift` 拉取校验、
管理面索引区呈现更新标记，安装仍入既有确认
页不自动装；不自建服务器。

Web 同构：`bridge/contract/conformance.mjs`
跨端契约一致性检查（清单/scope/加密帧/索引
验签逐项实读判定），`bridge/contract/
WEB-HOST.md` 宿主 API 对齐规格 + 一致性清单
9 项 + Web 缺口登记（Web 无 MCP 桥宿主，
`bridge_wire` 为编辑器内桥非 MCP 面，逐项未
实现不冒充）。锁 [305] 带负对照。

## 九、未验与说明

- 本方案基于源码通读与 268 包标记实证；阶段
  二/三/四/五真机直连、AI 侧写、插件导入与
  索引安装、事件订阅一趟均待用户真机。
- JSC 体积/性能为系统框架常识量级，以构建
  实测为准；阶段三/四/五包体积未实测。
- Web 宿主已落码（本地插件分发、Worker 沙箱、
  商店与已安装面），缺口见
  `bridge/contract/WEB-HOST.md`；同脚本双端对
  照跑未建，属宿主 API 一期出口判据。

## 九、诊断联动落地账（2026-12-26）

主题 `diag.stream` 入册：决策行（info/warn/
error，trace 流水不入）去抖 2s 聚合一件 +
异常计数，环形缓冲上限 500 条、背压丢最旧
计数（`droppedDiag`），中枢自身行过滤防反馈
环。归维护（ops）层：订阅含本主题未授 ops
回 `scope_denied`，上报走既有逐件封帧。
插件本地面新工具 `diag_stream_snapshot`
（ops 层，清单 57 件）取同一聚合环；官方
插件「诊断联动」入索引共八件，安装明示
诊断含笔记标题/标识隐私面。锁 [313]。

## 十、后台指令三档（2026-12-26 裁定）

- 档1 APNs 静默推送唤醒：**定案与个人开发者
  证书同批**。现行全能签签名无官方开发者账号
  背书、App ID 与包名不一致，推送通道开不
  了；注册开发者账号+正式签名后同批落地
  （中继发静默推送、App 约 30s 后台窗执行、
  配额限频管理），此前不冒充可达。
- 档2 BGProcessingTask：半满足（entitlement
  经现行签名保留未实测、系统调度不可控），
  由快捷指令自动化配合替代：三 App Intent
  （跑运维套件/拉离线指令/跑指定插件，
  `openAppWhenRun=false`）供自动化定时/充电/
  位置触发，结果 dialog+本地通知（尊重桥通
  知偏好）；权限口径不变，不开第二通道。
  自动化导入指引文案入扩展页五语
  （`bridge.shortcuts_guide`）。
- 档3 指令排队回前台执行（已落码）：任意工
  具调用 `arguments._queue=true|{ttlMs}`，
  App 离线时中继入队回 `{queued,queueId,
  expiresAt,position}`（无标记维持
  `app_offline`），在线照常即时执行且标记不
  进设备帧。参数原样存（含 `_e2e` 密文帧，
  中继不解密）；pending 上限 50（满回
  `queue_full` 不静默丢）、条目上限 100、TTL
  缺省 24h 钳 5min..7d、过期标 `expired` 不
  下发。回前台 `completeAuth` 后顺序下发，
  设备帧带 `_queueId`，App 已执行集去重（回
  包丢失重下发回 `deduped` 不重复执行）；
  结果留存经 `queue_list`/`queue_result` 两
  件 read 级中继工具拉取（清单 56→58），
  `queue_status` 控制帧供扩展页呈现计数；吊
  销同步清队列。锁 [311] 带负对照。
- 扩展页子页拆分（2026-12-26 裁定）：连接
  状态/配对/权限留主页面，插件（已安装/索
  引分段）与高级（队列与快捷指令/通知/最
  近调用）拆子页；主页面两行入口带状态摘
  要，宽屏左主右子、单列 push，子页内容
  单点共用。锁 [318] 带负对照。

## 十一、云端 MCP 路线 vs 本地优先路线（2026-12-26 留痕）

市面带 MCP 接口的软件（如 WorkBuddy 类）多为
后端服务器执行面，与 Moment 本地执行面原理
不同，对比入册防误读：

| 维度 | 云端执行面 | 本地执行面（Moment 现行） |
|---|---|---|
| 执行位置 | 后端服务器，数据在云端账号 | 设备 App 内，数据在本地 |
| 接入形态 | 登录账号授权即可，无需装 App、无需前台 | 装 App 配对授权，执行受 iOS 后台限制 |
| 可用性 | 随时可达，服务器常驻 | 前台即时；后台靠三件套覆盖（见下） |
| 隐私 | 正文上云，服务方可见（除非另做端到端加密） | 加密帧端到端，中继只见工具名与密文 |
| 离线 | 断网不可用 | 本地数据与插件离线可用 |
| 依赖 | 账号绑定、服务停生态停 | 无账号依赖，Git 索引分发不自建服务器 |

- 本地后台限制覆盖三件套：档3 指令排队回
  前台执行、快捷指令自动化触发、iOS 26
  持续处理任务（前台发起切后台续跑）；
  APNs 静默唤醒与个人开发者证书同批定案
  （§十）。三件套之外无系统通道，不冒充
  冷启动可达。
- 双路线并存规划：Web/云端宿主补齐后成立
  云端执行面（同契约、同工具面、同 scope
  口径，`bridge/contract` 一致性测试为准），
  供随时可达场景；本地执行面保留为隐私档
  （加密帧、离线、无账号）。执行面由用户
  按数据敏感度选择，不默认上云。
- 定案口径：本地优先为现行主路，云端执行
  面为规划项未立项；立项前提为 Web 宿主
  实现落地与数据上云的显式用户授权面
  （逐库/逐类 opt-in），此前不预埋上云
  通道、不以云端可用性话术描述本地面。

## 十二、宿主 API 升级裁定与分期（2026-12-27）

裁定口径与分期内容以 `docs/HOST-API-UPGRADE.md`
为真源，本节只记与桥账的衔接。已落地与计划
如实区分：现行注入面 iOS 为
`call/log/confirm/capabilities/ui`、Web 另有
`data`，授权四层（查看/修改/维护/界面操控）；
`moment.net`、`moment.share`、`moment.ai`、
配置与密钥面、声明式命令扩展位、触发声明均
未落地，连接器插件现行只回待发载荷不直发。

裁定要点：网络独立第五维授权默认关、外发默
认确认，Web 不经中继代理保本地优先、CORS
如实标注；插件密钥永不同步、非密数据同步远
期可选；先声明式命令扩展位（斜杠/工具栏/菜
单/首页，宿主渲染禁自绘 HTML），自定义块型
远期；后台预授权只许非破坏动作类，外发与删
除定时运行不预授权；AI 端侧优先、自带密钥
OpenAI-compatible 先行、独立授权明示提供商；
死循环进程隔离远期，短期超时持久停用。

分期出口：一期双端同包可装可跑加同脚本对照
绿，二期一个连接器真外发闭环双端成立，三期
生态面（命令位、触发、AI、作者工具链）双端
同语义落地。判据细则见真源册第 7 节。

## 十三、宿主 API 一期契约（2026-12-27
用户批准）

契约正文单源在 `bridge/contract/
WEB-HOST.md` 一期契约节，本文只记指针
与范围：export_note 分块续读与列表/
搜索/块回读字节守卫、幂等作用域
（来源+工具+键、参数哈希、落盘上限
过期）双端同口径、探针与登记漂移销
账、side-op 回执分档、sign-plugin 私
钥不经 argv、conformance 一期向量进
CI、relay 队列 isError/退避死信、双端
同脚本核心子集机制。出口判据为双端
同脚本核心子集绿，未跑腿如实标注。
## 十四、Web 扩展面消费方对齐（2026-12-27）

Web 面板整替为状态优先三面与 iOS 同语义：
主页连接唯一入口（状态/指纹/断开）+ 权限行
四层勾选（有效集声明∩授权）+ 插件/高级入口
摘要；插件面商店管获得（分类 chips 认 icon
tint、侧载文件/链接只在商店段、已装只显徽章
跳已安装段）/已安装管生命周期（运行/启停/
卸载、更新徽章与执行只在已安装段）；高级面
队列计数与本地明细、最近调用账（插件逐工具
与 relay 分发共账）、浏览器通知授权态单处
呈现，快捷指令自动化与持续处理明说 iOS
系统独有、Web 以页面打开/回前台执行队列对应。
安装确认与详情权限走 tool.* 用户话单源，
不露工具名。锁 verify §150 带负对照，探针
probe_web_plugin_host 同批扩断言。

## 十五、桥面 census 与现行账（2027-01-01）

桥工具面以契约清单实读为准不在本文写死件数；宣称
骨架/宿主落地前做三面 census（UI 可做/桥工具/插件
API）与 relay 清单对账，权限已开不等于宿主能力与
relay 清单在位。现行：命令位四位双端渲染、插件商店
真分页、appex 常驻后灵动岛/小组件系统面在位；桥任务
按次呈现进度与完成态、无调用不挂岛。未闭：iOS 附件
注入、真机 ABBA 类量测判读登记不销账。

## 十六、岛面开发者面（2027-01-01）

插件岛面声明 `manifest.liveOps`（v1）：插件自报
步名/计数总量/图标，运行时与桥操作同账上岛；
无声明认现行派生（步名「插件运行」、总量调用
配额、图标认 manifest.icon），计数认宿主调用数
钳制到声明总量不冒充。

```json
{"liveOps":{"version":1,"step":"处理中",
 "total":100,"icon":"arrow.triangle.2.circlepath",
 "tint":"diag"}}
```

字段：step ≤40 字无控制字符、total 整数
1–100000、icon SF Symbol 字符集 ≤60、tint
ops/diag/create/connector（icon/tint 同给同缺）。
严校验：未知键/坏版本/越界整包拒（iOS 解析、
作者工具 sign-plugin、conformance 同口径）；
规范 JSON 哈希入签名 `live:` 段（段序 blockL
后 att 前，四载荷面同式：iOS/Web/conformance/
作者工具），缺席时载荷与旧式逐字节一致。

样式参数扩维见 `docs/THEME-LAYOUT.md` 岛面
样式节（progress/textSize/finish 三枚举）。
诊断自检工具 `live_style_check`（ops 维护层、
宿主专属插件不可声明）：判生效规格/共享钥匙
串（小组件面）/在飞实况样式串（岛/锁屏面）
逐值一致与回落内建，决策行
`OPS live style check verdict=... src=live-style-check`
分责；实况 start/update/end 决策行带
`style=<编码串>` 读回。锁 [498]。
