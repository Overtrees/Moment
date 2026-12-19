# 搜索框键盘胶囊 UX（2026-12-10 用户裁定）

> 状态：证据 · 已落地待合入，分支 feat/search-keyboard-capsule；卡块冻结未触；真机终判未报。
> 结论状态：已被 docs/reports/fix_search_form_split_landscape_rail_20261211.md 取代

- 问题：页眉原位横向展开（字段宽 0→140）在横屏/Duo 突兀割裂，模拟器图搜索框未保焦显示，命中/空态只见结果区。
- 方案：点击搜索后胶囊跟随键盘出现/消失，贴键盘上方间距约 1，复用玻璃控件面与既有图标/字号令牌，贴合项目调性。
- iOS：页眉只留触发钮（聚焦淡出占位）；展开面 `HomeSearchKeyboardCapsule` 常驻字段，挂首页 `safeAreaInset(.bottom)`，键盘升起压缩安全区随贴键盘顶，bottom padding 1；宽 maxWidth 560 居中，横屏/iPad/Duo 不满宽。回车/清除辞焦胶囊随键盘消失，查询保留续滤口径不变。
- Web：`.glass-search-panel` 改 fixed 底部居中宽 min(560px,100vw-32px)，`bottom: calc(var(--search-kb,0px) + 1px)`；visualViewport resize/scroll 量键盘占高写 `--search-kb`（幂等单点监听）。无键盘（桌面）贴底 1px 随焦点出现/消失。
- 验证：Actions 严格 27.2 搜索三景截图判读（命中/空态胶囊在键盘上方）；Web 本机探针/构建。真机终判归用户（键盘跟随手感、间距 1 体感）。
