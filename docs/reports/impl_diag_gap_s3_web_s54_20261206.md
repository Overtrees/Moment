# 实施报告：诊断残 gap S3 — Web §54 同构收口（2026-12-06）

> 状态：证据层历史记录 · 最近核对 2026-12-06
> 结论状态：现行

立项：`docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md` §三 S3。
基线：`/data/Moment` 当时 `main` `83270986`。本线只做 S3，
不做 S2。

## 一、做了什么

1. **补登记 §二.3 清单洞**（`rust/apps/web/diag_coverage.manifest`）：
   - `editor-layers` 增锚：`export pdf collect failed, window closed`、
     `export pdf window gone before write`（原有
     `export pdf blocked by popup blocker` 保留）。
   - 新行 `home-multi-export`（`list.rs`）：
     `multi export pdf blocked by popup blocker`、
     `multi export pdf window gone before write`。
2. **挂探针**：
   - 新探针 `tests/probe_export_fail_diag.mjs`：读
     `moment_diag_v1`；负对照（成功 PDF 无失败前缀；正常
     关面板无 discarded）+ 正激发（编辑页 blocked/gone、
     多选 blocked/gone、开场抢关 open discarded）。
   - 既有 `smoke-rustweb-export.mjs` 挂到 `editor-layers` /
     `editor-export`（已含 blocked 提示链与面板开闭，且读
     Diag）。
3. **`share` 保持 `diag:`**：定性注写明无头难激发原因（见
   §三盘点）。未引入 iOS `scenario:`/`tool:`/`surface:`。
4. **未落地「有锚必 probe」加强**：先盘点 23 条仅 `diag:`
   条目（§三）；本批只收 PDF/导出主题，避免误伤。

## 二、补登记与探针对照

| 锚 | 清单模块 | 检测路径 | 本机激发 |
| --- | --- | --- | --- |
| `export pdf blocked by popup blocker` | editor-layers | probe_export_fail_diag + smoke-rustweb-export | stub `window.open→null` |
| `export pdf window gone before write` | editor-layers | probe_export_fail_diag | stub 开窗 `closed:true` |
| `export pdf collect failed, window closed` | editor-layers | 同上探针文件（读 Diag）+ diag:EDIT | **未稳定激发**（须劫持 collect 通道）；入册+注 |
| `multi export pdf blocked by popup blocker` | home-multi-export | probe_export_fail_diag | 多选 PDF + open→null |
| `multi export pdf window gone before write` | home-multi-export | probe_export_fail_diag | 多选 PDF + closed 窗 |
| `export panel closed` | editor-export | probe_export_fail_diag + smoke | 正常 Esc 关闭（负对照：无 discarded） |
| `export close/open discarded` | editor-export | probe_export_fail_diag（读 Diag + 锚头） | 抢代际尽力激发；本机跑常收敛到 panel closed，不把 discarded 当硬红 |
| `make file failed` / `download failed` | share | diag:EXPORT only | 无头难激发，见盘点 |

负对照：成功 PDF 路径不得出现 blocked/gone/collect；正常
关面板不得出现 discarded；gone 路径不得误报 blocked。

## 三、23 条仅 `diag:` 盘点（加强评估，本批不落地）

盘点时点：S3 改清单前的 23 条。S3 后 `editor-layers` /
`editor-export` 已有 `probe:`；`share` 仍仅 `diag:`。

| 模块 | 无头稳定激发？ | 建议 |
| --- | --- | --- |
| share | 否（File/下载失败支须深度桩） | 保持 diag: + 注 |
| diag-core | 部分（环超限需灌 2000+ 行） | 保持 |
| imgsize | 难（缓存满/坏值） | 保持 |
| home-cover | 部分（需无封面有候选夹具） | 可后续 |
| i18n | 部分（缺键/坏包） | 可后续 |
| wiki | 是（`[[` 源） | 可后续 |
| warmup | 难（空闲调度） | 保持 |
| errbadge | 部分（灌溢出） | 可后续 |
| editor-dispatch / focus / slash-fx / js-bridge / sheets / bridge* / scroll / cards* / render / columns / hooks-columns | 多数需编辑器交互或桥态；部分已有邻接探针可挂 | 分批，不本批强改 |
| editor-cards-fx | 需补拉失败 | 保持/后续 |
| editor-layers / editor-export | **本批已挂 probe** | — |

结论：若干条无法在无头稳定激发；禁止为变绿删锚或改成空锚+注。
「有锚必 probe」加强暂不写入 §54 判据。

## 四、本机验证

- 抽取 `verify_rustweb.sh` §54 静态段单独跑（不跑全套 rustweb）
- `node tests/probe_export_fail_diag.mjs` → ALL PASS（对
  `http://localhost:8096/` 现有 dist；编辑/多选 blocked+gone
  与负对照均绿；面板 discarded 为尽力项）
- `bash scripts/verify_docs.sh`
- **未跑**：全套 `--live`、全仓 `cargo test`、全套 `verify_rustweb.sh`

## 五、不要做的（已遵守）

未弱化 §54；未改合流硬门/文档门脚本；未把诊断日志改成
一类冒烟；未引入 iOS MCP token；未做 S2；未 push/部署。
