# 混排扩大根治 F3：Web 物化对齐（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-expand-f3`，基线 `fix/ios-mix-head-bold` 6ddb3a79，不合 main。只动 Web 面（ops.rs/dispatch.rs），卡块冻结未碰，表格维持块级。

## 机制（materialize_mix_inlines 重写为逐行判定单机制）

旧实现 `plain_all` 门分叉两路（全纯文本段逐行升格 / 含原子标记段只物化文本节点标记），审计六项分叉全源于此。F3 删双路，统一行切分（文本节点按 \n 切片段保模板标记、link/原子为不透明片段）逐行判：

1. **plain_all 门分叉根治**：纯无标记文本行骨架升格（heading/quote/callout 组/单行围栏/todo/bullet/number/divider/单行 $$）；含既有原子/标记/link 的行豁免升格（原子面不拆），片段内字面标记照常物化且继承原节点标记全集叠加（bold/italic/code/strikethrough/underline，旧 !plain 分支全丢、plain_all 不查 underline 升格路丢下划线）；link 内字面递归物化、链接壳与 url 保留（旧不物化）。含原子/标记段的其余骨架行逐行升格，与 iOS 逐行升格同账。附带修 callout 组头行尾随正文被丢弃（`> [!NOTE] 头行文` 正文保真）。
2. **否决逐行**（iOS F2 同口径）：表格行、多行/未闭合代码围栏组逐字保留（含组内 `**` 字面不物化不残留半截），余行照常物化；旧 plain 分支整段回 None、!plain 分支围栏内照常物化，两分叉同除。
3. **tok 全程偏移映射**：逐单位累计旧→新偏移（组/片段/不透明节点/换行全计），此前行物化位移全计入；旧 !plain 分支只按所在行断点平移、落点偏后。组首落原子前、组内余位落原子后、原子内落点整归原子后（与 split_inlines_at 同口径）。
4. **forge 丢原子守卫**：`insert_inline_atom` codeBlock 多行分流——纯代码文本多行（无原子/无可物化形态）维持围栏 forge（w3 锁），含原子或可物化混排形态物化后落代码原子；`op_md_apply`/divider 即时渲染/formula $$ 骨架三处压平路加含原子段否决 Diag（`md forge veto atom segment` 等）零改动，禁 plain_text 拼接压平销毁原子。
5. **highlight 字段评估：本批不落地字段，做字面守卫 + 登记**（见下）。
6. **手打定界符提交边界物化**：`blurBlock` 失焦提交（清 active_edit、模型已 inputSync 同步）时含原子段物化字面 MD 转真混排（`materialize_atom_segment_on_blur`），编辑涂装/只读/导出三面同账；纯文本段维持 MD 双态字面不动，表格/围栏行逐行否决保字面。链接表单 blur 不触发（仍在编辑）。

## highlight Node 字段完整落地清单（登记，未落地）

现行存储口径是字面 `==重点==`（inline_html.rs 明文「与原版一致」），涂装/只读/导出经 `split_highlight` 同源双读；export_md 已认 JSON `highlight:true`（原版字段），但 core Node 无此字段、反序列化即丢——存量原版数据经 Web 往返丢高亮标记是既有缺口。加 `highlight: Option<bool>` 完整落地须同批改全消费面，缺一即半截丢字：

- core/model.rs：Node 加字段（serde default+skip_none；旧端读新 JSON 未知键丢弃、回存丢标记，须双端同批上线或双写字面 == 过渡）；
- core/migrate.rs:684：标记键白名单加 highlight；
- core/inline_html.rs：marks_of/write_node 包 `<mark>` 改读字段（字面 == 双读保留过渡）、parse `<mark>` 落字段替 mark_to_literal；
- core/inline_editor.rs：涂装面 == 定界符涂装与 `<mark>` 元素口径改字段驱动；
- core/inline_atom.rs：Marks 结构加 highlight（split/merge 标记传播）；
- core/export_md.rs：已有 JSON highlight 读面改走 Node 字段、字面 == 双读；
- web/blocks.rs：只读渲染 split_highlight 改字段+字面双读；web/editor/model.rs has_mark_or_link 加 highlight；web/editor/export.rs 导出 HTML 面；
- web/editor/ops.rs：物化 literal_mark_spans 加 `==` 落字段、斜杠 highlight 套用路（apply.js `<mark>` 插入）与字段对账；
- iOS 面：runs highlight 已有，JSON 编解码加字段与 Web 同批（旧 iOS 回存丢标记风险同上）；
- FFI/预览 preview.rs try_highlight 字面口径保留双读。

面跨 core+Web+iOS 存储口径变更，本线只做守卫：物化恒不剥 `==`（标记行/骨架升格行逐字保留，单测锁），字面双读不丢；字段落地另线同批双端推进。

## 验证

- ops.rs 新单测 `mix_materialize_expand_f3`：含原子段骨架行升格、标记保真（underline 叠加/升格路不丢、link 内物化）、tok 两行累计落点、表格/围栏逐行否决、codeBlock 多行原子段原子化、== 保真、callout 头行正文。
- 既有 `inline_atom_insert_mixed_and_guards` 含多行骨架段 codeBlock 原子化断言（基线新增未跑）：F3 分流下该断言成立，纯代码多行 None 断言（w3）同保。
- 本地 cargo 定向单测（CARGO_BUILD_JOBS=1）：`editor::ops` 33/33 绿（含新测与既有混排测），`editor::session` 2/2 绿；全量未跑（内存低），CI 验整档。
- 未验：Web 探针真斜杠/手打失焦真序列、生产域 e2e、真机终判。
