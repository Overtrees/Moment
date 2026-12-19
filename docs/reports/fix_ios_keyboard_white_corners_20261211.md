# iOS 键盘四角白色直角根治（线 P，2026-12-11）

状态：证据 · 已修复待合入；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户真机实报：首页点搜索胶囊弹键盘，键盘左右两侧白色直角背景，收起期间白块闪过跟随消失。照片像素量测：键盘玻璃圆角外四角纯白（255,255,255），键盘顶缘之上为页底色 #DAE3F0，底角同白——整片键盘后区域为白，非单侧条带。

## 定因

键盘升起时 SwiftUI 内容面随键盘安全区收缩，键盘玻璃圆角外露出的是根容器视图底。层账：窗口底色 T.bgUI（探针所设）、宿主视图 clear、编辑/图片承载 clear，唯根容器 `ContainerViewController.view` 未设底色呈系统白。无 inputAccessoryView/safeAreaInset 底部面参与（全仓普查零命中），非 accessory 白矩形。

## 修复（单源）

- `MomentStatusBarRoot.swift`：根容器视图底色认 `T.bgUI`（与根 T.bg/窗口底色同源，动态色浅深自适应），Diag 记 `APP root backdrop bg=page`。宿主/编辑承载 clear 透出根底，编辑页键盘胶囊/工具栏同类面一并收敛，不逐面补底。
- `MomentApp.swift`：根背景 `T.bg.ignoresSafeArea([.container, .keyboard])` 显式延展键盘安全区，不靠默认 regions 口径；RD253-56 锁同批改判注血统。

## 验证

- 静态锁 KBW-1..3（根底单源/键盘区延展/承载透底），verify_ios_static STATIC ALL PASS。
- 改动两 Swift 文件 primary typecheck（构建同款参数）零 error。
- 严格 27.2 模拟器搜索景截图量测：见合流前 Actions run（分支 push 触发核心精简景含 home-search-hit/empty）。
- 未验：真机键盘升起/收起动画期四角与页底同色、深色模式黑底，归 1.0.8 后合流出包真机终判。Diag 对账行 `APP root backdrop bg=page`。
