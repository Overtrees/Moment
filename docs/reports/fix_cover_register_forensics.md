# 第 6 步三版同红纠正线：封面登记真机路径取证（fix_cover_register_forensics）

- 分支 `fix/cover-register-forensics`（自 main b6ef782a），乘 0.9.101 / build 128。
- 起点缺陷：`media_content_convergence` 第 6 步 `cover follows new-fid update` 在 0.9.99、0.9.100 真机两轮同签名红（第 1–5 步全过）：关编辑器后 8s 窗内封面只有 `cover:att-uitest-ga` 登记（×2，另有一篇用户备忘封面登记），`cover:att-uitest-gd` 从未 register、`cover_newfid_yellow` 实读 none；清理段却有 `unregister instance=cover:att-uitest-gd`（无先行 register）。
- [210] 的 R1（rowSyncSignature 补封面源键）/R2（HomeCardRowView 自观察 + liveMemo）静态断言全过、真机此格行为零变化——本线第一性任务：解释分叉（R1/R2 在 step4→6 真实时序里跑没跑、输入为何），断点以真机 Diag 实证后才落根治码。

## 一、分叉定性（真路径 vs 场景路径，代码面 + 桥读对账坐标）

用户 2026-12-01 22:30 手验：真机手动换图后首页封面**跟随**——与场景第 6 步三版同红冲突。桥读两窗 Diag 对账（主线）：真路径 proven 成立（真实篇 22:08:06 replaceImage 新 fid att-1f457846-3fe → 22:08:14.530 回首页登记批 register 同 fid、后续反复 present via=pin）；产品级「封面不跟随」判读撤回。本章答：两路在哪一步分叉、余问在哪一格。

### 1. 共用面（非分叉，逐条代码证据）

| 面 | 真路径 | 场景路径 | 判 |
|---|---|---|---|
| 换图入口 | 选图 sheet 回程：`putAttachment(fid, data, name: pname)` → `editor.replaceImage(fileId: fid)`（MomentEditorView.swift 换图 sheet） | step4：`ctx.library.putAttachment(gd, yellow)` → `ed.replaceImageBlockId = imgId; ed.replaceImage(fileId: gd)`（L14045） | 同一 replaceImage 入口、同一记行（桥读对账同证） |
| 附件写面 | Library.putAttachment 正式写面（FFI 落盘 + prime 预热） | 同一写面；step4 用二参形（name 默认空） | 名登记差异对本夹具封面派生**无涉**：coverPair 对 `image` 块直取 attrs.fileId，names/types 只参与 `attachment` 块判图（MomentHome.swift cover L93–） |
| 夹具数据路 | 真实篇经 Library 正常数据路 | 夹具篇：`library.create()`（驱动明文守卫 `memos.contains` 才续）→ 模板块替换 → `library.persist(titled)` → 附件 `putAttachment(fid, png, name:)` 三参落库（L1545–1610） | 夹具不绕 Library：篇在 memos 内、persist 的 idx 分支必中 |
| 被换块身份 | 用户换的即封面源块 | 夹具 `.mediaOpen` 块序 = [段落, image(ga), image(url), imgTextCard(gb), 段落]，文档序首图 = image(ga)；warmStep 选块 = `type == "image" && fileId == ga` 的首块 = 封面源块本体 | 场景期望（换此块 → 封面变 gd）成立，「换错块」排除 |
| persist 语义 | persist 成功 → memos[idx] 替换 + sort + touchMemos（memosVersion+1）+（本线新增）coverchg 记行 | 同一 persist | 内存更新分支以 idx 在位为条件——夹具篇恒在位（见上行），真实篇同 |

### 2. 分叉点：persist 落点相对「呈现集重算拍」的位置（时序一格）

- **真路径**：replaceImage 在 T 落 `scheduleSave()`（0.6s 去抖）；用户在编辑器内停留，persist 于 T+0.6s **在编辑器内先行落盘**（memos 已更新）；T+7.9s 返回首页时，onAppear 的 syncRowRegistry 与签名 onChange 两触发面读到的都是落盘后状态——收敛在关编辑器前已完成大半。
- **场景路径**：step4 的轮询只等编辑器块面 tone（编辑器内收敛、与 persist 无关），命中即 step5 关编辑器——step4→5 间隔 ≪ 0.6s 去抖 + 步进开销，**去抖 persist 来不及在编辑器内触发**；唯一的 persist 是编辑器根 `.onDisappear` 的 `saveNow()`（MomentEditorView.swift L1675，记 `SCROLL close` 后同步 persist）。pop 时序里 home 的 `.onAppear { syncRowRegistry() }` 先于/与转场同拍跑（读落盘前 memos → 呈报 ga——与桥读对账「登记批正常触发、源仍旧 ga」逐字吻合）；此后收敛只剩一条触发：`.onChange(of: rowSyncSignature)`（MomentHome.swift L2200–2202，syncRowRegistry **全仓仅此两调用点**）。该 onChange 须在 persist 落盘后、且派生未被转场冻结吞掉的一次 body 求值里被察觉——无任何 persist 后确定性重演点（无 memosVersion 观察者、无转场落定补跑）。
- 即：真路径靠「用户停留 > 去抖」这一偶然时序恒赢；场景路径把间隔压到时序窗内，暴露的是**收敛触发靠偶然事件凑**的产品侧机制形态（onAppear 一次性 + onChange 托管给不确定的 body 求值）。真实用户快速换图即返回（<0.6s）同可中招——与手验 +7.9s 通过不矛盾。

### 3. 余问三分支（真机 Diag 一轮定案，不凭静态下结论）

| 分支 | 形态 | Diag 判据（本线取证轮） | 定性后处置 |
|---|---|---|---|
| α | 桥关路下 saveNow 未跑（persist 根本没发生） | 关编辑器窗内无 `SCROLL close`、无 `MEMO persist coverchg` | 场景/宿主侧：关路与真实返回不等价 → 修场景关路或宿主收口（含运行时断言），产品机制不动 |
| β | persist 跑了、sync 重演触发丢失 | 有 coverchg（ga->gd）且其后无第二条 `APP home rowsync`（或仅有一条在 coverchg 之前的 ga 版） | 产品触发侧结构性弱点 → 按 §四重构门：收敛改事件驱动单点（persist/关编辑器落定即重演），不叠补丁 |
| γ | persist 跑了、rowsync 重跑但读陈旧派生 | coverchg 后有 rowsync 但 covers= 仍含 ga 不含 gd | 产品派生侧快照读 → 按 §四重构门：派生改实时备忘状态单点出处 |

桥读对账已给一条旁证：真路径 replace 前 9ms 有 `IMG invalidate fid=<新 fid> gen=1`（putAttachment→prime 的失效行，新 fid 首代）。场景窗内该行（fid=att-uitest-gd）有无，由取证轮 step4 窗原文一并核（gd 为跨轮复用 fid、gen 恒 ≥1，只核有无不核代数）。

**夹具侧结论（代码 proven）**：夹具篇的注入、被换块、封面派生输入与真实篇同构，无夹具侧分叉；分叉在触发时序（产品侧），α 分支若成立则改判场景/宿主侧。最终定性以取证轮 Diag 原文为准（α/β/γ 三选一），未定案前不对产品码落重构。

## 二、调用链对账（step4→5→6 真实事件序 → 代码落点）

场景本体 `UITestScenarioMediaConvergence`（MomentBridgeUITest.swift），步序：1 open（桥导航 requestOpen → host.pushEditor）→ 2 warm → 3 同 fid 换字节（putAttachment(ga, 蓝)）→ 4 换 fid（putAttachment(gd, 黄) + `ed.replaceImage(fileId: gd)`）→ 5 close（桥导航 requestClose）→ 6 coverStep（回首页滚顶，轮询面 `image.item` 实例 `cover:att-uitest-gd` 的 tone=ffff00，8s）。

| # | 事件 | 代码落点 | 在 step4→6 时序的实际形态 | 证据 |
|---|---|---|---|---|
| 1 | step4 改模型 | `EditorModel.replaceImage`（MomentEditorModel.swift L301）：改 BlockState.node attrs.fileId + nodeVersion，`scheduleSave()`（0.6s 去抖 persist），记 `EDIT card replace image <块id> fid=gd` | step4 的轮询只验编
...[truncated 5596 chars]
## 三、诊断覆盖账（用户 2026-12-01 22:28 升级直令必交件）

封面全链逐点记行 + DC181 登记 + 普查锁。今后此链任何一格不收敛，Diag 必须直接读出断点。

| 链点 | 记行键 | 落点文件 | DC181 登记模块 | 普查锁 |
|---|---|---|---|---|
| 源变更（落盘） | `MEMO persist coverchg id= <old>-><new>` | MomentLibrary.swift（persist 成功尾、仅封面源真变时） | library（本线新增登记） | FR211 chain_source_anchor + DC181 |
| 呈报（对账呈报源集） | `APP home rowsync covers=<源键集> n=<n>` | MomentHome.swift（syncRowRegistry、呈报调用后） | home（本线新增登记） | FR211 chain_presented_anchor + DC181；CF202 homepin_drive 兼锁呈报调用在位 |
| 行派生（行封面源） | `APP home rowcover memo=<id> <old>-><new>` | MomentHome.swift（HomeCardRowView.trackCover、派生与行本体同出处） | home（本线新增登记） | FR211 chain_row_anchor + DC181 |
| 驻留呈报（pin 集） | `IMG homepin set n=<n>`（集变才记，既有） | MomentMediaDecode.swift | media（既有） | CF202 homepin_def/dc181_anchor |
| 登记 | `UITEST face image.item register instance=cover:<fid>`（既有） | MomentImageViews.swift（ItemImageView.registerFace） | media（本线新增登记） | FR211 chain_register_anchor + DC181 |
| 解码 | `IMG disk hit <key>` / `IMG load ok`（既有） | MomentMediaDecode.swift | media（既有） | FR211 chain_decode_present_anchor + DC181 |
| 呈现 | `IMG present <key> via=<pin/cache/disk>`（既有） | MomentMediaDecode.swift | media（既有） | FR211 chain_decode_present_anchor + DC181 |
| 注销 | `UITEST face image.item unregister instance=cover:<fid>`（既有） | MomentImageViews.swift（unregisterFace） | media（本线新增登记） | FR211 chain_register_anchor + DC181 |

场景侧运行时形态（非 Diag 记行、场景断言形态）：coverStep 内 `cover_newfid_yellow_register_present` / `cover_after_delete_green_register_present`（注册表条目在位、独立于 tone 判读）——FR211 runtime_register_assertion 锁其在位；collect-all 形态——FR211 collect_all_shape 锁。

桥可达性（AGENTS.md 红线第 8 条，2026-12-01 22:33 立：每链须有 Moment Bridge MCP 检测路径）：本链检测路径 = `media_content_convergence` 场景经 custom.moment-bridge `uitest_run` 主动验收敛（collect-all 全 11 步 + 运行时登记断言）+ `diag_search` 按上表键名检索逐点记行——触发/守卫/不收敛三态均可经桥读出。决策点记行口径：本链的决策点 = persist 是否携新封面源（coverchg）、对账是否被触发与呈报何集（rowsync）、行派生是否跟随（rowcover）、登记/注销是否发生（face register/unregister）——「该发生而没发生」由相邻两点的记行有无直接读出（如有 coverchg 无 rowsync = 对账未被触发），非只记结果。

负对照（本线实证）：摘 DCOV 中 rowsync 登记 → chain_presented_anchor 恰红；摘场景 `_register_present` → runtime_register_assertion 恰红；摘 collect-all 映射 → collect_all_shape 恰红；改 persist 字面 → chain_source_anchor 恰红。四项均单点恰红、无连带。

既有锁改判沿革（判据等强、留账）：① CF202 homepin_drive——rowsync 记行初版置于呈报调用前、把 `updateHomeCoverPins(` 挤出 span=900 段窗口；处置为记行移至调用后（呈报的正是此集、语义不变），锁面零改动。② MS205 home_sources——呈报源集由内联式改预抽单变量 `coverSources`（与 rowsync 记行同出一变量），旧字面 `sources: shown.filter` 消失；判据改 `shown.filter` 派生在位 + `sources: coverSources` 同变量呈报，判据不降反增（旧形无从证记行与呈报同集），改判注记已入 verify [205] 组内。

## 四、重构判定门（用户 2026-12-01 22:28 升级直令）

断点以真机 Diag 实证后，先判机制、后落码：

- **判重构**（旧「行签名比对 → 触发登记收新」机制结构性不可靠）：若 Diag 显示断点在机制本体——如 coverchg 已落盘而 rowsync 在关编辑器后全程不发（签名求值时机/数据源与真实呈现脱节）、或 rowsync 呈报集恒旧（签名数据源是快照而非实时备忘状态）、或触发面靠事件凑（某路径下无人求值签名）——不在旧机制上叠补丁：封面登记/派生整体重构为单点派生模型（呈现集 + 实时备忘状态在单一收敛点派生；库变更/编辑器关闭事件驱动即时收敛），旧机制整段替换、尾巴 grep 清零，[210]/CF202 相关锁按新机制等强改判并留账。
- **判可根治**：若 Diag 显示机制逐环按设计跑（coverchg → rowsync 含新 fid → rowcover 变新），断点在其下一格具体调用（如 ItemImageView 挂载/onChange 段）——报告须逐条论证：消费方普查（该调用点全部消费方与触发面）、机制等价性（修法不改变签名/呈报/登记的契约、只修断点格的输入或时机）、为何不构成消费方补丁（断点格即机制本体落点而非下游绕行）。无论证不上码。
- **不猜**：§一表中标 inferred 的形态（如行视图 onDisappear 的面实例取值来源）在真机 Diag 实证前不作落码依据；本节判定只认取证轮的 Diag 原文。

（取证轮结果与判定：候选包装机后填。）
