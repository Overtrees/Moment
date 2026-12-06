# 根目录文档命名统一（D8 落地，2026-12-02）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


> 依据：docs/archive/docs-governance/audit_docs_optimization_20261202.md 的 D8 条（根目录命名双轨）；用户 2026-12-02 裁定「根目录文档命名统一为一种风格」（选项点选确认）。本线只动命名及其引用，不改任何文档内容（D1/D3 等内容修复不在本线范围）。

## 一、风格定版与判据

审计 D8 原建议为「默认不动、列为待裁」，用户已裁统一，故按任务书判据定版：

- 存量多数形态：根目录现行文档共 9 份，其中英文名 6 份（README.md、README.en.md、CONTEXT.md、CHANGELOG.md、TESTING.md、PUSH.md），且均为全大写单词式；中文名仅 3 份。
- 统一目标风格 = 与多数派一致的全大写英文名。新名取原文档题名的语义等值词，不新造概念词。

## 二、改名映射表（git mv 保历史）

| 旧名 | 新名 | 题名对照 |
|---|---|---|
| 开发规范.md | `DEVELOPMENT.md` | 《Moment（此刻）开发规范 — Rust 版》 |
| 架构设计.md | `ARCHITECTURE.md` | 《Moment（此刻）架构设计 — Rust 版结构与流向》 |
| 设计规范.md | `DESIGN.md` | 《Moment（此刻）设计规范 — Rust 版 UI/UX 口径沉淀》 |

三份文件的 H1 中文题名与正文内容逐字未动——改的只是文件名。改名后根目录 9 份文档全部为英文名，双轨消除。

## 三、引用更新账

- 更新口径：凡带 .md 后缀的路径形引用（Markdown 链接目标、反引号路径、行内路径提及）一律改指新名——此面同时是 verify_docs 的 D1（链接完整性）/ D2（反引号引用）机械校验面，留旧名即门禁判红，故历史报告内的路径形引用也同步改指（仅改路径字面，叙述正文逐字不动）。
- 计数：替换前 git grep 实测带后缀旧名共 113 处，替换后残留 0 处。涉及文件 18 份：3 份改名文件自身（文首导航行互指）、根目录 README.md / README.en.md / CONTEXT.md / CHANGELOG.md、docs/DOCS.md、docs/WORKFLOW.md、docs/retrospect-2026-11-21-27.md，及 docs/reports 内 5 份（audit_docs_coverage_20261202、fix_diag_cap_2000、fix_sqlite_caliber_restore、plan_native_rescue、release_0.9.65）。
- 仓外引用面排查：~/workspace/custom-skills 技能文档与家目录注入文件（AGENTS.md 等）均无对三份旧名的路径形引用，零改动。
- DOCS.md 索引：根现行层三条条目已随替换改指新名；本报告已登记入 DOCS 的 fix_* 组。

## 四、保留史述清单（判据 + 逐处）

保留判据：不带 .md 后缀、以《》书名号或概念名形式出现的提及，指文档的中文题名或概念本身（如「开发规范六条」），不是文件路径引用；文件改名不改题名，故保留。逐处如下：

现行层（10 处）：

- CONTEXT.md:18 《设计规范》；:55 见开发规范第四节；:90 标题「红线速查（全文见开发规范）」；:112 《设计规范》/以设计规范为准。
- README.md:25 《设计规范》；:152 规格口径以《设计规范》为准。
- docs/WORKFLOW.md:285 开发规范第四节；:466 开发规范六条；:469 「开发规范与红线」节名。
- docs/DOCS.md:304 audit_specs_report 条目描述「开发规范文档盘点」（指该审计的主题，非路径）。

证据层（历史报告与回顾，原文叙述，整类保留）：docs/reports 下 audit_full_2026-11-27、audit_parity_rust_vs_original、audit_specs_report、engineering-notes、impl_rescue_r1、moment-visual-language、plan_web_native_block_compat、rename_to_moment、fix_diag_cap_2000（:40 行）、audit_docs_coverage_20261202（表格内题名列），及 docs/retrospect-2026-11-25-12-02、docs/retrospect-2026-11-21-27（:24/:165 的《》提及）内的裸名提及，均为当时叙述或题名引用，按判据保留。

另：未跟踪的 audit_docs_optimization_20261202.md（D8 出处报告）内以纯文本提及三份旧名，属审计现状盘点叙述，非链接/反引号引用，不触发 verify_docs 机械面，本线未动该文件。

## 五、验证

- 残留检查：git grep 三份旧名的带后缀形 = 0 处。
- verify_docs.sh 四项复跑结果见提交前账（D1 链接 / D2 引用 / D3 孤儿警告 / D4 release 一致性），全绿后方提交。

## 六、范围外观察（未动，报主线）

DOCS.md 头部与处置账称根目录现行 8 份，实测为 9 份（README.en.md 在册）——属 D3 类数字漂移、本线范围外（只动命名），留主线随内容修复线处置。
