# 复合卡图/文接缝分割线（fix_card_zone_divider）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 装 0.9.72 后实报（附截图）：骨架供色统一卡面变量
（0.9.72 SK89）后，图文卡空态图区与文区同色无界，看不出哪边是图片
占位——须在接缝处加分割线。仓库 ~/workspace/Moment，分支
fix/card-zone-divider，基线本地 main 159038d（0.9.72 末笔）。只落
码 + 自检、不出包不推送，随 0.9.73。

## 一、分隔线令牌认定

- 原生 = `T.borderSoft`（dynA 浅 黑 0.05 / 暗 白 0.10），令牌注释
  本义即「边色/分隔/骨架线条」——分隔线单点现成，不新造。
- Web = `--border-color`（tokens.css：浅 rgba(0,0,0,0.05) / 暗
  rgba(255,255,255,0.1)），与原生逐值同源。
- 线形惯例：原生发丝线 = `Rectangle().fill(T.borderSoft)
  .frame(height: 0.5)`（诊断页等同式在位）；Web 分隔线惯例 =
  0.5–1px solid var(--border-color)。

## 二、普查全表

### 原生（编辑器块面为主）

| 面 | 结构 | 无图态病灶 | 处置 |
|---|---|---|---|
| ImgTextBlockView 图文卡 imageArea | VStack 图上文下、spacing 0 | 占位 Rectangle 引 contentBg 160 高、与文区同面无界（截图主诉） | **治**：占位底缘横线 |
| ImgTextBlockView 图文行 rowImageFace | HStack 图左（50%）文右、spacing 10 | 空/加载/失败三态图半引 contentBg、与文区同面无界（截图次诉） | **治**：图半右缘竖线 |
| CardBlockView readyCard 封面（linkCard/musicCard ready 态） | VStack 封面（2.4:1）上、文区下 | 封面经 ItemImageView 占位（加载/失败恒在的占位面）、与文区同面无界 | **治**：ItemImageView 加 bottomSeam 声明、本调用点传 true |
| CardBlockView 音乐骨架 skeleton | 封面 CornerRect（contentBg）上、三条字形线下 | 封面占位面与卡面同色、图区范围无界 | **治**：封面底缘线（SK89-5 计数随改判，见 §五） |
| CardBlockView 其余面型（fileRow/errorCard/inputPill/urlPill/emptyPill/errCard） | 图标 + 文行 / 胶囊 | 无图区 | 判外 |
| ImageBlockView 单图块 | 纯图区、无文区 | — | 判外（任务明示） |
| GalleryBlockView 画廊 | 纯图区（瓦阵 + 操作条、无文区） | — | 判外（任务明示） |
| VideoBlockView | 纯媒体区、无文区 | — | 判外 |
| AttachmentBlockView singleImage / AttachmentRow | 纯图区 / 图标 + 文件名行（图标非图区） | — | 判外 |
| MdImageView | MD 行内嵌图、非卡类块 | — | 判外（承 SK89 决定③） |
| 首页 memoRow / squareImageCard 封面 | 派生展示区：备忘无图时整区不存在（非恒在占位区）、图区几何由 16:9 / 网格定幅先行定义 | 加载瞬态同色，但区界由几何决定、不依赖色界辨认 | **本批判外**：且同批首页线 B 在动这两面、避撞；翻判成本 = 两调用点各加 `bottomSeam: true` 一行（机制已备），待用户一词 |

### Web

| 面 | 处置 |
|---|---|
| .itc-img-wrap（图文卡，含 .itc-placeholder 空态与 BlobMedia 加载/失败态） | **治**：wrap 底缘横线（无图态选择器命中，见 §四） |
| .itr-img（图文行图半） | **治**：图半右缘竖线 |
| .link-card-skeleton-cover（链接/音乐骨架封面） | **治**：封面底缘横线（纯占位面、恒线） |
| .lkc-cover（ready 链接/音乐卡封面） | **判外**：远程 URL img 直出、无占位面状态机（加载 = 浏览器增量绘制、失败 = 断图字形），与原生 ItemImageView 恒在占位面不同构；若恒加线则成图态亦有线、违 §三口径且 Web 无状态钩可判。其同构面（骨架封面）已治 |
| .img-cover（首页封面） | 同原生首页面判外 |
| export.rs 导出面 | 独立令牌系，承 SK89 不在射程 |

## 三、状态口径定案

- 查实（proven）：Web editor.css 现行三面（.itc-img-wrap / .itr-img /
  .lkc-cover）任何状态均无接缝边（无 border / box-shadow 于接缝）；
  原生同无线。
- 定案：**无图态（空 / 加载 / 失败 / 骨架）恒显分割线；成图态两端
  同无**。依据：任务口径「成图态以 Web 现行行为为准、Web 无线则
  同无、不自创」+ 成图后图边本身即分界、线压图内容属自创。
- 构造性成立：原生线只存在于无图分支（图文卡占位支 overlay / 图文
  行 `loader.image == nil` 条件 overlay / ItemImageView 占位支 +
  bottomSeam / 骨架恒占位面），成图支不达 ⇒ 无线为构造事实；Web 以
  `:not(:has(> img.blk-media[src]))` 判无图态，成图 img 带 src 命中
  排除 ⇒ 同判。

## 四、落点

原生（MomentApp.swift，几何/接缝口径一字未动、线以 overlay 绘、
不入布局占位）：

- 图文卡 imageArea 占位 Rectangle 加 `.overlay(alignment: .bottom)`
  发丝横线（占位底缘 = 既有接缝裁切点、与文交界直角边）。
- 图文行 rowImageFace 加 `.overlay(alignment: .trailing)` 发丝竖线
  （图半右缘 = 接缝裁切点；`loader.image == nil` 才绘）。
- ItemImageView 新增 `bottomSeam: Bool = false` 声明参数（与
  glassFace / anchorScope 同式：面族由调用点声明、本视图不自判）：
  占位支加底缘 overlay、仅声明面绘线；CardBlockView readyCard 封面
  调用点传 `bottomSeam: true`（全仓 opt-in 恰一处，DV90 锁）。
- 音乐骨架封面 CornerRect 加底缘 overlay 发丝线。

Web（styles/editor.css）：

- `.itc-img-wrap:not(:has(> img.blk-media[src]))` →
  `box-shadow: inset 0 -1px var(--border-color)`；
  `.itr-img:not(:has(> img.blk-media[src]))` →
  `box-shadow: inset -1px 0 var(--border-color)`；
  `.link-card-skeleton-cover` 规则内加同一 inset 底缘阴影。
- 选型：以 inset 阴影绘而不用 border——border 会给内容驱动高的
  wrap 增 0.5px 且随成图/无图态跳变，违「不改布局占位」；阴影零
  布局占位、画在接缝裁切点内缘，与原生 overlay 同义。

## 五、断言与负对照

- verify_ios 新增 **[90] DV90**：DV90-1 图文卡横线 + 图文行竖线
  （ImgTextBlockView 内 borderSoft 恰 2、bottom/trailing overlay
  在位、无图条件在位）；DV90-2 ItemImageView bottomSeam 声明恰一
  + 占位支线恰一；DV90-3 CardBlockView opt-in 恰一 + 骨架线在位
  （borderSoft 恰 4）+ 全仓 `bottomSeam: true` 恰一（纯图区/首页
  误 opt-in 即红）。ALL PASS 清单补 [90]。
- **SK89-5 随改判**：CardBlockView `.fill(T.borderSoft)` 计数 3 → 4
  （三条骨架字形线 + 骨架封面接缝线），改判沿革注记已写入
  verify_ios.sh SK89-5 段内；SK89 全组保绿。
- verify_rustweb 新增 **§34**：三条规则 selector + 阴影值逐字锁。
- **负对照实跑**（突变副本手法）：① 摘图文卡横线 overlay →
  DV90-1 恰红一条；② 摘 bottomSeam 声明 → DV90-2 恰红一条；
  ③ 摘 Web 图文行竖线规则 → §34 恰红一条；还原后正面对照全 OK。
- 本机对账：verify_ios **784 ✓ / 7 ✗**（基线 783 / 7，增量恰
  DV90 一条；红集逐字同基线 = 产物缺失 5 + B16-24 既有连接器
  清单漂移 1 + SG49-4 产物类 1）；verify_rustweb **172 ✓ / 14 ✗**
  （基线 171 / 14，增量恰 §34；红集 = dist 缺失类逐字同）；
  [73] 棘轮 CNT 406 / PRES 1408 / FLOOR 34 零增量。
- Swift 真编译本机无工具链（既定分工），归 0.9.73 tree smoke；
  本批 Swift 改动均为既有 idiom 同构（overlay + 条件内容、参数
  增置、调用点加参）。

## 六、装机格

- plan_selftest_coverage.md 新增 **EDT-68**（复合卡接缝线目检）：
  与 EDT-67 骨架采样同窗——图文卡/图文行空态看线、链接/音乐卡
  封面占位态看线、加图后复看无线，深浅两态。真机终判归 0.9.73
  装机格，本机不冒充像素结论（线在位由 DV90/§34 构建期锁）。

## 七、留账

- 首页两面判外（见 §二）：翻判 = 两调用点各加一参，待用户一词。
- Web ready 链接卡封面判外（见 §二）：若用户要求 Web 链接卡加载
  中亦显线，须另立口径（JS 状态钩或恒线），不在本批。
- 编号 [90] / §34 为本线在 159038d 树内顺号；0.9.73 组版若与同
  批线撞号，按 0.9.72 先例（[87] 三组顺号）改号。
- EDT-68 真机终判未跑（随 0.9.73 装机）。
