# 背景底表移除图片后按钮布局不刷新根治（fix_bg_sheet_remove_stale）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

日期：2026-12-04。基点：release/0.9.114（52544662），分支 fix/bg-sheet-remove-stale-20261204。

## 一、症状（用户真机实报，0.9.114）

自定义背景底表内点「移除图片」后：编辑页的自定义背景即时生效移除（数据与编辑页呈现都对），但底表自身的按钮仍卡在移除前的有图态布局（预览条 + 更换/移除两钮），不即时变回无图态的「选择图片」钮布局。

## 二、实证（Diag，主线于前台窗口拉取）

| 时刻 | 记行 | 判读 |
|---|---|---|
| ts 1796380864831 | `EDIT bg image remove fid=-` | 移除动作确已执行（setBgImage(nil) 单点） |
| +7ms | `BGAPPLY trig=change fid=- color=#e8e0f0 via=color` | 宿主命令式同步链即时收敛、编辑页回落存储色 |
| 全日 | diag_search "pick" / "sheet" 均 0 命中 | 底表呈现与按钮派生**零 Diag 决策记行**——非事件不可直读（红线第 9 条缺口，本批一并补） |

写入与编辑页反应链 proven 活着；断点收窄在「状态写入 → 底表按钮派生」一段。

## 三、定因（传播链逐段，代码对读）

| 段 | 结论 | 依据 |
|---|---|---|
| 写点：移除钮 → `editor.setBgImage(nil)` | proven 正常 | 调用点唯一（底表图区，BG164-5 文件集锁在位）；Diag 落值行在位 |
| 模型发布：`bgImageFileId` 为 `@Published`（MomentEditorModel.swift:87） | proven 正常 | 同模型其余字段全应用会话内驱动 UI 为既有事实；无自定义发布抑制、无第二份状态（EditorUI 只有呈现位/暂存色，无背景值副本） |
| 编辑页消费：宿主 Combine 订阅（`armBgChangeSync`）→ `syncBackground` → UIKit 背景层 apply | proven 正常 | BGAPPLY +7ms 实证；命令式链不经 SwiftUI 视图重建 |
| 底表派生：色点选中/图片分支/移除区可见性 | **断点** | 三派生的唯一读点都在 `bgSheet` 计算属性内，该属性只在 EditorView.body 的 `if ui.showBgSheet` 分支里、经 **GeometryReader 内容闭包**求值——派生自身不声明任何订阅，失效只能靠宿主（EditorView）的对象级失效**穿过闭包子面**传递 |
| 同树对照一：底表内预览层 `MemoBgImageLayer` | 活 | 自持 `@StateObject`（loader），其失效由自身订阅直达，不经闭包传递 |
| 同树对照二：`EditorHeaderView` | 活 | 独立视图自持 `@ObservedObject editor`，标题面随模型实时刷新——本仓已验形态 |

结构沿革（何时成为此形）：底表派生原本与 body 遍内的背景合成挂载共读同两值；fix_bg_bottom_band_5（2026-11-30）把合成迁出 body 改宿主命令式同步后，**底表分支成为全 SwiftUI 树里这两值的唯一读点、且独居闭包子面**。同族前科：[169] fix_bg_image_not_applied（0.9.84）合成面自持订阅在 `.background` 宿主位失效、呈递改判两度终落命令式单点——「派生落在宿主位/闭包子面、失效传递不可靠」在本仓已三度实证，本次为第三度（对象易位：前两度在页面背景面、本次在底表面）。

证据分级：写点/发布/宿主链 proven（Diag + 代码）；「闭包子面不随宿主失效重演算」的微观机制为 **inferred**（无真机 body 遍探针可分，与 [169] 定界同级诚实标注）——修法不依赖微观机制成立：把派生搬进仓内已验的自持订阅形态后，无论断点是闭包传递还是宿主位失效，派生都由自身订阅直达失效。

注：用户实报只点名按钮；分支冻结形态下预览条应同留（同支派生），装机判读格已把「预览条消失」列为显式验点（见 §七）。

## 四、同型排查（底表内派生逐项 + 浮层普查）

底表内全部状态派生与本缺陷同归一读点，修法整表同迁、不存在只修移除一钮：

| 派生 | 读点 | 处置 |
|---|---|---|
| 图片分支（预览 + 换/移除钮 ↔ 选择图片钮） | `editor.bgImageFileId` | 随本体迁入自持订阅视图 |
| 色点选中态（对勾/描边 + 无障碍选中） | `editor.bgColor` + `bgImageFileId` | 同上 |
| 移除区（移除背景）可见性 | `editor.bgColor`/`bgImageFileId` 任一非空 | 同上 |
| 色点网格列数（矮高 8 列） | `ui.viewH`（EditorUI） | 本体同持 `@ObservedObject ui`、同归订阅 |
| 文案/外观（语言、深浅色令牌） | Lang / 动态令牌色 | 本体同持 LangStore 观察（Lang 消费面全覆盖口径）；令牌色为动态色、随 trait 由系统重解，非模型派生、无同病 |

浮层普查：编辑页其余浮层（••• 菜单/导出面板/斜杠面板/卡菜单）均为 body 直子级呈现、派生不经 GeometryReader 闭包；全 body 内 GeometryReader 内容面仅底表一处承载编辑器状态派生（另一处为 ui 度量回写的 `.background` GeometryReader，不派生编辑器状态）。同型面清零。

## 五、根治（订阅归属单点，不在消费方打补丁）

`MomentEditorViewPanels.swift`：

1. 底表本体自 `extension EditorView` 的计算属性抽为独立视图 **`BgSheetView`**（同文件）：自持 `@ObservedObject var editor: EditorModel` + `@ObservedObject var ui: EditorView.EditorUI` + `@EnvironmentObject LangStore`——与 EditorHeaderView 同形；原呈现工位 `bgSheet` 只做工厂呈递 `BgSheetView(editor: editor, ui: ui)`，MomentEditorView.swift 呈现段（GeometryReader 定位/进出场动画/关闭编排）一字未动。
2. 本体内容逐行原样迁入（度量/文案/动作/无障碍全等值）：字号度量在本体内同基重声明（f20 title3 / f13 footnote / f15 subheadline / f11 caption2，与 EditorView 逐值同源）；`bgColors` 静态表随本体迁入（全仓无其他消费方，grep 实证）。
3. 禁入的补丁形态：不加手动刷新/强制重演算、不 dismiss 重开、不在移除钮加呈现侧动作——移除钮仍只调 `editor.setBgImage(nil)` 单点。

行为等价账：呈现位置/动画/关闭时序（选色暂存关闭生效、点外关闭不生效）不变；选图器呈递与回程不变；唯一行为变化 = 底表内派生即时收敛（本缺陷本体）。

## 六、Diag 覆盖补齐（红线第 9 条）

- 新增决策记行 `EDIT bgsheet derive fid=<fid|-> color=<hex|-> branch=<image|add> removeAll=<0|1>`：表开（onAppear）与背景两值任一变更（onChange 双钩）各一行。判读分工：落值行后无 derive 行 = 派生没跑（订阅段）；有 derive 行而呈现不符 = 渲染段——非事件自此可直读断点。
- 登记：MomentDiagCoverage editor 模块 anchors + decision 双登记 `"EDIT bgsheet derive"`（[178]/[211] 普查实存校验）；桥侧检测路径 = 既有 `diag:EDIT` 前缀（diag_search "EDIT bgsheet" 可达），与 editor 模块 mcp 声明一致，不新增桥工具。

## 七、断言与验证账

新增 [239] BGS239（verify_ios.d/11 段，纯源码形态、入静态段）：

- BGS239-1 订阅归属：BgSheetView 独立视图 + 三订阅在位 + 工位工厂呈递（负面对照：派生回落计算属性即红）。
- BGS239-2 派生单点同归：图片分支/色点选中/移除区三派生全在 BgSheetView 段内 + 全文件 `editor.bgImageFileId` 读点零外逸（段内计数 == 全文件计数）。
- BGS239-3 Diag 覆盖：derive 记行字面 + 双值 onChange 钩子 + DiagCoverage 双登记恰 2。

连带改判：DT46-7 编辑链 @ScaledMetric 逐名守恒——BgSheetView 同基新喂点 4 处，$EVIEWALL 总量 27 → 31、want_sm 增 `BgSheetView: 4`，改判沿革已注于锁内（与历次拆分迁面同例：计数随合法新面登记、守恒口径不变）。

验证实跑：

- 本机 `verify_ios_static.sh`：**STATIC ALL PASS**（含 [239]、[164] BG164 全组、[178]/[211] 普查、DT46-7 改判后全绿）；基线 52544662 同跑全绿（0 红）作对读。
- 负对照：临时副本换回基线 Panels 后同跑——BGS239-1/2/3 全红 + DT46-7 守恒红（27≠31 / BgSheetView 0≠4），与预期恰合。
- 真类型检（tree）：08 分段 Panels primary 遍以 build-app2 原参数（COMMON 同值）在 tree 对改动后全模块输入集真编译——exit=0、`editorview_panels.o` 产出、日志零 `error:`（MomentDiagCoverage.swift 同在该遍输入集、一并检过）；验后 tree 两文件已还原、md5 复核与基线一致、无残留。本机内存不足（MemAvailable 约 0.4G）按双机分工走 tree，未降格。

数据四维：实时性——派生由模型发布经本体订阅直达失效，变更当遍收敛（不再靠重开底表）；准确性——派生只读模型现值单源，无副本/快照（ui.bgSheetH 仅为高度量测、非状态派生）；完整性——三派生同迁同归、读点零外逸由 BGS239-2 守恒；可靠性——失效链自持订阅不依赖宿主传递，失败有 derive 记行可审计、断点两段可分判。

## 八、装机判读法（随下个组版）

前置：任选一篇已设背景图的备忘。

1. 打开底表（菜单 → 背景）→ 点「移除图片」：**当场**——预览条消失、按钮变「选择图片」单钮、存储色对应色点亮对勾、（存储色在位时）移除区仍在。Diag 序（同秒内）：`EDIT bg image remove fid=-` → `EDIT bgsheet derive fid=- color=<存储色> branch=add removeAll=1` → `BGAPPLY trig=change fid=- …`。
2. 反向：点「选择图片」选图回程 → 底表当场现预览条 + 更换/移除两钮、色点对勾全灭；Diag 序：`EDIT bg image set fid=<新>` → `EDIT bgsheet derive fid=<新> branch=image`。
3. 选色关表 → 重开底表：选中态与存储一致（回归面）。
4. 分流：若仍不刷新且**无** derive 行跟随落值行——订阅段未达，本定因的 inferred 段被推翻，升级主线另查；若 derive 行在而呈现不符——渲染段新问题，按行内 branch 值对读呈现另立。
