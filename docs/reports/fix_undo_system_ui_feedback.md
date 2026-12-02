# 三指撤销/重做系统提示面缺失（fix_undo_system_ui_feedback）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户急报（2026-11-30，0.9.80 真机）：三指左/右滑撤销/重做功能已通，但滑动后**没有任何系统级交互提示出现**；三指点按同样调不起系统的编辑快捷条。基线 main b7a238a（0.9.80），分支 `fix/undo-system-ui-feedback`。本批落码 + 断言收口；提示面属呈现层，真机终判项见 §六（未冒充已验）。

## 一、系统提示面清单与触发条件（平台文档实证）

iOS 的三指编辑手势族（iOS 13+）与提示面，经 SDK 头文件、苹果用户指南与 WWDC19 session 224 逐项对齐：

| 面 | 形态 | 触发 | 耦合点 |
|---|---|---|---|
| 三指点按快捷条 | 屏顶悬浮条，五钮：撤销/剪切/复制/粘贴/重做（iPhone 图标、iPad 带字） | 三指点按 | 系统识别器在呈现前查**第一响应者**的 `editingInteractionConfiguration`（Qt iOS 引擎源码实证：getter 被三指点按识别器查询、与点按落点无关） |
| 三指滑动/双击/捏合 | 无独立提示 UI，动作即时生效（撤销/重做/复制/剪切/粘贴） | 三指左滑/右滑/双击/捏入/捏出 | 统一经响应链 `undoManager` 与标准编辑动作投递（WWDC19：已用 UndoManager 的应用手势自动可用） |
| 摇一摇撤销警报 | 系统警报（撤销/重做 + 取消） | 摇晃 | 响应链 `undoManager` 解析，**不经**编辑手势面 |
| 长按编辑菜单 | 菜单内撤销/重做项 | 长按选区 | 同上，经 `undoManager` 的 canUndo/canRedo 与 undo()/redo() |

`UIResponder.h`（iOS 13 SDK）原文：`editingInteractionConfiguration` 注为 “Productivity editing interaction support for undo/redo/cut/copy/paste gestures”，枚举仅 `.none` / `.default`——**整族三指面（含点按条与滑动识别器）由第一响应者的这一个属性统一门控**（proven）。

## 二、本 app 现状逐项对（断点定位）

- **三指点按条：断点 proven。** `EditorTextView.editingInteractionConfiguration = .none`（fix_undo_view_sync_step7 定案退场，UR125-5 锁）——第一响应者恒答 .none，系统识别器在呈现前查询即被拒，条永不出现。三指捏合复制/粘贴同门同关（step7 报告 §六.4 已登记此代价、明言「需另立批」——本批即该批）。
- **三指滑动：动作通、提示无（结构性）。** 投递已由自持 `UndoSwipeEngine`（滚动视图级）单主接通（0.9.80 用户真机确认）；但系统对滑动本身不提供任何提示 UI（§一表：滑动行无提示面），自持投递又无自家呈现——故「滑了、文本变了、零反馈」。用户感知的「没调起系统提示」在此行 = 既无系统面可调（系统本不为滑动出面）、又无等价自有面。
- **摇一摇 / 长按菜单：接线在位（inferred，未在本批复验）。** 两面走 `EngineUndoManager` 转发（undo/redo 直达漏斗、canUndo/canRedo 直读引擎旗、registerUndo 空转防双记账），不经编辑手势面、不受 .none 影响；全仓无 `applicationSupportsShakeToEdit` 覆写（默认开）。列入 §六装机复核项，不冒充已验。
- **标题字段：** `TitleTextField.undoManager` 钉 nil 为既定单轨（标题编辑不入正文历史），非本批面。

## 三、修复设计空间（逐案过等价门）

引擎单一事实源为不可破约束：任何让系统栈与 `UndoHistoryCore` 同时记账的设计直接否决。

1. **镜像案（undoManager 作呈现代理）：已在位、但覆盖不全。** `EngineUndoManager` 即此案的投递形态（只投递不记账），摇一摇与菜单面靠它成立；但三指点按条的门控点是 `editingInteractionConfiguration` 而非 undoManager——镜像再完整也调不出条。本案保留现状、不扩。
2. **系统面全开案（改回 .default）：否决。** ① 双投无确定性仲裁：.default 同时复活系统滑动识别器（绑文本交互面），与 `UndoSwipeEngine` 对同一次滑动存在双投可能；而本仓仲裁红线禁止失败依赖形态（verify 文件头哨：`MomentDrag.swift` 全文禁 `require(toFail`，0.9.47「拖不了」定因）——无法以合规手段让自有识别器等系统识别器失败。② 投递在本层级无实证：0.9.76 全天 Diag 路线行零命中（config 尚为默认时）证明系统编辑手势投递在本层级（SwiftUI 滚动视图内嵌小块文本视图）从未到达；点按条呈现是否同死无从外部再分（unknown）——为一个未证的面引入确定的双投风险，不成比例。
3. **自绘案（app 内等价提示面）：采用（三指面）。** 在投递单主同面自持呈现：形态贴系统条语言（屏顶居中悬浮胶囊、材质模糊、五钮同序同符号、可用态同源派生），触发点与投递同点。
4. **混合案（最终形态）：** 能由系统出的归系统——摇一摇警报、长按菜单撤销项维持 `EngineUndoManager` 系统路径零改动；系统出不了的（被门控且不可安全复开的三指提示面）自绘补齐。

## 四、落码

- **`UndoGestureBar`**（MomentDrag.swift 文件尾，UndoSwipeEngine/锚点同文件同挂载面）：每编辑器滚动视图恰一（关联对象，与两引擎同式）。
  - **呼出两路**：三指点按识别器（`UITapGestureRecognizer`，3 触点，装于滚动视图）→ 常驻条（条外点按/动作后/6s 兜底收起）；`UndoSwipeEngine.fired` 在漏斗步进**同点**调 `flash` → 同条闪现 1.6s（呈步进后可用态）。与滑动识别器的互斥不设失败依赖：点按识别对位移天然敏感——滑动必先位移、点按随之失败；静止点按滑动永不识别，两面以位移自行分流（系统自家识别器同理）。
  - **单实例不叠层**：条本体恒至多一枚（`barView` 单点持有）；在席再呼出只刷新可用态与计时（世代计数防旧计时误收），show 行不重记。
  - **动作单源**：撤销/重做只调 `EditorModel.undo()/redo()` 漏斗；剪切/复制/粘贴经 `UIApplication.sendAction` 投给第一响应者的标准编辑动作（与长按菜单同体，含 EditorTextView 的 xsel 覆写与粘贴分流）。可用态单点派生：撤销/重做读引擎旗，编辑三钮问第一响应者 `canPerformAction`（与系统条/菜单同一可用性来源）。条内无任何记账面。
  - **不吞手势**：全部识别器 `cancelsTouchesInView = false` + 并行放行；条外点按只收条、点按本身照常到达下层。
  - **Diag 三行**：`EDIT gesture bar show src=tap|flash-undo|flash-redo` / `EDIT gesture bar action <name>` / `EDIT gesture bar hide reason=action|outside|timeout|gone`——装机后桥拉 Diag 即可对账呈现链（呈现层不可桥验的部分由日志行补证）。
- **接线**：`DragPressAnchor` 锚点在与 UndoSwipeEngine 相同的祖先滚动视图发现点同点 `bind(editor:)` 提示条（绑定单源、不另起发现逻辑）。
- **图标单源**：`MomentIcons` 增 `scissors` / `docOnDoc` / `doc.on.clipboard` 三值，消费面只引常量（GS113 零残留锁内）。符号字重用 `.regular`——初版误用 `.medium` 被 FW94 字重两档锁当场拦下（符号配置同受两档口径约束），已改判。
- **五语新键**：`edit.cut/copy/paste` 五包各 +3（503 键齐平）；标签在 buildBar 内以 `Lang.t("…")` 字面量解析——初版经元组变量间接引用被 i18n 深检 7b 判僵尸键（引用面只认 Lang.t 实参字面量），已按其口径改直引，僵尸账实测「原生字面引用 318→321 键」对平。

## 五、断言（[151] UB151，组号沿革见组头注）

python 机制普查（与 UR125 同形态，集合/计数恒等而非文本在位）：

- UB151-1 提示条类单点 + 条内三指点按识别器恰一 + 引擎段三指计数恒 2（UR125-4 不受扰）；
- UB151-2 呈现同点：`fired` 两向步进后各恰一闪现调用、闪现漏斗与点按呼出在位；
- UB151-3 单实例：`barView` 单点持有 + 在席刷新分支 + 世代守卫 + 收起单点；
- UB151-4 动作单源：条内撤销/重做各恰一漏斗调用 + `sendAction`/`canPerformAction` 在位 + 第二记账面四词（performUndo/performRedo/registerUndo/noteTextWillChange）零容忍；
- UB151-5 Diag 三行各恰一 + 图标三值 + 接线计数（`bar(for:)` 恰二 = 闪现 + 锚点；`bind(editor:)` 恰二 = 引擎 + 提示条）；
- UB151-6 五语新键五包在位。

**负对照**（副本回植、禁 checkout，实跑）：摘条内点按识别器 → UB151-1 恰红；删 fired 撤销闪现调用 → UB151-2 恰红；复制 `barView` 第二持有 → UB151-3 恰红；条内植 `performUndo(` → UB151-4 恰红；pristine 副本全过。

**verify 位置修正（本批附带）**：新组初版误置于文件尾两条 ALL PASS 汇总行之后——首条（陈旧 [65..116]）汇总行在有红时 `exit 1`，其后组块在失败环境永不执行（本机首跑即中招：[151] 未运行）。已将陈旧汇总行移至 [151] 块之后（两条汇总行绿时仍双印、语义不变；失败时全部组块先行执行完再退出），新组自此与既有各组同位（汇总行之前）。

## 六、验证与装机终判

- swiftc -parse：MomentDrag.swift / MomentIcons.swift 过。
- verify_ios.sh 双跑（本分支）：基线（b7a238a 同机）885 ✓ / 6 ✗ → 本批 886 ✓ / 6 ✗，增量恰 UB151 一行；i18n 两行随新键改字（500→503 键、字面引用 318→321）属预期改判；✗ 集与基线逐字同集（ipa/Assets.car/开屏矢量 ×2/语言包产物/SG49-4——本机无构建产物的环境红）。PD73 棘轮 CNT=406 / FLOOR=35 / PRES=1408 与基线逐值相同（[151] 位于 [73] 截断点之后、零存量增量），未抬帽。
- 类型级编译与真机结论归组版 tree 冒烟 + 下列终判（本批不推送、不出包，随 0.9.81）。

**装机终判项（呈现层，桥/无头证不了，逐项待真机）**：

1. 编辑页三指点按 → 屏顶条出现：五钮同序、可用态对（无选区剪切/复制灰、可撤销时撤销亮）；Diag 见 `EDIT gesture bar show src=tap`。
2. 点条上「撤销」→ 文本回退、条收起；Diag 见 `bar action undo` + `hide reason=action` + 既有 `EDIT undo 余栈` 行。
3. 三指左滑 → 步进 + 条闪现约 1.6s（呈步进后态，刚撤完重做钮亮）；Diag 见 route 行 + `show src=flash-undo` + `hide reason=timeout`；右滑镜像（flash-redo）。
4. 连续多滑 → 条不叠层、计时刷新（show 行不逐次重记）。
5. 条在席时点条外 → 条收起（`hide reason=outside`）且该点按本身照常生效（焦点/滚动不被吞）。
6. 既有系统面复核（非本批改动、顺带对账）：摇一摇出系统撤销警报且可执行；长按选区菜单撤销/重做项在位可用。
7. iPad 双栏：条居窗口顶部中央、五钮可点、与右栏编辑面不错位。

**接缝登记**：在飞 `fix/undo-step7-adjudicate`（重做光标回位）只动 MomentBridgeUITest.swift + verify_ios.sh，与本批文件面不相撞（本批未碰选区恢复逻辑、未动 EditorModel）；verify 尾部汇总行组号清单两线各加一行，合流时按并集解。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 新组 [151] UB151 与步 7 线 [151] UR151 撞号，组版时改判 **[156] UB156**（组头沿革已同步，锁值/判据一字不动）；本报告内 [151]/UB151 字样为落线时原貌，以组版后编号为准。§六装机七项留 release_0.9.81.md §四装机执行。
