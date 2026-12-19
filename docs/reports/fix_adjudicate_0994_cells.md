# 0.9.94 装机判读三格未决项裁定（fix/adjudicate-0994-cells）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 基线：main 95370fa2（0.9.94）；分支 fix/adjudicate-0994-cells；不出包、不推送，随 0.9.95 版车。
- 新组 **[195] AJ195**（[193]/[194] 已占）；verify 全量 **1090 ✓ / 0 ✗**（基线对照 1087 ✓，差恰为新组三项）。
- 结论速览：格一 = 采样器/应用帧率**配置面**定罪（量法侧修，产品未判）；格二 = **量法**（pin ∧ cover 并存、探针优先级遮蔽），产品无罪；格三 = **量法**（场景前提与归因法），产品增量机制真机逐值证成、无罪。三格修复全落被定罪一侧。

## 格一：bg_transition_flash 校准步节拍前提

**真机事实**（run d9168b4d）：步 1/2 绿；步 3 sampler_calibration 红，act `ticks=22 valid=22 pale=1 medianMs=16.7`。用户已确认**低电量模式没开**（主线补充证据）。

**裁定（分面）**：

| 面 | 结论 | 证据级 |
|---|---|---|
| 检出面（采样器能抓单 tick 缺口） | 成立 | **proven**——合成缺口被抓 pale=1 恰一份，检出构造（一 tick 摘盖）与绝对节拍无关 |
| 60Hz 节拍归因 | 采样器/应用帧率配置面 | **proven（源码构造）**——`BgFlashSampler.start()` 建 CADisplayLink 时未设 `preferredFrameRateRange`；全仓无 `CADisableMinimumFrameDurationOnPhone`、无 `maximumFramesPerSecond` 读数。iPhone 上拿 120Hz 须「plist 声明键 + DisplayLink 帧率范围申请」两者，旧形两者皆缺、系统钳 60Hz；低电量压帧已由用户确认排除 |
| 产品（背景呈现） | 未判 | 校准未过 → 后续轮次步未跑，pale=0 无权判读；本格不定产品罪亦不判无罪 |

**相位口径**（补充证据第二层含义，已入量法）：呈现面若跑 60Hz，实报 10–20ms 闪白恰约 1 帧（16.7ms）；采样与呈现同节拍时存在相位漏检。采样器申请 120Hz 后相对呈现为 2 倍采样——一帧级苍白横跨 ~2 tick，漏检消除；且校准的合成缺口在 120Hz 下宽约 8.3ms（< 一呈现帧），抓到它即证明亚帧级检出。

**修复（量法/配置侧）**：
1. `BgFlashSampler.start()` 单点显式申请 `preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)`（生产轮次与校准共用此单点）。
2. build-app2.sh 生成的 Info.plist 加 `CADisableMinimumFrameDurationOnPhone = true`（恰一处）。行为等价论证：该键只**允许**系统兑现客户端显式申请的短帧时长；全仓生产 DisplayLink（状态栏引擎/TreeWait/首页帧量测）均未申请帧率范围， cadence 逐值不变；widget appex 的 plist 同步脚本只回写版本两键、本键不传播（无 DisplayLink 的扩展不需要）。
3. 校准分判：`BgFlashSampler.Calibration` 回传 detected / rateOk 两面 + info 串（ticks/valid/pale/medianMs/**screenMaxFps**/requested——申请后实测与环境面同串留证）；校准步断言分立为 `sampler_detects_gap`（检出面、硬门）与 `sampler_rate_premise`（前提面，实际值带 `premise_met`/`premise_unmet` 前缀）。前提未满足时本步照红停跑（轮次不判读），但红在前提断言上、与 pale 检出（产品面）严格分开，不再长得像产品失败。旧揉合名 `sampler_calibration` 退役零残留。

**复判格（0.9.95 装机）**：bg_transition_flash 全景重跑——120Hz 环境下校准两断言全绿 + extend/fill 两形态双向多轮 pale=0 为门；若仍 60Hz（screenMaxFps=120 而 median 16.7 → 申请未被兑现、另行归因；screenMaxFps=60 → 环境面），断言须呈 premise_unmet 诚实标注、且 `sampler_detects_gap` 仍绿。

## 格二：cover_bucket_direct 步 3 读数 "pin"

**真机事实**（0.9.94 run 43c6e4af）：步 1 全绿（probe=cover、tone fd0100）；步 3 churn_materialized **12/12 绿**（双池隔离真生效、AJ 线修复证成），cover_survives_churn 红：act `pin`（期望 cover）。

**裁定：(a) 量法——pin ∧ cover 并存、探针优先级遮蔽。证据级 proven（源码构造）+ 并存的池半边待复判实证（见下）。**

- `MediaDecode.probeImage` 对**任何 lane** 都先查会话驻留层 pinImages、命中即回 `.pin`，之后才查 lane 所属池。pin 键 = `cacheKey(fid, blockMaxPixel=2048)`；封面探针键 = `cacheKey(coverFid, coverMaxPixel=2048)`——同 fid、同桶值 → **同串**。
- 步 3 时编辑器在席：EditorModel.init → `pinSessionBegin` 登记夹具篇 fid 集（含封面 fid bigFids[0]），收编（AJ 后读 .standard 池）+ 编辑器预热/面加载的 `notePinned` 把封面 fid 的块桶解码填入 pinImages——pin 对该键**必然 engage**（真机读到 "pin" 本身即此事的实证：probeImage 只在 pinImages 命中时回 pin）。
- 封面池半边：步 1 prime 已把该键写入封面池；prime→步 3 探针之间封面池的唯一写路（lane=.cover 的 `image(for:)`，仅首页封面面加载）不被触发（编辑器在席、首页封面面不加载），NSCache 无插入压力即无逐出——池内条目按构造存续。故真实状态 = **pin ∧ cover 并存**，探针先报 pin 只是优先级词表问题；断言问的「池驻留」被会话级保证遮蔽。
- 排除 (b)：若面真被逐出封面池只剩 pin，则步 3 期间须有封面池写压或内存警告级逐出——两者皆不在场（同上写路分析）；且步 1→3 之间封面池总成本恒为 prime 的单图（≈12.6MB / 96MB 上限）。

**修复（量法侧，产品零改）**：
- `MediaDecode` 新增 `probePoolImage(for:maxPixel:lane:)`：只读 lane 所属池、**不经 pin 层**（AJ195-2 锁其体内无 pinImages 咨询）。probeImage 本体与 loader 的 via 语义逐字不动（via=pin 对编辑器内图面仍是最强直达保证的如实读数）。
- 场景 `coverProbe()` 改经 probePoolImage（仍显式 `lane: .cover`，AJ194-2/CV188 既有锁不破）；新增 `coverPinEngaged()`（probeImage 的 pin 先行读数），churnStep 的 cover_survives_churn 实际值后缀 ` +pin` 报告并存态——断言通过条件仍是池驻留 == cover，pin 是附加保证、不替代池判读。
- 步 4/5 判读口径覆盖：returnStep 的 `cover_return_present` 同经 coverProbe（关篇后 pinSessionEnd 已摘该键 pin，池直读与旧读数等价）；`cover_return_via` 的 via 来自呈现层 probeImage 派生——关篇后 pin 已摘，面重载命中封面池 → via=cover 的机制链不变、不受本格修复影响。

**复判格（0.9.95 装机）**：cover_bucket_direct 步 3–5 全程——步 3 cover_survives_churn 须绿且实际值呈 `cover +pin`（并存实证；若池直读为 miss 则本裁定翻案为 (b)、转产品侧追池逐出）；步 5 cover_return_present / tone / via=cover 全绿。

## 格三：home_scroll_perf 步 7 增量重组（count=100）

**真机事实**（run 52f079af）：步 2 seeded=100 ✓、步 3 parse_count 123 + rows_sync_settled=**seen** ✓（两轮结转的真量测格证成）、步 4 fps=59.9 ✓、步 5/6 ✓；步 7 两红：pin_out act `facts=8/1 groups=8/10`、pin_back act `facts=8/0 groups=8/9`。

**裁定：量法 proven、产品无罪 proven。** 本线经桥拉同一 run 的 Diag 全窗逐行对读（组装行 + pin tap 行 + 种子源码），两行每个数字都被实现的设计行为逐值解释：

- **种子构成**（MomentBridgeScenarios 种子段）：`m.pinned = (i % 25 == 0)`（i=0/25/50/75 置顶）；「松针泉」针在 `i % 10 == 0`（恰 10 篇）。针集 ∩ 置顶 = {i=0, i=50}——**夹具首篇（ctx.fixtureIds.first = i=0）开局即 pinned**，且针集内另有一篇置顶。旧步 7 的心智模型（夹具未置顶、第一掀=置顶、第二掀=取消）与任一种子档都不符；count=0 档本步跳过（无夹具），此模型从未被验过（0.9.93 的「步 7 绿」是跳过绿）。
- **pin tap 记行实证**：步 7 窗内两掀为 `pinned=false`（1796104651086，取消置顶）→ `pinned=true`（1796104651230，置顶）——与旧模型恰反。
- **逐值对账**（facts=命中/未命中，咨询 = rest 篇的 facts() 调用）：
  - 段 1（搜索，行 …650961）`facts=8/0 groups=0/9`：针集 10 篇中 2 篇置顶 → rest 咨询 8 篇全命中 ✓；组 = 置顶组 1 + rest 八桶 8 = 9、首装全建（reused 0）✓。
  - 段 2（实为**取消置顶**，行 …651086）`facts=8/1 groups=8/10`：夹具带 persist 刷新的 updatedAt 重入 rest → 其事实恰 1 未命中（单篇粒度 ✓）；咨询 9 篇（8 命中 + 1 未命中）✓；组 = 置顶组（失夹具、成员变 → 重建）+ 夹具的 today 桶（新建）+ 其余八桶复用 → built 2、reused 8、total 10 ✓。
  - 段 3（实为**置顶**，行 …651231）`facts=8/0 groups=8/9`：夹具离 rest、事实不被咨询 → miss 0 ✓；咨询 8 篇 ✓；置顶组重建（built 1）、today 桶空消失、八桶复用 → total 9 ✓。
  - 即：实现在 123 篇规模下精确兑现 D2 机制（单篇事实粒度、只重建受影响组、未受影响组整组复用 8/10 与 8/9）；两红纯由断言的绝对期望（miss 0 / miss 1 绑死掀向）与错误初态假设产生。
- **附带量法缺陷（同格）**：桥景窗口锚在**步起始**（stepStart），步 7 三段共用一窗；旧形以绝对计数 `>=1/2/3` + `.last` 归因段行——步首的全量组装行（…642864，facts=0/114）也在窗内，段 1 的 `>=1` 在动作前已成立，本 run 靠搜索组装行先于读取落地才没读错行，属时序偶合（与 RA190 在 UITest 侧修过的同类病）。

**修复（场景侧，产品零改）**：
1. 归因改基线锚：每段动作前记 `assembleCount()` 基线、等 count > 基线后取 `.last`（与 RA190 动作锚同义、桥景侧就地实现，不动引擎窗口语义）。
2. 期望改状态派生：掀后读夹具实测 pinned 态，`expectedMiss = 掀后在 rest ? 1 : 0`（机制：persist 只刷新被掀篇一篇的 updatedAt，其事实被咨询 iff 掀后在 rest）；断言名保持不变（SD187-5 锁 `regroup_pin_back_facts_miss_one` 等三名在位）。
3. 复用断言改不变量：`reused >= total - 2`（重建只许发生在它离开的组与加入的组，built<=2）替代旧 `reused >= 1` 弱判——0.9.94 实测两段（built 2 / built 1）均满足且更紧。

**步 8（staged 等价）在 count=100 的判读补齐**：
- 本地源码审读（proven 范围内）：AJ 改判后步 8 真值 = `storageParsedItems()` storage 直读、断言为 id 序集等价（first == stagedFirstCount 前缀、final == 全量可见集），无任何与库规模绑定的绝对计数/容量假设；差集逐 id 量测（stagedFirstDiffIds/stagedFinalDiffIds）与镜像分叉量测（mirrorDivergenceCount/Ids）已在位。规模敏感面审读结论：无。
- 为何本轮不能在真机补跑：已发布 0.9.94 的场景在步 7 停跑、步 8 不可达，且场景无单步入口——步 8 的 count=100 真机判读只能随修复后的场景在 0.9.95 跑（非本线可代劳面，如实登记）。
- **可复判跑法（0.9.95）**：桥 `scenarios_run` 参数 `{"scenario":"home_scroll_perf","params":{"count":100}}`（嵌套 params、令牌绑全参数哈希、确认同 args）；读步 7 三断言（期望 miss 由场景按掀后状态自报）+ 步 8 三断言 + measurements 的 stagedFirstDiffIds/stagedFinalDiffIds（期望皆空集）与 mirrorDivergenceCount/Ids（分叉留证、非门）。

**复判格（0.9.95 装机）**：home_scroll_perf count=100 全程——步 7 三绿 + 步 8 三绿（差集量测为空集附读）。

## 验证账

- **真类型检**（AGENTS.md 立规）：3 个改动 Swift 文件（MomentBridgeUITest / MomentBridgeScenarios / MomentMediaDecode）逐个以 build-app2.sh **各自的 primary 编译块**原参数（swift-frontend -c、target/SDK/模块参数同构建）真编译，**零 error**。检具防假绿自检：对未改文件 MomentTokens.swift 临时植入类型错误 → 恰红（exit 1、报错定位准确），已还原。（注：借用首编译块参数时因 bindings 未入输入集出现的 `MomentLibrary` 假红已识别并改用各文件本块——量法自查记录在案。）
- **verify 全量**：本线 worktree 单趟 **1090 ✓ / 0 ✗，ALL PASS（[65]–[195]）**；未改基线 worktree（95370fa2）同法 **1087 ✓ / 0 ✗**——差恰为 AJ195 三项、本线零新增失败。产物新鲜度两项（ipa 时戳、产物语言包 md5）按历版口径以主仓 build 复刻 + 按当前 Web 源刷新 .app 语言包（构建的嵌入步骤）后通过；权威复核在 0.9.95 的 tree 真构建冒烟。
- **负对照**（[195] 组提取为独立 harness 逐格实测）：摘采样器帧率申请 → AJ195-1 恰红；coverProbe 回退 probeImage → AJ195-2 恰红；步 7 基线锚回退绝对计数 → AJ195-3 恰红；余项保持绿，还原后三项全绿。
- 改动面：MomentBridgeUITest.swift（采样器申请/校准分判/封面探针改读）、MomentMediaDecode.swift（+probePoolImage）、MomentBridgeScenarios.swift（步 7 归因与期望）、build-app2.sh（plist 声明键 +1 行）、verify_ios.sh（+组 [195]）。产品呈现/解码/归组代码零改。

## 0.9.95 装机复判清单

1. **bg_transition_flash 全景**：校准 `sampler_detects_gap` + `sampler_rate_premise`（premise_met）双绿为门；extend/fill 双向多轮 pale=0；若 premise_unmet 则按格一分面归因（screenMaxFps 附读）、不判产品红。
2. **cover_bucket_direct 步 3–5 全程**：步 3 churn 12/12 + cover_survives_churn 绿且实际值呈 `cover +pin`；步 5 present/tone/via=cover 全绿。
3. **home_scroll_perf（{"params":{"count":100}}）全程**：步 3 rows_sync=seen、步 7 三绿、步 8 三绿 + 差集量测空集附读。
