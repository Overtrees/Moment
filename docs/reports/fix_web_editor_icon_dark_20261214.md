# 线 O Web 编辑页深色按钮图标黑色根治（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户 19:10 看线 N 截图问：Web 编辑页返回/更多两个按钮图标深色下为什么黑色，不是蓝色或白色？

## 根因

图标本体无色：`icons::back_markup` stroke=currentColor、`dots_markup` fill=currentColor。承载钮 `.editor-fab`（editor.css）只设玻璃底/边框、未设 color；全局 reset 只清 button appearance、未清前景——button 不继承 body 的 `--text-main` 前景，落 UA 按钮黑。浅色黑压白玻璃无感，深色黑压深玻璃（#38383c）近乎不可见。令牌层无缺口（--text-main 深白、--glass-label-color 深 #d1d1d6 均在），缺的是消费与继承机制。

iOS 对照：编辑页返回/更多钮前景 T.textMain（浅 #1A1A1A/深白，MomentEditorHeader backButton），非蓝非灰。

## 扩大审计

- 全部 button 元素类名 × color 覆盖普查：玻璃面漏设前景仅 `.editor-fab`（10 处消费：编辑/子页/设置/回收页头）；`.recycle-action-btn` 基类漏设（restore/purge/disabled 变体有色、基类无消费但同族）；`.multi-row` 漏设（内层 title/detail/badge 自有色、图标字形 ≡ 落 UA 黑同病）。
- 其余玻璃控件（action-btn/seg-btn/diag-export-btn/glass-search-trigger/recycle-head-capsule/backup-btn/menu-item/multi-bar-btn/export-back 等）均已设前景；div 形玻璃面（面板/胶囊/toast）继承 body 前景无此病；恐龙头像走 --color-icon-muted 双档令牌不在此面。
- 导出头控件 `.moment-export-control` 前景 text-secondary 双档灰，与编辑页钮不同调，一并同源。

## 根治

- 令牌单源 `--glass-control-fg: var(--text-main)`（tokens.css，浅 #1a1a1a 与原 UA 黑近值零回归、深白与 iOS 同调）。
- 机制根治：全局 reset `button { color: inherit }`，漏设面随主题走，各面自有 color 规则特异性更高仍胜出。
- 消费面：`.editor-fab`、`.recycle-action-btn` 基类（变体负对照）、`.multi-row`、导出头控件 + 导出回退令牌 CanvasText。
- 静态锁 verify_rustweb §108（令牌单点/inherit/三消费面/导出同源/变体负对照）。

## 验证

- 真实页面截图（本机 WebKit 新版 dist，首页+编辑页深/浅，computed 前景读数）：~/workspace/your_files/web-editor-icon/。
- 未闭：合流后重新部署 Web + verify_live 相关支 + 生产 e2e、真机 Safari 终判未报。
