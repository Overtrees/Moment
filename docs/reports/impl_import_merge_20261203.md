# 合并导入 + 差异预览落地报告（产品审计 P-05，2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

## 一、任务与口径

现行导入为整库替换（validate-then-swap）。本线新增「合并」模式与替换并列于导入确认面：

1. **差异预览**：解析备份包后先与现库对账出计数（新增 / 同 id 同内容跳过 / 同 id 异内容冲突逐篇列出），用户确认才落。
2. **合并语义**：新增篇并入；同内容跳过；冲突篇默认保留现库，备份篇以副本（新 id、标题带来源标记）并入，不静默覆盖；附件按 fileId 去重并入，字节冲突保留现库字节，不产生孤儿（清单条目只为已落库字节登记）。
3. **替换模式保持现行不变**，两模式在导入入口（确认弹窗/底表）并列：合并为主钮、替换为副钮。

落点：Rust core 单点（分类与变换语义）+ storage 落库 + FFI 三方法 + 双端 UI 接线。工作区 `Moment-import-merge`、分支 `feat/import-merge`（基 main ccaed8d5），合入 main 由协调侧处置。

## 二、落点清单

| 层 | 文件 | 内容 |
|---|---|---|
| core | `crates/core/src/merge.rs`（新，含 9 单测） | `plan_merge` 分类计划、`merged_manifest`、`merged_avatars`、`MergePreview/MergePlan`（Serialize camelCase 供 FFI JSON） |
| core | `crates/core/src/lib.rs` | 注册 `pub mod merge` + 再出口 |
| storage | `crates/storage/src/merge.rs`（新） | `Store::preview_merge_backup / apply_merge_backup / cancel_merge_backup`、附件流式字节比对、`MergeStats` |
| storage | `crates/storage/src/lib.rs` | `Store.pending_merge` 字段；替换导入两入口开头清待决计划 |
| storage 测试 | `crates/storage/tests/merge_import.rs`（新，4 测） | 对账/冲突夹具/取消回滚/幂等/空库收口 |
| ffi | `crates/ffi/src/lib.rs` | `preview_merge_backup / apply_merge_backup / cancel_merge_backup` 三方法；契约断言 27→30（checksum 23702/39874/58975）；FFI 往返测试 1 |
| bindings | `apps/ios/bindings/moment_ffi.swift` 等 3 文件 | bindgen 对新静态库重生回拷，diff 仅三方法增量 |
| verify | `apps/ios/app/verify_ios.sh` | DB208-4 契约计数 27→30；新增 DB208-4b 合并面接线锁 |
| 五语 | `apps/web/lang/*.json` ×5 | 新键 7：`backup.import_merge / backup.import_replace / backup.merge_summary / backup.merge_conflicts_title / backup.merge_copy_suffix / backup.hist_merged / status.merged` |
| 原生 UI | `apps/ios/app/MomentLibraryBackup.swift` | `MergePreviewInfo` 镜像、`previewStagedMerge / commitStagedMerge / cancelStagedMerge` + backupQueue 异步包装、记账 kind=`merge` |
| 原生 UI | `apps/ios/app/MomentSettingsBackup.swift` | stage 后接预览；底表合并态：摘要文案 + 冲突清单（截 6 折余数）+ 合并主钮/替换副钮/取消弃计划；历史标题与徽章映射 merge |
| Web UI | `apps/web/src/settings.rs` | 校验后收集形态重解析算计划；弹窗合并态同形（摘要/冲突清单/双钮）；`apply_merge_import` 组装合并快照走 `persist::save_all`；历史 type=`merge` |

## 三、合并语义细则

- **相同判定**：Memo 模型全等（`PartialEq`），不用 JSON 字符串比——Swift 编码的 memo_json 键序/缺省形可能与 Rust serde 不同，字符串比会把同篇误判冲突。
- **副本 id**：确定性派生 `{原id}-bak-{fnv1a64(备份篇规范形):016x}`；被占且内容不同续 `-2/-3`；被占且全等记 `already_merged`（重复合并同一备份幂等，零新增）。
- **副本标题**：原标题 + 本地化后缀（五语键 `backup.merge_copy_suffix`，调用方按当前语言传入 core/FFI）；无标题篇以标记本体（trim 后）为标题。
- **附件分类**：调用方预比对同 id 字节（storage 走 blob 与暂存文件逐块流式比对，长度先行；Web 走全量字节比），结果集 `same_attachment_ids` 告知 core；集外同 id 一律按字节冲突处理——保留现库、预览点名。
- **清单合并**：现库为底；只为已落库字节（新增 + 重复补登）登记备份条目；字节冲突与未落库条目不登记（无孤儿）。
- **头像合并**：现库为底；插入篇头像随迁（副本篇改键到副本 id）；备份侧头像不覆盖现库；备份侧无头像对象时现库头像原样保留（回归测试锁，见 §五）。
- **种子收口**：与替换导入同纪律——合并前库为空且有篇并入时同事务/同批盖 `moment_seed_demo_backfill_v1`；非空库合并生命周期旗不动。
- **预览只读**：preview 不落库（storage 侧唯一附带写是现库取数走容错列表时对存量坏行的既有隔离记账，非合并引入）；cancel 弃计划 + 暂存整目录回收，活库零触碰。

## 四、数据四维交代

- **实时性**：合并落库后双端都走既有收敛面——原生 `reload` 呈现重载 + 媒体整库失效广播；Web `data/manifest` 信号更新 + `gen+1` 触发全页重渲。不靠重进页面。
- **准确性**：分类以模型全等与字节全等为真值口径；冲突恒保留现库（备忘内容与附件字节双面），副本是新增行不触碰原行；预览计数与落库统计同源（`MergeStats::from_preview` / Web 取计划预览计数），呈现即落库真值。
- **完整性**：不丢（现库篇/附件/清单/头像全保留为底）、不串（副本新 id、头像改键跟随）、不外加（清单只登记已落库字节；插入篇经 seen 守卫/Web 组装防线不重复并入）；暂存区随计划同生共死，取消/顶替/替换导入都回收，无孤儿文件。
- **可靠性**：原生/storage 侧单事务落库（插篇+插附件+清单+头像+种子戳同事务，中途失败整回滚）；Web 侧经 `persist::save_all` 既有双写镜像单点。预览后取消零变更由库哈希断言锁（storage 集成测试）。失败面如实报错：无待决计划 apply 报错、只读句柄 apply 拒绝、预览失败双端回落替换单钮且 Diag/ErrBadge 留痕（不静默、不假成功）。

## 五、断言账

- core 单测 9：分类（新增/相同/冲突）、附件三分类、清单只登记已落库字节、头像改键与保留、重复合并幂等、无标题副本标记、副本 id 撞名续号、**头像缺失不抹现库（负对照回归）**。
- storage 集成测试 4：合并对账（篇数 2→4、附件 3、冲突篇逐值不动、副本标题/正文、附件字节冲突保留现库、清单条目名保留现库）、预览后取消零变更（library_hash/篇数/附件集逐项 + 取消后 apply 报错）、重复合并幂等（哈希不变）、空库合并盖种子戳。
- ffi：往返测试 1（预览 JSON camelCase 形态与 Swift Decodable 对齐、统计行键齐、cancel 后 apply 报错）；checksum 契约 30 条全过。
- verify：DB208-4 计数改 30、DB208-4b 新锁（FFI 三方法 + bindings 签名 + core/storage 合并文件在位）。
- i18n 深检：538 键占位符五包齐平、新键零僵尸（双端引用面命中）。
- 本机编译级自检：core/storage/ffi `cargo test` 全绿；Swift 双文件 `swiftc -parse` 净；Web `cargo check --target wasm32-unknown-unknown`（结果见下方回填）。

- Web wasm 检查：`cargo check -p moment-web --target wasm32-unknown-unknown` 通过（首轮 4 处借用错误——弹窗主钮 handler 内 if-let 临时守卫与块内 `set` 冲突——已以「克隆先绑定出守卫作用域」根治，复检零 error）。
- 全仓复跑（core+storage+ffi）：全套零失败（core lib 77、storage lib 与集成各套、ffi 9、merge_import 4）。

## 六、已知边界与交接

1. **原生真类型检未做**：按机位分工，原生全量类型检/组版冒烟在 tree 随 0.9.106 组版执行（本机只做语法检）。重点看两处：`MomentSettingsBackup` 新增 helper 方法内 escaping 闭包对 `ui/library` 的捕获、`MergePreviewInfo` 与 FFI JSON 的字段对齐（已由 ffi 往返测试锁 JSON 形态）。
2. **计划时点口径**：合并计划在预览时对账；预览→确认之间若库被其它路径改动（原生桥 ops / Web 另一标签为独占口径不存在），落库以计划为准（插入按 id、冲突不覆写现行——storage 侧插篇走 `insert_memo` 的 REPLACE 语义仅对计划内 id 生效）。弹窗/底表模态期内用户无其它改库路径，风险面仅桥 ops 并发，登记备查。
3. **与线 F（备份写侧流式化）交叠**：本线只动导入面（core/merge 新文件、storage/merge 新文件、storage lib 的字段与两处清计划钩子），未碰 swap/写侧与导出路径；storage/lib.rs 的改动为加字段与两行清钩子，线 F 若同动该文件需协调合并顺序。
4. **Web 部署**：本线只落码不部署，Web 上线随协调侧下一部署批。
5. **呈现口径差**：Web 冲突清单用行内样式（与同文件历史行既有形态一致）；全局样式表口径如需收编，归样式线统一处置。
