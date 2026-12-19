# MD 样式融合 iOS 落地（任务39）


状态：证据 · 任务39 iOS 落地，第六合流合入 main；真机终判未报。
日期：2026-12-09。基线 209a7e6d（任务38 方案），分支 fix/md-style-fusion-ios。
用户裁定：块面圆角 18、引用去左条；其余按方案默认（块公式极淡面、标题 26/21/18）。
> 结论状态：现行

## P0 令牌（MomentMdFace.swift，T.mdFace*）

新文件入构建名单全遍 + 自有 primary 遍 + 链接清单（mdface.o），
构建遍数 204→205，B16-1b 普查锚同步。Web --md-face-* 同值表：

| 令牌 | 值 |
|---|---|
| mdFaceRadius / Inline / Highlight / Chip | 18 / 8 / 6 / 999 |
| mdFaceBg | rgba(255,255,255,.84) / rgba(32,32,36,.84) |
| mdFaceBgNested | 同上 .92 |
| mdFaceCodeBg | 玻璃面⊕fill-subtle 合成：rgba(246,246,246,.845) / rgba(42,42,46,.846) |
| mdFaceMathBg | 同 mdFaceBg 色 .45 |
| mdFaceBorder | rgba(0,0,0,.16) / rgba(255,255,255,.16)，0.5px |
| mdFaceQuoteSize / QuoteTextX | 15 / 17 |
| mdFaceHeadingSize | 26/21/18/17/13/11 |
| mdFaceCalloutBg | 语义色浅 7–9% / 深 16–18%（与 Web --md-callout-*-bg 逐值） |
| mdFaceInlineCodeBg | fill-subtle rgba(0,0,0,.03)/rgba(255,255,255,.04) |
| mdFaceHighlight | rgba(255,204,0,.30) / .35 |
| mdFaceTagBg | rgba(0,122,255,.10)，字 glassLabelAccent |
| mdFaceLinkUnderline | linkBlue .35 |

退役：Radius.quote(10)/Radius.block(12)、quoteBar、实灰 codeBg、
callout 实色面、H1 下划线（预览/编辑行/游程面饰/导出四面）。

## P1 块面五项

- 引用：玻璃面+0.5 边+圆角18、正文色 15px、左上角引号标
  （accent 色，落左内距带、文位 17 不变）、嵌套面色递进 .92。
  预览 MdBlockView / 编辑行 BlockRow / 游程面饰 RunDecor /
  PDF 自绘 / HTML 导出（::before 引号）五面同令牌。
- 代码块：mdFaceCodeBg 玻璃合成面、圆角18、0.5 边、右上角
  语言 chip（muted 字+玻璃罩+999，预览面；真型代码块无 lang
  字段不显）。横滚渐隐边缘未做（见遗留）。
- callout：去描边留语义淡面、图标入 24px 玻璃 chip 圆
  （预览/编辑行 MdCalloutIconChip 单点、游程缘饰 UIKit 同值
  复刻，标题带高随 chip 改 24 派生）、标题 15 粗保留。
- 标题：去 H1 下划线、梯 26/21/18（Marks.headingPointSize
  转调令牌、双栏 clamp 等比、斜杠图标 /26、预览段前距按
  1.1em 重算 22.6/17.1/13.8、骨架涂装同梯）。
- 表格：整表玻璃面圆角18、表头 13 粗正文色+fill-subtle 底、
  行分隔 borderSoft 保留。

## P2 行内四项 + 公式面

- 行内代码：fill-subtle 底、去描边、0.88em（圆角 8 属性串
  无通道、导出 CSS 兑现，登记近似同旧口径）。
- 高亮：浅30%/深35%（圆角 6 导出兑现）；导出 mark 去 700
  与预览零字重对齐。
- 标签：玻璃 chip 底 fill-accent-10 + glassLabelAccent 字
  （HashtagTagPaint 单点，编辑/预览同涂；已有异值背景不
  覆写、清旧只清 chip 值不误伤高亮）。注：HT236「正文蓝字
  无胶囊」裁定被本方案默认（标签 chip 化）取代，底色走
  TextKit 原生 backgroundColor 对齐、圆角 999 导出兑现。
- 链接：accent 保留、下划线淡色 .35（0.08em 线厚无属性
  通道、导出 CSS 兑现）。
- 块公式：极淡玻璃面 .45+0.5 边+圆角18、内距 12/14、面随
  内容收宽居中、超宽横滚；导出 .math-display 同值。编辑态
  游程面饰与 PDF 自绘面随 2026-12-09 裁定补齐同令牌
  （block_formula_mdface_20261209.md）。

## 编辑面零跳变

面饰（RunDecor）与预览同令牌同几何：引用文位 17、面圆角
18、callout 标题带 24 chip 派生、标题梯同源、骨架引用
15px。待办/分隔线/列表未动，卡块冻结未触。

## 导出壳

HTML：--md-face-* 变量钉入、blockquote 引号 ::before、
callout 去边、pre/code/mark/tag/table/math/h1 规则同值，
字号全变量（--font-quote 15/--font-callout 14 分流）。
PDF 自绘：PdfDrawTheme 改 mdFace 字段，引用面+引号标、
callout 去边标题正文色、代码 0.5 边，圆角统一 18。
PDF callout 图标 chip 未绘（自绘面此前无图标，见遗留）。

## 验证

- 静态锁：改判 J1-5/J20-8/J20-9/J20-10/R21-9/S23-3/R31-9/
  DM45/DT46-7/SL166/DC181/EX217 及遍数锚（204→205，
  MS218 总遍 206→207），新增 MD39-1..7 融合锁（含旧形态
  零残留负对照）。
- Revyl 模拟器：云构建 0.9.132-mdstyle-ios2 成功（全量 Swift
  编译过，含新文件 MomentMdFace.swift；首轮构建抓出导出 CSS
  引号转义一处已修）。截图对照（~/workspace/your_files/
  mdstyle-ios/）：06 标题梯无下划线/行内四项/引用引号标+
  嵌套递进/代码语言 chip/表格玻璃面；08 callout 图标 chip+
  语义淡面去描边（note/warning）、公式极淡面居中、表头
  fill-subtle。截图实测修两处：语言 chip 压代码尾字（预留
  尾距 56）、表头底胶囊化（强制直角 Rectangle）。
- 真机终判未报，不得记真机通过。

## 遗留

- 代码横滚渐隐边缘提示未做（overlay 渐变与半透面色差
  冲突，待 Web 同步口径）。
- PDF callout 图标 chip 自绘未补。
- 行内面圆角（代码8/高亮6/标签999）属性串无通道，
  iOS 正文面为直角底色、导出 CSS 为圆角——登记近似。
