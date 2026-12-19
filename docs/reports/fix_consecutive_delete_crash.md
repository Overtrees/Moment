# 连删闪退全面排查 + 根治（fix_consecutive_delete_crash）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_single_delete_crash.md 取代


版本线：0.9.75 后修复批（基线 main 418daec，分支 fix/consecutive-delete-crash）。
用户实报：连续删除笔记时 app 闪退。本报告含时间线复盘、四篇删除逐项对账、
定因与证据分级、复现记录、根治落码、断言与负对照、双端分叉结论。

Diag 时刻口径：设备日志原始 ts 为 epoch 毫秒，下文以 CST 书写（与用户设备
时钟一致）；桥读回显示的 UTC 时刻 = CST − 8h，同一时刻。

## 一、时间线复盘（proven，全部条目有 Diag 行或落盘事实支撑）

2026-11-29 晚，用户在首页连续删除备忘（0.9.75，真实库 17 篇）：

| 时刻 (CST) | 事件 | 证据 |
|---|---|---|
| 20:21:57.586 | 删 #1 m-aae633ce-89c | `APP row delete tap` 行 |
| 20:22:05.986 | #1 到期真删 | `备忘已删除（撤销窗口结束）id=m-aae633ce-89c` |
| 20:22:31.877 | 删 #2 m-42429880-883 | tap 行 + `rows sync -1 n=15` |
| 20:22:34.780 | 打开 m-859761c8-1d7（1 块纯文本） | `EDIT open census … blocks=1`、`BRIDGE seat register` |
| 20:22:35.981 | 关闭该篇（在席注销） | `BRIDGE seat unregister`、`SCROLL close` |
| 20:22:38.792 | 折叠 yesterday-txt 组 | `rows sync -6 n=9` |
| 20:22:40.278 | #2 到期真删（交互进行中落定） | commit 行 |
| 20:22:42.244 | 展开 yesterday-txt 组 | `rows sync +6 n=15` |
| 20:22:43.841 | 删 #3 m-859761c8-1d7（刚关闭的那篇） | tap 行 + `rows sync -1 n=14` |
| 20:22:46–47 | 封面 face 注销/注册 + 状态栏像素评估各一行 | 最后存活行 20:22:47.212（STATUSBAR flip） |
| ≈20:22:49.58 | 删 #4 m-607af2b1-058（**inferred**：由重启再水化「剩余 6082ms」反推 deletedAt） | 标记已落盘（再水化为证）；**tap 行缺失**（见 §三-1） |
| ≤20:22:50.6 | **进程死亡**（proven 为区间：晚于 #4 软删落盘、早于 tap 行 1s 节流刷盘时限） | 下行 |
| 20:22:51.343 | 新进程冷启 | `LANG init`；`LAUNCH 上次会话未正常收尾（停在：场景·首页），疑似前台崩溃或被系统终止` |
| 20:22:51.497 | 两条待删再水化 | #3 剩余 348ms（与其 43.841+8s 截止逐值吻合）、#4 剩余 6082ms |
| 20:22:51.852 | #3 到期真删 | commit 行 |
| 20:22:57.788 | #4 到期真删 | commit 行 |
| 20:23:43–47 | 用户重启后再连删 4 篇（m-6aa4e070 / m-44eb12f1 / m-96c7d1b0 / m-d6bd767b，间隔 1.1–2.4s、最多 4 篇待删并存） | 4 条 tap 行 + 4 条 commit 行（20:23:51–55）**全部正常落定、无死亡** |

## 二、四篇删除逐项对账（用户数据零意外丢失，proven）

- 库计数：事故前 BOOT/列表口径 17 篇 → 重启后 BOOT memos=13 = 17 − 4，
  与四次用户主动删除逐值相等。
- #1/#2：tap → 8s 窗 → commit，链完整，日志双行在位。
- #3：tap 在位；窗口跨进程死亡，由落盘标记再水化续走，剩余量与原截止
  逐值吻合（348ms），commit 落定——删除意图未因崩溃丢失、未提前、未重复。
- #4：tap 行缺失（§三-1 的可观测性缺陷，非数据缺陷）；标记落盘在位、
  再水化续走、commit 落定。
- 无任何一篇被误删、复活或重复删：四篇皆用户点按删除且仅删一次；
  其余 13 篇（含全部种子与真实备忘）在重启后计数与清单中完好。
- 再水化路径本次表现正确（正面对照）——根治未改动其语义，仅把分流
  判定收编至待删核心（边界 age ≥ 窗与旧内联判定逐项等价，DC116-3 锁）。

## 三、定因与证据分级

### 1. proven 的缺陷（全部已根治，见 §五）

1. **删除链可观测性不耐久**：DiagLog 普通行 1s 节流合并落盘（MomentDiag
   schedulePersist），进程在窗内死亡即丢行——#4 的 tap 行正因此缺失；
   且软删链缺「落盘成功」行（persistDeletionMark 旧形态只记失败），
   事故后删除链走到哪一步一度无从稽考。
2. **commit 的只读悬空态**：commitPendingDeletion 旧序为「先摘待删登记、
   后查 writeBlocked」——窗口内进入只读/安全模式时，篇落「不在列表、
   不在待删集、标记在盘」的悬空态：撤销无从触及、窗内语义静默丢失，
   只能等下次 reload 按过期标记处理。
3. **软删输入吃视图快照（身份未键控）**：softRemove 收调用方传入的
   MemoItem 快照，persistDeletionMark 以其 raw 整篇 upsert 打标——快照
   过期时（例：桥刚写过该篇、行视图未刷新）会把存量文档静默回滚。
   Web 同路按 id 在模型内解析（§六分叉一）。
4. **到期提交只查在位（未做值键控）**：原生 commit 只验待删集在册，
   提交正确性全押 DispatchWorkItem 取消纪律一闸；Web arm_purge 以
   「deletedAt 仍是 arm 时的值」为提交条件（§六分叉二）。现行取消纪
   律经审计无漏（softRemove/undoDeletion/publishMirror/commit 四点
   皆取消或自消费），故此项为机制硬化而非事故归因。
5. **落盘失败被吞**：persistDeletionMark 失败时 softRemove 旧形态继续
   摘除 + 登记 + arm——窗口内杀进程重开无标记、本篇静默复活（与
   remove() 的「失败保留列表项」口径相悖）。

### 2. 已排除（proven 级排除，源码 + 日志双证）

- 待删集/计时器跨线程竞态：UI、桥帧（MomentBridge handleFrameOnMain
  主队列分发）、计时器（DispatchQueue.main）三方同在主队列串行。
- Rust 侧：remove_memo/upsert_memo 均为事务 + 存储互斥，无 panic 面
  （upsert 的 serde 解析失败走 Result 回滚）。
- 删除链 Swift 侧无强解包/下标陷阱（全链 grep 普查）；行注册表
  syncRowRegistry 的唯一强解包有同点非空守卫。
- 「多待删并存」本身不致死：20:23 自然对照（4 连删、4 并存、commit
  在编辑器打开期间落定）全程正常——事故的必要条件不在待删集规模。
- 在席交错：#3 的开（20:22:34）→关（35.981 在席注销）→删（43.841）
  全链正常、标记未被编辑器收尾 persist 覆盖（再水化为证）；编辑器
  转场收尾无残留异步写（唯一延时项是 0.9s 的 TRANSITION 记行、弱
  引用捕获）。
- 定删连带：removeMemo 同事务删 memos + FTS 行；封面为渲染时派生
  （不落库），删后顺位自动递补，无陈旧派生态；commit 对已删 id 的
  DELETE 幂等。

### 3. 崩溃本体定因：unknown（trap 点未定位），候选收窄至 inferred

- proven 的边界：死亡发生在 #4 软删**落盘之后 ≤约 1 秒**内（标记在
  盘 + tap 行未及刷盘两事实夹逼）；模型层（打标/摘除/登记/arm）在
  #2/#3 与 20:23 四连删中同路反复走通。
- inferred：死亡点位于 #4 行移除后的 **UI 更新尾流**（List 差分、封
  面 face 随行移位重注册、状态栏带区像素采样收敛环——三者在事故窗
  内均有活跃日志、且是删除后唯一仍在跑的重型机制）。三者中具体哪
  一处、抑或系统侧终止（jetsam / 前台看门狗），凭现有证据不可分：
  无 .ips 通道（app 未接崩溃上报、设备通道不提供日志文件），Diag
  对「崩溃 vs 系统终止」本就不可分（LAUNCH 行原文即两可）。
- 本批对该面的处置：不猜测落码——把删除链的可观测性补到「下次发
  生即可定因」的程度（意图 + 落盘行在列表变更前刷盘、定删/撤销结
  果行刷盘），并以压测景 + 核心压测把机制面钉死（§五、§六）。若
  装机后仍复现，新日志将直接给出死亡前最后一步。

## 四、复现记录

- **真机自然复现**：未刻意复现（不拿用户真实库做崩溃实验）；20:23
  的用户自发四连删构成天然对照组（同机制、更高并存度、未复现）。
- **构造复现（已落为常驻资产）**：
  - 桥景 `delete_burst_roundtrip`（§五-4）：夹具面复刻事故的机制
    序列——同回合连删 4 篇（多待删并存）→ 撤销最近 → 同篇再删
    （轮次更替）→ 以旧轮时刻直提（值键控探针）→ 直提一篇 → 等窗
    到期 → 待删集与库计数（列表 + 全集）对账回基线。待下版装机后
    在真机跑（本批未出包，列为待复验项）。
  - 宿主压测 DC116-3（§六）：待删核心在合成标记集上跑同一序列，
    本机 swiftc 编译实跑全过。
- **折叠/展开交错的覆盖口径**：折叠只改视图层 shownRows 派生（输入
  = 组集 + expandedKeys），删除机制按 id 键控、与呈现集无关——该
  交错对机制面不可达；其事故窗内的实际作用（行集 ±6 变化）已由
  rows sync 行证实在场，但无证据指向其为死亡条件，不单独造景。

## 五、根治落码（按层分笔）

1. **待删决策核心**（新文件 `MomentPendingDeletion.swift`，纯
   Foundation 状态机，沿 MomentUndo 先例）：PendingDeletionCore 三
   裁定——commitVerdict（值键控三态 commit/absent/stale）、latestId
   （最近篇派生，同值时刻按 id 定序、不随字典迭代序漂移）、
   rehydratePlan（过期/重 arm 分流 + 剩余量，边界与旧内联等价）。
2. **Library 执行面**（MomentLibrary.swift）：
   - softRemove：按 id 回模型现行项打标（身份键控）；落盘失败即中
     止（不摘除、不登记）；新增「软删落盘 id=… at=…」行；意图 +
     落盘两行在列表变更前 flushNow 刷盘；arm 捕获本轮时刻。
   - commitPendingDeletion：拆直提入口（以现行登记时刻走同路）与
     值键控本体；stale 时记「定删跳过（轮次已变）」且不摘登记、不
     取消现行计时；writeBlocked 检查前置于摘登记，拦截时保留登记
     + 重 arm 整窗自愈（logOnce 防刷屏）。
   - undoDeletion：补「撤销删除 id=…」结果行 + 刷盘（Web 同有
     undone 行）。
   - reload/publishMirror：再水化分流改经 rehydratePlan 单点（过
     期真删/只读仅隐藏的日志与处置逐字不变），arm 带原标记时刻。
   - persistDeletionMark：改回 Bool（失败口径供 softRemove 中止；
     undoDeletion 侧 @discardableResult 行为不变）。
3. **Diag 耐久点**（MomentDiag.swift）：新增 flushNow()——与
   schedulePersist(immediate:) 同语义（结构脏时并入结构 flush、受
   其 guard 辖制），供删除链四类行（tap/落盘/定删/撤销）记后同步
   落盘。普通行节流口径不变（非删除链不扩面）。
4. **桥景**（MomentBridgeScenarios.swift）：新增
   delete_burst_roundtrip（write、高危、用户指令、夹具模板），注
   册表 13→14 景；核心断言 stale_commit_refused 与
   counts_reconciled 在景体内。
5. **构建接线**（build-app2.sh）：新文件入全部 56 遍（55 次级 +
   自有 primary 遍 pendingdeletion.o）+ 链接行。

行为等价面：删除/撤销/再水化的用户可见语义、时序（8s 窗）、日志
既有行文（tap/commit/再水化）逐字不变；新增行 4 类（软删落盘/定
删跳过/定删被只读拦截/撤销删除）。唯一行为改判两处，均属缺陷修
正：落盘失败不再假删（§三-1.5）、只读拦截不再悬空（§三-1.2）。

## 六、断言与负对照

verify_ios.sh 新增 [116] 组（DC116-1..5）：

- DC116-1 机制接线段内普查：softRemove 五针（id 解析/guard 落盘/
  落盘行/刷盘/arm 捕获）、arm 捕获、commit 值键控 + 只读先拦后摘
  的**顺序断言**、核心三符号消费面。
- DC116-2 Diag 耐久面：flushNow 定义 + Library 刷盘落点恰 3。
- DC116-3 核心表驱动 + 连删压测（宿主 swiftc 实跑）：值键控三态、
  最近篇定序、多待删并存连删模拟（连删 4 → 提交 → 撤销 → 再删
  → 旧轮 stale → 新轮 commit）、再水化分流与计数对账；断言体内
  置旧形态（在位键控）对照锚。
- DC116-4 构建接线：新文件 56 遍 + pendingdeletion.o ×2 + primary。
- DC116-5 压测景在位：注册/分发/两核心断言名。

既有锁改指/改判（锁值口径不变、逐处留沿革）：
- 构建遍数全集 55→56（30 处计数锁 + TextSize python 计数 + 相关
  ok 文案与 CS88 沿革链续记）——新文件增一遍 primary 的机械结果。
- B27-2 景数 13→14（名集 + 条目数 + 沿革）；B67-6 高危基数 7→8
  （沿革）。PD73 棘轮不抬帽（[116] 在 [73] 之后、其断言行不入
  棘轮辖区；55→56 为同行改字、计数形态净 0）。

负对照（本批实跑留证，存 ~/workspace/.scratch/delcrash/）：
- NC-1：核心 commitVerdict 回植在位键控（在位即 commit）→ DC116-3
  断言体恰红三处（verdict stale / round1 timer stale / legacy
  shape diverges），PENDING_DEL_FAIL 3、退出码 1。
- NC-2：Library commit 回植旧序（先摘登记后查 writeBlocked）→
  DC116-1 恰红（writeBlocked must precede unregister）；原文件同
  查为 OK。
- 景内负对照：delete_burst_roundtrip 的 stale 直提探针即真机形态
  的负对照——值键控若回植在位语义，该步会把新轮夹具真删、
  stale_commit_refused 断言当场红。

双跑对账：基线（418daec 干净 worktree）843 ✓ / 6 红（ipa、Assets
.car、开屏 json ×2、语言包、SG49-4——全为「产物未构建」的环境
红）；改后 848 ✓（+5 = DC116 全组）/ 同 6 红，**除预期外零新红**。
swiftc -parse：四改动 Swift 文件全过；核心另经宿主编译实跑自验。

## 七、双端分叉结论

- **分叉一（入口键控）**：Web soft_delete_memo 按 id 在模型存储内
  解析备忘再打标；原生旧形态吃视图快照 raw 整篇 upsert。本批已
  对齐 Web 口径（按 id 回模型现行项）。
- **分叉二（提交键控）**：Web arm_purge 以 deletedAt 值相等为提交
  条件（源头自带值键控）；原生旧形态在位键控。本批已对齐（核心
  commitVerdict + arm 捕获时刻）。
- **分叉三（单槽 toast）**：两端同构——待删多篇并存、toast/撤销只
  跟最近一篇（Web pending_del 单槽 + 每篇独立 arm_purge；原生
  pendingDeletions 集 + latestId 派生），非缺陷、未动。
- **崩溃面**：Web（Dioxus DOM）无 SwiftUI List 更新尾流这一面，
  本事故形态在 Web 不可复现；Web 删除机制本身经本次通读未见同
  型缺陷（其落盘为整库差量保存、标记与提交同源值键控）。结论：
  机制分叉二处已收口，崩溃面为原生独有、定因等级 unknown（§三-3）。

## 八、待复验项（装机后）

1. 桥跑 delete_burst_roundtrip 全绿（重点看 stale_commit_refused
   与 counts_reconciled 两断言）。
2. 真机连删 ≥4 篇（含折叠/展开与开/关被删篇交错）复走事故序列，
   观察是否复现；若复现，凭新增耐久日志（tap/软删落盘两行必在
   盘）直接圈定死亡步。
3. 杀进程窗内复验：软删后立即杀进程重开，待删再水化行与剩余量
   对账（正面对照不回归）。
