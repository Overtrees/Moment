# Moment（此刻）— 项目上下文一览

项目上下文一览：红线、地址、架构地图、现行状态与待办大项。

> 文档索引：[DOCS.md](docs/DOCS.md)

| 项 | 现行状态 |
|---|---|
| iOS 现行包 | 2.2.0/292（源码 build；已交付包 291，292 出包中，真机终判未报） |
| Web 生产戳 | `bdaf337e16` |
| L1 判定 | 272 头 `63677c20` ios-simulator push 51975522824 success、matrix 三形态 51975563043 duo/iphone/ipad success、rust-web 51975522771 success（见 `docs/reports/v2.1.md`） |
| 待办大项 | 3 条（见待办大项节） |

**本文目录**

- [这是什么](#这是什么)
- [开发红线（单一真源）](#开发红线单一真源)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署](#构建--验证--部署)
- [当前状态（2026-12-28）](#当前状态2026-12-28)
- [待办大项](#待办大项)
- [红线与文档索引（单点维护）](#红线与文档索引单点维护)


## 这是什么


个人笔记应用「此刻」（Moment）：Rust Core + Dioxus Web + SwiftUI/UniFFI iOS。仓库 `Overtrees/Moment`，本地 `~/workspace/Moment`。

## 开发红线（单一真源）


> [!CAUTION]
> 开发红线八条为单一真源，判定细则见 `DEVELOPMENT.md` 一章对应条。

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
7. **诊断加在分叉点（R53）**：诊断决策行加在
   分叉点/写者点而非消费方结果面，带 src 来源
   面与输入真值，能分清责任面（app 代码/系统
   未调起/哪一写者）；级别须导出可见，trace 级
   不算加；采样点覆盖全部可达路径（含空段/
   首入/卡邻等非常规路），异常形态必记行；
   提 Diag 时同句报分级与所锁 L1/L2 决策。
8. **同题超两次强制外查（R57，2026-12-24 立）**：同一问题
   修复超过 2 次仍不过，先查官方开发指引与社区同类案例，
   结合真机反馈与日志定因根治；禁止在模型知识内打转、
   逐包换根因试错。系统面问题先与系统应用同面对照
   （如备忘录同文本同操作）再定缺陷归属。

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


流程真源在 `docs/WORKFLOW.md`（Web 3.9、`docs/GATES.md` 5.3、`docs/CHAINS.md` 8.2、
iOS 第三、四章）；入口：构建
`bash rust/apps/web/build.sh`、静态门
`bash scripts/verify_rustweb.sh`、单元 `cargo test`、
部署判据（R30）`python3 scripts/verify_live.py --stamp <戳>`
（LIVE == ARCHIVE）、推送见 WORKFLOW 3.7。

## 当前状态（2026-12-29）


- **iOS**：现行包 2.2.0/292（源码 build，已交付包 291，292 出包中；真机终判未报；286 构建头 `c70c8a6f` ios-simulator L1 判定 failure 两景判红+静态 15 红登记 `docs/GATES.md`，`cdfa6672` success 不销账，不记已过）（287 内容账：扩展容器分档 A/B/C/D 双端、分隔线骨架 forge 提交、插件回读序列化整替+输入态自检 1.1.1 新钥重签、胶囊停靠分账、fx 领标实宽、组字判别行、滚动量测补齐——滚动根治待 W13 定稿留位）；287 交付前不得记已发布，判定与包账交付时回填 `docs/reports/v2.2.md`。官方插件索引 42 件全官方、示例退役，准备态边界认 `bridge/plugins/OFFICIAL.md`。宿主二三期真源认 `docs/HOST-API-UPGRADE.md`，分端未落地如实标注。交付口径见 `docs/WORKFLOW.md` 3.8。
- **Web**：生产戳 `bdaf337e16`（2026-12-29 部署：G2 面整批同步至头 `cdfa6672` Web 面，含宿主 65 件 Web 面、plugin-host/relay、五语新键、core md/slash_spec 骨架直打；verify_rustweb ALL PASS 517 ✓、§68 锁随 `#tag` 改判、体积预算按 §8 公式重定），部署账见 `CHANGELOG.md`；部署后自验口径见 `docs/GATES.md` 5.3，云端浏览器+app 内置浏览器双路端测待主线实跑未验。
- **天气根治口径（2026-12-28）**：天气为官方插件、插件页单一入口，独立天气页与扩展页独立行退役；坐标/单位/密钥（secret）归天气插件配置，首页天气卡认插件配置、未配置走内置来源。插件联网文案如实分档：有 net 声明为单独授权逐次确认，仅 legacy network 为未声明联网权限。
- **定案正文**：导出/网格/Duo 见 `DESIGN.md` 一、五；存储（纯 SQLite 默认、IDB 降级救援）见 `ARCHITECTURE.md` 三。

## 待办大项


只挂未结项；已结账见 `docs/reports/v0.9.md`、`v1.4.md` 与 `CHANGELOG.md`。

- [2026-12-06] Web S5 真机面（Web 面，非 iOS 待办）：触摸手柄选区与真机 WebKit 扩展/全选抽验未结（探针面已绿，账见 `docs/reports/v0.9.md`）；Web 余项按 `docs/GATES.md` 5.3 自验口径销账，不待真机回报。
- [2026-12-20] WidgetKit 扩展：以用户通知为准（账号就绪后用户通知再立项）。
- [2026-12-22] Siri 授权 + CSIndexExtension 增强项：用户 12:59 定案与小组件同样式——增强项代码在位、待付费开发者账号/profile 覆盖后激活，现行不触发不影响下拉搜索（203/204 真机通过），待裁定两项销账。Siri 授权守卫代码在位（`1f7d8d06`，权限中心点按触发、实签 `com.apple.developer.siri` entitlement 不在位恒不可用不触系统面）；CSIndexExtension 与 WidgetKit 同门待 profile 覆盖（app 内 delegate 重索引/水合回供在位，扩展本体不硬上不捆绑）。激活条件 = 付费开发者账号/profile 覆盖 entitlement 与扩展 id，届时同批加键/立项捆绑并验弹窗、开关登记与 appex 装机回归。账见 `docs/reports/v1.4.md` 线 J/O 节。


## 红线与文档索引（单点维护）


- 纪律真源分工总索引：[`DEVELOPMENT.md`](./DEVELOPMENT.md)
  「〇、红线总册」（单源规范见 `docs/DOC-STANDARD.md` 7.9）。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)；门面分端：`README.md` 为 iOS 主述，Web 专属面见 [`docs/WEB.md`](./docs/WEB.md)。本文与红线为双端单一真源，不按端拆分。
