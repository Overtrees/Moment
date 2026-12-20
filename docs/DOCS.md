# Moment 文档总索引（DOCS.md）

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-16
> 定位：全仓 Markdown 总索引：三级分层定位与处置账。
> 事实源：文档分层与索引以本文为准；更新触发：任何文档新增、改名或退役时。


> 全仓 Markdown 的总目录：先按本页三级定位，再进原文。
> 盘点口径：全仓 Markdown 按三级分层——根目录现行、`docs/` 现行（本页 + WORKFLOW + 五期阶段回顾 + 用户向 3 份）、模块内现行说明、`docs/reports/` 证据层、`docs/archive/` 归档层。**份数不在本文头部写死**（判据：头部散文写死份数曾三现漂移——根目录 8/9/10 份、全仓 457→470→472）；证据层与归档层的份数以第三节生成名录的节/组标题为准（脚本生成、随文件增减自动跟随，生成纪律见 `DEVELOPMENT.md` 第七章 7.7），历史时点的数量账与每笔处置见文末处置账。覆盖排查见 `docs-governance.md`；结构治理批的逐份账见 `docs-governance.md`。
> reports 是历史证据层：原则上不删原文、不改原文；结论以根规范与本页分级为准，reports 只作证据回溯。

## 一、现行必读

接管开发按此顺序读，前四份读完即可独立推进：

- [`CONTEXT.md`](../CONTEXT.md) — 项目全景与现状一页纸：是什么、双端状态、地址与现行戳、文档缺口。【双端】
- [`docs/WORKFLOW.md`](./WORKFLOW.md) — 全链路工作流交接手册：双机分工、日常定向与出包门分层、落码→传包→冒烟→取包→推送命令链、质量门、运维面与可复用链路（含 8.15 大批量任务多代理并行 + 动态补位批处理机制）。【双端 · iOS 主线】
- [`DEVELOPMENT.md`](../DEVELOPMENT.md) — 开发纪律正文与红线真源索引：六条红线正文在 CONTEXT.md、设计定案在 DESIGN.md、流程纪律在 docs/WORKFLOW.md，本册只作索引与开发纪律正文（数据与存储、测试、多人/同步边界）。**含「教训沉淀」章节（原《教训沉淀》独立文件已合并入本文，不再单列）**——已实证的坑（现象→根因→规矩）查该章节。【双端】
- [`ARCHITECTURE.md`](../ARCHITECTURE.md) — Rust 版结构与流向：scheme-B 总体架构、运行单元、数据架构与模块接缝。【Web】
- [`DESIGN.md`](../DESIGN.md) — 已定案 UI/UX 口径及出处：浮层、图标、编辑器、列表与图片、存储呈现。【双端 · 同规异法】
- [`PLATFORM.md`](../PLATFORM.md) — 平台区分总则【双端治理】：议题先问三件事定同治/同规异法/分治，附现行 28 议题盘点表与文档标注规范。
- [`CHANGELOG.md`](../CHANGELOG.md) — 版本账：Rust 版生产里程碑、iOS 原生版里程碑与原版版本史。【双端】
- [`TESTING.md`](../TESTING.md) — Rust Web 回归测试矩阵与现行守门清单（日常按改动点与联动消费方分流，Web 入口 `tests/run_scenarios.sh`，iOS MCP 测试桥入口 `tests/run_ios_scenarios.sh`；全套与静态门）。【Web】
- [`PUSH.md`](../PUSH.md) — 跳转页：推送流程已并入 WORKFLOW 3.7，钥匙串规矩见 WORKFLOW 2.4。【双端 · 同治】
- [`README.md`](../README.md) — 项目门面与文档索引：在线体验入口、特性与上手说明。【双端】
- [`docs/DOCS.md`](./DOCS.md) — 本页：全量文档总索引与处置账。【双端】

## 二、按主题查阅

### 用户向（使用者读，说人话、无内部代号）

- [`docs/user/guide.md`](./user/guide.md) — 使用说明：记笔记与块编辑、卡片与图片、搜索、双栏、单篇导出、设置项与备份迁移入口。
- [`docs/user/data-safety.md`](./user/data-safety.md) — 数据安全：数据只存本机、无云端同步的现状、ZIP 备份保全与整包替换口径、会丢数据的操作红线。
- [`docs/user/troubleshooting.md`](./user/troubleshooting.md) — 故障自救：救援层入口与修复启动边界、iOS 闪退处置、找开发者时要带的诊断与信息。
- [`README.en.md`](../README.en.md) — 英文版 README：与中文版同结构、按现行事实写，中英互链。

### 阶段回顾

- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 2026-11-21→27 高密度迭代周的阶段回顾：事实脊柱、定案口径与该周 reports 索引。
- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 2026-11-25→12-02 阶段回顾：Web 与 iOS 分章按主题归并（定因/机制/断言锁编号），衔接上期。
- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 2026-12-02→03 阶段回顾（consolidate 汇总入册）。
- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 2026-12-03→06 阶段回顾：Web 批一至批七、原生 0.9.103→0.9.125、MD 双态与游程呈现（回顾截稿时双态尚未部署；其后部署与 0.9.126 以 `CONTEXT.md` / `CHANGELOG.md` 为准，回顾正文不回改）。承接注：本期正文「承上期」指向 11-25→12-02 期，12-02→03 期为过渡小期、承接以该期为据（正文不回改，索引层在此补记）。
- [`docs/archive/retrospect.md`](./archive/retrospect.md) — 2026-12-07→16 阶段回顾：重构波次全量落地、行内原子全型混排、键盘避让/白角/盖层三轮根治、版本线 0.9.127→1.3.7/187 预备；第十节冲突更正清单、第十一节未闭环。
- [`docs/retrospect-2026-12-17-19.md`](./retrospect-2026-12-17-19.md) — 2026-12-17→19 阶段回顾：白角双条件定案交付 188、189 出包与真机终判、十四线收口合入 1.3.9/190、导出三格式根治、CI 假红治理与记忆文档体系重构启动；逐线对账表在第五节。
- 前五期（2026-11-21→12-16）已归档至 [`docs/archive/retrospect/`](./archive/retrospect.md)（2026-12-19 移入，正文不回改；上列五条链接已改指归档址）。

### 主题链（reports 内按链查，结论先行）

证据层按主题成链；查一条链先读链尾结论报告与长期文档承接点，过程报告只在追溯时翻。已结链定期打包入 `docs/archive/`（见下「历史链归档」），在途链留在 reports：

- **MD 双态与菜单**：原生 `v0.9.md`（双态整批）→ `v0.9.md`（逐项普查）→ `v0.9.md`（hashtag 蓝字形、拾起打磨）；Web `v0.9.md` → `v0.9.md` → `v0.9.md`（已部署）；待办翻勾 / 分割线 / 块级公式 / AL-7 见 `release-0.9.md` 与 `deploy-web.md`。现行口径 `DESIGN.md` 编辑器节。
- **游程呈现**：`v0.9.md` → `v0.9.md`；教训入 `DEVELOPMENT.md` 六章 35–37。Web S5 运行面仍未全结，见 `CONTEXT.md`。
- **导出保真**：`v0.9.md` → `v0.9.md` → `v0.9.md`；圆勾选与 MIME 嗅探见 `release-0.9.md`；PDF 自绘阶段二 2026-12-07 全链路通、单长页一页合成 12-09 落地（iOS 面真机终判未报）。
- **工具栏与键盘停靠**：`release-0.9.md`；教训入 `DEVELOPMENT.md` 六章 41/43。
- **Web 合流 / 部署批**：12-06 前部署批已打包 `docs/archive/deploy-web/`；现行生产戳 `1689723aca`（2026-12-16，账见 `v1.3.md`）；版本账 `CHANGELOG.md`。
- **主干合并**：2026-12-06 起 `main` 为双端真源；处置账见文末「主干合并批」；现行状态 `CONTEXT.md`。
- **探针与门禁**：`v0.9.md`；日常分流与套马分诊见 `TESTING.md`；线上红分诊 / 锁面收口见 `docs/WORKFLOW.md` §8.13–8.14；教训 47–50 见 `DEVELOPMENT.md` 六章。
- **开屏**（已打包归档）：`docs/archive/splash/`（15 份 + INDEX）；现行口径 `CONTEXT.md` / `DESIGN.md`。
- **状态栏**（已打包归档）：`docs/archive/statusbar/`（链首 INDEX）；现行口径 `DESIGN.md`。
- **标题胶囊**（已打包归档）：`docs/archive/title-capsule/`（链首 INDEX）；现行口径 `DESIGN.md` 编辑器节。
- **重构波次与数据面（12-07→09）**：Phase 0–4 与波次 1/2 全量落地、纯 SQLite 默认切换、附件无上限与真流式；结论报告 `docs/archive/retrospect.md` 第二节，现行口径 `DEVELOPMENT.md` 二、`ARCHITECTURE.md` 三。
- **行内原子与物化身份（12-09→14）**：引用/callout 一期→短代码二期→全型原子化（除表格）、混排物化与 I1–I5 身份链；链尾结论见回顾第三节，现行口径 `DEVELOPMENT.md` 六·物化身份保真、六·选区锚单源。
- **键盘系统（12-11→17）**：避让落定补推已入 188（`v1.3.md` 为 Web 同族结论报告）、白角采样面+链双通定案且 188 真机终判通过（2026-12-17 日志 11 行 coverage=repr-surface、src 三路对账）、启动盖层已定因根治；可复用机制全账入 `docs/WORKFLOW.md` 8.18（采样模型/双条件/三点收敛/判别/门禁/禁区）、8.19 避让链，现行口径 `DEVELOPMENT.md` 一.20–一.21（R53/R54）；事件证据链 `v1.3.md`。
- **搜索与大屏形态（12-09→13）**：搜索形态分流 `v1.0.md`、顶栏动态尺寸 `v1.1.md`、MD 样式融合 `v0.9.md`；现行口径 `DESIGN.md` 四。
- **探针与门禁演进（12-07→16）**：分级口径（L1 常开/L2 锁一致/L3 按需）、云端拼音三层 `v1.3.md`、verify_live 37/37；现行口径 `TESTING.md`、`docs/WORKFLOW.md` 8.17/8.21、教训 51–96 见 `DEVELOPMENT.md` 六章。

### 工程治理（清单与门禁）

- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md) — 新增呈现面登记清单：全仓登记册（I5/MD64/AX218/DiagCoverage/锁号/种子/手势页/桥面 + Web §54/§8）收敛单点，功能线派单与报告逐项引用打勾；组版合流前硬门见 DEVELOPMENT.md R50。【双端】
- 教训沉淀合并落点：A 线 lessons 46 条已并入 `DEVELOPMENT.md` 第六章 51–96（主题锚点保留），原稿打包 `docs/archive/docs-governance.md`；红线盘点 A 类 16 条已入红线总册 R53–R57 与正文，B 类 5 条登记待裁定，原稿打包 `docs/archive/docs-governance.md`。

### 存储 Worker（SQLite 接入专题，rust/apps/storage-worker/）【Web】

- `PHASE2_REPORT.md` — SQLite 接入阶段二报告：Worker 桥切换口径与迁移演练结果。
- `PHASE3_DESIGN.md` — 阶段三设计定案稿：双写对账观察期策略与正式切换判据。
- `PHASE3_REPORT.md` — 阶段三落地报告：双写对账实现、基线对齐与部署结果。
- `DEVICE_GATE_CHECKLIST.md` — SQLite 测试站真机检查清单（独立测试站，与正式版数据互不相通）。

### 技术验证（spike）与模块内说明

- [`rust/apps/ios/tools/accord/README.md`](../rust/apps/ios/tools/accord/README.md) — patched accord 工具链真源：Assets.car 合并形态依赖的一行 patch 版本账与可复现构建法（2026-12-16 补登记）。

- `SPIKE.md`（rust/apps/ios/spike/）— iOS 阶段 1 spike：Web 壳与原生壳双路对比与三判据试法。
- `SPIKE_REPORT.md`（rust/apps/sqlite-spike/）— SQLite 接入阶段一构建 spike：路线 ①′ 能构建、能跑、能落盘的实测。
- `README.md`（rust/apps/ios/app/icon-src/）— 图标与开屏静态帧的唯一真源说明：Assets.car 编译输入与回填流程。
- `README.md`（rust/crates/core/tests/fixtures/）— 迁移通道回归语料（测试夹具）的来源与脱敏口径。

### 历史链归档（docs/archive/，按链打包）

已执行完毕的历史链 2026-12-02 起按链打包入 `docs/archive/<链名>/`，链首 `INDEX.md` 为链索引（链内清单 + 沿革），全量名录见第三节归档组：

- `docs/archive/selftest/` — UI 自检驱动与覆盖矩阵链（方案 / U0 / U1 / 覆盖矩阵 / U2·U3·U5 / U4a / U4b）；现行守门清单见 `TESTING.md`。
- `docs/archive/slash/` — 斜杠菜单审计→确诊→根治链；现行口径见 `DESIGN.md` 编辑器节与 `TESTING.md` 斜杠探针行。
- `docs/archive/audit-batches/` — 全面排查/修复批次链（排查批 C/D/F、审计批 3/4/6、修复批 J2/K）。
- 另三链挂在其主题文档：上帝文件拆分链 `docs/archive/godfile-split/`（`DEVELOPMENT.md` 一.12）、总落码清单 `docs/archive/landing/`（`CONTEXT.md`）、MCP 桥 M1–M3 链 `docs/archive/bridge/`（`docs/WORKFLOW.md` 5.4）。
- 2026-12-06 打包批新增八链：`docs/archive/statusbar/`（状态栏字色 12 份）、`docs/archive/title-capsule/`（标题胶囊 15 份）、`docs/archive/undo/`（撤销 7 份）、`docs/archive/seed/`（种子集 8 份）、`docs/archive/docs-governance/`（2026-12-02 文档治理 13 份）、`docs/archive/ci-gates/`（CI 门禁 4 份）、`docs/archive/gallery/`（画廊添加 5 份）、`docs/archive/weather/`（天气 10 份），链首各留 `INDEX.md`。
- 2026-12-16 处置批新增八链：`docs/archive/release-legacy/`（0.9.x 版本账 87 份）、`docs/archive/bg/`（背景 17 份）、`docs/archive/deploy-web/`（Web 部署 10 份）、`docs/archive/diagnose/`（确诊 9 份）、`docs/archive/hashtag/`（标签 8 份）、`docs/archive/repay/`（补丁债 5 份）、`docs/archive/gesture-avatar/`（手势头像 4 份）、`docs/archive/editor-tap/`（编辑点按 4 份）；`docs/archive/audit-full-parts/` 补 INDEX 并并入 audit_full 族 7 份；weather/landing/docs-governance 各补入 1 份。现行口径承接点见各链 INDEX。

### 原版参照（已降级证据层，见文末处置账）

- 原版工程与视觉规范已移入 `docs/reports/` 证据层（`v0.9.md`、`v0.9.md`，见「其他单件 / 小组」组），不再平级列为现行参照；现行口径以根规范为准，视觉规范的现行内容已并入 `DESIGN.md`。

<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
<<<<<<< HEAD
>>>>>>> fix/web-line-gap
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

## 处置账（2026-12-02 本轮盘点）

- **reports 原文：保留（现 432 份），删除 0**——历史证据层，原文不改写（本轮仅 release_0998 改名一笔，见覆盖排查报告）。
- **现行层瘦身（2026-12-02 数量梳理，追加处置）：** `v0.9.md` 与 `v0.9.md` 两份原版文档已自 `docs/` 降级移入 `docs/reports/` 证据层（前者现行内容已并入 `DESIGN.md` §一/§五，后者仍有效语义已由现行规范承接），全仓指针（README / CONTEXT / 本页 / 设计规范出处）同步改指；`docs/reports/audit_parts/` 五份分片整组移入 `docs/archive/audit-full-parts/` 打包收纳。整理后现行层 = 根 8 份 + `docs/` 4 份 + 模块内 8 份。
- **建议归档候选：已执行（2026-12-02，用户裁定）。** 上条候选整批按链打包入 `docs/archive/`（godfile-split / landing / selftest / bridge / slash / audit-batches 六链共 38 份，链首各留 `INDEX.md`），每条链已挂到对应现行文档（DEVELOPMENT 一.12 / CONTEXT / WORKFLOW 5.4 / 本页第二节），README 两版未加。归档账原文 archive_docs_batch_20261202.md 已于 2026-12-06 精简批删除（结论即本账）；候选原始清单见 `docs-governance.md` 第九节。
- **《教训沉淀》合并：已落（2026-12-02，用户裁定）。** 原独立文件《教训沉淀》已并入 `DEVELOPMENT.md` 第六章「教训沉淀」（按主题分 6.1–6.5 小节、条号沿原编号、与红线重复者只留规范口径、本章补 1 条签名校验新条），独立文件已删除（git 历史可溯、不留空壳）；全仓引用已同步改指 DEVELOPMENT.md 对应章节（README、CONTEXT、CHANGELOG、架构设计、设计规范、WORKFLOW、上期回顾与本页）；docs/reports 历史报告原文内的旧称谓按证据层原样保留。
- **新增：本页 `docs/DOCS.md`**，与 `docs/WORKFLOW.md` 新增「可复用链路」节同批落。

## 处置账（2026-12-06 精简批）

- **背景**：reports 四天内 432→534 份，提炼断档（结论只活在单篇报告）、现行层多处停在 12-02、三棵树文档分叉。本批以 release/0.9.125 树为文档真源统一处置。
- **沉淀补齐**：阶段回顾第三期（12-03→06）；CHANGELOG 补 iOS 0.9.103–113 与 Web 批一至批七；CONTEXT 现行状态更新并去重两节（红线/索引单点维护）；DEVELOPMENT 红线编号撞车消解（R50 合流硬门 / R51 断言随变更 / R52 读代码定因）+ 教训 30–43；WORKFLOW/DESIGN/ARCHITECTURE/TESTING 现行口径补齐，WORKFLOW §八可复用链路扩至 8.6–8.11（发布 E2E / 合流硬门 / 计数锁改判 / 探针就绪门 / 清盘规矩 / 分片传输）。
- **README 与用户文档**：中英 README 11 处过时修正（命令数、hashtag、导出多选、导入合并、回收站自动清理、头像范围、背景图、天气 IP 定位、双写日期、英文版版本号、开发者节口径）；`docs/user/` 指南与数据安全页同源修正。
- **证据回收**：Web 八次部署报告与导出整链重写报告自 deploy 分支/历史提交回收入 `docs/reports/`（此前引用悬空、索引缺席），共 10 份。
- **合并**：`PUSH.md` 并入 WORKFLOW 3.7，原文件保留跳转页；现行层指针全量改指。
- **删除 8 份**（零引用、结论已承接的过程件）：archive_docs_batch_20261202.md、audit_readme_optimization2_20261202.md、audit_readme_product_coverage_20261202.md、audit_readme_redundancy_20261202.md、fix_docs_meta_placement_20261202.md、fix_docs_simular_retire_20261202.md、fix_scenario_adjudicate.md、merge_09120_20261205.md。其余低价值候选（adjudicate/merge/治理过程件）均有引用承接，不删原文，随主题链打包批移动归档（移动不改名、不断链）。
- **导航**：本页 §二新增「主题链」节（链尾结论报告 + 长期文档承接点）；§三名录脚本重生成。
- **纪律新增**（入 DEVELOPMENT 七章口径）：结案即提炼——一条线收官时结论按去向写入长期文档（操作链路→WORKFLOW、机制教训→DEVELOPMENT 六章、UI 定案→DESIGN、版本账→CHANGELOG），报告只留证据；retrospect 每期逐份过「已提炼/已归档/仍在途」；reports 已结主题链定期打包入 archive，恒定在途规模。
- **下一批**：reports 已结主题链物理打包（statusbar / title-capsule / undo / seed / docs-governance / ci-gates 等，链首 INDEX 沿既有形态）；WORKFLOW 既有运维段机器名逐处核对中性化。
- **主题链打包批（2026-12-06，同日续批）**：已结八链共 74 份自 reports 移入 `docs/archive/`（statusbar 12 / title-capsule 15 / undo 7 / seed 8 / docs-governance 13 / ci-gates 4 / gallery 5 / weather 10），链首 INDEX 沿既有形态（沿革 + 现行口径承接点 + 链内清单）；移动不改名，裸名引用不断链，路径形引用 18 文件同步改指。reports 535→461 份。在途链（hashtag Web 面、拾起打磨、导出/PDF 阶段二）结案后再打包。
- **主干合并批（2026-12-06）**：release/0.9.125 与 deploy 批七整树合入 main，main 自此为双端代码 + 文档真源（iOS 0.9.125、Web 生产批七 c4a4675910）；代码冲突 47 处逐块处置（两边机制并存、矛盾以生产为准并点名），Web 线 37 份报告补状态标注、release_web_20261201 更名 deploy_web_20261201、五条历史引用入文档门豁免表、GM220 行数锁随头像条改判 6→7、7c 登记 zh-TW export.att_name。验证：文档门 5/5、iOS 静态段全绿、cargo check core/storage/web/ffi 全过。后续发布支自 main 分出、合回 main，不再长期三树分叉。
- **文档增量复查批（2026-12-06 午后）**：删除零引用过程件 5 份（prep_web_merge_batch5、doc_consolidation、eval_text_family_menu_edit_gate、govern_assertion_registry_frontload、toolchain_sdk_single_272，结论均已承接）；study_e17_start/chore_web_wasm_slim/fix_probe_batch3_route 各有 1 处证据层引用保留。已结链打包候选登记：splash 链 13 份、hashtag 链 5 份、游程链 5 份、旧 release 报告 27 份（0.9.55–0.9.97），PDF 链阶段二启动前不打包。

- **开屏链打包 + 近两日沉淀批（2026-12-06 晚）**：开屏已结链 15 份自 reports 移入 `docs/archive/splash/`（链首 INDEX；`splash-frames` / `splash-replica-shots` 证据帧仍留 reports，未提交对照图不入库）。现行层同步：README / guide 双态两端已启用；CONTEXT / CHANGELOG 现行戳 `8af50a7820`、iOS 0.9.126；DESIGN 补 AL-7 / 圆勾选 / 卡片非双态；TESTING 套马分诊；DEVELOPMENT 教训 47–50；WORKFLOW §8.13–8.14；新增 `deploy-web.md`，扩展 `release-0.9.md` 交叉引用。未动：PDF 阶段二、SQLite 翻旗、个人开发者项；回顾 `retrospect.md` 正文不回改。

## 处置账（2026-12-16 精简重构批）

- **背景**：12-06 处置账后十天 reports 461→795 份，提炼断档（12-07→16 共 290 份新报告未过结案即提炼）、现行层状态漂移（CONTEXT iOS 停 0.9.127、CHANGELOG iOS 账缺 1.0.1→现行）、已结链未打包（505 份 12-06 前报告仍占 reports）。本批按盘点方案（`docs/archive/docs-governance.md`，975 份逐份登记）执行阶段二。
- **打包 154 份 12 链**：release-legacy 87、bg 17、deploy-web 10、diagnose 9、hashtag 8、audit-full 并入 audit-full-parts 7、repay 5、gesture-avatar 4、editor-tap 4、weather/landing/docs-governance 补入各 1。移动不改名，路径形引用 14 文件同步改指；新链 INDEX 8 份 + audit-full-parts 补 INDEX（归档层唯一无 INDEX 链清零）。逐份账见方案文件第九节。
- **删除 3 份**（过程快照、结论已承接）：audit_exit_bounce_progress（停线进度快照，后续根治承接）、fix_tails_cleanup_20261204（尾巴清零过程账，三项均已落地）、doc_text_audit_20261207（文本审计，结论由本批盘点承接）；verify_docs 豁免条目同步清理 1 条、audit_specs_report 豁免源路径改指 6 条。
- **合并 1 组**：fix_seed_set_first_memo_removed_20261202 同名分叉以 reports 超集版（68 行）替换 archive/seed 旧版（57 行），净删 1 份、§三重复登记清零。
- **现行层修复 13 份**：CONTEXT 双端状态重写（iOS 可用包 1.3.6/184、186 撤销、187 预备未出包）；CHANGELOG iOS 分组账补 1.0.1→1.3.7；guide 双版提交口径同步现行（焦点离开本块即提交、续项分工）；WORKFLOW §七/机位对账；PLATFORM 盘点表对账至 12-16（增 6 议题）；DESIGN 补 12-07 后定案；ARCHITECTURE 存储章改纯 SQLite 现行态；TESTING 脚本索引补登；DEVICE_GATE 存续复核（测试站转为回归复核、网址改现行）；4 份元信息无值文件补值；retrospect 承接链跳期以索引注补记；accord 入本页 §二。
- **提炼补齐**：WORKFLOW §八新增 8.18 采样判别链、8.19 几何落定补推链、8.20 真机照片/日志判读链、8.21 搜索久置脱钩链；lessons 46 条并入 DEVELOPMENT 第六章 51–96（主题锚点保留，原稿打包 docs-governance）；红线盘点 A 类 16 条入总册与正文（新编号 R53 采样双条件、R54 序位事实、R55 判别景对齐、R56 交付核包、R57 体量锁；02-9 诊断全覆盖退役由分级独占；事件式表述精炼 9 处仓库侧改写、3 处记忆侧登记待维护方执行）；B 类 5 条不生效、登记待裁定（DEVELOPMENT 总册待裁定登记）。
- **门禁**：D2 清红 8 处（红线盘点仓外引用 5 处改仓外路径形态、A 线回顾未落盘报告 3 处改纯文本引用）；D5 清单增补（REGISTRY/回顾 02-03/accord/回顾 07-16 入册，lessons/红线盘点/方案文件合并打包后转归档面查），漏检清零；§三脚本重生成。
- **份数账**：reports 795→637，archive 147→313（含新链 INDEX 9 份与本批打包原稿 3 份）；现行层 33 份口径不变（回顾新期入 docs 顶层）。
- **遗留**：B 类 5 条待用户裁定；12-07 后近一期 290 份待下一处置批按结案节奏滚动打包（pdf 链 19 份真机终判未报不打包）；README 截图重拍建议见本批报告；A 线冲突更正 8 项处置见本批报告。
