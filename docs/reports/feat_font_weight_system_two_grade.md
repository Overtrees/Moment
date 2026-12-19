# 字重两档改判（feat_font_weight_system_two_grade）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 裁定：全局字重只留跟随系统的「正常 / 粗体」两档；自定梯度
（原生 FontFactory.weight650 可变字重 650、semibold / medium / heavy；Web
500 / 600 / 650 / 750 / 800）一律退役。此裁定 supersede 0.9.73 首页线刚落
的 650 四处。分支 feat/font-weight-system-two-grade，基线 649cbd4（0.9.73
组版末笔），随 0.9.74，只落码 + 自检、不出包不推送。映射判读统一口径：
强调/标题语义 → 粗体；正文/次级语义 → 正常。补项（主线并入）：字重
「跟随系统」面 proven 不成立（全仓 legibilityWeight 零读取，依据
diag_home_system_follow.md §二）→ FontFactory 单点接入 legibility 映射
（§四）。

## 一、单点落点

- 原生：字重出口仍为 MomentFontFactory（FontFactory.font / uiFont /
  derivedMono / Marks.dynFont 转发），本批删 weight650 定义、四处消费改
  .bold 字面档，不新增常量。legibility 映射同点接入（§四）。
- Web：tokens.css 新增 --font-weight-normal: 400 / --font-weight-bold: 700
  两变量为唯一定义点；styles 三文件消费面全量引变量。独立面（index.html
  救援壳、export.rs 导出文档）无 tokens 环境：救援壳直用两档字面
  400/700；export.rs 在其自带 :root 补两变量定义后引变量，font 简写一处
  直用 700（简写内 var() 在 WebKit 历史实现不可靠，登记在册）。

## 二、普查全表（原生）

计数口径 = diff 实数（归档后新增字重行逐文件核定）。中间档面共 99 处：
改判 96（→ 粗体 92、→ 正常 4）、待裁保留 3。

| 文件 | 改判处数 | 内含面（现值 → 归档） |
|---|---|---|
| MomentApp.swift | 72（粗体 68 / 正常 4） | 首页 650 消费 4（行卡/图文卡标题、方卡、图文方卡、天气温度 → 粗体）；semibold 诸面（标题/标签/按钮/行标题、SF Symbol 字形、诊断页、斜杠菜单、MD 表头 → 粗体）；heavy 2（MD 标题块级 + 段级 → 粗体）；UIFont.Weight.semibold 1（高亮段 trait 写入 → 粗体）；medium → 正常 4（未知块类型标识 11pt、删除 toast 正文、通用 toast 正文、BackupSectionTitle 13/500 形态） |
| MomentBridgeSettings.swift | 12（粗体） | semibold 11（标签/按钮/指纹值）+ .weight(.semibold) 1 → 粗体 |
| MomentLiveOpsWidget.swift | 4（粗体） | semibold 1 + .weight(.semibold) 3 → 粗体（appex 未捆绑、过渡态） |
| MomentRescue.swift | 5（粗体） | semibold（按钮/条文/键名/xmark）→ 粗体 |
| MomentPermissions.swift | 1（粗体） | 行标题 semibold → 粗体 |
| TitleTextField.swift | 2（粗体） | fieldFont 标题单源 + 胶囊量测同源面 semibold → 粗体（T26-6 量测/呈现同源关系不变） |
| MomentFontFactory.swift | 定义点 | weight650 定义删除（rawValue 0.35）；legibility 映射接入（§四） |
| 待裁保留（MomentApp.swift） | 3 | AttachmentRow 文件名 medium 1、searchCapsule 搜索图标对 medium 2——保留原值、FW94 以锚点计数锁定（§六） |

legibility 响应列（逐面口径）：经 FontFactory 出口的面（uiFont / font /
derivedMono，含 Marks.dynFont 转发：编辑器/MD 全链、首页标题族四面、
标题字段族）= 响应；SwiftUI .system(size:weight:) 直写面（设置/诊断/
桥/救援/权限/首页其余面）= 不响应（§四登记）；胶囊高量测基准
（lineHeight 与字重无关、数值恒等）= 不响应且无需响应。

同名异物（非字重、不在普查面）：DateFormatter.dateStyle/timeStyle
.medium、UIImpactFeedbackGenerator(style: .medium) 各 1，逐项核过判外。
内容驱动字重：Markdown ** 语法经 traitBold 落粗体档、与两档制自洽，
不动。Widget .font(.headline) 3 处为系统语义样式（非字重字面量、样式
自带 semibold 义），登记留账（§六）。

## 三、普查全表（Web）

计数口径 = diff 实数。字重声明面共 70 处：落码 68（含同值收口 1）、
待裁保留 1、原值保留 1。

| 面 | 处数 | 现值 → 归档 |
|---|---|---|
| styles 三文件 → 粗体变量 | 55 | 600/650/700/750/800 计 52 + 控件类 500 三处（.action-btn / .seg-btn / .diag-export-btn）→ var(--font-weight-bold) |
| styles 三文件 → 正常变量 | 3 | .backup-toast-text 500、.backup-section-title 500、.about-val 400（同值收口）→ var(--font-weight-normal) |
| styles 待裁 | 1 | .att-name 500 保留（附件文件名，与原生附件行同项待裁） |
| index.html 救援壳 | 7 | 正文 500 → 400 字面 ×2；动作钮/快照标题/动作区 600 → 700 字面 ×4；.mn-rescue-title 700 字面原值保留 ×1 |
| src/settings.rs | 2 | 设置行标签 / kind 徽标 600/700 → 粗体变量 |
| src/editor/export.rs | 2 | .lkc-title 600 → 粗体变量（导出 :root 已补两变量定义）；标题胶囊 font 简写 600 → 700 字面（简写 var() 限制、登记） |
| src/editor/title_controller.rs | — | 仅复制 computed font-weight 属性名、无字面值，不动（随 .editor-title-input 归粗体自动同源） |

变量引用全仓实测：--font-weight-bold 58 处（styles 55 + settings 2 +
export 1）、--font-weight-normal 3 处；tokens 定义各恰一。

## 四、legibility 接入（补项：并 diag_home_system_follow §二结论）

排查线 proven：显式字重字体不随系统「粗体文本」开关变化，全仓
legibilityWeight 零读取——字重「跟随系统」此前不成立。本批在
FontFactory 单点接入（查实口径：UIKit 以 UIAccessibility
.isBoldTextEnabled 查询 + boldTextStatusDidChangeNotification 订阅再
查为现行标准面；preferredFont 族描述符承载 legibility 响应，响应数值
运行时实取、不自造）：

- FontHub 增第二发布量 legibility：初值读 isBoldTextEnabled，监听
  boldTextStatusDidChangeNotification 再查，变更同走 epoch +1 + Diag
  行（与类别变更同一刷新链）；traits 合成类别 + legibility 两 trait。
- FontFactory.effectiveWeight（唯一映射点）：请求档为正常且
  legibility == .bold 时，响应值向 UIFont.preferredFont
  (forTextStyle:compatibleWith:) 实取该样式描述符的 weight trait
  （按样式 NSLock 缓存）；粗体档恒粗；开关关闭恒等。三出口（uiFont /
  font / derivedMono）全经此映射，derivedMono 幂等（入参已响应则恒等）。
- 响应面结论（本 app 实际响应范围，分级表述）：机制 proven（读取点与
  映射点已落码 + 断言锁定）；逐样式响应数值由 preferredFont 本体给
  出、本批不写死、未逐样式实测；经工厂出口的面响应、直写面不响应
  （显式字重不读环境 legibility，本批未逐面改走工厂——避免为可达性
  开关重构全部喂点面；全域响应另立「直写面环境腿」批）；Web 全部面
  不响应（iOS 粗体文本开关不作用于 Web 内容字重，无对应系统面）。
- 装机格（承排查线 G5）：系统「粗体文本」开/关各一次 → 首页标题族
  四面与编辑器正文应随开关变重/复原（工厂面）；直写面不变化为本批
  登记口径、非缺陷。Diag 应见 FONT legibility 行。归 0.9.74 装机窗
  口终判。

## 五、断言账

- verify_ios.sh：新增 [94] FW94（python 计数、不入 [73] 棘轮）——全
  *.swift 中间档模式恒零、待裁 medium 例外恰 3 且锚点（AttachmentRow
  段 1、searchCapsule 段 2）、UIFont.Weight( 全仓恰一、legibility 锁
  （preferredFont( 恰一、isBoldTextEnabled 恰二、通知订阅恰一、三出
  口 effectiveWeight 段内断言）；HB91-1/2/3 改判（weight650 定义/
  rawValue/消费恒零 + 工厂四面逐块断言 weight:.bold）；T26-6 改判
  （计数面 'weight:.semibold' → 'weight:.bold' ≥2，量测/呈现同源关系
  不变）；DT36-1 注释措辞改判。
- verify_rustweb.sh：§(v) 救援锁 bwant font-weight:600 → 700 改判；
  新增 §37 FW37（tokens 双变量各恰一、styles 裸数字恒零除 .att-name
  锚点、粗体引用 ≥50 / 正常 ≥3、index 字重 ⊆ {400,700} 且共 7、src
  中间值模式清零）。
- 双跑对账（同法、fresh worktree）：verify_ios 基线 649cbd4 = 791 ✓ /
  6 ✗（ipa/Assets.car/开屏向量/语言包/SG49 样本，产物缺失类）→ 本线
  792 ✓ / 6 ✗，红集逐字一致，增量恰 FW94 一组；[73] 棘轮 CNT 406 /
  PRES 1408 / FLOOR 34 双侧恒等、零增量。verify_rustweb 基线 174 ✓ /
  14 ✗（dist 缺失类）→ 本线 175 ✓ / 14 ✗，红集逐字一致，增量恰 §37。
- 负对照三件实跑（回植 → 恰红 → 还原 → 复跑全绿）：
  1. 原生 MomentBridgeSettings 回植 weight: .semibold 一处 → FW94 恰
     红并点名文件与模式（791 ✓），余皆不变。
  2. FontFactory 摘 preferredFont 派生（换 systemFont 占位）→ FW94
     legibility 恰红（preferredFont read point != 1）+ DT46-1 连带红
     （同一字体构造点被两锁共守，属可解释耦合）（790 ✓）。
  3. Web base.css .action-btn 回植 font-weight: 600 → §37 恰红并点名
     文件（174 ✓）。
  三件还原后复跑终态：verify_ios 792 ✓ / verify_rustweb 175 ✓，非产
  物/非 dist 红 = 0。

## 六、留账与待裁

待裁两项（语义拿不准、未自行拍板，回报主线转用户；裁定后另笔改判 +
锁面计数同步）：
1. 附件文件名：原生 AttachmentRow weight:.medium（MomentApp）+ Web
   .att-name 500（editor.css），两端同项——行主文（正文 → 正常）还是
   行标题（→ 粗体）。
2. 搜索图标对 medium：MomentApp searchCapsule 展开/触发两处 SF
   Symbol 描边档（与 HB91 专用喂点同为设计调校）——归正常描边还是
   粗体描边。

留账：
1. Widget .font(.headline) 3 处：系统语义样式自带 semibold 义、非字
   重字面量，未入本批字面量普查；appex 回归（个人 Developer 账号）
   时与小组件面一并评审。
2. 直写面 legibility 不响应（§四登记）：全域响应须另立批（读
   @Environment(\.legibilityWeight) 或改走工厂出口）。
3. Swift 真编译归 0.9.74 组版 tree smoke（本机无工具链）；本批以普
   查锁 + 结构断言 + 双跑对账 + 负对照为本地等价证据。
4. 装机目检格：标题粗体观感（首页四面 + 编辑器标题胶囊）、正文两档
   分明（toast/节标题归正常后与相邻粗体标签的区分度）、G5 粗体文本
   开关格——归 0.9.74 装机窗口。

---

**组版 0.9.74 顺号注记**：本报告所称 verify_rustweb「§37 / FW37」
已顺延为 **§38 / FW38**——与首帧线 §37（首帧种子渲染体咨询锁）
撞号，组版对账裁定首帧节保留 §37、本节顺延；判定逻辑与计数不变，
脚本节头已注沿革。
