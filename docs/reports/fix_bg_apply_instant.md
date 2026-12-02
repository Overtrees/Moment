# 换图不即时生效第四轮根治：willSet 时序断点与传播链收口（fix_bg_apply_instant）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 分支：`fix/bg-apply-instant`，worktree `~/workspace/Moment-bg-apply`，基线 main `6d87de28`（0.9.87）。不推送、不出包，随 0.9.88 车（与实况排查线同车）。
- 触发：0.9.87 装机后用户实报——背景高度/底部带区已确认解决，唯换图仍「返回首页再进编辑页才看到效果」（2026-11-30 18:56）。用户三度升级口径：按红线彻底根治、不要打补丁。
- 本线纪律（针对前三轮共同病）：先证链、后动刀——全链逐环给代码行级证据，断点定位到环为止；终态只许一条可言说的传播链；真实路径防回归为硬交付。

## 一、返工四轮的失败模式归因

| 轮 | 版本 | 机制 | 结局 |
|---|---|---|---|
| 1. 出生即坏（BG169 前身） | 0.9.84 | 合成视图在 `.background` 宿主内自持 `@ObservedObject` 订阅 + 可见性经 BgFadeState/onChange 中介 | 落值后编辑页背景不原地刷新、须重进 |
| 2. 宿主遍值差分（BG169） | 0.9.85 | 挂载点在 EditorView body 遍内直读模型现值作值输入 | 装机达成（桥验结） |
| 3. Form B 订阅换根（BG171） | 0.9.86 | 背景下沉宿主专层、呈递改订阅驱动的根重建 | 装机复现不达、换图又须重进 |
| 4. 命令式单点（BG173） | 0.9.87 | `syncBackground` 三触发（初值 / 订阅 sink 内同步 / viewWillAppear 重同步）+ apply (色, fid) 成对幂等账 | 装机仍不达（本轮定界对象） |
| 5. 本轮 | 随 0.9.88 | 见 §四 | 终判待装机 + 桥场景 |

四轮共同病：每轮都新造一个传播机制（值差分 / 订阅换根 / 命令式三触发），而**底表真实写路径与机制触发点之间的那一环从未在真机上被验证过**；防回归全是静态 verify 锁——锁只查「接线在位」（apply 调用恰一、触发计数、签名形态），不查「流经值的新旧时序」，故每轮全绿放行、装机复发。本轮的断点恰在这一环，且静态锁原理上看不见它（见 §三）。

## 二、全链实证追踪（逐环证据，断点定位到环）

链路：底表选图回调 → 写点 → 模型发布面 → persist → 承载订阅 → syncBackground → 层 apply → 派生管线 → 上屏。

1. **写点（proven 干净）**：选图回调在主线程（`DispatchQueue.main.async`）→ `library.putAttachment` 落字节 → `editor.setBgImage(fid)` 同实例直写（MomentEditorView.swift 选图回程）。`setBgImage` / `applyBgSheetColor` 在 MomentEditorModel.swift:1681 / :1670，目标字段 `bgColor` / `bgImageFileId` 为 `@Published`（:264 / :269）。无草稿、无退出提交——任务书嫌疑 ⑤（写路径退出才提交）证伪。
2. **模型发布与实例同一性（proven）**：编辑器实例全程同一（承载 `makeEditorController` 一次建、rootView 从不替换；写点与订阅读的是同一 `editorHost.rootView.editor`）。嫌疑 ①（订阅实例与写点实例不一致）证伪。
3. **persist（proven）**：`setBgImage` 内 `scheduleSave()`，重进可见新图即落盘含值的旁证——断点不在存储段。
4. **承载订阅（断点本体，proven）**：0.9.87 的 `EditorHostingController.viewDidLoad` 把 `editor.$bgColor` / `$bgImageFileId` 经 `map { _ in () }` **丢弃发布值**，在 sink 内同步调用 `syncBackground(editor)` 回读模型。而 `@Published` 在 **willSet 发射**：sink 执行时存储尚未更新，回读恒得**变更前旧值**。于是每次变更同步应用的都是上一状态的值。
5. **apply 幂等账（断点的放大器，proven）**：旧 `apply` 以 (appliedColor, appliedFid) 成对账 + `hasApplied` 判「已应用」早退。第 4 环送来的旧值与账面恰好相等（账面记的就是上一状态）→ 静默早退、**无 BGAPPLY 行**。嫌疑 ② 的机制成立但角色是放大器：它把「慢一拍」变成「无声无息」，且单独存在时无害（值对了它就对）。
6. **出现支（掩盖路，proven）**：唯一能应用真值的是 `viewWillAppear` 的出现重同步——它在 setter 已落定后回读。三触发里两路（初值、订阅）中订阅恒慢一拍，实际工作的是出现支；其 0.9.87 注释自称「模态盖住期间落值回场对齐」，正是它把断点掩盖成「重进才生效」的症状形态。
7. **派生管线（proven 健康）**：`BgVisualLoader`（MomentMediaDecode.swift）的 `$visual` sink 用闭包入参、代际守卫在层 sink（generation 比对）防旧 fid 回覆；缓存命中同步落定、未命中异步落定后无第二消费者。嫌疑 ③（异步竞态、落定后无人再 apply）证伪——落定回填面就是层自己的 imageView，不经 apply。
8. **呈现纪律（proven 不误伤）**：fill/extend 的「等齐才呈现」门只作用于 extend 态条带装入（`prepareExtend`/`mountExtend`），普通换图（fill/stretch）落定即呈现。嫌疑 ④证伪。

**症状逐项对账**（断点模型的可证伪预测，全部命中）：每次变更应用上一状态（恒慢一拍：换第二张图时屏上出现第一张）；重进编辑页即好（出现支落定后读）；换色同样慢一拍（同一 sink 合并两值、同型）；Diag 中换图时刻有 `EDIT bg image change fid=<新>` 而无同时刻 BGAPPLY 行，BGAPPLY 只在重进时出现。

**仓内先例（双证）**：同一语义在本仓已被记录并正确处理过——MomentFontFactory.swift 的 FontHub `traitOverrideSink` 注释明文「钉值取闭包入参（发布在 willSet 发射，闭包内直读 category 会慢一拍拿到旧值）」，其 sink 正是取闭包入参。全仓 sink 普查：除背景 sink 外，其余六处（状态栏 bgSink 的消费者是像素采样自纠面、图片目标观察、层加载器、视觉加载器、开屏退出、FontHub）全部用闭包入参或不回读源属性——**背景 sink 是全仓唯一丢弃发布值并同步回读的 sink**。

**真机旁证（unknown）**：本线两次经桥读 Diag（主线 18:57、本线 19:0x）均 `app_offline`（app 不在前台窗口），用户 18:5x 换图时段的账未读到。可证伪预测留待主线在下个前台窗口验：该时段应有 `EDIT bg image change fid=<新>` 而无同时刻 `BGAPPLY` 行、BGAPPLY 只在重进编辑页时出现。读不到不影响定界——代码行级证据 + 仓内先例 + 症状逐项对账已构成 proven。

## 三、为什么静态锁看不见这个断点

BG173-2 锁的是 `bgView.apply(` 恰一 + `syncBackground(editor)` 调用恰三——接线拓扑全对，断点却在「调用时模型里流的是哪个时刻的值」这一时序维度上，grep 计数原理上不可见。这与 0.9.56–0.9.58 以来反复登记的教训同型（锁文本/锁在位 ≠ 锁机制）。本轮防回归因此分两层：静态锁锁**时序结构**（sink 内零直调、合并跳在位、出现支零残留——回退任一形态恰红，负对照本地实证三项全过），设备级场景锁**真实路径行为**（见 §五）。

## 四、新链设计（替换不叠加）

终态一条链：**模型 @Published（变更信号）→ 承载 sink 只置合并门 → 下一主轮转（setter 已落定）以模型现值经 syncBackground 单点 → 层 apply 按入参全量应用**。订阅生命周期与控制器（层持有者）同寿：viewDidLoad 建、真离开收口摘。

1. **承载（MomentEditorTransition.swift）**：
   - `armBgChangeSync(editor)`：Merge 两值发布，sink 只置 `bgSyncPending` 合并门（同回合多次落值——如选色连清图——合并为一次同步）；`DispatchQueue.main.async` 跳里以现值 `syncBackground(editor, source: "change")` + 探针排程。`bgChainAlive` 存活标志与控制器同寿，收口落下、待行跳让行。
   - `syncBackground` 增 `source` 入参（"initial" / "change"），apply 调用仍全文件恰一（BG169-1 判据不变）。
   - **viewWillAppear 出现支整支删除**：掩盖路退役——链断了即当场可见，不许重进兜底。其本职（状态栏 beginSurface、探针排程）原样保留。跨实例陈旧本就不经此支愈合（另一实例的模型值本身即旧），删除无行为损失。
   - 判读面 `editor.background` 注册于 viewDidLoad（属主 `bgSurfaceOwner`，收口 + deinit 双点注销）：state = 层应用面（appliedFid / appliedColor / hasVisual）+ 模型目标面（targetFid / targetColor）同读，场景与主线桥读共用。
2. **层（MomentImageViews.swift）**：`apply(color:fid:library:source:)` 去记忆化——
   - 删 `hasApplied` 与 (色, fid) 成对早退；每次调用先全量重申静态面（底色 + appliedColor/appliedFid 读数）。
   - 图面分流只认**工作同一性 `boundFid`**（当前视觉/加载器所绑的 fid，是物理事实、不是值账）：fid 为空且确有绑定才整组回收；同 fid 视觉在位即真值在屏（via=settled）、在飞等其落定行（via=inflight）；异 fid 整组重建（代际 +1、旧面即撤、cache 同步落定 / async 派生）。
   - 附带根治一处旧浪费：旧成对账在「加载在飞时改色」会整组重建加载器（pair 变了）；新分流下同 fid 不重建，行为等价、落定更快。
   - 加载失败的重试语义与旧版等价（失败 loader 在位、同 fid 不重试；旧版成对账下同样不重试——早退条件含 loader 在位）。
3. **BGAPPLY 全账**：每次 apply 恰记一行 `BGAPPLY trig=<initial|change> fid=<fid|-> color=<hex|-> via=<cache|async|settled|inflight|color|default>`；异步落定沿触发源（`pendingTrig`）另记一行 via=async。装机后桥读即判「换图那一刻链走没走通」：有 trig=change 行且 fid 为新值 = 链通；只有 EDIT 行无 BGAPPLY = 链断在承载；有 BGAPPLY 无 BGFILL = 派生段断。旧格式（`BGAPPLY fid=… src=…`）整组退役零残留，BG173-3 量面随迁。

## 五、真实路径防回归（本线硬交付）

**桥场景 `bg_apply_instant`**（MomentBridgeScenarios.swift；write、fixture=template、非高危、两段确认不入）：

- 夹具经导航通道真开编辑器（与用户点开同一呈现路）；种子三张**真 PNG**（夹具模板 `solidPNG` 扩尺寸入参、既有调用方逐值不变）本 run 新铸 fid（铸造抽共用单点 `scenarioFidMint()`，GC 景同迁、SH172-1 改判分账）。
- 在席编辑器经 `setBgImage` 落值——选图回调的真实落值入口（PHPicker 系统面应用内驱不动，自落值点起全链为产品本体：发布→合并跳→apply→派生落定）；三图覆盖填充三态：竖长 100×220 fill、中短 200×180 stretch（fy≈2.41）、横长 220×100 extend（fy≈4.77）。
- 每换断言四件：判读面 appliedFid == 新 fid 且 hasVisual；窗口内 `BGAPPLY trig=change fid=<新>` 在位；`BGFILL fid=<新>` 在位；**窗口内 `BGAPPLY trig=initial` 零容忍**（防重进自愈冒充即时）+ 编辑器仍在席。第二换专抓慢一拍（旧断点下第二换应用第一换的值、appliedFid 对不上即红）。
- 末两步同路验换色（`applyBgSheetColor("#d4e8d0")`，底表选色行的提交入口）与清除（nil → via=default）。
- **负对照成立性**：坏构建（0.9.87 形态）下首换后 appliedFid 恒为旧值（"-"），20s 轮询超时判红；本线本地以静态负对照三项（sink 直调回潮 / 出现支回潮 / 成对账回潮 → BA175-1/2/3 恰红）先行实证，场景本体随 0.9.88 装机由主线首跑终判。
- 判读法（装机桥读）：跑 `scenarios_run {scenario: "bg_apply_instant"}` → `scenarios_get_result` 逐步看断言；或手验后 `diag_search "BGAPPLY"` 看 trig=change 行与换图时刻的对应。

**静态锁 [175] BA175**（verify_ios.sh）：BA175-1 时序结构（合并门 + 主轮转跳在位、sink 本体零直调）；BA175-2 出现支退役（viewWillAppear 段零 syncBackground + beginSurface 保留）；BA175-3 去记忆化（层段 hasApplied 零残留 + boundFid + via 词表 + 旧账格式零残留）；BA175-4 场景与判读面接线；BA175-5 链收口（存活标志 + 订阅摘除）。改判分账：BG173-2（触发面三→二）、BG173-3（BGAPPLY 字面新格式）、BG164-5（setBgImage 文件集计数锁升级为具名集 {模型定义, 编辑页回调, 桥场景夹具}——豁免本体不变、判据更强）、B27-2（场景数 16→17）、SH172-1（铸造字面迁共用帮手）。

## 六、同病普查销账

- **换色即时性**：与换图同一 sink、同一断点、同一修复——场景末段实测覆盖（applyBgSheetColor 步）。✓
- **底表内预览**：底表预览面读的是底表自身的草稿态（bgPendingColor / 当前 bgImageFileId 的 SwiftUI 遍内读），不经承载订阅链，无同型断点。✓
- **首页侧背景呈现面**：不存在——备忘背景只在编辑页呈现（Web 端同理无 bgImage 消费面）。✓
- **全仓 sink 回读普查**：六处其余 sink 全用闭包入参或自纠面（状态栏 bgSink 的消费者以像素采样落定收敛自纠，其数据输入为先验、非终判——同型形态但有自纠面，本线登记不改，归状态栏线裁量）。背景 sink 为唯一独犯、已根治。✓
- **图片页宿主潜伏**：ImageHostingController 无背景值订阅（其 viewWillAppear 只有 FontHub trait 钉与状态栏面），无同型面。✓

## 七、验证账（本线本地口径）

- verify_ios.sh（本地、scratch 中和 [116] 门后全量）：**998 ✓**，红仅 6 个已知环境项（ipa/Assets.car/开屏向量 ×2/产物语言包/SG49-4 样本——皆「先重新构建」类，本机无产物；tree 冒烟带产物跑全量为准）。本线相关：BA175-1..5 全绿、BG173-2/3 改判后绿、BG169-1/2/3 绿、BG164-5 绿、B27-2/B27-10（17 景恒等）绿、SH172-1..4 绿。
- 负对照本地实证：BA175-1（sink 内回加直调 → 红）、BA175-2（viewWillAppear 回加 syncBackground → 红）、BA175-3（层内回加 hasApplied 字段 → 红），三项回退后复原、复跑全绿。
- swiftc -parse（本机 Swift 6.4.2）：四改文件全过（首轮抓到场景步内一处多行插值语法错、已修——parse 自检的实际收益）。
- 改动面：MomentEditorTransition.swift、MomentImageViews.swift、MomentBridgeScenarios.swift、MomentBridgeUITest.swift（solidPNG 尺寸入参，默认值与旧形态逐值等价）、verify_ios.sh。core/FFI 零改动。
- **未验（如实登记）**：类型级全量构建与场景真机跑随 0.9.88 组版（tree smoke_ios 全量 + 装机后主线首跑 bg_apply_instant + 用户手验换图）；§二真机旁证预测待主线下个前台窗口读 Diag 验。
