# 字数口径改判双端同改线报告（fix_wordcount_all_text_20261205）

> 状态：证据层历史记录（本线收口时点快照）；现行口径以各主题现行文档为准。
> 结论状态：现行

缘起：0.9.119 装机判读中《装修踩坑清单》（全待办篇）标题胶囊显示「共 0 字」——根治线普查定性为现行口径真值非缺陷（只计顶层 paragraph），上呈用户裁决；用户 2026-12-05 14:31 裁定：**字数计入待办等全部文本块、双端同改**。本线双端同批落地。

基点：原生 release/0.9.119/120 线 release/0.9.120 @ 5c619994（分支 fix/wordcount-all-text-20261205，worktree ~/workspace/Moment-wordcount）；Web refactor/web-editor-text-run-20261205 @ 21d05544（S2 尖 72ea0537 之上单独成笔，不混 S3，worktree ~/workspace/Moment-webrun）。

## 一、口径定义（全文，双端同规、逐字同值）

**字数 = 文档全部「文本块」的纯文本长度之和。**

1. **计数集（计入）**：
   - `paragraph`（含 MD 源码段——仍是 paragraph，取源码文本）；
   - `heading`、`quote`、`todo`（勾选态无关、文本全计）、`callout`（正文）、`codeBlock`（代码源码文本）；
   - 列表项：`bulleted-list` / `numbered-list` 的 `list-item`，含嵌套列表递归全计。
2. **不计**：`divider`、`image`、`gallery`、`video`、`musicCard`、`link-card`、`imgTextCard`、`imageTextRow`、`attachment` 及其余一切原子/卡片块——即使带 text/caption/meta 文本载荷也不计；`callout` 型式标题为 i18n 固定文案（双端均由 calloutType 派生、不入文本载荷）、非用户文本，不计；备忘标题不计（沿旧规）。
3. **取文本**：块的纯文本——行内标记（粗/斜/下划线/删除线/行内代码/高亮）去除后的全部文本内容，链接取其文字。不再取「首叶子」（旧 Web quirk 退役，见差异账）。
4. **算法**：逐块纯文本去掉 `\n` 后，按 UTF-16 码元数计长（JS String.length 口径：BMP 字符 1、星光平面字符 2），全篇求和。空格、标点、全半角一律按码元计——**与旧规逐字一致，只扩块集、不改算法**。
5. **消费面同点**：编辑页标题胶囊 meta、导出文档页眉 meta、多选导出列表副行——双端全部经各端单一计数函数（原生 `EditorModel.wordCount(of:)`／Web `model::char_count`，Web 导出面 `export_char_count` 转调同点、原生导出面本就共用同点）。

**与旧口径差异账**：
- 旧编辑页口径（双端）：只计顶层 paragraph（原版 editor.js:2454 同源，F7 A-2）。全待办篇 0 字即此口径，本次改判扩集。
- 旧 Web quirk (a)：只取 paragraph **首叶子**文本（原版如此）；原生无叶子分段模型、按整段计——F7 A-2 登记的双端余差。新口径统一整块纯文本，余差销账；带行内标记的段落 Web 侧计数较旧值增加（首叶子外文本补入），属统一的预期变化。
- 旧 Web quirk (b)：导出面 `export_char_count` 另加 link-card 渲染 textContent（原版导出 DOM 解析口径，混排夹具旧账导出 252 = 编辑页 233 + 链接卡 19）。与「原子卡块不计」冲突，随统一整段退役——导出字数与编辑页同值。

## 二、原生节

**普查**：块型文本载荷——文本块经 BlockState.text（children 文本节点拼接、行内标记为独立键不入文本）；列表块本体无文本、子项在 itemStates（list-item 状态，text 为自身行内文本）、嵌套列表在 nestedList 递归；imgTextCard/imageTextRow 的 text 在 node.text/caption（卡片载荷，按定义不计）；callout 标题 `calloutTitle` 为 Lang 派生固定文案。消费方：MomentEditorHeader meta 行（editor.meta_line）、MomentExportContext（编辑页导出 + 首页多选导出，均经 `EditorModel.wordCount(of:)` 单点）；无 Diag 字数记行（双端皆无，不新增——字数是纯派生呈现、无决策分支）。

**落码**（MomentEditorModelHistory.swift）：`wordCount(of:)` 单点内改三分支递归——isList → itemStates 递归；list-item → 自身 text + nestedList 递归；isText（paragraph/heading/quote/todo/callout/codeBlock）→ text；余（原子/卡片）→ 0。取长沿旧规（去 \n + utf16.count）。 docstring 改判注全。

**断言（R51）**：verify [148] PD148-1 同批改判（注血统）：锁三分支在位（isList / "list-item" / isText）+ utf16.count + 旧 `type == "paragraph"` 单集过滤形态缺席（负对照防旧口径回潮）。行为面（全待办篇 = 待办文本真值）原生无本地可执行测试架，归装机判读（见 §四）+ Web 同规单元测试互证（§三）。

**验证**：本机静态门 STATIC ALL PASS（含改判后 [148]、[249] 等全组）；改动文件 MomentEditorModelHistory.swift 以 build-app2.d/08 原参数 primary 真编译（-primary-file 本文件、全模块文件面）exit 0、零 error。

## 三、Web 节

**普查**：计数面在 rust/apps/web/src/editor/model.rs `orig_char_count`（editor.rs:531 编辑页 meta 消费）；导出面 export.rs `export_char_count`（layers.rs 导出文档页眉 ×2、list.rs 多选导出副行 ×1 消费）。Node.plain_text() 为递归纯文本（链接子节点文字含在内、与原生 runs 拍平口径一致）；列表 plain_text 递归天然含嵌套项。

**落码**（单独成笔、不混 S3）：
- model.rs：`orig_char_count` 整段替换为 `char_count`——计数集过滤（paragraph/heading/quote/todo/callout/codeBlock/bulleted-list/numbered-list）+ plain_text 去 \n + UTF-16 求和；docstring 改判注全。
- editor.rs：import 与消费点改名 char_count。
- export.rs：`export_char_count` 改为转调 `super::model::char_count(doc)` 单行；`link_card_count_text` 整段删除（grep 零残留：fn 与调用形态双零，余注释血统行）。

**断言（R51）**：
- 单元测试新组 char_count_tests（model.rs）：`all_todo_doc_counts_todo_text`（全待办篇 = 11，旧口径为 0——改判头条真值锁）、`all_text_blocks_count_with_utf16_and_newline_rules`（全集混合 = 30：含 emoji 按 2、\n 去除、嵌套列表递归）、`atomic_cards_and_empty_doc_count_zero`（负对照：image/gallery/divider/imgTextCard 带 text、link-card 带 meta 标题皆 0；空文档/空段落 0）。
- verify_rustweb 新节 **§80**：锁 char_count 单点与计数集/算法锚、旧 orig/link-card 代码形态零残留、编辑页与导出面同点、单元测试三组在位。§80 python 段单跑 PASS、bash -n 过。

**验证**：本机冷构建实跑——`cargo check -p moment-web --tests -j1` 零 error（warnings 均为存量、与本改动无关）；`cargo test -p moment-web -j2 char_count` **3 passed / 0 failed**（三组新测试全过，余 150 项过滤）。verify_rustweb §80 python 段单跑 PASS；全量 verify_rustweb 与 cargo test 全量（150 项）归批七合流批在 tree 跑（本线不抢 tree 令牌）。probe_undo_granularity 的字数夹具为纯 paragraph（hello world = 11），新旧口径同值、不受影响。

## 四、装机/上线判读法（组版与批七部署后）

1. 原生：开《装修踩坑清单》（全待办篇）→ 标题胶囊「共 N 字」N = 全部待办行纯文本 UTF-16 总长（不再为 0）；开《周末看展记录》→ N 含标题块与段落（较旧值增加 = 标题/待办等补入 + 首叶子余差销账分量）。
2. Web：同篇编辑页 meta 与导出文档页眉字数三面同值；含 link-card 的篇导出字数不再多出链接卡渲染文本。
3. 负对照：纯图片/画廊篇仍 0 字；空篇 0 字。

## 五、四维

- 实时性：字数恒为渲染时派生（原生 @Published 块集、Web doc 快照），无缓存驻留，改判即时全消费面同值。
- 准确性：双端同一定义、同一算法（UTF-16/去 \n），计数集逐字同规；首叶子余差销账后双端同篇同值。
- 完整性：计数集覆盖全部文本块含嵌套列表递归，不漏不重（列表本体不带文本、只经子项计一次；原生 list-item 自身文本与嵌套分开计、Web plain_text 递归同果）；原子卡块零计入。
- 可靠性：纯函数无副作用、无失败面；断言双端在位（原生 PD148-1 改判锁 + Web §80 + 单元测试三组），旧形态负对照防回潮。

DOCS 索引重生成归合流批（组版版本笔同批）。
