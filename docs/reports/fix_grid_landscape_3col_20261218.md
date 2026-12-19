# 首页网格判定源改窗宽 + 列数三档公式（2026-12-18）

> 状态：证据层线报告 · 适用端双端 · 最近核对 2026-12-18
> 结论状态：已被 docs/reports/fix_grid_smooth_20261218.md 取代

## 定因

iOS `syncHomeSize` 的 wide/cols 判定读 overlay GeometryReader
的安全区内量测宽，是全仓唯一用安全区宽判宽度的消费方
（chromeScale/homeForm/SubpageTier 全部读 `DuoChrome.winSize`
窗宽）。分叉后果：

- 手机横屏 852×393：量测宽约 734（左右安全区各扣约 59），
  纯宽公式落二列（用户真机实报）。
- Duo 展开竖 669×951：量测宽约 589（竖栏 trailing 约 80），
  wide 谓词 ≥600 为假，首页整块落回单列 List、网格消失
  （代码层推导；2026-12-18 CI 景实证展开入网格）。
- Web 无同病：媒体查询读视口宽，与窗宽口径一致。

## 列数公式（2026-12-18 裁定，双端同值）

判定按窗宽：<600 单列时间线；600–949 三列；950–1599
四列；≥1600 五列。设备落点：Duo 展开竖 669 三列、
展开横 951 四列、iPad 竖 768–834 三列、iPad 横
1024–1366 四列、手机横屏 667/852 三列、Web 1600
五列。取代 2026-12-17 二列公式（600–767 二列、
≥1100 四列）。

容器上限：Web 五列档经令牌 `--container-cap` 放宽
1560，页眉收轴同消费该令牌、框缘对齐不变；其余档
1240。iOS 页眉收轴 (W−1240)/2 写死于页眉文件内，
按页眉零改动口径 iOS 容器五列档保持 1240（iOS 无
≥1600 硬件，公式同值保底），框缘与收轴继续对齐。

## 改动

- iOS `syncHomeSize`（MomentHomeListRows.swift）：wide/cols
  改读 `DuoChrome.shared.winSize` 窗宽单源（探针未首报时
  以量测尺寸兜底）；`nav.homeW` 保留量测宽供页眉居中
  padding 布局消费，不作判定源。列数公式三档如上。
  `duo.winSize` 变化在量测 overlay 重派生收敛同帧竞序。
  Diag `HOME grid` 行补 `land=`/`winW=`/`geoW=` 双口径。
- Web base.css：网格基段三列、950 档四列、1600 档
  五列；容器封顶与页眉收轴改消费 `--container-cap`
  令牌单源。
- Web tokens.css：`--chrome-scale` 1.18 档阈值 700→600，
  与 iOS chromeScale 同谓词（1000 档与 min-height 560
  条件不变）；新增 `--container-cap`（1240，≥1600
  放宽 1560）。页眉结构与样式规则不动，600–699 档
  页眉尺寸随令牌 1.0→1.18。
- 景与探针：iOS `home-grid-cols` 景期望按三档公式
  判读（Duo 展开竖 669 须 cols=3、展开横 951 须
  cols=4、手机横屏须 land=1 cols=3），workflow 形态
  矩阵三设备段均断言该景并留网格截图；Web
  `probe_home_grid_cols` 全档改判三档并新增
  949/950、1599/1600 边界档，`probe_web_bigscreen_chrome`
  新增 599/600/669 铬面档断言。
- 锁改判：F30-19 改锁窗宽判定源 + 三档公式（负对照：
  判定源回退量测宽或旧档公式回潮即红）；F30-19b 补
  land=/winW=/geoW= 在行；verify_rustweb 铬面锁同步
  600 阈值。

## 验证账

- 负对照：旧公式下 F30-19/F30-19b 双红；旧 CSS 下探针
  669/1600 档判红；旧 tokens 下铬面探针 600/669 档
  控件尺寸红。
- 本地：verify_ios_static 全绿；Web 双探针全绿。
- 模拟器景与同景图：见线 U 收口回报（CI 严格 27）。
- 真机终判未报：横屏首页三列目视、日志 `HOME grid
  cols=3 land=1 winW=852 geoW=734`（geoW 以真机量测
  为准）；Duo/iPad 按模拟器口径终判。

## 口径

- 旧报告 `feat_grid_2col_20261217.md` 二列口径已被
  本文三档公式取代。
