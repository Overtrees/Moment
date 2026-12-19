# 1.3.2 合流账（2026-12-15）

> 状态：证据层历史记录（release 报告）· 适用端 iOS/Web · 最近核对 2026-12-15
> 结论状态：历史证据

patch 定版 1.3.2（build 182）：提示原子样式二修——混排提示原子 chip 图标几何居中（按实际图宽）、chip 圆形背景改控件回退玻璃罩+镜面边渐变环与块面玻璃同令牌同配方，景像素门（质心偏移 ≤0.75pt、chip alpha <0.45）callout-parity 6→10 PASS。Web 同期九宫格组词光标压字根治（compositionstart 摘除尾随 ZWSP 锚+标题骨架误判空段回归修复）随生产戳部署，不随 iOS 包版本。

验证：Actions ios-simulator success（run 49464434501，head 64a88bce）；Web verify_rustweb ALL PASS（含 §118 组词光标锚）；Web 生产戳 34da842635 部署、verify_live 部署档核对（字节全等+天气双 key matches）。

包：Moment-1.3.2.ipa 15,175,022 B，sha256 c98edad37589b0548fe6b1ea0c8bfa248878bd8e78b56f458dde0d30f1611443，Info.plist 1.3.2/182，FFI parity 100。GitHub Release v1.3.2 附包。文叔叔 https://c.wss.ink/f/zqnoxz925h0 约 2026-12-16 13:04 到期。

未验项：真机双端终判（提示原子玻璃感+图标居中、Web 九宫格组词光标贴末字后）。
