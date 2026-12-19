# 122 根治线：121 装机四残件 + 桥验三红 代码层故障清单与根治

> 状态：证据层历史记录（根治账）· 适用端· 最近核对 2026-12-05
> 结论状态：现行

线：fix/run-present-residuals-20261205，基点 feat/editor-md-dual-state-20261205 @ 370ee693（122 = 121 + 双态 + 本线）。
输入证据：用户 2026-12-05 17:58 实报四项 + 17:59 截图（胶囊）；主线桥侧 Diag（17:51–17:52 真手指会话：`EDIT run present split members=1`、`EDIT run present gate members=2`、`EDIT hashtag pilldraw marks=1` 在位）；主线桥验（0.9.121 真机 UITest 真实按键路）：enter_split step 3 FAIL、hashtag_pill_roundtrip step 2 FAIL、editor_selection_crossline step 8 FAIL（1–7 过）；slash_menu_flow 7/7 过（结案）、export_probe 112 红集恰旧账 PDF 阶段二四项（无新红、不在本线）。

## 一、通读账

### 1.1 回车全链（残件 1 的消费链）
按键 → `RunCoordinator.textView(_:shouldChangeTextIn:replacementText:)`（MomentEditorRunCoordinator.swift）：`\n` 经 enterDispatch 分界 → 按段型分臂（普通段 = `EditorModel.splitBlock`）→ op 改模型（blocks 插入新块、focusBlockId = 新块、focusCaretEnd = false、源块 nodeVersion++）→ op 尾 `presentRun(anchorId:reason:)`（MomentEditorModelBlocks.swift:94）→ `rc.presentFromModel(reason:)`（MomentEditorRunLayout.swift:288）→ `captureAnchorRun`（旧 runMap 锚）→ **`parent.reloadRun(tv)`** → 签名/代次落账 → `restoreAnchorRun` → `deliverFocusCaret` → `handleLayout` → present 记行（members = runMap.segments.count）。
`parent` 是协调器缓存的 SwiftUI `RunTextView` struct，仅在 `updateUIView` 首行 `context.coordinator.parent = self` 时刷新；`reloadRun` 的成员集 = `parent.memberBlocks` = `parent.blocks`（列表游程为 RunRow 切片）。op 在委托回调内**同步**直达 presentFromModel，此时 SwiftUI 尚未重演算——parent 恒为上一轮成员集。
收敛面：`updateUIView` 重载门（内容不一致/签名变/代次变 ∧ 非组字 ∧（未持焦 ∨ 签名变））→ presentFromModel(reason:"gate", deliverCaret:false)——落点投递刻意不归门，归「聚焦认领（!isFirstResponder）/已持焦投递（pendingCaretOffset != nil）」两面。
落点意图字段：focusBlockId / focusCaretEnd / pendingCaretOffset / pendingSelectionLength（EditorModel）。生产者：splitBlock 等 op 置 focusBlockId + focusCaretEnd（**不置 pendingCaretOffset**，MomentEditorModelBlocks.swift splitBlock）；convertBlockType 等置 pendingCaretOffset；EditorSeatRegistry.focusBlock（MomentEditorSeatNav.swift:140）只置 focusBlockId + focusCaretEnd；insertPastedImage 只置 focusBlockId + focusCaretEnd。

### 1.2 派生/成形链（残件 2、3）
派生单点 `InlineDerive`（MomentEditorInline.swift）：build（建串：Marks + HashtagPillPaint.apply + applyDoneStyle）/ repaint（活存储重涂：repaintHighlightTint + HashtagPillPaint.refresh(range:)）。消费面：reloadRun（build）、RunCoordinator.textViewDidChange 两拍（主 repaint + 组字提交拍 commit-form repaint）、updateUIView 非编辑态逐段 repaint（`!tv.isFirstResponder` 守卫）、单块面 TextCoordinator（didChange **无主 repaint 路**、只有组字提交拍 commit-form——其文件头 HT236 口径「编辑中块不刷新、键入期恒字面」靠的正是没有逐键主路；两面不对称的精确形态 = 游程面独多一条逐键成形路）。
胶囊绘制：HashtagPillLayoutFragment.drawPills（MomentEditorHashtag.swift）——enumerateTextSegments 求段矩形 → 横向外扩 pad、纵向钳高、glassControlTint 填充 + glassBorder 描边（线宽 1）。
Web 设计真值（批七树 Moment-webrun @ daf4a041）：`styles/editor.css:431` `.mn-tag { display:inline; padding: 0 7px; border-radius: var(--radius-999); background: var(--glass-control-bg); border: 1px solid var(--glass-control-border); color: var(--glass-label-accent); white-space: nowrap }`；`crates/core/src/inline_editor.rs:240-258` + 测试逐字锁 `<span class="mn-tag">#露营</span>`——**`#` 本体在胶囊内是 Web 锁定形态**；tokens.css:64/301 `--glass-control-border` = 浅 rgba(0,0,0,0.20) / 暗 rgba(255,255,255,0.24)；字号 = inherit（随正文、不缩放）。

### 1.3 待办行几何（残件 4）
游程面：RunStyle.applyIndents todo 支 headIndent 62（行 leading 8 + 钮 44 + 文侧 10）；勾选钮为 tv 子视图，`layoutEdgeSubviews`（MomentEditorRunLayout.swift:220）按**段盒**定位：`y = box.top + max(0, (box.height − 44)/2)`。段盒（computeSegmentBoxes）= 行盒账：非末段高 = 相邻盒顶差 − runGap、末段 = 段帧底 + bottomPad + inset.bottom——含段间间距与型别附加，非文本帧。段帧（computeSegmentFrames）= 行片段 typographicBounds 并集（视图坐标），与钮定位同 pass 先算（handleLayout 序：段帧 → 段盒 → feedMetrics → 缘饰定位）。
单块面：BlockRow 待办行 = HStack(alignment: .center)（钮与文本视图同行同中心）——钮中心 ≡ 文本块中心。

### 1.4 拾起呈现链（残件 2′）
DragPressEngine 只转发 onPickup/onDrag/onDrop（MomentDrag.swift，无自有呈现）。游程段拾起：`RunRow.captureSnapshot`（onChange(of: draggingId)）→ `rc.snapshot(forBlockId:)`（MomentEditorRunLayout.swift:653，片段直绘、**图透明底**、box = (0, box.top, tv 全宽， box.height) 视图坐标）→ RunRow.runSurface ZStack：RunTextView + 原位覆盖 Rectangle.fill(T.bg)（frame = snapBox、offset y = snapBox.minY）+ 快照 Image 浮层（frame = snapBox、offset y = snapBox.minY + dragDy、LiftFrame 挂 **`.overlay`**）。
对照面 BlockRow（单块/卡块拾起）：块本体即浮层，LiftFrame 挂 **`.background`**（MomentEditorBlockRow.swift:728-735）；Web `.mn-lifted::before`（editor.css:228）z-index:-1——玻璃板恒在内容**之下**。LiftFrame = Color.clear + glassCard（GlassCompositeFace 面纱+罩层填充 + 描边，MomentTokens.swift:693/823）。

### 1.5 焦点仲裁链（桥验第三红）
规则单点 `EditorModel.isEditingTextBlock(id, isText:)` ⇔ editingBlockId == id（MomentEditorModel.swift:115）。editingBlockId 派生面：RunCoordinator.textViewDidBeginEditing（光标段）/ textViewDidChangeSelection（持焦时光标段）/ textViewDidEndEditing（本游程成员才清）。段级否决 `shouldAllowSelectionPress`（RunCoordinator）按触点段回读该谓词并同点记 `EDIT sel run veto` 行。crossline 景步序（MomentBridgeScenariosWriteSelect.swift）：步 4 focusBlock(longId) 靠**认领面**过（当时 tv 非第一响应者）；步 5–6 程序化选区（tv 持焦、editing = longId）；步 8 focusBlock(midId)（同游程另一段）→ 轮询 editingBlockId == midId。

## 二、代码层故障清单（先于落码）

### F-1 普通段落回车不换行 —— proven（代码 + 景内算术 + Diag 三证）
- **断点**：`presentFromModel` 以陈旧成员集重建。MomentEditorRunLayout.swift:288-303：`parent.reloadRun(tv)` 的成员 = `parent.blocks`，op 同步直达时 parent 未经 updateUIView 刷新——split 新块不在其中、merge 删块仍在其中（陈旧双向）。真机 Diag `present split members=1`（模型真值应为 2）即此。
- **算术复证**（enter_split 景）：夹具段「自检段落甲」+ 键入「甲乙」= 7 字，光标 6 处回车后期望 head「自检段落甲甲」/tail「乙」/caret = 尾段首；实际 storage 首段恰为期望 head（证 splitBlock 模型层已跑、head 文本精确入串）、tail 段缺失、caret = 6（旧 1 成员 runMap 下锚还原的 head 末位）——断在重建成员集与随后的落点投递（`deliverFocusCaret` 在新 runMap 查无 focusBlockId 段 → 静默无操作）。
- **第二环（同根）**：splitBlock 只置 focusBlockId + focusCaretEnd、从不置 pendingCaretOffset；门 present 刻意 deliverCaret = false；已持焦投递面以 pendingCaretOffset != nil 为门——若同拍 present 的落点投递失败（本件即是），光标永不进新段，后续键入经 shouldChange 定位恒落 head 段（分隔符位 locate 归前段），用户观感 = 回车毫无反应。
- 波及面：一切改成员集的 op（split/merge/insertLines/replaceRunSpan/exit）同断；删块会被旧成员「复活」进 storage 至门 present 才修（准确性/完整性维）。
- **修法（机制整替）**：presentFromModel 重建前先自模型真值解析当前成员集——协调器增成员解析单点：顶层游程经 `RunFormation.units(for: editor.blocks, editor:)` 取含锚（现成员首个存活块）的 .run 单元；列表游程经宿主 itemStates 切片，切片规则收进 `RunFormation.listSlices(host:)` 单点、RunRow.listPieces 改为消费（杜绝双实现）；解析结果回填 parent.blocks 后再 reloadRun（签名随之同拍落新值、门退化为无变更收敛）；解析变更记 `EDIT run members resolve a->b` 决策行。deliverFocusCaret 在同拍新 runMap 上即可命中新段，第二环自动闭合。

### F-2 hashtag 编辑中即成胶囊 —— proven
- **断点**：MomentEditorRunCoordinator.swift textViewDidChange 主拍无条件 `InlineDerive.repaint`（「成形主路径，主线裁定 4」）——对正在编辑（第一响应者）的段逐键即时涂胶囊，与 MomentEditorHashtag.swift 文件头 HT236 口径「编辑中（第一响应者）的块不刷新、键入期恒字面」直接冲突；单块面无逐键主路（只有组字提交拍、两面不对称、直读确认）。景 step 2 实测：输入「#文字」后、回车前 marks = [{0,3}]。
- **修法**：成形面分工收口——repaint 增 `formPills` 开关（HashtagPillPaint.refresh(range:) 增 forming 参，false 时派生集恒空、既有标记同路清除）；didChange **主拍**在 tv 持焦时传 formPills = false（逐键直打恒字面——step 2 的契约面）。成形面三处不变：build（present/重建）、updateUIView 非编辑态 repaint（已带 `!isFirstResponder` 守卫）、**组字提交拍 commit-form**（景 step 7 逐字锁：IME 提交 = 契约内「提交」、提交后持焦态成形 + `EDIT hashtag commit-form` 记行，与单块面 TextCoordinator 同规同名——本拍恒成形、不在抑制面；step 8 负对照：无标签提交 refresh 空转、无行）。

### F-3 胶囊样式整面异常 —— proven（逐值对账）
| 项 | Web 真值（editor.css:431 / tokens.css） | 原生现行（MomentEditorHashtag.swift drawPills） | 判定 |
|---|---|---|---|
| 字号 | inherit（随正文不缩） | 段字体（正文） | 同口径 ✓ 不动（用户感知的「字大」实为胶囊盒过高，见高行） |
| 横向内距 | **7px 固定**（padding: 0 7px） | fontSize × 0.34（17pt 时 ≈5.8） | **偏差**：改 7pt 定值 |
| 纵向/高 | padding-block 0，背景 = span 行内盒 | min（段矩形高， 字号 × 1.62）——1.62 为卡面 chip 行高比（异面口径串入） | **偏差**：改段字体自然行盒（font.lineHeight = ascender − descender + leading）派生、在段矩形内居中 |
| 圆角 | --radius-999（全圆） | h/2 | 等价 ✓ |
| 底色 | --glass-control-bg | glassControlTintUI（原生玻璃透出口径等价面） | 等价 ✓ 不动 |
| 边框 | **1px solid --glass-control-border**（浅 0.20 / 暗 0.24） | glassBorderUI（--glass-content-border 系，0.16/0.16） | **偏差**：MomentTokens 新增 glassControlBorderUI 单点令牌（逐值对 tokens.css:64/301）、drawPills 改消费 |
| 字色 | --glass-label-accent | glassLabelAccentUI | ✓ |
| `#` 本体 | **保留**（core 测试逐字锁 `#露营`） | 保留 | 与 Web 一致——用户此点与 Web 设计真值冲突（卡面 .glass-tag 剥 # 为另一面口径、不串面），**不在本线擅改，上呈主线/用户裁决** |
- 修法：drawPills 三值整改（pad 7 定值 / 高 = font.lineHeight 派生 / 边框换新令牌），字号字色底色圆角不动。

### F-4 待办行对齐（纵向） —— proven（纵向）；横向无偏差（已对齐）
- 横向：游程面文起点 62（applyIndents）与单块面（8 + 44 + 10 = 62）逐值一致，无偏差。
- **纵向断点**：layoutEdgeSubviews 钮 y = `box.top + max(0, (box.height − 44)/2)`——段盒高含段间间距账（非末段 = 盒顶差 − 6），单行待办段盒高 ≈ 文本行高（< 44）时被 max(0,·) **顶锚**，钮中心恒低于文本行中心约 (44 − 行高)/2（≈10pt 级），每条单行待办恒偏；单块面 HStack .center 为正确口径（钮中心 ≡ 文本中心）。
- **修法**：钮纵向定位改以段帧（segmentFrames，文本帧）为对齐真值——钮中心 = 文本帧中心（多行 = 全帧中心，与 BlockRow .center 同口径）；段帧缺失（未量测窗）回落段盒中心（确定性回落、同为中心语义）。callout 标题行定位不涉（box.top + 12 为标题带构造、同点核过）。

### F-5 拾起浮层盖住文字 —— proven（层序倒置）
- **断点**：MomentEditorRunRow.swift runSurface 快照浮层把 LiftFrame 挂 `.overlay`——GlassCompositeFace 的面纱+罩层填充（玻璃面 ~84% 不透明）罩在快照字形**之上**，拾起文字被一层玻璃板盖住（用户原话「拾起文字块被盖住」的字面形态）。Web ::before 为 z-index:-1（内容之下）、BlockRow 同构件挂 `.background`——游程面独此一处层序倒置。
- 覆盖面审计（同点核过、无第二断点）：覆盖矩形与 snapBox 逐值同帧（(0, box.top, tv 全宽， box.height) 视图坐标）、与浮层同门（snapFor == did）同 pass 呈现；源段让位机制本身成立。
- **修法**：LiftFrame 改挂 `.background`（与 BlockRow 同形态），一处层序整替、无新谓词。

### F-6 焦点离开后仲裁未翻面（crossline step 8） —— proven（结构洞）；119 通过的偶然通路归因 inferred
- **断点**：focusBlockId-only 落焦意图（EditorSeatRegistry.focusBlock、insertPastedImage 生产）在「目标游程 tv 已持焦 ∧ 无 pendingCaretOffset ∧ 无介入 op」时**无任何消费方**：认领面以 !isFirstResponder 为门、已持焦投递面以 pendingCaretOffset != nil 为门、deliverFocusCaret 只随 present 触发。景步 8 的状态轨迹（步 4 认领后 tv 持焦、步 5–6 选区使 editing = longId）恰落此洞：focusBlock(midId) 后 caret/editingBlockId 永不迁移 → editing_moved_away 轮询超时、isEditingTextBlock(longId) 恒真 → 段长按未被否决（allowed = true）。
- 归因注：focusBlock 与 didChangeSelection 在 119→今逐字未变（git 对照）；119 该景通过依赖的偶然通路（呈现/重载门改动前的更新轮时序）已不可考，归因 inferred；结构洞本身在现行代码直读 proven、与 F-1 第二环同族（落点意图消费面不全）。
- **修法**：落点投递收为站立消费面——updateUIView 已持焦支整替为协调器 `deliverFocusCaret` 单点调用（其 pending 支与现行内联面逐值等价、且为超集），触发条件 = 意图边沿（focusBlockId 较上轮 updateUIView 所见值变化，协调器 lastFocusIntent 账）∨ pendingCaretOffset 在位；投递后同拍更新意图账，防后续渲染轮把用户手移光标拽回（意图按值只投一次、新值再投）。单块面同形洞直读在位（BlockTextView 两面同构），本线无失败证据、不动，登记为观察项（见 §五）。

## 三、落码账（逐件，整替/单点化、无消费方补丁）

- **F-1**（MomentEditorRunLayout.swift / MomentEditorRunMap.swift / MomentEditorRunRow.swift）：presentFromModel 在 captureAnchorRun 后、reloadRun 前调新增 `resolveMembersFromModel()`——锚 = parent.blocks 首个存活块；顶层经 RunFormation.units 取含锚 .run 单元、列表经新增 `RunFormation.listSlices(host:)` 取含锚切片；成员集变化才回填 parent.blocks 并记 `EDIT run members resolve a->b`。RunRow.listPieces 整替为消费 listSlices 的呈现拼装（切片规则单点化、旧内联分组删除）。presentFromModel 头注同步。deliverFocusCaret 不动（新 runMap 上同拍命中新段、第二环闭合）。
- **F-2**（MomentEditorHashtag.swift / MomentEditorInline.swift / MomentEditorRunCoordinator.swift）：HashtagPillPaint.refresh(range:) 增 `forming: Bool = true`（false 时 want 恒空、清旧不涂新）；InlineDerive.repaint 增 `formPills: Bool = true` 透传；RunCoordinator.textViewDidChange 主拍改传 `formPills: !tv.isFirstResponder`。提交拍（commit-form）逐字未动（契约成形面，见故障清单改判注）。updateUIView 非编辑态 repaint 与单块面两面未动。
- **F-3**（MomentTokens.swift / MomentEditorHashtag.swift）：新增 `glassControlBorderUI`（浅黑 0.20 / 暗白 0.24，逐值对 tokens.css:64/301）；drawPills 描边改消费该令牌；横向 pad 改 7pt 定值；高改 `min(段矩形高， segFont.lineHeight)` 派生（segFont = 标记段字体、替 fontSize 中间量）；旧 0.34/1.62 串值与 glassBorderUI 消费清零。字号/字色/底色/圆角未动；`#` 保留（Web 锁定形态，见 §五上呈项）。
- **F-4**（MomentEditorRunLayout.swift）：layoutEdgeSubviews 待办支：钮 y 改 `centerY − 22`，centerY = `segmentFrames[b.id]?.midY ?? (box.top + box.height / 2)`；旧顶锚式整段删除。callout 支未动。
- **F-5**（MomentEditorRunRow.swift）：快照 Image 的 LiftFrame 由 `.overlay` 改 `.background`（与 BlockRow 同形态），余链（resizable/frame/scale/offset）未动。
- **F-6**（MomentEditorRunCoordinator.swift / MomentEditorRunLayout.swift / MomentEditorRunView.swift）：RunCoordinator 增 `lastFocusIntent` 意图账；deliverFocusCaret 去 private（消费面二处同语义）；RunView.updateUIView 已持焦内联投递面整段删除、整替为边沿消费面（`lastFocusIntent != fid || pendingCaretOffset != nil` → `coord.deliverFocusCaret(tv)`，同拍回写意图账）。

## 四、断言处置账（R51）

- **新增 [251] 组**（verify_ios.d/11-g200-g217.sh 尾）：RD251-1..6 六件机制锁 + 负对照（成员解析先于重建 / 切片单点 + RunRow 旧分组零残留 / forming 开关 + 主拍抑制 + commit-form 记名不变 / 新令牌逐值 + 旧串值零残留 / 段帧对中 + 旧顶锚式零残留 / 玻璃板背景层 + 旧覆盖挂法零残留 / 意图账 + 站立消费 + 投递体恰一处 + 旧内联面指纹零残留）。本机静态段实跑：**RD251 全绿**。
- **改判 HT236-5**（同批）：token-use 期望随 F-3 改判 glassControlBorderUI、旧 glassBorderUI 入负对照，注血统（旧锁把异令牌串用钉成期望值）。
- **代处置 RD250-1**（同批，跨线）：接线清单摘除 `reason: "smart"` 一项——双态线 smart prefix 整替退役时漏改（基点 370ee693 已零残留、双态报告退役账在案），[250] echo 行注改判血统。本线静态段对照实证：基点红集 5 项含此红、本线清后 4 项。
- **DiagCoverage 补登**：editor 条目 decision 集增 `EDIT run members resolve`、decisionNote 补 F-1 判读法。
- **静态段全量对照**（本机 verify_ios_static.sh，基点 worktree vs 本线）：基点红 = {AX218, FR191-1, RA190-5, RD250, SZ216}；本线红 = {AX218, FR191-1, RA190-5, SZ216}——**零新红、净清一红**。余 4 红全为基点既有、非本线面：AX218（MomentEditorMenus/MomentMdBlockViews/MomentMathViews）、FR191-1、RA190-5、**SZ216 体量锁（MomentEditorModel.swift 1009 行 / MomentEditorModelSlash.swift 1093 行超 1000 上限——双态线 forge 落码后未拆分，归双态线尾巴、组版前须由主线处置，否则合流门红）**。
- **真编译**：改动 9 文件（Tokens/Hashtag/Inline/RunCoordinator/RunMap/RunRow/RunLayout/RunView/DiagCoverage）以 build-app2.sh 同款参数（swift-frontend、-primary-file 逐个、全模块文件同批）逐个 primary 真编译——**全零 error**（RunCoordinator/RunRow 各有既有 warning 各一：301 行 unused ed、onChange 弃用形，非本线引入）。改动文件行数全 ≤1000（最大 MomentTokens 991）。

## 五、四维交代

- **实时性**：F-1 使 op 呈现与模型变更同拍收敛（不再等 SwiftUI 重演算轮）；F-6 使落焦意图在下一 updateUIView 轮边沿即达（桥 focusBlock 的轮询窗内收敛）；F-2 抑制面为 didChange 同拍属性写、无延迟面。
- **准确性**：呈现成员集以模型真值为唯一源（F-1 解析单点、签名同拍落新值）；胶囊几何逐值对 Web 锁定值（F-3）；待办钮以文本帧真值为锚（F-4）；解析/投递/成形分工皆有 Diag 决策行（members resolve / commit-form / derive 分账不变）。
- **完整性**：删块不再被陈旧成员复活（F-1 双向陈旧同治）；切片规则单点化后呈现面与呈现单点成员集恒一致（F-1）；编辑中标记清除走 refresh 同路收敛、不留半段残留（F-2 的扩界逻辑未动）；退役形态 grep 零残留（旧内联投递面/旧切片分组/旧胶囊串值/顶锚式，RD251 负对照锁）。
- **可靠性**：成员解析失败（游程解散）维持现成员收敛、不崩不空转；待办钮段帧缺失回落段盒中心（确定性回落）；落焦投递按意图值只投一次（lastFocusIntent 账）防拽回竞态；组字中 present 仍 deferred + 收敛网未动。
- **观察项（未落码、登记）**：① 单块面（BlockTextView）focusBlockId-only 意图在已持焦时同形无消费方——直读在位但本线无失败证据（其现实生产者 insertPastedImage 的落焦目标恒非当前持焦视图、认领面覆盖），按「定因未 proven（无失败面）不落码」不动，候后续景证再并。② `#` 呈现口径：Web 锁定保留 `#`（core 测试逐字锁），用户 17:58 实报以「`#` 原样保留」为异常——与设计真值冲突，**请主线/用户裁决**：若改判编辑面剥 `#`，须 Web 同步改判（core inline_editor + .mn-tag 呈现 + 双端断言），不在本线单边动。

## 六、装机判读清单（组版 0.9.122 后逐件对账）

1. **回车（F-1）**：普通段落中段回车——Diag 序：`EDIT split …` → `EDIT run members resolve 1->2` → `EDIT run present split members=2`；目检：新段出现、光标落新段段首、续打字入新段。桥景 enter_split 复跑 step 3 须过（joined = head\ntail 分段形、caret = 尾段首）。
2. **hashtag 编辑中字面（F-2）**：编辑块内直打 `#文字`——回车前目检无胶囊、Diag 无该块 derive 成形行（pills 分账 n=0 或无行）；回车后源块成胶囊（`EDIT hashtag form` / present 同拍）；IME 组字提交 `#标签` 仍成形 + `EDIT hashtag commit-form` 行在位（step 7 契约）。桥景 hashtag_pill_roundtrip 全步复跑须过。
3. **胶囊样式（F-3）**：与 Web 同文对照截图——横向内距 7pt（字与边框间隙均匀）、胶囊高 ≈ 字体行盒（上下留白较 121 明显收紧）、描边较 121 略深（0.20/0.24）；`#` 仍在胶囊内（待裁决项、非缺陷判读）。
4. **待办对齐（F-4）**：单行待办——勾选钮中心与文本行中心同高（目检 + 桥量测：钮帧 midY − 段帧 midY ≈ 0）；多行待办钮居全段中心（与单块面同口径）。
5. **拾起浮层（F-5）**：长按拾起文字段拖动——浮层文字清晰无玻璃罩感（字形之上无面纱层）、原位被页面底覆盖、兄弟让位如旧；Diag `EDIT drag snap ok=1` + px 达量不变。
6. **焦点仲裁（F-6）**：桥景 editor_selection_crossline 复跑 step 8 须过（editing_moved_away ∧ run_longpress_vetoed_on_blur ∧ veto 记行 editing=0 allow=0）；手验：编辑中点另一段落焦后，原段长按走拾起（不入选区）、新段长按入选区。
