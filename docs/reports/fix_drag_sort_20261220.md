# 线 AV：probe_drag_sort 既有红定因根治（2026-12-20）

> 状态：证据层线报告 · 适用端 Web · 最近核对 2026-12-20
> 结论状态：现行
证据层：本地探针串行复现（归档 ac7567c632 起服）+ 全程几何/滚动量测 + 代码层通读定因 + 修复后探针复证与负对照。生产域复证随 verify_live 执行。

## 结论

探针时序假红，非产品缺陷。拖拽落点槽位由指针的**内容坐标**决定（拾起缓存 rect + 累计滚动量平移）；探针拖 A 终点 Y=792.2（视口高 800）落在 64px 边缘自动滚动带内，松手前固定等待期间页面自动滚动 228px，内容坐标下行使槽位前移一槽（落 tc05 后而非 tc04 后）。FLIP 空档视觉与落盘序全程一致，产品行为自洽。修复为探针驱动改内容坐标伺服，断言不变（落盘序 == 瞄准槽位），负对照仍咬真槽位错。

## 复现与判别证据

- 串行单跑（归档 ac7567c632 本地起服、TMPDIR 落 workspace）：`拖A 后落盘序` 红（tc02 落 tc05 后，期望 tc04 后），`撤销后顺序回到拖A后` 连带红（撤销回到实际拖 A 态，与期望 expA 不符），其余 22 项绿。与 AU 登记签名逐字一致。
- 全程量测（scrollY 与 tc02–tc06 rect 采样）：rect 读取时 tc04 bottom=795.2、targetY=792.2、innerH=800；自动滚动带阈值 innerHeight−64=736，终点在带内。步进后 scrollY 0→72→156→228→240（12px/帧）；final+200ms 时 tc03/tc04/tc05 均 FLIP 位移 −173.1px，即空档在 tc05 后；Diag `move block tc02 x1 1 -> 4`（insert_at=4，即 to=5，插 tc06 前 = tc05 后）。
- 代码通读对账：`computeTarget`（drag.js:187）以 `metaRectNow`（拾起缓存 rect − winDy/colDy）做最近单元 + 中点判定，槽位认内容坐标；`autoScrollStep`（drag.js:238）指针在边缘带内每帧滚 12px 并累积 winDy。Rust `op_move_block`（ops.rs:228）`to` 为原文档序插入位、insert_at=to−n，下标语义正确，排除落盘侧差一。
- 判别：指针静止在视口底部带内时内容持续滚动、空档随之前移，是排序拖拽的标准边缘滚动行为；真用户看到的空档即落点。探针以拖前视口坐标瞄准并静止等待，瞄准坐标系与产品槽位坐标系不一致，属探针驱动缺陷。历史转绿/转红差异源于几何漂移（块高 165.1、tc04 bottom 恰入带内）。

## 修复（R51 口径）

判据源不变：拖拽后落盘序与瞄准槽位一致（行为不变量）。只改驱动坐标系：`mouseDrag` 在 rect 读取时刻记录滚动总和（window + body + 目标栏 scrollTop）得目标内容坐标，终段伺服每帧把指针钉回该内容坐标（10×40ms），滚动收敛后松手；伺服同时覆盖 rAF 落点消费窗（原 200ms 固定等待的用途）。

同类面排查：`probe_b_group.mjs` 的 mouseDragText、`probe_twocol_flow_span.mjs` 的 dragBlock 同为固定视口 Y 瞄准（后者带 250ms 静止等待），同型伺服一并落地；`probe_drag_pickup.mjs` 为拾起态断言、不认落盘槽位，无此面。

## 验证账

- 修复后归档 ac7567c632：probe_drag_sort **ALL PASS**（24 项）；probe_b_group ALL PASS；probe_twocol_flow_span FLOWSPAN ALL PASS。
- 负对照：伺服瞄准 tc05 后、断言仍期望 tc04 后 → `拖A 后落盘序` 红（实际落 tc05 后），证明断言仍锁槽位行为、伺服未把断言做空。
- `tests/l1_known_red.txt` 撤 probe_drag_sort 登记行。
- 产品代码零改动，生产戳 ac7567c632 不变；verify_live 复证见合入账。

## quote_enter_cursor 定性（一并）

与拖拽不同因，属探针契约漂移：斜杠引用已改内联原子插入（Diag `slash head atom insert quote … form=atom`，DOM 为 `.mn-atom-quote`，编辑经 inline atom edit 通道），探针在点击引用后等 `[data-btype="mdsrc"]` 永不出现而超时。量测实证：引用原子插入、打字入原子草稿、回车提交原子文本均正常；探针锁的旧契约（mdsrc 块编辑回车后光标落下一段段首）须按原子机制的设计意图重判（R51），不在本线同治范围。该探针为 nightly 档，不阻塞部署；建议另开探针漂移线按原子提交光标契约改判。
