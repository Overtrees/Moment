# 线 AH：Duo 展开竖设置双列 + 联系行上下叠（2026-12-19）

> 状态：证据层线报告 · 适用端 iOS+Web · 最近核对 2026-12-19
> 结论状态：现行

## 范围

用户 2026-12-18 18:28 提出 Duo 展开竖设置页也应双列；
线 AD 量测后双列下限取 290（联系行横排需宽
287.7pt），展开竖列宽约 261 而回退单列，与裁定
出入。用户 2026-12-19 09:09 裁定 B：展开竖双列、
联系行改上下叠（标签在上、邮箱在下）、邮箱完整
显示。本线双端同改并复验双列下限。

## 定因与量测

- 旧下限 290 来源：联系行横排需宽 = 标签 82.0 +
  邮箱 159.7 + 卡垫 38 + 间隙 8 = 287.7pt（线 AD
  实测，260 档邮箱截断为 overcanopies@gm…）。
- 上下叠后行需宽 = max（标签， 邮箱）+ 卡垫
  = 159.7 + 41.6（卡垫上限档 2×16×1.3）
  = 201.3pt，下限取 202。
- Duo 展开竖可用宽 550（窗宽 669 − 竖栏补差 71
  − 双侧内距 48），双列列宽 (550−28)/2 = 261
  ≥ 202，邮箱完整；折叠可用宽 334 < 2×202+28，
  保持单列；手机竖屏单列不变。

## 修复

- iOS `MomentSubpageLayout.swift`：`minColumnWidth`
  290→202（注释改记上下叠推导，旧横排下限退役）；
  新增形态令牌 `settingsContactStacked`
  （与 `settingsTwoColumn` 同决策同源）；SUBPAGE
  决策行增 `stack=` 字段（src=subpage）。
- iOS `MomentSettings.swift`：联系行抽 `contactRow`
  单点——双列时上下叠（VStack 纵距 6，同 SetRow
  标题→meta 盒距 M1），单列横排逐值不变；新增
  L1 决策行 `SETTINGS contact form=… emailW=…
  avail=… trunc=… twoCol=… src=settings`（内在宽
  经 FontFactory 字体单点量测，可用宽认列宽令牌
  派生）。
- Web `panels.css`：容器阈值 608/600/596 →
  432/424/420（2×202+槽距 28/20/16，与 iOS
  同值单源）；双列时 `.about-contact` 上下叠
  （纵距 6px、邮箱 nowrap）。`settings.rs`
  联系行加 `about-contact` 类。
- 断言：新增 `scripts/contact_stack_scan.py`
  像素锁（双列跨在位、邮箱带与标签带纵向分离、
  左缘对齐 Δ≤3pt、邮箱墨宽 ∈[140,185]pt、
  右缘距卡缘 ≥8pt）；CI Duo 展开竖步接像素锁 +
  Diag 双 grep（SUBPAGE twoCol=1 stack=1、
  SETTINGS contact form=stacked trunc=0）；
  `settings_twocol_scan.py` 展开竖期望 1→2；
  静态锁 SPB-1/F30-38 与 verify_rustweb 阈值
  锁同步改判 202；Web 探针 `probe_subpage_rail`
  增 669/500 两档双列+上下叠断言与手机竖屏
  横排对照。

## 验证账

- 本地：iOS 静态 STATIC ALL PASS（SPB-1、
  F30-38 新锁过）；verify_rustweb ALL PASS；
  Web 探针 ALL PASS（669 档列宽 300.5、邮箱
  内在宽 156.6 = 渲染宽 156.6、上下叠纵距 6；
  500 档列宽 216 双列上下叠；402 档单列横排
  不变）。
- 负对照：旧 CSS 下探针 669 上下叠红、500 双列
  红；像素锁对线 AD 单列图红（no-two-col）、对
  展开横横排图红（合并带墨宽 302.3 > 185）；
  CI 内折叠图负对照 CONTACT-STACK NEG PASS。
- CI：分支 push 轮 50424846033 success（build+
  消费景）；Duo 定向轮 50428252126 success
  （build/matrix/scenes 全绿）：TWOCOL 展开竖
  cols=2 widths=[260.0, 260.0] inkMarginMin=
  20.3；CONTACT-STACK PASS colW=260.0 sep=13.0
  align=0.0 mailW=159.7 marginR=81.3；Diag 双
  grep 过。折叠 cols=1、展开横 cols=2
  widths=[340.7, 329.3] 不回归。
- 合入：f9209e6d 经 merge 59c31d1d 入 main；
  同景图（修复前单列/修复后双列上下叠/Web
  669 档）在 `~/workspace/your_files/
  duo-2col-20261219/`。

## 证据层级与遗留

- 以上为 CI/模拟器（严格 27.2 Duo 景）与 Web
  夹具层证据；Duo 按模拟器+代码层终判口径
  （用户 2026-12-17 裁定），不列真机终判项。
- 真机可复核点（下版包）：手机横屏设置双列
  联系行上下叠目视、日志 `SETTINGS contact
  form=stacked trunc=0`。
- 邮箱文本在 iOS 呈系统链接蓝（SwiftUI
  LocalizedStringKey 邮箱自动链接，既有渲染、
  本线未改）。
