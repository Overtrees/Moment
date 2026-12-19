# 第 6 步三版同红纠正线：封面登记真机路径取证（fix_cover_register_forensics）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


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
| 源变更（落盘） | `MEMO persist coverchg id= <old>-><new>` | MomentLibrary.swift（persist 成功尾、仅封面源真变时） | library（本线新增登记） | FR212 chain_source_anchor + DC181 |
| 呈报（对账呈报源集） | `APP home rowsync covers=<源键集> n=<n>` | MomentHome.swift（syncRowRegistry、呈报调用后） | home（本线新增登记） | FR212 chain_presented_anchor + DC181；CF202 homepin_drive 兼锁呈报调用在位 |
| 行派生（行封面源） | `APP home rowcover memo=<id> <old>-><new>` | MomentHome.swift（HomeCardRowView.trackCover、派生与行本体同出处） | home（本线新增登记） | FR212 chain_row_anchor + DC181 |
| 驻留呈报（pin 集） | `IMG homepin set n=<n>`（集变才记，既有） | MomentMediaDecode.swift | media（既有） | CF202 homepin_def/dc181_anchor |
| 登记 | `UITEST face image.item register instance=cover:<fid>`（既有） | MomentImageViews.swift（ItemImageView.registerFace） | media（本线新增登记） | FR212 chain_register_anchor + DC181 |
| 解码 | `IMG disk hit <key>` / `IMG load ok`（既有） | MomentMediaDecode.swift | media（既有） | FR212 chain_decode_present_anchor + DC181 |
| 呈现 | `IMG present <key> via=<pin/cache/disk>`（既有） | MomentMediaDecode.swift | media（既有） | FR212 chain_decode_present_anchor + DC181 |
| 注销 | `UITEST face image.item unregister instance=cover:<fid>`（既有） | MomentImageViews.swift（unregisterFace） | media（本线新增登记） | FR212 chain_register_anchor + DC181 |

补注（取证轮定案，§五.3）：源变更点的担纲分路——编辑器原地改块（replaceImage）因编辑器与库共享 BlockState 实例，persist 比较时旧值已同新值，coverchg 不记行，该路源变更以 `EDIT card replace image` 行（MomentEditorModel）+ rowcover 为账；coverchg 担纲非编辑路 persist 与数组层变更（删块/增块/导入）。链路每一格仍有记行可读，断点判读口径不变。

场景侧运行时形态（非 Diag 记行、场景断言形态）：coverStep 内 `cover_newfid_yellow_register_present`（注册表条目在位、独立于 tone 判读）——[212] runtime_register_assertion 锁其在位；删除腿改判后由 coverAfterDeleteStep 的 `cover_after_delete_url_register_present` + `cover_after_delete_rowcover_followed` 担纲（§五.4）；collect-all 形态——[212] collect_all_shape 锁。

桥可达性（AGENTS.md 红线第 8 条，2026-12-01 22:33 立：每链须有 Moment Bridge MCP 检测路径）：本链检测路径 = `media_content_convergence` 场景经 custom.moment-bridge `uitest_run` 主动验收敛（collect-all 全 11 步 + 运行时登记断言）+ `diag_search` 按上表键名检索逐点记行——触发/守卫/不收敛三态均可经桥读出。决策点记行口径：本链的决策点 = persist 是否携新封面源（coverchg）、对账是否被触发与呈报何集（rowsync）、行派生是否跟随（rowcover）、登记/注销是否发生（face register/unregister）——「该发生而没发生」由相邻两点的记行有无直接读出（如有 coverchg 无 rowsync = 对账未被触发），非只记结果。

负对照（本线实证）：摘 DCOV 中 rowsync 登记 → chain_presented_anchor 恰红；摘场景 `_register_present` → runtime_register_assertion 恰红；摘 collect-all 映射 → collect_all_shape 恰红；改 persist 字面 → chain_source_anchor 恰红。四项均单点恰红、无连带。

既有锁改判沿革（判据等强、留账）：① CF202 homepin_drive——rowsync 记行初版置于呈报调用前、把 `updateHomeCoverPins(` 挤出 span=900 段窗口；处置为记行移至调用后（呈报的正是此集、语义不变），锁面零改动。② MS205 home_sources——呈报源集由内联式改预抽单变量 `coverSources`（与 rowsync 记行同出一变量），旧字面 `sources: shown.filter` 消失；判据改 `shown.filter` 派生在位 + `sources: coverSources` 同变量呈报，判据不降反增（旧形无从证记行与呈报同集），改判注记已入 verify [205] 组内。

## 四、重构判定门（用户 2026-12-01 22:28 升级直令）

断点以真机 Diag 实证后，先判机制、后落码：

- **判重构**（旧「行签名比对 → 触发登记收新」机制结构性不可靠）：若 Diag 显示断点在机制本体——如 coverchg 已落盘而 rowsync 在关编辑器后全程不发（签名求值时机/数据源与真实呈现脱节）、或 rowsync 呈报集恒旧（签名数据源是快照而非实时备忘状态）、或触发面靠事件凑（某路径下无人求值签名）——不在旧机制上叠补丁：封面登记/派生整体重构为单点派生模型（呈现集 + 实时备忘状态在单一收敛点派生；库变更/编辑器关闭事件驱动即时收敛），旧机制整段替换、尾巴 grep 清零，[210]/CF202 相关锁按新机制等强改判并留账。
- **判可根治**：若 Diag 显示机制逐环按设计跑（coverchg → rowsync 含新 fid → rowcover 变新），断点在其下一格具体调用（如 ItemImageView 挂载/onChange 段）——报告须逐条论证：消费方普查（该调用点全部消费方与触发面）、机制等价性（修法不改变签名/呈报/登记的契约、只修断点格的输入或时机）、为何不构成消费方补丁（断点格即机制本体落点而非下游绕行）。无论证不上码。
- **不猜**：§一表中标 inferred 的形态（如行视图 onDisappear 的面实例取值来源）在真机 Diag 实证前不作落码依据；本节判定只认取证轮的 Diag 原文。

（取证轮结果与判定见 §五。）

## 五、取证轮定案（0.9.101/build 128 取证候选包真机一轮）

runId `46a40e5f-c072`，2026-12-02 09:11 CST，版本实读 0.9.101/128、库 23 篇、夹具孤儿 0。collect-all 首跑，11 步全判（第 7–11 步为三版以来首判）。

### 1. 全步判读

| 步 | 判 | 原始读数 |
|---|---|---|
| 1 nav open fixture | ✓ | seat=m-a59b0ec4-712、TRANSITION anim=603ms |
| 2 warm block red | ✓ | tone=ff0000 |
| 3 same-fid byte swap | ✓ | tone=0000ff、waitMs 103、IMG invalidate ga gen=2 |
| 4 new-fid replace | ✓ | 编辑器面 tone=ffff00、waitMs 104 |
| 5 close editor | ✓ | seat_cleared；登记批 register cover:ga + cover:att-be430716-0a8，无 gd |
| 6 cover follows new-fid | ✗ | tone none、register_present missing、等满 8093ms（三版同签名） |
| 7 nav open fixture | ✓ | 开夹具同前；窗内 unregister cover:att-uitest-gd（无先行 register，同旧签名） |
| 8 delete image block | ✓ | block_face_unmounted=gone |
| 9 close editor | ✓ | seat_cleared；register cover:att-uitest-gd ×3 迟到出现（见 §五.2） |
| 10 cover follows deletion | ✗ | 期望 gb 绿、实读 none/missing——期望本身错（§五.4 改判） |
| 11 purge | ✓ | 探针全 miss、ATTACH reclaim n=4 ids=ga,gb,gc,gd、派生盘全无 |

收尾：夹具 cleaned、run 前后 libraryHash 逐值一致（4611647362585097900）。

### 2. 四类记行时序（运行窗原文，CST）

- 09:11:01.456 `MEMO persist coverchg id=m-a59b0ec4-712 -->att-uitest-ga`（夹具落盘）
- 09:11:02.114 `APP home rowsync covers=att-uitest-ga,… n=8`；`IMG homepin set n=3`
- 09:11:02.285 `IMG invalidate fid=att-uitest-gd gen=1`（§一.3 旁证核：**有**，与 EDIT 同毫秒）；`EDIT card replace image b-e2e51b18 fid=att-uitest-gd`
- 09:11:02.307 `IMG present fid=att-uitest-gd via=cache`（编辑器面收敛）
- 09:11:02.419 `APP home rowsync covers=att-uitest-gd,… n=8`；`IMG homepin set n=3`（呈报已收 gd）
- 09:11:02.937 `SCROLL close`（saveNow 宿主在位）
- 09:11:02.955 `APP home rowcover memo=m-a59b0ec4-712 att-uitest-ga->att-uitest-gd`
- 09:11:02.975 `APP home rowsync covers=att-uitest-gd,…`
- **第 6 步全窗（≈8s）：register cover:att-uitest-gd 零行、首页面 IMG present gd 零行**
- 09:11:11.160 `IMG present fid=att-uitest-gd via=pin`（第 7 步重开转场中面才收敛）
- 09:11:11.905 `UITEST face image.item register instance=cover:att-uitest-gd`（重挂载级事件）
- 09:11:12.419 `MEMO persist coverchg id=… att-uitest-gd->https://example.com/uitest.png`（删块落盘、同漏斗）
- 09:11:12.434 `APP home rowcover … gd->https://…`；12.438 rowsync covers=URL 版
- 09:11:20.582 `unregister instance=cover:https://example.com/uitest.png`（清理注销——注销记行打的是面的**现行**实例键：面的 urlString 输入彼时已更新为 URL，而其 register/load 全程未跑；URL 面 register/present 全日零行）

### 3. α/β/γ 判读（逐条对 §一.3 判据）

- **α 否**：`SCROLL close` 在窗、saveNow 落盘成立——rowcover 于落盘后 +18ms 依新状态翻转；删块腿 coverchg 经同一 persist 漏斗实证落盘真跑。
- **β 否**：重演触发未丢失——rowsync 于关编辑器窗内多次重跑且呈报 gd（02.419/02.975），pin 集同步收 gd（homepin set 02.419）。
- **γ 否**：rowsync 呈报 gd 非 ga、rowcover 同步翻转 ga->gd——派生非陈旧。
- **coverchg ga->gd 缺行定性（记行盲区、非 persist 未跑）**：`EditorModel` 初始 `blocks = item.blocks`（MomentEditorModel.swift L787）、`BlockState` 为 class——编辑器与库内备忘共享块实例，replaceImage 原地改 node 后，persist 比较时 `memos[idx].coverPair` 已同为 gd（旧=新）故不记行；rowsync 02.419 在落盘前呈报 gd 同因（coverPair 直读节点）。删块是编辑器数组层变更（库内实例未动），故 coverchg 正常记行。链路可观测性不受损：编辑路源变更由 `EDIT card replace image` 行 + rowcover 担纲（§三账补注：coverchg 担纲非编辑路与数组层变更）。

### 4. 断点格 + 第 10 步期望改判

- **断点 = 已挂载封面面的原地源跟随**（§四「判可根治」明文格：ItemImageView 挂载/onChange 段）。链前四环（落盘→呈报→行派生→pin）全收敛；面在第 6 步全窗无重载/重登记/呈现；其后输入已被更新（清理注销以新实例键记行）而 onChange 效果（loader.load + registerFace）全程未跑；面只在重挂载级事件（导航转场细胞重实现）收敛（11.160/11.905）。同型第二例：第 10 步窗内 URL 面同形态（输入已更新、register/present 零行）。微观成因（List 细胞托管 / AnyView 类型擦除 / GeometryReader 捕获三层中哪层吞投递）现有 Diag 不可再分，记为不可分项——修法不押微观成因，押已实证的「重挂载必收敛」。
- **第 10 步期望改判（场景侧，只修场景）**：删首图块后文档序下一候选 = image(url) 块，URL 过 safeCoverURL（https 直过、与 Web cover_in_node 单一口径，AUD-A-01），定案派生顺位 URL（rowsync/rowcover 双证）；旧期望 gb 绿与定案派生矛盾，属场景期望错。场景改判：判据 = rowcover gd->URL 记行 + URL 封面面登记在位（远端加载沙盒内不确定，tone 不作判据）；产品派生不动。

### 5. 落码（判可根治论证）

- **消费方普查**：ItemImageView 消费方 = 首页封面 2 调用点（list memoRow / grid squareImageCard，均 anchorScope "cover"、均在 GeometryReader 内派生喂入）、画廊瓦、编辑器块面（BlockImageView 同型 onChange、编辑栈内原地收敛有本场景步 3/4 实证）、链接/音乐卡封面、附件行、图片页。缺陷只在首页封面栈（List 细胞 Equatable 行 diff → 观察行 AnyView → GeometryReader 捕获派生）成立；修法只动封面构造单点（2 调用点同一 pattern），ItemImageView 本体与其余消费方逐字不动。
- **修法**：两调用点把 cover 派生提出 GeometryReader（与卡 body 同趟求值、缓存口径不变），以源键（fid ?? url ?? "-"）作 GeometryReader 子树身份 `.id()`：源变 → 身份变 → 面按重挂载收敛（本轮实证重挂载必收敛：present via=pin 同步直达、register 同拍）；源不变 → 身份恒定、零重挂载、布局几何逐值不变。
- **机制等价性**：面的 load/register/present 契约、pin 呈报、派生出处、Diag 记行全不变；变的只是「源变更如何送达面」——由依赖原地 onChange 投递改为构造身份保证。与 [210] R2 的关系：R2 保行内容构造的活值送达（本轮 rowcover 实证其成立），本修补其下一格（面子树身份），非推翻、非叠加绕行。
- **场景侧**：第 10 步改判如 §五.4（coverAfterDeleteStep：rowcover 记行 + URL 面登记在位双判据）；grades 注同步改判。

## 六、组版合流与定版出包账（0.9.101/build 128 定版）

### 1. 合流（audit/diag-decision-coverage 三笔 e06e5167/5a05f67c/213e6063）

- 合并提交 33588cd0。冲突仅 MomentDiagCoverage.swift 一处（home anchors 数组双边同追加）：逐项对账并集——home anchors = 审计（HOME derive frozen、OPS skip step=）+ 本线（APP home rowsync、APP home rowcover），零条目丢失；library/media anchors 自动并集（含 MEMO persist coverchg、face register/unregister、BGAPPLY stale drop）。
- **decision 补登（DD211 口径）**：home decision += [APP home rowsync, APP home rowcover]、mcp += diag:APP home rowcover + scenario:media_content_convergence；library decision += [MEMO persist coverchg]；media decision += [UITEST face image.item register]，media decisionNote 由「forensics 在办」改写为已交付链陈述。DD211 本地单跑 OK（21 非豁免模块全过）。
- **改号**：本线组 [211] FR211 → **[212] FR212**（组头/变量/讯息/ALL PASS 清单/报告引用全改，沿革注留在组头）；DD211 保 [211]。FR212 同步扩定案机制锁（face_derivation_hoisted / face_identity_keying，内存负对照：摘一处 .id → count 1 → 恰红；派生回退 → 恰红），本地单跑 ALL OK（9 项）。
- **合流锁改判一处**：AU127-4（07326aff）——审计线 SEED gate 决策读在 MomentLibrary 新增一处 seedIncompleteKey 只读触碰，总触碰 3→4；判据由总数改按角色分项钉死（seedMarker 读 2 / setSeedMarker 写 1 / clearSeedMarker 清 1），较原口径更强。tree 全量 verify 除此一处外零红（982 ✓ 时其余全过）。

### 2. 真编译

改动 Swift 9 文件（MomentHome/MomentLibrary/MomentImageViews/MomentLaunch/MomentSettings/MomentStatusBarEngine/MomentWeather/MomentDiagCoverage/MomentBridgeUITest）以 build-app2.sh 原参数（swift-frontend、iPhoneOS 27.2 SDK、MomentMain）逐个 primary 真编译：**9/9 零 error**（仅存量 deprecation 等 warning）。

### 3. tree 冒烟（smoke_ios.sh 全量）

- 第一跑：cargo 阶段 `bomb_package_imports_via_staging` 红——定因 tree 磁盘 96.4%（剩 0.7G）、bomb 暂存包写盘 ENOSPC（本分支 Rust 零 diff、与改动无关）。按用户既定授权清理可再生内容：Moment-forensics-09101 候选克隆（3.5G→101M）与 Moment-release-0989…09100 共 11 个旧出包克隆，仅删 rust/target 与 app/build（源码/git 历史全留），共回收 ≈5.7G（剩 6.4G）。
- 第二跑：cargo 过、构建过、verify 仅 AU127-4 一红（即 §六.1 改判项）。
- **定版跑（07326aff 同步后全量重跑）：SMOKE ALL GREEN**——cargo test 全 workspace 单独全量实测 **324 passed / 22 suites / 0 failed**（与 0.9.100 基线逐值一致）；verify **1134 ✓、ALL PASS（组 [65]–[212]）**，含 DD211 ✓ 与 FR212 ALL OK。计数对账：0.9.100 基线 1132 + DD211 1 + FR212 1（代原 FR211 位）= 1134。

### 4. 定版产物

- **Moment-0.9.101.ipa（build 128）：14,116,649 B、md5 `396dfc28b84389053255d95a51ecc831`**。前台分片拉回（远端预编码 base64 + cut 分片 + 短片校验），全文件 md5 与远端逐值一致后才落盘 `~/workspace/your_files/Moment-0.9.101.ipa`。取证候选包（md5 6dd08fbb）就此作废。

### 5. 数据四维交代（红线第 7 条）

- **实时性**：封面源变更在构造单点以身份变更确定性收敛（同趟 body 求值），不再依赖导航转场等重挂载级事件、不靠重进页面。
- **准确性**：面身份键 = 派生出处自身的源键（fid ?? url），与 rowsync 呈报/rowcover 派生同源同值；旧源面不可能在新源下驻留。
- **完整性**：本修不触任何数据写入；派生缓存、pin 集、落盘路径逐值不变；场景夹具生命周期不变（取证轮 run 前后 libraryHash 逐值一致、purge 回收 n=4 全 miss）。
- **可靠性**：源不变 → 身份恒定 → 滚动零重挂载扰动；源变 → 身份变 → 必重挂载收敛（本轮真机实证重挂载必收敛）。全链 Diag 有账（[212] 五点 + DD211 decision 补登），非事件可直接读出断点格。

### 6. 装机终判清单（定版装机后桥跑 media_content_convergence 全 11 步）

- 步 6 须绿：`cover_newfid_yellow` tone=ffff00 ∧ register cover:att-uitest-gd 在位（8s 窗内，不再等满超时）。
- 步 10 须绿（新判据）：rowcover gd->https://example.com/uitest.png 记行 ∧ register cover:https://example.com/uitest.png 在位。
- 步 1–5、7–9、11 维持取证轮绿态（步 11 reclaim n=4、探针全 miss、夹具 cleaned）。

### 7. 登记尾巴（范围外、本线不动）

- 编辑器与库共享 BlockState 实例致编辑变异在 persist 前已漏入内存派生（coverPair 直读活 node）——落盘前 DB 不受影响、persist 写编辑器终态，rowsync 落盘前呈报新源即此形态；是否收口为「派生只读落盘态」属产品语义裁定，另线立项。
- 封面面原地 onChange 投递失效的微观成因（List 托管/AnyView/GeometryReader 三层）不可分项已记 §五.4；其余 ItemImageView 消费方（画廊瓦/附件行/卡封面）是否同栈同病未实证，归媒体收敛普查后续。
