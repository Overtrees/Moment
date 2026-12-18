# 线 Y 判别账（2026-12-18 17:27 停轮通读）

状态：CI 已停（r12 50263102596 已取消，头 `679cbe1b`）。本账过主线确认后再落码、只跑单景验证轮。

## 0. 当前账面

| 项 | 状态 | 证据 |
|---|---|---|
| S1 export_fail_probe | 绿 | 50216437079 20/20（main 09afab7d） |
| export_probe 129 项 | 绿 | r9 50249072361 PASS 129/129 |
| md_dual_state | 绿 | r8/r9 PASS 71 |
| editor_selection_crossline | 绿 | r2–r4 PASS 27 |
| enter_split | 绿 | r7 PASS 31/31 |
| md_dual_state_cycles | 红（r11 pass=89，inline 步） | 修复已落 `679cbe1b` 未验 |
| hashtag_pill_roundtrip | 红（r11 pass=23，coexist 步） | 修复已落 `679cbe1b` 未验 |

## 1. 三面通读结论

### 1.1 产品/桥代码全链（四项）

- S1：`BridgeExportFailProbe`（MomentBridgeExportProbe.swift:792）受控注入 PdfFailInject 三支（create/nav/draw）→ PdfMaker/PdfDrawMaker 真导出链 → 三条失败决策行 + 回滚账。景 `selfverify-export-fail` 直驱同一链。链完整、判读同源。
- export_probe：`BridgeExportProbe.run`（:38）→ Fixture 构造 → PdfMaker 单次生成链（WKWebView viewPrintFormatter → UIPrintPageRenderer → CGPDFContext，MomentExportPdf.swift）→ 检查函数族（Pdf.swift）逐项判定 → 场景写 TOTAL 行 + DIAG 行（probe:280 `EXPORT probe checks=N failed=F`）。
- 桥景：`UITestDriver.begin` → 场景步表（MdDualState/Cycles/Hashtag/EnterSplit）→ 真委托链（typeViaDelegateChain）→ RunCoordinator/TextCoordinator 分发 → EditorModel（slash/forge/route/commit）→ Diag 决策行。模拟器景进程内直调同一驱动核（MomentSimSelfVerify 三入口），与桥景同体。
- 产品行为面（景期望须对齐的现行单源）：原子分流 `atomSlashActs`+`shouldInsertInlineAtom`（SlashDetect:521）；回车路由 `mdEnterRoute`（ModelMd:382，code/formula 两拍：非空行 newline、空行 commit；行内公式 commit）；行内载体字面定界符（applyInlineSlash:375，规格单源 core slash_spec.rs:144-154）；chip 涂装 `HashtagTagPaint.paintChip`（Hashtag:144，mdFaceTagBgUI）；focus 意图退役 `retireDeliveredFocus`（RunLayout:611）；span 记行（SlashDetect:510）。

### 1.2 景与探针判读全链

- hashtag 像素簇判读（现行 `679cbe1b` 前形态）：windowPixels 整窗渲染 → 16pt 网格连通簇（8 邻域）→ 距 winSeg 中心最近簇（≥10px）→ 簇 bbox 外扩 8/6pt 数 chip 合成色（bgRef×0.9+accent×0.1，距<20）。判读链弱点：①bgRef 取段首左侧 3pt 采样，段矩错位时 bgRef 可能非页面底色；②最近簇选择在多蓝簇（按钮/链接）时靠距离启发式。r11 像素步已过（pass=23 越过像素步），链在当前形态成立；残余风险 = bgRef 采样点与簇选择在版式变化时漂移，属判读面脆弱点、非产品面。
- mathBlock 续形：景 contSuffix 表（Cycles:272）与产品路由（ModelMd:397 code/formula 同臂）须同源。r9 红 = 表缺 mathBlock；`4aef4636` 已补（contSuffix "\n" + finish continued）。代码层核对：路由对块公式（isMathBlockSource 真）非空行 → newline、空行 → commit，与补后景两拍一致。
- coexist 标签区间：呈现文本「高亮 与 #标签」字符位：高0 亮1 空2 与3 空4 #5 标6 签7 → 标签区间 (5,3)。景旧期望 (6,3) 为算术误；`679cbe1b` 已改 (5,3)，与 r11 actual [{5,3}] 逐值同源（markedRanges 读预览承载真 storage）。
- export 判读行选取：审计文件含两行带 `failed=`：TOTAL 行（场景写）与 DIAG 行（probe:280）。CI 判读已改锚 TOTAL 行全式取数（`612aa0c0`），r9 正式绿证链通。

### 1.3 期望与产品输出逐项对账（期望源 × 输出源）

| 期望 | 期望源 | 产品输出源 | 同源 |
|---|---|---|---|
| export TOTAL n=129 | CI 断言 129 | 探针 checks.count（129 含 pdf_long_tail_visual） | ✓ |
| pdf_text_body/controls 缺失集 | 景锁集字面量 | 格式化器文本发射（元素×发射行为） | 锁集设计：变化即红（产品红登记阶段二） |
| span 记行 | 景 pattern 字面量 | SlashDetect:510 同式 | ✓ |
| inline 包裹文本 | 景字面量（**/*/`/~~） | core slash_spec.rs:144-154 source_prefix/suffix | ✓（679cbe1b 改后） |
| coexist 区间 (5,3) | 景字面量 | markedRanges 真 storage | ✓（679cbe1b 改后） |
| mathBlock 两拍 | 景 contSuffix 表 | mdEnterRoute code/formula 臂 | ✓（4aef4636 改后） |
| hashtag chip 令牌 | 景逐值断言 | mdFaceTagBgUI（MdFace:301） | ✓ |
| ime commit-form 行 | 景 pattern | RunSpan:650 commitTransition 支 | △ 见 §3 风险 |
| route 证据行 | 景 windowEntries 检索 | ModelMd:468 同式 | ✓ |

## 2. 逐红轮对账（每轮红在代码层哪一行可预见、为什么没预见）

| 轮 | 红 | 代码层可预见点 | 未预见因 |
|---|---|---|---|
| r1 | 探针 60s 总超时先到 | ExportProbe run() 总超时常量 vs 模拟器串行链耗时 | 未读 run() 时间预算与景 harness 串行关系 |
| r1 | 夹具标记被公式双态门吞 | Fixture 标记段含 $x^2$ × mdClassify 公式门 | 未把夹具文本与分类门交叉读 |
| r2 | 四景 TRANSITION 同点失败 | DiagLog trace 档默认关（MomentDiag）× 景断言 TRANSITION 行 | 未读 trace 门与景断言的依赖 |
| r3 | forge 原子路径漂移 | atomSlashActs/shouldInsertInlineAtom（原子期）× 景 12-05 期望「种子文/」 | 未把景期望与原子期代码 diff |
| r3 | hashtag 无背景旧期望 | paintChip 落 mdFaceTagBgUI（任务39）× 景旧期望 | 同上，未追涂装单源变更 |
| r3 | focus 落点旧判据 | retireDeliveredFocus 退役恒 nil | 未读焦点投递/退役链 |
| r4/r5 | sendEnter 拆他段 | runMap 段界（RunMap:52/83）× 串末光标 | 光标落点按单块面旧形态写，未按游程段界核 |
| r5 | cycles 私有 sendEnter 同病 | 同上第二份拷贝 | 改共享版时未 grep 同名私有版 |
| r6 | 编译红闭合缺失 | 像素轮询块括号 | 无本地 swiftc 解析预检（tree 编译预检未用） |
| r7 | 主 PDF bytes=0 簇 | 渲染未落定抖动 | 基础设施类，代码层不可预见；r8 绿证 |
| r7 | 尾标墨量 ink=false | pdfFragmentInk 以 findString 定位——文本层独缺时定位必空 | 判读设计未自洽：用文本层定位查文本层缺失项 |
| r8 | export 判读 FAIL（内容 129/129） | grep `failed=` 双匹配（TOTAL+DIAG 两行） | 未枚举审计文件全部带 pattern 行 |
| r8 | cycles 文本回写陈旧段 | sendEnter 缺存储收敛等待（打字流有、回车流无） | 两流不对称未在代码层对读 |
| r8/r9 | hashtag 承载矩零墨 | previewCarrier 取首个同文不可编辑 tv（量测镜像面）× 可见预览行 | 未审计承载命中面与可见面一致性 |
| r9 | mathBlock 提交红 | contSuffix 表缺 mathBlock × 路由 code/formula 同臂 | 景表与路由臂未逐项对表 |
| r10 | 编译红 Double.greatest | 换行断开成员名 `greatestFiniteMagnitude` | 无解析预检（同 r6） |
| r11 | inline 标记四项红 | applyInlineSlash 轮4 字面载体（:375 注释明示）× 景 runs 标记期望 | 景期望停留在轮4 前载体，未读执行体注释单源 |
| r11 | coexist 区间 (6,3) | 「高亮 与 」=5 字符，# 在下标 5 | 期望算术未逐字数 |

共性根因：景期望多为 2026-12-05 期望集，后续产品面三次单源变更（原子期、任务39 chip、轮4 字面载体）未同步景；线 Y 前期按轮次红逐项追，未在首轮前做「景期望 × 产品单源」全表对账。本账 §1.3 即该对账表补齐。

## 3. 剩余风险预测（落码前判别）

1. cycles span 步：判读 pattern 与产品记行同源（SlashDetect:510）；span 分流条件（sel.endBlock !== sel.block、双 paragraph）由游程跨段选区满足；forgeMd 逆序落焦首段。预测绿。
2. cycles inline 步（679cbe1b）：包裹文本与 core 规格逐值同源；applySlashFromSelection 选区经 liveTextSelection 现取，select() 以 segOffset+2 设选区——段账在 feedBlockText 后是否已收敛：feedBlockText 直写模型 + present 重建，select() 立即设 tv.selectedRange 时 runMap 可能陈旧（r8 同类根因）。风险点：liveTextSelection 以 tv.selectedRange + runMap 换算，陈旧段账下 sel.start/len 错位 → 包裹错位。判别：断言 actual 已含 block.runs 全量，错位形态可读（定界符位置）。建议落码（待确认）：select() 前加存储收敛等待（段串==模型文本），与 sendEnter 同口径。
3. hashtag ime 两步：commit-form 行由 RunSpan:650 commitTransition 支发出，条件 wasComposing（didChange 组字支置位）。setMarkedText 是否触发 didChange 组字支属 UIKit 行为、仓库代码不可证。风险：ime_diag_commit_form 红且 actual 仅 seen/missing、不可判别。建议落码（待确认）：actual 携末条 hashtag Diag 行（derive/commit-form 任一）取证，单轮即可判别「组字支未触发」vs「行名漂移」。
4. hashtag 像素步：r11 已过；判读链脆弱点见 §1.2，不改（锁行为不变，避免新变量）。

## 4. 提请确认的落码与验证

落码（两处，均景面、锁行为不变）：
- cycles inline 步 select() 前存储收敛等待；
- hashtag ime 步 diag 断言 actual 携末条 hashtag Diag 行。

验证：单景轮两轮（cycles 单景、hashtag 单景，各一轮），判读优先 Diag 决策行与文本/字节断言。两轮任一仍红 → 回报判别矩阵由主线定夺（17:24 口径）。

已绿四项（S1/export/md-dual/crossline/enter-split）账面已入汇总报告草稿 `docs/reports/verify_bridge_sim_liney_20261218.md`，随合入提交。
