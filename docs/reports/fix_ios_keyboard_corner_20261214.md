# iOS 键盘圆角外露根页面色统一根治（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

状态：已落码分支 fix/ios-keyboard-corner，未合 main；模拟器景已入 audit 表待合流整档 Actions；真机终判归用户。

## 症状与根因（代码层 proven）

用户真机图 15:23 浅色：图文卡点击文本框弹「图文文本」sheet（系统白面，
MomentAttachmentBlocks.swift:377 sheet 无自设底色），键盘左右上角圆角外露灰蓝。

根因：线 S 机制 `paintKeyboardWindow` 恒涂页底色 `T.bgUI`（#DAE3F0/黑）。
正文/首页搜索面相邻面即页底色故正确；sheet 面是系统白/深灰，涂页色即断层。
不是漏涂，是涂错色源——色源写死页面，未跟随当前呈现面。

## 扩大排查逐面账（全部键盘升起面）

| 面 | 呈现形态 | 相邻面色（浅/深） | 旧机制 | 新机制 |
|---|---|---|---|---|
| 编辑页正文/标题 | 页面 | 页底/备忘自定义底/背景图 | 恒页色（自定义底同病） | 采样相邻 |
| 原子编辑面板/链接表单/嵌入字段 | 页内浮层 | 页底（面板内缩，角外为页） | 恒页色 | 采样相邻 |
| 首页搜索胶囊 | 页面 | 页底 | 恒页色 ✓ | 采样相邻 |
| 设置天气字段 | 页面 | T.bg | 恒页色 ✓ | 采样相邻 |
| 图文文本 sheet | 系统 sheet | 白/深灰 | ✗ 露灰蓝（本报） | 采样相邻 |
| 音乐链接 alert 输入 | alert | 压暗页色 | ✗ 未压暗页色 | 采样相邻 |
| 选图/文件/分享 sheet 内搜索 | 系统 sheet | 系统面色 | ✗ 同病 | 采样相邻 |
| 头像/备份导入/多选导出/救援/Diag sheet | 系统 sheet | 系统面色 | ✗ 同病（有键盘时） | 采样相邻 |

结论：凡 presented 面与自定义底面皆同病，逐面登记色值必漏未来新面。

## 统一根治

`MomentStatusBarRoot.swift` ContainerViewController：
键盘 willShow/didShow/changeFrame 时采样应用窗在键盘顶角正上方
14×7×2 条带的实际渲染平均色（状态栏带区采样同族，非整屏），
涂回键盘容器/占位两类。圆角外恒与相邻面同色，新呈现面自动跟随。
采样失败回落 T.bgUI 并 Diag 记账（surface=presented:<类名>|page，
/sample 或 /fallback，rgb，painted 数）。changeFrame 120ms 节流，
didShow 强刷落定色；外观切换且键盘在位时重采样（采样色为静态解析色）；
willHide 复位帧账。

涂面范围不变（S/172 血统）：精确类名 UIKeyboardItemContainerView /
_UIRemoteKeyboardPlaceholderView + 帧高小于窗高；窗口与全屏透明层永不涂，
防 1.1.0 宽涂盖键盘内容复发。

## 断言

- KBW-5 改判：键盘窗涂色入口 + surface Diag 账在位（旧 page 账退役）。
- KBW-6 新增：呈现面采样单源在位，恒涂 T.bgUI 形态零残留（负对照）。
- KBW-7 新增：禁宽涂——窗口/祖先层涂采样色形态零命中。
- 模拟器景 imgtext-sheet-kb / imgtext-sheet-kb-dark 入 audit 表
  （workflow pattern 已登记）：图文 sheet 置焦升键盘，窗链底色账落盘
  audit-md-imgtext-sheet-kb[-dark].txt，截图量测圆角外像素 vs sheet
  相邻面色、键盘本体像素非空（内容可见）。合流整档统一跑 Actions。

## 未闭项

- 模拟器浅/深截图与像素量测待合流整档（本线未单独 dispatch）。
- 真机终判归用户：图文 sheet 浅/深、picker 内搜索、alert 输入、
  自定义底色备忘四面圆角。
- 背景图备忘：采样为角部条带平均，渐变图面圆角为近似色（优于恒页色）。
