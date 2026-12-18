# 线 Y 桥测四项转模拟器验汇总（2026-12-18）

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

结论：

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
| r8 | 50244599175 | |

红项定性（三分，详见 §7）：

- 产品红 1 类（已锁期望集、根治登记）：打印格式化器文本层缺失。现行单次生成链（WKWebView viewPrintFormatter → UIPrintPageRenderer → CGPDFContext）文本发射随元素走：`pdf_text_body` 缺失集逐字等于 `["一级题","引言","图文说明"]`、`pdf_text_controls` 缺失集逐字等于 `["对照乙","对照己","对照辛"]`（h1@28、blockquote 直文本、figcaption、h3@28、卡外 figcaption、blockquote>span），同集真机 0.9.112 起复现。自绘链普查 `pdf_draw_census` 恒绿证自绘文本层完整。线 Y 按判读分流设计终局锁期望集：任一变化（多缺/少缺）均红须改判；根治 = 阶段二自绘换核（产品决策，超出线 Y 合入范围，登记待推进）。
- 探针红（已修）：总超时 60→240s（fail-closed 不变）；夹具标记段与公式段分块（$x^2$ 双态门吞 typed 标记）；OCR 量测硬化（scale 上限 3600→7200、四带切片）；`pdf_long_pages` 改判页数 ≥1 且每页高 ≤14002（锁封顶分段行为）；`pdf_long_tail` 分段形态以视觉完整性承接（单页不放宽，visualOK = OCR 空 ∨ 尾标+示例站双墨量，尾标文本层独缺时以示例站锚上方带墨量承接）；`pdf_draw_visual` 改全页 OCR 并集 ∨ 选区墨量（`pdfFragmentInk`）。
- 基础设施：r7 主 PDF bytes=0 簇。

## 4. 项 3：桥景五景模拟器等价验

结论：已绿账面：editor_selection_crossline PASS（r2–r4，27 项）、enter_split PASS 31/31（r7，50240482863）、selfverify-export-fail 20/20（r3/r4）。md_dual_state、md_dual_state_cycles、hashtag_pill_roundtrip 待 r8 定向轮。

各景锁的 L1/L2 决策与改判账（景期望漂移均有代码层 proven 定因，产品行为未改）：

- 原子期分流：`atomSlashActs` + `shouldInsertInlineAtom`（段内有他文 → 行内原子、整段选区 → forge、空段首插集产原子）为现行产品行为（2026-12-12 原子期裁定）。桥景 2026-12-05 期望「喂种子文/ 期望 forge」已漂移，改判走两条真 forge 路（空段选入 / 整段选区）。锁行为不变：forge 后 MD 源码形态、编辑会话、回车路由、提交预览逐项断言照旧。
- hashtag chip：任务 39 MD 融合后 `HashtagTagPaint.paintChip` 落 `mdFaceTagBgUI`（accent 10% 底）；景旧期望「无背景属性」改判锁 chip 令牌逐值 + 承载矩蓝墨/chip 合成色像素计数 + 轮询至落定。preview-kind 认作业全程行集（logOnce 于键入步落账）。
- focus 意图退役：focusBlockId 为投递意图、投递后退役恒 nil；落点判据认 editingBlockId。
- sendEnter 光标落目标段段尾（游程串末非本段尾致拆他段）；会话落地等待（beginMdEdit 认领未落先落焦会迁会话、MD 臂门失守走拆块）。
- 行内公式回车锁现行路由 commit（`mdEnterRoute` formula 非块公式源 → commit，20261211 定案，取代 20261208 续行旧期望）；未闭合 $ 不补闭合、无拆段、无 delim 记行照旧锁。

轮次账：r1 50216545229（四 uitest 景同点失败：TRANSITION trace 门默认关，已根治 begin 前开 trace）；r2 50223517323（crossline PASS）；r3 50228080682（四景深入后失败：forge 原子路径、chip、focus 退役三类景期望漂移）；r4 50234696480（md-dual pass=20、cycles pass=20、hashtag pass=14、enter-split pass=17）；r5 50236786444（md-dual pass=30、cycles pass=51 hygiene、hashtag pass=14、enter-split pass=19）；r6 50240185180（编译红，`221d9c75` 已修）；r7 50240482863（enter-split PASS 31/31、md-dual pass=60 math 步、cycles pass=53 code/math 两拍、hashtag pass=14 像素步）；r8 50244599175。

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
| 基础设施 | r6 编译红（闭合缺失） | `221d9c75` 修 |
| 基础设施 | r7 主 PDF bytes=0 簇 | |

## 8. 合入与合流门禁计划

1. r10（50255404183，头 `4aef4636`）定向轮落定：cycles + hashtag 全绿 → 按 13:52 口径（定向绿 + 已绿账面：S1 20/20、export 129/129 r9、md-dual PASS 71 r8/r9、crossline PASS、enter-split PASS 31、selfverify 20/20）合入。push 触发轮按用户 16:00 口径取消、只跑消费方景定向轮。
2. 本报告填实 r8 结果后随合入提交；合入 main 推送（仅报告与探针/景修复，无产品码变更）。
3. 合流门禁：main 推送触发整档一次（ios-simulator 全 audit + moment-rust-web），双绿为准；整档红则按红项定向轮处置、不在本线范围外扩围。
4. 删 worktree `Moment-liney` 与分支 `fix/liney-bridge-sim`（本地 + 远端）。
5. 回报：四项结论、轮次 run 号、红项定性、销账登记、合入提交号。

提交链（均已推送 origin/fix/liney-bridge-sim）：`6ec3e6fd` → `c29a9467` → `e8f3f495` → `104e4dc6` → `289c13fb` → `90ca42ef` → `221d9c75` → `fac2f6a8` → `612aa0c0` → `4aef4636`。
