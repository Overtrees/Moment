# 行内原子二期短代码 core 路 + 止损门探针（2026-12-10）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

二期短代码（单行 codeBlock）行内原子只落 core 面，
分支 `feat/inline-code-atom-core`，不合 main；卡块
冻结未动，Web/iOS 呈现/插入/子编辑不在本路。

## 判读结论：core 止损门过门（双端未验）

判读标准同任务 30/一期：内容不丢、不崩、保存往返
不吞、导出/导入语义保真 = 过；任一面吞文本或丢
节点身份 = 不过。

- 基线（落码前同探针实测）：2 测全红——白名单不含
  codeBlock（`is_inline_atom_type("codeBlock")` 假）、
  validate 对多行/空/带标记代码原子零报账。代码层
  同证：MD 导出 `inline_node_md` 只认 quote/callout
  白名单、余 typed 递归压平；HTML `inlines_to_html`
  同；MD 导入无 code 扩展语法。保存面本已通（不透明
  原子占位认任意 typed 非 link，任务 32），止损点在
  语义白名单/导出/导入，不在落盘。
- 落码后：五段构造逐面全保（见下），core 面过门。
- 未验登记：Web/iOS 编辑面呈现、斜杠插入、子编辑、
  光标跨格、真机终判均未在本路取得，不得记已验；
  双端路须以本接口约定对齐后另行过门。旧端覆盖
  前提同一期（iOS ≥0.9.133-fix、Web 第五合流生产
  戳起的不透明占位保真；更旧版本损毁面同任务 30，
  产品认账口径不变）。

## 接口约定（单源 core::inline_atom）

- 节点零迁移：`{"type":"codeBlock","id":"<可选>",
  "children":[{"text":"<单行代码>"}]}`，与块级
  codeBlock 同形、无语言字段（块级亦无）。构造器
  `make_code_atom(id, code)`；白名单
  `INLINE_ATOM_TYPES = [quote, callout, codeBlock]`，
  heading/table/todo/link 仍不入。
- 内文是字面量不是 MD：`**`/`[x](y)`/`<tag>`/反引号
  逐字保真，不解析、不带标记位。`validate_inline_atoms`
  对多行（多行代码维持块级）、空内文、子节点非纯
  文本（typed/带标记）报账；读面保真不拒读，插入面
  只产单行。「短」无数值上限入 core（呈现封顶归
  双端），core 只锁单行。
- MD 扩展语法 `[[moment-code:<单行代码字面>]]` 映射
  codeBlock 原子（转义同族：`\`/`]`/换行/回车）。
  导出 `memo_to_markdown` 行内臂出此形（内文取纯
  文本不折标记）；块级 codeBlock 仍出围栏。导入两路
  同源：预览 `InlineSeg::Atom{kind:"codeBlock",
  callout_type:None, children:[Text(字面)]}`（不作
  MD 解析），落节点 `md_line_to_children` 回
  codeBlock 节点。
- HTML 保真面：`<span class="mn-atom-inline
  mn-atom-code" data-moment-atom="codeBlock"><code>
  字面转义</code></span>`。双端导出/只读面类名对齐
  `mn-atom-code`（Web `atom_face_class`、iOS
  ExportInlines 须补此臂，未补前双端恒基面/压平，
  属双端路待办）；`InlineSeg::Atom` 预览面双端须按
  kind 分发（现 Web 预览以 callout_type 有无分
  quote/callout，codeBlock 会误落 quote 面，须改）。
- 派生：plain_text/搜索/摘要递归全含代码文本（跨
  边界可搜）；标签取材不下钻 codeBlock（代码字面
  `#` 不成标签），quote/callout 下钻不变。

## 五段构造与实测

构造：段落 children = 文本「前文甲」+ codeBlock
原子（id=k1，内文 `let x = a]]b; // **代码独有词**
<tag> #码签`，含 `]]`/标记形/尖括号/井号）+ 文本
「中段丙」+ quote 原子（id=q1，一期共存）+ 文本
「尾文戊 #尾签」；另附块级 codeBlock 负对照段。

探针 `rust/crates/core/tests/inline_code_atom_gate_probe.rs`
（2 测，锁行为不锁实现）：

1. 反序列化→再序列化五段逐节点恒等；白名单与
   validate 合规面。
2. plain/搜索（独有词+跨边界「甲let」「签中段」
   「签尾文」）/摘要全含序对，不存在词负对照；
   标签含引签/尾签、不含码签。
3. MD 导出出 `[[moment-code:let x = a\]\]b; //
   **代码独有词** <tag> #码签]]`，quote 扩展语法
   共存，块级 codeBlock 仍围栏。
4. MD 导入回五段型序 `[文本, codeBlock, 文本,
   quote, 文本]`、代码字面逐字、再导出幂等；预览
   Atom kind=codeBlock 且内文单个 Text（`**` 不成
   Strong）。
5. HTML 出 mn-atom-code 面、`<tag>` 转义、quote
   面共存。
6. 编辑面不透明占位往返 + 尾追加 Z：五段节点/id/
   代码字面全保。
7. 负对照：多行/空/带标记代码原子 validate 恰报
   3 项（含 single-line 点名）。

实测（本机，定向合批）：新探针 2 passed；一期
`inline_atom_core` 5、`inline_atom_gate_probe` 1、
`inline_editor` 29、`inline_html` 12 全过；
`cargo test -p moment-core --lib` 195 passed。
全量门禁/CI/双端验证未跑（合流时合批，口径同
03 验证条），不记全绿。

## 数据四维

- 实时：core 纯函数面，无事件/缓存新增。
- 准确：字面内文与 MD 内文分工单源（inline_atom），
  导出取纯文本、导入不解析，双向逐字。
- 完整：五段型序/id/内文/尾字往返全保，块级形态
  不回退，未知 typed 压平口径不变。
- 可靠：validate 报账不拒读（坏形不吞字）；未闭合
  扩展语法回落字面（同族既有口径，scan 单源）。
