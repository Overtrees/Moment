# deploy 档 6 红修复（2026-12-08）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

verify_live `524bf362d9` deploy 档 30 支 24 过 6 红，
逐红定因修复，本地 dist 复跑 6 支全绿。

## 逐红账

| 探针 | 定因 | 处置 |
|---|---|---|
| probe_idb_split | 环境：WebKit 系统依赖缺失 exit 127；补装后旧 dist 假红 | 补依赖+新构建复跑 31/31 全绿，无码改 |
| probe_state_resilience | 同上 | 复跑 231 断言全绿，无码改 |
| probe_load_stock | 同上 | 复跑 ALL PASS，无码改 |
| probe_recycle_bin | 同上（非 Phase 4 recycle 下沉回归） | 复跑 ALL PASS，无码改 |
| probe_dualwatch | 探针漂移：全新 profile 种子态未落盘、双库皆空走 seed path 不对账不计数（产品口径）；救援快照启动时被 diag 折入清除、事后直读恒空；Diag 节流读到上一启行 | 探针改判注血统：首启真实编辑落盘造持久态、快照写入面捕获、等本启 Diag 行落盘再读。ALL PASS |
| probe_char_kill_restore | 真回归：MD 源码态 `mdText` 臂只落模型不落盘，且 mdsrc 被排除在增量同步与 pagehide 保险丝外，杀页丢字 | 根治：`mdText` 变更当笔 persist（世代队列合并、恒等跳过）、mdsrc 入脏集供保险丝尾巴、apply_sync_map 源码前缀分形+单测。9/9 ALL PASS，blur_commit 相邻全绿 |

## 验证

- 本地 dist（MOMENT_SQLITE=1，wasm 4,467,982 B）6 支全绿。
- verify_rustweb ALL PASS、verify_docs 全绿。
- 卡块冻结零触碰；断言锁行为（落盘/恢复/计数），
  Diag 仅作第二面证据。
