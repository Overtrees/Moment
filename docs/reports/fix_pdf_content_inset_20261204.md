# 导出内容列几何收敛根治（fix_pdf_content_inset_20261204）

> 状态：证据层记录——本线普查、定因与收敛的落码账，形成于落码时点；装机判读以 §6 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_export_fidelity_full_20261205.md 取代
> 分支：`fix/pdf-content-inset-20261204`（基点 release/0.9.115 尖 3124df38），归下一合流批。
> 触发：2026-12-04 19:43 用户真机实报 0.9.115：《装修踩坑清单》导出 PDF——背景色已满幅到纸面四边（侧白线修此半已立），但内容列贴左缘、右侧大片空带，编辑页正文的正常左右内缩消失；19:47 追加实报 HTML 导出同样异常；19:48 升格口径：全面统一收敛根治——普查全部导出出口的几何供给、每几何量只留一个提供者、双面几何守按全格式矩阵落。

## 1. 通读账（全出口几何供给普查）

通读面：MomentExportStyles.swift（ExportTheme.css 全文）、MomentExportHtml.swift（单篇/合并组装）、MomentExportPdf.swift（PdfMaker 纸面与收敛循环）、MomentExportChrome.swift（页眉/背景层组装）、MomentExportMarkdown.swift + MomentMultiExportCore.swift（MD 与合并/ZIP 分派）、MomentEditorModelDragExport.swift + MomentHomeMultiSelect.swift（生产分派全集）、MomentExportPdfDraw.swift（自绘平行面）、编辑页 MomentEditorViewContent.swift / MomentEditorHeader.swift（内缩参照）、Web 对照 rust/apps/web/src/editor/export.rs、侧白线报告 fix_pdf_side_white_20261204.md。

**生产分派（代码 proven）**：单篇 exportFile/exportPDF 与多选 runMultiExport（single/zip/merge × md/html/pdf）全部收敛到三个生成器——ExportMarkdown.document、ExportHtml.document / mergedDocument、PdfMaker（吃 ExportHtml 同一份文档）。几何供给因此只存在于 ExportTheme.css 一处 CSS（+ 合并 sectionCSS 仅定位/分隔、无几何量）与自绘引擎的 Swift 常量两面。

**几何量 × 出口提供者矩阵（115 现行）**：

| 几何量 | HTML 单篇/合并/ZIP（屏面） | PDF 单篇/合并（打印面） | MD 全形态 | 自绘 PDF（小样、未出货） |
|---|---|---|---|---|
| 纸面/画布 | 视口（量测面 612） | PdfMaker：离屏 WebView 帧 612 宽、纸面 = 内容实测 rect（paperRect=printableRect 同值） | — | 常量 612×792 |
| 背景出血 | .moment-export-page 绘画（min-height:100vh）+ body 内联色 | 同左（打印面高度链 min-height:100%）+ @page margin:0 | 无（格式形态） | 逐页全纸填绘（构造） |
| 内容横向内缩 | shell padding 16px | **@page margin（114 前）与 shell padding 叠加 → 115 只剩 shell padding 16px** | 无 | margin 常量 45 |
| 内容纵向内缩 | shell padding 24/40 | 同左（@page 纵向边距从未作用于内容位置：高度链锚定纸框，见 §2） | 无 | margin 45（四边同值） |
| 列宽 | min(100%,1120px) 居中 → 612 视口下 580 | 打印面 shell width:100% → 纸宽 − 两侧内缩 | 无 | contentW = 612 − 2×45 = 522 |
| 页眉几何 | header 100vw 居中 breakout（margin-left: calc(50% − 50vw)）、钮 left/right 16、dock 62 | 同一 CSS（见 §2 不变量） | 无 | 手绘：钮距纸缘 16、头像居中 |
| 双栏 | .export-columns flex + gap 24（同一 CSS） | 同左 | 无 | colX/colW 同 margin 派生 |

**设计意图（代码 proven）**：导出 = 编辑页快照复刻；屏面 shell 的 24/16/40 与编辑页正文列 padding 横 16（MomentEditorViewContent.swift:56）、页眉横 16（MomentEditorHeader.swift:258）同量级；16mm 是本仓全部打印设计共用的纸面边距量——Web 打印面（shell padding 归零 + @page 16mm）、自绘设计报告 §三（四边 45pt ≈ 16mm）与原生 114 前的 @page 三处同源。明暗两态共用同一 CSS（变量只换色值），几何与模式无关。

## 2. 定因（证据分级）

**主因 · @page margin 一职二用，侧白线只按一职归零（代码 proven）**：@page margin 在 WebCore 分页布局中内缩页面内容盒——背景绘画者 .moment-export-page 与全部内容同居此盒。114 前它同时承担两职：① 制造背景露白环（病）；② 与 shell padding 叠加构成内容总内缩 45.35 + 16 = 61.35（设计内缩的一部分）。fix_pdf_side_white 只按 ① 归零（其报告 §2 误判「内容内缩仍由 shell padding 单点承担」——shell padding 从来只是总内缩的 16/61.35），总内缩随之跌至 16px（纸宽比 0.026），列宽涨至 580 且自左缘起排——与用户截图逐项吻合（复选圆圈左缘实测 ≈ 纸宽 2.0–2.6%）。

**守面缺口（代码 proven）**：侧白线新增的纸面框（paperFrame）只量背景本体色抵达纸面的四边分数——内容列几何不在其量测面内；115 的全部探针与静态断言（旧 PR234-4 甚至把「打印 shell 内距与屏面逐值同值」锁为正确性证据）对本回归全绿放行。此为「断言守错对象」的第三例（同 F30-1/SEL238-1 族：锁的是形态巧合而非机制不变量），PR234-4 本批改判（§3）。

**页眉未动（代码 proven，CSS 数学）**：header 的 margin-left = 50%·C − 50vw（C = shell 内容盒宽），其左缘 = S + C/2 − 50vw；shell 在纸面恒对称（屏面 margin auto / 打印 width:100%），S + C/2 ≡ 纸心，故页眉左缘 = 纸心 − 50vw 与 shell padding 无关——三态恒同。用户所见「页眉贴左」为正文列左移后的相对观感，回归本体只有正文列。（打印面 vw 的绝对解析值未独立量测、记 unknown；其状态不变性由上式构造保证，不影响修复。）

**纵向未动（inferred 强）**：114 背景已满页高（bgcanvas 线高度链：html/body height:100% + min-height 取纸框高），若 @page 纵向边距作用于内容盒，114 必有上下白带——实报与探针均无。故纵向内容位置在 114 即只由 shell padding 24/40 决定，115 未变、本批不动。

**HTML 出口同源（代码 proven）**：HTML 文件内嵌同一份 ExportTheme.css（含 @media print 与 @page）——其屏面形态（视口内打开）内缩恒为 shell padding 16，与编辑页同量级、无异常；异常出现在 HTML 的打印面（自 HTML 打印/转 PDF 时与 PDF 出口同链同量）。两格式同源同量、同一收敛点覆盖，不分治。

## 3. 收敛与修复

**收敛规格（每几何量一个提供者）**：

- 背景出血：提供者不变——.moment-export-page 绘画域 + @page margin:0（纸面框守，PR234-18）。
- 内容横向总内缩（打印面）：**收敛为 shell padding 单点** `padding:24px calc(16mm + 16px) 40px`——总量守恒 61.35（16mm 纸面边距量 + 16px 壳内距，与 114 出货形态逐值一致、为用户已验收的唯一打印几何）；@page 不再兼供内缩（其盒含背景绘画者，作内缩提供者必伤出血——共存理由不成立，退役其内缩职）。
- 屏面内缩：同一 shell padding 的屏面值 16px（单点同源、两面同式：内缩 = 壳内距 + 分页专属边距量，后者只在打印面经同一 padding 表达式注入）。
- 纵向：高度链 + 两面同值 24/40，不动。
- 列宽/双栏：由内缩派生（纸宽 − 2×总内缩 = 489.3；双栏在其内 flex + gap 24），无独立提供者。
- 页眉：100vw 居中 breakout 单点，不动。

**落码**：MomentExportStyles.swift @media print shell 规则一行（padding 横值 16px → calc(16mm + 16px)）+ css 文档注释改判（收敛沿革入注释）。单篇/合并、浅/深、单/双栏共用同一 CSS 同点生效；HTML 文件的打印面同式受益。零其他产品代码改动。

**断言改判（R51）**：PR234-4 改判——旧期望「打印 shell 内距 = 屏面值」退役，新期望锁收敛形态（calc 在位 + 页眉 breakout 不变），注释注血统（旧判据放行本回归）；新增 [234d] 子组：PR234-19 收敛单点普查锁（calc 与 @page:0 成对 + shell 规则全仓恰三处：屏面基规/窄屏面/打印面 + 组装层零 shell 规则——平行提供者再现即红）、PR234-20 内容几何双面守覆盖锁（量测/判读/负对照/stage/夹具/锚登记齐备）。

**探针双面守（export_probe +7 项、总 86 → 93）**：纸面框（背景面）之外补内容列几何面——几何夹具（makeGeoContext：一级题 + 段落 + 代码块 + 已办/未办；代码块的 pre 色带为满列宽标记带，其左右缘即内容列左右缘）：

- PDF 面（像素带量测 codeBandFrame：逐行最长代码色段、与页底色判别防近色混入）：`pdf_geo_band`（单栏：左缘 ∈ [0.082, 0.118]、宽比 ∈ [0.76, 0.84]）、`pdf_geo_band_columns`（双栏左栏：左缘同带、宽比 ∈ [0.34, 0.42]）、`pdf_geo_narrow_control`（负对照：注入 shell 横 padding 150px 另制一册，左缘须被量出 ≥0.20——仪器非盲证明）。
- HTML 面（ProbeGeoMeasurer，612 视口 JS rect 直读）：`html_geo_band`（屏面带：左缘 ∈ [0.019, 0.034]、宽比 ∈ [0.92, 0.97]）、`html_geo_chrome`（页眉返回钮左缘同带）、`html_geo_columns`（双栏左缘同带 + 间隙 ∈ [20, 28] + 两栏等宽 ±3）、`html_geo_narrow_control`（同注入负对照须量出 ≥0.20）。
- 记行：`EXPORT pdf geoband` / `EXPORT html geoband`（分数入行，MomentDiagCoverage anchors 双登记）。全部 fail-closed（no-band/no-measure 落红、60s 看门狗含 geo 兜底）。

**三态几何对账（纸宽 612 分数）**：

| 量 | 0.9.114 | 0.9.115 | 收敛后 |
|---|---|---|---|
| 背景抵达左/右 | 0.074 / 0.926（露白） | 0.000 / 1.000 | 0.000 / 1.000（不变） |
| 内容左内缩 | 61.35 → 0.100 | 16 → 0.026 | 61.35 → 0.100 |
| 内容列宽 | 489.3 → 0.800 | 580 → 0.948 | 489.3 → 0.800 |
| 内容上内缩 | 24 → — | 24 | 24（不变） |
| 页眉钮左缘 | 纸心 − 50vw（三态同式） | 同左 | 同左（不变） |

**收敛欠账（登记、不在本线文件面内处置）**：自绘引擎 margin=45 为平行提供者——共存理由成立（用户裁定 D1 的阶段二换核面、CoreText 技术不消费 CSS），但其内缩规格（45）与收敛规格（61.35）差 16.35、页眉钮位（距纸缘 16）与打印链的居中 breakout 亦不同形；阶段二换核时必须按收敛规格重定 margin（45.35 边距量 + 16 壳内距同账），否则换核即再出一次布局漂移。Web 打印面（padding 0 + @page 16mm、总内缩 45.35）与原生收敛规格不同值——Web 无 PDF 出口、该面只管浏览器真实纸张打印（纸边本由打印机边距承担），不在本线作用域，报主线裁。

## 4. 数据四维交代

- **实时性**：导出为时点快照；收敛落在文档组装时消费的 CSS 定义单点（编译期字面、无缓存样式表），新构建起每次导出即生效。
- **准确性**：内容内缩由构造守恒（calc 两分量即 114 两提供者的原值）；探针以渲染像素/JS rect 报实际抵达分数（3 位小数），非声明值自读。
- **完整性**：背景绘画域零改动（出血不回退）；纵向、页眉、双栏间隙、合并分段几何全不动；MD 无几何面不受影响；自绘小样判读面（pdf_draw_*）不经本 CSS、不受影响。
- **可靠性**：负对照双面守仪器（纸面框窄化对照 + 内容带加宽对照）；PR234-19 普查锁防平行提供者回潮；新检查 fail-closed；geoband 记行使装机断点可直读。

## 5. 验证账

- verify_ios_static：**STATIC ALL PASS**（含改判 PR234-4 ✓、新 PR234-19 ✓、PR234-20 ✓）。
- swiftc -parse：改动五文件（MomentExportStyles / MomentBridgeExportProbe / MomentBridgeExportProbeBg / MomentBridgeExportProbeFixture / MomentDiagCoverage）全过；verify 分片 bash -n 过。
- 真类型检（tree 全量构建）：改动五文件以 md5 对账换入 tree 克隆（115 尖）后跑 build-app2.sh 全量——编译 objects ok → 链接 → ipa 产出（14,852,802 B），日志 error 计数 0；检后五文件已还原、tree git 状态无已跟踪改动。此为整模块真编译，覆盖逐文件 primary 口径。
- 文件体量：Probe 936 行、ProbeBg 892 行（ProbeGeoMeasurer 随量测共用面迁入 Bg 册、Probe 本体由 1005 回落）、Styles 277、Fixture 496、DiagCoverage 793——全在 SZ216 锁内；无新增文件、构建计数不变（无新文件入册）。
- 未跑：全量冒烟归合流批（验证合并跑口径）；探针实跑归装机桥验（§6）。

## 6. 装机判读法（确认清单）

1. 桥跑 export_probe（总项 93）：新增七项全 ✓ 且 detail 分数落带——`pdf_geo_band` l≈0.100 w≈0.800、`pdf_geo_band_columns` l≈0.100 w≈0.380、`pdf_geo_narrow_control` l≈0.245、`html_geo_band` l≈0.026 w≈0.948、`html_geo_chrome` back≈0.026、`html_geo_columns` l≈0.026 gap≈24.0、`html_geo_narrow_control` l≈0.245；Diag `EXPORT pdf geoband` / `EXPORT html geoband` 各行同值。
2. 不回退对账：纸面框族（pdf_bgimg_paper_frame、pdf_bgs_*_paper）仍 l≈0.000 r≈1.000；pdf_bgs_*_bottom、pdf_bgimg_cover_*、pdf_merged_bottom、pdf_long_*、pdf_draw_* 读数与 115 同口径不变。
3. 用户实篇：重导《装修踩坑清单》PDF——复选圆圈列回到纸面内缩约一成处、右侧空带消失、背景仍满幅四边；同篇 HTML 导出打开（屏面）内缩与编辑页同量级、自 HTML 打印/转 PDF 时同 PDF 口径。
4. 双栏篇任选一篇导出 PDF：两栏整体内缩同单栏、栏间隙均匀。

## 7. 边界

- 自绘阶段二换核的 margin 重定（§3 欠账）归自绘线处置，本线未碰 MomentExportPdfDraw* 文件面（与正文点击续修线、底表根治线亦无文件交叠）。
- Web 侧 export.rs 未动（§3 登记报裁）。
- 若装机后 pdf_geo_band 分数偏离带内，geoband 记行分数即下一假设（格式化器对 calc/mm 的解析面）的判别读数，由仪器承接、不靠推断。
