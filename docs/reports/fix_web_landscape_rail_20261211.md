# Web 手机横屏右侧竖栏（2026-12-11）

状态：证据 · 已修复待合入部署；本地 dist 双引擎探针验证，线上端到端归合入部署后。
> 结论状态：已被 docs/reports/fix_subpage_rail_center_20261218.md 取代

用户裁定：Web 手机横向布局按 iOS 手机横屏同款优化；搜索贴键盘
语义按 Web 特性适配；竖向布局交互不动；覆盖 Safari 环境。

## 形态对账（iOS 1.0.7 线 A → Web）

- 页眉：旧横屏紧凑页眉（头像 44、容器顶距 12、横排贴顶）整替
  为右侧竖栏：头像+搜索圆钮同径 56 竖排，顶距/右距 20、钮间距
  14，与 iOS `DuoChrome.landscapeRail*`/`railSpacing` 同值。
- 内容：全高，容器顶距 20、右预留 90（右距+钮径+间隙，
  iOS `landscapeRailReserve` 同值），左距 24、网格 3 列、卡宽
  同式（874 宽实测卡宽 244）。
- 搜索：横屏点击圆钮展开贴键盘胶囊（fixed 底部居中、宽
  min(560, 100vw-32)、高 52、底距键盘高+1），跟随键盘显隐
  语义同 iOS；机制按 Web 特性：仅横屏粗指针媒体命中且面板
  展开时装 `visualViewport` resize/scroll 监听写 `--search-kb`
  （含地址栏收缩的视口高变化），收起卸监听清变量，Diag 记
  `search form=landscape|inline`。
- Safari：横屏胶囊输入字号定 16，防 iOS Safari 聚焦自动缩放；
  探针以 WebKit 引擎复跑（`MOMENT_ENGINE=webkit`），Chromium
  结果不冒充 Safari。真机 Safari 软键盘升降/页面自动滚动观感
  归用户终判。
- 边界登记：桌面细指针低高窗口无软键盘，粗指针门使其退回
  原地展开不进竖栏；竖屏（含平板竖）布局与搜索原地展开逐值
  不变（探针负对照锁头像左上/触发钮右上/容器顶距 46 右距
  16）；平板横屏/PC/超大屏不动。无键盘时胶囊底距 1（面板
  展开即聚焦、软键盘随之升起，安全区由键盘覆盖）。

## 验证

- 新探针 `probe_web_landscape_rail`（l1_manifest nightly/L2/
  behavior）：横屏竖栏几何、胶囊底距 1、模拟 visualViewport
  收缩 180 后底距 181、命中/空态/Esc 清监听、竖屏/桌面/平板
  负对照，Chromium+WebKit 双引擎。
- 静态锁 verify_rustweb §39 改判注血统：`--search-kb` 只许
  横屏媒体+matchMedia 守卫、竖栏几何在位、旧紧凑页眉负对照。
- 未验：合入部署后线上端到端、真机 Safari/Chrome 横屏观感。

## 续修：胶囊居中 + 网格判读（2026-12-11 14:04 用户指图）

- 定因：横屏媒体 `.page-title` 规则误罩同挂该类的紧凑
  「此刻」胶囊（`.page-title.compact`）：`transform:none
  !important` 覆盖 `translateX(-50%)`、opacity/visibility
  !important 覆盖内联隐藏态，`right:20` 与 `left:50%`+
  `margin:auto` 过约束把胶囊推至 x≈613 贴竖栏且静止于顶
  即显。修复选择器收窄 `.page-title:not(.compact)`。
- 居中口径同 iOS：胶囊滚动紧凑（compactP≥1）后才出现、
  屏幕全宽居中（railBody `frame(maxWidth:.infinity,
  alignment:.center)`，竖栏预留 90 不计入）；竖屏同口径
  逐值不动。探针加静止不显+滚动后中心=屏宽/2 双向断言
  （横 437、竖 196.5），静态锁 §39 加排除负对照。
- 网格判读：874 宽三列列宽逐列≈卡宽 244（探针断言），
  截图只显左列大卡是种子分组少条（新建单独显示、置顶
  1 条）右空，与 iOS 时间流分组同语义，非列数未生效。
- 安全区核查（2026-12-11 14:09 追问）：`viewport-fit=cover`
  原已在位；横屏竖栏/内容/胶囊此前未叠加刘海侧 inset，
  本续修补齐——竖栏右距 20+inset-right、内容左距
  24+inset-left、右预留 90+inset-right（同 iOS 安全区内
  同值），标题胶囊与贴键盘胶囊中心随安全区偏移
  (inset-left-inset-right)/2，贴键盘底距取键盘高与
  home indicator inset-bottom 大者+1 不双计。inset 经
  `--rail-safe-*` 变量间接，探针模拟 inset-right 47/
  bottom 21 断言右距 67、预留 137、中心 413.5、底距 22。
  真机 Safari 刘海侧实景归用户终判。
