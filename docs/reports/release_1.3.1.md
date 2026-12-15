# 1.3.1 合流账（2026-12-15，进行中）

> 状态：证据层历史记录（release 报告）· 适用端 iOS/Web · 最近核对 2026-12-15

patch 定版 1.3.1（build 181）：三支合流——线 A iOS 键盘升起光标行可见根治（followCaret 双触发+delta 直调+手动守卫，真机点最下行不上推）、线 B Web 键盘避让单源（vv 带判界+ensureCaretVisible+preventScroll）、线 C Web 原生选区锚规范化（行首原子续打盖字+删空跳行末）。线 E（iOS 行首引用原子灰色长条去除，用户 08:32 新报）已合入；线 F（iOS 深色切浅色键盘上角背景遮挡残留，用户 08:36 新报）已合入；线 G（iOS 插入加粗光标跳首行引用块，用户 08:43 新报）已合入；六支 A/B/C/E/F/G 全齐，整档复验+audit 四景（kb-avoid/edit-bar/kb-paint-appearance/caret-jump-head）全绿才出包。

验证（合流线 D 推进中）：verify_rustweb 全档 PASS（249 ✓，含 §114/§115 新锁；§79 聚焦锁改判 focusHost 单源、§85 清单补登记）；verify_ios 合流门分诊中（MID4-5 双触发计数改判、CARETANCHOR-5/FR191-1 基线存量锁漂移改判、Model 体量瘦身）。Web 部署/线上 e2e、Actions 严格 27.2 audit kb-avoid 景、CI 双绿待本账续记。

未验项：真机双端终判（键盘避让上下推、行首原子续打/删空落点）、六支复验与出包。
