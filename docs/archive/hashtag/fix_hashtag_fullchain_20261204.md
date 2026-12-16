# hashtag 卡面映射全链根治线（fix_hashtag_fullchain_20261204）

> 状态：证据层记录——落码与定向验证已实证（proven，本报告各节标注口径）；装机判读归 0.9.117 合流批（判读法见 §七），未竟面如实登记于 §八。（结构治理标注，2026-12-02）

日期：2026-12-04。基点：`fix/hashtag-list-surface-20261204` 尖 6ec16d22（0.9.116 + 检测路补齐），本线在其上续笔。起因：用户答（22:15）其标签「都是单独一行段落」——整段仅一标签、在名义扫描口径（段落首子）覆盖内，列表不呈不能用口径解释；用户随即升级定性（22:21）：无论形态之争，标签的即时渲染到卡面的映射当前就是异常，要求全面排查、按红线根治、含数据四维逐维交代。本线分两阶段：阶段一形态核查（整段单标签对派生/缓存/呈现逐环走查 + 宿主实测），阶段二全链通读 + 四维落码。

## 一、通读账（全链五环，文件行号级；基点 6ec16d22 行号）

**环 1 · 编辑面成形（插入 → 触发 → 涂装）**：
- 插入臂：`applyInlineSlash` hashtag 支（MomentEditorModelSlash.swift:484-527）——有选区在选区首 `insertRun(b, at: s, run: ["text": "#"])`（:497，`#` 独立成 run、不打标记键）；无选区插 `#`+种子文单个纯文本 run（:518-527）。`insertRun`（同文件 :190-219）只切分插入、**不合并相邻 run**。
- 涂装两面（HT236）：建串面 `HashtagPillPaint.apply`（MomentEditorText.swift:213-228，reloadContent 内、codeBlock 除外、成形记 `EDIT hashtag form`）；刷新面 `HashtagPillPaint.refresh`（同文件 :496-510，updateUIView 内，守卫 = 非组字 ∧ **非第一响应者** ∧ 非 codeBlock、记 `EDIT hashtag pills`）。绘制面布局委托 `HashtagPillLayout.install`（MomentEditorText.swift:121；MomentEditorHashtag.swift:248-266，委托被占记一次性 Diag）。
- 触发面清单（成形只在两面发生）：① 模型操作 bump nodeVersion → reloadContent 重建（拆块/撤销/转换等）；② 失焦/外部变更后 updateUIView 刷新。**键入期与持焦期恒无成形面**（设计口径：编辑中不刷新）。

**环 1 续 · IME 组字提交路径定因（代码层 proven，取代前线 inferred）**：
- `shouldChangeTextIn`（MomentEditorTextCoordinator.swift:155-160）：守卫含 `tv.markedTextRange == nil`——组字期**一切**变更（含提交回车）在守卫处直接 `return true` 放行，永不达下方 `text.contains("\n")` 的拆块支（同文件 :252 的 `ed.splitBlock` 调用点）。即 IME 回车被组字提交消费、不拆块，属结构性事实非时序偶发。
- `textViewDidChange`（同文件 :376-420 基点行号）：组字期 early-return（模型冻结，F-01）；提交拍（首个 unmarked didChange）走全量同步（runs/text 重算 + onChange + 斜杠刷新 + 智能前缀）——**同步内容不含任何成形动作**。
- 提交后块仍为第一响应者 → 刷新面守卫（环 1）排除；未拆块 → 无 nodeVersion bump → 建串面不达。**结论：IME 提交拍是成形触发集的真空**——非 IME 回车（拆块→源块重建涂装）同拍成形、IME 回车恒不成形，两路不对称由此坐实。用户复现（中文输入标签 + 回车）正落此真空。

**环 2 · 存储形态**：纯文本 `#值`（HT236 数据零侵入，MomentEditorHashtag.swift 文件头注）；落盘单点 `BlockState.flushedNode`（MomentLibraryTypes.swift:262-300）——runs 未变保原 children、变则 `childrenFrom(runs:)`（:331-363）重组，**不合并相邻同标记 run**（仅 link 段重组）。故斜杠选区路径的落盘形 = `children: [{"text":"#"},{"text":"旅行"}]`（分段形），直打/占位路径为单 run 形。core 侧 Node 为类型化 serde 结构（crates/core/src/model.rs:190-240），children 逐项原样往返、无归一化合并——存储分段形在往返中恒定。

**环 3 · 首页派生（基点形态）**：`MemoItem.tags`（MomentHomeDerive.swift:213-248 基点）扫 `paraFirstTexts`（:188-207）——**只取每段首个子节点的 text**（与 Web `summarize_uncached`，rust/apps/web/src/list.rs:628-646 逐项同构：首子 + scan_tags + take 3）。`HomeCardDerivations`（MomentHomePerf.swift:230-360）有界缓存（600 条 FIFO），键 = `id|updatedAt|manifestVersion|语言|本地日`，未命中以**落盘态视图**（`Library.persistedView`，MomentLibraryPersist.swift:239-246，账本落盘 doc 现建块）计算 Entry（cover/summary/tags/ago）；派生为空且段落含 # 时记 `HOME tagscan` 非事件行（前线补齐、本线换基面，见 §五）。

**环 4 · 卡面呈现**：行卡 `titleRow`（MomentHomeGrid.swift:744-870）——`HomeTitleRowMath.layout`（MomentHomeRows.swift:348-390）：tags 非空恒有标签区（行宽半分定额、chipCap = w×0.25−2、等额水位配宽），无「有标题/摘要才挂」类附加条件；方卡 `squareTags`（MomentHomeGrid.swift:477-532）在两方卡 body 中**无条件调用**（:361/:433），tags 非空即呈前 2 + `+N`。呈现侧对整段单标签形态无任何附加门槛（走查 proven）。

**环 5 · 其他消费面**：`.tags` 在 app 内的消费方经 grep 穷尽 = 首页派生缓存 / 桥读面 memoSummary / home.row 状态键 / 桥景四处，无第五面；搜索走正文纯文本子串/FTS（前线报告 §一已载），不消费派生 tags，标签以纯文本形态被搜索覆盖、独立于本链。

## 二、阶段一形态核查（整段单标签逐环走查 + 宿主实测）

走查结论：呈现环（环 4）无缺口、缓存环（环 3 后半）无缺口（键含 updatedAt 毫秒级时间戳——`Clock.isoNow` 带 fractionalSeconds，MomentApp.swift:48-52，内容一变键即变）；**断点在派生取材（环 3 前半）**：首子取材对 run 分段敏感。以基点 `paraFirstTexts`/`tags` 逐字复制 + 最小桩在宿主 swiftc 实跑（9 例），结果：

| 形态 | children | 基点派生 | 期望 |
|---|---|---|---|
| 单 run 整段一标签 | `["#单独"]` | `["单独"]` ✓ | 命中 |
| 分段：# 独立 run | `["#"]["单独"]` | `[]` ✗ | 漏检 |
| 分段：标签中途截断 | `["#单"]["独"]` | `["单"]` ✗ | **错值呈出**（准确性 위반） |
| 首 run 空串 | `[""]["#单独"]` | `[]` ✗ | 漏检 |
| 段中标签单 run（前线夹具形） | `["周末去爬山 #标签 好天气"]` | `["标签"]` ✓ | 命中 |
| 整段一标签 + 尾随空格 | `["#单独 "]` | `["单独"]` ✓ | 命中 |
| 分段形居首块（标题位） | `["#"]["单独"]` + 正文段 | `[]` ✗ | 漏检 |
| 普通段 / 待办含 #（负对照） | — | `[]` ✓ | 不入集 |

分段形的在产路径（proven）：斜杠选区加 # → insertRun 独立成 run → flushedNode 以 childrenFrom 落盘不合并；其后若无同块键入/回车再派生（runs(from:) 枚举合并同属性段），分段形恒存。用户标签的具体存量形态因 app 离线未实读（§八），但「单独一行段落」+ 斜杠产出路径与分段形严丝合缝，且分段形下派生恒空/恒错——与用户实报全对。

## 三、落码（按根治理，三处）

1. **派生取材修复（环 3 根）**：`MemoItem` 新增 `paraPlainTexts`（MomentHomeDerive.swift）——全部段落块各自的行内文本子节点 text 顺序拼接（link 子节点不下钻，与首子口径的无下钻规则同向）；`tags` 扫描基面由 `paraFirstTexts` 换为 `paraPlainTexts`，扫描本体/去重保序/上限 3 逐字不动。`summary` 取材仍走 `paraFirstTexts`（Web summarize 预览口径逐字同构，不动）。修复后宿主实跑 11 例全过（原 9 例 + 多标签跨 run 例「去 #甲 和 #｜乙」→ [甲, 乙]、分段四标签上限例 → [甲, 乙, 丙]）。
2. **tagscan 记行换基面（环 3 检测面）**：`HomeCardDerivations` 非事件记行条件由 `view.paraFirstTexts` 换为 `view.paraPlainTexts`（MomentHomePerf.swift），与派生取材同面——旧基面下分段形态会令记行误触/漏触，修复后「段落含 # 而派生为空」恒同值判读；记行字符串不变。
3. **IME 提交成形触发（环 1 根）**：协调器增组字在途旗 `wasComposing`（MomentEditorTextCoordinator.swift）——didChange 见 marked 置位、首个 unmarked didChange 单点消费；全量同步后若本拍为组字提交且块非 codeBlock，对活 textStorage 调 `HashtagPillPaint.refresh`（纯属性写：文本/runs 零触、回读不消费此二键、数据零侵入不变；段集未变恒空转返 nil、无标签提交零记行零扰动；组字取消同路收敛），成形记 `EDIT hashtag commit-form <id> n=<n>`；真成形时同步把 typingAttributes 复位基准（防胶囊后键入继承前景色，与 reloadContent 同口径）。触发集由两面扩为三面（重建/失焦刷新/提交拍），IME 与非 IME 回车成形时点对齐。

**未采纳面（登记）**：落盘侧 childrenFrom 合并相邻同标记 run（存储规范化）——未做：run 分段是合法存储表示，编辑回读/导出/Web 渲染皆分段不敏感，唯一敏感者是派生取材、已在其根修复；在落盘单点动合并会波及 link 重组与历史快照面，收益不抵风险。Web 面同病登记见 §六。

## 四、数据四维逐维交代

- **实时性**：事件链在位且本线复核 proven——编辑保存 `Library.persist`（MomentLibraryPersist.swift:125-237）每次落盘必置 `updatedAt = Clock.isoNow()`（毫秒级）→ 更新内存镜像 → `touchMemos()` bump `memosVersion`（:297-298）触发列表重演 → 派生缓存键含 updatedAt、旧键即失效重算。不靠重进页面（列表在席时 persist 完成即收敛；编辑防抖 0.6s 为既有口径）。本线无新增时效面：取材修复只换计算输入、成形触发只动编辑面显示层。
- **准确性**：卡面呈现 = 落盘真值的函数——派生入算恒走 persistedView（账本落盘 doc），缓存键含内容版本（updatedAt 毫秒戳 + manifestVersion + 语言 + 日界），同键必同内容（persist 失败走 rollbackToPersisted 回落账本、不留分歧驻留，前批已证）。本线消除一类系统性错值：分段截断标签（「#单｜独」呈「单」）——取材修复后恒呈全文真值。
- **完整性**：多标签不丢不串——扫描基面换全段拼接后，跨 run 的标签不再丢（宿主例 10 实证）；去重保序、上限 3 与 Web scan_tags 逐项同构（宿主例 11 实证）；整段单标签三变体全命中（桥景 home_card_tagonly 锁）；删除零残留——标签自正文删除 → persist → 新键重算 → 派生集即不含（桥景 home_card_tags 的溶解面在编辑侧、卡面侧由键失效机制保证，判读法 §七含删标签复核步）。
- **可靠性**：派生失败确定性回落——派生为纯函数（无 IO/无抛错面），空集即无胶囊、卡面照常渲染（squareTags 空集呈空行、titleRow tagAreaWidth=0，两面走查 proven）；成形触发失败面收敛——refresh 段集未变返 nil 不写、组字取消同路空转、codeBlock 恒排除。Diag 有账：成形三面记行（form/pills/commit-form）+ 派生非事件记行（HOME tagscan）+ 布局委托一次性记行，DiagCoverage 同批登记 commit-form 决策行与 tagonly 场景（§五）。桥景可判读：三面同值断言（行面/派生/读面）双景覆盖。

## 五、断言与桥景（R51 同批）

- **新桥景 home_card_tagonly**（driver 注册、夹具 `.tagOnly`）：整段一标签分段三变体（首变体居首块 = 标题位负对照）+ 无标签段 + 待办负对照，期望集 [独行, 远方, 空首]（文档序恰满上限 3）三面同值逐值相等——少一枚/错一字/待办标签混入即红。场景本体 `UITestScenarioHomeCardTagOnly` 置 MomentBridgeUITestHashtag.swift（标签链场景族同置；MomentBridgeUITestHome.swift 已达体量锁 1000 行，不再入内）。
- **桥景 hashtag_pill_roundtrip 扩步**：步 7「ime commit forms pill」——真 delegate 链组字模拟（insertText("#") → setMarkedText("duhang") → insertText("独行") 提交），断言提交后**仍持焦**而成形（marks == [(0,3)]）+ 正文逐字 + `EDIT hashtag commit-form` 记行在账；步 8「ime commit plain no pill」负对照——无标签组字提交零成形、零 commit-form 行（按块 id 判别）。目录 grades 同步改判（IME 组字自「不在证据面」改为「同 delegate 链模拟在证据面」，物理键投递/真 IME 词库仍归真机）。
- **静态锁 [245b] HT245-6..9**（verify_ios.d/11 段）：派生取材与 tagscan 基面 / 成形触发三件（旗+刷新+记行）/ tagonly 景与夹具双登记 / DiagCoverage 登记 + IME 双步。负对照：基点 e0161370 与 6ec16d22 两树 grep 实证新符号（paraPlainTexts/wasComposing）恒 0、新组在旧树必红。
- **场景普查**：[25] B25-U4a-1 want 集同批增 `home_card_tagonly`（双向恒等不变）。

## 六、Web 面登记（同链同病，只登记不动码）

Web `summarize_uncached`（list.rs:628-646）与原生基点同病：首子取材对 run 分段敏感——原生斜杠产出的分段形文档若跨端（ZIP 导出导入）到 Web，Web 卡面同样漏检/截断。Web 侧修复口径建议与原生同：scan_tags 取材换段落行内文本拼接、summarize 预览取材保持首子。归 Web 批线处理，本线不动 Web 代码。

## 七、装机判读法（117 装机后，主线执行）

1. `uitest_run home_card_tagonly` → 三断言全过 = 整段单标签全链通（分段三变体 + 标题位 + 待办负对照）。
2. `uitest_run home_card_tags` → 既有三断言全过 = 常规形态不回归。
3. `uitest_run hashtag_pill_roundtrip` → 步 7 三断言（ime_commit_text / ime_pill_formed_focused / ime_diag_commit_form）全过 = IME 提交成形坐实；步 8 三断言全过 = 负对照成立。
4. 用户目标篇：`notes_list` 读其 `tags` 字段——非空且与正文标签逐值一致 = 存量分段形已被新取材治愈（无需改存量数据）；为空且正文段落有 # → `diag_search "HOME tagscan"` 应命中一行（口径外形态，如 # 在非段落块），按记行定位；未命中则 `notes_get` 对位块形态回主线。
5. 用户实测复核：中文输入一枚单独一行标签 → 回车（组字提交）→ 编辑页当场成胶囊（不再等失焦）；返回列表 → 该篇卡面即呈胶囊；删去该标签 → 返回列表 → 胶囊即消失（实时性/完整性人眼判读）。
6. Diag 时序对账（编辑面）：IME 输入标签后应见 `EDIT hashtag commit-form <id> n=1`；非 IME 回车应见 `EDIT split` → `EDIT hashtag form`；失焦刷新应见 `EDIT hashtag pills`——三面任一缺席即对应环断，报主线。

## 八、未竟面

- 用户目标篇的存量块形态未实读（排查时 app 离线）：其标签是否分段形由 §七.4 一次桥读判清；若判得其形态在段落外（待办/标题块），属口径问题、须用户裁扩围（双端同改另线），不在本线。
- IME 桥景为同 delegate 链的程序化组字模拟（setMarkedText/insertText）；真 IME（拼音候选词库、硬件键投递）的最终形态归用户真机终判（§七.5）。
- 桥景 home_card_tagonly / hashtag_pill_roundtrip 扩步的真机实跑归 117 装机（本线验证面 = 静态全绿 + 逐文件真编译 + 宿主派生实跑，见 §九）。

## 九、验证账

- 宿主派生实跑（基点逐字复制 + 最小桩，swiftc 6.4.2）：基点 9 例 4 红（分段漏检 ×3 + 截断错值 ×1）；修复后 11 例全过。
- 静态段 `verify_ios_static.sh`：**STATIC ALL PASS**（含新 [245b] HT245-6..9、[25] 普查 want 集双向恒等）。
- 改动 7 个 Swift 文件以 build-app2 第一遍原参数（187 输入、同 COMMON）逐个 primary **真编译零 error**：MomentHomeDerive / MomentHomePerf / MomentEditorTextCoordinator / MomentBridgeUITestFixture / MomentBridgeUITestDriver / MomentBridgeUITestHashtag / MomentDiagCoverage。
- 合流门 `verify_ios_merge_gate.sh`：**MERGE GATE PASS head=46d705cc**（三门全过：工作树干净 / STATIC ALL PASS / 文档门 §三一致性）。
- 体量：MomentBridgeUITestHome.swift 未触（1000/1000）；MomentBridgeUITestHashtag.swift 488 → 747（<1000）；其余改动文件均在锁内。
- 登记册逐册打勾：iOS 册——派生/呈现（本线主体）、Diag 覆盖册（commit-form/tagonly 登记）、桥景册（新景 + 扩步）、断言册（[245b] + [25] 改判）；Web 册——同病登记 §六（不动码）；文档册——本报告 + DOCS 索引再生。
