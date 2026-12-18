# Moment（此刻）— 项目上下文一览

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-17
> 定位：项目全景与现状一页纸：是什么、双端状态、地址与现行戳、待办大项。
> 事实源：项目现状声称以本文为准；更新触发：现行版本、生产戳或队列大项变化时。


供新会话快速接入：一页读完能上手。细节按文末指针查对应文档。

**本文目录**：

- [这是什么](#这是什么)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署（一行版）【Web】](#构建--验证--部署一行版web)
- [当前状态（2026-12-17）](#当前状态2026-12-17)
- [待办大项](#待办大项)
- [红线与文档索引（单点维护）](#红线与文档索引单点维护)

> **接管开发先读 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)**：
> 全链路工作流一册齐全——双机分工（Web 全链本机、
> tree 只 iOS 出包）与构建机访问、iOS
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
- `docs/` — 现行文档（DOCS 总索引、WORKFLOW、五期阶段回顾、用户向三份）与证据层 reports/、归档层 archive/
- 过程性审计与确诊报告统一在 `docs/reports/`（索引见
  `docs/DOCS.md`）；仓库根只保留现行文档（README / CONTEXT /
  CHANGELOG / TESTING + 开发/设计/架构三规范）

## 构建 / 验证 / 部署（一行版）【Web】

> 本节为 Web 口径；iOS 构建/冒烟/出包一行版见
> [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第三、四章。

- 构建：`bash rust/apps/web/build.sh`（生产恒带 `MOMENT_SQLITE=1`、build.sh 默认即 1；`=0` 仅本地调试、产物禁部署）
- 静态门：`bash scripts/verify_rustweb.sh`（节数以脚本实跑为准）
- 单元：`cargo test`（workspace）
- 浏览器回归：本机分档跑（部署必跑档随 verify_live、夜间全量
  `bash tests/run_all_tests.sh` 合流后跑一次、L3 按需）
- 部署：归档显式步 + Pages API 部署器部署，
  `python3 scripts/verify_live.py --stamp <戳>` 核对 LIVE == ARCHIVE 为准；
  天气双 key 每次部署都要重新注入 staging（见开发规范第四节）
- 推送：见 `docs/WORKFLOW.md` 3.7（令牌只在 shell 内取用、逐批推、不攒批）

## 当前状态（2026-12-17）

- **首页网格口径（2026-12-18 平滑公式）**：判定按窗宽
  （iOS 读 DuoChrome.winSize 单源、Web 读视口宽）：
  <600 单列；通用路径 600–1129 三列（容器封顶 856、
  卡宽上限 260）、1130–1599 四列（1130 为卡宽连续
  点）、≥1600 五列（Web 容器放宽 1560，iOS 无此档
  硬件保 1240）；设备谓词强制四列：Duo 展开横与
  iPad 横屏（iOS 形态单点，Web 无设备谓词、951/1024
  窗走通用三列封顶）。网格容器与页眉收轴同消费封顶
  令牌（iOS gridContainerCap、Web --grid-cap）；Web
  铬面 1.18 档阈值 600 与 iOS 同谓词。账见
  `docs/reports/fix_grid_smooth_20261218.md`。
- **Duo 形态口径（2026-12-18）**：形态单点
  `DuoChrome.homeForm`——Duo 折叠/展开横走系统竖栏
  （trailing 安全区 ≥60）、展开竖走应用竖栏（几何签
  名认领：竖屏宽 600–767、高 ≤1024、顶安全区 ≥40），
  两者同 duoRail：页眉头像/搜索入右侧竖栏、搜索贴键
  盘胶囊、编辑页返回/更多入栏且标题坞居中原布局；
  手机横屏 phoneLandscapeRail、余 inline。竖栏几何
  令牌单点（railColumnWidth/railTopPad/railOffsetX/
  railContentReserve），网格竖栏形态顶占位 20、右预
  留认令牌。账见
  `docs/reports/fix_duo_unfolded_portrait_rail_20261218.md`。
- **iOS 现行包 1.3.7/188 已交付**（main `0a4d31bf`，Release
  v1.3.7 已覆盖，IPA 5,990,073 B）：合入启动盖层根治、
  键盘两侧白面+链双通（四景像素达标、适配缺陷实证排除）、
  键盘避让、头像 press attach 根治、搜索旋转死胶囊根治；
  verify_ios 整档 ALL PASS、CI 双绿（Duo 景三次死于
  display port 基础设施未取得）。真机首趟终判（2026-12-17
  09:21 日志）：白角（搜索/天气浅色+src 三路对账）与冷启
  通过销账，覆盖装机 memos=19 对账成立；避让三路、头像
  长按、深色/降低透明度、搜索旋转手感等仍未报，不得记
  通过（未闭环现行账见「待办大项」）。1.3.7 覆盖特裁已
  终结，下版正常迭代。版本线逐版账见 `CHANGELOG.md` iOS
  分组账与各 release 报告，十天脉络见
  `docs/retrospect-2026-12-07-16.md`（其第十一节为 12-16
  晚快照，销账承接注见该节首）。出包机位：模拟器验证
  Revyl 优先、额度用完切 GitHub Actions，真机 ipa 本机
  交叉编译出包。
- **主干合并（2026-12-06）**：release/0.9.125 与 deploy 批七
  整树合入 `main`，`main` 为双端代码与文档真源；后续发布支
  自 `main` 分出、合回 `main`。处置账见 `docs/DOCS.md`。
- **Web 生产现行戳 `1689723aca`**（2026-12-16，main
  `969a6cbe`）：图卡异步定高光标补推根治（geom-settle：
  ResizeObserver 内容面几何落定触发补推、手动守卫不强拉
  回、滚动量向外取整恒达 12 边距），verify_live
  LIVE == ARCHIVE、deploy 37/37 全绿，账见
  `fix_web_geom_settle_20261216.md`。此前戳 `fc78afa3e3`
  为 2026-12-15 批（键盘避让/引用原子/标题胶囊/玻璃边/
  九宫格组词）。再前 `2a2c930a62`（部署树 HEAD `135b2fa`，
  deployment `99b8d45d`）：重构全波次合流——行为锁
  W-a/W-b/W-c/W-d、存量 4 红根治、W1/I1 编辑会话、
  Phase 2 瘦身、Phase 3 文本下沉、Phase 4 消融、
  deploy 6 红修复；verify_live 整档 LIVE == ARCHIVE、
  deploy 30/30 全绿零登记红。上一戳 `524bf362d9`
  合流首部署，再前 `b2f873ae86` 为 C2+PDF 批。
  部署账见 `deploy_web_refactor_final_20261208.md`。
- **重构波次状态（2026-12-07）**：Phase 0、波次 1、三缺陷批、
  波次 2、C2、PDF 全链路已合入并随生产戳上线；行为锁
  W-a/W-b/W-c/W-d、存量 4 红根治（known-red 基线清零，
  `fix_known_red_20261207.md`）、W1 Web 编辑会话、I1 iOS
  编辑会话、Phase 2 瘦身、Phase 3 文本下沉（FFI 52 项、
  复用率 12.88%）已合入 `main` 并随重构全波次生产戳
  `2a2c930a62` 上线（本条为 12-07 基线账，现行戳见上条）。
  deploy 档现 30 支
  （W-b 数据面五支升档：合并导入覆盖门、双写漂移、
  杀页恢复等），known-red 零登记。
- **Phase 4 消融批（2026-12-07，分支 feat/phase4-ablation，已合入 main 并随重构全波次戳上线）**：回收纯逻辑 / base64 / fnv 端侧重复下沉 core 单源（fmt 已由 Phase 3 先行、本批重复实现合流销账），Web 直调、iOS 经 FFI 签名门面消费（FFI 契约 52→56 项）；复用率（Phase 0 口径）12.89%→13.51%。卡块与 Phase 3 文本面零触碰。账见 `docs/reports/refactor_phase4_ablation_20261207.md`。
- **12-05→06 已落地（基线摘要）**：双端 MD 双态生产化；
  Web 待办预览翻勾、AL-7 落点、Home/End 收本块；导出 HTML 圆
  勾选（双端）与图 MIME 嗅探；斜杠补块级公式（`SLASH_CMDS`
  24→25）与 wasm 预算按 8KiB 粒度续加；日常回归按
  `--from-diff` / 场景切片分流。细节见 `CHANGELOG.md`、
  `release_0.9.126.md`、`release_0.9.127.md`、`deploy_web_batch8_20261206.md`；
  可复用分诊与锁面收口见 `docs/WORKFLOW.md` §8.13–8.14。
- **纯 SQLite 默认（用户 2026-12-08 裁定提前切换）**：停 IDB
  镜像写与冷启备忘对账（附件孤儿回收仍异步跑）；IDB 只留
  OPFS 不可用会话降级与 `?backend=idb` 救援/回滚入口（旧
  镜像冻结不再更新、回滚只能拿旧数据），`dual` 仅显式值可
  达、观察期计数停计。原观察期出口判据（≥14 天且 ≥30 次
  冷启对账全等）未达成即切，为用户裁定非判据达成。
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


- Web MD 双态 / hashtag 蓝字形 / 待办预览翻勾 / 分割线与块级
  公式双态 / 导出圆勾选与 MIME 嗅探：已部署生产（现行戳见
  「当前状态」节）。合流全量分诊背景（38 FAIL
  中真缺陷 2 处已修，余为漂移/基线/环境）见 `b6c93c5d`，
  不再作「未部署」门控。
- 线上消费方复验（12-06 基线戳）：导出、设置页、块编辑、
  w3、备份相关套件全绿。此前假红已按产品口径收口——w3
  列表/代码按双态断言；设置语言行对准 `.list-item`；诊断页
  去掉旧「复制全部」改对应当前「导出」；blocks 方向键按选区
  `bid` 断言、callout 失焦当时对齐 AL-5（2026-12-07 已改判焦点转移即提交）。夹具改走仓内
  `tests/fixtures/web-smoke.zip`（仓库外 `real_backup.zip`
  仍为可选外检 T-2，未写入、未冒充）。原登记红
  （`probe_bridge_input` B-12、`probe_canvas_focus`、
  `probe_slash_anchor` K5、`probe_b_group` B-7）已于
  2026-12-07 根治删行，known-red 基线清零。
- PDF 自绘阶段二已落码并随生产戳 `b2f873ae86` 上线
  （2026-12-07）：换核自绘优先回落打印链、全块真绘、
  公式栅格+衬底、预取/注释/双栏/合并齐，遗留见
  `pdf_chain_completion_20261207.md`；单长页一页合成已落地（12-09），iOS 面真机终判未报。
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
    B-8 两断言实跑已过（S4 机制面更换的终判成立）；
    B-12（长-短-长连按 Up 目标列）已于 2026-12-07
    定因量法错并修绿，known-red 清零。D-1「查询超 30 字后面板关闭」S5 本轮曾红，
    已对账消解（2026-12-07 卫生线）：同项经
    `docs/reports/probe_drift_rootfix_20261206.md` 定因
    为探针量法（点击落在开屏覆盖窗内被吞、键入落空，
    非产品抑制口径缺陷），`clickBlockCenter` 补就绪门
    后 D-1 三子断言（URL 不弹/超长关/对照弹）连跑
    5/5 全绿；现行
    探针已带就绪门。此 D-1 与跨段复制段间单 `\n` 裁定
    的同名 D-1、诊断/语言页动画落点的同名 D-1 无关，
    引用须消歧。触摸手柄
    选区与真机 WebKit 原生扩展/全选抽验仍不赞（无头覆盖
    不到，同 S4 登记）——S5 剩余未结即此真机面，探针面
    已绿（verify_live 37/37 随生产戳 `1689723aca`）。专项计划
    `docs/reports/plan_web_editor_text_run_20261205.md`
    （大改，另线推进）。
- 纯 SQLite 默认已部署生产（见上）；真机复核判读
  Diag `backend mode=sqlite` + `boot load segments` 分段。
- 键盘两侧白与 188 出包已销账：面+链双通定案（`2a4c755c`
  合入 main `0a4d31bf`），四景像素达标、适配缺陷实证
  排除，188 已交付且真机白角终判通过；核心链路已入
  `docs/WORKFLOW.md` §8.18（`18318227`）。深色与降低
  透明度复核仍未报，归真机终判未报项。
- 188 真机新报两缺陷修复中：卡片-only 笔记点下方空白
  新建行不自动上推（reveal 落定后几何再变无复核，线 G
  复现景在跑）；编辑页背景色 8 色选后瞬间回默认（1.3.6
  正常、188 回归，线 H 按合流 diff 定因中）。修复出包
  后真机复验，未出包前不记通过。
- 红线 B 类 5 条已全部批准纳入（2026-12-17）：B1/B2 以
  省时变体落码（复用核心景截图扫描+路径触发+出包固定
  包，线 I）、B3 src 字段全域化（线 K）、B4 同景图账入
  verify_docs D6 与 B5 包内核对机器化（线 J）；入册完成
  前按现行景口径执行。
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
  `diag:` 并注明原因；「有锚必 probe」加强随 B3（L1
  决策行 src 全域化+DD211 普查锁改判，2026-12-17 批准
  纳入）落码中，未入册前不记落地。S2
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
