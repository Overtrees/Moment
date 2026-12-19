# 重做落点真实路径根治（fix_redo_caret_real_path）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


分支 `fix/redo-caret-real-path`（基线 main ed6c501 / 0.9.81）。用户 2026-11-30 12:46 在 0.9.81 真机复报：三指重做后文本重现、光标仍落在第一个字右边（偏移 1）而非文末，明令全面排查彻底根治、不行按口径红线重构；12:53 重构授权正式生效。本批落重构：**重做落点改由条目 after 态在步进时刻派生**，[155] 的存储记录降为第二顺位。未推送、未出包，随下版组版。

## 一、证据面（定界起点）

- 主线桥实证（0.9.81 / build 108 真机 Diag，块 b-13dfc131，多轮同签名）：
  `EDIT undo 余栈 undo=0 redo=1 merged=0 dedup=0 focus=b-13dfc131@0+0` → `EDIT redo route system-gesture` → `EDIT redo 余栈 undo=1 redo=0 merged=0 dedup=0 focus=b-13dfc131@1+0`。redo 落点是 **mapped 的 @1+0**（非 fallback），且一步撤销即栈空（打字全程恰一个条目）、merged/dedup 恒 0（无爆发合并、无去重刷新）。
- 对照：0.9.80 同路径为 `@0(fallback)`（redo 条目 sel 为 nil）；0.9.81 装机桥景 `undo_redo_roundtrip` 九步全过（含步 7 caret_restored）。
- 0.9.80 → 0.9.81 在此路径上的唯一相关变更是 [155] 的 selAfter 记录传递。nil → 1 的变化只能来自记录面：**一条记录在真实路径上存在、且其 selAfter = 1**。

## 二、记录生成的分叉盘点（真实路径 vs 场景路径）

通读 [155] 落码全链（MomentUndo.swift 核心 + MomentEditorModel.noteTextWillChange 馈入 + MomentEditorText 委托链）与场景驱动（MomentBridgeUITest.typeViaDelegateChain / typeReplace）后，记录生成面的分叉共四处：

1. **馈入形态**：场景以委托直调 shouldChangeTextIn、replacement = 完整键入串馈入，selAfter = loc + 全长——记录忠实。真实路径的中文输入走拼音组字：组字期间 shouldChangeTextIn 被 `tv.markedTextRange == nil` 守卫整体放行（不馈入）、textViewDidChange 被组字守卫早退（模型冻结，F-01 口径）；**提交只经 didChange 浮现**（本项目 E1 定案 + 公开实证：中文键盘点候选词不触发 shouldChangeTextIn、只触发 textViewDidChange）——即整行文本入模型的那一刻，馈入面不在场。
2. **合并形态**：用户实测 merged=0——整行输入没有产生任何爆发合并馈入；场景的逐键馈入则全程在链。
3. **触发情境**：撤销/重做经三指手势在真实编辑情境投递（MomentDrag.UndoSwipeEngine 直调漏斗），currentSel 的实时抓取面（视图注册表/焦点态）与场景的显式落点 + 视图在席不同。
4. **Diag 可见性**：真实馈入的记录生成此前只有 pushed 一面有行（`undo feed push … src=text`），dedup/burst 与碎片馈入均无行可读——本批补齐（见 §五）。

## 三、Harness 复现（定因实验）

以现行 MomentUndo.swift 独立编译 + 载荷=块文本的驱动（馈入数学逐式复刻 EditorModel.noteTextWillChange：selAfter = loc + replacement.count），四候选形态逐个实跑，读出 redo 落点：

| 形态 | 构造 | 存储 selAfter | undo 落点 | redo 落点 | 与真机对账 |
|---|---|---|---|---|---|
| A 场景形态 | 整段馈入（replacement=全行） | @9 | — | **@9** ✓ | 场景九步全过之因 |
| B 组字零馈入 | 打字前 op 条目（selAfter=nil）+ 提交静默改模型 + 撤销无抓取 | nil | @0 | **nil → fallback @0** | 0.9.80 签名复现；同形态有抓取（B2）时落点又正确 → 落点由调用情境而非编辑事实决定 |
| C 碎片馈入 + 组字静默提交 | 恰一次单字符馈入（loc=0、replacement.count=1）+ 整行经 didChange 静默入模型 | **@1** | **@0+0** | **@1+0** | **0.9.81 签名全字段复现**（depth=1、merged=0、dedup=0 同值） |
| D 逐字提交逐次馈入 | 每字一馈、各 >600ms | — | — | 一步撤销后 depth=8 | 与真机 undo=0 矛盾，**排除** |

## 四、定因（证据分级）

- **proven（机制层）**：redo 落点在 [155] 形态下由馈入时刻的存储偏移决定（performUndo 取 target.selAfter）；而真实路径上决定性的文本变更（组字提交）不经馈入面——存储面至多见过组字会话开头的碎片。harness 形态 C 以公式 selAfter = 0 + 1 = 1 精确算出真机值，且 depth/merged/dedup/undo 落点四项旁证同值。0.9.80 的 nil 与 0.9.81 的 1 是同一结构缺陷的两个取值（无记录时靠抓取、B 形态；有碎片记录时被碎片锚定、C 形态）。
- **proven（等价性）**：场景全过与真机失败不矛盾——场景馈入的是完整 replacement，记录忠实；缺陷只在馈入面见不到完整编辑的路径上暴露。
- **inferred（碎片馈入的具体触发）**：形态 C 的那次单字符馈入，最可能的载体是组字会话开头的首个键击以普通文本变更形态到达 shouldChangeTextIn（marked 尚未建立）；另一同形候选是会话前先有一个即时提交的单字符（数字/标点/字母）输入。两者对记录的污染同形同值，本批的修法对两者一并成立，故不强行指认其一。已排除：逐字提交逐次馈入（栈深矛盾）、爆发合并（merged=0）、去重刷新（dedup=0）、智能前缀转换 op（其快照含已提交文本、撤销不会使整行消失）、restoreSelection 映射门（落点入参即 @1、映射忠实——不在消费端打补丁的另一理由）。

**结论**：存储偏移在真实路径上不可靠——不是算错，而是馈入面与真实编辑面不同构。按用户授权重构。

## 五、重构（落码）

应然：重做落点由**编辑事实**决定；编辑事实在步进时刻完整可见——被弹条目的载荷（变更前态）与当前载荷（变更后态）之差即是。落点改由 after 态派生，存储记录与实时抓取依次降为派生不可得时的兜底。

- **核心（MomentUndo.swift）**：
  - 新增纯函数 `undoDerivedSels(blockId:before:after:)`：单文本单元前后文本的公共前缀/后缀差分 → before = 前态变更区间选区、after = 后态变更区间之末。两值与忠实馈入记录逐值等价（before == 馈入 sel 的被替换范围；after == selAfter 的「替换起点 + 插入字符数」；删除爆发/选区替换/往返诸形态在 RC158-1 表内逐值对过）。
  - `UndoHistoryCore.selDeriver` 注入面：performUndo 在步进时以（被弹条目载荷, 当前载荷）调用，redo 条目 sel 取值次序改为 **派生 → selAfter 记录 → currentSel 抓取**；派生命中经 eventSink 留痕 `derive side=undo`（Diag 呈 `EDIT undo core derive side=undo`）。
  - **不动面**：undo 方向落点（target.sel）与 selBefore 转存、restoreSelection 映射门、去重/爆发/跳步诸机制一字未动——碎片馈入的 sel（range）恰是编辑起点真值、步 5 选区恢复定案所锁，证据上无病不治。
- **模型（MomentEditorModel.swift）**：
  - `deriveAfterSel(before:after:)`：两快照标题相同、文本单元 id 集相同、**恰一个**文本单元文本不同 → 以该单元差分派生；其余（结构增删/多单元变更/标题变更）返回 nil 交回旧次序。单元文本表由 `payloadTextUnits` 递归 doc 节点树提取（带 id 节点记自有 run 文本、link 内层文本同计，与 textUnit 单元口径同集）。init 内单点注入 `history.selDeriver`。
  - 派生覆盖面 = 全部单单元文本编辑：普通键入、爆发、选区替换、删除，以及**组字整段提交**（提交前后两态的差分即整行，落点恒为提交后文末——本批不变量）。多单元变更（跨块选区替换等自带 op 条目者）与结构 op 保持记录/抓取旧口径，行为不变。
- **Diag 证据面**：文本馈入新增全结果行 `EDIT undo feed text block=<id> r=push|dedup|burst sel=@<loc>+<len> after=@<loc>+0 depth=<n>`（三结果同格、与核心记账同值；旧 push 两面行保留、UR137-2 计数不动）。此后同类问题自带证据：组字会话若只有碎片馈入，Diag 里恰一行 feed text 且步进行带 derive 痕。

## 六、断言（[158] RC158 + UR155-3 沿革改判）

- **RC158-1 表驱动**（核心独立编译实跑）：形态 C′（碎片馈入+静默提交，装派生器）redo 落点 = 文末、存储 selAfter 仍为 1（记录面未改、派生在步进面生效）、undo 落点仍走记录、往返不漂；形态 B′（零馈入+op 条目+无抓取）redo 落点 = 文末；形态 A′ 场景整段馈入落点不变；等价组（单键 6→7、选区替换 (1,2)→@2、删除爆发末位）逐值同 [155]；派生不可得面回落旧次序、无记录无抓取恒 nil；**负对照同表在锁**（无派生器同形态 → @1 旧签名）。
- **紧负对照（开发期实跑）**：派生器在位但把 performUndo 的派生调用回植为 nil（优先级回旧）→ 恰 3 红（frag_redo_landing_derived_end / frag_roundtrip_redo / silent_redo_landing_derived_end），记录面与等价组全绿——断言锁的是派生机制本身。
- **RC158-2/3/4 静态锁**：核心派生面形态（注入面 + 步进差分调用 + derive 留痕 + 次序字面）、模型接线（三重守卫 + 文本表提取面 + init 注入）、Diag 证据面（全结果行 + push 两面保留）。
- **UR155-3 沿革改判**：performUndo 的 sel 字面次序已重构为派生→记录，本锁改指新形态（`sel: derivedAfter` + `?? target.selAfter`），selBefore 转存与 redo 镜像判据未动；UR155-1 表驱动（无派生器时记录传递）在新核心上原样全过，[155] 机制在派生不可得域内继续作主。

## 七、验证账

- **Harness 复现/验证**（swiftc 6.4.2 独立编译 MomentUndo.swift）：复现四形态读数如 §三表（C 形态全字段命中真机签名）；修复后同形态 C′/B′ redo 落点恒文末、A′ 与等价组逐值不变，紧负对照（派生回植 nil）恰 3 红、负对照（无派生器）@1 复现。
- **swiftc -parse**：MomentUndo.swift / MomentEditorModel.swift 双过。
- **verify_ios.sh**（本机，基线 ed6c501 口径 931 ✓ / 6 ✗）：**935 ✓ / 6 ✗**——绿集增量恰 RC158×4，UR155-1..4（含改判后的 UR155-3）全绿、零丢失；6 红与基线逐字同集（ipa/Assets.car/开屏向量 ×2/语言包产物/SG49 样本，均为产物缺失环境红）。注记：本机跑时脚本在旧 [116] 汇总门处因环境红退出（与基线同行为），[158] 组已置于门前组区、实跑在位。
- **cargo +1.99.0 test --workspace**：全绿（各套件合计 293 passed / 0 failed；本批无 Rust 改动，为口径例行全跑）。

## 八、装机判读格（下版装机后主线执行）

1. **用户三指实滑终判**：空块内拼音打一行字 → 三指左滑撤销（整行消失）→ 三指右滑重做，文本重现后**光标落文末**。
2. **Diag 判读**：同轮 Diag 中 redo 余栈行 focus 应为 `@<行长>+0`、不得再现 `@1+0`；且步进前应见 `EDIT undo core derive side=undo`（派生命中痕）；打字时段可见 `EDIT undo feed text … after=@…` 行（碎片形态时 after 为碎片值、属预期——落点已不由其决定）。
3. **桥景回归**：`undo_redo_roundtrip` 九步全过（派生与记录在场景形态逐值等价，预期零变化）；步 7 caret_restored 仍为记录面判据（undo 方向未动）。
4. **多单元边界**：跨块选区替换后撤销/重做的落点行为与 0.9.81 一致（派生守卫外、旧口径），无新增异常即可。
