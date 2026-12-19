# 全面排查：性能/响应性 + 数据四性专项审计（2026-11-30）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


基线：main `9a0e252`（0.9.78）。分支 `fix/audit-perf-data-20261130`（worktree `Moment-audit-perfdata`）。不推送、不出包，组版归主线。
分级口径：proven = 代码/Diag/量测实证；inferred = 代码形态推论、未量测；unknown = 本轮手段取不到数。严重度：高/中/低。
与昨日审计（audit_full_20261129，基线 96e1b47，32 项已随 0.9.78 合流）的关系：本轮换维度深查，不重复其结论；其登记项与本轮交叉处逐条注明（B-1/B-6/B-8/G-12/G-14/D-4/D-8/E-4 已在现行代码复核，处置见各条）。

## 一、已落根治批次（本线领地外、定因 proven、每批独立成笔 + 断言 + 负对照）

| 批 | 提交 | 内容 | 断言 |
|---|---|---|---|
| F1 | `eeed952` | 搜索面：`searchHits` 由数组改 `Set`（命中判定 O(1)）；haystack 构建按 `memosVersion` 整表缓存（与归组缓存同失效据），逐键搜索不再逐篇重建拼接串。昨日 B-8/G-12 复核落码 | [142] PD142-1..4 |
| F2 | `fc1e57b` | R-6 跨午夜分组：首页归组缓存键 GroupsKey 加本地日期分量——旧键不含日期，跨午夜不重启时分组按昨日日期桶冻结（实时性） | [143] PD143-1..3 |
| F3 | `34a1ec7` | D-4 SVG 光栅队列看门狗：单作业 15s 超时即记 error 行、整只弃置 webview 重建、失败推进队列——旧形态单作业楔死（快照回调永不回）即整队停摆至重启 | [144] PD144-1..3 |
| F4 | `0be3d94` | D-8 图片失败重试：ImageLoadGate 加 `resetForRetry` 复位单点、ImageLoader.retry 经复位重走 load 本体、图片页失败面加 media.retry 点按重试。旧形态同键恒 .skip、失败在 loader 存活期内永不复位、图片页只有静态文案。不做自动重试（与视频 D-3 定案同口径）；ItemImageView 通用面不加手势（块面手势仲裁不动，编辑器图面经图片页获得恢复路） | [145] PD145-1..3（PD145-2 为宿主 swiftc 表驱动实跑） |
| F5 | `6be4adf` | E-4 线程面（升格）：备份导出/暂存校验/导入提交三整包重活旧形态在设置页点按里主线程同步执行（全篇解析 + 全部附件字节 + 整 zip 组装/换库 + reload），57MB 库冻结数秒。Library 加 `moment.backup` 串行队列 + 三异步入口（同步本体与签名/契约全保留，救援页同步导出不动）；设置页三点改异步消费、收口分支逐字不变回主线程执行；backupBusy 期间入口行禁用防并发重入。ErrBadge.add 补主线程收口（@Published 直改离主线程一律跳回再落，桥线程等既有后台投递面同受益） | [146] PD146-1..4 |
| F6 | `476d96e` | Diag 冷启：archives.json 全量解码旧形态在主队列首行日志时同步跑（帽 60 天 × 2000 条）。today 保持同步（入环即需、≤2000 条），archives 改后台解码 + 落地合并（冻结新归档暂存、落地按新→旧合并 + 60 截断 + 自动删除补跑）；freezeToday/applyAutodelete/persist 三变更/写出点先经 ensureArchivesLoaded 同步补完——persist 为 archives.json 唯一写出口，未载入绝不写盘清档由构造保证 | [147] PD147-1..3 |
| F7 | `251f8ba` | 准确性小批：A-2 字数改 Web/原版同源口径（见 §三）；C-7 lastEditTs 改落盘成功后推进；A-1 verifyStore 同回待删拆分 pending（Diag 行 + 桥 storePendingCount） | [148] PD148-1..3 |
| F8 | （Rust 批，见下） | C-2 纪元戳同事务：见 §四 | verify_rustweb §40 + storage/worker cargo tests |
| F9 | （Rust 批，见下） | K-2 导出原子落盘：见 §四 | verify_rustweb §41 + storage cargo test |
| F10 Swift | `6caa64e` | R-5 notes_get 加 editorDirty 在席分叉标；R-1 冲刷补 willTerminate/内存警告两源；K-4 attachmentData 抛错 logErrorOnce 留痕 | [149] PD149-1..3 |
| F10 Rust | （Rust 批，见下） | K-3 FFI 锁毒化恢复单点；C-5 导入迁移回执入 FFI 回传 | verify_rustweb §42 + ffi 契约测试 |

负对照口径：每组断言的检查逻辑对纯净 9a0e252 树（Moment-capsule-size）恰红、对本树全绿（PD142–PD149 与 §40–§42 均已双跑核验；PD146-2d、PD148-2b 为有意双绿的正对照/计数项，不作判别据）。

## 二、性能/响应性

### 2.1 首页滚动卡顿（用户 2026-11-30 09:41 实报，本维度第一优先）

**量化（今日 Diag 回读，proven）**：当天 STATUSBAR flip 行 179 条、appearance 行 18 条；最密 60s 窗 54 flips（09:37:42 起）、09:38 一分钟 43 flips；串内间隔 120–260ms、明暗交替（lum 0.14↔0.83，封面图穿带所致）。

**机制链（proven，代码面）**：HomeScrollProbe（KVO）→ ScrollOffsetSanitizer（0.5pt 死区）→ noteHomeScrolled（MomentHome.swift:2151-2155）每次发布即 `nav.scrollOffset` @Published 更新 + `engine.inputChanged()` → StatusBarEngine.evaluate()，滚动中约帧率触发；托管树布局回调 invalidate() → armSettle（CADisplayLink 48ms 节拍、0.8s 预算，续期只延 deadline——昨日 B-2 已修饿死）；带采样 StatusBarBandSampler 40ms 节流、缓存键仅 (bandH,width,style)，采样源为根容器 vc.view.layer（全应用图层树）以 CALayer.render(in:) 渲染 48×8 条带，≤25 次/秒恒在主线程。编辑器滚动探针同型。

**裁定约束（用户 2026-11-30 09:43）**：状态栏现行效果达标锁定——翻转判定与时机感知不许变；采样面优化只许行为等价（以 Diag flip 行序列作前后对账）、只许实现变便宜；达不到等价就不动、只入账。

**等价门评估（逐路线）**：
- 节拍对齐至 ≥48ms：改变采样时机与 GIF/动态内容帧的选择，flip 时机序列可变 —— 不等价。
- 采样降分辨率：改变条带均值，阈值附近样本可翻判定 —— 不等价。
- 采样移异步线程：对活图层树 CALayer.render 非线程安全 —— 不可用。
- 合并 evaluate 调用（滚动送达点去重）：armSettle 续期语义随之变（续期次数即 deadline 延展输入），时机感知可变 —— 本线无法自证等价。

**结论：状态栏面本线未动一行**（按裁定只入账）。唯一候选（滚动送达调用点合并 evaluate）附 A/B 协议：须由能装包的线在同一确定性滚动驱动场景下录制优化前后 Diag flip 行序列（时刻 + lum + 判定）逐行对账全等后才许落码；本线不能装包，故只登记协议不出码。单次采样渲染耗时 unknown（Diag 无计时行），仅有频次上界（≤25/s）与输出尺寸界（48×8）。

**滚动面其余热点（逐项排除/界定）**：
- 图片解码全在后台（loader global(.userInitiated) + 同键合流闸 + MediaThumbStore utility 队列；Diag 解码段 6–14ms 为后台段）—— proven 非主线程热点。
- DiagLog 单行成本小（1s 节流合并、后台串行写、快照值传递，昨日 G-13 已修）；但见 §五 C-6 的环挤出问题（证据面、非 CPU 面）。
- syncRowRegistry 只在行集签名变化时跑；首页归组有 GroupsKey 缓存（F2 后含日期分量）；行 body 非逐帧重算。ListView body 随 scrollOffset 发布重演算，现库 N=11 篇量级小（inferred）；行级派生（coverPair 递归/tags/summary stripMarkdown 链）非逐帧、缓存陈旧风险不值当动（昨日 B-1 入账维持）。
- 结论：滚动卡顿的可动面在本线已穷尽于上述锁定面与小量级面；若装机后仍卡，下一嫌疑序为 ListView body 重演算随篇数增长的曲线（须大库造数在 tree/真机量测，本轮 unknown）。

### 2.2 冷启

- 加载主链线程正确（proven）：Library.load 在 global(.userInitiated)，开库/listMemosJson/parse 全后台；首帧数据依赖不可延后。启动链无 libraryHash 调用（grep proven）。种子稳态跳过；backfill 支另付 2 次全量 listMemosJson（低频、可接受）。
- Diag archives 解码已脱主线程（F6）。publishMirror 主线程小项（refreshAttachmentNames/attachmentCount）量级小。哨兵 RMW 每启动 ~10 次、数百 B 文件，可忽略。
- 冷启分段真机量测三项 unknown：metrics_create_settle / diag_search "LAUNCH" / IMG ms 分布——审计时段桥回 app_offline（设备后台断连属设计）未取得；代码侧 Diag 行齐备，App 前台开桥后可直接回读，建议主线在下次装机验收时顺手取数。

### 2.3 编辑器输入

- 逐键成本 = 当前块 Marks.runs 扫描 + applySmartPrefixIfNeeded 早退扫描；快照/snapshotKey 只在爆发边界急切求值（proven，量级与单块长相关、非全篇）。
- persist 主线程全篇 encode：scheduleSave 0.6s 防抖后 Library.persist 在主线程做 flushedNode 重建 + 全篇 encode + FFI upsert + FTS trigram 删重插 + sort，量级 ∝ 单篇（纯文本 inferred 亚毫秒–数毫秒）。移后台涉及落盘序与删除链 flushNow 同步点，结构候选入账、本线不落（见 §六）。

### 2.4 搜索

- F1 已落：命中集 Set 化 + haystack 按 memosVersion 缓存。逐键无防抖（Binding 直调 library.search）——加防抖会改变结果呈现时机（行为变更），不落；单键成本已压到 FTS + 缓存串 contains 扫描。

### 2.5 图片面（全仓最健康，proven）

NSCache 96MB 帽、2048px 单图 ≈12.6MB、逐出计数留行；MediaThumbStore 512MB 帽/LRU 至 90%/utility 队列写 JPEG 0.82；prefetch 文档序去重 + 信号量 4 并发。MathImageStore（MomentMdViews.swift）与 SVG 同型无作业超时——SVG 面已落 F3，MathImageStore 侧登记待办（同型看门狗可复用其形态，本线未动以免与 MD 线交叉）。

### 2.6 主线程阻塞点普查（补遗）

- 备份三面已脱主线程（F5）。编辑器文件导入附件 `Data(contentsOf:)` 整文件读在主线程（MomentEditorView.swift:1717，中）——导入为用户点按低频路，本线登记、未落（改异步须动导入收口状态机，收益/风险比待主线排期）。
- 已排除面（核过线程）：附件打开写盘（global 队列）、BridgeOps 文件读、语言包加载、开屏 artwork 静态加载（一次性小）。

## 三、实时性与准确性

### 实时性

- R-3（proven，无缺陷）：落盘→界面/搜索刷新同步同拍（persist 内 touchMemos 同步 refreshSearchHitsIfStale），无「已落盘但界面旧值」窗；代价为搜索重算成本，已由 F1 缓解。
- R-4（proven，无缺陷）：待删再水化值键控 + 按剩余时长 re-arm、arm 时刻恒为原标记时刻，无误删/复活窗。
- R-5（中，已落 F10）：桥回读为内存镜像非编辑器活态——防抖窗内 notes_get 回落盘态、dirty 仅 editor_get_state 的 isDiverged 可见。已加 editorDirty 标。
- R-6（中，已落 F2）：跨午夜归组冻结。
- R-1（中，已落 F10 补全）：正文防抖 0.6s 窗此前仅切后台冲刷覆盖；前台猝死（终止/内存回收）丢最后 <0.6s 编辑。已补 willTerminate + 内存警告两源、同走 saveNow 单点。
- R-2（待裁，代码内已登记）：标题草稿不被任何冲刷连带 commit——MomentApp.swift 冲刷注释自认「维持手势返回才 commit 的现口径（审计待裁项 8）」。本线维持入账：commit 时机是交互口径裁定，非缺陷修复可自决。
- Web 双写纪元门：见 §四 C-2（F8 已落）。K-1（proven，设计内）：Web dual 两段写靠下次冷启对账收敛，属设计内半成品窗、非缺陷。

### 准确性

- A-2 字数（中，已落 F7）：**审计初判方向经 Web 源码复核后反转**——原版/Web 口径为刻意窄口径（rust editor model.rs `orig_char_count` 逐字对原版 editor.js:2454：只计顶层 paragraph 首叶子、去 \n、UTF-16 码元），原生旧实现以 isText 宽集（heading/todo/quote/callout/codeBlock 全入）+ 字素簇计数，同篇两端显示两个数。已改同源实现（paragraph 集 + 去 \n + utf16.count）。余差登记：原版只计首叶子，原生文本模型无叶子分段、按整段计——带行内标记的段落两端可差首叶子外长度；复刻该 quirk 需叶子分段模型，属口径裁定，待主线裁（本线倾向：整段计为更准数，不复刻 quirk）。
- A-1（低，已落 F7）：verifyStore 计数含待删篇、与可见篇数在待删窗内恒差 pending 数，曾可被误读为数据不一致。已同回 pending 拆分（Diag 行 + 桥 payload storePendingCount 新增字段，storeMemoCount 语义不变）。
- C-7（中，已落 F7）：lastEditTs 在 persist 函数头先行推进，序列化/库未开/写入三条失败路都冒充已编辑、污染备份新鲜度判定（设置页「超 7 天且有新编辑」提醒）。已挪至 upsert 成功后。
- A-5（proven，无缺陷）：搜索双向对账一致（FTS 覆标题 + plain_text；haystack 并集与可见 memos 求交剔待删；多词非连续子串双端同为不命中、非缺陷）。
- A-3（入账）：libraryHash 无缓存——构成 = FNV-1a 64 按 id 排序逐篇原文 JSON，每次调用全表读 + 逐篇 serde + FNV；调用面全为低频按需（Diag 页/verifyStore/桥恢复与对账），启动/落盘/击键/搜索均不调（子代理普查 proven）。加缓存若漏任一写路 bump 即陈旧、对账面失真，风险大于收益，不落。FNV 非密码学、仅对账用途，碰撞面登记不立案。
- A-4（入账）：docHash 双体系同名异物——桥侧为规范 JSON sha256（含 updatedAt，无内容变更的保存也变、expectedDocHash 写后须重读，工具注释已明示）；storage 侧为 FNV 逐篇哈希。改名波及桥消费方与既有对账口径，入账待桥线排期。
- A-6（入账）：封面派生 0.3s 窗——附件 MIME 表 reload 后延后 0.3s 刷新，窗内个别封面判图可翻转，manifestVersion bump 触发归组重算收敛。已知首帧窗、入账。
- A-7（入账）：时区口径全程 Calendar.current 本地时区（旅行换桶属设计）；导出文件名 GMT 为 Web 对齐口径。

## 四、完整性与可靠性（Rust 面）

- C-1（proven，无缺陷）：写入原子性逐路径全过——upsert/remove/swap（含隔离键同事务清）/sync/replace/put_attachment 均单事务；未设 WAL、DELETE 日志 + FULL synchronous 下原子性成立。
- C-2（中，已落 F8）：storage-worker 的 cmd_save_sync/cmd_import_library 旧形态先提交 sync/replace 事务、再独立 set_meta 两笔补盖 has_library 与 library_epoch——两笔间被杀即「内容新、戳记旧」：纪元门判旧强制 IDB 重迁；dual 下 IDB 镜像后写，窗内死亡可把最后一笔保存向下收敛掉旧值。根治：storage `sync_library` 加 extra_meta 参数（与 replace_library 既有同形），两 cmd 改随主事务同笔盖戳、补盖两笔整组退役。迁移路径（cmd_migrate）本就同笔盖戳、本次与之对齐。测试：storage 新测 stamped_sync_and_replace_are_atomic（一笔到位语义；insert 为 OR REPLACE、公开 API 无确定性中途失败注入点，整笔回滚由单事务构造保证）、worker 既有纪元测试改走一笔口径、verify_rustweb §40 锁补盖零残留。生产同路 wasm check 过（cargo check --target wasm32-unknown-unknown）。
- K-2（中低，已落 F9）：export_backup 整包组装后 fs::write 直写最终路径，写半被杀留同名残包：占导出保留 3 份名额、可被误分享（恢复时 validate 会拒、数据安全）。改同目录 .tmp 写 + rename 替换（tmp 名不入保留名序）；测试 export_backup_lands_atomically（残包被整包替换 + tmp 不留盘）。
- C-5（中，已落 F10 Rust）：迁移丢弃回传缺失——storage 文件路 import_backup 以 `_mig` 弃 MigrationStats（bytes 路回、文件路独缺），迁移剔除（gallery 无效条目/manifest 无效条目）对导入方不可见。改 import_backup 与 bytes 路同形回 (ImportStats, MigrationStats)；FFI 结果串并入 mig_changes/mig_dropped 两键（Swift parseStats 按键扫描、未知键自忽略；签名不变、UniFFI checksum 不动，契约测试为据）。导入 Diag 行（commitStagedImport 记原始结果串）自此带剔除数。
- K-3（中，已落 F10 Rust）：FFI 存储锁 15 处 lock().expect/unwrap 混用——任一持锁 panic 毒化后其后每次 FFI 调用跟着 panic、数据层整场死亡至重启。收口 lock_store() 单点毒化恢复（取回内部 Store 继续服务；rusqlite 事务由 guard drop 回滚、Store 无半态不变量）；helper 在非 export impl 块、不入 UniFFI 导出面。
- K-4（低，已落 F10 Swift）：attachmentData 的 try? 把 FFI 抛错（库故障）与无此附件（空 Data）同形吞没，故障在图片面伪装成解码失败且零留痕。改抛错 logErrorOnce 留痕、返回值口径不变。同族只读面（attachmentCount 回 0、libraryHash 回 "-"、refreshAttachmentNames 静默）为降级可见的便利读数，登记不改。
- C-3（proven，无缺陷）：附件写路径全集 = 原生三路（put_attachment / 导入 insert_attachment 随 swap 同事务 / 头像 meta）；Web 附件只落 IDB/OPFS 永不进 SQLite，无第四路。
- C-4（中，待用户裁）：孤儿附件——remove_memo/定删只删备忘行 + FTS，附件行无删除路径，export_backup 全表导出（storage 注释自认与 Web 口径一致），已永删备忘的图片字节进每份新备份。两条修法（定删按引用计数回收 / 导出改 referenced-only）都改备份内容与口径，须用户裁，本线不落码。
- D-3/D-4/D-8（昨日项）：视频失败面已随昨日批落 media.retry；SVG 看门狗 F3、图片重试 F4 已落（见 §一）。

## 五、Diag 证据面（完整性子项）

- C-6/B-6（入账，归主线裁）：图片面 register/unregister 每面 2 行 Diag（onAppear/onChange/onDisappear 触发）+ MediaDecode 非 Once 行、Drag 行、EditorModel 82 调用点——CPU 成本可忽略，真成本是 2000 环（用户 2026-11-28 裁定、双端同值）内证据被高频行挤出：图多长列表快滚一轮约千行量级（inferred）。但该组行是 UITest 采样取证的有意设计（EDT-63 定案依赖），降级与否属主线裁，本线只量化入账。另：普通行落盘 1s 节流 → 被杀前 ≤1s 普通行可丢（error 行与删除链 flushNow 即刷，口径已定）。
- G-13 救援页去 Diag 直观察半：子代理未单独复核（unknown）；落盘半 proven 已修（昨日）。

## 六、入账未落码清单（归属与理由）

| 项 | 归属/理由 |
|---|---|
| 状态栏采样面优化 | 用户 2026-11-30 锁定达标效果；各降本路线过不了等价门（§2.1），唯一候选附 A/B 对账协议，须能装包的线执行 |
| B-1 行级派生（coverPair/tags/summary） | 非逐帧、量级小；缓存化陈旧风险不值（昨日入账维持） |
| B-6/C-6 Diag 灌环降级 | UITest 取证有意设计（EDT-63），主线裁 |
| persist 主线程全篇 encode 移后台 | 涉落盘序与删除链 flushNow 同步点，结构候选、待排期 |
| 编辑器文件导入整文件主线程读 | 低频点按路，改异步须动导入收口状态机，待排期 |
| MathImageStore 作业看门狗 | 与 F3 同型，避与 MD 线交叉，待办登记 |
| A-3 libraryHash 缓存 | 陈旧风险大于收益（§三） |
| A-4 docHash 双体系改名 | 波及桥消费方，桥线排期 |
| A-6 封面 0.3s 窗 / A-7 时区口径 | 已知窗/设计口径 |
| C-4 孤儿附件回收/导出 referenced-only | 改备份口径，**须用户裁** |
| R-2 标题草稿冲刷 commit | 交互口径待裁（代码内待裁项 8） |
| A-2 首叶子 quirk 余差 | 口径裁定（整段计 vs 复刻原版首叶子），待主线裁 |
| K-5 天气网络失败无用户可见面 | 天气 i18n 线在飞、键与 UI 归其领地，后办归该线 |
| K-6 桥 settings_set_* 与用户同改一键后写胜 | unknown/低，无守卫需求证据，入账 |
| G-14 头像换图主线程全尺寸解码 + 重编码 | 头像门禁线领地 |
| 搜索逐键无防抖 | 改呈现时机 = 行为变更，不落 |
| 冷启三项真机量测 | 桥审计时段 app_offline 未取得（unknown），建议随下次装机验收回读 |

## 七、与在飞线的归属账

- 撤销重构（fix/undo-history-core，[137]）：编辑器历史/撤销面归其线；本线 F10 的冲刷补全只经 saveNow 现行单点、不碰历史语义。
- 单删闪退（fix/single-delete-crash，[141]）：首页 rows sync 呈现段归其线；本线未动行同步与删除链（F7 的 verifyStore pending 拆分仅为计数口径，与崩因无关）。
- 胶囊字形（[138]）、头像门禁（[139]）、天气 i18n（[140]）、Web 图片页缩放、0.9.79 组版：各自领地，本线未触；K-5/G-14 分别登记归天气线/头像线。
- 设置页点不动急修 + target-17 已合流 0.9.79（主线账），与本线无交叉（F5 动 MomentSettings.swift 备份段，与设置导航面不重叠；组版时若同文件冲突以三方合并为准，本线三处改动均为备份段内）。

## 八、验证账

- verify_ios.sh 全量（本树，终跑）：**897 ✓ / 6 ✗**。基线 9a0e252 为 871 ✓ / 6 ✗；新增 26 ✓ = PD142–PD149 八组（4+3+3+3+4+3+3+3）；6 ✗ 与基线逐字同集（ipa 不存在、Assets.car、开屏 light/dark JSON、语言包产物、SG49-4 无样本——全为本机无产物/环境红）；棘轮三帽（CNT=406/FLOOR=34/PRES=1408）未触发、未抬。零新红。
- 全量跑曾抓出一处真撞锁：F4 的 retry 默认参数使 MD64-4 的 load 双入口默认计数 2→3——已改显式传参补正（提交 `fix(image): retry 改显式传桶参`），旧锁逐字不动、终跑该项绿。
- 负对照：PD142–PD149 与 §40–§42 的检查逻辑对纯净 9a0e252 树双跑——本树全绿、基线恰红（个别有意双绿的正对照项已在 §一注明）。
- swiftc -parse：本线全部改动 Swift 文件逐个过（MomentLibrary/MomentHome/MomentSvgRaster/MomentImageLoad/MomentMediaDecode/MomentImagePage/MomentDiag/MomentSettings/MomentEditorModel/MomentDiagView/MomentBridgeTools/MomentApp）。
- Rust：cargo test（RUSTUP_TOOLCHAIN=1.99.0）——moment-storage 全套 + moment-ffi（契约测试含 23 项 checksum 逐项过，F8/F9/C-5/K-3 未动导出面）+ moment-storage-worker 4 测（纪元组含改判后的一笔盖戳口径），全绿；storage-worker 生产同路 `cargo check --target wasm32-unknown-unknown` 过。
- 本线共 11 笔提交（F1–F10 + F4 补正），不推送、不出包；组版与 tree 冒烟归主线。F5/F6 涉线程与 Diag 状态机，静态断言之外建议主线在 tree 冒烟时重点跑备份导出/导入与冷启 Diag 页两条真机路径。
