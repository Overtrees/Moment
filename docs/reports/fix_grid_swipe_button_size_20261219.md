# 线 AJ：网格左滑圆钮动态尺寸 + 叠卡幽灵白层根治（2026-12-19）

> 状态：证据层历史记录（修复报告）· 适用端 iOS/Web · 最近核对 2026-12-19
> 结论状态：历史证据

## 缺陷与定因

### ① 横屏网格左滑双钮大矩形占卡宽约 70%（用户 12:00 真机实报）

定因（代码层 proven）：网格左滑揭示宽固定 148（74×2 矩形全高钮，
`GridCardSwipeState.revealW` 静态常量）。手机横屏三列卡宽约 202–260pt，
148 占比 57–73%。用户照片像素实测（`scripts/grid_swipe_pixel_scan.py
circles` 负对照）：橙/红钮包围盒 w=76.4/75.6pt、h=201.6/200.9pt、
宽高比 0.38、并排 dx=73.3 → FAIL（矩形非圆）。

### ② 文本折叠卡多选/左滑露白层错位（用户 12:01 真机实报，追加项）

定因（代码层 proven）：折叠组叠卡幽灵层（scale 0.94/0.97、offset y 7/4、
contentBg 白面）在 `squareCard` 的 ZStack 中位于 `MultiGridCardTail`
（Face 内容）之外；多选 leading 让位 32 与左滑 offset 只作用于 Face
内容，幽灵不随卡同移，露出约 26pt 白条。图文卡正常因其非折叠、
无幽灵层。用户照片像素实测（ghost 负对照）：whiteRun=25.2pt
（runs 19.3/23.0/25.2/26.7）→ FAIL。Web 同病：
`.card-expand-wrapper::before/::after` 幽灵在 swipe-wrapper 之外，
不随卡位移/多选让位同移。

## 参照账（竖屏 List 原生 swipeActions）

iOS 27 原生单钮宽 74（线 V workflow AX 回落几何实测：删除钮心
winW−37、置顶钮心 winW−111），双钮总揭示 148；竖屏行卡宽约 370，
占比约 40%。本线以「揭示占卡宽比 ≤ 约 40%」为上限参照（景判读
放宽至 42% 容像素取整）。

## 设计定案（动态公式，逐形态给数）

圆形钮竖排（置顶上、删除下），钮径按卡宽派生：

- 钮径 `d = clamp(cardW × 0.29, 50, 66)`
- 揭示宽 `= d + 18`（尾距 10 + 前隙 8）；吸附阈值仍半宽，
  弹簧 response 0.32 / damping 0.88、橡皮筋 0.35、过拖钳 48 不变
  （线 V 已验手感链不回归）
- 图标 `d × 0.30`、字号 `d × 0.20`、钮距 `max(8, d × 0.16)` 随径同比
- 揭示进度分段驱动逐钮缩放/渐显（删除 (p−0.1)/0.55 先、
  置顶 (p−0.3)/0.55 后）

竖排理由：并排双圆在最窄卡（174pt）上即使取最小触摸径 44，
揭示仍 >60% 卡宽；竖排同时满足圆钮 + 占宽上限 + 触摸目标 ≥50。

| 形态 | 卡宽 | 钮径 | 揭示宽 | 占宽比 |
|---|---:|---:|---:|---:|
| 手机横屏三列（874×393，封顶） | 260 | 66 | 84 | 32.3% |
| 手机横屏三列（小屏 667） | 174 | 50 | 68 | 39.4% |
| Duo 展开竖三列（669） | 198 | 57.3 | 75.3 | 38.1% |
| Duo 展开横 / iPad 横四列 | 210 | 61 | 79 | 37.6% |
| iPad 竖三列 | 260 | 66 | 84 | 32.3% |
| Web 1280 四列 | 288 | 66 | 84 | 29.2% |
| Web 1700 五列 | 291 | 66 | 84 | 28.8% |

## 落码单点

- iOS `GridSwipeMetrics`（MomentHomeGridSwipe.swift）：钮径/揭示/
  图标/字号/钮距单点派生；`GridCardSwipeState.metrics` 实例态，
  Face 以 GeometryReader 量测卡宽调 `setMetrics`（已揭示时 dragX
  同步新揭示宽）；open 决策行增 `d=` `ratio=`（L1，src=grid）。
- iOS 幽灵根治：`squareCard` 幽灵层移入 Face 内容 ZStack，
  与卡面同入 MultiGridCardTail，随多选让位/左滑 offset 同变换。
- Web 同公式同值：base.css 网格态 `--swipe-d: clamp(50px, 29cqw, 66px)`
  （cqw 认 wrapper 内容宽 = 卡面宽）、揭示宽 `calc(d + 18px)`、
  圆钮竖排；list.rs `measure_swipe_reveal` eval 量测卡面宽派生
  揭示量（列表行恒 168 不变，吸附阈值网格认半宽、列表认 55），
  wrapper inline `--swipe-off` 单源驱动卡位移与幽灵。
- Web 幽灵根治：伪元素改挂 `.swipe-wrapper::before/::after`，
  `translateX(var(--swipe-off))` 随卡同移、多选 `left:32px` 同缩；
  吸附期过渡与卡同曲线（:active 拖拽期关过渡逐帧直跟）。
- SZ216 拆分：MomentSimHomeGridSwipe.swift 超 1000 行，
  竖屏 List 景拆至 MomentSimHomeListSwipe.swift（构建名单 260 处
  同步、DiagCoverage 登记）；MomentHomeGrid.swift 999 行。

## 断言与像素账

负对照（修复前，用户真机照片）：
- circles：pin w=76.4 h=201.6 ratio=0.38、del w=75.6 h=200.9
  ratio=0.38、stack dx=73.3 → FAIL
- ghost：whiteRun=25.2pt → FAIL

修复后（Web 本地渲染，探针截图像素量测）：
- circles phone-land：pin/del 66.0×66.0 ratio=1.00、stack dx=0.0
  dy=76.8 → PASS
- circles duo-unfold-port：58.0×57.0 / 58.0×58.0 ratio≈1.00 → PASS
- ghost 多选：whiteRun=0.0pt → PASS；ghost-swipe：whiteRun=0.0pt → PASS

探针 `tests/probe_grid_swipe_btn.mjs`（四档视口真拖拽）：
钮径/圆度/揭示=钮径+18/占宽比≤0.42/竖排/公式/点按置顶收起/
幽灵多选 left=32px/幽灵左滑 tx 随卡，全部 PASS。

静态锁：verify_ios GRIDSWIPE-2 改判动态令牌、新增 GRIDSWIPE-11
（动态圆钮 + 固定宽口径零残留负对照）、GRIDSWIPE-12（幽灵在 Face
内容内单变换 + 景/像素门登记）；R31-8 Circle 计数锚 10→12
（圆钮面 + contentShape）；verify_rustweb §122（cqw 公式/同公式
量测/幽灵随 --swipe-off/旧挂载零残留/探针入册）。

景断言（已落码，执行见验证层级）：gridswipe 景阶段 2 动态判读
（btnsize：d∈[50,66]、ratio≤42、揭示=钮径+18）、阶段 1 回弹滑距
按新阈值改 20px/0.5s、阶段 11/12 叠卡幽灵多选/左滑像素判读；
workflow 增 AX 钮帧圆度门（宽高差≤3、径 48–68）、circles/ghost/
ghost-swipe 像素门、置顶点按 AX 置顶标签优先。

## 验证层级（2026-12-19 12:23 用户口径调整）

景只为核心点服务、不逐改动跑景。本线验证以代码层通读排查 +
静态门禁 + 本地探针/单元测试 + 本地渲染像素量测为主；景断言
照常落码登记，景执行合并到出包时一次跑消费方景。已跑证据：

- 代码通读：iOS Face/State/景/workflow、Web list.rs/base.css 全量
  diff 逐项核（吸附/橡皮筋/单揭示/长按链未动）。
- 本地探针：probe_grid_swipe_btn ALL PASS（四档 + 幽灵两态）。
- 像素量测：负对照 FAIL（用户照片）/ 修复后 PASS（本地渲染）。
- 静态门禁与编译：见合入账（verify_ios / verify_rustweb /
  cargo test / build-app2 真编译）。
- 未跑：iOS 模拟器景轮次（home-grid-swipe 等）——按口径合并
  出包消费方景一次执行；真机终判待用户。

## 真机终判点（用户）

1. 横屏网格左滑：圆钮竖排、占位约三成卡宽、图标文字可读；
   吸附手感与 190 一致。
2. 文本折叠卡多选 + 左滑：无白层错位（与图文卡同观感）。
3. Duo 展开竖/展开横、iPad：钮径随列数变化目视。

## 合入账（2026-12-19 15:14）

- 合入：main `864584ca`（分支 fix/grid-swipe-button-size 快进合入，已推送 origin）。
- verify_ios（合流后全量，TMPDIR 落盘跑）：1285 项 ✓；红项 9 条全部为构建产物缺失类（ipa/Assets.car/Splash 向量/语言包/SG49-4/包内核对/Info.plist/FFI parity——本 worktree 未跑完整出包构建，产物由出包构建生成后复验）；静态段全绿（GRIDSWIPE-1..9、B16-1b、DT46-6、SR-5、SZ216-1、SIMTAP-1、DC181-2）。
- verify_rustweb：ALL PASS（合流后复跑，§122 ✓）。
- Swift 编译：build-app2 逐 primary 编译多遍零 error（每遍全模块 typecheck）；ListSwipe 新 primary 遍单跑 PASS-OK。完整链接+ipa 出包构建未在本线跑完（按父线口径不等待构建终态，出包时以 CI/出包构建为准）。
- cargo test --workspace：全绿（moment-storage 两项初红为 /tmp tmpfs 满 ENOSPC，单跑均 PASS，与本线无关）。
- 本地探针 probe_grid_swipe_btn：ALL PASS（四档 d/ratio：66.0/0.323、57.3/0.381、66.0/0.292、66.0/0.288；幽灵多选 left=32px、左滑 tx 随卡 -84.0）。
- 像素量测：circles 修复后 66×66 ratio=1.00 PASS / 用户照片负对照 ratio=0.38 FAIL；ghost 修复后 whiteRun=0.0pt PASS / 负对照 25.2pt FAIL。
- 景执行：未跑（12:23 口径，合并出包消费方景 home-grid-swipe / home-grid-swipe-portrait / home-list-swipe）。
