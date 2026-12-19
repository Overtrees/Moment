# 登记线 I1：highlight core Node 字段双端同批（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-reg-i1-highlight`，基线 `fix/ios-mix-head-bold` 3cf44fad，不合 main。卡块冻结未碰，避开 caret/permission/backup/repro 线文件面。用户 2026-12-14 裁定登记项并行推进，本线承 F3 报告 highlight 消费点清单全项。

## 定性

Web Node 无 highlight 字段：原版/iOS 的 `highlight:true` 经 core 模型（存储 list/upsert 解析 Memo）反序列化即丢，Web 只能字面 `==重点==` 双读；iOS runs 键 + momentRunMarks 专用属性键往返（F1 已修回读）。根治为字段单源：core Node 增 `highlight: Option<bool>`（serde default + skip_none，JSON 键与 iOS runs 键同名），双端同批消费；存量字面 `==` 双读不迁移。

## 机制（字段规范形 + 字面双读取或）

- core/model.rs：Node.highlight 字段；缺省不落键，存量字节不变。migrate.rs 标记键白名单加 highlight（类型不合剔除归一）。
- core/inline_html.rs：Marks 加 highlight；写 HTML 字段整段与字面切分取或（一层 mark、定界符不泄漏，旧字段整段直出会显字面 ==）；解析 `<mark>` 落字段，退役 mark_to_literal。字面形经本对归一为字段形。
- core/inline_editor.rs：编辑对与 bold 同口径——字段折字面 `==` 入源码态（包裹序高亮最外，与导出 MD 同序），涂装派生 `<mark>`；读侧 highlight 转字面并合并相邻同标记段，嵌套 `**#旅行 ==重点==**` 涂装往返逐字恒等（不合并则粗段被切两对定界增字，定向测实证后根治）。不透明原子内字段不碰、随节点 JSON 保真。
- core/inline_atom.rs：Marks 加 highlight；MD 解析 Highlight 段落字段节点（md_line_to_children）；字面原子 children 标记校验集补 highlight。
- core/export_md.rs：字段与字面双读取或，只包一层 `==`（旧字段在位跳过切分、双读同在出 `====`）。
- Web：ops.rs 物化 literal_mark_spans 加 `==` 落字段、内文递归叠加（`==**粗亮**==` 双字段，code 内文不递归）、既有 highlight 模板继承、is_pure_text 查 highlight；blur 物化 Diag 记 `highlight_field=` 计数。blocks.rs 只读双读取或；editor/model.rs has_mark_or_link 加 highlight（打开归一折字面同 bold）；editor/export.rs 文本型原子（quote/callout/heading/todo）内文递归行内渲染，highlight/bold 不被 plain_text 压平。斜杠 `<mark>` 元素路（apply.js）经编辑对折字面、物化/失焦落字段，源码态斜杠字面种子不变——与 bold 全同口径。
- iOS：runs 键即字段名、runsFrom/childrenFrom 逐字带回、momentRunMarks 回读、runsEqual 全集均已在位（对账单源零改名）；本批修导出三面双读取或——ExportInlines（HTML）、ExportMarkdown（MD）、ExportPdfDrawBlocks cutHighlight（PDF）字段段内残留字面 `==` 同样切除定界（旧三面字段在位整段直出、定界符泄漏）。MD 导出主路 core export_md 经 FFI 同步。

## 止损账（逐项）

- 保真零损毁：字段 JSON 往返、缺省不落键、不透明原子内字段保真（model 单测）；编辑对嵌套恒等（inline_editor 31/31）；HTML 对字段往返（inline_html 12/12）。
- 存量双读：字面 `==` 只读/涂装/导出 HTML/MD/PDF 全面取或，未物化存量不迁移不丢；字段+字面同在只出一层。
- 往返 MD↔Node↔runs：MD `==`→Node 字段（inline_atom）、Node→MD `==`（export_md 单测含双读例）、Node JSON↔iOS runs 同名键逐字（runsFrom/childrenFrom + F1 回读锁 MIXHEAD-13/14）；Web 物化字面→字段（ops 单测）。
- 旧端：旧 iOS 本就认 highlight 键不丢；旧 Web（无字段 core）读新数据丢标记、文本不丢，回存后标记不可逆——须双端同批上线承接（F3 登记口径），本线不做双写字面过渡（双写会污染编辑折字面恒等），登记为上线约束未闭。

## FFI 账

FFI 现 98 项（checksum 契约表 98 条断言）：本批增 0、删 0、改签名 0、改导出文档注释 0（ffi crate 零改动，git diff 为据）；highlight 经既有 JSON 过界（export_markdown_json / split_highlight_json 行为面双读，签名不变），checksum parity 不变、bindings 不重生。

## 验证

- iOS 静态门禁 STATIC ALL PASS，新增 MIXHEAD-19..22（core 字段/双读取或/物化落字段/iOS 对账导出）；负对照基线 3cf44fad 旧代码四锁全红。
- cargo 定向（CARGO_BUILD_JOBS=1）：moment-core model highlight 单测 1/1、inline_html 12/12、inline_editor 31/31、export_md 6/6。Web 定向：editor::ops 33/33、editor::export 16/16（含物化落字段/嵌套叠加/模板继承新断言）。
- 未验：Swift 编译与模拟器（留统一合并整档：已有笔记 highlight 字段段编辑/斜杠/导出三面同景截图）、Web 探针真斜杠序列、真机终判、全量构建/wasm/整档探针（内存约束禁跑）。

## 未闭登记

- 双端同批上线约束（旧 Web 回存丢标记，见止损账）。
- 骨架升格行内 `==` 随原子 children 字面双读（stripDelims 标记语义丢失登记面，本批不扩）。
- 表格/多行围栏豁免行内 `==` 逐字保留（既有逐行否决口径）。
