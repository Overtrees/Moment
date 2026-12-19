# 原子身份与 children 标记保真（登记项 I4，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-reg-i4-atom-identity`，基线 `fix/ios-mix-head-bold` @ `3cf44fad`，独立 worktree `~/workspace/Moment-mix-reg-i4`，提交推远端、不合 main。卡块冻结未碰；避开 caret/permission/backup/repro 文件面。

## 定性与根因

登记两项同属“原子被当纯文本压平”机制，双端同病：

1. **子编辑草稿压平 children 标记**：iOS `openAtomEdit` 原以 `atomBodyText` 纯文本作草稿，`commitAtomEdit` 经 `atomWithBody` 整段写 `children=[{text:draft}]`；Web `openAtomEditor` 原取面 `textContent`，`atomEdit` 提交原写单文本节点。children 的 bold/italic/code/strikethrough/underline/link/highlight 键开一次子编辑即丢，哪怕未改；面内手打 `**粗**` 亦恒字面。iOS `InlineAtomFace` 与 Web 编辑面 `atom_html` 原只绘纯文本，children 标记不渲染，iOS 缓存键亦不含标记信息。
2. **选区含既有原子时压平/吞身份**：iOS `markRunRange` 原给原子 run 加标记键，但 `childrenFrom` 原子臂忽略额外键，标记静默丢；formula 选区含原子原走字面 `$￼$` 包裹留骨架；原子 act 选区包原子原以 `plainRunSubstring` 展开压平入新原子正文；forge 整段原以 `expandedText` 压平入新原子。Web 高亮 `<mark>` 罩原子时 `mark_to_literal` 原下钻原子 children 改子文本、无文原子整枚被吞；链接罩原子原解析成 `link children=[atom]` 嵌套后 fold 压平；选区半罩原子面时 `extractContents` 克隆半枚 `data-mn-atom` span，回收成双原子或压平。

## 统一根治机制

- **草稿走字面标记口径**：文本型原子 children 标记折为字面草稿（粗 `**`、斜 `*`、删 `~~`、码 `` ` ``、下划线 `<u>`、链接 `[文](url)`、高亮 `==`），提交经 core MD 行内解析物化回标记 children；面内手打标记同路成形。core 单源 `atom_children_to_draft` / `atom_body_draft` / `draft_to_atom_children` / `is_text_atom_type`（`inline_atom.rs`）；iOS 编码镜像 core 口径，解析复用既有 FFI `inlineAtomMdLineChildrenJson(line:)`（core `md_line_to_children` 单源），不新增 FFI。
- **型别分流**：文本型 quote/callout/heading/todo/bulleted-list/numbered-list/imageTextRow 及别名 heading1/2/3、bulletList、numberList 走标记草稿；字面型 codeBlock/mathBlock/formula 与无内文型 divider/image/gallery 草稿恒纯文本/说明，不解标记。列表取首项 children，媒体 caption 优先。
- **未改草稿捷径**：草稿与原草稿逐字相等时不回写 children，原节点逐字保（含未知 typed 子节点与链接 id），只换变体/级别/勾选/起始号。双端同口径，Diag 记 `EDIT atom draft commit … unchanged=`（iOS）/ `inline atom draft … unchanged=`（Web）。
- **草稿解析逐行否决保字**：解析出嵌套 typed 节点时不许嵌套入原子；整行被块骨架吞没（如 `# 题`、`> 引`、`- 项` 解析为空）时该行回字面文本节点。不吞字、不嵌套。行间 `\n` 落文本，相邻同标记合并。编码首尾空白移出包裹、多行逐行包裹；code 含反引号双定界、core 以反引号起止加空格 padding，双端同口径。
- **面渲染标记**：Web 编辑面 `atom_html` 文本型内文按 children 标记出元素，并加 `data-mn-atom-draft` 属性供浮层取草稿，JS 不再取 `textContent`；iOS 面按 children 分段渲染 bold/italic/code/strike/underline/highlight/link，`==…==` 字面高亮剥定界涂底、未闭合原样，缓存键加入草稿形防撞缓存。callout 标题领起、todo 勾选删除线、heading 字阶、imageTextRow 次级色等既有面形保留。
- **选区保身份语义**：标记只套文本段，原子内部不套、不压平、不吞、偏移不变（iOS `markRunRange` 跳原子 run 并记 `EDIT mark sel-atom-preserve … atoms=`；Web core `mark_to_literal` 与 `<a>` 解析遇原子分段，文本段加 `==`/成链、原子作同级）。原子 act 选区含原子时不消费选区，新原子以种子文插选区首（沿 table `sel-atom-preserve` 先例）；forge 整段含原子否决保原文（沿 Web `op_md_apply` 先例），多段 span 非 paragraph 含原子段逐段跳过并计 `atomSkipped`；formula 选区含原子否决并回投原选区。Web JS 包裹前 `expandRangeToAtoms` 把半罩选区扩至整原子（标记与链接两路）。
- **物化升格同机制收口**：骨架行正文不再 `stripDelims`/`strip_literal_delims` 剥定界丢标记语义，改经草稿物化落标记 children（iOS `atomFromDraft`、Web `draft_to_atom_children`）；callout 头行 raw 入 body。Web callout 物化后偏移按新原子 `plain_text` 可见长推进，不按含定界符 raw 长推进。退役函数零残留（grep 实证）。

## 型别覆盖账

- 子编辑草稿：文本型全型（quote/callout/heading/todo/双列表/imageTextRow+别名）标记往返；字面型 codeBlock/mathBlock/formula、无内文型 divider/image/gallery 纯文本不解标记。
- 标记型：bold/italic/strikethrough/code/underline/link/highlight（core 无 highlight 字段，现行以字面 `==…==` 存文本；iOS highlight 键折 `==`）及组合粗斜/粗码/下划粗。
- 选区套用：iOS 标记/link 跳原子、formula 否决、原子 act 不消费选区、forge 单段否决+多段跳过；Web mark/link 分段保身份、半罩扩整原子，原子 act/forge/formula/divider/table 既有保身份路无同病。

## 验证与止损账

证据层分档，不互相冒充：

- **core 单测绿**：`cargo test -p moment-core --lib atom_draft_marks_roundtrip` 1 passed（逐标记往返、手打物化、多行与首尾空白、骨架/嵌套否决保字、型别口径、组合标记）；`cargo test -p moment-core --test inline_editor -- atom` 2 passed（新 `mark_wrap_over_atom_preserves_identity`：mark/b/a 三罩法下 quote+divider 身份与 children 逐字保、面含 `<b>引粗</b>` 与草稿属性、高亮文本段落 `==甲==`/`==丙==`；既有 `opaque_atom_roundtrip_fidelity`）。既有 `merge.rs` duplicated attribute 警告与本线无关。
- **Web 编译绿**：`cargo check -p moment-web`（`CARGO_BUILD_JOBS=1`）通过，64 条既有警告非本线引入；`node --check apply.js` 通过。
- **iOS 静态绿**：`verify_ios_static.sh` **STATIC ALL PASS**。新增 MIXHEAD-23..34 锁（草稿编码/解析否决/未改捷径/面渲染缓存/标记跳原子/formula 与原子插入保身份/forge 否决与 span/物化升格/Web 草稿属性与扩选区/core 草稿往返/core 包裹身份/Web 物化）；既有 MIXHEAD-9、MIXHEAD-17 随机制整替改判并注血统。**负对照**：基线 `3cf44fad` 旧代码跑新锁，MIXHEAD-23..34 全红；当前树全绿。Swift 六文件 `swift-frontend -parse` 通过（仅 parse，非完整编译）。
- 止损门逐项：保真零损毁（未改捷径+往返断言）、往返（core 单测）、身份不丢（core 集成测试+静态锁）均过，未触发登记停线。

## 未闭与登记

- 未知 typed 子节点嵌在原子 children 内：未改草稿保真；编辑草稿后压平为文本，Diag 记 `unchanged=0`。
- 存量字面标记住在原子 children 文本里（如 `**粗**` 未经子编辑）：面仍字面，Web/iOS 一致；进子编辑提交即物化。不做存量批量迁移。
- forge 整段含原子由“原子化压平”改“否决保原文”为行为变更，Diag 可读（`EDIT md forge veto … atom-identity`，多段带 `via=span` 并计 `atomSkipped`）。
- 空草稿整删判据沿用 trimmed 空判据；草稿只含定界符（如 `** **`）trimmed 非空，不整删。
- 列表未改且首个 list-item children 缺失的存量异常形：草稿为空串，写回落空文本子节点，不物化标记；未单独设保形分支。

## 同触面点名（供协调合流，本线不预合）

- **I1 highlight 字段**（分支 `fix/mix-reg-i1-highlight` @ `29d507d9`，派单时点）：core 现无 highlight 字段，本线高亮以 `==` 字面往返、iOS highlight 键折 `==`；I1 合入后 core 编码/解析与 iOS 折法须对账重编。
- **I2 lang**（分支 `fix/mix-reg-i2-fence-lang`）：同触 `dispatch.rs`、`apply.js`、`ops.rs`、`inline_atom.rs`，合流对账。
- **I3 文法解析器**（分支 `fix/mix-reg-i3-mark-grammar`）：同触 `inlineMarkSpans` 面；本线草稿解析复用 `md_line_to_children`，与 I3 文法收口对账。
- **MIXHEAD 占号**：派单称已至 22，本树基线实查只有 MIXHEAD-1..18；本线占 **23..34**，I2/I3 并行可能占 19–22，合流协调重编。

## 未验

Swift 完整编译、Actions 严格 27.2 模拟器整档、子编辑标记往返真路径、选区含原子套标记真路径、forge 否决真路径、面渲染修复前后同景截图、Web 探针真序列、真机终判——均未验，不得记已验。合流后按常设门整档验证再出包。
