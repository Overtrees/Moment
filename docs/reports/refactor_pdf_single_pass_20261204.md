# 重构报告：PDF 导出整链重构——单次生成、文本原生可抽（refactor_pdf_single_pass）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行

日期：2026-12-04。分支：`refactor/pdf-single-pass-20261204`（基点 `release/0.9.111` 尖 `d062ec30`，工作区 Moment-pdf-singlepass）。归 0.9.112 队列。
触发：原派单「PDF 补录字体嵌入治理线」（0.9.111 装机判读表第三支命中）被用户 2026-12-04 12:43 改判——补录架构本身就是消费方打补丁（乙案补录 → 增量叠加 → 字体改名 → 嵌入治理，四层叠加还在漏），按红线整链重构：生成路径本身一次成文、文本原生可抽，补录装置整套删除。
证据分级：proven = 实测/源码互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已登记待验。

## 一、定因写实：文本丢在哪一层（proven 链）

四轮证据收口，丢失层 = **`WKWebView.createPDF` 的 PDF 写出层内部**，生成侧 HTML 与消费侧抽取两端均无罪：

1. **HTML 层无罪（proven）**：缺失三段（h1「一级题」/ blockquote「引言」/ figcaption「图文说明」）在交给 WebView 的同一份 HTML 内无条件发射——MD 出口同源断言（`md_heading_levels` / `md_imgtext_caption`）同跑全过、HTML 臂无分支可丢（fix_pdf_text_body §二.1 逐行账）。
2. **绘制在场（proven）**：0.9.107 装机定叉——同份 createPDF 产物 `pdf_visual_body` 全过（Vision OCR 六片段全在位）、`pdf_pages=1`、`pdf_images=4` 恰为夹具全部图数；字形确已画进 PDF。
3. **文本层独缺（proven）**：同跑 `pdf_text_body` 红（`textMissing=3 visualMissing=0`）——画了但不进文本层：该三类 run 在 createPDF 写出时未落为可抽文本（字形路径化或编码映射缺失，WebKit 内部二支离线不可分，登记 unknown——不影响定层：丢失点在写出层内部，不在输入与抽取两端）。
4. **无 CSS 轴可分（proven）**：字号/字重/颜色/纵向位置四轴逐项对账，缺/在两组每轴都被对照证伪（fix_pdf_text_body §二.4）——不是某个样式值写错、生成侧无可修之点。
5. **抽取层无罪（proven）**：同一 PDFKit 抽取口径下，CoreText 绘入 CGPDFContext 的文本（乙案重建路补绘段）真机可抽（0.9.108 `textMissing=0`、supplement added=4）；抽取端只认「真实文本算子 + 可解析/嵌入字体 + ToUnicode」齐备的产物。
6. **补录装置自身第四层断点（proven，0.9.111 实证）**：增量叠加的手工 Type0 字体（非嵌入、靠名解析）即便改用系统真实字体名，真机自验仍 `verify-missing=4` 回落重建——手工拼装的字体承载不满足真机抽取的合规面，这正是「打补丁」架构的终点：每一层都在消费方（PDF 写出/抽取）的行为面上追赶，永远差一个未实证的合规细节。

**结论**：病灶不在任何可补的局部，在生成面本身——createPDF 的写出合规性不可控。重构方向唯一：换到写出合规性由平台保证的生成面（打印管线绘入 CGPDFContext：文本算子 + 子集嵌入 + ToUnicode 由 CoreGraphics 按构造产出，与第 5 条已在真机证过的承载同栈）。

## 二、重构方案（落码）

**PdfMaker 换生成面（MomentExportPdf.swift 整文件重写，接口/类名/落位不变，四消费面零改动）**：

- 离屏 WKWebView（612×792）加载同一份导出 HTML → `didFinish` 后经 `wv.viewPrintFormatter()` + `UIPrintPageRenderer` 子类（`PdfSinglePageRenderer`：paperRect/printableRect 同为内容实测矩形、全出血）绘入 `UIGraphicsBeginPDFContextToData` 的 CGPDFContext，**一次成文**：文本按构造为真实文本、字体由 CG 子集嵌入带 ToUnicode。
- **单长页形态保全**（消解 fix_pdf_text_layer 评估的分页等价性缺口）：纸面高 = `scrollView.contentSize` 实测高 +2pt（量化误差吸收、尾部由页底色传播同色不可见）；formatter 若仍报多页（内容高低估），逐页纵向拼入同一输出页、总高随页数——内容零丢失、形态确定，且 Diag 记 `pages=` 读数即分流信号。
- **挂载处置**：打印 formatter 须 WebView 在窗口层级内才产出页面（未挂载可产空白/零页，平台行为）——渲染期临时挂入 key window 并 alpha=0 隐形，`finish` 单点摘除。
- **合并分页中和**：打印面消费 `page-break-before`（屏面不消费）——合并文档逐篇 section 的内联分页指令在 PdfMaker 生成面单点中和为 `auto`，合并 PDF 保现行出货形态（单长页内逐篇顺序堆叠、各篇底色/页眉随 section 自带）。注记：mergedDocument「逐篇起新页」的设计意图在出货史上从未实现（createPDF 不消费分页），本线按行为等价底线保出货形态、不激活该意图；是否激活属产品层另行裁定。
- **失败面**：无内容尺寸 / 零页 → 失败原因行（AU54-4 两行保形、各恰 1）+ 回 nil 不产坏文件；导航失败行不变。新增生成路径决策记行 `EXPORT pdf render path=print pages=<n>`（红线第 9 条：生成路径与页数即断点读数）。
- **@media print 几何对齐（MomentExportStyles.swift 一处）**：PDF 改走打印面后，打印布局消费 @media print——其 shell 内距（44px）/页眉宽（100%）/下距（22px）与屏面现行值（16px / 100vw 出血 / 28px）分叉即版式分叉。故改判为与屏面逐值同值（内距 `24px 16px 40px`、页眉 `width:100vw;margin:0 0 28px calc(50% - 50vw)`），只余 break-inside 与 print-color-adjust 两项打印专属规则。附带声明：HTML 出口在浏览器打印时的几何随之与屏面一致（该 @media print 段本为本导出文档的打印面而作、从未服务过其它消费者）。

**补录装置整套删除（grep 证据见 §三）**：`MomentExportPdfTextLayer.swift`（467 行：纯核心/JS 量测/补录器/重建回落路）与 `MomentExportPdfAppend.swift`（981 行：增量叠加纯核心）两文件删除；PdfMaker 内量测/补录接线与全部补录记行删除；构建清单摘两文件两遍两 .o；DiagCoverage export 条目摘两文件、锚与决策面换为 render 行；计数锁全仓改判（遍数基数 178→176、总遍数 180→178，逐点见 §四）。

## 三、旧装置删除清单（grep 证据，本线收官时点实测）

| 面 | 证据 | 结果 |
|---|---|---|
| 源码文件 | `ls MomentExportPdf{TextLayer,Append}.swift` | 两文件不存在（git rm） |
| 产品代码 token | 全仓 `*.swift` grep `PdfAppendCore\|PdfTextLayer\|EXPORT pdf supplement\|EXPORT pdf measure` | **0 命中** |
| 补录机制 token | `*.swift` + build 面 grep `transformDiagnosed\|MNSUPP\|append-verify\|append-reject`（字面码） | **0 命中**（新 PdfMaker 沿革注已避字面码） |
| createPDF 调用面 | `grep -c 'createPDF(configuration' MomentExportPdf.swift` + `WKPDFConfiguration` | 0 / 0（[234] PR234-2 锁） |
| 构建接线 | build-app2.d 全段 grep 两文件名 / 两 .o 名 | 0 / 0；总遍数 180→178、余文件各 176 遍（脚本实测） |
| 锁面 | PL220 / PT221 / PV222 / PV228 四组整组删除（file 11 共 −587 行净），改判为 [234] | 旧组号仅余 [234] 组头沿革注一处提及 |
| Diag 登记 | DiagCoverage export 条目 grep `EXPORT pdf supplement` / 两文件名 | 0（PR234-6 锁） |

verify 脚本内仅 [234] 的「缺失断言」模式串与沿革注保留旧名（锁本体、非残留，与历组同式）。

## 四、断言与验证账

- **新组 [234] PR234（静态段，纯源码扫描）**：PR234-1 打印面单次生成落位（formatter/渲染器/纸面 override/决策记行）；PR234-2 补录装置源码面零残留；PR234-3 构建面零残留；PR234-4 打印面几何对齐；PR234-5 合并分页中和单点；PR234-6 DiagCoverage 登记。组号取 [234]：[231][232][233] 已由断言前置治理线（govern 分支）占用，本组续号避撞；抽取器 MANIFEST 同步——221/228 自 TREE 集除名（组已删）、222 保留（同号 CF222 仍在册）。
- **计数改判账**：GS96-2（导出族 12→10 文件、×176）；MS218-8（总遍数 180→178，沿革注补行）；其余 29 处单文件遍数断言 178→176（SR-5/B16-23/SB-2/PD71-4/TM85-4/CS88/GS93-2/TS95/GS98-2…GS123-2/RB151/AP157-6/SP179-6/DC181-1/DA185-3/GH219-1/XC218-10 等，逐点由静态段红→改判→绿实证闭环）。
- **本机实跑（2026-12-04）**：`verify_ios_static.sh` **STATIC ALL PASS（870 ✓ / 0 ✗，[234] 在静态段清单内、PR234-1..6 全 ✓）**；改动三文件（MomentExportPdf / MomentExportStyles / MomentDiagCoverage）以 build-app2.sh 同款参数逐个 primary 真编译**零 error 零 warning、.o 全产出**——途中抓到并修正一处 SDK 改名（`prepareForDrawingPages` → `prepare(forDrawingPages:)`，iOS 27 SDK Swift 覆盖层），正是真类型检的价值面；`scripts/verify_docs.sh` **5/5 ✓**。
- **R50 合流硬门**：本线基点（release/0.9.111）无 govern 分支的 merge gate 脚本，本线以其等价物交账——静态段全绿 + 文档门全绿 + 工作树干净（本报告推送后）；112 合流时与 govern 分支合成后按 R50 原门再过一遍。
- **REGISTRY_CHECKLIST 登记**：本组不新增登记册（替换既有锁面），组号占用已在 verify 组头与抽取器 MANIFEST 沿革注登记；checklist 本体在 govern 分支、112 合流时须同步一处现行值——iOS 册 #7「DC181-1 钉 178」随本线改判为 **176**（合流线照此改判，勿遗漏）。
- **全量 verify / 冒烟归 0.9.112 合流批**（验证合并跑口径，本线不抢跑）。

## 五、0.9.112 装机判读（决定性读数）

export_probe 复跑（浅色 ≥1 次、深色 1 次对照）：

1. **57/57 + Diag `EXPORT pdf render path=print pages=1`** → 本案闭合：`pdf_text_body` 与 `pdf_visual_body` 同源同绿（同一份生成产物、两个通道同读）、补录装置退役无回退。
2. **`PDF make create failed: zero pages`** → formatter 布局未在 numberOfPages 读取时触发：改 prepare 先行序（先 `prepare(forDrawingPages:)` 再读页数）一笔可解，按读数立修。
3. **`pages>1`** → 内容高低估（打印布局与屏面布局高度分叉）：按 Diag 读数查 @media print 几何对齐面，不预先空建。
4. **pdf_text_body 仍红而 visual 绿** → 打印面文本合规假设证伪（与 §一.5 的同栈证据矛盾、概率低）：升级主线裁——候选只余自绘内容流一案，须产品层立项。
5. **pdf_bg_color 红** → 页底色传播在打印面不成立：查 body 背景传播与 .export-bg fixed 层在打印布局的形态，按读数立修。

## 六、数据四维交代

- **实时性**：导出为一次性生成链，生成面在导出当趟一次成文；无缓存/驻留/收敛面（补录装置的量测—比对—补绘—自验多趟面整套退场，链路反而收敛为单趟）。
- **准确性**：文本层真值由生成构造保证（真实文本算子 + CG 嵌入子集 + ToUnicode），不再依赖生成后比对修补；`pdf_text_body` 判据一字未动、由同一探针在新面上继续守。
- **完整性**：删除面逐项 grep 证据（§三）；四消费面（单篇/探针/多选单 PDF/多选 ZIP 逐篇）接口同形、行为面只换生成核；合并文档形态保出货现状（分页中和）；回落语义简化为「失败回 nil + 原因行」，不产半成品。
- **可靠性**：失败面收敛为三处确定性出口（导航失败/无内容/零页），各带原因记行；生成路径决策行（path/pages）使任一装机异常一次导出即可分流（§五读数表）；挂载处置与多页拼接均为确定性形态、无静默分支。

## 七、未竟面（如实登记）

- 打印面文本合规与单页形态为 **inferred**（同栈证据 + 平台语义 + 社区同式配方），真机终判归 112 装机 export_probe（§五读数表逐支预置处置）。
- `numberOfPages` 在 prepare 前读取的布局触发时机为平台实现细节（inferred）——§五第 2 支已预置一笔修法，装机一读定分。
- vw 单位在打印布局中对纸面宽的解析（页眉出血几何）离线不可证（unknown），装机目检页眉两钮/胶囊位置为终判；OCR/底色判据不依赖此项。
