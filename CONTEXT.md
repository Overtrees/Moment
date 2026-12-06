# Moment（此刻）— 项目上下文一览

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-06
> 定位：项目全景与现状一页纸：是什么、双端状态、地址与现行戳、待办大项。
> 事实源：项目现状声称以本文为准；更新触发：现行版本、生产戳或队列大项变化时。


供新会话快速接入：一页读完能上手。细节按文末指针查对应文档。

> **接管开发先读 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)**：
> 全链路工作流一册齐全——双机分工与验证机访问、iOS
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

- 生产（Rust 版）：https://canopies-moment.pages.dev（现行戳与部署账见「当前状态」节与 CHANGELOG，本文只维护一处）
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
- `docs/` — 现行文档（DOCS 总索引、WORKFLOW、四期阶段回顾、用户向三份）与证据层 reports/、归档层 archive/
- 过程性审计与确诊报告统一在 `docs/reports/`（索引见
  `docs/DOCS.md`）；仓库根只保留现行文档（README / CONTEXT /
  CHANGELOG / TESTING + 开发/设计/架构三规范）

## 构建 / 验证 / 部署（一行版）【Web】

> 本节为 Web 口径；iOS 构建/冒烟/出包一行版见
> [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第三、四章。

- 构建：`bash rust/apps/web/build.sh`（生产恒带 `MOMENT_SQLITE=1`、build.sh 默认即 1；`=0` 仅本地调试、产物禁部署）
- 静态门：`bash scripts/verify_rustweb.sh`（节数以脚本实跑为准）
- 单元：`cargo test`（workspace）
- 浏览器全量：`bash tests/run_all_tests.sh`（默认在验证机跑，见测试分工）
- 部署：Pages API 部署器出归档，`verify_live` 核对 LIVE == ARCHIVE 为准；
  天气双 key 每次部署都要重新注入 staging（见开发规范第四节）
- 推送：见 `docs/WORKFLOW.md` 3.7（令牌只在 shell 内取用、逐批推、不攒批）

## 当前状态（2026-12-06）

- **iOS 原生现行 0.9.125**（build 152）：工具栏口径纠正——MD 条
  恢复悬浮胶囊形态（无条形底衬、随键盘显隐）、停靠认键盘通知
  真实帧高，系统附件条整套退役，完成钮回页眉竖向胶囊原位；
  含 0.9.124 对 0.9.123 编辑页闪退的热修。近版脉络（0.9.103–
  0.9.124：种子集改判与落盘态账本、拆分豁免清零、导出整链
  重写、多选/合并导入/回收自动清理、PDF 生成面两轮整替、
  MD 双态模型、文本层原生化）逐版见 CHANGELOG 与各 release
  报告。出包机位验证机优先、本机兜底。
- **主干合并（2026-12-06）**：release/0.9.125 与 deploy 批七
  整树合入 `main`，`main` 自此为双端代码与文档真源；后续
  发布支自 `main` 分出、合回 `main`，不再长期三树分叉。
  处置账见 `docs/DOCS.md`。
- **Web 生产现行戳 `0d541c9a88`**（部署树 HEAD
  `1cd1a69ac4754e03a2fd1a7c878f024724088249`）：Web MD
  双态套用、正文 hashtag 蓝字形、`pin_guide` / `idb_split`
  盘上收敛已部署到 https://canopies-moment.pages.dev。
  批七游程重构（行内派生收敛/游程宿主化/虚拟选区引擎退役）+
  字数新口径及批一至批六与 SCROLLTRACE 部署账见 CHANGELOG。
- **SQLite 双写观察期（带旗标口径，2026-11-28 恢复）**：SQLite 主写
  + IDB 差量镜像，冷启对账收敛；恢复首启有库纪元新鲜度门判旧重迁。
  退出判据（2026-12-03 改判为纯计数器口径）：计数器部署日起
  ≥14 天且 ≥30 次冷启对账全等（drift/fail 皆零）才翻旗标，
  日历下限不再单独构成出口。
- 无痕/隐私会话：OPFS 被 WebKit 政策性禁用，已根治——会话级落 IDB
  续跑并出横幅明示不保存（生产 ffdc0845e2，真机确认通过）。
- 天气：和风主用 + 彩云兜底（已恢复上线）；天气双 key 轮换留账
  待办（值不入文档）。
- Web 开屏：全铺满重构已部署（根背景单点持渐变、普通页面形态）；
  深色开屏维持近黑灰阶口径（与原生规格一致，2026-12-01 已证
  非缺陷，无待办）。
- Web 编辑页自定义备忘背景与浏览器 theme-color：已由统一根色落地
  （`apply_root_bg` 同拍 `distribute_theme_color`，见
  `feat_web_splash_rust_page`；编辑页整屏背景根单源见 `80998559` /
  `fix_web_bg_root_single_20261205`），不再另线。

## 待办大项

> 2026-12-06 文档收口：选择架构已拆端改写（iOS 已结 / Web 仍未结）；
> PLATFORM 观察期出口日历日已对齐计数器口径；出包工具债升格见
> `docs/WORKFLOW.md` §2.6 与 `rust/apps/ios/tools/doctor_ios_native.sh`。
> 已部署项改记现行基线；未结项只保留现状与门控，不得删。


- Web MD 双态 / hashtag 蓝字形 / `pin_guide` / `idb_split`
  已部署到生产 https://canopies-moment.pages.dev（HEAD
  `1cd1a69ac4754e03a2fd1a7c878f024724088249`，戳
  `0d541c9a88`）。历史分诊（全量 38 FAIL：真缺陷 2 处已修，
  其余为探针漂移、开屏竞速就绪门、基线红与环境抖动，改判
  与修复已入 `main`（`b6c93c5d`））仍作背景，不再作为
  「未部署」门控。
- 本机 2026-12-06 5:29–6:04（America/Argentina/La_Rioja）
  `--live` 第一轮基线：`smoke-rustweb-w2` / `w3` /
  `probe_pin_guide` / `probe_idb_split` PASS；
  `probe_list_cards` 本轮也绿，不再记为未修缺陷。
  `probe_md_bistate` 产品检查已过（MB-C/A/F/A3），本轮因
  成功句为 `PROBE PASS` 而非 `ALL PASS` 记量法假红（入口
  契约已补 `ALL PASS`）。`probe_editor_bg_seam` 本轮检查
  项均过、成功句同为 `PROBE PASS`，亦属量法假红（入口
  契约已补 `ALL PASS`）。`probe_img_reserve` 本轮是超时
  FAIL，不再按旧 SKIP 记账。四个冒烟（`smoke-rustweb` /
  `list` / `misc` / `visual`）与 `w3` §6 已改走仓内构造夹具
  `tests/fixtures/web-smoke.zip`（`make_web_smoke_fixture.py`；
  版式断言未放宽；内容选择器对准「封面样例」「检索样例」；
  导出条数 4；仓库外 `real_backup.zip` 仍为可选外检 T-2，
  未写入、未冒充）。`export` 红且本机 8097 原版对照 SKIP。
  已登记红 4 支仍红（维持登记）：`probe_bridge_input` B-12、
  `probe_batch3` 占位盒、`probe_slash_anchor` K5、
  `probe_b_group` B-7。visual 待办段已改双态预览 + 智能前缀
  量真型勾选圈；section-header 字重已按 700 锁定（不再把
  `fw 700≠600` 当未决冲突）。
- PDF 自绘阶段二未启动：五项裁定与计划已定案在案（公式栅格 +
  TeX 衬底、URL 图有界预取、链接注释、双栏独立流分页、合并
  逐篇起新页），启动门为现行版装机判读后。
- 选择架构（拆端口径，2026-12-06 文档收口）：
  - **iOS 已结**：文本层游程化已落码；逐块文本视图 + xsel
    虚拟选区旧路废止，原子块仍独立视图（见 `ARCHITECTURE.md`
    「原生文本层游程化」、`docs/reports/refactor_editor_native_text_run_20261205.md`）。
    装机手指终判归用户侧合流批，不在本文重挂「未做」。
  - **Web 仍未结**：S1–S4 已合入 `main`（S4：虚拟选区引擎
    退役）；S5 运行面已按本机 2026-12-06 `--live` 第一轮
    记账（报告
    `docs/reports/impl_web_editor_text_run_s5_20261206.md`），
    并非全绿已结。已有证据：`probe_canvas_focus`（拖拽段
    新口径）/ `probe_drag_pickup`（⑥a 新口径）/
    `probe_drag_sort`（指针接管摘除后拾起/排序面）已绿；
    `probe_run_host` 产品检查已过，成功句已在 `15ddcfe7`
    补 `ALL PASS`（量法假红）；`probe_bridge_input` 中
    B-8 两断言本轮实跑已过（S4 机制面更换的终判成立），
    但 B-12 仍红（长-短-长连按 Up 目标列不变量），D-1
    「查询超 30 字后面板关闭」本轮亦红——二者 S4 已说明
    与虚拟选区退役无涉，维持登记，不冒充消解。触摸手柄
    选区与真机 WebKit 原生扩展/全选抽验仍不赞（无头覆盖
    不到，同 S4 登记）。tree 构建与 verify 全量本轮按纪律
    未另跑，不记为已验。专项计划
    `docs/reports/plan_web_editor_text_run_20261205.md`
    （大改，另线推进）。
- SQLite 双写观察期计数器出口达成后翻旗标、发默认 sqlite
  切换版（见上）。
- 应用自定义备忘背景与 theme-color：已由统一根色落地（`apply_root_bg`
  同拍分发；编辑页整屏背景根单源 `80998559`），不再另线登记。
- 诊断残 gap 已立项（见
  `docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md`）：
  原生 PDF 成功链已有桥工具 `export_probe`；失败决策支
  S1 已落桥工具 `export_fail_probe`（受控注入断言
  `PDF make create/nav failed`、`PDF draw failed`，真机
  实跑未跑，见
  `docs/reports/impl_diag_gap_s1_pdf_fail_bridge_20261206.md`）。
  原选区端点 `EDIT xsel` 已随游程化退役，现行面由
  `editor_selection_crossline` 覆盖（收拢 `clear` 行断言为
  可选）。Web §54 S3 已收口（见
  `docs/reports/impl_diag_gap_s3_web_s54_20261206.md`）：
  PDF/导出失败记行入册并挂 `probe_export_fail_diag` /
  `smoke-rustweb-export`；`share` 等无头难激发项保持
  `diag:` 并注明原因；「有锚必 probe」加强未落地。S2
  选区可选收口仍按该报告默认关闭。
- 多人/同步、容量、iCloud：已定案归原生 app 阶段，Web 端不做
  （原生等开发者计划就绪后接入，当前仅留 backup provider 接口缝）。
- GitHub 历史重写后的缓存清理走工单通道，等平台处理，无仓库侧动作。

## 红线与文档索引（单点维护）

- 工程红线全文与速查总册：[`DEVELOPMENT.md`](./DEVELOPMENT.md)
  「〇、红线总册」+「一、工程红线」（含测试分工、Safari 站点
  数据不可轻清等条目），本文不重复维护。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)（现行必读、
  证据层与归档层名录），本文不重复维护。
