# 0.9.122 合流门四红处置账（fix_gate122_dispositions_20261205）

> 状态：证据层历史记录（处置账）· 适用端· 最近核对 2026-12-05
> 结论状态：历史证据

分支 `release/0.9.122`（主线组版树续笔）。对象：`verify_ios_merge_gate.sh` 实测四红——RA190-5、FR191-1、AX218（三处点名）。文档门在本线开工时已绿（主线先行处置的 docs 悬空引用一处不重复）。处置原则：先证后改——逐件在合并树上读代码/查沿革定性，真缺陷修代码、断言随机制漂移才改判并注血统（R51），禁盲目改期望值。

## 一、RA190-5「nt_code caret 漂移」——改判注血统（断言对象已随机制退役）

**定性（proven）**：断言锁的字面 `text: "码 \`$a$\` 尾", caret: 5` 是 math 自动闭合七格中 nt_code 格的夹具行。该格随双态线 370ee693 整批清零（`git log -S 'caret: 5'` 与 `-- MomentBridgeUITestMathSteps.swift` 双命中该笔：七格 + 夹具七段删除、`MomentDelimClose.swift` 433 行整删）。自动闭合是用户定案的双态重构中明令退役的机制（回车统一 commit、不补闭合靠派生重切），退役锁已由 [185] DA185-R 承接（文件缺席 + EMODELALL/UITESTALL/构建零残留，本线复核在位）。RA190-5 是双态线漏改的旧锁——锁的对象不复存在，非代码缺陷、非格表与代码矛盾。

**处置（改判）**：RA190-5 改锁行为承接面——「未闭合 $ 不补闭合」由 `md_dual_state` 景的未闭合公式负对照（`no_delim_line` 断言）承接，改判判据 = UITESTALL 内 `no_delim_line` 与 `"md_dual_state"` 注册双在位，承接断链即红。血统注记已写入断言旁注（RA190 步 7 裁定 → 双态退役格清零 → 本改判）；[190] 组头注同步补记；`MomentBridgeUITestMath.swift` 文件头沿革注补记格退役事实（原文仅存史）。

## 二、FR191-1「撤销单点漂移」——真缺陷，修代码（断言一字未动）

**定性（proven）**：红因 = EMODELALL 内 `focusBlockId = nil` 计数 3 ≠ 锁值 2。第三清账点为双态线新增的 `EditorModel.commitMdEdit`（MomentEditorModelMd.swift）——MD 提交（会话收口点）只清 focusBlockId 一元，绕过撤销单点 `revokePendingFocusRequest`：三元组不清账、无 `EDIT focus revoke` 记行。危害链逐环实证：

1. 投递面 `deliverFocusCaret`（MomentEditorRunLayout.swift）口径为「pendingCaretOffset 在位恒优先按其投递」——残留的 pending 会压过 focusCaretEnd 口径；
2. 多个聚焦请求置下点只写 focusBlockId + focusCaretEnd、不写 pendingCaretOffset（如 MomentEditorModelBlocks.swift 的 split/merge 路）——残留 pending 必然被这类后续请求继承，光标落错偏移（仅被目标块长度钳制）；
3. commitMdEdit 清 focusBlockId 后才 sendAction 辞焦，随后 textViewDidEndEditing 的目标限定撤销（target=eid）因 `focusBlockId != target`（已空）早退——三元组经此路也永不清账。
4. F-6 新消费面（边沿触发站立投递）本身不绕单点：投递恒以 focusBlockId 在位为门，撤销清 focusBlockId 即全关——绕过点只在 commitMdEdit 一处。

**处置（修代码）**：commitMdEdit 的自清一行整替为经撤销单点收口 `revokePendingFocusRequest(via: "mdcommit")`（无条件形，与 finishEditing 的 done 形同构——提交即会话收口），旁注写明定罪链。修复后 EMODELALL 清账点回 2（restoreSelection 无目标收口 + 单点本体），FR191-1 原判据**未改一字**即绿——锁的是机制不是病灶，此红正是该锁的设计用途。

## 三、AX218 三处点名——两处真缺陷修代码、一处等价路在组合点改判登记

### 3.1 MomentEditorMenus.swift:736 ICON-ONLY——真缺陷，修代码

mdBar 三入口③的样式钮（`openSlashBrowse()`，纯图标 `Icons.textformatSize`）为双态线新增 UI，尾窗内无任何 accessibilityLabel，VoiceOver 读作无标签钮。既有 11 个 a11y 键无一贴合（点按编辑/待办等皆异义），处置 = 五语包同批新增键 `a11y.md_styles`（zh-CN 打开样式菜单 / zh-TW 打開樣式選單 / en-US Open styles menu / ja-JP スタイルメニューを開く / ko-KR 스타일 메뉴 열기，五包 JSON 复验合法、a11y 键各 12）+ 钮上 `.accessibilityLabel(Lang.t("a11y.md_styles"))`。连带改判：AX218-1 键表 11→12 扩容（旁注血统，判据不变——新键缺任一包即红）。

### 3.2 MomentMdBlockViews.swift:306 ICON-ONLY——真缺陷，修代码

渲染态待办勾选钮（主线裁决③保持可点、双态线新增面）label 仅 Image 一枚，无标签无状态值；编辑面同类钮（MomentEditorBlockRow）与游程面（MomentEditorRunLayout）均有 `a11y.todo` 标签 + done/pending 状态值，本面为同族漏补。处置 = 按同口径补 `.accessibilityLabel(Lang.t("a11y.todo"))` + `.accessibilityValue(checked ? todo_done : todo_pending)`，键皆既有、无键表改动。

### 3.3 MomentMathViews.swift:40 tap——改判登记（等价路经既有机制供给、普查窗未覆盖）

公式点按面（点公式图回编辑态）的两宿主（MdBlockView 的 Math 支、MdSegsView 的 display 组）恒在 MdPreviewView 容器内；容器已按 P-06 既定口径提供无障碍等价路：`.accessibilityElement(children: .contain)` + 「编辑」自定义动作（`cardmenu.edit`）直达 `beginMdEdit` 同块——点按的回编辑迁移对 VoiceOver 完整可达，逐段 TeX 区间落点属指针精度增益、非独立功能。处置不在本体属组合点供给，与普查 TAP_EXEMPT 既有三件登记（多选/备份遮罩/手势提示）同型。处置 = TAP_EXEMPT 登记（`MomentMathViews.swift` + 锚 `editor.beginMdEdit(`）并注血统；产品代码未动。

**负对照（普查未被改松的证据）**：临时撤掉 3.1/3.2 两处新标签后普查即复红且恰为原两处点名（行号一致），恢复后回绿——两处绿来自代码修复而非判据放宽；3.3 为登记项、不参与此对照。

### 3.4 牵连红 IL197-1（本线修复引入、已同批修代码）

首轮复跑合流门时 AX218 三处全清，但新出 IL197-1：3.2 的标签使 `MdBlockView` 本体首次成为 Lang.t 消费面，而该 View 未持 LangStore 观察——按 IL197 机制（语言文案消费的 View 必持观察，否则语言切换时该子树被 SwiftUI 跳过、标签冻结旧语言）属真缺失、非普查伪影。处置 = 修代码：MdBlockView 补 `@EnvironmentObject private var langStore: LangStore`（与同文件 MdPreviewView 及 BlockRow/BlockViews 同式；LangStore 由 App 根 `.environmentObject` 注入、MdBlockView 全部实例皆在其下，普查复核无游离宿主）。断言未动。

## 四、验证账

- 改动 Swift 三件（MomentEditorModelMd / MomentMdBlockViews / MomentEditorMenus）以 build-app2 同款参数逐个 primary 真编译：**全 exit 0、零 error、.o 全产出**（editor_menus.o / editormodel_md.o / md_blockviews.o；仅既有 onChange 弃用警告、与本批无涉）；三件另经 swift-frontend -parse 全过。MdBlockViews 因 §3.4 补观察后再跑一次 primary，同 exit 0。本机内存低位（约 0.4G 可用）下真编译仍实跑成功，未用 parse 兜底口径。
- AX218 普查本体单独实跑：处置后 `AX218 OK`；负对照如 §三。
- FR191-1 / RA190-5 判据面手工复核：EMODELALL 清账点 = 2、撤销定义恰一、`via: "mdcommit"` 在位；UITESTALL 内 `no_delim_line` 与 `"md_dual_state"` 各恰一。
- 合流门全量复跑：**MERGE GATE PASS（head=8924383c）**——工作树干净 + 静态段 ALL PASS + 文档门三项全绿。过程账：首轮复跑出 §3.4 牵连红 IL197-1（本线引入、同批修代码）；次轮因 LangStore 观察声明折行与普查同行正则不合再红一次，改单行（与 MdPreviewView 逐字同式）后真编译复过、终轮全绿——两轮皆为判据面实证、非放宽。

## 五、四维交代

- 实时性：commitMdEdit 改走撤销单点后，提交同拍完成三元组清账（同步调用、无异步窗口新增）；余两件为静态标签/断言面，无运行时序面。
- 准确性：标签值全部经五语语言包单源（新键五包齐、AX218-1 扩容锁）；勾选状态值随 `checked` 派生，与编辑面同口径。
- 完整性：退役承接不断链（DA185-R 锁机制退役 + RA190-5 改锁行为负对照）；撤销不变量清账点回锁值 2、无第三清账点残留（EMODELALL 实测）。
- 可靠性：三红各有负对照或原判据复绿证据（AX218 撤标签复红、FR191-1 原锁未动复绿、RA190-5 承接双锚在位）；Diag 面新增 `EDIT focus revoke … via=mdcommit` 记行，提交收口的撤销决策自此可审计（红线第 9 条）。
