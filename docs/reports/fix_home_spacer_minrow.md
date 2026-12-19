# 首页组内图→文间距实测 58.47（设计 12）定因与根治：List 最小行高归零（2026-11-28）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


> 状态：**落码完成**（分支 fix/home-spacer-minrow，基线 main 9ab0f2b / 0.9.68）。本机 verify 756 ✓ / 6 ✗（6 红与基线逐字一致、全为产物缺失类，tree 构建自解）；Swift 编译归 0.9.69 组版 tree 冒烟；机制终判归 0.9.69 装机后桥 home_geometry 复量（清单见 §七）。
> 领地：`ListView` 首页窄屏 List 本体一处修饰 + verify [30] 追加 F30-25。不动任何行的设计高、不动 F30-13/14 既有账。

---

## 一、实报与证据（proven）

- 用户实报：竖屏首页「今天」组内图文卡与文本卡的上下间距过大（截图 51CD54B9，2026-11-28）。
- 桥探针 home_geometry（0.9.68 真机，window 坐标、settled）：行序 guide（置顶文本卡，h 66.33）→ img1（h 262.40）→ img2（h 262.40）→ text（h 73.33，带「展开 5 条」）→ welcome（h 66.33）；cardGaps = [32.47, 6.27, 58.47, 58.33]（与行帧逐项互算一致）。
- 截图主线直读：img2 与 text 同属「今天」组（18:39 / 18:30），两者之间的带内**没有任何组头文字**、纯背景；「过去 7 天」组头在 text 与 welcome 之间、可见。
- 源码账：组内 img→txt 之间唯一行 = 间隔行 `Color.clear.frame(height: 6)` + `.listRowInsets(EdgeInsets())` 零（MomentApp.swift ListView body），合成应 = 上卡 bottom inset 3 + 6 + 下卡 top inset 3 = **12**（verify F30-13/14 锁）。
- 反推实测占位：间隔行实际槽高 = 58.47 − 3 − 3 = **52.47**；text→welcome 跨组组头行实际槽高 = 58.33 − 3 − 3 = **52.33**（组头槽设计 = topInset 25 + 14pt 字行高 ≈17.5 + bottom 3 = 45.5，卡到卡设计应 ≈51.5）。

## 二、定因（机制 = inferred-strong，终判待装机复量）

**两行同地板**是判别性证据：间隔行（设计 6、零 insets）与组头行（设计 45.5、insets 25/3）设计高迥异、insets 迥异，实测槽高却同落 ≈52.3–52.47（差 0.14，在帧取整噪声内）。逐行各自的原因给不出同一落点；唯一能同时解释两者的，是一个外加于全 List 的**行槽最小高地板 ≈52.4**：凡设计槽高低于地板的行一律被抬到地板。

该地板与 SwiftUI List 的 `defaultMinListRowHeight` 吻合：名义默认 44、随 Dynamic Type 缩放，用户设备上 44 × ≈1.19 ≈ 52.4。F30-13 锁的是「全行显式 insets、零默认依赖」——但 insets 只是行高合成的一个输入；最小行高是 List 本体层面的环境默认，不在任何一行上声明，故在既有断言下不可见（与 0.9.56「缺席型缺陷」同族：坏的不是写错的值，是缺席的声明遇上系统默认）。

历史注记：最小行高假说在 0.9.56 间距案（fix_home_card_spacing）曾被消去——彼时实测 72 = 分隔行 34 + 默认 insets 继承 32，地板假说给出 ≈50+ 与实测不符、且当时只有一行异常。本次两行同地板是彼时不存在的签名，假说因此重新成立且为唯一解。

SDK 实证（tree 工具链）：iPhoneOS27.2.sdk `SwiftUI.swiftmodule/arm64e-apple-ios.swiftinterface:7229` —— `extension SwiftUICore.EnvironmentValues { public var defaultMinListRowHeight: CoreFoundation.CGFloat { get set } }`，`@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)`。部署目标 16.0 无碍；经 `.environment(\.defaultMinListRowHeight, 0)` 写入即正道，值 0 = 行高完全由内容 + insets 决定。

附带定损：首组组头三态设计槽高（常态 45.5 / 横幅·notice 紧邻 42.5 / loadFailed 48.5）全低于地板——AUD-A-08「组头文字上间隔恒 28」的动态账在真机上同样被地板扭曲（槽被抬高 3.8–9.8 随邻居态漂移），归零后账面才真正成立。

## 三、全行高对账表（首页窄屏 List，名义值口径）

设计槽高 = 内容高 + 上下 insets；钳值 = 设备实测地板 ≈52.4（名义 44 × DT 缩放）。

| 行 | 构成 | 设计槽高 | 现行实测/推论 | 归零后 |
|---|---|---|---|---|
| spacerRow（常驻首行） | frame 132 + insets 0 | 132 | 132 | 132 |
| readonlyBannerRow（只读态） | 单行 ≈15（f12）+ insets 0/6 | ≈21 | ≈52.4 被钳 | ≈21 |
| noticeRow（公告在位） | 单行 ≈15（f12，折行另加）+ insets 0/6 | ≈21 | ≈52.4 被钳 | ≈21 |
| newCardRow（常态） | 卡 ≈67.4（f16 行 + 间距 4 + f12 行 + 纵 padding 28）+ insets 3/3 | ≈73.4 | ≈73.4 | ≈73.4 |
| groupHeader（首组） | 字 ≈17.5 + top T + bottom 3；T = max(28−b, 3)，b = 3/6/0 → T = 25/22/28 | 45.5 / 42.5 / 48.5 | 三态皆被钳 ≈52.3 | 各回设计值 |
| groupHeader（后续组） | 字 ≈17.5 + top 25 + bottom 3 | 45.5 | ≈52.33（探针反推） | 45.5 → 跨组卡到卡 51.5 |
| memoRow 图卡 | 内容 262.40（探针实测）+ insets 3/3 | 槽 268.4 | 同 | 同 |
| memoRow 文卡 | 内容 ≥66.33（探针实测最小）+ insets 3/3 | 槽 ≥72.3 | 同 | 同 |
| **图/文间隔行** | frame 6 + insets 0 | **6** | **52.47（探针反推）** | **6 → 合成 12** |
| 底部留白行 | frame 17 + insets 0 | 17 | 52.47（推论，见下） | 17 → 末卡下总留白 20 |
| emptyRow（空态） | 纵 padding 112 + 图标 f44 + 标题 + 说明多行 + 按钮 | ≥ ≈290 | 同 | 同 |

**钳高依赖核查**（改前必答）：设计低于钳值的行共五类——横幅、notice、组头、间隔行、底部行。逐项核视觉构成：横幅为无背景形状的单行横排（图标 + 文字 + 文字钮）、notice 为纯文字单行、组头为单行文字（其节奏由 insets 定义、钳制只注入幻影高）、间隔/底部为纯透明占位。**无任何一行的视觉构成依赖钳高撑形**，归零只是收掉幻影留白；五类行的设计高本线一概未动。高于地板的行（占位 132、新建卡 ≈73.4、备忘卡 ≥72.3、空态 ≥290）归零前后不变。

**底部留白推论登记**（inferred）：底部留白行与间隔行同构造（Color.clear + 显式 frame + 零 insets），间隔行实测被钳 52.47 → 底部行同钳 → 末卡下总留白现 ≈ 3 + 52.47 ≈ **55.5**，与 C-A8 账面 20 不符；归零后回 20。复量格见 §七。

## 四、根治落码

首页 List 本体修饰链单点加 `.environment(\.defaultMinListRowHeight, 0)`（挂 `.listStyle(.plain)` 之前、List 闭合后），附全账注释。选点理由：

- 地板是 List 本体的环境量，根治点必须在同一层——在间隔行处打补丁（如负高、偏移）只救一行，组头/底部/横幅/notice 四类同病行仍被钳（红线：不在消费方打补丁）。
- 本 List 全行高均已由 insets + 内容显式合成（F30-13），最小行高是唯一未声明的系统默认；归零后全 List 无其他隐含地板（`.listRowSpacing` 全仓未用、行间 接由 insets 唯一合成）。

## 五、断言（verify [30] 追加 F30-25）

- **F30-25 最小行高归零锁**（紧随 F30-14 并置）：python 机制普查三件——① 全 app Swift 中 `.environment(\.defaultMinListRowHeight, …)` 写点恰一处；② 其值恒 0；③ 写点位于 ListView 段内首页 List 本体的修饰链区间（`List {` 之后、`.listStyle(.plain)` 与 `.scrollContentBackground(.hidden)` 所界定的链内）——挂到行上、别的视图上、或改非零值即红。普查形态不入 [73] 棘轮存量（与 [74] BG74 同纪律）：改后 PD73 stock 仍 CNT=406 / PRES=1408 / FLOOR=34，与基线逐字一致，**棘轮零增量**。
- 本机 verify 对账：基线 755 ✓ / 6 ✗ → 改后 **756 ✓ / 同 6 ✗**（红集逐字一致，净增 F30-25 一条 ✓；6 红全为 ipa/Assets.car/开屏向量/语言包/SG49-4 产物缺失类，tree 构建自解）。
- **负对照实证**：临时摘除 `.environment` 修饰行重跑 → 755 ✓ / 7 ✗，新增红恰为 F30-25 一条（census 报 sites=[] + chain anchor missing），余组全不变；复原后回 756 ✓ / 6 ✗。

## 六、普查：全 app 其他 List（只报不改）

- 全 app SwiftUI `List` **恰一处** = 本案的首页窄屏 List（MomentApp.swift ListView.body）。`Form`、`List { Section }` 全仓零（历史 trap 定案形态）。
- 其余各面（设置族、编辑器、图片页、诊断、桥设置等）全为 ScrollView 构造（MomentApp.swift 内 ScrollView 49 处），不经 List 行高机制，不受 `defaultMinListRowHeight` 影响；首页宽屏 gridHome = ScrollView + LazyVGrid、间距显式 gap，亦不受影响；小组件 MomentLiveOpsWidget.swift 无 List。
- 结论：本钳制的影响面与根治点恰好重合（仅首页窄屏 List），无其他待修面。

## 七、装机复量清单（0.9.69 组版后，桥 home_geometry，同数据同屏）

| 格 | 期望 | 改前实测 |
|---|---|---|
| 组内 img→txt cardGap | **≈12** | 58.47 |
| 跨组 cardGap（文卡→次组首卡，含组头） | **≈51.5** | 58.33 |
| 组内 img→img cardGap（对照，不应变） | ≈6.3 | 6.27 |
| 列表底部留白（滚至底，末卡帧底→List 底） | **≈20** | ≈55.5（推论） |
| guide→img1 间隙（判别格，见 §八） | 若伪影则 ≈51.5（组头回设计槽 45.5） | 32.47 |

## 八、登记项与回退说明

- **guide→img1 间隙子项（unknown）**：该间隙跨置顶组→今天组边界，按帧反推的今天组头槽 = 32.47 − 3 − 3 = 26.47，低于其设计槽 45.5 达 19.0——钳制机制只抬高不压低、解释不了。候选：探针行帧登记时序伪影（rowFrameStore 为 onAppear/onChange 喂的存量盒，guide 帧可能定格于分组落定前的布局瞬间）；或置顶边界另有未识机制。本线不动它：归零不可能令任何槽低于设计值，该格若异常必与本机制无关。按 §七判别格复量二分：回 ≈51.5 则伪影结案；仍 ≈32.5 则另立线定因。
- **回退说明**：若装机复量 img→txt 仍显著大于 12（如仍 ≈52 量级），则最小行高机制推翻——归零修饰的去留由主线重裁，定因重开（候选面：行槽另有下限源、分隔行 GeometryReader 残留等，逐项消去）；若部分行回落、部分未回落，按行逐个重查其槽合成，不整体回滚。
