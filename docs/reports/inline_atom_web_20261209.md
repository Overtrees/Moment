# 行内原子一期 Web 路（引用+callout，2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/inline_atom_expand_core_20261212.md 取代

背景：用户批准行内原子一期，Web 止损门补跑过门
11/11（docs/atom-gate-web-report 22774b7f）。引用+
callout 先行，代码/标题/表格不做；卡块冻结零触碰；
core 路并行，本路不改 core，节点 JSON 沿用既有不
透明原子形状（行内带 type=quote/callout 子节点、
id、children=[文本]、callout 带 calloutType）。

**覆盖前提（旧端认账）**：原子落盘后，旧端须
≥0.9.133-fix（iOS）/第五合流生产戳起（Web）才以
不透明占位保真；更旧版本（≤0.9.132）读含原子文档
仍按任务 30 损毁（iOS 编辑该段连文本删）。数据同
步到未升级设备并被编辑的损毁面与任务 30 相同。

## 落点规则

- 段内已有他文时 `/quote`、`/callout` 在令牌位插入
  行内原子与文本同行混排（普通段落与列表项宿主）；
  种子文引用「引用文字」（新键 editor.quote_seed，
  五语言）/ callout 沿 editor.callout_seed，
  calloutType 默认 note，光标落原子后。
- 空段/纯令牌段仍走既有块级 MD 双态（整段引用块
  级、短引混排走原子，评估 §6）；MD 源码段内换项
  仍 strip-then-wrap，不嵌原子腐蚀源码。
- 含原子段恒为混排段：MD 分类消费方（渲染
  para_kinds、只读预览、trail 判定）经
  blocks::has_inline_atom 门控，plain 形似骨架也不
  进 MD 预览；智能前缀/脱骨架同门，防压平原子。
  显式斜杠转其他块级项（标题等）仍整段转换、原子
  文本保、节点身份不保（与链接等行内节点同口径）。

## 面与交互

- 原子面：inline-block + contenteditable=false，
  MdFace 令牌（--md-face-bg/border/filter/inline-
  radius、--md-callout-*-bg/icon）；引用玻璃面+引
  号标，callout 变体底+图标字标；超宽封顶容器、
  面内自折、基线对齐。编辑面类名桥装饰
  （apply.js decorateAtoms 按 data-mn-atom 派生，
  MutationObserver 守新挂载），只读面
  blocks::atom_face_class 出同名类，单口径。
- 光标：rangePoint 落点钳原子近侧元素边界（不进
  ce=false 内部打字）；方向键跨原子、单击整选、
  退格整删、选区跨原子走原生选区。
- 子编辑：双击原子开浮层改子文本，Enter/失焦提
  交、Esc 取消；atomEdit op 只换 children 文本，
  type/id/calloutType 全保，空文本删原子。
  callout 变体切换一期不做（默认 note，存量变体
  呈现/保真照常）。
- 保存回收：既有 editor_html_to_inlines 不透明原
  子还原（任务 32），插入/编辑后 dom_set 回写涂
  装面。Diag：inline atom insert/edit 决策行。
- 导出同步：HTML 导出 quote/callout 原子出
  span.mn-atom-* 面（快照路活样式、兜底路
  inlines_to_html_atoms + EXPORT_FALLBACK_CSS 同
  值）；MD 导出仍 core 压平保字序，扩展语法归
  core 路、本路未自创。

## 验证

- Rust 行为测 2/2：ops inline_atom_insert_mixed_
  and_guards（混排形状/光标/空段·MD 源码段·非一期
  act 负对照/既有原子不拆）、export inline_atom_
  export_face（面 span/变体回落/纯文本负对照）。
  cargo test -p moment-web inline_atom 通过
  （159 filtered）。
- 生产构建 build.sh exit 0：dist 7.3M，主 wasm
  4,597,425 B（基线 main 4,580,432 B，+16,993 B；
  wasm 预算已按实测续更，合流后按合流构建再续）。
- 桥 JS 拼接语法 node --check 过；探针脚本语法过。
- verify_rustweb 新增 §96 静态锁（core 路 §95 已
  占，顺延）；全量 verify_rustweb ALL PASS（223 ✓，
  含 wasm 预算按实测 4,597,425+3,000 续更、字重普
  查登记、l1_manifest 探针入册 nightly 档）。
- 真浏览器全链探针 tests/probe_inline_atom_web.mjs
  首跑 13/13 ALL PASS（headless Chromium，
  ?backend=idb 面）：段中 /quote 落原子同行面
  （mn-atom-quote/ce=false/sameLine）、落盘 children
  三段逐段恒等、原子后键入 X 入相邻文本、ArrowLeft
  跨原子键入 Y 落原子前、Shift+Home 选区跨原子、
  单击整选、退格整删、段尾 /callout 落 note 面、
  双击子编辑改「标注新词」落盘保 calloutType、
  重开面在、导出 MD 55B/HTML 163,065B 含原子面、
  空段 /quote 负对照零原子走 MD 双态。
- 与 core 路（1e42e6ce）接口对齐登记：MD 扩展语
  法 [[moment-quote:…]]/[[moment-callout:variant:…]]
  与 HTML mn-atom-inline 面归 core；本路导出包装
  mn-atom-* 与 core 合流时以 core 面为准收口，摘要
  首子递归/标签下钻 core 已做、本路未重复。

## 未验/遗留

- 默认 SQLite 后端面未单独跑（探针 ?backend=idb
  面，与止损门同口径；编辑保存逻辑同路）。
- 组字邻接原子、触摸长按拾起含原子段、双栏/多设
  备矩阵未验；真机终判未报。
- 摘要/标签首子取材不含原子文本：既有降级不变
  （止损门复跑 §4），一期未下钻。
- MD 导出扩展语法、core 校验白名单归 core 路；
  iOS 落点归 iOS 路，设备面首验待真实原子文档。
