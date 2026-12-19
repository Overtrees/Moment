# 导入后演示篇回填根治（fix_demo_backfill_after_import）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


分支 `fix/demo-backfill-after-import`（自 main 97b390fd 分），verify 新组 **[208]**，乘 0.9.98 组版第八件（序接 [207]）。边界：演示篇内容本身不动；已中招存量库不擅自清理（识别法见 §5）；字节回收归 [206]、呈现收敛归 [207]，本线只管「库内容被外加」。

## 0. 现象

种子覆盖线探针（`probe_seed_placeholder.mjs`）在全新浏览器 profile → 导入夹具 ZIP（1 篇、无演示篇）→ `page.reload()` 后，Diag 出现 `APP seed demo backfilled (5 memos)`：导入语义为 validate-then-swap 全量替换，恢复出的库应当恰为备份内容，却被外加 5 篇非备份内的演示篇，与数据完整性口径相抵。

## 1. 门一 · 定因（proven，源码级）

### 1.1 Web（本案实证路径）

- 回填函数 `seed_demo_backfill`（`rust/apps/web/src/main.rs`）：对非空存量库按 id 缺失插入 DEMO_SEED_IDS 五篇（demo_exhibit/demo_home/demo_tools/demo_book/demo_music）。
- 触发判定不读库内任何状态，只读 **localStorage 键 `moment_seed_demo_backfill_v1`**（`seed_demo_backfill_marked`/`mark_seed_demo_backfill`）——**证据存库外、与设备/profile 绑定，不随库走**。
- 可达路径（与探针形态逐点吻合）：新装首启无落盘存量时走种子样本路径（`sample_data_at`），该路径**不落标记**；此后导入备份（`settings.rs apply_import` → `persist::save_all` 全量替换，导入路径从不触碰该标记）；再冷启时「有落盘存量 + 标记缺失」成立 → 回填 5 篇并随写回落盘。此后标记才落，故只中招一次，但导入库已被污染。
- 同型变体：localStorage 与 IDB 分属不同存储面，凡标记丢失而库在（清站点数据部分面、profile 迁移、存储分区变更），同一误补复现。
- 原始意图（2026-11-29 用户裁定「原来那几条也要」）是给骨架期旧库与导入库的一次性迁移；本任务裁定 supersede：**导入/恢复后的库须恰为备份内容**，迁移意图让位于导入语义。

### 1.2 原生（同型 + 一处更甚）

- 三个种子生命周期标记全在 **UserDefaults**（库外）：`demoBackfillKey`（补入收口）、`seedIncompleteKey`（首灌欠账）、`guideRefreshKey`（指南刷新收口），判定在 `MomentLibrary.swift` load()。
- 导入漏斗唯一：应用内导入与桥恢复都经 FFI `importBackup` → storage `swap_library` 全量替换；swap 不触碰任何种子标记（同事务只重写 manifest/avatars/normalize 并删 quarantine）。
- **空库洞（比 Web 更甚）**：load() 的 `memoCount == 0` 支**无条件首灌 7 篇种子，不看任何标记**。故导入/恢复一份**空库**备份（或用户彻底删空后导入空库）→ 冷启必被重新播种，无需标记丢失即中招。
- 非空导入库在「标记已落」的常见情形下不中招（标记恰好成立），属**潜伏同型**：标记与库的绑定纯属巧合（同容器同生），凡两者生命周期分岔（首灌全败后导入、备份恢复到新容器而 DB 经其它路径先行换入等）即错位：如旧库 `seedIncomplete` 旗在位时导入新库，下次冷启修复支会把全套种子按 id 补进导入库。

### 1.3 同类普查矩阵（库外状态 × 换库后语义）

| 状态 | 居所 | 与库绑定？ | 换库后语义 | 处置 |
|---|---|---|---|---|
| 种子补入/欠账/指南三标记（双端） | Web localStorage / 原生 UserDefaults | **是（库内容生命周期）** | **错位（本案）** | **迁库内（本线根治）** |
| quarantine_json | SQLite meta（库内） | 是 | swap 同事务清，正确 | 不动（本线沿用其纪律） |
| manifest_json / avatars_json / library_epoch / has_library | SQLite meta / IDB 信封（库内） | 是 | 随 swap 同行，正确 | 不动 |
| IDB kv `session_fallback_ts` | IDB kv | 存储面对齐标记（非库内容） | 属存储对（IDB↔SQLite）同步语义 | 不动 |
| 天气自填 key、桥配对、权限问询态、ops 指令缓存 | 原生 UserDefaults | 否（用户/设备） | 与库无关、换库后仍成立 | 不动 |
| sj_fontsize / moment_lang / moment_backend_v1 / moment_hint_editor_v1 / memos_slash_recent_v1 | Web localStorage | 否（用户偏好/设备） | 仍成立 | 不动 |
| moment_pool_v1（池指纹） | Web localStorage | 否（存储分区身份、设备绑定属设计） | 仍成立 | 不动 |

结论：全仓只有种子三标记是「库内容状态存库外」，本线收敛此一类。

## 2. 门二 · 根治（判定证据与库同生共死）

证据三居所同名同值、随库同行：**core 模型字段 `BackupFile.seedDemoBackfilled`（`seedDemoBackfilled`，default false、false 不序列化）／ SQLite meta 三键（沿用旧键串）／ IDB 信封同名字段**。

1. **core**（`crates/core/src/backup.rs`）：BackupFile 加字段 + 文档（true 的来源只有三处：种子集本体出生即全集、加载期一次性补入/收编后落盘、导入动作本身）；金标测试两项（旧备份缺省 false、往返 + false 不产出）。
2. **storage**（`crates/storage/src/lib.rs`）：三 meta 键常量；新增 `remove_meta`；`swap_library` 同事务**盖 demo 戳 + 清 incomplete/guide 两旗**（与 quarantine 同纪律：导入即收口、旧库生命周期旗不漏进新库）；`sync_library`/`replace_library` **单调盖戳**（模型已收口才落戳、永不清除）；`export_backup` 读 meta 回填字段（导出随包同行）。
3. **worker**（`apps/storage-worker/src/lib.rs`）：`cmd_load_all` 读 demo meta → 置模型字段（SQLite → Web 判定面的单点桥）。
4. **ffi**（`crates/ffi/src/lib.rs`）：新增 `get_meta`/`set_meta`/`remove_meta` 三方法；bindgen 重生 bindings 回拷；契约断言表 +3（23→26）；phase0 自检加「导入后收口戳在位」步；meta 往返单测。
5. **Web**：`idb.rs envelope_of` 带字段（false 不产出、存量信封字节不变；BackupFile 穷举解构使加字段编译强制同步信封）；`settings.rs apply_import` 序列化落盘前强制 `seed_demo_backfilled = true`（导入即收口，与导入包自带旗无关）；`main.rs sample_data_at` 出生即 true；加载判定改读模型字段，旧 LS 标记降为**收编来源**（字段未落 + 标记在位 → 视为已收口、盖戳经写回落盘、成功后删旧键）；回填支置字段并扩写回条件（插入 0 条也落戳）；退役 `mark_seed_demo_backfill`（grep 零残留，LS 键串只余收编读 + 退役删两处）。
6. **原生 Swift**（`MomentLibrary.swift`）：判定单点 `seedMarker(_:lib:)`（库内 meta 为准、缺失回退旧 UD 兜底读）；load() 开头**收编** `adoptSeedMarkers`（meta 缺失 + UD 在位 → 写 meta 并删 UD 键；写阻断时跳过、判定走兜底）；首灌支加 settled 门控（**已收口的空库保持空**——空库洞关闭）；首灌/补入/修复/指南刷新的标记读写全量改走 `setSeedMarker`/`clearSeedMarker`（库内 meta）；三键的 `forKey: Self.<键>` 直访形态零残留。
7. **收编是保命件**：现行用户 UD/LS 标记已落、库内 meta 全缺——不收编则新版首启会对「已删过演示篇的存量用户」执行一次性回填复活。收编语义与现行行为逐项等价（旧标记在 = 已收口）。

行为等价面：首装播种逐值不变（种子集本体、首灌支未收口时全量播种）；存量一次性补入在「无字段无标记」时照旧恰发一次（探针 B 正对照）；用户删演示篇不复活（收口戳在库内、删篇不动戳）。

## 3. 门三 · 断言

- **storage cargo 测**（3 项新）：`swap_library_settles_seed_state`（swap 盖戳 + 清两旗，与导入包自带旗无关）；`sync_replace_seed_stamp_is_monotone`（负对照：未收口写回不清既有戳）；`export_backup_carries_seed_flag`（带戳/不带戳双向）。既有 pipeline 两测按新语义更新（导入后导出必带戳，单独断言后与 exportedAt 同列摘除再深比）。
- **core cargo 测**（2 项新）：字段缺省/往返。**ffi**：契约 26 项、meta 往返、phase0 导入盖戳步。**web**：既有 seed_backfill/seed 金标保持绿（金标期望同步带收口键——种子本体出生即收口）。
- **Web 探针** `tests/probe_demo_backfill_import.mjs`（登记 run_all_tests + TESTING.md）：A 导入无演示夹具（包无收口键）→ 冷启篇集恰为夹具集 + 信封带戳（原 bug 例）；B 旧存量（无戳无标记，IDB 钉面直写）→ 冷启恰补 5 篇 + 落戳 → 再冷启不变（正对照 + 幂等）；C 旧存量 + LS 标记 → 零回填 + 戳过户 + 旧键退役（收编）。
- **verify [208] DB208**（7 项）：core 字段 / storage swap 三键 + 单调 + 导出桥 / worker 桥 / FFI 三方法 + 契约计数 26 / Web 字段判定 + 旧键零写入 + 导入置真 + 信封 / 原生 seedMarker 单点 + 收编 + UD 直访零残留 / 探针在册。
- **原生可及面**：桥无 meta 读工具，原生行为面（导入空库冷启不播种、收编）随 0.9.98 装机判读（§6）；机制面由 FFI/storage cargo 测 + [208] 静态锁覆盖。

### 3.1 本线实测账（本机，2026-12-01）

- cargo：`cargo test --workspace` 全绿（core/storage/ffi/web 四包，含新测：core seed_flag 2、storage 种子收口 3、ffi 契约 26 项 + meta 往返 + phase0 导入盖戳步、pipeline 两测按新语义更新后绿）；worker 独立 workspace 4 测绿；`cargo check -p moment-web --target wasm32-unknown-unknown --features sqlite-backend` 过；worker `--release --target wasm32-unknown-unknown` 编过。
- Web 探针（本机构建 dist，RUSTUP_TOOLCHAIN=1.99.0 钉版 build.sh 真 exit 0、dist 含 storage-worker/pkg 本体）：`probe_demo_backfill_import` **ALL PASS（8 断言）**——A 篇集恰为夹具集 + 信封带戳；B 恰补 5 篇 + 落戳 + 再启不变；C 零回填 + 戳过户 + 旧键退役（getItem 回 null）。
- verify_ios.sh [208] DB208 七项本机逐条实跑全过（全脚本含产物面检查，留组版 tree 冒烟整跑）。
- Swift 真类型检：以 build-app 同款参数（Swift 6.4.2 / SDK 27.2 / module Moment）对 `MomentLibrary.swift` 做 primary 真编译（其余 app 源 + 新 bindings 为 supplementary），**exit 0、零 error**（仅存量 warning）。
- verify_rustweb.sh：ALL PASS。

### 3.2 本线抓到的自身缺陷（如实记）

探针首跑时导入链在 `IMPORT parsed` 后挂死，定因链：① 本地构建首轮经管道 `| tail` 掩掉 build.sh 的失败 exit，dist 实际**缺 storage-worker/pkg**（桥等不到 worker）；② 构建失败的真因是本线 worker 改动的一处真 bug——`cmd_load_all` 桥接行对 `get_meta` 用裸 `?`，闭包错误类型为 String 而 StoreError 无此转换（E0277）。host 面 `cargo test` 不编 worker 的 wasm 面模块，故单测全绿仍漏检；wasm 面 check + 钉版重建后修复并复跑全绿。教训与既有部署纪律同源：构建/部署 exit 禁经管道掩盖、产物须验完整性（dist 清单核对），且 worker 改动收官前必跑 wasm 面 check（host 绿不覆盖 wasm 面）。

## 4. 数据四维交代（AGENTS.md 红线第 7 条）

- **实时性**：收口状态与数据同事务/同载荷落盘（swap 同事务、写回同载荷、导入 apply 同笔），无跨面异步窗口；判定在加载单点读当前库证据，无 TTL/缓存副本。
- **准确性**：判定证据与库同生共死（字段/meta/信封三居所同名同值、桥接单点），杜绝「旧库证据判新库」；收编只过户结论、不改内容。
- **完整性**：导入库恰为备份内容（零回填、零外加）；swap 同事务清旧库欠账/指南旗（零残留漏入）；单调盖戳防旧写回冲掉收口证据（零丢失）。
- **可靠性**：收编失败（写阻断/只读）有确定性回落（判定兜底读旧标记、下次可写启动重试）；补入按 id 判存天然幂等；FFI 契约 + [208] 静态锁 + 探针三例可审计。

## 5. 已中招存量库的识别法（清理留用户裁）

- **Web**：Diag 导出中 `APP seed demo backfilled (5 memos)` 行出现在某次导入之后，即该库曾被回填；或库内同时存在导入篇与 demo_exhibit/demo_home/demo_tools/demo_book/demo_music 五篇且五篇 createdAt 晚于导入时刻。
- **原生**：Diag 中 `SEED demo backfill inserted=` / `SEED repair inserted=` 行出现在导入/恢复之后；或导入的空库在冷启后出现 7 篇种子标题。
- 处置口径：五篇均为普通备忘，用户可自行删除（删除后不会复活——收口戳已在库内）；不做自动清理（数据主权）。

## 6. 判读序（0.9.98 装机后）

1. Web（部署后）：导入一份不含演示篇的备份 → 冷启 → 篇数恰为备份篇数、Diag 无 `seed demo backfilled` 行（探针 A 已在本线实跑，装机面复核口径）。
2. 原生：导入一份**空库**备份（或删空后导入）→ 冷启 → 库保持空（原空库洞）；导入普通备份 → 冷启篇集恰为备份集。
3. 原生收编：存量用户（旧版删过演示篇）升级首启 → 演示篇不复活；Diag 无 `SEED demo backfill inserted` 行。
4. 正对照双端：全新安装首启种子照旧全量在位。
