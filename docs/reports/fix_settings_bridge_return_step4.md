# 桥腿回根 step 4 再红定因与根治（fix_settings_bridge_return_step4）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


0.9.76 装机复跑 `settings_surface_roundtrip`（uitest runId
b26aa871-f413，2026-11-29 21:55）：步 1–3 全过，步 4
`bridge_returned_to_root` 再红，actual 三元组
`route=surface_absent bridgeSurface=present dest=surface_absent`。
前批（fix_settings_bridge_root_witness）§五决策树对此三元组已
预判分支——「app 真停桥页，另立 app 导航线（查
navigationDestination(isPresented:) 退出时序）」。本批即该线：
基线 main 96e1b47（0.9.76 尖），判读口径沿前批三分法，结论以
本轮证据重立。

## 一、现象与证据面

- 场景步表（本轮 run 结果）：步 1 设置根与四节 ✓、步 2 天气字
段往返 ✓、步 3 诊断自动删除 + 日志页 ✓；步 4
bridge_page_present ✓、bridge_state_readable ✓
（link=connected scopes=ops,read,write）、
bridge_returned_to_root ✗，waitMs=5166（5s 轮询全窗耗尽）。
步失败即停步，步 5–7 未跑（运行器既有口径，无独立证据价值）。
- Diag 同窗（21:55:14.357 run begin → 21:55:21.396 run end，
diag_search SET/BRIDGE/UITEST 三查对账）：
- 21:55:15.794 `SET settings enter`（步 1 入设置）；
- 21:55:15.910 `SET weather enter`（步 2，单次）；
- 21:55:16.243 `SET settings enter`（步 3 诊断腿回根后根面
再现——回根在同跑内被独立通道实证）；
- 21:55:16.283 与 21:55:16.360 `SET bridge enter` 两次
（间隔 77ms，步 4 桥页呈现初期）；
- 其后至轮询终点（21:55:21.373）无任何 SET 行——根面 onAppear
不再触发、桥页无退出行。
- 终读三元组：桥面锚在席（settings.bridge 已注册）、根面锚与
home 面锚缺席。

## 二、定因（三分，逐项给证据）

### proven

1. **见证无残余问题（排除三分之三）。** BR115 三元组与注册表
之外的独立通道互证：根面 onAppear 打点（`SET settings
enter`）在诊断腿回根时如期再触发（21:55:16.243），桥腿全窗不触
发；桥面在席与 `SET bridge enter` 行同向。前批见证本轮按
设计完成分类——缺席不再伪装成路由读数，且本三元组恰命中
前批 §五预判的 app 分支。见证层结案。
2. **场景驱动无缺陷（排除三分之二）。** 桥步与天气/诊断腿同
驱动面：根面条目具名动作（openX/closeRoute）直写
SettingsNav，与 SetRow 点按同体；步进引擎与步体全程主队
列（MomentBridgeUITest.swift runSteps 段「引擎与步进都在
主队列」）。诊断腿刚以同一 closeRoute 回根成功（证据见
§一 21:55:16.243 行 + 步 4 guard 取到根面在席）；桥步序列
（openBridge → 等桥面在席 → 读态 → closeRoute → 等 5s）
与各腿同形，无多余驱动、无写错对象：closeRoute 与
openBridge 为同条目同闭包集、同一 nav 对象，而
openBridge 已实证生效（桥面在席断言过、状态可读）。
3. **导航模型层无缺陷（承前批 proven 3、本批复核现行
代码）。** MomentSettings.swift 现行写入点仍仅三类：行点
按（405–483）、目标绑定 setter（改判前 535–536）、锚点动
作（571–594），无回写者。桥页本体不持 nav：其
onDisappear 只复位 confirmRevoke（MomentBridgeSettings
.swift），onAppear 的 revalidatePairing 已配对时严格
no-op（MomentBridge.swift:1075 guard 含!isPaired，本批
复读确认）——桥页离开钩子不拦返回、进页钩子无导航副
作用。
4. **缺陷层 = 设置栈呈现层（app 侧，本批新立）。**
closeRoute 写 nav.route=nil 后 5s 全窗：桥面锚持续在席、
根面 onAppear 不再触发——呈现层没有把路由清空翻译成退
场。呈现形态 = `.navigationDestination(isPresented:)`
派生布尔绑定（get: route!= nil / set: 仅 false 写 nil）
+ 目的地内容由 switch 现读 nav.route 构造：呈现态有两份
表示（派生布尔与路由值），目标页构造不经 item 值而经当
轮 body 现读。同跑天气/诊断目标以同形态可回，故缺陷是
「本形态 × 桥目标」的组合，非形态全域失效。
5. **桥目标专属相关项（同跑对照）。** 本跑全部目的地中唯桥
页 onAppear 触发两次（21:55:16.283 / 21:55:16.360）——呈现初期目标
页被构造/附着两次（构造身份抖动）；天气页单次（21:55:15.910）。
桥页是设置族中唯一观察 BridgeCoordinator 的目标页，设
置根面自身亦观察同一协调器（桥行 meta 派生）——协调器
发布面与根面/桥页双面相交，亦为桥目标独有。

### unknown

6. 呈现层丢退场的确切 SwiftUI 内部时序（双次构造与丢退场
的因果方向、绑定与导航控制器的关联在哪一步脱落）——本
批不猜测落码。根治以消除可疑通道本身为口径（双份表示 →
单份、现读构造 → item 构造），并新增路由迁移打点，使复
跑能定点区分「写未落 / 写已落而呈现未退」（见 §五）。

### 与前批结论的关系

- 前批「0.9.74 红 = 探针回读面（仪器）」对 route=none 读数
的定因**不推翻**：none 仍只是条目缺席的渲染，本轮三元组
是新仪器下的新读数。
- 前批 §二.7 留的 unknown（app 视觉层是否真回根）本轮
**定界为未回根**（proven 4）；前批「app 导航模型无
proven 缺陷」**细化**为：模型层无缺陷、呈现层有缺陷。
前批 §五决策树对本三元组的预判命中，本批即其指定的 app
导航线。

## 三、根治（app 单点，MomentSettings.swift）

1. **目的地改 item 形态**：`.navigationDestination(item:)`
+ 转发绑定（get: nav.route / set: nav.route = $0），目
的地内容改 switch item 值构造。呈现态即路由值本身（单
份表示、无派生布尔可失同步）；目标页由 item 值构造
（身份随 item，不经当轮 body 现读）；route=nil 即退
场。Sub 枚举显式补 Hashable 声明（item 型约束面直读；
无关联值枚举本有自动一致性）。
2. **路由迁移打点**：SettingsView 加 `.onChange(of:
nav.route?.id?? "")` 单点，route 每变记一行 `SET route
-><id>`、回根记 `SET route ->(root)`——Diag 硬规矩的同
族补点（设置族已有 SET settings/bridge enter 行，独缺
路由迁移行，前两轮红格皆因缺此行只能定层不能定点）。
3. **行为等价清单**：七页本体（Backup/Gestures/Language/
Diag/Bridge/Weather/Permissions）逐一不变；全部 route
写入点不变（行点按、锚点动作、系统返回/ChromeView 返回
钮 dismiss——item 形态下 dismiss 写 item=nil 同路退
场）；系统 push/pop 转场不变；settings.view 状态读
（route 闭包）不变；设置栈其余腿的页面与流程不变。

**否决项（明记）**：场景侧改驱动回根（如桥步经桥面 dismiss
关页、或在桥步追加关页调用）= 在消费方打补丁——app 呈现层
缺陷仍在，用户真实路径（手指点行进桥页、closeRoute 等价的
程序回根）照样中招；且与「驱动走具名入口同体」口径相悖。
不采，并以 BR126-6 锁死桥步驱动点数防回潮。

**同形态旁记**：首页层 dest（MomentApp.swift）同为
isPresented+switch 形态——本轮无失效证据（步 1 进设置、
日常进出皆过），本批不动，登记观察；DiagView 页内路由
（MomentDiagView.swift:446）同形态，本轮诊断腿内层往返
全过，不动。

## 四、断言与自检

- verify 新组 **[126] BR126**（组号沿革：[122]–[125] 已预
留在飞的拆分续线等批次，本组自 [126] 起编；汇总行同步
增列 [126]）：六项锁——BR126-1 目的地 item 形态 + 转发
绑定在位；BR126-2 旧派生绑定形态零残留（`get: { nav.
route!= nil}` 全文件零、目的地段 switch 现读与 nil
兜底 EmptyView 零）；BR126-3 目的地七页普查恒等（switch
sub + 七页构造逐一在位）；BR126-4 SET route 迁移打点在
位；BR126-5 Sub Hashable 显式声明；BR126-6 场景桥步驱动
恒两点（根面 openBridge/closeRoute、actions[ 计数 ==2、
设置段 close/dismiss 动作调用零残留——防消费方补丁）。
- **负对照四件（副本变异、已实跑）**：① 目的地改回
isPresented 派生形态 → 恰红 `BR126-1 item destination
missing; BR126-2 legacy isPresented get residue`；② 目
的地摘 PermissionsView → 恰红 `BR126-3 destination
page missing: PermissionsView()`；③ 摘路由打点 → 恰红
`BR126-4 route diag line missing`；④ 桥步插入桥面
`actions["close"]` 调用 → 恰红 `BR126-6 bridgeStep
drive count 3!= 2; BR126-6 consumer-side close drive
residue`。
- Swift 语法：本机 swiftc -parse 过。类型面：item 形态最
小复刻的本机 typecheck 因本机工具链 SwiftShims 模块缺
失未能执行（环境沿革同 0.9.75 本机冒烟三连坏）——已以
转发绑定（平凡闭包、无类型推断新面）+ Hashable 显式声
明压低类型风险，类型面终验归组版 tree 冒烟（与 0.9.76
flushNow 先例同口径：parse 不查类型、冒烟构建段为类型
门），组版时须先过构建段再出包。
- verify 全量对账（基线 96e1b47 独立 worktree vs 本分
支）：基线 853 ✓ / 6 ✗，本分支双跑均 854 ✓ / 6 ✗；
ok 集差恰为 +BR126 一行、零丢失；红集逐字一致（6 条
皆无构建产物类环境红：ipa/Assets.car/开屏向量 ×2/语
言包/SG49-4 样本）；棘轮 PD73 两侧同值（CNT=406 /
PRES=1408 / FLOOR=34），零增量、未抬帽。
- 矩阵登记：plan_selftest_coverage.md §4.17 增补记录。

## 五、复跑口径（主线并入后安排）

1. 前置：Moment 在前台、桥连通（linkState=connected、
scopes read+write+ops、manifestHash 与当版对账）。
2. 跑 `settings_surface_roundtrip` 全景七步：步 4
`bridge_returned_to_root` 转绿 + 步 5–7 补跑全过为收
口；同窗应见完整路由迁移序 `SET route ->bridge` →
`SET route ->(root)`。
3. 若步 4 仍红，先读同窗 `SET route` 行定点，不再猜：
- 无 `SET route ->(root)` 行 → 写未落，回模型/驱动层
续查（与本批 proven 2/3 矛盾即新证据，回本报告续
记）；
- 有该行而桥面仍在席 → item 形态下呈现仍不退，缺陷升
级至导航栈宿主层（栈的 UIKit 承载/转场宿主），另立
线，本报告 §二.6 的 unknown 升级立案；
- 有该行且桥面已注销而步仍红 → 见证/谓词接线矛盾，
回 BR115/BR126 源级形态复核。
