# W1 Web 编辑会话状态机（2026-12-07）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-07
> 结论状态：现行

## 1. 原意图与消费方（通读结论）

编辑会话状态散在三处：Rust signal（`md_edit` 双态单槽、
`active_edit`、`panel`、邮箱 `focus_req/dom_set`，定义于
`editor/hooks/`）、JS 桥内状态（`composing/composingBid`
组字、`caretBid/savedRange/mdBarShown` 镜像）、决策判定
（AL-5 提交三层、斜杠套用三路、`INLINE_ACTS` 双份字面量）。
卡块状态（`card_edit/card_menu/card_caret`）为只读输入，
冻结零触碰。

## 2. 落码

- **判定单源** `editor/session.rs`：`MdExit` 转移表
  （KeepSame/KeepPanel/Commit，AL-5 裁定逐字）、
  `SlashRoute` 分类、`INLINE_ACTS` 单源。纯判定层，
  signal 与副作用留原写点，Diag 决策行不变。
  `commit_md_on_focus_transfer` 改调转移表执行。
- **INLINE_ACTS 双份清零**：Rust 点击路消费 session 表；
  JS 键盘路经 bridge_wire 注入 `window.__mnInlineActs`
  消费，JS 字面量表删除。verify_rustweb §68 改判单源锁。
- **editor.js 拆分**（3,742 行 → 六文件，单文件 ≤821 行）：
  core 463 / selection 301 / md-session 756 / canvas 821 /
  apply 584 / drag 817（卡块拾起面原样搬运）。
  `concat!+include_str!` 按序拼接，拆分时与原文件
  cmp 逐字节一致；后续 link/选区修复在此基础上增量。
  门禁面同步：verify_rustweb 拼接读、diag_coverage
  manifest 认领六文件+session.rs、iOS 静态门 WEBJS
  拼接、run_scenarios 切片路径改目录。

## 3. 特征余红四项定账

- **mdsrc 跳焦 / AL-4**：已根治（e478529 智能前缀收口），
  本批复跑 `probe_char_md_transitions` ALL PASS，销账。
- **link 落点错段**：根治。`__mnApplyLink` 在 savedRange
  失效时按 strip 令牌坐标显式落点（空宿段 range 直落
  元素内），不再落前段；探针断言同步双态预览形态
  （链接落宿段后转 `.md-hit`，验渲染文+href）。
  `probe_char_slash_items` ALL PASS。
- **跨渲染块复制丢标题**：复制面根治——`spanParts`
  并入端点间 `.md-hit` 预览渲染文，与模型删除面
  对称。余 1 红（原生 Selection `toString()` 跨宿主
  剪预览块）已于 2026-12-08 根治销账：实证 toString
  无用户消费方、唯一可达剪损面为 dragstart 数据，
  已以 `spanDragData` 覆写全量，探针改判锁复制/拖放
  两路全量，见 `fix_selection_serialization_20261208.md`。

## 4. 验证账

- 探针（本地 dist 实跑）：transitions / slash_items /
  blur_commit / bistate ALL PASS；selection_span 当时余
  1 红，后已根治全绿（见上条销账）。
- verify_rustweb ALL PASS；cargo test --workspace 与
  verify_docs 见合流账。
- 组字维持 JS 单所有者（`resetComposing` 单点、回车
  三断点修复语义未动）；CDP 真组字链由 blur_commit
  探针覆盖。

## 5. 遗留

- 斜杠键盘/点击执行体合并（键盘改发 slashApply 全
  act）列第二阶段，须先锁行内选区路。
- 浮层关闭机四份同构、邮箱通道队列化未动（判定层
  已单源，执行层渐进）。
- 原生选区序列化剪预览块已根治销账（见 §3）。
