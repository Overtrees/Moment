# 样式菜单骑拾起退役（fix/style-menu-pickup-retire，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/style-menu-pickup-retire-20261204`（自正文点击根治线 `fix/editor-tap-session-20261204` @ 84f3ee98 拉）。
裁定来源：用户 2026-12-04 20:13 按评估报告 [eval_text_longpress_pickup_style_menu_20261204.md](eval_text_longpress_pickup_style_menu_20261204.md) 建议改形态——文本/列表块拾起不再呈现样式菜单、拾起回归纯排序与 Web 对齐；七项类型转换收敛编辑内斜杠单路径；「删除块」先核编辑内等价入口、无则单独请裁。

## 一、通读账（原设计意图 / 状态流 / 全部消费方）

**原设计意图**：blockMenuLayer 出身 0.9.47——行级 `.contextMenu`（0.6.1 起承载块操作：七项类型转换 + 删除块，动机是撤行面常驻铬件）因其自带长按识别与拾起引擎结构性竞争被删，项集由「拾起呈现的浮层菜单等价承接」。即该层是继承迁位、非功能立项（评估报告第三节已证）。0.9.49「与 Web 逐项等值」裁定的覆盖面只含拾起机制（时长/容忍/武装/呈现数值），文本块拾起菜单从不在等值面内；Web 拾起文本块全程无菜单（editor.js `pickup()` 仅对 CARD_MENU_TYPES 发 cardMenu）。

**状态流**：`EditorModel.blockMenuBlockId`（@Published）——置位单点在 `BlockRow.dragPickup(at:)` 的非卡分支（卡片块走 cardMenuBlockId）；清除四路：转入拖动 >10px（dragMove）、手势取消/行卸载（clearDragState，M-10 单点）、点遮罩、点任一菜单项（先清后行动作）。呈现：`EditorView` 在 blockMenuBlockId 非空时挂 blockMenuLayer（锚触发块帧、放不下上翻、面板高按项数 50/项+14、上限 340 内滚）。

**全部消费方**（落码前 grep 全量）：模型声明（MomentEditorModel.swift）、置位（MomentEditorBlockRowDrag.swift dragPickup）、拖动清除（同文件 dragMove）、复位清除（MomentEditorModelDragExport.swift clearDragState）、呈现层与面板（MomentEditorMenus.swift blockMenuLayer/blockMenuPanel）、呈现门（MomentEditorView.swift）、完成胶囊抑制格（MomentEditorHeader.swift doneExpanded 读 blockMenuBlockId == nil）、行面自检状态 menuShown（MomentEditorBlockRow.swift，cardMenu||blockMenu 合读）、桥景断言（MomentBridgeUITestHome.swift cancel 步 cancel_menu_cleared 双菜单清零）、Diag 两行（`DRAG menu show` 置位同点、`DRAG menu delete` 删除项）、verify 锁 J14-6（承接面四腿）与 EXP29（页眉抑制行字面）。卡菜单（cardMenuLayer/cardMenuPanel/cardMenuBlockId）为独立同族、**不在本线范围**。

**项集构成**：文本块（isText = paragraph/heading/todo/quote/callout；codeBlock 虽 isText 但属 cardMenuTypes、走卡菜单不到本层）= 七项转换（正文/标题1/标题2/标题3/待办/引用/提示，经 setBlockType 落码）+ 删除块；列表块（bulleted/numbered-list）与余非卡块 = 只有删除块一项。

## 二、删除块硬门核实（先行项，结论：无同位等价入口）

逐面查实（均为代码 proven）：

1. **斜杠命令表无删除项**：MomentEditorModelSlashCmds.swift 全表逐项读毕（转换/插入/行内样式/卡片共 26 项），无 delete/remove act；applySlash 的 convert 闭包只做类型转换。
2. **编辑内键盘路径只是并块语义、不等价**：`mergeBlockBackward`/`mergeBlockForward`（MomentEditorModelBlocks.swift）——空文本块退格可删块壳，但无更早文本块时恒「kept」删不掉（首块反例成立）；非空块段首退格只把内容并入前块（删边界不删内容）；前驱为原子块时只带入选中态、什么都不删。与删除块（连内容一键删、pushHistory 可撤销、deleteBlock 单点）在动作与结果上均不等价。
3. **列表块编辑内无整块删除路**：只有逐项合并/退格，无整块删除入口（其在菜单里也只有删除块一项）。
4. **deleteBlock 的用户面调用点全集**：卡菜单删除项（仅卡类）、块菜单删除项（本线对象）两处；余为桥工具/桥景的程序面调用，非用户入口。

**硬门结论**：删除块在编辑内**无**同位等价入口 → 按派单硬门，删除块一项不在本线处置（其呈现载体与置位/清理链原样留置），菜单其余七项照常退役；删除块最终处置连同两条候选写入第七节待用户裁定。

## 三、落码账

| 文件 | 改动 |
|---|---|
| MomentEditorMenus.swift | blockMenuPanel 删七项转换段（setBlockType 七调用 + 七文案键整段退役）；blockMenuLayer 项数公式（isText ? 7 : 0）+ 1 与 340 内滚上限退役、面板高改恒单项 64；两处头注改写为「删除块单项菜单（留置理由 + 待裁处置）」。文件 744 → 704 行 |
| MomentEditorBlockRowDrag.swift | dragPickup 代码零改动；误标注释更正——旧注称文本块菜单骑拾起「Web 同构」，评估证伪（同构只对卡菜单成立），新注记明退役与留置理由 |
| MomentEditorModel.swift | blockMenuBlockId 头注改判（类型转换菜单 → 删除块单项菜单 + 留置指向） |
| MomentEditorBlockRow.swift | isCardType 与 body 两处注释随改判更新（菜单命名口径） |
| MomentDrag.swift | 文件头仲裁沿革一处指针注释补退役注记（沿革本体不改） |
| rust/apps/web/lang/*.json（五语） | 孤儿键 `menu.paragraph` 五语整删（全仓唯一消费方即被删的首项；删后五语键数齐平 568、JSON 合法）。`menu.delete_block` 仍由删除项消费、不动；slash.* 与 callout.tip 键另有斜杠面板/变体标签消费、不动 |
| scripts/i18n_7c_exemptions.txt | 连带清零：删失效豁免登记 `zh-TW:menu.paragraph` 一行（键退役后该登记成「登记失效」红项，静态首跑实证） |
| MomentBridgeUITestHome.swift | drag_pickup_statemachine 新增 menuRoutingStep（见第五节）；quote/dragFlow 两步头注补 EDT-30 语义改判注记 |
| verify_ios.d/01-g001-g015.sh | J14-6 改判（见第五节） |
| verify_ios.d/03-g025-g038.sh | B25-E3-1 消费方标签改判（计数/段锚不变） |

**零残留实证**：`menu.paragraph` 全仓（Swift + Web src + 豁免登记）grep 0 命中；MomentEditorMenus.swift 内 setBlockType 与七项文案键字面 grep 0 命中；blockMenuPanel 段现仅含删除项一段。

**结构遗存明示**：blockMenuPanel 外包的 ScrollView 系旧多项形态遗存、单项下恒不滚动——随删除块最终处置（整层退役时连带清零 / 单项保留时再裁）一并裁量，本轮不动结构、不留无主尾巴（归属已登记于代码头注与本节）。

## 四、行为等价账

- **七项转换**：结果逐项不变、入口收敛为编辑内斜杠单路径——SlashCmds 七项（paragraph/heading1/heading2/heading3/todo/quote/callout）与原菜单项逐项同集，applySlash 的 convert 闭包与菜单原路径同走 E3 转换漏斗 convertNodeType（清旧字段/变体保留口径同源，B25-E3-1 三路径计数不变）。入口步骤 +2（点入编辑 → 斜杠），与评估建议的行为等价账一致。
- **文本/列表块排序**：零变化——拾起置位、跟手、落位、让位全链未动一行代码；变的只有拾起瞬间不再弹转换菜单。
- **删除块**：入口与行为原样（拾起 → 菜单 → 删除块，Diag `DRAG menu delete` 同点同文）。
- **卡片块**：零改动（卡菜单呈现/编辑/删除全链未触）。
- **新判读面**：非编辑长按文本段 = 纯拾起（仅删除块单项菜单随行）；编辑内长按 = 选区（本线未触、归正文点击根治线成果）。

## 五、断言与场景账（R51 同行）

- **J14-6 改判**（注血统如上）：原四腿（状态/呈现层/置位/面板在位）不变；新增面板段（$EMENUS 取段 blockMenuPanel→slashLayer）正查两点（`menu.delete_block` 键 + `editor.deleteBlock(block)` 调用在位）与负查一式（setBlockType 与六个转换文案键字面段内零命中，正负两腿各并一行落码）。**负对照实证**：向面板段注入一行含 setBlockType 字面的注释后静态转红（J14-6 单红）、撤除恢复全绿——锁真咬合（注入行含注释形态，段 grep 不分注释行，与本仓多数段锁同口径）。**PD73 棘轮账**：基线 PRES 1406 / 帽 1408（基线静态实测），本锁改判净增恰 2 点 → 1408 恰达帽、未越线、未动帽（棘轮纪律：上调帽须偿还报告改判 + 用户裁，本线以并行收纳代替）。
- **B25-E3-1 标签改判**：setBlockType 的消费方标签由「块菜单路径」改判「模型直入路径」（计数 3 与三段锚不变）——菜单退役后该函数产品 UI 消费方归零，现为转换漏斗直入点、桥景转换景（conversion clears fields）经此行使。
- **桥景新步 menuRoutingStep**（drag_pickup_statemachine，步序置 cancel 后、close 前）：三向路由断言——文本块（段落）拾起 → blockMenuBlockId == 该块 ∧ cardMenuBlockId == nil（断言名 text_pickup_menu_routing）；列表块（bulleted-list，numbered-list 兜底）同式（list_*）；卡片块（divider，codeBlock 兜底）拾起 → cardMenuBlockId == 该块 ∧ blockMenuBlockId == nil（card_*，即「卡菜单仍呈现」方向）；每向后 cancel 并断言三态清零。面板构成（零转换项）桥无视图树内省面、由 J14-6 静态锁守——与 EDT-30 先例同分工，景内头注已明示。既有两步（quote 的 menu_rides_pickup、段落的 pickup_menu_shown）断言本体不变、语义改判已注记（所示菜单现为删除块单项）。
- **静态结果**：`verify_ios_static.sh` **STATIC ALL PASS（1054 ✓、零红）**；改动六个 Swift 文件 swiftc -parse 全过。
- **未检面（如实）**：① 逐文件真类型检未在本机跑——落码时本机 MemAvailable 约 736MiB、低于双机分工的本机开跑线，强跑有 OOM 风险，按分工口径不在本机降格凑检；已逐点做签名对读（新步只用同文件既有步的同式 API：seatedEditor/row/a/ctx.poll/actions；Menus 改动为整段删除 + 常量替换，无新调用面）。真类型检随 116 组版 tree 冒烟收口。② 新桥景真跑归 116 组版后按 WORKFLOW 8.6 增量包执行（本线执行窗内桥未连真机跑景）。

## 六、数据四维

本线为纯交互呈现层改动：不读写持久数据（唯一状态 blockMenuBlockId 为会话内临时 UI 态，置位/清除链未动）；删除块本体（deleteBlock 落盘/历史）零改动。四维逐项：实时性——菜单呈现随拾起同拍置位、链路未动；准确性——呈现内容由 J14-6 静态锁 + 桥景路由断言双守；完整性——退役面 grep 零残留、语言键五语同步整删不留单边；可靠性——置位/清理四路与 M-10 单点复位未动，cancel/卸载防孤儿菜单的既有机制原样。

## 七、待用户裁定：删除块最终处置（硬门留置项）

核实结论（第二节）：编辑内无同位等价入口。两条候选：

- **甲、单项最小保留**：维持现状——拾起菜单只剩删除块一项（本线落码后的形态即此）。代价：拾起仍带一张单项菜单、与 Web「文本拾起无菜单」差最后一项；blockMenuLayer 及其置位/清理链长期留置。
- **乙、编辑内补入口后整层退役**：在编辑会话内为文本/列表块补一个删除入口（如斜杠表加 delete act、或编辑工具面加删除钮——形态另议），补齐后 blockMenuLayer/blockMenuBlockId/置位清除链整层 grep 清零，拾起与 Web 完全对齐（纯排序无菜单）。代价：新增一个编辑内入口的设计与落码 + 断言/场景改判一轮。

本线不预断；裁定后另笔执行。另附观察项（非本线处置面）：setBlockType 现仅桥景消费，其去留（改指 applySlash 后删除 / 作为漏斗直入点保留）请主线一并裁量。

## 八、装机判读法（116 发布 E2E 增量包点名）

1. **用户实测**：任意备忘编辑页，长按一段正文（非编辑态）拾起——应只见拾起浮起 + 删除块单项菜单，**不再出现正文/标题/待办等转换项**；点删除块仍可删块（可撤销）。长按卡片块（图/画廊等）拾起——卡菜单（编辑/删除）照常出现。
2. **转换回归**：点入任一段落编辑，输「/」斜杠选标题1/待办/引用等——转换结果与旧菜单路径一致（字段清除：待办转段落无 checked 残留、标题转段落无 level 残留）。
3. **桥景**：drag_pickup_statemachine 全绿，重点看新步六断言（text/list/card_pickup_menu_routing + 三向 *_menu_cleared）与 EDT-30 改判后的 menu_rides_pickup。
4. **Diag**：拾起文本块见 `DRAG pickup` + `DRAG menu show` 同点；菜单点删除见 `DRAG menu delete id=`；全程不应再出现由菜单触发的 `EDIT convert`（斜杠转换的 `EDIT convert`/`EDIT slash` 不在此列）。
