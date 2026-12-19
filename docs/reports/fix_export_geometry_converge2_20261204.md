# 导出几何收敛扩展（fix_export_geometry_converge2_20261204）

> 状态：证据层记录——本线普查、定因与收敛的落码账，形成于落码时点；装机判读以 §7 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_export_fidelity_full_20261205.md 取代
> 原生分支：`fix/pdf-content-inset-20261204`（续上一线 bd0437c1）；Web 分支：`fix/web-export-print-inset-20261204`（基点 = Web 批六线尖 b2b15853，部署归 Web 合流批）。
> 触发：上一线（fix_pdf_content_inset）登记两笔收敛欠账——① 自绘引擎 margin=45 为平行提供者（与收敛规格差 16.35，阶段二换核即漂）；② Web 打印面总内缩 45.35 与原生收敛规格异值。用户 2026-12-04 20:11 裁「一起根治、留着干嘛」，否决两笔留置，本线同批收敛。同批追加：主线 20:17 装机探针实测 `pdf_paper_narrow_control` 红（115 在装包），本线按量法定罪纪律同批处置（§3）。

## 1. 通读账（三提供者与全部消费面）

**收敛规格（上一线定，本线不动）**：内容横向总内缩 = 61.35 = 16mm 纸面边距量（45.35）+ 16 壳内距；原生打印面提供者 = MomentExportStyles.swift 的 shell padding 单点 `calc(16mm + 16px)`，@page margin:0，背景全出血。

**提供者二 · 自绘引擎 margin**（MomentExportPdfDraw.swift:155）：`PdfDrawEngine.margin = 45` 单常量、四边同值。其全部消费面（grep 普查）：contentW = 612 − 2·margin、contentBottom = 792 − margin、PdfDrawFlow 的 cursorY 初值 / contentX / contentTop / contentTopY / colX / colW、keepTogether 与 Blocks 册的跨页阈值（contentBottom − margin）——全部经此单点派生，无第二写点。页眉不经 margin（钮距纸缘 16 自持、头像居中，与打印面页眉 16 同值异形，不在本批范围）。设计出处（plan_pdf_selfdraw §三）：四边 45pt ≈ @page 16mm——当初只取了 16mm 边距量一个分量，壳内距分量从未入账，故与收敛规格差 16.35。

**提供者三 · Web 打印面**（rust/apps/web/src/editor/export.rs，EXPORT_SHELL_CSS）：屏面 shell padding `24px 16px 40px`、窄屏面 `18px 14px 32px`；打印面 = `@page{margin:16mm}` + `@media print` shell `padding:0`——横向总内缩 = 45.35（只有边距量、壳内距被打印规则清零）。消费面：单篇与合并（EXPORT_SECTION_CSS 的 section 在 shell 内）共用同一 shell 规则，无第二提供者。Web 无 PDF 出口，此面管浏览器真实纸张打印。

**纸面框负对照构造链**（§3 用）：runPaperNarrowStage（MomentBridgeExportProbe.swift）= makeBgShortContext("light") 文档注入 `.moment-export-page{width:80%;margin-left:auto;margin-right:auto}` 后经 PdfMaker 制册；判读 pdfPaperNarrowControlChecks（ProbeBg 册）以 paperFrame 量期望色四边。绘画域模型（fix_pdf_bgcanvas 定案、ExportHtml 组装注释在案）：背景唯一绘画者 = .moment-export-page 本体（background: var(--page-bg)）；body 另带内联 `background-color: pageBgCSS`（与期望色同值）。

## 2. 收敛落码

### 2.1 自绘 margin：45 → 45.35 + 16（规格绑定）

落码一行（+ 注释改判）：`static let margin: CGFloat = 45.35 + 16`——表达式两分量与 CSS 单点 calc(16mm + 16px) 逐一对应，规格改判时两处同批改判（PR234-21 绑定锁，§4）。

**换算账**（单位/语境）：自绘语境 = CG pt、纸面同为 612×792。16mm 边距量在 612 纸宽口径下 = 45.35（上一线装机量测proven：114 总内缩分数 0.100 × 612 = 61.35 = 45.35 + 16；与 16 × 72/25.4 = 45.354 的理论值同账取 45.35）；壳内距分量 16px 在打印面量测口径 = 16 单位，自绘同取 16pt。合计 61.35pt。派生量随动：内容列宽 522 → **489.3**（与打印面收敛列宽逐值一致——原生两 PDF 出口内容列自此同宽）；内容高 702 → 669.3（均匀边距单量的派生结果，自绘设计「四边同值」形态保留，非独立改判）。自绘产物本批只改边距一量：纸面、页眉、块绘制、分页机制全不动。

### 2.2 Web 打印面：shell 横向 padding 0 → 0 16px（总量对齐）

落码一处（export.rs @media print shell 规则）+ const 文档注释记账。提供者形态与原生有别、总量同值：Web 语境是真实纸张（纸边由打印机边距承担、@page 边距量是其既有且正确的纸面边距提供者），故不照搬原生「@page 归零 + padding 全量」形态——保留 @page 16mm，只把打印 shell 被清零的壳内距分量以横向 padding 16px 恢复：总内缩 45.35 + 16 = **61.35**，与收敛规格同值。纵向不叠加（仍 @page 单供 16mm，与改前逐值一致，防打印分页纵向漂移）；屏面与窄屏面 padding 逐字未动（§73 锁含不误伤判据）。

### 2.3 三提供者收敛前后对账

| 提供者 | 收敛前 | 收敛后 | 横向总内缩 |
|---|---|---|---|
| 原生打印面（CSS shell） | calc(16mm + 16px)（上一线已收敛） | 不动 | 61.35 |
| 原生自绘引擎 margin | 45（仅边距量分量） | 45.35 + 16（规格绑定表达式） | 61.35 |
| Web 打印面 | @page 16mm + shell 横 padding 0 | @page 16mm + shell 横 padding 16px | 61.35 |

「换核即漂」面退役：阶段二换核时自绘 margin 已在规格值上，且 PR234-21 把两处绑成对——规格改判任一侧未随即红。

## 3. 纸面框负对照失效：定因与处置（同族追加项）

**症状**：0.9.115 装机 export_probe 实测 `pdf_paper_narrow_control` 红——detail l=0.003 r=0.997（满幅），期望窄化约 l=0.100 r=0.900。负对照自始未能建立窄化，纸面框守族量测有效性存疑（主线 20:17 派单）。

**量法定罪（先分清夹具/采样器）**：
- **采样器免罪（构造级 proven + 旁证）**：paperFrame 是直截的边缘扫描（自 x=2 起逐列、列内 ≥50% 期望色命中即定边），无可「失明」的中间层；同族 codeBandFrame 量测器已被 pdf_geo_narrow_control 的注入对照在装机面证明可量出内缩偏移（同为像素扫描量法）。且本次读数本身形态自洽：l=0.003 即扫描起点列已命中——说明产物上期望色确实抵达纸缘，是「没有窄化可量」，非「量不出窄化」。
- **夹具构造缺陷（代码 proven）**：窄化注入只动 .moment-export-page 一个绘画者；但文档里还有第二个与期望色同值的满宽绘画面——body 内联 `background-color: pageBgCSS`，其盒在打印面满纸宽（html/body 高度链同理满高）。包装层窄到 80% 后，两侧带由 body 照画期望色，纸面框读满幅是必然结果。原夹具自 115 出厂起即不成立（其判据阈值左 ≥0.05/右 ≤0.95 也从未被一次通过运行验证过——装机判读清单当时只列其为待验项）。

**处置（夹具与判据同批修）**：
- 注入改双管：`body{background-color:#ffffff !important}`（作者 !important 压过内联色，body 退出绘画）+ `.moment-export-page{width:80%;margin-left:auto;margin-right:auto}`（包装层窄化居中）——两侧各约 10% 纸面带自此无任何绘画者（纸白，与期望色通道差 >0.10 不命中）。
- 判据改定量带：左 ∈ [0.07, 0.13]、右 ∈ [0.87, 0.93]（构造期望 0.100/0.900 ± 0.03），不再用「量出一点内缩就算过」的宽阈；改判血统注记入函数注释（R51）。
- 构造形态入静态锁 PR234-23：压白注入与窄化规则成对在位 + 定量带判据——任一构造件缺失即退回自始不成立形态，静态先红、不再等装机。
- 有效性恢复的终判在装机面：116 桥验本项须读 l≈0.100 r≈0.900（§7）；若修正后仍满幅，怀疑面才轮到采样/渲染侧，届时以 Diag `EXPORT pdf paperframe narrow` 分数续查——本线离线证据（无头 WebKit 不可用）到此为界，不冒充已实测。

## 4. 断言账（R51 同行，全部带负对照实测）

- **PR234-21 自绘边距规格绑定**（verify_ios [234d]）：margin 表达式 `45.35 + 16` 在位 + 旧字面 `= 45` 清零 + CSS calc 单点成对在位。负对照：临时副本回退字面 45 → 判据双失配转红（实测）。
- **PR234-22 自绘内容几何守覆盖**：自绘几何判读/负对照/夹具/stage 编排/Diag 锚五面在位（见 §5）。负对照：抹除任一项名即红（实测其一）。
- **PR234-23 纸面框负对照夹具形态**：压白 + 窄化成对 + 定量带（§3）。负对照：抹除压白注入即红（实测）。
- **§73 Web 导出打印面内缩跨端收敛锁**（verify_rustweb）：@page 16mm 在位 + 打印段内 shell 横 padding 16px + 旧 padding:0 清零 + 屏面/窄屏面逐字不动。负对照：回退打印 padding → 两红（实测）；全量 verify_rustweb 本地跑：§73 在全量内通过、红集仅 dist 缺失基线类（无 dist 构建）、零新增红。

## 5. 自绘出口双面几何守（探针 +2 项，总 93 → 95）

纸面框（背景面）之外，内容列几何面扩展到自绘出口（与打印面同器同带）：
- `pdf_draw_geo_band`：几何夹具（makeGeoContext，与打印面同面）经 PdfDrawMaker 直绘，codeBandFrame 量代码带——左缘 ∈ [0.082, 0.118]、宽比 ∈ [0.76, 0.84]（收敛规格 0.100/0.800 同带）。旧 margin=45 下左缘 ≈0.074、宽比 ≈0.853 必红——边距脱钩自此在自绘面有检测路。记行 `EXPORT pdf draw geoband`（DiagCoverage 锚已登记）。
- `pdf_draw_geo_noband_control`：无代码块同形夹具（makeDrawGeoControlContext）直绘产物上量测器须报无带——守量测虚报面；仪器对窄带偏移的灵敏度由打印面 pdf_geo_narrow_control 同器证明（codeBandFrame 共用单点），分工注记入函数注释。
- 编排：DrawGeoStageRunner（ProbePdf 册、与判读同居，实例自持 Maker + once 守卫，看门狗 nil 兜底 fail-closed）。主册 MomentBridgeExportProbe.swift 因此回落 956 行（迁编排后），SZ216 全件合规。

## 6. 数据四维交代

- **实时性**：导出为时点快照；三提供者均为编译期字面（CSS/常量/导出 CSS），新构建起每次导出即按收敛值生效，无缓存面。
- **准确性**：自绘值以两分量表达式钉住与规格的同账关系（非裸数字巧合）；Web 总量以 @page + padding 两分量和对齐；探针以渲染像素报实际抵达分数。
- **完整性**：原生打印面几何零改动（上一线读数不回退）；自绘只改边距一量（纸面/页眉/块绘制不动）；Web 屏面与窄屏面逐字未动、纵向打印几何未动；MD 无几何面不受影响。
- **可靠性**：三处新锁各带负对照实测；负对照夹具构造形态入锁防再退化；自绘几何两项 fail-closed（no-band/no-pdf 落红）；geoband 记行使装机断点可直读。

## 7. 验证账与装机判读法

- verify_ios_static：**STATIC ALL PASS**（PR234-21/22/23 ✓、PR234-4/19/20 不回退 ✓、SZ216 ✓）。
- swiftc -parse：改动六文件（Draw / Probe / ProbeBg / ProbePdf / Fixture / DiagCoverage）全过；verify 分片 bash -n 过。
- 真类型检（tree 全量构建）：本线 + 上一线全部改动文件（7 个 Swift，3124df38..HEAD 差分集）以 md5 对账换入 tree 克隆跑 build-app2.sh——首轮抓到实错 1 处（DrawGeoStageRunner.run 的 ck 被逃逸闭包捕获、缺 @escaping，swiftc -parse 不可见、全量构建才现形），修复后重跑：**objects ok → 链接完成、error 计数 0**。打包尾段（check-macho/签名/zip）与类型检无关且纯 Python 校验耗时长，判读达成后终止并还原 tree 克隆（git 状态无已跟踪改动）——本线类型检口径 = 整模块真编译 + 链接零错，ipa 产出归 116 组版冒烟。
- 合流门：**MERGE GATE PASS head=3c9e3aea**（@escaping 修复笔随后、只动函数签名一词、静态段复跑 ALL PASS）。
- Web：§73 单独跑正/负对照实测 + 全量 verify_rustweb 本地红集对账（§4）；Web 构建与部署归批六合流（tree 构建），本线只交源码 + 验证账。
- **装机判读（116 发布 E2E 增量包）**：桥跑 export_probe（总项 95）：新增 `pdf_draw_geo_band` ✓ l≈0.100 w≈0.800、`pdf_draw_geo_noband_control` ✓ band=none；`pdf_paper_narrow_control` 恢复 ✓ l≈0.100 r≈0.900（Diag `EXPORT pdf paperframe narrow` 同值）；不回退对账：纸面框族 l≈0.000 r≈1.000、pdf_geo_band/html_geo_* 分数与收敛带一致、pdf_draw_* 六项全绿（自绘小样分页随列窄化页数只增不减、pages ≥3 判据恒立）。

## 8. 边界

- 自绘阶段二换核时 margin 已在规格值；阶段二线若动 PdfDrawEngine，PR234-21 的成对绑定继续守规格一致，不再单列前置条件。
- Web 分支基点为批六线尖（b2b15853），与原生分支独立成笔；两分支的合流各归其批（原生归 116、Web 归批六），报告本文件为两面共同账。
