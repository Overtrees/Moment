# Web MD 双态合流 + 套用新增面落码报告（2026-12-05）

> 状态：证据层历史记录 · 最近核对 2026-12-06（双态合流批补标注）
> 结论状态：现行

分支 `refactor/web-md-bistate-apply-20261205`：先合甲线（状态机与核心操作，`refactor/web-md-bistate-core-20261205` @ 755c6841）与乙线（渲染与点击交互，`refactor/web-md-bistate-view-20261205` @ ae6ced0c），再落甲线设计账 §2.8 新增四项与主线 17:12 增补的三入口矩阵；丙线 MB 断言集经探针 CONTRACT 表绑定为实跑形态。本线不合生产、不占 tree；构建/全量/探针实跑归后续合流部署批（候批七 S5 落地后接续）。

## 一、通读账补遗（落码前实读定案）

- 甲线设计账（plan_web_md_bistate_core §一–§三 + §2.8）、乙线报告、丙线清册三方全文已读；合流冲突以甲线 AL-1 契约总表为准绳。
- 现行函数实形（与早期摘要有出入、以实读为准）：`md_source_for(act, text, tok_pos) -> (String, usize)`；`op_md_apply(doc, loc, bid, act, inlines, tok_pos, md_edit)`；`op_convert(doc, bid, act, html, tok_pos, focus_req, md_edit)`，分流序 = MD_BISTATE → Item lift → Top 通用。
- **往返有损点两处（本线定因并修复，见 §三）**：① strip 对 List 返回项文本保留勾选标记，旧 todo 臂再包 `- [ ] ` 致标记双叠（`- [ ] [ ] 买菜`）且已勾态被覆写为未勾；② strip 对 Callout 只返回 body，首行类型标记与自定义标题在重套时被 `[!NOTE]` 占位覆写丢失。
- `__mnFocusAtMount` 守卫自带解除面（keydown/pointerdown/组字/focus-other 任一即解除），故脱骨架路复用挂载武装落焦无悬置风险。
- stripSlash 无令牌记录时有回溯兜底（光标前找 `/`）——入口③（无令牌开菜单）会误剥正文手打 `/`（如日期），本线以 slashNone 标记位根治（见 §三）。
- 骨架 span 读回无损已证：`editor_html_to_inlines` 对容器节点递归折字面（与 S1 涂装 span 同性质），mdsrc 的 mdText/stripSlash/落焦三路均走 innerText/文本游走口径，span 透明。

## 二、合流账

- merge 笔 3975f45b（--no-ff 合入乙线尖）。冲突两文件：render.rs 三处（mdsrc 调用点 mdkind 与 mdstate 双留并存——两线契约面正交、各守其锁）；verify_rustweb.sh §83 同位交错（按结构拆分重建：甲线节保留 §83、乙线节改号 §84 顺排，乙线 bad/print 前缀同步改 §84）。
- 合流后 §83/§84 单跑双 PASS（本机抽节直跑）；TESTING.md、editor.css、probe（乙线版）、run_all 登记自动合入无冲突。

## 三、落码账（四项 + 三入口，逐项对账）

### ① 多段选区逐段套用 — 已落码
- 新 op `op_md_apply_span`（ops.rs）：单元收集（同表多项/端点项+中间整块）、逆序逐段处理（每段按 bid 现查 loc、免下标漂移）、原子块与不可套用块逐段跳过计数入 Diag（`md apply span {act} units= skipped=`）。
- 落形抽单点 `apply_source_to_loc`（op_md_apply 与 span 共用，行为等价重构）；dispatch 新增 `mdApply` 臂（先落 sync 同步图 → span 套用 → 首段挂载武装落焦，与 slashApply 同路）。
- MdEdit 单槽口径不变：落首段，余段渲染态呈现、点入各自进编辑态。端点为列表项时只取端点项（登记边界）。

### ② 行内/公式套用 — 已落码
- SLASH_CMDS 新增 formula 项（group 0、shortcut `$ $`、kw/py 齐）；图标 `formula`（Σ 折线）新入 icons.rs 图标集；五语键 slash.formula / slash.formula_sub 已齐（见 §五 §68 改判）。
- 选区包裹：mdApply 的 formula 路逐段包交段（`$选区$`、宿段落源码形态 + MdEdit 落首段、落点在闭 $ 后）；跨原子块由单元资格判定跳过；焦点端经桥 guardSpan 钳制不跨源码块。
- 无选区空骨架：op_convert formula 分流在令牌位插 `$$`、落点居两符之间、宿段入编辑态；非段落宿主记行无操作（代码块内 $ 为字面、列表项走选区路）。

### ③ 编辑态内再套用 — 已落码
- 入口放行：桥 `slashDetect` 自 processInput 抽为单点，普通段与 mdsrc 共用（调用恰两处，§83 锁）；mdsrc 内打 / 同开菜单。
- 换项 = 换骨架：既有 strip-then-wrap 路（op_md_apply）在 mdsrc 宿主上成立（html 读回经 inlines 折字面、骨架 span 无损）。
- 脱骨架：op_convert 新增 paragraph 分流——宿主段落 strip 后文本变化或正在编辑态即接管（剥骨架、正文逐字、清 MdEdit、落点走挂载武装）；普通段落不接管、既有落点口径不变。
- 行内命令在源码内走字面标记包裹：桥 `applyInlineSource`（与 applyInline 同偏移口径）+ `__mnInlineSrc`；keydown 面板分支与面板点击路（use_slash_click 按 MdEdit 分流）双路同归，落 mdText/单文本节点，不经元素包裹（防标记被解析成行内节点腐蚀源码）。
- 防悬指：非双态项（分割线/卡片等）转换编辑态宿块时，op_convert 在三分流之后统一清 MdEdit 并记行。

### ④ 骨架弱化呈现 — 已落码（登记边界一处）
- `md_source_painted_html`（render.rs）为 mdsrc 编辑态初值 HTML 构造单点：逐行识别骨架（标题 #、引用 >、callout `[!TYPE]` 头、待办/列表标记、代码围栏行、分隔线）包 `.md-skel` span，正文行内 $ 定界符与表格竖线同路弱化；CSS `.md-skel { color: var(--md-text-muted) }`（MD 域既有令牌、无裸色，§84 锁）。
- 登记边界：弱化只在挂载初值生效——编辑中新生骨架字符在下次进入编辑态时才弱化。活 DOM 逐键重涂会与光标/组字打架，此为与纯文本编辑模型相容的取舍（与 §2.8④「相容方案」口径一致，设计账 §2.9 已同步）。

### 三入口矩阵（主线 17:12 增补）— 已落码
- 入口①打 / = 既有 slashDetect 路（不变）。
- 入口②选区浮条：桥 selectionchange 去抖 120ms 判定选区在场（两端非源码块、面板未开）→ `mdBar`/`mdBarClose` 消息 → 信号 `md_bar`（PanelFx 新槽）→ `MdApplyBar` 组件（项集 = SLASH_CMDS 可套用子集、谓词读 MD_BISTATE_ACTS 单点）；按钮 onpointerdown 先行 preventDefault 保选区 → `__mnMdApply` 以原生端点快照分发 mdApply。在场期间每拍重报锚点跟随选区；Esc 只关条不动选区（桥 keydown 专臂）。
- 入口③顶栏样式钮：`.editor-fab.md-menu`（与菜单 fab 同列居左；Web 无键盘工具栏宿主，顶栏键盘弹起恒可见）pointerdown → `__mnOpenMdMenu` 以当前光标块 + slashCaretAnchor 同尺锚点发 `slash` op 开同一面板，段级套当前段；无令牌以 slashNone 标记防 stripSlash 回溯误剥（面板已由打 / 打开时不置标记）。

## 四、往返保真断言账

主机单测（ops.rs md_bistate_tests，本线新增/改判）：
- `md_source_reapply_idempotent`（新）：11 组规范源码同项重套逐字恒等——含待办未勾/已勾/混合、callout 三形（NOTE/WARNING/TIP 折叠符 + 自定义标题）、标题/引用/双列表/代码围栏；`[]` 旧形归一 `- [ ]` 不双叠。
- `md_source_cross_act_drops_todo_marker`（新）：待办换 bullet/heading/quote 时勾选标记随骨架剥离不漏成伪文本；`[ ]` 起首普通文本（非列表源）不误剥（源分类在 strip 前判定）。
- `split_at_utf16_boundaries`（新）：套用端点换算 ASCII/CJK 边界与越界钳尾。
- `md_bistate_acts_membership`（改判）：formula 登记为非双态集成员（行内套用、非段级项）。
- md_source_for 落码修复：todo 臂逐行保勾选态重包（标记宽 4 落点前移）；非 todo 臂对列表源先剥标记；callout 臂同型保首行原文重包正文。

探针（tests/probe_md_bistate.mjs，丙线骨架 → 实跑绑定）：CONTRACT 表 bound=true（stateOf/editText/renderFace/blockSel/mathFace/diagTokens 逐项映射本文件访问器）；乙线原断言全保留；新增 MB 段——MB-D 骨架 span 在位且正文逐字、MB-C 编辑态内换骨架（标题→引用）与脱骨架（回普通段、正文逐字）、MB-A 浮条项集 + 多段逐段套用（首段编辑态整段包骨架、次段独立渲染态）、MB-F 公式包裹逐字、MB-NC 不毁选区负对照（开条 → Esc 关条后端点逐字不变）、MB-A3 入口③开面板套当前段。夹具新增普通段五段 + 空尾随段（原「下方一行」断言对象改为夹具空段、口径不变）。

## 五、新旧断言处置账

- verify §68：SLASH_CMDS 计数基线 23 → 24 改判（注血统：formula 同批落地、丙线 A6 条件改判兑现，非 §68 恢复面扩围）；成功文案同步。
- verify §83：续锁套用批（op 三件套/往返件、dispatch 三臂 + 落焦同路、桥三入口触发件 + slashDetect 恰两处调用、render 浮条/公式项/涂装构造点、hooks 行内分流、formula 图标、五语三键）。
- verify §84：续锁 .md-skel 令牌口径（--md-text-muted、无裸色）+ 浮条两规则在位。
- §83/§84/§68 本机抽节单跑全 PASS；editor.js 与探针 node --check 过；改动 .rs 文件 rustfmt 语法级解析全过。
- TESTING.md 探针行更新为合并绑定口径；设计账新增 §2.9 定案、§三契约表套用 op 行改判为已落码、§四落码账补记。
- heading 多行套用有损点（折行）维持登记（§2.8 原登记不变）。

## 六、未竟面（归后续合流部署批）

- **Rust 主机测试与类型检未在本机跑**：本机 MemAvailable 约 522MiB，低于双机纪律的本机开跑线（≥1200MiB），cargo test -p moment-web（含本线新单测）与全量 verify_rustweb 归合流部署批在 tree 执行；本线自查止于静态节单跑 + 语法级解析 + JS 语法检，类型级错误（如 rsx/信号签名）须以 tree 构建为终判——合流批须先构建过再谈部署。
- 探针 probe_md_bistate 实跑（需 tree Chromium）同归合流批；MB 段为新写断言，首跑若红先按探针量测完整性口径分诊（探针债 vs 产品面）。
- 与批七 S5 的合流序：本分支基点为甲乙两线尖（不含批七 S5 的生产合流），合流部署批接续时以届时生产尖为基点解冲突（SLASH_CMDS/§83/§84/editor.js 为预估冲突面）。
