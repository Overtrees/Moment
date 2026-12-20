# Moment（此刻）— 项目上下文一览

项目全景与现状一页纸；项目现状以本文为准，版本/生产戳/队列变化时更新。

**本文目录**：

- [这是什么](#这是什么)
- [开发红线（单一真源）](#开发红线单一真源)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署](#构建--验证--部署)
- [当前状态（2026-12-20）](#当前状态2026-12-20)
- [待办大项](#待办大项)
- [红线与文档索引（单点维护）](#红线与文档索引单点维护)

开发流程见 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)，文档索引见 [`docs/DOCS.md`](./docs/DOCS.md)。

## 这是什么


个人笔记应用「此刻」（Moment）。现行实现为 **Rust 重构版**
（Rust Core + Dioxus DOM Web + SwiftUI/UniFFI iOS）；原版
（React 18 UMD）已于 2026-11-25 整栈退役移出仓库（git 历史可寻）。
仓库：`Overtrees/Moment`（本地 `~/workspace/Moment`）。

## 开发红线（单一真源）


判定细则见 `DEVELOPMENT.md` 一章对应条，纪律真源
分工总索引见 `DEVELOPMENT.md` 第〇章。

1. **改前双通读（R01）**：项目排查/执行改动代码前
   需通读消费方与联动方代码；禁止浅读，了解原有
   设计意图、交互相关逻辑。
2. **行为等价根治（R02）**：在最小修复无法保障
   消费方运行正确性时，需评估按行为等价、方式
   更优执行根治。禁止一处点多次叠补丁。
3. **无上帝文件与孤儿代码（R04）**：对排查到
   无头/孤儿代码核实无消费方后需要去除，同时
   现有单体代码行数超过1000限制时，需按功能
   结构作用进行分类独立。避免上帝文件。
4. **提交即记录（R06）**：每次执行修复/调优/
   新增，在本地git提交后需做即时记录按性质更新
   进项目对应MD文档。
5. **按 L1/L2/L3 配景留痕（R52）**：新增模块
   功能等按已有L1L2L3等级来识别是否需要配景、
   留痕，非L1/非等级范围的功能模块
   视情况加诊断留痕作为辅助定位。避免过度工程与无意义
   拉长工作流时间。
6. **验证配套先评估、锁行为（R51）**：按
   L1L2L3等级做探针、测试脚本、回归等工程时，
   需评估必要性/临时性再执行配套落地。均按锁
   行为非固定代码或硬编值。

## 地址


- 生产（Rust 版）：https://canopies-moment.pages.dev（现行戳见「当前状态」节）
- SQLite 测试站：https://moment-sqlite-test.pages.dev（与生产严格分开）
- 原版线上（参照）：GitHub Pages（Overtrees/Moment）

## 架构与目录地图


结构与模块地图真源在 `ARCHITECTURE.md` 二。入口：
`rust/crates/{core,storage}`、`rust/apps/{web,storage-worker,ios}`；
文档分层与索引见 `docs/DOCS.md`。

## 构建 / 验证 / 部署


流程真源在 `docs/WORKFLOW.md`（Web 3.9/5.3/8.2、
iOS 第三、四章）；入口：构建
`bash rust/apps/web/build.sh`、静态门
`bash scripts/verify_rustweb.sh`、单元 `cargo test`、
部署判据（R30）`python3 scripts/verify_live.py --stamp <戳>`
（LIVE == ARCHIVE）、推送见 WORKFLOW 3.7。

## 当前状态（2026-12-20）


- **iOS**：现行包 1.4.0/191（main 构建版本）；1.4.1/192 已交付、真机终判收口（`release/1.4.1`）；193（1.4.2）出包中（含 AW 六修复、AY 意图多语、BA 导出面板、BH spike 退役）。出包账见 `docs/reports/v1.4.md`。
- **Web**：生产戳 `62e4449dcc`，verify_live 全等、deploy 档 40/40。部署账见 `CHANGELOG.md` 与 v1.4 线 AZ 条目。
- **定案正文**：导出/网格/Duo 见 `DESIGN.md` 一、五；存储（纯 SQLite 默认、IDB 降级救援）见 `ARCHITECTURE.md` 三；天气、开屏根色、无痕会话均已上线，口径见对应真源文档。

## 待办大项


只挂未结项；已结账见 `docs/reports/v0.9.md`、`v1.4.md` 与 `CHANGELOG.md`。

- [2026-12-20] 193 真机复测：Siri 中文短语、Spotlight 精确标题、导出子面板与蓝底字形目视，包出后一趟测完。
- [2026-12-06] Web S5 真机面：触摸手柄选区与真机 WebKit 扩展/全选抽验未结（探针面已绿；S5 段立项日，账见 `docs/reports/v0.9.md`）。
- [2026-12-16] 白角深色复核：深色与降低透明度复核未报（白角复发根治日，账见 `docs/reports/v1.3.md`）。
- [2026-12-06] 待裁定：诊断 S2 是否启用（诊断残 gap 立项日）。
- [2026-12-19] 待裁定：caret 高随字号、斜杠令牌撤销粒度、panic=abort 行为面、天气双 key 轮换（12-19 回顾未闭环清单提出日）。
- [2026-12-19] 待裁定：WidgetKit 扩展（待个人 Developer 账号；1.4.0 出包账登记日）。
- [2026-12-20] 在跑线：193 出包线。

## 红线与文档索引（单点维护）


- 纪律真源分工总索引：[`DEVELOPMENT.md`](./DEVELOPMENT.md)
  「〇、红线总册」（单源规范见其 7.9）。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)。
