# 部署账：日志导出图标批 2026-12-08

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

## 内容

- 日志视窗导出钮文本改复用 export SVG 图标 `de5c0396`
  （合入 `6d9d2619`），居中偏差 0，probe_diag_ui 锁行为。

## 验证

- 构建：共享 target 缓存烘焙旧 worktree 路径
  （Moment-logicon）致 gen-index/build.rs 读源失败，
  touch 生成器与 build.rs 强制重编后通过；wasm
  4,492,398 B，生产戳 **e56bfe532f**（deployment
  1bfe530e，sw 实读新戳）。
- staging 天气双 key 注入核值通过（不打印、不入仓）；
  verify_rustweb ALL PASS。
- verify_live deploy 档三跑：28/34、33/34、33/34，
  字节核对 files ok=25 bad=0、LIVE 字节与归档相等；
  红支均为并行负载时序红（TimeoutError、slash 断言
  空读、load_stock boot2），逐支单跑复绿
  （probe_load_stock、smoke-rustweb-gaps 单跑 ALL
  PASS），未取得整档单跑 34/34，如实登记。
