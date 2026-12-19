# 媒体调度四维保障硬化（feat_media_scheduling_4dim）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 分支 `feat/media-scheduling-4dim`，基点 = `feat/media-scheduling` 尖 db868d0b（叠 [205]），乘 0.9.98 组版第七件，合流序接 [205] 后。
- 任务口径（用户 2026-12-01 17:36/17:37 两次钉死）：调度根治不得以数据四维（实时性/准确性/完整性/可靠性）为代价；头号验收例 = 同一笔记内图片/附件被**更新**或**删除**后呈现面仍显示旧内容；扩围后凡「数据已变、呈现未跟上或呈错」同类异常全数纳入，门一以**变更×呈现面收敛矩阵**逐格对账、门三优先锁一般不变量。
- 边界：不改 [205] 调度六条契约本身（本线是其保障层）；不碰存储层回收（[206]，边界 = 字节存废归 [206]、呈现真值归本线）；只落码 + 报告，不出包。

## 一、门一审计结论（四维）

证据分级：缺口 A–E 均为**构造 proven**（源码路径实证：键构成、调用面、挂载面触发条件逐处可指）；「已收敛」格为源码实证 proven；同会话实跑收敛为待装机判读（见 §五判读序）。

| 维 | 现状构造（补前） | 缺口 |
|---|---|---|
| 准确性 | 全部解码缓存键 = `fid\|桶`（URL 同理），不含内容版本；以「附件按 id 写一次、内容不可变」为键前提。唯一写后失效点 prime 只摘块桶 2048 + pin@2048 + bg 派生 + 封面桶 + 派生盘 | **A**：prime 未摘全尺寸 0 桶（图片页）与背景原图 4096 桶——同 fid 换字节后图片页/背景可呈旧解码 |
| 实时性 | 各呈现面仅 onAppear + onChange(of: fid/url) 呈键；ImageLoadGate 对同键恒 `.skip` | **B**（头号例核心）：同 fid 字节变时键不变、无 onChange、loader 永不重探——已挂载面只能靠重进页面收敛；prime 只换缓存内容、不触达挂载面 |
| 完整性 | 整库替换两漏斗（commitStagedImport / bridgeRestoreFromSnapshot）成功后只 reload 备忘镜像；定删回收（removeMemoWithReclaim）摘派生盘 + 名册/类型注册表 | **D**：换库对 MediaDecode 零失效——旧库解码层/pin/派生盘按 fid 残留，新库同 fid 异字节全域串图。**E**：定删回收未摘内存解码层（双池/pin/bg/ext），字节已回收而呈现层仍可回呈旧图（同 fid 复用时呈错图） |
| 可靠性 | 落存点（image(for:)/diskImage/store/bgVisual/extendStrips）无世代校验；decodeGate 只做同键合流 | **C**：失效前读入旧字节的在飞解码可在失效摘除后回填缓存——污染后即便重载也会命中污染图。天气线 W-T1 语言世代守卫为同型先例，本域此前无对应物 |

既有守卫复用对账：编辑器世代（EditorModel 代际）与 loader loadSerial 只守「键变后旧结果不覆新」——键不变（同 fid 换字节）时无感，不可复用为内容世代；天气 W-T1 的「入场捕获令牌、落值点校验」形态可复用，本线按此形态落媒体内容世代（见 §三）。

## 二、变更×呈现面收敛矩阵（门一全量，补前 → 补后）

记号：◎ 即时收敛（事件驱动）｜◐ 靠重进页面才收敛（缺口）｜✗ 无路径（缺口）｜— 该变更不影响该面｜⚠ 提请（非本层可决）

| 变更＼呈现面 | 首页封面 | 列表卡派生 | 编辑块图 | 图片页 | 画廊 | 头像 | 背景 | 搜索结果 |
|---|---|---|---|---|---|---|---|---|
| 图片更新·同 fid 换字节 | ◐→◎ | — | ◐→◎ | ✗→◎（缺口 A+B） | ◐→◎ | — | ✗→◎（缺口 A） | — |
| 图片更新·换 fid | ◎ | — | ◎ | ◎ | ◎ | — | ◎ | — |
| 图片新增（新 fid） | ◎ | — | ◎ | ◎ | ◎ | — | — | — |
| 图片/附件删除（块删） | ◎（派生顺位跟随） | ◎ | ◎（面随块注销） | ⚠ 注 1 | ◎ | — | — | ◎ |
| 定删回收（字节回收后） | ◐→◎（缺口 E） | ◎ | ◎ | ◎ | ◎ | — | ◐→◎ | ◎ |
| 附件增删（非图） | — | ◎ | ◎ | — | — | — | — | ◎ |
| 笔记删除/恢复 | ◎ | ◎ | — | — | — | — | — | ◎ |
| 导入换库 | ✗→◎（缺口 D） | ◎ | ⚠ 注 2 | ✗→◎ | ✗→◎ | ◎ | ✗→◎ | ◎ |
| 快照恢复 | ✗→◎（缺口 D） | ◎ | ◎（桥有在席守卫） | ✗→◎ | ✗→◎ | ◎ | ✗→◎ | ◎ |
| 拖拽换序（封面派生跟随） | ◎ | ◎ | — | — | — | — | — | ◎ |
| 改标题/置顶 | — | ◎ | — | — | — | — | — | ◎ |
| 头像更换 | — | — | — | — | — | ◎（换串+内容哈希键自失效） | — | — |
| 背景图更换·换 fid | — | — | — | — | — | — | ◎（.id 重建） | — |
| 背景图更换·同 fid 换字节 | — | — | — | — | — | — | ✗→◎（同行 1 背景格） | — |
| URL 图远端内容变更 | 无本地事件（注 3） | — | 无本地事件 | 无本地事件 | 无本地事件 | — | 无本地事件 | — |

- 注 1：图片页由编辑会话承载，块删时页面随编辑层生命周期退出——属编辑层既有形态，非媒体层缺口；如需「开着图片页时底层块被外部删除」的收敛，须编辑层立项，不在本线。
- 注 2：设置流导入时若编辑器在席，其模型仍持旧文档——编辑层既有边界（桥恢复路径有 EditorSeatRegistry 在席守卫、设置导入无）。媒体层已保证「编辑器关闭后各面只呈新库真值」；在席文档的处置归编辑层提请，不在本线补。
- 注 3：URL 图无本地变更事件，进程内驻留与解码缓存同寿命为 [205] 既有口径（键不含内容哈希）。本线不自创网络重验策略；如需 URL 内容新鲜度策略，另行立项裁定。

## 三、门二落码（收敛调度单点）

全部机制收敛于 `MediaDecode`（MomentMediaDecode.swift），消费面零补丁：

1. **单一失效通道**（两点，verify [207] INV-1 普查锁）：
   - `invalidate(fid:)`：全层同摘——共享池三桶（全尺寸 0 / 块 2048 / 背景 4096）、封面池、驻留层双桶键、背景派生 + 延展带（removeBgVisual）、派生盘全桶（MediaThumbStore.remove）；同点完成世代推进 + Diag 记行（`IMG invalidate fid=… gen=…`）+ 通知广播（`MomentMediaContentChanged`，userInfo 带 fid）。
   - `invalidateAllMedia(reason:)`：双池/bg/ext/头像池整清、驻留图整摘（**保留 pinInterest/pinSettled 登记**——会话事实未变，摘图后 pinPending 恒假、各面走自有异步路以新字节重解、notePinned 自动回填，不悬挂）、派生盘 removeAll（MediaThumbStore 新增）、全局世代 +1、记行 `IMG invalidate all reason=… gen=…`、全量广播（无 fid）。
   - prime 改为先调 `invalidate(fid:)` 再预热（原手摘五处整体收敛，Diag/行为不降）。
2. **内容世代**（可靠性，W-T1 同型）：`globalGeneration` + `fidGenerations` 合成 `GenerationToken`；五落存点入场捕获、落存校验，过期弃存（图仍回在途调用方，其发布另有 serial 守卫）：`image(for:)`（池+驻留+派生盘三落点同守）、`diskImage`（读盘期间失效则整读作废回 nil、落原始路读现行字节）、`store`（SVG 光栅回存，签名加 token 参、publish 捕获）、`bgVisual`、`extendStrips`。
3. **挂载面收敛**（实时性）：`ImageLoadGate.forceReload()`（MomentImageLoad.swift 纯核心：武装下一次同键 offer 判 `.reload` 一次，换图不断画语义不变）；`ImageLoader` init 订阅失效广播（deinit 摘），load() 存档 lastLibrary（skip 早退前赋值），通知命中（fid 匹配或全量）且已呈键有源时以存档参数（activeMaxPixel/activeLane）同键重演。BgVisualLoader 经其 plain ImageLoader 同路收敛。
4. **三漏斗接线**（仅既有收口点）：① putAttachment → prime（已在，内部化）；② `commitStagedImport` importOk 后、reload 前 + `bridgeRestoreFromSnapshot` importBackup 成功后、reload 前 → `invalidateAllMedia`；③ `removeMemoWithReclaim` 回收 id 循环内与 MediaThumbStore.remove 并列加 `MediaDecode.invalidate(fid:)`（回收 id 恒为已无备忘引用的孤儿 fid，不误伤在用图）。
5. **诊断登记**：DC181 media anchors 加 `"IMG invalidate"`（MomentDiagCoverage.swift）。

## 四、实跑锚点（场景）

新景 `media_content_convergence`（夹具 .mediaOpen：图块 ga=红、图文卡 gb=绿），11 步：开编辑 → 预热断言块面红 → **同 fid 换字节**（putAttachment 同 fid 蓝字节，编辑不关）断言块面 tone 收敛蓝 + 同窗 `IMG invalidate fid=att-uitest-ga` 行 → **换 fid**（putAttachment gd 黄 + replaceImage）断言块面黄 → 关编辑断言首页封面黄（cover:gd） → 再开编辑删图块断言块面注销 → 关编辑断言封面跟随绿（cover:gb） → 软删 + 定删夹具篇，断言三 fid（ga/gb/gd）解码探针全 miss + 派生盘全无（purge_probes_miss；ga/gd 腿兼证 [206] mark-sweep 库级扫描面，见 §五判读序 3）。

## 五、门三锁与实证账

- **verify 新组 [207] MD207**（14 项，全过）：INV-1 channel_single / channel_thumb_census / channel_bgvisual_census（失效调用面普查收敛）、INV-2 invalidate_buckets（全桶完备）、INV-3 invalidate_all_body / invalidate_all_wiring（整库本体 + 两漏斗接线且在 importBackup 之后、调用点恰二）、INV-4 guard_image / guard_disk / guard_store / guard_bgvisual / guard_extstrips（五落存世代守卫）、INV-5 loader_convergence（闸门武装 + 订阅 + 存档重演）、INV-6 reclaim_wiring、INV-7 diag_and_scenario_anchor。B25-11 场景普查 want 集同步 +media_content_convergence（场景数 30→31）；总判清单尾追加 [207]。
- **负对照**（/tmp 副本变异，各恰红对应项、余项不红）：摘导入侧 invalidateAllMedia → invalidate_all_wiring 红；摘 image(for:) 落存守卫 → guard_image 红；摘 loader forceReload 调用 → loader_convergence 红；invalidate 漏背景桶 → invalidate_buckets 红。
- **旧锁改判三处**（判据不降、随机制收敛改指失效单点，与 [207] INV 同口径）：IT134-6（prime 派生盘失效 → prime 经 invalidate + invalidate 段内摘除 + 全文件调用恰一）、SK178 prime_pin_remove（→ prime 经 invalidate + 段内 pinRemove 在位）、CV188 prime cover invalidation（→ prime 经 invalidate + 段内封面池摘除在位）。
- **相邻组回归实跑**（本机抽块直跑，全过）：B2511（31 景对账）、IT134、SK178（22 项）、CV188、DC181、MS205（8 项）、OG150。
- **真类型检**：改动 5 个 Swift 文件（MomentMediaDecode / MomentImageLoad / MomentLibrary / MomentDiagCoverage / MomentBridgeUITest）以 build-app2.sh 原参数（本机 ~/ios-native 工具链）逐个 primary 真编译，**零 error**。
- verify_ios.sh `bash -n` 语法过。

## 六、判读序（0.9.98 装机后）

1. 桥跑 `media_content_convergence` 全绿（11 步）为本线主判读。
2. 真机手验两格：① 同笔记图片换图后不重开 App，首页封面与图片页即时呈新图；② 删图后回首页，封面顺位跟随、无旧图闪回。
3. 若 purge 步 ga/gd 断言红：先读同窗 `ATTACH reclaim` 行 ids 是否含 ga/gd——不含即 [206] 回收扫描面为篇级而非库级，归 [206] 对账（本线失效接线以回收集为准、无自有扫描，不在本线扩面）。
4. 合流注记：本分支总判清单尾为 [202][205][207]；与 [203][204][206] 合流时按组版序对账插入。
