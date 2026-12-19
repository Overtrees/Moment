# feat_recycle_bin —— 回收页立项落地报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 立项：用户 2026-11-30 立项（设置页加回收页入口；软删笔记进回收页持久保留；回收页内删除 = 彻底删除含附件；恢复任意一篇）。
- 定案裁定：用户 2026-11-30 11:01 —— **无前置状态**。备忘只有「在库 / 在回收页」两态，删除即刻进回收页；toast 保留但降为纯反馈 + 快捷撤销（在屏期间点撤销 = 调用与回收页恢复同一核心操作；toast 过期零副作用、不触发任何状态迁移）；8 秒窗状态机 / 计时器 / 窗内再水化整套退役（grep 零残留口径）。
- 分支：`feat/recycle-bin`（worktree `~/workspace/Moment-recycle-bin`），基线 main `9edf99b`（0.9.79 尖）。不推送、不出包，随 0.9.81 或后续组版。

## 一、生命周期改判（任务书四问逐项）

### 1. 撤销窗 toast 的去留与新模型的关系

旧模型：软删 → 每篇独立 arm 8 秒计时 → 到期自动真删；toast 只是撤销窗的呈现面，「在册即在屏」。
新模型（按 11:01 裁定）：

- 软删 = 打 `deletedAt` 标记落盘 + 登记进待删集（即回收集），到此即完成。无计时、无到期、无自动真删。
- toast 降为纯呈现：`Library.undoToastId`（@Published）+ `presentUndoToast` 呈现计时（`undoToastMs = 8_000`，仅沿旧窗的视觉节奏）。呈现计时到点只收起 toast 本身——不提交、不摘登记、不触任何删除状态；过期零副作用的唯一执行点即此闭包，verify RB137-3 锁其段内不触待删集/定删。
- toast 撤销钮按呈现 id 直调 `restorePendingDeletion(id:)`——与回收页恢复、桥恢复同一核心操作。首页呈现条件与动画值改绑 `undoToastId`（原绑 `pendingDeletion != nil`，集非空即常驻呈现的旧耦合退役）。
- `armDeletion` / `deletionWorks` / `undoWindowMs` / `PendingDeletionCore.rehydratePlan`（含 `RehydratePlan` 型）整套删除，全仓 grep 零残留（RB137-2 锁）。

### 2. 待删再水化 / 快照 / 桥工具的衔接

- **再水化**：reload 段删除「过期真删 / 未过期重 arm」分流——落盘标记全量登记进回收集（`PendingDeletionCore.registrationOrder`：atMs 升序、同值 id 升序的确定性登记序，取代 rehydratePlan）；只读态同登记（集以落盘标记为唯一真相，写路径各自被 writeBlocked 拦）；Diag 行改「待删再水化 id=…（回收页）」。R19-4 改判为更强的机制锁：reload 段内 removeMemo 零（任何模式 reload 都不真删）。
- **快照**：快照 ZIP 本就不含已删行（规范域既定），两态模型下语义不变——回收集内的篇不进快照、恢复快照后不复活；两景的改判见第三节。
- **桥工具**（工具面不扩、行为对齐）：
  - `notes_restore_deleted`：摘除「仅最近一篇」守卫，走核心 `restorePendingDeletion(id:)`，**任意一篇可恢复**（核心侧能力缺口在本线补齐）；`restore_unsupported` 错误码随之退役（全仓零残留）。
  - `notes_soft_delete`：返回摘除 `undoExpiresAtMs` 字段（无到期可言）。
  - `notes_delete_permanent`：不动（本就走 commitPendingDeletion 漏斗）。
  - `app_state.pendingDeletionCount`：口径不变（即回收集计数，与设置行徽标、回收页列表同源单点）。

### 3. 场景改判账（逐景，判据意图不变、机制随新模型）

| 景 | 改判 |
|---|---|
| `delete_restore_roundtrip` | 恢复守卫步改判为「登记在册」前置断言：旧守卫（须为最近一篇）的意图是绝不替用户恢复错篇，现由显式 id 定向恢复结构性保证，conclusion 的 restoreGuard 键保留、语义随注。「等窗口自动真删」步改判为两步：跨旧窗时长（9s）仍在集的负对照 + 经回收漏斗直提定删。 |
| `delete_burst_roundtrip` | 核心断言（stale_commit_refused 值键控、counts_reconciled）不动。末步「余篇窗口到期真删」改判为：跨窗负对照步（no_expiry_delete，自动真删回潮即超时判红）+ 逐篇直提定删步（计数对账断言迁此）。 |
| `snapshot_pending_window_restore` | 「等窗口过期真删」腿改显式定删（commitPendingDeletion 漏斗）；恢复守卫的哈希同域判据不变（断言名 hash_stable_across_window → _across_commit）。景 id 沿用旧名（注册表身份与 armGatedIds 武装门集合不迁改，名中 window 为沿革词，已在景内注释与描述符 summary 注明）。 |
| `snapshot_deleted_rows_restore` | hard 夹具改软删后显式定删入真删态；soft 夹具「留窗内」改「留回收集」；三态构造与四方计数对账判据不变。 |
| `recycle_bin_roundtrip`（新景） | write / 高危 / 用户指令门（与 delete 系同格）。链：两夹具软删进集可回读 → 恢复**非最近一篇**回库（旧模型下此腿必回不支持错误码，为本线核心补齐断言，含 docHash 还原对账）→ 再软删 → 跨窗负对照 → 经回收漏斗逐篇定删 → 库计数与全集对账回基线。附件字节收敛不在断言面（夹具为空模板无附件；附件收敛归孤儿线在漏斗内收口，见第五节）。 |

夹具收尾 sweep（softRemove + commitPendingDeletion）与新模型天然兼容，未改。

### 4. 定删与孤儿回收的衔接

回收页删除/清空、桥永删、场景清理全部只经 `Library.commitPendingDeletion` 一条漏斗（全 Library 内 `try lib.removeMemo` 恰一处且在漏斗内，RB137-1 锁）。孤儿回收线（fix/orphan-attachment-gc）锚在此漏斗内（其 `removeMemoWithReclaim` 包装替换漏斗内的 removeMemo 调用点），本线未动该调用点的形态（仍为 `try lib.removeMemo(id: id)` 原形），两线在该点会合、无接口冲突。

**合并面注记（须主线知晓）**：孤儿线 diff 改了 reload 的过期真删调用点（主仓约 1433 行 `try lib.removeMemo` → reclaim 包装）。本线把「启动过期真删」整段退役——合并时该调用点随窗模型一并消失，属预期：回收漏斗（commitPendingDeletion 内）的 reclaim 包装仍在，附件回收不丢面。两线合并顺序无论先后，此点按「调用点消失、漏斗保留」收口即可。

## 二、实现清单

- `MomentPendingDeletion.swift`：核心改形——保留 commitVerdict（值键控，语义与窗无关）与 latestId；rehydratePlan 退役，代以 registrationOrder；头注改两态模型。
- `MomentLibrary.swift`：
  - `pendingDeletions` 语义改判为回收集（单点不变，三面同源：回收页列表 / 设置行计数 / 桥 pending 计数）。
  - 新增 `undoToastId` / `undoToastWork` / `undoToastMs` / `presentUndoToast` / `dismissUndoToast`（纯呈现组）。
  - `softRemove`：摘 arm 调用 → 置 toast 呈现；身份键控与落盘失败中止不变。
  - 新增核心 `restorePendingDeletion(id:) -> Bool`（摘标落盘 guard 前置 → 摘登记 → 回列表排序 → Diag + flushNow；恢复呈现中的 toast 项时收 toast）；`undoDeletion()` 降为取最近一篇的薄包装（首页 UITest 面与连删景撤销腿的绑定不变）。
  - `commitPendingDeletion`：值键控裁定保留；失败/只读/库未开三支改「保留登记 + 如实记行、零重 arm」（自愈面 = 登记 + 落盘标记本身，重启再水化即收口）；成功行文案改「备忘已删除（定删）」；定删命中 toast 呈现项时收 toast。
  - reload 再水化段：全量登记（见一.2）；publishMirror 与 prepareNormalStart 的计时清理改 dismissUndoToast。
  - **尾巴清零**：删除零调用方的孤儿直删 `remove(_:)`（grep 全仓零消费方实证；它是绕过漏斗的第二定删口，其独占的语言键随之成僵尸键一并删，见行为账）。
  - flushNow 全文件保持恰 3 处（softRemove / restorePendingDeletion / commit）。
- `MomentRecycleBin.swift`（新文件，拒绝上帝文件）：ChromeView + settingsContentFrame + glassCard 行卡（设置族形态）；行集由 `pendingDeletions` 单点派生、按 deletedAt 降序；行 = 标题（空回退 list.untitled）+ 删除时间/块数 meta（recycle.meta tf）+ 恢复/彻底删除两动作；整宽「清空回收页」破坏性行；空态卡；删除与清空走 C6 定案形态二次确认底表（透明遮罩点按取消、标题 18 bold 居中、消息 13 居中、按钮纵列 minHeight 44、主钮 danger 实色白字、取消钮 contentBg、进场仅淡入无位移）；Diag 四动作打点（RECYCLE enter n= / restore id= / purge id= / purge_all n=）；fontHub 观察恰一、字重双档（标题 bold、其余 regular / 按钮 bold 沿设置族 .system bold 登记形）。
- `MomentSettings.swift`：Sub 加 `.recycle`（id "recycle"）；数据区**备份行之后**加回收行（语义邻接：数据出库 ↔ 数据删除管理），meta = 回收集计数（集空不显，与待删集同源单点派生）；SettingsSubPage 加第八页 `RecycleBinView(library:)`（body 直挂 item 形态内，ST136 锁内）；设置根 UITest 面加 `openRecycle` 动作。
- `MomentHome.swift`：toast 呈现/动画改绑 `undoToastId`；撤销钮按呈现 id 走 restorePendingDeletion。UITest 面 `pendingDeletionId` 状态与 `undoDelete` 动作不变（HOM-10 不改仍成立：其口径是最近一篇派生，与新模型兼容）。
- `MomentBridgeTools.swift`：见一.2。
- 五语键：新立 `recycle.*` 十键五包齐备（title / empty / meta / restore / purge / purge_title / purge_msg / empty_all / empty_title / empty_msg），键数 478 → 487（另删僵尸键 1，见行为账）；标题定名 zh-CN「回收页」（用户原词）、zh-TW「回收頁」、en "Recycle Bin"、ja「ゴミ箱」、ko「휴지통」。占位符跨包齐平（7a 过）、僵尸扫描零（7b 过：原生字面引用 316 → 326 键）。
- `build-app2.sh`：新文件全量接线——58 遍次级输入 + 自有 primary 遍 + 链接行 recyclebin.o；全文件出现计数 58 → 59（变换经副本生成 + 计数/语法校验后替换，非整文件盲写）。

## 三、verify 改判账（同槽改判、注沿革、判据不弱化）

- **计数锁 58 → 59**：33 处 grep 计数断言 + TS95 python 计数 + 27 条 ok 文案 + CS88 沿革链尾续「回收页批增 recyclebin 遍 58→59」。
- **DC120-1**：softRemove 针 arm 捕获 → toast 呈现 arm；arm 段检查退役；核心符号针 rehydratePlan → registrationOrder。
- **DC120-2**：flushNow 三落点守恒，第三落点由 undoDeletion 改判 restorePendingDeletion（注沿革）。
- **DC120-3**：表驱动再水化段改判登记序语义（全量登记、序确定且与输入序无关、无 expired 列）；值键控/定序/连删模拟段保留。
- **DC120-4**：59 遍（注对账沿革）。
- **AU127-1**：段随迁 restorePendingDeletion（guard 前置/恰一/先落盘后摘登记判据不变）；**AU127-2**：commit 段 armDeletion 计数 3 → 0，并新增「失败保留登记」由 RB137/R19-4 侧证。
- **BR126-3**：目的地页普查 7 → 8（加 RecycleBinView(library:)），组头注改八页。
- **B27-2**：注册表 14 → 15 景（加 recycle_bin_roundtrip，注基数沿革）；**B67-6**：高危声明 8 → 9（同沿革）；**B67-3**：注释/文案改判「恢复前置」（在位针不变）。
- **T15-1**：touchMemos 计数 8 → 7（孤儿 remove() 删除其 bump 写点一处，注沿革）。
- **R19-4**：改判为 reload 段 removeMemo 零 + 再水化登记在位 + 旧记行零残留（强于旧「仅隐藏记行在位」）。
- **SF116-2**：残留普查基数 103 → 109（新文件六处 .bold 直填皆白名单形、登记入册，注沿革）。
- **新组 [137] RB137**（本树末组 [136] 顺延）：RB137-1 生命周期单点（softRemove 段无定删调用 / removeMemo 全文件恰一且在漏斗内 / 孤儿 remove 零残留 / 回收页与桥恢复定删走单点）；RB137-2 窗机制零残留（armDeletion / undoWindowMs / deletionWorks / rehydratePlan / RehydratePlan / "restore_unsupported" / "undoExpiresAtMs" 全 app 源码计数 0）；RB137-3 toast 纯呈现（Home 绑 undoToastId、presentUndoToast 段不触待删集）；RB137-4 route/入口在位；RB137-5 回收页形态 + 五语族在位；RB137-6 构建接线；RB137-7 新景注册/分发/核心断言在位。
  - 组号注记：0.9.80 在飞线（撤销 [137] 等）若先行合入占用 [137] 起组号，本组按撞号先例（DC116→120、PP127→135）在组版时顺延改判，锁值不变。

### 验证结果

- swiftc -parse：全部改动文件过。
- verify 双跑对账（本线 run 与 pristine main 9edf99b 基线 run 集合 diff）：基线 873 ✓ / 6 ✗（产物缺失环境红）→ 本线 **874 ✓ / 6 ✗**，红集逐字同集；绿集每条基线项均有改判后对应条，净增仅 RB137 一条。棘轮未抬帽。
- 负对照三件实跑恰红后还原复绿：
  1. commit 失败支回植 arm 调用 → 恰红 AU127-2 + RB137-2。
  2. 桥 restoreDeleted 回植 undoDeletion 路径 → 恰红 RB137-1（两针）。
  3. 摘设置页回收行 → 恰红 RB137-4（两针）。

## 四、行为变更账（逐项）

1. **到期自动真删退役**（核心变更，用户 11:01 裁定）：软删后备忘在回收页持久保留，杀进程/重启不删；定删只由回收页删除/清空、桥永删、场景清理显式触发。
2. **toast 语义降级**：由「撤销窗呈现」改「纯反馈 + 快捷撤销」；在屏期间撤销恢复呈现的本篇（原为最近一篇——呈现的恒是刚删的那篇，两者在 toast 生命周期内等价；连删时 toast 切换到最新一篇，先删篇留在回收页，不再有「被后一篇顶替即提前真删」的旧单槽问题，也无窗内倒计时压力）。
3. **撤销窗其余语义改判对应关系**（与 11:01 裁定的对应）：窗状态机（arm/到期/值键控提交的计时面）退役——值键控裁定本身保留（与窗无关，防并发改写标记后误提旧轮，消费方改回收漏斗的直提与桥永删）；窗内再水化（按剩余窗分流）改全量登记；只读态「过期仅隐藏、下次真删」改只读同登记、无后续真删；定删失败「重 arm 整窗自愈」改保留登记待重试。
4. **桥 restore 放宽**：notes_restore_deleted 由仅最近一篇放宽为任意一篇；`restore_unsupported` 错误码退役——依赖该错误码判「非最近不可恢复」的调用方行为随之变更（连接器文档 custom.moment-bridge/CONNECTOR.md 第 44 行的旧语义描述须在合流时同步更新，本线未改连接器文档，留主线收口）。
5. **桥 softDelete 返回字段退役**：`undoExpiresAtMs` 不再返回。
6. **Diag 文案变更**：定删成功行「备忘已删除（撤销窗口结束）」→「备忘已删除（定删）」；再水化行去「剩余 Nms」改「（回收页）」；「只读态待删过期仅隐藏」「待删过期真删（启动清理）」两行退役；新增 RECYCLE 四动作行。恢复行「撤销删除 id=」沿用不变（三消费面同体后的统一行）。
7. **孤儿直删 remove() 删除**：Library.remove(_:) 全仓零调用方（旧立即删除路径，软删模型下无消费面），随尾巴清零删除；其独占语言键 `errbadge.delete_failed` 五包同步删除（478 → 487 键的 −1 项）。行为等价（无调用即无行为面）。
8. **设置页结构**：数据区行序变 备份 → 回收页 → 诊断 → 桥 → 权限 → 天气；sections 串不变（仍属 data 组）。

## 五、装机复验格单（随组版在真机/桥执行）

- 回收页四动作：进页（Diag RECYCLE enter n= 对账）/ 单项恢复回库 / 单项定删（二次确认后消失、Diag purge + 定删行成对）/ 清空（二次确认、计数归零）；设置行计数徽标随增删即时收敛。
- 桥景五景：recycle_bin_roundtrip（新）、delete_restore_roundtrip、delete_burst_roundtrip、snapshot_pending_window_restore、snapshot_deleted_rows_restore 改判后全跑。
- toast：软删后 toast 在屏、点撤销恢复本篇；放任过期后备忘仍在回收页（负对照真机面）。
- 大字号档回收页行不溢出（恢复/定删两钮 + meta 单行截断）装机目检一格。

## 六、合并注记

- 与孤儿回收线：见一.4 合并面注记（reload 调用点消失、漏斗保留）。
- 与 0.9.80 在飞线：verify 计数锁（58→59）与组号 [137] 两处可能撞车，按上注收口；MomentLibrary 删除段与撤销线 [137] 若同改 undoDeletion 周边，以本线 restorePendingDeletion 单点为准合并（undoDeletion 薄包装签名不变，撤销线的调用面不受影响）。
- 连接器文档 CONNECTOR.md 桥删除语义一行待同步（见行为账 4）。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 新组 [137] RB137 与已发 [137] UR137 撞号，组版时改判 **[151] RB151**（组头沿革已同步，锁值/判据一字不动）；本报告内 [137]/RB137 字样为落线时原貌，以组版后编号为准。另：合流时孤儿线在 reload 段的 removeMemoWithReclaim 调用点已按本报告合并面注记收口（调用点随窗模型消失、commitPendingDeletion 漏斗内回收包装保留）；softRemove 尾段与 0.9.80 单删根治 [141] 的「软删提交」耐久行并集保留（arm 退役、toast 在位、耐久行在位）；连接器文档 custom.moment-bridge/CONNECTOR.md 第 44 行 restore 语义已由主线同步更新（见 release_0.9.81.md）。

**组版构建门追注（0.9.81，2026-11-30）**：本线 RecycleBinView 确认面状态误用 `@State`——本工具链 @State 宏插件缺失（项目定案口径为 ObservableObject + @StateObject），且 verify [2] 禁区旧扫描面（七文件拼接）不含本新文件、漏过本机 verify，tree 冒烟构建段实红（StateMacro not found + 下游 self immutable 连环红）。组版根治：确认面状态改嵌套 `ConfirmState: ObservableObject` + `@StateObject` 承载（与 PillState/BackupUI 同式，行为等价）；verify [2] 的 @State 检查改全 app .swift 树扫描并注沿革（其余禁区校准面不动）。
