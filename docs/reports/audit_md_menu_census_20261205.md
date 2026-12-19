# MD 菜单逐项普查 + 根治报告（audit_md_menu_census_20261205）

> 状态：证据层历史记录（普查账）· 适用端 iOS · 最近核对 2026-12-05
> 结论状态：历史证据

线：audit/md-menu-census-20261205，基点 release/0.9.122 @ 29c32c62。
落码提交：**c656aa31**（已推送，ls-remote 对账一致）。
口径：菜单 group 0 全 20 项逐项 × 功能（双态设计）/ UIUX 渲染 / Diag / 桥景四维；
有问题才落码，整替不打补丁；待办对齐与 hashtag 呈现归 123 线（本线只记判读）；
Web 面只判读登记、不落码。

## 一、通读账（落码前全量实读）

- **菜单定义** MomentEditorModelSlashCmds.swift：SlashCmd/SlashCmds.all/rows/recents。
  group 0 共 **20 项** = heading1/heading2/heading3/paragraph/quote/todo/divider/
  bold/italic/highlight/hashtag/codeBlock/mathBlock/bulletList/numberList/callout/
  link/code/mathInline/strikethrough；group 1 卡片 5 项（双态豁免，归卡片线）。
  标题/副标题走五语键、图标走 Icons 集、iconScale 按 Marks.headingPointSize 梯度。
- **双态状态机** MomentEditorModelMd.swift：isMdEditing/isMdPreview 纯派生
  （type=paragraph ∧ mdKind≠none ∧ editing/focus 命中）；commitMdEdit（含 FR191
  撤销单点）；focusBelowMd；toggleMdTaskItem + taskMarkerOffset；beginMdEdit 三
  重载（末尾/源区间 mathStart）；mdSkeletonRanges/skeletonPrefixLen；
  materializeMdTrails；mdKind/mdBlocks（FFI md_classify 小写分类串 /
  md_parse_json 大写 serde 键树，缓存经 invalidateMdCache 单点失效）。
- **forge/执行体** MomentEditorModelSlash.swift：executeSlash 三入口单点
  （inlineActs 8 项分流 applyInlineSlash、列表整表换型、promoteListItem、
  mdActs 走 forgeMd、卡片四项 switch）；forgeMd（内容行集→骨架包裹→归一
  paragraph→落点）；applyLink（F-13 延迟剥离 + URL 校验）；headingEnter。
  MomentEditorModelSlashDetect.swift：updateSlash（token 判定/URL 抑制/可弹集
  = paragraph/todo/list-item）、openSlashBrowse、liveTextSelection。
- **回车分发**：RunCoordinator.enterDispatch 与 TextCoordinator 臂序同构
  （斜杠 > Shift > MD commit（无条件） > headingEnter > 空块退出 > split >
  空项退出列表 > insertLines）。
- **渲染** MomentMdBlockViews.swift（MdBlockView 递归：Heading 梯
  28/23/20/17/13/11 ×baseSize/16、Code 等宽、Quote/Callout/List 任务先序计数、
  Table、Footnotes 不传 editor/taskBase）；MomentMdViews.swift（MdRender.runs
  段→runs、MdSegsView 分组、inlineMathRanges 与 runs 同序）；
  MomentEditorText.swift:226 骨架弱化（次级色 + 字号 ×0.85，Marks.runs 回读
  不消费前景/字号已核）。Marks.headingPointSize 梯 1–4 与 MdBlockView 一致。
- **core 语义** crates/core/src/md.rs 实读：md_classify 整块单 kind；
  parse_md_document 块序列解析（脚注/链接定义抽取 + 行基址 threading，Math
  段带 start/end）；list_marker（md.rs:2422：缩进 ≤3、子弹 -/*/+" + 空格/制表
  符、有序 数字≤9 位 +./) + 空格/制表符）；task_split（md.rs:2569：内容以
  `[] `/`[x] `/`[X] ` 起首或整项恰为标记）；interrupts_paragraph（有序仅
  num==1 可打断段落）。
- **桥景** md_dual_state（MomentBridgeUITestMdDualState.swift，996 行）：14 步，
  仅 todo 走完 forge/commit/回编辑全环，heading 仅选区套用，其余项无步。
- **Diag** MomentDiagCoverage.swift editor 条目锚集含 EDIT md enter/branch/
  forge/commit/below/apply/task toggle、EDIT slash browse、SLASH open、MD parse。
- **core 探针实证**（tree 上临时测试 probe_census.rs 实跑后删除）：19 个形态
  的 classify/parse 树逐项取证，F1/F3/F4 的 proven 证据皆出于此（见第三节）。

## 二、逐项普查表（group 0 全 20 项）

图例：✓ 合规；✗ 本线已修；△ 登记（归他线/待裁决/minor 不修）；桥景列
「主」=md_dual_state、「新」=md_dual_state_cycles（本线新立）。

| 项 | 功能（双态/套用/往返） | 渲染 | Diag | 桥景 |
|---|---|---|---|---|
| heading1 | ✗ 混合块 strip 漏骨架/丢尾（F1c）→已修 | ✓ 28pt 梯 | ✓ | 主（选区）+新（全环） |
| heading2 | 同 heading1 →已修 | ✓ 23pt | ✓ | 新（全环） |
| heading3 | 同 heading1 →已修 | ✓ 20pt | ✓ | 新（全环） |
| paragraph（脱骨架） | ✗ rich/code 块脱骨架不成立、围栏尾随丢内容（F1a/F1c）→已修 | ✓ | ✓ | 新（detach 步） |
| quote | ✗ 混合块同 F1 →已修；△ 弱化只剥首层（F13）→已修 | ✓ | ✓ | 新（全环 + mixed 往返） |
| todo | ✗ 勾选序号与解析计数分叉五路（F4）→已修；△ 行钮/文本对齐呈现归 123 线 | △ 归 123 线 | ✓ task toggle | 主（全环）+新（序号对齐步） |
| divider | △ 骨架整行不弱化（F5，minor）→已修 | ✓ | ✓ | 新（divider 步） |
| bold | ✓ runs 标记路 | ✓ 字重两档 | ✓ apply | 新（inline 循环） |
| italic | ✓ | ✓ | ✓ | 新（inline 循环） |
| code（行内） | ✓ | ✓ 等宽 | ✓ | 新（inline 循环） |
| strikethrough | ✓ | ✓ | ✓ | 新（inline 循环） |
| highlight | ✓ == 包裹 | ✓ | ✓ | 主（选区行内）+新 |
| hashtag | ✓ 功能面（字面 # 前缀/wrapPre）；△ 正文呈现归 123 线 | △ 归 123 线 | ✓ | 新（inline 文本面） |
| codeBlock | ✗ 围栏语言重选丢失（F3）→已修；△ 回车口径分歧（F10）待裁决 | ✓ | ✓ | 新（全环 + 幂等步） |
| mathBlock | ✗ 单行 `$$x$$` 重套产嵌套坏形（F1d）→已修 | ✓ | ✓ | 新（全环 + mixed 步） |
| bulletList | ✗ 嵌套项换型丢内容（F1b）→已修 | ✓ | ✓ | 新（全环） |
| numberList | ✗ 起始号重选恒归 1（F3）→已修 | ✓ | ✓ | 新（全环 + 幂等步） |
| callout | ✗ 样式/自定义标题/折叠符重选丢失（F3）→已修 | ✓ | ✓ | 新（全环 + 幂等步） |
| link | ✓ 功能；✗ 成功/否决均无 Diag（F7）→已修 | ✓ | ✗→✓ | 新（inline 步含记行断言） |
| mathInline | ✓ $ 包裹并入双态；△ 定界符弱化缺位（F14，minor 登记） | ✓ | ✓ | 新（inline 循环） |

菜单三入口项集：① 打 / 面板 = 全集（group 0+1）✓；③ 浏览面板 = 全集 ✓；
② **选区浮条原含 group 1 卡片五项（F6）→已修**（收基础组，见 F6）。
渲染同路同形：渲染态与直建块共用 md_parse 派生 + MdBlockView 单点 ✓（无两路
分叉）；骨架弱化为活重算（reloadContent 单点）✓。

## 三、代码层故障清单（proven 为主，文件/行号以基点为准）

- **F1 strip/forge 混合块缺陷族（proven，根治对象）**：旧 stripMdLineRuns 只认
  五种纯 kind 且只取解析树首块——
  F1a 围栏+尾随段（"```\nx\n```\ntail"，classify=code、parse=[Code,P]）换项
  **丢尾随内容**；F1b 嵌套列表换项**丢嵌套项文本**（item.sub 不在顶层 segs，
  探针 nested-list 实证）；F1c 复合 rich 块 strip 恒 nil → 旧骨架（#/-/$$）
  漏成新骨架内字面文本、paragraph 项「脱骨架」不成立（探针 heading+tail /
  list+tail / mathblock+list 三例 kind=rich）；F1d 块文恰为 "$$x$$" 时 forge
  mathBlock 产 "$$\n$$x$$\n$$" 嵌套坏形。
- **F2 多段选区套用只落首段（proven，设计偏差）**：2026-12-05 17:07 裁定「多段
  选区逐段套用、跨原子块逐段跳过」；liveTextSelection 把终点钳在起始块内、
  applySlashFromSelection 只对起始块执行。Web 已落 op_md_apply_span 为对照。
- **F3 换项不保 callout 头与有序起始号（proven，幂等违规）**：forge callout 恒
  写 "> [!NOTE] "（源 style/自定义标题丢失；探针 callout-forge 实证 hello 被
  解析为自定义标题）；forge numberList 恒从 1 起（源 start≠1 丢失）。
- **F4 toggleMdTaskItem 行扫描与 core 任务判定分叉（proven，五路）**：① 围栏
  （```/~~~/$$ 区）内任务形行被计数 → 勾选翻到围栏内字符或真任务 miss
  （fence-then-task 形态）；② */+ 子弹不认（探针 star-task 有勾选）；③ 有序
  项不认（探针 ordered-task 有勾选）；④ 缩进无上限（≥4 缩进代码行误计）；
  ⑤ "- []x" 无空格误计（探针 task-nospace checked=nil）。呈现侧按解析树先
  序计数（taskCount 递归含嵌套），两侧序号契约由此而破。
- **F5 分隔线骨架弱化缺位（proven minor）**：mdSkeletonRanges 对 "---" 行回
  nil（整行皆骨架却不弱化；Web .md-skel 含分隔线）。
- **F6 选区条项集含卡片项（proven）**：mdBarLayer 选区条 ForEach(SlashCmds.all)
  含 group 1 卡片五项；有选区点卡片项 → executeSlash 卡片臂整块换节点、选
  区文本被丢弃（套用语义不成立）。
- **F7 applyLink 无 Diag 记行（proven）**：成功/校验失败均无 DiagLog，红线第
  9 条决策点覆盖缺口。
- **F8 桥景覆盖缺口（proven）**：md_dual_state 仅 todo 全环、heading 仅选区
  套用；其余项 forge/commit/回编辑全环无步。
- **F9（判读，无故障）**：编辑态内打 / 换项链完整（updateSlash 可弹集含 MD
  编辑中段落、executeSlash 先剥 token 再 forge）。
- **F10 原生回车口径分歧（登记待主线裁决，本线不改）**：原生 MD 编辑态回车
  = 无条件 commit（两协调器 MD 臂 + 桥景 "md enter commits no split" 锁定
  + 用户 16:43「回车生效」直裁）vs Web 丙线 AL 裁决（代码续行/空行提交、
  列表续项/空项退出）。改原生将同时撞用户直裁与已锁桥景——只登记两方出处。
- **F11（123 线面，只记判读）**：hashtag 功能面合规、呈现归 123；todo 双态
  功能面除 F4 外合规、对齐呈现归 123。
- **F12 脚注面缺位（既有登记缺口，再确认，不修）**：MdBlockView Footnotes 支
  不传 editor/taskBase → 脚注内任务不可勾、公式不可点（双态线报告 §八.2 已
  登记）；Footnotes 恒为解析树末位、不污染他块 taskBase。
- **F13 嵌套引用骨架弱化只剥首层（proven minor）→已修**：skeletonPrefixLen
  引用支只消费一层 "> "。
- **F14 行内定界符弱化缺位（minor 登记，不修）**：mdSkeletonRanges 只覆盖行
  前缀；$…$/== 定界符在编辑态不弱化（Web .md-skel 弱化 $ 定界符但仅挂载初
  值；原生弱化为活重算、面不同）。
- **F15 菜单无 table/footnote 项（判读非故障）**：core 可渲染手打表格/脚注，
  双端菜单均无此项，手打面渲染正常。
- 附带注记：quote 多行 strip 后源形归一（换行折空格）为解析器段落语义、渲
  染等价，非故障；单 Para rich 块（纯行内语法）维持走源 runs 原路——F-07 定
  案口径下转 runs 反丢预览保真，新 strip 入口已设守卫。

## 四、落码账（c656aa31）

1. **F1+F3（MomentEditorModelSlash.swift）**：stripMdLineRuns + mdTaskChecks
   **整段删除**，整替为 `stripMdContent(_:) -> MdStrip?` + `struct MdStrip
   { lines, calloutHeader, codeFence, listStart }`：mdKind≠none 门 + 单 Para
   rich 树回 nil 守卫 + mdParseJson 全树递归走查（Heading/Para 取 segs、Code
   取 code 逐行、Math 取 tex 逐行、List 逐项 segs+sub 递归摊平且勾选随项、
   Quote/Callout 逐子块递归、Divider 字面行、Table/Footnotes/未知回 nil 走
   源 runs 原路）。元数据仅由源首块决定（calloutHeader=源首行原文、codeFence
   =源首行原文、listStart=首 List 的 start）。forgeMd 改消费 strip：callout
   有头时头行整行成首行、无头维持首行 "> [!NOTE] " 旧形（Obsidian 语义：首
   内容行即标题槽）；numberList 用 strip.listStart；codeBlock 用 strip.
   codeFence 作开/闭围栏。
2. **F4（MomentEditorModelMd.swift）**：toggleMdTaskItem 逐行维护围栏态
   （fence (ch,n)：开行 ```/~~~ 镜像 core、闭行须全同符且数 ≥ 开数、单行自
   闭合不入态；inMath：$$ 独占行出入、$$x$$ 单行自闭合不入区；区内行跳过
   且置边界，错向恒落 miss 不落误翻）；新增 quoteStripped（逐层剥引用）；
   taskMarkerOffset **整替**为镜像 core list_marker + task_split（缩进 ≤3、
   子弹 -/*/+"、有序 数字≤9 位 +./) 且 num==1 ∨ 块边界、标记后空格/制表符、
   内容 `[] `/`[x] `/`[X] ` 起首或整项恰为标记）；新增 isBlockBoundaryLine。
3. **F5+F13（同文件 skeletonPrefixLen）**：分隔线整行弱化（trim 后 ≥3 同符
   独占行）；引用支改逐层消费（[!…] 标注判定仍仅首层）。
4. **F2（MomentEditorModelSlashDetect.swift + Slash.swift）**：liveTextSelection
   返回新增 endBlock；mdActs 项集**整替为类型单源** `EditorModel.mdForgeActs`；
   applySlashFromSelection 新增 span 前置分流（段级项 ∧ 非列表项 ∧ 选区跨段
   ∧ 两端皆 paragraph → applyMdSpan：逆序逐段 forgeMd、编辑态/落点归首段、
   pushHistory/recordRecent 各一次、记 EDIT md apply span）；选区套用区随
   体量锁拆分迁入 SlashDetect.swift（与 liveTextSelection 同文件）。
5. **F6（MomentEditorMenus.swift）**：mdBarLayer 选区条 ForEach 改
   `SlashCmds.all.filter { $0.group == 0 }`（浏览面板/打 / 面板保持全集）。
6. **F7（Slash.swift + MomentDiagCoverage.swift）**：applyLink 成功记
   `EDIT md link apply <id> sel=<n>`、校验否决记 `EDIT md link invalid <id>`
   （warn）；覆盖锚集补 "EDIT md link"。
7. **F8 新桥景 MomentBridgeUITestMdDualStateCycles.swift**（新文件，原景 996
   行不扩）：景名 md_dual_state_cycles、fixture.blocks、Driver 注册（EDT-20）。
   七步：block act cycles（块级十项 forge→真发回车 commit→行动作回编辑→往
   返逐字）、detach and divider、strip mixed roundtrips（标题+尾行/围栏+尾
   随段/嵌套列表/单行公式）、reforge idempotent headers（callout 头/有序起
   始号/围栏语言逐字不变）、toggle scan aligns parse（围栏内伪任务不入序、
   */有序项可翻、全文逐字断言）、inline act cycles（行内八项：标记四项验
   runs、包裹三项验文本、link 验 _link + 记行）、span apply across
   paragraphs（两段同套 + 编辑态落首段 + span 记行）。
   注册全套：build-app2.d 全 10 分片各加输入行、03-uitest 新增一 primary
   遍（bridge_uitest_mddualstatecycles.o）、10-tail 链接行加 .o、
   verify_ios.sh UITESTALL 28→29 件；落码后逐遍扫描全部构建清单断言每遍输
   入无重复文件名（122 教训口径，实测仅克隆遍新增、无重复）。

## 五、断言处置账（R51）

- **新组 [253] RD253-1..7**（verify_ios.d/11-g200-g217.sh 尾）：锁 strip 单
  点 + 旧名零残留负对照、MdStrip 元数据三键、toggle 围栏态/镜像要点、span
  单源 + applyMdSpan 在位、选区条 group==0 过滤、EDIT md link 双记行 + 覆
  盖锚、新景七步 label + 注册、菜单 20 项基线锚。
- **B25-E3-5 改判**（03-g025-g038.sh）：原锁 `func stripMdLineRuns` 计数 =1
  → 改指 stripMdContent 定义恰 1 + stripMdLineRuns/mdTaskChecks 零残留负对
  照，注释注血统（本线 + 双态线两代沿革并存）。
- **B25-11 目录普查改判**：want 集 41 → 42（+ md_dual_state_cycles），沿革
  注释加本线一行。
- **I5 CJK 门**：新景文件随 FILE_EXEMPT 立豁免（夹具字面量面，沿革注记）。
- **DC181-2 文件认领**：MomentDiagCoverage bridge 条目 files 补
  MomentBridgeUITestMdDualStateCycles.swift。
- **全仓计数锁改判**：新增一 primary 遍 → 文件遍数 197→198（SB-2/PD71-4/
  TM85-4/CS88/GS93-2/TS95/GS96-2/GS98-2..GS113-3/GS122-2/GS123-2/RB151/
  AP157-6/SP179-6/DC181-1/GH219/B16-23/SR-5 等失败锁逐锁改判）、总遍数
  199→200（MS218-8，沿革链集中注血统，照 [216] 先例）；未失败的 197 锁
  （计数面不同）不动。
- **SZ216 体量锁**：MomentEditorModelSlash.swift 一度 1053 行 → 选区套用区
  迁 SlashDetect.swift 后 946 行、Detect 329 行，双双在限内。
- 静态门结果：基线 STATIC ALL PASS → 落码后 **STATIC ALL PASS（含 [253]）**，
  零新红（中途 38 红全为计数/认领/普查类预期改判面，逐项处置如上）。

## 六、数据四维

- **实时性**：strip/forge/toggle/span 均为同步模型变换 + scheduleSave 单点；
  mdParse 缓存失效单点（invalidateMdCache）未动，无陈旧呈现面新增。
- **准确性**：strip 内容源 = md_parse_json 解析树（与渲染呈现同源同树）；
  toggle 序号镜像 core 解析计数（呈现 taskCount 同口径），不再两套判读。
- **完整性**：全树走查覆盖尾随段/嵌套项/引用子块，不丢不串；span 逆序逐段
  forge 使索引不位移；退役助手 grep 零残留（[253] + B25-E3-5 负对照双锁）。
- **可靠性**：未知块种/单 Para rich 守卫回落源 runs 原路；span 目标不足两
  段回落单段路；toggle 错向恒落 miss（Diag EDIT md task miss 可稽）；link
  成功/否决双记行补齐决策可稽面。

## 七、原生 ⇄ Web 差异清单（只判读，不落 Web 码）

1. **菜单项集**：Web SLASH_CMDS 24 项——headings 折为单 act "heading"（原生
   heading1/2/3 三项分列）；行内公式作 "formula" 项（原生 mathInline +
   mathBlock 两项）；Web 无独立 mathBlock 菜单项。
2. **回车口径**：Web 丙线 AL 裁决（代码续行/空行提交、列表续项/空项退出）
   vs 原生无条件 commit（用户 16:43 直裁）——F10 待主线裁决。
3. **strip/forge**：Web apply 线已落 op_md_apply（strip-then-wrap）+
   op_md_apply_span（多段逐段）——与原生本线同向同构；callout 首行覆写 Web
   已先修、原生本线补齐，两端行为已对齐。
4. **骨架弱化**：Web .md-skel 仅挂载初值（登记边界）且弱化 $ 定界符；原生
   为活重算、定界符未弱化（F14）——呈现面差异登记。
5. **hashtag 正文呈现**：Web 随待部署合流批改蓝字形；原生归 123 线——两端
   改判同口径、落地批次不同。

## 八、未跑面

- **桥景实跑**：md_dual_state_cycles 为 UITest 驱动景，须组版后在真机经桥
  实跑（归主线发布 E2E 增量包）；本线只交付景体 + 注册 + 静态锁。
- **primary 真编译**：本机内存实测约 212MiB（低于 1200MiB 开跑线），改动
  Swift 文件只做 `swiftc -parse`（Slash/Md/Detect/Menus/DiagCoverage/Driver/
  Cycles 七文件全过）。bundle 已送达 tree，但其内容在 tree 侧执行时触发运
  行时执行风险检查，按安全口径未检出、未构建——**tree primary 真编译未
  跑**，组版 tree 构建/冒烟为终判；若主线经用户批准后补跑，遍单已备
  （七个改动文件的 primary 遍可自 build-app2.d 抽取）。
- **core 探针**：probe_census.rs 为临时取证文件，tree/本机副本均已删除，
  不入仓。
- **全量门禁**：按合并跑口径归合流批，本线未跑 verify 全量/run_all。

## 九、F10 处置（续笔，2026-12-05 晚）

基点 f18d7f02；本线分支 audit/f10-enter-route-20261205（开工时新建，
未在原普查分支续笔，合流序归主线定）。§七.2「F10 待主线裁决」就此
结案：用户已裁双端统一 Web AL 口径——代码块编辑态回车续行、空行回
车提交；列表非空项续项、空项删行提交；其余 MD 块回车提交、普通段
回车换行、失焦不提交，均不变。

### 9.1 代码层故障（proven，落码前定因）

- 原生两协调器 MD 臂为「回车无条件 commitMdEdit」单形，与 Web
  mdEnterRoute（editor.js 约 786–848 行：shift 先行；code 按光标行
  空/非空分 commit/newline；list 经 mdItemOf 解析项形分 next-item/
  drop-commit/newline）分叉，即 F10 本体。
- Web mdCaretLine 对全文剥一尾随 \n（DOM 产物补偿）；原生按
  block.text 真值取光标行——真实文本行为等价，属 Web 侧伪影补偿，
  登记为微分歧、不落码。

### 9.2 落码账

- `MomentEditorModelMd.swift`：新增 `MdEnterRoute` 四路枚举、
  `mdCaretLine(before:after:)`、`mdListItem(of:)`（逐式镜像 Web 三
  正则：任务次项恒未勾选 `- [ ] `、子弹恒 `- `、有序 `.` 定界序号
  自增、标记后至多一空白归骨架）、决策单点 `mdEnterRoute(for:
  caretLine:)`（恒发 Diag `EDIT md route <id> kind=<kind> ->
  commit|newline|next-item|drop-item`）、执行单点 `mdEnterPerform`
  （三路模型侧执行；续行路回 true、由协调器本面记账放行）。
- `MomentEditorModelBlocks.swift`：新增 `mdSpliceText`（text+runs
  同位字符区间替换）、`mdEnterNextItem`（续项：pushHistory、插入
  "\n"+prefix、presentRun reason "md-next-item"、落点投递插入末
  尾）、`mdEnterDropItemAndCommit`（删光标行整行含一侧换行后经
  commitMdEdit 单点收口、presentRun reason "md-drop-item"）。
- 两协调器 MD 臂整替为调 `mdEnterPerform`（旧无条件 commit 臂退
  役、grep 零残留由 RD254-1 负对照锁）：TextCoordinator 续行 =
  feedUndoCheckpoint 后放行；RunCoordinator 续行 = 检查点 + 待同
  步账后放行（同其 Shift 支）。Shift 先行臂不入路由（两协调器原
  序保留）；硬件回车经 shouldChange 同路（handleKey 不消费普通回
  车，已核）。
- `MomentDiagCoverage.swift`：anchors 补 "EDIT md route"。

### 9.3 断言处置账（R51）

- 新增静态锁组 [254] RD254-1..6（verify_ios.d/11-g200-g217.sh）：
  路由/执行单点与两协调器同点消费、旧臂零残留负对照、四路名、项
  形镜像、两 op、Diag 锚、桥景两拍步在位。
- 桥景改判（注血统）：md_dual_state 步「enter commits to
  preview」label 保留（RD250-5 锁该字符串）、改两拍——第一拍续项
  断言 continued_text / still_editing_after_continue /
  no_split_after_continue（负对照），收敛后第二拍空项删行提交、
  沿原四断言（commit_logged / no_split / text_unchanged /
  dismissed_to_preview）；步「preview tap re-enters editing」同改
  两拍，终态 roundtrip_preview / roundtrip_text_verbatim 保留，
  其中间续项断言与上步 continued_text 同面重复、本批摘除（覆盖
  不缩：续项行为由上步 + 循环景双锁）。md_dual_state_cycles 的
  forgeCycle 加 contSuffix 表（bulletList "\n- "、numberList
  "\n2. "、todo "\n- [] "、codeBlock "\n"）与 continue_<act>_text
  / continue_<act>_still_editing 断言，codeBlock 终态文本 =
  want+"\n"、列表终态 = want。
- 逃逸核对：enter_split 的 MD 步用 heading（route=commit 不受影
  响）；md_dual_state 公式段步 kind=rich（commit 不变）；cycles
  divider 步 kind=divider（commit 不变）。
- SZ216 处遇：本线改动一度令 MomentEditorRunCoordinator.swift
  （1020）与 MomentBridgeUITestMdDualState.swift（1087）超限；以
  执行单点收口（mdEnterPerform）+ 场景共用体（sendEnter /
  enterTwice 自 MdDualState 迁入 UITestShared、两步改共用体）压
  回 1000 / 999，无豁免、体量锁绿。

### 9.4 验证与未跑面

- 改动 Swift 文件逐个 `swiftc -parse` 全过；verify_ios_static.sh
  全跑 STATIC ALL PASS（[254][255] 绿、零新红）。
- **primary 真编译未跑**：本机 MemAvailable 约 429MiB，低于
  1200MiB 开跑线（与普查线同口径）；组版构建（主线合流后）为终
  判。桥景 md_dual_state / md_dual_state_cycles / enter_split 的
  F10 两拍步实跑归组版后主线 E2E；全量门禁按合并跑口径归合流批。

## 十、桥景增补件（续笔：md_dual_state step 8 + enter_split step 5）

现象（主线 2026-12-05 22:24–22:33 桥景实跑）：md_dual_state 步
1–7 全过，步 8「tap below focuses next head」红——below_logged=
none、focus_on_next=nil、caret_at_head=-1。用户口径：先分级（探
针/桥量法 vs 产品 bug）、proven 才许动产品码。证据链如下。

### 10.1 证据链

1. **命中证据**：景中 tapBelow 是 UITest 锚动作，按其注册注释
   「驱动不构造命中事件」——它不经命中测试、直调具名入口
   focusBelowMd。故本跑只验「具名入口通道」，与真机手指路径无
   关。真机路径已全量通读：MdPreviewView 的 SpatialTapGesture
   （MomentMdBlockViews.swift 点按分工段）按内容底缘分工 below/
   enter、传视图活实例；MdPreviewView 唯一宿主为 BlockRow
   （MomentEditorBlockRow.swift 单点消费）；RunFormation.units
   对 mdKind≠none 段落恒判 .single（MomentEditorRunMap.swift）。
   真机路径代码层无缺陷检出。
2. **落点/注册证据（proven）**：同面 id "editor.blockRow" 有两
   注册点，动作集分叉——BlockRow 锚（MomentEditorBlockRow.swift）
   含 "tapBelow"，RunRow 成员锚（MomentEditorRunRow.swift
   anchorEntry）**无 "tapBelow"**（亦无 tapFace 族）。景以可选链
   `actions["tapBelow"]?(nil)` 调用：命中无此键的条目即静默落
   空——无 Diag、无状态变，与实跑签名逐项吻合。注册表语义
   （MomentBridgeUITest.swift）：同 (id, instance) 一条目、后注
   册属主胜、锚随 updateUIView 刷新。
3. **路径记行证据（proven）**：focusBelowMd（MomentEditorModelMd
   .swift）的 Diag 行在其身份守卫 `blocks.firstIndex { $0 ===
   block }` **之后**，守卫落空是全函数唯一的前置静默出口；同族
   具名入口 beginMdEdit 为 id 制且先记行、toggleMdTaskItem 为字
   段制，均无静默出口。若守卫因捕获实例非活表同一实例而落空，
   实跑签名与本跑不可区分。
4. **取证限制**：实跑窗口 Diag 未能复读——复核时桥为
   app_offline（2026-12-05 22:4x），Diag 为 app 内环形缓冲、不
   落盘；分级所据为父线回报的断言实值 + 上列代码证据。

### 10.2 定级

**桥面/可诊断性缺陷（proven 两条静默通道）；产品行为缺陷未
证。** 两条 proven 通道：① 同面两锚动作集分叉（桥面）；②
focusBelowMd 守卫落空不记行（红线第 9 条决策可读缺口）。实跑
中究竟哪条触发：**inferred**——现有证据不可再分，两条同批关
闭。focusBelowMd 落点逻辑本体（紧随块/列表首项/尾随新段 + 记
行 + 焦点赋值）与真机分工均无缺陷检出。

### 10.3 处置（桥面 + 可诊断性；产品行为不动、景步 8 期望不改）

- RunRow 成员锚补 "tapBelow" 动作（与 BlockRow 同体调
  focusBelowMd），两锚动作集对齐；RD255-1 锁两注册点各一。
- focusBelowMd 守卫落空补记行 `EDIT md below <id> ->
  stale-instance` 后再返回（行为零变更、决策点可读）；RD255-2
  锁。若后续复跑见该行，即为守卫触发的 proven 证据，届时再议
  id 制/身份制纪律分叉（beginMdEdit 为 id 制）——本线按分级口
  径不动产品语义。
- 新增静态锁组 [255] RD255-1..3；静态门全跑 ALL PASS。

### 10.4 enter_split 步 5 终判（景侧改判、产品码不动）

步 5「shift enter soft break」红判读为**景侧步间前提失效**
（proven by 通读）：步 3.5 已把尾块转为 MD 标题且提交辞焦，步
5 旧形仍借步 3 的尾块落点/焦点为前提、断言对标题尾块，而键入
实际落 liveTV 首段——soft_break_in_block 红，另两断言
（no_new_block / no_split_present）在实跑中为过，产品 Shift+
Enter 支无缺陷检出。改判：步 5 改为自带前提（对 liveTV 首段自
落焦、光标置段末后施键、断言对被键入块本身），label 与断言名
保留；RD255-3 锁。

### 10.5 未跑面

- 组版后桥景复跑：md_dual_state 步 8、enter_split 步 5（及 F10
  两拍步）归主线发布 E2E；primary 真编译同 §9.4。
