# 桥腿步 4 三轮同签名归属裁定（fix_bridge_return_step4_adjudicate）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


0.9.79 装机复跑 `settings_surface_roundtrip`（runId
1b4dde25-d11d）：步 1–3 全过，步 4 仅
`bridge_returned_to_root` 红，actual=`route=surface_absent
bridgeSurface=present dest=surface_absent`、waitMs=5161。
本线裁定归属（场景量法 vs App 返回路径）并落码，基线
9edf99b（0.9.79）。前两轮报告：fix_settings_bridge_root_
witness（0.9.74，仪器层）、fix_settings_bridge_return_
step4（0.9.76，呈现层）。

## 一、现象与证据面（本轮新证：主线复跑 + 本线 Diag 直拉复核）

- 场景段 `SET route` 全序（2026-11-30 10:25:12，
  diag_search 直拉）：`->weather`（.256）→ `->diag`
  （.376）→ `->bridge`（.594），**全段无 `->(root)`**。
- 步时（同查）：步 2 ms=106、步 3 ms=207、步 4
  ms=5161。步 2/3 的收尾 poll 读根面条目 route 模型
  态——条目缺席读 nil 不成立、条目在席且 route=""
  才成立——百毫秒内快过 ⇒ 两步的 closeRoute **模型
  写实落**（route 曾为 nil）。此读法前两轮不存在
  （步时与迁移打点皆本轮新证）。
- 但呈现从未跟随：全段无 `(root)` 行（onChange 为视
  图层消费者、对值写在子页覆盖下照常落行——同段
  `->diag` 即在天气页覆盖下记录）；页间以开页直写覆
  盖切换（weather→diag→bridge 直切），无一次经根
  呈现返回。
- 桥页双次 onAppear 再现：`SET bridge enter` 12.618 /
  12.671（间隔 53ms；0.9.76 同签名 77ms）。`SET
  settings enter` 于 12.594 与 `->bridge` 同毫秒——
  直接覆盖切换瞬间根面 onAppear 可瞬时触发（见 §三
  更正 2）。
- 真人对照（同版同机 10:23，Diag 直拉）：九次进页每
  次回根成对落 `->(root)` + `SET settings enter`
  （同毫秒），含桥页两次——产品返回路径全通。
- 终局三元组与 0.9.76（runId b26aa871）逐字同签名
  ——两代导航形态（isPresented 派生 → item 直挂）下
  签名不变，常量因子 = 场景驱动法 + 桥页本身。

## 二、驱动实现通读（代码面）

- 步 4 驱动链：根面条目 `openBridge` 直写
  `nav.route=.bridge` → 读桥面状态 → 根面条目
  `closeRoute` 直写 `nav.route=nil` → 轮询
  `rootReached`。
- closeRoute 本体 = 设置根面锚点动作
  `{ nav.route = nil }`（MomentSettings.swift）。
  全仓 `nav.route=nil` 直写普查：**产品码零处**——
  唯一处即自检锚自身；其余 nil 迁移皆经绑定 setter
  （系统 dismiss 回写）与 DiagView 页内 `ui.route`
  （另一导航、其直写亦仅自检锚）。产品返回路径唯一
  形态 = 目标页 ChromeView 返回钮 `onBack` →
  `dismiss()`（控制器先行 pop、绑定随之写 nil）。
- 开页直写与 SetRow 点按同体（产品路径）；**关页直
  写无产品对应物**——前批「同驱动面」等价声明对关
  页自始不成立。
- 桥面条目（settings.bridge）原只有 state、无
  actions：目标页自身的返回动作从未按自检框架单一
  来源规则（plan_ui_selftest_driver §3.2：可驱动面
  须抽具名入口、手指与驱动共用同一闭包）抽出，场
  景无从驱动产品返回路径，只能退用根面模型直写。
  此为驱动面缺口的具体落点。
- 根面条目在桥目标呈现时段持续缺席（前两轮
  proven、本轮 route=surface_absent 复证）：桥页呈
  现窗内根面平台子树脱落，锚点 dismantle 与
  onChange 静默同窗并存（步 4 五秒窗内 route 若曾
  被视图消费必落 `(root)` 行、无行）。

## 三、裁定（证据分级）

### 主归属 甲：场景驱动量法缺陷（proven 主干）

1. **关页驱动非产品路径**（proven，§二普查）：断
   言测「产品回根」，驱动走的却是产品不存在的路
   径——量法前提虚构，与 undo step-7 场景量法缺陷
   同型（量法须走真实路径、委托链先例）。
2. **模型写落、呈现不随**（proven，§一）：步 2/3
   模型写以快过 poll 实证；呈现回根全场景段零发
   生。失败不是「app 收到返回指令而不退」——app
   从未收到它认识的返回指令（dismiss）。
3. **产品路径全通**（proven）：真人同版逐页
   dismiss 回根 9/9（含桥页 ×2），`(root)` 行成对。

⇒ 修场景驱动：桥面补 dismiss 具名动作（返回钮同
闭包），步 4 回根经其驱动；判据原文（必须真回根、
rootReached 见证）不弱化，另加 Diag `(root)` 同窗
见证断言，多一条呈现层独立判读通道。

### 次归属：应用侧平台条件（inferred，登记非缺陷）

4. 桥目标呈现时段根面子树脱落（组成项 proven：
   条目缺席 ≥5s 三轮复现、onChange 同窗静默、覆盖
   切换时根面 onAppear 瞬时触发；机制 inferred）
   ⇒ 该窗内任何「被覆盖锚点」通道既不可读、亦无从
   调和呈现。此为平台行为条件：无任何产品路径依赖
   它（产品返回恒由在席页 dismiss 发起），两代呈现
   形态更替未改签名亦与此一致。**不落 app 改码**
   ——不存在由它导出的产品侧修法；其作用是解释模
   型直写在此窗内为何注定无效、并支撑驱动改判的
   必要性。

### unknown

5. 子树脱落的确切 SwiftUI 内部触发（桥页构成为何
   独触发、双次 onAppear 与之因果方向）——三轮皆
   不可知、不猜测落码；本裁定在全部候选机制下同立
   （无论脱落因何，产品返回路径皆为 dismiss）。

### 对前批结论的更正账

1. fix_settings_bridge_return_step4 proven 2「场
   景驱动无缺陷（同驱动面）」——**关页半撤销**：
   等价只对开页成立。其 §五决策树首支（步 4 仍红
   且无 `(root)` 行 →「写未落，回模型/驱动层续
   查，与本批 proven 2/3 矛盾即新证据」）于
   0.9.79 精确触发，本裁定即该支的续查结论；其否
   决「桥步经桥面 dismiss 关页」的理由（用户真实
   路径照样中招）前提不成立——用户真实路径即
   dismiss 本人、同版实证全通，直写 nil 在用户路
   径中不存在。
2. 同报告 §一「诊断腿回根成功（SET settings
   enter 16.243）」——**证据力降级**：本轮实证
   settings enter 可在直接覆盖切换瞬间触发
   （12.594 与 `->bridge` 同毫秒、步 4 尚未尝试回
   根），单凭 enter 行不足以证明回根；该行在其当
   轮是否真回根已不可回溯（unknown），不影响其余
   结论。
3. 同报告 app 侧根治（item 形态）——形态本身不推
   翻（设置急修线另有独立定因要求直挂 item 形、
   已为现行形态）；但其对步 4 的治愈预期**证伪**：
   item 形下同签名再红，病因不在表示形态。其「呈
   现层缺陷（proven 4）」定层细化为：呈现不随**模
   型直写**而动（驱动层事实）+ 根面子树脱落的平台
   条件；以产品路径（dismiss）衡之，呈现层无缺陷。
4. fix_settings_bridge_root_witness 的仪器层根治
   （三态读/见证两支）——不推翻、继续有效：本轮三
   元组按其口径正确分类（bridgeSurface=present =
   桥页真在席）；其 §五对本签名的预判（app 真停桥
   页）在本轮更精证据下细化为「呈现真停桥页 ∧ 其
   因在驱动未发产品返回指令」，见证层结案维持。

## 四、落码（场景驱动面，产品行为零改动）

1. **MomentBridgeSettings.swift**：settings.bridge
   条目补 `actions: ["dismiss": { _ in dismiss() }]`
   ——本页 ChromeView 返回钮 onBack 的同一环境值、
   同一调用。把目标页返回动作按单一来源规则抽成
   具名入口，是驱动面补缺、非消费方绕行：场景自
   此与手指共用同一闭包。条目注释登记语义。
2. **MomentBridgeUITest.swift** bridgeStep：回根驱
   动改经桥面条目 dismiss（guard 取桥面、缺失以
   note 明示）；新增 `return_diag_witness` 断言
   （步窗内 `SET route ->(root)` 在行）；
   `bridge_returned_to_root` 判据（rootReached +
   witnessText actual）一字未动。步内沿革注释改写
   为本裁定摘要。
3. **MomentSettings.swift** 根面锚点：仅加
   closeRoute 语义注（开页同体 / 关页仅模型层驱
   动 / 断言级回根须经目标页 dismiss），防未来场
   景误用——代码零改动。
4. 步 2/3/5/6 的 closeRoute 收尾调用**不动**：其
   语义为模型层清理（后续步以开页直写覆盖、guard
   只需条目在席），不断言呈现回根；其步名「往返」
   指字段/状态往返、非导航往返。登记此界，以免误
   读为同症未修。

## 五、断言与自检

- **BR126-6 改判**（沿革注于 verify [126] 块头）：
  原防补丁锁基于已被推翻的归属前提，随裁定换
  形——桥步驱动恒两点 = openBridge 直写 + 桥面
  dismiss；桥步内 closeRoute 零残留；设置段
  dismiss 调用只许桥步恰一。判据强度不变（回植
  任一恰红）。
- **新组 [143] BR143-1..4**：桥面 dismiss 动作在
  位且绑本页 dismiss()、全文件恰一且在
  settings.bridge 条目内 / 桥步回根经桥面本体驱
  动（guard 取面 + dismiss 调用）/ 判据不放宽
  （rootReached + 三元组 + return_diag_witness
  同窗 Diag 见证）/ 桥步 closeRoute 零残留。汇总
  行增列 [143]（[137]–[142] 为在飞各线预留号、
  本树未落组，合流时按实树对账）。
- **负对照三件（变异副本、已实跑恰红）**：NC-A
  桥步回根改回 closeRoute → BR126-6 三红
  （drive points missing / model-write residue /
  dismiss not confined）+ BR143-2/4 红；NC-B 摘
  桥面 dismiss 动作 → BR143-1 恰红；NC-C 摘
  Diag 见证断言 → BR143-3 恰红（BR126 不受扰、
  仍绿）。
- verify 全量对账：基线 9edf99b 本机 **873 ✓ /
  6 ✗**（6 红皆产物缺失环境红；与 0.9.79 组版报
  告的同树本地账一致）→ 本线双跑 **874 ✓ / 6 ✗**
  逐字恒等（两跑日志 md5 相同），绿增量恰 BR143
  一行、红集与基线逐字同集。swiftc -parse 改动
  三文件全过。PD73 棘轮只计 [73] 组前行、本组在
  其后，CNT/PRES 零影响。

## 六、桥复跑判读口径（装机后主线执行）

前置同前（Moment 前台、桥连通、scopes 三权、
manifestHash 与当版对账）。

1. 跑 `settings_surface_roundtrip` 全景七步。收
   口判据：步 4 `bridge_returned_to_root` 绿 ∧
   `return_diag_witness` 绿 ∧ 步 5–7 补跑全过；
   同窗 `SET route` 序应见 `->bridge` → `->(root)`
   成对行（与真人同式）；`SET settings enter` 随
   回根同毫秒落行可作旁证（单独不作判据，见更
   正 2）。
2. 若步 4 仍红，按序定界、不再猜：
   - `return_diag_witness` 红而
     `bridge_returned_to_root` 绿 → 呈现已回根而
     打点未落：查 onChange 接线（BR126-4 源级已
     锁；在位矛盾即新证据，回本报告续记）。
   - 两断言皆红且 bridgeSurface=present →
     dismiss 驱动下呈现仍不退：缺陷升级至导航栈
     宿主层（栈的 UIKit 承载/转场宿主），另立
     app 线——此时驱动已是产品路径本人，归属自
     动转乙。
   - bridgeSurface=absent 而步红 → 见证/谓词接
     线矛盾，回 BR115/BR143 源级复核。
3. 步 5 若以 root not reached 收步：步 4 已真回
   根时 ensureSettingsRoot 应走快路（条目在席 +
   route="")；仍失败按其 note 三元组同口径定界。

## 七、与 home_row_delete_sync 的交叉核对

- 该景（fix/single-delete-crash）驱动面 =
  home.row 条目 `delete` 动作（与左滑删除钮共用
  softRemove 漏斗——产品路径本人）+ home.view
  `undoDelete`；判据 = 注册行集相对基线 ±1 全集
  对账 + 待删态直读。其驱动与判据同层（注册表
  层）、所驱面恒为栈顶在席面（首页为栈根、该景
  全程不离首页），不经任何被覆盖锚点、不写导航
  绑定 nil、不用 rootReached 式见证——本裁定的
  一般性结论（断言级导航回根须经在席目标页
  dismiss 驱动；被覆盖锚点的模型直写不可调和呈
  现）**不适用于该景，其驱动法无须改**。
- 唯一相通的纪律：驱动须走产品路径本人——该景
  已满足（delete 动作与左滑钮同漏斗，量法论证
  在其报告 §五）。若未来该景扩展出「删后导航离
  开首页再回」类断言，须按本裁定以在席页的
  dismiss / closeDest 产品路径驱动，不得以模型
  直写冒充呈现事实。

## 八、组号注记

本组取 [143]：[137]–[142] 已预留在飞各线（撤销
重构/胶囊/头像/天气/单删/性能审计），本树（0.9.79）
verify 止于 [136]，汇总行以 [65]–[136]+[143] 形
式增列；0.9.80 合流时按实树组号对账（与 BR115/
BR126 的合流改判先例同式）。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 新组 [143] BR143 与审计线 [143] PD143 撞号，组版时改判 **[152] BR152**（组头与自检矩阵 §4.18 沿革已同步，锁值/判据一字不动）；本报告内 [143]/BR143 字样为落线时原貌，以组版后编号为准。
