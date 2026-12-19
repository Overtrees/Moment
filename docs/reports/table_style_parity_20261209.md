# 表格样式双端逐值对照修复（fix/table-style-parity）

状态：证据 · 分支 fix/table-style-parity，基线 main e3333e0c，未合 main；真机终判未报。
日期：2026-12-09。用户实报 Web 表格样式与 iOS 不一样。
> 结论状态：现行

## 令牌单点（双端同值）

Web `--md-table-*`（tokens.css）/ iOS `T.mdTable*`（MomentMdFace.swift）：
td 14、表头 13 粗正文色+fill-subtle、行高恒 1.75×字号、cell pad 9×12
（宽屏顶层 7×9、cell min 80）、表 min 160、cell max 288（皆 border-box
含 pad）、分隔线 1px/1pt borderSoft（--border-color）、外距 0.8em=11.2
（独立面/导出面，编辑预览归宿主节奏）、面 mdFaceBg+0.5 边+圆角 18。

## 对照发现的差异与根治

| 面 | 旧差异 | 根治 |
|---|---|---|
| 行高 | Web 继承容器（顶层 1.75/引用 1.6/callout 1.65）；iOS withRhythm 倍数乘自然行高（等效 ≈2.09，每行高约 4pt） | 双端恒 1.75×字号；iOS `MdRender.attributed(lineHeightFactor:)` 以 minimumLineHeight 兑现（高内容仍撑行盒），空 cell minHeight 兑现 strut |
| 横滚 | Web 裸 table overflow-x 只压窄列换行永不滚（探针实测宽表高 158 vs 自然 86）；iOS 面随内容滚、右缘出屏 | Web 渲染注入 `.md-table-wrap` 面框定框横滚、table 自然宽； iOS 面移 ScrollView 外 + WidthCappedLayout 收窄封顶（同 Code 支） |
| 分隔线 | iOS 系统 Divider 深线；Web 1px --border-color 淡线 | iOS 1pt borderSoft（MdTableSeparator），末行无线双端同 |
| cell 盒 | Web max288/min80 含 pad； iOS frame 在 pad 内侧总宽 312/98 | iOS frame 移 padding 外侧，border-box 同盒 |
| 宽屏作用域 | Web 后代选择器误伤引用/callout 内嵌表（7×9/min80），iOS 仅顶层； iOS 宽屏表 min 仍 160，Web spread min 0 | Web 选择器收顶层 wrap 直属； iOS wideTop 表 min 归零 |
| 列对齐 | iOS frame 对齐不达文本（列宽>内容时右列未右对齐，模拟器实测） | 段落样式 alignment 兑现，同 Web text-align |
| 字阶档 | iOS 表格字体 .body 缩放档，导出 subheadline；表头公式重建 12 缩水 | 归 subheadline 同导出档；重建同 13 令牌 |
| 导出壳 | Web fallback 无分隔线/td 继承 16/min160 缺； iOS HTML margin .75em、无 min160/vertical-align/overflow-wrap、行高继承 body ≈2.09、注释陈旧（th12/muted/半径12） | 两壳同引 --md-table-* 值、面移 wrap、补齐全部几何 |

保留的平台差：Web 面 backdrop blur（iOS MdFace 全族无 blur，同族口径）、
Web tbody :active fill-hover 触摸反馈（iOS 点按回编辑态）、桌面滚动条。
PDF 自绘无 MD 表格支（既有缺口，非本线范围）。

## 验证

- probe_md_style_fusion 扩展表格逐值断言（浅/深+宽屏）：行高几何
  th 41.75/td 43.5/末行 42.5、pad/分隔/末行无线/max288/min160/外距
  11.2/列对齐/宽表盒内横滚（scrollW 656>clientW 359、高 86.3）/
  宽屏顶层 7×9 min80、嵌套保持 9×12、顶层 min 归零。ALL PASS。
- verify_rustweb §97 双端令牌锁（令牌值/消费面/导出两壳/旧形态负对照）。
- cargo check -p moment-web 过（60 既有 warning）。
- Revyl 云构建两轮（2m21/2m15）成功；模拟器种子篇《周末小旅行计划》
  表格浅/深截图：右对齐 320/450/300/1070 右缘齐 pad、分隔淡线、
  行高 ≈43.5。截图 ~/workspace/your_files/table-style-parity/
  （web-light/dark/wide、ios-light/dark）。
- MomentMdBlockViews.swift 998 行（上限 1000 内）。
- 全量合批与 CI 待合流；真机终判未报，不得记真机通过。
