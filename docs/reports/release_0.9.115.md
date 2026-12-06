# 0.9.115 发布报告（build 142，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

## 一、本版内容

基线 `release/0.9.114` 尖 `52544662`。**四线合流批**：114 装机桥验与用户实报的四项缺陷逐项根治——自绘 PDF 字节无效、PDF 导出左右白边、编辑页正文点击无反应、背景底表移除图片后按钮不刷新。版本笔 0.9.115 / build 142 与本报告同笔落（D4 提交顺序不变量）。全量门禁按合流硬门在本机先行，tree 冒烟归主线直执（组版账 §二回填）。

| 件 | 内容 |
|---|---|
| 自绘 PDF 字节成形序根治（`b51c6995`，[237] SD237-7） | 定因（代码层 proven）：`PdfDrawFlow.renderAll` 以 `defer` 收尾 PDF 上下文、返回值先于 defer 物化，取到的是 End 之前未成形字节（内容流 32,105 B 在位、页树未落盘、CGPDF 恒 0 页），与 114 装机 Diag `invalid-output bytes=32105 pages=0/5` 逐字吻合；生产 PdfMaker 显式 End 后取数的对照形态在仓。根治单点：删 defer、显式 End 后取数；前线「后台队列」定因证伪并在代码注释与锁头更正（主线程决策与产物守门保留）。新锁 SD237-7 锁成形序 + defer-End 形态零命中负对照（114 基线实测红） |
| PDF 左右白边根治（`cf9c5d82`，[234] PR234-18） | 定因（代码 proven）：`@page{margin:16mm}` 是宽度链唯一边距输入——原生侧纸面全出血零边距，WebCore 分页布局按此把页面内容盒每边内缩 ≈45.35pt，背景唯一绘画者与正文同居此盒、边距环无绘画者；旁证：114 长篇夹具右缘分数 0.93 ≈ (612−45.35)/612。根治：margin 改 0（内容内缩仍由 shell padding 单点承担），单篇/合并同点生效。探针补纸面框四边采样（pdf_bgimg_paper_frame / pdf_bgs_*_paper）+ 人工窄化负对照 pdf_paper_narrow_control，补齐 DocFrame 文档框量测的纸面级盲区 |
| 编辑页正文点击无反应根治（`b4d3e927`，[239] TF239） | 定因（proven，桥复现 + 代码对读）：SEL238 选区门谓词自指涉死锁——门只认 editingBlockId、该值只能由 didBeginEditing 置位、编辑会话又只能在门开时启动，每条落焦投递到达时门恒关；桥侧复现 claim ok=1 后 10 秒 editingBlockId 恒 None、EDIT sel gate 全天零翻转。属「置焦时目标未就绪」反模式第三例（0.9.53/0.9.56 同族，载体由层级缺席变为交互门关停）；[24]/F30 未拦住的作用域边界（SwiftUI 字段面 vs UIKit 门面）已入线报告。根治：谓词单点 selGateWanted（编辑中 ∨ 聚焦意图 ∨ 初始认领）+ 点按旁观识别器写入图与意图后经认领单点投递 + 跨块导航 navFocus 同路收口；SEL238-1 改判（原锁把病灶谓词锁成正确性证据，同 F30-1 前科）；类级锁 TF239-1..7 带双负对照实测；Diag 补 EDIT tap focus / EDIT focus begin / claim gate= 字段。全仓 12 落焦入口普查入线报告。连带：EditorTextView 拆独立文件（[216] 体量锁），构建遍数基线 184→185 |
| 背景底表移除图片后按钮不刷新根治（`7dc34cc3`，[239] BGS239） | 定因：写入与模型 proven 无病（setBgImage(nil) 单点、@Published 无副本；Diag 实证 remove → +7ms BGAPPLY 收敛，编辑页走命令式同步链不经 SwiftUI 重建）；断点在底表派生的订阅归属——三派生唯一读点独居 GeometryReader 内容闭包子面、派生自身零订阅（微观机制 inferred、与 [169] 同型定界，修法不依赖其成立）。根治：底表抽独立视图 BgSheetView 自持 @ObservedObject editor/ui（与 EditorHeaderView 同形），五派生整表同迁、无手动刷新类补丁；同型排查清零。Diag 新增 EDIT bgsheet derive 决策行补齐零记行缺口；锁 BGS239-1/2/3 带负对照 |

## 二、组版与冒烟账

- **合流硬门终戳**：`MERGE GATE PASS head=fae28578`（版本笔）；其后 MS218-8 改判笔 `7b7515e3` 复跑 `MERGE GATE PASS head=7b7515e3`。
- tree 同步 / 冒烟 / 出包（主线直执，2026-12-04）：bundle 两段（a2c39449→fae28578、fae28578→7b7515e3；tree 克隆 Moment-108 缺 114 回填笔 52544662，第一段基点据实改用 a2c39449）同步后 `smoke_ios.sh` 四阶 **SMOKE ALL GREEN**；ipa `Moment-0.9.115.ipa` 14,832,233 B、md5 4c5c3bcc934f1830e422abeebeb50cc1（tree 与本机拉回逐值一致）。
- 冒烟首轮一红并当场收口：**MS218-8 总遍数断言过期**（期望 186、合并树实测 187）——tap 线 EditorTextView 拆分入册净增一遍，其逐文件计数断言（184→185）已改判、总遍数漏改；主线逐文件对账确认 185 文件各一 primary、零重复（多出为 LiveOps 属性双目标 +1 与尾段 +1，均既有形态），据实改判 187 并注血统（R51 立规当日实证）。另注：[218] 组不在静态段抽取面内，合流门拦不住此组、只有冒烟全量能红——「纯静态构建接线断言组纳入静态段」已记治理队列。

## 三、装机后待验清单

第一判据（用户真机）：
- 正文点击：任意备忘点正文任意段落，光标即现、键盘即弹（Diag 五段连贯：tap focus → sel gate on → claim gate=1 → focus begin → kb visible=1）；未编辑段落长按仍为拾起、编辑中长按拖选可跨行（SEL238 分工不回退）。
- 背景底表：有背景图时打开底表点「移除图片」，按钮当场变回「选择图片」布局、存储色点亮对勾（Diag 序：remove → bgsheet derive branch=add → BGAPPLY）。
- PDF：重导《使用指南》PDF，左右贴边无白带、正文列宽与编辑页一致；长篇复导不回退。

桥验判读：
- export_probe：`pdf_draw_*` 六项全绿 + Diag `EXPORT pdf draw pages=5 … bytes=<大于 32105>` 成功行（自绘阶段一过关判据）；`pdf_bgimg_paper_frame` + `pdf_bgs_*_paper` 全 ✓（分数 l≈0.000 r≈1.000）、`pdf_paper_narrow_control` ✓ 且量出人工窄边；114 既有背景读数（bgs bottom / cover / merged / long）不回退。
- 格式化器路径旧账（pdf_text_body / pdf_text_controls / pdf_visual_body / pdf_long_tail）仍归自绘接管面：自绘阶段一过关后，阶段二（公式/URL 图/链接/双栏/合并五未决项）待用户裁后开工，届时整链换核消账。
