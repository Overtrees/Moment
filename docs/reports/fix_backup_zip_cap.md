# 备份 ZIP 50MiB 上限顶穿根治（fix_backup_zip_cap）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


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

## 六、追加裁定：三限全删 + 流式内存模型根治（2026-11-29 同日第二笔）

§五留账第一条被用户同日裁定推翻：**用户导入面三限（条目 3000 /
单文件 50MiB / 解压总量 200MiB）全删、无限制**，与自产快照同口
径；且防爆不靠体积门——**无限制与防爆并存、防爆从根解决、不打
补丁**（用户钉死）。交付物因此不是「删完三限」，而是把导入的
内存模型换掉：删门 + 流式化同笔完成。本节为本批现行口径，
§二的分级方案与 §五第一条自此 supersede（沿革保留不删）。

### 6.1 体积门普查全集（删的是全集）

全仓体积拒绝点只在 core 解析器一处、四道检查：条目数
（read_package 入口）、单附件大小与解压总量（附件读环）、单文
本条目大小（read_entry）。storage / FFI / 原生 stageImport /
commitStagedImport / Web backup.rs 与 settings.rs 导入链均无自
有体积门（逐面 grep 实证）。四道检查连同三常量
（MAX_ENTRIES / MAX_ENTRY_BYTES / MAX_EXPANDED_BYTES）、
TooLarge 错误变体与「backup too large」文案整组删除，grep 零残
留（仅模块头与测试注释的沿革叙述提及旧名）。

### 6.2 新内存模型（判据：内存占用与包体积解耦）

- **解析器增量读**：`read_backup_zip_from` /
  `read_backup_zip_migrated_from` 取 `R: Read + Seek`（文件或
  游标），ZipArchive 增量读；旧 `&[u8]` 整包签名退役、无双轨。
- **附件经 sink 边解边走**：`AttachmentSink` 是唯一附件出口——
  解析器逐条目把解码流（外包计账读头）交给 sink，自身不持有
  任何附件字节。sink 契约 = 读尽 reader（读尽时 zip 层完成
  CRC 校验，损坏在此报错）。
- **原生落暂存**：storage `StagingSink` 以 64KiB 有界缓冲把附
  件落暂存文件（序号命名，条目 id 不进路径）；暂存区
  `StagingArea` 在源 zip 旁建、Drop 整删。入库走
  zeroblob + SQLite blob 增量写（rusqlite `blob` feature 两面
  同开），附件字节从暂存文件逐块过 blob 通道，不整份进内存。
- **计账不设门**：`BackupStats`（条目数 / 解压总量 / 附件数 /
  附件字节）在计账读头单点累积，随 `ImportStats` 与 FFI 统计
  行（新增 `expanded=` 键，Swift 逐键解析兼容）入账、Web 导入
  两处入 Diag；任何数值不作拒绝判据。
- **validate-then-swap 不变**：全包校验通过才进单事务换库；
  中途失败/中断只弃暂存，活库不动（断言见 6.5）。
- **驻留边界（如实登记）**：memos.json / manifest.json 两文本
  条目整条驻留（备忘文本量级、结构累积对象本体）；附件永不
  整包驻留。写侧 export 仍整包内存构建（write_backup_zip +
  storage export 的附件 BTreeMap）——导出是用户主动触发的单
  向产出、不构成校验门，其流式化留账不变（§五第二条口径延
  续到写侧）。

### 6.3 包形态变更与消费方清单

`BackupPackage` 改为泛型 `BackupPackage<T>`：附件图
`BTreeMap<String, T>`，T = sink 交回的句柄；新增 `stats` 字段。
消费方全量迁移、无双轨：

| 消费方 | sink | T | 备注 |
|---|---|---|---|
| storage import_backup（文件） | StagingSink | StagedAttachment | 暂存旁建 + blob 增量写 |
| storage import_backup_bytes(store=true) | StagingSink（temp） | StagedAttachment | Worker 桥/演练台 |
| storage import_backup_bytes(store=false) | CountingSink | u64 | 只校验计数、附件不落库（Web 文件式口径不变） |
| FFI validate_backup | CountingSink（文件直读） | u64 | 整包 bytes 驻留同消 |
| Web settings 校验（文件 onchange） | CountingSink | u64 | 见 6.4 口径差 |
| Web settings apply_import | CollectingSink | Vec<u8> | 见 6.4 口径差 |
| core/storage 测试 | CollectingSink / 探针 / 文件 sink | 各 | 往返对账与结构证据 |

storage `apply_package` 收口为 `swap_library(backup, manifest,
Option<&暂存图>, stats)` 单点，import 两路共用；ImportStats 增
`entries` / `expanded_bytes` 两计账字段（加字段、既有读面不
动）。

### 6.4 Web 面口径差（如实登记，不假装一致）

- 输入 bytes 驻留是浏览器 File API 的形态（文件本体整段进
  内存），平台决定、非解析面问题。
- 校验面与原生同口径：流式读 + 计数 sink，附件不驻留。
- apply 面差一格：`persist::save_all` 以整份字节为输入单位
  （其内逐份写 OPFS），故 apply 走收集 sink——解码仍逐条目
  增量，但附件字节在 sink 侧累积（与改前行为等值、不劣化）。
  待 persist 层有逐份流式入口时再收口，本批不扩面。

### 6.5 分级收口（尾巴清零）

External/Own 分级既已无差别，整组退役：core
`BackupReadPolicy` 与 `read_backup_zip_migrated_own` 删除；
storage `import_backup_own` 与 impl 分流删除；FFI
`validate_backup_own` / `import_backup_own` 删除、**契约回 23
项**（bindgen 重跑回拷，modulemap 无变化；validate/import 因
doc 更新 checksum 改判 63050 / 981，ffi 断言表同步）；Swift
四点（bridgeRestoreFromSnapshot 的 validate+import、
takeSnapshot 与 snapshotZipMemoCount 的 validate）回标准面；
verify_ios.sh [6] 文案回 23 项，本机等价核对（bindings 期望集
== ffi 断言集）通过。

### 6.6 断言改判账

- core（tests/backup_zip.rs）：原「外来三限仍拒」与「自产读回
  外来所拒」两测改判合并为 `over_old_limits_roundtrip_all_faces`
  （三形两面往返逐值等 + 计账如实）；`zip_over_old_50mib_cap_
  roundtrips` 保留改判（两面回读 + stats 断言）；新增
  `corrupt_and_incomplete_packages_still_rejected`（非 zip / 缺
  manifest / CRC 损坏三形仍拒，证结构校验未空心化）、
  `parse_pulls_attachments_through_sink_incrementally`（探针
  sink 逐块拉流 >100 读 + 句柄为计数值的类型证据）、
  `parse_stages_attachments_to_files`（文件 sink 落盘尺寸/字节
  证据）。
- storage：原分级接线测改判 `oversize_package_imports_via_
  standard_entry`（51MiB 经标准面导入落库 + 暂存无残留）；
  新增 `failed_import_leaves_library_untouched`（CRC 损坏包导
  入失败、library_hash 与篇数逐值不动、暂存无残留）、
  `bomb_package_imports_via_staging`（6 × 192MiB 零附件、压缩
  包 <16MiB、逻辑展开 ≥1GiB 正常导入完成、计账 ≥1GiB、附件
  尺寸落库如实）。
- ffi：契约测试回 23 项全过（含改判两值）。
- 负对照实跑：read_package 临时回植条目数门 →
  `over_old_limits_roundtrip_all_faces` 恰红，摘除复绿；「附
  件改回全量驻留」的负对照由 API 形态锁承担（sink 签名只交
  解码流，回植驻留必改签名、探针/文件 sink 两测编译即红）。
- 全量：cargo test core（140）/ storage（15 lib + 12 集成）/
  ffi（5）全绿；cargo check --workspace --all-targets 退出 0；
  storage-worker 独立 manifest check 通过。
