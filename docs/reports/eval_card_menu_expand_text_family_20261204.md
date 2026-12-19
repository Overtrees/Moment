# 评估：卡菜单机制能否拓展到非卡块（机制统一性复核）

> 状态：证据层记录——本文形成于其正文所述时点，只作评估回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据
> 性质：只读评估，未落码。基点 release/0.9.115 尖（3124df38）+ 菜单退役线成果（fix/style-menu-pickup-retire-20261204 @ abfa5f76）只读参照。
> 提问：用户 2026-12-04 20:55——卡片块的长按菜单机制（拾起后卡菜单）能否拓展到非卡块（文本族）身上，避免机制泛滥。本评估是「删除块裁甲」（同日 20:53）的上位统一性复核，结论供用户决定是否改判。

## 结论先行

**可拓展，且拓展的用户可见行为与刚裁的甲逐项 identical**：卡菜单机制内部本就有「仅删除」形态（其 11 个成员型中 6 型只出删除项），文本族并入后落入同一形态——同一层、同一锚定、同一面板度量（宽 216、高 64，与现行 blockMenu 面板逐值相同）。拓展消除的是内部第二套菜单层与其清理不对称，不新增任何用户可见能力、也不扩大与 Web 的可见分叉。**建议：拓展统一**（详 §五）。唯一实现陷阱：不得把文本型加进 `cardMenuTypes` 集合本身——该集同时喂结构原子性（键盘合并守卫），误扩会毁文本合并模型；须以「菜单路由与原子分类解耦」形态落地（§三）。

## 一、卡菜单机制全貌（proven，逐项代码出处）

### 1.1 完整链

| 环节 | 落点 | 形态 |
|---|---|---|
| 触发 | `MomentEditorBlockRowDrag.swift` `dragPickup`（拾起单点） | 拾起成立后按 `isCardType` 路由置位：卡族 → `editor.cardMenuBlockId`，余者 → `editor.blockMenuBlockId`（同文件，菜单退役线更正注释在位） |
| 状态 | `MomentEditorModel.swift` | `@Published var cardMenuBlockId` / `@Published var blockMenuBlockId` 两字段并存 |
| 呈现 | `MomentEditorMenus.swift:11` `cardMenuLayer` / `:188` `blockMenuLayer` | 两层同挂 `MomentEditorView.swift:305/309` 浮层栈，各自 `GeometryReader` + 遮罩 + `panelLeftX` 锚定（锚触发块栏左缘、视口 12 钳制）+ 上下翻转（`below + panelH > viewH - 12` 则上翻） |
| 面板 | `cardMenuPanel`（Menus.swift:137）/ `blockMenuPanel`（:232） | 同 `menuItem` 构件、同 `.overlayCard()`（radius 22）、同宽 216；卡面板高按项数派生（有编辑项 114 / 仅删除 64 = 项 50 + 内距 14），块面板高恒 64（50 + 14） |
| 关闭 | 拖动 >10px 双清（BlockRowDrag.swift `dragMove`，注「两套菜单同」）、遮罩点按、选中项自清、`clearDragState` 单点（`MomentEditorModelDragExport.swift:14`，手势取消与行卸载共用） | 两套同规 |

### 1.2 卡菜单项全集与动作落点

项集按 `EditorModel.editCardTypes`（`MomentEditorModel.swift:177`，5 型：imgTextCard / imageTextRow / image / gallery / musicCard）派生：

- **编辑**（仅 editCardTypes 成员）：`cardMenuEditAction`（Menus.swift:150）——关菜单后，musicCard 走即时输 URL（`ui.musicEditBlockId`，无持续编辑态），余者 `editor.enterCardEdit(block)` 进卡编辑态状态机（`MomentEditorModel.swift:204/212/262` isCardEditing / enterCardEdit / exitCardEdit，蓝框 EditStroke + 块内操作面）。
- **删除此块**（全部 11 型恒有）：`editor.deleteBlock(block)`（模型单点，`MomentEditorModelBlocks.swift` deleteBlock：pushHistory + 卡状态收口 + 删空补段 + scheduleSave），记行 `EDIT card menu delete`。

`cardMenuTypes`（Model.swift:173）= Web CARD_MENU_TYPES 九型 + codeBlock / embedCard 两型原生扩展（用户 2026-11-28 指令在案、与 Web 有意偏离）：此 6 型（divider / attachment / video / link-card / codeBlock / embedCard）**只出删除项**——即「仅删除」是卡机制内的一等形态，非为文本族新造。附带回答用户 20:51 之问的精确化：**代码块已经在卡菜单机制内**（菜单只出删除、打字编辑仍点按直入，Model.swift:166–172 注在案）。

### 1.3 与文本族现行单项菜单的结构异同（逐项对表）

| 维度 | cardMenuLayer | blockMenuLayer | 判定 |
|---|---|---|---|
| 触发置位 | dragPickup 路由一支 | 同点另一支 | 同链分叉 |
| 锚定/翻转/钳制几何 | GeometryReader 内一段 | **近逐字复制的第二段**（Menus.swift:190–217 vs :13–40，常量仅 panelH 不同） | 平行实现 |
| 面板容器 | VStack 直挂 | ScrollView 包 VStack（旧多项形态遗存，退役线已登记） | 异 |
| 遮罩点按 | 清菜单 + `exitCardEdit(via:"scrim")` | 只清菜单 | 异（卡侧多一收口） |
| Esc 链 | 在链（`MomentEditorHeader.swift:432`） | **不在链**（Header 全文无 blockMenuBlockId 清理点） | 不对称 |
| deleteBlock 模型单点收口 | 删在席块时模型内清 cardMenuBlockId（ModelBlocks deleteBlock） | **模型内不清**，靠菜单项自清（Menus.swift:208）兜底 | 不对称 |
| 自检面 | 有 UITestAnchor 面 `editor.cardMenu`（Menus.swift:47–93，edit 动作与菜单项同体） | **无锚面**，桥景只能读裸状态字段（`MomentBridgeUITestHome.swift:362–461` menuRoutingStep 及状态读） | 不对称 |
| 清理点总数 | 7 处（置位覆写 / dragMove / clearDragState / 遮罩 / 编辑项 / deleteBlock / Esc） | 4 处（置位覆写 / dragMove / clearDragState / 遮罩+项自清） | — |
| Diag 记行 | `EDIT card menu delete` | `DRAG menu delete` | 两行记同一动作 |

结论：两套平行实现，同链分叉、同构件（menuItem / overlayCard / panelLeftX / deleteBlock / clearDragState 已共享），平行的是**呈现层本体与其状态/清理制度**。

## 二、现行机制清单（块级，编辑器内）

| # | 机制 | 入口 | 服务对象 | 状态字段 |
|---|---|---|---|---|
| 1 | DragPressEngine 拾起/拖拽 | 长按 480ms（武装读 `dragAllowed`） | 全部 18 型 | draggingId 等 |
| 2 | 卡菜单 cardMenuLayer | 拾起骑乘 | 卡族 11 型 | cardMenuBlockId |
| 3 | 块菜单 blockMenuLayer | 拾起骑乘 | 文本族 7 型（paragraph/heading/todo/quote/callout/bulleted-list/numbered-list，`MomentBlockKind.swift` 全集 18 型减卡族） | blockMenuBlockId |
| 4 | 卡编辑态 | 卡菜单「编辑」 | editCardTypes 5 型 | cardEditBlockId（+头像哨兵共用） |
| 5 | 斜杠面板 slashLayer | 编辑中 `/`（SlashCmds 全表 26 项，`MomentEditorModelSlashCmds.swift:55` 起，无 delete act——退役线已证） | 文本编辑会话 | slashBlockId / linkFormBlockId |
| 6 | 文本编辑会话 | 点按落焦（UIKit 原生） | 文本族 | editingBlockId |
| 7 | 原子块选中态 F-08 | 段首退格撞原子前驱 | 原子块 | selectedBlockId（仅描边，删除明路只经卡菜单——Model.swift:121 注） |

边界外（非块级，不在盘点）：页眉 ••• 文档菜单、导出/背景底表、首页多选。系统编辑菜单（拷贝/粘贴）为 UITextView 原生、非应用机制。

**「机制泛滥」实证盘点（proven）**：拾起后的块级动作浮层有 **2 套**（#2/#3），几何与生命周期代码近逐字重复约 50 行；菜单状态字段 **2 个**；同一动作（删除块）有 **2 个呈现入口、2 条 Diag 记行**，而模型落点已是单点（deleteBlock）——泛滥只在呈现/状态层。清理制度不对称 3 处（Esc 缺席、模型收口缺席、锚面缺席，见 §1.3）。另有一处分类耦合：`cardMenuTypes` 一集三问——菜单路由（BlockRow.swift:136 isCardType）、结构原子性（`MomentLibraryTypes.swift:122` isStructuralAtomic → 合并守卫 ModelBlocks:516–652 / ModelCards:388–600 / BlockRow:657）、F-08 选中描边，三个不同问题共用一张成员表。

## 三、拓展形态设计（统一后）

**形态 U（建议形）**：

1. **一层一字段**：`blockMenuLayer` + `blockMenuBlockId` 整段退役；`cardMenuLayer` 泛化为全块型拾起菜单（层名/字段名是否改名由落码线按体量裁，行为口径不变）。`dragPickup` 路由支删除——拾起无条件置位同一字段（BlockRowDrag.swift 现路由 6 行 → 1 行）。
2. **项集派生不变**：`hasEdit = editCardTypes.contains(type)`——文本族 7 型全部落「仅删除」支，与卡族 6 型同形态；面板高 64、宽 216、锚定数学与现行块菜单**逐值相同**（锚定本就跑在文本行盒的 frameMinY/height 上，blockMenuLayer 即其现行实证，无新几何）。
3. **不给文本族造「编辑」项**：其语义只能是落焦进文本编辑，与点按直入逐字重复；且卡机制内「仅删除」已是 6/11 成员的常态，不造新项形。文本族的「编辑」继续由点按（机制 #6）承担，与 codeBlock 在卡机制内的处置（打字点按直入、菜单只删除）完全同构——先例在集内。
4. **分类解耦（硬约束）**：`cardMenuTypes` **一个成员都不加**。统一后 isCardType 失去菜单消费方，该集回归单一职责 = 结构原子分类（isStructuralAtomic 及其合并守卫消费逐字不动，文本合并/溶解行为零变化）。若落码线顺手给该集改名（如 structuralAtomicTypes）属命名尾巴、须单独列账，不与本形态绑死。
5. **清理收敛**：统一字段继承卡侧全部 7 个清理点，并补齐块侧缺的 2 点（Esc 链、deleteBlock 模型收口）——不对称随统一自动关闭；遮罩的 exitCardEdit 调用为 nil 守卫安全式（Model.swift:263），对文本块恒无副作用。Diag 删除记行两并一（名由落码线定，DiagCoverage 双登记随改）。
6. **自检面收益**：统一层保留卡侧 UITestAnchor 面——文本族删除路径**首次**获得与手指同体的驱动面（现行只能读裸状态），与 WORKFLOW 8.6「覆盖须被消费」的口径同向。

**机制计数对账**：

| 量 | 现行 | 统一后 |
|---|---|---|
| 拾起菜单呈现层 | 2 | 1 |
| 菜单状态字段 | 2 | 1 |
| 删除块呈现入口 / Diag 记行 | 2 / 2 | 1 / 1 |
| 菜单清理点 | 7 + 4（不对称） | 8（单表） |
| 块级机制总数（§二表） | 7 | 6 |

## 四、代价与分叉账

- **与 Web 的分叉**：用户可见面**零变化**——甲裁定已接受的可见分叉就是「文本段长按拾起后有一张含删除的菜单」（Web 文本拾起无菜单，editor.js:2630/2632，eval_text_longpress_pickup_style_menu_20261204.md:31 已证）；统一后该分叉的**承载体**由「原生第二套层」换成「已含 codeBlock/embedCard 两处有意偏离的卡机制」，分叉项数不增、可见形态逐值不变。代码面的分叉反而收敛为一处。
- **对正文点击根治线新仲裁的影响：无（proven）**。规则单点 `isEditingTextBlock`（Model.swift:115）与两执行点（`dragAllowed` BlockRowDrag.swift:395；`EditorTextView.gestureRecognizerShouldBegin` MomentEditorTextView.swift:50）均在菜单上游，菜单是拾起的下游呈现、非认领方——前评估同结论（eval 报告:96）。统一只动 dragPickup 置位支与呈现层，不动武装与否决。
- **断言/场景改判面（R51，落码线同批）**：J14-6（verify_ios.d/01-g001-g015.sh:2491，刚经退役线改判的「单项菜单由拾起呈现」锁）须按统一形态改判或退役；桥景 menuRoutingStep（MomentBridgeUITestHome.swift:383，三向路由断言）与同文件状态读（:362–461）改指统一字段；PD73 棘轮 PRES 计数随一层退役下调改判；DiagCoverage 记行改判；EDT-30 语义注记同步。面可控、无一处涉及产品行为锁。
- **风险**：inferred 一项——现行 blockMenuBlockId 在「经撤销链等他路删掉正挂菜单的块」时无模型收口、靠层内查块落空兜底（面板查无此块即空挂），未见装机实报，属卫生推断；统一后由 deleteBlock 收口点关闭，不再单列。
- **unknown**：无实质项。统一面板在文本行盒上的像素级呈现由构造同值（同一段锚定代码、同一批几何输入），装机终判归落码线 E2E 增量包，不在本评估冒充。

## 五、建议

**拓展统一（形态 U）**，理由：

1. 与甲裁定的**可见行为逐项等价**（触发、面板位置/尺寸、唯一项、动作、四种关闭路全同），不构成对用户裁定的实质改判——改判的只是该项删除的**实现归属**，而这正是本评估受命复核的面；
2. 它是当前编辑器内唯一一处「同动作双层双制度」的平行实现，删除的是一整套机制（层 + 字段 + 清理制度），与用户「避免机制泛滥」的提问正对；
3. 附带关闭三处已证清理不对称，并给文本删除路径补上同体自检面；
4. 维持甲（双层留置）的代价是上述重复与不对称长期化，且无任何补偿收益——第二层的代码是第一层的近逐字复制，不存在独立演化价值。

若用户要的是可见面也与 Web 归零，那是乙（编辑内补删除入口 + 文本拾起无菜单），已于 20:53 裁定不取，本评估不重复推荐。

**行为等价账（U vs 现行甲）**：长按拾起 → 文本段出菜单（删除块单项，216×64，同锚位）→ 点选删块（同一 deleteBlock 单点、同撤销语义）/ 遮罩关 / 拖动 >10px 自收 / 原地松手留存——全链逐项同值；新增仅两处卫生行为：Esc 可关该菜单、他路删块时菜单状态模型收口（皆 bug 类修复、现行分别为「关不掉」「靠兜底空挂」）。卡族行为零变化。文本合并、选区、拾起排序、斜杠、卡编辑态——全数零变化（分类解耦硬约束保之）。

—— 评估线（只读）2026-12-04 20:55 派单，同日成文。
