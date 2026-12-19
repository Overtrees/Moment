# 拾起菜单统一（形态 U）（fix/menu-unify-formU，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/menu-unify-formU-20261204`（自样式菜单退役线 `fix/style-menu-pickup-retire-20261204` @ abfa5f76 拉）。
裁定来源：用户 2026-12-04 21:00 按卡菜单拓展评估（eval_card_menu_expand_text_family_20261204.md，评估原稿在 Moment-115 工作区、待主线入仓）改判形态 U——文本族块菜单整段退役、卡菜单层泛化为全块型唯一拾起菜单，用户可见行为与先行裁定「甲」（非卡块拾起菜单只留删除块单项）逐项等价；硬约束：不得把文本型加进 cardMenuTypes（该集兼结构原子性分类），菜单路由与原子分类必须解耦。

## 一、通读账（原设计意图 / 状态流 / 全部消费方）

**原设计意图**：两套拾起菜单层是同链分叉的历史产物。卡菜单层（cardMenuLayer，F1/F2）锚 cardMenuBlockId、为 cardMenuTypes 11 型服务：面板项集由 editCardTypes 派生（5 型出编辑+删除、余 6 型本即仅删除）。文本族层（0.9.47 出身）锚 blockMenuBlockId、为其余 7 型（段落/标题/待办/引用/提示/两列表）服务：样式转换七项退役后（同日 20:13 裁定）只剩删除块一项。两层锚定/翻转/钳制/面板度量逐行同构（panelLeftX 共用、面板宽 216、menuItem 同规），平行存在的是呈现层本体与各自的清理制度，不是行为差异。

**状态流（改前）**：置位在 BlockRow.dragPickup 按行侧卡型判定分路（卡型 → cardMenuBlockId、余者 → blockMenuBlockId），同点记 `DRAG menu show`。清理面不对称三处（评估 §二.3）：① Esc 链（EditorHeader Esc 处理）只清 cardMenuBlockId，文本族菜单 Esc 关不掉；② deleteBlock 模型单点只清 cardMenuBlockId，文本族删除靠面板项内先手清字段补位；③ UITest 锚面只有卡层有（editor.cardMenu），文本族菜单无同体驱动面。删除动作 Diag 两行记同一事（卡层 `EDIT card menu delete`、文本族层 `DRAG menu delete`）。

**全部消费方**（落码前 grep 全量，含注释提及面）：模型两字段（MomentEditorModel.swift）、置位/跟手清（MomentEditorBlockRowDrag.swift dragPickup/dragMove）、复位清（MomentEditorModelDragExport.swift clearDragState）、两层本体（MomentEditorMenus.swift）、挂载门（MomentEditorView.swift）、Esc 链与完成胶囊抑制格（MomentEditorHeader.swift）、行面 menuShown 合读与卡型判定（MomentEditorBlockRow.swift）、桥景（MomentBridgeUITestHome.swift 的 cancel_menu_cleared 与 menuRoutingStep；MomentBridgeScenariosTools.swift 的 DRAG menu delete 分类）、历史叙述注释一处（MomentDrag.swift 文件头）、模型内删除函数注释一处（MomentEditorModelBlocks.swift，属同谱系在飞的 setBlockType 去除线文件面，本线零编辑，见第六节）。DiagCoverage 登记为前缀级锚（editor 模块 "DRAG press" 等），两条删除记行均未单独登记——已核、无需改登记。

**通读中发现的等价陷阱（评估未载）**：两层删除项的标题键不同——卡层用 `editor.delete_block`、文本族层用 `menu.delete_block`；五语中四语字面不同（zh-CN 删除此块/删除块、zh-TW 刪除此區塊/刪除區塊、ja このブロックを削除/ブロックを削除、ko 이 블록 삭제/블록 삭제），仅 en 同为 "Delete block"。若统一层无条件用卡层键，文本族删除项标题在四语下可见变更、破甲等价。故统一面板按族分派标题键保原值（落码账第 2 条）；由此 `menu.delete_block` 仍有消费方、不成孤儿键，五语包零改动。

## 二、落码账

1. **模型（MomentEditorModel.swift）**：删 blockMenuBlockId 字段及其头注；cardMenuTypes/editCardTypes 成员逐字不动；集头注改判——该集回归结构守卫分类单一职责（原注「拾起菜单路由与结构守卫同集消费」随路由消费退役作废），并明记解耦硬约束。集名保留不改（改名属命名尾巴、评估许单独列账，本线只登记不处置）。
2. **呈现层（MomentEditorMenus.swift）**：整段删文本族菜单层与面板本体（含其内滚容器遗存）；统一面板删除项标题经新增分派函数按族取键——判据 = 块内容可打字/成列（BlockState.isText/isList）且非代码块（代码块 2026-11-28 已归卡机制、标题随卡族），分派只决定标题字面、不决定呈现与项集、不读结构原子分类集（代码注释明示定界）。卡层 UITest 锚的 edit 动作补同界守卫：菜单泛化后锚面在文本族菜单在席时亦存在，edit 只对有编辑项的块型可达（与菜单项同集派生）、余者恒不触发，与手指可达性同界。
3. **置位（MomentEditorBlockRowDrag.swift）**：dragPickup 路由分路改无条件置 cardMenuBlockId，长注按形态 U 改写；dragMove 跟手清改单字段。行侧卡型判定（MomentEditorBlockRow.swift）随其唯一消费方（拾起路由）一并退役，行面 menuShown 自检状态改单字段读。
4. **清理面（单表归一）**：clearDragState 删旧字段清除支；完成胶囊抑制格删旧字段一格（Header）；Esc 链与 deleteBlock 模型收口本就只认统一字段——文本族菜单自此构造性继承两路（不对称①②消除，无需改其代码）；桥景锚面随统一层覆盖文本族（不对称③消除）。
5. **桥景（MomentBridgeUITestHome.swift）**：menuRoutingStep 三向（text/list/card）改判为全向只置 cardMenuBlockId，断言名保留（`*_pickup_menu_routing`、`*_menu_cleared`）；cancel_menu_cleared 改单字段读。拖拽轨迹分类（MomentBridgeScenariosTools.swift）删 `DRAG menu delete → menu_delete` 分类与解析名单条目（该 kind 仅入事件列表、不入完整性判据，全仓无其他消费方，grep 已证）。
6. **呈现门（MomentEditorView.swift）**：删旧层挂载，统一层挂载保留。
7. **注释面**：MomentDrag.swift 文件头历史叙述中指向旧层的引用改指统一层（活文档口径随现行形态）。

删除动作收口后：模型单点 deleteBlock + 唯一记行 `EDIT card menu delete`（`DRAG menu delete` 随旧面板退役清零）。

## 三、行为等价逐项对表（对「甲」基线）

| 项 | 甲（改前文本族） | 形态 U（改后） | 判 |
|---|---|---|---|
| 触发 | 拾起（480ms 按压引擎）置位旧字段 | 同一拾起置位统一字段 | 等价 |
| 呈现层/锚定 | 旧层：锚触发块帧、panelLeftX 同点钳制、放不下上翻 | 统一层：同一锚定/钳制/翻转式（两层原逐行同构） | 等价 |
| 面板度量 | 宽 216、高 64（单项 50 + 内距 14） | 宽 216、高按项数派生：仅删除恒 64（有编辑项 114） | 等价（逐值） |
| 唯一项 | 删除块（trash 图标、danger） | 删除块（同图标、同 danger） | 等价 |
| 项标题 | `menu.delete_block`（删除块，四语与卡层异值） | 分派保 `menu.delete_block` | 等价（逐语保原值） |
| 删除动作 | 面板内先清字段 → deleteBlock | deleteBlock 模型单点自清统一字段（卡层既有口径） | 等价（结果同、收口更单点） |
| 关闭路 | 遮罩点按 / 转拖动自动收 / 取消复位清 | 同三路（同点实现） | 等价 |
| 新增卫生行为 | Esc 不可关、模型删除不清本菜单 | Esc 可关（继承统一链）、deleteBlock 模型收口覆盖 | 改进（评估 §三.6 明列、非行为回退） |
| 卡族全项 | 编辑+删除 / 仅删除、标题 `editor.delete_block` | 逐项不动 | 等价 |

## 四、断言改判账（R51，注血统同行）

- **J14-6 改判**（verify_ios.d/01）：原锁守旧层四点 + 面板段正负查。改守统一形态六腿：统一字段/层/无条件置位三腿 + 面板段正查（删除动作单点与两族标题键同在、分派函数在位）+ 负查两腿（旧层标识全 app *.swift 零残留；解耦负对照——文本族七型不在 cardMenuTypes 内而菜单可达）。腿数 6 不变，PD73 PRES 中性。
- **CG66-4 改判**（05）：cardMenuTypes.contains 消费计数 2 改判 1（行侧路由消费退役后只剩结构守卫谓词单点），计数式形态不变、注记改判。
- **F29-5 改判**（03）：完成胶囊抑制矩阵六格改五格（旧字段格随退役删除），PRES 净减 1。
- **F29-7 改判**（03）：doneExpanded 合取基数随抑制格 5 改判 4（grep -cF 计数行为不变）。
- **DT36-7 改判**（03）：216 菜单面板帧计数 2 改判 1；依该锁自订纪律先行改白名单文档（impl_dt_layout_resilience §3 计数与理由、§1 块菜单行退役标注与卡菜单行改名）再改锁。
- **T17-12 改判**（02）：浮层 independent 偏移计数 3 改判 2（斜杠层 + 统一菜单层）。
- **IPAD39-4 改判**（04）：视口翻转式计数 2 改判 1（统一单层），ok 文案「双层守恒」改「单层守恒」。
- **桥景 menuRoutingStep 改判**：见落码账第 5 条（运行时面，断言名保留）。
- **DiagCoverage 核查**：两删除记行均非登记锚（前缀级覆盖），记行收敛不触登记面，无需改判——核查结论在案。
- PD73 总账：J14-6 中性、F29-5 −1、余皆计数式（CNT）基数改判不增减 PRES 点——静态总量净减 1、不动帽。

## 五、数据四维交代

本线只动呈现状态与菜单路由，不触笔记数据面：实时性——菜单状态收敛为单字段单层，置位/清除全部路径同点收敛、无第二字段残留可呈旧；准确性——行面 menuShown 与锚面状态改读唯一字段，呈现即当前真值；完整性——退役面 grep 零残留（J14-6 负查锁守）、五语键无孤儿（menu.delete_block 由分派续消费）；可靠性——清理面单表（遮罩/转拖动/取消复位/Esc/模型删除五路同字段），失败回落无新增面，Diag 删除记行收敛单行可审计。

## 六、与同谱系在飞线的面交界

setBlockType 去除线（基点同为 abfa5f76）占用文件含 MomentEditorModelBlocks.swift 与 verify_ios.d/01、03 两段。本线对 ModelBlocks 零编辑（其 deleteBlock 本已清统一字段、构造性满足收口；其内一处注释提及旧菜单为历史路径描述，留主线合流时裁处）；01 段本线只动 J14-6、03 段只动 F29-5/F29-7/DT36-7，与该线改段（B25-E3 族等）不重叠，冲突面留主线合流裁处。

## 七、验证账

- 改动 10 个 Swift 文件 swiftc -parse 全过（本机 Swift 6.4.2 工具链，语法级；类型级终判归 116 合流树 tree 组版冒烟，按现行分工）。
- 基线对照：基点 abfa5f76 静态全绿；本线初版四红（T17-12/F29-7/DT36-7/IPAD39-4）经定因均为计数锁前提随统一变更、按 R51 逐条改判注血统后全绿。
- `verify_ios_static.sh` STATIC ALL PASS；`verify_ios_merge_gate.sh` PASS（成笔后复跑）。
- 全量冒烟按验证合并跑口径归 116 合流树统一跑，本线不自跑。

## 八、116 装机判读点

1. 文本段长按拾起：出菜单（仅删除块一项）、面板与改前同位同尺寸（216×64、锚块下方、放不下上翻）；标题五语随系统语言核对——zh-CN 应为「删除块」（非「删除此块」）。
2. 列表块拾起：同上（仅删除块一项、「删除块」标题）。
3. 卡片块拾起：菜单与改前逐项一致（有编辑项者编辑+删除、余仅删除、标题「删除此块」）；代码块拾起仅删除、标题「删除此块」。
4. 点删除：块即删、可撤销（撤销窗），Diag 只见 `EDIT card menu delete` 一行、无 `DRAG menu delete`。
5. 关闭路五条逐条验：遮罩点按、转拖动自动收、Esc（文本族菜单新可达）、删除后自清、取消手势后无孤儿菜单。
6. 桥景 drag_pickup_statemachine 中 menuRoutingStep 三向断言（text/list/card_pickup_menu_routing + *_menu_cleared）全绿；行面 menuShown 在文本块菜单在席时为 true。
7. 文本合并模型未伤：段落/列表块段首退格合并行为与改前一致（解耦负对照的运行时面——cardMenuTypes 成员未扩）。
