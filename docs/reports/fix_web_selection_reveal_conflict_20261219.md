# Web 上推与拖动选区冲突根治（线 AP，2026-12-19）

> 状态：证据层线报告 · 适用端 Web · 最近核对 2026-12-19
> 结论状态：现行

## 一、真机证据（用户 2026-12-19 19:37 实报）

Web 上推与选择文本区触发的拖动选择机制冲突。日志
`2026-12-19_19_37.log` 关键行：

- 19:36:09 `caret visible scroll why=selection delta=-1687
  caretBottom=-1136 vvBottom=394 gapAfter=-157 kb=341`，
  紧接 geom-settle delta=-1612——选区变化期间 reveal 以大
  位移滚动，光标落键盘下（gapAfter 为负）。
- 19:35:30、19:35:55 `drag veto: caret in text unit
  (touch)`：触摸按压文本块、光标在本块内，块拖动让位于
  原生选区（选词接管）——拖选路径在场。
- 19:35:44 `skip why=selection reason=fixed-caret`：固定面
  光标守卫正常工作，与本冲突无关（对账排除）。
- kb 在拖选期振荡 276→102→341（19:36:07–09）：键盘/工具
  栏 vv 变化在拖选期连发 vv-resize 触发。

## 二、定因（通读 core.js reveal 链 + drag.js/selection.js）

三项机制缺陷（proven：代码 + 日志双证）：

1. **拖选期无 reveal 抑制**：`ensureCaretVisible` 不查指针
   按下状态。拖选起点触摸落折叠光标，selectionchange 焦点
   位移认光标意图，reveal 在手指下滚动；原生选区拖动自带
   边缘自动滚动，程序滚动使内容在指针下移位、选区终点漂
   移。拖选期 vv 振荡（kb 276→102→341）连发 vv-resize，
   每次都可再滚。
2. **非折叠选区变化清手动账**：`caretIntentOf('selection')`
   只认焦点位移、不分折叠与否。拖选扩展的焦点位移被认光
   标意图，`requestCaretVisible` 清 `geomManualScrollers`
   手动滚动账，后续非意图触发失去 skip-manual 保护。
3. **caretFocusRect 元素矩形回落过冲**：折叠探针无矩形时
   （元素边界/空文本节点焦点，跨块拖选与 ZWSP 锚面常见）
   回落父元素矩形（整块高数百 px），delta 按元素顶计算：
   日志 delta=-1687 反推矩形高约 543px（元素矩形），滚动
   后 gapAfter=-157 光标落键盘下。元素矩形不是光标行几何。

19:36:07 vv-resize delta=-326 同族：键盘收起 vv.offsetTop
跃变使光标相对带顶越界，拖选期无抑制即滚。

## 三、根治（仲裁单点整替，不打补丁）

`rust/apps/web/src/editor/js/core.js`：

- **拖选状态入仲裁**：指针/触摸在编辑区内按下记
  `selPtrDown`（复用既有 pointer/touch 监听单点），
  `selectionDragActive()` 为真时 reveal 全抑制，留
  `skip-selecting` L1 决策行（reason=selection-drag）。
  静止长按成选前同样抑制（按下即落折叠光标，等待期滚动
  会带偏成选锚点）。
- **选区意图收窄**：`caretIntentOf('selection')` 只认折叠
  光标位移且非拖选期；非折叠选区变化是选区操纵、不清手
  动账（线 AG 仲裁口径不回归）。
- **松手落点复检**：pointerup/touchend 选区在编辑区内时
  置 `selReleasePending`，一次性认光标意图 + 允许非折叠
  焦点端补推（allowRange），落点复检链同认焦点端
  （verified gap≥12）。决策行带 rel=1 区分。
- **caretFocusRect 去元素回落**：无矩形时只认同文本节点
  相邻字符行矩形；量不到行矩形返回 null 不滚（下一次
  selectionchange/落焦重量），块几何不冒充光标行。
- §114 静态锁两处函数签名原文改判行为锁（函数在位 + 拖
  选仲裁针 selectionDragActive/skip-selecting/
  selReleasePending），判据源于仲裁单点设计意图。

## 四、量测（探针 probe_selection_reveal_drag，L1 入册）

负对照（修复前同探针）：B 红——拖选起点 reveal
`why=selection delta=130` 在手指下滚动；C 红——松手焦点
端 gap=-58 带外、选区终点漂移（focusBid sd-p27 vs 修复
后 sd-p23，同指针路径选文不同）；D 红——空文本节点光标
delta=-228 gapAfter=-28 过冲。

修复后 ALL PASS：

- A 键盘升起上推 gap=12（不回归）
- B 拖选期 reveal 程序滚动 0、焦点端贴指针（top 290 vs
  指针 300）
- C 松手复检补推 scrollY 707→771、焦点端 gap=12，选区
  锚丙段、选文含甲乙段
- D 空文本节点光标零过冲滚动（dScrolls 空）
- E 拖选后打字跟随 gap≥12

回归：probe_kb_dismiss_scroll_jitter ALL PASS、
probe_keyboard_caret_visibility 22 项 ALL PASS、
verify_rustweb ALL PASS（264 项）。probe_caret_landing
dist 模式本机环境超时，主仓基线同超时（环境问题、非本
线引入），其夹具面由 caret_landing 静态锁 §121 与
keyboard_caret_visibility 覆盖。

部署必跑档首跑 probe_drag_sort 红（拖 A 落位帧差
post 位移 7.1px、落盘序错位）：块拖放松手误触发选区
复检滚动。复检门收窄为「松手时选区非折叠」——块拖动
拾起清选区、落点折叠不复检；拖选回折叠由折叠光标意
图路径覆盖。收窄后 probe_drag_sort ALL PASS、选区拖
动探针 ALL PASS。

## 五、部署与端到端

部署戳 `e329025889`：verify_live 终局 LIVE == ARCHIVE
（字节全等 + L1 deploy 档 39 支全绿；known-red 基线
probe_idb_split 本轮转绿删行）。中途三轮红均为本机
/tmp 512M 填满与并行抢 CPU 的环境假红（串行单跑
drag_sort/sqlite_default/state_resilience 全绿、基线
归档对照同绿实证），TMPDIR 落 workspace 后整档一次
全绿。生产域其后被后续线部署推进（现行戳见
CONTEXT），现行生产 wasm 含 skip-selecting 标记，
AP 修复在生产。

生产域端到端（云端浏览器真路径五场景：落焦上推、长
按拖选跨行、拖动手柄扩展、收键盘上滚、点卡下方上
推，逐项截图 + Diag 判据）由浏览器任务执行，证据入
本报告回填后记收口。真机独有面（用户项）：长按拖选
跨行文本，拖动期页面不跳、松手选区准确；拖动手柄
扩展手感。云端合成触摸与真触摸手柄的差异：合成触
摸走 pointer/touch 事件合成，真机手柄由系统选区 UI
驱动，两者拖选期 reveal 抑制判据同（Diag 无
why=selection scroll），手感面归真机。
