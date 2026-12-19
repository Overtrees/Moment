# 修复报告：PDF 增量叠加真机未接合——拒因记行 + 补录字体身份根治（fix_pdf_append_realdevice）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/refactor_pdf_single_pass_20261204.md 取代

日期：2026-12-04。分支：`fix/pdf-append-realdevice`（基点 `release/0.9.109` 尖 `87ca0a7a`，工作区 Moment-pdf-append）。归 0.9.111 队列（0.9.110 冒烟中、不塞）。
触发：0.9.109 装机桥验——浅色 export_probe 连跑 3 次确定性 56/57，Diag 三次皆 `EXPORT pdf supplement path=rebuild`：增量叠加主路在真机 WKWebView 产物上从未接合、恒回落重建路；视觉红与 0.9.108 同签名（仅缺「已办」），文本层全绿（textMissing=0、supplement added=4）未丢。
证据分级：proven = 实测/源码互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已登记待验。

## 一、定因（真机产物结构对账）

**取证通道边界（先行说明）**：桥 export_probe 按设计只回检查名/判定/计数，PDF 字节不出桥；本线无从离线取得真机原件字节。替代取证 = 与 createPDF 同写出器家族（Quartz PDFContext / CGPDFContext）的真实产物样本：自公开 pdf.js 测试语料批量采收（1300+ 份验 Producer），得真 Quartz 家族样本 11 份，逐份以宿主 swiftc 编译现行纯核心实跑变换，结果按**写出谱系**干净二分（proven）：

| 样本 | Producer | 形态 | 变换 |
|---|---|---|---|
| complex_ttf_font | Mac OS X 10.6.8 Quartz PDFContext | 经典 xref 表 | ACCEPT |
| issue1002 | Mac OS X 10.7.3 Quartz PDFContext | 经典表 | ACCEPT |
| bug1771477 | macOS 12.3.1 Quartz PDFContext | 经典表 | ACCEPT |
| issue15340 / issue15690 | macOS 12.5.1 Quartz PDFContext | 经典表 | ACCEPT |
| issue20516 | **macOS 26.1 Quartz PDFContext（Pages 全新写出）** | 经典表、PDF 1.3 | ACCEPT |
| freetexts / inks / issue15096 | Quartz PDFContext, **AppendMode 1.1** | 线性化 + xref 流 + ObjStm | REJECT `structure.xref-not-table` |
| issue10900 | macOS 10.14.5 Quartz（经重存） | 线性化 + xref 流 + ObjStm + /Prev | REJECT `structure.xref-not-table` |
| issue16633 | macOS 13.4 Quartz, AppendMode 1.1 | 页对象入 ObjStm | REJECT `chain.page` |

- **全新 CGPDFContext 写出 6/6 全过守卫**（10.6 → 26.1 全世代，含当前世代）——createPDF 的写出谱系即此族（WebKit 源码面：WebPage::createPDF 经 CGPDFContext + CGDataConsumer 落字节）。派单主嫌「守卫按合成夹具形态写死、拒真机结构」对该谱系**证伪**（inferred→反证 proven 级：样本即写出器本体产物）。
- **被拒 5/5 全是 PDFKit 写出谱系**（Preview/AppendMode 重存形态：xref 流 + 对象流 + 线性化），与 createPDF 不是同一写出器；守卫对它们的拒绝是设计内行为（回落重建），且本轮起有具名拒因（见 §二）。
- **剩余断点定位（inferred，置信高）**：真机分流点不在结构守卫、而在补录器第二道关——`transform` 成功后以 **PDFKit 抽取自验**（verifyText）判交付，自验不过同样静默回落 rebuild（旧记行两路同形、无从分断，正是本轮要补的记行缺口）。机制候选：补录字体为**非嵌入 CIDFontType2、自造名 /MomentSupp**——非嵌入字体靠名称在消费方解析，自造名在 CoreGraphics/PDFKit 的字体解析面无落点，按该字体绘制的文本不入其抽取（poppler 靠 ToUnicode 独立抽取、离线全过，故前线离线验证全绿而真机恒回落；确定性 3/3 与字体解析失败的确定性吻合）。0.9.108 时代纯重建路上线实证（added=4、文本层绿）亦与此互证：重建产物的字体是 CGPDFContext 嵌入的真字体子集，PDFKit 可抽。
- **unknown（如实登记）**：iOS 27 版 CGPDFContext 的逐字节序列化无离线样本可采（macOS 26.1 样本为同谱系最近世代代理）；与 PDFKit 字体解析失败的最终分断，靠本轮记行在 0.9.111 首次导出一读定分（三种读数皆决定性，见 §四）。

## 二、落码

- **拒因记行（红线第 9 条缺口收口）**：`PdfAppendCore` 新增 `transformDiagnosed(original:runs:) -> (data, reason)`，`transform` 降为其无记行包装（PV222 既有调用面不动）。`parseStructure` / `pageChain` 全守卫穿 `reject` 具名码：`structure.no-startxref / xref-not-table / xref-parse / trailer-parse / encrypt / prev-present / no-root`、`chain.root / pages / kids-count / page / contents-kind / contents-empty / resources-body / resources-kind / resources-missing / font-body / font-kind`、`runs-empty / non-bmp / patch.contents-kind / selfverify`。其中 `structure.xref-not-table` 专名 xref 流签名（startxref 落点非 xref 表关键字）。
- **回落原因合成与记行**：补录器把两条回落因合成 reason 码（`append-reject:<守卫名>` / `append-verify:<自验因>`），随 `Outcome.supplemented` 上送；重建再失败时 failed 原因串前缀同码（账不丢）。PdfMaker 记行扩展：`EXPORT pdf supplement path=rebuild reason=<码>`（append 行保形不变）。DiagCoverage 导出条目既有前缀锚 `EXPORT pdf supplement` 覆盖新行、无需改登记。
- **补录字体身份根治**：增量段三处字体名 `/MomentSupp` → **`/PingFangSC-Regular`**（Type0 /BaseFont、CIDFont /BaseFont、FontDescriptor /FontName 同步）——系统真实字体名、消费方按名可解析；资源键 `/MNSUPP` 不变（文档内名、与字体身份无关）。产物字节不得再含自造名（PV228 字节断言锁）。
- **回落次序不变**：append 不合（被拒/自验不过）才回落重建、再失败回原件，交付判据（PDFKit 抽取真含才交付）一字未动。

## 三、断言与验证账

- **新组 [228] PV228**（0.9.111 合流定号：基点自编 [223] 与 0.9.110 的 SH223 撞号、重排 [228]；verify_ios.d/11，与 PV222 并置、归 TREE 类、静态段抽取器 TREE 集已登记 228）：
  - PV228-1 源码形态：transformDiagnosed 与具名码在位、补录器 append-reject:/append-verify: 合成在位、PdfMaker ` reason=` 记行在位、Append 含 `/BaseFont /PingFangSC-Regular`。
  - PV228-2 宿主实跑五例：① **Quartz 特征骨架**（据真样本结构转录、内容脱敏：%PDF-1.3 + 二进制注释行、对象号乱序、trailer /Info+/ID、xref 两子段含缺号自由项、页 /Annots//CropBox、资源 ProcSet/ExtGState、Type0 子集字体条目）→ ACCEPT + 前缀恒等 + 内容序 [3,14] + supplementFont=18 + 字体身份字节断言（新名在位、自造名零残留）；② **xref 流骨架** → 具名拒 `structure.xref-not-table`；③ 拒因读数三例（runs-empty / non-bmp / chain.kids-count）+ 成功 reason=nil。
- **本机实跑（2026-12-04）**：PV228-1 ✓ / PV228-2 ✓（PDFAPPEND_RD_PASS）；PV222-1/2 复跑 ✓（核心换核无回归）；PT221 ✓；PL220-1..6 ✓；verify_ios_static.sh **STATIC ALL PASS**；改动三文件（MomentExportPdf / MomentExportPdfTextLayer / MomentExportPdfAppend）以 build-app2.sh 同款参数逐个 primary 真编译**零 error、.o 全产出**。
- **离线复证**：改后核心对 11 份真 Quartz 样本扫掠结果与改前逐份一致（6 ACCEPT / 5 具名 REJECT）；Quartz 样本叠加产物 pdftotext 抽出补录段、pdffonts 列 PingFangSC-Regular（CID TrueType / Identity-H / uni=yes）。
- **全量 verify 归 0.9.111 合流批**（验证合并跑口径，本线不抢跑）。

## 四、0.9.111 装机复验口径（决定性读数表）

浅色 export_probe 连跑 ≥3 次，Diag 三读定分：

1. **`path=append` + 57/57** → 本案闭合（字体身份修复命中、主路接合）。
2. **`path=rebuild reason=append-reject:structure.*`** → 结构谱系推翻本线定因：按具名守卫立解析放宽线（xref 流/ObjStm 需纯核心 inflate，工程量已知、触发条件即此读数），不预先空建。
3. **`path=rebuild reason=append-verify:*`** → 字体名修复不足：下一步为补录字体嵌入面治理（真字体子集嵌入或等值路），按读数立项。

## 五、数据四维交代

- **实时性**：导出为一次性生成链、无缓存/驻留面，补录与记行都在生成当趟完成。
- **准确性**：交付仍以 PDFKit 抽取自验为唯一闸（缺失段整段真在才交付）；记行 reason 码与实际被拒守卫一一对应（夹具逐码实证、非文案装饰）。
- **完整性**：主路原件字节严格前缀保全、基页内容流逐字节不动（PV222/PV228 双锁）；字体改名只动增量段新对象三处名字字段，基面零触碰；回落链 append → rebuild → 原件确定性不变，不产半成品。
- **可靠性**：守卫集与回落次序未动、只增可观测性与字体可解析性；任一新记行路径失败不影响交付路径本身（reason 为纯数据上送、无新增 IO/异步面）。
