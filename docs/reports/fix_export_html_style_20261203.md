# 修复报告：导出 HTML 样式与 meta 落位（三格式对账）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/fix_export_fidelity_full_20261205.md 取代

日期：2026-12-03。触发：用户实报（附截图）——0.9.105 导出的 HTML 在
文件管理器打开后，① 标题胶囊下方多出一行 meta「08:57 · 共 518 字」，
用户点名「副标题为什么跑出来了」；② 整体样式观感有问题（正文字号/
行距/对齐/边距与编辑页观感不一致、正文呈两端对齐拉伸感）。主线追加：
同查 MD 与 PDF 两格式。基准真值 = 编辑页当前页面（原生编辑页为主、
Web 编辑页/导出为对照）。证据分级：proven = 源码逐行实证；
inferred = 机制推断未实测；本轮桥 app_offline，编辑页实证以双端源码
为准、装机复验列待验（§7）。

## 1. 编辑页真值（meta 行）

| 面 | 真值 | 出处 |
|---|---|---|
| 原生编辑页落位 | meta 在**标题胶囊内部**：胶囊 = VStack(spacing: 3){标题行; meta 行} 同一玻璃面（glassControl/Radius.titleCapsule），帧高 capsuleHeight = 66（默认档）= 标题行高 + 间距 3 + meta 行高 + 纵向留白，字号档放大时按两行行高增量同式长高 | MomentEditorHeader.swift 胶囊体与 capsuleHeight 量账 |
| 原生可见条件 | 非紧凑态恒显；紧凑（滚动）态整行不渲染（!compact 才出 Text(metaLine)），不留占位 | 同上 meta 行注记 |
| 原生形态 | 字号 10（dynFont caption2 缩放）、regular、textSecondary、单行、随胶囊宽居中；胶囊定宽 max(标题宽, meta 宽)+41，meta 参与定宽 | 同上 capsuleWidth 量账 |
| Web 编辑页落位 | `.editor-title-meta` 是 `.editor-title-capsule` 的**子节点**（与 input 同级、在胶囊内） | rust/apps/web/src/editor/title.rs:95 |
| Web 导出快照 | 克隆整个坞，meta 随胶囊克隆、落位不变；快照高度公式另把 meta 12 + gap 6 叠加在胶囊实测高之上（公式面重复计账，见 §4 注） | export.rs EXPORT_ASSETS_JS 368/402 行 |
| Web 导出兜底页眉 | meta 是胶囊**外**的兄弟行（moment-export-dock 内 pill 与 meta 并列） | export.rs doc_to_html 兜底段 681 行 |

**定因（proven）**：原生新链 ExportChrome.header 自注「与 Web 导出手工
页眉同构」——照抄的是 Web **兜底**页眉形态（meta 胶囊外兄弟行），而非
编辑页/快照真形态（meta 胶囊内）。用户在原生 App 内看到的编辑页是
meta 在胶囊里，导出物里 meta 跑到胶囊下方——与实报截图逐点吻合。

## 2. HTML 差异表（编辑页真值 vs 0.9.105 导出）

| # | 项 | 编辑页真值 | 0.9.105 导出 | 判定 |
|---|---|---|---|---|
| H1 | meta 落位 | 胶囊内、标题下 3pt | 胶囊外兄弟行、胶囊下方 | **分叉（实报①）** |
| H2 | 胶囊高 | 66 + 字号档增量（capsuleHeight 公式） | 定值 66（仅标题、meta 在外） | 分叉 |
| H3 | 页眉总高 | 坞总账随胶囊高 | 定值 185px（含胶囊外 meta 的重复计账） | 分叉 |
| H4 | 正文字号 | 16pt 经 FontHub 档位缩放（Marks.dynFont(16)） | --font-body 同点量得 | 一致 |
| H5 | 正文行距 | lineHeightMultiple 1.75 × 字体自然行高（≈1.193）→ 等效 CSS ≈2.09（Marks.withRhythm） | CSS line-height:1.75（乘字号）→ 每行紧约 16% | **分叉（实报②行距）** |
| H6 | 标题行距 | H1 1.2 / 余 1.28（同为 × 自然行高） | 一律 CSS 1.28（H1 倍数亦误） | 分叉 |
| H7 | 引用/提示/代码行距 | 1.6 / 1.65 / 1.6（× 自然行高） | 引用无行距声明（继承正文 1.75）、提示同、代码 CSS 1.6 | 分叉 |
| H8 | 段距 | 块栈 spacing 6 + 文本行内距 2+2 ≈ 10pt（Web 编辑页 p 下距 .65em ≈ 10.4px 同量级） | `.note-paragraph` **零 CSS 规则**、段落块 margin 0 全贴死 | **分叉（实报②主因）** |
| H9 | 列表边距 | Web editor.css：ul/ol margin .4em 0、padding-left 1.2em/1.4em、li padding 2px 0 | 无 ul/ol/li 任何规则 → 浏览器默认（margin 1em、padding-left 40px） | 分叉 |
| H10 | 装饰分割线段距 | 块行（同块栈节奏） | 无 margin | 分叉（轻微） |
| H11 | 正文字重 | 两档：常规档；系统「粗体文本」开启时经 FontFactory.effectiveWeight 直取粗体档 | CSS 未钉字重 → 打开端恒 400 | 条件性分叉（粗体开启时） |
| H12 | 左右边距 | 内容横向 padding 16pt | shell padding 16px（同值） | 一致 |
| H13 | 文本对齐 | 左对齐（natural）；全链无 justify（grep 零命中，双端同） | 同左对齐、无 justify | 一致——「两端对齐拉伸感」定性见 §4 |
| H14 | 标题字号/字距 | fieldFont（14 缩放、粗体、-0.2 字距、居中） | --font-title 同点量得、letter-spacing -.2px、居中 | 一致 |

## 3. PDF 差异表（与 HTML 分开记账）

PDF = PdfMaker 对同一份 ExportHtml.document 的打印面（WKWebView
612×792pt 帧 + createPDF）。HTML 面的 H1–H14 修复全部自动流入 PDF，
以下为 PDF 特有面：

| # | 项 | 现状 | 判定 |
|---|---|---|---|
| P1 | meta/排版 | 随 HTML 同文档 | 本批修复同覆盖（§5） |
| P2 | 页几何 | 帧定值 612×792（US Letter 纵向）；CSS `@page{margin:16mm}` 不被 WKWebView createPDF 采纳（inferred：createPDF 按帧分页、无 @page 消费面），页面边距实际由 shell 打印面 padding 决定 | 结构差异、登记 |
| P3 | 打印面边距 | @media print 把 shell padding 归零 → 正文可贴页缘（若打印媒体生效） | **分叉（本批改：打印面 padding 24px 44px 40px）** |
| P4 | 分页断点 | 仅页眉 break-inside:avoid；卡片/媒体/提示块可跨页劈开 | **分叉（本批改：.note-media/.note-callout/.note-link-card/.attachment-card/.img-text-card/.img-text-row 补 break-inside:avoid）** |
| P5 | 背景呈现 | .export-bg 为 position:fixed → 打印面逐页重复（全篇每页带背景图+面纱） | 与 HTML 视口底图语义等价、登记不改 |
| P6 | 缩放面 | 文档按 612pt 宽排版（手机面 393pt），字号 px 定值不随页宽缩放 → PDF 内相对字号小于手机观感 | 打印面必然、登记 |

## 4. MD 差异表

| # | 项 | Web MD 口径 | 原生 MD | 判定 |
|---|---|---|---|---|
| M1 | 标题 | `# 标题`（转义同规、空标题不出） | 同 | 一致 |
| M2 | meta | 无（memo_to_markdown 只出标题+块） | 无 | 一致——MD 无 meta 属格式形态、双端同式，非缺失；探针补 md_meta_absent_by_design 锁定防误补 |
| M3 | 正文结构 | 块间 \n\n、层级直出、列表 start/嵌套 | 同（整链重写已同构） | 一致 |

注（Web 侧登记、不在本批）：Web 快照高度公式把 meta 在胶囊实测高之外
再加 6+12，Web 导出页眉比其编辑页真高多约 18px 死白——Web 线如后续
动导出壳可顺手对账，原生侧按编辑页真值走（本批 --header-h 总账不含
该重复计账）。

**「两端对齐拉伸感」定性（proven 部分 + inferred 部分）**：导出与编辑页
均无 justify（双端 grep 零命中）；CJK 逐字断行本就每行抵边，观感上的
「拉伸/整墙感」由 H8 段距为零（段落边界消失、全篇成一面墙）与 H5 行距
偏紧（行间呼吸感低于编辑页）叠加造成——两项均为 proven 分叉，修复后
该观感应随之消退；若装机复验仍存，再按打开端（文件管理器 WebView 的
默认样式）方向另行归因。

## 5. 根治落码（分支 fix/export-html-style）

- **MomentExportChrome.swift**：meta 移入胶囊（pill 内 h1 之下），页眉
  高改 `height:var(--header-h)`；文件头注记改判落位依据。
- **MomentExportStyles.swift**：
  - 新增变量（全经编辑页同源单点量得、零写死）：--line-body/--line-h1/
    --line-h/--line-quote/--line-callout/--line-code（= withRhythm 倍数 ×
    UIFont.lineHeight/pointSize）、--font-weight-body（FontHub.legibility
    → 400/700）、--pill-h/--header-h（capsuleHeight 同式：66 + 两行增量；
    页眉总账 101 + 胶囊高）。
  - CSS：body/.editor-body 行距改 var(--line-body)、body 钉
    font-weight:var(--font-weight-body)；标题行距分 H1/余两档变量；
    blockquote/.note-callout/pre 行距入变量；胶囊改纵向 flex
    （column/gap 3px/高 var(--pill-h)）；页眉高两处（常态+打印）
    改 var(--header-h)；新增 .note-paragraph{margin:0 0 .65em}、
    ul/ol/li 规则（Web editor.css 同值）、.note-decorative-divider
    补 margin-bottom .65em；打印面 shell padding 改 24px 44px 40px +
    卡片类 break-inside:avoid（P3/P4）。
- **MomentBridgeExportProbe.swift**：新增 5 检查——html_meta_inside_pill
  （结构判据：胶囊开标签与 meta 间只许标题元素、无 </div>）、
  html_line_body（钉入值与当场量得等效值差 <0.01）、html_para_margin、
  html_weight_body_var、md_meta_absent_by_design。探针总检查数 46 → 51。
- **verify_ios.sh**：EX217 新增 15（meta 入胶囊 + 185 定值退场）、16
  （排版变量/规则在位 + line-height:1.75 名义值禁现 + 探针四点在位）。

## 6. 验证账（本机侧）

- EX217 全块（自 verify_ios.sh 抽出原样实跑）：**OK**（1..16 全过）。
- 负对照：改前（cd01871d）Chrome/Styles 喂新锁 → 恰红 16 项
  （EX217-15 ×2 + EX217-16 ×14），零误伤其他子项。
- 探针 metaInsidePill 判据逻辑仿真：新形态 True / 旧形态 False。
- 体量：Styles 256 行 / Chrome 100 行 / Probe 417 行，均在 SZ216 内。
- 未做（交线 1 在 tree/装机面完成，见 §7）：Swift 真类型检（tree）、
  verify 全量、装机 export_probe 实跑（51 项）。

## 7. 交接（线 1 合流 0.9.106）

- 分支：`fix/export-html-style`，基点 = 线 1 尖端 `cd01871d`
  （fix/export-probe-neg-scope），本批提交在其上叠加；线 1 合流时
  先入本分支再组版，或 rebase 至其新尖端后合入（改动面仅
  MomentExportChrome/MomentExportStyles/MomentBridgeExportProbe/
  verify_ios.sh 四文件，与线 1 的 Probe/verify 改动同文件不同段，
  冲突面小）。
- 组版后待验：装机 export_probe 应 51/51；用户实报复验项——同篇
  （带背景图、长文）导出 HTML 在文件管理器打开：meta 在胶囊内、
  段落有呼吸、行距与编辑页观感一致；PDF 同篇抽查分页与边距（P3/P4
  打印媒体是否被 createPDF 采纳以此为终判，若未采纳需另立
  PdfMaker 侧方案）。
