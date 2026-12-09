# PDF 单长页 + 与 HTML 1:1（2026-12-09）

> 状态：现行口径 · 适用端 iOS + Web PDF 导出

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
- 页高上限 14000pt（PDF 兼容 14400 安全值）：超长篇
  等比压缩绘入一页，矢量不糊、物理字号按比缩小。
  612pt 宽约容 2.7 万汉字 1:1。
- Web：打印 JS 单点 `print_onepage_js`（单篇/多选共
  用）钉 shell 816px、边距折入 padding、等图/字体量
  高注入 `@page{size:612pt Hpt;margin:0}`，上限
  18667px 超限 zoom 等比缩。共享 CSS 不动，HTML
  文件打印形态不变。旧 Safari <18.2 忽略 @page size
  回落默认纸分页，平台限制登记；打印对话框改纸张/
  缩放可覆盖长页，浏览器打印固有面。

## 验证分档

- 代码层 + 静态锁 §73b；cargo check。
- Revyl 模拟器/真机 PDF 逐项对照与 Web Chrome/Safari
  长页页数判读归合流批，未冒充通过。
