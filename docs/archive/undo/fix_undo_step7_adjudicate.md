# 撤销步 7 / 重做光标落开头 — 裁定与根治（fix_undo_step7_adjudicate）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


分支 `fix/undo-step7-adjudicate`（基线 main b7a238a / 0.9.80），三笔：
`4801ee8`（场景前提，[150] US150）→ `1880f4e`（应用根治，[151]）→ `7c9f143`（断言组 [151] UR151）。
未推送、未出包，随 0.9.81 组版。

## 一、缘起与证据面

- 0.9.80 装机桥复跑 `undo_redo_roundtrip`（runId ebd12b28-ea94）：步 1–6 全过（锚重构核心主张装机 proven），步 7「undo syncs focused view」两红：
  1. `real_path_type_in_model`：期望「自检段落甲己庚」，实际「庚自检段落甲己」——庚落在文本首位。
  2. `caret_restored`：期望 sel=6+0，实际 sel=0+0。
- 同轮步 6 的 Diag 留下旁证：`EDIT redo 余栈 … focus=b-35639f84@0(fallback)`——重做恢复走兜底落点（步 6 判据不锁该行，当时未被判读抓出，本报告登记为判读漏项，步 6 沿革注已补预期变化）。
- 用户真机一手证据（2026-11-30 11:16，0.9.80）：三指撤销正常、重做也正常，但**重做后文本重新出现、光标落在开头而不是文末**，明令根治。与步 6/7 的 `@0(fallback)` 同签名。

## 二、裁定全账：两红两因，甲乙各一（丙的形态：分开修、分开记账）

### 甲（场景前提缺失）— 步 7 第一红的主因，兼第二红的前提因

- 步 7 入步选区为步 6 的设计内终态 `@0+0`（幻影步会话以 caret 0 认领、末次 undo 按条目所附 @0+0 恢复，皆设计内行为）。
- 本步意图「文末键入」，但场景的 `requestFocus` 完成判据只覆盖 `editingBlockId`（其契约 = 等 didBeginEditing 落定）；块已在编辑中时可零焦点事件「成功」返回，**落点不在判据内**。场景未显式落文末、亦未回读——庚落在现光标 0 处入文本首，撤销按馈入所记 0+0 恢复：应用两面均忠实于记录，坏的是前提未立未验。
- 与 0.9.76 那次步 7 红同族不同形：彼时是 insertText 直写存储（键入面量法错），此次键入面为真实委托链、错在落点前提。沿革已写入步 7 段内注与 [150] 组头。
- 处置（`4801ee8`）：键入前显式落文末（`tv.selectedRange` 直置）+ 回读断言 `caret_at_end_before_type`；原判据 `real_path_type_in_model` / `caret_restored` 一字未动；共享 helper `requestFocus` 契约不塞落点面（US150-4 锁）。

### 乙（应用缺陷）— 用户真机症状的机制，重做落点无记录可依

- 旧形态下，`UndoHistoryCore.performUndo` 把当前态压重做栈时，条目的 `sel` 只能取调用时刻的实时抓取 `currentSel()`。`currentSel()` 仅在编辑块的文本视图已注册时给出真值；撤销常在**无实时编辑视图**的情境被调用（辞焦后、三指手势/菜单路径、视图未注册），抓空即 nil——重做条目落得 `sel = nil`。
- 其后 `performRedo` 返回该条目，`EditorModel.restoreSelection(nil)` 只能走第一文本单元兜底 `@0(fallback)`：**文本回来、光标落开头**。用户走的正是手势路径，与真机症状逐点吻合；0.9.80 步 6 的 `@0(fallback)` 为同签名旁证（该步撤销在辞焦态调用）。
- 结论：重做落点在旧形态下**由调用情境决定**（抓得到就对、抓不到就落开头），而非由编辑事实决定——这是缺陷本体，与步 7 场景前提互不相干：前提立住也救不了辞焦态撤销后的重做落点。

## 三、根治应然与落码（`1880f4e`）

应然：重做文本编辑后，光标回到该编辑的既成位置（重现文本之末 / 条目记录的编辑后选区）；落点由**编辑事实**决定，与撤销/重做被调用的情境无关；兜底只许在真不可映射时发生。

落法 = 条目记录传递（`MomentUndo.swift` 核心 + `MomentEditorModel.swift` 接线）：

- `UndoEntry` 增两面：`selAfter`（本条目载荷态在重做方向的**后继态选区** = 守卫编辑的编辑后选区）、`selBefore`（前驱态选区，仅重做条目携带、由 performUndo 自被弹条目的 `sel` 转存）。
- 文本馈入（`EditorModel.noteTextWillChange`，生产侧单一调用点 = 委托链 shouldChange 路径）恒算 `selAfter = 替换起点字符偏移 + replacement.count`（字符口径，与 `sel` 同面），随守卫条目记账。
- 爆发续键逐键刷新栈顶守卫条目的 `selAfter`（爆发整体重做落**爆发末位**，而非首键后位置）；去重命中时 `selAfter` 与 `sel` 同步刷新（nil 不覆有）。
- `performUndo`：压重做条目 `sel = target.selAfter ?? currentSel`、`selBefore = target.sel`。
- `performRedo`：压回撤销条目 `sel = target.selBefore ?? currentSel`、`selAfter = target.sel`。往返对称，落点全程由记录决定；实时抓取降为**无记录时的兜底**（结构 op 经 `recordOpBoundary` 不提供 selAfter，其选区语义不由文本编辑事实决定，沿用抓取/兜底，行为不变）。
- `restoreSelection` 映射门一字未动（UR151-4 锁）：`sel` 在位且其块在恢复后文档中仍为文本单元才落点（按单元字符数钳制），余者才走第一文本单元 `@0(fallback)`——降级面不扩不缩。

**何时才真不可映射（兜底正当域）**：① 条目无 selAfter 记录且调用时无实时抓取（结构 op 步进的常态）；② 恢复后文档中目标块已不存在或已非文本单元（块被删/转原子块，落点失去载体）；③ 栈内条目先于本机制产生——历史栈不跨启动持久化，实际不发生，仅结构上成立。核心**不伪造落点**：无记录 + 无抓取时步进条目 sel 恒 nil（负对照锁）。

## 四、断言（[150] US150 + [151] UR151，锁机制、带负对照）

- US150（`4801ee8`）：步 7 前提断言在位 / 落点次序（落文末 → 回读 → 键入）/ 原判据不放宽 / requestFocus 契约不动。
- UR151-1 表驱动（`MomentUndo.swift` 独立编译实跑，六景）：单键无抓取往返落点由记录决定（undo 回编辑前选区、redo 回编辑后选区）；爆发 selAfter 随末键刷新、重做落爆发末位；往返对称（再 undo/redo 落点不漂）；**负对照**：无记录 + 无抓取 → redo 条目 sel 恒 nil；无记录时实时抓取兜底仍在；去重 sel/selAfter 同步刷新。
- UR151-2..4 静态锁：文本馈入 selAfter 接线形态 / performUndo·Redo 传递点形态 / restoreSelection 映射门不变。

## 五、验证账（接管线实跑，2026-11-30）

- swiftc -parse：MomentUndo / MomentEditorModel / MomentBridgeUITest 三文件全过。
- UR151-1 独立实跑：正向 `REDO_SEL_PASS`。
- **负对照实跑恰红**：将核心回植旧形态（步进只用 currentSel、无记录传递）后重跑表驱动，恰 5 项红——`redo_sel_from_record` / `burst_redo_sel_last_key` / `roundtrip_undo_sel` / `roundtrip_redo_sel` / `dedup_selafter_refreshed`；边界项（负对照 nil、抓取兜底、去重 sel 刷新）在回植形态下仍绿，证明断言锁的是记录传递机制本身、未误伤兜底域。
- verify_ios.sh：基线（b7a238a，release-0980 树实跑）885 ✓ / 6 ✗；本线双跑均 893 ✓ / 6 ✗——绿集增量恰 US150×4 + UR151×4、零丢失（集合口径比对），红集与基线逐字同集（6 条均为产物缺失环境红：ipa/Assets.car/开屏向量/语言包产物/SG49 样本），双跑绿集全等。棘轮常量未动。

## 六、前任现场与接管判断（如实记账）

- 前任已提交 `4801ee8`（甲处置）后，未提交改动（MomentUndo +67 / MomentEditorModel +11 / MomentBridgeUITest 沿革注 +6 / verify [151] +158）无回报结束，报告未写。
- 接管判断：**未提交实现 = 完成待验，非半成品、方向无误**。依据：核心传递设计闭环（馈入算定 → 爆发/去重刷新 → 步进传递 → 往返对称），接线为生产单一馈入点，断言组成套且含负对照；本线通读后未改其实现一行，工作 = 补验证（parse / 表驱动正负对照实跑 / verify 双跑对基线）+ 分笔提交 + 本报告。

## 七、装机复跑判读（0.9.81 组版后主线执行）

收口须三格全绿：

1. **桥景步 7**：复跑 `undo_redo_roundtrip`，步 7 全断言绿（含新前提断言 `caret_at_end_before_type` 与原判据 `real_path_type_in_model` / `caret_restored` 期望 sel=6+0）。
2. **步 6 Diag 形态**：同轮 Diag 中 redo 行 `focus=` 应呈**映射落点**（`@<替换末位>` 形态），不再出现文本重做走 `@0(fallback)`；若仍见 fallback，先查该步撤销调用情境与条目记录是否齐备（selAfter 是否随馈入入账），不许径判场景。
3. **用户真机终判**：编辑一段文字 → 三指左滑撤销 → 三指右滑重做，文本重现后**光标落文末**（而非开头），以用户实滑为准。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 两组在落线时自编 [150] US150 / [151] UR151，分别与孤儿线 [150] OG150 三撞、提示条线 [151] UB151 撞号，组版时改判 **[154] US154 / [155] UR155**（组头沿革已同步，锁值/判据一字不动）；本报告内 [150]/[151]/US150/UR151 字样为落线时原貌，以组版后编号为准。§七三格判读留 release_0.9.81.md §四装机执行。
