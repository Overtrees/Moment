window.__mnEditorAssetGen='553bb7773e';
(function(){var s=document.getElementById('mn-editor-css');if(!s){s=document.createElement('style');s.id='mn-editor-css';document.head.appendChild(s);}s.textContent="/* ===== Responsive Markdown tables =====\n   表格几何全出 --md-table-* 令牌族（tokens.css，\n   iOS T.mdTable* 逐值同源）：行高恒 1.75×字号\n   不继承容器（引用/callout 内嵌同值）、cell\n   max/min 皆 border-box 含 pad（iOS frame 在\n   pad 外侧同盒）、分隔线 1px --border-color\n   （iOS borderSoft 同值，旧系统 Divider 深线\n   退役）、面框定在容器宽内横滚（iOS 面移\n   ScrollView 外同构）。列对齐由渲染层 inline\n   text-align 兑现（blocks.rs），此处 left 仅\n   兜底。面框在 .md-table-wrap（blocks.rs\n   注入）：裸 table 横滚只压列换行不滚（探针\n   实测宽表高 158 vs 自然 86），wrap 定框横\n   滚、table 在内自然宽，与 iOS 面定框同构。 */\n.markdown-render .md-table-wrap,\n.editor-body .md-table-wrap {\n    width: fit-content; max-width: 100%;\n    overflow-x: auto; overscroll-behavior-x: contain; scrollbar-width: none;\n    margin: var(--md-table-margin-v) 0;\n    font-size: var(--md-table-font-size); line-height: var(--md-table-line-height);\n    border-radius: var(--md-face-radius);\n    background: var(--md-face-bg); border: 0.5px solid var(--md-face-border);\n    -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter);\n}\n.markdown-render table,\n.editor-body table {\n    width: max-content; min-width: var(--md-table-min-w);\n    border-collapse: separate; border-spacing: 0;\n    font-size: var(--md-table-font-size); line-height: var(--md-table-line-height);\n}\n.markdown-render thead tr th:first-child, .editor-body thead tr th:first-child { border-top-left-radius: var(--md-face-radius); }\n.markdown-render thead tr th:last-child, .editor-body thead tr th:last-child { border-top-right-radius: var(--md-face-radius); }\n.markdown-render tbody tr:last-child td:first-child, .editor-body tbody tr:last-child td:first-child { border-bottom-left-radius: var(--md-face-radius); }\n.markdown-render tbody tr:last-child td:last-child, .editor-body tbody tr:last-child td:last-child { border-bottom-right-radius: var(--md-face-radius); }\n.markdown-render th, .editor-body th { text-align: left; font-weight: var(--font-weight-bold); padding: var(--md-table-cell-pad-v) var(--md-table-cell-pad-h); font-size: var(--md-table-head-size); color: var(--text-main); background: var(--fill-subtle); border-bottom: var(--md-table-separator-w) solid var(--md-table-separator); vertical-align: middle; overflow-wrap: anywhere; min-width: var(--md-table-cell-min-w); max-width: var(--md-table-cell-max-w); }\n/* 表格列对齐类（线 X 项5：内联 style 收口类名，§39 F-2 普查不增长） */\n.markdown-render .mn-al-l, .editor-body .mn-al-l { text-align: left; }\n.markdown-render .mn-al-c, .editor-body .mn-al-c { text-align: center; }\n.markdown-render .mn-al-r, .editor-body .mn-al-r { text-align: right; }\n.markdown-render td, .editor-body td { padding: var(--md-table-cell-pad-v) var(--md-table-cell-pad-h); border-bottom: var(--md-table-separator-w) solid var(--md-table-separator); vertical-align: middle; overflow-wrap: anywhere; min-width: var(--md-table-cell-min-w); max-width: var(--md-table-cell-max-w); }\n.markdown-render tbody tr:last-child td, .editor-body tbody tr:last-child td { border-bottom: none; }\n.markdown-render tbody tr:active, .editor-body tbody tr:active { background: var(--fill-hover); }\n\n/* ===== Lists and task items ===== */\n/* MD 预览态任务行与真型 todo 同构件（2026-12-09 用户立规：\n   种子样式不另做一套，/ 插入形态为构建真源）：li 直接挂\n   .todo-row、input 挂 .todo-checkbox、文本包 .todo-text，\n   几何/圆框/蓝勾/完成态全走下方 .todo-row 规格单点；\n   此处只留列表容器复位（去标记/缩进/外距）。 */\n.markdown-render ul.task-list, .markdown-render ol.task-list,\n.editor-body ul.task-list, .editor-body ol.task-list {\n    list-style: none; padding-left: 0; margin: 0;\n}\n.markdown-render li.md-task, .editor-body li.md-task { list-style: none; }\n\n.markdown-render ul:not(.task-list), .editor-body ul:not(.task-list) { padding-left: 1.2em; margin: 0.3em 0; }\n.markdown-render ol, .editor-body ol { padding-left: 1.4em; margin: 0.3em 0; }\n.markdown-render li, .editor-body li { padding: 2px 0; }\n/* ===== Semantic Markdown callouts ===== */\n.markdown-render .callout { width: fit-content; max-width: 100%; border-radius: var(--md-face-radius); padding: 12px 14px; margin: 0.65em 0; font-size: var(--font-14); line-height: 1.6; overflow-wrap: anywhere; border: none; }\n.markdown-render .callout-note { background: var(--md-callout-note-bg); }\n.markdown-render .callout-warning { background: var(--md-callout-warning-bg); }\n.markdown-render .callout-tip { background: var(--md-callout-tip-bg); }\n.markdown-render .callout-important { background: var(--md-callout-important-bg); }\n.markdown-render .callout-caution { background: var(--md-callout-caution-bg); }\n.markdown-render .callout-header { display: flex; align-items: center; gap: 8px; margin-bottom: 5px; }\n.markdown-render .callout-icon { flex: 0 0 24px; width: 24px; height: 24px; display: inline-flex; align-items: center; justify-content: center; font-size: 18px; line-height: 1; border-radius: var(--md-face-chip-radius); background: var(--glass-control-bg); border: 0.5px solid var(--glass-control-border); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); }\n.markdown-render .callout-icon svg { display: block; width: 14px; height: 14px; }\n.markdown-render .callout-title { font-size: var(--font-15); font-weight: var(--font-weight-bold); color: var(--text-main); letter-spacing: -0.1px; }\n.markdown-render .callout-body { font-size: var(--font-14); color: var(--text-main); line-height: 1.65; }\n.markdown-render .callout code { background: var(--fill-subtle); padding: 1px 5px; border-radius: var(--md-face-inline-radius); font-size: 0.88em; overflow-wrap: anywhere; }\n.markdown-render pre, .editor-body pre { position: relative; box-sizing: border-box; width: fit-content; max-width: 100%; overflow-x: auto; overscroll-behavior-x: contain; white-space: pre; background: var(--md-face-code-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-radius); padding: 12px 14px; font-size: var(--font-13); line-height: 1.6; margin: 0.65em 0; font-family: var(--font-family-mono); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); scrollbar-width: none; }\n.markdown-render pre::-webkit-scrollbar, .editor-body pre::-webkit-scrollbar, .markdown-render .md-table-wrap::-webkit-scrollbar, .editor-body .md-table-wrap::-webkit-scrollbar { display: none; }\n/* 语言 chip（任务39）：data-lang 由 MdBlockView 注入，\n   绝对定位不入布局（编辑/预览高度零跳变）；无语言\n   不出 chip。 */\n.markdown-render pre[data-lang], .editor-body pre[data-lang] { padding-right: 76px; }\n.markdown-render pre[data-lang]::after, .editor-body pre[data-lang]::after { content: attr(data-lang); position: absolute; top: 8px; right: 10px; padding: 1px 8px; border-radius: var(--md-face-chip-radius); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); border: 0.5px solid var(--glass-control-border); color: var(--md-text-muted); font-size: var(--font-11); line-height: 1.5; pointer-events: none; }\n.editor-body .img-text-card { box-sizing: border-box; width: 100%; max-width: 100%; border-radius: var(--radius-22); corner-shape: round; overflow: hidden; margin: 8px 0; background: var(--glass-content-bg); border: 0.5px solid var(--glass-content-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); }\n.editor-body .img-text-card .itc-img-wrap { width: 100%; line-height: 0; max-height: 468px; overflow: hidden; }\n/* 接缝分割线（fix_card_zone_divider）：无图态（空占位/加载/\n   失败——wrap 内无带 src 的成图 img）图区与文区同引卡面\n   变量后无界、用户看不出哪边是图片占位（0.9.72 装机实\n   报）——wrap 底缘（既有接缝裁切点）恒绘发丝线、供色走\n   分隔线变量 --border-color 单点；以 inset 阴影绘、不入\n   布局占位（几何/接缝口径不动）；成图态以图边为界、无\n   线（现行全态无线为据、不自创，与原生同式）。 */\n.editor-body .img-text-card .itc-img-wrap:not(:has(> img.blk-media[src])) { box-shadow: inset 0 -1px var(--border-color); }\n/* C-14 无图占位盒（原版 imgTextCard 无图分支的内联样式落\n   类规则）：160px 高、居中、placeholder 色、font-13；\n   line-height 归正文行高（外层 wrap 为 0）。占位面供色\n   沿革：旧 --fill-subtle 底 → fix_card_skeleton_face_\n   color 改判卡面同一变量 --glass-content-bg（与卡本体\n   同源同值、深浅两态同跟随）。 */\n.editor-body .img-text-card .itc-placeholder { height: 160px; background: var(--glass-content-bg); display: flex; align-items: center; justify-content: center; color: var(--color-placeholder); font-size: var(--font-13); line-height: 1.4; }\n.itc-placeholder-icon { display: inline-flex; margin-right: 6px; }\n/* 拼接边直角+铺满（fix_web_imgtext_corner）：通用 .editor-body img 的 radius-10 与 margin .4em 曾漏入图区——上下卡图顶露白边、左右行图右缘圆角露底。图区 img 恒 margin:0/border-radius:0 贴齐四边，外角由卡 radius-22+overflow:hidden 裁切（与 iOS CornerRect 只裁外角同口径）。 */\n.editor-body .img-text-card .itc-img-wrap img { width: 100%; height: auto; display: block; max-height: 468px; object-fit: cover; margin: 0; border-radius: 0; }\n.editor-body .img-text-card .itc-text { box-sizing: border-box; width: 100%; min-width: 0; padding: 12px 14px; font-size: var(--font-14); line-height: 1.7; color: var(--text-main,#1a1a1a); min-height: 44px; outline: none; max-width: 100%; word-break: normal; overflow-wrap: anywhere; white-space: pre-wrap; cursor: pointer; }\n.editor-body .img-text-card .itc-text:empty::before { content: '点击查看完整文本'; color: var(--color-placeholder); }\n.editor-body .img-text-row { box-sizing: border-box; width: 100%; max-width: 100%; min-width: 0; display: flex; gap: 10px; border-radius: var(--radius-22); corner-shape: round; overflow: hidden; margin: 8px 0; background: var(--glass-content-bg); border: 0.5px solid var(--glass-content-border); min-height: 181px; max-height: 196px; -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); }\n.editor-body .img-text-row .itr-img { flex: 0 0 50%; min-width: 0; background: var(--glass-content-bg); display: flex; align-items: center; justify-content: center; }\n.editor-body .img-text-row .itr-img img { width: 100%; height: 100%; object-fit: cover; display: block; margin: 0; border-radius: 0; }\n/* 接缝分割线（fix_card_zone_divider）：无图态图半右缘（既\n   有接缝裁切点）恒绘发丝竖线、--border-color 单点、inset\n   阴影不入布局；成图态无线（与图文卡横线同式）。 */\n.editor-body .img-text-row .itr-img:not(:has(> img.blk-media[src])) { box-shadow: inset -1px 0 var(--border-color); }\n.editor-body .img-text-row .itr-placeholder { font-size: var(--font-24); opacity: 0.3; }\n.editor-body .img-text-row .itr-text { box-sizing: border-box; flex: 1 1 0; min-width: 0; max-width: 100%; display: -webkit-box; -webkit-box-orient: vertical; -webkit-line-clamp: 6; overflow: hidden; padding: 3px 14px; line-height: 1.35; font-size: var(--font-14); line-height: 1.7; color: var(--text-main,#1a1a1a); min-height: 44px; outline: none; word-break: normal; overflow-wrap: anywhere; white-space: pre-wrap; cursor: pointer; }\n.editor-body .img-text-row .itr-text:empty::before { content: '点击查看完整文本'; color: var(--color-placeholder); }\n.editor-body .itc-text:focus-visible, .editor-body .itr-text:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: -3px; }\n\n/* Every editable block may shrink within a narrow phone or an independent column. */\n.editor-body,\n.editor-body > *,\n.editor-body .editor-column > *,\n.editor-body .run-host > * {\n    box-sizing: border-box;\n    min-width: 0;\n    max-width: 100%;\n}\n.editor-body > *,\n.editor-body .editor-column > *,\n.editor-body .run-host > * { overflow-wrap: anywhere; }\n\n/* 游程宿主（web-editor-text-run S2）：样式中性——margin/\n   padding/border 全 0、不设宽高，段落间距仍由段落自身\n   margin 承担（宿主无边框/内距，首末段 margin 折叠穿透\n   与逐块宿主时代的兄弟折叠同值）；72ch 居中改由下方媒\n   体查询把宿主本体纳入（段落盒 = 宿主盒宽，量测等价）。 */\n.run-host {\n    margin: 0;\n    padding: 0;\n    border: 0;\n    outline: none;\n}\n.editor-body [data-type=\"todo\"] .todo-text { min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; }\n.editor-body .atomic,\n.editor-body .img-text-card,\n.editor-body .img-text-row,\n.editor-body .attachment-file,\n.editor-body .link-card-block,\n.editor-body .link-card-err,\n.editor-body .link-card-skeleton { box-sizing: border-box; min-width: 0; max-width: 100%; }\n.editor-body .link-card-block .lkc-body,\n.editor-body .link-card-err .lkc-body { box-sizing: border-box; width: 100%; min-width: 0; max-width: 100%; }\n.editor-body .lkc-title,\n.editor-body .lkc-subtitle { min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; }\n.editor-body [data-type=\"musicCard\"] { box-sizing: border-box; min-width: 0; max-width: 100%; white-space: normal; overflow-wrap: anywhere; word-break: normal; }\n.editor-body [data-type=\"musicCard\"] > * { box-sizing: border-box; min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; }\n.editor-body [data-type=\"musicCard\"] > :first-child { flex: 0 0 auto; }\n.editor-body [data-music-url=\"pending\"] { min-width: 0; max-width: 100%; }\n\n/* Shared reading rhythm: preview and contentEditable use the same Markdown scale.\n   标题距（2026-12-10 用户真机判读：渲染后上下留行过大、以表格\n   parity 图节奏为基准）：顶 .65em（净 16.9/13.7/11.7）底 .3em，\n   真型 blk-h/MD h/编辑 md-edit-heading/导出壳四面同值零跳变；\n   旧 1.1em 顶距（净 28.6/23.1/19.8≈整空行）退役，iOS topPad\n   11/8/6（+段间 6 同净距）对表。 */\n.markdown-render, .editor-body {\n    color: var(--text-main); font-size: var(--md-font-body); line-height: var(--md-line-height);\n    overflow-wrap: anywhere; word-break: normal;\n}\n.markdown-render h1, .editor-body h1,\n.markdown-render h2, .editor-body h2,\n.markdown-render h3, .editor-body h3,\n.markdown-render h4, .editor-body h4 {\n    color: var(--text-main); font-weight: var(--font-weight-bold); line-height: 1.28; letter-spacing: -0.02em;\n    margin: 0.65em 0 0.3em;\n}\n.markdown-render h1, .editor-body h1 { font-size: var(--md-heading-h1); line-height: 1.2; }\n.markdown-render h2, .editor-body h2 { font-size: var(--md-heading-h2); }\n.markdown-render h3, .editor-body h3 { font-size: var(--md-heading-h3); }\n.markdown-render h4, .editor-body h4 { font-size: var(--md-heading-h4); font-weight: var(--font-weight-bold); }\n.markdown-render > p, .editor-body > p { margin: 0 0 0.5em; }\n/* 引用（任务39 用户裁定去左条）：玻璃面+左上引号标\n   （accent）+正文色 15px；引号绝对定位、左内距 34\n   预留标位，编辑态 .md-edit-quote/.blk-quote 同几何\n   同标（零跳变）；嵌套引用面色递进一档。 */\n.markdown-render blockquote, .editor-body blockquote {\n    position: relative;\n    width: fit-content; max-width: 100%; margin: 0.65em 0; padding: 12px 14px 12px var(--md-face-quote-text-x);\n    background: var(--md-face-bg); border-radius: var(--md-face-radius);\n    border: 0.5px solid var(--md-face-border);\n    -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter);\n    color: var(--text-main); font-size: var(--font-15); line-height: 1.6;\n}\n.markdown-render blockquote::before, .editor-body blockquote::before {\n    content: \"\\201C\"; position: absolute; left: var(--md-face-quote-mark-x); top: var(--md-face-quote-mark-y);\n    color: var(--glass-label-accent); font-size: var(--font-20);\n    font-weight: var(--font-weight-bold); line-height: 1; pointer-events: none;\n}\n.markdown-render blockquote blockquote, .editor-body blockquote blockquote { background: var(--md-face-nested-bg); }\n.markdown-render blockquote p, .editor-body blockquote p { margin: 0; }\n.markdown-render blockquote + blockquote, .editor-body blockquote + blockquote { margin-top: 0.5em; }\n.markdown-render code, .editor-body code {\n    font-family: var(--font-family-mono); font-size: 0.88em; background: var(--fill-subtle);\n    padding: 0.12em 0.4em; border-radius: var(--md-face-inline-radius); overflow-wrap: anywhere;\n    border: none;\n}\n.markdown-render pre code, .editor-body pre code {\n    background: transparent; padding: 0; border-radius: 0; border: none; display: block;\n    line-height: inherit; font-size: inherit; font-family: inherit; overflow-wrap: normal;\n}\n.markdown-render a, .editor-body a:not(.link-card-block) {\n    color: var(--md-link-color); text-decoration: underline; text-decoration-thickness: 0.08em; text-decoration-color: color-mix(in srgb, var(--md-link-color) 45%, transparent);\n    text-underline-offset: 0.16em; overflow-wrap: anywhere;\n}\n.markdown-render a:hover, .editor-body a:not(.link-card-block):hover { text-decoration-thickness: 0.14em; }\n.markdown-render a:active, .editor-body a:not(.link-card-block):active { color: var(--md-focus-ring); }\n.markdown-render a:focus-visible, .editor-body a:not(.link-card-block):focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 3px; border-radius: var(--radius-2); }\n.markdown-render hr, .editor-body hr {\n    border: none; height: 1px; background: linear-gradient(to right, transparent, color-mix(in srgb, var(--md-text-muted) 55%, transparent), transparent);\n    margin: 0.85em 0; width: 100%;\n}\n.markdown-render img { display: block; }\n.markdown-render img, .editor-body img { max-width: 100%; height: auto; border-radius: var(--radius-10); margin: 0.4em 0; }\n/* tables are bounded and scroll within their own content box on narrow screens */\n\n\n@keyframes slideInFromRight {\n    from { opacity: 0.94; transform: translate3d(24px, 0, 0); }\n    to   { opacity: 1; transform: translate3d(0, 0, 0); }\n}\n@keyframes mainFadeIn {\n    from { opacity: 0; }\n    to   { opacity: 1; }\n}\n@keyframes slideOutToRight {\n    from { opacity: 1; transform: translate3d(0, 0, 0); }\n    to   { opacity: 0.92; transform: translate3d(16px, 0, 0); }\n}\n/* 编辑页根节点进/出场三态（§39 F-2 内联样式迁全局表，\n   fix_web_bg_root_single 续）：editor.rs 以状态类切换承\n   载、不再走内联 style。三值与旧内联逐值相同（时长/曲\n   线字面量、不走 var()——与 base.css .page-slide-in 跟\n   随 --motion-page-transition 的口径有意分叉，根节点沿\n   原版字面量）；none 态类内显式 animation:none 覆写，\n   保旧内联覆写语义（摘除进场动画靠显式覆写落定、不靠\n   声明消失）。 */\n#editor-root.page-anim-in { animation: slideInFromRight 0.28s cubic-bezier(0.22,0.61,0.36,1) both; }\n#editor-root.page-anim-out { animation: slideOutToRight 0.28s cubic-bezier(0.22,0.61,0.36,1) forwards; }\n#editor-root.page-anim-none { animation: none; }\n.block {\n    transition: transform 0.15s ease, opacity 0.15s ease;\n    cursor: default;\n}\n.block.dragging { opacity: 0.4; }\n@media (hover: hover) {\n    .block:hover { background: rgba(0,0,0,0.02); }\n}\n/* 块排序（iOS 桌面式长按拾起）：无拖柄、无落点线——拾\n   起的单元本体即浮块：玻璃面抬升（不加投影，材质与编辑\n   器内卡片同令牌），scale 弹簧与跟指位置由桥内联驱动\n   （transform 管 scale、translate 属性管位移）；轮廓不\n   在单元盒上定形——拾起框由 ::before 绘制：桥拾起时\n   按块自身视觉面（resolveLiftSurface）把「视觉面 ⊕\n   LIFT_INSET、同心半径」的局部几何写入 --mn-lift-*\n   变量，::before 据此成框（视觉面驱动动态适配，用户\n   2026-11-23 裁定，supersede 盒级玻璃面：盒内视觉面\n   自带边距/内距时盒级等距 ≠ 视觉面等距）；::before\n   z-index:-1 居于单元内容之下、页面之上，随单元同一\n   transform/过渡帧缩放跟指，纯绘制不入布局（不触边\n   距折叠）；兄弟让位加 .mn-shift 走 --motion-reorder\n   过渡；拖动期 body 锁选区。 */\n.mn-lifted {\n    position: relative; z-index: 30;\n}\n.mn-lifted::before {\n    content: \"\"; position: absolute; z-index: -1; pointer-events: none;\n    left: var(--mn-lift-x, 0px); top: var(--mn-lift-y, 0px);\n    width: var(--mn-lift-w, 100%); height: var(--mn-lift-h, 100%);\n    border-radius: var(--mn-lift-r, 0px);\n    /* 拾起面背板为下方内容、非均匀根色：走真玻璃 -live 令牌，\n       不随内容面等价实色化（fix_editor_scroll_perf）。 */\n    background: var(--glass-content-bg-live);\n    /* 玻璃边走 inset box-shadow 而非 border：纯绘制、不\n       入布局（边距折叠前科见 git 史 b311293）。 */\n    /* 升起投影（任务34 参数表：black .16/r14/y6）与玻璃\n       边同框叠加，纯绘制不入布局。 */\n    box-shadow: inset 0 0 0 0.5px var(--glass-content-border), 0 6px 14px rgba(0, 0, 0, 0.16);\n    -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter-live);\n}\n.editor-body .mn-shift { transition: transform var(--motion-reorder); }\n/* 长按武装呈现（tune_longpress_feel）：按下进入武\n   装即挂 .mn-pressing——充能动画时长由桥按武装规\n   格注入 --mn-press-dur（触摸 480ms / 桌面文本\n   280ms），filter 随 --press-p 自 0.97 加深至\n   0.92（比列表行浅一档：块面含玻璃/图片，深度过\n   大会浑浊）；拾起瞬间桥摘本类、.mn-lifted 接棒，\n   取消/松手同摘即复位。桌面原子块移动拾起无武装\n   期、不经本类。 */\n.editor-body .mn-pressing {\n    animation: mn-press-charge var(--mn-press-dur, 480ms) linear forwards;\n    filter: brightness(calc(1 - 0.03 - 0.05 * var(--press-p, 0)));\n}\nbody.mn-drag-active { user-select: none; -webkit-user-select: none; }\n/* 长按起拖的单元禁 iOS 长按呼出菜单，否则拖动被系统手势吞掉 */\n.editor-body .blk-wrap, .editor-body .md-hit { -webkit-touch-callout: none; }\n/* 音乐输入胶囊是文本输入面：光标在胶囊内时拾起已按文本\n   块口径 disarm，长按选词/粘贴的系统菜单须可用（与裸挂\n   文本块同口径），不随 wrap 的拾起防扰一并压掉。 */\n.editor-body .blk-wrap .music-input-pill { -webkit-touch-callout: default; }\n/* 编辑态块级 Markdown（包括 .md-preview.block 内部）复用阅读态语义层级。 */\n.editor-body .callout {\n    box-sizing: border-box;\n    width: fit-content;\n    max-width: 100%;\n    min-width: 0;\n    border-radius: var(--md-face-radius);\n    padding: 12px 14px;\n    margin: 0.65em 0;\n    font-size: var(--font-14);\n    line-height: 1.6;\n    overflow-wrap: anywhere;\n    border: none;\n}\n.editor-body .callout-note { background: var(--md-callout-note-bg); }\n.editor-body .callout-warning { background: var(--md-callout-warning-bg); }\n.editor-body .callout-tip { background: var(--md-callout-tip-bg); }\n.editor-body .callout-important { background: var(--md-callout-important-bg); }\n.editor-body .callout-caution { background: var(--md-callout-caution-bg); }\n.editor-body .callout-header { display: flex; align-items: center; gap: 8px; min-width: 0; margin-bottom: 5px; }\n.editor-body .callout-icon { flex: 0 0 24px; width: 24px; height: 24px; display: inline-flex; align-items: center; justify-content: center; font-size: 18px; line-height: 1; border-radius: var(--md-face-chip-radius); background: var(--glass-control-bg); border: 0.5px solid var(--glass-control-border); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); }\n.editor-body .callout-icon svg { display: block; width: 14px; height: 14px; }\n.editor-body .callout-title { min-width: 0; font-size: var(--font-15); font-weight: var(--font-weight-bold); color: var(--text-main); letter-spacing: -0.1px; overflow-wrap: anywhere; }\n.editor-body .callout-body { min-width: 0; font-size: var(--font-14); color: var(--text-main); line-height: 1.65; overflow-wrap: anywhere; }\n.editor-body .callout code { background: var(--fill-subtle); padding: 1px 5px; border-radius: var(--md-face-inline-radius); font-size: 0.88em; overflow-wrap: anywhere; }\n\n/* ===== Extended Markdown semantics ===== */\n.markdown-render .callout-collapsible,\n.editor-body .callout-collapsible { padding: 0; overflow: hidden; }\n.markdown-render .callout-collapsible > summary,\n.editor-body .callout-collapsible > summary {\n    display: flex; align-items: center; gap: 8px; min-height: 44px; margin: 0; padding: 3px 14px; line-height: 1.35;\n    cursor: pointer; list-style: none; user-select: none; -webkit-tap-highlight-color: transparent;\n}\n.markdown-render .callout-collapsible > summary::-webkit-details-marker,\n.editor-body .callout-collapsible > summary::-webkit-details-marker { display: none; }\n.markdown-render .callout-collapsible > summary::after,\n.editor-body .callout-collapsible > summary::after {\n    content: \"⌄\"; margin-left: auto; color: var(--text-secondary); font-size: var(--font-16);\n    transition: transform 0.16s ease;\n}\n.markdown-render .callout-collapsible[open] > summary::after,\n.editor-body .callout-collapsible[open] > summary::after { transform: rotate(180deg); }\n.markdown-render .callout-collapsible > summary:focus-visible,\n.editor-body .callout-collapsible > summary:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: -3px; }\n.markdown-render .callout-collapsible > .callout-body,\n.editor-body .callout-collapsible > .callout-body { padding: 0 14px 12px; }\n.markdown-render .callout-collapsible .callout-header,\n.editor-body .callout-collapsible .callout-header { margin-bottom: 0; }\n\n.markdown-render .math-source,\n.editor-body .math-source { white-space: pre-wrap; overflow-wrap: anywhere; }\n.markdown-render .moment-wiki-link,\n.editor-body .moment-wiki-link { color: var(--md-link-color); text-decoration: underline; text-decoration-style: dashed; text-underline-offset: 0.18em; }\n.markdown-render .moment-wiki-link:hover,\n.editor-body .moment-wiki-link:hover { text-decoration-style: solid; }\n.markdown-render .moment-wiki-link:focus-visible,\n.editor-body .moment-wiki-link:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 3px; border-radius: var(--radius-2); }\n.markdown-render .footnote-ref,\n.editor-body .footnote-ref { font-size: 0.76em; line-height: 0; vertical-align: super; }\n.markdown-render .footnotes,\n.editor-body .footnotes { margin: 1.2em 0 0; padding-top: 0.7em; border-top: 1px solid var(--border-color); color: var(--text-secondary); font-size: var(--font-13); }\n.markdown-render .footnotes ol,\n.editor-body .footnotes ol { margin: 0; padding-left: 1.5em; }\n.markdown-render .footnotes li,\n.editor-body .footnotes li { padding: 0.2em 0; overflow-wrap: anywhere; }\n.markdown-render .footnote-backlinks,\n.editor-body .footnote-backlinks { display: inline-flex; flex-wrap: wrap; gap: 4px; margin-left: 0.35em; }\n.markdown-render .footnote-backref,\n.editor-body .footnote-backref { display: inline-flex; min-width: 32px; min-height: 32px; align-items: center; justify-content: center; color: var(--md-link-color); text-decoration: none; border-radius: var(--radius-6); }\n.markdown-render .footnote-backref:focus-visible,\n.editor-body .footnote-backref:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 1px; }\n.markdown-render sup,\n.markdown-render sub,\n.editor-body sup,\n.editor-body sub { font-size: 0.76em; line-height: 0; }\n\n/* 数学公式（core::mathml 的 MathML 输出）：块级居中可横滚、\n   行内随文、失败原码红色——视觉口径对齐原版 .math-* 三件套，\n   math 元素本身由浏览器原生 MathML 排版（系统数学字体）。 */\n.markdown-render .math-block,\n.editor-body .math-block {\n    box-sizing: border-box; width: fit-content; max-width: 100%; margin: 0.75em auto; overflow-x: auto; overflow-y: hidden;\n    padding: var(--md-face-pad-v) var(--md-face-pad-h); text-align: center; overscroll-behavior-x: contain;\n    background: var(--md-face-math-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-radius);\n    -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter);\n}\n.markdown-render .math-inline,\n.editor-body .math-inline {\n    /* 长行内公式内滚入栏（任务22：556px 长式在窄屏/双栏\n       撑爆页面横溢；MathML 不在运算符处折行，overflow-wrap\n       无效）。与 .math-block 同为内滚设计面；line-height:1\n       + padding 2px 使段高与随文形态逐值一致（双引擎量测）。\n       基线口径（2026-12-12 真机实报 pill 上抬）：inline-block\n       带 overflow≠visible 时基线退化为底边距边，整面被抬到\n       正文基线之上（双引擎量测面底=基线、字形高 1–3px，\n       分数式行高多撑 5.2px）；inline-flex 的基线认首个\n       flex 项（math 本体）基线，横滚保留且与 overflow:visible\n       逐值一致（probe_substitute 基线断言锁）。 */\n    display: inline-flex; align-items: baseline; max-width: 100%; overflow-x: auto; overflow-y: hidden;\n    vertical-align: baseline; line-height: 1; padding: 2px 0;\n    overscroll-behavior-x: contain;\n}\n.markdown-render .math-source,\n.editor-body .math-source { white-space: pre-wrap; overflow-wrap: anywhere; color: var(--icon-danger); }\n/* 字号口径（实证）：原版 katex.min.css 的 .katex 名义字号为\n   1.21em，但原版自身 editor.css 有更高优先级的\n   .editor-body/.markdown-render .katex{font-size:1em} 覆盖，\n   编辑与导出语境的实际字号均为 1em——此处与之对齐，块级与\n   行内同值。 */\n.markdown-render math,\n.editor-body math {\n    font-size: 1em;\n    /* 数学字体栈（残差根治）：不设字体时 math 元素继承正文\n       字体链，符号字形会按文档语言回退到 CJK 字体（全角\n       advance，如 ∥/∈/∪ 在应用内被撑到 1em 宽）；显式以\n       数学字体打头（iOS=STIX Two Math、Windows=Cambria\n       Math、本机=Noto Sans Math），generic math 兜底，\n       使字形 advance 回到数学字体口径（实测量测见\n       probe_katex_residual Part B 与 mech2 分解）。 */\n    font-family: \"STIX Two Math\", \"Cambria Math\", \"Latin Modern Math\", \"Noto Sans Math\", math, serif;\n}\n/* mtd 纵向内衬恢复（矩阵总高根治）：base.css 的全局\n   *{padding:0} 重置误伤 MathML 的 UA 样式——Chromium 下\n   mtable 行高由「行内容 + mtd 纵向内衬（UA 0.5ex）」决定，\n   且 rowspacing 属性在本引擎不生效（0em 与 3em 实测同高），\n   内衬被清零后矩阵被压扁（2×2 字母阵 24px vs 原版 KaTeX\n   38.4px）。此处恢复纵向内衬；横向保持 0——列距已由\n   mtable 的 columnspacing 按原版量测校准（core::mathml\n   列距表），不叠加。单位用 em 而非 UA 的 ex（2026-11-22\n   残差线实测）：math 字体栈落地后 ex 随字体漂移——Noto\n   Sans Math 的 ex 比参照字体大约 17%，0.5ex 使每行内衬\n   多出 1.22px、矩阵总高整体回涨；0.23em = 参照字体下\n   0.5ex 的物理值（3.67px @16px），与原版固定行距口径\n   对齐且不随数学字体切换漂移。\n   量测：probe_mtable_mech6 / probe_matrix_height /\n   probe_katex_mech6（字体栈变体对照）。 */\n.markdown-render mtd,\n.editor-body mtd { padding-block: 0.23em; }\n/* 块级公式的内层上下距：原版 .math-block 内的 .katex-display\n   有 margin:0.35em 0，此处给块内的 math 元素同值。 */\n.markdown-render .math-block math,\n.editor-body .math-block math { margin: 0.35em 0; }\n/* 段中 $$…$$ 的包裹是 span.math-block（见 blocks.rs MathSpan），\n   需显式块级化才能与原版段中 div.math-block 的几何一致。 */\n.markdown-render span.math-block,\n.editor-body span.math-block { display: block; }\n\n.moment-highlight { display: inline; padding: 1px 3px; border-radius: var(--radius-6); background: var(--md-face-highlight-bg); color: var(--text-main); font-weight: var(--font-weight-bold); }\n/* 正文 hashtag（任务39 融合改判，取代 2026-12-05\n   蓝字无胶囊口径）：玻璃标签 chip 形态——accent 字\n   +fill-accent-10 底+999 圆角，与首页标签同构；含\n   # 本体（模型字面即呈现），字号随正文。 */\n.mn-tag-text { color: var(--glass-label-accent); background: var(--md-face-tag-bg); border-radius: var(--md-face-chip-radius); padding: 1px 7px; }\n/* 不透明原子占位（旧端保真，任务32）：未知 typed 行内节点\n   的编辑面承载——面底+圆角示意整体不可拆，文本照常显。 */\n.mn-atom { background: var(--fill-hover); border-radius: 4px; padding: 0 4px; }\n/* 行内原子面（引用+callout 一期、二期短代码）：与文本同行\n   混排的 inline-block 面，令牌全走 MdFace（任务39 单源）\n   ——引用玻璃面+引号标（块级 blockquote 同构缩小）、\n   callout 变体底+图标字标（块级 .callout 同底色令牌）。\n   整体不可拆：折行以原子为一格、超宽封顶容器宽、面内\n   文本自折；基线对齐同行文本。编辑面类名由桥装饰\n   （apply.js decorateAtoms 按 data-mn-atom 派生）、只读\n   面由 blocks::atom_face_class 出同名类，单口径。 */\n.mn-atom-quote, .mn-atom-callout, .mn-atom-code { display: inline-block; box-sizing: border-box; max-width: calc(100% - 8px); vertical-align: baseline; white-space: pre-wrap; overflow-wrap: anywhere; border-radius: var(--md-face-inline-face-radius); padding: 3px 10px; margin: 0 4px; line-height: 1.35; -webkit-user-select: all; user-select: all; }\n.mn-atom-quote { background: var(--md-face-bg); border: 0.5px solid var(--md-face-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); padding-left: 24px; position: relative; font-size: 15px; }\n.mn-atom-quote::before { content: \"\\201C\"; position: absolute; left: 8px; top: 0; color: var(--glass-label-accent); font-weight: var(--font-weight-bold); line-height: inherit; }\n.mn-atom-callout { padding-left: 34px; position: relative; font-size: var(--font-14); }\n.mn-atom-callout::before { position: absolute; left: 10px; top: 50%; transform: translateY(-50%); width: var(--md-face-callout-chip-inline); height: var(--md-face-callout-chip-inline); display: inline-flex; align-items: center; justify-content: center; border-radius: var(--md-face-chip-radius); background: var(--glass-control-bg); border: 0.5px solid var(--glass-control-border); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); font-weight: var(--font-weight-bold); font-size: 10px; line-height: 1; }\n.mn-atom-callout-note { background: var(--md-callout-note-bg); }\n.mn-atom-callout-note::before { content: \"i\"; color: var(--md-callout-note-icon); }\n.mn-atom-callout-warning { background: var(--md-callout-warning-bg); }\n.mn-atom-callout-warning::before { content: \"!\"; color: var(--md-callout-warning-icon); }\n.mn-atom-callout-tip { background: var(--md-callout-tip-bg); }\n.mn-atom-callout-tip::before { content: \"\\2713\"; color: var(--md-callout-tip-icon); }\n.mn-atom-callout-important { background: var(--md-callout-important-bg); }\n.mn-atom-callout-important::before { content: \"\\2605\"; color: var(--md-callout-important-icon); }\n.mn-atom-callout-caution { background: var(--md-callout-caution-bg); }\n.mn-atom-callout-caution::before { content: \"\\2715\"; color: var(--md-callout-caution-icon); }\n.mn-atom-code { border-radius: var(--md-face-inline-radius); background: var(--md-face-code-bg); border: 0.5px solid var(--md-face-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); font-family: var(--font-family-mono); font-size: 13px; white-space: pre-wrap; }\n/* 代码原子语言 chip（I2）：data-lang 非空才出尾标，\n   与 pre[data-lang] chip 同令牌小字。 */\n.mn-atom-code[data-lang]:not([data-lang=\"\"])::after { content: attr(data-lang); margin-left: 6px; padding: 0 6px; border-radius: var(--md-face-chip-radius); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); border: 0.5px solid var(--glass-control-border); color: var(--md-text-muted); font-size: var(--font-11); pointer-events: none; }\n/* 原子化扩集逐型面（2026-12-12 除表格外全型）：面宽随\n   文、inline-block 同行混排、命中只认面本身；标题字号\n   走 MD 标题令牌、待办/列表带标记位、公式走数学面、\n   无文型（divider/image/gallery）以线/标签 chip 承载。 */\n.mn-atom-heading, .mn-atom-todo, .mn-atom-bullet, .mn-atom-number, .mn-atom-formula, .mn-atom-math, .mn-atom-imagetextrow { display: inline-block; box-sizing: border-box; max-width: calc(100% - 8px); vertical-align: baseline; white-space: pre-wrap; overflow-wrap: anywhere; margin: 0 4px; -webkit-user-select: all; user-select: all; }\n.mn-atom-heading { font-weight: var(--font-weight-bold); letter-spacing: -0.02em; line-height: 1.28; background: var(--md-face-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-inline-face-radius); padding: 3px 10px; }\n.mn-atom-heading1 { font-size: var(--md-heading-h1); line-height: 1.2; }\n.mn-atom-heading2 { font-size: var(--md-heading-h2); }\n.mn-atom-heading3 { font-size: var(--md-heading-h3); }\n.mn-atom-todo, .mn-atom-bullet, .mn-atom-number { position: relative; padding: 3px 8px 3px 26px; line-height: 1.35; border-radius: var(--md-face-inline-radius); background: var(--fill-subtle); }\n.mn-atom-todo::before { content: \"\"; position: absolute; left: 7px; top: 0.32em; width: 13px; height: 13px; border: 1.5px solid var(--text-secondary); border-radius: 50%; box-sizing: border-box; }\n.mn-atom-todo-done { color: var(--text-secondary); text-decoration: line-through; }\n.mn-atom-todo-done::before { background: var(--md-checkbox-checked); border-color: var(--md-checkbox-checked); }\n.mn-atom-bullet::before { content: \"\\2022\"; position: absolute; left: 10px; top: 0; font-weight: var(--font-weight-bold); }\n.mn-atom-number::before { content: attr(data-num) \".\"; position: absolute; left: 7px; top: 0; color: var(--text-secondary); font-weight: var(--font-weight-bold); }\n.mn-atom-formula, .mn-atom-math { background: var(--md-face-math-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-inline-radius); padding: 3px 10px; line-height: 1.35; font-style: italic; }\n.mn-atom-math { padding: 3px 10px; border-radius: var(--md-face-inline-face-radius); text-align: center; }\n.mn-atom-divider { display: inline-block; width: 72px; max-width: 40%; height: 1px; vertical-align: middle; margin: 0 6px; padding: 0; background: linear-gradient(to right, transparent, var(--border-color), transparent); -webkit-user-select: all; user-select: all; }\n.mn-atom-image, .mn-atom-gallery { display: inline-block; box-sizing: border-box; max-width: calc(100% - 8px); vertical-align: baseline; margin: 0 4px; padding: 3px 14px; line-height: 1.35; border: 0.5px dashed var(--glass-content-border); border-radius: var(--radius-22); background: var(--glass-content-bg); color: var(--text-secondary); font-size: var(--font-13); -webkit-user-select: all; user-select: all; }\n.mn-atom-image::before, .mn-atom-gallery::before { content: attr(data-label); }\n.mn-atom-imagetextrow { padding: 3px 12px 3px 30px; line-height: 1.35; position: relative; border: 0.5px solid var(--glass-content-border); border-radius: var(--radius-22); background: var(--glass-content-bg); }\n.mn-atom-imagetextrow::before { content: \"\"; position: absolute; left: 8px; top: 50%; width: 14px; height: 14px; transform: translateY(-50%); border: 1.5px solid var(--text-secondary); border-radius: 4px; box-sizing: border-box; }\n.mn-atom::selection { background: var(--fill-accent-35); }\n/* 原子子编辑浮层（体检线2 与 iOS atomEditPanel 同序\n   同规：标题认型→callout 变体 chip→编辑区→取消/\n   保存双钮；容器走斜杠面板玻璃面、内距 12 与 iOS\n   同值，标题/双钮复用 slash-link-* 单源，编辑区\n   对齐 iOS minHeight 72/圆角 10/fillSubtle）。 */\n/* 面板高钳认键盘带：max-height 扣 --mn-kb-h，键盘在\n   位时面板底不沉键盘下；apply.js placeAtomPanel 同认\n   带底钳顶/高并在 vv resize 复钳，高超带内容内滚。 */\n.mn-atom-editor-wrap { position: fixed; z-index: 90; box-sizing: border-box; max-width: calc(100vw - 16px); max-height: calc(100dvh - var(--mn-kb-h, 0px) - 16px); overflow-y: auto; padding: 12px; background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-22); box-shadow: 0 8px 28px rgba(0, 0, 0, 0.18); animation: slashIn var(--motion-slash) ease both; }\n.mn-atom-editor-wrap .slash-link-form { padding: 0; }\n.mn-atom-variants { display: flex; flex-wrap: wrap; gap: 6px; }\n.mn-atom-variants button { box-sizing: border-box; min-height: 32px; padding: 0 10px; border: 0; border-radius: var(--radius-999); background: var(--fill-hover); color: var(--text-main); font: var(--font-weight-bold) var(--font-12)/1 var(--font-family-base); cursor: pointer; }\n.mn-atom-variants button.sel { background: var(--color-accent); color: #fff; }\n.mn-atom-editor { box-sizing: border-box; width: 100%; min-height: 72px; padding: 9px 11px; border: 1px solid var(--border-color); border-radius: var(--radius-10); outline: none; background: var(--fill-subtle); color: var(--text-main); font: var(--font-14)/1.4 var(--font-family-base); resize: vertical; }\n.mn-atom-editor:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n.moment-strikethrough { background: var(--fill-hover); padding: 0 2px; }\n.wiki-backlinks { box-sizing: border-box; width: min(100%, 720px); margin: 24px auto 0; padding: 14px 0 0; border-top: 1px solid var(--border-color); }\n.wiki-backlinks-title { margin: 0 0 6px; color: var(--text-secondary); font-size: var(--font-12); font-weight: var(--font-weight-bold); }\n.wiki-backlinks-list { display: flex; flex-direction: column; gap: 2px; }\n.wiki-backlink { display: flex; align-items: center; gap: 8px; width: 100%; min-height: 44px; padding: 6px 8px; border: 0; border-radius: var(--radius-10); background: transparent; color: var(--md-link-color); font: inherit; text-align: left; cursor: pointer; }\n.wiki-backlink:hover, .wiki-backlink:active { background: var(--fill-hover); }\n.wiki-backlink:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n.wiki-backlink::before { content: \"↗\"; flex: none; color: var(--text-secondary); }\n\n/* ContentEditable todo blocks use the same compact rhythm and wrap as preview todos. */\n.editor-body [data-type=\"todo\"] .todo-text {\n    min-width: 0;\n    overflow-wrap: anywhere;\n    word-break: break-word;\n}\n.editor-body [data-type=\"todo\"].is-checked .todo-text {\n    color: var(--md-text-muted);\n    text-decoration: line-through;\n}\n.editor-body [data-type=\"todo\"] .todo-checkbox::before { width: 22px; height: 22px; }\n\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px) {\n    .editor-spread > .editor-body h1, .editor-spread > .editor-body .blk-h1, .editor-spread > .editor-body .md-src.md-edit-h1, .editor-spread > .editor-body .md-src .md-heading-h1 { font-size: clamp(var(--md-heading-h2), 2.4vw, var(--md-heading-h1)); }\n    .editor-spread > .editor-body h2, .editor-spread > .editor-body .blk-h2, .editor-spread > .editor-body .md-src.md-edit-h2, .editor-spread > .editor-body .md-src .md-heading-h2 { font-size: clamp(var(--md-heading-h3), 2vw, var(--md-heading-h2)); }\n    .editor-spread > .editor-body h3, .editor-spread > .editor-body .blk-h3, .editor-spread > .editor-body .md-src.md-edit-h3, .editor-spread > .editor-body .md-src .md-heading-h3 { font-size: clamp(var(--md-heading-h4), 1.7vw, var(--md-heading-h3)); }\n    .editor-spread > .editor-body h4, .editor-spread > .editor-body .blk-h4, .editor-spread > .editor-body .md-src.md-edit-h4, .editor-spread > .editor-body .md-src .md-heading-h4 { font-size: clamp(var(--font-16), 1.45vw, var(--md-heading-h4)); }\n\n    /* 列表源码编辑行高与 spread 渲染 body 同值（1.72），\n       防编辑/渲染切换行高跳变（任务22 量测）。 */\n    .editor-spread > .editor-body .md-src.md-edit-list { line-height: 1.72; }\n    .editor-spread > .editor-body .img-text-card .itc-text,\n    .editor-spread > .editor-body .img-text-row .itr-text {\n        box-sizing: border-box;\n        min-width: 0;\n        overflow-wrap: anywhere;\n        word-break: break-word;\n    }\n}\n    /* ===== Single contentEditable editor styles ===== */\n    [contenteditable]:focus { outline: none; }\n    .editor-body { min-height: 200px; padding: 4px 0; position: relative; }\n    /* 占位色收敛（fix_web_placeholder_aa）：旧 --text-\n       secondary × opacity 0.45 稀释实效浅 1.85 / 深\n       2.16 跌 AA——改走 --color-placeholder 令牌单点、\n       稀释退役（与 §49 G5 同型根治）。 */\n    .editor-body.show-placeholder::before { content: '点击此处开始输入文字，或输入/使用快捷功能命令面板'; position: absolute; top: 6px; left: 0; color: var(--color-placeholder); pointer-events: none; font-size: var(--md-font-body); user-select: none; }\n    /* 待办几何对齐 iOS（2026-12-09 模拟器量测）：圆径 22、文起点 62\n       （左内距 6 + 44 命中槽 + gap 12，圆左缘 17）、单行行高 34\n       （iOS 行盒 28 + 段间 6）、勾选锚首行字形中心（多行不随整行\n       居中，44 槽负边距溢出不撑行）；圆心原锚行盒\n       中心（行顶+14），PingFang/YaHei 字形墨迹中心\n       约行顶+15.3，translateY(1.25px) 视觉锚字形\n       中心、布局账不变（2026-12-09 下沉排查，导出\n       壳同值）。 */\n    .editor-body [data-type=\"todo\"] { display: flex; align-items: flex-start; gap: 12px; min-height: 34px; margin: 0; padding: 3px 8px 3px 6px; background: transparent; border: 0; border-radius: var(--radius-10); transition: background-color 0.15s ease; }\n    .editor-body [data-type=\"todo\"]:hover { background: var(--fill-hover); }\n    .editor-body [data-type=\"todo\"]:active { background: var(--fill-hover-strong); }\n    .editor-body [data-type=\"todo\"] .todo-checkbox { appearance: none; -webkit-appearance: none; box-sizing: border-box; width: 44px; height: 44px; flex: 0 0 44px; display: grid; place-content: center; padding: 0; margin: -8px 0; border: 0; background: transparent; cursor: pointer; border-radius: 50%; transform: translateY(1.25px); }\n    .editor-body [data-type=\"todo\"] .todo-checkbox::before { content: \"\"; grid-area: 1 / 1; box-sizing: border-box; width: 22px; height: 22px; border: 1.75px solid var(--md-checkbox-border); border-radius: 50%; background: transparent; transition: background-color 0.15s ease, border-color 0.15s ease; }\n    .editor-body [data-type=\"todo\"] .todo-checkbox:checked::before { background: var(--md-checkbox-checked); border-color: var(--md-checkbox-checked); }\n    .editor-body [data-type=\"todo\"] .todo-checkbox:checked::after { content: \"\"; grid-area: 1 / 1; justify-self: center; align-self: center; width: 5px; height: 9px; margin-top: -2px; border: solid var(--md-checkbox-check); border-width: 0 2px 2px 0; transform: rotate(45deg); }\n    .editor-body [data-type=\"todo\"] .todo-checkbox:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 1px; }\n    .editor-body .atomic { box-sizing: border-box; min-width: 0; max-width: 100%; user-select: none; -webkit-user-select: none; cursor: default; }\n    /* 跨块/全篇选区绘制面（selection.js syncDocSelPaint）：\n       常态 none 防抢选，选区在场放开 text 使原子/预览块\n       逐块绘高亮（Range 相交不等于绘制，生产端测实证）。 */\n    .editor-body.mn-doc-selected .atomic, .editor-body.mn-doc-selected .atomic *,\n    .editor-body.mn-doc-selected .md-preview, .editor-body.mn-doc-selected .md-preview *,\n    .editor-body.mn-doc-selected .md-hit, .editor-body.mn-doc-selected .md-hit *,\n    .editor-body.mn-doc-selected [data-wrapbid], .editor-body.mn-doc-selected [data-wrapbid] * { user-select: text; -webkit-user-select: text; }\n    /* 普通文本面同绘：默认 ::selection 在失焦/跨宿主时\n       各引擎呈灰或不绘（云端实跑全选无蓝），全篇选区\n       在场时正文面显式认 accent 绘制单点。 */\n    .editor-body.mn-doc-selected ::selection { background: var(--fill-accent-35); }\n    .editor-body.mn-doc-selected .atomic::selection, .editor-body.mn-doc-selected .atomic *::selection,\n    .editor-body.mn-doc-selected .md-preview::selection, .editor-body.mn-doc-selected .md-preview *::selection,\n    .editor-body.mn-doc-selected .md-hit::selection, .editor-body.mn-doc-selected .md-hit *::selection,\n    .editor-body.mn-doc-selected [data-wrapbid]::selection, .editor-body.mn-doc-selected [data-wrapbid] *::selection { background: var(--fill-accent-35); }\n    .editor-body .atomic.attachment { margin: 8px 0; border-radius: var(--radius-32); corner-shape: round; overflow: hidden; }\n    /* 媒体原子块卡缘侧边距归零（用户 2026-11-28 改判）：与图文/链接/附件卡\n       同口径贴卡内缘全宽；原 36px 缩进（原版度量）退役，瓦间缝走单一\n       令牌 --media-gap，见 docs/reports/fix_web_gallery_add.md。 */\n    .editor-body .atomic[data-type=\"image\"],\n    .editor-body .atomic[data-type=\"gallery\"] { margin: 8px 0; }\n\n    .editor-body .atomic.attachment img { max-width: 100%; border-radius: var(--radius-32); corner-shape: round; display: block; }\n    .editor-body .attachment-file { box-sizing: border-box; width: 100%; min-width: 0; max-width: 100%; padding: 16px 20px; background: var(--glass-content-bg); border-radius: var(--radius-32); color: var(--glass-label-color); border: 0.5px solid var(--glass-content-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); display: flex; align-items: center; gap: 10px; cursor: pointer; transition: opacity 0.15s; touch-action: manipulation; -webkit-touch-callout: none; }\n    .editor-body .attachment-file:active { opacity: 0.6; }\n    .editor-body .attachment-file .att-icon { font-size: 1.5rem; flex-shrink: 0; }\n    .editor-body .attachment-file .att-name { flex: 1; font-size: 0.875rem; font-weight: var(--font-weight-bold); color: var(--text-main); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }\n    .editor-body .attachment-file .att-hint { font-size: 0.6875rem; color: var(--text-secondary); flex-shrink: 0; background: var(--fill-hover-strong); padding: 2px 10px; border-radius: var(--radius-999); }\n    .editor-body .atomic-placeholder { padding: 24px; text-align: center; background: var(--glass-content-bg); border-radius: var(--radius-32); corner-shape: round; color: var(--text-secondary); font-size: 0.9375rem; border: 0.5px solid var(--glass-content-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); }\n    .editor-body .link-card-block, .editor-body .link-card-err { box-sizing: border-box; width: 100%; min-width: 0; max-width: 100%; margin: 8px 0; border-radius: var(--radius-32); corner-shape: round; overflow: hidden; background: var(--glass-content-bg); border: 0.5px solid var(--glass-content-border); cursor: pointer; -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); }\n    .editor-body .link-card-skeleton { box-sizing: border-box; min-width: 0; max-width: 100%; margin: 8px 0; border-radius: var(--radius-32); corner-shape: round; overflow: hidden; cursor: pointer; break-inside: avoid; page-break-inside: avoid; background: var(--glass-content-bg); border: 0.5px solid var(--glass-content-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); }\n    .editor-body a.link-card-block { display: block; color: inherit; text-decoration: none; }\n    .editor-body .music-card-error { display: flex; align-items: center; gap: 10px; padding: 8px 10px; cursor: default; }\n    .editor-body .music-card-error-icon { flex: 0 0 auto; }\n    .editor-body .music-card-error-url { flex: 1 1 auto; min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; color: var(--text-main); cursor: pointer; }\n    .editor-body .music-card-error-url:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n    .editor-body .music-card-retry { box-sizing: border-box; flex: 0 0 auto; min-width: 44px; min-height: 44px; padding: 0 12px; border: 0; border-radius: var(--radius-999); background: var(--fill-hover-strong); color: var(--color-accent-fg); font: inherit; font-size: var(--font-13); font-weight: var(--font-weight-bold); cursor: pointer; }\n    .editor-body .music-card-retry:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n    /* 骨架屏（原版 cards.css 移植，加载动效按现行口径改脉冲）：\n       封面 2.4/1 + 三行骨架。供色沿革：初代封面与三行同走\n       呼吸脉冲（--border-color 静息端 ↔ --glass-content-\n       border 峰值端）——fix_card_skeleton_face_color 改判\n       后封面属图区占位面、恒引卡面变量 --glass-content-bg\n       且退出脉冲；三行属字形占位（面上的线条、非面本身，\n       与面同色即不可见）保留 --border-color 脉冲，脉冲时\n       长 1.4s 按骨架脉冲惯例量级取字面值；封面区无转圈。 */\n    /* 接缝分割线（fix_card_zone_divider）：骨架封面（图区占位\n       面）与下方字形线条区同卡面无界——封面底缘（既有接缝裁\n       切点）恒绘发丝线、--border-color 单点、inset 阴影不入\n       布局（与原生音乐骨架封面同式）。 */\n    .link-card-skeleton-cover { width: 100%; aspect-ratio: 2.4 / 1; background: var(--glass-content-bg); box-shadow: inset 0 -1px var(--border-color); }\n    @keyframes mynoteSkeletonPulse { from { background-color: var(--border-color); } to { background-color: var(--glass-content-border); } }\n    @media (prefers-reduced-motion: reduce) { .editor-body .link-card-skeleton-cover, .editor-body .link-card-skeleton-line { animation: none; } }\n    .link-card-skeleton-body { padding: 10px 14px 12px; display: flex; flex-direction: column; gap: 8px; }\n    .link-card-skeleton-line { height: 12px; border-radius: var(--radius-6); background: var(--border-color); animation: mynoteSkeletonPulse 1.4s ease-in-out infinite alternate; }\n    /* 音乐输入/兜底胶囊（原版渲染器内联样式转类） */\n    .editor-body .music-input-pill { padding: 12px 18px; border-radius: var(--radius-999); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); border: 0.5px solid var(--glass-control-border); font-size: var(--font-14); color: var(--text-main); display: flex; align-items: center; gap: 10px; }\n    /* 可编辑态胶囊（data-btype=musicInput）：单行文本入口，\n       块级排版才有正常的光标/组字行为（flex 容器做宿主会\n       让 contenteditable 的光标与选区错位） */\n    .editor-body .music-input-pill[data-btype=\"musicInput\"] { display: block; cursor: text; white-space: nowrap; overflow: hidden; }\n    .editor-body .music-pill { padding: 12px 16px; border-radius: var(--radius-999); background: var(--glass-content-bg); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); border: 0.5px solid var(--glass-content-border); font-size: var(--font-14); color: var(--text-main); display: flex; align-items: center; gap: 10px; text-decoration: none; }\n    .editor-body .lkc-cover { box-sizing: border-box; width: 100%; max-width: 100%; aspect-ratio: 2.4/1; overflow: hidden; background: var(--glass-content-bg); }\n    .editor-body .lkc-cover img { width: 100%; height: 100%; object-fit: cover; display: block; margin: 0; border-radius: 0; }\n    .editor-body .lkc-body { box-sizing: border-box; width: 100%; min-width: 0; max-width: 100%; padding: 10px 14px 12px; }\n    .editor-body .lkc-body.has-cover { padding-top: 6px; }\n    .editor-body .lkc-title { min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; font-size: 0.875rem; font-weight: var(--font-weight-bold); line-height: 1.4; color: var(--text-main); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }\n    .editor-body .lkc-subtitle { min-width: 0; max-width: 100%; overflow-wrap: anywhere; word-break: normal; font-size: 0.75rem; color: var(--text-secondary); line-height: 1.3; margin-top: 3px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }\n    .editor-body .lkc-source { min-width: 0; max-width: 100%; font-size: 0.6875rem; color: var(--text-secondary); margin-top: 4px; display: flex; align-items: center; gap: 5px; }\n    .editor-body .lkc-source-icon { display: inline-flex; align-items: center; flex-shrink: 0; }\n    .editor-body .lkc-source-dot { width: 3px; height: 3px; border-radius: var(--radius-circle); background: var(--text-secondary); opacity: 0.4; flex-shrink: 0; }\n    .editor-body .lkc-source-text { flex: 1 1 auto; min-width: 0; max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }\n    @keyframes toastSpin { to { transform: rotate(360deg); } }\n    .editor-body .md-preview { margin: 0.2em 0; cursor: pointer; border-radius: var(--radius-999); padding: 2px 12px; transition: background 0.15s; user-select: none; -webkit-user-select: none; display: inline-block; background: var(--glass-content-bg); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--glass-content-filter); border: 0.5px solid var(--glass-content-border); }\n    .editor-body .md-preview-inline { cursor: pointer; }\n    .editor-body .md-preview:hover { background: var(--fill-hover); }\n    .editor-body .md-preview.block { display: block; width: fit-content; max-width: 100%; border-radius: 0; padding: 0; background: transparent; border: none; overflow: visible; margin: 4px 0; min-width: 0; -webkit-backdrop-filter: none; backdrop-filter: none; cursor: pointer; }\n    .editor-body .md-preview.block:hover { background: transparent; cursor: pointer; }\n    .editor-body .md-preview.block > *:hover { cursor: pointer; }\n    .editor-body .md-preview.block > *:last-child { margin-bottom: 0; }\n    .editor-body .md-preview > *:first-child { margin-top: 0; }\n    /* 分隔线块间距归容器：hr 是预览块唯一子元素，上两\n       条首/末清零把 hr 自身 0.85em 上下距全吃掉，容器\n       只剩 4px——线压结尾段（种子篇实测线下距正文\n       4px、线与字顶同高）。hr 无文本盒、间距本就该由\n       块容器承担：容器 margin 取 hr 原口径 0.85em，\n       与相邻块 margin 折叠取大，上下各得 13.6px。 */\n    .editor-body .md-preview.block:has(> hr) { margin: 0.85em 0; }\n    /* 栏首/文首的 MD 面块不带上距：容器 4px margin 在\n       栏内不与栏外折叠，右栏以表格起头时整栏比左栏\n       低 4px（两列错位残差）；首块上距本无相邻块可\n       分隔，归零与正文首块（margin-top 0）对齐。分\n       隔线首块除外——其 0.85em 是线本身的呼吸距。 */\n    .editor-body > .md-hit:first-child > .md-preview.block:not(:has(> hr)),\n    .editor-body .editor-column > .md-hit:first-child > .md-preview.block:not(:has(> hr)) { margin-top: 0; }\n    /* 编辑态首块同口径：md-src 首块上距归零与渲染态\n       首块对齐（标题 .65em/引用 4px 不再致两态 y 跳变）。 */\n    .editor-body > .md-src.md-src:first-child,\n    .editor-body .editor-column > .md-src.md-src:first-child { margin-top: 0; }\n    /* MD 双态呈现（web-md-bistate-view）：渲染态 .md-hit\n       （data-mdstate=\"render\"）整块为回编辑热区，键盘聚焦\n       环与 .md-preview 的 focus-visible 同口径；源码编辑\n       态 .md-src（data-mdstate=\"edit\"，挂在 mdsrc 编辑元\n       素上）以静面底色 + 内嵌环与渲染正文分界——背景与\n       内嵌阴影均不入布局，两态切换零位移；骨架弱化\n       （双态套用批 §2.8④）：挂载初值由\n       md_source_painted_html 把骨架段包 .md-skel span、\n       以 MD 域次级色弱化，正文逐字不变、为视觉主体\n       （span 对 innerText 透明、与纯文本编辑模型相\n       容；打字新生骨架下次进入编辑态时才弱化）。公式\n       渲染复用既有 .math-* 口径（core MathML），在热\n       区内光标与整块同为指针（点击公式即点整块、同\n       入源码编辑）。 */\n    /* 命中收窄至面本身（2026-12-12 原子化裁定）：行热区\n       随内容宽、不再整行占宽；左缘对齐 72ch 正文列，\n       面外空白点击由 canvas 侧空白路由落该段文本光标、\n       不串邻段。 */\n    .editor-body .md-hit { box-sizing: border-box; width: fit-content; max-width: min(100%, var(--mn-measure, 72ch)); margin-left: calc((100% - min(100%, var(--mn-measure, 72ch))) / 2); }\n    /* 块公式面居中（阅读面同口径）：热区 shrink-wrap 会\n       使面内 margin:auto 失效贴左、进编辑态居中盒跳变，\n       公式热区撑满列宽使面居中、两态同轴。 */\n    .editor-body .md-hit:has(.math-block) { width: min(100%, var(--mn-measure, 72ch)); }\n    .editor-body .md-hit:has(.math-block) .md-preview.block { width: 100%; }\n    .editor-body .md-hit:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n    /* 编辑框收至文本宽（用户 2026-12-09）：fit-content\n       不占满行（待办除外，见 .md-edit-todo）；框内留白\n       上下 3/左右 8，负边距等值补偿使文本落点与渲染\n       态逐值一致（混合渲染零跳变不回退）；长文本\n       max-width 封顶折行不溢出，空骨架 min-width 保\n       光标落脚面。 */\n    @property --mn-measure { syntax: '<length>'; inherits: true; initial-value: 0px; }\n    .editor-body { --mn-measure: 72ch; }\n    /* pre-wrap 保源码空格：normal 下 innerText 折叠\n       连续空格（表格空单元格「|  |」→「| |」），\n       mdCaretLine 行长与源码坐标错位、回车行进\n       劈行丢格（云端实测 2026-12-10）。 */\n    .editor-body .md-src { white-space: pre-wrap; overflow-wrap: anywhere; box-sizing: border-box; width: fit-content; max-width: min(100%, var(--mn-measure, 72ch)); min-width: 2.5em; padding: 3px 8px; margin: -3px 0 calc(0.5em - 3px) calc((100% - min(100%, var(--mn-measure, 72ch))) / 2 - 8px); background: var(--fill-subtle); border-radius: var(--radius-8); box-shadow: inset 0 0 0 1px var(--border-color); }\n    .editor-body .md-src .md-skel { color: var(--md-text-muted); }\n    /* 混合渲染（斜杠混合批）：源码编辑态呈现对齐渲染态\n       几何，提交前后零跳变。标题/引用标记零宽隐藏\n       （font-size:0，光标落点即文字起点/引用内距后，\n       与渲染态文字 x 逐值一致）；列表/待办/代码保持\n       骨架可见（续项口径），内距/字体对齐渲染态。\n       编辑态分界保留极弱内嵌环（不入布局）。 */\n    .editor-body .md-src.md-edit-heading { background: transparent; border-radius: 0; box-shadow: inset 0 -1px 0 var(--border-color); font-weight: var(--font-weight-bold); letter-spacing: -0.02em; padding: 0 8px; margin: 0.65em 0 0.3em calc((100% - min(100%, var(--mn-measure, 72ch))) / 2 - 8px); }\n    .editor-body .md-src.md-edit-h1 { font-size: var(--md-heading-h1); line-height: 1.2; box-shadow: none; }\n    .editor-body .md-src.md-edit-h2 { font-size: var(--md-heading-h2); line-height: 1.28; }\n    .editor-body .md-src.md-edit-h3 { font-size: var(--md-heading-h3); line-height: 1.28; }\n    .editor-body .md-src.md-edit-h4 { font-size: var(--md-heading-h4); line-height: 1.28; }\n    .editor-body .md-src.md-edit-heading .md-skel,\n    .editor-body .md-src.md-edit-quote .md-skel { font-size: 0; letter-spacing: 0; }\n    /* 多行混合段标题行（解析树源区间涂装）：正文按\n       预览字号梯放大、骨架零宽隐藏，与单行标题整段\n       类同值；非标题行保持正文字号，编辑/预览零跳变。 */\n    .editor-body .md-src .md-heading-line { font-weight: var(--font-weight-bold); letter-spacing: -0.02em; line-height: 1.28; }\n    .editor-body .md-src .md-heading-h1 { font-size: var(--md-heading-h1); line-height: 1.2; }\n    .editor-body .md-src .md-heading-h2 { font-size: var(--md-heading-h2); }\n    .editor-body .md-src .md-heading-h3 { font-size: var(--md-heading-h3); }\n    .editor-body .md-src .md-heading-h4 { font-size: var(--md-heading-h4); }\n    .editor-body .md-src .md-heading-h5 { font-size: var(--font-13); }\n    .editor-body .md-src .md-heading-h6 { font-size: var(--font-11); }\n    .editor-body .md-src .md-heading-line .md-skel { font-size: 0; letter-spacing: 0; }\n    .editor-body .md-src.md-edit-quote { position: relative; margin: 4px 0 calc(4px + 0.65em) calc((100% - min(100%, var(--mn-measure, 72ch))) / 2); padding: 12px 14px 12px var(--md-face-quote-text-x); background: var(--md-face-bg); border-radius: var(--md-face-radius); border: 0.5px solid var(--md-face-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); box-shadow: none; color: var(--text-main); font-size: var(--font-15); line-height: 1.6; }\n    .editor-body .md-src.md-edit-quote::before { content: \"\\201C\"; position: absolute; left: var(--md-face-quote-mark-x); top: var(--md-face-quote-mark-y); color: var(--glass-label-accent); font-size: var(--font-20); font-weight: var(--font-weight-bold); line-height: 1; pointer-events: none; }\n    .editor-body .md-src.md-edit-list { margin: 4px 0 calc(4px + 0.3em) calc((100% - min(100%, var(--mn-measure, 72ch))) / 2); padding: 3px 8px 3px 1.2em; background: transparent; box-shadow: inset 0 0 0 1px var(--border-color); line-height: var(--md-line-height); }\n    .editor-body .md-src.md-edit-code { margin: 4px 0 calc(4px + 0.65em) calc((100% - min(100%, var(--mn-measure, 72ch))) / 2); padding: 12px 14px; background: var(--md-face-code-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-radius); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); box-shadow: none; font-family: var(--font-family-mono); font-size: var(--font-13); line-height: 1.6; white-space: pre-wrap; }\n    .editor-body .md-src.md-edit-callout { margin: 4px 0 calc(4px + 0.65em) calc((100% - min(100%, var(--mn-measure, 72ch))) / 2); padding: 12px 14px; background: var(--md-face-bg); border-radius: var(--md-face-radius); border: none; box-shadow: none; font-size: var(--font-14); line-height: 1.6; }\n    /* 块公式编辑面（裁定落地 2026-12-09）：与预览\n       .math-block 同令牌同几何——极淡面 .45+0.5 边+\n       圆角 18+内距 12/14、收宽居中，源码↔渲染面\n       语言零跳变（面宽随源码/公式内容各自收宽）。 */\n    .editor-body .md-src.md-edit-math { margin: 4px auto calc(4px + 0.65em); padding: var(--md-face-pad-v) var(--md-face-pad-h); background: var(--md-face-math-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-radius); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); box-shadow: none; text-align: center; white-space: pre-wrap; }\n    /* 待办例外（用户 2026-12-09）：编辑框保持整宽，\n       不随 fit-content 收缩（勾选行整行热区口径）。 */\n    .editor-body .md-src.md-edit-todo { width: min(100%, var(--mn-measure, 72ch)); max-width: min(100%, var(--mn-measure, 72ch)); margin-left: auto; margin-right: auto; }\n    .editor-body .md-hit .math-inline,\n    .editor-body .md-hit .math-block { cursor: pointer; }\n    .slash-panel { overscroll-behavior: contain; scrollbar-width: thin; }\n    .slash-row {\n      box-sizing: border-box;\n      width: 100%;\n      min-height: 48px;\n      display: flex;\n      align-items: center;\n      gap: 10px;\n      margin: 1px 0;\n      padding: 7px 9px;\n      border: 0;\n      border-radius: var(--radius-14);\n      background: transparent;\n      color: var(--text-main);\n      font: inherit;\n      text-align: left;\n      cursor: pointer;\n      touch-action: manipulation;\n      -webkit-tap-highlight-color: transparent;\n      transition: background-color 120ms ease, transform 100ms ease;\n    }\n    .slash-row:hover,\n    .slash-row[aria-selected=\"true\"] { background: var(--fill-hover); }\n    .slash-row:active { transform: scale(0.99); background: var(--fill-hover-strong); }\n    .slash-row:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 1px; }\n    .slash-row-icon {\n      box-sizing: border-box;\n      width: var(--editor-menu-icon-slot-size);\n      height: var(--editor-menu-icon-slot-size);\n      flex: 0 0 var(--editor-menu-icon-slot-size);\n      display: grid;\n      place-items: center;\n    }\n    .slash-row-icon svg { display: block; width: var(--editor-menu-icon-size); height: var(--editor-menu-icon-size); }\n    .slash-row-copy { min-width: 0; flex: 1 1 auto; display: flex; flex-direction: column; gap: 2px; }\n    .slash-row-title { min-width: 0; display: flex; align-items: center; gap: 6px; font-size: var(--font-14); line-height: 1.25; font-weight: var(--font-weight-bold); }\n    .slash-row-title-text { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }\n    .slash-row-subtitle { overflow: hidden; color: var(--text-secondary); font-size: var(--font-12); line-height: 1.35; text-overflow: ellipsis; white-space: nowrap; }\n    /* opacity 稀释退役（fix_web_secondary_text_aa）：0.8\n       稀释下实效对比度浅 3.76 / 深 4.41 皆跌 AA 线，理由\n       同 panels.css .settings-footer 注。锁 §49 + S4。 */\n    .slash-section-heading { padding: 6px 8px 4px; color: var(--text-secondary); font-size: var(--font-11); font-weight: var(--font-weight-bold); letter-spacing: 0.035em; text-transform: uppercase; border-top: 0.5px solid var(--border-color); }\n    .slash-section-heading:first-child { border-top: 0; }\n    .slash-shortcut { flex: 0 0 auto; max-width: 96px; overflow: hidden; padding: 3px 6px; border-radius: var(--radius-6); background: var(--fill-hover); color: var(--text-secondary); font: var(--font-11)/1.2 var(--font-family-mono); text-overflow: ellipsis; white-space: nowrap; }\n    .slash-recent-pill { flex: 0 0 auto; padding: 2px 6px; border: 0.5px solid var(--glass-control-border); border-radius: var(--radius-999); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); color: var(--glass-label-color); font-size: var(--font-10); line-height: 1.25; }\n    .slash-match { padding: 0 2px; border-radius: var(--radius-3); background: var(--fill-accent-18); color: var(--text-main); font-weight: var(--font-weight-bold); }\n    .slash-empty-state { padding: 24px 12px 20px; color: var(--text-secondary); font-size: var(--font-13); line-height: 1.5; text-align: center; }\n    .slash-empty-state > svg { display: block; margin: 0 auto 8px; color: var(--panel-glyph-muted); }\n    .slash-empty-hint { margin-top: 8px; font-size: var(--font-11); line-height: 1.7; opacity: 0.75; }\n    .slash-empty-hint kbd { margin: 0 4px; padding: 1px 5px; border-radius: var(--radius-4); background: var(--fill-hover); font: var(--font-10)/1.4 var(--font-family-mono); }\n    .slash-link-form { display: flex; flex-direction: column; gap: 10px; padding: 5px 4px 3px; }\n    .slash-link-title { color: var(--text-main); font-size: var(--font-14); font-weight: var(--font-weight-bold); }\n    .slash-link-input { box-sizing: border-box; width: 100%; min-height: 44px; padding: 9px 11px; border: 1px solid var(--border-color); border-radius: var(--radius-10); outline: none; background: var(--fill-subtle); color: var(--text-main); font: var(--font-14)/1.4 var(--font-family-base); }\n    .slash-link-input:focus-visible { border-color: var(--md-focus-ring); outline: 3px solid var(--md-focus-ring); outline-offset: 1px; }\n    .slash-link-error { color: var(--color-danger-fg); font-size: var(--font-12); line-height: 1.4; }\n    .slash-link-actions { display: flex; justify-content: flex-end; gap: 8px; padding-top: 2px; }\n    .slash-link-actions button { box-sizing: border-box; min-width: 76px; min-height: 44px; padding: 0 14px; border: 1px solid var(--border-color); border-radius: var(--radius-999); background: var(--fill-hover); color: var(--text-main); font: var(--font-weight-bold) var(--font-13)/1 var(--font-family-base); cursor: pointer; }\n    .slash-link-actions .slash-link-submit { border-color: transparent; background: var(--color-accent); color: var(--primary-bg); }\n    .slash-link-actions button:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n    @media (prefers-reduced-motion: reduce) {\n      .slash-panel, .slash-row { transition: none !important; }\n      .slash-row:active { transform: none; }\n    }\n\n    /* backdrop 定位基线（原版内联 fixedOverlay）：fixed\n       全屏透明层——此前只有 opacity/transition 两条、缺定\n       位，backdrop 退化为流内空 div、点不到也盖不住。 */\n    .image-text-sheet-backdrop { position: fixed; inset: 0; z-index: var(--z-sheet-scrim); background: transparent; }\n    .image-text-sheet-backdrop { opacity: 1; transition: opacity var(--motion-sheet-fade) ease; }\n    .image-text-sheet-backdrop.is-closing { opacity: 0; }\n    .image-text-sheet-wrap { position: fixed; z-index: var(--z-sheet); left: 0; right: 0; bottom: calc(var(--safe-bottom) + 14px); display: flex; justify-content: center; padding: 0 14px; pointer-events: none; transform: translateY(0); opacity: 1; transition: opacity var(--motion-sheet-fade) ease, transform var(--motion-sheet) var(--motion-spring); }\n    .image-text-sheet-wrap.is-closing { transform: translateY(20px); opacity: 0; }\n    .image-text-sheet { box-sizing: border-box; width: 100%; max-width: 600px; max-height: min(78dvh, 680px); display: flex; flex-direction: column; overflow: hidden; pointer-events: auto; padding: 20px 20px calc(20px + var(--safe-bottom)); background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-28); color: var(--text-main); }\n    .image-text-sheet-header { flex: 0 0 auto; display: flex; align-items: center; justify-content: center; position: relative; min-height: 40px; }\n    .image-text-sheet-header h2 { margin-top: 0; color: var(--text-main); }\n    .image-text-sheet-content { min-height: 44px; max-height: min(58dvh, 500px); overflow: auto; padding: 4px 2px 10px; color: var(--text-main); font-size: var(--font-16); line-height: var(--md-line-height); white-space: pre-wrap; overflow-wrap: anywhere; }\n    .image-text-sheet-editor { box-sizing: border-box; width: 100%; min-height: 160px; max-height: min(58dvh, 500px); resize: vertical; overflow: auto; padding: 12px; border: 1px solid var(--border-color); border-radius: var(--radius-12); outline: none; background: var(--fill-subtle); color: var(--text-main); font: var(--font-16)/var(--md-line-height) var(--font-family-base); white-space: pre-wrap; }\n    .image-text-sheet-editor:focus-visible { border-color: var(--md-focus-ring); outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n    .image-text-sheet-footer { flex: 0 0 auto; display: flex; justify-content: flex-end; padding-top: 10px; }\n    .image-text-sheet-action { min-width: 104px; min-height: 44px; padding: 0 18px; border: 0; border-radius: var(--radius-999); background: var(--fill-accent-10); color: var(--color-accent-fg); font: var(--font-weight-bold) var(--font-14)/1 var(--font-family-base); cursor: pointer; }\n    .image-text-sheet-action:active { background: var(--fill-hover-strong); }\n\n    @media (min-width: 900px) {\n      .editor-body > p,\n      .editor-body > h1,\n      .editor-body > h2,\n      .editor-body > h3,\n      .editor-body > h4,\n      .editor-body > blockquote,\n      .editor-body > ul:not(.task-list),\n      .editor-body > ol,\n      .editor-body > pre,\n      .editor-body > [data-type=\"todo\"],\n      .editor-body > .md-preview.block,\n      /* 本应用的块是 div.blk-* / .todo-row / .md-hit 包装，与上列\n         原版元素一一对应（段落/标题 1-4/引用/待办/md 预览）；\n         不补的话宽屏（导出文档常在桌面打开）正文整幅 1088px\n         铺满，而原版居中 72ch≈640px（混排夹具 1280 宽实测）。 */\n      .editor-body > .blk-p:not(.md-src),\n      .editor-body > .blk-h1,\n      .editor-body > .blk-h2,\n      .editor-body > .blk-h3,\n      .editor-body > .blk-h4,\n      .editor-body > .blk-quote,\n      .editor-body > .todo-row,\n      /* 游程宿主（S2）：段落不再是 body 直子，宿主本体纳\n         入同一 72ch 居中（段落填满宿主、盒宽与旧制逐块\n         居中一致） */\n      .editor-body > .run-host {\n        box-sizing: border-box;\n        width: min(100%, var(--mn-measure, 72ch));\n        max-width: var(--mn-measure, 72ch);\n        margin-left: auto;\n        margin-right: auto;\n      }\n    }\n\n    .editor-export-choice {\n      box-sizing: border-box;\n      touch-action: manipulation;\n      -webkit-tap-highlight-color: transparent;\n      transition: transform 150ms ease, background-color 150ms ease, opacity 150ms ease;\n    }\n    .editor-export-choice:hover { background: var(--fill-hover); }\n    .editor-export-choice:active {\n      transform: scale(0.975);\n      background: var(--fill-hover-strong) !important;\n    }\n    .editor-export-choice:focus-visible {\n      outline: 3px solid var(--md-focus-ring);\n      outline-offset: 2px;\n    }\n    @media (prefers-reduced-motion: reduce) {\n      .editor-export-panel,\n      .editor-export-choice { transition: none !important; }\n      .editor-export-choice:active { transform: none; }\n    }\n\n\n/* 大屏采用翻开书页的双栏阅读/编辑节奏；低高度窄屏保持单栏。 */\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px) {\n  .editor-spread {\n    box-sizing: border-box;\n    width: 100%;\n    max-width: 1440px;\n    margin-left: auto;\n    margin-right: auto;\n  }\n  .editor-spread > .editor-body > .atomic,\n  .editor-spread > .editor-body > .img-text-card,\n  .editor-spread > .editor-body > .img-text-row,\n  .editor-spread > .editor-body > .link-card-block,\n  .editor-spread > .editor-body > .link-card-err,\n  .editor-spread > .editor-body > .attachment-file,\n  .editor-spread > .editor-body > .link-card-skeleton {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n  .editor-spread > .editor-body :is(p, h1, h2, h3, h4, h5, h6, blockquote, ul, ol, pre, table, .md-table-wrap, .md-preview.block, .atomic, .img-text-card, .img-text-row, .link-card-block, .link-card-err, .link-card-skeleton, .attachment-file) {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n  /* 本应用原子块的外层是 .blk-wrap（编辑区直子，原版对应\n     元素本身即直子）：防断裂须挂 wrap。原跨栏规则\n     （column-span）瞄 .editor-body 直子，在现行两物理\n     栏 DOM 下永不命中、且宽屏不跨栏已裁定（2026-11-\n     24），声明已整删。 */\n  .editor-spread > .editor-body > .blk-wrap {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n}\n\n/* 双栏正文细节：栏内块按可用宽度收缩，媒体跨页卡保留完整节奏。 */\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px) {\n  .editor-spread > .editor-body {\n    line-height: 1.72;\n  }\n\n  .editor-spread > .editor-body > *:not(.md-src) {\n    box-sizing: border-box;\n    min-width: 0;\n    max-width: 100%;\n  }\n\n  .editor-spread > .editor-body > .md-preview.block {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n\n  /* 附件图片在栏内防断裂（跨栏展示已随宽屏不跨栏裁定取消）。 */\n  .editor-spread > .editor-body > .atomic.attachment:has(> img) {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n\n  .editor-spread > .editor-body [data-type=\"todo\"] .todo-text {\n    flex: 1 1 auto;\n    min-width: 0;\n    overflow-wrap: anywhere;\n    word-break: break-word;\n  }\n\n  .editor-spread > .editor-body [data-type=\"todo\"].is-checked .todo-text {\n    color: var(--md-text-muted);\n    text-decoration: line-through;\n  }\n\n  .editor-spread > .editor-body [data-type=\"todo\"] .todo-checkbox::before {\n    width: 22px;\n    height: 22px;\n  }\n\n  .editor-spread > .editor-body .attachment-file {\n    box-sizing: border-box;\n    width: 100%;\n    max-width: 100%;\n    min-width: 0;\n    gap: 8px;\n    padding: 12px 14px;\n    border-radius: var(--radius-22);\n  }\n\n  .editor-spread > .editor-body .attachment-file .att-name {\n    min-width: 0;\n    overflow-wrap: anywhere;\n  }\n\n  .editor-spread > .editor-body .attachment-file .att-hint {\n    flex: 0 0 auto;\n    white-space: nowrap;\n    padding-inline: 8px;\n  }\n\n  .editor-spread > .editor-body .link-card-block,\n  .editor-spread > .editor-body .link-card-err,\n  .editor-spread > .editor-body .link-card-skeleton {\n    box-sizing: border-box;\n    width: 100%;\n    max-width: 100%;\n    min-width: 0;\n  }\n\n  .editor-spread > .editor-body .lkc-title,\n  .editor-spread > .editor-body .lkc-subtitle {\n    overflow-wrap: anywhere;\n    word-break: break-word;\n  }\n\n  .editor-spread > .editor-body .lkc-source {\n    min-width: 0;\n    line-height: 1.35;\n  }\n\n  .editor-spread > .editor-body .lkc-source-text {\n    flex: 1 1 auto;\n    min-width: 0;\n  }\n\n  .editor-spread > .editor-body > [data-type=\"musicCard\"] {\n    box-sizing: border-box;\n    width: 100%;\n    max-width: 100%;\n    min-width: 0;\n    overflow-wrap: anywhere;\n    white-space: normal;\n  }\n\n  .editor-spread > .editor-body > [data-type=\"musicCard\"] > span:not(:first-child) {\n    min-width: 0;\n    overflow-wrap: anywhere;\n  }\n\n  .editor-spread > .editor-body > [data-type=\"musicCard\"] > span:first-child {\n    flex: 0 0 auto;\n  }\n\n  .editor-spread > .editor-body .link-card-skeleton-cover,\n  .editor-spread > .editor-body .link-card-skeleton-body,\n  .editor-spread > .editor-body .link-card-skeleton-line {\n    box-sizing: border-box;\n    max-width: 100%;\n  }\n\n  .editor-spread > .editor-body .link-card-skeleton-body {\n    min-width: 0;\n  }\n\n  .editor-spread > .editor-body .md-preview.block > pre,\n  .editor-spread > .editor-body > pre {\n    box-sizing: border-box;\n    min-width: 0;\n    padding: 10px 12px;\n  }\n\n  /* spread 内距覆写不得吃掉语言 chip 尾距预留\n     （云端实测 chip 压代码末字 2026-12-10）。 */\n  .editor-spread > .editor-body .md-preview.block > pre[data-lang],\n  .editor-spread > .editor-body > pre[data-lang] {\n    padding-right: 76px;\n  }\n\n  .editor-spread > .editor-body .md-preview.block > pre code,\n  .editor-spread > .editor-body > pre code {\n    padding: 0;\n  }\n\n  .editor-spread > .editor-body .md-preview.block > .md-table-wrap > table,\n  .editor-spread > .editor-body > .md-table-wrap > table {\n    box-sizing: border-box;\n    min-width: 0;\n  }\n\n  /* 宽屏 cell 收紧只命中顶层表（与 pre/引用宽屏\n     段同口径、iOS wideTop=topLevel 同判据）：\n     旧后代选择器误伤引用/callout 内嵌表\n     （Web 7×9/min80 vs iOS 9×12 无 min 分叉），\n     现收至顶层 table 直属 cell。 */\n  .editor-spread > .editor-body > .md-table-wrap > table th,\n  .editor-spread > .editor-body > .md-table-wrap > table td,\n  .editor-spread > .editor-body .md-preview.block > .md-table-wrap > table th,\n  .editor-spread > .editor-body .md-preview.block > .md-table-wrap > table td {\n    min-width: var(--md-table-cell-min-w-wide);\n    padding: var(--md-table-cell-pad-v-wide) var(--md-table-cell-pad-h-wide);\n  }\n\n  /* 宽屏引用紧凑只收纵/右（9/12）：左内距是\n     引号标预留带（--md-face-quote-text-x-wide\n     32），旧 padding:9px 12px 吃掉预留带、\n     标 left:13 压首字（fix/quote-mark-\n     overlap，与 pre[data-lang] chip 尾距\n     预留同机制）。 */\n  .editor-spread > .editor-body blockquote,\n  .editor-spread > .editor-body .md-preview.block > blockquote {\n    box-sizing: border-box;\n    min-width: 0;\n    padding: 9px 12px 9px var(--md-face-quote-text-x-wide);\n  }\n}\n\n/* 顶栏、菜单和斜杠面板在宽屏保持固定于视口，不进入正文分栏流。 */\n.editor-fab:focus-visible,\n.editor-menu-panel button:focus-visible,\n.editor-title-dock button:focus-visible,\n.slash-panel :focus-visible {\n  outline: 3px solid var(--md-focus-ring);\n  outline-offset: 2px;\n}\n\n.editor-menu-panel,\n.editor-export-panel,\n.slash-panel {\n  box-sizing: border-box;\n  max-width: calc(100vw - 24px);\n}\n\n.editor-menu-panel button,\n.editor-export-panel button {\n  -webkit-tap-highlight-color: transparent;\n}\n\n.editor-menu-panel button:not(:disabled):hover {\n  background-color: var(--fill-hover);\n}\n\n.editor-menu-panel button:not(:disabled):active {\n  background-color: var(--fill-hover-strong);\n}\n\n.slash-panel .slash-row {\n  min-width: 0;\n}\n\n.slash-panel .slash-recent-pill {\n  flex: 0 0 auto;\n  white-space: nowrap;\n  font-size: var(--font-11) !important;\n}\n\n.slash-panel .slash-shortcut {\n  flex: 0 0 auto;\n  white-space: nowrap;\n  font-size: var(--font-11) !important;\n  opacity: 0.78 !important;\n}\n\n@media (max-width: 430px) {\n  .editor-menu-panel,\n  .editor-export-panel,\n  .slash-panel {\n    max-width: calc(100vw - 24px);\n  }\n}\n\n/* 独立滚动双栏是可选模式；窄屏竖屏包装层退化为透明流。\n   双栏形态（2026-12-27）：手机横屏开关在更多菜单默认关\n   手动开、窄屏竖屏隐藏、Duo/iPad 默认可开，谓词与\n   columns.rs pane_form 同源（F12：宽 ≥600 且高\n   >560 入双栏不认方向，手机横屏形认 844 式）。 */\n.editor-body.is-independent-scroll > .editor-column {\n  display: contents;\n}\n/* 双栏↔单列切换过渡（2026-12-28 与 iOS 0.3s 同\n   口径）：三态各挂异名淡入动画，类翻转即重触发，\n   关闭双栏不再硬切；坞形态由自身 transition 插值。 */\n@keyframes mnBodyInSingle { from { opacity: 0; } to { opacity: 1; } }\n@keyframes mnBodyInFlow { from { opacity: 0; } to { opacity: 1; } }\n@keyframes mnBodyInDual { from { opacity: 0; } to { opacity: 1; } }\n.editor-body { animation: mnBodyInSingle 0.3s ease; }\n.editor-body.is-flow-columns { animation-name: mnBodyInFlow; }\n.editor-body.is-independent-scroll { animation-name: mnBodyInDual; }\n\n.editor-column-mode-toggle {\n  box-sizing: border-box;\n  width: 100%;\n  min-height: 56px;\n  border: 0;\n  border-radius: var(--radius-17);\n  background: transparent;\n  align-items: center;\n  gap: 11px;\n  padding: 8px 10px;\n  color: var(--text-main);\n  font: inherit;\n  text-align: left;\n  cursor: pointer;\n  touch-action: manipulation;\n  -webkit-tap-highlight-color: transparent;\n  display: none !important;\n}\n.editor-column-mode-toggle:hover { background: var(--fill-hover); }\n.editor-column-mode-toggle:active { background: var(--fill-hover-strong); }\n.editor-column-mode-toggle:focus-visible {\n  outline: 3px solid var(--md-focus-ring);\n  outline-offset: 2px;\n}\n.editor-column-mode-icon {\n  box-sizing: border-box;\n  width: var(--editor-menu-icon-slot-size);\n  height: var(--editor-menu-icon-slot-size);\n  flex: 0 0 var(--editor-menu-icon-slot-size);\n  display: grid;\n  place-items: center;\n  color: var(--editor-menu-icon-color);\n}\n.editor-column-mode-icon svg {\n  display: block;\n  width: var(--editor-menu-icon-size);\n  height: var(--editor-menu-icon-size);\n}\n.editor-column-mode-copy { min-width: 0; flex: 1 1 auto; }\n.editor-column-mode-title {\n  display: block;\n  font-size: var(--font-14);\n  font-weight: var(--font-weight-bold);\n  letter-spacing: -0.1px;\n}\n.editor-column-mode-subtitle {\n  display: block;\n  margin-top: 2px;\n  color: var(--text-secondary);\n  font-size: var(--font-11);\n}\n\n/* 独立滚动开关只属 Large（2026-12-30 用户裁定）：\n   手机横屏隐藏开关、恒流式预览（点按进编辑切单\n   列，判定认 pane_presentation）；开关媒体不含横\n   屏谓词，flow/independent 网格媒体横屏谓词保留。 */\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px) {\n  .editor-column-mode-toggle { display: flex !important; }\n}\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px), (orientation: landscape) and (min-width: 844px) and (max-height: 560px) {\n  /* 双栏滚动条隐藏（2026-12-28 与 iOS 覆盖型指示\n     条同构）：外层第 3 条与两栏指示条均不呈现，\n     不设 gutter 占宽——经典滚动条占宽回收进\n     栏宽，栏几何与 flow 同账（旧占位令独立\n     正文窄一条滚动条宽）。 */\n  html:has(.editor-body.is-independent-scroll) {\n    scrollbar-width: none;\n  }\n  html:has(.editor-body.is-independent-scroll)::-webkit-scrollbar {\n    display: none;\n  }\n  /* 独立双栏满高（2026-12-28 Safari 真机页眉/\n     底部实心栏根治，与 iOS 同构）：顶/底距移入\n     栏内滚动内容，栏视口满幅、内容滚到玻璃页\n     眉下透出不截断；旧形容器只占中间带（顶距\n     在视口外），带外整幅实心、内容在带边硬裁。\n     pad 纵向内距归零只留横向缘距，单列/flow\n     pad 账不变。 */\n  .editor-pad:has(> .editor-body.is-independent-scroll) {\n    height: 100dvh;\n    padding-top: 0;\n    padding-bottom: 0;\n  }\n  /* 高度单账（2026-12-30 真机底部实心栏复发定因）：\n     pad 认 100dvh 而祖先 body/.detail 认 100vh+\n     safe-bottom，Safari 工具栏在位时 vh>dvh，差集\n     +双份安全区在栏下成整幅实心栏、栏底硬裁。\n     独立双栏整链统一 dvh 且祖先底距归零，底距只\n     归栏内一账；文档高=可见高，无栏下带。 */\n  body:has(.editor-body.is-independent-scroll) {\n    min-height: 100dvh;\n    padding-bottom: 0;\n  }\n  .detail:has(> .editor-pad > .editor-body.is-independent-scroll) {\n    min-height: 100dvh;\n    padding-bottom: 0;\n  }\n  .editor-spread > .editor-body.is-independent-scroll {\n    box-sizing: border-box;\n    display: grid;\n    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);\n    gap: clamp(28px, 3.2vw, 52px);\n    height: 100%;\n    min-height: 0;\n    max-height: 100%;\n    overflow: hidden;\n    /* 漏色收敛：正文/栏底恒认根色单源，scrollbar-\n       gutter 预留带与栏底 padding 区不露透明底。 */\n    background-color: var(--mn-root-bg, var(--primary-bg));\n    /* 分隔线锁内容中线（与 flow 同式、iOS 同口径）：\n       旧左栏 border-right 落栏右缘、偏中线 gap/2。 */\n    background-image: linear-gradient(to right, transparent calc(50% - 0.5px), var(--border-color) calc(50% - 0.5px), var(--border-color) calc(50% + 0.5px), transparent calc(50% + 0.5px));\n    background-repeat: no-repeat;\n    /* 非横屏分隔线全高（iOS 内收恒 0 同账）；\n       横屏段改只铺正文区。 */\n    background-size: 100% 100%;\n    padding: 0;\n  }\n  .editor-spread > .editor-body.is-independent-scroll > .editor-column {\n    box-sizing: border-box;\n    display: block;\n    width: auto;\n    height: 100%;\n    min-width: 0;\n    min-height: 0;\n    overflow-x: hidden;\n    overflow-y: auto;\n    overscroll-behavior-y: contain;\n    background-color: var(--mn-root-bg, var(--primary-bg));\n    scrollbar-width: none;\n    /* 揭示顶界认内容顶+8（与 iOS followCaret\n       同账），否则光标滚入页眉玻璃下被盖。 */\n    scroll-padding-block: calc(env(safe-area-inset-top) + 155px * var(--chrome-scale) + 8px) calc(24px + var(--mn-kb-h, 0px));\n    padding-top: calc(env(safe-area-inset-top) + 155px * var(--chrome-scale));\n    padding-bottom: calc(env(safe-area-inset-bottom) + 24px + var(--mn-kb-h, 0px));\n  }\n  /* 横幅在场底距追加同 pad 账（双栏底距 24\n     档，横屏段另认 32）。 */\n  body.mn-banner-present .editor-spread > .editor-body.is-independent-scroll > .editor-column {\n    padding-bottom: calc(env(safe-area-inset-bottom) + 24px + var(--mn-kb-h, 0px) + var(--mn-banner-h, 0px) + var(--mn-bottom-slot-lift, 0px) + 16px);\n  }\n  .editor-spread > .editor-body.is-independent-scroll > .editor-column::-webkit-scrollbar {\n    display: none;\n  }\n  /* 引用/提示双栏填栏、代码左锚（2026-12-28 与\n     iOS 同构）：面宽认栏宽不收宽居中，单列维持\n     fit-content 收宽（负对照）；代码 fit-content\n     左缘贴栏左不居中。 */\n  .editor-spread > .editor-body.is-independent-scroll .editor-column blockquote,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column .callout,\n  .editor-spread > .editor-body.is-flow-columns .editor-column blockquote,\n  .editor-spread > .editor-body.is-flow-columns .editor-column .callout {\n    box-sizing: border-box;\n    width: 100%;\n    max-width: 100%;\n    margin-left: 0;\n    margin-right: 0;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .md-preview.block:has(> blockquote, > .callout, > pre),\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .md-preview.block:has(> blockquote, > .callout, > pre) {\n    width: 100%;\n    max-width: 100%;\n    margin-left: 0;\n    margin-right: 0;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column pre,\n  .editor-spread > .editor-body.is-flow-columns .editor-column pre {\n    margin-left: 0;\n    margin-right: auto;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > *:not(.md-src) {\n    box-sizing: border-box;\n    min-width: 0;\n    max-width: 100%;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .atomic,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .img-text-card,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .img-text-row,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .link-card-block,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .link-card-err,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .attachment-file,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .link-card-skeleton,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .md-preview.block,\n  /* 本应用原子块外层 .blk-wrap 才是栏直子，防断裂须挂它 */\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-wrap {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .atomic.attachment:has(> img) {\n    margin: 8px 0;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > [data-type=\"musicCard\"] {\n    width: 100%;\n    max-width: 100%;\n    min-width: 0;\n    overflow-wrap: anywhere;\n    white-space: normal;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > [data-type=\"musicCard\"] > span:not(:first-child) {\n    min-width: 0;\n    overflow-wrap: anywhere;\n  }\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > [data-type=\"musicCard\"] > span:first-child {\n    flex: 0 0 auto;\n  }\n}\n\n/* flow 双栏（默认双栏，非独立滚动）：与独立滚动同为两个\n   物理栏容器，区别在分栏来源与滚动形态——流式分界由规\n   范估高切分（不读 layout 锚）、整页滚动、栏自然高；独\n   立分界由锚决定、栏内滚动。宽屏流式不跨栏（用户\n   2026-11-24 裁定，覆盖 A-2 跨栏设计）：任何块都留在栏\n   内，视觉与双栏一致。此前 flow 走 CSS 多列，成员由浏\n   览器按实测高平衡：卡片骨架→成卡、图片加载都会推动分\n   界，回来再进来块跨栏迁移；column-span 还让媒体卡横跨\n   两栏，与「左右各自独立容器」的口径不符。 */\n@media (min-width: 768px) and (min-height: 600px), (min-width: 1100px), (min-width: 600px) and (min-height: 561px), (orientation: landscape) and (min-width: 844px) and (max-height: 560px) {\n  .editor-spread > .editor-body.is-flow-columns {\n    box-sizing: border-box;\n    display: grid;\n    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);\n    gap: clamp(28px, 3.2vw, 52px);\n    /* 分隔线居中于列距单线；栏内不设内边距，文本宽\n       = (体宽-列距)/2，independent 同此几何整替。 */\n    background-image: linear-gradient(to right, transparent calc(50% - 0.5px), var(--border-color) calc(50% - 0.5px), var(--border-color) calc(50% + 0.5px), transparent calc(50% + 0.5px));\n    background-repeat: no-repeat;\n  }\n  .editor-spread > .editor-body.is-flow-columns > .editor-column {\n    box-sizing: border-box;\n    display: block;\n    width: auto;\n    min-width: 0;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > *:not(.md-src) {\n    box-sizing: border-box;\n    min-width: 0;\n    max-width: 100%;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .atomic,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .img-text-card,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .img-text-row,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .link-card-block,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .link-card-err,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .attachment-file,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .link-card-skeleton,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .md-preview.block,\n  /* 本应用原子块外层 .blk-wrap 才是栏直子，防断裂须挂它 */\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-wrap {\n    break-inside: avoid;\n    page-break-inside: avoid;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .atomic.attachment:has(> img) {\n    margin: 8px 0;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > [data-type=\"musicCard\"] {\n    width: 100%;\n    max-width: 100%;\n    min-width: 0;\n    overflow-wrap: anywhere;\n    white-space: normal;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > [data-type=\"musicCard\"] > span:not(:first-child) {\n    min-width: 0;\n    overflow-wrap: anywhere;\n  }\n  .editor-spread > .editor-body.is-flow-columns .editor-column > [data-type=\"musicCard\"] > span:first-child {\n    flex: 0 0 auto;\n  }\n}\n\n@media (min-width: 900px) {\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > p,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > h1,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > h2,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > h3,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > h4,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > blockquote,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > ul:not(.task-list),\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > ol,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > pre,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > [data-type=\"todo\"],\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .md-preview.block,\n  /* 同上：本应用 div 块类与原版元素对应补齐 */\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-p:not(.md-src),\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-h1,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-h2,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-h3,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-h4,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .blk-quote,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .todo-row,\n  .editor-spread > .editor-body.is-independent-scroll .editor-column > .run-host {\n    box-sizing: border-box;\n    width: min(100%, var(--mn-measure, 72ch));\n    max-width: var(--mn-measure, 72ch);\n    margin-left: auto;\n    margin-right: auto;\n  }\n}\n\n/* flow 双栏同口径：栏内文本块 72ch 居中（与独立滚动一致） */\n@media (min-width: 900px) {\n  .editor-spread > .editor-body.is-flow-columns .editor-column > p,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > h1,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > h2,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > h3,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > h4,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > blockquote,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > ul:not(.task-list),\n  .editor-spread > .editor-body.is-flow-columns .editor-column > ol,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > pre,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > [data-type=\"todo\"],\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .md-preview.block,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-p:not(.md-src),\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-h1,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-h2,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-h3,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-h4,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .blk-quote,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .todo-row,\n  .editor-spread > .editor-body.is-flow-columns .editor-column > .run-host {\n    box-sizing: border-box;\n    width: min(100%, var(--mn-measure, 72ch));\n    max-width: var(--mn-measure, 72ch);\n    margin-left: auto;\n    margin-right: auto;\n  }\n}\n\n@media (prefers-reduced-motion: reduce) {\n  .editor-column-mode-toggle,\n  .editor-column-toggle-track,\n  .editor-column-toggle-knob { transition: none !important; }\n}\n\n/* ===== 本应用适配层：把逐块 contenteditable 的 DOM 接到原版度量上 ===== */\n/* 编辑器根与正文容器 */\n/* 整页高口径收敛（fix_web_editor_scroll_bg_seam，2026-12-04）：\n   此前 min-height:100dvh 系原版两层同值的沿袭——dvh 在 iOS\n   Safari 随动态工具栏伸缩于滚动手势中途变化，本层高度、\n   #editor-root（背景层）高度与文档高度随之同拍变化，合成器\n   须在手势中重绘整页背景层，重绘边界呈横向接缝（用户真机\n   实报：编辑页上滚时背景像被分割开、接缝见于页面下部横幅\n   附近；同一存储横幅在首页/设置页等诸页同式悬浮皆无恙、\n   唯编辑页——全站窗口滚动页中唯本层以动态视口单位定整页\n   高，即差集本体）。改判 100vh 与全站同构：body 与各页包\n   裹（.recycle-page/.diag-page/子页根 div）\n   恒以 100vh（大视口高、滚动中不变）定尺，文档高度在滚动\n   中恒定、无手势中重绘。100dvh 路线已于 2026-11-20 安全\n   区定案否决，本层为其残存实例、就此清零（浮层 caps 的\n   dvh 用法——菜单面板/底表 max-height——不入文档高度链、\n   不在本病面，维持原值）。落焦背景区口径不变义：.detail\n   本体受理头部以下点按落焦的几何判定只读其盒，静止态本\n   层高度与诸页同式（视口高下限），受理面不缩。§74 静态\n   锁 + probe_editor_bg_seam 守。续（2026-12-05，\n   fix_web_bg_root_single）：#editor-root 自有整屏背景\n   已退役、整屏背景收敛根单源（过滚同值界面线 H-A2 根\n   治，见 editor.rs 根节点注）；本层现仅为内容盒，高度\n   口径不变。 */\n/* 底距单账：safe-bottom 只归 .editor-pad/栏内，\n   .detail 不再叠一份（2026-12-30 双栏实心栏同族）。 */\n.detail { min-height: 100vh; position: relative; }\nbody:has(#editor-root) { padding-bottom: 0; }\n/* 键盘避让底距（fix_web_keyboard_caret_visibility）：--mn-kb-h\n   由桥按 visualViewport 带同步（覆盖式键盘高，键盘收起\n   撤变量回落 0）——文末行被键盘盖住时也有上推滚动余\n   量，光标可见性单源 ensureCaretVisible 按差值滚动。 */\nhtml { scroll-padding-block: calc(env(safe-area-inset-top) + 120px) calc(12px + var(--mn-kb-h, 0px)); }\n.editor-pad { padding: calc(env(safe-area-inset-top) + 155px * var(--chrome-scale)) 16px calc(env(safe-area-inset-bottom) + 32px + var(--mn-kb-h, 0px)); }\n@media (max-width: 430px) { .editor-pad { padding-left: 16px; padding-right: 16px; } }\n/* 常驻横幅底部避让（2026-12-07 fix_ephemeral_banner）：\n   只读/会话横幅（.storage-readonly-banner，z 3900）常驻\n   底部时，编辑页原底部内距仅 safe+32，末段滚到底仍被\n   横幅（两行 ≈65px）压住；更新条同场时横幅被槽位协调\n   器抬升（lift ≈58px），压住面更高（用户真机实报）。\n   横幅在场标记由 main.rs 量测维护：body.mn-banner-\n   present + :root --mn-banner-h（横幅实测高，与协调器\n   同口径 offsetHeight）。在场时底部内距追加 横幅高 +\n   lift + 16——lift 直接消费协调器写入的\n   --mn-bottom-slot-lift（同源、更新条出现/消失即时跟\n   随，协调器逻辑不动），16 为横幅底距（env+16+lift\n   中的 16）；追加后末块滚到底时其底边距视口底\n   safe+32+横幅高+lift+16，恰在横幅顶（距视口底\n   safe+16+lift+横幅高）之上 32px，完整滚出横幅区。\n   横幅不在场时类与变量同撤、内距回落原值逐值不变。\n   层级关系不动（横幅 3900 < toast 5000 < 更新条 6000\n   < 斜杠 9999）。 */\nbody.mn-banner-present .editor-pad { padding-bottom: calc(env(safe-area-inset-bottom) + 32px + var(--mn-kb-h, 0px) + var(--mn-banner-h, 0px) + var(--mn-bottom-slot-lift, 0px) + 16px); }\n/* 标题坞（原版 .editor-title-dock 的行/列两态由 .scrolled 切换）。\n   两侧预留 = 顶行 inset 变量 + fab 宽 46（原写死 62 = 16 + 46 的\n   派生化，fix_web_editor_toprow_safearea）：横屏 inset 增大时预留\n   同步增、坞心恒居两 fab 之间。 */\n.editor-title-dock { position: fixed; z-index: var(--z-dock); top: calc(env(safe-area-inset-top) + 7px); left: calc(var(--editor-top-inset-left) + var(--chrome-fab)); right: calc(var(--editor-top-inset-right) + var(--chrome-fab)); display: flex; flex-direction: column; align-items: center; justify-content: center; flex-wrap: wrap; gap: 6px; transition: all 0.25s ease; pointer-events: none; }\n.editor-title-dock.scrolled { flex-direction: row; gap: 8px; }\n.editor-avatar-button { flex-shrink: 0; pointer-events: auto; width: var(--chrome-avatar); height: var(--chrome-avatar); border-radius: var(--radius-circle); border: 0.5px solid var(--glass-control-border); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); cursor: pointer; padding: 0; overflow: hidden; }\n.editor-avatar-button img { width: 100%; height: 100%; object-fit: cover; display: block; }\n.editor-title-capsule { flex-shrink: 1; pointer-events: auto; height: var(--chrome-capsule-h); min-width: var(--chrome-capsule-h); max-width: 100%; align-self: center; border-radius: calc(var(--radius-33) * var(--chrome-scale)); background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); border: 0.5px solid var(--glass-control-border); display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 0 calc(20px * var(--chrome-scale)); gap: 3px; box-sizing: border-box; overflow: hidden; transition: width 0.2s ease; }\n/* 标题输入（原生 <input type=\"text\">，用户口径重构）：\n   宽 = 胶囊内容盒、文本居中；UA 的边框/背景/内距全清\n   零——标题面内距只有一个来源：胶囊 padding 单值。字\n   号两态恒 14px。内部溢出滚动与光标可见性归平台。 */\n.editor-title-input { display: block; width: 100%; min-width: 0; box-sizing: border-box; font-size: calc(14px * var(--chrome-scale)); font-weight: var(--font-weight-bold); font-family: inherit; color: var(--text-main); text-align: center; letter-spacing: -0.2px; line-height: 1.3; outline: none; cursor: text; background: transparent; border: none; padding: 0; margin: 0; appearance: none; -webkit-appearance: none; border-radius: 0; }\n/* 焦点指示接管：标题 input 在 :focus / :focus-visible 下同样无\n   outline、无 box-shadow 框——胶囊编辑态本身即焦点提示，不另\n   造视觉。共享 :focus-visible 蓝环（--md-focus-ring）只适用\n   于按钮类控件：文本 input 聚焦必命中 :focus-visible，其\n   outline 按 input 自身矩形盒（border-radius 0）绘制、不跟\n   胶囊圆角，真机呈蓝色方形框，故标题 input 不入该共享组，\n   并在此显式接管两态防回归。 */\n.editor-title-input:focus,\n.editor-title-input:focus-visible { outline: none; box-shadow: none; }\n/* meta 截断守卫（fix_web_title_capsule_meta_overflow）：\n   胶囊宽按 max(标题, meta)+内距定宽、meta 变更即重定\n   宽（控制器 observer 单点）；可用宽钳制下 meta 仍超\n   内容盒时以省略号收尾，不再硬裁右缘。 */\n.editor-title-meta { font-size: calc(var(--font-10) * var(--chrome-scale)); color: var(--text-secondary); pointer-events: none; display: block; width: 100%; text-align: center; line-height: 1.2; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }\n/* 标题胶囊几何口径（用户口径重构）：内距只由\n   .editor-title-capsule 的 padding 单值给出（两态同\n   值，控制器永不写内距）；控制器只写胶囊 width 一项\n   （镜像实测实时全文宽 + 内距/边框，钳于坞内可用\n   宽），变宽走本类的 width transition 以中心为锚弹性\n   展开；我方代码对标题元素 scrollLeft 的写入为零。 */\n.editor-title-dock.scrolled .editor-title-meta { display: none; }\n/* ••• 菜单与导出面板（原版 .editor-menu-panel 度量） */\n.menu-scrim { position: fixed; inset: 0; z-index: var(--z-scrim); background: transparent; transition: background var(--motion-pop) ease; }\n/* 菜单/导出面板外壳（原版由 editor.js 内联样式给出：fixed 右 16、\n   top = safe+7+46+6、宽 246、玻璃 overlay、radius 22、内距 7、\n   原点 85% -18px）。进场按原版 transition 的分属性口径拆两条\n   关键帧：opacity 走 --motion-fade ease、transform 走\n   --motion-pop 弹簧，起点 (0, -10px, 0.92) 与原版 closing 态\n   一致；导出面板在 panels.css 关掉 animation、由 editor.rs 的\n   closing 态 + 内联 transition 承担（数值同令牌）。右距已\n   派生化（fix_web_editor_toprow_safearea）：right 引顶行\n   inset 变量 --editor-top-inset-right、与右 fab 同源同移，\n   竖屏恒 16 与原值逐值相同，上文「右 16」为原版出处沿革。 */\n.editor-menu-panel, .editor-export-panel { position: fixed; z-index: var(--z-panel); right: var(--editor-top-inset-right); top: calc(env(safe-area-inset-top) + 7px + var(--chrome-fab) + 6px); width: calc(246px * var(--chrome-scale)); max-width: calc(100vw - 24px); background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-22); overflow: hidden; overflow-y: auto; max-height: calc(100dvh - env(safe-area-inset-top) - 64px); transform-origin: 85% -18px; box-sizing: border-box; }\n/* 菜单进出场（原版 openEditorMenu/closeEditorMenu 的\n   closing 态 + transition 口径，与导出面板同机制）：挂载\n   即 closing 态、双 rAF 撤下入场；关闭置 closing 态播到\n   终态 (0, -10px, 0.92)、220ms 后由 editor.rs 代际计时\n   卸载。旧关键帧入场（overlayFadeIn/overlayPopIn）的\n   fill 会压住出场终态值、令出场跳变无过渡，故废弃。 */\n.editor-menu-panel { transition: opacity var(--motion-fade) ease, transform var(--motion-pop) var(--motion-spring); }\n.editor-menu-panel.is-closing { opacity: 0; transform: translateY(-10px) scale(0.92); pointer-events: none; }\n.editor-export-panel { max-height: calc(100dvh - env(safe-area-inset-top) - 7px - var(--chrome-fab) - 6px - 8px); }\n/* 横屏竖栏编辑页头入栏（线 AD）：返回/更多 fab 入右\n   栏列（panels.css 同媒体段承接钮位）；标题坞居中于\n   内容区（左安全区缘至缘距预留 --rail-reserve-editor\n   间，与 iOS 竖栏标题坞居中同口径）；菜单/导出面板\n   锚钮心列 --rail-btn-right、顶在更多钮下。 */\n@media (orientation: landscape) and (max-height: 560px) and (pointer: coarse) {\n    /* 呼吸档（2026-12-28 定版）：坞顶距 14、\n       坞高 64（头像/胶囊同高）、内容顶 90、\n       底距 32，令牌单源 tokens --landscape-*；\n       分隔线背景只铺正文区（independent 满\n       高容器内 background-size/position 定\n       线 90–361 与首行持平），flow 线在正\n       文盒内同账。 */\n    .editor-title-dock { top: calc(env(safe-area-inset-top) + var(--landscape-chrome-top)); left: var(--rail-safe-left); right: var(--rail-reserve-editor); flex-direction: row; gap: 8px; }\n    .editor-title-dock .editor-title-meta { display: none; }\n    .editor-avatar-button { width: var(--landscape-dock-h); height: var(--landscape-dock-h); }\n    .editor-title-capsule { height: var(--landscape-dock-h); min-width: var(--landscape-dock-h); }\n    .editor-menu-panel, .editor-export-panel { right: var(--rail-btn-right); top: calc(20px + var(--chrome-fab) * 2 + 20px); }\n    /* 正文横向与 iOS 同账（2026-12-28 对称\n       右扩）：双栏可达档（长边 ≥844）左右\n       缘距屏恒 70（左内距 max(7,70−inset)、\n       右预留同式，钮净空 12、分隔线屏心）；\n       双栏不呈现档左 16+inset 不白让可视\n       宽。非横屏恒 16。 */\n    .editor-pad { padding-top: calc(env(safe-area-inset-top) + var(--landscape-content-top)); padding-bottom: calc(env(safe-area-inset-bottom) + var(--landscape-bottom-pad) + var(--mn-kb-h, 0px)); padding-left: calc(16px + var(--rail-safe-left)); padding-right: var(--rail-reserve-editor); }\n    @media (min-width: 844px) {\n        .editor-pad { padding-left: max(7px, calc(var(--landscape-body-edge) - var(--rail-safe-left))); }\n        .editor-title-dock { left: max(7px, calc(var(--landscape-body-edge) - var(--rail-safe-left))); }\n    }\n    /* 满高栏视口（实心栏根治）：分隔线只铺正\n       文区（线顶=内容顶与首行持平、线底距屏\n       32），线不穿页眉/底带；栏顶/底距入栏内。 */\n    .editor-spread > .editor-body.is-independent-scroll { height: 100%; max-height: 100%; background-size: 100% calc(100% - env(safe-area-inset-top) - var(--landscape-content-top) - env(safe-area-inset-bottom) - var(--landscape-bottom-pad)); background-position: 0 calc(env(safe-area-inset-top) + var(--landscape-content-top)); }\n    .editor-spread > .editor-body.is-independent-scroll > .editor-column { padding-top: calc(env(safe-area-inset-top) + var(--landscape-content-top)); padding-bottom: calc(env(safe-area-inset-bottom) + var(--landscape-bottom-pad) + var(--mn-kb-h, 0px)); scroll-padding-block: calc(env(safe-area-inset-top) + var(--landscape-content-top) + 8px) calc(var(--landscape-bottom-pad) + var(--mn-kb-h, 0px)); }\n    body.mn-banner-present .editor-spread > .editor-body.is-independent-scroll > .editor-column { padding-bottom: calc(env(safe-area-inset-bottom) + var(--landscape-bottom-pad) + var(--mn-kb-h, 0px) + var(--mn-banner-h, 0px) + var(--mn-bottom-slot-lift, 0px) + 16px); }\n    /* 横屏输入态（2026-12-28 真机双栏打字几乎不可用，\n       与 iOS 同账）：正文键盘在位（html.mn-kb-open，\n       core.js syncKbVar 写、标题编辑不入）标题坞让位\n       隐藏、内容顶回收 90→14（坞顶距令牌），可见带\n       约 54→约 130px；栏视口满高不变、栏内顶距\n       随回收。scroll-padding 底认满高栏底：带底\n       393−kb、目标光标底带底−12 ⇒ 底 padding =\n       kb+12（旧中间带栏底 361 的 kb−20 随实心栏\n       根治退役）；顶 padding 认回收后内容顶+8。\n       html 整页层同账（单列/flow 横屏同病）。 */\n    html.mn-kb-open .editor-title-dock { visibility: hidden; }\n    html.mn-kb-open .editor-pad { padding-top: calc(env(safe-area-inset-top) + var(--landscape-chrome-top)); }\n    html.mn-kb-open { scroll-padding-block: calc(env(safe-area-inset-top) + var(--landscape-chrome-top) + 8px) calc(12px + var(--mn-kb-h, 0px)); }\n    html.mn-kb-open .editor-spread > .editor-body.is-independent-scroll { height: 100%; max-height: 100%; background-size: 100% calc(100% - env(safe-area-inset-top) - var(--landscape-chrome-top) - env(safe-area-inset-bottom) - var(--landscape-bottom-pad)); background-position: 0 calc(env(safe-area-inset-top) + var(--landscape-chrome-top)); }\n    html.mn-kb-open .editor-spread > .editor-body.is-independent-scroll > .editor-column { padding-top: calc(env(safe-area-inset-top) + var(--landscape-chrome-top)); scroll-padding-block: calc(env(safe-area-inset-top) + var(--landscape-chrome-top) + 8px) calc(var(--mn-kb-h, 0px) + 12px); }\n    /* 斜杠/原子浮层宽钳扣两侧 inset（定位钳制认\n       --mn-safe-* 真值，见 core.js safeInsets）。 */\n    .mn-atom-editor-wrap { max-width: calc(100vw - 16px - var(--rail-safe-left) - var(--rail-safe-right)); }\n    /* 双栏媒体卡限高（2026-12-28 用户定版）：仅手机窄屏\n       横屏（844–1100）双栏栏内（.editor-column 只在双栏\n       呈现，单列无此层不命中；Duo/iPad/大屏高 >560 或宽\n       >1100 不入本段）。限显示高 220：图按栏宽原比例\n       cover 居中裁切、源图与解码不动、点按看全图；小图\n       宽认 min(栏宽, 自然宽) 不放大保 1:1。 */\n    @media (min-width: 844px) and (max-width: 1100px) {\n        .editor-column .atomic[data-type=\"image\"] > img { width: 100%; width: min(100%, max-content); height: auto; max-height: var(--media-dual-narrow-cap); object-fit: cover; }\n        .editor-column .gallery-grid img, .editor-column .gallery-empty-tile { height: var(--media-dual-narrow-cap); }\n        .editor-column .img-text-card .itc-img-wrap, .editor-column .img-text-card .itc-img-wrap img { max-height: var(--media-dual-narrow-cap); }\n    }\n}\n.menu-inner { padding: calc(7px * var(--chrome-scale)); }\n.menu-item { width: 100%; min-height: calc(50px * var(--chrome-scale)); border: none; background: transparent; border-radius: var(--radius-17); display: flex; align-items: center; gap: calc(11px * var(--chrome-scale)); padding: calc(8px * var(--chrome-scale)) calc(10px * var(--chrome-scale)); color: var(--text-main); font-family: inherit; cursor: pointer; text-align: left; box-sizing: border-box; }\n/* 菜单项上距修饰（audit_full_20261129 F-2）：\n   layers.rs 两项原挂内联 margin-top:4px，迁\n   全局表修饰类、遵样式立规。 */\n.menu-item-spaced { margin-top: 4px; }\n.menu-item:hover { background: var(--fill-hover); }\n.menu-item:active { background: var(--fill-hover-strong); }\n.menu-item.dis { opacity: 0.45; cursor: default; }\n.menu-icon { width: calc(24px * var(--chrome-scale)); height: calc(24px * var(--chrome-scale)); display: flex; align-items: center; justify-content: center; flex: none; color: var(--editor-menu-icon-color); }\n.menu-icon svg { display: block; width: calc(20px * var(--chrome-scale)); height: calc(20px * var(--chrome-scale)); }\n.menu-copy { min-width: 0; flex: 1; }\n.menu-title { display: block; font-size: calc(var(--font-15) * var(--chrome-scale)); font-weight: var(--font-weight-bold); letter-spacing: -0.1px; }\n.menu-sub { display: block; font-size: calc(var(--font-11) * var(--chrome-scale)); color: var(--glass-label-color); margin-top: 2px; }\n/* 页内查找栏（feat_web_find，与 iOS 轻量版同形：底部\n   玻璃胶囊，输入+计数+上/下/关闭）；高亮走 Custom\n   Highlight API 临时呈现、不写正文。 */\n.editor-find-bar { position: fixed; left: 50%; transform: translateX(-50%); bottom: calc(env(safe-area-inset-bottom) + 14px + var(--mn-bottom-slot-lift, 0px)); z-index: var(--z-panel); width: min(600px, calc(100vw - 28px)); display: flex; align-items: center; gap: 8px; padding: 8px 14px; background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-28); box-shadow: var(--glass-shadow); box-sizing: border-box; }\n/* 常驻横幅避让（2026-12-27 云端实跑：备用存储横幅\n   z-banner 3900 常驻底部，查找栏 z-panel 3002 同槽\n   被完全遮挡上/下/关闭钮）：认横幅量测单源\n   --mn-banner-h + body.mn-banner-present（与\n   .editor-pad 避让同源），横幅在场时查找栏整体抬至\n   横幅顶上方 10px，撤场自动回落。 */\nbody.mn-banner-present .editor-find-bar { bottom: calc(env(safe-area-inset-bottom) + 14px + var(--mn-bottom-slot-lift, 0px) + var(--mn-banner-h, 0px) + 12px); }\n.editor-find-icon { display: flex; align-items: center; flex: none; }\n.editor-find-input { flex: 1; min-width: 0; border: none; outline: none; background: transparent; color: var(--text-main); font: inherit; font-size: var(--font-15); padding: 6px 0; }\n.editor-find-input::placeholder { color: var(--color-placeholder); }\n.editor-find-count { flex: none; color: var(--text-secondary); font-size: var(--font-13); font-variant-numeric: tabular-nums; }\n.editor-find-btn { flex: none; width: 34px; height: 34px; border: none; border-radius: 50%; background: transparent; color: var(--panel-glyph-muted); font-size: var(--font-15); cursor: pointer; display: flex; align-items: center; justify-content: center; -webkit-tap-highlight-color: transparent; }\n.editor-find-btn:hover { background: var(--fill-hover); }\n.editor-find-btn:active { background: var(--fill-hover-strong); }\n::highlight(mn-find) { background-color: var(--md-face-highlight-bg); }\n::highlight(mn-find-current) { background-color: var(--color-accent); color: #ffffff; }\n/* 双栏开关行已按原版实例化为 .editor-column-mode-toggle +\n   .editor-column-toggle-track/-knob（见上方专属规则，含\n   display:none !important 基础态与宽屏媒体 display:flex，\n   可见性与双栏生效同门槛）；旧 .switch/.twopane-row 复用\n   规则随之删除。 */\n/* 导出面板 */\n.export-head { min-height: var(--chrome-fab); display: flex; align-items: center; gap: 8px; padding: 0 4px 5px; border-bottom: 0.5px solid var(--border-color); }\n.export-back { position: relative; width: var(--chrome-fab); height: var(--chrome-fab); flex: none; border-radius: 50%; background: var(--glass-control-bg); -webkit-backdrop-filter: blur(16px) saturate(1.5); backdrop-filter: var(--glass-control-filter); border: 0.5px solid var(--glass-control-border); display: flex; align-items: center; justify-content: center; cursor: pointer; color: var(--text-main); }\n.export-title { flex: 1; text-align: center; padding-right: var(--chrome-fab); color: var(--text-main); font-size: calc(var(--font-15) * var(--chrome-scale)); font-weight: var(--font-weight-bold); }\n.export-choices { display: grid; gap: 3px; padding-top: 6px; }\n.editor-export-choice { box-sizing: border-box; width: 100%; min-height: calc(56px * var(--chrome-scale)); border: 0; border-radius: var(--radius-17); background: transparent; display: flex; align-items: center; gap: 11px; padding: 8px 10px; color: var(--text-main); font: inherit; text-align: left; cursor: pointer; touch-action: manipulation; -webkit-tap-highlight-color: transparent; transition: transform 150ms ease, background-color 150ms ease; }\n.editor-export-choice:hover { background: var(--fill-hover); }\n.editor-export-choice:active { transform: scale(0.975); background: var(--fill-hover-strong); }\n/* 导出格式字形槽见 panels.css .export-glyph（旧 .export-badge 文字胶囊 2026-12-27 退役）。 */\n/* 背景色浮动底表（原版 BgSheet 度量） */\n.sheet-scrim { position: fixed; inset: 0; z-index: var(--z-sheet-scrim); background: transparent; }\n.sheet-wrap { position: fixed; left: 0; right: 0; bottom: calc(env(safe-area-inset-bottom) + 14px); z-index: var(--z-sheet); display: flex; justify-content: center; padding: 0 14px; pointer-events: none; opacity: 1; transform: translateY(0); transition: opacity var(--motion-sheet-fade) ease, transform var(--motion-sheet) var(--motion-spring); }\n/* 背景底表出场终态（原版 BgSheet closing 内联口径）：\n   opacity 200ms / transform 250ms 弹簧由 .sheet-wrap 的\n   transition 声明承担，本类只给终态值。 */\n.sheet-wrap.is-closing { opacity: 0; transform: translateY(20px); }\n.bg-sheet { width: 100%; max-width: 600px; background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-28); padding: 20px 20px calc(20px + env(safe-area-inset-bottom)); overflow: hidden; pointer-events: auto; box-sizing: border-box; }\n.bg-head { text-align: center; margin-bottom: 16px; }\n.bg-title { font-size: var(--font-20); font-weight: var(--font-weight-bold); color: var(--text-main); letter-spacing: -0.3px; }\n.bg-sub { font-size: var(--font-13); color: var(--text-main); margin-top: 4px; opacity: 0.7; }\n.bg-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 16px; }\n.bg-dot { width: 44px; height: 44px; border-radius: var(--radius-22); cursor: pointer; padding: 0; justify-self: center; border: 0.5px solid var(--color-black-12); display: flex; align-items: center; justify-content: center; transition: transform 160ms var(--motion-spring), border 160ms ease; }\n.bg-dot.sel { border: 2px solid var(--editor-menu-icon-color); }\n.bg-remove-wrap { border-top: 0.5px solid var(--border-color); padding-top: 10px; margin-top: 4px; }\n.bg-remove { width: 100%; min-height: 44px; border: none; background: transparent; border-radius: var(--radius-16); display: flex; align-items: flex-start; justify-content: center; gap: 6px; padding: 8px 0; color: var(--color-danger-bright-fg); font-family: inherit; cursor: pointer; }\n.bg-remove .col { display: flex; flex-direction: column; align-items: center; gap: 2px; }\n.bg-remove .row { display: flex; align-items: center; gap: 6px; }\n.bg-remove .tx { font-size: var(--font-15); font-weight: var(--font-weight-bold); letter-spacing: -0.1px; line-height: 24px; }\n.bg-remove .note { font-size: var(--font-11); color: var(--text-secondary); }\n/* min-height 只该保住「一行」的高度：用 1lh 跟随各块自身行高。\n   此前写死 1.75em（正文行高比），标题行高比只有 1.28，空/单行\n   标题被撑高 1.75em=40.25px（原版 29.44px，混排夹具实测）。 */\n.ed-line { outline: none; min-height: 1lh; overflow-wrap: break-word; }\n/* 行内 md 预览的间距：原版预览就是 <p> 本体、自带段落下边距\n   .5em（节奏调优新标尺）；Rust 的预览包在 .md-hit 里、包装层边距为 0，相邻\n   卡片的上边距胜出后间距少 2.4px（混排夹具 8 vs 10.4，编辑页\n   与导出快照同现）。只给行内预览的包装层补回段落边距——块级\n   预览的边距在内层 .md-preview.block 上（4px），不在此列。 */\n.md-hit:has(> .md-preview-inline) { margin-bottom: 0.5em; }\n.ed-line:empty::before { content: attr(data-ph); color: var(--color-placeholder); pointer-events: none; }\n.blk-p { margin: 0 0 0.5em; }\n.blk-h1 { font-size: var(--md-heading-h1); font-weight: var(--font-weight-bold); line-height: 1.2; letter-spacing: -0.02em; margin: 0.65em 0 0.3em; }\n.blk-h2 { font-size: var(--md-heading-h2); font-weight: var(--font-weight-bold); line-height: 1.28; letter-spacing: -0.02em; margin: 0.65em 0 0.3em; }\n.blk-h3 { font-size: var(--md-heading-h3); font-weight: var(--font-weight-bold); line-height: 1.28; letter-spacing: -0.02em; margin: 0.65em 0 0.3em; }\n.blk-h4 { font-size: var(--md-heading-h4); font-weight: var(--font-weight-bold); line-height: 1.28; letter-spacing: -0.02em; margin: 0.65em 0 0.3em; }\n.blk-quote { position: relative; margin: 0.65em 0; padding: 12px 14px 12px var(--md-face-quote-text-x); background: var(--md-face-bg); border-radius: var(--md-face-radius); border: 0.5px solid var(--md-face-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); color: var(--text-main); font-size: var(--font-15); line-height: 1.6; }\n.blk-quote::before { content: \"\\201C\"; position: absolute; left: var(--md-face-quote-mark-x); top: var(--md-face-quote-mark-y); color: var(--glass-label-accent); font-size: var(--font-20); font-weight: var(--font-weight-bold); line-height: 1; pointer-events: none; }\n.blk-code { background: var(--md-face-code-bg); border: 0.5px solid var(--md-face-border); border-radius: var(--md-face-radius); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); padding: 12px 14px; font-size: var(--font-13); line-height: 1.6; margin: 0.65em 0; font-family: var(--font-family-mono); white-space: pre-wrap; }\n.blk-hr { border: none; height: 1px; background: linear-gradient(to right, transparent, var(--border-color), transparent); margin: 0.85em 0; width: 100%; }\n/* 待办：圆形勾选（原版 .todo-checkbox 的按钮化实现） */\n/* 待办几何对齐 iOS：同 [data-type=\"todo\"] 账（圆径 22/文起点 62/\n   单行 34/锚首行），两面同值。 */\n.todo-row, .markdown-render li.todo-row, .editor-body li.todo-row { display: flex; align-items: flex-start; gap: 12px; min-height: 34px; margin: 0; padding: 3px 8px 3px 6px; border-radius: var(--radius-10); transition: background-color 0.15s ease; }\n.todo-row:hover { background: var(--fill-hover); }\n.todo-checkbox { appearance: none; -webkit-appearance: none; box-sizing: border-box; width: 44px; height: 44px; flex: 0 0 44px; display: grid; place-content: center; padding: 0; margin: -8px 0; border: 0; background: transparent; cursor: pointer; border-radius: 50%; position: relative; transform: translateY(1.25px); }\n.todo-checkbox::before { content: \"\"; grid-area: 1 / 1; box-sizing: border-box; width: 22px; height: 22px; border: 1.75px solid var(--md-checkbox-border); border-radius: 50%; background: transparent; transition: background-color 0.15s ease, border-color 0.15s ease; }\n.todo-checkbox.on::before, .todo-checkbox:checked::before { background: var(--md-checkbox-checked); border-color: var(--md-checkbox-checked); }\n.todo-checkbox.on::after, .todo-checkbox:checked::after { content: \"\"; grid-area: 1 / 1; justify-self: center; align-self: center; width: 5px; height: 9px; margin-top: -2px; border: solid var(--md-checkbox-check); border-width: 0 2px 2px 0; transform: rotate(45deg); }\n.todo-text { flex: 1; min-width: 0; }\n.todo-row.done .todo-text { color: var(--md-text-muted); text-decoration: line-through; }\n/* 列表块 */\n.list-wrap { margin: 0.4em 0; }\n.list-row { display: flex; align-items: flex-start; gap: 8px; padding: 2px 0; }\n.list-marker { flex: 0 0 1.25em; text-align: center; color: var(--text-main); user-select: none; }\n.list-row .ed-line { flex: 1; min-width: 0; }\n/* 原子块（媒体原子块卡缘边距口径见 .editor-body 作用域规则注：\n   2026-11-28 改判归零，原 36px 缩进退役） */\n.atomic { box-sizing: border-box; min-width: 0; max-width: 100%; user-select: none; -webkit-user-select: none; }\n.blk-wrap { position: relative; }\n/* 块选中态（.sel 类）不绘制任何描边：原 .blk-wrap.sel 的\n   2px accent 描边系 Rust 初版自创、原版无块选中框，且桥的\n   点按委托末端兜底即 selectBlock，几乎所有非文本点按都落\n   入选中态（点图片 = 开灯箱 + 选中，关灯箱后框留存），真机\n   呈「蓝框无处不在」——用户 2026-11-24 裁定删除。SelBlock\n   状态机本身有功能职责（选中态打字吞没、退格落点），类与\n   信号保留不动，只撤视觉。回归断言见 probe_canvas_focus ⑦。 */\n/* 卡片交互专项：常驻悬浮钮（换图/删除此块）整体移除——\n   删除走长按/右键浮层菜单，换图走编辑态点图片区。编辑态\n   描边保留（特殊模块，用户 2026-11-24 裁定可视情况保留）：\n   card-editing 是经菜单主动进入的模式，点图片区行为由开\n   灯箱变为换图、文本区变为可编辑，此描边是该模式唯一的\n   常驻视觉信号（空图占位文案只在无图时可见，不足以单独\n   承担模式提示）；与被删的选中态描边同令牌同几何，但出\n   现条件收窄为显式编辑态，不再随任意点按泛滥。 */\n.blk-wrap.card-editing { outline: 2px solid var(--color-accent-fg); outline-offset: 3px; border-radius: var(--radius-32); }\n/* 卡片浮层菜单：玻璃面/圆角/行高与编辑器「更多菜单」\n   （.editor-menu-panel/.menu-item）同源同令牌，只改定位\n   与宽度——菜单贴卡弹出（长按锚卡、桌面锚点），坐标由\n   渲染侧按视口钳制后内联给出。 */\n.card-menu-scrim { position: fixed; inset: 0; z-index: var(--z-scrim); }\n.card-menu-panel { position: fixed; z-index: var(--z-panel); width: 216px; background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-22); box-shadow: var(--glass-shadow), 0 12px 32px rgba(0, 0, 0, 0.18); overflow: hidden; transform-origin: 24px 0; animation: cardMenuIn 280ms var(--motion-spring) both; transition: opacity 150ms ease; }\n/* 菜单入场（任务34 参数表：scale .92→1 + 淡入，response\n   .28/damping .86 以 280ms 弹簧令牌等效）；转拖动淡出\n   150ms（桥挂 .mn-menu-fading 后延时发 hide）。减弱动态\n   由 base.css 全局熔断统一降级。 */\n@keyframes cardMenuIn { from { opacity: 0; transform: scale(0.92); } to { opacity: 1; transform: scale(1); } }\n.card-menu-panel.mn-menu-fading { opacity: 0; pointer-events: none; }\n.menu-item.danger .menu-title { color: var(--panel-icon-danger); }\n/* C-14 几何对齐：图文卡本体 radius 为 --radius-22，编辑\n   态轮廓的圆角须跟随卡片自身（通用 .card-editing 的 32\n   与卡面不合，真机呈圆角错位）；仅限图文两卡作用域。\n   （.sel 描边已按用户 2026-11-24 裁定删除，本规则原 .sel\n   选择器随之退役。） */\n.blk-wrap[data-wtype=\"imgTextCard\"].card-editing, .blk-wrap[data-wtype=\"imageTextRow\"].card-editing { border-radius: var(--radius-22); }\n/* 同上跟随卡面（fix_card_edit_chrome_lifecycle 扩围）：图库\n   格网面与单图成图面同为 --radius-22，通用 32 同样错位，一\n   并收口；单图空态/加载占位面为 --radius-32\n   （.atomic-placeholder），wrap 内含占位时保持 32（与原生\n   image 面半径按媒体有无同判据）。 */\n.blk-wrap[data-wtype=\"gallery\"].card-editing, .blk-wrap[data-wtype=\"image\"].card-editing { border-radius: var(--radius-22); }\n.blk-wrap[data-wtype=\"image\"].card-editing:has(.atomic-placeholder) { border-radius: var(--radius-32); }\n/* D-17 图库几何（原版 editor.render.js 图库分支）：2 列、\n   图高 366px、radius 22；外层 .atomic 边距 8px 0（2026-11-28\n   改判前为 8px 36px），网格层不再叠加（此前内层再叠 36px、\n   3 列方图）。瓦间缝走单一令牌 --media-gap。 */\n/* border-radius 只为拾起视觉面解析可读（格网无背景无\n   overflow、零视觉变化；格网自身即拾起视觉面，桥以\n   data-liftsurface 标记整体取并集与此半径）。 */\n.gallery-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap); border-radius: var(--radius-22); }\n.gallery-grid img { width: 100%; height: 366px; object-fit: cover; border-radius: var(--radius-22); display: block; }\n/* D-17 图库空态双占位格（原版内联样式落类规则）：2 列、\n   格高 366px、radius 22。供色沿革：旧双瓦 --fill-subtle /\n   --fill-subtle-2 双底交替 → fix_card_skeleton_face_\n   color 改判两瓦同引卡面变量 --glass-content-bg（.alt\n   规则随之退役，--fill-subtle-2 令牌零消费同批删除）；\n   图标的 opacity 差为字形层、保留；文案 opacity 稀\n   释（0.5/0.4）随 fix_web_placeholder_aa 改判退役\n   ——占位文字实效对比度被稀释乘至浅 1.28 / 深 3.54、\n   2.74 跌 AA，文案值回归 --color-placeholder 令牌\n   单点（.alt 文案规则随之删除、双瓦文案同值）。 */\n.gallery-empty { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap); padding: 6px 0 14px; }\n.gallery-empty-tile { height: 366px; background: var(--glass-content-bg); border-radius: var(--radius-22); display: flex; align-items: center; justify-content: center; flex-direction: column; color: var(--color-placeholder); }\n.gallery-empty-icon { font-size: var(--font-18); opacity: 0.4; }\n.gallery-empty-tile.alt .gallery-empty-icon { opacity: 0.3; }\n.gallery-empty-label { font-size: var(--font-11); margin-top: 4px; }\n/* 有图态追加入口（2026-11-28 改判，与原生 addBar 同形）：\n   格网下方整宽操作条，不入格网——旧格网内添加瓦在偶数张\n   时独占格网新行、与空态骨架瓦同形，已退役。最小高 44px\n   = 原生 minHeight 44（DT36 触达面口径；.bg-remove 同值\n   先例），radius --radius-22、前景 --text-secondary\n   （原生 textSecondary 同义）、与格网间距及图标/文案间\n   隙走既有口径（--media-gap 单令牌 / 6px 同 .bg-remove\n   行内间隙）。条面供色沿革：旧底 --fill-subtle →\n   fix_card_skeleton_face_color 改判与空瓦同引卡面\n   变量 --glass-content-bg（条与空瓦同属画廊块未成图\n   呈现面族）。 */\n.gallery-add-bar { display: flex; align-items: center; justify-content: center; gap: 6px; min-height: 44px; margin-top: var(--media-gap); background: var(--glass-content-bg); border-radius: var(--radius-22); color: var(--text-secondary); cursor: pointer; }\n.gallery-add-bar-icon { display: inline-flex; }\n.gallery-add-bar-label { font-size: var(--font-12); }\n/* 斜杠面板（原版度量，定位由 JS 按光标设置） */\n.slash-panel { position: fixed; z-index: var(--z-top); max-width: calc(100vw - 24px - var(--rail-safe-left) - var(--rail-safe-right)); max-height: 320px; overflow-y: auto; background: var(--glass-overlay-bg); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: var(--glass-overlay-filter); border: 0.5px solid var(--glass-overlay-border); border-radius: var(--radius-22); padding: 8px; box-sizing: border-box; animation: slashIn var(--motion-slash) ease both; }\n@keyframes slashIn { from { opacity: 0; transform: translateY(-4px); } to { opacity: 1; transform: translateY(0); } }\n.slash-panel .slash-row { box-sizing: border-box; width: 100%; min-height: 48px; display: flex; align-items: center; gap: 10px; margin: 1px 0; padding: 7px 9px; border: 0; border-radius: var(--radius-14); background: transparent; color: var(--text-main); font: inherit; text-align: left; cursor: pointer; }\n.slash-panel .slash-row:hover, .slash-panel .slash-row.sel { background: var(--fill-hover); }\n.slash-link-form { display: flex; flex-direction: column; gap: 10px; padding: 5px 4px 3px; }\n.slash-link-title { color: var(--text-main); font-size: var(--font-14); font-weight: var(--font-weight-bold); }\n.slash-link-input { box-sizing: border-box; width: 100%; min-height: 44px; padding: 9px 11px; border: 1px solid var(--border-color); border-radius: var(--radius-10); outline: none; background: var(--fill-subtle); color: var(--text-main); font: var(--font-14)/1.4 var(--font-family-base); }\n.slash-link-error { color: var(--color-danger-fg); font-size: var(--font-12); line-height: 1.4; }\n.slash-link-actions { display: flex; justify-content: flex-end; gap: 8px; padding-top: 2px; }\n.slash-link-actions button { box-sizing: border-box; min-width: 76px; min-height: 44px; padding: 0 14px; border: 1px solid var(--border-color); border-radius: var(--radius-999); background: var(--fill-hover); color: var(--text-main); font: var(--font-weight-bold) var(--font-13)/1 var(--font-family-base); cursor: pointer; }\n.slash-link-actions .slash-link-submit { border-color: transparent; background: var(--color-accent); color: #fff; }\n/* D-22 续项（图片几何预留，imgsize.rs 共用机制）：预留\n   盒与载入后是同一个 img 元素，占位背景取现行图片占位\n   令牌 --fill-subtle（gallery 空态格 / 图文卡占位 /\n   图文行图区同值），不另起视觉语言；圆角不在本类定，\n   由各呈现上下文既有 img 规则给出（独立图/gallery 22、\n   全局 10），占位态与完成态同元素同值、无样式跳变。 */\n.img-rsv { background: var(--fill-subtle); }\n.blk-media { width: 100%; display: block; }\n/* 独立图片块的 img 对原版渲染器内联样式（editor.render.js\n   image 分支）：自然宽（max-width 封顶）、max-height 668、\n   margin auto 居中、object-fit contain、圆角 22。此前只有\n   .blk-media 的 width:100%，宽屏下图片被拉伸至整栏\n   （1280 宽导出实测 1016x762 vs 原版 400x300 居中）。 */\n.editor-body .atomic[data-type=\"image\"] > img { width: auto; max-width: 100%; max-height: 668px; margin: 8px auto; object-fit: contain; border-radius: var(--radius-22); }\n\n/* 菜单导出分区（原版 editor.js 实证）：导出行独占一节，\n   上边框 + marginTop 3 + padding 10px 0 7px，标题 15px/650。 */\n.menu-section { border-top: 0.5px solid var(--glass-overlay-border); margin-top: 3px; padding: 10px 0 7px; }\n.menu-section .menu-title { font-size: var(--font-15); font-weight: var(--font-weight-bold); letter-spacing: -0.1px; }\n\n/* Wiki 链接与反向链接（原版 editor.css:329-334 / 359-365 逐字） */\n.markdown-render .moment-wiki-link, .editor-body .moment-wiki-link { color: var(--md-link-color); text-decoration: underline; text-decoration-style: dashed; text-underline-offset: 0.18em; }\n.markdown-render .moment-wiki-link:hover, .editor-body .moment-wiki-link:hover { text-decoration-style: solid; }\n.markdown-render .moment-wiki-link:focus-visible, .editor-body .moment-wiki-link:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 3px; border-radius: var(--radius-2); }\n.wiki-backlinks { box-sizing: border-box; width: min(100%, 720px); margin: 24px auto 0; padding: 14px 0 0; border-top: 1px solid var(--border-color); }\n.wiki-backlinks-title { margin: 0 0 6px; color: var(--text-secondary); font-size: var(--font-12); font-weight: var(--font-weight-bold); }\n.wiki-backlinks-list { display: flex; flex-direction: column; gap: 2px; }\n.wiki-backlink { display: flex; align-items: center; gap: 8px; width: 100%; min-height: 44px; padding: 6px 8px; border: 0; border-radius: var(--radius-10); background: transparent; color: var(--md-link-color); font: inherit; text-align: left; cursor: pointer; }\n.wiki-backlink:hover, .wiki-backlink:active { background: var(--fill-hover); }\n.wiki-backlink:focus-visible { outline: 3px solid var(--md-focus-ring); outline-offset: 2px; }\n.wiki-backlink::before { content: \"↗\"; flex: none; color: var(--text-secondary); }\n\n/* 三替身面（2026-12-10，core::substitute 判定）：\n   段首 run-in 标题领起、迷你键值 chip、行内公式\n   加面。令牌全走 MdFace，标准语法触发、零新节点。\n   kv 封顶面内折行（体检线2：合法上限 45 字在 393\n   视口宽 417px 横溢裁切；与原子面 max-width:100%\n   +overflow-wrap:anywhere 同口径，短 chip 不折）。 */\n.mn-runin { color: var(--glass-label-accent); font-weight: var(--font-weight-bold); letter-spacing: 0.02em; }\n.mn-runin::after { content: \"\"; }\ncode.mn-kv-chip { display: inline-block; box-sizing: border-box; max-width: calc(100% - 8px); vertical-align: baseline; line-height: var(--md-face-inline-line-height); padding: var(--md-face-inline-pad-top) var(--md-face-inline-pad-h) var(--md-face-inline-pad-bottom); margin: 0 4px; border-radius: var(--md-face-chip-radius); background: var(--md-face-bg); border: 0.5px solid var(--md-face-border); -webkit-backdrop-filter: blur(24px) saturate(1.7); backdrop-filter: var(--md-face-filter); font-family: inherit; font-size: 0.92em; white-space: normal; overflow-wrap: anywhere; }\n.math-inline.mn-formula-face { box-sizing: border-box; min-height: calc(var(--md-face-inline-line-height) * 1em + var(--md-face-inline-pad-top) + var(--md-face-inline-pad-bottom) + 1px); line-height: var(--md-face-inline-line-height); padding: var(--md-face-inline-pad-top) var(--md-face-inline-pad-h) var(--md-face-inline-pad-bottom); border-radius: var(--md-face-inline-radius); font-size: 0.92em; background: var(--md-face-math-bg); border: 0.5px solid var(--md-face-border); margin: 0 4px; }\n\n/* 深色字形可辨性（2026-12-28）：空态/占位图标\n   opacity 稀释后压最差底 1.45–2.39，深色去稀释\n   （图库认 placeholder 令牌 3.17、图文相机白\n   0.55 达 4.41）；浅色不变。 */\n@media (prefers-color-scheme: dark) {\n    .gallery-empty-icon, .gallery-empty-tile.alt .gallery-empty-icon { opacity: 1; }\n    .editor-body .img-text-row .itr-placeholder { opacity: 0.55; }\n}\n";})();
window.__mnEditorBridge=function(dioxus){
  const root = document.getElementById('editor-root');
  if (!root || root.__mnBound) return null;
  root.__mnBound = true;

  // 桥错误统一回传口（批 10 P-D8）：桥内被捕获但不应静默
  // 的异常一律经此口发 mn-bridge-err 事件，Rust 侧 diag
  // 全局监听记 ERR 行——此前桥内 catch 全部静默吞掉，剪贴
  // 板失败、清理器异常这类问题在 Diag 里毫无踪迹。未捕获
  // 异常由 window.onerror 全局钩兜底，不走本口。本口自身
  // 绝不抛（回传失败静默）；同 where+msg 本代桥内只报一
  // 次，防热路径刷屏。控制流兜底型 catch（量测/选区数学
  // 的 try 探针）不是错误，不经本口。
  const mnErrSeen = new Set();
  const mnErr = (where, e) => {
    try {
      const msg = (e && e.message) ? String(e.message) : String(e);
      const key = where + '|' + msg;
      if (mnErrSeen.has(key)) return;
      mnErrSeen.add(key);
      window.dispatchEvent(new CustomEvent('mn-bridge-err', { detail: { where, msg } }));
    } catch (_) {}
  };
  window.__mnErr = mnErr;

  // 桥内决策回传口（feat_web_diag_decision_coverage）：桥
  // 内仲裁/守卫否决（聚焦重试耗尽、MD 落点守卫撤防、拖
  // 拽拾起否决、卡片加图门禁拦截）此前在 JS 内静默、Rust
  // 侧收不到 op 即无痕；经 diagNote op 回传，Rust 侧记
  // EDIT js note 行。同 note 本代桥内只报一次（与 mnErr
  // 同口径防刷屏）；本口绝不抛。
  const mnNoteSeen = new Set();
  const mnNote = (note) => {
    try {
      if (mnNoteSeen.has(note)) return;
      mnNoteSeen.add(note);
      dioxus.send(JSON.stringify({ op: 'diagNote', note }));
    } catch (_) {}
  };
  window.__mnNote = mnNote;

  // 桥的全局登记册（页面副作用审计·泄漏 2 根治）：本桥除
  // root 元素级监听外，还挂 document/window/visualViewport
  // 级监听与 20s 同步定时器。root.__mnBound 是元素级守卫，
  // 跨挂载（新 root）不防重复装——旧实现全部匿名登记、无任
  // 何恢复路径，进出编辑页 N 次净计数线性累积（实测
  // visibilitychange 1→2→3、selectionchange 2→4→6、
  // setInterval 1→2→3），残留处理器还会对已摘除 root 周期
  // 性跑 collectSync 向死通道发送。故全部全局登记改走
  // onGlobal 记入 bridgeDisposers，并安装幂等清理
  // window.__mnBridgeCleanup：挂载入口先调上一代清理（任意
  // 时刻至多一套全局监听存活），编辑器卸载时 Rust 侧
  // sync_editor_cleanup 同步直调本清理——监听/定时器摘除、
  // 桥的 window 入口（__mnInline 等）一并置 null。
  if (typeof window.__mnBridgeCleanup === 'function') window.__mnBridgeCleanup();
  const bridgeDisposers = [];
  const onGlobal = (target, type, fn, opts) => {
    target.addEventListener(type, fn, opts);
    bridgeDisposers.push(() => target.removeEventListener(type, fn, opts));
  };
  window.__mnBridgeCleanup = () => {
    window.__mnBridgeCleanup = null;
    window.__mnErr = null;
    window.__mnNote = null;
    for (const d of bridgeDisposers) { try { d(); } catch (e) { mnErr('cleanup', e); } }
    bridgeDisposers.length = 0;
    window.__mnInline = null;
    window.__mnApplyLink = null;
    window.__mnSeedInline = null;
    window.__mnSeedLink = null;
    window.__mnFocus = null;
    window.__mnFocusAtMount = null;
    window.__mnSetHtml = null;
    window.__mnPaint = null;
    window.__mnSyncAll = null;
    window.__mnStripSlash = null;
    window.__mnSlashAnchor = null;
  };

  let composing = false;
  // 回车/焦点决策行序号：mnNote 同串去重会吞重复决策，
  // 决策行带 bid + 单调 seq 保证每行可达 Diag（2026-12-07
  // 真机日志 md enter 决策行 0 次的可见性根治之一）。
  let mdSeq = 0;
  const mdNote = (note) => mnNote(note + ' seq=' + (++mdSeq));
  // 光标可见判读决策行序号（2026-12-24 云端实测：同
  // caretBottom 二次落焦只有 focus 行、无 caret visible
  // 行）：判读行值全同（同位置 inband/skip）时 mnNote
  // 同串去重跨落焦吞行，违判读必记、责任面判不了。
  // 判读决策行带单调 seq 恒可达；去重只剩
  // requestCaretVisible rAF 合并同帧重复触发（同一次
  // 判读），不跨判读吞行。kb dismiss anchor keep 同族
  // （同 scrollY/residual 重复收键盘同串）同走本口。
  let cvSeq = 0;
  const cvNote = (note) => mnNote(note + ' seq=' + (++cvSeq));
  // 组字标志强制复位单点（fix_md_enter_blur_commit_20261207）：
  // iOS 斜杠点选失焦后可能不补发 compositionend，标志卡
  // true 会吞 keydown/input 全链。focusout 与斜杠套用时
  // 无条件复位——组字会话随失焦/套用必然终结，残留标志
  // 只可能是陈旧态。复位决策记行（带 bid 防去重）。
  const resetComposing = (why, bid) => {
    if (!composing && !composingBid) return;
    mdNote('md链 组字标志复位（因 ' + why + '）→ 后续键入不再被组字守卫吞 bid=' + (bid || composingBid || '-'));
    composing = false;
    composingBid = null;
  };
  // 组字段落（S2）：compositionstart 时的选区锚点段——全量
  // 同步的组字延后判定以它为准（宿主口径，见 collectSync）。
  let composingBid = null;
  root.addEventListener('compositionstart', () => {
    composing = true;
    const sel = window.getSelection();
    const aEl = sel && sel.anchorNode && root.contains(sel.anchorNode)
      ? nodeBlockEl(sel.anchorNode) : null;
    composingBid = aEl ? aEl.dataset.bid : null;
  });
  root.addEventListener('compositionend', (e) => {
    composing = false;
    composingBid = null;
    // 组字结束显式重放输入管线（批 1 B-11，原版双跑口径）：
    // 组字期间的 input 被 composing 守卫挡下，部分 WebKit 在
    // compositionend 后不补发 input——斜杠检测/智能前缀/音乐
    // 复检会漏掉已提交文本。这里以组字目标块直调 processInput
    // （具名函数声明、前向引用靠提升）；浏览器随后补发的
    // input 再跑一遍同管线，各项均为幂等复检（原版同为双跑）。
    // 目标块经 editableOf 解析（游程下事件 target 是宿主、
    // 靠选区锚点段回落）。
    // 组字期 selectionchange 跳过锚规范化，上屏后选区可停
    // 在元素边界/ZWSP 后形态、光标绘在文本中间——结束拍
    // 强制规范化回文本锚（与 selectionchange 同单点）。
    if (typeof normalizeCaretAnchor === 'function') {
      normalizeCaretAnchor('compositionend', true);
    }
    const el = editableOf(e);
    if (el) processInput(el);
  });

  // 音乐胶囊粘贴事务（批 1 B-9）与最近聚焦块：beforeinput
  // 快照、paste 分流、input 回收三处共用，声明在此聚合。
  let lastFocusBid = null;
  let musicPasteTx = null;

  const editableOf = (e) => {
    const t = e.target;
    if (t && t.closest) {
      const el = t.closest('[data-bid]');
      if (el) return el;
    }
    // 游程宿主下事件 target 是宿主（自身无 data-bid）：活动
    // 段 = 原生选区锚点所在段落（与光标段跟踪器同源）。
    // 全选 Range 锚在首单元外侧（预览/原子边界，线 M）时
    // 锚点无 data-bid：回落选区内首个可编辑块作守卫入口
    // 块，否则 keydown/paste 守卫因 el 落空整段失效。
    const sel = window.getSelection();
    if (sel && sel.anchorNode && root.contains(sel.anchorNode)) {
      const b = nodeBlockEl(sel.anchorNode);
      if (b) return b;
      if (sel.rangeCount && !sel.isCollapsed) {
        const r = sel.getRangeAt(0);
        const hit = editableBlocks().find((e) => r.intersectsNode(e));
        if (hit) return hit;
      }
    }
    return null;
  };

  // 宿主口径（S2，设计 §2.4 的 DOM 侧映射单点）：段落的
  // 可编辑宿主 = 最近的 [contenteditable] 祖先——游程段
  // 落 → .run-host / .list-wrap；自带宿主块（codeBlock /
  // mdsrc / 音乐胶囊）→ 自身。聚焦一律先聚焦宿主、再在
  // 段落内以 Range 置光标（陷阱 2）。
  function hostOf(el) {
    if (!el || !el.closest) return el;
    return el.closest('[contenteditable]') || el;
  }

  // ── 原生滚动单源（fix_web_native_scroll，用户 2026-12-22
  // 裁定按原生重构；真机日志 20:48 实证旧轨互搏：键盘升降
  // 期 vv/win-resize 连发程序滚动 delta 链 357/-46/195×3/
  // 129/63…，收键盘后 kb=0 仍 delta=433/438 把页面拽回
  // 光标——多触发面（vv resize/geom-settle/落点复检）+
  // 手动账/会话仲裁与 Safari 原生滚动锚定、键盘上推互搏，
  // 收键盘上滚来回。整替为原生口径：
  // ①滚动只归浏览器：CSS scroll-padding-block（html 与独立
  // 栏，editor.css）认 --mn-kb-h，Safari 聚焦/打字原生揭示
  // 光标行时自动避键盘与附件栏；②JS 永不因 resize/几何
  // 变化滚页——vv/win resize 只同步 --mn-kb-h 底距变量；
  // ③系统层面对齐（2026-12-23 裁定）：打字/组字/拖选
  // 揭示恒归系统，selectionchange 不驱动滚页；程序只在
  // 落焦与键盘升起落定各对齐一次，光标行整行在 vv 带
  // 外才差值滚最近滚动器（长块内行对齐、非块对齐），
  // 无复检链、无仲裁账；④程序聚焦恒 preventScroll，
  // 免宿主顶滚串段。
  function focusHost(el) {
    const host = hostOf(el);
    if (!host || !host.focus) return host;
    try { host.focus({ preventScroll: true }); }
    catch (_) { host.focus(); }
    return host;
  }
  // iOS 附件栏预留与 vv 带：同旧口径（栏高无 API、认实测
  // 收缩量），只供 --mn-kb-h 与面板钳制，不再驱动滚页。
  const IOS_ACCESSORY_RESERVE = 56;
  function accessoryReserve(kbRaw) {
    if (kbRaw < 120) return 0;
    // 附件栏全 iOS 版本都在（26+ 改悬浮胶囊、旧版附着
    // 栏同样覆盖 vv 带底）；UA 版本口径与真机不符实证
    // （21_36 日志 acc=0 全程）——不认版本门，只认
    // iOS 设备面（UA/平台/触摸 Mac），预留恒生效，
    // 多留边距不遮挡（fix_web_accessory_caret_band）。
    const ua = navigator.userAgent || '';
    const plat = navigator.platform || '';
    const isIos = /iPhone|iPad|iPod/.test(ua)
      || /iPhone|iPad|iPod/.test(plat)
      || (/Macintosh|MacIntel/.test(ua + plat)
        && (navigator.maxTouchPoints || 0) > 1);
    if (!isIos) return 0;
    return IOS_ACCESSORY_RESERVE;
  }
  let vvBase = { w: 0, bottom: 0 };
  function vvBand() {
    const vv = window.visualViewport;
    if (vv && vv.height > 0) {
      const rawBottom = (vv.offsetTop || 0) + vv.height;
      const kbRaw = Math.max(0, window.innerHeight - rawBottom);
      const w = window.innerWidth;
      if (vvBase.w !== w) vvBase = { w, bottom: rawBottom };
      const editing = document.activeElement
        && root.contains(document.activeElement);
      if (rawBottom > vvBase.bottom) vvBase.bottom = rawBottom;
      const shrink = Math.max(kbRaw, vvBase.bottom - rawBottom);
      const acc = accessoryReserve(editing ? shrink : kbRaw);
      return { top: vv.offsetTop || 0, bottom: rawBottom - acc,
        kb: kbRaw + acc, acc };
    }
    return { top: 0, bottom: window.innerHeight, kb: 0, acc: 0 };
  }
  // 横向安全区真值（2026-12-25 横屏安全区补齐）：
  // env() 在自定义属性 computed 值中不保证解析为
  // px，故以探针元素 padding 实测单源读取；浮层
  // 横向钳制（斜杠认 --mn-safe-* 变量、原子直读
  // 本函数）同认此真值，竖屏恒 0 逐值不变。
  function safeInsets() {
    const probe = document.createElement('div');
    probe.style.cssText = 'position:fixed;visibility:hidden;'
      + 'padding-left:env(safe-area-inset-left,0px);'
      + 'padding-right:env(safe-area-inset-right,0px)';
    document.body.appendChild(probe);
    const cs = getComputedStyle(probe);
    const left = parseFloat(cs.paddingLeft) || 0;
    const right = parseFloat(cs.paddingRight) || 0;
    probe.remove();
    return { left, right };
  }
  let kbVarLast = -1;
  let kbShrinkTimer = 0;
  let kbShrinkForce = false;
  function syncKbVar() {
    let kb = Math.round(vvBand().kb);
    // 底距余量只服务编辑态上推：非编辑态恒撤变量。
    // 此前只认 vv/win resize 同步，收键盘动画被打断
    // （深浅翻转/失焦路径）时末帧 resize 缺席，--mn-kb-h
    // 滞留键盘高，文末拖出整屏可滚空白（2026-12-23
    // 真机 scroll=2202、内容下大片空白）。编辑态单源
    // 判据与 vvBand 同口径，失焦由下方 focusout 触发。
    const editing = document.activeElement
      && root.contains(document.activeElement);
    if (!editing) kb = 0;
    // 滞回：候选栏上屏/收起使 kb 高频 ±数十 px 抖动，
    // --mn-kb-h 直驱 editor-pad 底距与 scroll-padding，
    // 逐帧改变量致整页重排+玻璃 backdrop 重绘闪烁
    // （图卡在上方时明显，22:01 真机）。键盘在位期
    // 小幅回落不跟随（只涨不缩），大回落=收键盘才放行。
    if (kb > 120 && kbVarLast > kb && kbVarLast - kb < 80
        && !kbShrinkForce) {
      // 滞回只挡抖动拍：候选栏收起后 kb 真回落若恒不跟随，
      // scroll-padding 残留至多 79px 过量、原生揭示上推
      // 过大留距（2026-12-24 真机卡下组字第二形）。静默
      // 400ms 后强制跟随一次，抖动期不逐帧改变量。
      if (!kbShrinkTimer) {
        kbShrinkTimer = setTimeout(() => {
          kbShrinkTimer = 0;
          kbShrinkForce = true;
          syncKbVar();
          kbShrinkForce = false;
        }, 400);
      }
      kb = kbVarLast;
    }
    // 收键盘锚定保持（2026-12-24 真机：收键盘后停留
    // 位置被重置、须重新滚动回输入处）：底距随 kb 一次
    // 撤净使文档高骤缩 kb px，scrollY 超新上限被浏览器
    // 钳制上跳——重置写者是钳制、非程序滚页。收键盘只
    // 改可视区：底距只缩到不钳制当前 scrollY 的量，
    // 残余底距在用户上滚时随 scroll 衰减（下方监听），
    // 停留位置恒不变、文末空白不常驻。
    if (kb < kbVarLast && kbVarLast > 0) {
      const docH = document.documentElement.scrollHeight;
      const need = Math.ceil((window.scrollY || 0) + window.innerHeight
        - (docH - kbVarLast));
      if (need > kb) {
        const residual = Math.min(need, kbVarLast);
        if (kb === 0 && residual > 1 && kbVarLast - residual > 1) {
          cvNote('kb dismiss anchor keep scrollY='
            + Math.round(window.scrollY || 0)
            + ' residual=' + residual + ' src=editor-js-bridge');
        }
        kb = residual;
      }
    }
    const safe = safeInsets();
    // 横屏输入态标记（2026-12-28 双栏打字可见带根治）：
    // 正文键盘在位写 html.mn-kb-open，横屏段据此隐标题
    // 坞、回收内容顶 90→14；标题输入不入（坞须在位）。
    const titleEditing = document.activeElement
      && document.activeElement.closest
      && document.activeElement.closest('.editor-title-dock');
    document.documentElement.classList.toggle(
      'mn-kb-open', kb > 120 && !!editing && !titleEditing);
    document.documentElement.style.setProperty('--mn-safe-left', safe.left + 'px');
    document.documentElement.style.setProperty('--mn-safe-right', safe.right + 'px');
    if (Math.abs(kb - kbVarLast) <= 1) return kb;
    kbVarLast = kb;
    if (kb > 0) document.documentElement.style.setProperty('--mn-kb-h', kb + 'px');
    else document.documentElement.style.removeProperty('--mn-kb-h');
    return kb;
  }
  bridgeDisposers.push(() => {
    document.documentElement.style.removeProperty('--mn-kb-h');
    document.documentElement.classList.remove('mn-kb-open');
    kbVarLast = -1;
  });
  function caretFocusRect() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.focusNode || !root.contains(sel.focusNode)) return null;
    try {
      const probe = document.createRange();
      probe.setStart(sel.focusNode, sel.focusOffset);
      probe.collapse(true);
      const rects = probe.getClientRects();
      if (rects && rects.length) return rects[rects.length - 1];
      const r = probe.getBoundingClientRect();
      if (r && (r.height || r.top || r.bottom)) return r;
      const fn = sel.focusNode;
      if (fn.nodeType === 3 && fn.textContent.length) {
        const cp = document.createRange();
        if (sel.focusOffset > 0) cp.setStart(fn, sel.focusOffset - 1);
        else cp.setEnd(fn, 1);
        const cr = cp.getBoundingClientRect();
        if (cr && (cr.height || cr.top || cr.bottom)) return cr;
      }
    } catch (_) {}
    return null;
  }
  // 对齐单点：光标行在 vv 带内恒空转（浏览器已揭示）；
  // 整行带外才差值滚一次。固定面（底表/弹窗）光标
  // 不滚窗。决策行认落点事实。
  function ensureCaretVisible(why) {
    // 组字期恒归原生揭示，唯折行盖行拍例外（2026-12-24
    // 真机：卡块下方快速组字行被附件条盖、纯文本段无此
    // 形——卡在上方时 Safari 滚动锚定认卡面、marked 折行
    // 向下生长不触发原生揭示）。只认盖行判据差值滚一次，
    // 同行逐键不触发（229 折行拍口径）。
    if (composing && why !== 'compose-fold') {
      cvNote('caret visible skip why=' + why + ' reason=composing'
        + ' src=editor-js-bridge');
      return;
    }
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount
        || (!sel.isCollapsed && why !== 'focus' && why !== 'compose-fold')) {
      cvNote('caret visible skip why=' + why + ' reason=no-caret'
        + ' src=editor-js-bridge');
      return;
    }
    if (document.querySelector('.editor-stage.leaving')) {
      cvNote('caret visible skip why=' + why + ' reason=leaving'
        + ' src=editor-js-bridge');
      return;
    }
    const rect = caretFocusRect();
    if (!rect || (!rect.height && !rect.top && !rect.bottom)) {
      cvNote('caret visible skip why=' + why + ' reason=no-rect'
        + ' src=editor-js-bridge');
      return;
    }
    const band = vvBand();
    // 顶界认固定坞底（2026-12-28 双栏审计：原生揭示过推
    // 把光标压坞下时旧判据只认 vv 带顶、判 inband 永不
    // 拉回）：坞实测底缘入顶界，横屏输入态坞隐藏时
    // visibility 判退、顶界回带顶；钳制防带窄倒置。
    const dockEl = document.querySelector('.editor-title-dock');
    const dockBottom = dockEl
      && getComputedStyle(dockEl).visibility !== 'hidden'
      ? dockEl.getBoundingClientRect().bottom : band.top;
    const topFloor = Math.max(band.top,
      Math.min(dockBottom, band.bottom - 40));
    // 顶边只认整行在带外：iOS 原生上推期 vv offsetTop 抬升、
    // 光标行顶边部分越带顶是浏览器自身揭示过程，光标距带底
    // 数百 px 仍逐 selectionchange 顶对齐滚页与原生互搏即
    // 组字上推抖（2026-12-23 PWA 日志 13 次滚动 11 次
    // gapAfter 326–382 全为顶边触发）；部分可见即视为可见，
    // 整行在带顶之上才滚回。
    if (rect.bottom <= band.bottom - 12 && rect.bottom > topFloor
        && (rect.top >= topFloor - 2
          || topFloor <= band.top + 1)) {
      // 带内空转也留决策行（2026-12-24 真机胶囊盖行：
      // 新戳两段输入态无任何 caret visible 行，落焦对齐
      // 是带内空转还是未触发不可分，责任面判不了）。
      cvNote('caret visible inband why=' + why
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' gap=' + Math.round(band.bottom - rect.bottom)
        + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0)
        + ' topFloor=' + Math.round(topFloor)
        + ' src=editor-js-bridge');
      return;
    }
    const anchorEl = sel.focusNode.nodeType === 1
      ? sel.focusNode : sel.focusNode.parentElement;
    if (!anchorEl) {
      cvNote('caret visible skip why=' + why + ' reason=no-anchor'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' src=editor-js-bridge');
      return;
    }
    for (let n = anchorEl; n && n !== root; n = n.parentElement) {
      if (getComputedStyle(n).position === 'fixed') {
        cvNote('caret visible skip why=' + why + ' reason=fixed-caret'
          + ' caretBottom=' + Math.round(rect.bottom)
          + ' vvBottom=' + Math.round(band.bottom)
          + ' src=editor-js-bridge');
        return;
      }
    }
    // 光标行差值滚动（非块对齐）：长块内光标行在带外时
    // scrollIntoView nearest 只对齐块缘、行仍被附件栏
    // 盖；按光标矩形与 vv 带（含附件栏预留）差值滚
    // 最近滚动器（独立栏/窗口），一次到位不复检。
    let delta = 0;
    if (rect.bottom > band.bottom - 12) delta = rect.bottom - (band.bottom - 12);
    else if (rect.bottom <= topFloor
        || rect.top < topFloor - 2) delta = rect.top - (topFloor + 8);
    if (!delta) {
      cvNote('caret visible skip why=' + why + ' reason=zero-delta'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' src=editor-js-bridge');
      return;
    }
    delta = delta > 0 ? Math.ceil(delta) : Math.floor(delta);
    let scroller = null;
    for (let n = anchorEl.parentElement; n && n !== root; n = n.parentElement) {
      const oy = getComputedStyle(n).overflowY;
      if ((oy === 'auto' || oy === 'scroll') && n.scrollHeight > n.clientHeight) {
        scroller = n; break;
      }
    }
    window.__mnProgScroll = { y: window.scrollY || 0, until: Date.now() + 600 };
    if (scroller) scroller.scrollBy({ top: delta, behavior: 'instant' });
    else window.scrollBy({ top: delta, behavior: 'instant' });
    const after = caretFocusRect();
    cvNote('caret visible scroll why=' + why + ' native=1'
      + ' caretBottom=' + Math.round(rect.bottom)
      + ' vvBottom=' + Math.round(band.bottom)
      + ' gapAfter=' + (after ? Math.round(band.bottom - after.bottom) : -999)
      + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0)
      + ' src=editor-js-bridge');
  }
  // 组字折行盖行拍：compositionupdate 后 rAF 量光标行，
  // 整行底越 vv 带底（含附件预留）才对齐；带内恒空转。
  let composeFoldRaf = 0;
  root.addEventListener('compositionupdate', () => {
    if (composeFoldRaf) return;
    composeFoldRaf = requestAnimationFrame(() => {
      composeFoldRaf = 0;
      if (!composing) return;
      const rect = caretFocusRect();
      if (!rect) return;
      if (rect.bottom > vvBand().bottom - 12) {
        ensureCaretVisible('compose-fold');
      }
    });
  });
  let caretVisRaf = 0;
  function requestCaretVisible(why) {
    // 系统层面对齐（2026-12-23 裁定）：打字/组字/拖选的
    // 光标揭示恒归系统原生，selectionchange 不驱动滚页；
    // 程序只在落焦与键盘升起落定各对齐一次。
    if (caretVisRaf) return;
    caretVisRaf = requestAnimationFrame(() => {
      caretVisRaf = 0;
      syncKbVar();
      ensureCaretVisible(why);
    });
  }
  bridgeDisposers.push(() => {
    if (caretVisRaf) cancelAnimationFrame(caretVisRaf);
    caretVisRaf = 0;
  });
  // 键盘升起落定单次对齐：动画期 resize 连发只同步变量，
  // 带底骤降（键盘升起）后静默 350ms 才原生对齐一次；
  // 收键盘带底回涨永不滚页（20:48 日志 kb=0 delta=433
  // 拽回即此面），手动上滚无触发面、轨迹归用户。
  let kbSettleTimer = 0;
  // 带底峰值基线：键盘升起判据认相对峰值的累计跌幅，
  // 不认单步跌幅——旧口径 lastBandBottom 随每步 resize
  // 跟随下移，键盘动画分步收缩（每步 <120）时累计跌
  // 数百 px 也永不触发 kb-settle（2026-12-24 真机新戳
  // 两段输入态无 kb-settle 行、输入行被胶囊盖；早段
  // 单步大跳时同机制正常触发，acc=56 gapAfter=12）。
  // 峰值只涨不跌（收键盘/浏览器铬面回涨时抬升），
  // settle 落定后以当前带底重锚，候选栏 ±数十 px
  // 抖动不重复触发。
  let bandBottomPeak = vvBand().bottom;
  function onViewportResize() {
    syncKbVar();
    const band = vvBand();
    if (band.bottom > bandBottomPeak) bandBottomPeak = band.bottom;
    const editing = document.activeElement
      && root.contains(document.activeElement);
    if (editing && bandBottomPeak - band.bottom > 120) {
      if (kbSettleTimer) clearTimeout(kbSettleTimer);
      kbSettleTimer = setTimeout(() => {
        kbSettleTimer = 0;
        bandBottomPeak = vvBand().bottom;
        ensureCaretVisible('kb-settle');
      }, 350);
    }
  }
  bridgeDisposers.push(() => {
    if (kbSettleTimer) clearTimeout(kbSettleTimer);
    kbSettleTimer = 0;
  });
  if (window.visualViewport) {
    onGlobal(window.visualViewport, 'resize', onViewportResize);
  }
  onGlobal(window, 'resize', onViewportResize);
  // 失焦同拍撤底距余量（activeElement 已更新后判编辑
  // 态；焦点在编辑器内迁移时 editing 恒真、不误撤）。
  onGlobal(root, 'focusout', () => {
    requestAnimationFrame(() => syncKbVar());
  });
  // 落焦对齐触发收敛 focusin 单源（2026-12-24 胶囊盖
  // 行链路脆弱性）：旧触发面只有 __mnFocus 一处，点按
  // 原生落焦/守卫 native-hold/宿主迁移等不经 __mnFocus
  // 的落焦路径全漏。focusin 覆盖全部焦点变更路径；
  // 同宿主内选区迁移（insertPara 等无 focusin）仍由
  // __mnFocus 触发，两路经 requestCaretVisible rAF 去重
  // 汇入 ensureCaretVisible 单点判读，每次判读必记
  // 决策行（scroll/inband/skip+原因+带底/acc 真值）。
  onGlobal(root, 'focusin', (e) => {
    if (e.target && e.target.closest
        && e.target.closest('[contenteditable]')) {
      requestCaretVisible('focus');
    }
  });
  // 残余底距衰减：非编辑态用户上滚后 scrollY 下降，
  // 锚定保持所需的残余量同步缩小直至撤净。
  onGlobal(window, 'scroll', () => {
    if (kbVarLast > 0
        && !(document.activeElement
          && root.contains(document.activeElement))) {
      syncKbVar();
    }
  }, { passive: true });
  syncKbVar();

  function fragHtml(range) {
    const d = document.createElement('div');
    d.appendChild(range.cloneContents());
    return d.innerHTML;
  }
  function caretInfo(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return { offset: 0, collapsed: true, beforeHtml: '', afterHtml: el.innerHTML };
    const range = sel.getRangeAt(0);
    if (!el.contains(range.startContainer)) {
      return { offset: 0, collapsed: range.collapsed, beforeHtml: '', afterHtml: el.innerHTML };
    }
    const pre = range.cloneRange();
    pre.selectNodeContents(el);
    pre.setEnd(range.startContainer, range.startOffset);
    const post = range.cloneRange();
    post.selectNodeContents(el);
    post.setStart(range.endContainer, range.endOffset);
    // offset 坐标系 = 源码文本（<br> 计 1，与 innerText /
    // Rust plain_text / rangePoint 同口径）：旧口径走
    // Range.toString() 不计 <br>，多行块越往后偏越多，
    // /code 落点（源码坐标 4）经 __mnFocus 文本游走落进
    // 闭合围栏内即此分叉（fix_md_p0_fence_hr_20261207）。
    // mdTextUpto 为具名函数声明、前向引用靠提升。
    const offset = mdTextUpto(el, range.startContainer, range.startOffset).length;
    return { offset, collapsed: range.collapsed, beforeHtml: fragHtml(pre), afterHtml: fragHtml(post) };
  }
  // ── 结构化剪贴板（I5 登记①）：含原子选区复制此前
  // 只供展开纯文本，粘回身份丢失。载荷 schema 与 iOS
  // ClipboardInlines 同形 {v,kind,plain,inlines}；
  // 双通道写：自定义 MIME（copy 事件 setData /
  // ClipboardItem 的 web 前缀形）+ text/html 属性载
  // 体（data-moment-inlines=base64，正文可见展开面，
  // 跨 App 粘贴只见正文不损毁），text/plain 恒同供。
  const CLIP_MIME = 'application/x-moment-inlines+json';
  function clipPlainOf(inlines) {
    return (inlines || []).map((n) => {
      if (n.type === 'link') return clipPlainOf(n.children || []);
      if (n.type === 'divider') return (n.attrs && n.attrs.text) || n.text || '';
      if (n.type === 'image' || n.type === 'gallery') {
        if (n.caption) return n.caption;
      }
      if (n.type) {
        return (n.text || '') + clipPlainOf(n.children || []);
      }
      return n.text || '';
    }).join('');
  }
  // 选区 DOM → 行内列：span.mn-atom 认 data-mn-atom
  // 原节点（身份真值），标记元素落 bool 键（高亮无
  // Node 字段回裹 ==字面== 存储口径），链接落 link
  // 节点，跨段 data-bid 边界落单 \n（D-1 口径）。
  // 无原子回 null 走原生复制（富文本面不变）。
  function clipPayloadFromSelection() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return null;
    const frag = sel.getRangeAt(0).cloneContents();
    if (!frag.querySelector || !frag.querySelector('span.mn-atom')) return null;
    const out = [];
    let atoms = 0;
    let seenBlock = false;
    const pushText = (text, marks) => {
      const t = (text || '').replace(/\u200b/g, '');
      if (!t) return;
      const node = Object.assign({ text: t }, marks);
      const last = out[out.length - 1];
      if (last && !last.type
        && JSON.stringify(Object.keys(last).sort())
          === JSON.stringify(Object.keys(node).sort())
        && Object.keys(marks).every((k) => last[k] === node[k])) {
        last.text += t;
      } else out.push(node);
    };
    const walk = (node, marks) => {
      if (node.nodeType === 3) { pushText(node.textContent, marks); return; }
      if (node.nodeType !== 1) return;
      // UI 铬不入结构化复制（线 M：全选含原子占位/音乐胶
      // 囊占位，引导文非内容）；分隔 hr 回源码形、表格格/
      // 行边界补分隔，与 spanText 条目序列化同口径。
      if (node.classList && (node.classList.contains('atomic-placeholder')
        || node.classList.contains('music-input-pill'))) return;
      if (node.tagName === 'HR') { pushText('\n---\n', {}); return; }
      if (node.classList && node.classList.contains('mn-atom')) {
        try {
          const atom = JSON.parse(node.getAttribute('data-mn-atom') || 'null');
          if (atom && atom.type) { out.push(atom); atoms += 1; return; }
        } catch (e) { mnErr('clip-atom-parse', e); }
        pushText(node.textContent, marks);
        return;
      }
      if (node.tagName === 'BR') { pushText('\n', {}); return; }
      if (node.dataset && node.dataset.bid) {
        if (seenBlock) pushText('\n', {});
        seenBlock = true;
      }
      if (node.tagName === 'A') {
        const kids = [];
        const save = out.length;
        node.childNodes.forEach((c) => walk(c, marks));
        kids.push(...out.splice(save));
        out.push({ type: 'link', attrs: { url: node.getAttribute('href') || '' }, children: kids });
        return;
      }
      const next = Object.assign({}, marks);
      if (node.tagName === 'B' || node.tagName === 'STRONG') next.bold = true;
      else if (node.tagName === 'EM' || node.tagName === 'I') next.italic = true;
      else if (node.tagName === 'S' || node.tagName === 'DEL' || node.tagName === 'STRIKE') next.strikethrough = true;
      else if (node.tagName === 'CODE') next.code = true;
      else if (node.tagName === 'U') next.underline = true;
      else if (node.tagName === 'MARK' && node.classList.contains('moment-highlight')) next.highlight = true;
      node.childNodes.forEach((c) => walk(c, next));
      if (node.tagName === 'TH' || node.tagName === 'TD') pushText('\t', {});
      else if (node.tagName === 'TR') pushText('\n', {});
    };
    frag.childNodes.forEach((c) => walk(c, {}));
    if (!atoms || !out.length) return null;
    const plain = clipPlainOf(out);
    return { v: 1, kind: 'moment-inlines', plain, inlines: out, atoms };
  }
  // href 冗余载体：Safari 粘贴面净化 HTML 剥
  // data-* 属性（215 真机 htmlCarrier=0 实证），
  // a[href] 为净化保留面，载荷 base64url 入
  // fragment 与属性面双写，读侧任一命中恢复。
  const CLIP_HREF = 'https://moment.invalid/clip#';
  function clipHtmlCarrier(payload) {
    const b64 = btoa(unescape(encodeURIComponent(JSON.stringify(payload))));
    const esc = payload.plain.replace(/&/g, '&amp;').replace(/</g, '&lt;')
      .replace(/>/g, '&gt;').replace(/\n/g, '<br>');
    const span = '<span data-moment-inlines="' + b64 + '">' + esc + '</span>';
    if (b64.length > 60000) return span;
    const url = b64.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    return '<a href="' + CLIP_HREF + url + '">' + span + '</a>';
  }
  // copy/cut 事件 DataTransfer 双通道写；回原子数。
  function clipWriteData(dt, payload) {
    dt.setData('text/plain', payload.plain);
    try { dt.setData(CLIP_MIME, JSON.stringify(payload)); } catch (e) { mnErr('clip-mime', e); }
    try { dt.setData('text/html', clipHtmlCarrier(payload)); } catch (e) { mnErr('clip-html', e); }
    mnNote('clip copy structured atoms=' + payload.atoms + ' plainLen=' + payload.plain.length);
    return payload.atoms;
  }
  // 全篇块载荷写回（跨端 B）：块节点真值在 Rust
  // doc，copy 事件先发 op copyBlocks，Rust 回调本
  // 函数以 ClipboardItem 三面写（html 载体跨端面
  // + web MIME + plain）；写失败回落纯文本不丢文。
  window.__mnClipWriteBlocks = (payload) => {
    try {
      const items = {
        'text/plain': new Blob([payload.plain], { type: 'text/plain' }),
        'text/html': new Blob([clipHtmlCarrier(payload)], { type: 'text/html' }),
      };
      items['web ' + CLIP_MIME] = new Blob([JSON.stringify(payload)], { type: CLIP_MIME });
      navigator.clipboard.write([new ClipboardItem(items)])
        .then(() => mnNote('clip copy blocks=' + payload.blocks.length
          + ' plainLen=' + payload.plain.length + ' via=clipboard-item'))
        .catch((e) => {
          mnErr('clip-blocks-write', e);
          if (navigator.clipboard.writeText) navigator.clipboard.writeText(payload.plain);
        });
    } catch (e) {
      mnErr('clip-blocks-write', e);
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(payload.plain);
      }
    }
  };
  // 选区是否覆盖全篇首尾块（全篇复制走块载荷，
  // 局部跨段仍走行内 v1）。
  function clipSpanIsDocWide(span) {
    const bids = Array.from(root.querySelectorAll('[data-bid]'))
      .map((n) => n.dataset.bid);
    return bids.length > 0 && span && span.ord
      && span.ord[0].bid === bids[0]
      && span.ord[1].bid === bids[bids.length - 1];
  }
  // 粘贴读载荷：自定义 MIME 优先、html 载体兜底；
  // plain 对账不过回 null 回落纯文本（Rust 复验）。
  function clipReadPayload(cd) {
    if (!cd) return null;
    // 跨端通道实证转储（2026-12-22 用户裁定先实证
    // 后载荷 v2）：粘贴记 DataTransfer 类型全表 +
    // HTML 载体在场否，App 复制→Safari 粘贴一趟
    // 日志即判通道透传。
    try {
      const html0 = cd.getData('text/html') || '';
      mnNote('clip paste types=['
        + Array.from(cd.types || []).join(',')
        + '] htmlCarrier='
        + (html0.includes('data-moment-inlines') ? 'attr'
          : html0.includes(CLIP_HREF) ? 'href' : 'none')
        + ' htmlLen=' + html0.length
        + ' src=editor-js-bridge');
    } catch (_) {}
    let raw = '';
    try { raw = cd.getData(CLIP_MIME) || cd.getData('web ' + CLIP_MIME) || ''; } catch (_) {}
    if (!raw) {
      const html = cd.getData('text/html') || '';
      const m = html.match(/data-moment-(?:inlines|blocks)="([A-Za-z0-9+/=]+)"/)
        || html.match(/moment\.invalid\/clip#([A-Za-z0-9_-]+)/);
      if (m) {
        let b64 = m[1].replace(/-/g, '+').replace(/_/g, '/');
        while (b64.length % 4) b64 += '=';
        try { raw = decodeURIComponent(escape(atob(b64))); } catch (e) { mnErr('clip-carrier', e); }
      }
    }
    if (!raw) return null;
    try {
      const p = JSON.parse(raw);
      // 跨端 B 块载荷 v2（iOS 全篇复制 HTML 载体
      // 到达）：plain 对账与块校验在 Rust sanitize
      // 复验，JS 只判 schema 形。
      if (p.v === 2 && p.kind === 'moment-blocks'
        && typeof p.plain === 'string' && Array.isArray(p.blocks)
        && p.blocks.length) return p;
      if (p.v !== 1 || p.kind !== 'moment-inlines'
        || typeof p.plain !== 'string' || !Array.isArray(p.inlines)
        || clipPlainOf(p.inlines) !== p.plain) {
        mnNote('clip paste reject why=js-schema src=editor-js-bridge');
        return null;
      }
      return p;
    } catch (e) { mnErr('clip-parse', e); return null; }
  }
  // 可编辑块序列（DOM 序 = 阅读序：单栏自上而下、双栏左栏
  // 后右栏，与原版 getBlocks 同序）。原子块不是
  // contenteditable，天然不在列内——原版单宿主里方向键同样
  // 跳过不可编辑岛。
  function editableBlocks() {
    return Array.from(root.querySelectorAll('[data-bid]')).filter((n) => n.isContentEditable);
  }
  function setCaretEdge(el, toEnd) {
    focusHost(el);
    const r = document.createRange();
    // 混合渲染：标题/引用标记零宽隐藏，段首落点钳到
    // 标记后（文字起点），防打字插到标记前破骨架。
    const skel = !toEnd && el.classList && (el.classList.contains('md-edit-heading') || el.classList.contains('md-edit-quote'))
      ? el.querySelector(':scope > .md-skel') : null;
    if (skel && skel === el.firstChild) {
      // 锚点走 caretAnchorAfterSkel 单点（selection.js，
      // 函数声明提升同脚本可达）：元素边界落点无几何锚、
      // 真机光标绘行末后首字跳回（fix_heading_caret_jump）。
      const [an, ao] = caretAnchorAfterSkel(skel);
      r.setStart(an, ao);
      r.collapse(true);
    } else if (toEnd && el.lastChild && el.lastChild.nodeType === 1) {
      // 段尾是原子/标记面：锚面后文本（元素边界无几何
      // 锚、真机光标过高，fix_web_caret_cover_text）。
      const [an, ao] = caretAnchorAfterEl(el.lastChild);
      r.setStart(an, ao);
      r.collapse(true);
    } else if (!toEnd && el.firstChild && el.firstChild.nodeType === 1) {
      const [an, ao] = caretAnchorBeforeEl(el.firstChild);
      r.setStart(an, ao);
      r.collapse(true);
    } else {
      // 段首/段尾落点走 rangePoint 文本锚单点（扩大审
      // 计同族）：selectNodeContents 折叠在段尾原子后/
      // 段首原子前/空段均为元素边界无几何锚。
      const [pn, po] = rangePoint(el, toEnd ? 1000000000 : 0);
      r.setStart(pn, po);
      r.collapse(true);
    }
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
  }
  function setCaretByPoint(el, x, y) {
    focusHost(el);
    if (!document.caretRangeFromPoint) return false;
    const range = document.caretRangeFromPoint(x, y);
    if (!range || !el.contains(range.startContainer)) return false;
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(range);
    // hit-test 可产元素边界/锚后锚（线 C）：落点即时规
    // 范化回文本锚，方向键跨块落点不留边界亲和。
    normalizeCaretAnchor('caret-by-point');
    return true;
  }
  // 光标所在行的矩形：折叠 range 在块尾（元素偏移形）时
  // getBoundingClientRect 可能全零，借相邻字符/子节点的矩
  // 形兜底（字符矩形高 ≈ 行高，x 差至多一个字宽）。
  function caretLineRect(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return null;
    const range = sel.getRangeAt(0);
    let rect = range.getBoundingClientRect();
    if (rect && (rect.height || rect.top)) return rect;
    try {
      const probe = range.cloneRange();
      const node = range.endContainer;
      if (node.nodeType === 3) {
        if (range.endOffset > 0) probe.setStart(node, range.endOffset - 1);
        else if (node.textContent.length) probe.setEnd(node, 1);
        else return null;
      } else {
        const kids = el.childNodes;
        if (!kids.length) return null;
        probe.selectNode(kids[range.endOffset > 0 ? range.endOffset - 1 : 0]);
      }
      rect = probe.getBoundingClientRect();
      if (rect && (rect.height || rect.top)) return rect;
    } catch (_) {}
    return null;
  }
  // 斜杠锚点统一量测（原版 computeSlashAnchor 口径）：以选区
  // 焦点处新建的折叠 Range 取第一个 client rect；rect 全零/
  // 缺失时插入零宽 marker 量测、量完移除并恢复原选区；再兜
  // 底块 rect。开面板（processInput）与跟随重锚
  // （__mnSlashAnchor / slashPos）共用同一把尺，不再三处各量
  // 各的（旧实现取最后一个 rect、选区离开时兜底块 rect，是
  // 面板脱锚与链接表单飞出视口的源头）。
  function slashCaretAnchor(el) {
    const sel = window.getSelection();
    if (sel && sel.rangeCount && sel.focusNode && el.contains(sel.focusNode)) {
      const range = sel.getRangeAt(0);
      try {
        const cr = document.createRange();
        cr.setStart(sel.focusNode, sel.focusOffset);
        cr.collapse(true);
        const rects = cr.getClientRects();
        let r = rects && rects.length ? rects[0] : cr.getBoundingClientRect();
        if (!r || (!r.left && !r.top && !r.right && !r.bottom)) {
          const marker = document.createElement('span');
          marker.textContent = '\u200b';
          marker.style.cssText = 'display:inline-block;width:1px;height:1em;line-height:1;overflow:hidden;pointer-events:none;';
          cr.insertNode(marker);
          r = marker.getBoundingClientRect();
          if (marker.parentNode) marker.parentNode.removeChild(marker);
          sel.removeAllRanges();
          sel.addRange(range);
        }
        if (r && (r.left || r.top || r.right || r.bottom)) {
          return { x: r.left, y: r.top, b: r.bottom };
        }
      } catch (_) {}
    }
    const br = el.getBoundingClientRect();
    return { x: br.left, y: br.top, b: br.bottom };
  }
  function textAfterCaret(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return '';
    const range = sel.getRangeAt(0);
    if (!el.contains(range.endContainer)) return '';
    const post = range.cloneRange();
    post.selectNodeContents(el);
    post.setStart(range.endContainer, range.endOffset);
    return post.toString();
  }
  // 方向键跨块（原版单宿主天然跨块 + editor.js:55 的跨栏
  // Left/Right；分块架构在此补齐，调优评估候选 1 口径）：
  // Left/Right 只在块首/块尾触发，落到相邻可编辑块的尾/首；
  // Up/Down 只在首行/末行触发，按光标 x 在目标块末/首行
  // hit-test 落点。修饰键/选区/斜杠面板时一律放行原生。
  // 块内视觉行盒（批 1 B-12）：全内容 Range 的逐行矩形，
  // 同 top 的片段合并为一行；空块/无矩形时以块自身 rect
  // 兜底一行。首/末行判定与 hit-test 纵坐标都以此为准，
  // 不再用行高比例阈值猜测、也不借源块行高量目标块。
  function lineBoxes(el) {
    const r = document.createRange();
    r.selectNodeContents(el);
    const rects = r.getClientRects();
    const boxes = [];
    for (let i = 0; i < rects.length; i++) {
      const rc = rects[i];
      if (!rc.height && !rc.width) continue;
      const last = boxes[boxes.length - 1];
      if (last && Math.abs(rc.top - last.top) < 2) {
        last.bottom = Math.max(last.bottom, rc.bottom);
      } else {
        boxes.push({ top: rc.top, bottom: rc.bottom });
      }
    }
    if (!boxes.length) {
      const er = el.getBoundingClientRect();
      boxes.push({ top: er.top, bottom: er.bottom });
    }
    return boxes;
  }
  // 纵向移动的目标列会话（B-12）：原版单宿主里浏览器在连续
  // Up/Down 间保持起始列（desired-x），分块架构下每次跨块
  // 跳跃的编程式落点都会把浏览器目标列重置为落点 x——实测
  // 「长-短-长」连按两次 Up：原版第二跳落首块末行行尾（目
  // 标列超出行宽取行尾），旧桥落短块落点 x 对应的中段。故
  // 桥内记会话目标列：序列首按以当前光标 x 立列，跨块跳跃
  // 后续按全程手动按此列 hit-test；非方向键/点按/输入即散。
  let arrowGoalX = null;
  let arrowManual = false;
  function resetArrowGoal() { arrowGoalX = null; arrowManual = false; }

  // 方向键导航序列（线 P 异常1）：可编辑块 + md 预览段
  // （.md-hit）按文档序。预览段不在 editableBlocks 内，旧
  // 序列跨段跳跃恒跳过预览段——链接段源码 ArrowDown 跳过
  // md 光标行段落入后段、续打随之错段（2026-12-17 云端
  // 双栏验证实证）。预览段落点：单段预览经 focusBlock 激
  // 活为普通段落形（active 渲染回可编辑面、焦点转移提交
  // 链同拍收口）+ 预览映射偏移落点（mdPreviewSrcOffset
  // 单点、与点按同账）；列表组预览走 mdEnter 合并单点
  // （与点按同路）。落点决策记 Diag（L1 编辑会话面）。
  function navTargets() {
    const out = [];
    root.querySelectorAll('[data-bid], .md-hit').forEach((n) => {
      if (n.classList && n.classList.contains('md-hit')) {
        const bids = (n.dataset.bids || '').split(',').filter(Boolean);
        if (bids.length) out.push({ el: n, bid: bids[0], bids, preview: true });
      } else if (n.isContentEditable) {
        out.push({ el: n, bid: n.dataset.bid, preview: false });
      }
    });
    return out;
  }
  function landPreview(t, off, dir) {
    if (t.bids.length >= 2) {
      const msg = { op: 'mdEnter', id: t.bid, bids: t.bids };
      if (off !== null && off !== undefined) msg.off = off;
      dioxus.send(JSON.stringify(msg));
    } else {
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: t.bid, collapsed: true }));
      if (typeof window.__mnFocusAtMount === 'function') {
        window.__mnFocusAtMount(t.bid, off === null || off === undefined ? 0 : off);
      }
    }
    mnNote('caret nav preview land bid=' + t.bid + ' dir=' + dir
      + ' off=' + (off === null || off === undefined ? '-' : off)
      + ' group=' + t.bids.length);
  }
  function crossBlockArrow(e, el) {
    if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return false;
    if (document.getElementById('slash-panel')) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !sel.isCollapsed) return false;
    const nav = navTargets();
    const idx = nav.findIndex((t) => !t.preview && t.bid === el.dataset.bid);
    if (idx < 0) return false;
    const key = e.key;
    if (key === 'ArrowLeft' || key === 'ArrowRight') {
      if (key === 'ArrowLeft') {
        if (caretInfo(el).offset !== 0 || idx === 0) return false;
        e.preventDefault();
        const t = nav[idx - 1];
        if (t.preview) landPreview(t, t.bids.length >= 2 ? undefined : 1000000000, 'left');
        else setCaretEdge(t.el, true);
      } else {
        if (textAfterCaret(el) !== '' || idx === nav.length - 1) return false;
        e.preventDefault();
        const t = nav[idx + 1];
        if (t.preview) landPreview(t, 0, 'right');
        else setCaretEdge(t.el, false);
      }
      dioxus.send(JSON.stringify({ op: 'caretMove', dir: key === 'ArrowLeft' ? 'left' : 'right', id: el.dataset.bid }));
      return true;
    }
    const rect = caretLineRect(el);
    if (!rect) return false;
    const up = key === 'ArrowUp';
    const boxes = lineBoxes(el);
    let li = boxes.findIndex((b) => rect.top >= b.top - 1 && rect.top < b.bottom + 1);
    if (li < 0) li = rect.top < boxes[0].top ? 0 : boxes.length - 1;
    if (arrowGoalX === null) arrowGoalX = rect.left;
    const gx = arrowGoalX;
    const inBlock = up ? li > 0 : li < boxes.length - 1;
    if (inBlock) {
      // 块内行间移动：未跳跃过时放行原生（浏览器目标列与
      // gx 同值、结果等价）；已跳跃过则按会话目标列手动
      // 落点，防止以跳跃落点 x 为新目标列逐跳漂移。
      if (!arrowManual) return false;
      e.preventDefault();
      const b = boxes[up ? li - 1 : li + 1];
      if (!setCaretByPoint(el, gx, (b.top + b.bottom) / 2)) setCaretEdge(el, !up);
      return true;
    }
    const ti = up ? idx - 1 : idx + 1;
    if (ti < 0 || ti >= nav.length) return false;
    e.preventDefault();
    const t = nav[ti];
    const tb = lineBoxes(t.el);
    const line = up ? tb[tb.length - 1] : tb[0];
    const y = (line.top + line.bottom) / 2;
    if (t.preview) {
      landPreview(t, mdPreviewSrcOffset(t.el, gx, y), up ? 'up' : 'down');
    } else if (!setCaretByPoint(t.el, gx, y)) setCaretEdge(t.el, !up);
    arrowManual = true;
    dioxus.send(JSON.stringify({ op: 'caretMove', dir: up ? 'up' : 'down', id: el.dataset.bid }));
    return true;
  }
  // 可见偏移 → 源码偏移（混排矩阵 code×formula 根治）：
  // slashPos 以 innerText 可见文本计，Rust op_convert 以
  // 折字面源码 plain 计（code 元素折 `A文`、高亮折
  // ==A文==、链接折 [文](url)）。不换算时原子劈进标记
  // 内部（`A<atom>文`）。按 DOM 元素逐段建可见/源码双
  // 坐标段表：标记开闭定界只进源码坐标，原子面可见长
  // 对 children 纯文本长。边界恰在标记尾时取后段起点
  // （含闭定界），与 rangePoint 标记尾落面外同口径。
  function srcOffsetOf(el, visPos) {
    const segs = [];
    let vis = 0;
    let src = 0;
    const atomPlainLen = (node) => {
      try {
        const data = JSON.parse(node.getAttribute('data-mn-atom') || '{}');
        const lenOf = (n) => (n.text ? n.text.length : 0)
          + (n.children || []).reduce((a, c) => a + lenOf(c), 0);
        return lenOf(data);
      } catch (_) { return node.textContent.length; }
    };
    const walk = (node) => {
      if (node.nodeType === 3) {
        const len = node.textContent.replace(/\u200b/g, '').length;
        segs.push({ v0: vis, v1: vis + len, s0: src, s1: src + len });
        vis += len; src += len;
        return;
      }
      if (node.nodeType !== 1) return;
      if (node.classList && node.classList.contains('mn-atom')) {
        const vlen = node.textContent.length;
        const slen = atomPlainLen(node);
        segs.push({ v0: vis, v1: vis + vlen, s0: src, s1: src + slen, atom: true });
        vis += vlen; src += slen;
        return;
      }
      if (node.tagName === 'BR') {
        segs.push({ v0: vis, v1: vis + 1, s0: src, s1: src + 1 });
        vis += 1; src += 1;
        return;
      }
      const wrap = { CODE: '`', STRONG: '**', B: '**', EM: '*', I: '*', S: '~~', MARK: '==' }[node.tagName];
      if (node.tagName === 'A') {
        src += 1;
        for (const ch of node.childNodes) walk(ch);
        src += 2 + (node.getAttribute('href') || '').length + 1;
        return;
      }
      if (wrap) src += wrap.length;
      for (const ch of node.childNodes) walk(ch);
      if (wrap) src += wrap.length;
    };
    for (const ch of el.childNodes) walk(ch);
    let best = null;
    for (const seg of segs) {
      if (visPos >= seg.v0 && visPos <= seg.v1) best = seg;
    }
    if (!best) return src;
    if (best.atom) {
      return visPos * 2 <= best.v0 + best.v1 ? best.s0 : best.s1;
    }
    return best.s0 + (visPos - best.v0);
  }
  function stripSlash(el) {
    // 剥离整个斜杠令牌：从 '/' 所在位置起、令牌长度内的全部
    // 文字（斜杠审计 S1/S2：原版 token 模型整体剥离；只删 '/'
    // 会把过滤词残留在正文里落库）。位置与长度由输入监听在开
    // 面板时记在 dataset（块内任意位置可触发）；缺失时兜底用
    // 「块首到光标」。剥离结果记在 el.__mnStrip 供行内命令按
    // 偏移修正选区（选区是在剥离前捕获的）。
    // 入口③（顶栏钮开菜单，双态套用批）无令牌：唤起方
    // 预置 slashNone，此处直接不剥——否则下方回溯兜底
    // 会把正文里手打的 '/'（如日期 12/05）误作令牌吃掉。
    if (el.dataset.slashNone) {
      delete el.dataset.slashNone;
      el.__mnStrip = { pos: 0, len: 0, srcPos: 0, compTail: 0 };
      return;
    }
    let start = parseInt(el.dataset.slashPos || 'NaN', 10);
    let len = parseInt(el.dataset.slashLen || 'NaN', 10);
    if (isNaN(start) || isNaN(len) || start < 0 || len <= 0) {
      // 无令牌记录时按输入监听同口径在光标前找令牌；找不到就
      // 不剥离——旧兜底「块首到光标」会在无斜杠场景误删正文
      // （__mnInline 直调时实测吃掉首字、包裹整体偏移一字）。
      const c = caretInfo(el);
      const before = (el.innerText || '').replace(/\n$/, '').slice(0, c.offset);
      const at = before.lastIndexOf('/');
      if (at < 0 || /\s/.test(before.slice(at + 1))) {
        el.__mnStrip = { pos: 0, len: 0, srcPos: 0, compTail: 0 };
        return;
      }
      start = at;
      len = c.offset - at;
    }
    // 组字尾识别（fix/web-atomize-2red）：组字期间 input
    // 被 composing 守卫挡下、slashDetect 不跑，slashLen
    // 只记已上屏过滤词，未上屏组字文本（marked text）滞
    // 在令牌末与光标之间且不计入令牌长。已上屏过滤词恒
    // 经 slashDetect 计入 slashLen，故「令牌末→光标间无
    // 空白尾巴」即组字尾——它不是段内他文。分流按令牌
    // 外真内容判（fix/slash-insert-atom-mix）：段内已有
    // 他文/原子时组字尾只是过滤词，随令牌一并剥离、套
    // 用走原子同行混排（旧口径恒落块级骨架整行接管，
    // 真机/云端「文本/标题→引用→待办逐次整行替换」即
    // 此）；段内除令牌+组字尾无他文时维持旧口径落块级
    // 骨架保尾巴为正文。尾巴长度记 __mnStrip.compTail
    // 随套用消息透传 Rust（已剥离时记 0）。
    const compText = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const compTailText = compText.slice(start + len, caretInfo(el).offset);
    let compTail = compTailText && !/\s/.test(compTailText)
      ? compTailText.length : 0;
    let stripLen = len;
    if (compTail > 0) {
      const outside = compText.slice(0, start)
        + compText.slice(start + len + compTail);
      if (outside.trim()) {
        stripLen = len + compTail;
        mdNote('md链 组字尾随令牌剥离（段内有他文 tail=' + compTail
          + '）→ 套用走原子混排 bid=' + el.dataset.bid);
        compTail = 0;
      } else {
        mdNote('md链 组字尾在场（令牌后未上屏文本 tail=' + compTail
          + '）→ 套用落块级骨架不走原子 bid=' + el.dataset.bid);
      }
    }
    // start/len 为 innerText/mdTextUpto 坐标（空原子计 0）：
    // 删区间端点须同口径换算——rangePoint 坐标空原子计
    // 1 格，两口径在空原子（divider 等）前错位一格，
    // 令牌剥离删错字、'/' 残留（混排矩阵 divider×B 实证）。
    // 按可见文本游走（文本节点计长、ZWSP 剥除、BR 计 1）
    // 直接定位端点。
    const srcPos = srcOffsetOf(el, start);
    const total = (el.innerText || '').replace(/\n$/, '').length;
    const deleted = Math.max(0, Math.min(stripLen, total - start));
    if (deleted > 0) {
      const textPoint = (off) => {
        let rem = off;
        const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
        let n;
        let last = null;
        while ((n = walker.nextNode())) {
          if (n.nodeType === 3) {
            last = n;
            const vis = n.textContent.replace(/\u200b/g, '');
            if (rem < vis.length) {
              let raw = 0;
              let seen = 0;
              while (raw < n.textContent.length && seen < rem) {
                if (n.textContent[raw] !== '\u200b') seen++;
                raw++;
              }
              return [n, raw];
            }
            if (rem === vis.length) {
              let raw = n.textContent.length;
              while (raw > 0 && n.textContent[raw - 1] === '\u200b') raw--;
              return [n, raw];
            }
            rem -= vis.length;
          } else if (n.tagName === 'BR') {
            if (rem === 0) return [n.parentNode, [...n.parentNode.childNodes].indexOf(n)];
            rem -= 1;
          }
        }
        return last ? [last, last.textContent.length] : [el, 0];
      };
      const [sn, so] = textPoint(start);
      const [en, eo] = textPoint(start + deleted);
      const range = document.createRange();
      range.setStart(sn, so);
      range.setEnd(en, eo);
      range.deleteContents();
    }
    el.__mnStrip = { pos: start, len: deleted, srcPos, compTail };
    delete el.dataset.slashPos;
    delete el.dataset.slashLen;
  }
  function setSel(panel, i) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    const n = ((i % items.length) + items.length) % items.length;
    items.forEach((x, k) => {
      x.classList.toggle('sel', k === n);
      // D-6/D-7：aria-selected 与面板 aria-activedescendant
      // 随导航同步（原版以 slashSelectedIndex 单源渲染，
      // Rust 侧 sel 是 DOM 态、由桥在此单点维护）
      x.setAttribute('aria-selected', k === n ? 'true' : 'false');
    });
    panel.setAttribute('aria-activedescendant', items[n].id);
    items[n].scrollIntoView({ block: 'nearest' });
  }
  function moveSel(panel, dir) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    let i = items.findIndex((x) => x.classList.contains('sel'));
    setSel(panel, i + dir);
  }
  function selEdge(panel, last) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    setSel(panel, last ? items.length - 1 : 0);
  }
  function collectSync() {
    const map = {};
    root.querySelectorAll('[data-bid]').forEach((el) => {
      // md 源编辑态由 mdText 消息单独同步（innerText），不走 HTML 同步
      if (el.dataset.btype === 'mdsrc') return;
      // 音乐输入胶囊的文本是占位/待解析 URL，不落模型（节点无 children）
      if (el.dataset.btype === 'musicInput') return;
      // 组字段落延后（S2 陷阱 1）：组字中 innerHTML 是未
      // 提交的组字中间态、绝不入模型；延后 ≠ 丢弃——
      // compositionend 重放 processInput、随后的 inputSync
      // 与下一拍全量自然收。设计 §1.4 记述的 data-ime-defer
      // 延后在代码中从未存在（全仓 grep 零命中），本段按
      // 其意图以宿主口径补齐：焦点恒在宿主、段落身份只能
      // 由组字起点段（compositionstart 锚点段）给出。
      if (composing && composingBid && el.dataset.bid === composingBid) {
        mnNote('sync defer composing bid=' + composingBid + ' src=editor-js-bridge');
        return;
      }
      map[el.dataset.bid] = el.innerHTML;
    });
    return map;
  }

  // ═══ 跨段选区（原生 Selection 单轨）═══
  // 原版 .editor-body 是单个 contentEditable 宿主，浏览器原生
  // 选区可跨任意块（拖拽 / Shift+方向 / Ctrl+A / 编程 Range 均
  // 已活体实测）。S2 游程宿主化后宿主内原生选区同样可跨段：
  // 跨段编辑守卫（S3）直读原生端点（nativeSpan）驱动
  // replaceRange；选区的生成（鼠标拖拽 / Shift+方向 /
  // 触摸手柄）与呈现自 S4 起归浏览器原生——逐块 CE 宿主时
  // 代的桥内虚拟选区（端点表 + CSS Custom Highlight 涂装 +
  // 拖拽接管 / Shift 跨块步进）整段退役。原生口径的作用域
  // 以宿主为界（= 本游程，W 登记口径；与原生线 D-2 同构）。
  // Ctrl/Cmd+A（2026-12-28 用户裁定跟随 DESIGN 焦点游
  // 程定版，与 iOS 同口径，取代全选全篇）：全选只认焦点
  // 所在文本游程——卡面/预览/源码/原子/列表宿主为界，
  // 行内原子不切界；双栏分界只是呈现切分、同一游程跨
  // 栏连续（栏界不切游程）。桥接管全选
  // （selectAllFocusRun），Range 架游程首/末单元外侧，
  // 复制/删除/覆打/粘贴全经 nativeSpan 守卫同认此范围
  // （视觉=生效范围）；斜杠面板开着不接管。
  const isSrcBlock = (el) => !!el && (el.dataset.btype === 'mdsrc' || el.dataset.btype === 'codeBlock' || el.dataset.btype === 'musicInput');
  // 块文走 mdTextUpto 源码坐标单点（<br> 计 \n、剥 ZWSP）：
  // Range.toString 丢换行，代码/mdsrc 多行复制粘连且与
  // 端点偏移坐标分叉（线 M 探针 E 实证）。
  function blockText(el) {
    try { return mdTextUpto(el, el, el.childNodes.length); }
    catch (_) { return el.textContent || ''; }
  }
  // 骨架 span 后的光标锚点（fix_heading_caret_jump）：落点
  // 恰在锁定骨架（标题/引用零宽标记）末尾时，端点不能停
  // 在 span 外的元素边界——其后无文本节点时 WebKit 无几何
  // 锚（range.getClientRects 为空、真机光标绘在行末），首
  // 字落入新建文本节点后光标才跳回行首。锚点恒落骨架后
  // 首个文本节点起点（正文在场即其首字前）；无文本节点
  // （空骨架）则建零宽空格锚节点——空文本节点同样无几何
  // （range.getClientRects 为空、真机光标不绘，用户
  // 2026-12-09 报三级标题插入无光标，WebKit 实测 rects
  // []；零宽空格锚 rect 高=行高，与 core 行内尾锚同机制）。
  // 零宽空格不入源码真值：mdTextUpto 偏移剥除、Rust 侧
  // normalize_md_src_text 落模型剥除，打字落其前、落点
  // 全程连续。
  // 元素后光标锚（fix_web_caret_cover_text 扩围同机制）：
  // 原子/标记面尾落点同骨架——停元素边界无几何锚，真机
  // Safari 按含原子面的行盒绘光标（约两倍行高、压续打
  // 首字，用户 2026-12-14 图）；锚恒落紧邻文本节点起点
  // （涂装尾锚 ZWSP/续打正文在场即用），紧邻是元素或无
  // 兄弟则建 ZWSP 锚——不越过相邻元素找文本（位置错位）。
  function caretAnchorAfterEl(elm) {
    let n = elm.nextSibling;
    while (n && n.nodeType === 3 && n.textContent === '') n = n.nextSibling;
    if (n && n.nodeType === 3) return [n, 0];
    const t = document.createTextNode('\u200b');
    elm.parentNode.insertBefore(t, elm.nextSibling);
    return [t, 0];
  }
  // 线 T 同根（插入后光标跳行首）与上同机制单源。
  function caretAnchorAfterSkel(span) { return caretAnchorAfterEl(span); }
  // 文本节点可见末尾的原始下标（尾随 ZWSP 锚之前）：
  // 可见偏移映射的规范落点恒在锚前——落锚后则空段落焦
  // 停锚后、打字把锚留在段首吃一次方向键（Home+→→ 只
  // 过一字），选区尾重建越锚把锚包进标记面（highlight
  // WRAPPED 实证，verify_live 3e24b7449e 五红定因）。
  function visEndOfTextNode(n) {
    let e = n.textContent.length;
    while (e > 0 && n.textContent[e - 1] === '\u200b') e--;
    return e;
  }
  // 元素前光标锚：紧邻文本节点可见末尾；紧邻元素/无兄弟
  // 建 ZWSP 锚落锚前（打字落锚前、原子前，偏移剥锚同口
  // 径）。旧口径落锚后 [t,1]：锚成可删字符，删空续打文
  // 后再退格先删隐形锚、光标坠元素边界绘行末（线 C，
  // 与 caretAnchorAfterEl 落锚前同口径整替）。
  function caretAnchorBeforeEl(elm) {
    let n = elm.previousSibling;
    while (n && n.nodeType === 3 && n.textContent === '') n = n.previousSibling;
    if (n && n.nodeType === 3) return [n, visEndOfTextNode(n)];
    const t = document.createTextNode('\u200b');
    elm.parentNode.insertBefore(t, elm);
    return [t, 0];
  }
  // 块内 UTF-16 偏移（口径同 caretInfo：文本长度 + <br> 计 1）
  // → Range 端点 [node, off]
  function rangePoint(el, off, forStart) {
    let rem = Math.max(0, off);
    let lastText = null;
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    let n;
    while ((n = walker.nextNode())) {
      if (n.nodeType === 3) {
        lastText = n;
        // 行内原子内部不落光标（ce=false 一格语义）：
        // 偏移落原子文本内时钳到近侧元素边界——落
        // span 内打字会改原子文本且回收丢弃（data-
        // mn-atom 为真值），边界落点打字入相邻文本。
        const atom = n.parentElement && n.parentElement.closest
          ? n.parentElement.closest('span.mn-atom') : null;
        if (atom && atom.parentNode && rem <= n.textContent.length) {
          return rem * 2 <= n.textContent.length
            ? caretAnchorBeforeEl(atom) : caretAnchorAfterEl(atom);
        }
        // 零宽光标锚不入源码坐标（mdTextUpto 剥除口径）：
        // 本映射须同口径跳锚计数、落点换回原始下标——
        // 旧口径计锚，骨架段斜杠剥离区间错位一格只删锚、
        // '/' 与组字尾末字残留（首行混排矩阵 E/J/K/A 实证）。
        const visLen = n.textContent.replace(/\u200b/g, '').length;
        if (rem < visLen) {
          let raw = 0;
          let seen = 0;
          while (raw < n.textContent.length && seen < rem) {
            if (n.textContent[raw] !== '\u200b') seen++;
            raw++;
          }
          return [n, raw];
        }
        if (rem === visLen) {
          // 空文原子（divider/image/gallery）占一格但文本
          // 长 0：其前文本末尾偏移与原子后偏移同值，规范
          // 落点取原子后（插入后光标在原子后、续打不落
          // 原子前）——继续游走到原子元素分支落其后边界。
          let sib = n.nextSibling;
          while (sib && sib.nodeType === 3 && sib.textContent === '') sib = sib.nextSibling;
          if (sib && sib.nodeType === 1 && sib.classList
              && sib.classList.contains('mn-atom') && sib.textContent === '') {
            rem = 0;
            continue;
          }
          // 落点恰在骨架 span 文本末尾（标题/引用空骨架
          // 光标居标记后）：端点须落 span 外边界——落
          // span 内打字会继承骨架样式，标题/引用骨架
          // font-size:0 致正文不可见（2026-12-08 全项
          // 量测实证：DOM 有字、截图空白）。
          const p = n.parentElement;
          if (p && p.classList && p.classList.contains('md-skel')
              && p.parentNode) {
            return caretAnchorAfterSkel(p);
          }
          // 行内标记元素尾偏移落元素外边界（混排矩阵样式
          // 丢根治）：偏移恰在 mark/code/strong/em/s 等面
          // 尾时，落面内会让续插的 B 嵌套进 A 面、涂装派
          // 生不成形。逐层上行到仍是标记且为父末子的面，
          // 落其后边界；面后无兄弟亦落父边界（续打不吸入）。
          if (p && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(p.tagName)
              && n === p.lastChild) {
            let outer = p;
            while (outer.parentElement && outer.parentElement !== el
                && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(outer.parentElement.tagName)
                && outer === outer.parentElement.lastChild) {
              outer = outer.parentElement;
            }
            if (forStart) {
              // 选区起点亲和入后文：落前一标记外边界会把
              // 零宽锚与后一标记面整段包进选区，打字替换
              // 时后一面被删、字被前一面吸入（混排矩阵
              // 样式丢B 实证）。起点改落偏移处首个可见
              // 文本节点（跳零宽锚节点）。
              const w2 = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
              let m;
              let past = false;
              while ((m = w2.nextNode())) {
                if (m === n) { past = true; continue; }
                if (!past) continue;
                const vis = m.textContent.replace(/\u200b/g, '');
                if (vis.length > 0) {
                  let raw = 0;
                  while (raw < m.textContent.length && m.textContent[raw] === '\u200b') raw++;
                  return [m, raw];
                }
              }
            }
            if (outer.parentNode) return caretAnchorAfterEl(outer);
          }
          return [n, visEndOfTextNode(n)];
        }
        rem -= visLen;
      } else if (n.classList && n.classList.contains('mn-atom')
          && n.textContent === '' && n.parentNode) {
        // 空文原子占一格：偏移 0（规范落原子后）/1 均锚
        // 原子后文本；更后偏移扣一格继续游走。
        if (rem <= 1) return caretAnchorAfterEl(n);
        rem -= 1;
      } else if (n.tagName === 'BR') {
        // BR 两侧同为元素边界无几何锚（扩大审计同族）。
        if (rem === 0) return caretAnchorBeforeEl(n);
        rem -= 1;
        if (rem === 0) return caretAnchorAfterEl(n);
      }
    }
    if (lastText) {
      const atom = lastText.parentElement && lastText.parentElement.closest
        ? lastText.parentElement.closest('span.mn-atom') : null;
      if (atom && atom.parentNode) return caretAnchorAfterEl(atom);
      return [lastText, visEndOfTextNode(lastText)];
    }
    // 空段无文本节点：元素边界 [el,0] 无几何锚（日志
    // focus boundary off=0 实证），建零宽锚落其首。
    const t = document.createTextNode('\u200b');
    el.appendChild(t);
    return [t, 0];
  }
  function posFromNode(el, node, off) {
    // 与 rangePoint 互逆的源码坐标（<br> 计 1）：旧口径
    // Range.toString() 不计 <br>，跨段选区端点回 Rust
    // 后与 plain_text 坐标分叉（fix_md_p0_fence_hr）。
    try { return mdTextUpto(el, node, off).length; } catch (_) { return 0; }
  }
  function nodeBlockEl(node) {
    if (!node) return null;
    const el = node.nodeType === 1 ? node : node.parentElement;
    return el && el.closest ? el.closest('[data-bid]') : null;
  }
  // 文档条目序列（线 M）：allUnits 展开为文本（[data-bid]
  // 本体）/预览（.md-hit，bids 可多块）/原子（.blk-wrap）
  // 条目。文本+预览 bid 恒是模型可编辑单元、可作
  // replaceRange 端点；原子只入呈现与复制、删除存活归
  // K5。端点映射/排序/序列化共用此序列单点。
  const DOC_END_OFF = 1000000000;
  function docEntries() {
    const out = [];
    for (const unit of allUnits()) {
      if (unit.classList && unit.classList.contains('md-hit')) {
        out.push({ el: unit, unit, kind: 'preview',
          bids: (unit.dataset.bids || '').split(',').filter(Boolean) });
      } else if (unit.getAttribute('data-wrapbid')) {
        out.push({ el: unit, unit, kind: 'atomic',
          bids: [unit.getAttribute('data-wrapbid')] });
      } else {
        const inners = unit.dataset && unit.dataset.bid
          ? [unit] : Array.from(unit.querySelectorAll('[data-bid]'));
        if (!inners.length) {
          const bids = unitBids(unit);
          if (bids) out.push({ el: unit, unit, kind: 'atomic', bids });
          continue;
        }
        for (const inner of inners) {
          out.push({ el: inner, unit, kind: 'text', bids: [inner.dataset.bid] });
        }
      }
    }
    return out;
  }
  function entryIndexOfBid(entries, bid) {
    return entries.findIndex((e) => e.bids.indexOf(bid) >= 0);
  }
  // 自 from 起沿 dir 找首个指定 kind 条目（文本端点归位）。
  function entryAt(entries, from, dir, kinds) {
    for (let i = from; i >= 0 && i < entries.length; i += dir) {
      if (kinds.indexOf(entries[i].kind) >= 0) return entries[i];
    }
    return null;
  }
  // 预览面内端点的源码偏移（data-src 标注单源，节点形）：
  // 拖选落预览文中间按标注段+段内长映射不整块吞；无标
  // 注回 null 按整块边归位。列表组多 bid 不走此路。
  function previewSrcOffsetAt(hit, node, off) {
    let el = node.nodeType === 1 ? node : node.parentElement;
    while (el && el !== hit) {
      if (el.dataset && el.dataset.srcStart !== undefined) {
        const s = parseInt(el.dataset.srcStart, 10);
        const e2 = parseInt(el.dataset.srcEnd, 10);
        if (!Number.isFinite(s) || !Number.isFinite(e2) || e2 < s) return null;
        const intra = document.createRange();
        intra.selectNodeContents(el);
        try { intra.setEnd(node, off); } catch (_) { return null; }
        // 段内长逐文本节点计（<br> 计 1，与 canvas 同口径；
        // Range 文本长不计 br、与源码坐标分叉 §77）。
        let intraLen = 0;
        const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
        let tn;
        while ((tn = walker.nextNode())) {
          if (!intra.intersectsNode(tn)) {
            if (intraLen > 0) break;
            continue;
          }
          if (tn.nodeType === 3) {
            intraLen += tn === intra.endContainer ? intra.endOffset : tn.textContent.length;
          } else if (tn.tagName === 'BR') intraLen += 1;
          if (tn === intra.endContainer) break;
        }
        return s + Math.min(intraLen, e2 - s);
      }
      el = el.parentElement;
    }
    return null;
  }
  function pointRange(node, off) {
    const r = document.createRange();
    try { r.setStart(node, off); } catch (_) { return null; }
    r.collapse(true);
    return r;
  }
  // 选区端点 → 语义端点：文本条目内按 posFromNode 源码
  // 坐标；预览/原子内或条目之间（全选 Range 架单元外侧）
  // 按角色归位——起点归后首文本条目首、终点归前末文本
  // 条目尾（DOC_END_OFF 哨兵，模型 split 钳块尾）。
  // 条目尾偏移：文本取块文实长（空尾随段 @0 触发模型终点
  // 段首归一保留尾随段 K5d/e）；预览源长不在 DOM 取哨兵。
  const entryEndOff = (e) => (e.kind === 'text' ? blockText(e.el).length : DOC_END_OFF);
  function mapDocPoint(node, off, isStart, entries) {
    if (!node || !root.contains(node)) return null;
    const bEl = nodeBlockEl(node);
    if (bEl && bEl.isContentEditable) {
      const i = entryIndexOfBid(entries, bEl.dataset.bid);
      if (i >= 0 && entries[i].kind === 'text') {
        return { bid: bEl.dataset.bid, off: posFromNode(bEl, node, off) };
      }
    }
    const pt = pointRange(node, off);
    if (!pt) return null;
    for (let i = 0; i < entries.length; i++) {
      const e = entries[i];
      const er = document.createRange();
      er.selectNodeContents(e.el);
      if (pt.compareBoundaryPoints(Range.START_TO_START, er) < 0) {
        const t = isStart
          ? entryAt(entries, i, 1, ['text', 'preview'])
          : entryAt(entries, i - 1, -1, ['text', 'preview']);
        if (!t) return null;
        return isStart ? { bid: t.bids[0], off: 0 }
          : { bid: t.bids[t.bids.length - 1], off: entryEndOff(t) };
      }
      if (pt.compareBoundaryPoints(Range.START_TO_END, er) <= 0) {
        if (e.kind === 'preview' && e.bids.length === 1) {
          const srcOff = previewSrcOffsetAt(e.el, node, off);
          if (srcOff !== null) return { bid: e.bids[0], off: srcOff };
        }
        if (e.kind === 'preview' || e.kind === 'text') {
          return isStart ? { bid: e.bids[0], off: 0 }
            : { bid: e.bids[e.bids.length - 1], off: entryEndOff(e) };
        }
        const t = isStart
          ? entryAt(entries, i + 1, 1, ['text', 'preview'])
          : entryAt(entries, i - 1, -1, ['text', 'preview']);
        if (!t) return null;
        return isStart ? { bid: t.bids[0], off: 0 }
          : { bid: t.bids[t.bids.length - 1], off: entryEndOff(t) };
      }
    }
    const t = entryAt(entries, entries.length - 1, -1, ['text', 'preview']);
    return t ? { bid: t.bids[t.bids.length - 1], off: entryEndOff(t) } : null;
  }
  // 原生选区的锚/焦两端（bid + UTF-16 偏移）：先按文档
  // 序定起/终角色再逐端映射（反向选区锚为终点），a/f
  // 保持原锚/焦方位。
  function nativeEnds() {
    const sel = window.getSelection();
    if (!sel.rangeCount || !sel.anchorNode || !sel.focusNode) return null;
    const entries = docEntries();
    if (!entries.length) return null;
    const aPt = pointRange(sel.anchorNode, sel.anchorOffset);
    const fPt = pointRange(sel.focusNode, sel.focusOffset);
    if (!aPt || !fPt) return null;
    const aIsStart = aPt.compareBoundaryPoints(Range.START_TO_START, fPt) <= 0;
    const a = mapDocPoint(sel.anchorNode, sel.anchorOffset, aIsStart, entries);
    const f = mapDocPoint(sel.focusNode, sel.focusOffset, !aIsStart, entries);
    if (!a || !f) return null;
    return { a, f, collapsed: sel.isCollapsed };
  }
  function placeNativeAt(pos) {
    let el = root.querySelector('[data-bid="' + pos.bid + '"]');
    let off = pos.off;
    if (!el || !el.isContentEditable) {
      // 预览/原子端点无可编辑落点：落相邻可编辑条目
      // （块首端点取后条目首、块尾端点取前条目尾），
      // 焦点与光标同宿主；无可编辑条目则收拢在条目边。
      const entries = docEntries();
      const i = entryIndexOfBid(entries, pos.bid);
      if (i < 0) return;
      const cand = (off === 0
        ? entryAt(entries, i + 1, 1, ['text'])
        : entryAt(entries, i - 1, -1, ['text']))
        || entryAt(entries, i + 1, 1, ['text'])
        || entryAt(entries, i - 1, -1, ['text']);
      if (!cand) {
        const r = document.createRange();
        if (off === 0) r.setStartBefore(entries[i].unit);
        else r.setStartAfter(entries[i].unit);
        r.collapse(true);
        const sel0 = window.getSelection();
        sel0.removeAllRanges();
        sel0.addRange(r);
        return;
      }
      el = cand.el;
      off = off === 0 ? 0 : DOC_END_OFF;
    }
    focusHost(el);
    const p = rangePoint(el, off);
    const r = document.createRange();
    r.setStart(p[0], p[1]);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
  }
  // 选区锚规范化单点（线 C，2026-12-15 真机 Safari 复现：
  // 行首引用原子后打字光标盖字、删空续打文后光标跳行末
  // 右缘）。线 T/V/Y 只治程序落点（rangePoint 恒文本锚），
  // 浏览器原生生成的折叠选区不在其内：点按原子后空白
  // Safari/WebKit 落 [ZWSP 锚,1]（锚后），续打文落锚后、
  // 光标亲和贴原子面绘盖字；删空后再退格删掉隐形 ZWSP
  // 本体，锚坠 [段落 DIV,1] 元素边界无几何锚，Safari
  // 按行盒绘行末（桌面 WebKit 实测 del-5 anchorType=1
  // nRects=0 复刻）。原生删除/方向键/caretRangeFromPoint
  // 同可产元素边界或原子内锚。规范化三形态恒回文本锚：
  // ①元素边界→posFromNode+rangePoint 同坐标重落；②原子/
  // 骨架面内文本锚→同坐标 rangePoint 钳近侧面外；③光标
  // 恰在 ZWSP 锚后→移锚前（锚不可删、续打恒落锚前与
  // 程序落点同形）。非折叠选区（整选原子）/源码态块/组
  // 字中不干预；决策经 mnNote 记 Diag（形态+坐标+矩形）。
  let caretNormBusy = false;
  function normalizeCaretAnchor(why, force) {
    if (caretNormBusy || (composing && !force)) return false;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.isCollapsed || !sel.anchorNode) return false;
    const an = sel.anchorNode;
    if (!root.contains(an)) return false;
    let el = nodeBlockEl(an);
    if (!el && an.nodeType === 1 && an.classList && an.classList.contains('run-host')) {
      const kid = an.childNodes[Math.min(sel.anchorOffset, an.childNodes.length - 1)];
      el = kid ? nodeBlockEl(kid) : null;
    }
    if (!el || !el.isContentEditable || isSrcBlock(el)) return false;
    const host = hostOf(el);
    if (!host || document.activeElement !== host) return false;
    let pn = null, po = 0, form = null;
    if (an.nodeType === 1) {
      form = 'boundary';
      // 锚在 el 祖先（run-host）边界时 posFromNode 永不
      // 命中锚、误计整段长落段尾（重渲摘节点后选区收拢
      // 宿主边界、插入/粘贴后光标跳段尾/上行实证）：按
      // 边界点与 el 内容的文档序定偏移——el 前为 0、el
      // 后为全文长、el 内同旧口径。
      let off;
      if (an !== el && an.contains(el)) {
        const pt = pointRange(an, sel.anchorOffset);
        const er = document.createRange();
        er.selectNodeContents(el);
        off = !pt || pt.compareBoundaryPoints(Range.START_TO_START, er) <= 0
          ? 0 : blockText(el).length;
      } else {
        off = posFromNode(el, an, sel.anchorOffset);
      }
      [pn, po] = rangePoint(el, off);
    } else if (an.nodeType === 3) {
      const face = an.parentElement && an.parentElement.closest
        ? an.parentElement.closest('span.mn-atom, .md-skel') : null;
      if (face && el.contains(face)) {
        form = 'in-face';
        const off = posFromNode(el, an, sel.anchorOffset);
        [pn, po] = rangePoint(el, off);
      } else if (sel.anchorOffset > 0 && an.textContent[sel.anchorOffset - 1] === '\u200b') {
        form = 'after-zwsp';
        po = sel.anchorOffset;
        while (po > 0 && an.textContent[po - 1] === '\u200b') po--;
        pn = an;
      } else if (an.textContent === '') {
        form = 'empty-text';
        const off = posFromNode(el, an, 0);
        [pn, po] = rangePoint(el, off);
      }
    }
    if (!form || (pn === an && po === sel.anchorOffset)) return false;
    const fromOff = sel.anchorOffset;
    caretNormBusy = true;
    try {
      const r = document.createRange();
      r.setStart(pn, po);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
      const rects = r.getClientRects();
      const b = rects && rects.length ? rects[0] : null;
      mnNote('caret anchor normalize why=' + why + ' form=' + form
        + ' bid=' + el.dataset.bid + ' from=' + an.nodeName + '@' + fromOff
        + ' rect=' + (b ? Math.round(b.left) + ',' + Math.round(b.top)
          + ' h=' + Math.round(b.height) : 'none'));
    } finally { caretNormBusy = false; }
    return true;
  }
  // 输入前规范化（捕获相先于各 beforeinput 守卫）：点按
  // 落锚后/边界后首字输入前先回文本锚，续打不落锚后、
  // 删除不先删隐形锚。组字中 beforeinput 是 IME 自有，
  // 不干预（组字起点由 compositionstart 钩规范化）。
  // 事件 isComposing 在部分 Safari 组字更新拍可为 false，
  // inputType 带 Composition 的一律按组字自有放行——误
  // 规范化会动 marked text 选区（九宫格组词光标压字
  // 排查同族守卫，fix_web_ime_composition_caret）。
  root.addEventListener('beforeinput', (e) => {
    if (!e.isComposing && !/Composition/.test(e.inputType || '')) {
      normalizeCaretAnchor('beforeinput:' + e.inputType);
    }
  }, true);
  // 组字锚摘除（fix_web_ime_composition_caret，用户真机
  // 2026-12-15 九宫格拼音组词预览：混排引用原子后长拼
  // 音折行，蓝光标压第二行末字字形中间、差一字）。桌面
  // Chromium CDP 真组字与 WebKit 合成组字同景均不复现
  // （光标恒贴末字右缘），差异面只剩 iOS Safari IME：
  // marked text 与尾随 ZWSP 锚同居一文本节点时，Safari
  // 组字选区/光标亲和把 ZWSP 计入组字尾、光标绘在末字
  // 之前。机制整替：组字开始即摘除光标正后方的 ZWSP 锚
  // （marked 节点不带尾锚、与普通文本组字同形），组字
  // 结束节点仍空（取消组字）才恢复锚保几何落点；已上
  // 屏文本自身即锚、不恢复。摘除只动锚字符本身、光标
  // 偏移不变；决策记 Diag 供真机日志判读。
  // 摘锚覆盖面整替（2026-12-23 超长组字偶发盖字通读
  // 定因）：旧口径只认折叠光标同文本节点正后方一字为
  // ZWSP，以下形态全漏网、marked text 尾仍紧邻锚：
  // ①光标在前一文本节点末尾、锚是独立后兄弟节点
  // （caretAnchorAfterEl 建锚形）；②元素边界光标在锚
  // 节点之前（源码态块 normalize 不干预）；③非折叠
  // 选区组字替换、锚在选区终点之后；④双 ZWSP 锚只
  // 摘一字。整替为下游相邻锚全摘：自组字落点（折叠
  // 光标 / 选区终点）沿文档序向后，紧邻的 ZWSP 串
  // （跨空文本节点）全摘，遇可见字/原子/BR 即止——
  // 锚与 marked 之间隔可见内容时不属尾锚、不动。
  let compAnchorRemoved = [];
  let compAnchorParent = null;
  function detachCompAnchor() {
    compAnchorRemoved = [];
    compAnchorParent = null;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.anchorNode) return;
    const range = sel.getRangeAt(0);
    const caretNode = range.endContainer;
    const caretOff = range.endOffset;
    if (!root.contains(caretNode)) return;
    const el = nodeBlockEl(caretNode);
    if (!el) return;
    // 下游相邻 ZWSP 串收集：游走块内文本/元素，跳过
    // 落点之前的节点；落点后首个可见字或元素（原子/
    // BR/骨架）即止，空文本节点穿透。
    const walker = document.createTreeWalker(
      el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    const pt = pointRange(caretNode, caretOff);
    if (!pt) return;
    let n;
    const runs = [];
    while ((n = walker.nextNode())) {
      if (n !== caretNode) {
        const nr = document.createRange();
        nr.selectNodeContents(n);
        // 整节点在落点之前/恰止于落点：非下游，跳过。
        if (nr.compareBoundaryPoints(Range.END_TO_START, pt) <= 0) continue;
        // 落点的祖先元素不是隔断面，穿透看其内下游。
        if (n.nodeType === 1 && n.contains(caretNode)) continue;
      }
      if (n.nodeType === 1) {
        if (n === caretNode) continue;
        // 落点后首个元素即隔断（原子/BR/骨架/标记面）：
        // 其后锚不与 marked 相邻，不摘。
        break;
      }
      const from = n === caretNode ? caretOff : 0;
      let i = from;
      while (i < n.textContent.length && n.textContent[i] === '\u200b') i++;
      if (i > from) runs.push({ node: n, at: from, count: i - from });
      if (i < n.textContent.length) break;
    }
    if (!runs.length) return;
    for (const run of runs) {
      compAnchorRemoved.push({ node: run.node, at: run.at,
        count: run.count, host: run.node.parentNode,
        next: run.node.nextSibling });
      // deleteData 而非 data 整赋：整赋会把节点内选区复
      // 位到 0（双引擎探针实证，文本尾锚组字落段首）。
      run.node.deleteData(run.at, run.count);
    }
    // br 占位只许真空段：锚节点是块的唯一直接子节点
    // （光标在其内或其前元素边界同形，空块组字丢选区）。标题骨架形态块内只有一个
    // .md-heading-line 包裹 span（内含 md-skel + 独立
    // ZWSP 锚节点），旧判据只看块子节点数=1 把它误判
    // 空段：锚换 br 后选区复位到包裹 span 起点（骨架
    // 之前），marked text 落段首、首段上屏丢失
    // （bc-ime-confirm 回归实证）。嵌套形态摘后留空文
    // 本节点、光标原地不动，与原子后锚同形，IME 附着
    // 该节点组字。
    const only = runs.length === 1 ? runs[0].node : null;
    const brForm = !!only && sel.isCollapsed
      && only.data === '' && only.parentNode === el
      && el.childNodes.length === 1;
    if (brForm) {
      // 空段唯一内容摘后只剩空文本节点：Chromium IME
      // 在其上/空块上组字丢选区（探针实证），换 br 占
      // 位让 IME 附着（marked 落 br 前），结束恢复重
      // 建锚节点。
      compAnchorParent = only.parentNode;
      compAnchorRemoved = [];
      only.replaceWith(document.createElement('br'));
      const r = document.createRange();
      r.setStart(compAnchorParent, 0);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    }
    mnNote('ime caret anchor detach bid=' + el.dataset.bid
      + ' off=' + caretOff
      + ' runs=' + runs.length
      + ' count=' + runs.reduce((a, r2) => a + r2.count, 0)
      + ' form=' + (brForm ? 'br' : 'node')
      + ' src=editor-selection');
  }
  function restoreCompAnchor(e) {
    const removed = compAnchorRemoved;
    const parent = compAnchorParent;
    compAnchorRemoved = [];
    compAnchorParent = null;
    const sel = window.getSelection();
    if (parent && root.contains(parent)) {
      // br 占位恒摘（上屏后残留会入同步 HTML 成尾换行）。
      parent.querySelectorAll(':scope > br').forEach((b) => b.remove());
      if (parent.textContent.replace(/\u200b/g, '') !== '') {
        mnNote('ime caret anchor restore skip committed src=editor-js-bridge');
        return;
      }
      const t = document.createTextNode('\u200b');
      parent.insertBefore(t, parent.firstChild);
      if (sel && sel.anchorNode && parent.contains(sel.anchorNode)) {
        const r = document.createRange();
        r.setStart(t, 0);
        r.collapse(true);
        sel.removeAllRanges();
        sel.addRange(r);
      }
      mnNote('ime caret anchor restore empty src=editor-selection');
      return;
    }
    if (!removed.length) return;
    // 上屏/取消以 compositionend data 为准：非空 = 已上
    // 屏（落点文本自身即锚），不在空节点/原位再塞 ZWSP
    // 分隔正文；空 = 取消，逐串原位恢复锚保几何落点。
    if (e && e.data) {
      mnNote('ime caret anchor restore skip committed dataLen=' + e.data.length + ' src=editor-js-bridge');
      return;
    }
    let caretBack = null;
    for (const rec of removed) {
      const zwsp = '\u200b'.repeat(rec.count);
      if (root.contains(rec.node)) {
        // 节点仍在：原位回填（取消后节点可含恢复的原文
        // 本，偏移钳到节点长内）。光标在该节点恢复点之
        // 后才回锚前（空节点取消形态光标恒在恢复点）。
        const at = Math.min(rec.at, rec.node.data.length);
        rec.node.insertData(at, zwsp);
        if (sel && sel.anchorNode === rec.node && sel.anchorOffset >= at) {
          caretBack = [rec.node, at];
        }
      } else if (rec.host && root.contains(rec.host)) {
        // 锚节点已被引擎摘出（取消删空）：按摘除时记录
        // 的父/后兄弟原位重建，光标在该父内才回锚前
        // （失焦提交路径光标已去他处，不抢）。
        const t = document.createTextNode(zwsp);
        rec.host.insertBefore(t,
          rec.next && rec.next.parentNode === rec.host ? rec.next : null);
        if (sel && sel.anchorNode && rec.host.contains(sel.anchorNode)) {
          caretBack = [t, 0];
        }
      }
    }
    if (caretBack && sel) {
      const r = document.createRange();
      r.setStart(caretBack[0], caretBack[1]);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    }
    mnNote('ime caret anchor restore empty runs=' + removed.length
      + ' src=editor-selection');
  }
  // 端点排序（文档序 = docEntries 阅读序，左栏后右栏）：
  // 原生跨段选区（nativeSpan）的唯一排序点，不另立第二套。
  // 同条目（列表组预览多 bid）先比 bid 序再比偏移。
  function orderPair(a, f) {
    const entries = docEntries();
    const ai = entryIndexOfBid(entries, a.bid);
    const fi = entryIndexOfBid(entries, f.bid);
    if (ai < 0 || fi < 0) return null;
    if (ai !== fi) return ai < fi ? [a, f] : [f, a];
    const ab = entries[ai].bids.indexOf(a.bid);
    const fb = entries[fi].bids.indexOf(f.bid);
    if (ab !== fb) return ab < fb ? [a, f] : [f, a];
    return a.off <= f.off ? [a, f] : [f, a];
  }
  // 选区是否越出首/末文档单元（全选 Range 形）：单文本
  // 条目篇跨段判定与边缘原子并入复制共用。
  function rangeBeyondDoc(side) {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return false;
    const units = allUnits();
    if (!units.length) return false;
    const r = sel.getRangeAt(0);
    const ur = document.createRange();
    ur.selectNodeContents(side === 'start' ? units[0] : units[units.length - 1]);
    return side === 'start'
      ? r.compareBoundaryPoints(Range.START_TO_START, ur) < 0
      : r.compareBoundaryPoints(Range.END_TO_END, ur) > 0;
  }
  // 原生跨段选区（S3 守卫驱动源，选区读面单点）：语义端
  // 点不同段给出 {a, f, ord}。全选形（Range 越出首/末
  // 文档单元）内部块（含源码/预览/原子）随端点入选不
  // 钳制；手动跨段选区越过源码态块（codeBlock/mdsrc/
  // musicInput）仍钳到其近侧文本条目末尾——源码块内容
  // 是瞬时编辑态、手动覆打不得静默吞块（probe_run_host
  // §8 锁；全选退役钳制时误伤手动面，2026-12-22 L1
  // 两红定因恢复分面）。null = 无选区/折叠/端点不在
  // 条目列/同段未越界（块内归原生）。
  function nativeSpan() {
    const ends = nativeEnds();
    if (!ends || ends.collapsed) return null;
    if (ends.a.bid === ends.f.bid
      && !rangeBeyondDoc('start') && !rangeBeyondDoc('end')) return null;
    let ord = orderPair(ends.a, ends.f);
    if (!ord) return null;
    const fullDoc = rangeBeyondDoc('start') && rangeBeyondDoc('end');
    if (!fullDoc) {
      const entries = docEntries();
      const si = entryIndexOfBid(entries, ord[0].bid);
      const ei = entryIndexOfBid(entries, ord[1].bid);
      for (let i = si + 1; i < ei; i++) {
        if (entries[i].kind === 'text' && isSrcBlock(entries[i].el)) {
          const prev = entryAt(entries, i - 1, -1, ['text']);
          if (prev) {
            const bid = prev.bids[prev.bids.length - 1];
            ord = [ord[0], { bid, off: blockText(prev.el).length }];
          }
          break;
        }
      }
    }
    return { a: ends.a, f: ends.f, ord };
  }
  // 全选焦点游程接管单点（2026-12-28 裁定）：自焦点条
  // 目向两侧扩至游程界——文本条目连续（双栏分界不切，
  // 同一游程跨栏同选）；预览/原子条目、源码态块、列表
  // 宿主为界（焦点在界内只选本条目/本列表宿主）。Range
  // 架游程首/末单元外侧，消费经 nativeSpan 同认此范围。
  // 选区绘制面同步（生产端测 2026-12-22 分叉定因）：
  // .atomic/.md-preview 常态 user-select:none 防点按/拖拽
  // 抢选，全篇 Range 虽逐块相交（探针 intersects 全过）
  // 浏览器却不给 none 面绘高亮——真路径只见段落高亮。
  // 跨块选区（nativeSpan/全选形）在场时给 editor-body
  // 加 mn-doc-selected 放开绘制，选区收起/回块内即撤，
  // 常态点按语义不变。
  function syncDocSelPaint() {
    const body = root.querySelector('.editor-body');
    if (!body) return;
    // 组字期恒撤涂装类（2026-12-23 通读判别）：全选后
    // 直接组字时类残留到 selectionchange 才撤，marked
    // text 非折叠选区被 ::selection 背景盖预览；组字
    // 本体不需跨块绘制放开，结束拍 selectionchange 重
    // 同步。compositionstart 钩同拍直调本函数清残留。
    if (composing) { body.classList.remove('mn-doc-selected'); return; }
    const sel = window.getSelection();
    const on = !!sel && !!sel.rangeCount && !sel.isCollapsed
      && (rangeBeyondDoc('start') || rangeBeyondDoc('end') || !!nativeSpan());
    body.classList.toggle('mn-doc-selected', on);
  }
  function selectAllFocusRun(el) {
    const entries = docEntries();
    if (!entries.length) return false;
    // 焦点条目：显式 el（编辑框提交后回传宿主段/预览面）
    // 优先，次选区锚点段，再活动宿主内首段。
    let focusEl = el && el.closest ? el : null;
    if (!focusEl) {
      const sel0 = window.getSelection();
      if (sel0 && sel0.anchorNode && root.contains(sel0.anchorNode)) {
        focusEl = nodeBlockEl(sel0.anchorNode)
          || (sel0.anchorNode.nodeType === 1
            ? sel0.anchorNode.closest('.md-hit') : null);
      }
    }
    if (!focusEl && document.activeElement
        && root.contains(document.activeElement)) {
      focusEl = nodeBlockEl(document.activeElement)
        || document.activeElement.querySelector('[data-bid]');
    }
    let fi = -1;
    if (focusEl) {
      const bid = focusEl.dataset && focusEl.dataset.bid;
      const bids = focusEl.dataset && focusEl.dataset.bids;
      fi = entries.findIndex((e) => (bid && e.bids.indexOf(bid) >= 0)
        || (bids && e.el === focusEl));
    }
    if (fi < 0) fi = entries.findIndex((e) => e.kind === 'text');
    if (fi < 0) return false;
    const hostKind = (e) => {
      const h = e.el.closest ? e.el.closest('[contenteditable]') : null;
      if (!h) return 'none';
      if (h.classList.contains('list-wrap')) return 'list:' + (h.dataset.bid || '');
      return 'run';
    };
    const isCardFace = (e) => e.el.dataset && e.el.dataset.btype === 'callout';
    const inRun = (e, ref) => e.kind === 'text' && !isSrcBlock(e.el) && !isCardFace(e)
      && hostKind(e) === hostKind(ref);
    let lo = fi;
    let hi = fi;
    const fe = entries[fi];
    if (fe.kind === 'text' && !isSrcBlock(fe.el) && !isCardFace(fe)) {
      while (lo > 0 && inRun(entries[lo - 1], fe)) lo--;
      while (hi + 1 < entries.length && inRun(entries[hi + 1], fe)) hi++;
    }
    const firstText = entries.slice(lo, hi + 1).find((e) => e.kind === 'text');
    if (firstText) focusHost(firstText.el);
    else if (fe.el.focus) fe.el.focus();
    const r = document.createRange();
    r.setStartBefore(entries[lo].unit);
    r.setEndAfter(entries[hi].unit);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    syncDocSelPaint();
    mdNote('sel select-all scope a=' + entries[lo].bids[0]
      + ' f=' + entries[hi].bids[entries[hi].bids.length - 1]
      + ' blocks=' + (hi - lo + 1) + '/' + entries.length
      + ' src=editor-selection');
    return true;
  }
  // 条目复制文本单点：文本取块文（源码态即源码）、预览取
  // 渲染文（W1 口径）、原子取卡面文；分隔（预览/真型）回
  // '---' 不丢块，胶囊占位与无文原子回空串跳过。
  function entryText(e) {
    if (e.kind === 'text') return blockText(e.el);
    if (e.kind === 'atomic') {
      if (e.el.dataset.wtype === 'divider') return '---';
      if (e.el.querySelector('.music-input-pill')) return '';
      // 占位引导文（长按编辑添加/加载中）是 UI 铬非内容，
      // 逐行剔除不入复制（探针 D/F 实证）。
      let t = (e.el.innerText || '').trim();
      e.el.querySelectorAll('.atomic-placeholder').forEach((ph) => {
        const p = (ph.innerText || '').trim();
        if (p) {
          t = t.split('\n').filter((line) => line.trim() !== p).join('\n').trim();
        }
      });
      return t;
    }
    const t = (e.el.innerText || '').trim();
    if (e.kind === 'preview' && !t && e.el.querySelector('hr')) return '---';
    return t;
  }
  // 已排序端点间逐条目文本；crossedHit = 含预览渲染文
  // （dragstart 覆写判据）。边缘原子仅选区越出首/末单元
  // （全选形）才并入，普通跨段不误并选区外原子文。
  function spanPartsEx(ord) {
    const s = ord[0];
    const en = ord[1];
    const entries = docEntries();
    const si = entryIndexOfBid(entries, s.bid);
    const ei = entryIndexOfBid(entries, en.bid);
    if (si < 0 || ei < 0) return { parts: [], crossedHit: false };
    const from = rangeBeyondDoc('start') ? 0 : si;
    const to = rangeBeyondDoc('end') ? entries.length - 1 : ei;
    const parts = [];
    let crossedHit = false;
    for (let i = from; i <= to; i++) {
      const e = entries[i];
      if (e.kind === 'preview') crossedHit = true;
      let t = entryText(e);
      if (e.kind === 'text') {
        const fromOff = i === si && e.bids[0] === s.bid ? s.off : 0;
        const toOff = i === ei && e.bids[0] === en.bid ? en.off : t.length;
        t = t.slice(fromOff, toOff);
      } else if (e.kind === 'atomic' && !t) {
        continue;
      }
      // 预览条目不按源码偏移切渲染文（坐标系不同）：端点
      // 落预览恒整块入选（全选端点 0/尾哨兵），与删除面
      // 模型层整块消费对称。
      parts.push(t);
    }
    return { parts, crossedHit };
  }
  function spanParts(ord) {
    return spanPartsEx(ord).parts;
  }
  // 跨预览块选区的拖放序列化（fix_selection_serialization）：
  // 原生 Selection.toString() 跨 contenteditable 宿主剪掉
  // 预览块（且只剩锚宿主段），产品内无消费方——复制/剪切
  // 两路（keydown + cut/copy 事件）全经 spanText 全量；唯
  // 已成形选区的原生文本拖放由浏览器填充 dataTransfer，
  // 是该剪损唯一的用户可达面。跨预览块时以 spanParts 同
  // 口径覆写 plain + html（逐段 div、转义后段内换行转
  // <br>）；未跨预览块返回 null 放行原生数据（富文本
  // html 保真不降级）。
  function spanDragData(ord) {
    const ex = spanPartsEx(ord);
    if (!ex.crossedHit) return null;
    const esc = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    return {
      text: ex.parts.join('\n'),
      html: ex.parts.map((p) => '<div>' + (esc(p).replace(/\n/g, '<br>') || '<br>') + '</div>').join(''),
    };
  }
  // 原生跨段选区的文本：段间单 '\n'——原生线 D-1 裁定的段
  // 间真值（与浏览器对原生跨段选区的纯文本序列化同口
  // 径）。虚拟选区时代的 '\n\n' 拼接已随 S4 退役消失，全
  // 仓复制口径单点于此。
  function spanText(ord) {
    return spanParts(ord).join('\n');
  }
  function copySpan(span) {
    // 全篇选区复制走块载荷 v2（跨端 B）：块节点
    // 真值在 Rust，op 回调 __mnClipWriteBlocks。
    if (clipSpanIsDocWide(span)) {
      dioxus.send(JSON.stringify({ op: 'copyBlocks' }));
      return;
    }
    const t = spanText(span.ord);
    // 含原子跨段复制（I5）：ClipboardItem 双通道
    // （web 自定义 MIME + html 载体 + plain），不
    // 支持的引擎逐级回落 html/plain、纯文本。
    const payload = clipPayloadFromSelection();
    if (payload && navigator.clipboard && navigator.clipboard.write
      && typeof ClipboardItem !== 'undefined') {
      const json = JSON.stringify(payload);
      const items = {
        'text/plain': new Blob([payload.plain], { type: 'text/plain' }),
        'text/html': new Blob([clipHtmlCarrier(payload)], { type: 'text/html' }),
      };
      items['web ' + CLIP_MIME] = new Blob([json], { type: CLIP_MIME });
      navigator.clipboard.write([new ClipboardItem(items)])
        .then(() => mnNote('clip copy structured atoms=' + payload.atoms
          + ' plainLen=' + payload.plain.length + ' via=clipboard-item'))
        .catch(() => {
          delete items['web ' + CLIP_MIME];
          navigator.clipboard.write([new ClipboardItem(items)])
            .catch((e) => mnErr('clipboard', e));
        });
      return;
    }
    if (t && navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(t).catch((e) => mnErr('clipboard', e));
    }
  }
  // replaceRange 发送单点（K5 契约不变）：端点 + 插入文本
  // + 回车标记 + 全文标记 + 先行全量同步。原生跨段选区驱
  // 动源的唯一发送点，op 字段逐字同形。
  function sendReplaceOrd(ord, text, enter, fromStart, toEnd, payload) {
    dioxus.send(JSON.stringify({
      op: 'replaceRange', aBid: ord[0].bid, aOff: ord[0].off, fBid: ord[1].bid, fOff: ord[1].off,
      text: text || '', enter: !!enter, fromStart: !!fromStart, toEnd: !!toEnd, sync: collectSync(),
      payload: payload || undefined,
    }));
  }
  // 原生跨段选区的 replaceRange 发送：端点已由 nativeSpan
  // 给全，fromStart/toEnd 恒假——端点外侧块存活判定
  // （outside_survives）未顶到该侧恒保留，与端点全指定时
  // 的可达状态逐字同果（model.rs 契约注）。决策记行走
  // mnNote（红线 9）：动作 + ord 端点 + 插入长度。
  function sendReplaceSpan(span, text, why, enter, payload) {
    const ord = span.ord;
    mnNote('sel native-span edit ' + why + ' a=' + ord[0].bid + '@' + ord[0].off
      + ' f=' + ord[1].bid + '@' + ord[1].off + ' len=' + (text ? text.length : 0));
    sendReplaceOrd(ord, text, enter, false, false, payload);
  }
  // ═══ 跨段编辑守卫（S3：原生选点驱动）═══
  // 原生跨段选区在场时的编辑动作拦截：删除 / 回车 / 单字
  // 键覆打 / 剪切 / 复制 / 粘贴（paste 监听内）/ 虚拟键盘
  // 与系统编辑菜单的 beforeinput 与 cut/copy 事件——全部
  // 直读 nativeSpan 端点经 sendReplaceSpan 落 replaceRange。
  // 拦截面与退役前的虚拟选区分支逐项对齐（见 S3 报
  // 告等价账）；未拦截的键（纯方向键收拢、Shift+方向扩
  // 展、Esc 等）放行原生/既有分支——选区本体是浏览器自
  // 有选区，收拢与扩展由浏览器原生完成，与原版单宿主行
  // 为同形。
  // keydown 入口：仅编辑性按键才读选区（方向/修饰/功能键
  // 零读、零副作用）。返回 true = 已处理。
  function nativeEditSpan(e) {
    const k = e.key;
    const mod = e.ctrlKey || e.metaKey;
    const actionable = k === 'Backspace' || k === 'Delete' || k === 'Enter'
      || (mod && (k === 'c' || k === 'C' || k === 'x' || k === 'X'))
      || (k.length === 1 && !mod && !e.altKey);
    if (!actionable) return false;
    const span = nativeSpan();
    if (!span) return false;
    if (mod) {
      e.preventDefault();
      copySpan(span);
      if (k === 'x' || k === 'X') sendReplaceSpan(span, '', 'cut');
      return true;
    }
    if (k === 'Backspace' || k === 'Delete') { e.preventDefault(); sendReplaceSpan(span, '', 'del'); return true; }
    if (k === 'Enter') { e.preventDefault(); sendReplaceSpan(span, '', 'enter', true); return true; }
    e.preventDefault();
    sendReplaceSpan(span, k, 'type');
    return true;
  }
  // beforeinput 入口（虚拟键盘 / 系统编辑菜单 / IME 直送
  // 的编辑动作不经可识别 keydown——iOS 虚拟键盘字母键的
  // keydown 恒为 Unidentified、触摸选区后的覆打走本路）：
  // 与 keydown 同拦截面。keydown 已取消的按键不会再产生
  // beforeinput，两路不双发。insertFromPaste 不在此处理
  // （paste 事件先行、由 paste 监听的守卫臂拦截）。
  function nativeSpanBeforeInput(e) {
    const t = e.inputType;
    const isDel = t === 'deleteContentBackward' || t === 'deleteContentForward' || t === 'deleteByCut';
    const isEnter = t === 'insertParagraph' || t === 'insertLineBreak';
    const isText = (t === 'insertText' || t === 'insertReplacementText') && typeof e.data === 'string' && e.data.length > 0;
    if (!isDel && !isEnter && !isText) return false;
    const span = nativeSpan();
    if (!span) return false;
    e.preventDefault();
    if (isDel) sendReplaceSpan(span, '', 'del-bi');
    else if (isEnter) sendReplaceSpan(span, '', 'enter-bi', true);
    else sendReplaceSpan(span, e.data, 'type-bi');
    return true;
  }
  // 鼠标拖拽 / Shift+点按扩展自 S4 起归浏览器原生（宿主内
  // 跨段原生拖选；旧桥内指针接管整段退役）——本节不再注册
  // 任何 pointer 选区监听，点按落焦与长按拾起各有专属监听
  // 在下文（画布落焦节 / 按压状态机节），互不相干。
  // 组合输入开始前先收拢选区（删除会与 IME 抢占同一块 DOM）
  root.addEventListener('compositionstart', () => {
    // 组字起点锚规范化（线 C）：marked text 落地前把锚后/
    // 边界锚回文本锚，组字不落 ZWSP 锚后贴原子面。core
    // 组字标志监听先行已置 composing，此处 force 放行本
    // 拍（选区仍是组字前形态、移动安全）。
    normalizeCaretAnchor('compositionstart', true);
    // 原生跨段选区（S3）：组字前收拢到焦端（焦点段 = 组
    // 字落点），防 IME 在跨段选区上直改 DOM 与模型分叉。
    const cspan = nativeSpan();
    if (cspan) {
      mnNote('sel native-span compose-collapse f=' + cspan.f.bid + '@' + cspan.f.off);
      placeNativeAt(cspan.f);
    }
    // 锚摘除在规范化/收拢后：光标已回锚前，摘下游相
    // 邻 ZWSP 串，marked text 落无尾锚形态
    // （detachCompAnchor）；同拍撤跨块涂装类，marked
    // 预览不被 ::selection 背景盖。
    detachCompAnchor();
    syncDocSelPaint();
  });
  // 组字结束恢复空锚（取消组字保几何落点）；组字更新拍
  // 若光标后仍现 ZWSP（摘除漏网/IME 自带）记 Diag 决策
  // 行，真机日志可判读锚是否计入组字尾。
  root.addEventListener('compositionend', (e) => restoreCompAnchor(e));
  root.addEventListener('compositionupdate', (e) => {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount) return;
    // 下游相邻锚判读与 detachCompAnchor 同口径：选区终
    // 点同节点正后方、或终点在节点末尾时下一文本节点
    // 首字、或元素边界下一子节点首字为 ZWSP 均记行，
    // 跨节点漏网在真机日志可判（旧口径只看锚节点同节
    // 点两偏移，跨节点形态日志无痕）。
    const range = sel.getRangeAt(0);
    const en = range.endContainer;
    const eo = range.endOffset;
    let hit = false;
    if (en.nodeType === 3) {
      if (en.textContent[eo] === '\u200b') hit = true;
      else if (eo >= en.textContent.length) {
        let sib = en.nextSibling;
        while (sib && sib.nodeType === 3 && sib.textContent === '') sib = sib.nextSibling;
        hit = !!sib && sib.nodeType === 3 && sib.textContent[0] === '\u200b';
      }
    } else if (en.nodeType === 1) {
      const child = en.childNodes[eo];
      hit = !!child && child.nodeType === 3 && child.textContent[0] === '\u200b';
    }
    if (hit) {
      mnNote('ime caret zwsp-after-caret dataLen=' + (e.data ? e.data.length : 0)
        + ' aOff=' + sel.anchorOffset + ' fOff=' + sel.focusOffset
        + ' endNode=' + en.nodeName
        + ' src=editor-selection');
    }
  });

  // 光标段跟踪器（S2 陷阱 3）：游程宿主下 focusin 只到宿
  // 主、不再逐段触发——活动段改由此跟踪：原生选区锚点段
  // 变化即发 focusBlock（与旧 focusin 同语义：活动段 =
  // 光标所在段），lastFocusBid / focusUnit（拾起的「光标
  // 在本块」守卫）同拍更新。焦点不在正文宿主内（标题坞 /
  // 点原子块后焦点落 body 等）不跟踪。
  // 本监听不兼跨段转换：跨段选区的守卫在编辑动作点直读
  // 原生端点（nativeEditSpan / nativeSpanBeforeInput /
  // paste 守卫臂），选区保持原生形态存续——本监听对跨段
  // 选区只做锚点段跟踪（活动段 = 选区锚点段，编辑落点
  // 所在段），不改选区本体。
  let caretBid = null;
  onGlobal(document, 'selectionchange', () => {
    syncDocSelPaint();
    if (composing) return;
    // 锚规范化（线 C）：点按/原生删除/方向键产出的边界/
    // 锚后折叠选区即时回文本锚，不等首字输入才纠。
    normalizeCaretAnchor('selectionchange');
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.anchorNode || !root.contains(sel.anchorNode)) return;
    const aEl = nodeBlockEl(sel.anchorNode);
    if (!aEl) return;
    const host = hostOf(aEl);
    if (!host || document.activeElement !== host) return;
    const bid = aEl.dataset.bid;
    if (bid !== caretBid) {
      caretBid = bid;
      lastFocusBid = bid;
      focusUnit = unitOf(aEl);
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid, collapsed: sel.isCollapsed }));
    }
  });

  // 斜杠面板行保焦（fix_md_enter_blur_commit_20261207）：
  // pointerdown preventDefault 压掉焦点转移，套用全程
  // 焦点留在原编辑块（mdsrc）、iOS 键盘不收——旧口径
  // 点选先 blur、套用后异步 __mnFocus 不在手势链内，
  // iOS 不拉键盘且组字标志卡死。同拍强制复位组字标志。
  // 链接表单 input 不在 .slash-row 内、不受影响。
  // 激活单点在 pointerup（fix_web_e2e_banner_slash_
  // click）：pointerdown 已 preventDefault，兼容 click
  // 是否派发随引擎而异（生产域端到端实报点「待办」只
  // 高亮不插入、回车才插入；本地 Chromium/WebKit 合成
  // 点按 click 均到达未复现）——菜单激活不押在 click
  // 上：同行按下抬起、位移 ≤10px、时长 ≤600ms 即在
  // pointerup 合成 click 套用（Dioxus onclick 入口不
  // 变），紧随的原生 click 同行同窗去重防二次套用；
  // 面板内拖滚（位移超限/pointercancel）不激活，键盘
  // Enter 路不变，程序化 click（探针）直达不变。
  let slashPress = null;
  let slashApplied = null;
  root.addEventListener('pointerdown', (e) => {
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (!row || !document.getElementById('slash-panel')) { slashPress = null; return; }
    e.preventDefault();
    resetComposing('slash-row-pointerdown', slashFollowBid);
    slashPress = { row, x: e.clientX, y: e.clientY, t: Date.now(), id: e.pointerId };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = slashPress;
    slashPress = null;
    if (!p || e.pointerId !== p.id) return;
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (row !== p.row || !document.getElementById('slash-panel')) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    slashApplied = { row, t: Date.now() };
    mnNote('slash row pointerup apply act=' + (row.dataset.act || ''));
    row.click();
  }, true);
  root.addEventListener('pointercancel', () => { slashPress = null; }, true);
  root.addEventListener('click', (e) => {
    // pointerup 已套用的同行原生 click 去重：合成 click
    // （isTrusted=false）放行、原生 click（isTrusted）在
    // 套用后 500ms 内同行到达即吞，防二次套用。
    if (!e.isTrusted || !slashApplied) return;
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (row === slashApplied.row && Date.now() - slashApplied.t <= 500) {
      slashApplied = null;
      e.stopPropagation();
      e.preventDefault();
    }
  }, true);

  // 斜杠行悬停同步选中（D-7，原版 onPointerEnter/onMouseEnter
  // 即 setSlashSelectedIndex）：悬停行即 sel，Enter 分支读
  // .slash-row.sel 应用的随之是悬停项；已是 sel 的行不重复
  // 置位（避免在行内子节点间穿行时反复 scrollIntoView）。
  root.addEventListener('pointerover', (e) => {
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (!row || row.classList.contains('sel')) return;
    const panel = document.getElementById('slash-panel');
    if (!panel || !panel.contains(row)) return;
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    const i = items.indexOf(row);
    if (i >= 0) setSel(panel, i);
  });

  // ═══ MD 双态回车分界（web-md-bistate 甲线 §2.3）═══
  // 源码编辑态（mdsrc）的回车语义单点：kind 取元素
  // data-mdkind（Rust 侧按 md_classify 下传、随重渲刷
  // 新）。路由四值：
  //   commit     整块提交（mdDone、退出编辑态）
  //   newline    源码内换行（放行原生续行/软换行）
  //   next-item  列表续下一项（insertText \n + 同型骨架）
  //   drop-commit 删空项行后提交（列表空项退出）
  // 分界（AL-3/AL-4 + 2026-12-08 公式改判）：code/
  // formula 非空行续行、空行提交；list 非空项续项、
  // 空项删行提交；余 kind 一律
  // 提交（与光标位置无关）。Shift+Enter 恒 newline
  // （源码内软换行、留在编辑态）。AL-5 2026-12-07
  // 用户改判：焦点转移即提交（焦点落不同 bid/新建段/
  // 离页提交原块；同块内移动、斜杠面板/工具栏交互、
  // Shift+Enter 不提交）——提交路 = 本节回车两路
  // （keydown 辅 / beforeinput 主，共用 mdEnterKey）+
  // focusout 判定 + Rust dispatch focusBlock/insertPara
  // 臂兜底，mdDone 在 Rust 侧幂等（MdEdit==id 为门），
  // 多路不双发。
  // 光标前源码文本（mdCaretLine / caretInfo / posFromNode
  // 共用单点）：按文档序累积文本节点、<br> 与块边界折
  // \n，与 mdText 用的 innerText 同口径。偏移坐标系全桥
  // 统一为源码文本（<br> 计 1，fix_md_p0_fence_hr）。
  function mdTextUpto(el, node, offset) {
    let out = '';
    let done = false;
    const walk = (n) => {
      if (done) return;
      if (n === node) {
        if (n.nodeType === 3) out += n.data.slice(0, offset);
        else for (let i = 0; i < offset && i < n.childNodes.length; i++) walk(n.childNodes[i]);
        done = true;
        return;
      }
      if (n.nodeType === 3) { out += n.data; return; }
      if (n.nodeName === 'BR') { out += '\n'; return; }
      const isBlock = n.nodeType === 1 && /^(DIV|P|LI)$/.test(n.nodeName);
      const before = out.length;
      // 与 innerText 同口径：块级前若上文未折行则先补 \n。
      // 缺此步时，列表续项 insertText 生成的「首行 inline +
      // 后续 <div> 行」会把第二行光标误判回首行，空项
      // drop-commit 永远走不成、只会反复 next-item（W2
      // 「待办提交后不渲染」本机根因，2026-12-06）。
      if (isBlock && out.length > 0 && !out.endsWith('\n')) out += '\n';
      for (const ch of n.childNodes) { walk(ch); if (done) break; }
      // 光标在本块内（done）时不补块尾 \n：补了会把行首
      // 光标误读成上一行行尾，空行回车提交永不成立
      // （fix_md_p0_fence_hr_20261207）。
      if (!done && isBlock && out.length > before && !out.endsWith('\n')) out += '\n';
    };
    // 光标在 el 本身的元素边界（空行落点 rangePoint 产
    // [el, idx] 形）：只累积 offset 之前的子节点——旧走
    // 法只遍历子节点、永不命中 el 本身，整块文本被误计
    // 为光标前文本（fix_md_p0_fence_hr_20261207）。
    // 零宽空格是空骨架光标锚（caretAnchorAfterSkel），不
    // 入源码坐标：偏移剥除与 Rust normalize_md_src_text
    // 落模型剥除同口径，rangePoint 逆映射恒等。
    if (node === el) {
      for (let i = 0; i < offset && i < el.childNodes.length; i++) walk(el.childNodes[i]);
      return out.replace(/\u200b/g, '');
    }
    for (const ch of el.childNodes) { walk(ch); if (done) break; }
    return out.replace(/\u200b/g, '');
  }
  function mdCaretLine(el) {
    // 零宽光标锚不入源码坐标（同 mdTextUpto 剥除口径）：
    // 不剥则空项/空行 body 含锚、trim 不去 U+200B，回车
    // 空项提交与公式空行提交永不成立；行文本与 offInLine
    // 不同坐标系则光标后后缀带锚前缀，公式闭合标记判定
    // suffix==='$' 永不命中、公式对破裂（双实证）。
    const text = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const lines = text.split('\n');
    let li = lines.length - 1;
    let offInLine = (lines[li] || '').length;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && el.contains(sel.anchorNode)) {
      const upto = mdTextUpto(el, sel.anchorNode, sel.anchorOffset);
      li = Math.min(upto.split('\n').length - 1, lines.length - 1);
      offInLine = upto.length - (upto.lastIndexOf('\n') + 1);
    }
    return { lines, li, line: lines[li] || '', offInLine };
  }
  // 列表项行解析：命中返回 {nextPrefix, body}（任务项
  // 的 nextPrefix 恒未勾选；有序项序号自增）；不合项
  // 形（编辑中间态）返回 null。标记后须空格/制表/行尾
  // （core list_marker 口径 + 空项行尾认 drop，iOS
  // mdListItem 逐式镜像）：--- 分隔线、-x、1.x 非项恒
  // null 不续项；- / - 空项仍认、body 空走 drop-commit。
  // 任务项后直连正文认 core task_split 例外。
  function mdItemOf(line) {
    let m = line.match(/^[ \t]*-[ \t]\[[ xX]\][ \t]?(.*)$/);
    if (m) return { nextPrefix: '- [ ] ', body: m[1] };
    m = line.match(/^[ \t]*-(?:[ \t](.*))?$/);
    if (m) return { nextPrefix: '- ', body: m[1] || '' };
    m = line.match(/^[ \t]*(\d+)\.(?:[ \t](.*))?$/);
    if (m) return { nextPrefix: (parseInt(m[1], 10) + 1) + '. ', body: m[2] || '' };
    return null;
  }
  function mdEnterRoute(el, shiftKey) {
    if (shiftKey) return 'newline';
    const kind = el.dataset.mdkind || 'none';
    if (kind === 'code' || kind === 'formula') {
      return mdCaretLine(el).line.trim() === '' ? 'commit' : 'newline';
    }
    if (kind === 'table') {
      // 表格回车：表头/分隔行回车落首数据行首格
      // （不劈行破表）；数据行回车在其下加新行；
      // 空行/空单元格行回车提交转渲染。
      const line = mdCaretLine(el).line;
      const emptyCells = /^\|[\s|]*\|$/.test(line.trim());
      return (line.trim() === '' || emptyCells) ? 'drop-commit' : 'table-row';
    }
    if (kind === 'list') {
      const item = mdItemOf(mdCaretLine(el).line);
      if (!item) return 'newline';
      return item.body.trim() === '' ? 'drop-commit' : 'next-item';
    }
    return 'commit';
  }
  // 正在提交的块：mdCommit 自行 blur 触发的 focusout 不
  // 得再走焦点转移提交（防同块重复 mdText/mdDone）。
  const mdCommitting = new Set();
  function mdCommit(el, via, nextFocus) {
    // 提交前以当前 DOM 文本终同步一次（mdText 逐事件
    // 已同步、此为恒等保险），再发 mdDone；退出焦点
    // 令块按态谓词重渲。
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid, next: !!nextFocus }));
    mdNote('md链 提交（via ' + via + '）→ mdDone 发出、原块转渲染'
      + (nextFocus ? '、焦点落下一段续写' : '') + ' bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  function mdDropItemAndCommit(el, via) {
    const cl = mdCaretLine(el);
    const kept = cl.lines.filter((_, i) => i !== cl.li);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: kept.join('\n') }));
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid, next: true }));
    mdNote('md链 空项回车（via ' + via + '）→ 删空项行后提交、转渲染、焦点落下一段 bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  // 回车执行单点：keydown 与 beforeinput 两路共用。
  // 返回 true = 已处理（已 preventDefault）；newline
  // 路由返回 false、放行原生续行。
  // 重入守卫：桥合成插入（续项/续行）在 WebKit 会同步
  // 派发 beforeinput insertParagraph 回到本单点——
  // execCommand insertText('\n- ') 真机实证递归爆栈
  // （Maximum call stack at mdEnterKey、「-」行暴增，
  // 2026-12-08）。合成插入期间嵌套回车一律吞掉并记
  // Diag，续项本体改 Range 直插（见下）不再经
  // execCommand 的 beforeinput 重入面。
  let mdEnterBusy = false;
  // 同物理回车双路去重：WebKit 光标在 <div> 行内时
  // keydown 已 preventDefault 处理、beforeinput
  // insertParagraph 仍到达（真机/探针实证：列表第二
  // 项回车 keydown 续项后 beforeinput 重入、合成重复
  // 递归爆栈「- - - …」同行暴增）。50ms 内同块异路
  // 到达、或 beforeinput 合成重复到达，一律吞掉并
  // 续窗；iOS beforeinput 单路正常回车间隔远超窗。
  let mdEnterLast = { bid: null, via: null, t: 0 };
  // 源码态文本直插单点（续项/粘贴共用）：Range 插入
  // <br> 分行 + 文本节点，手动派发 input 走既有同步
  // 管线；不经 execCommand（WebKit 合成 insertText
  // 含 \n 时同步派发 insertParagraph 重入回车链递归
  // 爆栈，真机 2026-12-08）。尾随空格 nbsp 承载。
  function mdInsertTextRange(el, text) {
    const sel = window.getSelection();
    let range = null;
    if (sel && sel.rangeCount && el.contains(sel.anchorNode)) {
      range = sel.getRangeAt(0);
      range.deleteContents();
    } else {
      range = document.createRange();
      range.selectNodeContents(el);
      range.collapse(false);
    }
    const frag = document.createDocumentFragment();
    let lastNode = null;
    text.split('\n').forEach((line, i) => {
      if (i > 0) { lastNode = document.createElement('br'); frag.appendChild(lastNode); }
      if (line) {
        lastNode = document.createTextNode(line.replace(/ $/, '\u00a0'));
        frag.appendChild(lastNode);
      }
    });
    range.insertNode(frag);
    if (lastNode && lastNode.nodeType === 3) {
      range.setStart(lastNode, lastNode.textContent.length);
    } else if (lastNode) {
      // 尾节点为 <br>（粘贴以换行结尾）：其后元素边界
      // 无几何锚，走文本锚单点（扩大审计同族）。
      const [pn, po] = caretAnchorAfterEl(lastNode);
      range.setStart(pn, po);
    }
    range.collapse(true);
    if (sel) { sel.removeAllRanges(); sel.addRange(range); }
    el.dispatchEvent(new InputEvent('input', {
      bubbles: true, inputType: 'insertText', data: text,
    }));
  }
  // 留编辑态回车（table-row/next-item/围栏续行）的
  // 焦点存续守卫（体检线2 A1）：插入派发 input 同步
  // 模型后重渲在宽屏 spread+前置代码块时把焦点元
  // 素摘除/移位，activeElement 落 BODY，focusout
  // commit-leave 延后复核误判真离开而提前提交
  // （1440 前置代码块确定性实证，移动视口不现）。
  // 整替口径复用既有落点守卫 __mnFocusAtMount
  // （M9/批七站立机制）：以回车后光标源码偏移武
  // 装，目标被重挂载即对新节点重落焦点+光标，用户
  // 按键/点按/组字/焦点转他块即撤防——不与用户抢
  // 焦点，延后复核见焦点回本块自然取消提交。
  function mdArmStayFocus(el, route) {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !el.contains(sel.anchorNode)) return;
    const off = mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length;
    if (typeof window.__mnFocusAtMount === 'function') {
      window.__mnFocusAtMount(el.dataset.bid, off);
      mdNote('md链 回车留编辑态（' + route + '）→ 武装落点守卫防重渲摘焦误提交 bid='
        + el.dataset.bid + ' off=' + off);
    }
  }
  function mdEnterKey(el, shiftKey, via, ev) {
    if (mdEnterBusy) {
      ev.preventDefault();
      mdNote('md链 回车嵌套到达（via ' + via + '）→ 合成插入重入守卫吞掉、不再递归 bid=' + el.dataset.bid);
      return true;
    }
    const nowMs = Date.now();
    if (mdEnterLast.bid === el.dataset.bid && nowMs - mdEnterLast.t < 50
        && (via !== mdEnterLast.via || via === 'beforeinput')) {
      ev.preventDefault();
      mdEnterLast.t = nowMs;
      mdNote('md链 回车双路重复到达（via ' + via + '）→ 去重守卫吞掉 bid=' + el.dataset.bid);
      return true;
    }
    const route = mdEnterRoute(el, shiftKey);
    const routeWhy = { commit: '整块提交', 'drop-commit': '删空项提交',
      'next-item': '列表续下一项、不提交', newline: '源码内续行/软换行、不提交' }[route] || route;
    mdNote('md链 回车到达（via ' + via + '）→ 路由判定 ' + route + '（' + routeWhy + '）'
      + ' kind=' + (el.dataset.mdkind || 'none') + ' shift=' + !!shiftKey + ' bid=' + el.dataset.bid);
    if (route !== 'newline' || ['code', 'formula', 'table'].includes(el.dataset.mdkind || '')) {
      mdEnterLast = { bid: el.dataset.bid, via, t: nowMs };
    }
    if (route === 'newline') {
      // 代码/公式围栏内续行由桥 insertLineBreak 插 <br>（与列表
      // next-item 同机制），不放行原生 insertParagraph：
      // 原生在围栏末行回车生成 <div><br>闭合围栏</div> 且
      // 光标停在原行尾，空行位置不可达、空行提交永不
      // 成立（fix_md_p0_fence_hr_20261207 实测）。
      if (['code', 'formula', 'table'].includes(el.dataset.mdkind || '')) {
        ev.preventDefault();
        // 行内公式骨架光标居 $…$ 内、打字后停闭合 $ 前：
        // 续行直插 <br> 会把闭合标记劈到下一行、公式对
        // 破裂转纯文本（2026-12-08 全项量测实证）。光标
        // 紧贴行尾闭合标记时先跨过标记再续行，公式对
        // 完整保留、续行落标记之后。
        if (el.dataset.mdkind === 'formula') {
          const cl = mdCaretLine(el);
          const suffix = cl.line.slice(cl.offInLine);
          if ((suffix === '$' || suffix === '$$')
              && cl.line.slice(0, cl.offInLine).includes('$')) {
            const sel = window.getSelection();
            if (sel && sel.modify && sel.rangeCount) {
              // 步数不写死：光标与闭合标记之间隔零宽锚节
              // 点，character 步进是否吞锚随引擎而异——以
              // 源码偏移达标记之后为目标步进（上限防环）。
              const target = mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length
                + suffix.length;
              for (let i = 0; i < 8; i++) {
                if (mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length >= target) break;
                sel.modify('move', 'right', 'character');
              }
              mdNote('md链 公式续行光标紧贴闭合标记 → 先跨过 '
                + suffix + ' 再续行、公式对不破 bid=' + el.dataset.bid);
            }
          }
        }
        mdEnterBusy = true;
        try { document.execCommand('insertLineBreak'); } finally { mdEnterBusy = false; }
        mdArmStayFocus(el, 'newline');
        return true;
      }
      return false;
    }
    ev.preventDefault();
    if (route === 'commit') { mdCommit(el, via, true); return true; }
    if (route === 'drop-commit') { mdDropItemAndCommit(el, via); return true; }
    if (route === 'table-row') {
      // 表格行进：列数自表头竖线数派生。表头/分隔
      // 行只移光标至首数据行首格（无数据行则补一
      // 行）；数据行在行尾下加空行、光标落首格。
      const cl = mdCaretLine(el);
      const cols = Math.max(1,
        (cl.lines[0].match(/\|/g) || []).length - 1);
      const row = '|' + '  |'.repeat(cols);
      const lineStart = (i) => cl.lines.slice(0, i)
        .reduce((a, l) => a + l.length + 1, 0);
      mdEnterBusy = true;
      try {
        if (cl.li <= 1) {
          if (cl.lines.length > 2) {
            selectRange(el, lineStart(2) + 2, 0);
          } else {
            selectRange(el, lineStart(cl.lines.length - 1)
              + cl.lines[cl.lines.length - 1].length, 0);
            mdInsertTextRange(el, '\n' + row);
            const c2 = mdCaretLine(el);
            selectRange(el, lineStart(c2.lines.length - 1) + 2, 0);
          }
        } else {
          selectRange(el, lineStart(cl.li) + cl.line.length, 0);
          mdInsertTextRange(el, '\n' + row);
          const c2 = mdCaretLine(el);
          selectRange(el, lineStart(cl.li + 1) + 2, 0);
          void c2;
        }
      } finally { mdEnterBusy = false; }
      mdNote('md链 表格回车行进 li=' + cl.li
        + ' cols=' + cols + ' bid=' + el.dataset.bid);
      mdArmStayFocus(el, route);
      return true;
    }
    // next-item：Range 直插 <br> + 下一项目骨架（其后
    // 文本随之成新项正文），手动派发 input 经
    // processInput 的 mdText 同步落模型。不用
    // execCommand insertText('\n' + 骨架)：WebKit 在
    // 合成插入内同步派发 beforeinput insertParagraph
    // 回 mdEnterKey 递归爆栈（真机 2026-12-08 实证，
    // 探针 probe_slash_enter_webkit 锁）。骨架尾随空格
    // 以 nbsp 承载防上屏吞（与 push_skel_span 同口径，
    // mdText 臂归一回普通空格）。
    const item = mdItemOf(mdCaretLine(el).line);
    if (!item) return false;
    mdEnterBusy = true;
    try { mdInsertTextRange(el, '\n' + item.nextPrefix); }
    finally { mdEnterBusy = false; }
    mdArmStayFocus(el, route);
    return true;
  }

  // 预览面聚焦的选区键例外：Ctrl/Cmd+A 全选焦点游程
  // （预览面本身为界、只选本预览条目），全选后 Ctrl+C/X
  // 与退格/删除经 nativeSpan 守卫消费；其余击键不处理、
  // 归 Dioxus 进入单点。
  function mdHitKey(e) {
    const mod = e.ctrlKey || e.metaKey;
    if (mod && !e.altKey && (e.key === 'a' || e.key === 'A')) {
      if (!document.getElementById('slash-panel') && selectAllFocusRun(e.target.closest('.md-hit'))) {
        e.preventDefault();
      }
    } else if (((mod && (e.key === 'c' || e.key === 'C' || e.key === 'x' || e.key === 'X'))
      || e.key === 'Backspace' || e.key === 'Delete') && nativeSpan()) {
      nativeEditSpan(e);
    }
  }

  root.addEventListener('keydown', (e) => {
    // MD 双态渲染态热区（.md-hit）键盘进入归 Dioxus onkeydown
    // 单点（enter_md_source）：热区已聚焦时击键不得经选区回落
    // 劫给上一编辑段（2026-12-06 双态合流批探针实证：聚焦
    // 代码预览按回车，列表编辑态被续项、代码态进不去）。
    // 选区键例外走 mdHitKey（线 M，见上）。
    if (e.target && e.target.closest && e.target.closest('.md-hit')) return mdHitKey(e);
    const el = editableOf(e);
    if (!el) return;
    // 组合输入守卫必须最先（原版 editor.js:2026 同口径）：面板
    // 开着时用拼音打过滤词，组合中的回车/方向键是给输入法的，
    // 绝不能被面板分支抢走应用命令（编辑态审计 D3）。keyCode
    // 229 是 IME 处理中击键的兜底信号（批 1 B-11：部分 WebKit
    // isComposing 缺失时靠它识别组字击键）。
    // 陈旧标志自愈：桥标志 true 而事件 isComposing=false
    // 且 key 可识别（Enter）= compositionend 已丢、标志
    // 与事件不一致——复位后放行本键（回车辅路），不再
    // 一票吞键。Unidentified/229 仍吞（iOS 回车主路在
    // beforeinput insertParagraph）。
    if (composing && !e.isComposing && e.key === 'Enter' && e.keyCode !== 229) {
      resetComposing('keydown-stale', el.dataset.bid);
    }
    if (composing || e.isComposing || e.keyCode === 229) {
      // 决策行只认回车拍（提交被吞的分叉点）；逐键流水
      // 跨 WASM 边界发 Diag 是组字热路径重活（229 同族）。
      if (el.dataset.btype === 'mdsrc' && e.key === 'Enter') {
        mdNote('md链 keydown key=' + e.key + ' → 组字守卫吞键、不提交'
          + '（原因：组字中 keyCode=' + e.keyCode + ' isComposing=' + !!e.isComposing
          + ' composing=' + composing + '）bid=' + el.dataset.bid);
      }
      return;
    }
    // 纵向目标列会话（B-12）：非 Up/Down 的击键即散会话。
    if (e.key !== 'ArrowUp' && e.key !== 'ArrowDown') resetArrowGoal();
    const panel = document.getElementById('slash-panel');
    if (panel) {
      if (e.key === 'ArrowDown') { e.preventDefault(); moveSel(panel, 1); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); moveSel(panel, -1); return; }
      if (e.key === 'Home') { e.preventDefault(); selEdge(panel, false); return; }
      if (e.key === 'End') { e.preventDefault(); selEdge(panel, true); return; }
      if (e.key === 'Enter') {
        e.preventDefault();
        const sel = panel.querySelector('.slash-row.sel') || panel.querySelector('.slash-row');
        if (sel) {
          const act = sel.dataset.act;
          if (act === 'link') {
            slashFollowBid = el.dataset.bid;
            dioxus.send(JSON.stringify({ op: 'slashLink', id: el.dataset.bid }));
          } else if (INLINE_ACTS.indexOf(act) >= 0) {
            if (el.dataset.btype === 'mdsrc') {
              // 源码态行内命令（双态套用批 §2.8③）：
              // 字面标记包裹、经 mdText 落源码模型
              // （元素包裹 + pasteSync 会把标记解析成
              // 行内节点、腐蚀源码形态）。
              applyInlineSource(act, el);
              dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '', stripText: window.__mnInlineStrip ? window.__mnInlineStrip.text : null, stripPos: window.__mnInlineStrip ? window.__mnInlineStrip.pos : 0 }));
            } else {
              // applyInline 内部先捕获选区再剥离令牌（顺序反了选区会失效）
              const html = applyInline(act, el);
              dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html, stripHtml: window.__mnInlineStrip ? window.__mnInlineStrip.html : null, stripPos: window.__mnInlineStrip ? window.__mnInlineStrip.pos : 0 }));
            }
            dioxus.send(JSON.stringify({ op: 'slashClose' }));
          } else {
            resetComposing('slash-apply-keydown', el.dataset.bid);
            stripSlash(el);
            // D-11：令牌起点随消息带回，转换后落点 = 起点
            //（原版 commandCaretOffset = tokenStart），不再
            // 恒落全文末尾。__mnStrip.pos 是剥离切分点。
            const spos = el.__mnStrip ? el.__mnStrip.pos : 0;
            dioxus.send(JSON.stringify({ op: 'slashApply', id: el.dataset.bid, act, html: el.innerHTML, pos: spos, comp: el.__mnStrip && el.__mnStrip.compTail > 0 ? 1 : 0 }));
          }
        }
        return;
      }
      // Esc 关斜杠面板归 Rust 全局 Esc 优先级链单一路径
      // （审计 E-15：一次只关一层），桥侧只吞键、防落入
      // 下方选区/编辑处理，不再另发 slashClose。
      if (e.key === 'Escape') { return; }
    }
    // 原生跨段选区守卫（S3）：原生选区跨段在场时编辑键直
    // 读原生端点走 replaceRange（nativeEditSpan），置于其
    // 余编辑分支之前判定。
    if (nativeEditSpan(e)) return;
    // Ctrl/Cmd+A 全选焦点游程接管（2026-12-28 裁定跟随
    // DESIGN 定版，selectAllFocusRun 单点）：只认焦点文本
    // 游程，卡面/预览/源码/原子为界，双栏分界不切游程。
    // 斜杠面板开着时不接管（过滤词编辑归原生）。
    if (!panel && (e.ctrlKey || e.metaKey) && !e.altKey
        && (e.key === 'a' || e.key === 'A') && selectAllFocusRun(el)) {
      e.preventDefault();
      return;
    }
    // Shift+方向扩展自 S4 起归浏览器原生：宿主内原生扩展
    // 的作用域即本游程（W 登记口径）；跨段编辑动作仍由上
    // 方守卫在动作点拦截。纯方向键对
    // 非折叠选区的收拢亦原生（crossBlockArrow 只对折叠
    // 选区生效、非折叠恒放行），Esc 不再清跨段选区（与原
    // 版单宿主同形，S3 对照账已登记）。
    if ((e.metaKey || e.ctrlKey) && !composing && !e.isComposing) {
      const k = e.key.toLowerCase();
      if (k === 'z' || k === 'y') {
        // 撤销/重做必须由应用接管（编辑态审计 D2）：放行浏览器
        // 原生 undo 只会改当前块 DOM、与模型脱节，随后 autosync
        // 还会把脱节结果落库。随消息带上全量同步与当前光标，
        // Rust 侧压栈回退并恢复焦点（D4）。事件打标供 doc 级
        // 兜底监听（B-10）防双发。
        e.preventDefault();
        e.__mnUndoHandled = true;
        const c = caretInfo(el);
        dioxus.send(JSON.stringify({
          op: (k === 'y' || e.shiftKey) ? 'redo' : 'undo',
          id: el.dataset.bid, off: c.offset, sync: collectSync(),
        }));
        return;
      }
      let cmd = null;
      if (k === 'b') cmd = 'bold';
      else if (k === 'i') cmd = 'italic';
      else if (k === 'u') cmd = 'underline';
      else if (k === 's' && e.shiftKey) cmd = 'strikeThrough';
      if (cmd) { e.preventDefault(); document.execCommand(cmd); return; }
    }
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight' || e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      // 块边界处跨块（见 crossBlockArrow）；块内/首末行之外
      // 返回 false 放行原生行内移动
      if (crossBlockArrow(e, el)) return;
    }
    // 游程宿主内原生 Home/End 会落到整宿主首/末（邻块），
    // 收口为当前 [data-bid] 段首/段末（AL-7 旁路；w3 夹具
    // caretToBlockEnd 仍可保留作稳定锚点）。
    if ((e.key === 'End' || e.key === 'Home') && !e.shiftKey && !e.altKey && !e.ctrlKey && !e.metaKey) {
      e.preventDefault();
      setCaretEdge(el, e.key === 'End');
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊（原版 resolvePendingMusicUrl 口径）：单行
      // URL 入口。回车 = 以当前文本尝试解析；段首退格 = 只把
      // 焦点移回上一可编辑块末尾、胶囊保留（键盘删块收口
      // K4：键盘永不直接删除非文本块，删胶囊走卡片菜单）；
      // 其余按键一律原生编辑，输入事件走 musicInput 复检
      // （含 URL 即解析），绝不落 split/merge。
      if (e.key === 'Enter') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusPrev', id: el.dataset.bid }));
        }
      } else if (e.key === 'Delete') {
        // 块末前向删除（K4 镜像）：只把焦点移到下一可
        // 编辑块块首、胶囊保留，绝不落 merge。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusNext', id: el.dataset.bid }));
        }
      }
      return;
    }
    if (el.dataset.btype === 'codeBlock' || el.dataset.btype === 'mdsrc') {
      // md 源码/代码块（编辑态审计 B11）：段首退格要能合并/删块
      //（与普通段一致），不能被「直接放行原生」吞掉——原生在
      // 块首无前文可删只会无操作。回车分界：codeBlock 真型块
      // 恒块内换行（存量形态、不入双态）；mdsrc 走双态分界单
      // 点 mdEnterKey（提交/续项，newline 路由不拦截、由本臂
      // return 时放行原生续行）。
      if (el.dataset.btype === 'mdsrc' && e.key === 'Enter') {
        mdEnterKey(el, e.shiftKey, 'keydown', e);
        return;
      }
      if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: esc }));
        }
      }
      if (e.key === 'Delete') {
        // 块末前向删除同理（B-05）：原生在块末无后文
        // 可删只会无操作，须在此发 mergeForward。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: esc }));
        }
      }
      return;
    }
    if (e.key === 'Enter') {
      e.preventDefault();
      if (e.shiftKey) {
        // Shift+Enter = 块内软换行（原版口径）：插入 <br> 后把
        // 本块 HTML 同步进模型（\n 落文本，见 core 的 Br 处理）
        document.execCommand('insertLineBreak');
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML }));
        return;
      }
      const c = caretInfo(el);
      dioxus.send(JSON.stringify({ op: 'split', id: el.dataset.bid, before: c.beforeHtml, after: c.afterHtml }));
    } else if (e.key === 'Backspace') {
      const c = caretInfo(el);
      if (c.collapsed && c.offset === 0) {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: el.innerHTML }));
      }
    } else if (e.key === 'Delete') {
      // 块末前向删除并块（B-05，与段首退格对称）：
      // 折叠光标且其后无文才发 mergeForward；块内
      // 有后文时放行原生删下一字。
      const c = caretInfo(el);
      if (c.collapsed && textAfterCaret(el) === '') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: el.innerHTML }));
      }
    }
  });

  // 实时高亮（realtimeHighlight 事件包元素路）已退役
  // （web-editor-text-run S1）：==高亮== 与 #标签胶囊改
  // 由 core 派生涂装单点产出——inputSync 落模型后 Rust
  // 经 __mnPaint 回推涂装版 HTML，成形不再依赖 input
  // 事件时机；本桥不再就地包任何行内元素。

  // 标题编辑会话已整段迁至 Rust 侧 TitleController
  // （title_controller.rs，web-sys 直注监听）：桥不再持有
  // 任何标题状态/监听，标题输入事件在本桥 input 处理里经
  // editableOf 落空（无 data-bid）自然跳过。

  // 打字增量同步（批 4 B-4，与原版 handleEditorInput 的
  // 80ms 防抖落模型同构）：processInput 每次调用把该块标
  // 脏并重置全编辑器单例防抖，停顿 80ms 后只把脏块的当前
  // 内容以 inputSync 增量 map 发出（Rust 侧落真 doc
  // 信号 + coalesce 合并压栈，doc 派生随之即时刷新）。增
  // 量而非全量：未动块不经 apply_sync_map 重解析（其对 md
  // 相关块的归一非幂等前科，少碰即少风险）。不预置基线：
  // 只发真打过字的块；发火时块已不存在则跳过。MD 源码
  // 块同入脏集（AL-5 杀页根治）：值 = 源码前缀 + innerText
  // 纯文本（Rust apply_sync_map 按前缀分形直落单文本节
  // 点，不经 HTML 重解析）；其模型已由逐键 mdText 同步
  // 并当笔落盘，本路主要给下方卸载保险丝供尾巴，迟发
  // inputSync 对模型恒等 no-op。结构 op / 撤销自带全量
  // sync 对齐模型，脏块迟发只会恒等 no-op。
  const inputDirty = new Set();
  let inputSyncTimer = null;
  // 首脏时刻（最大等待封顶，体检线7 裁定5）：80ms 防抖
  // 连打恒重置、flush 可无限顺延，落盘真值与编辑态的
  // 差距无上界。封顶 600ms：首脏后至多 600ms 必发一
  // 笔，连续输入时落盘滞后有界（与 iOS scheduleSave
  // 0.6s 防抖同量级），停顿 80ms 的常规发火不变。
  let inputFirstDirtyAt = 0;
  // 待发尾巴保险丝（批 4 链尾产品红根治 + 体检线7
  // 裁定5 前移）：原仅 pagehide/hidden 同步暂存，覆盖
  // 关页/切后台；渲染进程崩溃/被杀无 pagehide，连打
  // 尾巴全丢。现逐键同步暂存（大块分档节流见
  // scheduleInputSync），flush 后不摘除——落盘在途崩
  // 溃同样靠它恢复；条目带暂存戳 t，Rust 侧
  // recover_pending_input 以本篇落盘 updated_at
  // 对账，戳不晚于落盘的陈旧条目只摘除不应用（删字
  // 不复活），戳晚于落盘的才是未落盘尾巴。格式
  // {bid: {h, t}}，h 为 innerHTML（MD 源码块为
  // MD_SRC_SYNC_PREFIX + 源码纯文本），t 为 ISO 串，
  // 两端同约定（ops.rs）。
  const PENDING_INPUT_KEY = 'moment_pending_input_v1';
  // 与 Rust ops.rs MD_SRC_SYNC_PREFIX 同名同格式。
  const MD_SRC_SYNC_PREFIX = '\u0000mdsrc\u0000';
  function collectInputSyncMap() {
    const map = {};
    inputDirty.forEach((dbid) => {
      const cur = root.querySelector('[data-bid="' + dbid + '"]');
      if (!cur) return;
      // 重复 bid 决策行（线 AU）：同 bid 多元素 = DOM 已与
      // 模型分叉（浏览器克隆段），同步只取首段会静默丢行；
      // 输入边界已收口多行直送，此行作残余路径的可见账。
      const dupN = root.querySelectorAll('[data-bid="' + dbid + '"]').length;
      if (dupN > 1) {
        mnNote('sync dup-bid bid=' + dbid + ' n=' + dupN + ' src=editor-js-bridge');
      }
      if (cur.dataset.btype === 'musicInput') return;
      // 组字段落延后与 collectSync 同口径（S2 陷阱 1）。
      if (composing && composingBid && dbid === composingBid) return;
      map[dbid] = cur.dataset.btype === 'mdsrc'
        ? MD_SRC_SYNC_PREFIX + (cur.innerText || '')
        : cur.innerHTML;
    });
    return map;
  }
  // 保险丝按块 id 分条持有（多篇备忘可各存其尾）：本代
  // 只动自己脏块的条目——暂存即合并，他篇条目原样保
  // 留，等其本篇打开 / 下次启动时按戳对账恢复或摘除。
  // 内存镜像免逐键 parse 全表（大条目时 parse 与写同
  // 量级）；Rust 恢复侧对 localStorage 的摘除与镜像的
  // 差只会让陈旧条目多留一轮，恢复对账按戳判陈旧，
  // 不复活。
  let stashMirror = null;
  let lastStashAt = 0;
  let stashTrailTimer = null;
  function stashPendingInput() {
    if (!inputDirty.size) return;
    const map = collectInputSyncMap();
    try {
      if (!stashMirror) {
        try { stashMirror = JSON.parse(localStorage.getItem(PENDING_INPUT_KEY) || '{}') || {}; }
        catch (_) { stashMirror = {}; }
      }
      const nowIso = new Date().toISOString();
      inputDirty.forEach((dbid) => {
        if (dbid in map) stashMirror[dbid] = { h: map[dbid], t: nowIso };
        // 组字块不在 map 内（collect 排除）：保留其组字
        // 前尾巴条目，崩溃恢复到组字前态（组字未上屏
        // 本不落模型）；块已消失的删除尾才摘条目。
        else if (!(composing && dbid === composingBid)) delete stashMirror[dbid];
      });
      if (Object.keys(stashMirror).length) {
        localStorage.setItem(PENDING_INPUT_KEY, JSON.stringify(stashMirror));
      } else {
        localStorage.removeItem(PENDING_INPUT_KEY);
      }
      lastStashAt = Date.now();
    } catch (_) {}
  }
  // 逐键暂存的节流档（量测：localStorage setItem
  // 100B≈0.07ms、10KB≈1.0ms、50KB≈4.9ms/次，探针
  // probe_flush_window ⑥）：小块逐键零窗；大块逐键写
  // 占帧比过高，按脏块内容量分档节流，尾随定时器保
  // 证最后一次键入至多迟一档入保险丝（崩溃丢失面
  // ≤档宽，仅大块），失焦/hidden/pagehide/桥拆除
  // 恒立即暂存不走节流。
  function stashThrottled() {
    let bytes = 0;
    inputDirty.forEach((dbid) => {
      const cur = root.querySelector('[data-bid="' + dbid + '"]');
      if (cur) bytes += (cur.innerHTML || '').length;
    });
    const gap = bytes > 16384 ? 100 : bytes > 2048 ? 50 : 0;
    const wait = gap - (Date.now() - lastStashAt);
    if (wait <= 0) { stashPendingInput(); return; }
    if (!stashTrailTimer) {
      stashTrailTimer = setTimeout(() => {
        stashTrailTimer = null;
        stashPendingInput();
      }, wait);
    }
  }
  function flushInputSync() {
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    inputFirstDirtyAt = 0;
    if (!inputDirty.size) return;
    const map = collectInputSyncMap();
    inputDirty.clear();
    // 保险丝不随发送摘除（裁定5）：发送≠落盘，落盘在
    // 途崩溃靠保留条目恢复；落盘已成后条目按戳判陈
    // 旧摘除（ops.rs partition_pending_input）。
    if (Object.keys(map).length) {
      // caret 随行：智能前缀转换按剥离量映射落点保相对
      // 位置（段首打「# 标题」于后文前不跳段尾，dispatch
      // 同账）；选区不在脏块内不带该块 caret。
      const carets = {};
      const sel = window.getSelection();
      Object.keys(map).forEach((dbid) => {
        const cur = root.querySelector('[data-bid="' + dbid + '"]');
        if (cur && sel && sel.rangeCount && cur.contains(sel.anchorNode)) {
          carets[dbid] = caretInfo(cur).offset;
        }
      });
      dioxus.send(JSON.stringify({ op: 'inputSync', map, carets }));
    }
  }
  bridgeDisposers.push(() => {
    // 桥拆除时仍有未发尾巴 → 落保险丝（go_back 已先行
    // __mnSyncAll 全量落盘，此处同内容重写无害，恢复时
    // 按戳对账：落盘已成则陈旧摘除）。
    stashPendingInput();
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    if (stashTrailTimer) clearTimeout(stashTrailTimer);
    stashTrailTimer = null;
    inputFirstDirtyAt = 0;
    inputDirty.clear();
  });
  // 离页保险丝：pagehide 是整页卸载的同步最后时机；
  // hidden 同写一份并即时 flush（部分浏览器卸载前只
  // 给 visibilitychange，且移动端切后台后页面可能被
  // 回收、不再给 pagehide；flush 发送若赶上冻结前落
  // 盘则真值即新，赶不上保险丝兜底）。
  onGlobal(window, 'pagehide', stashPendingInput);
  onGlobal(document, 'visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      stashPendingInput();
      flushInputSync();
    }
  });
  function scheduleInputSync(el) {
    const bid = el.dataset.bid;
    if (!bid) return;
    if (!inputDirty.size) inputFirstDirtyAt = Date.now();
    inputDirty.add(bid);
    // 逐键同步保险丝（大块分档节流）：崩溃/被杀无
    // pagehide 时尾巴已在 localStorage。
    stashThrottled();
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    // 80ms 防抖与 600ms 最大等待取早者。
    const capWait = inputFirstDirtyAt + 600 - Date.now();
    inputSyncTimer = setTimeout(flushInputSync, Math.max(0, Math.min(80, capWait)));
  }

  root.addEventListener('input', (e) => {
    resetArrowGoal();
    const el = editableOf(e);
    if (!el) return;
    // 陈旧组字标志自愈：input 事件 isComposing=false 而
    // 桥标志 true = compositionend 已丢，复位后照常同步
    // （旧口径在此吞掉全部后续输入同步）。inputType 带
    // Composition 的是组字自有更新（部分 Safari 该拍
    // isComposing 可为 false），误复位会让 processInput/
    // 同步/重涂在 marked text 中途介入、扰动组字选区
    // （九宫格组词光标压字排查同族守卫），不复位。
    if (composing && e.isComposing === false
        && !/Composition/.test(e.inputType || '')) {
      resetComposing('input-stale', el.dataset.bid);
    }
    if (composing) return;
    processInput(el);
  });

  // 输入管线本体（批 1 B-11 起具名化）：input 监听与组字
  // 结束重放共用同一入口。先走 B-9 错位粘贴回收（命中即
  // 还原该块并转交胶囊、跳过常规管线，与原版 resolve 后
  // return 同口径），其余分支与原监听同序。
  // 斜杠令牌侦测单点（普通段与 MD 源码段共用，双态
  // 套用批 §2.8③ 起 mdsrc 同路）：触发面（斜杠审计
  // S2，原版 token 模型）——光标之前最后一个 '/' 起、
  // 到光标为止不含空白，即为斜杠令牌，块内任意位置
  // 可触发、不限块首；锚点用光标 rect 而非块 rect
  // （长块里面板要贴着光标，不是贴着块底）。触发抑
  // 制（批 1 D-1，原版 use-slash 口径）：含当前 '/'
  // 的非空白 token（剥前导括号引号）以 http(s)://
  // 或 www. 开头时，该 '/' 是手打 URL 的一部分、不
  // 是命令触发；查询超过 30 字同样不触发。
  // URL 抑制完备化（fix/long-url-typing，任务22 遗
  // 留实证）：旧口径只认 token 起首的 scheme/www，
  // 裸域名路径（example.com/very/long/…）与中文前
  // 缀 scheme（链接：https://…，token 起首非
  // scheme）漏判——面板随打字常开，Enter 执行过滤
  // 命中的命令剥 token/转块（丢字），且每键双 rAF
  // 焦点恢复把光标拽回陈旧偏移（重排，见下）。抑
  // 制判据整替为「token 是 URL 形」：①内嵌 ://
  // （任意 scheme、任意前缀，与 iOS 同口径）或半
  // 截 https?:/{0,2}（打字中途单斜杠拍，第六合流
  // verify_live D-1 竞态实证：单斜杠拍开面板、关
  // 面消息与后续键入竞序致面板残留）；②链接
  // 目标开界 ](（相对目标 a/b 同属）；③裸域名路
  // 径：token 首个 '/' 前的尾随 host 段为多标签域
  // 名（末标签纯字母 ≥2 或全标签纯数字=IPv4，可
  // 带 :port）或单标签 host:port（localhost:8080
  // 形）。v1.2/todo（末标签单数字）、a.b/c（末标
  // 签单字母）不抑制、命令触发照常——判据锁行为
  // 边界由 probe_long_url_typing 正负对照守。
  function isUrlSlashToken(tok) {
    // 闭合链接字面后的新斜杠是命令令牌（link×B 菜单无
    // 行根治）：[文](url)/ 的末斜杠在 ) 之后，不属 URL。
    if (/\]\([^)]*\)\/[^/]*$/.test(tok)) return false;
    if (tok.includes('://') || tok.includes('](')) return true;
    if (/(?:^|[^\w-])(?:https?:\/{0,2}|www\.)/i.test(tok)) return true;
    const firstSlash = tok.indexOf('/');
    if (firstSlash <= 0) return false;
    const m = tok.slice(0, firstSlash)
      .match(/([A-Za-z0-9.-]+)(?::(\d+))?$/);
    if (!m) return false;
    const labels = m[1].split('.');
    if (labels.some((s) => !s)) return false;
    if (labels.length === 1) return !!m[2] && /[A-Za-z]/.test(m[1]);
    const last = labels[labels.length - 1];
    return (/^[A-Za-z]{2,}$/.test(last)
      || labels.every((s) => /^\d+$/.test(s)));
  }
  function slashDetect(el) {
    // 真实打字上下文恒清入口③的无令牌标记（防残留
    // 标记压掉真令牌的剥离）。
    delete el.dataset.slashNone;
    // 令牌出标记元素（混排矩阵样式丢根治）：行内种子
    // 选中打字后光标仍在 mark/code/strong/em/s 元素内，
    // 续打 /令牌 落元素内——B 套用嵌套进 A 面、涂装派生
    // 不成形（highlight×strikethrough/code×formula 实
    // 证）。令牌在元素尾时把令牌文本节点移到最外标记
    // 元素之后、光标随之，B 与 A 成同级混排。令牌不在
    // 元素尾（标记中段打 /）不搬、保持原语义。
    {
      const sel0 = window.getSelection();
      if (sel0 && sel0.rangeCount && sel0.isCollapsed) {
        const anchor = sel0.anchorNode;
        const markEl = anchor && anchor.parentElement
          ? anchor.parentElement.closest('mark,code,strong,em,s,b,i,u,a') : null;
        if (markEl && el.contains(markEl) && anchor.nodeType === 3) {
          const upto = anchor.textContent.slice(0, sel0.anchorOffset);
          const slashIx = upto.lastIndexOf('/');
          const tail = slashIx >= 0 ? upto.slice(slashIx) : '';
          if (tail && !/\s/.test(tail)
              && markEl.textContent.endsWith(tail)
              && sel0.anchorOffset === anchor.textContent.length) {
            let outer = markEl;
            while (outer.parentElement && outer.parentElement !== el
                && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(outer.parentElement.tagName)) {
              outer = outer.parentElement;
            }
            const tokenNode = anchor.splitText(slashIx);
            outer.parentNode.insertBefore(tokenNode, outer.nextSibling);
            const r = document.createRange();
            r.setStart(tokenNode, tokenNode.textContent.length);
            r.collapse(true);
            sel0.removeAllRanges();
            sel0.addRange(r);
            mnNote('slash token lifted out of mark bid=' + el.dataset.bid);
          }
        }
      }
    }
    // 零宽光标锚剥除与 caretInfo 偏移坐标同口径，
    // 否则标题尾打 / 时 query 混入锚、面板过滤无项。
    const t = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const panel = document.getElementById('slash-panel');
    const c = caretInfo(el);
    const before = t.slice(0, c.offset);
    const slashAt = before.lastIndexOf('/');
    const query = slashAt >= 0 ? before.slice(slashAt + 1) : null;
    let urlToken = false;
    if (slashAt >= 0) {
      // token = 光标前非空白串全段（非只到当前斜
      // 杠）：首斜杠前的 host 段与内嵌 scheme 都在
      // 其中，判据见 isUrlSlashToken。
      const tokMatch = before.match(/\S+$/);
      const tok = tokMatch ? tokMatch[0].replace(/^[([{<"'"‘]+/, '') : '';
      urlToken = isUrlSlashToken(tok);
    }
    if (query !== null && !/\s/.test(query) && query.length <= 30 && !urlToken) {
      el.dataset.slashPos = String(slashAt);
      el.dataset.slashLen = String(query.length + 1);
      const a = slashCaretAnchor(el);
      slashFollowBid = el.dataset.bid;
      slashFollowLast = a;
      dioxus.send(JSON.stringify({ op: 'slash', id: el.dataset.bid, filter: query, x: a.x, y: a.y, b: a.b }));
      // 面板入树触发 Dioxus 重渲时，mdsrc 可能短暂失焦并
      // 落到邻接 .run-host；后续过滤词打进错块、面板被关
      // （MB-C「编辑态内打 / 开菜单」失败根因）。双 rAF 等
      // 重渲落定后夺回令牌末光标。
      // 陈旧恢复守卫（fix/long-url-typing 重排根
      // 因）：旧守卫只认 activeElement===cur，游程
      // 段的 activeElement 恒为 .run-host 宿主、守
      // 卫永不命中——每键的双 rAF 恢复都在约两帧后
      // 把光标拽回该键时刻的 keepOff，打字间隔小
      // 于两帧时后续字插进已打文本中间（/heading1
      // 快打成 /headn1gi、长 URL 段内重排实证）。恢
      // 复只在光标确已离开本块时才成立：选区锚点
      // 仍在本块 = 键入正落对位置，恢复即破坏，跳
      // 过并记 Diag 决策行（同 bid 只报一次）。
      const keepBid = el.dataset.bid;
      const keepOff = slashAt + 1 + query.length;
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          const cur = root.querySelector('[data-bid="' + keepBid + '"]');
          if (!cur || document.activeElement === cur) return;
          const sel = window.getSelection();
          if (sel && sel.rangeCount && sel.anchorNode
              && cur.contains(sel.anchorNode)) {
            mnNote('slash focus restore skipped caret-in-block bid=' + keepBid + ' src=editor-js-bridge');
            return;
          }
          if (typeof window.__mnFocus === 'function') window.__mnFocus(keepBid, keepOff);
          else focusHost(cur);
        });
      });
    } else if (panel || el.dataset.slashPos) {
      // slashPos 在位 = slash op 已发未关，面板或
      // 尚在 dioxus 队列未入 DOM，关面照发不丢。
      delete el.dataset.slashPos;
      dioxus.send(JSON.stringify({ op: 'slashClose' }));
    }
  }

  function processInput(el) {
    if (musicPasteRecover(el)) return;
    if (el.dataset.btype === 'mdsrc') {
      dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      // 编辑态内再套用（双态套用批 §2.8③）：源码块
      // 内打 / 同开斜杠菜单——换项经 op_convert 的
      // strip-then-wrap 换骨架、paragraph 脱骨架、
      // 行内命令走字面标记包裹（keydown 面板分支与
      // __mnInlineSrc 分流）。
      slashDetect(el);
      // 标脏入打字增量同步/卸载保险丝（AL-5 杀页根
      // 治）：mdText 已逐键落模型并当笔落盘，脏集给
      // 的是 pagehide/hidden 同步保险丝尾巴——杀页
      // 时异步落盘赶不上的最后键入靠它恢复，与普通
      // 段同口径。
      scheduleInputSync(el);
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊：文本只作待解析 URL 复检，绝不进斜杠
      // 检测（URL 里的 '/' 会误触面板）也不落模型
      dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      return;
    }
    // 批 4 B-4：自此以下分支（代码块早退 / 常规打字）全
    // 部纳入打字增量同步调度——标脏 + 80ms 防抖，停顿后
    // 落模型。mdsrc 已在上方标脏后返回（逐键 mdText 落
    // 模型+落盘、脏集供保险丝），musicInput（不落模
    // 型）不经此点。高亮/胶囊成形
    // 自 S1 起由落模型后的派生重涂承担（__mnPaint），本
    // 处不再有事件成形分支。
    scheduleInputSync(el);
    if (el.dataset.btype === 'codeBlock') return;
    slashDetect(el);
    // 智能前缀不在桥侧单独触发（批 4 笔 3 清理）：打字已
    // 由上方 scheduleInputSync 以同一 80ms 防抖落模型，
    // Rust 侧在 inputSync 消息尾以 apply_smart_prefix 扫
    // 全文转换（与原版「落模型后同尾扫前缀」同构，面板/
    // 链接表单守卫在 Rust 侧）。旧桥侧模式门控 pasteSync
    // 防抖与之同内容重复，已删。
  }

  root.addEventListener('focusin', (e) => {
    const el = editableOf(e);
    if (el) {
      // 游程段落的 focusin 只到宿主、活动段由光标段跟踪
      // 器发 focusBlock（陷阱 3）；本监听只接管自带宿主
      // 的块（hostOf(el) === el：codeBlock/mdsrc/胶囊）。
      if (hostOf(el) !== el) return;
      lastFocusBid = el.dataset.bid;
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: el.dataset.bid }));
    }
  });

  root.addEventListener('pointerdown', (e) => {
    resetArrowGoal();
    // 点原子块同样刷新「最近聚焦」标记（B-9 engaged 判定用：
    // 点别的块即解除音乐胶囊的 engaged，与原版点击清
    // activeMusicInputId 同口径；点胶囊本尊经其 blk-wrap
    // 刷新为胶囊自身 bid，与 focusin 的落值一致、engaged
    // 不解除）。
    const wrap = e.target && e.target.closest ? e.target.closest('.blk-wrap') : null;
    if (wrap) lastFocusBid = wrap.getAttribute('data-wrapbid');
  }, true);

  root.addEventListener('focusout', (e) => {
    let el = editableOf(e);
    if (!el && caretBid && e.target && e.target.closest && e.target.closest('[contenteditable]')) {
      // 宿主失焦且选区已撤（部分 WebKit blur 后选区即空，
      // editableOf 无从解析）：离焦段 = 跟踪器记的光标段，
      // blurBlock 与下方失焦锚定判定以它为准（陷阱 3 的
      // 失焦侧）。
      el = root.querySelector('[data-bid="' + caretBid + '"]');
      if (el) mnNote('focus host-focusout bid=' + caretBid);
    }
    if (el) {
      if (el.dataset.bid === caretBid) caretBid = null;
      // 结构性卸载不算用户失焦（批七修复线，与下方回顶判
      // 定同口径整段对齐）：宿主/块被重渲染替换时浏览器对
      // 脱离文档的节点补发 focusout，若照发 blurBlock 会把
      // active_edit 误清——焦点存续由落点守卫
      // （__mnFocusAtMount）与随后的 focusBlock 记账，不靠
      // 这次伪失焦。判据 = 事件目标已不在文档内（真失焦时
      // 目标恒在文档内、blur 先于任何结构变更发生）。
      // 组字标志随失焦强制复位（iOS 失焦可能不补发
      // compositionend，卡 true 会吞后续全链）。
      resetComposing('focusout', el.dataset.bid);
      // 失焦即时 flush（裁定5 关键节点）：不等 80ms 防
      // 抖，脏尾巴当拍落模型并发起落盘；保险丝同步刷
      // 新戳（组字已复位，collect 不再排除本块）。
      stashPendingInput();
      flushInputSync();
      // AL-5 改判（用户 2026-12-07）：焦点转移即提交。
      // 桥侧判定面：relatedTarget 明确落不同 bid / 他块
      // md-hit / 离开编辑面（null、标题 input 等）→ 提
      // 交原 mdsrc 块；同块内移动、斜杠面板交互不提交；落游程宿主
      // （relatedTarget 无 bid 的 contenteditable）时桥
      // 判不出目标段， defer 给 Rust focusBlock 臂按新
      // 焦点 bid 兜底（面板开着时该臂有守卫，见
      // dispatch.rs）。结构性卸载（目标已脱离文档）不
      // 算用户失焦、不提交。mdCommit 自行 blur 以
      // mdCommitting 标记防重复提交。
      if (!document.contains(e.target)) {
        mnNote('focus focusout structural-skip bid=' + el.dataset.bid + ' src=editor-js-bridge');
      } else {
        dioxus.send(JSON.stringify({ op: 'blurBlock', id: el.dataset.bid }));
        if (el.dataset.btype === 'mdsrc' && !mdCommitting.has(el.dataset.bid)) {
          const rt = e.relatedTarget;
          const inPanel = rt && rt.closest && rt.closest('#slash-panel');
          const rtBidEl = rt && rt.closest ? rt.closest('[data-bid]') : null;
          const rtHit = rt && rt.closest ? rt.closest('.md-hit') : null;
          const rtHitBids = rtHit ? (rtHit.dataset.bids || '').split(',') : [];
          const panelOpenForEl = !!document.getElementById('slash-panel')
            && slashFollowBid === el.dataset.bid;
          let verdict = null;
          if (inPanel) verdict = 'keep-panel';
          else if (rtBidEl && rtBidEl.dataset.bid === el.dataset.bid) verdict = 'keep-same-block';
          else if (rtHitBids.includes(el.dataset.bid)) verdict = 'keep-same-block';
          // 落他块 md-hit：不先行提交——点击进入单点
          // （enter_md_source）以 MdEdit 单槽移交完成原
          // 块转渲染；先行 mdDone 会重渲摘掉 click 目
          // 标节点、进入动作丢失（单槽移交探针实证）。
          else if (rtHit) verdict = 'keep-slot-transfer';
          else if (rtBidEl) verdict = 'commit-other-block';
          else if (!rt && panelOpenForEl) verdict = 'keep-panel-transient';
          else if (!rt) verdict = 'commit-leave';
          else if (rt.closest && rt.closest('[contenteditable]')) verdict = 'defer-host';
          else verdict = 'commit-leave';
          const verdictWhy = {
            'keep-panel': '焦点进斜杠面板、不提交',
            'keep-same-block': '同块内移动、不提交',
            'keep-panel-transient': '面板开着的瞬时失焦、不提交',
            'keep-slot-transfer': '焦点落他块渲染热区、单槽移交由点击进入完成、不先行提交',
            'commit-other-block': '焦点落他块、提交原块',
            'commit-leave': '焦点离开编辑面、提交原块',
            'defer-host': '落游程宿主、桥判不出目标段、交 Rust focusBlock 兜底判定',
          }[verdict] || verdict;
          mdNote('md链 focusout → 判定 ' + verdict + '（' + verdictWhy + '）'
            + ' bid=' + el.dataset.bid + ' rtBid=' + (rtBidEl ? rtBidEl.dataset.bid : '-'));
          if (verdict === 'commit-leave') {
            // relatedTarget 为空含瞬时重挂载失焦（单槽
            // 移交后新 mdsrc 挂载即 blur 的实证）：延后
            // 复核，焦点回到本块则取消提交，真离开才提
            // 交。明确落他块（commit-other-block）不延后。
            const leaveBid = el.dataset.bid;
            setTimeout(() => {
              const cur = root.querySelector('[data-bid="' + leaveBid + '"]');
              if (!cur || cur.dataset.btype !== 'mdsrc' || mdCommitting.has(leaveBid)) return;
              const ae = document.activeElement;
              const sel = window.getSelection();
              const anchorIn = sel && sel.anchorNode && cur.contains(sel.anchorNode);
              if (ae === cur || anchorIn) {
                mdNote('md链 focusout 延后复核 → 焦点已回本块、取消提交 bid=' + leaveBid);
                return;
              }
              mdNote('md链 focusout 延后复核 → 焦点确已离开、提交原块 bid=' + leaveBid);
              mdCommit(cur, 'focus-transfer-leave');
            }, 150);
          } else if (verdict.startsWith('commit')) mdCommit(el, 'focus-transfer');
        }
      }
      // 失焦锚定保持（2026-12-24 用户裁定，取代滚动审计
      // S8 原版失焦回顶）：收键盘/失焦只改可视区，停留
      // 位置恒保持，不强制回顶、不压 ed_scroll。S8 回顶
      // 与同日收键盘锚定保持（core.js syncKbVar）互斥，
      // 真机日志 blur 后 force unscrolled 即重置写者。
      // 决策行记写者点真值（R53）：真离开编辑区才记，
      // 结构性卸载与编辑区内迁移不记。
      requestAnimationFrame(() => {
        if (!document.contains(el)) return;
        const active = document.activeElement;
        if (active && active.closest && (active.closest('.editor-body') || active.closest('.editor-title-dock'))) return;
        mnNote('blur anchor keep scrollY=' + Math.round(window.scrollY || 0)
          + ' bid=' + el.dataset.bid + ' src=editor-js-bridge');
      });
    }
  });

  // 画布空白点按落焦（原版 .editor-body 单一 contentEditable
  // 宿主的原生落焦在分块架构下的等价路由）：原版点在 body
  // 本体（未命中任何块）时，浏览器把光标放到最近文本位——
  // 正文下方空白即最后一个块的末尾（空备忘即唯一空段、亦
  // 即首行；双栏独立模式下每栏各自成宿主、同理按栏落焦）。
  // 分块架构下 body/栏本体不是可编辑元素，这类点击原本无
  // 人接管成死区（实测：空备忘只有首行约 28px 可点、body
  // 盒内其余空白与有内容备忘文末下方空白点按皆无落焦）。
  // 路由口径：命中 body/栏本体，且点位在该栏最后一个单元
  // 的顶边之下（尾部空白区；块间空隙在末单元顶边之上、不
  // 干预）→ 聚焦该栏最后一个可编辑文本单元、光标落其末
  // 尾（文末尾随空段恒物化，落点即其 0 位）。栏内无可编
  // 辑单元时回退全 doc 最后一个可编辑单元（空备忘点在空
  // 右栏区域也落首段）。命中任何块（wrap/[data-bid]）一
  // 律不走本路由，由调用点守卫。
  // 触发时机（真机定案后重构）：v1 仅在 click 阶段触发，
  // 真机失效——iOS 的 click 是 touchend 后合成的兼容事
  // 件、非可信用户激活，click 阶段的编程式 focus/选区不
  // 带键盘（路由触发与目标经 Diag 证实无误，失效在执行
  // 时机）。现行主路前移到 pointerup 手势内同步执行（真
  // 实手势事件，与选区点按手势内同步聚焦同款约束）：
  // pointerdown 捕获记画布点按，pointerup 同指针位移
  // ≤10px 即路由；pointerdown 本身不落焦（按下时点按/滚
  // 动/长按意图未定，免污染按压状态机判据）。click 降为
  // 兜底（无 Pointer Events 的环境与键盘/程序化 click），
  // 主路已落焦的点按在 1s/≤2px 内去重跳过。滚动手势位
  // 移超阈或经 pointercancel 清记录，均不触发；长按空白
  // 超 480ms（与卡拾起同口径）松手不落焦/插段，合成
  // click 同手势抑制；长按拾起走 pointerdown 链，其按
  // 下点在块内、本就不记画布点按。
  // 关键区分：跨段拖拽选区（及一切起于块内的拖拽）在异元
  // 素上释放时，click 的 target 是共同祖先 body 本体——与
  // 真空白点按同形。故路由另以两道守卫定性：手势起点必须
  // 同在画布本体（按下点不在任何块内），且 click 时刻原
  // 生选区已收拢（真点按落下时浏览器先收拢选区；拖拽选
  // 区未收拢则不是点按）。缺一即不是空白点按，不路由
  // （B-8 回归实证：无此守卫时拖拽收尾的 click 会把选区
  // 拽塌到文末）。
  // 落焦区域扩展（用户 2026-11-23 新规，覆盖原先与原版一
  // 致的盒边界）：受理区域从 .editor-body 盒扩为头部以下
  // 全屏——.detail 背景区（body 盒外的 .editor-pad/.detail
  // 本体、反链区背景）点按同走本路由：同一 canvasTap 记
  // 录、同一位移与选区守卫、同一目标解析（背景落点以点
  // 位 X 在 body 各栏间解析 scope，与点在 body 本体同分
  // 支；落点按 below-mid 改判（2026-12-07）：块下方空白
  // → 下一单元行首、无下一单元 → 文末新建段，末块已是
  // 空文本块则只聚焦它防堆积）。头部区域
  // （标题胶囊坞所在的上部）排除：坞是 .detail 的兄弟、
  // fixed 且 pointer-events:none，点头部带穿透落到
  // .editor-pad、落点元素判不出头部，故以坞下缘为几何边
  // 界在 pointerdown 守（地标 = .editor-title-dock 下
  // 缘）。背景区来源记入 below 决策行 via=detailbg 与画
  // 布口径区分（兜底 canvasFocus 路径仍记 canvas focus
  // -> {bid} (detailbg)）。
  let canvasPressOnCanvas = false;
  let canvasPressDetailBg = false;
  // 背景区落点判定：target 在 .detail 内且不在
  // .editor-body 内（body/栏本体走画布口径）、不命中任何
  // 块（[data-bid]/.blk-wrap）与交互元素（button/a/
  // input/textarea/select/label/contenteditable——反链条
  // 目是真 button 归此排除；斜杠面板单独排除），即点在
  // 背景层本身。头部排除不在此判定内，由 pointerdown 的
  // 几何边界单独守。
  function isDetailBgTarget(t) {
    return !!t && !!t.closest
      && !!t.closest('.detail')
      && !t.closest('.editor-body')
      && !t.closest('[data-bid]') && !t.closest('.blk-wrap')
      && !t.closest('button, a, input, textarea, select, label, [contenteditable="true"]')
      && !t.closest('#slash-panel');
  }
  // 手势内落焦的点按记录：canvasTap 记画布本体按下的主指
  // 针与按下坐标，pointerup 主路据此在手势内同步落焦；
  // canvasTapDone 记主路已落焦的点位与时刻，供紧随其后
  // 的合成 click 兜底去重。
  // canvasEcho 是触摸手势的兼容回声抑制记录：触摸点按在
  // pointerup 之后还有 touchend，浏览器据未取消的
  // touchend 生成兼容 mousedown/mouseup/click——其中
  // mousedown 的默认动作（焦点移向按下点）会把主路刚落
  // 进可编辑单元的焦点 blur 掉、选区随之塌陷（box 微探
  // 针 trace 实证：focusin 于 pointerup 内发生、选区在
  // 兼容 mousedown 后 focusout 丢失；鼠标手势的真
  // mousedown 在 pointerup 之前、合成 PointerEvent 无
  // 回声，均不受此病）。故主路对触摸落焦成功时武装本记
  // 录，由紧随其后同手势的 touchend 取消（见下方监听），
  // 从源头掐断整串回声：该手势已被指针路径完整处理，
  // click 兜底对触摸点按不再到达（去重逻辑保留给鼠标与
  // 程序化 click）。记录一次性：命中/取消/新按下即清。
  let canvasTap = null;
  let canvasTapDone = null;
  // 长按空白抑制记录：按下超 480ms（与卡拾起同口径）
  // 松手不落焦/插段，合成 click 兜底同手势亦不路由
  // （见 pointerup 时长门与 click 去重）。
  let canvasTapLong = null;
  let canvasEcho = null;
  root.addEventListener('pointerdown', (e) => {
    const t = e.target;
    canvasPressOnCanvas = !!t && !!t.closest
      && !t.closest('[data-bid]') && !t.closest('.blk-wrap')
      && (t.classList && (t.classList.contains('editor-body')
          || t.classList.contains('editor-column')
          || t.classList.contains('editor-pad')));
    canvasPressDetailBg = false;
    if (!canvasPressOnCanvas && isDetailBgTarget(t)) {
      // 头部排除（几何口径）：头部坞 .editor-title-dock 是
      // .detail 的兄弟节点、position:fixed 且 pointer-
      // events:none，点头部带会穿透落到 .editor-pad 上、
      // 落点元素判不出头部——以坞的下缘为界（坞缺失时以
      // body 顶边为界、再缺失则不受理），按下点在界线之
      // 上不记背景点按。
      const dock = root.querySelector('.editor-title-dock');
      const bodyEl = root.querySelector('.editor-body');
      const boundary = dock ? dock.getBoundingClientRect().bottom
        : (bodyEl ? bodyEl.getBoundingClientRect().top : Infinity);
      canvasPressDetailBg = e.clientY >= boundary;
    }
    canvasTap = null;
    canvasTapLong = null;
    canvasEcho = null;
    if ((canvasPressOnCanvas || canvasPressDetailBg)
      && (e.isPrimary === undefined || e.isPrimary)
      && (e.pointerType !== 'mouse' || e.button === 0)) {
      canvasTap = { id: e.pointerId, x: e.clientX, y: e.clientY, t: Date.now() };
    }
  }, true);
  // AL-7：单元下方空白 → 下一单元行首。渲染态 MD 块与
  // 普通块统一（2026-12-07 实测修正）。
  //
  // 旧口径只认 .md-hit：普通段落（run-host）下缘点击落
  // 空，canvasFocusRoute 末尾 return false，浏览器默认
  // 把焦点清到 body（实测 act=BODY、anchor 无 data-bid
  // 祖先、off=9）。用户侧表现为「点正文空白，光标没了」。
  // 现按「顶层单元」统一解析：md-hit（data-bids）与承载
  // data-bid 的 run-host 同权，落点复用 focusBlock +
  // __mnFocus(AtMount) / insertPara after。
  function unitEls(scope) {
    const host = scope || root.querySelector('.editor-body');
    if (!host) return [];
    const out = [];
    for (const el of Array.from(host.children)) {
      if (el.nodeType !== 1) continue;
      if (el.classList.contains('md-hit')
          || el.hasAttribute('data-bid')
          || el.querySelector('[data-bid]')) out.push(el);
    }
    return out;
  }
  // 命名须与拖拽引擎的 unitBids 区分：同名 function 声明
  // 同作用域后者覆盖前者（hoisting），below 落点曾因此
  // 实际跑的是拖拽版（run-host 只取首 bid），点文末空白
  // 锚到宿主首段、焦点落已存在的第二段而非新建段
  // （probe_canvas_focus 存量红 36 定因之一，2026-12-07）。
  function gapUnitBids(unit) {
    if (!unit || !unit.getAttribute) return [];
    const raw = unit.getAttribute('data-bids')
      || unit.getAttribute('data-bid') || '';
    if (raw) {
      return raw.split(',').map((s) => s.trim()).filter(Boolean);
    }
    // 一个 run-host 可承载多段（同一宿主的连续行），须取
    // 全部——fromBid 用末个，否则 insertPara 会锚到宿主首
    // 段、把焦点打到已存在的段而非新建。
    return Array.from(unit.querySelectorAll('[data-bid]'))
      .map((e) => e.getAttribute('data-bid'))
      .filter(Boolean);
  }
  function unitNext(unit) {
    if (!unit || !unit.parentElement) return null;
    const list = unitEls(unit.parentElement);
    const i = list.indexOf(unit);
    return i >= 0 && i + 1 < list.length ? list[i + 1] : null;
  }
  function focusBidHead(bid) {
    dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid }));
    if (typeof window.__mnFocusAtMount === 'function') window.__mnFocusAtMount(bid, 0);
    else if (typeof window.__mnFocus === 'function') window.__mnFocus(bid, 0);
  }
  // via 记落点来源（canvas/detailbg/mdhit）：below 路由
  // 不再走 canvasFocus op，来源只剩本决策行可读；mdNote
  // 带 seq 防同串去重吞重复决策（恰 +1 的去重判据靠它）。
  function focusBelowUnit(unit, via) {
    const bids = gapUnitBids(unit);
    const fromBid = bids.length ? bids[bids.length - 1] : null;
    if (!fromBid) return false;
    const next = unitNext(unit);
    if (next) {
      const nb = gapUnitBids(next);
      const atomic = !!(next.closest('.atomic')
          || (next.classList.contains('blk-wrap')
              && !next.isContentEditable));
      if (!atomic && nb.length) {
        focusBidHead(nb[0]);
        mdNote('md below ' + fromBid + ' -> ' + nb[0] + ' via=' + (via || 'canvas'));
        return true;
      }
      // 下一单元无文本面（卡片等原子块）：卡后插段（对齐 iOS trailing）
      dioxus.send(JSON.stringify({ op: 'insertPara', id: fromBid, where: 'after', kind: 'card' }));
      mdNote('md below ' + fromBid + ' -> new (before atomic) via=' + (via || 'canvas'));
      return true;
    }
    // 无下一单元：锚块已是空文本块时只聚焦锚块防空段堆
    // 积（iOS focusHotZone 同口径）。判据先认 DOM 所见：
    // 打字后退格删空的同步回模型有滞后，只认模型会在
    // 「删空后立刻点下方」误判非空而新建（探针实测）；
    // DOM 无锚元素（md-hit 渲染态）时交 Rust insertPara
    // 臂以模型判据兜底（dispatch 同守卫）。
    const anchorEl = root.querySelector('[data-bid="' + fromBid + '"]');
    const anchorType = anchorEl && anchorEl.getAttribute('data-btype');
    if (anchorEl
      && ['paragraph', 'heading', 'quote', 'todo'].indexOf(anchorType) >= 0
      && (anchorEl.innerText || '').replace(/\u00a0/g, ' ').trim() === '') {
      focusBidHead(fromBid);
      mdNote('md below ' + fromBid + ' -> ' + fromBid + ' (empty) via=' + (via || 'canvas'));
      return true;
    }
    dioxus.send(JSON.stringify({ op: 'insertPara', id: fromBid, where: 'after' }));
    mdNote('md below ' + fromBid + ' -> insertPara via=' + (via || 'canvas'));
    return true;
  }
  function unitGapAt(scope, clientY) {
    if (!scope) return null;
    const units = unitEls(scope);
    let best = null;
    let bestBottom = -Infinity;
    for (const u of units) {
      const r = u.getBoundingClientRect();
      if (r.height <= 0) continue;
      if (r.bottom <= clientY + 0.5 && r.bottom > bestBottom) {
        best = u;
        bestBottom = r.bottom;
      }
    }
    if (!best) return null;
    const next = unitNext(best);
    if (next) {
      const nt = next.getBoundingClientRect().top;
      if (clientY >= nt - 0.5) return null;
    }
    return best;
  }
  function canvasFocusRoute(e) {
    if (!canvasPressOnCanvas && !canvasPressDetailBg) return false;
    const selNow = window.getSelection();
    if (selNow && selNow.rangeCount && !selNow.isCollapsed) return false;
    const body = root.querySelector('.editor-body');
    if (!body) return false;
    const t = e.target;
    const viaDetailBg = isDetailBgTarget(t);
    // 末块下方空白落在 .editor-pad（body 的外层 padding 带），
    // 不含 .editor-body/.editor-column——2026-12-07 实测：
    // 该点位早退导致「末块下缘点击不新建段、焦点落回末块首」。
    const onPad = !!(t.classList && t.classList.contains('editor-pad'));
    let scope = null;
    if (t === body || viaDetailBg || onPad) {
      const cols = Array.from(body.querySelectorAll(':scope > .editor-column'));
      if (!cols.length) {
        scope = body;
      } else {
        scope = cols.find((c) => {
          const r = c.getBoundingClientRect();
          return e.clientX >= r.left && e.clientX <= r.right;
        }) || null;
        if (!scope) {
          // 横向落在栏间/栏外：取水平距离最近的栏
          let bestD = Infinity;
          for (const c of cols) {
            const r = c.getBoundingClientRect();
            const d = e.clientX < r.left ? r.left - e.clientX : e.clientX - r.right;
            if (d < bestD) { bestD = d; scope = c; }
          }
        }
      }
    } else if (t.classList && t.classList.contains('editor-column')) {
      scope = t;
    }
    if (!scope) return false;
    // 面外侧空白（2026-12-12 命中收窄）：热区随内容宽
    // 后，点面左右空白落该行文本光标（右→行末、左→行
    // 首），不串邻段/文末。md-hit 渲染段经 focusBlock
    // 标活动段翻可编辑面再挂载落点；可编辑单元按 y 找
    // 段落落边。空行（空段）同路落其光标、不新建。
    for (const u of unitEls(scope)) {
      const r = u.getBoundingClientRect();
      if (r.height <= 0 || e.clientY < r.top || e.clientY > r.bottom) continue;
      if (e.clientX <= r.right + 2 && e.clientX >= r.left - 2) break;
      const toEnd = e.clientX > r.right + 2;
      const bids = gapUnitBids(u);
      if (!bids.length) break;
      if (u.classList.contains('md-hit')) {
        dioxus.send(JSON.stringify({ op: 'focusBlock', id: bids[0] }));
        if (typeof window.__mnFocusAtMount === 'function') {
          window.__mnFocusAtMount(bids[0], toEnd ? 1000000000 : 0);
        }
        mdNote('md side-blank ' + bids[0] + ' -> ' + (toEnd ? 'end' : 'head'));
        return true;
      }
      const paras = Array.from(u.querySelectorAll('[data-bid]'))
        .filter((n) => n.isContentEditable);
      const para = paras.find((n) => {
        const pr = n.getBoundingClientRect();
        return e.clientY >= pr.top && e.clientY <= pr.bottom;
      }) || (toEnd ? paras[paras.length - 1] : paras[0]);
      if (para) {
        setCaretEdge(para, toEnd);
        dioxus.send(JSON.stringify({ op: 'focusBlock', id: para.dataset.bid }));
        mdNote('side-blank ' + para.dataset.bid + ' -> ' + (toEnd ? 'end' : 'head'));
        return true;
      }
      break;
    }
    // AL-7 块间空白：落在某 .md-hit 底缘与下一单元顶缘之间
    // → 下方一行行首（不再误走文末末单元）。
    const gapHit = unitGapAt(scope, e.clientY);
    if (gapHit) {
      focusBelowUnit(gapHit, viaDetailBg ? 'detailbg' : 'canvas');
      return true;
    }
    let units = Array.from(scope.querySelectorAll('[data-bid]'));
    let editables = units.filter((n) => n.isContentEditable);
    if (!editables.length && scope !== body) {
      // 本栏无可编辑单元（如空备忘的空右栏）：回退全 doc
      units = Array.from(body.querySelectorAll('[data-bid]'));
      editables = units.filter((n) => n.isContentEditable);
    }
    if (!editables.length) return false;
    const lastUnit = units[units.length - 1];
    if (!lastUnit) return false;
    if (e.clientY < lastUnit.getBoundingClientRect().top) return false;
    const target = editables[editables.length - 1];
    setCaretEdge(target, true);
    dioxus.send(JSON.stringify({ op: 'canvasFocus', id: target.dataset.bid, via: viaDetailBg ? 'detailbg' : 'canvas' }));
    return true;
  }

  // AL-7（任务28 改判内容底缘判据，与 iOS 同口径）：
  // 落点在内容底缘内（含标题字形下半）放行 Dioxus
  // enter_md_source；尾部空白带 → focusBelow。旧
  // 「过半即下」下单行标题半界落在字形中部，自然
  // 点按恒跳下方行首、预览态难进编辑。待办
  // checkbox 不归本路（进编辑/落下方均不做；另一
  // 线负责可点与 stopPropagation）。
  root.addEventListener('click', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    const hit = t.closest('.md-hit');
    if (!hit || !root.contains(hit)) return;
    if (t.closest('input[type="checkbox"], .todo-checkbox, [role="checkbox"]')) return;
    const rect = hit.getBoundingClientRect();
    if (!(rect.height > 0)) return;
    let contentBottom = rect.top;
    for (const child of hit.children) {
      contentBottom = Math.max(
        contentBottom, child.getBoundingClientRect().bottom);
    }
    if (contentBottom <= rect.top) contentBottom = rect.bottom;
    if (e.clientY <= contentBottom) {
      // pointerup 主路已发 mdEnter（映射落点在
      // 飞）：抑制同手势合成 click，防 Dioxus
      // onclick 无坐标进入覆盖落点（线 X 项5）。
      // 坐标差 ≤2px 且 1s 内同手势（与 canvasTap
      // 去重同口径）；键盘/程序化 click 无已发
      // 记录、照常放行走无坐标入口。
      if (mdEnterSent && Date.now() - mdEnterSent.t <= 1000) {
        const ddx = e.clientX - mdEnterSent.x;
        const ddy = e.clientY - mdEnterSent.y;
        if (ddx * ddx + ddy * ddy <= 4) {
          mdEnterSent = null;
          e.preventDefault();
          e.stopPropagation();
          if (typeof e.stopImmediatePropagation === 'function') e.stopImmediatePropagation();
          mdNote('md preview click suppressed after pointerup enter');
        }
      }
      return;
    }
    e.preventDefault();
    e.stopPropagation();
    if (typeof e.stopImmediatePropagation === 'function') e.stopImmediatePropagation();
    focusBelowUnit(hit, 'mdhit');
  }, true);

  // pointerup 主路（手势内同步落焦）：pointerdown 记下的
  // 画布点按在抬起时同指针、位移 ≤10px（与按压机触摸取
  // 消武装的 d2>100 同阈值）即判为点按，在 pointerup 事
  // 件内同步走落焦路由——落焦全程在真实手势内完成。触摸
  // 隐式指针捕获使抬起 target 恒为按下元素（body/栏本
  // 体），与路由入参形态恰合；桌面鼠标无捕获、target 为
  // 释放点元素，命中块时路由的 scope 解析自行早退。本监
  // 听注册序在按压状态机的 pointerup 清理之前，路由读取
  // 的 canvasPressOnCanvas 仍为本次手势的按下判据。
  root.addEventListener('pointerup', (e) => {
    if (!canvasTap || e.pointerId !== canvasTap.id) return;
    const tap = canvasTap;
    canvasTap = null;
    const dx = e.clientX - tap.x, dy = e.clientY - tap.y;
    if (dx * dx + dy * dy > 100) return;
    // 长按门（与卡拾起 480ms 同口径）：长按空白松手
    // 不是点按，不落焦/插段；抑制记录供同手势合成
    // click 兜底去重，短按行为不变。
    if (Date.now() - tap.t > 480) {
      canvasTapLong = { x: e.clientX, y: e.clientY, t: Date.now() };
      return;
    }
    if (canvasFocusRoute(e)) {
      canvasTapDone = { x: e.clientX, y: e.clientY, t: Date.now() };
      // 触摸手势另武装回声抑制（见 canvasEcho 注释）：
      // pen 的鼠标事件与真鼠标同序（mousedown 先于
      // pointerup）、无 pointerup 后回声，不武装。
      if (e.pointerType === 'touch') {
        canvasEcho = { x: e.clientX, y: e.clientY, t: Date.now() };
      }
    }
  });

  // 兼容回声掐断（捕获相、显式非被动）：武装在场且本次
  // touchend 是同手势的收尾（活动触点归零、抬起坐标与
  // 落焦位 ≤2px、1s 内，与 click 去重同口径）时取消它——
  // 兼容 mousedown/mouseup/click 随之不生成，主路落下的
  // 焦点与选区不再被回声默认动作冲掉。未命中（滚动等其
  // 他手势的 touchend）不干预；记录在命中、过期或手势取
  // 消时清除，不跨手势残留。
  root.addEventListener('touchend', (e) => {
    if (!canvasEcho) return;
    if (Date.now() - canvasEcho.t > 1000) { canvasEcho = null; return; }
    if (e.touches && e.touches.length > 0) return;
    for (const t of e.changedTouches) {
      const ddx = t.clientX - canvasEcho.x, ddy = t.clientY - canvasEcho.y;
      if (ddx * ddx + ddy * ddy <= 4) {
        canvasEcho = null;
        e.preventDefault();
        return;
      }
    }
  }, { capture: true, passive: false });
  root.addEventListener('touchcancel', () => { canvasEcho = null; }, true);

  // 点按落焦守卫（fix/web-atomize-2red）：点可编辑段时
  // 原生落焦先行，选区跟踪器随即发 focusBlock 换活动段
  // ——原活动段翻 md-hit 渲染态、游程宿主拆分重渲，被
  // 点段节点被替换，选区随旧节点丢失、焦点落 BODY（首
  // 点被吞；原段编辑/渲染高差一档时同坐标重点还会串到
  // 邻段，probe_seed_placeholder 八红实证）。机制整替：
  // pointerdown（重排前几何）记点按意图（bid + 源码偏
  // 移），pointerup 判为点按（位移 ≤10px、时长 ≤600ms，
  // 与斜杠行激活同阈值）即武装既有落点守卫
  // __mnFocusAtMount——目标节点被重挂载即对新节点重落
  // 焦点+光标，用户按键/点按/组字/焦点转他块即撤防，
  // 不与用户抢光标。拖选（位移超限或抬起时非折叠选
  // 区）、长按拾起（超时长）、原子面整选、checkbox/按
  // 钮不武装，各走既有路。空段点按同路落本段（偏移 0），
  // 面外空白不串邻段。
  let tapLand = null;
  root.addEventListener('pointerdown', (e) => {
    tapLand = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
      || (e.pointerType === 'mouse' && e.button !== 0)) return;
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('.mn-atom, button, input, .todo-checkbox, [role="checkbox"], #slash-panel')) return;
    const el = t.closest('[data-bid]');
    if (!el || !el.isContentEditable || !root.contains(el)) return;
    let off = null;
    if (document.caretRangeFromPoint) {
      // 首视觉行中间落段首根治：WKWebView 在首行行盒上
      // 缘/涂装面命中时 caretRangeFromPoint 可回块首边
      // 界（off=0），守卫/显式落焦拿假 0 把光标拽段首
      // （第二视觉行无此面、定位准确）。多 y 采样取首
      // 个非零落点；仍为 0 且点击远离文本左缘时判估算
      // 失效（off=null 不武装、不显式落焦，认原生落点）。
      for (const dy of [0, 4, -4, 8, -8]) {
        const r = document.caretRangeFromPoint(e.clientX, e.clientY + dy);
        if (r && el.contains(r.startContainer)) {
          const v = posFromNode(el, r.startContainer, r.startOffset);
          if (v > 0) { off = v; break; }
          if (off === null) off = v;
        }
      }
      if (off === 0) {
        const rect = el.getBoundingClientRect();
        const padL = parseFloat(getComputedStyle(el).paddingLeft) || 0;
        if (e.clientX > rect.left + padL + 24) off = null;
      }
    }
    if (off === null && (el.innerText || '').replace(/\u200b/g, '').trim() === '') off = 0;
    tapLand = {
      id: e.pointerId, bid: el.dataset.bid, off,
      x: e.clientX, y: e.clientY, t: Date.now(),
    };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = tapLand;
    tapLand = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && !sel.isCollapsed) return;
    let off = p.off;
    const el = root.querySelector('[data-bid="' + p.bid + '"]');
    // 触摸 pointerup 时 Safari 原生落点尚未投递（落点在
    // touchend/click 阶段），此时 caretInfo 读到的是点按前
    // 旧光标——以它覆盖 pointerdown 几何估算，守卫救援时
    // 会把光标拽回旧位（与落点差一字即跳一字，
    // fix_web_tap_caret_jump）。仅鼠标/笔（mousedown 已落
    // 点）才认 caretInfo 实测值。
    if (e.pointerType !== 'touch' && el && sel && sel.rangeCount
        && el.contains(sel.anchorNode)) {
      off = caretInfo(el).offset;
    }
    if (off === null || typeof window.__mnFocusAtMount !== 'function') return;
    window.__mnFocusAtMount(p.bid, off);
    // 显式落焦兜底（2026-12-14，与 iOS handleEditTap
    // 同口径）：原生点按未把选区落进本段（iOS Safari
    // 涂装元素 strong/mark/span/code 上未聚焦宿主）
    // 时手势内同步落焦，不依赖原生 caret 投递；原生
    // 已落本段则不干预（守卫只防重挂载丢焦）。
    const anchorIn = sel && sel.rangeCount && sel.anchorNode
      && el && el.contains(sel.anchorNode)
      && document.activeElement
      && (document.activeElement === el
        || document.activeElement.contains(el));
    if (!anchorIn && typeof window.__mnFocus === 'function') {
      window.__mnFocus(p.bid, off);
      mnNote('tap land explicit focus bid=' + p.bid + ' off=' + off);
    }
    mnNote('tap land guard armed bid=' + p.bid + ' off=' + off);
  }, true);
  root.addEventListener('pointercancel', () => { tapLand = null; }, true);

  // 预览面普通文本 pointerup 进源码（2026-12-14 面板
  // 统一同批）：.md-hit 进入旧只挂 Dioxus onclick
  // （click 阶段合成事件，iOS 非可信激活不带键盘/未
  // 达同族），主路前移 pointerup 手势内发 mdEnter op
  // （Rust 与 enter_md_source 同单点、幂等）。面面板
  // （apply.js faceOf 命中）/checkbox/wiki 导航/链接
  // 面不经此路；尾部空白带仍归上方捕获 click 的
  // focusBelow 分流（内容底缘判据同口径先行）。
  let mdHitPress = null;
  // 最近一次 mdEnter 已发记录（线 X 项5）：pointerup
  // 主路进源码后，同手势合成 click 须抑制——Dioxus
  // onclick 的无坐标进入（恒末尾）不得覆盖映射落点。
  let mdEnterSent = null;
  // 预览点按源码偏移（线 X 项5）：caretRangeFromPoint
  // 取被点段（data-src-start/end，UTF-16）+ 段内
  // 偏移（段首至落点的文本长，钳段界）；无标注段
  // 回 null（Rust 回落末尾）。pre 段文本含换行、
  // Range 文本长天然按行列累计，不另算行列。
  function mdPreviewSrcOffset(hit, x, y) {
    if (!document.caretRangeFromPoint) return null;
    const r = document.caretRangeFromPoint(x, y);
    if (!r || !hit.contains(r.startContainer)) return null;
    let el = r.startContainer.nodeType === 1
      ? r.startContainer : r.startContainer.parentElement;
    let start = null, end = null;
    while (el && el !== hit) {
      if (el.dataset && el.dataset.srcStart !== undefined) {
        const s = parseInt(el.dataset.srcStart, 10);
        const e2 = parseInt(el.dataset.srcEnd, 10);
        if (Number.isFinite(s) && s >= 0
            && Number.isFinite(e2) && e2 >= s) {
          start = s; end = e2; break;
        }
      }
      el = el.parentElement;
    }
    if (start === null) return null;
    const intra = document.createRange();
    intra.setStart(el, 0);
    intra.setEnd(r.startContainer, r.startOffset);
    // 段内偏移按文本节点逐段计长（Range.toString
    // 不计 <br> 等非文本节点、与源码坐标分叉，
    // §77 锁）：intersectsNode 认部分相交节点，
    // 终点文本节点按 endOffset 截取。
    let intraLen = 0;
    const walker = document.createTreeWalker(
      el, NodeFilter.SHOW_TEXT);
    let tn;
    while ((tn = walker.nextNode())) {
      if (!intra.intersectsNode(tn)) {
        if (intraLen > 0) break;
        continue;
      }
      if (tn === intra.endContainer) {
        intraLen += intra.endOffset;
        break;
      }
      intraLen += tn.textContent.length;
    }
    const off = start + Math.min(intraLen, end - start);
    return off;
  }
  root.addEventListener('pointerdown', (e) => {
    mdHitPress = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
        || (e.pointerType === 'mouse' && e.button !== 0)) return;
    const t = e.target;
    if (!t || !t.closest) return;
    const hit = t.closest('.md-hit');
    if (!hit || !root.contains(hit)) return;
    const excl = t.closest(
      'input[type="checkbox"], .todo-checkbox, '
      + '[role="checkbox"], a, strong, em, s, del, code, u, '
      + 'mark.moment-highlight, span.moment-highlight, '
      + 'span.mn-tag-text, sup.footnote-ref, .math-inline, '
      + 'span.mn-atom');
    // 块代码 pre>code 不入标记排除（线 X 项5：块
    // 代码点按走映射落行列位；行内 code 仍走面
    // 板排除）。
    if (excl && !(excl.tagName === 'CODE'
        && excl.closest('pre'))) return;
    // 落点在重排前几何上记账（pointerdown 坐标），
    // 与 tapLand 同口径。
    const off = mdPreviewSrcOffset(hit, e.clientX, e.clientY);
    mdHitPress = { hit, x: e.clientX, y: e.clientY,
      t: Date.now(), id: e.pointerId, off };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = mdHitPress;
    mdHitPress = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const rect = p.hit.getBoundingClientRect();
    let contentBottom = rect.top;
    for (const child of p.hit.children) {
      contentBottom = Math.max(
        contentBottom, child.getBoundingClientRect().bottom);
    }
    if (contentBottom <= rect.top) contentBottom = rect.bottom;
    if (e.clientY > contentBottom) return;
    const bids = (p.hit.dataset.bids || '').split(',')
      .filter(Boolean);
    if (!bids.length) return;
    // 组身份随 op 下传：列表组（多 bid）须经 Rust
    // merged_list_enter 合并回首块再进源码，只置首块
    // MdEdit 会单行进源码、组员留预览（2026-12-14 合
    // 流红定因：pointerup 先于 click 卸载 md-hit，
    // onclick 合并路永不达）。映射偏移 off 随 op
    // 下传（线 X 项5，无标注段不带 off、Rust 回落
    // 末尾）；已发记录供 click 抑制对账。
    const msg = { op: 'mdEnter', id: bids[0], bids };
    if (p.off !== null && p.off !== undefined) msg.off = p.off;
    dioxus.send(JSON.stringify(msg));
    mdEnterSent = { x: e.clientX, y: e.clientY, t: Date.now() };
    mdNote('md preview pointerup enter bid=' + bids[0]
      + ' group=' + bids.length + ' off=' + p.off);
  }, true);
  root.addEventListener('pointercancel', () => { mdHitPress = null; }, true);

  // 原子块点击（原版 use-editor-dom.js 的边缘区语义）：插段
  // 边带按块型分档（卡片类右 15%、附件/链接卡左右 28px，
  // 见处理内 B-13 注）；点中央 = 选中该块（块操作钮只在
  // 选中后出现）。按钮/链接/图片（开图片页）/图文文本区
  // （开面板）各自的行为优先，不发消息。
  root.addEventListener('click', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    // 点面板外关闭斜杠面板（斜杠审计 S9，原版口径；点别的块
    // 同样关闭，不再把面板钉在旧块上）。
    const sp = document.getElementById('slash-panel');
    if (sp && !t.closest('#slash-panel')) {
      dioxus.send(JSON.stringify({ op: 'slashClose' }));
    }
    if (t.closest('button, input, label')) return;
    const wrap = t.closest('.blk-wrap');
    if (!wrap) {
      if (t.closest('[contenteditable="true"]')) {
        dioxus.send(JSON.stringify({ op: 'clearSelect' }));
      } else if (!t.closest('[data-bid]')) {
        // 画布空白点按（body/栏本体）：落焦路由（见
        // canvasFocusRoute）；命中任何块状元素（含 md 预
        // 览等无 wrap 的 [data-bid]）不走此路。此处仅为兜
        // 底：主路已在 pointerup 手势内落焦的点按，其合
        // 成 click 在 1s 内且坐标差 ≤2px 时去重跳过（免
        // Diag 双记与二次落点扰动）；未命中去重才调用
        // （无 Pointer Events 的环境、键盘/程序化 click）。
        let dup = false;
        if (canvasTapDone && Date.now() - canvasTapDone.t <= 1000) {
          const ddx = e.clientX - canvasTapDone.x, ddy = e.clientY - canvasTapDone.y;
          dup = ddx * ddx + ddy * ddy <= 4;
        }
        // 长按空白的合成 click 同手势抑制（pointerup
        // 时长门已判非点按，兜底不得绕门落焦/插段）。
        if (!dup && canvasTapLong && Date.now() - canvasTapLong.t <= 1000) {
          const ddx = e.clientX - canvasTapLong.x, ddy = e.clientY - canvasTapLong.y;
          if (ddx * ddx + ddy * ddy <= 4) { dup = true; canvasTapLong = null; }
        }
        if (!dup) canvasFocusRoute(e);
      }
      return;
    }
    const bid = wrap.getAttribute('data-wrapbid');
    if (!bid) return;
    const r = wrap.getBoundingClientRect();
    const x = e.clientX - r.left;
    // 插段区按块型分档（批 1 B-13，原版 use-editor-dom 口径）：
    // 卡片类（imgTextCard/imageTextRow/image/gallery/
    // musicCard/divider）只有右侧 15% 插段区、无左侧区——
    // 旧实现统一 28px 时宽卡左侧误触插段、右侧 15% 区内
    // （28px 之外）又点不中；附件/链接卡类维持左右 28px；
    // 其余类型维持既有 28px 双侧口径。块型由渲染侧写在
    // blk-wrap 的 data-wtype 上。卡片右区判定先于图文文本
    // 区/可编辑区早退（原版同序：先几何区、后图区/文本
    // 区）——否则右区落在 .itc-text 上被开面板吞掉、整区
    // 失效。
    const wtype = wrap.getAttribute('data-wtype') || '';
    const CARD_TYPES = ['imgTextCard', 'imageTextRow', 'image', 'gallery', 'musicCard', 'divider'];
    const isCard = CARD_TYPES.indexOf(wtype) >= 0;
    // 画廊操作条整条即追加入口（原生 addBar 整条可点同
    // 口径）：条上点按不走右 15% 插段区，下方 gallery 分
    // 支的 .gallery-add-bar 路由接住。
    if (isCard && x > r.width * 0.85 && !t.closest('.gallery-add-bar')) {
      // kind=card 标记供 Rust 侧区分落段语义：卡片右区恒
      // 新插一段（原版「新增一行」），附件右区才是聚焦既有
      // 下一段（见 editor.rs insertPara 臂）。
      dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'after', kind: 'card' }));
      return;
    }
    // 卡片编辑门禁（卡片交互专项）：带内部可编辑子区域的
    // 卡（图文卡/左图右字/图片/画廊）按编辑态分流子区域
    // 点按——非编辑态：文本区拦下开表（stopPropagation 阻
    // 断 Dioxus 委托，本处理在 #editor-root 冒泡先于委托
    // 触发）、只选中卡片（图文文本区原 clearSelect 口径就
    // 此统一为选中，与左图右字卡既有落点一致）；图片区不
    // 干预（开图片页/选中照旧）。编辑态：文本区放行开表；
    // 图片区拦下图片页、直调系统选图（cardPick）。右 15% 插
    // 段区判定在前，本段不改变其落点。
    const cardEditing = wrap.classList.contains('card-editing');
    // 加图门禁拦截回传（feat_web_diag_decision_coverage）：
    // 常态点图面按定案不开选图器（防误触），此前该路无
    // 任何行、Diag 读不出门禁拦下过；只记行、不改落点。
    if (!cardEditing && t.closest('.itc-img-wrap, .itr-img, .gallery-grid img, .atomic-placeholder')) {
      mnNote('card gate: image tap in normal state, picker blocked bid=' + bid + ' src=editor-js-bridge');
    }
    if (wtype === 'imgTextCard' || wtype === 'imageTextRow') {
      if (t.closest('.itc-text, .itr-text')) {
        if (cardEditing) return;
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'selectBlock', id: bid }));
        return;
      }
      if (cardEditing && t.closest('.itc-img-wrap, .itr-img')) {
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'set' }));
        return;
      }
    } else if (wtype === 'image') {
      if (cardEditing && t.closest('img, .atomic-placeholder')) {
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'set' }));
        return;
      }
    } else if (wtype === 'gallery') {
      if (cardEditing) {
        // 有图态追加入口 = 格网下方整宽操作条（2026-11-28
        // 改判，与原生 addBar 同形）：整条直达 galleryAdd
        // 追加链（index=None），与空态瓦同链同 op。
        if (t.closest('.gallery-add-bar')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
        if (t.closest('.gallery-empty-tile')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
        const gimg = t.closest('.gallery-grid img');
        if (gimg) {
          const gimgs = wrap.querySelectorAll('.gallery-grid img');
          const gix = Array.prototype.indexOf.call(gimgs, gimg);
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryItem', index: gix }));
          return;
        }
        // 格网内非图区（含末行空格）同归添加链：原版画廊点按
        // 语义即「非图区点按打开选图器追加」（use-editor-dom
        // pendingImageBlock 路）；有图态追加入口已改格网下
        // 方操作条（.gallery-add-bar、上方分支接住），此处
        // 兜住格网内图外空白，消除编辑态格网死区。
        if (t.closest('.gallery-grid')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
      }
    }
    if (t.closest('[contenteditable="true"], .itc-text')) {
      dioxus.send(JSON.stringify({ op: 'clearSelect' }));
      return;
    }
    if (!isCard) {
      if (x < 28) {
        dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'before' }));
        return;
      }
      if (x > r.width - 28) {
        dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'after' }));
        return;
      }
    }
    // C-11：link-card 容器为 div + data-url（原版委托口
    // 径，容器不再是整卡 <a>）——命中卡且 data-url 非空
    // 时新窗打开并收口；data-url 为空（URL 被 C-30 白名
    // 单拦下）时落到下方 selectBlock，只选中不打开。左
    // 右插段区判定在前，本段不改变其落点。
    const lc = t.closest('.link-card-block[data-url], .link-card-err[data-url]');
    if (lc) {
      const u = lc.getAttribute('data-url') || '';
      if (u) { window.open(u, '_blank'); return; }
    }
    // 链接（音乐成品卡）保持跳转；图片保持开图片页（图片块
    // 的既有行为，BlobMedia 自有 onclick），同时选中该
    // 块——回编辑页后块操作钮就在原地。
    if (t.closest('a')) return;
    dioxus.send(JSON.stringify({ op: 'selectBlock', id: bid }));
  });

  // 桌面右键菜单：非编辑面块（blk-wrap 全类型 + MD 预览
  // 热区）右键 → 同一浮层菜单（点锚定位），preventDefault
  // 压掉系统菜单；可编辑区不干预（保留系统菜单与文本行
  // 为，文本块删除走键盘、MD 预览删除走本右键菜单）。
  root.addEventListener('contextmenu', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('[contenteditable="true"], input, textarea')) return;
    const wrap = t.closest('.blk-wrap');
    const hit = wrap ? null : t.closest('.md-hit');
    const el = wrap || hit;
    if (!el) return;
    const wtype = wrap ? (wrap.getAttribute('data-wtype') || 'block') : 'md';
    const ids = wrap
      ? [wrap.getAttribute('data-wrapbid')].filter(Boolean)
      : (hit.getAttribute('data-bids') || '').split(',').filter(Boolean);
    if (!ids.length) return;
    e.preventDefault();
    const r = el.getBoundingClientRect();
    dioxus.send(JSON.stringify({ op: 'cardMenu', id: ids[0], ids, wtype, anchor: 'point', x: e.clientX, y: e.clientY, rect: [r.left, r.top, r.width, r.height] }));
  });

  // 选中态的键盘收口（键盘删块不变量 K1）：焦点不在可编辑
  // 区时，Backspace/Delete 对选中块一律无操作——键盘输入永
  // 不直接删除非文本块，删卡只走长按/右键菜单一条明路；
  // Escape 取消选中保留。监听挂 document 级：块被点选后焦
  // 点落 body（不在 root 子树内），root 级监听收不到。
  onGlobal(document, 'keydown', (e) => {
    if (e.key !== 'Backspace' && e.key !== 'Delete' && e.key !== 'Escape') return;
    const t = e.target;
    if (t && t.closest && t.closest('[contenteditable="true"], input, textarea')) return;
    if (e.key === 'Escape') {
      dioxus.send(JSON.stringify({ op: 'clearSelect' }));
    } else {
      e.preventDefault();
    }
  });

  // 撤销快捷键作用域兜底（批 1 B-10，原版 use-history 的
  // window 级 keydown）：焦点不在任何可编辑块内（点过原子
  // 块后焦点落 body 是典型场景）时 Ctrl/Cmd+Z、Ctrl+Shift+Z、
  // Ctrl+Y 仍由应用接管；目标是 input/textarea（含标题原生
  // input 与链接表单）时绝不劫持其原生撤销。根级块内路径
  // 已处理同一事件时带 __mnUndoHandled 标记、此处跳过防
  // 双发（目标判定本身亦互斥）。op 带 collectSync 与空 id，
  // Rust 侧空 bid 走 focus_hint 恢复焦点。
  onGlobal(document, 'keydown', (e) => {
    if (e.__mnUndoHandled) return;
    if (!(e.ctrlKey || e.metaKey)) return;
    const k = (e.key || '').toLowerCase();
    if (k !== 'z' && k !== 'y') return;
    const t = e.target;
    if (t && t.closest && t.closest('[contenteditable="true"], input, textarea')) return;
    e.preventDefault();
    dioxus.send(JSON.stringify({
      op: (k === 'y' || e.shiftKey) ? 'redo' : 'undo',
      id: '', off: 0, sync: collectSync(),
    }));
  });

  // 音乐胶囊 engaged 判定（批 1 B-9，原版 activeMusicInputId
  // 的桥内等价）：胶囊存在，且焦点或选区在胶囊内，或最近
  // 一次聚焦/点按落在胶囊上（点别的块、聚焦别的块都会把
  // lastFocusBid 换走、自然解除）。
  function engagedMusicInput() {
    const mi = root.querySelector('[data-btype="musicInput"]');
    if (!mi) return null;
    const ae = document.activeElement;
    if (ae && (ae === mi || mi.contains(ae))) return mi;
    const sel = window.getSelection();
    if (sel && sel.focusNode && mi.contains(sel.focusNode)) return mi;
    if (lastFocusBid === mi.dataset.bid) return mi;
    return null;
  }

  // beforeinput 总线（批 1）：
  // B-5 iOS 三指撤销/重做（原版 use-history 在 beforeinput
  // 拦 historyUndo/historyRedo）：preventDefault 并发与键盘
  // 路径同形的 undo/redo op（collectSync + 当前块 id/off；
  // 焦点不在块内时 id 为空、走 focus_hint）。
  // B-9 音乐胶囊粘贴事务快照：insertFromPaste 且胶囊
  // engaged 时，按原版 captureMusicPasteTransaction 口径
  // 快照——落点块可编辑且非胶囊本尊则只快照该块；落点不
  // 明时快照全部可编辑块（排除胶囊本尊与不可编辑块），供
  // input 阶段 diff 回收错位粘贴的 URL 段。非粘贴的
  // beforeinput 一律作废旧事务，防陈旧快照误回收。
  root.addEventListener('beforeinput', (e) => {
    if (e.inputType === 'historyUndo' || e.inputType === 'historyRedo') {
      e.preventDefault();
      const el = editableOf(e);
      const c = el ? caretInfo(el) : { offset: 0 };
      dioxus.send(JSON.stringify({
        op: e.inputType === 'historyUndo' ? 'undo' : 'redo',
        id: el ? el.dataset.bid : '', off: c.offset, sync: collectSync(),
      }));
      return;
    }
    // MD 双态回车主路（fix_md_enter_blur_commit_20261207）：
    // iOS 虚拟键盘 keydown key=Unidentified，只剩
    // beforeinput insertParagraph 一路可达——作回车主
    // 路、keydown 为辅。mdsrc 内不再 isComposing 一票
    // 否决：桥组字会话在本块 = marked text 在场，让
    // IME 先确认、不提交；桥无会话（标志陈旧已复位/
    // 事件独报组字）按提交处理。
    // insertLineBreak（Shift+Enter 软换行）不拦截、放
    // 行原生留在编辑态。newline 路由（code/list 续行
    // 续项）由 mdEnterKey 内部分界、不冲突。
    if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
      const biEl = editableOf(e);
      if (biEl && biEl.dataset.btype === 'mdsrc') {
        if (e.inputType === 'insertParagraph') {
          // marked text 在场判据 = 桥组字会话在本块
          // （composing + composingBid 命中）：事件
          // isComposing 在 IME 确认回车的 beforeinput
          // 上可为 false（CDP 真组字实证：keydown
          // isComposing=true 被吞、紧随 insertParagraph
          // isComposing=false），单看事件会把确认回车
          // 误判提交。反之事件独报组字而桥无会话 =
          // 无 marked text，按提交（iOS 陈旧标志形态）。
          const markedText = composing
            && composingBid === biEl.dataset.bid;
          if (markedText) {
            // 让 IME 先确认候选：取消本次 insertParagraph
            // 的原生落字（确认回车不该在源码里插段落断）。
            e.preventDefault();
            mdNote('md链 beforeinput 回车 → marked text 在场 → 让 IME 先确认、不提交 bid=' + biEl.dataset.bid);
          } else {
            if (composing) resetComposing('beforeinput-enter', biEl.dataset.bid);
            if (mdEnterKey(biEl, false, 'beforeinput', e)) {
              musicPasteTx = null;
              return;
            }
          }
        }
      }
    }
    // 原生跨段选区守卫（S3）：虚拟键盘 / 系统编辑菜单直送
    // 的编辑动作在此拦截（keydown 口径见 nativeEditSpan）；
    // 组字中的 beforeinput 是输入法自有，不接管。命中守卫
    // 同属非粘贴 beforeinput，旧粘贴事务一并作废。
    if (!e.isComposing && nativeSpanBeforeInput(e)) { musicPasteTx = null; return; }
    // 多行 insertText/drop 路由（线 AU 2026-12-20 定因）：
    // 直送多行文本（CDP insertText、听写、拖放）不经 paste
    // 事件，浏览器原生插入把游程段元素逐行克隆成同
    // data-bid 多元素，bid 键同步只取首段，其余行静默丢
    // 失且 DOM 与模型分叉（56 行填充实测：DOM 56 元素共
    // 1 bid、盘上仅首行）。多行文本在输入边界收口：普通
    // 段走 pasteText 模型侧按行拆块（与粘贴多行同路），
    // 源码/代码块走 Range 直插保 \n 数据；跨段选区已由
    // 上方 nativeSpanBeforeInput 收口，不在此重复。
    if (!e.isComposing && (e.inputType === 'insertText'
        || e.inputType === 'insertReplacementText'
        || e.inputType === 'insertFromDrop')) {
      const raw = e.inputType === 'insertFromDrop'
        ? (e.dataTransfer ? e.dataTransfer.getData('text/plain') : '')
        : e.data;
      if (typeof raw === 'string' && /[\r\n]/.test(raw)) {
        const el = editableOf(e);
        if (el) {
          const text = raw.replace(/\r\n?/g, '\n');
          const btype = el.dataset.btype;
          e.preventDefault();
          musicPasteTx = null;
          if (btype === 'mdsrc' || btype === 'codeBlock') {
            mdInsertTextRange(el, text);
            processInput(el);
          } else if (btype !== 'musicInput') {
            const c = caretInfo(el);
            dioxus.send(JSON.stringify({
              op: 'pasteText', id: el.dataset.bid,
              before: c.beforeHtml, after: c.afterHtml,
              lines: text.split('\n'),
            }));
            mnNote('multiline insert routed pasteText bid=' + el.dataset.bid
              + ' lines=' + text.split('\n').length + ' src=editor-js-bridge');
          }
          return;
        }
      }
    }
    if (e.inputType !== 'insertFromPaste') { musicPasteTx = null; return; }
    const mi = engagedMusicInput();
    if (!mi) { musicPasteTx = null; return; }
    const sel = window.getSelection();
    const focusEl = sel && sel.focusNode ? (sel.focusNode.nodeType === 1 ? sel.focusNode : sel.focusNode.parentElement) : null;
    const targetBlock = (e.target && e.target.closest && e.target.closest('[data-bid]'))
      || (focusEl && focusEl.closest ? focusEl.closest('[data-bid]') : null);
    const snaps = [];
    if (targetBlock && targetBlock !== mi && targetBlock.isContentEditable) {
      snaps.push({ el: targetBlock, html: targetBlock.innerHTML, text: targetBlock.textContent || '' });
    } else if (!targetBlock) {
      root.querySelectorAll('[data-bid]').forEach((b) => {
        if (b === mi || !b.isContentEditable) return;
        snaps.push({ el: b, html: b.innerHTML, text: b.textContent || '' });
      });
    }
    musicPasteTx = { miBid: mi.dataset.bid, snaps, at: Date.now() };
  });

  // B-9 错位回收（processInput 首行调用）：按快照对本次
  // input 的块做前后缀 diff，插入段含 URL 时还原该块到粘
  // 贴前 HTML、把插入段转交胶囊解析（消息带 via 供 Rust
  // 侧 Diag 区分来源），返回 true 表示已回收、跳过常规
  // 管线。事务只对粘贴后 1s 内的首次对应 input 有效，其
  // 他情形顺延作废（防陈旧快照误伤后续正常编辑）。
  function musicPasteRecover(el) {
    const tx = musicPasteTx;
    if (!tx) return false;
    if (Date.now() - tx.at > 1000) { musicPasteTx = null; return false; }
    if (el.dataset.bid === tx.miBid) { musicPasteTx = null; return false; }
    const snap = tx.snaps.find((s) => s.el === el) || null;
    if (!snap) return false;
    musicPasteTx = null;
    const before = snap.text;
    const after = el.textContent || '';
    if (after === before) return false;
    let prefix = 0;
    while (prefix < before.length && prefix < after.length && before.charAt(prefix) === after.charAt(prefix)) prefix++;
    let bEnd = before.length, aEnd = after.length;
    while (bEnd > prefix && aEnd > prefix && before.charAt(bEnd - 1) === after.charAt(aEnd - 1)) { bEnd--; aEnd--; }
    const inserted = after.slice(prefix, aEnd);
    if (!/https?:\/\/\S+/i.test(inserted)) return false;
    el.innerHTML = snap.html;
    dioxus.send(JSON.stringify({ op: 'musicInput', id: tx.miBid, text: inserted, via: 'paste-recover' }));
    return true;
  }

  // 系统编辑菜单的 cut/copy 事件（S3 守卫臂）：原生跨段
  // 选区在场时，剪切 = spanText 直供剪贴板 + replaceRange
  // 清空、复制 = spanText 直供剪贴板数据；均 preventDefault
  // 防浏览器原生改 DOM 与模型分叉。keydown 的 Ctrl+C/X
  // 已先行拦截时不会再产生本事件，两路不双发。
  root.addEventListener('cut', (e) => {
    const span = nativeSpan();
    if (!span) {
      // 单宿主含原子选区剪切（I5）：结构化双写后
      // 原生删除（beforeinput/input 同步漏斗承接）。
      const payload = clipPayloadFromSelection();
      if (!payload || !e.clipboardData) return;
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      document.execCommand('delete');
      return;
    }
    e.preventDefault();
    const payload = clipPayloadFromSelection();
    if (payload && e.clipboardData) {
      clipWriteData(e.clipboardData, payload);
    } else {
      const t = spanText(span.ord);
      if (t && e.clipboardData) e.clipboardData.setData('text/plain', t);
    }
    sendReplaceSpan(span, '', 'cut-ev');
  });
  root.addEventListener('copy', (e) => {
    const span = nativeSpan();
    if (!span) {
      // 单宿主含原子选区复制（I5）：结构化载荷 +
      // 展开纯文本双写；无原子放行原生富文本。
      const payload = clipPayloadFromSelection();
      if (!payload || !e.clipboardData) return;
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      return;
    }
    if (clipSpanIsDocWide(span)) {
      e.preventDefault();
      dioxus.send(JSON.stringify({ op: 'copyBlocks' }));
      return;
    }
    const payload = clipPayloadFromSelection();
    if (payload && e.clipboardData) {
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      return;
    }
    const t = spanText(span.ord);
    if (!t || !e.clipboardData) return;
    e.preventDefault();
    e.clipboardData.setData('text/plain', t);
    mnNote('sel native-span edit copy-ev a=' + span.ord[0].bid + '@' + span.ord[0].off
      + ' f=' + span.ord[1].bid + '@' + span.ord[1].off + ' len=' + t.length);
  });
  // 已成形选区的原生文本拖放（fix_selection_serialization）：
  // 浏览器填充的 dataTransfer 走原生跨宿主序列化、跨预览
  // 块时剪掉其渲染文——与 cut/copy 同守卫臂，跨预览块时
  // 以 spanDragData 全量覆写 plain + html。press 武装/
  // 卡块拖动中的 dragstart 仍归 drag.js 拦截取消（本监听
  // 先注册、只写数据不取消，两路不冲突）；未跨预览块
  // spanDragData 返回 null、原生数据原样放行。
  root.addEventListener('dragstart', (e) => {
    const span = nativeSpan();
    if (!span || !e.dataTransfer) return;
    const d = spanDragData(span.ord);
    if (!d) return;
    e.dataTransfer.setData('text/plain', d.text);
    e.dataTransfer.setData('text/html', d.html);
    mnNote('sel native-span dragstart a=' + span.ord[0].bid + '@' + span.ord[0].off
      + ' f=' + span.ord[1].bid + '@' + span.ord[1].off + ' len=' + d.text.length);
  });

  // 图片粘贴发送单点：逐项读 b64 发 pasteImage op
  // （锚块 id 由调用方定——普通粘贴为目标块、跨段
  // 选区粘贴为删后接合块；外部文件拖入同路，见下）。
  function pasteImageFiles(files, bid) {
    files.forEach((f) => {
      if (!f) return;
      const reader = new FileReader();
      reader.onload = () => {
        const b64 = String(reader.result || '').split(',')[1] || '';
        dioxus.send(JSON.stringify({ op: 'pasteImage', id: bid, name: f.name || 'image.png', mime: f.type || 'image/png', b64: b64 }));
      };
      reader.readAsDataURL(f);
    });
  }
  function pasteImageItems(items, bid) {
    pasteImageFiles(items.map((it) => it.getAsFile()), bid);
  }

  // 外部文件拖入路由（用户 2026-12-23 裁定）：桌面把文件
  // 拖进页面此前无人拦截，浏览器默认导航打开文件、离开
  // 笔记丢编辑态。document 级单装（__mnFileDropBound 防
  // 编辑器多次挂载叠监听），只认 dataTransfer 带 Files
  // 的外部拖入——内部文本/块拖拽不带 Files、原样放行。
  // dragover 必须 preventDefault 才允许 drop 且不导航；
  // drop 图片走 pasteImage 既有导入路（锚 = 落点块，无
  // 落点块认最近聚焦块、再无认末个可编辑块），非图片
  // 发 fileDropReject 走 attach.image_only 提示不静默。
  // 路由闭包每代桥刷新（__mnFileDropRoute），编辑器已
  // 卸载（root 不在文档）时只拦截不导入。
  window.__mnFileDropRoute = (e) => {
    const dt = e.dataTransfer;
    if (!dt || !dt.types || Array.from(dt.types).indexOf('Files') < 0) return false;
    e.preventDefault();
    if (e.type === 'dragover') { dt.dropEffect = 'copy'; return true; }
    if (!root.isConnected) return true;
    const files = dt.files ? Array.from(dt.files) : [];
    const imgs = files.filter((f) => f.type && f.type.indexOf('image/') === 0);
    const rest = files.length - imgs.length;
    if (imgs.length) {
      // 锚块解析：落点块（预览面 md-hit 认 data-bids 首
      // 员）> 光标块 > 最近聚焦块 > 文末块，恒有锚不丢图。
      const t = e.target && e.target.closest ? e.target : null;
      const hit = t && t.closest('.md-hit[data-bids]');
      const hitBid = hit ? (hit.dataset.bids || '').split(',')[0] : null;
      const el = editableOf(e)
        || (lastFocusBid && root.querySelector('[data-bid="' + lastFocusBid + '"]'))
        || editableBlocks().slice(-1)[0]
        || root.querySelectorAll('[data-bid]').item(root.querySelectorAll('[data-bid]').length - 1);
      const bid = hitBid || (el && el.dataset.bid);
      if (bid) pasteImageFiles(imgs, bid);
      mnNote('file drop images=' + imgs.length + ' bid=' + (bid || 'none') + ' src=editor-canvas');
    }
    if (rest > 0) {
      dioxus.send(JSON.stringify({ op: 'fileDropReject', count: rest }));
      mnNote('file drop reject count=' + rest + ' src=editor-canvas');
    }
    return true;
  };
  if (!window.__mnFileDropBound) {
    window.__mnFileDropBound = true;
    document.addEventListener('dragover', (e) => { if (window.__mnFileDropRoute) window.__mnFileDropRoute(e); });
    document.addEventListener('drop', (e) => { if (window.__mnFileDropRoute) window.__mnFileDropRoute(e); });
  }

  root.addEventListener('paste', (e) => {
    const el = editableOf(e);
    if (!el) return;
    const cd = e.clipboardData;
    if (!cd) return;
    // 原生跨段选区在场时粘贴 = 整段替换（S3 守卫臂）：纯
    // 文本走 replaceRange（多行在模型侧成块）；无纯文本
    // （图片粘贴等）时先把原生选区收拢到选区起点再放行
    // 下行既有分流（防带跨段选区进 caret 口径的粘贴路径）。
    const nspan = nativeSpan();
    // 结构化载荷粘贴（I5）：恢复原子身份。音乐胶
    // 囊/代码块宿主恒字面回落下方纯文本分流；跨段
    // 选区随 replaceRange 载荷列恢复，单段走
    // pasteInlines splice。
    const clipPayload = clipReadPayload(cd);
    if (clipPayload && clipPayload.kind === 'moment-blocks'
      && el.dataset.btype !== 'musicInput'
      && el.dataset.btype !== 'codeBlock') {
      // 块载荷粘贴（跨端 B）：锚块后 splice 块列，
      // 校验/续号在 Rust sanitize 复验。非空选区在场
      // 时先删选区再粘（与图片粘贴同序：replaceRange
      // 单点删、锚认删后接合块，空锚段由 Rust 整替；
      // 全选复制粘回原文不再整篇保留再插一份）；跨段
      // 选区认 nspan、单段选区认 nativeEnds 端点排序，
      // 无选区/折叠光标行为不变。
      e.preventDefault();
      let anchorBid = el.dataset.bid;
      let delSpan = nspan;
      if (!delSpan) {
        const ends = nativeEnds();
        if (ends && !ends.collapsed) {
          const ord = orderPair(ends.a, ends.f);
          if (ord && (ord[0].bid !== ord[1].bid || ord[0].off !== ord[1].off)) {
            delSpan = { ord };
          }
        }
      }
      if (delSpan) {
        sendReplaceSpan(delSpan, '', 'paste-blocks');
        anchorBid = delSpan.ord[0].bid;
      }
      dioxus.send(JSON.stringify({
        op: 'pasteBlocks', id: anchorBid,
        plain: clipPayload.plain, payload: clipPayload,
      }));
      mnNote('clip paste blocks=' + clipPayload.blocks.length
        + ' bid=' + anchorBid + ' selDel=' + (delSpan ? 1 : 0));
      return;
    }
    if (clipPayload && el.dataset.btype !== 'musicInput'
      && el.dataset.btype !== 'codeBlock') {
      e.preventDefault();
      if (nspan) {
        sendReplaceSpan(nspan, clipPayload.plain, 'paste-structured', false, clipPayload);
      } else {
        const c = caretInfo(el);
        dioxus.send(JSON.stringify({
          op: 'pasteInlines', id: el.dataset.bid,
          before: c.beforeHtml, after: c.afterHtml,
          plain: clipPayload.plain, payload: clipPayload,
        }));
        mnNote('clip paste structured bid=' + el.dataset.bid
          + ' plainLen=' + clipPayload.plain.length);
      }
      return;
    }
    if (nspan) {
      const pt = cd.getData('text/plain');
      if (pt) { e.preventDefault(); sendReplaceSpan(nspan, pt, 'paste'); return; }
      // 无纯文本（线X C2 项6 Web 残留格）：图片粘贴先经
      // replaceRange 删跨段选区再成块（锚 = 选区首端块、
      // 即删后接合块），选中文本不残留；无图片时维持选
      // 区收拢到起点放行下行分流（无插入物时不删选区）。
      const spanImgItems = cd.items ? Array.from(cd.items).filter((it) => it.kind === 'file' && it.type && it.type.indexOf('image/') === 0) : [];
      if (spanImgItems.length) {
        e.preventDefault();
        sendReplaceSpan(nspan, '', 'paste-image');
        pasteImageItems(spanImgItems, nspan.ord[0].bid);
        return;
      }
      placeNativeAt(nspan.ord[0]);
    }
    const text = cd.getData('text/plain');
    const trimmed = (text || '').trim();
    const URL_RE = /^https?:\/\/(www\.)?[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-\u4e00-\u9fa5a-zA-Z0-9()@:%_+.~#?&\/=]*)$/i;
    const URL_INLINE_RE = /https?:\/\/[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b[-a-zA-Z0-9()@:%_+.~#?&\/=]*/i;
    const MEDIA_RE = /music\.163\.com|163cn\.tv|y\.qq\.com|i\.y\.qq\.com|open\.spotify\.com|music\.apple\.com|b23\.tv|xiaohongshu\.com|xhslink\.com/i;
    const looksMd = (t) => /(^|\n)#{1,6}\s|(^|\n)[-*+]\s|(^|\n)\d+\.\s|(^|\n)>\s|`{1,3}|\*\*[^*]+\*\*|(^|[^*])\*[^*\n]+\*($|[^*])|__[^_]+__|~~[^~]+~~|!\[[^\]]*\]\([^)]+\)|\[[^\]]+\]\([^)]+\)|(^|\n)---+($|\n)|==[^=]+==|\[\[[^\]]+\]\]|\$\$[\s\S]+?\$\$|\$[^$\n]+\$/m.test(t);
    const inlineM = trimmed.match(URL_INLINE_RE);
    const embeddedUrl = inlineM ? inlineM[0] : null;
    const sendCard = (url, remain) => {
      const c = caretInfo(el);
      dioxus.send(JSON.stringify({ op: 'pasteCard', id: el.dataset.bid, url: url, remain: remain, before: c.beforeHtml, after: c.afterHtml }));
    };
    // B-9 分流（原版 handleEditorPaste 先于纯 URL 分支检查
    // 胶囊 engaged）：胶囊 engaged 而粘贴目标不是胶囊本尊、
    // 剪贴板含 URL 时，错位粘贴直接转交胶囊解析、不落邻块
    // 成文本；未被分流拦截而原生落地的粘贴由 beforeinput
    // 快照 + input 阶段回收兜底（见 musicPasteRecover）。
    if (el.dataset.btype !== 'musicInput') {
      const miEl = engagedMusicInput();
      if (miEl && trimmed && URL_INLINE_RE.test(trimmed)) {
        e.preventDefault();
        musicPasteTx = null;
        dioxus.send(JSON.stringify({ op: 'musicInput', id: miEl.dataset.bid, text: trimmed, via: 'paste-divert' }));
        return;
      }
    }
    if (el.dataset.btype === 'musicInput') {
      // 粘贴进音乐输入胶囊（原版 handleEditorPaste 口径）：含
      // URL 即拦截并走解析（胶囊随即被骨架替换）；不含 URL
      // 不拦截，原生粘贴落字后由 input 事件复检全文。
      const m = trimmed.match(URL_INLINE_RE);
      if (m) {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: trimmed, via: 'direct' }));
      }
      return;
    }
    if (trimmed && URL_RE.test(trimmed)) {
      e.preventDefault();
      sendCard(trimmed, '');
      return;
    }
    if (trimmed && embeddedUrl && MEDIA_RE.test(embeddedUrl)) {
      e.preventDefault();
      sendCard(embeddedUrl, '');
      return;
    }
    if (trimmed && embeddedUrl && !looksMd(trimmed)) {
      e.preventDefault();
      sendCard(embeddedUrl, trimmed.replace(embeddedUrl, '').trim());
      return;
    }
    const imgItems = cd.items ? Array.from(cd.items).filter((it) => it.kind === 'file' && it.type && it.type.indexOf('image/') === 0) : [];
    if (imgItems.length) {
      e.preventDefault();
      pasteImageItems(imgItems, el.dataset.bid);
      return;
    }
    if (text) {
      e.preventDefault();
      // 粘贴只取纯文本、格式一律不带（有 text/html 也只用其
      // text/plain）——此点与原版同口径（editor.js:2147、
      // 2262-2270）。多行口径此前注释自述「进当前块成块内
      // 换行、不拆块」，与原版实测不符（audit_markdown_
      // slash §3.1 双侧实证）：原版按行拆块、换行零丢失；
      // 且旧路径 insertText 在 Chromium 把换行生成 <div>
      // 行元素、pasteSync 的 HTML 回读只映射 <br>→\n，
      // <div> 边界丢换行（首个 \n 黏连、预览坏死）。
      // 现口径：普通块多行走模型侧 pasteText 按行拆块
      // （首行并入当前块保其类型、余行成新段、末行接
      // 光标后内容；智能前缀随后只作用于首行所在块，
      // 「# 标题行\n正文」首块成标题、次块仍段落）；
      // 单行维持 insertText + pasteSync。md 源码态的
      // 换行是源码数据本身、不拆块，维持原通道。
      const btype = el.dataset.btype;
      if (btype !== 'mdsrc' && btype !== 'codeBlock') {
        const lines = text.replace(/\r\n?/g, '\n').split('\n');
        if (lines.length >= 2) {
          const c = caretInfo(el);
          dioxus.send(JSON.stringify({ op: 'pasteText', id: el.dataset.bid, before: c.beforeHtml, after: c.afterHtml, lines: lines }));
          return;
        }
      }
      // 源码/代码块粘贴改 Range 直插（mdInsertTextRange）：
      // execCommand insertText 含 \n 在 WebKit 同步派发
      // insertParagraph 重入 mdEnterKey 递归爆栈
      // （2026-12-08 真机同因面）。普通段单行维持原通道。
      if (btype === 'mdsrc' || btype === 'codeBlock') {
        mdInsertTextRange(el, text.replace(/\r\n?/g, '\n'));
      } else {
        document.execCommand('insertText', false, text);
      }
      if (btype === 'mdsrc') {
        dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (btype !== 'codeBlock') {
        // caret 随行：智能前缀转换后按剥离量映射落点，
        // 不落转换文末越过光标后原文（dispatch 同账）。
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML, caret: caretInfo(el).offset }));
      }
    }
  });
  // 兜底全量同步（批 4 B-4 后口径）：打字已由 inputSync
  // 80ms 防抖实时落模型，本定时器只兜底漏网路径（桥外改
  // 动 DOM 等），Rust 侧影子比对无变化即无操作；hidden
  // 补发同理。
  const syncTimer = setInterval(() => {
    if (document.visibilityState === 'visible') {
      dioxus.send(JSON.stringify({ op: 'sync', map: collectSync() }));
    }
  }, 20000);
  bridgeDisposers.push(() => clearInterval(syncTimer));
  onGlobal(document, 'visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      dioxus.send(JSON.stringify({ op: 'sync', map: collectSync() }));
    }
  });

  const INLINE_ACTS = window.__mnInlineActs || [];
  let savedRange = null;
  onGlobal(document, 'selectionchange', () => {
    const sel = window.getSelection();
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (root.contains(r.startContainer)) savedRange = r.cloneRange();
    }
  });

  function restoreSel(el) {
    if (savedRange && el.contains(savedRange.startContainer)) {
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(savedRange);
      // 存档选区可为原生边界/锚后形态（线 C）：恢复即
      // 规范化回文本锚，不把边界亲和带回编辑面。
      normalizeCaretAnchor('restore-sel');
      return true;
    }
    return false;
  }
  function caretBack(n) {
    const sel = window.getSelection();
    try { for (let i = 0; i < n; i++) sel.modify('move', 'backward', 'character'); } catch (_) {}
  }
  // 偏移坐标单源（任务19 根治）：全桥源码坐标（<br> 计 1，
  // posFromNode/rangePoint 互逆）为唯一口径。旧
  // rangeOffsets 以 Range.toString() 计长不计 <br>、
  // selectRange 只走文本节点，同为「文本坐标」自洽一对，
  // 但消费方跨界即错位：__mnPaint 捕获光标后经
  // __mnFocus/rangePoint（<br> 计 1）复位，软换行后首字
  // 光标落字前、后续输入插到首字之前致文本重排（标签段
  // Shift+Enter 后打字实证）；__mnInlineCaret 回 Rust 后
  // 同经 __mnFocus 复位、__mnStrip.pos 本就是源码坐标，
  // 三处同病。改两函数直走 posFromNode/rangePoint，
  // 坐标系整替为源码坐标，不在消费方逐处加 <br> 修正。
  function rangeOffsets(el, range) {
    const start = posFromNode(el, range.startContainer, range.startOffset);
    const end = posFromNode(el, range.endContainer, range.endOffset);
    return { start, len: Math.max(0, end - start) };
  }
  function selectRange(el, start, len) {
    const [sn, so] = rangePoint(el, start);
    const [en, eo] = rangePoint(el, start + len);
    const r = document.createRange();
    r.setStart(sn, so);
    r.setEnd(en, eo);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    return true;
  }
  // 选区含既有原子保身份（I4）：标记/链接包裹前
  // 把与原子面部分重叠的选区扩至整原子——半罩
  // extractContents 会克隆半枚 data-mn-atom span，
  // 回收成双原子/压平；整罩时 core 解析分段保身
  // 份（mark/link 不吞原子）。折叠选区不动。
  function expandRangeToAtoms(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount || sel.getRangeAt(0).collapsed) return;
    let r = sel.getRangeAt(0);
    if (!el.contains(r.startContainer)) return;
    let changed = true;
    let expanded = false;
    while (changed) {
      changed = false;
      for (const sp of el.querySelectorAll('span.mn-atom')) {
        const ar = document.createRange();
        ar.selectNode(sp);
        const intersects = r.compareBoundaryPoints(Range.START_TO_END, ar) > 0
          && r.compareBoundaryPoints(Range.END_TO_START, ar) < 0;
        if (!intersects) continue;
        if (r.compareBoundaryPoints(Range.START_TO_START, ar) > 0) {
          r.setStartBefore(sp); changed = true; expanded = true;
        }
        if (r.compareBoundaryPoints(Range.END_TO_END, ar) < 0) {
          r.setEndAfter(sp); changed = true; expanded = true;
        }
      }
    }
    sel.removeAllRanges();
    sel.addRange(r);
    if (expanded) mnNote('inline sel expand-to-atom');
  }
  function applyInline(act, el) {
    // 行内命令（斜杠审计 S3）：旧实现先 strip 再靠 execCommand
    // + savedRange 包裹——strip 改了文本节点后选区失效，包裹
    // 经常落空；无选区时加粗/斜体更是空转。新实现：剥离前先
    // 按偏移捕获选区，剥离后按偏移差重建选区，再手工包裹元素；
    // 无选区则插入带原版占位文（种子文，语言包键
    // editor.inline_seed，桥装载时由 Rust 按当前语言解析
    // 注入 window.__mnSeedInline，fix_factory_seed_
    // i18n_2）的包裹，光标落其后。
    focusHost(el);
    const sel = window.getSelection();
    let range = null;
    if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
      range = sel.getRangeAt(0);
    } else if (savedRange && el.contains(savedRange.startContainer)) {
      range = savedRange;
    }
    let start = -1, len = 0;
    if (range) {
      const o = rangeOffsets(el, range);
      start = o.start;
      len = o.len;
    }
    stripSlash(el);
    const strip = el.__mnStrip || { pos: 0, len: 0 };
    // 整块撤销边界（线 BM）：剥离后、包裹前的
    // HTML 即令牌剥离态，暂存供 Rust 侧收口令牌
    // 生长态快照（一次撤销整块退回此态）。
    window.__mnInlineStrip = { html: el.innerHTML, pos: strip.pos, len: strip.len };
    if (start >= 0) {
      if (start >= strip.pos + strip.len) start -= strip.len;
      else if (start > strip.pos) { len = Math.max(0, len - (strip.pos + strip.len - start)); start = strip.pos; }
      if (!selectRange(el, start, len) && len > 0) return el.innerHTML;
      // 选区首尾空白外置（批 1 MD-C5，斜杠审计 §2-④）：选区
      // 文本形如 " ab " 时直接包裹会存出 ** ab **——标记内
      // 侧带空白、预览不渲染粗体（斜/删/高亮/代码同病）。
      // 包裹前把选区收缩到实义核心，空白留在包裹元素之外；
      // 核心为空（全空白选区）时不收缩、回退原包裹。
      if (len > 0) {
        const selNow = window.getSelection();
        if (selNow.rangeCount && !selNow.getRangeAt(0).collapsed) {
          const selText = selNow.getRangeAt(0).toString();
          const lead = selText.length - selText.replace(/^\s+/, '').length;
          const trail = selText.length - selText.replace(/\s+$/, '').length;
          if ((lead > 0 || trail > 0) && lead + trail < selText.length) {
            selectRange(el, start + lead, len - lead - trail);
          }
        }
      }
    }
    expandRangeToAtoms(el);
    if (act === 'hashtag') {
      // 标签（2026-12-04 用户裁定恢复，原版 inline_hashtag
      // ['#','']）：字面前缀族——不造元素，只在选区首插
      // 入 '#' 纯文本（无选区插入 '#'+种子文），产出与
      // 列表标签扫描（list.rs scan_tags）渲染口径一致的
      // 纯文本 #标签，不引入元素/标记第二格式。落点全
      // 走既有偏移口径（selectRange/rangeOffsets），不
      // 依赖 insertNode 对非折叠选区的范围调整语义。
      const hsel = window.getSelection();
      let hRange = null;
      if (hsel.rangeCount
        && el.contains(hsel.getRangeAt(0).startContainer)) {
        hRange = hsel.getRangeAt(0);
      }
      if (hRange) {
        const o = rangeOffsets(el, hRange);
        if (o.len > 0) {
          if (selectRange(el, o.start, 0)) {
            window.getSelection().getRangeAt(0)
              .insertNode(document.createTextNode('#'));
            selectRange(el, o.start + 1 + o.len, 0);
          }
        } else if (selectRange(el, o.start, 0)) {
          const seed = '#' + (window.__mnSeedInline || '');
          window.getSelection().getRangeAt(0)
            .insertNode(document.createTextNode(seed));
          // 种子落点根治（2026-12-08 用户裁定）：选中
          // 种子文（# 后），打字直接替换，不再「#文字X」
          selectRange(el, o.start + 1, seed.length - 1);
          mnNote('slash inline seed selected act=hashtag len=' + (seed.length - 1));
        }
      } else {
        const seedNode = document
          .createTextNode('#' + (window.__mnSeedInline || ''));
        el.appendChild(seedNode);
        const after = document.createRange();
        after.setStart(seedNode, 1);
        after.setEnd(seedNode, seedNode.length);
        hsel.removeAllRanges();
        hsel.addRange(after);
        mnNote('slash inline seed selected act=hashtag len=' + (seedNode.length - 1));
      }
      return el.innerHTML;
    }
    const tag = act === 'bold' ? 'b'
      : act === 'italic' ? 'i'
      : act === 'strikethrough' ? 's'
      : act === 'code' ? 'code'
      : act === 'highlight' ? 'mark' : null;
    if (!tag) return el.innerHTML;
    const node = document.createElement(tag);
    if (tag === 'mark') node.className = 'moment-highlight';
    const sel2 = window.getSelection();
    let seeded = false;
    if (sel2.rangeCount && !sel2.getRangeAt(0).collapsed) {
      const r0 = sel2.getRangeAt(0);
      try { r0.surroundContents(node); }
      catch (_) { node.appendChild(r0.extractContents()); r0.insertNode(node); }
    } else if (sel2.rangeCount) {
      node.textContent = window.__mnSeedInline || '';
      sel2.getRangeAt(0).insertNode(node);
      seeded = true;
    } else {
      node.textContent = window.__mnSeedInline || '';
      el.appendChild(node);
      seeded = true;
    }
    const r = document.createRange();
    if (seeded && node.firstChild) {
      // 种子落点根治（2026-12-08 用户裁定）：选中种子
      // 文，打字直接替换（与源码态 applyInlineSource
      // 选中占位同口径），不再「文字X」手动删种子
      r.selectNodeContents(node);
      mnNote('slash inline seed selected act=' + act + ' len=' + node.textContent.length);
    } else {
      const [an, ao] = caretAnchorAfterEl(node);
      r.setStart(an, ao);
      r.collapse(true);
    }
    sel2.removeAllRanges();
    sel2.addRange(r);
    return el.innerHTML;
  }
  window.__mnInline = (act, bid) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    const html = applyInline(act, el);
    // 落点回传（批七修复线）：applyInline 收尾已把光标置
    // 于包裹/插入点之后，此处按块内文本偏移量出并暂存，
    // 供 Rust 写回后以 (bid, off) 复位——写回重渲染会替
    // 换该块 DOM，不复位则光标随旧节点一起丢失、块翻预
    // 览后键入落空（斜杠高亮实证）。直调契约不变（仍返
    // HTML 串），落点走旁路全局。
    try {
      const sel = window.getSelection();
      if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
        const o = rangeOffsets(el, sel.getRangeAt(0));
        window.__mnInlineCaret = { bid, off: o.start, len: o.len };
      } else {
        window.__mnInlineCaret = { bid, off: 0, len: 0 };
      }
    } catch (_) { window.__mnInlineCaret = { bid, off: 0, len: 0 }; }
    return html;
  };
  // 源码态行内包裹（双态套用批 §2.8③）：mdsrc 里行
  // 内命令的载体是字面标记（**粗** 等）而非元素——
  // 以与 applyInline 同一偏移口径（剥令牌前捕获选
  // 区、剥后按令牌差重建）在选区两端插标记文本；
  // 无选区插标记 + 占位文「文字」并选中占位（与
  // applyInline 无选区口径同形）。只做 DOM 操作，
  // 落模型由调用方经 mdText/__mnInlineSrc 回读
  // innerText 承接。hashtag 的 # 前缀在源码与普通
  // 段同为纯文本插入、__mnInlineSrc 内仍走
  // applyInline 原路。
  const SRC_MARKS = window.__mnSrcMarks || {};
  function applyInlineSource(act, el) {
    const mark = SRC_MARKS[act];
    if (!mark) return;
    focusHost(el);
    const sel = window.getSelection();
    let range = null;
    if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
      range = sel.getRangeAt(0);
    } else if (savedRange && el.contains(savedRange.startContainer)) {
      range = savedRange;
    }
    let start = -1, len = 0;
    if (range) {
      const o = rangeOffsets(el, range);
      start = o.start;
      len = o.len;
    }
    stripSlash(el);
    const strip = el.__mnStrip || { pos: 0, len: 0 };
    // 整块撤销边界（线 BM）：剥离后、插标记前的
    // 源码文本即令牌剥离态，暂存供 Rust 侧收口。
    window.__mnInlineStrip = { text: (el.innerText || '').replace(/\u00a0/g, ' '), pos: strip.pos, len: strip.len };
    if (start < 0) return;
    if (start >= strip.pos + strip.len) start -= strip.len;
    else if (start > strip.pos) { len = Math.max(0, len - (strip.pos + strip.len - start)); start = strip.pos; }
    if (len > 0) {
      // 先插尾标记再插首标记（首偏移不受尾插影响）
      if (!selectRange(el, start + len, 0)) return;
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark));
      if (!selectRange(el, start, 0)) return;
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark));
      selectRange(el, start + mark.length, len);
    } else {
      if (!selectRange(el, start, 0)) return;
      // 种子文走语言包注入（__mnSeedInline，FS200 口径）
      const seed = window.__mnSeedInline || '';
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark + seed + mark));
      selectRange(el, start + mark.length, seed.length);
    }
  }
  window.__mnInlineSrc = (act, bid) => {
    resetComposing('slash-apply-inline-src', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    if (act === 'hashtag') applyInline(act, el);
    else applyInlineSource(act, el);
    // 骨架 nbsp 归一回普通空格（与 dispatch mdText 同口径）
    return (el.innerText || '').replace(/\u00a0/g, ' ');
  };
  window.__mnApplyLink = (url, bid) => {
    // D-10（原版 use-slash.js applyLink 同点位）：URL 里的
    // 括号先转义，避免拼进 Markdown 链接语法时截断目标。
    url = String(url).replace(/\(/g, '%28').replace(/\)/g, '%29');
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    focusHost(el);
    let had = restoreSel(el);
    if (!had) {
      // W1 link 落点根治：表单获焦+strip 令牌后 savedRange
      // 失效时旧实现无兜底，选区停宿主起点、链接落前段。
      // 按 strip 令牌起点坐标显式落点（与 applyInlineSource
      // 同口径），无令牌记录则落段末。
      const pos = el.__mnStrip ? el.__mnStrip.pos : (el.innerText || '').length;
      had = selectRange(el, pos, 0);
      if (!had) {
        // 空宿段无文本节点：零宽文本锚（元素边界无几何
        // 锚，扩大审计同族）
        const t = document.createTextNode('\u200b');
        el.appendChild(t);
        const r = document.createRange();
        r.setStart(t, 0); r.collapse(true);
        const s2 = window.getSelection();
        s2.removeAllRanges(); s2.addRange(r);
        had = true;
      }
      mnNote('link apply fallback caret bid=' + bid + ' pos=' + pos + ' src=editor-js-bridge');
    }
    const sel = window.getSelection();
    let linkLiteral = false;
    if (had && sel.rangeCount && !sel.getRangeAt(0).collapsed) {
      expandRangeToAtoms(el);
      document.execCommand('createLink', false, url);
    } else {
      linkLiteral = true;
      // 无选区（斜杠审计 S8，原版口径）：插入字面 Markdown
      // 链接（文本取种子文，语言包键 editor.link_seed，
      // 桥装载时注入 window.__mnSeedLink，同 applyInline
      // 注记），不造以 URL 为文本的 <a>
      // insertNode 而非 execCommand insertText：落点在行内
      // 标记元素尾边界时 insertText 被浏览器吸入标记元素
      // （strikethrough×link 链接字面进 <s>、涂装不成形），
      // insertNode 恒落边界外同级。
      const lit = document.createTextNode(
        '[' + (window.__mnSeedLink || '') + '](' + url + ')');
      const r = sel.getRangeAt(0);
      r.insertNode(lit);
      // 字面尾落点锚文本节点内（线 C 扩大审计：setStartAfter
      // 元素边界无几何锚，同族整替）。
      r.setStart(lit, lit.textContent.length);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    }
    // 落点回传（link×B 菜单无行根治）：写回重渲染换 DOM
    // 后光标丢失、续打 / 无处落。按源码坐标量出链接后
    // 光标供 Rust focus_req 复位（与 __mnInlineCaret 同路）。
    try {
      const sel2 = window.getSelection();
      if (sel2.rangeCount && el.contains(sel2.getRangeAt(0).startContainer)) {
        window.__mnLinkCaret = { bid, off: rangeOffsets(el, sel2.getRangeAt(0)).start, literal: linkLiteral };
      }
    } catch (_) { window.__mnLinkCaret = null; }
    return el.innerHTML;
  };
  window.__mnFocus = (bid, offset, len) => {
    let tries = 0;
    // 落点可见性走 core 单源 ensureCaretVisible（vv 带判
    // 界+差值滚动，fix_web_keyboard_caret_visibility）：
    // 旧内联 ensureVisible 拿 innerHeight 判界+scrollIntoView
    // nearest，键盘覆盖式升起时恒判可见、光标被键盘盖住
    // 不上推；不给块插入加高度动画（会与 contenteditable
    // 光标打架）。
    const attempt = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      if (!el) {
        if (tries++ < 10) { setTimeout(attempt, 50); }
        else { mnNote('focus retry exhausted bid=' + bid + ' src=editor-js-bridge'); }
        return;
      }
      // 陷阱 2（S2）：先聚焦宿主、再在段落内以文本游走置
      // Range——段落自身非 contenteditable 时 el.focus()
      // 是空转（焦点不入、键盘不达）。
      focusHost(el);
      // 落点换算走 rangePoint 单点（源码坐标、<br> 计 1、
      // 空行落元素边界）：旧文本游走不计 <br> 且无法表达
      // 空行位置，/code 落点 4 被映射进闭合围栏第 1 字后，
      // 首字即切碎围栏（fix_md_p0_fence_hr_20261207）。
      // offset=usize::MAX（源码末尾口径）由 rangePoint
      // 越界钳到末文本节点尾，同旧行为。
      const [pn, po] = rangePoint(el, offset, len > 0);
      if (pn.nodeType === 1) {
        mnNote('focus boundary bid=' + bid + ' off=' + offset);
      }
      const range = document.createRange();
      range.setStart(pn, po);
      if (len > 0) {
        // 选区落点（种子选中复位）：终点同走 rangePoint
        const [en, eo] = rangePoint(el, offset + len);
        range.setEnd(en, eo);
      } else {
        range.collapse(true);
      }
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(range);
      requestCaretVisible('focus');
    };
    attempt();
  };
  // 行内原子面装饰（引用+callout+二期短代码）：core 编辑对只
  // 出 span.mn-atom + data-mn-atom 原节点 JSON（形状单
  // 源在 core），面类名由本桥按 type/calloutType 派生
  // ——与只读面 blocks::atom_face_class 同名同口径，
  // CSS 在 editor.css .mn-atom-*（MdFace 令牌）。装饰
  // 只加类、不动文本/属性，回收序列化不受影响。
  function decorateAtoms(scope) {
    (scope || root).querySelectorAll('span.mn-atom[data-mn-atom]').forEach((sp) => {
      if (sp.dataset.mnAtomFace) return;
      let node = null;
      try { node = JSON.parse(sp.getAttribute('data-mn-atom')); } catch (e) { mnErr('atom-decorate', e); }
      if (!node) { sp.dataset.mnAtomFace = 'base'; return; }
      const labels = window.__mnAtomLabels || {};
      if (node.type === 'quote') sp.classList.add('mn-atom-quote');
      else if (node.type === 'codeBlock') {
        sp.classList.add('mn-atom-code');
        // 语言 chip 面（I2）：attrs.lang → data-lang。
        const lang = node.attrs && node.attrs.lang ? node.attrs.lang : '';
        if (lang) sp.setAttribute('data-lang', lang);
      }
      else if (node.type === 'callout') {
        const v = ['note', 'warning', 'tip', 'important', 'caution']
          .includes(node.calloutType) ? node.calloutType : 'note';
        sp.classList.add('mn-atom-callout', 'mn-atom-callout-' + v);
      } else if (node.type === 'heading' || /^heading[123]$/.test(node.type || '')) {
        const lv = node.attrs && node.attrs.level ? node.attrs.level
          : (node.type.slice(-1) || '2');
        sp.classList.add('mn-atom-heading', 'mn-atom-heading' + Math.min(3, Math.max(1, lv)));
      } else if (node.type === 'todo') {
        sp.classList.add('mn-atom-todo');
        if (node.attrs && node.attrs.checked) sp.classList.add('mn-atom-todo-done');
      } else if (['bulleted-list', 'bulletList', 'bullet'].includes(node.type)) sp.classList.add('mn-atom-bullet');
      else if (['numbered-list', 'numberList', 'number'].includes(node.type)) {
        sp.classList.add('mn-atom-number');
        // 编号面认 attrs.start（多项升格逐项递增，缺省 1）
        sp.setAttribute('data-num', String((node.attrs && node.attrs.start) || 1));
      }
      else if (node.type === 'divider') sp.classList.add('mn-atom-divider');
      else if (node.type === 'mathBlock') sp.classList.add('mn-atom-math');
      else if (node.type === 'formula') sp.classList.add('mn-atom-formula');
      else if (node.type === 'image' || node.type === 'gallery') {
        sp.classList.add(node.type === 'image' ? 'mn-atom-image' : 'mn-atom-gallery');
        sp.setAttribute('data-label', labels[node.type] || '');
        sp.setAttribute('role', 'img');
        sp.setAttribute('aria-label', labels[node.type] || '');
      } else if (node.type === 'imageTextRow') sp.classList.add('mn-atom-imagetextrow');
      sp.dataset.mnAtomFace = node.type || 'base';
    });
  }
  // 公式超宽缩放（2026-12-28 与 iOS 同构）：块级
  // 公式自然宽超栏宽时按比例缩字号整式入栏，
  // 不横滚截断；未超宽恒 1em（负对照）。量测认
  // math 本体 scrollWidth 与面内宽，重置后量
  // 自然宽防缩放叠乘；resize 同步重算。
  function fitMathBlocks(scope) {
    (scope || root).querySelectorAll('.math-block math').forEach((m) => {
      const box = m.closest('.math-block');
      if (!box || !box.clientWidth) return;
      m.style.fontSize = '';
      const cs = getComputedStyle(box);
      const avail = box.clientWidth
        - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight);
      const natural = m.scrollWidth;
      if (natural > avail && avail > 0) {
        m.style.fontSize = Math.max(0.5, avail / natural) + 'em';
      }
    });
  }
  decorateAtoms(root);
  fitMathBlocks(root);
  const atomObserver = new MutationObserver(() => {
    decorateAtoms(root);
    fitMathBlocks(root);
  });
  atomObserver.observe(root, { childList: true, subtree: true });
  const fitMathOnResize = () => fitMathBlocks(root);
  addEventListener('resize', fitMathOnResize);
  bridgeDisposers.push(() => {
    atomObserver.disconnect();
    removeEventListener('resize', fitMathOnResize);
  });
  // 原子点选/子编辑：单击直开子编辑（2026-12-13 裁定）；键盘/拖选整选
  // 仍一格语义（退格整删、整选打字/组字/粘贴进子编
  // 辑不替换销毁，见下方 selectedAtom 拦截）；双击同路开
  // 子编辑浮层改子文本，提交经 atomEdit op 回 Rust
  // 只换 children 文本（callout 另可换变体）、身份
  // 全保（空文本删原子）。浮层形态与 iOS
  // atomEditPanel 同序同规（体检线2 用户裁定最优
  // 形态）：标题认型→callout 五变体 chip→编辑区→
  // 取消/保存双钮（76×44 胶囊、语言键同源、桥装载
  // 时 Rust 注入 window.__mnAtomLabels）；确认路 =
  // 保存钮/Enter/失焦离开浮层，取消路 = 取消钮/Esc
  // （触屏无 Esc 亦可取消）；几何钳入视口（宽封顶
  // vw-16、left 右界钳制、底溢翻至原子上方）。
  let atomEditorEl = null;
  const closeAtomEditor = () => {
    if (atomEditorEl) { atomEditorEl.remove(); atomEditorEl = null; }
  };
  bridgeDisposers.push(closeAtomEditor);
  // 子编辑面板定位单点（原子/标记两面板共用）：宽取
  // 锚宽夹 [220,420] 再钳视口、left 钳 [8, vw-宽-8]
  // 同旧口径；高/顶钳认键盘带底——带底取 vvBand 与
  // innerHeight - --mn-kb-h 两真值之小者（旧定位只钳
  // 顶、面板高认 100dvh 不认键盘，高超带时顶钳带顶
  // 后底仍沉键盘下、双钮不可达）。面板先落锚下方、
  // 底溢翻锚上方、再钳带内；高超带先压编辑区
  // min-height（下限 36、框内自滚），仍超则面板内滚
  // （editor.css overflow-y），双钮恒在带内。预览面
  // 触发时键盘在开面板后才升起，vv resize 复钳同单
  // 点（只上拉不回跳锚位）；面板摘除即撤监听。
  const placeAtomPanel = (wrap, rect, anchorEl) => {
    const vw = window.innerWidth;
    const safe = safeInsets();
    // 面板认栏钳制（2026-12-28 裁定）：双栏下宽/左钳在
    // 锚所在栏内、不溢入另一栏；单列无栏容器认视口旧账。
    const col = anchorEl && anchorEl.closest
      ? anchorEl.closest('.editor-column') : null;
    const colRect = col ? col.getBoundingClientRect() : null;
    const boundL = colRect ? colRect.left + 8 : 8 + safe.left;
    const boundR = colRect ? colRect.right - 8 : vw - 8 - safe.right;
    const width = Math.min(420, Math.max(220, rect.width),
      vw - 16 - safe.left - safe.right, Math.max(160, boundR - boundL));
    wrap.style.width = width + 'px';
    wrap.style.left = Math.min(Math.max(boundL, rect.left),
      Math.max(boundL, boundR - width)) + 'px';
    wrap.style.top = (rect.bottom + 6) + 'px';
    document.body.appendChild(wrap);
    const ta = wrap.querySelector('.mn-atom-editor');
    const clamp = (flip) => {
      const band = vvBand();
      const kbVar = parseFloat(getComputedStyle(document.documentElement)
        .getPropertyValue('--mn-kb-h')) || 0;
      const bandBottom = Math.min(band.bottom, window.innerHeight - kbVar);
      const avail = Math.max(0, bandBottom - band.top - 16);
      // 自然高量测须先撤高钳（内联与 CSS 变量钳同撤，
      // 同步量测无中间绘制），再按带高回钳。
      wrap.style.maxHeight = 'none';
      if (ta) ta.style.minHeight = '';
      let h = wrap.getBoundingClientRect().height;
      if (ta && h > avail) {
        const cur = ta.getBoundingClientRect().height;
        ta.style.minHeight = Math.max(36, cur - (h - avail)) + 'px';
      }
      wrap.style.maxHeight = avail + 'px';
      h = wrap.getBoundingClientRect().height;
      let top = parseFloat(wrap.style.top) || (rect.bottom + 6);
      if (top + h > bandBottom - 8) {
        top = flip ? rect.top - h - 6 : bandBottom - h - 8;
      }
      top = Math.max(band.top + 8,
        Math.min(top, Math.max(band.top + 8, bandBottom - h - 8)));
      wrap.style.top = top + 'px';
    };
    clamp(true);
    const vv = window.visualViewport;
    if (!vv) return;
    const onResize = () => clamp(false);
    vv.addEventListener('resize', onResize);
    const mo = new MutationObserver(() => {
      if (!wrap.isConnected) {
        vv.removeEventListener('resize', onResize);
        mo.disconnect();
      }
    });
    mo.observe(document.body, { childList: true });
  };
  // 点面直开子编辑（2026-12-13 用户裁定，统一 iOS
  // 口径）：可编辑原子单击即开对应面板，不先整选文本
  // （旧首点整选/再点编辑致用户见选中块上文本、且同文
  // 相邻原子键以 textContent 兜底会串键）；命中认
  // e.target.closest 的 DOM 身份，不经坐标/文本反查，
  // 点哪面开哪面。无文型（divider/image/gallery）无
  // 面板，保留整选供退格整删/打字落邻文。
  root.addEventListener('click', (e) => {
    const sp = e.target && e.target.closest ? e.target.closest('span.mn-atom') : null;
    if (!sp || !root.contains(sp)) return;
    const node = atomNodeOf(sp);
    if (node && ATOM_EDIT_TYPES.includes(node.type)) {
      e.preventDefault();
      // mousedown 原生整选（user-select:all）须清掉，
      // 面板后不留选中文本（2026-12-13 用户实报形态）。
      // 清选区须在开面板前：开面板已聚焦并全选文本框，
      // 其后再 removeAllRanges 会连带杀掉文本框编辑选区
      // （WebKit 实测光标钉 0、键入无响应，须再点框才活）。
      const sel = window.getSelection();
      if (sel) sel.removeAllRanges();
      openAtomEditor(e);
      return;
    }
    const sel = window.getSelection();
    const r = document.createRange();
    r.selectNode(sp);
    sel.removeAllRanges();
    sel.addRange(r);
    mnNote('inline atom selected type=' + (node && node.type));
  });
  const openAtomEditor = (e, initialText) => {
    const sp = (e && e.target && e.target.closest ? e.target.closest('span.mn-atom') : null) || (e && e.classList && e.classList.contains('mn-atom') ? e : null);
    if (!sp || !root.contains(sp)) return;
    if (atomEditorEl && atomEditorEl.dataset.atomId
        && sp.getAttribute('data-mn-atom')
        && atomEditorEl.dataset.atomId === (JSON.parse(sp.getAttribute('data-mn-atom')) || {}).id) return;
    const host = sp.closest('[data-bid]');
    if (!host) return;
    let node = null;
    try { node = JSON.parse(sp.getAttribute('data-mn-atom')); } catch (err) { mnErr('atom-edit-parse', err); }
    if (!node || !['quote','callout','codeBlock','heading','heading1','heading2','heading3','todo','bulleted-list','numbered-list','bulletList','numberList','formula','mathBlock','imageTextRow'].includes(node.type)) return;
    if (e && e.preventDefault) e.preventDefault();
    closeAtomEditor();
    if (!node.id) {
      node.id = 'atom' + Math.random().toString(36).slice(2, 10);
      sp.setAttribute('data-mn-atom', JSON.stringify(node));
    }
    const labels = window.__mnAtomLabels || {};
    const isCode = ['codeBlock','heading','heading1','heading2','heading3','formula'].includes(node.type);
    const variants = ['note', 'tip', 'warning', 'important', 'caution'];
    let variant = variants.includes(node.calloutType) ? node.calloutType : 'note';
    // 代码语言 chip（I2）：当前值（集外原样承接）+
    // 无语言 + core chip 集（桥注入单源序）。
    let codeLang = node.type === 'codeBlock' && node.attrs && node.attrs.lang
      ? node.attrs.lang : '';
    const wrap = document.createElement('div');
    wrap.className = 'mn-atom-editor-wrap';
    wrap.setAttribute('role', 'dialog');
    const form = document.createElement('div');
    form.className = 'slash-link-form';
    const title = document.createElement('div');
    title.className = 'slash-link-title';
    title.textContent = labels[node.type] || '';
    wrap.setAttribute('aria-label', title.textContent);
    form.appendChild(title);
    const chipRow = document.createElement('div');
    chipRow.className = 'mn-atom-variants';
    if (node.type === 'callout') {
      variants.forEach((v) => {
        const chip = document.createElement('button');
        chip.type = 'button';
        chip.textContent = (labels.variants || {})[v] || v;
        chip.className = v === variant ? 'sel' : '';
        chip.setAttribute('aria-pressed', v === variant ? 'true' : 'false');
        // pointerdown 压焦点转移：点 chip 不触发 textarea
        // 失焦提交（触屏 tap 同），草稿与焦点全程在浮层内。
        chip.addEventListener('pointerdown', (pe) => pe.preventDefault());
        chip.addEventListener('click', () => {
          variant = v;
          chipRow.querySelectorAll('button').forEach((b) => {
            const on = b === chip;
            b.className = on ? 'sel' : '';
            b.setAttribute('aria-pressed', on ? 'true' : 'false');
          });
          mnNote('inline atom edit variant=' + v);
        });
        chipRow.appendChild(chip);
      });
      form.appendChild(chipRow);
    }
    if (node.type === 'codeBlock') {
      const langs = ['', ...(labels.codeLangs || [])];
      if (codeLang && !langs.includes(codeLang)) langs.splice(1, 0, codeLang);
      // 语言 chip 单行横滚：基类 flex-wrap:wrap 会击败
      // overflowX，17 chip 在 220 宽面板内折成多行、
      // 面板高 416 盖住下方十余段，点下方段误触 chip
      // 改语言（2026-12-14 W4 实测）；nowrap+chip 不
      // 收缩才是横滚真形态，面板只占一行 chip 高。
      chipRow.style.overflowX = 'auto';
      chipRow.style.flexWrap = 'nowrap';
      langs.forEach((l) => {
        const chip = document.createElement('button');
        chip.type = 'button';
        chip.style.flex = '0 0 auto';
        chip.textContent = l || labels.codeLangNone || 'Plain';
        chip.className = l === codeLang ? 'sel' : '';
        chip.setAttribute('aria-pressed', l === codeLang ? 'true' : 'false');
        chip.addEventListener('pointerdown', (pe) => pe.preventDefault());
        chip.addEventListener('click', () => {
          codeLang = l;
          chipRow.querySelectorAll('button').forEach((b) => {
            const on = b === chip;
            b.className = on ? 'sel' : '';
            b.setAttribute('aria-pressed', on ? 'true' : 'false');
          });
          mnNote('inline atom edit lang=' + (l || '-'));
        });
        chipRow.appendChild(chip);
      });
      form.appendChild(chipRow);
    }
    const ta = document.createElement('textarea');
    ta.className = 'mn-atom-editor';
    ta.value = initialText !== undefined ? initialText
      : (sp.getAttribute('data-mn-atom-draft') ?? sp.textContent);
    ta.setAttribute('aria-label', title.textContent);
    // 短代码单行：等宽字，Enter（含 Shift）恒提交不
    // 换行；粘入换行由 Rust atomEdit 单点折空格。
    ta.rows = isCode ? 1 : Math.min(6, Math.max(1, ta.value.split('\n').length));
    if (isCode) ta.style.fontFamily = 'var(--font-family-mono)';
    form.appendChild(ta);
    const actions = document.createElement('div');
    actions.className = 'slash-link-actions';
    const cancelBtn = document.createElement('button');
    cancelBtn.type = 'button';
    cancelBtn.textContent = labels.cancel || '';
    const saveBtn = document.createElement('button');
    saveBtn.type = 'button';
    saveBtn.className = 'slash-link-submit';
    saveBtn.textContent = labels.save || '';
    actions.appendChild(cancelBtn);
    actions.appendChild(saveBtn);
    form.appendChild(actions);
    wrap.appendChild(form);
    // 几何定位认 placeAtomPanel 单点（宽/左钳与高/顶
    // 键盘带钳同账）。
    const rect = sp.getBoundingClientRect();
    wrap.dataset.atomId = node.id || '';
    placeAtomPanel(wrap, rect, sp);
    atomEditorEl = wrap;
    // 开启前光标快照（线X 项4）：选区在宿主内认其
    // 偏移，否则认原子后位；取消回焦此快照。
    const preSel = window.getSelection();
    let preCaret = null;
    if (preSel && preSel.rangeCount
        && host.contains(preSel.getRangeAt(0).startContainer)) {
      preCaret = caretInfo(host).offset;
    } else {
      // 原子后位认源码坐标单点（§77：Range 计长
      // 不计 <br> 与源码坐标分叉，mdTextUpto 同口径）。
      preCaret = mdTextUpto(host, sp, sp.childNodes.length).length;
    }
    focusHost(ta);
    if (initialText !== undefined) {
      ta.setSelectionRange(ta.value.length, ta.value.length);
    } else ta.select();
    let done = false;
    // 回焦判据（线X 项4）：焦点仍在浮层域内（事件目
    // 标在 wrap 内或焦点已落 body）才回焦；用户已点
    // 他段（relatedTarget/activeElement 为他可编辑
    // 宿主）不抢——保存路经 __mnNoStealBid 令后续
    // dom_set 只换 HTML 不落焦。
    const focusInPanel = (target) => {
      if (target && wrap.contains(target)) return true;
      const ae = document.activeElement;
      if (!ae || ae === document.body || wrap.contains(ae)) return true;
      return !(ae.isContentEditable && ae !== host);
    };
    const restoreCaret = () => {
      focusHost(host);
      const [pn, po] = rangePoint(host, preCaret ?? 0);
      const r = document.createRange();
      r.setStart(pn, po);
      r.collapse(true);
      const s2 = window.getSelection();
      s2.removeAllRanges();
      s2.addRange(r);
    };
    const commit = (save, via, target) => {
      if (done) return;
      done = true;
      const text = ta.value;
      const refocus = focusInPanel(target);
      closeAtomEditor();
      if (save) {
        if (!refocus) window.__mnNoStealBid = host.dataset.bid;
        dioxus.send(JSON.stringify({
          op: 'atomEdit', id: host.dataset.bid, atomId: node.id, text,
          ...(node.type === 'callout' ? { calloutType: variant } : {}),
          ...(node.type === 'codeBlock' ? { lang: codeLang } : {}),
        }));
        mnNote('inline atom edit save via=' + via + ' type=' + node.type
          + (node.type === 'callout' ? ' variant=' + variant : '')
          + (node.type === 'codeBlock' ? ' lang=' + (codeLang || '-') : '')
          + ' refocus=' + (refocus ? 1 : 0));
      } else {
        if (refocus) restoreCaret();
        mnNote('inline atom edit cancelled via=' + via
          + ' refocus=' + (refocus ? 1 : 0));
      }
    };
    // 双钮 pointerdown 压焦点转移，同 chip：取消钮
    // 点击不得先被 textarea 失焦提交抢走（触屏按钮
    // tap 不落焦、relatedTarget 为空的竞速同压）。
    [cancelBtn, saveBtn].forEach((b) => b.addEventListener(
      'pointerdown', (pe) => pe.preventDefault()));
    cancelBtn.addEventListener('click', () => commit(false, 'button'));
    saveBtn.addEventListener('click', () => commit(true, 'button'));
    ta.addEventListener('keydown', (ke) => {
      ke.stopPropagation();
      // 编辑框内 Ctrl/Cmd+A 全选焦点游程（textarea 吞键
      // 只选框内文）：先提交关框，再以宿主段为焦点接管；
      // rAF 复施防提交重渲染塌选区。
      if ((ke.ctrlKey || ke.metaKey) && !ke.altKey
          && (ke.key === 'a' || ke.key === 'A')) {
        ke.preventDefault();
        commit(true, 'select-all');
        selectAllFocusRun(host);
        requestAnimationFrame(() => selectAllFocusRun(host));
      } else if (ke.key === 'Enter' && (!ke.shiftKey || isCode) && !ke.isComposing) {
        ke.preventDefault();
        commit(true, 'enter');
      } else if (ke.key === 'Escape') {
        ke.preventDefault();
        commit(false, 'esc');
      }
    });
    // 失焦离开浮层即提交（旧口径保留）；焦点在浮层
    // 内（双钮/chip 键盘落焦）不提交。
    ta.addEventListener('blur', (be) => {
      if (be.relatedTarget && wrap.contains(be.relatedTarget)) return;
      commit(true, 'blur', be.relatedTarget);
    });
    mnNote('inline atom edit open type=' + node.type);
  };
  root.addEventListener('dblclick', openAtomEditor);
  // 行内面面板统一（2026-12-14 用户裁定）：同行混排
  // 原子/标记型单击预览面统一开编辑框面板（引用/提示
  // 既有面板同形同语义）。覆盖粗/斜/粗斜/删/高亮/
  // 行内代码/标签/链接/脚注/wiki/公式面 + 预览态原子
  // 面（data-moment-atom，无 JSON 旧靠整选+冒泡进源码）。
  // 命中判据单源 faceOf：认 DOM 身份与型，不经坐标反
  // 查；触发主路 pointerup 手势内（iOS click 合成事件
  // 非可信激活、进编辑链未达的同族根治，与画布落焦/
  // 斜杠行激活同口径），click 兜底去重。回写双路：
  // 预览面 markEdit op 按型+同型序位+旧文定位源码跨
  // 度（core replace_inline_face 单源）；编辑面改面
  // 文本节点后派 input 同步（标记元素保形、读回折字
  // 面）。面外普通文本不经此路（预览进源码/编辑落光
  // 标，canvas tapLand 显式兜底）。
  const FACE_SEL = 'strong, em, s, del, code, u, '
    + 'mark.moment-highlight, span.moment-highlight, '
    + 'span.mn-tag-text, a, sup.footnote-ref, .math-inline, '
    + 'span.mn-atom[data-moment-atom]';
  function faceKind(el) {
    if (!el || !el.tagName) return null;
    const cls = el.classList;
    if (cls.contains('mn-atom') && el.hasAttribute('data-moment-atom')) {
      return 'atom:' + el.getAttribute('data-moment-atom');
    }
    if (cls.contains('mn-tag-text')) return 'hashtag';
    if (cls.contains('moment-highlight')) return 'highlight';
    if (cls.contains('footnote-ref')) return 'footnote';
    if (cls.contains('math-inline')) return 'formula';
    switch (el.tagName) {
      case 'STRONG': {
        const em = el.querySelector(':scope > em');
        return em && em.textContent === el.textContent
          ? 'boldItalic' : 'bold';
      }
      case 'EM': {
        const st = el.querySelector(':scope > strong');
        if (st && st.textContent === el.textContent) return 'boldItalic';
        const p = el.parentElement;
        if (p && p.tagName === 'STRONG'
            && p.textContent === el.textContent) return null;
        return 'italic';
      }
      case 'S': case 'DEL': return 'strikethrough';
      case 'CODE': return 'code';
      case 'U': return 'underline';
      case 'A': {
        if (el.closest('.footnote-ref')) return 'footnote';
        if (cls.contains('moment-wiki-link')) return 'wiki';
        if (cls.contains('footnote-backref')) return null;
        return 'link';
      }
      default: return null;
    }
  }
  function faceOf(target) {
    if (!target || !target.closest) return null;
    if (target.closest('#slash-panel, .mn-atom-editor-wrap, '
        + 'button, input, textarea, .todo-checkbox, [role="checkbox"]')) {
      return null;
    }
    const el = target.closest(FACE_SEL);
    if (!el || !root.contains(el)) return null;
    // 编辑面 typed 原子归既有 atom 面板（data-mn-atom
    // JSON 身份），本路只接预览原子与标记面。
    if (el.classList.contains('mn-atom')
        && el.hasAttribute('data-mn-atom')) return null;
    if (el.closest('span.mn-atom[data-mn-atom]')) return null;
    if (el.closest('pre')) return null;
    const hit = el.closest('.md-hit');
    const host = el.closest('[data-bid]');
    if (!hit && !host) return null;
    if (host && ['mdsrc', 'codeBlock', 'musicInput']
        .includes(host.dataset.btype)) return null;
    if (!el.closest('.editor-body')) return null;
    let faceEl = el;
    let kind = faceKind(el);
    if (!kind && el.tagName === 'EM' && el.parentElement
        && el.parentElement.tagName === 'STRONG') {
      faceEl = el.parentElement;
      kind = 'boldItalic';
    }
    if (!kind) return null;
    // 脚注面认 sup 本体（内层 a 同面不重复计数）。
    if (kind === 'footnote') {
      faceEl = el.closest('.footnote-ref') || el;
    }
    const scope = hit || host;
    const faces = Array.from(scope.querySelectorAll(FACE_SEL))
      .filter((f) => faceKind(f) === kind
        && !(kind === 'footnote' && f.tagName === 'A'));
    const occurrence = faces.indexOf(faceEl);
    let oldInner = faceEl.textContent;
    if (kind === 'footnote') {
      const a = faceEl.querySelector('a') || faceEl;
      const href = a.getAttribute && a.getAttribute('href') || '';
      const m = href.match(/^#fn-(.+)$/);
      if (m) oldInner = decodeURIComponent(m[1]);
    }
    if (kind === 'formula' && faceEl.dataset && faceEl.dataset.tex) {
      oldInner = faceEl.dataset.tex;
    }
    return { el: faceEl, kind, occurrence, oldInner,
      bid: hit ? (hit.dataset.bids || '').split(',')[0]
        : host.dataset.bid,
      preview: !!hit, host };
  }
  let facePanelEl = null;
  const closeFacePanel = () => {
    if (facePanelEl) { facePanelEl.remove(); facePanelEl = null; }
  };
  bridgeDisposers.push(closeFacePanel);
  function openFacePanel(face) {
    closeFacePanel();
    closeAtomEditor();
    const labels = window.__mnAtomLabels || {};
    const titleText = labels[face.kind]
      || labels[face.kind.replace('atom:', '')] || '';
    const isCode = ['code', 'formula'].includes(face.kind)
      || face.kind === 'atom:codeBlock';
    const wrap = document.createElement('div');
    wrap.className = 'mn-atom-editor-wrap';
    wrap.setAttribute('role', 'dialog');
    wrap.dataset.faceKind = face.kind;
    const form = document.createElement('div');
    form.className = 'slash-link-form';
    const title = document.createElement('div');
    title.className = 'slash-link-title';
    title.textContent = titleText;
    wrap.setAttribute('aria-label', titleText);
    form.appendChild(title);
    const ta = document.createElement('textarea');
    ta.className = 'mn-atom-editor';
    ta.value = face.oldInner;
    ta.setAttribute('aria-label', titleText);
    ta.rows = isCode ? 1
      : Math.min(6, Math.max(1, ta.value.split('\n').length));
    if (isCode) ta.style.fontFamily = 'var(--font-family-mono)';
    form.appendChild(ta);
    const actions = document.createElement('div');
    actions.className = 'slash-link-actions';
    const cancelBtn = document.createElement('button');
    cancelBtn.type = 'button';
    cancelBtn.textContent = labels.cancel || '';
    const saveBtn = document.createElement('button');
    saveBtn.type = 'button';
    saveBtn.className = 'slash-link-submit';
    saveBtn.textContent = labels.save || '';
    actions.appendChild(cancelBtn);
    actions.appendChild(saveBtn);
    form.appendChild(actions);
    wrap.appendChild(form);
    // 几何定位认 placeAtomPanel 单点（与原子面板同
    // 键盘带钳）。
    const rect = face.el.getBoundingClientRect();
    placeAtomPanel(wrap, rect, face.el);
    facePanelEl = wrap;
    focusHost(ta);
    ta.select();
    let done = false;
    const commit = (save, via) => {
      if (done) return;
      done = true;
      const text = ta.value;
      closeFacePanel();
      if (!save) {
        mnNote('inline face edit cancelled kind=' + face.kind
          + ' via=' + via);
        return;
      }
      if (text === face.oldInner) {
        mnNote('inline face edit unchanged kind=' + face.kind);
        return;
      }
      if (face.preview) {
        dioxus.send(JSON.stringify({
          op: 'markEdit', id: face.bid, kind: face.kind,
          occurrence: face.occurrence, old: face.oldInner, text,
        }));
      } else if (face.el.isConnected) {
        if (text === '') face.el.remove();
        else face.el.textContent = text;
        const host = face.host;
        if (host && host.isConnected) {
          host.dispatchEvent(new InputEvent('input', {
            bubbles: true, inputType: 'insertText', data: text,
          }));
        }
      }
      mnNote('inline face edit save kind=' + face.kind
        + ' occ=' + face.occurrence + ' via=' + via
        + ' preview=' + (face.preview ? 1 : 0));
    };
    [cancelBtn, saveBtn].forEach((b) => b.addEventListener(
      'pointerdown', (pe) => pe.preventDefault()));
    cancelBtn.addEventListener('click', () => commit(false, 'button'));
    saveBtn.addEventListener('click', () => commit(true, 'button'));
    ta.addEventListener('keydown', (ke) => {
      ke.stopPropagation();
      // 编辑框内 Ctrl/Cmd+A 全选焦点游程（同原子编辑框）。
      if ((ke.ctrlKey || ke.metaKey) && !ke.altKey
          && (ke.key === 'a' || ke.key === 'A')) {
        ke.preventDefault();
        commit(true, 'select-all');
        selectAllFocusRun(host);
        requestAnimationFrame(() => selectAllFocusRun(host));
      } else if (ke.key === 'Enter' && (!ke.shiftKey || isCode)
          && !ke.isComposing) {
        ke.preventDefault();
        commit(true, 'enter');
      } else if (ke.key === 'Escape') {
        ke.preventDefault();
        commit(false, 'esc');
      }
    });
    const openedAt = Date.now();
    ta.addEventListener('blur', (be) => {
      if (be.relatedTarget && wrap.contains(be.relatedTarget)) return;
      // pointerup 开面板后合成 click 的焦点转移会抢走
      // textarea 焦点（落 md-hit/宿主），开后 600ms 内
      // 的 blur 是该回声、不是用户离开：回焦不提交。
      if (Date.now() - openedAt < 600) {
        setTimeout(() => { if (facePanelEl === wrap) focusHost(ta); }, 0);
        return;
      }
      commit(true, 'blur');
    });
    mnNote('inline face edit open kind=' + face.kind
      + ' occ=' + face.occurrence
      + ' preview=' + (face.preview ? 1 : 0));
  }
  let facePress = null;
  let faceTapDone = null;
  root.addEventListener('pointerdown', (e) => {
    facePress = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
        || (e.pointerType === 'mouse' && e.button !== 0)
        || e.ctrlKey || e.metaKey) return;
    const face = faceOf(e.target);
    if (!face) return;
    facePress = { face, x: e.clientX, y: e.clientY,
      t: Date.now(), id: e.pointerId };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = facePress;
    facePress = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && !sel.isCollapsed) return;
    faceTapDone = { x: e.clientX, y: e.clientY, t: Date.now() };
    e.preventDefault();
    openFacePanel(p.face);
  }, true);
  root.addEventListener('pointercancel', () => { facePress = null; }, true);
  root.addEventListener('click', (e) => {
    if (e.ctrlKey || e.metaKey) return;
    const face = faceOf(e.target);
    if (!face) return;
    e.preventDefault();
    e.stopPropagation();
    if (faceTapDone && Date.now() - faceTapDone.t <= 1000) {
      const dx = e.clientX - faceTapDone.x;
      const dy = e.clientY - faceTapDone.y;
      if (dx * dx + dy * dy <= 4) {
        // pointerup 已开面板：合成 click 只回焦编辑框，
        // 不二次开、不让焦点落回面宿主触发 blur 提交。
        const ta = facePanelEl
          && facePanelEl.querySelector('textarea');
        if (ta) { focusHost(ta); ta.select(); }
        return;
      }
    }
    openFacePanel(face);
  }, true);
  // 空段首插原子开面板（fix/web-slash-head-mix）：Rust
  // op_convert 产原子后经 dom_set 回写活 DOM，面板须等
  // 原子面落地再开——rAF 有界重试认 data-mn-atom id 身
  // 份，不按文本/坐标反查（同文相邻不串面）。
  window.__mnOpenAtomEditorById = (bid, atomId) => {
    let tries = 0;
    const attempt = () => {
      const host = root.querySelector('[data-bid="' + bid + '"]');
      const sp = host ? [...host.querySelectorAll('span.mn-atom')].find((s) => {
        try { return JSON.parse(s.getAttribute('data-mn-atom')).id === atomId; }
        catch (_) { return false; }
      }) : null;
      if (sp) {
        openAtomEditor(sp);
        mnNote('inline atom edit open via slash-head-insert id=' + atomId);
        return;
      }
      if (++tries < 90) requestAnimationFrame(attempt);
      else mnNote('inline atom edit open via slash-head-insert missed id=' + atomId + ' src=editor-js-bridge');
    };
    attempt();
  };
  // 编辑面链接点按落光标不导航（混排矩阵点不进根治）：
  // contenteditable 内 <a> 点击各引擎默认不一（Chromium
  // 导航），preventDefault 只压导航、mousedown 已落光标；
  // Ctrl/Cmd+点保留打开。只读预览面（无 data-bid 宿主）
  // 不干预。
  root.addEventListener('click', (e) => {
    if (e.ctrlKey || e.metaKey) return;
    const a = e.target && e.target.closest ? e.target.closest('a') : null;
    if (!a || !root.contains(a)) return;
    // 编辑页正文内链接恒落光标/进源码不导航（含 md-hit
    // 预览面：点击本就进源码编辑，导航是竞速误跳）。
    if (!a.closest('.editor-body')) return;
    e.preventDefault();
    mnNote('editor link click caret (no navigate)');
  }, true);
  // 整选输入拦截（2026-12-12 云浏览器实测：点引用整选
  // 后打 Q9，选区被原生替换、胶囊销毁变纯文本不恢复）。
  // 语义：整选 + 打字/组字/粘贴 = 进子编辑（型保真、
  // 输入为子编辑初值、提交才落 children）；整选 + 退格/
  // Delete = 整删原子（显式删除、邻文保真、光标落原
  // 位）；整选 + Enter = 开子编辑。无文型（divider/
  // image/gallery）无子编辑：打字落原子后文本、不销毁。
  const ATOM_EDIT_TYPES = ['quote','callout','codeBlock','heading','heading1','heading2','heading3','todo','bulleted-list','numbered-list','bulletList','numberList','formula','mathBlock','imageTextRow'];
  function selectedAtom() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return null;
    const r = sel.getRangeAt(0);
    for (const sp of root.querySelectorAll('span.mn-atom')) {
      if (!sp.parentNode) continue;
      // 整选判据认 DOM 身份：选区两端与 selectNode(sp)
      // 两端逐点相等才算整选该面。旧源码坐标相等口径在
      // 同文/空文相邻原子间坐标可重合、反查串面（点错
      // 相邻同病）；边界点比较无坐标换算、多一字少一字
      // 亦不算。重涂恢复的文本端点与元素边界同点等价。
      const ar = document.createRange();
      ar.selectNode(sp);
      if (r.compareBoundaryPoints(Range.START_TO_START, ar) === 0
          && r.compareBoundaryPoints(Range.END_TO_END, ar) === 0) return sp;
    }
    return null;
  }
  function atomNodeOf(sp) {
    try { return JSON.parse(sp.getAttribute('data-mn-atom')); } catch (_) { return null; }
  }
  function deleteSelectedAtom(sp, via) {
    // 整删单点：不走原生选区删除（跨 ce=false 边界各
    // 引擎行为不一），删 span 后光标落原位、同步落模型。
    const node = atomNodeOf(sp);
    const parent = sp.parentNode;
    const idx = Array.prototype.indexOf.call(parent.childNodes, sp);
    const host = sp.closest('[data-bid]');
    sp.remove();
    // 原位落点走文本锚（扩大审计同族）：元素边界无几何
    // 锚、光标绘上行行首。认删除点紧邻节点形态落锚。
    const next = parent.childNodes[Math.min(idx, parent.childNodes.length)] || null;
    const prev = parent.childNodes[Math.min(idx, parent.childNodes.length) - 1] || null;
    let pn, po;
    if (next && next.nodeType === 3) { pn = next; po = 0; }
    else if (next) { [pn, po] = caretAnchorBeforeEl(next); }
    else if (prev && prev.nodeType === 3) { pn = prev; po = visEndOfTextNode(prev); }
    else if (prev) { [pn, po] = caretAnchorAfterEl(prev); }
    else {
      const t = document.createTextNode('\u200b');
      parent.appendChild(t); pn = t; po = 0;
    }
    const r = document.createRange();
    r.setStart(pn, po);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    if (host) scheduleInputSync(host);
    mnNote('inline atom deleted via ' + via + ' type=' + (node && node.type));
  }
  root.addEventListener('keydown', (e) => {
    if (atomEditorEl) return;
    // 组字进行中选区恒为 marked、整选原子形态不存在，
    // 逐键全原子扫描纯属组字热路径重活（iOS 229 lag
    // 同族：逐键全量只认必要拍）。首键 229 时 composing
    // 标志未起、仍走扫描拦截，compositionstart 兜底同在。
    if (composing) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    const editable = node && ATOM_EDIT_TYPES.includes(node.type);
    if (e.key === 'Backspace' || e.key === 'Delete') {
      e.preventDefault();
      e.stopPropagation();
      deleteSelectedAtom(sp, e.key);
      return;
    }
    if (e.key === 'Enter' && editable) {
      e.preventDefault();
      e.stopPropagation();
      openAtomEditor(sp);
      mnNote('inline atom edit open via enter-selected type=' + node.type);
      return;
    }
    const composingKey = e.key === 'Process' || e.keyCode === 229;
    if (editable && (composingKey || (e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey))) {
      e.preventDefault();
      e.stopPropagation();
      // 整选打字/组字/粘贴不销毁原内容（2026-12-12 生产域
      // 实测改判）：初值=原内文+输入、光标落尾追加；显式
      // 双击/Enter 进子编辑才全选种子。
      openAtomEditor(sp, sp.textContent + (composingKey ? '' : e.key));
      mnNote('inline atom edit open via ' + (composingKey ? 'composition' : 'typing')
        + '-selected type=' + node.type);
      return;
    }
    if (!editable && e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) {
      // 无文型整选打字：字手工落原子后邻文（原生插入在
      // ce=false 边界各引擎会替换原子/吸入面内，实测
      // Chromium 把整选空原子替换成带面样式的文本）。
      e.preventDefault();
      e.stopPropagation();
      insertTextAfterAtom(sp, e.key);
      mnNote('inline atom typing-after type=' + (node && node.type));
    }
  }, true);
  // beforeinput 路（insertText 无 keydown 的引擎/自动
  // 化输入、移动端软键盘）：与 keydown 同语义拦截，
  // 整选输入不走原生选区替换。
  root.addEventListener('beforeinput', (e) => {
    if (atomEditorEl) return;
    // 组字拍（insertCompositionText）同 keydown 口径跳扫描；
    // 上屏拍 isComposing=false 照常拦截整选输入。
    if (e.isComposing) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    const editable = node && ATOM_EDIT_TYPES.includes(node.type);
    if (e.inputType === 'deleteContentBackward' || e.inputType === 'deleteContentForward') {
      e.preventDefault();
      e.stopPropagation();
      deleteSelectedAtom(sp, e.inputType);
      return;
    }
    if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
      if (editable) {
        e.preventDefault();
        e.stopPropagation();
        openAtomEditor(sp);
        mnNote('inline atom edit open via beforeinput-enter type=' + node.type);
      }
      return;
    }
    if ((e.inputType === 'insertText' || e.inputType === 'insertCompositionText')
        && e.data) {
      e.preventDefault();
      e.stopPropagation();
      if (editable) {
        openAtomEditor(sp, sp.textContent + e.data);
        mnNote('inline atom edit open via beforeinput-' + e.inputType + ' type=' + node.type);
      } else {
        insertTextAfterAtom(sp, e.data);
        mnNote('inline atom beforeinput-after type=' + (node && node.type));
      }
    }
  }, true);
  root.addEventListener('compositionstart', (e) => {
    if (atomEditorEl) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    if (!node || !ATOM_EDIT_TYPES.includes(node.type)) return;
    // keydown 229 未先行拦截的引擎兜底：开子编辑承接，
    // 不 preventDefault（组字已在宿主起、取消即丢字；
    // 焦点移 textarea 后 IME 续组字落编辑区）。
    openAtomEditor(sp, sp.textContent);
    mnNote('inline atom edit open via compositionstart-selected type=' + node.type);
  }, true);
  function insertTextAfterAtom(sp, text) {
    const host = sp.closest('[data-bid]');
    const tn = document.createTextNode(text);
    sp.parentNode.insertBefore(tn, sp.nextSibling);
    const r = document.createRange();
    r.setStart(tn, text.length);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    if (host) scheduleInputSync(host);
  }
  root.addEventListener('paste', (e) => {
    if (atomEditorEl) return;
    // 结构化载荷粘贴（I5）不进原子子编辑草稿，
    // 放行 canvas paste splice 恢复身份（选区罩
    // 原子时 before/after 切分即替换该原子）。
    if (clipReadPayload(e.clipboardData)) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    if (!node) return;
    const text = e.clipboardData ? e.clipboardData.getData('text/plain') : '';
    e.preventDefault();
    e.stopPropagation();
    if (!ATOM_EDIT_TYPES.includes(node.type)) {
      insertTextAfterAtom(sp, text);
      mnNote('inline atom paste-after type=' + node.type + ' len=' + text.length);
      return;
    }
    openAtomEditor(sp, sp.textContent + text);
    mnNote('inline atom edit open via paste-selected type=' + node.type + ' len=' + text.length);
  }, true);
  window.__mnSetHtml = (bid, html, offset) => {
    resetComposing('slash-apply-set-html', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    el.innerHTML = html;
    decorateAtoms(el);
    // 失焦提交防抢回（线X 项4）：用户已点他段时
    // dom_set 只换 HTML、不落焦（一次性旗消费即清）。
    if (window.__mnNoStealBid === bid) {
      window.__mnNoStealBid = null;
      mnNote('dom set no-steal bid=' + bid);
      return;
    }
    // 落点守卫已武装他块（粘贴/拆分双投递：dom_set 回
    // 写首块、focus 守卫落末块）：dom_set 附带聚焦不得
    // 抢回首块——投递序反转时光标被拽回上行且守卫随
    // focusin 他块撤防、无人拉回。只换 HTML，终局落点
    // 归守卫（fix_web_caret_jump_insert_paste）。
    if (mnMdFocusGuard && mnMdFocusGuard.bid !== bid) {
      mnNote('dom set no-steal guard bid=' + bid
        + ' guardBid=' + mnMdFocusGuard.bid + ' src=editor-js-bridge');
      return;
    }
    window.__mnFocus(bid, offset);
  };
  // 行内派生重涂（web-editor-text-run S1）：Rust 在同步
  // 落模型后把 core 派生涂装版 HTML 回推至此。涂装纯显
  // 示层（span.mn-tag-text 蓝字标签 / mark.moment-highlight），本函数
  // 只决定「是否值得换 DOM」：组字中不换（marked 文本
  // 不可重构）、候选文本与现 DOM 文本（剥零宽锚后）不
  // 恒等不换（同步后又有新键入、本候选已过时，等下一
  // 拍）、涂装签名（元素种类+文本序）已一致不换（成形
  // 态未变、免扰光标）、块内有非折叠选区不换。真换时
  // 按字符偏移保光标（与 __mnSetHtml 同口径）。跳过原
  // 因与已涂各经 mnNote 回传 Diag（决策记行）。
  window.__mnPaint = (bid, html) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    if (composing) { mnNote('inline paint skip composing bid=' + bid + ' src=editor-js-bridge'); return; }
    const tpl = document.createElement('template');
    tpl.innerHTML = html;
    const norm = (s) => (s || '').replace(/\u200b/g, '').replace(/\u00a0/g, ' ');
    // 模型等价文本：涂装元素的字面定界符不在元素文本
    // 内，须回裹再比（mark ==、strong/b **、em/i *、
    // s ~~/code `，与 core emit_painted 派生同表）；
    // 两侧同式（DOM 已涂装时同样回裹），<br> 记 \n。
    // 裸 textContent 对比会让任何含涂装的候选恒
    // stale（S1 探针实证）。嵌套元素递归回裹
    // （strong>em → ***…*** 与模型字面同形）。
    const WRAP = { STRONG: '**', B: '**', EM: '*', I: '*', S: '~~', STRIKE: '~~', DEL: '~~', CODE: '`' };
    const modelText = (node) => {
      let out = '';
      const walk = (n) => {
        n.childNodes.forEach((c) => {
          if (c.nodeType === 3) out += c.textContent;
          else if (c.nodeType === 1) {
            if (c.tagName === 'BR') out += '\n';
            else if (c.tagName === 'A') {
              out += '['; walk(c); out += '](' + (c.getAttribute('href') || '') + ')';
            } else if (c.tagName === 'MARK' && c.classList.contains('moment-highlight')) {
              out += '=='; walk(c); out += '==';
            } else if (WRAP[c.tagName]) {
              out += WRAP[c.tagName]; walk(c); out += WRAP[c.tagName];
            } else walk(c);
          }
        });
      };
      walk(node);
      return out;
    };
    const candText = norm(modelText(tpl.content));
    const domText = norm(modelText(el));
    if (candText !== domText) {
      mnNote('inline paint skip stale bid=' + bid +
        ' cand=' + JSON.stringify(candText.slice(-16)) +
        ' dom=' + JSON.stringify(domText.slice(-16)) + ' src=editor-js-bridge');
      return;
    }
    const sig = (n) => [...n.querySelectorAll('span.mn-tag-text, mark.moment-highlight, span.mn-atom, strong, em, s, code, b, i, a')]
      .map((e) => e.tagName + ':' + e.textContent + ':' + (e.getAttribute('data-mn-atom') || e.getAttribute('href') || '')).join('|');
    if (sig(tpl.content) === sig(el)) {
      mnNote('inline paint skip same bid=' + bid + ' src=editor-js-bridge');
      return;
    }
    const sel = window.getSelection();
    let caret = -1;
    let caretLen = 0;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (el.contains(r.startContainer)) {
        // 选区保真重涂（fix_web_slash_tag_paint）：旧口径
        // 非折叠选区直接跳过，斜杠 hashtag 种子选中态
        // 推涂恒被吞、标签恒黑。改捕获偏移+长度、换
        // DOM 后同口径复位选区（__mnFocus 带 len）。
        const o = rangeOffsets(el, r);
        caret = o.start;
        caretLen = o.len;
      }
    }
    el.innerHTML = html;
    decorateAtoms(el);
    if (caret >= 0) window.__mnFocus(bid, caret, caretLen);
    mnNote('inline paint applied bid=' + bid);
  };
  // md 预览→源码的落点守卫（M9 复核）：目标源码块由 Dioxus
  // 在点击后异步挂载，且合并路径的 persist/物化 effect 会再
  // 触发重渲染换掉节点，固定延时（如旧实现 setTimeout 60ms）
  // 与之竞速、整段丢失聚焦（list-group 实测选区为空、active
  // 为 BODY）。改走确定性挂载信号：MutationObserver 守到可
  // 编辑目标出现即经 __mnFocus 落点，目标被重挂载替换则对
  // 新节点重落；守卫不按时间/帧数撤防（落点后一帧看似落稳、
  // 其后仍有重挂载的实测教训），只在用户接管时撤防——按键/
  // 点按/开始组字（capture 阶段先于本次输入的 DOM 变更，绝
  // 不与输入抢光标）、焦点转到其他块、或桥清理。全程无定时器。
  let mnMdFocusGuard = null;
  const disarmMdFocusGuard = (reason) => {
    if (!mnMdFocusGuard) return;
    // 撤防原因回传（feat_web_diag_decision_coverage）：
    // 此前四路撤防（按键/点按/组字/焦点转他块）不可分。
    mnNote('focus guard disarmed reason=' + (reason || 'cleanup') + ' bid=' + mnMdFocusGuard.bid + ' src=editor-js-bridge');
    mnMdFocusGuard.observer.disconnect();
    mnMdFocusGuard = null;
  };
  bridgeDisposers.push(() => disarmMdFocusGuard('cleanup'));
  root.addEventListener('keydown', () => disarmMdFocusGuard('keydown'), true);
  root.addEventListener('pointerdown', () => disarmMdFocusGuard('pointerdown'), true);
  root.addEventListener('compositionstart', () => disarmMdFocusGuard('composition'), true);
  root.addEventListener('focusin', (e) => {
    if (!mnMdFocusGuard) return;
    const el = e.target && e.target.closest ? e.target.closest('[data-bid]') : null;
    if (el && el.dataset.bid !== mnMdFocusGuard.bid) disarmMdFocusGuard('focus-other');
  }, true);
  window.__mnFocusAtMount = (bid, offset, len, auth) => {
    disarmMdFocusGuard('replace');
    const findTarget = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      return el && el.isContentEditable ? el : null;
    };
    const guard = { bid, observer: null, appliedEl: null, activated: false };
    // 目标渲染为 MD 预览（.md-hit 无 data-bid）/原子块时
    // 可编辑目标永不出现，守卫旧口径恒等、光标滞留上行
    // （粘贴末行 # 标题实证）：预览面经 mdEnter/focusBlock
    // 激活为源码编辑态后由 observer 落点（与方向键
    // landPreview 同路）；原子面落相邻可编辑条目
    // （placeNativeAt 同口径）后撤防，不留陈旧守卫抢焦。
    const tryFallback = () => {
      if (guard.activated) return;
      const hit = [...root.querySelectorAll('.md-hit')]
        .find((n) => (n.dataset.bids || '').split(',').includes(bid));
      if (hit) {
        guard.activated = true;
        const bids = (hit.dataset.bids || '').split(',').filter(Boolean);
        if (bids.length >= 2) {
          dioxus.send(JSON.stringify({ op: 'mdEnter', id: bids[0], bids, off: offset }));
        } else {
          dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid, collapsed: true }));
        }
        mnNote('focus guard preview-activate bid=' + bid + ' off=' + offset
          + ' group=' + bids.length + ' src=editor-js-bridge');
        return;
      }
      const entries = docEntries();
      const i = entryIndexOfBid(entries, bid);
      if (i >= 0 && entries[i].kind === 'atomic') {
        guard.activated = true;
        mnNote('focus guard atomic-land bid=' + bid + ' off=' + offset
          + ' src=editor-js-bridge');
        placeNativeAt({ bid, off: offset });
        disarmMdFocusGuard('atomic-land');
      }
    };
    const apply = (el) => {
      guard.appliedEl = el;
      // 守卫只救援、不覆盖原生落点（fix_web_tap_caret_jump，
      // 用户 2026-12-22 真机：点「的」右侧光标先落对、不到
      // 一秒右跳一字，偶发左跳）：武装偏移来自 pointerdown
      // caretRangeFromPoint 估算，与 Safari 触摸原生落点亲和
      // 可差一字；旧口径挂载/重挂载即无条件 __mnFocus 覆
      // 写，focusBlock 重渲换节点时把已落对的原生光标拽到
      // 估算位。整替为救援语义：目标内已有折叠光标（原生
      // 已落）恒不干预，只记决策行；选区丢失（落 BODY/他
      // 块）才以武装偏移救援落点。len 选区形不走此守卫
      // 口径（显式选区意图照常落）。
      const sel = window.getSelection();
      // 权威落点（auth，结构操作 focus_req）：武装偏移是
      // 模型真值，同块旧光标在场不构成 native-hold——只
      // 认偏移已对齐才 hold，否则落武装位（插入块后同
      // 节点换 innerHTML 光标塌段首、守卫因元素未变不
      // 救援的同族面）。点按估算武装（auth 缺席）维持
      // 原生落点优先口径不变。
      if (!len && sel && sel.rangeCount && sel.isCollapsed
          && sel.anchorNode && el.contains(sel.anchorNode)
          && (!auth || posFromNode(el, sel.anchorNode, sel.anchorOffset) === offset)) {
        mnNote('focus guard native-hold bid=' + bid + ' off=' + offset
          + ' src=editor-js-bridge');
        return;
      }
      mnNote('focus guard rescue-apply bid=' + bid + ' off=' + offset
        + ' src=editor-js-bridge');
      window.__mnFocus(bid, offset, len);
    };
    guard.observer = new MutationObserver(() => {
      if (mnMdFocusGuard !== guard) return;
      const el = findTarget();
      if (el && el !== guard.appliedEl) apply(el);
      else if (!el) tryFallback();
    });
    mnMdFocusGuard = guard;
    const now = findTarget();
    if (now) apply(now);
    else tryFallback();
    guard.observer.observe(root, { childList: true, subtree: true });
  };
  // ---------- 块排序（iOS 桌面式长按拾起，新增能力） ----------
  // 原版 editor.js 有一套从未接线的拖拽实现（无元素被设
  // draggable、三个处理函数无引用、活体不可用）；这里以指
  // 针事件自建引擎，无拖柄：拾起的单元本体即浮块。触屏
  // 长按 480ms 拾起（文本族不拾起恒认原生选区，
  // pickupAllowed 单点；codeBlock/胶囊光标在本块内时
  // 不武装、选词接管）；桌面原子/组合块按下移动 ≥6px
  // 拾起、codeBlock/胶囊静止 hold 280ms 拾起（移动
  // >6px 视为选词、本次按下放弃）。拾起同帧震动反馈
  // + 玻璃抬升（.mn-lifted，
  // 拾起框按块自身视觉面动态定形、视觉面等距外扩轻微
  // 缩小，见 resolveLiftSurface/LIFT_INSET）；
  // 拖动由单一 rAF 循环驱动：浮块以 translate 属性跟指
  // （transform 只管拾起/落位的 scale 弹簧；拾起缩放以
  // 视觉面中心为原点、抓握点位移由 translate 补偿，见
  // LIFT_INSET），落点按缓
  // 存 rect + 累计滚动量以最近中点规则判定，兄弟以
  // FLIP 链让位（--motion-reorder），边缘自动滚动同由
  // rAF 循环每帧步进（旧引擎只在 pointermove 时滚、手
  // 指停在边缘不滚）。松手浮块弹簧落位，落定同帧发
  // moveBlock{ids,to,sync} 给 Rust 重排落盘并清全部
  // transform（撤销栈由消息循环按结构性变化压栈）；取
  // 消（pointercancel/blur/Esc）走 --motion-reorder 曲
  // 线复位、不发 moveBlock。单元 = 栏/
  // 正文容器的直子元素；ids 解析序：data-bids（预览/列表
  // 组）> data-bid/data-wrapbid（直子自带）> 内嵌 [data-bid]
  // （todo 行/列表/标注的内层可编辑区，其 id 由 Rust
  // find_loc 解析到顶层块）。
  function unitBids(unit) {
    if (!unit || !unit.getAttribute) return null;
    const multi = unit.getAttribute('data-bids');
    if (multi) return multi.split(',').filter(Boolean);
    // 列表宿主本体即顶层块（data-listbid）：内层首项 id
    // 不是顶层块，拾起/菜单/排序的 ids 须为列表块本身。
    const listBid = unit.getAttribute('data-listbid');
    if (listBid) return [listBid];
    const own = unit.getAttribute('data-bid') || unit.getAttribute('data-wrapbid');
    if (own) return [own];
    const inner = unit.querySelector ? unit.querySelector('[data-bid]') : null;
    if (inner) return [inner.getAttribute('data-bid')];
    return null;
  }
  function unitOf(node) {
    const body = root.querySelector('.editor-body');
    if (!body || !node) return null;
    let el = node.nodeType === 1 ? node : node.parentElement;
    while (el && el !== body && el !== root) {
      const p = el.parentElement;
      if (!p) return null;
      // 游程段落即单元（S2）：上行到 .run-host 直子即停，
      // 不把整宿主当一个单元（段落自身形状/拖拽口径与逐
      // 块时代的块单元一致）。
      if (p.classList && p.classList.contains('run-host')) {
        return unitBids(el) ? el : null;
      }
      if (p === body || (p.classList && p.classList.contains('editor-column'))) {
        return unitBids(el) ? el : null;
      }
      el = p;
    }
    return null;
  }
  function allUnits() {
    const body = root.querySelector('.editor-body');
    if (!body) return [];
    const out = [];
    const collect = (parent) => {
      for (const child of parent.children) {
        if (child.classList && child.classList.contains('editor-column')) { collect(child); continue; }
        // 游程宿主展开为段落单元（S2）：宿主本体不是单元。
        if (child.classList && child.classList.contains('run-host')) {
          for (const p of child.children) { if (unitBids(p)) out.push(p); }
          continue;
        }
        if (unitBids(child)) out.push(child);
      }
    };
    collect(body);
    return out;
  }
  // ---------- 震动反馈（拾起/落位各一次，取消不调） ----------
  // Android 等有 navigator.vibrate 直接用；iOS Safari 无
  // vibrate，17.4 ≤ 版本 < 26.5 可借 switch 元素切换触
  // 发 Taptic（元素桥内惰性建一个常驻、视觉隐藏）；
  // iOS 27（用户设备）预期无震动，属平台限制。UA 解析
  // 失败静默。
  let hapticSwitch = null;
  function hapticTap() {
    try {
      if (navigator.vibrate) { navigator.vibrate(10); return; }
      const m = /CPU (?:iPhone )?OS (\d+)_(\d+)/.exec(navigator.userAgent || '');
      if (!m) return;
      const ver = parseFloat(m[1] + '.' + m[2]);
      if (!(ver >= 17.4 && ver < 26.5)) return;
      if (!hapticSwitch) {
        hapticSwitch = document.createElement('input');
        hapticSwitch.type = 'checkbox';
        hapticSwitch.setAttribute('switch', '');
        hapticSwitch.setAttribute('aria-hidden', 'true');
        hapticSwitch.tabIndex = -1;
        hapticSwitch.style.cssText = 'position:fixed;left:0;top:0;width:0;height:0;opacity:0;pointer-events:none;';
        document.body.appendChild(hapticSwitch);
        bridgeDisposers.push(() => { if (hapticSwitch) { hapticSwitch.remove(); hapticSwitch = null; } });
      }
      hapticSwitch.click();
    } catch (_) { /* 平台不支持时静默 */ }
  }

  let focusUnit = null;
  let drag = null;
  // focusUnit 只作「光标在本块内」判定（触屏文本块长按
  // 不武装的依据）；旧拖柄的 hover/click/scroll 刷新监听
  // 已随拖柄删除。
  root.addEventListener('focusin', (e) => {
    // .run-host 的 focusUnit 由光标段跟踪器按锚点段给出
    //（宿主本体不是段落单元）；其余沿旧口径。
    if (e.target && e.target.classList && e.target.classList.contains('run-host')) return;
    focusUnit = unitOf(e.target);
  });
  // 单元分类：MD 双态预览面（.md-hit，data-bids 单块/
  // 列表组）是文本面、按文本块分类（线 L 定因：旧口径
  // data-bids 一律组合块，桌面鼠标在预览文上拖选全篇
  // 时移动 ≥6px 即拾起首块重排——选区未成、块序已改
  // 落盘，离开重开文字错序且新会话撤销灰；与普通文本
  // 段同口径后拖选归浏览器原生选区；文本族拾起已全删
  // 见 pickupAllowed）；todo/标注/列表等含
  // 内嵌可编辑区的为组合块；blk-wrap（data-wrapbid）
  // 为原子块；单元本体即 contenteditable 文本的为文本
  // 块；其余无可编辑内容的按原子块。例外：wrap 的内层可编辑
  // 区与 wrap 同 id 时（音乐输入胶囊——输入面即块本体）
  // 按文本块分类，使「光标在本块内长按 = 文本选择」的
  // 既有守卫覆盖它；拾起/菜单的 wrap 命中不依赖本分类
  // （pickup 按 blk-wrap + data-wtype 开卡片菜单），故
  // 光标不在胶囊内时拾起、拖动、菜单与原子块完全一致。
  function unitKind(u) {
    if (u.getAttribute('data-bids')) return 'text';
    if (u.getAttribute('data-wrapbid')) {
      const inner = u.querySelector('[data-bid][contenteditable]');
      if (inner && inner.isContentEditable
        && inner.getAttribute('data-bid') === u.getAttribute('data-wrapbid')) return 'text';
      return 'atomic';
    }
    if (u.isContentEditable && u.getAttribute('data-bid')) return 'text';
    if (!u.querySelector('[data-bid]')) return 'atomic';
    return 'composite';
  }
  // 拾起资格单点（2026-12-23 用户裁定 Web 同步 iOS
  // 2026-12-22 口径）：文本族（段落/标题/引用/callout/
  // 待办/列表/列表项/MD 预览与源码态）长按恒认原生
  // 选区、不拾起不排序，接受无拖拽排序；卡块保留自身
  // 拾起拖拽，codeBlock/divider 归卡族保留，未知型
  // 保留拾起（保真删除路）。音乐输入胶囊属 musicCard
  // 卡族保留（光标在胶囊内仍走文本选择，见按压机）。
  // 判定认块型单源：data-bids（MD 预览/列表组）与
  // data-listbid（列表宿主）恒文本族；blk-wrap 恒卡族；
  // 其余认 data-btype（单元本体或内层行）。
  const TEXT_FAMILY = new Set([
    'paragraph', 'heading', 'quote', 'callout', 'todo',
    'bulleted-list', 'numbered-list', 'list-item', 'mdsrc',
  ]);
  function pickupAllowed(u) {
    if (u.getAttribute('data-bids') || u.getAttribute('data-listbid')) return false;
    if (u.getAttribute('data-wrapbid')) return true;
    const inner = u.querySelector ? u.querySelector('[data-btype]') : null;
    const btype = u.getAttribute('data-btype')
      || (inner ? inner.getAttribute('data-btype') : '');
    return !TEXT_FAMILY.has(btype);
  }
  function caretInUnit(u) {
    // 直读选区锚点 + 活动元素包含关系，不认 focusUnit 节
    // 点身份：块 DOM 在删除/重排后重挂、旧节点脱离文档，
    // 身份比对会把「光标在本块」误判为否、长按拾起抢走
    // 选词（任务33 探针⑫实证）。宿主统辖形态下活动元素
    // 是 run-host/list-wrap（包含单元），自带宿主块活动
    // 元素即单元本体。
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.anchorNode || !u.contains(sel.anchorNode)) return false;
    const ae = document.activeElement;
    return !!ae && (ae === u || ae.contains(u) || u.contains(ae));
  }

  function unitMetas() {
    let acc = 0;
    return allUnits().map((u) => {
      const bids = unitBids(u);
      const m = { u, bids, start: acc, count: bids.length, r: u.getBoundingClientRect() };
      acc += bids.length;
      return m;
    });
  }
  // 有效边距：单元自身边距与首/尾在流子元素的边距折叠
  // 穿透（祖先链无 padding/border 阻断时子边距 protrude
  // 到单元外，如音乐卡内层链接的 8px 上下边距穿透无
  // padding 的 wrap）取最大值——走查必须用有效边距，
  // 否则带卡片的单元落位会差一个穿透量。
  function inFlowEl(el) {
    const cs = getComputedStyle(el);
    return cs.display !== 'none' && cs.position !== 'absolute' && cs.position !== 'fixed' && cs.float === 'none';
  }
  function effMargin(el, top) {
    const prop = top ? 'marginTop' : 'marginBottom';
    let m = parseFloat(getComputedStyle(el)[prop]) || 0;
    let cur = el;
    while (cur) {
      const cs = getComputedStyle(cur);
      const pad = parseFloat(top ? cs.paddingTop : cs.paddingBottom) || 0;
      const bor = parseFloat(top ? cs.borderTopWidth : cs.borderBottomWidth) || 0;
      if (pad > 0 || bor > 0) break;
      const kids = cur.children;
      let child = null;
      if (top) { for (let i = 0; i < kids.length; i++) { if (inFlowEl(kids[i])) { child = kids[i]; break; } } }
      else { for (let i = kids.length - 1; i >= 0; i--) { if (inFlowEl(kids[i])) { child = kids[i]; break; } } }
      if (!child) break;
      const cm = parseFloat(getComputedStyle(child)[prop]) || 0;
      if (cm > m) m = cm;
      cur = child;
    }
    return m;
  }
  // 拾起时一次性缓存：全部单元 rect（视口坐标）、栏归
  // 属、上下有效边距、栏内容顶。拖动全程不逐帧量测单
  // 元，位置由缓存 + 累计滚动量（winDy/colDy）平移。栏
  // 内相邻间隙的成因（边距折叠 max / 边距相加 sum）逐
  // 栏以原始相邻对实测判定，落位走查据此精确复现提交
  // 后布局。
  function unitMetasExt() {
    const metas = unitMetas();
    const body = root.querySelector('.editor-body');
    const lists = new Map();
    let prev = null;
    for (const m of metas) {
      m.colEl = m.u.closest('.editor-column');
      const key = m.colEl || body;
      let list = lists.get(key);
      if (!list) {
        const kr = key.getBoundingClientRect();
        const padTop = parseFloat(getComputedStyle(key).paddingTop) || 0;
        list = { id: lists.size, el: m.colEl, colRect: kr, stackTop: kr.top + padTop, items: [] };
        lists.set(key, list);
      }
      m.list = list;
      m.mt = effMargin(m.u, true);
      m.mb = effMargin(m.u, false);
      m.leadGap = (prev && prev.list === list) ? (m.r.top - prev.r.bottom) : (m.r.top - list.stackTop);
      list.items.push(m);
      prev = m;
    }
    for (const list of lists.values()) {
      let maxScore = 0, sumScore = 0;
      for (let i = 1; i < list.items.length; i++) {
        const a = list.items[i - 1], b = list.items[i];
        const actual = b.r.top - (a.r.top + a.r.height);
        if (Math.abs(actual - Math.max(a.mb, b.mt)) <= 0.75) maxScore++;
        if (Math.abs(actual - (a.mb + b.mt)) <= 0.75) sumScore++;
      }
      list.gapMode = sumScore > maxScore ? 'sum' : 'max';
      const f = list.items[0];
      list.firstMode = !f ? 'mt' : (Math.abs(f.leadGap - f.mt) <= 0.75 ? 'mt' : (Math.abs(f.leadGap) <= 0.75 ? 'zero' : 'lead'));
    }
    return metas;
  }
  // FLIP 走查：算某栏在给定插入位下的新顶层位置（拾起
  // 时视口坐标）。items 内部排除拖块；insertPos<0 表示
  // 拖块不进本栏。相邻间隙按栏的实测边距模型计算（首
  // 元间隙按 firstMode：边距计入 / 折叠穿透为零 / 兜底
  // 用其实测 leadGap），使走查终点与提交后真实布局一致。
  function columnWalk(list, dragMeta, insertPos) {
    const items = list.items.filter((m) => m !== dragMeta);
    const order = [];
    for (let i = 0; i <= items.length; i++) {
      if (i === insertPos) order.push(dragMeta);
      if (i < items.length) order.push(items[i]);
    }
    const tops = new Map();
    let cursor = list.stackTop;
    let prev = null;
    for (const m of order) {
      let gap;
      if (!prev) gap = list.firstMode === 'zero' ? 0 : (list.firstMode === 'mt' ? m.mt : m.leadGap);
      else gap = list.gapMode === 'sum' ? (prev.mb + m.mt) : Math.max(prev.mb, m.mt);
      const top = cursor + gap;
      tops.set(m, top);
      cursor = top + m.r.height;
      prev = m;
    }
    return tops;
  }
  function metaRectNow(m) {
    const dy = drag.winDy + (m.colEl ? (drag.colDy.get(m.colEl) || 0) : 0);
    return { left: m.r.left, right: m.r.right, top: m.r.top - dy, bottom: m.r.bottom - dy, width: m.r.width, height: m.r.height };
  }
  // 落点：最近单元中点规则（与旧 dragTargetAt 同判定），
  // rect 吃缓存 + 累计滚动量。返回文档序插入下标与栏内
  // 插入位（不含拖块的该栏序）。
  function computeTarget(x, y) {
    if (!drag || !drag.metas.length) return null;
    let best = null;
    let bestDist = Infinity;
    let bestRect = null;
    for (const m of drag.metas) {
      const r = metaRectNow(m);
      const dx = x < r.left ? r.left - x : x > r.right ? x - r.right : 0;
      const dy = y < r.top ? r.top - y : y > r.bottom ? y - r.bottom : 0;
      const d = dx * dx + dy * dy;
      if (d < bestDist) { bestDist = d; best = m; bestRect = r; }
    }
    if (best === drag.meta) {
      const pos = best.list.items.indexOf(best);
      return { index: best.start, list: best.list, insertPos: pos, key: best.list.id + '|' + pos };
    }
    const before = y < bestRect.top + bestRect.height / 2;
    const items = best.list.items.filter((mm) => mm !== drag.meta);
    const refIdx = items.indexOf(best);
    const insertPos = before ? refIdx : refIdx + 1;
    return {
      index: before ? best.start : best.start + best.count,
      list: best.list,
      insertPos,
      key: best.list.id + '|' + insertPos,
    };
  }
  // 兄弟 FLIP 链：目标插入位变化时，对原栏与目标栏（同
  // 栏则一栏）走查，位移兄弟的 transform 更新为新旧顶
  // 差；过渡由 .mn-shift 类的 --motion-reorder 承担。
  function applyFlip(t) {
    const origin = drag.meta.list;
    const cols = t.list === origin ? [origin] : [origin, t.list];
    for (const col of cols) {
      const tops = columnWalk(col, drag.meta, col === t.list ? t.insertPos : -1);
      if (col === t.list) {
        drag.settleTopPickup = tops.get(drag.meta);
        drag.settleList = col;
        drag.settleLeft = col.items.length ? col.items[0].r.left : drag.meta.r.left;
      }
      for (const m of col.items) {
        if (m === drag.meta) continue;
        const dy = Math.round((tops.get(m) - m.r.top) * 10) / 10;
        if (drag.shifted.get(m) === dy) continue;
        drag.shifted.set(m, dy);
        m.u.classList.add('mn-shift');
        m.u.style.transform = dy ? 'translateY(' + dy + 'px)' : '';
      }
    }
  }
  // 边缘自动滚动（rAF 循环每帧调用）：栏判定与步进沿
  // 旧口径（独立滚动栏优先、64px 边缘带、每帧 12px），
  // 实际滚动量累积进 winDy/colDy 供缓存 rect 平移。
  function autoScrollStep(y, t) {
    const body = root.querySelector('.editor-body');
    const step = 12, edge = 64;
    if (t && t.list.el && body && body.classList.contains('is-independent-scroll')) {
      const col = t.list.el;
      if (col.scrollHeight > col.clientHeight) {
        const cr = { top: t.list.colRect.top - drag.winDy, bottom: t.list.colRect.bottom - drag.winDy };
        const before = col.scrollTop;
        if (y < cr.top + edge) col.scrollTop -= step;
        else if (y > cr.bottom - edge) col.scrollTop += step;
        const d = col.scrollTop - before;
        if (d) drag.colDy.set(col, (drag.colDy.get(col) || 0) + d);
        return !!d;
      }
    }
    const beforeY = window.scrollY;
    if (y < edge) window.scrollBy(0, -step);
    else if (y > window.innerHeight - edge) window.scrollBy(0, step);
    const dy = window.scrollY - beforeY;
    if (dy) drag.winDy += dy;
    return !!dy;
  }
  let suppressClickUntil = 0;
  // 拖动结束后的合成 click 抑制（捕获相先于既有块点击处理）：
  // 触摸长按拖完松手会再派 click，不拦会误触原子块的选中/
  // 边缘插段。
  root.addEventListener('click', (e) => {
    if (Date.now() < suppressClickUntil) {
      e.stopPropagation();
      e.preventDefault();
    }
  }, true);
  // ---------- 拾起 ----------
  // 拾起定形：视觉面驱动的动态适配（用户 2026-11-23 裁
  // 定，supersede b311293 的盒级等距内收）——用户看到
  // 的「本体」是包裹单元盒内的视觉面（图片本体、画廊
  // 格网、卡面……）：盒级四边相等 ≠ 视觉面四边相等
  // （空图片块胶囊在盒内有 36px 侧边距、画廊格网在单
  // 元内有自身内距，盒级等距时视觉面四边悬殊且左右不
  // 对称，真机复核实证）。故拾起瞬间按
  // resolveLiftSurface 解析该块视觉面：拾起框 = 视觉
  // 面四边外扩同一 LIFT_INSET、框半径 = 视觉面半径 +
  // LIFT_INSET（同心嵌套）；缩放原点/单因子 scale/抓握
  // 补偿全部以视觉面为基准（抓握点不漂移靠平移补偿解
  // 耦：补偿量 = 抓握点因面心缩放产生的位移，见
  // pickup）。拾起框由单元 ::before 按 CSS 变量几何绘
  // 制（applyLiftFrame + editor.css .mn-lifted）：::before
  // 在单元局部坐标系内、随单元 transform 同步变换，框
  // 几何以局部量逆映射表达，渲染后恰为「视觉面 ⊕ d」
  // ——与缩放钳制无关、四边恒等。单点常量，手感调整
  // 只改这里。
  const LIFT_INSET = 4;
  // 无面块拾起预览留白归一（iOS DragLift 同值同式，
  // 2026-12-09 用户真机图证待办预览贴底/顶大/右空）：
  // 有面块面内已有内距、框恒面 ⊕ LIFT_INSET；无面块
  // （文本/标题/待办/列表/分隔线/公式）面即单元盒、
  // 墨迹四边内距不对称，框按墨迹界归一到恒定留白、
  // 短行随墨收宽。半径 previewRadius 同 iOS。
  const PREVIEW_PAD_H = 12, PREVIEW_PAD_V = 10;
  const PREVIEW_RADIUS = 14;
  // 单元墨迹界（相对单元边框盒）：文本 Range 矩形并集
  // + 勾选钮/图标等非文本墨迹元素矩形；量不到回 null
  // （框回落等距外扩，确定性回落）。
  function inkRectOf(unit) {
    const ur = unit.getBoundingClientRect();
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    const eat = (r) => {
      if (!r || r.width <= 0 || r.height <= 0) return;
      x0 = Math.min(x0, r.left); y0 = Math.min(y0, r.top);
      x1 = Math.max(x1, r.right); y1 = Math.max(y1, r.bottom);
    };
    try {
      const range = document.createRange();
      range.selectNodeContents(unit);
      for (const r of range.getClientRects()) eat(r);
    } catch (e) { /* 量测失败走回落 */ }
    unit.querySelectorAll('input, svg, img').forEach((el) => {
      if (!el.closest('.card-menu-panel')) eat(el.getBoundingClientRect());
    });
    if (!isFinite(x0)) return null;
    return { x: x0 - ur.left, y: y0 - ur.top, w: x1 - x0, h: y1 - y0 };
  }
  // 墨迹界 → 框四边外扩量（正外扩/负内收进空白带，
  // 同 iOS frameInsets）：内收恒放开——旧钳制下限
  // -pad*4（横 -48）使短行右空白 225 只内收 48、
  // 框右缘距墨 177px 成椭圆长条（2026-12-10 实报）。
  // 墨迹先裁进面盒防异常界翻转，其后四边恒 pad-空白
  // 带精确值，框宽恒 = 墨宽+2*PAD_H 由构造保证。
  function frameInsetsOf(surf, ink) {
    if (!surf.faceless || !ink) return null;
    const x0 = Math.max(0, ink.x), y0 = Math.max(0, ink.y);
    const x1 = Math.min(surf.w, ink.x + ink.w);
    const y1 = Math.min(surf.h, ink.y + ink.h);
    if (x1 <= x0 || y1 <= y0) return null;
    return {
      top: Math.min(PREVIEW_PAD_V - y0, PREVIEW_PAD_V),
      left: Math.min(PREVIEW_PAD_H - x0, PREVIEW_PAD_H),
      bottom: Math.min(PREVIEW_PAD_V - (surf.h - y1), PREVIEW_PAD_V),
      right: Math.min(PREVIEW_PAD_H - (surf.w - x1), PREVIEW_PAD_H),
      ink: { x: x0, y: y0, w: x1 - x0, h: y1 - y0 },
    };
  }
  const liftScaleFor = (dim) => dim > 0
    ? Math.max((dim - 2 * LIFT_INSET) / dim, 0.9) : 1;
  // 拾起浮层菜单覆盖面：卡族拾起单元（2026-12-23
  // 文本族拾起全删后，菜单编辑+删除仅卡族；MD 预览
  // 右键删除菜单不经拾起，见 canvas contextmenu）。
  // 项构成由 Rust 按 wtype 判定，桥只报单元类型与
  // 覆盖 bid 集。键盘管文本流删除、永不删非文本块
  // （K4），卡族拾起管整块删除。
  // 视觉面解析（一条通用规则，不逐块型写死特例）：拾
  // 起瞬间定该块承载可见背景与圆角的面——
  // ① 显式标记优先：单元内 [data-liftsurface] 元素
  // （画廊格网/空态格等「整体才是面、单格不是」的复合
  // 面由渲染层标记整体；启发式按单元素取最大面积必然
  // 选错单格），多个取并集矩形、半径取首个；
  // ② 否则启发式：单元后代中带可见面（背景/背景滤镜/
  // 图片视频本体）且带圆角的块级元素，面积最大且 ≥
  // 单元 15% 者（卡片本体、图片、文件行等由此命中）；
  // 应用铬件（菜单面板）不是块的视觉面，显式排除
  // （分割线单元仅 1px 高，历史上 28px 悬停钮——已整
  // 体移除——曾被旧启发式误选为面）；
  // ③ 再否则单元自身（纯文本/待办/列表/分割线等：面
  // 即单元盒，半径取单元自身圆角，多为 0）。
  // 返回相对单元边框盒的局部几何 {x, y, w, h, hs, vs}
  // （四角半径的水平/垂直分量，% 已按面自身宽高解析
  // 为 px）。
  function resolveLiftSurface(unit) {
    const ur = unit.getBoundingClientRect();
    const parseCorners = (el, w, h) => {
      const cs = getComputedStyle(el);
      const res = (tok, base) => tok.endsWith('%')
        ? parseFloat(tok) / 100 * base : parseFloat(tok) || 0;
      const hs = [], vs = [];
      for (const c of [cs.borderTopLeftRadius, cs.borderTopRightRadius,
        cs.borderBottomRightRadius, cs.borderBottomLeftRadius]) {
        const toks = (c || '0px').trim().split(/\s+/);
        hs.push(res(toks[0], w));
        vs.push(res(toks.length > 1 ? toks[1] : toks[0], h));
      }
      return { hs, vs };
    };
    const marked = unit.querySelectorAll('[data-liftsurface]');
    if (marked.length) {
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      let first = null;
      marked.forEach((el) => {
        const r = el.getBoundingClientRect();
        if (!first) first = { el, r };
        x0 = Math.min(x0, r.left); y0 = Math.min(y0, r.top);
        x1 = Math.max(x1, r.right); y1 = Math.max(y1, r.bottom);
      });
      const cn = parseCorners(first.el, first.r.width, first.r.height);
      return { x: x0 - ur.left, y: y0 - ur.top, w: x1 - x0, h: y1 - y0, hs: cn.hs, vs: cn.vs };
    }
    let best = null, bestArea = 0;
    const uArea = ur.width * ur.height;
    const consider = (el) => {
      if (el.closest('.card-menu-panel')) return;
      const cs = getComputedStyle(el);
      if (cs.display === 'inline') return;
      const bg = cs.backgroundColor;
      const bf = (cs.backdropFilter || cs.getPropertyValue('-webkit-backdrop-filter') || '').trim();
      const hasFace = (bg && bg !== 'rgba(0, 0, 0, 0)' && bg !== 'transparent')
        || (bf !== '' && bf !== 'none')
        || el.tagName === 'IMG' || el.tagName === 'VIDEO';
      if (!hasFace) return;
      const r = el.getBoundingClientRect();
      const area = r.width * r.height;
      if (area < uArea * 0.15 || area <= bestArea) return;
      const cn = parseCorners(el, r.width, r.height);
      if (!cn.hs.some((v, i) => v > 0 || cn.vs[i] > 0)) return;
      bestArea = area;
      best = { x: r.left - ur.left, y: r.top - ur.top, w: r.width, h: r.height, hs: cn.hs, vs: cn.vs };
    };
    unit.querySelectorAll('*').forEach(consider);
    if (best) return best;
    const cn = parseCorners(unit, ur.width, ur.height);
    return { x: 0, y: 0, w: ur.width, h: ur.height, hs: cn.hs, vs: cn.vs, faceless: true };
  }
  // 拾起框落形：把「视觉面 ⊕ LIFT_INSET」换算到单元局
  // 部坐标写入 CSS 变量，.mn-lifted::before 据此绘制玻
  // 璃框。::before 随单元以 transform-origin（视觉面中
  // 心）单因子等比缩放 (sx = sy)：局部点 p 渲染为 O + s·(p−O)，
  // 要渲染框恰为视觉面 ⊕ d，局部框须按 (d/sx, d/sy)
  // 逆映射外扩；角半径同理局部取 (r + d/s)，渲染后恰
  // 为 r + d（同心嵌套）。局部原点须减单元边框宽
  // （clientLeft/Top：::before 定位相对内边距盒、局部
  // 几何相对边框盒；blk-wrap 边框恒 0、仍按通式做对）。
  // 不用 clip-path 裁剪（会裁掉框外子内容，如分割线悬
  // 停钮）、不用 overflow（边距折叠变包含、拾起瞬间单
  // 元增高的前科，见 b311293）、不另建覆盖元素（须与
  // 单元同一 transform/过渡帧且跟随落位弹簧）。
  function applyLiftFrame(unit, surf, sx, sy) {
    const d = LIFT_INSET;
    const ins = frameInsetsOf(surf, surf.faceless ? inkRectOf(unit) : null);
    const it = ins ? ins.top : d, ib = ins ? ins.bottom : d;
    const il = ins ? ins.left : d, ir = ins ? ins.right : d;
    const cl = unit.clientLeft || 0, ct = unit.clientTop || 0;
    const hs = ins
      ? surf.hs.map(() => PREVIEW_RADIUS / sx)
      : surf.hs.map((v) => v + d / sx);
    const vs = ins
      ? surf.vs.map(() => PREVIEW_RADIUS / sy)
      : surf.vs.map((v) => v + d / sy);
    const rad = hs.map((v) => v.toFixed(2) + 'px').join(' ')
      + ' / ' + vs.map((v) => v.toFixed(2) + 'px').join(' ');
    if (ins) {
      // 无面块框几何按墨迹界逆映射（fix_plain_text_
      // enter_sync）：渲染框恒墨渲染界 ⊕ PAD，局部
      // 框 = 墨界 - PAD/s、宽 = 墨宽 + 2*PAD/s。
      // 旧式 surf.w+(il+ir)/s 把盒内空白带也除以
      // s，内收放开后短行局部框宽被空白/s 吃穿
      // （337+(12-265)/0.9≈56 < 墨宽），框右缘
      // 落进墨内；空白带是局部量恒不缩放、只有
      // PAD 是渲染量须逆映射，两者不可同除。
      unit.style.setProperty('--mn-lift-x',
        (ins.ink.x - PREVIEW_PAD_H / sx - cl).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-y',
        (ins.ink.y - PREVIEW_PAD_V / sy - ct).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-w',
        (ins.ink.w + 2 * PREVIEW_PAD_H / sx).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-h',
        (ins.ink.h + 2 * PREVIEW_PAD_V / sy).toFixed(2) + 'px');
    } else {
      unit.style.setProperty('--mn-lift-x', (surf.x - il / sx - cl).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-y', (surf.y - it / sy - ct).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-w', (surf.w + (il + ir) / sx).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-h', (surf.h + (it + ib) / sy).toFixed(2) + 'px');
    }
    unit.style.setProperty('--mn-lift-r', rad);
  }
  function pickup(unit, pointerId, x, y) {
    const bids = unitBids(unit);
    if (!bids || !bids.length) return false;
    const metas = unitMetasExt();
    const meta = metas.find((m) => m.u === unit);
    if (!meta) return false;
    teardownDrag();
    drag = {
      unit, bids, pointerId, sx: x, sy: y, x, y,
      start: meta.start, count: meta.count,
      metas, meta,
      phase: 'drag', targetIndex: meta.start, target: null,
      insertKey: meta.list.id + '|' + meta.list.items.indexOf(meta),
      settleTopPickup: meta.r.top, settleList: meta.list, settleLeft: meta.r.left,
      winDy: 0, colDy: new Map(), shifted: new Map(), raf: 0,
      settleTimer: 0, returnTimer: 0,
      liftComp: { x: 0, y: 0 }, menuShown: false,
    };
    hapticTap();
    // 视觉面定形（见 LIFT_INSET 注）：解析视觉面 →
    // ::before 拾起框（视觉面 ⊕ LIFT_INSET、半径同心）
    // + 以视觉面中心为原点的单因子等比 scale（双轴取
    // 小者——双轴异因子时矮块纵轴恒钳 0.9、横轴约
    // 0.98，字形相对压扁约 8%，任务31 iOS 同病同修）；
    // 抓握点（钳制在单元盒内）因面心缩放产生的位移由
    // liftComp 平移补偿——translate 与 transform 同弹
    // 簧同帧推进，补偿量随缩放进度成比例，抓握点全程
    // 不漂移（位移公式 (g−c)·(1−s)，c 为视觉面中心）。
    const surf = resolveLiftSurface(unit);
    const gw = meta.r.width, gh = meta.r.height;
    const ls = Math.min(liftScaleFor(surf.w), liftScaleFor(surf.h));
    const lsx = ls, lsy = ls;
    const scx = surf.x + surf.w / 2, scy = surf.y + surf.h / 2;
    const gx = Math.min(Math.max(x - meta.r.left, 0), gw);
    const gy = Math.min(Math.max(y - meta.r.top, 0), gh);
    const compX = (gx - scx) * (1 - lsx);
    const compY = (gy - scy) * (1 - lsy);
    drag.liftComp = { x: compX, y: compY };
    applyLiftFrame(unit, surf, lsx, lsy);
    unit.style.transformOrigin = scx + 'px ' + scy + 'px';
    unit.classList.add('mn-lifted');
    unit.style.transition = 'translate var(--motion-pop) var(--motion-spring), transform var(--motion-pop) var(--motion-spring)';
    unit.style.translate = compX + 'px ' + compY + 'px';
    unit.style.transform = 'scale(' + lsx + ', ' + lsy + ')';
    // 拾起浮层菜单：卡族单元拾起即贴块弹出（编辑+删除，
    // 项构成 Rust 按 wtype 判）；手指转入拖动（位移
    // >10px）由 dragMove 收起，原地松手留存待点选。
    // wtype 取值：blk-wrap 自带 data-wtype；codeBlock
    // 段 data-btype（段本体或内层 ed-line）。
    const innerType = unit.querySelector ? unit.querySelector('[data-btype]') : null;
    const wtype0 = unit.getAttribute('data-wtype')
      || unit.getAttribute('data-btype')
      || (innerType ? innerType.getAttribute('data-btype') : '')
      || (unit.classList.contains('md-hit') ? 'md' : '')
      || (unit.classList.contains('list-wrap') ? 'list' : '')
      || 'block';
    drag.menuShown = true;
    dioxus.send(JSON.stringify({ op: 'cardMenu', id: bids[0], ids: bids, wtype: wtype0, anchor: 'card', rect: [meta.r.left, meta.r.top, meta.r.width, meta.r.height] }));
    document.body.classList.add('mn-drag-active');
    dioxus.send(JSON.stringify({ op: 'drag', note: 'pickup' }));
    window.addEventListener('pointermove', dragMove, true);
    window.addEventListener('pointerup', dragUp, true);
    window.addEventListener('pointercancel', dragCancelEv, true);
    window.addEventListener('keydown', dragEsc, true);
    window.addEventListener('blur', dragBlur);
    drag.raf = requestAnimationFrame(dragFrame);
    return true;
  }
  function dragMove(e) {
    if (!drag || e.pointerId !== drag.pointerId || drag.phase !== 'drag') return;
    drag.x = e.clientX; drag.y = e.clientY;
    // 手指转入拖动：拾起时弹出的卡片菜单自动收起，排序
    // 照常（卡片交互专项；阈值与触屏按压取消同量级）。
    if (drag.menuShown
      && (Math.abs(drag.x - drag.sx) > 10 || Math.abs(drag.y - drag.sy) > 10)) {
      drag.menuShown = false;
      // 菜单淡出 150ms（任务34 参数表）：先挂淡出类、
      // 延时发 hide 摘 DOM，不瞬消。
      const panel = document.querySelector('.card-menu-panel');
      if (panel) panel.classList.add('mn-menu-fading');
      setTimeout(() => dioxus.send(JSON.stringify({ op: 'cardMenuHide' })), 150);
    }
    e.preventDefault();
  }
  // 单一 rAF 循环：落点（先按当前滚动算、滚动后同帧重
  // 算）→ FLIP 链 → 浮块跟指（translate 属性，无过渡、
  // 逐帧精确；transform 的 scale 弹簧只在拾起/落位动）。
  function stepDrag() {
    let t = computeTarget(drag.x, drag.y);
    if (autoScrollStep(drag.y, t)) {
      const t2 = computeTarget(drag.x, drag.y);
      if (t2) t = t2;
    }
    if (!t) return;
    drag.targetIndex = t.index;
    drag.target = t;
    if (t.key !== drag.insertKey) {
      drag.insertKey = t.key;
      applyFlip(t);
      // 落点跨位触感刻度（任务34 参数表 selection tick；
      // 让位空档即指示、不另加指示线）。
      hapticTap();
    }
    // 跟随 = 拾起补偿（恒定）+ 指针位移：缩放归中心、跟
    // 随归平移，两者解耦（卡片交互专项，见 pickup）。
    drag.unit.style.translate = (drag.liftComp.x + drag.x - drag.sx) + 'px ' + (drag.liftComp.y + drag.y - drag.sy) + 'px';
  }
  function dragFrame() {
    if (!drag || drag.phase !== 'drag') return;
    stepDrag();
    drag.raf = requestAnimationFrame(dragFrame);
  }
  // ---------- 落位（提交） ----------
  function dragUp(e) {
    if (!drag || e.pointerId !== drag.pointerId) return;
    if (drag.phase === 'drag') settleDrag();
  }
  function settleDrag() {
    const d = drag;
    d.phase = 'settle';
    // 尾随 click 在 pointerup 后立即派发，抑制窗口须此刻
    // 武装；等落位完成（220ms 后）再武装会漏掉它，图片
    // 块会被误开图。
    suppressClickUntil = Date.now() + 400;
    cancelAnimationFrame(d.raf);
    window.removeEventListener('pointermove', dragMove, true);
    const originDy = d.meta.colEl ? (d.colDy.get(d.meta.colEl) || 0) : 0;
    const settleDy = d.settleList.el ? (d.colDy.get(d.settleList.el) || 0) : 0;
    const layoutTop = d.meta.r.top - d.winDy - originDy;
    const desiredTop = d.settleTopPickup - d.winDy - settleDy;
    d.settleDesiredTop = desiredTop;
    const fx = d.settleLeft - d.meta.r.left;
    const fy = desiredTop - layoutTop;
    // 落位/取消同弹簧回落（任务34：response .26/damping
    // .82 以 260ms 弹簧令牌等效，取消不瞬跳）。
    d.unit.style.transition = 'translate 260ms var(--motion-spring), transform 260ms var(--motion-spring)';
    d.unit.style.translate = fx + 'px ' + fy + 'px';
    d.unit.style.transform = 'scale(1)';
    d.unit.addEventListener('transitionend', onSettleEnd);
    d.settleTimer = setTimeout(() => settleFallback(0), 340);
  }
  function onSettleEnd(e) {
    if (e.propertyName !== 'translate' && e.propertyName !== 'transform') return;
    finishCommit();
  }
  // 兜底：transitionend 未达时不硬提交——先量浮块是否已
  // 收敛到目标位（帧钟慢于墙钟的环境里过渡会晚于定时
  // 器），未收敛则续等，收敛或续等超限才提交。
  function settleFallback(n) {
    const d = drag;
    if (!d || d.phase !== 'settle') return;
    const r = d.unit.getBoundingClientRect();
    if (Math.abs(r.top - d.settleDesiredTop) <= 1 || n >= 5) { finishCommit(); return; }
    d.settleTimer = setTimeout(() => settleFallback(n + 1), 120);
  }
  function finishCommit() {
    const d = drag;
    if (!d || d.phase !== 'settle') return;
    d.phase = 'done';
    clearTimeout(d.settleTimer);
    d.unit.removeEventListener('transitionend', onSettleEnd);
    removeDragListeners();
    // 下标未变不发（目标仍在自身跨度内即原地落位）。
    if (d.targetIndex < d.start || d.targetIndex > d.start + d.count) {
      dioxus.send(JSON.stringify({ op: 'moveBlock', ids: d.bids, to: d.targetIndex, sync: collectSync() }));
    }
    dioxus.send(JSON.stringify({ op: 'drag', note: 'drop' }));
    hapticTap();
    teardownDragVisual();
    drag = null;
  }
  // ---------- 取消（复位，不发 moveBlock） ----------
  function dragCancelEv() { cancelDrag(); }
  function dragBlur() { cancelDrag(); }
  function dragEsc(e) { if (e.key === 'Escape') cancelDrag(); }
  function cancelDrag() {
    const d = drag;
    if (!d || (d.phase !== 'drag' && d.phase !== 'settle')) return;
    d.phase = 'return';
    if (d.menuShown) {
      d.menuShown = false;
      dioxus.send(JSON.stringify({ op: 'cardMenuHide' }));
    }
    cancelAnimationFrame(d.raf);
    clearTimeout(d.settleTimer);
    d.unit.removeEventListener('transitionend', onSettleEnd);
    window.removeEventListener('pointermove', dragMove, true);
    d.unit.style.transition = 'translate 260ms var(--motion-spring), transform 260ms var(--motion-spring)';
    d.unit.style.translate = '0px 0px';
    d.unit.style.transform = 'scale(1)';
    for (const [m] of d.shifted) { m.u.style.transform = ''; }
    dioxus.send(JSON.stringify({ op: 'drag', note: 'cancel' }));
    suppressClickUntil = Date.now() + 400;
    d.unit.addEventListener('transitionend', onReturnEnd);
    d.returnTimer = setTimeout(finishCancel, 340);
  }
  function onReturnEnd(e) {
    if (e.propertyName !== 'translate' && e.propertyName !== 'transform') return;
    finishCancel();
  }
  function finishCancel() {
    const d = drag;
    if (!d || d.phase !== 'return') return;
    d.phase = 'done';
    clearTimeout(d.returnTimer);
    d.unit.removeEventListener('transitionend', onReturnEnd);
    removeDragListeners();
    teardownDragVisual();
    drag = null;
  }
  function removeDragListeners() {
    window.removeEventListener('pointermove', dragMove, true);
    window.removeEventListener('pointerup', dragUp, true);
    window.removeEventListener('pointercancel', dragCancelEv, true);
    window.removeEventListener('keydown', dragEsc, true);
    window.removeEventListener('blur', dragBlur);
  }
  function teardownDragVisual() {
    const d = drag;
    if (!d) return;
    d.unit.style.transition = 'none';
    d.unit.style.transform = '';
    d.unit.style.translate = '';
    d.unit.style.transformOrigin = '';
    d.unit.style.removeProperty('--mn-lift-x');
    d.unit.style.removeProperty('--mn-lift-y');
    d.unit.style.removeProperty('--mn-lift-w');
    d.unit.style.removeProperty('--mn-lift-h');
    d.unit.style.removeProperty('--mn-lift-r');
    d.unit.style.transition = '';
    d.unit.classList.remove('mn-lifted');
    for (const [m] of d.shifted) {
      m.u.style.transform = '';
      m.u.classList.remove('mn-shift');
    }
    document.body.classList.remove('mn-drag-active');
  }
  function teardownDrag() {
    if (!drag) return;
    cancelAnimationFrame(drag.raf);
    clearTimeout(drag.settleTimer);
    clearTimeout(drag.returnTimer);
    drag.unit.removeEventListener('transitionend', onSettleEnd);
    drag.unit.removeEventListener('transitionend', onReturnEnd);
    removeDragListeners();
    teardownDragVisual();
    drag = null;
  }
  bridgeDisposers.push(() => { teardownDrag(); clearPress(); });
  // ---------- 按压状态机（起拖手势） ----------
  let press = null;
  function clearPress() {
    if (!press) return;
    if (press.timer) clearTimeout(press.timer);
    if (press.noSelectEl) press.noSelectEl.style.userSelect = '';
    // 武装呈现收口（tune_longpress_feel）：拾起/取
    // 消/松手诸路同经本点摘 .mn-pressing；拾起路由
    // 在 clearPress 之后另挂 .mn-lifted 接棒呈现。
    press.unit.classList.remove('mn-pressing');
    press.unit.style.removeProperty('--mn-press-dur');
    press = null;
  }
  // 武装呈现挂载：充能时长 = 本次武装规格（触摸
  // 480 / 桌面 codeBlock·胶囊 hold 280），editor.css .mn-pressing
  // 消费 --mn-press-dur 与 --press-p。
  function armPressVisual(unit, ms) {
    unit.style.setProperty('--mn-press-dur', ms + 'ms');
    unit.classList.add('mn-pressing');
  }
  // 按压机决策回传（红线第 9 条）：武装/移动取消/
  // 系统取消经 drag op 逐事件记行（dispatch.rs 收
  // 口记 drag 行），与 pickup/drop/cancel 同通道；
  // 不走 mnNote——其同代去重口径会吞重复决策。
  function pressNote(note) {
    dioxus.send(JSON.stringify({ op: 'drag', note }));
  }
  // 选区模式判据（fix_web_selection_longpress_conflict，
  // 用户 2026-12-22 真机报全选/拖动选择与长按偶尔冲突）：
  // 非折叠选区与被按单元相交 = 用户已在选区流程（全选、
  // 拖选成选、长按选词后调整），本次按压归选区（系统
  // 菜单/手柄），长按拾起不得武装。旧仲裁只在按下瞬间
  // 按「光标是否在本块」快照判定：全选锚点在首块、长按
  // 后段块时 caretInUnit 为否 → 武装 + user-select:none
  // （可塌缩既有选区）→ 480ms 拾起销毁选区；拖选成选
  // 发生在武装窗内时选区形成无人取消按压、计时到期无
  // 复检照样拾起——冲突随锚点位置与成选时序偶发。根治
  // 为连续仲裁同判据三点：按下否决、武装窗内选区形成
  // 取消、计时到期复检；选区不与被按单元相交（他处选
  // 文、按卡片拾起）不干预。
  function selectionIntersectsUnit(u) {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return false;
    try { return sel.getRangeAt(0).intersectsNode(u); }
    catch (_) { return false; }
  }
  onGlobal(document, 'selectionchange', () => {
    if (!press) return;
    if (selectionIntersectsUnit(press.unit)) {
      pressNote('press cancel selection');
      mnNote('drag veto: selection formed during press src=editor-js-bridge');
      clearPress();
    }
  });
  root.addEventListener('pointerdown', (e) => {
    // 卡片编辑态退出（卡片交互专项）：点编辑卡之外的区
    // 域即退出编辑态（点菜单面板本身不退——点「编辑」进
    // 入另一卡由菜单处理覆盖同一信号；点编辑卡自身不
    // 退）。卡自身的会话层（图文底表——从该卡打开、关
    // 后应回到该卡的编辑会话）不算卡外。与按压状态机
    // 相互独立，先于其判定。
    const edEl = root.querySelector('.blk-wrap.card-editing');
    if (edEl && e.target && !edEl.contains(e.target)
      && !(e.target.closest && e.target.closest('.card-menu-panel, .image-text-sheet, .image-text-sheet-backdrop'))) {
      dioxus.send(JSON.stringify({ op: 'cardEditExit' }));
    }
    clearPress();
    if (drag || composing || e.isPrimary === false) return;
    if (e.pointerType === 'mouse' && e.button !== 0) return;
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('button, input, textarea, select, label, .todo-checkbox')) return;
    const u = unitOf(t);
    if (!u) return;
    // 文本族不武装：长按/拖选恒归原生选区（pickupAllowed
    // 单点），不挂 user-select:none、不出按压呈现。
    if (!pickupAllowed(u)) {
      mnNote('drag veto: text-family pickup retired (' + e.pointerType + ') src=editor-js-bridge');
      return;
    }
    const kind = unitKind(u);
    if (selectionIntersectsUnit(u)) {
      mnNote('drag veto: selection active on unit (' + e.pointerType + ') src=editor-js-bridge');
      return;
    }
    if (e.pointerType === 'mouse') {
      press = { unit: u, pointerId: e.pointerId, x: e.clientX, y: e.clientY, type: 'mouse', kind, timer: 0 };
      if (kind === 'text') {
        armPressVisual(u, 280);
        pressNote('press arm mouse');
        // codeBlock/胶囊静止 hold 280ms 拾起；与本块相交的非
        // 折叠选区在场则归选区模式不武装（见选区模式
        // 判据注），到期复检同判据。
        press.timer = setTimeout(() => {
          const p = press;
          clearPress();
          if (!p || composing) return;
          // 到期复检（连续仲裁第三点）：武装窗内成选且
          // selectionchange 被引擎合并/延迟时在此兜住，
          // 不再清选区强行拾起。
          if (selectionIntersectsUnit(p.unit)) {
            pressNote('press cancel selection');
            mnNote('drag veto: selection at pickup deadline (mouse) src=editor-js-bridge');
            return;
          }
          pickup(p.unit, p.pointerId, p.x, p.y);
        }, 280);
      }
    } else {
      // touch / pen 长按 480ms：codeBlock/胶囊光标在本块内不武
      // 装（选词接管）；光标不在本块时按下即给该单元临
      // 时 user-select:none，防系统选区抢跑（仅本次按压，
      // 双击选词不受影响）。
      if (kind === 'text' && caretInUnit(u)) {
        mnNote('drag veto: caret in text unit (touch) src=editor-js-bridge');
        return;
      }
      press = { unit: u, pointerId: e.pointerId, x: e.clientX, y: e.clientY, type: 'touch', kind, timer: 0 };
      if (kind === 'text') { u.style.userSelect = 'none'; press.noSelectEl = u; }
      armPressVisual(u, 480);
      pressNote('press arm touch');
      press.timer = setTimeout(() => {
        const p = press;
        clearPress();
        if (!p || composing) return;
        if (selectionIntersectsUnit(p.unit)) {
          pressNote('press cancel selection');
          mnNote('drag veto: selection at pickup deadline (touch) src=editor-js-bridge');
          return;
        }
        pickup(p.unit, p.pointerId, p.x, p.y);
      }, 480);
    }
  });
  root.addEventListener('pointermove', (e) => {
    if (!press || e.pointerId !== press.pointerId) return;
    const dx = e.clientX - press.x, dy = e.clientY - press.y;
    const d2 = dx * dx + dy * dy;
    if (press.type === 'touch') {
      if (d2 > 100) { pressNote('press cancel move'); clearPress(); }
      return;
    }
    // 桌面：原子/组合块移动 ≥6px 即拾起；codeBlock/胶囊 hold 中
    // 移动 >6px = 选词，本次按下永久放弃（不再武装，待
    // 下次 pointerdown）。
    if (press.kind === 'text') {
      if (d2 > 36) {
        mnNote('drag veto: text press moved >6px (selection) src=editor-js-bridge');
        pressNote('press cancel move');
        clearPress();
      }
    } else if (d2 >= 36) {
      const p = press;
      clearPress();
      if (pickup(p.unit, p.pointerId, p.x, p.y) && drag) {
        drag.x = e.clientX; drag.y = e.clientY;
      }
    }
  });
  root.addEventListener('pointerup', clearPress);
  // 手势被滚动接管/系统打断时同步清画布点按记录，不留陈
  // 旧 canvasTap 给后续 pointerup 误用（位移判据为第二道）。
  root.addEventListener('pointercancel', (e) => { canvasTap = null; canvasEcho = null; if (press) pressNote('press cancel sys'); clearPress(); });
  // 触摸拖动期间禁滚（非被动 touchmove 的 preventDefault 是
  // 指针事件下唯一可靠的止滚手段）。
  root.addEventListener('touchmove', (e) => {
    if (drag) e.preventDefault();
  }, { passive: false });
  // 原生拖拽拦截：press 武装或拖动中时，图片/链接的浏
  // 览器原生拖拽会以 pointercancel 抢走手势，编辑区内一
  // 律拦下；无 press 的场合（如已成形的选区被直接拖动）
  // 不拦，保留原生文本拖放。外部文件拖入走 dragover/
  // drop，不受 dragstart 拦截影响。
  root.addEventListener('dragstart', (e) => {
    if ((drag || press) && e.target && e.target.closest && e.target.closest('.editor-body')) e.preventDefault();
  });

  // 斜杠面板跟随重锚（原版面板在场期间的全局监听同构）：面
  // 板（含链接表单，同 id）在场时，滚动（capture 阶段——独
  // 立双栏的栏内容器滚动不冒泡到 window，旧 S3 只认 window
  // 滚动、栏内滚动实测脱节 gap 210）、窗口与 visualViewport
  // 的 scroll/resize、document selectionchange 都经 rAF 节流
  // 重算锚点，发 slashPos 只更新坐标。守卫（S6 根治点）：当
  // 前选区必须仍在调用块内才重锚——选区已离开（焦点落链接
  // 表单 input）时锚点保持不动，失焦后的滚动不得再改写
  // 表单锚点。坐标未变不发（Diag 只记真实更新）。
  let slashFollowBid = null;
  let slashFollowRaf = 0;
  let slashFollowLast = null;
  function requestSlashFollow() {
    if (slashFollowRaf) return;
    slashFollowRaf = requestAnimationFrame(() => {
      slashFollowRaf = 0;
      if (!slashFollowBid || !document.getElementById('slash-panel')) return;
      const el = root.querySelector('[data-bid="' + slashFollowBid + '"]');
      if (!el) return;
      const sel = window.getSelection();
      if (!sel || !sel.rangeCount || !sel.focusNode || !el.contains(sel.focusNode)) return;
      const a = slashCaretAnchor(el);
      if (slashFollowLast
        && Math.abs(a.x - slashFollowLast.x) < 0.5
        && Math.abs(a.y - slashFollowLast.y) < 0.5
        && Math.abs(a.b - slashFollowLast.b) < 0.5) return;
      slashFollowLast = a;
      dioxus.send(JSON.stringify({ op: 'slashPos', id: slashFollowBid, x: a.x, y: a.y, b: a.b }));
    });
  }
  onGlobal(document, 'scroll', requestSlashFollow, true);
  onGlobal(window, 'resize', requestSlashFollow);
  onGlobal(document, 'selectionchange', requestSlashFollow);
  if (window.visualViewport) {
    onGlobal(window.visualViewport, 'scroll', requestSlashFollow);
    onGlobal(window.visualViewport, 'resize', requestSlashFollow);
  }
  bridgeDisposers.push(() => {
    if (slashFollowRaf) cancelAnimationFrame(slashFollowRaf);
    slashFollowRaf = 0;
  });

  window.__mnSyncAll = () => collectSync();
  window.__mnStripSlash = (bid) => {
    resetComposing('slash-apply-strip', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    stripSlash(el);
    // D-11：除剥离后 HTML 外带回令牌起点 pos（点击路径的
    // 转换落点用）；只用副作用的调用方（链接提交）忽略
    // 返回值，形状变更无碍。
    return JSON.stringify({ html: el.innerHTML, pos: el.__mnStrip ? (el.__mnStrip.srcPos ?? el.__mnStrip.pos) : 0, vpos: el.__mnStrip ? el.__mnStrip.pos : 0, comp: el.__mnStrip && el.__mnStrip.compTail > 0 ? 1 : 0 });
  };
  // 斜杠面板滚动跟随（滚动审计 S3）：返回光标当前视口 rect。
  // 与 slashPos 跟随同守卫：选区不在调用块内返回 null（消费
  // 端跳过），绝不用块 rect 兜底改写锚点（S6 根治点）；量测
  // 走统一 helper slashCaretAnchor。
  window.__mnSlashAnchor = (bid) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return null;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.focusNode || !el.contains(sel.focusNode)) return null;
    slashFollowBid = bid;
    const a = slashCaretAnchor(el);
    slashFollowLast = a;
    return a;
  };
  return null;

};
