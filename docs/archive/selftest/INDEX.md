# 归档链索引：UI 自检驱动与覆盖矩阵（selftest）

> 状态：归档层历史记录——本链只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（归档标注，2026-12-02）

沿革：App 内 UI 自检驱动（uitest_*）的方案、地基与分波落地，及自检全场景覆盖矩阵总注册表；驱动与场景已入现行冒烟/桥工具体系，计划使命结束。现行守门清单见 `TESTING.md` 与 `docs/DOCS.md` 第二节指针。

链内文件（按执行序）：

- `plan_ui_selftest_driver.md` — 桥内 UI 自检驱动方案（App 内脚本化回路 + 几何量测 + Diag 证据）
- `impl_uitest_u0.md` — U0 地基落码报告（桥导航通道 + 在席 EditorModel 注册表）
- `impl_uitest_u1.md` — U1 落码报告：自检驱动核 + S1 场景 + 在席四工具入册
- `plan_selftest_coverage.md` — 自检全场景覆盖矩阵（UI 驱动 × 桥层场景总注册表）
- `impl_selftest_u2u3u5.md` — 自检覆盖矩阵 U2/U3/U5 探针落地
- `impl_uitest_u4a.md` — U4a 落码报告：自检驱动第二波第一批（六景 + 驱动核泛化）
- `impl_uitest_u4b.md` — U4b 撤销面场景批实装报告（EDT-14 undo_redo_roundtrip）
