# 语言切换后文字大小展开块不即时生效 — 全面排查与根治（fix/i18n-live-refresh）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 main `a1a41963`（0.9.95），分支 `fix/i18n-live-refresh`，本线只到分支收官、不出包，随 0.9.97 合流。用户实报 2026-12-01 15:10（截图为证）：设置页语言切走切回简体中文后，页面其余全中文，唯文字大小行内展开块整块仍韩文（展开头、当前值、说明段、已选行、滑杆两端、无障碍链接）。

## 门一 · 定因（proven）

- **桥 Diag 取证**（2026-12-01 ~15:14 拉取）：LANG 记行时间线（CST）15:04:42 init zh-CN → 15:09:46 `LANG applied ko-KR` → 15:10:02 `LANG follow-system -> zh-CN` → 15:12:52 applied ko-KR → 15:13:08 init ko-KR。截图分钟恰对应 ko-KR → follow-system zh-CN 一跳。**hub 发布正常**：`LangStore.apply/applyFollowSystem` 写偏好、换 pack、`@Published code/followSystem` 发布（MomentLang.swift 单点）；页面其余部分已随之刷新（截图自证）。
- **根因 proven（源码 + 截图双证）**：`MomentTextSize.swift` 的 TextSizeRow / TextSizeControls / TextSizeSliderControl 在 body 内经 `Lang.t` 现读文案，但**从未声明 LangStore 观察**（只观察了 FontHub）。全 App 其余本地化 View 的既定规矩是各自声明 `@EnvironmentObject private var langStore: LangStore`（根注入 MomentApp.swift `.environmentObject(langStore)`）。SettingsView 重演算时给 `TextSizeRow()` 传零入参，入参无变更 → SwiftUI 跳过该子树 body → 文案冻结在上次演算的语言。成因链：ko 相位点开行（model.expanded 发布）→ 展开块以韩文渲染；切回 zh 后无任何触发令其再演算，整块停留韩文。

## 门二 · 普查全账

### 刷新面普查

自写 brace-matching 结构扫描（全部 Swift 文件）：含 `Lang.t` 的 struct 共 34 个，其中 19 个未持 LangStore 观察。逐个裁定：

**须修（14 处，已落码）**：TextSizeRow / TextSizeControls / TextSizeSliderControl（MomentTextSize.swift）、GalleryBlockView / MusicPillView / CardBlockView / AttachmentBlockView / ImgTextBlockView（MomentBlockViews.swift）、ImageBlockView（MomentImageViews.swift）、VideoBlockView（MomentVideoViews.swift）、EditorHeaderView / CardEditSheets（ViewModifier，Lang.t 在 .alert 内；MomentEditorView.swift）、BridgeSettingsView（MomentBridgeSettings.swift，39 处 Lang 引用）、ChromeView（MomentSettings.swift；其 Lang.t 为返回钮无障碍文案，标题入参为文件名等数据时不随语言变、不能靠入参带动）、WatchdogBar（MomentRescue.swift，根 ZStack 内、注入覆盖内）、NativeFailureSplashIcon（MomentApp.swift；Lang.t 为开屏图标 accessibilityLabel）。

**豁免（有据，不改）**：

- SlashCmd（MomentEditorModel.swift）：title/sub 为计算属性、每次访问现解析，源码自注「随语言即时重演算」。
- Weather.Now：displayText 计算属性现解析。
- TitleTextField（UIViewRepresentable）：updateUIView 每次调 applyFont 刷占位文案，随 EditorHeaderView 修复即通。
- 事件时快照类：toast/notice 均在触发时 Lang 现取（如 BackupView showToast、Library 的 quarantine notice），语义正确。
- **缓存类安全 proven**：首页组标题双层缓存均以语言为键——GroupsKey 含 `lang`、GroupSig 含 `lang: langStore.code` → 切换必失效重装。Fmt 的 locale 每次现读 `LangStore.shared.code`（I3 裁定：格式化跟随 App 语言），无 formatter 缓存 locale；静态 dayFmt/timeFmt 仅 Diag 内部戳（无 locale）；导出文件名 formatter 为 GMT 数据面口径；EditorModel 一处 zh-Hans-CN 仅斜杠排序 collation（非呈现面）。

### 键值覆盖普查（用户追加门）

- **键集对齐**：五语表 `rust/apps/web/lang/*.json` 各 516 键、**键集完全等集**，无任一语言缺失/多余。
- **值完整性**：逐值非空、无 value==key 未译残留；占位符跨语言全一致（表中占位符只有 `{name}` 式、无任何 `%` 形态）。同值抽查全为合法：zh-TW 繁简同形、ja 日汉同形词、品牌/专有名（app.title、QWeather Key、Caiyun Key、slash.todo=「ToDo」）；zh-TW 无简体字污染；ko 无 CJK 混入。
- **代码侧覆盖**：Swift 字面引用 379 点 / 288 键，唯一「缺失」为 `bridge.scope_`（MomentBridgeSettings.swift 前缀拼接，误报）。动态族逐一对齐 proven：perm.item_/note_ 各 13 token、perm.status_ 14 token（枚举与表恰等集）、bridge.scope_{read,write,ops}、bridge.state_*、bridge.reason_*、weather.cond.* 20 键（condKey 映射与表恰等集）、settings.font_step_*、SlashCmd 的 titleLangKey/subLangKey、weatherCard titleKey/hintKey 调用点。bg.color_0..7 为 Web 专用键、Swift 侧无构造（正常）。Web 侧引用 ⊆ 表：0 缺失。
- **「25 死键」纠正过程（如实记账）**：本线初版窄口径扫描（仅整串字面量）曾报 25 键无引用；既有深检 `scripts/i18n_deep_check.py` 实跑基线全过（516 键均有引用：原生字面 334 + 动态认领 123）。抽验坐实 25 键实为 Web Dioxus rsx 转义引号形态引用（如 layers.rs 的 `crate::i18n::t(\"export.html\")`、render.rs 的 slash.panel_label、main.rs 的 hint.dismiss/lang.failed），窄口径扫描漏识该形态所致。**死键 = 0**，无键可删。
- **既有机制已锁大半（本线不重复造锁）**：verify [9] 已含五语键集恒等、产物包 md5 与 Web 源一致、Swift 引用 ⊆ 包（但只扫 MomentApp.swift + 编辑模型两文件——全文件面是真缺口）；深检含 7a 占位符齐平、7b 僵尸键反向扫描（D1–D7 动态认领解析）、7c 疑似漏译警告 + 棘轮豁免表（7c 为「同值含汉字」登记，非僵尸豁免）。
- **硬编码面**：CJK 字面量 275 处 + 英文 UI 字面量扫描（Text/Button/Toggle/Label/accessibility 仅 3 命中）逐类裁定，均为有据非键面：Diag 记行/failNote/覆盖登记（立项口径 Diag 不本地化）、斜杠 kw 搜索 haystack（多语种检索设计）、种子/演示备忘内容（用户内容类）、LaunchStep 步骤名（Diag 域标识）、导出文档内容回退名、wikiKey「无标题」哨兵（与 Web 数据层同口径）、LangStore.nativeName（语言自名有意不本地化）、天气城市名映射表（提供方英文名 → 中文回退表）、救援页 Diag 值片段。
- **唯一待用户裁项**：图文卡种子占位文「点击输入文字」/「点击输入说明文字」（MomentEditorModel.swift 落数据）——Web 侧 ops.rs **双端同硬编码**，属原版行为；单端改键将致双端文档分叉，本线只列账不擅改。待裁：双端同改走键，或维持现状。

### 系统常规跟随审计（用户再追加门）

- **字重两档（proven by source）**：FontHub/FontFactory（MomentFontFactory.swift）为单点——legibility 由 `UIAccessibility.isBoldTextEnabled` + 变更通知单点发布（@Published legibility + epoch），`effectiveWeight` 为两档互换唯一落点，UIFont 构造全应用单点。**LangStore 与 FontHub 零耦合**，语言切换按构造不可能扰动字重/字号派生。
- **Dynamic Type**：textSizeOverride 落盘键 `fontSizePref` 与语言偏好键完全独立，切换语言不回落、不串档（构造 proven）。
- **字体消费面**：UIFont 直造仅 capsuleHeight 量测基准 2 处（MomentEditorView.swift，DT36-1 在册白名单、不渲染）；Marks.dynFont 为工厂别名、Marks.font 为工厂派生（行内代码走 derivedMono 单点）；MathSvgRaster 的 preferredFontDescriptor+serif 为公式栅格内部回退面（字重由公式 data-variant 驱动，非 UI 文案面，列账观察）；`.system(size:)` 共 18 处全部无显式 weight（经环境 legibility + @ScaledMetric 喂点跟随，非绕开点；含 TextSize 滑杆字面为 [95] 固定度量豁免段）；无 semibold/medium 中间档残留；LiveOps 小组件为扩展进程系统原生跟随（hub 不跨进程，列账注记）。系统字体无按语言缓存的命名字体实例，脚本回退由系统字体级联承担（构造 proven）。
- **区域格式**：全 App 统一跟随 App 语言（现行设计口径 I3，Fmt 现读 LangStore.code），无同页混杂面。

## 门三 · 根治落码

- 14 个 struct 各加一行 `@EnvironmentObject private var langStore: LangStore`（TextSizeRow 附完整沿革注释，EditorHeaderView / ChromeView / CardEditSheets / NativeFailureSplashIcon 附短注，余与既有惯例同式）。复跑普查脚本：View/ViewModifier 类未观察残留 = 0（余 3 为豁免非 View 类）。文案逐字不变，仅刷新时机变；无消费方逐个 onReceive 补丁，收口于「消费面必持观察」的既有单点规矩。
- **场景基础设施**：MomentLang.swift 新增 `RenderedLangProbe`（普通静态字典、无发布；body 演算时写本帧渲染串，自检面回读与查表对账；命名避开 GS103-1 的 `enum Lang` 计数面）。探针写入五面：ListView body 记首页首组标题、GesturesView body 记手势首行名、TextSizeRow/Controls/SliderControl body 记七槽（title/value/systemNote/appNote/follow/more/min·max）。TextSizeRow 抽出 `toggleExpand()` 单点（行钮与面动作同体），行尾挂 UITestAnchor 新面 `settings.textsize`（kind row；actions: toggleExpand；states: expanded + 七槽回读 + FontHub 三读 fontLegibility/fontCategory/fontOverride——三读挂本面是守 [95] 的 textSizeOverride 引用面纪律：只许工厂与文字大小两文件）。面状态新增：settings.gestures 加 firstRowRendered、home.view 加 firstGroupTitleRendered。
- **落码与既有锁的两处交互（已解）**：① 场景步初版在 UITest 文件直读 `FontHub.textSizeOverride`、且三读曾挂 settings.view，均触 [95] TS95 引用面锁——改经 settings.textsize 面状态回读后消解，场景侧零直引。② 探针初名 `LangRenderProbe` 触 GS103-1 子串计数——改名 RenderedLangProbe 消解。两处均为锁按设计工作、落码侧让位，未动任何既有锁判据。
- **真类型检**：全部 12 个改动 Swift 文件以本机 ~/ios-native 工具链、按 build-app2.sh 各自 primary 编译块原参数逐个真编译，**零 error**（含两处交互修正后的复检）。

## 门四 · 断言与场景

- **verify 新组 [197]**（[196] 已由 0.9.96 线占用）：IL197-1 结构扫描锁——凡 View/ViewModifier 结构体内含 Lang.t/tf 调用，同体内必有 LangStore 观察声明，无例外清单（新消费面回潮即红）；IL197-2 探针/面/场景步在位锁；IL197-3 字体构造单点守恒锁（工厂外 UIFont 直造 = 白名单量测基准 2 处、显式字重 .system(size:weight:) 外出零；实现按文件排除工厂、滤注释行——初版以行内容过滤误纳工厂自身行与注释提及，实测抓出后改判，属锁自身量法修正、判据未让步）。
- **verify 新组 [198]**（只补既有缺口，不与 [9]/深检重复）：五包逐值非空且无 value==key 残留；Swift **全部** *.swift 的整键引用 ⊆ 包（补 [9] 两文件面；整键判别 = 闭合括号紧随字面量，前缀拼接族不误报）；Web *.rs 引用（含 rsx 转义形态）⊆ 包。
- **场景**：`settings_surface_roundtrip` 场景内新增 `languageLiveRefreshStep()`（插于 languageStep() 之后，UITest 归属不变、未新增场景 id）。步内：FontHub 三读基线 → 首页组头键映射建表（现语言下 group.* + month_of_year + year 的渲染串 → 键/参数）→ 展开文字大小块（原状态记忆、收尾恢复）→ 轮询至七槽 + 当前值与现语言期望全合 → 跳一跳语言（现 ko-KR 则 zh-CN、余皆 ko-KR）→ 七槽复核 + FontHub 三读不漂移 + 首页组头按映射在新语言求期望对账 → 进手势页验首行跟随 → 在手势页内恢复原语言（follow-system 走 applyFollowSystem、否则 apply(origCode)，与 languageStep 同恢复口径）→ 回设置根七槽复核 + 三读复核 + 首页组头复原比对。断言逐跳以渲染串对 Lang.t 查表期望，不锁具体语言文本。

## 门五 · 自检收官

- **verify 本机全量**：本 worktree 973 ✓，红项仅 6 个产物类环境红（无 build 产物：ipa/Assets.car/开屏向量/包内语言包/SG49-4 样本）；与基线主仓对照，✓ 集差异仅产物依赖项与版本号（主仓已 0.9.96）、深检动态认领数 118 → 123（本线场景步新增 5 个 group.* D1 认领，深检照常通过）。本机 verify 在 [116] 汇总门处提前收口（门后组本地不可达，为既有结构），故 [197]/[198] 以抽段 harness 本机实跑验全绿（判据与脚本内文逐字同源），tree 冒烟时随全量正式过门。
- **负对照账**（收尾续跑实测，抽段 harness 与 verify_ios.sh 内文逐字同源；每组变异后均恢复并校验：Swift 文件 sha256 与变异前快照逐一相同、语言包 git checkout 恢复）：
  1. **IL197-1**：摘除 TextSizeRow 的 `@EnvironmentObject … LangStore` 观察行 → IL197-1 红，清单精确点名 `MomentTextSize.swift:TextSizeRow`；IL197-2/3、IL198-1 保持绿。
  2. **IL197-2（无效变异、如实记）**：场景步调用改名为 `languageLiveRefreshStepNeg`（仅加后缀）→ 锁按子串计数、计数仍为 2，IL197-2 保持绿——变异未触及判据，非锁失效。
  3. **IL197-2（重做）**：调用点与定义点整体改名为 `langRefreshStepNeg`（不含原字串）→ IL197-2 红（step=0、probe=8）；余锁绿。
  4. **IL197-3**：TextSizeRow 内加一行 `Font.system(size: 12, weight: .bold)` → IL197-3 红（sysw=1）；余锁绿。
  5. **IL198-1 删键（基准包）**：zh-CN 删 `settings.font_size` → 红（swift-missing + web-missing 双点名）。
  6. **IL198-1 置空**：en-US `app.title` 置 `""` → 红（empty:en-US:app.title）。
  7. **IL198-1 value==key**：ja-JP `app.title` 改值为键名本身 → 红（residue:ja-JP:app.title）。
  8. **IL198-1 删键（非基准包）**：ko-KR 删 `settings.font_size` → IL198-1 保持绿（按设计：跨包键集恒等由既有 [9] 首检管辖——五语键集合一致、任一包缺键即红，非 [198] 判据面；与门二分工一致）。
  9. **IL198-1 表外键引用**：MomentTextSize.swift 加 `Lang.t("negctl.fake_key")` → 红（swift-missing:negctl.fake_key）。
  变异扰动的两 Swift 文件（MomentTextSize.swift / MomentBridgeUITest.swift）恢复后以 build-app2.sh 各自 primary 编译块原参数重跑真类型检：均 exit=0、error 计数 0；抽段 harness 在全恢复状态复跑四锁全绿。
- **收尾提交**：主提交 `fdf87782`（代码 + 报告初版一次性入库，本补记随其后一笔 docs 提交入账）；**全量 verify 过门留待 0.9.97 tree 冒烟**（本机在 [116] 汇总门提前收口、[197]/[198] 以抽段 harness 验毕，口径同门五首条）。
- **cargo**：本线零 Rust 改动，312 基线不变（构造性结论，未重跑）。
- 五语文案零改动，516 键对账未破（[9] + 深检 + [198] 三重在位）。

## 0.9.97 装机复判清单

1. **原报路径**：设置页展开文字大小块保持打开，语言 zh → ko → zh 来回切换，整页（含展开块七处文案、滑杆两端、无障碍链接）逐跳即时全量跟随，无冻结残留。
2. **场景**：`settings_surface_roundtrip` 全绿含新步 languageLiveRefreshStep（七槽两跳 + 首页组头 + 手势首行 + FontHub 三读不漂移）。
3. **系统跟随目检**：系统开「粗体文本」下切语言来回，目检字重两档不丢、不串；FontFactory 派生行对账（Diag 中 legibility 派生与场景 fontLegibility 回读一致）。
4. 抽查其余新补观察面各一处：编辑页头（EditorHeaderView）、桥设置页、救援看门狗条，在语言切换后即时跟随。

## 追记 · DC181 诊断覆盖清单补登（0.9.97 tree 冒烟抓出）

- **缺口成因**：本线为语言切换场景步新增 UITest 判读面 `settings.textsize`（MomentTextSize.swift 的 UITestAnchor 新面）时，漏同步登记诊断覆盖清单真值源 `MomentDiagCoverage.swift`。本机 verify 在 [116] 汇总门处提前收口、[181] 组本地不可达（既有结构），全量过门按既定口径留待 0.9.97 tree 冒烟——冒烟 verify 唯一红 `DC181-2 …surface claim settings.textsize manifest x0 code yes` 按设计抓获：门禁构造本身工作如期，漏项在本线登记环节。
- **补登内容**（settings 模块，即 MomentTextSize.swift 所属模块，恰一条）：surfaces 加 `settings.textsize`；readout 按该面 UITestAnchor 的 state 字典原文逐键补 12 条——`expanded`、字体派生三读 `fontLegibility`/`fontCategory`/`fontOverride`、渲染探针回读槽 `title`/`value`/`systemNote`/`appNote`/`follow`/`more`/`min`/`max`。
- **同批普查**：本线另在既有面新增两枚状态键——`settings.gestures#firstRowRendered`、`home.view#firstGroupTitleRendered`。按 DC181 认领粒度原文（面级认领恰一；readout 为「声明 ⇒ 面 state 字典实存」单向校验），新键挂已认领面不需登记，逐个对账后不补。分支 diff 实证：本线新增 UITestSurfaceEntry 仅 settings.textsize 一处，无新增探针（UITestProbes.ids 未动）。
- **本机抽段实跑**：DC181 全组绿（DC181-1 构建接线 ✓、DC181-2 普查全过；harness 与 verify_ios.sh 内文同源抽段）。
- **负对照**：摘除补登（git checkout 回基线版）→ DC181-2 再红、原文点名 `surface claim settings.textsize manifest x0 code yes`，与冒烟红字逐字同；恢复后文件 sha256 与补登版一致（6a661408…）、复跑全绿。
- **真类型检**：MomentDiagCoverage.swift 以 build-app2.sh 第一遍 primary 编译块原参数（primary 换本文件、余参逐字不变）真编译，exit=0、零 error。
- **提交**：主提交 `91ab3ca5`（补登 + 本追记），分支 fix/i18n-live-refresh。
