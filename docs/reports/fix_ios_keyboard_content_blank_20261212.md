# iOS 键盘升起内容全消失根治（2026-12-12）

状态：证据 · 待合入；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户真机 1.1.0 实报：任一键盘入口（搜索/编辑正文/标题/斜杠）升起即只剩键盘+纯背景，首页内容与搜索胶囊全消失。

## 复现（严格 27.2，run 48918103289，main 93e56188）

- 景 home-search-kb 与 measure-kb（编辑正文落焦）截图键盘上方区域像素唯一色 (218,227,240)，内容全被盖，两景同病。
- 窗账：UITextEffectsWindow 402×874 全屏 bg=(218,227,240,1.00)；UITrackingWindowView 402×874 全屏同刷；UIKeyboardItemContainerView y=546 h=328 为键盘区。

## 定因 proven

线 S（cca47186，1.0.9 后引入、1.1.0 首发）`paintKeyboardWindow` 给所有 level>0 窗口及类名含 Keyboard/TrackingWindow 的视图刷不透明 T.bgUI。键盘窗与 tracking 层本是全屏透明层，刷实色即整屏盖住应用内容。祖先链涂底（P2）在内容之下不盖内容，非本病；SearchFocusGate/safeArea 面与全入口同病不符，排除。

## 修复

涂面收敛到键盘帧内精确两类（UIKeyboardItemContainerView、_UIRemoteKeyboardPlaceholderView）+ 帧高小于窗高守卫；窗口与全屏层永不涂。键盘圆角外仍露页底色（容器/占位同认 T.bgUI）。KBW-5 锁改判：精确类名+帧守卫在位，窗刷/contains 宽匹配零残留。

## 验证

待本分支严格 27.2 两景复验截图量测（内容在场像素多色、键盘四角页底色）。真机终判归用户。
