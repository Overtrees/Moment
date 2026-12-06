# README 文档索引节瘦身 — 成段罗列改紧凑指针块

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

日期：2026-12-02。用户指出 README 末尾「文档索引」节成段罗列、占幅不小；本线把中英文两份 README 的索引节改为紧凑指针块：总索引归 DOCS.md 一处，README 只留定位句与开发者高频直达。

## 一、前后对比（实测）

| 文件 | 节 | 改前 | 改后 |
|---|---|---|---|
| README.md | 文档索引（172 行起至文末） | 22 行 / 2,465 字符 | 3 行 / 434 字符 |
| README.en.md | Documentation index（168 行起至文末） | 21 行 / 2,427 字符 | 3 行 / 513 字符 |

全文行数：README.md 193 → 174；README.en.md 188 → 170。改动面经 git diff 核对：两份文件仅索引节变化，其余各节一字未动。

## 二、新指针块构成与直达判据

每份 README 索引节现为一段：① 一句定位（总索引在 DOCS.md、三级列全、本节不再逐份罗列）；② DOCS.md 总索引链接；③ 开发者高频直达 4 件——CONTEXT.md（接入首读）、DEVELOPMENT.md（动代码前的红线与纪律）、PLATFORM.md（平台区分总则）、docs/WORKFLOW.md（做事流程）。判据 = 开发者向读者接管与日常落码的直达频率；其余文档（ARCHITECTURE / DESIGN / CHANGELOG / TESTING / PUSH / 两期回顾 / 用户向三小页等）全归 DOCS 总索引，不在 README 重复列。

附带修正：PLATFORM.md 此前未进 README 索引（仅 DOCS §一有登记），本次随直达件补入，两份 README 与 DOCS 口径一致。

## 三、被收起条目的 DOCS 可达核对（逐类）

原索引 14 行条目 + 收尾段，逐类核对在 DOCS.md 均有登记，无一丢失：

- 用户向三小页（guide / data-safety / troubleshooting）与 README.en.md → DOCS §二「用户向」全列；
- CONTEXT / WORKFLOW / ARCHITECTURE / DEVELOPMENT / DESIGN / CHANGELOG / TESTING / PUSH → DOCS §一「现行必读」全列（DEVELOPMENT 条目并注明教训沉淀章节已合并，与原索引该行信息等值）；
- 阶段回顾（retrospect-2026-11-25-12-02；英文版原列 2026-11-21-27 期）→ DOCS §二「阶段回顾」两期全列；
- 过程性报告（docs/reports/）→ DOCS §三全量名录；
- 收尾段信息（原版工程/视觉规范降级证据层、现行内容并入 DESIGN、冲突以根规范为准）→ DOCS §二「原版参照」同义登记（engineering-notes / moment-visual-language 在 §三名录可达）。

## 四、未动项

- README.md「先看这几页」四入口（使用说明 / 数据安全 / 故障自救 / 英文版）在索引节之外，保持原样；
- 「开发者向」节（含按端办事表与三处实现差异）未动，其中已链的 ARCHITECTURE / PUSH / TESTING 等与新指针块不冲突（语境化引用与总目录分工，沿索引重复评估口径）。

## 五、验证

- `scripts/verify_docs.sh` 五项全绿（D1 链接 / D2 引用 / D3 孤儿 / D4 release 一致性 / D5 结构），exit=0（在本提交的干净检出上复跑）。
- 登记口径：本报告已由 DOCS §三生成名录收录（B1 生成式：条目取自本文标题行、随文件落入自动入册）；数量账按 B1 新纪律不在 DOCS 头部写死，本线原手工回写计数已被生成口径取代。
- 提交构造：本线作业期间工作区有并行线未提交改动（B1 生成线与一份 README 正文改写），本提交以 HEAD 为基底只取索引节 hunk + 本报告构造，未带入任何并行线改动；并行线改动原样留在工作区待其各自提交。
