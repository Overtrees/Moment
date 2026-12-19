# 首页滚动顿感全面排查 + 规模化调优（fix_home_scroll_perf）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 任务：用户 2026-11-30 19:47 明令（与图片骨架线同规格：先量测后动刀、归因分级、真实路径帧指标收官）；19:50 纠偏（采样不作根因、带下变色效果锁定只许行为等价实现更优、根因须顿帧当窗直接证据）；19:51 扩围（规模才是本题：13/100/1000 三档五项量测 + 全链 O(n) 普查 + 架构级消解乘积项）；19:54 立标（原生每一项不得低于 Web，低于即缺陷、不许以原生效果开脱）。
- 基线：main 6d87de28（0.9.87）；worktree `Moment-scroll-perf`，分支 `fix/home-scroll-perf`，三笔：551a3a6f（量测+结构根治）/ 66f3b7f0（场景）/ fa8c8235（构建+断言）。本报告为第四笔（未提交，见 §8 拦截说明）。
- 与 fix/img-skeleton-audit 线并行：该线已收官（e871440c）——其 proven 定罪（块图 96MB 缓存池在 2048 桶下仅驻留 8–12 张 < 图篇工作集 12–16 张、首帧只认内存命中）在本线报告 §5 交叉引用；该线登记的「首页封面 P2 缺陷」（封面同池无驻留、滚回闪占位；根治 = 封面专用小桶解码独立批）明确待本线收官后派，与本线 §5 的解码桶观察同向。本线对图片缓存政策零改动（只量不改，任务书口径）。

## 1. 量测先行交付（已落地、长期留存）

新文件 `MomentHomePerf.swift`：

- **ScrollFrameMeter**：CADisplayLink 逐帧关账。滚动会话由 `noteHomeScrolled` 单点自动起臂（真手指与程序化驱动同路），静默 1.2s 收口。产出：
  - 会话行 `SCROLLPERF session src=finger|drive frames= gt16= gt33= max= p95= peakWork= buckets …`；
  - 长帧行 `SCROLLPERF frame ms=<帧时> <各桶本帧累计> unattributed=<残差>`（>25ms 逐帧、每会话上限 20 行防灌 2000 环）。
- **帧内工作分桶 ScrollPerfBuckets**（顿帧当窗归因面）：候选工作项在自身执行点计时入桶——
  `publish`（距顶量发布，MomentHome.noteHomeScrolled）/ `rows`（listRows + rowSyncSignature 派生，ListView 两包装点）/ `card`（卡派生缓存未命中段）/ `sbEval`（状态栏 evaluate 全程，MomentStatusBarEngine）/ `sbSample`（带采样 bandStrip 全程，MomentStatusBarPixel）/ `imgMain`（图片送达主线程段，MomentMediaDecode.deliver）。
  帧构成 = 相邻 vsync 间隔内各桶累计；间隔减桶和 = 未归因残差（SwiftUI 差分/CA 提交/渲染服务器/系统），如实标 `unattributed`。
- **HomePerfMemory**：phys_footprint 量测（规模档驻留读数面）。

纪律对齐 19:50 纠偏：采样器只是 `sbEval`/`sbSample` 两个待量测桶，**本线未预设其为根因、未改其任何判定/时机/节流**；其占比由首跑帧构成判读，若确有占比，cure 方向（消除代价来源或移出关键路径、保带下实景变色效果）另立批，A/B 判据已备（§6 的 flip 序列账）。

## 2. 顿帧归因与定罪分级

| 主张 | 级别 | 证据 |
|---|---|---|
| 乘积项 A：滚动每帧送达 → ListView 全 body 重演（行阵派生 O(rows) + 签名 join O(rows) + 组形映射随之） | **proven（机制）** | SwiftUI `@ObservedObject` 对象粒度订阅语义 + 源码结构：`nav.scrollOffset` 为 NavState 的 @Published，ListView 观察 NavState 且 body 内含 listRows/rowSyncSignature/groupShapes 派生链。其帧时占比由 SCROLLPERF 的 rows/publish 桶首跑给数（占比数值本身标 inferred 待首跑） |
| 乘积项 B：每行每次物化 liveMemo 线性扫 O(N)（行数 × 全库） | **proven（复杂度）** | 源码实读：`library.memos.first { $0.id == id }`，listRowView 每卡行调用 |
| 乘积项 C：卡面派生（封面全树递归探针 / summary 的 stripMarkdown 全规则链 / tags 字符扫 / ago 每次新建 DateFormatter）每卡每次渲染重算 | **proven（复杂度）** | 源码实读四处本体与全部渲染调用点（两卡形 + metaRow + squareTags） |
| 状态栏带采样是顿帧根因 | **unknown（不成立为结论）** | 仅相关性线索（滚动期它也在跑）；单次成本与帧占比待 sbSample/sbEval 桶首跑当窗构成。本线只装量测（§1），判定面逐字未动（SP175-8 锁） |
| 玻璃合成（统一 16%）的滚动合成成本 | **unknown** | 渲染服务器侧成本，应用内不可直接计时，归帧残差 unattributed；无证据不动它 |
| 图片解码面（块桶 2048 vs 首页呈示 ~1080px、约 3.6× 像素量） | **inferred（成本方向）+ 交叉 proven** | 桶值源码实读（MediaDecodePolicy）；驻留面 proven 结论归骨架线（96MB 池 < 工作集、已以会话驻留层根治编辑面；首页封面 P2 已由该线登记） |

## 3. 根治三件（已落地，行为等价）

1. **订阅粒度拆分**：距顶量自 NavState 的 `@Published var scrollOffset` 拆为独立对象 `HomeScrollOffset`（NavState 改 `let scroll` 持有）；页眉 + 搜索胶囊抽为子视图 `HomeFloatingHeader`（新文件 `MomentHomeHeader.swift`，本体逐字迁入；只观察 scroll 对象 + nav/library/FontHub/langStore；FocusState 经 Binding 注入，辞焦/置焦经闭包回 ListView 具名入口）；两个 compact 迁移 Diag 钩随页眉迁入（观察值只在该树内变化，行文不变）。效果：滚动帧的重演面收敛到页眉小树，ListView body（含全部行派生）退出滚动关键路径。
2. **liveMemo 索引化**：`MemoIndexStore` 随 memosVersion 懒重建 id→MemoItem 字典，O(1) 查（id 唯一，字典值即线性扫首命中，逐项等价；构造与既有 memosById 同式）。
3. **卡面派生有界缓存** `HomeCardDerivations`（帽 600 FIFO）：键 = id + updatedAt + manifestVersion + 语言 + 本地日（失效面与 GroupsKey 同构成；ago 为日粒度口径——四分支只依赖日界/语言/时制，日键入键即等价）。未命中时计算本体逐字复用 MemoItem 既有函数（coverPair/summary 双变体/tags/ago），输出逐值不变；命中为字典读。调用点：两卡形封面、metaRow、squareTextCard、squareTags、图文标题区（SP175-5 锁：卡面 coverPair 直调零残留，余 2 处为定义 + 自检锚快照读）。

**视觉等价声明**：本线零呈现值变更——页眉布局/度量/材质逐字迁移；派生输出由同一函数计算；索引返回同一对象；状态栏判定与采样逐字未动；分桶为纯量测。故首页像素检查挂账不受影响，无「改变渲染结果的改动」需单列上报。

## 4. 规模量测景 home_scroll_perf（第十七景）

注册于场景库（write scope、高危两段、参数 `count` number 可选）：

- 种子（count>0）：gcFixture 同路（create→改 title/blocks/createdAt/pinned→persist→登记）；分布 = 置顶 i%25、图篇 i%100<45（gallery 每三取一、双 fid）、正文 1–3 段（同原生正文语料 ×2）、针词「松针泉」每十篇、标签每五篇；createdAt 散 400 天；图片为场景内 UIGraphicsImageRenderer 新铸真实 JPEG（1200×900 色块阵列）共享 fid（≤100 档 12 张 / 1000 档 24 张，解码真实、铸造成本有界；fid 只属本 run，收尾经定删漏斗回收 + 卫生三分对账同其余写景）。
- 量测步：全量 parse 实测（镜像 raw 重组 FFI 同形 JSON → Library.parse 计时 + libraryBytes）→ 首帧落定（rows sync 行时差，代理口径）→ **定距定速滚动**（承载 UIScrollView 直查、6000pt 上限、900pt/s、16ms 一拍经 KVO 真值路径送达；帧量测器强制会话取 frames/gt16/gt33/max/p95/peakWork + 全桶账 + **STATUSBAR flip 序列账 sbFlipSeq**）→ 搜索两针（命中/未命中/清除，library.search 同步计时）→ 开篇（BridgeEditorTools.open + CREATE settle 时差）→ phys_footprint 三段（起/种子后/滚动后/收尾）。
- 分级（注册表 grades 诚实锁 SP175-7）：frameMetrics=proven（程序化口径）、gestureFeel=unknown（真手指手感不冒充）、coldLoad=inferred（parse 段实测 + 当次 LAUNCH 行；种子档真冷启须夹具驻留重启，与本景收尾清理互斥——协议：主线若需此格，以 count 档跑景后不收尾的专用构建另行安排，本线不造假数）。

## 5. 全链 O(n) 普查（逐条销账）

| 操作 | 复杂度 | 触发频度 | 处置 |
|---|---|---|---|
| scrollOffset 发布 → ListView body 全重演 | 每帧 × O(rows) 派生 | 每滚动帧 | **已消解**（§3.1） |
| listRows 派生 + presentMark 签名 join | O(rows) | 数据变更时（写/搜索/展开） | 保留（低频）；rows 桶在账 |
| rowSyncSignature（shownRows join） | O(rows) | body 求值时 | 同上（与 listRows 同频） |
| liveMemo 线性扫 | O(N)/行 | 每行每次物化 | **已消解**（索引 O(1)，重建 O(N)/版本） |
| 卡面派生四件 | O(块×文本)/卡 | 每卡每次渲染 | **已消解**（有界缓存，§3.3） |
| 归组 assembleGroups + hasImageShape | O(N×块) | memosVersion/searchHits 变（含搜索逐键） | 保留观察：版本失效才重装；搜索后首帧成本由景判读，超限再立增量归组（债 D2） |
| Library.search 子串扫（未命中篇 haystack.contains） | O(全库文本)/键 | 每击键、主线程、无防抖（呈现口径定案） | 量测入账（景 searchHit/MissMs）；架构债 D1 |
| 冷启 reload（listMemosJson + parse） | O(总字节) | 每冷启一次 | 量测入账（parseMs + LAUNCH 行）；超限再立分片（债 D3） |
| persist | upsert O(1) + sort O(N log N) + 版本 bump | 每写 | 保留（写频低；种子步实测 seedMs 在账） |
| 封面解码桶 2048（呈示 ~1080） | 3.6× 像素/图 | 每图首解码 | 只量不改（骨架线辖区；其 P2「封面小桶」独立批待派，与此观察同向） |
| 首页封面预热 | 无（预热仅编辑器） | — | 交叉骨架线 P2 登记（同上批） |
| 状态栏 evaluate + bandStrip | evaluate O(1) 级 + 采样 = 根图层树离屏渲染/次 | 滚动送达 + 落定节拍（48ms） | 只装量测（sbEval/sbSample 桶）；行为未动；占比待首跑 |
| DiagLog 记行 | O(1)/行（1s 节流落盘） | 全程 | 保留；注：种子/清理在 1000 档产 O(N) 行（环 2000 会滚动覆盖早期行，判读以景 measurements 为准） |

## 6. 规模预算表 + 原生 vs Web 对照表（首跑回填）

量测键已全部就位，数值由合流后首跑回填（本线不编造读数）：

| 项 | 原生 13（count=0） | 原生 100 | 原生 1000 | Web 100 | Web 1000 | 读数来源 |
|---|---|---|---|---|---|---|
| 冷启/全量加载 | LAUNCH 行 + parseMs | parseMs | parseMs | firstFrameMs（含导入） | 同左 | 景 measurements / 探针 PERFWEB |
| 首页首帧落定 | firstFrameSettleMs | 同 | 同 | firstFrameMs | 同 | 同上 |
| 滚动 gt16/gt33/max/p95 | frames 账 | 同 | 同 | drive.gt16/gt33/max/p95 | 同 | 景强制会话 / 探针 rAF |
| 搜索命中/未命中 | searchHitMs/MissMs | 同 | 同 | searchHit.ms/Miss.ms | 同 | 同上 |
| 开篇 | openMs | 同 | 同 | openMs | 同 | 同上 |
| 内存驻留 | footprint*MB | 同 | 同 | heapMB（Chromium） | 同 | 同上 |

判读门（19:54 立标）：原生任一格低于 Web 同档即按缺陷定级回本线，不许以玻璃/采样等效果开脱；flip 序列账（sbFlipSeq）供状态栏若后续立 cure 批时跨版逐行对账（判定/时机全等才许落码）。

Web 对照探针：`tests/probe_scroll_perf.mjs`（仓内探针惯例形态，node --check 通过）——同分布夹具 ZIP（960×720 PNG 本探针合成、zipStore 同式、#file-import 导入同路）、定距定速 scrollTop 驱动 + rAF 分布、搜索键入落定、开篇点按、performance.memory。跑法（Simular Box）：构建 Web dist → `python3 tools/serve_headers.py dist <port>` → `node tests/probe_scroll_perf.mjs http://localhost:<port>/ 100` 与 `1000` 两档；引擎默认 Chromium headless shell（仓内口径），`PERFWEB_ENGINE=webkit` 可切 Playwright WebKit（box 须装 webkit 构建，缺失即报错退出不静默换引擎）。注：box Chromium 与用户设备 WebKit 引擎不同——对照的方向性结论按 inferred 用，终判以设备 WebKit 跑数为准（探针已备 WebKit 开关）。

## 7. 架构债（如实列，不以现库小略过）

- **D1 搜索子串扫**：未命中篇逐篇 haystack.contains，每击键 O(全库文本) 主线程同步。1000 篇 × 篇均正文约 0.5–1KB → 单键扫描量 ~0.5–1MB 量级（景 searchMissMs 给实数）。改造候选：① 子串扫移后台 + 结果回主线程（完成时机变化，须与「不加防抖」定案一并裁）；② haystack 建 trigram 索引（core FTS5 trigram 有先例）。待首跑数 + 用户裁。
- **D2 归组全量重装**：版本/命中集一变即 O(N×块) 全量重装 + 分区探针；搜索逐键触发。增量归组（按篇增减）为正解但改动面大，先由景的搜索后帧账判读是否立项。
- **D3 冷启全量 parse**：O(总字节) 单趟全量解析 + 全量镜像发布；1000 档 parseMs 若 >1s 再立分片解析/懒加载债。
- **D4 场景引擎 120s 段顶 × 1000 档**：种子同步步（2 upsert/篇 + 全表 sort）+ 收尾逐篇验净（softRemove+commit+allMemos 回读/篇）为引擎口径成本，首跑以 seedMs 与总时长判读；若超顶，批量夹具通道另立，不在本线改引擎。
- **D5 封面解码/驻留**：归骨架线 P2（封面专用小桶 + 驻留），待本线收官后派，本线只交叉引用。

## 8. 验证状态与拦截说明

- 本地 verify_ios.sh：**962 ✓**，余 6 红全为无构建产物类环境红（ipa/Assets.car/splash/语言包/签名工具，与基线同集）；本线改判面全绿：B27-2（十七景）、B67-6（高危十一）、DT46-6（构建集合对账 + FontHub 名集）、PD73-1（棘轮未增——[175] 在 [73] 组后不入存量）、F30 组（CAP30 改读 HHDR、F30-2 双文件 12 点普查、F30-4/10/11/12/17/22 改判）、HM65-2、R31-3（六文件合计）、HB91/FW94/SF116/CA133/CP138（胶囊段改读 HHDR）、E47-8/X50-7/SB-2/TS95-7（遍数 64）。
- [175] SP175 八条：因汇总门后本地环境红不可达全量直跑，**隔离直跑 8/8 ✓**；负对照三例实跑恰红（liveMemo 线性扫回加 → SP175-4 红条件成立；gestureFeel 改 proven → SP175-7 锁失效；页眉 scroll 观察改名 → SP175-3 锁失效）。
- 构建接线：build-app2.sh 两新文件入 61 份名单 + home 遍补登 + 各自 primary 遍 + 链接行，全文件出现数恒 64（脚本自验 + DT46-6 集合对账在本地 verify 内实证通过）。
- **tree 全量 smoke 未跑**：bundle 已送 tree 且远端 fetch/worktree 已建（/tmp/moment-sp @ fa8c8235），其后 exec 结果触发运行时安全检查拦截——按拦截口径，本线未在 tree 上执行构建/测试，**须用户批准后由主线在 tree 跑 `smoke_ios.sh` 全量**（预期：cargo 不变、build-app2 全遍编译即 Swift 类型面终检、verify 全绿含 [175]）。
- 本地无 Swift 工具链（/data 已随 VM 替换丢失），swiftc 级自检未能本地执行，同归 tree smoke 一趟。

## 9. 合流注意（主线组版时）

- 基线 6d87de28 与现 main（0.9.88，5c0eca07）差：0.9.88 已入两景（bg_apply_instant、math_render_roundtrip）与三组（[175] BA175/[176] MR176/[177] LA177）。合流时：**本组 [175] 顺延 [178]**（组头沿革已预注）；**B27-2 注册表计数 17→19** 且 id 集增两景；**B67-6 高危计数按两景声明复核**（若两景皆 containsHighRisk 则 11→13）；构建遍数 64 以 DT46-6 集合对账为准（0.9.88 若未增新文件则 64 不变）。
- 车次：不推送、不出包（任务书口径），随主线后续车；装机首跑格 = 三档各跑一次 home_scroll_perf + 真手指滚一段后桥读 SCROLLPERF 行（finger 源）+ 与 Web 两档对照回填 §6 表。
