# 图文卡满宽 + 图区收口（fix_imgtextcard_fill_corners，2026-11-28）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 18:33 真机实报（0.9.68，截图 FBE39C89）：图文卡（imgTextCard）两缺陷——
① 卡体没铺满栏宽（实测约 78%，右侧露一条页面底色空带）；② 骨架/占位态的
图片占位区底部仍是圆角，而同卡成图态接缝是直角。本批两缺陷同批根治：
卡宽收口满栏单点、图区三态收口容器单点。分支 fix/imgtextcard-fill-corners，
基线 main 9ab0f2b。

## 一、缺陷一：卡宽没铺满

### 量测（proven，像素 + 布局算术双证）

- 截图 FBE39C89 像素量：块框宽 ≈1092px、卡体宽 ≈842px，比值 ≈77%（用户
  口径约 78%）；同屏下方画廊两瓦已按新几何（对半分 + 中缝 4）铺满，独
  图文卡缩宽。
- 源码量法：成图分支旧形为 `Color.clear.aspectRatio(图比例, .fit)
  .frame(maxHeight: 468)`。frame(maxHeight:) 把 468 作为高提议喂回子
  视图（此点由截图反证：若只是结果钳高、宽应保持全宽），fit 在
  （栏宽, 468）内取最大同比例尺寸——竖图（宽/高 < 栏宽/468）时高先
  撞钳、宽被反算为 468×比例 < 栏宽；VStack 宽随最宽子视图（图区）
  走、文案行宽更小，整卡随之缩宽。横图/方图自然高 ≤468 时 fit 恒
  全宽——与「只有竖图卡缩」现象一致。本图比例 ≈0.60 → 468×0.60 ≈
  281pt / 栏宽 ≈362pt ≈ 78%，与像素量逐值吻合。

### Web 对账（proven，editor.css:37-45）

`.img-text-card` 块级 `max-width:100%`（随列满宽）；`.itc-img-wrap
{ width:100%; max-height:468px; overflow:hidden }`；`img { width:100%;
height:auto; max-height:468px; object-fit:cover }`——宽恒 100%、高 =
全宽自然高钳 468、钳后 cover 居中裁切。原生旧形与之差在「高钳反算
缩宽」，Web 无此形态。

### 根治（卡几何单点）

- 卡 VStack 加 `.frame(maxWidth: .infinity, alignment: .leading)`：
  卡宽恒 = 栏内容宽，与分支/图比例无关（双栏时为该栏栏宽、横屏同
  理——量法前提是「父提议宽 = 栏内容宽」，由 BlockRow 行盒全宽保
  证，GA77 批已立）。
- 图区改容器单点（见第二节）：高 = min(实测卡宽 × 图高/图宽, 468)，
  成图 AnimImageView scaleAspectFill 满幅 cover——与 Web 逐项同值。
  卡宽实测走图区背景 GeometryReader → ImgTextUI.areaW 量测通道
  （容器宽由 maxWidth 恒定、与高无关，量测只喂高派生不成环；与
  BlockRow faceW / exportPanelH 同纪律）。图经异步加载抵达时量测
  恒已先行；「首帧图已在手、宽未量得」的兜底路返回不钳高（全宽自
  然高、与量得后同宽，钳晚一帧生效）。

## 二、缺陷二：占位态接缝底角圆

### 量测（proven，像素拟合，两代构建复现）

- 证据图 E0EB4713（空态「点击添加图片」占位面）像素拟合：占位面
  顶角半径 ≈22pt（= cardS、合源码）、卡外底角 ≈22pt（合
  contentCard），**唯占位面底角（与文案区接缝）后退曲线拟合
  ≈13–17pt**（本批以 247 灰阶行扫复拟合 ≈13–15pt；fix_lift_
  spacing.md 截图三拟合 15–17pt）。新图 FBE39C89 同法量成图接
  缝：底角为完美直角（像素级台阶）。
- 沿革：0.9.52 起源码无圆角 → 真机呈圆（机理未定案）；4fee6ff 批
  给三态子面各加显式 CornerRect 按位裁切 → 0.9.67/0.9.68 真机仍
  呈圆（本节量测即 0.9.67 构建）。**显式裁切一代未动此症**
  （proven）。

### 全卡型接缝普查（源码逐面 + 设备证据分级）

| 面 | 出面方式 | 接缝角处置 | 判级 |
|---|---|---|---|
| 图文卡 成图 | Color.clear + AnimImageView overlay（前景）+ clip | CornerRect(tl,tr) | 设备 proven 直角（FBE39C89 像素） |
| 图文卡 加载 | CornerRect(tl,tr) 形填充（前景） | 形自身 | 源码合规、设备未单独隔离 |
| 图文卡 空态 | **Text + .background(fillSubtle)（背景层）+ clip** | CornerRect(tl,tr) | **设备 proven 圆（≈13–17pt）** |
| 混排卡 成图/加载/空态 | UIView / 形填充 / ZStack(Rectangle+图标)（全前景）+ clip | CornerRect(tl,bl) | 源码合规 |
| 音乐骨架封面 | CornerRect(tl,tr cardL) 形填充（前景） | 形自身 | 源码合规 |
| 链接/音乐 ready 封面 | ItemImageView（前景）+ clip | CornerRect(tl,tr cardL) | 源码合规 |
| gallery 瓦 | 瓦内容（前景）+ tileCorners 逐位 + 格网 clip | 按位派生 | 设备 proven 正常（FBE39C89 瓦面满幅、角位无异常） |
| 首页方卡图区 | 图（前景）+ clip | CornerRect(tl,tr grid) | 源码合规 |
| 单图/视频块 | 独立块、无接缝 | 全角圆角为设计口径 | 不适用 |

全普查内**唯一以 .background 层出面**的接缝子面就是图文卡空态，
且是唯一被设备证伪的一面。

### 机理（inferred）

差异点收敛于出面方式：背景层（.background）出面 + clipShape 的栅
格化交互（本工具链 SwiftUI）使该面底角不按裁切形走——此即
fix_lift_spacing.md 当年登记的首位候选。成图面同式裁切而设备直
角（前景出面），为该推断的对照面。机理未在渲染层直证，判
inferred；现象与「换出面方式后应愈」的处置不依赖机理坐实，终判
归装机复拍格（见第四节）。

### 根治（图区容器单点，ImgTextBlockView.imageArea）

三态收口一个容器，分支角值全部退役：

- 容器：宽 maxWidth .infinity、高 imageAreaHeight 派生（成图
  min(卡宽/比例, 468)、占位恒 160 = Web .itc-placeholder）、
  **接缝裁切只此一处** CornerRect(tl: cardS, tr: cardS)。
- 三态内容一律前景层平铺：成图 AnimImageView fill；加载
  Rectangle 填充；空态 Rectangle 填充 + 文案居中（ZStack）——
  空态不再走 .background 出面，被证伪的出面方式构造性退役。
- 行为等价清单：点按门逐项等价（成图/空态可点、tapImageArea 内
  分流；加载态旧无手势、容器手势以同条件门闭）；失败态旧与加
  载同面（灰 160 无文案），新同；GIF 承载不变；文案行与卡面
  （contentCard cardS）不变；混排分支整段不动。

## 三、断言与负对照

verify_ios.sh：

- 新增 **[79] IT79**（ImgTextBlockView 段普查）：满宽帧恰一处 /
  图区容器定义恰一处 / 卡宽量测双写点在位 / 容器段 CornerRect
  恰 1 且为 clipShape / 卡分支 aspectRatio 零残留 / .background
  (T.fillSubtle) 全段零残留 / 高派生 min(·,468) 与占位 160 在位。
- **GA77-4 改判**：图文卡角位多重集 tl+tr ×3→×1（混排 ×3、余面
  不变），期望与注释同步改判归因（逐点位保护由 GA77-4 与 IT79
  双持、不降）。
- **S23-4 改判**：段内 CornerRect 下限 6→4（同行改字、棘轮分类
  不变）。
- **R31-5 改判**：全文件 CornerRect 调用计数 10→8（卡图区 3→1、
  余 7 处不变），同行改字。
- 棘轮 [73] PD73-1 实测 CNT 406 / PRES 1408 / FLOOR 34 与改前
  逐值一致、零增量。

负对照（变异 → 恰红 → 还原逐字节一致）：

- NC1 摘卡 maxWidth 帧 → IT79 红（card maxWidth frame != 1）。
- NC2 容器裁切改 RoundedRectangle 全角 → IT79 红（CornerRect
  0 + clip missing）且 GA77-4 多重集漂移红。
- NC3 段内回加 .background(T.fillSubtle) → IT79 红（residue）。
- NC4 高钳 468→400 → IT79 红（formula missing）。
- NC5 S23-4 以旧下限 6 对现行计数 4 求值 → 红（改判下限承重）。
- NC6 R31-5 以旧计数 10 对改后源码跑真 verify → 实际触发红
  （改判前一轮 verify 实录），改判 8 后绿。

本机 verify：改前 755 ✓ / 改后 **756 ✓**（+IT79），红集逐字一
致（6 项均为本机无构建产物的既存产物红，tree 构建自解）。Swift
编译级自检按分工归 tree 冒烟（组版时随版跑）。

## 沿革：高度口径合规核查（2026-11-28 18:50 用户补定）

用户补定：图片容器的高度限制按原有，本批主要解决没铺满。对
0c6f7bf 的图区高度规则与「原有」（Web editor.css 口径 + 改前
原生）逐项核查如下。

### 核查 1：高度上限仍为 468（proven）

Web 原文（styles/editor.css:38/44）：`.itc-img-wrap { width:
100%; max-height:468px; overflow:hidden }`、`img { width:100%;
height:auto; max-height:468px; object-fit:cover }`——上限 468
两处同值。改前原生同为 468 高钳。本批改判后上限仍 468
（HeightCappedLayout cap），未抬高/降低/取消；占位高 160
（Web .itc-placeholder height:160px）亦未动。

### 核查 2：全宽高度派生逐值对账（W = 栏宽，r = 图高/图宽）

| 情形 | Web 原口径 | 改前原生 | 本批（改判后） |
|---|---|---|---|
| 横/方/矮图（W·r ≤ 468） | 高 W·r、满宽、全图可见 | 高 W·r、满宽、全图可见 | 同 Web |
| 竖/长图（W·r > 468） | 高 468、满宽、cover 居中裁切 | 高 468、宽缩为 468/r、全图可见不裁 | 同 Web |
| 极端长图（r → 大） | 高 468、满宽、cover 居中裁切 | 高 468、宽极窄、全图可见 | 同 Web |

唯一呈现差异在竖/长图一行：改前原生「全图可见」无 Web 出处
（CSS height:auto + max-height + object-fit:cover 的语义恒为
满宽钳高居中裁），属改前原生对 Web 的偏离；本批与 Web 逐值
一致，该差异按出处保留。满宽问题本身只动宽度，不动高度口径。

### 核查 3：首帧兜底特例——已消（改判）

初版派生依赖背景 GeometryReader 回写卡宽（量测通道），首帧
图已在手而宽未量得时返回 nil 不钳高（钳晚一帧）。可达性分
级：新视图首帧 proven 不可达（ImageLoader.image 只经异步
publish 赋值、reload 先置 nil，量测回写恒先于任何 publish
落定）；行↔卡类型翻转到已载图视图时 inferred 可达一帧。
该兜底无 Web 出处（CSS 无未钳态），按补定改判消除：

- 高度改 HeightCappedLayout 同步派生：子视图以提议宽量自然
  高，容器高 = min(自然高, 468)，子视图按自然高垂直居中置
  入、超出由容器 clipShape 裁去（cover 居中与 CSS 同义）；
  布局当场以容器宽出高，首帧即钳、无一帧过渡。
- 量测通道（ImgTextUI 卡宽回写 @Published + 图区背景
  GeometryReader 双写点）与 imageAreaHeight 派生函数整段退
  役，grep 零残留；满宽帧与接缝收口逐字未动。
- IT79 同步改判：量测双写点在位 → 通道零残留；高公式锁改
  「HeightCappedLayout(cap: 468) 调用 + min(nat.height,
  cap) 钳式 + 占位 .frame(height: 160)」。
- 负对照（提取 IT79 python 对变异副本实跑）：调用点钳
  468→400 恰红（layout call missing）、钳式 468 语义改 400
  恰红（formula missing）、量测通道标识复活恰红（channel
  residue）；基线绿、工作区源码未被变异触碰。

## 四、装机验收格（0.9.69 桥自办 + 用户目检）

1. 竖图图文卡：卡宽 == 栏内容宽（左右缘与同篇文本块共线）、图
   高 = min(栏宽/比例, 468)、钳高时 cover 居中裁切。
2. 横图图文卡：卡满宽、高 = 栏宽/比例（不钳）。
3. 空态卡：占位面底角与成图同位对比——接缝直角、无露白缺口
   （本批终判格）；加载态同格。
4. 双栏（iPad/宽屏）一格：卡宽 == 所在栏栏宽；横屏一格同判。
5. 回归子集：混排卡（左接缝）、音乐骨架、画廊瓦角位不回退。
