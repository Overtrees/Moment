# 编辑页正文选区不能跨行——定因与根治（fix_editor_crossline_selection，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/refactor_editor_native_text_run_20261205.md 取代

分支 `fix/editor-crossline-selection-20261204`（自 release/0.9.113 尖 9dcf2fc1 拉），归 0.9.114 队列。断言组 **[236] SEL236**（0.9.114 合流改判 **[238] SEL238**，见 merge_09114_20261204.md §三）；桥景 **editor_selection_crossline**；Diag 新增记行族 **EDIT sel**。

## 一、实报

用户 2026-12-04 15:00 于 0.9.113 真机实报：备忘编辑页正文区选择文本时，选区越不过行界（不能跨行选择）。本线按 15:09 收紧令执行：定因未 proven 的面不落码；报告单列与故障环境匹配的证据与装机确认清单（见 §五、§六）。

## 二、定因（证据分级）

### 2.1 机制 R：非编辑文本块的长按有双所有者 —— proven（构造级）

正文承载 = 逐块 `UITextView`（`EditorTextView`/`BlockTextView`，MomentEditorText.swift）：`isScrollEnabled=false`、TextKit 2、`textDragInteraction` 已关、从未显式设置 `isSelectable`/`isEditable`（恒默认 true）。块拖拽拾起 = `DragPressEngine`（MomentDrag.swift）：挂在编辑页滚动视图上的单枚 `UILongPressGestureRecognizer`（480ms、`allowableMovement=10`、`cancelsTouchesInView=false`），且在 `gestureRecognizer(_:shouldRecognizeSimultaneouslyWith:)` 中**对全部识别器并行放开**。`shouldReceive` 的分工只有一条：触点落在「正在编辑的文本块」内时 disarmed（归还文本交互），其余一律武装。

于是对**非编辑文本块**长按时，两个长按计时器同启并行：引擎的 480ms 与 UITextView 文本交互自带的选区长按。任一时序下选区必败：

- 引擎先手：拾起成立 → 行侧 `dragPickup` 置 `draggingId`、弹块菜单、调 `convergeSelectionOnPickup`（清 `selectedTextRange` + 辞第一响应者，MomentEditorModelNav.swift）——选区被主动清零。
- 选区先手/后手：选区在**已被拾起的块**内起步，随后的拖动被块跟随（pickup 跟随手指）吃掉。单栏形态下拾起只跟 Y（`rowDragOffsetX` 仅 independent 双栏非 0）：手指横移仍相对文本推进（行内可扩），纵移被块跟随冻结（越不过行界）——与实报「选区不能跨行」逐字吻合（用户设备为单栏形态）。

证据形态：构造级代码事实链（识别器配置、并行放开、shouldReceive 谓词、converge 清选、单栏跟随几何五点均逐行在位，见 §五 E1）。设备级坐实（复现时段 Diag 的 DRAG 链形态）本轮未取得——桥在本线执行窗内全程 app_offline（见 §五 E5），已按判读表留给 114 装机确认（§六 C2）。

### 2.2 编辑块内路径 —— code-clean（负对照）

用户若是在**已点入编辑的块内**长按选择：全量通读显示该路径无任何自有钳制——Coordinator 无选区钳制/截断代码（`textViewDidChangeSelection` 仅做 F-09 xsel 失效对账与本次新增的 span 记行）、无逐行/逐段独立承载（整块单个 UITextView、单个 NSTextLayoutManager）、无自定义布局量测干预选区、Marks 节律属性与选区无关。原候选「滚动 pan / 交互式键盘收起在选区拖动期偷走手势」（机制 S）仅为推测、**未 proven，按收紧令不落码**；若 114 装机确认显示失败形态落在编辑路径，按 §六判读表另行取证定因，不在本线预设修法。

### 2.3 范围口径核对

跨块触摸拖选不是产品既有口径：F-09 跨块选区（一期/二期，MomentXSel）是模型级虚拟选区（全选/外接键盘 Shift 扩展面），其报告明确触摸跨块拖选不在该批范围。本线只根治**同一文本块内跨行**，不扩围跨段/跨块，与 F-09 不冲突、xsel 守卫链零改动。

## 三、修法（根治：选区门按编辑态确定性分工）

竞态的根源是「非编辑块的文本交互根本不该启动，却靠手势仲裁与拾起抢时序」。修法把仲裁从时序竞争改为状态确定：

- **MomentEditorText.swift**：`BlockTextView.isSelectable` 随编辑态同步——谓词 `editor.editingBlockId == block.id` 与行侧拾起分工谓词 `dragAllowed`（MomentEditorBlockRowDrag.swift）的编辑项**逐字同源、两面同值**。`makeUIView` 给初值；`updateUIView` 每轮在导航钩保鲜块之后同步（不等才写、翻转记 `EDIT sel gate <id> on/off`）。非编辑块：文本交互不启动（长按不建选区、不弹文本菜单），长按恒归拾起引擎——双所有者消失。编辑块：`isSelectable=true` 且引擎对其 disarmed，选区为纯系统面、零自有竞争者。
- **行为等价账**：非编辑块此前点按落焦走显式聚焦链（first-responder 认领），不依赖文本交互的点按选字；`isSelectable=false` 不影响程序化聚焦与落焦认领（场景以 focusBlock 实跑断言守，§四）。非编辑段落**直接长按 = 拾起 + 块菜单**是 0.9.49 以来与 Web 一致的既定分工，本线不改判；「选择须先点入编辑」与该分工自洽（**口径旗标**：若期望未编辑段落长按直接选文本，属产品口径裁定题，不在本线授权内）。
- **MomentEditorTextCoordinator.swift**：选区 Diag 记行（红线第 9 条补齐——此前原生选区全程零记行、无从判读）：`textViewDidChangeSelection` 在 xsel 守卫之前（marked 守卫之后）记 span——非空选区仅在 (loc,len,行跨度） 签名变化时记 `EDIT sel <id> loc= len= lines=a-b`，收拢记一次 `clear`，零长光标不记（防刷屏）；行号由 TextKit 2 片段枚举求 1 基视觉行。注内含三方判读表（跨度恒 1+DRAG pickup ⇒ 门失效回本线；恒 1+无 DRAG+滚动推进 ⇒ 滚动面另线定因；两面皆无 ⇒ 文本交互内部/平台面携行请裁）。
- **MomentDiagCoverage.swift**：editor 模块条目登记 `EDIT sel` 锚、`EDIT sel gate` 决策点与 `scenario:editor_selection_crossline` 桥检测路径；bridge 模块 files 清单认领新场景文件（清单 #5 恰一认领）。

## 四、断言与场景锁

- **[236] SEL236-1..5（静态段）**：-1 门谓词恰两处 + 同步段翻转判定与 gate 记行在位；-2 负对照：`isSelectable = true` 字面全 app 零残留、赋值点仅 MomentEditorText.swift 与 MomentMdViews.swift（正则排除 `==` 比较，首跑曾因 `==` 误报一行、判据已收紧并留痕于组头）；-3 负对照：`dragAllowed` 谓词原文与引擎 480ms 常量在位（分工不回归）；-4 Coordinator span 记行与覆盖登记在位；-5 场景描述符/分发/步体关键断言串/夹具支在位。
- **桥景 editor_selection_crossline（write 域）**：新增长文夹具（48 字句 ×4 连写、无字面换行、折行由宽度决定 + 短段）。步表实跑断言：门不变量（在册文本视图 `isSelectable == (editingBlockId == 本块）`，与初始态无关）→ 落焦后门开 + gate on 记行 → 跨行选区（首行首 → 第三行尾程序化设置）0.8s 后保持逐值不变 + Diag span 最大跨度 ≥2 → 迁焦短段后长段门回关 + gate off 记行 → 拾起负对照（行面 pickup 武装 `draggingId` 成立、cancel 后清零；点按落焦不回归由落焦步本身守）。grades 如实声明：gate/selectionState = proven（状态面可证），gestureArbitration/touchFeel = **unknown**（桥无真实手指，仲裁与手感不冒充已证，靠门构造 + §六真机判读收口）。
- **注册面全量对账**：B27-2 景数 22→23、B27-10 注册↔分发恒等、B27-11 景体普查、BSCENALL 合读面、DC181 清单、DT46-6 构建接线集合、构建基数 176→177 全册改判（计数锁 46 处 + 遍数文 5 处）、新文件 176 遍次级输入 + 1 遍 primary（build-app2.d/04）+ 链接清单（10-tail）。

## 五、与故障环境匹配的证据（已取得，逐项）

- **E1 构造级代码证据链（proven）**：§2.1 五点均逐行通读在位——DragPressEngine 并行放开（MomentDrag.swift `shouldRecognizeSimultaneouslyWith` 恒 true）、shouldReceive 编辑谓词、convergeSelectionOnPickup 清选+辞焦（MomentEditorModelNav.swift）、单栏拾起只跟 Y（MomentEditorBlockRowDrag.swift rowDragOffsetX 口径）、BlockTextView 此前从未设 isSelectable（全 app 赋值点普查仅 MdViews 只读面）。机制对实报形态（行内可扩、越行冻结）的解释逐字吻合。
- **E2 静态段全绿**：本机 `verify_ios_static.sh` 全量 **1029 ✓ / 0 红 / exit 0**（含 [236] 与全部注册对账组）。注：首轮静态输出文件曾与他线并发写同名 /tmp 文件串扰出 hashtag 线三红，经唯一文件名重跑证伪、与本线无关（判读法留痕：红项文件不在本工作区即先疑串扰）。
- **E3 改动文件真类型检全过**：以 build-app2.sh 原参数（swift-frontend、构建同款 COMMON 旗标）对全部 7 个改动/新增 Swift 文件逐个 primary 真编译，**零 error**（MomentEditorText / MomentEditorTextCoordinator / MomentDiagCoverage / MomentBridgeUITestFixture / MomentBridgeScenarios / MomentBridgeScenariosCleanup / MomentBridgeScenariosWriteSelect）。类型检首跑即抓到新场景文件一处真语法错误（字符串插值被断行拆开），已修并复检通过——该错误静态段不可见，证真编译不可省。
- **E4 编辑路径负对照（code-clean）**：§2.2 全量通读结论，无钳制代码在位；[236]-2/-3 以断言锁住该负对照面不被后续改动悄悄破坏。
- **E5 未取得项（如实）**：桥设备级证据未取得——本线执行窗内多次调用 bridge_status 均 app_offline（有界重试三轮、累计约 8 分钟后按等待纪律停追）。故机制 R 的定级为「构造级 proven、设备级待装机确认」，不冒充真机已证；确认方法已固化为 §六清单。

## 六、0.9.114 装机确认清单（确认而非发现）

- **C1 桥景实跑**：app 前台在线后跑场景 `editor_selection_crossline`，期望全步 ok（断言 gate_matches_editing / focus_opens_gate / selection_survives_settle / selection_span_lines（maxSpan ≥2）/ gate_closes_on_migration / pickup_still_arms 全 pass）。任一红即按断言名定位，不需用户复现。
- **C2 用户真手指复验（核心确认点）**：① 在一篇含多行长段的备忘里，**先点入该段进入编辑**，长按起选并向下拖过至少一行——期望选区连续跨行扩展；② 对照 Diag（设置→高级→诊断导出）：该时段应见 `EDIT sel gate <块> on`（落焦时）与 `EDIT sel … lines=a-b`（b−a ≥1），选区操作时段**不应**出现针对该块的 DRAG pickup / converge 行。③ 若仍不能跨行，按 Coordinator 注内三方判读表分流（门失效 / 滚动面 / 平台面），携 Diag 行回主线，不再盲改。
- **C3 分工不回归抽查**：未编辑的段落长按——期望拾起 + 块菜单（既定分工，非缺陷）；编辑中段落长按——期望起选区不拾起。
- **C4 点按落焦抽查**：点任意未编辑段落——期望正常落焦进入编辑、键盘起、门开（Diag gate on 行）。

## 七、数据四维交代

- **实时性**：门状态由 SwiftUI 更新轮（updateUIView）逐轮同步编辑态，无 TTL/重进依赖；Diag 记行在选区变化回调内即时落。
- **准确性**：门谓词与拾起分工谓词同源同值（SEL236-1/-3 双向锁），不存在「门说可拾起、引擎说在编辑」的双值面；span 行跨度由 TextKit 片段枚举实测，非估算。
- **完整性**：本线不读写笔记数据；xsel/F-09 链、拾起链、落焦链零改动（负对照锁在位）；退役面无新增（旧仲裁路径不是删除而是构造上不再成立——非编辑块文本交互不启动，引擎代码本体不动）。
- **可靠性**：门同步为幂等赋值（不等才写）；记行带签名去重防刷屏；场景步表全部有界 poll（2.5s/3s 上限），失败如实报红不假绿。

## 八、未竟面

- 机制 S（编辑路径下滚动/手势面假设）未 proven、未落码——若 C2 判读指向该面，另线取证后定因，不在本线预支。
- 手指级仲裁与拖动手感（grades unknown 两项）只能由 C1+C2 在真机收口，桥程序化选区不替代。
- 全量 verify 与组版冒烟按合流口径归 0.9.114 合流批（tree 串行令牌），本线只交静态段 + 定向类型检账（见 §五 E2/E3）。
