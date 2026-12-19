# 跨行选择跨空段根治（fix_selection_cross_empty_20261205）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

0.9.117 装机用户真手指实报：跨行选择已能用（可拖选、可复制），但**跨不了空行**——选区拖过空白段落（空段）时断住、扩不过去。基点 release/0.9.117 尖 d78c1ee4，分支 fix/selection-cross-empty-20261205，归 0.9.118。

## 本文目录

- 一、通读账
- 二、定因（proven）
- 三、根治落码
- 四、数据四维交代
- 五、断言（R51）
- 六、装机判读法（118 装机确认清单）
- 七、未检面与边界

## 一、通读账

**跨块选区全链**（原设计意图 / 状态流向 / 全部消费方）：

- **逐块 UITextView 架构**：编辑器每块一个 EditorTextView（MomentEditorText.swift 的 BlockTextView 承载），原生选区（selectedRange）是平台状态、被 UITextView 钳在宿主块内——这是全链的物理前提。
- **F-09 虚拟选区 xsel**（MomentXSel.swift 纯核心 + MomentXSelBridge.swift 状态机）：模型层选区（锚/焦 = 块 id + UTF-16 偏移），端点排序 XSelCore.ordered、源码块钳制 guardSpan、选区文本 selectedText（逐单元切片以 "\n\n" join，Web 同构）、段内分段 segmentRange。驱动面只有两条：**全选**（菜单/Cmd+A → selectAllXSel）与**键盘 Shift 扩展**（xselExtend，端点源 = xsel 或原生选区 + EditorTextView 的 xselFocusAtEnd 活动端推定）。纯核心文件头明载「触摸跨块拖选缓做（Web 触摸端亦无，两端等价）」——触摸相自 F-09 立项即不在实现面。
- **xsel 消费方**：复制/剪切/粘贴/全选（EditorTextView 的 copy/cut/paste/selectAll 覆写 + canPerformAction 放行）、replaceXSel 整段替换、段涂装（BlockTextView.refreshXSelHighlight 经 xselSegment 读段、属性层涂 T.xselHighlightUI）、原子行整行覆盖（xselRowCovered）、失效对账（Coordinator.textViewDidChangeSelection → noteXSelNativeSelection：原生选区展开或落点离锚即清 xsel；组字先收拢）、落点投递（placeXSelCaret 经 focusBlockId + pendingCaretOffset，既有焦点面）。
- **117 拖动相**（MomentEditorTextView.swift）：对文本视图自有识别器族（长按 + pan，排除自身滚动 pan）挂 target 观测（selRecognizerFired 只处理 began/终态，.changed 落 default 不消费），began 即锁祖先滚动（engageSelScrollLock），终态/失焦/离窗三面释放；否决裁决记行 EDIT sel veto、选区跨度记行 EDIT sel span（Coordinator noteSelSpan）、识别器清单 EDIT sel recog。**观测与锁滚都不触碰选区推进本身**——推进仍全权托付平台原生拖动。
- **空段（零长文本块）逐决策点普查**：xselUnits 收录一切 isText 块（空段在列、utf16Length=0）；guardSpan 对空段无特殊守卫（端点可落在空段 0 位）；segmentRange 对中间空单元回 (0,0)、端点空单元回 (0,0)；selectedText 对空单元产空串 part、join 后恰一个 "\n\n" 分隔（不多不少）；lineBoxes 对空文本视图回零行或一空行（hitOffset 在 end==start 时回 start=0）。**空段在模型层全链无截断点**——普查结论：截断不在任何空段守卫。

## 二、定因（proven）

三方证据同指一处：

1. **用户真手指 Diag**（2026-12-05 09:49–09:50，块 b-ea3b76d8）：6 次 pan 拖动，EDIT sel drag/lock on/off 齐全（117 锁滚正常工作），选区 loc=2 由 len=2 扩至 **len=241、lines=1-11 后反复钉死**（一次回缩 220 再回 241）。
2. **目标篇实读**（桥 notes_get，《随手记｜小暑前tttttttttyyytt》m-acd9ca46-129）：首块 b-ea3b76d8 为 243 字段落——2+241=243，**选区恰封顶于宿主块块尾**；其后块序为 133 字段、98 字段、46 字段、标签段、**空段、空段**、标签段、图块、空段。
3. **代码普查**（§一）：触摸拖动无任何跨块交接实现——手指拖过块尾时，原生选区落点由平台 closestPosition 钳在块尾偏移，xsel 无从立起，拖动相观测只记行与锁滚、不推进选区。

**定因**：截断点不是某个空段守卫，而是**触摸跨块交接这一机制本身从未实现**（F-09 定案缓做、117 只补观测与锁滚）。空段只是用户拖动路径上最先撞到的块界形态——即便路径上没有空段，选区同样会在第一个块界钉死（Diag 的 241 封顶发生在到达空段之前的首块块尾）。以「选区止于空段前」收口或给空段加特殊放行都是消费方补丁，禁。

## 三、根治落码

补实现 F-09 缓做的触摸相：**边缘交接**（新文件 MomentEditorSelDrag.swift，EditorModel 扩展 + SelDragSession 状态，守体量锁独立成册）。

- **接线**（MomentEditorTextView.swift）：selRecognizerFired 新增 .changed 支——窗口点（gr.location(in: nil)）+ 活动端推定（xselFocusAtEnd）转发模型面 selDragMoved；终态支在锁释放前调 selDragEnded 收口；didMoveToWindow 离窗支加 selDragAbort 兜底。观测/锁滚形态逐字不动。
- **交接状态机**（selDragMoved）：拖点未越出宿主块文本行盒（活动端一侧）→ 恒不介入，块内拖选仍走平台原生路径；越出 → 会话建立（固定端双值 fixedLo/fixedHi 取自当刻原生选区，Diag `EDIT sel xdrag engage`）。会话存续期焦点全由跨块命中测试（selDragHitTest）驱动：点落某单元纵向范围 → 该单元行盒 + hitOffset 取偏移（空单元恒落 0——**空段被透明跨越**）；点落空隙/原子行 → 按拖动方向取最近单元边界端（原子块不作端点，覆盖呈现走既有 xselRowCovered）。锚按焦点相对宿主块位置选固定端（之后取小端、之前取大端 = 跨锚换向；同块内按与双固定端关系定）。经 setXSel 单点立选（guardSpan 源码钳制与键盘面同口径）；锚/焦无变化不重立（防 .changed 高频发布风暴）。焦点迁移记行 `EDIT sel xdrag focus`（签名节流）、命中落空记 `EDIT sel xdrag nohit`。
- **终态收口**（selDragEnded）：span 仍跨块 → 保 xsel、宿主块原生选区同步直设收拢到锚点（手势已终、平台不再相争；不经 placeXSelCaret 焦点投递面——焦点块本就是宿主块、不许改动 focusBlockId）；span 已回到宿主块内 → 交还原生选区（清 xsel、原生选区复原为 span 本身），与纯块内拖选行为等价。记行 `EDIT sel xdrag end state=xsel|native`；离窗兜底记 `state=abort`（只清会话、xsel 保留待对账按既有口径判失效）。
- **对账暂停**（MomentXSelBridge.swift noteXSelNativeSelection 首行守卫）：会话存续期平台持续以宿主块内选区覆写 selectedRange，对账照常执行会把刚立起的 xsel 误清——暂停面与会话同生命周期（终态/离窗两面清除，不悬空），是本线与既有对账纪律的唯一交点、单点收口。
- **Diag 登记**（MomentDiagCoverage.swift editor 条目）：新文件入 files、锚 "EDIT sel xdrag" 入 anchors 与 decision，场景面沿用 editor_selection_crossline。
- **复制口径零新增**：xsel 在位后复制/剪切/菜单放行全走既有 F-09 面；空段在复制文本中的表现 = selectedText 既有逐单元 join（空单元贡献空串、恰一个分隔），本线未动一字。

## 四、数据四维交代

- **实时性**：交接由识别器 .changed 事件直接驱动（手势进行中逐点收敛），无轮询、无重进页面；焦点变化才发布 xsel（呈现经既有 @Published → updateUIView 涂段链同拍跟随）。
- **准确性**：span 端点全部来自当刻量测（宿主行盒出口判定 + 目标单元行盒命中），锚恒为交接时原生选区的固定端原值；终态原生选区收拢点与 xsel 锚逐值同位（F-09 不变量不破）。
- **完整性**：选区跨空段连续（segmentRange 对空单元回 (0,0) 在位段、非缺段）；复制文本与可见选区逐字一致由桥景 exact 断言锁（A 尾全字 + 空串 part + C 头，"\n\n" 恰两处分隔）；回拖交还原生选区不丢字（还原范围 = span 原值）。
- **可靠性**：会话生命周期有界（手势终态/离窗两面必清，暂停面不悬空）；命中落空有 nohit 决策行可审计；guardSpan 钳制后 xsel 不成立时会话保持跟踪态、后续点位继续裁决，不卡死；异常后对账恢复既有口径。

## 五、断言（R51）

- **桥景**（editor_selection_crossline 增六步，MomentBridgeScenariosXDrag.swift，组装单点 = 基础步 + xdrag 步 + 关编辑器步；子构造器改名避 B27-11 *Steps 普查口径）：.selGap 新夹具（A 长段—E1 空—C—E2 空—E3 空—D）+ 合成窗口点经**与识别器同一入口** selDragMoved 驱动。断言面：跨单空段 span 锚/焦、A 段尾分段、空段 (0,0) 分段、复制文本逐字 exact（负对照：不多分隔、不吞字）、焦点恰落空段零位且复制以单个分隔收尾、回拖终态交还原生选区逐值、跨连续两空段 span/双空段分段/复制逐字、终态保 xsel + 原生收拢锚点 + 三条 Diag 记行在环。grades 维持 gestureArbitration/touchFeel=unknown（程序化驱动不冒充真手指，真手指终判归装机，§六）。
- **静态组 [247] SD247-1..7**（verify_ios.d/11-g200-g217.sh）：交接本体四面 + Diag 四行、识别器三面转发、对账暂停守卫序（在 marked 支之前）、会话状态位、Diag 登记、桥景六步 + 负对照断言名 + .selGap 双登记、双 primary 接线。
- **计数改判（R51 血统）**：新增两文件（MomentEditorSelDrag.swift / MomentBridgeScenariosXDrag.swift）各增一 primary 遍——逐文件遍数基数 187→189（全计数族同批改判）、总遍数 189→191（MS218-8 注血统）、DT46-6 集合对账自洽（每遍输入集恒等目录集、每文件恰一 primary）；BSCENALL 与 I5 豁免册、DC181 文件认领同批登记。verify_ios_static.sh 全绿（STATIC ALL PASS，含 [247]）。

## 六、装机判读法（118 装机确认清单）

真手指在任意含空段的篇（如《随手记｜小暑前tttttttttyyytt》）执行：长按首段起选 → 向下拖过空段 → 抵次段松手 → 长按唤菜单复制 → 粘贴核对。期望 Diag 时序（diag_search "EDIT sel xdrag"）：

1. `EDIT sel drag … state=began` + `EDIT sel lock … on`（117 面照旧）；
2. 拖点越出首段行盒后 `EDIT sel xdrag engage <首块id> lo=<锚> hi=<端> end=1` 恰一行；
3. 拖动中 `EDIT sel xdrag focus <块id>@<偏移>` 随焦点迁移出现，焦点 id 依次经过空段（@0）抵次段；
4. 松手 `EDIT sel xdrag end state=xsel a=<首块>@<锚> f=<次块>@<偏移>`；
5. 复制文本 = 首段锚后全文 + 空行 + 次段焦点前文（空段恰贡献一个空行分隔，不多不少）；
6. 反向回拖到首段内松手 → `end state=native`、选区回到原生形态（无 xsel 残留）。

任一步缺失/错序即按对应行号回本线：无 engage = 出口判定未达（行盒量测面）；engage 后无 focus = 命中测试落空（同窗应有 nohit 行）；end 后复制不全 = selectedText/join 面（与桥景 exact 断言对位）。

## 七、未检面与边界

- **逐文件 primary 真编译未在本线跑**：本机 MemAvailable 约 400MiB，不足以安全跑整模块 swift-frontend 遍（红线：环境不足不硬跑）；已以签名对读兜底（lineBoxes/hitOffset/tvForBlock/setXSel/xselSegment/createFixture 全部调用点逐一对读真签名，BSCENALL/I5/DC181/DT46-6/SZ216 普查全绿侧证接线形态）。全量编译与冒烟归合流后统一树（组版线）在 tree 跑，本线不自跑全量（验证合并跑口径）。
- **桥景实跑未在本线跑**：桥景须装机后经桥驱动，归 118 组版装机判读（§六清单 + 固定包 editor_selection_crossline 景）；本线交付面 = 落码 + 静态全绿 + 合流门 PASS。
- **可达范围**：锁滚存续期页面不滚动，交接只能抵达当前可见块（与 117 锁滚口径一致的构造边界，非本线降级）；拖出可见区后继续扩展（边缘自动滚动）不在本线范围，如用户需要另立线。
- **列表项单元**：命中测试与 xselUnits 同口径（含顶层列表直属项），夹具未单列列表形态，判读归既有 xsel 单元口径。
