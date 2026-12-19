# 0.9.81 首页单删闪退根治（fix_delete_crash_0981）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 日期：2026-11-30。基线：main `ed6c501`（原生 0.9.81）。分支：`fix/delete-crash-0981`（worktree `Moment-delete-crash-0981`）。不推送、不出包（随下版组版；与 fix/redo-caret-real-path 线文件面不交叠，verify/Diag 冲突留组版）。
- 用户实报：0.9.81 首页单删又闪退（12:50）。[141] 曾在 0.9.80 修同名症状；0.9.81 回收页两态模型整条换过删除路径后复发。用户追加明令：定因显示呈现段结构脆弱即按红线重构，不打消费端补丁——本线据此授权执行呈现段重构。
- 本报告含：定界账（主线桥实证 + 本线源码普查）、场景步 3 红裁定、[141] 不变量复核、终止形态分型、重构落码（R1–R4）、断言组 [159]、验证账、装机判读格。

## 一、定界账（证据分级）

### proven（主线桥实证，逐值可查）

- 崩溃会话 Diag 尾：`APP row delete tap m-0fb54609-47a`（ts 1796014249706）→ `软删落盘`（+2ms）→ `软删提交`（+6ms）→ 该会话零行；下一启动哨兵「上次会话未正常收尾（停在：场景·首页），疑似前台崩溃或被系统终止」。
- 数据面完整落定、零数据损：重启后 pendingDeletionCount=1、待删再水化正常登记回收页、计数账一致（删前 sync n=11 → 重启后 n=10 + 待删 1）。
- 主线在 0.9.81 装机实跑 `home_row_delete_sync`（runId 354c440f-4d27）：步 2（row delete → presentation sync completes）**通过**——程序化路径在真机上不复现崩溃；步 3 红另行裁定（第三节）。

### proven（本线源码 + Diag 语义复核，对 [141] 定界的一处修正）

- DiagLog 普通行走 **1s 节流合并写**（MomentDiag.swift `appendEntry`/`schedulePersist`），进程在节流窗内死亡即丢行——[141] 报告正因此给删除链关键行加 flushNow。推论：崩溃场「rows sync 行缺失」只能证明**进程在该行刷盘前死亡**，不能严格证明「对账未跑」。[141] 的死亡窗表述（死于 rows sync 之前）据此修正为：**死亡点在「软删提交行 flushNow 落盘后 → rows sync 行刷盘前」的整段内，段内细点不可知**——这正是本线 P1/P2 打点把该行升为耐久行的原因（第四节 R3）。
- 软删提交行在盘（flushNow 同步 drain 后才返回、其后 softRemove 已返回）⇒ 死亡点严格在 softRemove 返回之后、SwiftUI 呈现更新周期内。该周期内同发三件呈现事：① List 行阵 diff（删行 + 可能的组头/间隔/hint 行连带增减）；② toast 条件插入（带 transition）；③ `.onChange(rowSyncSignature)` 对账求值。另有真实路径独有、场景永不覆盖的第四件：左滑行处于 swipe 展开态，点按删除钮的回调内同步移除数据源行，swipe 态收口与行移除同周期发生。
- 呈现复合的放大器（本线新查）：根 ZStack 上挂 `.animation(.spring…, value: library.undoToastId ?? "")`——该动画值即删除链状态，其变更会把**同周期内 List 的行移除一并捕获进同一支显式动画事务**。0.9.80 旧形态动画值绑 `pendingDeletion != nil` 布尔（单删同样翻转），故此放大器两版同在、非 0.9.81 独有，但它使「行 diff 被显式动画化」成为两次事故的共同结构背景。

### inferred

- 脆弱面在呈现更新周期的**复合性**本身：模型层（落盘/摘行/登记）在三次事故形态（2026-11-29 连删、2026-11-30 0.9.80 单删、本次）中逐行落定从未出错；呈现层单独每一件（行阵平铺 diff、toast 插入、对账）在场景与对照场中都单独跑通过。死亡只发生在真实路径把全部呈现事压进同一周期、且有 swipe 态参与时。本线的根治即按此定界做**呈现段单点化**：每周期只许一件呈现事（第四节）。

### unknown（明写）

- trap 的精确指令点：无 .ips 通道（卖家签名环境），与 [141] 同。本线以三段耐久打点把下一次的定界成本降到「读盘上最后一行」。
- 崩溃篇 m-0fb54609-47a 的行形态（组内位置、图/文子列、hint 状态）：桥不出正文、无桥外证据，不猜。
- 同会话 12:47 未崩的一笔（m-4e169a2f-235）：时点与主线场景运行窗重叠，来源（用户手删 / 场景外溢）未经核实，**不作对照证据使用**。

## 二、[141] 不变量在两态模型下的复核（逐项）

| [141] 不变量 | 0.9.81 现行 | 结论 |
|---|---|---|
| 行集派生单源（HomeRows.cardRows/listRows/fold） | 在位，三消费面（注册对账/rows sync/List 渲染）同源 | 成立 ✓ |
| List 单一 `ForEach(listRows)` 平铺渲染 | 在位，`sublist(` 零残留 | 成立 ✓ |
| 提交点耐久行（软删提交 + flushNow） | 合流并集保留（SD141-6 锚点改指 presentUndoToast、判据不变） | 成立 ✓ |
| softRemove 漏斗单点（左滑钮/行注册动作同体） | 在位；身份键控 live 回查在位 | 成立 ✓ |

即 [141] 的结构根治未被回收页合流破坏；复发面不在 [141] 已收口的「行集双源/三层嵌套」，而在其报告第五节自陈的量法边界之外：**左滑手势层 + 呈现同周期复合**。[141] 当时断言场景与真实路径「差异仅在手势层、不在删除链」——删除链（模型层）确实无分叉，但两次真机死亡都在手势层路径、场景路径从不复现，该排除口径把未验面划出了视野。本线据此把手势层参与的呈现周期列为正式治理面。

## 三、场景步 3 红裁定（home_row_delete_sync，runId 354c440f-4d27）

- 现象：步 3 `undo_restores` 红——expected registry=baseline(11)，actual `rows=11 pending=m-0fb54609-47a`。
- 裁定：**量法缺陷（场景基线未容纳开跑前已有用户真实待删条目），非产品缺陷**。逐项核：
  1. 行数已回基线（rows=11）——夹具行恢复完成，呈现面对账正确。
  2. 红的构成是 poll 合取条件中 `pendingDeletionId == ""` 不成立：场景步 2 删夹具后，步 3 经 home 面 `undoDelete` 动作驱动，其本体 `undoDeletion()` 取待删集 **latest** 派生——夹具是最后登记者、被正确恢复；恢复后集内剩用户崩溃篇（12:50 登记），`pendingDeletion` 派生读到它，`pendingDeletionId` 自然非空。恢复本身逐值正确、用户篇分毫未动（这同时是正证据：场景没有误恢复用户篇）。
  3. 但驱动口径本身有真实风险面：latest 派生只因「夹具恒为最后登记者」在本次时序侥幸安全；若开跑前用户待删篇登记晚于夹具（用户刚删完即跑景），`undoDeletion()` 会恢复用户篇而非夹具。旧窗单槽时代 latest 与「刚删的那篇」等价，两态模型下不等价——场景意图是恢复夹具，驱动应定向。
- 修法（判据意图不变、量法相对化，落 R4）：基线步增快照待删集 id 全集（hrdPending0）；步 2 的 pending 判据改集成员口径（直查 `pendingDeletions[fixtureId]`，不再读 latest 派生的 pendingDeletionId）；步 3 改直调恢复核心 `restorePendingDeletion(id: fixtureId)` 定向恢复，判据改「待删集 == 基线全集 && 夹具行回位 && 注册行集 == 基线」。

## 四、重构落码（呈现段单点化，授权内）

### R1 toast 呈现延拍（MomentLibrary.swift）

`presentUndoToast` 由「同步置 undoToastId + 起收起计时」重构为「登记待呈现 → 下一主拍真呈现」：
- 新增 `undoToastPresentWork`（待呈现调度）与 `undoToastPresentToken`（呈现轮次）。present 只取消旧待呈现、递增轮次、经 `DispatchQueue.main.async` 调度呈现闭包；闭包内轮次守卫通过后才置 `undoToastId` 并起 8s 收起计时（自真呈现起算）。
- `dismissUndoToast` 同步扩为全清：取消待呈现 + 递增轮次 + 取消收起 + 清呈现态——待呈现期被收起（恢复/定删/reload 三消费面）则 toast 永不出现。
- 效果：softRemove 同步段只剩模型变更，List 行阵 diff 在本更新周期内独占完成；toast 插入落后续周期。呈现段由「同周期三件事 + swipe 态」收敛为「diff 一件（本周期）→ toast 插入一件（次周期）」。
- 竞态核：连删 A、B——A 的待呈现被 B 取消、轮次自弃，终呈 B（与旧「后删覆盖」同）；删后同拍恢复——dismiss 取消待呈现，终点「不在屏」与旧同步形态同；收起计时自真呈现起算（旧自 softRemove 调用起算，差一主拍、亚帧量级，用户不可感知）。

### R2 toast 动画作用域收口（MomentHome.swift）

`.animation(.spring…, value: undoToastId)` 从根 ZStack 摘下，改挂 toast 条件分支外的 Group（ZStack 内透明分组、布局零影响）：动画值只驱动 toast 子树的 transition，List 的行移除不再被捕获进 toast 的动画事务。toast 进场口径逐值不变（spring 参数、transition 的 move+opacity 均原样；动画由同值同参提供、作用域收敛）。

### R3 呈现段三段耐久打点（任务第 4 条与重构并行落）

| 段 | 行 | 点位 | 耐久 |
|---|---|---|---|
| P1 派生 | `APP home rows derived n=<行阵数>` | `listRows` 派生内、行阵签名（行 id 串）真变的第一趟 | log + flushNow |
| P2 对账 | `APP home rows sync +a -r n=`（既有行） | `syncRowRegistry` 增减非空时，同点补 flushNow 升耐久 | log + flushNow |
| P3 呈现 | `APP home toast present id=` | R1 呈现闭包内、置 undoToastId 同点 | log + flushNow（DC120-2 落点 4→5 改判） |

下次同类事故判读：有提交行无 P1 = 死在派生前（模型/失效传播）；有 P1 无 P2 = 死在 List 内部 diff 段；有 P2 无 P3 = 死在 toast 待呈现/插入段；三行齐 = 呈现段全过、死亡另有其因（转查 P3 之后）。P1 的代价如实记账：签名变化趟（删除/展开/置顶/搜索等低频动作）多一次同步落盘，常态滚动签名不变、零触发；存储盒 PresentMarkStore 为纯存储盒（无 @Published、与 RowFrameStore 同例），派生内写不触发重演算。P1 只覆盖窄屏 List 行阵（事故面即此；宽屏网格不经 listRows、不在两次事故死亡窗内）。

### R4 场景量法修法（MomentBridgeUITest.swift）

见第三节：基线全集快照（hrdPending0）、步 2 集成员判据、步 3 定向恢复 + 全集对账。判据意图（呈现同步完成、撤销恰回基线）一字未放宽；`undo_restores` 的 actual 串改报待删全集以便判读。

### 未动面（行为等价底线）

softRemove 本体（落盘/摘行/登记/提交耐久行）一字未动；定删漏斗、恢复核心、回收页、桥工具面未动；行集派生规则（HomeRows）未动；toast 视觉口径（尺寸/文案/弹簧参数/8s 时长）未动。

## 五、断言组 [159] DC159（verify_ios.sh）

> 组版改判注（0.9.82）：本组在线内自编 [158] DC158，与重做落点线 [158] RC158 撞号，0.9.82 组版改判 [159] DC159（RC158 保 [158]，按合流序顺延）；锁值/判据一字不动，下文验证账读数（936 ✓ 等）为改判前单线口径。

- DC159-1 toast 呈现延拍：presentUndoToast 段内含待呈现调度（`DispatchQueue.main.async(execute: work)`）+ 轮次守卫（`undoToastPresentToken == token`）+ 置位 `self.undoToastId = id` 恰一处。
- DC159-2 收起全清：dismissUndoToast 段含待呈现取消 + 轮次递增。
- DC159-3 动画作用域：Home 全文 `value: library.undoToastId ?? ""` 恰 1（toast 子树）+ onDisappear 后 3 行内无 .animation（根挂点零残留）。
- DC159-4 三段打点在位：P1 行模板（Home）+ P2 同点 flushNow（syncRowRegistry 段内）+ P3 行模板（Library）。
- DC159-5 景量法修法：hrdPending0 快照 + restorePendingDeletion 直调 + 全集对账文案在位；景体内 `actions["undoDelete"]` 驱动零残留。
- 改判一处注沿革：DC120-2 flushNow 落点 4→5（P3 呈现执行点入账），判据意图（删除链关键行耐久）不变、落点逐个登记在其注释沿革链。
- [141] SD141 与 RB151 全组未改判、未回退（RB151-3 对 presentUndoToast 段的「不触待删集」检查在新段下仍成立——延拍闭包只读轮次与呈现态，正合其设计意图）。

## 六、验证账

- swiftc -parse：MomentLibrary / MomentHome / MomentBridgeUITest 三文件全过；verify_ios.sh `bash -n` 过。
- verify 双跑一致：**936 ✓ / 6 ✗**。基线（pristine ed6c501）为 931 ✓ / 6 ✗，净增 +5 恰为 DC159-1..5；6 红与基线逐字同集，全为本机无产物环境红（ipa 不存在、Assets.car、开屏向量 ×2、语言包、SG49-4）。DC120-2 改判后绿。
- 负对照四件（变异后以判据同逻辑实测恰红、还原复绿）：
  1. presentUndoToast 段去轮次守卫 → DC159-1 红（no token guard）。
  2. .animation 动画值挂回第二处（根 ZStack 尾）→ DC159-3 双腿红（计数 2 + 尾挂检出）。
  3. 景步 3 改回 `actions["undoDelete"]` 驱动 → DC159-5 否定腿红。
  4. 摘 P1 派生行模板 → DC159-4 红。
- cargo test（+1.99.0，--workspace）：全绿，143 passed / 0 failed（本线零 Rust 改动，无扰动确认）。
- 复现状态如实：本机无 iOS 运行时（Linux VM、无 SwiftUI），真实 List + 左滑入口的崩溃复现在本机 harness **不可得**（unknown 面）；tree 冒烟与装机桥景归组版/主线。本线不以场景步 2 的绿冒充复现结论——根治依据是 proven 的死亡窗定界 + 结构复合面收敛，终判在装机判读格。

## 七、装机判读格（随下版，主线执行）

1. 桥跑 `home_row_delete_sync` 四步全过（步 3 在「待删集预置一篇用户真实软删篇」的条件下再跑一次：开跑前先手删一篇留集内，景应全绿且用户篇仍在集内——本线量法修法的真机判读格）。
2. 真机单删复走（左滑删除）：Diag 应见连续五段行——`row delete tap` → `软删落盘` → `软删提交` → `APP home rows derived` → `APP home rows sync +0 -1` → `APP home toast present`，进程存活、toast 正常呈现、点撤销恢复本篇。
3. 连删两篇：toast 只呈第二篇（待呈现取消/轮次守卫的真机面）；删后立即（toast 呈现前）从回收页恢复该篇：toast 永不出现。
4. 若再现同类闪退：按 R3 判读表读盘上最后一行定段，连同本报告回主线。
