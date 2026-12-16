# 编辑页正文跨行选择依旧不行——实现存在性定性与拖动相首次实现（fix_editor_selection_drag_arbitration，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

分支 `fix/editor-selection-crossline-20261204`（自 release/0.9.116 尖 e0161370 拉），归 0.9.117 队列。断言组 **[246] SD246**（原取 [245] SD245，与 hashtag 线 HT245 撞号，0.9.117 合流时由主线按 BGS244 先例改判为 [246]、判据逐字不变，见 §七）；桥景 **editor_selection_crossline**（扩步）；Diag 新增记行族 **EDIT sel veto / drag / lock / recog**。用户 2026-12-04 21:49 于 0.9.116 真机续报，22:10 质询纠正排查次序（不许预设机制冲突、先答实现存在性），本报告按纠正后次序组织。

## 〇、结论先行

用户问的「没实现 vs 机制冲突」，定性结论是 **(a) 从未实现**——就**编辑块内跨行拖选**这条路径而言：

- 它自始至终没有任何应用侧实现。历代与正文选区相关的全部代码只有「分工/状态」三层（谁拥有长按、选区状态是否被钳制），**拖动相**（选区随手指推进、滚动为之让行）零代码，整体托付 `UITextView` 原生拖动；
- 原生拖动在本 App 的自定义容器（SwiftUI `ScrollView` + 交互式键盘收起 + 祖先识别器族）里**从未被真实手指验证成立过**：桥景自诞生即声明 `gestureArbitration = unknown`，113 报告自己的 C2 真手指确认项 ①（先点入编辑、长按起选、向下拖过至少一行）正是本轮复报的同一手势，从未通过；
- 真 (c) 机制冲突只存在于**另一条路径**（非编辑块长按的双所有者，113 报告 §2.1 机制 R），已在分工层根治且 116 真机 Diag 复证无病，与本线对象不是同一条路径；
- 本线初版定因曾预设 (c)（「拖动相仲裁丢失」），经 22:10 质询纠正为 (a)：116 Diag 呈现的单次跳变与滚动接管，是**让行从未实现**时的必然形态，不是既有实现被压制的证据。

根治 = 为拖动相**首次**建立应用侧所有权（观测 + 让行锁滚），并同批补齐否决裁决的 Diag 记行（红线第 9 条决策点覆盖）。静态段 ALL PASS（含新组 [245]）、改动 5 个 Swift 文件逐个 primary 真编译零 error、合流门 PASS（见 §六）。

## 一、实现存在性定性（文件/行号/提交级证据）

### 1.1 git 考古：选区相关代码全史只有分工/状态三层

`git log --all -S` 与 `--grep` 普查（2026-12-04 本线执行）：

| 提交 | 内容 | 所属层 |
|---|---|---|
| `16bd002c`（[236]，入 0.9.114） | 选区门 `isSelectable` 按编辑态同步 + `noteSelSpan` span 记行 + 桥景诞生 | 分工（状态门）+ 记行 |
| `b4d3e927`（TF239，0.9.115） | 门谓词含聚焦意图 + 点按改道认领 | 分工（状态门续） |
| `84f3ee98`（0.9.116） | 门整段退役 → 规则单点 `isEditingTextBlock` + `gestureRecognizerShouldBegin` 否决点（`-S` 普查：该否决点全史仅此一笔引入） | 分工（手势层执行点） |

三笔之外，与正文选区拖动相关的提交**不存在**：没有任何一笔曾经增加、修改或删除过拖动相代码。故 (b)「实现过、被某笔改动截断」无从成立——没有可指名的截断提交，因为没有可被截断的实现。0.9.113（用户首报版本）之前更是零选区代码：`DragPressEngine` 自 0.9.47 在位、正文承载自始为逐块 `UITextView`，选区全量原生。

### 1.2 全树普查：拖动相零代码（现行树 e0161370）

- 编辑器文本面三文件（`MomentEditorTextView.swift` / `MomentEditorText.swift` / `MomentEditorTextCoordinator.swift`）对 `touchesMoved` / `touchesEnded` 的覆写数 = **0**；`EditorTextView` 仅覆写 `touchesBegan`（散目标列会话复位，与选区无关）；
- `closestPosition` / `selectedTextRange` 的消费面全仓只有三处：桥 UITest 驱动（`MomentBridgeUITestBlocks.swift`、`MomentBridgeUITestTapFocus.swift`，程序化投递）、`MomentEditorModelNav.swift`（拾起收敛清选 + 落焦，程序化）、`TitleTextField.swift`（标题面，非正文）——没有一处服务于正文选区的触摸拖动；
- 唯一的「跨」选区实现是 F-09 跨块虚拟选区（`MomentXSelBridge.swift`：`selectAllXSel` / `collapseXSel` / `noteXSelNativeSelection`），其定案口径自始为模型级虚拟选区（全选/外接键盘），`plan_cross_block_selection.md` 明示触摸跨块拖选不在范围——它不是、也从未冒充过块内触摸拖选的实现。

### 1.3 113 报告自证：编辑路径当时即被判「无实现可修、风险未证不落码」

`fix_editor_crossline_selection_20261204.md` 原文结构：

- §2.1 机制 R（proven，构造级）= **非编辑**文本块长按双所有者（引擎拾起 converge 清选 / 块跟随吃纵移）——这是真 (c)，其修法（§三）是选区门分工，对象始终是非编辑路径的**所有权划分**；
- §2.2 对**编辑块内**路径的判语是 code-clean（负对照）：「全量通读显示该路径无任何自有钳制」；且把「滚动 pan / 交互式键盘收起在选区拖动期偷走手势」登记为**机制 S：仅为推测、未 proven、按收紧令不落码**，留待装机确认后「另行取证定因，不在本线预设修法」；
- §四 桥景 grades 自述 `gestureArbitration/touchFeel = unknown`（「桥无真实手指，仲裁与手感不冒充已证」）；
- §六 C2 真手指确认项 ① 的手势定义（点入编辑 → 长按起选 → 向下拖过至少一行、期望选区连续跨行扩展）与用户 116 复报逐字同形——该项在 114/115/116 三轮装机中从未被判通过（114/115 的装机失败面在点按会话，跨行项无通过记录；116 用户直接复报不行）。

拾起三轮（0.9.47/0.9.49）的选区议题亦全部在分工面（武装条件、converge 收敛、文本拖放关闭，见 `audit_drag_pickup_round3.md`），从未触及编辑块内拖动相。

### 1.4 定性

**(a) 从未实现**：编辑块内跨行拖选的拖动相在任何版本都没有应用侧实现，其「应该能用」一直是建立在「分工理顺后原生拖动自会工作」的未证预设上；预设的反面（机制 S）在 113 已被登记、被有意搁置，本轮 116 装机证据（§三）使该搁置项成为唯一与实报形态匹配的解释——但其因果身份是「缺失」而非「冲突」：原生容器（UIKit `UIScrollView`）内部自带选区拖动让行，本 App 的自定义容器从未补上这一份。

## 二、通读账（正文选择全链，e0161370）

承载形态：编辑页 = SwiftUI `ScrollView`（`MomentEditorViewContent.swift` 单列/双栏三形态，均带 `.scrollDismissesKeyboard(.interactively)`）内逐块 `BlockRow`，文本块为 `BlockTextView`（UIViewRepresentable）承载的 `EditorTextView: UITextView`（`isScrollEnabled=false`、TextKit 2、`textDragInteraction` 关、`editingInteractionConfiguration=.none`）。

决策点普查（与选区/手势相关的全部裁决面，含 Diag 有无——本线落码前状态）：

| # | 决策点 | 位置 | 裁决内容 | Diag |
|---|---|---|---|---|
| 1 | 长按否决 | `MomentEditorTextView.swift` `gestureRecognizerShouldBegin` | 非本块编辑中 → 否决文本长按（116 引入，规则单点 `EditorModel.isEditingTextBlock`，`MomentEditorModel.swift:115`） | **无（本线补）** |
| 2 | 拾起认领/退让 | `MomentDrag.swift` `DragPressEngine.gestureRecognizer(shouldReceive)` | 行武装（`MomentEditorBlockRowDrag.swift:393` `dragAllowed`，同规则单点）→ 认领；编辑中文本行 disarmed | 有（target/disarmed/norow） |
| 3 | 引擎并行姿态 | `MomentDrag.swift` `shouldRecognizeSimultaneouslyWith` | 引擎识别器对全部他者并行放开（0.9.49 定案） | 有（press state 全量） |
| 4 | 三指撤销 | `MomentDrag.swift` `UndoSwipeEngine` | 三指滑撤销/重做 + 宿主 pan 触点钳 1 | 有 |
| 5 | 三指提示条 | `MomentDrag.swift` `UndoGestureBar` | 三指点按呼出 + 窗级 outside tap（仅条在席时） | 有 |
| 6 | 行点按汇聚 | `MomentEditorBlockRow.swift:301` `.simultaneousGesture(TapGesture)` | 卡编辑态点外退出（`noteRowTap`） | 有 |
| 7 | 容器点按 | `MomentEditorView.swift` body `.onTapGesture` | 同上（惰性区域路） | 有 |
| 8 | 选区状态观察 | `MomentEditorTextCoordinator.swift` `textViewDidChangeSelection` → `noteSelSpan` | span 签名记行（113 引入）+ xsel 对账 + 斜杠刷新 | 有（EDIT sel） |
| 9 | **选区拖动相** | **无** | **触点跟随、位置推进、滚动让行——无任何代码** | **无（本线补观测）** |

行 #9 即 §一的定性落点：全链九个决策点中八个有主有账，唯独用户手势的后半段（拖动相）从来无主。

## 三、116 装机实证（Diag 时序对账）

桥与设备：0.9.116（build 143）真机，boot 会话 `01973215-7B15-4621-8FE5-57CEE177565B`。

**桥景 `editor_selection_crossline` 实跑**（runId `e17ee0f4-30b0`，2026-12-04 21:51）：步 1–8 全过——仲裁不变量（可选性恒开、否决裁决与编辑态逐值同值）、落焦后放行、程序化跨行选区 `{0,66}` 0.8s 保持且 span=2、迁焦后否决恢复、拾起负对照（pickup 武装 + cancel 清零）全绿；步 9 关编辑器 `nav_timeout` 失败（执行窗内 App 被切后台，环境因，非断言红）。grades 维持 `gate/selectionState = proven`、`gestureArbitration/touchFeel = unknown`——状态面全绿与真手指面未证，两件事在本景内始终分开。

**用户真实尝试 Diag 对位**（21:47–21:48，两次完整尝试）：

- 尝试 A（块 `b-614a1aae`）：21:47:44.319 `EDIT focus begin` → 46.065 `DRAG press disarmed`（编辑中、引擎正确退让）→ 46.329 `EDIT sel loc=0 len=2 lines=1-1`（起选成立）→ 48.216 `loc=0 len=45 lines=1-3`（跨度终值达成，但中间约 1.9s **零中间签名**——`noteSelSpan` 对每个签名变化必记行，故「更新只以单次跳变到达」为日志事实而非推测）→ 56.546 len=46 → 21:48:00 `clear`；
- 尝试 B（块 `b-5609e72e`）：28.267 起选于第 5 行（`loc=95 len=3 lines=5-5`）→ 30.503 `loc=0 len=98 lines=1-5`（同为单次跳变）→ 31.279–32.758 `SCROLL y` 连行（v≈609→646，页面滚动约 600pt）而选区在 33.199 仍 `loc=1 len=97 lines=1-5`（冻结）；
- 另有三例编辑中长按后无任何 sel 行的非事件（21:41:11 `b-ea3b76d8`、21:41:38 `b-61d68ebe`、21:48:25 `b-1ee94e2c`）：在落码前 Diag 下不可判读（短点重定位光标与长按未起选两种解释都成立）——正是决策点 #1/#9 无记行的直接后果，本线补齐后装机可判（§八）。

证据分级：分工层与状态层在真机无病 = **proven**（桥景 + Diag 双证）；拖动相无所有者 = **proven**（§一代码/历史普查）；「单次跳变与滚动接管源于无让行」= **inferred**（与全部日志形态一致、无反例；其最终坐实靠本线新记行在 117 装机的对位，§八给出分流判读表，不冒充已证）。

## 四、根治（拖动相首次实现）

对象文件：`MomentEditorTextView.swift`（主体）、`MomentEditorText.swift`（安装调用）、`MomentEditorTextCoordinator.swift`（失焦释放面）、`MomentDiagCoverage.swift`（登记）、`MomentBridgeScenariosWriteSelect.swift`（桥景扩断言）。

1. **观测（拖动相第一次有账）**：`EditorTextView.installSelectionDragObservation()` 对本视图自有识别器族（`UILongPressGestureRecognizer` + `UIPanGestureRecognizer`，排除本视图自身滚动 pan）以 `addTarget` 挂状态观测——只观测、不改任何识别器的仲裁参数；`makeUIView` 建场与 `didMoveToWindow` 入窗两面幂等重扫（迟装识别器补齐）。识别器清单（类名全集）首装记 `EDIT sel recog` 一行（每会话一次）：平台构成入账，iOS 版本漂移时判读有据。状态变迁记 `EDIT sel drag <块> kind=lp|pan state=began|ended|cancelled|failed loc= len=`（仅 began 与终态，防刷屏）。
2. **让行（本线的实现本体）**：任一被观测识别器在「本视图为第一响应者」时进入 `began`，即按 `DragPressEngine` 拾起已证的同式锁住祖先滚动视图（`isScrollEnabled=false`，pan 随之取消、拖动相不再被滚动接管），记 `EDIT sel lock <块> on`；识别器终态恢复并记 `off`。释放三面兜底恒幂等：识别器终态 / 失焦（Coordinator `textViewDidEndEditing` 调 `releaseSelScrollLock()`）/ 离窗（`didMoveToWindow` window==nil）。锁只存在于选区手势存续期：无识别器 began 的点按与普通滚动永不入锁，滚动口径零变更。
3. **否决裁决记行（红线第 9 条缺口同批补齐）**：`gestureRecognizerShouldBegin` 的长按裁决同点记 `EDIT sel veto <块> editing=<0|1> allow=<0|1>`——两值由同一次规则单点求值派生、与返回值恒同值；裁决形态与 TF239-2 既有锁面逐字同（记行不改裁决，首跑静态红即因字面折行、已按单行字面收口，未动旧锁）。

**行为等价账**：分工规则（非编辑长按归拾起、编辑长按归选区）、点按落焦、拾起/菜单、滚动手感在无选区手势时逐项不变；新机制只在「编辑中且选区手势已 began」这一此前无主的时间窗内让滚动退让——这正是原生容器内部的既有语义（选区拖动期不滚动），属补实现而非改口径。跨块触摸拖选仍非产品口径（F-09 定案不变），本线只管块内跨行。

## 五、数据四维交代

- **实时性**：锁滚在识别器 `began` 的同一分发拍内同步生效（target-action 与识别器状态变迁同拍），无轮询、无延迟窗口；选区更新自此不被滚动抢占，呈现即手势当前真值。
- **准确性**：锁状态单点持有于发起视图（`selLockHeld` + 弱引滚动视图），恢复只作用于亲手锁住的那一枚；否决记行两值与裁决返回值同源同拍，无第二真值。
- **完整性**：不触任何文档/选区数据（`selectedRange` 只读入记行）；xsel 守卫链、拾起链、撤销链零改动；观测 target 随视图与识别器同生命周期（识别器为视图所持、观测者为视图本身），无悬挂引用。
- **可靠性**：释放三面兜底 + 恒幂等，视图拆除/失焦/手势取消任一路径都不留悬空锁；识别器在平台上不可观测这一前提若为假，桥景新步 `drag_observation_armed` 先红、且 `EDIT sel recog` 清单行使之前提在装机判读时第一眼可核（失败有确定性显形，不静默无效）。

## 六、断言与验证账（R51）

- **新组 [246] SD246-1..5**（`verify_ios.d/11-g200-g217.sh`，静态段）：-1 否决记行字面量 + 单次求值形态；-2 观测装配（安装函数/target 挂载/清单记行/双调用面计数）；-3 锁滚纪律（drag/lock 记行字面量、锁写点、释放单点含 Coordinator 面）；-4 **负对照普查**：全 app `isScrollEnabled = false` 写点文件集恒为既有五面（文本视图自身 / MD 承载 / SVG 网页 / 拾起引擎 / 本线），新写面回潮即红；-5 DiagCoverage 四锚登记 + 桥景三断言名在位。SEL238/TF239 旧锁零改动（否决形态逐字守恒后全绿）。
- **桥景扩断言**（`editor_selection_crossline`）：焦点步增 `veto_diag_allows_editing`、迁焦步增 `veto_diag_vetoes_blur`（否决记行双态在环的桥侧证据）、新增步 `selection drag observation armed`（`drag_observation_armed` + `recog_inventory_logged`）——真实拖动相终判仍归装机 Diag（grades 不冒充，维持 unknown 声明至 117 装机判读后由主线改判）。
- **验证账**：`verify_ios_static.sh` **STATIC ALL PASS**（含 [246]）；改动 5 个 Swift 文件以 build-app2.sh 原参数逐个 primary 真编译（本机工具链 6.4.2，`swift-frontend -c -primary-file` 五遍）**EXIT 0 ×5、error 计数 0**；`verify_ios_merge_gate.sh` **MERGE GATE PASS**（戳见提交笔）。全量冒烟归合流批（验证合并跑口径），本线不自跑。

## 七、登记册逐项打勾（REGISTRY_CHECKLIST）

iOS 侧：#1 verify 新组——已取 [246] 入静态段（原 [245]，合流改判）；**撞号处置（合流已办）**：hashtag 线（`fix/hashtag-list-surface-20261204`）在其分支用 [245] HT245，两线同基点 e0161370 并行取号；0.9.117 合流时主线按 BGS244 先例将本组改判 [246] SD246（判据逐字不变、血统在此），HT245 保号。#2 I5 CJK 门——新增记行字面量均为 ASCII 键值串、代码注释不入字面量面，静态 [9] 已绿。#3/#4 图面与无障碍——无新图面、无新 Button/手势面（本线是既有手势的让行实现，非新交互），不适用。#5 DiagCoverage——editor 条目 anchors 增 `EDIT sel veto/drag/lock/recog` 四锚、decision 增 `EDIT sel veto`，mcp 既有 `scenario:editor_selection_crossline` 覆盖，[181]/[211] 静态已绿。#6 语言包——无新 UI 文案。#7 构建接线——无新文件，构建遍与计数不变。#8 种子/指南——不适用。#9 手势页——无新手势条目（既有「长按选字」行为的首次实现，不新增手势）。#10 桥面——场景原地扩步，无新场景 id/工具/注册面，清单基线不变。Web 侧四册均不适用。

## 八、装机判读法（117 装机确认清单，确认而非发现）

前置：桥跑 `editor_selection_crossline` 全步绿（含新步 `drag_observation_armed`——若此步红，先看 `EDIT sel recog` 清单行内容回主线，锁滚前提不成立、本线重开）。

用户手势（与 113 C2 项 ① 同形）：打开一篇含多行长段的备忘 → 点入长段进入编辑 → 长按起选 → 缓慢向下拖过至少两行。期望 Diag 时序（设置→高级→诊断导出，按块 id 对位）：

1. `EDIT sel veto <块> editing=1 allow=1`（长按裁决放行）；
2. `EDIT sel drag <块> kind=lp state=began` + `EDIT sel lock <块> on`（拖动相有主、让行生效）；
3. 拖动期间 `EDIT sel … loc=/len=/lines=` **出现中间签名**（len 逐步增长、lines 跨度逐步变宽）且该时段**无** `SCROLL y` 行；
4. 抬手：`EDIT sel drag … state=ended` + `EDIT sel lock <块> off`，选区终值跨 ≥2 行。

手柄拖变体：起选后抬手，再拖动选区末端手柄向下跨行——期望 `kind=pan state=began` + lock on + span 逐步增长。

分流判读（任一不符携行回主线，不盲改）：veto 呈 `allow=0` 而块在编辑 → 裁决误否（回本线查 `navBlockId`/谓词）；无 drag began 行 → 识别器未被观测或未启动（对 `EDIT sel recog` 清单判读）；lock on 在位而 span 仍单次跳变 → 让行已立而更新仍不连续，定性转平台文本交互内部，携清单行另行请裁；drag 行呈 `state=cancelled` 且同期有 DRAG/SCROLL 行 → 抢占方按行直读。

## 九、未竟与边界

- 本线桥景实跑（§三）为落码前 116 在装包的复证；落码后桥景（含新步）实跑归 117 装机 E2E 固定包，本线不冒充已跑。
- §三所述 runId `e17ee0f4-30b0` 的步 9 关编辑器超时后，夹具篇编辑器可能仍在设备前台（夹具库哈希 pre/post 一致、数据无损）；用户在 App 内正常返回即无痕。
- 跨块触摸拖选、双栏形态下的选区拖动（同一机制同面覆盖，判读法同 §八）不在本线另行立项；双栏装机时按 §八时序顺手对位即可。
