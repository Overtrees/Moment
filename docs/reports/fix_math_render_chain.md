# fix_math_render_chain —— 行内公式渲染链：全链判读面 + 认领确定性 + 真实路径场景

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


分支 fix/math-render-chain（基线 main 6d87de28 / 0.9.87），随 0.9.88 车（同车 fix/bg-apply-instant、fix/live-activity-chain-audit）。不推送、不出包。

## 一、报案与证据包（主线桥读，proven）

0.9.87 装机后用户三报：① 换图不即时（另线）；② 行内公式渲染依旧异常；③ 19:09 两张截图 + 原话定界——**「点击完成按钮后，完全没有任何渲染效果」**，失败跳精确定位在 Done（✓）结束编辑 → 预览这一跳，不是回车跳。截图实读（19:07 编辑中）：代码块卡正常、`$$` 公式块在非聚焦时已渲染为居中数学字形（块级呈现路活证）、`$x$` 块聚焦中呈源码（设计内）。

主线连桥取证（0.9.87 / build 114 / boot BE2A543A / session s375）：

1. 认领环已通：`EDIT focus claim` 全数最终 ok=1，但恒呈 ok=0、ok=0、ok=1 try=3 形态（间隔约 20–100ms）。
2. 渲染段零诊断：Diag 全量检索 `blur` 零命中、`MD` 仅 3 条 textgroup carrier、`math` 仅 `EDIT slash mathInline` 动作行、`error` 与编辑/渲染无关者零——「块离开编辑态 → MD 预览分支 → 公式出图」整段没有任何记行。
3. 数据面无损：桥读 m-3b1aa9f1-f74 现行 12 块，`$jdjdjdj$`、`$$…$$`、`$x$` 俱在、结构自洽；19:03–19:08 用户持续编辑（merge/undo/slash 皆有行）。
4. 行为信号（inferred）：19:07:44 与 19:07:56 用户对同一块 b-7ea2f6d6 两次执行 slash mathInline，与「第一次插入后呈现不对、再试一次」吻合。

## 二、定界普查（逐环定罪/清白，证据分级）

| 环 | 判读 | 证据 |
|---|---|---|
| core 分类门 md_classify | **清白 proven** | 既有测试锁死：`gate("$x$")=="Rich"`、`gate("$jdjdjdj$")=="Rich"`（md.rs slash_math_placeholder_contract 等）；本线 worktree 实跑 moment-core 全包测试绿 |
| core 解析 md_parse_json | **清白 proven** | `dump("$x$")=="P[M(x,false)]"` 同测试锁死；parse_inlines 经 split_math 产 InlineSeg::Math |
| 数据面（落盘文本） | **清白 proven** | 证据包 3 |
| 焦点认领（FC174） | **机制已通、构造有罪 proven** | 设备账全数 ok=1（环本身不再丢焦）；但 try=3 恒态 = 前两拍投递在未入窗视图上——未入窗的 becomeFirstResponder 构造上不可能成功，交付实际靠重试兜底，因果事件（didMoveToWindow 钩）与重试共用同一计数账、不可分 |
| Done → resign → didEndEditing → 清 editingBlockId | **结构清白、运行未证** | 代码通读：finishEditing 只 sendAction(resignFirstResponder) + exitCardEdit；textViewDidEndEditing 清 editingBlockId 并 materializeMdTrails；BlockRow 同时 @ObservedObject editor/block，行重评结构成立。但 done_capsule_cycle 场景只验标题焦点下的胶囊三行（done/kb/collapse），**从块编辑态点 Done 的迁移从无场景、无记行** |
| 预览分支入选（rowMain 判据） | **结构清白、运行未证** | 判据 = paragraph ∧ ¬editing ∧ ¬focus ∧ mdKind≠none；同上，无记行无场景 |
| 行内快照管线 MathImageStore | **构造有罪 proven（静默停滞面）** | 串行单 webview 队列：busy 只在 finishCurrent 复位，而 finishCurrent 的到达依赖导航回调 → JS 量测回调 → 快照回调三段异步回调，任一段丢失（退后台、视图脱窗等）即 busy 永置、队列永堵、全部公式恒 pending 占位——且旧形态除失败 logOnce 外无任何记行，与证据包 2「无 MATH 行」相容（失败会留 logOnce 行、停滞不留）。是否即本案真凶 = unknown（见 §五判读法） |
| 附件换串 MdTextGroupView | **结构清白、运行未证** | updateUIView 以 `attributedText != attr` 判换入；附件实例恒新、等值判假必换入，结构成立；无记行 |
| 场景覆盖 | **有罪 proven** | 场景库 grep：MdPreview/beginMdEdit 零命中；EDT-21 在覆盖矩阵登记为「呈现结构缺口」多年未兑现 |

**总定罪**：功能断点落在哪一环，旧证据面下不可分（这正是三轮盲修的根）。本线按口径先把整段装成可判读，再对两处**构造级**有罪当场根治（认领确定性、管线停滞），功能断点由新场景在装机格一次分清（§五）。

## 三、根治落码

### 1. 全链永久记行（Diag 硬规矩兑现）

| 记行 | 落点 | 判读 |
|---|---|---|
| `EDIT md enter <id>` | EditorModel.beginMdEdit（预览点按回源码唯一具名入口） | 预览→编辑迁移起点 |
| `EDIT md leave <id>` | BlockTextView.textViewDidEndEditing 清 editingBlockId 处（仅 MD 段落） | 失焦链已达；与 branch 行成对：leave 有而 branch 不至 = 行重评断；leave 缺 = 失焦链未达 |
| `EDIT md branch <id> <preview\|editing\|source>` | BlockRow .onChange(of: mdBranch) | 行真入选/退出预览的终判行 |
| `MD parse <id> n=<n> kinds=<…> math=[<tex>:i/d,…]` | EditorModel.mdBlocks 真解析（缓存未命中）时 | 解析没出 Math 段 vs 出了段但呈现断 |
| `MATH inline queued '<tex>'` | MathImageStore.entry 入队分支（每键恰一行） | 预览已发出渲染请求 |
| `MATH inline ready '<tex>' <w>x<h> d=<descent>` | finishCurrent ready 支 | 快照图已生成 |
| `MATH inline failed '<tex>' reason=<ffi\|measure\|snapshot\|nav\|timeout>` | pump FFI 空 / finishCurrent 失败支（reason 分面） | 失败环定位 |
| `MATH inline timeout '<tex>'` | 看门狗（下 §3） | 回调丢失停滞 |
| `MD textgroup attach <old>-><new>` | MdTextGroupView.updateUIView 换串且附件数变化时 | 渲染图真达文本视图（与 ready 行成对分「图已生成」与「图已上屏」） |

### 2. peek 无副作用判读面 + 分支单源

- `MathImageStore.peek(tex:fontSize:)`：只读缓存/在飞态，绝不入队。缓存键收口 `cacheKey` 单源（entry/peek 共用）。读态不改态是判读成立的前提——若读态触发请求，「预览从未请求过」这一断点形态会被读动作本身掩盖。
- `EditorModel.mdMathSurfaceState(for:)`：解析树逐 Math 段回 `<tex>=<ready|pending|failed|unrequested|display>`，无公式回 `-`。display 判别有坑：行内段（InlineSeg::Math）JSON 恒带 `display` 键，顶层块级（MdBlock::Math）**无此键**、语义恒块级——walker 以「缺键即块级」计（mdCollectMath/mdCollectMathPairs 同口径），若按 `display==true` 直读，独占 `$$` 段会被误判行内、对照步假红。
- BlockRow 行面（editor.blockRow）新增：动作 `beginMdEdit`（与 MdPreviewView 点按同调具名入口）、状态 `branch`、`math`。
- **分支单源**：rowMain 的预览判据收口为 BlockRow 的 `mdBranch` 计算属性，rowMain 分支条件、行面 branch 状态、branch 记行三面同值；与旧行内联四条件逐项等价、求值序不变（mdKind 末位）。判据再分叉即三面互斥、判读失效，故单源是机制本体而非整理。

### 3. 认领确定性（入窗门）

consumeFocusRequest 与 claimInitialFocus 两单点在投递前加 `guard tv.window != nil`：未入窗即留账返回——请求不清、尝试不计、不记行；交付由 didMoveToWindow 钩（attemptPendingFocusClaim / attemptInitialClaim）这一因果事件驱动。入窗后的真失败仍走既有有界重试（≤3）与耗尽清账，FC174 判据逐项不变（本线实跑 [174] 四条全绿）。预期装机账形态：`EDIT focus claim <id> ok=1 try=1` 成为常态；try>1 只余真失败。

### 4. 快照管线看门狗

pump 起飞即挂 6s DispatchWorkItem 看门狗（键比对守卫），到点仍在飞 → `MATH inline timeout` 记行 + finishCurrent(nil, reason: "timeout") 强制失败收口（条目落 .failed 红码终态、队列续泵）。成功路在 finishCurrent 内取消看门狗，行为逐值不变。停滞自此从「恒占位、无记行」变为「6s 内落终态 + 两行可判读」。

### 5. 真实路径场景 math_render_roundtrip（EDT-21 兑现）

新夹具 `.math`（五段对照 + 填充，无附件）：`$q$` 单式 / 混排 `前文 $E=mc^2$ 后文` / 块级 `$$\frac{a}{b}$$` / 非公式 MD / 纯文本。步表：

1. openStep（夹具开篇）
2. **对照步**（判别一/二）：未编辑态逐段断言 branch 与 math——行内两段 preview+ready、块级 preview+display、非公式 MD preview+`-`、纯文本 source。此步红点即断点半区：对照已红 = 呈现链（分支/解析/管线/换串）之罪，与态迁移无关；对照全绿而三路红 = 态迁移之罪。
3. **Done 路**（用户实报跳，第一优先）：$q$ 段 beginMdEdit → branch=editing → doneCapsule `done` 动作（finishEditing 本体）→ 三行序 done ≤ leave ≤ branch preview → branch=preview → math=q=ready。
4. **回车路**：混排段 beginMdEdit → splitBlock 漏斗（shouldChangeTextIn 回车同体）→ 新块认领 ok=1 ∧ **try=1**（入窗门判据）→ 源段 branch=preview → math ready。
5. **斜杠路**：纯文本段 beginMdEdit → feedBlockText `/inline`（query 唯一命中 mathInline）→ slashApplySelected → 文本 == `$x$` → Done → 三行序 → math=x=ready ∧ 本路首渲三行（queued 'x' / ready 'x' / attach 0->1；tex=x 与夹具其余段错开、记行必为首发）。
6. closeStep

驱动经具名入口与手势同体，触摸投递/键盘呈现不在证据面（目录 grades 已钉）；场景经桥 uitest_run 触发。B25-11 目录普查同步登记（二十六景）。

## 四、断言（verify [175] MR，锁机制带负对照）

- MR175-1 记行齐备（enter/leave/branch/parse/queued/ready/attach 七面在位）
- MR175-2 入窗门序锁：两认领单点内 guard 行号 < becomeFirstResponder 行号。**负对照 NC1**：摘 consumeFocusRequest 的 guard → 恰红（guard= 空、deliver=8），本地实证。
- MR175-3 看门狗 + reason 分面（timeout/measure/nav）在位
- MR175-4 peek/mdMathSurfaceState/unrequested + 行面 branch/beginMdEdit 在位
- MR175-5 分支单源：mdBranch 定义恰一 + rowMain 消费 + 旧内联判据片段（`editor.focusBlockId != block.id`）在 EVIEW 恒 0。**负对照 NC2**：回加旧片段 → 恰红，本地实证。
- MR175-6 场景/夹具在册。**负对照 NC3**：改注册名 → 恰红，本地实证。
- 既有组守恒：[174] FC 四条在本线代码上实跑全绿（认领单点计数 4/记行恰一/≤3 耗尽/落点口径均未被入窗门扰动）；B25-11 普查更新后绿（26 景）。

组号沿革：本线自编 [175]（基线末组 [174]）；同车 bg-apply 线若同编 [175]，组版合流时按序顺延、判据锁值不动。

## 五、装机判读法（0.9.88 装机格，桥上执行）

1. 桥 `uitest_run` 跑 `math_render_roundtrip`，取 `uitest_get_result` 全账。
2. 若对照步红：看红在哪项——q/mix 的 math=unrequested → 预览从未请求（分支/解析面，查同窗 `MD parse` 行有无 Math 段）；=pending 且无 ready/failed 行 → 管线停滞（0.9.88 起应有 timeout 行兜底，见其 reason）；=failed → 按 reason 环修；branch≠preview → 分支判据面（查 `EDIT md branch` 行）。
3. 若对照绿、三路某路红：done 路红看三行缺哪行（缺 leave = resign 未达 didEndEditing；leave 有而 branch 缺 = 行重评断）；enter 路看 claim 行 try 值（>1 = 入窗门未兑现或真失败，行内有 ok 序列全账）；slash 路看 attach 行（ready 有而 attach 缺 = 换串面断）。
4. 用户真机复验格（与场景互证）：打开含行内公式的篇 → 点任一行内公式段进编辑 → 点完成 → 公式应即呈渲染态；Diag 应见 donecapsule done → md leave → md branch preview →（首渲时）queued/ready/attach 全链。

## 六、本地自检实绩（本机口径，权威冒烟在 tree 组版）

- Swift 全模块 typecheck（62 文件 + bindings，iPhoneOS 27.2 SDK）：**0 error**（仅存量 onChange 弃用警告、与代码库现行风格同）。
- cargo test -p moment-core：全 target 绿（本地 rustc 1.100.0；tree 钉 1.99.0 口径以组版冒烟为准）。
- verify_ios.sh 全量（无构建产物环境）：962 ✓，余 6 红全为产物缺失类（ipa/Assets.car/开屏 json/语言包/SG49-4 样本）——与基线同环境 2 红（陈旧 ipa 类）同族；脚本在 [165] 后因产物门提前收口为基线同形（非本线引入）。
- verify [174]+[175] 摘段实跑：FC ×4 + MR ×6 全绿、ALL PASS 行含 [175]；负对照 NC1/NC2/NC3 恰红（§四）。

## 七、未定项（如实登记）

- 功能断点的最终定罪（态迁移 vs 管线停滞 vs 换串）在装机场景首跑前为 **unknown**——本线交付的是「不可再盲」的判读面与两处构造根治，不预判真凶；场景首跑结果若指向某一环，按 §五路径续修（本线或组版线跟进）。
- 认领 try=1 的装机形态待场景 enter 路 + 用户 Diag 终判；若真机仍见 try>1，claim 行的 ok 序列即全账（入窗门后每次计数都是真投递）。
- 表格单元格内的 MdTextGroupView 不经 MdSegsView 观察 store（既有形态）：单元格行内公式在快照就绪后不主动重渲、随 MdBlockView 其他重评换入——本线未动，登记观察（用户报案面为段落块，不在此列）。
