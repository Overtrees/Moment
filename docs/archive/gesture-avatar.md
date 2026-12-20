# 归档主题：gesture-avatar（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 4 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **手势页头像条合并展示（原生面，2026-12-04）**（2026-12-04，原 feat_gesture_avatar_merge_20261204.md）：裁定（2026-12-04）：首页头像的长按换图不另立手势条目，并入既有头像条（gestures.avatar_desc）合并展示——两处头像同机制（长按进编辑态 → 点按换图），一句话同时交代首页头像与笔记内标题头像，不拆两条重复述同一手势。本线为原生面，归 0.9.112 队列；Web 面同笔另分支（feat/gesture-avatar-merge-web-20261204）。DOCS 索引随合流批入册。
- **手势页头像条合并展示（Web 面，2026-12-04）**（2026-12-04，原 feat_gesture_avatar_merge_web_20261204.md）：裁定（2026-12-04）：首页头像的长按换图不另立手势条目，并入既有头像条（gestures.avatar_desc）合并展示——两处头像同机制（长按进编辑态 → 点按换图），一句话同时交代首页头像与笔记内标题头像。本线为 Web 面，归下一合流批；原生面同笔另分支（feat/gesture-avatar-merge-20261204，归 0.9.112）。DOCS 索引随合流批入册。
- **手势页补头像条（Web 面，2026-12-04）**（2026-12-04，原 feat_gesture_avatar_web_row_20261204.md）：裁定（2026-12-04）：Web 手势页补上头像条——此前原生手势页有头像条、Web 恒缺（6 条）且全仓零消费 gestures.avatar_* 两键；文案合并线已把双处合并文案落进双端单源语言包（feat/gesture-avatar-merge-web-20261204），用户续裁 Web 补条。本线基点即该合并线尖 d7f4a461，归 Web 下一合流批（批五在途、不插队）。DOCS 索引随合流批入册。
- **首页头像同款编辑与三级来源派生（impl_home_avatar_20261204）**（2026-12-04，原 impl_home_avatar_20261204.md）：原生首页头像旧状：HomeFloatingHeader 的 AvatarView(size:72)，无 memoId → 恒显默认恐龙；点按进设置；无编辑、无账号级。（proven，源码实读） 编辑页头像是另一概念：标题坞头像为逐篇笔记头像（avatars 通道：meta avatars_json 按 memoId、FFI avatarData/setAvatar、长按 0.48s/10pt 经 AvatarPressAnchor+en…
