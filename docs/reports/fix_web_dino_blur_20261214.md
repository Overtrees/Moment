# 线 U Web 恐龙深色糊团（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户 21:32 真机图：编辑页深色恐龙线条糊成团。量测图上线宽约 3pt ≈ 22-24 viewBox 单位，即深档 12 未在真机 Safari 生效（桌面 WebKit 截图线 N 时 computed 正常、线细，两引擎分叉）；构图位置/尺寸正常，非双层错位。

根因：线宽令牌为无单位数（`--dino-stroke-width: 12`），经 `stroke-width:var(...)` 替代消费。无单位数在 SVG presentation attribute 合法，但 CSS 变量替代后按 CSS 语法解析，`stroke-width` 的 number 分支支持在 Safari 与桌面 WebKit 间分叉，真机落浅档/回退粗线。

根治：令牌改带 px 的长度值（px = SVG 用户单位，数值恒等定版：深 12px、浅 22px、白边浅 30px/深 12px 透明），tokens 双档、icons var 回退、导出回退 CSS、verify §71 静态锁同步；探针 probe_web_avatar_align 新增 ⑤ 深/浅 computed 线宽+白边色断言（锁渲染值）。

验证：真实 tokens.css + icons 路径夹具 WebKit 深/浅 computed 全对（深主线 12px 近白 rgb(229,231,235)、白边 12px 透明；浅主线 22px 灰蓝、白边 30px 白），截图 ~/workspace/your_files/web-dino-blur/。未闭：真实页面整档探针靠合流 dist、真机 Safari 终判未报。
