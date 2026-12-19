# 新建过渡闪根治（fix_create_transition_flicker）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 实报：2026-12-01 16:58，用户在 0.9.97 真机点新建笔记进入编辑页的过渡期间，首页列表卡片闪。明令全面排查根治、红线依旧。
- 分支：`fix/create-transition-flicker`（基点 main `97b390fd`），与天气区级线（`fix/native-weather-district` @ `449c73f2`、锁 [201]）同乘 0.9.98 组版；本线锁组 [202]。只落码 + 报告，不出包。
- 改动面：MomentEditorTransition.swift（在飞发布）、MomentHome.swift（NavState 接线 + 两派生点冻结 + 对账点驻留驱动）、MomentMediaDecode.swift（首页封面驻留单点 + 收编双池）、MomentDiagCoverage.swift（DC181 锚登记）、MomentBridgeScenarios.swift（create_transition 场景扩步）、verify_ios.sh（新组 [202]）。

## 一、门一 · 排查定因（当窗归因）

证据源：桥拉取的用户真机 Diag 原文（2026-12-01 当日，含 16:57 两笔用户实点新建的完整事件窗）+ 97b390fd 基线全链源码通读（创建入口 → Library.create 发布时机 → 首页 groups/行阵派生与 List 差分 → 封面面挂载与 ImageLoader 同步/异步分流 → 驻留层与双池 → 目的地构建与 TRANSITION 时序）。

### 已证（proven）

1. **新建的列表变更在 push 同回合抵达首页派生点、且在转场窗内被应用。** 两笔实点同型：`CREATE dest` 后 +6ms 落 `APP home rows derived`（listpass n=1），registry 对账 +1 −1——「今天」组折叠规则（组内 >2 且未展开只显首卡）下新建空卡恒居组首，把原首张文本卡顶出呈现集。即候选 (a) 的前半成立：变更本身在窗内发生；是否成帧取决于呈现层。
2. **窗内发生封面细胞换挂、新挂封面同步未命中、异步呈图。** Tap A（备忘 m-f63f86c8-dac）：dest +53ms 封面面 unregister `cover:att-90e77a64-3bf`、+56ms register `cover:att-uitest-b0`；该面 `IMG present fid=att-uitest-b0 via=disk ms=68 sync=0`（dest +128ms）——同步池未命中，走磁盘异步路 68ms 才出图。转场窗 `TRANSITION anim=619ms` 内，该卡以占位面（骨架/品红缺图面）呈现约 2–4 帧后跳实图 = 用户所见之闪。候选 (b) 的机制成立，但身份 churn 的具体形态是「呈现集边界平移一格」（折叠顶替 + 列表重挂载），不是行 id 本身不稳定（行 id = memo.id、注册表 owner 稳定，均已核）。
3. **触发源是新建的列表突变、不是 push 机制。** 对照面：纯打开（kind=open）可清晰界定的窗口内零封面面 churn（如当日 guide 打开窗）。返回过渡同查：返回时编辑落盘的变更同样在 pop 窗内可抵达派生点（同机制面），但返回方向用户未报闪、且编辑页在 pop 时仍在席，波及面以本线冻结的统一释放口径一并覆盖（见 §二腿 T 的作用域）。
4. **封面池驻留只是尽力而为、无声失效。** `att-90e77a64-3bf` 当日 3 次首页挂载全 via=disk；`att-uitest-b0` 在 cover 池命中与 disk 间交替；逐出记行每 32 次才落一行（标准池当日见一条 `IMG cache evict total=32`、封面池零行，即封面池至多 31 次逐出完全不可见）。0.9.93 的封面双池治的是编辑器块图与封面互逐，池内驻留本身仍是 NSCache 尽力语义——呈现连续性不能押在它上面。
5. **排除项**：(e) model=203ms 异常档 = 当日场景首建的进程预热（发生在 dest 之前、与用户实点无关；实点 model=0–3ms）；(d) 编辑器构建在 push 前同步完成（TRANSITION build=1–3ms），窗内首页归组恰 1 趟且即新建自身那趟，无目的地构建波及的全树重演；(c) 用户实点 listpass 恒 1，①的双 pass 属场景冷启形态、非实报路径；背景层窗内 BGAPPLY/BGBAND 均为编辑器面的正常账（BG173 已治面只对账、值正常）。

### 推断（inferred）

- List 差分在 push 窗内落地 + 转场重挂载（re-parenting）的布局趟，使挂载细胞范围在呈现集边缘平移一格（att-90e77a64 出、att-uitest-b0 入）——Diag 无列表帧采样器，未做帧级直证；但换挂的注册签名与时间戳（dest +53/+56ms）与闪的窗口逐项吻合，且根治双腿对此推断的两种子形态（差分驱动 / 重挂载驱动）同时收口（§二）。

### 规模关系

- 用户现库 26 篇 / 5 组。机制与库规模无关：折叠呈现下单格边界 churn 即成闪，13 篇档同理；100/1000 篇档下行派生本体成本由既有增量归组缓存承担（本线未动），冻结成本 O(1)（回快照引用），驻留集只随「呈现集」（折叠态 ≤ 组数、展开态 ≤ 可见行数）走、成本由 pinCostLimit 256MB 既有上限封顶，超限按既有语义优雅降级为池命中。

## 二、门二 · 根治（双腿，呈现时机与呈现连续性各收口一处）

### 腿 T — 转场窗冻结首页派生（呈现时机）

- `EditorTransitionHost` 新增在飞发布：`onFlightChange` 回调 + 会话令牌 `flightSession`；`pushEditor` 在 `pushViewController` **之前**置 true（新建的库变更发布与 push 同回合，在飞标记必须先于回合内任何派生求值在位）；转场 coordinator completion 的 completed 与 cancelled 两分支、无 coordinator 直落路径均清；`endSession` 兜底清（结构性后手：会话收口时其转场必已落定；不加看门狗定时器，Transition 文件不新增 Diag 行）。
- `NavState` 新增 `@Published var editorFlight`，init 内接线宿主回调（editorHost 为带默认值的 let、初始化先于 init 体，次序成立）。
- 消费点恰两处（首页派生的全部出口）：`groups` getter 在 `nav.editorFlight && groupsCache.key != nil` 时回上次归组快照；`listRowsDerived` 在冻结且行阵快照非空时回 `PresentMarkStore.lastRows`（非冻结派生每趟回写快照，与 lastDerivedSig 同盒同例）。
- 设计依据：0.9.50 定案本有「新行插入不与转场共演」之意，旧 `disablesAnimations` 事务只禁动画、未禁差分的布局应用——冻结是把该意图补完，不是新行为。落定后首趟派生按现行库一趟呈现全部在飞期变更，**最终状态逐值不变**；新建 settle 既有护栏（段 ≤2000ms / pass ≤5 / 正文 pass ≤10）均为上界，冻结后 settle 的 listpass 可读 0 或 1（completion 与 settle 快照的竞速），仍在护栏内（见 §四注记）。
- 作用域：`replaceTopEditor`（关联替换、同步无转场窗）不入冻结；搜索/展开等用户在首页的自发操作不经 push、不受影响；在飞仅 push 的动画窗（约 0.6s），其间首页本就被编辑器覆盖滑入、不可交互。

### 腿 P — 呈现集封面驻留（呈现连续性）

- `MediaDecode.updateHomeCoverPins(fids:library:)` 单点：主线程收敛、保序去重、**集未变恒空转**；集变时旧集整集注销（pinSessionEnd）、记行 `IMG homepin set n=<数>`、新集 pinSessionBegin + prefetch 同集同调（与编辑器会话同序，prefetch 的 pinSettle 收口保证面加载挂等有界）。属主为独立令牌（homePinOwner），与编辑器会话令牌并存、同键多属主语义不变。
- 驱动点 = `ListView.syncRowRegistry()`（呈现行集对账单点，根视图 onAppear + rowSyncSignature onChange 触发）：以呈现行中图卡的封面 fid 集（呈现序、经既有 coverPair 解析）调用。ListView 离场**不**摘驻留——驻留须跨编辑/设置往返存活，转场与返回的窗口正是其保护面。
- `pinSessionBegin` 收编改读双池：standard 优先、cover 兜底（驻留键不含 lane、同 fid 同桶双桶同值 2048，封面面产出的解码与块面同键同图；收编只问同键图在否）。**与 AJ194-2 的关系**：该锁的字面判据（`laneCache(lane: .standard)` 于 MDEC 恰一）守恒、抽段实跑仍绿；其语义（收编不落空）在双池形态下由「读对池」扩为「两池皆问」，属有意扩围，0.9.98 组版判读时请一并过目。
- **只登记 fid 封面**：URL 封面不入驻留集（无 prefetch 兑现者、pinWait 会悬挂），维持呈现层自有异步路，与编辑器预取口径一致。
- 效果：呈现集封面被强持 + 预热后，任何重挂载（转场窗内细胞重挂、返回重挂、滚动回挂）恒探针先行命中、同步直达（via=pin），占位面不再出现；驻留同时消除封面池的静默逐出面。

### Diag 与覆盖登记

- 新记行 `IMG homepin set n=<数>`（仅集变时落行，对账恒频调用不刷屏）；已登记 MomentDiagCoverage media 模块锚（DC181 普查双向对账实跑绿，见 §三）。腿 T 不新增记行（冻结是呈现时机、无新结果面；在飞状态可由既有 TRANSITION 行与 rows derived 行的时间关系判读）。

## 三、门三 · 断言与验证

- **verify 新组 [202]（CF202，11 项段检）**：flight_decl / flight_push_order（置位先于 pushViewController、push 段内清位 ≥2）/ flight_endsession / nav_wiring / freeze_groups / freeze_rows / homepin_def（集变门 + end→begin→prefetch 同序）/ homepin_drive（对账点调用 + coverPair 解析）/ adopt_dual_pool（双池兜底 + AJ194-2 字面恰一守恒）/ dc181_anchor / scene_leg（场景含同回合腿与两窗扫断言名）。总判清单已补 [202]；[201]（天气线 WD201）合流时置于 [200] 与 [202] 之间，总判序随合流对账。
- **负对照（变异自证，对源码副本逐个变异、抽段实跑）**：摘 NavState 接线 → nav_wiring 恰红；摘行阵冻结 → freeze_rows 恰红；摘归组冻结 → freeze_groups 恰红；摘对账驱动调用 → homepin_drive 恰红；摘 push 前置位 → flight_push_order 恰红；收编兜底改回 standard（字面变 2）→ adopt_dual_pool 恰红（且 AJ194-2 同红、为预期连带）；改 DC181 锚名 → dc181_anchor 恰红。其余锁在各变异下保持绿（恰红一族、无串扰）。
- **抽段实跑（本机口径）**：自 verify_ios.sh 切段组 harness 实跑 [178] SK178 全项 ✓、AJ194-2 ✓、[181] DC181-1/2 ✓（含新锚双向对账）、[202] CF202 全 11 项 ✓。worktree 无构建产物，全量 verify 的产物组按预期红（历线同口径），全量过门留 0.9.98 tree 冒烟。
- **真类型检**：全部改动 Swift 文件（MomentEditorTransition / MomentHome / MomentMediaDecode / MomentDiagCoverage / MomentBridgeScenarios）以 build-app2.sh 各自 primary 编译块原参数（本机 ~/ios-native 工具链）逐个真编译，零 error。
- **场景扩展**：create_transition 新增「同回合新建+打开窗扫」步——先关编辑器回首页，再一步内背靠背 createFixture + BridgeEditorTools.open（同回合抵达 = 用户实报路径的场景同形），待 TRANSITION 行落后扫窗 (CREATE dest, TRANSITION]：断言 `window_no_rows_derived`（窗内 APP home rows derived 零行）与 `window_no_cover_register`（窗内 cover 面 register 零行）。第二夹具照 createFixture 惯例登记清理。此步为见证级（旧版是否复现取决于引擎步间的交错），机制硬锁在 [202]。

## 四、注记与残余面

- settle 的 listpass 在冻结下可为 0：settle 快照若在落定后首趟首页派生之前取数，CREATE settle 行的 listpass 读 0——语义为「转场窗内零 pass、变更推迟呈现」，非回归；既有护栏全为上界、不受影响。装机判读时见 listpass=0 勿误判。
- 驻留集整集刷新：集变时同键（新旧集共有）的驻留图会经历 end 摘除 → begin 自池收编（或 prefetch 重解）的瞬时过程；已挂载面持有自身图不受影响，仅新挂载面可能短暂走 pinWait/异步（有界）。集变频率低（新建/删除/展开/搜索），接受此形态，未做差量登记（pinSessionBegin/End 的整集语义为既有单点，不为本线分叉）。
- 冻结的波及面已普查：groups/listRowsDerived 是首页派生的全部出口；body 的其余读点（页眉、搜索胶囊、浮动钮）不经行阵、不受冻结影响；在飞期编辑器内触发的库变更（桥写）同样推迟到落定呈现，与用户路径同口径。

## 五、装机判读序（0.9.98 组版后）

1. 真机点新建：过渡全程首页卡面无闪（封面不跳占位、新卡不与转场共演）；Diag 应见：CREATE dest 后至 TRANSITION 落定的窗内**无** `APP home rows derived`、**无** `UITEST face image.item register instance=cover:` 行；落定后一趟 derived 呈现新卡。
2. 封面判读：回首页后呈现封面 `IMG present … via=pin sync=1`；`IMG homepin set` 行随呈现集变化落行（首次进首页、展开组、新建带图卡入呈现集时各一）。
3. 同回合场景：桥跑 create_transition 全绿，含新增窗扫步两断言。
4. 大库档抽验：100 篇档（及可及时 1000 篇档种子）重复 1–2，判读同上；驻留集 n 随呈现集走、不随库规模涨。

## 六、合流注记（0.9.98 组版）

- 本线与天气线改动面不重叠（天气线：MomentWeather.swift + verify [201] 段）；verify 总判清单两线各补一位（[201]/[202]），合流时按 [200] → [201] → [202] 序对账，期望计数 1107 + 4（[201]）+ 1（[202] 组 ok 行；CF202 子项为组内行）——以组版冒烟实数为准。
- tree 冒烟前注意：本线无语言包键集变更，无需 cargo clean -p moment-web（0.9.97 教训面不适用）；verify [202] 的 TRANS/DCOV 变量在主脚本内为中段定义、组位置在文件尾，无前置依赖问题。
