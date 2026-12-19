# 设置步 4 见证红四轮裁定：产线迁模型层（fix_settings_step4_witness）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


0.9.82 装机复跑 `settings_surface_roundtrip`（runId
147226f6-7b55）：步 1–3 全过，步 4 仅
`return_diag_witness` 红（expected `SET route
->(root)` in step window / actual missing），步
5–7 被截停未跑。本线裁定归属并落码，基线
1944d80（0.9.82）。前轮报告：
fix_bridge_return_step4_adjudicate（BR152，
0.9.81 组版编号；驱动改判批）。

## 一、现象与证据面（本轮新证：装机 run 记录 + Diag 直拉）

- 步 4 断言实读（uitest_get_result 直拉）：
  `bridge_page_present` 绿、`bridge_state_
  readable` 绿、`bridge_returned_to_root`
  绿——actual 三元组 = `route= bridgeSurface=
  absent dest=surface_absent`。`route=` 即
  routeRead 支一命中：**根面在席、route 状态
  直读为 ""**，回根是直读事实、非支二旁证
  合取。步 waitMs=821（开桥 + 读态 + dismiss
  + 回根 poll 全程，未触 5s 超时）。
- 同景 `SET route` 时序（diag_search 直拉）：
  `…7653684 ->(root)`（用户 13:47 手动返回、
  与本景无关）→ `7670097 ->weather`（步 2）
  → `7670211 ->diag`（步 3）→ `7670429
  ->bridge`（步 4 开页）——**其后无 ->(root)**。
  步 2/3 收尾的 closeRoute 模型写 nil 同样无
  (root) 行（weather→diag 间隔 114ms、模型读
  已为 ""）：本景全程每一次 →nil 迁移都无行，
  每一次开页/换页迁移都有行。
- 真人对照（同尾序全量）：gestures/recycle/
  bridge/diag 各腿真人节奏返回均成对落
  `->(root)`（如 1796013827078 ->bridge →
  1796013828435 ->(root)；1796014330678
  ->bridge → 1796014533879 ->(root)）——产
  线在真人节奏下工作正常。

## 二、代码面通读（四路逐项对账）

1. **桥面 dismiss 接线**（MomentBridgeSettings
   .swift）：条目注册挂 BridgeSettingsView 本
   体根（ChromeView）的 .background 锚，与返
   回钮同在该视图；动作闭包 `"dismiss": { _ in
   dismiss() }` 捕获的 `@Environment(\.dismiss)`
   与返回钮 `onBack: { dismiss() }` 是同一环
   境值、同一调用。注册点/实例绑定（instance
   "-" 为全册通例）/调用对象全对账无差。
2. **场景步 4 驱动**（MomentBridgeUITest
   .swift bridgeStep）：guard 取桥面条目 →
   `bridge.actions["dismiss"]?(nil)` → poll
   rootReached → 读 windowEntries 判 witness。
   调用方式、时序（开页 poll 落定后才驱动）、
   前置状态均无误；stepStart 由 runner 逐步
   重置（步窗即步 4 本窗），dismiss 在窗内发
   生，窗界排除。
3. **DiagLog 节流语义**（MomentDiag.swift）：
   `log()` → `appendEntry` 在主队列**同步入
   环**（`today` 内存环）；1s 节流
   （schedulePersist）只延迟 `today.json`
   **落盘**，error 行即刷亦是落盘口径。
   `windowEntries()` 读内存环（ts ≥
   stepStart）——**节流不可能吞 witness 的
   行**：行若产生，必同步在环、必在窗内可
   读。此路排除（proven）。
4. **产线本体**（MomentSettings.swift）：
   `SET route` 行原由根面 `.onChange(of:
   nav.route?.id ?? "")` 产生——视图生命周
   期消费者，其触发系于根面（SettingsView）
   的渲染/更新周期，不是 route 写入事件本
   身。route 的全部写入点普查：行点按、
   自检锚动作、navigationDestination 转发
   绑定 setter（`set: { nav.route = $0 }`，
   系统 dismiss 回写经此）——恒过
   `SettingsNav.route` 一个 setter。

## 三、裁定（证据分级）

### 主归属：见证产线实现缺陷（Diag 打点面）

1. **返回真发生**（proven，§一）：根面在席
   直读 route="" + 桥面注销 + 821ms 收口
   ——BR152 的驱动改判（桥面 dismiss）在现
   行构建上真实生效，`bridge_returned_to_
   root` 为支一真绿。桥面动作非空壳、非接
   错对象；场景调用无误。任务预设的两支
   （桥面缺陷 / 场景量法）本轮均不成立。
2. **行真缺失**（proven，§一/§二.3）：witness
   窗内与跑后尾序均无该行；入环同步、节流
   只关落盘——不是读面/时序问题，是**该迁
   移根本没被产线记下**。
3. **产线采样差**（事实 proven、内部机制
   inferred）：onChange 消费者只在根面更新
   周期采样到值变时落行。本景形态 = 开页
   →换页→换页→dismiss 在约 1.3s 内连续发
   生、根面全程被覆盖/处于转场中：开页与
   换页迁移（目标页构造迫使根面参与更新）
   皆落行，→nil 迁移（步间模型写停留、步
   4 终局 pop 在同一连续覆盖期内完成）皆
   不落行；真人节奏下根面落定、变化经揭示
   渲染被采样，故成对落行。确切内部触发
   （更新合并 / 覆盖期基线值静默同步 / 重
   装初值，三候选）不可知、不猜测落码——
   三候选下修法同立：产线不得系于视图生
   命周期。
4. **导航行为本身无缺陷**（proven）：回根
   以状态直读坐实；产品返回路径（真人
   dismiss）全通且落行。缺行纯属打点面，
   无用户可感影响。

### 对 BR152 的关系

BR152 的驱动改判与判据设计**不推翻**：判据
（逐步窗内须见 `SET route ->(root)` 全等行）
强度正确——它本轮正确地把「产线不可靠」与
「返回未发生」分了开（若无此见证，步 4 会以
支一真绿收口、产线缺行永不暴露）。其 §六决
策树「witness 红而 returned 绿 → 查 onChange
接线」一支于本轮精确触发，本裁定即该支续
查结论：接线在位（BR126-4 源级锁绿），坏在
接线所挂的消费者语义。

## 四、落码（产线迁模型层单点，判据一字未动）

1. **MomentSettings.swift**：`SettingsNav.
   route` 加 `didSet`——id 真变即以原文
   本落 `SET route -><id|(root)>` 行（同
   值写守卫 `guard oldId != newId`，序列
   恒为真迁移序）。此 setter 是全部写入
   的唯一通道：行点按与锚动作直写、系统
   dismiss 经转发绑定回写、closeRoute 模
   型写——无一例外，写时落行、与根面是
   否在席/渲染无关。
2. 根面 `.onChange` 产线**整组退役**（不
   留双产线：同迁移双行会污染序列判读），
   原位留沿革注指向新产线。
3. 场景侧**零改动**：witness 断言、步窗、
   windowEntries 读面、bridgeStep 驱动全
   原样。产品行为零变化（仅 Diag 行的产
   生时点由渲染时改为写时；行文本/映射逐
   字同前）。附带变化：步 2/3 的 closeRoute
   收尾今后亦落 (root) 行——日志序列自此
   逐迁移完整，属打点面如实化、无消费者
   依赖旧合并序列（全仓 SET route 消费者
   仅 witness 与 verify 锁，已普查）。

## 五、断言与自检

- **BR126-4 改判**（沿革注于 verify [126]
  块头）：自「onChange 产线在位」改判
  「产线在 SettingsNav setter 单点
  （didSet + oldValue + 行文本 + (root)
  映射）且 onChange 产线零残留」；判据
  强度不变。
- **新组 [161] SW161-1..3**：全树单产线
  （`"SET route ->"` 字面全 app 恰一处
  且在 MomentSettings.swift）/ 写时形态
  （didSet + id 变化守卫 + (root) 映射）
  / 见证判据原样（bridgeStep 全等匹配 +
  逐步窗 + 内存环读面未动）。组号沿革：
  本组在线内自编 [160] SW160（0.9.82
  尖组至 [159] 的下一席）；0.9.83 组版
  按合流序顺延改判 [161] SW161（[160]
  归回收页多选 RM160），锁值/判据不动。
- **负对照三件（变异副本、已实跑）**：
  NC-A 摘 didSet 产线 → BR126-4 红 +
  SW161-1/2 红（SW161-3 不受扰）；NC-B
  回植 onChange 双产线 → BR126-4 红
  （residue）+ SW161-1 红（计数 2）；
  NC-C witness 全等改弱 → SW161-3 恰
  红。三件还原后全绿。
- verify 全量对账：基线 1944d80 本机
  **940 ✓ / 6 ✗**（6 红皆产物缺失环境
  红）→ 本线 **943 ✓ / 6 ✗**，红集逐字
  同集，绿增量恰 SW161 三行（BR126 组
  以改判形态恒 1 行绿）。swiftc -parse
  改动文件过。
- 类型面注记：didSet + @Published 同构
  小样在本地工具链缺项目模块面未能独
  立 typecheck（parse 不查类型）——按
  项目惯例，类型证明随 0.9.83 组版
  tree 构建段落定；形态为标准 Swift
  属性观察写法、无自创语义。

## 六、装机复跑判读口径（0.9.83 装机后主线执行）

前置同前（Moment 前台、桥连通、scopes
三权）。

1. 跑 `settings_surface_roundtrip` 全景。
   收口判据：**七步全绿**——步 4
   `bridge_returned_to_root` 绿 ∧
   `return_diag_witness` 绿 ∧ 步 5–7 首
   次补跑全过（步 5–7 自 0.9.80 起被步
   4 截停、从未在现行形态下跑完，本轮
   一并收）。
2. 同窗 `SET route` 序预期形态（新产线
   口径）：步 2/3 腿内将见 `->weather →
   ->(root) → ->diag → ->(root) →
   ->bridge` 的逐迁移完整序，步 4 窗内
   见 `->(root)`（dismiss 经绑定回写
   nil 时落行）。序列较旧形态多出步间
   (root) 行是产线如实化的预期形态、
   非回归。
3. 若步 4 仍红，按序定界：
   - witness 仍 missing 而 returned 绿
     → didSet 产线未在装机包内生效：先
     核包版与 SW161 锁对应源码是否入
     包（组版构建段），再回本报告续记
     ——此形态推翻「写入恒过 setter」
     前提，属新证据。
   - returned 红 → 回 BR152 §六决策树
     （驱动层/导航栈宿主层），与本线产
     线无关。
   - 步 5 以 root not reached 收步 →
     步 4 已真回根时 ensureSettingsRoot
     应走快路；仍失败按其 note 三元组
     同口径定界（BR152 §六.3 沿用）。
