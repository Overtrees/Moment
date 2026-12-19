# PDF 单长页 + 与 HTML 1:1（2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-09）
> 适用端 iOS + Web PDF 导出
> 结论状态：现行

用户裁定：长篇 PDF 整篇合成一页不分页切割；iOS PDF
一比一复刻导出前编辑页（标题胶囊/副行/头像/返回/
更多/背景色图/正文/斜杠全项/卡片/排版），HTML 导出
正常作对照基准。

## 定因

iOS 生产路此前自绘优先（Letter 612×792 分页，
`MomentExportPdfDraw` 平行重实现整套呈现）：胶囊高
`pillH` 未随 `scaleK=612/393` 缩放而头像/钮面已缩放、
玻璃模糊/阴影无对应、音乐卡图标 emoji 字形、逐块几何
手抄 CSS——逐项漂移即胶囊副行/「最近在听的歌」卡片
异常来源。HTML 导出含完整 chrome（`MomentExportChrome`
+ `ExportTheme.css`）且用户判正常。

## 改判（机制整替，非逐项补丁）

- iOS：`PdfMaker.make/makeMerged` 改 html 打印单长页
  优先（与 HTML 导出同一份 `ExportHtml.document/
  mergedDocument`，1:1 由构造保证），自绘降失败回落
  保留不删。Diag `EXPORT pdf route=print` /
  `route=fallback-draw`。
- 页高上限 14000pt（PDF 兼容 14400 安全值，612pt
  宽约容 2.7 万汉字 1:1）。超限策略同日再改判
  （用户裁定）：不整体缩小，最大限度保留样式连贯
  一致基础上分割分页——优先 1:1 单长页；超限在块
  边界（不切块/不切卡/不切行）分割为多页长页，
  每页背景/排版连贯。iOS：JS 量测正文直接子块贪
  心分组（首段含页眉、续段 24pt 顶距、段底 40pt），
  逐段单页渲染 PDFKit 合并，Diag `EXPORT pdf split
  segments=N heights=…`；单块超一页段走打印分片
  （break-inside:avoid 守块/卡/行，超大块行边界
  分片），分组失败同回落分片。
- Web：打印 JS 单点 `print_onepage_js`（单篇/多选共
  用）钉 shell 816px、边距折入 padding、等图/字体量
  高注入 `@page{size:612pt Hpt;margin:0}`，上限
  18666px；超限 @page 封顶 14000pt + 块/卡/表行
  break-inside:avoid 分片，合并分段超限保留篇间
  分页、不超限中和整单一份。共享 CSS 不动，HTML
  文件打印形态不变。旧 Safari <18.2 忽略 @page size
  回落默认纸分页，平台限制登记；打印对话框改纸张/
  缩放可覆盖长页，浏览器打印固有面。

## 验证分档

- 代码层 + 静态锁 §73b / PR234-29；cargo check。
- 超限样本（Chromium，60 块×520px）：Web 总高
  31514px 分 2 页（612×14000pt），分割点块 34|35
  边界、逐块 START/END 同页不切；普通长篇 5514px
  仍 1 页。iOS 分组 JS 同样本 3 段高 13760/13584/
  4224（块 0–25/26–51/52–59），单块 20000px 标
  oversize 独段。
- Revyl 模拟器/真机 PDF 逐项对照与 Web Safari 长页
  页数判读归合流批，未冒充通过。
