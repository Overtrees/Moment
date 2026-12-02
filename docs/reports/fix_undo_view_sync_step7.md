# 撤销面三项收口（fix_undo_view_sync_step7）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线 main `96e1b47`（0.9.76）；分支 `fix/undo-view-sync-step7`（worktree `~/workspace/Moment-undofix2`）。承前批 `fix_undo_redo_apply.md`（0.9.76 出包）：桥景 undo_redo_roundtrip steps 1–6 真机全过，唯 step 7 红；且用户 2026-11-29 21:58–21:59 真机实报三指滑动撤销/重做仍没生效（症 ① 在 EngineUndoManager 转发修法下不成立）。本批三项同属撤销面、统一收口：

- **A. step 7 视图同步步真机红** —— 场景量法缺陷（应用本体无此病，见一）。
- **B. 三指手势从未达漏斗** —— 系统编辑手势面在本应用层级从未投递（见二），改由滚动视图级自有引擎单主投递。
- **C. 首撤被会话锚消费、无可见效果** —— 与 A 同源（撤销栈顶与「最后一次真实编辑」不对应），核心步进消费侧同态跳步收口（见三）。

## 一、step 7 定因：insertText 不是键盘路径的等价物（量法缺陷，proven）

### 真机证据（0.9.76，2026-11-29 21:54，uitest runId 2a824fac-e7eb）

- step 7 两断言红：`view_reverts_while_focused` actual `tv=自检段落甲 fr=true`、expected `tv=自检段落甲己 focused`；`caret_restored` actual `sel=5+0`、expected `sel=6+0`。视图比应然少一字（末字「己」）、光标短一位。
- 同窗 Diag（桥 diag_search 第一手）：step 7 的撤销步行 `EDIT undo 余栈 undo=0 redo=2 merged=5 dedup=1 focus=b-831bfeb5@5+0`（13:54:38 UTC）。

### 逐项取证

1. **撤销弹的不是庚的条目，是 step 3 的旧条目**（proven，栈账对账）：步 7 撤销后 undo 深度 2→0 抽干、focus=@5+0。按场景全程栈账推演（爆发锚 → step 3 typeAppend「己」压入 E(段落甲态，sel=@5+0) → step 5 替换步压/弹 → step 6 重做压回/撤销弹出），步 7 撤销前栈内只剩 step 3 的 E 一条；其 sel=@5+0、载荷文本「自检段落甲」与失败 actual（tv=自检段落甲、sel=5+0）逐值吻合。即撤销本身无错——它忠实地应用了栈顶条目；错在庚的编辑从未生成自己的条目，撤销只能退到更早一格。
2. **庚的检查点馈入从未发生**（proven，计数器三连）：馈入若达核心，只可能有三果——压栈（深度变）、去重（dedup 事件行 + 计数）、窗内合并（merged 计数）。步 7 撤销步行 merged=5、dedup=1 与 step 5 撤销步行逐值相同，深度账亦无新增；13:54:38 前后无 dedup/selrefresh 行。故 `noteTextWillChange` 未达 `UndoHistoryCore`。
3. **庚确实入了模型**（proven）：`real_path_type_in_model` 同步通过——didChange 把视图文本写回了模型块。即 insertText 触发了 didChange、却没触发承载馈入的 shouldChange。
4. **应用本体无此病**（proven）：用户真机自发键入（21:58:41/42）Diag 有真实 dedup + selrefresh 行——真实键盘路径经 shouldChange 馈入正常。应用代码全仓无 insertText 调用点（grep 零命中，场景外）。断点只在场景驱动方式：`UITextView.insertText` 直写文本存储，绕过 `textView(_:shouldChangeTextIn:replacementText:)`——它不是键盘路径的等价物，前批场景注释「经 insertText 走真实委托链」的前提不成立。
5. 候选逐一证伪：① 快照错格（applySnapshot 取错历史项）——栈账表明应用的正是栈顶条目、条目本身没错，错在缺条目；② selrefresh 配对错位——本窗根本无 selrefresh 发生；③ 重载消费顺序丢字——视图文本与被应用条目的载荷逐字一致，重载忠实；④ 断言取值早于落定——轮询 5s 内视图恒定在旧条目态，非时序问题。

### 修法（场景量法更正，判据原文不动）

- 新增 `typeViaDelegateChain(tv, s)`：按键盘同序直调委托二法——先 `shouldChangeTextIn`（检查点馈入/结构分流的本体代码），放行才 `replace` 落字并补 `didChange`；返假（回车拆块等结构支自行落模）即止、不代落字不补 didChange。被调的是应用本体，合成的只有调用动作本身。
- viewSyncStep 三处键入（庚/辛/回车）全改走此面；断言名与期望值（view_reverts_while_focused / caret_restored / post_undo_type_survives_split）一字未动。附带纠正：旧量法下回车是把字面 `\n` 塞进视图文本、从未走 splitBlock 结构支，`post_undo_type_survives_split` 此前是空过——新量法下回车真走拆块支，断言才名副其实。

## 二、三指手势定因：投递面从未接通（前批结论更正）

### 更正

前批报告症 ① 的落点「undoManager 转发投递、手势第一次真正接通」被真机推翻，特此明写更正：接线（覆写在位、转发本体正确）无误，但**投递从未发生**——前批把「接线在位」当成了「通道接通」，其 §五终判项 1 正是为此留的，本批以真机证据结案。

### 证据（proven，除注明外）

- 路线行字面核对无误：`EDIT undo route system-gesture` / `EDIT redo route system-gesture`，且在 EngineUndoManager.undo()/redo() 首行无条件落行（先于 `engine?.undo()`）——管理器只要被调用过一次，行必在。
- 桥 diag_search `system-gesture` 全天（0.9.76 全部会话，含 21:47 与 21:54 两轮场景运行、21:58 用户自发尝试窗）：**0 命中**。即 EngineUndoManager 在真机上从未被调用过一次。
- 用户尝试窗（21:58:41–21:59:04，第一手复拉）：仅 dedup×2 + selrefresh×2（真实键入馈入）与一条菜单撤销步行；无任何手势投递痕迹。
- 逐环排查：
  - **管理器本体**：覆写在位、engine 在 getter 内同步、canUndo/canRedo 直读引擎旗——即便 engine 为 nil，undo() 被调用也会先落路线行。故断点不在管理器内。
  - **响应链解析**：苹果 Undo 架构口径为「自 first responder 上行取第一个 undoManager」。本应用编辑时 FR 为 EditorTextView、其覆写即在链首——解析口径下本应命中。此环无法从外部再分（inferred）：系统编辑手势的识别器装载面与解析细节不公开，结合下条，本批不押注此环。
  - **识别面（结构性死点）**：E2 时代的自加识别器装在单块文本视图小条上——手势识别器只收命中自身视图的触点，三指自然落幅远大于一条段落的高度，触点大多落在条外，识别器收不齐三指（且触发点零打点，死活不可证，0.9.75 窗内无步行实证）。系统编辑手势的识别器同理绑定文本交互面——小条文本视图嵌在 SwiftUI 滚动视图内的层级里，这正是与备忘录类「整页即文本视图」应用的结构差异。
  - **DragPressEngine**：编辑态对文本行 disarmed（shouldReceive 返 false、不追踪触点），长按 480ms/10px 对 flick 天然失败——排除吞手势（代码实读）。
  - **editingInteractionConfiguration**：全仓无覆写（默认 .default），非人为关闭。

### 修法（单主投递，不押注系统面）

1. **新引擎 `UndoSwipeEngine`**（MomentDrag.swift，与 DragPressEngine 同挂载点）：每编辑器滚动视图一个（关联对象），一对三指 UISwipeGestureRecognizer（左 = 撤销、右 = 重做）。识别面 = 整页滚动视图——编辑面内任意落点的触点都在祖先识别器追踪内，与焦点落在哪个块无关。触发即落路线行（与转发面同一字面，判读单源）并直达 `EditorModel.undo()/redo()`。
2. **滚动仲裁单点收口**：绑定时把宿主 pan 的 `maximumNumberOfTouches` 钳为 1——三指序列不再被 pan 抢成滚动（单指滚动口径不变；双指滚动在编辑面无消费方）；识别器侧并行放行（shouldRecognizeSimultaneouslyWith 对自家识别器返 true）、cancelsTouchesInView = false。
3. **绑定面**：DragPressAnchor 新增 `editor` 字段（行构建点与四回调同源传入），其 Coordinator 在找到祖先滚动视图的同点把在席 EditorModel 绑进 UndoSwipeEngine（与按压引擎共用发现点、随行注册保鲜；延迟入树路径同达）。
4. **系统面退场防双投**：EditorTextView 覆写 `editingInteractionConfiguration = .none`——三指手势在编辑语境下由 UndoSwipeEngine 单主。代价明记：三指捏合复制/粘贴、三指点按菜单随系统面同关（复制/粘贴与编辑菜单仍有长按选区菜单面；且该族手势在本应用从无可达证据，不构成已验功能的回退）。摇一摇撤销与编辑菜单撤销项走 undoManager 解析、不经编辑手势面，不受影响；EngineUndoManager 转发面保留（其路线行仍是该面的到达判据）。

## 三、首撤无可见效果定因：同态条目占据栈顶（与 A 同源）

### 形态

A 与本项是同一账本问题的两面：**撤销栈顶条目与「最后一次真实编辑」不对应**。A 是真实编辑没生成条目（撤销退过一格）；本项是无编辑的会话锚占据栈顶（撤销退零格）。

- 会话锚（pushHistorySessionStart → recordOpBoundary）以**当前文档态**入栈。用户编辑后辞焦再入（焦点回落/换块再回），当前态已含全部编辑——新锚的载荷与当前文档逐值相等、键相等；其后无新编辑时它就是栈顶。下一次撤销（任何入口）弹出它、应用同态：文档不动、只消耗一次撤销，用户呈「撤销没生效」。
- 真机对账（21:59:04 步行）：`undo=2 redo=1 focus=b-e0b2406e@0+0` + 随后的 barrier skip——@0+0 是会话锚的特征 sel（didBeginEditing 瞬间捕获、早于落点落位，前批症 2-4 已实证）；同窗两次 selrefresh 证明真实爆发条目的 sel 已被刷为真值，若弹的是爆发条目 focus 不会是 @0+0（inferred-strong：弹出者为会话锚）。
- 屏障（historyBarrierKey）只挡「撤销/重做刚应用之后的那一次焦点回落」，挡不住编辑会话中途的辞焦再入——本项形态正在屏障覆盖之外。

### 修法（核心步进单点，消费侧零补丁）

`UndoHistoryCore.performUndo/performRedo` 步进前整段丢弃栈顶**同态前缀**（条目键 == 当前键，判据与去重同源的规范键）：

- 只对第一个异态条目走既有步进口径——一次调用恰一步可见变化、当前态只压对方栈一次、断链不变；每次跳步落 `step-skip side=undo/redo n=N` 事件行（经既有 eventSink → Diag `EDIT undo core step-skip …`）。
- 全同态则抽干返回 nil、对方栈不动（无事发生不伪造重做尾；canUndo 据实归假）。
- 净零编辑同归此理：打字又删回（爆发条目键 == 当前键）在撤销时同样被跳过——净变化为零、本无可撤，跳过后落更早的真实步，与用户口径「第一次撤销必须肉眼可见地生效」一致。
- 场景兼容性逐项对过：steps 1–6 全部步进的栈顶皆异态（爆发锚 vs 爆发后态、替换步、重做尾等），深度账（n0/n0+1、merged/dedup 计数、barrier_skips_3）不受影响；baselineStep 空栈仍走 step-empty 原路；clampStep 的步行计数（一调用一余栈行）不变（跳步不产生步行、只产生 core 事件行）。

## 四、断言（[125] UR125，组号自 [125] 起编）

- UR125-1/2（普查）：核心双侧步进段内同态跳步三件（键等判据/整段丢弃/step-skip 字面）在位。
- UR125-3（宿主表驱动，swiftc 实跑）：单幻影跳过恰落真实步（当前态只压 redo 一次）/ 全幻影抽干返 nil 且 redo 不动 / 无幻影零跳步无事件 / 混合链往返逐值不变 / 重做侧同态镜像 / 净零爆发不留幻影步。
- UR125-4（普查）：UndoSwipeEngine 接线全集（双向三指识别器各一、路线行 + armed 行、pan 触点钳、锚点绑定调用、行构建点传 editor）。
- UR125-5（普查）：editingInteractionConfiguration .none 单处在位 + EngineUndoManager 转发面保留。
- UR125-6（普查）：场景委托链驱动定义在位、viewSyncStep 三处调用、撤销场景段内 `.insertText(` 零残留。
- UR125-7（普查）：漏斗单点不移——模型 undo/redo 仍各直调核心步进一次、模型内无消费方剥栈残留（防补丁回潮）。
- 负对照（副本回植、禁 git checkout，实跑）：核心跳步段整删 → UR125-1 恰红 + 表驱动恰红 5 项（g1×3/g2/g6）；识别器触点 3→2 → UR125-4 恰红；场景首键回植 insertText → UR125-6 恰红两腿；删 .none 覆写 → UR125-5 恰红。

## 五、验证（本机口径，源码面）

- swiftc -parse：五个改动文件全过（本机 Swift 6.4.2 工具链）。
- verify_ios.sh 双跑（本分支）：两遍 [125] 两行皆绿、[121] 不回潮；第二遍全量对账——✓ 855 = 基线 853 + UR125 新增 2，✓ 集合 diff 仅此两行；✗ 集合与基线（96e1b47，release-0976 worktree 同机同跑）逐字同集 6 项（ipa/Assets.car/开屏矢量×2/语言包/SG49-4 样本——皆本机无构建产物的环境红，与前批基线口径一致），**零新红**。
- 棘轮不抬帽：PD73 CNT=406 / FLOOR=34 / PRES=1408 与基线逐值相同（本批未新增文件、build-app2.sh 接线零改动）。
- UR125-3 宿主表独立复跑亦全过（`UNDO_SKIP_PASS`）；负对照账见 §四末段（四种回植各自恰红对应项，核心回植另使表驱动恰红 5 项）。
- 本批按任务纪律不推送、不出包；类型级编译与真机结论归组版 tree 冒烟 + §六终判项。

## 六、装机终判项（未冒充已验）

1. **三指手势（本批主判据）**：编辑任意篇、键入数键后三指左滑——文字应当场回退一段，Diag 须见 `EDIT gesture swipe armed`（开编辑页时已落）+ `EDIT undo route system-gesture` + 紧随的 `EDIT undo 余栈`（深度 −1）；三指右滑同理见 redo 路线行与步行。主线在用户实滑后拉 Diag 对账（路线行有无 + 余栈变化）即定案。
2. **首撤可见**：编辑后点「完成」收键盘、再点开同块（制造辞焦再入），随即三指左滑或菜单撤销——第一次就应回退到真实编辑步（Diag 可见 `EDIT undo core step-skip` 行即跳步在工作）。
3. **桥景复跑**：undo_redo_roundtrip 全 8 步（含 step 7 新量法）随下一组版在真机跑通；step 7 的庚步撤销后 Diag 应见步行 focus=@6+0（馈入 sel 真值）、视图回「自检段落甲己」。
4. 已知代价复核：三指捏合复制/粘贴、三指点按呼出菜单已随系统面关闭（见二.4）——若用户要回此二者，需另立「捏合面自有识别器」批，不在本批范围。
