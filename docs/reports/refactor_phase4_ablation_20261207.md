# Phase 4 消融批：端侧重复下沉 core 单源（2026-12-07）

> 状态：证据层历史记录 · 适用端双端 · 最近核对 2026-12-07
> 结论状态：现行

基线：worktree `~/workspace/Moment-p4`，分支
`feat/phase4-ablation` @ `0731cf6` 起步，提交前已
merge main `ea94001`（Phase 3 合入）解冲突（合流
账见第 6 节），其后 merge main `965d633`（W-b +
文档审计）二次合流（账见第 7 节）；消融账与复用率以合流后树面 vs
`ea94001` 为准。本批只改此 worktree，未部署、未
推送、未合 main。卡块冻结零触碰；Phase 3 文本面
（MD 解析/渲染判定/选区/剪贴板/inline 折叠/wiki/
摘要剥 MD）零触碰——`editor/model.rs` 仅按本批清
单把 wiki 指纹的流式哈希实现换为 core 入口，指纹
口径与 wiki 逻辑未动。

## 1. 消融账

行数口径：git numstat（增/删）与新文件 wc -l；净 =
增 − 删。core 新文件含随迁/新增单测，故总行数净增
不等于消融失败——消融账看「双端产品面删、共核单
源增」与复用率（第 4 节）。

| 模块 | 端侧删行 | 端侧增行（门面/接线） | core 新增 | FFI/bindings 增 | 净（全列） |
|---|---:|---:|---:|---:|---:|
| ① 回收纯逻辑（Web recycle.rs 纯簇 + iOS PendingDeletionCore 四函数） | Web 473 + iOS 18 | Web 15 + iOS 31 | recycle.rs 523 | FFI 四函数含契约测（见下行合计） | — |
| ② fmt | — | — | — | — | 已由 Phase 3 A3 先行合入（core fmt + FFI formatBytes/compactFor/countLabel + countfmt/ExpandCountCore 双退役），本批重复实现合流销账，不计本批账 |
| ③ base64（export encode + ops decode + imgsize decode_prefix/测试副本） | export 27 + ops 30 + imgsize 41 | 接线 1+0+2、editor/dispatch 各 ±1 | base64.rs 163 | 0 | — |
| ④ fnv（settings fnv1a64 + model hash_bytes 流式版） | 13 + 8 | 1 + 4 | hash.rs 净 +26（update 入口 + 流式测） | 0 | — |
| FFI 导出面 + bindings 重生 | 0 | 0 | lib.rs 注册净 +2 | ffi +129、bindings +206 | +337 |
| **产品面合计（双端 + 共核，复用率口径，vs ea94001）** | 双端净 −556（Web −569、iOS 产品 +13） | — | 共核净 +843（core +714、ffi +129） | bindings 不入复用率口径 +206 | **+287** |
| 门禁面（verify_rustweb §46 + verify_ios.d 四分片） | 174 | 102 | — | — | −72 |

说明：

- ① Web recycle.rs 净 −458 行（vs ea94001），留执行面（软删/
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
- ② fmt 合流销账：本批原独立实现（core fmt +
  FFI format_bytes/compact_for + iOS 门面）与
  Phase 3 A3 同形，Phase 3 版为超集（compact_for
  u128 防溢出、另有 count_label），合流全取
  Phase 3 版、本批重复件整删。等价核查结论留档：
  ExpandCountCore 与 compact_for 逐项同义，唯一
  差 Swift Int 负值防御。
- ③ core base64 三入口 encode/decode（宽容：跳非
  字母表、遇 `=` 即止）/decode_prefix（严格：坏字
  符整串 None、`=` 按 0、残组丢弃），两解码口径不
  合并（消费面不同）。
- ④ core hash 新增 fnv1a_64_update +
  FNV1A_64_OFFSET，fnv1a_64 改经 update 实现；
  settings 改调 core fnv1a_64，model 指纹改消费
  update 流式续喂。
- FFI 契约 52→56 项（+回收四；格式化二已在
  Phase 3 的 52 项内），bindgen 重生 bindings 为
  纯增量 diff（Int64 转换器 + 四函数 + checksum
  行），其余 52 项 checksum 逐值不变（双向集合
  对账实测 56==56）；锁面同步：ffi checksum 表、
  verify_ios [6] 双向核对、DB208-4 计数 56、
  `docs/WORKFLOW.md` 4.4 计数行。改判注血统见各
  锁面注释。
- grep 零残留：上述函数实现定义只剩 core 一处
  （FFI format_bytes/compact_for 为同名一行直出包
  装、非第二实现）；Swift 侧 tenths/plainBelow/
  marks.sorted/marks.max 零残留。

## 2. 等价证据

每项先保留/新增金值契约测、删后双跑对照：

- **core 单测**：recycle 9 测（Web 原表随迁：三态
  裁定、autopurge 恰 30 天/+1ms/关开关/计划序、
  footprint 独占、条目降序同值定序、登记序、孤儿
  零引用、类型化普查 == JSON walker、prune
  manifest；新增 marks 面 == 备忘面、输入序打乱不
  变、坏 JSON 负对照）；base64 4 测（RFC 4648 向量、
  宽容表、严格表及两口径分叉负对照、全字节往
  返）；hash 流式分段 == 整段 + 负对照。
- **FFI 契约测**：recycle_ffi_contract 锁 FFI 面
  与 core 面逐值相等 + 边界金值（fmt 契约测以
  Phase 3 版为准）；checksum_contract_matches_
  bindings 56 项与 bindings 双向一致。
- **Swift 真链路宿主实跑**：MomentPendingDeletion
  门面 + ExpandCountCore 抽段 + 真 bindings +
  libmoment_ffi.a 链接运行，三态/最近篇同值/登记
  序/autopurge 边界/compact 跳档与负值/bytes 舍入
  全过（P4_SWIFT_FFI_PASS）。改动 Swift 四文件
  swiftc -parse 全过、门面签名与 bindings 逐字对
  齐。iOS 整包构建/真机不在本批（未出包）。
- **门禁改判（注血统 + 负对照）**：verify_rustweb
  §46（纯核 core 定义恰一 + Web 零实现残留 + 再出
  口；§65 以 Phase 3 锁面为准）；verify_ios [120]
  DC120-3（门面委
  托 census + 旧实现形零残留，行为表迁 cargo）、
  [218] RP218（阈值/计划 core 单源 + Swift FFI 门
  面 + 宿主表只余 collectRefs/footprint，FFI 链接
  桩仅链接缝；[222] CF222 以 Phase 3 锁面为准、
  本批重复锁合流销账）。任一旧实现形复活对应锁
  即红。

## 3. 不可消融登记

- **卡块机制**：冻结，零触碰（本批 diff 无卡块
  面）。
- **Phase 3 文本面**：已合入 main（ea94001），本
  批未碰其实现；合流仅取其 fmt/文本单源版。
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
  - export_filename：已由 Phase 3 A3 FFI 化
    （exportFilename），本候选销账。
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

| 面 | 起步基线 0731cf6 | 合流基线 ea94001 | 合流后 | 差（vs ea94001） |
|---|---:|---:|---:|---:|
| core src | 12,180 | 13,682 | 14,396 | +714 |
| storage src | 4,036 | 4,036 | 4,036 | 0 |
| ffi src | 1,062 | 1,449 | 1,578 | +129 |
| **共核小计** | **17,278** | **19,167** | **20,010** | **+843** |
| Web src | 42,804 | 41,793 | 41,224 | −569 |
| iOS 产品 Swift | 67,430 | 66,509 | 66,522 | +13 |
| Bridge Swift | 40,341 | 40,341 | 40,341 | 0 |
| **双端产品面** | **150,575** | **148,643** | **148,087** | **−556** |
| **复用率** | **11.47%** | **12.89%** | **13.51%** | **+0.62pp** |

Phase 0 基线为 11.2%（16,483/146,994）；0731cf6
实测 11.47%，Phase 3 合入后 12.89%，本批合流后
13.51%（vs 起步 +2.04pp，其中本批贡献 +0.62pp）。

## 5. 门禁结果

合流后四门复跑全绿（2026-12-08 凌晨，本机）：

- `cargo test --workspace`：460 passed、1 ignored、
  0 failed（含 Web 测试编译；core/ffi/storage/web
  全包）。
- `verify_rustweb`：VERIFY RUSTWEB ALL PASS
  （217 ✓；dist 本 worktree 自建，build.sh 默认
  MOMENT_SQLITE=1，wasm 4,446,473 B）。
- `verify_docs`：全绿（DOCS §三 gen_docs_index
  重生成逐字一致；CONTEXT 压至 199 行守长文目录
  门）。
- `verify_ios_static`：STATIC ALL PASS（[6] 56 项
  checksum 双向一致、DB208-4 计数 56、DC120-3/
  RP218 本批改判、CF222 Phase 3 锁面均在内）。
- Swift 真链路宿主实跑（合流前，回收四门面 +
  真 bindings + libmoment_ffi.a）：P4_SWIFT_FFI_
  PASS；合流后 bindings 纯增量、门面签名未变。
  iOS 整包构建/真机未跑（未出包）。

## 6. 合流账（merge main ea94001）

- 冲突 15 文件：fmt 面（core fmt.rs、ExportFiles/
  HomeGrid/HomeRows、bindings、§65、CF222）全取
  Phase 3 版；回收/base64/fnv 面取本批版；ffi
  lib.rs 并集（删本批 format_bytes/compact_for
  重复定义与 fmt_ffi_contract，回收四函数 +
  recycle_ffi_contract 并入，checksum 表 52+4=
  56）；core lib.rs 模块并集；main/recycle/export
  逐 hunk 取舍（消费点取 Phase 3 根再出口名
  `moment_core::format_bytes/compact_for`，纯簇
  删除取本批）；WORKFLOW/[6]/DB208-4 计数改 56
  注血统；SD141-4 本批 compactFor 链接桩随
  ExpandCountCore 退役删除；DOCS 索引重生成。
- 合流后 diff vs ea94001：26 文件（约 +1,420/
  −800，含本报告、DOCS 索引与文档口径行）。

## 7. 二次合流账（merge main 965d633，2026-12-08）

main 推进至 `965d633`（W-b 数据面探针 + 文档文本
审计，含生产戳 `b2f873ae86` 口径）后再次合流：

- 冲突 2 文件：`CONTEXT.md` 并集（生产戳/波次状态
  取 main 现行口径，Phase 4 消融批条保留并更新合流
  基线为 965d633）；`docs/DOCS.md` 以
  `gen_docs_index.py` 重生成（reports 547 +
  archive 147）。
- 自动合流面：W-b 三支探针与 manifest、附件回收
  （main.rs/persist.rs）、文档审计口径；ARCHITECTURE/
  TESTING 现行 FFI 口径随本批改 56 项、复用率
  13.51%（Phase 3 历史账保留 52 项原样）。
- wasm 预算取合流实测：合流构建（MOMENT_SQLITE=1）
  主 wasm **4,466,072 B**，低于 W-b 合流预算
  4,471,046 B 共 4,974 B（本批消融净降）；
  `WASM_BUDGET` 下调至实测 +3,000 =
  **4,469,072 B** 并注归因。
- 合流后四门全绿（本机）：cargo test --workspace
  **462 passed / 0 failed / 1 ignored**；
  verify_rustweb ALL PASS（217 ✓，wasm
  4,466,072 ≤ 4,469,072）；verify_docs 全绿；
  verify_ios_static STATIC ALL PASS。
- 未合 main、未部署、未推送；iOS 出包/真机未跑。
