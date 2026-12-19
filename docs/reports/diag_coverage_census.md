# 原生诊断覆盖普查与普查锁收口（feat_diag_coverage_census）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


## 一、立项

用户 2026-11-21 立硬规矩「每个功能模块、每个页面都要接入诊断日志」、2026-11-26 令原生诊断覆盖与 Web 全面对齐。此后覆盖分批落了大半，但始终靠记性补：2026-11-30 晚公式上屏环无判读面，同一症状三轮返工，用户 20:30 追问「没落地？」。本线把覆盖从「靠记性分批补」改判为「普查锁构造强制」：全量普查出矩阵、缺口逐项归属、覆盖本身进 verify 构建门——新模块/新页面/新文件不带覆盖过不了 verify。

基线 main 5c0eca07（0.9.88），分支 feat/diag-coverage-census（worktree Moment-diag-coverage）。不推送、不出包，随 0.9.90 车。

## 二、普查方法（真值源与提取口径）

- **记行面**：全仓 `DiagLog.shared.log/logOnce/logErrorOnce` 调用点静态提取（字面量感知扫描，含插值折叠），基线共 **514 处**，逐文件计 level 分布（info/warn/error）。
- **判读面**：`UITestSurfaceEntry(` 构造全量提取（id + state 字典键，含 home.row 的 var 建字典形态），基线 25 处构造 / **23 个 distinct id**；`UITestProbes.ids` 共 **9 件**量测探针。
- **模块划分**：按功能域（页面 + 子系统）划 23 个模块认领全部 63 个 .swift 文件（基线 62 + 本线新增清单文件 1），文件↔模块映射以清单为声明真值源、普查双向对账。
- 四列口径：**迁移** = 关键状态迁移有记行；**终态** = 异步/流程终态（成功/失败/超时）有记行；**判读** = 呈现/上屏有注册面 state 键或量测探针可回读；**失败** = 失败记行带 reason（或有 .warn/.error 记行点，或 failNote 写明失败证据实际留痕处）。

## 三、覆盖矩阵（基线 0.9.88 + 本线补齐后）

| 模块（文件数） | 迁移 | 终态 | 判读 | 失败 reason | 备注 |
|---|---|---|---|---|---|
| app（1） | ✓ EDIT flush 三源 | ✓ | — 无自有面（场景面代） | ✓ error | 进程级冲刷/开屏图失败 |
| home（2） | ✓ rows derived/sync、搜索胶囊 | ✓ | ✓ home.view 17 键 + home.row（form/coverFileId/pinned/title） | △ info-only（failNote：失败在 library） | 行集纯核 MomentHomeRows 零记行、由本模块消费面覆盖 |
| editor（10） | ✓ 全集（open census/md/slash/undo/drag/scroll/title/focus claim） | ✓ | ✓ 10 面 | ✓ | Undo 纯核零记行、模型层 EDIT undo 族覆盖 |
| background（1） | ✓ BGBAND/BGSEAM/BGHOST | ✓ BGAPPLY 全账（行在 media 文件） | ✓ editor.background applied vs target 双键 | ✓ | **显示面金标准**：目标态与已应用态双键可对账 |
| md（2） | ✓ MATH queued | ✓ ready/failed/timeout 三终态 | △ 经 blockRow#math 读 store 态；**上屏实态原缺位** → fix/math-display-link 已补 display 键（见 §四-1） | ✓ failed 带 reason、timeout 独立终态 | Marks 纯派生零记行、本模块消费面覆盖 |
| media（4） | ✓ IMG 全链（prefetch/disk/load） | ✓ load ok/retry | ✓ image.item/block（hasImage/failed/viaCache）；IMG present via 记行归 0.9.89 SK 线 | ✓ SVG error；IMG 失败经 retry/nosource 行 | ImageLoad 纯核零记行、本模块 IMG 行覆盖 |
| imagepage（1） | ✓ open/close | ✓ nat=error | ✓ image.view 几何全键（natW/fitW/failed） | ✓ | |
| library（4） | ✓ LAUNCH/SEED/导入导出/软删定删全集 | ✓ | — 数据层无呈现面（app_state 代） | ✓ 36 处 error 全带因 | PendingDeletion 纯核/Launch 步表/BlockKind 类型表零记行、漏斗行在本模块 |
| settings（4） | ✓ enter/route/各子页 enter | ✓ | ✓ settings.view/backup/gestures/weather | ✓ | |
| permissions（1） | ✓ enter/request/lan probe | ✓ result= 状态值 | ✓ **本线新增 settings.permissions（13 项 token 键）**，原缺位 | △ 状态即证据（failNote） | |
| diag（3） | ✓ | ✓ | ✓ settings.diag/diaglog | ✓ | 含本线清单文件 |
| recycle（1） | ✓ enter/select 全集 | ✓ 批量结果经漏斗行 | ✓ **本线新增 settings.recycle（count/selecting/selected/confirming）**，原缺位 | △ 漏斗行代（failNote） | |
| bridge（10） | ✓ state/session/tool/scenario/uitest 全集 | ✓ | ✓ settings.bridge（linkState/paired/scopes/callsCount） | ✓ error code= 全集 | Transport 薄层零记行（事件归协调器行）、Protocol/QR/CappedScroll 同模块 |
| liveops（4） | ✓ start/update/end | ✓ reason= 四值（含 system） | △ 无注册面：呈现本体（灵动岛/锁屏）在系统侧，状态经 OPS 行 + app_state 代读 | ✓ skip reason= 三值 | 呈现样式盲区见 §四-4 |
| weather（1） | ✓ 双源 fetch/fallback | ✓ fetched provider= | ✗ **呈现无判读位**（首页天气块无面键）→ 登记 §四-6 | ✓ provider=fail/locate failed | |
| opsrescue（2） | ✓ directives/RESCUE action | ✓ | △ app_state opsBootApplied/bootMode 代（救援页在开库前阶段、注册表不可达，面 N/A 定性） | ✓ | |
| splash（1） | ✓ phase 五段 | ✓ phase exit | — 冻结面（用户「开屏不动」裁定）只登记 | △ failNote（失败证据在 LAUNCH/SMOKE） | |
| statusbar（3） | ✓ flip/appearance | ✓ | ✓ 量测探针 statusbar_appearance/statusbar_band 代注册面 | △ fallback/defer info 行（failNote） | Pixel/Root 呈现承载零记行、引擎行在本模块 |
| export（1） | △ 本体仅 PDF make 两失败行；发起/成功行在 editor（单篇导出）与 library（导出备份） | ✓ | — 无呈现面 | ✓ error | 跨模块拼齐、矩阵注记 |
| video（1） | ✓ prepare | ✓ play failed | ✗ **视频块呈现无判读位**（块行 branch 只代其半）→ 登记 §四-7 | ✓ | |
| xsel（2） | ✓ select/extend/replace | ✓ stale cleared | △ 经 editor.view/blockRow 代 | △ failNote | XSel 纯核零记行、桥接层行在本模块 |
| designdata（2） | 豁免 | 豁免 | 豁免 | 豁免 | 纯数据单源表（图标/令牌），exempt+cover 在清单 |
| uiutil（2） | 豁免 | 豁免 | 豁免 | 豁免 | 纯布局/等待工具，exempt+cover 在清单 |

基线总账：514 记行点、23 注册面、9 探针、63 文件。本线补齐后：注册面 25（+settings.recycle、+settings.permissions）。

## 四、显示面系统性缺口（本线特别盯的一类：状态有日志、呈现无判读）

1. **公式行上屏（首例）**：blockRow#math 只报 store 态（ready），图是否真入行上屏无判读位——三轮返工的构造根源。**归属 fix/math-display-link（已收官，尖 0f0af1be）**：行面新增 display 键（活承载 UITextView 同步 = 上屏实态唯一源）+ MD build 构建行。本线只登记不抢文件；合流后清单 readout 应增补 `editor.blockRow#display`（见 §七）。
2. **图片块呈现**：面键齐（hasImage/failed/viaCache 为判读位），`IMG present via=` 记行归 **0.9.89 图片骨架线（SK）**；合流后 media 锚可增补 `IMG present`。
3. **背景应用**：无缺口（金标准，见矩阵）。
4. **实况呈现**：App 内调度/内容/生命周期记行与 reason 全齐；呈现本体（灵动岛/锁屏样式）在小组件扩展内、卖家路线已关、等用户个人 Developer 账号——**已知盲区登记**，非本线可补，不冒充达标。
5. **玻璃/状态栏带采样**：判读位在量测面（statusbar_band/statusbar_appearance 两探针）+ STATUSBAR 行，定性达标；玻璃透出率本身经令牌单源与 [80] 玻璃组锁，无独立呈现面、登记注记。
6. **天气呈现**：WEATHER 记行全链齐，但首页天气块的当前状态（loading/ok/failed 与数据新旧）无任何面键——**缺口登记**。补法 = home.view 增 weather 键；首页文件归 0.9.89 组版线在办，本线不抢，归后续批。
7. **视频块呈现**：VIDEO 记行齐，块呈现（封面/播放态）无判读位——**缺口登记**，归后续批（editor 簇文件避让）。
8. **首页封面呈现**：home.row#coverFileId 有判读位（身份可判）；封面解码驻留 P2（滚回闪占位）归滚动线后独立批（0.9.89 报告同登记），与本线判读面无关、不重复立项。
9. **回收页/权限页（有行无面两例）**：**本线已补**（§六）。

## 五、普查锁 [178] DC178（核心交付）

**声明真值源**：新文件 `MomentDiagCoverage.swift` 的 `DiagCoverage.entries`——23 条目逐模块声明 files / surfaces / probes / anchors（记行锚）/ readout（面#键）/ failNote / exempt / cover。文件头注写明契约；运行时代码不消费它，它的职责是让「全覆盖」成为可静态普查的契约。

**普查判据**（verify [178]，python 本体与既有普查同技法：字面量感知扫描 + 括号配对）：

- DC178-1 构建接线：清单文件在 build-app2.sh 各遍恰一（遍数随全仓文件数，当前 63）。
- DC178-2 普查本体：
  - 文件认领恰一：全部 *.swift 恰被一条目认领（多认领/未认领/幻影文件皆红）；
  - 注册面认领恰一：源码提取的全部 surface id 与清单 surfaces 集合恒等（双向）；
  - 探针认领恰一：UITestProbes.ids 与清单 probes 集合恒等（双向）；
  - 记行锚实存：每条 anchor 必须以**行首词界**命中该模块文件 Diag 调用字面量（防 `RECYCLE enterX` 式前缀漂移子串蒙混——变异实证后加严，见下）；
  - 判读键实存：每条 readout 的键必须实存于该面源码 state 字典（含 var 建字典形态）；
  - 失败面规则：非豁免模块须有记行点且锚非空；无 .warn/.error 记行点者 failNote 必填；豁免条目 exempt+cover 必填。
- CJK 全量门同步扩归类：清单 entries 声明段（锚含 CJK 前缀族）与 seedMemos 同口径归类（声明数组段内恒归类、段外不豁免）。

**变异负对照（本线实测，五项恰红一）**：

| 变异 | 结果 |
|---|---|
| 摘除 video 条目 | 红：`file claim MomentVideoViews.swift x0` 恰一 |
| 改名判读键（settings.diag 的 todayCount→todayCountX） | 红：`readout key missing settings.diag#todayCount` 恰一 |
| 改名记行前缀（RECYCLE enter→enterX） | 红：`anchor missing 'RECYCLE enter'` 恰一（词界判据；子串判据下此变异曾漏红、已加严并复测） |
| 新增未认领面（settings.dummy） | 红：`surface claim settings.dummy manifest x0` 恰一 |
| 摘除 recycle 的 failNote | 红：`no warn/error site and no failNote` 恰一 |

**本地验证**：verify 全量 **1019 ✓ / 0 ✗ ALL PASS（含 [178]）**（基线 0.9.88 为 1017 ✓，净增 DC178 两条；本地跑通条件 = 以同 commit 构建产物回填 build/ 过产物门，产物面与本线改动无关）。Swift 真编译：MomentDiagCoverage / MomentPermissions / MomentRecycleBin 三文件各以自身 primary 遍经构建脚本原参数编译通过（仅存量 onChange 弃用警告）；注入类型错的负对照被编译器恰红，证检查非空转。

## 六、本线补齐（与在跑线不交叠面）

1. **settings.recycle 面**（MomentRecycleBin.swift，+29 行纯增）：UITestAnchor 注册，state = count / selecting / selected / confirming。此前回收页只有 RECYCLE 记行、页态桥侧不可判读。
2. **settings.permissions 面**（MomentPermissions.swift，+67 行纯增）：state = 13 个 PermKind token 键，值直读 PermCenter.statuses 活状态（与呈现同源真读）。此前各权限状态只在请求结果行留痕、页面全集状态不可回读。
3. **构建接线**：MomentDiagCoverage.swift 入 build-app2.sh 全 63 遍 + 自有 primary 遍（diagcoverage.o 入链接行）；全仓构建计数锁随文件数 62→63 同步扫（`= 62 ]` 38 处、TS95 python 1 处、「62 遍」现值表述 38 处；历史链数值如「61→62」不动——口径与滚动线 62→64 扫法逐项对齐，DT46-6 集合对账实测 PASS：E=63、主遍 63、组件遍 2）。

## 七、合流注意（0.9.90 组版线读）

- **组号撞号**：本组自编 [178] DC178；同车另有 SK178（图片线）、SP178（滚动线）、MD178（公式上屏线）——组版按合流序顺延、锁值/判据一字不动（历版惯例）。
- **构建遍数再扫**：本线基线 63 遍；滚动线基线 64 遍（62+2）；合流后 = 65 文件/65 遍，两线全部计数锁（本线 63、滚动线 64）须统一扫至 65；DC178-2 本体为集合对账、无写死计数，唯 DC178-1 的 grep 基数随扫。
- **清单增补**（合流后顺手、各一行）：editor readout 增 `editor.blockRow#display`（MD 线 display 键落地后）；media anchors 增 `IMG present`（SK 线记行落地后）。增补前普查恒绿（readout/anchors 为下限集、非恒等集），不增补不红、增补即锁紧。
- 本线与 fix/math-display-link 文件交叠面（MomentEditorView/MomentMdViews）零改动；首页文件零改动（归 0.9.89）。

## 八、缺口归属总表

| 缺口 | 归属 | 状态 |
|---|---|---|
| 公式行上屏判读位 | fix/math-display-link | 已收官（display 键），合流后清单增补一行 |
| 图片块 present 记行 | 0.9.89 SK 线 | 在办（组版中） |
| 回收页判读面 | 本线 | 已补 + DC178 锁 |
| 权限页判读面 | 本线 | 已补 + DC178 锁 |
| 天气呈现判读位 | 后续批（避让 0.9.89 首页线） | 登记 |
| 视频块呈现判读位 | 后续批（避让 editor 簇） | 登记 |
| 实况呈现（灵动岛/锁屏样式） | 用户个人 Developer 账号 | 已知盲区登记 |
| 首页封面解码驻留 P2 | 滚动线后独立批 | 登记（与判读面无关） |
