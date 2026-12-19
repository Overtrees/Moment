# 登记线 I 五子线合流汇总（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据

分支 `fix/mix-registered-parallel`，基线 `fix/ios-mix-head-bold` 3cf44fad，不合 main、不部署、不出包。合流顺序 I3（fast-forward 底座）→ I1 → I2 → I4 → I5，冲突逐处语义解、不整边取舍。证据层：iOS 静态门禁 STATIC ALL PASS（每合一支复跑）+ 定向 cargo 小单测（jobs=1）；Swift 编译/模拟器/Web 探针/真机终判/全量整档未验（见「未验项」），不得记已验。

## 各子线定性与提交

| 线 | 定性 | 子线尖端 | 合流提交 |
|---|---|---|---|
| I3 文法单源 | iOS/Web 两份移植标记文法盲区（__/_/***、嵌套、转义、链接/脚注跨度）与 stripDelims 升格丢标记；新建 core mark_grammar/mark_children 单源，双端物化/涂装共读 | ec7c7e0b | fast-forward 作底座 |
| I1 highlight 字段 | Web Node 无 highlight 字段、存量字段反序列化即丢；core Node.highlight 字段规范形 + 字面 `==` 双读不迁移，双端同批消费 | 29d507d9 | e1a31fb6 |
| I2 围栏 lang | core Attrs 无 lang 位、围栏 info 物化丢失；attrs.lang 字段化全链（归一单源/MD 头形/物化升格 forge/子编辑 chip/面/导出/PDF） | 84bf9f68 | 3a3c85c8 + 99509dff |
| I4 原子身份 | 子编辑草稿纯文本压平 children 标记、选区套用压平/吞既有原子；草稿字面标记往返 + 未改不回写 + 套用跳原子/forge 否决保身份 | 03d5972c | 8fc8b277 |
| I5 剪贴板/打开物化 | 剪贴板只写展开纯文本丢原子身份、未聚焦导入存量不物化；双端同 schema 结构化载荷 + 打开时有界批量物化 | 5dd9bcf4 | 2887e39f |

各子线机制、止损账与负对照细节见各自报告（fix_mix_reg_i1_highlight / i2_fence_lang / i3_mark_grammar / i4_atom_identity / i5_clipboard_materialize，均为 20261214）。合流后五支尖端均为本分支祖先（merge-base 实测）。

## 合流冲突解法（语义账）

- **I1×I3**（ops.rs/verify 11/DOCS 三处 UU）：Web marked_child_nodes 开 `marked_children(text, true)`，frag_nodes 叠加 MarkKind::Highlight→n.highlight、定界符段剥除、相邻合并比较补 highlight，highlight-only 片段构成物化变更；I1 旧 literal_mark_spans/strip_literal_delims 扫描退役零残留（文法 core 单源、字段落位归 I1），MIXHEAD-21 改判注血统。骨架升格行内 `==` 由字面双读改落字段 children，mix_materialize_expand_f3 断言同批改判（标题 plain 去定界、children highlight=true）。iOS markedChildren 本就 highlightField=true，与 runs 键对账无改。
- **I2×I1/I3**（AtomKind/LibraryTypes/export.rs/verify/DOCS）：makeAtomNode/makeInlineAtom 签名 children+lang 双位并存，列表 children 保 I3 标记构造；I2 在旧 AtomKind 物化本体的 lang 收字段随 I3 迁入 Handoff（codeLangs 计数 + Diag `langs=` 与 grammar=core-mark 并记），旧物化本体整段不回迁；Web 导出 codeBlock data-lang 面与文本型原子递归渲染并存；MIXHEAD-17/18 取 markedLinesKids + lang 字段判据，FENLANG-4 改判指 Handoff。MomentAtomKind 合流后 717 行（I3 迁出物化），未超体量锁。附带修复 99509dff：I2 物化 lang Diag 加 wasm32 守卫（host 单测触 wasm-bindgen 崩，I2 未跑 Web 单测的缺口，合流定向测实证后根治）。
- **I4×I1/I2/I3**（10 文件 UU）：atomWithBody lang+children 双位、AtomEditState origDraft+lang 并存、MdFace 缓存键 lang 与草稿形双入、lib.rs 导出表并集（含 code_lang）。core 草稿编解码补 highlight 字段（Marks 构造/包裹序 == 在 code 外、合并比较、往返断言改字段形；I4 原以 `==亮==` 字面住文本，I1 后字段规范形）；make_code_atom 测试补 lang 实参。forge 含原子否决（I4）取代 I2 keepLang 原子化路——lang 随原原子保，FENLANG-4 改判注血统。升格正文构造归 I3 markedChildren/marked_lines_nodes（Web 同归 marked_child_nodes），I4 atomFromDraft/draft 物化升格路退役删除、MIXHEAD-30/34 改判；草稿往返/未改捷径/选区保身份语义不变。inline_html 只留 is_atom_node 分段（链接罩原子），mark_to_literal 字面路随 I1 退役零残留，MIXHEAD-33 改判。草稿扩展（atomDraftText/atomChildrenFromDraft/atomEditNode/selContainsAtom）自 Handoff 迁 MomentAtomKind 按作用归位（Handoff 已载 I3 物化本体 917 行、AtomKind 965 行、SlashDetect 压缩注释至 998 行，体量锁 1000 无豁免全过）；atomEditNode 补 lang 位透传 atomWithBody。
- **I5×I4/I3**（verify/DOCS UU，余自动合）：ops insert_cols 结构化载荷切列与物化单源无冲突自动合；clipmat highlight 回裹 `==` 字面路退役——字段双端同名逐字透传落 Node.highlight，Web 剪贴板提取 MARK 元素落 marks.highlight，断言改 clipmat_highlight_field_passthrough。打开物化/粘贴 splice 复用 materializeMixSegment/materialize_mix_inlines 单点，自动承接文法+highlight+lang。
- **DOCS.md** 每支冲突均以 scripts/gen_docs_index.py 重生成索引解决，五报告全入索引（reports 733 份，含本汇总重生成后 734 份）。

## FFI 账

FFI 契约断言 98→100（DB208-4 静态锁计数 100 在位）：I3 新增 inline_mark_spans_json（checksum 42690）/marked_children_json（51582）两条，bindings moment_ffi.swift 纯新增 35 行；I1/I4/I5 增 0。I2 export_code_block_html 签名与 doc 注释未动（checksum 31404 不变）、FFI 委托 core 传 lang=None，iOS 导出侧有界注入 data-lang——透传 lang + bindgen 重建整替注入仍登记未闭（见下）。checksum_contract_matches_bindings 定向单测 1/1 绿。

## 验证（证据层分档）

- iOS 静态门禁 verify_ios_static.sh：每合一支复跑，终态 STATIC ALL PASS（含 MIXHEAD-13..34、MARKGRAM-1..6、FENLANG-1..9、CLIPMAT-1..8、DB208、SZ216 体量锁）。
- 定向 cargo（CARGO_BUILD_JOBS=1）：moment-web mix_ 6/6、clipmat 6/6；moment-core mark_ 7/7、highlight 2/2、code_lang 2/2、atom_draft_marks_roundtrip 1/1、inline_editor mark_wrap_over_atom_preserves_identity 1/1；moment-ffi checksum_contract 1/1。JS core.js node --check 过。
- verify_docs.sh 全绿（本汇总入索引后复跑）。
- 未跑：全量 cargo/wasm 构建/整档探针 verify_live（内存约束 + 合批口径，留统一整档）。

## 未闭登记（汇总各子线 + 合流新增）

- I1：双端同批上线约束（旧 Web 回存丢 highlight 标记、文本不丢）；表格/多行围栏豁免行内 `==` 逐字保留。
- I2：callout 自定义标题 + 折叠符字段化（建议复用 Node.title，方案见 I2 报告）；FFI export_code_block_html 透传 lang + bindgen 整替 iOS codeHtml 注入；子编辑面板自由文本输入任意语言；MD 原子头形保留语法边界。
- I3：交叉嵌套/四星串/同型嵌套启发式边界（字面保真不丢字）；wiki/sup/sub 不在文法型集；repaint FFI 跨度无缓存与嵌套属性重叠重涂，待模拟器量测；Web numberList 起始号恒 1 观察登记。
- I4：未知 typed 子节点编辑草稿后压平（未改保真）；存量字面标记住原子 children 不批量迁移；forge 含原子否决为行为变更（Diag 可读）。
- I5：表格/多行代码豁免行拆段渲染止损登记（先裁回并语义）；拖放未接结构化载荷；超预算存量段打开不物化留提交边界；字面宿主结构化粘贴回落纯文本。
- 合流：MomentEditorModel.swift 999 行、MomentAtomKind.swift 965 行贴顶，后续加行须先拆/压。

## 未验项

Swift 完整编译（Actions 严格 27.2 整档）、模拟器真路径（升格标记面/子编辑草稿往返/选区套原子/chip/剪贴板粘回/打开物化，修复前后同景截图）、Web 探针真斜杠与 copy/paste 真序列、真机终判——均未验。合流后按常设门整档验证再部署/出包，不得以本汇总记已验。
