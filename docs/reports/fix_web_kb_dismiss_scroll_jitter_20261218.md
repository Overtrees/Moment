# Web 收键盘后上滚抖动根治（线 AG）

> 状态：证据层线报告（2026-12-18，真机终判待用户一趟确认）
> 结论状态：现行

## 症状

用户真机（iPhone Safari，生产域）：点击卡片下方上推成立；收键盘后往上滚动出现滚动抖动。证据日志 `2026-12-18_21_27.log`：

- `21:25:47 blur -> force unscrolled (S8)` 后 `caret visible scroll why=vv-resize delta=1360`，页面被拽回光标处；
- `21:26:26–31` vv-resize/geom-settle 连发 delta 306/235/138/1/104/102/73/61/47/61/8/115/13 才 verified；
- `21:26:50` vv-resize delta=1075 verified 后再连发 422/359/308/228/208/35；
- `21:26:57` TRANS leaving 期 vv-resize delta=1406 两连发。

## 定因（判别矩阵，代码+日志双证）

通读 `core.js` reveal 链（requestCaretVisible/ensureCaretVisible/geom-settle/vv-resize/手动守卫/落定复检）后四项机制缺陷：

1. **vv-resize/win-resize 无守卫且清手动账**：`requestCaretVisible` 对一切非 geom-settle 触发清 `geomManualScrollers`，`ensureCaretVisible` 的手动守卫只查 geom-settle。Safari 手动滚动时工具栏伸缩连发 vv-resize（日志 vvBottom 695↔735↔804 振荡），每次都清账并无条件把页面拽回光标——delta 递减链即抢滚轨迹。
2. **收键盘与 S8 回顶互搏**：失焦真离开时 S8 `scrollTo(0,0)`+forceTop 六次重试；键盘下落 vv 回涨触发 vv-resize reveal，选区仍在 root、光标矩在文档深处，reveal 以 delta≈1360 把页面拽回，与 forceTop 重试互搏。
3. **复检预算被 vv 风暴重置**：`scheduleRevealRecheck(why, why!=='geom-settle')` 使每次 vv-resize 都重置 3 轮预算，链条被风暴续命。
4. **转场期未抑制**：TRANS leaving 期 reveal 照常滚动（delta=1406×2）。

scroll anchoring 嫌疑排除：无 overflow-anchor 相关 CSS，gapAfter=12 后下一量测越界由 vvBottom 收缩（工具栏）与内容定高解释。

## 修复（仲裁单点）

- **光标意图触发** `caretIntentOf(why)`：程序落焦、选区光标位移（点按/打字）、键盘升起跃迁（kb 升 >60，或同宽 vv 高骤降 >120 覆盖 resize 型键盘）、旋转（宽变）。只有意图触发清手动账、复活会话、重置复检预算。
- **手动优先**：非意图触发在手动账在位时一律 `skip-manual`（含 vv-resize/win-resize/selection/geom-settle 统一裁决）。
- **会话结束抑制**：S8 回顶执行置 `editSessionEnded`，reveal 全抑制（`skip-session`）；斜杠转运例外：geom-settle 在面板在位或失焦后 1200ms 内、选区仍在 root 时放行（保线 O 转运补推）；再落焦自愈复活。
- **转场抑制**：`.editor-stage.leaving` 在位时 `skip-transition`。
- 决策行沿 L1 单点限频（skip-session/skip-manual/skip-transition），不记流水。

落点：`core.js` 仲裁段（caretIntentOf/ensureCaretVisible 三门/requestCaretVisible 意图清账）、`md-session.js` S8 会话标记。

## 验证

- 新探针 `tests/probe_kb_dismiss_scroll_jitter.mjs`（WebKit 夹具+假 vv+真点按+滚动轨迹采样）：修复前 B/C/D 复红（B：S8 回顶 511→0 后 reveal delta=159 拽回；C：手动滚动期程序滚动；D：转场期 delta=511）；修复后全绿——A 键盘升起上推 gap≥12、B 收键盘零拽回、B2 窗外定高不抢、T 转运窗内定高仍补推、C 手动滚动零程序滚动且轨迹零回拽反转、D 转场零滚动、E 键盘升起仍上推、F 光标行像素单带干净（用户 21:31 更正叠影为附件栏半透明透出，顺带确认）。
- 回归：`probe_keyboard_caret_visibility` 22 项全绿 + MN_NEG_GEOM 负对照绿；`probe_caret_landing` ALL PASS；`probe_web_scroll_fling` reversals=0。
- 静态门：§114 改判仲裁锁（意图/会话/转场针+旧清账口径零残留+探针针），新探针入 l1_manifest（§85 集合恒等）。
- CI：main 6a8e2860 moment-rust-web success。
- 部署：本线戳 `156d9757e3`（归档无 key 干净版）；首部署注入位置误（插入而非替换占位符）被 verify_live 拦下，改替换 `<!-- MN-APP-CONFIG:INJECT -->` 后重部署，staging 已销毁。verify_live 首跑字节全等、L1 仅 smoke-rustweb-blocks 一支红——同归档单跑全绿，定性多线并行负载假红。其后线 AF 合入 main（4bbf4b51，含本修复）并部署生产戳 `1e81d3d476`，verify_live `--stamp 1e81d3d476` 字节全等 `LIVE == ARCHIVE`，归档 wasm 含仲裁标记（session-ended）；生产归档全应用序列（probe_keyboard_caret_visibility dist 模式：导入→点按→视口收缩上推→打字→定高补推）4 项全绿。

## 真机终判点

收键盘后上滚无抖动；点击卡片下方上推仍成立；组字打字时光标行无叠影（用户已确认光标正常）。下版包（iOS）不含本修复（Web 线），Web 生产域已生效。
