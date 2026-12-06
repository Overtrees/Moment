# Web 开屏全面铺满根治（fix/web-splash-fullbleed）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

触发：用户 2026-12-02 10:07 浅色真机截图第三次实报——开屏上下仍有
平色带与页内对角渐变场成台阶；用户同轮给出结构口径：开屏的背景与
其他页面同一种东西、须全面铺满、声明 cover 是关键；另答用户问
「滚动是不是 html body 控制」于 §1.4。基点：fix/web-splash-bands-r2
尖 62f6c73f（生产戳 26181247df）。

验收口径（用户裁定）：以用户真机截图为准，box 绿不作结案依据。
本线部署后须由主线以 in-app 浏览器（真机口径）双模截图采样复检，
判据见 §5；本报告不自结案。

## 1. 定因（逐项实证）

### 1.1 用户截图逐区像素（proven）

用户截图（1179×2556）逐区采样：

- 顶带：y≈0–0.085 全宽平色 (54,148,244)≈#3694F4，与下方渐变场成
  台阶（红箭所指 ≈y 0.08）。
- 底带：y≈0.87 起全宽平色 #1563C7（红箭 ≈y 0.87–0.90）。
- 页内：真对角渐变场（原生矢量斜坡）。

两带色 = 浏览器（宿主）绘的平色 tint ≠ 页内渐变层——不是渐变停点
问题，是「谁在绘哪一区」的结构问题。

### 1.2 声明审计（proven）

- 现行生产 index 第 5 行 viewport meta **已含 viewport-fit=cover**
  （逐字：width=device-width, initial-scale=1, maximum-scale=1,
  user-scalable=no, viewport-fit=cover）——缺口不在声明层；用户
  「声明 cover」的要求在字面层早已满足，带区依旧 ⇒ 病根在背景的
  持有结构，不在声明。
- r2 终态的背景持有：根背景 = html/body 平色垫层（MN-ROOT-GEN：
  `html, body { background: #1564C6 }`，深 #141416）；渐变只活在
  开屏覆盖层内的 SVG 画布（bg rect + linearGradient）；宿主带区
  的色走 iOS 26 tint 取色链，由 claim 分发的 theme-color 与贴边
  12px 边缘条（.mn-splash-edge-t/b，持上下边缘衔接值）供给。

### 1.3 宿主 tint 模型考证（多源一致，外部考证）

iOS 26 Safari 的带区（状态栏带/底带/overscroll 相邻区）按 CSS 派
生的**纯色 tint** 绘制，theme-color 已惰性（WebKit bug 301756）；
取色链：该边 fixed/sticky 元素的 background-color → body → html；
命中元素透明时改**像素采样并缓存**（按边中点 hit-test、最上层
fixed 胜出）。

推论（本案定因核心）：带区是平色机制——平色 tint 与页内渐变场
之间**必有台阶**，边缘条把台阶压到 minimax（衔接值沿横边最坏残
差：浅 top 3.85/bottom 2.17、深 top 1.66/bottom 1.00）已是该机制
的数学上限，r2 在此模型内无再优化空间。带区要呈渐变真值只有两
条路：① 根背景**传播**——根元素背景 image 本身被绘入整幅画布
（含带区/overscroll 区），带区即场本身；② 像素采样命中渐变边
缘真值。两条路都要求**边缘不立纯色件**：边缘条恰是把取色链钉
死在平色上的那件。

### 1.4 逐区归属表（r2 终态，截图时点）

| 区 | r2 绘制者 | 色源 | 本线终态绘制者 |
|---|---|---|---|
| 顶带（状态栏带） | 宿主 tint | theme-color/边缘条 top 衔接值（平色） | 根背景传播（渐变场本身）或采样场边缘 |
| 页内 | 开屏层 SVG bg rect | 矢量渐变 | 根背景（html 渐变，同源） |
| 底带（药丸周边/手势区） | 宿主 tint | 边缘条 bottom 衔接值（平色） | 根背景传播/采样 |
| overscroll 相邻区 | 宿主 tint | 根（html）背景传播的平色垫层 | 根背景传播的渐变场 |
| 动效（呼吸 logo/标语/进度） | 开屏层内容 | 不变 | 开屏层内容（骑在根背景上，不变） |

用户问「滚动是不是 html body 控制」答：滚动行为由文档滚动容器
决定，而 overscroll 与带区这些「页面之外」的相邻区由**根（html）
背景传播**绘制、html 无值时取 body——终态 body 不自带背景，根
背景单点持有，滚动相邻区与页内同源同场。

### 1.5 正面对照：旧恐龙启动页（proven）

复刻前 index（646d412b）：同一条 viewport meta（含 cover）；
`body { background: #DAE3F0 }`（深 #000000）、theme-color 同值；
启动层 `.splash` 为普通流内**透明**内容层（恐龙浮动动画 +
spinner 骑其上），无自带背景、无覆盖层背画布——背景只住根一
处，构造上不可能出两色带，用户亦从未报恐龙页有带。开屏复刻线
把背景搬进覆盖层自带画布，是带问题的结构起点；本线按用户口径
回到「开屏 = 普通页面」的同一结构：根持背景、内容层透明骑上。

## 2. 终态结构（普通页面模型）

- **根背景 = 渐变本体**：生成器把原生矢量渐变（SVG userSpace
  轴）仿射重映射为 CSS linear-gradient（角度 = atan2(ux, −uy)：
  浅 −14.2262°/深 −14.1050°，停点经参考盒 1179×2556 换算、可落
  0–100% 外），写入 MN-ROOT-GEN 的 html 规则；数值验证：CSS 斜
  坡 vs SVG 斜坡 41×81 网格双模式最大通道差 Δ=0.0004（生成器
  --report/--check 锁 Δ≤1）。
- **html background-color = 上边缘衔接值**（浅 #3594F5/深
  #272729）：渐变 image 之下的底，image 在位时不可见；tint 取色
  链若达 html，顶带取此值（与 r2 边缘条 top 同值、无退化）。
- **根元素满高**（html height: 100%）：结构件非装饰——根背景定
  位盒取根元素盒，开屏期文档无 in-flow 内容时根盒高塌为 0、渐
  变被压成只随 x 变的列场（§3 实证）；满高使定位盒恒 = 视口盒。
- **开屏层回归透明内容层**：SVG 删 bg 双 rect 与 bg 双渐变
  def（片段 31,525→28,208 B）；logo/标语/呼吸/进度逐值不变，
  画布盒几何与 applyFgMode 不动。
- **claim 瘦身**：置 `html[data-mn-chrome="app"]`（生成器同段规
  则 `background-image: none`）+ 既有 theme-color 分发——根渐变
  在应用根色落地拍同拍撤下（内联 background 简写同拍覆盖为兜
  底、applyFallbackChrome 同步置属性）；r2 实证的次帧重分发竞
  态根治保留。
- **退役账（机制净减少）**：边缘条整套（两 div + CSS + exit 条
  色过渡段 + dropOverlay 清理段）、html/body 平色垫层、art bg
  层——三组退役；保留：根渐变单点、claim 精简版（交接仍有实测
  依据：退出后应用根色接管须同拍）、兜底、refresh 分发。

## 3. 空文档定位盒缺陷（本线新实证，proven 于 box 双引擎）

探针首跑 S12 整幅恒 (53,148,245) = html background-color 平色。
最小页对照实验（同一 MN-ROOT-GEN 段）：

- 空 body：场被压扁——整幅只随 x 变（列场），Chromium 与
  WebKit 同型；
- +html height:100%：几何完全正确（四角/中心逐点对场）；
- +in-flow 100vh 内容：同样正确。

定性：根背景定位盒取根元素盒高，空文档时塌为 0，渐变线长只剩
宽度分量 ⇒ 列场。颜色传播不受影响（恐龙页平色全屏正常即因
此），只有 image 几何受此约束。开屏期外壳正是空文档形态——若
不处置，真机开屏将呈列场（错场、无平带但场不对）。处置 = 根
满高声明入生成段（§2），base.css 既有 `min-height: 100%` 与之
同向不冲突。

## 4. 断言改判（锁机制、带负对照）

- verify_rustweb §21 改判：根渐变在位（满高 + 底 = 上边缘值 +
  linear-gradient token）、viewport-fit=cover、body 无背景、边
  缘条/art bg 零残留（grep 实证）；§51 ⑥注与常量表换根渐变
  token + claim 置属性 token，负锁加 mn-splash-edge /
  mn-splash-bg / `html, body { background` / `body { background`。
  **负对照已验：旧构建 62f6c73f 的 index 在新锁下全红。**
- probe_splash_replica：期望引擎换根渐变独立复算（发射停点 +
  浏览器语义回代；首跑实证直映射 SVG 斜坡漏盒尺度因子会系统
  性偏暗，已改判并注记）；S12 改单画者账（S12a 结构、S12b 场
  期望 ±3 + 缝步进旧阈值保留、S12d/S12f 交接 = attr/image 断
  言）。**本机实跑 ALL PASS。**
- probe_splash_frames：记录器改 attr/grad/edges 审计；F-A/F-G
  全行场期望；F-B 改判「背景翻转离散同拍」（过渡窗 ≤2 帧、窗
  内无第三色；旧构建 260ms 渐变淡出对其为负对照）；stub 视觉
  落地延时建模为应用挂载延迟（claim 先于 boot_ok——旧 stub 即
  时落地把渐变相位压至亚帧，系量法修正、非产品面）。**本机实
  跑 FRAMES ALL PASS**（WebKit×3 + Chromium×3 + 工具栏场）。

## 5. 构建、部署与对账

- 完整构建（本机兜底机位，RUSTUP_TOOLCHAIN=1.99.0、
  MOMENT_SQLITE=1）：dist 7.0M、wasm 4,244,854 B；
  verify_rustweb 对自有 dist **ALL PASS**（§21/§51 改判在内）。
- 构建戳 **26181247df 与前生产同值**：戳源自 wasm md5、本线未
  改 Rust 代码、确定性构建同值——本线为外壳单点变更。归档
  releases/26181247df 已更新为本构建（7,245,900 B、wasm md5
  26181247dfbc5e3a34b973fcefc5ec81）；**r2 归档已先原样留底**
  于 tools/releases-archive/26181247df-r2-62f6c73f（可经
  rollback_release.py 以目录回滚），未毁回滚点。
- staging 注入：自线上现行 index 提取 __APP_CONFIG__（×1 断
  言）注入 staging 的 </head> 前，注入后计数 ×1 复核；值只在
  进程内流转、不落日志/文档，含值的临时文件已 shred。
- 部署：deploy_api.py（blake3 缺失以独立 venv 补齐）→
  **DEPLOYED https://deeb7637.canopies-moment.pages.dev**
  （production；3 文件更新、26 已在位）。
- verify_live：**LIVE == ARCHIVE**（sw VERSION + wasm md5）。
- 线上 index 实读（9 项全 ✓）：浅/深根渐变规则在位、claim 规
  则在位、viewport-fit=cover、config ×1、mn-splash-edge /
  mn-splash-bg / 平色垫层三项旧残留全无。
- 前后像素对账（box 双引擎）：改前 S12 整幅恒平色（列场）/
  replica 30 红 → 改后 replica **ALL PASS**、frames **ALL
  PASS**（在位帧边缘行逐点 = 渐变场期望：WebKit 在位帧
  13/15/24、Chromium 37/35/37；背景翻转过渡窗 0 帧）。

### 真机终判（本线未执行，交主线）

本线（子代理）不能操作 live browser——部署后 in-app 浏览器
双模截图采样**未做**，须主线执行，用户真机截图为最终验收。
顶带判读三结局：

| 真机顶带 | 定性 | 后续 |
|---|---|---|
| 呈渐变场本身（与页内连续） | 根传播成立 | 全治、结案 |
| 仍 #3594F5 平色 | tint 走 theme-color/采样面、未达根 image | 条退役无害、底带应已随采样/传播改善；顶带另议（须回主线裁） |
| 变上边缘底色值之外的平色 | 取色链达 html 色层 | 回主线另议 |

底带先行判读：底带取色链下端无 theme-color 对应面，根传播/
边缘采样任一成立即应呈场值——若底带已呈渐变而顶带仍平色，
即顶带独走 theme-color 面的实证，按上表第二行处置。

## 6. 数据四维交代

- **实时性**：根交接仍同拍——claim 置属性撤渐变与应用根色落
  地同拍、rAF 次帧重分发（r2 实证竞态根治）保留；F-F 审计
  claimT ≤ exitT、在位期根渐变恒在位，frames 探针绿。开屏时
  长/退出语义逐值不变。
- **准确性**：根渐变与原生矢量源同源派生、数值验证 Δ=0.0004
  （锁 Δ≤1）；探针期望自矢量 JSON 独立复算（发射停点 + 浏
  览器语义回代），双引擎逐点对场绿。带区终值以真机判读为
  准（§5 三结局表），不以 box 绿冒充。
- **完整性**：退役三组（边缘条/art bg/平色垫层）grep 零残
  留、verify 负锁在位、旧构建负对照全红；配置注入 ×1 核验、
  线上实读零旧残留；r2 归档留底、回滚路径完整。
- **可靠性**：兜底路径 applyFallbackChrome 保留且同步置属
  性（内联简写同拍覆盖 image）；theme-color metas 保留（标
  签页外消费方）；空文档定位盒缺陷以根满高结构声明根治
  （双引擎实证、非消费方补丁）；部署走归档→注入核→部署→
  LIVE==ARCHIVE 既有确定性通道。

