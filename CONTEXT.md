# Moment（此刻）— 项目上下文一览

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-20
> 定位：项目全景与现状一页纸：是什么、双端状态、地址与现行戳、待办大项。
> 事实源：项目现状声称以本文为准；更新触发：现行版本、生产戳或队列大项变化时。


供新会话快速接入：一页读完能上手。细节按文末指针查对应文档。

**本文目录**：

- [这是什么](#这是什么)
- [开发红线（单一真源）](#开发红线单一真源)
- [地址](#地址)
- [架构与目录地图](#架构与目录地图)
- [构建 / 验证 / 部署（一行版）【Web】](#构建--验证--部署一行版web)
- [当前状态（2026-12-19）](#当前状态2026-12-19)
- [待办大项](#待办大项)
- [红线与文档索引（单点维护）](#红线与文档索引单点维护)

> **接管开发先读 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)**：
> 全链路工作流一册齐全——双机分工（Web 全链本机、
> tree 只 iOS 出包（R22））与构建机访问、iOS
> 工具链构成、落码→传包→冒烟→取包→推送的完整命令链、
> 出包质量门与 UniFFI 坑、热更新指令通道改法、当前队列
> 指针。读完即可独立推进；本文只管项目是什么与现状，
> 一切流程细节以 WORKFLOW 为准。

## 这是什么

> 本节核对：2026-12-19

个人笔记应用「此刻」（英文名 Moment），打开就写、数据归用户本地。
当前线上实现是 **Rust 重构版**（scheme-B：Rust Core + Dioxus DOM Web）；
原版（React 18 UMD）已于 2026-11-25 瘦身轮整栈退役移出仓库
（仓库外只读归档 + git 历史可寻），行为规格口径已沉淀进
《设计规范》与 `docs/` 两份原版规范，不再是线上实现。
仓库：`Overtrees/Moment`（本地目录 `~/workspace/Moment`）。

## 开发红线（单一真源）

> 本节核对：2026-12-20

以下六条为开发红线单一真源正文；其余文档只引用
编号（R01/R02/R04/R06/R52/R51），判定细则见
`DEVELOPMENT.md` 一章对应条，纪律真源分工总索引
见 `DEVELOPMENT.md` 第〇章。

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

> 本节核对：2026-12-19

- 生产（Rust 版）：https://canopies-moment.pages.dev（现行戳与部署账见「当前状态」节与 CHANGELOG，本文只维护一处）
- SQLite 测试站：https://moment-sqlite-test.pages.dev（与生产严格分开）
- 原版线上（参照）：GitHub Pages（Overtrees/Moment）

## 架构与目录地图

> 本节核对：2026-12-19

- `rust/crates/core` — 文档模型、迁移通道（归一 + 逐篇隔离）、（R18）
  备份 ZIP、纯 Rust TeX→MathML 公式渲染（无 KaTeX JS）
- `rust/crates/storage` — SQLite 索引与 FTS5 trigram 全文检索、差量同步
- `rust/apps/web` — Dioxus 0.7 Web 应用（包名 `moment-web`）：
  `src/` 按 main/list/editor（含 bridge、cards、title、columns 等子模块）/
  settings/backup/diag/i18n/persist 等分工；样式 `styles/` 五文件
  （tokens→base→editor→panels，另 splash 开屏）；语言包 `lang/` 五包（zh-CN 内嵌兜底）
- `rust/apps/storage-worker` — 存储 Worker（SAHPool VFS + RPC 桥），
  阶段报告与设计稿都在此目录
- `rust/apps/ios` — iOS 原生版（SwiftUI + UniFFI 接 moment-core，
  测试签名 ipa 分发）：app 源码与 build/verify/smoke 脚本同目录；
  阶段回顾见 [`docs/archive/retrospect/retrospect-2026-11-21-27.md`](./docs/archive/retrospect/retrospect-2026-11-21-27.md)
- `rust/apps/sqlite-spike` — 阶段一 spike 已退役（2026-11-25 瘦身：
  代码删除，仅留 `SPIKE_REPORT.md`）
- `docs/` — 现行文档（DOCS 总索引、WORKFLOW、最近一期阶段回顾、用户向三份；旧五期回顾已归档 archive/retrospect/）与证据层 reports/、归档层 archive/
- 过程性审计与确诊报告统一在 `docs/reports/`（索引见
  `docs/DOCS.md`）；仓库根只保留现行文档（README / CONTEXT /
  CHANGELOG / TESTING + 开发/设计/架构三规范）

## 构建 / 验证 / 部署（一行版）【Web】

> 本节核对：2026-12-19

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
- 推送：见 `docs/WORKFLOW.md` 3.7（令牌只在 shell 内取用、逐批推、不攒批）（R33）

## 当前状态（2026-12-19）

> 本节核对：2026-12-19

- **导出优化口径（2026-12-19 线 AS）**：导出面板
  三行 Markdown/HTML/PDF，MD/HTML 点开子面板
  （MD 含单文件/资产包形态，超 10MB 估算默认
  资产包）；图片压缩双档（关/高保真 WebP q95
  不缩放/体积优先 q80+长边 2048），JPEG 源按
  档重编码、PNG 源 WebP 无损转码，选项双端持
  久化、默认关逐字节等价；PDF 恒原图不经压缩
  单点。账见
  `docs/reports/impl_export_optimize_20261219.md`。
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
- **iOS 现行包 1.4.0/191 已出包**（2026-12-19，出包头
  `c88e09c6` 起、main 头 13be0a8e）：GitHub Release
  v1.4.0（Moment-1.4.0-191.ipa 6,474,745 B，sha256
  71c29ac2…d8fd56）；文叔叔 https://c.wss.ink/f/seb3p2nxfv2（约 2026-12-20 19:18 CST 过期）。合流线 AI（子页全量适配）、AJ（网格
  左滑圆钮+白框根治）、AL（MD 导出空白根治+全矩阵）、
  AK（PDF 圆角比例单源）、AM（MD 资产包新形态+导入
  回读）、AN（图标量化撤销+渐变去色带）、压缩两项
  （zip-9+MathJax 裁剪；opt-s/WMO 撤项）、190 收尾
  （CI 假红根治、置顶帧通道、Web 探针四红根治）、SW
  幂等守卫。跨版理由：资产包为功能级新形态。包内核对、
  CI 终态与真机清单见 `docs/reports/release_1.4.0.md`：
  整档 verify_ios/rustweb/docs 全绿；一轮复证
  50477510097 build success，export-probe 137/140、
  gridswipe 至阶段 11、matrix 三绿一红——三项红
  代码层定性景层/基础设施假红并登记
  `docs/ci-false-red-registry.md` 放行（期限
  2026-12-26）。前版 1.3.9/190 真机终判未报，
  遗留项并入 191 清单一趟测；1.3.8/189 真机终判基本
  通过（导出项除外，线 AE/AL 随 190/191）。本包不含：
  caret 高随字号、斜杠令牌撤销粒度（待裁定）、
  WidgetKit 扩展、panic=abort（行为面待裁定）。版本线
  逐版账见 `CHANGELOG.md` 与各 release 报告。出包机位：
  模拟器验证 Revyl 优先、额度用完切 GitHub Actions，
  真机 ipa 本机交叉编译出包。
- **主干合并（2026-12-06）**：release/0.9.125 与 deploy 批七
  整树合入 `main`，`main` 为双端代码与文档真源；后续发布支
  自 `main` 分出、合回 `main`。处置账见 `docs/DOCS.md`。
- **Web 生产现行戳 `ac7567c632`**（2026-12-20）：
  含线 AU 多行直送输入边界收口（填充缺行根治，
  `docs/reports/audit_web_line_gap_20261220.md`）、
  线 AS 导出优化（重压缩双档+合并入口子面板）及
  此前 AT/AQ/AP/AO Web 面；verify_live
  LIVE == ARCHIVE 全等，deploy 档全过（新探针
  probe_line_gap PASS），probe_drag_sort 为三档
  归档同签名环境红已登记基线。同日戳链：
  `19c3076065` → `749a123917` → `8816aba79c` →
  `054ecfac12` → `112719268b`（sw CORE 存储条目
  改源单点声明，根治并发构建 sed 追加重复致
  cache.addAll 整批拒绝、SW 装不上）→
  `72438a7ffc`（线 AQ 首部署）→ `137030090d`
  → `8a0e8b4e9d` → `ac7567c632`，各戳字节层均 verify_live 全等。
  此前戳
  `2b825c39a5`（2026-12-18）含线 AG 收键盘后
  上滚抖动根治，账见
  `docs/reports/fix_subpage_rail_center_20261218.md`。
- **基线账（2026-12-05→07）**：双端 MD 双态生产化、
  重构全波次（Phase 0/波次 1/2、C2 保存世代、PDF
  全链路、W1/I1 编辑会话、Phase 2 瘦身、Phase 3
  文本下沉、Phase 4 消融）已合入 `main` 并随生产戳
  上线，known-red 基线清零；逐项账见 `CHANGELOG.md`
  与当期报告（如 `docs/reports/refactor_phase4_ablation_20261207.md`），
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

> 本节核对：2026-12-19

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
    已绿（verify_live 39/39 随生产戳 `2b825c39a5`）。专项计划
    `docs/reports/plan_web_editor_text_run_20261205.md`
    （大改，另线推进）。
- 纯 SQLite 默认已部署生产（见上）；真机复核判读
  Diag `backend mode=sqlite` + `boot load segments` 分段。
- 键盘两侧白与 188 出包已销账：面+链双通定案（`2a4c755c`
  合入 main `0a4d31bf`），四景像素达标、适配缺陷实证
  排除，188 已交付且真机白角终判通过；核心链路已入
  `docs/WORKFLOW.md` §8.18（`18318227`）。深色与降低
  透明度复核仍未报，归真机终判未报项。
- 191 真机终判未报：清单见 `docs/reports/release_1.4.0.md`
  「真机终判清单」一节（190 遗留 7 项+191 新项 7 项），
  一趟测完发一份日志对账；未报前不记通过。190 真机
  终判未报项已并入该清单。188 真机新报两缺陷（卡片
  空白建行上推、编辑页背景色回默认）已随 1.3.8/189
  修复，189 真机终判基本通过（导出项除外，线 AE
  随 190）。
- 红线 B 类 5 条已全部入册生效（随 1.3.8/189 合流）：
  B1′/B2′ 省时变体、B3 src 字段全域化、B4 同景图账
  入 verify_docs D6、B5 包内核对入 ARTIFACT [265]。
- 待裁定：caret 高随字号、斜杠令牌撤销粒度（190
  未含）；WidgetKit 扩展待个人 Developer 账号
  （签名 profile 不覆盖扩展 id）。
- 文档体系重构（2026-12-19 启动）：批 C 文档单源与
  D7/D8 门禁（规范见 `DEVELOPMENT.md` 7.9）落码中，
  批 D 报告结论状态补标、批 E 阶段回顾与 README
  截图重拍随后推进。
- 在跑/保留线（2026-12-19 实查 worktree，进度以各线
  报告为准）：`fix/grid-card-menu`、`fix/ios-wrap-tap-face`、
  `fix/ipa-slim`、`fix/ci-root-cause`、
  `repro/kb-avoid-tail-base`、`fix/sim-scene-once`；
  保留残留：avatar 弃支、launchfreeze 审计、
  verify187。各线当前进度待核。
- 应用自定义备忘背景与 theme-color：已由统一根色落地（`apply_root_bg`
  同拍分发；编辑页整屏背景根单源 `80998559`），不再另线登记。
- 诊断残 gap 已立项（见
  `docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md`）：
  原生 PDF 成功链已有桥工具 `export_probe`；失败决策支
  S1 已落桥工具 `export_fail_probe`（受控注入断言
  `PDF make create/nav failed`、`PDF draw failed`，真机
  2026-12-19 线 Y 转模拟器验 20/20，真机实跑仍未跑，见
  `docs/reports/impl_diag_gap_s1_pdf_fail_bridge_20261206.md`）。
  原选区端点 `EDIT xsel` 已随游程化退役，现行面由
  `editor_selection_crossline` 覆盖（收拢 `clear` 行断言为
  可选）。Web §54 S3 已收口（见
  `docs/reports/impl_diag_gap_s3_web_s54_20261206.md`）：
  PDF/导出失败记行入册并挂 `probe_export_fail_diag` /
  `smoke-rustweb-export`；`share` 等无头难激发项保持
  `diag:` 并注明原因；「有锚必 probe」加强随 B3（L1
  决策行 src 全域化+DD211 普查锁改判，2026-12-17 批准
  纳入）已随 189 入册。S2
  选区可选收口仍按该报告默认关闭。
- 多人/同步、容量、iCloud：已定案归原生 app 阶段，Web 端不做
  （原生等开发者计划就绪后接入，当前仅留 backup provider 接口缝）。
- GitHub 历史重写后的缓存清理走工单通道，等平台处理，无仓库侧动作。

## 红线与文档索引（单点维护）

> 本节核对：2026-12-20

- 开发红线六条正文：本文「开发红线（单一真源）」节。
  其余纪律逐条真源分工与判定指针总索引：
  [`DEVELOPMENT.md`](./DEVELOPMENT.md)「〇、红线总册」；
  单源规范见 `DEVELOPMENT.md` 7.9，本文为六条红线
  与项目状态的单源正文。
- 全仓文档索引与分层：[`docs/DOCS.md`](./docs/DOCS.md)（现行必读、
  证据层与归档层名录），本文不重复维护。
