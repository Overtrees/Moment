# 提示原子样式二修（2026-12-15 12:26 真机实报）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

证据标注：用户真机照片（1.3.1）为真值；本地静态锁实测；模拟器 audit 待合流严格 27.2 实跑；真机终判归用户。

## 景绿真机分叉审计
线 I 景 callout-parity 只锁令牌值/面高/原子在场，dark 档无条件 log PASS，无像素级材质/圆心断言——构造绿。
真机两断点：
1. 图标偏右：栅格 symbol() 按字形 pointSize 居中（midX-glyph/2），SF 图实际宽含侧轴承大于 pointSize，圆心右偏 (isz.width-glyph)/2。
2. chip 非玻璃：栅格/缘饰 chip 底认 glassControlTintUI 实罩（浅 0.60/深 38383C 0.543），无材质承托呈暗实圆；块面 SwiftUI glassControl 系统玻璃透亮。令牌同源≠材质同形。

## 根治
- 图标居中认实际图宽：symbol(centerX:) x=centerX-isz.width/2，单点。
- chip 玻璃包裹：mdFaceCalloutChipBgUI 改控件回退玻璃罩同值（浅白 0.10/深 38383C 0.18），栅格加镜面边渐变环（白 0.95→0.25→黑 0.10，GlassCard 回退配方）；缘饰标题行同令牌受益。
- 景像素门：深浅双档量图标语义色质心偏移 ≤0.75pt、chip 合成 alpha <0.45（旧深约 0.63/浅约 0.63），景 6→10 PASS，workflow 同步。
- 静态锁 CALLOUTPARITY-2 改判、新增 -8 图标居中/-9 像素门、-7 负对照实罩残留。

## Web 对照
Web chip ::before flex 居中 + backdrop-filter blur 玻璃（--glass-control-bg 0.72/0.76），无图标偏移机制；生产截图 callout-parity-prod 居中实证。无同病，未改。

## 未验
Swift 编译/模拟器 audit 10/10/before-after 同景截图待合流 Actions 严格 27.2（before 图 ~/workspace/your_files/callout-parity2/）；真机终判归用户（背景图面混排提示 chip 玻璃感+图标居中）。
