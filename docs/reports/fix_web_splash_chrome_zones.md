# 开屏 chrome 区白栏定点 —— 传播普查 + 单页多变体诊断页（fix_web_splash_chrome_zones）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

状态：**取证阶段交付，未落正式链、不自结案。** 生产仍为
ada502f846（本线只在同一部署里新增一个独立诊断页文件，
应用本体逐字节未动，verify_live LIVE == ARCHIVE）。
终判归用户按 §4 协议回传的三张真机截图；胜出变体才进
§5 的正式链落码。

## 0. 本轮事实基线（主线量测 proven，直接采用）

用户 2026-12-02 13:32 真机截图（生产 ada502f846）：
顶 0–178px 纯白、底 2264px 起纯白；中间渐变连续完整、
logo/标语在位。即 SVG 场盖满布局视口，但 Safari 自画的
上下 chrome 区（状态栏带 + 底栏带）为实心白——根零背景
层后，浏览器没有可延伸进 chrome 区的根背景。

## 1. 代码实证：html/body background 全部写点 × 传播判读

传播规则（CSS Backgrounds 3 §2.11）：画布背景取根元素
（html）背景；**当且仅当 html 的计算 background-image
为 none 且 background-color 为 transparent 时**，改取
body 的背景传播至画布（body 自身盒以该背景按画布定位区
绘制）。门控看的是**计算值**，不是「有没有被指定过」。

| # | 写点 | html | body | 传播判读 |
|---|------|------|------|----------|
| W1 | gen-index 根段（现行 index） | 仅 `height:100%`，背景未指定（计算 transparent/none） | 根段无规则 | html 侧门前提满足 |
| W2 | shell_css BODY_RULE + STATIC_SPLASH_CSS（背板相位） | — | 仅 margin/font，无背景 | 背板相位 body 无背景（现行形态） |
| W3 | base.css `html { background-color: var(--mn-root-bg, var(--primary-bg)) }` | 指定色（var 解析为实色） | — | 若为最终计算值 → 画布取 html 色、body 传播关；开屏期被 W5 内联压过 |
| W4 | base.css `body { background-color: var(--mn-root-bg, var(--primary-bg)) }` | — | 指定色 | 开屏期被 W5 内联压过 |
| W5 | apply_root_splash（现行开屏） | 内联 image:none + color:transparent；--mn-root-bg 置上端点（仅镜像） | 内联 image:none + color:transparent | **门开，但 body 计算背景同为 transparent/none——无物可传播** → 画布无背景 → UA 默认白 → chrome 区白。**与 13:32 截图逐项相容（proven 级代码解释）** |
| W6 | apply_root_bg(Some)（普通页） | 内联 color=c + image:none | 内联 color=c + image:none | html 色非透明 → 画布直接取 html 根色（非 body 传播路径）；单值根色页 chrome 区由此得色——现行定案机制 |
| W7 | apply_root_bg(None) | 内联 color 撤除 → 回落 W3 var 规则（变量撤除时 = --primary-bg）；image:none 内联留置 | 同 | html 背景 = 根页面色 → 画布有色 |
| W8 | 旧 apply_root_gradient（996，已退役） | 内联 image:none + color:transparent | 内联 image=渐变 + color=#3898F8 | html 计算 transparent/none → **按规则门开**，body 背景应传播至画布 |
| W9 | 旧 gen-index 根段（996，已退役） | 仅 `height:100%` | 样式表 body color=#3898F8 + image=渐变 | 同 W8：门开 |

### 1.1 对主线 inferred 的裁决

- **「html 一旦被指定 background（哪怕 transparent 内
  联），body 即不传播」——证伪（按规范文本）。** 门控是
  计算值：内联 transparent 的计算值就是 transparent，
  门保持开。W8/W9 两代写者都把 html 计算值留在
  transparent/none，996 的渐变被困**不是门关**。
- **996 渐变被困 646.7pt 的真断点仍 unknown，但范围已
  收窄**：13:04 截图中 body 的 background-**color**
  （#3898F8）涂满了画布下段，唯 **image** 止于
  646.7pt——即 WebKit 对「传播至画布的 body 背景」中，
  color 与 image 的涂布范围不一致：image 的定位区不是
  画布全幅（inferred：WebKit 以某中间盒——非 body 内容
  盒（背板 bodyH≈0 而图高 646.7pt）、亦非任一标准视口
  口径（与 lvh 852 / svh ≈745 / 852−59−34=759 皆不合）
  ——为 image 定位区）。该口径的身份只能由真机同帧数值
  定：诊断页变体 A 复刻 W9、且屏显 innerHeight /
  visualViewport.height / body 盒高，A 截图一张即可对账。
- **本轮白栏（ada 版）的机制则已 proven**：不是门关、
  不是 fixed 层不够高，而是根上**零背景**——画布无色、
  chrome 区只能取 UA 默认白（W5）。fixed 层按定义只在
  布局视口内作画，进不了 chrome 区。要给 chrome 区送
  渐变，只剩两条路：画布传播（变体 A/C）或 theme-color
  单色（与「渐变进 chrome 区」目标不符、且开屏期 meta
  缺席是既定口径，不在本轮候选）。

### 1.2 同型面登记（只查不动）

普通页根色走 W6/W7 的 html 直取路径、单值平色涂满画
布，无 image 定位区问题——与开屏渐变面不同型，颜色零
改动（用户红线）。

## 2. 诊断页（单页多变体，独立路径）

- 文件：`tools/splash-diag/splash-diag.html`（生成器
  `gen_splash_diag.py` 同目录：SVG 单件自 splash.rs
  SPLASH_SVG_HTML 逐字节提取 28,826 B、与生产片段同
  值；A/C 渐变串与 SPLASH_GRADIENT_* 常量逐字对账后
  才生成）。不进生产开屏链、不被 index 引用。
- 直达 URL（已部署、与本地逐字节同）：
  **https://canopies-moment.pages.dev/splash-diag.html**
  （部署子域同件：https://e64532ce.canopies-moment.pages.dev/splash-diag.html ）
- SW 面：生产 sw.js 对 .html 走网络优先、仅断网回退
  index——主域 URL 不受应用 SW 拦截（代码实读）。
- viewport meta 与生产逐值同（含 viewport-fit=cover）；
  无 theme-color（与开屏期同）。
- 三变体（按钮切换、类名挂 html，根配置逐项对生产）：
  - **A**：html 无 background 指定（页内除 B 清零规则
    外无任何 html background 规则）；body = 底色
    #3898F8 + `linear-gradient(-14.2262deg, #1462C4,
    #3898F8)`（深色 #29292B / -14.1050deg 对）；无
    fixed 层。= W9 复刻。
  - **B**：html/body 背景清零（transparent/none，W5
    计算等值）；fixed inset:0 单件 SVG（场 + fg）。
    = 现行生产对照。
  - **C**：根配置同 A；fixed SVG 只承载 fg（场矩形
    display:none 压过深色规则）。
- 屏显（面板居中偏上、避开上下边，截图内可读）：变体
  名 + 根配置一行、innerHeight、visualViewport.height /
  offsetTop、docEl.clientHeight、screen 宽×高、DPR、
  body rect 高、fixed 层 rect 高、html/body 计算背景
  （色值 + image 类）。切换/resize/scroll/vv 事件 +
  500ms 轮询刷新。
- 本地冒烟（Chromium 393×852 口径，**只证 JS 与计算
  值无误、不构成 Safari 带区证据**）：A html
  transparent/none、body rgb(56,152,248)+gradient、
  bodyH=0、无 fixed 层；B 双根 transparent/none、
  fixed H=852=innerHeight；C body 同 A、fixed H=852、
  场矩形 display:none；零 pageerror、读数 10 行齐。

## 3. 部署账（诊断页这一件）

staging = 归档 ada502f846 全量（去 meta.json）+ 线上
index 提取的 __APP_CONFIG__ 块单进程注入（×1、标记零
残留、值不落日志/文件）+ splash-diag.html；deploy_api
→ deployment e64532ce（production），输出「1 to
upload, 28 already present」——应用 28 件零重传零改
动。验活：verify_live ada502f846 **LIVE == ARCHIVE**
（sw VERSION + wasm md5 双同）；诊断页主域 + 部署子
域双 FETCH 与本地**逐字节同**；线上 index 实读
__APP_CONFIG__ ×1、theme-color 0。staging 用后 shred。

## 4. 用户判读协议（一轮定胜负）

打开 https://canopies-moment.pages.dev/splash-diag.html ，
逐个点 A、B、C，**每个变体截一张全屏图**（共 3 张，
面板数值会同帧入图）。判读表：

| 变体 | 若上下 chrome 区与屏内渐变连续、无实心栏 | 若 chrome 区仍白/实心 |
|------|------|------|
| A | **传播路成立**：body 渐变可进 chrome 区 → 胜出候选（再与 C 比 fg 完整性） | WebKit 传播连 color 带 image 都不送 chrome 区（或送色不送图）→ A 出局，看 A 图中渐变在屏内的截止行 + 数值行定 image 定位区身份 |
| B | 与 13:32 截图矛盾（预期仍白）→ 若真不白，说明白栏另有其因（如首帧时序），转查时序面 | 预期结果：对照组成立（根零层 → chrome 白） |
| C | **首选胜出**：传播送场 + SVG fg 与生产同件、交接面最小 | 同 A 的归属法 |

补充判读：A/C 图中屏内渐变若仍有截止线，量截止行高
度 % 并与同图数值行（innerHeight / vv.height /
bodyH）对账——646.7pt 的身份当场落定，不再另开一轮。

## 5. 后续（待截图，不预设）

胜出变体落开屏正式链：背板根段与 apply_root_splash
按胜出形态改判（A/C 胜出 = 场回 body 传播 + SVG 退
为 fg 件或与 C 同形；B 意外胜出 = 查时序面）、§53 锁
改判 + 负对照、verify/探针期望模型同步、报告续编本
文件。终判仍归用户冷启截图。
