# 实施报告：诊断残 gap S1 — 原生 PDF 失败支桥路（2026-12-06）

> 状态：证据层历史记录 · 最近核对 2026-12-06
> 结论状态：现行

立项：`docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md` §三 S1。
基线：`/data/Moment` 当时 `main` `5a203204`。本线只做 S1，
不做 S2/S3。

## 一、做了什么

另立 read 级桥工具 `export_fail_probe`（不改
`export_probe` 成功面既有判据与计数）：

1. `PdfFailInject`（`MomentExportPdf.swift`）：可开关注入
   `createZeroPages` / `createRender` / `nav` / `draw`；
   `take*` 取走即清，生产路径恒为 none。
2. 失败出口单点化：`PdfMaker.failCreate` /
   `failNav`，`PdfDrawEngine.failDraw`——自然失败与受控
   注入共用同一 Diag 记行字面。
3. `BridgeExportFailProbe`：负对照（武装后直接 take 消费、
   不经导出出口 → 三条失败前缀不得新出；idle take 皆空）
   → 正激发 create（`PDF make create failed: zero pages`）
   → nav（`PDF make nav failed`）→ draw（`PDF draw failed`）。
4. 清单 46→47：`MomentBridgeProtocol.toolNames`、中继
   `worker.js`、DD211 export 模块 mcp 增
   `tool:export_fail_probe`；B16-3/15/24 与 EX217-13 同步。

## 二、数据四维（导出钩子）

本线属观测性/覆盖。对 `PdfMaker` / `PdfDrawEngine` 仅加
「注入位为 none 时零行为」的钩子，成功面字节/文本层/视觉
判据未改。

| 维 | 交代 |
| --- | --- |
| 实时性 | 注入短路在 `make`/`render` 入口，不增加成功路径等待；失败回调仍经原 `finish`/`completion` |
| 准确性 | 失败记行字面与自然失败同形（create 原因 `zero pages`/`render`；nav/draw 前缀不变）；断言按 Diag 标记后窗口检索，不锁时间戳文本 |
| 完整性 | 三条失败决策行均有主动激发；负对照覆盖「未注入不记行」与「take 消费不记行」 |
| 可靠性 | `take*` 取走即清，探针 `finish` 再 `clear`，避免残留毒化后续导出；不经 `diag_tail` 冒烟入口 |

## 三、本机验证

- `python3 bridge/relay/check_manifest_sync.py` → MANIFEST SYNC OK（47）
- `bash rust/apps/ios/app/verify_ios_select.sh 16 211 217`（B16 清单 + DD211 + EX217）
- `bash scripts/verify_docs.sh`
- **未跑**：真机 MCP 调用 `export_fail_probe`；全套 `--live`；四阶全量出包门；全仓 `cargo test`

## 四、三条失败行覆盖

| 决策行 | 激发 | 断言名 | 真机 |
| --- | --- | --- | --- |
| `PDF make create failed`（zero pages） | `PdfFailInject.arm(.createZeroPages)` → `PdfMaker.make` | `fail_create_zero_pages` | 未跑 |
| `PDF make nav failed` | `.nav` → `PdfMaker.make` → `failNav` | `fail_nav` | 未跑 |
| `PDF draw failed` | `.draw` → `PdfDrawMaker.make` → `failDraw` | `fail_draw` | 未跑 |

负对照：`fail_neg_take_idle_*`、`fail_neg_{create,nav,draw}`、
`fail_neg_draw_inject_cleared`。

## 五、不要做的（已遵守）

未弱化 R15 / DD211；未改合流硬门/文档门脚本；未把诊断日志
改成冒烟；未动个人开发者账号；未做 S2/S3。
