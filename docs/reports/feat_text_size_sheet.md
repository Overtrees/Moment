# 文字大小行内展开 + App 自定义档（feat/text-size-sheet）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 df42ced（字重两档线），分支 feat/text-size-sheet，随 0.9.74 组版。
呈现形态经两轮裁定：初版任务书为底部弹窗，评估后改判**行内展开**为现行
实现；底部弹窗（方案一）规格完整保留于本文 §6 作备选，用户 0.9.74 装机
看行内展开视觉后再定去留。

## 1. 语义模型

- 默认**跟随系统**：有效类别 = 系统类别（现行行为不变）。
- 弹窗/展开区内可选 **App 自定义档**：选档后 App 按自有档位走，系统类
  别再变 App 不动；点「跟随系统」归位行即时恢复跟随。
- 覆盖只经 FontHub 单点进入（§2），全消费面零改动。

## 2. 覆盖单点实证（FontHub，MomentFontFactory.swift）

FontHub 新增：

- `systemCategory`：系统类别原始输入，只由应用现值与系统变更通知更新。
- `textSizeOverride`（@Published，nil = 跟随系统）：App 自定义档。
- `category` 改为**有效类别** = `textSizeOverride ?? systemCategory`，
  仍是全应用字体类别的唯一发布值。
- 持久化键 `fontSizePref`（与 LangStore.langPref 同式）：值 `"system"` =
  跟随系统、类别 rawValue = App 档；init 复原经 `isKnownCategory` 合法域
  校验（标准 7 档 + 无障碍 5 档），域外残值不认、按跟随系统走。
- `setTextSizeOverride(_:)` 为唯一写点：落盘两写（档值 / "system"）+
  有效类别重算；有效类别变了才 `epoch += 1` 并留痕
  `FONT override -> …`，同值只换归属时留痕 `(effective unchanged)`、
  epoch 恒定不扰动文本面。
- 系统通知处理改判：override 在位时只更新 `systemCategory` 并留痕
  `FONT system -> … (override … holds)`，有效类别/epoch 不动；跟随态
  保留原 `FONT category -> …` 行格式不变。

**单点成立范围（实证）**：FontFactory 三出口（scaledSize / 字体构造 /
traits）全经 `hub.traits` 取有效类别，override 落下即自动生效、零改动。
**但**全仓 121+ 处 `@ScaledMetric` 喂点读的是 **SwiftUI 环境类别**（自
宿主 view controller 的 trait 派生），不读 hub——只改 hub 则这批喂点在
App 档下仍跟系统走。故补**宿主 trait 同步腿**才算全消费面收口：

- `FontHub.traitOverrideSink(for:)`：订阅 `$category`，override 在位时
  把宿主 `traitOverrides.preferredContentSizeCategory` 钉为有效类别，
  归位钉回 `.unspecified`。钉值取 sink 闭包入参（@Published 在 willSet
  发射，闭包内直读 `category` 会慢一拍拿到旧值——已避）。
- API 口径经本机 iPhoneOS27.2 SDK 头文件/接口实证：旧
  `overrideTraitCollection` 已从 Swift 接口移除（写了必编译失败），
  iOS 17+ 正路为 `traitOverrides`；部署目标 16.0 下以 `#available
  (iOS 17.0, *)` 守卫，17 前此腿静默缺席（工厂腿仍在，见 §9 留账；
  用户设备 iOS 27 不受影响）。
- 三宿主接线：根宿主（MomentStatusBarRoot 的 StatusBarHostingController，
  makeUIViewController 挂订阅、属性持有）、编辑页与图片页承载
  （MomentEditorTransition 两承载，viewWillAppear 挂、真正移除时清）。

## 3. 档位表取舍

滑杆阶梯 = `FontHub.ladder` 标准 **7 档**（XS / S / M / L / XL / XXL /
XXXL），与系统「文字大小」页默认形态同阶梯。无障碍 5 档（AX1–AX5）
**不入滑杆**：其定位是常用范围之外的放大区，滑杆行程纳入会压缩常用段
分辨率；且跟随系统时无障碍档仍由系统类别全量驱动、不受影响。系统正
处于无障碍档时滑杆指示钳在大端（index 映射钳制），拖动即落回标准阶
梯——此行为在控件注释与本文 §9 留账。

档位名五语入 Lang 表（§7）：英系用系统官方名（Extra Small … Extra
Extra Extra Large，L = Large）；中系 L = 「标准」。

## 4. 行内展开构造（MomentTextSize.swift，新独立文件）

- `TextSizeRow`：设置页外观卡内唯一落点（MomentApp 设置行原静态
  HStack 整段删除、只留一行注释 + `TextSizeRow()`；三个旧行键在
  MomentApp 归零、全迁新文件）。
- 行本体与原静态行同账：f16 粗体标题 + f12 副文案 + f13 右值（跟随系
  统 / 档位名）+ 「›」展开标记（展开转 90°）；Button + RowPressStyle。
- 展开/收起：`withAnimation(.easeInOut(duration: 0.28))` 同步栈内回流，
  语言行随动画下沉/回位，无跳变。展开态由 `TextSizeRowModel`
  （ObservableObject + @StateObject）持有——本工具链无 @State 宏插件、
  全仓既有口径即如此（真编译实证见 §8）。
- **不设微滚的几何前提**：文字大小行居外观卡首行、展开区总高有界
  （说明 + 归位行 + 58 高滑杆段 + 链接行 + 发丝线与内距），展开后控件
  底距卡底恒有语言行整行余量，设置页本身可滚且行在卡首——展开不触发
  页滚即可达。若后续外观卡上加行改变此前提，需重估。
- **不设预览行**：设置页各行字号即随有效类别实时变的活预览，单设样例
  行是重复反馈，按红线不留。
- 展开区 `TextSizeControls` 自上而下：说明一句 / 「跟随系统」归位行
  （在位显勾、点按 `setTextSizeOverride(nil)`）/ 发丝线 / 滑杆 / 发丝
  线 / 「无障碍设置中的更多内容…」链接行（accent 色，
  `openSettingsURLString` 跳转——公开 API 只能达本 App 设置页、达不
  到无障碍子页，如实口径，不用私有 prefs: 方案）。
- 展开/收起 Diag 留痕 `SET textsize expand/collapse`。

## 5. 控件固定度量（有意判外登记）

滑杆控件段 `TextSizeSliderControl` **不随 FontHub 缩放**（系统同口径：
系统文字大小页的滑杆不缩放自身，防拖动中靶心漂移）：

- 字面字号写定（小 13 / 大 21）、段高钉 `.frame(height: 58)`；
- 段内零 @ScaledMetric、零 FontFactory/scaledSize 派生——[95]-5 以普查
  锁死（段文本切分后禁串 + 高钉在位 + 滑杆写链在段内）。
- 此豁免只限控件本体，已在 FontHub 消费面普查登记为有意判外；行本体
  与展开区其余行仍是内容面、随有效类别缩放。
- 滑杆行为：Binding 的 get = `override ?? systemCategory` 的 ladder
  index（跟随系统时位置反映系统当前档、整体 opacity 0.55 置灰但可
  拖），set = `hub.setTextSizeOverride(...)`（拖动即选档、即时生效、
  落盘）。7 刻度点对拇指行程为近似对齐（leading 37 / trailing 45）。

## 6. 方案一（底部弹窗）备选规格 — 保留待用户装机后定去留

翻案成本 = **只换呈现层**：里子（FontHub override 单点、阶梯、落盘、
Diag、i18n 键、[95] 断言主体）全部不动，接缝点是把 `TextSizeControls`
从行内展开区改挂进底表壳。

- **底表形态**（复用备份确认底表现行口径，不新造）：页内 overlay、透
  明遮罩点按取消、悬浮卡横距 14 / 底距 safe-area + 14 / maxWidth 600、
  glassCard + Radius.panel；进场 spring(0.25, 0.86) **仅淡入、无位移**
  （2026-11-23 定案，位移曾是确认弹窗底部实心栏根因，不得回加）。
- **内容序**（自上而下）：标题「文字大小」/ 说明一句（与行内版同键）/
  实时预览行（样例文本随有效类别缩放——底表内设置页本体不可见，故
  方案一须带预览行，与行内版取舍相反）/ 「跟随系统」归位行 / 滑杆卡
  （白卡面、小/大 + 刻度，即现行 `TextSizeSliderControl` 整段移入）/
  链接卡「无障碍设置中的更多内容…」。
- **接缝点**：`TextSizeControls` 拆为「归位行 + 滑杆 + 链接行」三段即
  可分别落入底表卡列；设置行回归纯触发行（值文案不变）；行内展开的
  动画与 Model 退役。[95]-4 的落点锚随之改判（TextSizeRow() 触发形
  态），其余锁不变。

## 7. i18n 键表

五包各 +11 键（各 476 键、键集互等，深检全绿）：

| 键 | 语义 |
|---|---|
| settings.font_app_note | 说明：默认跟随系统、可在此选 App 档 |
| settings.font_more | 无障碍设置中的更多内容… |
| settings.font_min_label / font_max_label | 滑杆左「小」/ 右「大」 |
| settings.font_step_xs / s / m / l / xl / xxl / xxxl | 7 档位名 |

- 档位名取值走深检 D6 形（`let key = TextSizeLadder.nameKey(for:)` +
  `Lang.t(key)` 两处），7 键经 D6 动态认领、非僵尸（深检证据行在案）。
- 7c 豁免登记 +8 条（字典序）：ja-JP 的 min/max_label，zh-TW 的
  min/max_label 与 step_m / xl / xs / xxxl（短译与英文同形类）；实算集
  == 登记集、无失效登记。
- 标题沿用既有 `settings.font_size`，副文案沿用
  `settings.font_system_note`，归位行沿用 `settings.follow_system`
  （三键自 MomentApp 迁至新文件消费，键本身不变）。

## 8. 断言账与本机真编译自检

**verify_ios.sh**：构建遍数锁 37 → 38（13 处 per-file 计数锁改判、
6 处 ok 文案改判；build-app2.sh 中 MomentTextSize.swift 全 38 遍登记、
textsize.o 入链接行；DT46-6 同款集合对账自证 38 主遍输入集全等）。

**新组 [95] TS95**（置 [94] 后）七项：

1. 覆盖单点：override 引用面恰 {FontFactory, MomentTextSize} 两文件；
  setter 定义恰一 + 落盘两写 + 合并式在位；init 复原式恰一；
  `fontSizePref` 引用仅工厂；`traitOverrides` 写点仅工厂 1 处。
2. 宿主接线：`traitOverrideSink` 定义恰一、接线根 1 + 编辑/图片 2。
3. 阶梯守恒：ladder 7 档顺序与标准阶梯逐项等、无 AX 档混入。
4. 设置行落点：`TextSizeRow()` 恰一、旧键 MomentApp 归零、新文件五锚。
5. 控件零派生：滑杆段零派生禁串 + 高钉 58 + 写链在段内。
6. 五语 11 键齐全。
7. 构建登记：38 遍 + primary 遍 + textsize.o × 2。

**负对照三件**（各恰红其一、还原复绿）：NC1 摘 setter 合并式 → 红
「setter effective coalesce missing」；NC2a 断滑杆写链 → 红「slider
write chain missing」；NC2b 摘落盘两写 → 红「setter persist writes
!= 2」。还原纪律：未提交工作的负对照只用文件备份还原（中途曾误用
git checkout 冲掉未提交编辑、已按原文重落并复验，教训在案）。

**自检对账**：改前基线 792 ✓ / 6 ✗ → 改后 **800 ✓ / 6 ✗**，红集与基
线逐字一致（6 红全为产物缺失类：ipa / Assets.car / 开屏向量 ×2 / 产
物语言包 / SG49-4 无样本，归组版构建）。

**本机真编译**（本机 ios-native 工具链实跑三个 primary 遍）：

- MomentTextSize 遍、MomentApp 遍：全绿、产 .o。
- 初跑实证全仓零 @State 的原因（工具链无 SwiftUIMacros 插件）：展开
  态已按既有口径改 ObservableObject 持有。
- FontFactory 遍有 14 条 legibility 类型红——以 df42ced 干净 worktree
  同遍对照，红集逐字相同（行号平移），为**本机 mods/SDK 快照与 tree
  /opt/tc 口径差的环境伪影**，与本线改动无关（该码已随 0.9.73 在 tree
  绿出货）；本线新码（复原/setter/sink/TextSize）在其余两遍与声明检查
  中零红。真编译终判仍归 0.9.74 tree smoke。

## 9. Web 普查结论（只查不改）

Web 设置页文字大小行现行形态 = 行内分段控件（小 / 中 / 大三档 → 根字
号 14 / 16 / 19px，localStorage 键 `sj_fontsize`，默认 medium）。本质
是 Web 接不到系统类别时的**平台妥协三档**，与原生「默认跟随系统 + 7
档 App 阶梯」语义并行但阶梯不同：Web 无「系统类别」可跟，强行对齐只
能是把三档改名或扩档，均属形态工程、无行为收益。本线只查不改；是否
同改（例如 Web 档位名与原生阶梯文案对齐）留主线问用户。

## 10. 装机格（0.9.74）

- 默认跟随实证：全新/归位态改系统文字大小，App 全面随变（Diag 有
  `FONT category ->` 行）。
- 选档后：拖滑杆选档即时生效；再改系统档，App 不动且 Diag 有
  `(override … holds)` 行。
- 归位：点「跟随系统」即按当前系统类别恢复跟随（epoch+1 同链）。
- 实时性：拖动中设置页各行字号即时变（活预览）；编辑页/图片页在 App
  档下 trait 穿透终判（宿主腿三处都已接线，装机看编辑页喂点是否同
  档）。
- 链接行落点 = 本 App 设置页（达不到无障碍子页，公开 API 边界）。

## 11. 留账

- iOS 16 宿主 trait 腿静默缺席（traitOverrides 为 17+）：工厂 traits
  腿仍在，SwiftUI 环境喂点在 16 上 App 档不穿透；用户设备 iOS 27 不
  受影响，不为此另造钉法。
- 系统处于无障碍档时滑杆指示钳大端（§3），归位行仍可一键回跟随。
- 刻度点对拇指行程为近似对齐（§5），装机手感若偏再微调令牌值。
- 行副文案 `settings.font_system_note` 保留 Web 口径原文未改（语义仍
  属实：默认按系统类别决定）。
- 方案一（§6）去留待用户 0.9.74 装机看行内展开视觉后裁定。
