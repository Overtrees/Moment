# 撤销/重做第三轮根治：焦点不记账 + 载荷完整性锁（refactor_undo_history_core）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线 main `9a0e252`（0.9.78），分支 `refactor/undo-history-core`。不推送、不出包（主线急组版）。

## 一、真机证据（0.9.78，2026-11-30 09:16–09:17 CST，主线实拉 Diag）

- 投递面已通：`EDIT gesture swipe armed` ×2、`EDIT undo/redo route system-gesture` 共 10 次落行——三指识别器真投递，二轮的投递修复成立。
- 步进面空转：`EDIT undo core dedup` 一秒内 total=1→10；`step-empty side=redo` 反复；唯一真步进 09:17:01 `step-skip n=1` 后 `余栈 undo=9 redo=1 focus=b-3168f3ad@0+0`；几乎每次撤销后跟 `barrier skip session anchor`；各余栈行 focus 恒 @0+0、merged=0。
- 用户口径：第一次三指滑必须肉眼可见地撤销/重做——不成立。

## 二、首要假设逐项检验（任务书五项，代码实证）

**① 条目载荷是活引用——证伪。** `history = UndoHistoryCore<[String: Any]>`（MomentEditorModel.swift），`snapshot()` 返回 `["title", "doc": blocks.map { $0.flushedNode() }, "layout"]`；`flushedNode()`（MomentLibrary.swift）逐块新建字典，文本块 children 由 runs 重建——纯值语义，无活引用入栈。

**② 规范键不含文本变化——证伪。** `snapshotKey` = 全快照 `JSONSerialization` + `.sortedKeys`；文本同步链完整：`textViewDidChange` 同步 `block.runs = Marks.runs(from: tv.attributedText…)` 与 `block.text = tv.text`（MomentEditorText.swift Coordinator），`flushedNode` 在 runs 变化时重写 children。故纯键入路径上键随文本变。

**③ 馈入存的是编辑后态——证伪（无病）。** 馈入点在 `shouldChangeTextIn` 放行点、变更落模型之前，惰性工厂在检查点求值 = 变更前态；`performUndo` 弹栈顶为目标、当前态压 redo，配对正确。

**④ 会话锚再生循环——证实为污染源（本轮病灶）。** 屏障（`historyBarrierKey`）只罩「撤销/重做刚应用之态」：命中才整跳；任一真实编辑面进入即清键。其后任何一次落焦（点入另一块、焦点恢复、视图重建）只要文档键与屏障键不等，会话开始即走 `recordOpBoundary`——**压当前态锚 + 恒清重做尾 + 断爆发合并链**。锚的产生频率由焦点事件决定、与编辑事实无关：栈被当前态条目灌满（余栈 undo=9 而真实编辑寥寥）、重做尾在无任何步进时消失（09:16:38 redo=1 → :43 起 `step-empty side=redo`，中间无 redo 步进）、每次撤销后的焦点恢复再触发会话开始（barrier skip 反复）。

**⑤ merged=0 与 dedup 暴涨成因——证实同源。** dedup 暴涨段（:55–56，total 3→10）无 selrefresh 行随行——selrefresh 只在文本馈入去重支落行，故暴涨来自 `recordOpBoundary` 面（会话开始/结构边界）而非键入；merged 恒 0 = 合并链被边界记录反复打断（recordOpBoundary 恒断链），键入永远另起条目而非并入。:55–56 暴涨的具体焦点事件生产者（连点切块/焦点抖动）未能逐一坐实（unknown），但其整个机制类随本轮退役消失。

**结论**：病灶不在核心状态机（E47-3/UR125 表驱动证明其按规约工作）、不在载荷与键（①②证伪）、不在投递（二轮已通）——在**生产侧：焦点事件被当作历史事件记账**。一轮以屏障、二轮以同态跳步，先后在消费侧收口，生产侧污染源始终在位。

## 三、选型论证（扰动面为一等判据，用户 2026-11-30 09:30 约束）

**方案甲（系统原生 UndoManager 单轨）——否决。** ① 本编辑器是多块文档：一块一 UITextView、行随滚动回收重建；系统 UndoManager 是每响应者一份，历史将按块碎裂、随视图拆卸蒸发，跨块语义（拆分/合并/选区恢复）无处安放。② 文档级历史仍须自持一份快照栈，甲等于在自研栈之外再叠一层系统栈——正是 F-12 当年要根治的双轨形态。③ 甲的唯一收益（系统手势投递）二轮已由 UndoSwipeEngine 达成且真机落行证实。扰动面：四入口投递语义、合併分组、焦点恢复全数重写——三案中最大。

**方案乙（引擎载荷重构）——采纳其「锚不入栈」支，余部经检验无须动。** 任务书乙案预设的「条目改不可变值快照 + 规范键覆盖全文」经 ①② 检验**已经成立**（值快照 + 全文键），缺的只是把这一事实锁死的断言（本轮补 [137]）；dedup「只吞真同态」在锚退役后天然成立（馈入去重只在文档自栈顶以来未变时触发，键覆盖全文保证真变必异键）。核心状态机零改动（MomentUndo.swift 本轮 diff 为纯注释沿革更正）。

**落码形态**：会话锚 + 历史屏障整组退役，`textViewDidBeginEditing` 零历史副作用；会话返回点由首键馈入的变更前快照给出（粒度与锚形态逐项等价：锚 = 会话始态，首键馈入条目 = 同一态）。

## 四、落码清单

| 文件 | 变更 |
|---|---|
| MomentEditorModel.swift | 删 `historyBarrierKey` 属性、`pushHistorySessionStart()` 全体；`pushHistory()`/`noteTextWillChange()` 去清键腿；`undo()`/`redo()` 去置键腿；两馈入面在 `.pushed` 时新增 Diag `EDIT undo feed push depth=N src=op\|text`（判读链：feed push → route → 余栈，一次拉取可判三段） |
| MomentEditorText.swift | `textViewDidBeginEditing` 删会话记录调用，注释改判（焦点不记账） |
| MomentUndo.swift | 仅注释：同态跳步的沿革更正（主产源已退役，现只兜「记账后变更未落地/净零变更」的 op 边界）；逻辑零改动 |
| MomentBridgeUITest.swift | 场景改判两条机制断言（见行为变更账 B5），余六步判据原文不动；头部/步注释同步沿革 |
| verify_ios.sh | 新组 [137]；UR121-4 改判（屏障四腿在位 → 退役零残留 + 焦点不记账）、UR121-7 改指新断言名、U4b-3 沿革注 |

## 五、行为变更账（用户 09:30 约束：不得不改的行为点逐项列明）

- **B1 落焦不再使撤销可用。** 改前：仅点入文本块（零编辑）即压会话锚，canUndo 置真，菜单撤销可点——步进它呈「无事发生」（锚即当前态）。改后：落焦零记账，canUndo 只反映真实编辑返回点。理由：该可用性本身就是幻影步的入口，是本轮要根治的现象本体。
- **B2 会话开始不再清重做尾。** 改前：撤销后落焦到非屏障态，会话记录经 recordOpBoundary 恒清 redo（重做在无任何步进时消失，0.9.75/0.9.78 两度真机实证）。改后：redo 只由真实编辑清（键入馈入与结构 op 的新分支语义，清尾点即编辑点，与改前真实编辑路径一致）。
- **B3 撤销深度只计真实返回点。** 改前深度含会话锚（真机余栈 undo=9 而真实编辑寥寥）；改后深度 = 可见步数。场景八步深度账已逐项复验（burst merged=4、phantom n0/n0+1、clamp 100 均在新形态下成立，推导见场景改判注释）。
- **B4 Diag 词表变更。** 退役 `EDIT undo barrier skip session anchor`；新增 `EDIT undo feed push depth=N src=op|text`。
- **B5 场景判据改判两条（仅机制断言，意图面不动）。** burst 步 `session_anchor_canUndo`（落焦压锚后 canUndo 为真）→ `no_record_on_focus`（落焦后 canUndo 为假）；phantom 步 `barrier_skips_3`（屏障行恰 3）→ `no_phantom_records`（退役机制行恰 0）。其余意图级判据一字未动：爆发一撤整段（merged=4）、新编辑清重做尾、选区恢复 focus= A@1+2、幻影步的重做存活/达替换态/深度 n0 与 n0+1、视图同步（持焦回退 + 光标 + 续打拆块存活）、钳制 100、空栈 no-op。

**行为等价确认项（未动）**：爆发合并窗口 600ms 与分组口径（核心零改动）；选区/焦点恢复（restoreSelection 与条目 sel 语义）；块结构 op 的撤销语义（pushHistory 调用点与时序）；双栏文档行为（不经本链）；同态跳步保留（产源收窄为净零 op 边界）；100 上限钳制；四入口单漏斗单消费。

## 六、对前两轮结论的更正账

- **一轮（fix_undo_redo_apply）「幻影步根治 = 历史屏障」——推翻。** 屏障只罩刚应用之态；病灶不在「锚被消费的顺序」，而在「焦点事件被记账」本身。屏障在位时，非屏障态上的每次落焦照旧压锚、清重做尾、断合并链——0.9.78 的 dedup 暴涨与重做尾消失均发生于屏障在位之时。一轮的协调器保鲜、持焦重载、去重选区刷新三项结论不受影响、仍然成立。
- **二轮（fix_undo_view_sync_step7）「首撤被会话锚消费、以同态跳步收口」——定性更正。** 跳步是消费侧补丁：它让撤销「最终能达」真实条目，但栈内污染（深度虚高、重做尾被清、合并链被断）不在其治理范围。本轮自生产侧退役锚后，跳步的原主产源消失，降为净零 op 边界的兜底（保留，UR125 锁不动）。二轮的投递重构（UndoSwipeEngine 单主投递）与步 7 量法更正成立——0.9.78 路线行 10 次落行即其证据，本轮不动。
- **主线首要假设（载荷存活引用 / 规范键不含文本）——两项均证伪**（见 §二 ①②，附代码坐标）。三轮来此问始终靠推论，本轮补上缺失的锁：[137]-1 以模型同规约（值字典载荷 + JSON sortedKeys 键，契约本体由 [137]-2 普查锁定与 app 代码同式）驱动核心，断言「连续两次真实编辑的条目载荷互不相等、键互不相等、往返逐值回读」——该性质自此有回归锁，不再靠人读代码担保。

## 七、断言与负对照

- **[137]-1 载荷完整性表驱动**（宿主 swiftc 编译 MomentUndo.swift + 内嵌驱动）：键/载荷两两互异、两次编辑条目依次入栈、同态馈入去重、撤销/重做往返逐值回读文本（基线 → 基线甲 → 基线甲乙）。实跑 `UNDO_PAYLOAD_PASS`。
- **[137]-2/3 契约普查**：snapshot 经 flushedNode 派生、snapshotKey = JSONSerialization + sortedKeys、馈入惰性工厂同式、feed push 打点两面在位、场景新断言名在位且旧名零残留。
- **UR121-4 改判**：会话面声明/调用、屏障键声明/赋值、屏障 Diag 字面在模型侧零残留；didBeginEditing 段内零历史记录调用形态。**UR121-7 改指** `no_phantom_records`。
- **负对照（副本回植，实跑）**：
  1. 驱动键函数回植常数（空键缺陷）→ 恰红 8 项：keys pairwise distinct / edit2 entry pushed / same-state feed deduped / undo1、undo2、redo×2 往返回读 / stacks after undos——全在载荷完整性族。
  2. didBeginEditing 回植 `pushHistory()` 调用 → UR121-4 恰红（didBeginEditing records history + direct pushHistory residue 两点名）。
  3. snapshotKey 摘 `.sortedKeys` → UR137-2 恰红（snapshotKey drift）。

## 八、验证结果

- swiftc -parse：四改动文件全过。
- verify_ios.sh 双跑：红集与基线（9a0e252 原样）**逐条相同**——仅 6 条本机无产物类环境红（ipa 不存在、Assets.car/开屏 JSON/语言包缺失、SG49-4 无样本），与本线无关；UR121 改判项、[137] 全绿；棘轮未抬帽、无新红。
- 退役面 grep 零残留：`pushHistorySessionStart`、`historyBarrierKey` 的声明/调用/赋值形态全仓为零（仅报告与注释沿革中作历史叙述提及）。

## 九、装机判读指引（组版后主线一次 Diag 拉取可判）

键入时应见 `EDIT undo feed push … src=text`（每爆发段一条）；三指滑应见 route 行后跟 `余栈` 且深度按真实编辑数递减；焦点切换（点块/辞焦再入）不应产生任何 feed push / dedup 行；撤销后切块再回来，redo 仍可用且步进达标的态；`EDIT undo barrier` 行恒为零出现。

## 十、未尽事项

- :55–56 dedup 暴涨的具体焦点事件生产者未逐一坐实（unknown）——机制类已整组退役，该问题自此无从复现，无须再追。
- `materializeMdTrails`（失焦补尾随空段）仍在 didEndEditing 改文档而不自记边界：其效果并入上一编辑段的撤销粒度——此为一轮前既有行为，本轮未动（行为等价约束），如需独立成步另议。
