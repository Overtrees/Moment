# 诊断残 gap 立项：PDF/选区桥检测路与 Web DD211 同构收口（2026-12-06）

> 状态：证据层历史记录 · 最近核对 2026-12-06
> 结论状态：历史证据

本报告把 CONTEXT「诊断残 gap」落成立项，不实施产品改动，
不改 CONTEXT.md、门禁脚本、TESTING 冒烟分配或产品
JS/Rust/iOS。基线为 `/data/Moment` 当时 `main`
`5fe715d5`（已含游程化 S5 收口记账）。事实对账日期
2026-12-06。

CONTEXT 原文仍写：「PDF 导出/选区端点只有 Diag 无桥检测
路、Web 无 DD211 等价普查锁，待立项。」该句沿自
2026-12-01 审计 `audit_diag_decision_coverage.md` §四 /
§六。下文按现行源码与已合入锁重述缺口，再给分阶与验收
口径。建议改写的 CONTEXT 句子见 §五，本线不落码。

## 一、现行口径（先对齐再立项）

红线 8 / DEVELOPMENT R15：决策点必须有 Diag 记行；只记结
果不算覆盖；每条链须有 Moment Bridge MCP 检测路径（Diag
可检索，且有场景或状态读可主动验收敛）。普查锁须同时锁
决策记行与桥可达性。原生后继锁为 verify 静态段 [211]
DD211（`MomentDiagCoverage.swift` 的 `decision` /
`decisionNote` / `mcp`；规则在
`rust/apps/ios/app/verify_ios.d/11-g200-g217.sh`）。
「有记行即绿」的旧 DC181 判绿口径已作废，DC181 本体
（文件/面/探针/锚对账）仍保留。

TESTING 第三节与 WORKFLOW 5.4 同口径：诊断日志覆盖
（`diag_tail` / 普查锁）是定位取证与静态契约，不是冒烟
入口；跑桥景时可用 Diag 判读对错。本立项验收不得把诊断
日志套餐改成一类日常冒烟，也不得弱化现行 DD211 / §54 /
R15。

## 二、CONTEXT 三句的现行事实

### 2.1 PDF 导出：成功链已有桥路，失败支仍缺主动激发

2026-12-01 审计 #32 登记为「桥无 PDF 动作与状态读，只能
diag_search」。此后 `export_probe` 已作为 read 级桥工具
合入（`MomentBridgeTools.swift` 分发
`case "export_probe"`；本体
`MomentBridgeExportProbe.swift` 及 Pdf/Bg/Pixel 分文件）。
工具走真实 `PdfMaker` / `PdfDrawMaker` 制件，断言字节、
文本层、视觉通道与像素等；无 PDF 数据时内容项落
`no-pdf` 红。DD211 `export` 模块的 `mcp` 现为
`diag:PDF make; tool:export_probe`。因此「整条 PDF 导出
链完全无桥检测路」已不成立。

仍缺的是失败决策支的主动桥路。现行决策记行与端点：

- `MomentExportPdf.swift` / `PdfMaker.make`：
  `PDF make create failed:`（无数据回落，原因
  `zero pages` 或 `render`）；
  `PDF make nav failed:`（`WKNavigationDelegate`
  `didFail`）。
- `MomentExportPdfDraw.swift` / `PdfDrawMaker.make`：
  `PDF draw failed:`（绘制原因、`invalid-output`、
  `write`）。
- DD211 `export` 条目 `decision` 已登记上述锚（另含成功
  侧 `EXPORT pdf render` / `EXPORT bg` / `EXPORT bg missing`）。

`export_probe` 覆盖的是生成收敛与内容级结果，并不注入导
航失败 / 零页 / 写盘失败，也不断言上述失败决策行出现。
DD211 对 `tool:` / `scenario:` 只验 token 在分发/注册表
实存，不验该工具是否真正覆盖所登记的失败锚——静态锁绿
不能代替这条残缺。

### 2.2 选区端点：原 #33 已被游程化退役，现行面已有桥景

审计 #33 登记的是「选区端点失效 / `EDIT xsel stale
cleared`，无桥专路」。iOS 文本层游程化已废止逐块文本视
图 + xsel 虚拟选区（CONTEXT「选择架构」段与
`ARCHITECTURE.md`「原生文本层游程化」；桥景头注见
`MomentBridgeScenariosWriteSelect.swift`）。源码中已无
`EDIT xsel` 活体记行。

现行选区决策与记行：

- `MomentEditorRunCoordinator.swift`：`EDIT sel run
  <blockId> clear`（收拢）、`EDIT sel run … loc= … lines=`、
  `EDIT sel run veto …`。
- `MomentEditorTextCoordinator.swift`：仍有平行的
  `EDIT sel <blockId> clear` / 跨度行（块面旧路残留记行，
  是否仍为活路径以落码时再核，本立项不先行改码）。
- DD211 `editor` 模块 `decision` 已含 `EDIT sel run veto`
  与游程呈现链若干锚；`mcp` 已声明
  `scenario:editor_selection_crossline` 等。

桥景 `editor_selection_crossline` 主动验段级否决（双态与
`EDIT sel run veto` 记行对位）以及游程内跨行、跨空段选
区（`EDIT sel run` 跨度 ≥2）。收拢行 `clear` 有 Diag，景
内未单列断言。因此「选区端点只有 Diag、无桥检测路」这
句总述已过时；残留至多是可选的 `clear` 存在性断言，不
应再按原 #33 新开一条「无桥路」产品线，更不得复活 xsel。

### 2.3 Web 普查锁：§54 已合入，与 DD211 未完全同构

审计 §六「无 DD211 等价物、只有逐线探针」在当时成立。
2026-12-02 `feat_web_diag_decision_coverage` 已合入
`rust/apps/web/diag_coverage.manifest` 与
`scripts/verify_rustweb.sh` §54（节号沿革：本线原 §53，
与开屏单色锁撞号后顺延）。CONTEXT「Web 无 DD211 等价普
查锁」已过时。现行清单 48 条（2026-12-06 本树点计）。

与 iOS DD211 已同构的面：

- 清单式登记：模块 × 源文件 × decision 锚 × 检测路径 ×
  定性注（形态明确参照 DD211）。
- 锚须在所列源文件的 Diag 文本中实存（锚内 `{}` 作通配）。
- 空锚行必须有定性注；有锚必须登记检测路径。
- 反向全覆盖：`src` 下每个 `.rs` / `.js` 须被某行认领。
- 进入静态门禁，随 verify 同跑；负对照口径（改名锚 / 删
  记行 / 指向不存在探针各恰红）已在该feat 报告留账。

仍不同构、且构成本立项「残 gap」的面：

- 检测路径种类：DD211 验 `diag:` / `scenario:` / `tool:` /
  `surface:`（Moment Bridge MCP）；§54 只认 `probe:` 与
  `diag:`。Web 没有与原生同构的 MCP 桥，探针即主动检测
  路——这是平台差异，不要把 iOS token 形态抄回 Web。
- 桥可达性维偏弱：本树 48 条中，有锚且仅登记 `diag:`、
  无 `probe:` 的为 23 条；`diag:` 只验 TAG 在所列文件实
  存，不能主动激发或读取决策行。这正是 R15「每链须有检
  测路径」在 Web 上未对齐的部分。
- 与本主题直接相关的仅 `diag:` 条目：
  `editor-layers`（`editor/layers.rs`：
  `export pdf blocked by popup blocker`）、
  `editor-export`（`editor/export.rs`：开/关回调
  `export close/open discarded: stale gen …`）、
  `share`（`share.rs`：`make file failed` /
  `download failed`）。仓内已有
  `tests/probe_export_sync.mjs`、
  `tests/smoke-rustweb-export.mjs`、
  `tests/probe_occupied_mirror_export.mjs`，但未挂到上述
  决策锚的 §54 检测路径上。
- 登记洞（决策行已存在、清单未列为锚）：
  `list.rs` 的 `multi export pdf blocked by popup blocker`、
  `multi export pdf window gone before write`；
  `layers.rs` 的 `export pdf collect failed, window closed`、
  `export pdf window gone before write`。§54 不强制「文件
  内每条决策行都必须入册」，与 DD211 只锁已登记
  `decision` 类似；但这些正是 PDF 导出失败支，与本 gap
  同题，补锁时应一并登记并尽量挂探针。

Web 选区：S4 已退役虚拟选区引擎，本树未再发现与旧
「端点失效 / stale cleared」同构的活体记行。不把 Web 选
区重新绑到原 #33。若后续游程化补选区决策记行，应同批挂
`probe:` 并写入清单。

## 三、建议分阶（只立项，本报告不落码）

S0 文档收口。按 §五改 CONTEXT 一句，使「待立项」变为
「已立项、残缺已收窄」。可在 DOCS 生成名录随本报告入册
（本批已做生成，不手改 §三）。不改锁、不改产品。

S1 原生 PDF 失败支桥路。在既有 `export_probe` 上增加可开
关的失败注入或只读观测模式，或另立极窄的工具/景，受控
激发并断言三条失败决策行（`PDF make create failed` /
`PDF make nav failed` / `PDF draw failed`）。必须带负对
照。禁止改成功项既有判据与计数放宽；禁止把 `diag_tail`
改成冒烟入口。

S2 选区可选收口。默认关闭原 #33。若要补，只在
`editor_selection_crossline` 加一步收拢并断言
`EDIT sel run … clear` 存在，不新开景，不复活 xsel。落
码前先核 `MomentEditorTextCoordinator` 的 `EDIT sel
clear` 是否仍为活路径，避免锁死死代码。

S3 Web §54 同构收口，不另起炉灶。优先把 PDF/导出失败支
补登记（§二.3 列出的清单洞）并把已有导出探针挂到对应锚
的 `probe:` 路径；对仍无主动路的决策锚按能否在无头环境
受控激发分批补探针（探针须读 `moment_diag_v1` 或含锚
头，已是 §54 对 `probe:` 的现行要求）。可评估一条加强
（不是放宽）：有决策锚则至少一条 `probe:`，替代「有锚有
任意检测路径即可」。该加强须先盘点 23 条仅 `diag:` 条目
里哪些无法在无头环境稳定激发（例如弹窗拦截），无法激发
的保持 `diag:` 并在定性注写明原因，禁止为变绿删锚或改成
空锚+注。不要引入 iOS 的 `scenario:` / `tool:` /
`surface:` token 却无 Web 对应实现。

## 四、验收口径与不要做的事

验收（分阶各自收官时）：

- 静态：`verify_ios` [211] DD211 与 `verify_rustweb` §54
  仍全绿；既有负对照仍各恰红一；不得改检查项本身来换
  绿。
- S1：受控失败下能经桥工具/景断言对应失败决策行；
  `export_probe` 成功面既有检查保持原判据。
- S2（若做）：既有 veto / 跨行断言不回退，并新增 clear
  行存在性断言。
- S3：§二.3 所列 PDF/导出失败记行进入清单；能挂钩的锚
  有 `probe:`；新探针带负对照。日常回归仍按改动点选套，
  普查锁只随静态门，不改列入一类冒烟。
- 本线属观测性/覆盖，不改数据读写主路径；若某阶不得不
  动导出或选区代码，须另开报告按数据四维交代，且 proven
  才动产品。

不要做的事：

- 不把诊断日志变成要跑的一类冒烟（TESTING 已明判）。
- 不弱化现行 DD211、§54、R15、R23/R24/R50，不改
  `verify_docs.sh` / `verify_ios_merge_gate.sh`。
- 不准为变绿改断言期望、放宽判据、删除检查、改夹具。
- 不复活已退役的 xsel，不把 Web 平台妥协抄回 iOS，也不
  把 iOS MCP 形态强行套到 Web。
- 本立项报告自身不改 CONTEXT.md（S5 收口占用期间的约
  定）；不改产品码、不 push、不部署、不开 PR。

## 五、建议的 CONTEXT 改句（未落码）

建议将「待办与未决」中现句：

「诊断残 gap：PDF 导出/选区端点只有 Diag 无桥检测路、
Web 无 DD211 等价普查锁，待立项。」

改为（可按 CONTEXT 行宽折行）：

「诊断残 gap 已立项（见
`docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md`）：
原生 PDF 成功链已有桥工具 `export_probe`，失败决策支
（`PDF make create/nav failed`、`PDF draw failed`）仍无
主动桥激发路；原选区端点 `EDIT xsel` 已随游程化退役，
现行面由 `editor_selection_crossline` 覆盖（收拢 `clear`
行断言为可选）。Web 已有 verify §54 普查锁，但若干决策
行仅登记 `diag:`、PDF 失败支尚有未入册记行，与 DD211
桥可达性维未完全同构，按该报告分阶补齐。」

改 CONTEXT 时勿动 S5 已写的选择架构段与线上基线段。
