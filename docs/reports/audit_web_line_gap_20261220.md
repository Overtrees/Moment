# 线 AU：Web 编辑器追加填充缺行定因与根治（2026-12-20）

> 状态：证据层线报告 · 适用端 Web · 最近核对 2026-12-20
> 结论状态：现行
证据层：本地探针复现（归档 8a0e8b4e9d 起服，键盘真序列 + insertText 直送两路）+ 代码层通读定因 + 修复后探针复证与负对照。生产域复证随部署 verify_live 执行。

## 一、现象与复现矩阵

生产域端到端（2026-12-19 23:49）：新建笔记逐行输入编号文本至第 56 行，追加填充后第 09–15 行未出现在画面与页面结构中，左列由第 08 行直接接第 16 行，实际呈现 49 行不同内容（56−7=49）。

本地复现（serveDist 归档 8a0e8b4e9d，truth 落盘真值 + DOM 双账）：

| 条件 | 盘上块数 | DOM 呈现 | 结论 |
|---|---|---|---|
| 桌面 1440×900 逐行键盘输入（回车建行，60ms/0ms 两档） | 56 | 56，左右栏 28/28 | 正常 |
| 移动 393×852 逐行键盘输入 | 56 | 56 | 正常 |
| 独立滚动双栏逐行输入 | 56 | 56 | 正常 |
| CPU 节流 6× 逐行输入 | 56 | 56 | 正常 |
| 整段多行 insertText（56 行一次直送） | **1（仅首行）** | 56 元素共 **1 个 bid** | **数据丢失** |
| 逐行打字 1–8 后追加多行 insertText 批次 9–16，再逐行 17–56 | 缺行 | **49 行，缺 09–15** | **与生产签名逐字一致** |

定性：不是虚拟滚动（编辑器无虚拟化，56 块全量在 DOM；滚动量测可见性只受视口影响，DOM 结构账完整时滚动可达全行），是输入填充时的数据丢失——DOM 与模型分叉后，盘上只剩同步取到的首段。

## 二、定因（proven，文件与行号）

多行文本有两条进入编辑器的路，待遇不同：

1. **粘贴路（安全）**：`paste` 事件在 `rust/apps/web/src/editor/js/canvas.js` 粘贴监听内分流，多行纯文本走模型侧 `pasteText` op 按行拆块（`rust/apps/web/src/editor/ops.rs` `op_paste_text`：首行并入当前块、余行成新段、末行接光标后内容）。
2. **直送路（缺陷）**：`beforeinput` 的 `insertText`（CDP `Input.insertText`、听写、自动化填充）与 `insertFromDrop`（拖放）不经 paste 事件。此前 beforeinput 总线（`canvas.js` beforeinput 监听）只处理 historyUndo/Redo、MD 回车、原生跨段选区守卫（`nativeSpanBeforeInput`，仅跨段选区在场时命中），折叠光标下的多行 insertText 直接放行浏览器原生插入。

浏览器原生插入多行文本时，把游程宿主内的当前段元素（`.blk-p.ed-line`，带 `data-bid`）逐行克隆：实测 56 个段元素共享同一个 `data-bid`（唯一 bid 数 = 1）。而输入同步按 bid 收账：`collectInputSyncMap`（`rust/apps/web/src/editor/js/md-session.js`）对每个脏 bid 用 `querySelector` 取**首个**匹配元素的 innerHTML 入同步映射，`collectSync`（`rust/apps/web/src/editor/js/core.js`）同为 bid 键映射。克隆段在映射里塌缩为一段，Rust 模型只收到首行文本；DOM 保留浏览器克隆的 56 段假象（重渲染不收敛、失焦后仍在），盘上真值只有 1 块首行。重载后假象消失、其余行确认丢失。

追加批次形态同理：批次首行所在段被克隆出同 bid 多段，同步只取首段，批次其余行（生产实测 09–15）从 DOM 结构与盘上同时消失——DOM 侧克隆段在后续打字触发的重渲染中被模型形态覆盖，故生产端到端在 DOM 结构里也数不到这 7 行。

## 三、根治（机制层）

多行文本在输入边界收口，不再让浏览器克隆段进入 DOM（`canvas.js` beforeinput 总线，位于原生跨段选区守卫之后、insertFromPaste 分流之前）：

- `insertText` / `insertReplacementText` / `insertFromDrop` 且文本含换行、非组字中：`preventDefault` 后按目标块类型路由——普通段发 `pasteText` op（与粘贴多行同路，模型侧按行拆块，首行并入当前块保类型、末行接光标后内容）；MD 源码段/代码块走 `mdInsertTextRange` Range 直插保换行数据后经 `processInput` 同步；音乐胶囊不接管（其文本不落模型）。跨段选区情形已由上方 `nativeSpanBeforeInput` 收口，不重复处理。路由发 Diag 决策行（`multiline insert routed pasteText … src=editor-js-bridge`）。
- 同步侧可见账：`collectInputSyncMap` 检出同 bid 多元素时发 Diag 决策行（`sync dup-bid … src=editor-js-bridge`），残余分叉路径不再静默。

单行 insertText 维持原生通道（不克隆段，既有同步口径不变）；真键盘逐行输入、IME 组字、粘贴事件三路均不经此分支，行为不变。

## 四、验证

新增探针 `tests/probe_line_gap.mjs`（L1、deploy 档，锁行为不锁实现：盘上行数完整性 + DOM bid 唯一性）：

- A 整段多行 insertText 56 行：修复后 DOM 56 元素 56 唯一 bid、盘上 56 块全行在位。
- B 逐行打字 + 追加多行批次（生产缺口形态）：修复后全行不丢不串。
- C 重载后：盘上真值仍全行（非 DOM 假象）。
- 负对照（同探针跑修复前归档 8a0e8b4e9d）：A 盘上 1 块仅首行；B DOM 恰 49 行、缺 09–15，与生产签名逐字一致，探针 6 项红——探针有效性成立。

联动回归（修复后 dist）：`probe_plain_enter_pickup`、`probe_slash_enter_webkit`、`probe_ime_composition_caret` 全绿。`probe_quote_enter_cursor` 在修复前归档与修复后 dist 同签名超时（斜杠插入引用后等 mdsrc 出现），为既有环境红、与本线改动无关，登记于此不冒充本线结论。

数据四维：实时性——多行直送当拍入模型拆块、无防抖尾巴；准确性——盘上真值与 DOM 双账逐行核对；完整性——56 行全量入盘、重载不丢；可靠性——同步侧重复 bid 决策行使残余分叉可见，输入边界收口后克隆段不再产生。

## 五、边界

- iOS 原生编辑器不走此 JS 桥，无此面。
- 真实剪贴板粘贴（paste 事件）此前已安全，本线不改其路径。
- 听写/自动化等 insertText 直送面随本线收口；单行直送与组字路径行为不变。
