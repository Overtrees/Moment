# CI 假红登记册

每假红景登记机制类、根治状态、归属线与期限。注册表
`scripts/sim_scenes.tsv` 的 quarantine 列与本册同步：
quarantine 景的量测无结论只登记不判产品红（核心景除外）；
到期未根治须续登记并点名归属线，不得静默重跑凑绿。
分类账：`docs/reports/ci_red_classification_20261218.md`。

| 景 | 机制类 | 根治状态 | 归属 | 期限 |
|---|---|---|---|---|
| kb-corner2-weather / -search-dark / -weather-dark | 景量测（量测文件缺失 cat 判红） | INCONCLUSIVE 分流已落地；量测文件生成链待景侧复核 | line-ab | 2026-12-25 |
| home-grid-swipe | 景驱动（idb swipe 时序/重排动画期靶漂移） | 靶稳定窗+win 三试已落码（线 V），待同头连跑 3 次定向轮复证 | line-v | 2026-12-25 |
| bridge-export-probe 及 bridge-uitest-* | 探针判读（pdf_text/TOTAL 口径） | 判读改 TOTAL 行已落码（线 Y），待同头连跑复证 | line-y | 2026-12-25 |
| bg-color-hold | 景驱动（点按落空/量测队列） | 已根治（线 R：重试队首插入+稳定帧+120s 窗），观察期 | line-r（已收口） | 2026-12-25 |
| selfverify-*（dino/glass/landscape 像素判读） | 景判读（未落定采样） | 落定判读分流已落地；像素判读须认落定标记，待景侧补标记断言 | line-ab | 2026-12-25 |
| Duo hinge/display 通道 | 基础设施（display port） | INCONCLUSIVE 分流已落地（matrix 景无结论登记） | line-ab | 2026-12-25 |
| kb-slash-insert | 景驱动（kbTop=0 时点按） | 落定前置已由令牌窗覆盖，待复证 | line-ab | 2026-12-25 |
| caret-jump-head | 景判读（drift 步同拍读在飞落焦意图，与投递完成退役竞速） | 已根治（a9115c3a 改锁落点结果+有界等落定；同头定向 scenes 三连绿 50394241212 / 50399003593 / 50404471632，matrix 首两轮排队取消、第三轮旧 50 分钟步超时，cb0bcd53 已升 75/90），观察期 | line-ab | 2026-12-25 |
| wrap-tap-real | 景驱动（wt8 源码期 plain 坐标/区间在面开翻 editing 分支后失效，plain tap 两轮落空） | 景逐 tick 按现行分支重算 plain 区间并发布 target2、workflow plain 认 target2 新鲜坐标已落码；复证进度：50426207850 定向轮绿（WRAP TAP ALL MATCH 4/4）、50442635714 确认轮在跑；按 2026-12-19 口径（景只服务核心点、整档确认合并出包固定包），余下连跑确认并入下版出包固定包，不逐轮追景；main 50502447455 再现 WRAP TAP MISMATCH（target2 plain 两轮落空、pending=wt8 editing=nil，同机制类），192 固定包复证 | line-ab | 2026-12-26 |
| linex-b | 景判读（1600 tick 循环全长超 wait_done 预算，ALL PASS 已落盘而 DONE 未到；内联 verdict 曾绕过 DONE 分流） | 末面完成即 flush 落 DONE、内联 verdict 认 DONE 分流、注册表预算 900s 已落码；复证进度：50435765869 scenes 内 DONE 落盘通过、50442635714 确认轮在跑；余下连跑确认并入下版出包固定包（2026-12-19 口径） | line-ab | 2026-12-25 |
| matrix orient（iphone/ipad 横屏段） | 基础设施（hinge orient 瞬态失败被吞，景在错误方向跑误红产品，#1220 实证） | orient_retry（3 次重试+截图像素宽高回读）+失败登记 INCONCLUSIVE 跳过该方向门禁已落码（fix/matrix-orient-retry），待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| matrix 子页过渡帧（settings/recycle 截图） | 景判读（景 ready 固定 settle 不等导航 push 与页头形态落定，慢 runner 截图读到内联页头+内容未渲染过渡帧，#1223 recycle rail-missing 实证） | relaunch_subpage 等 SUBPAGE 决策行新行 align 认期望形态才截图扫描，未落定登记 INCONCLUSIVE 跳过该页门禁，已落码（fix/matrix-orient-retry），待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| bridge-export-probe pdf_todo_* 三项（191 固定包 50477510097） | 探针判读（打印栅格行分组启发式：分组间隙/圆偏守卫对打印面栅格脆弱） | 代码层定性：打印 CSS 无待办覆写（@media print 仅 shell/页眉/断页规则，MomentExportStyles.swift:507）、同 PDF 带框/页眉分数精确（l=0.041、header 0.041/0.959/0.116/0.183，page=612x1269）、HTML JS 几何 PASS（c=0.087 t=0.192 d=34.2）、自绘同算法 PASS、主 PDF OCR 认待办文——产品几何由构造同屏面，失败层为探针行分组量测。191 放行出包；探针行检诊断行已补（分组数/首组量测入 Diag），根治待下版固定包复证 | release-191 | 2026-12-26 |
| home-grid-swipe ghostmulti（191 固定包 50477510097） | 景驱动（阶段 7 DISC2 0.6s 慢滑触发长按入多选、阶段 11 入口多选未退，长按变切换选而非入选 sim-many-0） | 代码层定性：阶段 4 多选入选 PASS 证产品长按机制成立，失败为景状态泄漏。阶段 11 入口退多选已落码（case10→11 转换 exitMultiSelect），待下版固定包复证；191 放行出包 | release-191 | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND twocol TRUNC（main 50502447455） | 景量测（inkMarginMin 阈值启发式：量测值 3.3<8 判截断） | 像素定性：同轮产物 sim-duo-unfolded-land-subpage-settings.png 设备尺度判读无截断/无重叠/无省略（Text size 行 detail 两行完整、与 Follow System 值间隙充足），TWOCOL cols=2 本身 PASS——量测阈值与实际墨迹面不对应，非产品截断红。192 固定包复证，量测口径校准归 line-ab | release-192 | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND grid-cols（191 固定包 50477510097） | 基础设施（截图全黑 sim 显示未就绪 + audit 文件跨形态复用读到 folded 陈旧裁决） | 代码层定性：audit 文件内容为 folded 几何（w=466 cols=3 PASS）、wait_done 0s 即回（陈旧 DONE）、截图全黑——量测通道失效非产品列数红（folded GRID-COLS PASS、RAIL-CENTER PASS）。191 放行出包；matrix 形态间 audit 文件清理待 line-ab 根治 | release-191 | 2026-12-26 |

| matrix SUBPAGE-CENTER duo-unfolded-land bridge+diag（main 50519379923） | 景判读（bridge 景截图读到 Advanced 页：route settings→advanced→bridge 第二跳 push 未落定即截图，align 决策行认 Advanced 页 rail 形态放行；diag 景环检测误认内容面圆环 rightsFromRight=259.83） | 像素定性：bridge 产物图标题为 Advanced（MCP Bridge 行在位、桥页未呈现），所量返回钮为 Advanced 页钮且处 push 过渡位（钮心 44.0pt，settings/backup/diag 同轮钮心 48.7pt 像素圆拟合）；diag 产物图返回钮圆拟合钮心 48.7pt 与 settings 逐值同，CI 环检测 259.83 为误认。AS/AT 均未触 ChromeView/DuoRail/子页景代码（2906af32..451bb1d7 该面零 diff）。192 固定包复证；景落定门须认目标页标题/route 决策行而非仅 align 形态，归 line-ab | release-192 | 2026-12-26 |
| search-rotate framesGate+hold2（main 50519379923） | 景驱动（framesGate 帧时门：over25=7 maxMs=965 为 runner 帧抖动；hold2 tap-dead：旋转后 idb 点按落 EditorTextView 未聚焦搜索，target 坐标旋转后陈旧） | 同轮产品面全过：formP1/holdP1/closedP1/formL 均 PASS（搜索形态/聚焦/收起/横屏形态成立），失败层为帧时量测与景驱动坐标。定向轮 50527559054 复证；坐标须旋转后按新帧重算，归 line-ab | release-192 | 2026-12-26 |

## 登记纪律

- 新假红景先入册再隔离：机制类以日志证据定性（失败步+
  断言名+日志行），不得凭同头分叉直接归假红（产品竞态
  同头亦分叉，须定向轮定性）。
- 根治记账：同头连跑 3 次定向轮全绿才记根治；假红率以
  近 60 轮为基线、根治后新 30 轮对比回报。
- 到期处置：根治则删 quarantine 并销账；未根治则续期限
  并写明卡点与下一步，不静默延期。
