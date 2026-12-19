# 首页不跟随系统全面排查（diag_home_system_follow）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


起因：用户装 0.9.73 后实报（2026-11-29）——改了系统设置后发现首页不
跟随。本线只查不改码：逐面定性（字号 / 字重 / 外观三面）、刷新链逐环
实证、他页对照，结论分级 proven / inferred / unknown，修法按结论另立
线或并入在跑的字重线（feat/font-weight-system-two-grade）。基线本地
main 649cbd4。桥 §四验收由并行线在跑，本线不抢桥；真机格单见 §5，
归主线在桥空出后执行或交用户终判。

历史坐标（定性前提）：文字大小跟随 Dynamic Type 的机制经两轮——
0.9.58 全量批被真机推翻（实报「只有首页有变化，其他页面纹丝不动」，
见 fix_dynamic_type_follow.md §1），0.9.59 的 fix_dynamic_type_follow
把其余各页迁到 @ScaledMetric 喂点 + FontHub epoch 两通道，首页因实报
「会变」被判为对照样本、机制未动；该批 §6 真机终判清单（11 项）从未
完成，设备终判一直悬置。本次实报与 0.9.58 恰成镜像：当时唯一会变的
首页，现在唯一被报不跟随。

## 一、字号面（Dynamic Type 类别）

### 1.1 首页文字面普查（全脸，来源逐项指到行）

首页全部文字面收在 ListView（MomentApp.swift:20848–23102）单视图内
（卡行均为其内联子视图/函数，无独立卡片 struct）。喂点声明集中在
ListView 头部（20909–20945）：groupFontSize 14 / metaFontSize 12 /
titleFontScale 1.0 / f44 / f19 / f11 / f10 / f12 / f13 / f15 / f16 /
f17 / searchIconIn 18 / searchIconOut 20，全部 @ScaledMetric(relativeTo:)。

| 面 | 字体来源 | 位置（MomentApp.swift） |
|---|---|---|
| 组头日期 | .system(size: groupFontSize) | 21880（offset 1033） |
| 行卡/方卡标题 | FontFactory.font(size: f16 或 size×titleFontScale, weight: weight650)——size 为喂点值 | 22504 区、22926 区（四处 650 点之二，余二在图文卡/天气） |
| 卡 meta 行（时间/摘要） | .system(size: f12) | 22515 等各卡同式 |
| 标签 chip | .system(size: f10/f11) | 22957/23002 区 offset |
| 搜索胶囊·触发层 | 图标 searchIconOut + 文字 groupFontSize | 21877–21880 区 |
| 搜索胶囊·展开层 | 图标 searchIconIn、字段 f15 | 21832–21841 区 |
| 新建笔记卡 | 标题 f16 semibold / 副行 f12 / 天气温 f16 semibold、城况 f12 | 22355–22380 区 |
| 天气块（卡内嵌） | 温度 FontFactory 650（喂点 size）、城况 f12 | 22715 区（offset 1868） |
| 置顶区 | 与普通卡同一行构建器（pinned 仅加圆点标记），无独立面 | 21108 区（offset 231 分流） |
| notice 横幅行 | .system(size: f12) | 21694 |
| 只读横幅行 | 同 ListView 喂点族（f12/f13） | List 内 readonlyBannerRow |
| 空态（emptyRow：无备忘/搜索无果/加载失败三态） | 图标 f44、标题 f16 semibold、说明 f13、动作钮 groupFontSize semibold | 23031–23102 |
| 加载态 | 无文字面（骨架/进度为图形面） | — |
| 网格形态（gridHome） | 与列表形态共用同一批卡构建器与喂点 | 22173 起（offset 1325） |
| 头像 | AvatarView(size: 72) 固定、纯图形无文字——fix_dynamic_type_follow §4 已评估「不必跟随」留终判，非本次对象 | 21754（offset 907） |

结论（proven）：首页不存在写死字号的文字面（DT36-1 数字字面锁的白
名单 2 处在编辑器胶囊量测、不在首页）；全部文字面同走一条通道——
ListView 的 @ScaledMetric 喂点，值由 SwiftUI 环境的 sizeCategory 决
定。单通道、无冗余、无例外面。这同时意味着：漏接面不存在，问题只
可能出在通道本身的刷新链上。

### 1.2 刷新链逐环（事件 → 首页重演）

系统类别变更后，应用内有且仅有两条潜在通道：

- **通道甲（UIKit/FontHub）**：UIContentSizeCategory.didChangeNotification
  → FontHub（MomentFontFactory.swift:44–71）更新 category + epoch 递增
  + Diag 记行 `FONT category -> <raw> epoch=<n>`；消费者 = 观察
  FontHub 的视图与以 epoch 为失效键的 UIKit 快照面。
  **首页不在消费者内（proven）**：全仓 @ObservedObject FontHub 仅三
  处——EditorView（MomentApp.swift:12723）、EditorHeaderView（14203）、
  MdBlockView（16584），全在编辑链；epoch 直读一处在编辑器
  BlockTextView（3581）。ListView 观察的是 Library / LangStore /
  WeatherService（20849–20852），三者均不因类别变更发布；根
  MomentApp 对 scenePhase 的 onChange 只做编辑冲刷（25144 区），不涉
  字体。FontHub 的 epoch 递增对首页零作用。
- **通道乙（SwiftUI 环境）**：窗口 trait → 承载控制器 trait →
  SwiftUI 环境 sizeCategory → @ScaledMetric 重算 → ListView body 重
  演。首页只剩这一条。承载链形态（proven，逐环指到文件）：WindowGroup
  → StatusBarRootContainer（UIViewControllerRepresentable，
  MomentStatusBarRoot.swift:53–95）→ ContainerViewController（普通
  UIViewController）→ 以 addChild + addSubview(frame= bounds) 内嵌
  StatusBarHostingController（UIHostingController，根视图 = 含
  ListView 的 ZStack）→ ListView。即首页的 SwiftUI 环境要穿过「代表
  视图控制器 + 普通 VC + 子托管控制器」三层才到达，而其余页面不在
  此链内（见 §1.3）。

断点定位（inferred）：通道乙的断点在承载链或 List 物化层，二选一，
源码层不可判毕，判别法在 §5 格单（G2/G3）：
- 嫌疑一（首要）：根容器嵌套承载未把类别变更送达内层托管控制器的
  SwiftUI 环境。结构证据：0.9.58 实报「首页会变」时根为 WindowGroup
  直挂（无根容器）；根容器 e3c1d06（impl_statusbar_native_
  adaptation）2026-11-28 落地、0.9.67 冒烟已在树——是两次实报之间
  首页承载形态的唯一结构变更。此后 DT 真机终判清单从未执行，回归
  窗口与之吻合。注：ContainerViewController.traitCollectionDidChange
  本身有覆写且外观腿已真机证活（状态栏外观批），说明 trait 变更能
  到达容器 VC 这一层；但「到达容器 VC」与「内层 UIHostingController
  的 SwiftUI 环境随之更新并触发 @ScaledMetric 重演」是两回事，后者
  无任何在仓证据。
- 嫌疑二（次要）：环境已更新、ListView 已重演，但 SwiftUI List 的细
  胞托管层（行内容在独立的细胞 hosting controller 内物化）未随之重
  物化，须滚动/重建才显形。此说与「改完当场看不出、杀掉重开应恢复」
  相容，格单 G1/G3 可判别。

unknown（待格单）：用户设备上设置页此刻是否跟随；改档后冷启首页是
否恢复新档；Diag 是否有 FONT 行（通道甲在设备上是否活着）。

### 1.3 对照组（同应用内逐环对比）

| 页 | 承载 | 类别通道 | 冗余 |
|---|---|---|---|
| 首页 ListView | 根容器内嵌子托管控制器 | 仅通道乙（环境→ScaledMetric） | 无 |
| 设置族 SettingsView/SetRow | 同一托管控制器内、ListView 的 NavigationStack navigationDestination（21517） | 仅通道乙（自有 @ScaledMetric 喂点，23349 区/23223 区） | 无——与首页同宿同通道，是格单里最有价值的对照面（G2） |
| 编辑页 EditorView | 独立 EditorHostingController（MomentEditorTransition.swift:79）经 UIKit push 呈现 | 通道乙 + 通道甲双路：观察 FontHub（12723）整树重演 + BlockTextView epoch 失效键 + adjustsFont | 有——即使环境路断，epoch 路仍可重建 UIKit 字面；SwiftUI 喂点面则靠其承载为标准呈现式托管、环境链短 |
| 桥设置/救援/权限页 | 各自呈现的托管面 | 通道乙（@ScaledMetric 6/7/2 处） | 无 |

推论：编辑页「跟随」不能反证首页通道完好（它有第二条命）；设置页与
首页同命，G2 判读以它为准。

### 1.4 字号面结论

- proven：首页字号机制为单通道（环境→@ScaledMetric），无 FontHub
  观察、无 epoch 消费者、无漏接面；发布源 FontHub 本身完好（编辑链
  在消费）。
- inferred：断点在根容器嵌套承载的环境送达（首要）或 List 细胞物
  化缓存（次要）；根容器是 0.9.58「首页会变」之后唯一的结构变更，
  且 DT 设备终判在此期间从未补跑，属「断言锁文本、机制未验」口径下
  的静默回归窗口。
- unknown：断点二选一的最终归属、设置页设备现状——归 §5 格单。

## 二、字重面

结论（proven，不跟随系统粗体设置）：首页字重来源为显式指定——
FontFactory.weight650 四处（FontFactory.font 以 UIFont.Weight
rawValue 0.35 经 CTFont 构造，MomentFontFactory.swift:109–135）与
.system(size:weight:.semibold) 多处。两路都是「定值字重」，与系统
「粗体文本」可达性设置（legibilityWeight）的关系为零：**全仓
legibilityWeight 零读取**（grep 全集 0 处），而平台语义上显式字重字
体不随 Bold Text 开关变化、只有读 legibilityWeight 环境或走
preferredFont 的面才响应。故系统开/关粗体，首页字重纹丝不动——这
与字号面无关、与档位对错无关（档位归字重线两档制），是「跟不跟」
层面的独立缺失。若用户期望字重也跟随系统粗体开关，修法为在
FontFactory 单点接入 legibilityWeight 映射（正常档↔粗体档随开关
互换），与字重线同点落码，建议并入该线顺带处置（其普查表加一列
「legibility 响应」即可），不在本线另起单点。

## 三、外观面（深浅色）

结论（proven，跟随完好）：首页全部色面走 T 令牌 dyn()——
UIColor(dynamicProvider:) 形态（MomentApp.swift:18700–18706），在
绘制时按当前 trait 的 userInterfaceStyle 现场解析，不经 SwiftUI 环
境传播、不存在快照冻结；玻璃合成面（GlassCard/GlassCompositeFace，
19178–19233）由 Material（trait 自适应）+ T.glassTint（dyn 色）构
成，同样绘制时解析。且外观链有既往真机证据：状态栏外观批中用户亲
手切换深浅色、ContainerViewController.traitCollectionDidChange 的
style 分支（MomentStatusBarRoot.swift:186–198）在设备上证活。本次
用户亦未报外观问题。顺带结论：外观不依赖字号面那条环境链，两者不
可互相推断。

## 四、根因与单点根治方案（字号面，待格单判别后落线）

根因（inferred，待 G 判别收口）：首页字号刷新单通道押在 SwiftUI 环
境穿透三层嵌套承载（或 List 物化层）上，无第二通道兜底——机制设
计层面的单点脆弱，与编辑链「双通道 + epoch 失效键」的既有成式不
对齐。

根治方案（单点、与判别结果无关地成立）：**首页喂点改由 FontHub
派生**——ListView 头部喂点声明由 @ScaledMetric 改为经
FontFactory.scaledSize(base, style:) 以 FontHub 显式 traits 计算
（与现行缩放表同一张 UIFontMetrics 表、类别正确时逐值等价），
ListView 增 @ObservedObject FontHub 观察（与 EditorView 12723 同
式）：epoch 一变，ListView 整树以 hub 新类别重演、喂点即新值，完
全绕开环境穿透与细胞物化两嫌疑（行内容值本身变新，List 无从缓存
旧值）。消费面（全部 .font 喂点引用）零改动，落点仅 ListView 声明
段一处 + 观察一行。行为等价边界：环境正确时数值不变；环境失效时
由「不跟随」变「跟随」，即本修目标。

断言设计（锁机制、带负对照）：
- 构造锁：ListView 喂点声明全数经 FontFactory.scaledSize 派生 +
  @ObservedObject FontHub 在位 + ListView 内 @ScaledMetric 零残留
  （verify_ios DT 组新项，点名 ListView 段内计数）。
- 负对照：摘除 FontHub 观察行（或任一喂点改回 @ScaledMetric）→ 该
  锁恰红。
- 机制自证（设备侧）：改类别后 Diag 必有 FONT 行且 epoch 递增（通
  道甲活证）；首页重演由桥 home 注册面/截图取证（§5 G4）。

字重面修法见 §二末（并入字重线）；外观面无修法需求。

## 五、真机验证格单（桥空出后执行 / 用户终判）

前置：设备装 0.9.73；备忘若干（图文/文本/方卡各一）、天气块可见；
全程 Diag 开启留痕。每格记：操作 → 预期 → 取证面。

- **G1 冷启基线**：系统文字大小置 AX2（或 XXXL）→ 杀掉 App 冷启 →
  开首页。预期：首页各面即新档（标题/meta/组头/搜索/空态可切到搜
  索无果态看）。取证：截图 + 与默认档截图比行高/字号。若冷启仍旧
  档 → 不是刷新问题而是计算问题（与源码结论矛盾，须回主线升级处
  置）；冷启正确 → 计算面无罪，问题在活刷新，进 G2。
- **G2 同宿对照**：App 内改系统档（L→XXXL，經控制中心/设置切档后
  回 App）→ 先看首页，再立刻进设置页看行标题/meta。判读：设置跟、
  首页不跟 → 断点在 List 物化层（嫌疑二）；设置也不跟 → 断点在承
  载链环境送达（嫌疑一）。取证：两页截图 + Diag 的 FONT 行有无
  （有 → 通道甲活；无 → FontHub 在设备上未收到通知，另行升级）。
- **G3 物化判别**（仅 G2 判设置跟时）：首页不跟的当下，下滑一屏看
  新物化行、再滑回顶部。判读：新行新档、旧行旧档 → 细胞缓存实锤；
  全行旧档 → ListView 本身未重演（回嫌疑一）。
- **G4 修后回归格**（根治线落地后重跑）：重复 G2 步骤 → 首页当场
  随动（不等冷启、不靠滚动）；Diag FONT 行 epoch 递增；桥
  home.view 注册面 + home_geometry 探针在新档下无异常行高锁死。
- **G5 字重格**：系统「粗体文本」开/关各一次 → 首页标题与正文。
  预期（现行）：无变化（§二 proven 的实证格）；字重线接入
  legibility 后预期：两档随开关互换。
- **G6 外观格**（顺带）：深浅色切换 → 首页根底/卡面/玻璃即时翻转
  （预期通过，§三）。

## 六、留账

- Widget / Live Activity 扩展的语义字体面（MomentLiveOpsWidget）
  不在主 App 承载链内，本线未查（appex 目标、系统合成呈现，随小
  组件回归批一并看）。
- §6 真机终判清单（fix_dynamic_type_follow.md，11 项）仍未完成；
  本报告 G 格单是其首页子集的收口版，其余各项（编辑持焦补刷、组字
  中改档等）仍挂原清单。
- 本线未动任何代码；报告为未跟踪文件，归组版时随 docs 一并提交与
  否由主线定。（后续：已由 fix_home_font_hub_follow 线随修复一并
  提交，见 §七。）

## 七、修复落地（fix_home_font_hub_follow，随 0.9.74）

按 §四方案落码：根宿主链全部 @ScaledMetric 喂点改由 FontHub 派
生、每面加 FontHub 观察，单点 = FontFactory.scaledSize 派生式 +
@ObservedObject 观察式（与 EditorView 12723 同式）。派生与
@ScaledMetric 共用 UIFontMetrics 同一张缩放表（scaledValue /
compatibleWith: 的 traits 由环境换为 hub 显式 traits），类别正
确时逐值不变、消费面（全部 .font 喂点引用）零改动——行为等价
边界同 §四。

### 7.1 落点与收口清单（19 面 / 75 喂点）

- MomentApp.swift（15 面 / 61 点）：ListView 14（声明段整体转
  换，观察行置于既有观察组内、嵌套类型声明之前）、ErrBadge
  Overlay 6、DiagView 7、DiagLogPage 2、CompactTitle 1、
  ChromeView 1、SectionHeader 1、BackupSectionTitle 1、SetRow
  3、BackupRow 4、SettingsView 5、BackupView 6、GesturesView
  3、WeatherView 5、LanguageView 2。
- MomentBridgeSettings.swift：BridgeSettingsView 5。
- MomentPermissions.swift：PermissionsView 2。
- MomentRescue.swift：RescueView 5、WatchdogBar 2。

收口判据 = 同宿同链（同一 StatusBarHostingController 根视图
树）：ListView 本体、其导航栈内的 SettingsView 与设置族导航目
标全集（23599 目标分派 switch 实证：Backup / Gestures /
Language / Diag / Bridge / Weather / Permissions 均为同栈
navigationDestination）、根 ZStack 分流/同挂面（RescueView /
WatchdogBar / ErrBadgeOverlay）。**对 §1.3 分类的代码级更
正**：桥设置 / 权限 / 救援并非「各自呈现的托管面」——桥设置与
权限是设置栈内目标、救援与看门狗条是根 ZStack 分流与同挂
层，均与首页同宿同链，故一并收口；§1.3 对照表中该行口径以
本节为准。

### 7.2 判外清单（逐处有据，不扩大改面）

- 编辑链 16 面 / 59 点（EditorView 14、EditorHeaderView 8、
  MdBlockView 2、BlockRow 5、CardBlockView 6、GalleryBlock
  View 5、ListBlockView 4、MdCalloutView 3、ImgTextBlock
  View 3、AttachmentRow 3、ImageBlockView 1、VideoBlockView
  1、MusicPillView 1、MdPreviewView 1、MdMathView 1、
  AttachmentBlockView 1）：独立 EditorHostingController 标
  准呈现承载、环境链短，且 FontHub 双通道既有（EditorView /
  EditorHeaderView / MdBlockView 自观察 + BlockTextView
  epoch 失效键），与 §1.3/§1.4 推论一致，计数守恒入 DT46-7。
- ImagePageView 1 点：经 MomentEditorTransition 独立 Image
  承载呈现（MomentEditorTransition.swift:370），非根宿主
  链；同式单通道但承载不同，本批判外、计数守恒入锁。若日
  后实报该页不跟随，按同一派生法收口即可（机制已备）。
- MomentLiveOpsWidget（appex）：普查实证 @ScaledMetric 零
  处（§六留账的未查项就此销账一半：其字体面不经喂点通道；
  呈现跟随归小组件回归批不变）。

### 7.3 断言账（verify_ios.sh）

- 新增 **DT46-7**（并入 [46] 组，不新开组号以避与字重线撞
  号）：顶层类型段内计数（与 DT46-6 同法）——根宿主链 19
  面派生数逐名守恒（合计 75）、FontHub 观察逐名恰一、
  @ScaledMetric 逐名零残留；四文件 @ScaledMetric 总数守恒
  （主 App 60 = 编辑链 59 + 图片页 1，余三文件 0）；判外面
  17 名计数逐名守恒。
- 改判 **DT46-6**：FontHub 观察点名集 3 → 18（$SRC 扫描面
  内：编辑链 3 + 根宿主链 15），沿革注记入脚本注释；构建接
  线集合对账部分不变。
- 改判 **DT46-4**：ok 串改「全走喂点：ScaledMetric / hub
  派生」，判定逻辑（语义样式零残留）不变，注记入注释。
- 改判 **HB91-3**：搜索图标定义锁由存储属性字面（private
  var searchIconIn: CGFloat = 18）改锚派生式（scaledSize
  (18, .subheadline) / (20, .body) 各恰一），基准与消费锁
  不变，注记入注释。
- 注记 **DT36-1**：口径句更新为「编辑链 @ScaledMetric、根
  宿主链 FontHub 派生」，判定（字面字号白名单 2）不变。
- 负对照（临时副本实跑）：① 摘 ListView 观察行 → DT46-7
  恰红（ListView obs 0）且 DT46-6 名集同红；② SettingsView
  一喂点改回 @ScaledMetric → DT46-7 三计数恰红（文件总数
  61 / 派生 4 / 残留 1）。还原后全绿。
- 双跑对账（本机同法，基线 649cbd4 净 worktree vs 本线）：
  基线 791 ✓ / 6 ✗ → 本线 792 ✓ / 6 ✗；红集逐字一致（6 红
  全为产物缺失类：ipa / Assets.car / 开屏向量 ×2 / 语言包 /
  SG49-4 样本）；绿集差集恰两行 = DT46-4 改判串 + DT46-7
  新增 ✓。棘轮与余组零漂移。

### 7.4 与真机格单 §5 的对应（G4 回归格）

DT46-7 锁的是构造（派生 + 观察 + 零残留三件齐备才可能跟
随），G4 验的是设备行为（改档当场随动、不等冷启不靠滚动 +
Diag FONT 行 epoch 递增）：构造锁绿 ≠ G4 通过，G4 仍归装机
窗按 §5 执行，执行时以本节 19 面为首页侧取证面全集（设置页
对照读数即出自同批收口面，G2 判读口径不变）。G1/G2/G3 为修
前判别格，修后以 G4 为准；G5 字重格归字重线（§二 legibility
接入后另行登记）；G6 外观格不变。

### 7.5 留账

- Swift 真编译归 0.9.74 组版 tree smoke（本机无工具链，本
  线以构造锁 + 双跑对账为等价证据，同 B1 先例）。
- 字重面（§二 legibilityWeight 零读取）不在本线：已并入
  字重线 feat/font-weight-system-two-grade 处置。
- §5 G 格单与 fix_dynamic_type_follow §6 余项（编辑持焦补
  刷、组字中改档等）仍挂装机窗。
