# 上帝文件第二轮拆分与体量锁

状态：证据（上帝文件第二轮拆分记录：在途——体量锁已落、逐文件拆分分道并行中，逐件销账补记于此；现行口径以总索引 docs/DOCS.md 分级为准）
适用端：iOS
最近核对：2026-12-02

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

### 二次拆分·分道 E（编辑器视图主视图/库主文件/块视图，分支 split/godfile-round2-editor，只拆不接线，待协调者收口）

- 背景：上限改判 1000 行后，第一轮已拆子文件仍 >1000 的三件归本道二次拆分。基线 = main 1cc77913。
- 块视图：MomentBlockViews 1544 → 3 件——余部 468（ListBlockView/画廊族/MusicPillView）+ MomentCardBlockView.swift 473（CardBlockView）+ MomentAttachmentBlocks.swift 616（ShareState/shareAttachmentFile/AttachmentRow/AttachmentBlockView/ImgTextBlockView）。整类型搬移，访问级零变更；行多重集对账差异仅 2 件新文件头。
- 库：MomentLibrary 1643 → 3 件——核心 886（Library 门面：启动判定/只读/看门狗/救援）+ MomentLibraryTypes.swift 404（BlockState/MemoItem/BootMode）+ MomentLibrarySeed.swift 368（种子标记/种子集/指南刷新静态面，extension Library）。访问级零变更；多重集差异仅核心文件头改写、2 件新文件头与 extension 包裹行。注：种子段含 static let——「extension 不得含存储属性」不适用于 static 存储属性，本机 swift-frontend 秒级实证 + tree primary 真编译双证通过。
- 编辑器视图：MomentEditorView 1721 → 3 件——主视图 759（存储面/init/body）+ MomentEditorViewPanels.swift 552（bgSheet/menuPanel/exportPanel/shareExported/exportChoice/menuItem，extension）+ MomentEditorViewContent.swift 431（contentArea/updateScrollY/scrollProbe/bandTriggerProbe/focusHotZone/backlinksSection/blockColumn/syncWide/wideColumns/twoPaneRow，extension）。多重集差异恰 22 处访问级放宽 + 文件头/包裹行。放宽逐处登记：① 迁出声明 private→internal 15 处（Panels：bgSheet、menuPanel、exportPanel、shareExported、exportChoice；Content：contentArea、updateScrollY、scrollProbe、bandTriggerProbe、focusHotZone、backlinksSection、blockColumn、syncWide、wideColumns、twoPaneRow）；② 主视图字体变量 private→internal 7 处（f22、f19、f17、f34、f18、f9、f15——迁出段引用实测：f15×6、f34×2、f17/f18/f19/f22/f9 各 1）。fontHub/langStore/dismiss/reduceMotion 迁出段零引用、保持 private 不动。
- 验证账：tree 真类型检（build-app2.sh 同款参数、独立 worktree /tmp/godfile-e-check、每遍 primary 恰一）9/9 遍 rc=0、零 error——3 件改后原文件 + 6 件新文件逐个 primary 真编译；仅存量 warning（onChange deprecated 等，与本批无关）。
- 待协调者收口：build-app2.sh 接线 6 新件（MomentCardBlockView/MomentAttachmentBlocks/MomentLibraryTypes/MomentLibrarySeed/MomentEditorViewPanels/MomentEditorViewContent）、verify 合读面回指（EVIEWALL/LIBALL 拼接序需并入新件：EVIEW 序建议 View/Panels/Content 接原声明序；LIBALL 序建议 Types/Library/Seed 按旧单文件序 = Types 段（原 12–408）→ 核心（原 410–1284）→ Seed（原 1285–1642），与 Load/Deletion/Persist/Backup/Links 的相对序由协调者按 LIBALL 现行定义对齐）、SZ216 豁免销账 3 件（EditorView/Library/BlockViews 均 ≤1000 达标）、DiagCoverage 认领 6 件、tree-sync 名单补 6 件。

（余二道收口逐件续记于下。）
