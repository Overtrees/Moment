# PDF 自绘阶段一装机证伪定因 — Maker 产出与探针检查之间的断链

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/fix_pdf_draw_invalid_bytes_20261204.md 取代

- 日期：2026-12-04
- 分支：`fix/pdf-draw-probe-chain-20261204`（自 `feat/pdf-selfdraw-20261204` @ b50accca 拉）
- 承接：plan_pdf_selfdraw_20261204（阶段一）；触发 = 小样包（ipa md5 db718a5f）2026-12-04 16:18 桥实测 58/72，六项 `pdf_draw_*` 全 FAIL、detail 一律 `no-pdf`
- 结论先行：**断链不在交付 plumbing、不在时序，在产物字节本身 + 两侧判据缺口**。PdfDrawMaker 在后台队列跑 UIGraphics PDF 渲染，产出字节未成形被 PDFDocument 拒收；而引擎的成功判据只看 Swift 侧计数与写文件成功，坏产物被当成功交付；检查层又把三态失败塌成同一 `no-pdf` 且普查记行位于 guard 之后，断点从 Diag 不可读。三层已分别根治（主线程渲染 / 产物有效性守门 / 检查分段与记行），**阶段一仍未过关**——过关判据不变，待复验包桥跑判读（§五）。

## 一、实读账（证据）

| 读数 | 值 | 出处 |
|---|---|---|
| 探针总账 | 58/72（failed=14，其中 pdf_draw_* 六项） | /tmp/ep_sd.json 原始输出 |
| 六项 detail | 一律 `no-pdf` | 同上 |
| 引擎成功行 | `EXPORT pdf draw pages=5 blocks=19 fallback=0 cols=1 size=612x792`，ts 1796372290627 | 桥 diag_search 实查 |
| 探针收口行 | `EXPORT probe checks=72 failed=14`，ts 1796372290630 | 同上 |
| `PDF draw failed` | 零命中（含 write/no-context 两支） | 桥侧搜索（主线 16:18 判读 + 本线复核口径） |
| 普查行 `EXPORT pdf draw layers censusMissing=` | 未搜到 | 同上 |

## 二、逐面排查与定分

1. **时序面 — 证伪（proven 非此因）**：引擎成功行与探针收口行仅差 **3ms**，且收口行在 `payload()` 内、由真实完成回调链（draw 完成 → runDrawChecks → finish → payload）在同拍打出。若 60s 兜底先行、真实完成被 one-shot 守卫吞掉，收口行必由兜底路径打出且引擎行在其后——实读顺序相反。断链与超时无关。
2. **交付 plumbing 面 — 证伪（proven 非此因）**：自绘制与同趟三制 PdfMaker 共用同一交付形（tmp 目录原子写 → URL 回调 → `Data(contentsOf:)` 回读），三制数据全部到位并通过各自内容检查（pdf_made/pdf_long_*/pdf_bgimg_made 皆有 bytes）。写失败必落 `PDF draw failed: write`——零命中。文件写成、URL 已回、回读通道无罪。
3. **夹具/期望面 — 未及（proven 未走到）**：六项在 `pdfDrawContentChecks` 的 guard 处即折返（data 解析失败），普查/视觉/背景三项内容判读根本没有执行——本轮红与夹具内容、期望集、采样口径无关。
4. **产物字节面 — 断链在此（机制 inferred、落点 proven）**：guard 三条件（data 非 nil、非空、PDFDocument 可解析）中，前两条由 1/2 两面背书后只剩**解析失败**（含空字节变体，同一 guard 支）。与能工作的 PdfMaker 对照，PdfDrawMaker 的唯一实质差异 = **全部 UIGraphics PDF 上下文操作（BeginPDFContextToData / BeginPDFPage / GetCurrentContext / UIImage.draw）在 `DispatchQueue.global` 后台队列执行**，PdfMaker 全程主线程。UIGraphics 上下文栈与主线程绑定：后台渲染时上下文对象虽建立（GetCurrentContext 非 nil、故无 no-context 失败行）、Swift 侧流式推进与页计数照常（pages=5 是 Swift 计数、非 PDF 实际页数），产出字节未成形。平台机制细节（空缓冲 vs 无页坏档）本机无 iOS 运行面可再分，定级 inferred；断链落点（产物无效）由排除法 proven。
5. **引擎判据面 — 真缺陷（proven，代码级）**：`PdfDrawEngine.render` 的成功判据 = `renderAll()` 非 nil + 文件写成功。`renderAll()` 恒回 `buf as Data`（上下文在位即非 nil），不校验字节非空、不校验可解析、不校验实际页数——未成形产物被记成功行（且成功行无字节数）交付下游。此为坏产物穿透的直接通道。
6. **检查可观测面 — 真缺陷（proven，代码级）**：`pdfDrawContentChecks` 的 guard 把 nil/空/不可解析三态塌成同一 detail `no-pdf`；普查记行 `EXPORT pdf draw layers censusMissing=` 写在 guard **之后**，失败分支永不执行——「成功行在位、普查行全无」正是 16:18 判读时的形态，断点不可从 Diag 单面读出（红线第 9 条缺口）。

附带裁定（非断链）：`renderAll()` 的 `defer { UIGraphicsEndPDFContext() }` 与 `return buf as Data`——defer 在调用方恢复前执行、写文件在其后，字节终局性成立，与 PdfMaker 显式 End 等价，本线不动，避免无谓搅动。

## 三、根治落码（行为面：生产 PdfMaker 与自绘呈现规格零改动）

1. **PdfDrawMaker.make 改主线程渲染**（MomentExportPdfDraw.swift）：`DispatchQueue.global(qos: .userInitiated)` 整段删除，改 `DispatchQueue.main.async` 内直调 `PdfDrawEngine.render` 后回调——与 PdfMaker 全程主线程同口径。阶段二若需后台渲染，须改走 CGPDFContext 直建、不经 UIGraphics 上下文栈（设计约束登记于代码注释与 §六）。
2. **引擎产物有效性守门**（同文件）：render 在记成功行前新增校验——字节非空且 CGPDFDocument 可解析、解析页数与 `flow.pageCount` 一致且 ≥1；不过则落 `PDF draw failed: invalid-output bytes=<n> pages=<m>/<flow>` 回 nil。成功行附 `bytes=<n>`。自此成功行必对应可解析真产物，坏产物在源头成名落账。
3. **检查层失败分段 + 普查记行双落**（MomentBridgeExportProbePdf.swift）：guard 失败 detail 改 `no-pdf:<stage> bytes=<n>`（stage ∈ no-data / empty / unparseable），失败分支同落普查行 `EXPORT pdf draw layers censusMissing=na stage=<stage> bytes=<n>`；成功路径普查行不变。
4. **新锁 SD236-5 / SD236-6**（verify_ios.d/11-g200-g217.sh，组 [236]）：SD236-5 锁主线程分发 + CGPDF 对账守门 + invalid-output 落点，负对照 = 文件内 `DispatchQueue.global` 零命中；SD236-6 锁检查分段 detail 与失败分支普查行。落码前先行验红（两锁独红、余全绿），落码后全绿——负对照成立。

过程实证：真编译首轮抓出 CGPDF 数据入口的 Swift 拼写问题（C 名 `CGPDFDocumentCreateWithData` 在本 SDK 导入面不存在），改走 `CGDataProvider(data:) → CGPDFDocument(provider) → numberOfPages` 后零 error——静态锁查不出、primary 真编译查出，口径与历次同型。

## 四、验证账

- 静态段：`verify_ios_static.sh` **STATIC ALL PASS**（含 [236] 六锁全绿）；改动文件行数 MomentExportPdfDraw.swift 832 / MomentBridgeExportProbePdf.swift 800，SZ216 内。
- 真编译：两改动文件以 build-app2.sh 原参数（COMMON 同式）逐个 primary 真编译 **零 error、.o 产出**（export_pdf_draw.o / bridge_export_probe_pdf.o）。
- 文档门：verify_docs 全绿（本报告入册后）。
- 数据四维：实时性——守门在生成同拍校验、失败即落行，无延迟收敛面；准确性——成功判据自此认解析真值（页数对账），不认 Swift 计数；完整性——坏产物回 nil 不产文件、不冒充，检查三态不丢段位；可靠性——失败模式全部成名（no-context / write / invalid-output / 三态 stage），Diag 单面可判。
- 未检面（如实）：修复后产物是否真机可解析、六项是否转绿，只能由复验包桥跑判读——本线按派单不组版，归主线直执（§五）。

## 五、复验判读法（装机桥跑 export_probe 一趟定分）

前置：复验包（本分支组版）装机、app 前台，桥跑 `export_probe`。

- **过关**：`pdf_draw_made`（detail `bytes=` 应为万级）、`pdf_draw_pages`（`pages=5 pageH=792`）、`pdf_draw_census`（`fragments=31`）、`pdf_draw_census_absent`、`pdf_draw_visual`、`pdf_draw_bg_lastpage` 六项全绿；Diag 应见 `EXPORT pdf draw pages=5 … bytes=<万级>` 与 `EXPORT pdf draw layers censusMissing=0 pages=5`；既有检查零新增红（基线 = 小样包 58/72 中非 draw 的 8 红为打印面存量、不在本线范围）。
- **未过关分流**（detail 与 Diag 双面判读，不再猜）：
  - 六项 detail 为 `no-pdf:unparseable bytes=<万级>` 且 Diag 有 `PDF draw failed: invalid-output` → 守门已生效、主线程渲染仍产坏字节：断点收窄至绘图调用本身（逐块绘制 API 的线程外因素），回本线按 Diag 行继续定因；
  - detail 为 `no-pdf:empty/no-data` → 交付 plumbing 复发，按段位查写/读两端；
  - 六项绿但 census 回 `missing=` 名单 → 引擎真跑通、转入内容面（片段级）定因，属阶段一过关判读的下一格，不在本线范围先行表态。

## 六、边界与未竟面

- **不进阶段二**：全块覆盖、生产换核、双栏分页、合并文档等阶段二事项与五未决项（公式策略 / URL 图 / 链接注释 / 双栏分页 / 合并文档）仍待阶段一过关后另行确认，本线零触碰。生产 PdfMaker 零改动。
- 阶段二设计约束新增一条（本线登记）：自绘渲染的线程模型——UIGraphics 路径恒主线程；后台化须 CGPDFContext 直建并重新过真机小样。
- `renderAll()` 的 defer-End 形态经裁定等价、未动（§二附带裁定）。
