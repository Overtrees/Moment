# Web 编辑器文本游程化 S5 段报告：运行面收口（2026-12-06）

> 状态：证据层历史记录 · 最近核对 2026-12-06
> 结论状态：历史证据

本段是 S1–S4 已合入 `main`（S4：虚拟选区引擎退役）之后的运行面收口，不是从零重写游程宿主。不扩范围、不改产品 JS/Rust/iOS，不改断言期望、判据或门禁。口径以 `docs/reports/impl_web_editor_text_run_s4_20261205.md` §七登记的运行面为准。

证据取自本机 2026-12-06 5:29–6:04（America/Argentina/La_Rioja）`--live` 第一轮基线 `/workspace/moment-build/run_all_live_firstpass/`（以 `run_all_live.firstpass.log` 为准，分探针输出见同目录 `probe_*.out`）。本段不重跑全套、不覆盖该目录。

## 一、收口范围

S4 §七把运行面验证归本段：tree 构建 + verify 全量 + `probe_run_host` + `probe_bridge_input`（B-8 终判、B-12/D-1 改判复核）+ `probe_canvas_focus`（拖拽段新口径）+ `probe_drag_pickup`（⑥a 新口径）+ `probe_drag_sort`（指针接管摘除后拾起/排序面回归）。

本段只对上述项按已有实跑结果记账。tree 构建与 verify 全量按本轮纪律未另跑（不跑全仓 `cargo test` / `verify_rustweb.sh`），不记为已验。

## 二、探针运行面（firstpass 实跑）

| 探针 | firstpass 结果 | 记账 |
| --- | --- | --- |
| `probe_canvas_focus` | 检查项均 ✓，打 `ALL PASS`，总脚本 PASS | 拖拽段新口径已绿。实跑行「跨段拖拽选区不被画布路由拽塌」为 `anchor=cb1`、`collapsed=false`、`len=14`，与 S4 改判（锚点段 + 未收拢 + 文本长，不再读 CSS Highlight）一致。 |
| `probe_drag_pickup` | 检查项均 ✓，打 `DRAG PICKUP ALL PASS`，总脚本 PASS | ⑥a 新口径已绿。实跑行「文本块快拖产生选区 selLen=4」直读原生 Selection 长度；拾起/取消/跟指/自动滚动等其余项亦过。 |
| `probe_drag_sort` | 检查项均 ✓，打 `DRAG SORT ALL PASS`，总脚本 PASS | 指针接管摘除后的拾起/排序面回归已绿（含落盘序、DOM 全序、撤销/重做、双栏 layout 锚、无头合成触摸长按拖）。 |
| `probe_run_host` | 产品检查项均 ✓，结尾打 `PROBE PASS`，总脚本因只认 `ALL PASS` 记 FAIL | 量法假红，不是产品红。宿主构建、跨段原生选区、replaceRange / 删除 / 粘贴、钳制不过源码块、组字延后同步等检查本轮已过。入口契约已在 `15ddcfe7` 将成功句改为 `ALL PASS`。本段不重跑，不以未再跑主张「总脚本已再验全绿」。 |
| `probe_bridge_input` | `RESULT: 2 FAIL`，总脚本 FAIL | 见第三节。B-8 两断言已过；仍红的是 B-12 一条与 D-1 一条。不把整支探针写成已绿。 |

## 三、S4 点名项终判与复核

- **B-8（两断言）——S5 实跑终判成立**。firstpass：`B-8 跨段粘贴 x\ny\n\nz 按行落块（与原版量测一致）` 为 `["aax","y","","zcc"]`；`B-8 跨段粘贴单行整段替换为一块` 为 `["aaXXcc"]`；两前置「原生跨段选区成形」亦 ✓。与 S4 机制面更换口径一致（原生拖选 + S3 paste 原生臂 `spanPaste`，模型侧按行落块）。此终判只覆盖 B-8，不外溢到同探针其它项。
- **B-12——仍红，维持登记，不冒充消解**。本轮 ✗：`B-12 长-短-长连按 Up 落首块末行（目标列不变量）`（轨迹落入首块 `off=0`，期望 `expectedOff=95`）。同组另两支本轮 ✓：`短块首行 Up 跨入长块末行`、`长块末行 Down 跨入短块`。S4 已说明该键路只经 `crossBlockArrow` 与宿主原生纵向移动，全程无选区、与虚拟选区退役无涉。后续立项仍归主线（S4 方向：宿主内纵向移动放行原生、`crossBlockArrow` 收缩至宿主边界），本段不改产品。
- **D-1——其中一条仍红，维持登记，不冒充消解**。本轮 ✗：`D-1 查询超 30 字后面板关闭`。同组另两支本轮 ✓：`手打 URL 全程不弹斜杠面板`、`对照：正常斜杠查询仍弹面板`。S4 已说明其路径为键入 → input 管线斜杠触发抑制判定，无选区参与、与本次退役无涉。候主线立项，本段不改产品。
- **`probe_canvas_focus` 拖拽段 / `probe_drag_pickup` ⑥a**：本轮按 S4 新口径实跑已绿，S4 风险①（无头 Chromium 宿主界钳制，断言已按锚点段与非空选区收窄）本轮未再红，不另改口径。

## 四、数据四维

本段无产品读写、缓存、派生呈现或调度改动，四维沿用 S4 §六，只记录运行面观察：

- **实时性**：绿探针未见桥内选区副本或同步拍回潮；`probe_run_host` 跨段选区保持原生、焦点与守卫记行在位。
- **准确性**：`probe_run_host` 的 replaceRange / 删除 / 粘贴 / 钳制与 Diag 端点记行本轮按断言落下；B-8 按行落块与单行整段替换与原版量测一致。
- **完整性**：B-8 终判只消解 S4 点名的粘贴两断言；B-12 / D-1 不在退役面，本段不把它们从登记中抹去。tree / verify 全量未跑，完整性不靠本段补证。
- **可靠性**：无头套件内拖拽段与拾起/排序面本轮稳定通过。触摸手柄选区与真机 WebKit 原生扩展/全选无头覆盖不到（见第五节），本轮 `probe_drag_sort` / `probe_drag_pickup` / `probe_canvas_focus` 中的合成指针项不能代替真机抽验。

## 五、未竟面（本段不是全绿已结）

- **仍挂（运行面已有实跑红）**：`probe_bridge_input` 的 B-12（目标列不变量）与 D-1（查询超 30 字后面板关闭）。二者维持登记，不冒充消解。
- **仍不赞（S4 已登记、本轮无新证据）**：触摸手柄选区、真机 WebKit 的原生扩展/全选口径。候部署后真机抽验，与 S3/S4 登记同面。
- **本轮按纪律未验**：tree 构建、`verify_rustweb.sh` 全量。不记为已收口。
- **不部署、不推送**。生产戳与合流对账仍待主线放行；专项计划 `docs/reports/plan_web_editor_text_run_20261205.md` 仍为另线大改，不在本段范围。

因此 Web 文本游程化运行面：**部分已有证据（canvas_focus / drag_pickup / drag_sort 已绿，run_host 产品检查已过且成功句已补契约，B-8 终判成立），但因 B-12 / D-1 仍红、真机 WebKit 抽验未做、tree 与 verify 全量未跑，S5 不能写成全绿已结。**
