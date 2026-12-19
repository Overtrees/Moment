# roundtrip 场景侧两项裁定+修复（fix/roundtrip-adjudicate-0992，随下一版车）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


基线 main 71ad3817（0.9.92）。对象：0.9.92 装机判读
`math_render_roundtrip` 步 2/4 红（窗口量法）与步 7
`nt_code` 格拆分点争议。不出包、不推送。证据分级：
proven = 真机 Diag 实读 / 源码直读 / 本地真跑复现；
inferred = 消去法或机制推断；unknown = 本线不可得。

## 项一 · 步 2/4 窗口量法 —— 定级：场景量法问题（proven，主项）+ 产品侧伴生竞态（独立发现，见 §1.3）

### 1.1 真机时间线（proven，桥 Diag 实读；下为 UTC，CST +8）

步界以 `UITEST step` 行为据（步完成时记行、ms 为步时长）：

| 时刻 | 事件 |
|---|---|
| 02:24:27 | 步 1 完成（ms=744）；步 2（slash）起步，stepStart 置位 |
| 02:24:27 | `EDIT slash mathInline b-bee56fdb`（apply 落）；`EDIT donecapsule done` + `EDIT md leave b-bee56fdb`（步内 done 按下、失焦链达）——done/leave 两断言实际**通过**（不在红集） |
| 02:24:27 | `EDIT md branch b-bee56fdb editing`——leave 后 branch 未迁 preview（见 §1.3）；其后 `EDIT donecapsule expand`（键盘重现） |
| 02:24:38 | 步 2 完成 ok=0，ms=11269 —— 分解闭合：头部动作 ≈269ms + doneOrder 轮询 5000 + math waitRow 3000 + display waitRow 3000，三条保险丝**全额烧尽** |
| 02:24:39 | 步 3（control）ok=1，ms=621（q/mix 终态早在探针 run 已 ready，纯确认） |
| 02:24:47 | 步 4 期间：第二次 `EDIT donecapsule done` + `EDIT md leave b-bee56fdb`；`MATH inline queued 'x'` |
| 02:24:48 | `MATH inline ready 'x' ink=324 via=jsc`；`EDIT md branch b-bee56fdb preview`；`MD build … attach=0`；`MD textgroup attach 0->1` |
| 02:24:48 | 步 4 完成 ok=0，ms=9006 —— 分解闭合：夹具四检快速通过 + slash_plain_branch 4000 全烧（actual=editing）+ slash_plain_math 3000 全烧（ready 于保险丝烧尽后数百毫秒落定）+ slash_plain_display 快速通过（attach 已落） |
| 02:24:48–53 | 步 5/6/8 全绿（done/enter/reentry，ms 均 <1.2s）；步 7 红（项二）；步 9 绿 |

即：步 2 红集（branch/queued/ready/attach 记行 = none、math 采样 =
`x=unrequested`）的事件并非不存在，而是**迟至步窗外约 20s 才落定**，
步内全部等待以墙钟保险丝烧尽收场、采样点恒落在事件之前。

### 1.2 量法三环定罪（proven，源码直读）

1. **计数窗锚步起始**：`UITestRunContext.windowEntries()` 以
   `stepStart`（步起始墙钟）为界，`doneOrder` 与斜杠路末尾记行采样
   皆读步窗——动作前的同名旧行可入计数（归因不净），动作后迟到的
   事件则被步界截断为 `none`。
2. **settle 逐键串行墙钟保险丝**：对照步二经 `runControlChecks`
   对 slash_plain 三键串行各起一条新保险丝（4000+3000+3000），
   以上一步动作的终态为判读对象却以本步墙钟起算——先烧完的键在
   其余键等待期内落定也无人再读（步 4 math 键即此形，差数百毫秒）。
3. **斜杠路缺 branch 状态落定级**：doneOrder 后直接等 math/
   display 状态，采样点与迁移（branch→preview）落定点脱钩——
   迁移未至时 math 采样恒为 `unrequested`，读数不携带「迁移未达」
   这一分界信息。

### 1.3 产品侧伴生发现（独立于量法，建议主线另立线；本线未动产品码）

- **机制 proven（源码）**：`mdBranch` 在 `editingBlockId == id`
  **或 `focusBlockId == id`** 时判 editing（MomentEditorView
  mdBranch 单源）；`textViewDidEndEditing` 只清 `editingBlockId`、
  不清 `focusBlockId`。斜杠 apply（applyInlineSlash mathInline 支）
  同步置 `focusBlockId = b.id` + `pendingCaretOffset`，其投递
  （consumeFocusRequest）与清账皆在 `updateUIView` / 异步块内——
  done 的 resignFirstResponder 若落在请求投递或清账之前，待投递
  的聚焦请求可把已 leave 的块**重新拉回编辑**（DidBeginEditing
  重置 editingBlockId、键盘重现）。
- **真机指纹 proven（Diag）**：:27 done+leave 后 `donecapsule
  expand`（键盘重现）且 branch 恒 editing、其后必须第二次
  done 才出现 leave→queued→ready→preview 全链——与上述竞态
  逐项吻合。
- **:47 第二次 done 的来源 inferred（消去法）**：`finishEditing`
  全仓仅二调用点——完成胶囊 ✓ 钮（真点按）与场景面动作；
  步 4（controlRest）为纯读步（seatedEditor 纯读、
  runControlChecks 只轮询状态），无任一场景步在 :47 调用它。
  故 :47 的 done 为真实 UI 点按。点按者身份 **unknown**（Diag
  不记调用者；运行期间用户在旁观看，归属用户点按为合理推断，
  不冒充 proven）。
- **与用户原报路径的关系**：该竞态的成立条件是「done 落在聚焦
  请求未清账的窗口内」——场景以驱动速度连发 apply→done 必然
  命中；真人路径（键入公式内容耗时 ≫ 请求清账）窗口极窄但
  非零（apply 后立即点 done、或面板收起动画期视图未入窗致请求
  重试跨过 done 时刻）。本线场景修复后，该竞态若在真机复现，
  步 2 将以 `slash_branch_state` / `slash_branch_logged` 如实
  红出且事件迟到形态在步记录 diag 中可见，不再伪装成
  none/unrequested 的量法噪声。产品修复面（失焦/收口点撤销
  待投递聚焦请求）涉及 focus claim 机制全体消费方，须独立线
  按红线通读+普查后动，本线不顺手改。

### 1.4 修复（场景侧，判读仍锁机制、期望逐字不变）

`MomentBridgeUITest.swift` 五处：

1. `UITestRunContext` 新增动作锚：`actionStart` / `markAction()` /
   `actionEntries()`（ts ≥ 动作时刻、未标锚回落步窗）；runner
   每步起始清锚（`ctx.actionStart = nil`，与 stepStart 同点）。
2. `doneOrder` 计数窗改读 `actionEntries()`——三行须在本路 done
   按下之后出现，动作前同名旧行不入计数。
3. 斜杠/Done 两路在 done 按下前各 `markAction()` 恰一处。
4. 斜杠路 settle 链补 branch 状态落定级：doneOrder 后先
   `waitRow(branch=preview, branchSettleMs)`（新断言
   `slash_branch_state`），再 math/display——逐级锚在上一级
   完成点；末尾记行采样改读动作窗。
5. 对照步二 slash_plain 三键改合并落定 `runSlashPlainChecks`：
   三键同一轮询内各连续两轮成立才落定（与 waitRow 同判据），
   预算 = 一个动作的链推导总量（branchSettleMs + mathSettleMs），
   断言逐键记名（slash_plain_branch/math/display）、期望逐字
   不变——终态缺失照红，非放宽。

## 项二 · 步 7 nt_code 拆分点 —— 定级：场景预期错（proven），产品无罪

### 2.1 规格与手算（proven）

规格（feat_delim_autoclose.md §0）：分析对象 = 拆块前全文与
光标位（**before 长度、Unicode 标量口径**）；光标在代码段内 →
skip reason=code、不触发时与基线逐字一致（裸切分于光标位）。

格文 `码 `$a$` 尾` 标量序：码0、空1、`2、$3、a4、$5、`6、空7、尾8。
分析器走查：反引号段区间 2..<7（标量偏移）；caret 严格居其内
（偏移 3–6）恒判 skip reason=code。

- 场景格旧形：`caret: 4`（切分点在内容 a **之前**），wants 却为
  before=`码 `$a` / after=`$` 尾`（切分点在 a **之后** = 偏移 5）
  ——**格表自相矛盾、差一位**。
- 真机 actual（before=`码 `$` / after=`a$` 尾`）= caret=4 的基线
  切分逐字——产品（分析器 + splitBlock 漏斗）按规格执行无误。

### 2.2 本地复现（proven，真编译真跑）

漏斗等价 harness（生产 MomentDelimClose.swift 原文件 +
stripLooksLikeMath 逐字桩 + 场景同式切分构造/漏斗模拟，
swiftc 6.4.2 本机）：

- 旧格表（caret=4）：七格中**恰 nt_code 一格红**，产出
  before=`码 `$` / after=`a$` 尾` / skip reason=code —— 与真机
  actual 逐字相同；另置规格一致性格（caret=4 期望基线切分）
  通过，证「产品按规格执行 caret=4」。
- 逐格核算余六格 caret↔wants 全部一致、harness 全过——错位
  仅 nt_code 一格。
- 改后格表（caret=5）：七格全过（HARNESS_PASS）。

### 2.3 与分析器 25 格的关系

DA 线 25 格用例覆盖本格**形态的裁定面**（代码段内回车 →
skip reason=code，对段内偏移恒立），但其断言面为裁定/记行，
不含场景式「两块文本逐字期望」——本格 wants 的一位错位不在
其覆盖内。本线 harness（七格场景等价模拟、断言两块文本+
裁定串）补上该面；RA190-5 以文本锁钉 caret=5 防回潮。

### 2.4 修复

`autocloseStep` nt_code 格 `caret: 4 → 5`（保本格意图：代码段
内、内容 a 之后、skip reason=code），格旁加裁定注。分析器、
漏斗、规格零改动。

## 验证账

- **真类型检**：build-app2.sh 全量构建 exit=0（70 文件逐个
  primary 真编译、objects ok、链接+打包成 ipa 13,832,857 B）；
  唯一改动的 Swift 文件 MomentBridgeUITest.swift 在其批次内
  primary 编译**零 error**。verify_ios.sh 为 shell 改动、无
  Swift 类型面。
- **verify 全量**：**1070 ✓ / 0 ✗，ALL PASS（incl [65]–[190]）**；
  对账 1065（0.9.92 基线）+ 5（新组 RA190）= 1070 逐项闭合。
- **新组 [190] RA190 五锁**：动作锚原语 / 标锚恰二 / doneOrder
  读动作窗 / settle 链形态 / nt_code caret 对齐。
- **负对照（/tmp 副本变异实测，恰红）**：doneOrder 回步窗 →
  仅 RA190-3 红；摘一处 markAction → 仅 RA190-2 红；caret
  5→4 → 仅 RA190-5 红；摘合并落定调用 → 仅 RA190-4 红；摘
  runner 清锚 → 仅 RA190-1 红。harness 侧负对照：旧格表
  caret=4 恰红 nt_code 一格（见 §2.2）。
- **环境账**：本 worktree 缺 FFI 静态库，自主仓（同基线
  71ad3817、本线零 Rust 改动）拷入同源产物完成链接；
  check-macho 步在本机节流下约 10 分钟，非代码问题。

## 未验 / unknown

- 修复后场景真机行为待下一版装机判读（步 2/4/7 全绿为门；
  步 2 若因 §1.3 竞态复现而红，红法应为 branch 级迟到形态、
  与本报告 §1.1 时间线对读定级）。
- :47 第二次 done 的点按者身份 unknown（见 §1.3）。
- §1.3 产品竞态的修复面未在本线评估消费方，待主线立线。
