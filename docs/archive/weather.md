# 归档主题：weather（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 11 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **原生补齐调研：搜索匹配域（H18）与天气链（H17）**（2026-12-02，原 audit_search_weather.md）：做法：Library.search 改为并集——FFI searchIdsJson 结果 ∪ 客户端补充扫描命中。补充扫描遍历 memos，对每篇用与 search_text 同口径的提取器（Swift 递归 walk raw 字典）拼小写文本、做 contains。或更简单：直接全量客户端扫描替代 FFI（备忘全量在内存、量级与 Web 列表同为数百篇级，…
- **设置页天气栏差距排查（只排查，未落码）**（2026-12-02，原 audit_weather_settings_gap.md）：天气组是整个设置页里唯一把完整表单摊在主页的组：自绘表单卡 + 整组一个保存钮 + 零校验 + 状态靠输入框 placeholder 暗示。与设置家族的现行体例（主页 = 组头 + SetRow 导航行卡；可编辑项进二级页；语言页即时生效、备份页内动作确认）全面分叉。 两代 Web 都没有天气 key 设置 UI（原版走常量注入、Rust 版走部署注入），无形态可照搬；原生此组是 H17 裁定（默认构建注入 + 设置页自填）落地时按最小…
- **feat_weather_i18n — 天气状况文字进语言包（审计 G-5 落地）**（2026-12-02，原 feat_weather_i18n.md）：日期：2026-11-30。分支 feat/weather-i18n（worktree ~/workspace/Moment-weather-i18n），基线 main 9a0e252（0.9.78）。 范围：原生 MomentWeather.swift + Web weather.rs 双端同裁； 不推送、不出包、不部署，随组版走。 提交：8f2e232（五语包新键）→ e5eff5a（原生）→ fc27905
- **原生天气地址区级精度调优（fix_native_weather_district）**（2026-12-02，原 fix_native_weather_district.md）：双端天气全链通读（Web rust/apps/web/src/weather.rs；原生 rust/apps/ios/app/MomentWeather.swift），逐环对账；处置：首选 和风 GeoAPI 坐标反查（原 fetchQWeather 内的反查块整段迁入，
- **天气位置名按语言覆盖 — 普查、根治与覆盖（fix/native-weather-lang-coverage）**（2026-12-02，原 fix_native_weather_lang_coverage.md）：基点：区级线 fix/native-weather-district 尖 449c73f2。范围：天气位置名（市+区）随应用语言呈现；天气状况文字的五语包口径不在本线。0.9.98 组版第四件（[204]），只落码 + 报告，不出包。；处置：fetched 记行加 lang 字段：qweather 与 caiyun 两条 WEATHER fetched 记行尾各加 lang=\(Self.qweatherLang())（qweather…
- **文末原子集对账统一 + 历史归档天气 key 回溯清理**（2026-12-02，原 fix_trailing_atomic_weather_archive.md）：仓 Overtrees/Moment 为公开仓（2026-11-29 经 GitHub 页实查：Visibility: Public，远端 HEAD 1bec417）。 两枚 key 的载入提交均为已推送主线（origin/main）的祖先——即两 key 均可由任何人从公开 git 历史检出，已构成暴露；工作树侧的后续移除（和风 2026-11-15、彩云载体 2026-11-25）不改变历史可检出性。
- **设置页天气项副标题文案更换 + 五语同步（2026-11-27）**（2026-12-02，原 fix_weather_subtitle_i18n.md）：语言包是 Web 与原生的同一真源（rust/apps/web/lang/），原生构建脚本将其拷入 .app/lang（verify [9] 以 md5 对账）。本次只改真源一处、不分叉；处置：五包同位：删 settings.weather_status、增 settings.weather_sub；每包键数 360 不变（[9] 键集合一致 + 键数断言守恒）。
- **Web 生产天气 key 注入恢复 — 重新部署（fix/web-weather-inject）**（2026-12-02，原 fix_web_weather_inject.md）：用户 2026-12-01 16:26 裁定：恢复天气 key 注入并重新部署。分支 fix/web-weather-inject（自 fix/web-popup-safearea 尖续开）。 内容基线 = 当前生产归档 releases/7520986879（含撤销 toast 安全区 修复），不回退任何已上线修复。key 不轮换、用现行值（用户 2026-11-29 已裁暂不换）。按第四节纪律：key 的值、长度、指纹不入
- **设置页天气分组重构 · 落码报告**（2026-12-02，原 impl_weather_settings.md）：依据：plan_weather_settings.md（主方案）+ audit_weather_settings_gap.md（差距账 S1–S7 / I1–I7 与增补 B1–B5），叠加主线增补口径（键数基线 351、verify 组号 [18]、key() 进程级缓存、命名二选一记账、OpsDirectives 天气 guard 勿伤）。落码完成，未提交、未 bump（落版号由主线统一排）。；处置：WeatherService 新…
- **天气小批 · 登记余项收口（只读准备 + 落码设计，停门）**（2026-12-02，原 impl_weather_tail.md）：commit（:19509-19510）与 clear（:19521-19522）的 UserDefaults.standard.removeObject(forKey: "weatherCacheV1") 各改为 WeatherService.shared.invalidateAfterKeyChange()。flashSaved/logSaved（SET…
- **设置页「天气」分组重构方案（只读调研产出，未落码）**（2026-12-02，原 plan_weather_settings.md）：立项来源：用户反馈现行天气组太平、太杂、不简洁、交互不够优雅，指示可引用系统 API 增优（行为等价更优口径）。本方案全部回源现行实现与 Web 口径，功能等价面以现行实现为准，不丢任何现行能力。
