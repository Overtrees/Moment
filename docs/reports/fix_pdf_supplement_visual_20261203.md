# 修复报告：PDF 补录视觉回退续修——主路改增量叠加（fix_pdf_supplement_visual）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/refactor_pdf_single_pass_20261204.md 取代

日期：2026-12-03。分支：`fix/pdf-supplement-visual`（基点 `release/0.9.108` 尖 `289de701`，工作区 Moment-pdf-suppvis）。归 0.9.109 载荷。
触发：0.9.108 装机桥验 export_probe 56/57——`pdf_text_body` 转绿（textMissing=0、supplement added=4），`pdf_visual_body` 新红（missing=「已办」待办状态字片段）；0.9.107 时该项 PASS。
证据分级：proven = 实测/源码互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已登记待验。

## 一、分流账（重建丢字 vs 提取受扰）

- **失败只发生过一次（proven）**：0.9.108 装机验当轮（浅色模式），Diag `EXPORT pdf layers textMissing=0 visualMissing=1`、supplement added=4。其后本线用桥对同一装机连跑 6 次 export_probe 全 57/57 PASS——但 6 跑均为深色模式，模式相关性未完全隔离（浅色复跑归 109 装机验必查项）。
- **补录构成恒定（proven）**：added=4 恒为页眉 h1「探针标题」+ h1「一级题」+ blockquote「引言」+ figcaption「图文说明」（量测选择器 h1/blockquote/figcaption）。「已办」是 checked 待办的 `.todo-text`，色值 `--text-muted`（浅色 #626267 / 深色 #B4B4B9）；同色系的「引言」未丢（字号更大）。
- **干扰支排除（proven，机制级）**：补绘文本为 Tr 3 + alpha 0，不可能涂改像素；四段补录 rect 与待办行（第 5 块）不重叠；视觉判据是渲染后 OCR、只读像素。故「不可见补绘干扰视觉提取」不成立。
- **判读（inferred）**：乙案补录器以 CGPDFContext 整页重建回写——基页内容流被重编码（Form XObject 化、字体子集重编码），光栅化产生微变；浅色下最弱片段（灰字 #626267 + 2 字短串 + 紧邻实心勾选圆）被压过 Vision OCR 阈值而间歇丢失；深色下该字浅灰底深、对比强，故 6 跑全过。0.9.107（无补录）浅色曾 PASS 一次，说明该片段 OCR 余量本就薄。
- **修法选型**：按「视觉零变更」底线，主路改**增量叠加**（原件字节严格前缀保全、基页内容流逐字节不动、只在原件尾部追加修订与新对象），整页重建降为回落路。PDFKit 子类叠加路排除（写出仍经 drawPDFPage 进 CGPDFContext、同一变换）；PDFAnnotation 路排除（不入 PDFDocument.string 抽取面）。

## 二、落码

- **新文件 `MomentExportPdfAppend.swift`**：纯核心 `PdfAppendCore`（PURE-CORE 段、只依赖标准库）+ `PdfAppendRun`。机制：解析经典 xref 表（自验时跟 /Prev 链合并）→ Root→Pages→单 Kid 页链 → 构造增量段：新对象五件（补录内容流 / ToUnicode CMap / FontDescriptor / CIDFontType2 / Type0 字体；字体名 /MomentSupp、资源键 /MNSUPP、/Encoding /Identity-H、bfchar CID=码位自映射、/CIDToGIDMap /Identity、/DW 1000），页面对象修订版（/Contents 改 [原流 新流]、字体名注册进 **/Font 子字典**——直接字典/对象引用/缺失新建三态落点），增量 xref + trailer（/Prev 指回原件 startxref）。内容流逐行 `BT /MNSUPP <size> Tf 3 Tr … Tm <hex> Tj ET`，基线 = pdfLineRect 行底 + 字号×0.22。
- **守卫（任一不合回 nil → 回落重建）**：runs 空、任一字符非 BMP（>0xFFFF）、非经典 xref（xref 流）、原件已有 /Prev、/Encrypt、多页、/Contents 异常。**自验**：输出前缀 == 原件字节 + 链式重解析 /Contents 序 == 原序 + [新流] + /MNSUPP 注册对象号 == 字体对象，四项全过才回数据。
- **`MomentExportPdfTextLayer.swift` 补录器换核**：先增量叠加 → PDFKit `verifyText` 自验（抽取口径与桥探针同式）→ 成功回 `.supplemented(count, appended: true)`；变换 nil 或自验不过 → 既有 CGPDFContext 重建路（回落定位、注释已标注其光栅化微差）→ 再验 → `.supplemented(count, appended: false)`；再失败沿用旧原因串整件回落原件。
- **`MomentExportPdf.swift`（PdfMaker）Diag 增行**：`EXPORT pdf supplement added=<n>` 后新增 `EXPORT pdf supplement path=append|rebuild`（.info），装机判读可直接分路。
- **构建接线**：新文件入全部 180 遍清单（每遍恰一次）+ 自有 primary 遍（05 段克隆 textlayer 遍）+ 链接行 export_pdf_append.o；全仓文件遍数 177→178、总遍数 179→180。接线曾出两起本线自产事故，均已根治并入账：① 打包行整行复制致同行文件遍数虚增——改行内 token 级插入（TextLayer token 后紧跟 Append token），计数对账 HEAD+1 逐值核过；② 见 §三。

## 三、落码期真伤：字体名注册落点（本线自产、独立实现抓出）

增量路初版把 `/MNSUPP` 插进 `/Resources` **顶层**——内容流的字体名是在 `/Resources/Font` 子字典里查的，落点错位。离线交叉验证分流：Ghostscript 宽容（按名兜底加载替代字体、抽出乱码，掩盖了错误）；**poppler 严格**——`Unknown font tag 'MNSUPP'`、pdffonts 不列该字体。修正落点（§二三态）后复验（proven）：

- `pdftotext` 抽出基面 VIS-H1/VIS-TODO + 补录「已办」「引言」；
- `pdffonts` 列出 MomentSupp（CID TrueType / Identity-H / uni=yes）；
- `pdftoppm` 渲染原件与叠加件 **md5 逐字节恒等**（Tr 3 零涂改实证）；
- 变换核心自带 `supplementFont` 读面（/MNSUPP 在 /Font 子字典的注册对象号）入自验与夹具锁，防落点再漂移。

字体构造本身（Type0 + 非嵌入 CIDFontType2 + Identity-H + ToUnicode）经此证无问题——非嵌入 CJK 字体是 PDF 生态常规形态，抽取由 ToUnicode 主导。

## 四、断言与验证账

- **新组 [222] PV222**（verify_ios.d/11，与 PT221 并置、归 TREE 类、静态抽取器已登记）：PV222-1 构建接线（178 遍 + primary 恰一 + .o ×2）；PV222-2 纯核心夹具七例实跑全过——① 直接资源形态（前缀恒等、内容序 [5,6]、基流 payload 逐字节在位、六视觉片段全集逐项、bfchar/Prev/Tr 3/十六进制串、supplementFont==10）；② 资源引用形态（内容序 [5,7]、supplementFont==11）；③ 空 runs 负对照；④ startxref 写坏负对照；⑤ 双页负对照；⑥ 非 BMP 负对照；⑦ runs 构造逐值（空行跳过、字号 sy 缩放、基线 1767.04）。宿主编译需 `-lm` 已写入组内命令。
- **锁面随迁**：PL220-3 改判（主路增量叠加 + 重建回落，既有五 token 全保留 + 增 PdfAppendCore/appended 锚）；PL220-4 增 `EXPORT pdf supplement path=` 锚；GS96-2 导出族十一→十二文件（+Append + export_pdf_append.o）；MS218-8 总遍数 179→180；全仓计数断言 53 处 177→178；MomentDiagCoverage export 条目 files + MomentExportPdfAppend.swift（anchors 既有 "EXPORT pdf supplement" 前缀覆盖新 path= 行）。
- **本机实跑（2026-12-03）**：verify_ios_static.sh **STATIC ALL PASS**；[222] 组本体手动实跑 PV222-1 ✓ / PV222-2 ✓（PDFAPPEND_CORE_PASS）；PT221 复跑 PDFLAYER_CORE_PASS（共享核心无连带伤）；三改动文件以构建原参数逐个 primary 真编译全过（export_pdf.o / export_pdf_textlayer.o / export_pdf_append.o 均产出）。
- **全量 verify 归 0.9.109 合流批**（验证合并跑口径，本线不抢跑）。

## 五、数据四维交代

- **实时性**：导出为一次性生成链、无缓存/驻留面，补录在生成当趟完成，不涉收敛时延。
- **准确性**：补录交付以 PDFKit 抽取自验为闸——缺失段整段真在新文本层内才交付；增量路另有结构自验（前缀恒等 + 内容序 + 注册落点）双守。
- **完整性**：主路原件字节严格前缀保全、基页内容流逐字节不动，视觉内容零增删；任一守卫/自验失败整件回落（重建路或原件），不产半成品。
- **可靠性**：结构守卫集（单页/经典 xref/无加密/无既有增量段/BMP 内）+ 回落链确定性（append → rebuild → 原件）；Diag 三面记行（added / path= / failed）可审计分路。

## 六、0.9.109 装机复验清单（桥面）

1. **浅色模式**下 export_probe 连跑 ≥3 次全 57/57（pdf_visual_body 与 pdf_text_body 同时绿）——本线离线证据均为构造与独立实现面，Quartz/PDFKit + Vision OCR 的浅色终判在此。
2. Diag 应见 `EXPORT pdf supplement path=append`（主路命中）；若见 path=rebuild，查同趟 failed 原因串回主线。
3. 深色模式 export_probe 1 次对照（防模式间回归）。
