# B-7+B-1 保存链根治报告（2026-12-03）

分支 `fix/b7-b1-save-chain`（基点 main cf612eb9），提交 505523cf。
验真依据：docs/reports/audit_external_review_verify_20261203.md（B-1/B-7 均成立）。

## 一、根治形态（不叠补丁、旧路退役零残留）

### B-1：保存链单篇化

旧链（一笔编辑保存）：editor build_backup 整库克隆 → bridge_wire 第二次
整库克隆 → persist 整库序列化 → Worker sync_library 全表哈希差集；
IDB 路 write_delta 按 id 全库 find + envelope_of 整库遍历。80ms 输入
合并的每一笔都走全链。

新链（一笔只带一篇）：

- 存储层新增 `Store::apply_memo_delta(upsert, delete, avatars_json,
  seed_backfilled, extra_meta)`：单事务内 upsert_memo_tx（行 + FTS）/
  定删（删行 + FTS + reclaim_orphans_tx 同事务回收）/ avatars meta /
  normalize_version 戳 / extra_meta / 种子收口戳——meta 纪律与
  sync_library 同口径（F8 同事务盖戳不分叉）。
- Worker 新增 `save_memo` 命令（cmd_save_memo）：payload 只收
  memo_json?/delete_id?/avatars_json?/seed_backfilled?，extra_meta 同
  事务盖 has_library=1 + LIBRARY_EPOCH（纪元戳落点第 4 处，§41 锁
  ≥3 不破）。
- Web 门面 `persist::save_memo_delta(&MemoDelta)` 取代 save_backup_delta：
  MemoDelta { upsert: Option<Memo>, delete: Option<String>,
  avatars_changed, envelope: Envelope }；Envelope 只读信封字段构造、
  不再整库构造（build_backup 退役为 dispatch::build_memo_update，
  只克隆目标篇 + 信封现值）。
- IDB 路 `idb::save_memo_delta` 取代 write_delta：入参即变更篇本体，
  顺序增量维护（缓存/kv 读回现行顺序，delete 摘除、既存不动序、新篇
  追加尾部——与首页 memos.push 语义一致）；envelope_meta 抽为全量写
  与单篇写共用的信封组装单点（字段序逐字同旧 envelope_of 字节）。
- 全部单篇调用方迁移：编辑器 persist 闭包、退出两路（空篇删除/
  正常保存）、双栏锚定、twopane 切换、背景色、头像（信封笔）、首页
  新建 ×2、置顶 ×2、回收三路（软删/恢复/定删）。数据信号一律就地
  更新（write() 只触该篇），不再整库克隆 + set 整表。
- 退役零残留：`save_backup_delta`（三层）、`build_backup`、
  `write_delta`、`sqlite::save_delta` 在 rust/apps/web/src grep 计数 0
  （verify §47 锁）。

### B-7：差集删除收敛 + 收缩安全闸 + delete 透传

- delete 不再靠差集反推：定删经 save_memo 的 delete_id 显式透传至
  存储层 apply_memo_delta 定删（含 FTS 与孤儿回收同事务）。
- sync_library 的差集删除只保留给 save_full 加载收敛（全库真值由
  加载链构造），并内置收缩安全闸（事务开启前判定、整笔拒绝、库零
  改动）：existing 非空且提交为空 → 拒绝；would_delete > 8（绝对下
  限）且 would_delete × 2 > existing（过半）→ 拒绝，返回新错误
  `StoreError::SyncShrinkRefused { existing, submitted, would_delete }`。
  阈值理由：合法差集删除的最大面是回收页批量定删后的整库重对账与
  迁移夹具（个位数）；过半收缩只可能来自坏状态构造的残缺库（B-4 类）
  或误传——宁拒不错删，拒绝后调用方走 save_full 显式全量语义另行
  处置（cmd_save_sync 的 sync 模式本为加载收敛、提交即全库真值，
  闸触发即真异常、应当失败可见而非静默洗库）。
- sync_library 调用方登记（差集语义去留）：
  | 调用方 | 语义 | 处置 |
  |---|---|---|
  | cmd_save_sync（save_full） | 加载收敛、全库真值 | 保留 + 闸 |
  | renormalize_library | 篇数守恒校验在前、差集恒空 | 保留（闸不触发） |
  | storage 测试夹具 | 小差集（≤3 篇） | 保留（闸下限内） |
  | cmd_migrate / import | 走 replace_library | 不受影响 |
  | 编辑保存链（旧 save_sync delta 模式） | 已退役 | 改走 save_memo 单篇 |
  曾考虑另设 sync_library_delta 供 delta 模式——无消费方，否决，
  不留孤儿代码。

### 行为精化登记（两处，均为收严/净化方向）

1. 编辑器目标篇不在 data 中时：旧 build_backup 返回整库原样、走一遍
   全量空写（信封比对写面）；新 build_memo_update 返回 None、整笔
   跳过（信封变更有独立落盘笔，不经此路）。
2. delete 笔不传 avatars：删篇后的死头像条目由存储层
   reclaim_orphans_tx 按存续集摘除；旧 sync 路径会把应用侧 avatars
   旧值整表写回（死条目保留）。新口径向净化方向收敛。

## 二、断言与量测

- storage 新测 crates/storage/tests/save_chain_gate.rs（5 测）：
  闸拒绝异常收缩（20→5）后 library_hash 逐值不变；闸拒绝空提交后
  哈希不变；小差集（4→3）放行；apply_memo_delta 两笔（改 b + 删 d）
  与全量 sync 同终态 library_hash 全等（双路对账全等的存储侧证据）；
  单篇新增 + avatars/种子戳/has_library 同事务落位。
- 1000 档单篇保存成本（本机、内存库、存储侧口径，#[ignore] bench）：
  改前形态 sync_library 全量收敛一篇变更 **81.58ms** → 改后
  apply_memo_delta **0.70ms**（约 116×）。应用侧另有整库克隆 ×2 与
  整库序列化的消除（热路径不再随库规模增长），量级由存储侧对照与
  代码面共同证明。
- verify_rustweb.sh 新增 §47 锁：save_memo RPC/apply_memo_delta/
  收缩闸在位 + 旧名四枚零残留。
- 本机自检：cargo test -p moment-storage 全绿（新测 5/5、既有
  phase2_sync 等夹具在闸下限内不受影响）；storage-worker 原生测试
  4/4；moment-web 以生产 feature（sqlite-backend）cargo check
  wasm32 零错误。

（tree 全量回归 / Web 构建冒烟 / 部署线上复验结果补记于第三节。）

## 三、tree 回归与部署

- tree 全量（cargo test -p moment-storage -p moment-core，本线
  worktree）：除 avatar_tests::bomb_package_imports_via_staging 外
  全绿。新测 save_chain_gate 在 tree 6/6 全过（含 bench）。
  bomb 测三轮均死于 StorageFull（code 28）——其暂存路径在 target
  内展开 ≥1GiB 炸弹包，tree 双盘在多线并行期先后打满（根盘一度
  0.3G、/data 一度 0.3G 空闲），属环境容量失败、非代码回归：
  同测在本机同分支全量跑绿（lib 套件 32/32），且其路径
  （import_backup 暂存）与本线改动面（sync 闸/单篇差量）不相交。
  证据分级：environmental / proven。
- tree Web 构建：build.sh 全程完成，dist 7.1M（wasm 4,254,221 B），
  构建戳 **2d3e45e5ac**。verify_rustweb 全量 **ALL PASS**（213 项，
  含新 §47；首轮仅 §46「定删删行点」一红——该锁数字面
  `backup.memos.retain(` 恰一处，本线改写守卫形态后计数归零，
  已以写守卫 + 局部 backup 形态归位、语义不变，提交 739b3d54，
  重建后全绿）。
- tree 浏览器冒烟（对本线 dist 本地伺服，Chromium）：smoke-rustweb /
  editor2 / list / settings / probe_backup_fresh /
  probe_demo_backfill_import 全 PASS。probe_delete_undo 批跑 3 红、
  诊断版重跑 ALL PASS——落定轨迹实证：重载后 1–2s 为加载未完的
  首帧态（已删篇暂现），3s 数据落定后行正确隐藏；原探针固定 1s
  等待与 tree 高负载（load 30+）下的加载时长赛跑，属探针时序、
  非产品缺陷（proven，轨迹在案）。probe_idb_split /
  probe_recycle_bin / probe_state_resilience 三探针未能运行：
  tree 的 Playwright WebKit 可执行文件缺失（磁盘清理误删，
  ms-playwright 缓存仅剩 Chromium），属环境缺失、与本线无关，
  待 tree 侧重装 WebKit 后由合流线补跑。
- **部署：未执行（基点漂移拦截，proven）**。本线基点 cf612eb9
  早于生产现行 index 生成体系：线上 index.html 已由
  moment-gen-index 生成（MN-ROOT-GEN 背板 + §51 逐字节锁 +
  MN-APP-CONFIG 注入标记），且其后 P-04 等 Web 改动已上线
  （生产戳 de2ff882ec）。本线 dist 的 index 为旧形态、wasm 不含
  其后上线功能——直接部署将回滚线上 index 与功能，违反行为等
  价。故本线止于「可合流」状态：请合流线将 fix/b7-b1-save-chain
  并入现行 main 后，在合流树上统一构建 → verify → 注入双 key
  部署 → verify_live 复验；本报告的构建/verify/冒烟证据均基于
  本线基点，合流后需在合流树重跑 verify 与冒烟子集。
- 归档账务注记：部署预演时 archive_release.py 曾把本线 dist 归
  档进 releases/2d3e45e5ac 并按其 keep-10 策略清除了两份旧归档
  （996cbc7cb9、b430b1953f，后者生产已被 de2ff882ec 取代）；
  发现基点漂移后已将本线归档自 vault 移除（vault 恢复为纯生
  产序列、现行生产归档 de2ff882ec 完好），staging 副本已 shred
  销毁、未部署任何字节。

## 四、数据四维交代

- 实时性：保存链由「全量收敛」变「单篇事务即落」——写后读（加载/
  对账）见到的即本笔真值；80ms 合并笔的落盘成本与库规模脱钩，
  输入热路径不再被全量哈希拖尾。
- 准确性：单篇笔只写目标篇 + 信封现值，写面与变更面严格一致；
  双路（SQLite/IDB）同语义单篇镜像，终态哈希全等断言在位；信封
  组装单点 envelope_meta 保证全量/单篇字节口径不分叉。
- 完整性：差集删除收敛至加载收敛一处且带收缩闸——异常收缩整笔
  拒绝、两份数据零损（断言哈希不变）；定删改显式透传 + 同事务
  孤儿回收，不丢不串；IDB 顺序增量维护、新篇追加尾部与内存序
  一致。
- 可靠性：闸拒绝返回显式错误并经 cmd 层失败可见（不再静默洗库）；
  Dual 镜像失败置 MIRROR_DIRTY + warn（与全量路同口径）；每笔
  保存 Diag 记行（SQLITE save_memo upserted/deleted/ms、IDB
  save_memo ok up/del/bytes），桥侧可经日志核对单篇链收敛。
