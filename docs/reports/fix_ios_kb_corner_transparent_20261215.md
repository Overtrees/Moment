# iOS 键盘直角无圆角悬浮根治（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户真机：编辑页输入态键盘本身左右上角页面背景色、键盘呈直角无圆角悬浮；其他 app/系统键盘悬浮圆角正常。圆角外同色。

定因：旧涂色机制采样相邻面平色涂满 UIKeyboardItemContainerView/_UIRemoteKeyboardPlaceholderView 矩形（线S/F），不透明平色填满圆角外，压掉系统键盘圆角悬浮形态呈直角。输入附件视图/keyboardAppearance 全仓无设置，非其因。

根治：容器/占位改 clear+isOpaque=false 透明，圆角外透出应用窗实际页面，系统圆角形态完整；采样机制（keyboardSurfaceColor/sampleStrip）退役零残留。涂面范围不变两类+帧高守卫，防宽涂。

验证：KBW-6 改判透明锁，kb-paint-appearance 景改判 clear+非opaque；模拟器严格27.2 audit 待合流线跑，真机终判未报。
