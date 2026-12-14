# 1.3.0 出包账（2026-12-14）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-14

跨 minor 定版 1.3.0（build 180）：面板统一（Web/iOS 同行混排标记/标签/脚注点击开编辑框面板、纯标记预览保源码）、空行行首斜杠五型原子同行混排+三型骨架续行、双端撤销/重做补齐块与原子、键盘圆角外露根治、图文卡图片直角铺满、玻璃副标题深色对比、恐龙深浅双档定版（深线宽 12、浅白描边 4）、iOS 引用等输入态长文本溢出面根治、Web 图标深色/折叠钮边缘/玻璃分档。

验证：Web 单独走完，verify_live 36/36 戳 1b883a6a6b 生产、生产 e2e 空行行首 22/22；CI Web success。用户 21:43 裁定直接出包、audit 并行补验：iOS audit run 49295608880（23 景，main 8c24a58e）出包时仍在跑，21:45 红：runner 上 idb-companion brew sandbox 失败致 idb 缺失、mark-tap-real 真触摸全 FAILED（基础设施，非产品断言），其余景未跑。已修 workflow（brew 重试、裸 wait 抢收 IDB_PID、idb 缺失串行补装）重跑补验，slash-head 9/9、atom-overflow 4/4 与逐景截图待补报，不得记已验。

包：Moment-1.3.0.ipa 15,131,915 B，sha256 9104ef697b07cb529873a5a882895f6656a9790a48f8116be681be7a5b6dee31，Info.plist 1.3.0/180，BridgeScenario 87，FFI parity OK。GitHub Release v1.3.0 附包 digest 与本地一致。

未验项：audit 逐景（上）、真机终判全部（面板手感/链接改面板、行首混排、键盘圆角四面、撤销三指、玻璃副标题、恐龙双档、输入态溢出、光标对齐/回车跳段首等遗留）。
