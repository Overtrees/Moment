# 备份 ZIP 50MiB 上限顶穿根治（fix_backup_zip_cap）

## 一、实证与定性

2026-11-29 桥验收 proven：用户真实库的备份 zip 达 52,341,759 B（08:16
末次成功快照）后继续加照片越过 50MiB，Diag 三种 reason
（uitest_run / scenario:snapshot_restore_drill / notes_soft_delete）
同错 `Store("backup too large: zip file")`，全部「写前快照」路径被拒：
桥 uitest 写场景、软删/永删、快照恢复、桥写工具；0.9.71 遗留 6 个夹具
孤儿因此删不掉。

源码定性（通读 backup_zip.rs 全量 + 全消费面后）：

- **写侧没有上限**：`write_backup_zip` 整包内存构建（Cursor<Vec<u8>>）、
  无任何体积检查，52MiB 的 zip 每次都成功写出。
- **顶穿点在读侧**：`read_package` 首行 `bytes.len() > MAX_ZIP_BYTES
  (50MiB)` 即 `TooLarge("zip file")`。快照链是「铸造 → 立即 validate
  回读入册」（MomentBridgeTools.takeSnapshot → FFI validate_backup →
  read_backup_zip_migrated），自产 zip 被自己的校验拒掉，快照门随之
  全灭。恢复链（bridgeRestoreFromSnapshot 的 validate + import）同路。
- **用户备份同病**（原 inferred、本次代码实证升 proven）：导出能写出
  >50MiB 的 zip，但导入面（stageImport 的 validate、commitStagedImport
  的 import）走同一读侧——用户备份自此「只出不进」，越限当天起不可恢复。
- **上限性质**：四限（整包 50MiB / 条目 3000 / 单文件 50MiB / 解压总量
  200MiB）是原版备份校验沿用的防滥用限额，不是格式约束（ZIP 格式与
  本构建器均无 50MiB 边界）、也不是传输约束（现行链路无一处按 50MiB
  分片或拒收）。其中**整包压缩字节数不是风险维度**：字节在读函数被
  调用时已整段驻留内存（调用方 fs::read / 字节直传），压缩体积与解压
  膨胀风险无关——膨胀风险由「解压总量」计账单独管辖。整包限额唯一
  的实际作用，就是在库长过 50MiB 当天把全部自产包判死。

## 二、方案（构建器单点分级，不逐消费方打补丁）

判据：库随真实使用只增不减，任何加在自产面的固定上限必然再顶穿；
要让上限问题结构性消失，只能按**出处**分级——出处在调用点声明、
限额在 core 解析器单点执行。

core `backup_zip` 新增 `BackupReadPolicy`，`read_package` 一处收口：

| 读取面 | 入口 | 限额 |
|---|---|---|
| External（外来文件） | `read_backup_zip` / `read_backup_zip_migrated`（签名不变） | 条目 3000 / 单文件 50MiB / 解压总量 200MiB（解压炸弹三限保留）；整包字节限额删除 |
| Own（自产包） | 新增 `read_backup_zip_migrated_own` | 不限额（结构校验、旧形态归一、validate-then-swap 全量校验逐项不变） |

- 整包 50MiB（MAX_ZIP_BYTES）整项删除，两面都不再存在：对外来面它
  同样不成立——用户自己导出的备份经文件选择器回导是备份功能的一半，
  留它则用户备份继续只出不进；炸弹防线由三限承担（小包解压成大内存
  的放大比正是三限的管辖域）。
- 写侧保持不限额（有意）：导出函数被快照铸造与用户导出共用，写侧
  设限等于把顶穿点搬回铸造点；防护属于读侧。
- `TooLarge` 改载完整句子（构造点按限额常量拼「哪个维度 + 上限
  多少」，如 `attachment over the 50 MiB per-file limit`）：导入失败
  时该串经 FFI Store 错误直达 ErrBadge 详情与 Diag，是用户实际看到
  的错误文本，不再是 `backup too large: zip file` 裸串。

消费面接线（各自只声明出处，限额逻辑零外溢）：

| 消费点 | 面 | 变更 |
|---|---|---|
| storage `import_backup` / `import_backup_bytes` | External | 不变（内部收拢到 `import_backup_impl(own=false)`） |
| storage 新增 `import_backup_own` | Own | 与 import_backup 共用 impl 与 apply_package，validate-then-swap 不动 |
| FFI `validate_backup` / `import_backup` | External | 不变（用户导入：Swift stageImport / commitStagedImport） |
| FFI 新增 `validate_backup_own` / `import_backup_own` | Own | 契约表 23 → 25 项（新值 16934 / 56110）；bindgen 已重跑回拷 bindings（diff 纯增量、modulemap 无变化），verify_ios.sh [6] 文案同步 25 项 |
| Swift `takeSnapshot` / `snapshotZipMemoCount`（MomentBridgeTools） | Own | validateBackup → validateBackupOwn |
| Swift `bridgeRestoreFromSnapshot`（MomentApp） | Own | validate/import → Own 变体；doc 注释同步 |
| Web settings 导入（read_backup_zip_migrated） | External | 签名未动、零变更；Web 无快照机（桥为原生专属），其导入皆外来文件 |

格式与兼容零变更：写侧一字未动，存量备份（含 >50MiB 的现行用户
备份）经 External 面可直接回导（整包限已删、三限内）；导入校验与
单事务换库口径未动。

## 三、断言账

core（crates/core/tests/backup_zip.rs 新增 3 测）：

- `zip_over_old_50mib_cap_roundtrips`：3×18MiB 不可压缩附件造
  ≈54MiB 整包（断言 >50MiB），External 与 Own 两面回读逐字节等值。
- `external_limits_still_reject_bombs`：单文件 51MiB / 条目 3001 /
  解压总量 205MiB 三形逐一被拒，且错误串含上限数字（50 MiB /
  3000 / 200 MiB）——外来防线在位 + 错误可读双锁。
- `own_policy_reads_what_external_rejects`：同三形在 Own 面逐一
  读回且内容等值——快照/恢复的结构前提。

storage（lib.rs 新增 1 测）：`own_import_accepts_oversize_snapshot_
external_rejects`——同一份 51MiB 单附件 zip，import_backup 拒、
import_backup_own 收且附件逐字节落库：分级接线在 storage 入口锁死。

ffi：契约测试 +2 项（25 项与 bindings 期望集逐值相等，本机实测
双向集合一致）。

负对照（实跑记录）：

1. 在 read_package 回植整包 50MiB 检查 →
   `zip_over_old_50mib_cap_roundtrips` 恰红，还原复绿。
2. 把 Own 的 enforces_limits 翻为 true →
   `own_policy_reads_what_external_rejects` 恰红，还原复绿。

全量自检：cargo test -p moment-core / moment-storage / moment-ffi
全绿（core 含新 3 测、storage 含新 1 测、ffi 含 25 项契约）；
cargo check --workspace 通过（Web 端零变更编译不受影响）。

## 四、装机验证格（归 0.9.74 装机窗）

1. 桥写场景恢复跑：任一 uitest 写场景（如 gallery_add_append）
   不再 snapshot_failed、完整跑完。
2. 软删一件 0.9.71 遗留夹具孤儿成功（写前快照门恢复的直接证据）；
   其余 5 件孤儿随之补清。
3. 用户备份导出一次 + 回导（或 validate）一次成功：现行 >50MiB
   真实备份只出不进的状态解除。
4. safe_mode_drill 等被快照门挡死的 §四结转格随批复跑。

## 五、留账

- 解压总量 200MiB / 单文件 50MiB / 条目 3000 三限对外来面保留：
  它们管的是解压放大比而非库规模；若日后用户要导入自有渠道的
  超限大包（如单视频附件 >50MiB），按实报再议外来面口径，不预改。
- 整包内存构建（写侧 Vec<u8>、读侧成包驻留）是现行构造的固有
  内存阶梯，与库规模同阶、非本次顶穿因；流式化属另一量级改造，
  无实报不动。
