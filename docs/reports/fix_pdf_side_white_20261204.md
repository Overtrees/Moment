# PDF 导出左右白边定因与根治（fix_pdf_side_white_20261204）

> 状态：证据层记录——本线定因与修复的落码账，形成于落码时点；装机判读以 §5 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行
> 分支：`fix/pdf-side-white-20261204`（基点 release/0.9.114 尖 52544662），归下一合流批。
> 触发：2026-12-04 18:27 用户真机实报 0.9.114：《使用指南》（自定义深色背景）导出 PDF——背景已满页高（0.9.114 纵向根治生效），但左右各有一条白边：快照整体比纸面窄、居中，两侧露白，正文文本随之收窄（整布局盒内缩、非仅背景）。编辑页内背景贴边全幅，按导出 = 编辑页一比一复刻口径，PDF 纸面应全幅绘画。

## 1. 定因（证据分级）

**主因 · @page 边距内缩打印布局盒（代码 proven；设备形态与实报逐项吻合）**：宽度全链通读——

- 原生侧零边距（代码 proven）：PdfMaker 离屏 WKWebView 帧 612×792；`PdfSinglePageRenderer` 的 paperRect 与 printableRect 均 override 为内容实测 rect（宽 = scrollView.contentSize.width = 612）；`UIGraphicsBeginPDFContextToData` 的 outRect = (0,0,612, 页高×页数) 全纸面。全仓 Swift 无 UIPrintInfo/paperSize/printInfo 任何纸面设置（grep 零命中）。0.9.114 新增的纸面收敛循环只调页高（页数/高向），宽向无处理——但宽向在原生侧本无可处理：纸面声明已是全出血。
- 唯一的边距输入（代码 proven）：快照 CSS `@page{size:auto;margin:16mm}`（MomentExportStyles.swift）。WebCore 分页布局中，@page margin 内缩的是页面内容盒——而 `.moment-export-page`（0.9.114 定案的背景唯一绘画者）与全部正文恰恰布局在此盒内。16mm ≈ 45.35pt/侧：布局宽 612 − 2×45.35 ≈ 521.3pt，边距环无绘画者（0.9.114 已证 body 内联色在打印面不作根背景传播，环内无任何兜底绘画）→ 两侧露白；正文列随盒收窄——与实报「整布局对称内缩、满页高」逐项吻合（纵向不受影响：高度链由 min-height:100% + 纸面收敛单独承担，与边距环无关，这正是 114 纵向全绿而横向带病的原因）。
- 设计意图旁证（代码 proven）：自绘设计（MomentExportPdfDraw 注释）以 Letter 612×792、四边距 45pt（≈16mm）为**内容列**边距，而其背景由构造逐页填满全纸——即按产品自身设计，16mm 量级只应约束内容列、绝不应内缩背景绘画层。屏面形态同理：`.moment-export-page` 满幅、内容靠 shell padding（24/16）内缩。
- 设备旁证（inferred 强）：0.9.114 探针长篇背景图夹具 DocFrame rightFrac = 0.93 ≈ (612−45.35)/612 = 0.926（两位小数吻合）；其 cover_bottom 恰缺 6 点（30/36），与「最外两列采样落侧带」模式吻合。本线新增纸面框检查以 3 位小数复测（见 §2）。

**已排除的候选（代码 proven 逐条）**：

- 快照宽 < 纸宽被居中：纸宽 = 内容宽 = 612 = 屏面布局宽（Diag `EXPORT pdf render size=612x…` 各行互证）；renderer 绘制域 = 整个 outRect，代码中无居中变换。
- 格式化器默认页边距未清：printableRect 已被 override 为全内容 rect，原生链不存在第二个默认边距；能作用于布局的边距只剩 WebCore 分页布局内的 @page。
- body/shell 边距：`body{margin:0}`；@media print 下 shell `width:100%;max-width:none`。

**未决分布（unknown，本线以仪器收口、不带疑落码）**：0.9.114 探针短篇四形态的页底采样（页框分数、列 0.04..0.96）曾 36/36 全过——若 @page 内缩均匀作用，列 0.04（≈24.5pt）应落侧带而 miss。故内缩随文档高度的分布未完全定性（用户中长篇实报中招、长篇夹具见 0.93 签名、短篇夹具采样未见）。本线处置：删除唯一边距机制（对无内缩形态零影响、对有内缩形态根治）+ 纸面框量测覆盖全部夹具类别（§2），装机判读以分数定分布、不再靠推断。本机 Playwright WebKit 对照实验曾尝试（桌面 WebKit ≠ WKWebView 格式化器、本只作旁证），因本地 WPE 环境无法建页未成，未用作证据。

## 2. 修复

1. **产品单点（绘画域 = 纸面全框的定义点）**：MomentExportStyles.swift `@page{size:auto;margin:16mm}` → `margin:0`，css 文档注释同步交代。宽高同口径：纵向绘画域由 0.9.114 的高度链定义、横向自此由 @page margin:0 定义，两轴皆以纸面全框为域；内容内缩仍由 shell padding 单点承担（屏面/打印同值不变）。单篇与合并文档共用同一 CSS、同点生效。HTML 出口连带：@page 仅作用于 HTML 文件的浏览器打印，全出血打印与文档全幅设计一致。
2. **探针纸面框（量测盲区补齐，红线第 9 条）**：MomentBridgeExportProbeBg 新增 `paperFrame`——以期望背景本体色在页框渲染上逐边扫描定界（patch 比对、边 = 首个命中占比 ≥1/2 的列/行），四边分数 3 位小数；`pdfPaperFrameCheck` 接入长篇图夹具（`pdf_bgimg_paper_frame`）与短篇四形态（`pdf_bgs_<variant>_paper`），判读口径：左/上 ≤0.010、右/下 ≥0.990；分数同入 detail 与 Diag 记行 `EXPORT pdf paperframe`（MomentDiagCoverage 已登记锚）。此前探针以 DocFrame 文档框取点，纸面级横向白边在其框外不可见——此盲区为本线认账并补齐的量测缺口。
3. **负对照**：`pdf_paper_narrow_control`——短篇 light 夹具文档注入窄化规则（绘画层宽 80% 居中、两侧各约 10% 纸面带）经同一 PdfMaker 链另制一册（Probe 新增 runPaperNarrowStage，串于短篇矩阵之后、看门狗 fail-closed 同步），paperFrame 须量出带（左 ≥0.05、右 ≤0.95），量不出即本项红——仪器盲区不许出厂。
4. **静态锁 PR234-18**（verify_ios.d/11-g200-g217.sh）：@page margin:0 在位 + `margin:16mm` 零残留（负面对照 grep）+ paperFrame/纸面检查/负对照/stage/记行锚齐备。

## 3. 数据四维交代

- **实时性**：导出为时点快照；修复落在文档组装时消费的 CSS 定义单点（编译期字面、无缓存样式表路径），新构建起每次导出即生效，无收敛延迟面。
- **准确性**：绘画域自此由纸面 rect 定义（与 PdfMaker 声明同源），不再由分页媒体默认边距派生；探针分数报告实际绘画抵达纸面的真值（3 位小数）。
- **完整性**：零内容改动——布局盒扩至纸面盒，内容列保持设计内缩（shell padding 不变）；纵向行为不回退：@media print 高度链与 PdfMaker 页数收敛循环未动；合并文档同 CSS 单点同效。
- **可靠性**：负对照守仪器、PR234-18 锁机制（含退役值负面 grep）；新检查全部 fail-closed（no-pdf/no-frame 落红、60s 看门狗含 runPaperNarrow(nil)）；Diag paperframe 记行使装机断点可直读。

## 4. 验证账

- verify_ios_static：STATIC ALL PASS（含 PR234-18 ✓）。
- swiftc -parse：改动四文件（MomentExportStyles / MomentBridgeExportProbeBg / MomentBridgeExportProbe / MomentDiagCoverage）全过；verify 脚本 bash -n 过。
- 改动文件真类型检：本机执行时点 MemAvailable 694MB、低于双机分工 1200MiB 开跑线，未在本机跑逐文件 primary 真编译；已逐点做签名对读（rgbaPixels/patchSamplePx/parseCSSColor/DiagLog.log/PdfMaker.make/ExportHtml.document 的调用形态与 DocFrame、pdfBgShortChecks、runShortStage 既有调用点逐一同式）。全量类型检随组版在 tree 冒烟收口（组版归主线）。
- 文件体量：ProbeBg 647 行、Probe 731 行，均在 SZ216 锁内；无新增文件、无构建计数变化。

## 5. 装机判读法（确认清单）

1. 桥跑 export_probe：`pdf_bgimg_paper_frame` 与 `pdf_bgs_{light,dark,custom,image}_paper` 全 ✓，detail 分数 l≈0.000 r≈1.000 t≈0.000 b≈1.000（3 位小数）；Diag `EXPORT pdf paperframe` 各行同值。
2. `pdf_paper_narrow_control` ✓ 且 detail 约 l=0.100 r=0.900——对照册本就带人工白边，✓ 的含义是仪器量出了它。
3. 不回退对账（与 0.9.114 读数同口径）：pdf_bgs_*_bottom、pdf_bgimg_cover_bottom/right、pdf_merged_bottom、pdf_long_* 读数不变。
4. 用户实篇：重导《使用指南》——背景贴纸面左右两边、全高；正文列内缩与编辑页一致（shell padding 量级），无白色侧带。

## 6. 边界

- Web 导出侧存有同式 @page 规则（rust/apps/web/src/editor/export.rs）：Web 无 PDF 出口，该规则只管 HTML 文件在真实纸张上的浏览器打印，语境不同，本线未动、报主线裁。
- 自绘面（MomentExportPdfDraw*）为并行线文件面，本线未碰；其 45pt 内容边距为自绘自身设计常数，与本修复无耦合。
- 若装机后任一夹具类别仍见内缩分数，paperframe 分数即下一假设（格式化器侧缩放）的判别读数——由仪器承接、不靠推断。
