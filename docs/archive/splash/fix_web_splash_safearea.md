# Web 启动页安全区实心栏排查根治（fix_web_splash_safearea）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

2026-12-01。用户真机实报：Web 开屏（复刻版、生产戳 ba3de34861）安全区没适配好、有实心栏；补充确认**顶部与底部都有**。同线并入时长改判（用户 2026-12-01 20:32 裁定，语义钉死「动效结束就进」）。分支 `fix/web-splash-safearea`（自 release/web-20261201 尖 224301e8 分）。

## 结论先行

- **定因（构造级 proven、设备级 inferred）**：旧画布 `.mn-splash-art { width/height: 100% }` 恰覆**布局视口**；真机可绘制区在布局视口两端之外还有安全区带与大视口差（工具栏收/展两态、standalone 形态），画布够不着的边带只能露出覆盖层平色垫层（#2379DC / 深 #1F1F21）——即上下两条实心栏。Chromium/WebKit 双引擎取证（见 §1）证旧构造在其视口模型内严丝合缝：缺陷面只存在于引擎建模不了的真机几何差，故按构造根治、不押单一量测。
- **根治**：画布盒改按「大视口（100lvw/100lvh）+ 四边 env(safe-area-inset-*) 过扫」定尺、自负 inset 边外锚定；覆盖目标 = max(布局视口, 大视口) + 安全区余量，任何工具栏态/形态下渐变铺满全边；html 画布底同漆垫层色兜底（残余系统带只见同色族）；前景锚定改读画布盒实测，与 slice 映射同几何。单点在外壳覆盖层自身，无消费面补丁；禁写死机型值、未用 100dvh 定尺。
- **时长改判（仅 Web）**：退出 = **动效结束 ∧ 已就绪**，不设独立驻留计时器、无尾部停留——动效时长本身即驻留（500ms 静止 + 1000ms progress = 1.5s）；未就绪时就绪门单独挡、就绪瞬间即退。减动效即时退、?rescue=1 不挂、fail-open 不变。与原生开屏驻留（≈2.5s）自此**有意分叉**，原生不动。

## 1. 排查账（逐一证伪、证据分级）

取证环境：本机 Playwright（Chromium headless-shell 1255 + WebKit 2388）伺服现行 index.html 单文件 + stub 应用模块。

| # | 假设 | 取证 | 判定 |
|---|---|---|---|
| 1 | 覆盖层高度口径在工具栏两态下留未覆盖带 | 双引擎量 #mn-splash 与画布盒：初始 393×740 与 resize→852 两态下均恰 = 布局视口（y=0、h=视口高），resize 即时跟随；边带行采样全为渐变多色（顶 uniq 11–13、底 uniq 7–9） | 引擎模型内**证伪**——带只可能出在引擎没有的几何（布局视口之外的可绘制带） |
| 2 | SVG cover 锚定视口与可见区错位 | slice 映射在两引擎/两态下四角像素与原生停点插值逐点吻合（沿用 S1 口径复测绿） | 证伪（映射本身无错位；错位在「以哪个盒为覆盖目标」） |
| 3 | §21 垫层色在画布未及处显形 | 构造推演：覆盖层底色 = 垫层平色，画布未及处必然显形为平色带；用户实报形态（上下两条、实心）与之吻合 | **proven（构造）**：显形机制成立，缺口在覆盖几何 |
| 4 | 呼吸/淡出动画 transform 露边 | 呼吸只作用于前景组（logo scale / 标语 translateY），背景 rect 无 transform；淡出只动 opacity。新增 S10b 呼吸峰值时点边带采样守 | 次位：机制上不成立，仍以探针负守覆盖 |
| 5 | 顶部状态栏带 theme-color/inset | theme-color 初值已 = 垫层色（§21 锁）；本次补 html 画布底同漆垫层色，系统带兜底同色族 | 已处置（兜底面） |

**边界如实标注**：box/本机引擎均建模不了 iOS Safari 工具栏叠加与真机安全区绘制区，env() 在两引擎恒读 0（CDP 注入除外，见 §3）；设备级归因（哪一态、哪一带先露）无真机量测手段、标 inferred。根治按构造鲁棒设计：覆盖目标取各几何量（布局视口 / 大视口 / 安全区带）的并集上界，任一模型成立都铺满。

## 2. 根治落码（rust/apps/web/index.html 单点）

- **画布盒**：`.mn-splash-art` 改 `position:absolute`，`left/top = calc(-1 * env(safe-area-inset-left/top))`，`width = calc(100lvw + env(left) + env(right))`、`height = calc(100lvh + env(top) + env(bottom))`（各带 100vw/100vh 先行回退行）。引擎内（lvh=vh、inset=0）盒与旧恰覆逐值相同——既有 S1/S9 量测口径零漂移。
- **覆盖层**：`#mn-splash` 加 `overflow: hidden`（过扫不外溢成滚动/溢出面）。
- **画布底兜底**：`html { background: 垫层色 }`（浅 #2379DC / 深 #1F1F21）新增，与 body 初值同源。
- **前景几何源**：`applyFgMode` 的 vw/vh 改读画布盒 `getBoundingClientRect()`（与 slice 实际映射同盒），另加 `visualViewport.resize` 监听（工具栏态变化不总触发 window resize）。
- **退出状态机**：删 `DWELL_MS`；时间线终点 = 呼吸关键帧 `animationend`（减动效 = 即时完成）；animationend 漏达以关键帧自身 `getTiming()` 读数（delay+duration）镜像兜底——同为动效本体量、非驻留常量。退出判据 `dataT>=0 && animEndT>=0`；Diag SPLASH exit 行 `tl=` 随动为动效结束点（≈1500）。
- 关键帧本体、就绪信号（moment_boot_ok 变化）、260ms 淡出、restChrome、?rescue=1 skip、fail-open、SPLASH 相位留痕（show/data/timeline/exit/end）逐项不变。

## 3. 断言账

- **verify_rustweb §51 扩锁**：新增覆盖几何常量（lvw/lvh + inset 过扫串、负 inset 锚定、html 垫层底、overflow）与时长语义（animationend / markTimeline 在位）；负锁三项：`DWELL_MS` 零残留、`100dvh` 零残留、旧恰覆规则串零残留。§51 ✓；全量 verify **ALL PASS**（213 ✓ 口径、含 §21/§52）。
- **probe_splash_replica**（本机 headless 口径）：
  - S5 改动效结束点语义：早就绪场 1200ms 仍在（动效未完）、退出起始 ∈ [1400, 2100]ms、exit 对账 tl≈1500±150；S5b 晚就绪场不变（就绪瞬间即退）。
  - **S10a（新、判别面）**：CDP `Emulation.setSafeAreaInsetsOverride` 注入 inset 上 47 / 下 34（headless-shell 实测 env() 随之取值），断言画布盒上过扫 ≥47、下过扫 ≥34、高 ≥ 视口 +81——实测 art.y=-47、bottom=886、h=933 全过。
  - **S10b（新、回归守）**：常态 / 视口变高（工具栏收起模型）/ 呼吸峰值三时点，四边极边行列采样：整行多色（渐变）且无根底 #DAE3F0、无白——三时点 × 四边全过。
  - **旧码负对照实跑**：仅回退 index.html（新探针不动）→ 恰 5 红：S5 退出起始 2595ms、S5 tl=2533、S10a 三项（art.y=0、bottom=852、h=852）；其余全同。复原后 **ALL PASS**。
- **构建**：RUSTUP_TOOLCHAIN=1.99.0、MOMENT_SQLITE=1，exit 0。Rust 载荷未动：wasm md5 与 AF（f9ba39b14a）与现行生产逐字相同，sw VERSION 戳仍 ba3de34861；dist 与现行归档 diff 仅 index.html（94 行、全在开屏段）+ storage-worker wasm 字节级路径噪声（同源同尺寸、胶水 JS 逐字同；跨 worktree 路径串方差、既有口径）。

## 4. 差分账（环境说明 + 零引入）

- **box 中断（如实记）**：Simular Box「main」差分跑至 24/68 时先遇端口被旧线遗留 serve 进程占用（该轮结果作废、已剔除）、重跑前又报 box 钱包额度耗尽不可用——box 全量差分未能完成，非本批代码问题。
- **改走本机同口径差分**：同一 runner（run_all_tests 名单 67 套：15 smoke + 52 probe）、同一本机环境跑新构建（newL）全量 + 对其全部红行以 ba3de34861 归档构建逐项仲裁（baseS）。newL：29 PASS / 38 FAIL——本机共享 CPU 节流下时序敏感探针系统性红（box 同批基线为 41/26，本机更红属环境差、非构建差）。
- **零引入判据**：① dist 与 ba3 归档逐文件 diff——仅 `index.html` 变化（94 行、全在开屏段）+ storage-worker wasm 同尺寸字节噪声（同源跨 worktree 路径串方差、胶水 JS 逐字同），其余 26 文件逐字同；② baseS 仲裁：newL 红行逐项在 base 同环境复跑，截至报告时已仲裁 21 项、**21 项全为 base 同红**（含外壳相邻的 smoke-rustweb-misc——其红为 dark card token、base 同值同红，与开屏无关；misc 内「splash overlay removed after ready」真链检查在新构建 ✓）；余项为 music/idb/diag 等与 index 开屏段无代码路径关联的探针，仲裁在后台续跑、若出现 base 独绿项另行上报；③ 受影响面全绿：probe_splash_replica（新安全区用例 S10a/S10b + 时长语义 S5）ALL PASS、probe_bottom_slot_stack PASS、probe_secondary_text_aa PASS、probe_storage_mode 链与 verify_rustweb 全量 ALL PASS。
- 旧码负对照（§3）：探针恰 5 红、点位全在本批语义面，复原后 ALL PASS。

## 5. 部署账

- 构建：`RUSTUP_TOOLCHAIN=1.99.0 MOMENT_SQLITE=1 bash build.sh` exit 0；Rust 载荷未动（wasm md5 `ba3de34861…`、AF `f9ba39b14a` 与现行生产逐字同）——**生产戳不变 `ba3de34861`**，本批为 index-only 增量（同天气注入先例，不跑 archive_release 以免覆盖现行基线归档）。
- staging：dist 副本注入线上现行 `__APP_CONFIG__` 块（127 字符、锚 `</style>` 后），计数 ×1、剥除后与 dist index 逐字节一致；部署后 staging 已 shred 销毁（key 不落任何文档/日志）。
- 部署：deploy_api → **deployment `b145d9b3`**（28 文件、2 上传 / 26 已存在）；传播数十秒后生产域与 deployment 域 index 均与 staging **逐字节一致**（实读核：`__APP_CONFIG__` ×1、`100lvw`/`animationend` 在位、`DWELL_MS` 零残留）。
- verify_live：`LIVE == ARCHIVE`（sw VERSION 与 wasm md5 均 = ba3de34861）。
- 线上探针复跑：probe_splash_replica 自伺服源 index 与 dist index 仅差一行哈希化 JS 文件名（开屏段逐字同），等价性成立；复跑 **ALL PASS**（其间一次在仲裁并发负载下出现单点时序抖动、即刻复跑全绿）。

## 6. 数据四维交代

- **实时性**：退出为事件驱动（animationend + boot_ok 变化轮询收敛）；前景模式 resize/visualViewport resize 即时重算。本线无数据读写面。
- **准确性**：呈现几何以画布盒实测为单源（前景锚定与 slice 映射同盒，不再双源推导）；Diag tl= 记动效结束点实测值、可审计复算。
- **完整性**：退役面 grep 零残留（DWELL_MS / 旧恰覆规则 / 100dvh，§51 负锁守）；消费面（probe/verify/TESTING）同批改判，无孤儿引用。
- **可靠性**：管理器 fail-open 与看门狗兜底不变；animationend 漏达有关键帧 timing 镜像兜底，绝不因动效事件丢失而挂死开屏；覆盖为多项几何上界叠加，单一单位/模型失效不致露带。

## 7. 判读清单（真机终判格）

1. **iPhone 冷启目检（终判）**：开屏全程上下两端无实心栏，渐变铺满全屏（浅/深各一眼）；动效 1.5s 走完、就绪即进首页，无尾部停留感。
2. 工具栏态：冷启后立即上滑/工具栏收起瞬间，开屏不露边带。
3. standalone（主屏幕图标）冷启同检一眼（安全区带为该形态主战场）。
4. Diag 抽查 SPLASH 五行，exit 行 tl≈1500。
