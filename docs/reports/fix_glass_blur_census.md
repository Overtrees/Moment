# 玻璃模糊全面排查与根治（fix_glass_blur_census）

线：`fix/glass-blur-census`（基线 main `9ab0f2b`，0.9.68）。用户
2026-11-28 18:47 实报：各按钮/浮层的模糊效果基本跟没有一样；18:48
补充 Web 端好像也有同样问题，Web 半升为正式普查面。报告分原生/Web
两账。红线：量测先行、根治在玻璃样式单点、断言锁机制 + 负对照、
结论分级。

## 一、数值基准（原版/Web 口径，proven）

原版归档（`.scratch/moment-original-archive-2026-11-25`）与现行
Rust Web 的 `styles/tokens.css` 玻璃段逐值一致，是为设计基准：

| 档 | 罩层（@supports 段）浅/暗 | 滤镜浅 | 滤镜暗 |
|---|---|---|---|
| overlay | rgba(255,255,255,0.84) / rgba(28,28,30,0.94) | blur(28px) saturate(1.8) | blur(28px) saturate(1.35) |
| content | rgba(255,255,255,0.74) / rgba(32,32,36,0.86) | blur(24px) saturate(1.7) | blur(24px) saturate(1.35) |
| control | rgba(255,255,255,0.9) / rgba(56,56,60,0.96) | blur(12px) saturate(1.5) | blur(12px) saturate(1.25) |

构造要点：Web 玻璃 = **纯背板模糊（blur+saturate、无面纱）之上叠
罩层**——合成不透明度即罩层值，背板透出率 = 1 − 罩层（control
10%、content 26%、overlay 16%）。`@supports not` 时回退近实色
（0.97/0.94/0.98）+ filter none，那是「不支持模糊」环境的回退
形态，不是支持形态。

## 二、原生账

### 2.1 普查（proven，源码级）

全 App 玻璃面收敛于三个修饰器：`GlassCard`（glassCard 内容档 /
glassControl 控件档）、`OverlayCard`（浮层档）、`ContentCard`
（实色、非玻璃，见 2.4）。关键面清单：

| 面 | 入口 | 旧实现 |
|---|---|---|
| 编辑页眉返回/•••钮、headerOverlay 返回钮 | glassControl | Material + 罩 0.90/0.96 |
| 完成胶囊（••• 展开态） | glassControl | 同上 |
| 标题胶囊 | glassControl | 同上 |
| 图片页页眉返回钮 | glassControl | 同上 |
| 首页头像（回退圆）/搜索触发胶囊 | glassControl | 同上 |
| toast 胶囊、音乐输入胶囊、设置/权限页药丸 | glassControl | 同上 |
| 拾起框 LiftFrame、首页网格卡、设置族/桥设置/救援/权限面板 | glassCard | Material + 罩 0.74/0.86 |
| ••• 菜单、斜杠面板、卡菜单、块菜单、导出面板、背景底表、图片页菜单、设置菜单 | overlayCard | **实色 overlayBg、无 Material** |
| slash 最近丸、备份类型徽章 | 手写 `.background(T.glassControlTint, in: Capsule())` | **无 Material、只有罩层** |

全仓 `.ultraThinMaterial` 旧时恰 1 处（GlassCard 本体）。

### 2.2 定因

**主因（proven 至算术界 + 结构）**：GlassCard 的栈是
`ultraThinMaterial + 罩层`，罩层 alpha 直接照抄 Web 罩层数
（0.74/0.90）。但 Web 的罩层之下是无面纱的纯模糊，原生罩层之下
的 Material 自带面纱（平台实现、等效不透明度约 0.6 量级）。合成
不透明度 = 1 − (1−m)(1−t)：content 档 ≥ 0.90、control 档 ≥ 0.96
（m 取 0.5–0.7 全区间），背板透出 ≤ 4%（control ≤ 3%）——对照
Web 设计透出 10%/26%，弱 3–8 倍。饱和图压钮时钮面 G 通道偏移
≤ 8/255，肉眼不可辨，即用户所见「跟没有一样」（历次截图钮压图
仍纯白与此吻合）。

**副因（proven）**：浮层档根本不在玻璃栈上——OverlayCard 用实色
`overlayBg`（#FFFFFF / #1C1C1E，alpha 1.0）+ 边 + 裁切，其形态
恰是 Web 在「不支持 backdrop-filter」时的回退形态，被当支持
形态移植。菜单/底表压内容时为全实色。

**散点（proven）**：两枚手写 chip 直接填充罩层令牌、无采样层，
是单点之外的近似玻璃残点。

**排除项**：层级隔断不成立——编辑页眉浮层与滚动内容同 ZStack
上下相邻、无不透明中间层（band-content 线已证内容直达 y=0 且
页眉浮层不构成遮挡）；截图中照片确在钮后，采样源存在。材质被
裁剪/承载层失效无证据。Material 面纱等效值 m 本身为
**inferred**（平台实现无规范数；结论对 m ∈ [0.5, 0.7] 不敏感，
见 §四补偿式）。

### 2.3 根治（玻璃栈单点）

- 罩层令牌按补偿式反推：t = 1 − (1 − 目标) / (1 − m)，取
  m 浅 0.60 / 暗 0.65 为标称——`glassTint` 0.74/0.86 →
  **0.35/0.55**；`glassControlTint` 0.90/0.96 → **0.75/0.88**；
  新增 `glassOverlayTint` **0.60/0.83**（目标合成 0.84/0.94）。
  合成透出率在 m 漂移 ±0.1 时恒在目标 ±2.5pt 内（control
  7.5%–12.5% vs 目标 10%），观感结论不押在 m 的点估上。
- `OverlayCard` 入玻璃栈：Material + glassOverlayTint + 原边/
  裁切不变；实色令牌 `overlayBg` 消费清零后整删（grep 零残留，
  仅沿革注释提及旧名）。
- 两枚手写 chip 改走 `.glassControl(radius: Radius.pill)`，
  罩层令牌消费点全 App 收敛为 GlassCard 三元分派恰 1 处。
- 布局/命中/动效零改动（只换背景栈与罩层值）；连带锚更新：
  R31-3 pill 计数 14 → 16（chip 收编 +2）、R31-8 Capsule 计数
  13 → 9（手写 Capsule 填充 −4），均已在锁内记沿革。

### 2.4 不改判面（登记）

`ContentCard`（编辑器内流内卡：音乐/链接卡身、附件行等）为实色
contentBg——其背板恒为页面平色、模糊无采样对象，且实色为该修
饰器注释在案的既定口径，不属本次「悬浮面压图」症状面，不动。

## 三、Web 账

### 3.1 普查（proven）

玻璃消费面：base.css（.action-btn 页头钮、.page-title.compact、
.list-item、.img-card、.glass-search-panel/-trigger、左滑钮）、
editor.css（.editor-fab、.editor-title-capsule、.editor-avatar-
button、.export-back、.music-input-pill、拾起框 ::before、图文
卡）、panels.css（菜单/底表 .backup-modal、.seg-btn、.diag-
capsule、.diag-export-btn、只读横幅）。全部声明标准 +
`-webkit-` 前缀成对（§24 锁计数对账：三文件成对相等）；
`@supports` 半透段与回退段齐全；令牌级联与原版逐值一致（§一）。

### 3.2 双引擎实测（proven，无头口径）

探针 `tests/probe_glass_blur.mjs`（本批新增）：夹具篇首图左 6%
纯蓝、余纯红，导入后开编辑页、滚至红蓝界压返回钮，截图同页
canvas 解码采样钮盘环 10 点 + 标题胶囊左端点。基线 dist
（9ab0f2b 源码本地构建）双引擎结果：

| 量 | Chromium | WebKit (WPE) | 设计预测 |
|---|---|---|---|
| fab computed bg / filter | rgba(255,255,255,0.9) / blur(12px) saturate(1.5) | 同左 | 同左 |
| fab 环 G 均值 | **230** | **230** | 0.9 罩层 → 229.5 |
| fab 环红侧点 | 255/230/230 | 255/230/230 | 红背板透出形 |
| fab 环蓝侧点 | 234/230/255 | 230/230/255 | 蓝背板透出形 |
| 标题胶囊压红点 | 255/230/230 | 255/230/230 | 同上 |

判读：CSS 交付（@supports 半透值生效）、背板采样、罩层合成三
环在两引擎均按设计工作，**Web 侧无移植缺陷**：钮压饱和红时呈
(255,230,230) 的可辨粉调，与纯白 (255,255,255) 明确有别。用户
观感「Web 也跟没有一样」的成因与原生不同：设计透出率本身只
有 10%（control 档），压在真实照片（低饱和、亮度分布宽）上时
透出远弱于纯色夹具——这是原版设计值本身的观感上限，原版同
值同滤镜、行为等价口径下不改判 Web 数值。WebKit 环点未见
Chromium 那样的界边渐变点（采样点恰落界外两侧），只证采样与
合成、不单独证其模糊半径；iOS 27 真机 WKWebView/Safari 的合
成面不在无头证据内，登记为 unknown、归装机格（§五）。

附带排除：本仓已知的 WebKit「媒体查询翻转不重建 backdrop
层」机理（深色切换玻璃胶囊线已以代际键根治四胶囊）症状是翻
转后底色/形状停旧值，与本次「静止态无模糊」不同型，不扩面。

### 3.3 Web 落码

无 CSS 改动（数值与构造经实测证明按设计工作，改值即偏离原
版）。落码为防漂移锁：verify_rustweb 新增 **§24 玻璃单点锁**
（三档罩层/滤镜级联逐值、@supports 守卫行、三样式文件
backdrop-filter 标准/前缀成对计数）。注：批五分支
（fix/repay-patch-debt-5）已在其树上占用 §24 编号，合并时后
到者改 §25（归主线组版对账）。

## 四、断言与负对照

原生 verify_ios 新增 **[79] GL79** 四锁（组号与 band-content
线 SB-19（[53] 内）不撞；若其他在跑线占 [79] 先到先得、合并
改号归主线）：

- GL79-1 玻璃栈单点：Material 全 App 恰 2 处（两修饰器本体）
  + GlassCard 三元分派在位。
- GL79-2 罩层补偿值三档逐值 + 旧照抄值 dynA 全串零残留。
- GL79-3 OverlayCard 入栈 + overlayBg 定义/消费零残留。
- GL79-4 罩层令牌消费恰 1 处 + 手写 `.background/.fill` 直填
  罩层零残留。

负对照（变异副本 + [79] 定点运行器实跑）：NC-1 罩层改回
0.90/0.96 → 恰 GL79-2 红；NC-2 slash 丸改回手写填充 → 恰
GL79-4 红（消费计数 2）；NC-3 OverlayCard 摘 Material →
GL79-1 + GL79-3 红。对照（未变异）四锁全绿。

全量对账：本机 verify_ios **759 ✓ / 6 ✗**（基线 755/6，+4 为
GL79 新锁；6 红逐项与基线相同、全为产物缺失类）；PD73 棘轮
406/1408/34 零增量。verify_rustweb **ALL PASS**（含新 §24）；
§24 负对照：罩层 0.9 → 1.0 改实 → 红；摘 editor.css 的
-webkit 孪生声明 → 红（标准 20 vs 前缀 16）。

Swift 编译级终判归 tree 组版冒烟（本机无 swiftc，既定分工）；
本批 Swift 改动限于修饰器本体与令牌值、两处 chip 的修饰器替
换，调用面签名不变。

## 五、装机验收格（已登记 plan_selftest_coverage §7 玻璃行）

1. 原生：编辑页深色/饱和图滚至页眉下——返回/•••/完成胶囊钮
   面透出模糊图色（与 18:19 红封面截图同位对比，不再实白）；
   标题胶囊压图同判；菜单/底表压内容透出罩下色。
2. 原生：首页头部压图文卡封面滚动，头像/搜索胶囊同判。
3. Web（真机内置浏览器开生产）：深色图压编辑返回钮应透出图
   色（粉调），与无头双引擎读数对账——此格关 §3.2 的 iOS
   WebKit unknown。

## 六、结论分级

- **proven**：数值基准与原版逐值一致；原生普查（三修饰器收
  敛、浮层实色、手写 chip 两枚）；合成不透明度算术界；Web
  普查与双引擎实测（G=230 = 设计预测）；断言/负对照结果。
- **inferred**：Material 面纱等效值 m ≈ 0.6/0.65（平台实现
  无规范数；补偿结论对 m ∈ [0.5, 0.7] 不敏感，装机像素格为
  其终判）。
- **unknown**：iOS 27 真机 WKWebView/Safari 的 Web 玻璃合成
  （无头 WPE 不代终判）；原生修复后的真机钮面像素（归装机
  格）。
