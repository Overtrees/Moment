# 开屏节奏优化 + 动效相位根治（opt_web_splash_pacing，2026-12-02）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

用户两令同链：①「开屏页面色正常，但整个节奏到进入首页需要优化」；②「开屏图标看着没动效——记得原来图标与标语是同步有动效的」。结论先行：两令同源——**呼吸与驻留的时钟自应用挂载才起算，背板期整段静止且不计入驻留**。本线把时钟原点移到背板首帧：背板同参同播呼吸、挂载按已过时长位移动画延迟接续相位、驻留门自锚点起算。生产戳 **d87db212e1**（部署子域 8ed5185c.canopies-moment.pages.dev），分支 `feat/web-splash-rust-page`。**不自结案**：体感终判归用户真机冷启。

量测口径：本机 headless Chromium、本地伺服真 dist、视口 393×852，工具 `tests/probe_splash_pacing.mjs`（新增，分段 + 动效采样）。绝对值是本地口径（无网络往返、CPU 快），**段结构与相对差**是结论面；真机冷启背板期更长（4.36MB WASM 走网络），本修法的收益随挂载耗时同比放大。

## 1. 现状分段表（改前，生产 8b189cccde 同构 dist，两轮）

| 段 | run1 | run2 | 定性 |
|---|---|---|---|
| ① 背板首帧（FCP / 静态件首现帧） | 148 / 133 | 140 / 117 | 真开销（HTML+内联 CSS） |
| ② WASM 下载毕（resource responseEnd） | 535 | 353 | 真开销（本地无网络，真机更大） |
| ②′ 挂载（Diag show） | 1074 | 749 | 编译/实例化 + Dioxus 初始化 ≈ 下载后 +540/+400 |
| 背板静止期（①→②′） | ≈926 | ≈630 | **纯叠加**：logo 静止呈现、不计入驻留 |
| ③ 数据就绪（Diag data，show 后） | 1955（+881) | 1346（+597) | 真开销，与驻留并行、被驻留盖住 |
| ④ 驻留门（Diag timeline） | 2671 | —（尾行未及读） | = show + 1597：**自挂载起算 1500** + eval 回送滞后 ≈97 |
| ⑤ 退出（Diag exit） | 2672 | — | 双门齐备同拍、lag≈0 |
| ⑥ 淡出（exit→end） | 264 | — | 定案 260ms、首页同拍已挂载于其下 |
| ⑦ 首页首帧（帧采样） | 2949 | 2629 | **总程** |

账：总程 ≈ 背板静止期（~0.9s）+ 挂载后驻留（~1.6s）+ 淡出（0.26s）。其中 ④ 的 1500ms 与背板期完全叠加——用户看到的品牌总驻留 ≈ 2.5s 起、随设备变慢线性变长；③ data 两轮都早于 ④、纯等待 = timeline − data = 716ms（run1）。

## 2. 动效排查专节（用户令②，四面分级）

1. **keyframes 本体 — proven 在位且合规格**：`mnSplashBreathLogo`（scale 1→1.035@46%→1）/ `mnSplashBreathTag`（translateY 0→−23.004px@46%→0），同为 1000ms linear、delay 500ms、fill both、段内 cubic-bezier(0.4,0,0.2,1)。与原生复刻规格（docs/archive/splash/feat_web_splash_replica.md、提交 1f8c8194）逐值一致，**未丢失、未被改弱**。量测探针在现行 dist 实测：动画 ct 走满 0→1500、logo 峰值宽比 **1.0351**、标语升 **7.67px**（= −23.004 × slice 比）——应用期内动效是活的（Chromium proven）。
2. **同步 — proven**：图标与标语两条动画同 delay/同 duration/同 fill、同挂于同一 @media 块，起止同拍——用户记忆属实，现行仍同步。
3. **门控面 — 断点 proven**：(a) 两条 animation 只声明在应用 `styles/splash.css` 的 `@media (prefers-reduced-motion: no-preference)` 内——减动效开启时不挂（设计内，且 splash.rs 减动效路径即时退）；(b) 应用样式编译进 WASM、运行时才注入，**背板期没有应用 CSS**；(c) 背板静态 CSS（gen-index shell_css）**根本没有呼吸规则**（其自注「静态帧无呼吸动效（应用挂载后由应用件接管时序）」）。(d) `install_fg_mode` 只写父组 transform 属性、不触动画（proven 无关）。
4. **相位面 — 主因 proven**：挂载同拍摘静态件、应用件动画**从 0 重启**；驻留自挂载起算。于是可见动效窗口只剩挂载后 1500ms，且前 500ms 仍是静止延迟段；背板期（本地 ~0.9s、真机冷启数秒）全程静止。再叠加幅度本就是「微胀」设计值（logo 宽 90.4→93.6px、峰值仅 +3.2px；标语升 7.67px）——**「看着没动效」= 相位切碎 × 微幅度**，主因是相位。
5. **历史面 — proven**：外壳时代（1f8c8194）开屏是 index 内联 CSS + 静态覆盖层，呼吸**自首帧播**，驻留 2500ms（500 静止 + 1000 呼吸 + 1000 停留）自首帧计。页化（feat_web_splash_rust_page）时样式随 WASM 迁走、背板静态 CSS 未复刻呼吸规则、驻留改 animationend 驱动（1500、停留段裁除）——**丢失的不是参数，是「全程在播」**。

## 3. 改动账

| # | 改动 | 文件 |
|---|---|---|
| 1 | **节奏锚点**：静态片段后同步脚本 `window.__mnSplashT0 = performance.now()`（解析侧首帧时刻） | gen-index shell_js.rs（SPLASH_ANCHOR_JS）+ main.rs build_index |
| 2 | **背板同播呼吸**：静态 CSS 补与应用件同名同值同门的呼吸规则（§2-3c 断点根治） | gen-index shell_css.rs STATIC_SPLASH_CSS |
| 3 | **相位接续**：挂载 effect 同步 eval——读锚算 elapsed、给本页两条呼吸设 `animation-delay = 500 − elapsed`（可为负），相位与背板无缝接续；elapsed ≥ 1500（整拍已在背板走完）→ timeline 即刻置位、不重播；锚缺失 → elapsed=0 回落改前行为 | splash.rs |
| 4 | **驻留门自锚起算**：由 #3 自然达成——animationend 在锚 +1500 拍响（镜像兜底同口径 + 新增 finished 快路防位移过冲漏接） | splash.rs 时间线 eval |
| 5 | **pace 节奏记账**：exit 拍后新增 Diag 行 `phase pace t anchor dwell purewait lag`（dwell=退出−锚、purewait=就绪后被驻留压住时长、lag=双门齐备→退出滞后） | splash.rs |
| 6 | **淡出不挡交互**：`.mn-splash-leaving` 加 `pointer-events: none`（首页退出拍已挂载，淡出 260ms 不再吞触摸） | styles/splash.css |
| 7 | 锁改判：§51 ② 正锁加背板呼吸两规则 + 锚点脚本；③ 负锁移除 `mnSplashBreath`（已成背板合法呈现规则、由正锁逐值守；JS 管理器残留面仍禁）；④ 应用侧加 pace 行/锚/位移 token；splash.css leaving 规则串改判。gen-index --check 加锚点 + 背板呼吸两断言 | scripts/verify_rustweb.sh、gen-index main.rs |
| 8 | 探针量法改判（量测完整性）：replica S4 改跨背板→应用全程采样（峰值可落在任一相位）；S5 相位序加 pace、exit 对账改 dwell≈1500±250；S9 量测前把呼吸冻结回 0% 静止帧再量几何（中段采样曾把 scale 误读为 2.5–3.5% 尺寸误差、10 红全属量法）；S3 填充取 rect 内最白像素（避上升中段抗锯齿边缘） | tests/probe_splash_replica.mjs |
| 9 | 新增量测探针（分段 + 动效采样、只量测不设门） | tests/probe_splash_pacing.mjs |

**评估未采**：WASM `<link rel="preload">——胶水 JS 本身体量小（94KB）、wasm-bindgen 走 streaming 编译与下载重叠，preload 只能省 JS 往返一段（本地量级 ~30ms），且要动 build.sh 指纹改名链与 §22 对账面，收益/风险不合算，不采（账记于此）。

**驻留下限对账**：下限 = **锚 + 1500ms = 一整拍呼吸（500 静止 + 1000 progress）自首帧完整可见**——这是本线提值：品牌一拍不打折、且不再叠加。原外壳 +1000ms 停留段在页化时已裁、本线**不恢复**（与节奏优化方向相悖；若用户要停留，一词另加、只动 deadline 常量一处）。动效恢复与下限无冲突：呼吸整拍恰在下限内走完。

## 4. 前后对照（同探针同口径，改后两轮）

| 段 | 改前 run1/run2 | 改后 runA/runB |
|---|---|---|
| 背板首帧 FCP | 148 / 140 | —（同构、未动） |
| 锚 anchor | 无 | 182 / 31 |
| 挂载 show | 1074 / 749 | — / 505 |
| data | 1955 / 1346 | 2006 / 1070 |
| timeline | 2671 / — | 1711（锚+1529）/ 1555（锚+1524） |
| exit | 2672 / — | 2006（data 门）/ 1555（驻留门） |
| pace | 无 | dwell 1824、purewait 0、lag 0 / dwell 1523、purewait 484、lag 0 |
| 首页首帧 | **2949 / 2629** | **2286 / 1823（−663 / −806，−22% / −31%）** |

读法：驻留门绑定时（runB）总程 ≈ 锚 + 1500 + 淡出 260 + ~15 = 1823，与挂载耗时脱钩；data 门绑定时（runA）退出由就绪定、purewait=0 如实记账。动效：改后背板期采样即见动画 ct 推进、峰值宽比 1.0351（runB 应用段实测）、整拍自首帧连续。

## 5. 四维交代

- **实时性**：退出仍为 animationend ∧ ready 事件驱动、无轮询；锚在解析期同步落、挂载同步位移，无一帧等异步回送才对齐（回送只记账）。
- **准确性**：时间原点唯一 = 背板首帧锚；位移量取实测 elapsed 而非估值；pace 行 dwell/purewait/lag 落 Diag 可审计（本线两轮实测 lag=0）。
- **完整性**：锚缺失（旧缓存 index）回落改前行为、不丢门；elapsed ≥ 1500 快路不重播第二拍；rescue/减动效两路径逐字未动；颜色/构成（单色根 + SVG fg）零扰动、§53 原样全绿。
- **可靠性**：animationend 主通道 + getTiming 镜像 + finished 快路三保险；负对照两项（锚点行篡改、背板呼吸规则篡改）各恰红 §51、复原即绿；verify 214 项口径 ALL PASS、frames 双 scheme 同拍收敛 ALL PASS、replica ALL PASS、misc 冒烟 ERRORS none。

## 6. 部署账

- 构建：build.sh 成功，wasm 4,366,845 B（+1,889 = 锚/位移/pace 记账增量）；归档 **d87db212e1**（releases/d87db212e1，wasm md5 d87db212e1…）。
- staging 自线上 index 单进程注入 __APP_CONFIG__（标记零残留、用后 shred）；deploy_api → 8ed5185c.canopies-moment.pages.dev；**verify_live 主域 + 子域双 LIVE == ARCHIVE**。
- 线上实读：锚点脚本 ×1、背板呼吸规则 ×1、根段单色在位、场形态 0、静态 theme-color 0、config 在位。

## 7. 真机判读（终判归用户冷启，本线不自结案）

冷启一次看四点：① **动效**——logo/标语自开屏出现（背板期）即在呼吸、图标与标语同步微胀/微升一整拍，不再是先静止一大段；（系统减动效开启时无呼吸属设计、且会即时退）② **节奏**——总时长较此前明显缩短（约省下挂载那段的叠加，真机冷启省得更多）；③ **颜色不回退**——整屏含上下 chrome 区仍单色 #1462C4、退出不跳色；④ 首页出现后即可点（淡出期不挡）。任一不符，记现象转本线续查（Diag 抽查 SPLASH pace 行可直接读 dwell/purewait/lag 对账）。
