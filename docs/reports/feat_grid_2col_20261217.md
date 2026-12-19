# 二列网格落码（600–767）（2026-12-17）

> 状态：证据层线报告 · 适用端双端 · 最近核对 2026-12-17
>
> 更正注（2026-12-18）：本文二列口径已被
> `fix_grid_landscape_3col_20261218.md` 三档公式取代——
> 600–949 三列、950–1599 四列、≥1600 五列，iOS 判定源
> 改读窗宽；本文只作历史账。
> 结论状态：已被 docs/reports/fix_grid_landscape_3col_20261218.md 取代

用户 2026-12-17 09:59 裁定按 600 阈值落码，依据
`eval_u11_export_sink_grid2col_20261217.md` 第二节量测账。

## 改动

- iOS `syncHomeSize`（MomentHomeListRows.swift）：宽谓词
  768→600（与 chromeScale 1.18 档同界），列数公式
  `≥1100 ? 4 : (≥768 ? 3 : 2)`；横屏 h≤560 入网格不变。
- Web base.css：网格媒体段拆 600→2 列 / 768→3 列 /
  1100→4 列，横屏段同公式（667 横屏 3 列 197 过挤
  顺带修复为 2 列 269.5）。
- 锁改判：F30-19 逐档公式锁同步新公式（血统注
  feat/grid-2col）；README 双语网格描述同步。
- 景与探针：iOS 新景 `home-grid-cols`（窗尺寸公式判读
  wide/cols，workflow audit 断言 PASS 恰 1）；Web 新探针
  `probe_home_grid_cols`（十档视口列数+卡宽+搜索钮在位，
  入 l1_manifest nightly、live 模式打生产域）。

## 量测账（Web 探针，夹具现行 styles）

| 视口 | 形态 | 卡宽 |
|---|---|---|
| 466×951（Duo 折叠） | 单列 | 行 434 |
| 554×900（iPad 分屏 2/3） | 单列 | 行 522 |
| 599×900 | 单列 | 行 567 |
| 600×900 | 2 列 | 269 |
| 669×951（Duo 展开竖） | 2 列 | 303.5 |
| 767×900 | 2 列 | 352.5 |
| 768×1024 | 3 列 | 230.7 |
| 1100×800 | 4 列 | 252.5 |
| 667×375 横 | 2 列 | 269.5 |
| 852×393 横 | 3 列 | 236.7 |

767→768 卡宽 352.5→230.7（−35%），与评估账一致；
截图在探针 SHOT_DIR（edge767/edge768 对照）。
负对照：旧 CSS 下 600/669/767 三档判红（单列 568/637/735）。

## 门禁账（2026-12-17 18:09 收口）

- Web 探针 probe_home_grid_cols：ALL PASS（十档，
  含 669 二列卡宽 303.5）；负对照旧 CSS 三档判红。
- verify_docs：全绿（§三重生成 640 份）。
- verify_ios_static：STATIC ALL PASS（本地整档；
  SZ216 拆 MomentSimHomeGrid 入册、构建遍 232→233、
  诊断普查登记、遍数锚改判后）。
- iOS CI（ios-simulator）：push run 49973120169、
  49985428241、50001408361、50023128702 success；
  audit run 49973122593 success（GRID-COLS PASS，
  景行 w=402 h=874 wide=0 cols=2 公式判读一致）。
- Duo 景：折叠 466 单列 PASS（49979686383、
  49997054050）；展开三断言在 run 50013013887
  实测 PASS（折叠 w=466 wide=0、展开横 w=951
  cols=3、展开竖 w=669 cols=2），该 run 整体因
  kbcorner2 截图缺失（基础设施）红、无 Duo 整绿
  run。用户 2026-12-17 18:09 裁定砍追赶：Duo
  展开竖二列景登记补景，现证据 = 代码层公式锁
  F30-19 + 景行判读 + Web 669 探针；景相关 CI
  提交保留（ff286b19 起五提交），补景时以整绿
  run 为准。
- CI 插曲定因：install 缺 bundle ID 四连红 =
  openHomeManyScene private 跨册引用致 simhomegrid
  遍编译失败（b1f4fff4 改 internal 根治）；Duo
  springboard 截图 exit 陪葬整步已子壳隔离
  （7871a089）。
- 搜索形态独立谓词：探针十档搜索钮在位；Duo 竖栏
  胶囊与 Web 竖屏原地展开谓词未动（本线零触及）。
- 767→768 边界截图对照与 Duo 折叠/展开图在
  `~/workspace/your_files/grid-2col-20261217/`
  （Web 探针图；Duo 展开竖模拟器图未取得，登记
  补景同上）。
- rust-web CI 仅 main 触发：合流后以 main run +
  部署后 verify_live（probe_home_grid_cols 生产域
  669 档）为 Web 终账。
