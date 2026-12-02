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

（余四道收口逐件续记于下。）
