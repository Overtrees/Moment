# Web 撤销/重做补齐块与原子（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户报：重做/撤销只对普通文本生效，对文本/MD/卡片块、原子块无效。

## 操作账与根因

历史快照栈本身完好（`ops.rs` hist_push/step_undo/step_redo，100 步、600ms 打字合并、layout 成对）。注册入口此前只有桥消息循环：`handle_bridge_msg` 前后 JSON 比对自动压栈。Dioxus 侧直改 `doc` 信号的操作全部绕过注册：

| 操作 | 路径 | 旧行为 |
|---|---|---|
| 斜杠面板点击插入（原子/骨架/标记/卡片） | `hooks/slash.rs` use_slash_click | 未注册 |
| 链接表单提交 | `hooks/slash.rs` use_link_submit | 未注册 |
| 卡片菜单删除、音乐卡设链接 | `layers.rs` CardMenuLayer | 未注册（注释误称消息循环压栈） |
| 待办勾选 | `render.rs` todo checkbox ×2 | 未注册 |
| 图文面板逐键写回 | `sheets.rs` save_sheet_text | 未注册 |
| 附件/媒体落地 | `ops.rs` handle_media_files（Dioxus 侧调用） | 未注册 |
| 列表组合并进源码 | `render.rs` md preview -> source | 未注册 |
| 打字/MD 源码/原子面板编辑/拾起移动/粘贴 | 桥 op | 已注册 |

后果两种：撤销一步跨过未注册操作、连带回退其后已注册文本（本机 WebKit 复现 R2：段中斜杠引用+打字「引文」，一次 Ctrl+Z 回到斜杠前「前文/后文」）；首个操作即未注册类时 `hist_idx=0`，菜单撤销恒禁用。普通文本走桥 inputSync 故一直有效，与用户症状逐项对应。

## 根治：doc 守望统一注册

新 `editor/hooks/history_watch.rs` `use_history_watch`：订阅 doc+layout，任何模型变更统一判定，不逐消费方补压栈（新操作面自动入账）。

- 与 `hist[hist_idx]` 相等：桥内已注册或撤销/重做落点，跳过（不截断重做未来；桥同步压栈先于 effect，打字合并粒度不打散）。
- 归一相等（仅尾随空段增减、卡片 meta/status 系统回填）：就地修正当前快照，不占步。
- 单块 `text` 字段连续变更（图文逐键）：600ms 合并一步。
- 其余结构性压栈断合并链。Diag：`hist watch: registered … step idx=` / system amended / text-field coalesced。

撤销恢复模型+epoch 重挂渲染+persist 落盘沿既有 step_undo/step_redo 单源，未改。

## 验证

- 复现（修复前，生产同基线 dist 本地服，WebKit）：R1 普通文本撤销/重做正常；R2 引用原子一次撤销连带引文回退到斜杠前；R3 提示骨架同；R4 分隔线、R5 粗体撤销跨步；截图 `~/workspace/your_files/web-undo/repro-*.png`。
- 探针 `tests/probe_web_undo_blocks.mjs` 登记 L1 deploy：引用原子粒度、提示骨架、首操作菜单撤销可用+菜单撤销、粗体往返。
- 探针终跑 12/12 ALL PASS（本地新构建 dist，Chromium harness；WebKit 复现路 R2/R3/R5 修复后粒度正确）。
- 单元断言 classify 三组（含负对照 text+url 同改判结构步）；wasm 目标编译过，宿主不可执行 wasm 测试二进制，执行靠探针。
- cargo check（wasm+sqlite）过；build.sh dist 出包过。verify_rustweb §107 绿，整档 FAILED 与 main 基线同红（存量静默节），本线 +1 绿。
- 静态锁 §107 入 `scripts/verify_rustweb.sh`。

## 未闭项

- 标题编辑不入 doc 历史（原生 input 自有撤销），与块撤销分账，登记。
- 原子面板/图文 sheet 内 textarea 的 Ctrl+Z 为原生文本撤销，保存后整笔入栈可撤销。
- 真机 Safari 三指/菜单终判归用户；部署后生产域实测待合流整档。
