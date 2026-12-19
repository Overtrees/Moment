# persist 前变异残余根治——落盘态账本单点收口

状态：证据（根治落码记录：机制断言全绿、逐文件真类型检零 error，行为面桥场景待随下一批出包装机跑；只作证据回溯，现行口径以总索引 docs/DOCS.md 分级为准）
适用端：iOS
最近核对：2026-12-02
> 结论状态：现行

定位：diagnose_persist_premutation_leak_20261202.md 核实账的收口执行。核实结论：原定性大面积不成立，真实残余三项——S1 写失败分歧驻留、S9/S10 直读面窗内呈报、S11 封面变更对账记行恒不触发。用户 2026-12-02 裁定不采纳降级登记、按数据四维保障与红线做根治。本篇记落码、四维交代与断言账。

## 一、根治形态：落盘态账本（单点收口，不在消费方打补丁）

新文件 `rust/apps/ios/app/MomentPersistedLedger.swift`：`PersistedLedger` 类，值持有每篇**最近一次落盘成功**的 doc 节点序（`[[String: Any]]` 字典序，与 DB 实写形态同源），只出副本（`doc(id:)` 返回字典序、`blocks(id:)` 每次以 `BlockState(node:)` 现建新实例），任何消费方拿不到可变异的共享实例。接口五口：`record(id:doc:)` / `record(item:)` / `align(items:)` / `forget(id:)` / `doc(id:)` / `blocks(id:)`。

记账点全集（Library 单点维护，消费方零记账）：

| 时机 | 记账 | 位置 |
|---|---|---|
| 镜像发布（reload / 导入 / 恢复等全量换镜像） | `align(items:)` 全量重建：入账 = 可见镜像 + 待删重水化项，集外 id 零残留 | `publishMirror` |
| persist 写成功 | `record(id:doc: writtenDoc)`，writtenDoc = 本次实写字典的 doc | `persist` 成功段 |
| 定删提交成功 | `forget(id:)` 摘账，不留残账 | `commitPendingDeletion` 漏斗 |

Library 读口三件（直读面唯一入口）：

- `persistedView(_:)`：标量/raw 取镜像现值（镜像标量恒落盘成功后才变、本身即落盘真值），块换账本块集；账本无此篇（未落过盘的新篇）回退镜像本体——其块即初建态、无分叉源。
- `persistedCoverPair(_:)`：账本节点序经 `MemoItem.coverPair(nodes:names:types:)` 静态探针直算、不建块实例；无账回 nil，调用方回退现行项口径。
- `rollbackToPersisted(id:)`：见 §二 S1。

## 二、三项残余逐项落码

**S1 写失败分歧驻留 → 确定性回滚。** `persist` 三段失败（序列化 / 库未开 / 写入抛错）在原告警（Diag error 行 + ErrBadge + notice，逐字不动、不重复告警）之后统一调 `rollbackToPersisted(id:)`：镜像该篇块集换回账本落盘块 + `touchMemos()` bump + `MEMO persist rollback id=` warn 记行。回滚后内存 == DB，派生与直读面恒呈 DB 真值，分歧不再驻留至下次成功 persist 或重载。编辑器自持的工作副本不在回滚面——其下一次成功 persist 仍以编辑终态覆写镜像，用户输入不因一次写失败被吞（编辑器 `preparedItem()` 现取自身 blocks，与镜像块集是两份实例）。账本无此篇或镜像无此篇（新篇首写失败）无可回滚：记 `MEMO persist rollback skip` warn 行如实区分，不动内存。
连带改判：回滚换块是 memos 内容变更点，`touchMemos()` 写点全集 6→7，verify [15] T15-1 计数同步改判 7→8 并记沿革（与该锁既往改判同口径：新突变点带 bump 同步入集）。

**S9/S10 直读面窗内呈报 → 全经落盘态口。** 五处直读面改读（行为面：编辑防抖窗内对外呈报恒为已落盘态，落盘后随既有失效键收敛）：

| 直读面 | 改法 |
|---|---|
| 首页行对账封面源集（rowsync `syncRowRegistry`） | `library.persistedCoverPair(row.memo) ?? 活 coverPair`（无账回退） |
| 行条目 `coverFileId` 状态闭包（`makeRowEntry`） | 同口径：`library.persistedCoverPair($0) ?? 活 coverPair` |
| 首页卡片派生（`HomeCardDerivations.entry` 未命中重算） | `derivation` 取材改 `library.persistedView(memo)`；缓存键不变（id｜updatedAt｜manifestVersion｜语言｜日键）——旧形态未命中会以未落盘内容按旧 updatedAt 键入缓存、成分歧驻留的一路，本改一并收口 |
| 桥 `notes_list` / `notes_search` 摘要 | `memoSummary(library.persistedView($0))` |
| 桥 `notes_get`（summary / blocks / docHash） | `let item = library.persistedView(rawItem)`；`editorDirty` 段（编辑器活态口径）逐字不动 |

配套：`MemoItem.coverPair` 探针本体提为静态函数 `coverPair(nodes:names:types:)`（MomentHome.swift），实例 `coverPair(names:types:)` 改为以自身块节点序委托——逐值等价、单点实现，账本口与活口共用同一探针。

**S11 coverchg 记行恒不触发 → oldPair 改读账本。** `persist` 成功段旧对改自 `persistedLedger.doc(id:)` 经静态探针计算（变异前落盘快照），新对改自本次实写 `writtenDoc` 节点序——两端同为落盘真值、对账恢复取证能力。账本无此篇（首落盘）回退现行项活块口径（彼时无编辑变异源、两口径同值）。记行形态逐字不变（`MEMO persist coverchg id= <old>-><new>`，仅封面源真变时记一行）。

## 三、数据四维交代

- **实时性**：记账与 persist 同步同拍（成功段内记账、失败段内回滚），无异步补账窗；直读面读到的账本恒为最近一次落盘真值，落盘事件本身即收敛点。回滚同步 bump memosVersion，归组/行索引/搜索命中集经既有版本漏斗即时失效重算，不靠重进页面。
- **准确性**：消费面（首页派生、rowsync 呈报、桥 snippet/docHash）恒呈已落盘真值，未落盘变异不可见——由桥场景三断言在编辑窗内实测（见 §四）。账本只在 FFI 写成功后记账，账面 == DB 实写字典（writtenDoc 取自实写 `it.raw["doc"]`，非二次派生）。
- **完整性**：账本与镜像同生命周期：全量换镜像时 align 全量重建（集外零残留、待删重水化项不漏账），定删 forget 摘除不留孤儿账；回滚只换块集、不动标量/raw/排序，编辑器工作副本不入回滚面（用户输入零丢失面）。
- **可靠性**：写失败有确定性回落（回滚到落盘态）且有 Diag 账（`MEMO persist rollback` / `rollback skip` 两行覆盖回滚/无账两决策）；告警口径与既有 ErrBadge/notice 单点衔接、不双报。账本为值持有 + 只出副本，无新增共享变异面；并发面与 persist 同为 Library 主线程串行语境，无新增竞态。

## 四、断言账

**静态机制锁 verify [215] PS215-1..4**（verify_ios.sh，本线新增组；最终 ALL PASS 清单同步登记 [215]）：锁账本文件形态（值持有五口）、Library 三记账点、三失败路回滚恰 3 处、oldPair 账本优先（活读兜底须居其后）、回滚本体（换块 + bump + 记行）、五处直读面落盘态口、场景注册、诊断覆盖登记。
负对照实测（临时副本摘除，逐项恰红、复原回绿）：

| 摘除 | 结果 |
|---|---|
| 一处失败回滚改名（3→2） | 恰红 `PS215-2 persist rollback sites != 3` |
| oldPair 账本读改名 | 恰红 `PS215-2 oldPair ledger read missing` |
| publishMirror 的 align 改名 | 恰红 `PS215-2 publishMirror align missing` |
| 桥一处 persistedView 摘要回退活读 | 恰红 `PS215-3 bridge list/search persistedView != 2` |

连带改判锁：T15-1 计数 7→8（touchMemos 写点 +1，沿革记于该组注释与 Library memosVersion 文档注释）。

**诊断覆盖（红线第 8 条）**：`MEMO persist rollback` 已登记 MomentDiagCoverage library 条目 anchors + decision 两处；mcp 追加 `diag:MEMO` 与 `scenario:persist_snapshot_isolation` 两 token（DD211 [211] 逐 token 验真）。

**行为面桥场景 `persist_snapshot_isolation`**（MomentBridgeScenarios，write 类、夹具模板、自清理）：编辑器内换图（replaceImage）后、落盘前同同步段断言——活 docHash 已变（变异真实发生）、落盘态读面的 docHash 与首块 fileId 恒为落盘态 A、persistedCoverPair 恒 A；saveNow 落盘后断言读面收敛到新哈希、封面对翻 B、Diag 窗内有 `MEMO persist coverchg id= fidA->fidB` 行（S11 取证恢复的实跑判据）。读面取数走 persistedView + BridgeDocHash 进程内直算（与 notes_get 同口径）——场景层不直引 notesGet 符号（B27-4 正文红线，落码中实测触线后改直算）。本场景随下一批出包装机桥跑判读，本线不单独出包。

**verify 全量对照**：本线改动后 verify_ios.sh 本地跑 977 项绿、红 6 条——全部为基线（改动前同日跑）既有项的子集（ipa 陈旧与产物语言包 2 条待新构建、U4b-4/IMG55-6/TP70-5/GA77-2 4 条为并行线在途改动的矩阵漂移），无新增红；基线红中的 T15-1 经本线改判转绿、DT46-6 转绿。脚本中段 checkpoint 使本地跑在 [187] 处收口，[188] 之后各组以隔离 harness（头部定义 + 组段）单独跑：[211] DD211、[212] FR212、[213] BFE213、[214] SEED214、[215] PS215 全绿（全绿贯通跑随下一批出包冒烟）。连带改判三处（均为新遍/新景/新写点入册的合法变更，已记沿革于各组注释）：构建接线计数锁 70→71（41 处 shell + TS95 python 1 处）、B27-2 场景注册表 19→20、T15-1 计数 7→8。

## 五、类型检账

改动 Swift 文件逐个真类型检（远程构建机，Swift 6.4.2 + iPhoneOS 27.2 SDK，build-app2.sh 同款 COMMON 旗标，每文件以 -primary-file + 全量文件集为次级输入真编译）：MomentPersistedLedger.swift / MomentLibrary.swift / MomentHome.swift / MomentHomePerf.swift / MomentBridgeTools.swift / MomentBridgeScenarios.swift / MomentDiagCoverage.swift —— 7/7 零 error；其后 MomentBridgeScenarios.swift 因 B27-4 改直算再改一轮，复检零 error。build-app2.sh 同步登记新文件（全部 73 个编译块入清单 + 独立 primary 块 + 链接列表 persistedledger.o，bash 语法检过）。

## 六、行为等价账

自动保存时序（0.6s 防抖、preparedItem 现取终态、同步写 DB）、persist 成功路径的内存提交（memos[idx] = it + 重排 + bump）、告警三件（Diag error 行 / ErrBadge / notice 文案与时机）、首页派生缓存键、rowsync 对账签名构成、桥各工具的返回字段与 editorDirty 口径均逐字未动。本线新增的只有：账本记账（成功段尾）、失败段回滚调用、五处直读面的取材口径、oldPair 取数源。成功路径呈现逐值不变；失败路径由「分歧驻留」改判为「回滚收敛」，为本裁的定案行为变更。
