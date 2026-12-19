# 行内公式呈现末环根治（fix/math-display-link）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


症状（用户 2026-11-30 真机，0.9.88 / boot 6784FE32 / session s398）：斜杠菜单「行内公式」插入 → 改内容为 x66 → 回车 → 整行空白；即时回首页再进来仍看不到；点击原位置可回到编辑态。状态链全绿（leave / parse / queued / ready / branch preview 全数如期），断点在最后一环「预览行把 ready 图上屏」。本线基线 main 5c0eca07（0.9.88），不推送、不出包，随 0.9.90 组版。

## §1 整链对账表（环 × 证据 × 判定）

方法：该功能完整代码整链通读（斜杠插入 → 文本模型与存盘 → core 解析切分 → 快照/出图 → store → attributed 串构建 → 附件 bounds/基线 → 行高与失效重绘），逐环对账如下。

| 环 | 证据 | 判定 |
|---|---|---|
| 斜杠插入（applyInlineSlash / slashApplySelected） | 字面 `$` 入文本模型（不入 runs 标记模型）、无选区插占位 `$x$`、真机 `EDIT slash mathInline b-b69b53c3` 在位 | proven 无罪 |
| 文本模型 / 存盘 | 用户点原位回 editing（20:35 补证）；此前桥 notes_get 亦证公式文本在库 | proven 活 |
| core 解析切分（md.rs / mathml.rs split_math） | 上一线测试锁死（gate("$x$")==Rich、dump=="P[M(x,false)]"、core 全包绿）；真机 `MD parse` 行出 Math 段 | proven 无罪 |
| 分支回路（editing ↔ preview） | 真机 `EDIT md branch … preview` 在位；20:35 点按可回 editing | proven 活 |
| 命中 | 20:35 点原位达预览回编辑入口 | proven 活 |
| store 出图（MathImageStore） | 真机 `MATH inline queued 'x66'` → `MATH inline ready 'x66' 25x10 d=0.2` 全账、尺寸真实 | 表面无罪、内容有罪（见定罪） |
| 附件 bounds / 基线 | ready 行实测 25x10、descent 0.2，bounds=(0, −0.2, 25, 10) 几何可见 | proven 无罪 |
| 失效重绘（ready → 行换串） | **被重进证据单独证伪为断点**：同会话重进时 entries 已 ready，冷挂载首帧即同步消费 ready 构建附件串、完全不经失效传播——图若有墨必显；用户重进仍空白 | proven 非断点 |
| pending 呈现 | Marks.attributed pending 支 = mono 正文色原码（设计上非空白），且只占翻转后 54ms | proven 非断点 |
| **快照图内容** | 排除法唯一剩余：附件入串、bounds 可见、失效链不经仍空白 ⇒ **快照图本身无墨（全透明）**。旧产图机制：离屏 webview（frame −4000,−4000，窗口外图层可被合成器整层剔除、永不绘制）+ didFinish 时点即快照（DOM 就绪 ≠ 合成绘制落图），且 **ready 态不验内容**——空白捕获与真图走同一收口 certify 成 ready，换入透明附件即整行空白；重进复用同一空白 ready 条目（或重拍再空白）恒不恢复。块级公式走在屏活 webview（MdMathView）故独活（截图实证） | **定罪：产图机制结构性不可靠**（内容空白的物理子因——离屏剔除 vs 绘制时序——由本线新留痕 ink 账在装机首跑最终分判；根治构造对两子因同效，见 §2） |

附带裁定（前置欠账）：disp_math 键不匹配 = **断言侧错**。块级 tex 在产品侧全链保留原始换行（MD parse 记行、行面 state、MdMathView 入参三面一致），cacheKey 单源（entry/peek 共用 MathImageStore.cacheKey）无归一化分叉；场景期望曾手工去换行。已改断言为原文 `"\n\frac{a}{b}\n=display"` 并在场景内注释登记。

## §2 渲染根治（整机制替换，非补丁）

### 被替换的机制是什么

旧呈现机制有两处结构性缺陷，同属「呈现」一环，本线整机制替换、旧代码删除：

1. **产图收口「didFinish 即快照、ready 不验内容」**：ready 是终态认证，却从不证明图里有内容——认证面与真实面脱节，任何一环的空白都被静默 certify。
2. **失效模型「MdSegsView 单点观察 store → SwiftUI 树四层重演 → updateUIView 换串」**：传播链任一层不重演即静默失效；且只有挂在 MdSegsView 之下的组有失效路（表格单元格无观察者、恒无路——上一线已登记的观察在此一并收）。

### 新机制与构造保证（逐项指到行）

1. **验证式收口**（MomentMdViews.swift，MathImageStore）：
   - 捕获改为作业内事务 `captureAttempt`（:1339）：量测后按次等待递增（0.15/0.4/0.9s，6s 作业看门狗兜底）→ 快照 → `inkPixels`（:1384，alpha>16 不透明像素计数）验证；有墨才收口，无墨记 `MATH inline blank '<tex>' try=<k>` 重拍，3 次终败 `reason=blank` 落红色原码（Web 等价下限：永不空白）。
   - **构造保证所在行**：全仓唯一的 ready 写入点 `finishCurrent`（:1301）的 ready 分支只从 captureAttempt 的 ink>0 路径进入，ready 记行带 `ink=<n>` 入账——「ready ⟹ 有墨」由写入点拓扑保证，不靠调用方自觉（断言 MD178-3 锁）。
   - webview 承载改判：在窗内底层（关键窗口 insertSubview at 0）、alpha 0、禁交互（ensureWebView）——图层在窗内正常绘制、视觉与命中无感；离屏放置代码形 `x: -4000` 全仓零残留（MD178-3 锁）。
2. **承载自持失效**（MdTextGroupView）：
   - 含公式组的 Coordinator 在 makeUIView 时直订 store `$version`（`attach(to:parent:)` :370），终态发布即以 mathRebuild 闭包重建、经 **单点 swap**（:316，SwiftUI 更新路 via=ui 与直达路 via=store 共用同一函数、同一条 attach 记行）换入，并同步判读面 + invalidateIntrinsicContentSize。
   - 全部消费面（MdSegsView 段落/引用/列表组 + 表格头/身单元格）同得交付——机制下沉到承载本身，不再是某个消费者的观察接线。
   - **旧代码删除**：MdSegsView 的 `@ObservedObject mathStore` 观察链退役，`mathStore` 全文件 grep 零残留（MD178-2 锁）；updateUIView 内的自有换串块删除、改走 swap 单点（attributedText 赋值点恰二 = makeUIView 首设 + swap，MD178-1 锁）。

### 为何这是根治而非补丁

- 补丁形态是「在消费方加重试/加观察/加延时」——旧机制的认证面（ready 不验内容）与失效面（单点观察）原样保留，下次换个时序照样静默空白。本线改的是**终态的定义**（ready 只经内容验证点写入）与**失效的归属**（承载自持、非消费者接线），缺陷类被构造消除：任何未来的空白捕获只会变成可见的 blank 记行 + 红码终态，任何消费面新增文本组都自动获得交付。
- 行为等价面：pending 仍 mono 原码占位、failed 仍红码、块级公式路（MdMathView）不动、行高口径不动（附件尺寸与旧 ready 同源量测）；变化只在「空白不再被认证为成功」与「交付不再依赖观察链」。

## §3 本环留痕清单（永久化，行样例与判读法）

口径与 EDIT md / MATH 族一致、Diag 叶子化（DiagLog 单点）。

| 留痕 | 样例 | 判读 |
|---|---|---|
| 构建行（新增） | `MD build b-… math=[x66=ready] attach=1 bounds=25x10` | MdSegsView 每次构建含公式组记行（块 id、各 Math 段构建后 store 态、附件是否入串、首附件 bounds）；同签名（块+段态+附件数）logOnce 只记一次防刷环 |
| 就绪行（扩展） | `MATH inline ready 'x66' 25x10 d=0.2 ink=137` | ink = 不透明像素数，ready 的内容证明；ink 缺失/为 0 的 ready 不可能存在（构造） |
| 空白重拍行（新增） | `MATH inline blank 'x66' try=1` | 捕获无墨的当场证据；后随 ready = 时序子因，后随 failed reason=blank = 持续无墨 |
| 换串行（扩展） | `MD textgroup attach 0->1 via=store` | via 分面：store = 承载直达交付兑现；ui = SwiftUI 更新路。与 ready 行成对：ready 有而 attach 无 = 交付断（新机制下应为零） |
| 行面 display 键（新增） | `display: "attach:1"` / `"-"` | BlockRow 状态键，源 = MdDisplayRegistry（:198）——只由活承载从其 UITextView 当前 attributedText 同步（make/update/直达换串三点），是「图已入串上屏」的唯一实态源；与 math 键（store 态）成对区分「图已生成」与「行已呈现」 |

判读速查（下次同类故障桥读即判）：math=ready ∧ display=attach:1 ∧ 仍不可见 → 查 ready 行 ink（内容面）；math=ready ∧ display=-/attach:0 → 呈现交付断（查 attach 行 via）；math=pending 恒置 → 查 queued/blank/timeout 行（出图面）。

## §4 场景升格（math_render_roundtrip）

- **独立门禁**：UITestStep 新增 `continueOnFailure`（默认 false，旧场景语义逐值不变）；runner 改为首败步累计、续跑步失败不即时收尾、终码仍 step_failed（drift/timeout 仍即停）。数学场景五实步（slash/control/done/enter/reentry）全置续跑、各步自按文本定位夹具块（不再依赖前序步的 store 传值，store 仅作兜底）。
- **步序**：open → **slash（第一优先）** → control → done → enter → **reentry（新增重进格）** → close。
- **斜杠路判读**：插入 `$x$` → Done → 迁移三行序 + `x=ready` + **display attach:1** + queued/ready/attach 三行在窗 + **ready.ts ≤ attach.ts** + MD build 行在窗。
- **重进格**：关编辑器（requestClose）→ 重开同夹具（requestOpen）→ 斜杠块 branch=preview ∧ math=x=ready ∧ display=attach:1（冷挂载与翻转同判——本案「重进仍空白」在此格现形/证伪）。
- control 步：disp 期望改产品原文（含字面换行）；q/mix 加 display attach:1 检查；纯文本段在斜杠已先行时改判其公式段三键。
- 步记录 diag 过滤补 `MATH `/`MD ` 前缀（新留痕桥读可达，原过滤只有 EDIT/UITEST 等、MATH/MD 行不入步记录）。

## §5 验证账

- verify 新组 **[178] MD178**（6 锁：直达交付单点 / 观察链零残留 / ink 验证式收口 / display 判读面 / 构建留痕 / 场景独立门禁序锁）。组号沿革：本线自编 [178]；0.9.89 组版在他线已占 [178]/[179]，0.9.90 合流时顺延改号、锁值/判据一字不动（BA175/MR176 先例）。
- 本地自检：MD178 六锁以脚本原文判据独立运行全绿；MR176 抽查（-1/-3/-4）不回归；四文件 swiftc -parse 干净；verify_ios.sh bash -n 干净。全量 verify 本地跑至中段 [116] 汇总门即因环境红（无构建产物：ipa/Assets.car/开屏/语言包等 6 项）退出、后段组本地不可达（既有口径），全量终检归 tree 冒烟（0.9.90 组版线）。
- **负对照实证**（变异副本）：摘 via=store 订阅 → MD178-1 红；回加 mathStore 观察 → MD178-2 红；摘 reason=blank → MD178-3 红；场景步序对调 → MD178-6 红。
- 证据分级如实：定罪中「快照图无墨」为排除法 proven（失效/bounds/pending 三面逐一证伪 + 旧机制无内容验证为源码事实）；物理子因（离屏剔除 / 绘制时序）标 inferred，装机首跑以 ink/blank 记行分判——根治构造对两子因同效，不依赖子因结论。场景绿 ≠ 真机绿：收官判读以 0.9.90 装机后主线连桥自跑斜杠实报路径为准（任务书交付门）。
