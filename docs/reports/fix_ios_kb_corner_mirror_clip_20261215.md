# iOS 键盘圆角白填根治（2026-12-15）


> 状态：证据（2026-12-15）
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户真机：编辑页键盘圆角达标，首页搜索/天气 SwiftUI TextField/SecureField 路径左右上角直角白。天气截图白矩形为 SecureField 系统抹除，保留安全输入。

## 定因（对照实验，严格 27.2）
- layer dump（audit 49548313883）：键盘窗本地层只有容器/占位 clear+cr22+mask，无远程内容子层；顶角裁切 b47d01a9 证伪（audit 49542101233 同景逐像素不变），远程镜像内容不受本地 mask 裁切。
- 对照（audit 49553281838）：plain UIKit 模态蓝底圆角外=(0,136,255) 正常；editor 深色=(111,118,106) 正常；search-dark=(0,0,0) 正常；search 浅色纯白 (255,255,255) vs 页底 (218,227,240)；accessory 桩无效。
- 变体（audit 49557441938）：underlay（根 VC 满幅页底子视图）圆角外=(218,227,240)=页底；fieldbg/windowbg 仍纯白。
- 结论：远程键盘 backdrop 采样认应用内容层绘制、不认 view/窗口 backgroundColor；首页/天气 SwiftUI 内容区随键盘收缩，键盘下无内容绘制回落外观白。官方路径背景延展须落到内容层绘制。

## 根治
根容器 embed 满幅页底 underlay 子视图（T.bgUI 动态色、不交互、autoresizing），宿主 clear 在其上；裁切 hack 退役。KBDIAG 诊断账（info 常开去重）同批保留，真机日志可复核三路径。

## 验证（统一合流整档）
景 home-search-kb（搜索浅色角=页底）、kb-search-dark、kb-paint-appearance（编辑）、kb-plain-field 像素断言；天气 SecureField 同根 underlay 覆盖，真机终判未报。
