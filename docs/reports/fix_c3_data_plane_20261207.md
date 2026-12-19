# C3 proven 数据面七项核实与根治（2026-12-07）

> 状态：证据层记录（重构波次 1 线 C3）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：现行
> 对象：重构方案 §4.1 C3 七项（外部复核
> B-1/B-2/B-3/B-4/B-7 + 通读报告合并覆盖门 / ffi open /
> search 三项）。基点 `feat/editor-state-overhaul @2919623`，
> 本线不提交、不部署、不推送，协调者串行提交。
> 核实口径：逐项回当前树代码（调用点 → 实现 → 边界），
> 不以旧报告转述为据。结论分三类：**已根治在树（销账）**、
> **主体已根治但有残留缺面（本线补齐）**、**成立（本线根治）**。

## 结论总表

| # | 项 | 结论 | 本线动作 |
|---|---|---|---|
| 1 | 整库克隆保存 | 已根治在树，销账 | 无（证据复核） |
| 2 | 附件对账缺面 | 主体已根治；Sqlite 形态残留缺面 | 对账范围扩至 Sqlite 附件面 |
| 3 | RPC 无超时 | 已根治在树，销账（与 verify §58 对齐） | 无（证据复核） |
| 4 | renormalize 自锁 + ffi open 不归一 | 自锁主体已根治；ffi 缺口成立 + 闸侧自锁变体 | ffi open 归一、开库单点收口、记账删除过闸 |
| 5 | 差集删除无闸 | 已根治在树，销账（闸判据本线精化记账面） | 见 #4 记账删除 |
| 6 | 合并导入不走附件覆盖门 | 成立（API 面无门，靠 UI 约定） | storage preview + Web apply 双落点设门 |
| 7 | search FTS 无排序且不排除待删 | 成立（上层兜底、契约违例） | storage 单点排序 + 待删过滤 |

## 逐项

### 1. 整库克隆保存 —— 销账（已根治在树）

证据（当前树）：编辑保存链已单篇化——
`editor/dispatch.rs:35` build_memo_update 只构造变更篇 +
信封、`:65` apply_memo_to_data 就地写回单篇；
`persist.rs:554` MemoDelta（至多一篇 upsert/delete +
Envelope）、`:572`/`:2360` save_memo_delta 双层门面；
storage `apply_memo_delta`（lib.rs:1673）单篇事务；
IDB `save_memo_delta` 增量顺序维护、信封 meta 单点构造；
Worker `save_memo` RPC 显式透传 delete。旧全量保存名
（save_backup_delta/build_backup/write_delta/save_delta）
零残留由 verify §60 锁，§60 本轮实跑绿。负对照既有：
storage tests/save_chain_gate.rs 单篇差量与全量 sync
同终态哈希全等、1000 档成本对照（ignored 量测）。
残留说明（非本项病灶）：全量写回 save_backup_full 仍存
（加载收敛/对账收敛专用，非热保存链）；合并导入 apply
整库组装属 save_all 全量替换语义，归 C2 保存世代波次，
本线按派单不重构保存队列语义。

### 2. 附件对账缺面 —— 主体销账 + Sqlite 残留补齐

主体证据：导入覆盖门 core `require_complete`（声明键 ⊆
条目集，单向）、ATTACH_DIRTY 落盘标记（idb kv
`attach_dirty`，置/清收口 persist mark/clear_attach_dirty
成对记 Diag）、冷启 `reconcile_attachments`
（persist.rs:2709，真源 = manifest 声明 ∪ 备忘引用集、
extra 删除入账、missing 置标记逐 id WARN、真源坏形跳过
不动刀）均已在树，探针 probe_attach_reconcile 既有。
残留缺面（本线定因）：reconcile 守卫 `backend != Dual`
整面跳过——Sqlite 形态（开关可达）附件字节恒在 IDB 店，
导入第二段失败置的 ATTACH_DIRTY 永无复查路径，分叉与
标记跨冷启静默存续，extra 永不收敛。
根治：对账范围抽纯决策 `reconcile_scope`
（persist.rs:736）——Dual 全对账、Sqlite 仅附件集、
Idb 不适用、只读/不可用/会话已对齐/IDB 降级四跳过因
优先；Sqlite 路径不计 dualwatch 观察计数（观察口径只
属 Dual）。Diag：`reconcile attachments-only ok/fail` +
既有 attach reconcile ok/drift 行、跳过因行。
负对照：persist 单测 reconcile_scope_decision（Sqlite
不得再整面跳过 + 四跳过因 + Dual/Idb 对照）。

### 3. RPC 无超时 —— 销账（已根治在树，与 §58 对齐）

证据：`persist.rs:1086` rpc_timeout_ms 分级单点
（init 30s / 读面 load_all·migration_status·memo_hashes
20s / 其余写面 60s），与 verify §58 锁定的三档逐字一致，
§58 本轮实跑绿。超时回调摘在途条目、记 Diag
`rpc timeout cmd=…`、reject 本条并整桥拆除；
onerror/onmessageerror 双接线统一 teardown_bridge
（:1122，全量 reject 在途 + terminate + Diag 记行）；
bridge() 存活检查、needs_init re-init 门、reset 在途
contract violation 记行均在位。命令面核对：Web 侧 rpc
调用点 9 个命令全部分级覆盖；worker 侧 search/stats/
bench_import_zip 无 Web rpc 调用方（search 见 #7，
bench 闸归卫生线），落入 60s 默认档亦有界。
行为侧探针 probe_bridge_kill 既有登记（§58 注）。

### 4. renormalize 自锁 + ffi open 不归一 —— 补齐根治

自锁主体已根治在树：renormalize_library（storage
lib.rs:1754）逐篇归一、坏篇隔离保全原文进
quarantine_json、照常升戳；Worker cmd_init 失败降级
不阻断启动。两处残留本线根治：
(a) **ffi open 不归一成立**：ffi `open` 旧形态只
Store::open，原生开库戳过期无整库重归一入口（消费方
仅 Worker 与测试）。根治：降级形收口 storage 单点
`renormalize_on_open`（lib.rs:1827，报告
RenormalizeReport），Worker cmd_init 与 ffi open 共用
同一机制；ffi 报告落库内 meta `renormalize_last_report`
（既有 get_meta 面，不新增导出面、UniFFI checksum 不
动），Swift 开库后读回记 Diag `LAUNCH renormalize …`
（MomentLibraryLoad.swift，静态核实、待 tree 出包）。
open_readonly 不归一（写面，只读语义不变）。
(b) **闸侧自锁变体**：坏篇过半时 renormalize 写回差集
删除被收缩安全闸（#5）整笔拒绝、戳永不升、每冷启复
现。根治：sync_library 拆记账形
`sync_library_accounted`（lib.rs:1576），隔离删除
（原文已落 quarantine、逐篇有账）不入闸判；外部快照
提交恒 0 记账、闸判据不变。
负对照：storage renormalize_majority_bad_rows_
converges_and_stamps（20 行 15 坏收敛升戳、再跑无-op）；
ffi open_renormalizes_stale_stamp_and_reports（戳 0 →
开库升现行 + meta 报告）；对照面 save_chain_gate 外部
快照异常收缩仍被拒。

### 5. 差集删除无闸 —— 销账（已根治在树）

证据：storage sync_library 收缩安全闸（lib.rs:1539
SHRINK_GATE_ABS=8）：空快照对非空库恒拒、差集删除
>8 且过半整笔拒绝库零改动（SyncShrinkRefused 带三数
记账）；编辑保存链不经差集、delete 显式透传
apply_memo_delta；差集删除唯一保留点为全量收敛路径
（调用方登记在函数注）。负对照既有 save_chain_gate
三测（过半拒+哈希不变 / 空提交拒 / 小差集放行），
verify §60 锁闸在位、本轮绿。本线仅按 #4(b) 精化闸
判据的记账面，外部提交口径逐字不变。

### 6. 合并导入不走附件覆盖门 —— 成立，根治

定因：storage `preview_merge_backup` 解析后不调
require_complete（替换导入三处 lib.rs:495/524/537 与
ffi validate_backup:308 均有门，唯合并无）；双端 UI
靠 stage 校验段先行拦截（Web settings validate
incomplete、iOS validateBackup 后才 preview），是调用
方约定非机制——API 直达即可落悬空引用（merged_
manifest 只登记实落字节、引用篇照插）。Web
apply_merge_import 本体亦无门。
根治：同一 require_complete 判据落两单点——storage
preview 计划前整包拒绝（merge.rs:98，拒绝无待决计划、
活库零触碰）；Web apply 入口复核（settings.rs:1186，
Diag `merge incomplete attachments missing=…` + 既有
status.import_incomplete 文案 + 历史失败条）。判据取
严格形（与替换/validate 一致）：声明缺条目即拒，哪怕
现库已有同 id 字节——与双端 stage 校验现行用户口径
一致，不新开分叉。
负对照：storage merge_import 新增
merge_preview_rejects_incomplete_attachment_package
（点名缺失 id、无待决、apply 报错、哈希不变）；对照面
既有四测声明齐全照常合并。

### 7. search FTS 无排序且不排除待删 —— 成立，根治

定因：storage search（lib.rs:1032）注释称「顺序同列
表」，旧 FTS 分支无 ORDER BY（序随索引内部）、LIKE
分支有 pinned/updated 序；两分支均不排除 deletedAt
待删项。上层兜底属实：iOS computeSearchHits 按 memos
序过滤（memos 本身不含待删）、Web 搜索走内存 contains
不经 storage.search、Worker cmd_search 无 Web 调用方
——产品面未爆，但函数契约违例，任一新消费方直用即中。
根治：存储单点收口——FTS 分支 JOIN memos 取列表序
（pinned DESC, updated_ms DESC，与 list_memos 同序），
两分支同形产出 (id, memo_json) 后按模型解析排除待删
与坏行（无 deleted 列、不用 json_extract 方言面；
解析量只随命中数走）。上层兜底保留为纵深。
负对照：storage search_orders_like_list_and_excludes_
pending_deleted（插入序与列表序错开、置顶/新旧/待删
四篇，FTS 与 LIKE 两分支同期望序、待删仍在库）。

## 数据四维交代

- **实时性**：保存热链单篇差量（#1 既有）；附件对账
  冷启必跑（Dual 全面 / Sqlite 附件面，#2 补齐后无
  形态盲区）；开库归一在 open 同步完成、读面即归一
  后真值（#4）；search 序与待删过滤在查询当刻判定
  （#7），无缓存陈旧面。
- **准确性**：对账真源双源并集 + 集指纹入账（#2 既
  有）；覆盖门判据单点 require_complete 四导入面同判
  （#6）；归一报告 changes/quarantined/error 单行账
  双端同形（#4）；收缩闸拒绝带 existing/submitted/
  would_delete 三数（#5 既有）。
- **完整性**：缺条目包合并整包拒绝、活库零改动（#6
  断言锁哈希）；坏篇隔离原文先落 quarantine 才收敛、
  过半亦不丢（#4 断言）；附件 missing 不伪造不静默、
  extra 只删双源皆不认者（#2 既有）；待删篇不入搜索
  域但本体保留、撤销语义不破（#7 断言）。
- **可靠性**：RPC 分级超时 + 桥拆除全量 reject（#3
  既有）；归一失败降级不阻断开库、戳未升下启重试
  （#4）；对账跳过因、附件漂移、合并拒绝、归一报告
  均有 Diag 记行，非事件可读出断点；ffi 报告写失败
  只 eprintln 不反转开库成败。

## 验证

- `cargo test --workspace`（rust/，含测试编译）：exit 0，
  26 套件 430 通过 / 0 失败 / 1 ignored（1000 档量测）。
  含本线新增 5 测：renormalize_majority_bad_rows_
  converges_and_stamps、search_orders_like_list_and_
  excludes_pending_deleted、merge_preview_rejects_
  incomplete_attachment_package、open_renormalizes_
  stale_stamp_and_reports、reconcile_scope_decision
  （后者在 sqlite-backend feature 组）。
- `cargo test -p moment-web --features sqlite-backend`：
  171 通过（默认 feature 168 通过，均含在 workspace
  口径外单跑复核）。
- storage-worker：宿主 cargo test 5 通过 +
  `cargo check --target wasm32-unknown-unknown` 绿
  （imp/cmd_init 为 wasm 门控，宿主测不覆盖，特此明示）。
- verify_rustweb：**未 ALL PASS**——63 红全属并行线
  在途面（C1 斜杠/perm 僵尸键 62 + §83 render 套用件
  1，同树并行落码未收口）；本线相关 §58/§60/§61/§62
  四节实跑绿。协调者合流后须复跑全门定账，本线不以
  此状态冒充全绿。
- ffi checksum 契约测随 workspace 全绿（本线未改导出
  面签名/注释，bindings 无需重生）。

## 遗留

- iOS Swift 一处（MomentLibraryLoad 归一报告记行）为
  静态核实，待 tree 出包真编译 + 真机 Diag 判读；
  ffi 导出面未变、bindings 无需重生（checksum 测见
  验证节注）。
- 合并导入 apply 整库组装（Web）与 save_all 全量替换
  语义归 C2 保存世代波次，本线未动保存队列语义。
- Worker cmd_search/stats 无生产调用方、bench_import_
  zip 活库闸归卫生线，本线只核超时分级覆盖。
