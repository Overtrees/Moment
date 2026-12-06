# 归档链索引：撤销/重做（undo）

> 状态：归档层历史记录——本链只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（归档标注，2026-12-06）

沿革：撤销体系三轮：E2 落码（审计 F-10/11/12）→ 三症根治与选区恢复 → 历史核心重构（焦点不记账 + 载荷完整性锁）。现行机制见 `ARCHITECTURE.md` 编辑器节。

链内文件：

- `fix_undo_redo_apply.md` — 撤销/重做三症根治（fix_undo_redo_apply）
- `fix_undo_step5_selection.md` — fix_undo_step5_selection — EDT-14 步 5 选区恢复实测缺陷根治
- `fix_undo_step7_adjudicate.md` — 撤销步 7 / 重做光标落开头 — 裁定与根治（fix_undo_step7_adjudicate）
- `fix_undo_system_ui_feedback.md` — 三指撤销/重做系统提示面缺失（fix_undo_system_ui_feedback）
- `fix_undo_view_sync_step7.md` — 撤销面三项收口（fix_undo_view_sync_step7）
- `impl_editor_undo_e2.md` — E2 撤销体系落码报告（审计 F-10 / F-11 / F-12）
- `refactor_undo_history_core.md` — 撤销/重做第三轮根治：焦点不记账 + 载荷完整性锁（refactor_undo_history_core）
