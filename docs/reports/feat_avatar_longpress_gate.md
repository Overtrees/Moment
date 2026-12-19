# 头像长按门禁 + 手势页引导补齐 — feat_avatar_longpress_gate

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_avatar_longpress_dead.md 取代


- 任务来源：用户 2026-11-30 裁定审计登记项 D-7（audit_full_20261129 §三）：标题坞头像点按直达选图器纳入「长按进编辑态」加图门禁；头像长按不加引导词、默认头像为恐龙头像；手势页补齐长按机制引导（已部分存在则只补头像条）。
- 基线：main `9a0e252`（0.9.78）。worktree `~/workspace/Moment-avatar-gate`，分支 `feat/avatar-longpress-gate`。未推送、未出包。

## 一、普查账（落码前通读）

**头像全链**：编辑器标题坞 `avatarButton`（MomentEditorView.swift，两态共用）是唯一换图入口——点按按有无自定义头像分流 `showAvatarChoice`（确认框：更换/恢复默认）或直达 `showAvatarPicker`（PhotoPicker → JPEG data URL → `Library.setAvatar`）。首页头像（MomentHome.swift）是设置页导航钮（无 memoId、恒恐龙面），非换图入口，不在本门禁面。默认头像 = `AvatarView` 无自定义图时回退 `DinoView` 恐龙线稿（2026-11-28 构图定案），裁定「默认恐龙头像」与现状一致、保持未动。头像面既有引导文案：零（钮内只有 AvatarView，无任何提示字样）——零文案为现状、由 AV139-4 锁住防回潮。

**卡块门禁单点**：`EditorModel.cardEditBlockId` 单状态 + `isCardEditing(_:)` 唯一判定谓词 + `enterCardEdit/exitCardEdit` 写面；退出汇聚 = 行点按 noteRowTap、容器点按、scrim、完成、Esc、删块。图面消费点只读谓词分流（常态不开选图器、编辑态才开）。

**手势页现行条目**（GesturesView.rows，5 条）：滑动（左滑列表行）、长按拖拽（拾起排序/编辑中长按选字）、斜杠命令、双栏编辑、快速搜索。长按机制引导属部分存在（只讲拾起与选字，未及进编辑态）——按裁定口径只补头像一条，不另立卡编辑态条。

## 二、落码

1. **状态机同点扩展**（MomentEditorModel.swift）：新增哨兵 `avatarEditId = "__avatar__"`（块 id 恒 b- 前缀、不撞）与 `enterAvatarEdit()`——写同一 `cardEditBlockId`、Diag 同前缀（`EDIT card edit enter __avatar__ (avatar)`）；判定仍只有 `isCardEditing` 一处，头像消费读 `isCardEditing(EditorModel.avatarEditId)`；退出全走既有汇聚（点任意行/容器/完成/Esc 即退，exitCardEdit 内加哨兵分支清进入时戳）。不另起第二套状态/判定。
2. **头像钮门禁分流**（MomentEditorView.swift `avatarButton`）：点按先过谓词守卫——非编辑态只记 `EDIT avatar tap gated` 不开任何换图面；编辑态内点按走原有分流（有自定义→选择框、无→选图器），选图/落盘链逐字未动。
3. **长按进入**：`.onLongPressGesture(minimumDuration: 0.48)`——与 DragPressEngine 拾起时长 0.48 同值（最大位移默认 10 与引擎 allowableMovement 同口径），不新造数值。标题坞在滚动视图之外、引擎（滚动视图绑定）不可直达，故以 SwiftUI 等值手势承载，时长源由 AV139-3 跨文件同锁。
4. **收尾抬手确定性**：长按 perform 在按住满 0.48s 时触发（手指未抬），其后抬手是否再触发钮点按属框架手势仲裁的未文档化次序——不押此语义：`enterAvatarEdit` 记进入时戳，点按分流以 `avatarTapIsEnterTail()`（进入后 0.3s 内）判收尾抬手并吞掉（记 `EDIT avatar tap enter-tail`）。由此两步形态（长按→见蓝环→再点按→换图面）与仲裁次序无关地成立；最坏退化也只是「长按满后抬手被吞、需再点一次」，门禁性质（常态点按绝不开选图器）在任何次序下不破。
5. **编辑态呈现**：编辑态时头像外加 `EditStroke(faceRadius: 36)` 蓝环——与卡同构件、同心派生（72 圆面半径 36、环半径 39），出现由同一谓词第二读点守。
6. **手势页补条**（MomentSettings.swift GesturesView）：rows 在长按拖拽条之后、斜杠条之前插入头像条（相邻成组）：图标 `Icons.personCropCircle`（MomentIcons.swift 单源新增 `person.crop.circle`），文案新键 `gestures.avatar_name` / `gestures.avatar_desc` 五语齐备（真源 rust/apps/web/lang/*.json，键总数五包齐平 478→480）。头像面不新增任何引导键（分叉单点登记于 avatarButton 注释与本报告）。

## 三、断言（verify [139] AV139-1..6，Python 普查形态、棘轮零增量）

- AV139-1 门禁分流单点：守卫前置于换图面赋值 + gated Diag；换图面赋值全文件计数恒定（showAvatarChoice=1、showAvatarPicker=2=头像钮+选择框「更换」项）。
- AV139-2 状态机同点：哨兵定义、enterAvatarEdit 写同一状态、isCardEditing 定义恰一、收尾时戳判定与退场清戳在位。
- AV139-3 长按 0.48 与 DragPressEngine 源同值 + EditStroke(36) 呈现 + 段内谓词恰 2 读。
- AV139-4 头像面零文案：avatarButton 段内无 Lang.t 消费、无 edit_add_hint。
- AV139-5 手势页头像条在位 + 序位（长按条后/斜杠条前）+ 图标单源。
- AV139-6 五语 parity：五包含两新键、非空、键数齐平。
- 负对照四件实跑恰红且红因对位：摘守卫→AV139-1/3；摘手势条→AV139-5；长按改 0.30→AV139-3；ko-KR 摘 desc 键→AV139-6。

## 四、验证账

- swiftc -parse（Swift 6.4.2 本机工具链）：改动四文件全过。
- verify_ios.sh：基线（9a0e252 净树）871 ✓ / 6 ✗；改后双跑均 872 ✓ / 6 ✗，✓ 增量恰 AV139 一项、两跑绿集逐字恒等、红集与基线逐字相同（6 红全为产物缺失环境红：ipa/Assets.car/开屏 JSON/语言包产物/SG49-4 样本）。PD73 棘轮 CNT=406 / FLOOR=34 / PRES=1408 双跑恒等、未抬帽。ALL PASS 汇总行增列 [139]。

## 五、装机终判（随下一组版）

1. 编辑页常态点按标题头像：不开选图器/选择框，Diag 见 `EDIT avatar tap gated`。
2. 长按头像约半秒：出蓝环（Diag 见 `EDIT card edit enter __avatar__ (avatar)`），松手不直接开换图面；再点按才出选择框/选图器，换图与恢复默认行为如旧。
3. 点任意块行/完成收尾后蓝环消失（退出汇聚与卡同路）。
4. 手势预览页 6 条、头像条在长按拖拽条之后；五语切换文案齐。
5. 桥景 settings_surface_roundtrip 的手势页 rows 读数随之 5→6，复跑时按新值对账（场景判据若锁 5 须由组版线改指，本线先行登记）。
