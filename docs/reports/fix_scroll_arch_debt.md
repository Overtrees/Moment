# 滚动架构债三项根治（fix/scroll-arch-debt）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 分支：fix/scroll-arch-debt（worktree Moment-scroll-debt），基线 main 465d0c7e（0.9.90），随 0.9.91 车；不推送、不出包。
- 来源：fix_home_scroll_perf.md §7 架构债登记 D1/D2/D3（D4 场景段顶、D5 封面不在本线）；用户 2026-11-30 21:37 批准「都做」，含 D1 呈现时机裁量授权（本线未用：呈现时机不变，只换计算路——见 D1 节）。
- 红线对表：改前通读三面全文（Library 搜索段/reload 链、Home 归组段、场景 homeScrollPerfSteps）；行为等价以构造论证 + 场景逐值对照锁；不打补丁（全扫/全量重装/全量 parse 三个本体替换，非消费方绕行）；无新文件（避 build 接线与覆盖普查认领面扩大）；尾巴：旧全扫算法保留为场景对照源（有消费方——场景电池，非孤儿）、旧整量 reload 保留（其余调用方不变量依赖，非兼容层）。

## D1 搜索未命中线性扫 → 候选验证制

### 病灶（proven，源码定罪）
computeSearchHits 的补充扫描段对全部已加载备忘逐篇 haystack(of:).contains(needle)：haystack 本体已被 audit F1 缓存化，但扫描本体每击键 O(全库文本) 主线程同步；FTS 只覆盖标题+正文，卡片 meta/attrs/url 靠补充段——未命中针（如生僻词组）FTS 回空、补充段必全扫且零产出，规模档下单键扫 MB 级文本。

### 根治（MomentLibrary.swift）
- 倒排索引：searchIndexUnigram [Character: Set<id>] + searchIndexBigram [String: Set<id>]，以 memosVersion 为代、首查惰性全建（ensureSearchIndex，一次/代，O(全库文本) 与旧首扫建 haystack 缓存同量级），此后逐键只付候选验证。
- 增量收窄：searchNarrow 账记上轮（针，结果集）；新针以上轮针为前缀时，候选 = 上轮完整结果集（子串单调性：含新针 ⇒ 含旧针 ⇒ 旧轮必命中——旧轮完整性由补充 contains 保证，与 FTS 无关）。
- supplementalCandidateIds(needle:)：收窄优先；否则单字查 unigram、≥2 字查 bigram 交集（任一 gram 无帖即空集）；空针回 nil（全集，保旧 contains("") 恒真语义）。
- 逐篇仍以原 haystack.contains 复验、结果按 memos 序组装——与旧全扫逐项等价（构造论证：真命中必含针的每个字符与相邻字对 ⇒ 必在候选内；假阳性由复验全滤）。
- 耗时账：lastSearchPath (ftsMs, scanMs, candidates=实际验证篇数)，经 searchPathSuffix 并入 search() 命中/零命中行与 refreshSearchHitsIfStale 刷新行——未命中路成本从此有判读面。
- 旧算法逐字保留为 computeSearchHitsFullScan（场景等价电池对照源，产品路径不走；verify 计数锁 LIBRARY 恰 1 处 = 仅定义）。

### 呈现时机裁量
授权可改异步/增量呈现——未用：候选验证把单键成本压到候选量级后，同步呈现的结果一致性与现行逐值相同，无须引入异步呈现的竞态面。此为裁量结论，非未做。

## D2 归组全量重装 → 两层增量

### 病灶（proven，源码定罪）
GroupsKey 门（memosVersion/manifest/hits/lang/day）任一变即 assembleGroups 全量重跑：逐篇 bucketDate 分桶 + 逐组 MemoGroup.init（内含逐篇 hasImageShape 封面探针）。搜索逐键、单篇编辑都触发全量——O(全库) 乘击键频次。

### 根治（MomentHome.swift）
- GroupFactsStore（@StateObject 引用盒，与 GroupsCache 同形态）：per-memo 桶事实，内容键 = (createdAt, updatedAt, 清单版本, 本地日)，四者未变即命中；groupBucketKey 自原局部 bucket 抽共用单点（桶口径无第二实现，H1 边界注释随迁）。事实账超库量两倍时按现行 id 集修剪。
- 组签名复用：GroupSig = 成员 id 序 + 成员 updatedAt 序 + 清单版本 + 语言；MemoGroup 的全部派生输入（成员集/序、清单内容经版本门、标题经桶键+语言门）皆为签名函数 ⇒ 签名一致整组复用、init 不重跑；只重建受影响组。MemoGroup.init 本体不动（避撞他线锁），其构造点收口为 group() 单点（verify 计数锁 HOMEF 内 MemoGroup( 恰 1）。
- 等价前提：备忘内容突变必经 Library persist 刷新 updatedAt（全写点不变量，togglePin 注释与 verify [10] 已锁此机制）；组序 = 扫描遇见序、组内序 = 库序，构造保持不变。
- 量测行：HOME groups assemble ms= facts=hit/miss groups=reused/total（有真实重算或 ≥2ms 才记，防搜索逐键刷屏）；已登记 DiagCoverage home 条目锚。

## D3 冷启全量 parse → 分阶发布

### 病灶（proven，源码定罪）
load() 经 reload 整量 parse（JSON 本体解析 + 全篇 makeItem + 排序）后才首次 publishMirror——首帧被全库 parse 墙钟顶住，规模档下线性增长（0.9.89 真机 13 档 parseMs 7.2ms 为小档读数，1000 档未测、按线性外推为本债登记依据，见诚实标注）。

### 根治（MomentLibrary.swift）
- parseStrict 重构为 parseRawArray（本体 → 原始字典阵 + 隔离数）+ makeItem（单篇映射逐字迁出）+ rawMemoOrder（与 memoOrder 逐项同源；Swift 稳定排序 ⇒ 分段拼接与整量逐项等序）。parseStrict 改组合壳（parseRawArray + map makeItem + memoOrder 排序），既有消费方口径不变。
- publishMirror 自 reload 提炼为发布单点（登记序/待删重建/toast 收起逐字不变），加 mirrorPublishGeneration 代次计数。
- reloadStaged：排序后首 48 篇（stagedFirstCount）建 Item 发布 → onFirst（主队列 FIFO 在发布块后）承接首帧收尾（launchMark/didLoad/看门狗解除/launchDone/首启 notice）；余篇后台续建后 finish 整量发布——代次基线在 onFirst 块内主队列读取（GenBox），窗口内被整量发布顶替则自弃记 skipped 行；未被顶替则合并发布（窗口软删以现行待删登记为准、窗口编辑以镜像版本为准、按全序单阵分流保序）。completion 承接全量收尾（LAUNCH reload ok/快照回填/BOOT snap/指令刷新/SMOKE 行/timing）。
- 两段记行 LAUNCH staged first n= ms= / LAUNCH staged rest n= ms=（已登记 DiagCoverage library 条目锚）。
- 窗口语义（明示）：publishMirror 以传入 marked 重建待删登记，第一段窗口内 rest 段待删登记暂缺（回收页该窗内少列），finish 以全集补齐；发布纯镜像面不动盘面，窗口内进程终止下次冷启整量重 parse 自愈。
- 其余 reload 调用方（只读进入/重试/导入/桥恢复）依赖「主线程返回即镜像一致」不变量，不分阶、原样保留整量 reload。
- 落码期自查抓修三处：① finish 若在主线程同步执行会抢在基线块之前 → 改恒异步派发 + 桥入口整段派发后台队列（与 load 同级 global 队列），FIFO 协议与调用线程无关；② 合并初版以「可见阵+待删阵」遍历打乱交错序 + 字典 uniqueKeysWithValues 遇重复 id 崩 → 改全序单阵单趟分流 + uniquingKeysWith first-wins；③ 提炼 publishMirror 时把 PendingDeletionCore.registrationOrder 拆行、load 收尾把 LAUNCH reload ok 字面拆段——各撞 DC120-1/LW117 普查字面，产品侧改回单行/连写（不迁就锁、是字面连写本就更利于检索）。

## 断言与场景

- verify 新组 [183] SD183（6 锁）：D1 索引在位 + 全扫计数（LIBRARY 恰 1/BSCEN 恰 1）；D1 耗时账记行面；D2 两层增量在位 + MemoGroup( 计数恰 1；D3 分阶在位 + load 接线 + 整量 reload 保留；场景三步断言名逐一锁；新记行锚已登记覆盖清单。置位：[183] 置于旧 [116] 汇总门之前（门后在本地环境红下不可达，[162] 先例）；文件尾汇总仅末行加 [183]，两行止于 [116] 的汇总未动。
- 场景 home_scroll_perf 新增三步（grades 不动）：
  - D1 等价电池：6 针（松/松针/松针泉/绝不存在的词组qxq/的/空）逐针 computeSearchHits vs FullScan 数组恒等；未命中针 candidates == 0（旧口径恒为全库篇数）。
  - D2 增量步：搜索变成员集后组装行 facts miss == 0；togglePin 离 rest 后组装行 miss == 0 且未受影响组 reused ≥ 1（组总数 ≥3 时）；切回后 facts miss == 1（单篇粒度活证）。
  - D3 分阶步：reloadStagedFromBridge——onFirst 时 memos == 全量 parse 排序前缀段的可见子集（逐 id）；completion 时 memos 与全量 parse 可见序逐 id 相等；窗口内 staged first/rest 两行在位。
- 负对照（本地实跑，各恰红一项、余全绿，还原后复绿）：
  - NC-A computeSearchHits 内加一行全扫调用 → SD183-1 恰红（LIBRARY 计数 2）。
  - NC-B assembleGroups 内加一处 MemoGroup 直构 → SD183-3 恰红（构造计数 2）。
  - NC-C 摘 DiagCoverage 的 LAUNCH staged rest 锚 → SD183-6 恰红。
  - NC-D reloadStaged 整体改名 stagedReload → SD183-4 恰红。附记：首轮 NC-D 用后缀改名（reloadStagedNC）未红——grep 前缀子串锁对后缀改名不敏感，锁的真实防线是「分阶路径被移除/替换」类回归（整体改名/删除可锁），此强度边界如实登记。
  - 迁移锁的咬合证据：SR75-2/LW117/DC120-1/AU127-6/PD143-1/GR163 六锁在本线落码后、迁移前于全量 verify 实测全红（见下「锁面迁移」），迁移后全绿——锁对结构漂移的捕获已实证。

## 锁面迁移（如实登记，请组版复核）

本线结构提炼撞红六个既有锁，逐一按「锁意图不变、锁面随单点迁移」处理，全部在 verify_ios.sh 内加了沿革头注：

| 锁 | 撞因 | 迁移 |
|---|---|---|
| SR75-2 | 发布段自 reload 局部闭包 publishMirror 提炼为方法单点，双路派发字面变 | grep 字面改判 publishMirror(visible: + async(execute: block)，段锚不变 |
| LW117 | load 的 reload 工作点改判 reloadStaged | 工作 token 改判 self.reloadStaged(lib:（同位置、同在 global 派发后）；reload ok 括号行产品侧改回连写 |
| DC120-1 | registrationOrder 被提炼时拆行 | 不迁锁——产品侧改回单行字面 |
| AU127-6 | parseStrict 的 map 本体迁出 makeItem，派生随迁 | 取段锚改判 makeItem，判据（derivedId/UUID 零残留）不变 |
| PD143-1 | 新增 Facts.day 与 GroupsKey.day 同名字段撞「var day: String 恰 1」计数 | 不迁锁——产品侧字段改名 dayKey |
| GR163 | load 段尾锚 try self.reload(lib: lib) 失效（python 取段抛错、整组红） | 段尾锚改判 try self.reloadStaged(lib: lib，段序判据不变 |

## 前后对比与诚实标注

- 本地 verify（基线 465d0c7e 同机同法）：首轮 954 ✓ / 12 红（6 环境红 + 6 撞锁红）；修复批后 968 ✓ / 6 红——6 红与基线环境红同集（ipa 不存在、Assets.car、开屏向量 ×2、语言包产物、SG49-4 样本缺失，皆因本 worktree 无构建产物，tree 冒烟带产物跑时不成立）。[183] 在全量内 6/6 绿；DC181 普查另行独立抽段实跑 OK（门后组本地被汇总门截断，普查段单独验证）。
- 本机无 swiftc：Swift 类型检归 0.9.91 tree 冒烟（cargo test + verify + 构建）；本线本地只做逻辑复审 + grep 级自查——与 0.9.89/0.9.90 两次「线本地 parse 级自检之漏」同型风险已明示，组版时以 tree 冒烟为终检，本线不得以本地 verify 绿冒充可编译。
- 三档真机对比（13/100/1000）留 0.9.91 装机格：home_scroll_perf 复跑读 searchCandMiss/searchHitMs/searchMissMs（D1）、HOME groups assemble 行（D2）、LAUNCH staged first/rest + 冷启格（D3）；本线不以本机数冒充真机数。
- 分级：机制与等价构造 = proven（源码 + 论证 + verify 锁 + 负对照）；场景三步的真机判读 = 未跑（待 0.9.91 装机）；真机性能收益幅度 = unknown（待装机三档复跑回填）；D3 登记依据中 1000 档 parse 外推 = inferred（登记时未实测，装机格补）。
