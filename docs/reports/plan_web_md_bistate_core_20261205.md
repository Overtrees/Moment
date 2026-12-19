# Web MD 双态重构 · 甲线（状态机与核心操作）— 通读账 + 设计账 + 接口契约

> 状态：证据层历史记录 · 最近核对 2026-12-06（双态合流批补标注）
> 结论状态：历史证据

分支 `refactor/web-md-bistate-core-20261205`，基点 = 批七尖 `refactor/web-editor-text-run-20261205 @ 166d17b4`。用户 2026-12-05 16:46 令：Rust Web 同按原生双态模型重构（/ 菜单 MD 语法项除卡片块外全数入双态：选入 = 编辑态、回车 = 生效转渲染态、渲染态点击回编辑态）；16:47 补令：行内公式并入双态统一（豁免仅余卡片块）。主线裁决（丙线 AL 清单未定项，甲线按此落）：AL-3 代码块回车分界、AL-4 列表回车分界、AL-5 失焦不提交（详 §2.3/§2.4）。本线范围：状态机与核心操作（editor.js 桥侧 + dispatch/model ops）；渲染面 UIUX 归乙线、断言/探针整面替换归丙线，接口契约见 §三（AL-1 态契约总表）。

---

## 一、通读账：现行 MD 段全链（选入 → 模型 → 呈现 → 回车）

### 1.1 斜杠选入链（现行 = 类型转换，无双态）

- 触发：桥 `processInput`（editor.js）测斜杠令牌 → `slash` op → Rust `panel` 信号 → `SlashPanel`（render.rs，`SLASH_CMDS` 21 项）。应用两路同归 `op_convert`（ops.rs）：面板点击经 `slash_click` 信号 → `use_slash_click`（hooks/slash.rs）；键盘回车经桥 `slashApply` op → dispatch 同名臂。行内命令（INLINE_ACTS）走 `__mnInline` 就地执行；image/gallery 走占位块；link 走链接表单。
- `op_convert` 现行语义 = **就地改块型**：列表/代码/Callout 走 `apply_true_block_form` 产真型（bulleted-list/codeBlock/callout），标题/引用/待办/卡片走 `apply_type` 产真型（heading/quote/todo/…），divider 特判。**其返回值 `Option<(String, usize)>`（md 源转换回写口）与 `md_edit` 参数（`_md_edit`、未用）均为旧 md 源转换路的残骸——现行恒返 None、恒不置编辑态**（代码实证：op_convert 全臂 return None）。
- 真型块落入游程（heading/quote/todo/callout 为 RunPara 成员）或单块宿主（codeBlock/列表），直接以富形态编辑，**没有编辑态/渲染态之分**——与用户双态定案相悖的正是这一层。

### 1.2 现行已有的双态雏形：MD 源段落（派生态 + MdEdit 会话旗）

与斜杠路平行，Web 早有一套「MD 源段落」机制（原版模型移植）：

- **分类（派生）**：段落纯文本经 `core::md::md_classify` 分類（MdKind：Code/Callout/List/Table/Heading/Quote/Divider/Rich）→ `para_md` 布尔在编辑器根每渲染趟单点计算（editor.rs `para_kinds`，与 doc 下标对齐），下传 `text_runs` 与 `EditorBlock` 两消费方，不重跑。
- **渲染态**：`EditorBlock` paragraph 臂——`!editing && !active && para_md` 时渲 `.md-hit` 包 `MdPreview`（blocks.rs，core md 解析 → 元素树）；点击 `.md-hit` → 置 `MdEdit=bid` + `sync_arm_md_focus`（`__mnFocusAtMount` 武装、落源码末尾）→ 进编辑态。
- **编辑态**：`MdEdit == bid` → `EditableDiv`（`force_btype="mdsrc"`，初始 HTML = 源码转义 + `<br>` 换行），`RunSeg::Single` 断游程。打字经桥 `processInput` 的 mdsrc 臂逐事件发 `mdText` op（dispatch：整块文本 = 单文本节点落模型，coalesce 压栈）。
- **现行提交路 = 失焦**：focusout 时桥发 `mdDone` op（dispatch 清 MdEdit + 落盘）。回车在 mdsrc 内现行是**块内换行放行原生**（editor.js keydown 的 codeBlock|mdsrc 共享臂：只接管段首退格/块末前删的 merge，Enter 不拦截）。
- **ActiveEdit 守卫**：桥 focusBlock/blurBlock 维护的聚焦块信号；聚焦中的 md 分类段保持普通可编辑形态（失焦才转预览），防编辑中途重渲染夺焦（2026-11-21 实测根因，blocks.rs `ActiveEdit` 注）。游程划分同源：md 段恒断游程（R-1），唯聚焦中（ActiveEdit）入游程作普通段。
- **尾随空段物化**（hooks/focus.rs `use_trail_materialize`）：以 active_edit.or(md_edit) 为「编辑中」守卫，编辑块其后不补尾随段。

### 1.3 回车链全图（editor.js keydown，自上而下）

1. 组字守卫（composing/229）→ 面板开着时回车 = 应用命令；
2. `nativeEditSpan`（S3 跨段守卫）——锚点落源码态块时 `nativeSpan` 恒 null（`isSrcBlock` 排除），**不接管 mdsrc**；`guardSpan` 把跨段选区钳在源码块近侧边界；
3. musicInput 臂（回车 = 解析）；
4. **codeBlock|mdsrc 共享臂**：段首退格 → merge、块末前删 → mergeForward；**Enter 放行原生（块内换行）**；
5. 通用臂：Enter → `split` op（Shift+Enter = 软换行 insertLineBreak + pasteSync）。
- beforeinput 总线：`nativeSpanBeforeInput` 同样对源码块锚点返 null——**虚拟键盘在 mdsrc 内的 insertParagraph 现行亦走原生换行**，与 keydown 路同形态。
- `op_split` 语义（普通段回车分界的现行真值）：空列表项回车 = 退出列表成段落；heading/callout 回车 = 不拆、其后插空段；todo/quote 空块回车 = 自身转段落退出，非空 = 拆为同型新块；余者拆为新段落。

### 1.4 代码层故障/冲突清单（R50，先定因后落码）

| # | 故障 | 文件/行级证据 | 与双态的关系 |
|---|---|---|---|
| F1 | 斜杠 MD 项走真型转换、无编辑态 | ops.rs `op_convert` 全臂 + `apply_type`/`apply_true_block_form` | 本线整替对象：MD 项改走源码形态 + MdEdit |
| F2 | **智能前缀劫持源码编辑**：dispatch 消息尾对 pasteSync/mdText/split/merge/mergeForward/pasteText/inputSync 跑 `apply_smart_prefix` 扫全 doc——mdsrc 编辑中的块若源码以 `# `/`> `/`[ ] ` 起或恰为 `---`，`smart_prefix_match` 命中即把该块转真型并清 MdEdit（dispatch.rs 尾部「转换块若正处 md 源码编辑态则编辑态失效」臂实证） | dispatch.rs `apply_smart_prefix` 调用点 + ops.rs `smart_prefix_match` | 斜杠选入的标题/引用/待办源码**首键即被劫持**、双态当场崩坏——本线必修（围栏：跳过 MdEdit 中的块） |
| F3 | 失焦即提交（focusout → mdDone） | editor.js focusout 监听 mdsrc 臂 | 与 AL-5 裁定相悖，须摘除：失焦保持编辑态 |
| F4 | mdsrc 回车无语义（原生换行） | editor.js keydown codeBlock\|mdsrc 臂 | 按 AL-3/AL-4 与通用提交规整替 |
| F5 | op_convert 的 md 回写口（返回值 + `_md_edit`）为死残骸 | ops.rs `op_convert` 签名与全臂 | 本线复活为真契约：Some((src, off)) ⟺ MD 双态应用（见 §2.5） |

### 1.5 公式现行实现（渲染复用面）

- Web 斜杠表**无公式项**；行内公式是 MD 源文本里的 `$…$` / `$$…$$` 段：`looks_like_markdown` 的数学门控（core `mathml::has_math_syntax`，MG167 放宽后纯字母词形亦渲染）→ `MdKind::Rich` → `MdPreview` 行内段 `InlineSeg::Math { tex, display }` → `MathSpan`（blocks.rs）→ core `render_mathml` 发射 MathML（带缓存 `mathml_cached`、失败回退 `.math-source` 红码 + Diag）。
- 编辑面（游程段落/EditableDiv 涂装）**不渲染公式**：公式的渲染态只存在于 MdPreview。即公式天然只活在 MD 源段落的双态里——并入双态不需新渲染路，复用 MathSpan 全套（§2.6）。

---

## 二、设计账：状态机与核心操作

### 2.1 态真值：派生分类 + MdEdit 会话旗（双源、各司其职、禁第三真值）

**裁定：不设模型字段。** 块的编辑/渲染态由两个既有真值源完全决定：

1. **派生分类** `para_md = md_classify(plain_text).is_some()`——编辑器根每趟单点计算（现行 `para_kinds`），决定该段**有没有渲染态**；
2. **会话旗** `MdEdit: Signal<Option<String>>`（blocks.rs 上下文信号，现行唯一提供点在 hooks/bridge_wire.rs `use_contexts`）——决定此刻**哪个块在编辑态**。会话级、不落盘、不入文档模型。

模型字段否决理由：编辑态是会话语义，写进 Node 会随备份/导出/撤销快照外泄，且与分类派生构成双真值（字段说 edit、分类说无渲染态时谁赢无解）。`ActiveEdit` 不是第三真值：它是聚焦守卫，只出现在渲染态的**进入条件**里（聚焦中的分类段暂缓转渲染，防夺焦），不独立定义态。

**态谓词（单点定义，两消费方同读——render.rs `EditorBlock` paragraph 臂与 `text_runs::is_text_run_member`，现行已同读此三信号，本线不新增消费方）：**

```
state(block) =
  Edit    if MdEdit == bid                                  （源码编辑形态：mdsrc EditableDiv、断游程）
  Render  if para_md && ActiveEdit != bid                   （.md-hit + MdPreview、断游程）
  Plain   otherwise                                         （游程成员/普通可编辑段）
```

### 2.2 态迁移

| 迁移 | 触发 | 机制（全走现行单点） |
|---|---|---|
| Plain/真型 → Edit | 斜杠 MD 项应用 | `op_md_apply`（新，§2.5）：块改 paragraph + 源码文本、置 MdEdit、挂载落焦武装 |
| Render → Edit | 点击渲染态 | 现行 `.md-hit` onclick：置 MdEdit + `sync_arm_md_focus`（落源码末尾） |
| Edit → Render/Plain | **回车提交**（唯一提交路，AL-5） | 桥发 `mdDone` op：清 MdEdit + 落盘；提交后呈何态由谓词派生（分类命中 → Render；骨架被删/改至不分类 → Plain） |
| Edit → Edit（保持） | 失焦、点击他块 | **不迁移**（AL-5）：MdEdit 不动；他块进 Edit 时单槽自然移交（其源码逐键已同步、按谓词转 Render/Plain，无回滚概念） |
| 任意 → — | 结构 op 删/并该块 | 现行 merge/mergeForward 臂按存亡清 MdEdit（不变） |

落盘口径（登记）：mdText 逐键只同步模型；落盘点 = 提交（mdDone）与离页全量同步（go_back `__mnSyncAll` 路）及任一后续落盘 op。AL-5 后果：编辑态中途被系统杀页时，未提交源码可能停在上一个落盘点——与现行失焦提交相比暴露面变大，属裁定内后果，登记待主线知悉（本线不擅自加落盘路）。

### 2.3 回车语义分界总表（本线核心交付；kind 以编辑态挂载时分类为准，经 `data-mdkind` 属性下传桥侧，§三契约）

普通段落（Plain/真型块）回车维持现行 `op_split` 语义**逐字不变**（拆段/空块退出/标题插段，§1.3）。MD 编辑态内回车按下表（Shift+Enter 恒为源码内软换行、留在编辑态——与普通段 Shift+Enter 软换行口径同构）：

| 编辑态 kind | Enter | 备注 |
|---|---|---|
| heading / quote / callout / rich / table / divider / 未分类（generic） | **提交**（mdDone） | 与光标位置无关、整块提交 |
| code（AL-3） | 非空行 = 代码内换行（原生续行）；**空行 = 提交** | 空行判据：光标所在源码行 trim 后为空 |
| list（含任务列表，AL-4） | 非空项 = 续下一项（插入 `\n` + 同型骨架：`- ` / `- [ ] ` / 序号自增 `N. `）；**空项 = 删该空项行后提交并退出** | 空项判据：行剥骨架前缀后 trim 为空；光标行不合项形（编辑中间态）→ 退化为源码内换行、不误提交 |
| 公式段（rich 内的 `$…$`） | 同 generic：提交 | 公式无独立回车语义（§2.6） |

beforeinput 路（虚拟键盘/系统菜单的 insertParagraph）与 keydown 路**同表**：桥侧同一判定函数 `mdEnterRoute(el, shiftKey)` 收口两路（keydown 已 preventDefault 的回车不再产生 beforeinput，两路不双发；mdDone 本身幂等——dispatch 臂以 MdEdit==bid 为门）。

### 2.4 失焦（AL-5 落地）

- 摘除 editor.js focusout 的 mdsrc → mdDone 发送（F3）；blurBlock 照旧（ActiveEdit 守卫语义不变）。
- 编辑态块失焦后仍以 mdsrc 形态呈现（谓词 Edit 分支不读焦点），点回即聚焦续编；`use_trail_materialize` 的编辑守卫（md_edit）随之在失焦后仍生效——与「编辑未完」语义一致。

### 2.5 斜杠 MD 项 → 源码形态（op_md_apply 整替 op_convert 的 MD 臂）

- 路由单点：`op_convert` 顶部（find_loc + inlines 计算后）按 `MD_BISTATE_ACTS`（ops.rs 常量：heading1/heading2/heading3/quote/todo/bulletList/numberList/codeBlock/callout）分流至新 `op_md_apply`；其余 act（paragraph/divider/卡片/媒体/行内/link）逐字走现行路。**真型产出 `apply_true_block_form` 随之失去全部生产消费方——整段退役（含其独占的 split_inlines_by_line 家族与 G1 测试，处置账见落码节；`apply_type` 仍服务 paragraph/卡片等非 MD 项、保留）。**
- 源码构造单点 `md_source_for(act, text, tok_pos) -> (String, usize)`（纯函数、主机可测）：先经现行 `strip_md_prefixes`（classify 剥骨架单点）剥旧骨架防叠加，再按 act 包新骨架：
  - headingN：`#`×N + 空格 + 正文（多行正文以空格折行——Heading 分类限单行）；quote：逐行 `> `；todo：逐行 `- [ ] `；bulletList：逐行 `- `（空正文 → `- 列表项`，沿现行占位口径）；numberList：逐行 `N. ` 自增（空正文 → `1. 列表项`）；codeBlock：` ```\n正文\n``` `（空正文 → 空围栏、落点在围栏内空行——提交时若仍空按 C-23 guard 不分类、退 Plain，属现行围栏口径的登记边界）；callout：首行 `> [!NOTE] ` + 首行正文、余行 `> `（空正文 → `> [!NOTE] 提示内容`，沿现行占位）。
  - 落点：令牌起点 tok_pos 按行映射进源码坐标（所在行骨架前缀长 + 行内偏移，UTF-16 口径，与 D-11 同单位），返回 (源码, 落点)。
- 块落形：目标块改 `paragraph`（clear_type_fields、children = 单文本节点承载源码）；Loc::Item（列表项内应用）沿现行 lift 结构提出该项为源码段（头/尾列表保留、尾表 start 按现行口径传递）。置 `md_edit = Some(bid)`（op_convert 的 `_md_edit` 参数复活为真写）。
- 返回契约复活（F5）：`op_convert` 返回 `Some((src, off))` ⟺ 本次为 MD 双态应用；两调用方（hooks/slash.rs、dispatch slashApply 臂）据此以 `sync_arm_md_focus_at(bid, off)` 武装挂载落焦（现行 `sync_arm_md_focus` 的落点变体、泛化其 usize::MAX 末尾口径），**不再走 dom_set 回写**（块将以 mdsrc 形态重挂、初始 HTML 即源码）。
- 智能前缀围栏（F2）：`apply_smart_prefix` 增 `skip_bid` 形参、dispatch 消息尾传当前 md_edit 值——编辑态块不被智能前缀转换。非编辑块的智能前缀行为逐字不变（打字路 `# ` 转真型标题等现行口径保留，与斜杠路分工登记：**打字前缀 = 即时真型转换（现行产品口径）；斜杠选入 = 双态源码**——两路并存属现行产品形态，本线不擅改打字路，差异在此登记待主线裁量）。

### 2.6 公式专节（16:47 补令：并入双态、渲染复用）

- **无独立状态机**：公式是 MD 源段落内的行内段，其编辑/渲染态**完全继承宿段谓词**——Edit 态见 TeX 原码（`$…$` 字面、与源码同编辑面），提交后宿段转 Render、公式经 MdPreview 的 `InlineSeg::Math` → `MathSpan` 呈 MathML；点击渲染态（含点中公式本体）冒泡至 `.md-hit` onclick → 整段回 Edit、TeX 就地可改。回车语义同宿段 kind（恒 generic/rich → 提交）。
- **渲染零改动**：core `mathml`（split_math/has_math_syntax/render_mathml）与 blocks.rs `MathSpan`/`mathml_cached` 逐字复用；MG167 门控（纯字母词形可渲染）不变。派生分类侧：含公式的段落经 `looks_like_markdown` 的数学门控归 Rich——现行已然，本线无新增分类面。
- Web 斜杠表无公式项（现行事实）；若后续加「公式」菜单项，其 act 只需向当前段插入 `$…$` 源码并（段未在编辑态时）置 MdEdit，即自动入本状态机——契约预留，见 §三。公式作为行内语法的套用规则（包裹选区/空骨架光标居中/钳制段内/跨原子块跳过）见 §2.8。

### 2.7 不动面（行为等价边界）

普通段/真型块的 split/merge/replaceRange/paste 全链、智能前缀（非编辑块）、MdPreview 渲染、core md/mathml、导出面——逐字不动。codeBlock **真型块**（存量文档/导入产物）保持现行直接编辑形态（Enter 换行）；双态只管斜杠选入与源段落，两者以 block_type 区分（codeBlock vs paragraph+源码），无双真值问题。

### 2.8 套用交互模型（2026-12-05 17:07 增补，与原生双态线同口径）

MD 语法项与既有正文的套用分两入口，按唤起时选区形态分流：

- **无选区（空宿块唤起）= 插入新块**：菜单选入后生成骨架新块、直入编辑态。Web 斜杠唤起恒锚定宿块（`/` 所在块）：宿块除令牌外无正文时，`op_md_apply` 的落形（空骨架 + 占位口径，§2.5）即此新块形态——**已落码覆盖**。
- **有选区 / 光标在段内 = 套用**：既有文本装进骨架、直入编辑态，不经「先转换类型、再编辑」中间态。宿块全文套用即现行 `op_md_apply`（inlines 全文 → `md_source_for` 包裹）——**已落码覆盖**（单宿块面）。

段级语法（heading/quote/todo/bulletList/numberList/codeBlock/callout）：

- **作用于整段**：选区只覆盖段内一部分时，套用仍以整段文本为对象（部分选区整段化）——宿块面已然（op 恒取宿块全文）；**多段选区逐段套用**（选区跨多段时每段各自成一个编辑态源码块、骨架逐段独立）为**新增面**：现行 slashApply 恒单宿块（bid = 令牌所在块），多段路需选区级入口（见 §三套用 op 行），候落码批。
- 行内语法（本模型内为公式，§2.6）：**包裹选区**入编辑态（选区文本成为 TeX 主体）；**无选区插空骨架、光标居中**（`$…$` 光标落两符之间）。行内套用**钳制于段内**：选区跨原子块时逐段处理、原子块跳过不入（与 S3 原生选区 replaceRange 的跨段口径同界：文本游程内落、原子块为界）。公式菜单项本身尚为预留（§三），套用路随其落码批一并实现——**新增面**。

编辑态内再套用（编辑态中唤起菜单选另一项）：

- **换项 = 换骨架**：剥旧骨架、包新骨架，正文不动、仍留编辑态。op 层机制已备（`md_source_for` 先 `strip_md_prefixes` 剥旧再包新，§2.5）；缺的是**入口**：现行桥侧斜杠侦测排除 mdsrc 块，编辑态内唤不起菜单——**新增面**（入口放行 + 换项后落点重算），候落码批。
- **「普通文本」= 脱骨架**：Web 斜杠表已有 `paragraph` 项；作用于编辑态块时语义定为脱骨架——剥全部骨架、正文逐字留存、清 MdEdit 退 Plain。现行 `paragraph` 走 `apply_type` 不剥骨架——**新增面**（op_convert 对编辑态宿块的 paragraph 分流：strip + 清态），候落码批。
- **同项幂等不叠**：对已是同骨架的块重选同项 = 恒等（strip 后包同骨架、文本逐字不变），禁二次叠加前缀。op 层由 strip-then-wrap 构造保证，落码批补往返断言锁定。

保真与呈现：

- **往返文本逐字保真**：套用 → 提交 → 再入编辑态 → 脱骨架，全程正文逐字不变（骨架的加/剥互为逆操作、由 classify/strip 单点保证）。**唯一有损点登记**：heading 套用多行正文时以空格折行（分类限单行，§2.5）——折行处换行不保真；与原生线同口径，若原生线另有裁定本线随改。
- **骨架弱化呈现**：编辑态内骨架字符（前缀/围栏/标记）须弱化呈现（降对比）、正文为视觉主体。现行 mdsrc 为纯文本编辑面、无骨架着色——**新增面**（呈现层，须与纯文本编辑模型相容的方案，候落码批设计细化）。
- **渲染同路同形**：套用产物的渲染态与原生 MD 段走同一路（para_md 派生 → MdPreview，§1.2）——已然，无新增渲染面。

### 2.9 三入口矩阵与套用落码定案（2026-12-05 套用批落码，主线 17:12 增补指令）

套用菜单三入口共用一套项集（SLASH_CMDS 单表）与套用逻辑（op_convert / op_md_apply_span 两单点），入口只差唤起方式与锚点来源：

| 入口 | 唤起 | 锚点/选区 | 分发 |
|---|---|---|---|
| ① 打 `/` | 输入侦测（`slashDetect` 单点，普通段与 mdsrc 共用） | 令牌所在块 + 令牌位 | slashApply → `op_convert`（宿块套用/换骨架/脱骨架/公式插空骨架） |
| ② 选区浮条 | 非折叠选区在场（桥 selectionchange 去抖判定，两端非源码块）→ `MdApplyBar`（项集 = SLASH_CMDS 可套用子集：双态集 + formula + paragraph） | 原生选区端点（nativeEnds + guardSpan 钳制） | 浮条 pointerdown preventDefault 保选区 → `__mnMdApply` → `mdApply` → `op_md_apply_span` 逐段套用 |
| ③ 顶栏样式钮 | 编辑页顶栏 `.editor-fab.md-menu`（Web 无键盘工具栏宿主，落顶栏与菜单 fab 同列、键盘弹起恒可见）pointerdown | 当前光标块 + 光标锚（slashCaretAnchor 同尺） | `__mnOpenMdMenu` 发 `slash` op 开同一面板 → 与入口① 同分发（段级套当前段） |

- **mdApply op 契约**（主线已确认此名）：`{op:'mdApply', act, aBid, aOff, fBid, fOff, sync}`，端点为 UTF-16 偏移；Rust 侧先落 sync 同步图再逐段套用。逐段语义：段级 act 逐段 `op_md_apply`（整段化）；formula 逐段包交段（单段空选区插 `$$`、落点居中；多段空交段跳过）；paragraph 逐段剥骨架（编辑段被剥同步清 MdEdit）。原子块/不可套用块逐段跳过并计数入 Diag（`md apply span … units/skipped`）。端点为列表项时只取端点项（登记边界）。MdEdit 单槽不变：落首个被套用段、余段渲染态呈现点入各自进编辑态。
- **「不毁选区」负对照口径**：浮条唤起与关闭（Esc）不预先收拢/替换原生选区——分发只读端点快照、按钮 pointerdown 不夺焦；探针锁「开条 → Esc 关条后选区文本与端点块逐字不变」+「公式包裹后选区原文成 TeX 主体在位」（MB-NC/MB-F）。
- **往返保真规则定案**（md_source_for 落码）：待办勾选标记属骨架——todo 重套逐行保勾选态（`[x]` 不覆写、标记不双叠，`[]` 旧形归一 `[ ]`）；换非 todo 项时标记随骨架剥离（源分类在 strip 前判定，防「[ ] 起首普通文本」误剥）；callout 同型重套保首行原文（类型标记/折叠符/自定义标题不被 `[!NOTE]` 占位覆写）。同项幂等由 strip-then-wrap 构造 + 主机单测锁（md_bistate_tests::md_source_reapply_idempotent 等）。
- **编辑态内再套用落码**：mdsrc 经 slashDetect 放行唤起菜单；换项走 op_convert 的 strip-then-wrap（宿块 html 读回时骨架 span 经 editor_html_to_inlines 折字面、无损）；paragraph 脱骨架为 op_convert 新分流（strip 变化或宿块在编辑态即接管、清 MdEdit）；行内命令在源码内走字面标记包裹（桥 applyInlineSource / __mnInlineSrc、落 mdText），不经元素包裹；非双态项（分割线/卡片）转换编辑态宿块时 op_convert 统一清 MdEdit 防悬指。
- **骨架弱化落码**：`md_source_painted_html`（render.rs）为编辑态初值 HTML 构造单点——骨架段包 `.md-skel` span、CSS 以 `--md-text-muted` 弱化；只在挂载初值生效（打字新生骨架下次进入时才弱化），此为与纯文本模型相容的登记边界（活 DOM 逐键重涂与光标/组字冲突，不取）。
- **formula 菜单项落码**：SLASH_CMDS 增 formula 项（group 0、图标 `formula` 新入图标集、五语键 slash.formula*）；§68 计数基线 23 → 24 改判注血统（丙线 A6 条件改判兑现）。formula 不入 MD_BISTATE_ACTS（行内套用、非段级双态项，成员断言已登记）。

---

## 三、接口契约（AL-1 态契约总表；乙/丙线按此绑定）

| 面 | 名 | 值/签名 | 归属 |
|---|---|---|---|
| 态真值 | `MdEdit` 上下文信号 | `blocks::MdEdit(Signal<Option<String>>)`，提供点 hooks/bridge_wire.rs `use_contexts`（全仓唯一） | 甲（沿现行） |
| 态真值 | 派生分类 | `para_kinds: Vec<bool>`（editor.rs 根单点，md_classify） | 甲（沿现行） |
| 编辑态载体 | btype | `mdsrc`（EditableDiv force_btype；桥 isSrcBlock 成员） | 甲（沿现行） |
| 编辑态 kind 下传 | DOM 属性 | `data-mdkind` ∈ `code` / `list` / `callout` / `heading` / `quote` / `divider` / `table` / `rich` / `none`，挂 mdsrc 元素、值 = 挂载时 md_classify 结果 | 甲（新） |
| 渲染态载体 | DOM 类 | `.md-hit`（点击回编辑）包 `MdPreview`；预览内部类名归乙线 | 沿现行 / 乙 |
| 编辑态同步 op | `mdText` | `{op:'mdText', id, text}`（逐键/逐事件，coalesce） | 沿现行 |
| 提交 op | `mdDone` | `{op:'mdDone', id}`（清 MdEdit + 落盘；幂等、MdEdit==id 为门） | 沿现行 |
| 桥回车判定 | `mdEnterRoute(el, shift)` | editor.js 单点：返回 `commit` / `newline` / `next-item` / `commit-exit`，keydown 与 beforeinput 两路共用 | 甲（新） |
| 斜杠应用 op（模型） | `op_md_apply` / `MD_BISTATE_ACTS` / `md_source_for` | ops.rs；op_convert 返回 `Some((src, off))` ⟺ MD 应用 | 甲（新） |
| 挂载落焦 | `sync_arm_md_focus_at(bid, off)` | render.rs（`__mnFocusAtMount` 武装、off 为 UTF-16 源码偏移） | 甲（泛化现行） |
| 公式渲染 | `MathSpan` / `render_mathml` | blocks.rs / core mathml，零改动复用；公式无独立态/类名新增（渲染类 `.math-inline` / `.math-block` / `.math-source` 沿现行归乙线消费） | 复用 |
| 公式菜单预留 | act 名 | 若加菜单项 act = `formula`：插入 `$…$` 源码 + 必要时置 MdEdit，不得新造态路 | 预留 |
| 套用入口 | 入口矩阵（§2.8） | 无选区（空宿块）= 插入新块（`op_md_apply` 空骨架落形）；有选区/段内光标 = 套用（宿块全文包裹）；段级整段化、多段逐段；行内（公式）包裹选区/无选区空骨架光标居中、钳制段内、跨原子块逐段跳过；编辑态内换项 = 换骨架、「普通文本」（act `paragraph`）= 脱骨架、同项幂等不叠 | 甲（增补；多段/行内/编辑态内再套用为新增面） |
| 套用 op | `op_md_apply`（宿块）/ `mdApply`（选区级，主线已确认此名、套用批已落码） | 宿块套用沿现行 slashApply → op_convert → `op_md_apply`；选区级套用（多段逐段 + 行内包裹）走桥 `mdApply` 消息 → `op_md_apply_span`（携 act + 选区锚点），不另造第二状态路；三入口矩阵与逐段语义见 §2.9 | 甲（宿块已落码）/ 套用批（选区级已落码） |
| 断言 | verify §83 | 锁本线接线形态（状态机单点/MD 路由/回车判定/失焦不提交/围栏/公式复用面） | 甲 |
| 运行时断言 | 丙线 | MB 系列场景按 §2.2/§2.3 表逐项对账（失焦负对照 = AL-5） | 丙 |

---

## 四、落码账（2026-12-05 落码后补记）

- ops.rs：删 `apply_true_block_form` + `split_node_lines`/`split_inlines_by_line`/`list_item_node` + `true_block_form_tests` 整 mod（真型产出整段退役）；新增 `MD_BISTATE_ACTS`/`locate_utf16`/`wrap_source_lines`/`md_source_for`/`op_md_apply` + `md_bistate_tests`（7 测）；`op_convert` 签名 `_md_edit`→`md_edit` 并在入口分流；Item 臂删 bullet/number 类型互换早臂、codeBlock/callout 的 G2 臂简化为 `apply_type` 直路；Top 臂删四 act 真型产出段；`apply_smart_prefix` 增 `skip_bid` 形参。
- dispatch.rs：slashApply 臂 Some 分支改 `sync_arm_md_focus_at(bid, off)` 武装落焦（dom_set 回写退役）；消息尾智能前缀传 `md_edit` 快照作 skip；随围栏删「转换块清编辑态」死臂并改判注释。
- hooks/slash.rs：面板路 Some 分支同改武装落焦；`dom_set` 影子绑定随之删除（参数保留、签名不变）。
- render.rs：`sync_arm_md_focus_at(bid, off)` 泛化并 pub(super)（无参版委托之）；新增 `md_kind_name` 取值单点；EditableDiv 增 `mdkind` 可选 prop → `data-mdkind` 属性；EditorBlock 编辑态臂下传。editor.rs 根的 render 具名导入表补 `sync_arm_md_focus_at`（dispatch/slash 经 `use super::*` 取用，仓内既有口径）。
- editor.js：新增 MD 双态段（`mdTextUpto`/`mdCaretLine`/`mdItemOf`/`mdEnterRoute`/`mdCommit`/`mdDropItemAndCommit`/`mdEnterKey`）；keydown 的 codeBlock|mdsrc 共享臂头加 mdsrc Enter 分界；beforeinput 总线加 mdsrc insertParagraph 臂（置于原生选区守卫之前）；focusout 摘除 mdsrc→mdDone 发送（AL-5）。光标行判定不用 caretInfo（其 offset 走 Range.toString()、`<br>` 不计数，与 innerText 行口径系统性偏差）——`mdTextUpto` 按文档序行走、`<br>`/块边界折 `\n`。
- verify_rustweb.sh 新增 §83（形态锁：态真值单点/MD 路由单点/真型退役负对照/落焦双路同武装/data-mdkind 契约/智能前缀围栏/回车分界两路共用/失焦不提交负对照）。
- 17:07 增补（设计同步、无落码）：新增 §2.8 套用交互模型（入口二分/段级整段化与多段逐段/行内包裹与钳制/编辑态内换骨架·脱骨架·同项幂等/往返保真与有损点登记/骨架弱化呈现/渲染同路同形），逐条标注已落码覆盖面与新增面；§三契约表加「套用入口」「套用 op」两行（选区级 op 名 `mdApply` 为提议、待主线确认）；§2.6 补行内套用规则指针。新增面（多段逐段套用、行内套用、编辑态内唤起菜单与 paragraph 脱骨架分流、骨架弱化呈现）候主线派落码批。
- 套用批落码（2026-12-05，双态合流线 refactor/web-md-bistate-apply）：新增 §2.9 定案（三入口矩阵/mdApply 契约/不毁选区口径/往返规则/骨架弱化边界）；落码与断言账见 docs/reports/impl_web_md_bistate_apply_20261205.md。
