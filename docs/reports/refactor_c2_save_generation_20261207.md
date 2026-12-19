# C2 保存世代（2026-12-07）

> 状态：证据层历史记录（重构波次账）· 适用端双端 · 最近核对 2026-12-07
> 结论状态：现行

依据重构方案 C2 规格与行为锁审计 G6/G3：保存世代
语义单源 core 纯状态机 + 双端适配，保存失败补用户
面，bridge_kill 探针补存储回读。

## 1. 原意图与消费方（通读结论）

- Web：编辑 persist 句柄每笔独立 spawn 异步落盘
  （`editor/hooks/bridge_wire.rs`），门面
  `persist.rs` 四写面（单篇差量/全量/导入/manifest）
  无串行队列。dual 形态每笔 = SQLite 主写 await 后
  IDB 镜像，并发笔交错时旧笔镜像段可在新笔之后
  落地覆盖新内容；导入替换与在途旧会话保存竞速
  时旧篇可复活。保存失败仅 Diag（dispatch
  `save err` 行），无用户面（G3）。
- iOS：`Library.persist` 同步串行直写 FFI，天然单
  飞 FIFO，失败已有 notice + errbadge + 回滚；语义
  未成文、与 Web 无共同判据、世代不可对账。
- 卡块机制未触碰。

## 2. 落地

- `core::save_gen` 纯状态机：世代号单调、同键排队
  合并（新笔占旧笔队列位）、异键 FIFO、屏障推进
  epoch 作废排队旧笔（运行笔不抢占）、complete
  错位不推进。转移测试 8 支锁行为。
- Web 门面适配：四写面全经串行队列（单篇按篇 id
  键、manifest 键、全量/导入为屏障笔）；被合并/
  作废笔按 Ok 收口（终态由更新笔/屏障落地）；
  Diag 决策行 `savegen coalesce/invalidate` 常开，
  run/queue 走 trace。
- 保存失败用户面：单篇/全量/manifest 实际落盘失
  败投既有 errbadge 徽章（样式变量、无内联，文案
  复用双端同键 `errbadge.save_write` 五语已在册）
  + Diag `save failed user-notified` 决策行。只读
  姿态拒写（常驻横幅已是用户面）与导入失败（调
  用方 toast）不重复投。
- iOS 对照面：persist 每笔推进 `saveGeneration`
  并记 trace 决策行，与 Web 同口径对账；同步串行
  语义不变。出包归 tree。
- 门禁 §88 接线锁：四写面经队列 + 失败用户面 +
  core 转移测试在位。行为证据在单测与探针，本节
  只锁接线防绕队列回潮。
- 探针 `probe_bridge_kill` 扩：K3 失败窗内同键合
  并断言 + errbadge DOM 可见 + user-notified 行；
  K5 reload 后重开同篇回读终态 YQRZ（存储真值，
  不以 Diag 代替回读）。

## 3. 验证账

- cargo save_gen 8/8；cargo test --workspace
  438 通过；cargo check moment-web wasm32 +
  sqlite-backend 通过。
- 生产构建 dist 就绪，主 wasm 4,437,064 B（C2
  增量 14,888 B，§8 预算续更至 4,440,064 B 并
  记归因）；verify_rustweb ALL PASS（§88 绿）；
  verify_docs 全绿；iOS verify_ios_static
  STATIC ALL PASS。
- probe_bridge_kill 本地 dist 全跑 ALL PASS：
  K3 coalesce gen=4 replaced_gen=3、失败
  user-notified + errbadge DOM 可见、K5 reload
  回读 YQRZ。
- 文档同步：DEVELOPMENT 存储后端节增保存世代口
  径，旧表述无双口径残留。

## 4. 遗留

- 附件 put/delete 未入世代队列（独立 IDB 店、单
  事务原子，与篇保存无覆盖竞速）；如需与导入屏
  障同序，另批评估。
- iOS 世代为对照记账，未接 core 状态机（同步串
  行无队列需求）；tree 出包后真机 Diag 核对
  `savegen run` 行。
- 合入后 L1 deploy 子集复跑定账（bridge_kill
  本地已全绿，线上口径归合入批）。
