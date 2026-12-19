# 部署账：开屏并行化+纯 SQLite 默认批 2026-12-08

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

## 内容

五支串行合入 main（`a41c688d`），逐支删 worktree+分支
（§8.16 收口机制同批入册）：

- `chore/worktree-cleanup-rule` `7741f71f`：WORKFLOW
  §8.16 线收口即删 worktree+分支。
- `feat/infra-sel-v2` `32cb6aae`：原生选区序列化根治，
  dragstart 数据跨预览块全量覆写；合后补跑
  probe_char_selection_span 运行时探针 ALL PASS
  （含 dragstart plain+html 全量断言）。
- `feat/infra-harness-v2` `1d8b2344`：deploy 档 30 探针
  启动样板单源至 lib/harness。
- `fix/probe4red` `f32e7d33`：存量 4 红探针固定等待改
  条件轮询（与 harness 单源取并集）。
- `fix/web-boot-perf` `1825fdf3`：开屏并行化（胶水
  modulepreload+主 wasm preload+存储 Worker 预热注入）、
  纯 SQLite 默认（停 IDB 镜像与冷启对账，IDB 只留降级/
  救援）、探针读通道改判真值面（lib/truth，与 harness
  形态取并集，轮询保留；dualwatch/idb_split 按主题钉
  dual/idb 后端）。

## 验证

- verify_docs 全绿；verify_rustweb 整档 ALL PASS
  （首跑红于 dist 旧包缺三注入，构建后复绿）；
  cargo test moment-core+moment-storage 全绿。
- 构建：touch 改动源码防旧缓存，wasm 4,500,503 B，
  生产戳 **b7f58c1eae**（deployment fa137f67；
  首部署 05ab8312 因天气 config 注入未替换占位符致
  字节核对红，改替换 `MN-APP-CONFIG:INJECT` 占位符
  重部署，preload/预热注入与 config 同标记共存核过）。
- staging 天气双 key 注入核值通过（不打印、不入仓，
  staging 用后销毁）；归档无 key 干净版落
  `~/workspace/moment-releases/b7f58c1eae`。
- verify_live deploy 档整档 **35/35 全绿（含
  probe_sqlite_default）、LIVE == ARCHIVE b7f58c1eae、
  files ok=25 bad=0、零登记红**（首跑中途 VM 重启
  中断于 15/35 全绿，整档重跑取得 35/35）。
- CI：本账推送后以新 run 为准核。
