# 线 L 恐龙头像深色线宽 12（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户选 dark-tune12 对照板第④个：现状色 #E5E7EB 不变、深色线宽 22→12；浅色灰蓝 #8A9BB0/22 完全不动。

- 令牌单源：`DinoView.strokeWidth(dark:)`（viewBox 512 单位，深 12/浅 22），DinoView 以 colorScheme 消费；首页/编辑页/Duo/大屏共用 AvatarView→DinoView，各尺寸档按画布比例缩放。
- 导出 PDF `drawDino` 同消费单点（theme.dark），防同形漂移。
- 静态锁 DINODARK-1..5（verify_ios.d/11），断言单跑 OK。
- 模拟器景 dino-dark-line12 / dino-light-line22 登记（编辑页头像面，settle 10s）。
- 未闭：整档静态/typecheck 靠合流 CI；模拟器截图、真机终判未报。Web 不动（深浅线重分叉为用户裁定）。
