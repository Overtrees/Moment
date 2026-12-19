# 存量探针红审计修复（2026-12-08）

> 状态：证据层历史记录（落码账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

基线：main `25af61d`（feat/reds），归档 `d4d6ca21f7` 自服务逐支单跑复现后修复、复跑。
结论：10 支无一真回归；9 支探针漂移已改判/加就绪门，1 支（dualwatch）已由 main `f80f9ee` 修竞态、本批复跑绿。产品代码零改动，卡块冻结零触碰。

## 逐支定性表

| 探针 | 复现 | 定性 | 处置 | 复跑 |
|---|---|---|---|---|
| delete_undo | 1 红：重载后行仍隐藏 | 探针时序漂移：固定 1000ms 可能落在种子列表未被持久态替换窗口；定因脚本同序列轮询 count 恒 0、Diag holds 正常 | 就绪门：等本启 `recycle bin holds` 递增 + 开屏卸载再判隐藏 | ALL PASS |
| dualwatch | 绿 | 已修（main `f80f9ee` 竞态），harness 基线旧 | 无改动 | ALL PASS |
| export_fail_diag | 3 红：export panel closed / discarded 收敛 | Diag 漂移：`export panel closed` 已迁 trace 档（export.rs `diag::trace`），探针未开 trace | 8 个 context 加 trace init | ALL PASS |
| img_reserve | timeout：再访 `.detail` | 探针时序漂移：重载后 `glass-search-trigger` attached 早于列表行渲染，点击落空；另基线长文档段漏 `baseReachable` 守卫、基线不可达时崩整支 | `openByTitle` 就绪门（标题在场+开屏卸载）替换三处点击；基线段补 SKIP 守卫 | ALL PASS (7)，基线对照 SKIP 登记（run_all 未接线第二服务） |
| lightbox_page | 2 红：IMGPAGE open / ATT -> shared | Diag 漂移：两行均已迁 trace 档 | context 加 trace init | ALL PASS |
| menu_attach | 1 红：EDIT menu closed | Diag 漂移：`menu closed` 已迁 trace 档 | context 加 trace init | ALL PASS |
| page_transitions | 2 红（原报 3）：CENSUS leaving / IMGPAGE open | Diag 漂移：CENSUS（log_census）与 IMGPAGE 均 trace 档 | 7 个 context 加 trace init | ALL PASS |
| root_dim | 2 红：IMGPAGE open / CENSUS imgp | Diag 漂移：同上 | context 加 trace init | ALL PASS |
| splash_replica | MERGED 2 红：F-F light/dark（S5 等段红为负对照预期） | Diag 漂移：`SPLASH phase *` 已迁 trace 档，audit 取不到 exitT | 2 个 context 加 trace init | ALL PASS |
| smoke-rustweb-tails | 1 红（rc=0）：editor bg #FAFAFA | 探针色值漂移：浅色根底 2026-11-28 改判 #DAE3F0（--color-editor-bg），断言硬编码旧值 | 改锁行为：html/body 延伸底 == `--color-editor-bg` 令牌现值 | rc=0 无红 |

## 根因归类

- Diag trace 档迁移未同步探针（6 支）：波次2 Diag 分级把成功流水（IMGPAGE/CENSUS/SPLASH phase/menu closed/export panel closed/ATT shared）迁 trace 档，断言这些行的探针须显式开 `moment_diag_trace_v1`（delete_undo 先例）。失败/决策行仍常开，产品口径无误。
- 就绪门缺失（2 支）：固定等待/attached 判据早于真实就绪，改等行为信号（Diag 落账、标题行在场、开屏卸载）。
- 硬编码色值（1 支）：改锁令牌等值。

## 登记

- img_reserve 基线对照（③ 几何一致、① 基线解码 20/20）仍 SKIP：run_all 未接线基线服务，恢复判据须主线接第二服务后以双 base 复跑。
- 本批仅改 tests/ 9 文件；未合 main、未部署。
