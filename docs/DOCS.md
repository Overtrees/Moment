# Moment 文档总索引（DOCS.md）

先按本页场景路由定位，再进原文；本页只留路由，不复述各册内容。分层：现行层（根目录与 `docs/`）· 证据层（`docs/reports/`，只作回溯）· 归档层（`docs/archive/`）。证据与归档份数认第三节生成名录（`docs/DOC-STANDARD.md` 7.7），散文不写死份数。

> 文档索引：本页即全仓总索引

**本文目录**

- [场景路由（只读清单）](#场景路由只读清单)

## 场景路由（只读清单）

新线接手先认场景，只读对应行；跨场景再加读。裁定查 [`docs/DECISIONS.md`](./DECISIONS.md)，规格查 [`docs/SPEC.md`](./SPEC.md)，自造词查 [`docs/GLOSSARY.md`](./GLOSSARY.md)，现行状态查 [`CONTEXT.md`](../CONTEXT.md)。

| 场景 | 只读 |
|---|---|
| 接管开发 | `CONTEXT.md`、`docs/WORKFLOW.md`、`DEVELOPMENT.md`、`ARCHITECTURE.md` |
| 改编辑器 | `CONTEXT.md` 红线、`DESIGN.md` 四、`DEVELOPMENT.md` 一/三、`docs/SPEC.md` 编辑面、`docs/EDITOR-COVERAGE-CENSUS.md` |
| 设计与形态 | `DESIGN.md`、`PLATFORM.md`、`docs/SPEC.md` |
| 出包 | `docs/WORKFLOW.md` 三章、`docs/GATES.md` 四章、`docs/CHAINS.md` 8.1/8.6/8.7 |
| 部署 Web | `docs/WORKFLOW.md` 3.9、`docs/GATES.md` 5.3、`docs/CHAINS.md` 8.2、`docs/WEB.md`、`TESTING.md` |
| 验证判定 | `docs/GATES.md` 4.6、`DEVELOPMENT.md` 三、`TESTING.md` |
| 发版 | `docs/WORKFLOW.md` 3.2/3.8、`CHANGELOG.md` 当前版条、`docs/DECISIONS.md` |
| 诊断 | `DEVELOPMENT.md` 一.2、`docs/CHAINS.md` 8.3、`docs/CHAINS-DIAG.md` 8.20、`docs/LESSONS.md`、`docs/LESSONS-PRESENT.md`、`docs/LESSONS-THEMES.md` 对应节 |
| 新增呈现面登记 | `docs/REGISTRY_CHECKLIST.md`（组版前硬门见 `DEVELOPMENT.md` R50） |
| 扩展与插件 | `docs/HOST-API-UPGRADE.md`、`docs/MCP-BRIDGE-UPGRADE.md`、`docs/UI-DRIVE-DESIGN.md`、`docs/PLUGIN-PROCESS-ISOLATION.md` |
| 宿主契约 | `bridge/contract/WEB-HOST.md`、`bridge/contract/PHASE3.md`、`bridge/contract/NET.md`、`bridge/contract/ATTACHMENT-HANDLES.md`、`bridge/contract/DECLARATIONS.md`（configLayout/preview/widget 声明） |
| 插件分发与官方件 | `bridge/plugins/INDEX.md`、`bridge/plugins/OFFICIAL.md` |
| AI 编排与社交接入 | `docs/AI-ORCHESTRATION.md`、`docs/SOCIAL-PLATFORMS.md` |
| 样式插件声明 | `docs/STYLE-DECLARATION.md`（公共单源）、`docs/BLOCK-LAYOUT.md`、`docs/CARD-LAYOUT.md`、`docs/CARD-LAYOUT.md`、`docs/NOTE-CARD-LAYOUT.md`、`docs/THEME-LAYOUT.md`、`docs/ICON-PACK.md`、`docs/EXPORT-THEME.md` |
| 系统面与实况 | `ARCHITECTURE.md` 六、`docs/THEME-LAYOUT.md` 岛面样式节、`docs/CONTINUED-PROCESSING.md` |
| 文档维护 | 本页、`docs/DOC-STANDARD.md` 七章、`docs/DECISIONS.md`；每日核销跑 `scripts/verify_docs.sh` 全门（含 D9/D10），外链探活以 `VERIFY_DOCS_EXTERNAL=1` 启用、失败登记不误报 |
| 用户向 | `docs/user/guide.md`、`docs/user/data-safety.md`、`docs/user/troubleshooting.md` 及英文版 `docs/user/guide.en.md`、`docs/user/data-safety.en.md`、`docs/user/troubleshooting.en.md` |
| 门面与社区 | `README.md`、`README.en.md`、`docs/WEB.md`、`CONTRIBUTING.md`、`SECURITY.md`、`THIRD_PARTY_NOTICES.md` |
| 阶段回顾与主题追溯 | `docs/archive/audit-history.md`、第三节生成名录（逐件认 `docs/reports/INDEX.md` 与 `docs/archive/INDEX.md`，如 `docs/reports/v1.4.md`）；现行口径以根规范为准 |

## 三、历史归档：docs/reports/（12 份）与 docs/archive/（4 份）

> **本节由脚本生成，勿手改。** 生成命令：`python3 scripts/gen_docs_index.py`（生成纪律见 `docs/DOC-STANDARD.md` 第七章 7.7）；`scripts/verify_docs.sh` 的 D3 对本节计数与链接形态逐字对账。

- 证据层 reports 12 份（版本合并文档）：逐件名录见 [`docs/reports/INDEX.md`](./reports/INDEX.md)。
- 归档层 archive 4 份（主题合并文档）：逐件名录见 [`docs/archive/INDEX.md`](./archive/INDEX.md)。现行口径以根规范为准，本层只作证据回溯。

## 处置账

处置账已迁 [`docs/archive/audit-history.md`](./archive/audit-history.md)，本页只留指针（本标题同时为第三节生成段的界标，生成纪律见 `docs/DOC-STANDARD.md` 7.7）。
