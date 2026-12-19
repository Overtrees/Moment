# Web 斜杠插入图片占位卡回推不足根治（线 O，2026-12-17）

> 状态：证据层历史记录（修复报告）· 适用端 Web+iOS · 最近核对 2026-12-17
> 结论状态：现行

## 现象

内置浏览器真机验证观察项：光标行上方用「/」新插入图片占位卡，卡片增高把光标行推到视口底外，页面只回推约 15px、未把光标行拉回视口内。

## 复现账

- 夹具单栏两步定高场景（键盘在位、焦点在编辑器内）：未复现，selection delta=68、geom-settle delta=180 均达标。
- dist 真链路（空段斜杠→块占位卡，`op_insert_media_placeholder` 落占位+尾随空段+focus_req）：resize 模式与假覆盖式键盘模式均未复现（focus delta=83、caretBottom=570→gapAfter=13、占位卡 h=74）。
- 转运期场景复现成立：落焦后失焦（activeElement=body、kb=0）时卡片定高，geom-settle 被 editing 门静默丢弃；焦点恢复因 caret-in-block 跳过（Diag 实证 `slash focus restore skipped caret-in-block`）无落焦触发面，光标行停在带外（复现探针 SCENE3 over=675，量级经场景滚动放大，机制成立）。

## 定因

geom-settle 的 editing 门只认 kb>0 或 activeElement 在 root 内。焦点转运期（斜杠面板点按失焦、键盘下落、focus_req 未落）选区仍在 root 内却被判会话外静默丢弃；且 reveal 量测时卡片高度未落定（骨架→落定）或滚动锚定补偿后无落点复检，终局落点无人兜底（与 iOS 线 G 同族：算术收敛不等于落点达标）。

## 修复（`rust/apps/web/src/editor/js/core.js`）

1. editing 门加选区在 root 内认编辑会话（`root.contains(sel.focusNode)`）。
2. 丢弃留决策行 `caret visible skip why=geom-settle reason=no-editing`，不静默。
3. 落点复检 `scheduleRevealRecheck(why, fresh)`：滚动后 150ms 复量、仍在带外再推至多 3 轮；reveal 后手势滚走（手动账新增）即停；达标记 `caret visible verified` L1 行。
4. bridgeDisposers 清复检定时器。

手动滚动守卫不变：用户手势滚走后 geom-settle 仍 skip（reason=user-scrolled），复检亦因手动账新增即停，不强拉。

## 探针与门禁

- `tests/probe_keyboard_caret_visibility.mjs` 新增两场景：
  - `slash insert transit: geom settle pushes caret in band`（失焦+kb 下落+图高 1400px，断言 over≤-12+决策行；实测 geom-settle delta=859、gapAfter=13、verified 行在账）。
  - `reveal recheck: caret lands back in band`（reveal 后程序性回滚 -68px，复检再推 delta=68+verified 行）。
- 负对照：`MN_NEG_GEOM=1` 摘 geom-settle 触发后转运期场景复红（over=981），机制红如预期。
- `scripts/verify_rustweb.sh` §114 加锁针（`root.contains(sel.focusNode)`、`reason=no-editing`、`function scheduleRevealRecheck(why, fresh)`、`caret visible verified` 及两探针场景名）。
- 验证账：夹具探针 PASS 20 checks；负对照 PASS；verify_rustweb 整档 ALL PASS（2026-12-17 本地）。

## 双端结论

- Web：根治如上（含固定面光标守卫，见下「回归与根治」），生产域部署后以 dist 探针+verify_live 复测（见下「部署复测」）。
- iOS：斜杠图片走 `MomentEditorModelSlash.swift:641` 落占位块+尾随空段落焦，reveal 入口与线 G 同链，`MomentEditorCaretFollow.swift` 已有 `scheduleRevealRecheck` 落点复检（钳位与收敛两路，:241/:252），无 Web 的 editing 门丢弃面。新增模拟器景 `kb-slash-insert` 实测同组合：首跑假绿（真点落空白聚焦首段、量错段）经插入落定断言揭出；真点空段坐标三跑不稳（段帧/caretRect 坐标与落点差一至两行、reveal 滚动再移位）后改 becomeFirstResponder 落焦入口（真点升键盘避让由 kb-avoid/kb-card-blank 两景覆盖），景断言 insert-applied+insert-visible+typed-visible 三面，CI run 50029382099 success：insert-applied PASS（imgIdx=13、焦点落尾随段）、insert-visible PASS（rowBottom=504、kbTop=546、gap=41）、typed-visible PASS（gap=41）。iOS 无同病：斜杠插图后 reveal+落点复检收敛至 kbTop-41 令牌。

## 回归与根治（probe_card_menu ③）

部署必跑档复测揭出本线回归：编辑态点图片区不触发系统选图。定因（Diag 实证）：底表关闭时光标在 fixed 底表输入面内（caretBottom=852 恒定），selection/geom-settle 各推滚 12px 且 gapAfter 恒 0（窗口滚动移不动固定面光标），偏移累积后 focus_return 叠加 overshoot，卡片图被推至 y=-268 视口外、点按落空。根治：`ensureCaretVisible` 加固定面光标守卫——光标祖先链含 position:fixed 时不推滚、留 `reason=fixed-caret` 决策行；夹具探针新增 fixed-caret 场景（22 checks 全绿），probe_card_menu 复绿 ALL PASS。

## 部署必跑档红项定性（2026-12-17）

verify_live 部署必跑档 6 红逐项对账（对修复前归档 98abbeaafb 同探针复跑）：smoke-rustweb-blocks M9、probe_char_kill_restore、probe_md_mix_chain A4 在修复前归档同红（合流树 §120 预览落点变更后探针期望未同步，非本线）；probe_state_resilience、probe_load_stock 复跑转绿（负载假红）；probe_card_menu ③ 为本线回归、已根治复绿。

## dist 复测（修复后重建，wasm 3,640,101 B）

- `probe_keyboard_caret_visibility.mjs ../rust/apps/web/dist`：PASS 4/4（dist-tap over=-154、dist-kb-shrink over=-12、dist-typing over=-12、dist-geom-grow over=-12，scrollY 511→745）。
- dist 真斜杠链路（`probe_slash_insert_dist.mjs`，假覆盖式键盘 vvBottom=500）：斜杠插入图片占位卡（h=74）后 insert+300/1000/2000ms 光标恒可见（over=-13、scrollY 511→594），Diag 含 `caret visible scroll why=focus delta=83 … gapAfter=13` 与新增 `caret visible verified why=focus caretBottom=487 vvBottom=500 gap=13`。

## 部署复测（2026-12-17 15:5x）

- 生产戳 `3a53a37a65`，归档 `~/workspace/moment-releases/3a53a37a65`（无 key 净版）；天气双 key 按 R31 注入 staging 副本部署（deployment `1ecb0f87`，staging 已 shred 销毁）。
- `verify_live --stamp 3a53a37a65 --probe-base live --probes probe_keyboard_caret_visibility.mjs`：index 剥 config 逐字节全等、双 key 核值 matches、files ok=25 bad=0、生产域探针 PASS，末行 `LIVE == ARCHIVE 3a53a37a65`。
- 顺带修探针成功行补 `ALL PASS` 对齐 verify_live 判据（`e5c69281`；原成功行缺该词致生产域复测误判红，探针检查本身全过）。
- iOS 景 `kb-slash-insert` CI：dispatch run 50004118157 结论 success 但景账为假绿——`tapped ok=0 editing=kbs-fill-0`，首点落空白聚焦首段、量测错段（截图实证光标在 fill-0 行首）；已补二点重发坐标+插入落定断言（`f787a22d`），新 dispatch run 50008741814 待出（见双端结论）。
- 部署覆盖事故：本线部署后合流线于 16:04 部署戳 `98abbeaafb`（merge138@1c0ae5a5 构建，不含本线修复）覆盖生产；本线分支已 rebase 至 merge138@1c0ae5a5 重建（戳仍 `3a53a37a65`）并重新部署（deployment `0bb599cd`），verify_live 复核 `LIVE == ARCHIVE 3a53a37a65`。其后 imgcard 线部署戳 `1506109dd3`（含本线修复、未含固定面守卫）；守卫修复以 imgcard@82a496d4+cherry-pick `8192ae2b` 构建部署（戳 `63a09121b0`，deployment `d849e132`，源码分支 `deploy/63a09121b0`），verify_live 复核 `LIVE == ARCHIVE 63a09121b0`（caret+card_menu 两探针 PASS）。合流线将本分支（`91c27aea`）并入 merge138 后，后续构建即含全部修复、不再互覆。
