# iOS 滚动卡顿/放大漂移/点按态乱触发根治（2026-12-11）

状态：证据 · 已修复待合入；模拟器复验待 Actions 严格 27.2，真机终判未报。

用户实报（1.0.6 真机）：所有笔记（短篇长篇皆然）未编辑态上下滚动卡顿不跟手、文字放大左右漂移、手指滚动时点按态灰色椭圆到处出现；正常滚动不应出现点击态。

## 定因（代码层，文件:行号以修复前 main 116c886a 计）

1. 点按态乱触发：`MomentDrag.swift` DragPressEngine.shouldReceive 在 touch-down 认领即 `row.onPressArm?()`，pressingId 置位呈现充能灰椭圆。触点落下时滚动/点按/长按意图未明，每次滚动触点必先亮椭圆、松手/失败再灭，与篇长无关。
2. 放大漂移（误拾起）：长按识别器挂在 UIScrollView 上，`allowableMovement = 10` 以内容坐标计；滚动时手指跟内容同移，触点在内容坐标系位移恒近零，滚动持续满 480ms 即 began 误拾起——锁滚动、段快照缩放、跟手 offset 漂移、菜单骑乘。无 pan 仲裁取消路径。
3. 卡顿不跟手：arm/end 两次 pressingId 发布在 EditorModel 上，EditorView 整树重演算（全部行 updateUIView）；滚动每帧 updateScrollY/bandTriggerProbe 直达 StatusBarEngine.evaluate，带区条带 `layer.render` 离屏采样以 40ms 节流仍 25 次/秒全层树遍历；列表宿主 feedHostMetrics 由帧位 onChange 每滚动帧触发，@Published height 同值写亦发射。

## 修复机制（整替仲裁，不打补丁）

- 手势仲裁单点（DragPressEngine）：充能 arm 延迟至静止证明后（DragLift.pressArmDelay 0.15s + 宿主 pan 未始 + 窗口位移 ≤10pt），充能动画时长 pressChargeDuration = 0.48−0.15 恰在拾起时刻满格；pan 始/变 = 滚动意图定案，同点取消按压会话（撤 arm 排程、已 arm 同拍 end、识别器失败复位）；拾起 began 前窗口位移 >10pt 守卫取消（短篇不可滚/横移形态）。静止长按拾起时刻与行为不变，点按零充能闪烁。Diag：`DRAG gesture=press verdict=arm` / `gesture=scroll verdict=cancel-press|cancel-pickup reason=`。
- 状态栏滚动评估节流单点（StatusBarEngine.inputChangedFromScroll）：滚动三触发点（编辑页 updateScrollY、bandTriggerProbe、首页 noteHomeScrolled）改节流+尾随，至多 4 次/秒、停滚后 250ms 内补落定评估；非滚动触发仍即时通道。
- 列表宿主 height 同值不发布。
- 体量锁：UndoSwipeEngine 纯搬移至 MomentDragLift.swift（MomentDrag.swift 966 行），UR125/UB156 锁读面同步改判。

卡块冻结关系：未改卡块判定/呈现/编辑/拾起判定/菜单/防误触守卫；仲裁在引擎层对全部行一视同仁，卡行充能/拾起行为随静止长按口径不变。

## 断言与验证

- 静态锁 RD253-67（仲裁单点+touch-down arm 负对照+双景在册）、RD253-68（滚动节流+直达评估负对照）、RD253-69（同值不发布）；SB-19 普查改判 inputChanged 5/滚动通道 3。
- 模拟器场景 scroll-short（6 块）/scroll-long（48 块）入 workflow 场景表：未编辑态程序化滚动后截图判读无椭圆无漂移，Diag 记 pressing/dragging。合成滚动不冒充真手势仲裁。
- 未验：真机滚动手感/静止长按拾起/点按落焦归真机终判；Actions 严格 27.2 run 与截图见收口报告。
