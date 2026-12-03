# Moment（此刻）— 项目上下文一览

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-03
> 定位：项目全景与现状一页纸：是什么、双端状态、地址与现行戳、待办大项。
> 事实源：项目现状声称以本文为准；更新触发：现行版本、生产戳或队列大项变化时。


供新会话快速接入：一页读完能上手。细节按文末索引查对应文档。

> **接管开发先读 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)**：
> 全链路工作流一册齐全——双机分工与 tree 云机访问、iOS
> 工具链构成、落码→传包→冒烟→取包→推送的完整命令链、
> 出包质量门与 UniFFI 坑、热更新指令通道改法、当前队列
> 指针。读完即可独立推进；本文只管项目是什么与现状，
> 一切流程细节以 WORKFLOW 为准。

## 这是什么

个人笔记应用「此刻」（英文名 Moment），打开就写、数据归用户本地。
当前线上实现是 **Rust 重构版**（scheme-B：Rust Core + Dioxus DOM Web）；
原版（React 18 UMD）已于 2026-11-25 瘦身轮整栈退役移出仓库
（仓库外只读归档 + git 历史可寻），行为规格口径已沉淀进
《设计规范》与 `docs/` 两份原版规范，不再是线上实现。
仓库：`Overtrees/Moment`（本地目录 `~/workspace/Moment`）。

## 地址

- 生产（Rust 版）：https://canopies-moment.pages.dev ，现行戳 `e54f17480d`（2026-12-03 二轮合流批部署：多选勾选框左置 + 占用态只读打开，verify_live LIVE == ARCHIVE）
- SQLite 测试站：https://moment-sqlite-test.pages.dev（与生产严格分开）
- 原版线上（参照）：GitHub Pages（Overtrees/Moment）

## 架构与目录地图

- `rust/crates/core` — 文档模型、迁移通道（归一 + 逐篇隔离）、
  备份 ZIP、纯 Rust TeX→MathML 公式渲染（无 KaTeX JS）
- `rust/crates/storage` — SQLite 索引与 FTS5 trigram 全文检索、差量同步
- `rust/apps/web` — Dioxus 0.7 Web 应用（包名 `moment-web`）：
  `src/` 按 main/list/editor（含 bridge、cards、title、columns 等子模块）/
  settings/backup/diag/i18n/persist 等分工；样式 `styles/` 四文件
  （tokens→base→editor→panels）；语言包 `lang/` 五包（zh-CN 内嵌兜底）
- `rust/apps/storage-worker` — 存储 Worker（SAHPool VFS + RPC 桥），
  阶段报告与设计稿都在此目录
- `rust/apps/ios` — iOS 原生版（SwiftUI + UniFFI 接 moment-core，
  测试签名 ipa 分发）：app 源码与 build/verify/smoke 脚本同目录；
  阶段回顾见 [`docs/retrospect-2026-11-21-27.md`](./docs/retrospect-2026-11-21-27.md)
- `rust/apps/sqlite-spike` — 阶段一 spike 已退役（2026-11-25 瘦身：
  代码删除，仅留 `SPIKE_REPORT.md`）
- `docs/` — 原版两份规范（提炼后的规格沉淀，原版栈其余部分已退役）
- 过程性审计与确诊报告统一在 `docs/reports/`（索引见
  `docs/DOCS.md`）；仓库根只保留现行文档（README / CONTEXT /
  CHANGELOG / TESTING / PUSH + 开发/设计/架构三规范）

## 构建 / 验证 / 部署（一行版）【Web】

> 本节为 Web 口径；iOS 构建/冒烟/出包一行版见
> [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第三、四章。

- 构建：`bash rust/apps/web/build.sh`（生产恒带 `MOMENT_SQLITE=1`、build.sh 默认即 1；`=0` 仅本地调试、产物禁部署）
- 静态门：`bash scripts/verify_rustweb.sh`（节数以脚本实跑为准）
- 单元：`cargo test`（workspace）
- 浏览器全量：`bash tests/run_all_tests.sh`（默认在 tree 机器跑，见测试分工）
- 部署：Pages API 部署器出归档，`verify_live` 核对 LIVE == ARCHIVE 为准；
  天气双 key 每次部署都要重新注入 staging（见开发规范第四节）
- 推送：见 `PUSH.md`（一次性令牌、逐批推、不攒批）

## 当前状态（2026-12-03）

- **iOS 原生现行 0.9.107**（build 134，分支 `release/0.9.107`
  `2d60dde6` 已推送、合入 main 待裁定，verify 1171 ✓ / 0 ✗）：
  九分支合流组版（量测口径、跨栏拖拽、回收站自动清理、合并导入、
  VoiceOver、设置收纳、多选左置勾选框、PDF 视觉探针、脚本拆分）；
  装机桥验已过（PDF 三段缺失定叉文本层、修复待下一组版）。
  前版链：0.9.104 上帝文件拆分收官（体量锁豁免清零）、0.9.105
  导出整链重写、0.9.106 导出 HTML 样式根治。出包机位按双机动态
  分配机制定（见阶段回顾）；阶段回顾见
  [`docs/retrospect-2026-12-02-03.md`](./docs/retrospect-2026-12-02-03.md)。
- **SQLite 双写观察期（带旗标口径，2026-11-28 恢复）**：SQLite 主写
  + IDB 差量镜像，冷启对账收敛；恢复首启有库纪元新鲜度门判旧重迁。
  计数器已随 2026-12-03 一轮合流批上线，观察期自该部署起算。
  退出判据（2026-12-03 改判，纯计数口径）：部署日起 ≥14 天且
  ≥30 次冷启对账全等（drift/fail 皆零），达成后才发默认 sqlite
  切换版；原 2026-12-12 日历下限不再单独构成出口。
- 无痕/隐私会话：OPFS 被 WebKit 政策性禁用，已根治——会话级落 IDB
  续跑并出横幅明示不保存（生产 ffdc0845e2，真机确认通过）。
- 天气：和风主用 + 彩云兜底（已恢复上线）；天气双 key 轮换留账
  待办（值不入文档）。
- Web 开屏：全铺满重构已部署（根背景单点持渐变、普通页面形态），
  真机冷启实拍终判收尾中；深色开屏现行近黑灰阶口径，是否改蓝待定。

## 待办大项

- 双写观察期计数达标（见上）后发默认 sqlite 切换版。
- Web 索引 Rust 化在途，未交付。
- 深色开屏是否改蓝待定；应用自定义备忘背景不写 theme-color
  另线登记。（Web 开屏真机冷启终判已于 2026-12-02 收尾结案。）
- 诊断残 gap：PDF 导出/选区端点只有 Diag 无桥检测路、Web 无
  DD211 等价普查锁，待立项。（persist 前变异一条已于 2026-12-02
  以落盘态账本根治，见阶段回顾上期。）
- 待出货队列：只读横幅圆角令牌归一、手势页多选长按条、PDF
  文本层补录（均已落码，待合流批/0.9.108）；长按手感全面调优
  进行中；回收站自动清理 Web 面已落码未部署。
- 多人/同步、容量、iCloud：已定案归原生 app 阶段，Web 端不做
  （原生等开发者计划就绪后接入，当前仅留 backup provider 接口缝）。
- GitHub 历史重写后的缓存清理走工单通道，等平台处理，无仓库侧动作。

## 红线速查（全文见开发规范）

【双端】根治性替换禁补丁式修法 · 诊断日志同步落地 · 退役代码 grep 零残留 ·
样式零内联 + 复用既有变量 · 安全区运行时动态取值（Web 为 env、iOS 为系统接口）·
框架语义先源码实证 · 大文件外科编辑 ·
行为等价优先于形态 1:1 · 根页面唯一背景源 ·
【双端】测试分工：本机只编译级自检、浏览器全量归 tree、iOS 结论须 WebKit/真机 ·
【Web】Safari 站点数据（IDB/OPFS）不可轻清，清了笔记就没了，ZIP 备份是安全网。

## 文档索引

- [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) — 全链路工作流交接手册（环境、推进流、质量门、运维）
- [`DEVELOPMENT.md`](./DEVELOPMENT.md) — 工程红线、数据与存储纪律、部署纪律
- [`ARCHITECTURE.md`](./ARCHITECTURE.md) — Rust 版结构与流向（运行单元、数据架构、编辑器分工、接缝）
- [`DESIGN.md`](./DESIGN.md) — 已定案 UI/UX 口径及出处
- [`DEVELOPMENT.md`](./DEVELOPMENT.md)（第六章教训沉淀） — 已实证的坑（现象→根因→规矩；原《教训沉淀》已合并入该章）
- [`CHANGELOG.md`](./CHANGELOG.md) — 版本条目（Rust 生产里程碑 + 原版历史）
- [`TESTING.md`](./TESTING.md) — 回归测试矩阵（现行守门清单）
- [`PUSH.md`](./PUSH.md) — GitHub 推送流程
- [`docs/archive/landing/landing_plan.md`](./docs/archive/landing/landing_plan.md) — 六线审计落码总清单（过程文件，2026-12-02 已归档，链索引见同目录 `INDEX.md`）
- `docs/reports/engineering-notes.md`、`docs/reports/moment-visual-language.md`
  — 原版工程与视觉规范，均已降级证据层（视觉规范现行内容
  已并入《设计规范》，Rust 口径以设计规范为准）
