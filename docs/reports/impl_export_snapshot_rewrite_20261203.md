# 落码报告：原生导出三格式整链重写（对齐 Web 快照复刻）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

日期：2026-12-03。裁定：用户 2026-12-03——整链重写、彻底全面重构根治，
不修补；旧 ExportGen 整链退役删除（grep 零残留、不留兼容层）；渲染语义
尽量与编辑页同源（令牌、卡面构成、背景合成口径共用单点）。排查依据：
docs/reports/audit_export_fidelity_20261203.md。基准：同仓 Web 导出
rust/apps/web/src/editor/export.rs 的快照复刻语义（原生无实时 DOM，
落点 = 模型渲染 + 全部派生走编辑页同源单点，行为等价）。

## 1. 全域普查（消费面登记，逐个核查）

| # | 入口/消费面 | 位置 | 与旧链关系 | 本批处置 |
|---|---|---|---|---|
| C1 | 编辑页导出面板三格式行 | MomentEditorViewPanels.swift exportPanel | 唯一单篇导出 UI 入口：MD/HTML → EditorModel.exportFile(format:)；PDF → EditorModel.exportPDF；产物经 shareExported → ui.shareURL → ShareSheet | 入口签名不变、内部整链换新 |
| C2 | EditorModel.exportFile / exportPDF / exportBaseName | MomentEditorModelDragExport.swift | 旧链调用点：只传 title + blocks 给 ExportGen | 改写为新链入口（上下文全量构建） |
| C3 | ExportGen + PdfMaker | MomentExport.swift（297 行） | 旧生成器本体 | 整文件退役删除（见 §2） |
| C4 | EditorModel.pdfMaker 持有位 | MomentEditorModel.swift:963 | PdfMaker 实例持有 | 保留（类型迁新文件、行为不变） |
| C5 | 桥工具/场景 | MomentBridgeProtocol.toolNames（41 件）/ BridgeScenarioRegistry / UITest 场景表 | 无任何导出工具/场景（grep 零命中）——红线第 9 条检测路缺口 | 新增桥工具 export_probe（read 级）补检测路 |
| C6 | 首页/列表页单篇导出入口 | MomentHome*.swift / MomentLibrary*.swift | 无（grep 零命中）——单篇导出只有编辑页一条路 | 登记在册、无动作 |
| C7 | 备份导出（相邻面） | MomentLibraryBackup.exportZip（FFI exportBackup）；MomentBridgeWriteSupport 快照同路 | ZIP 数据备份、非笔记渲染导出，不经 ExportGen | 不在改判范围、登记防误伤 |
| C8 | 分享载体 | MomentApp.swift ShareSheet | 通用 URL 分享，导出为其一消费方 | 不动 |

## 2. 退役清单（grep 零残留为据）

- ExportGen 全体删除：markdown / html / mdBlock / htmlBlock / mdRuns /
  htmlRuns / esc，含其 attachment:// 输出、一行硬编码 CSS、标题层级 +1。
- MomentExport.swift 整文件删除；PdfMaker 迁 MomentExportPdf.swift
  （行为不变、两条失败原因 Diag 行保留，AU54-4 取段随迁改指）。
- EditorModel 旧 exportFile/exportPDF/exportBaseName 实现整段替换
  （签名保持——同一入口的新实现，非兼容层）。
- verify 旧锁改判留账：GS96-1/GS96-2（B2 落位锁指向 MomentExport.swift
  与 ExportGen）改指新链落位判据；计数锁 TS95 随文件数 160 → 164 更新。

## 3. 设计对账（Web 语义清单 → 原生落点）

| Web 语义（export.rs） | 原生落点 |
|---|---|
| ExportAssets：chrome 快照 + 实测高 | 模型等价：手工页眉（Web 手工页眉同式）——返回字形 / 72 头像圆 / 66 胶囊（标题 14 粗、超长 11px 档）/ meta 副行 / ••• 字形，字形 SVG 与 Web icons export_back/export_dots 逐字同源、恐龙路径读 DinoView.paths 单源 |
| effective_bg（色优先、深色压暗、默认 #DAE3F0/#000） | 背景三级派生同编辑页：图 > 色 > 默认。色走 T.memoBgUI 单点（含深色 ×0.55 压暗，与编辑页逐值同源；Web darken ×0.35 为 Web 侧口径差、登记不改）；图以 data: 内嵌作背景层 + BgVeilPolicy.veilAlpha（亮度采样复用 StatusBarPixel.imageLuminance）面纱层复刻编辑页模糊面纱的视觉语义（静态导出以面纱匀色层等价，模糊本体不可静态复刻、登记近似） |
| collect_export_files（manifest name/type + 字节 → data:） | ExportFile 表：name = library.attachmentNames、type = library.attachmentTypes、字节 = library.attachmentData；缺失走占位口径（图片「图片未能导出」/附件纯名行），Diag 记行不静默 |
| doc_to_html 块渲染（block_html 全臂） | MomentExportHtml 逐臂同构：heading 层级直出钳 1..6（S4 按两端一致落）、quote 纯文本 + br、todo 勾选形、callout note-markdown 臂、卡面（lkc-* 全字段：封面/标题/副标题/来源）、附件卡（data: 下载链 + mime · 大小）、画廊 gallery-grid 网格、图文卡/行 figcaption、video（原生独有型：url 直出 video 元素 / fileId data: 内嵌、绝不空链） |
| inlines_to_html（core 单点：b/i/u/s/code + ==高亮== → mark.moment-highlight + 链接白名单） | 行内渲染逐项同构 + 原生 runs 的 highlight 键 → 同 mark 形；sup/sub → sup/sub 元素；行内公式 $…$ 经 MathJaxEngine 出 SVG 内嵌（编辑页同引擎），失败回 .math-source 原码面（编辑器失败面同形态）；$$…$$ 块级公式同理 |
| memo_to_markdown（toSemanticMarkdown 全臂） | MomentExportMarkdown 逐臂同构：标题转义 + # 级直出、列表 start/嵌套/行内折回（list_item_md 口径）、callout 变体头 + 逐行引用、codeBlock 围栏规则、图片 data:/[图片：名] 占位、附件图 data:/非图「📎 名」、图文卡「说明：」前缀、链接卡 http(s) 门 |
| export_filename（非法字符 _、尾点/空格去、80 UTF-16 截断、空回退「笔记」） | 新链文件名同口径（旧 exportBaseName 字符集不全、无截断，随退役替换、登记改判） |
| subtitle = timeAgo · 字数（editor.meta_line 同式） | 副行取编辑页页眉 metaLine 同源值（item.ago + EditorModel.wordCount，Lang.tf editor.meta_line）——复刻对象是原生编辑页；字数口径与 Web export_char_count 的既有差登记在册、不在本批改判 |
| 双栏：快照拍平（左栏→右栏阅读序） | HTML 出真双栏容器（flow 按 columnBoundaryIndex 切、independent 按 layout 名单分栏，栏内数据序）——比 Web 拍平更贴编辑页当前页面（用户原问口径），差异登记；MD 维持数据序线性（Web MD 同） |
| lang=\"zh-CN\" 固定（Web 本体亦固定） | 改随 App 当前语言（LangStore 现行码）——原生侧修正、登记改判 |
| PDF = 同 HTML 走打印 | PdfMaker 同 HTML + createPDF（帧 612×792 不变） |

补充对账（用户 2026-12-03 追加强调五项，全部入矩阵与断言面）：

| # | 项 | Web 侧口径 | 原生落点 |
|---|---|---|---|
| U1 | 明暗模式 | 快照口径：导出时 prefers-color-scheme 定 mode，全部 CSS 变量取该模式解析值钉入 <html style>，带 data-export-theme + color-scheme meta，文档不随打开环境翻转 | 导出时取 UITraitCollection.current 的 userInterfaceStyle（编辑页当下模式）为唯一模式源；ExportTheme 按该模式解析全部令牌值钉入文档（:root 变量 + color-scheme + data-export-theme），深色导出 = 深底深字面、与编辑页当下逐值同源；断言 EX217 锁双模式各一份落值 |
| U2 | 卡片块卡面 | block_html 卡面全臂：图文卡（图满幅 + 文区）、图文行（左右对半）、画廊网格、音乐/链接卡（封面 2.4:1 + 标题粗体 + 副标题 + 来源行）、附件卡（图标/名/mime·大小/下载链）、图片 figure | 逐类同构（类名同名、构成同序），字段只读 BlockState.cardFace 等派生面；§6 矩阵逐类一行、桥探针逐类断言卡面标记在位 |
| U3 | 代码块 | 快照带编辑器代码面；fallback 为 <pre> 纯文本（编辑器本体无语法着色令牌、为等宽 + code-bg 面） | 原生编辑器代码块同为等宽 + T.codeBg 底 + Radius.block + 描边面（无语法着色层，与 Web 同定性）——导出 <pre><code> 走等宽字体栈 + codeBg 令牌底 + 12 圆角 + 内距，绝不降级段落；断言锁 pre/code 标记与 --code-bg 落值 |
| U4 | 字重两档 | 应用内字重定案两档（Web 400/700） | 导出 CSS 全文只许 font-weight 400/700（标题/卡标题/高亮取 700、余 400），禁 500/600/数值中间档；断言以正则普查导出 CSS 与生成器源码双面零中间字重 |
| U5 | 语言跟随 | Web 导出文档内文案为原文案（zh 固定小差，见 §3 lang 行） | 原生导出物内全部界面性文字走 Lang.t 当下语言：页眉 aria、图片占位、附件下载提示、图文卡空文案、画廊 aria——新增五键（export.img_failed / export.att_download / export.itc_empty / export.gallery_aria / export.header_aria）入五语包（rust/apps/web/lang/*.json 双端共用单源）；callout 标题/副行/未命名回退本已走 Lang；断言锁生成器源码零硬编码界面文案 + 五包键齐 |

再补对账（用户 2026-12-03 两项硬要求 + 斜杠全项覆盖令）：

| # | 项 | Web 侧口径 | 原生落点 |
|---|---|---|---|
| U6 | 双栏跟随 | 快照拍平为左→右阅读序单列（Web 呈现即拍平） | 导出跟随编辑页当下栏布局：双栏出真双栏容器、单栏出单栏。栏切分与编辑页同源单点——EditorViewContent 两模式（flow/independent）均以 columnBoundaryIndex 切分渲染（independent 的栏归属经 layout 名单归一为该分界），导出复用同一派生（ExportContext.columns），不另算栏归属；断言 EX217 锁双栏/单栏两形态标记 |
| U7 | 字号跟随 | Web 文字大小三档 14/16/19（--md-font-body 等变量随档切换） | 原生档位模型不同（定案：跟随系统类别或 App 自选档，经 FontHub 有效类别单点发布）——导出字号以编辑页当下实际渲染字号为真值：ExportTheme 字体变量逐项经 FontFactory.uiFont / Marks 梯度在导出当刻量得 pointSize 钉入（--font-body = dynFont(16)、--font-title = TitleTextField.fieldFont、--font-meta = dynFont(10,.caption2)、--font-h1..h3 = Marks.headingPointSize 梯度经对应 title 样式缩放、--font-quote = dynFont(14,.subheadline)、--font-code = dynFont(13,mono)），CSS 正文零写死字号；映射差异（Web 三档 ↔ 原生 FontHub 档）如实登记、以原生编辑页现行渲染为准；断言锁字体变量在位 + CSS 无字面 font-size（结构常量如 meta 10px 基准亦走变量） |

斜杠清单全项对照（SlashCmds.all 24 项 = 编辑页可插入全集；逐项入
§6 矩阵与 EX217/探针断言，编辑页能插入而导出无对应呈现即未完项）：

| act | 编辑页产出 | HTML 落点 | MD 落点 |
|---|---|---|---|
| heading1/2/3 | heading 块 level 1/2/3 | h1/h2/h3 直出（.note-heading） | #/##/### 直出 |
| paragraph | paragraph 块 | .note-paragraph 行内渲染 | 正文（行内折回） |
| quote | quote 块 | blockquote（纯文本 + br） | > 逐行 |
| todo | todo 块 | .note-todo 勾选形 | - [ ]/- [x] |
| divider | divider 块 | hr | --- |
| bold | 行内粗体 | <b>/<strong> | ** ** |
| italic | 行内斜体 | <i>/<em> | * * |
| highlight | 行内高亮（runs highlight 键） | <mark class="moment-highlight"> | == ==（源形） |
| strikethrough | 行内删除线 | <s> | ~~ ~~ |
| code（inline） | 行内代码 | <code> | ` `（含反引号升级双界） |
| link | 行内链接 | <a>（白名单） | [文字](url)（尖角形条件同 Web） |
| mathInline | 行内公式 $…$ | MathJaxEngine SVG 内嵌（.math-inline） | $…$ 原样（MD 惯例） |
| codeBlock | codeBlock 块 | <pre><code> 等宽 + code-bg 面 | 围栏（长度规则同 Web md_fence） |
| mathBlock | 段落 $$ 围栏（落盘形态） | .math-display 块级 SVG | $$ 段原样 |
| bulletList | bulleted-list（可嵌套） | ul/li（行内渲染、嵌套同构） | - 项（嵌套缩进、行内折回） |
| numberList | numbered-list（attrs.start） | ol（start>1 出 start 属性） | 编号自 start（嵌套各自 start） |
| callout | callout 块（五变体） | .note-callout 变体面 + 标题行 | > [!VARIANT] + 正文逐行引用 |
| imgTextCard | imgTextCard 卡 | figure 卡面（图满幅 + figcaption） | 图 data:/占位 + 「说明：」 |
| imageTextRow | imageTextRow 卡 | figure 左右对半卡面 | 同上 |
| musicCard | musicCard 卡 | .note-music-card 卡面（封面/标题/副/来源） | [标题](url) |
| image | image 块 | figure img（data:/URL/占位） | ![名](data:/URL)/[图片：名] |
| gallery | gallery 块 | .gallery-grid 网格逐项 | 逐项图片式 |

非斜杠可达块型（同入矩阵）：video（文件行/菜单插入）、attachment
（附件入口）、link-card（粘贴/菜单）、embedCard（数据面，编辑页兜底
段落）、decorative_divider（数据面，Web 导出有臂）、list-item 嵌套
子列表、未知块（编辑页降级纯文本——导出同降级为纯文本段落，不吞
正文）。

同源单点（防漂移纪律）：导出侧不新写任何色值/圆角/派生——CSS 变量由
MomentTokens 令牌在导出模式下经 UIColor 解析取值注入；卡面字段只读
BlockState 派生面（cardFace / calloutVariant / calloutTitle / level /
fileId / imageURL / checked / itemStates），不重读 raw node 字典另派生
（结构面 children/items 除外，与 Web blocks:: 消费位同位）；背景亮度、
面纱、压暗全走编辑页现有策略点。

## 4. 新链文件切分图（按作用拆分，逐件 ≤1000 行硬线、零豁免）

用户 2026-12-03 强调：不要造上帝文件——按作用独立成文件。切分图
（预估行数以落码实测回填，全部远低于 1000 行硬线）：

| 文件 | 作用（单一职责） | 预估行数 |
|---|---|---|
| MomentExportContext.swift | 上下文构建：标题/副行/头像/背景三级派生/双栏切分/语言 + 基础口径（转义 ExportEsc、白名单 ExportURLGuard） | ~330 |
| MomentExportFiles.swift | 资源内嵌：ExportFileEntry + 文件表收集/解析（清单双表 + 字节通道 + 类型嗅探）+ 字节格式 + 导出文件名 | ~200 |
| MomentExportStyles.swift | 主题与样式：ExportTheme 令牌解析（色/圆角/字号变量）+ 结构 CSS | ~230 |
| MomentExportChrome.swift | 页眉 chrome：返回/••• 字形、头像（自定义/恐龙单源）、标题胶囊、meta、背景层组装 | ~230 |
| MomentExportInlines.swift | 行内格式：runs → HTML（标记/高亮切分/链接）+ 公式扫描分段 + MathJax SVG 门面 | ~330 |
| MomentExportBlocks.swift | 块渲染：HTML 全块型臂（文本族/卡面族/媒体族/列表递归） | ~430 |
| MomentExportHtml.swift | HTML 出口：文档壳组装（html/head/body + 背景层 + chrome + 栏/正文装配） | ~150 |
| MomentExportMarkdown.swift | MD 出口：文档组装 + 块/行内折回（列表递归/围栏/变体头） | ~430 |
| MomentExportPdf.swift | PDF 出口：PdfMaker（迁入、行为不变） | ~110 |
| MomentBridgeExportProbe.swift | 桥检测：export_probe 工具（合成夹具 → 三格式 + PDF 实制 → 逐项断言） | ~280 |

依赖方向单向：Html/Markdown/Pdf 出口 → Blocks/Inlines/Chrome →
Context/Files/Styles；生成器互不引用、共享面只经 Context 与令牌。
改写：MomentEditorModelDragExport.swift 导出段；MomentDiagCoverage
export 模块条目（文件集/锚/mcp 改指 tool:export_probe、缺口注记
销账）；build-app2.sh 接线（文件数 160 → 169、遍数同增）；verify_
ios.sh 新组 [217] EX217 保真断言 + 旧锁改判（GS96/AU54-4/TS95/
工具数）。

## 5. 四维交代（落码后逐项复核，见 §7）

- 实时性：导出为点按同步生成、无缓存驻留——生成即当刻模型/库真值，
  无陈旧面；头像走 FFI 直读（不依赖异步缓存收敛）。
- 准确性：全部派生走编辑页同源单点（令牌/策略/派生面）；夹具断言锁
  chrome/data 内嵌/层级/卡面字段逐项落值。
- 完整性：文件表按文档全量收集（image/gallery/imgTextCard/
  imageTextRow/attachment/video/bgImage/avatar 七面），缺失出占位不
  吞块；旧链 grep 零残留、计数锁对账文件集恰等。
- 可靠性：PDF 失败记行保留 + export_probe 桥检测路；公式渲染失败有
  确定性回落（.math-source 面）；Diag 导出行带内嵌/占位计数可审计。

## 6. 矩阵对账（落码落点 + 断言面；行为实测经桥探针随组版跑）

块型 × 格式（HTML 臂 = MomentExportBlocks、MD 臂 =
MomentExportMarkdown、PDF = 同 HTML 文档打印面）：

| 块型 | HTML | MD | 探针检查 |
|---|---|---|---|
| heading 1–6 | h{level} 直出钳 1..6 | #×level 直出 | html_heading_levels / md_heading_levels |
| paragraph | inlines 全渲染；独占 $$ 段出块级公式 | mdRuns 折回；$$ 段原样 | html_inline_marks / md_inline_marks / md_math_kept |
| bulleted/numbered-list | ul/ol（start>1 出属性）+ 嵌套递归 | 缩进递归 + start 计数 | html_list_start / html_list_nested / md_list_start / md_list_nested |
| todo | checkbox 形（✓/空）+ is-checked | - [x]/- [ ] | html_todo / md_todo |
| quote | blockquote 纯文本 + br | 逐行 > | （夹具含、结构锁 EX217-12） |
| callout | 变体面 + Lang 标题行 + inlines | > [!VARIANT] + 逐行引用 | html_callout / md_callout |
| codeBlock | pre/code（等宽 + codeBg 面） | 围栏长度规则 | html_code_pre / md_code_fence |
| divider | hr | --- | （结构锁） |
| decorative_divider | hr + 居中文本 | ---text---/原文 | （结构锁） |
| image | figure + data: 图/URL 图/占位 | ![](data:)/[图片：名] | html_img_embedded / md_img_embedded |
| gallery | gallery-grid（缝 4 令牌） | 逐项图片式 | html_gallery_grid |
| imgTextCard | figure + img + figcaption | 图 + 说明前缀（Lang 键） | md_imgtext_caption |
| imageTextRow | 行式 figure（左图右文） | 同图文卡臂 | （结构锁） |
| musicCard | lkc 卡面（封面/标题/副标题/来源、哔哩哔哩隐副标题） | [标题](url) http(s) 门 | html_music_card / html_link_card |
| link-card | 同上（链接形） | 同上 | md_link_card |
| attachment | 图附件作图、余为卡（data: download + mime·大小 + Lang 下载注） | 图 data:/📎 名 | html_attachment_card / md_attachment |
| video（原生独有） | video 元素（url/data: 二形）、无源占位 | [视频 Lang](url/data:) | html_video |
| embedCard | 编辑页兜底同形（纯文本段） | 折回文本 | （夹具含） |
| 未知块 | 降级纯文本段（正文不丢） | 折回文本 | — |

行内 10 形（HTML = ExportInlines、MD = mdRuns 折回）：粗/斜/
下划线（HTML u、MD 无包裹对折纯文本——Web 同口径差登记）/删/
码（MD 含反引号升级双围栏）/高亮（mark / == 源形，字面与 runs
键同面）/链接（白名单 + MD 尖角形条件）/sup/sub（HTML 元素、
MD 折纯文本——Web MD 同）/行内公式（SVG 或原码面 / $ 源形）/
块级公式（math-display / $$ 源形）。探针检查：html_highlight /
html_sup_sub / html_math / html_math_display / md_highlight。

斜杠 24 项落点：与 §3 对照表同账——24 项全部映射至上表块型/
行内臂，无「能插入而无导出呈现」项；表格项不存在（编辑器无表
格块，登记非缺项）。

页面级：chrome 五件（EX217-2 + 探针 html_chrome_* 五项）、背
景三级（html_bg_color / html_bg_image_layer）、双模式
（html_theme_mode）、双栏（html_columns）、头像两态
（html_chrome_avatar_dino / _custom）、字号变量（html_font_
vars + EX217-8）、字重两档（html_weight_two_grade +
EX217-7）、五语键（EX217-9）。

## 7. 验证账

- 本机编译级自检：新链十文件 + 改动五文件 swift-frontend
  -parse 全过（语法级）；SZ216-2/3 集合审计本地实跑（169 遍
  primary 恰一、产出 .o 172 = 链接引用 172、零缺链）；
  EX217 检查块本地提取实跑 = OK；GS96-2 计数面本地核（十文件
  各 169、十 .o 各 ×2、旧名 0）。
- tree 真类型检：改动 15 文件以 build-app2.sh 原参数逐件
  primary 真编译 **15/15 零 error**（首轮抓真错一处：
  TextStyle.caption→caption1 已修，见 fea83623）；tree 全量
  构建成功（ipa 产物面就绪）。
- tree 全量 verify：2026-12-03 收口复跑（tree 工作区
  /opt/work/Moment-export-rewrite @ 2bb781bd，bundle 同步）：
  **ALL PASS——1142 项 ✓ / 0 红，组 [65]–[217] 全含，
  EX217-1..14 全过**；优于「红仅产物基线 6」收口线（产物面
  因工作区存上轮构建产物而全绿）。MS205 连带红已于 2bb781bd
  根治（解码改走 MediaDecode 单点、判据不变）。
- 桥 export_probe 行为实测：随 0.9.105 组版装机后跑（探针
  代码与检查清单已入仓，检查名见 §6；列 release_0.9.105
  装机后待验项）。
- 仓外同步点：连接器 custom.moment-bridge/bin/client.py 的
  ALLOWED_TOOLS 与 READ_RETRY_TOOLS 已同步 export_probe
  （仓外文件、不入本分支提交）；中继 worker.js 在仓内已同步，
  部署随桥线常规节奏。**（此句已被下节补记推翻：worker.js
  当时实际未同步，见补记。）**

## 补记（2026-12-03）：中继清单缺失根治 + export_probe 装机实测

- **根因（proven）**：上文「中继 worker.js 在仓内已同步」与实况
  不符——本批同步只落了三处：App 侧 toolNames（44 件）、连接器
  client.py 两表、manifestHash 锚（310daa68）。中继
  `bridge/relay/worker.js` 的 TOOLS **描述符表**始终未加
  export_probe（仍 43 件）。而 manifestHash 只由工具名集合计
  算（sha256(protocol + "|" + 排序名)），名字/哈希面对齐掩盖了
  描述符缺失：桥状态面看似三方一致，实测 list-tools 只回 43
  件、call export_probe 回 unknown_tool「tool not in manifest」
  ——与历史上「只改名字表/哈希锚、漏描述符表」同型。
- **根治**：worker.js TOOLS 补 export_probe 完整描述符（read
  级、无入参、描述与 App 内探针语义一致），头部入册注记改
  44 件；本地复算 44 名哈希 = 310daa68 与 App 逐字一致；
  `bridge/relay/deploy.py` 已部署（PUT 200、子域启用 200）。
- **端到端实证**：list-tools 回 44 件含 export_probe；
  call export_probe 装机实跑回结果：**46 项检查 44 过 / 2
  fail**（mdBytes 1006、pdfBytes 109344）。2 fail 逐项点名：
  `html_chrome_avatar_custom`、`html_columns`——均为**探针断言
  面缺陷**：两项的否定子句对整篇文档（含恒内联的
  ExportTheme.css）断言类名字符串缺失（`moment-export-avatar-
  fallback` / `export-columns` 在样式表中恒在位），否定子句永
  假、与生成器行为无关；生成器两面经源码核读无误（自定义头像
  过 safeImage 白名单出 `<img alt="avatar">`、columns 在位出
  `<div class="export-columns">`）。修法：探针否定面收口至 body
  标记（如查 `<span class="moment-export-avatar-fallback"` /
  `<div class="export-columns">` 的标记形态），随下一组版落码，
  本版不为此单独出包。
- **防再犯**：新增 `bridge/relay/check_manifest_sync.py`——
  App toolNames × 中继 TOOLS × （--live 时）线上 list-tools
  三方集合对账，缺一即非零退出并点名。本轮实跑三方各 44 件
  全等绿；负对照（以旧 43 件 App 源对账）恰红并点名
  export_probe。后续桥工具增删以此脚本为收口门。

## 补记（2026-12-03 · 二三批线C：PDF 桥内容断言，红线第 9 条 PDF 面闭合）

**缺口**：export_probe 对 PDF 此前只有 `pdf_made`/`pdfBytes` 字节数
检查——PDF 内呈现（文本是否真落、底色是否真带、图片是否真嵌）无
任何内容断言，审计 audit_dev_dimensions 点名「PDF 桥检测仍半覆
盖」。本笔在探针 PDF 段补内容级断言，检查总数 46 → 51。

**新增五项（MomentBridgeExportProbe.pdfContentChecks）**：

- `pdf_pages`：PDFDocument 页数 ≥1（detail 回 pages=N）。
- `pdf_text_title`：PDFKit 文本层（doc.string）含 ctx.displayTitle。
- `pdf_text_body`：文本层含正文六片段（一级题/三级题/引言/已办/
  图文说明/示例站），缺失逐名入 detail。
- `pdf_bg_color`：首页以 PDFKit thumbnail 按媒体框尺寸渲染，
  24×32 网格采样、1/16 量化分桶取众数色，桶中心与 ctx.pageBgCSS
  解析值逐通道比（容差 0.09）。期望色取生成器落值本体
  （pageBgCSS），非探针自算——若 WebKit 未把 body 底色绘入
  PDF，本项将如实红，即为该面的检测意义。
- `pdf_images`：CGPDF 遍历各页 Resources→XObject，
  Subtype=Image 计数（Form 递归至深度 3），≥1 为过。

无 PDF 数据（实制失败/超时）时五项全落 `no-pdf` 红，与 pdf_made
红同向、不掩盖。内容检查经守卫只跑一次（实制完成与 15s 超时兜
底两路先到者落、后到者不重复记账）。

**接线随迁一处**：探针 `import PDFKit` 需主链链接面带框架——
build-app2.sh 主 app 链接行补 `-framework PDFKit`（一 token；
appex 不含探针、不加）。此为本笔唯一超出探针/EX217 两面的改
动，EX217-15 已锁其在位、防静默脱落。

**锁（EX217 扩 1..15）**：EX217-15 锁五检查名在探针内在位 +
`import PDFKit`/`PDFDocument`/`thumbnail` + `CGPDFDocument`/
`CGPDFDictionaryApplyBlock` + 构建框架行。负对照本地实证：探针
副本剥 `pdf_images` → EX217 恰红点名
`EX217-15 pdfcheck:pdf_images`。

**验证账**：本机 swiftc -parse 过；EX217 单点 python 本地与
tree 双跑 OK；tree 真类型检（scratch /tmp/gdcheck-pdfprobe，
build 原 COMMON 参数、探针 primary + 168 件次级 +
moment_ffi.swift）：**rc=0、error 0、.o 产出**（首轮 4 红为
CGPDFDictionaryApplyBlock 签名误用——实签为 (dict, block,
info) 且 block 回 Bool，已按 SDK 头改判、复跑零红）。tree 检
出基底 main ccaed8d5，bundle md5 对账一致。装机行为实测未跑
（不单独出包、随下组版；届时 export_probe 应回 51 项）。

**交接点（合流由主线协调）**：分支 `fix/export-probe-pdf-content`
@ fec4fc98（基底 main ccaed8d5），工作区
~/workspace/Moment-export-pdfprobe。改动三文件：
MomentBridgeExportProbe.swift（仅 PDF 段 + import + 文件尾新
helper 区，与线1 fix/export-probe-neg-scope 的 HTML 检查段/
bodyMarkup 改动不重叠）、verify_ios.sh（EX217 python 尾部追
加 EX217-15 + `build = rd(...)` 一行 + 两处「1..14→1..15」字
串；样式线若同改 EX217 编号字串，合流时以序号连续为准）、
build-app2.sh（主链接行一 token）。本报告本节即第四个文件。

## 中继线上源一致性修复（2026-12-03 午间补记）

- 背景：仓库 `bridge/relay/worker.js` 已由 52c99d29 去重（export_probe 描述符由两份删至一份、清单 44 件不变），但生产中继 moment-bridge 仍跑含重复条目的旧部署；中继运行时按名去重、对外行为无差异，属源/线上逐字一致性缺口。
- 处置：以 main 现行 `bridge/relay/worker.js`（md5 `94591ca6…`，描述符 44 件、export_probe 恰一份）经 `bridge/relay/deploy.py` 重新部署 Worker（PUT workers/scripts 200、workers.dev 子域启用 200）。
- 部署后实证：① `client.py list-tools` 回 44 件、export_probe 恰 1 份；② `check_manifest_sync.py --live` 三方对账 app 44 / relay 44 / live 44，MANIFEST SYNC OK；③ `app_state`/`bridge_status` 调用时 App 处于后台（用户在 Muse App 内），回 `app_offline` 属设计行为，非部署问题——待 App 前台窗口再补一读即可，不阻塞本项收口。
- 部署源与当前 main 尖（ce201cdb）的 worker.js 逐字节一致（md5 同值复核）。
