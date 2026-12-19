# Web 编辑器游程重构 S2 段报告：游程宿主化（2026-12-05）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：历史证据

线：refactor/web-editor-text-run-20261205，S2 落码笔 a249ad40（实现）+ 72ea0537（探针与静态锁），已推送远端同名分支并 ls-remote 对账一致（72ea0537）。

**验证状态**：tree 验证已于 2026-12-05 用户放行后补跑完毕（验证对象 = 本分支现尖 58bcb0fb，S2 尖 72ea0537 + 字数口径 Web 面一笔的超集；tree 克隆 Moment-webrun-s2）。结论：构建成功、verify_rustweb 全量 ALL PASS、cargo test -p moment-core 14 套件 0 失败；probe_run_host 28 项断言全过（原始时序下 2 项 Diag 断言红，经定性为探针读数时序伪影、加长等待变体复跑 PROBE PASS，见 §七）；§四两件 S1 边界行为均获探针实证成立。回归探针：inline_paint/tag_derive/canvas_focus 全绿；bridge_input 红集与批六基线同集同因（存量）；drag_sort/drag_pickup 因探针自身单元模型与游程宿主 DOM 不兼容而中断（探针侧、非产品红，拖拽面余项未验、归 S3/S5 探针适配，见 §七/§八）；smoke-rustweb-highlight 1 红归字数口径改判笔（非 S2）。全账见 §七。

## 一、通读账

- render.rs（959 行全读）：EditorBlock 按 ty 分发；段落行内承载元素为 EditableDiv（use_hook 锁初始涂装 HTML、data-bid/data-btype/contenteditable 三件套）；列表分支 .list-wrap > .list-row > EditableDiv；三处上下文（MdEdit/SelBlock/ActiveEdit/CardEdit）恒在组件顶部无条件同序读取（钩子铁律）。
- editor.rs 装配：EditorBlock 三处调用（左栏/右栏/单栏），key="{epoch}-{bid}"；para_kinds 每渲染趟单点计算（paragraph && md_classify 有无），与 doc_snapshot 下标对齐；flow_runs（model.rs）此前只做列表组合并，其余恒 Single。
- editor.js（3099 行，关键面全读）：editableOf = e.target.closest('[data-bid]') 是 keydown/input/paste/beforeinput/focusin/focusout/compositionend 的共同入口；游程下事件 target 是宿主（无 data-bid），此入口恒空转——是本段桥侧改造的枢纽。collectSync/collectInputSyncMap 以 [data-bid] 逐元素读 innerHTML（段落口径与宿主无关、原样成立）。xsel 引擎：鼠标拖拽由桥接管（pointerdown detail 1 → dragSel → setXsel），touch 不接管——逐块宿主时代原生选区被 CE 边界钳在块内，宿主化后 touch/键盘原生选区新能跨段，此面为本段新增守卫的由来。unit 族（unitOf/unitBids/allUnits）以 body/column 直子为单元，宿主成直子后整段会被误当一个单元。focusin 置 ActiveEdit 的消费面：md 预览↔源码门控、materialize 守卫、列表组组员判定。
- ops.rs/dispatch.rs：apply_sync_map 与 replaceRange 均按 bid+段落 innerHTML/偏移消费（K5 契约），宿主化不触模型侧；focusBlock/blurBlock 在 dispatch 侧按当前值幂等守卫，重复到达无副作用。
- CSS：段落间距靠段落自身 margin（.blk-p margin-bottom .65em 等）；72ch 居中为三组直子选择器（body 直子/独立滚动栏/流式栏，min-width:900px）；box-sizing/overflow-wrap 为 `.editor-body > *` 与 `.editor-column > *` 两组。

## 二、落码账

### Rust 侧
- render.rs 新增游程划分单点 `text_runs(doc, range, kinds, editing_id, active_id) -> Vec<RunSeg>`（设计 §2.1 指定落 render.rs）：四段种 Text/List/ListGroup/Single。成员判定 `is_text_run_member`：heading/quote/todo/callout 恒入游程；paragraph 入游程 ⟺ 非源码编辑态且非「未聚焦的 md 分类段」（R-1：MD 段恒断游程；聚焦中的 md 分类段呈普通段落形入游程，失焦转预览时成员资格随渲染重分，与 EditorBlock 既有门控同值）。列表组组员判定沿 is_list_group_member 单点，ListGroup 语义与旧 flow_runs 全等。双栏在分栏 ranges 内各自划分、不跨栏。
- RunHost 组件：div.run-host（contenteditable="true"、样式中性）+ RunPara 子列（key=bid）。RunPara 外层形状与 EditorBlock 对应分支逐项同形（blk-p/blk-h{lv}/blockquote.blk-quote/todo-row/callout），内层行内承载换 RunLine。RunLine = EditableDiv 的宿主内对应物：use_hook 锁初始涂装 HTML（inlines_to_editor_html_painted，S1 单点）、data-bid/data-btype 在本元素上、**不自带 contenteditable**（isContentEditable 继承宿主为 true）。
- 列表游程：EditorBlock 列表分支改宿主形态——.list-wrap 加 contenteditable="true"、项换 RunLine；该分支只经 RunSeg::List 到达。
- RunSegView 组件统一三处装配分发（Text→RunHost、List→EditorBlock 列表分支、ListGroup→MergedListPreview、Single→EditorBlock）；editor.rs 三处装配点的 key 格式与旧制全等（Single/List = "{epoch}-{bid}"、ListGroup = "{epoch}-lg-{first}"、Text 新增 "{epoch}-run-{first}"）。
- flow_runs/FlowRun 整段退役（model.rs 删除定义、editor.rs 删除导入与三处调用；删除前 grep 证消费方只有 editor.rs 三处装配点，已全数迁 text_runs）。

### 桥侧（editor.js）
- `hostOf(el)` 新增（设计 §2.4 的 DOM 侧映射单点在本段的落地形态）：最近 [contenteditable] 祖先——游程段落→宿主、自带宿主块→自身。设计稿点名的 paragraphsOf 在本段无真实消费方，未加（不留死代码；§2.4 原文在设计稿截断段内，若其指定了消费方，S3 落码时随消费方一并补）。
- editableOf 增加选区回落：target 路径取不到 [data-bid] 时以原生选区锚点段为活动段（nodeBlockEl）。compositionend 的 B-11 重放目标块改走 editableOf（原 e.target.closest 在宿主下恒空转，是宿主化会打断组字重放的实点）。
- 聚焦六处 el.focus() 全改 hostOf(el).focus()：setCaretEdge/setCaretByPoint/placeNativeAt/applyInline/__mnApplyLink/__mnFocus（grep 复核 .focus() 只剩 hostOf 形）。
- 光标段跟踪器（selectionchange）：见三陷阱处置 3。
- 跨段选区守卫（同一 selectionchange 监听）：见落码账「守卫」。
- unitOf 增加 .run-host 直子停点（段落即单元）；allUnits 对 .run-host 直子展开其段落为单元；focusUnit 的 focusin 监听对 .run-host 跳过（由跟踪器按锚点段给值）。列表宿主不展开（.list-wrap 仍为单一单元，与旧制一致）。
- 组字延后：见三陷阱处置 1。

### CSS
- .run-host 中性规则（margin/padding/border 全 0、outline none）；段落 box-sizing/overflow-wrap 两组规则补 `.editor-body .run-host > *`。
- 72ch 居中：三组媒体查询各把宿主本体纳入（`.editor-body > .run-host`、两组 `.editor-column > .run-host`）。等价论证：旧制下同一游程内各段落盒宽全等（同为 min(100%,72ch) 居中），宿主取同宽居中后段落填满宿主，段落盒与旧制逐项同值；宿主左右外侧的点击落点语义差（旧制落画布路由、宿主内落浏览器就近光标）登记为已知微差，归 S3 原生选区面一并判读。
- 段落 margin 折叠：宿主无边框/内距/外边距，首末段 margin 折叠穿透宿主与相邻兄弟折叠，与逐块时代段落作为直子的兄弟折叠同值（构造等价，探针未含几何量测项，装机目检时留意标题大 margin-top 段）。

## 三、三陷阱逐项处置（主线交代 1）

### 陷阱 1：collectSync 的 IME 延后判定——设计前提与代码不符（实证），按意图以宿主口径补齐
- 实证：设计稿 §1.4 称现行 collectSync 有 `data-ime-defer` 延后判定、靠 `document.activeElement === el`。全仓 grep（rust/tests/scripts）与本次复核一致：`ime-defer`/`ime_defer` 零命中（唯一命中是设计稿自身的提交），该判定**从未在代码中存在**。现行组字防护实况 = 全局 composing 标志门控 input 总线 + compositionend 对目标块重放 processInput（B-11）+ keyCode 229 守卫；collectSync 与 collectInputSyncMap 均无组字守卫——20s 定时/hidden/__mnSyncAll 的全量同步扫入组字中段落是逐块宿主时代就有的既存面。
- 处置（行为保持型硬化，非新行为）：compositionstart 时以选区锚点段记 composingBid（宿主口径：焦点恒在宿主，段落身份只能由组字起点段给出）；collectSync 与 collectInputSyncMap 跳过 composingBid 并记 Diag（`sync defer composing bid=`，mnNote 通道）；compositionend 清记。延后≠丢弃：compositionend 的 B-11 重放 + 随后的 inputSync/下一拍全量自然收（探针 §8 以 __mnSyncAll 返回值直断 map 缺组字段、compositionend 后中间态落模型两臂锁此语义，待补跑）。

### 陷阱 2：__mnFocus 改聚焦宿主再置 Range——已处置
__mnFocus 的 attempt 内 el.focus() 改 hostOf(el).focus()，其后文本游走置 Range 的逻辑以段落元素为作用域、原样不变；同口径平移其余五处聚焦调用（见落码账）。__mnFocusAtMount 的可编辑判据 el.isContentEditable 在宿主内段落继承为 true、原样成立。探针 §2 断言 __mnFocus 后 document.activeElement === 宿主且选区锚点在目标段内（待补跑）。

### 陷阱 3：focusin 不再逐段触发——活动段改 selectionchange 光标段跟踪器，已处置
- focusin 监听加宿主守卫：hostOf(el) !== el 的段落直接返回（自带宿主块 codeBlock/mdsrc/胶囊沿旧口径）；其活动段由新增 selectionchange 光标段跟踪器驱动：锚点段 bid 变化即发 focusBlock（与旧 focusin 同语义：活动段 = 光标所在段），同拍更新 lastFocusBid 与 focusUnit（拾起的「光标在本块」守卫随之保住）。跟踪器带焦点门：document.activeElement 必须是锚点段的宿主才跟踪（标题坞聚焦、点原子块后焦点落 body 等情形不误发）。
- 失焦侧：focusout 先走 editableOf（宿主下选区尚存时回落解析出光标段、旧体原样跑）；选区已撤（部分 WebKit blur 后选区即空）时以跟踪器记的 caretBid 补离焦段，blurBlock 与 S8 失焦回顶判定同体执行，并记 `focus host-focusout` 行；blur 后清 caretBid 防陈旧复用。
- Rust 侧 focusBlock/blurBlock 消费不变（幂等守卫在位，跟踪器与 focusin 对自带宿主块的双发无副作用）。

### 附：跨段编辑守卫（红线：K5 契约不变、只换驱动源）
宿主化新开的面：touch 手柄/键盘扩展可把原生选区跨段展开，直接击键会由浏览器原生改 DOM、与模型分叉（逐块时代被 CE 边界物理钳制、不存在此面）。处置：跟踪器同一监听内，原生选区非折叠且两端在不同段落（且非组字、非鼠标拖拽接管中、xsel 未激活）时，转既有 xsel（setXsel 读 nativeEnds 端点，guardSpan 的源码块钳制随之生效），记 `sel native-span->xsel` 行；其后编辑键走既有 xsel 分支 → replaceRange 落模型，op 契约与端点口径（bid+UTF-16 偏移）全不变。已知形态：转换后原生光标收拢锚点、高亮由 xsel 承担，与鼠标拖拽接管同形；手柄续拖会经历看门狗清 xsel 与跟踪器再转换的往复，终点收敛于手柄终位——原生跨段选区的完整体验归 S3/S4，本段只保数据面不分叉。探针 §4 两臂锁转换与落模型（待补跑）。

## 四、S1 两件浏览器边界行为的宿主下复核（主线交代 2）

结论先行（**探针实证已补跑，两件均成立**）：机制不依赖宿主边界，宿主内取位复核全过。

1. 元素后首空格 &nbsp; 化：机制在 core 涂装派生（inlines_to_editor_html_painted 在元素后首空格位写 &nbsp; 实体）+ 读回 fold_text 归一 U+00A0，两端均为段落 innerHTML 作用域的纯函数，与段落所处宿主无关；宿主化后 RunLine 的初始 HTML 与 __mnPaint 重涂仍走同一派生单点（S2 未触该路）。**实证（probe_run_host §6，宿主内非首段 rh-p4、同宿主前有 rh-p3）**：键入成胶囊后模型文本 =「末段文字#新签 后续」（普通空格）、全篇模型文本无 U+00A0 ✓。
2. 块尾元素尾零宽锚：锚由同一涂装派生在块尾元素后尾附、读回剥除，同样是段落作用域机制；宿主内新变量只有「块尾之后还有同宿主兄弟段」——锚是段落内容的一部分、不跨段。**实证（probe_run_host §5，宿主内非尾段 rh-p3、其后 rh-p4 同宿主）**：段落真末尾续打「 补」后模型 =「尾段 #结尾 补」、DOM 胶囊 span 文本恒「#结尾」未被吸入、后段 rh-p4 仍「末段文字」不串 ✓。

## 五、设计稿截断登记（请主线裁补）

设计稿 docs/reports/plan_web_editor_text_run_20261205.md 已提交文件本身截断：全文 85 行，止于 §2.2 第二个要点中途（「桥的既有按 bid 读」断句），其后字面写着截断标记；dc3fa1fa 与 HEAD 两处核对一致、工作区干净。故 §2.2 余部、§2.3、§2.4 细节与 §三 分阶段计划在仓内缺失。本段依据 = §2.1（游程划分，完整）+ §2.2 首要两点 + 主线任务书 restated 要点推进；§2.4 仅有 §2.1 内一句转述（DOM 侧映射单点 = hostOf/paragraphsOf），paragraphsOf 的指定消费方若在缺失段内，请主线补稿后于 S3 对账。

## 六、数据四维交代

- 实时性：段落内容同步链（input→inputSync 80ms 防抖→apply_sync_map→__mnPaint 重涂）全为段落作用域，宿主化未动；活动段切换由 selectionchange 事件驱动即时发 focusBlock，不靠轮询/重进。
- 准确性：段落初始 HTML 恒 use_hook 锁定、已挂载段落永不被重渲覆盖（RunLine 与 EditableDiv 同口径）；游程成员资格每渲染趟按当前 editing/active/para_kinds 真值重分，md 段失焦转预览的成员变化随渲染收敛；collectSync 段落口径与旧制逐项同（[data-bid] 逐元素 innerHTML）。
- 完整性：跨段原生编辑被守卫转 replaceRange，杜绝浏览器原生跨段改 DOM 造成的「一段被吞、模型留尸」分叉；组字延后是跳过当拍、组字结束后由重放与后续同步收齐，不丢字；flow_runs 退役经 grep 证零消费方后删除，无孤儿。
- 可靠性：新决策点全记行（sync defer / caret-track / native-span->xsel / host-focusout，mnNote→Diag 通道）；focusBlock/blurBlock 消费侧幂等，跟踪器与 focusin 双发不产生错序状态；探针 probe_run_host 八节覆盖结构/三陷阱/守卫/两边界/列表宿主（已落码登记 run_all，待补跑）。

## 七、验证账

本地先行（落码时）：editor.js `node --check` 通过；verify §79 python 断言块本地单跑 PASS。

tree 补跑（2026-12-05，用户 15:57 放行后；对象 = 58bcb0fb = S2 尖 72ea0537 + 字数笔 58bcb0fb；克隆 Moment-webrun-s2 经增量捆更新、tests/node_modules 软链主克隆）：

- **构建**：build.sh（MOMENT_SQLITE=1 生产口径）成功，dist ready（主 wasm 4,222,794 B）。S2 的 Rust 改动经编译器验证通过——原最大未验面消除。
- **verify_rustweb.sh 全量：ALL PASS**（含 §79 本段静态锁、§80 字数口径）。
- **cargo test -p moment-core：14 套件全 ok、0 failed**（与 S1 基线同数）。
- **probe_run_host（本段定向，八节）**：原样跑 26/28，两红均为 Diag 读数断言——「focus block rh-p2」「sync defer composing 记行」。定性（代码对读 + 变体复跑双证）：两行在 Rust 侧均实记（dispatch focusBlock 的 log_once「focus block {bid}」、diagNote 的「js note: sync defer composing bid=…」），功能断言同节全过（延后 map 缺组字段、重放落模型、跟踪器焦点落宿主锚点在位）；红因 = diag 落盘为 1000ms 去抖（diag.rs schedule_persist），探针在 +400ms/+500ms 读 localStorage，早于刷盘。把两处等待加长至 2500ms 的同体变体复跑（tree 临时件、跑后已删）：**PROBE PASS 28/28**。判**探针量测时序伪影、非产品缺陷**；探针等待修正登记 §八（与批六 probe_editor_bg_seam 判词伪影同族）。
- **回归探针**：probe_inline_paint ALL PASS（S1 无回归）；probe_tag_derive ALL PASS；probe_canvas_focus ALL PASS。
- **probe_bridge_input：4 断言红、同属存量 3 例 B-8（两断言）/B-12/D-1**——与 S1 收口时批六基线对照判定的同集同因（xsel/跨块方向键旧机制面，S3/S4 退役范围），非 S2 引入。
- **probe_drag_sort / probe_drag_pickup：探针侧不兼容、中断未完**——两探针的单元模型假设「.editor-body/.editor-column 直子 = 一单元一 bid」（bidsOf 每子只取首个 [data-bid]、unitEl 只认首个后代 bid），游程宿主下同一宿主含多段：drag_sort 初始全序因此漏收宿主内非首成员（tc03/tc04 段落、tc09 待办，均为游程成员型），后续 unitEl 对宿主内非首段返回 null、scrollUnitIntoView 在空句柄上 evaluate 崩溃中断（drag_pickup 同点崩溃、崩前 4 断言过）。产品侧块渲染与模型无恙（probe_run_host 结构/落模型全过、桥侧 unitOf/allUnits 已于 S2 更新）；崩点之后的拖拽交互断言**未验**，探针单元模型适配（按桥 allUnits 口径展开宿主）登记 §八、归 S3/S5。
- **smoke-rustweb-highlight：1 红**「word count matches original formula (114)」——归**字数口径改判笔 58bcb0fb**（用户裁定新计数集、验证对象尖含此笔），非 S2 引入；该冒烟期望仍按旧公式，属字数线消费方期望更新面（§80 静态锁与 core/ Web 单测已按新口径在字数线内验证）。

## 八、已知界与后续

- EditorBlock 的 heading/quote/todo/callout 分支在 S2 后经 RunSegView 不可达（成员恒入游程），本段保留为 Single 路径的兜底同形实现，退役与否归 S5 收口批在真机证明后裁（本段已查明零到达路径，删除推迟一段是为把「宿主迁移」与「删分支」两个变更面分开）。
- 72ch 宿主居中带来的宿主空白区点击落点微差（见落码账 CSS），归 S3 判读。
- 三笔探针债（§76 量错对象、probe_shortcuts 行数、probe_editor_bg_seam 判词）按任务书归 S5/收口批，本段未动。
- 导出快照路正文胶囊缺席归导出线，本段未越界。
- **新增探针债两笔（tree 补跑实证，归 S5/收口批）**：④ probe_run_host 两处 Diag 断言等待（400/500ms）短于 diag 落盘去抖 1000ms——等待改 ≥1.5s 或读前触发刷盘，同批修正；⑤ probe_drag_sort/probe_drag_pickup 探针单元模型未适配游程宿主（bidsOf/unitEl 只取首 bid）——按桥 allUnits 口径展开 .run-host 成员后复跑拖拽全断言（本段崩点后未验面在此清）。
- smoke-rustweb-highlight 字数期望（旧公式 114）随字数口径改判更新，归字数线/合流批消费方对账。

**本段验证已收口，停等主线放行 S3。**
