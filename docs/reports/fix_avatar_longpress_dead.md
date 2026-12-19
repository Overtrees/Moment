# 头像长按没反应根治 — fix_avatar_longpress_dead

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 任务来源：用户 2026-11-30 真机急报（0.9.80）：编辑页标题坞头像长按没反应；指示不行就按红线重构。
- 基线：main `b7a238a`（0.9.80，头像门禁 [139] 在此版）。worktree `~/workspace/Moment-avatar-press`，分支 `fix/avatar-longpress-dead`。未推送、未出包（随 0.9.81）。

## 一、排查账（逐项定界）

主线一手证据（桥 Diag，0.9.80 真机，用户尝试时段约 11:17:23–11:18:05）：8 行 `EDIT avatar tap gated`、同窗无任何长按拾起/进编辑态行。本线复核结论：

1. **点按链活、长按链从未生效（proven）**：点按全数到达钮本体并被门禁挡下（gated 行 8/8），而 `EDIT card edit enter __avatar__ (avatar)` 零行——`enterAvatarEdit()` 在真机从未被调用，即 [139] 挂在头像钮上的 SwiftUI `.onLongPressGesture(minimumDuration: 0.48)` 的动作闭包从未触发。命中面本身无问题（同一触点点按可达），死点在手势识别一环。
2. **哨兵/latch 路径无病（proven，代码直读）**：`enterAvatarEdit` 写同一 `cardEditBlockId` + 进入时戳、`isCardEditing` 单点判定、退出汇聚（行点按/容器点按/完成/Esc）与 `avatarTapIsEnterTail` 0.3s 收尾吞噬，构成完整且无第二写面——它们只是从未被进入面调用。收尾窗同理从未被触发过，非误吞病灶。
3. **反馈面无缺口（proven，代码直读）**：编辑态呈现 [139] 已备——`EditStroke(faceRadius: 36)` 蓝环（与卡同构件、同心派生、`.allowsHitTesting(false)`、由同一谓词在 overlay 读点守）。用户体感「没反应」= latch 从未成立、蓝环从未有机会出现，不是呈现缺失。裁定禁的是引导文案、未禁状态呈现；呈现已由蓝环承担，本线不新增呈现件。
4. **具体死法 unknown（诚实标）**：SwiftUI 长按究竟死于钮内建手势竞争、祖先仲裁还是位移容差，无从指认——该路径零打点，失败形态在 Diag 上完全不可见（此盲区本身记账，见落码打点项）。但**失败类 proven**：本应用 SwiftUI 侧长按仲裁有三轮前科（拖拽拾起 0.9.14 SwiftUI sequenced 手势、0.9.36/0.9.47 行级长按叠压，均真机死亡），存活形态是 UIKit 单识别器引擎（DragPressEngine：并行姿态全放开 + 全程打点，0.9.49 真机 proven）；头像 [139] 以「标题坞在滚动视图外、引擎不可直达」为由自起炉灶 SwiftUI 手势，是第四个同型死例。
5. **处置（用户指示 + 红线 ⑤）**：独立识别器结构性不可靠成立——整组退役、收编与卡片同源的 proven 形态，不留双轨（`.onLongPressGesture` 调用形全文件归零，AV139-3/AP150-5 双锁）。

## 二、落码

1. **新文件 `MomentAvatarPress.swift`**（按作用独立成文件）：
   - `AvatarPressRecognizer`：恰一枚 `UILongPressGestureRecognizer` 全程所有按压序列；参数与 DragPressEngine 逐值同源（0.48s / 10pt，AP150-2 跨文件对读锁）；`cancelsTouchesInView = false`（点按仍归钮本体）；delegate 姿态与引擎同口径——`shouldRecognizeSimultaneouslyWith` 对全部识别器并行放行，本识别器降为纯计时 + 位移判定，不参与平台互斥仲裁（引擎 0.9.49 定案：互斥强杀是混合层级长按死亡主通道）；`shouldReceive` 以锚点帧（= 头像钮帧）过滤命中，帧外触摸不认领、不打点。
   - **全程打点（盲区根治）**：认领 `EDIT avatar press target x/y`、状态变迁 `EDIT avatar press state=<state> ms=<距认领> disp=<位移>`（与 `DRAG press state` 同式、.changed 只记首条）、装载 `EDIT avatar press attached`、入窗等待超时 `EDIT avatar press attach timeout (no window)`——下次若再死，Diag 一行即可指认死法。
   - `AvatarPressAnchor`（DragPressAnchor 后继形）：0 尺寸寄生视图挂头像钮 background（帧 = 钮帧），把识别器装到祖先链顶端视图并以本视图为命中帧源，离树经 ViewTreeWait 等入窗补装、dismantle 摘除。宿主选择：标题坞不在滚动视图内、无引擎的语义祖先面；中间层是否为钮与锚点的共同祖先随 SwiftUI 承载结构变化、不可假设，故恒取窗口下最高祖先（保证共同祖先）+ 帧过滤收口——与引擎「宿主祖先 + 帧过滤」同构。
2. **MomentEditorView 头像钮接线**：点按分流抽为 `avatarTapAction()`、长按投递抽为 `avatarLongPressFired()` 两单点——钮本体 action、UIKit 识别器 `.began`、自检驱动面动作三方同体调用；门禁谓词/收尾吞噬/换图链逐字未动。新增 `editor.avatar` 自检注册面（longPress/tap/dismiss 三动作 + editing/stroke/picker/choice/tail 五回读）。
3. **桥景 `avatar_longpress_gate`**（夹具 .blocks）：常态点按 gated → 长按进入（哨兵 + 蓝环 + enter 行）→ 收尾窗落定后点按达选图器呈现旗 → dismiss 收面 → 点段落行退出汇聚 → 再点按复归 gated，全链状态机断言。
4. **构建接线**：build-app2.sh 全遍收录新文件（60 遍 + avatarpress.o ×2 + primary 一遍，与 [141] homerows 同例）。

## 三、断言

- **新组 [150] AP150-1..7**（组号沿革：[142]–[149] 为在飞线预留，自 [150] 起编）：文件构成 / 参数同源对读 / 仲裁姿态与帧过滤 / 全程打点四行 / 钮接线两单点 + 旧载体零残留 / 构建接线 60 遍 / 门禁全链景在位。
- **AV139-3 改判**（沿革注于组头）：初版锁 SwiftUI 载体在位——载体既已证伪退役，改锁 UIKit 锚点承载 + 旧载体段内零残留；谓词读数 2→4（钮守卫/蓝环/自检面 editing·stroke 两回读，同谓词单点，计数随消费面登记）；0.48 同值锁移 AP150-2。判据强度不变（进入面单点 + 参数同源 + 零文案等余项原样）。
- **连带改判**（新文件入构建的机械后果，均为计数/名集口径、判据不变）：全仓构建遍数断言 59→60（shell 34 处 + TS95 python 1 处；DT46-6 为集合对账、自动跟随目录集）；B25-11 场景名集 24→25（增 avatar_longpress_gate）。
- **负对照三件实跑恰红且红因对位**：摘锚点接线 → 仅 AP150-5 红；长按时长改 0.30 → 仅 AP150-2 红；景名改字 → 恰 B25-11 + AP150-7 红。还原后绿集与对照前逐字一致。

## 四、验证账

- swiftc -parse（Swift 6.4.2）：新文件 + 改动两文件（MomentEditorView / MomentBridgeUITest）全过（parse 不查类型，类型终验随组版 tree 冒烟构建段）。
- verify_ios.sh：pristine 基线（同基线另开净树实测）885 ✓ / 6 ✗；改后双跑均 **892 ✓ / 6 ✗**——绿增量恰 AP150 七项，余绿集 diff 仅构建计数文案（59→60 遍）与 B25-11 景数文案更新，零绿丢失；红集与基线逐字同集（6 红全为产物缺失环境红）。PD73 棘轮 CNT=406 / FLOOR=35 / PRES=1408 双跑恒等、未抬帽。ALL PASS 汇总行增列 [150]。

## 五、装机终判（随 0.9.81 组版）

1. 编辑页长按标题头像约半秒：Diag 依次见 `EDIT avatar press target` → `EDIT avatar press state=began ms≈480` → `EDIT card edit enter __avatar__ (avatar)`，且蓝环出现（手指下/抬手后可见）。
2. 抬手不直接开换图面（enter-tail 行或无动作）；再点按才出选择框/选图器，换图与恢复默认行为如旧、落盘可回读。
3. 点任意块行/完成收尾后蓝环消失（退出汇聚与卡同路）；退出后点按头像复归 gated。
4. 桥景 avatar_longpress_gate 装机复跑全步绿。
5. 若再现没反应：以 `EDIT avatar press state=` 行的 state/ms/disp 指认定界（未 began 即 failed/cancelled 看 ms 与 disp）——本版起该链全程留痕，不再有盲区。

证据分级：进入面单点接线与状态机全链由桥景 proven；识别器在真实触摸下的 began 物理投递不在桥证据面，归上述真机格终判。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 新组 [150] AP150 与孤儿线 [150] OG150、步 7 线 [150] US150 三撞，组版时改判 **[157] AP157**（组头与 [139] 块内跨引沿革已同步，锁值/判据一字不动）；构建计数随合流实树改判 61（本线落线时 59→60，合流后含 recyclebin 共 61 文件，CS88/DC120-4/AP157-6 等计数锁已按实树对账）；本报告内 [150]/AP150 字样为落线时原貌，以组版后编号为准。装机五格留 release_0.9.81.md §四装机执行。
