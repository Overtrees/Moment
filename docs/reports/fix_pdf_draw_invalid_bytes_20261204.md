# PDF 自绘字节无效定因根治 — 取数早于 EndPDFContext 的成形序缺陷

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行

- 日期：2026-12-04
- 分支：`fix/pdf-draw-invalid-bytes-20261204`（自 `release/0.9.114` @ 52544662 拉，独立 worktree）
- 触发：0.9.114 装机桥验——export_probe 六项 `pdf_draw_*` 全红 `no-pdf:no-data bytes=0`；Diag 决定性一行 `PDF draw failed: invalid-output bytes=32105 pages=0/5`
- 结论先行：**真断点在 `PdfDrawFlow.renderAll()` 的取数序**：旧形 `defer { UIGraphicsEndPDFContext() }` + `return buf as Data`——返回值先于 defer 物化，桥接快照取到的是 End 之前未成形的字节（内容流已在位 32,105 B、页树/目录/交叉引用未落盘），CGPDF 解析恒 0 页。前线「后台队列致字节未成形」因果**证伪**（114 已主线程渲染、同症）。修法单点收敛于 renderAll：End 显式先于一切取数。产物守门与判读口径不变，新增 SD237-7 锁此序。

## 一、装机证据（真机、114 包）

- 引擎按接线修复在主线程渲染（`DispatchQueue.main.async` 在位），流式自数 5 页、产出 32,105 字节；
- 产物守门实测 `CGPDFDocument.numberOfPages == 0`，落 `PDF draw failed: invalid-output bytes=32105 pages=0/5` 回 nil——守门正确拦截，未冒充交付（检查侧遂见 no-data）；
- 同趟生产面 PdfMaker（打印面）各检查照常绿——同设备、同 plumbing，唯自绘引擎字节无效。

## 二、代码层定因（R50：通读全文 + 仓内对照）

通读面：`MomentExportPdfDraw.swift`（832 行）、`MomentExportPdfDrawBlocks.swift`（583 行）全文。Blocks 件无任何上下文生命周期代码（只经 `pageCtx` 绘制），生命周期全在 Draw 件 `renderAll()` 一处。

**缺陷行**（114 基线行号，`MomentExportPdfDraw.swift`）：

- L286 `UIGraphicsBeginPDFContextToData(buf, rect, nil)` 开启上下文；
- L287 `defer { UIGraphicsEndPDFContext() }`；
- L303 `return buf as Data`。

成因链（逐环代码证据）：

1. **Swift 求值序**：`return` 表达式先物化、defer 后执行——`buf as Data` 在 End 之前完成；
2. **桥接快照语义**：`NSMutableData → Data` 桥接按值语义快照当时字节，defer 随后对 `buf` 本体的补写不回灌已返回的 Data；
3. **UIGraphics PDF 成形规则**：绘制期内容流增量写入缓冲，文档的页树/目录/交叉引用表只在 `UIGraphicsEndPDFContext()` 时落盘。故快照 = 有内容流（32,105 B 与此吻合）、无页树 → `CGPDFDocument` 解析页数恒 0，与装机读数逐字吻合（bytes 在、pages=0/5）。

**仓内对照（同 API、反序、真机有效）**：生产面 `MomentExportPdf.swift` L226–238——同一 `UIGraphicsBeginPDFContextToData(NSMutableData)` 形态：L237 显式 `UIGraphicsEndPDFContext()` 后 L238 才 `data = buf` 取数，其产物真机有效（生产 pdf 检查历版皆绿）。全仓 grep 另证：defer-End 形态仅自绘引擎一处，无同型第二点。

**证伪登记**：fix_pdf_draw_probe_chain 的「后台队列渲染致字节未成形」定因不成立——114 构建已含其主线程修复（Maker 在主队列执行、Diag 时序可证），字节无效签名一字不变。队列不是变量，取数序才是。该线其余两层根治（产物守门、检查分段记行）有效且正是本轮定因的证据来源，予以保留；Maker 主线程决策保留（与 PdfMaker 同口径、无害），仅因果叙述已在代码注释与 SD237-5 锁注中更正。

## 三、根治落码（引擎单点）

`renderAll()` 一处（提交 `1bb569ee`）：

- 删 `defer { UIGraphicsEndPDFContext() }`；
- 成功路：绘制毕显式 `UIGraphicsEndPDFContext()` → `gtx = nil` → `return buf as Data`（快照取成形后字节）；
- 失败路（取不到上下文）：同样显式 End 弹出图形栈后回 nil，两路同序收口；
- 函数内注释登记成形序规则与证伪史。PdfDrawMaker 调度、产物守门（字节非空 + CGPDF 页数与流式计数对账）、成功/失败 Diag 记行一字未动。

**四维交代**：实时性——导出取调用时刻 ctx 渲染，路径未变；准确性——产物自此为 End 后成形文档，守门的页数对账判读恢复真实含义（此前恒 0 是取数序假象）；完整性——绘制内容与页数不变，成形后字节含页树/目录（字节数将大于 32105，属结构补全非内容增减）；可靠性——守门保留，坏产物仍落 invalid-output 回 nil、不冒充交付；失败路 End 收口防图形栈泄漏。

## 四、锁同步（SD237）

- 新增 **SD237-7 字节成形序**：renderAll 体内显式 End 行号先于 `return buf as Data` + 负对照 `defer { UIGraphicsEndPDFContext() }` 全文件零命中。双向实证：修复后文件 PASS（end=11 < ret=28）、114 基线文件 FAIL（负对照命中 defer 形态）；
- SD237-5 断言一字未改（主线程 + 守门在位仍成立），仅锁头注释更正因果（队列说证伪、真因指向 SD237-7）；
- SD237-1..4、SD237-6 未触碰。

## 五、验证账

- `verify_ios_static.sh`：**STATIC ALL PASS**（SD237-1..7 全 ✓）；
- `verify_ios_merge_gate.sh`：**MERGE GATE PASS** head=1bb569ee；
- 真类型检：本机内存低于派线阈值，按双机口径走 tree——以 build-app2.sh 原参数（05-misc-export.sh L2157–2226 primary 块原文、变量定义同源）在 tree 对 `MomentExportPdfDraw.swift` 逐文件 primary 真编译：**exit=0、零 error、`export_pdf_draw.o` 产出（167,200 B）**；验后 tree 克隆该文件已 `git checkout` 还原（md5 复核 = a2c39449 原值），克隆无残留改动；
- 未跑：整包冒烟与装机桥验（归下一版本合流批组版 + 装机判读，见 §六）。

## 六、装机判读法（下一合流批出包后）

桥跑 export_probe 一趟，按下表判读，不作发现式检查：

| 读数 | 期望 | 分流 |
|---|---|---|
| Diag `EXPORT pdf draw …` 成功行 | 出现，形如 `pages=5 blocks=19 fallback=0 cols=1 bytes=<n> size=612x792`（bytes 应大于 32105——含页树/目录的结构补全） | 无此行先看失败行分流 |
| `pdf_draw_*` 六项（made/pages/census/census_absent/visual/bg_lastpage） | 全 ✓ | 任一红按其 detail 段位分流 |
| 若仍见 `PDF draw failed: invalid-output` | 不应出现 | 读其 pages 字段：pages>0 而 ≠ 流式计数 = 页开启面另一故障（新立项）；pages 仍 = 0 = 本定因被推翻，升级主线、不许在本函数再叠改 |

阶段一过关判据不变：六项全绿 + 成功行在位 = 自绘阶段一过关，阶段二（生产换核）另行请裁；换核时本成形序为承重不变量（SD237-7 随行）。
