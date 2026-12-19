# 备份写侧流式化（线F · 2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

审计留账项 D-C1（audit_dev_dimensions_20261203）的根治：备份**导入**侧早已流式（validate-then-swap 单事务换库），**写侧**（导出 ZIP 生成）仍整包在内存构建。本线把写侧整链改为流式写出，峰值内存与包大小解耦；格式口径不变，与现行导入链双向互通。

分支 `feat/backup-streaming-write`（自 main `ccaed8d5` 切出）：验收测试先行 `08a80aba`、整链流式化 `5c891eaf`。

## 一、登记：改前整包驻留面（三侧逐一）

| 侧 | 位置 | 整包驻留形态 |
|---|---|---|
| Rust core | `crates/core/src/backup_zip.rs` 的 `write_backup_zip` / `write_backup_zip_with_quarantine` | 入参全量 `BTreeMap<String, Vec<u8>>`（全部附件字节驻留）+ 出参整包 `Vec<u8>`（整只 ZIP 再驻留一份）——双层整包驻留，文件头注释自述留账 |
| storage / 原生 | `Store::export_backup`（`crates/storage/src/lib.rs`） | 全表附件 BLOB 装入内存图 → 整包构建 → `fs::write`；FFI `export_backup(zip_path)` 仅转调，Swift `MomentLibraryBackup.swift` 只调 FFI、无自有组包（注释自述「整包 FFI」） |
| Web | `apps/web/src/settings.rs` 的 `handle_export` | `persist::get_all_attachments()` 全量取回 + 整包构建；其后 provider 以整包字节为 Blob/分享边界（该边界的一份驻留是下载/分享 API 的固有形态，见残留登记） |

## 二、设计（流式写出，口径不变）

- **core**：新增 `AttachmentSource`（与既有 `AttachmentSink` 对偶：`ids()` 枚举 + `open(id)` 拉流）；新增 `BackupZipWriter`——构造时先写定型条目（memos → manifest →［quarantine］），`write_attachment(id, reader)` 逐条以 `io::copy` 压入，`finish()` 交回目标写入器；`write_backup_zip_to` 以同步来源一次性驱动。旧 `write_backup_zip` / `write_backup_zip_with_quarantine` **整组删除**（尾巴清零：全部消费方与测试已迁移，全仓 grep 零残留）。
- **storage**：新增 `SqliteAttachmentSource`——ids 先行枚举，附件字节经 rusqlite `blob_open` 增量读（`attachments` 为普通 rowid 表，导入侧已有同形用法）；`export_backup` 改为 ZIP 直落 `.tmp` 文件 + `BufWriter`，原子 rename 与失败清 tmp 的既有口径不变。
- **Web**：`handle_export` 改走新增 `build_export_zip`——附件 id 排序（与旧 `BTreeMap` 条目序一致）后逐份 `get_attachment` 喂组装器；取不到的跳过并记 Diag（与旧口径同义：旧图里本就只有存在的附件）。`persist::get_all_attachments` 与 `idb::get_all_attachments` 经全仓 grep 确认零消费方后**双层删除**，persist 模块文档同步。
- **格式口径逐项同形**：条目序（memos → manifest → quarantine → 附件升序）、Deflated 压缩、定型条目字节（模型序列化，既有测试锁）均未动；导入侧一行未改。

## 三、断言账（机制锁 + 负对照）

新增 `crates/storage/tests/backup_streaming.rs` 两断言（先于实现落码、对旧实现先行验证）：

1. **峰值内存解耦**：夹具 4 份 × 32MiB 噪声附件、成品包约 120MiB，导出全程进程 VmHWM 增量须 < 48MiB。
   - 改前（旧实现跑新断言）：增量 **157 MiB**，断言如设计失败；同轮全等对账通过（行为基线成立）。
   - 改后（tree 强制重编实测）：增量 **0 MiB**（包 120 MiB），通过。
2. **写→读回全等对账**：导出包经现行导入链（`validate_backup_zip` + import）读回新库，`library_hash`、篇数、每份附件逐字节全等——同时证明「新包被现行导入链完整读回」；「旧包仍可导」由导入侧未动 + 既有导入测试全过覆盖。

core 侧新增三断言：生成器来源驱动、条目序与旧组装同形、文件目标写出。既有备份测试（core `backup_zip.rs`、storage 内 oversize、`native_pipeline`、`phase2_sync`、`native_fixture`、`stock_isolation`）全量迁移至新 API 后通过。

**量测陷阱记账**：改后首轮单跑曾复现 156MiB——定因为多线共享 `CARGO_TARGET_DIR` 跨 worktree 指纹串扰、测到旧二进制；`cargo clean -p moment-storage -p moment-core` 强制重编后复测 0MiB。量测结论只认强制重编后的读数，此坑与审计「证据与门禁执行面」主题同类，登记在此备查。

## 四、回归账（tree 全量）

- STEP1 全量（core + storage + ffi）：**210 passed / 0 failed**，含 `backup_streaming` 两断言与 ffi checksum 契约（本线无 FFI 签名变更，`export_backup(zip_path)` 签名原样）。
- Web 单测：**117 passed / 0 failed**；`moment-web` wasm check 本地与 tree 均 exit 0；本地 `cargo check`（core/storage/ffi `--all-targets` + web host）零 error。
- `verify_rustweb.sh`：源级检查 **196 ✓**；✗ 仅 dist 产物缺失项（新鲜 worktree 无构建产物，属环境项、非代码失败）。
- verify_ios 全量未在本线单独跑：本线零 Swift 改动、零 FFI 签名变更，iOS 侧消费面只有 FFI 一点且契约测试已过；随下一组版冒烟覆盖，登记备查。

## 五、数据四维交代

- **实时性**：导出为一次性写出，无缓存/驻留态，不涉收敛。
- **准确性**：写出内容与库当前真值逐字节对账（读回哈希全等断言锁）；条目序/压缩/定型字节与旧组装同形，导入侧判读不变。
- **完整性**：附件集合口径与旧实现一致（storage 全行 / Web 全 key，含未被备忘引用的附件）；失败路径 `.tmp` 清理与原子 rename 口径不变，不留半包。
- **可靠性**：来源拉流失败/附件缺失均有确定性处置（storage 报错上抛、Web 跳过 + Diag 记行）；峰值断言带改前负对照（157MiB 恰红）锁机制而非锁文本。

## 六、残留登记

- Web provider 边界（Blob/分享）仍有一份整包字节驻留——是浏览器下载/分享 API 的固有形态，与「组装期双层整包」性质不同；如需再降须改分块下载通道，另行立项。
- Web 侧 `handle_export` 的浏览器端到端（OPFS 逐份取回 → 下载落盘）未在本线实跑（编辑页导出冒烟不覆盖设置页备份导出路径）；建议随下一次 Web 部署批以设置页备份导出点按复验，或补一条专用探针。
- 审计报告 D-C1 条目本身未回写销账注记（避免与并行线同文件冲突），以本报告为该项的根治凭据，待主线合流时统一回填。
