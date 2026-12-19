# 回收页顶部概要卡形态修复（fix_recycle_card_20261207）

> 状态：证据 · 最近核对 2026-12-07
> 结论状态：现行

状态：已落码 + 本线定向验证全绿（2026-12-07）；未部署、未推送、未合 main，随修复批合流后统一全量与线上验证。

## 一、定因

用户真机报回收页顶部卡文字左缘裁切、行高不足，且自动清理为蓝色勾选框，与裁定形态（容量行 / 分隔线 / 自动清理 + 绿色 toggle / 说明行）不符。回码定因：概要卡在 `rust/apps/web/src/recycle.rs` 渲染为容量与说明两行裸 `.item-meta`（无内边距、无行高）直贴 `.backup-card` 左缘，被卡面 28px 圆角与 `overflow: hidden` 裁切；无分隔线；开关为原生 checkbox，`accent-color` 走 `--color-accent` 蓝。机制问题在卡内行结构与开关形态，不在文案与数据。

## 二、修复

- 结构：容量行（`.recycle-capacity`，异步落定前占位「…」恒在不跳版）、既有 `.about-div` 分隔线、自动清理行（复用设置行 `.set-row` + `.item-left`/`.item-title`）、说明行（`.recycle-autopurge-note`）。三行统一 16px 横内距（与 `.set-row`/`.about-div` 同口径）与 1.45 行高，根治左缘裁切与行距不足。
- 开关：复用编辑器开关轨道/钮类（42x26，Diag 页同款复用先例），`role=switch` + `aria-checked`；开态绿色为作用域规则走既有变量 `--color-success`，关态为轨道既有灰 `--editor-column-switch-off-bg`；命中区 `::after` 上下外扩至 40px 同 Diag 页口径。样式只改 `rust/apps/web/styles/panels.css` 回收节，零内联样式（探针断言卡内 `[style]` 零命中，本线 diff 无 `style:` 新增）。
- 数据面四维：实时——开关点击即时翻转呈现；准确——初始态读偏好（缺失默认开，与原生同规），容量经既有纯核对账不变；完整——偏好键与「1」/「0」形态不变，存量偏好无迁移；可靠——写数改回读校验，落盘失败不静默（见 Diag）。
- Diag（L1 分级：只记决策点，不记健康流水）：开关切换记一条决策行，含事件、判定、去向、落盘结果与原因。实测行：`RECYCLE autopurge_toggle -> off event=tap from=on verdict=apply dest=localStorage:moment_recycle_autopurge_v1 persisted=1 reason=user_toggle`；注入写失败时 `persisted=0 reason=storage_write_failed_ui_only_reenter_reverts`，断点可读（UI 已翻、偏好未变、重进回退）。

## 三、验证

- 新探针 `tests/probe_recycle_card.mjs`（登记 run_all）：393/320 两宽三行文本 rect 在卡内、左内距 17.0px、`scrollWidth` 等于 `clientWidth`；分隔线位于容量行与自动清理行之间；卡内零勾选框、零内联样式；toggle 初始开与默认设置一致、开态底色 `rgb(52, 199, 89)`、关态灰 `rgb(209, 209, 214)`（负对照）；点击翻转落盘、重进保持、再点回开；写失败注入断言 `persisted=0` 决策行、恢复后 `persisted=1`。本地服务 8098 实测 ALL PASS（22 项）。
- 既有自动清理探针同批改判选择器（checkbox 改 toggle、容量行类名）后实测全绿，含启动自动清理、容量对账与预置关负对照。
- 构建：`MOMENT_SQLITE=1` 构建成功（dist wasm 4421824 B）。静态门禁与文档门禁结果见提交回报；他人在途改动致红时以证据注明，不在本线面修。
- 遗留：真机观感与线上验证随修复批合流部署后判读；本线未部署。
