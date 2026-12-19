# 线 M 恐龙浅色原版+白边4（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户 18:54 定版：浅色用 dino-light-whiteoutline.png 的 white 4（原灰蓝 #8A9BB0/22 + 白色描边宽4，白线先画 22+2×4=30、原色覆上）；深色保持已落近白 #E5E7EB/12 不变。

- 令牌单源：`DinoView.whiteOutlineWidth(dark:)`（viewBox 512 单位，浅 4/深 0），与 `strokeWidth(dark:)` 深12/浅22 同点；DinoView 以 colorScheme 消费，首页/编辑页/Duo/大屏共用 AvatarView→DinoView，各尺寸档按画布比例缩放。
- 导出同单点：PDF `drawDino`（theme.dark）白边层+原色层双层描边；HTML 导出 `ExportChrome.dinoFallback(dark:)`（ctx.dark）同读两令牌（原硬编码 stroke-width=22 同族漏网一并收口，深档 HTML 亦随之 12）。
- 静态锁 DINOWHITE-1..5（verify_ios.d/11），断言单跑 OK。
- 模拟器景 dino-light-white4 登记（编辑页头像面，settle 10s，与 dino-dark-line12 同整档）。
- 未闭：整档静态/typecheck 靠合流 CI；模拟器截图、真机终判未报。Web 不动。
