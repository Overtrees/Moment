# 孤儿附件定删回收（fix_orphan_attachment_gc）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/feat_orphan_reclamation.md 取代


用户 2026-11-30 裁定：永久删除时回收孤儿附件字节，接受备份口径随之变更。本线落实审计报告 `audit_perf_data_20261130.md` 的 C-4 条目（定删只删备忘行 + FTS、附件行无删除路径、已永删备忘的图片字节进每份新备份）。基线 = 审计线分支 `fix/audit-perf-data-20261130` 尖（675f606），本线分支 `fix/orphan-attachment-gc`，worktree `~/workspace/Moment-orphan-gc`。不推送、不出包，随 0.9.81 候选同行。

同日主线同步产品变更（新增回收页：软删进回收页、回收页删除才是彻底删除；8 秒撤销窗到期自动真删将退役，定删入口收敛到回收页删除 + 桥/救援永删）：本线锚点按此对齐——回收落在**核心定删函数本身**，不挂撤销窗计时器路径（见 §2 衔接说明）。

## 1. 应然语义（裁定展开）

1. 触发点 = 永久删除落定；撤销窗结束真删、桥/救援永删同漏斗，不许只修一条。
2. 回收判据 = 全库零引用：附件被任一存活或待删（可恢复）备忘引用即保留；仅当最后一份引用随定删消失才回收源字节 + manifest 条目；派生缩略图（MediaThumbStore 同 fid）随源一并清。
3. 存量孤儿：定删触发全库扫描，历史孤儿随首次定删一并清；Diag 逐次记账回收件数/字节数。
4. 安全红线：引用扫描覆盖全部引用面（清单见 §3）；扫描失败/中断时宁可不回收（失败诚实、留痕待下次），不许部分回收后 manifest 与字节打架。
5. 备份口径变更如实入账（见 §5）。

## 2. 锚点：核心定删函数（两层单点）

| 层 | 锚点 | 形态 |
|---|---|---|
| 存储层 | `Store::remove_memo`（crates/storage） | 全库唯一定删函数；删行与回收在**同一事务**内落定（删备忘行 + FTS 行 → `reclaim_orphans_tx` → commit） |
| 端侧 | `Library.removeMemoWithReclaim(id:via:)`（MomentLibrary.swift） | 全 App 唯一允许直调 `lib.removeMemo(` 的位置（verify OG150-4 锁全文件恰 1 处）；收口回收账：缩略图随源清 + Diag 记账 |

现行三条定删路径全部改经端侧漏斗，无一旁路：

| 路径 | 调用点 | 备注 |
|---|---|---|
| 撤销窗结束 commit | `commitPendingDeletion` | AU127-2 锁点随之改指漏斗（摘登记仍在删除成功之后、失败重 arm 语义不变） |
| 启动再水化过期真删 | `reload(lib:)` 内过期支 | 只读态拦截支不动（仅隐藏、不删） |
| 直删 | `remove(_:)` | — |
| 桥/救援永删 | `BridgeWriteTools.deletePermanent` → `commitPendingDeletion` | 同路，无独立 FFI 直调 |

**回收页衔接说明**：回收页线的页面删除只要接 `removeMemoWithReclaim` 漏斗（或其下游的 `commitPendingDeletion`），即自动同享回收与记账，OG150-4 的「直调恰 1 处」锁对新调用方自动覆盖（新增直调 `lib.removeMemo(` 即红）。撤销窗退役时删的是 `commitPendingDeletion` 的计时器触发方，漏斗与存储层锚点均不动。Web/storage-worker 的 `sync_library` 删行路径不入回收：Web 上下文 attachments 表恒空（审计 C-3 已证附件永不进 SQLite），回收在该上下文无对象。

## 3. 引用面清单（扫描口径全表）

普查单点 = core `attachment_refs_in_memo_json(&Value) -> BTreeSet<String>`：走原始 JSON 全树递归，不经类型化模型（坏篇原文也要扫到；任一行解析失败即整次跳过回收，见 §4）。收集两路：任意层级对象上的 `fileId` 字符串键 + `items` 数组内的裸字符串元素；空串不算。

| # | 引用面 | 载体形态 | 覆盖路 |
|---|---|---|---|
| 1 | image 块 | `attrs.fileId` | fileId 键 |
| 2 | imgTextCard / imageTextRow | `attrs.fileId` | fileId 键 |
| 3 | gallery 块 | `attrs.items[]` 条目对象 `{fileId}` | fileId 键（递归入条目） |
| 4 | gallery 旧形 | `attrs.items[]` 裸字符串条目 | items 裸串路 |
| 5 | attachment 块 | `attrs.fileId`；条目形 items 同 #3/#4 | 两路 |
| 6 | 旧形顶层 fileId | 节点顶层 `fileId` 键（旧版式） | fileId 键（任意层级） |
| 7 | children 载体 | 旧形以 children 承载子节点/条目 | 递归全树 |
| 8 | 头像 | meta `avatars_json` 存 data URL 字符串，**不经 attachments 表** | 不在引用面内（核对结论：头像字节与附件表无关，回收不扰；storage 测试 `avatar_and_export_untouched_by_reclaim` 锁） |
| 9 | 首页封面 | 渲染时按文档序派生，无独立存储引用 | 不另列（其源即 #1–#5 的引用本体） |
| 10 | musicCard / link-card 封面 | 外部 URL，非 fileId | 不入面（URL 形不经附件表） |

非引用不误收（core 测试锁）：`url`/`href` 键、正文文本中出现的 "fileId" 字样、空串 fileId、musicCard 元数据均不入集。

## 4. 实现

- **core**（`crates/core/src/model.rs` + `src/lib.rs` 再导出）：普查函数如 §3；新增测试 `crates/core/tests/attachment_refs.rs` 三测（全载体形态覆盖、非引用不误收、去重与垃圾容忍）。
- **storage**（`crates/storage/src/lib.rs`）：`remove_memo` 改返回 `Result<ReclaimStats>`（`ids` 已排序 / `bytes` / `skipped`）。`reclaim_orphans_tx` 在删除同一事务内：① 全表逐行解析 memo_json 做普查——任一行 JSON 不可解析 → `skipped=true` 零回收、删除照常提交；② manifest 经 `manifest_parse_lenient` 读出——有存量而不可宽容解析 → 同样 skipped；③ 孤儿集 =（attachments 行 id ∪ manifest 条目 id）− 引用集，逐 id 删字节行 + 摘清单条目，有摘除才同事务回写 `manifest_json`；`bytes` 为被删行 `length(data)` 之和。回收写阶段 SQL 错误 → 整事务回滚、Err 上抛（删除报失败、走调用方既有保留登记/重 arm 自愈），绝不留半回收态。新增 `orphan_gc_tests` 六测：独有+存量孤儿同扫回收、共享引用留至最后一份、待删引用保留、扫描失败 skipped 而删除落定（坏行移除后下次恢复回收）、manifest-only 条目回收（计 0 字节）、头像与导出不受扰。
- **ffi**（`crates/ffi/src/lib.rs`）：`remove_memo` 改返回 `Result<String, FfiError>`，统计串 `reclaimed=N bytes=B skipped=0|1 ids=a,b,c`（与 import 统计行同形）。UniFFI checksum 随签名变更 25604 → **26537**，契约测试已同步；bindings 以 bindgen 工具对新静态库重生回拷（diff 恰限 removeMemo 面：返回 String + checksum + doc 注释）。
- **Swift**（MomentLibrary.swift）：漏斗 `removeMemoWithReclaim(id:via:)` + `parseReclaim` 按键扫描解析；回收 n>0 时逐 fid 调 `MediaThumbStore.remove(fid:)` 并落 Diag info 行 `ATTACH reclaim memo=<id> n=<n> bytes=<b> ids=<csv>`；skipped 时落 warn 行 `ATTACH reclaim skipped memo=<id>（引用扫描未成，孤儿保留待下次定删）`。
- **桥景**（MomentBridgeScenarios.swift）：新景 `attachment_gc_roundtrip`（write 族、containsHighRisk=true、requiresUserDirective=true，与 delete 系同严）。三夹具：A（image 独有 att-uitest-oa + gallery 共享 att-uitest-ob）、B（image 共享 ob）、C（attachment 独有 att-uitest-oc），附件均经 `putAttachment` 带名落库。步序：快照 → 建具落附件验在位 → 软删 A → 轮询窗口定删（同验本步窗口内 ATTACH reclaim 行含 oa）→ 断言 oa 字节+名册同消、ob/oc 保留 → 软删 B → 定删（reclaim 行含 ob）→ 断言 ob 回收 → 软删 C → 断言 C 在待删集且 oc 保留（待删保留负对照）→ 恢复 C（最近待删守卫）→ 断言 C 回列表、oc 仍在。收尾 sweep 删 C 时 oc 经同漏斗回收（run 内不断言）。

## 5. 备份口径变更（前后差异）

| 面 | 变更前 | 变更后 |
|---|---|---|
| 导出收录 | attachments 全表入包，含已永删备忘遗留的孤儿字节与无主条目——每份新备份都带全部历史孤儿 | 导出面本身仍全表（`export_backup` 不裁剪，避免误伤共享件），但定删落定时孤儿已回收，稳态下全表 ≈ 引用集；导出不再带已回收孤儿 |
| 存量孤儿 | 永久滞留表内、随每份备份复现 | 随任一次定删全库扫描一并清掉；仅「导入旧备份带入 → 下次定删之前」的窗口内暂存于表内、随包一次，之后不再复现 |
| 待删篇附件 | 不删（窗内可恢复） | 不变——待删行在表内、其引用在回收判据内照常保留 |

`export_backup` 注释与 `export_attachments_cover_whole_table_by_design` 测试注释已按新口径改写（测试本体不经 remove_memo、断言不变仍成立）。

## 6. 断言（verify_ios.sh）

- 新增组 **[150] OG150**（python 普查形态）：OG150-1 存储漏斗单点（同事务形态 + 逐 id 删行只在回收子程）；OG150-2 FFI 回串四键；OG150-3 普查两路标记（fileId 键 / items 裸串 / 空串排除 / 递归）；OG150-4 Swift 漏斗单点（直调恰 1、漏斗使用恰 4 = 定义 + 三路径、缩略图与记账行在漏斗段内）；OG150-5 全表扫描无 deleted 谓词 + skipped 双路 + manifest 同事务回写；OG150-6 桥景注册/分发/断言名在位。
- 改判：B27-2 场景基数 14 → **15**（attachment_gc_roundtrip 入册，沿革注已补）；B67-6 高危声明 8 → **9**（同沿革）；AU127-2 定删调用形态改指漏斗（机制不变：摘登记在删除成功之后）。
- 负对照实跑：临时把漏斗内 `MediaThumbStore.remove(fid:` 改名后单独跑 OG150 普查块，恰红 `OG150-4 funnel marker missing: MediaThumbStore.remove(fid:` 一项，余项不误伤；恢复后全绿。行为面负对照在单测内（共享/待删/skipped 三测即负对照形态）。

## 7. 验证结果

- cargo：`moment-core` 普查测试 3/3；`moment-storage` 全套绿（含新增 GC 六测 6/6、既有导出全表测试不变通过）；`moment-ffi` 全套绿（契约 checksum 已更新）。全量复跑数字见文末补记。
- swiftc -parse：MomentLibrary.swift / MomentBridgeScenarios.swift / bindings moment_ffi.swift 三件全过（中途修一处：插值内转义引号不合法，已改未转义形）。
- verify_ios.sh 双跑对基线：本线 898 ✓ / 基线（审计尖原样）897 ✓，差恰为 OG150 一条；红集逐字一致 = 6 条无产物环境红（ipa 不存在、Assets.car、开屏两件、语言包、SG49-4 样本），零新红；PD73 棘轮未动（新组在扫描截止行之后，B27-2/AU127-2 改动经全跑确认不触发棘轮）。
- 桥景 `attachment_gc_roundtrip` 为静态落码 + verify 在册锁，**未实跑**——须随 0.9.81 组版装机后经桥实跑判读（场景单 run 含两次 8 秒撤销窗等待，约 30 秒量级，在 120 秒硬顶内）。

## 8. 证据分级

- **proven**（代码实证 + 测试/断言实跑）：定删漏斗单点（FFI removeMemo 三调用点全在 Swift 漏斗上游、storage remove_memo 为唯一删行函数）；普查两路覆盖 §3 清单 #1–#7（core 测试逐形态）；共享保留、待删保留、skipped 不回收、manifest-only 回收（storage 测试）；备份口径差异（导出测试 + 注释对齐）；checksum 与 bindings 一致性（契约测试 + verify [6] 双向核对随全跑通过）。
- **inferred**：桥景步序与断言在真实设备上的时序（窗口定删 poll 20 秒窗、reclaim 行落在本步窗口内——依据 commit 内记账先于摘登记的代码序推断，未经真机跑证）。
- **unknown**：MediaThumbStore.remove 的异步清桶在定删高频连发时的完成时序（其自身队列 + LRU 兜底，源字节回收不依赖它）；回收页线接漏斗的具体形态（待其落码后以 OG150-4 复核）。

## 9. 留账

- 桥景实跑判读随 0.9.81 组版线执行；若 reclaim 行窗口归属在真机上漂移（步界与 flush 时序），改以 run 级窗口复核记账行，不放宽字节/名册断言。
- Web 端无对应回收（附件不入 SQLite，见 §2）；Web 备份 ZIP 的孤儿口径不在本线范围。

## 10. 接管复核补记（收官复核，独立重跑）

前任落码后无回报结束、改动全未提交；本节为接管复核的独立验证账（不采信前任自记数字，逐项重跑）：

- **审查结论**：实现与任务口径逐项对位，未发现实质缺陷，未改前任实现一行。复核面：storage 同事务形态（删行 → 回收 → commit、回收写失败整事务回滚）、skipped 双路（坏行 JSON / 清单不可宽容解析）、待删保留（全表扫描无 deleted 谓词）、两面同摘（字节行 + 清单同事务回写）；Swift 漏斗全树普查 `.removeMemo(` 恰 1 处且在漏斗内；普查键名变体普查——序列化面只有 `fileId` 一名（`file_id` 仅 Rust 字段名、serde rename 回 `fileId`），Node 顶层字段（url/status/meta/name/image 等）无第二附件 id 载体键，meta 子树由全树递归覆盖。
- **cargo test**（rustup 钉 1.99.0，`--workspace`）：exit 0，21 个测试二进制全 ok、零失败；新测在名单内实跑——core census 3/3、storage orphan_gc 6/6、ffi `checksum_contract_matches_bindings` ok（26537 与 bindings 双向一致）。
- **verify_ios.sh**：本线双跑均 898 ✓ / 6 ✗；基线（审计尖 675f606 原样）897 ✓ / 6 ✗，红集逐字同集（6 条无产物环境红），增量恰 OG150 一行，零新红。
- **负对照（独立补跑，双变异同跑）**：漏斗内 `MediaThumbStore.remove(fid:` 改名 + 普查 `k == "fileId"` 改名 → verify 897 ✓、OG150 FAIL 恰列两项预期红因（OG150-3 census marker / OG150-4 funnel marker）、余无新红；还原后两文件 md5 与变异前逐字一致（859e74c2… / 5f6f6fdb…）。
- 提交分笔：core 普查 / storage 回收 / ffi+bindings / Swift 漏斗 / 桥景 / verify / docs 七笔。
