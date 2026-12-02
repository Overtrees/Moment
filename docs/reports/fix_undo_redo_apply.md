# 撤销/重做三症根治（fix_undo_redo_apply）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线 main `418daec`；分支 `fix/undo-redo-apply`（worktree `~/workspace/Moment-undofix`）。用户真机 0.9.75 报告三症：① 三指滑动撤销/重做没生效；② 更多菜单点撤销后文字不立即消失、光标跳回行首，点「完成」收键盘后文字才消失；③ 撤销后原地打字、按回车，新打的文字消失。

## 一、三症定因（逐项，附证据等级）

### 症 1 · 三指滑动无反应 —— 系统手势投递面被钉死（proven：投递面代码 + Diag 缺席互证）

- iOS 文本交互的三指滑动（撤销/重做）、摇一摇、编辑菜单撤销项，投递终点只有 `UITextView.undoManager`。`EditorTextView` 把 `undoManager` 覆写为 `nil`（E2/F-12「防双轨」旧判），等于把系统手势投进虚空。
- 替代物是自加的两枚三指 `UISwipeGestureRecognizer`（`installUndoSwipes`）。其触发点 `undoSwipeFired/redoSwipeFired` 无任何 Diag；主线真机复现窗（2026-11-29 20:28:50–56）内只有会话边界的 dedup 行、无一条撤销步行/空栈步行——手势尝试从未到达漏斗（inferred：识别器与文本交互/滚动手势的竞争细节不可再分，投递未达为实）。
- 结论：手势不是「进了引擎被吞」，是**根本没有可达的投递面**。

### 症 2 · 菜单撤销不立即生效 —— 三层叠加（proven：代码机制 + Diag 互证）

1. **持焦重载门落空（主因）**：`BlockTextView.updateUIView` 的内容重载门为 `(tv.text != block.text || …) && markedTextRange == nil && (!tv.isFirstResponder || versionChanged)`。撤销经 `applySnapshot` 整表换 `BlockState` 实例，新实例 `nodeVersion` 恒自 0 起；协调器 `lastVersion` 记的是旧实例版本（纯打字块恒 0）——`versionChanged` 判假，持焦中（菜单撤销时键盘未收）重载被挡。模型已回退、视图仍旧文；点「完成」辞焦后下一轮更新才放行重载——与用户「点完成文字才消失」逐拍吻合。Diag 节律（undo 余栈 → kb visible=1 → donecapsule done → kb visible=0 → 文字消失）同证。
2. **光标按旧文本落位**：光标消费支在重载之前执行，`pendingCaretOffset` 按**旧视图文本**钳制；条目 sel 又常为 `@0+0`（见下第 4 点），故撤销瞬间光标先跳行首、文本却还在——用户所见「光标回行首、文字不消失」。
3. **幻影锚 + 重做尾被清（重复点按无事发生的来源）**：撤销恢复焦点回落后 `textViewDidBeginEditing` 再触发，其 `pushHistory()`（`recordOpBoundary`）在刚应用之态上压一个同态锚并**恒清 redo 栈**——刚撤销出的重做尾被焦点事件无声销毁；下一次菜单撤销只消费该锚（应用同态、无可见变化）。主线 Diag 三条 余栈行（20:28:41/46/48）栈深恒等（undo=0 redo=1）与此机制逐项吻合（inferred-strong：压锚点在全 op 清单中只有 didBeginEditing 一个非变更记录点）。既有桥场景 selectionStep/phantomStep 的注释与深度账本就以该锚为前提——属已知形态被场景「接受」、真机呈病，本批改判。
4. **条目 sel 失真**：会话锚的 sel 由 `currentSel()` 在 didBeginEditing 瞬间捕获，可能早于点按落点落位（Diag 恒 `@0+0`）；其后爆发首键的馈入（sel = 被替换范围 = 真值）与锚同 key 被 dedup 丢弃，失真 sel 就此定格在条目上。

### 症 3 · 撤销后打字回车丢字 —— 协调器指孤儿块（proven：代码机制逐行可复）

- `BlockTextView.Coordinator` 在 `makeCoordinator` 时一次性捕获 `parent`，`updateUIView` **从不刷新**（同仓 `MomentMdViews` 有此式、文本面独缺）。`applySnapshot` 整表换实例后，协调器全部委托回调都落到已脱离模型的旧实例（孤儿）：
  - `textViewDidChange` 把新打的字写进孤儿的 runs/text——模型块纹丝不动，`scheduleSave` 落盘的是模型（新字从未入模，只活在视图与孤儿里）；
  - 回车时 `splitBlock(orphan, before, after)`：`before` 段写回孤儿（丢失），只把 `after` 段成新块按 id 插回模型——用户所打新字恰在 before 段，整段消失。与症 3 报告逐字吻合。
- 同型面：粘贴（`handlePaste` 同用 `parent.block`）、段首退格并块、列表项（其 BlockTextView 同构）——凡经协调器的结构/文本回调在任意一次撤销/重做后全落孤儿，直到行视图被拆建为止。
- 任务假设「结构操作前把视图文本入模收口」经核**方向相反、不可取**：外部变更后是视图滞后于模型（视图持撤销前文本），在结构操作前把视图文本刷入模型会把刚撤销掉的文本复活。正确收口 = 协调器恒指活块（回调自始落活块）+ 外部变更即时重载视图（症 2 修法），本批按此落码，此点在报告中明记。

### dedup 规则判读

核心 dedup（同 key 不入栈）与 Web `hist_push` 同口径、本身无误吞：爆发首键与会话锚同 key 去重是设计（场景 burstStep 既有断言）。真机所见「多次撤销尝试被 dedup 吞」实为症 2-3 的幻影锚消费与会话边界记录，非 dedup 之过；dedup 唯一需修的是去重时连带丢弃真值 sel（症 2-4），已在核心单点修。

## 二、行为基准对表（Web / 原版口径）

| 面 | Web（ops.rs / model.rs） | 本批原生落点 |
|---|---|---|
| 应用即时性 | `step_undo` 先全量同步再 `doc.set` + epoch 整体重挂——视图是模型的纯函数，应用即时可见 | applySnapshot 版本承接使持焦重载门放行 + 重载前置于光标消费，达成同等即时性（不走整体重挂、保原生视图连续性） |
| 光标恢复 | `restore_focus`：回到操作前所在块、偏移按恢复后文档钳制 | 原生 F-11 既定口径（条目附变更前选区恢复，EDT-14 步 5 定案）保留；本批只修 sel 失真（去重刷新），不改口径 |
| 分支语义 | 撤销后新输入与栈顶不一致即分叉截断（step_redo 同理） | 核心既有（recordOpBoundary/文本馈入恒清 redo）保留；新增屏障只作用于**纯焦点事件**的会话记录，不碰真实编辑面 |
| 三指手势 | Web 无此面（浏览器无系统撤销手势） | 原生系统面：undoManager 转发投递（见三.4），与菜单/Cmd+Z 同漏斗 |

## 三、根治落码（分笔）

1. `839bfb0` 核心（MomentUndo.swift）：`noteTextWillChange` 去重命中且馈入 sel 非空时，以馈入 sel 刷新栈顶条目 sel（载荷/键不动），并发 `selrefresh side=undo` 事件行。
2. `84e41bc` 模型（MomentEditorModel.swift）：
   - `applySnapshot` 经 `carryVersions` 按 id 承接旧 `nodeVersion + 1`（itemStates/nestedList 递归），存活块在视图侧恰呈一次「版本已变」，持焦重载门按既有口径放行；
   - 历史屏障 `historyBarrierKey`：undo()/redo() 应用后置刚应用态键；新增会话专用记录面 `pushHistorySessionStart()`——当前态命中屏障即整跳（Diag `EDIT undo barrier skip session anchor`，不清 redo、不压栈）；`pushHistory()`/`noteTextWillChange()` 进入即清屏障（真实编辑自此新分支）。
3. `b5ad89a` 文本视图（MomentEditorText.swift）：
   - `updateUIView` 首行 `context.coordinator.parent = self`（协调器保鲜，孤儿类总根治）；
   - 内容重载段前置于焦点/光标消费支之前（落点按恢复后文本钳制）；
   - `EngineUndoManager`：`undo()/redo()` 直达漏斗并记 `EDIT undo/redo route system-gesture`，`canUndo/canRedo` 直读引擎旗，`registerUndo` 空转（不存系统动作、无第二轨）；`EditorTextView.undoManager` 返回之；两枚自加滑动识别器整套删除（grep 零残留）；`textViewDidBeginEditing` 改走 `pushHistorySessionStart()`。
4. `54c1edd` 场景（MomentBridgeUITest.swift）：`undo_redo_roundtrip` 幻影步改判屏障语义（barrier 行恰 3 + 重做尾存活 + redo 真达替换态 + 深度账 n0/n0+1）；新增**视图同步步**（真实 `insertText` 委托链：模型入字 → 漏斗撤销 → 持焦视图即时回退 + 光标恢复断言 → 续打 + 回车后新字留存断言）。
5. `90f04d0` 断言（verify_ios.sh）：新组 [117] UR117-1..7（见四）；E47-1 手势锚改指转发覆写、E47-5 第三腿改指 `EngineUndoManager` 在位、U4b-3 幻影判据改指屏障行（均沿革注在位、弱形态计数不变）；E47-3 表驱动增 h9/h10 两例（去重 sel 刷新 / nil 不覆有）。

## 四、断言与负对照

- [117] UR117：七面点名/段位普查（协调器保鲜在位且居首、重载前置、版本承接接线与函数体、屏障四腿、手势转发面 + 识别器零残留、核心 sel 刷新、场景新账 + 旧账零残留）。
- 负对照（副本回植、禁 git checkout，实跑）：
  - 摘协调器保鲜行 → UR117 恰红 `UR117-1 parent refresh missing`；
  - 屏障置键改空 → UR117 恰红 `UR117-4 barrier not set in undo/redo`；
  - 回植 `installUndoSwipes` 字面 → UR117 恰红 `UR117-5 swipe residue`；
  - 核心摘 sel 刷新段 → E47-3 表驱动恰红一条 `FAIL h9 dedup refreshes anchor sel`（原样核心 UNDO_CORE_PASS）。
- verify 双跑：红集与基线（418daec worktree 无产物）逐项恒等——6 红全为产物/环境红（ipa 缺失、Assets.car、开屏矢量 ×2、语言包、SG49-4 样本）；源码断言零新红；PD73 棘轮未动（CNT/FLOOR/PRES 形态计数不变）。
- swiftc -parse：全 55 个 .swift 文件全过。

## 五、装机终判项（未冒充已验）

桥场景（undo_redo_roundtrip 含新视图同步步）须随下一组版在真机/桥上实跑；以下为真机手势面终判：

1. 编辑中三指左滑 → 文字即时消失且 Diag 出现 `EDIT undo route system-gesture` + `EDIT undo 余栈`；三指右滑同理重做。
2. 更多菜单点撤销 → 文字当场消失（不经「完成」）、光标落恢复点；随即点重做应可用（重做尾不被焦点回落销毁）；连续多次撤销逐次真实回退、无空耗步。
3. 撤销后原地打字 + 回车 → 新字留存、正常拆块。
4. 摇一摇撤销弹窗与编辑菜单撤销项（如出现）同走漏斗、不双撤。

已知边界：转发管理器的系统投递依赖持焦文本视图的文本交互——未持焦时三指滑不达（与系统面一致，菜单/快捷键仍在）；`registerUndo` 仅空转选择器式登记，Swift 闭包式登记为 UIKit 内部不用面，未覆写（泛型方法不可覆写，登记即便发生也只由本管理器的 undo()/redo() 消费、已双双覆写，无第二轨）。
