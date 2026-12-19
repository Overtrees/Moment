# fix_adjudicate_0993_cells — 0.9.93 装机判读三格未决项裁定 + 场景前提根治 + 聚焦 G3 补格

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 分支 `fix/adjudicate-0993-cells`，基线 main `35940cec`（0.9.93，build 120）。不出包、不推送，随 0.9.94 版车。
- verify 新组 **[194] AJ194**（[193] 为并行线 fix/bg-transition-flash 预占，组版合流时其段落先行、本组随后；累计 ALL PASS 行已列至 [192] 并加 [194]）。
- 结论分格独立：格一 = 量法前提，格二 = 产品罪（路由），格三 = 量法参考集口径（+ 一条沿挂 unknown）。修复只落被定罪一侧，被测机制的断言期望逐字不变。

## 格一：math_render_roundtrip 步 2（x_queued / x_ready / x_attach 红）

**裁定：量法前提未立 proven，产品无罪。**

- 机制（源码实证，MomentMathStore）：`entry()` 命中 `entries` 直接返回、不记行；`MATH queued` 只在入队分支记（每 tex 每进程恰一次）、`MATH ready` 只在 `finishCurrent` 收口记；`MD textgroup attach 0->1` 只在 Marks 承载的附件数变化时记（MomentMdViews.swap），暖缓存构建串直接含附件、承载直设 attributedText 无 swap。故同进程内 'x' 一旦被任一渲染暖过，步 2 的三条链事件**永不再次发生**——而同窗终态行（`MD build math=[x=ready] attach=1`、branch preview、FR 的 `EDIT focus revoke via=done`）全绿，终态机制本身正确。
- 暖源身份 = **unknown**：主线实查 'x' 的 queued/ready 行于 run 前约 44s（12:33:55）已各出现一次；本线桥查时 Diag 2000 行环已滚动、该两行不可复取（现环内 "queued" 仅剩探针唯一 tex 一行）。仓内无任何预热调用（mathPreheat 仅 OpsStep 登记、现无调用点）已排除「预热清单含 x」一源；用户开篇 / 他景渲染 / 同景前轮三候选不可分。修复不依赖暖源身份。
- **修复（量法侧）**：`MathImageStore.evictAllForTex(_:)` 新增（按归一化 tex 的 `|tex` 后缀摘全部落定 entries + 未起飞 queue 作业，在飞不摘、随其自然收口）；slashStep 步首（beginMdEdit 之前）摘 'x' 自建冷态。断言逐字不变，暖/冷两态口径恒等——锁的是成像链事件，前提由场景自建而非赌进程史。
- 步 4 / 步 7 本地可验部分（源码审读）：步 4（controlRest）读 peek 三态、期望 `=ready`，为**状态型**断言；步 7（autoclose）断言行面 math 状态 `x=ready` / `a=ready` + `EDIT delim` 动作记行（每次动作必记），均为状态/动作型，无一依赖冷路链事件 → 与暖缓存无关，本地判绿；装机终判随 0.9.94 复判全程跑（步 2 不再停跑后步 3–9 连续执行）。

## 格二：cover_bucket_direct 步 3（churn_materialized 8/12，产品断言 cover_survives_churn 已绿）

**裁定：产品罪 proven——池路由判据恒真，独立池隔离从未生效。**

- 机制（源码实证，MomentMediaDecode）：`laneCache(maxPixel:)` 以桶值分池，而用户定档后 `blockMaxPixel == coverMaxPixel == 2048`（清晰度平价为用户定档），判据恒真 → **全部 2048 流量实际共用封面池一口（96MB），共享池恒空**；`pinSessionBegin` 的收编又直读共享池变量 `cache`（块解码不在其中）→ 收编恒落空。fix_cover_bucket 的「独立池隔离」自落地起从未生效。
- 量化对账：夹具图 2048×1536、单张解码成本 12.6MB、整集 ≈151MB；共池容量 ⌊96 / 12.6⌋ ≈ 8 = 探针饱和值 8/12，逐值吻合。旁证（桥查当日 Diag）：`IMG cache evict` total=0、`IMG cover evict` 累计 32/64/96（全部逐出都发生在被当作共池用的封面池上）。驻留层上限 pinCostLimit=256MB 本可整集驻留——缺的 4 面是被块流量在共池内按 LRU 逐出、且收编无从捞回。产品断言 cover_survives_churn 之绿是共池下封面靠 LRU 新近度幸存，非隔离之功。
- **修复（产品侧）**：池身份显式化——新增 `MediaDecode.Lane { .standard, .cover }`，由消费面声明、贯穿 `image/store/diskImage/cachedImage/probeImage` 与 `ImageLoader`（`activeLane` 随 load 置下、publish/磁盘路同拍转发）；`laneCache(lane:)` 单点分池；`pinSessionBegin` 收编改经 `laneCache(lane: .standard)` 读块池；呈现面 `ImageItemView.faceLane` 与 `faceMaxPixel` 同点派生（coverFace → .cover）、三处 load 全贯穿；探针按 lane 只读所属池、命中层随 lane 派生（pin 先行不变）。场景侧 `coverProbe()` 显式传 `.cover`。期望/前提不改（12/12 即设计口径）。
- CV188 锁随机制改判（判据强度不降）：路由判据改锁显式 lane（`laneCache(lane:)` 按 Lane 分池、桶值分池判据 `maxPixel == coverMaxPixel` 全文件零残留、影子接入恰 4 = 写读三路 + 探针、探针单池读、faceLane 派生 + load 点恰 3、loader activeLane 贯穿）；改判沿革写入 [188] 组注。

## 格三：home_scroll_perf 步 8（staged 等价 17 vs 19）

**裁定：分期路径无罪 proven；参考集口径错位定罪 proven；差集上游事件 unknown（沿挂）。**

- 集合构成（源码 + 活态实读）：staged 路径输入 = storage（`listMemosJson`）单阵排序分段、id 唯一，act 19 = storage 可见数，冷启 Diag 行 `LAUNCH staged first n=19 / rest n=0` 与 `app_state memoCount=19` 互证。旧参考集由 `BridgeReadTools.allMemos`（镜像派生：memos + pendingDeletions 去重后的 raw 重组）再 parse，与被测路径**不同源**。run 时算术唯一解：raws 21 = 镜像 memos 19（其中 2 篇 raw 带 deletedAt 却不在 pendingDeletions）+ 待删 2；parse 可见 17。镜像 phantom 标记的上游事件（哪一写路径令镜像 raw 与落盘分叉）在 run 时不可复取（证据包只记计数、Diag 环已滚）= **unknown**，登记沿挂：步 8 修复后以镜像分歧量测留证，复现时按差集 id 追责。本线收官时活态已自洽（memoCount 19、pendingDeletionCount 4、不交叠、全集 23）。
- **修复（量法侧）**：步 8 真值源改 storage 直读——`Library.storageParsedItems()` 新增（与 reload/reloadStaged 同路：listMemosJson → parse；库未开/读失败回 nil、步骤如实判负不冒充空集）；断言附差集 id 量测（`stagedFirstDiffIds` / `stagedFinalDiffIds`，再红可定罪到具体篇与方向）；镜像口径降为量测（`mirrorDivergenceCount` / `mirrorDivergenceIds`，只测不断言）。
- **(b) seed count 真实驱动方式（本线查清，0.9.94 复判照此跑）**：`ctx.params = args["params"] ?? [:]`——count 必须嵌套在 `"params"` 下且为 JSON 数字；置于顶层键被静默忽略（分发层不校验顶层杂键），这正是主线以 count=100 传参未被消费的原因（非 CA 修复失效）。本线 dryRun 实测：`{"scenario":"home_scroll_perf","dryRun":true,"params":{"count":100}}` 成功签发令牌；错键被 `invalid_params` 拒。令牌绑全参数哈希（scenario + params），确认调用须原样重复同一 args。自证面：步 1 `measurements.tierCount` 即消费证据——先核它再信后续步。复判须以 count=100 真跑步 3（真量测）+ 步 8。

## 附带格 G3：删待投递聚焦请求的目标块后 focus 判读为空

**裁定：现无装机覆盖（静态锁 FR191-4 在位），本线补真机判读格。**

- 补法：UITestScenarioUndoRedo 末尾、closeStep 前新增 `revokeDeleteStep()`——用其既有 requestFocus 同式直置三元组（pendingCaretOffset / pendingSelectionLength / focusBlockId）于现行块序倒数第二段，先删末段作**负对照**（focusBlockId 仍在、无 revoke 行），再删目标段 → 同步断言 Diag 步窗内 `EDIT focus revoke <id> via=delete` + `focusBlockId == nil && pendingCaretOffset == nil` + 块已消失。全程同一步内同步执行（消费须经视图更新拍、不会中途介入，确定性成立）；目标动态选取、不与夹具文本耦合；不用 `ctx.markAction()`（RA190-2 锁恒 2 不破）。
- B25-7 定名豁免：驱动禁区原禁 `.deleteBlock(` 一刀切；G3 被测面即 EditorModel.deleteBlock 的删除同点撤销、无第二驱动路径可达（桥工具删块走库路径且与在席编辑互斥）。verify B25-7 改为：其余禁项不变，`.deleteBlock(` 仅许 G3 步段内恰 2 处（全文件计数 == 2 且段内计数 == 2，段外任一新增即红），豁免理由与边界写入锁注。

## 验证账

- **真类型检**（AGENTS.md 立规）：6 个改动 Swift 文件（MomentMathStore / MomentMediaDecode / MomentImageViews / MomentLibrary / MomentBridgeScenarios / MomentBridgeUITest）逐个以 build-app2.sh 原参数（swift-frontend -c、构建同款 target/SDK/模块参数、该文件作 -primary-file）真编译，**零 error**。
- **verify 全量**：本机单趟完整跑通 **1084 ✓ / 0 ✗，ALL PASS（[65]–[192] + [194]）** = 0.9.93 的 1080 + AJ194 四项。说明：本机 worktree 无当日构建产物，产物新鲜度两项（ipa 时戳、产物语言包 md5）以主仓 build 目录复刻 + 按当前 Web 源刷新 .app 内语言包（即构建的语言包嵌入步骤）后通过；产物内容类检查（Assets.car / 开屏向量 / 可执行）对真实产物执行。权威复核在 0.9.94 的 tree 冒烟（真构建）——与历版口径同。基线对照：同环境基线 worktree（35940cec 未改）跑 verify 的失败集与本线首跑完全同类（产物依赖 6 项），证明本线零新增失败。
- **负对照（逐格恰红，已逐一实测并还原）**：
  - 格一：摘 slashStep 的清仓调用 → AJ194-1 恰红（余三项绿）。
  - 格二：laneCache 路由回退为恒回共享池 → CV188 恰红（lane routing single point）。
  - 格三：步 8 真值调用改名失效 → AJ194-3 恰红（余项绿）。
  - G3：自 steps() 摘 revokeDeleteStep → AJ194-4 恰红（refs=1）。
  - B25-7 豁免边界由计数构造自证：段外新增任一 `.deleteBlock(` 即全文件计数 ≠ 2 而红。

## 装机复判清单（0.9.94 一并跑）

1. **math_render_roundtrip 全程**（uitest_run）：步 2 三断言（x_queued / x_ready / x_attach）绿 + 步 4 / 步 7 绿（本轮未及跑，本地已判状态型无暖缓存依赖）+ 步 3/5/6/8/9 续绿。
2. **cover_bucket_direct 全程**：步 3 churn_materialized 12/12 + 步 4（close）/ 步 5（return）绿（本轮未及跑）；判读旁证：`IMG cover evict` 不再随块洪流增长、收编行 pin begin 后块图经 pin 层命中。
3. **home_scroll_perf 以 count=100 真跑**（params 嵌套、令牌同 args 确认）：先核步 1 `tierCount` 消费证据，再判步 3 真量测 + 步 8 staged 等价绿；附读 `mirrorDivergenceCount/Ids` 与 `stagedFirst/FinalDiffIds` 留账（分歧非零即按 id 追镜像一致性沿挂）。
4. **undo_redo_roundtrip 含 G3 格**：g3_other_delete_keeps_request / g3_focus_cleared / g3_target_removed / g3_revoke_logged 四断言绿。

## 沿挂

- 格三 phantom 镜像标记上游事件 unknown：步 8 量测面已留证（mirrorDivergence*），复现时按差集 id 定罪镜像写路径，本线不预修。
- 格一暖源身份 unknown：修复与暖源无关，不再追。
