# Web 开屏带案 · 渐变覆盖根治报告（fix_web_splash_gradient_coverage）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

日期：2026-12-02。触发：用户真机冷启截图（13:04，生产 996cbc7cb9
之上）实报「还是有两个底色」。主线量测（1179×2556 截图）：
顶带已消失（顶部起即渐变本体、连续下降）；渐变在 y≈1940
（屏高 75.9%）处截止，截止行 (24,104,203)；其下整片平色
(55,152,247) ≈ #3898F8，工具栏环绕区同此平色；截图无
logo / 标语 / 进度。

**结论先行**：断点 proven 有二——(1) 开屏背景是「平色层 +
渐变图像层」两层叠结构，盒外露色 = 平色层取值（截图平色
(55,152,247) 与 body background-color #3898F8 (56,152,248)
逐值吻合）；(2) 渐变是 body 的背景图像层、尺寸系于 body 盒，
盒高由内容/高度链决定而非视口，截图反推盒高 646.7pt ≠ 视口
852pt。修法按用户改判：**场渐变并入开屏 SVG 单件**（底矩形
全幅承载、端点色码作 stops、slice 盖满），SVG 层以
**position:fixed; inset:0 锚视口**定尺寸，body/html 在开屏
相位**零背景层**（平色层整体退役）。已部署生产戳
**ada502f846**（deployment d07a71b0），双域 LIVE == ARCHIVE。
**本报告不自结案**：物理屏终判归用户冷启截图（判读表见 §9）。

## 1. 五面排查账（proven / inferred / unknown）

### 面 1 · 相位定性 —— proven：背板首帧

- 生产 index（归档 releases/996cbc7cb9/index.html，34,529 B，
  verify_live 证与线上逐字节同源）body 只有
  `<div id="main"></div>`、无任何开屏标记——背板相位屏幕上
  只有 ROOT-GEN 的 body 背景两层。
- SplashPage 挂载即无条件渲染 SVG（含 logo），退出 260ms
  淡出期 logo 仍在 DOM；截图无 logo/标语/进度，与 fg 在场
  任一时刻不相容，只与「wasm 未至、背板独呈」相容。
- 故截图全像素归属背板：渐变 = body background-image，
  盒外平色 = body background-color。

### 面 2 · 服务端到像素全链 —— proven：新背板、无缓存责

- 生产 ROOT-GEN 段实读：`html{height:100%}`；body
  background-color #3898F8（深色 #29292B）+
  background-image linear-gradient(端点色码，浅
  −14.2262° / 深 −14.1050°)。gen-index 生成逻辑与之同源
  （main.rs 写根段、gradient_top 派生平色）。
- SW（sw.js）：导航 network-first、VERSION = wasm md5
  换代即旧缓存 activate 清除。截图平色 (55,152,247) 与
  新版 #3898F8 (56,152,248) 吻合、与旧版衔接色 #3594F5
  (53,148,245) 不吻合 → 用户命中的是新背板，缓存面无责。
- `__APP_CONFIG__` 注入点在 head 内、部署 staging 注入，
  不涉首帧高度与背景。

### 面 3 · 涂布链全量 —— proven：两层结构 + 盒系 body

- 写者全量：背板 ROOT-GEN（构建期）与 apply_root_gradient
  （运行期）写同一件事——html/body 内联 background：
  color = 上端点派生平色、image = 端点渐变、size auto
  （= 元素盒）、attachment scroll、repeat 默认。apply_root_bg
  是另一写者：纯色 color + image none（首页/编辑页根色），
  与渐变写者互斥时序（开屏期渐变、claim 后纯色接替）。
- body→canvas 传播：body 背景传播至画布时，**color 涂满
  整个画布、image 只涂 body 盒**（CSS Backgrounds 传播
  规则）——这正是「盒外是平色、且平色恰为 background-color
  取值」的结构成因，与截图逐项吻合。
- #mn-splash / art / fg 各层：wrap fixed inset:0（锚视口）；
  art 旧式以 100lvw/100lvh + inset 外扩定尺（过扫自保，
  与 body 盒无关）；fg 为 SVG 内部变换。开屏件自身的盒
  从来满视口——未满的是 body 背景图像层。
- 退出交接拍：exit 同拍 apply_root_bg 接替 + theme claim，
  本线不动（帧探针证 convT−exitT = 9ms 不变）。

### 面 4 · 视口口径全量 —— 646.7pt 归属 unknown

- 代码用点全量：背板/开屏只用 height:100% 链、100lvw/lvh
  （art 过扫）、100dvh（编辑页布局一处，与开屏无关）；
  innerHeight/visualViewport 无读点（量测探针除外）。
- 646.7pt（852 × 75.9%）与公开标准量逐项对账全不吻合：
  lvh/vh 852、svh/innerHeight（工具栏展开）≈745、
  852−59（状态栏+工具栏带）=793、852−59−34=759。Safari
  首帧 body 盒的实际决定量（ICB 时序 / 工具栏状态 / 垫层）
  本地无从复现 → **unknown**。下一探法见 §9 判读表
  （一次截图多面判读 + 分层试色诊断口径设计）。
- 但修法不依赖此 unknown：断点 (2) 的要害是「盒系 body」
  本身——无论 646.7pt 由何口径决定，把场移出 body 背景层、
  改锚视口后，该口径整体退出开屏链。

### 面 5 · 同型面 —— proven：其它页面无同型露底

- 全仓 grep：splash.rs 的清零写者之外，无任何代码写
  background-image；editor effective_bg 只返回颜色串。
  首页/编辑页根页面色是**纯色单层**——color 层经画布传播
  涂满整个画布、不受盒尺寸限制，无「图像层盒外」问题，
  只是纯色同值本就看不出盒界。只登记、不动任何颜色
  （用户红线）。

## 2. 修法（SVG 单件 + 根零层 + fixed 锚）

| 件 | 改判 |
|---|---|
| 场入 SVG | SPLASH_SVG_HTML 的 defs 加双场渐变（浅 field-l / 深 field-d）：轴取矢量源 background 的 start/end（浅 (929.239,2618.058)→(249.462,−63.236)；深 (926.273,2618.251)→(252.431,−63.428)），stops 只端点色码（浅 #1462C4→#3898F8、深 #131315→#29292B）；defs 后双底矩形（1179×2556，class mn-splash-field-l/d）全幅承载，深浅显隐与 logo 同例（CSS display 切换）。preserveAspectRatio="xMidYMid slice" 不变 |
| 背板静态件 | gen-index 新增 --fragment 模式：静态片段与 Dioxus 件**同一生成函数**（build_fragment），gen --check 以逐字节全等锁之（实测同为 28,826 B）；index 在 #main 前置 `<div id="mn-splash-static">`，STATIC_SPLASH_CSS 以 fixed inset:0 锚视口、art inset:0 满铺；SplashPage 挂载首行摘除静态件（同帧无双呈：摘除与挂载同任务） |
| 根零层 | gen-index 根段只剩 `html{height:100%}`，body 零 background（§21 计数须 0）；apply_root_gradient 改名 **apply_root_splash** 并改判为只清零：html/body 内联 image none + color transparent，--mn-root-bg/--mn-root-rgb 镜像置上端点（量测/派生面、呈现被内联透明压住）。splash_top_color 改判注释：只供镜像/theme 单色派生、**不得再作背景下层** |
| art 定尺 | splash.css：art 改 position:absolute; inset:0; width/height:100%（删 100lvw/lvh + inset −2% 过扫旧式）；wrap 保持 fixed inset:0 |
| 退出交接 | 不变：exit 同拍首页根页面色（纯色）经 apply_root_bg 接替 body、theme 同拍 claim |

**两盒数值对账**（用户锚点问）：

| 盒 | 高 | 锚 |
|---|---|---|
| 现行 body 盒（截图反推） | 646.7pt（75.9%） | 内容/高度链（归属 unknown） |
| fixed 层盒目标 | 852pt（视口全高） | position:fixed; inset:0 + viewport-fit=cover（index 既有） |

探针机制证据（Chromium 口径、只证锚法成立）：replica S12a
实测 wrapH = 852 = innerHeight（bodyH = 1057 对照——内容
盒与视口盒自此分家）；frames 探针 99/98 帧几何覆盖
geoBad = 0；S10a 改判为「art 盒与视口逐边恒等 ±0.5」
（旧过扫断言退役）。物理屏终判仍归真机。

**与 100dvh 否决令的区别**：否决的是以 dvh 作**布局**口径
（内容盒随工具栏伸缩跳动）；本修法只动**背景涂布载体**
（场从 body 背景层移入 fixed SVG 件），不改任何布局盒：
#app / 编辑页 / 首页布局尺寸逐值未动（verify §53 ⑦ +
misc 冒烟全绿为证），fixed 层是纯呈现层、不参与布局流。

## 3. §53 改判与负对照

§53 整段改判为「SVG 单件 + 根零背景层」六面锁：① SPLASH_SVG_HTML
承载双场（defs + 双矩形在位、body background 字面退场）；
② apply_root_splash 只清零（两层背景写法禁回潮）；③
SPLASH_JOIN 退役保留；④ 镜像派生只准 splash_top_color；
⑤ theme 双向零命中；⑥ art 锚口径（lvw/lvh 定尺禁回潮、
wrap fixed 保持）。§21/§51 同步改判（根段零背景、静态
片段字面锁、令牌换新）。

负对照（恰红实证、复原后全绿）：

| 对照 | 手段 | 结果 |
|---|---|---|
| gen --check | 根段加回 body background | 红（根段零背景锁） |
| gen --check | 删场底矩形 | 红（SVG 单件全等锁） |
| verify §53 | apply_root_splash 加平色写 | 双红 |
| 探针 | 旧生产 996cbc7cb9 跑新 replica | S8/S10a/S10b/S9 恰红（旧 art.h=933 过扫形态、旧 CSS 重映射角点 (41,41,43) vs 矢量真值 (34,34,36)） |

探针模型改判：期望值模型由 cssGradAt（CSS 盒相对仿射
重映射）换 svgFieldAt（slice 变换 + 矢量轴两端点插值）
——宽高比 ≠ 画布比时两模型分叉（S10b 740 高 / S9 横屏
实证），SVG 件的真模型是 slice；旧函数删除。

## 4. 专节：为何当初场没进 SVG

账面事实（git + 报告链）：外壳时代 gen_splash_svg.py 只产
「脸」片段（logo/标语/进度环），场由根背景承担——当时的
分工有其道理：根背景除开屏呈现外，还兼**画布传播**职责
（带区/overscroll 染色、theme-color 派生同源）。Rust 页化
（Index 整册 Rust 化）时沿袭了这套分工：SplashPage 只搬
脸、场续留 body 两层；四令合一（e8648d4d）把根页面色收敛
到 html/body 一处持有，仍是「管理上一处」。本次改判动的
正是这个沿袭：画布传播职责改由 fixed SVG 件以视口锚
直接承担（overscroll 区由 slice 盖满 + html height:100%
链兜底），根背景层整体退出开屏，脸与场在 SVG 内重新
合成一件。

与「渐变色码作根页面色」定性的关系：**定性不变**——
开屏相位根页面色之值仍是端点色码（浅 #1462C4→#3898F8 /
深 #131315→#29292B），单源仍在 splash.rs 常量、gen-index
以矢量源 ↔ 常量双向对账锁之；变的只是**承载体**：由
body 的 CSS 两层改为 SVG 场的 stops + 底矩形。色码在
退出后仍按原拍由首页根页面色接替。

附带纠偏：旧 CSS linear-gradient 是矢量场的仿射重映射
近似，角点与真值的偏差可达 ~7（S9 平板横屏角点实证）；
SVG 场按矢量源轴原样呈现，与原生开屏同场。两端点插值
vs 33 停点表中段最大差 9.38（浅）/ 3.38（深）为前令
既定偏差账、本线沿袭（stops 只端点是用户令）。

## 5. 数据四维交代

- 实时性：开屏呈现不涉数据读写；静态件与 Dioxus 件同一
  生成函数逐字节全等，构建期即收敛、无运行期双源漂移。
- 准确性：场色码 = 矢量源端点（gen --check 双向对账 +
  §53 ④ 单源锁）；探针期望模型改判为 SVG 真模型
  （svgFieldAt），量测不再以近似模型判真件。
- 完整性：平色层三处退役面（背板填充 / apply_root_gradient
  底色 / splash_top_color 平色用途）grep 零残留
  （apply_root_gradient 标识符全仓零命中）；其它页面
  颜色零改动（面 5）。
- 可靠性：负对照四项恰红（§3）；静态件摘除与挂载同帧
  （S8 证应用未至时静态件在位、挂载后零残留）；WebKit
  本机探针因 WPE 的 libEGL 被改名 .bak 环境阻塞未跑
  （未动共享安装），引擎族证据缺口如实登记、终判归真机。

## 6. 验证与部署账

- gen-index --check 全过（新增：根段零背景、场端点双向
  对账、SVG 单件逐字节全等、静态 div 在位）。
- build.sh 成功，wasm 4,364,047 B；verify_rustweb：
  §21/§51/§53 改判后 **ALL PASS**。
- probe_splash_replica **ALL PASS**（S8 静态件、S10a 锚
  恒等、S12a wrapH=852=ih/bodyH=1057、S12d 根零层）；
  probe_splash_frames **ALL PASS**（convT−exitT = 9ms 双
  明暗、geoBad = 0、违规计数全 0）；smoke-rustweb-misc
  全绿（ERRORS: none）。
- 部署：归档 releases/ada502f846（7,345,567 B）；staging
  自线上 index 注入 __APP_CONFIG__（×1、标记零残留、
  用后 shred）；deploy_api → d07a71b0.canopies-moment
  .pages.dev；verify_live 主域 + 部署子域双 **LIVE ==
  ARCHIVE**；线上 index 实读：mn-splash-static 在位、
  field defs 在位、body background 零、theme-color 零。

## 7. 真机判读表（一次冷启截图多面判读）

请用户冷启一次（杀进程重开）截一张开屏图，按下表判读，
一次到位、不需多轮：

| # | 看点 | 期望（修后） | 若不符的归属 |
|---|---|---|---|
| 1 | 整屏自上而下 | 只有一段渐变、无任何截止线、无平色带（顶/底/工具栏环绕同渐变） | 仍有截止线 → 记线位置 % 与线下色值，转下一探法（诊断页分层试色） |
| 2 | 底部工具栏环绕区 | 与屏内渐变连续同色系（下端点域 (24,104,203) 附近） | 环绕区独立平色 → Safari 画布传播面单独立案 |
| 3 | logo/标语/进度 | 背板相位无（正常）；若恰捕到 fg 相位：logo 在场且其下仍是同一渐变、无第二层 | fg 在场而场断裂 → 开屏件内层问题、与背板无关 |
| 4 | 退出后首页 | 根色 #DAE3F0 平色、无闪带 | 闪带 → 交接拍问题（帧探针本地已绿，属 Safari 时序面） |

视口 unknown 的下一探法（若 #1 不符才启动）：做一次性
诊断页同帧呈现 innerHeight / visualViewport.height /
svh / lvh / dvh 数值行 + 四层试色条（body 盒 / fixed /
absolute / 画布传播各一色），一张截图同时定 646.7pt
归属与各层实际涂布高——不让用户盲验多轮。
