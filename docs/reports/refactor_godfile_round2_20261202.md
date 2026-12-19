# 上帝文件第二轮拆分与体量锁

状态：证据（上帝文件第二轮拆分记录：在途——体量锁已落、逐文件拆分分道并行中，逐件销账补记于此；现行口径以总索引 docs/DOCS.md 分级为准）
适用端：iOS
最近核对：2026-12-02
> 结论状态：现行

定位：用户 2026-12-02 立项。第一轮拆分（归档链 godfile-split）只覆盖主程序四批（首页/图像/颜色/图标），桥场景库与自检驱动在计划外按批续长成 9112/14566 行，编辑器模型/视图、库、首页仍 4100–5100 行，且全仓无体量守门。本轮两步：体量锁先行入 verify；逐文件按作用拆分（行为等价、只移不改语义），拆一件销一件豁免。

盘子（立项时实测，rust/apps/ios/app 共 71 个 Swift 文件、80628 行）：MomentBridgeUITest 14566、MomentBridgeScenarios 9112、MomentEditorModel 5120、MomentEditorView 4493、MomentLibrary 4365、MomentHome 4140、MomentMediaDecode 2842、MomentBridgeTools 2432、MomentSettings 1988、MomentBlockViews 1544。

## 一、体量锁（verify [216] SZ216-1，已落）

- 判据：单文件上限 2500 行。第一轮拆分后不在本轮盘内、已被接受的最大内聚单元（MomentBridgeTools 2432 行）恰在其下——上限不罪既有粒度；同时约为最重犯（14566）的六分之一、把中段犯（4100–5100）一分为二有余。
- 豁免清单（立锁时行数，只减不增）：MomentBridgeUITest 14566、MomentBridgeScenarios 9112、MomentEditorModel 5120、MomentEditorView 4493、MomentLibrary 4365、MomentHome 4140、MomentMediaDecode 2842。
- 锁面四条：非豁免文件超 2500 即红；豁免文件超各自上限（增长）即红；豁免文件拆至 ≤2500 而豁免残留即红（stale，强制销账）；豁免文件改名/消失即红（防逃锁）。
- 负对照实证（2026-12-02，抽组单跑）：正例现行树全绿；造 2501 行新文件 → 恰红 `>limit2500`；豁免文件 MomentHome 加行（4142）→ 恰红 `>cap4140`，回退复绿；沙盒内豁免文件置 2000 行 → 恰红 `stale-exempt`；删豁免文件 → 恰红 `exempt-missing`。
- 与 0.9.103 组版的时点对齐：本锁只动 verify_ios.sh（断言脚本），不触 Swift 源码与 build-app2.sh 接线，不改变组版构建输入；组版线冒烟走其已同步快照，本锁绿态由构造保证（豁免值 = 当前实测行数）。

## 二、拆分分道（并行，协调者单点收口）

分道：桥 UITest / 桥 Scenarios / 编辑器模型 / 编辑器视图 / 库 / 首页各一道，媒体解码+桥工具+设置+块视图合一道。每道只动本道源文件与其拆出新文件、独立真类型检（build-app2.sh 同款参数逐个 primary 真编译）；共享面（build-app2.sh 接线、verify 计数与豁免销账、提交推送）由协调者串行收口。各道拆分图、类型检账、销账记录逐件补记于下。

### 桥 UITest 道（已收口，31133555 + 本节收口笔）

- 拆分图：14566 行 → 10 件——余部 1971（驱动核心/注册表/夹具）+ Editor 1427 / Math 1621 / Blocks 1276 / Image 1726 / Home 1286 / Cover 1464 / Settings 1612 / Chrome 1429 / Media 826（场景族分置；合计 14638 = 原 + 72 = 9 件文件头）。只移证明：顺序拼接逐字节一致 + 行多重集一致；访问级零变更；10 件逐个 -primary-file 真编译零 error。
- 协调者收口：build-app2.sh 接线（9 件登记全部 80 遍 + 9 个专属 primary 遍 + 链接行；DT46-6 集合不变量自验合）；verify 回指——SB-13 阈值引用文件集改 Image 件、SW161-3 取段改 Settings 件、IT134 取材改 Cover 件、DC181 探针普查改 Image 件、DD211 场景名改 UITest 族全汇总、SP203 枚举改 Media 件 + 6/7 双文件合读、i18n 普查 FILE_EXEMPT 随内容扩 9 件、新设 UITESTALL 族合读面供场景体/目录普查类断言取材（约 150 处回指、判据逐字不变）；构建遍数计数锁 41 处 + TS95 一处随接线 71→80 改判；SZ216 豁免销账（UITest 达标除名，豁免余 6 件）；MomentDiagCoverage 桥模块认领补 9 件（DC181-2 复跑 OK，BGFLASH 锚随 Chrome 件认领同解）；tree-sync 名单补 9 件。
- 验证账：探针版全量 verify（副本检查点改续跑、正式门禁未动）1136 绿，红仅产物陈旧基线 2 条（ipa/语言包，待新构建；与 ff2fb0dd 基线对照跑同族）+ DC181-2 认领（已修、复跑 OK）。正式 verify 的全绿判定待下一组版新构建后由冒烟复核。

### 桥 Scenarios 道（已收口，本节收口笔）

- 拆分图：9112 行 → 7 件——核心 1931（描述符/注册表/引擎/夹具）+ Read 1087 / Ops 839 / Write 1988 / Snapshot 1664 / Perf 1133（extension 分册）+ Tools 522（顶层解析/工具类型）；合计 9164 = 原 + 52 结构行（extension 包裹/import/头注释，逐类点名）。只移证明：行多重集逐字一致（40 处 `private static`→`static` 放宽回映射后）；7 件逐个真编译零 error（协调者合并树复跑同绿）。
- 协调者收口：build 接线 6 件（86 遍 + 6 primary + 链接行）；verify——计数锁 41 处 80→86、新设 BSCENALL 族合读面并回指 138 处 $BSCEN 取材（场景体类断言；注册表/描述符等核心册断言经合读面口径不变）、B27-11 切分锚随放宽改判（`private static func`→`static func`，单独复跑 23 builders 绿）、DD211 场景 id 改 Scenarios 族全汇总、i18n 普查 FILE_EXEMPT 随迁 6 件、SZ216 销 Scenarios 豁免（余 5 件）；DiagCoverage 桥模块认领补 6 件（DC181 复跑 OK）；tree-sync 名单补 6 件。
- 待全量探针复核面：B67/SR75/MC92/DC120/OG150/RB151/BG164/SD187/SH172/CA192/PS215 等组已按合读面回指，终账在六道收齐后的全量探针跑统一对账。

### 编辑器模型道（已收口，本节收口笔）

- 拆分图：5120 行 → 8 件——核心 1164（存储状态/卡编辑状态机/init）+ Md 292 / History 545 / Blocks 895 / Nav 559 / Slash 915 / Cards 646 / DragExport 160（extension 分册）；合计 5176 = 原 + 56 结构行。只移证明：多重集差异恰 20 处访问级放宽（private→internal，逐处登记）；8 件真编译零 error（协调者合并树复跑同绿）。
- 协调者收口：build 接线 7 件（93 遍 + 7 primary + 链接行）；verify——计数锁 86→93、新设 EMODELALL 族合读面并回指 198 处 $EMODEL 取材、SZ216 销 EditorModel 豁免（余 4 件）；DiagCoverage editor 模块认领补 7 件（DC181 复跑 OK）；tree-sync 名单补 7 件。按名登记面（SlashCmds 种子键登记、xsel 声明登记）锚核心文件不变、口径未动。

### 编辑器视图道（已收口，接管线收口笔）

- 拆分图：4493 行 → 4 件——主视图 1721 + BlockRow 1117（块行族）/ Header 945（页眉）/ Menus 740（浮层 extension）；访问级放宽 13 处（道提交 c8263cc6 登记）。
- 前协调线遗留定性：build 接线半成品——3 新件已登记全部遍次列表与专属 primary 遍、链接行，但三遍内自家 primary 在列表行重复登记（swift-frontend duplicate input，真类型检实证判红）；接管线定点修复（各遍内列表行摘自家件、primary 恰一），全文件在 build 内出现计数恒 96。
- 协调者收口：build 接线 3 件（96 遍 + 3 primary + 链接行）；verify——计数锁 41 处 + TS95-7 python 计数 93→96、新设 EVIEWALL 族合读面（拼接序改旧单文件声明序：BlockRow/View/Header/Menus，跨段取段锚按旧序成立）并回指 249 处 $EVIEW 取材、SZ216 销 EditorView 豁免（余 3 件）；DiagCoverage editor 模块认领补 3 件；tree-sync 名单（push_small.py）补 3 件。
- 全量 verify 红账定点修复 18 条（tree 全量三轮实跑）：J14-6/J20-13/EB63-9（slashLayer、blockMenuLayer 访问级放宽锚改判）、F29-1（HDR29 改指 Header 文件内取段）、DT36-1（字面普查文件随 capsuleHeight 迁 Header 改指）、DT36-6（HDR36 改 Header+View 拼接取段）、SF116-3（slashHlText 出口改读 Menus、capsuleHeight 段改读 Header）、TM85（EVIEWALL 拼接序修复后段界复原）、EB63-4（linkTokenLen 放宽锚改判，EditorModel 道遗留）、UR155-2/UR155-4/RC158-3/RC158-4（字面文件名取材改指 $EMODELALL，EditorModel 道遗留）、RC158-3（deriveAfterSel 放宽锚改判）、BG164-5（setBgImage 具名集随两道拆分改判 {ScenariosSnapshot/Model/ModelHistory/EditorView} + 文件集排序钉 LC_ALL=C 防 locale 漂移）、GS96-2（export.o 计数面收紧为 "$OUT/export.o"，drag_export.o 不再误计）。
- 验证账：合并树类型检 EditorView 族 4/4 遍 rc=0（tree，build 同款参数）；tree 全量 verify 973 ✓、红仅产物基线 6 条（本检出无构建产物：ipa/Assets.car/开屏 json×2/语言包/SG49-4 样本，待下一组版新构建自解，与本批无关）。

### 库道（已收口，接管线收口笔）

- 拆分图：4365 行 → 6 件——核心 1643（状态/账本/启动判定）+ Load 605 / Deletion 453 / Persist 571 / Backup 511 / Links 637（extension 分册）；纯搬移（道提交 7663b2c0）。
- 接管定性：收口接线已成但构建接线带一处真缺陷——5 件克隆遍的 primary 误指 MomentPersistedLedger.swift（两行式 `-primary-file` 续行），新文件无一真正作 primary（DT46-6 集合对账 python 因此取 None 崩红、链接面将现重复符号/缺对象）；已定点修复：五遍 primary 改回各自文件同行式、本遍尾行摘自家件、MomentPersistedLedger 复位普通列表行；全 103 遍 primary 同行式恰一（SZ216-2 口径复核合）。
- 协调者收口：build 接线 5 件（101 遍 + 5 primary + 链接行）；verify——计数锁 41 处 + TS95-7 python 计数 96→101、新设 LIBALL 族合读面（拼接序 = 旧单文件声明序：核心/Load/Deletion/Persist/Backup/Links）并回指 169 处、SZ216 销 Library 豁免（余 2 件）；DiagCoverage library 模块认领补 5 件；tree-sync 名单补 5 件。
- 全量 verify 红账定点修复 11 条（tree 全量两轮实跑）：R13-6/R13-14/R19-4/SR75-2/LW117/SD187-4/T15-1（reload/launchDone/armWatchdog/cancelWatchdog/reloadStaged/memosVersion 随分册放宽 internal/private(set) 退位，段锚与字面随放宽形态改判，判据不变）、SD141-6（段源随 softRemove 迁 MomentLibraryDeletion.swift 改指，段内 flushNow ×3 与先后判据实测合）、RB151-2（普查根原以 argv[1] 派生——改指 $LIBALL 后其为 /tmp 合读面、dirname 失真误扫临时目录，改以 $RBV 派生 App 目录，普查面不变）、I5（timing 赋值豁免随迁 MomentLibraryLoad.swift、「此刻备份_」前缀豁免随迁 MomentLibraryBackup.swift，口径不变、互不迁对方那面）、DT46-6（构建 primary 修复后集合对账复绿）。
- 验证账：合并树类型检 Library 族 6/6 遍 rc=0（tree，build 同款参数；五遍修复后以正确 primary 复跑同绿）；tree 全量 verify 973 ✓、红仅产物基线 6 条（本检出无构建产物，待下一组版新构建自解）。

## 三、体量上限改判 2500 → 1000（用户 2026-12-02 裁定，协调者先行落锁）

- 改判内容：SZ216_LIMIT 2500 → 1000；改判时点全部 >1000 行文件共 30 件重新入豁免清单（上限 = 改判时行数、只减不增、增长即红；拆至 ≤1000 必须销豁免，stale/消失同旧口径判红）。此前已在 2500 限下销豁免的桥 UITest/Scenarios、编辑器模型/视图、库五件核心因仍 >1000 重新入册，旧销账沿革保留不作废。
- 入册清单（行数降序）：MomentHome 4140、MomentMediaDecode 2842、MomentBridgeTools 2432、MomentSettings 1988、MomentBridgeScenariosWrite 1988、MomentBridgeUITest 1971、MomentBridgeScenarios 1931、MomentBridgeUITestImage 1726、MomentEditorView 1721、MomentBridgeScenariosSnapshot 1664、MomentLibrary 1643、MomentBridgeUITestMath 1621、MomentBridgeUITestSettings 1612、MomentBlockViews 1544、MomentBridgeUITestCover 1464、MomentEditorTransition 1433、MomentBridgeUITestChrome 1429、MomentBridgeUITestEditor 1427、MomentImageViews 1420、MomentBridge 1384、MomentBridgeUITestHome 1286、MomentBridgeUITestBlocks 1276、MomentEditorText 1248、MomentMdViews 1165、MomentEditorModel 1164、MomentBridgeScenariosPerf 1133、MomentEditorBlockRow 1117、MomentBridgeScenariosRead 1087、MomentBridgeOps 1085、MomentApp 1034。
- 验证账（tree 抽组单跑）：正例现行树 SZ216-1/SZ216-2 全绿；负对照四例恰红——造 1001 行新文件 → `>limit1000`；豁免件 MomentHome 加一行 → `>cap4140`；豁免件 MomentApp 截至 1000 行 → `stale-exempt`；删豁免件 MomentApp → `exempt-missing`。
- 续拆队列（多道并行、只拆不接线，协调者按到序串行收口：合并 → build 接线 → verify 回指 → SZ216 销账/压上限 → tree 全量 verify → 推送）：
  - A 道 split/godfile-home：MomentHome 4140。
  - B 道 split/godfile-media-bridge：MomentMediaDecode 2842、MomentBridgeTools 2432。
  - C 道 split/godfile-settings-scenwrite：MomentSettings 1988、MomentBridgeScenariosWrite 1988。
  - D 道 split/godfile-round2-bridge：MomentBridgeUITest 1971、MomentBridgeScenarios 1931、MomentBridgeUITestImage 1726。
  - E 道 split/godfile-round2-editor：MomentEditorView 1721、MomentLibrary 1643、MomentBlockViews 1544。
  - F 道 split/godfile-round2-tail：其余 19 件（ScenariosSnapshot 1664、UITestMath 1621、UITestSettings 1612、UITestCover 1464、EditorTransition 1433、UITestChrome 1429、UITestEditor 1427、ImageViews 1420、Bridge 1384、UITestHome 1286、UITestBlocks 1276、EditorText 1248、MdViews 1165、EditorModel 1164、ScenariosPerf 1133、EditorBlockRow 1117、ScenariosRead 1087、BridgeOps 1085、App 1034）。
  - 原 split/godfile-misc 备分支（四件部分拆分）由 B/C 两道 supersede，不再合入。

（各道收口逐件续记于下。）

### A 道·首页（已收口，协调续班收口笔）

- 拆分图：4140 行 → 6 件——主体 892（ListView 本体）+ Derive 919（MemoItem 首页派生）/ Grid 994（ListView 网格扩展）/ ListRows 835（ListView 行扩展 + 行视图）/ Scroll 326（滚动探针/页眉数学/偏移消毒）/ Avatar 208（恐龙/头像/通知名）；纯搬移 + 37 处 private→internal 放宽（分道提交 61db4246，逐处登记于分道交账）。
- 协调者收口：build 接线 5 件（106 遍 + 5 primary + 链接行；克隆遍 primary 一度被「摘自家件」误伤成空行式、已定点修复为同行式，SZ216-2 全遍恰一复核合）；verify——新设 HOMEALL 族合读面（拼接序 = 旧单文件声明序：Derive/Avatar/Scroll/主体/ListRows/Grid）、$HOMEF 取材面全量改指 190 处（PS215 已绿组入参还原不动）、计数锁 41 处 + TS95 python 遍数计数 101→106、SZ216 销 Home 豁免（4140 条目摘除）；DiagCoverage home 模块认领补 5 件；tree-sync 名单（push_small.py）补 5 件。
- 全量 verify 红账定点改判 17 处（tree 全量三轮实跑：82 红 → 19 红 → 7 红 → 收口）：放宽锚 17 处随 37 放宽改形——函数锚 9（groupHeader/resignSearch/createAndOpen/openMemo/memoRow/activateSearch/listRowView/shownInSublist/syncHomeSize）、属性锚 5（searchFocused/gridHome/emptyRow/newCardRow/undoToast）、F30 census 锚 3（resignSearch/createAndOpen/openMemo 段界）；判据意图不变、锁值不变。
- 验证账：合并树 Home 族 primary 真类型检 9/9 零 error（tree，build 同款参数，含首页族旧三件顺带复检）；tree 全量 verify 973 ✓、红仅产物基线 6 条（ipa/Assets.car/开屏矢量 ×2/语言包/SG49-4，本检出无构建产物、待下一组版新构建自解）——与库道收口同线。

### C 道：设置族 + 桥写景族（收口 2026-12-02，集成 @ 0f87babe）

- 拆分图：MomentSettings 1988 行 → 5 件——核心 777（设置原子/SettingsView/导航）+ Backup 602（BackupView）/ Weather 395（WeatherView）/ Gestures 127（GesturesView）/ Language 115（LanguageView）；MomentBridgeScenariosWrite 1988 行 → 4 件——核心 705（GC 锚）+ Delete 722 / Recycle 317 / Drag 271；纯搬移、零放宽（分道提交 1a523ca7）。
- 协调者收口：build 接线 7 件（113 遍 + 7 primary + 链接行）；verify——BSCENALL 写族合读面扩 3 件（旧声明序）、计数锁 41 处 + TS95 遍数 106→113、i18n 普查 FILE_EXEMPT 随迁 Write 三分册、新建设族合读面 SETALL（核心/备份/天气/手势/语言，旧单文件声明序）且原直读 SETVIEWS 的断言面 84 处统一改读 SETALL（照 LIBALL 先例）、SA78-1 调用点文件名单扩设置四分册（总量恒 9）、SZ216 销 Settings/ScenariosWrite 两豁免；DiagCoverage 认领 7 件（settings 4 + bridge 3）；tree-sync 名单补 7 件。
- 接线教训（本道实证，沉淀为收口纪律）：各遍「长行」构成并不一致——本族遍的长行以核心文件替位本族 primary 分册（如 EditorModel 族 7 遍、EditorView 族 3 遍），接线若以单一规范长行全量重写会把这 10 遍的核心输入静默摘除（类型检新遍全过、旧遍构建必红，靠 DT46-6 集合对账与逐遍集合审计拦截）。正解 = 以每遍自有长行为基只做新 token 插入/追加；primary 为长行成员时插入锚须备同族前位回退锚（Write 核心遍长行无 Write 本身、回退 Ops 位）。收口后逐遍集合审计：106 旧遍集合 = 原集合 + 新文件集，恰等。
- 验证账：合并树类型检 17/17 零 error（7 新遍 + 长行受影响的 EditorModel/EditorView 族 10 遍复检）；tree 全量 verify 973 ✓、红仅产物基线 6 条——与 A 道收口同线。

### D 道：桥 UITest/Scenarios/UITestImage 核心（收口 2026-12-02，集成 @ 15d969f5）

- 拆分图：MomentBridgeUITest 1971 行 → 核心 526 + Fixture 378 + Driver 662 + DriverRun 431；MomentBridgeScenarios 1931 行 → 核心 699 + Engine 764 + Cleanup 482；MomentBridgeUITestImage 1726 行 → 核心 463 + Gallery 388 + Probes 891；纯搬移 + 放宽 3 处（UITestDriver 的 activeRunId/jobShort/setup 去 private，extension 执行机跨文件调用实证；分道提交 698871e7）。
- 协调者收口：build 接线 7 件（120 遍 + 7 primary + 链接行，长行逐遍自有构成为基、逐遍集合审计恰等）；verify——UITESTALL 扩 5 件（核心后 Fixture/Driver/DriverRun、Image 后 Gallery/Probes，旧声明序）、BSCENALL 扩 2 件（核心后 Engine/Cleanup）、计数锁 41 处 + TS95 113→120、i18n 普查 FILE_EXEMPT 随迁 7 件、SZ216 销 UITest/Scenarios/UITestImage 三豁免（1000 限下二次销账，与 2500 限下首轮销账记录并存）；B25-8 打点普查、B27-8 互斥锁、SF84-4/CE86-3 场景注册面改读 UITESTALL，SB-13 阈值引用文件集随探针迁 Probes 改判（判据不变）；DiagCoverage 认领 7 件；tree-sync 名单补 7 件。
- 验证账：合并树 7 件新遍 primary 真类型检零 error（tree，build 同款参数）；tree 全量 verify 两轮（首轮 5 条内容红定点改判后）973 ✓、红仅产物基线 6 条——与 A/C 道收口同线。

### B 道：媒体解码族 + 桥工具族（收口 2026-12-02，集成 @ 7bd81cb4）

- 拆分图：MomentMediaDecode 2842 行 → 8 件——核心 524 + Pin 363（会话驻留）/ Bg 299（背景派生）/ Generation 176（失效世代）/ Prefetch 361（预热）/ Avatar 77（头像）/ ThumbStore 338（派生盘）/ ImageLoader 763（加载承载）；MomentBridgeTools 2432 行 → 6 件——分发器（核心）702 + ReadTools 409 / WriteSupport 453 / EditorTools 326 / WriteTools 431 / SettingsTools 134；纯搬移，MediaDecode 族 19 行 private 放宽（跨文件引用成员 + 两 Box 类型）、BridgeTools 族零放宽（分道提交 99c95eb5）。
- 协调者收口：build 接线 12 件（132 遍 + 12 primary + 链接行，长行逐遍自有构成为基、逐遍集合审计恰等）；verify——新建 MDECALL/BTOOLSALL 族合读面（原直读 MDEC/BTOOLS 的断言面统一改读）、计数锁 41 处 + TS95 120→132、SZ216 销 MediaDecode/BridgeTools 两豁免；DiagCoverage 认领 12 件（media 7 + bridge 5）；tree-sync 名单补桥工具 5 件（MediaDecode 族核心不在名单口径内、分册同例不入）。
- 红账定点改判（四轮实跑收口）：PF118 decodeInFlight 声明锚随放宽去 private（恰一不变）；IT134 取材改媒体族合读；I5 failNote 豁免文件集随 ImageLoader 本体迁出扩两件；MDECALL 拼接序定为各册旧单文件起始跨度序（各分册自旧单文件多区切出、整文件旧序不可整册复现——SF84 长段 [enum MediaDecode → 块内动图承载，内含 Prefetch 的 store] 与 IT134 disk 段 [diskImage → 核心段注记] 的跨册锚对不可同序两立，disk 段尾锚改指 Prefetch 册内下一类型注记「预取完成计数」（diskImage 为该 extension 末位成员、段界等价）、thumb 段改尾册直读至面尾，判据不变逐处留账于检查注记。
- 任务书对账两件：modulemap 路径口径——build 接线未动 FFI modulemap 路径（$IOSDIR/bindings/moment_ffiFFI.modulemap）、verify 无该面断言、合并树 12 遍类型检以现行路径全过，核查无漂移、无改判；BridgeReadTools 头注——与同族五册头注同式（拆分来源 + 分发器留在原文件），与合并树实况核对相符、无改判。
- 验证账：合并树 12 件新遍 primary 真类型检零 error（tree，build 同款参数）；tree 全量 verify 四轮（内容红 3 → 1 → 1 定点改判后）973 ✓、红仅产物基线 6 条——与 A/C/D 道收口同线。

### 二次拆分·分道 E（编辑器视图主视图/库主文件/块视图，分支 split/godfile-round2-editor，只拆不接线，待协调者收口）

- 背景：上限改判 1000 行后，第一轮已拆子文件仍 >1000 的三件归本道二次拆分。基线 = main 1cc77913。
- 块视图：MomentBlockViews 1544 → 3 件——余部 468（ListBlockView/画廊族/MusicPillView）+ MomentCardBlockView.swift 473（CardBlockView）+ MomentAttachmentBlocks.swift 616（ShareState/shareAttachmentFile/AttachmentRow/AttachmentBlockView/ImgTextBlockView）。整类型搬移，访问级零变更；行多重集对账差异仅 2 件新文件头。
- 库：MomentLibrary 1643 → 3 件——核心 886（Library 门面：启动判定/只读/看门狗/救援）+ MomentLibraryTypes.swift 404（BlockState/MemoItem/BootMode）+ MomentLibrarySeed.swift 368（种子标记/种子集/指南刷新静态面，extension Library）。访问级零变更；多重集差异仅核心文件头改写、2 件新文件头与 extension 包裹行。注：种子段含 static let——「extension 不得含存储属性」不适用于 static 存储属性，本机 swift-frontend 秒级实证 + tree primary 真编译双证通过。
- 编辑器视图：MomentEditorView 1721 → 3 件——主视图 759（存储面/init/body）+ MomentEditorViewPanels.swift 552（bgSheet/menuPanel/exportPanel/shareExported/exportChoice/menuItem，extension）+ MomentEditorViewContent.swift 431（contentArea/updateScrollY/scrollProbe/bandTriggerProbe/focusHotZone/backlinksSection/blockColumn/syncWide/wideColumns/twoPaneRow，extension）。多重集差异恰 22 处访问级放宽 + 文件头/包裹行。放宽逐处登记：① 迁出声明 private→internal 15 处（Panels：bgSheet、menuPanel、exportPanel、shareExported、exportChoice；Content：contentArea、updateScrollY、scrollProbe、bandTriggerProbe、focusHotZone、backlinksSection、blockColumn、syncWide、wideColumns、twoPaneRow）；② 主视图字体变量 private→internal 7 处（f22、f19、f17、f34、f18、f9、f15——迁出段引用实测：f15×6、f34×2、f17/f18/f19/f22/f9 各 1）。fontHub/langStore/dismiss/reduceMotion 迁出段零引用、保持 private 不动。
- 验证账：tree 真类型检（build-app2.sh 同款参数、独立 worktree /tmp/godfile-e-check、每遍 primary 恰一）9/9 遍 rc=0、零 error——3 件改后原文件 + 6 件新文件逐个 primary 真编译；仅存量 warning（onChange deprecated 等，与本批无关）。
- 待协调者收口：build-app2.sh 接线 6 新件（MomentCardBlockView/MomentAttachmentBlocks/MomentLibraryTypes/MomentLibrarySeed/MomentEditorViewPanels/MomentEditorViewContent）、verify 合读面回指（EVIEWALL/LIBALL 拼接序需并入新件：EVIEW 序建议 View/Panels/Content 接原声明序；LIBALL 序建议 Types/Library/Seed 按旧单文件序 = Types 段（原 12–408）→ 核心（原 410–1284）→ Seed（原 1285–1642），与 Load/Deletion/Persist/Backup/Links 的相对序由协调者按 LIBALL 现行定义对齐）、SZ216 豁免销账 3 件（EditorView/Library/BlockViews 均 ≤1000 达标）、DiagCoverage 认领 6 件、tree-sync 名单补 6 件。

### E 道收口（协调者，2026-12-02，集成 @ abf92149）

- 协调者收口：build 接线 6 件（138 遍 + 6 primary + 链接行，长行逐遍自有构成为基、逐遍集合审计恰等）；verify——EVIEWALL 接 Panels/Content（主视图后、旧声明序）、LIBALL 拼接序改判 Types/核心/Seed 在前（旧单文件序 12–408/410–1284/1285–1642、五件 extension 分片相对序不变）、新建 BVIEWSALL 块视图族合读面（余部/CardBlockView/附件族）且原直读 BVIEWS 的断言面统一改读、计数锁 41 处 + TS95 132→138、SZ216 销 EditorView/Library/BlockViews 三豁免（EditorView/Library 为 1000 限下二次销账）；DiagCoverage 认领 6 件（editor 4 + library 2）；tree-sync 名单补 6 件。报告合并冲突一处（双方尾部追加）已按两侧全保留解（分道 E 账段移至 B 道收口段后）。
- 红账定点改判（两轮实跑收口）：放宽锚 3 处随 22 放宽改形（T17-11 wideColumns/twoPaneRow、S23-8 menuPanel/shareExported、SB-19 updateScrollY 段锚去 private 形态，判据不变）；DT36-6 HDR36 取段扩 EditorView 两 extension 分册；FW94 附件段取材随 AttachmentRow 迁 MomentAttachmentBlocks.swift；EO153 取材改块视图族合读；BG164-5 setBgImage 文件集随 bgSheet 迁 Panels 扩五件；I5 豁免两件随迁（PLATFORM_NAMES 扩 MomentCardBlockView.swift、种子声明段归类文件集扩 MomentLibrarySeed.swift），口径不变逐处留账。
- 验证账：合并树 6 件新遍 primary 真类型检零 error（tree，build 同款参数）；tree 全量 verify 两轮（首轮 8 条内容红定点改判后）973 ✓、红仅产物基线 6 条——与 A/C/D/B 道收口同线。

### F 道收口（协调者，2026-12-02，集成 @ integrate/godfile-f-close → main）

- 分道账（split/godfile-round2-tail @ 710cc773，4 笔）：19 件尾批全拆、42 件产物逐件类型检零 error、放宽 39 处已登记。协调者合并（ed4dec5a，39 files）：BlockViews 与 E 道双拆冲突按预案以先入的 E 版为准（余部 468 + CardBlockView 473 + AttachmentBlocks 616），F 版该件整件弃用（F 核心回退为 E 版 468 行、F 分册 MomentBlockViewsAttach/MomentBlockViewsCards 不入），决定在此记账；F 其余 18 件正常合入、新分册 21 件。
- 构成差一件（如实记账）：F 的 19 件含 BlockViews 而不含 EditorModel——队列原列 EditorModel 而非 BlockViews；EditorModel 1164 行未拆、豁免一度保留，其后由并行「豁免清零道」（split/godfile-editormodel-core @ 905eddcb）拆分（SlashCmds 分册）并入同一合并树，SZ216 豁免至此清零。
- 协调者收口：build 接线 21 件（159 遍 + 21 primary + 链接行；逐遍集合审计恰等——旧遍 = 原集合 + 21 新件、新遍 = 全集；接线后并行道再 +1 遍至 160）；verify 回指四轮收口——计数锁 41 处与 TS95 至 159（其后并行道至 160）、UITESTALL 扩 11 件/BSCENALL 扩 3 件、新建六族合读面（BRIDGEALL/BOPSALL/ETEXTALL/MDVIEWSALL/IMGVALL/TRANSALL）且原直读五变量（BRIDGE/BOPS/ETEXT/MDVIEWS/IMGV）的断言面统一改读、$TRANS 改指 TRANSALL、EVIEWALL 接 BlockRowDrag；i18n FILE_EXEMPT 随迁桥分册 12 件；SZ216 销 18 豁免；DiagCoverage 认领 21 件；tree-sync 名单补 18 件（MemoBackground/MdBlockViews/EditorTextCoordinator 三件所属核心不在名单口径、分册同例不入）。
- 红账定点改判（判据全不变、逐处留账）：GS103-2/GS107-2 的 .o 计数改锚 "$OUT/<name>.o"（bridge_scenarios_lang/md_blockviews 子串污染，与 C 道 GS93-2 同型）；BR115/BR126/BR152 场景段尾锚改判下个场景枚举（bridgeStep 迁 SettingsRoutes extension、段界须跨 BridgeUITestTools）；SW161-3 取段改指 Routes 文件；B38-3/LA165-2 段锚、J14-12/R21/S23-2/EB63-7/U68-4 段锚与 has 腿随 F 登记放宽（setState/stopHeartbeat/drag 四入口/liftFaceRadius/rowDragOffset/rowBackground/dragShift）去 private 形态；GS113-2/SB-8/SB-14/开屏降级面/CH124-1 取材随开屏族迁 MomentSplash.swift；BG74-2 豁免窗随 degraded 迁 Splash；DM45-1 开屏艺术字面腿改读 Splash 文件（合计口径不变）；TS95-2 宿主 sink 改三文件合计；合并树补指 I5 的 SlashCmds kw/模板豁免随迁并行道分册。
- 教训沉淀（F 道交账）：机械切分收尾行（闭括号）须单独核对——三件切口曾少切尾行、靠真类型检拦截；集成侧同型教训：大文件回指禁用脚本整文件读-改-写回（本班一轮曾致 verify 文件截断，靠 git 恢复后改外科编辑重落）、计数锁存在 $SH 形态与直读 build 文件形态两类、改判须两类同查（本班曾一类漏改 + 一类多进一位，靠全量 verify 集合红账拦截）。
- 验证账：合并树 21 件新遍 + 并行道 1 件新遍 primary 真类型检零 error（Swift 工具链、build 同款参数）；全量 verify 四轮收口（首轮 84 条内容红 → 逐轮定点改判）终局 973 ✓、红仅产物基线 6 条。F 道与豁免清零道合并树一并入 main @ 0d5989fe。

## 总账（第二轮拆分集成收口，2026-12-02）

- 六道全收口入 main：A 首页（585b5383）、C 设置+桥写景（d63c01bc）、D 桥核心二轮（a048de09）、B 媒体+桥工具（5375fcab）、E 编辑器+库+块视图（2781a4f1）、F 尾批 18 件 + 豁免清零道 EditorModel（0d5989fe）。SZ216 豁免自 30 件逐道销账至清零，单文件 1000 行上限自此无豁免执行。
- 每道收口形态同式：隔离合并 → build 接线（primary 同行式、逐遍集合审计恰等、SZ216-2 恰一）→ verify 回指（族合读面/计数锁/放宽锚改判、判据不变逐处留账）→ SZ216 销账 → DiagCoverage 认领 + tree-sync 名单 → 合并树逐件 primary 真类型检 → 全量 verify 973 ✓ 红仅产物基线 6。
