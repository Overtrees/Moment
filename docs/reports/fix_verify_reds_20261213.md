# verify_live 红4支定因（fix_verify_reds，2026-12-13）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据

分支 `fix/verify-reds`，不合 main。verify_live deploy 档戳 `3ac149d55c` 红4支：probe_state_resilience 超时 240s、probe_load_stock FAILED 7、probe_recycle_bin 找不到 h1.page-title、probe_dualwrite_drift 未回报。

## 定因：非产品回归、非探针过期，负载假红 + 口径隐患

1. 四支对归档包 `~/workspace/moment-releases/3ac149d55c` 串行单跑全 ALL PASS（recycle_bin 全环、load_stock boot1/boot2 memos=6→8、dualwrite_drift asserts=32 fails=0、state_resilience S7e/S8a/S8b/S9 全过）。
2. 树内 dist 与归档 wasm 逐字节一致（md5 同 `3ac149d55c…`），排除陈旧 dist 测错包。
3. 红发时合流线构建/CI 监视/verify_live 并行抢 CPU（4 核），探针内固定 sleep 与 waitForSelector 窗口被拉长：state_resilience 单跑约 90s 级、负载下超 240s 探针超时；recycle_bin 首页未落定即 $eval h1.page-title；load_stock boot2 状态未应用类断言同源。
4. 口径隐患：verify_live 对自服务探针（distArg）传 http BASE，探针忽略并回落树内 dist——本次同字节未爆，树内 dist 陈旧时即测错包假红/假绿。

## 根治（scripts/verify_live.py）

- 自服务探针（源码含 distArg）非 live 档传归档目录，测的正是部署包。
- 首跑红串行复跑一次：复绿明示 FLAKY-PASS（附首跑红尾），不冒充首跑绿；二跑仍红才计红。

## 未验

整档 verify_live 复跑归合流线串行执行；真机终判未报。
