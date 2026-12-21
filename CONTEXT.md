# Moment（此刻）— 项目上下文一览


**本文目录**：

- [这是什么](#这是什么)
- [开发红线（单一真源）](#开发红线单一真源)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署](#构建--验证--部署)
- [当前状态（2026-12-20）](#当前状态2026-12-20)
- [待办大项](#待办大项)
- [红线与文档索引（单点维护）](#红线与文档索引单点维护)

## 这是什么


个人笔记应用「此刻」（Moment）：Rust Core + Dioxus Web + SwiftUI/UniFFI iOS。仓库 `Overtrees/Moment`，本地 `~/workspace/Moment`。

## 开发红线（单一真源）


判定细则见 `DEVELOPMENT.md` 一章对应条。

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


- 双端共用同一 Rust 核心：文档模型、存储、备份、公式都在核心里。
- Web：Dioxus 0.7 将核心编译为 WebAssembly 在浏览器运行；静态资源随仓库交付，无运行时 CDN 依赖。
- iOS：SwiftUI 界面经 UniFFI 调用同一核心；bundle id `com.canopies.moment`，部署目标 iOS 17.0。
- 入口：`rust/crates/{core,storage}`、`rust/apps/{web,storage-worker,ios}`；结构与模块地图见 `ARCHITECTURE.md` 二。

## 构建 / 验证 / 部署


流程真源在 `docs/WORKFLOW.md`（Web 3.9/5.3/8.2、
iOS 第三、四章）；入口：构建
`bash rust/apps/web/build.sh`、静态门
`bash scripts/verify_rustweb.sh`、单元 `cargo test`、
部署判据（R30）`python3 scripts/verify_live.py --stamp <戳>`
（LIVE == ARCHIVE）、推送见 WORKFLOW 3.7。

## 当前状态（2026-12-20）


- **iOS**：现行包 1.4.7/202（main 构建版本，tag `v1.4.7`，版本固定 1.4.7 直到 Spotlight 根治成功、build 号递增区分）；202 内容为线 CP 身份不一致判别与系统回执判据根治（201 真机第十轮：捐赠与 activity-save 已通、UI 仍不浮出；sysenum 全程 -2002 InvalidQuery 定性为裸通配谓词非法、诊断查错面，202 改 title 通配等值谓词认真实持有集、超时显式标记；identity 行新增 signed= 实签 entitlement 面判别 profile appid 异名（ZP7KP7TN22.app.tiger4240.lychee1720）与 bundle 分叉；用户 2026-12-21 18:16 裁定③⑤同包根治：验收判据切系统回执（sysenum 分叉触发自愈、收敛清零）、探针改冷启一次+诊断页手动触发、编辑期索引 5s 防抖+离开编辑器/退后台批量提交）；真机判据（当场生效口径）：装包打开后日志 identity 行 signed 后缀读数（=com.canopies.moment 身份对齐、异名走安装侧 A 路对齐）+打开既有篇后立即下拉搜存量标题当场浮出直达+新建保存离开编辑器后立即搜浮出+设置>搜索「此刻」出现「在搜索中显示内容」且开启+日志认 sysenum round=2 missing=0 err=nil、flush src=editor-exit、编辑中无 index-run 穿插；201 内容为线 CO 捐赠漏斗整替（真机捐赠已通、UI 未浮出）；200 内容为线 CN 纯经典面+活动捐赠（真机未过，捐赠未触发）；199 内容为线 CM 索引串行化与账本自愈（真机索引面过、下拉未浮出）；198 内容为线 CL 命名索引整替（真机未过）；196 真机多选合并导出达标；1.4.6/197、1.4.5/196、1.4.4/195、1.4.3/194 已交付。出包账见 `docs/reports/v1.4.md`。
- **Web**：生产戳 `bb117ef48b`，verify_live 全等（deploy 档 46 支全 PASS）。部署账见 `CHANGELOG.md` 与 v1.4 线 BX 条目。
- **定案正文**：导出/网格/Duo 见 `DESIGN.md` 一、五；存储（纯 SQLite 默认、IDB 降级救援）见 `ARCHITECTURE.md` 三。

## 待办大项


只挂未结项；已结账见 `docs/reports/v0.9.md`、`v1.4.md` 与 `CHANGELOG.md`。

- [2026-12-20] 193 真机复测余项：Siri 中文短语、Spotlight 精确标题、Summarize 文案、杀进程后实体列表（导出子面板与蓝底字形、caret 随字号已通过；撤销粒度定案文本逐字/原子块整块，账见 `docs/reports/v1.4.md` 线 BQ）。
- [2026-12-06] Web S5 真机面：触摸手柄选区与真机 WebKit 扩展/全选抽验未结（探针面已绿，账见 `docs/reports/v0.9.md`）。
- [2026-12-16] 白角深色复核：深色与降低透明度复核未报（账见 `docs/reports/v1.3.md`）。
- [2026-12-20] WidgetKit 扩展：以用户通知为准（账号就绪后用户通知再立项）。

## 红线与文档索引（单点维护）


- 纪律真源分工总索引：[`DEVELOPMENT.md`](./DEVELOPMENT.md)
  「〇、红线总册」（单源规范见其 7.9）。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)。
