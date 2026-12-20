# 归档主题：seed（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 8 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **种子 demo 5 条补齐（feat_seed_demo_backfill）**（2026-12-02，原 feat_seed_demo_backfill.md）：2026-11-29 立项：用户指示把原版内置示例备忘 5 条也补进现行种子集 （源数据唯一事实源 = 原版归档 src/app/demo-memos.js 的 buildBuiltinMemos()）。本批落码 + 本机编译级自检，不出包不推送。
- **种子占位文可执行覆盖全（feat_seed_placeholder_coverage）**（2026-12-02，原 feat_seed_placeholder_coverage.md）：用户 2026-12-01 17:05 裁定：六串种子占位文补齐可执行覆盖，消灭人工抽验格。 背景：种子走键两批（[199]/[200]）只锁「写入点经语言包键解析」这一静态事实； 「新建时实际写入值 == 当前语言包解析值」没有可执行验证面，0.9.97 装机判读时 只能人工抽验。本线只加覆盖，不动六串的键值与写入语义，不新增桥正文写入 工具，不出包——与 [201]/[202]/[204]/[205] 同乘 0.9.98 组版（合流…
- **工厂种子文走键第二批（fix/factory-seed-i18n-2）**（2026-12-02，原 fix_factory_seed_i18n_2.md）：基线 fix/seed-placeholder-i18n（46b8c3ac，叠第一批），分支 fix/factory-seed-i18n-2，本线只到分支收官、不出包，随 0.9.97 按序合流（i18n 线 → 种子第一批 → 本批）。来源：第一批附记列账的 Web ops.rs 同类工厂字面量两处（callout「提示内容」、列表项「列表项」）；用户 2026-12-01 15:52 裁定同类两处也双端走键，并按任务书先做双端工厂写…
- **图文卡种子占位文双端同改走键（fix/seed-placeholder-i18n）**（2026-12-02，原 fix_seed_placeholder_i18n.md）：基线 main b6bdf1b6（0.9.96），分支 fix/seed-placeholder-i18n，本线只到分支收官、不出包，随 0.9.97 在 fix/i18n-live-refresh（fdf87782）之后合流。来源：fix/i18n-live-refresh 键值普查列账的唯一待裁项——图文卡种子占位文「点击输入文字」/「点击输入说明文字」双端硬编码且落进文档数据；用户 2026-12-01 15:44 裁定双端同改走…
- **P-01 空库重播种子根治（fix_seed_replant_gate，2026-12-03）**（2026-12-03，原 fix_seed_replant_gate_20261203.md）：种子集改判（2026-12-02）把播种触发定为「库内记录为零即整集播种」，收口标记退出门控。明示后果即缺陷面：用户主动删光全部备忘后重启，6 篇演示种子整集重播（产品审计 P-01，两端同型：原生 Library.load 首灌支只认 memoCount == 0、Web plant_seed_if_empty 只认 memos.is_empty()）。
- **种子场景补日语/繁中两轮（fix_seed_scenario_ja_tw_rounds_20261202）**（2026-12-02，原 fix_seed_scenario_ja_tw_rounds_20261202.md）：主线桥跑实证缺口（2026-12-02）：原生桥场景 seed_placeholder_roundtrip（[203] 覆盖锁的可执行面）只跑 zh-CN/ko-KR/en-US 三轮，五语缺 ja-JP 与 zh-TW——种子六串的「新建写入值 == 当前语言包解析值」在这两语的原生侧仍只有人工抽验格。本线补齐两轮并把语言集与夹具容量一并入锁。
- **种子集改判落地（fix_seed_set_first_memo_removed_20261202）**（2026-12-02，原 fix_seed_set_first_memo_removed_20261202.md）：种子集双端原本不同集：原生 7 篇 = 基础集 seedMemos（guide《使用指南》+ welcome《第一篇备忘》）+ demoSeedMemos 5 条；Web sample_data_at 本就只有 6 篇（demo_guide + demo 5 条，从未含 welcome）。本裁落点：原生删 welcome 后双端同集 6 篇。 触发旧形态：原生三支——空库且未收口（memoCount == 0 && !seedMarke…
- **Web 首帧一跳根治（fix/web-firstframe-sync-seed，2026-11-29）**（2026-12-02，原 fix_web_firstframe_sync_seed.md）：组版 0.9.73 续行在 tree 对本版 dist 实跑 probe_img_firstframe： 六腿 4 过 2 红——①③⑤ 过；②④ 红（逐节点归因、非探针伪 影，见 release_0.9.73.md §三）。本线根治：只落码 + 本机 自检，不构建 dist 不部署，探针复跑归组版续行。基线本地 main 649cbd4。
