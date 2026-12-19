# 桥设置页「最近调用」卡片式 + 高度自适应内滚（fix_bridge_recent_calls_cards）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/refactor_bridge_calls_one_card.md 取代


用户 2026-11-28 定：MCP 桥最近调用改卡片式；随记录变多容器自动变高、到一定高度后内滚看更多；高度参考日志卡片；不显示滚动条。基线 main e420a91，分支 fix/bridge-recent-calls-cards，随 0.9.70 补发批出。

## 一、现状账（改前）

- 呈现：桥设置页（MomentBridgeSettings.swift）底部一整张 glassCard（Radius.panel，内距 16/14），卡内标题行 + 裸 HStack 行逐条平铺（VStack spacing 10），行无独立面、无点按行为。
- 高度机制：无上限——记录达协调器环形上限 20 条时整卡随页 ScrollView 一起被顶长，页面其余内容被推远；无内滚、无指示器概念。
- 数据面：BridgeCoordinator.recentCalls（环形 20 条、最新在前，只记工具名/结果码/耗时/时刻）——本批零改动。

## 二、日志卡片高度口径出处

DiagView 当天日志卡（MomentApp.swift，F6 终端形态）：卡内 ScrollView 的高上限为**比例式算式**

```
.frame(maxHeight: UIScreen.main.bounds.height * 0.52)
```

（注释口径「高上限约 52vh」；ScrollView 随行数增长至此封顶、卡内滚动）。全仓该算式恰一处，无命名令牌——最近调用按「同算式」取值，写同一表达式，由 verify [82] 以空白归一后的文本对锁两处单点。

## 三、新构造

最近调用段（MomentBridgeSettings.swift）：

- 整卡退役：段头标题（bridge.recent_calls，f16 semibold，字面/样式不变）出卡直排（与 Diag 页 SectionHeader 在卡上方的几何同式：标题与卡左缘对齐）。
- 每条记录独立成卡：原行 HStack 内容逐字不变（工具名 f13 mono / 结果码 f12（ok 次级色、余 warning）/ 耗时 / 时刻），外加内距横 16（本页卡标准）纵 12（设置族紧凑卡先例：Diag 全量导出卡同值），`.glassCard(radius: Radius.panelS)`（panelS = 设置小卡令牌）；卡间 spacing 8（本文件授权勾选行栈同值）。
- 容器：`ScrollView(.vertical, showsIndicators: false)` 包 VStack(spacing: 8)（`.frame(maxWidth: .infinity)` 保卡满宽），ScrollView 本体 `.frame(maxHeight: UIScreen.main.bounds.height * 0.52)`——条少时随内容矮、条多封顶内滚，与日志卡同一机制同一算式。
- 空态：bridge.no_calls 次级字直排（原在卡内，现随整卡退役出卡，文案/样式不变）。
- 行为零改动：数据、排序、20 条上限、（原本即无的）行点按均未动；段顶距 .padding(.top, 24) 不变。

## 四、断言（verify_ios [82] BC82）

作用域 = MomentBridgeSettings 最近调用块（标题键 → settingsContentFrame），python 段内普查：

- BC82-1：内滚 ScrollView 恰一处且 showsIndicators: false 恰一处；高上限算式空白归一后 `UIScreen.main.bounds.height*0.52` 本块恰一处、DiagView 段内恰一处（同源单点对）；块内 `.frame(height:` 写死固定高零残留。
- BC82-2：记录行 `.glassCard(radius: Radius.panelS)` 恰一处、旧整卡 `.glassCard(radius: Radius.panel)` 本块零残留；数据面锚 ForEach(bridge.recentCalls) / 空态 bridge.no_calls 各恰一处。

对账：本机 verify 改前 767 ✓ / 6 ✗ → 改后 768 ✓ / 6 ✗，红集逐字一致（全为产物缺失类：ipa/Assets.car/开屏向量/语言包/SG49-4 样本，tree 构建自解）；PD73 棘轮 CNT 406 / PRES 1408 / FLOOR 34 零增量。

负对照（实跑）：把高度算式改为写死 `.frame(height: 420)` → 仅 BC82 恰红，诊断双点名（算式计数 ≠1 + 固定高残留），其余红集与基线逐字一致；恢复后复跑回 768 ✓。

## 五、装机格（随 0.9.70）

桥设置页最近调用：① 1–3 条时容器矮、卡片逐条独立面；② 造满 20 条后容器封顶（约 52vh）、卡内可滚且**无滚动条**；③ 浅/深两外观下玻璃卡观感与同页他卡一致；④ 标题与卡左缘对齐、段顶距与他段一致。自检矩阵 SET-06 已同步登记本改动与本格。

## 六、留账

- 原生 Swift 编译归 0.9.70 组版 tree 冒烟（本机仅 verify 文本面 + 结构普查）。
- 内滚与页面外层 ScrollView 的手势嵌套沿日志卡同构先例（Diag 页同为页滚 + 卡内滚），装机格②一并验手势不打架。

## 七、补记：空态文案居中（fix_bridge_nocalls_center，2026-11-28 用户定）

改动一行账：最近调用空态 `bridge.no_calls` 文案原随段内左排，现改水平居中——`MomentBridgeSettings.swift` 该 Text 增 `.multilineTextAlignment(.center)` + `.frame(maxWidth: .infinity)` 两修饰，与标题胶囊预览态的显式居中构造同式（本 App 既有单行文本居中先例）。仅对齐：文案、字号（f13）、颜色（T.textSecondary）、段结构、数据逻辑零改动。

断言处理：BC82 新增 BC82-3——no_calls 锚后 350 字符窗口内满宽帧 + 文本居中构造须在位；原 BC82-1/2 锁（含 no_calls 锚恰一）保持全过。负对照（实跑 BC82 python 段）：摘除两居中修饰的副本 → 恰红一条「empty-state no_calls not centered」，其余谓词不受扰；改后文件 BC82 OK。本机 verify 全量：776 ✓ / 6 ✗，红集与基线 8e96946 逐字一致（全产物缺失类），PD73 棘轮 406/1408/34 零增量。

目检格：自检矩阵 SET-06 行已补记——无调用记录时「暂无调用」居中显示，随下一批装机一并目检。
