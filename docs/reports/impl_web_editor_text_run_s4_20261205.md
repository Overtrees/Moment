# Web 编辑器文本游程化 S4 段报告：虚拟选区引擎整段退役（2026-12-05）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

分支 `refactor/web-editor-text-run-20261205`，基点 S3 尖 `5d4f50d7`。本段：桥内虚拟选区引擎（下称旧引擎）整段退役——残面逐个改由原生 Selection 驱动或明确归宿后，引擎本体（端点表 + CSS Custom Highlight 涂装 + 指针接管 + Shift 步进 + Ctrl+A 接管 + `'\n\n'` 复制拼接）整段删除，editor.js 全文（代码与注释）标识零命中为硬门。replaceRange / K5 契约与模型侧零改动。

## 一、通读账（落码前实读）

- `editor/js/editor.js`（3383 行）：旧引擎全节（端点表 `xsel`、涂装 `paintXsel`/Highlight 注册与样式注入、`setXsel/clearXsel/collapseXsel`、排序 `xselOrder`、文本 `xselText`、发送 `sendReplace`、复制 `copyXsel`、全选 `selectAllXsel`、步进 `stepChar`、扩展 `xselExtend`、指针接管三监听 + `dragSel`/`pointInBlock`/`dragPoint`、组字 `collapseXsel` 臂、selectionchange 失效监听、keydown 选区支、paste 选区臂、canvasFocusRoute 的在场守卫、清理口的全局探针面注销）与全部共享件的消费面逐个核对：`orderPair/guardSpan/nativeEnds/placeNativeAt/blockText/spanParts` 为 S3 守卫共用件（保留）、`rangeOf` 仅涂装消费（随删）、`rangePoint` 由 `placeNativeAt` 消费（保留）、`caretLineRect` 由 crossBlockArrow 消费（保留）、`unitOf/allUnits` 另有光标段跟踪与拖拽系统消费（保留）。
- S3 报告三账中间态：残面清单 = 拖拽生成 / Shift 步进 / Ctrl+A 三面 + 选区呈现（CSS Highlight 画钳后跨度）+ 未拦截键差异（方向收拢原生化已登记、Esc 不清选区已登记）。
- keydown 链全序：守卫先行判定 → 旧选区支 → 撤销/格式支 → 方向支（crossBlockArrow 对 `shiftKey` 与非折叠选区恒 `return false`——代码层实证：摘除步进接线后 Shift+方向与带选区方向键均直达原生、无双路打架）；musicInput / 源码块专支在其后、与选区面无涉。
- 四探针的旧口径面：probe_bridge_input B-8（真实鼠标拖选 + 合成 paste）、probe_canvas_focus 拖拽段（CSS 高亮读面）、probe_drag_pickup ⑥a（高亮长度量测）、probe_run_host §4（`window.__mnXSel` 读面断言）。
- Rust 侧同名物：`fix_web_xsel_edge` 为 K5 契约的历史修复名（model.rs 核心层锁测试doc / ops.rs 注释 / TESTING.md §77 共 3 处）——属沿革标识而非引擎本体，保留并在本报告列账；iOS 原生面（apps/ios）的同名机制是独立线的自有实现，不在本段范围（本段硬门面 = Web 桥 + Web 验证/探针面）。

## 二、残面清单与新归宿对照表

| # | 残面（退役前形态） | 新归宿 | 等价/差异判读 |
|---|---|---|---|
| 1 | 鼠标拖拽跨段选区：pointerdown/move/up 接管 + `dragSel` + `setXsel` 增量置位 | 浏览器原生拖选（宿主内跨段），三监听整摘 | 宿主内等价；跨宿主拖选由浏览器钳在宿主界（W 口径，与原生线选区不跨游程界同构） |
| 2 | Shift+点按扩展：pointerdown shiftKey 臂 | 浏览器原生 | 宿主内等价 |
| 3 | 双击/三击：pointerdown detail≥2 清选臂 | 浏览器原生选词/选段（旧臂本就放行原生、仅清桥内态） | 等价 |
| 4 | Shift+方向扩展：`xselExtend`（字符步进 + 纵向几何点取） | 浏览器原生扩展（宿主内、原生粒度与目标列） | 宿主内等价；宿主界外步进消失（W 口径） |
| 5 | Ctrl+A 全选：`selectAllXsel`（全文端点 + fromStart/toEnd=true） | 浏览器原生全选（焦点宿主内 = 本游程，W 口径） | 作用域按 W 登记收窄；全选后编辑经 nativeSpan 落 replaceRange、端点外侧存活走 outside_survives 与全指定端点同果（S3 一账已证） |
| 6 | keydown 选区编辑支 `if (xsel) {…}`（复制/剪切/删除/回车/覆打/修饰键清选/方向收拢/Esc 收拢） | 编辑面 S3 原生守卫已全覆盖（keydown/beforeinput/paste/cut/copy 五臂）；收拢与 Esc 归原生 | 编辑面等价；Esc 不清跨段选区、方向收拢原生化——S3 对照账已登记的差异、本段随退役定案 |
| 7 | paste 选区臂（纯文本 sendReplace / 无文本清选） | S3 paste 原生臂同位承接（纯文本 replaceRange / 无文本收拢起点） | 等价 |
| 8 | 组字前收拢 `collapseXsel` | S3 nativeSpan compose-collapse（同焦端同侧） | 等价 |
| 9 | selectionchange 选区失效监听（外部落点作废桥内选区） | 整监听删除——选区本体归浏览器、无桥内状态可失效 | 构造上消失 |
| 10 | 选区呈现：CSS Highlight 涂装（含端点间原子块整块着色） + `::highlight` 注入样式 | 浏览器原生选区呈现 | 原子块整块着色随退役消失：原生选区不跨宿主、原子块不在文本游程内，呈现面自然无此形态（差异登记，非缺陷） |
| 11 | 复制文本 `copyXsel`：段间 `'\n\n'` | `copySpan/spanText`：段间单 `'\n'`（D-1） | 本段完成全仓复制分隔统一（S3 已先行对齐原生路、本段删旧路后单点化） |
| 12 | 探针面 `window.__mnXSel` + 清理口注销 + `CSS.highlights.delete` | 整面删除 | 探针改读原生 Selection（见四账） |
| 13 | Diag 记行 | 旧引擎无专属记行（守卫记行自 S3 起即 `sel native-span` 族）——grep 实证无连带清理项 | — |

## 三、落码账

- **editor.js**（3383 → 3081 行，净 −302）：删引擎本体与全部接线（对照表 #1–#12 对应件：Highlight 注册/样式注入/端点表、`paintXsel`、`rangeOf`、`setXsel/clearXsel/collapseXsel`、`xselText`、`sendReplace`、`copyXsel`、`selectAllXsel`、`stepChar`、`pointRect`、`pointFromXY`、`xselExtend`、`pointInBlock`、`dragPoint`、指针三监听、selectionchange 失效监听、keydown 选区整支、paste 选区臂、canvasFocusRoute 在场守卫行、清理口两行）；存续件注释改写为原生单轨口径（节首总注、orderPair/nativeSpan/spanText/sendReplaceOrd 注、守卫节注、组字注、跟踪器注、画布路由守卫注、paste 臂注）。删除后悬空引用普查：全部已删标识 grep 零命中。
- **ops.rs**：一处功能描述注释中性化（跨段选区替换按行拆块的口径注），行为零改。
- **探针四支**：见四账。**TESTING.md**：probe_bridge_input 行口径词同步（§77 的历史修复名保留、见一账）。

## 四、探针账（三红逐件结论 + 口径连带）

- **B-8（两断言）——随退役消解（机制面更换，S5 实跑终判）**：夹具三段同属一个游程宿主；S4 前真实鼠标拖选走桥内指针接管生成虚拟选区、S4 后走浏览器原生拖选，粘贴由 S3 paste 原生臂承接（nativeSpan → replaceRange、模型侧按行落块口径不变）。S1/S2 两轮红的归因面（旧机制）已整段退役；探针改判：`xselPaste` → `spanPaste`、断言名改「跨段粘贴」、节头注血统。
- **B-12——改判：与本段退役无涉**。代码层实证：其键路（setCaret + 纯方向键）只经 crossBlockArrow 支与宿主原生纵向移动，全程无选区、无 Shift，旧引擎在其路径上恒不在场，退役不可能改变其结果。红的归宿 = 宿主化后跨段纵向移动口径面（crossBlockArrow 逐段几何与宿主原生纵向移动的分工），属独立对账面，建议主线于 S5 后立项（方向：宿主内纵向移动放行原生、crossBlockArrow 收缩至宿主边界），本段不冒充消解。
- **D-1——改判：与本段退役无涉**。代码层实证：其路径为键入 → input 管线斜杠触发抑制判定，无选区参与、旧引擎不在场。红的归宿 = 斜杠触发面独立项，候主线立项，本段不冒充消解。
- **probe_canvas_focus 拖拽段改判**：量测口径由 CSS 高亮（hl.size）换原生选区（锚点段 + 未收拢 + 文本长），守卫依据同步改述（手势起点在块内 + 原生选区未收拢）。风险登记：夹具拖拽跨多单元时原生拖选钳在首宿主界，断言以锚点段与非空选区为判据已按此收窄；S5 若红先按此口径复核。
- **probe_drag_pickup ⑥a 改判**：选区长度量测删 Highlight 分支、直读原生 Selection（原回退路升为唯一口径）。
- **probe_run_host §4 改判**：删 `__mnXSel` 读面字段，原「不转换」断言与端点断言合并为单条原生口径断言（选区本体归浏览器原生，S4）；文件头病史注同步去标识化并补 S4 改判血统行。

## 五、断言账（verify_rustweb.sh）

- **§82 新节**：硬门 = editor.js 全文不分大小写零命中退役标识；引擎件逐项负对照（置位/清选/收拢/复制/全选/步进/涂装/旧发送/探针面/高亮注册与样式/拖拽态/双换行拼接共 15 项）；原生归宿正锚三点（守卫先行字面、paste 原生臂、组字收拢记行）；探针连带（四探针全文零命中 + B-8 新口径在位）。
- **§81 改判**（R51 注血统）：守卫先行判定锚随接线改字面（`if (nativeEditSpan(e)) return;`）；探针 §4 断言锚同步新文案；通过文案「两驱动共用」改「原生单轨」。
- **§79 连带**：删与 §81 重复的转换接线负对照（单点化至 §81），陷阱锚注释同步。
- 本地自查：editor.js 与四探针 `node --check` 全过；verify `bash -n` 过；§79/§81/§82 三段 python 本地单跑全绿。全量 verify 与构建归 S5 合流批（本机内存面不硬跑）。

## 六、数据四维

- **实时性**：选区状态恒为浏览器当前真值，无桥内副本、无同步拍；编辑动作守卫在事件点直读原生端点（S3 形态不变）。
- **准确性**：端点映射/排序/发送/文本拼接口径单点不变（nativeEnds/orderPair/sendReplaceOrd/spanText）；复制分隔全仓单点单 `'\n'`（D-1），无第二拼接路残留。
- **完整性**：退役面逐项有归宿（对照表 13 项）；replaceRange 模型语义与 K5 契约零改；已删标识 grep 零残留（editor.js 全文不分大小写 + 探针四支 + TESTING 正文；verify 内仅存 §81/§82 负对照字面与 §17/§77 历史修复名两类列账保留）。
- **可靠性**：原生选区无桥内陈旧态可言（失效监听的删除使「陈旧跨度误替换」构造上消失）；守卫放行/拦截口径与 S3 逐字同面；断言随行（§82 硬门 + §81/§79 改判）。

## 七、验证账与未竟面

- 本段静态面已验（见五账）；**运行面验证归 S5 合流批**：tree 构建 + verify 全量 + probe_run_host + probe_bridge_input（B-8 终判、B-12/D-1 改判复核）+ probe_canvas_focus（拖拽段新口径）+ probe_drag_pickup（⑥a 新口径）+ probe_drag_sort（指针接管摘除后拾起/排序面回归）。
- 已知风险登记：① 原生拖选在无头 Chromium 的宿主界钳制行为以 S5 探针实跑为准（probe_canvas_focus 断言已按钳制口径收窄）；② 触摸手柄选区、真机 WebKit 的原生扩展/全选口径无头覆盖不到，候部署后真机抽验（与 S3 登记同面）；③ B-12/D-1 两改判项的后续立项归主线。
- 收口停等主线放行 S5（合流部署：批七基点对账——生产分支已含 SCROLLTRACE 与接缝根治部署尖，合流时逐项对账）。
