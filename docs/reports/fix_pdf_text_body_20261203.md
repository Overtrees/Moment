# 定因报告：export_probe `pdf_text_body` 三片段缺失（fix_pdf_text_body）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/fix_pdf_text_layer_20261203.md 取代

- 日期：2026-12-03
- 分支：`fix/pdf-text-body-visual`（基点 0.9.106 组版尖 `52c99d29`，工作区 Moment-pdf-textbody）
- 触发：0.9.106 装机 export_probe 实跑 56 项中 55 过，唯一红 `pdf_text_body`（detail：`missing=一级题，引言，图文说明`）；同跑 `pdf_pages=1`、`pdf_text_title` 过（chars=163）、`pdf_images=4`、`pdf_bg_color` 过、`pdf_made` 过（102150 B）。
- 证据分级：proven = 源码逐行实证 / 同跑设备断言互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已登记待验。

## 一、三片段的身份（proven）

探针六片段与块型的对应（MomentBridgeExportProbe.swift 夹具 + pdfContentChecks）：

| 片段 | 块型 | 生成臂（HTML） | 结果 |
|---|---|---|---|
| 一级题 | heading level 1 | `ExportBlocks` heading 臂：runs → `<h1>` | **缺** |
| 三级题 | heading level 3 | 同臂 `<h3>` | 在 |
| 引言 | quote | quote 臂：`b.text` → `<blockquote>` | **缺** |
| 已办 | todo（checked） | todo 臂：`b.text` | 在 |
| 图文说明 | imgTextCard 说明 | imgText 臂：`b.text` → `<figcaption class="itc-text">` | **缺** |
| 示例站 | link-card 标题 | linkCard 臂：meta.title → `.lkc-title` | 在 |

## 二、定因账（逐层排除）

1. **模型/生成器无罪（proven）**。同一跑内 MD 面全过：`md_heading_levels` 断言 MD 含「# 一级题」（MD heading 臂与 HTML 臂同吃 `b.runs`，runs 携带该串得证）；`md_imgtext_caption` 断言的「说明：」前缀只在 caption 非空时才与 caption 本体同串拼出（MomentExportMarkdown imgText 臂），前缀在即「图文说明」本体在 MD 串内得证；quote 的 `b.text` 由 BlockState.init 以 children 文本无条件拼接（MomentLibraryTypes），无分支可丢。HTML 三臂（heading/quote/imgText）对文本均为无条件发射。探针的 `html` 串只生成一份、同一份喂 PdfMaker——**三段文本确在交给 WKWebView 的 HTML 内**。
2. **文档整体确已渲染进 PDF（proven）**。`pdf_bg_color` 过（首页渲染像素众数色 = 页底色落值）；`pdf_images=4` 恰等于夹具全部 data: 图计数（image 1 + gallery 2 + imgTextCard 1）——**含图文卡的那张图已进 PDF**，其 figure 已布局绘制，说明文字是同 figure 内紧随图片的正常流文本。
3. **提取缺口窄（inferred，字符账）**。全文可见文本逐项核算约 132 字（标题 4 + meta 9 + 正文 119，公式 SVG 不计文本）；实测 doc.string = 163 字，差额 ≈31 与 PDFKit 在约 28 个文本行间插入的分隔符 + emoji 提取量级吻合。若附件（约 33 字）、列表、代码等大段也缺，字符数将远低于 163——**缺口与「仅缺已知的三段（9 字）」相容**，但分隔符计数不可实读，此项只作旁证、不作判据。
4. **无单一 CSS 属性可分开缺/在两组（proven，样式普查）**。对 ExportTheme.css 逐项对账：字号（缺 28/14/14，在 20/16/14）、字重（缺 700/400/400，在 700/400/700）、颜色（缺 main/muted/main，在 main/muted/main）、纵向位置（缺在首/中段，在亦分布首/中/尾）——每条候选区分轴都被对照组证伪。不是某个写错的样式值能解释的形态。
5. **故障域收口（proven by 1+2）**：丢失发生在 `WKWebView.createPDF` 阶段内（PdfMaker：离屏 WKWebView 612×792 + `createPDF`，MomentExportPdf）。

## 三、未决 fork（unknown，现探针测不出——量测缺口本身）

createPDF 阶段内剩两支，现有探针无任何通道可分：

- **甲支：画了、但没进文本层**——字形以路径/位图形态绘制或该 run 的编码映射（ToUnicode）缺失，视觉在场、搜索/拷贝/朗读不可达。属 **PDF 文本保真产品缺陷**（用户导出的 PDF 里标题/引言/图文说明不可搜索不可复制）。
- **乙支：根本没画出来**——视觉缺失，属**绘制侧产品缺陷**（CSS 与 WebKit 打印面交互）。

现 `pdf_text_body` 只量文本层（doc.string），一红同时罩住两支——这正是量测完整性缺口：判据没错（文本层缺失是实情），但**定因所需的第二量（视觉在不在）不在探针内**。本线不在证据不足时二选一，更不在探针侧放宽判据把红抹绿。

## 四、本批落码（量测补全，判据不动）

分支 `fix/pdf-text-body-visual`，三文件：

1. **MomentBridgeExportProbe.swift**：PDF 段新增视觉通道 `pdf_visual_body`——首页按媒体框渲染（长边钳 3600px）→ Vision `VNRecognizeTextRequest`（.accurate、zh-Hans 优先、关语言校正）识别全文、归一去空白后与文本层**同一组六片段**逐段判在位；识别/渲染失败落 `ocr-failed` 红（不冒充视觉缺失）；no-pdf 时与原五项同落红。文本层判据（doc.string contains）一字未动。Diag 新增决策记行 `EXPORT pdf layers textMissing=<n> visualMissing=<m>`（只记计数，夹具正文不入 Diag；红线第 9 条）。检查总数 56 → **57**。
2. **build-app2.sh**：主链链接行补 `-framework Vision`（与线C 补 PDFKit 同式）。
3. **verify_ios.sh EX217-17 扩锁**：检查名集补 `pdf_visual_body`；新增 `EX217-17 vision`（import Vision / VNRecognizeTextRequest / pdfVisualMissing / 检查名四点在位）与 `EX217-17 vision-framework`（构建行框架在位）。

**定分读法（下一组版装机跑 export_probe 一次即定）**：
- `pdf_visual_body` 过 + `pdf_text_body` 红 → 甲支坐实：走产品修复线（PDF 生产路径文本保真——候选：PdfMaker 改走 viewPrintFormatter 打印面，现样式表已有 @page/@media print 规则、createPDF 不消费该面；或 createPDF 配置/字形面其他根因，届时按新证据定），随 0.9.107。
- 双红且缺段一致 → 乙支坐实：查三类元素的绘制面（届时以缺段清单对 CSS/布局逐项定因），随 0.9.107。
- OCR 个别字识别误差可能造成视觉面假红一段：detail 回缺段名，与文本层缺段名对照读（两面缺段不一致时先疑 OCR 误识、复跑一次再定）。

## 五、验证账

- EX217 python 块单跑（本机，工作区实文件）：**EX217 OK**。
- 负对照（量测校准后）：篡改副本删 `pdf_visual_body` 全部出现 → 恰红 `EX217-17 pdfcheck:pdf_visual_body` + `EX217-17 vision`；删 `import Vision` → 恰红 `EX217-17 vision`；恢复 → OK。**校准注记**：首轮负对照用后缀式篡改（`_REMOVED`/`VisionX`），因子串包含关系被锁判据喂饱而假绿——负对照篡改必须与目标 token 无子串包含关系，此教训与 §二.3 同属量测完整性。
- 改动 Swift 文件本机 swiftc 6.4.2 `-parse` 零输出过；build-app2.sh / verify_ios.sh `bash -n` 过；diff 三文件 +103/−15、无杂质。
- **未竟面（如实登记）**：① 改动文件逐个 primary 真类型检与全量 verify/smoke 须走 tree 组版（G 类令牌，与 Web 合流批协调），本批未跑，不冒充已验；② 装机 export_probe 双通道实跑随 0.9.107 组版（期望总数 57）；③ 本线开工时桥 app_offline（App 后台，设计行为），首跑确定性复跑未做——首跑数据由主线交付、detail 完整，本定因不依赖复跑。

## 六、四维交代

- 实时性：探针为装机后按需实跑，双通道同跑同一份 PDF、无缓存旧值面。
- 准确性：文本层判据不动、不放宽；视觉面以设备端 OCR 实测为准，识别失败显式落红不冒充结论；定分组合在 §四明示，OCR 误识的读法已预登记。
- 完整性：六片段两面同集对账，不多不少；no-pdf 时六项同红不掩盖；Diag 只记计数、夹具正文不出桥纪律不变。
- 可靠性：视觉通道失败有确定性回落（ocr-failed 红 + detail 区分）；EX217-17 锁双通道在位、负对照恰红，通道退化回单面即被门禁拦。
