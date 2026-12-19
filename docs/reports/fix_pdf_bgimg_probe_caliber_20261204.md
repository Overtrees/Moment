# PDF 背景覆盖探针采样口径定因与根治（fix_pdf_bgimg_probe_caliber_20261204）

> 状态：证据层记录——本线定因与修复的落码账，形成于落码时点；装机判读以 §5 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行
> 分支：`fix/pdf-bgimg-probe-caliber-20261204`（基点 feat/pdf-selfdraw-20261204 尖 b50accca，探针基线在此），归 0.9.114 队列。
> 触发：2026-12-04 16:18 自绘小样包装机桥跑 export_probe——pdf_bgimg_made ✓，但 pdf_bgimg_cover_bottom match=0/36、pdf_bgimg_cover_right match=0/12 全灭，Diag 行 `EXPORT pdf bgcover bottom=0/36 right=0/12`；负对照 pdf_bgimg_absent_control 亦 FAIL 且 flat=0/36、tinted=0/36（无图长夹具页底采样既非平色也非合成色，采样面本身可疑）。同日 16:20 用户在同包上重导其实篇（带自定义背景图）确认背景图已正常全页覆盖——ff45912e 修复在真实文档路径 proven 生效（其后用户补充判读：该结论适用于长篇实篇；短篇半白为另一产品问题、另线处置，与本线量测面互不替代，见 §6 边界）。

## 1. 定因（证据分级）

**缺陷一 · 夹具刺激图截断（proven，数据级、本机解码实证）**：背景夹具图 `bgPngDataURL`（MomentBridgeExportProbeFixture.swift）的 base64 在源码中被截断——解码后全长 216B：IHDR 240×80/RGB8，IDAT 声明 243B 而实存仅 175B，zlib 流不完整、无 IEND，本机以标准解码器复核 inflate 直接失败。后果：该图在导出文档的 `.export-bg` 层中根本无法成像，背景层实际只剩面纱（opacity 0.35 的根色层）罩在同色 body 底上 ≈ 平色——正对照期望的合成色（#1e6fff×0.65 + 面纱×0.35）无从出现，cover_bottom/right 全灭与产品是否覆盖无关、由刺激构造决定。同常量还被自绘夹具用作 probe-img 文件条目与背景图（见 §6）。

**缺陷二 · 采样框假设页框 == 文档框（代码 proven；设备几何 inferred 强）**：初版采样以 PDF 页框分数取点（页底 = 页框高 0.90/0.94/0.98、右列 x=0.985）。而 PdfMaker 的拼接几何在代码上明文：输出页高 = 纸面高 × 格式化器页数（`pageH * pages`，MomentExportPdf.swift render 段），纸面高取屏面实测 contentSize；打印布局高与屏面实测高不等（@media print 的 break-inside:avoid 只推不拉、页眉 100vw 等增高源已由 PDF 定因线逐条点名），格式化器页数 ≥2 时拼接页的页尾是文档绘画范围之外的未绘画带。PDFKit 渲染中未绘画区呈白（旁证：0.9.113 装机 pdf_bg_color 众数桶 #f7f7f7——即 240+ 的近白桶——份额约 51%，与「一整片拼接页未绘画」量级吻合，而期望平色 #dae3f0 落在另一桶）。于是：背景夹具的页底三行恒落在白带（与缺陷一同向、各自充分）；长夹具负对照的页底采样同落白带——白色与平色 #dae3f0 的 R 通道差 0.145 > 容差 0.10、与合成色差更大，故 flat=0/36 且 tinted=0/36。**负对照在此恰恰尽职**：它就是采样器的量测自检（已知平色文档页底须回平色），其双零是采样框之病的正确报警；f88b 线夹具设计注释以「纸面 ≈4,000pt 单页」为前提，未计入生成面的拼接几何。

**已证伪的候选**：期望色合成式（与生成面 ExportChrome.backgroundLayer 的 img + veil(opacity) 构造逐项同式、输入同取夹具 ctx 落值，无罪）；body 边距（基础 CSS `body{margin:0}` 在位）；采样方向翻转（histogram 通道与自绘面采样共用 rgbaPixels 且各自有 sane 读数史，白带说已足以解释三项读数、无需引入翻转假设——此项定级 inferred 不承重）。

## 2. 修复（全在探针/夹具面，产品面零改动）

1. **刺激图重生（Fixture）**：本地以标准编码器重生 240×80 纯色 #1e6fff PNG（233B、IEND 完整），落码前本地回环验证（解码全像素逐值 = #1e6fff）；`bgPngDataURL` 可见性由 private 放宽 internal，供判读面自检引用（同 enum 跨文件 extension）。
2. **刺激自检成项（新检查 pdf_bgimg_stimulus）**：探针内经 MediaDecode 解码单点解出夹具图（守 MS205 解码普查口径——初稿曾直用 UIImage(data:) 致 MS205 红、已改走单点），断言尺寸 240×80 且中心/四角像素与 bgImgRGB 逐通道差 ≤0.02。坏刺激从此落本项独立红，不再伪装成覆盖红。
3. **采样框改判为文档框（DocFrame）**：每文档只渲染一次，由像素面自身定界——非白判据 = 任一通道 <243（平色底 218/227/240 皆达标、未绘画白不达标）；底缘 = 自底向上首个绘画行（行内采样列绘画占比 ≥1/2），右缘 = 底带行段内最右绘画列；底缘 ≤ 页高 1/4 判无框（no-frame 红、不冒充未覆盖）。页底网格（底缘 0.90/0.94/0.98 × 横向十二列）与右缘列（右缘内缩 4px × 纵向 0.15..0.95）一律在文档框内取点，判据阈值（≥65%）不变；负对照同框取点（flat ≥65%、tinted ≤35% 不变）。判读读数增补：pdf_bgimg_made detail 带 pageH；cover 两项 detail 与 Diag `EXPORT pdf bgcover` 行（锚不变）带 edge（底缘占页框高比）/redge 读数——拼接几何在下趟判读中直接可见。
4. **背景制渲染读数进 payload（Probe 本体）**：bgMaker 接 onRenderInfo，payload 增 renderInfoBg（formatterPages/settleTicks），与短/长两制同式，页数判别不再只靠 Diag 行。
5. **采样原语收口**：patchSample 改为经 patchSamplePx 共用 5×5 均值本体（分数入点行为逐值不变）；自绘面 matchRatio 零触碰。
6. **锁**：新组 PR234-14（刺激自检 + DocFrame/bottomPoints/frameMatch + renderInfoBg + 新图 base64 特征段）；PR234-11/12/13 判据不动。探针检查总数 71 → 72（+pdf_bgimg_stimulus）。

## 3. 数据四维（本线为量测面改动，逐维交代）

- 实时性：探针单趟内渲染一次定框即判，无跨趟状态；读数（edge/页数）随当趟 payload 即达。
- 准确性：采样点由渲染像素实测界定（非几何推算）；期望色仍取夹具 ctx 落值合成、与生成面构造同式；刺激真值由探针内解码实测（尺寸 + 五点像素），非声明值。
- 完整性：检查面只增不减（+1 刺激项；原四项判据阈值不变）；负对照保留且口径加固（同框取点后仍须 flat 满、tinted 低）。
- 可靠性：无框/无期望/无 PDF 各有独立红名（no-frame/no-expect/no-pdf），不互相冒充；解码走 MediaDecode 单点、失败落 undecodable 红；DocFrame 底缘下限守卫防全白页伪框。

## 4. 已取得的验证（与故障层匹配面）

- 静态段 `verify_ios_static.sh`：**STATIC ALL PASS**（含新锁 PR234-14、PR234-13 不动、MS205 解码普查在改走 MediaDecode 单点后全绿；SZ216 在位——ProbePdf 现 968 行、余量 32，见 §6）。
- 改动三文件（MomentBridgeExportProbeFixture / MomentBridgeExportProbePdf / MomentBridgeExportProbe）以 build-app2.sh 原参数（COMMON 同值、全文件集次级输入）逐个 primary 真编译：**全零 error、.o 皆产出**。
- 夹具 PNG 本地回环：base64 → 解码 → 全像素 #1e6fff、尺寸 240×80、IEND 在位（落码前验、非回读自写值：以独立解码器全量解出像素面核对）。
- 设备面复验不在本线：按派单纪律，修后复验走主线直执出包（小样包），判读清单见 §5。

## 5. 装机确认清单（下趟小样包桥跑 export_probe，确认而非发现）

1. `pdf_bgimg_stimulus` ✓：detail 应为 `size=240x80 worst≈0.000` 量级。此项红 = 刺激又坏，先修刺激、不看覆盖项。
2. `pdf_bgimg_cover_bottom` ✓：detail `match=36/36 edge=<1`（edge <1 即拼接几何在场、本次改判的正对面）；`pdf_bgimg_cover_right` ✓：`match=12/12 redge≈1.00`。
3. `pdf_bgimg_absent_control` ✓：`flat=36/36 tinted=0/36 edge=<1`——量测自检复位（已知平色文档在文档框内回平色）。
4. payload `renderInfoBg.formatterPages` 与 checks 中 pageH、edge 三者互证：pageH ≈ 纸面高 × pages、edge ≈ 文档高 / pageH。
5. 判读分流（若仍红）：刺激绿 + edge 合理而 cover 红 → 才是夹具路径上的产品/几何问题，携 edge 与 renderInfoBg 读数回主线定因，不再先疑采样。
6. 既有检查零回归（总数 72）；Diag `EXPORT pdf bgcover … edge=…` 行与 checks detail 同值。

## 6. 边界与未竟面

- **产品面零触碰**：用户其后补充的短篇导出半白（色/图同病、页框高 > 内容高时背景只画到内容高）是产品生成面问题、已另线扩围处置；本线 DocFrame 判读与其兼容——若某文档背景层在文档内中途停画，其下方内容行仍是绘画行、底缘仍定在文档底、底带采样将如实读到停画区而判红，不会被本改判掩盖。
- **自绘夹具连带**：bgPngDataURL 同时是自绘夹具的 probe-img 与背景图——刺激修复后自绘面 pdf_draw_* 的图片/背景采样才第一次拿到完好刺激，自绘线下趟判读请以此为基线（其装机接线问题归自绘线、本线未动 PdfDraw*）。
- **体量余量点名**：MomentBridgeExportProbePdf.swift 现 968 行（SZ216 上限 1000、余 32 行）；后续再给 PDF 判读面加检查，应先把背景覆盖段拆出独立文件，不在本文件续涨。
- **渲染次数**：DocFrame 每文档只渲染一次（底/右/flat/tinted 共用同一位图），较初版四次 matchRatio 渲染不增反减；长夹具拼接页位图约 612×22004 像素在本机与真机内存下均已由初版同式渲染验证过量级。
