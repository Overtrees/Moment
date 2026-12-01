# 第 6 步三版同红纠正线：封面登记真机路径取证（fix_cover_register_forensics）

- 分支 `fix/cover-register-forensics`（自 main b6ef782a），乘 0.9.101 / build 128。
- 起点缺陷：`media_content_convergence` 第 6 步 `cover follows new-fid update` 在 0.9.99、0.9.100 真机两轮同签名红（第 1–5 步全过）：关编辑器后 8s 窗内封面只有 `cover:att-uitest-ga` 登记（×2，另有一篇用户备忘封面登记），`cover:att-uitest-gd` 从未 register、`cover_newfid_yellow` 实读 none；清理段却有 `unregister instance=cover:att-uitest-gd`（无先行 register）。
- [210] 的 R1（rowSyncSignature 补封面源键）/R2（HomeCardRowView 自观察 + liveMemo）静态断言全过、真机此格行为零变化——本线第一性任务：解释分叉（R1/R2 在 step4→6 真实时序里跑没跑、输入为何），断点以真机 Diag 实证后才落根治码。

## 一、调用链对账（step4→5→6 真实事件序 → 代码落点）

场景本体 `UITestScenarioMediaConvergence`（MomentBridgeUITest.swift），步序：1 open（桥导航 requestOpen → host.pushEditor）→ 2 warm → 3 同 fid 换字节（putAttachment(ga, 蓝)）→ 4 换 fid（putAttachment(gd, 黄) + `ed.replaceImage(fileId: gd)`）→ 5 close（桥导航 requestClose）→ 6 coverStep（回首页滚顶，轮询面 `image.item` 实例 `cover:att-uitest-gd` 的 tone=ffff00，8s）。

| # | 事件 | 代码落点 | 在 step4→6 时序的实际形态 | 证据 |
|---|---|---|---|---|
| 1 | step4 改模型 | `EditorModel.replaceImage`（MomentEditorModel.swift L301）：改 BlockState.node attrs.fileId + nodeVersion，`scheduleSave()`（0.6s 去抖 persist），记 `EDIT card replace image <块id> fid=gd` | step4 的轮询只验编
...[truncated 5596 chars]