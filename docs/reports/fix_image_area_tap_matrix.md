# 图区点按矩阵根治（fix_image_area_tap_matrix）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 main 8e96946（0.9.70）；分支 fix/image-area-tap-matrix。
只落码 + 本机自检，不出包不推送，随下一批组版。

## 一、起因与复发模式

用户 2026-11-28 在 0.9.70 装机实报：图文行（imageTextRow）无图
占位点按无反应、选不了图；并明确要求治「这类问题」而非只修这一处。

此类已至少两度复发：

1. 图块换 AnimImageView 承载后图面点按恒不达（承载被动、无命中
   体、链上无 contentShape；d272e80 引入，fix_image_tap_
   regression 收口——在承载链上补回 contentShape、路由收口
   presentImagePage 单点）。
2. 本次图文行空占位（见 §二定点）。

共同模式：**图区按状态分支各自手搓**——有图/加载/空占位/失败各
一份视图，命中形与点按处理只挂在部分分支上；任何承载或结构变更
都能静默打死一格，且无断言发觉（挂手势的分支一直活着，死的分支
不报错）。本线目标 = 消灭这个模式：命中与分流收口单点，分支只
供内容；再以结构锁 + 场景双持防复发。不接受「只给占位分支补一
个 onTapGesture」的补丁形态。

## 二、复现与定点（用户实报格）

图文行行形态（ImgTextBlockView else 分支）三个子分支中，只有
「成图」分支挂 `.contentShape(Rectangle()) + .onTapGesture
{ tapImageArea() }`；加载占位（CornerRect fill T.pressBg）与空
占位（ZStack：Rectangle fillSubtle + photo 图标）**均无手势**。

点按落点链：占位面无手势 → 落到祖先 EditorView contentArea 的
容器级 `.onTapGesture`（编辑态点任意处 exitCardEdit）。故编辑态
点占位只退出卡编辑态、不出选图器——用户感知「没反应、选不了
图」。死层定性：**分支无处理**（第一层）→ 被容器退出手势消费
（第二层表象）。不是命中形缺失（占位面本身是 Shape fill、可命
中，只是无消费者），不是手势仲裁吞噬（§三仲裁复核）。

## 三、普查矩阵（原生，代码级逐格实证）

分流语义（既有、逐项保持）：编辑态 → 选/换图器；常态 + 有源 →
图片页；常态 + 无源 → 图块开选图器、图文/画廊空瓦惰性（设计内
口径）。记号：✓ 活 / ✗ 死 / ◐ 部分死 / — 不呈现或设计内惰性且
入口在位。

| 面 | 状态 | 常态 | 卡编辑态 |
|---|---|---|---|
| 单图块 | 空 | ✓ 选图器（玻璃面可命中、行级手势） | ✓ 选图器 |
| 单图块 | 成图 | ✓ 图片页（承载链 contentShape） | ✓ 换图 |
| 单图块 | 加载 | ✗ ProgressView 无命中体、行级手势落空 | ✗ |
| 单图块 | 失败 | ◐ 仅图标+文案字形条可命中（HStack 无满幅命中形） | ◐ 同左 |
| 画廊瓦 | 成图 | ✗ 瓦链无 contentShape、承载 ItemImageView 被动（与前科同构） | ✗ 应达换图 |
| 画廊瓦 | 加载/失败 | ✓ Rectangle 占位可命中、瓦手势达 | ✓ |
| 画廊空瓦 | 空（整卡） | — 入口在位、门闭（设计内惰性） | ✓ 加图 |
| 画廊操作条 | —（仅编辑态呈现） | — | ✓ 加图 |
| 图文卡图区 | 空 | — 入口在位、分流无动作 | ✓ 选图器 |
| 图文卡图区 | 成图 | ✓ 图片页 | ✓ 换图 |
| 图文卡图区 | 加载 | ✗ 本地门挡死（见下） | ✗ 应达换图 |
| 图文卡图区 | 失败 | ✗ 本地门挡死（常态有源本应进图片页） | ✗ 应达重选 |
| 图文行图区 | 空 | — 入口缺失（落容器退出 tap / 无） | ✗✗ **用户实报格** |
| 图文行图区 | 成图 | ✓ 图片页 | ✓ 换图 |
| 图文行图区 | 加载 | ✗ 分支无手势 | ✗ |
| 图文行图区 | 失败 | ✗ 与加载同分支、无手势 | ✗ |
| 附件单图面 | 全部 | ✓ 图片页（contentShape 已在位） | — 附件不入 editCardTypes |
| 附件图片文件行 | 全部 | ✓ 图片页（非图区面、不在改造面） | — 同上 |

死格合计 13（✗ 11 + ◐ 2），死因分三层：

- **分支无处理**：图文行 空/加载/失败（手势只挂成图分支）。
- **分流门控拦截**：图文卡 加载/失败——imageArea 收口容器时留了
  一道本地门（成图/空态才调分流），守恒自更早的三分支无手势形
  态，使两态点按恒不达；且常态失败图与图块「有源进图片页」口径
  分叉。
- **命中形缺失**：画廊瓦成图（承载被动 + 瓦链无 contentShape，
  与 fix_image_tap_regression 真机 proven 的图块回归同构——本
  格定性为 pattern-proven、待装机终判）；图块加载（ProgressView
  无命中体）/失败（面宽随字形收缩、命中域只剩字形条）。

**仲裁复核**：DragPressEngine（MomentDrag.swift）为滚动视图级
单枚长按（480ms/10px、cancelsTouchesInView=false、对全部识别
器并行放行）——构造上不吞普通点按；卡菜单骑长按拾起、无 tap
消费者。死因不在仲裁层，仲裁零改动。容器退出 tap 只是死格点按
的接收方（编辑态），非吞噬方。

## 四、根治落点与等价性账

新文件 **MomentImageFace.swift**（按作用独立成文件，不塞上帝
文件），两件单点：

1. **命中**：`ImageFaceHit` 修饰器 + `View.imageFaceHit(_:onTap:)`。
   面根单点声明 contentShape + 唯一 onTapGesture，形状取各面自
   身裁形（Rectangle / CornerRect 按位 / RoundedRectangle，皆既
   有先例）。四态内容只作前景入同一容器，永不自带手势；承载永
   不承担命中。
2. **分流**：`ImageFaceRoute.resolve(cardEditing:hasSource:
   emptyOpensPicker:)` 纯函数单点判三谓词；`extension
   EditorModel` 六入口（tapImageBlockFace / tapImgTextFace /
   tapGalleryTileFace / tapGalleryEmptyFace / tapGalleryAddFace
   / tapAttachmentFace）只把 route 映射到本面呈现动作。每次点
   按经 logFaceTap 写一行 Diag（`IMG face tap <面> route=<路>
   edit=<0/1> block=<id>`）——「点按无反应」类实报自此有轨迹
   可查到达层。

各面改造（MomentApp.swift，muse.edit 外科）：

- **单图块**：ImageBlockView 加 editor 入参（唯一调用点
  BlockRow 传）；面根 Group 挂 imageFaceHit(Rectangle)，声明序
  与旧成图链同机制——命中形先于居中帧声明，成图态命中域 = 图
  幅本身（旧 contentShape 声明位逐项等价）；失败分支补
  `.frame(maxWidth: .infinity, alignment: .leading)`（内容保
  持左对齐、面宽恒满行）；行级 onTapGesture 与承载链
  contentShape 双处接线退役。
- **图文行**：图半抽成单一容器 `rowImageFace`——四态入同一
  ZStack + CornerRect(tl,bl) 裁 + frame(半幅 × 整高) + 面根修
  饰器；视觉逐项保持（成图 fill、加载/失败 pressBg、空
  fillSubtle + photo 图标）。
- **图文卡**：imageArea 换修饰器 + tapImgTextFace，本地门与本
  地 tapImageArea/openImagePage 一并退役（零残留）。
- **画廊**：瓦根、空瓦、操作条各挂修饰器并删本地手势（删项角
  标 overlay 手势保留、序不变）；瓦命中形 = tileCorners 本形。
- **附件单图面**：换修饰器 + tapAttachmentFace（恒图片页）；
  文件行不动。
- **驱动同体**：editor.blockRow 注册面加四动作（tapFace 按块型
  分发图块/图文/附件、tapTile、tapEmptyTile、tapAddBar），与手
  指同调上述入口（UITest 单一来源规则）。
- **构建接线**：build-app2.sh 全 35 遍登记 MomentImageFace
  .swift（34 遍次级输入 + 自有 primary 遍 imageface.o）+ 链
  接行；DT46 派生普查（输入集 == 目录集 == primary 集）同口
  径自检通过。

**等价性账**：各面既有可达行为逐项不变（分流三谓词与旧各面分
流逐条对照：图块常态空源开选图器、图文常态无源惰性、画廊退化
项无条件开页等皆在 resolve/入口内保持）。新可达格（原死格按
同分流变可达、属修复非行为变更）：图文行 空（编辑态）/加载/
失败 ×2、图文卡 加载/失败 ×2、图块 加载 ×2 与失败命中域补
满、画廊瓦成图 ×2。相位派生（empty/loading/failed/ready 枚
举）未立：命中与分流只依赖编辑态与源有无两谓词、四态共用由结
构锁保证，枚举无独立消费方——不留孤儿代码。

## 五、防复发断言与负对照

- **桥场景 image_area_tap_matrix**（EDT-65）：新夹具
  .tapMatrix（六面 × 空/成图/失败块集，失败 = 从未落库 fid），
  24 腿逐格经 blockRow 动作触发分流入口后轮询可观测锚（图片
  页在席 / 三组选图旗 / 惰性全旗落）；失败格先等图面落
  failed（未渲染记 not_rendered 不断言）。grades 恒守纪律：
  hitDelivery=unknown——本景证分流同体与锚，命中投递归结构锁
  + §六装机格。加载态为时序态、与失败同容器同声明，由结构
  锁覆盖不入景。
- **verify_ios [85] TM85**：① 构件单点（resolve/修饰器/六入
  口/留痕各恰 1；修饰器内 contentShape 与 onTapGesture 全文件
  各恰 1）；② 面根调用恰 7 且按 struct 归属 {图块 1、图文 2、
  画廊 3、附件 1}；③ 零残留（各面段自带 onTapGesture 计数恒
  等非图面存量 {0,1,1,1}、replaceImageBlockId 直赋主文件恒
  0、tapImageArea 恒 0）；④ 场景 24 腿 + 驱动四动作登记；
  ⑤ 构建接线 35 遍 + imageface.o ×2。
- **既有锁改判账**（全为合法迁移、逐条带沿革写入 verify）：
  TP70-1 路由点名集改跨文件（主文件 {定义， 文件行} + 新文件
  四入口各 1）；TP70-2 命中形改锁面根 imageFaceHit；SVG42-3
  入口计数改跨文件求和（合计仍 5、归属由 TP70-1 点名锁）；
  GA77-1 赋值对改锁入口单点；GA77-4 图文行角位 tl+bl ×3→×2
  （四态收口容器、同 imageArea ×3→×1 前例）；S23-4 图文段
  CornerRect 下限 4→3；R31-5 CornerRect 总数 8→7；B25-11 目
  录普查 二十景→二十一景；构建遍数普查五锁 34→35（B16-23 /
  E47-8 / X50-7 / SB-2 / PD71-4 / PD72-3——增 imageface
  primary 遍的同口径变更，IMG55-7 的 ImageLoad==XSel 等式不
  变）。
- **负对照（实跑）**：① 摘修饰器内 contentShape → TM85 恰红
  （`face contentShape x0`），红集 = 基线 6 + TM85 恰 1；② 画
  廊操作条恢复自带 onTapGesture（重复调同一入口）→ TM85 恰
  红（`GalleryBlockView own onTapGesture x2 != 1`，GA77-1 陪
  红因段内入口调用计数 2）；还原后复跑回绿。
- **基线对账**：本 worktree 落码前 verify = 776 ✓ / 6 ✗；落
  码后 778 ✓ / 6 ✗（+2 = TM85 两条），**红集逐字一致**（6 条
  全为产物缺失类：ipa/Assets.car/Splash×2/语言包/SG49-4 样
  本——本机无构建产物，下一批 tree 冒烟出包后自消）；棘轮
  CNT 406 / PRES 1408 / FLOOR 34 零增量（SVG42-3 改判以单行
  求和保持 CNT 中性）。

## 六、装机格（真机终判，归下一版）

逐格手指实点 + Diag「IMG face tap」行判读（矩阵 §7 已登记）：

1. 图文行无图：卡编辑态点左半占位 → 出选图器（用户实报格）；
   常态点 → 无动作（不误退编辑态外语义）。
2. 图文行/图文卡加载中与失败图：编辑态点 → 可重选；常态点失
   败图 → 进图片页。
3. 单图块失败/加载：点字形条外区域同样达分流（命中域满面）。
4. 画廊成图瓦：常态点 → 图片页；编辑态点 → 换该张选图器。
5. 回归抽查：图块成图点图幅外（行内侧带）不误开页（命中域 =
   图幅）；编辑态点他块/空白仍正常退出编辑态；删项角标点按不
   叠触发瓦面。
6. 场景 image_area_tap_matrix 随下一批在 tree/装机首跑 24 腿
   全绿。

## 七、Web 结论与留账

**Web 非同病（代码级实证）**：blocks.rs 中两图文形态的图区容
器类（.itc-img-wrap / .itr-img）在成图（BlobMedia）与占位
（.itc-placeholder / .itr-placeholder）两态外层恒在；editor
.js 按类名分发与状态无关（编辑态点容器 → cardPick set）。Web
的结构恰是原生此前缺的「容器恒带路由、状态在内」——本线原生
收口后两端结构同构。Web 零改动；其真实 tap 抽验走 tree 浏览
器、归父代理后续（本子代理无浏览器面）。

留账：

- 本机无 Swift 工具链：swiftc -parse / 编译未在本机跑，Swift
  语法终验归下一批 tree smoke_ios.sh（构建红先修不发，用户立
  规）；本机侧已以 verify 全量源码锁 + DT46 同口径输入集自检
  代行结构面。
- 场景 image_area_tap_matrix 待下一批装机首跑；命中投递终判
  归 §六装机格（桥证据面纪律）。
- 画廊瓦成图死格定性为 pattern-proven（与图块回归同构），装
  机格第 4 条为其终判点。
