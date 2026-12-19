# 行内原子旧版本降级止损门实测（任务 30，2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/inline_atom_gate_rerun_20261209.md 取代

问题：引用+callout 行内原子一期（评估见任务 29 报告）若落盘为
`paragraph.children` 内嵌 `{type:"quote",children:[{text}]}` /
`{type:"callout",calloutType,children:[...]}` 与普通文本混排，
旧版本读到该文档会不会吞文本、崩、或保存时丢节点。
本文只测不落产品码；探针两件随分支：core
`rust/crates/core/tests/inline_atom_gate_probe.rs`、Web
`tools/atom_gate_probe.mjs`。

## 判读结论：不过门

判读标准：内容不丢、不崩、保存往返不吞 = 过门（呈现降级可接受）；
任一面吞文本或保存丢节点 = 不过门。

- **iOS 面吞文本 + 保存丢节点（最重）**：编辑页游程不显示原子
  文本；只要编辑该段并保存，原子节点连同其文本一并从落盘 JSON
  消失。HTML 导出同样丢原子文本。
- **Web 面保存丢节点（文本保）**：编辑页压平显示全部文本、不崩；
  但编辑该段保存后，quote/callout 节点与 calloutType 被压成单个
  文本节点——文本全保、原子身份全丢。
- core 反序列化/plain_text/搜索/MD 导出/HTML 行内面：文本全保、
  不崩，呈现压平。

即：旧版本「只读打开」大体安全（Web 全显、iOS 隐字），但任一端
编辑过该段，跨版本往返即损毁原子结构（iOS 连文本一起损毁）。
一期若要上，须先给旧版本面做保真改造（至少 iOS runsFrom/
flushedNode 与 Web 编辑折字面），或接受「旧端编辑即降级为纯
文本、iOS 编辑即丢字」的产品裁定——后者含丢字，不建议。

## 构造与旧版本口径

构造文档（两探针同形）：标题「原子门探针」，单段落 children =
文本「前文甲」+ quote 原子（子文本「引用乙独有词」）+ 文本
「中段丙」+ callout 原子（calloutType=warning，子文本
「标注丁独有词」）+ 文本「尾文戊」。

旧版本 = main 7ac2fc5f（0.9.132 / 生产戳 8af53d25c4 同代）。
Web dist 在本 worktree 现构建（build.sh，wasm 哈希
moment-web-681359d11d 与主树 dist 逐字同名同大小 4493677 B）。

## 逐面证据

### 1) core 反序列化 → plain_text / 搜索 / 摘要

core 探针实测（cargo test -p moment-core --test
inline_atom_gate_probe，1 passed）：

- 反序列化→再序列化：quote/callout 节点、calloutType=warning
  原样保留（Node 递归形，model.rs:251 plain_text 递归拼接）。
- plain_text = 「前文甲引用乙独有词中段丙标注丁独有词尾文戊」
  全含、序对。
- 搜索 search_matches：「引用乙独有词」「标注丁独有词」及跨
  原子边界短语「甲引用」「词中段」「词尾文」全命中；不存在词
  负对照不命中。消费面同源：Web 列表 list.rs:240、存储
  storage lib.rs:1365 均走 core search_haystack/search_matches
  （search.rs:77/140 walk_node 递归 children）。
- 摘要不含原子文本：双端摘要取材均为「段落首个子节点 text」
  （Web list.rs:99 summarize_uncached；iOS
  MomentHomeDerive.swift:124 paraFirstTexts），本构造摘要 =
  「前文甲」。此为既有首子取材口径（多 run 普通段同样只取首
  run），非原子特有吞字；但段首即原子时该段摘要为空、回退
  标签/空文案。标签扫描取材（Web list.rs:82 para_inline_text、
  iOS paraPlainTexts:162）只拼直属文本子节点，原子内标签不检。

### 2) core 导出 MD / HTML

- MD（memo_to_markdown，export_md.rs:130；行内折回
  inline_node_md:532 对无 text 节点递归 children）：导出正文
  「前文甲引用乙独有词中段丙标注丁独有词尾文戊」——文本全保，
  引用/callout 面压平为行内纯文本，无标记残留。
- HTML 行内面（inlines_to_html，inline_html.rs:174；write_node:182
  无 text 时递归 children）：段落 HTML 同上压平全保。Web
  block_html（editor/export.rs:1140）段落臂即此消费点。
- iOS HTML 导出例外（见 §4）：取材 b.runs，原子文本丢。

### 3) Web 渲染与编辑保存往返（本地 dist 探针实测）

探针：同源播种页以旧全量键形态写 IDB（memos_json 信封
{version:1,memos:[...]}），?backend=idb 面打开（编辑保存逻辑
与默认 SQLite 面同路，IDB 面可直接读回落盘 JSON；默认面首轮
亦实测呈现一致、IDB 镜像含原子原文）。

- 列表：标题可见，摘要含「前文甲」，不含两原子文本（首子
  取材，与 §1 一致）。
- 编辑页：五段文本全显，段落 DOM 为
  `<div class="blk-p ed-line" data-bid="p1" data-btype="paragraph">前文甲引用乙独有词中段丙标注丁独有词尾文戊</div>`
  ——压平纯文本、无引用/callout 面、不崩。机制：游程 RunLine
  （editor/render.rs:336）填充 inlines_to_editor_html_painted，
  core fold_node_literal（inline_editor.rs:152）对无 text 节点
  递归子文本。
- 编辑保存往返：点进段落尾键入 Z，Diag「EDIT input sync
  applied」「IDB save_memo ok up=1」后读回落盘 JSON，children
  变为单个文本节点
  `[{"text":"前文甲引用乙独有词中段丙标注丁独有词尾文戊Z"}]`
  ——quote/callout 节点与 calloutType 全丢，文本全保。core 探针
  同路复证：editor_html_to_inlines（inline_editor.rs:354）回收
  结果 quote=false callout=false calloutType=false。
- 未编辑该段时：落盘原样含原子（首轮默认面 stored 读回与
  core 再序列化双证）。
- 附带代码层登记（未实测触发）：只读 BlockView 的 InlineNode
  （blocks.rs:320）对非 link 型节点只读自身 text、不递归
  children——段落不经此面（编辑页走 RunLine），但若未来有
  只读预览面复用 BlockView 渲染段落，原子文本将不可见。

### 4) iOS 代码层（未跑模拟器注入，纯函数链定性）

未做模拟器注入：下列均为确定性纯函数/取材链，代码层即可定性，
行号为 main 7ac2fc5f 现行文件。

- 呈现吞字：BlockState 初始化 joined 只拼直属子节点 text
  （MomentLibraryTypes.swift:199），runs = runsFrom(children)
  （:214）；runsFrom（:238）只收带 text 的子节点与 link 子节点
  拍平，quote/callout 原子（无 text、非 link）整节点跳过。
  段落经 BlockRow isText 分支（MomentEditorBlockRow.swift:523）
  进 BlockTextView/游程，文本源即 runs——编辑页只显
  「前文甲中段丙尾文戊」，原子文本不可见。不崩（无强制解包
  路径命中原子）。
- 保存丢节点且丢字：flushedNode（:262）以 runs 与原始
  runsFrom 结果比对——未编辑该段时 runs 未变、原始 children
  原样带回（原子保）；一旦编辑该段（runsChanged），children
  整表换成 childrenFrom(runs)（:331，只产文本/link 节点），
  原子节点及其文本一并消失落盘。
- 导出：MD 走 flushedNode 原始 JSON → core memo_to_markdown
  （MomentExportMarkdown.swift:17），未编辑时文本压平全保；
  HTML 段落臂 inner = ExportInlines.html(runs: b.runs)
  （MomentExportBlocks.swift:135），原子文本丢。PDF 绘制面
  同走 runs 取材（未逐行核，登记待一期前复核）。
- 摘要/标签：paraFirstTexts 首子取材（同 Web）；paraPlainTexts
  （MomentHomeDerive.swift:162）只拼直属 text，原子文本不入
  标签扫描。搜索走 core（storage/FFI 同源），原子文本可搜
  （§1）——即 iOS 上能搜到、打开看不见、编辑即删。

## 过/不过汇总表

| 面 | 呈现 | 文本 | 保存往返 | 判读 |
|---|---|---|---|---|
| core 反序列化/plain/搜索 | — | 全保 | 节点保 | 过 |
| core MD 导出 | 压平 | 全保 | — | 过 |
| core/Web HTML 导出 | 压平 | 全保 | — | 过 |
| Web 列表摘要 | 首子 | 原子不入摘要 | — | 降级可接受（既有口径） |
| Web 编辑页 | 压平全显 | 全保 | **节点全丢** | **不过** |
| iOS 编辑页游程 | **原子隐字** | **呈现丢** | **编辑保存节点+文本全丢** | **不过** |
| iOS HTML 导出 | — | **原子文本丢** | — | **不过** |
| iOS MD 导出（未编辑） | 压平 | 全保 | — | 过 |

总判读：**不过门**。止损点不在 core（递归形全通），在双端
编辑面取材：Web 折字面压平、iOS runsFrom 跳过 typed 子节点。
一期前置改造清单（供裁定，非本文落码）：iOS runsFrom/
flushedNode 对未知 typed 子节点保真（占位 run + 原样带回）、
Web 编辑回收对原子节点保真（或编辑面原子占位）、iOS HTML
导出取材改原始 children 递归、双端摘要首子取材是否下钻原子。
