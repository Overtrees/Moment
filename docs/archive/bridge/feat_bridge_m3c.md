# 桥 M3c 落码报告（运维打通：运维命令 + 三景 + 救援两件）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


日期：2026-11-29。分支 `feat/bridge-m3c`（worktree
`~/workspace/Moment-m3c`，基线本地 main d4447e7 = 0.9.72 合并树）。
只落码 + 本机构建期自检；不出包、不推送，成果随下一批出包
（tree 冒烟 + 中继重部署 + 装机桥验收）。

提交：`34d3cf3`（工具批）、`2ffefee`（场景批）、末笔（verify +
矩阵 + 本报告）。

## 一、范围回收（既定口径，非本批发明）

来源：`plan_bridge_m3.md` §2.3/§6.3 与自检矩阵
`plan_selftest_coverage.md` §6.7。M3c 原定 =

1. **桥运维命令四件**（工具批）：ops_command_preview / issue /
   revoke / status——桥成为 OPS 指令的第四条**投递通道**
   （非第四个源头），App 侧落盘、与源头指令合并后在既有消费
   点生效；
2. **safe_mode_drill**（LCH-03 / BRG-07，跨重启）；
3. **ops_command_drill**（随工具批）；
4. **条件项 cache_clear_drill**（LCH-06，随 rescue_clear_caches
   工具同批转正）；
5. **条件项 safe_mode_drill 只读腿**（LCH-05，随
   rescue_open_readonly 工具）；
6. **OPS 源头发布 runbook 入 CONNECTOR.md**（LCH-08，非场景、
   助手侧编排）。

M3a 已成：场景引擎/journal/跨重启续跑双钩子 + 四景 + 清单
35 件；M3b 已成：四景 + 回归景二（注册表 10 景）；快照批后清
单 37 件、哈希锚 1c2fe22e…。

## 二、可行性逐项

| 项 | 前置 | 判定 |
|---|---|---|
| 运维命令四件 | rescue_arm_safe_mode 消费点已落（impl_rescue_arm.md，矩阵点名的开工前置已清）；OpsDirectives 三层与 guard 消费面在位 | 可落 ✓ |
| safe_mode_drill | arm 标记/审计存储（BridgeSafeModeArmStore）在位；引擎续跑双钩子在位 | 可落 ✓（续跑判读须按景分判，见三） |
| ops_command_drill | 工具批同批 | 可落 ✓ |
| cache_clear_drill | R3 S7 RescueCacheCleaner 已落（0.9.51） | 可落，转正 ✓ |
| 只读腿 | R2 Library.enterReadOnly 已落（0.9.51） | 工具可落 ✓；景内腿收口口径未定 → 维持条件项（见五） |
| runbook | ops_validate / ops_get_effective 在位 | 可落 ✓ |
| 离线投递腿 | 需配对级共享密钥供 App 验中继暂存信封——现行配对无此密钥面 | **不可落**（见五，不发明密码协议） |

冲突面：0.9.72 出包线不碰源码；首页线 B 动首页面文件，与桥
文件（MomentBridge*、中继 worker.js、连接器）无交集。本批未
碰任何首页/编辑页文件。

## 三、已落清单

### 工具批（34d3cf3）——清单 37 → 43 件

- **BridgeOpsCommandStore**（新，落 MomentBridgeOps.swift 尾
  段）：diag 域三文件——活动命令 `bridge-ops-command.json`、
  记账旁车 `-book.json`（签发/消费计数/lastAppliedAt）、终态
  审计 `-audit.json`（revoked/expired + reason）。
  - 合并单点 `merged`：disableSteps 并集、forceSafeMode 取
    或——**构造上只有收紧方向**，无任何放松路径；
    `effectiveNow()` = 源头缓存 ∪ 活动命令。
  - 签发约束：TTL 1…1440 分；至多一条活动命令（在位再签回
    `ops_command_active`）；disableSteps 只准 guardable 步
    （核心步 storageOpen/backupBoot/bridgePairing 不可关，
    与 ops_validate 同口径）；到期在读取时收口归档
    （expired），不碰源头缓存。
  - 消费点：启动判定（Library.judgePreviousLaunch 在原
    `OpsDirectives.cached()` 后合并，桥强制安全模式与源头
    强制同路同归因；Diag 增 `LAUNCH bridgeOps=<id>` 摘要行
    + applied 记账）+ 分发器三处深查（safeLimited 判定、
    scenarios_run 门、dataWrite 门）改走合并口径。
  - 打点：`BRIDGEOPS issued/applied/revoked/expired` 四行。
  - ops_get_effective 增 `bridgeCommand` 与
    `effectiveMerged` 两键；`converged` 仍只判源头三层。
- **rescue_clear_caches**（ops、两段）：与救援页同面
  （RescueCacheCleaner.measure/clear 同一实现），落
  recordRescueAction("cache-clear")，回 before/after/freed。
- **rescue_open_readonly**（ops，**入安全模式受限集**）：仅
  安全模式可调，走 Library.enterReadOnly 同路，结果以回读
  bootMode == readonly 为准。
- 门集：opsScopeTools +4、twoStageTools +4、dataWriteTools
  只加 ops_command_issue（走幂等管线，与布防同口径）；
  preview/status 保持 read 级。分发 switch 六 case；
  BridgeCoordinator 增公开 pairingId 访问器（命令 id 与审计
  需要，原 identity 为私有）。
- 三方同步：协议清单 toolNames、中继 worker.js（TOOLS 六条
  + OPS_SCOPE_TOOLS 同步至 9 件 + 头注 43 件）、连接器
  client.py（仓外文件就地更新：ALLOWED_TOOLS +6、
  READ_RETRY_TOOLS +preview/status）。
- 新 manifestHash **f03d9c45b2cd92b61f349aa303bc757e082ae6f31c7bcbd9503812bafe5eed84**
  （规范式 sha256("2025-06-18|" + 排序名逗号连接)；旧 37 名
  同式复算恰回旧锚 1c2fe22e…，复算方法自证）。

### 场景批（2ffefee）——注册表 10 → 13 景

- **safe_mode_drill**（ops/高危/用户指令/crossRestart）：A 段
  内部同路调 rescueArmSafeMode（幂等键 safedrill-<runId>）→
  验待消费标记 → 挂起；B 段回读 arm 审计（commandId 对账 +
  标记已消费）+ bootIsSafe + 哨兵 lastRescueAction ==
  "normal-retry"。定源被 streak/OPS 抢先时结论降
  `drill_complete_partial_source`，不冒充自家布防链。
- **ops_command_drill**（ops/高危/用户指令/crossRestart）：
  preview→issue→status 主链；参数 stepName（缺省
  OpsStep.mathPreheat，受理层 validateParams 验 ∈
  guardableOpsSteps）、awaitReopen（true 时签发后挂起，续跑
  验 bootApplied 含点名步 + LAUNCH bridgeOps= 行 + applied
  ≥1，再 revoke 关单）；单会话路径末步 revoke 并断言终态。
- **cache_clear_drill**（ops/高危/用户指令/single）：内部同
  路调 rescueClearCaches，断言 cleared / after ≤ before /
  哨兵 cache-clear 记录。条件项转正。
- **引擎续跑预期改判**（evaluateResume 两处按景分判）：
  safe_mode_drill 在 via==boot && bootIsSafe 时不判
  originBoot mismatch、留 awaiting（记
  `SCENARIO resume deferred … reason=safe_mode_expected`）；
  modeflip 路径对该景豁免同会话 originBoot 要求。理由：落入
  安全模式正是该景的被测对象，按通用口径判红等于把演练本
  身判失败。B27-10 恒等（crossRestart 描述符集 == 续跑 case
  集 = {ops_convergence, safe_mode_drill, ops_command_drill}）
  恰合。

### 文档面（末笔）

- CONNECTOR.md：M3c 工具节（合并语义/单活动命令/投递诚实
  口径）、三景目录、OPS 发布 runbook（LCH-08：ops_validate
  预检 → 既有授权改源 → 回桥确认链；明示 sanitize 不校验步
  名合法性、预检步不可省）、Errors 节受限集改九件口径。
- 自检矩阵：§6.7 状态段、LCH-03/05/06/08、BRG-07、三景行
  同步改判。

## 四、关键裁定（请主线转用户知悉）

1. **受限集 8 → 9 件**：rescue_open_readonly 入
   safeLimitedTools。它是退出方向的救援动作（与
   rescue_try_normal_start 同族），不入集则在安全模式内永
   不可达、工具形同虚设。rescue_clear_caches 与运维命令签
   发/撤销**不入集**（禁区 5：放松/数据面动作不进受限集；
   清缓存有本地救援页覆盖）。B16-14 已同步改判九件。
2. **哈希锚改判**：B16-24 外部锚 want_hash 由 1c2fe22e… 改
   f03d9c45…（复算值，与快照批入册改法一致），锚注记已加
   沿革；下版装机后须以 bridge_status 实读复核一次。
3. **运维命令段未拆新文件**：build-app2.sh 为 36 遍全名单
   结构（每文件出现 36 次、verify 多处锁 =36），本机无 Swift
   编译器时新增文件注册的风险高于收益——整段落
   MomentBridgeOps.swift 并在文件头注登记拆分点
   （BridgeOpsCommandStore 起整段日后移出为
   MomentBridgeOpsCommand.swift，随上帝文件渐进拆分批办）。

## 五、未落与原因

1. **运维命令离线投递腿**（M3 §2.3 设想的中继暂存 + 信封验
   签）：缺「配对级共享密钥」的既定来源——现行配对只有设备
   私钥挑战与中继侧 clientKey 哈希，App 没有可验证中继信封
   的密钥面。发明密码协议超出本批授权，故不落。现行
   deliveryState 只报设备侧事实（delivered=已落盘 /
   applied=已被启动判定消费 ≥1 次）；issue 走与
   rescue_arm_safe_mode 相同的在线鉴权信任链，设备离线时回
   app_offline。**缺什么**：一次专门的配对密钥扩展设计与评
   审（配对时协商/派生共享密钥 + 中继信封格式 + App 验签
   点），与正文级工具冻结的端到端加密专项同族，建议合并评
   审。
2. **safe_mode_drill 只读腿**：工具 rescue_open_readonly 已
   落；景内腿未落——退出只读的唯一路径是正常启动，景在只
   读态内自收口会翻转 run 自身的 bootMode 记账语义，收口口
   径（景终局落在只读态、由助手侧编排接手退出？）未定。
   **插入点已备**：B 段验完后加一可选段调
   BridgeOpsTools.rescueOpenReadonly 内部路径 + 回读
   bootMode，待口径定后一段落码即可。
3. **Swift 真编译未验**：本机无 Swift 编译器（既定分工）；
   新代码类型面已逐处人工复核（含三处 Optional 字典构造隐
   患自修），真编译归下批 tree smoke_ios.sh 全量——这是本
   批最大的剩余风险面，装机格第一项即它。

## 六、断言账

- verify_ios.sh：**787 ✓ / 6 ✗**，6 红全为产物缺失类（ipa /
  Assets.car / 开屏向量 ×2 / 产物语言包 / SG49-4 样本）——本
  worktree 无构建产物，与基线合并树（792 ✓ / 2 ✗，产物在
  位）口径一致，**源码面零红**。
- 新增组 **[92] MC92**（六项三块）：MC92-1/2 存储/合并/消费
  点、MC92-3/4 门集/救援实装、MC92-5/6 三景接线/续跑分判。
- 改判：B16-3（清单 43 件）、B16-14（受限集九件）、B16-15
  （计数 43）、B16-24（哈希锚 f03d9c45…）、B27-2（十三景）、
  B67-6（高危恰七景）；B25-10/B27-10 等派生断言随动全绿。
- **负对照**：突变分发器一处 effectiveNow() 调用点回源头口
  径 → 恰 MC92-1/2 一条红（786 ✓）、余组不变；还原后复跑回
  787 ✓ / 6 ✗ 产物类。突变已还原，工作区无残留。

## 七、装机 / 冒烟格（下一批出包时执行）

1. tree smoke_ios.sh 全量绿（Swift 真编译首验）；
2. 中继重部署（worker.js 已改：TOOLS + OPS_SCOPE_TOOLS）；
3. 装机后 bridge_status 实读 manifestHash == f03d9c45…，
   三方对账（BRG-06 发版清单项）；
4. 运维命令手测一轮：preview（非法步拒）→ issue（dryRun 令
   牌）→ status delivered → 重开 App → LAUNCH bridgeOps= 行
   + status applied → revoke 终态；
5. 三景各跑一遍（safe_mode_drill 需用户重开配合两段；
   ops_command_drill 用 awaitReopen=true 全链；
   cache_clear_drill 单会话）；
6. 安全模式内抽查受限集九件可达 + 集外一件
   （ops_command_issue）回 safe_mode_limited；含
   rescue_open_readonly 打开只读后人工正常启动退出。

## 八、留账

- 离线投递腿与正文级工具同候端到端加密专项评审（配对共享
  密钥设计），评审前不立项落码。
- safe_mode_drill 只读腿收口口径待定（见五.2），定后一段落
  码 + B27/MC92 增断言。
- MomentBridgeOpsCommand.swift 拆分点已在文件头注登记，随
  上帝文件渐进拆分批执行（拆分时同步 build-app2.sh 名单与
  verify 的 =36 计数锁）。
- LCH-15（安全模式状态区布防 reason 呈现）不在本批范围，
  仍挂桥呈现小批。
