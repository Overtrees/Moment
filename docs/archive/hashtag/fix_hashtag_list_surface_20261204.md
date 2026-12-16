# 列表面 hashtag 根治线（fix_hashtag_list_surface_20261204）

> 状态：证据层记录——落码与定向验证已实证（proven，本报告各节标注口径）；装机判读归 0.9.117 合流批（判读法见 §七），未竟面如实登记于 §八。（结构治理标注，2026-12-02）

日期：2026-12-04。基点：release/0.9.116 尖 e0161370，分支 `fix/hashtag-list-surface-20261204`。起因：0.9.116 装机用户实报两则——① #标签不在首页列表面出现；② 精确复现（21:55）：编辑页斜杠菜单选「标签」→ 输入标签文本 → 回车，正文不渲染成胶囊（文本在、样式不在）。用户补史：卡面标签映射是此前已定需求、卡面此前能显示；指认回归源为「斜杠菜单去除 #标签项」一笔连带。本线按红线全面排查，两症同卷定性。

## 一、通读账（hashtag 全链四面，文件行号级）

**解析单点（双面同源、文本扫描、无数据标记）**：
- 编辑面扫描：`HashtagScan`（MomentEditorHashtag.swift:50-87）——`#` 起始、其后 ≥1 个标签字（alphanumerics ∪ `_` ∪ `-`、CJK 含于 alphanumerics）成段、任意位置无前置边界；与 Web `scan_tags`（rust/apps/web/src/list.rs:22）及卡面派生逐字同口径（该文件头注 :38-46 登记三面同源）。
- 卡面派生：`MemoItem.tags`（MomentHomeDerive.swift:225-252）——遍历全部段落块首子文本（`paraFirstTexts`，:205-223，只取每段首个子节点的 text、trim 非空才计）拼接扫描，去重保序、**上限 3**。Web `summarize_uncached`（list.rs:628-660）逐项同构（段落首子、take 3）。
- 数据面：标签以纯文本 `#值` 存于正文，无 mark/attrs 形态——HT236 定案「数据面零侵入」（MomentEditorHashtag.swift 文件头注），编辑胶囊是显示层属性（`.momentHashtag` 键 + 前景覆写），`Marks.runs(from:)` 不读此二键、正文与落盘逐字不变。

**编辑页胶囊链（HT236，0.9.114 落地）**：涂装两面——建串面 `HashtagPillPaint.apply`（MomentEditorText.swift:217，reloadContent 内、codeBlock 除外）+ 非编辑态刷新 `HashtagPillPaint.refresh`（同文件 :502，updateUIView 内，守卫 = 非组字 ∧ 非第一响应者 ∧ 非 codeBlock）；绘制面 `HashtagPillLayoutFragment` + 布局委托安装 `HashtagPillLayout.install`（MomentEditorText.swift:121，makeUIView；委托位被占则记 `EDIT hashtag layout delegate=0` 一次性 Diag 行）。成形时机设计：键入期恒字面，回车拆块 → 源块 nodeVersion 变 → 整串重建同拍涂装（reloadContent）；失焦/外部变更走刷新面。

**列表卡派生→渲染链**：`HomeCardDerivations`（MomentHomePerf.swift:247-322）有界缓存（键 = 篇 id + updatedAt + 清单版本 + 语言 + 本地日），未命中时对**落盘态视图**（`Library.persistedView`，MomentLibraryPersist.swift:239-246；账本 MomentPersistedLedger.swift 按落盘 doc 现建块）计算 Entry（cover/summary/tags/ago）。呈现点两处且仅两处：行卡 `titleRow`（MomentHomeGrid.swift:745-861，布局决定收口 `HomeTitleRowMath`，MomentHomeRows.swift:325-390——至多 3 枚、定额帧 + 等额水位配宽 + 实测宽预截断带 …）；方卡 `squareTags`（MomentHomeGrid.swift:476-532，前 2 枚 + `+N` 计数）。两面胶囊文本 = 标签值本体、无 `#` 前缀（2026-12-04 用户裁定，锁 [227] TH227），样式令牌同源（`T.glassLabelAccent` 字色 + `glassControl` 底/边、Radius.pill；字重 regular 一档随工厂两档口径）。行面统一经 `memoRow`（MomentHomeGrid.swift:660）与 `HomeCardRowView`（MomentHomeListRows.swift:958，内容闭包即 memoRow）。

**搜索/过滤消费**：core FTS 对 plain_text 子串/trigram 匹配（storage `hashtag_value_search_mapping` 单测锁：带 # 只命中真标签篇、不带 # 按值命中、改标签即时收敛）；原生应用层 `computeSearchHits` 子串同口径。搜索面不消费派生 tags、独立于呈现链。

**斜杠产出面**：`SlashCmds` hashtag 项 + `applyInlineSlash` 双臂（MomentEditorModelSlash.swift:484-527）——有选区在选区首插纯文本 run `#`、无选区插 `#`+种子文纯文本 run（不打 act 标记键、防第二格式）；`applySlash` 分发前清 slashBlockId（:588），回车劫持假设不成立（见 §三）。

## 二、定性（列表面）：三选一排除，断点 = 检测路缺失

任务书三选一（从未实现 / 派生层丢弃 / 渲染层未接）**逐项证伪**：派生（§一）在位且与 Web 同口径、渲染两呈现点在位且被全部卡形消费（行卡/方卡/图文卡逐路读毕）、派生输入（落盘账本）重建与加载同路。先行三线（restore / pill / no-hash）均以读码断言链通、端到端装机判读三度登记「未竟面」——**该链自 0.6.0 首页重做（553df429 起有 #标签芯片）以来从未在真机被判读过**。

本线坐实的缺陷（proven，代码级）：**列表面标签链没有任何检测路**——
1. 桥读面 `memoSummary`（MomentBridgeReadTools.swift:225）字段集无 tags：notes_list/notes_get 读不到卡面应呈的标签集；
2. home.row 注册面（MomentHomeListRows.swift makeRowEntry）状态键无 tags：UITest 面读不到行将呈的标签集；
3. 派生决策无 Diag 记行：`TitleRowDiagGate`（MomentHomePerf.swift:337）只在 tagAreaWidth > 0（有标签）时记行——**派生为空这一非事件在 Diag 里恒缺席**，违反红线第 9 条（非事件须能靠 Diag 读出断点）。

即：116 装机上「标签不出现」无法被任何既有工具判读到环——派生真值、输入形态（# 是否落在段落首子 run）、呈现三者皆无读面。本线用户的真实数据形态（其标签所在篇的块结构）因排查时段 app 处于后台离线（桥 notes_list 两度 app_offline，iOS 挂起断连属设计行为）未能实读，属未竟面（§八）——但检测路补齐后，一次桥读即可判别（§七判读法逐环对应）。

## 三、定性（编辑面）：二分落在渲染侧

用户二分（生成 = mark 未落数据 / 渲染 = 有 mark 不画）按现行架构改判：**架构上不存在 hashtag mark**——生成侧的全部产物就是正文纯文本 `#值`，用户实报「文本在」即生成已完成（proven：插入臂 §一读毕在位、产出形态与手输逐字同形）。断点必在渲染侧的**成形触发**，不在数据。

触发链代码层逐环在位（114↔116 diff 实证：MomentEditorHashtag.swift、MomentEditorModelSlash(Cmds).swift 零改动；MomentEditorText.swift 的 reload 门与 refresh 段逐字同构；splitBlock（MomentEditorModelBlocks.swift:416-483）无条件 bump 源块 nodeVersion；布局委托全仓仅 HT236 一处可写、无竞争占用）。剩余候选按证据分级：
- **inferred（最吻合）**：IME 组字提交不构成成形触发——HT236 报告 §七.9 自登记「拼音组字过程不误成形、桥景不覆盖 IME 组字面」为真机未验面，桥景 grades 明示「物理键投递与 IME 组字不在证据面」。中文输入的回车先被组字提交消费、不达拆块，成形须等下一次拆块或失焦刷新；用户复现路径（中文输入标签文本 + 回车）正落此面。
- **unknown（待 Diag 判别）**：失焦后 updateUIView 未达刷新段（可达性）。判别只需一组 Diag（§七）：复现后查 `EDIT slash hashtag`（插入臂）→ `EDIT split`（回车是否拆块）→ `EDIT hashtag form`（重建涂装）/ `EDIT hashtag pills`（刷新涂装）→ `EDIT hashtag layout delegate=`（绘制委托）——哪一行缺席即哪一环断，不必再猜。

## 四、用户补史假设核查：证伪（附部分成立说明）

- 「去除 #标签项」一笔的史实：原版 2026-11-17 v2.2.7「旧语法清理」删 7 项斜杠命令（restore_hashtag_20261204.md 考古，git `a40815f7^`），发生在重构前的原版代码、**不在本仓 git 史内**——本仓 `git log -S hashtag` 于斜杠两文件仅见恢复笔（2e3f51bb/5a20bbbf，2026-12-04 入 0.9.110）；原生/Web 斜杠表自重构起即无此项，不存在一笔「删除提交」可供回溯波及面。
- 波及面证伪：① 卡面派生与斜杠命令表、与原版 INLINE_MAP 均无关系（恢复线已 proven，本线通读复核一致）——删斜杠项不可能连带卡面；② 原版编辑面行内样式由 INLINE_MAP 承担、与 commands.js 斜杠项是两套机制——斜杠项删除不可能连带编辑渲染；③ 原生编辑面无标签样式的真因 = 重构未移植（HT236 定因「无解析、无涂装两层皆缺」），与斜杠史无关，已于 0.9.114 补齐；④ 116 现行插入臂完好（§一）。
- 部分成立：用户「此前能显示」的记忆与史实一致——原版双面俱全（INLINE_MAP 编辑样式 + 卡面芯片），原生卡面芯片自 0.6.0 在位、Web 生产现行在位；落差感来自重构期编辑面缺失（已补）与本次列表面不可判读（本线补检测路），非某笔删除的连带。

## 五、落码（本线：检测路补齐，呈现本体与扫描口径逐字不动）

1. **桥读面**：`memoSummary` 增 `"tags": item.tags`（MomentBridgeReadTools.swift）——三读面（list/search/get）调用点恒喂落盘态视图，桥读值即卡面派生同值。
2. **行面状态键**：home.row 增 `"tags"` 键（MomentHomeListRows.swift），经 `HomeCardDerivations.tagsJoined`（MomentHomePerf.swift 新增，与 `tags` 同点）读同一派生缓存——桥读即卡面将呈（逗号连接、无标签空串）。ListRows 体量锁逼压：状态键压至 6 行、连接逻辑收 Perf（997/1000）。
3. **派生非事件 Diag**：`HomeCardDerivations.entry` 计算点增记行——段落首子文本含 `#` 而派生 tags 为空时记 `HOME tagscan memo=<id> hash=1 tags=0`（warn；每篇每版本至多一行、常态零行）；MomentDiagCoverage home 模块同步登记 anchors/decision（`HOME tagscan`）、readout（`home.row#tags`）、mcp（`diag:HOME tagscan; scenario:home_card_tags;`）。
4. **桥景 home_card_tags**：新夹具 kind `.tags`（MomentBridgeUITestFixture.swift：段落「周末去爬山 #标签 好天气」+ 待办「待办里的 #待办标签 不入卡面」+ 段落「第二段 #旅行 与 #标签 重复去重」）；景 `UITestScenarioHomeCardTags`（MomentBridgeUITestHome.swift）断言三面同值 = [标签, 旅行]——行面状态键 / 派生本体（落盘视图 tags）/ 桥读面（memoSummary.tags）；待办标签不入集为负对照（期望集逐值相等、多一枚即红），跨段重复去重保序同锁。Driver 目录注册（MomentBridgeUITestDriver.swift，fixture .tags）。
5. **断言**：新组 [245] HT245-1..5（verify_ios.d/11 段尾，纯源码形态自动入静态段）锁检测路三件 + 景/夹具登记 + 派生单点负对照（首页族 `var tags` 定义恰一、第二扫描出现即红）；场景普查 want 集（[25] B25-U4a-1）同批增 `home_card_tags`（R51 改判、双向恒等不变）。

呈现规格（既有、本线未动，报告登记备查）：行卡胶囊在标题行右侧区、至多 3 枚、单枚按实测宽定额截断带 …；方卡标签行前 2 枚 + 超量 `+N`；文本 = 标签值本体无 #；令牌 glassLabelAccent + glassControl/R.pill。

## 六、数据四维（列表派生呈现面）

- **实时性**：派生为渲染时计算 + 内容键缓存（updatedAt 入键）——正文改标签 → updatedAt 变 → 缓存失效重算，列表重演即新集；本线三读面同读此缓存/同点派生，无第二时效面。
- **准确性**：三读面（卡 body / home.row 状态 / memoSummary）同出 `MemoItem.tags` 单点、且同以落盘态视图入算——呈现值 = 落盘真值的函数，无副本漂移；桥景三面逐值相等断言锁此。
- **完整性**：扫描去重保序、上限 3 与 Web 同口径；多标签不丢（上限内）不串（按段落序）；待办/标题等非段落块标签不入集为口径本身（与 Web summarize 逐项一致），非丢失——口径是否扩围属产品裁定（§八待裁项），本线不擅改。
- **可靠性**：派生为纯函数无失败面；异常形态（# 在口径外）不崩卡、回落为无胶囊，且自本线起有 `HOME tagscan` 记行可审计，不再静默。

## 七、装机判读法（0.9.117）

1. **桥景**：`uitest_run home_card_tags` → 三断言（row_tags_state / derive_tags / readface_tags）全过 = 派生→行面→读面全链通。
2. **用户真实篇**：app 前台时 `notes_list` 读目标篇 `tags` 字段——非空而卡面无胶囊 = 呈现面问题（回主线）；为空且正文有 # → 查 `diag_search "HOME tagscan"`：命中 = 其 # 在扫描口径外（非段落首子），按 §八待裁项处置；未命中且 tags 为空 = 正文 # 不在段落首子文本（notes_get 块回读对位）。
3. **编辑面**：按用户复现操作一遍后 `diag_search "EDIT hashtag"` + `"EDIT split"`：form 行在 = 成形已达（转绘制面查 delegate 行）；split 在而 form/pills 皆缺 = 刷新可达性断；split 缺 = 回车未达拆块（IME 消费面坐实，转触发面根治：组字提交纳入成形触发另线落码）。

## 八、未竟面

- 桥实跑（home_card_tags + 用户真实篇 tags 读数）：排查时段 app 后台离线未跑成，归 117 装机按 §七执行；本线落码的真机行为终判在此，不以静态绿冒充。
- 编辑面成形触发的 IME 面：定性为 inferred（§三），根治（组字提交成形触发）须待 §七.3 的 Diag 判别坐实后另线落码，本线不凭推断改编辑链（红线：定因未 proven 不落码）。
- 待裁项（产品口径）：标签扫描面是否由「段落首子」扩围（待办/标题/列表项、段落非首 run）——现口径与 Web 逐项一致、属已定行为等价面；用户若裁扩围，双端同改另线处理。
