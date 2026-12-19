# feat_media_scheduling — 原生媒体读/写调度根治

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-12-01 17:20 裁：什么情况读什么、读哪里、写哪里，调度处理好，避免再出现类似情况，直接从根解决。分支 `feat/media-scheduling`，基点 = `fix/create-transition-flicker` 尖 `b4183933`（继承其腿 P 的 `updateHomeCoverPins` 单点，在其上泛化）。只落码 + 报告，不出包；乘 0.9.98 组版第五件，锁组 [205]。

## 一、门一 · 调度地图（普查结论，源码实证 proven）

读源序总形：`ImageLoader.load` 单汇合——同步探针（pin 驻留层 → lane 池）命中即同步发布（`IMG present via=pin/cache/cover, ms=0 sync=1`）→ fid：pinWait 挂等（旧仅 fid 支）或 startAsyncFid（diskImage 磁盘派生先行 → 原始字节 publish）→ URL：URLSession 直取 publish；publish 内 SVG 嗅探分流 SvgRasterizer、余经 `MediaDecode.image(for:)`（在途合流 decodeGate 只解一份、入 lane 池 + notePinned 回填 + fid 降采样桶写 MediaThumbStore 派生盘）。

| 面 | 读源序 | 解码桶 | 写回落点 | 驻留驱动 | 逐出/记账现状 |
|---|---|---|---|---|---|
| 首页封面（ItemImageView coverFace） | 探针 → 异步（fid 磁盘/URL 网络） | cover 2048 | cover 池 + 派生盘（仅 fid） | syncRowRegistry → updateHomeCoverPins（**旧只收 fid，URL 封面被排除**） | cover 池 watcher 每 32 次一行 |
| 编辑器块图（image/gallery/图文卡/附件单图/ImgText 自有 loader/MdImageView 仅 URL） | 同总形 | block 2048 | standard 池 + 派生盘（仅 fid） | EditorModel.init 的 pfIds 集（块 fid + gallery fid + 判图附件 fid；**URL 源不入集**） | standard 池 watcher |
| 图片页整图 | 冷开原始解码、ProgressView 加载态 | 全尺寸（maxPixel nil、0 桶） | standard 池、不落盘 | 不入 pin（有意例外：独立页口径，非卡面闪） | 同 standard 池 |
| 背景图（BgVisualLoader） | ImageLoader 背景桶 → bgVisual 派生 / 延展条带 | 原图 4096 | 原图 → standard 池；派生物 → bgCache（80MB）；条带 → extCache（32MB） | 无呈现集驻留（单图面、BG173 同帧备妥口径） | **bgCache/extCache 无 watcher、逐出无声** |
| 头像 | **调度外私路**：AvatarHolder.refresh 内 `AvatarView.image(fromDataURL:)` 全尺寸 `UIImage(data:)` 直解 | 无桶（全尺寸） | 无缓存、每 holder 各解一份 | 无 | 无记账 |
| 视频 | AVPlayer 流式，poster 仅呈现态名 | — | — | — | 无静帧解码面，不入调度 |
| 选图回程 | putAttachment 单点 prime：摘四层旧产物 + 后台预解块桶 | block | standard 池 + 派生盘 | 写入侧单点 | prime 记行在位 |

池与上限：standard 池 96MB / cover 池 96MB（Lane 显式分池，[194] 定案；桶值同 2048 不再分池）；pin 驻留层 ≤ pinCostLimit 256MB；派生盘 MediaThumbs ≤512MB LRU（仅 fid + 降采样桶、动图不落）。逐出记账现状：双池有 watcher、pin 内存警告整层落有记行（`IMG pin drop`）、派生盘 trim 有记行；缺口 = bg/ext 无声 + 头像无账。零散私路普查：全仓无 AsyncImage；MediaDecode 外 `UIImage(data:` 仅两处——MomentEditorView.swift（头像选图转码，写路，非呈现解码，保留）与 MomentHome.swift（头像呈现解码，本线收口）；CGImageSource 创建只在 MediaDecode 与 MomentSvgRaster。MediaDecode.decode 本体内部两处 `UIImage(data:)` 为解码单点自身的动图/兜底路，属单点内，不算私路。

Web 一句结论：Web 已解析图经进程级无上限映射（MEDIA_URL_CACHE）重挂载恒同步直达、无 lane/pin 调度纪律面，本线不动 Web。

**缺位定性**：「呈现时刻同步可达」此前只是首页 fid 封面与编辑器 fid 集两处的局部实现，不是全应用契约——URL 封面、URL 块图、头像三面在契约外，bg/ext 逐出无账。本线的活就是把局部实现泛化成契约并收口缺口，不新造第二套机制。

## 二、门二 · 调度契约（条文已入 MomentMediaDecode.swift 文件头，与实现同置、[205] 锁）

1. **呈现同步可达**：呈现中与即将呈现（滚动/转场窗内）的图必须在挂载拍同步可达——探针序恒为 驻留(pin) → 所属 lane 池 → 异步路（磁盘派生 → 原始解码 / 网络）；驻留先于呈现、只由容器对账点的呈现集呈报驱动（首页 = syncRowRegistry、编辑器 = 开篇整篇集），消费面不私自登记驻留、不私设缓存。
2. **解码单点**：一切位图解析只经 MediaDecode（image(for:)/diskImage/store/bgVisual/avatarImage）；消费方禁直解（`UIImage(data:)`/CGImageSource/AsyncImage 零容忍，选图写回的转码属写入路径、不在此列）；SVG 光栅为唯一旁路、产物经 store 回存入账。
3. **落点唯一**：块桶 → standard 池 + 派生盘（仅 fid）；封面桶 → cover 池 + 派生盘；背景原图 → standard 池背景桶、派生物 → bgCache、条带 → extCache；全尺寸（图片页）→ standard 池 0 桶、不落盘；头像 → avatar 池。失效单点 = prime（同 id 重写全层同摘）。
4. **逐出有账**：每层内存逐出/落层必有 Diag 行（IMG cache/cover/bg/bgext/avatar evict、IMG pin drop、IMG thumb trim）；逐出只许把呈现降级到磁盘派生层，不许在呈现帧内同步解码。
5. **预取有界**：预取只跟呈现集走（编辑器 = 文档序整篇集、首页 = 呈现集），并发 ≤4、与面加载经在途合流只解一份、恒不在主线程解码。
6. **呈现帧禁同步解码**：挂载路同步段只探针（pin/池），未命中恒异步——「闪」的机制定义即某面在呈现窗内落异步路，调度的职责是让呈现集恒不落（第 1、5 条兑现）。

例外（有意、理由在案）：图片页全尺寸冷开走原始路 + 自有加载态（独立页口径、非卡面闪）；视频 AVPlayer 流式；bundle 资产（图标/恐龙线稿）为编译期资源。

## 三、门二 · 落码清单（逐项）

1. **驻留键集泛化**：`pinSessionBegin(token:fileIds:)` → `pinSessionBegin(token:sources:maxPixel:)`（键集 = sources.map { cacheKey($0, maxPixel) }，收编双池块与 `IMG pin begin n=` 记行不动）；`pinSettle(fileIds:)` → `pinSettle(sources:maxPixel:)`。编辑器调用点（MomentEditorModel.init）改呈 `pfIds.map { ImageSourceKey(fileId: $0, urlString: nil) }` + `MediaDecode.blockMaxPixel`；`prefetch(fileIds:)` 编辑器路逐字不动，其收口改新形。
2. **源键预热**：新增 `prefetch(sources:maxPixel:library:)`——保序去重、pending = 探针未命中者、信号量 4 并发；fid 走探针 → diskImage → attachmentData 三级（与 fid 形同路）；URL 走 URLSession 取数 → `image(for:)` 汇合（入池/回填/合流同在汇合点）；SVG 两路同口径跳过。收口单点 settle 闭包：pending 为空也调（防等待者悬挂）。
3. **首页驻留泛化**：`updateHomeCoverPins(fids:)` → `(sources:library:)`；状态 `homePinFids: [String]` → `homePinSources: [ImageSourceKey]`（按 coverMaxPixel 的 cacheKey 去重比对）；集变序不变（end → `IMG homepin set n=` → begin → prefetch(sources:)）。MomentHome.syncRowRegistry 改以 `coverPair` 双分量呈报源键（任一分量非 nil 即入集），URL 封面自此与 fid 封面同享驻留与预热。
4. **loader 统一挂等门**：load() 同步探针未命中后、fid/url 分流前插入统一门——`key.hasSource && pinPending` 时 pinWait，命中 deliver via="pin"（failNote 以 key.diagTag 拼、与旧 fid 形逐字同出），未回填回落新私有 `startAsync(key:...)`（内分 fid → startAsyncFid、url → 既有 dataTask publish、无源 → failed + `img:nosource` logOnce，三支语义逐项不变）；fid 支内旧挂等块删除。URL 面（首页 URL 封面、MdImageView、卡内 URL 图）自此同享挂等，不再与预热双付。
5. **头像收口**：MediaDecode 新增头像节——`avatarCache`（NSCache 16MB + watcher 记 `IMG avatar evict total=`）+ `avatarImage(fromDataURL:)`（data:/base64 校验沿旧逻辑、键 = data URL 的 SHA256 hex、探针命中直回、未命中经 decode 本体按头像桶解码后按成本入池）；`MediaDecodePolicy.avatarMaxPixel = 600`（头像呈现 ≤72pt 圆、余量约 2.8 倍，视觉逐值无差）；evictAllDecoded 同清头像池（内存层全冷语义一致）。AvatarHolder.refresh 改调单点，`AvatarView.image(fromDataURL:)` 删除（全仓仅此一调用方，普查已核）。
6. **逐出记账补齐**：bgCache/extCache 工厂各设 delegate（新 watcher 记 `IMG bg evict total=` / `IMG bgext evict total=`，每 32 次一行、与双池同族）；DC181 media 条 anchors 追加三锚（IMG avatar evict / IMG bg evict / IMG bgext evict）。

行为等价面：fid 全路（编辑器会话、首页 fid 封面、图片页、背景）调用序与记行逐项不变；变化只发生在旧契约外三面（URL 封面/URL 挂等/头像）与无声逐出两处。URL 内容可变性沿 loader 既有口径（键不含内容哈希、进程内驻留与解码缓存同寿命），不另立失效面。

## 四、内存账

既有层（各层同满、pin 与池同图双计的最坏账）≈ 576MB：pin 驻留 256 + standard 96 + cover 96 + bgCache 80 + extCache 32 + 头像外杂项。本线新增仅头像池 16MB（帽值），且头像驻留以呈现集为界（首页/编辑页头像面、同一时刻个位数 id），实际占用远低于帽值。驻留扩张（URL 封面入集）不新增上限：pin 层总帽 256MB 不变、兴趣集仍以呈现集为界（首页一屏行数有界），cover 桶单图成本与 fid 封面同量级。派生盘不新增落点（URL 不落盘，与旧口径同）。

## 五、门三 · 断言（[205] MS205 八项 + 负对照 + 旧锁改判账）

[205] 新增于 verify_ios.sh 尾部（[202] 组之后），八项：contract_block（契约六条在位）、begin_sources（新签名 + EditorModel 呈报形）、home_sources（sync 段双分量呈报 + homePinSources 恰一 + homePinFids 零残留）、prefetch_sources（定义恰一 + 网络支 + 收口 + 并发 4 + 空集 settle）、loader_gate（pinPending/pinWait 调用各恰一、门位在探针后分发前、门条件为 hasSource 全源形、load 段无 startAsyncFid 直调）、avatar_single（定义恰一 + Home 调用 + avatarMaxPixel 双文件在位）、evict_ledger（三条记行 + DC181 三锚）、decode_census（全 app 注释行外 AsyncImage 零、`UIImage(data:` 文件集 ⊆ {MomentMediaDecode, MomentEditorView} 且 Home 不在内）。

负对照（/tmp 副本变异实跑，恰红对应项）：NC1 sync 只传 fid（urlString 置 nil）→ home_sources 红；NC2 挂等门退回 fid 支（门条件改 fileId != nil）→ loader_gate 红（首轮 NC2 未红——原判据只查 hasSource 子串在 load 段存在、探针/重载支同名子串掩盖，已收紧为门条件整行字面后复跑恰红，判据收紧留账于此）；NC3 摘 bg watcher 记行 → evict_ledger 红；NC4 MomentHome 副本加直解行 → decode_census 红。

旧锁改判（各一处、判据不降、随签名泛化）：
- SK178 prefetch_settle：`pinSettle(fileIds: ordered)` 恰一 → 段内 `pinSettle(sources:` 恰二（两 prefetch 各一收口，收口单点性不变）。
- CF202 homepin_def：`ordered != homePinFids` → `orderedSources != homePinSources`；`prefetch(fileIds: ordered` → `prefetch(sources: orderedSources`；`pinSessionBegin(token: token` → begin 调用 + `sources: orderedSources` 在段（多行调用形态随泛化）。

验证账（本机 worktree、无构建产物）：抽段实跑 [178] SK178 22 项全绿、[202] CF202 11 项全绿、[205] MS205 8 项全绿；全量 verify 可达段 973 项 ✓、红项仅产物缺失类（ipa/Assets.car/语言包产物/SG49 样本——新 worktree 无构建产物，历线同口径，留组版 tree 冒烟）；[116] PF118、[134] IT134 在可达段内全绿（fid 预取/派生盘未漂移）。改动 Swift 五文件（MomentMediaDecode / MomentImageLoad / MomentEditorModel / MomentHome / MomentDiagCoverage）以 build-app2.sh 第一遍 primary 编译块原参数逐个真编译，零 error（本机 ~/ios-native 工具链）。

## 六、合流序与装机判读序

合流序：本分支基点含 [202]；组版序 [201] 天气区级 → [202] 过渡闪 → [203] 种子覆盖 → [204] 天气语言 → [205] 本线。[205] 组在 verify 中置于 [202] 之后（沿 [202] 跳号先例），[203][204] 合入时置于 [202] 与 [205] 之间、总判清单随合流对账。组版期望 verify 计数以 tree 冒烟实数为准。

装机判读序（0.9.98 装机后按 Diag 对账）：
1. 转场路径：新建/打开/返回各走一遍，窗内封面 `IMG present` via 分布——呈现集内恒 pin/cache/cover 同步直达，via=disk 零（[202] 判读的延续与扩面）。
2. 滚动路径：首页长滚 + 编辑器长滚，呈现帧内无 via=disk 新增行（冷启首屏首现的异步落盘属呈现集外第一拍、单独计、不算违例）。
3. 切页路径：图片页冷开（有意例外、只看加载态正常）、设置/首页头像面冷启首显无全尺寸解码顿挫（头像走 avatar 池后二进恒同步）。
4. URL 封面首现：含 URL 封面的备忘上首页，`IMG homepin set` 后该封面重挂载 via=pin 首现（本线新兑现面）。
5. 逐出账：长时使用后 Diag 应见 IMG bg evict / IMG bgext evict / IMG avatar evict 至少一行（有逐出即有账、无行须与「未发生逐出」互证）。
