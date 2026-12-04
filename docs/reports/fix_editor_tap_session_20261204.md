# 正文点按不立编辑会话根治（0.9.115 装机续证 → 机制替换）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

- 线：fix/editor-tap-session-20261204，自 release/0.9.115 尖 3124df38 拉，独立 worktree。
- 起因：0.9.115 装机后用户真机实报正文仍点不了；主线 Diag 实证 tap/claim/gate 三段全通而 `EDIT focus begin` 全天 0 行。
- 结论先行：病根不在某一环，在**机制形态**——「以状态谓词开关 isSelectable」把长按分工仲裁放进了视图状态层，而 isSelectable 是含落焦/会话接合在内的文本交互**总开关**，其同步骑 SwiftUI 声明式更新轮、落焦投递是 UIKit 命令式的，两轮对齐无构造保证。0.9.114 坏在门关吞投递、0.9.115 坏在同耦合的另一关节（翻转同轮投递不接合 + 意图早亡门回关），是同一形态病的两次发作。本线按红线第 3 条**整段换机制**：可选性恒开、点按归 UIKit 原生、分工仲裁收敛为单一规则 + 手势层执行。旧机制（选区门 + 旁观识别器 + 意图就绪条款）整段退役、零兼容层。

## 一、通读账（落码前通读，承红线第 1 条）

### 1. 点按入口（115 形态）
- `MomentEditorTextView.swift`（BlockTextView，UITextView 子类）：init 两路（coder/frame）各调 `installFocusTap()`，装一枚 `UITapGestureRecognizer`（cancelsTouchesInView=false、delegate=self）。`gestureRecognizerShouldBegin` 旧形态对该识别器恒 true、对余皆 super。识别器回调 `focusTapFired` → `handleFocusTap(at:)`：五重守卫（navEditor/navBlockId 在位、非 editing、focusBlockId≠bid、无块菜单在席、按下-松开 ≤0.35s）→ `caretRect(for:)` 求落点 → 写 `pendingCaretOffset` → 写 `focusBlockId`（意图）→ Diag `EDIT tap focus`。
- 即 115 的点按全程是应用代码：系统点按识别器之外另起旁观识别器，把落点与意图写进模型，靠模型状态变化触发 SwiftUI 更新轮，再由更新轮认领投递。系统自身的点按落焦路径被这条旁路架空（旁观识别器不取消触摸，但文本视图当时 isSelectable=false，系统落焦不发生）。

### 2. 选区门（SEL238 引入、TF239 改判后形态）
- `MomentEditorText.swift`：`selGateWanted(editor:blockId:)` 静态谓词 = 编辑中 ∨ 意图在途 ∨ 初始认领目标；`applySelGate(_:editor:blockId:)` 把谓词结果写 `tv.isSelectable`，变化时记 `EDIT sel gate on/off`。消费点三处：makeUIView 初值、updateUIView 每轮同步、navFocus 投递前显式开门。
- 谓词的读源全是 `@Published`/模型状态，写源是 SwiftUI 更新轮——门的开/关与投递时序之间隔着一整轮声明式更新。

### 3. 认领消费（focus claim）
- `consumeFocusRequest(_:editor:editorReady:)`（MomentEditorText.swift）：读意图 → becomeFirstResponder → 成功记 `EDIT focus claim … ok=1 try=N gate=<isSelectable>`；失败有界重试（≤3，逐次 90ms）。调用面四点：updateUIView 消费支、递归重试、入窗钩 `attemptPendingFocusClaim`、定义行。
- **115 的关键形态**：consumeFocusRequest 成功后的异步块与 updateUIView 的已持焦落点支，都在 begin 之前就把 `focusBlockId` 清掉（投递卫生按「回 true = 已交付」设计）。另 `revokePendingFocusRequest` 为 navFocus 成功路径的清账口。

### 4. 会话见证
- `Coordinator.textViewDidBeginEditing`（MomentEditorTextCoordinator.swift）是全仓唯一置 `editingBlockId` 之处，并记 `EDIT focus begin`。`editingBlockId` 的置位不变量 = delegate 独占。全天 Diag 该行 0 次 ⇒ 会话从未成立，与其他三段全通并存。

### 5. 模型清账普查（focusBlockId 全部写点）
- 写：handleFocusTap（点按）、navFocus（跨块导航）、beginMdEdit（MD 分支）、claimInitialFocus（转场初始认领）。
- 清：consumeFocusRequest 成功异步块、updateUIView 已持焦支、耗尽定账、revokePendingFocusRequest（nav 成功路径）、textViewDidEndEditing 一带。
- 即「意图存活期」由多处清账点共同决定，其中两处在 begin 之前触发——意图的存活没有任何单点保证。

### 6. 画布聚焦 / 实例同一性（嫌疑面②③排查结论）
- 画布聚焦路径（`EDIT canvas focus`）在本轮 Diag 窗口内无与 tap 对齐的抢占行，且认领与门的视图实例同出 updateUIView 的同一 `tv` 参数——嫌疑②③在证据面不成立（inferred 级别排除，不作定因支柱亦不需修）。

### 7. mdBranch 与 beginMdEdit 对照组
- `beginMdEdit`（MomentEditorModelMd.swift）：先同步置 `editingBlockId` 再置 `focusBlockId`；其 BlockTextView 由分支切换新建、makeUIView 初值即按当时状态求值。它从不依赖「意图在 claim→begin 窗口内存活」——对照之下，正文路径的病灶结构清晰：正文视图是长驻实例、门靠逐轮同步、意图靠多点清账，三者叠加才成病。

### 8. navFocus（同病面）
- navFocus 成功路径在投递后调 revoke 清意图——与正文路径同一「begin 前清意图」形态。门退役后其 applySelGate 调用一并摘除，revoke 改为只清落点副产物。

## 二、五段时序对账（115 真机 Diag，单 tap 全程）

样本块 b-f47721b4（窗口 ts 1796384027000–1796384034000，本线亲拉对齐）：

| 段 | 时刻（相对） | Diag 行 | 判读 |
|---|---|---|---|
| tap | T+0 | `EDIT tap focus at=55` | 旁观识别器接到真实点按、落点已写 |
| gate on | T+2ms | `EDIT sel gate on` | 意图触发更新轮、门开 |
| claim | T+28ms | `EDIT focus claim ok=1 try=1 gate=1` | 投递回 true、投递瞬间门开 |
| （意图清账） | ≈T+28ms | 无行（代码路径） | consume 成功异步块 + 已持焦支在 begin 前清 focusBlockId |
| gate off | T+82ms | `EDIT sel gate off` | 下一更新轮谓词失去意图项、门回关 |
| branch | T+31/T+85ms | `md branch editing` → `md branch source` | 渲染分支随编辑态未立而回落 |
| begin | — | **全天 0 行** | didBeginEditing 从未触发，会话从未成立 |
| kb | 另一例 | claim 后约 450ms `kb visible=1`、约 1.1s 后 `=0` | 键盘闪现即塌（主线所报、本线补拉时 App 已切后台未对齐复核，登记为旁证不作支柱） |

全账规模：`EDIT tap focus` 20+ 行、`EDIT sel gate` 41 行拍打式翻转（on→约 80ms off、与每次点按同步）、`EDIT focus claim ok=1` 多行、`EDIT focus begin` 0 行。

## 三、定因分级

- **proven（状态机层）**：点按路径把 `becomeFirstResponder()==true` 当会话已建立、并在 begin 前退役唯一持门状态 focusBlockId；会话只在 didBeginEditing 置 editingBlockId 时成立；claim 与 begin 之间窗口内门的存活只靠意图，而意图在窗口起点即被销毁。Diag 五段对账与代码清账点逐项对位。
- **机制层判定**：门机制要成立，须三个时序不变量同时成立——门在投递时已开、投递落在已落定视图、意图存活至 begin——且每一个都是后补的（SEL238 初版无意图项、TF239 补意图项、115 又坏在意图存活）。无法以代码证据证明「病不在机制形态」，按用户 19:55 令换机制。
- **inferred（不作支柱）**：UIKit 在 isSelectable 于 becomeFirstResponder 同轮/紧邻轮翻转时不接合编辑会话的微观机制——与全部证据相容，但本线不依赖它定罪；状态机层证据已足。

## 四、三问答卷

**Q1：文本选择与块是什么关系？冲突是否只在「非编辑块长按」一个手势的双认领？**
是，只在一个手势。证据：① 点按从未冲突——SEL238 之前点按全走原生且可用，拾起引擎是长按识别器、点按不达；② 编辑块选区从未冲突——编辑中行武装解除（dragAllowed=false）、引擎构造让行；③ 选择本身与块模型零耦合——选区全程活在 UITextView/TextKit 内，块模型只经 didChange 学文本；跨行选择场景的跨行步本身即程序化设 selectedRange 完成。唯一争用面 = ≥480ms 长按同时够格两路：DragPressEngine 的按压识别器与 UITextView 的选区长按，而引擎 `shouldRecognizeSimultaneouslyWith` 对全部识别器恒 true（MomentDrag.swift，0.9.49 明文设计「并行放开」）。

**Q2：当初为何让可选性跟随编辑态？仲裁为何放进视图状态谓词层而非既有手势仲裁层？**
SEL238 求「分工由构造决定、不再靠时序」——0.9.47–0.9.49 拾起时序三轮战争之后，对手势层时序仲裁的信任已耗尽；isSelectable 逐轮同步看起来是构造级保证，且借道既有 updateUIView 同步面只加一行。代价当时不可见：isSelectable 是含落焦/会话接合在内的总开关，其同步骑声明式更新轮、落焦投递是命令式的。仲裁被放进了顺手的状态谓词层，而非拥有手势的层；SEL238 报告 §三「isSelectable=false 不影响程序化聚焦与落焦认领」的等价断言是断言而非证明（主线已核报告原文坐实）。手势层被冻结的另一因：0.9.49「引擎降为纯计时判定」是三轮换来的定案，无人愿重开。

**Q3：SEL238 之前块已
...[truncated 17163 chars]