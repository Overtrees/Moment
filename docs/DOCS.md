# Moment 文档总索引（DOCS.md）

先按本页定位，再进原文。分层：现行层（根目录与 `docs/`）· 证据层（`docs/reports/`，只作回溯）· 归档层（`docs/archive/`）。份数以第三节生成名录为准（`docs/DOC-STANDARD.md` 7.7），历史处置见文末处置账。

> 文档索引：本页即全仓总索引

**本文目录**

- [场景路由（只读清单）](#场景路由只读清单)
- [一、现行必读](#一现行必读)
- [二、按主题查阅](#二按主题查阅)
- [三、历史归档：docs/reports/（13 份）与 docs/archive/（26 份）](#三历史归档docsreports13-份与-docsarchive26-份)
- [处置账（精简版）](#处置账精简版)

## 场景路由（只读清单）

新线接手先认场景，只读对应行；跨场景再加读。裁定查 [`docs/DECISIONS.md`](./DECISIONS.md)，规格查 [`docs/SPEC.md`](./SPEC.md)，自造词查 [`docs/GLOSSARY.md`](./GLOSSARY.md)。

| 场景 | 只读 |
|---|---|
| 改编辑器 | `CONTEXT.md` 红线、`DESIGN.md` 四、`DEVELOPMENT.md` 一/三、`docs/SPEC.md` 编辑面 |
| 出包 | `docs/WORKFLOW.md` 三章、`docs/GATES.md` 四章、`docs/CHAINS.md` 8.1/8.6/8.7 |
| 部署 Web | `docs/WORKFLOW.md` 3.9、`docs/GATES.md` 5.3、`docs/CHAINS.md` 8.2、`docs/WEB.md` |
| 验证判定 | `docs/GATES.md` 4.6、`DEVELOPMENT.md` 三、`TESTING.md` |
| 发版 | `docs/WORKFLOW.md` 3.2/3.8、`CHANGELOG.md` 当前版条、`docs/DECISIONS.md` |
| 诊断 | `docs/GATES.md` 4.5、`docs/CHAINS.md` 8.3、`docs/CHAINS-DIAG.md` 8.20、LESSONS 三册对应节 |
| 文档维护 | 本页、`docs/DOC-STANDARD.md` 七章、`docs/DECISIONS.md`；每日核销跑 `scripts/verify_docs.sh` 全门（含 D9/D10），外链探活以 `VERIFY_DOCS_EXTERNAL=1` 启用、失败登记不误报 |

## 一、现行必读

接管开发按此顺序读，读完 CONTEXT、WORKFLOW、DEVELOPMENT、ARCHITECTURE 即可独立推进（逐份定位以各文档首节导语为准）：

- [`CONTEXT.md`](../CONTEXT.md)【双端】
- [`docs/WORKFLOW.md`](./WORKFLOW.md)【双端 · iOS 主线】
- [`DEVELOPMENT.md`](../DEVELOPMENT.md)【双端】
- [`ARCHITECTURE.md`](../ARCHITECTURE.md)【Web 专属】
- [`DESIGN.md`](../DESIGN.md)【双端 · 同规异法】
- [`PLATFORM.md`](../PLATFORM.md)【双端治理】
- [`CHANGELOG.md`](../CHANGELOG.md)【双端】
- [`TESTING.md`](../TESTING.md)【Web 专属】
- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md)【双端】
- [`README.md`](../README.md)【iOS 专属】
- [`docs/WEB.md`](./WEB.md)【Web 专属】
- [`docs/DECISIONS.md`](./DECISIONS.md)【双端 · 裁定日志】
- [`docs/SPEC.md`](./SPEC.md)【双端 · 产品规格】
- [`docs/GATES.md`](./GATES.md)【双端 · 质量门与运维】
- [`docs/CHAINS.md`](./CHAINS.md)、[`docs/CHAINS-DIAG.md`](./CHAINS-DIAG.md)【双端 · 可复用链路】
- [`docs/LESSONS.md`](./LESSONS.md)、[`docs/LESSONS-PRESENT.md`](./LESSONS-PRESENT.md)、[`docs/LESSONS-THEMES.md`](./LESSONS-THEMES.md)【双端 · 教训沉淀】
- [`docs/DOC-STANDARD.md`](./DOC-STANDARD.md)【双端 · 文档结构规范】
- [`docs/GLOSSARY.md`](./GLOSSARY.md)【双端 · 术语表】
- [`docs/MCP-BRIDGE-UPGRADE.md`](./MCP-BRIDGE-UPGRADE.md)【双端 · MCP 桥升级方案与阶段落地账】
- [`docs/HOST-API-UPGRADE.md`](./HOST-API-UPGRADE.md)【双端 · 宿主 API 裁定口径、分期与出口判据】
- [`docs/PLUGIN-PROCESS-ISOLATION.md`](./PLUGIN-PROCESS-ISOLATION.md)【iOS · 插件死循环进程隔离预研（远期）】
- [`docs/AI-ORCHESTRATION.md`](./AI-ORCHESTRATION.md)【双端 · AI 编排层契约】
- [`docs/SOCIAL-PLATFORMS.md`](./SOCIAL-PLATFORMS.md)【双端 · 社交平台接入盘点】
- [`docs/UI-DRIVE-DESIGN.md`](./UI-DRIVE-DESIGN.md)【iOS · 界面操控第四层权限设计】
- [`docs/STYLE-DECLARATION.md`](./STYLE-DECLARATION.md)【双端 · 样式声明公共模板（七册公共单源）】、[`docs/BLOCK-LAYOUT.md`](./BLOCK-LAYOUT.md)、[`docs/CARD-LAYOUT.md`](./CARD-LAYOUT.md)、[`docs/CARD-LAYOUT-HOSTS.md`](./CARD-LAYOUT-HOSTS.md)、[`docs/NOTE-CARD-LAYOUT.md`](./NOTE-CARD-LAYOUT.md)、[`docs/THEME-LAYOUT.md`](./THEME-LAYOUT.md)、[`docs/ICON-PACK.md`](./ICON-PACK.md)、[`docs/EXPORT-THEME.md`](./EXPORT-THEME.md)【双端 · 样式插件声明规格】
- [`docs/CONTINUED-PROCESSING.md`](./CONTINUED-PROCESSING.md)【iOS · 持续处理与实况呈现】
- [`docs/EDITOR-COVERAGE-CENSUS.md`](./EDITOR-COVERAGE-CENSUS.md)【双端 · 编辑面覆盖普查】
- [`CONTRIBUTING.md`](../CONTRIBUTING.md)、[`SECURITY.md`](../SECURITY.md)【双端 · 社区健康】
- `bridge/contract/`（WEB-HOST/PHASE3/NET/ATTACHMENT-HANDLES）【双端 · 宿主 API 契约】、`bridge/plugins/INDEX.md`【分发规范】、`bridge/plugins/OFFICIAL.md`【官方件账】
- [`docs/DOCS.md`](./DOCS.md)【双端】

## 二、按主题查阅

### 用户向（使用者读，说人话、无内部代号）

- [`docs/user/guide.md`](./user/guide.md) — 使用说明：记笔记与块编辑、卡片与图片、搜索、双栏、单篇导出、设置项与备份迁移入口。
- [`docs/user/data-safety.md`](./user/data-safety.md) — 数据安全：数据只存本机、无云端同步的现状、ZIP 备份保全与整包替换口径、会丢数据的操作红线。
- [`docs/user/troubleshooting.md`](./user/troubleshooting.md) — 故障自救：救援层入口与修复启动边界、iOS 闪退处置、找开发者时要带的诊断与信息。
- 英文版：[`docs/user/guide.en.md`](./user/guide.en.md)、[`docs/user/data-safety.en.md`](./user/data-safety.en.md)、[`docs/user/troubleshooting.en.md`](./user/troubleshooting.en.md)，与中文版同口径。
- [`README.en.md`](../README.en.md) — 英文版 README【iOS 专属】：与中文版同结构、按现行事实写，中英互链；Web 版门面见 [`docs/WEB.md`](./WEB.md)【Web 专属】。

### 阶段回顾

- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 阶段回顾精简条目（2026-11-21→12-19）；正文不回改，现行状态以 `CONTEXT.md` 为准。

### 主题链

查链先读链尾结论与现行承接点，过程条目只在追溯时翻（版本文档内按线名查）：

- **MD 双态与菜单**：`v0.9.md` 双态整批与逐项普查；现行口径 `DESIGN.md` 四。
- **游程呈现**：`v0.9.md`；教训 `docs/LESSONS-PRESENT.md` 六章 35–37。
- **导出保真**：`v0.9.md`、`v1.3.md`、`v1.4.md`；现行口径 `DESIGN.md` 一、五。
- **工具栏与键盘**：`release-0.9.md`、`v1.3.md`；机制全账 `docs/CHAINS-DIAG.md` 8.18/8.19，红线 R59/R54。
- **重构波次与数据面**：`docs/archive/retrospect.md` 二节；现行口径 `DEVELOPMENT.md` 二、`ARCHITECTURE.md` 三。
- **行内原子与物化身份**：回顾三节；现行口径 `docs/LESSONS-THEMES.md` 六·物化身份保真。
- **搜索与大屏形态**：`v1.0.md`、`v1.1.md`；现行口径 `DESIGN.md` 四、五。
- **探针与门禁**：`TESTING.md`、`docs/CHAINS.md` 8.13、`docs/CHAINS-DIAG.md` 8.17/8.21；教训 `docs/LESSONS-PRESENT.md` 六章 47–50 与 `docs/LESSONS-THEMES.md` 51–96。

### 工程治理（清单与门禁）

- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md) — 新增呈现面登记清单：全仓登记册（I5/MD64/AX218/DiagCoverage/锁号/种子/手势页/桥面 + Web §54/§8）收敛单点，功能需求派单与报告逐项引用打勾；组版前硬门见 DEVELOPMENT.md R50。【双端】
- 教训与红线盘点原稿见 `docs/archive/docs-governance.md`；现行落点见 LESSONS 三册六章与红线总册。

### 存储 Worker（SQLite 接入专题）【Web】

SQLite 接入演进与版本配对见 [`ARCHITECTURE.md`](../ARCHITECTURE.md) 三；测试站真机复核见 [`TESTING.md`](../TESTING.md) 三。

### 技术验证（spike）与模块内说明

- patched accord 工具链与图标 Assets.car 编译：版本账与构建法见 [`docs/WORKFLOW.md`](./WORKFLOW.md) 2.3，图标资产口径见 [`DESIGN.md`](../DESIGN.md) 三·iOS 应用图标与开屏资产。
- iOS 阶段 1 spike 工具链禁区（@State、List+Section、导航/转场口径）：见 [`docs/GATES.md`](./GATES.md) 4.3（禁区口径为现行规则）。
- 迁移通道回归语料（测试夹具）来源与脱敏口径：见 [`TESTING.md`](../TESTING.md) 三·迁移语料夹具。

### 原版参照

原版参照见 `v0.9.md`（证据层）；现行口径见 `DESIGN.md`。

## 三、历史归档：docs/reports/（12 份）与 docs/archive/（26 份）

> **本节由脚本生成，勿手改。** 生成命令：`python3 scripts/gen_docs_index.py`（生成纪律见 `docs/DOC-STANDARD.md` 第七章 7.7）；`scripts/verify_docs.sh` 的 D3 对本节计数与链接形态逐字对账。

- 证据层 reports 12 份（版本合并文档）：逐件名录见 [`docs/reports/INDEX.md`](./reports/INDEX.md)。
- 归档层 archive 26 份（主题合并文档）：逐件名录见 [`docs/archive/INDEX.md`](./archive/INDEX.md)。现行口径以根规范为准，本层只作证据回溯。

## 处置账

处置账已迁 [`docs/archive/docs-governance.md`](./archive/docs-governance.md)，本页只留指针。
