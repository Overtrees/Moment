# Web 部署（2026-12-07）：重构波次 2 + 横幅层叠修复上线

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

波次 2 三线与无痕横幅层叠修复合入 `main` 并部署上线。
生产戳 **`a383121819`**（前戳 `f463ca52d2` 三缺陷批）。

## 1. 合入与构建账

- 合入：波次 2 三线（`37a696c` 退役、`f28a29d` 分级、
  `da47850` verify_live/Diag）+ 合流锁面 `63862d7` +
  横幅报告 `011c69b`（修复代码随合流笔收走）；全实底
  错向笔 `fbdde5d` 已 revert（`d9dc048`）未上线。
  322 文件 +4,903/−11,100，推送 `011c69b`，CI success。
- 构建 `MOMENT_SQLITE=1` + release，dist 28 文件，主 wasm
  **4,422,176 B**，sw `VERSION = a383121819`；归档
  `~/workspace/moment-releases/a383121819/`。

## 2. 内容账

- 退役：小件删净约 380 行、Bridge 测试面 33,693 行隔离、
  斜杠双轨收口、启动色对齐、FFI 35→33；PDF 登记缺口
  排期。账见 `refactor_wave2_retirement_20261207.md`。
- 分级：l1_manifest（deploy 25/nightly 65/ondemand 9）、
  探针退役合并、撞号修复、假 live 标注，净删 7,990 行。
  账见 `refactor_wave2_gate_tiering_20261207.md`。
- verify_live.py 入仓、Diag 约 302 处迁 trace 档。账见
  `refactor_wave2_live_verify_diag_20261207.md`。
- 横幅：层叠上下文困局根治，迁 App 根层。账见
  `fix_banner_editor_stack_20261207.md`。

## 3. 部署与验证账

- deploy_api 直传 production：28 文件、13 增量 / 15
  已在位，deployment **e3982abc.canopies-moment.pages.dev**。
- verify_live.py 实跑：index 逐字节全等、sw 戳一致、
  文件 25 全等、双 key 核值一致。
- L1 deploy 档 25 支：11 过 14 红，逐红分类修复中
  （Diag 口径同步/真回归/存量对照），定账后另记；
  字节全等与 CI 真绿不等于 L1 全绿，如实分档。
- 横幅真机观感归用户装机判读，未记真机通过。
