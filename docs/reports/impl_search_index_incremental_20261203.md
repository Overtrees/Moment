# 落码报告：原生搜索补充索引增量化（impl_search_index_incremental_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/ios_sync_20261208.md 取代

审计出处：`audit_dev_dimensions_20261203.md` D-A1——原生补充搜索索引以
`memosVersion` 为代整库全量重建，每次编辑后首搜付全库成本。本批改增量
维护并合入 main，不单独出包；真机量测随下一组版装机补跑（见 §五）。

## 一、定因（proven）

- 失效链：`ensureSearchIndex` 以版本号为唯一失效键——任一写点经
  `touchMemos()` bump `memosVersion` 后，下一次搜索的
  `refreshSearchHitsIfStale → computeSearchHits` 即判定索引过期，整库
  重建：haystack 整表作废重建 + unigram/bigram 帖表全帖重建。
- 成本构成（跑数线实测锚，审计 §七）：单篇 haystack 构建（parse）
  ≈0.15ms/项线性；1000 篇档搜索 scanMs 190.1。编辑后首搜的索引重建
  占全库量级（1000 档约 150ms 量级），与编辑篇数无关——改一篇与改
  千篇同价。
- 写点全集 7 面（全经 `touchMemos()`）：persist、回滚
  `rollbackToPersisted`、新建 `create`、软删摘除
  `stagePendingDeletion`、恢复 `restorePendingDeletion`、镜像发布
  `publishMirror`、正常启动清库 `prepareNormalStart`。
- 失效键选型：`updatedAt` 指纹不安全——回滚换块不改 `updatedAt`，
  以之为键会漏失效呈旧。故失效走写点脏标记，不走内容指纹。

## 二、方案

- **纯核心 `SearchGramIndex`**（`MomentLibraryLinks.swift` 文件头独立
  类型，SEARCH-CORE 标记段供 verify 抽取编译）：帖表（unigram/
  bigram → 命中篇集）+ 逐篇克集双账；`upsert(id:haystack:)` /
  `remove(id:)` / `rebuildAll` / `diff(against:)` 四操作。落 Links
  内独立类型的取舍：新文件接入成本 = 构建清单 201 遍 + 百余计数锁，
  与本批范围不成比例；文件本体仍在 [216] 千行锁内（868 行）。
- **写点登记**：7 写点逐点在变更落定、`touchMemos()` 之前登记恰一：
  内容变更四面（persist/回滚/新建/恢复）→ `noteSearchStale(id:)`；
  软删摘除 → `noteSearchRemoved(id:)`；整库替换两面（镜像发布/
  正常启动）→ `noteSearchLibraryReplaced()`（整表清 + 置整库重建旗
  = 世代隔离，旧代条目零残留）。
- **惰性增量同步**（`ensureSearchIndex`）：整库重建旗在位才全建；
  否则只同步脏集（逐篇 upsert）与摘除集（逐篇 remove）。同步后以
  id 集对账审计：索引篇集 ≠ 库篇集即记 warn「SEARCH index audit
  diverge」并置重建旗递归全建——确定性回落，不带病继续。
- **世代守卫**：`searchIndexVersion` 与 `memosVersion` 对账，无脏/
  摘除且同代直接返回；整库替换经重建旗与旧代隔离。
- **haystack 同步改按篇失效**：变篇条目由登记点摘除（`haystackCache
  [id] = nil` 恰 2 处），整表作废形态退役。
- **量测与判读面**：同步账 `searchIndexSyncStats`（mode/rebuilt/
  removed/ms）；Diag 记行「SEARCH index sync mode=full n=… ms=…」/
  「mode=incr rebuilt=… removed=… ms=…」；场景 `home_scroll_perf`
  新增 SI 步——四变更类（编辑 persist / 新建 create+persist / 软删 /
  恢复）逐类后以 `searchIndexEquivalenceAudit()` 双路对账（维护态
  帖表 vs 现建参考帖表逐项比对），断言 `search_incr_first_hit` /
  `search_incr_single_rebuild`（mode=incr 且 rebuilt==1）/
  `search_incr_equiv_all_classes`，量测键 `searchFirstAfterEditMs`。

## 三、等价性证据

- 纯核心表驱动（SI218-1，本机与构建机双跑 PASS）：变更序列
  （增/改/删/整库替换混合）逐步施于增量维护与 `rebuildAll` 参考，
  每步 `diff` 须为空（帖表 + 逐篇克集逐项全等）；空帖摘键单测。
- 负对照两件：人为漏摘除、漏更新各一，`diff` 必非空——断言有牙，
  增量漏一类变更恰红。
- 命中集/排序口径不变：命中由 memos 序扫描决定，索引只供候选
  收窄；D1 既有等价电池（`computeSearchHits` vs
  `computeSearchHitsFullScan` 全针等价）原样保留。

## 四、断言与改判登记

- 新组 **[218] SI218** 四锁：-1 纯核心表驱动（含负对照）；-2 七写点
  登记普查（逐段恰一 + 总计数 Stale 5/Removed 2/Replaced 3，含定义
  行各 1）；-3 同步机制面（增量同步 + 审计回落 + 同步账/记行在位）；
  -4 场景 SI 步 + Diag 锚登记（桥检测路）。
- **PD142-3 改判**：旧锁「代际键 = memosVersion + 整表作废」随机制
  退役，新形态按篇失效（判据意图不变：内容变更必失效、无陈旧窗）。
- **SD187-1 改判**：索引字面改查 `SearchGramIndex`（旧
  `searchIndexBigram` 字段随机制退役）。
- **CI 静态抽取登记**：[218] 含 SI218-1 宿主 swiftc 抽段实跑，
  按 `verify_ios_static_extract.py` 分类机制登记 TREE 集（24 件），
  静态面（CI）不含本组、组版全量 verify 含本组，口径与既有 TREE
  组一致。
- **[216] 体量锁连带**：SI 步入 `MomentBridgeScenariosPerf.swift`
  后该文件 1066 行超锁（SZ216 实红）——步体 122 行逐字迁
  `MomentBridgeScenariosPerfSeed.swift` 新 helper
  `perfSearchIndexIncremental`（迁后 Perf 945 行 / PerfSeed 335
  行；步名、断言、量测键全集不变，迁移体与原体除缩进外逐字等价
  已对账）。

## 五、量测账与桥实测（阻塞四要素）

- 改前锚（实测，审计 §七）：1000 档 scanMs 190.1；parse ≈0.15ms/项
  线性——编辑后首搜付全库重建。
- 改后预期（inferred，非实测）：单篇编辑后首搜索引同步 = 单篇
  upsert ≈0.15ms 量级 + 候选验证扫描；Diag 应见 mode=incr、
  rebuilt=1。
- **阻塞**：在等什么——App 前台在线以跑桥场景 `home_scroll_perf`
  SI 步取改后实数；已等多久——本批周期内两次探测（落码中、收官
  前）；卡在哪一步——桥回 `app_offline`（设备未连中继），改后实测
  不可达；下一步处置——不臆造改后数，补跑协议如下，随下一组版
  装机执行。
- **补跑协议**：装机后桥跑 `home_scroll_perf`（任一档，1000 档
  优先），判读三项：断言 `search_incr_single_rebuild` /
  `search_incr_equiv_all_classes` 全过；量测键
  `searchFirstAfterEditMs` 落值；Diag 检索「SEARCH index sync」
  见 mode=incr 且无「SEARCH index audit diverge」。结果回填本节。
- **补跑结果（2026-12-03 晚，0.9.107 装机桥实跑，13 档 run
  86c1c3d7-3d06，详见 verify_0.9.107_install_20261203.md）**：三项
  判读全过（proven）——`search_incr_single_rebuild` PASS（actual
  mode=incr rebuilt=1）、`search_incr_equiv_all_classes` PASS
  （四类 0 mismatches）、`searchFirstAfterEditMs` = **1.44ms**
  （改前同面为整库重建口径，1000 档 scanMs 190.1 锚）；Diag
  「SEARCH index sync」见 mode=incr 多行（rebuilt=1、ms 0.0–0.2）、
  「SEARCH index audit diverge」检索 0 命中。1000 档未跑：本景
  SI 步收尾泄漏其自建篇（见装机验证报告卫生账），同景大档重跑
  会再漏一篇，待 SI 步清理修复后补跑 1000 档复核量级。

## 六、数据四维

- **实时性**：失效在写点同步登记（变更落定即登记，非搜索时反推），
  首搜惰性同步即收敛，不靠重进页面/重启。
- **准确性**：呈现恒为当前代真值——同代校验 + 同步后 id 集审计，
  分歧即全建回落；`updatedAt` 指纹漏失效面已规避（§一）。
- **完整性**：整库替换经重建旗整表清，旧代零残留、零回填；摘除集
  与脏集分离记账，不丢不串；脏篇已不在库时按摘除收口并由审计兜底。
- **可靠性**：世代守卫防串版；同步失败面收敛于审计回落全建
  （确定性回落）；同步账与 Diag 记行有账可审计，场景 SI 步为桥
  检测路。

## 七、验证账

- 类型检：全部改动 Swift 文件（8 件）以构建同款参数逐件 primary
  真编译，rc=0 零 error（两轮合并 main——导出合流批、P-07 设置批
  ——后均复跑同结果）。
- verify：[218] 四锁全绿（独立 harness 实跑，组版全量口径下随
  [65]–[218] 末行 ALL PASS 机制同行）；改判组 PD142-3 / SD187-1
  绿。全量 verify 在无构建产物的独立工作树跑至中途检查点，红仅
  产物基线 6 项（ipa/Assets.car/开屏向量 ×2/语言包产物/SG49-4，
  均「先重新构建」类，组版构建后同口径全过）；B16-15 曾因基底
  中继清单重复登记红，合并 main（已根治）后转绿。
- CI 静态面：849 项 ✓，唯一红 B16-24 为连接器腿先行的跨线在飞态
  （量测线连接器已登记两工具、App 腿未落），main 收口账已登记，
  非本线面。
- 桥实测：见 §五（阻塞 + 补跑协议）。

## 八、文件清单

- `MomentLibraryLinks.swift`：SearchGramIndex 纯核心 + 登记三点 +
  增量同步 + 等价审计。
- `MomentLibrary.swift`：索引状态声明换代（帖表/脏集/摘除集/重建
  旗/同步账）。
- `MomentLibraryPersist.swift` / `MomentLibraryDeletion.swift` /
  `MomentLibraryLoad.swift`：写点登记落点。
- `MomentBridgeScenariosPerf.swift` / `MomentBridgeScenariosPerfSeed
  .swift`：SI 步（步表委托 + 步体 helper）。
- `MomentDiagCoverage.swift`：Diag 锚登记（SEARCH index sync /
  audit）。
- `verify_ios.sh`：[218] 新组 + PD142-3 / SD187-1 改判。
- `verify_ios_static_extract.py`：[218] 登记 TREE 集。
