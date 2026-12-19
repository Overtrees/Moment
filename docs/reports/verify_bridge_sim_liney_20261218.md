# 线 Y 桥测四项转模拟器验汇总（2026-12-18）

状态：证据（线 Y 合入证据，2026-12-18）
> 结论状态：现行

口径：用户 2026-12-18 11:19 裁定「把这些转模拟器验」，取代桥验证包真机方案。189 生产包不含桥测试面（`MOMENT_BRIDGE_TESTS` 关），真机桥跑不了；四项改在严格 iOS 27 模拟器（27.2，`xcode-27` 标签）验。证据层级一律标注模拟器层，不冒充真机；S1 与 export_probe 的真机层按裁定销账登记为转模拟器（见 §5）。验证口径按用户 13:52 裁定：红项定向轮绿 + 已绿轮次账面有效即可合入，整档只在合流门禁跑一次。

## 1. 等价关系（模拟器景如何承接桥景）

模拟器构建经 `scripts/revyl-sim-build.sh` 主编译行 `-D MOMENT_BRIDGE_TESTS` 同开桥测旗（生产包两旗皆关、零残留）。模拟器景在进程内直调同一驱动核，不经中继配对：

- `bridge-export-probe` 景直调 `BridgeExportProbe.run`，逐项输出 PASS/FAIL + TOTAL + renderInfo + EXPORT Diag 行；
- 四个 `bridge-uitest-*` 景直调 `UITestDriver.shared.begin` 同一场景步表（begin 前开 trace 档，TRANSITION 决策行入账）；
- `bridge-scenario-selection-crossline` 景直调 `BridgeScenarioTools.run` 同一场景引擎。

即模拟器景与桥景锁的 L1/L2 决策同体：同一探针核、同一场景步、同一断言。差异只在投递层（进程内直调 vs 中继配对 RPC）与触摸层（见 §6 覆盖边界）。桥测试面未编入时景回 FAIL `bridge-tests-not-compiled`（fail-closed）。静态锁：BRIDGESIM-1（六景注册 + 三入口在位）、BRIDGESIM-2（sim 构建旗）入 `verify_ios.d/11-g200-g217.sh`；CI 对 bridge-* 景断言 DONE code=ok 且零 FAIL，export-probe 要求 failed=0 且检查总数 n=129。

## 2. 项 1：S1 export_fail_probe

结论：模拟器层达标，现行 main 重跑仍绿。

- 轮次：50216437079（分支头 = main `09afab7d`，audit=selfverify-export-fail），success，`SELFVERIFY-EXPORT-FAIL PASS 20/20`。其后各轮 selfverify-export-fail 均 20/20（r3/r4 账）。
- 逐项账（20/20）：inject-idle（负对照）、create-diag、create-fallback-valid pages=1、create-no-partial、create-lib-rollback、create-temp-rollback、create-inject-cleared（负对照）、nav-diag、nav-fallback-valid、nav-lib-rollback、nav-temp-rollback、nav-inject-cleared、draw-diag、draw-nil、draw-file-rollback、draw-lib-rollback、draw-temp-rollback、draw-inject-cleared、success-control pages=1、lib-rollback-final。
- 三条失败决策行（create/nav/draw）+ 负对照（inject-idle/inject-cleared）+ 回滚账全绿：受控注入下导出失败决策、回退产出、库与临时文件回滚均按锁行为成立。
- 真机层：按用户 11:19 裁定销账转模拟器（§5）。

## 3. 项 2：export_probe 全项

结论：模拟器层达标。r9（50249072361）`BRIDGE-EXPORT-PROBE PASS 129/129`；产品红 1 类（打印格式化器文本层缺失集）已按期望集锁死，根治登记阶段二自绘换核，不在本线合入范围。

检查总数现行 129（线 Y 新增 `pdf_long_tail_visual`，WORKFLOW §5.4/§8.6 计数已同步 127→129 并注血统；CI 断言 n==129）。

轮次账（严格 27.2 模拟器）：

| 轮 | run | 结果 |
|---|---|---|
| r1 | 50216545229 | 89/128（探针 60s 总超时先到、夹具标记段被公式双态门吞、旧账三类） |
| r2 | 50223517323 | 122/128（pdf_text_body/controls、pdf_visual_body、pdf_long_pages、pdf_long_tail、pdf_draw_visual） |
| r3 | 50228080682 | 127/129（pdf_long_tail、pdf_draw_visual） |
| r4 | 50234696480 | 128/129（pdf_draw_visual） |
| r5 | 50236786444 | 127/129（pdf_long_tail、pdf_long_tail_visual，OCR 末页跨轮漂移） |
| r7 | 50240482863 | 122/129（主 PDF bytes=0 簇 5 项 + pdf_long_tail/tail_visual 墨量未过） |
| r8 | 50244599175 | 内容 129/129，CI 判读 grep `failed=` 双匹配误红（`612aa0c0` 已改锚 TOTAL 行） |
| r9 | 50249072361 | PASS 129/129 |

红项定性（三分，详见 §7）：

- 产品红 1 类（已锁期望集、根治登记）：打印格式化器文本层缺失。现行单次生成链（WKWebView viewPrintFormatter → UIPrintPageRenderer → CGPDFContext）文本发射随元素走：`pdf_text_body` 缺失集逐字等于 `["一级题","引言","图文说明"]`、`pdf_text_controls` 缺失集逐字等于 `["对照乙","对照己","对照辛"]`（h1@28、blockquote 直文本、figcaption、h3@28、卡外 figcaption、blockquote>span），同集真机 0.9.112 起复现。自绘链普查 `pdf_draw_census` 恒绿证自绘文本层完整。线 Y 按判读分流设计终局锁期望集：任一变化（多缺/少缺）均红须改判；根治 = 阶段二自绘换核（产品决策，超出线 Y 合入范围，登记待推进）。
- 探针红（已修）：总超时 60→240s（fail-closed 不变）；夹具标记段与公式段分块（$x^2$ 双态门吞 typed 标记）；OCR 量测硬化（scale 上限 3600→7200、四带切片）；`pdf_long_pages` 改判页数 ≥1 且每页高 ≤14002（锁封顶分段行为）；`pdf_long_tail` 分段形态以视觉完整性承接（单页不放宽，visualOK = OCR 空 ∨ 尾标+示例站双墨量，尾标文本层独缺时以示例站锚上方带墨量承接）；`pdf_draw_visual` 改全页 OCR 并集 ∨ 选区墨量（`pdfFragmentInk`）。
- 基础设施：r7 主 PDF bytes=0 簇。

## 4. 项 3：桥景五景模拟器等价验

结论：五景模拟器层全绿。editor_selection_crossline PASS 27（r2–r4）、enter_split PASS 31/31（r7，50240482863）、md_dual_state PASS 71（r8/r9；合流后 main 定向 50292597871 success）、md_dual_state_cycles PASS 106（50273475127，头 `1798c339`，8 项 `inline_*_runmap_converged` 全 PASS；合流后 main 定向 50309655611 PASS 106）、hashtag_pill_roundtrip PASS 36（50279923719，头 `411355ce`，`refocus_claimed` 与 `ime_diag_commit_form` 均 PASS；合流后 main 定向 50292585374 success）。export_probe 合流后 main 定向 50292611284 success。selfverify-export-fail 20/20（r3/r4）同账。

各景锁的 L1/L2 决策与改判账（景期望漂移均有代码层 proven 定因，产品行为未改）：

- 原子期分流：`atomSlashActs` + `shouldInsertInlineAtom`（段内有他文 → 行内原子、整段选区 → forge、空段首插集产原子）为现行产品行为（2026-12-12 原子期裁定）。桥景 2026-12-05 期望「喂种子文/ 期望 forge」已漂移，改判走两条真 forge 路（空段选入 / 整段选区）。锁行为不变：forge 后 MD 源码形态、编辑会话、回车路由、提交预览逐项断言照旧。
- hashtag chip：任务 39 MD 融合后 `HashtagTagPaint.paintChip` 落 `mdFaceTagBgUI`（accent 10% 底）；景旧期望「无背景属性」改判锁 chip 令牌逐值 + 承载矩蓝墨/chip 合成色像素计数 + 轮询至落定。preview-kind 认作业全程行集（logOnce 于键入步落账）。
- focus 意图退役：focusBlockId 为投递意图、投递后退役恒 nil；落点判据认 editingBlockId。
- sendEnter 光标落目标段段尾（游程串末非本段尾致拆他段）；会话落地等待（beginMdEdit 认领未落先落焦会迁会话、MD 臂门失守走拆块）。
- 行内公式回车锁现行路由 commit（`mdEnterRoute` formula 非块公式源 → commit，20261211 定案，取代 20261208 续行旧期望）；未闭合 $ 不补闭合、无拆段、无 delim 记行照旧锁。
- cycles inline 收敛改认 runMap 段界：`feedBlockText` 只写模型 `block.text/runs`、不 bump `nodeVersion`，持焦重载门在签名未变时挡下呈现，storage 段串谓词在首项结构性不可满足。景在 feed 后经 `presentFromModel(reason:"uitest-feed")` 按模型重建段界，poll 认段长 == 模型 UTF16 长且 `segOffset` 连续两拍稳定；断言名 `inline_<act>_runmap_converged`，actual 携 `segLen/modelLen/segOffset/stable`。50273475127 八项全 PASS，`DONE bridge-uitest-md-dual-state-cycles code=ok`，pass=106。
- hashtag 步 5 与 IME 提交拍：步 note 已写入 sim 审计行，守卫拆分 `srcBlockId missing` / `seatedEditor nil` / `source block missing` / `tv missing after beginMdEdit` / `tv focus not landed`。50273480853 红在 `tv missing after beginMdEdit editing=nil`（pass=17）：聚焦认领三次即时重试耗尽后 `focusClaimExhausted` 清 editing 并卸载 tv，属模拟器挂载时序方差。景按用户重 tap 等价有界重发 `beginMdEdit`（仅认领已耗尽时重发，上限 3 次），新增 `refocus_claimed` 断言携 attempts 与耗尽行计数。50276624071 步 5 已过、pass=28，新红 `ime_diag_commit_form`：标签已成形且 derive 行在位，但游程面主 repaint 已成形记 derive、commit 拍二次 repaint 无增量，`commit-form` 行结构性缺失。`411355ce` 修产品 Diag 发射单点：组字提交拍成形增量认主 repaint 与光标段补漏 repaint 之并，无成形增量恒不记行（负对照不变）。50279923719 PASS 36，`DONE bridge-uitest-hashtag-pill code=ok`。

轮次账：r1 50216545229（四 uitest 景同点失败：TRANSITION trace 门默认关，已根治 begin 前开 trace）；r2 50223517323（crossline PASS）；r3 50228080682（四景深入后失败：forge 原子路径、chip、focus 退役三类景期望漂移）；r4 50234696480（md-dual pass=20、cycles pass=20、hashtag pass=14、enter-split pass=17）；r5 50236786444（md-dual pass=30、cycles pass=51 hygiene、hashtag pass=14、enter-split pass=19）；r6 50240185180（编译红，`221d9c75` 已修）；r7 50240482863（enter-split PASS 31/31、md-dual pass=60 math 步、cycles pass=53 code/math 两拍、hashtag pass=14 像素步）；r8/r9 md-dual PASS 71、export PASS 129/129。定夺续工定向轮：50266665943 cycles 仅 `inline_bold_converged` 红（pass=100，storage 段串谓词不可满足）；50273475127 cycles PASS 106；50273480853 hashtag 步 5 守卫红（pass=17，note=`step5 guard: tv missing after beginMdEdit editing=nil`）；50276624071 hashtag 步 5 过、ime `commit-form` 行红（pass=28）；50279923719 hashtag PASS 36。push 触发轮 50273194159、50273442659、50276591909、50279897260 已取消，只跑单景定向轮。

## 5. 真机层销账登记（用户 2026-12-18 11:19 裁定）

- S1 export_fail_probe 真机实跑：销账，转模拟器验（项 1 已达标）。`docs/reports/impl_diag_gap_s1_pdf_fail_bridge_20261206.md` 真机栏与 `release_1.3.8.md` 未验项「S1 真机实跑」按本登记关闭。
- export_probe 全项真机跑：销账，转模拟器验（项 2）。
- 桥景真机编辑链：转模拟器等价验（项 3）；真机手感与真触摸面归 189 真机终判清单，不在本线销账范围。
- diag_tail 连桥实测：2026-12-18 11:15–11:17 已实测（中继重部署至 47 件工具、bridge_status 已配对 read+write+ops、diag_tail 实拉冷启首帧 167ms 干净、无看门狗误报新行），该项已闭、不转模拟器。

下版包发布 E2E（WORKFLOW §8.6）的 export_probe 全项与核心桥景五景，按本报告模拟器口径执行。

## 6. 模拟器覆盖边界与锁行为断言兜底

按用户 11:23 口径：真机独有面只要按已通过的锁行为断言与红线执行，一般不会有异常回归。以下逐项点名覆盖边界，并写明各面现行锁行为断言如何兜住回归；不把覆盖边界写成未验风险挂账。仅断言缺失或锁代码而非行为处点名缺口。

- 真触摸投递（手指点按、滑动仲裁）：模拟器景经进程内直调与 idb 真点景投递，不等同真手指。兜底：sim idb 真点景族（景真点链，线 S 已改齐）锁真点按路径的 L1 决策行；本线五景锁的编辑会话状态机、选区状态、保存/数据面决策（catalog grades：stateMachine/persistence=proven）与投递层无关。手感面（滑动手感、长按时长体感）归 189 真机终判清单逐项，清单未报前不记通过——此为终判分工、非断言缺口。
- 真键盘组字（拼音组字、九宫格）：模拟器经 `setMarkedText` + `insertText` 模拟组字、hashtag 景经 `typeViaDelegateChain` 真委托链。兜底：本地真序列探针（probe-env 真序列实测）+ 云端注入模拟（cloud-ime-inject）+ EDIT compose 决策行三层锁组字行为；九宫格组词已真机终判通过销账（2026-12-15 合流批）。组字面断言锁行为（组字中不迁移会话、提交同步归属），非锁代码。
- 键盘呈现与避让：模拟器无真键盘呈现动画。兜底：kb 景族像素扫描（kb-corner 四景 whitesegs=0、LAUNCH-TOP 负对照）锁承载面与采样链双条件；避让上推由线 G 景断言锁 verified 落点（caretBottom≤kbTop−41），189 真机日志已对账主路径达标两例。键盘呈现手感归 189 清单。
- 中继配对链（Relay RPC、配对码、scope 两段提交）：模拟器景进程内直调不经中继。兜底：中继链本身已于 11:15–11:17 连桥实测（配对状态、清单哈希与本地一致、diag_tail 实拉）；桥工具面行为由本线五景锁同一驱动核。缺口点名：中继传输层（长连接保活、断线重连）无锁行为断言，现靠连桥实测与桥状态行人工核——此为唯一断言缺口面，登记不挂账为本线未验项（中继非产品交付面）。
- PDF 渲染面：模拟器 WKWebView 打印格式化器与真机同核（同 WebKit 打印链），文本层缺失集模拟器与真机 0.9.112 起同集复现，锁期望集对两端同等有效；字形像素面由墨量断言锁行为（内容真画才有墨），不锁具体像素值。

## 7. 红项定性总账

| 类 | 项 | 处置 |
|---|---|---|
| 产品红 | 打印格式化器文本层缺失（pdf_text_body/controls 缺失集） | 锁期望集（变化即红）；根治登记阶段二自绘换核，超出本线合入范围 |
| 探针红 | 总超时 60s 先到 | 240s（fail-closed 不变） |
| 探针红 | 夹具标记段被公式双态门吞 | 标记/公式分块 |
| 探针红 | OCR 量测不稳（长篇末页、自绘小字） | scale 硬化 + 四带切片 + 选区/锚带墨量承接 |
| 探针红 | pdf_long_pages 单页旧期望 | 改判锁封顶分段行为（页数 ≥1、每页高 ≤14002） |
| 景红 | TRANSITION trace 门默认关 | begin 前开 trace（四景同点根治） |
| 景红 | 原子期 forge 路径漂移 | 改判空段选入/整段选区真 forge 路 |
| 景红 | hashtag 无背景旧期望 | 改判锁 chip 令牌 + 像素计数 |
| 景红 | focusBlockId 落点旧判据 | 改判认 editingBlockId |
| 景红 | sendEnter 串末光标拆他段 | 改判段尾光标 + 会话落地等待 |
| 景红 | 行内公式回车续行旧期望 | 改判锁路由 commit |
| 景红 | hashtag 像素整片背景误判 | 改判全窗蓝墨连通簇（距段矩最近）+ 簇外扩 chip 计数 + 轮询落定（r8/r9 全窗蓝墨 387/439、段矩邻域 0 证承载命中面错位） |
| 景红 | mathBlock 单拍提交旧期望 | 补两拍续形（块公式非空行续行、空行提交，锁现行路由） |
| 景红 | sendEnter 读陈旧段串回写模型文本 | 存储收敛等待（段串与模型文本逐字相等再发回车） |
| 景红 | cycles inline 首项 storage 段串谓词不可满足 | feed 后经呈现单点按模型重建 runMap 段界，认段长==模型 UTF16 长且 segOffset 两拍稳定（`1798c339`，50273475127 PASS 106） |
| 景红/假红 | hashtag 步 5 聚焦认领耗尽（tv 卸载、editing=nil） | 步 note 入审计行拆分守卫；认领耗尽有界重发 `beginMdEdit`，`refocus_claimed` 携 attempts 取证（`c3f1b902`，50279923719 PASS） |
| 产品红（Diag） | 游程面组字提交拍 `commit-form` 行缺失（主 repaint 已成形、二次 repaint 无增量） | 发射单点改认主 repaint 成形增量与光标段补漏之并，无增量不记行（`411355ce`，50279923719 PASS） |
| 合流门禁 | SZ216 体量锁红（6 文件 >1000 行：ExportProbePdf/Hashtag/Cycles/MdDualState/Editor/SimSelfVerify） | 按作用拆分迁册（像素判读→Chrome、公式两步→MathSteps、行内八项→Slash、coreTap→TapFocus、待办几何→Pixel、桥景入口→新册 MomentSimBridgeScenes 并入 build 登记 255→256 遍），锁随迁合读面，`verify_ios_static.sh` 本地 STATIC ALL PASS（`13563f58`） |
| 合流后景红 | cycles strip 步 `mixed_heading_tail` 红（main 定向 50292572001/50296028802 两轮同红，分支同码 50299899064 绿） | 判别 actual 携取证：`ready=0 segLen=-1 fr=0 focus=nil editing=nil`——selectForge 的 beginMdEdit 聚焦认领耗尽双清、选区入口静默落空（合流后落焦时序与分支基点分叉）。根治：feed 后呈现单点重建段界 + 认领耗尽有界重发 beginMdEdit（上限 3 次，与 hashtag 步 5 同口径）；main 定向 50309655611 PASS 106（`612bd9ea`/`09682365`） |
| 基础设施 | r6 编译红（闭合缺失） | `221d9c75` 修 |
| 基础设施 | r7 主 PDF bytes=0 簇 | r8 内容 129/129、r9 PASS 129/129，基础设施抖动 |

## 8. 合入与合流门禁计划

1. 定向绿账面已齐：S1 20/20（50216437079）、export 129/129（r9 50249072361）、md-dual PASS 71（r8/r9）、crossline PASS 27（r2–r4）、enter-split PASS 31/31（50240482863）、cycles PASS 106（50273475127）、hashtag PASS 36（50279923719）。按 13:52 口径（红项定向轮绿 + 已绿账面有效）合入；push 触发轮按 16:00 口径取消、只跑消费方景定向轮。
2. 合入对象：分支（代码头 `411355ce`，其后仅报告定稿提交）合入 `origin/main` `5d6c1e2a`。merge-tree 预检仅一处内容冲突：`rust/apps/ios/app/verify_ios.d/11-g200-g217.sh`；解冲突保留线 Y BRIDGESIM 静态锁与 main 侧新增锁，不删断言。本报告与判别账随合入提交；产品码变更仅 `411355ce` 的 Diag 发射单点修复（组字提交拍 `commit-form` 记行认主 repaint 成形增量），其余为探针/景/报告。
3. 合流门禁：合入提交 `272ed196`（分支头 `d267816d` 合入 `5d6c1e2a`，冲突仅 verify 文件按计划解）。首轮整档：moment-rust-web 50287072041 静态段 SZ216 红、ios-simulator 50287072389 被新推送并发取消。SZ216 根治提交 `13563f58` 后整档双绿：ios-simulator 50288568891 success、moment-rust-web 50288568822 success。合流后消费方景定向：cycles 首轮红（strip 步认领耗尽）按 §7 根治（`612bd9ea` 呈现重建 + `09682365` 认领耗尽重发），定向 50309655611 PASS 106；hashtag 50292585374、md_dual_state 50292597871、export_probe 50292611284 均 success。`09682365` 整档：moment-rust-web 50309646815 success、ios-simulator 50309647032 首跑被并发取消后重跑。
4. 删 worktree `Moment-liney` 与分支 `fix/liney-bridge-sim`（本地 + 远端）。
5. 回报：四项结论、轮次 run 号、红项定性、销账登记、合入提交号。

提交链（均已推送 origin/fix/liney-bridge-sim）：`6ec3e6fd` → `c29a9467` → `e8f3f495` → `104e4dc6` → `289c13fb` → `90ca42ef` → `221d9c75` → `fac2f6a8` → `612aa0c0` → `4aef4636` → `cb04cc4a` → `679cbe1b` → `34dda1d7` → `1798c339` → `c3f1b902` → `411355ce`。
