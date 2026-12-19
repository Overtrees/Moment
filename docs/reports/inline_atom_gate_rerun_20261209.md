# 行内原子止损门复跑（尾巴5，2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/inline_atom_gate_web_rerun_20261209.md 取代

背景：任务 30 止损门判不过（旧端 Web 编辑保存丢原子节点、iOS
隐字且编辑保存连文本删、iOS HTML 导出丢原子文本）；任务 32
不透明原子占位保真已随 0.9.133（build 161，第五合流）发出，
其后 0.9.133-fix 修复版亦已发出。本批以现 main 为「旧端」
复跑同一构造，判引用+callout 行内原子一期可否开三路
（core/Web/iOS 落点）。只测不落产品码、不开原子。

## 判读结论：过门（附覆盖前提）

判读标准同任务 30：内容不丢、不崩、保存往返不吞 = 过门
（呈现降级可接受）；任一面吞文本或保存丢节点 = 不过门。

- core：反序列化/plain_text/搜索/MD/HTML 导出/编辑面往返
  五段全保，回收节点 quote/callout/calloutType 全在
  （任务 30 时编辑回收三者全 false，现全 true）。
- Web：**本批复跑实测细节未取得**（见 §2）。前线重启前
  声称编辑页五段全显、尾键入 Z 保存后落盘五段全保、
  探针 `[fidelity] ALL PASS`，但 dist 构建口径/wasm
  大小/探针原始输出未留档，本批未复跑核实，不作已验
  证据计；任务 32 时同探针 ALL PASS 在案
  （atom_fidelity_20261209.md，wasm 4,518,278 B）。
- iOS：代码层链全通——runsFrom 产占位 run 显字、Marks
  `moment.atom` 属性穿 attributed ⇄ runs 回读、键入继承剥
  `_atom`、childrenFrom 未改逐字带回/改过保身份换子文本、
  HTML 导出改取 flushedNode 原始 children 递归。设备面
  （模拟器/真机注入）仍未取得，登记未验不冒充，理由同
  任务 32：原子文档无 UI 造法、模拟器包无种子注入通道。

覆盖前提（开原子前须认账）：过门只覆盖已含保真改造的旧端
（≥0.9.133-fix 的 iOS、第五合流生产戳起的 Web）。更旧版本
（≤0.9.132）读原子文档仍按任务 30 结论损毁——iOS 编辑该段
连文本删。原子落盘后若数据同步到未升级设备并被编辑，
损毁面与任务 30 相同；是否接受该存量覆盖风险属产品裁定，
不在本批。

## 构造与旧版本口径

构造同任务 30/32：标题「原子门探针」，单段落 children =
文本「前文甲」+ quote 原子（id=q1，子文本「引用乙独有词」）
+ 文本「中段丙」+ callout 原子（id=c1，calloutType=warning，
子文本「标注丁独有词」）+ 文本「尾文戊」。

旧版本 = main 71f7e02c（第六合流后，含 1.0.0 build 162
版本 bump 与拾起预览留白合入；保真提交 df2e35c9 在内）。
worktree `Moment-atomgate2`，分支
`docs/inline-atom-gate-rerun`，未碰主仓工作树。

## 逐面证据

### 1) core（实测）

`cargo test -p moment-core --test inline_atom_gate_probe
-- --nocapture`：1 passed。

- 再序列化五段逐节点原样：quote/q1、callout/c1/
  calloutType=warning 全在。
- plain_text = 「前文甲引用乙独有词中段丙标注丁独有词
  尾文戊」全含序对；搜索两原子独有词与跨边界短语
  「甲引用」「词中段」「词尾文」全命中，不存在词负对照
  不命中。
- MD 导出正文压平全保；HTML 行内面（inlines_to_html +
  export_paragraph_html）压平全保，无标记残留。
- 编辑面往返：inlines_to_editor_html_painted 出两枚
  `<span class="mn-atom" contenteditable="false"
  data-mn-atom="{原节点JSON}">` 占位，editor_html_to_inlines
  回收 children 与构造逐节点恒等，
  `[editor_roundtrip_nodes] quote=true callout=true
  calloutType=true`（任务 30 同探针为三 false——止损点
  已除的直接对照）。
- 任务 32 行为测 `opaque_atom_roundtrip_fidelity`
  （inline_editor.rs:401）复跑 1 passed：写→读恒等、
  尾追加回收全保、坏属性负对照保字不造节点。

### 2) Web（复跑实测细节未取得，如实登记）

未取得：本 worktree 无现成 dist，复跑须先按生产口径
构建（rust/apps/web/build.sh，MOMENT_SQLITE 默认 1 →
cargo release wasm32 + sqlite-backend → wasm-bindgen →
wasm-opt -Oz）再跑 `tools/atom_gate_probe.mjs`（探针
在仓，任务 32 入仓，构造与 §构造同：IDB 播种五段
段落、编辑页呈现核对、尾键入 Z、读落盘 children 断言
quote/callout/calloutType/两原子文本）。

2026-12-09 12:24–12:52 CST 按构建串行口径等待其他线
cargo 构建清零（longurl/toastdedup/occupancy-verify/
toastverify/主仓多路接续，负载峰值约 17），约 28 分钟
未出现零构建窗口；其后按上级升级指令停止等待、不再
新起构建，立即提交。故 dist 构建口径实测值、wasm
大小、探针原始输出三项均未取得，前线「ALL PASS」
声称无原始输出留档、本批不予采信为已验。

补跑路径（开原子三路前须完成）：构建队列空闲时在本
worktree 跑 build.sh + atom_gate_probe.mjs，原始输出
与 wasm 大小回填本节；在此之前 Web 面判读只依任务 32
在案实测（同探针、同构造、保真提交 df2e35c9，wasm
4,518,278 B，ALL PASS）加 core 编辑面往返（§1，
Web 编辑面与 core 同机制）推定，不记本批实测过。

### 3) iOS（代码层，设备面未验）

行号为 main 71f7e02c 现行文件。

- 呈现显字：BlockState 初始化 joined 含原子占位文本
  （MomentLibraryTypes.swift:205-217，atomPlainText 递归
  子文本）；runsFrom（:276）对 isOpaqueAtom（:259，带
  type 且非 link，与 core is_opaque_atom 同口径）产
  `{text: 递归纯文本, _atom: 原节点}` 占位 run——任务 30
  的「整节点跳过」已不存在，编辑页游程显五段全文。
- 编辑保存往返：Marks.attributed 给占位段打
  `moment.atom` 属性携原节点 JSON + 面底色
  （MomentMarks.swift:466），runs(from:) 回读还原
  `_atom`（:588），键入属性继承恒剥 `_atom`（:668，
  新字不并入原子）；flushedNode（MomentLibraryTypes
  .swift:334）runsChanged 时 childrenFrom(runs)（:390）
  预合并同身份拆段，未改占位原节点逐字带回
  （calloutType/attrs/id 全保），改过占位文本身份字段
  全保、子文本换编辑后文本，删空整删（显式删除语义，
  与 Web contenteditable=false 整删同口径）；runsEqual
  （:348）比对 `_atom` 身份，防误判未改带回旧 children。
- 导出：HTML 文本臂 innerHtml 取 flushedNode 原始
  children 递归（MomentExportBlocks.swift:18-22 →
  ExportInlines.html(children:)，MomentExportInlines
  .swift:128；原子压平、link 包锚），任务 30 的
  「只读 b.runs 丢原子文本」已除；MD 走原始 JSON →
  core memo_to_markdown，压平全保（同 §1）。
- 静态锁 RD253-51（verify_ios.d/11-g200-g217.sh:6837，need 在 :6847）
  锁上述五点在位且负对照 runsFrom 不再跳过 typed 子
  节点；Web 侧 verify_rustweb §91 同锁 core 占位往返。
- 未验登记：模拟器/真机注入未取得（无 UI 造法、无种子
  注入通道，同任务 32）；占位呈现形态、光标进出占位、
  占位删除手感属设备面，待原子一期落点后以真实文档
  在真机判读，不得记为已验。

### 4) 摘要/标签（既有降级，未变）

双端摘要仍段落首子取材（Web list.rs:99
summarize_uncached；iOS MomentHomeDerive.swift:124
paraFirstTexts），本构造摘要 = 「前文甲」；标签扫描只拼
直属文本子节点（Web list.rs:82 para_inline_text、iOS
paraPlainTexts:162），原子内标签不检。任务 30 判降级
可接受、任务 32 登记一期再议，本批口径不变；段首即
原子时该段摘要为空回退标签/空文案，一期落点设计须
一并裁定是否下钻。

## 过/不过汇总表

| 面 | 呈现 | 文本 | 保存往返 | 判读 |
|---|---|---|---|---|
| core 反序列化/plain/搜索 | — | 全保 | 节点保 | 过 |
| core MD/HTML 导出 | 压平 | 全保 | — | 过 |
| core 编辑面往返 | 占位 span | 全保 | **节点全保** | 过（30 时不过） |
| Web 编辑页 | 占位全显（任务32在案） | 全保（任务32在案） | 五段全保（任务32在案） | **本批复跑未取得**，依任务32推定过 |
| iOS 编辑页游程 | 占位显字 | 全保（代码层） | 原节点带回（代码层） | 过（设备面未验） |
| iOS HTML 导出 | 压平 | 全保（代码层） | — | 过（30 时不过） |
| 双端摘要/标签 | 首子/直属 | 原子不入 | — | 降级可接受（既有口径） |

总判读：**过门（附覆盖前提；Web 本批复跑细节未取得，证据未全闭）**——core 实测与 iOS 代码层链支持过门，Web 面依任务 32 在案实测推定；开原子三路前须补跑 §2 并回填原始输出，补跑若红则判读作废重议。覆盖前提见首节。待开三路回报：
core/Web/iOS 原子落点（斜杠段中触发、子编辑、呈现面）
不在本批，待裁定后另开；开路时须带：存量旧版本覆盖
风险认账、摘要首子下钻裁定、iOS 设备面首验（真实原子
文档真机呈现/编辑/删除）。
