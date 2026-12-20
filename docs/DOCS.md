# Moment 文档总索引（DOCS.md）

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-20 · 定位：全仓 Markdown 总索引。· 事实源：文档分层与索引以本文为准；文档新增/改名/退役时更新。

全仓 Markdown 总目录：先按本页定位，再进原文。分层：现行层（根目录与 `docs/`）· 证据层（`docs/reports/`，只作回溯）· 归档层（`docs/archive/`）。份数以第三节生成名录为准（`DEVELOPMENT.md` 7.7），历史处置见文末处置账。

## 一、现行必读

接管开发按此顺序读，前四份读完即可独立推进（逐份
定位以各文档元信息「定位」为准，本节只作入口清单）：

- [`CONTEXT.md`](../CONTEXT.md)【双端】
- [`docs/WORKFLOW.md`](./WORKFLOW.md)【双端 · iOS 主线】
- [`DEVELOPMENT.md`](../DEVELOPMENT.md)【双端】
- [`ARCHITECTURE.md`](../ARCHITECTURE.md)【Web】
- [`DESIGN.md`](../DESIGN.md)【双端 · 同规异法】
- [`PLATFORM.md`](../PLATFORM.md)【双端治理】
- [`CHANGELOG.md`](../CHANGELOG.md)【双端】
- [`TESTING.md`](../TESTING.md)【Web】
- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md)【双端】
- [`README.md`](../README.md)【双端】
- [`docs/DOCS.md`](./DOCS.md)【双端】

## 二、按主题查阅

### 用户向（使用者读，说人话、无内部代号）

- [`docs/user/guide.md`](./user/guide.md) — 使用说明：记笔记与块编辑、卡片与图片、搜索、双栏、单篇导出、设置项与备份迁移入口。
- [`docs/user/data-safety.md`](./user/data-safety.md) — 数据安全：数据只存本机、无云端同步的现状、ZIP 备份保全与整包替换口径、会丢数据的操作红线。
- [`docs/user/troubleshooting.md`](./user/troubleshooting.md) — 故障自救：救援层入口与修复启动边界、iOS 闪退处置、找开发者时要带的诊断与信息。
- [`README.en.md`](../README.en.md) — 英文版 README：与中文版同结构、按现行事实写，中英互链。

### 阶段回顾

- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 六期阶段回顾合册（2026-11-21→12-19）：事实脊柱、定案口径与未闭环清单；正文不回改，现行状态以 `CONTEXT.md` 为准。

### 主题链（reports 内按链查，结论先行）

查链先读链尾结论与现行承接点，过程条目只在追溯时翻（版本文档内按线名查）：

- **MD 双态与菜单**：`v0.9.md` 双态整批与逐项普查；现行口径 `DESIGN.md` 四。
- **游程呈现**：`v0.9.md`；教训 `DEVELOPMENT.md` 六章 35–37。
- **导出保真**：`v0.9.md`、`v1.3.md`、`v1.4.md`；现行口径 `DESIGN.md` 一、五。
- **工具栏与键盘**：`release-0.9.md`、`v1.3.md`；机制全账 `docs/WORKFLOW.md` 8.18/8.19，红线 R53/R54。
- **重构波次与数据面**：`docs/archive/retrospect.md` 二节；现行口径 `DEVELOPMENT.md` 二、`ARCHITECTURE.md` 三。
- **行内原子与物化身份**：回顾三节；现行口径 `DEVELOPMENT.md` 六·物化身份保真。
- **搜索与大屏形态**：`v1.0.md`、`v1.1.md`；现行口径 `DESIGN.md` 四、五。
- **探针与门禁**：`TESTING.md`、`docs/WORKFLOW.md` 8.13/8.17/8.21；教训 `DEVELOPMENT.md` 六章 47–96。
- **已归档链**（开屏/状态栏/标题胶囊/斜杠/自检等）：`docs/archive/` 对应主题文档，现行口径见各主题承接规范。

### 工程治理（清单与门禁）

- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md) — 新增呈现面登记清单：全仓登记册（I5/MD64/AX218/DiagCoverage/锁号/种子/手势页/桥面 + Web §54/§8）收敛单点，功能线派单与报告逐项引用打勾；组版合流前硬门见 DEVELOPMENT.md R50。【双端】
- 教训沉淀合并落点：A 线 lessons 46 条已并入 `DEVELOPMENT.md` 第六章 51–96（主题锚点保留），原稿打包 `docs/archive/docs-governance.md`；红线盘点 A 类 16 条已入红线总册 R53–R57 与正文，B 类 5 条登记待裁定，原稿打包 `docs/archive/docs-governance.md`。

### 存储 Worker（SQLite 接入专题）【Web】

SQLite 三阶段接入（构建 spike、Worker 桥切换、双写对账观察期）已精简并入 [`ARCHITECTURE.md`](../ARCHITECTURE.md) 三·SQLite 接入演进与版本配对（线 BF，2026-12-20）；测试站真机复核六步见 [`TESTING.md`](../TESTING.md) 三·存储测试站真机复核。

### 技术验证（spike）与模块内说明

- patched accord 工具链与图标 Assets.car 编译：版本账与构建法见 [`docs/WORKFLOW.md`](./WORKFLOW.md) 2.3，图标资产口径见 [`DESIGN.md`](../DESIGN.md) 三·iOS 应用图标与开屏资产（线 BF 精简并入）。
- iOS 阶段 1 spike 工具链禁区（@State、List+Section、导航/转场口径）：见 [`docs/WORKFLOW.md`](./WORKFLOW.md) 4.3（spike 代码已退役删除，禁区口径为现行规则）。
- 迁移通道回归语料（测试夹具）来源与脱敏口径：见 [`TESTING.md`](../TESTING.md) 三·迁移语料夹具。

### 历史链归档（docs/archive/）

已结历史链按主题精简合并（每主题一份、每条一句话），名录见第三节归档组与 `docs/archive/INDEX.md`；现行口径以根规范为准。

### 原版参照

原版工程与视觉规范已降级证据层（`v0.9.md`），现行内容已并入 `DESIGN.md`。

## 三、历史归档：docs/reports/（7 份）与 docs/archive/（26 份）

> **本节由脚本生成，勿手改。** 生成命令：`python3 scripts/gen_docs_index.py`（生成纪律见 `DEVELOPMENT.md` 第七章 7.7）。新报告只需把文件落入 `docs/reports/` 对应版本文档再跑一次生成即入册；`scripts/verify_docs.sh` 的 D3 对本节与生成结果逐字对账。

按文件名前缀分组。每组先给用途，组内逐份列文件名与一句话用途（= 各报告标题行原文，不再二次手写）。全量覆盖，不遗漏。报告结论状态随名录标注：被取代者标「→取代」指向承接报告，历史证据标「（历史证据）」（头注格式见 `DEVELOPMENT.md` 7.9）。

### 版本合并文档（7 份）

过程报告按迭代版本合并（2026-12-20 线 BD）：每版本一份，含各版出包账节与线报告精简条目；新线收口即时追加进当前版本文档，不再一线一文件。

- `INDEX.md` — docs/reports 版本合并索引
- `v0.9.md` — v0.9 版本报告合并（0.9.x 迭代期（2026-11-21 – 2026-12-09））（历史证据）
- `v1.0.md` — v1.0 版本报告合并（1.0.x（2026-12-09 – 12-11））（历史证据）
- `v1.1.md` — v1.1 版本报告合并（1.1.x（2026-12-12 – 12-13））（历史证据）
- `v1.2.md` — v1.2 版本报告合并（1.2.0（2026-12-14））（历史证据）
- `v1.3.md` — v1.3 版本报告合并（1.3.x（2026-12-14 – 12-19））（历史证据）
- `v1.4.md` — v1.4 版本报告合并（1.4.x（2026-12-19 – ，含 1.4.1/192 与 193 在跑线））（历史证据）

### docs/archive/ — 归档打包（26 份）

已执行完毕的历史链按主题精简合并（2026-12-20 线 BD）：每主题一份合并文档、每条一句话，原始文件已删除、git 历史可溯；总索引见 docs/archive/INDEX.md。现行口径以根规范为准，本层只作证据回溯。

- `INDEX.md` — docs/archive 总索引
- `audit-batches.md` — 归档主题：audit-batches（精简合并）
- `audit-full-parts.md` — 归档主题：audit-full-parts（精简合并）
- `bg.md` — 归档主题：bg（精简合并）
- `bridge.md` — 归档主题：bridge（精简合并）
- `ci-gates.md` — 归档主题：ci-gates（精简合并）
- `deploy-web.md` — 归档主题：deploy-web（精简合并）
- `diagnose.md` — 归档主题：diagnose（精简合并）
- `docs-governance.md` — 归档主题：docs-governance（精简合并）
- `editor-tap.md` — 归档主题：editor-tap（精简合并）
- `gallery.md` — 归档主题：gallery（精简合并）
- `gesture-avatar.md` — 归档主题：gesture-avatar（精简合并）
- `godfile-split.md` — 归档主题：godfile-split（精简合并）
- `hashtag.md` — 归档主题：hashtag（精简合并）
- `landing.md` — 归档主题：landing（精简合并）
- `release-0.9.md` — 0.9.x 旧版本流水（归档合并）
- `repay.md` — 归档主题：repay（精简合并）
- `retrospect.md` — 归档主题：retrospect（精简合并）
- `seed.md` — 归档主题：seed（精简合并）
- `selftest.md` — 归档主题：selftest（精简合并）
- `slash.md` — 归档主题：slash（精简合并）
- `splash.md` — 归档主题：splash（精简合并）
- `statusbar.md` — 归档主题：statusbar（精简合并）
- `title-capsule.md` — 归档主题：title-capsule（精简合并）
- `undo.md` — 归档主题：undo（精简合并）
- `weather.md` — 归档主题：weather（精简合并）

## 处置账（精简版）

- **2026-12-02**：现行层瘦身（原版两文档降级证据层）；六链打包入 archive；《教训沉淀》并入 `DEVELOPMENT.md` 六章；本页新建。
- **2026-12-06**：沉淀补齐与 README 修正；零引用过程件删 8 份；八链打包（74 份）；主干合并批（main 为双端真源）；开屏链打包。
- **2026-12-16**：12 链打包 154 份、删 3 份、合并 1 组；现行层修复 13 份；lessons 46 条并入六章 51–96，红线 R53–R57 入册。
- **2026-12-20**：六条红线入 `CONTEXT.md` 单一真源、其余纪律按作用分发（线 BB/BC）；reports 684 份按版本合并为 7 份、archive 约 318 份合并为 26 份（线 BD）；散文档 11 份并入真源（线 BF）；13 份现行规范去重、`PUSH.md` 删除（线 BE）；spike 代码退役（线 BH）；现行文档头部精简（线 BI）。

逐份处置明细见 `docs/archive/docs-governance.md` 与 `docs/reports/v1.4.md`。
