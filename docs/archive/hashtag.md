# 归档主题：hashtag（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 8 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **正文行内 hashtag 胶囊根治（HT236）**（2026-12-04，原 fix_editor_hashtag_pill_20261204.md）：通读原生编辑器行内渲染全链与 Web 对照后，缺口在两层、且双端均无 正文胶囊先例（本项为用户钉死的新增产品口径，行为基准 = 卡面 .glass-tag 令牌族 + Web Enter 臂成形时机）
- **编辑面回车成形跟进线（fix_hashtag_enter_form_20261205）**（2026-12-05，原 fix_hashtag_enter_form_20261205.md）：起因：0.9.117 装机桥验 hashtag_pill_roundtrip 步 3「enter forms pill」红——键入 #标题 后回车，胶囊未成形、EDIT hashtag form 记行缺席。前线（fix_hashtag_fullchain_20261204）「非 IME 回车同拍成形」为代码读结论，本线以 117 在装活证（桥复跑 + Diag 原始时序）重新定因，结论：双断点——…；处置：重载门触发析取并入 versi…
- **hashtag 卡面映射全链根治线（fix_hashtag_fullchain_20261204）**（2026-12-04，原 fix_hashtag_fullchain_20261204.md）：环 1 续 · IME 组字提交路径定因（代码层 proven，取代前线 inferred）；处置：派生取材修复（环 3 根）：MemoItem 新增 paraPlainTexts（MomentHomeDerive.swift）——全部段落块各自的行内文本子节点 text 顺序拼接（link 子节点不下钻，与首子口径的无下钻规则同向）；tags 扫描基面由 paraFirstTexts 换为 paraPlainTexts，扫描本体/去重…
- **列表面 hashtag 根治线（fix_hashtag_list_surface_20261204）**（2026-12-04，原 fix_hashtag_list_surface_20261204.md）：任务书三选一（从未实现 / 派生层丢弃 / 渲染层未接）逐项证伪：派生（§一）在位且与 Web 同口径、渲染两呈现点在位且被全部卡形消费（行卡/方卡/图文卡逐路读毕）、派生输入（落盘账本）重建与加载同路。先行三线（restore / pill / no-hash）均以读码断言链通、端到端装机判读三度登记「未竟面」——该链自 0.6.0 首页重做（553df429 起有 #标签芯片）以来从未在真机被判读过。
- **胶囊去 #（原生面）：渲染态只显标签文字**（2026-12-05，原 fix_pill_no_hash_20261205.md）：线：fix/pill-no-hash-20261205，基点 fix/run-present-residuals-20261205 @ 255757cf（122 = 121 + 双态 + 残件根治 + 本线）。 裁定来源：用户 2026-12-05 18:28——胶囊只显文字、去掉 #，双端同步改。本报告只记原生面；Web 面由并行线落码、其报告互引本报告 §二验收形。；处置：新增 HT236-8（verify_ios.d/11-g20…
- **游程呈现层合并根治线报告（fix_run_decor_todo_hashtag_20261205）**（2026-12-05，原 fix_run_decor_todo_hashtag_20261205.md）：4. 胶囊不画：用户 proven 不画；绘制链（工厂 → 片段 → drawPills → enumerateTextSegments）全程无 Diag 决策记行（proven 覆盖缺口）。首要嫌疑 inferred：TextKit 2 承载下片段工厂未被实际调用（118 单块面与 119 游程同装法、两代胶囊均未装机验过；quote/callout 面饰等同工厂面用户亦未验）。drawPill…
- **卡面胶囊去 # 前缀（impl_card_tag_no_hash，2026-12-04）**（2026-12-04，原 impl_card_tag_no_hash_20261204.md）：证据状态：落码与定向验证已实证（proven，本报告各节标注口径）；全量验证与真机/线上目检归合流批（未竟面如实登记于末节）。
- **斜杠标签（hashtag）恢复 — restore_hashtag_20261204**（2026-12-04，原 restore_hashtag_20261204.md）：标签以纯文本 #值 存在于正文，索引内容即正文纯文本（含 # 原文），无独立标签字段——值映射由文本索引天然成立
