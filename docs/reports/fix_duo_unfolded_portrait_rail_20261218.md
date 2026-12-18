# Duo 展开竖屏页眉入状态栏侧边栏（2026-12-18）

状态：证据 · 模拟器层（严格 iOS 27 Duo 模拟器），Duo 按模拟器+代码层终判（用户 2026-12-17 裁定），无真机终判项。

用户裁定（2026-12-18 14:04）：「Duo展开态竖屏下页眉和横屏一样放到状态栏区的侧边栏里」。

## 现状定因（代码+量测实证）

- 形态单点 `DuoChrome.homeForm`（MomentDuoRail.swift）：Duo 认领靠 trailing 安全区 ≥60（`hasRail`）。
- Duo 展开竖 669×951：系统状态栏横置于顶，trailing 安全区为 0（景量测 mw=669=winW），`hasRail` 不触发 → 落 inline（页眉原地布局、搜索原地展开），与裁定不符。展开横 951 trailing 约 84、折叠 466 trailing 约 80，均 duoRail。
- 量测账（CI 50237213138，home-grid-cols 景审计带四边安全区）：（待回填）

## 修复机制

- 判定单点新增 `duoUnfoldedPortrait` 几何签名认领：竖屏、宽 600–767、高 ≤1024、顶安全区 ≥40、trailing <60。iPhone 竖宽恒 <600；iPad 全屏竖宽恒 ≥768； iPad 分屏/台前窗高恒 ≥1024 且顶安全区为 iPad 档 24，三条件同立才认领。`homeForm` 在手机横屏守卫之后认领入 duoRail（灵动岛侧安全区误认守卫不变，SELFVERIFY-LANDSCAPE 景复绿）。
- 竖栏几何令牌单点（DuoChrome）：`railColumnWidth/railTopPad/railTrailingPad/railOffsetX/railContentReserve` 三形态同消费。系统竖栏逐值不变（列宽=安全区宽、offset 对齐簇中心线、顶距 188）；应用竖栏（手机横屏/Duo 展开竖）列宽 56×缩放、右距 20；展开竖顶距认 chromeTopPad（安全区已排除状态栏高、钮列与标题坞顶同线）。消费方（首页 railBody/编辑 railHeaderOverlay/网格预留）零形态散算，旧 `barTrailing` 几何散写清零。
- 网格联动：竖栏形态顶占位 20（页眉不在顶部占位）、右预留认 `railContentReserve`（展开竖 = 56×1.18+20+14 ≈ 100.1，卡面不钻栏下）；列数仍按窗宽公式三列，卡宽实测（待回填）。
- 搜索走贴键盘胶囊分流（`searchUsesKeyboardCapsule` 随形态自动切换）；编辑页返回/更多入栏、标题坞居中原布局不变（用户 2026-12-09 裁定）。
- Diag：DUO chrome 行带 `duoP=/form=` 分面，展开竖认领可由日志逐行判读。

## 验证（严格 27 Duo 模拟器，定向轮）

- home-grid-cols 景形态期望入断言：展开竖 form=duoRail、展开横 duoRail、折叠 duoRail、iPad 竖/横 inline、手机横屏 phoneLandscapeRail；旧判定展开竖 inline 即红（负对照）。
- 展开竖搜索景：form=duoRail capsule=1、胶囊底距键盘顶 ≤8。
- 展开竖编辑景（selfverify-editor-duoportrait）：形态/竖栏钮位/标题坞居中三断言。
- 折叠回归：折叠搜索景 form=duoRail capsule=1 复绿；网格折叠单列不变。
- 静态锁：F30-35（签名认领单点）、F30-19c 改判令牌单点、F30-4 占位谓词改判、RD253-56 令牌消费改判、SELFVERIFY-3 不变。
- 截图：展开竖首页/编辑页/搜索胶囊（待回填路径）。

## 真机终判点

Duo 无真机，按模拟器+代码层终判（用户 2026-12-17 裁定）；日志判据 `HOME form=duoRail … rail=0` + `DUO chrome … duoP=1 form=duoRail`。
