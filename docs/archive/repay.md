# 归档主题：repay（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 5 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **补丁债偿还批一·事件面（repay_patch_debt_1）**（2026-12-02，原 repay_patch_debt_1.md）：日期：2026-11-28。基线：HEAD eb78103（0.9.66 已出包）。工单：docs/reports/audit_patch_debt.md §九偿还序第 1 批（事件面批），只执行该批四项：A-5（入树等待三写）、A-1（落焦定时重开）、A-7（菜单预建经验常数）、A-4（桥等在席轮询）。逐项一笔、笔笔可独立回滚。
- **补丁债偿还批二·分类单点（repay_patch_debt_2）**（2026-12-02，原 repay_patch_debt_2.md）：日期：2026-11-28。基线：HEAD e65e396（批一已办结）。工单：docs/reports/audit_patch_debt.md §九偿还序第 2 批（分类单点批），只执行该批两项：A-3（块型名单三处不一致）、A-2（卡片呈现判别整链复制）。逐项一笔、笔笔可独立回滚。
- **补丁债偿还批三（断言棘轮化批）报告**（2026-12-02，原 repay_patch_debt_3.md）：工单：docs/reports/audit_patch_debt.md §九偿还序第 3 批 = C-6 + C-7 + C-8 + C-11 + C-13，外加本批立「弱断言存量上限」棘轮锁（[73] PD73-1）。 范围纪律：只动 verify/测试面与构建脚本接线一行（C-6 顺带修复，理由见 §二.1）；业务代码零改动。执行中实证坐实一处真实接线漂移（非业务缺陷），已随 C-6 修复并登记。
- **补丁债偿还批四（自救/桥/自检机制化批）报告**（2026-12-02，原 repay_patch_debt_4.md）：工单：docs/reports/audit_patch_debt.md §九偿还序第 4 批 = C-1 + C-3 + C-4。 范围纪律：只动 verify_ios.sh 断言面；业务代码零改动（本批未逼出真实接线缺陷，见 §六）。执行环境：主工作区 main（批三已办结 HEAD 4cf621f、工作区干净起步）；与快照/状态栏/Diag 三条 worktree 线零文件面冲突。 提交（七笔，临时索引 + 内容过滤 + 逐笔 bl…
- **补丁债偿还批五（Web 收口批）偿还报告**（2026-12-02，原 repay_patch_debt_5.md）：日期：2026-11-28。worktree Moment-repay5，分支 fix/repay-patch-debt-5，基线 main 9ab0f2b（release 0.9.68）。总账 = docs/reports/audit_patch_debt.md §九第 5 批。本批只落码、未部署生产（部署归主线）。；处置：总账根治式写「收口 core、web 改依赖 storage」。后半与总账同条自注的约束（web 包不依赖 st…
