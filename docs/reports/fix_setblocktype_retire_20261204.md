# setBlockType 整段去除（fix/setblocktype-retire，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/setblocktype-retire-20261204`（自样式菜单退役线 `fix/style-menu-pickup-retire-20261204` @ abfa5f76 拉，同 worktree 续作）。
裁定来源：用户 2026-12-04 20:51——setBlockType 产品消费方归零，「去除因为没有消费方」。

## 一、通读账（原设计意图 / 状态流 / 全部消费方）

**原设计意图**：`EditorModel.setBlockType`（MomentEditorModelBlocks.swift）是块型转换的「菜单直入」包装：pushHistory → `convertNodeType`（转换单点）→ todo/callout 补尾随空段 → nodeVersion 自增 → scheduleSave → Diag `EDIT convert` 记行。其产品消费方原为块菜单七项类型转换；样式菜单退役线（fix_style_menu_pickup_retire_20261204）删净菜单入口后，该函数产品消费方归零，仅剩桥景一处消费。

**状态流（转换语义的现行归属）**：转换单点 `convertNodeType` + `clearTypeFields` 不随本线动——其余两条产品路径在位且活：① 斜杠 `applySlash` 的 convert 闭包（MomentEditorModelSlash.swift，children 以当前 runs 重组后入单点）；② 智能前缀 `convertSmartPrefix`（applySmartPrefixIfNeeded 尾扫、只扫 paragraph）。`ensureTrailingEmptyPara` 的调用方在去除后为斜杠 todo/callout 两臂（顶层守卫内）。

**消费方普查全账**（基点 abfa5f76 全仓 grep，活代码面）：

| # | 位置 | 性质 | 处置 |
|---|---|---|---|
| 1 | MomentEditorModelBlocks.swift `func setBlockType` 定义（含专属 Diag `EDIT convert` 行） | 本体 | 整段删除（Diag 行未登记 DiagCoverage、无其他消费，随函数同退） |
| 2 | MomentBridgeUITestBlocks.swift 桥景 `block_type_matrix`「conversion clears fields」步 ×3 调用 | 唯一活消费 | 改判：两例改走斜杠、一例随退（第二节） |
| 3 | verify_ios.d/03 B25-E3-1（段锚 + 总数 3） | 断言 | 改判（第三节） |
| 4 | verify_ios.d/03 B25-E3-5 / E3-6（尾随空段计数与菜单条件腿） | 断言（相邻连带） | 改判（第三节） |
| 5 | verify_ios.d/01 J14-6 负查字面（Menus 面板段内） | 断言 | 判据不变、补血统续注（防复活守） |
| 6 | MomentBridgeProtocol.swift 注释中 `editor_set_block_type` | 未建工具的设计记录名（非消费方） | 不动，名录登记于此 |
| 7 | docs/archive 两份计划文档 | 冻结历史记录 | 不动（证据层惯例） |

## 二、桥景消费步改判（测什么 / 为何分流）

该步测的是 **E3 转换清字段语义本身**（转出清残留、转入设缺省），语义本体在转换单点内仍活，故不整步退役；三例按「有无产品面」分流：

- **已勾待办 → 段落（清 checked）**：斜杠可达（todo 在 updateSlash 可弹集内）→ 改走产品同路：`feedBlockText(ed, todo, "/")` 开会话 + `ed.applySlash("paragraph")` 执行，断言不变。
- **段落 → 待办（checked=false 在位）**：斜杠可达 → 同法 `applySlash("todo")`，断言不变。
- **标题 → 段落（清 level）**：**随函数同批退役**。标题转出已无任何产品面（proven 代码级）：斜杠触发面守卫 M-01 明文排除 heading（MomentEditorModelSlash.swift updateSlash eligible 判据）；智能前缀尾扫只遍历 `type == "paragraph"`；菜单路径已退役。不留测已删功能的孤儿断言。清键语义本体（clearTypeFields 摘 level/checked 两键）仍在转换单点内、由待办转出例同证其清键臂在位。

步标签 `conversion clears fields` 与场景名 `block_type_matrix` 不变；步内注与场景文件头注均已注改判血统。

## 三、断言改判账（R51，均注血统）

- **B25-E3-1**：摘除直入段锚（E3SEG_MENU）与总数 3→2，路径点名改「斜杠/智能前缀」；注记含 PD73 口径澄清——段锚腿（echo 段回读式）本不入 CNT 分类、总数行系同行改值，本锁 CNT 净 0。
- **B25-E3-5**：`ensureTrailingEmptyPara` 出现总数 4→3（定义 1 + 斜杠两臂调用 2），同行改值、CNT 净 0。
- **B25-E3-6**：摘除菜单路径腿（`type == "todo" || type == "callout"` 恰 1），只守斜杠 callout 顶层守卫接入；本批 CNT 实降 1 即此腿。
- **J14-6**：判据与计数零改动，仅在改判注后补血统续注——负查字面 setBlockType 自此为防复活守。
- **PD73 实测**（合读面分类器同口径双跑）：基线 CNT=406 → 改后 CNT=405（帽 406 不动）；PRES 两值 1406（.d 原始拼接面）/ 静态门实测行 PRES=1408（帽 1408，含 verify_ios.sh 本体行，与基线同值）。

## 四、零残留三项实证

1. **定义与调用（Swift 活代码）**：`grep -rn "setBlockType" --include="*.swift"` 命中仅 3 处血统注释（模型文件 convertNodeType 注 1、桥景文件头注 1、桥景步内注 1），函数定义与全部调用点为 0。
2. **专属 Diag**：`EDIT convert` 字面全仓活代码 0（原唯一发射点在被删函数内；DiagCoverage 无此行登记、无场景 waitDiag 消费）。
3. **断言面**：verify_ios.d 内 setBlockType 字面仅存 J14-6 负查守（防复活）与各改判注记；E3SEG_MENU 段锚变量零残留。

## 五、验证账

- `swiftc -parse` 两改动 Swift 文件全过。
- **静态段 STATIC ALL PASS**（PD73 行：CNT=405/帽 406、PRES=1408/帽 1408）。
- **负对照实证**：B25-E3-1 总数期望扰动 2→3 → 该锁单红 + STATIC FAIL；还原后复跑 STATIC ALL PASS。改判锁对现行树实测咬合，非纸面改判。
- **合流门 MERGE GATE PASS**（终头见本报告入仓笔）。
- 未检面（如实）：逐文件真类型检未在本机跑（落码时本机 MemAvailable 约 722MiB、低于双机分工开跑线，未降格凑检）；已逐点签名对读——桥景步只用同模块既有同式 API（UITestShared.feedBlockText 与 slash_menu_flow 同驱法、EditorModel.applySlash 为面板点按与键盘执行共用产品入口），两 Swift 文件 parse 全过。真类型检随 116 组版 tree 冒烟收口；桥景 `block_type_matrix` 真跑归 116 发布 E2E 增量包。

## 六、装机判读法（116 E2E 增量包点名）

- 桥景 `block_type_matrix` 全景绿，其中「conversion clears fields」步两断言（todo_out_clears_checked / todo_in_checked_false）经斜杠路径达成；
- 编辑内实测：段落打 `/` 转待办、待办转段落，转换结果与 115 一致（checked 清净/复位 false），Diag 见 `EDIT slash paragraph` / `EDIT slash todo` 行、`EDIT convert` 行恒缺席为正。
