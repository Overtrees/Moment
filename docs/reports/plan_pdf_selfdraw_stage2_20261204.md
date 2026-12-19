# 实现计划：PDF 自绘阶段二——全块覆盖矩阵 + 换核（plan_pdf_selfdraw_stage2）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/pdf_chain_completion_20261207.md 取代

日期：2026-12-04。性质：阶段二第一段（计划落表），**本段不落产品代码**；落码（第二段）等主线给出 0.9.116 合并基点后另行启动。
前置事实：阶段一已装机验收过关（2026-12-04 20:17 桥 export_probe：`pdf_draw_*` 六项全绿、产物 214,170 B / 5 页 / 普查缺失 0、Diag `EXPORT pdf draw` 与 `layers censusMissing=0` 双行对齐）。
裁定输入（用户 2026-12-04 20:21，五项齐备、照此执行）：① 公式 = (a) SVG 栅格化 + TeX 源码真文本衬底；② URL 形图片 = 按最优自选（本计划 §三.2 定为有界异步预取 + 占位回落，含证据）；③ 链接注释 = 做、按最优实现；④ 双栏分页 = 既定口径（两列独立流、页数取大、逐页并排）+ 最优实现；⑤ 合并文档 = 逐篇起新页、各带本篇底色/背景/页眉。上下标沿用编辑面 Marks 口径（既定，近似面登记不变）。

## 一、通读账（落码前功课，逐面读透）

### 1.1 阶段一引擎现状（`MomentExportPdfDraw.swift` 846 行 + `MomentExportPdfDrawBlocks.swift` 583 行）

- 入口 `PdfDrawMaker.make(ctx:fileName:completion:)`：主线程异步回调、失败回 nil；引擎 `PdfDrawEngine.render` 同步直绘 `UIGraphics` PDF 上下文，End 后取数 + 产物守门（CGPDF 可解析且页数与流式计数一致才成功，SD237-7 锁序）。
- 流式器 `PdfDrawFlow`：页/光标单状态（`cursorY`、`colX=margin`、`colW=contentW`），原语齐备——`flowText`（CTFramesetter 逐帧分页、段底 decorate 回调）、`measureText`、`keepTogether`（break-inside:avoid 同集）、`drawSegment`（帧级 y 翻转单点 + run 装饰：底色矩形/删除线手工补线）、`drawCenteredLine`、`drawCover`。
- 纸面：Letter 612×792、四边距 45pt、内容列 522×702（设计报告 §三）。**注意**：此 45pt 是导出几何收敛线点名的平行提供者——收敛规格为内容总内缩单点 61.35 口径，该线正把本值与规格绑定（同批在飞）；阶段二落码基点（116 合并树）将含其成果，本计划不另立第二个数，落码时直读合并树现值（§六 B0 前置核）。
- 已覆盖块（真绘制）：heading（全级，`Marks.baseFont` 梯度）、paragraph（含 $…$ 切分、公式段 mono 原码顶替）、quote、todo、callout（五变体同路、色经 varsMap）、codeBlock（含超页分帧回落）、divider、decorative_divider、image（文件图/data: 图；http(s) 远图回占位）、imgTextCard、imageTextRow、页眉 chrome、逐页背景（T2）。
- 未覆盖（走文本降级 + `fallbackCount` 记账）：gallery、link-card、musicCard、attachment、video、embedCard、bulleted-list、numbered-list、未知块。双栏现为单栏拼接流（Diag `cols=flat`）；合并文档未接（`PdfDrawMaker` 只收单 `ExportContext`）。

### 1.2 快照规格真值（阶段二几何唯一据）

- 结构 CSS 单点 = `ExportTheme.css`（`MomentExportStyles.swift`，与 Web `EXPORT_SHELL_CSS` 同构、类名同名）；数值真值 = `ExportTheme.vars(dark:)`（令牌解析，含字号梯度 28/23/20/17、引用/提示 14、代码 13 mono、行距等效换算、胶囊高 `--pill-h`、页眉高 `--header-h`、半径 10/12/22/32/33、画廊间隙 `--media-gap`=4）。
- 块 DOM 构成单点 = `ExportBlocks.html`（原生快照生成器，逐臂与 Web `block_html` 同构）——矩阵每行的「快照构成」以此 + CSS 联读为准。
- 自绘主题 `PdfDrawTheme` 已与 vars 同源（令牌直取 + 计算标量解析），阶段二新块一律经 theme 取数，禁第二份数字（防漂移纪律，设计报告 §一）。

### 1.3 接口与消费方（换核面）

- 生产 `PdfMaker.make(html:fileName:completion:)`（`MomentExportPdf.swift`：离屏 WKWebView + `UIPrintPageRenderer` 单长页）。消费方实测五点：编辑页单篇（`MomentEditorModelDragExport.swift:267`）、多选单 PDF（`MomentHomeMultiSelect.swift:253`）、多选 ZIP 逐篇（同文件 :289）、桥探针两面（`MomentBridgeExportProbe.swift:229`、`:326`，后者为合并面）。合并 PDF 现走 `ExportHtml.mergedDocument(pageBreaks:true)` → 同一 PdfMaker。
- 阶段二换核形态：`PdfMaker` 类名与回调形态保留、内部换自绘（接口改收 `ExportContext` / 合并收 `[ExportContext]`），五消费面同批随迁；格式化器专属件（`PdfSinglePageRenderer`、WebView 打印链、落定轮询）按退役规矩删（§五）。

## 二、全块覆盖矩阵（逐块落表）

凡例：分页归属——「流」= 随文本流自然分页；「整」= keepTogether 整体块（超整页回落分帧，与阶段一 codeBlock 同式）；快照 `break-inside:avoid` 集（note-media / note-callout / note-link-card / attachment-card / img-text-card / img-text-row + 页眉）与自绘「整」集恒同集。字号/行距经 `Marks`/`PdfDrawTheme` 取数，下表只记结构与几何增量。

| # | 块型 | 快照构成与规格（CSS/DOM 据） | 阶段一现状 | 阶段二自绘落点 | 验收（夹具 + 判读） |
|---|---|---|---|---|---|
| 1 | paragraph | `.note-paragraph`，正文 16 / 行距 --line-body，段距 .65em；行内集见 #2 | 已绘 | 不动（回归面） | 既有普查 31 项不回退 |
| 2 | 行内集（粗/斜/删/码/高亮/sup/sub/链接/行内公式） | `Marks` 语义与编辑页同源；`mark` 高亮底 + 700；链接 accent + 下划线、`.link` 属性载 URL（`MomentMarks.swift:223`） | 已绘（公式段 mono 原码顶替） | 公式段换 §三.1 真形态；链接段加 §三.3 注释登记（绘制零改动） | 普查含 TeX 源码片段；注释检查（§五.3） |
| 3 | heading 1–6 | h1 28/700 --line-h1；h2 23、h3 20、h4–h6 同 --font-h4 17（快照口径，保真保留）；统一 margin 1.25em/0.4em、--line-h | 已绘（baseFont 梯度同路） | 不动；落码时逐级对读 baseFont 与 vars 梯度一致性（h5/h6 同 17 为快照既定形态、非缺陷） | 夹具补 h2/h5 各一，普查 + 视觉 |
| 4 | quote | 左栏 3px quote-bar + 内距 10/14、14pt、muted、半径 10 | 已绘 | 不动 | 既有 |
| 5 | todo | 圆钮 20（+3 顶距）、gap 10（文本 x+30）、已办 muted | 已绘 | 不动 | 既有 |
| 6 | callout（note/tip/warning/important/caution 五变体） | 垫 12/14、半径 12、1px 边、变体底/题色 `--callout-*-bg/icon`、题 700 + 下距 4、正文 14 / --line-callout | 已绘（五变体同路） | 不动；夹具补齐五变体各一（阶段一只验单变体） | 五变体视觉 + 普查题文 |
| 7 | codeBlock | pre 垫 12/14、半径 12、code-bg、13 mono / --line-code、pre-wrap | 已绘（含超页分帧） | 不动 | 既有 + 长代码跨页视觉 |
| 8 | divider | hr 1px border 色、段距 .65em | 已绘 | 不动 | 既有 |
| 9 | decorative_divider | 线—文—线（gap 12、secondary 色文）或无文整线 | 已绘 | 不动（两形齐） | 既有 |
| 10 | image（文件/data:） | 自然比、超列宽等比缩、半径 22、margin 8 | 已绘 | 不动 | 既有 |
| 11 | image（URL 形） | 白名单直出 `<img src>`（在线拉取、离线破图） | 占位顶替 | §三.2 预取命中绘真图（同 #10 几何）、未命中占位 | 预取夹具（可达/不可达两 URL）+ Diag 预取行 |
| 12 | gallery | `.gallery-grid`：2 列网格、gap 4、格图 cover 裁切、半径 22；空集出占位 | 降级 | 网格绘制：格宽 =(列宽−4)/2；行高 = 同行两图按格宽 aspect 高之大者、图 cover 居中裁切（CSS grid 行高口径）；整图集 keepTogether、超整页按行分帧（行底色无、直接续行）；单图/奇数尾图同规；空集占位面（同 #10 占位） | 画廊夹具（3 图混合比 + 1 URL 图）普查 aria 文案 + 视觉格位 |
| 13 | imgTextCard | 卡（边+玻璃底+半径 22）：图顶满宽自然比、说明 14 垫 12/14、空说明 muted 占位文案 | 已绘 | 不动 | 既有 |
| 14 | imageTextRow | 卡：左图 50% cover、右文 14 垫 12/14、min-height 181 | 已绘 | 不动 | 既有 |
| 15 | link-card | `.note-link-card` 半径 32、玻璃底：封面 aspect 2.4/1 cover（URL 图、§三.2 预取面）→ 体垫 10/14/12：题 14/700/1.4、小字副题（哔哩哔哩隐）、来源行（图标 + · + 来源，空不造）；整卡为 `<a>` 链 | 降级 | 卡绘制：轮廓/封面/三行文本逐项同左；整卡 keepTogether；卡面登记 §三.3 注释（卡 URL）；无封面省封面段；标题回退链 title→name→url→类型文案与快照同序（`linkCardHTML` 单点对读） | 链接卡夹具（有/无封面各一）普查题+来源、注释检查 |
| 16 | musicCard | 同 #15（`note-music-card`、来源图标 🎵 形、标题回退走音乐文案） | 降级 | 同 #15 落点（图标字形以文本绘，🎵/🔗 在 PDF 字体面可能缺字——落码时实测字形可用性，缺则以编辑页同形符号替代并登记） | 同 #15 |
| 17 | attachment（文件形） | `.attachment-card` 半径 32：行垫 16/20、图标 + 名（粗体档文件名）+ meta 小字（mime · 大小）+ 右侧下载提示文案；图片附件转 #10 图面 | 降级 | 卡绘制：整卡 keepTogether；图标 📎 同 #16 字形口径；名截断省略与快照 CSS（ellipsis 单行）同向——自绘以 CTLine 截尾实现；meta/提示文案同左；整卡登记注释面不挂（data: 下载链非可点语义、快照打印面同此实际形态，登记为对账结论） | 附件夹具（文件 + 图片附件各一）普查名/meta |
| 18 | attachment（图片形） | 转 `.note-attachment-image` 图面 | 降级（随块降级） | 按 #10 绘（块 file 解析同 `ctx.file(for:)`） | 同 #17 |
| 19 | video | `<video controls>`（URL 或 data:）；打印面无有效帧呈现 | 降级 | 占位面：半径 22 虚线边 + 居中文案——有源用编辑页视频面同文案口径、无源 `media.video_no_src`（快照占位同文案）；高 = 列宽 × 9/16（无自然尺寸真值时的统一口径，登记）；首帧抽取为异步面、不入同步生成链（与 §三.2 同纪） | 视频夹具（有源/无源）视觉占位 + 普查文案 |
| 20 | bulleted-list | ul：margin .4em、padding-left 1.2em、li 垫 2px 上下、项走行内渲染、嵌套递归入 li | 降级 | 列表绘制：悬挂缩进 = 1.2em×当级字号；标点圆点以图元绘（• 字形或圆点路径，落码定一）；项文本帧 x = 列左 + 缩进、宽随之；嵌套每级缩进累加；项间 2px；列表整体随流分页（项为最小分页粒、单项超页走 flowText 分帧） | 列表夹具（两级嵌套）普查项文 + 视觉缩进 |
| 21 | numbered-list | ol 同 #20，padding-left 1.4em；`start>1` 出 start（序号自 start 起算） | 降级 | 同 #20，标点为序号文本（`n.`），序号自 attrs.start 起、嵌套独立计数（快照递归同语义）；序号宽按当列最宽序号量、文本左缘对齐 | 有序夹具（start=3 + 嵌套）普查 + 序号视觉 |
| 22 | embedCard | 快照 = 编辑页兜底段落（纯文本、换行 `<br>`） | 降级 | 按段落面绘（纯文本 + withRhythm）；空文不绘（快照同） | 夹具一枚普查 |
| 23 | 独占块级公式（paragraph 的 mathBlock 落盘形） | `.math-display`：块居中、margin .75em、MathJax SVG；失败回 `.math-source`（--math-fail 色 mono 原码） | mono 原码顶替 | §三.1：栅格图居中绘 + TeX 衬底；失败回原码面（色/字体同快照 .math-source） | 公式夹具（行内 + 块级 + 坏 TeX）抽取含源码 + 视觉 |
| 24 | 未知块 | 编辑页降级纯文本、导出保正文行内渲染 | 降级（同向） | 维持现降级路（内容不丢、`fallback` 记账保留——换核后 fallback 仅余未知块与 embed 类，计数口径改判登记） | 既有 fallback 记行 |

### 矩阵外三面

- **混排行**：相邻块的段距由各块 advance 口径累加（阶段一已成形），新块（#12/#15–#21）各自 advance 与快照 margin 逐项对齐（gallery/卡类 margin 8、列表 .4em、callout .75em）。
- **整块超页**：统一回落分帧（codeBlock 已有形态推广至卡类：底色经 decorate 逐段绘）。
- **空文档/单块文档**：页眉 + 零块 = 一页成文（守门页数 ≥1 由构造保证）。

## 三、五项裁定的实现落点

### 3.1 公式（裁定 (a)）

- 链：TeX → MathJax SVG（`ExportMath` 既有生成面，快照同源）→ `MomentMathSvgRaster.rasterize`（编辑页同路）得位图 + 自然尺寸（SVG viewBox × rasterScale）。
- 绘：行内公式按基线对齐绘入行内（阶段二行内公式须走 runs 级图文混排——`flowText` 现以纯文本帧为粒，落码时以 `CTRunDelegate` 占位 run 承载图宽/高/基线偏移，装饰遍绘图；此为本项唯一新机制点，单列批次 B3 首步小样验通再铺）；块级公式居中单绘（宽超列宽等比缩、高按比）。
- 衬底：图绘同位以不可见文本算子写 TeX 源码全文（透明色/零 alpha 文本，CoreText 同写出面——0.9.108 承载前证同面），抽取判读 = 源码片段在位（普查口径）；源码即文本层，不另设 alt 通道。
- 失败：SVG 生成或栅格化失败 → 回 `.math-source` 面（mono + --math-fail 色原码，快照失败口径逐值同），Diag 记失败计数入 `EXPORT pdf draw` 行（新增 `mathfail=<n>` 字段、覆盖表登记）。

### 3.2 URL 形图片（裁定：按最优——有界异步预取 + 占位回落）

- 选择：**生成前异步预取**。证据：① 接口本为异步回调形（`PdfDrawMaker.make` / `PdfMaker.make` 皆然），预取段挂在同步渲染之前、不改任何消费方形态；② 导出总判据为当前页 1:1 复刻，在线图缺位即保真缺口，占位-only 与判据相冲；③ 风险面（离线/慢网）以有界纪律封顶后，劣化形态恰为阶段一现状（占位），不劣于不做。
- 纪律：仅取文档内经 `ExportURLGuard` 白名单的 http(s) 图 URL（图片块/gallery 项/卡封面同一预取池、按 URL 去重）；单项超时 3s、总上限 8s、单图字节上限 8MB（超限弃图回占位）；预取在后台队列、渲染回主线程（现行主线程口径不变）；结果以 URL→UIImage 注入渲染上下文（`ExportContext` 不变、经 maker 内部参数传递，不污染真值单点）。
- 记账：Diag `EXPORT pdf prefetch hit=<n> miss=<n> timeout=<n>`（覆盖表登记）；探针以本地可达 URL + 不可达 URL 双夹具判读。
- 不做：视频首帧、附件 data: 之外的远程取流（不在本项范围）。

### 3.3 链接注释（裁定：做，按最优）

- 机制：`CGPDFContextSetURLForRect`（UIGraphics PDF 上下文即 CGPDFContext 承载，当前上下文直调）。登记点两处：① 行内链接 run——`drawRunDecorations` 已逐 run 读属性（底色/删除线同遍），同遍读 `.link` 属性（`Marks.attributed` 已载 URL），把帧坐标 run 矩形换算页坐标后登记；② 链接/音乐卡整卡矩形（#15/#16 落点内登记卡 URL）。
- 口径：仅 http(s) 白名单 URL 登记（与 `ExportURLGuard.safeHttp` 同单点）；mailto 等其余 scheme 快照 `<a>` 虽出、打印面注释实际不成行——登记为对账项，阶段二只保 http(s)（与快照可点面等价）。
- 判读：探针新增注释检查——以 CGPDFDocument 读产物各页 `/Annots` 的 `/Subtype=/Link` 且 `/A/URI` 命中夹具 URL 集（§五.3）。

### 3.4 双栏分页（裁定：既定口径 + 最优实现）

- 口径：`ctx.columns` = [左栏, 右栏]（`columnBoundaryIndex` 切分、构造单点不变）。两列各自独立流：左列流完自有页序、右列同理；成文页数 = 两列页数大者；逐页并排——第 i 页同载左列第 i 页段与右列第 i 页段（阅读序与编辑页同向：同页先左后右、纵向推进）。
- 实现形态（最优）：`PdfDrawFlow` 泛化为「道（lane）」——每道独立 cursorY 与帧流状态、共享纸面与页生命周期；单栏 = 单道退化形（现行路径逐行等价、不另写第二套流）。列几何：列宽 =(522−24)/2 = 249、列距 24（`.export-columns` gap 24 同值）、左道 x=45、右道 x=45+249+24=318。页眉仍落第一页全宽流首（快照形态：页眉在 columns 之外、整宽）。背景逐页不变。
- 分页粒：道内沿用现行 flowText/keepTogether 全套（坐标按道 x/宽参数化——现 `colX/colW` 已为计算属性，泛化面收敛于此二点 + cursorY 按道分存）。
- 记账：Diag `cols` 字段由 `flat` 改判 `2`（双栏真流），判读面随 §五改判注血统。

### 3.5 合并文档（裁定：逐篇起新页）

- 形态：`PdfDrawMaker.makeMerged(ctxs:fileName:completion:)`（或 `PdfMaker` 换核后的合并入口）——逐 ctx 强制起新页（首篇除外）、每篇自带页眉 + 本篇底色/背景图/面纱（`beginPage` 已按 ctx 取背景，逐篇换 ctx 即成）、篇内流独立（双栏篇按 §三.4）。
- 纸面/边距全篇统一（现行纸面规格单点）。页数 = 各篇页数和。Diag 合并行：`EXPORT pdf draw merged docs=<n> pages=<n>`（覆盖表登记）。
- 与快照面对账：快照合并靠 `--merged-tail` 等 CSS 补丁中和单长页（历史欠账形态），自绘面原生分段、无对应物——退役时该 CSS 段的 PDF 消费方归零，HTML 合并出口自身仍用（不误删，§五.2 普查定界）。

## 四、（并入 §三.4/§三.5，不单列）

## 五、换核与退役清单（第二段落码批次 B5 执行）

### 5.1 接口迁移

- `PdfMaker` 保留类名与 completion 形态，签名改收 `ExportContext`（单篇）+ 合并 `[ExportContext]` 入口；内部 = 预取（§三.2）→ `PdfDrawEngine` 直绘；`make(html:)` 签名删除，五消费面（§一.3）同批改调用（编辑页/多选两面/探针两面）。
- `PdfDrawMaker` 并入 `PdfMaker`（平行样件使命终结、类删除，探针改调生产入口——探针与生产同路为换核后判读前提）。

### 5.2 退役普查（删前逐项查消费方，grep 零残留为据）

- 删：`PdfSinglePageRenderer`、`PdfMaker` 内 WKWebView 打印链与落定轮询全套（`settle*`）、`onRenderInfo` 格式化器读数面（探针改读自绘 Diag/回调新面）。
- 留：`ExportHtml` 文档生成（HTML 出口本体）、`@media print` CSS（HTML 文件被用户自行打印时仍是其打印面——PDF 出口不再消费它，此界在 B5 报告中以消费方普查坐实后再动 Styles 文件注释口径）、`mergedDocument` HTML 路径（HTML 合并出口在用）。
- 计数/锁改判（R51 注血统）：构建接线（PdfDrawMaker 删除与新文件入册的遍数账）、SD236/SD237 组按换核改判、`EXPORT pdf` Diag 锚与覆盖表条目随新字段（prefetch/mathfail/merged/cols=2）更新。

### 5.3 探针判读面改判（R51）

- 生成面切换：`export_probe` 的 PDF 制（单篇/合并）改走换核后 `PdfMaker`；`pdf_draw_*` 六项与生产判读合流（draw 即生产，不再平行样件）——检查名保留、判读对象改判注血统。
- 旧账四红销账判读：`pdf_text_body` / `pdf_text_controls` / `pdf_visual_body` / `pdf_long_tail` 的期望片段集不变、生成面换自绘后逐项复判——全绿即销账（文本层由 CoreText 写出面按构造可抽，阶段一普查已旁证）；任一仍红按新生成面重新定因、不回旧结论。
- 新增检查（随批次逐个入册）：五变体 callout、gallery 几何、link/music 卡、attachment、video 占位、列表（嵌套/start）、embed、公式（抽取 + 视觉）、链接注释（/Annots 读 URI 集）、URL 预取（hit/miss 双夹具）、双栏（cols=2 + 双列片段同页在位 + 页数 = 大者）、合并（逐篇页眉/底色采样 + 篇界页判读）。
- 夹具：`makeDrawSliceContext` 扩为全矩阵夹具（或新增 `makeDrawMatrixContext` 并存，普查期望集与夹具构造成对登记、负对照保留）。

## 六、落码批次（第二段，主线给基点后启）

- **B0 前置核**：合并树上先核导出几何收敛线成果（纸面边距单点值）与本计划 §一.1 记账的一致性；不一致先停报主线、不带病开工。
- **B1 文本族补齐**：列表（#20/#21）+ embedCard（#22）+ heading/callout 夹具面补齐（#3/#6 仅验不改）。新文件 `MomentExportPdfDrawLists.swift`（体量锁：Blocks 现 583 行，媒体族另册，见 B2）。
- **B2 媒体卡族**：gallery / link-card / musicCard / attachment / video（#12/#15–#19），新文件 `MomentExportPdfDrawMedia.swift`；字形可用性实测（🎵/🔗/📎）为本批首步。
- **B3 公式 + 注释 + 预取**：§三.1（CTRunDelegate 混排小样先行）/ §三.3 / §三.2 三件，机制新点集中此批、逐件小样验通再合。
- **B4 双栏 + 合并**：§三.4 lane 泛化（单栏等价回归为本批硬门）+ §三.5 合并入口（生产消费面仍走旧核，本批只入自绘平行面验）。
- **B5 换核 + 退役 + 判读改判**：§五全量；全量冒烟按合并跑口径归合流批（本线只做本批定向断言/探针）。
- 每批纪律：静态段全绿 + 改动文件真类型检（机位随双机分工）+ 本批探针增量真跑（桥面可达时）才算批收口；报告逐批续写本文件或分批附录。

## 七、四维交代（计划层）

- 实时性：生成仍为一次性链；预取段有界（3s/8s/8MB 三限）且记账，不引入缓存/驻留面。
- 准确性：几何与色值全经 ExportTheme.vars / PdfDrawTheme 单源；矩阵每行规格可回溯 CSS 行；纸面边距继承收敛单点（B0 核）。
- 完整性：未知块降级保内容 + fallback 记账不撤；合并逐篇分段不压平；预取失败回占位、内容面（文案）在位。
- 可靠性：失败回 nil + Diag 原因行口径不变；新增机制点（混排/注释/预取/lane）各有 Diag 记行与探针判读面（红线第 9 条：决策点有记行、链有桥检测路）。

## 八、装机判读法（阶段二收官，归 0.9.116+ 发布 E2E 增量包）

1. export_probe：`pdf_draw_*` 与旧账四红全绿、新增矩阵检查全绿、`fallback` 仅余未知块形态、Diag `cols=2`/prefetch/merged 行齐。
2. 用户实导三篇：《使用指南》（多块型）PDF 目检版式与编辑页同向；含公式篇抽取复制出 TeX 源码、链接可点；双栏篇逐页并排、合并导出逐篇起新页各带页眉。
3. 格式化器退役面：导出全程无 WebView 参与（Diag 无打印面记行）、旧 PDF 检查名判读对象已改判自绘（报告 §五.3 对账表随 B5 附）。
