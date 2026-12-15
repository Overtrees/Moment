# iOS 键盘圆角镜像白填裁切（2026-12-15）

用户真机：编辑页键盘圆角达标，首页搜索/天气 SwiftUI TextField/SecureField 路径左右上角直角白。天气截图白矩形为 SecureField 系统抹除，保留安全输入。

定因（模拟器严格27.2 home-search-kb 复现）：键盘窗账 UIKeyboardItemContainerView/_UIRemoteKeyboardPlaceholderView 已 clear+非opaque，截图圆角外仍纯白(255,255,255)、页底(218,227,240)——白在远程键盘镜像内容层，不在 bg/应用窗。玻璃顶角半径量测约22pt。

根治：两类视图 layer 顶角 cornerRadius=22+masksToBounds 裁切镜像白填，圆角外透页面；全页面同单点。验证待 audit home-search-kb 修复后同景截图量测，真机终判未报。
