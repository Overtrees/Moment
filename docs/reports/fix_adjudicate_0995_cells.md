# fix_adjudicate_0995_cells — 0.9.95 装机判读两格未决裁定

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 线：fix/adjudicate-0995-cells（基线 main a1a41963 / 0.9.95），新 verify 组 **[196] AJ196**。不出包、不推送，随 0.9.96 版车。
- 结论速览：**两格皆量法（场景判据/前提）定罪、产品皆无罪**。格一的真机制（封面池同步直达）在同 run 内被池直读三度证成、run 后新鲜面首载即 via=cover；格二的开篇落定本身 ≲0.7s（今日 TRANSITION 全集旁证），超时源于判据等待一行构造上永不发出的日志。

## 格一：cover_bucket_direct 步 5 cover_return_via 红（act: disk）

### 现象（0.9.95 run b9ddc88c）

步 1 全绿、步 3 churn_materialized 12/12 + cover_survives_churn「cover +pin」并存证成、步 5 cover_return_present / cover_return_tone 皆绿，唯 cover_return_via 红：期望 via=cover、实际 disk。派单时的读法是「池里有货、回程面没吃到（加载键/路径错位）」——**经 Diag 时间线对读，此读法不成立**，真因在场景前提。

### 证据（run b9ddc88c 的 Diag 时间线，ts 为当日毫秒纪元尾数）

| ts | 行 | 含义 |
|---|---|---|
| …476595 | UITEST run begin run=b9ddc88c | 本 run 起 |
| …477909/…477918 | face register → IMG present fid=att-uitest-b0 **via=disk** ms=8 | 步 1 首载：封面池冷相首载经磁盘派生图回填入池（设计内路径，步 1 断言全绿） |
| …477970 | IMG pin begin n=12 | 步 2 开篇，编辑器会话驻留收编 |
| …478021–22 | 编辑器图面 via=pin 批量呈现 | 步 3 洪流真实发生 |
| …478643 | face **unregister**（cover:att-uitest-b0） | 封面面在会话期注销——churnStep 记 gone=true 的事实来源 |
| …478668 | face **register** | 面重注册；**其后至 run 终，该面零 load 行**（IMG present 全集对读） |
| …479206 | IMG pin end | 步 4 关篇收口 |
| …479253 | UITEST run end code=step_failed | 步 5 在此窗内读 via=disk 判红 |
| …479286 | face register + IMG present **via=cover ms=0 sync=1** | run 后新鲜面实例首载即封面池同步直达——机制本身在位且工作 |

### 裁定（量法定罪 proven / 产品无罪）

- 场景旧前提「注册条目消失 = 回首页必经新一轮 load」（文件头 ③ 注原文）**被证伪**：条目注销（…478643）后重注册（…478668），其加载器未发生任何新 load，步 5 读到的 hasImage/tone/via 恰为步 1 首载三值——`@StateObject` 加载器跨视图注销/重实现存活、图从未离面，via=disk 是**首载陈值**，不是回程 load 的路径。派单候选的键错位（fid/faceMaxPixel/lane）逐项对读皆同源（coverMaxPixel=2048、faceLane 与 faceMaxPixel 同点派生、首页两调用点皆 coverFace），且若真错位，步 5 的池直读断言（cover_return_present 内 coverProbe）不可能同歩为绿——**键/路径/lane 产品侧排除（proven by elimination + 同 run 三读池命中）**。
- 产品侧旁证：同 run 步 1/3/5 池直读皆 cover；run 后新鲜面首载 via=cover sync=1。封面池跨会话驻留 + 回程同步直达的机制 claim 在真实新 load 上成立。
- 已知量测边界（记录、不扩修）：若回程面在关篇 deinit 之前抢先重挂并经 pin 层 load（via=pin 的消散窗 load），新判据下归「无回程 load」分支不作 via 断言；池驻留由 cover_return_present 独立断言兜底，零闪的用户级事实不受影响。

### 修复（量法侧，MomentBridgeUITest.swift）

- via 分支键由「条目曾消失（gone）」改判为「**关篇后确有新一轮 load**」：returnStep 内立会话收口锚 `sessionEndAnchor()`（末个 IMG pin end 与末个 pin begin 配平后的 ts，揭示前先轮询等锚落定——pin end 记行可迟于 closeStep 返回）；`returnLoadVia(after:)` 取锚后首个 `IMG present fid=<coverFid>` 行的 via 为回程 load 权威账：有则必须 =cover（断言名 cover_return_via、强度不变），无则图未离面、via 不作断言（actual 如实记 first-load value，与原「面未注销」分支同口径）。
- churnStep 的 gone 记账（ctx.store["coverFaceGone"]）随前提退役整组删除（消费方普查：仅 churn 写、return 读两处，删后零残留，verify 锁计数 =0）。
- 文件头补 0.9.96 裁定注，旧 ③ 前提原文保留为沿革（注内明示证伪与改判）。

## 格二：home_scroll_perf 步 9 editor_settled timeout（run fea89a0c，count=100）

### 裁定（判据构造不可达 proven / 非开篇慢）

- `CREATE settle` 行的唯一发出点 `EditorModel.logCreateSettle()` 以 `traceCreateStart > 0` 为门；该戳只经 `Library.consumeCreateTrace(for:)` 在 EditorModel.init 按 id 认领，而 `Library.createTrace` 是**单槽**——只存最近一次 `create()` 的痕、认领即清（源码注释明言「普通打开零命中」）。
- 本景种子经 `lib.create()` 连铸 count 篇，槽内最终只剩**末篇**（fixtureIds[99]）的痕；步 9 开的是 `fixtureIds[count/2]`（第 50 篇）。count≥3 时被开篇与槽内痕 id 永不相等 → CREATE settle 永不发出 → 10s 轮询必超时。**与库规模、滚动后状态、开篇耗时全无关**——该步在 count≥3 的任何档位构造上不可能绿（此前 count=100 的 run 皆先死于步 3/7、从未抵达步 9，故首现于 0.9.95）。
- 开篇慢排除（inferred）：今日 TRANSITION kind=open 全集 27 行，build 0–8ms、anim 454–696ms，普通开篇 ≲0.7s 落定；fea89a0c 本身的步 9 开篇行已滚出当日检索窗、不可直接引（unknown 的部分仅此 run 内单值，改判后由 openMs 在复判中实测回填）。

### 修复（量法侧，MomentBridgeScenarios.swift 步 9）

- 落定判据改普通开篇的证据对：转场宿主的 `TRANSITION id=<id> kind=open` 行（每会话转场收口恰一行，与 UITest openStep 的 TRANSITION 等待同源同通道——BridgeEditorTools.open → requestOpen → pushEditor kind="open"）**且**在席登记 `EditorSeatRegistry.currentMemoId == id`，两面同至才算落定。
- `openMs` 量测口径不变（证据行 ts − 开篇起点）；失败 actual 分级为 timeout / seat only / transition only，不再把「判据不可达」与「真超时」揉成一词。断言名 editor_settled 不变。

## 收官账

- **真类型检**（2026-11-30 立规）：以 build-app2.sh 原参数（swift-frontend、COMMON 全量、70 文件列表）对两改动文件逐个 primary 真编译——MomentBridgeUITest.swift exit=0 / errors=0；MomentBridgeScenarios.swift exit=0 / errors=0。
- **verify**：新组 [196] 两锁（AJ196-1 via 改判、AJ196-2 步 9 判据）单独执行全绿；本机全量跑在本 worktree（无 build 产物）与基线主仓对照：可达区 ✓ 集逐项相同（968 ✓），红项两边皆为产物类（本 worktree 6 项产物缺失 / 主仓 2 项产物陈旧，同为 [116] 汇总门的环境红、与本线无关；基线独有 8 项 ✓ 皆产物内容检查）。[188]–[196] 位于 [116] 门后、本机不可达，全量绿归 0.9.96 tree 冒烟（与 AJ194/AJ195 同置位先例）。
- **负对照**（变异副本执行锁体，恰红可述）：① 格一机制键抹除（IMG present fid= 改字）→ AJ196-1 红、AJ196-2 绿；② coverFaceGone 残留复活 → AJ196-1 红；③ 步 9 TRANSITION kind=open 抹除 → AJ196-2 红；④ 步 9 字面等待 "CREATE settle " 复活 → AJ196-2 红。四变异皆只红目标锁。
- 改动文件：MomentBridgeUITest.swift（格一）、MomentBridgeScenarios.swift（格二）、verify_ios.sh（[196] 组）、本报告。产品代码零改动。

## 0.9.96 装机复判清单

1. **cover_bucket_direct 全程五步**（uitest_run）：步 5 cover_return_via 期望分支二选一如实落——(a) 面经新 load：actual 记「via=cover (return load)」；(b) 加载器存活：actual 记「no return load…first-load value」。任一分支 + 步 1/3/5 池直读 cover 皆绿即格一关闭；若 (a) 分支落 via=disk/raw 则翻案（回程 load 真走磁盘/原图 = 产品罪），按本报告证据链回查。
2. **home_scroll_perf count=100 全程**（scenarios_run，参数嵌套 `{"params":{"count":100}}`）：步 9 editor_settled 绿 + **openMs 落值回填本报告**（预期 ≲1s 量级；若 openMs 显著大于 TRANSITION anim 口径或步 9 仍超时，先看 actual 分级——seat only / transition only / timeout 三分定责）；步 10 footprintEndMB 与步 1–8 既有断言不退。
3. 顺带：cover 步 3「cover +pin」并存、scroll 步 7/8（基线锚归因、staged 等价）维持绿，作为两格修复未伤既有判读的旁证。
