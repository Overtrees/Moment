# 搜索胶囊图文对齐 + 搜索文本粗体不明显 根治（fix_search_capsule_align）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 main 96e1b47（0.9.76），worktree `~/workspace/Moment-capsulealign`、分支
`fix/search-capsule-align`。两件同面实报（用户 2026-11-29 真机 0.9.76）：
① 搜索胶囊触发面「搜索」文本与放大镜图标高度不一致、视觉不对齐；
② 系统「粗体文本」开启后，胶囊图标变粗明显、搜索文本（触发面文字 +
展开面输入文本）粗体感不明显。

## 一、对齐量测账（占位清单与成立前提）

### 触发面（收起层，MomentApp.swift searchCapsule 触发层）

| 元素 | 现状（修前） | 盒构成 |
|---|---|---|
| Image magnifyingglass | `.font(FontFactory.font(size: searchIconOut, weight: .bold))`，**无 frame** | SF 符号的固有盒 = 字体排版盒：高由符号字体度量（ascent/descent 线）决定、**不等名义边长 20**，且字形在盒内按与文本共基线的排布偏置，字形视觉中心 ≠ 盒中心 |
| Text search.trigger | `.font(FontFactory.font(size: groupFontSize, weight: .regular))` + tracking(-0.1) | 盒高 = 14pt（.body 缩放）字体行高；「搜索」汉字在行盒内满格排布，字形视觉中心 ≈ 行盒中心 |
| HStack(spacing: 6) | 默认 `.center` | 按**盒中心**对齐：排版盒（约行盒量级）与文本行盒中心对齐后，两字形视觉中心错位、呈现高度不一——与用户实报逐项吻合 |

### 展开面（常驻层）

同病：Image 以 searchIconIn（18）裸排、无 frame；右侧 TextField 有
`.frame(height: 40)` 定高盒（Web input height:40 的等价移植），HStack
`.center` 下图标字形偏置问题同在。清除钮（xmarkCircleFill）无字号无定
盒、Web 无对应元素、非实报面，本批判外不动。

### 应然口径出处（不新造）

- **Web 基准**（行为等价源）：`.glass-search-trigger` 为
  `display:flex; align-items:center; gap:6px; height:66px`，图标是
  `search_markup(20)` 的 **20×20 定盒 SVG**（viewBox 24 网格）；展开面
  `.glass-search-panel` 同为 `align-items:center; gap:8px` + SVG 18 定盒。
  即 Web 口径 = 图标定盒 + 盒中心对齐。
- **原生既有口径**：设置行 SetRow 图标 `.frame(width: 24, height: 24)`
  定高正方槽、BackupRow `.frame(width: 28, height: 28)`，均 HStack 盒
  中心对齐。全仓图文并排无 firstTextBaseline 先例（仅 LiveOpsWidget 独
  立进程一处，判外）——基线对齐是「符号嵌入行内文本流」的形态，与胶
  囊的独立控件盒（Web flex 口径）不符，不取。

## 二、对齐根治（单点、行为等价）

两面图标各加定高正方盒，**盒边与该面图标字号同喂点**（与 Web「SVG 盒
边 = 其 size 参数」同源同值，与 SetRow「字号封顶至槽」同型）：

- 展开面：`.frame(width: searchIconIn, height: searchIconIn)`（置于
  `.padding(.trailing, 8)` 之前——8pt 间隔在盒外，与 Web gap:8px 的盒
  边口径一致）。
- 触发面：`.frame(width: searchIconOut, height: searchIconOut)`。

符号字形由 SwiftUI 居定盒中心，HStack 盒中心对齐后与 Web flex 逐项等
价。字号/字重/文案一字未动；胶囊横向占位变化 ≤ 图标排版盒与定盒之差
（约 1pt 量级），胶囊按内容定宽、无外部量测依赖此固有尺寸（已查
searchCapsule 消费面仅页眉一处）。

## 三、粗体不明显定因（结论分级）

- **路径无漏走（proven，静态全链追踪）**：触发面 Text 与展开面
  TextField 均经 `FontFactory.font(size:, weight: .regular)` 出口（SF116-1
  已锁两出口字面），工厂 `font` / `uiFont` / `derivedMono` 三出口全经
  `effectiveWeight` 单点映射；图标经同工厂 `weight: .bold` 出口，
  `effectiveWeight` 对粗体档恒等返回 .bold——图标变粗明显即此路。
- **应然模型（裁定原文）**：字重两档裁定与 diag_home_system_follow 的
  记账均为「正常档↔粗体档随开关**互换**」——legibility 开时正常档应呈
  现为粗体档，不存在第三档。
- **映射委托未实测（proven，批内自记）**：feat_font_weight_system_two_
  grade §四自记——响应值委托 `UIFont.preferredFont` 逐样式实取，「逐
  样式响应数值由 preferredFont 本体给出、本批不写死、**未逐样式实
  测**」。该委托给出的是 preferredFont 的可达性渐进响应（中间量级），
  非裁定的档位互换。
- **真机对照（用户终判 + 推断分级）**：同一胶囊内图标（粗体档）变粗
  明显、文本（正常档经委托响应）不明显——正是「响应值 < 粗体档」的
  签名。委托响应在本环境的确切数值 **unknown**（本机无 iOS 运行时可
  采样 preferredFont 描述符）；「响应为中间量级」为 **inferred-strong**
  （用户同面对照观察 + 委托机制性质 + 路径 proven 三脚架）。
- **定因**：工厂映射问题，非路径漏走。委托实现以一个未实测、未登记
  的中间档，静默替换了裁定的两档互换——与「只留两档、自定梯度退役」
  的裁定不符。

## 四、粗体根治（工厂单点，全出口同受益）

`FontFactory.effectiveWeight` 改判为两档互换字面：正常档 +
legibility == .bold → 直取 `.bold`；委托派生
（legibilityResponseWeight + NSLock 缓存）整组退役、grep 零残留；
FontHub 侧 legibility 注释同步改判留痕。**未在胶囊处写死 .bold 字面**
（用户既定「跟随系统派生」口径）——胶囊两面代码除对齐定盒外零改动。

受益/影响面盘点（三出口全消费者）：

- legibility **关**：映射恒等，全 App 呈现逐值不变。
- legibility **开**：全部正常档面（SwiftUI `font` 出口、UIKit `uiFont`
  出口、derivedMono 派生面）由委托中间响应改呈粗体档；粗体档面两态
  恒等、零变化。
- 行为等价边界：等价对象是**裁定模型**（两档互换），不是旧实现的未
  实测中间值——旧值本身从未被任何裁定登记为应然，此点明示。

## 五、断言账

- **新增 [123] CA123**（组号沿革：[122] 已由拆分合流线预留，本组自
  [123] 起）：段取 searchCapsule 真段界（SF116 同源取法），锁同源关
  系不锁像素——CA123-1 展开面图标块内字号喂点 searchIconIn 与定盒边
  同点恰一；CA123-2 触发面同 searchIconOut；CA123-3 两定盒全文件各
  恰一（防分叉副本）。总结行组单加 [123]。
- **[94] FW94-1/2 改指**（锁值随机制改判、沿革注在位）：FW94-1
  `UIFont.Weight(` 构造面恰一 → **恒零**（唯一构造点即委托派生点，
  随派生退役）；FW94-2「preferredFont 派生恰一」→「preferredFont 全
  仓零残留 + 旧派生函数名零残留 + effectiveWeight 段内互换字面钉
  （guard 两条件 + return .bold）」；三出口经 effectiveWeight 的段内
  断言不变。胶囊两文本出口由 SF116-1 既锁，与 FW94-2 组成「胶囊 →
  工厂 → 互换」的完整锁链。
- **负对照四件**（落码前文件副本法、禁 git checkout、还原后哈希恒
  等）：① 摘触发面定盒 → CA123 恰红触发支（块内 != 1 + 普查 != 1）；
  ② 摘展开面定盒 → CA123 恰红展开支；③ effectiveWeight 的
  `return .bold` 改 `return weight` → FW94 恰红「swap literal
  missing」单点；④ 工厂内回植一处 preferredFont 调用 → FW94 恰红
  「delegation residue: preferredFont != 0」单点。

## 六、验证账

- 基线（本 worktree，96e1b47 原树）：853 ✓ / 6 ✗（ipa / Assets.car /
  开屏 json ×2 / 语言包 / SG49-4 样本，产物缺失环境红）。
- 终树双跑：**854 ✓ / 6 ✗**，红集与基线逐字一致、两跑绿集恒等；增量
  恰 CA123 一组（FW94 为改指、计数不变）。
- PD73 棘轮 CNT=406 / FLOOR=34 / PRES=1408 双跑恒等，未抬帽。
- swiftc -parse：MomentApp.swift、MomentFontFactory.swift 均过。

## 七、待装机终判（下一组版）

1. 对齐：触发面与展开面图标/文本视觉中心齐平（两面各看一眼）。
2. 粗体：系统「粗体文本」开 → 搜索胶囊文本与图标同步明显变粗；关 →
   文本复原正常档（Diag 应见 FONT legibility 行）。全 App 正常档面同
   步互换为预期内（§四影响面），若有单面观感异议按面回收、不回退工
   厂单点。
