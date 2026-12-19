# 设计报告：PDF 自绘渲染（CoreText 直绘 CGPDFContext）阶段一——设计 + 真机小样（plan_pdf_selfdraw）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/plan_pdf_selfdraw_stage2_20261204.md 取代

日期：2026-12-04。分支：`feat/pdf-selfdraw-20261204`（基线 = release/0.9.113 尖 `9dcf2fc1` + 定因线 PR234-12 可观测性升级 `0a558b1c` + bg 线背景覆盖修复 `ff45912e`，合流门 PASS @ `137aa01f`；两线锁号撞 PR234-12，合流改判 bg 探针锁为 PR234-13；探针文件双线合流后 1045 行破 SZ216，PDF 判读段拆分入册 `MomentBridgeExportProbePdf.swift`、构建接线全遍登记随迁）。
立项：用户 2026-12-04 15:28 裁 D1=B——文本层特征化缺失集（figcaption 全形态 / 标题@28 / blockquote 非裸形态）定因为打印格式化器内在行为（fix_pdf_probe_diagnosis §一，夹具宇宙内 proven、发射侧无罪），打印面内无根治点，用户裁自绘生成案一并收齐 T1/T2/T3。
推进纪律（用户 15:09 明令 + 0.9.112 教训）：两阶段——阶段一 = 本报告 + 最硬特征集小样、真机桥探针以 T3 普查口径验过才停报主线确认；阶段一未过关不铺全量代码。阶段二（全块覆盖 + 全面视觉等价回归 + 生产切换）归独立版本、不塞 0.9.114。

## 一、现行链全账（通读结论）

- 输入真值单点：`ExportContext`（标题/副行/头像/明暗/底色/背景图+面纱/双栏/块列/文件表/语言），三格式共用；生成器只读上下文。自绘渲染器与 HTML/MD 生成器平级消费同一上下文——布局来源 = 结构化模型本体，不经 HTML 中转（经 HTML 量测 = 回到格式化器行为面，本案即为其替代品）。
- 生产 PDF 单点：`PdfMaker`（`MomentExportPdf.swift`，打印面单次生成），接口 `make(html:fileName:completion:)`，消费方四点（单篇 EditorModel / 桥探针 / 多选单 PDF / 多选 ZIP 逐篇）。阶段一不切换生产路径：自绘以平行新件 `PdfDrawMaker`（`MomentExportPdfDraw.swift`）落地、只供探针小样调用；阶段二再行 PdfMaker 内部换核 + 接口改收 ExportContext（四消费面同批随迁）。
- 视觉规格真值：`ExportTheme.vars(dark:)`（令牌→字面值单点：色/字号/行距/字重/胶囊与页眉高）+ `ExportTheme.css` 结构规则（壳内距、块边距、卡面构成）。自绘主题的取数面与 vars 同源由构造保证、零第二份数字（防漂移纪律）：色/半径直取 vars 自身的令牌调用面（T.*UI / Radius、经 traits 按上下文明暗解析），仅计算标量（胶囊高 --pill-h、页眉高 --header-h）无令牌直达面、经 vars 字面值解析取数；ctx 侧色串（页底色/面纱色）经 CSS 色解析入 UIColor。
- 字体：与 vars 同调用点（Marks.dynFont / FontFactory / TitleTextField.fieldFont），pointSize 与行高自字体对象实测，不抄数字。

## 二、0.9.108 补绘考古（可复用面）

- **承载合规前证（proven，真机）**：乙案补录器以 CGPDFContext 重建页 + CoreText 字体绘不可见文本，PDFKit 抽取 textMissing=0——CoreText 向 CGPDFContext 写出的文本算子带合规嵌入子集字体 + ToUnicode，消费方（PDFKit/poppler）可抽。自绘全量走同一写出面，T3 按构造可达。
- **字体身份命门（proven）**：补录增量段自造字体名 /MomentSupp 在消费方字体解析面无落点、真机恒回落；改真系统名（PingFangSC-Regular）后解析成立。自绘字体一律经 FontFactory/Marks 工厂单点取真实字体对象，不自造名、不直造 UIFont（DT46-1 纪律）。
- **坐标配方**：CSS 左上原点 ↔ PDF 左下原点的 y 翻转 + 基线按 CTFontGetDescent 对齐——补录纯核心 `PdfTextLayerCore.rectMap` 已验此配方；自绘在 UIGraphics PDF 上下文（UIKit 坐标系）内对每帧施 translate/scale(1,-1) 后 CTFrameDraw，为同一翻转的帧级形态。
- **不复用面**：补录机制本身（量测 WebView + 只补缺失段）随 0.9.112 整链重构已整套删除、grep 零残留——自绘是全量直绘，不回头拼补录。

## 三、渲染模型

- **纸面（T1 真分页）**：Letter 612×792pt 固定纸面（与打印面纸面同尺寸）；页边距四边 45pt（≈ @page 16mm），内容列宽 522pt、页内容高 702pt。内容按帧范围自然分页：文本块以 CTFramesetter 逐帧推进（帧满取 visible range 续帧），分页点落在行界；单高页形态与 14400pt 悬崖自此退役。
- **保持整体块**（CSS break-inside:avoid 同集）：页眉、note-media、note-callout、note-link-card、attachment-card、img-text-card、img-text-row——先整块量高，余量不足则整块移次页；块高超整页时回落分帧（不丢内容）。
- **背景（T2 逐页一致）**：每页先行整页填 pageBg 底色；有背景图时逐页 cover 裁切绘图 + 面纱色按 bgVeilAlpha 匀色覆盖——与编辑页逐屏呈现同向（定因报告 §五 T2 产品口径建议）。
- **页眉 chrome**：只落第一页流首（合并文档逐篇起新页各带本篇页眉，见 §五）；构成与快照逐项同值——返回圆钮 46（玻璃底+边+chevron 字形）、头像 72 圆（自定义图 cover 裁切 / 恐龙线稿描边，path 数据与 DinoView.paths 同源、CG 解析器同 M/L/C 令牌集）、标题胶囊（高 --pill-h、半径 33、标题粗体居中 + meta 副行居中）、更多圆钮；页眉总高 --header-h、下距 28。
- **文本**：runs → NSAttributedString 不另写归因器——直用编辑面单点 `Marks.attributed(runs:base:baseColor:)`（标记 b/i/u/s/code/链接色与下划线/高亮底 + 粗体变体/sup·sub 皆为编辑页现行语义）+ `Marks.withRhythm`（段落行距倍数与标题字距、== 字面高亮染色），基准字体经 `Marks.baseFont(for:)`；行距在 CoreText 侧即编辑面 lineHeightMultiple 本体（同引擎同口径、无 CSS 换算面）。run 底色（高亮/行内代码/删除线底）CoreText 不自动绘制——帧绘制前按 CTLine/CTRun 几何逐 run 填圆角矩形再 CTFrameDraw；删除线 CoreText 同样不渲、按 run 几何手工补线（编辑面 TextKit 口径的近似、登记在案）。段落内 $…$ 公式段阶段一以 mono 原码面保内容（§五未决项）。
- **图片**：文件表 data: 解码（MediaDecode 单点）后按自然宽高比绘入列宽、圆角 22 裁切；卡面图同理（图文卡图顶两角随卡圆角、接缝直角——以卡轮廓裁切 + 图矩形覆盖达成）。
- **失败面**：任一环节失败（上下文字段缺失/解码失败/上下文创建失败）→ 回 nil + Diag 失败原因行，不产坏文件（与 PdfMaker 失败口径同形）。

## 四、与快照规格逐项映射（阶段一小样切片）

| 切片面 | 快照规格（CSS/vars） | 自绘落点 |
|---|---|---|
| h1 标题@28 | --font-h1（28 梯、700）、--line-h1 | dynFont(heading 1, bold, title1)，整段文本帧 |
| 段落行内集 | 粗/斜/删/码/高亮/sup/sub/链接 | runs 归因逐项（§三文本） |
| blockquote 嵌套 | quote 14、--line-quote、左栏 3px quote-bar、内距 10/14、muted 色 | 左栏矩形 + 内距文本帧（runs 含加粗嵌套段 + 换行次行） |
| figcaption（图文卡） | 卡：边框+玻璃底+半径 22；图顶、.itc-text 14 内距 12/14 | 卡轮廓填充/描边 + 图裁切 + 说明文本帧 |
| todo 已办/未办 | 圆钮 20（checked 填充 accent + ✓）、正文 16、已办 muted | 圆钮路径 + 文本帧（文本 x 偏移 30） |
| 图片块 | 自然尺寸、超列宽等比缩小（max-width:100%）、半径 22 | 同左 |
| 背景图全页 | .export-bg cover + veil（编辑页逐屏口径） | 逐页 cover + 面纱（§三背景） |
| 跨页分页 | （快照无此形态——T1 调优项） | 长段列自然分页 ≥3 页、尾标落末页 |

阶段二全块覆盖矩阵（标题 2–6 级 / callout 五变体 / 代码块 / 列表含嵌套与 start / 画廊网格 / 链接·音乐卡 / 附件卡 / 视频占位 / 分隔线两形 / embedCard / 双栏 / 合并分段）逐块按同一映射法补齐，本文不预写其几何细则——阶段二开工前以快照 CSS 为据逐块落表，避免无据先行。

## 五、阶段二衔接与未决项（点名登记，阶段一不擅自决）

- **公式**：快照经 MathJax 出 SVG（打印面下 SVG 无可抽文本、失败回原码面）。自绘候选两路：(a) SVG 栅格化绘图（编辑页 MomentMathSvgRaster 同路）+ 源码以真实文本算子衬底（抽取回 TeX 源码）；(b) SVG 路径级矢量复刻（成本高）。阶段二开工前请主线裁，阶段一小样不含公式块。
- **URL 形图片**：快照靠 WebView 在线拉取（离线即破图）；自绘为同步生成链，阶段二口径候选：占位面（编辑页无源面同文案）或生成前异步预取——阶段二定，阶段一夹具只用文件图。
- **链接注释（可点链接）**：打印面产物带链接注释、自绘默认无——阶段二以 CGPDFContext 注释面补齐列入覆盖矩阵（保真面对账项）。
- **双栏分页**：快照双栏为预切分双列并排；分页口径 = 双列各自独立流、页数取两列大者逐页并排（阅读序与编辑页同向），阶段二实现并以双栏夹具验。
- **合并文档**：逐篇起新页 + 本篇底色/背景/页眉（mergedDocument(pageBreaks:true) 的设计意图在自绘面原生实现，不再有单长页中和）。
- **sup/sub 度量**：CSS UA 口径（font-size: smaller + 基线升降）无单一 pt 真值——自绘不另取近似值、直用编辑面 Marks 既有口径（0.75× 字号 + ±0.35em 基线偏移，与编辑页所见即同一形态）；与快照 CSS UA 形态的细差登记为近似面、阶段二视觉回归时一并对账。

## 六、阶段一验收口径（过关定义）

小样经桥 export_probe 在真机实制（夹具 = makeDrawSliceContext：背景图 + 上表全切片 + 长段列），新增检查组 `pdf_draw_*`：

- `pdf_draw_made`：自绘 PDF 制成（字节 > 1000）；
- `pdf_draw_pages`：页数 ≥ 3（真分页实证，detail 回实测页数）；
- `pdf_draw_census`：**T3 普查**——期望集 = 夹具全部文本片段 31 项（页眉呈现题/副行、一级题、行内八段（正文/粗/斜/高亮/代码/链接/上标/下标）、引言四段、图文说明、已办/未办、段首标 ×12、尾标；单点 = 夹具 `drawCensusFragments`、探针同源消费），抽取文本双侧去空白归一后逐片段判在位，**缺失集为空**才绿（detail 回缺失集）；
- `pdf_draw_census_absent`：负对照——虚构片段必须缺失（防普查恒真）；
- `pdf_draw_visual`：末页 + 首页 OCR 并集判视觉片段（一级题/图文说明/尾标）在位（视觉对照通道）；
- `pdf_draw_bg_lastpage`：末页页底采样命中背景合成色 ≥65%（背景逐页覆盖，复用 pdf_bgimg_* 采样器、页位参数化）；
- Diag 判读行：`EXPORT pdf draw pages=<n> blocks=<n> fallback=<n> cols=<1|flat> size=<w>x<h>`（生成面）+ `EXPORT pdf draw layers censusMissing=<n> pages=<n>`（探针判读面）。

过关 = 上列全绿 + 既有 65+ 检查零回归（自绘为平行路径、生产面不动，回归面仅探针自身）。未过关即停报主线（附缺失集与 Diag 读数），不进阶段二。

## 七、四维交代（阶段一）

- 实时性：生成为一次性同步链、无缓存/驻留面；探针同趟实制即读。
- 准确性：主题/字号/底色全部自 ExportContext + ExportTheme 单源派生；普查期望集与夹具构造成对登记、负对照防恒真。
- 完整性：分页以帧范围推进、尾标锚点证内容零丢失；失败回 nil 不产半成品。
- 可靠性：自绘路径与 WebView 零耦合（新文件禁 WebKit 导入、静态锁守）；失败面 Diag 记行可审计；生产路径阶段一零触碰、回退面即现状。

## 八、阶段一落码账（2026-12-04 本机段收口）

- 新文件两件（体量锁内）：`MomentExportPdfDraw.swift`（793 行：PdfDrawTheme 主题 / PdfDrawMaker 入口 / PdfDrawEngine 纸面与解码 / PdfDrawFlow 页·背景·页眉·文本流核心）+ `MomentExportPdfDrawBlocks.swift`（584 行：逐块分发与绘制）。切片之外同流核心边际覆盖文本族块（标题 1–6 级 / callout / 代码块 / 分隔两形）与混排行；未覆盖块（gallery/link/music/attachment/video/embed/list）走文本降级保内容 + Diag fallback 计数，归阶段二矩阵。双栏阶段一单栏流（Diag cols=flat 记账）、合并文档归阶段二。
- 探针：夹具 `makeDrawSliceContext` + 期望集 `drawCensusFragments`（31 项）；判读 `pdfDrawContentChecks` 六检查入 ProbePdf；run() 串行第四制（PdfDrawMaker）、兜底 40s→60s；采样/OCR 器页位参数化（默认 0、既有三制零改动）。
- 锁与登记：新组 [236] SD236-1..4（渲染器落位/主题单源/Diag 登记/探针接线）；构建接线全遍登记（基数 178→180、总遍数 180→182、GS96-2 导出族 12→14 文件、计数锁 43+ 处同步改判）；DiagCoverage export 条目补两文件 + `EXPORT pdf draw` 锚 + `PDF draw failed` 决策键。
- 本机验证：verify_ios_static **STATIC ALL PASS**（含 [236]）；改动六文件（Draw/DrawBlocks/Probe/ProbePdf/Fixture/DiagCoverage）各自 primary 遍本机真编译**零 error**。
- 顺手定罪一处基线潜伏缺陷（拆分笔 137aa01f 遗留）：`injectingControls` 在 ProbePdf 标 private 而 Probe 本体跨文件调用——静态锁不查类型、本机段只编 ProbePdf 遍未显形；本线全改动文件真编译抓出，已放宽为 internal（行为零变更）。
- 待主线段：tree 组版出 ipa → 用户装机 → app 前台桥跑 export_probe 判读 `pdf_draw_*` 六项 + 既有检查零回归 → 阶段一过关判读与阶段二开工确认（本线停在此处、不自行进阶段二）。
