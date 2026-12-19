# 线 AE 导出抽验交叉验证（2026-12-18）

状态：证据（线 AE 合入证据，2026-12-18）
> 结论状态：现行

口径：用户 2026-12-18 21:19 裁定「导出抽验：含卡片笔记导出 HTML、MD 各一份对照编辑页，无缺失错位。这个你在代码层和模拟器交叉验证，等包出不要阻塞」。189 真机终判 21:21 用户明说「除了导出，其他基本通过」，导出真机层按裁定改派助手交叉验证（代码层 + 模拟器/探针层），真机层销账登记为转交叉验证。证据层级：代码通读定因、Rust 单元/交叉断言、HTML 渲染截图目视、CI 模拟器消费方景；不冒充真机终判。

## 1. 代码账：单源覆盖

### 1.1 MD 链（单源成立）

- core `rust/crates/core/src/export_md.rs` `memo_to_markdown` 整链单源：迭代 doc 序、非空块 `\n\n` 连接、尾部单 `\n`，顺序守恒由构造保证。
- 卡臂 `card_block_md` 五型单源（imgTextCard/imageTextRow/link-card/musicCard/embedCard，`EXPORT_MD_CARD_TYPES`）；Web `memo_to_markdown` 只做平台注入（文件表/附件名表/本地化文案），iOS 经 FFI `export_markdown_json` 消费同一 core 链。双端同源。
- 块分发 `block_md` 覆盖 heading/todo/quote/divider/decorative_divider/列表/image/gallery/attachment/video/卡五型/codeBlock/callout/paragraph 与未知块行内折回。

### 1.2 HTML 链（模板单源、消费分叉登记）

- core `export_html.rs` 块模板单源：heading/paragraph/quote/todo/decorative_divider/list/img/media_placeholder/callout/code_block/divider/figure/gallery/music 骨架/link_card/file_card/img_text/video；卡字段抽取双端同构（meta title/name/subtitle/source/type/cover，Web `export_link_card_html` 与 iOS `linkCardHTML` 逐项同）。
- Web 主路为实时 DOM 快照（所见即所得）；快照缺失退回 `block_html` 模型渲染。首页列表多选导出恒走兜底路（`list.rs` `snapshot_html: None`，代码实证），兜底路即用户面实路，抽验以兜底路为准。
- iOS `MomentExportBlocks.swift` typed 分发 + MD 源段落走 ExportMdTree（同 FFI 解析树）。

### 1.3 存储形核实（不可达形登记）

- 表格 = MD 源文本存 paragraph（双态），typed "table" Node 全仓无生产者（`md.rs` MdBlock::Table 仅解析树、clipmat 拒绝入载荷）：typed table 构造性不可达，其兜底压平不构成用户面缺失。
- mathBlock 块级 typed 形可由原子提升/导入产生，须有臂（本线补齐）。
- inline formula = formula 原子节点；typed runs 内字面 `$..$` 编辑页亦按字面呈现，非缺口。

## 2. 实测账：全块型样本交叉断言

样本（`export_card_sample_crosscheck`，Web 测试常驻）：标题/粗体段/公式原子段/MD 表格段/`$$` 段/typed mathBlock/typed table/引用粗体/todo 粗体/callout warning/codeBlock rust/嵌套列表/link-card 全 meta/musicCard 三形（链接形、fileId 字节缺失、fileId 在表）/imgTextCard/imageTextRow URL 形/embedCard/video/gallery/attachment pdf/divider/尾段。HTML 兜底 + MD 双格式逐块断言：在位、字段、顺序、负对照（源符号泄漏、旧形复活判红）。`AE_EXPORT_DIR` 在位时落盘 sample.html/sample.md 供渲染目视。

修复前探针实证缺口 10 项（§3），修复后交叉断言全绿：core export 测试 18 passed、Web export 测试 21 passed、workspace 全量 cargo test 绿（218+206 等全绿，2026-12-18 实跑）。

## 3. 缺口定因与修复

### 3.1 MD（core 单源，双端同受影响）

- M1 musicCard 带 fileId 但字节缺失 → 整块消失（链接臂回落行内折回为空被过滤）。修：fileId 臂恒文件行，名走 `att_name` 回退链（文件表名→附件名表→节点 name→attrs.name→本地化词）。
- M2 imgTextCard/imageTextRow 的 URL 图 → `[图片]` 占位（MD 臂无 URL 回退，HTML 臂下沉 A 已补、MD 漏补）。修：补 URL 回退链（文件→`safe_image_url`→占位，与 HTML 臂同序）。
- M3 typed mathBlock → 裸 tex（定界符丢失、回读成普通文本）。修：新增 mathBlock 块臂出 `$$tex$$`（已带定界不叠）。

### 3.2 Web HTML 兜底（列表多选导出实路）

- H1 MD 源段落（表格/`$$`/标题源等）字面直出，编辑页为解析树呈现。修：core 新增 MD 解析树渲染单源 `export_md_tree_html`（解析走 `parse_md_document`，与编辑页预览同树；块形逐项镜像 iOS ExportMdTree），Web paragraph 臂加 MD 源分发，门与编辑页同（`!has_inline_atom && md_classify.is_some()`）。
- H2 quote/todo 行内标记被纯文本压平丢弃。修：改走行内渲染保标记。
- H3 callout 出裸 div，丢变体标题/底色。修：改 core `export_callout_html` 变体卡。
- H4 嵌套列表子项被压成原子芯片。修：列表递归 `list_html`（与 iOS listHTML 同构）。
- H5 musicCard/attachment 字节缺失时丢文件名（文件卡只认节点名，不认清单名）。修：musicCard fileId 在位恒文件卡；文件卡名回退链认清单名（`manifest_att_names` 单点）。
- H6 行内 formula 原子出裸 tex 芯片无 MathML。修：公式原子走 core `export_math_html` 单源。
- H7 文件卡兜底 CSS 缺 `.attachment-card` 样式，卡面塌成行内文本（渲染截图目视发现）。修：补样式对 iOS 导出值。

### 3.3 iOS HTML

- I1 musicCard fileId 字节缺失落链接臂丢名；attachmentHTML 只认 attrs.name 不认清单名。修：fileId 在位恒文件卡（骨架判定先行不变），名回退链认 `ctx.fileNames`。
- I2 typed mathBlock/formula 块落 default 臂裸 tex。修：新增 mathBlock/formula case 走 ExportMath（display=mathBlock）。
- iOS MD 面经 FFI 消费 core，M1–M3 自动受益，FFI 签名未变。

### 3.4 非缺口（已核）

- MD 链接卡只出链接式（副标题/来源/封面不入 MD）为下沉 A 既定语义口径。
- typed runs 内字面 `$..$` 编辑页同为字面。
- 顺序机制双格式均守恒（doc 序迭代）。
- embedCard 双端纯文本段同形（编辑页兜底段落同形）。
- MD 树任务项形态分叉登记：Web 出 `li>input[type=checkbox] disabled`（其编辑面 MdPreview 同形），iOS 出圆形勾选面（其编辑面同形）；双端各随本端编辑面，非缺失错位。

## 4. 断言与门禁

- core：`card_arms_single_source` 增三例金值 + 负对照；`md_tree_export_golden` 全绿（表格/公式/标注/任务列表/脚注/图片段逐块成形+顺序+负对照）。
- Web：`export_card_sample_crosscheck` 常驻交叉断言；E-16 callout 期望改判变体卡金值 + 负对照。
- 静态锁：verify_rustweb §89b（MD 树/公式单源、卡臂回退链、变体卡、列表递归、清单名回退、旧形零残留）；iOS AE-EXPORT 1..4（musicCard 文件行/清单名回退/块公式面/骨架判定先行）。
- 复用线 Y 已绿账：export_probe 129/129、S1 20/20（模拟器层，本线未改其判据面）。

## 5. 覆盖边界

- PDF 自绘面未纳入第一阶段 HTML/MD 抽验（用户裁定面为 HTML、MD 各一份）；PDF 面既有 EX217/S1 账不变。第二阶段扩围已纳入 PDF（§7）。
- typed table 不可达证据见 §1.3；样本内 typed table 压平形不判红。
- 真机层：按用户 21:19 裁定销账为代码+模拟器交叉验证；下版包真机终判清单不列导出项（用户已改派）。

## 6. 产物

- 样本导出：sample 的 HTML 与 MD 两份产物与 HTML 渲染截图（`~/workspace/your_files/export-audit-20261218/`，截图目视核对：标题/粗体/公式/表格/双块公式/引用/todo/callout/代码/嵌套列表/链接卡封面+标题+副标题+来源/音乐卡/文件卡三张/图文卡/图文行/视频/图库/分隔线/尾段逐块在位、顺序与样本块清单一致）。
- 样本图为生成图替换外部 URL 与占位 data: 后渲染（导出文件本体不含生成图，替换仅供目视）。

## 7. 第二阶段：三缺陷扩围（用户 2026-12-18 21:47 实报、21:49 终判口径）

用户真机实报三缺陷，本线升级为 MD/PDF/HTML 三格式全面排查专线；终判口径裁定：三格式导出目视终判由助手模拟器判断，能模拟器判的都模拟器判，判读结论逐项标注证据层，仅模拟器判不了的面单列留用户。22:19 裁定：导出修复作下版包门禁，AE 绿了合入再一起出包（与线 V/AD 同级关键路径）。

### 7.1 缺陷① MD 不可用：复现与定因

- 复现：全块型样本导出 MD 后，Moment 自身 `parse_md_document` 回读逐块成立，但标准渲染器（python-markdown 实测）下行内原子恒出字面 `[[moment-quote:**引用原子**]]`、`[[moment-code:{...}]]` 等自家扩展语法，外部工具渲染不出；文本标记首尾空白贴定界符（`**式 **`）不满足 CommonMark flanking、外部恒字面。
- 定因：`export_md.rs` 原子臂出自家扩展语法 `[[moment-…]]`（`inline_atom::atom_to_md`），设计口径为「他家工具显字面量」；用户实报改判须标准形。导入侧扩展语法解析保留，旧导出文件回读不破。
- 修复：原子改标准 MD 降级面。段落独占原子出块级形（quote→引用行、callout→`> [!V]`、codeBlock→围栏+lang、heading→ATX、todo→`- [x]`、列表→真列表、mathBlock→`$$tex$$`、formula→`$tex$`、divider→`---`、image/gallery→图片式、imageTextRow→卡臂）；混排原子行内降级（quote→`“…”`、callout→`**标题** 内文`、code→行内码段、heading→粗体、todo→`☑/☐`、列表→`•/◦/n.` 扁平连接、formula→`$tex$`、divider→`—`、image→图片式）。`md_wrap_marks` 首尾空白移出包裹对（语义恒等、回读仍成标记）。callout 五变体标题经标签注入（双端语言包同键）。
- 断言：`md_export_standard_forms_reparse_visible`（标准形逐项在位、`[[moment-` 零残留负对照、回读解析块型/文本双账、顺序账）；`inline_atom_expand` 三测试改判标准形（回读可见+幂等、计数守恒、tex/caption 保真）；`code_atom_gate` 改判码段字面保真；Web 交叉断言 MD 期望改标准形 + `md_no_extension` 探针锁。

### 7.2 缺陷②③ callout 图标偏下/单行缺失：定因与修复

- 定因（代码实证）：编辑页基准为 24pt 圆形玻璃 chip 与标题行垂直居中、行内原子 chip 认面高整体居中。导出分叉四处：①core `export_callout_html` 只出标题 div、无 chip（块 callout 与 MD 树 callout 双端 HTML 恒缺图标，单行标题形亦然）；②iOS HTML 原子 chip `vertical-align:-4px` 贴首行基线偏下、非整体居中；③Web 兜底 CSS 缺 `.callout-header` flex 规则与图标色变量（快照 DOM 头行不对齐）；④PDF 主路为 HTML 打印（HTML 缺图标即 PDF 缺图标），PDF 自绘回落 `drawCallout` 只绘标题文本、无 chip。
- 修复：core 模板改头行结构（`callout-header` 内字形 chip + 标题，字形 note i/tip ✓/warning !/important ★/caution ✕ 单源 `callout_glyph`，正文空时头行独存、图标恒在位）；Web 兜底 CSS 补头行 flex 居中 + svg 尺寸 + `--callout-*-icon` 双色变量 + `--md-face-callout-chip-inline:18px`（旧缺失致原子 chip 塌 10px）；iOS 导出样式补头行样式、原子 chip 改绝对定位整体居中（`top:50% + translateY(-50%)`）；PDF 自绘 `drawCallout` 绘玻璃圆 + SF 符号（认标题行高居中，`drawCalloutChip` 单点）。
- 附带根治：PDF 自绘回落 MD 源段落旧形只绘源文本 runs（表格等 MD 块出字面）；新增 `MomentExportPdfDrawMd.swift` 解析树绘制（判据与 HTML 臂 ExportMdTree 同门，节点集 Heading/Para/Code/Math/Quote/Callout/List/Table/Divider/Footnotes 全集，表格自绘网格、图片段认 attachment:// 与预取图），`drawParagraph` 加 MD 源分发。
- 断言：core 模板金值改判头行形；Web 交叉断言加 chip 在位 + 居中 CSS 锁；iOS 探针 `html_callout_chip`、`pdf_draw_md_tree`（源符号零泄漏）、`pdf_draw_callout_chip`/`pdf_draw_callout_chip_single`（语义色墨质心与标题行同轴 Δ≤3pt、单行在位）；静态锁 AE2 1..8 与 §89b 增项。

### 7.3 三格式逐块型覆盖账

| 块型 | MD | HTML | PDF（打印主路/自绘回落） |
|---|---|---|---|
| 标题 | ATX | hN 模板 | 打印同 HTML / 自绘标题字阶 |
| 文本段（标记） | 标记折回（空白移出包裹） | 行内渲染 | 同左 / runs 绘制 |
| MD 源段（表格/公式/标题/列表/标注/代码/脚注） | 源形恒等 | MD 解析树单源 | 打印同 HTML / 解析树自绘（本线补齐） |
| 引用 | `> ` 行 | blockquote 面 | 同左 / 玻璃面+引号标 |
| callout（块） | `> [!V]` | 头行 chip+标题+正文（本线补 chip） | 打印同 HTML / 自绘 chip+标题+正文（本线补 chip） |
| todo | `- [x]` | 勾选面 | 同左 / 圆勾选面 |
| 列表（嵌套） | 真列表递归 | ul/ol 递归 | 同左 / 标记+递归 |
| 代码块 | 围栏+lang | pre+lang chip | 同左 / 代码面+lang 尾标 |
| 公式（块/行内） | `$$..$$`/`$..$` | MathML 面 | 同左 / 栅格真绘+TeX 衬底 |
| 图片/画廊 | 图片式（文件→URL→占位） | img/网格 | 同左 / 位图绘制或占位 |
| 卡片五型 | 卡臂单源（链接式/文件行/图片式+说明） | 卡模板单源 | 同左 / 卡面自绘 |
| 附件/视频 | 文件行/链接式 | 文件卡/video | 同左 / 文件卡自绘 |
| 分隔线 | `---` | hr | 同左 / 线条 |
| 行内原子（独占） | 块级标准形（本线） | 原子面 | 同左 / 原子栅格面 |
| 行内原子（混排） | 行内标准降级（本线） | 原子面（chip 居中本线修） | 同左 / 原子栅格面 |

顺序三格式均 doc 序守恒；字段（卡题/副题/来源/封面/文件名）HTML/PDF 全在位，MD 链接卡只出链接式为下沉 A 既定语义。

### 7.4 模拟器目视判读（证据层：模拟器渲染层）

- HTML（chromium 渲染样本）：块 callout 图标与标题同行居中，像素量测 Δ=0px（icon 中心 782.44 = title 中心 782.44）；单行原子 `!` 图标在位居中；多行原子 `i` 图标位于面高正中（top:50% + translateY(-50%)，chip 18px）；全块型逐块在位、顺序与样本清单一致。修复前对照：第一阶段渲染图 callout 只有标题无图标。
- MD（标准渲染器 python-markdown + Moment 回读双账）：标准渲染逐块可见（表格成表、标注成引用、列表成列表、代码围栏、链接/文件行/图片式在位）；公式 `$..$` 在无数学扩展的标准渲染器下为字面（标准形本身，Moment 回读成公式段，core 断言已锁）。Moment 回读：`md_export_standard_forms_reparse_visible` 全绿。
- PDF（chromium 打印渲染）：三页渲染图逐块在位，callout 图标与标题同行；自绘回落面由 iOS 探针像素锁在 CI 模拟器景判读（质心 Δ≤3pt）。
- 模拟器判不了的面（留用户）：真机分享面板呈现、系统文件预览（QuickLook）与第三方 App 打开 MD 的渲染差异——属系统/第三方渲染面，模拟器无等价物；导出文件本体已由上述三层判读覆盖。

### 7.5 门禁账

- Rust：core lib 219 passed；workspace 全量绿（2026-12-18 实跑）；Web export 21 passed。
- iOS 静态：STATIC ALL PASS（含 AE-EXPORT 1..4 + AE2 1..8、B16-1b 构建名单集合恒等 257 遍锚值随新文件入册更新）。
- CI 定向轮：Web 轮与 iOS export_probe 消费方景（合入后以 CI 为准）。
- 产物：`~/workspace/your_files/export-audit-20261218/` 下 ae2-html-render.png、ae2-callout-block.png、ae2-callout-atoms.png、ae2-md-std-render.png、ae2-pdf-render.png、ae2-sample.pdf、sample.html、sample.md。

### 7.6 合入与部署账（2026-12-18 23:5x 收口）

- 合入 main：合并提交 `8d14353f`（第一阶段 `b5179e4e` + 第二阶段 `06ff0cfc`），其后三笔修复 `0e4ce357`（§97/§100 锁改判）、`0b119457`（docs 索引再生）、`60de828b`（PdfDrawMd `headCell:` 标签补齐，根治 iOS 轮 `50317338657` 编译红）。
- CI 双绿（main 头 `60de828b`）：Web 轮 `50320984426` success；iOS 轮 `50320985382` success（构建步过、模拟器景全过）。
- Web 部署生产域：归档 `~/workspace/moment-releases/a17e34c713`（干净版无 key），staging 注入天气双 key 后部署 canopies-moment（production），staging 已销毁；`verify_live.py --stamp a17e34c713` 末行 `LIVE == ARCHIVE a17e34c713`（index 剥 config 逐字节、sw VERSION 一致、双 key 核值 matches、部署必跑档 39/39 PASS）。日志 `~/workspace/your_files/export-audit-20261218/verify-live-a17e34c713.log`。
- iOS 修复随下版包（出包在 V/AD/AE 三线齐后启动，本线已齐）。
