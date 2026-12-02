# 图背景备忘冷首入闪空根治（fix_bg_first_entry_flash）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户 2026-12-02 实报：首次进入有自定义图片背景的备忘，会闪空态（默认背景色）约 10–20ms；第二次进正常。直令：全面排查根治、红线依旧、不要猜——用代码 + 诊断证明后才落修法。本线基线 main 45106de4（0.9.101 / build 128），目标版本 0.9.102 / build 129，分支 fix/bg-first-entry-flash。

与前案的定界：fix_bg_transition_flash（0.9.92）处理的是**重复开/关过渡**的 extend 条带苍白帧，其报告把「冷开异步解码迟到 + 0.25s 淡入」列为 BG164 既有设计面排除在外。本报案是**首入 vs 二入**的缓存未命中签名——同一异步路在「打开」这一事件上的首帧缺口，用户明确立为缺陷并令根治。本线只改**打开路径**的呈现时序：编辑内换图（change 路）的异步 + 淡入语义逐值不变。

## 一、定因（代码 + 诊断设计，证据分级）

### 1.1 冷首入全链（逐点源码对读）

打开一篇备忘的呈现编排在 `EditorTransitionHost.pushEditor`：建承载控制器 → `loadViewIfNeeded + layoutIfNeeded`（**首帧构建在转场窗外完成**是本宿主的立身纪律，0.9.50 定案）→ push。`EditorHostingController.viewDidLoad` 内 `syncBackground(source: "initial")` → `MemoBackgroundLayerView.apply(color:fid:library:source:)`：

- 底色同步置位：`backgroundColor = T.memoBgUI(color)`。图背景篇的 `bgColor` 通常为 nil（只设了图）→ 底色 = 默认根色 #DAE3F0。
- 图面分流只认 `boundFid`：新承载层 `boundFid == nil`，与目标 fid 必异 → 先探 `MediaDecode.cachedBgVisual(for:)`：
  - **命中** → 同步装图、`presentSettled(fade: false)`、记 `BGAPPLY via=cache`。首帧即完整背景。
  - **未命中（冷首入）** → 异步支：`visual = nil; imageView.image = nil; imageView.alpha = 0; veilView.isHidden = true`，新铸 `BgVisualLoader.load` 起派生：`ImageLoader`（背景桶 4096）探解码缓存 → 磁盘派生图（`diskImage`）→ 附件原始字节 FFI 读 + 解码降采样 → 主线程 deliver → 后台 `MediaDecode.bgVisual`（高斯模糊，有效半径按 4096 长边锚定约 58px + 亮度采样）→ 回主线程发布 → 层 sink `presentSettled(fade: true)`（0.25s 淡入）。
- push 的发起**不等**这条异步支：`loadViewIfNeeded` 返回后宿主立即 `pushViewController`。于是派生落定前的每一帧，背景层只有底色——即用户所见「空态（默认背景色）」。

**第二次进正常**与此完全互证：首入落定后派生物入 `bgCache`（NSCache，成本上限 80MB），二入时新承载层 apply 探缓存命中、同步直达，首帧完整。

结论（**proven，构造级**）：缺口不是某一帧的绘制错误，而是**呈现顺序缺位**——宿主对编辑器本体有「首帧构建落转场窗外」的纪律，背景派生是全程唯一未被这条纪律覆盖的异步段；缓存未命中时，转场首帧按构造只能是底色。窗口时长 = 派生全程（读 + 解码 + 模糊 + 两次跨队回主），与用户报的 10–20ms 是否逐值吻合取决于其设备上哪一段占主导（见 1.3）。

### 1.2 为什么是 10–20ms 量级（inferred，待装机 BGTIME 账定值）

全冷（派生盘亦无）时 plain 段含原始字节读 + 全解码，量级可达数百 ms，与实报不符；实报 10–20ms 与「派生盘命中（数百 KB JPEG 直解）+ 模糊派生」同量级：派生盘（MediaThumbStore）跨会话持久，进程内缓存（bgCache/解码池）不跨会话——用户每次冷启 App 后首入该篇即此形态，二入（同会话）缓存直达。分段归属由本线新增 BGTIME 账在装机后逐段读定（见三），不在此以推断冒充实测。

### 1.3 计时诊断设计（先证后修的量测面）

新增 `BGTIME` 账（media 模块，DiagCoverage 已登记）：

- `BGTIME fid=… plain=<ms> derive=<ms> total=<ms>`（BgVisualLoader 落定点）：plain = load→原图到达（附件读 + 解码或磁盘派生直解），derive = 原图到达→派生发布（模糊 + 采样 + 回主），total = 异步窗口全长。失败记 `failed=1 total=<ms>`；缓存命中记 `total=0 via=cache`。
- `BGTIME settle fid=… ms=<ms>`（背景层落定点）：apply 进异步支→图面落定的间隔，即旧形态下转场首帧空态的时长（逐次实测）。

四候选段的区分法：读冷 → plain 大且 IMG present via=raw；解码冷 → plain 大且 via=disk/raw 的 decodeMs 大；模糊管线冷 → derive 大；sync 晚于首帧 → 构造已证伪（syncBackground 在 viewDidLoad、push 之前，见 1.1）。

## 二、全面排查（同型面逐面结论）

| 面 | 首入形态 | 结论 |
|---|---|---|
| 图背景篇（fill/stretch） | apply 异步支，底色占位 | **有缺口（报案面）**，本线根治 |
| 图背景篇（extend） | 同上；条带已于 fix_bg_transition_flash 改同步备妥，落定后无二次窗口 | 同根同治（窗口只剩派生段） |
| 纯色自定义背景篇 | apply 同步置底色（viewDidLoad、push 前构建期） | 无缺口（proven：全程无异步段） |
| 默认背景篇 | 同上 | 无缺口（proven） |
| 编辑器内块图/卡图首入 | ItemImageView 有设计内占位面（卡面同源色 + 图标，fix_card_skeleton_face_color），且所在页背景已正确 | 非同型：局部设计内加载态，非整页空态；不动 |
| 首页封面首入 | 首页根背景即默认根色（设计本体），封面异步呈图有其占位 | 非同型：无「错误页态」；不动 |
| 背景设置预览（MemoBgImageLayer） | 透明底 + 成图淡入（BG164），且顺带预热 4096 解码缓存（不预热模糊派生） | 非报案面（底表内预览、非页面首帧）；不动 |
| 图片页首入 | 全尺寸解码异步、页背景为其设计底 | 非同型（查看器加载语义）；不动 |

呈现入口普查：`pushEditor` 消费点 = 首页打开/新建（MomentHome）、桥导航通道（requestOpen）、关联打开回退路；`replaceTopEditor` = 关联笔记替换。两宿主入口即全部打开路径（手指/桥/关联），门设在宿主即全覆盖，无第四路。

## 三、根治（背景就绪门）

**点：`EditorTransitionHost.prepareBackground`（呈现发起前），pushEditor / replaceTopEditor 两路同门。**

- 无图篇（纯色/默认）：直行，呈现时序逐值不变、无新增记行噪音。
- 图篇且 `cachedBgVisual` 命中：记 `BGPREP fid=… ms=0 via=cache`，直行（与旧行为逐值一致）。
- 图篇未命中：以 `BgVisualLoader.loadAndSettle`（与背景层同一派生单点的新收口 API：落定回 visual、原图失败回 nil、恒主线程只回一次）备妥派生后才建承载、才 push。落定后承载层 apply 必走 via=cache 同步直达——**首帧即完整背景，构造上不存在底色帧**。记 `BGPREP fid=… ms=<实等> via=async`。
- 失败（原图缺失/坏图）：收口回 nil → 照常呈现，背景层按既有失败语义回底色。记 `via=failed`。
- 超时（1500ms，`bgPrepTimeoutMs`）：派生异常悬挂的确定性回落——照常呈现（图未就绪窗口与旧失败语义同），记 `BGPREP timeout fid=… ms=1500`（决策行，DiagCoverage decision 已登记）。实测派生量级（BGTIME 账）恒远低于此值，超时只作病理兜底。
- 编排本体零改：原 push/replace 后段逐字抽为 `proceedPush` / `proceedReplace`，门只前移发起点。

为什么不是预热或改淡入：预热（首页行按下/库加载先行派生）是启发式——覆盖不了「装机后首次冷启直开」「缓存被逐后首入」，且多图篇预热与 bgCache 80MB 成本账互斥（单张 4096 派生物可达约 50MB）；就绪门是确定性顺序保证，预热至多作其延迟优化、非正确性前提，本线不叠加。改淡入/改占位色只是粉饰空态，不合「不要猜、根治」令。等待的代价对账：等待发生在首页仍完整显示期间，同一段耗时由「转场中闪空」换成「点按后呈现同等延后」——总时长不增（派生与旧形态完全同一段工作），且桥导航通道的等在席预算（2.5s）大于门超时（1.5s），不破既有通道口径。

四维交代：

- **实时性**：派生落定事件驱动门的收口（Combine 发布直达，无轮询/定时近似；超时件仅病理兜底）；呈现不再靠「重进收敛」。
- **准确性**：门与层共用同一派生单点与同一缓存（bgCache），门备妥的即层将消费的同一 BgVisual（键 = fid + 模糊半径，内容世代令牌在派生单点内校验，失效后到达的旧派生不回存）；apply 的 via=cache 是「呈的即真值」的当场证据。
- **完整性**：失败/超时两路确定性回落到既有呈现（不丢打开动作、不吞会话）；门在飞加载器落定即释，无新增驻留。
- **可靠性**：`done` 单发守卫防落定/超时双回；加载器弱引用宿主、会话收口路径不变；决策全记 BGPREP（cache/async/failed/timeout 四路），非事件（门未等到）靠 timeout 行直接读出。

## 四、断言与验证

- **verify 新组 [213] BFE213**（静态机制锁）：门在两呈现路在位、门内构造（缓存探针/loadAndSettle/三元 async-failed/BGPREP timeout）、超时常量 1500、loader 收口 API 与 BGTIME 字面、层 BGTIME settle + applyStartAt、DiagCoverage 登记（BGTIME/BGPREP/decision/scenario token）、冷首入场景形态。负对照本地实测三组各恰红一项：摘 push 路门调用 → gate_in_push 红；BGTIME 日志字面全量改名 → loader_bgtime 红；摘 DiagCoverage 的 BGPREP 锚 → coverage_registered 红。
- **UITest 新景 `bg_first_entry_flash`**（B25-11 普查已登记）：夹具大幅深色图（1600×3600、fill 形态）；步 2 置景落定；步 3 采样器校准（合成一 tick 缺口必被抓 + 120Hz 节拍前提分立断言，沿 bg_transition_flash 同体）；步 4 冷派生计时——`MediaDecode.invalidate` 全层摘除造冷态后以 loadAndSettle 裸跑派生，断言成功且 BGTIME total>0（窗口量级实测在位）；步 5 冷/热两轮开/关帧采样（轮 1 经门 async 路、轮 2 经 cache 路），断言苍白 tick 恒零 + BGPREP 两路各 ≥1。
- 旧构建负对照（构造论证）：旧构建无门，步 5 轮 1 的 push 在派生落定前发出，采样窗内图面 alpha<0.99（状态面苍白）且底色亮度 ≈0.76 ≥ 0.65 阈值（亮度面苍白）——步 4 已实测窗口 total>0（远超一 tick 8.3ms），故旧构建该步必红；此对照随装机格在 0.9.101（无本景）与本版间以 BGTIME/BGPREP 账差读代偿（本景为本版新增，旧版无此景可跑，负对照以构造 + 计时账成立、在此明示口径）。
- 改动 Swift 文件 primary 真编译：tree 构建走 build-app2.sh 全量逐文件 primary 编译（每文件一遍 -primary-file），改动 6 文件（MomentMediaDecode / MomentImageViews / MomentEditorTransition / MomentDiagCoverage / MomentBridgeUITest / MomentSettings）全数在编译清单内、last-build.log 中 `error:` 计数 0。
- tree 全量冒烟（smoke_ios.sh）：**SMOKE ALL GREEN**——cargo test --workspace 复跑实数 324 passed / 22 suites / 0 failed（与 0.9.101 基线逐值一致）；FFI 静态库重建毕；ipa 构建毕；verify **1135 ✓ ALL PASS（组 [65]–[213]）**（基线 1134 + BFE213 净增 1，零回退；B25-11 普查 33 景含新景、DC181/DD211 单独复跑亦全过）。
- 定版 ipa：Moment-0.9.102.ipa（0.9.102 / build 129），14,136,183 B，md5 `a726983fe4ca84c6cf3661b7ffc7111b`——前台分片拉回、本地与远端 md5 逐值一致，落 `~/workspace/your_files/Moment-0.9.102.ipa`。

## 五、装机终判清单（用户装 0.9.102 后）

1. 桥跑 `bg_first_entry_flash`：全步绿——步 4 BGTIME total>0、步 5 苍白恒零 + BGPREP async/cache 各 ≥1。
2. 桥跑 `bg_transition_flash`：维持全绿（热重入无回退）。
3. Diag 抽读：真实图背景篇冷启首入——`BGPREP via=async ms=<与 BGTIME total 同量级>` 后 `BGAPPLY via=cache`（首帧完整的应用面证据）；二入 `BGPREP ms=0 via=cache`。
4. 用户目检格：冷启 App 后首次点开图背景篇——无默认色空态帧；打开响应感无异常迟滞（门等待 = 原派生时长、发生在首页画面上）。
