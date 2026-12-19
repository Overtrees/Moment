# 文本层原生化重构线报告（第二段：S1–S5 落码收口）

> 状态：证据层记录——落码与本线定向验证已实证（proven，本报告各节标注口径）；全量 verify 与桥景复跑归合流批、装机判读归用户真手指，未竟面如实登记于 §八/§九。（结构治理标注，2026-12-05）
> 结论状态：现行

- 线：文本层原生化重构（用户 2026-12-05 裁定，逐块文本视图 + xsel 虚拟选区/触摸交接路线废止）
- 工作区/分支：Moment-native-text / refactor/editor-native-text-run-20261205，基点 release/0.9.118 尖 835266c7
- 提交：618b48f4（S1–S3 主体）、a25d2906（S4/S5 + 本报告批）
- 设计稿：plan_editor_native_text_run_20261205.md（第一段通读账+分型普查+设计；§六落码期修订账、§七行内渲染普查为本段补入）
- 状态：落码收口、静态门全绿、逐文件真编译零 error；全量 verify 与桥景复跑归合流批（见 §八未跑面），装机判读归用户真手指（见 §九）

## 一、通读账（本段增量；全量通读账见设计稿 §一/§二）

第一段已通读现行编辑器全链（逐块 BlockTextView + 块协调器 + xsel 三件 + SelDrag + 桥景全景）并完成 18 型分型普查，本段在此之上增量通读三面：

- **行内渲染全家族**：MomentMarks（runs 属性派生 + withRhythm 字面高亮同遍）、MomentEditorHashtag（胶囊三触发面 T1/T2/T3 与片段绘制）、斜杠两臂写入面、MdRender 公式面、MomentExportInlines 导出面、MomentHomeDerive.tags 卡面派生。普查结论见设计稿 §七：除胶囊外全部形态由建串派生遍兜底，胶囊独走事件链补拍，是其独脆的结构因。
- **桥景与 UITest 驱动面**：editor_selection_crossline 旧步列（含 xdrag 步与 memo_busy 时序缺陷点）、hashtag_pill_roundtrip 驱动（tvForBlock + typeViaDelegateChain 的坐标假设逐点核查，见 §五）。
- **构建/门禁面**：build-app2.d 分段结构（遍 = 一 primary + 令牌输入集）、verify_ios.d 静态抽取面与计数族全部引用点（45+46 处）、[50]/[51]/[246]/[247] 四组与 xsel 的耦合形态。

## 二、主线裁定四项落实账

1. **R-1 MD 段恒断游程**：RunFormation.units 经 editor.mdKind 判定，mdKind≠none 段落自成单块行、保持逐块 mdBranch；设计稿 D-4 已在 §六标注作废。已知界：相邻两 MD 块之间不可跨选。
2. **D-1 段间单 `\n`**：游程串以单 `\n` 分隔、分隔符不属任何块；新面桥景跨空段步断言 `junction_single_newlines_d1`（期望 = A 尾 + "\n\n" + C 首 5 字，其中两 `\n` 为空段两边界各一、空段本身零长）。
3. **D-2/D-3 登记**：Shift 扩选不越游程界、Cmd+A 限本游程，为选区不跨原子块裁定的必然推论，不另处置（设计稿 §六）。
4. **hashtag 派生成形**：主路径 = InlineDerive.repaint 在 RunCoordinator.didChange 同拍对受影响段扫描派生（记 `EDIT hashtag derive`）；118 两不变量降为覆盖面——versionChanged 析取支 → runReloadGate 签名守卫（RunView.updateUIView 字面形态，[248] RN248-2 锁），T3 组字提交拍 → didChange 组字提交转场 repaint（记 `EDIT hashtag commit-form`，桥景步 7/8 正负对照保留）。

## 三、落码账（S1–S5）

### 新建 8 文件（体量锁 [216] 内，最大 RunCoordinator 约 900 行、键面拆 RunKeys 199 行防膨胀）

- MomentEditorInline.swift — InlineDerive 单一派生单点（build/buildBlock/repaint/applyDoneStyle）。
- MomentEditorRunMap.swift — RunMap 双向换算单点 + RunStyle 间距/段落样式单点 + RunFormation 成行普查。
- MomentEditorRunCoordinator.swift — 游程协调器：shouldChange 全分诊（组字放行/跨段回车两拍/分隔符删除两形态/跨段 replaceRunSpan/块内支镜像块协调器）、didChange 同步+派生重涂+长度对账兜底、didChangeSelection 归属派生、段级否决 shouldAllowSelectionPress。
- MomentEditorRunKeys.swift — 游程键面（撤销/重做、斜杠面、B-05 前删合并、游程缘方向键）。
- MomentEditorRunView.swift — RunTextView：全成员 id 注册 tvRegistry（tvForBlock 消费面零改动衔接）、runReloadGate、重建面成形记行。
- MomentEditorRunDecor.swift — RunDecorFragment（段面饰 + 胶囊同片段绘制：quote 底/描边/左条、callout 底、H1 底线、列表标记）。
- MomentEditorRunLayout.swift — 布局扩展：段帧/段盒量测、todo 勾选钮池与 callout 标题行池（缘饰）、DragPressEngine 行注册（段盒命中帧）、拾起快照。
- MomentEditorRunRow.swift — RunRow 行装配：游程面 + 快照浮层（LiftFrame 同心规格逐值沿用）+ 列表嵌套切分递归；瞬时态走 RunRowState ObservableObject（全仓禁 @State 口径）。

### 既有面改动要点

- 协调器/模型：currentSel 游程支（RunMap 换算、UndoSel 恒块内字符口径）、convergeSelectionOnPickup 游程支、dragPickup/Move/Drop 本体抽为 EditorModel 核心（BlockRow 委托、行为等价）、navFocus 放宽 internal。
- 呈现：contentArea/blockColumn 改走 RunFormation.units；钳宽判据收口 Unit.textualClamp；MomentTokens 新增 quoteBgUI（与 quoteBg 同值、UIColor trait 形态）。
- hashtag：HashtagPillPaint 新增范围版 refresh；HashtagPillLayoutFragment 去 final（RunDecorFragment 继承，HT236-6 改判注血统）；块面 reloadContent 改走 InlineDerive.buildBlock、applyDoneStyle 迁派生遍共用。
- DragPressEngine.Row 新增 hitFrameInScroll 可选面（在位时以其返回值准、nil 不回退宿主全帧；既有行恒 nil 行为逐字不变）。

### S4 退役清零（硬门：grep 零残留）

- 整删四文件：MomentXSel.swift、MomentXSelBridge.swift、MomentEditorSelDrag.swift、MomentBridgeScenariosXDrag.swift。
- 消费面清零：EditorTextView 的 xsel 分流（didMoveToWindow/块面否决/copy/cut/selectAll/canPerformAction/SelDrag 整节）、块协调器 xsel 状态与支路、refreshXSelHighlight、EditorModel 的 xsel/selDrag 字段、ModelNav 的 Cmd+xsel 与 Shift 扩选接管、xselRowCovered 行着色、xselHighlight 两令牌、RunCoordinator 内过渡守卫（collapseXSel/replaceXSel）。
- DiagCoverage：xsel 模块整条删除；editor 条摘退役锚七件、加新锚五件（EDIT sel run / EDIT sel run veto / EDIT replace run-span / EDIT run rebuild / EDIT hashtag derive），新文件 8 件入 editor 条认领。

### S5 桥景新面

- editor_selection_crossline 整景重写（MomentBridgeScenariosWriteSelect.swift）：单夹具（.selGap：A 长段/空段/C 段）单编辑器——118 的 memo_busy（开第二夹具前未关第一编辑面）以构造消除，不再靠步序修补。步列：仲裁不变量（selectable 恒开 + 段级否决 == isEditingTextBlock）→ 聚焦 A（veto 放行行）→ 块内跨行选区保持（Diag `EDIT sel run` 读面）→ 跨空段选区 D-1 逐字断言 → 焦点移 C（veto 否决行）→ 拾起负对照 → 关编辑面。
- hashtag_pill_roundtrip 驱动适配（MomentBridgeUITestHashtag.swift）：新增 segOffset/seatCaret 两单点——键入前光标落位目标段段首、marks 期望值与选区坐标一律段偏移换算；RunView.reloadRun 补重建面成形记行（段标记数变化才记 `EDIT hashtag form`，与块面同名同义），步 3 的 Diag 断言在新面成立。

## 四、行内渲染普查（摘要，全文见设计稿 §七）

逐项路径/消费面表见设计稿 §7.1。要点：属性派生族（粗/斜/代码/下划线/删除线/上下标/highlight 旗/链接）与字面派生族（`==` 高亮/`$…$` 公式字面）此前已在建串遍内或预览/导出面派生；唯 hashtag 胶囊走 T1/T2/T3 三触发面事件链。新面 InlineDerive 为唯一派生遍，三消费面（块面建串/游程建串/didChange 重涂）同调；胶囊不能纯属性化的举证（圆角+描边+横向外扩非矩形底可表达，像素判读为断言面）与原子化托管形态见 §7.3。导出面 hashtag 为字面直出（无胶囊呈现），如实登记、处置归导出保真线。

## 五、数据四维逐维交代

- **实时性**：didChange 同拍同步命中块集 + RunMap 增量平移 + InlineDerive 派生重涂，无 TTL/重进面；结构 op 后 RunMap 整表重建在同一调用内完成；焦点/选区投递面（focusBlockId/pendingCaretOffset 等）保留、消费面换算到游程视图同拍生效。
- **准确性**：BlockState 为唯一真值、游程串为投影；runReloadGate 以逐块 (text, nodeVersion, type, fontEpoch) 签名守卫防呈旧（[248] RN248-2 锁字面形态）；RunMap 偏移恒由账本给出、消费方禁自算（RN248-1 锁映射单点与消费在位）。
- **完整性**：分隔符不属任何块、空块零长段不吞字；回读按 RunMap range 逐字回收；跨段变更经 replaceRunSpan 一次历史收口（pushHistory 恰一次）；落盘格式零变更、存量文档零迁移；退役面 grep 零残留（RN248-3 代码行普查）。
- **可靠性**：结构键全数在 shouldChange 编辑前拦截走模型单点；组字守卫防 marked 串入模型；didChange 长度对账失衡记 `EDIT run rebuild sync-mismatch` 并整游程重建兜底（决策行有账）；段级否决记 `EDIT sel run veto`（放行/否决双向有行）。

## 六、断言账（R51：随变更同批、入现行门禁、改判注血统）

- **新立 [248]**（RN248-1..7，随全量 verify 跑）：RunMap 单点与消费在位、runReloadGate 字面形态、退役四文件不存在 + 退役符号代码行零残留普查、DiagCoverage 新锚五件在位 + 退役锚七件零残留、段级否决在位、InlineDerive 单点 + 两建串面同调 + derive 记行、桥景新面断言名三件。
- **整组退役存根**（保留组号与存根回声、无断言，[183] 先例形态）：[50]、[51]（xsel 桥景锁）、[246]、[247]（选区锁写面/xdrag 锁）——锁的对象机制已整段退役，守旧形态即锁病灶，按 R51 改判为存根并注血统。
- **计数族改判**：构建接线 189→197（S1–S3）→193（S4 摘四文件），45+46 处引用同批改判；MS218-8 总遍数 191→199→195，血统链注释两笔续写；SR-5 基数注同步。
- **形态改判**（均注血统）：SD246-4（RunView 入锁滚写面允许集）、AU129-2/TF239-7（navFocus 取段锚放宽）、J14-6/J14-10（cardMenuBlockId 置位字面随本体迁 EditorModel）、HT236-2（派生单点 apply/refresh 三面实测形态）、HT236-6（片段类去 final）、DM45-5（doneTextUI 计数面 +Inline）、FD58-2（keyboardDeleteForward 普查 2→1）、SEL238-1/TF239-2（否决面改守段级新形态）、TF239-6（场景回读点改 runSegmentAllowed）。
- 静态门 verify_ios_static.sh 全绿（exit 0、✗ 计数 0）；[248] 在静态段边界之后，只在全量 verify 跑——本线未跑，归合流批（见 §八）。

## 七、类型检账与构建接线账

- **类型检**：全程两批合计 38 个文件次逐个 primary 真编译（构建同款参数）零 error——S1–S3 批 24 文件（含全部新文件与主要消费方）、S4/S5 批 14 文件（全部触及面）。过程中真抓修三处：RunDecor 初版三 error（片段类 final 不可继承/draw final 覆写/quoteBgUI 缺失）以去 final + 新增令牌解决；RunRow @State 触全仓禁令改 ObservableObject。
- **构建接线**：主遍 193、swift-frontend 总调用 195；DT46-6 集合对账（每遍输入集 == E、primary 集 == E）与 SZ216-2（primary 在遍内恰一次）复刻自查零差。接线纪律：克隆遍令牌行剔除自身 primary、普通输入补齐（RunRow 遍曾漏 MomentEditorTextCoordinator.swift 令牌行、已补）。

## 八、未跑面（归合流批，不作本线未竟面）

按验证合并跑口径：全量 verify_ios.sh（含 [248] 与主机侧组）与组版冒烟在合流树合并跑一次。本线未跑：全量 verify、桥景真机/冒烟复跑（editor_selection_crossline 新面、hashtag_pill_roundtrip 全 8 步、固定包 create/drag/delete_restore/recycle/ms_delete 相关场景）。本线已交：落码 + 本线定向断言（静态门全量普查面）+ 逐文件真编译 + 桥景代码面适配核查。

## 九、装机判读 5 点（执行说明，确认清单口径）

1. **跨行跨空行选区/复制**：编辑一篇含「长段—空段—短段」的备忘，长按段中起选出双手柄，拖尾手柄跨过空行至下一段——选区连续无跳变；点系统菜单「复制」，粘贴到文末，逐字对位：段间为单换行（空段处呈一个空行）。Diag 判读：拖选过程应有 `EDIT sel run <块id> loc/len/lines` 行随选区变化。
2. **hashtag 三臂成形**：① 直打 `#标签` 后回车——当拍成蓝色胶囊；② 拼音组字输入 `#标签` 提交——持焦状态下即成胶囊（不需辞焦）；③ 已成形胶囊删 `#` 后点别处辞焦——胶囊溶解为普通文本。Diag 判读：①② 应有 `EDIT hashtag derive` 或 `EDIT hashtag commit-form` 行，③ 辞焦后应有 `EDIT hashtag pills` 刷新行且标记归零。
3. **拾起快照浮层**：非编辑态长按一段文本——该段以快照浮层拾起（玻璃框同心、原位段高保留且内容淡出），拖动换位、松手落位；编辑态长按同段应走文本选择、不拾起。Diag 判读：非编辑态长按应有 `EDIT sel run veto <id> editing=0 allow=0`，编辑态应为 allow=1。
4. **todo 勾选 / callout 标题缘饰**：待办段左侧勾选钮点按命中切换完成态（文字删除线+变灰）；callout 段顶部标题行（图标+标题）呈现如旧、点按不误入正文编辑落点。
5. **列表嵌套呈现**：有序/无序列表序号与标记按全项序连续（含嵌套子项缩进与独立序号面），嵌套项编辑、回车增项、退格合并行为如旧；选区不跨嵌套界为已知界（设计稿 §六登记）。

## 十、已知界登记汇总

- 相邻两 MD 块之间不可跨选（R-1）；Shift 扩选不越游程界、Cmd+A 限本游程（D-2/D-3）；选区不跨原子块/嵌套列表界（既裁定）。
- codeBlock 非编辑态长按走原生起选、拾起仍经 BlockRow 引擎行（段级否决不对称，设计稿 §六）。
- 尾随空段光标高度小幅观感差；quote/callout 软换行多片段描边方接拼装（设计稿 §六）。
- 导出面 hashtag 字面直出无胶囊呈现（普查登记，归导出保真线裁量）。
