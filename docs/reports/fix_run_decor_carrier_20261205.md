# 0.9.121 呈现层三残件 + 编辑核心操作普查 + 双态模型设计（fix/run-decor-carrier-20261205）

> 状态：证据层历史记录——本报告为 121 线的工作账与设计账；双态模型设计（§五）候主线过目后落码，落码账以 §七为准。
> 结论状态：现行

基点：release/0.9.120 @ 78f636c6。范围（按派单序）：核心操作全普查（用户 16:34 实报回车不换行、斜杠类型转换大半失效）→ 补丁层普查（用户 16:36）→ 原三残件（胶囊承载 / 已办灰 / 拾起快照）；斜杠/MD 面修复目标于 16:43 改判为双态模型（设计先行，§五），行内公式 16:47 并入同规（§5.9），旧断言全面替换口径见 §六（16:45 补令）。

---

## 一、通读账（DEVELOPMENT 红线对表）

本线动手前全量通读的编辑层文件（行数以现行树为准）：

| 文件 | 读法 | 在本线的角色 |
|---|---|---|
| MomentEditorRunCoordinator.swift（948） | 全读 | 游程 shouldChange 分诊 / enterDispatch / replaceRunSpan / didChange 同步 |
| MomentEditorRunKeys.swift | 全读 | 硬件按键面（回车执行斜杠 / B-05 前删 / 边缘方向键） |
| MomentEditorRunView.swift | 全读 | RunTextView + signature() + updateUIView 重载门 + reloadRun |
| MomentEditorRunLayout.swift | 全读 | 布局面 / refreshTodoPresentation（splice）/ snapshot（drawHierarchy）/ 缘饰池 |
| MomentEditorRunMap.swift | 全读 | RunMap 换算单点 / RunStyle / RunFormation 分型与行键 |
| MomentEditorRunRow.swift | 全读 | 行外壳（只观察 editor）/ captureSnapshot 记行 |
| MomentEditorRunDecor.swift | 全读 | RunLayoutDelegate 工厂 + RunDecorFragment 面饰绘制本体 |
| MomentEditorHashtag.swift | 全读 | HashtagPillPaint 涂装 / HashtagPillLayoutFragment 胶囊绘制 / 单块面工厂 |
| MomentEditorInline.swift | 全读 | InlineDerive 派生单点（build / applyDoneStyle / repaint） |
| MomentEditorTextCoordinator.swift | 全读 | 单块面 shouldChange（与游程面逐支同构） |
| MomentEditorTextView.swift | 全读 | EditorTextView（pressesBegan / shiftHeld / runCoordinator 弱引用） |
| MomentEditorText.swift | 关键段全读 | BlockTextView.reloadContent + updateUIView 门（lastTypeKey/lastVersion）/ baseColorUI |
| MomentEditorModelSlash.swift（934） | 全读 | updateSlash / applySlash / applyInlineSlash / applyLink / headingEnter |
| MomentEditorModelSlashCmds.swift（208） | 全读 | 25 项命令表 / 行序 / 过滤 |
| MomentEditorModelBlocks.swift（899） | 全读 | convertNodeType / splitBlock / merge* / insertLines / exit* / toggleTodoChecked |
| MomentEditorModelMd.swift（292） | 全读 | mdKind/mdBlocks 缓存 / beginMdEdit / materializeMdTrails |
| MomentMdViews.swift | 关键段全读 | MdTextGroupView 承载 / MdDisplayRegistry / swap 单点 |
| MomentEditorModelNav.swift | 关键段全读 | slashApplySelected / tvForBlock 注册表 |
| MomentEditorMenus.swift | 关键段全读 | 斜杠面板行（Button → applySlash 直调） |
| MomentEditorViewContent.swift | 全读 | rowUnits 装配（ForEach 键 = RunFormation.Unit.key） |
| MomentLibraryTypes.swift | 关键段全读 | BlockState（type/level 计算属性、@Published 集、md 缓存失效单点） |
| MomentDiagCoverage.swift | editor 条目全读 | 呈现链 anchors/decision 登记 |
| verify_ios.d/11-g200-g217.sh | [248]/[249] 全读 | 静态锁面（RD249-1 锁 splice 形态、RD249-8 锁 drawHierarchy） |
| SDK 头 NSTextLayoutManager.h | 契约段全读 | 工厂委托协议签名（§二 F-1 的定案证据） |

原设计意图（读后归纳）：游程架构（119 重构）的分工是「原生文本视图管编辑、模型 op 管结构、签名门管呈现收敛」——结构 op 只改模型，视图靠 SwiftUI 重演算 → updateUIView 签名门 → reloadRun 收敛。本线的三残件与两核心故障，全部落在这个「呈现收敛」假设的不同断面上（§二逐件定界）。

---

## 二、代码层故障清单（R50：先定因、后落码；逐件给文件/行号级证据）

### F-1 胶囊/面饰工厂真机零调用 —— **代码层 proven（定案）**

**断点行**：两处工厂方法的签名与框架契约不符，协议方法永不被派发：

- `MomentEditorRunDecor.swift` RunLayoutDelegate：

```swift
func textLayoutManager(
    _ textLayoutManager: NSTextLayoutManager,
    textLayoutFragmentFor location: NSTextLocation
) -> NSTextLayoutFragment
```

- `MomentEditorHashtag.swift` HashtagPillLayoutDelegate：同形两参法。

**契约原文**（本机 SDK `~/ios-native/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/NSTextLayoutManager.h:346`）：

```objc
- (NSTextLayoutFragment *)textLayoutManager:(NSTextLayoutManager *)textLayoutManager
    textLayoutFragmentForLocation:(id <NSTextLocation>)location
    inTextElement:(NSTextElement *)textElement;
```

即 Swift 形为 `textLayoutManager(_:textLayoutFragmentFor:in:) -> NSTextLayoutFragment`（三参；头文件返回无 _Nullable 标注、Swift 导入为非可空——落码首轮误写可空返回，primary 真编译即以 optionality mismatch 报错，此为契约确切形的编译级旁证）。仓内两参法的选择子是 `textLayoutManager:textLayoutFragmentForLocation:`——**与协议选择子不是同一个方法**。NSTextLayoutManagerDelegate 的工厂法是 ObjC 可选协议方法：签名近似不构成 witness、编译不报错；布局管理器按确切选择子查委托，查不到即恒用系统默认片段类。由此链式定案：

1. 注册点本身在位且无误：RunTextView.makeUIView 里 `lm.delegate = coord.layoutDelegate`（MomentEditorRunView.swift:66-72，`EDIT hashtag layout delegate=1` 真机在位与此一致——它只证赋值动作）；单块面 HashtagPillLayout.install 同理（MomentEditorHashtag.swift 尾段）。
2. run view 用 UITextView 自带 TK2 栈（EditorTextView 无自建 NSTextContentStorage / 无 init 覆写，MomentEditorTextView.swift 全文可证）——栈归属不是断点。
3. 两委托体内的 `enumerateTextElements(from:)` 自行取 element 的代码，是在「拿不到 in 参数」下的绕行——参数本应由协议直接喂入，绕行代码的存在本身即签名错位的旁证。
4. 真机三行全零（`EDIT run frag` / `EDIT hashtag pilldraw` / `EDIT run decor draw`，120 装机 + 桥侧 Diag 合证）与本定因逐项吻合：工厂不达 → 片段恒默认类 → drawDecor/drawPills 永不执行（绘制本体代码本身经通读无误，属未达而非画错）。

**修法**：两委托改契约确切签名（`in textElement:` 入参直用、非可空返回、删 enumerate 绕行）。此为候选 (a)「TK2 正规 delegate 链修通」——注册点与系统调用条件至此逐项对齐完毕（任务书对 (a) 的举证要求已满）。旧两参法整段退役（grep 零残留入 [250] 锁）。绘制记行（factory/pilldraw/decor draw）保留原位：签名修通后三行首达即装机可对账；若装机三行仍零，则定因需上修为平台面问题、改走候选 (b) 覆盖层——判读法在 §九预置。

### F-2 已办不变灰 —— **派生与 splice 算法 proven 无误；丢失环在本仓代码外（明示不可判环）**

逐行证据：

1. **派生含灰（proven）**：InlineDerive.build（MomentEditorInline.swift:35-81）尾段调 applyDoneStyle（同文件:89-99）：对 checked todo 全程 `addAttribute(.strikethroughStyle, 1)` + `addAttribute(.foregroundColor, T.doneTextUI)`，调用序在 HashtagPillPaint.apply 之后 → built 必含灰。色值逐值有别：doneTextUI 浅 0x626267 / 深 0xB4B4B9（MomentTokens.swift:386），基准色 textMainUI 浅 0x1A1A1A / 深 0xFFFFFF（同文件:319），肉眼必可辨。baseColorUI（MomentEditorText.swift:183）对 todo 恒回 textMainUI、与 checked 无关，是基准色单点、非覆写者。
2. **splice 机械无误（proven）**：refreshTodoPresentation（MomentEditorRunLayout.swift:297 起）先清 displayKeys 11 键（含 .foregroundColor，同文件约 :274）再 `built.enumerateAttributes` 逐 run `setAttributes` 写回。本机以等价 harness（真实属性键、令牌色值）实跑「清键→枚举→setAttributes」：fg 与 strike 双双存活——算法在 Foundation 语义下不丢色。
3. **无第二写入者（proven）**：RunRow 只 `@ObservedObject var editor`（MomentEditorRunRow.swift:31），不观察单个 BlockState → toggle 后 RunTextView.updateUIView 不因 checked 变更而运行（其尾段非编辑态 repaint 对无标记段返回 nil、且属性编辑不触发 didChange）。桥侧实证（120 线查账）：toggle 后 `EDIT hashtag pills` 无行、`EDIT hashtag form` 只有他块——splice 是 toggle 后唯一写入者。BlockState.checked 为 @Published 存储属性（MomentLibraryTypes.swift:13），toggleTodoChecked（MomentEditorModelBlocks.swift:135 起）先翻转再调 refresh，无读值时序差。
4. **不可判环（明示）**：splice 的 `storage.endEditing()` 之后、到 NSTextLayoutManager 绘制字形之前，UITextView 自有 TK2 内容存储对 setAttributes 写入属性的内部处理——框架私有、本仓代码不可见。此环代码层不可判，按 R50 口径归装机记行二分：本线在 present 路径加回读断言（§七）——splice 退役后改为整串重建 + 同拍回读段首字属性（fg 解析值 + strike 在位）记入 present 行，二分「存储吞色 vs 绘制层」。

**修法（形态约束：派生单点产出、非消费面覆写）**：splice 属性拼回路整段退役；toggle 呈现改走 §七的呈现单点（整游程重建，built 经 attributedText 整串赋值落位——与初载同原语、该原语下删除线与全部属性在真机均有在位实证）。done 灰仍只由 InlineDerive.applyDoneStyle 一处产出，零消费面补色。

### F-3 拾起快照无字 —— **代码层 proven**

现行捕获（MomentEditorRunLayout.swift 文件尾 RunCoordinator.snapshot）：`UIGraphicsImageRenderer` + `translateBy(-minX,-minY)` + `tv.drawHierarchy(in: tv.bounds, afterScreenUpdates: true)`。drawHierarchy 与前任 layer.render 同类：只重放图层已提交内容、不调用 NSTextLayoutFragment.draw；TK2 字形只存在于片段 draw 调用中 → 尺寸对（box/img 等值，120 记行在位）、内容恒空。消费面 RunRow.captureSnapshot（MomentEditorRunRow.swift:280 起）以「取到图」记 `ok=1`——假成功即此行（无内容判据）。

**修法（捕获原语整替，非给 drawHierarchy 加预热/重试）**：枚举与段盒相交的默认布局片段、逐个 `fragment.draw(at:in:)` 直渲进图像上下文（默认片段可达性由 computeSegmentFrames 的同路枚举在真机 proven——段帧量得到、拖拽/待办钮都靠段盒运转）；缘饰子视图（勾选钮/提示标题/装饰）以 layer.render 分层合成（层序：面饰 → 片段字形 → 缘饰钮）。snap 记行加内容断言：采样非透明像素计数 px，px > 阈值才 ok=1、否则 ok=0 why=blank（R51 锁此记行形态入 [250]）。

### F-4 核心操作（回车拆段 / 斜杠类型转换）呈现不达 —— **模型与门逻辑 proven 无误；断点在「重演算是否被触发」一环，代码层定界如下**

逐环证据（两面同构，游程面为主）：

1. **分发无误**：软件键盘回车 → RunCoordinator.shouldChangeTextIn（MomentEditorRunCoordinator.swift:155 起）`\n` 支 → enterDispatch（:288 起）支序：斜杠执行 → Shift 软换行 → heading/callout headingEnter → 空 todo/quote exitEmptyBlock → splitBlock → 空项 exitListItem → insertLines；跨段回车经 replaceRunSpan 收敛接合点再分发。单块面 TextCoordinator.shouldChangeTextIn（MomentEditorTextCoordinator.swift:165 起）逐支同构。硬件回车经 RunKeys（slashBlockId 在位时 slashApplySelected）。shiftHeld 只由硬件 presses 喂（MomentEditorTextView.swift:83/142/180/188），软件键盘不置位——软换行支不误吞真机回车。
2. **模型 op 无误**：splitBlock（MomentEditorModelBlocks.swift:430 起）留 before / 新块承 after / blocks.insert / focusBlockId = 新块 / `EDIT split` 记行；applySlash 的 convert 路（MomentEditorModelSlash.swift:694 起）convertNodeType（MomentEditorModelBlocks.swift:41 起）+ nodeVersion 自增 + `EDIT slash <act>` 记行。BlockState.type/level 为 node 计算属性（MomentLibraryTypes.swift:99/160），转换即时可见；Marks.baseFont 按 type 分档（MomentMarks.swift:40 起，heading 28/23/20 粗体）——派生认新类型无误。
3. **签名门逻辑无误（静态）**：signature() 含 id|type|level|nodeVersion|checked（MomentEditorRunView.swift:115-121）；门条件 `(contentMismatch || sigChanged || epochChanged) && markedTextRange == nil && (!isFirstResponder || sigChanged)`（同文件:266 起）——持焦 + 签名变也放行重建；120 的「签名不预消费」修复在位（只在重建已落/内容无异两态消费）。
4. **断点定界**：op 只改模型；视图收敛的唯一桥是「SwiftUI 重演算 → RunRow body → RunTextView.updateUIView → 门」。此桥有两处先天弱点（代码事实）：
   - **观察面分叉**：BlockRow 同时 `@ObservedObject var block`（MomentEditorBlockRow.swift:99）——单块面行直接观察块本体，块级 @Published（text/nodeVersion）一变行即重演算；RunRow 只观察 editor（MomentEditorRunRow.swift:31），成员块的 nodeVersion/text/checked 变更**不经任何 @Published 直达行**，只能靠 op 顺带触碰的 editor 级发布（blocks 数组增删、focusBlockId/slashBlockId 赋值）捎带触发——捎带是否成行，取决于变更发生的调用栈（UITextViewDelegate 回调内 / 面板 Button 动作内）与宿主重演算时序，本仓代码不可判。
   - **门正向路径无记行**：重载门全仓只有 skip 记行（`EDIT run reload-skip`），reloadRun 真触发无专行（仅 hashtag form 变化时间接可见）——红线 9 的决策覆盖在此独缺正向账，断点在真机不可直读（120 线 toggle 故障只能靠「present 行缺失」反推，正是此缺口）。
   - **旁证（同仓内对照）**：120 线为 toggle 单独建了 refreshTodoPresentation 直达路，其文件头注自承「旧面唯一刷新路 = SwiftUI 重演算 → updateUIView 签名门 → 整游程重建，任一环吞变更即呈现冻结」——同一条桥，toggle 已被迫绕行且绕行后真机达位（勾钮回位/删除线在位，120 装机实报）；回车与斜杠转换无直达路、仍全量依赖该桥，与用户 16:34 实报的失效面逐项吻合（能达位的都是有直达路或原生路的操作：打字 = 原生 + didChange 直同步、卡片块 = 行形成变化经 makeUIView 新建、行内公式 = 文本变更经 didChange 链）。
5. **不可判环（明示）**：op 调用栈内发生的 EditorModel 发布，在真机宿主（EditorTransitionHost 的 UIHostingController）上是否、以及何时驱动到 RunRow 的 updateUIView——平台时序、本仓代码不可见。修法不依赖此环（下条）。

**修法（呈现机制整替，非门上加谓词）**：游程呈现收敛改为 **op 驱动直达单点**——RunCoordinator 增 `presentFromModel(reason:)`（锚捕获 → reloadRun → 签名同步 → 锚还原 → 按 focus 意图投递落点 → `EDIT run present <reason>` 记行），EditorModel 增唯一转接 `presentRun(anchorId:reason:)`（经 tvForBlock + tv.runCoordinator，与 toggleTodoChecked 现行直达同路）。全部游程面结构/状态 op 在其既有收口点（focus 意图已置、scheduleSave 同点）调本点：splitBlock / insertLines / mergeBlockBackward / mergeBlockForward / mergeListItem* / exitEmptyBlock / headingEnter / exitListItem / replaceRunSpan（协调器内直调）/ toggleTodoChecked（代 splice）。updateUIView 签名门降为「非 op 变更的收敛网」（撤销整表恢复 / 字体代次 / 外部变更）且改走同一 presentFromModel 执行体（执行体只剩一处），正向触发补记行后其真机行为可稽。行形成变化（成员出/入游程）的 op 仍走 SwiftUI 行重建 + makeUIView（真机 proven 达位，卡片块即此路）——分工按「行形成是否变化」划界、非双机制并存。

### F-5 桥景断言层缺口 —— **代码层 proven（验证面故障）**

slash_menu_flow（MomentBridgeUITestSlash.swift）执行段只断言模型态（`after?.type == "todo"`、token 剥净、面板关、Diag 行在位），**不断言呈现态**（视图串属性/段字体/行形成）——模型绿、呈现红时该景恒绿。回车拆段无专景（enter_split 不存在）。此即 120 两核心故障漏过 E2E 的验证面根因（用户 16:36 定性一致）。处置见 §六（场景按新口径重写 + 呈现层断言 + enter_split 新建）。

---

## 三、核心操作普查账（逐项：路由 → 代码判定）

凡例：= 代码通读无误且呈现有直达/原生路；= 模型/分发无误、呈现收敛断在 F-4 的桥；= 16:43 双态模型接管（§五），旧行为不再修。

| # | 操作 | 路由（文件:行） | 判定 |
|---|---|---|---|
| 1 | 普通段落回车拆段 | RunCoord.shouldChange \n 支 → enterDispatch → splitBlock（RunCoordinator:169/345、ModelBlocks:430） | F-4；修法 = presentFromModel 直达（§七）。双态模型下普通段落回车语义不变（五核心交互之一） |
| 2 | 标题/标注回车（不拆、后插空段） | enterDispatch → headingEnter（ModelSlash:920） | 同 #1（新段落行形成变化部分走行重建、源块面走门）→ 直达同批覆盖 |
| 3 | 空待办/空引用回车退出型 | enterDispatch → exitEmptyBlock（ModelBlocks:501） | 同 #1 → 直达覆盖 |
| 4 | 非空待办回车续项 | splitBlock（新块 type=todo、attrs checked=false，ModelBlocks:466-473） | 同 #1；注：双态模型下「待办」作为 MD 语法项的后续形态见 §五（既有 typed 待办的回车续项不在改判面） |
| 5 | 列表项回车续项 | enterDispatch（listHost≠nil）→ insertLines(listParent:)（ModelBlocks:758） | 同 #1 → 直达覆盖（锚 = 宿主列表） |
| 6 | 空列表项回车退出列表 | enterDispatch → exitListItem（ModelBlocks:846，列表劈开 + start 传递） | 同 #1 → 直达覆盖 + 行形成重建 |
| 7 | 跨段选择 + 回车 | replaceRunSpan 收敛接合点 → enterDispatch(caretChar:)（RunCoordinator:175/323） | 同 #1 → 协调器内直调 presentFromModel |
| 8 | 多行粘贴 | insertLines / replaceRunSpan 多行支 | 同 #7 |
| 9 | 段首 Backspace 并块（游程内分隔符形态 + 游程首 (0,0) 形态） | shouldChange 删除支（RunCoordinator:196/217）→ mergeBlockBackward / mergeListItemBackward | 同 #1 → 直达覆盖 |
| 10 | 段尾 Delete 并块（分隔符形态 + 游程末 (len,0) 形态 + 硬件 Delete 键 B-05） | shouldChange 删除支（RunCoordinator:238/262）/ RunKeys:70 → mergeForwardFromKey → mergeBlockForward / mergeListItemForward | 同 #1 → 直达覆盖 |
| 11 | 单块面（codeBlock/MD 段）回车/退格/前删 | TextCoordinator.shouldChange（TextCoordinator:165 起）逐支同构 | 分发/模型；呈现走 BlockTextView 门——BlockRow 直观察 block（F-4 对照面），触发强于游程面；本线不动其门，MD 段回车语义由 §五改判（编辑态回车 = 生效） |
| 12 | 斜杠触发/过滤/导航 | updateSlash（ModelSlash:14）/ SlashCmds.rows（ModelSlashCmds:106）/ slashMoveSel（ModelNav:10） | （用户实报面板可开可选中，与此一致） |
| 13 | 斜杠·行内命令（bold/italic/code/strike/highlight/hashtag/link） | applySlash → applyInlineSlash（ModelSlash:567/460） | 模型；呈现经 didChange/重演算混合路——双态模型下行内命令（除公式）不入块态机（§5.1），呈现随 §七直达面受益（锚 = 目标块） |
| 14 | 斜杠·行内公式 | applyInlineSlash mathInline 支（字面 $ 包裹/$x$ 占位） | 且用户实报可用；16:47 并入双态（§5.9）——交互归一、实现复用 |
| 15 | 斜杠·卡片块（image/gallery/imgTextCard/imageTextRow/musicCard） | applySlash 卡片支（ModelSlash:800 起） | （行形成变化 → 行重建达位，用户实报可用）；双态豁免（16:47 口径） |
| 16 | 斜杠·类型转换诸项（heading1-3/paragraph/quote/todo/callout/codeBlock/divider/bulletList/numberList/mathBlock） | applySlash → convert/convertNodeType（ModelSlash:694、ModelBlocks:41） | 模型、呈现（F-4）；**修复目标改判**：16:43 起不再修旧转换呈现，整面按 §五双态模型重写（旧 convert 路的处置见 §5.7） |
| 17 | 智能前缀（打字 `# ` 等自动转类型） | convertSmartPrefix / applySmartPrefixIfNeeded（ModelBlocks:157 起 + 各 op 尾扫） | 模型；与双态模型的关系为 §5.8 待裁点（建议随双态统一退役类型转换形态） |
| 18 | 待办勾选 | toggleTodoChecked（ModelBlocks:135）→ refreshTodoPresentation | 呈现链见 F-2；本线以呈现单点代 splice（§七） |
| 19 | 撤销/重做 | applySnapshot 整表换实例 | 呈现走签名门收敛网（§七保留面）；实例换代后协调器 parent 由 updateUIView 保鲜（RunView:236）——此面恰是门的正当职责，保留并补正向记行 |

---

## 四、补丁层普查表（编辑层叠加机制逐项 + 处置）

准绳：同一职责只许一个机制；后加谓词/门挡在旧机制前、双路并存、旧路退役未净、派生多点重复计算——逐项给处置（整替为单点 / 删旧路 / 保留并举证非补丁）。

| # | 叠加形态 | 证据 | 处置 |
|---|---|---|---|
| P-1 | **游程重建执行体三处内联分叉**：updateUIView 门内联（锚捕获+reloadRun+签名落账）、didEndEditing 内联（reloadRun+手工签名同步，RunCoordinator:139）、makeUIView 内联（reloadRun+签名直置，RunView:72） | RunView updateUIView / RunCoordinator textViewDidEndEditing / RunView makeUIView | **整替为单点**：执行体收口 RunCoordinator.presentFromModel，三面只决定「何时调」；本线落码（§七） |
| P-2 | **toggle 呈现 splice 旁路**：为单个 op 在消费面（布局面）另建属性拼回机制，与 reloadRun 并存；且其文件头注自承是绕行而非修桥 | RunLayout.refreshTodoPresentation + displayKeys（RunLayout:274/297） | **删旧路**：整段退役，toggle 归 presentFromModel（与 F-2 合流，本线落码） |
| P-3 | **片段工厂双委托 + 死签名**：两委托同职责（片段供给）、同错签名、同带 enumerate 绕行；且单块面 install 的「委托位空才装」守卫与游程面直赋值两式并存 | RunDecor.RunLayoutDelegate / Hashtag.HashtagPillLayoutDelegate + HashtagPillLayout.install | **整替为单点**：两委托同改契约签名（F-1），绕行删净；install 守卫保留（防覆盖 UIKit 委托位的防御、非机制分叉——举证：其语义是「不抢占」而非第二条绘制路） |
| P-4 | **派生重涂多触发面**：InlineDerive.repaint 被 didChange / updateUIView 非编辑态 / 组字提交拍三处调用；单块面另有 HashtagPillPaint.refresh 在 didChange 提交拍 | RunCoordinator textViewDidChange / RunView updateUIView 尾段 / TextCoordinator textViewDidChange 尾段 | **保留并举证非补丁**：执行体单一（repaint 本体一处、refresh 与之同口径收敛同一派生真值），三触发面是不同事件面（键入/失焦收敛/组字提交）的覆盖分工、无第二实现；风险登记：触发面增减须三面同查（已注 DiagCoverage） |
| P-5 | **lineIndex 双实现**：偏移→视觉行序在两协调器各一份就地实现（TextCoordinator 版带 ensureLayout、RunCoordinator 版增量枚举——120 已改判一面、另一面未跟） | TextCoordinator.lineIndex / RunCoordinator.lineIndex | **收敛单点（登记，本线不落）**：抽 NSTextLayoutManager 共享扩展两面共用；本线不动（与三残件/核心故障无涉、避免扩大改动面），归后续清理批；差异（ensureLayout 有无）随收敛一并定版 |
| P-6 | **shouldChange 双面分发逐支同构**：回车/并块支序在 RunCoordinator 与 TextCoordinator 各一份 | 两文件 shouldChangeTextIn | **保留并举证非补丁**：坐标系与承载不同（游程串 vs 单块串）使分发面必须分立；结构 op 本体是单点（EditorModel 各 op 只一份），分发支序由 [248] 与本报告 §三普查表对锁；风险登记：支序变更须两面同改（DiagCoverage 已注） |
| P-7 | **锚捕获/还原只在 RunTextView 私有**：captureAnchor/restoreAnchor 为结构体私有法，op 直达路无从复用、易诱第二份实现 | RunView: captureAnchor/restoreAnchor | **整替为单点**：随 P-1 下沉协调器，结构体私有本删净（本线落码） |
| P-8 | **快照捕获原语两代补丁史**：layer.render（119 前）→ drawHierarchy（120「换原语」仍同类重放）——同职责连换两代仍不达 | RunLayout.snapshot 沿革注 | **整替**：片段直绘（F-3，本线落码）；[249] RD249-8 的 drawHierarchy 锁同批改判（§六） |
| P-9 | **mdKind 缓存失效隐患（已登记未清）**：stripMdLineRuns 注自承缓存面「只清 blocks 不复位 done」隐患——现行 mdKind 已有 invalidateMdCache 单点（LibraryTypes:89），该注所指为旧形态残留注记还是现行面，须复核 | ModelSlash stripMdLineRuns 注 / BlockState.invalidateMdCache | **保留 + 复核登记**：双态模型落码批（§五）必经 mdKind/mdBlocks，本批内复核并销注或立修；本线不落 |
| P-10 | **聚焦认领多触发面**：attemptInitialClaim / attemptPendingFocusClaim / consumeFocusRequest / 已持焦落点投递 | RunView 后半 / Text.swift 同构面 | **保留并举证非补丁**：执行体单一（deliverCaret / consumeFocusRequest 本体各一处），多面是因果事件分工（入窗/更新轮/请求置位），历史上每面都有真机断点账（0.9.48/0.9.92/0.9.115），属覆盖而非叠加 |
| P-11 | **签名门 skip 留重试机制（120 新加层）**：reloadSkipSig + 签名不预消费——在门前加的留账层 | RunView updateUIView / RunCoordinator:88 | **随 P-1 收编**：op 面不再经门后，此层只剩收敛网职责；保留其「不预消费」不变量（收敛网的正确性所系），记行并入 present 账（本线落码时对齐） |
| P-12 | **场景断言只达模型层**（验证面叠加债）：slash_menu_flow 等以模型态断言冒充功能断言 | MomentBridgeUITestSlash.swift 执行段 | **整替**：§六场景重写（呈现层断言 + 状态机断言），旧步序不保留双套 |
| P-13 | **smart prefix 类型转换与 MD 分类双轨**：打字 `# ` 经 convertSmartPrefix 转 typed heading（出 MD 世界），手打 MD 文本又经 mdKind 入 MD 世界——同一「# 标题」意图两套落盘形态 | ModelBlocks:157 起 / ModelMd.mdKind | **待裁**（§5.8）：建议双态批内统一为 MD 形态（退役 smart prefix 的类型转换、保留其识别），候主线裁定 |

---

## 五、双态模型设计账（16:43 定案 + 16:47 公式并入；本节候主线过目后落码）

### 5.1 范围

- **入模型**：斜杠块级 MD 语法项——heading1/2/3、quote、todo、bulletList、numberList、callout、codeBlock、mathBlock、divider；以及正文手打形成的 MD 段落（现行 mdKind 面，状态机与之合一）。
- **并入**：行内公式（mathInline，§5.9）——宿主段落随段落状态机、公式段自身同规双态。
- **豁免**：卡片块（image/gallery/imgTextCard/imageTextRow/musicCard，维持现行插入即成块行为）。
- **不入块态机**：其余行内命令（bold/italic/code/strikethrough/highlight/hashtag/link）——无块可态，维持现行就地标记；paragraph 命令——退化为「回普通段落」（剥离既有骨架前缀、回游程面，无骨架即无双态）。

### 5.2 状态机（单点派生、无新存储态）

块的态**不落盘、不设新字段**，由现行三单点派生（与 BlockRow.mdBranch 现行口径逐项同构，本设计只把适用面从「手打 MD 段」扩到「全部 MD 语法块」并补回车语义）：

- **渲染态（preview）**：`block.type == "paragraph" && mdKind(for:) != "none" && editingBlockId != block.id && focusBlockId != block.id` → 行面呈 MdRender 渲染（现行 branch=preview 路）。
- **编辑态（source）**：同上但块在编辑会话中（editingBlockId/focusBlockId 命中）→ 行面呈 BlockTextView 源码面，骨架字面可见可编。
- **普通态**：mdKind == "none" 的段落（游程面）与全部 typed 块——不入本机。

迁移（事件 → 动作 → 记行）：

| 事件 | 迁移 | 实现单点 | Diag（拟） |
|---|---|---|---|
| 斜杠选 MD 项 | （任意源）→ 编辑态：源块内容按 §5.3 构骨架、块归一为 paragraph、落焦入编辑态 | applySlash 的 MD 支（新体，代 convert 路） | `EDIT md forge <act> <id> kind=<mdKind>` |
| 编辑态按回车 | 编辑态 → 渲染态：提交（editingBlockId 清、辞焦）、块重分类、尾随空段物化 | TextCoordinator \n 支的 MD 臂（新）→ EditorModel.commitMdEdit(block) | `EDIT md commit <id> kind=<mdKind>` |
| 渲染态点击块身 | 渲染态 → 编辑态：beginMdEdit（现行单点复用，光标落源码末尾；公式段落点见 §5.9） | beginMdEdit（ModelMd:225） | `EDIT md enter <id>`（现行行复用） |
| 编辑态失焦/Done | 编辑态 → 渲染态（现行 didEndEditing 路：`EDIT md leave` + materializeMdTrails） | 现行路不动 | 现行行 |
| 渲染态点块下方行/下半空白 | 不迁移：焦点移到下方一行行首（无段则新建空段）、弹键盘；MD 块保持渲染态 | §5.6 热区新路 → focusBelowMd(block) | `EDIT md below <id> -> <targetId/new>` |
| 编辑态内 Shift+Enter | 不迁移：块内软换行（现行 shiftHeld 支复用） | 现行路不动 | — |

不变量：① 态恒由 (type, text, 会话) 派生——text 变即重分类（mdKind 缓存失效单点 invalidateMdCache 已在位），无「态与文本不一致」可达状态；② 同一块同一时刻只居一态；③ 渲染态块不可被键盘直编（无焦点面），一切编辑必经编辑态。

### 5.3 骨架构造表（选菜单项时对源块文本的变换；源内容 = 剥 token 后的现行文本，多行按行）

| 菜单项 | 骨架（内容占位以 ⟨c⟩ 记） | 空源时 | mdKind 落点 |
|---|---|---|---|
| heading1/2/3 | `# ⟨c⟩` / `## ⟨c⟩` / `### ⟨c⟩` | `# `（光标在空格后） | Heading |
| quote | `> ⟨c⟩`（逐行） | `> ` | Quote |
| callout | `> [!NOTE] ⟨c⟩`（逐行正文续 `> `） | `> [!NOTE] ` | Callout |
| todo | `- [ ] ⟨c⟩`（逐行） | `- [ ] ` | List（待办项形态） |
| bulletList | `- ⟨c⟩`（逐行） | `- ` | List |
| numberList | `1. ⟨c⟩`、`2. ⟨c⟩`…（逐行递增） | `1. ` | List |
| codeBlock | ` ```\n⟨c⟩\n``` `（围栏夹原文本，mathBlock 现行围栏式复用） | ` ```\n\n``` `（光标中行） | Code |
| mathBlock | `$$\n⟨c⟩\n$$`（现行 mathBlock 支已是此式，保留归一） | `$$\n\n$$` | Math |
| divider | `---`（无内容位，构造完即具备渲染资格；回车提交） | 同左 | Divider |

源块归一规则：顶层 typed 块（todo/quote/heading/callout/codeBlock）选 MD 项 → 先取其纯文本内容（typed 语义摘除），再按表构骨架、块型落 paragraph；列表项源 → 先 promoteListItem 升格（现行单点复用）再构骨架；MD 段源 → 先按 stripMdLineRuns 剥旧骨架取纯内容行（现行单点复用）再构新骨架（换项即换骨架、不叠前缀）。

### 5.4 骨架保护口径（派生保护、非输入守卫）

用户口径「语法骨架保留、只改文本内容」的实现形态**不是**在 shouldChange 里加删除谓词（那是消费面补丁、且与红线第③条相悖）：

1. **构造原子性**：骨架只在 forge 一点整串构造（§5.3），构造后光标恒落在骨架前缀之后（pendingCaretOffset 按项给定）——进入编辑态的第一落点永不在骨架内。
2. **态由文本派生**：骨架即文本的一部分；用户删改骨架字符，mdKind 随文本即时重分类——删 `# ` 后该块即普通段落（普通态、回车恢复拆段语义），删一半围栏即不成 Code——**没有可损坏的隐藏状态**，任何文本都是某个合法态。这是对「骨架保留」的机制级兑现：骨架不需要被锁住，因为它不承载任何文本之外的语义。
3. **提交时规范化（唯一写回点）**：commitMdEdit 只做两件派生事——重分类确认（kind 记行）与尾随空段物化；不回写、不修复用户文本（不替用户补回被删的骨架——那是后置覆写）。

### 5.5 回车语义分界（与普通段落回车的界线）

回车键的语义由**被击块当下的派生态**单点裁决（TextCoordinator/RunCoordinator 的 \n 支首加一臂、判据 = mdKind + 会话态，两面同式入 [248] 式对锁）：

- 普通态段落（游程面，mdKind=none）：回车 = 拆段（现行 splitBlock，不变）——五核心交互之一。
- typed 块（heading/todo/quote/callout/list 既有型）：回车 = 现行各支（headingEnter/splitBlock/insertLines…，不变）——存量文档的既有编辑模型不被双态改判波及。
- **MD 块编辑态：回车 = 提交生效（commitMdEdit），不拆段、不产新块**；块内真换行走 Shift+Enter 软换行（\n 入文本、仍同块，分类按全文重算）。
- MD 块渲染态：无键盘面（未持焦），回车无义。
- 斜杠面板在位时回车 = 执行选中项（现行优先序不变，居所有臂之前）。

分界判据单点：`isMdEditing(block) = block.type == "paragraph" && mdKind(for:) != "none" && (editingBlockId == block.id || focusBlockId == block.id)`，两协调器共用（EditorModel 扩展一处，两面只调不写第二份——P-6 的分发同构面由此收敛一格）。

### 5.6 点击热区（渲染态块的点按分工）

渲染态 MD 块的行面（BlockRow 的 preview 支）点按按落点纵向分工（与用户口径逐字对齐）：

- **块身上半/正文区**：tap → beginMdEdit 回编辑态（现行预览点按路即此，保留）。
- **块的下半空白带 + 块下方一行带**：tap → focusBelowMd——目标 = 紧随的既有块（其行首）；无后续块 → 新建空段落并落焦行首；同时弹键盘（becomeFirstResponder 经现行 focus 认领链）。MD 块本身保持渲染态、不入编辑。
- 几何单点：落点在行盒内的相对纵位由 BlockRow 行盒 GeometryReader 既有量测（height/frameMinY）换算，分界 = 渲染块盒的底缘：盒内（含下半）但落在**渲染内容之下**的空白（盒高 > 内容高时的尾部空白带）与盒外下方一行带同归 below 路；落在渲染内容上归 enter 路。内容高由预览承载的量测面（MdBlockView 既有帧账）给出，不新造量测。
- 与 focusHotZone（页级空白落焦至末块）的分工：below 路只在「点中某渲染 MD 块的行盒或其紧邻下方一行带」时优先于页级热区；其余空白维持页级现行口径。负对照：点普通段落下方空白不触发 below 路（维持 focusHotZone 现行行为）。

### 5.7 存储形态与旧路处置

- 存储：MD 块恒为 paragraph 节点 + 骨架文本（children/runs 纯文本）——与手打 MD 段现行落盘逐字同构，**零迁移**：存量 typed 块不自动转换（它们继续 typed 模型编辑）；存量 MD 段直接入新状态机（行为增量只有回车提交与 below 热区两件）。
- 旧路退役（双态落码批内、grep 零残留）：applySlash 的 convert 路（convert() 闭包 + heading/quote/todo/callout/codeBlock/divider 各转换臂 + bulletList/numberList 的成表臂）整段删；convertNodeType 的消费方清点后——若仅余 convertSmartPrefix 一处，随 §5.8 裁定处置；stripMdLineRuns/listLineRuns/promoteListItem 保留（骨架构造复用面）；ensureTrailingEmptyPara 的斜杠臂随 convert 路删（commit 路的物化由 materializeMdTrails 单点承接）。

### 5.8 待裁点（请主线过目时一并裁）

1. **smart prefix 去向**（P-13）：打字 `# ` 现经 convertSmartPrefix 转 typed heading。建议：退役其类型转换形态——`# ` 文本留在段落内、由 mdKind 分类入双态（与斜杠路殊途同归、一种「# 标题」一种落盘）；convertSmartPrefix 的识别表保留给 forge 的剥前缀面复用。影响：打字路径行为变更（标题不再即时变大、回车/失焦后渲染）——与用户双态口径一致，但属产品手感变更，须用户/主线确认。
2. **commit 后键盘去向**：本设计取「辞焦收键盘」（渲染态为阅读面、续写靠点按分工）。备选「落焦尾随空段续打」与 below 热区职责重叠，不取——请主线确认。
3. **todo 语法项的勾选**：渲染态 List 内的 `- [ ]` 项在 MdRender 预览中是否可点勾（现行预览为只读呈现）？本设计默认不可点（点即回编辑态改文本 `[ ]`→`[x]`），不新增预览交互——请主线确认。

### 5.9 行内公式专节（16:47 并入；渲染面复用、不推倒）

**现有成形/渲染链（通读实证，全部复用）**：

- 字面与切分：公式恒为段落文本内的 `$...$` 字面（行内）/ `$$` 独占段（块级）；切分单点 = core `split_math` / `has_math_syntax`（FFI），门控经 2026-11-30 放宽（纯字母词形亦认定，MG167）。
- 宿主分类：含公式的段落经 mdKind 分类（Rich/Math）→ 单块面 MD 分支——公式今天就活在 MD 段世界里，游程段落不承载公式渲染。
- 渲染：MdRender 由解析树（md_parse_json 的 Math 段）建带 NSTextAttachment 的属性串，图源 = MathImageStore（JSC 出 SVG → 原生栅格、peek 三态 ready/pending/failed）；承载 = MdTextGroupView（只读 UITextView 喂附件串、Coordinator 直订 store 终态经 swap 单点换串，MomentMdViews.swift:236 起）；判读面 = `MATH inline ready` / `MD textgroup attach` / 行面 math/display 两键。
- 编辑面现状：编辑态（source 分支）公式呈 TeX 字面（$ 与 TeX 皆可见可编）；失焦转 preview 即渲染——**双态的骨架今天已在公式面上自然成立**，缺的只是与块级 MD 项统一的事件语义（回车提交、点按落点）。

**接入状态机（增量只有三件）**：

1. **回车提交统一**：含公式段落的编辑态回车走 §5.5 的 MD 臂（commitMdEdit）——与块级项同规；现行 DelimClose 自动闭合（splitBlock 前置、MomentDelimClose.swift）在新语义下**退役其回车面**：提交不再经 splitBlock，其「未闭合 $ 按回车补闭合」的前提消失；DelimClose 本体若无其他消费方则整删（落码批内 grep 定夺），未闭合 `$` 提交后由解析器按字面处理（不成公式、呈原文——派生真值、无损坏态）。
2. **渲染态点按落点**：点渲染态公式图（attachment）→ 回编辑态且光标落**该公式的 TeX 区间内**（现行 beginMdEdit 恒落源码末尾，对公式段改为落点优先）：落点换算单点 = 预览承载 UITextView 的 `characterIndex(for:)` 取字符位 → MdRender 段表（Math 段的源区间）命中判定 → focusBlockId + pendingCaretOffset = 区间起点 +1（$ 之后）；未命中公式段则回现行 beginMdEdit（末尾）。新 machinery 只有这一处映射，段表由 mdBlocks 解析树现成给出、不新建账。
3. **$...$ 骨架保护**：与 §5.4 同 doctrine——`$` 对是骨架：构造面 = applyInlineSlash 的 mathInline 支（现行 $ 包裹/$x$ 占位，保留）；保护靠派生（split_math 每次按现行文本重切，删一侧 `$` 即解形呈字面、再补回即复形）；提交时不补闭合、不改文本。占位 `$x$` 的选取理由（字母恒过门控）在新模型下不变。

**豁免边界复核**：块级公式（mathBlock）已在 §5.3（$$ 围栏骨架）；公式与卡片块的交界（卡内文本的公式）不在本模型（卡片块豁免连带）。

### 5.10 Diag 与判读（双态批）

新增记行：`EDIT md forge` / `EDIT md commit` / `EDIT md below`（上表）；复用 `EDIT md enter` / `EDIT md leave` / `MD parse`。DiagCoverage 的 editor 条目同步增锚 + decision（状态机迁移链 forge→commit→enter 时序对账法）。桥检测 = §六新景 md_dual_state 全步。

---

## 六、新旧断言处置账（16:45 补令：旧行为期望零残留、新旧不并存）

凡例：= 同组断言按 R51 更新期望并注血统；= 旧断言/步删除、新断言/步按新机制立；= 行为退役、无新对应；= 锁面与新模型无关或机制未变。双态批的行 = 设计已定、随双态落码同批执行；本轮行 = 随 §七落码同批执行。

### 6.1 静态断言（verify_ios）

| 旧断言 | 锁的旧行为 | 处置 | 新形态 |
|---|---|---|---|
| RD249-1（toggle-route/refresh-def） | toggle 经 refreshTodoPresentation splice 拼回（removeAttribute/setAttributes 在 RunLayout） | | 锁 presentFromModel 路：toggleTodoChecked → presentRun 路由在位、RunLayout 中 refreshTodoPresentation/displayKeys/setAttributes 零残留（负对照） |
| RD249-8（snap-form） | snapshot 用 drawHierarchy + 零原点渲染器 | | 锁片段直绘：drawHierarchy 于 snapshot 函数体内缺席（负对照）、`draw(at:` 片段枚举在位、RunRow snap 记行含 `px=` 与 why=blank 形态 |
| RD249-9（frag-lines） | EDIT run frag / pilldraw / decor draw 记行存在 | | 记行本体不动；[250] 新增签名锁：两委托含 `textLayoutFragmentFor location: NSTextLocation, in textElement:` 契约形、两参旧形零残留（负对照） |
| RD249-2（gate no-preconsume / consume-on-reload） | 签名门内联执行 reloadRun | | 执行体换位 presentFromModel 后：锁「门经 presentFromModel 调用 + 签名不预消费不变量」两形，血统注记 P-1/P-11 |
| RN248-2（signature-version / gate-form） | 签名含 nodeVersion、门形态 | | 签名构成未变（收敛网仍用同一签名）；门形态随 RD249-2 改判注对齐 |
| HT236-6（fragment 类在位） | HashtagPillLayoutFragment 存在 | | 类不退役（工厂修签名后其 draw 即承载） |
| B25-E3-1（03 分片：convertNodeType 定义恰 1、调用恰 2） | 类型转换单点 + 两路调用（applySlash convert / convertSmartPrefix） | | 两调用面随旧行为退役后整组改锁 MD 面：applySlash MD 支经 forge 单点（定义恰 1）、convertNodeType 定义与调用 grep 零残留（负对照）；若 §5.8 裁定保留 smart prefix 转换形态，则本组改为「调用恰 1（smart）」并注改判依据 |
| EB63 段（05 分片：applySlash link 不落盘门） | link 表单延迟剥离 | | link 支不入双态改判面、行为不变 |
| （新增）[250] 呈现单点组 | — | | RD250-1 presentFromModel 定义恰 1 + op 调用面清单（splitBlock/insertLines/merge*/exit*/headingEnter/exitListItem/toggle 路由串在位）；RD250-2 工厂签名（见 RD249-9 行）；RD250-3 snap 内容断言形态；RD250-4 done 灰派生键（applyDoneStyle 双属性在 Inline.swift、消费面零补色——grep `doneTextUI` 消费方恰 1 = 派生点） |

### 6.2 桥景（scenarios）

| 旧景/步 | 锁的旧行为 | 处置 | 新形态 |
|---|---|---|---|
| slash_menu_flow · 执行段一/二（slash applies todo / heading1：断言 `type == "todo"` / `type == "heading" && level == 1`） | 斜杠 = 类型转换（模型 type 变） | | 景改名 **md_dual_state**（注册表 + DiagCoverage 桥路径同步）：执行段断言状态机——forge 后 `text` 含骨架前缀、type 恒 paragraph、branch=editing；commit 后 branch=preview；旧 type 断言串 grep 零残留 |
| slash_menu_flow · 触发/过滤/导航段 | 面板开/拼音过滤/环绕导航 | （迁入 md_dual_state 同景前段） | 行为未变、步体平移 |
| block_type_matrix · 转换清字段步（E3：经斜杠转出待办清 checked 等） | 类型转换的字段清理语义 | | 行为退役依据：类型转换整面退役、无转换即无清字段命题；checked 落盘真值改由 typed 待办本体步（同景 toggle 步）与 MD 文本派生各自覆盖，删除注记入景文件头 |
| block_type_matrix · 其余步（在位/帧序/toggle 落盘/未知块保真） | 与转换无关 | | — |
| hashtag_pill_roundtrip（全 8 步） | 胶囊成形/提交/负对照 | | 工厂修签名后步 3/7 的成形判读面不变；本轮收口前全步实跑（§九硬门） |
| editor_selection_crossline | 跨行/跨空段选择 | | 本轮收口前全步实跑（§九硬门） |
| （新增）enter_split | — | | 经 delegate 链真发 `\n`（UITestShared.typeViaDelegateChain 既有驱动面）：正锚 = 模型两块 + 游程串接合 `\n` 在位 + `EDIT run present split` 记行；负对照 = MD 编辑态回车不拆段（块数不变——此步随双态批补入、本轮先立普通段正锚 + shift 软换行负对照（回车带 shift 不拆块、块内 \n 入文本）） |
| （新增）md_dual_state | — | | 五核心交互全覆盖（§6.3），步名即交互名 |

### 6.3 五核心交互 × 正锚/负对照（双态批场景与装机判读共用此表）

| 交互 | 正锚 | 负对照 |
|---|---|---|
| ① 菜单选入 = 编辑态 | forge 后 branch=editing、骨架文本逐字在位、`EDIT md forge` 行 | 选卡片块（musicCard）→ 不入 MD 编辑态（行形成为卡行、forge 行缺失） |
| ② 回车 = 生效渲染 | commit 后 branch=preview、MdRender 呈现面在位（行面 display/math 键或渲染帧）、`EDIT md commit` 行 | 普通段落回车 → 拆段且 branch 非 preview（enter_split 负对照臂） |
| ③ 点击渲染态 = 回编辑态 | tap preview → editingBlockId=该块、branch=editing、`EDIT md enter` 行 | 点渲染态块 below 带 → 不入编辑态（editingBlockId 不变、走 ④） |
| ④ MD 块下点空白 = 下方行首落点 | below tap → focusBlockId=下一块、落点偏移 0、MD 块 branch 仍 preview、`EDIT md below` 行 | 无 MD 块的普通页点空白 → focusHotZone 旧口径（落末文本块末尾），below 行缺失 |
| ⑤ 普通段落回车换行 | enter_split：模型 +1 块、游程串接合、present 行 | MD 编辑态回车 → 块数不变（与 ② 正锚同一步的双面断言） |

### 6.4 探针/脚本面

- UITest 驱动 `feedBlockText` + `panel.actions["applySelected"]` 的旧用法（slash 景内）随景替换平移/删除，不留第二套驱动期望。
- grep 硬门（双态批收口时自查并记账）：`block_became_todo`、`block_became_h1`、`slash applies` 于 app 源码零残留；`convertNodeType` 消费方按 §5.8 裁定终态归零或归一。

---

## 七、落码账（本轮已落，分支 fix/run-decor-carrier-20261205）

| # | 文件 | 改动 |
|---|---|---|
| 1 | MomentEditorRunDecor.swift | RunLayoutDelegate 工厂改契约三参签名（非可空返回、element 协议直喂、删 enumerate 绕行）（F-1） |
| 2 | MomentEditorHashtag.swift | HashtagPillLayoutDelegate 同改（F-1） |
| 3 | MomentEditorRunLayout.swift | refreshTodoPresentation + displayKeys 整段删除；原位立呈现单点 `presentFromModel(reason:deliverCaret:)`（锚捕获/还原自 RunTextView 私有本下沉合一，P-7）；snapshot 整替为片段直绘 + 缘饰层合成 + `inkPixels` 墨量回读、三元组返回 (image, box, ink)（F-2/F-3） |
| 4 | MomentEditorRunRow.swift | captureSnapshot 接三元组：ink<20 记 `ok=0 why=blank px=N` 且不设浮层；成功行带 `px=N`（F-3 内容断言） |
| 5 | MomentEditorModelBlocks.swift | 新增转接 `presentRun(anchorId:reason:)`（miss 记行）；toggle/split/insert/merge-back/merge-fwd/exit-empty/exit-list/smart 十面接线 |
| 6 | MomentEditorModelSlash.swift | headingEnter 接线（heading-enter） |
| 7 | MomentEditorModelCards.swift | mergeListItemBackward/Forward 各收敛点接线 |
| 8 | MomentEditorRunCoordinator.swift | replaceRunSpan 两返回点直调 presentFromModel(span)；textViewDidEndEditing 改走 presentFromModel(font) |
| 9 | MomentEditorRunView.swift | updateUIView 门执行体收口 presentFromModel(gate, deliverCaret:false)；删私有 captureAnchor/restoreAnchor |
| 10 | MomentEditorTextView.swift | shiftHeld 由 private(set) 改内部可见（桥景负对照驱动面；写入面仍仅 presses 三法，行为不变） |
| 11 | MomentDiagCoverage.swift | editor 条目锚 `EDIT todo present`→`EDIT run present`、decisionNote 改写为 op 驱动呈现链判读法、files 增认领 MomentBridgeUITestEnterSplit.swift |
| 12 | MomentBridgeUITestEnterSplit.swift（新）+ Driver 注册 | enter_split 景：委托链真发回车四锚（模型拆段/present split 行/游程串/落点）+ Shift 软换行负对照 |
| 13 | 构建接线 | build-app2.d 全分片文件表增 EnterSplit；03-uitest 增其独立 primary 遍（bridge_uitest_entersplit.o）；10-tail 链接行增该 .o；verify_ios.sh UITESTALL 26→27 件 |
| 14 | verify 改判/新立 | [249] RD249-1/2/8/9 改判（血统注记在组头）；新立 [250] RD250-1..4（presentFromModel 定义恰一 + op 调用面 14 点清单 / 工厂契约签名 + 旧形零残留 / doneTextUI 消费方恰一 / enter_split 注册与景体）；B25-11 普查 want 集增 enter_split；I5 FILE_EXEMPT 增新景文件（夹具字面量面沿革）；构建遍数基数锁全仓同步改判：逐文件行数 194→195（47 处）、MS218-8 总遍数 196→197（血统注记随附） |

**验证账**：本机 verify_ios_static.sh **STATIC ALL PASS**（含 [249] 改判、[250] 新组、B25-11 普查 41 景）；改动 Swift 13 文件逐个 primary 真编译（build-app2 同参 swift-frontend）**零 error**——其中工厂签名首轮误写可空返回被真编译以 optionality mismatch 当场抓出并修正（真编译门的实证价值）；体量：RunLayout 733 / RunCoordinator 949 / ModelBlocks 944 / RunView 549 行，全数 ≤1000（体量锁 [216] 在位）。

**未落（候主线过目）**：§五双态模型实现（md_dual_state 景、B25-E3-1 替换、block_type_matrix 转换步删除、applySlash convert 路整替）——按 16:43 令设计先行，本轮只交设计账（§五）+ 普查/处置账（§三/§四/§六），实现随设计过目后同批落码。§5.8 三待裁点（smart prefix 形态去向 / commit 后键盘去向 / 渲染态 todo 勾选）候主线转用户裁定。

## 八、四维交代

- **实时性**：呈现收敛由 op 同步直达驱动（调用栈内完成重建），不再押 SwiftUI 重演算时序；门保留为兜底收敛网（deferred/skip 记行在位）。
- **准确性**：presentFromModel 落账前同步签名/代次（lastSignature/fontEpoch 与重建同拍），回读面 = EDIT run present 行的 members 与 reason；快照以墨量实测判成功（px），不再以「取到图」冒充。
- **完整性**：退役面 grep 零残留由断言锁（refreshTodoPresentation 定义/调用、setAttributes、displayKeys、drawHierarchy 调用形、两参工厂旧形）；op 接线 14 点由 RD250-1 逐点锁，漏接即红。
- **可靠性**：组字中 present 走 deferred 记行挡回、由既有收敛网（didChangeSelection/commit-form）补达；锚无协调器记 miss 行（非事件可读，红线 9）；工厂签名由编译器 witness 校验 + RD250-2 双向锁。

## 九、装机判读清单 + 桥景硬门（候主线组版 121 后执行）

**桥景硬门（app 前台时主线配合实跑，本轮 app 离线未跑——未竟面明示）**：enter_split（新立）/ slash_menu_flow / editor_selection_crossline / hashtag_pill_roundtrip 四景全步绿才许出包；代偿判读 = 本机静态全绿 + 逐文件真编译 + 下列 Diag 对账点预置。

**装机 Diag 对账（逐项记行与期望）**：
1. 普通段落回车：`EDIT split` 后同拍 `EDIT run present split members≥2`；无 present 行 = 呈现断复现。
2. 斜杠转换（旧行为面，双态批前过渡判读）：`EDIT slash …` 后 `EDIT run present gate` 或行重建记行；双态批后改按 §6.3 五交互判读。
3. 已办灰：`EDIT todo toggle` → `EDIT run present toggle`；目检已办行文字转灰（浅色 #626267）+ 删除线并存；未办行颜色不变。
4. 胶囊/面饰：`EDIT run frag factory=run` 首达行出现（120 为零）→ `EDIT run decor draw` / `EDIT hashtag pilldraw` 带计数；三行仍零 = 平台面问题，按 §二 F-1 判读改走覆盖层候选 (b)。
5. 拾起快照：`EDIT drag snap … ok=1 … px=` 且 px 显著 >20；`ok=0 why=blank` = 片段直绘未出墨的新断点（记行本身即判读面）。
6. 段首 Backspace / 段尾 Delete 合并：`EDIT merge …` → `EDIT run present merge-back/merge-fwd` 同拍。
