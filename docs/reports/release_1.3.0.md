# 1.3.0 出包账（2026-12-14）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-14
> 结论状态：历史证据

跨 minor 定版 1.3.0（build 180）：面板统一（Web/iOS 同行混排标记/标签/脚注点击开编辑框面板、纯标记预览保源码）、空行行首斜杠五型原子同行混排+三型骨架续行、双端撤销/重做补齐块与原子、键盘圆角外露根治、图文卡图片直角铺满、玻璃副标题深色对比、恐龙深浅双档定版（深线宽 12、浅白描边 4）、iOS 引用等输入态长文本溢出面根治、Web 图标深色/折叠钮边缘/玻璃分档。

验证：Web 单独走完，verify_live 36/36 戳 1b883a6a6b 生产、生产 e2e 空行行首 22/22；CI Web success。用户 21:43 裁定直接出包、audit 并行补验：iOS audit run 49295608880（23 景，main 8c24a58e）出包时仍在跑，21:45 红：runner 上 idb-companion brew sandbox 失败致 idb 缺失、mark-tap-real 真触摸全 FAILED（基础设施，非产品断言），其余景未跑。已修 workflow（brew 重试、裸 wait 抢收 IDB_PID、idb 缺失串行补装）重跑补验，slash-head 9/9 待重跑（harness oracle 根治 3ae30b4d）；atom-overflow 4/4 PASS、undo-blocks PASS、mark-tap 8/8、md-mark-preview PASS（audit 49303869510 success 10 景含 glass/dino/imgtext/atom-tap 截图）。

包（线X光标锚修复同版重编译）：Moment-1.3.0.ipa 15,135,257 B，sha256 060a54d58ceb936bb12980f6b36660c18de4aa6d2c9b4f50aa154f97a43b581b，Info.plist 1.3.0/180，BridgeScenario 87，FFI parity OK。GitHub Release v1.3.0 附包 digest 与本地一致。

交付收尾（2026-12-14 23:58 核）：IPA Info.plist 1.3.0/180、15,135,257 B、sha256 060a54d5…b581b；GitHub Release v1.3.0 附包 Moment-1.3.0.ipa size/digest 与本地逐字一致（asset 880098107）。Web 生产戳 a0954564ce（sw.js 实测），verify 32/36 四红环境退化非回归（旧戳同红）；生产 e2e 本机 WebKit 直达生产域复验 PASS：空行行首 /引用→面板保存→同行续打 hh，选区锚文本节点、光标高 22、left 118→137 同行（probe_caret_cover_seq，截图 your_files/merge-20261214-pm/prod-e2e-2330）。文叔叔链接待云浏览器上传现 IPA 后补记。

未验项：audit 逐景（上）、真机终判全部（面板手感/链接改面板、行首混排、键盘圆角四面、撤销三指、玻璃副标题、恐龙双档、输入态溢出、光标对齐/回车跳段首等遗留）。
