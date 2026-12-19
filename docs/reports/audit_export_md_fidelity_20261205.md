# 导出 MD 保真度全面排查（audit_export_md_fidelity_20261205）

> 状态：证据层记录——本线通读、定因与根治的落码账，形成于落码时点；装机判读以合流批桥景 export_probe 扩项首跑为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/verify_export_card_crosscheck_20261218.md 取代
> 原生分支：`audit/export-md-fidelity-20261205`（基点 release/0.9.122 尖 `29c32c62`）。合流/组版归主线，本线不自合。

基线：release/0.9.122 @ 29c32c62；分支 audit/export-md-fidelity-20261205。
范围：HTML / PDF / MD 三格式导出对 MD 语法全项（普查 group 0 二十项 + 行内全项）的渲染样式复刻度。判据 = 导出与当前编辑页状态一比一复刻（2026-12-03 定案 + 2026-12-05 细化）；达标跳过、未达标根治；PDF 五项阶段二范围只映射登记。

## 一、通读账

**原设计意图**：原生导出整链（2026-12-03 整链重写）以 Web export.rs 快照为对齐基准——ExportContextBuilder 组装上下文（标题/头像/模式/底色/背景/双栏/文件表/语言），三生成器同源消费：ExportHtml（ExportChrome 页眉 + ExportBlocks 块臂 + ExportInlines 行内单点 + ExportTheme 令牌变量与结构 CSS）、ExportMarkdown（源码形态）、PdfMaker（离屏 WKWebView 加载同一份 HTML → UIPrintPageRenderer 单长页，生产 PDF 与 HTML 同源同涨）。PdfDraw 自绘面是阶段一平行小样、非生产路径。导出几何为比例制（编辑页基准宽 393，PR234 比例总锁）。

**状态流向（本线关键事实）**：双态 MD 内容（122 起的主创作路径，/ 菜单 MD 语法项 + 行内套用）的**存储形态 = paragraph 块 + MD 源文本**——forgeMd 把块归一为 paragraph、骨架写进文本（MomentEditorModelSlash.swift:659 起；桥景断言 block.text == "- [] 买菜" 为实证）。编辑页呈现分两路：mdKind 派生（EditorModel.mdKind：paragraph 且 FFI mdClassify != "none"）→ MdPreviewView 经 core 解析树（MdBlockView）渲染；否则走游程文本视图。**导出三生成器只按 BlockState.type 分发、无任何 mdParse/mdKind/classify 消费**（落码前 grep 零命中）——解析树呈现在导出链整体缺席，此即 F1。

**全部消费方**：ExportBlocks.html ← ExportHtml.document / PdfMaker（生产 PDF）；ExportInlines.html ← ExportBlocks 各臂 + 卡面文本；ExportTheme.vars/css ← HTML 文档与 PdfDrawTheme（varsMap）；export_probe 夹具（MomentBridgeExportProbeFixture.makeContext）全为 typed 块构造，MD 源段落覆盖为零——112 项全绿仍漏检 F1 的量法根源。

**编辑页渲染真值来源**：MdBlockView（解析树节点全集与逐值形态）、MdRender.runs（seg → run 字典，与 ExportInlines.html 入参同形）、MdSegsView.groups（Image/display 公式分组规则）、HashtagScan + HashtagTagPaint（123 线终裁形：全段含 # 前景 glassLabelAccent、无胶囊）、Marks.headingPointSize（typed 标题梯，≥4 级恒 17）与 MdBlockView 硬梯（解析树 h5/h6 = 13/11）的双口径事实。

## 二、复刻矩阵（项 × 格式）

图例：✅ 达标（证据出处随注）｜🔧 未达标、本线已根治｜🗺 阶段二映射（只登记）｜≈ 登记近似

| 项 | HTML | PDF（生产=HTML 打印面） | MD |
|---|---|---|---|
| 标题 1–4（typed） | ✅ --font-h1..h4 = headingPointSize 梯（ExportTheme.vars 量得） | ✅ 同 HTML | ✅ mdRuns 出 # 前缀 |
| 标题 5–6（typed） | ✅ 恒 17 与编辑页 typed 口径同值 | ✅ | ✅ |
| 标题（MD 源段落） | 🔧 F1：旧为源字面 `# 标题` 入正文 → ExportMdTree 同树渲染 | 🔧 随 HTML 同涨 | ✅ 源直出即源形 |
| H1 下边线 | 🔧 CSS 缺 → 补 border-bottom 1px + padding-bottom 7px（嵌套面覆写归零，与 MdBlockView baseSize==16 才画线同规） | 🔧 随 HTML | — 源码形态无此面 |
| 段落/行内：粗/斜/下划线/删除线/行内码/上下标 | ✅ ExportInlines 与 core inlines_to_html 同构、探针 html_inline_marks/html_sup_sub | ✅ | ✅ mdRuns 标记保全 |
| 高亮 == | ✅ mark.moment-highlight（探针 html_highlight/md_highlight） | ✅ | ✅ == 字面保全 |
| 行内公式 | ✅ ExportMath SVG/原码回落（探针 html_math） | 🗺 打印面文本层归阶段二（现行红 pdf_text_* 同面） | ✅ $…$ 字面保全 |
| display 公式（块） | ✅ mathBlock 落盘形 + 解析树 Math 节点双路（探针 html_math_display） | 🗺 同上 | ✅ |
| hashtag | 🔧 F6：三导出面全无涂装 → ExportInlines.taggedText（HashtagScan 同点、资格同集、终裁蓝字形） | 🔧 随 HTML | ✅ 字面 `#文字` 保全（源码形态正解） |
| 链接 / Wiki | ✅ 白名单 <a>；Wiki 🔧 旧为裸文本 → .wiki-link 虚线 accent span（无跳转面不伪造 http 链） | ✅/🗺 链接注释归阶段二 | ✅ [文本](url) |
| 待办（typed） | 🔧 F2：文本臂丢行内标记 → runs 化（勾选面/已办删除线原 CSS 达标不动） | ✅（pdf_todo_* 探针在位） | ✅ - [x]/- [ ] |
| 任务列表（MD 源） | 🔧 F1 面：方形勾选面 .md-checkbox（checkBorder/checkChecked 令牌新补 UIColor 变体）；已办无删除线——编辑页 MdBlockView 同无，两面同形 | 🔧 随 HTML | ✅ 源直出 |
| 引用（typed） | 🔧 F2 文本臂丢标记 → runs 化；🔧 F3 面饰缺底/全边 + --quote-bg 误绑文字色令牌 → 正绑 quoteBgUI + CSS 补 background 与全边框 | 🔧 随 HTML（文本层抽取归阶段二现行红） | ✅ > 前缀 + mdRuns 保标记（原已优于 HTML 臂，本线未动） |
| 引用（MD 源，递归子块） | 🔧 F1 面：ExportMdTree Quote 递归（子块字号由 blockquote CSS --font-quote 承担） | 🔧 随 HTML | ✅ 源直出 |
| 标注 callout（typed） | 🔧 F4：标题 accent 字色冒充 → CSS 单点 15 bold textMain（--font-callout-title）；图标 ≈（SF 符号无 Web 字形等价、与 Web 快照同缺） | 🔧 随 HTML | ≈ 自定义标题不入 MD——BlockState 层即不存在（calloutTitle 只回 Lang 默认），非生成器丢失，登记 |
| 标注 callout（MD 源） | 🔧 F1 面：变体底 + **自定义标题经解析树保全**（优于 typed 面）；折叠 ≈ 恒展开（静态文档内容完整性优先，登记） | 🔧 随 HTML | ✅ 源直出（含自定义标题） |
| 代码块 | ✅ typed <pre><code> + CSS（--font-code/--line-code/codeBg/半径 12/1px 边）；语言不呈现——编辑页两面（MdBlockView Code、typed 块）同不呈现，双端同口径达标 | ✅ | ✅ 围栏自适应（探针 md_code_fence）；语言不带——同上口径 |
| 代码块（MD 源围栏） | 🔧 F1 面：ExportMdTree Code 节点 | 🔧 随 HTML | ✅ 源直出 |
| 列表（有序 start/嵌套） | ✅ listHTML（探针 html_list_start/html_list_nested） | ✅ | ✅（md_list_start/md_list_nested） |
| 列表（MD 源） | 🔧 F1 面：ExportMdTree List（ordered/start/sub 递归、任务项分流） | 🔧 随 HTML | ✅ 源直出 |
| 分隔线 | 🔧 F5：裸 <hr> 落 UA 默认边 → .note-divider 渐变类（typed 与解析树两臂共用；装饰分隔线自有规则不受牵连） | 🔧 随 HTML | ✅ --- 源形 |
| 表格 | 🔧 F1 面：此前无任何导出面 → ExportMdTree Table + .md-table（th 12 bold muted、td 14、align 列对齐、cell 纵 9 横 12、卡面底/半径 12/1px 边，逐值对 MdBlockView） | 🔧 随 HTML（分页归阶段二双栏/长尾面） | ✅ 源直出（表格源形即 MD 表格语法） |
| 脚注 | 🔧 F1 面：ExportMdTree Footnotes（顶边线、序号按位序、↩ 回链、13px --font-foot） | 🔧 随 HTML | ✅ 源直出（定义行保全） |
| 图片（MD 源段内） | 🔧 F1 面：segsHTML 分组同 MdSegsView（Image 独立成图、attachment:// 与 fileId 经文件表 data: 内嵌、URL 白名单、占位回落、radius 10） | 🗺 URL 图预取归阶段二 | ✅ mdImg 同口径（文件/URL/附件三路） |
| 上下文：浅/深、字号档、字重两档、五语、双栏、自定义背景 | ✅ 既有面达标（ExportTheme 当刻量 FontHub 类别、--font-weight-body 两档、columns 不压平、bgImage/bgVeil 面；探针 html_theme_mode/html_font_vars/html_columns/html_bg_* 在位），本线未动 | 🗺 双栏分页/合并起页归阶段二 | ✅ 同上下文消费 |
| 卡片块（画廊/图文/音乐/链接/附件/视频/嵌入） | ✅ 既有面达标（探针逐项在位），非本线项集、未动 | ✅ | ✅ |

**PdfDraw 自绘面（非生产）**：drawParagraph 同为 type 分发、无解析树派生（MomentExportPdfDrawBlocks.swift:67）——🗺 **阶段二换核门登记**：B5 换核（PdfMaker 保类名改收 ExportContext）后自绘面转生产时，MD 源段落必须经与 ExportMdTree 等价的树派生，否则 F1 在该面回归。阶段二启动时须把本条列入 B5 验收点。

## 三、故障清单（文件/行号为落码前基线位）

- **F1（proven，根面）**：导出三生成器无 MD 解析树消费。MomentExportBlocks.swift default 臂只按 type 走 runs；MomentExport*.swift 全域 grep mdParse/mdKind/classify 零命中。后果：122 起主创作路径（/ 菜单全部 MD 语法项 + 行内套用）的产物导出 HTML/PDF 时源符号字面呈现（`# 标题`、`- [] 待办`、`> 引用`、围栏原文）。双态线报告 fix_editor_md_dual_state_20261205.md 全文未提导出（grep 零命中）——导出链从未适配双态。探针量法同罪：夹具全 typed 块（MomentBridgeExportProbeFixture.swift makeContext 构造面），MD 源段落覆盖零。
- **F2（proven）**：typed quote/todo 两臂走 b.text 纯文本（原 MomentExportBlocks.swift:22/:47），行内标记全丢；且与原生自身 MD 臂矛盾（MD quote 走 mdRuns 保标记）。
- **F3（proven）**：引用面饰缺位——blockquote CSS 无 background、无全边框（原 MomentExportStyles.swift CSS blockquote 行）；--quote-bg 被赋值为 css(T.quoteTextUI)（文字色令牌充背景值，原 MomentExportStyles.swift:31），且 CSS 从未引用该变量。编辑页真值：quoteBg 底 + 1px borderSoft 全边 + 左条 3 quoteBar + padding（MdBlockView Quote / T.quoteBgUI @ MomentTokens.swift:187）。
- **F4（proven）**：typed callout 标题以 --callout-{v}-icon accent 色行内充字色、无图标、字号随正文 14（原 callout 臂）；编辑页 = 图标 18 bold accent + 标题 15 bold textMain（MdCalloutView / fidelity 报告 §3.2）。
- **F5（proven）**：divider 裸 <hr> 无任何 CSS 规则 → UA 默认 inset 边；编辑页 = 渐变线高 1、纵距 6（MdBlockView Divider / typed 分隔块同形）。Web 快照 CSS 同缺 hr 规则——按 2026-12-05 新判据以编辑页真值为准修原生面，Web 面不在本线范围（主线登记）。
- **F6（proven）**：hashtag 导出全缺——ExportInlines、core inlines_to_html、Web export.rs 三处皆无 tag 处理，HTML 导出只有字面 `#文字` 无色无形；编辑页经 HashtagTagPaint 涂装（123 线终裁形）。
- **F7（inferred→已处置）**：MD 解析树 h5/h6 字号——Marks.headingPointSize（≥4 恒 17）与 MdBlockView 硬梯（13/11）双口径并存于编辑页自身；导出按呈现面分工：typed 标题走 --font-h4（17）、解析树标题由 .md-tree 作用域 --font-h5/--font-h6（13/11）承担，各自同形。
- **F8（proven，量法）**：export_probe 对 MD 源段落、表格、脚注、hashtag、带标记 quote/todo 五面零覆盖（检查名全集核对：html_/md_ 共 59 + pdf_ 41 + 背景/像素面，无 html_quote/html_md_*/html_tag 任一）。

## 四、落码账（整替与退役）

基点 29c32c62，改动 7 文件：

1. **MomentExportBlocks.swift**（373 → 679 行）：default 臂分发整替——paragraph 先经 ExportMdTree.isMdSource（与编辑页 mdKind 同门：mdClassify != "none"）分流同树渲染，再落既有 displayTex/runs 路（行为对非 MD 段落逐字不变）；新增 `enum ExportMdTree`（与 ExportBlocks 同文件、独立模块——**未新建文件的取舍**：新建文件须 +1 构建遍并连带约 41 处文件计数锁改判，与在跑的 123/普查两线同值改判必然三方冲突；本文件落码后 679 行、体量锁内，渲染器以独立 enum 成模块，登记此取舍供主线合流时复核）；quote/todo 两臂整替为 runs 行内渲染；callout 标题行内 accent 字色退役、收归 CSS；divider 臂改 .note-divider 类。ExportMdTree 节点集与 MdBlockView.content 同集（Heading/Para/Code/Math/Quote/Callout/List/Table/Footnotes/Divider），segs 分组与 MdSegsView.groups 同规，行内统一 MdRender.runs → ExportInlines.html 单点。
2. **MomentExportInlines.swift**：新增 taggedText（HashtagScan 同点扫描、资格 = 非链接/非删除线/非行内码，与编辑页 eligible 同集；终裁形 = 全段含 # 的 accent 色 span，与 123 线编辑面整替同值——本线基线 122 的编辑面尚为胶囊形，合流后以 123 终裁为准、两面自动一致，此点请主线在合流账中点名）；wiki 段出 .wiki-link span。
3. **MomentExportStyles.swift**：--quote-bg 正绑 quoteBgUI；新增变量 --label-accent / --check-border / --check-checked / --font-h5 / --font-h6 / --font-callout-title / --font-foot（全部经令牌/dynFont 当刻量得、零写死色值字号）；CSS：blockquote 补底与全边、h1 补下边线（嵌套面覆写归零）、.callout-title 收归（15 bold textMain）、新增 .note-divider / .mn-tag / .wiki-link / .md-tree h5·h6 / .md-para / .md-image / .md-task·.md-checkbox / .md-table 全套 / .md-footnotes 全套。
4. **MomentTokens.swift**：补 checkBorderUI / checkCheckedUI 两 UIColor 变体（与 Color 版同值、按既有变体同式；紧凑书写保体量——该文件落码后 999 行、余量 1 行，合流注意见 §七）。
5. **探针**：Fixture 新增 makeMdContext（MD 源段落逐语法各一 + 带标记 typed quote/todo）；判读本体 mdChecks（15 检）迁入 Fixture extension、Probe run() 留调用点——连带 bodyMarkup/metaInsidePill 两判读辅助同迁（Probe 本体原恰 1000 行临界、迁后 968；Fixture 722）。探针总项 112 → **127**。
6. **verify_ios.d/11-g200-g217.sh**：新增静态组 [254] EX254-1..8（组号避开 123/普查两线已占的 [253]）；EX217-3 改判（见 §五）；EX217 探针读面补 Fixture 文件（改判注血统、判据逐字不变）。

## 五、断言处置账（R51）

- **新增**：静态组 [254] EX254-1..8（分发单点/节点全集/两臂 runs 化负对照/标注标题面/引用底色正绑/ H1 线与分隔线/标签涂装/探针扩项），入静态段随门禁同跑，本线实跑通过。
- **新增行为断言**：export_probe +15 检（html_md_heading/inline/tag/task/quote/code/callout/table/divider/math_display/list_nested/footnote、html_quote_marks、html_todo_marks、md_md_source_form），归合流批装机首跑。
- **改判**：EX217-3 no-dead-ref——机制变更（解析树图片须消费 attachment:// 前缀并解析为 data: 内嵌）后，旧「字面全域零出现」判据会误杀解析点；改判为「切除 ExportMdTree.imageHTML 剥除位后零残留 + 剥除位正向在位」，原判据意图（生成面不发射死引用）不变，血统注已写入断言处。EX217 探针拼接读面补 Fixture（迁出所致、判据逐字不变，注血统）。
- **计数锁**：本线零新增文件、零构建遍变更——MS218-8 总遍数（199）与逐文件基数（197）均未动，与 123/普查两线的同值改判不叠加。
- 静态门实跑：verify_ios_static.sh **STATIC ALL PASS**（含 [254]、改判后 EX217、SZ216 体量锁），零新红。

## 六、数据四维

- **实时性**：导出为当刻快照生成——ExportMdTree 在导出调用内同步解析（mdParseJson 同 FFI 点）、ExportTheme 变量当刻按 FontHub 类别量得，无缓存陈旧面。
- **准确性**：分发门与编辑页 mdKind 同一 FFI 分类单点；解析树与编辑页同一 core 解析器；行内派生同一 MdRender.runs；色值/字号全走令牌与 dynFont 当刻解析，CSS 零写死。
- **完整性**：未知节点出空串与编辑页 EmptyView 同为不呈现；图片三路（文件表/URL 白名单/占位）不留死引用；折叠标注恒展开保内容；脚注定义经文档级抽取保全（未被引用的定义按 core 口径回 Para，与编辑页同行为）。
- **可靠性**：mdParseJson 失败回空树 → html() 出空串、块级由 displayTex/runs 旧路兜底的顺序不变（分发失败不吞内容：classify 判否即走旧路）；公式失败回 .math-source 原码面（既有确定性回落）；探针否定断言经 bodyMarkup 收口（迁出后同规）。

## 七、未跑面与合流注意

- **改动 Swift 文件逐个 primary 真编译未跑**：本机 MemAvailable 约 427MiB（全模块 primary 遍峰值远超），六文件仅 swiftc -parse 全过——类型级终判归合流批 tree 构建（与普查线同处置）。重点风险点已逐个自查：mdClassify/mdParseJson 全局 FFI 签名与 MomentEditorModelMd 用法同式；MdRender.runs(_:) 入参 [Any]；mdChecks 闭包签名 (String, Bool) -> Void 与调用点包装同式。
- **export_probe 15 新检未实跑**：归 123 合流批装机首跑（组版门后桥景增量包点名）。其中 html_md_inline/html_md_tag 依赖 mdClassify 对「仅行内语法段落」判 != "none"——此系双态模型成立前提（census 景 md_dual_state_cycles 行内八项同依此门），若装机首跑红，先查分类门、勿先疑渲染器。
- **MomentTokens.swift 999 行**：距 [216] 锁仅 1 行——后续任一线再往该文件加行必先拆分，主线合流时请点名。
- **Web 面**：F5 的 Web 快照同缺（hr 无规则）与 Web 正文 hashtag 终裁形跟进属 Web 合流批口径（主线已登记），不在本线。
- PDF 阶段二启动门不变（123 合流装机判读后）；本报告 §二的 PdfDraw 换核门登记须随阶段二 B5 验收点带入。
