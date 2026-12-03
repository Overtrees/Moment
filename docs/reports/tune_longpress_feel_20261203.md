# 长按手感全面调优（tune_longpress_feel_20261203）

用户 2026-12-03 20:21 令：优化长按手感与反馈、特别是 Web；同日补令「全面调优，红线依旧」；20:22 具名追加：列表长按多选触发缺少震动反馈，列为重点处置项。

分支：Web `tune/longpress-feel-20261203`（基点生产分支二轮合流尖 02cb8663）；原生 `tune/longpress-feel-native-20261203`（基点 release/0.9.107 尖 4698dfdd）。不部署、不出包，随下一轮 Web 合流批与 0.9.108。

## 一、普查清单（逐面源码真值，调前）

### Web

| 面 | 触发 | 移动取消 | 按下即时反馈 | 武装期渐进 | 触发确认 | 兼容回声 |
|---|---|---|---|---|---|---|
| 列表行长按进多选（list.rs 两卡同构） | 450ms（与原生同值、与编辑器 480 有意区分防呈现混淆） | 纵向主导 dy>dx+8 作废并复位左滑；横向 >5px 左滑接管并作废；dx>8 置 moved | 有：pressing 信号即置 → filter brightness(0.93) 静态 | **无** | **无震动**（全路径零 vibrate 调用）；呈现确认 = 勾选框/操作栏进场 | suppress 信号吞触发后尾随 click |
| 编辑器块拾起（editor.js 按压机） | 触摸 480ms；桌面文本 hold 280ms；桌面原子/组合块移动 ≥6px 即时拾起 | 触摸 d2>100（10px）；桌面文本 d2>36（6px，选词接管） | **无**（武装期零 class/样式变化） | **无** | hapticTap()：vibrate(10)；iOS 借 switch hack 仅 17.4≤ver<26.5、iOS 27 无；玻璃框 .mn-lifted + scale 弹簧 | suppressClickUntil 400ms；落焦路 canvasEcho 整串掐断 |
| 卡片菜单 | 骑拾起呈现（拾起即发 cardMenu、移动 >10px 收起、原地松手留存）；桌面另有 contextmenu 路 | 同拾起 | 同拾起 | 同拾起 | 同拾起 | — |
| 标题坞头像（Web） | 无长按（点击直唤选图，原版口径；长按门禁为原生面） | — | — | — | — | — |
| 回收页（Web） | 无长按面（按钮进多选 + 点按切换） | — | — | — | — | — |
| 图片页 | 无长按（双击/捏合缩放） | — | — | — | — | — |

Diag 调前状态：列表触发有记行（row longpress multi / multi enter），取消无记行；编辑器 pickup/drop/cancel 有 drag 记行，武装/移动取消/系统取消无逐事件记行（veto 仅 mnNote 同代去重两处）。

### 原生（以 0.9.107 树为准）

| 面 | 参数 | 反馈 |
|---|---|---|
| DragPressEngine（编辑器拾起） | UILongPress 0.48s / allowableMovement 10pt | 拾起 UIImpactFeedbackGenerator(.medium)、落位 .light 已在位（MomentEditorBlockRowDrag） |
| 列表多选进入 | SwiftUI .onLongPressGesture 0.45 / 12pt | 按压呈现 scale 0.98 + accent 底色 + spring(0.22/0.8)；**进入瞬间无触感** |
| 头像长按（MomentAvatarPress） | UIKit 单识别器 0.48s / 10pt | **触发无触感** |
| 回收页 | 无长按面 | 与 Web 同 |

## 二、真机路径量测（tree，CDP 真实触摸整串）

探针 tests/probe_longpress_feel.mjs：CDP Input.dispatchTouchEvent 真实派发（pointer→touch→兼容 mousedown/mouseup/click 整串由浏览器生成）+ 页内 25ms 时间线采样 + vibrate spy + Diag 回读。

调前基线（生产同源构建实测；量测时 8096 端口为同源生产镜像、与本线基点同码，读数成立）：

- 列表：按下呈现 t≈105ms（Dioxus 信号往返，非瞬时但已在位）；武装期呈现恒定（progress 恒 0）；触发 475ms 合规格；**震动调用 []（具名项坐实，proven）**；触发后兼容 click 被吞、不误开。
- 桌面编辑器文本块：拾起 300ms 合规格；280ms 武装期呈现全空（proven 断点）。
- 负对照基线：短按不触发、纵滑不误触且页面照常滚动，均过。

断点定因（proven）：① 编辑器武装期零呈现——按压机只设计时器、无呈现挂点；② 列表武装期静态——.pressing 只有终值 filter、无进度量；③ 列表触发无震动——arm_longpress 全路径无 vibrate 接线（非平台问题，Chromium 基线同环境下编辑器 hapticTap 的 vibrate 可被 spy 录到）；④ 取消/武装决策无逐事件 Diag——非事件不可读。

## 三、调优落码（根治口径）

统一机制（不逐面打补丁）：新增「按压充能」单点——`@property --press-p` 注册（tokens.css，可插值前提）+ `@keyframes mn-press-charge`（base.css，0→1 线性），各面只定充能时长与深度式：

- **列表行**：.pressing 改走 `brightness(calc(1 - 0.07 - 0.05 * var(--press-p)))` + `animation: mn-press-charge 450ms`——起点 0.93 与旧静态口径逐值相同，触发时点恰达 0.88，渐进与触发严格同相；松手/接管摘类即复位。充能时长与 arm_longpress 的 450ms 规格同值、verify §64 双向锁。
- **编辑器**：按压机武装单点 armPressVisual(unit, ms) 挂 `.mn-pressing`（editor.css：充能时长经 `--mn-press-dur` 按武装规格注入——触摸 480 / 桌面文本 280；深度 0.97→0.92，浅于列表一档因块面含玻璃/图片）；clearPress 单点收口摘除（拾起/取消/松手三路同经），拾起由 .mn-lifted 接棒。桌面原子块移动拾起无武装期、不经本类（形态不变）。
- **阈值口径**：列表 450 / 编辑器触摸 480 / 桌面 280 的既有定案区分**保留**（源码注释有定案依据：列表与编辑器防呈现混淆、桌面/触摸分开是既有定案），不强行合一；统一的是充能机制、反馈形态与 Diag 口径，移动取消阈值各面保留现值并登记于本表。兼容回声整串防保持不动。

具名项（震动）分平台形态：

- **Web 列表触发**：arm_longpress 触发点接 `navigator.vibrate(10)` 渐进增强——`typeof` 能力判定先行，有能力才震、eval 回值即本次能力实证，Diag 记 `row longpress haptic vibrate|none`。Android/桌面 Chromium = 震 10ms + 呈现确认；iOS Safari = 无 vibrate 能力（已知平台事实），不假装、记 none，确认由勾选框滑入 + 操作栏弹簧进场承担。
- **原生多选进入**：enterFromRow 接 UIImpactFeedbackGenerator(.medium).impactOccurred()（与编辑器拾起同生成器同式）+ 记行 `APP multi haptic impact medium`。可用性实证分级：API 在现行 iOS 27 SDK 在位、且同一生成器已在 0.9.107 装机包的拾起/落位两点实际调用（代码层 proven）；旧账「无可靠触感路径」是 2026-11-22 拖拽语境结论，离散触发不套用。生成器无回执 API，真机体感终判归用户装机手验，不冒充已感知。
- **原生头像长按**：avatarLongPressFired 接 .light 一记（无拾起语义、只进编辑态，故轻一档）。

Diag 补行（红线第 9 条）：列表滚动/左滑接管取消记行两卡各两处（cancel scroll / cancel swipe）；编辑器武装（press arm touch / press arm mouse）、移动取消（press cancel move）、系统取消（press cancel sys）经 drag op 逐事件回传（不走 mnNote——其同代去重会吞重复决策）；Web 覆盖清单新增 home-longpress / editor-press 两条（§54 对账 45→47 条），原生 DiagCoverage 登记 APP multi haptic 锚 + decision。

数据四维：本线不改数据读写/缓存/派生，唯一新增状态是呈现期 CSS 变量与 Diag 记行——实时性（呈现由手势事件直接驱动、无轮询）、准确性（充能时长与触发规格同值单点、§64 锁）、完整性（取消路径全经单点收口、无残留呈现）、可靠性（能力判定先行、失败回落静态呈现、决策全程 Diag 有账）逐维成立。

## 四、调后量测（本线 dist，tree 8196 端口）

probe_longpress_feel **ALL PASS**（终局轮读数）：

- A1 列表：按下呈现 t=106ms；--press-p 0→0.963 单调推进、filter 同步 0.93→0.889；触发 475ms；**vibrate 调用 [[t,"10"]] 恰在触发时点**；Diag 三行齐（multi / haptic vibrate / 兼容 click 未误开）。
- B 编辑器触摸：按下呈现 t=106ms（.mn-pressing）；progress →0.937；拾起 500ms（规格 480±100）；Diag drag press arm touch / drag pickup 齐。
- B2/B3 负对照：移动 30px 取消不拾起；编辑中文本块长按不拾起（选区路径不回退）。
- C 桌面文本：按下呈现 t=28ms；拾起 300ms（280±90）；C2 移动取消不拾起 + Diag press arm mouse / press cancel move 齐（Diag 落盘有节流、探针轮询等落盘，调试实证记行真实产生）。
- A2/A3 负对照：短按不进多选；纵滑不进多选且 scrollY 0→57（滚动仲裁未被长按吞）。

回归子集：probe_multiselect ALL PASS、probe_drag_pickup ALL PASS；verify_rustweb **ALL PASS**（§54 清单 47 条、§64 新锁在位）。

原生验证：LP220 对账 python 直跑 OK；改动三文件（MomentHomeMultiSelect / MomentEditorHeader / MomentDiagCoverage）在 tree 以 build-app2.sh 同款参数逐个 primary 真编译零 error；本机 verify_ios 978 ✓ 至产物门（余红均为新工作树无 ipa/产物类环境项），第 11 段全量随 0.9.108 组版构建后验（合流批口径）。

## 五、有意分叉与留账

- 原生列表按压呈现为 scale 0.98 + accent 底色（SwiftUI 口径），不移植 CSS 充能深度式——形态分叉、反馈完备性等价（即时呈现 + 触发触感双端齐）。
- 原生多选手势本体为 SwiftUI .onLongPressGesture：其在本应用有静默死亡前科（头像 [139]），多选场景桥验此前经 store 单点驱动、非手势本身；手势真机存活归 0.9.108 装机手验清单（长按任一行应感 .medium 一震并进多选）。
- iOS Safari Web 面震动不可得为平台事实，haptic=none 记行即审计面；编辑器 hapticTap 的 switch hack 窗口（17.4≤ver<26.5）维持现状、iOS 27 Web 编辑器拾起无震动同理。
- @property 不支持环境（Safari < 16.4）：--press-p 恒 0、呈现回落各面静态按下态（列表 0.93 / 编辑器无深度变化），属渐进增强降级、不假装。

## 部署账（2026-12-03 三轮批回填）

- Web 面已随三轮 Web 合流批上线：合流分支 deploy/web-merge-batch3-20261203（§64 与横幅线 §63 双节并存、无撞号），verify_rustweb ALL PASS；probe_longpress_feel 在合流树 run_all 与生产域各 ALL PASS 一次；生产戳 ac9654c792（前戳 e54f17480d），终局报告见 docs/reports/deploy_web_merge_batch3_20261203.md。原生面（tune/longpress-feel-native-20261203）未入本批、归 0.9.108。
