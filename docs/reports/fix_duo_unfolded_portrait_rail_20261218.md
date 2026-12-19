# Duo 展开竖屏页眉入状态栏侧边栏（2026-12-18）

状态：证据 · 模拟器层（严格 iOS 27 Duo 模拟器），Duo 按模拟器+代码层终判（用户 2026-12-17 裁定），无真机终判项。
> 结论状态：现行

用户裁定（2026-12-18 14:04）：「Duo展开态竖屏下页眉和横屏一样放到状态栏区的侧边栏里」。

## 现状定因（代码+量测实证）

- 形态单点 `DuoChrome.homeForm`（MomentDuoRail.swift）：Duo 认领靠 trailing 安全区 ≥60（`hasRail`）。
- Duo 展开竖 669×951：系统状态栏横置于顶，trailing 安全区为 0（景量测 mw=669=winW），`hasRail` 不触发 → 落 inline（页眉原地布局、搜索原地展开），与裁定不符。展开横 951 trailing 约 84、折叠 466 trailing 约 80，均 duoRail。
- 量测账（CI 50237213138，home-grid-cols 景审计带四边安全区）：展开竖 `w=669 h=951 mw=669 form=inline safeT=82 safeB=34 safeL=0 safeR=0`；折叠 `w=466 h=678 mw=382 form=duoRail safeT=0 safeR=84`；展开横 `w=951 h=669 mw=867 form=duoRail safeT=0 safeR=84`。展开竖顶安全区 82 为状态栏区高（状态簇横置右上），是签名认领的判别项；iPad 竖/横顶安全区实测 32（CI 50241293524），与展开竖 82 分档明确。

## 修复机制

- 判定单点新增 `duoUnfoldedPortrait` 几何签名认领：竖屏、宽 600–767、高 ≤1024、顶安全区 ≥40、trailing <60。iPhone 竖宽恒 <600；iPad 全屏竖宽恒 ≥768； iPad 分屏/台前窗高恒 ≥1024 且顶安全区为 iPad 档 24，三条件同立才认领。`homeForm` 在手机横屏守卫之后认领入 duoRail（灵动岛侧安全区误认守卫不变，SELFVERIFY-LANDSCAPE 景复绿）。
- 竖栏几何令牌单点（DuoChrome）：`railColumnWidth/railTopPad/railTrailingPad/railOffsetX/railContentReserve` 三形态同消费。系统竖栏逐值不变（列宽=安全区宽、offset 对齐簇中心线、顶距 188）；应用竖栏（手机横屏/Duo 展开竖）列宽 56×缩放、右距 20；展开竖顶距认 chromeTopPad（安全区已排除状态栏高、钮列与标题坞顶同线）。消费方（首页 railBody/编辑 railHeaderOverlay/网格预留）零形态散算，旧 `barTrailing` 几何散写清零。
- 网格联动：竖栏形态顶占位 20（页眉不在顶部占位）、右预留认 `railContentReserve`（展开竖 = 56×1.18+20+14 ≈ 100.1）；列数仍按窗宽公式三列。卡宽像素实测（CI 50245273417 截图行扫描）：三列卡宽 171.4pt、卡右缘 568.3pt，栏列左界 582.9pt、净空 14.6pt，卡面不钻栏下；修复前卡宽 196.7pt（线 U 账），竖栏预留后 −12.9%。
- 搜索走贴键盘胶囊分流（`searchUsesKeyboardCapsule` 随形态自动切换）；编辑页返回/更多入栏、标题坞居中原布局不变（用户 2026-12-09 裁定）。
- Diag：DUO chrome 行带 `duoP=/form=` 分面，展开竖认领可由日志逐行判读。

## 验证（严格 27 Duo 模拟器，定向轮）

- Duo 定向轮 CI 50245273417 success：展开竖 `form=duoRail expectForm=duoRail cols=3`；搜索景 `capsule=1 gapToKb=0`；编辑景三断言全 PASS（返回钮帧 588,98,54×54、更多钮帧 588,166,54×54，钮心距右缘 54=20+28×1.18、顶距 98=82+16；标题坞中心 334≈窗心 334.5）；折叠 `form=duoRail cols=3 mw=382` 回归不变；展开横 `form=duoRail cols=4` 不变。
- iPad 定向轮 CI 50241293524 success：竖/横 `form=inline expectForm=inline safeT=32`，签名判别负对照成立。
- 手机横屏守卫景 selfverify-editor-landscape：`form=phoneLandscapeRail barTrailing=62 hasRail=1` PASS landscape-form（灵动岛侧安全区 62 不误认 Duo，SELFVERIFY-3 不回退）。景像素扫描两处基础设施假红已根治：pillow 安装改稳健式（PEP 668）；返回钮扫描改认景内实测帧+墨像素判别（固定框在横屏双侧安全区 62 下落空、玻璃面色距判别实测 0.107 不可达，墨像素实测 0.060/空区 0.000），本地正/负/错区三对照验过。
- 负对照：修复前量测轮展开竖 `form=inline`（CI 50237213138 审计行）；修复后景形态期望断言在旧判定下即红（expectForm=duoRail ≠ form=inline）。
- 静态锁：F30-35（签名认领单点）、F30-19c 改判令牌单点、F30-4 占位谓词改判、RD253-56 令牌消费改判、SELFVERIFY-3 不变；本地 verify_ios_select 30/253 绿。
- 截图：`~/workspace/your_files/duo-unfolded-rail-20261218/`（展开竖首页网格、编辑页、搜索胶囊、折叠首页、展开横首页）。

## 真机终判点

Duo 无真机，按模拟器+代码层终判（用户 2026-12-17 裁定）；日志判据 `HOME form=duoRail … rail=0` + `DUO chrome … duoP=1 form=duoRail`。
