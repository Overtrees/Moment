# PDF 导出自定义背景图未覆盖全页：定因与根治（fix_pdf_bg_fullpage_20261204）

> 状态：证据层记录——本线定因与修复的落码账，形成于落码时点；装机判读以 §5 确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_pdf_bgcolor_fullpage_20261204.md 取代
> 分支：`fix/pdf-bg-fullpage-20261204`（基点 release/0.9.113 尖 9dcf2fc1），归 0.9.114 队列。
> 触发：用户 2026-12-04 14:58 在 0.9.113 真机实报——《随手记｜小暑前》导出 PDF 成功生成，但自定义背景图（天空海鸥图）只覆盖页面上半段、约第三段处戛然而止，下半页回到平色底，且背景层右侧有一条平色窄边、未满幅。此即定因线（fix_pdf_longdoc_settle）登记的未竟面「背景图文档打印图层形态 unknown、守卫保现状」在真实文档上现形。

## 1. 定因（证据分级）

**主因（proven）**：单篇导出文档的背景层 `.export-bg` 在 `MomentExportStyles.swift` 的基础样式中声明为 `position:fixed;inset:0`。CSS 规范下 fixed 定位的包含块是视口/打印页框，不是文档内容盒；PdfMaker 的生成面是离屏 WKWebView（帧 612×792）+ viewPrintFormatter 打印面，fixed 层据此只按帧高/页框几何成形——高度止于约一帧高、与内容总高无关。截图形态逐项吻合：背景底缘是一条水平硬边（层 `overflow:hidden` 的裁切缘）、正落在内容约 53% 处（与 792/该篇内容总高之比同量级），被裁的海鸥身躯断口即图在层内 cover 绘制、层本身先到界的形态。代码面同证：文档内没有任何 in-flow 元素按内容盒给背景层定高，fixed 是唯一几何来源。

**右缘窄边（inferred，非承重）**：fixed 层宽度同受页框几何收窄（同一样式表内 `@page{margin:16mm}` 的页框边距面与之同向），截图窄边宽约一页边距量级。此子机制未单独 proven，但不承重——修复按构造整类删除 fixed 定位（见 §2），窄边与高度截断同源同灭，装机由探针右缘采样终判（§5 清单第 1 项）。

**合并路径免疫（proven）**：多选合并文档自整链重写起即为 section `position:relative` + `.export-bg{position:absolute;inset:0}` 的构造（背景贴本篇内容盒），从未有此病——单篇路径当初保留 fixed（浏览器打开 HTML 时视口固定背景的形态）而未与合并路径统一构造，是本次分叉的根。

**Web 同面（proven 无面）**：Web 端无备忘背景图呈现面（编辑页与 export.rs 快照均零消费 bgImage，背景只有底色一面），不存在同病表面，无需同修。

## 2. 修复（构造统一，不在消费方打补丁）

落点全在导出文档的构造单点（样式基础规则 + 文档组装），PdfMaker 生成面零改动（只加记行读数）：

1. **背景层构造双面统一**（`MomentExportStyles.swift`）：`.export-bg` 基础规则改 `position:absolute;inset:0;z-index:0`（包含块 = 内容盒，全幅全高由构造保证）；新增 `.moment-export-page{position:relative}` 为单篇定位上下文；`.moment-export-shell` 补 `position:relative;z-index:1` 叠序单点。合并 sectionCSS 中与基础规则同值的两条重声明（`.export-bg` absolute 段、shell 叠序段）删净，归基础单点（`MomentExportHtml.swift`）。
2. **单篇组装补包装层**（`MomentExportHtml.swift`）：`document` 的 body 内新增 `<div class="moment-export-page">` 包裹背景层与 shell——与合并 section 同为「定位上下文 + 绝对背景层 + 叠序 shell」的同一构造。
3. **打印底色守卫随结构改判**（`MomentExportStyles.swift`）：PR234-9 的 `@media print` 壳规则选择器 `body:not(:has(> .export-bg))` 改 `body:not(:has(.export-bg))`（背景层已非 body 直子；合并文档本就不定义 `--page-bg`，放宽后该规则对合并面仍为无效变量空转、行为不变）。锁 PR234-9 同步改判（判据意图不变：无背景图时壳以页底色作 in-flow 绘画者）。
4. **填充语义**：图面维持 `object-fit:cover`（导出链自整链重写起的既定填充口径，与本
...[truncated 6579 chars]