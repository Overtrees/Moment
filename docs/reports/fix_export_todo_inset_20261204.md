# 导出待办行左间距根治（fix_export_todo_inset_20261204）

> 状态：证据层记录——本线通读、定因与根治的落码账，形成于落码时点；装机判读以 §7 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_export_fidelity_full_20261205.md 取代
> 原生分支：`fix/export-todo-row-inset-20261204`（基点 release/0.9.116 尖 `e0161370`）。合流/组版归主线，本线不自合不自推。
> 触发：0.9.116 装机用户实报——导《装修踩坑清单》PDF 待办行左间距与编辑页不一致；主线量测（归一化宽）：勾选框左缘 PDF 9.9% vs 编辑页 8.7%、**文字起点 PDF 14.9% vs 编辑页 22.0%**；用户补充判读锚：编辑页截图归一坐标中待办文字起点（220）位于返回钮右缘（158）右侧且留白明显，而 PDF 的 14.9% 恰落入返回钮横向跨度（4.0%–15.8%）之内。同轮探针列带双面达标（pdf_geo_band l=0.100 w=0.801、pdf_draw_geo_band l=0.101 w=0.797）——列盒无病、病在待办行内部布局；同轮新红 `pdf_geo_narrow_control`（l=0.196）附带诊断（§5）。

## 1. 通读账（三面待办度量全量与对表）

**编辑页（规格真值，偏移自内容列左缘）**：内容栈横向 padding 16（MomentEditorViewContent.swift）。待办行（MomentEditorBlockRow.swift rowMain）：HStack spacing 0、对齐 .center；行 leading/trailing padding 均 8；勾选 Button 帧 44×44，字形 SF Symbol（checkmark.circle.fill / circle）、字号 `min(f22, 30)`，f22 为 title2 派生基准 22（@ScaledMetric）；文字侧 `.padding(.leading, 10)` → **文字起点 = 行左 +62、文字宽 = 列宽 −70**（源码注释自证「文起点 = 行左 padding 8 + 点击域 44 + gap 10 = 62」）。行高 = max(44, 文字高)，勾选槽对整个文字块垂直居中（多行待办勾选居中于全块）。已办样式（MomentEditorText.swift applyDoneStyle）：**删除线 + 变灰**（色 = T.doneTextUI，浅 #626267 / 深 #B4B4B9），仅显示层不落盘。文字面 textContainerInset 左 0、lineFragmentPadding 0——墨迹起点即文盒左缘 + 字形承口。Web 编辑页同构（editor.css：flex、align-items:center、gap 10、padding 4px 8px、槽 44×44、圆 22）。

**格式化器面（MomentExportStyles.swift 旧形）**：`.note-todo{display:flex;gap:10px;align-items:flex-start;margin:0 0 .65em}`（无行内距）；`.todo-checkbox{width:20px;height:20px;margin-top:3px;border:1.5px solid …}`，已办 span 内「✓」、文字仅变灰（`--text-muted`）。→ 勾选 [0,20] 贴列左、文字 +30、顶对齐。与用户 PDF 实测逐值吻合（打印版面口径下勾选 10.0% ≈ 实测 9.9%、文字 13.9% ≈ 实测 14.9%，残差为字形承口与量测口径）。

**自绘面（MomentExportPdfDrawBlocks.swift drawTodo 旧形）**：文件头教义「几何口径 = 导出快照 CSS 逐项映射」——圆钮 20 见方 @ (colX, cursor+3)、文字 colX+30 / 宽 colW−30、✓ 字号 12、顶对齐；已办仅改 muted 色。与格式化器旧形逐值同构（抄 CSS 面）。

**三面逐量对表**（列左起算）：

| 量 | 编辑页 | 格式化器（旧） | 自绘（旧） |
|---|---|---|---|
| 行内左距 | 8 | 0 | 0 |
| 勾选槽 | 44×44 | 无槽 | 无槽 |
| 圆径 | min(title2 派生 22, 30) | 20 固定 | 20 固定 |
| 文字起点 | **62** | 30 | 30 |
| 文字宽 | 列宽 −70 | 列宽 −30 | 列宽 −30 |
| 垂直对齐 | 居中（行高 max(44, 文高)） | 顶对齐（圆 +3） | 顶对齐（圆 +3） |
| 已办文字 | 删除线 + 变灰 | 仅变灰 | 仅变灰 |
| 已办圆 | SF 字形（checkChecked 色） | accent disc + 白 ✓ | accent disc + 白 ✓ |

列内缩一行三面已由上一批收敛（打印 calc(16mm + 16px) / 自绘 margin 61.35），不在本线范围。

## 2. 定因

导出两面的 20 / 30 / +3 是**原生导出整链重写的自带近似值**：格式化器 CSS 头注自称与 Web EXPORT_SHELL_CSS 同构，但 Web 导出壳对 `.note-todo` 实际无任何布局规则（仅 `.todo-checkbox{accent-color}` 一条、行布局在 Web 导出面根本缺位，见 §8 留账）——原生导出的 20px 圆与 +30 文偏移自始未与编辑页规格（8/44/10/62）对过表；自绘阶段一再按其「快照 CSS 逐项映射」教义把同一组值抄入 drawTodo。已办删除线缺位同源：快照只搬了变灰一半，applyDoneStyle 的删除线从未入导出面。锁面错位同理：现行 geo 夹具以代码带量列盒，待办行内部无任何量测——用户所见面无检测路（本线 §4 补）。

## 3. 根治（两面收敛编辑页单点）

- **圆径单点**：ExportTheme.vars 新增 `--todo-d` = `min(Marks.dynFont(size: 22, style: .title2).pointSize, 30)`（与编辑页 min(f22, 30) 同式派生、随 App 字号档走）；自绘经 PdfDrawTheme 解析同值（`todoD` 字段，与 pillH/headerH 同模式），两面禁另抄。
- **格式化器 CSS**：`.note-todo` 改 `align-items:center` + `padding:0 8px`；`.todo-checkbox` 改 44×44 槽（position:relative、grid 居中、✓ 字号 = `calc(var(--todo-d)*.55)`），圆由 `::before` 以 var(--todo-d) 径槽内居中绘制（未办 = text-secondary 描边、已办 = accent 填充）；已办文字补 `text-decoration:line-through`。标记结构不变（html_todo 等既有检查不受影响）。
- **自绘 drawTodo 整段重写**：文字 x = colX+62、宽 colW−70；圆径 theme.todoD、圆心 = 槽 [colX+8, colX+52] 与行高 rowH = max(44, 文高）双向居中；文字以 (rowH − 文高)/2 下移后 flowText、cursorYReset 回行底（drawImageTextRow 既有模式）；已办串补 `.strikethroughStyle`（drawRunDecorations 既有逐 run 补画机制承接）；✓ 字号 = D×0.55（FontFactory.baseFont 精确字号、随圆径缩放）。空文待办行高保 44（旧形塌陷一并收敛）。
- **教义注释改判**：MomentExportStyles.css 头注与 drawTodo 头注均改判为「编辑页规格单点」并注本线血统；自绘文件头「CSS 逐项映射」教义对待办不再成立（CSS 面本身已改源编辑页规格、两面同源）。

**登记有意分叉（不收敛、附理由）**：
1. 已办圆色与构造：编辑面 = SF 字形 checkmark.circle.fill（checkChecked，浅 #0066CC）；导出两面 = accent disc（linkBlue，浅 #005BBB）+ 白 ✓。构造形态为双端导出快照的既定统一形态（Web 导出标记同形），色差一档令牌；本线不动，登记待 PDF 阶段二换核主题面对账时一并裁。
2. 变灰色令牌：导出 `--text-muted` 取 quoteTextUI、编辑面取 doneTextUI——两令牌逐值相同（浅 #626267 / 深 #B4B4B9），值同源、无视觉差，不动。
3. 自绘删除线逐 run 补画 vs 编辑面 TextKit 整行连线：多 run 行在 run 衔接处可有发丝级不连续，构造近似、登记。
4. 圆径墨迹口径：编辑面 SF 圆环字形墨迹近满字号格；导出圆按 D 直径直画——两面以「圆外径 = D」对齐，字形内环细节不逐像素复刻。

## 4. 探针补强（R51）

export_probe 新增 5 项（总项数 101 → 106），段落列带项全保留：

- **量测器 todoRowFrame**（ProbePdf 册，与 bandScan 共用同趟像素面）：代码带底行之下取首个合「勾选签名」的行组——首墨相对带左偏移 ∈ [0.010, 0.045]（行内距 8 + 圆槽内居中内缩）∧ 首墨簇宽 ≤ 0.055（圆径 ≤30 + 描边）∧ 簇后空缺 ≥ 0.010 后再起墨（文起点）；回（圆左缘， 文起点， 带左缘）页宽分数。bandScan 自 codeBandFrame 抽共用（原函数改薄封装、判带逻辑逐字不变、旧消费面口径不变）。
- **期望推导 todoGeoExpect**：以同趟实测带左缘为锚按比例推导——期望 = 带左 ×（基准内缩 + 行内偏移）/ 基准内缩（格式化器基准 = 打印 calc 的 CSS px 账 76.4724、自绘基准 = 61.35；行内偏移同出编辑页单点）。比例式使打印版面缩放自动抵消、不钉经验常数。容差 ±0.011。
- **pdf_todo_geo / pdf_draw_todo_geo**：几何夹具双面产物上量两点对账期望；旧形态下两点差期望 0.02–0.07 必红。
- **pdf_todo_geo_control / pdf_draw_todo_geo_control（负对照）**：新夹具 makeGeoNoTodoContext（代码带在位、带下段落、无待办）双面各制一册，量测须报无行——段落首墨贴带左、无签名，守虚报面。
- **html_todo_geo**：ProbeGeoMeasurer 同趟 JS 扩三读（槽/文 rect + `--todo-d` 落值），对账屏面规格（槽左 (16+8)/612、文 (16+62)/612、圆左 = 槽左 + (44−D)/2，D 取文档落值）——CSS 面直读路与打印面像素量测互证。
- 接线：格式化器面挂 runGeoPdf("single") 同趟 + 新增 "notodo" 制（runGeoStage 第四制）；自绘面挂 DrawGeoStageRunner band 趟 + 第三制；看门狗 fail-closed 三处同步覆盖新项；Diag 锚 `EXPORT pdf todogeo` / `EXPORT pdf draw todogeo` / `EXPORT html todogeo` 登记 DiagCoverage（记行一律字面量开首、DC181 口径）。
- 静态锁：PR234-24（待办几何守覆盖）、PR234-25（窄对照改判锁，§5）、PR234-26（待办规格收敛锁：双面同式 + --todo-d 单点 + 旧字面双面清零）入 [234] 组静态段随门禁同跑。

## 5. 附带诊断：pdf_geo_narrow_control（l=0.196）

**结论：期望口径问题，非产品几何缺陷、非量测盲。** 证据链：① 屏面同注入实测 l=0.245 = 150/612（html_geo_narrow_control ✓）——注入与层叠在屏面无病；② 打印面三读联立自洽于单一参数「打印布局视口 ≈ 765 CSS px、纸面 612pt、缩放 0.8」：常态带左 = 76.4724/765 = 0.100 ✓（实测 0.100）、列宽比 = (765 − 152.94)/765 = 0.800 ✓（实测 0.801）、窄对照 = 150/765 = 0.196 ✓（实测 0.196）。原判据 ≥ 0.20 按「150px 在 612pt 纸面 1:1 落点 = 0.245」的假设推导，未计 WebKit 打印布局的版面缩放。量测面实际看见了内缩漂移（0.100 → 0.196，远出规格带 [0.082, 0.118]），对照的检出意图本已达成、仅定量期望错位 0.004。
**处置（R51 改判）**：判据改双侧定量带 [0.170, 0.225]（按 765 视口推导期望 0.196、上下留版面参数漂移量），意图不变且由单侧下限改双侧带更严；血统注记入判读头注与 PR234-25 锁。注：§4 的待办期望采用锚比例式正是为免此类经验常数再漂移。

## 6. 数据四维交代

- 实时性：不涉数据读写；导出字号/圆径在导出当刻经 ExportTheme.vars 现场派生（FontHub 当前档），无缓存陈旧面。
- 准确性：呈现值全部自编辑页单点派生（行内偏移为源码常数对齐、圆径经 vars 单点双面同源）；探针期望以同趟实测带左缘为锚读当前真值，不以钉死分数冒充。
- 完整性：对表 8 量逐项收敛或登记分叉（§3），无只改实报一项；旧字面（CSS 20 见方、自绘 +30）双面清零并由 PR234-26 锁；探针新项含双面负对照守完整性（不虚报）。
- 可靠性：量测失败落 no-row / no-pdf 红不冒充已量；看门狗 fail-closed 覆盖全部新项；bandScan 抽共用保持 codeBandFrame 旧口径逐字不变（行为等价）。

## 7. 装机判读法（确认清单，归 0.9.117 合流批）

**用户判读锚（主线量测、编辑页屏宽归一）**：勾选圆左缘 ≈ **8.6%**、待办文字起点 ≈ **22.0%**；返回钮横向跨度 4.0%–15.8%——旧 PDF 文字起点 14.9% 落在该跨度内即病征签名。修复后判读（导出同一篇重导 PDF、页宽归一）：

- 格式化器面：文字起点 ≈ **0.181**、圆左缘 ≈ **0.120–0.125**（随字号档 D 微移）；
- 自绘面：文字起点 ≈ **0.202**、圆左缘 ≈ **0.126–0.132**；
- 两面文字起点均须明确离开左缘 15% 内的边距带、与编辑页 22.0% 的差为纸面几何差（导出列内缩 10.0% vs 编辑页屏面 4.1% 的起始差），待办行内部构造（圆→文 62 单位、槽 44、间隙 10）已逐值同构。

**export_probe 期望（D = 当前档圆径，夹具默认档 D=22 时的参考值）**：

| 项 | 期望 detail | 判据 |
|---|---|---|
| pdf_todo_geo | c≈0.125 t≈0.181 | 两点与期望差 ≤0.011（期望随同趟带左锚比例推导） |
| pdf_draw_todo_geo | c≈0.132 t≈0.203 | 同上 |
| html_todo_geo | slot≈0.039 c≈0.057 t≈0.127 | 三读落带 |
| pdf_todo_geo_control / pdf_draw_todo_geo_control | row=none | 无行 |
| pdf_geo_narrow_control | l≈0.196 | 落 [0.170, 0.225]（改判后口径、非旧 ≥0.20） |

**目检点**：① 《装修踩坑清单》重导 PDF：首个待办圆与文的相对位置对编辑页同篇截图比对（圆→文间隔明显宽于旧导出）；② 该篇两行待办项：勾选圆应居中于两行文字块（垂直居中判读）；③ 已办项文字带删除线（双面各一验）；④ 旧账四红（pdf_text_body / pdf_text_controls / pdf_visual_body / pdf_long_tail）归阶段二换核、本批不判。

## 8. 登记册打勾（REGISTRY_CHECKLIST）与留账

- iOS #1 verify 新组：新锁入既有 [234] 组（PR234-24/25/26），静态段同跑 ✓；#2 I5：无新界面文案字面量（新串仅 ASCII 检查名/Diag）✓；#3 MD64 / #4 AX218：无新图面/钮/手势，不适用；#5 DiagCoverage：export 模块 anchors +3 登记 ✓（文件认领不变、新代码全在已认领文件）；#6 五语：无新 UI 键 ✓；#7 构建接线：无新 Swift 文件、构建遍计数不变（187）✓；#8 种子 / #9 手势页：不适用；#10 桥面：无新工具/场景，export_probe 检查项 101 → 106（工具清单 46 件不变）✓。
- Web 侧四册：本线不动 Web，不适用。**留账观察（交主线）**：Web 导出壳对 `.note-todo` 无布局规则（export.rs 仅 accent-color 一条），Web 导出的待办行呈现与编辑页的分叉比原生旧形更甚——是否立 Web 线收敛由主线裁，本线未动。
- 体量锁 [216]：改动文件行数——ProbeBg 998 / ProbePdf 997 / Probe 本体 986 / Fixture 557 / Styles 303 / Draw 862 / DrawBlocks 605 / DiagCoverage 798，全 ≤1000 ✓（新量测面按作用分册落既有文件：扫描入 Bg、判读入 Pdf、夹具入 Fixture，未新建文件以免构建遍普查面全面改判）。

## 9. 验证账

- 静态段 `verify_ios_static.sh`：**STATIC ALL PASS**（含 PR234-24/25/26、DC181-2 锚双向对账、PV243 跨文件作用域、SZ216 体量锁）。
- 真类型检：改动 8 文件（MomentExportStyles / MomentExportPdfDraw / MomentExportPdfDrawBlocks / MomentBridgeExportProbeFixture / MomentBridgeExportProbeBg / MomentBridgeExportProbePdf / MomentBridgeExportProbe / MomentDiagCoverage）以 build-app2.sh 第一遍原参数逐个 primary 真编译，**零 error**（本机工具链与构建同构；组版全量构建/smoke 归主线合流批在 tree 跑）。
- swiftc -parse：8 文件全过（先行于真编译）。
- 未检面（明示）：探针 5 新项的真机量测行为（签名命中率、打印版面在真机渲染的像素形态）只能装机判读，§7 已给期望值与判读法；多行待办垂直居中未被夹具覆盖（夹具待办为单行），构造与编辑页同式、装机以 §7 目检点②代之。
