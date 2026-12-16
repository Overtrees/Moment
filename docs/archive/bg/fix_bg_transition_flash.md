# 自定义背景图笔记过渡闪白根治（fix_bg_transition_flash）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户 2026-12-01 12:03 实报：有自定义背景图的笔记，首页→编辑页、编辑页→返回首页两方向过渡期间偶发闪白约 10–20ms（1–2 帧量级）；无自定义图的笔记未报。本线基线 main 71ad3817（0.9.92），与 0.9.93 组版并行、不出包不推送。

## 一、定性取证（源码全链通读）

背景全链形态（现行）：备忘背景图只活在编辑页——`EditorHostingController`（纯 UIKit 容器）内 `MemoBackgroundLayerView` 直挂专层（帧 = 承载 bounds、恒居最下），值经宿主 `syncBackground` 命令式单点同步（初值 viewDidLoad / 变更合并跳），合成三级 = 底色（`T.memoBgUI`，无色回根背景 #DAE3F0）< 模糊派生图（`MediaDecode.bgVisual`，4096 桶解码 + 高斯模糊 + 亮度采样，NSCache 80MB）+ 自适应面纱。填充三态由 `BgFillPolicy` 派生：fill（等比铺满）/ stretch（只纵拉）/ **extend（fy > 2.5：本体等比居中 + 图缘条带拉伸模糊延展 + 36pt 羽化掩码，用户 (c) 案）**。

帧口径：iPhone 15 Pro 为 120Hz ProMotion，单帧 8.3ms——用户报的 10–20ms 即 1–2 个合成帧。

### 定罪一（proven，构造级）：extend 态「整幅不呈现」契约只在异步路成立、缓存路被击穿

延展带的产品口径（fix_bg_extreme_blur_band 定案、层内注释明文）：**「延展未就位前整幅不呈现」**——条带缺位时不许先亮本体。源码对读：

- 异步路（派生未缓存）：`apply` 先置 `imageView.alpha = 0`、面纱隐，落定后 `presentSettled → prepareExtend`，条带异步派生（`DispatchQueue.global`）回主线程 `mountExtend` 才同置 alpha——契约成立。
- **缓存路（派生已缓存、重复打开的常态）：`apply` 命中 `cachedBgVisual` 即 `imageView.image = hit.image` 并 `presentSettled(fade: false)`；`presentSettled` 对 extend 态转 `prepareExtend` 后直接返回——本体的 alpha 从未被压过（新视图恒 1），而条带走同一条异步派生支（`extendRequestedGen` 去重 + global 队列回主线程装入）。** 于是条带就绪前，屏幕上是「本体居中在位 + 上下缺口露底色（无自定义色时即 #DAE3F0 苍白面）」，条带到达才补齐。

窗口时长 = 条带派生延迟（两条 stripFraction 条带的裁切 + 追加模糊）：温态为数十 ms 级、恰与用户报的 10–20ms 同量级（首帧附近的 1–2 帧苍白带 + 其后数帧内补齐，目检合成为「闪白」）。

偶发性与图形态选择性（与实报逐项吻合）：

- 只伤 extend 图：帧宽高比 2.17（393×852）的竖屏下，横图几乎全入 extend——4:3 fy=2.89、3:2 fy≈2.6、16:9 fy=3.85；fill 需图高宽比 > 2.17 的竖长图（罕见）。即「有自定义图的笔记」中招面 = 绝大多数真实照片/截图。
- 条带有独立缓存（extCache 32MB）：命中时同步装入、无窗口；被逐/未派生过才开窗——同篇时好时坏 = 偶发。
- 两方向：进入方向即上述开窗；返回方向的同机制解释见定罪二。

### 定罪二（inferred，机制同源）：返回方向的苍白帧来自首页侧重合成的同族窗口

源码面：pop 时编辑层已落定（条带在位、无窗口）；被揭示的首页是 SwiftUI 托管树（根托管控制器 + ListView），push 完成后其平台视图已移出窗口，pop 起始须重挂重合成。首页侧无背景图机制，露底即窗口底色 `T.bgUI`（#DAE3F0，与编辑层缺口同色）。此面与定罪一同属「过渡窗内某面内容未在位、苍白底透出」同族，但**具体是哪一帧、哪一层未在位，源码不可判**——须帧级探针在真机分判（见三、探针设计：采样同时覆盖编辑背景层与窗口底色露面判据）。本线不以推断冒充定罪：返回方向先由探针量测归因，若证为首页侧，修复点按量测结果另立（不在本线预设补丁）。

### 排除面（逐项以源码出入）

- 异步解码晚于首帧（冷开）：窗口为数百 ms + 0.25s 淡入（BG164 既定形态），时长与形态都与 10–20ms 硬闪不符——是「背景迟到淡入」的既有设计面、非本报案形态，不在本线改判。
- sync 挂在出现后回调：不成立——初值同步在 viewDidLoad（push 前预构建期内），变更经合并跳同点，出现重同步已于 fix_bg_apply_instant 整组退役。
- 转场快照露窗口底：窗口底色自开屏探针起恒为开屏同源色/根页底色（`T.bgUI`），结构上无白/黑底帧；且快照说解释不了图形态选择性。
- 面纱采样收敛：面纱 alpha 只随落定/外观变，无收敛帧循环；采样面是状态栏引擎、与本层无关。
- contents 被清：`apply` 异 fid 重建才清图（编辑内换图路径、非过渡路径），过渡中无清图调用。

### 设备证据状态（unknown）

派线时设备离线（桥 app_offline），用户真实过渡的 Diag（BGAPPLY via 分布）未能回读；本线的帧级归因以探针场景在装机判读窗内完成（见五、判读格）。定罪一为构造级 proven（代码路径与契约逐字对读），不依赖设备复现即可成立；其与实报的量级/选择性吻合为 inferred。

## 二、消费方普查（背景层与过渡路径全量落名）

| 消费面 | 形态 | 同机制暴露 | 判读 |
|---|---|---|---|
| 编辑页（单栏） | EditorHostingController + MemoBackgroundLayerView | **是**（报案面） | 本线单点修复覆盖 |
| 编辑页双栏右栏 | 同一 EditorView/同一承载控制器 | 是（同层同点） | 同上，随单点同治 |
| 关联笔记替换（replaceTopEditor） | 无动画替换栈顶承载、同 syncBackground 初值路 | 是（同 apply 路径、无转场窗但有首帧） | 同上 |
| 首页根 | 无备忘背景图（根色 #DAE3F0 + 窗口底 T.bgUI） | 否（无图层）；返回方向的露底面在此 | 探针分判、不预设修复 |
| 图片页 | ImageHostingController，无备忘背景 | 否 | 不动 |
| 设置族（底表/设置页） | 在编辑承载之上呈现，背景层不重建 | 否 | 不动 |
| 背景图预览（设置底表内 MemoBgImageLayer） | SwiftUI 层、plain 解码 + 0.25s 淡入（BG164 口径） | 否（非页面过渡、淡入为既定形态） | 不动 |
| 开屏交接 | SplashLaunchLayer 单承载 + 窗口底色钉 | 否（与备忘图无关） | 不动 |

构造唯一性：`MemoBackgroundLayerView(` 全仓恰一构造点（BG164-3 锁守）——机制单点修复即全覆盖编辑侧。

## 三、根治方案（机制单点，数值口径逐值不变）

**点：`MemoBackgroundLayerView.prepareExtend` 的条带备妥时序。**

条带派生的输入恒为已落定的视觉派生物（裁切 + 同源追加模糊，纯 CPU、无 IO），原异步分发没有任何必须异步的理由——它只是把「派生未就位」窗口搬进了呈现路径。改判：

1. `prepareExtend` 改同步备妥：缓存探针 → 同步派生（`MediaDecode.extendStrips` 单点，内部先查 extCache）→ 失败以整幅视觉图兜底装带（与旧异步路的失败兜底逐值同）→ `mountExtend`。落定点（apply 缓存路 / loader 落定路）同出此点——**任一路径下，本体与两带同帧在位**，「整幅不呈现」契约由构造兑现（异步路原有的 alpha 压制保留为派生前的占位纪律，语义不变）。
2. 异步代次状态整组退役：`extendRequestedGen` 字段、global 队列分发、回主线程装入支——grep 零残留（红线五；消费方仅 prepareExtend 一处，普查在位）。
3. 数值不变：条带取材（stripFraction）、追加模糊比、羽化宽、掩码几何、填充三态判据、面纱表——逐值未动；变的只有备妥发生的时刻（呈现前同步完成 vs 呈现后异步补齐）。
4. 成本账：同步派生在落定点执行——缓存路在宿主预构建期（push 前、转场窗外，与「首帧工作落在转场窗外」的宿主 doctrine 同位）；异步落定路在派生完成的主线程收口点（转场多已结束）。条带为小图（全宽 × 图高 12.5%），派生量级远小于全图模糊本身。

**帧级探针（判读面新建）**：场景 `bg_transition_flash` + `BgFlashSampler`（CADisplayLink 帧采样器）：

- 夹具：场景内自写两张纯色深图附件（extend 形 1680×720 深蓝 (10,16,40) / fill 形 900×2100 深青 (8,26,22)），经编辑器模型正式置背景（与用户设置同路），两形态各跑开/关多轮（extend 4 轮、fill 3 轮）。
- 采样：转场全程以显示链节拍逐 tick 采样背景层（三点轮采：上带 y=12 / 本体中点 / 下带 h−12，经 StatusBarPixel.layerPoint 读渲染层）+ 层状态每 tick 直读（fillMode/extendReady/image alpha）；苍白判据 = 采样亮度 ≥ 0.65（深色夹具落定复合亮度 ≈ 0.52、缺口露底色 ≈ 0.77，阈值居中）或状态面自报内容未在位（extend 条带未就绪 / 图面 alpha 未满）。
- 量法自证（负对照在景内）：校准步以合成层（底 = 根背景苍白面、盖 = 深色面）人为摘盖恰一 tick，采样器必须记到 ≥1 苍白 tick、有效 tick ≥10、tick 间隔中位 ≤10.5ms（120Hz 帧 8.3ms + 抖动裕量；节拍前提 = 目标机 120Hz）——抓不到 10ms 级单帧的量法当场判红、不许带病判读。
- Diag：每窗一行 `BGFLASH dir=push|pop mode=extend|fill round=k ticks=n pale=m`，判读不靠肉眼。
- 断言：全部轮次双向 pale=0（修复后门）；修复前同景应红在 extend 形态（缓存路开窗）——负对照的修复前形态由 verify 源码锁 + 报告记录承接（装机时 0.9.92 已不在判读面，以源码对读为据）。

**Diag/判读面随动**：`editor.background` 注册面增 `fillMode`/`extendReady` 两键（场景等落定判据）；BGFLASH 锚入覆盖普查（MomentBridgeUITest 所属条目）。

**断言组 [193] BGF193**（本线自编 [193]：[190]–[192] 已由 0.9.93 同车三线占用，合流免改判）：BGF193-1 锁同步备妥单点（prepareExtend 段内同步 extendStrips + mountExtend、DispatchQueue 零在位、extendRequestedGen 全文件零残留）；BGF193-2 锁探针读面（probeLuminance/probeFillMode/probeExtendReady + 注册面两键 + 在位承载弱引用）；BGF193-3 锁采样器本体 + 校准负对照形态 + 场景登记恰一 + BGFLASH 普查锚。场景普查锁 B25-11 的期望名集同步增 `bg_transition_flash`（29→30 景）。

## 四、验证账（本地）

- 真类型检：`build-app2.sh` 全量构建 exit=0（全 Swift 文件 primary 编译零 error + 链接 + 打包，ipa 13,904,995 B）。环境注记：本 worktree 无 Rust target 产物，链接步借主仓同基线（71ad3817）`libmoment_ffi.a` 软链——本线零 Rust/FFI 改动，该产物与本线源码无关、逐字节同源。
- verify_ios.sh 全量：**1068 ✓ / 0 ✗**（基线 1065 + BGF193 三锁；含 B25-11 三十景普查、DC 覆盖普查含 BGFLASH 锚、BG164/BG170/BG173 既有锁全绿）。
- 负对照：临时回潮 `extendRequestedGen` 字段 → BGF193-1 谓词恰红；还原后绿（已验）。场景内校准步为运行时负对照（摘盖一 tick 必被抓），随装机判读行。
- 场景本体未在本机跑（桥场景须真机 + 前台 app，本线分工为装机格预列，判读由主线设备窗口执行）。

## 五、装机判读格（预列，真机收益装机前 unknown）

1. `bg_transition_flash` 场景全绿（两形态 × 双向 × 多轮 pale=0 + 校准步绿）——定罪一的真机终判 + 返回方向归因数据（pop 窗 pale 分布若非零，按 tick 时刻与层状态分判首页侧/编辑侧）。
2. 用户真实库复跑：其自定义图笔记（横图）反复开/关各 10 次，闪白目检 + Diag BGAPPLY/BGFILL 对读（mode=extend 应伴 BGFLASH 同形态结论）。
3. 回归抽验：bg_apply_instant（换图即时）+ BGBAND/BGSEAM 落定行照常入账（同步备妥后 seam 判读时点不变——onSettled 触发点随 mountExtend 同步化，宿主 0.45s 收敛窗吸收）。
