# PDF 导出块卡片圆角修复（2026-12-19）

状态：证据（线 AK 合入证据，2026-12-19）
> 结论状态：现行

口径：用户 2026-12-19 12:06 真机实报 PDF 导出块卡片圆角不准确（照片红圈标图片卡右上角、半径偏小近直角，用户明说不止单个卡片）。样本构成与照片同型：标题胶囊 + callout + 行内原子（引用/提示/代码）+ 大图卡，另含引用块、附件卡、链接卡、MD 表格、代码块、独立图片全块型。证据层级：代码通读定因、Chromium/WebKit 引擎渲染量测（计算样式 + 像素扫描）、Chromium 打印 PDF 像素量测、CI 模拟器整档；真机终判待用户（下版包）。

## 1. 定因

iOS PDF 主路为离屏 WKWebView 以 612 宽加载导出 HTML、经打印格式化器生成（MomentExportPdf.swift PdfMaker）；打印布局视口约 765 CSS px。导出几何按编辑页宽 393 比例复刻（2026-12-05 裁定）：横向布局量以 %/cqw 发出、任意渲染宽同构，但圆角变量族（--radius-10/--radius-md-face/--radius-22/--radius-32/--radius-33）仍为绝对 px 字面——与 --media-gap/--todo-d 当年同类漏网（两量已因「px 字面在宽渲染面相对缩水」改判 cqw）。765 布局面处半径应为 22×765/393=42.8 却恒 22，相对缩水至约 51%；PDF 在手机预览按页宽缩放显示后，卡片圆角显示半径约为编辑页的 51%（图片卡 22→约 11.3pt 等效），呈偏尖近直角。PDF 自绘回落链同病：PdfDrawTheme 半径裸值（22/18/33）在 612 纸面相对缩水至约 64%，radiusCardL 经 parsePt 认 px。

量测（Chromium 计算样式，卡宽 361@393 / 702.7@765）：

| 块型 | 编辑页占比（393） | 修复前（765） | 修复后（765） |
|---|---:|---:|---:|
| 图文卡（--radius-22） | 6.09% | 3.13% | 6.09% |
| callout/引用/代码（--radius-md-face） | 4.99% | 2.56% | 4.99% |
| 附件卡/链接卡（--radius-32） | 8.86% | 4.55% | 8.86% |
| 独立图片（--radius-22） | 6.09% | 3.13% | 6.09% |
| MD 表格（px 族） | 11.11% | 11.11% | 11.11% |
| 行内原子 chip（字体族） | 13.75% | 13.75% | 13.75% |

打印路径像素量测（Chromium A4 打印、150dpi 渲染、图片卡右上像素扫描）：修复前半径占比 2.29%，修复后 5.1%（屏面量测 6.09%，打印差为边框内缘量测口径）。

## 2. 修复

- 块/卡面半径变量改 cqw 发出（值/393×100，393 宽处与编辑页令牌逐值相等）：--radius-10、--radius-md-face、--radius-22、--radius-32、--radius-33（MomentExportStyles.swift ExportTheme.vars）。
- 表格面几何为 px 族（格垫/最小宽 px、宽 fit-content 不随列宽缩放），其半径单列 --radius-md-table 保持 px，.md-table-wrap 与四角格规则改认新变量；值仍出 T.mdFaceRadius 单点、393 处同值。
- 行内半径（--radius-md-inline/--radius-md-inline-face/--radius-md-highlight）随字体族保持 px：行内面宽高皆字体派生，px 与编辑页同账（量测占比两宽一致）。
- 自绘回落同修：PdfDrawTheme 半径 ×k（页宽/393），胶囊半径钳至胶囊半高（高为字体派生量）；radiusCardL 改 parseVW 认 cqw（px 旧形兼容回落、兜底 Radius.cardL×scaleK）。自绘表格格垫本已 ×k、半径随主题缩放同账。
- 微半径（行内高亮底 3、骨架线 6）为字体邻接量、保持裸值（Radius 微装饰口径）。

取舍登记：字体高行（附件行/callout 单行）在 765 面 cqw 半径触发 CSS 半高钳位、端部呈全圆；手机预览显示半径与编辑页逐值相等（钳位后显示半径仍为三者中最近编辑页者：附件行显示 23.8 vs 编辑页 32，px 形为 16.4）。宽占比为导出比例制既定不变量（--media-gap/--todo-d 先例同口径），高占比差异源于字体绝对族既定混合制、不在本线改判。

## 3. 双端核

Web 导出文档几何为 px 族全账（core EXPORT_FALLBACK_CSS 格垫/内距/半径皆 px、编辑页 CSS 半径同为 px 常量跨宽不变），打印面与编辑页同账、无相对缩水机制；Web 侧无同病、不改。iOS 导出 HTML 与 PDF 共用同一文档，HTML 宽屏打开同享修复。

## 4. 断言与验证

- 静态锁 PDFCORNERS-1..5（verify_ios.d/13-g268.sh）：cqw 单源五变量、表格 px 族五消费点、行内 px 保留、自绘缩放与 parseVW、旧 px 形零残留；负对照：修复前代码五项全红（实测）。
- 量测证据：同景角部放大图（修复前/后，765 面）与打印 PDF 角部图在 ~/workspace/your_files/pdf-corners-20261219/（pair-itc/callout/attach/table、print-corner-before/after）；角部边框连续、无裁切伪影，表格角格底色不越界。
- 整档：iOS CI 消费方景与 Web CI 随合入轮次（见合入账）。

真机终判点（下版包）：同篇笔记导出 PDF，图片卡/callout/附件卡圆角与编辑页同篇并排目视一致；日志 route=print。
