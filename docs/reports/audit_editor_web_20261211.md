# Web 编辑页全矩阵体检（分面 3，2026-12-11）

> 状态：证据层体检记录 · 适用端 Web · 基线 main `4a3e1b01` · 分支 `audit/editor-web`
> 结论状态：历史证据
> 方法：本机真浏览器（Chromium headless-shell + WebKit，playwright-core）跑本地 dist
> （`moment-web-8744da10ef`，未碰生产），视口 393×852 为主、表格另测 1440×900 spread。
> 复用既有探针 30 支 + 新探针 `tests/probe_editor_web_matrix.mjs`（缺口补齐，锁行为带负对照）。
> 卡块冻结：斜杠卡片 5 项只验菜单在位，未插入、未改卡块机制。
> 截图：`~/workspace/your_files/editor-audit-web/`（01–07 + table-{chromium,webkit}.png）。
> 结论先行：**核心编辑链达标**（普通段/斜杠 21 项全链/双态/AL-5/续项/原子/替身/组字/保存重开/滚动）；
> **真异常 4 类**（A1 表格宽屏失焦提交、A2 异类列表组 bullet 丢失+组拆、A3 行内公式面上浮、
> A4 相邻高亮粘连）；**探针过期/自坏 6 支**（与产品缺陷分开记，见 §5）。

## 一、逐项判读

### 1. 普通文本（未编辑态+编辑态）— 达标

新探针实测（393px）：段高恒 28px（16px 字/28px 行高），段距恒 8px（4 段间隙全 8.0）；
尾输入落字、回车拆分新段、空新段行首退格合并上段（合并后文本恒等）、空行高 28px 与正文同高、
空行点按落焦该段且打字落字。`probe_plain_enter_pickup`（8✓）、`probe_delete_undo`（20✓）、
`probe_char_selection_span`（13✓，跨段退格合并/剪切）全绿。
注：Chromium 对段首/段尾/空段折叠选区 `getBoundingClientRect` 返回 0 矩形，属量法限制非产品缺陷，
空行光标以选区 bid+段几何判读。

### 2. 组字真序列 — 达标

- MD 标题三档/引用：`probe_md_compose_hold`（Chromium，16✓）组字不自动退出、光标不跳行、
点字形下半进编辑。
- 普通段（新探针补）：CDP `Input.imeSetComposition` 真序列 z→zhong→上屏「中」，
拼音不残留、光标留本段、保存 reload 后字在。组字中回车吞键为 IME 固有口径，未硬判（未验项 §6）。

### 3. MD 块斜杠 26 项全链 — 21 项达标，卡片 5 项只验在位

`probe_slash_e2e`（Chromium，217✓，零 pageerror）：group0 全 21 项
（heading1/2/3、paragraph、quote、todo、divider、bold、italic、highlight、hashtag、codeBlock、
bulletList、numberList、callout、link、code、strikethrough、formula、mathBlock、table）
插入→单行输入→回车（续项类续项+空项提交、围栏类续行+空行提交、其余整块提交）→渲染样式→
点渲染进编辑→追加→再渲染→多行（适用项）全 PASS；编辑框缩至文本宽（待办整宽）、标签即时蓝、
选择态无菜单栏负对照在内。heading 多行 N/A、divider 无编辑态 N/A 为设计口径。
新探针菜单计数：26 项齐全，卡片 5 项（imgTextCard/imageTextRow/musicCard/image/gallery）在位（冻结未插入）。
`probe_slash_ui_styles` 109✓、`probe_slash_anchor` 43✓、`probe_md_todo_toggle` 9✓、
`probe_heading_caret` 20✓、`probe_quote_enter_cursor` 9✓、`probe_hybrid_render` 22✓ 全绿。
**例外：table 回车在宽屏+前置代码块时异常，见 A1**（移动视口双引擎全链正常）。

### 4. 光标落点/方向键/滚动锚 — 达标

新探针：Home 收本段、ArrowUp 跨上段、ArrowDown 跨回、End 收本段、段内 ArrowLeft 不跳段（负对照）；
`probe_canvas_focus` 66✓（空白落焦/防堆积/触摸滚动不落焦/宽屏双栏）、`probe_gap_below` 6✓
（块下空白落下一行行首、段内下半不外跳负对照）。长文 60 段：滚轮 600px→scrollTop 恰 +600，
反向 −600 回原位（负对照）；文末打字光标 y=785 在视口内。
`probe_scroll_perf` 自坏未跑成（§5），滚动帧率未验（§6）。

### 5. 焦点 AL-5/续项/失焦保存 — 达标（A1 除外）

`probe_md_blur_commit` 33✓（焦点转移即提交、单槽移交、斜杠保焦）、`probe_md_bistate` 28✓、
`probe_char_md_transitions` 27✓（续项/空项提交/Shift+Enter/骨架删尽回 Plain/打字 `---`）、
`probe_md_mix_chain` 29✓ 全绿。新探针混排逐块点进编辑→点尾段，heading/quote/code/callout/table/math
均回渲染；**异类列表组例外见 A2**。保存重开：新探针 reload 字在；原子两支含落盘 children 逐段+重开面在。

### 6. 同页混排段距/命中/拾起 — 达标（A2 除外）

混排渲染几何实测（top/h，px）：首段 159/28、H1 195/31.2、正文 230.2/28、引用 266.2/50、
（物化空段 320.2/28）、列表组 356.2/102.8、代码 463/67.6、（物化空段 534.6/28）、callout 570.6/53、
表格 627.6/86.3、公式块 ~719/57.8、尾段 781.3/28。引用/代码后各物化一空段承接落焦（设计口径，段距账含之）。
拾起：`probe_plain_enter_pickup` 短行拾起框左右间隙 12.0/12.0、上下 10.0/10.0、框随墨收宽；
`probe_drag_pickup` 38✓ 但 3 红（§5 探针过期：拾起框半径实测 13.96 vs 旧期望 4、Diag drag 行缺席）。

### 7. 同行混排 — 原子/替身达标，基线两处异常（A3/A4）

- 原子引用+callout：`probe_inline_atom_web` 13 项全真（段中插入同行、光标跨原子、点选、退格整删、
双击子编辑、保存落盘、重开、导出 MD/HTML、空段负对照仍块级）。
- 短代码原子：`probe_inline_code_atom_web` 14 项全真（子编辑字面、换行折叠、Shift+Enter 提交、重开、整删）。
- 替身三型：`probe_substitute` 8✓（段首 run-in/键值 chip/行内公式面，负对照普通粗体/代码不命中；
kv 面 h26.66、公式面 h29.53，内距 pt6/pb1/pl8/pr8、左右外距 2/2 对称）。
- 行内基线实测（同行，px）：strong/em/a top174.5 bottom191.5 h17；code top173.8 bottom193.2 h19.4；
highlight/tag h19；del h17——粗/斜底边差 0。**公式面 top159.0 bottom188.5 h29.5**，见 A3。
- 子弹窗：原子双击子编辑（上两支覆盖）；链接表单（slash_e2e link 项覆盖）。保存重开覆盖（§5）。

### 8. 两态几何跳变差（新探针量测，渲染→编辑）

| 块 | 渲染 h | 编辑 h | Δh | 下块顶移 |
|---|---:|---:|---:|---:|
| H1 | 31.2 | 31.2 | 0 | +12.7 |
| 引用 | 50.0 | 50.0 | 0 | +9.8 |
| 异类列表组 | 102.8 | 90.0 | −12.8 | −8.8（另见 A2） |
| 代码围栏 | 67.6 | 109.2 | +41.6 | +50.0 |
| callout | 53.0 | 46.4 | −6.6 | +2.5 |
| 表格 | 86.3 | 90.0 | +3.8 | +1.8 |
| 公式块 | 57.8 | 110.0 | +52.3 | +62.6 |

判读：混合呈现类（标题/引用）本体零跳变达标，但下块顶移 +12.7/+9.8——编辑态外边距与渲染态不一致，
属轻微跳变（严重度低，建议编辑态 margin 与渲染态同源对齐）。
围栏类（代码/公式）编辑态显骨架行，跳变固有、设计口径（DESIGN 混合呈现只对齐标题/引用），量测登记不判缺陷。
`probe_heading_gap` 24✓（H1/H2/H3 顶距 16.9/13.6/11.7 三态一致）、`probe_md_style_fusion` 58✓。

## 二、真异常（定因+修复建议+严重度）

### A1 表格数据行回车：宽屏 spread+前置代码块时失焦提前提交

`probe_table_enter_chip`（L1 nightly）确定性红：Chromium 1440px 下 /表格→表头回车→数据行打「甲」→
回车加行后源码态消失、已转渲染（原行第二格/新空行断言红，渲染含甲与列二、数据不丢）；
WebKit 同场景加行成功但空行回车不提交（渲染 null）。
定因（复现脚本逐回车转储+Diag）：移动视口 393px 双引擎全链正常；1440px 无代码块正常；
1440px+前置代码块时 Chromium 回车路由正确（`table-row li=2`、新行已加），随即
`focusout commit-leave → 延后复核焦点确已离开 → focus-transfer-leave 提交`，activeElement 落 BODY。
即加行触发的布局/重渲（spread 双栏+代码块在册）在 Chromium 把焦点元素摘除，AL-5 失焦提交被误触发；
WebKit 焦点同样丢失但未走提交路，后续回车落 BODY 无效。修复建议：表格加行后显式恢复焦点/选区
（与 mdEnterKey 其它臂同口径），或 focusout 延后复核时若焦点落 BODY 且刚发生 mdEnter 行进则先回焦本块再判；
双引擎以本探针（已锁行为）验收。数据面无丢失，故中 severity。

### A2 异类列表相邻：bullet 标记丢失、编辑提交后组拆

待办/无序/有序三段相邻时合并为一个 md-hit（`mx-m4,mx-m5,mx-m6`）渲染：待办圆框在，
但「列表甲」无 bullet 标记、「1. 有序甲」呈字面（截图 03/04）；点进编辑→焦点转移提交后
组拆为仅 `mx-m4` 一 hit，m5/m6 回普通段（文本不丢、视觉不变）。新探针此项保持红（1 红）锁行为。
同类列表（slash_e2e bullet/number/todo 各自）渲染正常，问题在异类相邻的分组/渲染派生。
修复建议：分组只合并同类列表段，异类相邻各自成 hit；或组渲染按行类型逐行出标记。

### A3 行内公式面基线抬升、撑高行盒

公式面 h29.5，top 比同行文字高 15.5px、bottom 高 3px，视觉中心约 −9px（截图 05 公式 chip 明显上浮）；
含公式段两行高 66.5px vs 纯文本 56px，行盒被撑高 10.5px。`probe_inline_geometry` 同测
math centerDelta −10.77（旧基线 −4.3，替身面化后更抬）。替身探针锁的是面内光学居中（pt6/pb1），
未锁面与正文基线关系。修复建议：公式面 vertical-align/负 margin 与正文基线对齐，
或行高预留口径与 iOS 同步裁定后双端同值；验收以 centerDelta 回到 ±2 内。

### A4 相邻同类高亮粘连

`==丙====丁==` 两高亮块间距 0px 肉眼不可分（`probe_inline_geometry` gaps=[0]，期望 ≥1.9）。
2026-12-07 行内等价方案 P3 adjacent_gap 0.12em 未落地。修复建议：相邻行内盒 margin-inline-start 0.12em
（行首行末不生效），双端同值。

## 三、探针过期/自坏（非产品缺陷，须改判或修探针）

| 探针 | 红 | 定性 |
|---|---|---|
| probe_inline_geometry（L3 ondemand） | 9 | 6 项任务39 样式融合有意改值未改判（highlight radius6/pad3、code radius8/pad5.63/boxH19.38；md_style_fusion 锁新值全绿）；余 3 项为 A3/A4 真异常 |
| probe_inline_paint（L3 nightly） | 1+超时 | 标签胶囊化（pad7+底色）任务39 有意改动、旧「无胶囊」断言过期；重进列表点击后 md-hit 超时——直达 `?open=` 负对照渲染正常，卡在列表往返导航步，未定因到产品 |
| probe_click_dead（L1，live=false） | 3 | 种子卡 6 vs 期望 5；Diag `EDIT page enter` 两 boot 均缺席（trace 分级后口径待核） |
| probe_drag_pickup | 3 | 拾起打磨后半径 13.96 vs 旧期望 4；Diag drag pickup/cancel 行缺席（trace 分级口径待核） |
| probe_scroll_perf | 崩 | 探针自坏：`crc32 is not defined`（harness 重构后漏导入），产品未测 |
| probe_tap_targets / probe_editor_bg_seam | 超时 | 分别卡 `.blk-p.ed-line` 点击与 tap 超时，未定因；与本面核心链无交叉证据 |

## 四、未验

- 真机 Safari/系统键盘/真实 IME（本机 Chromium+WebKit 引擎 + CDP 组字序列，非真机终判）。
- 组字中回车/选词上屏的 IME 吞键细节；滚动帧率（scroll_perf 自坏）；拾起跟手误差数值（drag_pickup 红项外 38✓ 已覆盖跟指/FLIP/cancel）。
- 卡片 5 项插入链（冻结只验在位）；宽屏双栏编辑全矩阵（仅表格 spread 与 canvas 双栏落焦覆盖）。
- 生产域（按派单只用本地 dist）。

## 五、探针账

既有 30 支：全绿 22 支（plain_enter_pickup、canvas_focus、md_blur_commit、gap_below、heading_gap、
delete_undo、slash_e2e、md_bistate、md_compose_hold、char_md_transitions、inline_atom_web、
inline_code_atom_web、substitute、md_mix_chain、heading_caret、quote_enter_cursor、md_todo_toggle、
slash_anchor、char_selection_span、hybrid_render、slash_ui_styles、md_style_fusion；
substitute 尾行 `undefined` 为收尾文案瑕疵、exit 0）；红 8 支：table_enter_chip（A1）+ §三 7 支。
新探针 probe_editor_web_matrix：45✓/1✗（A2 锁红），已登记 l1_manifest ondemand/L2/behavior，
A2 修复后应转绿入 nightly。
