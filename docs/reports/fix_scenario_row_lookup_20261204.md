# fix_scenario_row_lookup — 桥场景行查找折叠口径补齐（多选两景折叠盲区根治）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

日期：2026-12-04。触发：0.9.109 装机桥验（verify_0.9.109_install_20261203 续段）——multiselect_export 连跑 2 次同点红、multiselect_delete 未跑（同一步骤依赖、预期同红）。用户 2026-12-04 09:57 令「那就加上」。
基点：release/0.9.109 @ 87ca0a7a；本线分支 fix/scenario-row-lookup-20261204。

## 一、证据与定因（分级）

- **proven（桥验实跑）**：multiselect_export 两跑皆红于同一步 `row_entry_found actual=missing`、`multi_count=1≠2`；夹具 B 的行动作成功（multi_active/row_b_selected 绿）、夹具 A 的 home.row 条目不在注册表。两跑夹具前后库哈希一致、已自清。
- **proven（读码闭合）**：失败链四环——① 首页子列折叠规则单点 `HomeRows.fold`（MomentHomeRows.swift）：子列 >2 且未展开 ⇒ 只呈现首卡（shown=1），余者被折去；② 呈现行集 `HomeRows.cardRows` 与注册对账 `syncRowRegistry`（MomentHomeListRows.swift）同源，注册表只含呈现行——被折去的行**按设计**不在册；③ 两夹具同落今日文子列：B 占首位入册、A 落第二位被折去（与「基线 9 篇仅 6 行在册」互证）；④ 场景步以 `surfaceInvoke("home.row", …)` 直调（BridgeScenarios.surfaceInvoke，条目不在册回 false），按「行必在册」的旧口径查找，步内断言如实判红。
- **定性**：多选功能本体无回退（用户当日真机手用正常、B 行进多选并勾选成功为旁证）；缺陷在**场景行查找口径**——它假设「库内备忘 ⇒ 行必在册」，与折叠呈现真值脱钩。109 桥验分级中的场景层定因成立，本线按此落码。

## 二、修法（根治三件，无场景内硬编码跳过）

1. **展开/收起单点**（MomentHomeListRows.swift）：新增 `ListView.expandSublist(key:)` / `collapseSublist(key:)`——`nav.expandedKeys` 写入 + Diag「APP row expand/collapse tap」记行只此一份；原四处同体闭包（列表展开/收起提示 MomentHomeListRows、网格展开/收起钮 MomentHomeGrid）全部改走单点，`expandedKeys.insert/remove` 裸写全仓清零（SR229-1 负对照锁）。
2. **注册对账扩面**（MomentHomeListRows.swift + MomentHome.swift）：`syncRowRegistry` 在同一对账点兼管折叠子列面——按与 cardRows 同派生同规则（`HomeRows.fold` 单点）算出折叠子列集 `foldedSublists`，为每个折叠子列注册 `home.sublist` 面（instance = 子列键；动作 `expand` 与手指点按同出 expandSublist 单点；状态 `hiddenIds` = 被折去 id 序、`expanded`），集外注销、离场（clearRowRegistry）全清；owner 存 RowRegistryStore.sublistOwners。对账触发签名 `rowSyncSignature` 同步扩折叠集分量——隐藏集一变（新篇落入折叠位/隐藏篇被删，呈现行集本身不变时）也触发对账，子列面 hidden 集不吃陈旧值。呈现/渲染真值零变化（本面只读派生、不入呈现行集）。
3. **场景行查找折叠感知口径**（MomentBridgeScenariosCleanup.swift）：新增 `BridgeScenarios.surfaceInvokeRow(s)`——行在册直达；不在册且属某折叠子列 hidden 集时，经该子列 home.sublist 的 expand 动作走 app 展开单点（Diag 增 `SCENARIO rowlookup expand memo= key=` 对账行），再以 ctx.poll（100ms 一轮、3s 上限）待行入册后调动作；既不在册又不属任何折叠子列（搜索过滤在位等）如实失败并记 `SCENARIO rowlookup missing`（error），展开后超时记 `SCENARIO rowlookup timeout`（error）——不假成功、无跳过分支。multiselect_export 第 2 步、multiselect_delete 第 2/4 步全部行调用改走此口径（两文件内 surfaceInvoke 直调 home.row 零残留，SR229-3 负对照锁）；各步原有断言集与判读一字未动。

新面/新行同步登记诊断普查（MomentDiagCoverage.swift）：home 模块 surfaces 增 home.sublist、readout 增 home.sublist#hiddenIds / #expanded、anchors/decision 增「APP row expand tap」；bridge 模块 anchors 增「SCENARIO rowlookup」。本线不新增 Swift 文件（构建遍数不变）、不新增桥工具（46 件清单不变）。

## 三、同族普查（按行注册表定位的面逐个核）

| 面 | 定位方式 | 折叠盲区 | 处置 |
|---|---|---|---|
| multiselect_export / multiselect_delete | surfaceInvoke 直查 home.row | **有**（本线实证） | 已改 surfaceInvokeRow(s) |
| SI 搜索景（home_scroll_perf 内 search 段 + PerfSeed 增量段） | 直读 Library 搜索索引/候选集，不经注册表 | 无 | 不动，列账 |
| drag_trace_review | Diag DRAG 行解析（BridgeDragTraceParser） | 无 | 不动 |
| drag_semantic_reorder | 块序库镜像回读 + 编辑器在席面 | 无（不查 home.row） | 不动 |
| home_scroll_perf（其余段） | 等 Diag「APP home rows sync」行 + home.view 状态 | 无（集级口径、非逐行定位） | 不动 |
| language_roundtrip | Diag 行等待 + home.view 状态读 | 无 | 不动 |
| delete_restore / delete_burst / recycle_bin / attachment_gc 等写景 | 库级工具面 + fixtureGuard（夹具登记集，非行注册表） | 无 | 不动 |
| bg_apply_instant 等 Snapshot 族 | editor.background 面（编辑器由景自开） | 无（非首页行面） | 不动 |
| uitest 驱动 home_row_delete_sync 步（非场景、属驱动探针） | 直查 home.row 并以「在册」为断言本体 | 其语义即注册行为探针，缺册判红是设计 | 不动，列账 |

普查方法：全场景文件 grep `UITestRegistry` / `surfaceInvoke(` / `surfaceState(`——除上表多选两景与 Snapshot 的 editor.background 外无其它命中。

## 四、验证账（定向；全量归合流批）

- **真类型检**：改动 7 件 Swift（MomentHome / MomentHomeListRows / MomentHomeGrid / MomentBridgeScenariosCleanup / MomentBridgeScenariosWrite / MomentBridgeScenariosWriteDelete / MomentDiagCoverage）以 build-app2.sh 原命令块逐个 primary 真编译（本机兜底，参数不降格）——**全零 error、.o 产出**；swiftc -parse 全过。
- **新锁 [229] SR229**（0.9.111 合流定号：基点自编 [223] 与 SH223/PV228 撞号、重排 [229]）（verify_ios.d/11 段，python 机制对账）：SR229-1 展开单点（定义恰一/记行在定义内/四消费面全走单点/裸写清零）、SR229-2 子列面（构造单点/同点对账/签名覆盖折叠集/折叠派生只走 HomeRows.fold、无第二份 >2 规则）、SR229-3 场景口径（helper 定义/三决策记行齐/两景迁移计数/直调零残留/失败路 done(false) 在位）、SR229-4 普查登记双向在册。修复树全过；**负对照**：同一检查对未修复基线（release/0.9.109 原树）四子项全红。
- **静态段全量**：本机 `verify_ios_static.sh` **STATIC ALL PASS**（含 [181] 诊断普查双向对账、[216] 体量锁、[229] 本组）——零新增红。体量：MomentHomeListRows.swift 991 行（≤1000 锁内）。
- **组号沿革**：[223] 为本线在 109 基点自编（基点最高 [222]）；0.9.110 线已占 SH223/HT224/AF225——0.9.111 合流已重定号 **[229] SR229**，锁值/判据不动。

## 五、四维交代

- **实时性**：展开后行入册由注册对账事件驱动（签名含折叠集分量），场景以 100ms 轮询待收敛、上限 3s；无 TTL/重进依赖。
- **准确性**：子列面 hidden 集每趟对账以现行派生重铸、签名同面覆盖，呈现即当前真值；展开动作与手指同单点同记行，桥/手验读同一 Diag 行对账。
- **完整性**：场景断言集零删改；普查面逐景列账无遗漏（第三节）；夹具清理链与库基线对账沿引擎既有口径未动。
- **可靠性**：失败三路（不在册且非折叠/展开超时/动作缺失）皆确定性回落为步失败 + error 记行，不静默、不假绿；展开为会话级视图态（expandedKeys），不落盘、不污染库数据。

## 六、未竟面（如实登记）

- **装机复跑未执行**：本线落码时点桥面 app_offline（App 挂起、回前台自动重连属设计行为），且修复为 App 内场景代码——**绿色复跑须待首个合入本分支的组版（≥0.9.111）装机后执行**，本线不冒充已绿。109 桥验的两跑红即旧口径基线证据（第一节），本线未对现行装机再跑场景（不干扰 109 桥验线暂存的回收页状态）。
- **复跑规程（装机后按此执行）**：① 桥回读基线（篇数/待删数/libraryHash）；② scenarios_run multiselect_export → 期望全绿，且 Diag 见 `SCENARIO rowlookup expand`（夹具落折叠位时）+ `APP row expand tap <今日组>-txt`；③ scenarios_run multiselect_delete → 全绿（第 4 步恢复后再选同走展开路）；④ 两景 journal 的 pre/post libraryHash 对账一致、夹具零残留，库回基线。
- 全量 verify（组版面）归合流批统一树合并跑一次，本线未抢跑。
