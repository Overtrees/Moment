# 外部复核文档逐项验真（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据

对象：用户上传《Moment 上一轮六项问题·逐项读码复核》（基点 HEAD `27c5d86`）。
验真口径：每项回**调用点 → 实现 → 边界**三处读全**现行 main** 代码，不以文档转述为据。
现行 main 尖：`01ab9b5e`（已推进过复核基点；下列行号均为现行 main 实测行号）。
本线只验真、不落码；修复排期等主线汇总后由用户裁。

## 在途线覆盖面（先行登记）

| 在途线 | 与 B-1…B-8 的关系 |
|---|---|
| `feat/backup-streaming-write` | 只改备份**导出写侧**流式化（core 写面 + storage 导出 + Web handle_export）。**未覆盖 B-8**：该分支 `settings.rs:850` 的导入侧 `atts` 克隆仍在；B-1…B-7 亦不触 |
| `fix/sqlite-dualwrite-counter` | 只给对账加计数/可读面（dualwatch），不改 sync_library / reconcile / rpc 任一机制，不覆盖任何一项 |
| `fix/web-search-cache-lru` | 只改 `list.rs` SEARCH_CACHE 淘汰策略；B-6 的结论（内存 contains、不走 FTS）不受影响 |
| `feat/search-index-incremental` | 原生 iOS 搜索索引面，与 B-6 的 Web 断言无关；FTS/storage.search 路径未动 |

## 逐项裁定表

| 编号 | 裁定 | 分级 |
|---|---|---|
| B-1 | **确认存在**（IDB 路 CPU/内存全量、SQLite 路全量，文档表述准确） | proven |
| B-2 | **确认存在**（按复核文档改写后的机制：无附件覆盖校验 + 对账面不含附件） | proven |
| B-3 | **确认存在**（表述收窄版准确：Worker 被回收/终止时在途请求永久挂起且无事件可观测） | proven |
| B-4 | **确认存在，附一处表述修正**（触发面受 normalize_version 戳门控，但失败即永不升戳、每冷启必复现，实际等同长期打不开） | proven |
| B-5 | **确认存在**（事实项：占用页仅重试出口，open_readonly 未接 Web UI） | proven |
| B-6 | **撤回成立**（Web 搜索确不走 storage.search/FTS，复核方自查无误） | proven |
| B-7 | **确认存在**（差集删除无安全闸 + 单向对账放大面均在位） | proven |
| B-8 | **确认存在**（P3；导入侧全量驻留 + 再克隆一份，在途流式线未覆盖） | proven |

---

## B-1　确认存在

调用链逐环在现行 main 坐实：

- `editor/hooks/bridge_wire.rs:51` persist 闭包调 `build_backup(...)`；`:66` `data.set(backup.clone())`——第二次整库克隆。
- `editor/dispatch.rs:46` `build_backup` 内 `let mut backup = data.read().clone();`——第一次整库克隆，其后只改目标一篇。
- `persist.rs:1370`（`sqlite::save_with_mirror`）`serde_json::to_string(backup)`——整库序列化；`persist.rs:1342` `save_sync_rpc` 的 payload **只有 memos_json**。
- `crates/storage/src/lib.rs:1349` `sync_library` 先 `self.memo_hashes()?` 全表取回逐篇 FNV（`memo_hashes` 在 `:1285`，全表 SELECT id_text, memo_json），再逐篇比对。
- IDB 路：`idb.rs:442` `write_delta` 字节面只 put 变更篇（`:471`），但 `:451` 先 `envelope_of(backup)` 整库遍历生成 meta/order（`envelope_of` 在 `:348`，order = 全篇 id 收集），且 `:471` `backup.memos.iter().find(...)` 为 O(n) 扫描。
- 频率：`editor/js/editor.js:1108` `inputSyncTimer = setTimeout(flushInputSync, 80)`——输入停顿 80ms 即触发整链一次。

文档结论「IDB 路 CPU/内存全量、字节增量；SQLite 路 CPU/内存/传输/哈希全量」与代码逐项吻合。

**修法评估（文档建议：单篇 RPC save_memo/delete_memo + build_backup 只构造该篇）**：与四维契合——实时性（保存成本与库规模解耦）、准确性（写面收窄到变更篇，消除整库快照竞态面）、完整性（存储层 `upsert_memo`/`remove_memo` 已有事务+FTS 维护，现成可复用）、可靠性（失败面从整库降到单篇）。与现行红线无冲突；属根治型替换（调用方已有 upsert/delete 篇目信息，见 B-7），符合「不在消费方打补丁」。

## B-2　确认存在（改写机制版）

- IDB 单事务面属实：`idb.rs:629` `save_all` 单事务覆盖 `[KV, MEMOS, ATT]`——`memos.clear → 逐篇 put → meta/order/manifest → att.clear → 逐份 put`，`:659` 才 `await_tx`。不会出现半套附件，文档的自我修正准确。
- 两段提交属实：`persist.rs:413` 头注与 `sqlite::save_all`（`:1424`）——先 Worker `import_library`（replace_library 已提交），后 IDB 段（dual=全量镜像 / sqlite=仅 `replace_attachments`）；IDB 段失败只记 warn 行、**导入不回滚**（`:1458` 起）。
- 对账面不含附件属实：`persist.rs:1547` `run_reconcile` 只比 memo 哈希（Worker `memo_hashes` vs IDB 组装读逐篇复算），漂移收敛走 `idb::save_backup_full`——其 `write_full` 事务只含 `[KV, MEMOS]`（`idb.rs:407`），**永不触 ATT 店**。故 IDB 段失败后：冷启对账把 SQLite 新备忘写进 IDB，附件仍是旧集——「新笔记在、新图全裂、旧图还在」的分叉可长期存续。附件字节恒在 IDB 店（`persist.rs:449` 头注），SQLite 形态同理。
- 导入无覆盖校验属实：`crates/core/src/backup_zip.rs:179` `read_package` 只收录 ZIP 内实际存在的 `attachments/` 条目（`:210-231`），全程不与 `manifest.attachments` 键集比对；Web 导入落点 `settings.rs` `apply_import` 解析后直调 `persist::save_all`，无覆盖检查；全仓 grep 无 `ATTACH_DIRTY`（文档建议的标记尚不存在）。

**修法评估（导入后校验 manifest 键 ⊆ 附件在册集 + ZIP 缺失条目计数 + ATTACH_DIRTY 冷启复查）**：与四维契合——完整性正中此项（不丢、不悬空引用）、准确性（校验对象是落盘真值非内存态）、可靠性（失败给确定性报错而非静默裂图）。注意一处口径：manifest 含未被备忘引用的条目属现行设计（`settings.rs:561` 注），校验方向应为「manifest 声明键 ⊆ ZIP 条目/在册集」，不可反向要求条目全被引用。与红线无冲突。

## B-3　确认存在（收窄表述版）

- `persist.rs:637` `rpc()`：promise 只由 `onmessage` 回调 resolve/reject（`:603-631`），`JsFuture::from(promise).await`（`:653`）**无超时**。
- Worker 侧全仓 grep：`persist.rs` 只 `set_onmessage`（`:632`），**无 set_onerror / set_onmessageerror**（其余 onerror 命中均为 FileReader/IDB 请求/演练台 index.html，与本桥无关）。
- `persist.rs:589` `bridge()`：`BRIDGE` 已有实例即直接返回，**只判存在不判存活**。
- 边界收窄属实：`storage-worker/web/worker.js` 的 `onmessage` 为 try/catch 包裹，Rust panic / wasm trap 会回 `{ok:false}` 而非挂起——文档的触发面修正（Worker 被浏览器回收 / terminate 撞在途 RPC）准确。
- terminate 约定属实：`persist.rs:923` `reset_bridge` 直接 `terminate()`、**不查 pending 是否为空**；唯一调用点在 `wait_ready` Occupied 分支（`:982`），靠注释约定「本轮尝试已回、无 RPC 在飞」（`:986`），是约定不是机制。

**修法评估（读写分级超时 + onerror/onmessageerror 统一 reject pending + bridge() 存活检查 + terminate 前断言 pending 为空）**：与四维契合——可靠性正中（失败有确定性回落、挂起变可观测事件，合红线第 9 条「非事件须能靠 Diag 读出断点」：超时/onerror 须同步记 Diag 行）；与红线无冲突。

## B-4　确认存在，附一处表述修正

- `storage-worker/src/lib.rs:511-515` `cmd_init`：`Store::open(...)?` 后 `store.renormalize_library().map_err(...)?`——直接 `?` 上抛。
- 失败链全通：rpc Err → `persist.rs:894` `bridge_init` 回 `InitOutcome::Failed` → `wait_ready` 回 `WaitOutcome::Failed`（`:996-1000`）→ `load_state` 在 `:1195` `WaitOutcome::Failed => return hard_failure_state().await`——阻断页、整页打不开。
- 严格口径属实：`crates/storage/src/lib.rs:1434` `renormalize_library` 用 `list_memos_ordered_for_export()`（`:964`，逐行 `serde_json::from_str(...)?` 严格、一行坏即 Err）+ `moment_core::normalize_value` 整包归一 + `serde_json::from_value::<BackupFile>`（`:1454`）严格解析 + 篇数守恒校验。与之对照，加载路径 `list_memos_tolerant`（`:568`）逐篇隔离、坏行入 `quarantine_json`、好篇照常——两套容错语义并存且严格那套在启动路径上，属实。
- **表述修正（缩小触发面、不改结论）**：`renormalize_library` 有版本戳门——`normalize_version >= NORMALIZE_VERSION` 时直接 `Ok(0)` 跳过（`:1436-1442`）。故「一篇坏行打不开」只在戳落后时触发；但坏行使 renormalize 永远失败、戳永远升不上去，**每个后续冷启必再失败**——自锁性使实际后果与文档所述等同（长期打不开），且每次 NORMALIZE_VERSION 升版都会把全部存量库重新带回触发面。另注意严格列表在「归一零变更即升戳」的早退判断**之前**执行（`:1444` 先于 `:1450`），即哪怕归一无事可做，坏行仍先炸。

**修法评估（renormalize 改逐篇口径、坏篇入 quarantine 照常升戳；cmd_init 对 renormalize 失败降级为记 Diag + 继续）**：与四维契合——完整性（坏篇隔离保全原文、不丢）、可靠性（启动失败面从整库降到单篇）、与既有 `list_memos_tolerant`/`normalize_stock_value` 口径统一，属「复用原有更优口径根治」。与红线无冲突；且与红线「坏篇隔离」既定原则冲突的恰是现状。

## B-5　确认存在（事实项）

- `apps/web/src/main.rs:2471-2492`：占用页 `EmptyState` 只有 `storage.retry` 一个动作（`persist::nudge_retry()` + 1.2s 忙碌态），无只读/导出出口。
- `Store::open_readonly` 存在于 `crates/storage/src/lib.rs:316`，消费方只有 storage 自身测试（`:1985` 等）与 iOS 救援面（独立语境），**Web UI 零接线**（全仓 grep 实证）。
- 等待循环无界属实：`wait_ready` Occupied 分支为 loop + 退避（`persist.rs:949` 起），无超时退出；每轮 `reset_bridge` 重建 Worker。

**修法评估（等
...[truncated 3075 chars]
