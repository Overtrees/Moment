# 归档主题：editor-tap（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 4 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **空白落焦真机失效——分支②取证与手势内同步落焦修法设计**（2026-12-02，原 audit_canvas_focus_gesture.md）：状态：取证定案（2026-11-23）；落码待闸门（920f9bb 后 ≥8 笔，拾起重构批落盘后动手）。 基线：45b5b46（构建 82da190a4f）。；处置：记录器扩展：既有 capture pointerdown 记录器（canvasPressOnCanvas）在判定为画布本体
- **编辑页正文点击无反应根治（fix_editor_body_tap_focus，2026-12-04）**（2026-12-04，原 fix_editor_body_tap_focus_20261204.md）：病灶 = SEL238 选区门谓词的自指涉死锁。 0.9.114 由 SEL238 引入：BlockTextView 的 isSelectable 只随「本块正在编辑」（editingBlockId == block.id）开关。而 editingBlockId 只能由 textViewDidBeginEditing 置位，编辑会话又只能在文本交互就绪（门开）时启动——于是每条落焦投递到达目标的瞬间，目标的门恒关；处置：门谓词单点 Bl…
- **编辑页正文跨行选择依旧不行——实现存在性定性与拖动相首次实现（fix_editor_selection_drag_arbitration，2026-12-04）**（2026-12-04，原 fix_editor_selection_drag_arbitration_20261204.md）：用户问的「没实现 vs 机制冲突」，定性结论是 (a) 从未实现——就编辑块内跨行拖选这条路径而言；处置：§2.1 机制 R（proven，构造级）= 非编辑文本块长按双所有者（引擎拾起 converge 清选 / 块跟随吃纵移）——这是真 (c)，其修法（§三）是选区门分工，对象始终是非编辑路径的所有权划分；
- **正文点按不立编辑会话根治（0.9.115 装机续证 → 机制替换）**（2026-12-04，原 fix_editor_tap_session_20261204.md）：画布聚焦路径（EDIT canvas focus）在本轮 Diag 窗口内无与 tap 对齐的抢占行，且认领与门的视图实例同出 updateUIView 的同一 tv 参数——嫌疑②③在证据面不成立（inferred 级别排除，不作定因支柱亦不需修）。
