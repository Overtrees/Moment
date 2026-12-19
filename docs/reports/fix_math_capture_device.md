# fix_math_capture_device — 公式捕获真机定罪 + 机制修复

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/refactor_math_jsc_svg.md 取代


分支 `fix/math-capture-device`，基线 main 465d0c7e（0.9.90）。不出包、不推送；本线收官后主线组版并亲自桥跑判读。

## §0 定罪结论速览

| # | 命题 | 分级 | 依据 |
|---|---|---|---|
| 1 | 诚实层（验墨/重试/终败带 reason）在 0.9.90 真机 proven 活 | proven | 三跑 Diag 同指纹：queued → blank try=1/2 → failed reason=blank |
| 2 | 断点在捕获段之内、量测段之外：FFI 出 MathML、DOM 排版、JS 量测三环 proven 活 | proven | blank 行只在 measure 成功（w/h>0）后经 captureAttempt 发出；ffi 失败走 reason=ffi、量测失败走 reason=measure，三跑皆 blank |
| 3 | 验墨计数器假阴性——本地数学层 proven 不成立 | proven（本地）/ 真机待探针终判 | 合成缓冲双口径等价实验（§1）；真机同图双口径已入产品（inkVerdict + inkdiverge 行），探针同图对读 |
| 4 | 承载形态（不在可见合成树内 ⇒ WebKit 不产绘制帧）为捕获无墨主因 | inferred（强） | 两旧形态（离屏 -4000 / 窗底层 alpha 0）真机同败；可见承载的块公式同页 proven 能绘（§2）；探针三格真机分判 |
| 5 | 快照矩形坐标口径为次因候选 | inferred（弱） | 矩形误读多数变体仍应含字形像素、难解释恒零；探针 full/fullall 两墨量分判 |
| 6 | 绘制时序（等待不足）基本排除 | inferred | 等待梯 0.15/0.4/0.9 × 3 次、三跑全公式恒零——慢绘不会如此一致 |
| 7 | 斜杠步位置选单定罪 | proven | 源码行序 + zh-CN 语言包标题 + 真机三跑 actual=code 三方一致（§4） |
| 8 | 场景 run 预算失守（失败路顶格 >90s、run_timeout 掩 step_failed） | proven | 等待清单逐项加总（§4） |

## §1 实验一：像素真值（图真空白 vs 计数器假阴性）

**本地半（已做，proven）**：合成像素缓冲（6×4、字形像素 alpha ∈ {255,128,20,17}、余 0）上复算两口径——
- 主口径（`inkPixels`）：CGContext 以 premultipliedLast 绘制后数 alpha>16。source-over 合成到透明黑上 alpha_out = src_a（与颜色预乘无关），故主口径 ≡ 源 alpha 平面计数。
- 第二口径（新增 `inkPixelsRaw`/`alphaPlane`）：直读 CGImage 数据供给字节、按 alphaInfo 定偏移、按 bytesPerRow 步进。
- 结果：premultipliedLast 布局 A=B=真值=5；premultipliedFirst + 行步填充（stride+8）布局 B=5；全空白缓冲 A=B=0。**两口径数学等价、空白双零**——计数器层在算法面无假阴性空间；残余可能只在 CGContext 绘制本身对真机快照格式的异常，那只能由真机同图对读判。

**真机半（探针承载，判读法见 §7）**：产品捕获已改双口径判定（`inkVerdict`：门取 max、零/非零分歧记 `MATH inline inkdiverge 'tex' ctx=<a> raw=<b>`）；探针每格 snap 图同记 ctx 口径（snap=）与直读口径（raw=）+ ASCII 墨图 + PNG 字节数。判读：snap=0 ∧ raw>0 或墨图见字形 ⇒ 计数器翻案；三口径同零 ∧ 墨图全点 ⇒ 图真空白定案。

## §2 实验二：捕获面解剖（源码逐段）

捕获链（MathImageStore）：`entry → pump（FFI renderMathml → loadHTMLString）→ didFinish（measureJS 量测）→ captureAttempt（等待 → takeSnapshot(cfg.rect) → inkPixels）→ finishCurrent`。

- **量测先行**：captureAttempt 仅在量测成功后被调；0.9.90 真机 blank 行存在 ⇒ 该机上 DOM 已排版、量测矩形为真（q、E=mc^2 尺寸量级与 0.9.88 时代 ready 行的 25x10 同族）。
- **承载沿革**：0.9.89 形态 = 帧 (-4000,-4000) + alpha 1 + `win.addSubview`（窗口顶层但整幅移出可视区）；0.9.90 形态 = 帧 (0,0) + alpha 0 + `win.insertSubview(at: 0)`（窗底层、根 VC 视图之下）。两形态真机同败（0.9.89 的 ready 行为无验墨盖章、用户目检恒空白；0.9.90 验墨恒零）。
- **对照组（proven）**：块级公式 MdMathView = SwiftUI 层级内的**可见** WKWebView、同为 core MathML、同 `loadHTMLString`——真机渲染正常（用户实证）。变量收敛到两项：承载可见性、像素提取方式（快照 vs 直接呈现）。
- **仓内第二数据点（降格）**：MomentSvgRaster 沿用离屏形态 + takeSnapshot，其报告称该形态「已在产线运行」——出处正是 MathImageStore 本身（循环论证），且 SVG 光栅无独立真机像素证据存档。故「离屏快照在产线 proven」的旧共识**作废**，仓内不存在非可见承载快照成功的 proven 先例。
- **窗口/key 前提**：`ensureWebView` 取 keyWindow 的时点在首个 pump（编辑器行构建期、窗口已 key），且 webview 一经创建终身复用——若首挂脱靶将终身脱树而无任何记行。此面旧代码零判读，本线补 `MATH host` 事实行（win/key/alpha/depth 每进程一次）+ 脱树补挂记行（`MATH host reattach`）。

## §3 实验三：语境分离

- **场景语境**：proven 败（三跑同指纹，含主线 21:44 第三跑的对照步）。
- **普通呈现语境**：0.9.90 装机后无用户新公式的 fresh 捕获样本存档（21:24 的 jdjdjdj/x ready 行为 0.9.89 旧机制产物、无 ink 字段，不构成本版活证）——此格如实标 **unknown**，不以场景结论冒充。补证法已随产品落地：装机后主线/用户打开任意含**新**公式的备忘，`MATH inline ready … ink=<n> via=<面>` 行即普通语境账面（探针的 prod 格只判场景语境内的生产路）。

## §4 场景侧定罪

**斜杠位置选单（proven）**：斜杠步喂 "/inline" 后等 `selAct == mathInline`、从不移动选择。过滤实算（SlashCmds.rows，query="inline"）：命中 = hay(title+sub+kw+ty+py) 含 "inline" 的七令——bold/italic/highlight/code/link/mathInline/strikethrough（inline_ 家族）；排序键 starts() 对七令全 1（无 title/kw/py 以 "inline" 起头），次序由 title 的 zh-Hans-CN localeCompare 定：代码（dài）< 高亮（gāo）< 加粗（jiā）< 链接（liàn）< 删除线（shān）< 斜体（xié）< 行内公式（xíng）。**mathInline 恒末行、slashSel 恒起 0 ⇒ selAct 恒 "code"**——与真机三跑 actual 逐字一致。修法：按身份选中（`selectSlashIdentity`：走面板自有 moveSel 具名入口逐行步进、每步直读 selAct 至身份命中、步界 = 面板 count），与键盘导航同体、零位置假设。

**run 预算（proven）**：run 总预算 90s（UITestRunContext.deadline）。旧场景失败路顶格：斜杠步 ≈42s（waitState 5 + doneOrder 8 + math/display 各 8 + …）、对照步 13 检查 × 8s ≈ 104s——单步即超预算，run_timeout 必然掩盖 step_failed（三跑中后两跑实况）。修法（§5）后：成功路 ≈30s、捕获全灭失败路顶格 ≈80s < 90s，逐项入账于场景头注与 mathSettleMs 推导注。

## §5 修复（整机制、非叠补丁）

**产品（MomentMdViews.swift）**
1. **承载**：`hostInViewTree` 单点——挂关键窗口**根视图**底层（与可见内容同一图层树、被应用内容整幅覆住）、alpha 恒 1、禁交互；`ensureHosted` 每作业复核脱树补挂 + `MATH host` 事实行。旧两形态代码全删（窗底层/alpha 0 赋值零残留由 MC182-2 锁）。
2. **捕获面级联**（`captureSurfaces`，单次尝试内）：snap（快照原矩形）→ full（快照整幅、`cropToRect` 按实际像素比裁原矩形、scale 回填使点尺寸守恒）→ draw（`drawHierarchyImage`，afterScreenUpdates 强制一轮更新）。每面过双口径墨门，首个有墨面经 finishCurrent 入 ready（`via=snap|full|draw` 入账）；三面皆空才计一次 blank，blank 行带三面墨量（`snap=/full=/draw=`）；单面失败记 -1 续行、不再整单收口。尝试间等待梯与 3 次上限、6s 看门狗、ready 唯一写入点——原构造不变。
3. **双口径墨门**（`inkVerdict`）：主口径 `inkPixels`（绘制归一）+ 直读口径 `inkPixelsRaw`（`alphaPlane`），门取 max（空白定义 = 双口径同零），零/非零分歧记 inkdiverge。DC 普查 md 模块锚同步增三（inkdiverge / MATH host / MATH probe）。
4. **探针**（`MathCaptureProbe` + 场景 `math_capture_probe`）：生产格（store 本体走每 run 唯一 tex `w_<秒计数>`）+ 三承载（winAlpha0 / rootAlpha1 / topAlpha1）× 三面逐格记行（`MATH probe cell`：snap/raw/full/fullall/draw/png/px）+ 每格 ASCII 墨图（`MATH probe map`）+ 收口行（`MATH probe done`）。fullall = 整幅全图墨量：fullall>0 ∧ full=0 ⇒ 矩形口径定罪；topAlpha1 独活 ⇒ 可见性定罪；rootAlpha1 活 ⇒ 新承载定案。

**场景（MomentBridgeUITest.swift）**
- 斜杠步改 `selectSlashIdentity` 按身份选中（§4）。
- 对照步拆二：controlStep（行内组 q/mix）+ controlRestStep（块级 disp / 非公式 md / 纯文本或斜杠已转段），各自独立门禁。
- 时间账收口：math/display 等待 = `mathSettleMs` 6000（推导：单作业健康收口 ≤2s = 等待梯 1.45 + 三面级联，串行队列 ≤3 作业在途 ⇒ 6s 覆盖健康全域；与链看门狗同值——回调丢失模式下看门狗到点强制失败终态、ready 永不至、越 6s 再等无据）；branch 等待 = `branchSettleMs` 4000（纯状态迁移）；doneOrder 8s→5s、claim 8s→6s（皆动作同步发行、纯余量）。

## §6 断言与验证（本地）

- 新增组 **[182] MC182**（六锁）：-1 双口径三件（inkPixelsRaw/inkVerdict/inkdiverge/alphaPlane）；-2 承载形态（hostInViewTree + 根视图宿主 + reattach 行 + 产品 `wv.alpha = 0` 零残留——探针格以 cellView 命名分域）；-3 级联（captureSurfaces/cropToRect/drawHierarchyImage/via 三面名/blank 三面墨量）；-4 探针（类 + 三记行锚 + alphaMap + 场景断言名）；-5 斜杠身份（定义形 + 调用形 + moveSel 入口）；-6 时间账（两常数 + controlRestStep 定义与 gated 注册）。
- B25-11 目录普查：want 集增 `math_capture_probe`（27→28 景，沿革注记入锁头）。
- **负对照（变异实测、恰红）**：摘 inkPixelsRaw 定义 → MC182-1 红；承载 alpha 改回 0 → MC182-2 红；via "draw" 改名 → MC182-3 红；MATH probe done 改字 → MC182-4 红；摘身份调用 → MC182-5 红（def=1 call=0）；controlRestStep 摘 gated → MC182-6 红；目录摘 math_capture_probe 注册 → B25-11 红（DRIFT 点名）。还原后全绿。首轮 NC1/NC5 的「改名加后缀」变异因子串残留未红——已识别为假变异并以真删除重做、MC182-5 判据同步收紧为代码形（定义形+调用形、注释不计）。
- **类型检**：本地 Swift 6.4.2 + SDK 27.2 以构建同款 frontend 调用对三改动文件各作 primary 全模块编译，零错误（吸取 0.9.89/0.9.90 两线「仅 parse 自检」之漏）。
- **verify 本地全量**：借主仓现成 build 产物 + 中段 [116] 门本地中和副本（产物脚本本体未动）全程实跑 1037 ✓（含 B25-11、DC181-2 普查、MD180/MR176 全组；其时 MC182 五绿一红——探针格变量名与锁子串相撞，修复后 MC182 分组段复跑 6/6 绿、等价全量 1038 ✓）；仅余 2 红为借用产物陈旧/语言包（环境项——ipa 早于本线源码，tree 新构建自消），与本线无关。

## §7 装机判读法（主线组版后桥跑序）

1. 先跑 **math_capture_probe**（app 前台勿动）：
   - `probe_prod_ready` 绿 + `MATH probe prod … end=ready ink=<n>0` ⇒ 生产路在场景语境定案活；其 `via=` 面名即胜出面。
   - 读 `MATH probe cell` 三格：rootAlpha1 任一面 >0 ⇒ 新承载成立；仅 topAlpha1 >0 ⇒ 可见性定罪升级——下一手为承载借可见面（产品 webview 短暂入可见层级捕获），不在本线；
   - snap=0 ∧ raw>0（或 inkdiverge 行出现）⇒ 计数器翻案，按直读口径单源化再修；
   - fullall>0 ∧ full=0 ∧ snap=0 ⇒ 矩形口径定罪，修 cfg.rect 口径；
   - 三格全零 ∧ prod 红 ⇒ 捕获面全灭，读墨图（全点 = 图真空白）与 `MATH host` 行（win/key/depth）再定下一手。
2. 再跑 **math_render_roundtrip**：斜杠步应首次走通身份选中（slash_sel_mathinline 绿），五路 + 重进格按原判读表判读；run 总时应 <90s 且 code 非 run_timeout。
3. 普通语境补证：打开任意含新公式的备忘，Diag 应见 `MATH inline ready … ink>0 via=*`（§3 的 unknown 格就此关闭）。

## §8 残留 unknown

- WebKit 对非可见 WKWebView 的绘制抑制机理（可见矩形/遮挡/alpha 何者主导）为 inferred——探针三格即为其设：真机账面落格后按 §7 分支处置，不再预判。
- 探针 topAlpha1 格会在窗顶层短暂放置透明 webview（页面仅公式字形、透明底、禁交互、用后即离树）——仅场景触发时存在，判读完成后无残留。
