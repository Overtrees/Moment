# fix_gc_scene_step4 — attachment_gc_roundtrip 步 4 裁定与场景量法修法

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_gc_scene_step5_adjudicate.md 取代


- 日期：2026-11-30。分支 `fix/gc-scene-step4`（worktree `~/workspace/Moment-gc-scene-fix`），基线 main `1944d80`（0.9.82）。未推送、未出包，随 0.9.83（与 feat/recycle-multiselect 同版）。
- 本报告含：装机实证复核、裁定账、修法落码、verify 沿革与负对照、装机复跑判读格。

## 一、装机实证（0.9.82 build 109，主线桥实跑）

- 场景 `attachment_gc_roundtrip`，scenarios runId `cf957afd-26b4`：步 1–3 全过（快照、夹具 + 种子附件、软删 gcA 入回收页）；**步 4 红**：标签「window expiry commits gcA」，断言 `truly_deleted_after_window`（expected absent everywhere / actual present）+ `reclaim_diag_line`（expected ATTACH reclaim line with att-uitest-oa / actual no reclaim line）。

## 二、裁定：场景量法缺陷（非产品缺陷）

- 该景由孤儿附件回收线（fix_orphan_attachment_gc）在两态模型落地**前**写定：步 4 的步函数 `gcCommitWaitStep` 以 waitDiag 轮询「待删登记消失 + 全集无此篇」，本质是**等旧窗模型到期自动提交**，20 秒轮询窗内等不到即红。
- 0.9.81 回收页两态模型落地后该前提退役：软删篇在回收集内无限期保留、无自动到期提交，只经回收漏斗（`commitPendingDeletion`）显式定删才提交并回收附件。装机红的两断言 actual（gcA 仍在集内、无 reclaim 行）正是现行口径下的**正确** app 行为——红属场景驱动前提过期，与 home_row_delete_sync 步 3 红同型（判据意图不变、驱动改现行路径）。
- 复核三点（源码级）：① 漏斗同步落定——`commitPendingDeletion(id:)` 以现行登记时刻走值键控裁定后同步调 `removeMemoWithReclaim`，回收 Diag 行在 commit 内、先于摘登记落行，返回时登记已摘、全集已无此篇；② Diag 窗口语义——`windowEntries()` 取 ts ≥ 本步起始的 `DiagLog.today`（内存环，`log()` 主线程同步入环；1s 节流只辖落盘不辖入环），故定删与 reclaim 行断言同一步内无竞态；③ 同步断言有先例——recycle_bin_roundtrip 定删步（callInternal）即在 commit 后同歩同步断言全集无此篇，本景新步同此形态。

## 三、修法（MomentBridgeScenarios.swift）

1. **步 4/7 驱动改判**：步函数 `gcCommitWaitStep`（kind waitDiag、标签「window expiry commits X」）整段替换为 `gcExplicitCommitStep`（kind callInternal、标签「explicit commit via recycle funnel X」），两处调用（gcA、gcB）同改；步数与步序不变。步内序：
   - **负对照两断言（定删前）**：`still_pending_before_commit`（目标仍在待删集内——软删不自动提交）+ `attachment_not_yet_reclaimed`（该步待回收 fid 字节 + 名册仍在——集内引用未被提前回收）；两条合起锁两态模型不变量、防自动提交回潮；
   - **显式定删**：`ctx.library.commitPendingDeletion(id:)`——与 recycle_bin_roundtrip 定删步同一回收漏斗；
   - **原两断言逐字保留**：`truly_deleted_after_window`（expected「absent everywhere」）+ `reclaim_diag_line`（expected「ATTACH reclaim line with <fid>」）。前者断言名中的 after_window 为沿革遗留词（同 snapshot_pending_window_restore 景 id 保留口径），判据本体不动。
2. **window 措辞退役**：注册表摘要改判（「软删入回收集 → 经回收漏斗显式定删 → 回收对账（…集内未定删保留…）」+ 沿革注记旧「窗口定删」驱动随 0.9.81 退役）；景头步序注释同步；景内 C 步标签「pending window: C attachment retained」改「in recycle bin: C attachment retained」、其断言 expected「present in window」改「present in bin」（断言名 `pending_reference_retained` 不动——OG150-6 在锁、语义仍准）。

## 四、verify 沿革（OG150-6 扩充）

- OG150-6 注释加改判注（本节二、三的口径全文入账）；标记清单扩充：`func gcExplicitCommitStep`、`still_pending_before_commit`、`attachment_not_yet_reclaimed` 入在位检查；新增**退役残留零容忍**：`gcCommitWaitStep`、`window expiry commits` 在场景文件内出现即红。
- 负对照实测：向场景文件回植旧步函数名 + 旧步标签（注释行形态）→ OG150 恰红两条（retired window-drive residue ×2）；还原后复绿 `OG150 OK`。在位标记的咬合另有实证：首跑时负对照两断言名因源码字符串拼接分行（`"still_pending" + "_before_commit"`）不合连续字面，OG150-6 当场恰红、改单行字面后绿——锁按连续字面计，落码已对齐。
- 本机 verify_ios.sh：**940 ✓ / 6 ✗**，与 0.9.82 基线逐字同集（6 红全为本机无产物环境红），**零新红**；`swiftc -parse MomentBridgeScenarios.swift` 过。本线零 Rust 改动。

## 五、装机复跑判读格（0.9.83 装机后主线复跑本景）

- **全绿判读**：步 4/7 各四断言全绿（负对照两条 + 原两条），步 5（独有回收、共享与 C 留）、步 8（共享回收、C 留）、末步恢复 C 后 oc 仍在，终态 ok。
- **分红判读**：步 4/7 负对照红（still_pending / not_yet_reclaimed 任一）= 自动提交或提前回收回潮，属**产品面**问题、升级处理、勿再改景；`truly_deleted_after_window` 绿而 `reclaim_diag_line` 红 = 定删落定但回收记账面异常，单独定界记账链；步 4 红且 gcA 仍在集内 = 漏斗显式定删在真机未落定，按 Diag 删除链行（定删/回收/失败行）定段。
- 未验声明：本机无 iOS 运行时，场景实跑不在本线证据面——以上为判读格，不冒充已验。
