# 线 S：浅色首页搜索键盘左右两角白色（2026-12-11）


状态：证据 · 已合入 main；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代
用户真机 1.0.9 实报。P/P2 已涂应用祖先链仍白。

## 定因（模拟器量测 proven，run 48794262042 严格 27.2）

home-search-kb 量测景 dump：应用窗全链底色 (218,227,240) 页底色；
键盘在 UITextEffectsWindow（level 1），UIKeyboardItemContainerView
y=546 h=328、_UIRemoteKeyboardPlaceholderView 底色 nil 且 opaque。
截图采样：键盘顶角 (2,550)/(400,550) 纯白 (255,255,255)，键盘本体
(200,550) (235,236,237)，角外上方 (2,540) 页底色。白层在键盘容器
内、远程键盘玻璃圆角外系统填白，与搜索/标题路径无关。

## 修复

ContainerViewController 键盘 willShow/didShow/changeFrame 时
paintKeyboardWindow：level>0 窗口及 Keyboard/TrackingWindow 链
同认 T.bgUI 单源（动态色浅深自适应），Diag
`APP keyboard backdrop page painted=`。锁 KBW-5。

## 验证

修复后同景重跑 run 48797306175 success 严格 27.2：四角 (2,550)/(400,550)/(2,860)/(400,860) 全部 (218,227,240) 页底色，键盘本体 (233,235,238) 不变，键盘窗链 dump bg 全页底色。真机终判未报。
