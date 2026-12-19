# P-11 回收站自动清理 + 容量感知（[218]）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

日期：2026-12-03。任务源：产品审计 P-11（回收站无自动清理/容量感知）。
分支：feat/recycle-autopurge（基底 main ccaed8d5）。

## 一、定案口径

- 两态模型不变：软删 = deletedAt 标记 + 回收集登记；定删仍只经
  现行唯一漏斗（原生 `Library.commitPendingDeletion` / Web
  `commit_pending_deletion`，值键控三态裁定），本线不新开任何
  删除路径——自动清理只是漏斗的一个新调用方。
- 自动清理：待删登记满 30 天（严格大于阈值；恰 30 天整不算
  超期），App 启动时检查执行；设置可关，默认开。
- 容量感知：回收页显示「篇数 · 占用 X」；占用 = 待删篇独占
  附件字节合计（待删引用 − 在库引用，共享附件不计、缺尺寸
  计 0）——与定删后孤儿回收的实际回收量同口径。
- 与快照保留策略不冲突：桥快照保留（10 份/7 天，
  MomentBridgeWriteSupport.pruneSnapshots）是备份域的独立
  策略，作用于桥自检快照文件；本线作用于回收集登记与附件
  字节，两面无交集、无共享状态。

## 二、落点（双端同规）

### 纯核（判定单点，双端逐项同规）
- 原生 `PendingDeletionCore`（MomentPendingDeletion.swift）：
  `autopurgeThresholdMs = 30 * 86_400_000`、`autopurgePlan`
  （关→空、到期判定、登记序）、`collectRefs`/`refs(ofRaw:)`
  （core JSON walker 同语义的 Swift 普查）、`footprint`
  （独占口径）。
- Web `recycle.rs`：`AUTOPURGE_THRESHOLD_MS`（同值）、
  `autopurge_plan`、`recycle_footprint`（复用既有类型化普查
  `collect_memo_refs`）、`format_bytes`（与原生
  ExportFormat.bytes 同规）。

### 原生执行面
- `Library.runRecycleAutopurge()`（MomentLibraryDeletion.swift）：
  计划经纯核，逐篇 `commitPendingDeletion(id:armedAtMs:)`
  走漏斗（漏斗内同事务回收孤儿附件）；每启动恒记 Diag
  决策行 `RECYCLE autopurge check enabled= due= purged=`，
  只读形态记 `RECYCLE autopurge skip readonly ...`。
- 启动挂点：MomentLibraryLoad 全量发布收尾（OrphanSweep
  同点其后）。
- 附件尺寸单点：storage 新增 `attachment_sizes()`
  （SELECT id, length(data)），FFI 新增
  `attachment_sizes_json()`，bindgen 重生回拷 bindings，
  checksum 契约 27→28 项（verify [6]/DB208-4 计数同步改判）。
- 回收页（MomentRecycleBin.swift）：概要卡恒设——容量行
  （`recycle.capacity` 文案 + ExportFormat.bytes）、自动
  清理 Toggle（@AppStorage("recycleAutopurge") 默认开、
  变更记 Diag `RECYCLE autopurge_toggle`）、说明行；
  容量快照在 onAppear/行集变化时经 `recycleFootprint()`
  刷新（不进 body 重演）。UITest 面 settings.recycle 增
  bytes/autopurge 两键；DiagCoverage 登记三锚。

### Web 执行面
- `recycle::autopurge_at_launch`（recycle.rs）：偏好读
  （localStorage `moment_recycle_autopurge_v1`，缺失=开）、
  计划经纯核、逐篇走 `commit_pending_deletion`、恒记 Diag
  同口径决策行。
- 启动挂点：main.rs 持久态应用后（与原生同位）。
- 尺寸面：idb 新增 `attachment_size`（与 get_attachment
  同店同形、只读 length），persist 同名转调。
- 回收页（RecycleBinView）：概要卡——容量行（异步取尺寸
  后落定）、自动清理 checkbox 行（变更写偏好 + Diag 记
  行）、说明行；样式入全局 panels.css
  （.recycle-autopurge-row，accent 用既有 --color-accent
  令牌，无内联样式）。

### 五语
- lang 五包各 +3 键：recycle.capacity / recycle.autopurge /
  recycle.autopurge_note（双端共用同一语言包目录）。

## 三、断言账

- 原生纯核表驱动（本机 swiftc 真跑）：RP_CORE_PASS——到期
  边界（恰 30 天整不 due / +1ms due）、未超期不动、关开关
  空计划、登记序、引用普查（fileId/items/嵌套/空串不计）、
  占用独占口径（共享扣除/缺尺寸计 0）。
- Rust 单测：storage attachment_sizes 与实存字节对账（过）；
  FFI checksum 契约含新方法 48777（过）；Web recycle 纯核
  3 件（计划边界/开关/序、footprint 独占、format_bytes
  阈值）——tree 跑（见 §五）。
- verify_ios.sh 新组 [218] RP218：结构锁 7 项（纯核阈值
  字面/漏斗单点无旁路（removeMemoWithReclaim 仅漏斗本体
  一处）/启动挂点序/回收页容量+开关/Diag 覆盖/尺寸三段/
  五语键/Web 同规）+ RP218-8 纯核表驱动段（与本机同断言
  体）。负对照：阈值改值、漏斗旁路、挂点缺失、五语键缺
  失任一即红。
- Web 探针 tests/probe_recycle_autopurge.mjs（tree WebKit
  真跑）：默认开——超期篇自动清 + 独占附件回收 + 共享
  附件保留 + 新近/近期篇不动 + Diag 决策行；容量行与实
  占对账（2 篇 · 500 B）；页面关开关偏好落盘 + 记行；
  预置关新上下文——超期篇仍在（负对照）。结果见 §五。

## 四、数据四维交代

- 实时性：启动检查在全量发布收尾同步执行，回收页容量在
  页出现/行集变化即刷新；无 TTL/重进依赖。
- 准确性：占用口径 = 定删实际回收口径（独占集），尺寸
  直读存储真值（SQLite length(data) / IDB Uint8Array
  length），非估算。
- 完整性：自动定删逐篇走值键控漏斗——登记已被恢复/改写
  的条目由三态裁定挡下（Absent/Stale 不删），共享附件由
  漏斗内孤儿判据保护，不误删、不串删。
- 可靠性：只读形态跳过并记行；计划为纯函数表驱动锁定；
  每启动恒记决策行（含 due=0 的非事件），断点可由 Diag
  直接读出；桥侧经 Diag 覆盖登记（RECYCLE 锚）可检索。

## 五、验证结果（tree）

（待 tree 验证回填：cargo test 三包 / verify_ios 全量 /
Swift 逐件真类型检 / Web 构建 + 双探针。）

## 六、留账

- 组版：原生随下组版（0.9.106）装机后，桥侧可经 Diag
  检索 RECYCLE autopurge 行终验真机行为；本线无桥新工具，
  manifest 三方对账不受影响。
- Web 部署：验证全绿后按现行部署口径上线 + verify_live。
