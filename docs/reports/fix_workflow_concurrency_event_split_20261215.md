# workflow concurrency 按 event 分组根治（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：现行

证据层级：本地门禁实测；Actions 并行结论见合流回报（CI 层，不冒充真机终判）。

## 定因

`ios-simulator.yml` concurrency 组旧为 `ios-simulator-${{ github.ref }}`，
push 核心景与 workflow_dispatch audit 同 ref 同组，`cancel-in-progress: true`
下互取消/串行排队。audit 第四轮 run 49535705370 queued 约 72 分钟未出结论，
单轮实跑仅约 12–17 分钟，耗时大头是同组排队而非景本身。

## 根治

组名改 `ios-simulator-${{ github.event_name }}-${{ github.ref }}-${{ inputs.targets }}-${{ inputs.audit }}`：

- push 与 dispatch 分组，互不取消、并行跑；
- targets 拆分（duo/iphone/ipad 分开发）各自成组并行，形态矩阵动态调度；
- audit 拆景分发各自成组并行；
- 仅同 event+同 targets+audit 组合的新跑取消旧跑（陈旧取代语义保留）。

## 锁

`scripts/verify_gate_hygiene.py` 冷 daemon 不变量段加并发分组锁：
group 行须含 `github.event_name`、`inputs.targets`、`inputs.audit`，
旧组名负对照实测红、现行绿，整档 hygiene rc=0。
