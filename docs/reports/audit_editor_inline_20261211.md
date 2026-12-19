# 编辑页全面体检分面 4：同行混排 + 衔接流畅 + 代码层对账（双端，2026-12-11）

> 状态：证据 · 审计报告，只审不改产品码；卡块冻结只验未改；线 E 首行文件未碰。
> 结论状态：历史证据

- 基线：main `4a3e1b01`，独立 worktree 分支 `audit/editor-inline`。
- 方法：代码通读（core `inline_atom`/`substitute`/`save_gen`/`inline_editor`、Web
  `editor/{session,dispatch,render,sheets}.rs` + `js/apply.js`/`md-session.js` +
  `styles/editor.css`、iOS `MomentMdFace`/`MomentMarks`/`MomentMdViews`/
  `MomentEditorViewPanels`/`MomentDrag*`/`MomentStatusBarPixel`）+ 既有探针对账 +
  缺口小探针补测（Web 本机 headless Chromium，393×852）。
- 证据层级（如实分档）：core 单测在本 worktree 精确基线实跑；Web 探针跑主仓
  `rust/apps/web/dist`（wasm `8744da10ef`，4,693,388 B，构建时刻在 main 提交后
  约 4 分钟、含三替身/原子类名，**近似基线、非本 worktree 自建 dist**，结论只记
  该 dist 实测）；iOS 本轮未跑模拟器/真机（Revyl 额度耗尽、Actions 未派），iOS 面
  为代码层 + 既有报告对账，真机终判未报。

## 结论总览

| 分级 | 数 | 项 |
|---|---|---|
| 高 | 1 | A3 保存世代队列取消堵死（代码层定因，未实测触发） |
| 中 | 3 | A1 长键值 chip 横溢裁切（实测）、A2 Web 原子子编辑可发现性/右溢/无变体切换（实测）、A6 Web 长篇混排面 backdrop-filter 帧成本（实测，headless 口径） |
| 低 | 6 | A4 行内面撑高行节奏、A5 双端原子面几何分叉、A7 双态进出几何跳变、A8 iOS 原子面宽封顶 320 固定/空原子小面、A9 替身 iOS 近似与 kv 字型分叉、A10 子编辑压平原子内标记 |
| 达标 | — | 原子一期/二期全链、替身判定与负对照、保存重开/导出、旧端保真（覆盖前提内）、滚动仲裁与状态栏身份门（线 C 对账）、Diag 主链 |
| 未验 | — | 见 §5 |

## 1 同行混排

### 1.1 行内原子一期引用 + callout / 二期短代码 —— 达标（Web 实测 + core 实测 + iOS 代码层）

- core（精确基线实跑）：`substitute/save_gen/inline_atom` lib 测 18 过；
  `inline_atom_core` 5、`inline_atom_gate_probe` 1、`inline_code_atom_gate_probe` 2、
  `inline_editor` 29 全过。五段构造往返/搜索/MD·HTML 导出/编辑面占位保真与
  `inline_atom_gate_rerun_20261209.md`、`inline_code_atom_core_20261210.md` 口径一致，
  无回退。
- Web（近似基线 dist 实跑）：`probe_inline_atom_web` 13/13 ALL PASS（段中插入、
  光标跨格、点选整选、退格整删、双击子编辑、落盘逐段、重开面在、导出 MD/HTML、
  空段负对照）；`probe_inline_code_atom_web` 15/15 ALL PASS（kind 分发、等宽面、
  字面保真、换行折空格、Shift+Enter 提交、重开、导出、整删、空段走围栏）。
- iOS（代码层）：`isInlineAtom` 三型 + 代码单行内容门、多行维持不透明占位、
  `InlineAtomFace` 栅格面三消费面（编辑游程/单块/PDF）共用、子编辑面板齐全
  （见 §1.5），与 `inline_code_atom_ios_20261210.md` 模拟器证据（run 48510450960）
  对账无回退迹象；本轮设备面未验。

### 1.2 替身三型 run-in / 键值 chip / 公式面 —— 判定达标，几何两项异常

- 判定单源 `core::substitute`（run-in ≤12 字 + 分隔 + 正文；kv ≥2 对 `·` 分隔、
  ≤48 字、键 1–6 字；公式面呈现层），双端消费不各写规则；负对照（段中粗体、
  超长、句读结尾、单对、函数形、超 4 对）单测全锁。
- Web `probe_substitute` 8/8：run-in/kv/公式面各一枚、负对照不命中；kv 面
  26.66×118.38px、公式面 29.53×72.28px，内距同账 6/8/1、行高 17.664px、
  外距对称 2px。公式面比 kv 面高 2.87px（MathML 内容高，非内距差）。
- **A1（中，实测）长键值 chip 横溢裁切**：合法上限内构造
  `` `参数甲 12345 · 参数乙 67890 · 参数丙 12345 · 参数丁 67890` ``（45 字 ≤48）
  在 393 视口量得 chip 宽 **417.33px** > 内容宽约 357px，`document.scrollWidth`
  **437 > 393**，右端被裁（截图实看）。定因：`code.mn-kv-chip`（editor.css:1771）
  `white-space:nowrap` 且无 `max-width`，判定上限 48 字与窄屏容宽无对账；公式面
  有 `.math-inline{max-width:100%}` 内滚、原子面 `max-width:100%` 面内自折，唯 kv
  无封顶。修复：kv 面加 `max-width:100%` + 允许面内折行（或超宽降级普通代码面），
  并加长 kv 探针断言 `scrollWidth ≤ innerWidth`。iOS 侧 kv 为属性串底色无面宽
  问题（见 A9）。
- **A9（低）替身 iOS 近似与字型分叉**：iOS kv/formula 面只有背景色、无内距/圆角
  （`MomentMarks.swift:409-425,522`，已登记近似，与行内代码同例）；但 kv 字型
  双端不一致未登记——Web `font-family:inherit;0.92em`（正文字型），iOS 走
  `code:true` 等宽字。修复：二选一对齐（建议 Web 口径入 iOS：kv 不走 code 字型），
  或在替身报告登记分叉。run-in 双端同为 accent + 0.02em 字距，达标；Web
  `.mn-runin::after{content:""}` 为死规则，可删。

### 1.3 行内公式/链接/粗斜体与普通文本同行基线与间距 —— 基本达标，行节奏一项低异常

缺口探针量测（393×852，同一段混排，前文/粗/斜/链/code/公式/后文）：

| 元素 | 高 px | 顶 px | 底 px | 字号/行高 |
|---|---|---|---|---|
| 普通文字（参照） | 17.00 | 210.53 | 227.53 | 16 / 28 |
| strong / em / a | 17.00 | 210.53 | 227.53 | 16 / 28 |
| code | 19.38 | 209.84 | 229.22 | 14.08 / 24.64，内距 1.69/5.63 |
| 公式面 | 29.53 | 195.00 | 224.53 | 14.72 / 17.66，内距 6/8/1 |
| 原子 quote | 32.00 | 241.53 | 273.53 | 16 / 28，内距 1/8/1/20 |
| 原子 callout | 30.00 | 242.53 | 272.53 | 16 / 28，内距 1/8/1/22 |
| 原子 code | 28.63 | 273.53 | 302.16 | 14.08 / 24.64，内距 1/8 |
| kv chip | 26.66 | 310.16 | 336.81 | 14.72 / 17.66 |
| run-in | 17.00 | 316.16 | 333.16 | 16 / 28 |

- 粗/斜/链与普通文字顶底逐值齐（基线同账）；code 上下各多约 0.7/1.7px，不撑行。
- **A4（低）面类元素撑高行节奏**：纯文行高 28px；含公式面段高 **38.53px**
  （+10.53，+38%），公式面顶比文字顶高 15.53px、底反而高 3px——面以基线对齐、
  内距光学居中（6 上/1 下）使面体整体上浮，混排段行距明显大于相邻纯文段；
  原子 quote 面 32px、callout 30px 同理小幅撑高（原子段两行 60.63px）。
  这是「面」形态的固有代价且单面内距已量测校准（替身探针墨迹账），判低；
  若要收，方向是公式面纵向内距/行高再压或 `vertical-align` 微沉，须连同
  光学居中账一起重测，不得只改一值。中文斜体 Web 靠浏览器合成 oblique、
  iOS 有 CJK skew 0.2 单点（`MomentMarks.swift:245-269`），双端斜度未同账
  量测，登记未验（真机判读）。

### 1.4 双端原子面几何 —— A5（低）分叉登记

同文档原子面双端几何不同账：Web 内距 1/8（quote 左 20、callout 左 22）、圆角 8、
callout 无标题只有图标字标、面宽封顶容器宽； iOS 内距 10/6、圆角 quote/callout
18（code 8）、callout 含标题粗体 + 24px 图标 chip、面宽封顶固定 320
（`MomentMdFace.swift:326-560`）。后果：同一篇在双端折行点/段高不同，跨端
「所见」不一致；各自端内编辑↔渲染同面（Web 同 CSS、iOS 同栅格），端内零跳变
不受影响。另 `MomentMdFace.swift:316` 注释称圆角 `mdFaceInlineRadius` 与代码
18 不符，文档漂移。修复：把双端面几何定为同账令牌（内距/圆角/标题有无/封顶
随容器宽）或明确登记为平台形态差；注释随改。
- **A8（低）iOS 面宽封顶 320 固定**不随容器（Duo/iPad 宽栏面仍 320、窄机
  320 面 + 段内边距可能超行宽，附件超行宽时 TextKit 裁切风险代码层未见守卫）；
  空原子面高 quote/code 仅 12px（padV×2）、宽 20px，点按靶小（空只来自导入，
  Web 空面高为行高档约 30px）。修复：封顶取 `min(320, 容器宽)` 传入渲染单点、
  空面最小高对齐行高。

### 1.5 编辑子弹窗确认/取消可发现性 —— iOS 达标，Web A2（中，实测）

- iOS 原子子编辑面板：标题认型、callout 五变体 chip、取消/保存双钮 44pt、
  与链接表单同规（`MomentEditorViewPanels.swift:748-860`），达标。
- Web 链接表单：标题 + 取消/插入双钮 + aria 全套（`render.rs:1304-1385`），达标。
- **A2（中）Web 原子子编辑是孤例**（`js/apply.js:392-462`）：裸 `textarea`
  浮层——实测无 `aria-label`/`placeholder`/`role`/`title`、无确认/取消按钮、
  无任何提示文案；确认靠 Enter 或失焦（实测失焦即提交「标注丁→标注丁改」）、
  取消只有 Esc（实测 Esc 取消有效、原文不变），触屏用户无 Esc 即无取消路径，
  且双击开浮层本身无可发现提示（单击整选）。浮层定位 `left=max(8,rect.left)`
  无右界钳制，实测 callout 原子在行中右部时浮层宽 220px 右端溢出视口被裁
  （截图实看）。callout 变体在 Web 子编辑不可切换（iOS 可），插入后改变体
  只能删了重插。修复：浮层补标题 + 取消/保存双钮（与链接表单同规、语言包
  同键）、`left` 钳 `min(left, vw-width-8)`、callout 变体 chip 行与 iOS 同集；
  探针补断言按钮存在 + Esc/取消/保存三路 + 右溢负对照。

### 1.6 保存重开/导出不丢、旧端保真 —— 达标（覆盖前提内）

- 一期/二期探针均含落盘逐段 + 重开面在 + MD/HTML 导出（MD 扩展语法
  `[[moment-quote/callout/code:]]`、HTML `mn-atom-*` 面），core 五段往返恒等；
  替身零新节点、导出恒标准语法，他家工具读作粗体/代码/公式不丢字。
- 旧端保真前提不变：≥0.9.133-fix iOS / 第五合流后 Web 的不透明占位保真覆盖内
  不丢；更旧版本编辑原子段损毁面同任务 30，属已认账存量风险，本轮无新证据
  改变该口径。
- **A10（低）子编辑压平原子内标记**：双端子编辑只换纯文本 children
  （Web `dispatch.rs:688-695`、iOS `commitAtomEdit`），导入文档中 quote/callout
  内含粗体/链接时，一次子编辑即丢标记（保存重开本身不丢）。修复：子编辑打开
  时若 children 非纯文本，提示将压平或保留标记结构编辑；至少 Diag 记
  `flattened marks` 决策行（现无）。

## 2 衔接流畅

### 2.1 编辑↔渲染几何跳变 —— 端内基本达标，A7（低）双态跳变登记

- 原子段点按聚焦前后段高逐值不变（60.63 → 60.63px，实测）；编辑/只读同面
  CSS（Web）/同栅格（iOS），原子面零跳变达标。
- **A7（低）MD 双态进出跳变**：混排段渲染高 38.53px → 点入源码态 62px
  （源码更长折两行）→ 焦点转移提交回渲染 38.53px 逐值复原。跳变源于源码
  文本长度本身、非几何账错位，回程零残差；但进出时下方内容位移 23.47px
  肉眼可见。判低登记；若收，方向是源码态行高/字号与渲染态同账已做到的部分
  之外无结构解（源码必然更长），不建议为此改双态机制。
- 转场动画：Web 栈式交接（closing slideOut、列表不预挂载、320ms 同帧交换）
  代码对账在位（`main.rs:497,538,860-891`），`probe_page_transitions` 在册
  nightly 本轮未复跑；iOS 转场本轮未验。登记未验不冒充。

### 2.2 滚动跟手零点按态（线 C 已修对账）—— 代码层达标，设备面未验

`caf8de71`（滚动手势仲裁 + 状态栏身份门）对账：充能 arm 延迟至静止证明
（`pressArmDelay=0.15s` + pan 未始 + 窗口位移 ≤10pt，充能时长
0.48−0.15 恰拾起满格）、pan 始同点取消按压/拾起、拾起前位移守卫；
`inputChangedFromScroll` 节流已整替退役（全仓零残留须合流时 grep 复核，
本轮代码面未见该符号于 Drag/StatusBar 文件）、状态栏带下身份门
`bandGate` 已知侧零采样回 `knownData`、媒体入带才走条带采样，Diag 记
`STATUSBAR band gate=` 转换。机制与 `fix_ios_scroll_jank_press_state_20261211.md`
逐项对齐；真机滚动手感/深色封面入带翻转时延/静止长按拾起仍归真机终判，
本轮未取得。Web 滚动无点按态问题（无充能椭圆机制）。

### 2.3 长篇帧成本（状态栏身份门对账 + Web 面成本）—— iOS 代码层达标，Web A6（中）

- iOS：身份门把每帧条带 `layer.render`（旧实测均值约 3ms、真手指 max
  168.4ms）降为已知侧零采样，滚动触发恢复每帧即时评估不打折，代码对账
  达标；媒体真入带期间成本与旧形态同（有界、已登记）。
- **A6（中，实测，headless 口径）Web 长篇混排面帧成本**：200 段混排
  （每段 kv chip + 公式面 = 400 面）程序化逐帧滚动 119 帧，两轮量测
  p95 83.3/133.3ms、>50ms 帧 27/66；同长纯文对照 p95 33.3/50ms、
  >50ms 帧 1/2；同混排注入 `backdrop-filter:none` 后 p95 50ms、
  >50ms 帧 4。方向一致：逐面 `backdrop-filter`（kv/原子 quote/code 面
  均带玻璃滤镜）是主成本，公式面无滤镜。宿主共享 CPU + 软件渲染使绝对值
  偏高、轮间方差大，只记相对账：混排 p95 约纯文 2–2.7 倍、关滤镜回落
  近纯文。修复方向：行内小面去 `backdrop-filter`（面底色已是玻璃令牌色，
  小面积模糊收益低）或长篇/滚动中降级，与顶栏玻璃回退档同思路；改前须
  真机 Safari 复测绝对值再定档。iOS 原子面栅格缓存（NSCache，键含型/变体/
  正文/字号档/外观）无逐帧模糊成本，但缓存无 countLimit、长篇多原子驻留
  内存无界，登记低风险观察。

## 3 代码层对账：编辑会话状态机 / 保存世代 / 段账同步

### 3.1 编辑会话状态机 —— 达标

Web `session.rs` 判定单源（MdExit 三态、SlashRoute 三路）真值表单测锁行为；
焦点转移即提交、面板开着不提交、斜杠行内/链接/转换分流与裁定一致。iOS
编辑会话（I1）原子 insert veto/commit miss/noatom/delete 全有 Diag 决策行。
未覆盖决策点：Web 原子子编辑浮层与斜杠面板/双态提交的互斥无单点判定
（浮层是桥 JS 独立 DOM，打开时点他块 = 失焦提交，无「面板开着不提交」
同类守卫）——并入 A2 修复时一并定规。

### 3.2 保存世代 —— 机制达标，A3（高）取消堵死未覆盖

- core `SaveGenMachine`：同键合并、异键 FIFO、屏障作废旧 epoch、保序笔
  不合并不作废、complete 错位不推进，10 测锁行为（本轮 18 测含其全集过）。
- **A3（高，代码层定因、未实测触发）Web 适配层无取消守卫**：
  `persist.rs` 六个写面全靠正常路径 `seq_finish(&ticket)` 推进队列
  （855/884/1127/1156/1195/1240），无 `Drop` 守卫。若运行笔或排队笔的
  future 在 await 点被取消（Dioxus spawn 随组件卸载取消是已实证形态，
  `editor.rs:447` 注释即记此竞速），`seq_finish` 永不执行：机器
  `running` 永久占用，其后所有保存排队永不落地；同键新笔合并作废排队
  旧笔按 Ok 收口，调用方误以为已存——静默丢保存且整会话不恢复。
  Diag 只有 queue/coalesce/invalidate 记行，堵死后无任何新记行可判读
  （非事件读不出断点，违 Diag 决策覆盖口径）。修复：ticket 守卫
  `Drop` 时若仍为 running/queued 则推进/摘除并记
  `SAVE savegen cancel-advance gen=` 决策行；补探针锁「取消运行笔后
  下一笔落地」行为。严重度高因后果是整会话静默不落盘，触发概率取决于
  卸载时序、未实测，故不定「已发生」。

### 3.3 段账同步（inputSync 脏段账）—— 基本达标，两处低登记

- 脏段集 + 80ms 防抖 + 卸载保险丝（localStorage 分条、送达摘除、他篇
  保留）+ 组字段落延后，机制完整（`md-session.js:536-660`）。
- 低登记一：`flushInputSync` 清空脏集含组字中段（collect 跳过组字段），
  靠 compositionend 重放 processInput 重新标脏恢复；若组字中整页被杀，
  `stashPendingInput` 对组字段 `delete stash[bid]` 连旧尾巴一并删，
  未提交组字文本丢失——组字未提交本就不落模型，判可接受登记。
- 低登记二：iOS 落盘账本 `PersistedLedger` 只存节点字典值语义、记账点
  三处收口（加载对齐/persist 成功/定删摘账），直读面不读活实例，代码
  对账达标；账本与原子占位 `_atom` 身份的往返由既有锁 RD253-51 覆盖。

## 4 Diag 覆盖对账

- 现行量级：iOS `DiagLog.shared.log` 调用点 853 处、Web diag/mnNote/mnErr
  677 处（静态计数，含 trace 档）。
- 原子链：iOS insert/veto/edit open/commit/miss/noatom/newline-fold/delete/
  cancel/copy expand/paste strip/tap miss 全记决策行，达标；Web commit/
  discarded/newline-fold 记 `EDIT` 行，open/cancel/selected 走 `mnNote`
  （桥注记档），可判读但档位与 iOS 不齐，低登记。
- 保存世代：coalesce/invalidate 常开记行、run/queue 走 trace，达标；
  堵死断点无记行（A3 附带）。
- 替身判定：呈现派生无 Diag（类名/属性可查），与落地报告口径一致；
  但「kv 未命中」无判读位，用户报 chip 不出现时只能查类名，登记观察。
- 状态栏身份门 known↔sample 转换记行，滚动仲裁 arm/cancel 记行，达标。

## 5 未验登记（不冒充）

- iOS 全部设备面：原子面真机呈现/点按子编辑/光标跨格/组字邻接、滚动
  跟手与零点按态、状态栏翻转时延、转场——本轮无模拟器/真机证据，
  归 Actions 严格 27.2 + 真机终判。
- Web dist 近似基线（非本 worktree 自建）：探针结论绑定该 dist；
  合流前以合流 dist 复跑三支探针（substitute/atom/code-atom）销账。
- A3 取消堵死未实测触发（代码层定因）；A6 绝对帧值未真机 Safari 复测。
- Duo/iPad 宽屏混排折行、深色外观面、PDF 原子面本轮未量；旧端
  ≤0.9.132 损毁面未复测（沿任务 30 结论）。
- 触摸长按拾起含原子段、原子邻接组字（双端）未验（既有登记延续）。

## 6 修复优先级建议（供主线排期，本线不落码）

1. A3 保存队列 Drop 守卫 + Diag + 行为探针（高，数据面）。
2. A1 kv 面 max-width/折行 + 长 kv 探针（中，合法输入即裁切）。
3. A2 Web 子编辑双钮/钳位/变体 + 探针（中，可发现性与双端同规）。
4. A6 行内面 backdrop-filter 真机复测后定档（中，性能）。
5. A4/A5/A7/A8/A9/A10 低项合并一批面几何同账时处理。
