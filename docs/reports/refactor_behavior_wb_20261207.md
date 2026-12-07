# 行为锁 W-b 数据面探针（2026-12-07）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-07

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
