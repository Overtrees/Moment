# Moment 可复用链路 · 诊断与门禁（CHAINS-DIAG.md）

可复用链路 8.16–8.23（节号不变）；8.1–8.15 见 `docs/CHAINS.md`。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [8.16 残留 worktree/分支清理（单树归并）](#816-残留-worktree分支清理单树归并)
- [8.17 云端拼音组词验证链（2026-12-15 补齐）](#817-云端拼音组词验证链2026-12-15-补齐)
- [8.18 键盘采样面判别链](#818-键盘采样面判别链)
- [8.19 几何落定补推链（2026-12-16）](#819-几何落定补推链2026-12-16)
- [8.20 真机照片/日志判读链（2026-12-16）](#820-真机照片日志判读链2026-12-16)
- [8.21 搜索久置脱钩链（2026-12-16）](#821-搜索久置脱钩链2026-12-16)
- [8.22 CI 景门禁链（2026-12-18）](#822-ci-景门禁链2026-12-18)
- [8.23 组字几何账与滚动残差判别链（2027-01-01）](#823-组字几何账与滚动残差判别链2027-01-01)


### 8.16 残留 worktree/分支清理（单树归并）

> 教训指针：无教训沉淀（清理规矩在 8.10 与本节链内，第六章无对应教训条）

单树流程下不再新建 worktree/分线分支（R34）。存量
残留按清单逐项归并，不攒批：已合入 `main` 且 clean
的 worktree 直接 `git worktree remove` + `git branch -d`
并 `git worktree prune`；已被 `main` 等价取代的，凭
证据（取代提交 / 等价机制在位实测）删 worktree +
`git branch -D`，证据记入当批汇报。dirty 残留分档
处置：仅未跟踪工具残留（.revyl/、模拟器构建脚本）与
模拟器版本 bump 残留直接随 worktree 删；有实质内容
的 dirty 先保全提交到原分支再审计——与 `main` 对比
已被取代的弃、独有增量以提交形式搬入 `main` 单树
（cherry-pick 或重落码）后删分支，不盲删、不长期挂
worktree 占磁盘（每棵 worktree 含 target/ 可达数 GB）。
detached worktree 同口径：HEAD 为 `main` 祖先且 dirty
属残留档即删。保留清单只许三类：`main` 单树、历史
release 分支（只读出包账载体、无 worktree）、独有
增量保全分支（只留分支不留 worktree，限期搬入或
弃）；在跑批次收尾后同拍归并。进度报点名残留时
主线当拍清扫，不重复点名。

### 8.17 云端拼音组词验证链（2026-12-15 补齐）

> 教训指针：LESSONS-THEMES 六·6.7「探针真路径」第 60、61 条

云端浏览器是桌面 Chrome、无输入法插件，文本注入直接
上屏、无组词预览，不得冒充九宫格验证。三层分工：

1. **注入模拟（云端可跑）**：`scripts/cloud-ime-inject.js`
   粘贴/求值进页面后 `__mnCloudIme.compose(steps, commit,
   {keepPreview:true})`——事件序 compositionstart →
   (compositionupdate → beforeinput → input)* → 上屏
   beforeinput(insertText) → input → compositionend，
   marked text 下划线 span 模拟 Safari 形态，九宫格
   按键映射 `pinyinToKeys`。判据 `snapshot().caretAtMarkedEnd`
   （caret rect 贴末字 rect 右缘、同行）+ 预览截图判读。
2. **本地真组字序列**：`probe_ime_composition_caret`
   （Chromium CDP `Input.imeSetComposition` + WebKit
   合成序列）锁应用侧摘锚/恢复机制；`probe_cloud_ime_inject`
   双引擎锁注入机制本身，`MN_CLOUD_IME_PROD=1` 对生产域
   WebKit 实跑长拼音折行截图（本机 Chromium 出网受限、
   WebKit 可达生产域）。
3. **真九宫格终判**：只有真机 Safari / 内置浏览器接管
   能产生真 marked text 亲和形态，注入模拟与 CDP 序列
   均不替代；报绿须标层级（注入模拟 / CDP 真序列 /
   真机），不得互相冒充。

### 8.18 键盘采样面判别链

> 教训指针：LESSONS-THEMES 六·6.7「采样双条件（R53）」第 65–67 条、「序位战」第 68–70 条

判别景转产品前逐层对齐层差（R55）；判据见 `DEVELOPMENT.md` 一.20（R53），事件证据链见 `docs/reports/v1.3.md`。

**8.18.1 远程键盘 backdrop 采样模型**

系统玻璃键盘的 backdrop 只采样应用窗层级内的 **UIKit
绘制面**（layer contents 承载的绘制）：

- **进采样面**：contents 承载的 UIKit 绘制（UIView 自绘、
  UITextView 内容绘制、卡片真实绘制呈磨砂即此理）。
- **不进采样面**：SwiftUI 色层（`Color`/`T.bg` 类视图）与
  `backgroundColor`——涂任何色都无效，涂色机器整套已退役
  （六·采样双条件（R53）-02）。窗背/过渡背/容器背同理不采样。
- **无面回落**：键盘圆角外角区采不到绘制面时系统回落
  纯白 (255,255,255)，即「两侧白角」形态；键盘内磨砂区
  采到页底色呈正常色，故白只出现在圆角外三角。
- **取面规则**：backdrop 自后向前取首个不透明面——采样
  链上任一不透明层（祖先链或满幅前挡层）都会被取作
  采样面截断其后绘制面（8.18.2）。

推论：键盘下必须有一张延展到键盘顶之下的 UIKit 绘制面，
且它与键盘之间不得有不透明层。编辑页天然满足（UITextView
绘制满幅），首页/设置页只有 SwiftUI 色层，故白角只在
非编辑面出现——新面接入键盘时先按此模型查绘制面。

**8.18.2 双条件：承载面 + 采样链无不透明前挡**

R53 双条件须同时成立，缺一即白：

1. **承载面在位**：根 ZStack 背层 `KbBackdropSurface`
   （`MomentStatusBarRoot.swift`，`MomentApp.swift` 根组装）
   ——UIViewRepresentable 绘制面，`backgroundColor=T.bgUI`
   （动态色浅深自适应，单点 `MomentTokens.swift`）、
   `isOpaque=true`、不交互、identifier `kb-backdrop-surface`
   认面，`ignoresSafeArea([.container, .keyboard])` 满幅延展
   到键盘下。放置与序位归 SwiftUI 所有（ZStack 背层恒在
   内容之下），结构上不可能盖内容。
2. **采样链无不透明前挡**：面→窗祖先链全透明，且窗内
   无满幅不透明前挡层。教训实锤：导航 `HostingView` 白底
   满幅层（frame=窗 bounds、layer.contents=nil、底色不透明）
   会被 backdrop **取作采样面**（不只是挡）——面在位、
   coverage 曾报在位、角区仍采白。故前挡判定须认
   「满幅 + 无 contents + 底色 alpha>0.95」三事实并清之。

窗本体除外：窗底色单点 `T.bgUI`（`MomentSplashHost.swift`
退出开屏后落定）作兜底，链清后窗底色亦可被采样
（藏面负对照实证，8.18.4），与承载面同色视觉零变化。

**8.18.3 三点收敛：清链单点与复位时序**

清链实现单点 `KbBackdropChain.clear(window:trait:)`：
认面后清面→窗祖先链底色+非不透明，再全窗扫满幅无
contents 不透明层清之（窗本体与面本体除外）。容器侧
`applyBackdrop()` 另清容器→窗链并调清链单点，只写属性、
不改层级，布局期幂等。

SwiftUI 会在布局/更新后复位宿主底色（导航 HostingView
白底、平台宿主不透明），单点清链时序赶不上复位，故
三调用点收敛——任一时点复位，下个调用点即重认：

| 调用点 | 时点 | 覆盖的复位 |
|---|---|---|
| 容器布局 `applyBackdrop()`（`ContainerViewController.viewDidLayoutSubviews`） | 容器布局落定 | 容器/宿主底色复位 |
| 面更新 `KbBackdropSurface.updateUIView` | SwiftUI 更新面 | 平台宿主不透明复位 |
| 托管布局落定 `StatusBarHostingController.viewDidLayoutSubviews` | SwiftUI 布局落定后 | 导航 HostingView 白底复位 |

新宿主/新导航层接入时按此表核：复位发生在哪个时点之后，
清链调用点须在其后；缺时点即补调用点（R02）。

**8.18.4 判别方法（定因 proven 才落码）**

按序执行，结论未出不落码（R55 层差对齐同查）：

1. **几何账排除适配缺陷**：逐层 frame/safeAreaInsets
   （容器 bounds=窗 bounds、键盘前后 safeAreaInsets.bottom
   恒定、布局引导一步落定无振荡）；纯 `UIHostingController`
   交叉对照同达标即排除容器缺陷。采样换色不算根治，
   证适配缺陷则绘制面方案降掩盖不入包（六·采样双条件（R53）-03）。
2. **采样矩阵认面**：候选面满幅红 + 剥离其余满幅底色，
   角区红=该面在采样面内（景 `kb-corner2`，
   `MomentSimKbCornerScenes.swift`）。窗根红底判别同理：
   角区变红证角区透到键盘下、白源在采样链而非键盘窗
   本地层（键盘窗树各层 bg=nil、无本地白层与裁切证据，
   子视图树原文判读确认）。
3. **图层账认前挡**：景 dump `OPAQUE-LAYERS` 清单 +
   子视图树原文（`MomentSimKbCornerDump.swift`）：逐层
   bg/alpha/frame 对账，满幅无 contents 不透明层即前挡
   嫌疑；修复前后 count 对照（如 3→2）留账。
4. **藏面负对照**：藏承载面后决策行须报 `none:hidden`、
   角区须透窗底（红底判别下 REDSCAN>阈值）——判定链对
   面缺席可检出才算非假绿；负对照三面同红（景判定 FAIL
   + 决策行报因 + 像素红）才算判定有效（R54）。
5. **像素账验收**：四景（搜索/天气×浅/深）角区像素=页底色、
   whitesegs=0（`scripts/kb_pixel_scan.py`）；深色景须等
   外观落定再截，落定超时红是场景时序红非产品红，
   分开记账。

**8.18.5 门禁与复用清单（现行景口径）**

- **决策行**：`APP kb decision coverage=<码> src=<面>
  host= style= kbTop= surfaceBottom= firstResponder=`
  （`kbDecisionLog`，didShow 单行 info 常开）。coverage
  认三事实：面在位（identifier+帧延展+可见+不透明）+
  祖先链透明 + 无前挡 → `repr-surface`；缺失按因报
  `none:no-surface|hidden|frame|translucent|chain-opaque:<类名>`。
  `src=search|weather|editor` 认第一响应者宿主链事实
  （安全输入祖先=weather、UITextView=editor），不靠
  kbTop 猜面；真机对账三路 src 分面读断点。
- **序位判定认事实**（R54）：identifier 认面 + 子视图序位
  + 祖先链，不认类名子串；coverage 须含序位在内容之下，
  只查在位不够（六·序位战-03）。
- **景口径（B1′/B2′ 省时变体，2026-12-17 用户批准入册）**：
  冷启像素扫描复用 push 核心景现成截图 `sim-iphone-home.png`
  跑 `launch_content_scan.py`（B1′，每 push 自动覆盖，边际
  秒级）；搜索·浅角区扫描复用 `sim-iphone-home-search-hit.png`
  跑 `kb_pixel_scan.py` whitesegs 判据（B2′）；两道扫描判定
  失效由合成负对照自测锁（纯底色图须红、白带图须检出，
  CI 核心景段 `SCAN-SELFTEST`）。kb-corner2 天气·浅/搜索·深/
  天气·深三景改路径触发：push diff 触及采样面文件清单
  （workflow 内 `KB_SURFACE_FILES` 单点维护）才跑，清单外
  零边际；dispatch audit 恒按入参跑。出包固定包（§8.6）
  必跑 launch-underlay-top 负对照与 kb-corner2 四景全量。
- **真机终判**：改动采样链须重走四景+真机对账，不得以模拟器绿替代（188 终判账见 `docs/reports/v1.3.md`）。

**8.18.6 禁区**

- **外来子视图序位战**：禁止向 SwiftUI 托管视图插入外来
  满幅子视图并以序位复位维持——平台宿主 index0 每趟重钉，
  外来子视图被顶到内容之上满幅盖内容（启动盖层病源，
  六·序位战-01）。背景面归 SwiftUI 所有权或根视图自绘
  contents，无子视图。
- **涂色叠补丁**（R02）：不在采样面的层涂色无效；禁止祖先链逐层
  涂色、落定重涂、私有类名遍历涂色机器复活。
- **遮罩**：不用渐变遮罩/内容下沉柔化掩盖角区（用户裁定）；
  键盘顶边直线是玻璃面板顶边锐利→磨砂过渡，非裁剪，
  不以遮罩处理。
- **布局期层级变更**：`viewDidLayoutSubviews` 内零
  addSubview/insertSubview/removeFromSuperview（KBW-15 锁）；
  容器只记入窗账，不安装任何外来子视图。

### 8.19 几何落定补推链（2026-12-16）

> 教训指针：LESSONS-THEMES 六·6.7「几何落定补推」第 81–83 条

键盘避让/图卡定高类几何缺陷按落定补推根治：①钳位读
落定值，落定（内容高变化含底距）后以原裁决单点重裁决；
②钳位发生排有界残差复检收敛到目标或账池耗尽，补推只
改 offset 不改高；③几何就绪前不裁决、不用旧矩形推滚，
单飞有界重试、就绪清账必达；④手动滚动只认手势期位移，
系统揭示滚动不记账。终局判据：caretBottom≤kbTop−41
（手机档）、clamped=0。双端同义实现。见 `DEVELOPMENT.md`
六·几何落定补推。

### 8.20 真机照片/日志判读链（2026-12-16）

> 教训指针：LESSONS-THEMES 六·6.7「真机基准对照」第 93、94 条、「Diag分面」第 71–74 条

真机症状判读顺序：①先确认交互状态与操作上下文（滚动
后形变、横屏、流水开关、键盘态），脱离上下文不下结论；
②读 Diag 决策行（带来源面字段）按真路径复现定因，
proven 才落码，未复现写未闭并记录路径差异；③机制解释
先与自然基准对照（纯 UIKit 面、系统应用同面、达标面）；
④截图作形态证据、决策行与落定量测作数值证据；验证图
按设备尺度放大判读并附修复前后同景图。见 `DEVELOPMENT.md`
六·真机基准对照、六·Diag分面。

### 8.21 搜索久置脱钩链（2026-12-16）

> 教训指针：LESSONS-THEMES 六·6.7「探针真路径」第 62、63 条

搜索久置后首点异常（键盘自动收起/弹不出）按脱钩链
定因：①真点按保持景复现（连发 activateSearch 掩盖
吞焦成假绿，只认真点按单次）；②查第一响应者探针与
焦点见证（didShow 见证 + FR 实查）；③verify 单发误杀
排查（条件等待替代固定睡眠，冷升起超窗不误杀）；
④修后 search-hold 真点按与横屏/Duo 形态景复验，
真机冷启/久置首点终判未报不记通过。见 `DEVELOPMENT.md`
六·探针真路径。

### 8.22 CI 景门禁链（2026-12-18）

> 教训指针：LESSONS-THEMES 六·6.7「场景隔离」第 88–90 条

- **只跑消费方景**：定向选景口径认 §4.6 判定门（映射单点
  `scripts/sim_consumer_scenes.sh` 按 diff 计算，核心景触及
  才跑、matrix 触及形态面才跑、全量 L1 轮仅映射缺失/
  核心全触及）；新景入 workflow 必须同步登记注册表
  （消费面 + DONE 预算），verify_ios [268] 组锁。
- **等待窗令牌**：派发/落定/install 预算单点
  `scripts/sim_ci_lib.sh`（令牌值按派发停滞实测分布定版），
  景等待一律消费令牌或注册表 `done_budget_s`；硬编码短窗
  入景即红（[268] 腿一）。
- **实测帧通道**：景真点坐标只许认实测帧（场景写出的
  x=/y=、caretRect、布局片段矩形）；比例估算与字面数值
  坐标入景即红（[268] 腿二，白名单须带 owner:deadline）。
- **落定判读**：verdict 只认 DONE 落定后的量测；量测缺失/
  未 DONE 判 `SCENE-INCONCLUSIVE`（景侧无结论）不与产品
  FAIL 同判，核心景无结论仍判红；景内联 verdict 同样先认
  DONE，不得以 `exit 1` 绕过分流门；INCONCLUSIVE 景登记
  本手册 §4.6 假红登记册跟踪根治。
- **同头分叉**：同 headSha 一绿一红自动归假红候选，红景
  定向轮带 trace 复跑一次定性（`scripts/ci_divergence.sh`，
  复绿入登记册、复红转产品线）；禁止整档重跑凑绿，红项
  定向轮口径不变。
- **CI 结构**：build / scenes / matrix 三 job 并行、各自
  超时（build 30 分钟；scenes/matrix job 90 分钟、主步 75
  分钟；产物上传 10 分钟）；步超时与景判读红分账，不得把
  全矩阵时长不足记成景红；构建产物 bundle 完整性在 build
  步校验；Python 依赖 venv 单点安装、版本入
  `sim-versions.txt` 清单。
- **提交前本地门**：`bash scripts/verify_docs.sh` 与
  verify_ios [268] 组必跑；计数/清单红时一键再生
  `bash scripts/regen_counts.sh` 后复跑。

### 8.23 组字几何账与滚动残差判别链（2027-01-01）

> 教训指针：LESSONS 六·6.5 第 35 条、第 36 条（守卫恢复环、坐标双重转换）

- **组字几何账**：揭示决策行同行带 targetY/contentH/
  caretBottom−kbTop 三值与 src，先对账再定责——target
  超 contentH 认账面虚高（查坐标系双重转换），offset
  崩落同拍 restore 频次异常认恢复环（查预言账失效与
  熔断），caretBottom 越 kbTop 认揭示未跟随。坐标先标
  系：tv 系量直用、跨系只转一次，target 钳合法域。
- **守卫熔断判读**：restore 窗内达阈转 hold-circuit、
  结构变更清账、contentH 差超阈转 hold-structure，
  三行分责；组字折行正常恢复（小差额、长间隔）不误伤
  为负对照。真机未判前不称根治。
- **滚动帧率提示常驻判读**：残差主源已定因系统
  VRR 降档（2027-01-01 ABBA：玻璃/状态栏整关
  p95 恒 20.8 证伪销项、120Hz 提示臂 12.5），
  `FrameRateHint` 80–120 单源挂全部生产
  CADisplayLink 链，三诊断臂已退役。会话行
  hzMin/hzMax/hzPref 认链上读回（80/120/120
  为在位账），fingerP95 回 20.8 档先查读回与
  maxFps 再定责，不重开玻璃/状态栏臂。
