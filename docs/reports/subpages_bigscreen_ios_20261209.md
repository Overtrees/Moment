# Moment iOS 子页大屏适配排查+修复（2026-12-09）

> 状态：证据层记录 · 适用端 iOS · 基线 main 0c599fc4 ·
> 分支 fix/subpages-bigscreen-ios（不合 main）·
> 提交 0a58b0da + 861d2e1d（+ 本报告笔）
> 卡块冻结零触碰。
> 结论状态：已被 docs/reports/fix_subpage_rail_center_20261218.md 取代

## 定因（通读 + iPad 实测）

子页并非全无适配：设置族内容列已有 720 居中钳
（`settingsContentFrame`/`wideNarrowClamp`，E-1
2026-11-27 裁定）。半适配在三处：

1. 页头脱节：ChromeView 返回/右槽钮贴屏缘，
   iPad Pro 13（1032×1376）实测内容列左缘
   176、返回钮左缘 16，脱节 160pt。
2. 控件手机档：返回钮 46、行高 49.5/68、内距/
   图标槽/标题胶囊全固定手机尺寸，不随大屏。
3. 单列悬浮：分组/卡片彼此独立的页（设置分组、
   语言卡、手势条目、回收条目、天气双卡、权限
   两组）大屏仍单列 680 宽居中；日志终端同钳
   720，行长浪费；救援页手抄 720、底 sheet
   手抄 600。

## 机制（单点令牌）

新文件 `MomentSubpageLayout.swift`：档位判定
（窗宽 <600 compact / 600–999 regular /
≥1000 large）+ 全部尺寸令牌（chromeScale
1.0/1.18/1.3 与编辑页同值、contentPadH
20/24/28、contentTop 81×scale、行内距缩放、
sheetCap 600/660/720、detent 300/340/380）+
列形态 cap（standard 720/760/800、wide
720/760/1020、terminal 720/880/1020）。
判定输入单点 DuoChrome.winSize；ChromeView
页头与内容列共用同一 cap 对齐；Diag 记
`SUBPAGE tier= win= cap= scale=` 决策行
（iPad 实测 `tier=large win=1032x1376
cap=1020 scale=1.3` 在诊断页截图可见）。

档位阈值改判：Duo 展开竖屏实测窗宽 669，
并行线 chromeScale 的 700 阈值恰漏展开态，
regular 阈值取 600（折叠 466、iPhone 竖屏
≤430 仍 compact 逐值不变）。

## 逐子页结论

| 子页 | 适配前 | 改法 | iPad 量测（前→后） |
|---|---|---|---|
| 设置（SettingsView，含关于段） | 720 单列、页头脱节、行手机档 | large 双栏分组（左外观/技巧/关于、右数据）+ 令牌缩放 + 页头对齐 | 列 176/680 单列 → 双列各 468（x34/x530），返回钮 46→60（x16→22 贴列缘），行高 49.5/68→58/76.5 |
| 备份 BackupView | 同上 | standard 列令牌 + BackupRow 缩放 + 确认底表 sheetCap | 截图 after-ipad-backup |
| 回收 RecycleBinView | 单列列表卡 | wide 列 + 大屏双列卡网格（条目独立卡）+ 确认面 sheetCap | after-ipad-recycle（空集态；网格待有条目时验） |
| 权限 PermissionsView | 单列两组 | large 双栏（授权/声明）+ 行缩放 | after-ipad-permissions |
| 天气 WeatherView | 双卡上下单列 | 大屏双卡并排 + 说明全宽 | after-ipad-weather |
| 语言 LanguageView | 卡单列 | 双列卡网格 | after-ipad-language |
| 手势 GesturesView | 单卡列表 | 双列卡网格（compact 原单卡） | after-ipad-gestures |
| 高级 AdvancedView | 两行单列 | standard 列令牌缩放 | after-ipad-advanced |
| 桥 BridgeSettingsView | ChromeView+720 | 随 ChromeView/内容框自动入令牌 | 未单独截图（同容器） |
| 诊断 DiagView | 720 钳 | terminal 宽列 1020 + 终端字随档 | after-ipad-diag（SUBPAGE 行可见） |
| 日志 DiagLogPage | 自持页头贴边、720 | terminal 列 + 页头对齐列缘 + 钮缩放 | 未单独截图（同 DiagView 列） |
| 图片 ImagePageView | 全幅出血（已适配） | 页头贴屏缘保留（column nil），钮径随档 | 未截图 |
| 救援 RescueView | 手抄 720/600 | 入 subpageClamp + sheetCap，手抄清零 | 未截图（救援态难触发） |
| 搜索 | 首页胶囊（非子页，首页宽屏已有） | 不在本线 | — |
| sheet | 系统 sheet 系统居中；自定义底表 600 手抄 | sheetCap 令牌；多选 detent 300/340/380 | 代码+断言 |
| 关于 | 设置页内段 | 随设置双栏左栏 | after-ipad-settings |

玻璃面/圆角全程复用 glassCard/overlayCard/
glassControl + Radius 令牌，与编辑页/MdFace
同族，无新样式语言。

## 构建登记与门禁

- 新文件入册：build-app2 全遍输入 + primary
  遍 + 链接 .o；顺带补登 MomentDuoRail
  （此前仅 8 遍输入、无 primary/链接，
  B16-1b 在 main 即红）→ 总遍数 209→211，
  计数锁锚同步（B16-1b/TS95/SR-5/GH219/
  MS218）。
- 断言随改判：新增 SPB-1（令牌单点+手抄
  零残留负对照）；W18-8/DG56/PF61/R19-14/
  IPAD39-1/5/8/SA78-1/RB151-5 改判注血统
  （IPAD39-8「命中不随屏放大」旧裁定被
  2026-12-09 大屏铬面裁定取代）。
- MomentPermissions 999 行：PermGuideGlyph
  迁 MomentIcons（图标单源），体量锁内。
- DiagCoverage settings 模块登记
  MomentSubpageLayout + MomentDuoRail 及
  SUBPAGE/DUO 锚。

## 验证分档

- primary 真编译：改动 14 个 Swift 文件逐个
  primary 零 error（本地 swift-frontend
  iPhoneOS 27.2 SDK 同构建参数）。
- Revyl 云构建（27.2 镜像）成功 ×2；
  iPad Pro 13 iOS 26.2 before/after 逐子页
  截图 ~/workspace/your_files/subpages-ios/
  （before-ipad-*.png / after-ipad-*.png +
  after-ipad-contact.png）。
- Duo（27.1，27.2 镜像构建）：展开竖屏
  669×951 regular 档设置/语言截图
  after-duo-unfolded-{settings,language}.png
  （阈值改判前 compact 档对照
  after-duo-unfolded-settings-compacttier.png）；
  折叠 after-duo-folded-settings.png（窗
  678×466 含竖栏，内容避栏、页头未迁竖栏——
  竖栏迁移归并行线编辑/首页面）。
- iPhone 18 Pro（402×874）compact 基准
  after-iphone-settings.png，单列逐值不变。
- before 截图保留 settings/recycle/advanced/
  home 四张（其余 before 图在会话清理中丢失，
  after 逐页齐全）。
- verify_ios_static 全量：相关组
  B16-1b/R19-14/W18-8/SPB-1/DG56/PF61 绿；
  全量 33 红中本线相关 6 红已改判修复
  （IPAD39/SA78/SR-5/TS95/RB151/DC181/
  SZ216-Permissions/GH219/MS218），余红为
  产物缺失（无 ipa）与他线存量
  （T24-14/F29/F30/R31-3/E47/DL59/HB91/
  UR125/AV139/BS186/DB208/SI218/XC218/
  PA230/SZ216-EditorHeader），非本线引入，
  未冒充全绿。改判后未重跑全量（合流批跑）。
- 真机终判：未报。模拟器层级不冒充真机。

## 冲突面（合流取并集）

并行线 fix/duo-title-avatar-restore 同改：
MomentSettings/RecycleBin/DiagView 的 46 钮
行（本线 `46 * tier.chromeScale` vs 并行
`46 * DuoChrome.shared.chromeScale`，同意图，
合流后本线 chromeScale 改读 DuoChrome 令牌
并建议其阈值 700→600）、verify 11 段
（本线未碰）、.revyl/config.yaml image 行
（同文）。编辑页 bgSheet 600 未碰（并行线
面）。

## 未验项

回收网格有条目态、DiagLogPage/桥/图片/救援
页截图、iPad 横屏、真机终判。
