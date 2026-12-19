# 景真点链同类残留一次改齐（线 S，2026-12-17）

> 状态：证据层历史记录（修复报告）· 适用端 iOS 景面 · 最近核对 2026-12-17
> 结论状态：已被 docs/reports/fix_sim_scene_tap_chain_20261218.md 取代

## 缺陷面

BG-COLOR-HOLD 在合流树三层红（估式坐标落空→动画期陈旧帧落错行→idb 真点派发停滞 108s 超 30s 等待窗），逐层各耗一轮 CI。同类残留全扫（审计账 2026-12-17 晚）分两类：估式坐标、等待窗小于 idb 停滞实证（48s/108s 两例）。本线一次改齐，断言口径与真路径不变。

## A 类：估式坐标改认实测帧

- bg-popup-kb（`MomentSimCaretJump.swift`）：••• 与背景行复用 `moreBtnFrame`/`bgRowFrame` 量测通道，背景行认稳定帧（连续两轮轮询不变，与 BgColorHold 同判据）；删安全区估式 `w-39/top+30` 与面板推算 `top+menuPanelH-35`；帧缺失记 `bgpop more/bgrow FAIL frame-missing`。
- BgColorHold（`MomentSimBgColorHold.swift`）：more 与背景行两处估式回落改显式 FAIL `frame-missing`（等帧窗 120s）；移除钮帧等待 10→120s 且帧缺失 FAIL，不再以零帧点 (0,0)。
- LineXC1（`MomentSimLineXC1.swift`）：保存/取消/链接取消认逐钮实测帧。新增量测通道 `atomPanelSaveFrame`/`atomPanelCancelFrame`（`MomentEditorModel.swift` + `MomentEditorPanelFocus.swift` 探针，原子面板与链接面板双钮各挂）；删行帧内偏移 `maxX-40`/`maxX-130`；帧缺失 FAIL。
- 设备常数改窗高派生：KbAvoid 行定位 `maxY-775`→`maxY-(winH-99)`，KbSlashInsert `maxY-700`→`maxY-(winH-174)`（874 高设备逐值不变）。
- SelfVerify 深色采样（`MomentSimSelfVerify.swift`）：返回/更多采样点认 `backBtnFrame`/`moreBtnFrame` 实测帧中心（新增 `backBtnFrame` 通道，`MomentEditorView.swift` + `MomentEditorHeader.swift` 返回钮 FrameMeasure）；删布局常数 `39`/`winW-39`/`avatar.minY+23`；帧缺失记 FAIL `header-frames`，workflow PASS 计数 5→6 同批改判。

## B 类：等待窗统一锚 120s

idb 依赖等待窗与轮询环统一锚派发延迟上界 120s（落地锚定，产品断言不放松）：BgPopFlush 两腿 `stepFast(40)`→120（快轮询粒度不变）；KbAvoid/KbSlashInsert/CaretEnter/LineXC1 的 idb 依赖 `stepWait`（40/60/80）→120；existing-block 轮询环 70→120、marktap/mdprev 90→120、selping 60→120。workflow `wait_done` 同步放大防景未跑完被截断：bg-popup-kb 150→240、kb-avoid 150→300、kb-slash-insert 180→300、kb-avoid-tail/kb-card-blank 180→360、enter-caret/caret-align 180→360、caret-feel 150→300、audit 大组 240→600（DONE 早退不拖慢绿景）、bg-color-hold/bg-pop-flush 派发循环 400→600 轮。

## 锁与负对照

新增静态锁 SIMTAP-1（`verify_ios.d/09-g142-g168.sh`）：实测帧通道在位 + 估式串零回潮（A 腿）+ 等待窗锚值计数。负对照实证：临时回潮 `w - 39` 估式行，census 判红（want A got 1），还原复绿。`verify_ios_static` 整档 ALL PASS（含 SIMTAP-1；SZ216 两文件超帽以注释压缩回帽、零行为变更）。

## 证据层级

代码层审计+静态整档绿；模拟器层以合流树整档 CI 为准（线 S 提交 f0e6741a，四轮 dispatch 分景组跑）。CI 绿不等于真机终判；本线只动景面与量测通道，不改产品行为。
