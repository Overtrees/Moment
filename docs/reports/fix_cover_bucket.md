# 首页封面 P2 根治——封面专用小桶 + 独立解码池（fix_cover_bucket）

基线 main ed0a3d9c（0.9.89），分支 fix/cover-bucket，随 0.9.91 车。
缺陷出处：fix_img_skeleton_audit 登记的 P2——首页封面以 2048 桶入与块图
同一 96MB 解码池、无会话驻留；进编辑器浏览大图篇可逐出已解析封面，滚
回首页封面闪占位，差于 Web（Web 封面为小图、常驻廉价）。图片驻留线
只治了编辑器面，本面未冒充达标，本批收口。

封面派生口径不动：封面 = 数据序第一张自有图（MemoItem.coverPair 深
度优先）、渲染时派生不落库、HomeCardDerivations 有界缓存——全链通读
后确认派生面无病，病在解码驻留面。

## §0 清晰度账（桶尺寸定案；口径变更点单列待主线确认）

封面呈现面两处，均为 ItemImageView aspect-fill：

- 列表卡（memoRow）：图区宽 = 屏宽 − 36（行 insets 左 20 右 16），
  高 = 宽 × 9/16。
- 网格方卡（squareImageCard）：图区 = 格宽 ×（格宽 − 文区约 78）；
  格宽由容器 ≤1240、横垫 24、列距 14、列数（≥1280 时 4、否则 3）定，
  最大 388pt。

槽位长边（px）：

| 形态 | 最大槽宽 | 倍率 | 槽 px（宽×高） |
|---|---|---|---|
| 列表 · iPhone 15 Pro（393pt，用户机） | 357pt | @3x | 1071×602 |
| 列表 · iPhone 16 Pro Max（440pt） | 404pt | @3x | 1212×682 |
| 列表 · 窄窗理论上限（767pt 窗） | 731pt | @2x | 1462×822 |
| 网格 · iPhone 横屏 852pt（3 列） | 258.7pt | @3x | 776 |
| 网格 · 容器上限 1240（3 列） | 388pt | @2x | 776 |

aspect-fill 零放大条件：源图宽高比 a（宽/高）、桶 B（解码长边）——横
图需 B ≥ 槽宽 且 B/a ≥ 槽高；竖图需 B·a ≥ 槽宽。据此取
**coverMaxPixel = 1664**（≥ 全部槽位长边，含 1462 理论上限）。

放大率对照（>1 = 需放大；现行 2048 → 新 1664）：

| 源图 | 15 Pro 槽 1071 | Pro Max 槽 1212 |
|---|---|---|
| 16:9 横 / 4:3 横 / 1:1 方 | 1.00 → 1.00 | 1.00 → 1.00 |
| 4:3 竖（相机竖拍） | 1.00 → 1.00（解码宽 1248） | 1.00 → 1.00（1248 ≥ 1212） |
| 9:16 竖（全屏截图类） | 1.00 → **1.15**（解码宽 936） | 1.05 → **1.30** |

窄窗理论上限槽（1462）下 4:3 竖图 1.00 → 1.17；真实分屏档（窗 ≤700pt、
槽 ≤1328）为 1.06。

**结论**：照片类源图（相机 4:3/16:9/方图、横竖）在全部真实 iPhone 槽
位零放大，与现行 2048 无显示差异；差异仅在边缘两处——① 9:16 及更瘦
竖图（全屏截图类封面）在 @3x 机型放大率升至 1.15–1.30；② iPad 分屏
理论上限窗的 4:3 竖图 1.17（真实分屏档 1.06）。**此即清晰度口径变更
点：本线按 1664 落码于分支，合流出包前须主线/用户确认此档。**

成本对照（解码驻留 = 宽×高×4B）：4:3 图 12.6MB → 8.3MB（−34%）；
16:9 图 9.4MB → 6.2MB；方图 16.8MB → 11.1MB。独立池定容 **64MB**：
典型封面驻留 8–10 张、最坏方图 5 张，覆盖首页一屏封面工作集（列表
3–4 卡、网格 ≤12 格的图卡子集）+ 滚动缓冲；池内逐出回落同桶盘上派生
图（1664 桶 JPEG）异步重解码（毫秒级），与编辑面解码完全隔离——缺陷
所指「编辑浏览逐出封面」结构性消除。逐出计数经 watcher 家族记行
（IMG cover evict total=），定容后续可按真机账调。

## 一、落码（根治点在解码层单点，非消费方补丁）

1. **桶**：`MediaDecodePolicy.coverMaxPixel = 1664`（MomentImageLoad
   .swift 纯值面，MD64-2 宿主测试新增 cover cap 值检）；MediaDecode
   .coverMaxPixel CGFloat 派生面同 blockMaxPixel 形态。
2. **池**：MediaDecode 新增 `coverCache`（NSCache 64MB、独立逐出
   watcher）；桶→池路由单点 `laneCache(maxPixel:)`（封面桶 → 封面
   池、余桶 → 共享池逐值不变）。写路三汇合点（image(for:) 解码汇合、
   store SVG 回存、diskImage 派生回填）以局部 `let cache = laneCache
   (…)` 影子接入——读写字面与单池时代逐字不变（SF84/IT134 等字面锁
   零改判通过）；背景桶/全尺寸桶不经此三点的封面键、无串池。
3. **探针按池身份判读**：probeImage 返回型自 `(image, viaPin)` 改
   `(image, lane: ProbeLane{pin, cache, cover})`——封面桶先查封面池、
   命中报 .cover，未命中回落共享池报 .cache：lane 是池身份而非桶标
   签，路由被摘时探针如实回落、断言随之红。loader 同步直达支据 lane
   派生 resolvedVia（新增 "cover"），IMG present 字面仍恰 2 处
   （SK178 锁不动）。cachedImage 薄包装不变（消费 `.image`）。
4. **失效面对齐**：prime（同 id 重写）追加摘封面桶键；evictAll
   Decoded（场景整表逐出钩子）追加清封面池——内存全冷的条件构造义
   不留封面残温。
5. **呈现接线**：ItemImageView 新增 `coverFace: Bool = false` +
   `faceMaxPixel` 单点派生（封面面 coverMaxPixel、余面 blockMax
   Pixel），三处 load 触发点恒经派生；MomentHome 两封面调用点（列
   表卡 + 网格方卡，均 anchorScope "cover"）传 `coverFace: true`。
   余图面（画廊瓦/附件/链接卡/图块/图文/MD 图）逐值不变。

## 二、判读面

- IMG present 家族新增 via=cover（同步直达行 + 注册面 image.item
  的 via/sync 键同源 resolvedVia）。
- IMG cover evict total= 逐出汇总行（每 32 次一行，与共享池
  IMG cache evict total= 分账）。
- 封面解码桶经键尾 `|1664` 与 IMG load/disk hit 行对读可判。

## 三、场景 EDT-68 cover_bucket_direct（.mediaBig 夹具）

夹具篇封面 = 数据序首图 bigFids[0]（纯红 ff0000）。三相：

1. 落定相：首页封面面 hasImage + 封面桶探针 lane == .cover（解码确
   落封面池）+ tone 判身份（逐通道 ±8，本景局部助手——量法口径与
   fix_scenario_adjudicate 的 toneMatches 同值，本基线先行、不碰共
   享助手）。
2. 洪流相：共享 openStep 开篇（编辑器预热 + 驻留整集 12 图约
   151MB 块桶解码灌满 96MB 共享池）→ 块探针 12/12 证洪流真实发
   生；封面探针仍 .cover；并记录封面面在编辑器在席期间是否注销
   （回首页 via 断言的分支事实）。
3. 回首页相：共享 closeStep 后封面面 hasImage + tone + 探针仍
   .cover；面曾注销（回首页必经新一轮 load）时经 via == "cover"
   锁同步直达零闪；面未注销（视图恒在席、图未离面）时 via 沿首载
   值不作断言、分支如实记入 actual。

负对照（机制）：旧机制下封面探针恒不命中 cover 层、本景必红；摘
laneCache 路由（封面写落共享池）时探针按池身份回落 cache 层、①③
随之红。场景注册走 B25-11 普查（want 集 27 → 28、名集恒等）。

## 四、断言（verify [180] CV180，本基线自编；0.9.91 合流顺延）

CV180-1..7（python 普查）：桶值 1664 + 双池定容（64/96MB）+ lane
Cache 段内路由；写路影子恰 3；探针池身份判读（coverCache 读在共享
读之前 + .cover 返回）；失效面对齐（prime 摘封面桶 + evict 清封面
池）；loader via=cover 派生；呈现接线（coverFace 声明 + faceMax
Pixel 双桶派生 + 首页 coverFace: true 恰 2）；EDT-68 在册。

改判两处（不变量同式、计数随机制演进）：
- MD64-4：ItemImageView 3 点改带 faceMaxPixel，块桶字面 10 → 7、
  面派生 3 点，合计恒 10（全调用点显式带桶的不变量不变）。
- B25-11：want 名集 27 → 28（增 cover_bucket_direct）。

负对照实测（本地，篡改副本跑 CV180 普查）：摘一处影子 / 摘探针封
面池读 / 桶改 2048 / 一处 coverFace 回退 / laneCache 段内路由字面
改指——五项恰红、净态绿。

## 五、验证状态（证据分级）

- 本地 verify：962 ✓ / 6 ✗，6 红与基线 ed0a3d9c 本地跑同集（ipa/
  产物缺失类环境红，无产物时恒红）；机制组全绿（CV180、MD64-2/4、
  B25-11、SK178、SF84、IT134——IT134-7 曾因 watcher 记行字面参数化
  变红，已改回完整字面默认值、运行时输出逐字不变后转绿）。
- swiftc -parse 五个改动文件全过（仅语法级；类型级终检归 tree 冒
  烟——本机兜底口径，0.9.91 组版在 tree 跑全量 smoke_ios.sh）。
- 场景真机判读：**未验**——随 0.9.91 装机格跑（桥跑 cover_bucket_
  direct 三相 + 回首页 IMG present via=cover 行对读）。像素零闪的
  可见帧不在场景证据面（grades 已声明），由装机格终判。
- §0 清晰度变更点（9:16 截图类封面放大率 1.15–1.30）：**待主线确
  认后合流**。
