# Web 保存世代队列取消守卫修复（体检 A3，2026-12-11）

> 状态：证据 · 修复报告，独立分支待合流；卡块冻结未动。
> 结论状态：现行

- 基线：main `4a3e1b01`，独立 worktree 分支
  `fix/web-savegen-cancel-guard`，不合 main。
- 来源：体检汇总 editor_full_audit_20261211 高项 +
  分面 4 audit_editor_inline_20261211 A3（两报告在各
  自 audit 分支，代码定因、未实测触发）。

## 复现（先实测，后落码）

core 探针测 `cancelled_write_future_without_cancel_advance_stalls_queue`：
写面 future 持票跨落盘 await、poll 至 Pending 后 drop
（组件卸载取消形态），complete 永不执行——异键后续笔
排队不落地、同键新笔合并作废排队旧笔（适配层按 Ok
收口的假象）、运行位永久占用。修复前实跑 13 测全过
（含本 characterization），堵死成立。此测保留为负对照
前提：无 cancel 推进必堵死。证据层级：core 机制层真
future 取消实测；浏览器端卸载时序未实测（触发概率取
决于卸载与落盘 await 的竞速，审计原判不变）。

## 修复

- core `save_gen` 新增 `cancel(id) -> CancelOutcome`
  （Advanced 推进队首 / RemovedQueued 摘除 /
  Absent 无-op），语义单源、纯转移。
- Web `persist.rs` 票据自提交起由 `SeqGuard` 持有跨排
  队+落盘全部 await：正常落地 `guard.finish()` 解除
  武装推进；future 被卸载取消时 Drop 以 cancel 推进/
  摘除并唤醒队首，Diag 常开记
  `SAVE savegen cancel-advance key= gen= epoch=
  state=running|queued next_gen=` 决策行。六写面全经
  守卫，裸 `seq_finish(&ticket)` 清零。
- 登记面同洞一并收口：`save_all`/`save_manifest` 登记
  凭据由 `RegistrationGuard` 持有，取消时 Drop 按落地
  口径只释放清单在途计数（取消笔可能已部分落地，不回
  滚在途 id/已回收集摘除），记
  `session registration released (cancelled)`——
  `manifest_touches` 不再残留整会话误顺延对账。
- 取消笔不回滚：底层写序由平台串行面（IDB 事务创建
  序 / SQLite Worker 队列）保持，推进只解堵。
  panic=abort 下 Drop 不执行，本守卫只覆盖 future 取
  消面（与审计定因面一致）。

## 数据四维

- 实时：取消即推进队首，后续保存当会话恢复落地。
- 准确：Absent 无-op，作废/已完成笔守卫迟到不误推；
  屏障 epoch 不回退、已作废旧笔不复活。
- 完整：六写面全守卫；登记计数取消释放不残账；同键
  合并假 Ok 的堵死前提被解堵消除。
- 可靠：Diag cancel-advance 断点可读（key/gen/state/
  next_gen）；借用冲突记 warn 不静默。

## 验证（本 worktree 实跑）

- `cargo test -p moment-core --lib save_gen`：17 测全
  过（原 12 + 堵死负对照 1 + cancel 四测：运行推进恢
  复、排队摘除 FIFO 不动、Absent 无-op 负对照、屏障/
  保序取消语义）。
- `cargo check -p moment-web --target
  wasm32-unknown-unknown`：sqlite-backend 与默认双形
  态均过（警告为存量，非本批文件面）。
- `verify_rustweb.sh` §88 扩取消守卫锁（守卫 Drop、
  cancel-advance、guard.finish() 恰六处、裸
  seq_finish 禁入、cancel 五测名在位）：本分支绿；
  对修复前 main 树跑同节 11 项全红，负对照成立。
- 未验：浏览器端真卸载取消时序、合流 dist 探针、真机
  ——归合流后全量门禁与部署验证，本线不冒充。
