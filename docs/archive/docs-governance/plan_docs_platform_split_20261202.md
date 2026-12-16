# 立项报告：文档体系 Web / iOS 平台区分治理（plan_docs_platform_split_20261202）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


立项：用户 2026-12-02 指示——所有文档必须做好 Web / iOS 两端
区分：哪些议题可以用同一种方式操作治理、哪些必须按各自特征
分别解决，都要成文可查。本线只交付两件：平台区分总则成文
（新文档 `PLATFORM.md`）+ 既有文档缺标盘点（本报告）；对既有
文档只盘点不改，逐份补标由后续线执行。

## 一、框架判据

总则采用「三问定类」：

1. **能力来源**是否平台原生——两端拿到的原生能力是否同物；
2. **故障/验证环境**是否同构——一端结论能否作另一端证据；
3. **数据与发布通道**是否共享——同一实现/格式/部署链与否。

三问皆共享/同构 → **同治**；规格应一致但有一问为否 →
**同规异法**；能力单端独有或已定案分行 → **分治**。判据与
既有定案的关系：

- 「行为等价优先于形态 1:1」（`DESIGN.md` 一，2026-11-24 定）
是同规异法的总依据：同规异法保的正是行为/规格一致、形态
按端；
- 「Web 的做法若是平台妥协则不抄、走原生系统能力」（原生口径
细化，2026-11-26）是同规异法下实现面的选择规则，已写入
总则二；
- 「设备匹配验证」（`DEVELOPMENT.md` 三）是分治类验证面互不
作数的既成纪律，本立项把它从测试面推广为全议题判据之二；
- 归类可改判且须留痕：公式渲染 2026-12-01 自同治（core
TeX→MathML）改判分治（iOS 改 MathJax JSC-SVG）为现行先例。

三类的治理规矩（同治=单点事实源禁单端分叉；同规异法=规格
单源、实现按端、变更同批评估、分叉显式登记；分治=独立
立项验证、禁强行对齐）全文见 `PLATFORM.md` 二，本报告不重复。

## 二、盘点表来源对账

`PLATFORM.md` 三盘点表 28 行，逐行对账来源如下（均为现行
文档/报告原文核对，非印象）：

| 议题 | 类 | 对账来源 |
|---|---|---|
| 文档模型/数据格式/迁移通道 | 同治 | `DEVELOPMENT.md` 二「数据格式/写路径与迁移」；core 为两端共用实现（`CONTEXT.md` 架构地图） |
| 备份 ZIP | 同治 | `DEVELOPMENT.md` 二（ZIP 结构与整包替换）；`docs/user/data-safety.md`（两端同包、入口分端） |
| 数据四维/Diag 纪律/证据分级 | 同治 | `DEVELOPMENT.md` 一第 9、10 条（红线 7、8，条文未分端） |
| Diag 容量 2000 | 同治 | `docs/reports/fix_diag_cap_2000.md`（题名即「双端同步」） |
| 语言包内容 | 同治 | `docs/reports/plan_native_i18n.md`（五语各 268 键单源、原生复用 Web JSON 入 bundle） |
| 语言默认解析 | 同规异法 | 同上（原生全新装跟随系统/存量 zh-CN 解析；Web 按需下载 + 缓存为 Web 面） |
| 编辑器行为规格 | 同规异法 | `DESIGN.md` 一总则（行为等价优先）与四（编辑器口径） |
| 开屏 | 同规异法 | `DESIGN.md` 八（总时长与原生有意分叉）；Web 单色+合成层呼吸见分支 `feat/web-splash-rust-page` 的 fix_web_splash_anim_root 与 opt_web_splash_pacing 两报告（待合流，合流后转正为仓内引用）；iOS 静态帧真源 `rust/apps/ios/app/icon-src/README.md`；原生开屏冻结见 `docs/archive/audit-full-parts/audit_full_20261129.md` B-4/B-5 登记 |
| 根背景色/玻璃 16% | 同规异法 | `DESIGN.md` 八两条（#DAE3F0 原生令牌单源、Web 同步；玻璃两端同值 16%、实现值分端） |
| 备忘背景图 | 分治 | `DESIGN.md` 八 BG173 条（明写「Web 无备忘背景图呈现面，本项为原生口径」） |
| 文字大小 | 分治 | `DESIGN.md` 八设置结构条（「Web 文字大小保持自有三档，与原生有意分行」） |
| 字重两档 | 同规异法 | `DESIGN.md` 八（两档随系统、FontFactory/FontHub 单点）；Web 400/700 映射见字重线报告 `docs/reports/` feat/font-weight 系列 |
| 设置页结构 | 同规异法 | `DESIGN.md` 八（结构定案；Web 无天气卡为既成差异） |
| 图片门禁 | 同规异法 | `DESIGN.md` 八（2026-11-29 钉死、11-30 扩围头像与背景豁免） |
| 块拖拽拾起 | 同规异法 | `DESIGN.md` 四（触摸 480ms / 桌面 280ms）；`docs/reports/fix_drag_pickup_round3.md`（原生 DragPressEngine 同值） |
| 首页封面派生 | 同规异法 | `DESIGN.md` 五（派生规则定案）；原生解码池面见 `docs/reports/fix_cover_bucket.md` |
| 双栏 | 同规异法 | `ARCHITECTURE.md` 四「双栏数据骨架」；宽屏流式不跨栏裁定见 `DESIGN.md` 四/八 |
| 安全区与视口 | 同规异法 | `DESIGN.md` 七（env 运行时取值）；`DEVELOPMENT.md` 一第 5 条；100dvh 否决见 `docs/reports/audit_safearea_report.md` |
| 状态栏明暗 | 分治 | `docs/retrospect-2026-11-25-12-02.md` 二（带区采样器 + preferredStatusBarStyle 根治账）；Web theme-color 交接见开屏线报告 |
| 公式渲染 | 分治 | `docs/reports/refactor_math_jsc_svg.md`（JSC 路线裁定、core MathML 退出 iOS 成像链）；Web core 渲染见 `CONTEXT.md` 架构地图 |
| 天气 | 同规异法 | `DEVELOPMENT.md` 四（双 key、部署注入纪律——Web 面）；`docs/archive/weather/feat_weather_i18n.md`（原生自填的只有 API key、状况文案五语） |
| 存储后端 | 分治 | `DEVELOPMENT.md` 二「存储后端」（IDB/SAHPool/双写皆 Web 面）；`rust/apps/storage-worker/PHASE3_DESIGN.md`；出口 2026-12-12 见 `CONTEXT.md` 当前状态 |
| 多人/同步 | 分治 | `DEVELOPMENT.md` 五（定案原文） |
| 诊断检测路（桥） | 分治 | `docs/WORKFLOW.md` 5.4（桥为 App 内、iOS 面）；Web 无 DD211 等价锁见 `CONTEXT.md` 待办与 `docs/retrospect-2026-11-25-12-02.md` 一百五十一行 |
| 救援与热更新 | 同规异法 | `docs/WORKFLOW.md` 5.1/5.2（原生指令通道与安全模式）；Web 救援层见 `DEVELOPMENT.md` 四与 `docs/user/troubleshooting.md` |
| 测试与验证 | 分治 | `TESTING.md`（题名即 Rust Web）；`docs/WORKFLOW.md` 四（iOS 冒烟门与真类型检）；纪律同治部分见 `DEVELOPMENT.md` 三 |
| 部署与发布 | 分治 | `DEVELOPMENT.md` 四（Pages 部署 + verify_live）；`docs/WORKFLOW.md` 三（iOS 出包链）与 5.3 |
| 签名与平台能力 | 分治 | `CONTEXT.md` 当前状态（测试签名、卖家路线关闭、等个人 Developer 账号） |
| 代码推送 | 同治 | `PUSH.md`（双端共用同一 PAT 通道） |

口径说明：开屏一行中 DESIGN §八的旧表述（根背景持渐变）已被
单色定案取代——那是文档时效问题（审计 D1 面），本线按现行
事实写盘点、只登记不代改。

## 三、既有文档缺标盘点

抽查面：现行必读 20 份（`DOCS.md` 一的 10 份 + 用户向 4 份 +
阶段回顾 2 份 + 存储 Worker 4 份）及模块内高频 3 份（SPIKE /
icon-src / fixtures）。判据：应标平台而未标、或两端混写一节
而读者无法分辨适用面。逐项定位到节：

### 需补标（按严重度）

1. **`ARCHITECTURE.md` 全文未标 Web 面（重）**：实测全文 iOS
提及 0 次，内容全是 Web 实现（运行单元、web 模块地图、
SAHPool 落点），但标题只写「Rust 版结构与流向」、§一未
声明本文边界；iOS 架构（宿主结构、FFI 接缝）在现行文档
中无对应权威落点。建议：标题/§一补「本文覆盖 Web 实现；
iOS 架构见 WORKFLOW 三与阶段回顾」边界行，iOS 架构成文
另行立项评估。
2. **`DEVELOPMENT.md` 二「存储后端」节未标 Web（重）**：
IDB 结构、SAHPool、双写观察期全是 Web 面，节题与节首均
无端标；iOS 存储（core SQLite）不在本节，读者易把双写
口径误读为双端。建议节首加标并补一行 iOS 指针。
3. **`DEVELOPMENT.md` 一红线第 4、5 条表述为 Web 口径未标
（中）**：第 4 条「全局样式表四文件」是 Web 实现面、第 5
条 `env(safe-area-inset-*)` 是 Web 写法，二者位于双端红线
章内未标端；iOS 对应口径（令牌/图标单源文件、系统 safe
area）未并列。建议两条各补端标与对端一行。
4. **`DEVELOPMENT.md` 三「测试纪律」混写标法不一（中）**：
前四条为 Web 口径（box 全量等）无标，后两条 iOS 以加粗
前缀标——同节两种标法。建议整节按条加//
标。
5. **`DEVELOPMENT.md` 四「部署与推送纪律」未分端（中）**：
Pages 部署、天气 key 注入（Web 部署专属）与双端共用的
推送纪律混排一节。建议按条加标，天气 key 条标。
6. **`CONTEXT.md`「构建 / 验证 / 部署（一行版）」整节 Web
口径未标（中）**：构建命令、verify 38 节、box 全量均为
Web 面，同节无 iOS 一行（冒烟/出包指针）。建议节首标
并补 iOS 一行指针至 WORKFLOW 三/四。
7. **`CONTEXT.md`「红线速查」混排未分标（低）**：双端红线与
Web 专属条（站点数据不可轻清）同列无标。建议逐条加短标。
8. **`docs/WORKFLOW.md` 四「质量门」整章 iOS 口径章题未标
（中）**：smoke_ios/verify_ios/真类型检全为 iOS 面，章题
无标（正文条目自带 ios 字样，部分缓解）。建议章题加
，Web 质量门指针补一行（TESTING/verify_rustweb）。
9. **`docs/WORKFLOW.md` 六「红线与口径速查」混排未标
（低）**：一句话版速查中双端/iOS/Web 条目无类标。建议与
PLATFORM 类标对齐逐条加标。
10. **`DESIGN.md` 一~七来源端未标（中）**：主体是原版/Web
沉淀口径（如七「安全区与视口」的 env() 写法为 Web 面），
与原生实现并存的条目无分标，读者须自行判断哪条管哪端。
建议逐节加标；七尤其要标明 env() 为 Web 落法、原生走
系统接口（同规异法）。
11. **`DESIGN.md` 八标法不一（低）**：玻璃条标「两端同值」、
背景图条标「原生口径」、文字大小条标「与原生有意
分行」，但字重条、设置结构条未逐项写两端落点。建议按
总则四的类标统一补齐（与盘点表逐行对齐）。
12. **存储 Worker 三件未标 Web（中）**：`PHASE2_REPORT.md`、
`PHASE3_DESIGN.md`、`PHASE3_REPORT.md` 均为 Web 存储
专属，标题与状态行无端标（目录位置部分缓解）；其中
PHASE3_DESIGN 状态行只写「已拍板并落地」未标端。建议
三件状态行各补一标。
13. **`DEVICE_GATE_CHECKLIST.md` 标题易混（低）**：Web 测试
站清单须在 iPhone 浏览器执行，题名「真机检查清单」与
iOS 原生真机验收同名易混；正文已声明独立测试站（部分
缓解）。建议题名或首行补「Web 测试站」限定。
14. **`CHANGELOG.md` 的 Unreleased 节归属端不明（低）**：
位于 iOS 里程碑节之后、原版 2.x 之前，后续补条易放错
端。建议节内注明归属或拆分双端各一。
15. **`DOCS.md` 索引条目多数未标平台面（低）**：如 TESTING
条未注 Web、WORKFLOW 条未注 iOS 主线。建议索引行尾加
短标，与总则四类标同套；本线新增的 PLATFORM 条已按此
写，作为样例。
16. **`PUSH.md` 未声明适用面（低）**：实为双端同治（两端
代码同仓同通道），文内未写。建议首部补一行。
17. **`rust/crates/core/tests/fixtures/README.md` 未标同治
（低）**：语料为 core 层双端共用，未声明。建议补一行。

### 正面样板（无需修，供补标线照抄）

- `docs/user/guide.md`、`data-safety.md`、`troubleshooting.md`：
逐节标「两端一致/分端写清」，troubleshooting 明确分 Web
救援面板节与 iOS 闪退节；
- `docs/retrospect-2026-11-21-27.md` 与 `retrospect-2026-11-25-12-02.md`：
Web / iOS / 跨端（共沉淀）三章分立；
- `CHANGELOG.md` 主体：Rust 版生产里程碑与 iOS 原生版里程碑
分节（仅 Unreleased 一节归属不明，见上第 14 条）；
- `TESTING.md`：题名即标 Rust Web（仅缺一句「iOS 测试见
WORKFLOW 四」的指针，可在补标时顺手加）；
- `README.md`：并行调优线（提交 12899c05）已逐项标注平台
区分，本盘点不再列；
- `rust/apps/ios/app/icon-src/README.md`、`rust/apps/ios/spike/SPIKE.md`：
iOS 专属且首行/目录自明。

## 四、后续执行建议

1. **补标线（小批、一次做完）**：按第三节 1–17 条逐份补标，
顺序按严重度：ARCHITECTURE 边界行 → DEVELOPMENT 二/三/
四/一 → CONTEXT 两节 → WORKFLOW 四/六 → DESIGN 一~八 →
存储 Worker 三件 + DEVICE_GATE → CHANGELOG/DOCS/PUSH/
fixtures 收尾。每处只加标与指针、不改口径本身；改完
verify_docs 复跑。
2. **iOS 架构落点评估**：ARCHITECTURE 的 iOS 空白是盘点中
唯一的「缺文档」而非「缺标」——是否新立 iOS 架构节或
独立文档，建议随下一次 iOS 大线顺带裁定，不在本立项内。
3. **防复发**：新现行文档入库时按总则四带类标；可评估给
verify_docs 加一项轻量检查（现行规范类文档节标题类标
覆盖率），属语义层对账（审计 D6 面），另行立项。
4. **盘点表保鲜**：新议题落地按总则五回填盘点表一行；
每期阶段回顾顺手核一遍盘点表与两端现状是否脱节。

## 五、本线交付与验证

- 新增 `PLATFORM.md`（根目录，命名从 D8 统一风格：英文名、
与 ARCHITECTURE/DESIGN/DEVELOPMENT 同列）；
- `docs/DOCS.md` §一现行必读新增 PLATFORM 一行（行级小改）；
- 本报告（盘点与建议，只盘点不改他文）；
- verify_docs 四项全绿（见提交账）；与并行三线（命名统一
cd90aa8d、用户三小页+英文 README 741503ca、README 调优
12899c05）已在其提交后对账，本线文件与其零交叠。

## 六、补标处置账（2026-12-02 执行，用户裁定）

第三节 17 条已逐处读现行文本与对应实现核对归属后落标，
只加标与指针、不改口径本身。逐条处置：

1. ARCHITECTURE：§首补「本文边界【Web】」行（覆盖 Web 实现、
core 数据模型两端同源、iOS 架构见 WORKFLOW 三与阶段回顾）。
2. DEVELOPMENT 二「存储后端」：节题加【Web】+ 节首分治说明
与 iOS 指针（PLATFORM 盘点表「存储后端」行）。
3. DEVELOPMENT 一第 4、5 条：各加【同规异法】标并补对端落法
一行（第 4 条补 iOS 令牌/图标单源文件；第 5 条补 iOS 系统
safe area 接口）。
4. DEVELOPMENT 三「测试纪律」：逐条加标——编译级自检【Web】、
全量回归【Web】、设备匹配验证【双端】（按 PLATFORM 盘点表
「测试与验证」行纪律层同治口径）、批落码全量【Web】、
真类型检【iOS】、出包冒烟门【iOS】。
5. DEVELOPMENT 四「部署与推送纪律」：逐条加标——构建部署
【Web】、天气 key 注入【Web】、救援层基线【Web】、
推送【双端】、并行落码【双端】。
6. CONTEXT「构建 / 验证 / 部署」：节题加【Web】+ iOS 一行
指针（WORKFLOW 三、四章）。
7. CONTEXT「红线速查」：双端条标【双端】、站点数据条标
【Web】；安全区条改写为双端落法并列（Web 为 env、iOS 为
系统接口）。
8. WORKFLOW 四「质量门」：章题加【iOS】+ 章首补 Web 质量门
指针一行（TESTING / verify_rustweb）。
9. WORKFLOW 六「红线与口径速查」：逐条加标——开发规范六条、
行为等价、退役删除、样式全局、测试分工、诊断落地、安全区、
逐批推送为【双端】，Safari 站点数据为【Web】；安全区条同步
改为双端落法并列。
10. DESIGN 一~七：逐节补「适用面」行——一【双端】、
二【同规异法 · Web 落法】、三【同规异法 · Web 落法，
iOS 图标单源 MomentIcons.swift】、四【同规异法】、
五【同规异法，首页网格数值为 Web 落法】、六【Web，
Diag 页双端同规】、七【同规异法，env() 为 Web 落法、
原生走系统 safe area 接口】。
11. DESIGN 八：逐项统一类标——玻璃【同规异法】、默认背景
【同规异法】、BG173【分治 · iOS】、设置页结构【同规异法】、
字重【同规异法】并补 Web 落法（400/700 映射）一句、
图片门禁【同规异法 · 两端同规】、Web 开屏【分治 · Web】。
12. 存储 Worker 三件：PHASE2_REPORT、PHASE3_REPORT 的端标
已由文档元信息头【Web】承载（结构治理批已落），本批只补
PHASE3_DESIGN 正文状态行【Web】+ iOS 指针半句；证据层
标题原文不动。
13. DEVICE_GATE_CHECKLIST：题名改「真机检查清单（Web
测试站 · 请在 iPhone 浏览器上照做）」，与 iOS 原生真机
验收消歧。
14. CHANGELOG Unreleased：节首补归属注【Web】（iOS 未发布
变更随里程碑各版条目记）。
15. DOCS 一索引：逐行行尾加短标（ARCHITECTURE/TESTING
【Web】、WORKFLOW【双端 · iOS 主线】、DESIGN【双端 ·
同规异法】、PUSH【双端 · 同治】，余【双端】，PLATFORM
原行已有【双端治理】不动）；二「存储 Worker」组题加【Web】。
16. PUSH：首部补适用面一行【双端 · 同治】。
17. fixtures README：正文补适用面一行【双端 · 同治】
（core 语料两端同验）。

附带：TESTING §〇补 iOS 指针一句（盘点第三节正面样板注
记的顺手项）。无不确定未标项：全部 17 处归属均有 PLATFORM
盘点表或实现实证支撑，无硬标。
