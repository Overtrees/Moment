# 游程呈现层合并根治线报告（fix_run_decor_todo_hashtag_20261205）

> 状态：证据层历史记录（本线收口时点快照）；现行口径以各主题现行文档为准。

基点：release/0.9.119 @ c1d1fb5e；分支 fix/run-decor-todo-hashtag-20261205（worktree ~/workspace/Moment-119fix）。
范围：0.9.119 装机实报四点——甲 hashtag 不成胶囊 + 输入延迟卡顿；乙 待办勾选图标首入丢失 + 已办不变灰；丙 拾起快照浮层空白椭圆 + 其下整块空白矩形；丁 标题胶囊「共 0 字」。用户令游程呈现层全普查、按红线根治。

## 一、通读账（先于落码，红线一.1）

通读文件（rust/apps/ios/app/，全量或相关段）：MomentEditorRunView.swift（updateUIView/reloadRun/签名/门/T2 刷新）、MomentEditorRunCoordinator.swift（921→948 行全量：didChange 链、repaint 两调用点、commit-form、lineIndex、长按否决链）、MomentEditorRunDecor.swift（RunLayoutDelegate/RunDecorFragment/HashtagPillLayoutFragment 全量）、MomentEditorHashtag.swift（全量）、MomentEditorInline.swift（build/repaint 全量）、MomentEditorRunLayout.swift（handleLayout/缘饰池/snapshot 全量）、MomentEditorRunMap.swift（RunStyle/RunFormation/RunMap）、MomentEditorRunRow.swift（快照浮层/捕获）、MomentEditorRunKeys.swift（IME 段）、MomentEditorText.swift + MomentEditorTextView.swift（单块面同名机制对照）、MomentEditorModelBlocks.swift（toggleTodoChecked）、MomentEditorModelHistory.swift（wordCount/pushHistory）、MomentLibraryTypes.swift（BlockState 发布面）、MomentTokens.swift（doneTextUI/LiftFrame）、MomentDiagCoverage.swift（editor 条目）、verify [248] 组与静态提取器。仓内文档：DEVELOPMENT.md（一.1/一.6/一.9/一.10/一.15/一.16、R23/R24/R26）、docs/WORKFLOW.md（§4.5 静态段口径、§8.3/§8.4 发布 E2E；本树 WORKFLOW 止于 §8.5、无 §8.6，以 §8.4 E2E 清单为准绳在判读清单中对位）、TESTING.md、DESIGN.md（拖拽/拾起规格）。用户截图（5BF6B128…BF4E3549）亲阅：首行待办蓝勾在位而文字纯黑无删除线、白色椭圆约 115×90pt 盖 1–2 行、其下全宽白色圆角矩形约 60pt 高、胶囊「13:52 · 共 0 字」。

原设计意图与状态流要点：① 游程 = 单 NSTextStorage + 单 UITextView（TextKit 2），段落即块、RunMap 段表为映射单点；派生（属性）由 InlineDerive.build 单点生产、repaint 为其收敛对账面；呈现分两层——属性层（TextKit 原生绘制）与定制片段层（RunDecorFragment：胶囊/面饰/列表标记/标题一底线，经 lm.delegate 工厂按片段类分发）。② 缘饰（todo 勾钮/callout 标题行）是 UIKit 子视图池，呈现只在布局面 layoutEdgeSubviews 复位，布局由 sig（宽 + 文本哈希）守卫。③ 勾选翻转的呈现旧路只有一条：BlockState @Published → （RunRow 只观察 EditorModel、不观察单个 BlockState）→ 望 SwiftUI 重演算 → updateUIView 签名门 → 整游程重建；单块面 BlockRow 则以 @ObservedObject block 自刷（两面形态不对称）。④ 拾起快照：RunRow 的 .onChange(of: draggingId) → coordinator.snapshot() 捕获 → SwiftUI 浮层 Image + 原位白覆盖。

## 二、普查分类（呈现项 × 三段：属性在 → 画得出 → 首帧即画）

| 呈现项 | 生产/绘制路 | 分类 |
|---|---|---|
| 粗/斜/行内代码/下划线/删除线/链接/上下标/公式 attachment/==高亮底色== | InlineDerive 属性派生 → TextKit 原生绘制 | 构造上首帧即画（属性层、无定制绘制依赖） |
| hashtag 胶囊 | .momentHashtag 属性 + HashtagPillLayoutFragment.drawPills 定制绘制 | **不画**（用户 proven）；绘制链此前零 Diag 记行 |
| quote/callout 面饰、列表序号/符号、标题一底线 | RunDecorFragment.drawDecor 定制绘制（与胶囊同工厂） | 装机未验、同工厂依赖——与胶囊同列嫌疑面 |
| todo 缘饰钮（图标/勾选色） | UIKit 子视图池，呈现复位只在布局面（sig 不含勾选态） | **靠重入/布局事件才画**（乙 proven 形态） |
| 已办灰字/删除线 | InlineDerive 属性（doneTextUI + 删除线），生产在 build；活刷新路缺失 | 属性生产在、**呈现不刷新**（乙 proven） |
| 拾起快照浮层 | snapshot() 捕获 + Image 浮层 | 捕获原语不可靠 + 浮层无 resizable（丙，见定因） |
| 代码块/MD 预览 | 单块面 BlockRow（不在游程片段链） | 不在本线故障面 |

## 三、定因（分级，R26）

### 丁（字数 0）——proven 按规格正确、非缺陷，不落码

EditorModel.wordCount（MomentEditorModelHistory.swift:495-511）只计顶层 paragraph 块文本，与 Web/原版 orig_char_count 同源口径（audit_perf_data_20261130 F7 A-2 已登记：todo/标题不计）。该篇全为 todo → 0 为口径内真值。**裁决点上呈主线**：若产品要计入 todo，须双端同改口径，不在本线单方变更。

### 乙（勾选）——proven 机制三点 + 断链落点 unknown

1. **proven**：缘饰钮呈现复位只存在于 layoutEdgeSubviews ← handleLayout，其 sig = 宽 + 文本哈希；纯勾选变更（文本/宽不变）永不命中 ⇒ 图标呈现无刷新路（首入丢失的同族面：首帧若池/帧未落定，无任何后续复位点）。
2. **proven 隐患**：RunTextView.updateUIView 在重载门判定**之前**无条件消费签名（coord.lastSignature = sig 先行赋值）；门被组字（markedTextRange）或持焦挡下的一轮，变更被永久吞掉——此后 sigChanged 恒假、整游程重建永不再触发，呈现冻结至下次文本变更。勾选翻转的唯一重建路正经此门。
3. **proven**：已办灰只有 InlineDerive.build 一条生产路、无活刷新路；RunRow 不观察单个 BlockState（与单块面 @ObservedObject 自刷不对称）。
4. 截图坐实 checked=true ∧ 黑字 ∧ 无删除线 ⇒ 显示串未含 done 属性；三点中具体哪一点在本机命中 = **unknown**（旧面零记行、无从对账）——本线以直达刷新 + toggle/present 时序记行收口，装机判读定链。

### 甲（hashtag）——proven 代码故障三点 + 胶囊不画落点 unknown（仪器已备）

1. **proven**：InlineDerive.repaint 旧形态把 hashtag 与 ==高亮合并记账——仅高亮变化也返回现行标记数冒充 derive 行，可打出 n=0 而 hashtag 零变化；桥侧所见「n 在 1→0→1 反复」至少部分由此记账伪影构成，derive 行旧形态不可判读。
2. **proven**：HashtagPillPaint.refresh(range:) 内部仍走全存储 markedRanges 枚举、每键一次（didChangeSelection 亦触发）——O（全文标记数）/键。
3. **proven**：RunCoordinator.lineIndex 每键对整文档 ensureLayout + 全枚举——块时代 O（块）、游程化后 O（整游程），为卡顿的代码级放大面。
4. 胶囊不画：用户 proven 不画；绘制链（工厂 → 片段 → drawPills → enumerateTextSegments）全程无 Diag 决策记行（proven 覆盖缺口）。首要嫌疑 **inferred**：TextKit 2 承载下片段工厂未被实际调用（118 单块面与 119 游程同装法、两代胶囊均未装机验过；quote/callout 面饰等同工厂面用户亦未验）。drawPills 内部故障未排除。本线补工厂/绘制记行作判读仪器，判读清单给二分裁决树；不在未 proven 前改绘制机制（红线：定因未 proven 不落码）。

### 丙（拾起快照）——proven 机制不可靠 + 像素成因 unknown

- **proven**：snapshot() 用 UIGraphicsImageRenderer(bounds: 非零原点 rect) + 手工 translateBy（渲染器 bounds 原点约定与手工平移叠加、捕获域不可证）+ tv.layer.render(in:) 截 TextKit 2 画布（覆盖无保证）；浮层 Image 无 .resizable()（图固有尺寸与 snapBox 帧脱钩）；捕获由 .onChange 驱动、全程无记行。白色椭圆的像素形态成因 **unknown**（已排除 LiftFrame：todo 面半径 0 → 框半径恒 4 非椭圆）；其下空白矩形与原位覆盖（white RoundedRectangle 依赖 snapFor 命中）同链——快照/段盒任一未命中即整链不出且无记行。

## 四、落码账（10 文件，+517/−38）

机制性根治（非消费方补丁；旧形态整段替换、grep 零残留由 [249] 负对照锁）：

1. **勾选呈现直达刷新**（RunLayout.swift 新增 refreshTodoPresentation；ModelBlocks.swift toggleTodoChecked 翻转后记行 `EDIT todo toggle` 并路由 tvForBlock → runCoordinator 直达）：段派生串按当前 checked 经 InlineDerive 单点重派生，属性层拼回活存储（清 displayKeys 11 键全集 + 逐段 setAttributes；文本零触 ⇒ 不触发 didChange、段长/RunMap/光标零扰），缘饰钮同点复位；逐次记行 `EDIT todo present … spliced/btn/why`。
2. **重载门签名不预消费**（RunView.swift）：签名只在「重建已落」或「内容核对无异」两态消费；被挡轮记 `EDIT run reload-skip why=composing|focus`（同因去重）、签名留待下轮收敛；textViewDidEndEditing 在 reloadRun 后补签名落账（防失焦重建后旧签名残留致次轮误判）。
3. **缘饰呈现与量测分离**（RunLayout.swift refreshEdgePresentations + RunView 每轮调用）：池内既有钮/标题行呈现按模型当前值复位，帧定位仍归布局面；段帧空而成员非空时 RunView 直调 handleLayout 自愈（其 sig 守卫帧空自放行）；handleLayout 补记行 first/empty/recover（首帧 frames+todos、空帧 warn、恢复行）。
4. **派生分账**（Inline.swift）：repaint 改返 RepaintResult { pills: Int?, highlight: Bool, changed }，hashtag 与高亮分账、高亮绝不冒充 pills；RunCoordinator 两调用点与 RunView T2 按 .pills 记行、.changed 决定 typingAttributes 复位。旧合并返回整段退役。
5. **标记枚举范围化**（Hashtag.swift）：新增 markedRanges(in:range:) 范围版（分段枚举 + range.intersection 裁剪、偏移归一）；refresh(range:) 的扩界扫描与 have 对账全量改用之，函数体内全存储枚举零残留。
6. **选区行序增量枚举**（RunCoordinator.lineIndex）：去除每键整文档 ensureLayout 预热与 .ensuresLayout 选项，改用命中即停的增量枚举（enumerateTextLayoutFragments from 文档起点——与本文件既有 caretRect 同式）。
7. **快照捕获换原语**（RunLayout.swift snapshot）：零原点 UIGraphicsImageRenderer(size:format:) + 显式 scale（window screen 优先）+ drawHierarchy(in:afterScreenUpdates:)（系统屏幕快照同路、含文本画布与缘饰子视图）；旧 bounds 渲染器 + layer.render 组合整段删除。RunRow 浮层 Image 加 .resizable()（呈现尺寸单点归 snapBox）；捕获记行 `EDIT drag snap … ok=1 box/img 双尺寸`、成员在而无快照记 ok=0。
8. **绘制链判读仪器**（RunDecor.swift/Hashtag.swift）：工厂首调记行 `EDIT run frag factory=run|single`、drawDecor 首绘 `EDIT run decor draw segs=`、drawPills 首绘 `EDIT hashtag pilldraw marks=`（皆 logOnce 去噪、决策点形态）。
9. **Diag 覆盖登记**（MomentDiagCoverage.swift editor 条目）：anchors +8、decision +3、decisionNote 补游程呈现链判读法与桥检测路径（scenario:hashtag_pill_roundtrip + diag: 锚）。

## 五、断言账（R51：同批新增、入门禁、带负对照）

verify_ios.d/11-g200-g217.sh 新增 **[249] RD249-1..9**（静态段，python 源码机制断言）：勾选记行+直达路由+刷新本体三点在位；**负对照**——门前无条件签名赋值形态缺席、repaint 旧合并回退表达式 `pills ?? HashtagPillPaint` 缺席、refresh(range:) 体内全存储 markedRanges 调用缺席（函数体切片核）、RunCoordinator 内 `ensureLayout(for: lm.documentRange)` 缺席、旧 bounds 渲染器与 layer.render 调用形态缺席；缘饰呈现分离与自愈调用在位；布局三行在位；派生分账结构在位；范围版定义在位；快照新原语 + resizable 在位；新锚 dcov 登记与发射点双向在位。

本机验证：`verify_ios_static.sh` **STATIC ALL PASS**（含 [249]、[181] 覆盖普查、[211] DD211、[248]）；9 个改动 Swift 文件以构建同款参数（swift-frontend、COMMON 全参）**逐个 primary 真编译零 error**（R23 收官口径；本机工具链 ~/ios-native Swift 6.4.2 / SDK 27.2）。体量锁 [216]：RunCoordinator 948 行、RunLayout 650 行，均在 1000 内。

静态锁不住的面（绘制是否真达、捕获像素、首帧时序）按判读清单归装机 Diag 时序对账 + 桥景 hashtag_pill_roundtrip 全 8 步（归主线组版后）。

## 六、数据四维（红线第 7 条）

- **实时性**：勾选呈现由状态变更单点直达刷新（事件驱动、同拍落位），不依赖 SwiftUI 重演算/布局 sig/TTL；缘饰呈现每轮 updateUIView 复位；被挡的重载以签名留存 + 失焦发布收敛（有界：下一次重演算必达）。
- **准确性**：呈现 = InlineDerive 单点按当前 checked 的全量重派生（清键全集 + 逐段写回、无旧键残段）；快照呈现尺寸单点归 snapBox、捕获内容走系统快照原语；derive 记行分账后 n 只表 hashtag 真值。
- **完整性**：属性拼回文本零触（段长校验相等才拼、不等记 spliced=0 不硬写）；退役形态（旧 repaint 返回、旧快照原语、全量枚举）grep/断言零残留；字数口径未动（双端一致不破）。
- **可靠性**：组字期（markedTextRange）直达刷新与重载双双守卫跳过并记行；段帧空自愈有 handleLayout sig 守卫兜底不死循环；每决策点 Diag 有账（toggle/present/reload-skip/layout 三行/frag/pilldraw/decor draw/snap），失败形态（why=noview、spliced=0、ok=0）皆可读。

## 七、装机判读清单（组版后逐项对账，静态绿不作收口）

1. **乙链**：编辑页点勾/取消 → Diag 须见 `EDIT todo toggle <id> checked=<v>` 紧跟 `EDIT todo present <id> checked=<v> spliced=1 btn=1`；画面已办行即时变灰 + 删除线、图标翻转。present 缺失 → 查该块是否单块面（BlockRow 自刷、属预期无行）；spliced=0 → 段长漂移、归派生面续查；why=noview → 视图未装配时序面。
2. **乙首入**：冷启首入编辑页 → `EDIT run layout first frames=<n> todos=<m>`（m = 待办数）须在首显前到达且 todo 图标首帧在位；若见 `EDIT run layout empty` 须紧跟 `recover`、且图标随之出现（自愈收敛）；empty 无 recover = 布局面断链续查。
3. **甲链（胶囊二分裁决）**：输入 #标签 + 空格 → 先看 `EDIT run frag factory=run`：**无此行** = 工厂未被调用（inferred 首要嫌疑坐实）→ 下一线改判片段承载机制（勿在本线结论外续补）；**有行**再看 `EDIT hashtag pilldraw marks=<n>`：无行 = 片段未达绘制；有行而画面无胶囊 = drawPills 内部绘制/帧面续查。同步看 `EDIT run decor draw`（quote/callout/列表标记/标题一底线同工厂面一并目检）。
4. **甲卡顿**：连续键入时 `EDIT hashtag derive` 的 n 应单调收敛、无 1→0→1 振荡（分账后 n 为真值）；主观延迟应随行序增量枚举 + 范围枚举消除 O（全文）/键而解；若仍卡，抓 Diag 中 derive 行密度对账续查。
5. **丙链**：长按拾起 → `EDIT drag snap <id> ok=1 box=<w>x<h> img=<w>x<h>` 两尺寸须相等、浮层内容 = 被拾段实文（非空白）；ok=0 = 段盒未量到、归布局面；浮层仍空白而 ok=1 且尺寸齐 → drawHierarchy 捕获内容面续查（下一线候选：捕获时机改拾起确认拍后）。
6. **桥景**：hashtag_pill_roundtrip 全 8 步 + editor_selection_crossline 在新版重跑（归主线）；UITest 面景六件并入同批判读。
7. **丁**：字数 0 按口径正确、不作缺陷判读；若主线裁决改口径（计入 todo），另立双端同改线。

## 八、未定与移交

- 胶囊不画的落点（工厂未调 / 片段未绘 / 绘制内部）待判读清单第 3 项二分后定级；本线只落仪器与已 proven 的三处代码故障，未动绘制机制本身。
- 白色椭圆像素成因 unknown；捕获原语已换、记行已备，装机复现时以 snap 行对账续定。
- 本线不合流、不推送、不组版（归主线）；桥在用户机上，本线未跑桥景。
