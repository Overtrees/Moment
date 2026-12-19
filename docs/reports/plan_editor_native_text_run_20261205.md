# 编辑器文本层原生化重构线 — 通读账 + 分型普查 + 设计稿（第一段）

> 状态：证据层记录——第一段设计经主线审过、第二段已按本稿 §六修订账落码收口（落码报告 refactor_editor_native_text_run_20261205.md）；装机判读归合流组版批。（结构治理标注，2026-12-05）
> 结论状态：已被 docs/reports/refactor_editor_native_text_run_20261205.md 取代

- 立项：用户 2026-12-05 裁定。判据 = iOS 备忘录式纯原生光标选择（跨行、跨空行、复制，一套原生文本面）。
- 基点：release/0.9.118 尖 835266c7；分支 refactor/editor-native-text-run-20261205。
- 本报告为第一段交付（通读账 + 普查 + 设计），落码分阶段见 §五；每阶段静态绿 + 一报。

## 〇、定性复述（与派单共识一致）

现行一块一 UITextView（BlockTextView/EditorTextView 逐块一件），原生选区被平台钳在块内。117 的 xsel 虚拟选区 + 118 的 MomentEditorSelDrag 触摸交接是在逐块架构上叠的模拟层：选区本体不在任何原生文本面内，手柄/放大镜/系统复制菜单皆无从附着，真机无一次通过记录（118 桥景 xdrag 步更卡在场景时序缺陷 memo_busy 未及执行）。架构即病根，本线换架构：连续文本块合一为一个原生文本视图（下称「游程面」），段落即块，原生选区/手柄/复制由系统提供；原子块与源码块断游程（用户已接受此界，与备忘录图片断文同理）。

---

## 一、通读账（现行编辑器全链）

通读范围：rust/apps/ios/app 编辑器链 30 余文件、约 2.1 万行全文（块模型/视图装配/协调器/xsel 全系/模型七文件/桥景两文件/Diag 登记）。

### 1.1 块模型与分类单点

- 块型宇宙 18 型（BlockKind.rows，MomentEditorBlockKind.swift）：paragraph、heading、todo、quote、callout、codeBlock、bulleted-list、numbered-list、image、gallery、video、musicCard、link-card、attachment、imgTextCard、imageTextRow、divider、embedCard。BlockKind 只管 trailEnd/trailAfterNext/censusKnown 三维。
- 分类单点在 BlockState（MomentLibraryTypes.swift）：node 字典 + @Published text/checked/height/nodeVersion；runs = children 拍平的行内段列（link 子节点拍平带 `_link` 键、childrenFrom 重组）；`isText` = paragraph/heading/todo/quote/callout/codeBlock；`isList` = 两列表型（子项 itemStates 为 list-item BlockState、项内可嵌 nestedList）；`isStructuralAtomic` = !isText || cardMenuTypes.contains(type)（cardMenuTypes 11 型在 EditorModel，含 codeBlock）；flushedNode 按 runs 变更回写 children、todo 回写 attrs.checked。**落盘格式 = doc 节点表，本线不动**（映射只活在视图层，见 §三.1）。
- 行内标记换算单点 Marks（MomentMarks.swift）：attributed(runs:base:) 建串、runs(from:base:) 回读、baseFont(for:) 逐型字体（heading 28/23/20 粗体、quote/callout 14、codeBlock 13 等宽、余 16）、withRhythm 段落节奏（行高倍数正文 1.75/引用 1.6/提示 1.65/标题 1.2–1.28 + heading kern −0.02em + applyHighlightTint 显示层涂底，不入 runs）。

### 1.2 逐块视图面（将被游程面取代的主体）

- EditorTextView（UITextView 子类，MomentEditorTextView.swift）：可选性恒开；长按否决点 gestureRecognizerShouldBegin 读 EditorModel.isEditingTextBlock 并记 `EDIT sel veto`；pressesBegan 转发模型 handleKey；**paste/copy/cut/selectAll 在 xsel 在位时全数改走虚拟选区面**；undoManager 覆写转发模型 undo/redo（防系统撤销双轨）；didMoveToWindow 装/卸选区拖动观测；installSelectionDragObservation 对自有长按/pan 识别器挂观测，began 锁祖先滚动、changed 转发 selDragMoved、终态 selDragEnded，记 `EDIT sel recog/drag/lock` 行——**此整面是模拟层的触摸驱动源，随 SelDrag 退役**。
- BlockTextView（UIViewRepresentable，MomentEditorText.swift）：makeUIView 逐块建 EditorTextView、注册 tvRegistry、装 HashtagPillLayout、reloadContent 建串；sizeThatFits 以 laidOutSig 签名缓存 TextKit 2 全量布局量高、只写 contentH（行盒高归 BlockRow 的 GeometryReader 单点）；reloadContent = Marks.attributed + withRhythm 整串重建 + 非 codeBlock 的 HashtagPillPaint.apply 成形（记 `EDIT hashtag form`）+ applyDoneStyle（todo 已办删除线/变灰、仅显示层）；**updateUIView 重载门 = (text≠block.text || typeChanged || epochChanged || versionChanged) && markedTextRange==nil && (!isFirstResponder || versionChanged)**——versionChanged 入析取是 118 回车成形线根治点（重载门漏此项使块末拆块源块永不重载），新面必须逐字保住等价不变量（§三.6）；聚焦请求两单点 claimInitialFocus / consumeFocusRequest 经 focusBlockId + pendingCaretOffset/pendingSelectionLength 投递；refreshXSelHighlight 逐块涂 xsel 段背景（随 xsel 退役）。

### 1.3 协调器（UITextViewDelegate，MomentEditorTextCoordinator.swift）

- textViewDidBeginEditing：记 `EDIT focus begin`、置 editingBlockId、退役 focusBlockId、清 selectedBlockId。
- textViewDidEndEditing：释放选区锁、撤销本块未决聚焦请求（revokePendingFocusRequest 目标限定形）、pendingFontRefresh 补重建、清 editingBlockId + materializeMdTrails、MD 段记 `EDIT md leave`。
- shouldChangeTextIn 分发（全链最密决策点）：xsel 在位 → replaceXSel（回车 enter 支/整段替换支）；含 \n 时：斜杠面板回车 → slashApplySelected；codeBlock 放行；Shift+Enter 软换行放行；heading/callout 回车 → headingEnter（不拆文本、后插空段）；空 todo/quote 回车 → exitEmptyBlock；段落回车 → splitBlock；列表项 → insertLines/空项 exitListItem；多行粘贴 → insertLines。段首退格 → mergeBlockBackward/mergeListItemBackward；块末前向删除 → mergeBlockForward/mergeListItemForward（斜杠在位守卫）；普通变更放行前 feedUndoCheckpoint（noteTextWillChange）。
- textViewDidChange：组字守卫（marked 不入模型 + collapseXSel + wasComposing 置旗）；unmarked 拍全量同步 runs/text → onChange(scheduleSave) → refreshSlash → applySmartPrefixIfNeeded → 组字提交拍 HashtagPillPaint.refresh 记 `EDIT hashtag commit-form`（118 三面之一）。
- textViewDidChangeSelection：记活动端、noteSelSpan（`EDIT sel loc/len/lines` 跨度记行、组字不记）、斜杠在位 refreshSlash、xsel 在位 noteXSelNativeSelection 对账。

### 1.4 xsel 体系（整体退役对象，保留面举证见 §三.7）

- MomentXSel.swift（纯核心）+ MomentXSelBridge.swift（模型面）：XSel{anchorId/anchorOff/focusId/focusOff}（UTF-16 偏移）；xselUnits = 顶层文本块 + 顶层列表直属项；setXSel 单点经 XSelCore.guardSpan 钳制（选区不得跨 codeBlock、焦点钳近侧边界）；selectAllXSel（全文选区）；xselExtend（Shift+方向，桥接层 lineBoxes/hitOffset 几何）；replaceXSel → replaceRangeUnits（ops.rs 逐支移植：splitRuns/plainResultColumns/K5 原子存活分段、pushHistory 恰一次、记 `EDIT replace range`）；呈现 = xselSegment 段内分段着色 + xselRowCovered 原子行整行着色；剪贴板 = xselClipboardText（块间以 \n\n 连接、原子块不入文本面）。文件头明载「触摸跨块拖选缓做」——即被本线取代的缺口本体。
- MomentEditorSelDrag.swift（118 新加、整段退役）：SelDragSession 边缘交接状态机（selDragMoved 出口判定 → selDragHitTest 跨块命中、空单元恒落 0 位 → setXSel 立选；selDragEnded 回宿主块交还原生/跨块保 xsel；记 `EDIT sel xdrag engage/focus/end/nohit`）。

### 1.5 模型面（EditorModel 七文件）

- 核心状态（MomentEditorModel.swift）：blocks/focusBlockId/focusCaretEnd/editingBlockId/xsel/selDrag/selectedBlockId（原子块选中态 F-08）/cardMenuBlockId/cardEditBlockId/slashBlockId+slashQuery+slashSel+锚点组/linkFormBlockId/tvRegistry（block.id → EditorTextView 弱注册表）/arrowGoalX+arrowManual/pendingCaretOffset+pendingSelectionLength/history（UndoHistoryCore，eventSink 记 `EDIT undo core`、selDeriver 差分派生落点）/focusGateOpen+focusGateTick/settleTick；init 做空 doc 守卫补空段、原子尾随物化、materializeMdTrails、打开普查记 `EDIT open census`。
- 块操作（MomentEditorModelBlocks.swift）：splitBlock（定界符自动闭合前置 + pushHistory 单点 + 新块同型/heading 降段落/todo 新块 unchecked + 智能前缀尾扫）、exitEmptyBlock、mergeBlockBackward/mergeBlockForward（空块支/文本并支/列表项支/F-08 原子前驱选中支/isStructuralAtomic 双向守卫支，全支带 Diag）、insertLines（多行粘贴/列表回车共用）、exitListItem（劈表 + start 传递）、deleteBlock（卡状态机/聚焦请求同点收口）、convertNodeType（块型转换单点：清 level/checked 后按目标设新）、applySmartPrefixIfNeeded（全文扫首命中、斜杠/链接会话守卫）、toggleTodoChecked（压历史→翻转→回写 attrs→版本→保存五步单点）、listStart/setListStart/shiftListStart（起始号单点）。
- 斜杠（MomentEditorModelSlash.swift + SlashCmds）：updateSlash（token 扫描、URL 抑制逐字移植、资格集 = paragraph/todo/list-item、锚点三值 slashAnchorX/TopY/BottomY + 绑定块）；applySlash 分流（行内命令 applyInlineSlash：removeRunRange 剥 token + adjustedSel/trimmedSel 选区换算 + markRunRange/insertRun 的 runs 级编辑三件；块型命令：列表项先 promoteListItem 升格、列表命令整表换型早路、convert 单点、image/gallery/musicCard 等占位块 + trailingParagraph 尾随空段口径）；applyLink（F-13 延迟剥离：开表单只记账、提交才剥 token + 同式换算）；headingEnter。**runs 级编辑三件（removeRunRange/markRunRange/insertRun）以「块 + 字符偏移」为坐标，是斜杠面与块模型的接口面——新面只须在调用前把游程坐标换算为块内坐标，本体零改动。**
- 历史（MomentEditorModelHistory.swift）：snapshot = {title, doc: blocks.flushedNode, layout}；pushHistory = recordOpBoundary（去重/上限 100/清重做尾）；noteTextWillChange = 600ms 爆发合并馈入（sel/selAfter 字符口径）；applySnapshot 整表换实例 + carryVersions 按 id 承接版本 +1（撤销后持焦块重载门的前提）；restoreSelection 经 focusBlockId/pendingCaretOffset/pendingSelectionLength 既有消费面投递；deriveAfterSel 快照差分派生落点。**撤销体系全在模型层、与视图粒度无关——新面零改动，仅 currentSel 的取数面从「编辑块视图」改「游程视图 + RunMap 换算」（§三.5）。**
- 导航（MomentEditorModelNav.swift）：tvRegistry 注册/注销、textUnits()（顶层文本块 + 列表递归项的扁平链）、handleKey（Cmd 面 → xsel 面 → 撤销单轨 → 斜杠面 → xsel 编辑键面 → Shift 跨块步进面 → 前向删除并块面 → crossBlockArrow）、crossBlockArrow（←/→ 块首尾跳、↑↓ lineBoxes 视觉行量测 + hitOffset 目标列 hit-test + arrowGoalX 目标列会话）、navFocus（意图先行 + 直投 + 退役单点在 didBeginEditing）。lineBoxes/hitOffset 为 TextKit 2 量测单点，xsel 与方向键共用——**新面后 lineBoxes/hitOffset 保留（游程视图同为 UITextView、量测面逐字复用），消费方只剩方向键跨游程面**。

### 1.6 行装配与页面（呈现层）

- BlockRow（MomentEditorBlockRow.swift）：HStack 分发——todo 勾选钮（行左 padding 8 + 44 命中槽 + 文侧 leading 10 = **文起点 62**）/image/gallery/musicCard/link-card/video/attachment/imgTextCard/imageTextRow/divider 各自独立视图/callout = 标题行（图标+calloutTitle，spacing 5）+ BlockTextView/列表 = ListBlockView/isText = BlockTextView（heading H1 追加底分隔线 + 型别 top padding 24/20/18）/embedCard 与未知块 = 纯文本降级行。行级修饰：型别 leading/trailing padding（quote 17/14、callout/codeBlock 14、todo 8）、型别 vertical padding（callout 12、quote 10、codeBlock 12）、rowBackground（quote/callout/codeBlock 淡底）、边框 overlay（quote/callout/codeBlock 1px + quote 左条 3px 面缘 overlay）、xselRowCovered 整行着色层、selectedBlockId 原子描边、行盒 GeometryReader 回报 height/rowW/frameMinY/frameMinX/winMinX/winMinY + 卡面通道 face*、DragPressAnchor 拾起锚、LiftFrame 拾起框、dragShift 兄弟让位、UITestAnchor 自检面（editor.blockRow 全动作/状态）。
- ListBlockView（MomentBlockViews.swift）：VStack 逐项 HStack（标记 Text 宽 20 右对齐 + top 3、项 BlockTextView listParent=列表块）、nestedList 递归 + 缩进（19/22）；marker(i) = numbered 时 listStart+i + "."、余 "•"——**标记是 SwiftUI 文本视图、逐项一 BlockTextView**。
- 页面（MomentEditorView/ViewContent/ViewPanels）：ZStack = contentArea（单列 ScrollView / 双栏 wideColumns：flow 整页滚动 + columnBoundaryIndex 分界、independent 双 ScrollView 独立滚动）+ 页眉 + slashLayer + cardMenuLayer + 菜单/底表等浮层；块列 = VStack(spacing 6) 逐 BlockRow + focusHotZone（点空白落焦末文本块）+ backlinksSection；宽屏文本类块 640 居中钳宽。slashLayer 锚点消费 slashAnchor* 三值。
- 拾起（MomentDrag.swift DragPressEngine 480ms/10px + BlockRowDrag）：全块型武装（dragAllowed = 非编辑中文本块 && 非卡编辑态）；拾起清本块选区/辞焦（convergeSelectionOnPickup）、cardMenuBlockId 骑拾起呈现（形态 U 全块型单层、文本族只「删除块」一项）；跟手整行 offset + dragShift 让位（落点判定与 commitDrag 同源、P-08 跨栏几何快照路）；落位 commitDrag 重排 blocks。

### 1.7 hashtag 胶囊面（MomentEditorHashtag.swift）

- 显示层属性（.momentHashtag 键 + 前景覆写），不入 runs/落盘（Marks.runs 不读此二键，逐键已核）；HashtagScan 与 Web scan_tags 逐字同口径；HashtagPillPaint.apply（建串面）/refresh（非编辑态刷新面，段集逐值一致才不写）两面共用本体，资格守卫 = 段首无 attachment/link/删除线/等宽字体；HashtagPillLayoutFragment（TextKit 2 片段 draw 胶囊底）+ HashtagPillLayout.install 委托安装单点（记 `EDIT hashtag layout delegate=1/0`）。
- 成形三触发面（118 定案、不得回退）：T1 建串（reloadContent apply）、T2 非编辑态刷新（updateUIView refresh）、T3 组字提交拍（didChange wasComposing 支 refresh 记 `EDIT hashtag commit-form`）；回车成形靠拆块后源块 nodeVersion 变更 → 重载门（含 versionChanged 析取）→ T1 落位。

### 1.8 MD 预览面

- mdBranch 单点（BlockRow）：paragraph ∧ 未编辑 ∧ 未聚焦 ∧ mdKind≠none → preview（MdPreviewView 渲染解析树、点按 beginMdEdit 回源码）；编辑/聚焦 → editing（BlockTextView 源码）；余 → source。迁移记 `EDIT md branch`、失焦链记 `EDIT md leave` 成对判读。**分支粒度 = 块**，是游程化唯一的呈现粒度冲突点（设计风险 R-1，§三.8）。

### 1.9 桥景与 Diag 登记

- editor_selection_crossline = WriteSelect 基础步（长按仲裁回读、程序化跨行选区不被收敛的负对照、selSpanMax 读 `EDIT sel` 行）+ XDrag 跨空段步（合成窗口点经 selDragMoved 同入口驱动交接状态机、断言 xsel span/分段/复制文本/终态三形）+ closeEditorStep。118 实跑：基础步 1–10 全绿；xdrag 首步 open 报 memo_busy（base 景开的 longtext 编辑面未关、第二夹具 open 被 EditorSeatRegistry 拒）——**场景时序缺陷与产品无关，新景步列须在开第二夹具前先关第一编辑面**。
- DiagCoverage 登记含 EDIT sel / sel veto / sel drag / sel lock / sel recog / sel xdrag / focus claim·begin·revoke / hashtag / hashtag layout / hashtag commit-form / replace range / slash / undo 等行组——退役行随退役面改判、新面行同批登记（R51）。

---

## 二、分型普查（18 型逐型结论）

判据：① 文本是否段落属性（字体/段落样式/行内标记）可承载；② 有无独立交互靶（命中域独立于文本流）；③ 文本是否多行源码态（含字面 \n 的结构语义）；④ 现行 xsel 守卫口径（源码块禁跨）与用户已接受的选区界。

| # | 块型 | 结论 | 依据与承载方案 |
|---|------|------|------------------|
| 1 | paragraph | **入顶层游程** | 纯段落属性（Marks 基准字体 16/行高 1.75）。MD 预览分支粒度冲突 → §三.8 双呈现方案（风险 R-1 登记）。 |
| 2 | heading | **入顶层游程** | 字体梯度/kern/行高皆段属性（baseFont/withRhythm 逐段版）；H1 底分隔线与型别 spaceBefore（24/20/18）由段面饰绘制 + 段落样式 spacingBefore 承载（间距账 §三.4）。 |
| 3 | todo | **入顶层游程 + 缘饰命中层** | 文本本身段落属性可承载；勾选钮是独立交互靶（44 命中槽、文起点 62）——方案：段落样式 headIndent 逐段给文起点（todo 62），勾选钮改游程视图的缘饰子视图，按 todo 段布局片段 Y 逐段定位 44×44，点按走 toggleTodoChecked 单点（五步序不变）；checked 段删除线/变灰由 applyDoneStyle 逐段版承担（显示层、不入 runs，与现行同界）。 |
| 4 | quote | **入顶层游程 + 段面饰绘制** | 淡底/1px 边框/3px 左条现为行盒级修饰——改由游程布局片段按段矩形绘制（HashtagPillLayoutFragment 同机制扩展，单点 RunDecor）；段缩进 17/14 由段落样式承载。 |
| 5 | callout | **入顶层游程 + 段面饰 + 标题缘饰** | 正文段落属性可承载（字体 14/行高 1.65）；图标+标题行是正文外的一行——段 spacingBefore 留标题行高+5，标题缘饰视图按段 Y 定位（只读呈现、无命中，与现行同——标题行现行亦无交互）；淡底/边框走段面饰绘制。 |
| 6 | codeBlock | **断游程（保持现行单块 BlockTextView 零改动）** | 三据：① 文本含字面 \n 的多行源码，「一段=一块」映射下 TextKit 段落元素与块边界错位（软换行段落同理需 RunMap 自维护边界，源码块再叠等宽整块面饰/独立底色边框、成本收益最差）；② 现行守卫口径本就禁选区跨源码块（guardSpan）、回车/软换行在源码块内放行原生多行——与段落块回车拆块语义正相反；③ 备忘录类产品中代码块同为独立对象。断点与原子块同界，用户已接受。 |
| 7 | bulleted-list | **入列表游程** | 列表块自成一个游程（段 = item）；标记 "•" 由段面饰按段绘制（现行 marker Text 的几何：宽 20 右对齐、top 3、项间距 2 → 段缩进与 spacingBefore 对表 §三.4）；nestedList = 项下子游程递归（与现行 ListBlockView 递归同构）。 |
| 8 | numbered-list | **入列表游程** | 同上；序号 = listStart(of:) + 段序，面饰绘制时派生（listStart 单点不变）；劈表/起始号传递全在模型层（exitListItem/shiftListStart），零改动。 |
| 9 | list-item | 随列表游程（非顶层型） | 项级操作（insertLines/exitListItem/mergeListItem*）坐标经 RunMap 换算后本体不变。 |
| 10–18 | image / gallery / video / musicCard / link-card / attachment / imgTextCard / imageTextRow / divider / embedCard + 未知块 | **断游程（原子行，现行零改动）** | 独立视图/独立交互面，本就在选区界外；divider 虽无文本，行面（渐变线 + 上下 16）为行级承载、保持原子行不变。embedCard 与未知块为纯文本降级行、无编辑面，保持现状。 |

普查总账：入游程 = paragraph/heading/todo/quote/callout（顶层游程）+ bulleted/numbered-list（列表游程）；断游程 = codeBlock（单块文本视图保留）+ 原子 10 型 + 降级行。顶层游程的切分点 = 任一断游程块（文档序连续入游程块成段）。

---

## 三、设计

### 3.1 游程划分与块↔段落双向映射单点（RunMap）

- 新增文件 MomentEditorRunView.swift：RunTextView（UITextView 子类，TextKit 2）+ RunMap + RunView（UIViewRepresentable）。游程 = 文档序上连续的入游程顶层块；列表游程为同类的第二实例形态（宿主 = 列表块、段 = item）。
- **存储形态**：游程 NSTextStorage 全串 = 块₁文本 + "\n" + 块₂文本 + … + 块ₙ文本，分隔符恒 1 字符、**不属任何块**（复制跨段时原生给出 "\n"，与备忘录同；现行 xsel 剪贴板以 "\n\n" 连接是模拟层口径，随退役消解——行为差异登记 D-1）。空块 = 零长段（分隔符相邻/串首尾），原生光标可落入、回车/退格语义与现行空块支逐支对应（§三.3）。
- **映射单点 RunMap**：`[(blockId, range: NSRange)]`（UTF-16 坐标，与全链现行口径一致）。双向换算只此一处：`range(of blockId)`、`block(at offset) -> (blockId, 块内偏移)`、`游程偏移 = 块起点 + 块内偏移`。RunMap 的维护两路：① 建串/结构 op 后整表重建（逐段累加：起点₀=0、起点ₖ₊₁ = 起点ₖ + 块ₖ长 + 1）；② 文本编辑增量平移（变更 range 落点块之后的块起点 += delta）——编辑拍内由协调器在 didChange 同点更新，与 NSTextStorage 编辑同拍、无第二真值。**禁止任何消费方自算块偏移**（verify 新锁，§四）。
- 块内文本可含 \n（段落软换行/MD 源多行段）：块 range 由 RunMap 账本给出、**不依赖 TextKit 段落元素切分**（NSTextParagraph 按 \n 分段与块界错位是预期形态，布局片段按 rangeInElement 与块 range 求交定位段面饰，与 HashtagPillLayoutFragment 既有求交法同构）。

### 3.2 建串与同步回模型（数据流）

- 建串（reloadRun）：逐块 Marks.attributed(runs:base:) + withRhythm 逐段版（段落样式按块型逐段给：行高倍数/headIndent/tailIndent/spacingBefore 逐段值，见 §三.4 间距账）→ 以 "\n" 段落分隔拼接（分隔符段自带后随块的段落样式，与 TextKit 惯例一致）→ HashtagPillPaint 逐块 range apply（T1）→ applyDoneStyle 逐段版。
- 同步（didChange）：变更命中块集由 RunMap 以变更 range 求交得出；逐命中块切子串 → Marks.runs(from:) 回读 → 写 BlockState.text/runs/nodeVersion += 1 → scheduleSave。粒度 = 受影响块集（现行 didChange 为整块全量同步，同构收窄）。结构变更（拆/合/增/删）不经 didChange 推断——全由 shouldChange 分发在编辑前拦截走模型结构 op（§三.3），didChange 只承接块内文本变更，此分工与现行逐字同构。
- 落盘：flushedNode/scheduleSave/快照体系零改动（模型层 BlockState 仍是唯一真值，游程面是其投影）。

### 3.3 块操作面适配（shouldChange 分发的新面形态）

新协调器 MomentEditorRunCoordinator.swift：shouldChangeTextIn 收到游程坐标 (range, replacement) 后，先经 RunMap 分诊：

1. **单块内变更**（range  wholly 落在某块 range 内、且非结构键）：换算块内坐标后走现行分发本体逐支不变（普通变更 feedUndoCheckpoint → 放行；斜杠 token 扫描以块内坐标走 updateSlash 本体；智能前缀尾扫不变）。
2. **结构键**（回车/段首退格/块末前删，落点在块界或块内）：换算为 (块, 块内 range) 后走现行单点——splitBlock（回车于段中；after 子串 = 块内尾段，跨段无关）、headingEnter、exitEmptyBlock、mergeBlockBackward/Forward、insertLines（多行粘贴：before/after 取落点块内子串，lines 逐行成新块——新块插入游程即 RunMap 整表重建 + 游程重建串）。heading/callout 回车不拆文本等全部既有支路逐支保留。
3. **跨块选区变更**（range 跨 ≥2 块、键入/删除/粘贴）：走新单点 **replaceRunSpan**——replaceXSel 的正统继任（驱动源 = 原生选区而非虚拟 span）：按 RunMap 把选区切为头块尾段/整块集/尾块头段，模型层一次 pushHistory 后删除整块集、头尾按现行 replaceRangeUnits 的 plainResultColumns 同规合并（原子存活 K5 分段不适用——选区不跨原子块是构造前提，游程内无原子），落点回落头块接合处；记 `EDIT replace run-span` 行（替 `EDIT replace range` 登记）。删除整块集时 deleteBlock 的卡状态机/聚焦请求收口逐块同点执行。
4. 粘贴图片（paste 拦截图片数据 → insertPastedImage）落点块由 RunMap 给出，本体不变。

斜杠面：updateSlash/applySlash/applyLink 的全部坐标字段（slashTokenStart/Len、slashSel*、link*）恒为**块内字符偏移**——协调器在 refreshSlash 时以 RunMap 换算后调用，模型面零改动；面板锚点 caretX/行锚由游程视图 caretRect(for:) 给出（现行由块视图给出，同读法）。

### 3.4 版面拼接与间距账

- SwiftUI 层：contentArea 的块列改「游程行 + 原子行」混合列——新行单元 RunRow 承载一个 RunTextView（顶层游程或列表游程），原子/codeBlock/降级行仍走 BlockRow 原路。VStack spacing 6 的行间账不变（游程行间、游程↔原子行间恒 6）。
- **游程内段间账**（逐值对表，落码期以量测断言锁）：现行相邻文本块的纵向间距 = VStack spacing 6 + 型别附加（heading top 24/20/18、callout vertical 12、quote 10、codeBlock 12（断游程不入内账）、todo 0）。游程内以段落样式 spacingBefore 承载「6 + 型别附加 − 前段型别下附加」——quote/callout 的 vertical padding 是双侧（上下各 10/12），段间净距 = 前段下附加 + 6 + 后段上附加，逐型组合在落码期出对表断言（首段 spacingBefore 只计型别上附加、游程行自身不再加顶距）。横向：现行行级 leading/trailing（quote 17/14、callout 14/14、todo 8/8 + 文侧 10、余 0）→ 段落样式 headIndent/tailIndent 逐段值（todo 文起点 = headIndent 62（含钮域 44 + 间隙 10 + 行左 8），勾选缘饰钮落 [8, 52) 区）。
- 行盒量测：BlockState.height（拖拽累加/滚动关闭账的单点口径）对游程内块改由布局量测派生——RunTextView 逐块量高（lineBoxes 逐块版：按块 range 的布局片段帧高求和），在布局落定点回写（与现行 contentH/行盒双通道同纪律：呈现高归 RunRow 的 sizeThatFits、块高账归量测派生，两面不互喂）。双栏：columnBoundaryIndex 分界处必断游程（游程不跨栏，构造保证）；宽屏 640 钳宽对游程行同口径生效。
- 原子行与游程行的拼接零新机制：同 VStack 混排、focusHotZone/backlinks 位置不变。

### 3.5 焦点/选区/撤销在新面的存续口径

- 焦点：focusBlockId/pendingCaretOffset/pendingSelectionLength/focusCaretEnd 投递面**全保留**，消费面换算：目标块所在游程视图 becomeFirstResponder + selectedRange = 块起点 + 块内落点（utf16Offset 换算沿用 History 文件单点）。claimInitialFocus/consumeFocusRequest 的认领主体由块视图改游程视图（认领条件：请求块 ∈ 本游程）。editingBlockId 由 didChangeSelection 以 RunMap 光标归属派生（与现行 begin/end 记行成对：游程 begin 记 `EDIT focus begin` 首块、块间移动记派生行、end 记行口径不变）。
- 选区：原生 selectedRange 为唯一真值；didChangeSelection 记 `EDIT sel run <块id> loc/len/lines`（替 `EDIT sel loc/len/lines` 登记，跨度行口径不变：lines = 选区覆盖的视觉行界）。长按起选/手柄/放大镜/系统编辑菜单全走系统——EditorTextView 的长按否决点（sel veto）在新面**退役**：非编辑态长按起选是目标行为本身（备忘录口径），旧否决点的存在理由（防逐块架构下选区长按与拾起抢触）由拾起仲裁承担（§三.6）。
- 撤销：UndoHistoryCore/pushHistory/noteTextWillChange/applySnapshot/restoreSelection 模型层零改动；两处取数面适配：currentSel 改读游程视图 selectedRange 经 RunMap 换算块内字符口径；noteTextWillChange 的馈入点由 RunCoordinator 在放行前以块内坐标调用（爆发合并/selAfter 口径逐字不变）。视图 undoManager 继续钉转发模型（防双轨，与现行同口径）。applySnapshot 后游程整表重建（carryVersions 承接版本 +1 触发重载门，§三.6）。

### 3.6 拾起拖拽与游程内块的呈现适配

- 武装与仲裁：DragPressEngine（480ms/10px）挂载面由 BlockRow 改 RunRow/原子行；游程内块的拾起对象仍是**块**。仲裁分工沿现行单点 isEditingTextBlock：正在编辑的游程内，长按 = 文本选择（系统）、不拾起；非编辑态长按拾起目标块。convergeSelectionOnPickup 改对游程视图收敛选区。
- 呈现适配（行为等价、呈现载体换）：游程内单块无法独立 offset（共享文本视图）——拾起呈现改**快照浮层**：拾起瞬间对目标块段矩形快照成浮动视图跟手（LiftFrame 玻璃框 + liftScaleFor 同心规格逐值沿用），原位段以占位呈现（段高保留、内容淡出）；兄弟让位沿用 dragShift 账（块高量测 §三.4）；落位 commitDrag 重排 blocks 本体零改动、重排后游程重建串。原子行/codeBlock 行拾起呈现不变（整行 offset 原路）。菜单骑拾起（cardMenuBlockId 形态 U）锚点由行帧改段帧，呈现层单点改读。
- Diag：`DRAG pickup/converge/menu show` 行口径不变（id/type 同源）。

### 3.7 退役面清零与 xsel 保留面逐面举证

退役清单（grep 零残留为据）：

1. MomentEditorSelDrag.swift 整文件删除（SelDragSession/selDragMoved/selDragEnded/selDragAbort/selDragHitTest 全系）。
2. MomentXSel.swift + MomentXSelBridge.swift 整文件删除（XSel/XSelCore/setXSel/xselExtend/replaceXSel/xselClipboardText/xselSegment/xselRowCovered/selectAllXSel/collapseXSel/clearXSel/noteXSelNativeSelection 全系）。
3. EditorTextView 内 xsel 分流：paste/copy/cut/selectAll 的 xsel 改道、installSelectionDragObservation + engageSelScrollLock/releaseSelScrollLock、noteXSelSelection/xselFocusAtEnd、didMoveToWindow 的观测装卸——删除；EditorModel 的 xsel/selDrag 字段、isXSelSourceBlock、refreshXSelHighlight 与 BlockRow 的 xselRowCovered 着色层——删除。
4. Diag 行退役：`EDIT sel xdrag *`、`EDIT sel recog/drag/lock`、`EDIT sel veto`（否决点退役，§三.5）随面删除并在 DiagCoverage 改判摘除；`EDIT replace range` 由 `EDIT replace run-span` 替代登记。

xsel 保留面逐面举证（结论：**零保留**）：

| xsel 面 | 原职责 | 新面承载 | 判定 |
|---|---|---|---|
| 触摸跨块选区（SelDrag+xsel span） | 模拟跨块拖选 | 游程内原生选区（系统手柄） | 退役（本线目的本体） |
| Shift+方向跨块扩展 xselExtend | 硬件键盘跨块扩选 | 游程内系统原生扩选；跨游程（越原子/codeBlock）与选区界一致、不再提供 | 退役（行为差异登记 D-2） |
| Cmd+A 全文选区 selectAllXSel | 全文（含跨原子跳过）选区 | 系统 selectAll = 本游程内（备忘录同口径） | 退役（行为差异登记 D-3） |
| replaceXSel 跨块替换 | 跨块选区键入/删除/粘贴 | 游程内走 shouldChange 原生路 + replaceRunSpan（§三.3-3） | 退役（职责由原生面 + 新单点承接，非保留 xsel 本体） |
| xselClipboardText 跨块复制拼接（\n\n 连接） | 跨块复制文本 | 系统复制 = 游程串子串（段间 \n） | 退役（行为差异登记 D-1） |
| guardSpan 源码块钳制 | 选区不跨 codeBlock | 构造性成立（codeBlock 断游程、独立视图） | 退役（守卫对象消灭） |
| xsel 高亮呈现（分段着色/整行着色） | 模拟选区呈现 | 系统选区呈现 | 退役 |

### 3.8 IME 组字、hashtag 成形与 MD 预览在新面的落点

- IME：markedTextRange 在游程视图原生存在；组字守卫逐字移植（marked 在位不入模型、didChange 组字支不回读）；组字提交拍（wasComposing → unmarked 首拍）对提交块 range 走 HashtagPillPaint.refresh（T3 不变、记行不变）。拼音组字是生命线门：桥景 hashtag_pill_roundtrip 的组字臂在新面同景复跑（§四）。
- hashtag 成形三面映射（118 不变量逐面保住）：T1 = reloadRun 建串逐块 apply；T2 = 游程未持焦时的 updateUIView refresh（逐块 range、段集一致不写）；T3 = 组字提交拍。**重载门等价不变量**：块 nodeVersion 变更（含回车拆块后源块、撤销 carryVersions +1）必须使该块段在游程串中重建——即便游程视图正持焦（对应旧门 `|| versionChanged` 析取支）；块 text 与串内段文本不一致（外部变更）同触发。新面实现 = RunView.updateUIView 的 runReloadGate 单点（逐块比对 (text, nodeVersion, type, fontEpoch) 签名、变更段局部重建 + RunMap 重算），断言锁此门存在性与析取形态（§四）。
- MD 预览（风险 R-1）：mdBranch 的块级分支在游程内不可逐段成立。方案 = **双呈现**：RunRow 按游程持焦态切换——未持焦且游程内含 MD 段时呈「预览栈」（逐块 MdPreviewView/源码行混排的只读列，与现行逐行分支视觉同构、点按任一段 → beginMdEdit 使游程持焦回源码面、光标落该段末尾）；持焦时呈 RunTextView 全游程源码面。差异登记 D-4：点按某 MD 段回源码时，同游程其他 MD 段一并呈源码（切换粒度由块扩为游程）——与备忘录/主流 MD 编辑器同构，视觉跳变面扩大，列为装机判读点请用户终判；若终判不收，备选 = MD 段恒断游程（mdKind≠none 的段落自成单块行、保持现行逐块分支）——备选构造简单且零差异，落码 S1 期以探针量两案呈现差后由主线裁定，不在本稿预判。
- MD 失焦尾随物化 materializeMdTrails、mdKind 缓存面：消费主体由块改段（RunMap 归属），口径不变。

### 3.9 行为等价表（旧行为 → 新面承载，差异单列）

等价承载（逐项）：块内键入/删除/选区/复制粘贴（原生面）；回车拆块/标题回车/空块退出/段首退格并块/块末前删并块（含 F-08 原子选中支、结构守卫双向支）；多行粘贴成行；斜杠全命令（行内标记 runs 三件、块型转换、整表换型、升格、链接延迟剥离）；智能前缀四型；待办勾选（toggleTodoChecked 单点）；撤销/重做（含爆发合并、落点恢复、差分派生）；跨块方向键（游程内系统原生、跨游程走 navFocus 既有面）；拾起排序（含跨栏、菜单骑拾起、让位/落位回弹）；hashtag 三面成形；MD 预览/回源码；双栏两形态；字数口径；Diag 决策行（focus/split/merge/slash/undo/replace 诸行同名同义，sel 行按 §三.5 改名登记）。

差异登记（全部为模拟层消解的必然差，非功能退化）：
- D-1 跨段复制文本段间为 "\n"（旧 xsel 拼接为 "\n\n"；块模型复制的段间口径以原生串为准，与备忘录同）。
- D-2 Shift+方向扩选不越游程界（旧 xselExtend 可越原子块钳制扩展）。
- D-3 Cmd+A 范围 = 本游程（旧为全文选区）。
- D-4 MD 预览切换粒度块 → 游程（R-1，待装机终判/备选案）。

### 3.10 数据四维（设计层交代，落码期逐阶段复述并配断言）

- 实时性：编辑拍 didChange 同点同步命中块集 + RunMap 增量平移同拍更新，无 TTL/重进面；结构 op 后 RunMap 整表重建在同一调用内完成。
- 准确性：BlockState 为唯一真值、游程串为投影；runReloadGate 以 (text, nodeVersion, type, fontEpoch) 签名守卫防呈旧；RunMap 偏移恒由账本给出、消费方禁自算（新锁）。
- 完整性：分隔符不属块、回读切段按 RunMap range 逐字回收（空块零长段不吞、跨段删除经 replaceRunSpan 一次历史收口）；退役面 grep 零残留、落盘格式零变更（存量文档零迁移）。
- 可靠性：结构键全数在 shouldChange 编辑前拦截走模型单点（pushHistory 恰一次与现行同位）；组字守卫防 marked 串入模型；RunMap 重建失败（块 id 缺失）记 Diag 决策行并整游程重建兜底，不静默错位。

---

## 四、验收设计（桥景重写 + 断言 + 装机判读）

- 桥景 editor_selection_crossline 重写（驱动原生面）：步列 = 快照 → 建 longtext 夹具 → 开编辑面 → 块内跨行选区（程序化设游程视图 selectedRange = 原生选区本体、断言 span/Diag `EDIT sel run` 行）→ 跨段选区 → **关编辑面步（修 memo_busy：开第二夹具前先关第一编辑面）** → 建 selGap 夹具（A—E1—C—E2—E3—D）→ 开编辑面 → 跨单空段选区（断言覆盖段集/复制逐字：期望 = A 尾 + "\n" + "" + "\n" + C 头，D-1 口径）→ 焦点落空段（选区端恰为空段零位）→ 跨连续两空段 → 回拖收拢（选区回单块、断言原生 selectedRange 逐值）→ 尾端扩展（selectedRange 尾端程序化扩展模拟手柄拖尾、断言 span 增量）→ 复制逐字（UIPasteboard 读回与期望串逐字等）→ 清选关编辑面。旧 xdrag 步（selDragMoved 驱动）整组删除；场景 grades 的 gestureArbitration/touchFeel 维持 unknown（真手指终判归装机）。
- 固定包相关场景在新面复跑：hashtag_pill_roundtrip（组字臂 + 回车成形臂）、slash_menu_flow、undo_redo_roundtrip、create_transition、drag_semantic_reorder、editor_body_tap_focus。
- 断言（R51 同批、注血统）：退役组——[247] SD247（xdrag 锁）整组删、xsel 相关组删/改判，血统注「随原生化重构退役」；新立组——RunMap 映射单点存在 + 消费方禁自算偏移、runReloadGate 析取形态（versionChanged 等价支）、SelDrag/XSel 文件零残留 grep、EditorTextView xsel 分流零残留 grep、DiagCoverage 新行（EDIT sel run / EDIT replace run-span）登记在位、游程段间距对表锁（S2 落码期随量测值立）。
- DiagCoverage 改判：摘除 EDIT sel xdrag/recog/drag/lock/veto 五行组（随面退役），新增 EDIT sel run、EDIT replace run-span、EDIT run rebuild（RunMap 兜底重建决策行）。
- 装机判读法（用户真手指）：① 长按段中起选出双手柄 → 拖尾手柄跨一空行 → 选区连续无跳变 → 系统菜单复制 → 粘贴到文末逐字对位（段间单 \n）；② 跨连续两空行同法；③ 回拖手柄收回本段、选区跟随；④ 待办段勾选点按命中如旧；⑤ 拼音组字打 #标签 回车当拍成胶囊（118 面不回归）。

## 五、落码分阶段（每阶段静态绿 + 一报）

- S1 游程基础设施：RunTextView/RunMap/RunView/RunCoordinator（单块内变更 + 结构键分发）+ paragraph/heading/quote 接入顶层游程 + 行装配分发（RunRow）+ 焦点/选区记行新面。静态绿（含本机逐文件 primary 真编译，内存不足时签名对读兜底并明示）。
- S2 全型接入：todo（缘饰勾选）/callout（标题缘饰）+ 段面饰绘制（quote/callout 底/边框/左条/H1 线）+ 列表游程（含嵌套子游程、标记面饰）+ 间距账对表量测。
- S3 块操作适配全量：replaceRunSpan、斜杠/智能前缀/撤销落点新面全量对位、跨游程方向键收窄、拾起快照浮层呈现 + 菜单锚点改段帧、MD 双呈现（R-1 按 S1 探针结论定案）。
- S4 退役清零：SelDrag/XSel 整删 + EditorTextView xsel 分流删 + DiagCoverage 改判 + 断言组退役/新立（R51）+ grep 零残留账。
- S5 桥景重写 + 固定包相关场景复跑 + 报告收口（四维逐维复述 + 装机判读清单）。

边界重申：不动导出面、列表面（首页）、Web 面；阶段二（PDF 自绘）继续候门。

---

## 六、落码期修订与裁定落实（第二段，主线裁定四项 + 落码精化）

> 本节为第二段落码对本设计稿的修订账，冲突处以本节为准；逐项标注出处。

- **R-1 落定取备选案（主线裁定 1，supersede §3.8 的 D-4）**：MD 段恒断游程。mdKind≠none 的段落自成单块行、保持现行逐块 mdBranch 与逐块预览切换粒度（行为等价底线）；§四验收设计中「MD 双呈现」步与 §五 S3 的「MD 双呈现（R-1 按 S1 探针结论定案）」随之作废，S1 不再量两案呈现差。已知界登记：相邻两 MD 块之间不可跨选（MD 块内多行本为单视图、跨行无碍）。
- **D-1 接受（主线裁定 2）**：跨段复制段间单 `\n` 为原生真值，旧模拟层 `\n\n` 退役；桥景期望串按 D-1 口径（空段零长、两边界各单 `\n`，新面桥景断言名 `junction_single_newlines_d1`）。
- **D-2/D-3 接受（主线裁定 3）**：Shift 扩选不越游程界、Cmd+A 限本游程，均为已裁定选区界（不跨原子块）的必然推论，登记不另处置。
- **hashtag 成形改派生口径（主线裁定 4，用户追加指示）**：成形主路径 = 文本变更后对受影响段落范围按文本扫描派生胶囊（InlineDerive.repaint，didChange 同拍执行，记 `EDIT hashtag derive`）；与卡面标签派生（HomeDerive.tags 的字符级扫描）同源思想。118 两不变量降为覆盖面保留验证：重载门 versionChanged 等价支 → 新面 runReloadGate 签名守卫（逐块比对 text/nodeVersion/type/fontEpoch，变更段局部重建）；T3 组字提交拍 → RunCoordinator didChange 的组字提交转场 repaint（记 `EDIT hashtag commit-form`）。建串面成形（InlineDerive.build 一遍产出）与重建面成形记行 `EDIT hashtag form`（段标记数变化才记，与块面 reloadContent 同名同义）在位。
- **段级长按否决精化（落码期定，设计 §1.4/§3.5 的按面分工细化）**：块面 per-view 否决本体退役已执行（`EDIT sel veto` 记行与 Diag 锚全删）；游程视图与拾起引擎共用一视图，块面否决无法区分触点段，故游程面否决按触点段裁决保留——RunCoordinator.shouldAllowSelectionPress（段帧纵向定位命中段、isEditingTextBlock(命中段) 才放行、余否决归 DragPressEngine 拾起），记新行 `EDIT sel run veto`。已知不对称登记：codeBlock 单块视图非编辑态长按走原生起选（备忘录口径、设计目标行为），其拾起仍经 BlockRow 引擎行。
- **列表游程按嵌套切分（落码期定）**：携 nestedList 的项收束当前片、嵌套成独立子游程、余项续新片（RunRow.listPieces）；嵌套项不入父游程串，选区不跨嵌套界；装饰序号经 indexOffset 按宿主全项序计。列表宿主 nodeVersion 不入游程签名（项编辑的宿主版本递增会使键入自触发整游程重建；项结构变更经项自身 id/版本集变化入签名同口径覆盖）。
- **已接受的呈现界（落码期登记）**：① 末块为空时其段落字体/行高由前段分隔符属性承载，尾随空段光标高度有小幅观感差；② quote/callout 含块内软换行（多片段段）时描边在片段接缝处为方接拼装、非整段圆角描边，单片段常态无差；③ run 成员不喂 BlockState.height 的 contentH 通道（全树无读取方，grep 实证）。

## 七、行内渲染普查（第二段追加范围：行内渲染家族收敛）

### 7.1 逐项现行路径（重构前）与消费面

| 行内形态 | 数据面 | 编辑面渲染路径（重构前） | 卡面 | 导出面 |
|---|---|---|---|---|
| 粗体/斜体/行内代码/下划线/删除线/上下标 | runs 标记键 | 属性派生：Marks.attributed 建串遍由 runs 派生字体/底色/线型/基线偏移 | 卡面文本走 runs 派生（HomeDerive 取纯文本另行） | ExportInlines.markedText 标记包裹（b/i/u/s/code/sup/sub），包裹序与 core 同序 |
| highlight（run 旗） | runs highlight 键 | 属性派生：建串遍涂底 + 粗体变体 | — | runs 键为真整段 `<mark>` |
| `==…==` 高亮字面 | 纯文本字面 | 字面派生：withRhythm 建串遍内同遍扫描涂底（applyHighlightTint） | summary 剥除语法 | 字面切分 `<mark>`（splitHighlight，未闭合不算） |
| 链接（含 wiki） | runs _link 键 | 属性派生：色 + 下划线（wiki 虚线） | — | `<a href>`（safeHttp 守卫） |
| hashtag 胶囊 | 纯文本字面 `#词` | **原子成形（form）**：HashtagPillPaint 涂装原走三独立触发面——T1 建串 apply、T2 非编辑态 refresh、T3 组字提交拍 refresh，与建串遍分家、靠事件链补拍 | HomeDerive.tags 字符级扫描派生标签名（呈现为卡面 chips，非胶囊） | 字面直出（无胶囊呈现，现状登记；是否补呈现属导出保真线裁量） |
| 公式 `$…$` | 纯文本字面 | 编辑面不渲染（字面呈现）；MD 预览面 MdRender 产生 mathTex run → attachment 图/失败红码/pending 等宽占位 | — | ExportMathSplit 字面切分 → ExportMath SVG/HTML；mathTex run 直出公式面 |

回读面对账（MomentMarks.runs(from:)）：runs 标记键逐键对应回收；`.momentHashtag` 标记与前景覆写不入回读；backgroundColor 回读完全不消费——故派生遍重涂的高亮底/胶囊标记均为显示层，数据安全。

斜杠菜单两臂：标记型（bold/italic/code/strikethrough/link）写 runs 标记键 → 经 Marks 派生；字面型（hashtag/highlight/mathInline）只写字面文本 → 各自派生面。两臂写入后渲染路径此前不共点，是胶囊独脆的结构因：其余形态全部由建串派生遍兜底，唯胶囊靠三触发面事件链补拍，任一环失效即不成形（118 回车成形双断点即此链断裂）。

### 7.2 新面单一派生单点（已落码）

`InlineDerive`（MomentEditorInline.swift）为唯一派生遍：一遍内顺序产出 Marks.attributed（runs 属性派生）→ applyHighlightTint（`==` 字面）→ heading kern → 段落样式 → HashtagPillPaint.apply（hashtag 扫描涂装）→ done 样式。消费面三处同调本点：块面 reloadContent（InlineDerive.buildBlock）、游程段建串（InlineDerive.build）、变更后受影响段重涂（InlineDerive.repaint，hashtag 范围 refresh + `==` 字面按范围对账重涂含失效底清除）。斜杠插入与直打两臂只写文本/标记，渲染一律经该单点；断言 HT236-2 改判锁三面同调（apply-site/refresh-site 按新面实测形态）。

### 7.3 胶囊不能纯属性化的举证与原子化托管

胶囊呈现 = 圆角胶囊底 + 描边 + 横向外扩：底由 HashtagPillLayoutFragment（TextKit 2 布局片段）在 draw 中以 glassControlTint 填充 + glassBorder 描边绘制，半径 = 片段高/2、横向 pad = 字号 ×0.34、高钳字号 ×1.62。纯 `.backgroundColor` 属性只能给矩形底，表达不了圆角、描边与横向外扩（桥景 hashtag_pill_roundtrip 步 4 的像素判读即以圆角外透背景为断言面），故胶囊必须保留片段绘制一层。其原子化由派生遍统一托管：标记段的产生（扫描定位 + `.momentHashtag` 标记写入）归 InlineDerive 派生遍单点，绘制归片段层；触发面收敛为派生遍的三个调用点（建串/重建/didChange 重涂），不再有独立事件链。游程面片段为 RunDecorFragment（继承 HashtagPillLayoutFragment，同片段内先绘段面饰再 super 绘胶囊）。
