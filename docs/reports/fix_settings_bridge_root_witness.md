# 桥腿回根读数 route=none 定因与根治（fix_settings_bridge_root_witness）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


0.9.74 装机桥验收红格二：`settings_surface_roundtrip` 步 1–3 全过，
步 4 `bridge_returned_to_root` 红——期望 `route=""`、实际 `route=none`；
步 5 语言腿未跑到。本批定因并从根修，基线 dd23e52。

## 一、现象与证据面

- 场景步表（MomentBridgeUITest.swift，UITestScenarioSettings）：步 4 =
  bridgeStep——`openBridge` → 桥面在席/状态可读断言 → 根面条目
  `closeRoute` → 轮询 `ctx.state("settings.view","route") == ""`（5s），
  轮询结果即断言 `bridge_returned_to_root`（3450e93 引入，0.9.74 为其
  首次装机跑），actual 以 `?? "none"` 渲染。
- 步 5「未跑到」无独立证据价值：运行器 `runSteps` 步失败即停步转收尾
  （MomentBridgeUITest.swift runSteps 段），步 4 红后步 5–7 不执行。

## 二、定因（分级）

### proven

1. **none 是注册表条目缺席，不是路由值。** `ctx.state` =
   `UITestRegistry.shared.entry(id:instance:)?.state[key]?()`
   （MomentBridgeUITest.swift:388-391），仅条目缺席或键缺席时返回
   nil。`settings.view` 全仓唯一注册点（MomentApp.swift:23876）的
   state 恒带 `route` 键、闭包为 `{ nav.route?.id ?? "" }`（:23905，
   返回非 Optional）。故末读 nil ⟺ 读数时刻根面条目不在注册表。
   **期望 `""` 没写错——`""` 与 none 不是同态两读**（候选三排除）。
2. **现象先于一卡式重构，非单卡漂移。** 0.9.71 装机已实见桥腿后根面
   不可达（fix_bridge_verify_followups.md §四：步 5 guard 取不到
   `settings.view` 以 surface_missing 收步，当时已注「回根为何慢/未
   落为 unknown」）。9fcfe75（一卡式）未触 MomentApp.swift、未触
   bridgeStep 读法（git show --stat：仅 MomentBridgeSettings /
   UITest 三态腿 / CappedScroll / verify / 报告）——**候选二排除**。
   新断言只是把既有现象报到了正确步位。
3. **导航模型层回根权威成立。** `closeRoute` 与 `openBridge` 为同一
   条目、同一 `@StateObject SettingsNav`（MomentApp.swift:23594、
   23892、23901）；全仓 `nav.route` 写入点仅三类——行点按
   （:23713–23791）、目标绑定 setter（:23844）、锚点动作
   （:23880–23901），无任何回写者。openBridge 经同路径生效
   （bridge_page_present 过）⇒ closeRoute 后模型层 `nav.route`
   必为 nil。
4. **条目缺席专与桥腿绑定，非「被覆盖即注销」通例。** 同跑步 2 天气
   腿在席读 `route=="weather"` 成功——根面条目被天气子页覆盖时在席
   且读数正确。注册语义为 updateUIView 注册 / dismantleUIView 注销
   （MomentBridgeUITest.swift:99-146）；本轮询 100ms × 5s 全灭 +
   末读 nil，缺席持续 ≥5s，非闪烁。
5. 帧处理与分发全程回主队列（MomentBridge.swift:822-824
   handleFrame hop + :841 dispatch；recordCall 于主队列写
   @Published，MomentBridgeTools.swift:152）——后台发布污染视图
   树的候选亦排除。`revalidatePairing` 已配对时为 no-op
   （MomentBridge.swift:1075-1083），桥页 onAppear 无导航副作用。

### inferred

6. 条目持续缺席 ⇒ 桥目标呈现/退出时段内，设置根锚点的平台视图被
   dismantle 且窗口内未重建（由 4 + 注册语义推断）。锚点宿主口径与
   home.view 同式（同为 `.background(UITestAnchor)` 于根内容），无
   落点差可归因。

### unknown

7. dismantle 的确切 SwiftUI 内部触发时序；以及 **app 视觉层是否真
   回根**——现仪器在桥腿恰好失明，测不到。三界可由旁证面区分（见
   §四复跑口径）：真回根 = 桥面注销 ∧ dest=settings；停桥页 = 桥面
   在席；整栈回首页 = dest=""。0.9.71「停在桥子页」的验收观察与本轮
   模型层证据（3）之间的完整图景，因两轮仪器同盲，无法回溯定界。

**结论**：缺陷层 = 探针回读面（仪器）。期望无错、单卡无涉、app 导航
模型无 proven 缺陷。故本批只修仪器层，不动产品导航代码；app 侧是否
存在视觉层缺陷，由复跑三元组定界后再立线（口径见 §四）。

## 三、根治（仪器层，MomentBridgeUITest.swift）

1. **三态读 `routeRead`**：面在席读 route 值；面缺席回显式令牌
   `surface_absent`（与 route 值域不相交）。缺席不再渲染成路由读数，
   且缺席支绝不回 `""`——仪器缺席永不伪装成回根（防伪绿为锁点）。
2. **回根见证 `rootReached`**：回根是导航事实，改经寿命独立的通道
   判定，不再单押根面条目一条通道。两支各自充分——支一：面在席且
   route=""（直读、原口径不放宽）；支二：面缺席时旁证合取——桥面
   已注销（不在桥页）∧ home dest 仍为 settings（未被整栈弹回首
   页）。面在席且 route 非 "" 恒不成立。三界内 app 未回根的形态
   （停桥页/回首页/路由未清）全部仍红，无放水面。
3. **桥步 actual 改见证三元组 `witnessText`**：`route=<三态读>
   bridgeSurface=<present/absent> dest=<dest 读>`，红时自分类。
   expected 改判为 "returned to settings root after leg"（原
   `route="" after leg` 随旧读法退役）。
4. **`ensureSettingsRoot` 判定不放宽、失败留痕分类**：语言腿须经根
   面条目本体驱动，仍以面在席且 route="" 为准；失败时 Diag 留痕
   （步记录 UITEST 前缀收录）带三元组与 `rootReached=` 分流值，语
   言腿 note 同步带三元组——已回根而面缺席（仪器态）与未回根
   （app 态）不再同文混报。

## 四、断言与自检

- verify 新组 **[115] BR115**（0.9.75 合流改判、原 [98] BR98；段切分普查，限 UITestScenarioSettings
  段）：三态读在位/缺席令牌/缺席支不回空/none 渲染零残留；见证两
  支与两旁证（桥面注销、dest=settings）各在位；桥步轮询用见证、
  actual 带三元组、旧 actual 零残留；前置驱动保留 + 留痕分类在
  位；语言腿 note 带见证；`surface_absent` 引号字面普查 ≥4。
- **负对照三件（副本变异、已实跑）**：① 桥步轮询改回裸
  `route==""` → 恰红 `bridgeStep does not poll witness`；② 摘
  rootReached 的 dest 旁证 → 恰红 `rootReached dest witness
  missing`；③ routeRead 缺席支改回 `""` → 恰红三条（令牌缺失/
  缺席支回空/普查 3<4）——防伪绿锁点生效。
- Swift 语法：本机 swiftc -parse 全过（仅语法面，真编译归组版冒烟）。
- verify 全量双跑对账（基线 dd23e52 独立 worktree vs 本分支）：
  基线 805 ✓ / 6 ✗，本分支 806 ✓ / 6 ✗；ok 集差恰为 +BR115 一
  行、零丢失；红集逐字一致（6 条皆无构建产物类环境红）；棘轮
  PD73 两侧同值（CNT=406 / PRES=1408 / FLOOR=34），零增量。
- 矩阵登记：plan_selftest_coverage.md §4.16 增补记录（合流时 §4.15 已归红格一增补、本节顺延）。

## 五、桥复跑口径（主线并入后安排）

1. 前置：Moment 在前台、桥连通（linkState=connected、scopes
   read+write+ops、manifestHash 与当版对账）。
2. 跑 `settings_surface_roundtrip` 全景七步：步 4
   `bridge_returned_to_root` 转绿 + 步 5 语言腿补跑全过
   （language_page / lang_switch_renders / lang_restored）为收口。
3. 若步 4 仍红，读其 actual 三元组定界，不再猜：
   - `bridgeSurface=present` → app 真停桥页，另立 app 导航线
     （查嵌套 navigationDestination(isPresented:) 退出时序）；
   - `dest=""`（且 bridgeSurface=absent）→ 设置整栈被弹回首页，
     同上立 app 线（双层 isPresented 连带退出方向）；
   - `route=surface_absent` 且余两元为 absent/settings →
     rootReached 支二应已判绿，若仍红则三元组与谓词矛盾，先查
     谓词接线（verify BR115 已锁源级形态，运行级矛盾即新证据，
     回本报告续记）。
4. 步 5 若以「root not reached」收步，读 note/Diag 的三元组与
   rootReached 分流值同口径定界（=1 为仪器缺席态续查、=0 为
   app 未回根并入 3 的 app 线）。

## 六、组号注记

本组原取 [98] BR98；并行线 fix_image_item_face_registry 亦占
[98]（IF98）——0.9.75 合流定案：主线 [98] 已归拆分 B2 GS98，
两组一并改判——IF98 → [114] IF114、本组 → [115] BR115，汇总
行同步增列 [114][115]，三 [98] 不共存已解。
