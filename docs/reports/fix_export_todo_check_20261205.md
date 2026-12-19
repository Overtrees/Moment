# 导出三面根治：待办已办勾被蓝圆盖住 + 打印面图形量尺分家 + 探针量面缺口

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行

- 线名：fix_export_todo_check_20261205（含 fix_export_print_scale 同批）
- 基点：release/0.9.118 @ 835266c7；分支 fix/export-todo-check-20261205（独立小线，合流组版归主线批）
- 触发：0.9.118 装机导出《装修踩坑清单》同篇三面实报——① 已办待办在 HTML 与 PDF 双面均为实心蓝圆、无白勾；② 同篇 612 宽对位：已办圆径 HTML 0.0556 vs PDF 0.0449（×0.807）；③ 页眉图形整体同倍缩于居中窄带（返回钮左缘 0.042 vs 0.133 等），而文字位置两面一致。

## 一、通读账（消费面全列）

导出待办与页眉的 markup/CSS 只有一条生产链，消费面如下：

| 面 | 生产者 | 消费方 |
|---|---|---|
| 待办/页眉 markup | `MomentExportBlocks.swift`（todo 行）、`MomentExportChrome.swift`（页眉 chrome）为唯一生产者 | HTML 文档、合并文档、PDF 打印面、探针夹具 |
| 导出 CSS | `ExportTheme.css`（`MomentExportStyles.swift`）单点生成 | 同上三面共用同一份 CSS 文本 |
| HTML 文档 | `MomentExportHtml.swift`（单篇 .moment-export-page / 合并 .moment-export-section 两形态） | 文件导出、探针 html 面 |
| PDF 生产面 | `MomentExportPdf.swift` 的 `PdfMaker`（离屏 WKWebView 612×792 + 打印格式化器分页） | 编辑页导出（MomentEditorModelDragExport）、多选导出（MomentHomeMultiSelect）——**生产 PDF 只此一面** |
| PDF 自绘面 | `MomentExportPdfDraw*.swift`（PdfDrawMaker，pt 直绘） | 0.9.118 时点仅探针在用（阶段二未换核），不经 CSS |
| 探针 | `MomentBridgeExportProbe{,Fixture,Pdf,Bg}.swift` + 本批新册 `MomentBridgeExportProbePixel.swift` | export_probe 桥工具 |

结论：✓ 盖勾与图形缩水同属「CSS + 打印面」一条链；自绘面为独立 pt 绘制链，与本批缺陷无涉（见定因二的面归属纠正）。

## 二、定因

### 1. ✓ 盖勾：定位伪元素恒画在非定位文本之上（proven）

- 已办 markup 为 `<span class="todo-checkbox is-checked">✓</span>`，✓ 是裸文本节点（用户 upload.html 实物已核，同构 ×2）。
- `.todo-checkbox` 本体为 grid 居中容器；蓝圆由 `::before` 绘制：`position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);background:var(--color-accent)`。按 CSS 绘画次序，定位后代（含定位伪元素）画在非定位文本内容之上——白 ✓ 被自己的圆盖住，与字号、颜色无关。
- PDF 实物（lQ.pdf）旁证：✓ 在文本层存在且与圆心同位，disc 内近白像素为 0——字在、被盖，非缺字。

### 2. 图形量尺分家：打印布局视口（≈765）与 vw 参照（612）分家（proven，含面归属纠正）

**面归属纠正**：派单初判把圆径缩水与页眉窄带归于「PDF 自绘面（PdfDrawMaker）旧 765 基准残留」——通读后证伪，缺陷在**打印面**，自绘面无病：

- 生产 PDF 只走 PdfMaker（调用点两处如上）；PdfDrawMaker 在 118 仅探针在用，用户手中的 PDF 不可能出自自绘面。
- 自绘面代码逐值正确：`PdfDrawEngine.pageW=612`、`margin=pageW×16/393`、`scaleK=pageW/393`；theme.todoD 经 parseVW 折算 = 5.598×612/100 = 34.26pt；drawHeader 返回钮中心 (16+23)k、径 46k → 左缘分数 0.0407、径分数 0.117，与 HTML 同值。
- 打印面机制：PdfMaker 以 612 CSS px 宽的离屏 WebView 渲染，但打印格式化器的布局视口约为 **765 CSS px**（116 期探针已记档：注入 150px 读回分数 0.196 = 150/765）。CSS 中 `%` 按包含块（765 系）折算、`vw` 按 WebView 框（612）折算，两把尺自此分家：
  - 文字面位置全由 % 驱动（列 padding 4.0712%、todo 槽 12.1884% 等），分数与视口宽无关 → 两面同值（待办文 0.1923 ✓）。
  - 页眉带 `width:100vw`(=612) + `margin-left:calc(50% − 50vw)`（% 对 765 包含块、vw 对 612）→ 页眉带在 765 布局内居中窄化，带内一切 vw 尺寸再乘 612/765≈0.80。
  - 待办圆径 `--todo-d` 以 vw 发出 → 同乘 0.80。

复算账（模型 → 实测，612 宽分数）：

| 量 | 模型复算 | 实测 | 判 |
|---|---|---|---|
| 返回钮左缘 | (765−612)/2/765 + 16/393×612/765 = 0.1325 | 0.133 | ✓ |
| 返回钮径 | 46/393×612/765 = 0.0936 | 0.092 | ✓ |
| 头像径 | 72/393×612/765 = 0.1466 | 0.145 | ✓ |
| 更多钮右缘 | 1 − 0.1325 = 0.8674 | 0.866 | ✓ |
| 待办圆径 | 34.26×612/765 /612 = 0.0448 | 0.0449 | ✓ |
| 待办文左缘 | % 驱动、与视口无关 = 0.1923 | 0.1923 | ✓ |

### 3. 探针量面缺口：圆径与页眉图形从未被量（漏网根因）

export_probe 此前只有 html_todo_geo 量圆径（::before 计算宽、屏面）；PDF 两面（pdf_todo_geo / pdf_draw_todo_geo）只量圆左缘与文起点——圆在槽内居中，径缩水时左缘位移仅半个径差（≈0.0056），藏在 ±0.011 容差内。故 118 装机探针 pdf_todo_geo 判绿（c=0.092/t=0.191）而径已 ×0.807；页眉图形（钮左缘/右缘/钮径/头像径）在 PDF 面从无断言。

## 三、落码

### 1. ✓ 绘画序根治（构造上不可再盖）

- `MomentExportBlocks.swift`：已办 ✓ 改包内层元素 `<span class="todo-check">✓</span>`（未办不发，空心圆形态不变）。
- `MomentExportStyles.swift`：`.todo-checkbox` 去 `position:relative`；`::before` 改为**非定位网格项**（`grid-area:1/1`，删 absolute/left/top/transform，尺寸/边框/圆角逐值不变）；新增 `.todo-check{grid-area:1/1;position:relative}`。圆与勾同格叠放、按文档序先后绘制——圆先画、勾后画，不存在覆盖路径。

### 2. 量尺收敛：vw → cqw 全量改判（单一提供者 = 包装层实宽）

- 根治点：cqw 的参照是最近容器祖先的实宽。导出页包装层（.moment-export-page）与合并分段（.moment-export-section）即文档实宽本身——屏面 = 文件宽、打印面 = 页框宽，两种呈现下 cqw 恒等于实宽的 1%，第二量尺在构造上消失；% 面逐值不动。
- `MomentExportStyles.swift`：数值 vw 字面全量改 cqw（100/50/1.7812/1.5267/7.1247/4.8346/5.5979/0.7634/21.6285）；vars `--media-gap`、`--todo-d` 发出单位改 cqw；`.moment-export-page` 规则加 `container-type:inline-size`（容器单点）。
- `MomentExportHtml.swift`：合并分段 `.moment-export-section` 同加 `container-type:inline-size`（合并文档不用页面包装层，必须在此补齐同一单点）。
- `MomentExportPdfDraw.swift`：parseVW 改为接受 cqw 后缀（兼容旧 vw），折算式不变（值 × pageW/100——自绘面包装层实宽即页宽，语义同式）；函数名保留（PR234-26 锁名）。
- 注释同步：Styles css 头几何段、--media-gap/--todo-d 注、待办行段（cqw + 绘画序）；PdfDrawBlocks/Chrome 措辞随改。

### 3. 探针补齐量面（R51 同批）

新册 `MomentBridgeExportProbePixel.swift`（探针三册均已触体量锁 1000 行，新检查只能新册）：

- **pdf_todo_checked_glyph**：已办行圆内盘（半径 0.30×径）accent 过半（确认实心圆在位）且近白像素 ≥8（勾形在位）——旧形态近白 = 0 必红。
- **pdf_todo_unchecked_hollow**（负对照）：未办行盘内 accent 像素 == 0，空心圆守恒。
- **pdf_header_back_left / more_right / btn_diam / avatar_diam**：期望 = 编辑页比例（16/393、1−16/393、46/393、72/393，各 ±0.012）；旧形态实测（0.133/0.866/0.092/0.145）全在带外必红。
- 行定位与既有 todoRowFrame 同式（bandScan + 带下行组），分类按盘内 accent 占比（防圆心单像素被勾笔画误判）；Diag 新记行 `EXPORT pdf todopix`、`EXPORT pdf headergeo`（DiagCoverage export 条目已登记文件与两锚）。
- `MomentBridgeExportProbePdf.swift`：pdf_todo_geo / pdf_draw_todo_geo 共用函数增**圆径断言** |实测 − 期望| ≤ 0.006，期望 = min(动态字 22, 30)/393（与 html_todo_geo 同血统）；缺陷差 0.0111 在带外、栅格 ±2px≈0.003 在带内；detail 增 `d=%.3f expd=%.3f`。
- `MomentBridgeExportProbe.swift`：single 趟接线两新检查（同一几何 PDF 数据）。探针总项 106 → **112**。

### 4. 构建与静态锁改判账（计数税）

- 新文件入册：build-app2.d 全 9 段 189 处清单插入 + 以 ProbeBg primary 遍整遍克隆出 Pixel primary 遍（-o bridge_export_probe_pixel.o）+ 10-tail 链接行补 .o。
- 实测对账（BUILDALL 拼接前后）：每文件出现 189 → **190** 行、swift-frontend 总遍数 191 → **192**、新 .o 出现恰 2（编译 + 链接）。
- verify 改判：全仓 grep-count 锁 189→190（02/04/05/06/07/08/09/10/11 段共 43 处 + python 三处）；MS218-8 总遍数 191→192（附血统注）；GS96-2 导出族十五→十六文件（两清单 + ok 文案 + 血统注）；[1] FILE_EXEMPT 增 Pixel（判读串同性质豁免随立）；PR234-4 页眉字面 vw→cqw、PR234-27 calc 字面随改（各附改判注）；PR234-9/11 页面规则字面随 container-type 声明更新（机制不变）；PR234-26 ok 文案 vw→cqw。
- 新锁 **PR234-28**：cqw 容器双单点 + cqw 字面 + 数字 vw 清零 + 网格绘画序结构 + todo-check 落位 + 探针新检查/圆径断言落位，成套守新机制。

## 四、修复前后对位（以返回钮为参照）

圆左缘相对返回钮左缘（612 宽分数）：

| | 现 PDF | 修复后目标（= HTML） |
|---|---|---|
| 圆左缘 − 返回钮左缘 | **−0.041** | **+0.044** |

全量对位（分数，612 宽）：

| 量 | HTML（=编辑页比例） | PDF 修复前 | PDF 修复后期望 |
|---|---|---|---|
| 返回钮左缘 | 0.042 | 0.133 | 0.041 |
| 返回钮径 | 0.114 | 0.092 | 0.117 |
| 头像径 | 0.179 | 0.145 | 0.183 |
| 更多钮右缘 | 0.957 | 0.866 | 0.959 |
| 待办圆径 | 0.0556 | 0.0449 | 0.0560 |
| 待办文左缘 | 0.1923 | 0.1923 | 0.1923（不动） |

（修复后期望列为编辑页比例构造值，与 HTML 实测的千分位差为栅格/字重舍入，非量尺差。）

## 五、验证账

- 静态门禁：`verify_ios_static.sh` **STATIC ALL PASS**（1089 项 ✓、0 红），含新锁 PR234-28、改判后 PR234-4/9/11/26/27、GS96-2、MS218-8、DC181-2。
- 类型检：改动/新增 10 个 Swift 文件逐个以构建同款参数 primary 真编译（本机 Swift 6.4.2 工具链），全 rc=0、.o 全产出、日志为空。
- 数据四维：本批为呈现层几何/绘画序修复，不涉数据读写；准确性维 = 期望值全部由编辑页比例单点推导（无第二常数），完整性维 = 负对照（未办空心圆）与旧字面清零锁守恒。
- 未竟面（归合流批，非本线未竟）：全量 verify 与 tree 冒烟按合批口径在合流树跑；export_probe 112 项的真机判读归组版装机。

## 六、装机判读法（合流组版后）

同篇《装修踩坑清单》重新导出 PDF + HTML 对照：

1. 已办待办：蓝圆内白勾可见（HTML/PDF 双面）。
2. 圆径与 HTML 同值（目检同大；探针 pdf_todo_geo detail 带 d≈expd）。
3. 页眉：返回钮左缘与正文列左缘对齐（不再内缩），头像/钮径与 HTML 同大。
4. export_probe 应 112 项：pdf_todo_checked_glyph、pdf_todo_unchecked_hollow、pdf_header_* 四项绿；旧账四项（pdf_text_body/pdf_text_controls/pdf_visual_body/pdf_long_tail）不在本线范围。
