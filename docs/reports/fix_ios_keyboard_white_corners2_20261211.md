# iOS 键盘四角白色直角续修（线 P2，2026-12-11）

状态：证据 · 已修复待合入；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户 1.0.8 真机实报键盘问题依旧。包核实：Moment-1.0.8.ipa sha256 前16 86991b05039127e4，包内二进制含 `APP root backdrop bg=page` 字符串，线 P 68811cc1 确在包内，非旧包。

## 定因（层账逐层）

窗口底色 T.bgUI（LaunchChromeProbe 退出后所设）；根容器 view 底色 T.bgUI（线 P）；内嵌宿主 clear；SwiftUI 根背景 T.bg 延展键盘安全区。唯祖先层 WindowGroup 宿主视图未涂：容器是根视图子控制器，键盘升起时 SwiftUI 按键盘安全区收缩容器帧，容器底不延展到键盘之后，键盘玻璃圆角外露祖先宿主视图系统白，收起动画期白块随键盘帧跟随。线 P 涂错层。

## 修复

ContainerViewController.applyBackdrop 布局期逐层涂祖先链（容器→WindowGroup 宿主视图，至窗口止）同认 T.bgUI 单源，动态色浅深自适应；窗口底色仍归 LaunchChromeProbe 单点不抢写。Diag 首记 `APP backdrop chain page ancestor=` 供真机对账。

## 验证

静态锁 KBW-4；模拟器严格 27.2 搜索景截图四角量测见 Actions run。未验真机升起/收起与深色，归合流出包终判。
