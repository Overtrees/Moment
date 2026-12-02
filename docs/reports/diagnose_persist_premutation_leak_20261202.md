# persist 前变异漏入内存派生——自动保存语义下核实账

状态：证据（一次性核实记录，已定性：原登记定性大面积不成立；残余三项已经用户 2026-12-02 裁定根治、落码见 fix_persist_premutation_leak_20261202.md；只作证据回溯，现行口径以总索引 docs/DOCS.md 分级为准）
适用端：iOS
最近核对：2026-12-02

定位：0.9.101/0.9.102 登记尾巴（fix_cover_register_forensics §七）的定性核实：编辑器与库共享 BlockState 实例、变异在 persist 前漏入内存派生，在编辑器自动保存语义下到底成不成立。
结论先行：**原定性大面积不成立，尾巴降级**——正常路径有三重屏蔽（退出同步冲刷、派生缓存键含 updatedAt、中间态守卫），真实残余仅两项（写失败分歧、直读面时序呈报），均无数据损坏、落盘或重载后自收敛。本线只核实不落码，收口与否等主线转用户再裁。

## 一、登记原文与核实口径

登记（fix_cover_register_forensics.md §七）：「编辑器与库共享 BlockState 实例致编辑变异在 persist 前已漏入内存派生（coverPair 直读活 node）——落盘前 DB 不受影响、persist 写编辑器终态，rowsync 落盘前呈报新源即此形态；是否收口为『派生只读落盘态』属产品语义裁定，另线立项。」

用户 2026-12-02 指出编辑页是自动保存的、「未存成时不一致」的定性存疑，裁定先核实不改。本账逐项以源码为据，分 proven（代码路径直证）/ inferred（代码推断）/ 不存在 三级判读。

## 二、问 1：自动保存时序与可观察窗口

### 2.1 变异→落盘的真实时序（proven，源码链完整）

1. **变异即时写共享实例**：`EditorModel.init(item:)` 直接 `blocks = item.blocks`（MomentEditorModel.swift:787），与 `Library.memos` 中同一 MemoItem 的 BlockState 类实例同体。文本编辑在 `textViewDidChange` 内即时写 `parent.block.runs` / `parent.block.text`（MomentEditorText.swift:1206-1211，每次变更回调、组字提交后一拍全量同步）；卡面操作同形即时写 `b.node = n; b.nodeVersion += 1`（如换图、音乐 URL 设置，MomentEditorView.swift:92 一带）。
2. **变异即排保存**：文本路径 `parent.onChange()` 即 scheduleSave 钩子（MomentEditorText.swift:1190 注释自述「onChange 即 scheduleSave 的 0.6s 防抖落盘」）；操作路径显式 `scheduleSave()`。
3. **防抖 0.6s、连续变异恒重置**：`scheduleSave()` 先 `saveWork?.cancel()` 再排 0.6s 后工作项（MomentEditorModel.swift:1881-1891）。持续输入时 persist 一直顺延，直到停笔 0.6s。
4. **到点现取终态、同步写 DB**：工作项执行时才 `preparedItem()` 取编辑器当前终态（MomentEditorModel.swift:1885），`Library.persist` 同步序列化 → FFI `upsertMemoJson` 写库（MomentLibrary.swift:2351 起），无异步写后（write-behind）层。
5. **写成功才提交内存**：persist 三段失败（序列化/库未开/写入抛错）各自记 error + notice 后 return、不触 memos；成功后才 `memos[idx] = it` + 重排 + `touchMemos()`（memosVersion bump、updatedAt 刷新）。

**时序结论**：单次变异到落盘 = 最后一次变异后 0.6s + 同步写耗时；持续编辑期间窗口随防抖重置无限延长——窗口存在且可长，但窗口内 DB 落后于编辑器是自动保存防抖的固有语义（与 Web 同口径），不是缺陷本身。问题只在于窗口内**谁能观察到未落盘态**（见 2.2）与**写失败后是否收敛**（见三）。

### 2.2 窗口内的派生消费面：两面口径不一致（proven）

共享实例的派生消费面分两类，口径相反：

- **屏蔽面（首页卡片派生）**：`HomeCardDerivations` 缓存键 = `id | updatedAt | manifestVersion | 语言 | 日键`（MomentHomePerf.swift:262-282）。persist 前 updatedAt 不变，编辑前已算过的条目恒命中旧值——首页卡片的封面/摘要在 persist 前保持落盘态。仅缓存未命中（600 条 FIFO 淘汰、或该篇从未在首页算过）时才直读活块重算。
- **直读面（rowsync 与桥）**：首页行注册对账 `syncRowRegistry()` 对 `row.memo.coverPair(...)` 直读活 node（MomentHome.swift:2949 一带），不经上述缓存——封面源一变、对账即呈报新源并记 `APP home rowsync` 行、同步更新 MediaDecode 驻留呈报（MomentHome.swift:2974）。这正是登记原案「rowsync 落盘前呈报新源」的发生点：**症状出在 rowsync 直读路径，不是首页卡片面**。桥侧同为直读：`memoSummary` 的 snippet 直读活 `item.snippet`（活 text，MomentBridgeTools.swift:929-930；snippet 定义 MomentLibrary.swift:388），`BridgeDocHash` 以 `item.blocks.map { $0.flushedNode()}` 现算（MomentBridgeTools.swift:1089）。
- **不读内存面（搜索）**：`computeSearchHits` 的 FTS 部分走 FFI 查 DB、补充扫描走备忘 `raw`（落盘态）（MomentLibrary.swift:3676-3691）——搜索恒呈 DB 真值，未落盘文本搜不到（自动保存语义下属预期）。

## 三、问 2：逐场景判读

| # | 场景 | 判级 | 依据 |
|---|------|------|------|
| S1 | persist 写失败（序列化/库未开/写入抛错）后继续使用 | **proven（代码路径）** | persist 失败 return 不触 memos 结构体字段（MomentLibrary.swift:2366-2397），但块实例已变异：rowsync 直读恒呈新源；派生缓存若未命中会以变异内容按**旧 updatedAt 键**重算并缓存，分歧可驻留至该篇下次成功 persist 或重载。兜底面：失败有 ErrBadge + notice 明示用户、DB 本身完好、重载即以 DB 重建全量收敛。发生前提是先有写失败，低频。 |
| S2 | 退出编辑页时 saveNow 失败 | **proven（同 S1 路径）** | 编辑页 onDisappear 同步 `editor.saveNow()`（MomentEditorView.swift:1685）；失败形态与 S1 同，不单独成案。 |
| S3 | 只读模式下编辑漏出 | **不存在** | 只读态 UI 入口有 `readonlyEntryBlocked` 拦截（MomentLibrary.swift，救援完整性批 P2-5），编辑页根本进不去；persist 的 writeBlocked 只是兜底。 |
| S4 | 进程中断（防抖窗内被杀/崩溃） | **不存在**（呈现分歧不跨进程存活） | 重启 reload 以 DB 为准重建内存（reload 全量再水化），分歧无从遗留。代价仅 ≤0.6s 尾部编辑未落盘即丢——自动保存固有语义，非「呈现与 DB 不一致」。 |
| S5 | 拖拽/拾起中间态 | **不存在** | 拖拽态全在 EditorModel 层（draggingId/dragDy/settle），块 node/text 在落位提交前不动；量测字段（height/frameMinY 等）虽持续写共享实例，库侧派生（封面/摘要/搜索）无一消费这些字段。 |
| S6 | 标题输入中间态 | **不存在** | title 是 EditorModel 自有 @Published 值拷贝（init 自 item.title 复制，MomentEditorModel.swift:786），persist 前 memos 标题恒为落盘值；退出经 commitTitle + saveNow 收口（MomentEditorView.swift:3079-3084）。 |
| S7 | 拼音组字中间态 | **不存在** | `textViewDidChange` 组字守卫：marked 在位时 runs/text 不写、不排保存（MomentEditorText.swift:1188-1205），中间态根本不入模型。 |
| S8 | 打开备忘即补拉（hydrate）与卡解析完成 | **proven、影响面仅桥** | init 异步段对共享实例置 status=loading 并 startResolveCard（MomentEditorModel.swift:852 一带），解析完成写 meta/status + scheduleSave（:4484-4485）。封面/摘要派生不读 status 与 meta 标题，首页面无感；桥 docHash 含 node 全量，会在落盘前先行变化。窗口 = 解析时长 + 0.6s。 |
| S9 | 编辑会话中经桥读状态 | **proven（代码直读）** | 会话进行中（防抖未到或持续输入重置中）桥 notes_list 的 snippet/docHash、notes_get 的 doc 均为未落盘态；DB 真值在停笔 0.6s 后收敛。这是当前唯一「编辑未退出、进程活着即可观察」的面，消费者是运维/验收桥，不是用户界面。 |
| S10 | 返回首页转场窗 rowsync 呈报 | **proven（登记原案本体）** | 首页重入 onAppear / 签名变化触发 syncRowRegistry 直读（MomentHome.swift:2210-2213、2949）；编辑页 onDisappear 的 saveNow 同步冲刷同在转场内，成功路径下呈报值与随即落盘的终态一致、毫秒级自收敛；失败路径并入 S1。 |
| S11 | persist 的 coverchg 对账行失真（附带发现） | **proven（代码直读）** | persist 内 oldPair 取自 `memos[idx]`（MomentLibrary.swift:2414），其块与编辑器同体、变异已入——编辑器驱动的封面变更 oldKey 恒等于 newKey，`MEMO persist coverchg` 行恒不触发；该行实际只对桥等「新实例」写路有效。属 Diag 取证面盲点，非用户呈现问题。 |

另注撤销/重做的实例关系（inferred）：`applySnapshot` 后编辑器换持新实例集，与 memos 暂脱钩；下次 persist 把快照实例装回 memos 后同体关系恢复——不产生分歧，仅说明「共享」是随 persist 周期性重建的。

## 四、问 3：结论——降级，不销账、不落码

1. **原定性修正**：在自动保存语义下，「未存成时内存呈现与 DB 不一致」对用户界面主面（首页卡片/标题/搜索）不成立——退出同步冲刷 + updatedAt 键缓存 + 中间态三守卫（组字/只读入口/标题值拷贝）构成三重屏蔽；拖拽与进程中断两场景明确不存在。
2. **真实残余两项**（均无数据损坏、均自收敛）：
- **写失败分歧（S1/S2）**：写失败后变异驻留内存派生，至下次成功 persist 或重载才收敛；有 ErrBadge/notice 用户可见告警兜底。低频、后果限于呈现层。
- **直读面时序呈报（S9/S10，含 S8）**：rowsync 与桥在防抖窗内呈报未落盘态，落盘后即一致；属「呈报先于落盘」的时序形态，登记原案即此。
- 附带 S11：coverchg 对账行对编辑器路径失真，属取证面账目问题，可随未来 Diag 批顺手处理。
3. **处置建议**：尾巴自「产品语义待裁」**降级为已定性登记**，不立收口线。若日后要收口，最小面二选一（等主线转用户再裁）：(a) 直读面（rowsync/桥 docHash）改读落盘态快照；(b) 写失败时以 DB 态回滚该篇内存块。两者均非当前必需。

## 五、四维交代（本线为核实线、无代码改动，按核实结论逐维记账）

- **实时性**：自动保存防抖 0.6s + 退出同步冲刷，落盘收敛时延有界且与 Web 同口径；直读面呈报先于落盘属时序形态、非陈旧。
- **准确性**：用户界面主面呈报恒等于落盘态（缓存键守卫）；残余分歧仅写失败后的内存派生（S1）与桥/rowsync 的窗内呈报（S9/S10）。
- **完整性**：全程 DB 不受影响（登记原文已明、本账复证）；进程中断最多丢 ≤0.6s 未落盘编辑，为自动保存固有语义。
- **可靠性**：写失败有确定性回落——ErrBadge/notice 告警 + 重载全量收敛；分歧不跨进程存活。
