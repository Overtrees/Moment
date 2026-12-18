# 线 AE 导出抽验交叉验证（2026-12-18）

状态：证据（线 AE 合入证据，2026-12-18）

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

- PDF 自绘面未纳入本次 HTML/MD 抽验（用户裁定面为 HTML、MD 各一份）；PDF 面既有 EX217/S1 账不变。
- typed table 不可达证据见 §1.3；样本内 typed table 压平形不判红。
- 真机层：按用户 21:19 裁定销账为代码+模拟器交叉验证；下版包真机终判清单不列导出项（用户已改派）。
- 修复合入即入下版包候选，不阻塞出包（出包等线 V+AD 合入，用户 21:10 裁定）。

## 6. 产物

- 样本导出：sample 的 HTML 与 MD 两份产物与 HTML 渲染截图（`~/workspace/your_files/export-audit-20261218/`，截图目视核对：标题/粗体/公式/表格/双块公式/引用/todo/callout/代码/嵌套列表/链接卡封面+标题+副标题+来源/音乐卡/文件卡三张/图文卡/图文行/视频/图库/分隔线/尾段逐块在位、顺序与样本块清单一致）。
- 样本图为生成图替换外部 URL 与占位 data: 后渲染（导出文件本体不含生成图，替换仅供目视）。
