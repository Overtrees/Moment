# PDF 自绘全链路通（2026-12-07，阶段二落码）

> 状态：证据层历史记录（落码账）· 适用端 iOS 自绘 + Web
> 导出往返 · 最近核对 2026-12-07
> 结论状态：已被 docs/reports/fix_pdf_onepage_fidelity_20261209.md 取代

用户裁定 PDF 自绘链保留、排期完成全链路通。依据
`plan_pdf_selfdraw_stage2_20261204.md` 五项裁定与
`refactor_wave2_retirement_20261207.md` §6 七项缺口
逐项补通。卡块机制零触碰（只读消费块数据）。

## 七缺口逐项账

1. **生产换核**：`PdfMaker.make(ctx:)` /
   `makeMerged(ctxs:)` 新增，先自绘、失败回落 html
   打印链（`make(html:)` 保留回落面）；三生产消费点
   （编辑页单篇、多选单篇+合并、多选 ZIP 逐篇）全切
   ctx 入口。决策 Diag：`EXPORT pdf route=draw
   reason=ok` / `route=fallback reason=draw-failed`
   （合并附 docs=n，空集回 nil）。
2. **块型覆盖**：gallery（2 列网格 cover 裁切）、
   link-card/musicCard（封面 2.4/1+题/副题/来源）、
   attachment 文件卡+图片形转图面、video 占位面、
   bulleted/numbered list（嵌套递归、start 序号）、
   embedCard 段落面全部真绘制；fallback 仅余未知块
   （runs 行内渲染保内容）。几何经 theme/vars 取数。
3. **公式**：SVG 栅格 + TeX 透明衬底，块级居中真绘、
   行内 CTRunDelegate 占位混排；失败回 mono 原码
   （theme.mathFail）+ mathfail 记账。
4. **双栏**：lane 子渲染 + 逐页并排合成，页数取大、
   短 lane 留白，Diag cols=2；列距读快照 CSS 现值
   （gap 7.7562%），不立第二个数。
5. **高亮口径**：`==` 经快照单点 splitHighlight 切
   mark，与快照同口径，旧字面保留退役。
6. **渲染线程**：评估后不后台化并登记——SD237 锁
   UIGraphics+主线程+End 序，Blocks/Media 当前上下
   文耦合、字体缓存线程安全未实证；预取已后台、公式
   转换在 ExportMath 队列，Diag thread=main 明示。
   后台化三前置条件记 PdfDrawMaker 注释。
7. **验收面**：Web 往返探针
   `probe_export_pdf_roundtrip.mjs`（G11）实跑全绿
   26 断言（HTML/PDF 文本层抽取/图片 XObject/备份
   包导入往返）；iOS 静态门与 tree 出包/真机判读
   归合流批（见遗留）。

## 引擎增量

- 合并文档原生 `makeMerged`：逐篇起新页、各带页眉
  底色背景，Diag `EXPORT pdf draw merged`。
- URL 图有界预取：白名单去重、单项 3s/总 8s/单图
  8MB、Diag `EXPORT pdf prefetch hit/miss/timeout`。
- 链接注释：行内 .link run + 整卡矩形
  CGPDFContextSetURLForRect，仅 http(s)，links 计数。
- Diag 覆盖表新增三锚（prefetch/route/merged）。

## 验证账

- Web 探针 ALL PASS（归档 dist 起服实跑）。
- verify_rustweb ALL PASS（归档 dist 副本）。
- cargo test --workspace 全绿；verify_docs 全绿；
  verify_ios_static STATIC ALL PASS。
- 体量拆册：Draw 920 / Blocks 823 / Flow 882 /
  Media 648 行，构建接线 201 文件 203 遍，计数锁
  同步改判（199→201、总遍 201→203）。
- Swift：tree swiftc -parse 通过（引擎件）；真类型检
  与装机判读归 tree 出包。

## 遗留（tree/真机判读）

- 双栏普查文本层穿透 XObject、链接注释矩形不错位、
  行内公式基线/占位框、预取 hit/miss 双夹具、合并
  逐篇页眉底色、🎵/🔗/📎 字形可用性。
- `PdfFailInject` create/nav 注入在 ctx 入口不被消费
  （自绘先行），export_fail_probe 判读口径随换核改判。
- gallery aria 文案无文本层对应；附件名粗体档与快照
  CSS 继承字重分叉，登记待裁。
