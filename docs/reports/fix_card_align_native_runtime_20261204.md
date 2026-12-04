# 卡面对齐原生运行时复核与根治（fix_card_align_native_runtime_20261204）

用户 2026-12-04 装 0.9.110 后真机截图实报：文本卡与图片卡的标题/标签胶囊呈现仍不一致（红圈处）。本线归属 0.9.111 队列。分支 `fix/card-align-native-runtime-20261204`（基点 release/0.9.110 @ e60a7639）。

## 结论先行

- AF225（0.9.110 载荷）的原生侧只收敛了**上限常数**（标题上限统一、胶囊单枚上限新增），分配机制仍是 SwiftUI 的 `maxWidth` 软帧 + `Spacer` 协商，且两调用点标题字号 16/15 分叉未动。装机实测：两卡标题与胶囊的**实渲染宽均未达名义上限、欠量随内容漂移**——上限相同 ≠ 呈现相同，此即「还是不一样」的全因（proven，下 §2/§3）。
- 根治：标题行布局决定全量收口纯核心 `HomeTitleRowMath`（定额分配、零协商面、核心无卡种入参，图/文同规由签名构造保证）+ 标题字号两调用点统一为图片卡的 15 + 布局决定 Diag 记行（`HOME titlerow`）供装机逐卡读数对账。锁：[226] AF226 新组、AF225-1 与微差 11/12 改判。
- 运行时复量（本线可达口径）：核心表驱动以两篇真机实值复刻——饱和标签组下两卡几何逐值相等（见 §5）；真机复量归 0.9.111 装机批（Diag 读数判据已写死在 §6），本线不冒充已过。

## 1. 量测方法（设备匹配口径）

- 桥实读（app 0.9.110 / build 137 在线，中继三方对账 OK）：两篇真值——文本篇 m-a251a925-e1c，标题「好咯公民命名哦明明明明和明明哦婆婆哦婆婆人MSN儿」（25 字），标签 3 枚 = 标题胶囊 / rryyuuuiiiiiii（14 字符）/ Thettttyyy（10 字符）；图片篇 m-acd9ca46-129，标题「随手记｜小暑前tttttttttyyytt」，标签 4 枚（你笨呐嗯OKJoe / t×34 / ttttttyttyyy / The，第 4 枚被 take(3) 截去）。注：文本篇在截图前后被用户编辑过（updatedAt 2026-12-04T02:12:43Z），标签真值以桥实读为准、与 AF225 报告的旧值不同，属内容变更非呈现分叉。
- 桥无正文创建工具（notes_create 被 held back），同内容夹具无法经桥自建；量测以用户两篇真篇 + 截图像素量为准：截图 1179×2556px、3.0 px/pt，逐行 ink 边界量测，误差 ±2–3pt。
- 标题行总宽 w = 329pt（卡宽 361 = 屏宽 393 − 列表行 insets 16×2；内容宽 = 361 − 卡 padding 16×2，两卡同值）。

## 2. BEFORE 实测（0.9.110）

| 量 | 名义口径（AF225 后） | 文本卡实渲染 | 图片卡实渲染 |
|---|---|---|---|
| 标题帧上限 | titleCap = mainW = 164.5 | ink ≈140.7（8 CJK + …） | ink ≈153.7（12 字形 + …） |
| 标签区宽 | w×0.5 = 164.5 | ≈156 | ≈156 |
| 胶囊盒宽 | chipCap = 80.25（单枚上限） | ≈[47, 43, 47] | ≈[47, 46, 46] |
| 胶囊显字数 | —（无口径） | [2, 3, 3] | [2, 4, 4] |
| 标题字号 | —（AF225 列账未修） | 16 | 15 |

读数要点：两卡标题实渲染均低于上限 164.5 且欠量不同（−23.8 / −10.8）；胶囊被压至约 1/3 区宽、chipCap 80.25 从未生效；标签区宽两卡已对齐（≈156，AF225 的对半分在区级成立）。胶囊显字数差是盒宽协商结果 + 各标签内容长的合成，不是单枚上限在起作用。

## 3. 定因（proven）

1. **单路径**：列表呈现只有一条——MomentHomeListRows.swift 的 listRowView → MomentHomeGrid.swift 的 memoRow（全仓唯一调用点）→ 同一 titleRow，两卡共用，无第二条列表呈现路径。任务书所疑「另一条路径自带旧口径」在列表面证伪。
2. **分叉一 · 字号**：memoRow 两调用点 `titleRow(memo, size: 16)`（文本卡）/ `size: 15`（图片卡）。同宽上限下 16pt 恒少显字，直接违反用户「标题字数向图片卡对齐」口径。AF225 把字号差列账为设计差未修，与用户令冲突，本线改判修复。
3. **分叉二 · 分配机制软化**：titleRow 以 `.frame(maxWidth:)` 软帧 + `Spacer(minLength: 4)` 与标签区 HStack 协商分配——上限只是天花板，实际宽度由各子视图理想尺寸协商决定、随内容漂移；胶囊同理被协商压窄，chipCap 恒不 binding。AF225 只改上限常数、原生侧从未运行时量测（其报告未竟面载「真机目检随装机批」），故装机仍不一致。
4. **方卡族审计列账（本线不动）**：MomentHomeGrid.swift 的宽屏方卡族（LazyVGrid + squareTextCard/squareImageCard/squareTags）是另一布局族——标题与标签分行、squareTags prefix(2)+「+N」、字号 11/10、标题行数 3/1。不在本次截图面（截图为竖屏列表行），其形态差是宽屏设计面、非本线定因；如需宽屏与列表口径统一，另立线裁定。

## 4. 修法

- **纯核心** `HomeTitleRowMath`（MomentHomeRows.swift，TITLEROW-CORE 标记段，纯 Foundation、度量经闭包注入；循同文件 ExpandCountCore 先例，核心无卡种入参）：
  - 常量单点：rowSpacing 6、chipSpacing 4、chipPaddingH 5、pinZone 12（置顶圆点 6 + 间距 6），视图侧同值消费。
  - 分配：无标签 → 标题整行（扣 pin 区）、标签区 0；有标签 → 标题区 = w×0.5（扣 pin 区）、标签区 = w − 标题区 − 间距（AF225 对半口径保值）；胶囊 ideal = 实测("#"+标签) + 双侧 padding，base = min(ideal, chipCap = w×0.25 − 2，AF225 同式保值）；Σbase ≤ 可用宽则贴合（短胶囊不拉长），否则**等额水位配宽**（base ≤ 水位者冻结贴合、余者同落水位、Σ 恒等于可用宽）。
  - 呈现串预截断：配宽 < ideal 时取最长前缀 +「…」使实测宽 ≤ 配宽 − padding − 0.5 安全隙（二分、单调性成立），渲染侧 Text 不再二次截断、显字数由配宽唯一决定。
- **titleRow 重写**（MomentHomeGrid.swift）：只按核心输出落定额帧——标题 `.frame(width:)`、标签区 `.frame(width:)` + clipped、胶囊 `.frame(width: chip.width)` + 预截断串；Spacer 与全部 maxWidth 退出本函数。度量注入 = 渲染字体本体同一 UIFont（FontFactory.baseFont(f10, effectiveWeight(.regular))，即 FontFactory.font 的 CTFont 桥同源）经 NSString UIKit 度量——量与渲同源同值。
- **字号统一**：文本卡调用点 16 → 15（图片卡口径，用户令以图片卡为准）；titleRow 的 size 形参与既有缩放表达式不动（HB91-1 锚保持）。
- **Diag 记行闸** `TitleRowDiagGate`（宿主 MomentHomePerf.swift——Grid 因本线增行触 SZ216 体量锁，闸按量测/诊断族归属迁出，Grid 回落 991 行）：titleRow onAppear 按（篇 + 行宽取整 + 标签集）去重记 `HOME titlerow memo/w/titleW/tagW/chips=宽/字数,…`，去重集有界 512。
- **锁**：[226] AF226-1（核心纯度/无卡种入参/定宽三帧零协商/Diag 闸在位）+ AF226-2（核心表驱动实跑，见 §5；含 swiftc 归 TREE 类、抽取器 TREE 集加 226）；AF225-1 改判（chipCap 同式迁核 + 字号统一断言 + 旧形态 `let titleCap =` / `.frame(maxWidth: chipCap)` 全 app 零残留）；微差 11/12 改判（锚布局核心消费面）。

## 5. 验证账

- **核心表驱动 TITLEROW_CORE_PASS**（本机宿主 swiftc 实跑，桩度量确定性）：A 真机文本篇复刻（titleW 164.5、tagW 158.5、三枚各 ≈50.17、Σ+间距 = 158.5、呈现串 #标题…/#rryy…/#Thet…）；B 真机图片篇复刻（几何与 A 逐值相等、呈现串 #你笨…/#tttt…/#tttt…）；C 决定性（同输入 Layout 相等）；D 短标签贴合不拉长；E 无标签整行；F 置顶扣 12；G 单长标签 chipCap 恰生效（80.25）；H 水位冻结序 [33.5, 61.5, 55.5]；I 负对照扫掠（5 行宽 × 6 标签集：Σ配宽 + 间距 ≤ 标签区、单枚 ≤ chipCap、呈现串可入帧、标题+标签区划分恒等行宽——协商旧形态下皆可破）。
- AF225-1 / AF226-1 源码断言 PASS；`bash verify_ios_static.sh` **STATIC ALL PASS**；改动三文件（MomentHomeGrid / MomentHomeRows / MomentHomePerf）以 build-app2 同款参数逐个 primary 真编译零 error（本机工具链兜底口径、参数不降格）。全量 verify（含 TREE 组）按验证合并跑口径归合流批在 tree 跑一次。
- 数据四维：实时性——布局于每次渲染由当前标签集即时算定、无缓存驻留（标签派生缓存为既有内容键机制、本线未动）；准确性——宽度决定单点 + 量渲同源 UIFont，呈现即算定值；完整性——纯呈现改动、不触数据，标签 take(3) 与派生口径未动；可靠性——核心纯函数决定性（C 例锁）、Diag 有账（HOME titlerow 逐卡可读）、失败回落不适用（无 IO）。

## 6. 未竟面（归 0.9.111 装机批）

- **真机 Diag 对账**：装机后桥 `diag_search "HOME titlerow"` 读两篇记行，判据——同 w=329 下两篇均须 titleW=164.5、tagW=158.5；两篇标签皆饱和，三枚胶囊宽两卡逐枚相等（各 ≈50.2，设备 UIFont 实测决定小数）；呈现字数以记行 chips 段的 /字数 与截图互证。
- **同内容目检终判**：用户或装机批以同标题同标签组双卡截图终判（本线量测条件所限未自建夹具篇，见 §1 注）。
- Web 面不在本线：Web 对齐面已由 AF225 线以 probe_card_face_align 运行时探针验过，本线定因两分叉均为原生独有（字号调用点分叉、SwiftUI 协商分配），Web 无同型面。
