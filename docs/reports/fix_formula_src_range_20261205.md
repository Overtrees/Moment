# 公式源区间精度缺口补齐线报告（fix/formula-src-range-20261205）

> 状态：证据层历史记录（补齐账）· 适用端· 最近核对 2026-12-05
> 结论状态：现行

状态：已收口（本机可跑面全绿；Swift 逐文件 primary 真编译因本机内存被他线占用未跑，归 122 合流构建终判——见 §五未检面）。基点 fix/sz216-split-20261205 @ 90f4faf7。用户 2026-12-05 18:41 裁定：补齐再组 122，本线为组版门最后一件；收口停等主线组 0.9.122。

## 一、通读账（原设计意图 / 状态流 / 消费方全表）

**缺口出处**：双态线报告代码层故障清单第 2 件——core `InlineSeg::Math` 只带 tex/display、无源区间；FFI JSON 无区间字段；原生 MdSegsView 内行内/display 公式未挂点按面，点之只能走整块 beginMdEdit 末尾口径，与块级公式已落的「落 TeX 区间」口径（§5.9②）不一致。

**原机制全貌（通读实证）**：

- core 解析流：`parse_md_document_counted` 先经两层抽取（`extract_footnotes` 抽脚注定义、`extract_link_defs` 抽链接引用定义，被抽行自剩余文本消失）→ `parse_md_blocks` 逐行分块 → 各块以「单元文本」（标题剥前缀后的文本、列表项拼接文本、表格单元格 trim 后文本、引用剥 `>` 后的内层文本等）调 `parse_inlines` → `parse_inline_chars` 以 split_math 的 Text/Math 段流组装 `InlineSeg`。**任何一层的坐标系都不是全文坐标**——这是区间必须逐层 threading 的根因。
- split_math 拼接不变量（mathml.rs 通读实证）：全部回填路径逐字回源字符（代码段/转义/链接目标/被拒公式对均 verbatim），Math 段源形恒为「定界符 + tex + 定界符」——字符累计口径成立，契约测试兜底。
- FFI 面：段输出走 `md_parse_json` 的 serde JSON（新字段自动随行）；其 UniFFI checksum 只随导出面签名/文档注释变。
- 原生消费方：MdBlockView 解析树来自 `mdParseJson(text: block.text)`——**坐标原点 = block.text 全文**，pendingCaretOffset 同为 block.text 字符口径。块级 `MdBlock::Math` 无段区间，MdMathView 以 `beginMdEdit(block, mathTex:)` + mathSourceSpan 扫描落点（同 tex 重复取首命中，为既有口径）。MdSegsView 把 display Math 段分独立组走 MdMathView(editor: nil) 纯呈现；行内公式在文本组内经 MdRender.runs → Marks.attributed 兑现为附件/红码/占位三态，承载为只读 UITextView（MdTextGroupView），此前只有链接点按通道、无公式点按面。
- Diag 覆盖面：新落点记行 `EDIT md enter <id> math@<start>+<openLen> tex=…` 与既有锚 "EDIT md enter" 同前缀，MomentDiagCoverage 锚表已覆盖、不需新登（核查实证）。

## 二、落码账（四段同批）

### 1. core（crates/core/src/md.rs）

- `InlineSeg::Math` 增 `start`/`end`（字符偏移、半开 [start, end)、含双侧定界符、相对 parse_md_document 输入全文；切片逐字 = 定界符 + tex + 定界符）。
- 机制 = **行基址 threading + remap**（整替式、无兼容层）：`parse_inlines` 保持单元坐标产出，块解析各调用点经新 `remap_seg_ranges(segs, line_map)`（line_map = (单元行首, 全文行首) 序列，端点按所在行折算，递归 Strong/Em/Underline/Link 子段）折回全文坐标；`parse_inline_chars`/`parse_inline_chars_raw`/`handle_html_at` 以 base 参数 threading 保嵌套子段（链接文本/HTML 内层/三连定界/Strong/Em 内层）精确。
- 块层 threading：`parse_md_blocks(lines, bases, ctx)`、`parse_md_list(lines, bases, …)`、`md_quote_block(inner, bases, ctx)` 全面带 bases；标题经 atx_heading 回传内容起始列；表格经新 `split_table_row_spans`（原 split_table_row 改建其上、格文本逐字同产）回传格首列；列表项建行账（首行 content 后缀差、续行 trim_start 剥离量、task 前缀剥离后首行根侧 +prefix/续行单元侧 −prefix 平移）；引用按 quote_strip 剥离量、懒续行整行基址；Callout 体取 bases[1..]。
- 抽取层：`extract_footnotes`/`extract_link_defs` 回传 kept 行 → 原行下标映射；`FootnoteDef` 增 `body_line_bases`（chunk 恒为源行后缀、后缀算术记账，assemble_def_body 按 trim 前导量校正）；顶层 bases 由两层映射组合原文行首偏移得出。

### 2. FFI（crates/ffi/src/lib.rs + bindings）

- `md_parse_json` 文档注释补 start/end 字段说明（签名不变）→ checksum 31673 → **49460**（bindgen 实测）。
- bindgen 以宿主机 moment-bindgen-tool 对新编 libmoment_ffi.a 重生，回拷 `rust/apps/ios/bindings/moment_ffi.swift`（.h/modulemap 零漂移、未动）；重生 diff 恰为新注释 + 新 checksum 两处，无他漂。
- 契约测试表同步 49460 并注血统（R51）；新增 FFI 测试 `md_parse_json_math_src_range` 断言 JSON 中 start/end 實值（行内 [2,7)、display [2,7)）。

### 3. 原生（点按面）

- `EditorModel.beginMdEdit(block, mathStart:openLen:tex:)` 新区间入口：落点赋值单点（pendingCaretOffset = start + openLen、focusCaretEnd = false、Diag 记行带坐标）；既有 mathTex 扫描口径**改建其上**（命中后经区间入口落点，行为等价、落点逻辑单源）；mathSourceSpan 保留给块级 MdBlock::Math 专用，既有面不回退。
- MdMathView 增 `srcStart/srcOpenLen`：在位走区间入口、nil 走扫描入口（块级面原样）。
- MdSegsView 增 `editor` 入参（MdBlockView 的 Heading/Para/List 三调用点透传；Quote/Callout 经 MdBlockView 递归自动带入；Footnotes 渲染不传 editor、维持无交互——与既有面一致）：display 组把段 start 传入 MdMathView；文本组经新 `inlineMathRanges`（与 MdRender.runs 同序递归：Strong/Em/Underline/Link，空 tex 与 runs 的 push 空守卫同口径跳过）建组公式区间表。
- 行内公式点按面：Marks.attributed 给 mathTex run 按出现序打序号属性（新键 `Marks.mathTapIndexKey`；编辑面 runs 无 mathTex、恒不打标，runs(from:) 不消费、数据零侵入；ready/failed/pending 三态同打标、皆可点）；MdTextGroupView.Coordinator 按 onMathTap 有无同步挂/摘 UITapGestureRecognizer（cancelsTouchesInView=false 与链接/选区共存），点按按 layoutManager 字符下标回查序号 → 回调落点；**带 .link 的字符不走公式面**（链接为显式作者动作目标、优先）。
- 表格单元格（MdBlockView 直调 MdTextGroupView 的表头/表体面）不在本线范围：不传 onMathTap 即无识别器，行为与此前一致（非回退、是未扩面，登记为后续可选面）。

### 4. 断言（景 + verify）

- md_dual_state 景新增步 **"math tap lands in tex range"**：夹具段喂「首 $$z$$ 与 $z$ 尾」，自解析树读两 Math 段区间并断言实值 [(2,7,display),(10,13,inline)]；经视图同款区间入口点第二段（同 tex 重复）→ 断言 pendingCaretOffset == 11（落第二段 TeX 内；扫描首命中旧口径在此必红 = 负对照）、editingBlockId/focusCaretEnd 与 Diag `math@10+1` 在位；再点 display 段 → caret == 4 + `math@2+2` 在位。
- verify 新立 **[252]**（11-g200-g217.sh 尾，RD252-1..5）：core 字段/remap/抽取映射在位、FFI checksum 双向同值 49460 + 旧值断言语境零残留、落点单点与旧记行形零残留、点按面接线（MdMathView 区间分支/MdSegsView 接线/Marks 打标/MdBlockView ≥3 透传/旧裸调用零残留）、景步在位。
- core 契约测试新组 `math_src_ranges_contract`（见 §四）。

## 三、整替/退役面

- 整替：坐标机制由「无区间」整替为「行基址 threading + remap」单机制——无双路、无兼容层；mathTex 扫描落点改建区间入口之上（扫描只余「求区间」一职，落点赋值单源化）。
- 退役：MdSegsView display 组「MdMathView(tex:) 裸调用（无宿主纯呈现）」在编辑宿主下退役（[252] 负对照锁）；旧 Diag 记行形 `math=<tex>` 退役为 `math@<start>+<openLen> tex=<tex>`（[252] 负对照锁）。
- Web 面：apps/web/src/blocks.rs 一处 Math 解构补 `..`（字段新增的机械适配，渲染行为不变）。

## 四、断言账（R51）

| 断言 | 形态 | 血统 |
|---|---|---|
| core `math_src_ranges_contract` | 新增：12 用例（纯段落/display+行内同 tex 互异区间实值/标题/列表续行/任务前缀平移/嵌套子列表/嵌套引用/Callout 体/表格头体/Strong 嵌套/脚注定义在正文前/链接定义位移/代码段 $ 免疫），逐段切片逐字对齐 + 全区间排序不重叠 + 两次解析恒等 | 新立（本线契约） |
| ffi `md_parse_json_math_src_range` | 新增：JSON start/end 实值 | 新立 |
| ffi checksum 契约表 | 改判：md_parse_json 31673 → 49460 | bindgen 实测回填、头注记血统（仅注释变更、签名不变） |
| 景 md_dual_state 新步 | 新增一步（"math tap lands in tex range"） | 新立；既有 §5.9① 步（回车提交字面）不动 |
| verify [252] RD252-1..5 | 新增静态锁组 | 新立、入静态段同跑 |
| dump 断言面 | 不动：dump 形保持 `M(tex,display)`（加 `..`），既有全部 dump 期望零改判 | 行为等价实证（core 84 lib 测试原样全过） |

## 五、验证账

- core：`cargo check -p moment-core` 净；`cargo test -p moment-core -p moment-ffi` 全目标 **165 测试全过**（含新契约组与 ffi 契约/JSON 测试）；`cargo check -p moment-web` 过（blocks.rs 适配）。
- 静态段：`verify_ios_static.sh` 本线红集 = 基点红集 {RA190-5, FR191-1, AX218}（基点 worktree 对照跑实证：同三红、AX218 明细仅行号漂移、无新项），**[252] 绿、零新红**；全量 verify_ios.sh 的 ipa/产物类红为本克隆无构建产物所致（环境面、非源码面）。
- Swift：6 个改动文件 `swiftc -parse` 全过；新增/改动调用点逐个签名对读毕（beginMdEdit 双入口、MdMathView/MdSegsView/MdTextGroupView 成员序与默认值、Coordinator 识别器、景步所用 EditorModel 面）。
- **未检面（明示）**：改动 Swift 逐文件 primary 真编译未在本机跑——执行时 MemAvailable 跌至约 550MB（他线占用），全模块 swift-frontend 必 OOM，按红线兜底口径（签名对读 + parse）先行，**真类型检归 122 合流构建（tree）终判**，合流门须以此为 checklist 项。MomentBridgeUITestMdDualState.swift 现 996 行（[216] 锁内、余量 4 行）——后续再加步须先拆分，登记给主线。

## 六、数据四维交代

- **实时性**：区间为解析时派生值、无缓存/无状态，文本变即重解析得新区间；点按落点读当前树，无陈旧面。
- **准确性**：区间与源文本逐字对齐由契约测试锁（切片 = 定界符+tex+定界符）；坐标口径三方同源（core 字符偏移 = FFI JSON = block.text 字符 = pendingCaretOffset），同 tex 重复段以区间命中本身、消除扫描首命中歧义。
- **完整性**：全块型覆盖（段落/标题含 setext/列表含续行与嵌套子块/引用含懒续行与嵌套/Callout/表格头体/脚注体/链接定义与脚注抽取位移），契约用例逐面在账；无段丢失、无区间外加（代码段 $ 免疫用例）。
- **可靠性**：两次解析恒等断言锁确定性；嵌套子段 base threading 逐站有账；点按面序号与 runs 序同源单点（Marks 打标与 inlineMathRanges 同序递归 + 空 tex 同口径守卫），链接内公式有确定性优先规则（链接赢）并在 [252] 外由代码注释落账。

## 七、装机判读清单（122 组版后）

1. 桥景 md_dual_state 全步绿，重点新步 "math tap lands in tex range" 五断言（spans_from_tree / inline_caret_in_range / inline_diag / display_caret_in_range / display_diag）。
2. Diag 时序：真手指点渲染态行内公式 → `EDIT md enter <块id> math@<start>+1 tex=…` 一行、光标落该公式 TeX 内；点段内 display 公式 → `math@<start>+2`；同块两枚同 tex 公式点第二枚 → 坐标为第二枚 start（非首枚）。
3. 块级公式（独占段 $$…$$）点按仍走扫描口径、落点不变（回归面）；脚注体内公式保持不可点（呈现面，与此前一致）。
4. 合流构建时先补跑本线 6 个 Swift 文件 primary 真编译（§五未检面），零 error 才组版。
