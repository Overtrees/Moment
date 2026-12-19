# 背景色 pop 窗丢失根治（线 N，2026-12-17）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-17
> 结论状态：现行

## 缺陷面

编辑页背景底表点色后 220ms 关闭编排内 pop（快速滑回/返回），所选色或移除意图可能随模型析构丢失，重进恢复旧色。1.3.6 同有，真机未报；旧景 rapidexit 因 runner 强引用 editor 且 pop 动画 350ms 大于生效窗，测不出析构丢失。

## 丢失链（代码层实证）

iOS 修复前：

- 点色只置 `bgPendingApply/bgPendingColor` 并置 `bgClosing`（`beginBgClose`），220ms 后 onChange 编排回调才 `applyBgSheetColor` 写模型并 `scheduleSave`（防抖 +0.6s，工作项 `[weak self]`，`MomentEditorModelHistory.scheduleSave`）。
- pop 在生效窗内完成时，会话收口 `endSession → closeSession → saveNow` 先存旧色；生效回调强引用 editor/ui 至 +220ms 故 apply 会跑，但其弱引用防抖落盘工作项在模型析构后空转——会话在 pop 完成即释放模型（`sessions.removeValue`），模型 `deinit` 不 flush 落盘。
- 丢失窗：会话收口时刻 < +220ms 且模型析构 < +820ms（快速滑回可达；返回钮 pop 动画 350ms 大于生效窗时收口 saveNow 恰在生效后救援，故旧景测不出）。

Web 同病（代码+框架语义实证）：`animate_bg_close` spawn 220ms 计时任务，编辑器卸载即任务被取消（`bridge.rs` 明载卸载后异步清理永不落地），apply 永不跑；apply 内 save spawn 同样可被取消。退出指纹读 bg 信号，暂存色不入指纹有新建空篇误判丢弃风险。

## 修法（意图暂存+即落盘，渲染编排不变）

选色意图在关闭发起时点即暂存并同步落盘，220ms 只管关表面与渲染生效；离场收口消费暂存。保留「颜色在卸载时点才生效」的渲染口径，意图在任一落盘点不丢、析构无可丢失；点色即翻转渲染会改变 220ms 出场期可见行为，不取。

- iOS：模型加 `stagedBgApply/stagedBgColor`；`stageBgSheetColor` 暂存并 `saveNow` 同步落盘（`preparedItem` 认暂存值）；`flushStagedBg` 于 onDisappear 与 `closeSession`（指纹判定前）消费暂存；生效回调消费暂存后翻转渲染；后发图选择取代暂存。背景面拆册 `MomentEditorBg.swift`（SZ216），关闭编排收为 `BgCloseOrchestration` 单点。L1 决策行 `EDIT bg color stage hex=… src=…` 记暂存时机。
- Web：`MenuSignals.bg_staged` 暂存信号；`stage_bg_color` 同步写 data 并 `spawn_forever` 落库（不随卸载取消）；`render_bg_color` 只管渲染翻转；取消关闭撤销暂存回落现渲染色；`use_drop` 暂存补发；退出指纹认暂存值。L1 行 `bg stage … src=sheet`。
- 锁：iOS BG164-9（暂存单点+preparedItem 认意图+离场收口两点+景登记）；Web verify_rustweb §11b 背景色暂存锁 8 项。构建遍数 247→249（两新文件入册）相关计数锁改判。

## 景账（bg-pop-flush，严格 27.2）

新景构造真 pop 卸载路径：点色后 stepFast 认 `bgClosing` 即 `popViewController(animated:false)` 并释放 runner 强引用，1.8s 后断言落盘，重进断言回读+渲染；移除色同窗 pop；正常选色落定后点遮罩取消断言保持。窗证据行记 pop 时刻生效未跑（inwindow=1），pop 先行记账后置。

- 负对照（修复前，run 50000886598）：`BG-POP-FLUSH pass=4 stage=0`——移除腿 `remove-persisted FAIL stored=#d4e8d0`、`remove-reenter FAIL`（移除意图丢失实证）；选色腿在模拟器被会话收口 saveNow 时序救援（收口晚于生效），与代码层丢失窗一致（收口早于 +220ms 时选色同丢，真机快速滑回即此窗）。stage 行缺失。
- 修复后（分支 run 50004307027）：`BG-POP-FLUSH PASS 6/6`，pass=6 stage=1，两腿 inwindow=1，落盘/重进/渲染/移除/取消保持全绿。
- 回归：bg-color-hold 33/33 PASS（run 50004314206）；push 核心轮 success（50004302007）；iOS 静态整档 ALL PASS；Web §11b 八锁全绿（verify_rustweb 余两红 §77/§85 为合流树基线既有、与本线无关）。
- 合流树复验（merge/1.3.8 run 50013978106）：`BG-POP-FLUSH PASS 6/6` stage=1。

## 真机终判点（1.3.8 清单）

- 点色后立即滑回（不等底表关完），重进色保持；移除色后立即滑回，重进无色。
- 日志对账：`EDIT bg color stage hex=…` 行在点色时点出现，其后 `EDIT bg color apply` 行；滑回后重进 `EDIT bg load color=…` 与所选一致。
