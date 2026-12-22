# Moment（此刻）— 项目上下文一览


**本文目录**：

- [这是什么](#这是什么)
- [开发红线（单一真源）](#开发红线单一真源)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署](#构建--验证--部署)
- [当前状态（2026-12-22）](#当前状态2026-12-22)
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

## 当前状态（2026-12-22）


- **iOS**：现行包 1.4.8/206（tag `v1.4.8`；内容为深浅切换卡面滞后根治，206 真机终判已通过（降低透明度开、首页/设置/子页深浅双向切换不滚动卡面即时，用户 2026-12-22 回报）；判定补账见出包账；前版 1.4.7/205 终版 tag `v1.4.7`；用户 2026-12-21 21:12 裁定 205 为 1.4.7 终版、合并描述，1.4.7 冻结裁定随 205 解除，之后版本号正常迭代、下版按内容定 1.4.8 起）；205 内容为线 CT 备份页双列常驻（宽屏档位双列不随操作历史有无跳变、历史为空右栏空态卡，SPB-3 锁+空历史景入 matrix；205 真机复测已通过（宽屏备份页历史为空双列常驻，用户 2026-12-22 回报）；204 覆盖升级真机终判通过：搜索通过、reverify 在位、sysenum missing=0，Spotlight 十二轮收口）；204 内容为线 CR 升级路径自愈（203 真机终判通过：全新安装中英文搜索有效、新建即时生效；先前覆盖升级失败为旧索引状态残留——重置 deleteAll 超时晚到抹除条目，204 加重置后延迟复验两轮+账本戳 cr1 整集重供；查询最小长为系统口径 4 字（中英一致），非 app 缺陷；出包默认包名 com.canopies.moment，用户签名时改 app.tiger4240.lychee1720 对齐其证书（交付提示）；真机判据：覆盖升级装后不重启存量浮出、新建浮出，日志认 reset ver=204、reverify 行、sysenum missing=0）；203 内容为线 CQ 呈现层整替（202 对齐重签真机第十一轮：身份完全对齐、sysenum sys=9 missing=0 donated=1、捐赠与活动保存均触发，下拉仍不浮出，身份与开关判据双证伪——iOS 27 建议页无「在搜索中显示内容」开关、判据永久退役；用户 19:03 裁定候选一次列全不冲突全并入：条目同链双写命名+默认索引、thumbnailData 必填、identifier 同源、过期一年滚动、保护级显式化、标题去空格关键词、冷启补捐注册信号前置、Mac 侧对照探针入 CI dispatch；真机判据只认下拉浮出：存量中文标题+新建 ASCII 标题各一当场浮出直达，日志认双索引 err=nil、sysenum missing=0；覆盖升级真机未浮出、全新安装真机通过）；202 内容为线 CP 系统回执判据与批量提交（真机系统持有集齐备、下拉未浮出）；201 内容为线 CO 捐赠漏斗整替（真机捐赠已通、UI 未浮出）；200 内容为线 CN 纯经典面+活动捐赠（真机未过）；199 内容为线 CM 索引串行化与账本自愈（真机索引面过、下拉未浮出）；198 内容为线 CL 命名索引整替（真机未过）；196 真机多选合并导出达标；1.4.6/197、1.4.5/196、1.4.4/195、1.4.3/194 已交付。出包账见 `docs/reports/v1.4.md`。
- **Web**：生产戳 `7d7c392396`（线 K2 部署：线 L 预览拖选根治 568bcaed——MD 预览面拖选全篇不再拾起首块重排、静止 hold 拾起不变；线 M 混合块全选根治 8a1410a8——混合块篇 Ctrl/Cmd+A 覆盖全篇、源码态渐进、预览面起手全篇；线 K 双列全选与光标附件栏预留为前置），verify_live LIVE == ARCHIVE（字节全等+天气双 key 核值+三探针 PASS），部署账见 `CHANGELOG.md`。
- **定案正文**：导出/网格/Duo 见 `DESIGN.md` 一、五；存储（纯 SQLite 默认、IDB 降级救援）见 `ARCHITECTURE.md` 三。

## 待办大项


只挂未结项；已结账见 `docs/reports/v0.9.md`、`v1.4.md` 与 `CHANGELOG.md`。

- [2026-12-22] 真机复测余项：Siri 中文短语、Summarize 文案、杀进程后实体列表（Spotlight 精确标题已随 203/204 真机终判通过销账；导出子面板与蓝底字形、caret 随字号已通过；撤销粒度定案文本逐字/原子块整块，账见 `docs/reports/v1.4.md` 线 BQ/CR）。
- [2026-12-06] Web S5 真机面：触摸手柄选区与真机 WebKit 扩展/全选抽验未结（探针面已绿，账见 `docs/reports/v0.9.md`）。
- [2026-12-16] 白角深色复核：深色与降低透明度复核未报（账见 `docs/reports/v1.3.md`）。
- [2026-12-20] WidgetKit 扩展：以用户通知为准（账号就绪后用户通知再立项）。

已裁定执行中：

- [2026-12-22] Siri 授权：用户 11:10 裁定引入，J 线已落码——权限中心 Siri 行点按触发 `INPreferences.requestSiriAuthorization`，实签 `com.apple.developer.siri` entitlement 守卫（不在位恒不可用不触系统面，现行全能签2 profile 未证覆盖、不预加键防装机回归；profile 确认覆盖后同批加 `Moment.entitlements` 激活），账见 `docs/reports/v1.4.md` 线 J 节。
- [2026-12-22] CSIndexExtension 重索引扩展：用户 11:10 裁定立项，J 线核查结论为现行签名 profile 不覆盖扩展 id（显式 App ID + appex 捆绑不可装二分实证同 WidgetKit），不硬上不捆绑；app 内 delegate 重索引/水合回供已在位，profile 覆盖扩展 id 后再立项，账见 `docs/reports/v1.4.md` 线 J 节。
- [2026-12-22] iOS 网格折叠对齐 Web 不折叠：用户 11:09 裁定按推荐执行，I 线落码中（账见 `docs/reports/v1.4.md` 线 D 节）。

## 红线与文档索引（单点维护）


- 纪律真源分工总索引：[`DEVELOPMENT.md`](./DEVELOPMENT.md)
  「〇、红线总册」（单源规范见其 7.9）。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)；门面分端：`README.md` 为 iOS 主述，Web 专属面见 [`docs/WEB.md`](./docs/WEB.md)。本文与红线为双端单一真源，不按端拆分。
