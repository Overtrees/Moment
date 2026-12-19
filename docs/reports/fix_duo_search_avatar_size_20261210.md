# Duo 首页搜索钮尺寸对齐头像（2026-12-10）


状态：证据 · 分支 fix/duo-search-avatar-size 未合 main；真机终判未报。
> 结论状态：现行
用户实报：Duo 首页搜索按钮大小尺寸需要对齐头像；适配须符合
Moment UIUX 调性融合适配、不要硬配。

## 定因

竖栏首页两圆钮尺寸分叉写死：头像 56×chromeScale、搜索钮
46×chromeScale（MomentHomeHeader.railBody），截图头像明显大于
搜索钮。附带列高公式尾项 +46 未乘 chromeScale，大屏档列高
少算。

## 修复（单点令牌、等比融合）

- `railButtonSize = 56 × chromeScale` 单点同喂头像与搜索钮，
  列高公式两钮同消费（含缩放）。
- 搜索图标 `railSearchIcon = searchIconOut × 56/46` 随钮径
  等比放大：只放大圆面不放大字形会显空、与头像满面不融；
  图标/圆面留白比恒定，保持原调性比例。
- 非竖栏形态不变：头像 72、搜索胶囊高 66（带文字胶囊，
  双端同口径，Web 无竖栏、首页同为头像+胶囊形态，核账
  无同病，不硬改）。
- 静态锁 RD253-56 扩：railButtonSize 多消费、46 分叉零残留、
  railSearchIcon 在位；verify_ios_select 253 SELECT PASS。

## 验证

- Revyl 27.2 云构建 success。
- 模拟器量测（Revyl Duo iOS 27.1，像素量测 ±0.33pt）：
  折叠 466×678 头像/搜索钮同 56.00pt；展开 951×669
  同 66.00pt（56×1.18），左缘对齐、间距 14pt。
- 图标补缩放：量测发现展开态图标未随 chromeScale
  放大（恒 17pt），railSearchIcon 已乘 chromeScale
  （展开约 20pt、占比恒约 30%）；补缩放后云构建
  因额度未取得，图标展开态实景待合流/真机核。
- 真机终判未报。
