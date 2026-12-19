# Web 编辑器文本层同病根治线 — 通读账 + 普查 + 设计（第一段）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：已被 docs/reports/impl_web_editor_text_run_s4_20261205.md 取代

分支 `refactor/web-editor-text-run-20261205`，基点 = 批六尖 `2997addc`。成果归批七，不动批六部署物。判据与原生文本层重构线（`plan_editor_native_text_run_20261205.md`）同构：连续文本块合一连续可编辑面、段落即块、空段即空行、原生 Selection 跨行跨空行、原子块为不可编辑岛、选区不跨岛；行内渲染全家族收敛单一派生渲染单点。本报告为第一段交付：通读账 + 全链普查 + 设计 + 分阶段落码计划；落码按 §三 分阶段推进、每阶段定向探针绿后回报。

---

## 一、通读账与普查

### 1.1 原设计意图与宿主装配现状

现行 Web 编辑器（`rust/apps/web/src/`）是**逐块宿主**架构：

- 文档模型 = `Vec<Node>`（`moment_core::model`）。文本块的 children 是**字面文本节点**——Web 模型是字面 Markdown 口径：`**`、`*`、`~~`、`` ` ``、`==`、`[文字](url)`、`#标签` 全部以字面字符住在文本串里，编辑面恒显字面形。唯一例外是下划线：走 `<u>` 元素 + bool 节点（`inline_editor.rs` 注释自证）。
- 每块一个非受控 `contenteditable` 的 `EditableDiv`（`editor/render.rs`）：`data-bid`/`data-btype`、初始 HTML 由 `use_hook` 锁定、经 `dangerous_inner_html` 写一次，此后 DOM 由浏览器与桥 JS 就地维护，Dioxus 重渲不碰其内容。块型分发在 `EditorBlock` 的 match 里：paragraph/heading 直挂 `EditableDiv`；todo = 勾选 `button` + `.todo-text` EditableDiv；quote = `blockquote` 包 EditableDiv；callout = 头（图标+标题，非编辑）+ `.callout-body` EditableDiv；列表 = `.list-wrap` 内逐项 `.list-row`（marker span + EditableDiv）；codeBlock/mdsrc/musicInput 为「源码态块」各自单宿主。
- 布局：`.editor-body` 单栏，或双 `.editor-column`（宽屏）。`render.rs::flow_runs` 只做**列表组合并与预览分组**（把相邻同类列表块并成一组渲染、md 预览分组），不是编辑游程——文本块之间没有任何宿主层面的连续性。
- 段落分流：paragraph 按内容分类（`classify_block_preview`）——分类为 md 的段落平时渲染 `MdPreview`（非编辑 div，点击进源码编辑态 `mdsrc`），聚焦中恒源码形（`active` 守卫）。列表组同理有组预览形态。

原设计意图（代码自证）：逐块宿主把「浏览器自由改 DOM」关进单块笼子——Enter/退格等一切结构变更一律 `preventDefault` + 模型 op（`editor/ops.rs`），DOM 永不自发重构，模型恒为真值源；桥（`editor/js/editor.js`，3073 行）只做块内光标数学与跨块模拟。代价即本线病灶：浏览器原生 Selection 被宿主边界钳死。

### 1.2 Selection 与复制现状（病灶 1 的现行代偿）

原生 Selection 跨不出单块宿主，现行以 `editor.js` 内的 **xsel 虚拟选区引擎**（约 385–850 行）代偿：

- 端点 = bid + UTF-16 偏移的虚拟选区，涂装走 CSS Custom Highlight（`::highlight(mn-xsel)`）；
- 驱动面：鼠标拖拽接管（pointerdown/move/up，仅 mouse；touch 不接管、走原生句柄但钳于单块）、Shift+方向键 `stepChar` 步进、Ctrl+A 全选、键入/退格/粘贴经 `replaceRange` op 落模型（`ops.rs::op_replace_range`，K5 分段路保选区外原子块存活）；
- `guardSpan` 禁跨源码态块（mdsrc/codeBlock/musicInput）；
- **复制文本以 `parts.join('\n\n')` 拼接（双换行）**——与原生线 D-1 裁定（段间单 `\n`）不一致，本线对齐项；
- selectionchange 守卫：原生选区离开锚点即作废 xsel；`window.__mnXSel` 供探针读数。

方向键跨块另有 `crossBlockArrow` 编排（逐块宿主间跳跃 + 目标列会话 `arrowGoalX`，探针 B-12 锁其不变量）。块内行间移动由浏览器在单块内完成。

### 1.3 行内渲染逐项路径普查（病灶 2）

| 形态 | 模型存储 | 编辑正文面 | 预览/列表/导出面 | 成形路径（写路） | 派生单点？ |
|---|---|---|---|---|---|
| 粗/斜/删/行内代码 | 字面对 `** * ~~ \`` | 字面文本（无样式） | core `md.rs` 行内解析 → 元素 | 斜杠 `__mnInline` 在 DOM 选区外包**真元素** `<b>/<i>/<s>/<code>` → 同步时 `editor_html_to_inlines` 折回字面；快捷键 execCommand 同路 | 否：DOM 元素态与字面态并存，折回靠同步时机 |
| 下划线 | bool 节点（唯一非字面） | `<u>` 元素 | `inlines_to_html` 出 `<u>`；md 解析 | execCommand underline | 编辑对单点（`inline_editor.rs`） |
| 高亮 `==…==` | 字面 `==` | **JS `realtimeHighlight` 在 input 事件就地包 `<mark class="moment-highlight">`**（成形型事件路，带零宽空格锚）+ 同步折回字面 | `inlines_to_html::split_highlight` 派生 `<mark>`；md 解析 | 直打闭合 `==` 时 JS 包元素；斜杠高亮走 `applyInline` 包 `<mark>` → 折回字面 | **否：双路并存**（事件包元素 vs 渲染派生） |
| 链接 | 字面 `[t](u)`（link 节点打开时折字面） | 字面文本 | md 解析 → `<a>`；`inlines_to_html` 处理 link 节点 | 斜杠链接表单 `__mnApplyLink`：有选区走 execCommand createLink（真 `<a>`）/无选区插字面 → 同步折回 | 否：同上双态 |
| 公式 `$…$` | 字面文本 | 字面文本 | core `md.rs` + `mathml.rs` → MathML（仅预览面） | 仅直打字面 | 预览面单点 |
| 上/下标 | 字面 `^…`/波浪线形 | 字面文本 | core `md.rs`（`is_sup_char`、`InlineSeg::Sup/Sub`）→ `<sup>/<sub>`（仅预览面） | 仅直打字面 | 预览面单点 |
| **hashtag `#标签`** | 字面文本（模型无 hashtag 概念、core 零 hashtag 代码） | **无任何呈现**（恒字面文本、无胶囊元素、无 CSS） | 仅列表/卡面：`list.rs::scan_tags` 扫段落文本派生标签列 → `TagList` 胶囊行（剥 `#` 呈现）；md 预览无胶囊 | 斜杠 hashtag 只插字面 `#`（2026-12-04 裁定）；直打 `#` 纯字面 | **否：正文面零派生**，卡面派生与正文脱节 |

结论：行内家族在 Web 上从来是三套口径——编辑对（字面往返，`inline_editor.rs`）、渲染对（bool 标记，`inline_html.rs`）、md 管线（`md.rs`，预览专用）；hashtag 只在卡面有派生、正文无派生；高亮在正文另有一条事件成形路。用户点名的「两路从未同源」在 Web 的具体形态即此表。

### 1.4 结构操作与输入管线

- 结构操作全在 `ops.rs` 模型侧、由桥 op 驱动：split（Enter，before/after HTML）、merge/mergeForward（缘退格/前向删，纯核 `merge_forward_core` 等可宿主测）、replaceRange（xsel 专用）、pasteText（多行粘贴按行拆块）、pasteCard、convert/apply_type（斜杠与类型转换）、`apply_smart_prefix`（inputSync 尾扫：`# `/`## `/`### `→标题、`> `→引用、`[] `→待办、`---`→分割线；**无 hashtag 臂**）。
- 输入管线：JS `processInput`（斜杠令牌检测、URL 抑制、查询 >30 字抑制）→ 80ms 防抖 `inputSync`（逐脏块 innerHTML 回模型）→ `apply_sync_map` 落模型；组字（IME）有 compositionend 重放（B-11）与 keyCode 229 守卫；`collectSync` 每 20s 全量对账，组字中的块以 `data-ime-defer` 延后（判定靠 `document.activeElement === el`——**游程宿主下 activeElement 是宿主而非段落元素，此判定必须改宿主口径，见 §2.4**）。
- 拾起拖拽：unit 制——`unitOf/unitBids/allUnits` 取 `.editor-body`/`.editor-column` 的**直接子元素**为单元；触摸长按 480ms、桌面文本 hold 280ms 拾起，FLIP 让位，`moveBlock` op 落模型。
- 焦点/活动块：`focusin` 按 `[data-bid]` 置 `ActiveEdit`（驱动 md 段落预览↔源码切换、斜杠可用性）；画布点按落焦由桥路由（`probe_canvas_focus` 锁）。

### 1.5 消费面清单

- **编辑面**：上述全部。
- **列表/卡面**：`list.rs` 摘要（`summarize` 走 md 解析取首子纯文本）+ `scan_tags` 标签派生（§75 与原生 `paraPlainTexts` 同口径已锁）。
- **导出面**：快照路（实时 DOM → 导出 HTML）与模型派生路（`inlines_to_html` 兜底）并存；本线只作对账、不改导出几何（任务边界）。
- **Diag**：EDIT 面记结构 op 与同步决策（`diag::log("EDIT", …)`）；桥侧决策点（xsel 守卫、合并跳过等）多为静默——本线新增决策点须同步记行（红线 9）。
- **探针面**：`tests/probe_bridge_input.mjs`（B-5/B-8 xsel 跨块粘贴/B-9/B-10/B-11 组字/B-12 目标列/MD-C5/D-1；夹具 zip 经备份 UI 导入、`readDoc` 直读 IDB）；`probe_tag_derive.mjs`（§75）；`probe_live_b5_hashtag.mjs`（线上专用：卡面胶囊 + 斜杠两臂断言「插入 `#`」）。`run_all_tests.sh` 名单含前两者。

### 1.6 原版事实

原版 `.editor-body` 为**单个 contentEditable 宿主**、原生选区天然跨块（归档 `~/workspace/.scratch/moment-original-archive-2026-11-25` 旁证 + 现行代码注释自证多处）。逐块宿主是 Rust 版自造架构；游程化即向原版宿主形态回归（游程粒度），行为等价底线有原版参照。

---

## 二、设计

### 2.1 游程划分（与原生线分型同构）

顶层块按序分段，段的种类：

| 段种 | 成员 | 宿主形态 |
|---|---|---|
| **文本游程** | paragraph（非 md 预览分类）、heading、quote、todo、callout | 一个 `contenteditable` 宿主 div（`.run-host`），段内每块一个段落元素（见 §2.2） |
| **列表游程** | bulleted-list / numbered-list（单块即一段） | `.list-wrap` 本身为宿主，项即段落元素 |
| **断游程** | codeBlock（自带单宿主，零改动）、mdsrc 源码编辑段、musicInput、**md 分类段落与列表组预览**（R-1：MD 段恒断游程，保现行预览行为等价；代价 = 与相邻文本块不可跨选，登记为已知界） | 现行形态不变 |
| **原子岛** | image/gallery/video/file/linkCard/musicCard/imgTextCard/imageTextRow/divider/attachment 等 10 型 + `.blk-wrap` 系 | 现行渲染不变，夹于游程之间 |

双栏时游程不跨栏（分栏 ranges 内各自划分，与现行 `flow_runs` 分栏口径一致）。游程划分的**单点** = `render.rs` 的新函数 `text_runs(doc, range) -> Vec<RunSeg>`（渲染期划分）；模型侧块↔段落映射不另设表——段落元素恒带 `data-bid`，`find_loc` 仍是模型侧唯一定位单点，DOM 侧映射单点 = 桥的 `hostOf/paragraphsOf` 助手（§2.4）。

### 2.2 RunHost 组件与段落元素

- `RunHost` 组件：渲染宿主 div（`contenteditable="true"`、样式中性：margin/padding/border 全 0）+ 子组件列。子组件 `RunPara` 按 `key=bid` 渲染段落元素，初始 HTML 用 `use_hook` 锁定（`EditableDiv` 同款非受控口径平移：已挂载段落的内容永不被重渲覆盖，新增段落挂载时带初始 HTML，删除段落卸载其节点）。
- 段落元素形态（`data-bid`/`data-btype` 恒在「其 innerHTML == 块行内 HTML」的元素上，桥的既有按 bid 读
...[truncated 6852 chars]