# Duo 展开首页 3 列逻辑核实（2026-12-10）

状态：证据 · 已核实待合入，分支 fix/duo-unfolded-grid3；卡块冻结未触；真机终判未报。
> 结论状态：历史证据

用户问：Duo 展开「不是跟 iPad 一样是 3 列？」3 列适配逻辑怎样、几条显示 2 列、几条开始 3 列、是否按时间流分组。

## 代码实证（列数判定）

- 宽度档（`syncHomeSize`，MomentHomeListRows.swift）：宽 ≥768，或横屏且高 ≤560，进网格；列数 `cols = 宽 ≥1280 ? 4 : 3`。**无 2 列档、无条数门槛**——进网格即 3 列（≥1280 为 4 列），与 iPad 同判定同公式。
- 时间流分组（`assembleGroups`）：置顶 / 今天 / 昨天 / 过去 7 天 / 过去 30 天 / 月 / 年，按 bucketDate 分桶、组序为扫描遇见序。
- 每组独立 `LazyVGrid(columns: gridColumns)`（MomentHomeGrid.swift），组头在网格外全跨；组内图/文子列折叠规则 `HomeRows.fold`：>2 且未展开只显首卡（Web 同口径，main.rs collapsed 同式）。
- 故组内 1–2 条（或折叠组显 1 条）自然只占左列、右列空——这是分组少条的呈现，不是列数判定缺陷；2 条占 2 列、3 条占满 3 列，不存在「几条开始 3 列」的切换。

## Duo 展开图核对

- 内屏 2853×2007px（3x，951×669pt），卡宽量测 802px≈267pt，与 3 列账（951−竖栏安全区−内距 48−列距 28）/3 一致；若为 1/2 列卡宽应为约 830/410pt 量级，不符。
- 图中新建卡独立网格 1 张、置顶组 1 条，故首屏只见左列；iPad 图同数据同形态（置顶 1、今天 2 占两列、昨天 1），Duo 与 iPad 一致。
- 结论：不误判误修——折叠/分组口径与 Web/iPad 一致，不改产品逻辑。

## 本支改动（仅判读面）

- `syncHomeSize` 宽窄/列数真变记 Diag `HOME grid wide= cols= w= h=`，展开/折叠重排可由 Diag 读出 cols 真值。
- 静态锁 F30-19b：网格形态 Diag 在位；列数公式由既有 F30-19 锁。
- 不误伤：卡面 parity、卡面蓝色标签 glassTag、头像圆裁切均未动（基支 fix/ios-glass-avatar-clip）。

## 验证

- verify_ios_select 30、verify_docs：见合流回报。
- Actions 严格 Xcode/iOS 27.2 Duo 展开截图：见合流回报（run 与量测）。
- 真机终判归用户。
