# 编辑页正文点击无反应根治（fix_editor_body_tap_focus，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

用户 2026-12-04 18:25 于 0.9.114 真机实报：编辑页点正文区无反应——光标不出现、键盘不弹。本线自 release/0.9.114 尖（52544662）拉分支 fix/editor-body-tap-focus-20261204 独立排查根治。

## 一、定因（结论先行）

**病灶 = SEL238 选区门谓词的自指涉死锁。** 0.9.114 由 SEL238 引入：BlockTextView 的 `isSelectable` 只随「本块正在编辑」（`editingBlockId == block.id`）开关。而 `editingBlockId` 只能由 `textViewDidBeginEditing` 置位，编辑会话又只能在文本交互就绪（门开）时启动——于是每条落焦投递到达目标的瞬间，目标的门恒关：

- **直接点按**：非编辑块出生即关门，UITextView 自身的点按落焦随文本交互一并停摆，点按根本不转化为任何请求（无 Diag 行，与实报「点了没反应」逐字吻合）。
- **画布热区点按 / 结构操作 / 桥 focus 的 claim 投递**：`becomeFirstResponder()` 返回 true（响应者位翻转），但编辑会话不启动——`didBeginEditing` 不达、键盘不升、光标不出。SEL238 落码时在门同步段留下的注释「认领同轮投递的光标/选区已在开门态下达」是误判：认领轮里 `editingBlockId` 尚未置位（它只能由投递成功后的 didBegin 置位），门在投递瞬间恒关。
- **新建篇初始认领**：同一谓词、同一死锁（claim ok=1 后键盘不升）。

反证面：MD 块走 beginMdEdit「先置 editingBlockId、后建场」路径，门初值即开——是 114 里唯一不受影响的正文进入路径，与谓词定因互证。HT236 经逐段对读排除：其改动面（布局委托安装、胶囊涂装、非第一响应者块的 storage 刷新）不触碰聚焦/响应者链；DG235 与聚焦无关。

### 证据分级

| # | 断言 | 级别 | 证据 |
|---|------|------|------|
| 1 | 114 正文全路落焦失效（点按/画布 claim/初始认领/桥 focus 四路同型） | proven | 桥侧真机复现：editor_focus_block 返回成功、Diag 落 `EDIT focus claim b-af5f85c2 ok=1 try=1`，其后 editor_get_state 高频采样 6 次（10s）editingBlockId/focusBlockId 恒 None；`EDIT sel gate` 全天零行、`EDIT kb visible=1` 从不跟随正文 claim；用户会话 Diag 时间线同型（新篇 CREATE claim ok=1 后 canvas claim 连发 11 行而零 begin） |
| 2 | 标题路径与键盘/响应者机制本身完好 | proven | 同会话 `EDIT title focus via=capsule` → kb visible=1 两轮在位 |
| 3 | 死锁在代码层成立（谓词只认编辑态、门同步先于认领消费、editingBlockId 唯一置位点在 didBegin） | proven | MomentEditorText.swift / MomentEditorTextCoordinator.swift 全链通读 + 113↔114 逐段对读（SEL238 为该文件聚焦面唯一功能改动） |
| 4 | UIKit 内部机理（isSelectable=false 时文本交互停摆、becomeFirstResponder 仅翻响应者位而不启编辑会话） | inferred | 与 1/3 的全部可观测形态逐项吻合（ok=1 而 begin/kb/caret 三缺席）；平台内部步无头文件级直证，装机判读以 begin 行有无为终判（见第七节） |
| 5 | HT236/DG235 与本故障无关 | proven（排除） | 两线 diff 全量对读：无 isSelectable/inputView/canBecomeFirstResponder/响应者链改动 |

## 二、反模式族对读：「置焦时目标未就绪」

本案是该家族（0.9.53 标题胶囊、0.9.56 搜索胶囊）第三例，三例同构：**落焦请求发出的瞬间，目标不处于可受焦状态，请求被吞、点按净效果为零**。

| | 0.9.53 标题胶囊 | 0.9.56 搜索胶囊 | 本案 0.9.114 正文块 |
|---|---|---|---|
| 未就绪的载体 | 字段不在视图层级（截断态缺席） | 字段只存在于「已聚焦」分支（自指涉） | 文本交互被选区门关停（自指涉：门以落焦的产物 editingBlockId 为开门条件） |
| 请求形态 | 同事务置焦+插入字段 | 唯一置焦请求在目标缺席的同一事务发出 | 点按被门吞（无请求）；claim 投递到关门目标（假成功 ok=1） |
| 根治形态 | 字段恒常驻 ZStack | 两层字段常驻 + activateSearch() 单点激活 | 谓词含聚焦意图（selGateWanted 单点）+ 点按入口改道意图面（claim 时目标必已就绪成为构造性质） |

## 三、为何既有机制锁没拦住

- **[24]（标题）/ F30-10/11/12（搜索）的作用域**：锁的是 SwiftUI 字段面——目标在层级内常驻（视图驻留即就绪变量）。正文块的就绪变量不是层级驻留，而是 UIKit 文本交互门（isSelectable），不在这两组锁的断言面内。0.9.56 收口时做过同型全仓排查，结论「仅此一处」——其排查面是 SwiftUI FocusState 字段族，未及 UIKit representable 的程序化 claim 投递面。本案补上这一面（第六节普查 + TF239 类级锁）。
- **SEL238 自己的锁反而锁住了病灶形态**：SEL238-1 断言谓词字面 `editingBlockId == block.id` 在两处出现——把自指涉谓词当正确性证据锁入，与 0.9.56 时 F30-1 把病灶结构锁成正确形态同型。本线已改判：SEL238-1 改锁单点谓词 selGateWanted 的三项构成 + make/update 共用同点 + 旧裸谓词零残留（负对照：摘除意图项即红，实测）。
- **SEL238 桥景的盲区**：editor_selection_crossline 场景以模型级 focusBlock 驱动并轮询终态（editing+firstResponder+selectable），其在 SEL 分支构建上的通过记录未能区分「投递机制活着」与「终态被场景驱动到达」；且场景门不变量断言的是谓词本身（gate == editing），与病灶同源、互为印证。本线已把场景不变量改读 selGateWanted 单点（TF239-6），场景与产品谓词再无分叉面。

## 四、根治落码（分支 fix/editor-body-tap-focus-20261204）

1. **门谓词单点 `BlockTextView.selGateWanted`**（MomentEditorText.swift）：门开 ⇔ 正在编辑 ∨ 聚焦意图指向本块（focusBlockId）∨ 本块是新建篇初始认领目标（wantsInitialFocus ∧ focusGateOpen ∧ 首个文本块）。makeUIView 初值与 updateUIView 同步共用同点；同步动作收敛为 `applySelGate` 单点（翻转+gate 记行）。非编辑且无意图的块门恒关——SEL238 的长按分工（非编辑块选区长按不启动、拾起独占）逐值不变，跨行选区根治不回退。
2. **点按入口恢复**（MomentEditorTextView.swift，见第 5 点拆分）：EditorTextView 挂旁观式 UITapGestureRecognizer（cancelsTouchesInView=false，编辑中系统点按/双击选词不受扰）。非编辑块点按 → 写落点（closestPosition 取点位、UTF-16→字符口径换算单点）+ 置 focusBlockId 意图 → 既有认领单点投递；守卫三重：已在编辑/意图在途/卡菜单在席不重投，按下时长 >0.35s（长按拾起同位松手）不误报，拖动由识别器移动容差自败。
3. **跨块导航收口**（MomentEditorModelNav.swift navFocus）：全仓普查发现的最后一处直投——改同构：意图先行 + applySelGate 同步开门 + 投递，成功后经 FR191 撤销单点 revokePendingFocusRequest 清意图（清账点恒收敛），未成则意图留账由认领单点兜底。
4. **Diag 判读面补齐**（红线第 9 条）：新增 `EDIT tap focus <id> at=<off>`（点按决策行）、`EDIT focus begin <id>`（didBegin 见证行——claim ok=1 而无 begin 即落焦被吞，断点直读）；`EDIT focus claim` 行尾加 `gate=<0|1>`（投递瞬间门真值）。三行已登记 MomentDiagCoverage（anchor+decision 双登记，DD211/DC181 普查在位）。
5. **体量治理连带**：MomentEditorText.swift 因本线增码触 [216] 千行锁——EditorTextView 类独立为 MomentEditorTextView.swift（纯搬移、类体逐字节对账一致）；ETEXTALL 合读面拼接序改为新文件在先（旧单文件声明序）；构建登记全遍补齐（每遍输入集 + 独立 primary 遍 editortextview.o + 主链接行）；UR121-5 段尾锚随拆分改指（沿革注记在锁内）；构建遍数基线 184→185 全量升基（46 处断言行 + SR-5 sum 形态，各锁沿革口径一致：新增一遍 primary）。

## 五、Diag 判读法（装机后）

- 点正文块：应见 `EDIT tap focus <id> at=<n>` → `EDIT sel gate <id> on` → `EDIT focus claim <id> ok=1 try=1 gate=1` → `EDIT focus begin <id>` → `EDIT kb visible=1` 五段连贯。
- 任一 claim 行 `gate=0` 或 ok=1 后无 begin 行 = 落焦被吞复发，携行回主线。
- 长按非编辑块拾起：不应出现 tap focus 行（时长守卫），DRAG pickup 行照常。
- 跨行选择（SEL238 复验）：编辑块内 `EDIT sel` span 行跨度 >1、gate 随编辑迁移翻转照常。

## 六、全仓落焦入口普查（类级机制收口）

| 入口 | 载体 | 就绪构造 | 判读 |
|---|---|---|---|
| 标题胶囊 | TitleTextField | 字段恒常驻（[24]）+ updateUIView 按绑定投递 | 正常（114 真机 proven） |
| 首页搜索 | SwiftUI TextField/@FocusState | 两层常驻 + activateSearch()（F30） | 正常（已根治在册） |
| 正文点按 | EditorTextView | 本线新增旁观识别器→意图→认领单点 | 本线根治 |
| 正文画布热区 | focusBlockId→consumeFocusRequest | 门同步先于消费 + 谓词含意图 | 本线根治 |
| 新建篇初始认领 | claimInitialFocus | 谓词第三项 + 入窗钩 | 本线根治 |
| 结构操作/桥 focus | focusBlockId→consumeFocusRequest | 同画布行 | 本线根治 |
| 跨块方向键导航 | navFocus | 本线改意图+同步开门+撤销单点清账 | 本线收口（114 期同病形态、硬件键盘面无实报，装机判读含此项抽验） |
| MD 块进编辑 | beginMdEdit | 先置 editingBlockId 后建场、门初值即开 | 构造安全（反证面） |
| 链接编辑字段 | SwiftUI TextField | 面板 onAppear 置焦（字段已驻留） | 正常 |
| 音乐卡 URL 字段 | SwiftUI TextField | onChange 后置置焦（pill 出现后一拍） | 正常 |
| 天气 key/桥配对等表单 | SwiftUI TextField | 系统点按直焦、无程序化 claim | 正常 |

类级机制断言 = TF239-1..7 + 改判后的 SEL238-1：谓词三项构成、投递单点（点按 handler 内禁直调 becomeFirstResponder）、就绪三序（navFocus 意图→开门→投递）、场景谓词单源。负对照两件实测：摘谓词意图项 → SEL238-1 红；识别器改 cancelsTouchesInView=true → TF239-1 红；基线双绿。

## 七、验证账

- **桥侧复现（修复前，114 真机包）**：见第一节证据 #1，四路同型、决定性复现（非「偶发」）。
- **静态门禁**：verify_ios_static.sh 全量 ALL PASS（1049+ 断言，含改判 SEL238、新 TF239-1..7、SZ216 体量锁、DD211/DC181 覆盖普查、184→185 升基的全部构建接线锁）。
- **真类型检（iOS 线收官规矩）**：改动 6 个 Swift 文件逐个以 build-app2.sh 原参数 primary 真编译（本机工具链兜底面）：MomentEditorText / MomentEditorTextView / MomentEditorTextCoordinator / MomentEditorModelNav / MomentDiagCoverage / MomentBridgeScenariosWriteSelect 全 exit 0。过程中真抓两处：UTF16 前缀换算类型误用、selGateWanted 第三项误引不存在的 firstTextBlockId()（真口径为 blocks.first(where: isText)）——均已按真口径修正。
- **数据四维**：本线不涉数据读写/缓存/派生/调度。聚焦状态为瞬时 UI 态：实时性（意图 @Published 事件驱动同轮收敛）、准确性（门真值以投递瞬间 gate= 记行对账）、完整性（意图清账收敛 claim 消费与 FR191 撤销单点两处、无第三清账点——FR191-1 锁在位）、可靠性（投递失败有界重试+意图留账兜底、断点全程 Diag 可读）。
- **未竟面**：装机终判归合流批（全量验证合批跑一次口径）——合流构建装机后按第五节判读法逐项确认，并复跑桥景 editor_selection_crossline（须编辑器未在席时启动）与 hashtag_pill_roundtrip 不回归抽验；跨块导航抽验需硬件键盘或桥 presses 通道。

## 八、设备侧遗留状态（交接）

排查期间经桥 editor_open 将 demo_home 留在编辑器在席（未改内容、dirty=false），桥无 close 工具，释座需在 App 内返回一次；Diag 中留有本线复现记行（b-af5f85c2 claim 行等），仅日志无数据改动。场景 editor_selection_crossline 曾试跑一次、因在席占用在第 3 步 memo_busy 止步，其夹具篇已自清（库哈希前后一致、无残留）。
