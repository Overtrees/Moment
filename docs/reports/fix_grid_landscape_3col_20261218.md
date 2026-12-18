# 首页网格判定源改窗宽 + 手机横屏恒三列（2026-12-18）

> 状态：证据层线报告 · 适用端双端 · 最近核对 2026-12-18

## 定因

iOS `syncHomeSize` 的 wide/cols 判定读 overlay GeometryReader
的安全区内量测宽，是全仓唯一用安全区宽判宽度的消费方
（chromeScale/homeForm/SubpageTier 全部读 `DuoChrome.winSize`
窗宽）。分叉后果：

- 手机横屏 852×393：量测宽约 734（左右安全区各扣约 59），
  纯宽公式落二列（用户真机实报）。
- Duo 展开竖 669×951：量测宽约 589（竖栏 trailing 约 80），
  wide 谓词 ≥600 为假，首页整块落回单列 List、网格消失
  （代码层推导，Duo 展开景此前未取得未被判读）。
- Web 无同病：媒体查询读视口宽，与窗宽口径一致。

## 改动

- iOS `syncHomeSize`（MomentHomeListRows.swift）：wide/cols
  改读 `DuoChrome.shared.winSize` 窗宽单源（探针未首报时
  以量测尺寸兜底）；`nav.homeW` 保留量测宽供页眉居中
  padding 布局消费，不作判定源。列数公式：窗宽 ≥1100
  四列、手机横屏（宽>高且高≤560）或 ≥768 三列、竖屏
  余二列。`duo.winSize` 变化在量测 overlay 重派生收敛
  同帧竞序。Diag `HOME grid` 行补 `land=`/`winW=`/
  `geoW=` 双口径。
- Web base.css：横屏档（landscape 且 max-height 560px）
  恒三列媒体段置于 768 档后、1100 档前（≥1100 仍四列），
  与 iOS land 谓词同值。
- Web tokens.css：`--chrome-scale` 1.18 档阈值 700→600，
  与 iOS chromeScale 同谓词（1000 档与 min-height 560
  条件不变）；页眉结构与样式规则不动，600–699 档页眉
  尺寸随令牌 1.0→1.18。
- 景与探针：iOS `home-grid-cols` 景期望改按窗宽判读
  （Duo 展开竖 669 须 wide=1 cols=2、手机横屏须
  land=1 cols=3），workflow iPhone 横屏段新增该景断言
  与横屏网格截图；Web `probe_home_grid_cols` 横屏三档
  改判三列并新增 land734 档，`probe_web_bigscreen_chrome`
  新增 599/600/669 铬面档断言。
- 锁改判：F30-19 改锁窗宽判定源 + land 档（负对照：
  判定源回退量测宽或 land 档删除即红）；F30-19b 补
  land=/winW=/geoW= 在行；verify_rustweb 铬面锁同步
  600 阈值。

## 验证账

- 负对照：旧公式下 F30-19/F30-19b 双红；旧 CSS 下探针
  land667/land734 双红（2 列）；旧 tokens 下铬面探针
  600/669 档控件尺寸红。
- 本地：verify_ios_static 全绿；Web 双探针全绿
  （grid 十一档、chrome 十档）。
- 模拟器景与同景图：见线 U 收口回报（CI 严格 27）。
- 真机终判未报：横屏首页三列目视、日志 `HOME grid
  cols=3 land=1 winW=852 geoW=734`（geoW 以真机量测
  为准）。

## 口径

- 竖屏 600–767 二列不变（Duo 展开竖 669 二列）；
  手机横屏恒三列（含 667 小屏，取代 2026-12-17
  「600–767 一律两列」的横屏部分）。
- 旧报告 `feat_grid_2col_20261217.md` 横屏部分以本文
  为准。
