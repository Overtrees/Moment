# 0.9.101 发布报告（build 128）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


> 本报告为 2026-12-02 文档覆盖排查（`audit_docs_coverage_20261202.md`）补立：本版组版全账原载于 `fix_cover_register_forensics.md` §六，现按 release 报告形摘要补齐，细节以该报告为准。

## 一、本版内容

基线 main `b6ef782a`（0.9.100 收官回填）。

| 线 | 内容 | 组 |
|---|---|---|
| fix/cover-register-forensics | 封面收敛链取证记行三点（persist coverchg / home rowsync / home rowcover）+ 场景 collect-all 化与运行时登记断言；取证轮真机定案后落根治：封面派生与卡体同趟求值 + 源键作面子树 `.id()`，已挂载封面面源变即重挂载收敛、源不变零扰动 | [212] FR212 |
| audit/diag-decision-coverage（合流 `33588cd0`） | 决策层 Diag 补齐八处 + 诊断覆盖清单三字段（decision/decisionNote/mcp）与后继普查锁；封面链 decision 按新口径补登 | [211] DD211 |

要点：封面案三版取证（α/β/γ 假设全否）最终定案断点在已挂载封面面的原地源跟随，落盘、呈报、行派生、pin 集均收敛，独面的变更效果不跑、只在重挂载时收敛——修法即以源键作身份使源变触发重挂载。场景第 10 步旧期望与定案派生口径矛盾，改判为场景错、只修场景。全账见 `fix_cover_register_forensics.md` §五/§六与 `audit_diag_decision_coverage.md`。

## 二、组版与冒烟账

- bump：`c2d86975`（0.9.101 / build 128）；组版合流笔 `45106de4`（含 AU127-4 触碰计数按角色分项等强改判、改动 Swift 文件 primary 真编译 9 文件零 error）。
- tree 全量冒烟定版 ALL GREEN：verify **1134（组 [65]–[212]）**、cargo **324**。
- 产物：Moment-0.9.101.ipa，**14,116,649 B，md5 `396dfc28b84389053255d95a51ecc831`**，前台分片拉回、全文件 md5 与远端逐值一致（取证候选包 md5 6dd08fbb 作废）。

## 三、装机判读（已结）

- `media_content_convergence` 全 11 步绿：步 6 tone=ffff00 ∧ register 在位 ∧ waitMs=0（三版同红转绿），步 10/11 绿、库哈希零残留——封面案闭合。
- 登记尾巴：编辑器与库共享 BlockState 实例致 persist 前变异漏入内存派生（DB 不受影响），是否收口属产品语义裁定，另线待立项（见 CONTEXT 待办）。
