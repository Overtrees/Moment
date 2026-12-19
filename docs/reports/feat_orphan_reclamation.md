# 孤儿数据彻底回收治理（feat_orphan_reclamation，[206]，0.9.98 第六件）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-12-01 指示：孤儿附件/笔记/图片等在彻底删除后也要清除，不许堆积成垃圾堆。本线四门全过：普查成表 → 回收单点根治落码 → verify [206] + 可执行验证 → 只落码与本报告、不出包，乘 0.9.98 组版（合流序 [201]→[202]→[203]→[204]→[205]→[206]）。分支 `feat/orphan-reclamation`，基点 main `97b390fd`（0.9.97）。

既有地基（0.9.81 已落、本线复用不重造）：core 普查单点 `attachment_refs_in_memo_json`、storage `remove_memo` 同事务回收子程 `reclaim_orphans_tx`、FFI 统计行、Swift 漏斗 `removeMemoWithReclaim`、桥景 `attachment_gc_roundtrip`、verify [150] OG150 锁。

## 门一 · 孤儿成因普查（全部读源码实证，proven）

存储形态：原生附件 = SQLite `attachments` 表 BLOB 行；清单在 meta `manifest_json`；头像在 meta `avatars_json`（按备忘 id 存 data URL）。`remove_memo` 是全库唯一定删漏斗，同事务调 `reclaim_orphans_tx` 做全库 mark-sweep：引用集 = 全部存续行（含待删行）经 core 普查的引用并集；孤儿 =（字节行 ∪ 清单条目）− 引用集；两面同事务同摘；任一行 JSON 不可解析或清单不可宽容解析 → `skipped=true` 零回收、删除照常落定。引用普查口径：全树递归收 `fileId` 字符串值 + `items` 数组裸字符串条目（非空才算），覆盖 image/gallery/attachment/图文卡/bgImage。

| # | 产生路径 | 失引物 | 现行回收 | 实证 |
|---|---|---|---|---|
| 1 | 笔记彻底删除（回收页 commitPendingDeletion → 漏斗） | 该篇独占附件字节+清单条目 | **有**：同事务全库 sweep（0.9.81） | storage `remove_memo`/`reclaim_orphans_tx` 逐行读 + OG150 锁 + 桥景 |
| 2 | 编辑内删块/删图/换图、画廊删项 | 旧 fid 字节+清单条目滞留表内 | **无即时回收**：只改备忘 JSON（persist→upsert），须等下一次任一篇定删顺带扫；长期不定删即无限堆积——**主堆积路** | persist/upsert 路径无回收调用（grep 零命中）；背景图更换同此路（bgImage.fileId 在普查面内） |
| 3 | 备忘定删后其头像条目 | `avatars_json` 死键（data URL 可达数百 KB） | **无**：remove_memo、回收子程、Swift 漏斗均不碰 avatars_json——永久滞留 | 三处源码逐行读；既有测试 `avatar_and_export_untouched_by_reclaim` 只锁活篇头像无损，与摘死条目不冲突 |
| 4 | 头像更换 | — | 无孤儿（原位覆写） | set_avatar 覆写语义 |
| 5 | 备份导入换库（swap_library） | 表内旧库行 | **无残留**：同事务整表 DELETE+重插；暂存区 StagingArea Drop 自清 | storage swap 路径读 |
| 6 | 导入换库后端侧派生图 | MediaThumbStore 内旧库 fid 派生图 | **无即时回收**：滞留至 512MB 帽 LRU 才清 | MomentMediaDecode.swift MediaThumbStore 读（byteCap/trimLocked） |
| 7 | 桥快照（bridge-snapshots/） | 过期 zip+清单条目 | **有**：pruneSnapshots 留存 = 最近 10 份且 ≤7 天，铸造时+后台任务各跑并记行 | MomentBridgeTools.swift 读；**注记**：无清单条目的 zip（铸造中途被杀）不在 prune 视野内（snapshotRecord 要求清单与实体都在）——本线提请后用户 2026-12-01 18:00 裁定按 mtime 超 7 天清，已补落（见门二补记） |
| 8 | UITest 夹具残留 | 标题「自检」标记、进程外残留的夹具篇 | **只报不删**：UITestFixtureSweep 定义（标题前缀+非待删+不在进程内登记集），noteOrphans 逐 id warn、app_state 报计数——0.9.97 判读时真机实读 **11** | MomentBridgeUITest.swift 读 + 判读实数 |
| 9 | Web 侧 OPFS/IDB 附件 | 删块孤儿字节 | 定删后 `reclaim_after_purge` 已按引用差集删字节+摘清单（同型口径）；删块孤儿同样待定删回收、无启动扫 | Web recycle.rs/persist.rs 读——**同型缺口只登记不开工**（本线边界） |

另：`sync_library` 删篇不回收附件表行，但该路是 Web storage worker、附件字节不入此表、FFI 不暴露，无实害（普查注记）。`quarantine_json` 按设计保留（数据保全），非垃圾。导出 ZIP 有既有保留口径（备份保留 3 份），用户可见文件、不在本线面内。

## 门二 · 根治设计与落码

回收单点不二：`reclaim_orphans_tx` 仍是唯一实现，定删同事务快路与新兜底扫同归此点；触发 = 定删事件驱动即时回收（既有）+ 启动兜底扫（新增，收历史存量与漏网路径）。

**storage（rust/crates/storage/src/lib.rs）**
- 引用扫描重构为函数内闭包 `scan`（全库逐行，同遍产出附件引用集 + 存续篇 id 集），**同事务双读**：两遍独立扫描的（引用集，存续集）逐值一致才动刀；任一遍未成（坏行）或两遍不一致 → `skipped` 零回收。防误伤构造入码。
- 回收子程扩头像面（新步骤 6）：死键 = `avatars_json` 键集 − 存续篇集，同程摘除并计条数/实值字节数；**严格解析**——存量非 JSON 对象时只跳过头像面（新旗标 `avatars_skipped`）、条目原样保留，绝不按空表处理（`avatars_value()` 的宽容回空对摘除是灾难）；摘空后回写 `"null"`（与 set_avatar 空表示一致）。`ReclaimStats` 增 `avatars`/`avatar_bytes`/`avatars_skipped` 三字段。
- 新公开入口 `Store::reclaim_orphans(&mut self)`：开事务 + 调同一子程 + 提交。remove_memo 仍直调 tx 函数。
- 结构锁兼容：OG150 对 storage 的计数锁（`fn reclaim_orphans_tx` ==1、`DELETE FROM attachments` ==1、rec 段 `skipped: true` ==2、SELECT 字面量在 rec 段内）逐项保形——扫描闭包留在函数内正是为此（独立 helper fn 会令 OG150-5 的段内字面量检查变红，设计阶段实证后改判）。

**FFI（rust/crates/ffi/src/lib.rs + bindings）**
- `MomentLibrary::reclaim_orphans` 新方法：回与 remove_memo 同形统计串，尾加 `avatars={} avbytes={} avskip={}`（OG150-2 锁的是 remove_memo 行的前缀子串，其行一字未动）。
- bindgen 重生 bindings 三件回拷（diff 纯增量：新方法+声明+checksum 守卫，既有 checksum 零漂移）；新方法 checksum **16230** 同步入 ffi 契约测试 `checksum_contract_matches_bindings`。

**Swift（端侧调度与端侧账）**
- `OrphanSweep`（追加于 MomentLaunch.swift——不新建文件：build-app2.sh 96 遍 primary 显式清单 + DC181-1 的 70 遍计数锁使新文件 churn 巨大；也不放 MomentLibrary.swift：OG150 对该文件的字面计数锁密集）。挂点 = `Library.load()` 的 reloadStaged completion 收尾一行调用（只读写路径、openMode 守卫在位）。
  - 一期后台 utility 队列调 FFI `reclaimOrphans()`；skipped → warn 记行 `ATTACH sweep skipped`；失败 → warn `ATTACH sweep failed`。
  - 二期回主队列端侧账：按回收 fid 调 `MediaThumbStore.remove` + 注册表摘除（下标置 nil，与漏斗的 removeValue 同效、不同文件不触 OG150 计数）+ touchManifest；记行 `ATTACH sweep n= bytes= avatars= avbytes= avskip=`（每启动一行，n=0 亦记——「扫过且无存量」的审计证据）。
  - 派生图对账：活附件集经 FFI `attachmentIdsJson()` 取，`MediaThumbStore.reconcile(liveFids:)` 清活集外派生文件。
  - 夹具扫（主队列）：候选 = `UITestFixtureSweep.orphans` − **跨重启保护集**（`BridgeScenarioJournal` 落盘 runs.json 中 status 为 `running` 或 `awaiting_manual_reopen` 的 run 的 fixtureIds——其夹具可能正等人工重开续跑，绝不可删；journal 已裁出（超 10）的挂起 run 其夹具即真孤儿）；逐个按场景清理同路 `softRemove` + 在册待删即 `commitPendingDeletion`（定删漏斗会再跑一趟存储回收，幂等）；记行 `UITEST fixture sweep n= protected=`（仅有候选或保护集非空时）。
- `MediaThumbStore.reconcile`（MomentMediaDecode.swift 枚举内）：列目录、按 `<safeName>__<数字桶>.jpg` 解析 fid（末位分隔+桶数字校验，名形不合不动）、删活集外文件，记行 `IMG thumb reconcile n= freed=`。枚举内用 FileManager 直删、不写限定名调用（保 IT134-6 的 `MediaThumbStore.remove(` 文件内计数 ==1）。
- DC181 登记：library 模块 anchors += `ATTACH sweep`、`UITEST fixture sweep`（字面量在 MomentLaunch.swift ✓）；media 模块 anchors += `IMG thumb reconcile`（字面量在 MomentMediaDecode.swift ✓）。

**补记 · 桥快照无清单 zip 清扫（用户 2026-12-01 18:00 裁，收官后续作）**
- 分工：现行 prune 的清单面管清单内快照（最近 10 份且 ≤7 天，口径一字未动）；新规则只管**清单外** zip——铸造中途被杀、从未入清单的 zip 本体。清单内快照一律不碰。
- 落点收敛既有单点：`pruneSnapshots` 同链尾接（清单面早退改条件块，清扫恒跑），铸造后与 BGProcessingTask（pruneForBackground）两触发面自动共用；与清单面共用同一 `cutoff`（now − 7 天），不新起第二套清扫器、不设第二个时间口径。
- 清扫核 `BridgeWriteSupport.sweepUnlistedSnapshotZips(dir:listedIds:cutoffMs:log:)`：纯 Foundation 实现（不引用 DiagLog/Library，记行经闭包出——为 verify 抽段实跑的前提）；目录内 `.zip` 文件名去后缀不在清单 id 集内者为无清单 zip；mtime 早于 cutoff 才删，**mtime ≤7 天一律保留**（可能刚铸造未及登记）；属性读不到者保留（判不准不删）；**只删 zip 本体，不动清单与任何注册表数据**（manifest.json/operations.jsonl 等非 zip 文件一律不碰）。
- 记账：逐个记行 `BRIDGE snapshot orphan pruned name=<文件名> mtime=<ms> bytes=<字节>`（删除失败记 `BRIDGE snapshot orphan prune failed` 行、不计入回收量），总量行 `BRIDGE snapshot orphan sweep n= freed=`（n>0 时）；锚 `BRIDGE snapshot orphan` 已登 DC181 bridge 模块。

## 数据四维逐维交代（红线第 7 条）

- **实时性**：定删路径同事务即时回收（事件驱动，既有）；编辑类失引（删块/换图/画廊删项）的收敛界 = 下一次启动扫——编辑热路径不挂全库扫描（每次 persist 全库对账的代价与编辑延迟红线冲突），启动扫是本线选定的确定性收敛点，Diag 每启动一行可审计。
- **准确性**：引用判定只认存储层真值——全库逐行经 core 普查单点的引用集 + 存续集，双读逐值一致才动刀；派生图对账只认 FFI 活附件集；头像存亡只认存续篇集。不存在按文件名猜测、按时间猜测的判据。
- **完整性**：回收面五面齐——附件字节行、清单条目、死篇头像条目、端侧名册/类型注册表、派生图文件，同扫同摘；负对照（见门三）锁「形似孤儿但仍被引用者逐个无损」；换库表内零残留（既有）+ 派生图换库残留本线补齐。
- **可靠性**：判不准零回收（坏行 skipped、清单不可解析 skipped、头像面单独 avskip、双读不一致 skipped），孤儿留待下趟并记账；回收写失败整事务回滚不留半回收态；夹具删除带 journal 保护集 + 登记集双重排除；Diag 四行记账（sweep/skipped/thumb reconcile/fixture sweep）+ DC181 锚锁构造强制。

### 补记规则的四维口径（红线第 7 条，无清单快照 zip 清扫）

- **完整性**：铸造中途被杀的无清单 zip 从「永久滞留」改为有确定性回收界（mtime 超 7 天必清）；回收面只增不减——清单内快照、清单本体、operations 流水等注册数据零触碰，非 zip 文件零触碰。
- **可靠性**：安全界三重——mtime ≤7 天一律保留（刚铸造未及登记的窗口不受影响）、属性读不到保留（判不准不删）、删除失败逐个记行且不计回收量（账实相符）；与清单面共用同一 cutoff 与同一触发链，无第二口径漂移面；逐个记行 + 总量行 + DC181 锚使每次清扫可审计。
- **实时性/准确性**：本规则不涉呈现面；触发点与清单面 prune 完全同链（每次铸造后 + 后台任务），无新增调度面。

## 门三 · 断言与验证账

- **verify [206]（OR206-1..6，verify_ios.sh 末尾新组）**：回收单点收敛（子程唯一、快路与兜底同归、FFI 只转发）、双读对账（`scan(conn)?` 恰 2 + 等值守卫）、头像面标记（dead_keys/avatars_skipped/live_ids/`"null"`）、FFI 统计行三键 + 契约 checksum + bindings 在位、Swift 调度面（挂点计数 ==1、保护集标记、端侧账同形、reconcile 在位、DC181 三锚已登记）、cargo 测试名在位。本机抽段实跑 **OR206 OK**。
- **锁的变异负对照（3 组，本机实跑）**：删 journal 保护标记 → 红 `OR206-5 launch marker missing: awaiting_manual_reopen`；双读改单读 → 红 `OR206-2 double scan passes != 2`；删头像摘除标记 → 红 `OR206-3 avatar prune marker missing: dead_keys`。还原后全绿。
- **cargo 可执行验证**：storage 新测 5 个——`sweep_reclaims_block_edit_orphans_without_any_delete`（主堆积路：零定删下换图失引字节+清单回收、备忘不删、第二扫幂等零）、`sweep_negative_controls_keep_referenced_bytes`（**负对照**：共享引用/待删行引用/画廊旧形裸串引用（直写 SQL 造存量行——强类型 Node 无此字段、upsert 产不出，普查裸串口径的防线对象正是这类行）/背景图引用，四形态逐个字节无损）、`sweep_prunes_dead_avatar_entries_keeps_live`（死条目摘除+活篇无损+定删同事务摘除）、`sweep_skips_everything_on_unparseable_row`（坏行整扫 skipped、附件与头像全保留、坏行移除后恢复）、`sweep_avatars_skipped_when_avatars_json_corrupt`（头像面单独跳过、损坏原文逐字保留、附件面照常回收）；FFI 新测 `reclaim_orphans_sweep_line_and_effect`（统计行同形+三键+实效+幂等）。全量实跑：storage lib 29、ffi 7、core 各套，**全绿零失败**（含既有 orphan_gc_tests 6 测与 OG150 相关测不回归）。
- **邻组回归抽跑**：OG150 OK、DC181 OK（含新锚双向对账）、IT134 OK，本机抽段实跑。
- **Swift 真类型检**：改动 5 文件（bindings/moment_ffi.swift、MomentLaunch.swift、MomentLibrary.swift、MomentMediaDecode.swift、MomentDiagCoverage.swift）以 build-app2.sh 第一遍 primary 原参数逐个真编译，**全零 error**（MomentLibrary 仅既有风格 warning）。
- **补记规则断言（OR206-7，verify [206] 组内扩）**：结构锁（清扫核唯一且全仓仅一调用点、pruneSnapshots 尾接标记、清单集 `Set(entries.map` 与 `cutoffMs: cutoff` 同源、逐个记行形态、纯核禁引用 DiagLog/Library 与禁触清单、DC181 锚在册）+ **抽段 swiftc 三态实跑**（照 T24-9 先例：从 MomentBridgeTools.swift 抽清扫核段、包入枚举以宿主 swiftc 编译运行）——三态：无清单 zip mtime 8 天 → 清（n=1、freed=其实字节、记行含 name/mtime/bytes）；无清单 zip mtime 1 天 → 留；清单内 zip mtime 8 天 → 留（本规则不碰）；负对照：manifest.json/operations.jsonl 同置 8 天 → 留（非 zip 不碰）、无记行涉及保留文件、二次扫幂等 n=0。本机抽段实跑 [206] 全组（含 OR206-7 两段）全过、DC181 普查段实跑 OK。
- **补记规则变异负对照（3 组，本机实跑）**：年龄判据翻转（`mtimeMs >= cutoffMs` 改 `<`）→ 实跑红 6 项（8 天未清/1 天误清/freed 与记行对账全红）；清单守卫摘除（`listedIds.contains` 改 false）→ 红 5 项（清单内 8 天被清/count/freed/记行全红）；摘 DC181 锚 → 结构锁红 `OR206-7 DC181 anchor missing`。还原后全绿。
- **补记规则类型检**：MomentBridgeTools.swift、MomentDiagCoverage.swift 以 build-app2.sh 各自 primary 遍原参数逐个真编译，**零 error 零 warning**。

## 判读序（0.9.98 装机后）

1. 冷启后 Diag 查 `ATTACH sweep`：每启动一行；首装首启应见历史存量回收（n/bytes > 0 若有存量），后续启动 n=0 为常态。出现 `ATTACH sweep skipped`（warn）= 库内有坏行，须另案处置（回收冻结是设计行为、非本线故障）。
2. 删篇彻底删除（回收页定删）：Diag `ATTACH reclaim` 行照旧（漏斗快路），且该篇若有头像、其条目同事务已摘（次启 `ATTACH sweep` 的 avatars 不再重复计它）。
3. 编辑内删图/换图后重启：`ATTACH sweep n≥1` 且 bytes 与被删图量级相符；被删图在首页/编辑页无残影（引用集无损由 cargo 负对照锁构造保证）。
4. 夹具残留归零路径：桥 app_state 的 `uitestFixtureOrphans`——真机存量 11 个孤儿在装机后**首次冷启**即被夹具扫实删（Diag `UITEST fixture sweep n=11 protected=0` 量级），计数归零；若当时有未终结场景 run，其 fixtureIds 计入 protected、不删，run 终结后下次启动收口。
5. 派生图：导入换库后冷启，Diag `IMG thumb reconcile n=` 行给出旧库派生图清理量（无残留时无此行）。
6. 桥快照无清单 zip（补记规则）：桥写操作铸造一次快照后，Diag 若见 `BRIDGE snapshot orphan pruned name=…` 逐行 + `BRIDGE snapshot orphan sweep n= freed=` 总量行，即历史无清单残留已被清（无残留时无此行）；清单内快照的留存仍只看 `BRIDGE snapshot pruned id=` 行，口径不变。

## 提请与登记（未擅动）

- **桥快照无清单 zip**：本线提请后，**用户 2026-12-01 18:00 裁定：按文件 mtime 超 7 天清**——已按裁定补落（门二补记 + OR206-7），本项关闭。留存口径（清单内 10 份/7 天）未动。
- **Web 同型缺口登记**：Web 删块孤儿同样待定删回收、无启动扫（OPFS/IDB 面），与原生本线同型；按边界只登记不开工。
- **合流注记**：[207]（feat/media-scheduling-4dim）同改 MomentMediaDecode.swift（失效通道 invalidate）——本线改动在 MediaThumbStore 枚举内（reconcile），与其失效面相邻不重叠，组版合流时留意同文件两段落位；verify 累计判定行本线只列 [206]，[201]–[205] 由组版交错并入。
- 本线不出包；组版冒烟时 [206] 计入 verify 总数（+1 ok 行），以冒烟实数为准。
