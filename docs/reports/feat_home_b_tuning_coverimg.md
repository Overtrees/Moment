# 首页线 B 调优三项 + 封面 CoverImg 同形异步根治（feat/home-b-tuning-coverimg，2026-11-29）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 拍板「做」：批 6 登记的线 B 调优候选三项
（fix_audit_batch6_home.md §5，出 audit_detail_home.md:141
系统性小差）由只登记转落码；首页封面 CoverImg 同形异步
（fix_image_card_skeleton_flash.md 留账 3）同线根治。基线
本地 main d4447e7（0.9.72 合并树）。只落码 + 自检，不出
包不推送，随下一批。

## 一、线 B 三项：取值依据与逐项落点

登记原文只有差值对（Web 值 vs 原生值），无独立提案值；
按派单口径以 Web 源码（rust/apps/web/styles/base.css）
为规格源逐面提取真值后落码。

### 1. 字重：650 定案（登记「五处」经源码核为四处）

Web 真值逐面核（base.css）：

| 面 | Web 选择器 | 字重 | 原生落点 |
|---|---|---|---|
| 窄屏文本卡标题 | `.item-title`（:166） | **650** | titleRow（与图文卡共用） |
| 窄屏图文卡标题 | `.img-text .t`（:196） | **650** | titleRow 同上 |
| 方卡标题 | `.container .item-title`（宽屏段只改版式、字重继承 :166） | **650** | squareTextCard |
| 图文方卡标题 | `.container .img-text .t`（:531 区，字号改 13、字重继承 :196） | **650** | squareImageCard |
| 天气温度 | `.weather-temp`（:189） | **650** | newCardRow 天气块 |
| 新建卡标题 | `.item-title.new-card-title`（:179-182） | **600** | **不动**（原生 semibold 本已同值） |

登记 §5 把新建卡计入「650 五处」与 Web 源码不符——
`.new-card-title` 是对 `.item-title` 的 600 覆写。本批
按源码改判为四处 650、新建卡恒 600 不动，登记沿革在
此。网格新建方卡标题（newCardSquare）同为新建卡面、
恒 semibold 不动；组头（Web 600）、空态标题（600）、
撤销钮（600）同理不在列。

落点（单点，不散写）：`FontFactory`（MomentFontFactory
.swift）新增两件——

- `weight650`：CSS 650 字重单点定义。
  `UIFont.Weight` 命名档止于 600=semibold（rawValue
  0.30）与 700=bold（0.40）；650 按两档中点 0.35 以
  rawValue 构造。SF 系统字体为可变字重、轴上连续可
  达，此为真 650 而非近似档（与编辑器层「650 无字
  阶、semibold 近似」的旧系统性定案分工：那是
  UIFont 具名档时代的口径；本批起首页标题族经工厂
  拿到真值，编辑器面未在本线面内、不动）。
- `font(size:weight:)`：SwiftUI Font 单点——入参
  size 由调用点 @ScaledMetric 喂点（与 .system
  (size:) 同账），UIFont 构造仍经 baseFont 全应用
  单点（DT46-1 构造点计数不变），经 CTFont 桥入
  SwiftUI Font。

四消费面改 `.font(FontFactory.font(size:…, weight:
FontFactory.weight650))`：titleRow（size × titleFont
Scale）、squareTextCard（f16）、squareImageCard
（f13）、天气温度（f16）。before：四面恒 .semibold
（600）；after：四面真 650。

### 2. chip 文字色：已落（前批 B2），本批改判为恒锁

现行代码核实：三面 chip 文字已全走
`T.glassLabelAccent`（#005BBB/#72B7FF，Web
--glass-label-accent）——行卡 titleRow、方卡
squareTags（文本/图文共用），注释均记「B2 登记项」
（审计二轮已落：accent 蓝字 + glassControl 底边、
高度口径同批收口）。批 6 §5 登记写于其前、已过时。
本批无代码改动，只把该状态升为恒锁：HB91-2 断言
`T.glassLabelAccent` 消费 ≥3 且随组常跑，灰字回潮
（改回 T.textSecondary）即红。

### 3. 搜索图标 +3：专用喂点

Web 真值：触发态 SVG 20（main.rs SearchCapsule）、
展开态 SVG 18（main.rs:190 区）；原生此前借文字喂
点 f17/f15 恒小 3。落点：ListView 新增两枚专用
@ScaledMetric——`searchIconOut = 20`（relativeTo
.body，与触发文字同曲线）、`searchIconIn = 18`
（relativeTo .subheadline，与展开字段文字同曲线）；
两图标消费改指新喂点，f15/f17 本体与文字面不动。
before：17/15；after：20/18（字号数值与 Web SVG
盒同值；SF 字形内边距使字形本体略小于盒，与既有
SF/SVG 口径差同族，登记的 +3 数值对齐即本批口径）。

## 二、CoverImg 同形异步：定性与根治

### 定性（分级）

- **proven（Web 为病灶面）**：Web `CoverImg`
  （list.rs）与编辑器 `BlobMedia` 同形（挂载异步取
  字节出图），但自立管线：信号恒空起步、每次挂载
  自行回 IDB 取字节、新铸 Blob URL、从不咨询也不
  回填 `MEDIA_URL_CACHE`。后果：同一 fid 即使刚在
  编辑器内经 BlobMedia 解析过，列表每次呈现封面仍
  必先出 `.img-cover` 空占位 div、图随后替换入
  ——首帧异步与编辑器图面（已由骨架闪线根治）不
  同步。骨架闪线留账 3 登记的「URL 生产口径不同」
  即此：封面走 manifest typed 直建 URL + 5×300ms
  重试，与 BlobMedia 的（fid, gen）缓存管线不是
  同一条。
- **proven（原生无此病）**：原生封面两调用点
  （squareImageCard / 窄屏图文行）均经
  ItemImageView → ImageLoader，与编辑器图面同一
  加载状态机：load() 内同步探查 MediaDecode
  （viaCache 直达、骨架零可见帧）、同 gate/代际
  守卫、同 publish/deliver 汇合点；占位面经
  glassFace 走 GlassCompositeFace、与首页卡面同
  一合成（SK89 已收口）。0.9.72 桥验收遗留线加的
  anchorScope "cover" 只分注册面地标域、不分管
  线。原生侧本批零改动，结论登记备查。
- **inferred**：Web 封面冷载（代际内首载）仍先占
  位后图——属真未就绪、与 BlobMedia 冷路同式，
  非本病；本病只治「已解析仍闪」。

### 根治落点（Web，list.rs CoverImg 并入单点管线）

不在封面消费方打补丁：CoverImg 本体改接
BlobMedia 同一管线（blocks.rs 的 MEDIA_URL_CACHE
单点，cached_media/record_media 升 pub(crate) 供
两消费点共用，缓存注释登记消费点恰二）：

1. 信号以 `cached_media(fid, gen)` 同步种子初值
   ——代际内已解析 fid 首帧即带 src 的 img；
2. effect 改 fid 反应式（use_reactive，与
   BlobMedia 同式）：先探共享缓存、命中即落定
   返回；未命中才取字节；重试间隙复探（他面先
   解析同 fid 时提前落定）；
3. 成功后 `record_media` 回填——封面与块内图互
   为预热（列表看过封面、进篇图块直达，反之亦然）；
4. 代际守卫 load_serial 与 BlobMedia 同义：换
   fid（删首图顺位/拖序换封面）晚到旧结果不覆
   新封面（此前 effect 无 fid 反应、组件复用时封
   面可留陈旧图，同批收口）。

D-21 取图语义逐项保留、只换管线：manifest type
明确非图即停的闸门、按登记 type typed 建 URL
（未登记无类型嗅探）、type 为图而字节未到时
5 次 × 300ms 重试、两侧皆无即停渲染空封面——
四项均在 §36 锁内。行为等价面：Url 形封面
（MemoRow 直出 img 支）未动；封面派生
cover_source 未动；.img-cover 几何与供色
（--glass-content-bg，§33）未动。

## 三、断言账（锁机制 + 负对照，全实跑）

- **verify_ios 新组 [91] HB91**（尾部追加、ALL
  PASS 清单扩 [91]）：weight650 定义恰一 +
  rawValue 0.35 + 工厂 Font 单点经 baseFont +
  消费恰四处；chip glassLabelAccent 消费 ≥3 恒
  锁；searchIconIn/Out 定义恰一/消费恰一 + 胶囊
  段内借 f15/f17 零残留。
  负对照实跑恰红：① titleRow 字重突变回
  .semibold → 「weight650 consumers != 4」恰红；
  ② 展开图标突变回借 f15 → 「searchIconIn
  consumer != 1; expanded search icon still
  borrows f15」恰红。还原后复绿。
- **verify_rustweb 新节 §36**（封面并入管线锁）：
  CoverImg 段内同步种子/探查先于取字节/成功回
  填/fid 反应式 + 恒空起步零残留 + D-21 四项语
  义在位。
  负对照实跑恰红：③ 种子突变回恒空信号 →
  「信号仍恒空起步 + 未以共享缓存同步种子」恰
  红；④ 摘 record_media 回填 → 「成功回填共享
  缓存缺失」恰红。还原后复绿。
- **行为探针**：tests/probe_img_firstframe.mjs 增
  ④⑤——观察窗（回列 + 重进）内 div.img-cover 空
  占位插入计数（coverPlaceholder）与 img.img-
  cover 带 src 插入计数（coverImg）：④ 空占位
  零插入、⑤ 封面 img 带 src ≥1。旧构建下 ④ 必
  红（基线形态：先插 div 后替换 img）。探针本机
  无 dist 未实跑（本机不构建 dist 的既有分工），
  随下批 tree 全量回归带跑；构建期由 §36 锁住
  管线形态。
- **自检矩阵登记**：HOM-24 新行（线 B 三项 + 封
  面同管线：构建期已锁、装机目检格）；HOM-07
  行补封面管线两端同点注；EDT-62 行补 Web 探
  针 ④⑤ 注。

## 四、自检对账（本机）

- verify_ios：基线 784 ✓ / 6 ✗（产物缺失类）→
  改后 785 ✓ / 6 ✗ 预期，实测 784 ✓ / 7 ✗——
  HB91 新绿 +1 的同时 B16-24 一格转红：该格读
  仓外连接器 custom.moment-bridge/bin/client.py
  （四方对账），其文件于本线自检期间（01:14
  UTC）被并行 M3c 线改动（M3c 增补 ops 工具
  段），B16-24 读到在途状态报 connector!=app。
  本线 diff 不含 B16-24 任一读面（BPROTO/
  BTOOLS/RELAY/连接器），基线跑时该格为绿——
  属并行线在途产物、非本线回归，归 M3c 线收口
  时自清。棘轮 CNT 406 / PRES 1408 / FLOOR 34
  零增量。
- verify_rustweb：基线 171 ✓ / 14 ✗（dist 缺失
  类）→ 改后 172 ✓ / 14 ✗，增量恰 §36 一条，红
  集逐字一致。
- cargo check -p moment-web：通过（23 warnings
  全为存量）。
- Swift 编译级验证：本机无 swiftc，按既定分工归
  tree 冒烟；本批 Swift 改动均为既有 idiom 同构
  （@ScaledMetric 增枚、.font 消费点换工厂入口、
  工厂内 CTFont 桥为 SwiftUI Font 系统入口）。

## 五、装机格（随下一批）

1. 首页标题族字重观感：行卡/方卡/图文方卡标题
   与天气温度较 0.9.72 更粗一档（650 vs 600）、
   新建卡标题不变——同屏对照判读。
2. 搜索胶囊两态图标大小与 Web 口径对照。
3. 回列封面直达：编辑器内看过图后回首页，封面
   无空占位闪（与 EDT-62 重进格同窗抽判）；
   Web 侧同格走 probe_img_firstframe ④⑤（tree
   全量回归）。

## 六、留账

1. B16-24 在途红（并行 M3c 线连接器改动）——见
   §四，非本线面，M3c 收口时应自清；若其清单变
   更落定（app toolNames 增 ops 四件 + rescue 两
   件），B16-24 的哈希外部锚须由该线按运行时实
   读改判。
2. 编辑器层字重 650 仍为 semibold 近似（audit_
   detail_editor_layers 系统性定案）——本线只落
   首页标题族；工厂 weight650 已在位，他面若要
   跟进可直接消费，须另线逐面核 Web 真值后落。
3. Web 探针 ④⑤ 待 tree 实跑（本机无 dist）。
