# Web 开屏 body 根模型对齐（fix_web_splash_body_model）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

- 日期：2026-12-02。分支 `feat/web-splash-rust-page`（接 84b8bd09），worktree `Moment-web-splash-rust`。
- 触发：478a016dd8 真机冷启截图实测——上下带仍为平色 (54,148,246)，与页内渐变下沿 (21,100,199) 台阶依旧。用户指路：Safari 全屏铺满的已定案模型在应用根页面机制里现成成立（根页面收敛线），开屏照同一模型做、不许再自创结构；且 Web 侧机制首页/编辑页都在用，开屏作为普通页面直接复用现成代码路径。
- 本线不自结案：真机终判归用户冷启截图（判读表见 §6）。

## 1. 机制通读账（落码前交齐）

Web 应用现行根机制（首页与编辑页共用）的单点组成，逐项实读：

| 部件 | 单点 | 实读位置 |
|---|---|---|
| 根色值源 | `editor::effective_bg(&Option<String>) -> String`：备忘自定义色（深色压暗）或默认（浅 #DAE3F0 / 深 #000000），纯函数、无状态 | editor.rs:105 |
| 根色唯一写者 | `crate::apply_root_bg(Option<&str>)`：html/body **双写**内联 background-color + `:root` 变量 `--mn-root-bg/--mn-root-rgb` 同值镜像 + 同任务 `distribute_theme_color()`（回读 body 计算底创建/写入双 media theme-color meta） | main.rs:395 / 335 |
| 根色派生 | App `use_effect`：页面状态（page/selected/scheme_tick）纯函数派生，状态一变同步重派生，无「进入写、退出清」的命令式配对（旧配对清理放 use_drop 的 spawn+eval、卸载即取消从未执行，是页面色泄漏根因，已退役） | main.rs:2010 起长注与 effect 本体 |
| 发起先行写 | 转变发起任务内同步直写同一派生值、effect 随后重申同值：`Nav` 的 open_memo/on_close、`editor::sheets::set_bg`（换色）、编辑器 scheme 处理 | sheets.rs:127-129、hooks/bridge_wire.rs:344-346、main.rs 派生注 |
| body 滚动 | 全站唯一滚动面 = 文档（window）滚动：`Nav::window_scroll()` 直读 `window.scrollY`；列表滚动监听 `spawn_list_scroll_listener`（App use_hook 注册一次，rAF 合并回送，具名清理槽 `__mnListScrollCleanup`、重挂先调旧清理）；编辑页滚动监听 `use_scroll_watch`（具名 `__mnEdScroll`，window 滚动驱动坞紧凑/关菜单/斜杠跟随）；滚动恢复在 Nav 提交点双 rAF 落地 | main.rs:73-99、634、hooks/scroll.rs:19-29 |
| 安全区 | 纯 CSS `env()` 在消费点直用、无 JS 量测（SAFE 探针除外）：base.css body `padding-bottom: env(safe-area-inset-bottom)`、header `padding-top: env(safe-area-inset-top)`、body::before 顶带；编辑页 `.editor-pad`/`.detail` 同口径；viewport 声明 `viewport-fit=cover` 在生成 index head | styles/base.css:11-46、editor.css:1204-1205、gen-index index_page.rs |
| 颜色同步监听 | App 常驻 `spawn_scheme_listener`：matchMedia dark change → bump `scheme_tick` → 派生 effect 重派生（含根色与 theme 分发）；编辑器另有同构 scheme effect（具名清理 `__mnSchemeCleanup`、图片页隐藏自守、同任务先行直写） | main.rs:113-133、hooks/bridge_wire.rs:290 起 |
| 清理纪律 | 一切 JS 监听具名登记 + 清理槽：安装前先调上一代清理、卸载时 `use_drop` 内**同步直调** `sync_editor_cleanup()`（bridge.rs:31，逐个 Reflect 调用具名清理并普查成行）；根色本身不由消费者清理（归派生） | editor.rs:353-367、bridge.rs:31 |

首页怎么用：派生输入 page 非编辑页 → target=None → apply_root_bg 清内联、回落 `--primary-bg` 根页面色；列表滚动监听与 scheme 监听均为 App 级常驻，与页面在场无关。

编辑页怎么用：派生输入 selected 备忘 → effective_bg；换色经 set_bg 先行直写；scheme 翻转经编辑器 scheme effect 先行直写（隐藏自守防与派生竞速）；编辑器本体**不自持根色**（editor.rs:340 注：根背景由 App 按页面状态派生、唯一写者双路落地，编辑器内无刷新 effect）。

开屏接入点与偏差账（84b8bd09 现状逐项对读）：

| 面 | 现成机制 | 开屏现状 | 判定 |
|---|---|---|---|
| 派生接入 | App effect 页面状态派生 | phase 0 分支已在同一 effect 内（读 scheme_tick、翻转重派生） | ✅ 直接复用、无新增 |
| 交接 | 状态翻转 → effect 重派生 apply_root_bg | phase ≥1 走原派生、takeover 记行 | ✅ 直接复用 |
| 渐变持有者 | 根色由 apply_root_bg **双写 html/body**、body 是文档滚动与根色落地面；根收敛定案「body 滚动、body 作根页面色」 | `apply_root_gradient` 把渐变写 **html**、body 置透明；静态背板（gen-index）同样把渐变挂 html | ❌ 偏差：持有者错位——本线改点 |
| theme 同步 | apply_root_bg 同拍 distribute | 渐变态不分发（无单值）、交接拍由 apply_root_bg 分发 | ✅ 复用（不新造 claim/distribute 变体） |
| 前景监听清理 | 具名清理槽 + use_drop 同步直调 | `install_fg_mode` 的 resize/visualViewport 监听**匿名、无清理槽、开屏卸载后永不摘除**（靠查询不到元素空转） | ❌ 偏差：违清理纪律——本线改点 |
| 安全区 | body env() 消费点直用 + cover | 脸 art 以 env 负偏移外扩画布（呈现面）、fg 锚点量测 | ⚠️ 保留：这是脸画布的呈现口径非背景持有；背景带区改由 body 根背景传播承担（见改点 1） |
| 滚动监听 | App 常驻列表监听（开屏期已注册） | 开屏不另设滚动监听 | ✅ 复用：不新增 |

新增代码逐项说明（为何现成接不住）：仅两处，且均为改现成单点而非平行实现——① `apply_root_gradient` 的写入目标由 html 改 body：现成 apply_root_bg 是单值色写者、无渐变态，渐变态写者只有这一个同族函数，改其落点即复用其「根机制一只手」位置；② fg 监听补具名清理槽 + SplashPage use_drop 同步摘除：照 bridge.rs 清理纪律补齐开屏自有监听的欠账，无现成清理可借（编辑器的 sync_editor_cleanup 名单不含开屏面、不可越界代摘）。

## 2. 改动（照通读账改点）

1. **渐变持有者 html → body（应用写者）**：`apply_root_gradient` 改写 body 内联（background-image = 渐变、background-color = 衔接值），html 内联同拍置 transparent + image none（退持有、保根传播）；`--mn-root-bg` 镜像不变。交接清理无新增：phase ≥1 的 `apply_root_bg` 本就双写 body background-image:none，整套同拍收走。
2. **静态背板同改（生成器）**：gen-index `build_root_fragment` 改为 `html { height: 100%; }` + `body { background-color/background-image }`（深色 media 同指 body）；`--apply` 重生成 index.html（42,211 B）与 splash_art.rs（逐字节不变、常量同值），`--check` 一致。
3. **fg 监听清理补齐**：`install_fg_mode` 加具名清理槽 `__mnSplashFgCleanup`（重挂先调旧清理），SplashPage 加 `use_drop` 同步直调 `sync_splash_cleanup()` 摘除——照编辑器清理纪律，无平行机制。
4. **断言改判**：verify §21（背板 body 形态、body background 恰 2 处、html background 零）、§51（根段常量改 body 形态、负锁 `body { background` 摘除改 `html { background`、新增 fg 清理与 body 写者源码锁）；§8 预算续更（见 §3）。探针量测面改 body：replica S8/S12a/S12b/S12d、frames 的 grad 面。

未动：时序（500ms+1s、退出门、减动效、skip）、救援层（生成器常量逐字节）、theme 分发路径、派生 effect 结构、脸画布呈现（art env 外扩）。

## 3. 断言与验证账

- verify_rustweb：**213 项 ALL PASS**（§21/§51 改判含新锁、§8 续更）。
- §8 归因：本机实测 wasm 4,364,300 B；同环境基线复测（84b8bd09 原样重建）4,362,223 B——与上批报告值 4,330,474 差 +31,749 为构建环境差（同批双建对照），本批代码增量仅 **+2,077 B**；预算按实测增量续加 33,826 → 4,385,049。
- probe_splash_replica：**ALL PASS**（S12a 新判据：body 内联/计算渐变在位、html 内联透明+计算无图、body 底 = rgb(53,148,245)；S12b 交接后四面 image 皆 none）。
- probe_splash_frames：双 scheme **ALL PASS**（convT−exitT = 7/9ms，违规计数全 0，grad 面已改读 body）。
- smoke-rustweb-misc：全绿（6 ✓、exit 0）。
- **负对照**：生产归档 478a016dd8（渐变挂 html）跑新 frames 探针 → 2 FAIL（gradAbsentViol=88：body 无渐变被恰抓），红如设计。
- 口径声明：以上 Chromium 结果只作回归门，**不作本缺陷（Safari 带区）的证据**；终判只认 §6 真机截图。

## 4. 数据四维交代

- 实时性：渐变态仍由 App 派生 effect 单点驱动（scheme_tick 翻转同拍重派生），交接同拍（帧探针 Δ≤9ms）。
- 准确性：渐变/衔接值生成器单源不变（--check 逐字节 + Δ=0.0004）；持有者改指后背板与应用写者同为 body、无第二画者（§21 html background 零锁）。
- 完整性：index 承载物零增减（仅根段两行改指）；fg 监听残留欠账清零（清理槽 + use_drop 实证入锁）；救援/SW/config 注入面逐项同前（线上实读 config ×1、theme 0）。
- 可靠性：部署合同全程实走（归档留底 → staging 注入核 → deploy → verify_live LIVE==ARCHIVE → 线上实读）；回滚基线 = 归档 `releases/478a016dd8` 完好。

## 5. 部署账

完整构建部署（2026-12-02）：新戳 **b430b1953f**（wasm md5 b430b1953f306b89b440545063946499、4,364,300 B），归档 `releases/b430b1953f`；staging 自线上 index 提取 `__APP_CONFIG__` 块注入（双键各 ×1、标记零残留，键值只在 shell/文件内流转），deploy_api 输出「11 to upload, 17 already present」、deployment 子域 14a83852（production）；verify_live **LIVE == ARCHIVE**；线上 index 实读：body 渐变在位、html 无 background、theme-color 计数 0、config ×1。staging 用后 shred/删除。

## 6. 真机判读表（终判归用户冷启截图）

| 截图读数 | 判读 |
|---|---|
| 顶带呈渐变上边缘场值、底带呈渐变下边缘深值 (21,100,199) 近域、页内渐变连续 | body 根模型成立、双色全治，结案 |
| 上下带仍 (54,148,246) 平色 | body 持有亦不被该机铬面逐边取用，回滚归档后另议、不预设修法 |
| 带色变其它值 | 取色链另有画者，凭截图定位再定线 |
