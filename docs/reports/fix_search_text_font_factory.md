# 搜索文本字重跟随系统 + 全仓同症普查（fix_search_text_font_factory）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 装机 0.9.75 后实报：搜索框里的文本（输入文字与收起面
「搜索」触发文字）不随系统「粗体文本」开关变化，与同胶囊放大镜图标
（已走工厂、随 legibility 派生）不一致。主线实读源码定因 proven，本
批落码根治并做全仓同症普查。

分支 fix/search-text-font-factory，基线 main 418daec（0.9.75 收口）。
只落码 + 自检，未推送、不出包，随下一组版窗口并入。

## 一、定因（proven）

MomentApp.swift searchCapsule 段内三面分叉：

| 面 | 落法 | legibility 响应 |
|---|---|---|
| 放大镜图标（展开/收起两面） | `FontFactory.font(size: searchIconIn/Out, weight: .bold)` | 经工厂 effectiveWeight 单点 ✓（FW94-3 已锁） |
| 搜索 TextField（输入文字 + 占位符） | 裸 `.font(.system(size: f15))` | 无——不经工厂、无 weight、SwiftUI 字面构造不读 legibility |
| 收起面触发文本（search.trigger） | 裸 `.font(.system(size: groupFontSize))` | 同上 |

背景：全局字重两档制（用户 2026-11-29 裁定）要求字重经
FontFactory/FontHub 单点按系统 legibility 派生；字重两裁落码
（8f12737）只处理了显式 .medium 与图标面，当时普查按「显式 weight」
搜，裸 `.system(size:)`（无 weight 参数、隐含常规档）是漏网形态——
本批普查改按「绕工厂构造」搜，口径补全。

缩放账（防双重缩放）：f15 = `FontFactory.scaledSize(15, style:
.subheadline)`、groupFontSize = `scaledSize(14, style: .body)`，皆已
缩放喂点；工厂 SwiftUI 出口 `FontFactory.font(size:weight:)` 按设计
不再施 UIFontMetrics 缩放（与图标出口同账），故 size 原样喂入即逐值
不变，呈现只多 legibility 字重响应一维。

## 二、落码

改法统一：`.font(FontFactory.font(size: <原 size 表达式>, weight:
.regular))`，size 表达式逐字保留（含 min(…) 封顶、三元、scaledBase
派生值）。搜索两面在 MomentApp 笔内落码并留沿革注。

按文件分笔（基线行号）：

| 笔 | 文件 | (a) 处数 | 备注 |
|---|---|---|---|
| 9a2947e | MomentApp.swift | 27 | 含搜索定因两面 + 显式 .regular 1（3538） |
| 91c4b7f | MomentBlockViews.swift | 26 | |
| b5f36bb | MomentBridgeSettings.swift | 24 | |
| 430ed60 | MomentDiag.swift | 3 | ErrBadgeOverlay 面 |
| f53e593 | MomentDiagView.swift | 8 | |
| a38d0ee | MomentEditorView.swift | 25 + 2 | +2 = slashHlText 的 AttributedString 构造（见下） |
| 7e5aeef | MomentImagePage.swift | 1 | |
| cff8447 | MomentMdViews.swift | 5 | 含 scaledBase 派生值面 |
| ef8b7bc | MomentPermissions.swift | 4 | 含 min(f16, 24) 封顶图标 |
| ef17b7d | MomentRescue.swift | 1 | |
| a8b38c5 | MomentSettings.swift | 28 | 含显式 .regular 2、.italic() 后缀 1（525，修饰器保留）、条件字重三元 2（1562/1742，两档表达式原样入工厂——.regular 支补 legibility 响应、.bold 支恒等）、SecureField 1 |
| 2fda3b5 | MomentTextSize.swift | 6 | 内容面段；滑杆段判外（见判外清单） |
| 2a051d0 | MomentVideoViews.swift | 2 | 视频大图标，与搜索图标同式 |
| ea73d4d | verify_ios.sh | — | [116] 新组 + 三锁改指（见五） |

合计 (a) 类 162 处 = `.font(.system(` 字面 160 + AttributedString
构造 2。slashHlText（MomentEditorView）：`a.font = .system(size:
weight:)` 的 weight 是调用方参数（title 路传 .bold、sub 路传
.regular），属参数化绕工厂构造——改走工厂出口，Font.Weight →
UIFont.Weight 以同名档 switch 映射入参；命中段 `m.font` 同改工厂
粗体。字号/字色/底色逐值不变。

## 三、全仓普查全账（基线 418daec）

普查面：`.font(.system(` 全形态 266 处 / 14 文件 + UIFont.systemFont
工厂外直用 2 处 + AttributedString `.font = .system(` 构造 2 处。
另登记范围外既有面：语义样式 `.font(.body/.headline/…)` 4 处（非字
面构造，fix_dynamic_type_follow 已处置）；Marks.dynFont 本体即工厂
uiFont 具名入口、Marks.font(base:…) 为自已缩放 base 字体的 descriptor
派生（legibility 已编码在 base 的 weight trait 内），皆非绕工厂。

分类（266 = (a) 160 + (b) 87 + (c) 19，Widget 1 处计入 (c) 且形态
属 (b)）：

| 文件 | 合计 | (a) 改 | (b) | (c) |
|---|---|---|---|---|
| MomentApp.swift | 39 | 27 | 12 | 0 |
| MomentBlockViews.swift | 29 | 26 | 3 | 0 |
| MomentBridgeSettings.swift | 39 | 24 | 11 | 4 |
| MomentDiag.swift | 8 | 3 | 4 | 1 |
| MomentDiagView.swift | 22 | 8 | 10 | 4 |
| MomentEditorView.swift | 46 | 25 | 19 | 2 |
| MomentImagePage.swift | 1 | 1 | 0 | 0 |
| MomentLiveOpsWidget.swift | 1 | 0 | (1) | 1 |
| MomentMdViews.swift | 10 | 5 | 3 | 2 |
| MomentPermissions.swift | 5 | 4 | 1 | 0 |
| MomentRescue.swift | 10 | 1 | 6 | 3 |
| MomentSettings.swift | 44 | 28 | 16 | 0 |
| MomentTextSize.swift | 10 | 6 | 2 | 2 |
| MomentVideoViews.swift | 2 | 2 | 0 | 0 |

- **(a) 常规档同症**：无 weight（隐含 .regular）或显式 .regular 的
  常规档文本/图标面，size 全为已缩放喂点（scaledSize 计算属性 /
  @ScaledMetric / 其派生表达式）。全量改走工厂常规档出口。
- **(b) 显式粗体档 88 处（含 Widget 1）——判非同症，不动。** 判定依
  工厂映射表：`FontFactory.effectiveWeight(.bold, style:)` 在
  legibility 两态皆恒等返回 .bold（映射只抬升 .regular 档至
  preferredFont 的标准响应值）；粗体面经不经工厂出口呈现逐值等价，
  无症可治。若主线要求单源形态一并收口，是零行为变化的跟进批。
- **(c) 判外 19 处**（清单见四）。

改后复跑普查：残留 `.font(.system(` 恰 106 处 = 粗体档 88 + 等宽
16 + 滑杆判外段 2，与 (b)+(c) 账逐项吻合；UIFont.systemFont 工厂外
仍恰 2（量测基准，判外在册）。

## 四、判外清单（(c)，逐处注理由）

- **等宽数据/代码面 16 处**：等宽为呈现本体（机器可读串对齐/代码
  呈现），且工厂 SwiftUI 出口无 design 形制，强改即改呈现。
  - MomentBridgeSettings 166（设备指纹值）、192（一次性客户端密
    钥）、257（最近调用工具名）、379（待配对指纹大字，mono +
    .weight(.bold)——数据面且粗体恒等）。
  - MomentDiag 375（错误堆栈块，9 号等宽）。
  - MomentDiagView 270/626/681/689（日志与数据行）。
  - MomentEditorView 2218（slashKbd 键帽徽章）、2326（快捷键徽
    章）——键帽面，等宽为键面呈现惯例。
  - MomentMdViews 459（MD 代码块）、1070（公式渲染失败回退的
    TeX 源码面）。
  - MomentRescue 166/241/289（OPS 状态行/键值行，数据面）。
- **固定度量控件 2 处**：MomentTextSize 276/285（滑杆两端字样，裸
  字面 13/21）——文件内自注「固定度量判外段：本段零缩放派生」，
  承用户裁定（调节控件自身度量固定、防拖动中靶心移动）。
- **独立进程 1 处**：MomentLiveOpsWidget 100——扩展独立编译、够不
  到主 App 的 FontHub（图标批判外同例）。
- **量测基准 2 处**（普查外单列）：MomentEditorView capsuleHeight
  段内 UIFont.systemFont(14, .bold) 与 (10)——缩放差分基准本身不可
  缩放/不可经工厂（工厂 uiFont 施缩放即毁基准），DT36-1 白名单同
  族；SF116-3 锁其出现点恒在该段内恰 2，回潮即红。

## 五、断言（verify_ios.sh）

新增 [116] SF116（锁机制非锁计数）：
- **SF116-1**：searchCapsule 段（searchCapsule → shownInSublist 真
  段界）内两面工厂常规档出口各恰 1 + 段内 `.system(size:` 零残留。
- **SF116-2**：全仓残留 `.font(.system(` 逐处形态白名单锁——每处须
  落入粗体档 / 等宽 design / 滑杆判外段（TextSizeSliderControl 段
  位）/ Widget 文件四者之一，任一常规档裸字面回植恰红；残留总数
  106 作对账和（与分类账互证）。
- **SF116-3**：`.font = .system(` 全仓零残留 + slashHlText 两构造点
  经工厂各恰 1 + UIFont.systemFont 工厂外出现点锁 capsuleHeight
  段内恰 2。

既有锁改指（锁值不变、计数口径随本批改判、沿革注在位）：
- **HB91-1**：原「$SRC + $BVIEWS 全工厂出口皆粗体且恰 7」前提随出
  口推广不存，改逐面身份钉——粗体出口总计恰 7 + 六锚计数
  （searchIconIn 1 / searchIconOut 1 / f16 2 / f13 1 / f14 1 /
  size * titleFontScale 1），七面规格不变。
- **FW94-3**：两支改只计粗体出口（附件 1 / 胶囊 2 不变）；段内
  weight: 总数改判（附件 1→3 = 粗体 1 + 新常规档 2；胶囊 2→4 =
  粗体 2 + 新常规档 2）。
- **PC44-5**：计数改全形态合计——原模式漏计 min( 形（基数 4 为少
  计），改判恰 5（工厂直形 3 + 工厂 min 形 1 + 裸 .system 粗体
  1）；「字号全经喂点、数字字面 0」锁意不变。

负对照（实证）：以文件副本把搜索 TextField 一处回植裸
`.font(.system(size: f15))`（禁 git checkout，副本还原）→ SF116 红
（residue + outlet != 1）且 FW94-3 胶囊支恰红（weight: 4→3），红集
余项不变；还原后复绿。

## 六、自检

- swiftc -parse：app 目录全 55 个 .swift 全过（逐文件落码时亦逐个
  过）。
- verify 双跑（worktree）：两跑红集恒等，844 ✓ / 6 ✗——6 红全为
  worktree 无 build 产物的环境红（ipa 不存在、Assets.car、开屏
  json ×2、语言包、SG49-4 样本缺失）。
- 对基线对账：真基线在主仓 418daec 完整树实跑 = 852 ✓ / 1 ✗
  （ipa 陈旧，产物红）。逐行 diff 终跑与真基线：差异仅 SF116 新增
  一条 ✓ 与产物在位类条目（主仓有产物故绿、worktree 缺产物故红/
  缺席），源码类断言零新红、零漂移。（注：首轮基线曾在 worktree 与
  落码并发跑，HB91/FW94 两红系读到改后文件的竞态假象，已以主仓
  完整树重跑定谳。）
- PD73 棘轮恒等：CNT=406 / FLOOR=34 / PRES=1408，不抬帽（[116] 与
  三锁改指皆在 [73] 段后，不入棘轮计数）。

## 七、留账

- (b) 粗体档 88 处的单源形态收口未做（判非同症，见三）；若后续要
  求形态单源，是零行为变化的独立跟进批，届时 HB91/FW94 的粗体计
  数口径需同步改判为工厂出口计数。
- 本批只治字重 legibility 响应一维；各面字号、颜色、度量逐值未
  动。真机终判（系统粗体开关开/关两态下搜索文本与图标同步变粗）
  随下一组版装机验收。
