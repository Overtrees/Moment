# 显式粗体形态单源收口（refactor_bold_single_source）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


分支 `refactor/bold-single-source`，基线 main 465d0c7e（0.9.90），随 0.9.91 车；不推送、不出包（组版与 tree 冒烟归 0.9.91 组版线）。

## §0 口径（既定，不重议）

全局字重只留系统正常/粗体两档、随系统 legibility 经 FontFactory 单点派生（2026-11-29 定案：`FontFactory.effectiveWeight` 为 legibility 映射唯一落点，正常档在系统粗体开启时直取粗体档、粗体档恒粗；两处终裁面——附件行文件名与搜索胶囊图标——已由 FW94-3 钉在工厂出口）。本批处理的是 (b) 类余量：**经任何其它构造直达粗体**的散落形态——它们绕过 effectiveWeight 出口（对粗体档本身映射恒等，故呈现不变），但构造面散落使字重口径无单一真值源、后续改判无处下手。收口原则：逐处改走 FontFactory 单点出口，**同系统设置下呈现逐值等价**为底线；不顺手改任何字号/行高/呈现值。

## §1 普查（基线 465d0c7e 全量，*.swift 65 文件，工厂文件除外）

父任务书估约 88 处；实测按构造形态分五类（全量清单见 §7 附录，文件/行/形态逐处在册）：

| 类 | 形态 | 处数 | 分布 |
|---|---|---|---|
| A | SwiftUI `.font(.system(size:, weight: .bold))` 直造 | 94 | app 内 93（11 文件）+ MomentLiveOpsWidget 1 |
| B | `.weight(.bold)` Font 字重修饰 | 5 | app 内 1（桥指纹行，`.system(size:design:.monospaced)` 后链）+ MomentLiveOpsWidget 4（语义样式 .subheadline/.caption/.caption2 后链） |
| C | `UIFont.systemFont(ofSize:, weight: .bold)` 直造 | 1 | MomentEditorView.capsuleHeight（另一处同段 ofSize:10 无字重、不在本批面） |
| D | `UIFont.Weight.bold` descriptor traits 字面 | 1 | MomentMarks 高亮 run |
| E | `.traitBold` symbolic traits | 3 | MomentMarks（font(base:bold:) 插入 1 + runs(from:) 回读判定 2） |

另核零项：`.fontWeight(` 全形 0、`Font.system(` 0、`Font.custom(` 0、`.bold()` 0、中间档字面由 FW94-1 恒零在册。`Marks.dynFont` 与 `FontFactory.font/uiFont/derivedMono` 的 `weight: .bold` 入参为单点正路（dynFont 本体直委 uiFont），不在收口面；收口前工厂粗体出口（SwiftUI 面）实测 14 处。

## §2 处置

| 类 | 处置 | 数 |
|---|---|---|
| A（app 内） | `.system(` → `FontFactory.font(` 单点头替换，参数（size 表达式/weight 字面）逐字不变 | 93 |
| B（app 内） | 桥指纹行改 `.font(FontFactory.font(size: f20, weight: .bold, mono: true))`；工厂 `font(size:weight:)` 增 `mono: Bool = false` 形参（baseFont 既有 mono 支承，默认形参对存量调用零影响） | 1 |
| D | descriptor 构造**逐字迁入**工厂新单点 `FontFactory.boldVariant(of:)`，Marks 高亮 run 改调（`attrs[.font] = FontFactory.boldVariant(of: f)`） | 1 |
| A/B（MomentLiveOpsWidget） | **白名单保留**：扩展与 MomentLiveOpsAttributes 两文件单独成模块编译（build-app2.sh 独立两遍 + 独立链接），进程与模块都与 app 工厂隔离，物理上链不到 FontFactory；其形态为扩展面自有，待扩展回归/工厂下沉共享模块时另批处理 | 5 |
| C | **白名单保留**：capsuleHeight 的基准常量语义 = 「未缩放默认档基线行高」，与 dynFont 实测行高作差分；经工厂 uiFont 即被 hub trait 缩放、基准自毁——与工厂头注 DT36-1 在册白名单（缩放基准本身不可缩放）同族；且该处只读 `.lineHeight`、字重不入任何呈现面 | 1 |
| E | **登记不改**：非字重字面——属性串的粗体变体构造（基字体经工厂产出、bold 为 run 数据 Bool）与回读判定（traitBold 是属性串中粗体的唯一可读形态，删之即丢标记回读）；强行改走工厂需新造「任意字体变体」API 并改变 italic 叠加的 traits 合成路径，行为等价无据，不在本批字面收口面 | 3 |

收口后实测：单点外旁路三形态（A/B/D 模式）恒零（唯白名单扩展文件 1/4 钉数）；`UIFont.Weight.bold` 字面只存工厂 boldVariant 内；`UIFont.systemFont(` 直造单点外仅白名单基准段 2 处（粗体基线 1 + 无字重基线 1）；工厂 SwiftUI 粗体出口 14 → **108**（+93 A 类 +1 B 类）。

## §3 等价论证（逐项）

- **A 类**：`.system(size: X, weight: .bold)` 与 `FontFactory.font(size: X, weight: .bold)` 同以 X 为最终点数（两面入参均为调用点 @ScaledMetric 喂点后的点数，工厂 font 头注同账）、同取系统字体粗体档：工厂经 baseFont（UIFont.systemFont）+ CTFont 桥入，此桥即全应用既有 SwiftUI 字体单点正路（FW94-3 两面终裁与全仓 14 处存量出口同形）。legibility 两态下：effectiveWeight 对 `.bold` 入参恒等返回 `.bold`（guard 只映射 .regular），故开/关系统粗体呈现皆逐值不变。
- **B 类**：SwiftUI `.system(design: .monospaced)` 的等值面即 UIFont.monospacedSystemFont（同为 SF Mono 系统等宽面）；原 `.weight(.bold)` 修饰与工厂 mono+bold 直造同达「等宽 20pt 粗体」，且与同页相邻行（已走 FontFactory.font 的 f12 行）归一。
- **D 类**：构造代码逐字迁入（addingAttributes traits weight → UIFont(descriptor:size:)），入参/出参逐值同；迁入点是工厂，字面随之入单点。
- **未动面**：dynFont/uiFont/derivedMono 入参形态、Marks 属性串 traits 机制、capsuleHeight 基线、扩展文件——逐项如上裁定，呈现零变更。

## §4 断言（verify 新组 [182] BS182）

- BS182-1 旁路普查（python 跨度计数，与普查同法）：A/B/D 三形态在工厂外恒零，唯白名单扩展文件钉（A=1、B=4、D=0）；`UIFont.systemFont/monospacedSystemFont` 直造全仓（工厂外）恒等于 capsuleHeight 基准段内计数 2。
- BS182-2 单点出口在位：boldVariant 定义恰一（工厂）+ Marks 消费恰一；工厂 font mono 形参 + 桥指纹行 mono 出口在位；工厂粗体出口基线钉 108。
- 负对照（独立副本实证四项恰红）：① 任一文件回加 `.system(size:, weight: .bold)` → residue 红；② 回加 `.weight(.bold)` → 红；③ Marks 回加 `UIFont.Weight.bold` → 红；④ 任一工厂粗体出口改回 .regular（出口数 107）→ 红。恢复后 BS182 OK。
- 与既有组对账：FW94（中间档零残留 + legibility 单点 + 两面工厂钉）判据不触碰、收口后仍全过（见 §5）；[181] DC181 覆盖清单——本批无新文件、无新注册面，清单零改动（FontFactory 既有条目认领不变，boldVariant 为其内部新增函数、记行锚不涉）。
- 既有组改判两处（均按各组自有沿革惯例、判据机制不变）：**HB91**（首页粗体面逐面钉）——MomentHome 12 处收编使计数面内工厂粗体出口 10 → 22、f16 锚 2 → 7、f13 锚 2 → 3（原十面逐面计数不变，改判注已入组内；与 audit_full_20261129 D-1 的 7 → 10 改判同例）。**SF116**（裸字面残留形态锁）——残留普查沿革续记 112 → 18（收编 94 式退出残留集：(b) 类 app 内 93 + 等宽粗体 1；残留 18 = (c) 判外面 17 + Widget 1），并注两判关系：SF116 当年「(b) 类非同症」是呈现判读（effectiveWeight 对 .bold 恒等），本批是构造单源判读，不悖；其 SF116-3 段内基准锁（capsuleHeight UIFont.systemFont 恰 2）与本批 C 类白名单逐值一致、未动。

## §5 验证账

- 基线（未改）本地 verify：962 ✓ + 6 环境红（ipa/Assets.car/开屏 JSON/产物语言包/SG49-4——无构建产物项，与历批同集）。注：脚本在 [165] 后有中途汇总门，本地 fail≠0 恒在此 exit、[166] 后组本地不执行（tree 有产物才过门），下行以后段口径计。
- 收口后本地 verify（原样跑）：962 ✓ + 6 环境红同集——与基线逐项同（前段含 HB91/SF116 改判后绿、FW94 绿）。
- 后段口径（仅在副本中摘中途门 exit、原脚本零改动）：全程 **1025 ✓ + 6 环境红同集**，[166]–[182] 全过、BS182 ✓ 在册（副本验毕已删）。
- 语法自检：改动 13 文件 swiftc -parse 全过。
- 类型自检：以 build-app2.sh 原 COMMON 参数对 13 个改动文件**逐个全跑** primary 全模块编译（本机工具链 ~/ios-native、含 FFI bindings 输入）：13/13 exit 0、零 error（前两线「本地仅 parse 漏类型错」的教训，本批以 primary 编译加固；终检仍以 0.9.91 tree 冒烟为准）。过程两处脚本自造假象已排除并留账：primary 文件在输入列重复致 duplicate 假红、漏 bindings 致 renderMathml 假红、误排 MomentLiveOpsAttributes 致 LiveOpKind 假红——均为量法问题、非产品码。

## §6 组号沿革与合流注意

- 本组自编 [182]；fix/scenario-adjudicate 线亦自编 [182]（SA 组）——0.9.91 组版按合流序定号顺延一组、锁值/判据一字不动（与 [178] 四线撞号同例）。
- 构建接线零变更：无新文件（65 文件不变）、build-app2.sh 零改动。
- 工厂改动两处均为增量 API（font 增默认形参、新增 boldVariant），存量调用面零改动；若 0.9.91 他线同动 MomentFontFactory.swift（DC 清单增补行不在该文件），合流冲突面仅限于此两段邻域。

## §7 附录：基线全量清单（A/B/D 类逐处）

### A 类（94 处）
| 文件 | 行 | 形态 |
|---|---|---|
| MomentBridgeSettings.swift | 66 | `.system(size: f14,                                   weight: .bold)` |
| MomentBridgeSettings.swift | 118 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 141 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 162 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 189 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 207 | `.system(size: f14, weight: .bold)` |
| MomentBridgeSettings.swift | 236 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 372 | `.system(size: f16, weight: .bold)` |
| MomentBridgeSettings.swift | 481 | `.system(size: f14, weight: .bold)` |
| MomentBridgeSettings.swift | 532 | `.system(size: f14, weight: .bold)` |
| MomentBridgeSettings.swift | 553 | `.system(size: f14, weight: .bold)` |
| MomentDiag.swift | 282 | `.system(size: f12, weight: .bold)` |
| MomentDiag.swift | 286 | `.system(                                         size: f10,           ` |
| MomentDiag.swift | 327 | `.system(size: f13, weight: .bold)` |
| MomentDiag.swift | 369 | `.system(size: f12, weight: .bold)` |
| MomentDiagView.swift | 98 | `.system(size: f16, weight: .bold)` |
| MomentDiagView.swift | 143 | `.system(size: f16, weight: .bold)` |
| MomentDiagView.swift | 292 | `.system(size: f14,                                                weig` |
| MomentDiagView.swift | 295 | `.system(size: f14,                                                weig` |
| MomentDiagView.swift | 390 | `.system(size: f13, weight: .bold)` |
| MomentDiagView.swift | 405 | `.system(size: f13, weight: .bold)` |
| MomentDiagView.swift | 419 | `.system(size: f13, weight: .bold)` |
| MomentDiagView.swift | 622 | `.system(size: f13, weight: .bold)` |
| MomentDiagView.swift | 739 | `.system(size: f17, weight: .bold)` |
| MomentDiagView.swift | 761 | `.system(size: f17, weight: .bold)` |
| MomentEditorView.swift | 482 | `.system(size: f18,                                           weight: .` |
| MomentEditorView.swift | 487 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 2328 | `.system(size: f11, weight: .bold)` |
| MomentEditorView.swift | 2497 | `.system(size: f14, weight: .bold)` |
| MomentEditorView.swift | 2541 | `.system(size: f13, weight: .bold)` |
| MomentEditorView.swift | 2552 | `.system(size: f13, weight: .bold)` |
| MomentEditorView.swift | 2790 | `.system(size: f22, weight: .bold)` |
| MomentEditorView.swift | 2889 | `.system(size: min(f22, 34),                               weight: .bol` |
| MomentEditorView.swift | 3331 | `.system(size: f14, weight: .bold)` |
| MomentEditorView.swift | 3524 | `.system(size: f20, weight: .bold)` |
| MomentEditorView.swift | 3565 | `.system(size: f20, weight: .bold)` |
| MomentEditorView.swift | 3599 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 3611 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 3629 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 3659 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 3853 | `.system(size: f22,                                       weight: .bold` |
| MomentEditorView.swift | 3860 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 3956 | `.system(size: badge == "PDF"                         ? f9 : f11, weigh` |
| MomentEditorView.swift | 3968 | `.system(size: f14,                                       weight: .bold` |
| MomentEditorView.swift | 4013 | `.system(size: f15, weight: .bold)` |
| MomentEditorView.swift | 4224 | `.system(size: f12, weight: .bold)` |
| MomentEditorView.swift | 4441 | `.system(size: f14, weight: .bold)` |
| MomentHome.swift | 2301 | `.system(size: f12, weight: .bold)` |
| MomentHome.swift | 2307 | `.system(size: f12, weight: .bold)` |
| MomentHome.swift | 2769 | `.system(size: groupFontSize,                               weight: .bo` |
| MomentHome.swift | 2857 | `.system(size: f13, weight: .bold)` |
| MomentHome.swift | 2965 | `.system(size: f16, weight: .bold)` |
| MomentHome.swift | 2977 | `.system(size: groupFontSize,                                   weight:` |
| MomentHome.swift | 2996 | `.system(size: f16, weight: .bold)` |
| MomentHome.swift | 3009 | `.system(size: f16, weight: .bold)` |
| MomentHome.swift | 3344 | `.system(size: f16, weight: .bold)` |
| MomentHome.swift | 3392 | `.system(size: groupFontSize,                           weight: .bold)` |
| MomentHome.swift | 3718 | `.system(size: f16, weight: .bold)` |
| MomentHome.swift | 3731 | `.system(size: groupFontSize,                               weight: .bo` |
| MomentLiveOpsWidget.swift | 97 | `.system(size: size * 0.52,                           weight: .bold)` |
| MomentMdViews.swift | 1061 | `.system(size: f18,                                       weight: .bold` |
| MomentMdViews.swift | 1066 | `.system(size: f15, weight: .bold)` |
| MomentMdViews.swift | 1071 | `.system(size: f11, weight: .bold)` |
| MomentPermissions.swift | 807 | `.system(size: f16, weight: .bold)` |
| MomentRecycleBin.swift | 162 | `.system(size: f14,                                   weight: .bold)` |
| MomentRecycleBin.swift | 209 | `.system(size: f17, weight: .bold)` |
| MomentRecycleBin.swift | 258 | `.system(size: f14, weight: .bold)` |
| MomentRecycleBin.swift | 446 | `.system(size: f18,                                       weight: .bold` |
| MomentRecycleBin.swift | 471 | `.system(                                     size: f14,               ` |
| MomentRecycleBin.swift | 487 | `.system(                                     size: f14,               ` |
| MomentRescue.swift | 96 | `.system(size: f28, weight: .bold)` |
| MomentRescue.swift | 158 | `.system(size: f16, weight: .bold)` |
| MomentRescue.swift | 291 | `.system(size: f13, weight: .bold)` |
| MomentRescue.swift | 516 | `.system(size: f14, weight: .bold)` |
| MomentRescue.swift | 522 | `.system(size: f14, weight: .bold)` |
| MomentRescue.swift | 528 | `.system(size: f12, weight: .bold)` |
| MomentSettings.swift | 33 | `.system(size: f17, weight: .bold)` |
| MomentSettings.swift | 79 | `.system(size: f17, weight: .bold)` |
| MomentSettings.swift | 123 | `.system(size: f14, weight: .bold)` |
| MomentSettings.swift | 206 | `.system(size: f16, weight: .bold)` |
| MomentSettings.swift | 284 | `.system(size: f16, weight: .bold)` |
| MomentSettings.swift | 566 | `.system(size: f16, weight: .bold)` |
| MomentSettings.swift | 578 | `.system(size: f16, weight: .bold)` |
| MomentSettings.swift | 881 | `.system(size: f18, weight: .bold)` |
| MomentSettings.swift | 1166 | `.system(size: f18,                                       weight: .bold` |
| MomentSettings.swift | 1248 | `.system(                                     size: f14,               ` |
| MomentSettings.swift | 1273 | `.system(                                     size: f14,               ` |
| MomentSettings.swift | 1341 | `.system(size: f14, weight: .bold)` |
| MomentSettings.swift | 1354 | `.system(size: f9, weight: .bold)` |
| MomentSettings.swift | 1434 | `.system(                                         size: f14, weight: .b` |
| MomentSettings.swift | 1777 | `.system(size: f16, weight: .bold)` |
| MomentSettings.swift | 1952 | `.system(size: f16, weight: .bold)` |
| MomentTextSize.swift | 132 | `.system(size: f16,                                           weight: .` |
| MomentTextSize.swift | 203 | `.system(size: f13,                                               weigh` |

### B 类（5 处）
| 文件 | 行 | 形态 |
|---|---|---|
| MomentBridgeSettings.swift | 392 | `.weight(.bold)` |
| MomentLiveOpsWidget.swift | 204 | `.weight(.bold)` |
| MomentLiveOpsWidget.swift | 255 | `.weight(.bold)` |
| MomentLiveOpsWidget.swift | 265 | `.weight(.bold)` |
| MomentLiveOpsWidget.swift | 273 | `.weight(.bold)` |

### D 类（1 处）
| 文件 | 行 | 形态 |
|---|---|---|
| MomentMarks.swift | 205 | `UIFont.Weight.bold (descriptor traits)` |

