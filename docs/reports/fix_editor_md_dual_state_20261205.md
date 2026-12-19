# 原生 MD 双态模型落码账（fix_editor_md_dual_state_20261205）

> 状态：证据层历史记录（落码账）· 适用端· 最近核对 2026-12-05
> 结论状态：现行

分支 `feat/editor-md-dual-state-20261205`，基点 `fix/run-decor-carrier-20261205 @ afb6520e`。设计依据：121 线设计账 §五（双态模型）+ 主线裁决三点（§5.8）+ 套用增补（§5.7 套用节）+ 三入口增补。桥景实跑归组版后主线统一执行，本线备齐场景与判读法（§九）。

## 一、通读账（落码前已通读面）

- 斜杠链：`updateSlash`（token 判定/守卫集）→ `applySlash`（link 前言、行内分发、列表互换早路、升格、convert 闭包）→ `applyInlineSlash`/`applyLink`；面板 `editor.slashPanel` surface（open/query/selAct + moveSel/applySelected 两动作，行 Button 直调 `applySlash`）。
- 转换面：`convertNodeType`/`clearTypeFields`（ModelBlocks）、`convertSmartPrefix`/`smartPrefixMatch`/`applySmartPrefixIfNeeded`（ModelBlocks + ModelCards/RunCoordinator/TextCoordinator/splitBlock 等 11 个调用点）。
- MD 派生面：`mdKind(for:)`（FFI `md_classify` 小写分类串）、`mdBlocks(for:)` 解析树（大写 serde 键）、`MdBlockView`/`MdPreviewView`/`MdCalloutView` 呈现族、`BlockRow.mdBranch` 预览/编辑分界。
- 回车链：`enterDispatch`（RunCoordinator）与 `shouldChange`（TextCoordinator）同构双臂序（斜杠 > Shift > 拆段链）；`splitBlock` 内的 DelimClose 段。
- 公式面：`MomentDelimClose.swift`（DelimAutoclose 分析器 + splitBlock 单点接入）、core `InlineSeg::Math`（仅 tex/display、无源区间）、`MdMathView`/`MdSegsView`。

## 二、落码清单

### 2.1 状态机单点（MomentEditorModelMd.swift）
- `isMdEditing(block)` / `isMdPreview(block)`：态由 (type=paragraph, mdKind≠none, editing/focus 命中） 派生，不落盘不设新字段；与 BlockRow.mdBranch preview 支同式。
- `commitMdEdit`：记 `EDIT md commit <id> kind=`、辞焦（sendAction resign 走既有 didEndEditing 收口链，leave 记行由失焦链发、本点不预清 editingBlockId）、无活承载时同点兜底清 editing + `materializeMdTrails`、`scheduleSave`。commit 只记行+辞焦+物化，不回写修复用户文本（骨架保护靠派生，设计 §5.4）。
- `focusBelowMd`：紧随文本块/列表首项行首落焦（pendingCaretOffset=0）；原子块或文末时 trailingParagraph 新建，记 `EDIT md below <id> -> <targetId>[ new]`。
- `toggleMdTaskItem(block, ordinal:)`：呈现先序 == 模型行扫描序契约；行扫描定位第 ordinal 个任务标记（剥可选缩进/引用前缀），pushHistory 后同位翻转 text 与 runs、`nodeVersion+1`，记 `EDIT md task toggle <id> ord= done=`；miss 记 warn。不调 presentRun（BlockState.text 为 @Published、预览面靠观察收敛）。
- `beginMdEdit(_:mathTex:)` 重载 + `mathSourceSpan(tex:in:)`：源文本定界符扫描派生公式区间（见 §三.2 缺口账）。
- `mdSkeletonRanges` + `skeletonPrefixLen`：编辑态骨架符号区间（标题 # 前缀、引用 > 前缀含 [!…] 整段、列表标记、围栏/$$ 整行），供呈现弱化。

### 2.2 斜杠执行体整替（MomentEditorModelSlash.swift）
- `applySlash` 收为 token 入口薄封装 → `executeSlash(act, target:, parentList:, via:)` 单执行体：link 例外前言保留；非 link 时清 slashBlockId/slashBrowse + recordRecent + pushHistory；记 `EDIT md apply <act> via=<token|sel>`。
- MD 分流：list-item × 列表命令整表换型早路保留 → promoteListItem 升格 → mdActs 集（heading1/2/3、paragraph、quote、callout、todo、codeBlock、mathBlock、divider、bulletList、numberList）走 `forgeMd`；convert 闭包 + 全部 MD switch 臂整段删除（133 行），switch 只余卡片四项 + default。
- `forgeMd(act, on:)`：内容行集（MD 段先 stripMdLineRuns 剥旧骨架 + mdTaskChecks 对齐勾选 / typed todo 首行继承 checked / 其余 runsSplitByLine）→ 按项 wrap 骨架（标题仅首行、引用逐行、callout 首行 [!NOTE]、todo 逐行带勾选保真、number 逐行递增、code/math 围栏夹原文、divider 内容丢弃与旧 typed 转换同果）→ node 整替为 paragraph（childrenFrom 重组）、text/runs 同步、checked=false、nodeVersion+1；落点 = token 行（围栏项 +1 行）内容起点 + 行内列钳制；editing/focus 落本块；记 `EDIT md forge <act> <id> kind=`。
- 三入口：`applySlash`（token）、`applySlashFromSelection`（选区：零长 token 快照预置、via=sel；行内 mark 类执行后按原文区间重投选区——pendingCaretOffset = sel.start + 前缀长、pendingSelectionLength = sel.len，选区保持罩住原文）、`openSlashBrowse`（浏览：快照 token 于选区末、slashBrowse=true、记 `EDIT slash browse <id>`）。段级套用作用于选区所在整段；多段/跨原子块逐段处理面由执行体单点承接（升格 + forge 逐块）。
- `updateSlash` 浏览守卫：slashBrowse ∧ slashBlockId==本块 → 不重判 token；焦点离块自清 slashBrowse。
- `liveTextSelection()`：活选区现取（游程面经 RunCoordinator.runMap.locate 换算、终点钳制起始块内；单块面经 BlockTextView.Coordinator 换算）；两协调器 textViewDidChangeSelection 回写 `liveSelBlockId`/`liveSelHasRange`（仅呈现分流消费、不入编辑判据）。

### 2.3 退役整替（grep 零残留已验）
- `convertNodeType` + `clearTypeFields`（ModelBlocks，52 行）；`SmartPrefixHit`/`smartPrefixMatch`/`applySmartPrefixIfNeeded`/`convertSmartPrefix`（149 行）+ 全部 11 个调用点（ModelBlocks 4、ModelCards 5、RunCoordinator 1、TextCoordinator 1，连带专用注释）；`ensureTrailingEmptyPara`（其唯一消费方为 convert 臂、随之归零后删定义）；`listLineRuns`/`joinedLineRuns`（同上）；`MomentDelimClose.swift` 整文件删除 + splitBlock 内 DelimClose 段（34 行）；构建接线同步（06-media-math 删 primary 遍、分片列表摘 token、10-tail 删 delim_close.o）。
- 回车臂序：两协调器在 slash 臂、shiftHeld 臂之后、拆段链之前各加 MD 臂（`text == "\n" && isMdEditing` → commitMdEdit、return false）。MD 段恒走单块行，RunCoordinator 臂为分发同构收敛兜底。

### 2.4 呈现面
- 编辑态骨架弱化（MomentEditorText.swift BlockTextView.reloadContent）：isMdEditing 时对 mdSkeletonRanges 写前景色 T.textSecondaryUI + 字号 ×0.85（自区间现字体 descriptor 派生、traits 保留）。数据安全依据：Marks.runs(from:) 只读 symbolicTraits 与标记键、不读前景/字号，弱化不回写模型。
- 渲染态交互（MomentMdBlockViews.swift）：MdBlockView 新增 editor/taskBase 参数与 taskCount/itemTaskCount 先序计数，Quote/List/Callout 三处递归透传；List 任务勾选在 editor 在位时包 Button(.plain） 调 toggleMdTaskItem（裁决③：钮可点、文字点按才进编辑态）；Math 支透传 editor/block。MdPreviewView 整替：帧账（FrameStore ObservableObject——本工具链无 @State 宏插件，CalloutState 同式）记各顶层子块帧于 "mdPreview" 命名坐标系；SpatialTapGesture 分发：落点 y > 内容底缘 → focusBelowMd，否则 beginMdEdit；无障碍「编辑」动作保留。
- 公式点按（MomentMathViews.swift）：MdMathView 新增 editor/block 参数，两参在位时挂 onTapGesture → beginMdEdit(block, mathTex:)（Group + @ViewBuilder 保原 switch 呈现逐值不变）。
- 三入口呈现（MomentEditorMenus.swift mdBarLayer + MomentEditorView.swift 挂载）：键盘可见 ∧ 面板未开 ∧ 编辑会话在位时，键盘上方浮条——有选区 = SlashCmds.all 横滑项条（chip 走 glassControl 单点，点项调 applySlashFromSelection）；仅光标 = 样式钮（Icons.textformatSize）调 openSlashBrowse。底距 = ui.kbPad + 6。
- 桥驱动锚（MomentEditorBlockRow.swift）：UITestAnchor actions 增 `tapBelow`（与 beginMdEdit 并列、驱动同体）。

### 2.5 构建接线（build-app2.d）
- DelimClose 遍整块删除 + 全部分片列表 token 摘除；MdDualState 新景：全部分片列表在 EnterSplit 后插入（独立行 + 巨行内 token + 两枚 primary 行补入——Slash primary 遍与 09-home-status 的 AvatarPress primary 遍）、03-uitest 新增 primary 遍（产出 bridge_uitest_mddualstate.o）、10-tail 链接行接入。文件数与遍数净零（+1/−1），DT46-6 集合对账复绿。

## 三、代码层故障清单（R50，落码中实证）

1. **stripMdLineRuns 大小写恒假（已根治）**：`mdKind(for:)` 返回 FFI `md_classify` 的小写分类串（none/code/rich/callout/list/table/heading/quote/divider，ffi/src/lib.rs:472），而 stripMdLineRuns 以大写集比对 → 恒不命中、函数恒回 nil（剥前缀静默失效、换项叠前缀的根源）。修法：小写 kind → 解析树键映射（code→Code 等）+ switch 改小写；其误导性缓存注记同步改写（mdKind 现经 invalidateMdCache 单点失效，旧注所指形态已不存在）。
2. **公式源区间不存在于解析树（精度缺口，交主线）**：core `InlineSeg::Math` 只带 tex/display（md.rs:818）、FFI 无源区间输出，设计 §5.9② 设想的「段表源区间」无现成数据。本线落法：模型侧 `mathSourceSpan` 按源文本定界符扫描派生（`$$…$$` 优先、`$…$` 次之，同名公式取首个命中），落点 = 开定界符之后。缺口：行内公式组（MdSegsView 的 display 组、段内文本组）未挂点按面，点之走整块 beginMdEdit 末尾口径；块级公式（MdMathView）已挂面落区间内。若主线要求行内组同精度，需 core 侧补源区间输出（FFI 面变更、checksum 连带），不在本线范围。
3. **stripMdLineRuns 的 List 支只取顶层项（继承性边界）**：嵌套子项不在剥行集内，forge 换项时嵌套列表子项内容不入新骨架；mdTaskChecks 与之对齐（只读首个 List 块顶层项 checked 序列）。呈现面 taskCount 则递归计子树——两侧口径差仅在「嵌套列表 forge 换项」一径出现，判读时注意。

## 四、数据四维交代

- **实时性**：态全派生（type/text/会话三输入），无缓存副本；forge/commit/toggle 均为模型直改 + @Published 收敛（presentFromModel 链为 121 基点既有单点）；liveSel 回写为选择事件驱动。
- **准确性**：骨架只在 forge 单点整串构造（构造原子性），commit 不回写文本——呈现即源文本真值；弱化呈现只写视图属性串、不入模型（Marks 回读不消费前景/字号，已核）。
- **完整性**：套用与编辑⇄渲染往返文本逐字不变（桥景 forge/commit/preview-tap 三步逐字断言锁）；行内套用选区钳制段内、段级套用不劈段；divider 丢内容与旧 typed 转换同果（定案口径，非丢失）。
- **可靠性**：回车臂序单点收敛两协调器同式；浏览模式守卫防 token 重判冲掉面板；toggle 序号契约（呈现先序 == 行扫描序）双侧同界（引用前缀两面同剥）；退役面 grep 零残留 + 退役锁负对照（DA185-R / E43-2 / B25-E3-1）。

## 五、Diag 覆盖

- 新增记行：`EDIT md forge` / `EDIT md commit` / `EDIT md below` / `EDIT md apply` / `EDIT md task toggle` / `EDIT slash browse`，MomentDiagCoverage editor 条目已登记六锚 + 认领 MomentBridgeUITestMdDualState.swift、摘 MomentDelimClose.swift 与 `EDIT delim autoclose` 锚。
- 迁移时序对账法：一次完整往返在 Diag 中应依次出现 forge（入编辑态）→ commit（回车生效辞焦）→（点渲染态）enter →（点下方）below；task toggle 独立成行、不伴 enter（钮/文字分流的判读点）。

## 六、断言新旧对照处置账（用户 16:45 令，R51）

### 6.1 静态断言（verify_ios）
| 旧锁 | 处置 | 新形态 |
|---|---|---|
| B25-E3-1 转换单点（convertNodeType 定义 1 + 两路径点名） | 改判 | forge 单点（forgeMd 定义恰 1、executeSlash 段内调用恰 1）+ convertNodeType/clearTypeFields/convertSmartPrefix 零残留负对照 |
| B25-E3-5 逐行拆项 + 尾随空段计数（ensureTrailingEmptyPara = 3） | 改判 | stripMdLineRuns/runsSplitByLine 定义各 1 + listLineRuns/joinedLineRuns/ensureTrailingEmptyPara 零残留 |
| B25-E3-6 callout 尾随空段顶层守卫 | 改判 | convert("callout") 写点零残留（命题随机制退役） |
| E43-2 智能前缀（定义 1 + 调用点 11 + 四类分派） | 改判为退役锁 | smartPrefixMatch/SmartPrefixHit/applySmartPrefixIfNeeded 于模型+文本全集零残留 |
| [185] DA185-1..5 自动闭合在位锁 | 整组改判为退役锁 DA185-R | DelimClose 文件缺席 + DelimAutoclose/DelimClose/`EDIT delim autoclose` 源码零残留 + autocloseStep 场景零残留 + delim_close.o 链接零残留 |
| 0.9.46 斜杠公式命令（逐字三行字面 + 光标偏移 3 两腿） | 改判两腿 | forgeMd 段围栏构造（codeBlock/mathBlock 同臂、fence 选 $$）+ 计算落点 pendingCaretOffset = caret；定义/分发两腿不变 |
| EB63-3 公式块转换保内容（convert case 段两支） | 改判 | forgeMd 段：围栏两行夹内容行原样（wrap("") 直通）+ 整块 runs 单点赋值恰 1 |
| EB63-4 链接延迟剥离（落盘门腿取段 applySlash） | 改指 | 取段改指 executeSlash（三入口共用执行体），命题不变 |
| B25-11 / B25-U4a-1 / 04 同名普查（slash_menu_flow） | 改名 | md_dual_state |
| RD250-4（enter_split 注册锁形态） | 新增 RD250-5 | md_dual_state 注册 + 景体关键步在位；[250] 组头判读清单同步改名 |
| I5 CJK 门豁免集 | 增补 | MomentBridgeUITestMdDualState.swift 随 UITest 夹具族整文件豁免（口径不变） |
| DT46-6 构建接线集合对账 | 集合更新 | MdDualState 入全部分片列表（含两枚 primary 行补入）；DelimClose 摘除 |
| R31-8 隐式形状计数（Capsule 9） | 不动 | mdBarLayer chip 改走 glassControl 单点、新代码零新增 Capsule 字面，锚值守恒 |
| verify_ios.sh UITESTALL（27 件） | 增补 | EnterSplit 后接 MdDualState，27→28 件 |

### 6.2 桥景
| 旧景/步 | 处置 |
|---|---|
| slash_menu_flow（UITestScenarioSlash） | 整景删除、由 md_dual_state（UITestScenarioMdDualState）取代：触发/过滤/导航三步平移（行为未变），新增 forge 入编辑态、回车 commit 回渲染态、点渲染态回编辑（往返逐字）、tapBelow 下方落点、渲染态待办勾选、选区段级套用、选区行内套用（选区保持）、浏览入口、卡片负对照、未闭合公式提交负对照（DelimClose 退役）共 14 步 |
| block_type_matrix「conversion clears fields」步 | 整步删除（无转换即无清字段命题）；景头注 + Driver grades 同步登记删除注记；checked 落盘真值由本景 toggle 步（typed 本体）与 md_dual_state（MD 派生）分面覆盖 |
| math_render_roundtrip autocloseStep（七格） | 整步删除 + 函数删除 + 夹具 .math 七段专用块清零（无其他消费方已 grep 证） |
| enter_split | 补 MD 负对照步「md enter commits no split」（手打 MD 源 → beginMdEdit → 委托链真发回车 → commit 行 + 块数不变 + 无 split 呈现行），与步 3 普通段正锚成对 |

### 6.3 grep 硬门（app 源码，收口实测零残留）
`block_became_todo` / `block_became_h1` / `slash applies`（旧转换记行，本线基点已无此三串）+ `convertNodeType` / `clearTypeFields` / `applySmartPrefixIfNeeded` / `convertSmartPrefix` / `DelimAutoclose` / `ensureTrailingEmptyPara` / `listLineRuns` / `joinedLineRuns` / `slash_menu_flow`（Driver 注册名）——全部零命中（场景文件头注中以文字提及旧景名为沿革登记，不作代码标识）。

## 七、验证账（本线收口实测）

- 静态门 verify_ios.sh：与基点 afb6520e 在未构建树上的失败集**逐项 identical**（仅 6 项产物依赖：ipa/Assets.car/启动矢量 ×2/语言包/SG49-4，均为「先重新构建」类）——本线引入红 0。
- 改动 Swift 逐个 primary 真编译（build-app2.sh 同款 COMMON 参数、本机工具链）：22 件全过、零 error。清单：ModelMd / Model / ModelSlash / ModelBlocks / ModelCards / RunCoordinator / TextCoordinator / EditorText / MdBlockViews / MathViews / Menus / EditorView / BlockRow / DiagCoverage / MdDualState（新） / UITestSlash / Driver / UITestMath / UITestMathSteps / UITestBlocks / EnterSplit / Fixture。
- 编译中修通两处：MdMathView 抽 content 时丢失 ViewBuilder 语义（补 @ViewBuilder + Group 分发）；MdPreviewView 帧账 @State 与工具链口径冲突（改 FrameStore ObservableObject，CalloutState 同式）。

## 八、未竟面（明示交主线）

1. 桥景 md_dual_state 14 步 + enter_split 新步实跑：归组版后主线统一执行（本线未跑桥景，判读法见 §九）。
2. 脚注子块（baseSize 13 处）未透传 editor/taskBase：editor 为 nil、无勾选面（不会误翻、仅缺功能）。
3. MdSegsView 内 display 公式点按未挂面（见 §三.2）：行内公式点按走整块 beginMdEdit 末尾口径。
4. 嵌套列表 forge 换项边界（见 §三.3）。
5. 浏览模式下打字不关面板的取舍：updateSlash 守卫使浏览面板在打字时保持（token 不重判），关闭路径 = 选行执行或焦点离块自清；若主线判读认为应随打字关闭，改点在 updateSlash 守卫一处。

## 九、桥景判读法（组版后主线执行）

- 景 `md_dual_state` 全步绿为双态主判据；重点步：forge todo（text == "- [ ] 买菜" 逐字 + isMdEditing）、enter commits（commit 行 + 块数不变 + isMdPreview）、preview tap re-enters（往返逐字不变）、tap below（focus = 紧随块 + pendingCaretOffset == 0 + MD 块保持 preview）、rendered todo toggles（toggle 行 + 仍 preview、无 enter 行）、selection applies heading（整段 "# " + 原文逐字 + via=sel 行）、selection inline（==填充== + 待投递选区 off=4 len=2）、browse opens and applies（slashBrowse 武装 + via=token 行 + 面板关闭）、card act stays out of md（musicCard 成形 + forge 行零）、math para enter commits literally（$x$ 与 $y 逐字 + delim 行零）。
- `enter_split` 新步与步 3 对读：同键（委托链真发回车）、普通段拆段 vs MD 段 commit 不拆段。
- 装机手验五交互（§6.3 正锚）：斜杠选 MD 项入编辑态见骨架弱化；回车生效辞焦成渲染态；点渲染态回编辑；点下方空白落行首弹键盘；渲染态待办点钮切换、点文字进编辑。
