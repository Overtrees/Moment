# 线 I3：标记文法盲区换 core 解析器单源（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-reg-i3-mark-grammar`，基线 `fix/ios-mix-head-bold` 3cf44fad，不合 main。登记来源：fix_ios_mix_head_bold_20261214.md 登记未闭「stripDelims 升格正文标记语义丢失；inlineMarkSpans 文法盲区（__/_/***、嵌套、转义、链接/脚注跨度）换 core 解析器另线」，用户 2026-12-14 裁定并行推进。卡块冻结未碰；避开 caret/permission/backup/repro 文件面。

## 方案定性：新建 core 单源模块，不复用 md.rs 预览解析器

通读面：iOS inlineMarkSpans（MomentEditorModelMd）/paintInlineMarks（MomentEditorInline）/stripDelims+emitPlain（MomentAtomKind 物化）/PDF stripLiteralMarks；Web literal_mark_spans/strip_literal_delims/frag_nodes（ops.rs）/push_source_body 涂装（render.rs）；core md.rs InlineSeg 解析树。

- 不复用理由（代码层 proven）：InlineSeg 除 Math 外不带源跨度，物化/涂装要定界符+内文区间；预览语义与物化文法分叉（~~/== stash 内容不递归、链接定义/脚注编号依赖全文上下文、HTML 通道），侵入 4952 行 md.rs 补跨度把预览回归面与物化面耦合。
- 新建 `rust/crates/core/src/mark_grammar.rs`（跨度解析单源）+ `mark_children.rs`（children 构造，按作用拆分、非上帝文件）。型集与预览文法对齐：bold（**/__）、italic（*/_，_ 词内 ASCII 不触发、CJK 邻接可触发）、boldItalic（***/___ 单跨度双标记）、strikethrough（~~）、highlight（==）、code（反引号串等长闭合、内文不解析）、formula（$/$$、内文不解析）、link（[文](url "title")/引用式 [文][label]）、image、footnote（[^label]，定义行不产跨度）、escape（\ + ASCII 标点）。嵌套含同型（**a **b** c**）与异型，depth 记层级、上限 8；代码段内定界符不误闭外层。坐标字符偏移半开区间，全文口径逐行、围栏/$$ 块跳过（旧 iOS 同口径）。
- highlight 只产跨度：字段落位归 I1。iOS children/runs 已有 highlight 键直接落键；Web Node 无字段维持字面 == 双读不丢，marked_children 的 highlight_field 开关即 I1 衔接面，I1 落地翻开关同源。
- 脚注/图片/引用式链接无字段面：跨度产出供涂装骨架弱化，物化/children 保字面逐字不冒充不丢字。

## 双端消费（整替两份移植文法）

- core：inline_mark_spans/inline_mark_spans_line/marked_children 经 lib.rs 导出；FFI 新增 inline_mark_spans_json（checksum 42690）/marked_children_json（51582），bindgen 重生 bindings 纯新增 35 行，契约表 94→96、DB208 计数 98→100 同步。
- iOS 物化：inlineMarkSpans 整替委托 FFI（旧定界符表零残留）；emitPlain 逐格断点叠加（嵌套同格叠键、link 落 _link+underline、escape 剥反斜杠、formula 升原子、脚注/图片/引用式保字面）；stripDelims 删除，升格正文（标题/引用/callout 头行+续行/待办/列表）经 markedChildren/markedLinesKids 落带标记 children；promoteSkeletonAtom 正文不再 lineText 压平（strip runs 逐行 childrenFrom、只留数据键，短引用 markedChildren，code/divider 字面/无文不变）；makeAtomNode/makeInlineAtom 新增 children 位。物化本体自 MomentAtomKind 迁 MomentEditorModelMdHandoff（体量锁 1000：719/929 行）。
- iOS 涂装：paintInlineMarks/repaint/clear 增 boldItalic 双涂双清；骨架弱化 mdSkeletonRanges 自动随新跨度（链接括号/脚注括号/转义反斜杠弱化）；PDF stripLiteralMarks 只剥顶层（depth=0）+boldItalic/link/escape，嵌套递归内文。
- Web 物化：literal_mark_spans/strip_literal_delims 删除，frag_nodes 断点切分叠加（继承模板标记全集、link 落链接节点 url+attrs.url 双写收敛双端读面、highlight 字面）；升格正文 marked_child_nodes/marked_lines_nodes（callout 多行/标题/引用/待办/列表/promote_skeleton_atom 全型）。
- Web 涂装：push_source_body 整替 core 跨度定界符骨架弱化（旧只弱化 $ 与竖线，与 iOS 分叉收敛），竖线代码/公式内不弱化，正文逐字不变。
- Diag 记解析决策：双端物化记行带 grammar=core-mark（iOS EDIT mix materialize … grammar=core-mark、Web 同名记行，host 单测 cfg 隔离 wasm 落盘面）。

## 逐型往返账（断言）

- core 单测 7/7（mark_ 前缀定向）：逐型跨度（**/__/*/_/***/___/~~/==/`/``/$/链接含平衡括号 URL/脚注/图片）、嵌套异型+同型+链接文内、转义、代码/公式不解析、粗体内代码含 ** 不误闭；负对照（散星/空内文/首尾空白/a_b_c/a__b__c/$$ 块/脚注定义行/未闭合/围栏内）；children 标记落键/嵌套叠加/链接节点双 url 位/脚注引用式保字面/highlight 开关双态/公式原子；MD→children→MD 往返（export_md 单源，__→**、_→* 形态归一、标记集不丢，公式导出原子 MD 形 TeX 不丢，粗斜标记集保）。
- Web 单测 3/3 定向：mix_mark_grammar_i3（__/_/*** 物化、嵌套+转义+链接+脚注、升格标题/引用 children 带标记、散星/词内下划线零改动负对照）、mark_delims_painted_i3（定界符骨架 span、转义弱化、散星不弱化）、既有 mix_materialize_expand_f3 不回归。
- iOS 静态门禁 STATIC ALL PASS：新增 MARKGRAM-1..6 锁（FFI 单源/markedChildren 构造+stripDelims 零残留/涂装 boldItalic/PDF 顶层/Diag/升格 children），撞号核查 MARKGRAM 无既有占用；负对照基线旧代码 MARKGRAM-1..6 全红。旧锁改判注血统：MIXHEAD-17（stripDelims→markedLinesKids）、RD253-22（文法表→FFI 单源）、DB208-4 计数 98→100、MIXHEAD 物化源文件随迁 Handoff。
- FFI checksum 契约单测 1/1。

## 性能与组字账

- 复杂度：单行扫描 + 闭合查找，no_close 守卫（已证无闭合的定界符起始下界记忆）使密布未闭合定界符长段近线性不逐个扫尾；断言 2 万组标记（4 万跨度）+ 5 万未闭合串 + 5 万散定界符均正确产出。消费方断点切分 O(跨度×段) 于单行物化面，段长有界于编辑段。
- iOS repaint 每拍 FFI 跨度 JSON 解析（旧 Swift 扫描同频次），长段 JSON 体量随跨度数线性；未做缓存，登记观察（模拟器量测后定）。
- 组字 marked 隔离不回归：提交边界物化 marked 跳过（MIXHEAD-7 锁在位、commitMaterializeMixSegment 未触），repaint markedRange 扣除面未触，文法替换只换跨度来源不换提交边界。

## 与 I1/I2 同触面（协调点名）

- I1 highlight 字段：marked_children(highlight_field) 开关 + Web frag_nodes highlight 字面支 + iOS highlight 落键面；I1 落 Node.highlight 后 Web 翻开关、删字面支，文法层零改动。
- I2（登记项并行）：同触 ops.rs materialize_mix_inner、MomentEditorModelMdHandoff 物化本体、verify 11 号文件 MIXHEAD/MARKGRAM 段、ffi lib.rs 导出面与 checksum 表（新增导出须 bindgen 重生对账）、bindings moment_ffi.swift。合流顺序建议 I3 先行（文法单源为底座），I1/I2 在其上改字段/登记面。
- 观察登记：Web materialize/promote numberList 起始号恒 1（iOS F1 已保 attrs.start），非 I3 面、未顺手改，登记待裁。

## 未闭登记（止损）

- 交叉嵌套（**a *b** c*）按先闭外层解析，不做 CommonMark 交叉重排；四星串（****x****）按粗斜+余星解析；同型嵌套靠「前空白后非空白=内层开」启发式，极端形态可能分段不同于预览——字面保真不丢字，登记。
- wiki [[..]]、sup/sub（~/^ 单字）不在本型集（旧文法亦无），预览面仍 core md.rs 承接，登记。
- 嵌套公式外层标记不入公式原子 run（旧口径）；链接内公式/原子 children 面渲染未验。
- repaint 嵌套跨度 momentInlineMark 属性重叠：旧段枚举与派生集可能恒不等致每拍清涂重涂（正确性净等、性能小损），登记模拟器量测。

## 未验项

- Swift 编译（本机无 swiftc、内存受限只跑静态门禁与定向 cargo 小单测）：改动 Swift 文件 primary 真编译待 Actions 严格 27.2 整档。
- 模拟器真路径（升格正文标记面渲染、嵌套涂装、链接物化面、修复前后同景截图）、Web 探针真斜杠序列、真机终判——统一合流后整档测。
- 全量 cargo/整档探针未跑（本地内存约 196MiB 起步、定向单测口径）。
