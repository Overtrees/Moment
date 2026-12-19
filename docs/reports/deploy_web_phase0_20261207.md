# Web 部署（2026-12-07）：重构 Phase 0 合入 + MD P0 两件上线

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

重构 Phase 0 三线（基线量测、编辑页特征探针、MD 交互 P0 两件
根治）合入 `main` 并部署上线。生产戳 **`eed8f4d225`**
（前戳 `a878793d7b` below-mid 补部署批）。

## 1. 合入与构建账

- 合入：`feat/editor-state-overhaul` 三笔（`e26777b` 基线、
  `7430b8c` 特征探针、`7f76f7b` P0 根治）fast-forward 入
  `main` 并推送，远端与本地逐字一致（`7f76f7b`）。
- 构建树 = `main` HEAD **7f76f7b**，口径 `MOMENT_SQLITE=1`
  显式传入 + release；本机 clang 18 / blake3 重装后构建
  （环境重启曾致工具链丢失，Phase 0 线 C 的调试构建验证
  本次以生产旗标全量重建替代）。
- 产物：dist **28 文件**，主 wasm **4,406,511 B**，
  `moment-web.e4e8264faa.js`，sw `VERSION = eed8f4d225`。
- 归档：`~/workspace/moment-releases/eed8f4d225/`（干净无 key）。

## 2. 门禁账

- `scripts/verify_rustweb.sh`：ALL PASS；`verify_docs.sh`：
  全绿（667/667 状态标注）。
- Phase 0 基线与特征账见
  `overhaul_phase0_baseline_20261207.md`（复用率 11.2%）、
  `overhaul_phase0_characterization_20261207.md`（104 断言
  89 绿 15 红逐条定性）、`fix_md_p0_fence_hr_20261207.md`。

## 3. 部署账

- staging = dist 副本 + 线上 `__APP_CONFIG__` 块注入（127 B，
  双 key 与仓外 key 文件逐值一致，未打印）；部署器仓内单源
  `scripts/deploy_api.py` 直传 canopies-moment production：
  **28 文件、5 增量上传 / 23 已在位**，deployment
  **88c105d7.canopies-moment.pages.dev**。
- staging 用后销毁，仓库与归档无 key。

## 4. verify_live 与消费方验证

本机 Chromium 出网被代理拦截，消费方探针以等价方式执行：
先证线上字节与归档逐字一致，再对归档 dist 本地起服务跑探针。

| 项 | 证据 | 结论 |
|---|---|---|
| 主域切版 | 主域 `/sw.js` 实读 `VERSION = eed8f4d225` | ✓ |
| LIVE == ARCHIVE | index 去 config 逐字节一致；其余 26 文件 md5 全等；wasm 4,406,511 B md5 一致；双 key 在位且逐值一致 | ✓ |
| P0 消费方 | `probe_char_p0_fence_hr` ALL PASS（/code 围栏、--- 分割线、负对照） | ✓ |
| 关联面 | `probe_gap_below`、`probe_md_bistate`、`probe_md_todo_toggle`、`probe_char_card_guard` 均 ALL PASS | ✓ |
| 已知红对照 | slash 6 红、transitions 3 红、selection 2 红、kill_restore 1 红，与特征集已定性清单逐条一致，无新增回归 | ✓ 登记 |

## 5. 遗留

- 特征集新真缺陷 7 类 + AL-5 杀页暴露面排入重构波次 1
  前置清单；带红探针待缺陷修复或登记豁免后入闸，
  `probe_gap_below`/`probe_md_todo_toggle`/卡块护栏建议入
  run_all（本次未擅自改 run_all 登记面）。
- D-1 账目 CONTEXT 与后续报告不一致，待对账销账。
- iOS 未动（P0 不同病）；below-mid 真机体感仍归装机判读。
