# Phase 4 消融批：端侧重复下沉 core 单源（2026-12-07）

> 状态：证据层历史记录 · 适用端双端 · 最近核对 2026-12-07

基线：worktree `~/workspace/Moment-p4`，分支
`feat/phase4-ablation` @ `0731cf6`。本批只改此
worktree，未部署、未推送、未合 main。卡块冻结零触
碰；Phase 3 文本面（MD 解析/渲染判定/选区/剪贴板/
inline 折叠/wiki/摘要剥 MD）零触碰——`editor/model.rs`
仅按本批清单把 wiki 指纹的流式哈希实现换为 core 入
口，指纹口径与 wiki 逻辑未动。

## 1. 消融账

行数口径：git numstat（增/删）与新文件 wc -l；净 =
增 − 删。core 新文件含随迁/新增单测，故总行数净增
不等于消融失败——消融账看「双端产品面删、共核单
源增」与复用率（第 4 节）。

| 模块 | 端侧删行 | 端侧增行（门面/接线） | core 新增 | FFI/bindings 增 | 净（全列） |
|---|---:|---:|---:|---:|---:|
| ① 回收纯逻辑（Web recycle.rs 纯簇 + iOS PendingDeletionCore 四函数） | Web 494（含 format_bytes 段，归 ②）+ iOS 18 | Web 16 + iOS 31 | recycle.rs 523 | FFI 四函数含契约测（见下行合计） | — |
| ② fmt（Web countfmt 整删 + recycle/export 两份 format_bytes + iOS ExportFormat.bytes/ExpandCountCore） | Web 181 + iOS 63 + 9 | Web main 门面 8 + iOS 8 + 7 | fmt.rs 214 | FFI 两函数含契约测 | — |
| ③ base64（export encode + ops decode + imgsize decode_prefix/测试副本） | export/ops/imgsize 合计删 111（含 ①② 同文件段） | 接线 5 | base64.rs 163 | 0 | — |
| ④ fnv（settings fnv1a64 + model hash_bytes 流式版） | 13 + 8 | 1 + 4 | hash.rs 净 +26（update 入口 + 流式测） | 0 | — |
| FFI 导出面 + bindings 重生 | 0 | 0 | lib.rs 注册净 +3 | ffi +184、bindings +260 | +444 |
| **产品面合计（双端 + 共核，复用率口径）** | 双端净 −820（Web −776、iOS 产品 −44） | — | 共核净 +1,113（core +929、ffi +184） | bindings 不入复用率口径 +260 | **+293** |
| 门禁面（verify_rustweb §46/§65 + verify_ios.d 四分片） | 306 | 159 | — | — | −147 |

说明：

- ① Web recycle.rs 1,321→843 行，留执行面（软删/
  恢复/定删漏斗/autopurge 执行/开关读写）与回收页
  UI，纯簇保名再出口 `moment_core::recycle::*`，
  main/settings 消费形不变。core recycle 收
  commit_verdict/RecycleEntry/recycle_entries/
  registration_order(+marks 面)/latest_pending_id
  (+latest_id_marks)/recycle_count/collect refs/
  orphan_attachment_ids/prune_manifest/
  autopurge_plan/recycle_footprint/
  AUTOPURGE_THRESHOLD_MS，Web 原单测随迁。
- ① iOS `MomentPendingDeletion.swift` 的
  commitVerdict/latestId/registrationOrder/
  autopurgePlan 删实现体、留签名门面经新 FFI 自由
  函数消费（标量/平行数组入、标量/JSON 串出；登记
  序出 JSON `[[id, atMs], …]` 保重复 id 逐条时刻）。
  collectRefs/footprint 保留登记（第 3 节）。
- ② core fmt 收 format_bytes + compact_for；Web
  countfmt.rs 整文件删，main 留 compact_count 一行
  门面（core + i18n 当前码）；FFI 暴露 format_bytes/
  compact_for，iOS ExportFormat.bytes 与
  ExpandCountCore 改 FFI 门面删实现。等价核查：
  ExpandCountCore 与 compact_for 逐项同义（档位表/
  跳档/未知码回 zh-CN 全同），唯一差为 Swift Int 负
  值防御——门面保留负值原样返回，非负全走 core；
  ExportFormat.bytes 负值同理保留 `<0 原数 B`，
  非负走 core，舍入边界 1280→1.2 KB/1792→1.8 KB
  两侧同判已入金值表。
- ③ core base64 三入口 encode/decode（宽容：跳非
  字母表、遇 `=` 即止）/decode_prefix（严格：坏字
  符整串 None、`=` 按 0、残组丢弃），两解码口径不
  合并（消费面不同）。
- ④ core hash 新增 fnv1a_64_update +
  FNV1A_64_OFFSET，fnv1a_64 改经 update 实现；
  settings 改调 core fnv1a_64，model 指纹改消费
  update 流式续喂。
- FFI 契约 33→39 项（+回收四 +格式化二），bindgen
  重生 bindings 为纯增量 diff（新转换器 + 六函数 +
  checksum 行），其余 33 项 checksum 逐值不变；锁
  面同步：ffi checksum 表、verify_ios [6] 双向核
  对、DB208-4 计数 39、`docs/WORKFLOW.md` 4.4 计
  数行。改判注血统见各锁面注释。
- grep 零残留：上述函数实现定义只剩 core 一处
  （FFI format_bytes/compact_for 为同名一行直出包
  装、非第二实现）；Swift 侧 tenths/plainBelow/
  marks.sorted/marks.max 零残留；Web countfmt.rs
  文件已删。

## 2. 等价证据

每项先保留/新增金值契约测、删后双跑对照：

- **core 单测**：recycle 9 测（Web 原表随迁：三态
  裁定、autopurge 恰 30 天/+1ms/关开关/计划序、
  footprint 独占、条目降序同值定序、登记序、孤儿
  零引用、类型化普查 == JSON walker、prune
  manifest；新增 marks 面 == 备忘面、输入序打乱不
  变、坏 JSON 负对照）；fmt 5 测（countfmt 五语边
  界表随迁 + 未知码、format_bytes 阈值/舍入边界、
  负对照形状扫掠）；base64 4 测（RFC 4648 向量、
  宽容表、严格表及两口径分叉负对照、全字节往
  返）；hash 流式分段 == 整段 + 负对照。
- **FFI 契约测**：recycle_ffi_contract /
  fmt_ffi_contract 锁 FFI 面与 core 面逐值相等 +
  边界金值；checksum_contract_matches_bindings
  39 项与 bindings 双向一致。
- **Swift 真链路宿主实跑**：MomentPendingDeletion
  门面 + ExpandCountCore 抽段 + 真 bindings +
  libmoment_ffi.a 链接运行，三态/最近篇同值/登记
  序/autopurge 边界/compact 跳档与负值/bytes 舍入
  全过（P4_SWIFT_FFI_PASS）。改动 Swift 四文件
  swiftc -parse 全过、门面签名与 bindings 逐字对
  齐。iOS 整包构建/真机不在本批（未出包）。
- **门禁改判（注血统 + 负对照）**：verify_rustweb
  §46（纯核 core 定义恰一 + Web 零实现残留 + 再出
  口）、§65（core compact_for 恰一 + countfmt 整删
  + main 门面）；verify_ios [120] DC120-3（门面委
  托 census + 旧实现形零残留，行为表迁 cargo）、
  [218] RP218（阈值/计划 core 单源 + Swift FFI 门
  面 + 宿主表只余 collectRefs/footprint，FFI 链接
  桩仅链接缝）、[222] CF222（门面委托 + core 单点
  census）、SD141-4 宿主编译补 compactFor 链接
  桩。任一旧实现形复活对应锁即红。

## 3. 不可消融登记

- **卡块机制**：冻结，零触碰（本批 diff 无卡块
  面）。
- **Phase 3 文本面**：MD 解析/渲染判定/选区/剪贴
  板/inline 折叠/wiki/摘要剥 MD 一律未碰；后续消
  融须待 Phase 3 收口后另批，前置 = 文本面单源形
  态定版。
- **iOS collectRefs/footprint**（raw dict 普查 +
  内容载荷面）：与 core 类型化普查形态不同——原生
  持存储原文、未归一形状须扫，footprint 另含
  content_payload_bytes 内容面。前置：core JSON
  walker + footprint 合成口径经 FFI 暴露（sizes/
  contentSizes 两表过界）并与 Web 类型化面做等价
  对账后另批。
- **JS DOM 面**（editor/js 桥）：DOM/选区/组字事件
  面无 Rust 等价物，不入消融；前置 = 桥协议收敛
  另议。
- **其余 Top 候选（前置）**：
  - export_filename（Web）/ ExportFormat.fileName
    （iOS）：主体同规，但空标题回退分叉（Web 硬编
    码「笔记」vs iOS Lang 未命名键）——前置 = 回退
    文案口径裁定 + i18n 注入形（入参传回退串）。
  - ExportFiles.sniffMime/mimeByExt（iOS）：Web
    侧无同形单点（嗅探散在各消费面）——前置 = 先
    普查 Web 嗅探面定单源形再下沉。
  - 时刻文案（iOS Fmt.backupWhen / Web
    deleted_when 等）：本地时区/语言包耦合——前置
    = 时区与文案键注入形定版。

## 4. 复用率复测

口径同 Phase 0（wc -l 行数）：共核 = core+storage+
ffi src；双端 = Web src 全文件 + iOS 产品 Swift
（非 MomentBridge*）+ Bridge Swift（MomentBridge*
开头）。

| 面 | 基线 0731cf6 | 本批后 | 差 |
|---|---:|---:|---:|
| core src | 12,180 | 13,109 | +929 |
| storage src | 4,036 | 4,036 | 0 |
| ffi src | 1,062 | 1,246 | +184 |
| **共核小计** | **17,278** | **18,391** | **+1,113** |
| Web src | 42,804 | 42,028 | −776 |
| iOS 产品 Swift | 67,430 | 67,386 | −44 |
| Bridge Swift | 40,341 | 40,341 | 0 |
| **双端产品面** | **150,575** | **149,755** | **−820** |
| **复用率** | **11.47%** | **12.28%** | **+0.81pp** |

Phase 0 基线为 11.2%（16,483/146,994）；本批基线
0731cf6 实测 11.47%，消融后 12.28%。

## 5. 门禁结果

（回填中）
