# 方案评估报告：PDF 甲支修复——打印面等价性核查与停报裁定（fix_pdf_text_layer）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/refactor_pdf_single_pass_20261204.md 取代

日期：2026-12-03。分支：`fix/pdf-text-layer`（基点 `release/0.9.107` 尖 `4698dfdd`，工作区 Moment-pdf-textlayer）。
触发：0.9.107 装机桥验 export_probe 57 项定叉——`pdf_visual_body` PASS、`pdf_text_body` 红，Diag `EXPORT pdf layers textMissing=3 visualMissing=0`，**甲支坐实（proven）**：h1「一级题」/ quote「引言」/ imgTextCard「图文说明」三段画进了 PDF 但不进文本层，属 `WKWebView.createPDF` 文本层保真缺陷；绘制侧乙支已排除（定因全文见 docs/reports/fix_pdf_text_body_20261203.md）。
本线任务：评估候选修法「PdfMaker 改走 viewPrintFormatter 打印面」的等价性；行为等价为底线（pdf_visual_body 与其余 56 项判据全保），有等价性缺口则停报主线裁、不硬上。
**结论先行：打印面存在实证等价性缺口（分页形态），按任务书裁定停报——本线不落产品代码，只交本评估 + 两条替代路线，待主线（甲/乙）裁定后另线落码。**
证据分级：proven = 源码逐行实证 / 设备断言互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已登记待验。

## 一、现行链读码账（proven，逐文件）

- **生产单点**：`PdfMaker`（rust/apps/ios/app/MomentExportPdf.swift，全 64 行）——离屏 `WKWebView(frame: 612×792)` + `loadHTMLString` → `didFinish` 后 `createPDF(configuration: WKPDFConfiguration())`（默认配置、rect 未设）→ Data 落临时目录回 URL。失败两路各一条带原因 Diag（`PDF make nav failed` / `PDF make create failed`，AU54-4 锁各恰 1）。
- **消费方四点**（接口同形 `make(html:fileName:completion:)`，全部经自持强引到回调）：单篇 `EditorModel.exportPDF`（MomentEditorModelDragExport.swift）、桥探针 `BridgeExportProbe.run`（MomentBridgeExportProbe.swift）、多选单 PDF 与多选 ZIP-of-PDF 逐篇串行（MomentHomeMultiSelect.swift）。换渲染核只动 PdfMaker 内部，四消费面接口可不变。
- **输入文档**：`ExportHtml.document / mergedDocument` 与 HTML 出口同一份快照文档；合并 PDF 走 `mergedDocument(pageBreaks: true)`——第二篇起 section 内联 `page-break-before:always`，**该设计只在分页渲染下有意义**（见 §三.3）。
- **样式面**：`ExportTheme.css`（MomentExportStyles.swift）尾段含 `@page{size:auto;margin:16mm}` 与 `@media print{…}`（shell padding 改 24px 44px、页眉 width:100%/margin-bottom 22px/break-inside:avoid、卡面类 break-inside:avoid、print-color-adjust:exact）。createPDF 走屏面布局、不消费该面（与下条单页实证互证）。
- **现行分页实证（proven，设备）**：0.9.106 装机同跑 `pdf_pages=1`——24 块全块型夹具经 createPDF 产出**恰一页**（单长页容纳全文，页高随内容），`pdf_made` 102150 B、其余 PDF 面判据（bg/images/title）皆在此单页上成立。0.9.107 装机 `pdf_visual_body` 的六片段 OCR 亦在此单页（首页 = 唯一页）上全过。
- **全仓无打印面先例（proven）**：`UIPrint / viewPrintFormatter / UIPrintPageRenderer` 全仓 grep 零命中——打印面是全新机制、无既有消费形态可复用。
- **链接面**：主链链接行（build-app2.d/10-tail.sh）已含 `-framework UIKit`，UIPrintPageRenderer/UIPrintFormatter 无需新增框架。

## 二、打印面机制核查

| 核查项 | 结论 | 级别 |
|---|---|---|
| 打印面是否消费 `@media print` | 消费——`viewPrintFormatter()` 走 WebKit 打印布局，print 媒体规则按平台语义生效（shell 44px 内距、break-inside、print-color-adjust 随之生效） | proven（平台语义） |
| `@page` size/margin 谁作主 | iOS 上由 `UIPrintPageRenderer.paperRect / printableRect` 作主，CSS `@page` 不是驱动源——纸面与页边距须由渲染器参数复刻（612×792 + 16mm ≈ 45.4pt 四边 inset） | proven（API 设计） |
| 打印面文本层 | 打印管线以文本绘制算子出字（真字形 + 编码映射），是 createPDF 之前多年通行的「WKWebView 出可搜索 PDF」正道，对甲支病灶（画了但文本层缺）正对症 | inferred（机制对症；本线无设备面实测，须组版首跑证） |
| 离屏 formatter 空白风险 | 社区多例报告：WKWebView 从未入视图层级时 `viewPrintFormatter` 可产空白/零页，常见解为临时挂入 key window 隐藏渲染。PdfMaker 现行 WebView 从不入层级——打印面落码必须带挂载处置，且该风险只能装机证伪 | inferred（风险登记） |
| 打印布局列宽 | printable 宽 = 612 − 2×45.4 ≈ 521pt，再扣 print shell 内距 44px×2 → 文本列 ≈433pt；屏面列宽 ≈ 612 − 32 = 580pt。列变窄 → 折行变密、内容只更高（分页测算见 §三.1） | proven（样式与几何账） |

## 三、等价性逐项对账（底线：pdf_visual_body 与其余 56 项判据全保）

### 三.1 决定性缺口：分页形态（proven）

- 现行 = **单长页**（§一实证）。打印面 = **Letter 分页**（612×792、printable 高 ≈701pt）。
- 夹具内容量：24 块在屏面已成一长页（页高远超 792pt）；打印布局列更窄（§二），内容只更高。仅页眉（--header-h ≈167pt 起）+ 前段块序已逼近/越过一页 printable 高，**第 16 块 imgTextCard「图文说明」与第 19 块 link-card「示例站」不可能落在第一页**。
- `pdf_visual_body` 判据 = **首页**（page 0）OCR 六片段全在位——分页后此判据**必红两段**。其余 PDF 判据不受分页影响：`pdf_text_body / pdf_text_title` 取 `doc.string` 全文、`pdf_images` 遍历全页、`pdf_pages` 只须 ≥1、`pdf_bg_color` 取首页众数色（打印布局根背景传播整页、预期仍过）。
- 即：打印面与「判据全保」底线**直接冲突**，除非同步改判 `pdf_visual_body` 的量测口径（首页 → 全页）——改判据不在本线授权内。
- 用户面行为同变：单篇导出 PDF 由「一页长图式长页」变「多页 Letter」——这是产品形态变更、不是实现细节，须产品层裁定，不由修复线自决。

### 三.2 逐项对账表

| 面 | 屏面/createPDF（现行） | 打印面 | 判读 |
|---|---|---|---|
| 页眉 chrome | header 在流内、100vw 出血 + 负边距回拉、margin-bottom 28px | 在流内、print 规则改 width:100% / margin-bottom 22px / break-inside:avoid，整体内缩于 printable 区 | 在位等价、几何有差（头像/胶囊/两钮位置内移） |
| 背景 | body 底色 + `.export-bg` fixed 层在长页顶部一幅 | 根背景传播整页（每页底色全）；fixed 层按打印语义**逐页重复** | 底色等价（pdf_bg_color 预期仍过）；有背景图的篇：逐页重复 = 行为变更（打印口径下属常规形态，但与现行不同） |
| 双栏 | `.export-columns` flex 在长页内永不拆分 | flex 同引擎布局，但容器无 break-inside 保护，长双栏篇可跨页拆分 | 有差（长双栏篇） |
| 字号 | 文档钉入 CSS 变量（FontHub 当刻量值） | 同一份变量、打印不缩放字号 | **等价** |
| 五语 | `<html lang>` + 文案随文档 | 与渲染路径无关 | **等价** |
| 分页/断点 | 无分页；合并文档 `page-break-before` 被 createPDF 忽略（不消费） | 分页生效；合并文档逐篇起新页的**设计意图被实现** | 行为变更（朝设计意图方向；但仍属变更，须裁定） |

### 三.3 缺口定性

打印面不是「同形态换核」，而是「换核 + 换版式形态」：文本层对症（§二），但附带 (a) 判据冲突一段（pdf_visual_body 首页口径）、(b) 产品形态变更两处（单篇长页 → 分页；背景图逐页重复）、(c) 离屏空白风险一条（须挂载处置 + 装机证伪）。按任务书「有等价性缺口 → 停报主线裁、不硬上」，本线停在此处。

## 四、替代路线（待主线裁）

### 甲案：打印面 + 判据随迁（产品形态决策）
- 落码面：PdfMaker 内部换 `viewPrintFormatter` + `UIPrintPageRenderer`（paperRect 612×792、printableRect 四边 16mm inset），渲染期 WebView 临时挂 key window 隐藏层级避空白风险；接口与四消费面不变；AU54-4 两 Diag 行随迁保形（各恰 1）、GS96-1 落位不变。量级 ≈ PdfMaker 一文件重写（~120 行）。
- 须同批裁定的随迁：① `pdf_visual_body` 口径改判（首页 OCR → 全页逐页 OCR 合并判读，六片段同集、判据意图不变）；② 产品形态确认（单篇 PDF 改分页 Letter、合并分页意图激活、背景图逐页重复）。
- 收益：文本层根治 + 打印版式归位（@media print/@page 设计意图全实现）；风险：离屏空白与打印布局细节只能 0.9.108 装机首跑证伪，判据改判须留痕沿革。

### 乙案：createPDF + 文本层补录（零形态变更，本线推荐）
- 机制：PdfMaker 保持 createPDF 产出（视觉面与现行逐字节同路）；产出后在同一已加载 WebView 内以 JS 对正文文本 run 逐个量 `Range.getClientRects()`（与 createPDF 消费的同一布局、同一坐标系），再以 PDFKit 抽取现文本层比对——**只对缺失 run** 在重建的同尺寸单页上以不可见文本（渲染模式 Tr 3、字体/字号按该 run 计算样式）按量得 rect 补绘，原页图形经 CGPDFPage 原样绘制打底。
- 等价性：单长页形态、视觉输出、56+1 判据口径**全数不动**，`pdf_text_body` 以「文本真在层内、可选中可搜」转绿，非放宽判据。
- 代价：新增补录子系统（JS 量测 + 页面重建 + 补绘，估 ~200 行新文件、PdfMaker 加一段后处理）；字体匹配为近似（系统字体按计算字号，CJK 抽取无碍、选中高亮贴合度以 rect 为准）；失败面新增两条 Diag（量测失败 / 补录失败 → 确定性回落未补录原件 + 记行，不静默）。
- 风险：rect 坐标映射（WebView 点 ↔ PDF 页点，createPDF 单页 1:1 同宽、y 轴翻转由上下文变换单点处理）须装机以 export_probe 复跑证（期望 pdf_text_body + pdf_visual_body 双 PASS、其余 55 项不动）。

### 排除项
- 丙案 `WKPDFConfiguration` 调参：该 API 只有 rect 面、无文本层任何开关——无路可走，排除。
- 丁案 `UIPrintInteractionController`：系统打印 UI 必须在场呈现，后台导出与桥探针均不可用，排除。

### 推荐
按本线底线（行为等价、判据全保），**乙案是唯一无需改判据、无需产品形态变更的根治路，推荐乙案**；甲案的分页版式若产品层想要（打印友好），另立项与判据改判打包裁定，不与本缺陷修复混批。

## 五、本线验证账（停报线，无产品落码）

- 读码面：PdfMaker 全链（生产单点 + 四消费面 + 输入文档 + 样式尾段）逐行读毕，账见 §一。
- 静态/类型检：无 Swift 改动，不适用；EX217/AU54-4/GS96-1 锁面已逐条核对（甲/乙两案落码时的随迁点已在 §四标明：AU54-4 两行保形、GS96-1 落位不变、EX217-17 检查名集两案均不动）。
- 装机判读（归 0.9.108 组版，裁定落码后）：export_probe 57 项复跑——乙案期望 `pdf_text_body` 与 `pdf_visual_body` 双 PASS、Diag `EXPORT pdf layers textMissing=0 visualMissing=0`；甲案须先完成判据改判再按新口径读。

## 六、四维交代

- 实时性：本线为方案评估，无运行时面；两案落码后均在导出当刻同步产出，无缓存旧值面。
- 准确性：缺口判定以设备实证（pdf_pages=1、定叉 Diag）与样式几何账互证，不凭印象；未实测项（打印文本层对症性、离屏空白）逐项标 inferred 并登记装机证伪点。
- 完整性：等价对账覆盖任务书点名五面（页眉 chrome/背景/双栏/字号/五语）+ 分页/判据/合并意图三处附带面，无漏项；停报不落码，仓库零半成品（本报告外无代码变更）。
- 可靠性：裁定规则按任务书执行（有缺口即停、不硬上）；两案的失败回落与 Diag 面均在方案内预登记，落码线按此验收。

## 七、待裁定（交主线）

1. 路线：乙案（推荐，零形态变更）还是甲案（分页版式 + 判据改判打包）？
2. 若甲案：`pdf_visual_body` 全页化改判与单篇 PDF 分页形态，属产品/判据层决策，须用户或主线明裁后另线落码。

## 八、乙案落码账（2026-12-03，主线裁定后同线续办）

主线裁定：**走乙案**——甲案（打印面）有实证等价性缺口（分页改变产品形态 + `pdf_visual_body` 首页 OCR 判据必红），不采用。以下为乙案落码与验证账（分支同前 `fix/pdf-text-layer`）。

### 落码面

- **新文件 `MomentExportPdfTextLayer.swift`（补录子系统，独立成文件）**，三段构成：
  - 纯核心 `PdfTextLayerCore`（PURE-CORE 段，可独立编译实跑）：缺失判定（片段集与层文本双侧空白归一后子串比对，与探针消费方 `pdf_text_body` 的 `String.contains` 同式——归一只吸收 createPDF 抽取的空白差异，不放宽判据）+ rect 映射（CSS 左上原点 → PDF 左下原点，双轴缩放 + y 翻转，纯函数逐值可验）。
  - 量测 `PdfTextLayerMeasure`：在产出该 PDF 的同一已加载 WebView 内跑 JS——选择器 `h1, blockquote, figcaption`（恰对应三类易缺段：heading/quote/imgTextCard+imageTextRow），逐元素以 TreeWalker 取文本节点、逐字 `Range.getClientRects()` 按行聚合（同行 y 差 < 2.0），连同计算样式（fontFamily/fontSize/fontWeight）与文档内容总高回 JSON；逐字总量上限 6000，超限回 error 走回落路，不静默截断。
  - 补录器 `PdfTextLayerSupplementer`：PDFKit 抽原 PDF 全文 → 纯核心定缺失段 → 守卫（单页、mediaBox 原点为零、rotation 0，任一不合回落）→ 以 CGPDFContext 同尺寸单页重建：`drawPDFPage` 原页打底（视觉逐像素同路），缺失段逐行以不可见文本（`setTextDrawingMode(.invisible)` 即 Tr 3 + 前景色 alpha 0 双保险）按量得 rect 与计算样式字体补绘，基线按 `CTFontGetDescent` 对齐 → **补后 PDFKit 自验**：仍缺失则整件回落原件并记 `verify-missing=` 原因。字体近似口径：苹方按字重取 SC 名、其余具名族取首个可解析者、系统回退走工厂单点 `FontFactory.baseFont`（UIFont 构造单源纪律 DT46-1，未缩放 = CSS px 原值口径）。
- **`MomentExportPdf.swift`（PdfMaker 内部换核）**：`createPDF` 成功后链入 `supplement(wv:data:)`——量测 → 补录 → 写临时文件交付；四点消费接口（异步回调形态、文件名、错误面）同形不动。Diag 三面：成功 `.info "EXPORT pdf supplement added=\(n)"`；补录失败 `.error "EXPORT pdf supplement failed: \(why)"`；量测失败 `.error "EXPORT pdf measure failed: \(…)"`——**一切失败均回落 createPDF 原件交付，不产坏文件**。随迁保形：AU54-4 两行（`PDF make nav failed` / `PDF make create failed`）各恰 1、GS96-1 `final class PdfMaker` 落位不变、EX217-17 探针检查名集不动。
- **`MomentDiagCoverage.swift`**：export 条目认领新文件 + 决策锚（`EXPORT pdf supplement failed` / `EXPORT pdf measure failed`）与成功行锚登记（DD211/DC181 普查同批绿）。
- **构建接线**：新文件入全部主遍（遍数基数 176 → 177）+ 专属 primary 遍（`export_pdf_textlayer.o`）+ 主链接行登记；appex 两遍不入（主 App 专属件口径同导出族）。全仓同基数锁同步改判（计数断言 47 处 + MS218-8 总遍数 178 → 179 + GS96-2 改判十一文件 ×177 遍 + 十一 .o ×2 并扩清单）——改判口径与历次新文件入册一致（基数对账：173 基 + 跨栏 2 + 多选 2 + 量测 1 + 本件 1，逐笔可溯）。

### 新锁

- **[220] PL220（静态）**：子系统落位 / 量测面 token / 补录机制（打底 + Tr 3 + 自验守卫）/ PdfMaker 换核与 Diag 三面 / 构建接线（177 遍 + primary 恰一 + .o ×2）/ DiagCoverage 登记，六项。
- **[221] PT221（TREE 类，已登记静态段抽取器 TREE 集）**：纯核心夹具表驱动实跑——缺失段样本恰命中三段、不缺失样本零补录（负对照）、空白归一不误判、空段跳过、rect 翻转（1:1）与缩放（y×2）逐值对账，五例。

### 验证账（本线定向，全量归合流批）

- 本机静态段 `verify_ios_static.sh`：**ALL PASS，860 ✓ / 0 ✗**（基线 854 + PL220 六项新增；[221] 按 TREE 类正确排除于静态段）。途中四红（DT46-1/SF116/BS186/IL197-3 字体构造单源普查）定因为本线新文件直造 `UIFont.systemFont`——已按纪律改走工厂单点 `FontFactory.baseFont` 根治（非改锁放行），复跑全绿。
- 改动 Swift 文件 primary 真类型检（构建同款 swift-frontend 参数、各文件自身 primary 遍）：`MomentExportPdfTextLayer.swift` / `MomentExportPdf.swift` / `MomentDiagCoverage.swift` 三件 **RC=0、零诊断输出**。
- [221] 夹具本机实跑（工具链在位）：`PDFLAYER_CORE_PASS`（五例全过）。
- 数据四维：实时性——补录在导出当刻同步完成，无缓存/异步收敛面；准确性——缺失判定以 PDFKit 抽取真值与消费方同式比对、补后自验再核，判据（57 项）一字未动；完整性——只补缺失段、在位段零触碰，视觉面由原页打底逐像素同路，失败整件回落原件不产半成品；可靠性——量测/补录/自验三处失败面均有确定性回落 + Diag 记行，决策点可审计。

### 装机期望判读（归 0.9.108 组版）

- export_probe 57 项复跑期望**全绿**：`pdf_text_body` 以「文本真在层内」转绿（判据未改）、`pdf_visual_body` 维持 PASS、其余 55 项不动；Diag 期望 `EXPORT pdf layers textMissing=0 visualMissing=0` + `EXPORT pdf supplement added=3`（探针文档恰三易缺段）。
- 若装机仍见 textMissing > 0：按 Diag 分流——有 `EXPORT pdf supplement failed` 行读其原因（守卫/自验/写盘）；有 `EXPORT pdf measure failed` 行属量测面（JS 异常或超限）；两者皆无而 added 已记，则缺失段不在三类选择器覆盖内，须扩选择器面另立账。
