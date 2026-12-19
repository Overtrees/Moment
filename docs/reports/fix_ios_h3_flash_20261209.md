# iOS H3 完成渲染闪两行白条根治（2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-09）
> 结论状态：现行

## 症状

用户实报：iOS `/` 菜单插入标题 3 级，点击完成按钮渲染标题样式期间，原处闪两行白条。

## 定因

完成链：页眉胶囊勾 `finishEditingSession` 辞焦 → 游程协调器
`textViewDidEndEditing` 清 `editingBlockId` + `materializeMdTrails`
物化尾随空段。编辑中 MD 段为保键盘不换宿主、留在游程
（RunRow/RunTextView）；会话收口后分型切 single
（BlockRow/MdPreviewView 预览）。

断点在行身份：`RunFormation.Unit.key` 带宿主型别前缀
（run 为 `run-<id>`、single 为 `<id>`）。交接时 ForEach 身份
由 `run-<id>` 变 `<id>`，SwiftUI 按「移除旧行 + 插入新行」
处理；同拍新物化的尾随空段行亦为插入。辞焦引发的键盘收起
动画事务被行插入/移除继承时，两行同走默认淡入/淡出转场，
原处即闪两行白条（标题行 + 尾随行）。

实证（Revyl 模拟器 iPhone 18 Pro / iOS 27.0，基线 main
24922faa）：

- 基线包复现全链：新建笔记 → `/` 面板 Heading 3 → 输入
  `### title`（编辑行高 46pt）→ 点完成 → 渲染 `title`
  （高 41.77pt，尾随空段行 y=278 物化）。截图间隔约 3 秒，
  抓不到亚秒级闪帧。
- 诊断包（临时把交接包进 4 秒线性动画，未入仓）：点完成后
  连拍抓到转场中段——旧源码行 `### Title` 淡出与新渲染行
  `Title` 淡入同处重叠错位，证明闪烁形态即身份切换的
  插入/移除交叉淡入，非骨架行、空段背景或高度跳变
  （证据图 your_files/h3flash-slow-mid1.png、mid2.png）。

## 修复（机制级）

1. 行身份恒锚块 id（`MomentEditorRunMap.swift`）：run/listRun/
   single 三型键统一为锚块 id、不带宿主前缀。锚块 id 全篇
   唯一（每块恰属一单元）无碰撞；run→single 交接锚块不变，
   SwiftUI 在同一身份槽内同拍换宿主，不走插入/移除转场。
2. 编辑→预览同拍交接单点 `endEditingToPreview`
   （`MomentEditorModelMd.swift`）：清 editing 与尾随物化在
   `Transaction(disablesAnimations: true)` 内完成，交接恒
   同帧落定、无中间淡入帧；记 Diag 决策行
   `EDIT md handoff <id> key=<id> anim=off trails=+<n>`
   （与 `EDIT md leave`、`EDIT md branch preview` 成链对账）。
   游程协调器、块协调器两失焦链与 `commitMdEdit` 兜底三路
   同调本点；`materializeMdTrails` 改返回物化增量。
3. 行插入/移除转场恒 `.identity`（`MomentEditorViewContent.swift`
   单列 + 双栏两处 ForEach）：尾随行等真插入行亦不继承
   键盘动画淡入。

卡块机制未触碰。Diag 覆盖锚：handoff 行为新记行，
`EDIT md leave`/`branch` 既有成对判读不变。

## 验证

- 静态锁 RD253-40 新增（身份无前缀 + 交接单点无动画 +
  转场 identity + 旧形态负对照）；RD253-13 随机制改判
  （物化收口交接单点）。`verify_ios_select.sh 253` PASS；
  锁条件对修复前 HEAD 求值 = False（红），负对照成立。
- Revyl 修复包 `0.9.130-h3flash-fix`（云构建含全量 Swift
  编译）：同链复验——`/` 插入 Heading 3、键入 title、点
  完成，连拍首帧即干净渲染 `title` 单行、无重叠残影
  （your_files/h3flash-fix-rendered.png）；点渲染行回编辑态
  正常（`### title` + 尾随段同游程），再点完成落定正常。
- 未验：真机终判（闪帧为真机体感面，模拟器连拍间隔约
  3 秒、只能证交接形态与终态，亚秒帧无白条靠机制三件
  保证）；宽屏双栏同改转场 identity、未单独模拟器复验。
