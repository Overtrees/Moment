# MD 导出整链下沉 core 单源（2026-12-08）

> 状态：证据层历史记录 · 适用端双端 · 最近核对 2026-12-08
> 结论状态：现行

基线：worktree `~/workspace/Moment-exp`，分支
`feat/export-chain` @ `b5eec8d` 起步（与 HTML
导出/低风险消融两子线同树，文件面避让、提交前
`git status` 核对不收他人文件）；main 先后推进
`c0102e1`（批一）与 `fe6a577`（Phase 3b 合入，
导出可达 5 件已落），提交前 merge main 解冲突、
已落件避让重复只做剩余面，账见第 6 节。
本批未部署、未推送、未合 main。依据
`refactor_phase4_ablation_20261207.md` 第 3 节
登记面与 Phase 3 A3 留账（`export_text` 模块头
「导出整链（文档拼装）仍双端各持」）：双端 MD
导出逻辑（Web `memo_to_markdown` 族约 390 行 +
iOS `ExportMarkdown` 276 行）下沉 core 单源、
FFI 暴露、iOS 删副本改门面、Web 消费 core。

## 1. 单源形

- core 新模块 `rust/crates/core/src/export_md.rs`：
  `memo_to_markdown(title, doc, files, att_names,
  labels, card_blocks)` 唯一拼装实现。输入面取
  原始块 JSON（`Value` 数组）：双端存储形同源，
  原始面保住类型化模型未承载的键（行内
  `highlight`/`mathTex`、`attrs.calloutType`/
  `attrs.name`），FFI 以 JSON 过界不另立模型。
  文件表（名/MIME/data: URL）、附件名表、本地化
  文案（`export.md_image_named` 模板/
  `md_image_plain`/`img_alt`/`att_name`）由平台
  注入——字节解析与语言包是平台面。
- FFI 新增 `export_markdown_json` 一函数（六入参
  JSON 串、任一非法回空串、合法文档恒非空可判
  失败）；bindings 重生、checksum 契约表同步。
- Web `editor/export.rs::memo_to_markdown` 改门面：
  manifest 名表/文件表/文案/卡块预渲染注入，
  非卡臂旧实现（`block_md_str`/`list_md`/
  `list_item_md`/`md_inline_node`/`md_wraps`/
  `md_image`）整删。
- iOS `MomentExportMarkdown.swift` 改门面：
  `flushedNode()` 块 JSON + 文件表/名表/文案/卡块
  预渲染经 FFI 注入；非卡臂与文档拼装/列表递归
  整删，注入失败记 Diag 并回空文档面。

## 2. 卡臂冻结登记（只登记不动）

卡块机制冻结，本批不触碰卡臂行为：
`imgTextCard`/`imageTextRow`/`link-card`/
`musicCard`/`embedCard` 五型导出臂仍双端各持
（Web `card_block_md`、iOS
`ExportMarkdown.cardBlock`，含 iOS `mdRuns` 折回
与 `mdImage`），平台按块下标预渲染经
`card_blocks` 注入 core、原样入文档；平台漏供
时 core 回落行内折回（内容不丢、不冒充卡形态，
单测负对照锁）。卡臂双端分叉随冻结登记、待
解冻批另议：图文说明前缀键（Web
`export.md_caption` 模板 vs iOS
`export.itc_caption_prefix` 前缀）、链接卡非
http 回退（Web 纯文本 vs iOS runs 折回）、
musicCard 文件形（Web 📎 名 vs iOS 无文件收集
走链接臂）、embedCard 文本面（Web 纯文本 vs
iOS runs 折回）、图文卡图片占位（iOS 硬编码
中文 vs Web 本地化）。

## 3. 分叉裁定（取 core 口径注账）

逐条与单测同名锁（`divergence_rulings_text_arms`/
`media_arms_and_video_ruling`/
`list_chain_and_start_ruling`）：

- 文本臂行内折回取 iOS：heading/todo/quote/
  callout/paragraph/未知块一律折回 MD 源形（标记
  包裹序、高亮 `==`、公式透传、链接式）；Web 旧
  `plain_text` 丢标记（仅列表折回），归一后 Web
  保标记，MD 源段落无标记折回恒等。
- 公式切分取 core `split_math`（启发式+代码段/
  链接目标保护）；iOS MD 面旧简化切分退役
  （HTML 面 `ExportMathSplit` 未动）。
- heading level 取 Web：缺失/非法（<1）回退 2、
  钳 1..6；iOS 旧 level 0 钳 1 归一为 2。
- 列表取 Web：`start` 非法按 1、多嵌套子列表
  全出、项自身 text 入行；iOS 旧 start 0/负直
  出、仅首嵌套归一。
- 图片占位/画廊 alt 取 Web 本地化注入；iOS 旧
  硬编码中文归一随语言包。画廊无效条目取 Web
  跳过（iOS 旧空行归一）。
- video 取 Web：文件形 `📎 名`、仅 http(s) 出
  链接（标签节点名或 URL）、其余 `📎 名`；iOS
  旧文件 data: 链接/任意 scheme `[视频](url)`
  归一。URL 来源取超集（`url`→`attrs.url`→
  `attrs.src`）。
- 附件名回退超集序：文件表→名表→节点 `name`
  →`attrs.name`→本地化附件词（`export.att_name`
  与 iOS 旧 `media.attachment` 五语同值）。
- 行内链接 URL 超集（`url`→`attrs.href`→
  `attrs.url`）；callout 变体超集（`calloutType`
  →`attrs.calloutType`）；空标记段不出包裹对
  （iOS 口径，Web 旧空粗体 `****` 归一）。

## 4. 等价与行为锁

- core 单测 6：整链金值（标题转义/层级/待办/
  引用/分割/围栏/callout/源码恒等）、分叉裁定
  例、列表整链+start 裁定、媒体臂+video 裁定、
  卡块注入原样+漏供负对照、往返探针（导出 MD
  经 `parse_md_document` 回读块型与文本守恒、
  无死引用/键名、源段落回喂幂等）。
- FFI 契约测 `export_markdown_ffi_contract`：
  FFI 面与 core 面逐字相等（卡注入/文件表/文案
  在内），五面非法 JSON 回空串负对照，空文档
  一换行与失败可区分。
- Web 既有 `memo_to_markdown` 单测（列表 E-17/
  codeBlock/callout G3/video+music 文件形）经
  门面继续守；门禁锁同批改判注血统：
  verify_rustweb §89（core 定义恰一+往返/分叉/
  卡注入测在位、Web 门面消费、非卡臂零残留）、
  verify_ios EX217-6/12（层级/MD 臂锁迁 core
  面、Swift 锁门面委托+卡臂登记+非卡臂零残留；
  任一旧臂复活对应锁即红）。

已落件避让（Phase 3b A6 导出可达 5 件，main
`fe6a577`）：ZIP 写出 `build_zip` 本批不碰；
`md_wrap_marks`/`md_quote_lines`/
`join_md_document`/`safe_http_only_url` 合流后
由 `export_md` 直接消费（本地同规副本删除，
video URL 门改走 `safe_http_only_url` core 口径：
大小写不敏感 http(s)、混淆串拒绝），iOS 卡臂
`wrapMarks` 改消费已落 FFI `mdWrapMarks`。
剩余面即块臂整链拼装（A6 登记不可达面），
本批以原始块 JSON 输入模型 + 分叉裁定收口。

## 5. 门禁结果

合流后（隔离树 merge main `fe6a577`）复跑：

- `cargo test -p moment-core`：167 过 / 0 败
  （含 export_md 6 测与往返探针）。
- `cargo test -p moment-ffi`：18 过 / 0 败（含
  `export_markdown_ffi_contract` 与 checksum
  契约表 73 项）。
- `cargo test -p moment-web export`：20 过 /
  0 败（E-17 列表/G3 codeBlock+callout/video+
  music 文件形经门面守）。
- `verify_docs`：全绿（DOCS §三重生成 reports
  552 + archive 147、契约环境交叉比一致）。
- Swift 真链路宿主实跑：门面 bindings +
  libmoment_ffi 链接运行，标题/标记/卡注入/
  非法 JSON 空串全过（MD_SWIFT_FFI_PASS）；
  `MomentExportMarkdown.swift` swiftc -parse 过。
  iOS 整包构建/真机未跑（未出包）。
- verify_rustweb §89 与 verify_ios EX217 改判
  锁已入脚本；全量 verify_rustweb/verify_ios
  待合流树统一跑（同树另两线在飞）。

## 6. 合流账

merge main `fe6a577`（含批一 `c0102e1` 与
Phase 3b）冲突 4 文件，皆本批面：

- `MomentExportMarkdown.swift`：取门面版，卡臂
  `wrapMarks` 改消费已落 FFI `mdWrapMarks`。
- `editor/export.rs`：取门面版；main 旧 MD 臂
  改动（md_wraps/join 消费）被整链下沉取代，
  HTML 臂已落件（safe_http_only_url）自动合流
  保留。
- `export_text.rs`：取 main 版（A6 五件）+ 头注
  更新为整链已下沉。
- `ffi/src/lib.rs`：并集（main 72 项 + 本批
  `export_markdown_json` = 73 项），bindings
  重生 diff 纯增量（+29/+11 行、零删除），
  checksum 30654，计数面（WORKFLOW 4.4/
  ARCHITECTURE/TESTING/verify_ios [6]/DB208-4）
  同步 73。
- `export_md` 改消费已落件 `md_wrap_marks`/
  `md_quote_lines`/`join_md_document`/
  `safe_http_only_url`，本地同规副本删除；
  `build_zip` 不碰。
