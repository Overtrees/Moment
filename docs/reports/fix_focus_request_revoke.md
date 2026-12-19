# 编辑器聚焦竞态根治——失焦/收口点撤销待投递聚焦请求（fix/focus-request-revoke，随下一版车）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 main 71ad3817（0.9.92）。来源：0.9.92 装机判读裁定线
fix_roundtrip_adjudicate_0992 §1.3 产品侧伴生发现（机制 +
真机指纹 proven，本线未重查、通读源码逐项对位一致）。
不出包、不推送。证据分级：proven = 源码直读 / 本地真编译
真跑；inferred = 机制推断；unknown = 本线不可得（真机收益
待装机格）。

## 定罪事实（裁定线 §1.3，本线对位复核 proven）

- `mdBranch`（MomentEditorView.swift，行分支单源）在
  `editingBlockId == id` **或 `focusBlockId == id`** 时判
  editing；`textViewDidEndEditing`（MomentEditorText.swift
  Coordinator）只清 `editingBlockId`、不清 `focusBlockId`。
- 聚焦请求三元组（focusBlockId + pendingCaretOffset +
  pendingSelectionLength）的投递（BlockTextView.updateUIView
  两支 + didMoveToWindow 入窗钩）与投递后清账（consumeFocus-
  Request 成功支、已聚焦落点支）皆异步（DispatchQueue.main
  .async）；done 的 resignFirstResponder 落在「已置下未清
  账」窗口内时，辞焦后的更新轮会把残留请求重新投递 →
  becomeFirstResponder 把已 leave 的块拉回编辑。
- 真机指纹（裁定线 Diag 实读）：步 2 done+leave 后
  `EDIT donecapsule expand`（键盘重现）、branch 恒 editing、
  须第二次 done 才出现 leave→queued→ready→preview 全链。
- 真人路径窗口极窄但非零：斜杠插入后立即点完成（投递/
  清账未落定）可触发；场景以驱动速度连发 apply→done 必中。

## §1 消费方普查（先行，proven 源码直读）

请求三元组：`focusBlockId`（EditorModel.swift:282
@Published）+ `pendingCaretOffset`（:2420 附近，随 split
段声明）+ `pendingSelectionLength`（其下）。`focusCaretEnd`
为配套落点模式旗（见 §1.4 判读）。

### 1.1 置下点（生产者，全量落名）

| # | 置下点 | 目标 | 配套 |
|---|---|---|---|
| P1 | EditorModel.beginMdEdit（点按预览回源码） | 本块 | editing 同置、caretEnd=true、无 offset |
| P2 | applySmartPrefixIfNeeded divider 支 / convertSmartPrefix | 转换块 | offset 0 / 文末 |
| P3 | insertPastedImage | 图后文本块/尾随段 | caretEnd=false |
| P4 | splitBlock | 新块 nb | caretEnd=false（落新块首） |
| P5 | exitEmptyBlock / styled 退出（:2414 段） | 本块 | caretEnd=true |
| P6 | mergeBlockBackward 三支（空删/并 prev/并列表末项） | 存活块 | junction 或 caretEnd |
| P7 | mergeBlockForward 三支（空删/并 next/并列表首项） | 存活块 | junction/0 |
| P8 | insertLines（多行粘贴） | 末块 | 末行长 |
| P9 | exitListItem | 新段落 p | caretEnd=false |
| P10 | applyInlineSlash（行内命令全支） | 触发块 b | offset 按命令（mathInline 等） |
| P11 | applySlash 块型各支（整表换型/mathBlock/divider/列表拆项/image/gallery/卡尾随段/末尾统一落点） | 目标块 | token 起点等 |
| P12 | applyLink | 触发块 b | 选区尾/字面尾 |
| P13 | headingEnter | 新空段 p | — |
| P14 | submitMusicInput / pasteCard | 卡后文本块/尾随段 | — |
| P15 | mergeListItemBackward / mergeListItemForward 各支 | 存活项/前块/新段 | junction/0/caretEnd |
| P16 | restoreSelection（撤销/重做选区恢复，含 fallback 与 none 收口） | 条目单元/首单元 | sel 钳制值 |
| P17 | crossBlockArrow / navFocus 未注册兜底支（A-4） | 相邻单元 | caretEnd 显式 |
| P18 | EditorView.focusHotZone（正文下方空白点按落焦） | 栏末文本块 | caretEnd=true |
| P19 | EditorSeatRegistry.focusBlock（桥 editor_focus_block 地基） | 在席块 | caretEnd 入参 |
| P20 | XSelBridge：selectAllXSel / placeXSelCaret / replaceRange 光标回落 | 锚点/落点块 | charOffset 换算值 |
| P21 | 场景面 UITestScenarioUndoRedo.requestFocus（与应用同面喂入） | 指定块 | 场景入参 |

共同形态：全部置下点均为模型 op 内的**同步**赋值，且同
op 内完成结构变更（拆/并/转/删目标外块）——置下与目标变
更是同一原子步，不存在「旧请求指向被 op 换掉的目标」的
残留面（§1.3 收口判读据此）。

### 1.2 消费点（投递/读面，全量落名）

| # | 消费点 | 形态 |
|---|---|---|
| C1 | BlockTextView.updateUIView 聚焦请求支（focusBlockId==本块 ∧ ¬FR → consumeFocusRequest） | 投递（becomeFirstResponder + 落点 + 异步清请求） |
| C2 | BlockTextView.updateUIView 已聚焦落点支（==本块 ∧ offset ∧ FR → 直落选区 + 异步清三元组） | 投递（光标面） |
| C3 | BlockTextView.attemptPendingFocusClaim（didMoveToWindow 入窗钩 → consumeFocusRequest） | 投递（因果重试面） |
| C4 | consumeFocusRequest 耗尽支（try≥3 清 focusBlockId + pendingCaretOffset） | 清账（失败定账） |
| C5 | EditorModel.currentSel（pushHistory 选区读取：focusBlockId 在飞时以其落点为选区） | 读面 |
| C6 | EditorView.mdBranch（行分支判据：focusBlockId==id → editing） | 读面（呈现） |
| C7 | EditorView 行面 state 字典 editor.view#focusBlockId（BridgeTools 快照同读） | 读面（判读） |
| C8 | claimInitialFocus（新建篇初始落焦）：读 pendingCaretOffset 作落点 | 相邻面消费（见 §1.4） |

### 1.3 收口点普查与判读

| 收口点 | 现状（改前） | 本线判读 |
|---|---|---|
| S1 「完成」finishEditing（EditorView，done 胶囊 ✓；场景 resignFocus 同体模拟） | 只 sendAction 辞焦 + exitCardEdit，不动请求 | **应撤销（无条件形）**：done = 编辑会话收口，其时刻任何待投递请求皆与收口相悖；窗口 (a)「已置下未投递」与 (b)「已投递未清账」同归此点收口 |
| S2 textViewDidEndEditing（Coordinator） | 清 editingBlockId（目标限定）+ MD leave 记行 + 字体补重建 | **应撤销（目标限定形）**：竞态的直接收口点——被拉回的块正是失焦块本身；目标限定与既有 editingBlockId 清账同纪律 |
| S3 deleteBlock | 清 cardEdit/cardMenu/selected，不动 focus 面 | **应撤销（目标限定形）**：目标块删除后无视图可消费请求，旧形态 focusBlockId 永久悬空、污染 C5/C6 读面；本线在删块卫生同点补齐 |
| S4 拆/并/转/粘贴等结构 op 的目标变更 | op 同步以新三元组覆写（§1.1 共同形态） | **不另撤销**：覆写即目标变更的原子收口，旧请求不跨 op 存活；撤销面再介入只会误杀新请求 |
| S5 撤销/重做（applySnapshot + restoreSelection） | restoreSelection 恒收口三元组（命中/ fallback 置新、none 清空） | **不另撤销**：自有收口完备；且本线 S2 的目标限定正为保此路径的新请求不被旧块失焦误杀（§2 反事实） |
| S6 编辑器离开（closeEditor → pop/dismiss） | commitTitle + saveNow，不辞焦不撤销 | **不另撤销**：EditorModel 为会话级实例、随会话释放，请求无会话外存活面；FR 块视图拆解时 S2 目标限定形自然收口其自身请求 |
| S7 拾起收敛 convergeSelectionOnPickup（辞焦支） | 对被拾起块 tv 辞焦 | **不另撤销**：武装口径下被拾起块非编辑块、其 tv 辞焦走 S2 同路（若其恰为请求目标，S2 目标限定形收口）；本点非会话收口、不越权清他块请求 |
| S8 标题字段失焦（TitleTextField resign 两处） | 标题面独立收口 | **不涉**：标题焦点与块聚焦请求是两面；done 经 S1 时无条件形已覆盖「标题编辑中 + 残留块请求」组合 |

牵出待裁面：**无**。相邻面 wantsInitialFocus 单独登记
（§1.4），不属本线三元组、不动。

### 1.4 相邻面判读（登记，不动）

- `wantsInitialFocus` + claimInitialFocus（新建篇初始落
  焦）：独立旗面、独立有界重试与 CREATE claim 记行，
  非三元组请求。其消费 pendingCaretOffset（C8）是**读**
  而非请求本体；初始落焦发生在会话开始、done 胶囊随键
  盘在场才可点按，竞态窗口与本线定罪形态不同构。本线
  不动，登记主线知悉（unknown：该面是否存在同型真人
  窗口，本线未取证）。
- `focusCaretEnd` 不入撤销清账：模式旗由全部置下点逐
  次显式写（A-4 口径），读点恒被在飞请求门控——
  consumeFocusRequest 两支先判 pendingCaretOffset、
  currentSel 先判 focusBlockId；restoreSelection 恒配
  套非空 offset。故撤销后残留的 focusCaretEnd 无消费
  面（proven 读点直读），清之反而会改 claimInitial-
  Focus 的落点输入（其以 focusCaretEnd 为独立输入）。

## §2 根治设计（生命周期单点）

`EditorModel.revokePendingFocusRequest(target:via:)`
（置 restoreSelection 后，与选区恢复同属焦点生命周期
面）：

- 无条件形（target=nil）：清三元组 + 记行
  `EDIT focus revoke <id> via=done`；调用点恰一 =
  finishEditing，且在 sendAction 辞焦**之前**（辞焦引
  发的 DidEndEditing/更新轮到达时请求已不存在）。
- 目标限定形（target=id）：focusBlockId != id 即返回；
  调用点恰二 = Coordinator.textViewDidEndEditing
  （via=endEditing）、EditorModel.deleteBlock
  （via=delete）。
- 无请求在飞时恒 no-op 且不记行（常态收口零噪音、
  行为逐值不变）。
- 消费面（C1–C4 投递/清账形态）**逐字不动**：投递成
  功路径、异步清账、有界重试、入窗门全部保留——本
  线只在生命周期收口点增撤销，不在任何消费方打补丁。

**目标限定的反事实（设计前提，proven 机制）**：拆块
落焦中，新块 becomeFirstResponder 使旧块辞焦，
DidEndEditing（旧块）恒发生在新请求投递之后；若 S2
为无条件撤销，此刻三元组（新块请求、异步清账未落）
将被误杀——常态首试成功时清账与失焦的时序无构造保
证，误杀形态 = 拆/并/撤销后焦点请求随机丢失。目标
限定（请求指向新块 ≠ 失焦旧块）使该路径恒 no-op，
与 editingBlockId 既有清账纪律（== 本块才清）同构。

## §3 行为等价对照

| 路径 | 改前 | 改后 | 判读 |
|---|---|---|---|
| 常态点按落焦（UIKit 直达 FR、无请求） | 无请求在飞 | 三收口点恒 no-op | 逐值不变 |
| 拆块/并块/转块落焦（请求投递成功） | 投递 → 异步清账；旧块失焦不清请求 | 同左；旧块失焦撤销目标≠旧块 → no-op | 逐值不变 |
| 撤销/重做选区恢复 | restoreSelection 置请求 → 投递 | 同左；被拆解旧块失焦不误杀新请求（目标限定） | 逐值不变 |
| 斜杠行内 apply 后正常键入 | 落点支投递 → 异步清账 | 同左 | 逐值不变 |
| 斜杠 apply → 立即 done（竞态窗口） | 残留请求辞焦后重投递 → 键盘重现、branch 恒 editing、须第二次 done | done/失焦同点撤销 → branch 落定 preview、键盘不回潮 | **本线修复点** |
| 删请求目标块（请求未投递时） | focusBlockId 悬空、读面污染 | 删除同点撤销 | 修复点（卫生） |
| done 时标题编辑中 + 残留块请求 | 辞焦后块请求仍可投递 | S1 无条件撤销先行 | 修复点（同竞态） |

落焦全集回归门：既有落焦场景全集（roundtrip 五路、
undo_redo、create 初始落焦、跨块方向键、xsel 落点、
canvas 落焦）为装机判读回归面（§5），本地以 verify
既有落焦锁组（[65]–[189] 内 focus/claim 相关组）全绿
为静态门。

## §4 落码与断言

落码（4 文件，无新文件、构建遍数 70 不变）：

- MomentEditorModel.swift：新增撤销单点
  revokePendingFocusRequest（restoreSelection 后）；
  deleteBlock 卫生段加目标限定撤销（via=delete）。
- MomentEditorText.swift：Coordinator.textViewDid-
  EndEditing 首行加目标限定撤销（via=endEditing）。
- MomentEditorView.swift：finishEditing 在 sendAction
  前加无条件撤销（via=done）。
- MomentDiagCoverage.swift：editor 模块 anchors 增
  「EDIT focus revoke」（DC181 双向对账）。

新组 **[191] FR191 六锁**（verify_ios.sh，锁机制）：

- FR191-1 撤销单点本体：定义恰一 + 函数体三元组清
  账 + 目标限定守卫行 + 记行 + EMODEL 内 focusBlockId
  清账点恰二（restoreSelection 收口 + 本单点，第三
  清账点即红）。
- FR191-2 done 收口：finishEditing 内 revoke 行序在
  sendAction 之前（via=done 无条件形）。
- FR191-3 失焦收口：DidEndEditing 内目标限定撤销
  （target: parent.block.id）。
- FR191-4 删除收口：deleteBlock 内目标限定撤销
  （target: b.id）。
- FR191-5 记行 + 普查登记成对。
- FR191-6 消费面形态守恒：ETEXT 清账恰三（既有投递
  清账面）、EVIEW 零清账、投递单点/入窗补认领在位
  ——防消费方补丁回潮。

负对照（/tmp 副本变异，恰红）：摘 finishEditing 撤
销 → 仅 FR191-2 红；摘 DidEndEditing 撤销 → 仅
FR191-3 红；摘 deleteBlock 撤销 → 仅 FR191-4 红；
单点改无条件（去目标限定守卫）→ FR191-1 红（函数
体形态）；ETEXT 加第四清账点 → FR191-6 红。

## §5 装机判读预列（真机格，下一版）

- G1 竞态格（roundtrip 步 2 形态）：斜杠 mathInline
  apply → 驱动速度立即 done —— 期望：`EDIT donecapsule
  done` 恰一、branch 在 branchSettleMs 内落定 preview、
  done 后**无** `EDIT donecapsule expand` 回潮行、无须
  第二次 done；窗口命中时 `EDIT focus revoke … via=
  done|endEditing` 记行在窗内（未命中窗口——投递清账
  先于 done——时无此行亦合格，判读以 branch 落定与无
  expand 回潮为准）。
- G2 落焦全集回归：math_render_roundtrip 全步、
  undo_redo 场景、开新篇初始落焦、跨块 ↑↓、canvas
  空白点按落焦、xsel 全选/收拢落点 —— 全绿为门。
- G3 删除格：删块（含请求目标场景：拆块后立即经卡
  菜单删新块）后无悬空 focus 判读（editor.view#
  focusBlockId 为空）、无异常落焦。

## 验证账

- **真类型检**：build-app2.sh 全量构建 exit=0（70 文
  件逐个 primary 真编译、objects ok、链接成二进制
  25.8MB、打包成 ipa 13,831,648 B）；改动四文件
  （EditorModel/EditorText/EditorView/DiagCoverage）
  在其批次内 primary 编译**零 error**（全日志 error:
  计数 0、仅存量 warning）。环境账：首轮构建回执曾
  报 exit=1 中断于 check-macho 前（本机内存节流期），
  同构建其后完整重跑 exit=0 收口，非代码问题。
- **verify 全量**：**1071 ✓ / 0 ✗，ALL PASS（incl
  [65]–[189][191]）**；对账 1065（0.9.92 基线）+ 6
  （新组 FR191）= 1071 逐项闭合。首跑因本 worktree
  无 ipa 产物红 6 项产物缺失类（零源码锁红）、产物
  补齐后复跑全绿——产物类红与本线改动无涉（基线同
  形态）。
- **负对照（/tmp 副本变异，恰红实测）**：基线六锁
  全绿；摘 finishEditing 撤销 → 仅 FR191-2 红；摘
  DidEndEditing 撤销 → 仅 FR191-3 红；摘 deleteBlock
  撤销 → 仅 FR191-4 红；去单点目标限定守卫 → 仅
  FR191-1 红；ETEXT 加第四清账点 → 仅 FR191-6 红。
- **DC181 普查**：新锚「EDIT focus revoke」随 verify
  全量双向对账通过（清单声明 ⇔ 源码实存）。
- **未验 / unknown**：真机收益（竞态窗口在真人/场景
  路径的实际关闭）待下一版装机格 §5 G1–G3；wants-
  InitialFocus 相邻面同型窗口 unknown（§1.4 登记）。
