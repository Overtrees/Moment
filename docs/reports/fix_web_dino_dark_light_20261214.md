# 线 N Web 恐龙头像同步 iOS 定版（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户 18:56「Web也做更新」：同步 iOS 定版——深色近白 #E5E7EB 线宽 12（512 viewBox 单位），浅色原灰蓝 #8A9BB0/22 + 白边 4（白线 30 先画、原色覆上）。

- 令牌单源 tokens.css 双档：`--dino-stroke-width` 浅 22/深 12、`--dino-outline-width` 浅 30/深 12、`--dino-outline-color` 浅 #fff/深 transparent；色走既有 `--color-icon-muted`（浅 #8A9BB0/深 #E5E7EB，与 iOS 同值）。
- 双层描边组单点 `icons::dino_stroke_groups`（白边组先画、主线组覆上，var 回退值即浅档）；消费面全覆盖：首页（list.rs）、编辑页（layers.rs）共用 `dino_avatar_markup`，导出 HTML 兜底（export.rs）同消费；导出独立回退 CSS 补双档令牌，变量钉死链自动带新令牌。
- 静态锁入 verify_rustweb §71（令牌双档/双层组/导出同消费/硬编码 stroke-width=22 负对照）；单测 composition_matches_ios_constants 扩双层组序与令牌断言，cargo test 过。
- 真实页面截图（本机 WebKit，首页+编辑页深/浅）：~/workspace/your_files/web-dino/。
- 未闭：合流后重新部署 Web + verify_live 相关支 + 生产 e2e、真机 Safari 终判未报。
