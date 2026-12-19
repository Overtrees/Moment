# Web 导出待办行对齐（fix_web_export_todo_align_20261204）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

> Web 分支：`fix/web-export-todo-align-20261204`（基点 = 生产戳 acd6ab92cb 对应仓内 HEAD `e5a8550d`）。归批六，部署由主线统一执行，本线不自合不自部署。派生自原生待办几何线留账（fix_export_todo_inset_20261204 §8）。

## 一、通读账（对表）

**Web 编辑页规格单点**（`styles/editor.css`，渲染面 `.todo-row` 与编辑面 `[data-type="todo"]` 两形态同值）：

| 量 | 编辑页规格 | 出处 |
|---|---|---|
| 行布局 | flex、align-items:center、gap 10px、min-height 44px、margin 0、padding 4px 8px（行内距 8） | editor.css:1342 / 445 |
| 勾选槽 | 44×44、flex 0 0 44px、grid 居中 | editor.css:1344 / 448 |
| 圆径 | ::before 22×22、border 1.75px solid var(--md-checkbox-border)、radius 50%；已办 background/border = var(--md-checkbox-checked)、勾由边框绘形（::after 5×9 旋转） | editor.css:1345-1347 / 449-451 |
| 文字起点 | 行左 + 8（padding）+ 44（槽）+ 10（gap）= **+62** | 派生 |
| 已办文字 | color var(--md-text-muted) + line-through | editor.css:1349 / 417 |

**Web 导出面（改前）**：导出 markup 为 `<div class="note-text note-todo"><span class="todo-checkbox">✓</span><span class="todo-text">`（export.rs:1177，结构已被既有单测钉死、本线不动）。样式双路皆空——① 快照路（assets.css 非空）：编辑面规则按 `[data-type="todo"]`/`.todo-row` 作用域，对 `.note-todo` span 结构零匹配；② fallback 路（EXPORT_FALLBACK_CSS）：仅 `.todo-checkbox{accent-color}` 一条，对 span 无效，且 :root 缺 `--md-checkbox-*` 三变量。即导出待办行处于无规格呈现（浏览器默认块流：勾选字形贴左、文字紧随、无槽无圆无删除线），与原生修复前同型且更甚（原生至少有近似值，Web 连近似都无）。

## 二、根治

落点选 **EXPORT_SHELL_CSS**（单篇与合并两制、快照与 fallback 两路必经的唯一汇合点）：

- `.note-todo`：display:flex / align-items:center / gap:10px / min-height:44px / margin:0 / padding:4px 8px（与编辑面逐值同）。
- `.todo-checkbox`（span）：44×44 槽、grid 居中；字号 0 隐去原 ✓ 文本节点（绘制序不可控），圆由 ::before（22×22、1.75px 描边、grid-area 1/1 槽内居中）绘、已办填充 --md-checkbox-checked、勾由 ::after content:"✓" 12px 以 --md-checkbox-check 色绘（伪元素序保证勾在圆上，与原生格式化器面同法）。
- `.todo-text`：flex:1 / min-width:0 / overflow-wrap:anywhere；已办（.is-checked）补 color:var(--md-text-muted) + line-through（编辑面有而导出缺的一半，原生同病已证）。
- EXPORT_FALLBACK_CSS 补 `--md-checkbox-border/-checked/-check` 三变量（浅 #73737a/#0066cc/#ffffff、深 #b5b5bb/#0a84ff，与 tokens.css:41-43/280-282 同值），无快照路配色有源；壳规则另带字面兜底。
- 圆径口径分叉说明：原生圆径随字号档派生（min(title2,30)），Web 编辑面圆径为固定 22px（字号档走根字号 rem 缩放、导出已钉根字号），故 Web 按自身编辑面固定 22 落值——以 Web 编辑页规格为准、不照抄原生数（派单口径）。

编辑面本身未动；导出 markup 未动（既有 html 结构单测不受影响）。

## 三、断言（R51，新 §74）

- **静态锁 §74**（verify_rustweb.sh，随门禁同跑；§72/§73 为批六同批线占用、本线取 §74）：编辑面 .todo-row 规格单点形态守卫（来源漂移即红、强制复核对表）+ 壳规则五行逐项（行/槽/圆/已办）+ fallback 三变量 + 探针三锚。本线直跑 PASS。
- **探针量测**（tests/smoke-rustweb-export.mjs，打印面 MEASURE 扩 todoGeo）：槽 44×44 且左贴行内距 8（±1）、文字起点 +62（±1.5）、已办删除线在位；**负对照**：段落（.note-paragraph）起点相对待办行左 <20（≈0），证明量测能区分待办行内部偏移与普通块流、防虚报。探针实跑归批六 tree 全量（本机无头 Chromium 不作判据，见机位口径）。

## 四、数据四维

本线为纯呈现收敛：实时/准确——导出物待办呈现即编辑面当前规格单点（壳规则逐值同源、变量同 tokens）；完整——已办删除线补齐、未办/已办两态不丢；可靠——双路（快照/fallback）同一壳规则汇合、fallback 变量补齐，无一面回落无规格。

## 五、判读法（批六部署后）

- 线上：任意含待办备忘导出 HTML/PDF，待办行应为「44 槽 + 22 圆 + 文字与编辑页同距（视觉上文字起点与编辑页一致）」，已办带删除线且变灰。
- 探针：run_all 中 smoke-rustweb-export 新增四项（槽/文字起点/删除线/段落负对照）全绿；verify §74 绿。
