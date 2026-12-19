# 行为锁 W-b 数据面探针（2026-12-07）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-07
> 结论状态：现行

审计 G1/G2/G4/G5 落地：三支新行为探针入 deploy 档
（lock_contract=behavior），dualwatch 与 char_kill
升 deploy，deploy 档 25→30 支。

## 探针账

- `probe_import_merge_gate`（352 行 32 断言）：合并
  导入冲突副本/新增/相同跳过、附件同 id 异字节保留
  现库、二次合并幂等指纹零变化、缺附件包覆盖门
  拒包（无弹窗+toast+库指纹零变化）。覆盖门后两道
  纵深防御 UI 不可达，探针头注明不冒充直达覆盖。
- `probe_dualwrite_drift`（344 行 32 断言）：篡改
  镜像内容/删行/孤儿篇/删附件字节/孤儿附件→冷启
  对账收敛、缺附件显式记账不伪造、补回后 dirty 清。
- `probe_kill_inflight`（331 行 21 断言）：打字/段
  合并/标题编辑/插附件四场景在途杀页，断言完整新态
  或完整旧态、DOM=存储回读、无重复半篇无孤儿。
- 升档：probe_dualwatch（L3/ondemand→L1/deploy，
  §85 deploy 全 L1 门）、probe_char_kill_restore
  （baseline→deploy）。

## 缺陷登记与根治：附件孤儿无回收

杀页探针场景④首跑红（2/2）：插附件字节+清单登记
已落、引用篇目保存未落盘杀页，孤儿永久泄漏。定因：
旧对账真源集=manifest 声明∪引用，孤儿因已声明被
当真源。根治判据整替与原生同源：真源=存续备忘
引用集，候选=（字节店∪清单声明）−引用集，回收
同笔删字节+摘清单条目；三重在途守卫（会话在途集/
清单已触/双读复核），Diag 顺延分因 defer_reason。
合并 C2 后登记生命周期补全：作废笔释放登记、落地
笔释放清单计数。wasm 预算续更 4,460,544 B（实测
4,457,653 B，归因对账整替+登记注册表）。

残留：Idb 后端形态对账 Skip，孤儿靠定删漏斗顺带
回收；对账冷启异步约 1s，极端负载探针可能先检
后回收（Diag 有 defer_reason 为真顺延、无对账行
为时序）。标题仅 blur/Enter 提交为现行口径，杀页
回滚旧题探针只锁原子性，是否改判待裁定。

## 验证账

三支探针实跑 21/32/32 全绿（kill 复跑 2 轮）；
verify_rustweb ALL PASS；cargo persist 单测 7/7。
基线 merge main a3df839（C2+PDF），冲突两处
（persist 登记+C2 屏障并存、manifest 并集）已解。

## 合流账（2026-12-08，main 0731cf6 → ea94001）

- merge main `0731cf6`（存量 4 红/W-c/W1/I1/Phase 2）：
  冲突三处——`tests/l1_manifest.json` 并集（deploy
  30 支含 W-b 三支+dualwatch/kill_restore 升档，nightly
  68 支含 W-c 的 probe_search_hits/
  probe_attachment_failures，baseline 4/ondemand 8，
  probes 110 支 lock_contract 全保留，tier 字段与
  tiers 表逐支一致、无重复无孤儿）；`verify_rustweb.sh`
  两侧锁并存，wasm 预算按合流实测续更；
  `docs/DOCS.md` 重生成（reports 544 份）。
- merge main `ea94001`（Phase 3 文本下沉）：冲突两处
  ——wasm 预算注释并集、DOCS 重生成（reports 546
  份）；manifest 无冲突自动并入。
- 合流实测主 wasm 4,468,046 B，预算续更 4,471,046 B
  （实测 +3,000，归因 Phase 3 core 四模块入链与
  W-b 附件回收叠加）。
- 验证：verify_rustweb ALL PASS、verify_docs 全绿；
  新三支探针合流 dist 复跑全绿（import_merge_gate
  32/32、dualwrite_drift 32/32、kill_inflight 21 ✓，
  ④ 孤儿键集已回收为 0）。kill_inflight 缺省起服
  旧归档 33916704dd（W-b 未部署）时 ④ 红，属归档
  口径非合流回归；探针补冷启对账有界轮询与失败
  Diag 定位行，persist 对账 ok 行补 refs/manifest
  计数（决策可读）。
