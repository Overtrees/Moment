# 图片首入闪骨架 + 首启静默 全面排查与根治（fix/image-first-entry-flash）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_img_skeleton_audit.md 取代


基线 main 418daec（0.9.75）；分支 fix/image-first-entry-flash；四笔：
b8dc15d（线一核心）/ 0895f5d（线一触发）/ 053afec（线二 + R19-13 改指）/ b1a6748（断言 [116][117]）。
证据分级：proven = 代码/日志机制直证；inferred = 证据链推断；unknown = 无证据不追。

## 一、线一逐面账（六面 × 四问）

全块面共用一条加载链：`onAppear/onChange → ImageLoader.load(maxPixel=2048)` →
同步探针 `MediaDecode.cachedImage(键= fid|2048)` → 未命中走
`global(.userInitiated) → Library.attachmentData (FFI) → publish →
MediaDecode.image（ImageIO 缩略解码 ≤2048、存共享 NSCache 96MB 成本上限）→
主线程 deliver`。URL 源走 URLSession 后汇入同一 publish。各面差异只在
呈现与占位：

| 面 | 视图/键域 | ① 占位规则 | ③ 冷/热差 | ④ 重复劳动 |
|---|---|---|---|---|
| 首页封面 | ItemImageView（glassFace、域 cover） | 图未到 = 玻璃合成面 + photo 图标（失败换 badge 图标），显多久 = 异步全程 | 冷 = 读+解码全程；热 = 探针同步直达、首帧即图 | 只派生文档序首图（coverPair），只预热该 1 个 fid |
| 编辑器 image 块 | ImageBlockView（自有 loader、image.block 面） | 加载态 = ProgressView 转圈（**非骨架面**）+ 占位行高，成图后按图比定高（≤668）——闪的形态是转圈 + 高度跳变 | 同上 | 同篇其余块无预热（本批前） |
| gallery 瓦 | ItemImageView（裸键、域空） | contentBg 面 + photo 图标（卡面同源色口径），定高 366 | 同上；瓦随格网惰性物化，滚到才在席 load | 首瓦与封面同 fid 时旧形态可双解（已合流） |
| imgTextCard 图区 | ImgTextBlockView.imageArea（自有 loader） | contentBg 160 高 + 底缘发丝线（接缝口径）；有源加载中纯色无图标 | 同上 | 同上 |
| imageTextRow 图半 | 同上 rowImageFace | 有源加载 = contentBg 纯色；无源才带 photo 图标 | 同上 | 同上 |
| 附件单图 | ItemImageView（域 att、cardFace=.singleImage） | contentBg 面 + photo 图标 | 同上 | 同上 |
| 附件图片文件行 | AttachmentRow | 无图面（行本体），点按进图片页 | — | 归图片页账 |
| 图片页 | ImagePageView（自有 loader、maxPixel=nil → 桶 0） | ProgressView 全区 | **块面解码过仍恒冷**（全尺寸桶刻意分开、缩放查看口径） | 与块面是口径性分工、非缺陷（见三） |
| MD 图 / 链接·音乐卡封面 | MdImageView / ItemImageView（域 link） | fillSubtle 120 高 + 图标 / 骨架面 | URL 路同链 | 远端源，不入预取面（口径注） |

② 加载链线程与缓存键（全块面统一）：键 = 源（fid 或 url）+ `|2048` 桶；
**封面与编辑器面同键同桶、无分叉**（任务书「键含尺寸致分叉」假设在块面间
不成立——分桶只存在于图片页全尺寸一路，且为刻意口径）。解码在全局队列、
发布回主线程，代际守卫防旧图回闪（既有机制）。

## 二、线一定因（证据分级）

- **proven（代码）**：(a) 无开篇预热路径——`MediaDecode.prime` 只在选图
  回程触发；封面顺带预热仅限文档序首 fid，且须封面解码先落盘缓存、未被
  NSCache 成本上限挤出。篇内其余图（15 块真实篇实测 16 个 fid 中 15 个）
  首入恒冷解码，占位可见时长 = FFI 读字节 + 2048 解码全程。(b) 同键并发
  无合流（旧码）：封面解码与编辑器面加载、多个面同 fid 时各读各解、解码
  双付。(c) 度量缺失：首载成功无完成行（只有 reload 记行）、cachehit 仅
  进程级 logOnce 一行、逐面 hit/miss/间隔无行——0.9.75 真机窗口实证（编
  辑器面只有 register/unregister 行），不可证伪本身即缺陷。
- **inferred**：用户感知「首入闪、次入好」= 冷解码占位窗（真实照片量级
  数百 ms）× 篇内多图同发；次入探针同步命中故无闪。封面 fid 在首页停留
  足够且未被挤出时首入本即热——实报闪的主体是非封面图。
- **unknown**：单张真实图的真机解码耗时分布（旧构建无 dec 打点；新构建
  IMG load ok 落地后可测，见六）。

**封面 register/unregister 抖动（红格一第三叉判读）**：inferred-良性。
注册/注销由 ItemImageView 自身 onAppear/onDisappear 驱动（IF114 构造、
条目在位 ⇔ 视图在席）；首页 List 惰性物化窗口边缘的行在慢速滚动叠加
页眉 compact 布局位移时反复跨物化阈值、席位成对进出。内容面由同步探针
兜底（重入即命中），无可见闪烁与数据面影响证据——不立案、不改码；后续
若出现「在席行封面闪烁」实报，再按行身份稳定性方向另查。本批桥面窗口
另见同型：编辑器打开转场（anim=611ms）内画廊瓦 register 后 267ms
unregister、随转场落定重注册——格网转场重排的席位进出，由预解码 + 合流
兜底（重注册时探针命中或合流等待）。

## 三、线一根治（落码）

方向守约：缓存/预取单点根治，消费面零延时/零遮罩，呈现口径（骨架色/
接缝/占位高/图片页分桶）一字未动。

1. **解码在途合流**（MediaDecode.image(for:)）：同键只许一份在途，后到
   者 NSCondition 等落缓存直读；先行失败则等待者自任重试、失败语义不变。
2. **开篇预解码**（MediaDecode.prefetch + EditorModel.init 单点）：全部
   打开路径（手指/桥/关联）恒经 EditorModel.init——在此收集本篇附件图
   fid（图块/图文 fileId、画廊 items、附件经 attIsImage 清单优先过滤；
   URL 图不预取），后台逐个读字节 + 解码入 2048 桶。打开转场 611ms
   （桥面实测）即预热窗，首屏面在席时探针命中或合流等待一份解码。
3. **度量补齐**（ImageLoader）：首载完成行 `IMG load ok <tag> ms=<总>
   dec=<解码段含合流等待> bytes=<字节>`；逐 fid 命中行 `IMG hit <tag>`
   （logOnce/进程）；预取行 `IMG prefetch n=<待热数>`。既有 reload/
   cachehit 行逐字不变（IMG55 等旧锁零改指通过）。

## 四、线二定因（首启 20 秒静默，证据分级）

- **proven**：
  1. s240（20:10:26 启）的加载链整段在 20:10:46.40–46.54 跑完：DiagLog
     ts 为调用时刻语义（条目在调用线程生成、仅入环走主队列）、SEED
     backfill/BOOT snap/SMOKE 行簇同窗、且 Clock 惰性原点首触迟至
     46.42（SPLASH phase show t=65 反推）——三脚架互证；数据工作 ≈250ms。
  2. 一次性工作全集与线程：FFI open（Rust Store::open = Connection::
     open + CREATE TABLE IF NOT EXISTS，**无迁移、无 FTS 重建、无 epoch
     对账**——library_epoch 是 Web 口径、原生不存在）、memoCount、种子/
     存量补入、reload（list+parse+再水化+名表），全在 load() 的
     DispatchQueue.global(.userInitiated) 块内，**无一在主线程同步执行**
     （LW117 结构锁）。种子补入合计毫秒级、在完成窗内与 reload 同跑完
     ——**种子非堵点**。
  3. 静默段进程未在前台执行：willEnterForeground 通知行（BRIDGE
     presence state=foreground）于 46.327 落在完成窗首拍、桥 session
     down（receive_error、dur=18s）同拍、主队列看门狗同窗逾期响。
  4. 种子标记严格后于数据写落（抛错不落标记）→ s239 未走完即标记未
     落 → s240 整段重跑 inserted=5：与两启现象吻合、属设计内行为。
  5. 度量伪装：Clock.ms() 相对惰性原点，「数据 98ms」不构成加载快的
     证据（已锚定根治，见五 3）。
- **inferred**：19.9 秒 = 进程被挂起/未激活（后台启动或启动即离开前
  台），回前台排队窗内全部收尾；s239 同型（桥连后约 5 秒进程即止、加
  载链未及运行或落盘）。
- **unknown**：s239 确切终止方式（强退/系统回收/挂起后被杀）——哨兵判
  定为场景步、只留痕不计数，无进一步证据；用户在静默段的操作（锁屏/
  切应用）无日志可证、不追。

## 五、线二根治（落码）

1. **看门狗前台计时 + 两段式**：旧形态以墙钟 12 秒量「前台挂死」、挂起
   期流逝全额计入 → 回前台首拍假阳性响 + 浮条。改：scenePhase 同点
   停/续（watchdogSceneSuspended/Resumed 与 launchSuspend/launchResume
   同点接线，挂起取消待响、回前台未 didLoad 满窗重布防）；且首响只记
   `RESCUE watchdog pending` + 2 秒宽限复查仍未 didLoad 才正式响
   （fired 行格式不变）。真前台挂死语义不变（至多迟响 2 秒）。
   arm 点位普查 R19-13 归名集同步扩 {定义, init, load, resume} + 沿革。
2. **加载链 Diag 括号**：`LAUNCH load begin` / `LAUNCH open ok ms=` /
   `LAUNCH reload ok ms=`（CFAbsoluteTime 墙钟直量），下次静默按缺行
   位置定段（入口未达 / 开库段 / 种子段 / reload 段一目了然）。
3. **Clock 原点锚定**：Library.init 首行触碰 Clock.ms()，SMOKE/SPLASH
   相对 ms 回归其自述「进程起算」口径，杜绝 98ms 式误导判读再现。

## 六、断言与验证

- verify_ios.sh 新增 **[116] PF116**（合流四点 + 预取单点/触发 + 度量
  行）与 **[117] LW117**（括号三行 + 一次性工作全在后台派发后 + 两段
  式/前台计时接线 + Clock 锚定），python 机制检查、置于 [73] 棘轮截断
  点后、弱形态零增量（CNT/FLOOR/PRES 恒 406/34/1408）。
- 负对照（/tmp 副本实测、四件恰红）：摘 decodeInFlight.insert → PF116
  红；摘 init 预取调用 → PF116 红；摘 pending 行 → LW117 红；摘
  scenePhase resumed 接线 → LW117 红。
- swiftc -parse：四改动文件（MomentMediaDecode/MomentEditorModel/
  MomentLibrary/MomentApp）全过。
- verify 全量多跑：843 → 845 ✓（PF116/LW117 新增 2、R19-13 改指恢复
  1）；红集恒为新 worktree 无构建产物的 6 项产物面（ipa/Assets.car/
  开屏向量/语言包/SG49 样本），与主仓基线（852 ✓ / 1 ✗ 陈旧 ipa）对
  账：差额 9 ✓ 全为产物在位类，源码面断言零新红。
- 桥面基线对照（旧构建逐面 register→ready 间隔）**未取得**：旧构建无
  首载完成行、注册面状态值不外读（uitest_list_surfaces 只出键名）、且
  实验中途被用户真实操作打断（seat 被用户导航关闭）。不补测、不冒充
  ——新构建以新打点直接判读（见七 1）。

## 七、待真机复验项（新构建装机后）

1. 线一主验：冷启 → 首页停留 <1s 即开 15 块真实篇（m-f62fe13d-911、
   16 fid）→ Diag 应见 `IMG prefetch n=` + 各面 `IMG hit` 或
   `IMG load ok ms/dec/bytes`；骨架可见时长与旧观感对照；关篇重进应
   全 hit。桥场景 image_reentry_cache_direct（EDT-62）在新构建首跑
   亦在此列。
2. 线一：慢滚首页封面席位进出复核——重入封面应即图面（tone/hit 行
   可读），确认抖动判读（六面账外·良性）成立。
3. 线一：图片页首开仍冷解码（全尺寸桶口径内）——观感确认；若不可
   接受另立口径议题（不在本批擅改）。
4. 线二：新版首启 → LAUNCH 三括号行齐、间隔 <1s、无 watchdog
   pending/fired；启动后立即切后台 15s 回前台 → 不应 fired（至多
   pending 后随 didLoad 撤）；救援演练类真挂死仍须 fired。
5. 线二：SMOKE 数据 ms 与墙钟对照（Clock 锚定后应同量级）。

## 八、未改口径清单（防误读）

骨架/占位呈现全不动：ItemImageView 骨架面与玻璃面、图文卡 160 占位高
与接缝发丝线、图块加载转圈形态、图片页全尺寸分桶、封面派生规则、
NSCache 96MB 上限、看门狗 12 秒阈值与 fired 行格式、哨兵判定与 streak
口径。
