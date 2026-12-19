# 部署账：真机修复批 2026-12-08

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

## 内容

- 横幅黑块根治 `446a7264`：手势提示条漏入底部槽位协调，
五占用者全栈堆叠；通用降级复现指引入 TESTING.md。
- 斜杠爆栈根治 `a6b408a7`+`d1a56d19`：WebKit 合成插入
递归回车，Range 直插+重入守卫+keydown/beforeinput
双路去重守卫。
- 诊断浮点去除 `a367329f`：2026-06-18 error-boundary.js
引入的橙色浮点双端去除，失败面改 toast；生产源码
grep 零残留（门禁负断言除外）。
- 混合渲染 `02c75b60`：标题/引用样式化源码态（两态几何
差 0）、分隔线选即渲染落尾随空段。
- 环境持久化：clang/WebKit 库+Mesa EGL/blake3 收敛 home
持久层，`source ~/workspace/tools/probe-env/ensure-env.sh`
一键注入自检；指引入 WORKFLOW §2.1。增量构建旧缓存
教训同节登记。

## 验证

- 首部署戳 2ea0641865 整档 26/33：WebKit EGL 环境红
（补 Mesa 驱动持久层解）、bridge_input 负载假红、
hybrid 旧缓存包、slash 双路真缺陷，逐项定性修复。
- 重部署戳 **a658be6731**：verify_live deploy 档
**33/33 全绿、LIVE == ARCHIVE、零登记红**。
- CI：浮点合并 4c6ec0a7 红（中间笔，如实记账）；
eae57f70 success；d1a56d19 待推后核。
- 未验：横幅/斜杠/toast 真机终判、iOS 真编译（tree）。
