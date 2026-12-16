# 归档链索引：天气（weather）

> 状态：归档层历史记录——本链只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（归档标注，2026-12-06）

沿革：天气链补齐与设置分组重构：定位与 IP 兜底、区级精度、位置名与状况文字五语、设置页天气栏（后随 P-07 入数据组）。现行口径见 `DESIGN.md` 设置页结构与 README 隐私节。

链内文件：

- `audit_search_weather.md` — 原生补齐调研：搜索匹配域（H18）与天气链（H17）
- `audit_weather_settings_gap.md` — 设置页天气栏差距排查（只排查，未落码）
- `feat_weather_i18n.md` — feat_weather_i18n — 天气状况文字进语言包（审计 G-5 落地）
- `fix_native_weather_district.md` — 原生天气地址区级精度调优（fix_native_weather_district）
- `fix_native_weather_lang_coverage.md` — 天气位置名按语言覆盖 — 普查、根治与覆盖（fix/native-weather-lang-coverage）
- `fix_trailing_atomic_weather_archive.md` — 文末原子集对账统一 + 历史归档天气 key 回溯清理
- `fix_weather_subtitle_i18n.md` — 设置页天气项副标题文案更换 + 五语同步（2026-11-27）
- `impl_weather_settings.md` — 设置页天气分组重构 · 落码报告
- `impl_weather_tail.md` — 天气小批 · 登记余项收口（只读准备 + 落码设计，停门）
- `plan_weather_settings.md` — 设置页「天气」分组重构方案（只读调研产出，未落码）
- `fix_web_weather_inject.md` — Web 生产天气 key 注入恢复 — 重新部署（fix/web-weather-inject）（2026-12-16 处置批补入）
