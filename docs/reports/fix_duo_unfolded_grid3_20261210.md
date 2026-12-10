# Duo 展开首页 3 列（2026-12-10）

状态：证据 · 已修复待合入，分支 fix/duo-unfolded-grid3；卡块冻结未触；真机终判未报。

用户问：Duo 展开「不是跟 iPad 一样是 3 列？」展开截图右半空、只占左列。

## 定因（量测 + 代码）

- 列数判定本已 3 列：`syncHomeSize` 宽 ≥768 进网格、≥1280 四列余三列；Duo 展开内屏 2853×2007px（3x，951×669pt），卡宽量测 802px≈267pt，与 3 列账（951−竖栏安全区−内距 48−列距 28）/3 一致；iPad 卡宽 318pt 同账。
- 右空真因：子列折叠规则 `HomeRows.fold` 宽窄同口径——>2 未展开只显首卡。宽屏 3 列网格每组恒只占左列，右两列空；新建卡/置顶组各 1 张同形态。iPad 同病（组内卡少时同样右空）。

## 修复

- `HomeRows.fold(total:expanded:capacity:)`：宽屏 capacity=列数，折叠显满一行，>capacity 才折；阈值 max(2,capacity)，窄屏 capacity=1、total=2 全显旧行为逐值不变。
- 容量单点 `homeFoldCapacity`（宽屏 homeCols / 窄屏 1），渲染 shownInSublist、注册对账 shownRows、折叠集 foldedSublists 三消费同源，呈现集与注册集不分叉。
- 网格折叠态叠卡幽灵与展开钮只挂首卡，收起钮末卡单枚，防一行三枚重复钮。
- `syncHomeSize` 宽窄/列数真变记 Diag `HOME grid wide= cols= w= h=`，展开/折叠重排可读断点。
- 不误伤：卡面 parity、卡面蓝色标签 glassTag、头像圆裁切均未动（基支 fix/ios-glass-avatar-clip）。

## 验证

- 静态锁 F30-19b 新增（容量单点三消费 + 旧首卡公式负对照清零），verify_ios_select 30 PASS。
- Actions 严格 Xcode/iOS 27.2 Duo 展开截图：见合流回报（run 与量测）。
- 真机终判归用户。
