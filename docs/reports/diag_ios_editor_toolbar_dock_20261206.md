# 排查：iOS 原生编辑页工具栏 / 斜杠菜单位置异常（2026-12-06）

> 状态：证据层历史记录 · 最近核对 2026-12-06
> 结论状态：现行
>
> 适用端【iOS 原生】· 本机无真机，结论来自现行源码与设计口径对照，不假装装机目验。

## 1. 用户现象（原样归并）

1. 编辑页工具栏（含 `/` 菜单）其它入口样式 / 显示位置异常。
2. 一个入口是「文字」胶囊按钮。
3. 另一个入口是正文光标**选中后**才出现的、胶囊包裹的**横排**控件。
4. 其中一个悬浮在返回按钮上方。
5. 另一个也悬浮在返回按钮、更多按钮、标题胶囊、头像一带（页眉区）。
6. 原设计：这两个位置都应**贴在键盘上方**；现在明显异常。
7. `/` 呼出的菜单面板位置异常，**没有跟随光标**；用户记得以前正常。

本排查以现行计算逐步对上上述异常为主线；版本史只作辅证，不把某一版当作叙事中心。

## 2. 三块 UI 在现行源码中的身份

| 用户说法 | 现行组件 | 文件 | 显隐条件 | 形态 |
|---|---|---|---|---|
| 「文字」胶囊 | `mdBarLayer` **仅光标态** | `MomentEditorMenus.swift` `mdBarLayer` | `ui.kbVisible` ∧ 编辑/焦点在位 ∧ `slashBlockId == nil` ∧ `!liveSelHasRange` | `Icons.textformatSize` 玻璃胶囊；无「文字」字面。无障碍文案 `a11y.md_styles`＝「打开样式菜单」。用户所称「文字」对应该**样式钮**入口（点开 `openSlashBrowse`）。 |
| 选区横排胶囊条 | **同一** `mdBarLayer` **有选区态** | 同上 | 同上，但 `liveSelHasRange == true` | `ScrollView` 横滑，`SlashCmds` `group==0` 各项（含 zh-CN「文本」等）各自 `glassControl` 胶囊。 |
| `/` 菜单面板 | `slashLayer` | `MomentEditorMenus.swift` `slashLayer` | `editor.slashBlockId != nil`（打 `/` 或样式钮浏览） | `GeometryReader` + `.position(x:y:)` 浮层；与 MD 条互斥（面板在位时条让位）。 |

挂载点（`MomentEditorView.body` ZStack 兄弟层）：

- `contentArea`（**单独** `.ignoresSafeArea(.keyboard, edges: .bottom)`）
- `EditorHeaderView`（页眉：返回 / 更多 / 标题胶囊 / 头像）
- `slashLayer`（条件）
- `mdBarLayer`（`ui.kbVisible` 时）

两条胶囊**不是**两个独立停靠层，而是同一 `mdBarLayer` 按选区态分流的两态；用户看到「一个偏返回钮上、一个盖住整段页眉」更像是**同一错误底距下、矮控件与宽横条视觉足迹不同**，而非两套锚点公式。

## 3. 设计口径（对照）

`DESIGN.md` §工具栏悬浮胶囊：

- 胶囊控件本身悬浮于**系统键盘上方**、无条形底衬；
- 有选区 = 套用项胶囊横滑条；仅光标 = 样式钮打开菜单；
- 停靠认**键盘真实帧高**，不从安全区等几何量派生；
- 完成钮在页眉，不进工具栏。

斜杠：面板应对光标行锚（注释 B-03：`slashAnchor*Y` 为窗口系，与横向锚同源）；缺失时回退块顶。

## 4. 现行停靠 / 坐标逐步对照

### 4.1 MD 条（两态共用）

意图（源码注释）：

- 底距 = `EditorUI.kbHeight + 6`（`kbHeight` ← `keyboardFrameEndUserInfoKey.height`，与 `kbVisible` 同点喂入）；
- `VStack { Spacer(); 胶囊 }` + 满幅 frame → 条底落在「层底 − kbHeight − 6」，即键盘顶上方 6pt。

现行缺口（与现象对齐的关键不一致）：

1. **只有** `contentArea` 对键盘安全区免疫；`mdBarLayer` 所在 ZStack **没有** `.ignoresSafeArea(.keyboard)`。
2. 键盘弹起时，SwiftUI 默认把键盘计入 bottom safe area → ZStack 可用高度先被减去约一倍键盘高。
3. `mdBarLayer` 再在此**已收缩**的高度上施加 `padding(.bottom, kbHeight + 6)` → **同一键盘高被减两次**。
4. 数值示意（逻辑，非真机读数）：视口高 ≈ 850、键盘高 ≈ 330 时，层高 ≈ 520，再垫 336 → 胶囊底约在距层顶 ≈ 184 一带 → **正好落在页眉（返回 / 标题坞 / 头像，正文上距口径 155）**。与用户「浮在返回钮 / 页眉上方」一致。
5. `kbHeight == 0` 假设**不能**解释本现象：若为 0，条会贴在**收缩后层的底**（键盘顶附近），不会冲到页眉。现行更符合「kbHeight 有值 + 层未忽略键盘安全区」的双计。

观测性：`EDIT kb visible … h=` 已记键盘真高；**没有**「条底最终 Y / 是否 ignoresSafeArea」的停靠决策记行 → 记为观测性缺口（诊断≠冒烟）。

### 4.2 斜杠面板

锚点生产：

- 打字 `/`：`RunCoordinator.refreshSlash` → `tv.convert(caretRect, to: nil)`（**窗口系**）→ `slashAnchorX/TopY/BottomY` + `slashAnchorBlockId`。
- 样式钮浏览：`openSlashBrowse()` 只置 `slashBrowse` / token 快照 / `slashBlockId`，**不写**任何 `slashAnchor*`。

面板消费（`slashLayer`）：

- 若 `slashAnchorBlockId == 触发块`：用窗口系行锚算 `belowTop` / 上翻；
- 否则回退：`top = frameMinY + (independent ? 155 : 0)`。
- `frameMinY` 定义在 **`editorScroll` 命名空间**（`MomentLibraryTypes` / `feedHostMetrics`），不是窗口系；`winMinY`（`.global`）才与浮层 `.position` 同系，但回退式**未读** `winMinY`。
- 放置：`GeometryReader`（ZStack 浮层）内 `.position(y: panelTop + h/2)`，把上述 Y 当作浮层局部坐标。

对上「不跟随光标」的代码路径：

1. **样式钮打开**：无光标锚 → 走 `frameMinY`（滚动内容系）+ 经验 +155 → 与光标窗口 Y 无关，易钉在偏上/页眉一带。
2. **打字 `/` 若锚写入成功**：窗口系行锚与浮层同系，理应跟行；若真机仍偏，候选为（未在本机证实）：游程 `caretRect` 异常、或浮层 `geo.size.height` 仍被键盘安全区收缩导致上翻阈值用错。属待真机看数，不升格为已证根因。
3. 坐标系混用（窗口锚 vs `editorScroll` 回退）本身是确定缺陷；库注释仍写「frameMinY 供斜杠锚定」与浮层实际坐标系不一致。

## 5. 根因结论

| 现象 | 根因（源码级） | 证据强度 |
|---|---|---|
| 两态胶囊跑到页眉 | `mdBarLayer` 用 `kbHeight` 底距，但宿主未忽略键盘安全区 → **键盘高双计**，条被顶到页眉带 | **已证**（结构 + 算术与现象吻合） |
| `/` 面板不跟光标 | （主）浏览入口不写光标锚 + 回退误用 `editorScroll.frameMinY`；（次，未证）打字锚路径的 caret/层高 | 浏览/回退路径 **已证**；打字锚路径需真机读 `slashAnchor*Y` |

非约束、已对照源码后**降权**的假设：`kbHeight` 恒为 0；完成钮页眉竖向胶囊「抢位」（完成钮是页眉另一套，不是 MD 条）。

## 6. 修复边界（若落码）

只恢复既有设计，不改交互规格、不动排印基线：

1. `mdBarLayer`（及同浮层的 `slashLayer` 高度参照）对键盘安全区免疫，使 `kbHeight` 底距按「满屏层」语义生效 → 两态重新贴键盘上。
2. `openSlashBrowse` 写入与 `refreshSlash` 同口径的窗口系光标锚。
3. `slashLayer` 无行锚回退改优先 `winMinY`（窗口系）；仅当窗口量未到再退 `frameMinY+155`。
4. 不改项集、不改完成钮页眉逻辑、不弱化门禁；本机不发 MCP 真机调用。

真机仍建议抽验：键盘弹起时条底相对键盘顶的间距；打 `/` 与点样式钮两种开面板时面板顶/底相对光标行。

## 7. 版本史（仅辅证，非主线）

现行停靠公式与「认 kbHeight / 样式钮+选区条两态」写在 `mdBarLayer` 注释与 `DESIGN.md`；本报告不把某一发行版当作回归唯一叙事。若需事后对照提交，可查 `MomentEditorMenus.swift` / `MomentEditorView.swift` 中 `kbHeight`、`ignoresSafeArea(.keyboard)`、`slashAnchor`、`openSlashBrowse` 的演进，但**不以版本号替代上述源码证明**。

## 8. 本轮落码（恢复既有设计）

独立 worktree `work/ios-editor-toolbar-dock`（基于 `12776d8f`）：

1. `mdBarLayer` / `slashLayer` 增加 `.ignoresSafeArea(.keyboard, edges: .bottom)`，消除 `kbHeight` 与键盘 safe area 双计。
2. `openSlashBrowse` 按 `refreshSlash` 同口径写入窗口系 `slashAnchor*`。
3. `slashLayer` 无行锚回退优先 `winMinY`（`rowW > 0` 表示窗口量已到），否则仍走 `frameMinY+155`。

交互规格与排印基线未改。本机无真机：未跑 MCP；待装机抽验条底相对键盘顶、打 `/` / 点样式钮两种开面板相对光标行。

相关静态核对：源码须同时具备 `mdBarLayer` 的 `padding(.bottom, ui.kbHeight + 6)` 与 `.ignoresSafeArea(.keyboard, edges: .bottom)`（见下节选择断言思路）。
