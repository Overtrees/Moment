# Duo 展开竖竖栏钮心对齐系统状态环中心线

> 状态：证据层线报告 · 适用端 iOS · 最近核对 2026-12-18
> 结论状态：现行

## 现象与量测

用户实报 Duo 展开竖首页/编辑页竖栏两钮看着偏左，须以系统电池信号图标做中心线。对线 Z 严格 27.2 模拟器截图（2007×2853，3x）像素量测：

- 系统状态环字形（环弧+WiFi+点簇）圆拟合环心：展开竖 621.33pt（距右缘 47.67）、折叠 418.16pt（47.84）、展开横 903.00pt（48.00）。三形态环心距右缘一致 ≈48pt——系统图标中心线同源同值。
- 展开竖钮心 615.67–615.83pt（距右缘 53.2），偏环心 5.5pt，与用户感知一致。
- 折叠/展开横钮心距右缘 48.17，已在中心线上（系统竖栏 offset 认 48 对齐环心），逐值不变。

定因：应用竖栏右距写死 20（`landscapeRailTrailingPad`），展开竖列宽 56×1.18=66.08，钮心 = 20+33.04 = 53.04；系统竖栏形态走 offset 对齐 48，两路中心线双源分叉。

## 修复机制

中心线令牌单点 `railCenterFromTrailing = 48`（`MomentDuoRail.swift`），三竖栏形态钮心同对齐：

- 系统竖栏：`railCenterOffsetX = barTrailing/2 − railCenterFromTrailing`（字面量 48 改认令牌，值不变）。
- 应用竖栏：`railTrailingPad = railCenterFromTrailing − railColumnWidth/2`。手机横屏 48−28=20 逐值不变；展开竖 48−33.04≈15。
- 网格右预留随右距反推：`railColumnWidth + railTrailingPad + 14`。展开竖 100.08→95.04，卡右缘右移 5pt，卡面与栏列左界间隙恒 14。
- 旧双源静态量 `landscapeRailTrailingPad`/`landscapeRailReserve` 退役删除（grep 零残留）；sim 景坐标改认令牌（`MomentSimKbScenes` 展开竖分支字面量 48 改认令牌、横屏分支认 `railTrailingPad`；`MomentSimSearchRotate` 同）。
- 编辑景 duoportrait 期望钮心改认中心线令牌（旧 20+28×缩放式退役）。
- DUO chrome Diag 行增 `railC=` 分面（中心线判读面）。

消费方（首页 railBody `MomentHomeHeader.swift`、编辑竖栏 `MomentEditorHeader.swift`、网格预留 `MomentHomeGrid.swift`）零改动，仍只读令牌。

## 验证

像素锁 `scripts/rail_center_scan.py`：环心认深色墨迹连通域圆拟合，钮心认右栏带赤道行段量测，断言 |钮心−环心|≤1pt；展开竖首页另锁卡面净空 ≥8pt。认像素不认令牌自证。

- 负对照（修复前线 Z 真图）：展开竖首页 Δ=5.50 FAIL、编辑页 Δ=5.67 FAIL；`--expect-from-right 53` 对旧图 PASS（判别力双向成立）。静态锁 F30-36 变异（右距回写死）判红、恢复判绿。
- CI 消费方景轮 50260592349（targets=duo）success：
  - 折叠 Δ=0.17 PASS；展开横 Δ=0.17 PASS（系统形态回归）。
  - 展开竖首页钮心 620.83pt、Δ=0.50 PASS；卡右缘 573.67pt（修复前 568.67）、净空 14.00 PASS。
  - 展开竖编辑页 Δ=0.50 PASS；负对照 `--expect-from-right 53` 得 buttonsFromRight=[48.17, 48.17] FAIL → NEG PASS。
  - DUO-UNFOLDED-EDITOR 3/3、GRID-COLS 三形态、搜索胶囊 FORM/KBGAP 全绿。
- push 核心轮 50260589188 success。静态锁 F30-36 新增、RD253-56 中心线改判（字面量式退役认令牌式），本地 select 30/253 全绿。
- 与线 AA 合流后树复跑：duo 轮 50266787544 success（四形态扫描数值逐项同上，GRID-COLS 三形态 PASS，NEG PASS），push 轮 50266789448 success。合流冲突一处（DuoRail 注释区）已解；线 AA 网格景预留期望改认中心线反推（旧静态量退役连带），F30-36 覆盖面补该景。

修复前后同景图：`~/workspace/your_files/rail-center-20261218/up-{editor,home}-before-after.png`（红=环心、蓝=钮心；修复前蓝偏左 5.5pt，修复后重合）。

## 边界

- 证据层级：严格 27.2 模拟器像素量测。Duo 按既定口径以模拟器+代码层终判，无真机终判项；真机日志判据 `DUO chrome … railC=48`。
- 手机横屏钮心距右缘本即 48（20+28），本次逐值不变；其状态图标在顶栏横置、中心线口径未纳入本次（用户点名面为 Duo 展开竖），如需同口径对齐顶栏图标另行量测裁定。
- 残余 Δ=0.50pt 为环心实测 47.67 与令牌 48 的差（模拟器字形渲染），在 1pt 容差内；令牌取三形态量测众数 48。
