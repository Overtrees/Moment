# 123 线报告：0.9.122 装机判读四件未结项——代码层定因 + 根治落码

> 状态：证据层历史记录（修复账）· 适用端 iOS · 最近核对 2026-12-05
> 结论状态：历史证据

分支 `fix/native-123-verdicts-20261205`（基点 `origin/release/0.9.122 @ 29c32c62`，worktree `~/workspace/Moment-123`）。
提交：`8589e196`（件 2）/ `7bee79dd`（件 4）/ `108119b7`（件 3）/ `30de2abe`（件 1）/ `cfc8517c`（编译拦截修复）/ `2ae8eed1`（断言随行批）。
用户判读：2026-12-05 21:35 装机四件未结 + 21:47/21:50 件 1 两次补充终裁（去外层长胶囊、控件自身小胶囊保留）。

## 一、通读账（落码前通读面与原设计意图）

- **编辑页工具栏全链**：`MomentEditorMenus.swift`（EditorView 的 `mdBarLayer` 浮条：内容 = 选区态 SlashCmds 套用项 / 无选区态样式钮入口③ `openSlashBrowse`，停靠靠 `ui.kbPad` 派生几何 + `settleKbPad` 80ms 去抖，面 = 外层长胶囊 `.regularMaterial` + 圆角 16）、`MomentEditorHeader.swift`（`moreCapsule`：••• 圆钮在键盘可见且无抑制面时向下延展成竖向胶囊、内嵌完成 ✓，2026-11-27 规格；`finishEditing()` 本体 + 桥面 `editor.doneCapsule` 注册）、`MomentEditorViewContent.swift`（正文底距消费 kbPad）、两正文文本视图宿主（`MomentEditorText.swift` 单块面 / `MomentEditorRunView.swift` 游程面，皆 UIKit UITextView 宿主）。原意图：MD 条与完成钮都做成浮动呈现以避开键盘动画耦合，代价是停靠靠自算几何。
- **hashtag 呈现全链**：正文两面（游程 `MomentEditorRunView/RunCoordinator/Inline` 与单块 `MomentEditorText/TextCoordinator`）共用涂装单点 `MomentEditorHashtag.swift` 的 `HashtagPillPaint`（标记 `.momentHashtag` + accent 前景 + 首字 `#` 透明抑制 + kern 补进宽）与片段绘制 `HashtagPillLayoutFragment.drawPills`（定制 NSTextLayoutFragment 子类绘胶囊底/边）；卡面为独立 SwiftUI 路径（`MomentHomeGrid.swift` 的 `.glass-tag`），不经此文件。原意图（122）：正文胶囊化且去 `#` 字形、卡面同形态。
- **拾起全链**：`MomentDrag.swift` 的 `DragPressEngine`（长按 480ms/10px 仲裁、Row.onPickup 闭包）、`MomentEditorBlockRowDrag.swift`（`dragPickupCore` 拾起收敛/让位/落位、`convergeSelectionOnPickup` 焦收敛、快照捕获）、`MomentEditorRunRow.swift`（游程段浮层呈现）、`MomentEditorRunCoordinator.swift`（`snapshot` 片段直绘捕获）、Web 规格源 `rust/apps/web/src/editor/js/（W1 六拆，时为 editor.js）`（LIFT_INSET=4、`liftScaleFor=max((dim−8)/dim, 0.9)`、liftComp 抓握补偿）与 tokens.css（`--motion-pop: 220ms`）。原意图：拾起呈现与 Web 逐项等值（122 已结「拾起不盖字」）。
- **待办行布局全链**：游程面 `MomentEditorRunLayout.swift`（`layoutEdgeSubviews` 定位勾选钮、F-4 现行锚 = `computeSegmentFrames` 的段帧中心）、`MomentEditorRunCoordinator.swift`（`computeSegmentFrames` 量测：段内全部行 typographicBounds 并集）、`Marks.rhythmStyle`（lineHeightMultiple 1.75）；旁面普查：单块面 BlockRow HStack.center + 文本视图内距 2/2、MD 渲染态 MdBlockViews HStack.top + f15 方框。
- **断言/构建体系**：`verify_ios.sh` + `verify_ios.d/01–11` 分段（EVIEWALL 等合读面、遍数基线、DT46/DC181 普查）、`build-app2.d/01–10` 分遍构建（每文件恰一 primary 遍、全遍输入集 = 全文件集）、`MomentDiagCoverage.swift` 覆盖清单（文件/锚/判读键双向对账）。

## 二、件 1 · 工具栏上键盘（整替附件条）

### 代码层故障清单

| # | 结论 | 级别 | 证据 |
|---|---|---|---|
| 1-1 | 顶部浮条是双面双机制：MD 条 = SwiftUI 浮条靠 `ui.kbPad` 派生几何停靠（`MomentEditorMenus.swift` 的 `mdBarLayer` + `settleKbPad` 去抖）；✓ 在 `MomentEditorHeader.swift` 的 `moreCapsule` 竖向展开胶囊内。两者都不走系统键盘停靠 | proven | 代码通读 + 用户截图（浮条落屏幕顶部压页眉） |
| 1-2 | 浮条落顶部的子因（ZStack 提议尺寸 vs 第三方键盘 kbPad 值不一致）未二分 | inferred | 机制整体退役后无判读价值，不再深挖（记账） |

### 落码（整替，非补丁）

- 新建 `MomentEditorAccessory.swift`：`MdAccessoryBar`（旧 mdBarLayer 内容逐项迁位：SlashCmds 套用项、样式钮入口③，各自 `glassControl` 小胶囊**保留**——用户 21:50 终裁；摘外层长胶囊 `.background(.regularMaterial, in: RoundedRectangle(16))` 与全部 kbPad 停靠，条面改直角 `.background(.regularMaterial)` 满宽素条——21:47 裁定；完成 ✓ 迁入条尾 = 裸 `CheckmarkGlyph` + 46×46 命中域 → `EditorModel.finishEditingSession()`；斜杠面板在位时条内容让位、只余完成勾，完成出口恒达）、`AccessoryHostView`（UIHostingController + `sizingOptions=[.intrinsicContentSize]`，LangStore/FontHub 观察显式注入——本宿主不在 App SwiftUI 环境链内）、`EditorAccessory.install(into:editor:)`（Diag `EDIT accessory install` logOnce、持焦时 reloadInputViews）。
- 安装点：`MomentEditorRunView.swift` 与 `MomentEditorText.swift` 的 makeUIView 各一（正文两面同位）。
- `EditorModel.finishEditingSession()` = 完成单点（Diag 完成行逐字沿用 + `revokePendingFocusRequest(via:"done")` 先撤销后辞焦 + `exitCardEdit(via:"done")`，与旧 Header 本体逐项等价、FR191-2 行序锁续守）。
- Header：`moreCapsule` → `moreMenuButton` 纯 46×46 ••• 圆钮（914 行）；桥面 `editor.doneCapsule` 注册保留（同 id、state/action 语义不变、桥景与覆盖清单零改动）；`doneExpanded` 派生保留（语义改判 = 完成可达态 + 桥面状态单源，注释已注）。
- Menus：`mdBarLayer` 整段删除（780→668 行）；kbPad 本体不动（正文底距仍消费）。
- 迁位中被静态门拦截并当场修的三件（皆源码侧真问题、非锁误报）：附件条自带 f13/f15 `@ScaledMetric` 喂点（迁位前借宿主 EditorView 声明、独立成文后必须自带，DT46-7 逐名守恒增员）、LangStore 观察（IL197 病类本体）、完成勾命中方 46×46（IPAD39-8 八处守恒，条纵距 6→3 使条总高与迁位前同值 52）。

### 已知后果（待用户一词）

附件条只随**正文**文本视图的键盘出现；标题字段（TitleTextField）会话无可见 ✓——出口 = 点正文移焦（既有标题失焦提交链）+ 桥面 done 动作（不变）。done-only 标题附件变体未做，待用户裁。

## 三、件 2 · 正文 hashtag 改回蓝字形（卡面保留胶囊）

### 代码层故障清单

| # | 结论 | 级别 | 证据 |
|---|---|---|---|
| 2-1 | 正文胶囊呈现的全部构件都在涂装/绘制单点：`HashtagPillPaint`（`suppressHashGlyph` 首字透明 + kern 补进宽 + accent 前景）与 `HashtagPillLayoutFragment.drawPills`（底/边绘制）同供正文两面；卡面 `.glass-tag` 是独立 SwiftUI 路径、本就不经此文件——按面分流点天然存在、无须消费方谓词 | proven | `MomentEditorHashtag.swift` / `MomentHomeGrid.swift` 通读 + 消费方普查 |
| 2-2 | 色令牌 `T.glassLabelAccentUI` 为动态色、实例 isEqual 不可靠 → `.momentHashtag` 标记保留作段记账（桥景/派生账依赖） | proven | 令牌定义面通读 |

### 落码

- `HashtagPillPaint` → `HashtagTagPaint`：涂装 = 全段（含 `#`）前景 accent；删 suppress/restore/reassert/hashAdvance 四函数与全部调用；片段类/委托/install 整段删除（grep 零残留）；`RunDecorFragment` 改直继 `NSTextLayoutFragment`；派生链 `pills`→`tags`、`formPills`→`formTags` 全链改名；Diag 刷新行改 `EDIT hashtag tags`；文件 536→276 行。卡面、导出 PDF 面（异线）不动。
- 桥景 `hashtag_pill_roundtrip`（id 沿用）期望改判：步 3 → `tag_color_formed`（段首 `#` 位与段尾前景经 traitCollection 解析后 == accent）+ `tag_no_fill_attr`（段上无 background 属性）；步 4 像素判读整替 → `tag_blue_ink_present`（蓝通道主导采样点 ≥3）+ `tag_fill_absent`（填充占比 <45%）；余步断言名 pill→tag、机制不变。
- 数据面：标记/前景仍是显示层属性，Marks.runs 回读不消费、存储文本逐字不动（模型仍存 `#文字`）；完成态待办的标签随 done 全串灰字覆写变灰（与胶囊时代文字部分同序同值）。

## 四、件 3 · 拾起打磨三件

### 规格对账（先对账、只调有差异的）

长按 480ms/10px、让位 timingCurve 0.26、落位 spring 0.26/0.82 与 Web 规格逐值一致——**不动**。差异只有三件本体：

### 3a 拾起误弹键盘

| # | 结论 | 级别 | 证据 |
|---|---|---|---|
| 3a-1 | 键盘收起态长按正文段：按压自身令游程 UITextView 落焦开会话（`textViewDidBeginEditing` 置 editingBlockId），480ms 后 `convergeSelectionOnPickup` 命中游程豁免支（他段会话保护）无条件不辞焦 → 键盘随拾起弹起。病根 = 收敛分诊不区分「会话是本次按压自创」与「先存会话」 | proven | 收敛链通读（RunCoordinator/TextCoordinator 落焦写点、ModelNav 收敛支、DragPressEngine 时序） |

落码 = **会话起点盖戳机制**（非消费方谓词）：`EditorModel.focusSessionBeganAt` + `noteFocusSessionBegan(_:)` 单点；盖戳写点 = 两协调器 DidBeginEditing、ModelMd 两入口、ModelSlash forge（普查后仅 RunCoordinator 选区跟踪一处直写残留、刻意不盖戳 = 会话延续）；`DragPressEngine.Row.onPickup` 改携 `(CGPoint, CFAbsoluteTime)`（引擎 shouldReceive 既存 pressStart 透传）；converge 新支：游程面 ∧ 持焦 ∧ pressStart 非空 ∧ 同块 ∧ `focusSessionBeganAt >= pressStart` → 辞焦 + Diag `DRAG converge kb-suppress`。落点不恢复（自创会话无先存态；先存会话从未被辞——行为等价边界在分诊条件内）。

### 3b 拾起框内文本变矮

| # | 结论 | 级别 | 证据 |
|---|---|---|---|
| 3b-1 | 捕获本身保真（片段直绘 + 屏幕 scale + 墨量断言在位）；失真在呈现：`MomentEditorRunRow.swift` 浮层双轴 `scaleEffect(x: liftScale(宽≈0.977), y: liftScale(高钳 0.9))` 令位图字形相对压扁 ≈8% | proven | RunRow 呈现段通读 + Web 规格（缩放为等比语义） |

落码：整替为单因子等比 `rowState.snapScale = DragLift.scale(for: snapBox.height)`。

### 3c 手感/过渡/灵敏度

两差异：① RunRow 快照缩放旧无过渡 → `RunRowState.snapScale`（@Published，捕获置 1、同轮 async 置目标，spring 0.22/0.8 与 BlockRow M19 同参）；② 无抓握补偿 → `EditorModel.dragLiftComp`（@Published），`computeLiftComp` 在 dragPickupCore 单点算（comp=(抓握点−帧心)×(1−scale) 双轴，两面几何各自单点取材），消费 = BlockRow/RunRow 浮层 offset，落位 settle 起点折入 compY，清零点 = clearDragState + commitDrag 两出口。公式收敛：`DragLift.scale` 单点入 `MomentDrag.swift`（dim≤0 回退 0.97），BlockRowDrag 转发、RunRow 本地副本删除（UITestProbes 的同式副本为量测期望面、保留）。

## 五、件 4 · 待办对齐（锚点口径整替）

### 代码层故障清单

| # | 结论 | 级别 | 证据 |
|---|---|---|---|
| 4-1 | F-4 现行锚 = 段内全部行 typographicBounds 并集的 midY：多行段指向全段中间行；单行段 bounds 含 lineHeightMultiple 1.75 的行距分配，bounds 中心 ≠ 字形中心——量测对象本身错，锚再准也偏（用户截图：文本相对钮下移） | proven | `computeSegmentFrames` / `layoutEdgeSubviews` / `Marks.rhythmStyle` 通读 + 截图 |
| 4-2 | 单块面（HStack.center + 内距 2/2 对称）同类问题 | inferred | 无装机证据、未动（记账） |
| 4-3 | MD 渲染态待办行（HStack.top + f15 方框）为异形、非本件对象 | proven | MdBlockViews 通读 |

### 落码

`computeSegmentFrames` 同遍量测 `segmentFirstLineCenters`：首行字形中心 = frag.layoutFragmentFrame.origin.y + textContainerInset.top + line.glyphOrigin.y − (font.ascender + font.descender)/2（字体取段首字）；`layoutEdgeSubviews` 锚改消费此值，未量到回落段帧中点 → 段盒中心；首达帧每钮记一行 `EDIT run todo anchor id= glyph= btn= segmid=` 三值对照（装机判读面，目标 |btn−glyph| ≤1pt）。**glyphOrigin 坐标系语义是本件唯一真机验证点**——Diag 锚行即判读依据，装机后主线据此对账（若 glyph 值系统性偏移，坐标系定因在此行直接可读）。

## 六、数据四维交代

- **实时性**：四件皆呈现/交互层，无数据写入路径变更；附件条/蓝字涂装/拾起呈现/待办锚均由既有状态发布即时驱动（附件条随键盘系统停靠、涂装随 present 单点、锚随布局同遍量测），无 TTL/重进依赖新增。
- **准确性**：呈现认当前真值——hashtag 前景 = accent 令牌直读、待办锚 = 同遍首行字形量测（非缓存段帧）、拾起缩放 = DragLift 单点公式（副本清零）；`focusSessionBeganAt` 为会话世代戳，分诊只认本压盖戳。
- **完整性**：存储零变更（hashtag 模型/存储仍 `#文字` 逐字、Marks.runs 回读不消费显示属性）；工具栏功能逐项迁位不丢（套用项/样式钮/完成三件全在，桥面 done 注册保留）；退役面 grep 零残留（mdBarLayer/胶囊绘制/抑制四函数/双轴缩放旧形）。
- **可靠性**：分诊条件全合取 + pressStart 为空（桥直调）回落旧行为；锚未量到有确定性回落链（段帧中点 → 段盒中心）；新 Diag 决策行三件（`EDIT accessory install` / `DRAG converge kb-suppress` / `EDIT run todo anchor`）+ 覆盖清单登记（DC181 双向对账绿），失败/非事件可审计。

## 七、断言处置账（R51）

**新锁**：[253] KB253-1..5（附件条承载/素条形态/完成单点/会话盖戳分诊/缩放单点+等比+补偿）；KB253 与 [236]/RD251-4 分账（蓝字与字形锚在彼、本组锁其余三件）。

**改判（注血统）**：
- [236] HT236 整组：组题与 HT236-2/5/6/8 改判蓝字形（涂装单点更名、片段绘制退役负对照、抑制四函数零残留、桥景四新断言名）；[245c] HT245-7 触发单点更名跟随；HT245-9/12 景步名 pill→tag。
- [249] RD249-5/6/9、[250] RD250-2、[251] RD251-2/3/4：派生面改名（tags/formTags）、片段工厂退役负对照、RD251-4 待办锚改判字形中心（glyphOrigin + ascender/descender + 锚记行）。
- [29] F29 组：F29-1 胶囊单容器 → ••• 纯圆钮 + 附件条承载；F29-3 附件零出现（旧反面口径）→ 安装单点恰一；F29-4 勾描边使用点改指附件条段；F29-6 胶囊动效锚退役、Diag 两行/辞焦单路保留；FR191-2 取段改指 finishEditingSession（行序判据不变）。
- 构建入册基线：逐文件遍数 197→198（全分段 grep -c 同步改判）、MS218-8 总遍数 199→200、SR-5 行计点 198、GH219-1 198——血统注记落 MS218-8 沿革链与 SR-5 基数沿革（新文件入册增一 primary 遍的既定模式）。
- DT46-6 want_obs 增 MdAccessoryBar（观察恰一）；DT46-7 want_sm 增 MdAccessoryBar:2、want_tot EVIEWALL 31→33。
- EVIEWALL 合读面尾接 MomentEditorAccessory.swift（旧序锚不受扰，verify_ios.sh 处注记）；IPAD39-8 八处守恒不变（完成勾命中方随迁位保形）。
- DiagCoverage：editor 模块 files 增 MomentEditorAccessory.swift、anchors 增 `EDIT accessory install`、decisionNote 补附件条判读段。

**退役**：F29-1/F29-6 的胶囊形态/动效锚（随机制退役、负对照由 KB253-3 与 F29-1 新形续守）；HT236-6 的片段类在位锁 → 退役负对照。

## 八、验证证据

- **逐个 primary 真编译**：全部改动 Swift 文件以 build-app2.sh 原参数（本机工具链 ~/ios-native、COMMON 含 XCC 接线）逐遍实跑——首轮 23 遍 rc=0；断言批后复跑新 accessory 遍本体（自 08 原样抽取）rc=0、DiagCoverage 遍 rc=0。拦截并修的真错误三件：RunLayout 锚记行插值换行拆 `?.`、BlockRowDrag convert 类型歧义（入 `cfc8517c`）、附件条 f13/f15 自带喂点缺失（accessory primary 遍拦截、Menus 共主遍未报——**登记缺口：共主遍对非 primary 文件的引用解析不全检，新文件必须自跑 primary 遍**，本线已照此执行）。
- **静态段**：`verify_ios_static.sh` 全绿（STATIC ALL PASS，含新组 [253] 与全部改判组）。
- parse：全部改动文件 swift-frontend -parse 先行全过。
- 体量锁：改动文件全 ≤1000 行（Header 914 / Menus 668 / Hashtag 276 / Accessory ≈250）。

## 九、未跑面 / 未决面（明示）

1. **桥景未实跑**：`hashtag_pill_roundtrip` 改判期望已落码、静态锁守其断言名与形态，行为全步归合流批桥跑（与 122 桥景五件欠账同批）；其余桥景（enter_split/crossline/md_dual_state/export_probe）非本线面。
2. **全量冒烟未跑**：归合流批（现行口径：全量在合流树合并跑一次）；本线只跑静态段 + 定向 primary 编译。
3. **件 4 真机验证点**：glyphOrigin 坐标系语义待装机 Diag `EDIT run todo anchor` 行判读（glyph/btn/segmid 三值已为此备好）。
4. **件 1 待用户一词**：标题字段会话无可见 ✓（见 §二已知后果），done-only 标题附件变体做否待裁。
5. **件 3a 恢复语义**：自创会话落点后不恢复键盘为设计内（先存会话从未被辞、无需恢复）；若装机判读认为拾起后应回键盘，属新裁定、非本批缺陷。
6. **bisect 注意项**：`7bee79dd`（件 4）含一处 RunLayout 插值解析错误行、已由 `cfc8517c` 修复——bisect 落在两笔之间会遇 parse 红，非功能回归。
7. 静态门缺口登记（供合流批/主线）：「每遍输入唯一性/登记文件真编译」已由本线以新文件 primary 遍 + DT46-6 集合对账覆盖；共主遍不全检非 primary 引用（见 §八）为前端行为、靠 primary 遍纪律兜底。
