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

（待各道交付后补记。）
