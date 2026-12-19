# 场景 fixture 卫生根治（fix_scenario_fixture_hygiene）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


## 一、起因

2026-11-30 16:47 主线 0.9.85 装机桥验跑 `attachment_gc_roundtrip`：全 11 步绿，但 Diag 实证本次运行回收了 `att-c4202c48` / `att-ff2dffec`——用户刚试过又换掉的两张背景图孤儿副本，共约 14MB。当时它们已无任何存续引用、用户现行背景与全部备忘未受影响、库哈希跑前跑后一致；但场景运行会静默删掉夹具集之外的真实附件这一形态本身是缺陷：回收作用域从不入场景断言，换个时机、换个库状态，连带面不可见、不可判。

## 二、定界（通读全链后的事实分账）

**夹具引用构造面（proven）**：GC 景种子步的字节全为自造（`Data("gc-a")` 等经 `putAttachment` 落库），三 fid 为源码内固定常量 `att-uitest-oa/ob/oc`——不从库内挑既有 fid。同族其余场景（见 §四）均不构造附件引用。UITest 族模板 fid（ga/gb/gc/gd/gx/gy）同为自造 solidPNG 字节 + 合成 fid。

**连带回收的真实通道（proven，源码直读）**：定删漏斗 `commitPendingDeletion → removeMemoWithReclaim → storage removeMemo`，其内 `reclaim_orphans_tx` 是**全库扫描式**回收——删行后重扫全库备忘引用集，（字节行 ∪ 清单条目）− 引用集即全数回收，与本次定删的是哪一篇无关。故场景的每一次定删（GC 景步内 2 次 + 任一场景收尾清理的逐篇定删）都会把库内**既存孤儿**一并清掉。两张背景图正是换图后旧 fid 失引形成的既存孤儿，被 GC 景第一次定删连带回收。

**为何静默（proven）**：GC 景断言只查自家三 fid 的存亡；定删步的 `reclaim_diag_line` 只取窗口内第一条回收行验「含 expectReclaimedFid」，同行 ids 里的额外 id 不入断言。场景从不普查运行前库内孤儿集，回收作用域无账。

**引用扫描完整性（proven）**：core `attachment_refs_in_memo_json` 递归全 JSON 收 `fileId` 键 + `items` 字符串元素，块/画廊/背景图（`{"fileId":…}` 形态）全覆盖；头像在独立域（storage 既有测 `avatar_and_export_untouched_by_reclaim`），不在回收域内。本次两件确为无引用孤儿、非扫描盲区误杀——缺陷在场景卫生面（作用域无账 + fid 固定跨 run 复用），不在回收判据本身，产品漏斗语义不动。

## 三、根治（MomentBridgeScenarios.swift）

1. **fid 本 run 新铸**：`attachmentGcSteps()` 步表构建时以随机后缀铸三 fid（`att-uitest-<rand8>-oa/ob/oc`），固定常量退役。步表每 run 构建一次，新铸即本 run 独有；共享用例仍为两夹具互引同一新铸 fid（结构不变）。夹具全部附件引用只许出自本 run 新铸集——种子步落盘回读自检（下条）锁死。
2. **种子步自检 + 基线普查**：种子步在建夹具前做全库普查（`ScenarioAttachmentHygiene.census`：在册集 = 名册 ∪ 类型表，引用集 = 全集备忘 raw 普查、与 core 同语义）；建具落种子后回读三夹具落盘引用集，断言 `fixture_refs_run_minted`——引用集恒等于新铸集，混入既有 fid 即红。普查与新铸集入 `detail.gcHygiene`。
3. **定删步边界硬锁**：每步定删后解析窗口内全部回收行实回收集，断言 `reclaim_within_hygiene_bounds`——实回收 ⊆ 新铸集 ∪ 种子前存量孤儿集；命中种子前已被引用的附件、或普查域外来历不明 id 即越界硬红。连带（存量孤儿）当步点名记 Diag 行 `SCENARIO gc collateral reclaim ids=…` 并累计入账。
4. **末步全 run 对账**：新增收口步 `run_reclaim_accounting`——自 run 起全部回收行按种子前普查三分（新铸/连带/越界），越界终判硬红（覆盖步窗口外的回收行），连带汇总入 `detail.gcHygieneAccounting` 申报。
5. **全族收口**：引擎 `begin` 每 run 起点落一份卫生普查（scratch + Diag 行 `SCENARIO hygiene census`）；收尾清理 `BridgeScenarioFixtureCleanup.sweep` 在逐篇验净后做全 run 对账——连带点名记行 + `detail.cleanupCollateral`、越界记 error 行 + `detail.hygieneOutOfBound`，任一场景（含步内定删的连删/回收/快照系）的连带回收自此入账。续跑段 ctx 无普查时集合为空、自然降级（只见 run 内新铸、无假红）。

**用例语义逐项不变**：独占回收（oa 定删即收）/共享保留（ob 留至最后一份引用消失）/待删保留（集内 oc 不收）/恢复完整（C 恢复后 oc 仍在）四组既有断言名与判据一字未动，SH171-4 逐名锁在位。

## 四、同族普查销账

| 场景 | 附件引用构造 | 定删面 | 结论 |
|---|---|---|---|
| recycle_bin_roundtrip | 无（纯文本夹具） | 步内定删 + 收尾定删 | 无同病；连带面由 §三.5 全 run 对账覆盖，销账 |
| delete_restore_roundtrip | 无（空模板夹具） | 步内定删 + 收尾定删 | 同上，销账 |
| delete_burst_roundtrip | 无（纯文本夹具 ×4） | 步内逐篇定删 | 同上，销账 |
| snapshot 系三景（restore_drill / pending_window / deleted_rows） | 无夹具 fid 构造（全库快照/恢复为其设计语义，ops 门 + 用户指令门） | 步内定删有 | 设计语义不动；回收行入全 run 对账窗口，销账 |
| 其余场景（drag/weather/ops/language/create/safe/cache 等） | 无附件夹具 | 仅收尾定删 | 由 §三.5 覆盖，销账 |
| UITest 族（相邻运行器，附带普查） | 模板 fid 全为自造字节 + 合成 fid，无既有 fid 消费 | 驱动内定删有 | 审计问项（构造引用）无同病，销账；其定删的连带面不在本线对账域内，留账见 §五 |

## 五、留账与已知界

- UITest 媒体种子字节按其既有口径「只摘引用不另清理」留存库内，成为后续场景 run 的存量孤儿——今后被连带回收时按连带申报（不再静默），其本身为合成小图、无用户数据。UITest 驱动自身的定删连带对账未纳入本线（运行器不同），如需同口径可另线把普查/对账下沉为两运行器共享件。
- 对账读当日内存 Diag 环（2000 行）：超长 run 环溢出只会少计连带申报，步窗口内的硬锁（自检/边界）不依赖全 run 对账。
- 普查在册集以端侧注册表（名册 ∪ 类型表）为域，与 OG150-7 后的盘面镜像同口径；字节在而清单无名的极端残留若被回收，会以「来历不明」越界红出——fail-closed，留人工裁定。

## 六、断言与验证

- verify_ios.sh 新增 **[171] SH171** 四锁：SH171-1 新铸单点（全文件 `"att-uitest` 字面恰一、三 fid 均 mint 派生、旧固定 fid 零残留）；SH171-2 口径单点 + 种子自检在位；SH171-3 边界硬锁 + 全 run/收尾对账面齐全；SH171-4 GC 用例语义断言面逐名不变。汇总行已续 [171]；PD73 棘轮计数域截断于 [73] 组头、本组在其后，存量计数不受影响。
- 隔离实跑：正例 SH171-1..4 全过；负对照 A（fidC 改回固定字面）→ 恰 SH171-1 红；负对照 B（摘种子自检断言名）→ 恰 SH171-2 红（判据已收紧为 `name: "…"` 构造形态，注释提及不充数）。
- swiftc -parse 零诊断；verify_ios.sh bash -n 过。本机仅静态层（parse 不查类型）；类型级与桥面复跑（GC 景 11+1 步、含新铸 fid 与三分对账实证）随下一组版 tree 冒烟 + 装机桥验走，本线不冒充已验。
