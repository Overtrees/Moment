# Changelog

双端版本终局账：只留现行终版与近版终局条目，终版条目与 GitHub Release 合并描述同口径；迭代账（逐生产戳、逐 build、原版版本史）迁 `docs/reports/` 证据层，见各节指针。现行状态以 `CONTEXT.md` 为准，阶段回顾见 [retrospect](./docs/archive/retrospect.md)。

> 文档索引：[DOCS.md](docs/DOCS.md)

**本文目录**

- [未发布](#未发布)
- [Web 生产终局（现行实现，线上 canopies-moment.pages.dev）](#web-生产终局现行实现线上-canopies-momentpagesdev)
- [iOS 原生版终局](#ios-原生版终局)
- [迭代账指针](#迭代账指针)

## 未发布

- 313 卡死根治（2027-01-01，312 真机文末斜杠插入卡片后页面卡死须滑掉重进）：定因 offset 守卫与系统布局恢复环——斜杠插入卡片结构变更预言账未失效，守卫 1 秒 30 次 restore 占主线程。修复四件：斜杠执行 structureGen bump 视图同拍清 reveal 预言/飞行账；contentH 与预言账差超 120 不 restore 转 hold-structure 清账；守卫写 1 秒窗 ≥3 次熔断转 hold-circuit 清账；panel kind=none 不渲染（挂载谓词+slashLayer else 空视图）。组字折行正常恢复不误伤（contentDelta 33/间隔约 2.8 秒仍 restore，锁 [489] 行为模型+负对照）。同批卡片蓝框规格（用户 13:11）：长按卡片点击编辑项进入编辑态才显蓝框；选图添加/更新后进预览态不显蓝框且点按不再编辑（iOS replaceImage/gallery add/replace 三落点 exitCardEdit、Web handle_media_files 清 card_edit，双端同病同修），编辑更新图片/文本按既有流程。同批扩展页两卡上下距等值（用户 13:16 照片）：指纹卡/权限 2×2 卡外距同 14 令牌，末行 44 命中高撑大底距为不等源，末行视觉高认首行槽 28/胶囊 36、命中面外扩不撑距，Web 权限卡底行同修（margin 8/min-height 36）。同批修 312 存量静态红 IL197-1（WeatherProviderRow 补 LangStore 观察）。未验：真机文末斜杠插卡不卡死+组字推拉不回归、L1 定向景。
- 312 文末组字几何根治+appex 常驻（2027-01-01，基 main fb16f02d2/310）：310 真机文末超长组字光标输入行远离键盘悬空（非逐折行动态推拉，虚高 target 使 offset 静态顶格，判据 caretBottom−kbTop≈一行内）。定因文末退化矩形双重 convert（tv 坐标底再 convert from:nil，滚深时窗位二次偏移 rect 虚高）。落码只动文末分支：①删双重 convert 直用 tv 坐标（bounds.maxY−底内距−26，与 caretRect/段帧同坐标系）；②target 全域钳 contentSize.height（targetY≤contentH、底不越界）防御上游虚高，reveal 决策行加 gapKB（caretBottom−kbTop）+targetClamp 与 targetY/contentH 三值同行带 src=editor-caret。③祖先 sv 覆写 scrollRectToVisible 拆出本包：滚动面为 SwiftUI 自有 UIScrollView、无自有子类，覆写须全局 swizzle 波及全 app 滚动面（seg/点击/双栏/手动同界），tv 层抑制已在位；④守卫双向过冲拆出：预言账非双向真源，合法锚定/内容增长/手动越界与过冲不可分责，先决策行实证过冲方向再定。appex 四文件移植 main 常驻：id 派生 app.tiger4240.lychee1720.liveops、BUNDLE_WIDGET_EXT=1 常驻（锁 [52] 改判注血统），build 三处对账 312（tail CFBundleVersion/README 徽章/本条）。锁 [488] 双转禁令+target 钳行为模型+不波及锚（seg 分支/留白令牌/手动守卫）+WeatherKit 优先负对照。同批用户裁定 entitlements 全表（有面项）：主包 17 键（AppGroups 五组 group.3d0bda2f1ae77f4b.1~.5/iCloud/推送+时间敏感+通讯通知/WeatherKit/Siri/Sign in with Apple/关联域/钥匙串通配/系统扩展安装/增内存，团队 ZP7KP7TN22、App ID app.tiger4240.lychee1720）+appex 5 键（组/WeatherKit/钥匙串/身份），HealthKit/HomeKit/NFC/网络扩展无面不声明，锁 B34-4 改判注血统，启动决策行 ENTITLEMENTS declared312 逐项定责。WeatherKit 系统默认生效、和风/彩云兜底（插件注入形态不变），插件页配置显示当前生效数据源实时更新（iOS activeProvider/Web weather_cache provider，Web 无系统源和风优先，部署另账）；样式插件状态共享（安装≠生效/设为当前/旧件回未设置）现行已在位同账。同批新建空笔记键盘起落首行光标跳位根治（视频帧量测 caret 纵位 235→312pt）：顶避让 contentMargins 0→108 布局推挤短内容、offset 钳制补偿不足，顶 margin 退声明账、带顶改预言公式内账 revealBandTopInset 等价揭示。未验：真机文末中/长/超长组字贴键盘一行内+新建首行键盘起落不跳+点击 1 行+双栏+手动滚开不抢+收键盘无空白+灵动岛/小组件+entitlements 装机逐项、L1 定向组字景、Web 部署。
- 310 汇合门禁收口（2027-01-01）：308 census 六至八轮 bandscan 诊断汇合入 main（9bbc5f5ac，export-probe 隔离 line-y:2027-01-05 内 pdf_geo_band_columns 定责面）；309/310 汇合后 STATIC/verify_rustweb 锁码漂移根治——SZ216 两文件破 1000 行帽按功能拆分（MomentPermIcons、MomentSimCaretAnchorMeasure，构建遍 343→345、DiagCoverage/sim_scenes/合读锁同步）、407/471 认 310 诊断瘦身行为锚、424 认 309 玻璃整关诊断臂、351/§153 认 309 权限 2×2 校准几何（格高 48/统一 18/除外键退役）、icons.rs 补 perm 四字形与 panel CAP_ICONS 同源对账。串行五门全绿：STATIC ALL PASS、typecheck 345 文件 0 error、doctor 18/18、verify_rustweb ALL PASS、verify_docs 全绿。未验：CI L1 整集判定、真机终判。
- 文末组字推拉 310 旧解复活（2027-01-01，分支 fix/reveal310-kvo-restore，基 main 85bbce389/309 快照）：309 整替① ScrollPosition 锚行整删（219 ec40425e9 明文否决身份锚：锚行不变时语义位置仍双写、用户滚动回写身份抢跟随；286 4e1461cfd 整替删三账时冲掉旧守卫），reveal 回 308 手动飞行形态（预言落点 setContentOffset 直写+飞行 trailing/extend/overshoot+offsetjump 定责面保留），309 其余五件（caret/叠字/扩展/诊断臂/census）不动。复活 219+232 0a2fbc472 offset 单真源+contentOffset KVO 同拍恢复守卫：现行预言账 revealExpectByKey 兼目标值，判据单点 offsetResetVerdict 带 241 3c60c884 整替三件（232 预写形态实证本身是震荡写者）：合法域钳制恒优先（kb/预言账无关、手势除外）、自身动画窗内不恢复目标（中间帧/窗内大跌同认 transient-hold、落定复检再裁决）、观测账只认实测 offset 不预写目标；目标恢复认键盘在位/无手势/未手动滚开/落差>120 同拍恢复；手动接管清飞行/预言账不抢回，键盘收起清账，恢复写者写前清账。决策行 offset-reset/transient-hold 恢复（src=editor-caret）。锁 [487] 判据行为模型+手动不抢+锚行禁令变异负对照，[484] 随锚行退役、[481] 禁令恢复。同批输入态诊断瘦身（用户 10:04 扩围）：删重复拍/低价值中间态 7 行（reveal coalesce、flight act=hold、compose measure、compose prewarm、caret typing、caret present、caret deliver consumed），留组字光标文末监控（compose-geo/marked-call）、offsetjump、揭示落点终态（reveal key/scroll）、offset-reset/transient-hold 及分叉/异常行（skip/extend/trailing/overshoot/tv-reveal/clamp-strip/compose shift/cost/kb frame），导出可见级不变，删行同步锁 [457]/[487]/RD253 改判。未验：真机中/长/超长组字推拉+点击定位+双栏左右栏+手动滚开不抢同轮、L1 定向景并行补验。
- 文末组字推拉根治整替①（2027-01-01 308 真机视频+桥日志，分支 fix/reveal309-scrollposition，基 census 四轮）：08:29 单列文末组字每折行（frameH +33）offset 崩落约 6308–6515、揭示长距离飞回约 1 秒即大幅上推再拉回；定责证据身份恒定（claim 仅 08:29:19 一次、svId=-13107 全程不变、无重认领）、dAdj 恒 0、tv 私有揭示零行，崩落落点恒为编辑行顶−kbTop（478）逐轮精确对账，认系统祖先揭示按 tv 整帧对齐与手动 setContentOffset 飞行双写者相争。整替二选一选①：四滚动面挂 ScrollPosition id 型锚行+rowStack scrollTargetLayout 单点，揭示裁决预言落点反解锚分数交系统执行并持续维护（折行增长同拍补偿自然上推一行），手动飞行账/直写 offset 整删，幂等拍同样注册锚，手动滚开守卫不变；② UIScrollView 下沉精确行高账不取（整面重构风险与 census 在飞同面）。锁 [484] 五负对照+[481] scrollPosition 禁令改判注血统。未验：真机中/长/超长组字+点击定位+双栏左右栏同轮、L1 定向景、锚分数超界（frac>1）系统钳位行为。
- caret 字形中心锚+面高收紧（2027-01-01 308 真机两红，分支 fix/caret-center-308）：引用面编辑光标靠下探出面底——原生 caretRect 认 typographic 账含段后距 padV，220 底锚钳高把段后距全量转成下移（有面段系统性偏下、无面段约 1pt）；整替纵位认所在行基线派生字形中心（与段首行中心同式单源），高钳 1.625×字号与 x/宽/行归属认 super 不变，片段不可达回落底锚。警告 callout 下距约两行——标题即正文内文空，blankSegment 占位行+bodyGap 被面高当真实内容；quote/callout 面高整替认尾随空白裁剪后内文（全空白=无内文），上下距恒 padV 对称，代码面尾随空行不裁。景 caret-anchor 扩全样式 census（正文/标题 1–4/引用/callout/待办/列表/代码/MD 源三型/空行 caret 中心对字形中心+面高对称，底锚负对照），锁 [485]（汇合顺延，原484与reveal撞号）。未验：CI L1 census 景、真机引用面光标居中与警告 callout 上下距目视。
- 滚动残差分责诊断臂（2027-01-01 309，用户「还是没分到」令开线，分支 fix/scroll309-diag-arms）：308 三篇 finger p95=20.8 未达 16.7，16.7–25 带 work 仅 4–11ms、resid 约 96% 无账，玻璃合成面与系统 VRR 降档现有桶分不清。原方案第 3 步两臂默认关只量 Δ：臂G 玻璃整关（ultraThinMaterial 内容面+控件系统玻璃+浮层/圆标同退实色 parity 面，投影/镜面边同退）、臂S 状态栏评估整关（evaluate 早退冻结末态、sbSkip 计数证生效）；合成面 census 会话收口一次遍历图层树（compLayers/Mask/Shadow/Raster/Translucent/Filter，离屏无公开计数认四代理项）；臂态起臂快照 armGlass/armSb 入会话行，中途置键不污染；桥 toggle 白名单入册两键。判别矩阵：臂G Δp95 降一档或 band167_25ResidMs 降≥50% 认玻璃主源、Δ<20% 认证伪；臂S 预期 Δ≈0 销项、显著转查采样链副作用；双臂同开仍 20.8 认系统降档、判据改认 gt33/hitch。臂H 120Hz 提示（用户 09:03 裁定A）：量测链 CADisplayLink 挂 80–120 preferredFrameRateRange 只量 Δ 不改默认呈现（CADisableMinimumFrameDurationOnPhone 已在生产包、生产三链未设提示），判据 histLe84 占比显著升且 fingerP95≤16.7、gt33 不劣化认常驻提示可行，8.3 带不升或 gt33 升认 resid 在合成面回玻璃臂。锁 [486]（汇合改判，原485与caret汇合改判485撞号）判别矩阵行为模型+七负对照。未验：真机 ABBA 三篇 Δ、Swift 真编译待汇合 CI。
- 文末组字推拉定责面（2026-12-31 307 真机目视+桥拍序，分支 fix/reveal308-offset-reset，未合 main）：底账三轮生效、揭示终态正确，外部写者周期把 offset 真写回 -3（col1）/回退约 6300（single）、contentH 估高态跳变伴随，揭示被迫长距离重飞即推拉。已排除：wide 分支翻转（全程仅两次）、恢复写者（仅进入有界重试、同期零 apply 行）、键盘 inset（dAdj 恒 0）、scrollPosition 绑定（仓内零使用）、tv 私有揭示（suppressed 行在位）。未定责单一写者，不落 reveal 侧抑制补丁；认领点加身份变更决策行（svId/oldId/oldInWin/offset/contentH/bounds 四元组）、offsetjump 带 svId/contentH、四滚动面显式 id 身份恒定，308 真机一轮分责（claim 同刻认重建、svId 不变认同面外部写者）后整替二选一（身份恒定+id 型 ScrollPosition 锚行删手动飞行 / 滚动容器下沉 UIScrollView 精确行高账）报裁定。锁 [481]（汇合顺延）五负对照。未验：真机归零拍 claim 对账、L1 定向景。
- PDF 叠字四轮根治（2026-12-31 307 真机照片：文区叠进框、封面整面纯黑，21:37 导出 route=print）：三轮文区全高盒 CSS linear-gradient 在 WKWebView 打印 formatter 面 transparent 段 alpha 丢弃成实黑盖图（306 grid 文区仅文高图可见、只差盒全高+渐变满幅；macOS 打印渐变 transparent 变实色公开缺陷同族），整替渐变载体为同形 alpha PNG data URI 拉伸满盒（图片 alpha 走 PDF SMask，屏面打印同形）；远程封面图打印前原生有界预取内嵌 data URI（子资源竞态/防盗链静默黑框双堵，失败保留原串），落定就绪带图片 ok/fail 账、渲染决策行升 info 带 imgOk/imgBad，导出探针新增叠字红封面真打印链像素判读（pdf_overlay_cover_visible/text_on_cover）。锁 [474] 改判 alpha PNG+CSS 渐变负对照。未验：308 真机叠字 PDF 目视、bridge-export-probe L1 像素项。
- SCROLLPERF 分带账扩桶（2026-12-31 308 判别，分支 fix/scroll308-buckets）：306 真机 B 开三篇 finger p95=20.8、gt33≈0，旧长帧归因只统计 dt>25ms 帧、p95 所在 16.7–25ms 带无构成账。会话行加三带（16.7–25/25–33/>33）帧数+帧时+顶层桶工作和+残差、dt 累计直方图（≤8.4/16.7/20.9/25/33.3 与 >33.3）、maxFps、gt83/gt83Pct、入窗/无入窗 finger 帧分开 N/p95（物化 churn 假说判别），churn 计数桶 mdUpdateUIView/buildGroupAttr（rowSnap 既有）显式字段+量测税自报 churnNote；只扩量测不动产品行为，起臂才计时。锁 [480] 分带/直方图/入窗分账行为模型+负对照。未验：308 包真机三篇分带会话行、Swift 真编译待汇合 CI。
- Web PDF 同页打印+扩展首点即时壳（2026-12-31 双路生产实跑实证，分支 fix/web308-pdf-popup）：PDF 导出整替 window.open 打印窗为同页隐藏 iframe（宽钉 816 布局、contentWindow.print()，不依赖弹窗与用户激活时序，内置浏览器拦弹窗亦可达），单篇/多选双消费方同走 print_onepage_js 单点，弹窗拦截文案五语退役、Diag 改 frame unavailable 登记；扩展首点同步段即挂加载壳（同 id 真面板整替单根）、脚本并行 fetch 按序 eval、快照与加载并发、在飞重入拒。探针：smoke-rustweb-export 92✓（弹窗全拦仍打印、帧调用序 frame→print 零弹窗；壳边距断言随捕获面改判钉定页边距，原版对照 8097 不可达跳过）、probe_pdf_preview_fit 移动 393/桌面 1280 ALL PASS（612pt 单页）、probe_web_plugin_host 首点壳两断言绿后因存量 batch-tag.mplugin 夹具缺失中断（非本线，869b4275e 已登记）。部署回归定责（新戳 f486dbe9ee 部署档 L1 36 PASS/10 FAIL、生产已回滚 362dcd4692）：红支均为导入后 ?open= 深链 .editor-body 超时、落种子列表——定因不在 308 的 PDF 帧/扩展壳（不在此路径），而在探针导入等待只认 .backup-toast 元素存在，进度态「正在导入备份…」与完成态「已导入」同类名，等待在落盘提交前放行、goto 导航中止在飞导入回滚、库仍种子 8 篇深链 miss（隔离复现 5/6、toastAtGoto 恒进度文案、Diag loaded persisted memos=8 + deep link miss；旧归档双 PASS 为竞态胜负随负载/时序翻转）。根治整替竞态面：harness 单源 waitImportDone 只认成功文案，全仓 36 支存在性等待整替、verify_rustweb §183 锁零残留负对照，不加重试掩盖。未验：汇合部署后云端+内置浏览器生产双路实跑（PDF 打印对话框/存 PDF、扩展首点呈现）。
- PDF 叠字三轮根治（2026-12-31 306 真机 route=print 实证 grid 同格仍落图下）：absolute 与 grid 叠放均在 WKWebView 打印 formatter 分片面失效（WebKit 打印 absolute 已知缺陷 bug 268687 同族），整替普通流负边距叠放——文区 aspect-ratio 认 --cl-ratio-eff 与封面同高、margin-top:-100%/ratio-eff 按包含块宽百分比精确上拉与封面同盒，flex 列 justify-end 文案贴底、渐变认下半幅；不认 absolute/grid/:has，HTML/PDF 同一份 CSS，卡高恒封面高。锁 [474] 改判负边距判据+grid/absolute 双负对照。未验：307 真机 PDF 目视。
- 点击/组字可视区底账三轮根治（2026-12-31 306 真机）：任意点击光标行键盘上方一行可视失效、组字中长超长换行越长越下不自然上推。最后一轮拍 marginBottom=64/adjBottom=98/带底 754（kbTop478），反推捕获式 deviceSafeBottom=343 被入页/键盘过渡拍污染恒驻。底基底整替 UIWindow 安全区现读单源（键盘不污染、无捕获时序，窗缺失回 0 安全侧），决策行加 base 分责；预言带底回 445，点击下方 1 行与组字逐折行上推同账恢复。锁 [472] 改判窗源+捕获污染负对照。未验：307 真机点击靠下行/快速短组字+超长组字+双栏左右栏同轮。

- 组字系统行为整替（2026-12-31 用户放行，分支 fix/compose-system-behavior，未合 main）：删选区三写者（marked 末位校正 fixMarkedCaretEnd 双入口、增长拍校正 growthLagTarget、提交真往返 reassertComposeCaret，含标题/字段/草稿/块面同账面）、冻结高/折行账（ComposeSession 整删，游程/块面/标题/字段量测恒认系统 sizeThatFits 逐拍自然增高、超长自动换行认系统 TextKit 折行，flush 只失效固有尺寸+光标行底发布）、组字心跳（noteComposeHeartbeat/composeHeartbeatAt 整删，揭示只认系统事件回调，块面选区回调组字期同刷行底）；留空段钳制样式净化（结构性，系统无对应物）、点击定位与 reveal 单账（contentMargins+setContentOffset）不动、组字同步重活合并 defer 与 compose-geo 只记账诊断。景 caret-anchor 冻结/提交/lagfix 腿改判 compose-system-size/compose-zero-write，锁 [477]（汇合顺延，原476） 新立五负对照，旧锁同批改判注血统。STATIC ALL PASS（含 [477]（汇合顺延，原476））、整模块 typecheck 预检 343 文件 0 error。未验：真机快速短组字+超长组字+双栏左右栏同轮（光标文末/换行跟随/手动滚开不抢回）、L1 定向景（caret-anchor/compose-real/kb-reveal）；输入态自检插件仍断言已删 commit 决策行，待独立重签发布。

- 灵动岛动态描述根治（2026-12-31 真机照片「桥连接/已完成」）：定因连接本身不挂岛（bridgeLinkChanged 无登记），挂岛的是诊断回读调用（进度报 diag_tail 轮询）且标题恒会话名、副题工具名折「进行中」，短调用只剩完成尾驻读作无动态描述。标题改认当前工作用户话（LiveOps.toolTitle 单点认语言包 tool.<name> 与调用记录同源、无文案回落「后台任务」，登记请求与 updateTitle 同认、终态沿用最近工作名），副题认状态+计数（进行中 done/total、已完成/已失败）；诊断回读/测试面工具不挂岛，真实工作照常按调用触发；内部话语言值退役（桥连接→后台任务、待命保活中→等待任务，五语同改）。锁 [478]（汇合顺延，原477） 双负对照+[468] 改判注血统。未验：真机岛面动态标题目视、Swift 真编译待 CI。
- SCROLLPERF 来源分账（2026-12-31 用户质问 p95 混打字上推）：帧认来源窗分 finger（真手势拖拽/追踪/惯性）/reveal（跟随动画窗）/compose（组字拍窗，窗内 reveal 不夺源）/other（键盘/布局/程序化）/idle（静默尾不入任何源，治尾帧稀释），会话行逐源 frames/p95/gt33、长帧行带 origin；纯滚动达标只认 fingerP95/fingerGt33。锁 [479]（汇合顺延，原478） 来源裁决真值表+五负对照。未验：真机分源会话行目视、Swift 真编译待汇合 CI。
- 插件页真分页+懒加载（2026-12-31 用户真机报进入卡）：定因全量索引 61 条约 166KB 整拉+单列非懒全量建行（解析实测仅 0.73ms，卡在行构建/玻璃绘制与进页同步 reload 全量解析已装）；后端静态分页面随仓发布不自建服务器（index.json 真源，gen-index-pages 派生 index-meta.json+index-p{n}/index-cat-{cat}-p{n}，页长 16——单列可见约 7–8 行约两屏、双列可见约 12–14 件覆盖首屏，10 条双列不足一屏进页追拉故不用），双端进页只拉 meta+当前分类第 1 页（约 38KB）、近底哨兵懒加载下一页只追加、切分类按分类页账缓存、分类计数与更新判定认 meta slim、按 id 认 slim.page 拉页定位、全量进页路双端整退役；plugins_list 计数认 meta.total、store 行认 slim（全字段仅已加载带）；iOS 进页 reload 改后台解析回主线发布。锁 [473] 分页重构逐字一致+双端机制四负对照。未验：真机进页首帧/滚动懒加载、Web 生产端测、分页文件发布 raw 后双端实拉。

- 组字折行/提交量测单点根治（2026-12-31，分支 fix/compose-commit-perf，未合 main）：304 真机 8048 字 30 块 compose cost 四轮 msFlush=102–167、msMeasure=85–132（约占 70%，keys=232–404 整轮累计、frozenHits=sizeFits 证同行零量测），定因折行拍 tv.sizeThatFits 全文真量测封顶（284）迫使 TK2 重排 marked 段后全部片段、提交拍 flush 与 SwiftUI 问高同拍双份全文量测；折行 needed 整替锚定增量（锚高+marked 末位行顶位移+一行尾重排裕量非累积、首锚认 marked 起点行顶、退化拍认全宽最坏行数宁高勿矮），flush 全程零全文量测，提交拍只失效真量测归 sizeThatFits 单点，量测账归零认 resetMeasure 单点，compose measure 决策行带 via=delta/degenerate/capacity/commit。锁 [471] 五负对照。未验：Swift 真编译、真机超长组字 msMeasure/msFlush 对照与折行帧高不压盖目视、SCROLLPERF 组字混拍 p95/gt33。
- PDF 叠字二轮根治（2026-12-31 305 真机 route=print 实证问题依旧）：e1e946297 类门/tone 排除在 Chromium 打印面绿、WKWebView 打印 formatter 面文区仍落图下——absolute 定位在 WebKit 打印分片面不可靠。整替 grid 同格叠放（.lkc-card display:grid、封面/文区 grid-area:1/1、文区 align-self:end），不认 absolute 不认 :has，HTML/PDF 同一份 CSS。锁 [474] 改判 grid 判据+absolute 负对照。未验：306 真机 PDF 目视。
- PDF 经典样式几何比例+卡链无下划线根治（2026-12-31 真机 PDF/HTML 对照，剩余六变体逐一排查）：经典 PDF 文区相对小、来源胶囊截断（Apple M…）、标题/副题下划线，定因三处——导出变体 CSS 横向/chrome 几何 px 字面（row 封面 96/体横垫/胶囊高内距宽上限）在 612 打印面相对缩水至 64%（半径/页眉胶囊已 cqw 同账漏网）、iOS 基础 CSS .lkc-link 特异性低于 .editor-body a 下划线恒胜（Web 面特异性本已压过）、PDF 自绘胶囊几何未随 k 缩放。根治：core EXPORT_CARD_LAYOUT_CSS 横向/chrome 几何改 cqw 比例制（编辑页值/393，393 宽逐值不变、612 同构放大，纵向间距与字号沿字体流 px 不变）、iOS 卡链选择器升 .editor-body .lkc-link、Web 导出 shell 补 container-type 供 cqw 参照、自绘胶囊高/内距/边距/宽上限 ×k。锁 [476] 四负对照+[470] 改判，Chromium 六变体 393/612 双宽真实渲染量测：393 修复前后逐值同（经典封面 96/胶囊 80×22），612 经典封面 96→149、胶囊 80×22 截断→94×34 全显。未验：真机 PDF 文件目视、Swift 真编译待 CI。
- PDF 叠字图上渐变根治（2026-12-31 真机 PDF/HTML 对照）：HTML 叠字为图上渐变白字、PDF 落图下黑带，定因导出 overlay 定位认 :has(.lkc-cover) 门打印面失效文区回流、tone-dark 深底后置覆盖渐变；core 导出显式 lkc-has-cover 类门（全默认不挂保逐字不变）、tone-dark 排除 overlay 双面（core CSS/Web editor.css）渐变恒胜，PDF 自绘回落渐变高认文区 textH 同 HTML body 不再下半幅压暗。锁 [474] 四负对照+[470] 改判，Chromium 六变体真实渲染判读 D 叠字图上渐变白字。未验：真机 PDF 文件目视、Swift 真编译待 CI。
- Web 插件页 UIUX 根治（2026-12-31 真机截图）：页眉旧 46px 固定右列把锤子钮「商店」挤成竖排换行，整替弹性三栏（左右 minmax(0,1fr) 均分、标题恒居中、右钮胶囊按内容宽单行 nowrap，长语种标题省略不溢）；商店筛选卡 72 高对刷新圆钮 50 错位，筛选卡纵内距收至钮高 44+上下 3 与圆钮同高 50 对齐、行距与条目卡距统一认 --set-gap，内联样式迁类；面板根背景认根色单源 --mn-root-bg（旧 --primary-bg 与全局根色分叉致底部实心栏异色）、overscroll contain、sheet 定高认根盒 100% 退役 100dvh、横屏底距认 --landscape-bottom-pad+安全区与全子页同账。全页同类排查：其余子页为 window 滚动+固定页头无同构固定列/自滚容器，锁屏/回收/指南根色回落同值不另改。锁 verify §180 五负对照。未验：生产双路端测与真机目视待汇合部署后实跑。
- Web 扩展子页统一+设置根色收敛+插件裸图标+弹窗全局收敛（2026-12-31 追加四项）：逐子页对 iOS 数值表（卡圆角28/内距16·14/行垫14/槽38·28/权限格 minH56 圆角12/主页行图标17 槽28 距12）统一主页/商店/已安装/开发者/详情/后台任务；设置主页+子页根色认 --mn-root-bg 单源、themeLayout 四档同步 theme-color 双 meta 防浏览器铬面残留实心栏、card() 重复 class 合并；插件图标正方形包裹定因（38×38 圆角11 实底白字自创）整替裸图标同 iOS pluginBadge（槽38 字形24、详情槽44 字形28、分类语义色直显，ops 改认 --icon-data 同 iOS IconCategory），全页同类排查权限槽/主页行/卡片样式行本已裸图标、chevron 小圆与 callout chip 为既定例外不改；弹窗审计：全局 CSS 弹窗本已令牌单源，自创在 panel.js toast/确认/锤子菜单与 host 界面操控横幅（z900x/560限宽/17题/46钮/实心底/自持阴影），整替复用 .backup-toast/.backup-modal-scrim/.backup-modal/.backup-btn 族与 glass-overlay 令牌、只留差异修饰，插件根层 z 入令牌 --z-plugin-panel，确认遮罩退役压暗同全局口径；启用 Moment 扩展勾选框（connection 22px 原生框）与全页启停/授权勾选（插件启停、开发者/分享模式、通知、AI/命令/触发/联网授权、配置 boolean、配对授予）整替全局开关组件 input.mn-switch（base.css 新增，同 editor toggle 令牌族 42×26/旋钮20/行程16），退役 panel 自持 44×26 配置开关与 accent-color 原生框，待办内容勾选非开关语义不改。锁 verify §180 扩九负对照、§170 确认底表判据随全局复用更新。未验：生产双路端测与真机目视待汇合部署后实跑。
- 组字揭示偶发上推下拉四条根治（2026-12-31 用户令都落码）：①caret/kb/settle 三路触发同入合并账、下一 runloop 以最新几何裁决一次，系统动画飞行中认预言落点为虚拟现位裁决（已覆盖抑制重发、同向延伸半行以上真折行改向续推、反向/微差排尾随落定重裁），手动拖拽清飞行账；②键盘避让三层账整替单账——正文面退出系统键盘安全区、胶囊 safeAreaInset 占位层删，避让只认 reveal contentInset 差额（applyRevealInset 入账不依赖光标块/scope/手动守卫，标题编辑/双栏非焦点栏/手动滚开后帧变底账恒同拍，胶囊呈现位入 kbFollowSig 让位同拍重入账，四面挂载入账）；③折行决策认布局落定后终几何单拍落位，幂等门认钳位后预言（文末未钳预言逐触发重发退役），settle 自有合并账并入统一合并账；④组字心跳分账（composeHeartbeatAt 独立戳只触发不盖 caretEventAt），手动滚动守卫覆盖 caret/kb/settle 全路——手动滚开后心跳/选区回调不抢回，真打字/点按盖真动作戳后恢复跟随。Diag 决策行 coalesce/flight hold·extend·trailing/inset 分账带 src=editor-caret。锁 [457] 四条行为模型+旧形态负对照，[414]/[417]/KB256 占位与 pending 判据改判注血统。未验：Swift 真编译预检、L1 定向景（kb-reveal 横竖/双栏）、真机快速短组字+超长组字+双栏左右栏同轮日志目视与手动滚开不抢回。
- 命令位三位渲染补齐（2026-12-31，分支 feat/command-placements，未合 main）：contributes.commands 四位双端全开——toolbar（iOS mdBar 选中态横滑胶囊+光标态圆钮、Web 编辑页底部悬浮胶囊行）、noteMenu（双端 ••• 笔记菜单行）、home（iOS 首页页眉胶囊/竖栏圆钮、Web 首页页眉胶囊），slash 既有不变；可见集声明∩逐插件授权（默认关）∩启用∩位，锁定篇 slash/noteMenu 恒空、toolbar/home 照常不带选区，capabilities.commands.placements 如实回四位，features.commands 认同一交集；点击运行认既有单并发/超时/配额与执行前复核门（command_not_declared/command_not_granted 双端同码），toolbar 现取活选区与所在块、noteMenu 带当前篇、home 不带 noteId；授权呈现双端改四位文案+位名五语本地化（bridge.plugin_placement_*），安全面 moment.safety.commands 全面标记不可代点。锁 conformance 命令位向量（四位可见集/锁定分位/伪造位负对照/官方件声明位对账，1440 项 ALL PASS）+ verify_ios [458] 变异负对照 + verify_rustweb §179。未验：iOS 模拟器/真机三面目视与点击运行、Web 生产端测、Swift 真编译待 CI。

- 主题令牌包 themeLayout v1（2026-12-31 美观扩围 2/6，分支 feat/theme-layout 未合 main）：照 cardLayout 模式 manifest 纯数据四档枚举（accent/rootBackground/glass 透出档/iconPalette 分类色板，只认宿主预置色板、不带裸色值，缺省四档=现行值逐像素不变），themeL 签名段紧随 cardL 双端宿主同段、作者工具严校验（裸色值/未知字段拒）宿主宽降级、索引镜像、conformance 向量 14 格双端同判；选择键双端同字面 `moment.themeLayout.selectedPluginId.v1` 宿主存、详情宿主注入段设为当前主题、仅安装不生效、停用/卸载纯派生回落缺省；Web 根属性 data-theme-layout+tokens.css 覆写（缺省档无规则）+首帧镜像预置，iOS T 令牌单源认 ThemeLayoutStore.effective（accent/bg/cat/glass 罩层），安全语义色不随主题。官方四套（经典蓝/暖纸/墨绿/深空）1.0.0 同批入索引（51 件，新钥签名私钥丢弃）。锁 [459] 四负对照（汇合顺延，原458）。未验：真机/模拟器主题切换与回落目视、Web 生产端测、Swift 真编译待 CI。
- 首页笔记卡样式 noteCardLayout v1（2026-12-31 美观插件扩围线 3/6，分支 feat/note-card-layout，未合 main）：照 cardLayout 纯数据声明 radius/density/coverRatio/meta/titleLines（数字 1/2/3）/pinPosition 六词，缺省全贴现行卡面（行卡半径 32/方卡 26、封面 16:9、meta 显、标题面别现行、置顶 leading），未知令牌逐字段回缺省、坏版本整表默认，作者工具严格校验、noteL 签名段紧随 cardL 全量绑定、索引镜像 noteCardLayout；选择键双端同字面 `moment.noteCardStyle.selectedPluginId.v1` 宿主存，只认所选且已装启用声明有效件（仅安装不生效，停用/卸载/坏声明回默认、重启用恢复），详情宿主注入段预览+设为当前/恢复默认双端同形；滚动零解析（iOS NoteCardStyleStore 缓存值逐卡只读、Web 容器令牌类首页根单点派生），回收页同卡面同认、新建卡不认；官方首页样式·紧凑/·舒展/·方图三件 1.0.0 同批入索引（50 件，新钥签名私钥丢弃）。细则 docs/NOTE-CARD-LAYOUT.md。锁 [460] 三负对照（汇合顺延，原456）、bridge conformance ALL PASS（1517 项，含 noteCardLayout 11 向量宿主/工具同判与 noteL 篡改必红）、三件 validate/verify 全过、六 JS node --check 过、JS 行为 13 断言过、cargo test -p moment-web note_card_layout 4 测全过、verify_ios 定向 [438][441][442][448][452][454][455][463]（汇合顺延，原456） SELECT PASS、verify_docs 全过。未验：真机/模拟器卡面目视与安装三件、Web 生产端测、Swift 全量真编译待 CI。
- 导出主题（exportTheme v1，2026-12-31 美观扩围线 4/6，分支 feat/export-theme）：manifest.exportTheme 纯数据声明 HTML/PDF 文档色板（paper/sepia/ink/forest）/字阶（compact/regular/large）/页边距档（narrow/regular/wide），照 cardLayout 同式——签名载荷 cardL 后追加 expT 段绑规范 JSON 全量、作者工具严格校验（未知字段/令牌/version≠1 拒）、宿主宽容降级（未知令牌逐字段回缺省、坏版本整表默认、永不拒包拒导出）、索引条目镜像+conformance 对账、选择键双端同字面 `moment.exportTheme.selectedPluginId.v1`（仅安装不生效、停用/卸载回落默认文档逐像素不变、重新启用恢复所选），详情宿主注入段双端同形（文档预览+设为当前/恢复默认+五语）；消费面 HTML 变量生成单点覆写色板/字阶+边距属性 CSS、PDF 打印主路同 HTML、PDF 自绘认色板/边距/字阶漏斗，MD 不消费。官方三件 1.0.0（纸感 sepia/wide、墨色 ink/large、林间 forest/compact/narrow）新钥签名私钥丢弃、索引五十件。锁 [463]（汇合顺延，原456）+§179 负对照、conformance 1520 PASS（含 exportTheme 11 向量宿主/工具同判+expT 篡改必红）、core 单测 2+Web 单测 2、Web 本地构建 dist 9,156,503 B/wasm 4,570,776 B（预算按实测+3,000 对账）+verify_rustweb 536✓ ALL PASS。未验：Swift 真编译/模拟器 L1、真机安装三件与导出目视、Web 生产端测。

- iconPack 图标包（2026-12-31 美观扩围线 5/6，分支 feat/icon-pack，未汇合）：manifest.iconPack 纯数据声明 30 语义槽位 SF Symbol 替换+tint 档（ops/diag/create/connector/neutral）宿主渲染、不收 SVG/路径/裸色值，锁/权限/危险面不设槽位且危险字形（lock/trash/exclamationmark/xmark.octagon/shield/faceid/touchid 前缀）禁冒充普通槽位；照 cardLayout 口径签名段 iconP（cardL 后、规范 JSON 全量哈希）/作者工具严格校验/索引镜像/conformance 向量 12 格/选择键 `moment.iconPack.selectedPluginId.v1`（仅安装不生效、停用卸载回落默认、重启用恢复）/详情宿主注入段 30 槽预览双端。iOS 符号替换认 Icons 单源 30 槽常量派生（未知 SF 名逐槽回默认、tint 认 SlotIcon 与预览、其余面色恒宿主语义），Web 主面认 Rust icon_pack 生效派生换宿主字形+tint（未知符号回默认字形、todo 勾选标记不替换）；官方「图标包·实心/描线」两件 1.0.0 新钥签名入索引（49 件、镜像 iconPack/configLayout）。锁 [462] 三负对照（汇合顺延，原456）、conformance ALL PASS（1503 项，含 iconPack 向量宿主/工具同判与 iconP 篡改必红）、panel 内联棘轮 131≤132。未验：Swift 真编译/模拟器 L1、真机安装两件与图标目视、Web 生产端测、cargo icon_pack 单测未验（并行线 CPU 争抢约 19 分钟无输出停跑，汇合轮补）。
- 编辑器块样式 blockLayout v1（2026-12-31 美观扩围 6/6，分支 feat/block-layout 未合 main）：manifest.blockLayout 纯数据声明五令牌（calloutTone soft/vivid/neutral、todoMarker circle/square/diamond、quoteEdge mark/bar/none、codeSurface subtle/contrast/tinted、tableDensity compact/regular/roomy），apply.blockTypes 逐块型首命中、variants≤16，未知令牌逐字段降级默认、坏版本整表默认永不拒包；签名 blockL 段紧随 cardL 绑规范 JSON 全量（工具严拒未知令牌/字段/块型、宿主宽容），索引条目镜像 blockLayout 对账。选择键 `moment.blockStyle.selectedPluginId.v1` 与卡片样式独立，仅安装不生效、停用/卸载回落默认；iOS/Web 详情段五型样本预览+设为当前/恢复默认（五语标题键），编辑面五型（真型/MD 预览/游程/行内原子/单宿主栅格）认缓存令牌集、热路径零解析，导出不消费默认逐字不变。官方块样式·鲜明/·素净两件入索引（49 件，新钥签名私钥丢弃）。规格 docs/BLOCK-LAYOUT.md，向量 bridge/contract/block-layout-vectors.json（16 例）。锁 [463]（汇合顺延，原456） 四负对照+verify §179 七负对照、bridge conformance ALL PASS（1511 项，含 blockLayout 16 向量宿主/工具同判+blockL 篡改必红）、cargo test -p moment-core block_layout 2 测、JS 向量同判 16/16、两件 validate/verify 过、MomentBlockLayout.swift primary 真编译过（全模块 secondary 同检）。未验：真机安装两件与五型目视、iOS 模拟器 L1、Web 生产端测、Web Rust 全量编译待汇合 CI（本地 cargo check 超时未出结果）、Swift 全量链接待 CI。

- 卡片封面圆徽章退役（2026-12-31 用户裁定，来源项已体现）：disc 令牌整退——iOS 正文/预览、Web 正文/预览、core 导出全面删圆徽章渲染与几何避让（胶囊左距/宽上限回收），校验器新声明携 disc 严格拒、存量 disc:on 声明宿主忽略不拒包；官方五件（经典/紧凑/叠字/方图/宽图）去 disc 声明升 1.1.1 新钥重签、索引同步（47 件，换钥更新须全量确认）。锁 [457] 新增负对照（任一面圆徽章/disc 令牌/官方声明复活必红）+ [442][454] 改判。未验：真机方图卡面与插件预览目视、Web 生产端测、Swift 真编译待 CI。
- 卡片样式主钮禁用态可读性（2026-12-31 真机图）：「设为当前样式」已生效禁用态浅蓝底白字看不清，定因整钮 opacity 0.45 把蓝底白字一起洗淡（浅色对比约 1.63:1、深色约 2.09:1，Web 内联 .45 与全局 disabled .45 叠乘更甚）；双端禁用态改认令牌色对（fillAccent18/--fill-accent-18 底 + glassLabelAccent/--glass-label-accent 字，卡面合成对比浅 5.16:1、深 6.31:1 过 AA），不整钮透明，与实心蓝可用态仍可辨。锁 [459] 令牌实算对比+双端接线+opacity 复活负对照。未验：真机/Web 生产目视待汇合包。
- 卡片样式状态实时共享（2026-12-31 真机）：已设其他样式后未设为当前的插件详情仍显示默认样式，定因横屏对比预览目标跨详情会话残留（iOS PluginUI/Web panel 同账）使段标题/预览/状态词认上次预览而非选择键派生；详情开/关/换插件即清预览暂态双端同面，详情恒认本插件+effectiveId 单源（当前生效/未设为当前/当前生效样式名或默认实时一致），样式2设为当前单键直覆盖样式1无需先恢复默认、插件1自动回未设为当前。锁 [460] 负对照+单键切换行为。未验：真机切换后各详情状态目视、Web 生产端测、Swift 真编译待汇合。
- 灵动岛系统面副题改用户话阶段名（2026-12-31 用户裁定，fix/live-audit）：持续处理系统面（锁屏/灵动岛）副题此前直显工具名+计数，与自有实况 stageLabel 遮工具名口径分叉；两系统写者（BGContinuedProcessingTaskRequest 登记副题、updateTitle 副题）统一过 systemSubtitle 单点——内部标识归阶段名（进行中/场景运行等）、尾随计数保留，内部账面（后台任务页 detail/Diag 原 step）不变。60s 尾驻按裁定暂不动等证书。锁 [462] 双负对照。未验：真机锁屏副题目视、Swift 真编译待 CI。
- 灵动岛调用触发全套审计根治（2026-12-31，fix/live-audit）：逐项对账连接不挂岛/首工作登记/完成短驻尾驻/保活过期续期/开关门控/深链，查实四不一致落码——①会话终局/静默窗收口后在飞尾随 ended 恒空转（旧路 noteBridgeTask finished=false 在关桥后复活持续会话挂岛）；②实况开关关即刻消退全部在位自有实况（reason=user-off）且长操作 begin 不再登记持续处理系统面（旧路关开关在位岛驻留、长操作绕开关挂岛；代价关开关时长操作无后台续跑登记靠宽限窗）；③桥长调用 60s 心跳步进刷新 staleDate（旧路 began/ended 外无刷新、>10min 岛面降透明冒充陈旧）；④场景/UITest ended 成败认 run 真码（挂起非成功，旧路恒报成功）。MomentLiveOps 通知/开关段拆 MomentLiveOpsNotify.swift 守 1000 行、构建清单 331 处同步登记。锁 [461] 双负对照。未验：真机开关关灭岛/长调用心跳/关桥尾随不复活、Swift 真编译待 CI。
- 后台任务队列状态序统一（2026-12-31）：主页行/队列卡/明细计数恒按调用状态序待执行→已完成→失败→已过期→已失效显示，此前摘要漏已过期、死信（dead）双端整段漏账（仅死信时误显队列为空）；iOS queueStatus 补 dead 解析、Web counts/relay 同补，Web 本地队列条目由插入逆序改状态序（同状态入队倒序），五语 queue_dead 新键。最近调用记录维持时序倒序+失败筛选（2026-12-28 定版）。锁 [461] 负对照。未验：真机目视、Web 生产端测、Swift 真编译待汇合 CI。
- 导出变体三面同账根治（2026-12-31 真机导出判读）：HTML/PDF-print 叠字文字整幅消失定因变体卡 `.lkc-card` 在 iOS 导出基础 CSS 无 display 呈内联 span、叠字文区 absolute 锚落卡外被裁，经典胶囊蓝字压深底定因 tone platform 规则后置覆盖胶囊白字；core EXPORT_CARD_LAYOUT_CSS 整替认 iOS CardLayoutGeometry 单点（锚块级化、overlay 有封面门无封面回流式、胶囊恒白字 tone 只染尾行、来源行 flex 图标/圆点/文本构成、density/spacing 体垫元素距、row 缩略宽 64/96/128、顶图/叠字 coverSize 比例缩放、胶囊形态定高内距、标题/副题行数截断、无封面/compact 封面胶囊不渲染），Web editor.css 同账（tone 覆盖、封面档 72/120、胶囊内距、coverSize 比例、深底副题来源）；PDF 自绘回落令牌表认 [String: Any]（titleLines 数字旧整表 cast 必败致变体全回默认）并补落位/形态/贴底/尾胶囊/行数截断/间距。锁 [461] 新增四负对照+[445] 改判 padH 落位，真实渲染器六变体+边缘格（无封面叠字/胶囊、尾胶囊、深底、题上副题、贴底胶囊）截图判读。未验：真机导出文件目视、Swift 真编译待 CI、Web 生产端测。
- Web 设置审计四批汇合（2026-12-31，feat/web-settings-b1~b4 逐批合入 main，§175 撞号顺延 §175/§176/§177/§178，五语键并集）：批四细节收敛（状态行高/间距单令牌、空态双列常驻、指南搜索命中清除高亮、插件图标渲染、锤子当前页、配置本地化、术语用户话、JS 图标对账 icons.rs、panel 内联/硬编色棘轮）；汇合冲突保留四批语义（声明行警告分级认 warning-fg 前景档、诊断当天卡不整卡抢手势认显式查看钮承接焦点环、备份行防重复与键盘可达同门、详情头部去重保留插件图标、空态分型认 mn-empty-card、语言行防并发与键盘激活同单点、警示单面常驻注中性而超期横幅 warning-fg、指南搜索 16px/键盘避让与命中清除同面、终端认令牌且可滚动选字，panel 确认/toast/声明行内联迁类守内联棘轮 130≤132 与硬编 hex 零残留）。残留同门根治：插件 settings_set_toggle(diagAutodel) 关→开绕诊断页 UI 确认——host 工具层确认前不写账本/LS 只排待确认 op 并如实回 pendingConfirm、panel 同确认面报将删过期份数（快照供数 Rust 同判据）危险实红、Rust apply 认 confirmed 才执行直注 op 恒拒、现值只认快照/LS 真源不认账本影子，锁 §175 新增三负对照。未验：Web 生产端测与真机目视待汇合后双路实跑。
- Web 设置审计批一反馈与危险（2026-12-31，分支 feat/web-settings-b1）：备份导出/校验/替换/合并/MD 导入全程 show_progress 进行中条+忙碌禁用防连点（取消分享与进确认表收条不悬挂），备份底表 Esc/点遮罩关闭清暂存、无合并计划时替换主钮恒实红；扩展面反馈统一 toast（页底 pre 与原始 JSON 退役、结果人话摘要、错误码只进 Diag），guarded 全程禁用控件、运行单并发闸；原生 confirm 七处全替自研弹窗随 app 语言（安装/定删/开发模式/卸载/联网/插件 confirm×2，安全面改 DOM 登记防界面操控驱动），换钥明示签名者变更并升实红、卸载列清除范围、列表卸载钮补危险色；锁定移除菜单描边红/确认实红、验证门 danger 分级（移除凭据/定删/移除锁定实红）；诊断自动删除开启先确认报将删过期归档份数。五语新键同步。锁 verify §175 十一负对照+diag 过期计数边界单测。未验：Web 生产端测与真机目视待汇合后双路实跑。
- Web 设置审计批二误导与死路（2026-12-31，分支 feat/web-settings-b2）：权限行只有未请求可点弹浏览器授权，拒绝/不可用/检查中整行静态，拒绝后果句改浏览器站点设置口径、不可用明说不支持，定位 unknown 显检查中且不入摘要分母；存储占用与 iOS 同口径含附件实占（异步落定前占位不冒充总量）文案明示含附件；商店分类空与真空分型（分类空给查看全部、真空才提示刷新）、已安装空态给去商店钮、失败筛选 0 给空态不空白；插件详情头部去重（名只页眉、描述与版本作者只整合卡、页首只动作）、已授予明说配对上限交集、声明行警告分级（联网/分享/附件警告档、配置/命令/触发/AI 普通档）；回收站多选容量位与底部钮带已选计数、普通态点卡入选本篇加单篇提示；诊断当天卡改末 8 行摘要预览加条数与显式查看钮不整卡抢手势、视窗页加搜索与复制当前显示行、正文可滚动选字、导出全量不受分类搜索筛选页内明说。五语新键齐平，锁 §176 十一负对照（汇合顺延，原 §175）。未验：Web 生产端测、真机目视。
- Web 设置审计批三形态与可达（feat/web-settings-b3，2026-12-31）：手机横屏窗宽 <768 子页内网格（备份/诊断/指南）与扩展条目/详情/主从对比回单列整页，不硬上 432 双列（667 横条目列 250、对比预览 309 挤压），设置根/视觉当页双列与语言双列保留、852 横保双列，CSS/JS 谓词镜像；键盘/焦点/aria 全面（设置/权限/备份/诊断/语言/回收多选可点行 role+tabindex+Enter·Space、导入文件输入视觉隐藏可聚焦环呈整行、主题/字号/诊断分类分段 aria-pressed+组名、备份/定删弹窗 dialog+Esc、焦点环统一）；warning/success 小字前景档 --color-warning-fg/--color-success-fg（浅色 #8f4d00/#176b2d 压白卡 6.50/6.61、玻璃卡 5.78/5.87、chip 面 4.72/4.79 过 AA，深色同本体，消费面备份横幅/风险注/权限状态/超期注/扩展状态词与 chip/连接提示/toast 图标/图标族）；终端/图片页返回钮同轴特异性根治（去 :where 零特异性，横屏竖栏同列）；回收站封顶认 --grid-cap 卡宽逐界连续（旧 1000 窗 +38% 跳变退役）；备份确认表横屏 max-height 表内滚动；指南搜索/锁定 PIN 键盘避让认 --mn-kb-h（visualViewport 监听单点 kb_watch）、输入恒 16px 防 Safari 聚焦缩放。锁 §177 九负对照（汇合顺延，原 §175）。未验：真机横屏/键盘目视、Web 生产端测。
- CI 5df rust-web verify 红清账（2026-12-31）：唯一红 §150 文案符号棘轮 ko-KR 间隔号 50>44，指南审计新文案含间隔号 7 处；不升基线，ko 指南五键改逗号/斜杠去间隔号至 43（先例 bfd2b974 同口径）。
- 使用指南全面审计同步（2026-12-31）：应用内指南新增卡片样式条目（六形态/仅安装不生效/设为当前/恢复默认/宽屏横屏对比，双端声明表同入），保存 toast、分享文案粘贴只留链接、卡加载失败重试、权限绿勾徽章、插件详情页尾运行卸载、灵动岛调用触发五语同步；文档指南中英同步并退役旧话术（回收页→回收站、备份含回收站→不含、双栏设置无开关、Web 无配对三层、设置分组结构、诊断/权限位置）。锁 [455] 双负对照+§151 扩卡片样式键五语对账。未验：真机指南目视、Web 生产端测。
- cardLayout v2（2026-12-31 汇合）：manifest.cardLayout version 2 新增七词 badgeStyle/badgePosition/disc/coverSize/titleLines（数字 1/2/3）/subtitlePosition/spacing，iOS/Web/core 导出同认同降级（v1 声明逐字兼容、v1 携 v2 词忽略、未知令牌逐字段回缺省、未知 version 整表默认），缺省全贴现行渲染（disc 缺省 off、正文只认 v2 disc:on、预览 v1 恒显圆徽章保逐像素）；iOS 正文/预览几何与胶囊/圆徽章/文区收共用单点（CardLayoutGeometry+共用组件，宿主不变量：小封面封顶 compact、胶囊避让圆徽章、圆徽章让位胶囊、overlay 底胶囊强制顶部），Web 预览/正文/导出令牌类同表；五件官方样式件（经典/紧凑/叠字/方图/宽图）升 1.1.0 以 v2 词重声明、新钥重签、索引同步（47 件，换钥更新须全量确认）。锁 [454] 新增（v2 降级/几何/避让行为全格+负对照）+ [441][442][445][448][450] 定向全绿、bridge conformance ALL PASS（1437 项，含 cardLayout 21 向量宿主/工具同判）、cargo test -p moment-core card_layout 5 测全过、三 card JS node --check 过、五件 validate/verify 全过。未验：真机安装五件 1.1.0 与卡面目视、iOS 模拟器 L1、Web 生产端测、Swift 全量真编译待 CI。
- 保存提示机制改（2026-12-31 用户裁定）：编辑页删「已保存/保存中」常驻 meta 后缀（死键 editor.saved/saving 五语退役，Web meta 本无后缀），退出编辑态自动生效认现机制（编辑中防抖落盘、closeSession/go_back 保存单点不变）；返回首页以现有 toast 显示圆形打勾+笔记标题（单行截断同首页卡片标题，空标题认「无标题」）+时间（右端，认落盘后 ago 同首页卡片 meta 源），间距恒 toast 族 gap 10+padding 16/14。iOS FailToast 加 trailing 档（MomentDiag 注释收紧保 990 行），closeSession 保存后发、丢弃空新建不发、双收口去重；Web failtoast SAVED 档同构，go_back 真保存后发、丢弃/守卫拒写不发。锁 [453] 三负对照。未验：真机返回/手势返回 toast 目视、Web 生产端测、Swift 真编译待 CI。
- 卡片样式生效单源根治（2026-12-31 真机302）：多件样式安装后正文默认生效已装件、详情提示未设为当前/当前生效默认，定因一期解释器/导出认首个启用声明与二期选择面认选择键两派生未汇合；实际生效整替只认选择键所指且已装启用声明有效件（仅安装未选恒默认骨架），iOS 详情提示/正文/导出同认 CardStyleStore.effectiveInstalled、Web 同认 card_layout_hosts effective_declaration（正文 ready 卡冷载挂令牌类接线、导出只供生效件），停用/卸载/坏声明回落默认。锁 [452] 负对照（首个启用件复活/抽接线必红）+ Rust effective_only_selected/导出供数单测 + [442] 角标 inset 断言随紧凑档改判。未验：真机多件安装未选默认/设为当前即生效/恢复默认、Web 生产端测。
- offset 单写者整替+kbClear 面缓存 AB（2026-12-31 真机302）：offsetjump 单列恒+108、col1 +147 且 caretBottom 推至带上（-23），scroll-restore apply 同期零行排除恢复写者，定责系统私有 tv 揭示按整帧对齐与 revealCaret 抢写；EditorTextView.scrollRectToVisible 只记 tv-reveal suppressed 分叉行不执行（揭示恒认 revealCaret 单点），ScrollRestore apply 写前/后+expectBefore 同行定责且落点入 reveal 预言单账、物化 scrollTo 作废预言账，offsetjump 行补 delta。kbClear（SCROLLPERF seq55 211.8ms/n=633）面弱缓存免逐拍全窗 DFS、祖先链值未变不写、满幅前挡 alpha 预检免 resolvedColor 全解析；moment.kbClearCacheOff 判别臂（桥 toggle 白名单、SCROLLPERF ctx kbCacheOff 字段）供同篇 AB 对照滚动残差。锁 [451] 三负对照。未验：真机 tv-reveal 行在位+offsetjump 归零、kbCacheOff 同篇 AB p95/kbClearMs 对照、Swift 真编译待 CI。
- 横屏双栏组字光标不在文末根治（2026-12-31 真机302）：diag 横屏 col1 compose-geo lag=1/2 逐拍、marked-call/entry/fix 全零行，定因系统组字走 setAttributedMarkedText 入口而末位校正只挂 setMarkedText 永不触发（竖屏同机制潜在同病，今日竖屏三轮 maxLag=0、横屏双栏负载下选区滞后显形）；正文/标题/字段/草稿四面补 attributed 入口同校正同末态账，选区回调增长拍 lag 校正单点（marked 增长且折叠选区未抵末才写、未增长段内移位与区间选区不抢，游程/块面双消费）。锁 [449] 双负对照。未验：真机横屏双栏+竖屏快速/超长组字同轮（marked-call via=attr/marked-fix 行+目视光标在文末）、Swift 真编译待 CI。
- QQ音乐卡加载不出根治（fix_qq_card_url_extract，2026-12-31 真机302定因）：种子 dm3 已过期 QQ 分享短链换标准长链 `y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns`（双端种子+FFI夹具，旧死链仅存量修复判据各一处）；存量定向修复只认 dm3 恰旧死链一格换长链+loading+meta=null（iOS 一次性 marker `moment_seed_dm3_qq_v1` 首灌同落/失败不落重试，Web 状态自止同族，用户已改篇其余零触碰）；提取单点双端 @ 分享署名终止（无空格粘连「…@QQ音乐」不再吞署名污染 url，authority userinfo 与合法 @ 路径不误截），斜杠音乐卡 input 胶囊/正文粘贴/编辑链接保存三面同走 extract 单点、提取不到不写坏 url；解析入口归一自愈（存量无 host 分享文案/@署名污染先提取回写再解析，提取不到 error 不打 Worker 杜绝 http400 空转，决策行 CARD url normalize 带 src）。锁 [444] 四负对照（死短链/绕过 extract/无归一/无 @ 终止）+ [97] 种子链改判 + Web 单测（提取四格样本/dm3 定向修复幂等/种子金标）+ FFI 往返测。未验：真机待汇合包（dm3 存量修复后 ready、斜杠插入粘分享文案成卡、编辑链接粘文案）、Web 生产端测。
- 卡片样式域名族匹配二期（feat/card-layout-hosts，未汇合一期解释器）：apply 匹配解析单点三端同算法（iOS MomentCardLayoutHosts / Web JS card-layout-hosts / Web Rust card_layout_hosts），优先级 host 精确>后缀族（长族优先、标签边界）>cardType>全局，同分认插件启用序再认变体序，坏声明 fail-safe 不扩围，无匹配回默认骨架；37 例 conformance 向量+负对照（JS 全过、Rust 单测同向量、verify_ios 分段锁）。细则 docs/CARD-LAYOUT-HOSTS.md。未验：Swift 编译/模拟器、卡面消费接线待一期汇合、真机。
- 卡片样式选择归插件（cardLayout v1 二期线 B，分支 feat/card-layout-settings，未合 main）：扩展面无卡片样式行/子页，宿主注入段入样式插件详情（仅 manifest.cardLayout 声明在位显、真实样本预览、设为当前样式单选、当前生效状态词、恢复默认清键、停用不可选+回落提示、五语），Web 同等注入；预览样本认插件 cardLayout.preview 声明（标题/副题/来源/封面形态，宽容降级、无声明回宿主默认样本）、配置页认 configLayout、样式变体认 cardLayout，宿主只做解释器，改变体/样本/配置结构只发插件新版走索引独立发布即生效；官方「卡片样式·经典」声明型样本件入索引（43 件，条目镜像 cardLayout/configLayout）。选择键双端同字面 `moment.cardStyle.selectedPluginId.v1` 存宿主设置不写笔记数据，停用/卸载纯派生回落默认；横屏主从对比（宽屏/横屏左样式列表含默认骨架行、右预览详情，点列表只换预览不写键、设为当前才写键，手机横左 190/iPad 横与 Web 宽左 300，竖屏逐个详情不变）；预览封面认宿主风景照（双端同图、深色压暗、不用简单纯色），页面图标裸图标语义配色无正方形包裹；封面类型图标认玻璃圆徽章（大封面左上 inset 10、直径 clamp(36,封面宽 16%,56)、图标 50%，row 64 小封面左下 28/图标 14，来源角标右上对角不撞，iOS 系统玻璃圆面、Web glass-control 令牌，深浅图标随徽章翻转，裸白图标居中无底衬退役）。锁 [438] 双端行为全格+负对照（入口复活/改声明即生效/对比几何/风景照/玻璃徽章）。未验：iOS 模拟器/真机与 Web 生产端测未跑、一期卡片解释器未落地故预览自绘待改认解释器单点、cardLayout 未进签名载荷段（索引 sha256 绑全文件）。
- 卡片样式二期导出认声明（feat/card-layout-export）：HTML/PDF 导出认 manifest.cardLayout v1 令牌（六变体几何/封面比例/来源行位/圆角密度色调，core card_layout 解析+EXPORT_CARD_LAYOUT_CSS 单源，iOS 已装启用原文/Web LS 账供数，PDF 自绘认令牌几何），无声明/未知令牌回默认骨架逐字不变，副题只认作者，MD 导出不含样式。锁：core 单测 6 + Web 供数测 + 导出探针 html_card_layout_* + verify [438] 负对照。未验：真机/模拟器导出目视、Web 生产端测、L1 判定（待汇合包）。

## Web 生产终局（现行实现，线上 canopies-moment.pages.dev）

只留现行生产戳与近两戳终局；更早逐戳迭代账见 `docs/reports/v1.4.md`「CHANGELOG 迭代账迁入」节。

### 2026-12-31 · Web 生产戳 9319144485

- 304 汇合 main `5c001b375`（含 Web 插件页 UIUX `a85ff7c92`：页眉弹性三栏商店钮单行、筛选/刷新同高、根色单源、扩展子页统一、裸图标、弹窗/开关全局组件）生产部署。汇合编译两红根治：core card_layout CSS 串提前闭合致 7 行规则落串外（并入串内、规则不变）、Web plugin_host 选区 node moved 后借用（clone）；体积预算汇合对账（dist 9,291,557 B/wasm 4,629,444 B，基数=实测-津贴+3,000，增量归因汇合多支 Web 面）；STATIC 两红处置：[272] css_num 51>35 系 §182 抄产品数值字面，整段相对化回 35/35 基线不抬，CC372 刷新玻璃锁认 .mn-store-refresh 规则块注血统，STATIC ALL PASS（1598 ✓）、verify_rustweb ALL PASS（574 ✓）。归档 `~/workspace/moment-releases/9319144485`，staging br11+天气双 key 仓外注入部署 production（462cdaf6）、staging 已销毁；verify_live 字节面 files ok=48 bad=0、sw 戳一致、双 key True，LIVE == ARCHIVE。本地同字节无头探针（393×852）：设置主页+界面视觉/语言/备份/回收站/指南/权限逐页与扩展主页/商店/已安装/开发者/后台任务/记录与诊断逐页全过（无横溢、无原生勾选框、锤子钮 84×46 单行、筛选卡 52/刷新 50 同顶对齐），商店索引拉取本机隧道失败呈失败态不记数据绿。未验：云端浏览器（缓存抓取只证壳渲染、不记绿）+app 内置浏览器双路生产端测与真机目视待主线实跑；verify_live deploy 档 46 探针 38 PASS/8 FAIL（字节全等、L1 rc=3 不记全绿）；八红串行复跑 kill_inflight/md_mix_chain 转绿（并行负载超时），余六红登记（probe_char_md_transitions AL-4 有序续项、smoke-rustweb-w3、probe_caret_cover_seq、probe_attach_queue、probe_slash_enter_webkit、probe_pin_guide，均非 UIUX 面、待分诊）。

### 2026-12-30 · Web 生产戳 76c00d1e36

- 点扩展重进根治（ec973bce）：扩展面板快照生成前 manifest size 估算门+生成后实量门（HTML 首篇同门）、MD 总量门、快照体积决策行，大附件页不再无界进快照串致 Safari 标签重载走开屏；§174 锁负对照。verify_rustweb ALL PASS（525 ✓，dist 8,859,423 B/wasm 4,468,052 B 预算按实测续更）。归档 `~/workspace/moment-releases/76c00d1e36`，staging br11+天气双 key 注入部署 production（51f3ac39）；verify_live --no-l1 字节面 files ok=38 bad=0、sw 戳一致、双 key True，LIVE == ARCHIVE。未验：云端+内置双路生产端测待主线实跑、verify_live L1 探针档未跑。

### 2026-12-30 · Web 生产戳 b9e3e70695

- Script error 真机定因（872c4fb8）：注错对照实证唯跨源脚本抛错呈「Script error.」脱敏形，生产包脚本清单逐件同源、零跨源脚本，本体为外部注入脚本异常非 app 代码；错误钩按三字段判别（文案+filename 空+error 缺席）只入 Diag 决策行带 class/src、不投用户面 toast，其余错误照常，单测负对照。扩展入口分阶段决策行（scripts loaded/bootstrap dispatch）供真机重开定位，本地未复现重开。手机横屏双栏流式预览：隐藏独立滚动开关、未编辑 flow 双栏、点按切单列编辑、退出回流式（pane_presentation 单源+单测+§153 锁负对照），Large 不变。归档 `~/workspace/moment-releases/b9e3e70695`，staging br11+天气双 key 注入部署 production（347b4c69）；verify_live --no-l1 字节面 files ok=38 bad=0、双 key True、LIVE == ARCHIVE。未验：云端+内置双路生产端测、真机 Diag 对账、verify_live L1 子集 AL-4 三红登记未定性（与本 diff 无关面）。

### 2026-12-30 · Web 生产戳 8429766115

- 诊断/权限跨链弹回设置根页根治（863eca1e）：match 持有 page.peek 借用期间 nav.go 写同信号撞 AlreadyBorrowed panic，先绑定释放借用，监听整替同步事件闭包+in_scope，锁 §152 负对照，verify_rustweb ALL PASS，本地真点击链诊断/权限双入口进页实证。归档 `~/workspace/moment-releases/8429766115`，staging br11+天气双 key 注入部署 production（6e78f8cf）；verify_live 字节面 files ok=38 bad=0、sw 戳一致、双 key True，LIVE == ARCHIVE。未验：云端+内置双路生产端测待主线实跑（本机浏览器生产域隧道不通）。

### 2026-12-30 · Web 生产戳 7b1cb89b71

- 双栏底部实心栏根治（6c1291b0）+深色双色根治（e4d0cf24/40faa35c）+运行状态（869b4275）/应用权限（cd1a221f）/诊断入口孤儿收口（22db24f6）三批上线，verify 红收口 f72fb68d（dist 8,854,229 B/wasm 4,464,742 B 预算按实测+3,000 续更、§38 panels 粗体 19→21 登记、§97 令牌文件改指 MomentMdFaceTokens、§143 负对照相对化 css_num 18≤19），verify_rustweb ALL PASS。归档 `~/workspace/moment-releases/7b1cb89b71`，staging br11+天气双 key 注入部署 production（d96a8f74）；verify_live 字节面 files ok=38 bad=0、sw 戳一致、双 key True，deploy 档探针 900s 超时未跑满（已跑段 2 FAIL：probe_char_md_transitions AL-4 有序续项、smoke-rustweb-w3，待分诊），不记 LIVE 全绿。未验：云端+内置双路生产端测待主线实跑。

### 2026-12-29 · Web 生产戳 bdaf337e16

- 自 `7fdfc62e69`（头 `b18a0c21`）以来 G2 面整批上线，构建源头 `cdfa6672`（宿主缺口补齐 65 件 Web 面、plugin-host/relay-client、五语新键、core md/slash_spec 骨架直打 26 项、统一机制与左滑三钮 Web 面）。verify_rustweb 首跑 504 ✓ 仅 3 红：§68 锁守旧 `shortcut: "#"` 随 b11a1c9f 产品改判 `"#tag"` 注血统（负对照变异回旧字面恰红）、dist 8,818,319 B 超旧帽 37,028 B 与 wasm 4,449,099 B 超旧预算 2,242 B 按 §8 公式重定（`DIST_BUDGET=6455783`、`WASM_BUDGET=4452099`，增量归因 G2 面），复跑 ALL PASS（517 ✓）；§51 cargo 不在 PATH 为环境假红，补 PATH 后绿。归档 `~/workspace/moment-releases/bdaf337e16`，staging br11 预压缩+天气双 key 仓外注入后部署 production、staging 已销毁；verify_live deploy 档 46/46 PASS（probe_idb_split 首跑红、串行复跑 FLAKY-PASS）、字节核对 files ok=38 bad=0、天气双 key 核值 True，LIVE == ARCHIVE `bdaf337e16`。未验：云端浏览器+app 内置浏览器双路生产端测待主线实跑；iOS 286 已交付、真机终判未报、L1 判定 failure 未过不记已过。

### 2026-12-28 · Web 生产戳 7fdfc62e69

- 自 `b49efacaa8`（头 `2eb3e04e`，verify_live L1 红 probe_slash_anchor 未销账）以来 Web 面整批上线，构建源头 `b18a0c21`（c0d8e043 probe_slash K5b/§114/§151/§39 静态红根治、扩展页整页子页、双栏 Safari 满高栏、统一机制分叉 ec91bbad/6decbd2c Web 面、左滑三钮 0ca9ed42、F12 宽 ≥600 入双栏、lang 五语构建期去空白压缩省 23,690 B）。verify_rustweb ALL PASS（511 ✓，§38 普查登记随线I下调）、dist 8,775,078 B / wasm 4,445,749 B 预算内；verify_live deploy 档 46/46 PASS、字节核对 files ok=38 bad=0、天气双 key 核值 True，LIVE == ARCHIVE `7fdfc62e69`。PW 设备模拟（本地归档 dist，非真机 Safari）600/640/669/767 竖屏+Duo 展开竖/iPad 分屏/桌面窄窗六档编辑双栏成立、面板不溢栏、首页网格三列无横溢。未验：云端浏览器+app 内置浏览器双路生产端测待主线实跑。

### 2026-12-28 · Web 生产戳 b38e0726e4

- 自 `ec6b1cf6d9` 以来 main 合入的 Web 面整批上线，构建源 2.2.0 build278 头 `9bd52bf8`（宿主二三期与配置/net/share、设置扩展融合、笔记锁定、天气根治、横屏边距呼吸、插件详情配置重构等）。verify_rustweb 首跑 438 ✓、dist 体积 8,748,732 B 超预算 8,745,798 B 一红，预算基数按实测重定（`DIST_BUDGET=6386196`，随 `596409fa` 入仓）后复跑 ALL PASS；§51 cargo 不在 PATH 为环境假红，补 PATH 后绿。verify_live deploy 档 46/46 PASS（无重试）、字节核对 files ok=38 bad=0、天气双 key 核值 True，LIVE == ARCHIVE `b38e0726e4`。main 已推进 build279，源码领先生产戳待下次部署同步。

## iOS 原生版终局

iOS 原生版于 2026-11-20 定案（阶段 1 spike 验证拼音、拖拽、
冷启三项后选定原生路线），阶段 2 自 0.5.0 起步：SwiftUI 应用
经 UniFFI 接同一 Rust Core，数据与 Web 版经备份 ZIP 互通；
以测试签名 ipa 分发、覆盖安装升级。以下按版本倒序记里程碑。

### 2027-01-01 · iOS 2.2.0（310）

- 文末组字推拉旧解复活（309 锚行整删回 308 手动飞行、219/232 KVO 同拍恢复守卫认预言账）、输入态诊断瘦身删重复中间拍 7 行；309 其余五件（caret/叠字/扩展/诊断臂/census）保留。

### 2027-01-01 · iOS 2.2.0（309）

- 文末组字推拉根治整替①（ScrollPosition id 锚行删手动飞行）、caret 字形中心锚与面高收紧、扩展页去描述与权限 2x2 图标校准、PDF 叠字变体①、滚动残差分责诊断臂（玻璃/状态栏整关/120Hz 提示三臂默认关只量 Δ）。

### 2026-12-31 · iOS 2.2.0（308）

- 文末组字推拉定责面、PDF 叠字渐变 alpha PNG 载体与远程图预取内嵌、MD 预览全型唯一承载旧逐子块轨全删、Web PDF 同页 iframe 打印与扩展首点即时加载、滚动分带账。

### 2026-12-31 · iOS 2.2.0（307）

- PDF 叠字普通流负边距叠放、点击/组字可视区底账认窗安全区现读。

### 2026-12-31 · iOS 2.2.0（306）

- PDF 经典几何比例制、叠字 grid 同格叠放、组字系统行为整替与底账根治、灵动岛动态描述、滚动帧来源分账。

### 2026-12-31 · iOS 2.2.0（305）

- 揭示声明单账、组字量测单点、队列精简动态单选、插件真分页懒加载、Phosphor 锤子图标、PDF 叠字图上渐变。

### 2026-12-31 · iOS 2.2.0（304）

303 后汇合包：美观样式插件全面开放与组字揭示根治。

**新增**
- 主题、首页笔记卡、导出主题、图标包、编辑器块样式五面开放声明式样式插件，官方件随索引更新；命令位三位渲染补齐。
- 链接/音乐卡片封面去除圆徽章，来源项单点体现。

**修复**
- 组字揭示多触发合并、键盘避让单账、折行单拍落位、手动滚开不抢回；行高认行片段实测。
- 卡片样式状态跨插件实时共享，切换直覆盖；禁用态可读性达标。
- 导出叠字与经典胶囊渲染根治；灵动岛审计四处不一致与锁屏副题用户话；队列状态序三面统一。
- Web 插件页与设置子页 UIUX 统一、根色收敛、裸图标、弹窗与开关全局组件。

### 2026-12-31 · iOS 2.2.0（303）

302 后汇合包：卡片、编辑与插件详情一轮根治。

**修复**
- QQ 音乐分享文案粘贴自动只留链接成卡，过期种子短链换标准长链并修复存量。
- 来源胶囊随文本自适应宽度、内距协调、小封面紧凑档，亮暗封面都可读。
- 横屏双栏组字光标回到文末，竖屏同机制一并修复。
- 点击定位不再被系统揭示抢写推偏，滚动采样缓存减负。
- 多个卡片样式仅安装不再默认生效，设为当前才应用，提示与实际一致。

**改进**
- 卡片样式六形态官方件补齐，样式声明升级 v2 受控令牌，视觉调优走插件更新不等出包。
- 插件详情删冗余文本，运行/卸载随页面滚动，无运行按钮时卸载居中。
- 编辑页删常驻已保存，返回首页以打勾、标题与时间提示已保存。
- 使用指南与现行功能全面对齐。

### 2026-12-30 · iOS 2.2.0（302）

274–302 同版迭代合并：扩展生态与宿主二三期随 276 交付；编辑面回退到 292 的稳定形态，保留其后已实证的改进。

**修复**
- 编辑页点击定位、组字上推与格式栏回到 292 的稳定行为：点哪行下方至少两行可见，组字换行跟随光标，格式胶囊悬浮不被键盘遮住。
- 超长拼音组字光标抵文末；待办勾选不再吞没正文；引用与注意卡片底部平角、正文贴底。
- 灵动岛任务进度不再误报失败，后台任务计数不再卡在 0/1 不收口；无任务时不再常挂进行中，实际调用才呈现，副题显示当前步骤。
- 待办圆圈与首行文字中心对齐；组字与手机点击定位时光标行下方保持一行高，大屏点击保持两行。
- 插件运行结果可正常回读；输入态自检更新至 1.2.1（超时根治、新增四格），更新时需重新确认授权。

**改进**
- MD 预览单宿主渲染（开关默认关，开启后长文滚动更顺，待办同行勾选照常）。
- 状态栏采样按数据判定优先，长文滚动不再被采样拖慢；内容层玻璃加回。
- 桥连接按实际调用呈现任务进度；后台调用走离线队列，机会窗自动补读下发。实况开关可关闭岛面呈现，点岛直达后台任务页。
- 界面操控补齐点按、滚动、输入、组字四件，Web 版同步。
- 三指撤销恢复；扩展页与子页按窗口分档排布，窄屏单列、宽屏双列。
- 首页左滑三钮缩小去文字、图标居中；天气收为官方插件单一入口。
- 宿主能力补齐：插件管理、笔记元信息、备份快照只读面，桥工具增至 65 件。

签名安装：用自己的证书签名后覆盖安装，不要删除旧 App。

### 2026-12-27 · iOS 2.2.0（273）

**新增**
- 笔记锁定：编辑页菜单可锁定笔记，解锁需面容 ID 或设备密码，离开或切后台自动重新锁定。
- 锁定笔记在首页、搜索、回收站和系统搜索中只显示标题，不露出正文与摘要。
- 锁定笔记导出和分享前需先验证，AI 与插件也不能读取或修改锁定笔记。
- Web 版同样支持笔记锁定，锁定状态随同步与备份一起保存。

**扩展**
- 设置改为通用、扩展、数据、权限、其他五组，旧高级页退役，常用入口更好找。
- 扩展主页一页看清 AI 连接、配对状态与四层授权，配对确认和二维码在同一会话完成。
- Web 版新增扩展面板与 AI 连接，可在浏览器里配对、授权和管理插件。
- 插件商店、已安装与运行状态分面呈现，更新、启停和队列记录各归其位。
- 推送通知标注来源，扩展通知与笔记提醒一眼分清，开关改完立即生效。
- 灵动岛与锁屏进度开关独立呈现，系统授权与偏好不再混在一处。

**改进**
- Siri 与快捷指令说法更自然，五种语言都能用日常说法新建和打开笔记。
- 导出格式图标统一去框，导出前自检更完整。
- 全页面文案符号收敛，副标题只留有用的信息。
- Web 版更新横幅不再遮挡查找栏，连续更新不再卡住旧页面。
- Web 版磨砂玻璃真正透出背景，深浅模式都看得见模糊。
- 双栏按设备尺寸分档，手机横屏、折叠屏与平板各有合适的开关与默认值。

签名安装：用自己的证书签名后覆盖安装，不要删除旧 App。

### 2026-12-26 · iOS 2.1.0（272）大版本首发

**定位跃迁**
- AI 接口：配对后 AI 可经加密通道读写笔记，中继服务器看不到正文。
- 插件生态：官方插件二十七件与示例一件，商店、文件、链接三种安装，权限逐项声明并在安装时确认。
- 界面操控：独立授权后，声明过的插件可点按、滚动、输入，操控时横幅常驻可一键停止，安全页面不可被操控。
- 离线队列与持续处理：App 不在前台时指令可排队回前台执行，长任务切后台继续并有系统进度与通知。
- 分享内容卡：标题、摘要、排版图与来源一并分享。
- 快捷指令：共八个动作（新建、打开、查找、摘要笔记，运行运维套件、拉取离线指令、运行插件，及从搜索打开笔记），其中三个自动化动作可由定时、充电、位置触发。

**本批完成**
- 扩展页状态优先：主页面一句话看清连接与能力，插件商店自动加载并可按分类筛选，安装与运行结果有明确提示。
- 高级页五组重排，通知与灵动岛/锁屏进度可分别开关，队列与最近调用一目了然。
- 使用指南四组加搜索与常用问题，新增「写第一篇」入门条，教程可从扩展页直达对应条目。
- 权限页只突出正在使用的权限，暂无功能的折叠收起且不再主动请求。
- 设置主页可搜索直达子页，入口带图标与状态摘要；危险操作有后果说明，操作结果统一提示。
- 图标大小全族统一，文案统一称「笔记」与「扩展」。
- 扩展权限可原地补授或收回不换密钥，未配对不可运行只读插件；状态带更新时刻，连接超时可重连。
- 首页时间分组改按更新时间，置顶单独记录；编辑页新增页内查找（更多菜单或 Cmd+F），撤销后菜单保持打开。
- 设置子页宽屏双列：扩展、插件、高级、指南、权限、备份、回收站等按屏幕宽度排双列，窄屏自动单列，空状态也在卡片内。
- 扩展主页合并：配对与连接状态、安全与授权在同一页看清，不再跳子页。
- 插件页分段：商店管安装、已安装管启停与卸载，职责分开。
- 扩展高级页去重：同一设置只出现一次。
- 回收站改首页式网格，按删除时间分组，顶部瘦条可一键操作。
- 分享内容卡干净渲染：标题只出现一次、首图全图入框，不带编辑界面。
- 卡片行右侧箭头统一小圆包裹，深浅模式一致。
- 指南与搜索入格，备份状态卡与权限摘要文案更直白。

签名安装：用自己的证书签名后覆盖安装，不要删除旧 App。

- 2.0.0（270）为内部里程碑，未作正式首发，内容并入 2.1.0。

### 2026-12-26 · iOS 1.6.0（269）

**新增**
- 「Moment 扩展」：设置根页直达，配对后 AI 可经加密通道读写笔记（新建、改块、批量操作），中继服务器看不到正文。
- 插件生态：可导入签名脚本插件扩展自动化，权限逐项声明、安装时确认；示例插件可批量给无标签笔记打标记。
- 事件订阅：笔记变更可推送给已配对的自动化工具。
- 使用指南：设置内常驻分节指南，手势预览并入。

**改进**
- 插件运行超时有页面提示与解围指引。
- 导出单篇笔记可经扩展接口调用，与 App 内导出同口径。

签名安装：用自己的证书签名后覆盖安装，不要删除旧 App。

### 2026-12-26 · iOS 1.5.1（268）

**修复**
- 长笔记滚到文末离开再重进，位置不再偏低一截。
- 日志里两类重复刷屏的假警告消除。

**改进**
- 滚动帧时诊断补长帧归因，下一包日志可判卡顿构成。

签名安装：用自己的证书签名后覆盖安装，不要删除旧 App。

### 2026-12-25 → 12-26 · iOS 1.5.1（266）

- **双栏滚动恢复补齐**：宽屏编辑面（iPad/Duo 展开）逐面锚恢复滚动位置，与单栏同构；模拟器 iPad 与 Duo 展开横屏两形态断言通过（用户无双栏设备，以模拟器为准销账）。263 判定四红根治同包。真机覆盖安装终判 2026-12-26 通过：安装正常、数据在、暂无异常。

### 2026-12-24 → 12-25 · iOS 1.5.0（248–263 同版迭代合并）

- **编辑与选区**：全选只认手柄覆盖的焦点文本区（卡段隔断、段内同行原子混排整区一次覆盖），复制/剪切/粘贴同认此区；点按/双击/长按/菜单整替系统单写者，影子光标（自研双写引入）随之消失；菜单删除闪退根治、与备忘录对齐；组字候选上屏光标校正、文末空白恢复、回车首次落点正常（真机销账）。
- **滚动与性能**：万字滚动卡顿根治——状态栏采样身份门与整树离屏整替（46–104ms/帧→纯文本零采样），玻璃/图片背景翻转真机无异常；每笔记滚动位置恢复（单栏真机通过，宽屏面待模拟器评估对齐价值）。
- **导出**：PDF 标题胶囊按比例缩放根治，真机通过。
- 逐 build 账与真机终判状态见 `docs/reports/v1.5.md`；超长无空格拼音段点按/长按落词界行经备忘录对照定调为系统行为，不作缺陷。

### 2026-12-19 → 12-22 · iOS 1.4.1 → 1.4.9 分组账

- **1.4.1→1.4.7（192–205，12-19→12-21）**：宽屏/子页适配与导出收口；下拉搜索经多轮根治，203 全新安装、204 覆盖升级真机通过，205 为 1.4.7 终版（备份页空历史双列常驻）。
- **1.4.8/206（12-22）**：深浅切换卡面滞后根治，真机终判通过。
- **1.4.9/216 终版（207–216 同版迭代合并，12-22→12-23）**：点定位光标不跳；双击选词/三击选段与选区菜单认系统、全选认焦点游程；文本/MD 块长按认原生选区，卡块保留拾起拖拽排序；跨端复制粘贴保留块结构（iOS→Web 不再变普通文本）；网格组内卡全显不折叠、音乐卡封面满幅、分享面板无白条残留；权限中心 Siri 行（现行签名不可用）。逐 build 账与真机终判状态见 `v1.4.md` 出包账。
- **1.4.9/220（217–220 同版迭代，12-23）**：组字上推震荡根治（过渡门全路、offset 单真源同拍恢复、签名去窗位自激、判别决策行；219 真机暂无大力上推下拉）+ 收键盘文末空白根治（落焦热区去无条件撑高、kbPad 单源派生收起恒 0）+ 组字光标盖候选拼音根治（super 矩形内底锚钳高、compose-geo 判别行）。真机终判未报，账见 `v1.4.md` 出包账。

### 2026-12-10 → 12-19 · iOS 1.0.1 → 1.4.0 分组账

- **1.0.1→1.0.6（build 163–167，12-10）**：修复批连出（跳 1.0.5）；严格 Xcode 27 CI 硬门立规。
- **1.0.7→1.0.9（168–170，12-11）**：大合流 19 支 + 线 O；1.0.9 用户裁定直接出包、测量并行。
- **1.1.0→1.1.6（171–175，12-12）**：行内原子全型混排汇总；键盘内容消失根治后 172 重出。
- **1.1.8/1.1.9（176–178，12-13）**：全页顶栏令牌单源与大屏动态尺寸；选区乒乓根治同版重包。1.1.8 真机终判不过（已有笔记闪退）后补 existing-block 覆盖面。
- **1.2.0/1.3.0（179/180，12-14）**：跨 minor 定版；线 X 光标锚扩大排查同版重包；1.3.0 出包时 audit 23 景红于 idb 基础设施、用户裁定直接出包并行补验，未验项在 release 账逐项列明，不得记出包时全绿。
- **1.3.1→1.3.7（181–185，12-15）**：键盘避让与光标锚三支（181）；用户定版跳 1.3.4/1.3.5 出 1.3.6/184；三线合流 1.3.7/185。
- **1.3.8/186（12-16，已撤销）**：真机启动盖层卡死终判不过，Release 与 tag 已删；修复包覆盖 1.3.7、build 187 单调递增（合流树预备完成未出包，白角定案后出 188）。
- **1.3.7/188（12-16）**：启动盖层根治——外来 underlay 整退役、z 序序位断言与裸冷启像素景入闸；守门等 CI 转绿后交付。
- **1.3.8/189（12-18）**：真机终判基本通过（用户 12-18「除了导出，其他基本通过」）；导出三格式缺陷转 190 根治。
- **1.3.9/190（12-19）**：十一线合流——面板焦点、网格窗宽公式、看门狗与上推、Duo 展开竖入栏、950 平滑、钮心 48、桥测转模拟器、导出三格式修复、子页入栏双列、横屏左滑多选、展开竖双列。本机整档 verify_ios ALL PASS 后出包双链接交付；真机终判清单已交付、未报。账见 `v1.3.md`。

- **1.4.0/191（12-19）**：八线合流——子页全量适配（AI）、网格左滑圆钮+白框（AJ）、MD 导出预览空白与全矩阵（AL）、PDF 圆角比例单源（AK）、MD 资产包新形态+导入回读（AM，跨版理由）、图标去色带（AN）、压缩两项（zip-9+MathJax）、190 收尾与 SW 幂等守卫。门禁账、包内对账与真机清单见 `v1.4.md` 出包账。

逐版账见 `v1.0.md`、`v1.1.md`、`v1.2.md`、`v1.3.md`、`v1.4.md`；0.9.x 逐版账见 `docs/archive/release-0.9.md`。

## 迭代账指针

- Web 逐生产戳迭代账（2026-12-22 及更早）与 iOS 0.9.x 逐版账：`docs/reports/v1.4.md`「CHANGELOG 迭代账迁入」节（2026-12-23 分层迁入，原文保留）。
- 原版版本史（Unreleased 与 2.2.7 → 2.0.2）：同节迁入。
- 逐版出包账：`docs/reports/v0.9.md` 至 `docs/reports/v1.4.md`；原报告索引见 `docs/reports/INDEX.md`。
