# 归档链索引：状态栏字色（statusbar）

> 状态：归档层历史记录——本链只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（归档标注，2026-12-06）

沿革：状态栏字色深浅适应多轮：背景采样三轮（采样→完整性→渲染采样）后整层回退拆除，最终回系统默认口径 + 带下内容动态识别（浅色模式深色内容滚入状态栏带时字色变白，根 VC 答 preferredStatusBarStyle）。现行口径见 `DESIGN.md`；采样是量测桶不是根因的教训入 `DEVELOPMENT.md` 六章。

链内文件：

- `diag_statusbar_dark.md` — 状态栏字色深浅往返不回位——诊断（diag_statusbar_dark）
- `fix_statusbar_appearance_toggle.md` — 状态栏三症状统一根治：落定收敛机制（fix_statusbar_appearance_toggle）
- `fix_statusbar_appearance_trigger.md` — 状态栏原生适应补遗——外观切换补案（fix_statusbar_appearance_trigger）
- `fix_statusbar_band_content.md` — 状态栏「带下内容」根治（fix_statusbar_band_content）
- `fix_statusbar_dynamic.md` — 状态栏字色二轮根治：动态识别带区后方实际内容（fix_statusbar_dynamic）
- `fix_statusbar_render_sample.md` — 状态栏字色三轮根治：全页面统一带区渲染采样（fix_statusbar_render_sample）
- `fix_statusbar_rollback_all.md` — 状态栏全页回退（三轮渲染采样整层拆除，回到兜底版）
- `fix_statusbar_root_fullbleed.md` — 开屏白边根治（fix_statusbar_root_fullbleed，2026-11-28）
- `fix_statusbar_sampling.md` — 状态栏字色根治第二阶段：全局背景色采样落码
- `fix_statusbar_sampling_integrity.md` — 状态栏采样完整性审计与根治（fix_statusbar_sampling_integrity）
- `impl_statusbar_native_adaptation.md` — 状态栏字体颜色适应——纯原生方案根治（impl_statusbar_native_adaptation）
- `remove_statusbar_sampling.md` — 背景色采样整套去除（状态栏回系统默认口径）
