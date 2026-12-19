# 线 R：生产域端到端异常两项（2026-12-11）

状态：证据 · 已修复待合入部署；生产域复测与真机终判未报。
> 结论状态：现行

云浏览器生产域实测：1「新版本可用/点击更新」点击后页面约
2 分钟无响应须关标签重开；2 桌面横屏 1920 首页初入居中
宽列、设置返回/刷新后左窄列+右大留白。

## 1 SW 更新点击挂死（复现+根治）

探针 `tests/probe_web_e2e_sw_layout.mjs` 对归档 dist
（015d2f5094）同 dist 只换 sw.js VERSION 戳触发换代：
新代停 `waiting=installed`（install 期 skipWaiting 未
生效，受控存储 Worker 等客户端在场），点击旧链直接
`location.reload()` 后导航请求 30s+ 不完成（探针
30s 判红、86s ERR_ABORTED），与实报同形态。点击前
fetch/caches.match 均毫秒级，挂点在导航与激活交接互等。

修复标准接管链：sw.js 加 `SKIP_WAITING` 消息监听；
外壳点击先消息激活 waiting 代、等 `controllerchange`
再 reload，5s 有界兜底照常 reload；activate 的
clients.claim 与旧缓存删除并行不串行。修复后同探针
点击→列表可交互 1447ms，ALL PASS。

## 2 桌面 1920 布局不一致（未复现+单源硬化）

全新档 1920 三态（初入/设置返回/刷新）量测一致：
容器 x=340 w=1240 right=340、4 列 287.5，归档 dist
未复现左窄列。代码面：容器 width/max-width/margin
此前只在 ≥768 媒体内声明，媒体判定与交接/刷新时序
不一致时无居中封顶兜底。硬化：宽/1240 封顶/margin
auto 提基类单源，媒体只管网格列数，窄屏逐值不变。
探针三态几何一致断言锁。

未验：合入部署后生产域云浏览器复测两项、真机终判。
