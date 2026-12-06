# Web 开屏上下带 R2 线：逐帧定因 + 铬面单一机制收敛（fix_web_splash_bands_r2，2026-12-02）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

基点：fix/web-root-converge @ c5186325（deployment 55d8cbbb）部署后用户真机实报
「问题依旧」，2026-12-02 09:31 补充两现象：① 上下带区各有两处颜色并存；
② 进首页后开屏色残留约 1 秒才消失。用户直令：按红线全面排查——现有两套颜色
机制（外壳生成器派生 vs 应用 apply_root_bg）并行供值是缝的所在，不行就重构。
本线量法换时间维：冷启全程逐帧拆解（WebKit 录屏 25fps 抽帧 + Chromium CDP
screencast 密帧 + rAF 逐帧四面留痕），并以真实应用构建跑同一审计作对照。

## 一、两现象定因（逐帧 + 像素坐标）

### 现象 1：上下带区各有两处颜色

**定因：同一端存在两个不同值的供色者——宿主带（host band）与页内边缘。**
带不在文档内：iOS 26+ Safari 普通标签页 theme-color 惰性（WebKit bug 301756
工程师确认 + 多方实测考证），带色由页面 CSS 逐边取样派生：贴边 fixed/sticky
元素的 background-color 优先，其次 body，再 html；页面不滚动时带呈该派生平色。

坐标账（用户 2026-12-01 深色冷启截图，1179×2556）：

| 端 | 区 | 采样点 | 实测 | 来源 |
|---|---|---|---|---|
| 顶 | 宿主带 | y≈33/2556 | (31,31,33) | 旧垫层/theme 值（#1F1F21 系） |
| 顶 | 页内边缘（渐变上边缘行） | y≈129/2556 | (38,38,40)–(41,41,43) | 开屏渐变本体 |
| 底 | 手势条玻璃区 | y≈0.908H | (0,0,0) | 玻璃透黑 |
| 底 | 条下带区 | y≈0.962H | (30,30,32) | 垫层值 |

现行生产构建的供色结构（每端两值）：

- 顶端：宿主带取样值 = #mn-splash 的 background（当时 = 下边缘衔接值，
  浅 #1564C6 / 深 #141416）vs 页内渐变上边缘（浅 ≈(53,148,245) / 深
  ≈(39,39,41)）——色差浅 ≈47 / 深 ≈19，两色并存即此。
- 底端：宿主带同取下边缘值，页内渐变下边缘与之近同值（差 ≤3），但带区与
  手势条玻璃区（透页内/黑）仍成两色；退出后带区滞留开屏期取样值 vs 应用
  根色再成两色（与现象 2 同源）。

前两线量法为何照不到：box 引擎不绘宿主带（带在视口外），且默认 theme-color
绘制模型；iOS 26+ 上 theme-color 改值是空操作——根收敛线把 theme 改对了，
真正的取样面（#mn-splash 的 background）却被它与 html/body 绑成下边缘单值，
顶带反而被染按下边缘值。帧级量测同时证伪动画四嫌疑（详见 §三·附）：呼吸
transform 只作用内层 `<g>`、淡出整层均匀混合、手机宽高比下前景无变换、
vv/resize 即时消费——页内绘制与时序无缺口；SW 陈旧经预置旧 SW 功能测试
排除（旧 SW 在位、sw.js 字节不变时换 index，重载/新页签/断网回落全跑新版）。

### 现象 2：进首页后开屏色残留约 1 秒

**定因：四面收敛是「退出末拍事件」，不是「应用根色落地事件」——双写者、双时点。**

真实应用在 box 内跑现行生产构建（帧探针 REAL 模式，WebKit，rAF 逐帧记
html/body/theme 计算值 + 管理器 stage 留痕）：

| 量 | 深色 | 浅色 |
|---|---|---|
| timeline（动效毕） | 1658ms | 1547ms |
| data（boot_ok，退出门） | 2707ms | 2557ms |
| exit（淡出起） | 2708ms | 2557ms |
| end（卸载+外壳写面） | 2973ms | 2822ms |
| **四面首次同值 convT** | **2976ms** | **2826ms** |

即：四面直到退出末拍的外壳补写（restChrome）才同值——晚于淡出起点 268ms，
更晚于应用根色落地拍（App 派生 effect 首派在首帧渲染、远在 data 门之前）。
应用侧 apply_root_bg 从不写 theme-color（前线已登记的缺口），外壳 restChrome
以写死字面量（#DAE3F0/#000000）在退出末拍独占 theme-color + html/body 内联
的最后一笔，与应用令牌形成第二值源。设备侧再叠一层：宿主带对取样变更的
重绘是惰性的（2026-11-23 真机定案：带区锁存陈旧采样、靠内联写触发重绘），
页内末拍跳变被带区重采样/渐变过渡拉长到约 1 秒的用户可见残留。

## 二、结构收敛设计与落码（单一机制）

原则（用户口径）：开屏期与应用期、theme-color/html/body/垫层全部由同一机制、
同一令牌源驱动；退出衔接 = 应用根色落地的同一拍完成；外壳在应用接管前的
供值只能是该机制的预置。

**机制形态：值源单点在应用、分发单点在外壳。**

- **值源（应用，唯一）**：`apply_root_bg`（main.rs）仍是应用期根色的唯一计算
  者（页面状态纯函数、effective_bg/根令牌）。其落地尾新增
  `notify_chrome_claim()`：同拍调外壳 `window.__mnChrome.claim()`。全部调用点
  （App 派生 effect、open_memo/on_close/set_bg/scheme 先行写）都经
  apply_root_bg 一处接通，无第二接通点。
- **分发（外壳，唯一）**：index 管理器内 `__mnChrome` 为四面（theme-color /
  html / body / 边缘条）的唯一分发者。claim 不自持色值：带显式值（自定义
  背景）时直用应用刚写入 html 内联的同一串分发当前模 theme-color；无值
  （根色 None 案）时读 html 计算底分发。外壳内应用期根字面量只剩降级兜
  底一处（见下），§21 计数锁守（各 2 处、皆在兜底函数内）。
  **首跑竞态实证（真实应用 REAL 首跑）**：None 案首派时刻应用样式尚未
  落定，claim 即时读数锁死开屏预置（下边缘值），theme 与退出条色被双双
  带偏（convT=null、条收敛终值错位）——根治为 None 案在即时分发外加
  rAF 下一帧重分发：样式在应用首帧绘制前落定，rAF 读数即落定值；显式
  值案无级联、无此竞态。修复后 REAL 双模 convT 1224/1455ms（exitT
  2558/2661ms），四面在淡出前约 1.1–1.3s 已同值。
- **开屏期预置**：生成器 MN-ROOT-GEN 不变——双边 fixed 边缘条
  （.mn-splash-edge，12px 贴边全宽）各持本边衔接值（开屏艺术自身的边缘
  minimax 值）供 iOS 26+ 逐边取样；#mn-splash 不带 background 退出取样
  竞争；html/body 样式表持下边缘值作首涂前回落；theme 初值 = 上边缘值
  （标签页外消费方）。顶带取样面由此与渐变上边缘同值（台阶 47/19 → ≤
  衔接残差），现象 1 的页侧成因消除。
- **退出衔接（零定时差）**：claim 在应用首派即已发生（开屏在位期四面已同
  值，帧审计 convT ≪ exitT 为凭）；退出淡出同拍，边缘条 background-color
  由衔接值过渡到 claim 分发值（与 opacity 同 260ms）——带区取样随条色在
  淡出窗内抵达根色；卸载时取样源由条切换到 html/body，两侧同值、无末拍
  跳变。管理器新增 stage `takeover {claimed}` 留痕，Diag SPLASH 通道同增
  `phase takeover` 行（claimed=0/1 可审计本次走的哪条路）。
- **降级路径（确定性回落）**：未 claim（救援直达/管理器异常/应用未及首派）
  时 finishChrome 以根令牌字面量兜底四面；退出后配色翻转：已 claim 走
  refresh 重分发（读计算底），未 claim 已退出走 applyFallbackChrome 按新模
  重取兜底值（内联底不随模变、必须重跑——旧 restChrome 监听的原语义保留
  在兜底支内）。restChrome 整套退役、代码零残留（§51 负锁）。
- **原生对表**：原生根色由根页单源 + exited 后窗口底换根页底色的模型与本
  设计同构（值源单点、交接同拍）；Web 侧此前的分叉（外壳自带一套根字面
  量）即本次收敛掉的第二机制。

**范围变化（明示）**：本线动 Rust 应用侧（main.rs claim 接通、diag.rs
takeover 相位）+ index 管理器，部署走 Web **完整构建流程**（新生产戳），
非 index-only。

### 断言升级（帧序列）

- **F-F 四面同拍收敛**（帧探针，rAF 逐帧）：首次收敛 convT ≤ exit、收敛后
  不散开、淡出窗条色沿「衔接↔根」线段、end 后条已除。stub 模式六场全绿
  （convT 62–648ms vs exitT 1597–2762ms）；REAL 模式真实应用同审计。
- **F-G 带区单色**：在位帧同端采样点（条区两行 × 三列）两两色差 ≤2。
- **负对照**：旧 index（c5186325，stub 模式）F-F 全场红（convT≈endT、晚
  exit ≈300ms、stripFadeN=0）、F-G 红（Chromium 58–64/64 帧违规）；
  现行生产构建（REAL 模式）F-F 双模红（convT 2976/2826 ≈ endT）。
- verify §21/§51：边缘条值锁、#mn-splash 无 background 锁、外壳根字面量
  计数锁（兜底 2 处）、restChrome 代码形态零残留锁、main.rs claim 接通锁、
  diag takeover 相位锁；生成器 --check 双段逐字节。
- replica 探针：S12a–e 语义保留（未 claim 降级面）、S12f 新增 claim 路径
  （在位期 theme/html/body 已 = 根值、条仍持衔接值、退出后条除四面同值）。

### 数据四维交代

- 实时性：收敛拍 = 应用根色落地拍（claim 同步直调、无定时器/轮询介入），
  帧审计 convT 先于淡出为凭。
- 准确性：应用期四面同读一个落地结果（html 计算底），无第二字面量值源
  （兜底字面量仅未 claim 时启用且与令牌同值、计数锁守）。
- 完整性：退役面（restChrome/旧合并选择器/旧垫层字面量）grep 与断言双零
  残留；边缘条退出必除（S12d/F-F stripsAfterEnd 双锁）。
- 可靠性：降级路径确定性兜底（救援/异常/未及首派三路同归 finishChrome）；
  Diag 有账——APP root bg/ROOTSET/VARMUT 既有行 + SPLASH takeover
  claimed 标记，任一帧的四面取值与路径可回溯。

## 三、部署与线上核验

- 构建：本机兜底位（tree 同步需整仓 bundle、本线体量不适用小文件通道，
  按机位口径本机构建）`RUSTUP_TOOLCHAIN=1.99.0 MOMENT_SQLITE=1 build.sh`，
  新生产戳 **26181247df**（AF 26e15d1ba3、wasm 4,244,854 B ≤ §8 预算
  4,261,111 B）；verify_rustweb 对自有 dist 全绿。
- 归档 releases/26181247df（archive_release.py）；staging 注入线上现行
  __APP_CONFIG__（shell 内提取、不落盘留存，用后 shred）；deploy_api 部署
  canopies-moment，deployment **d27a310d**（6 件上传、22 件已在）。
- verify_live：部署域即时 LIVE == ARCHIVE；主域约 2 分钟内先报 wasm 不
  符——实为 Pages 别名资产传播窗（新指纹路径暂回落 SPA index、md5 恰为
  旧 index 值），其后复核 LIVE == ARCHIVE（sw VERSION 与 wasm md5 双同）。
- 线上终验（对线上实下载字节）：REAL 模式双模 F-F 绿（convT 1539/1432ms
  ≤ exitT 2502/2618ms、takeover claimed=1、violAfter=0、条收敛合段、
  end 后条已除）；SW 更新探针 ALL PASS（旧 SW 用户面迁移无碍）。
- **真机终判格（留用户）**：冷启双模目检——顶带应与渐变上边缘无缝（取样
  面 = 上边缘条）、进首页后上下无开屏色残留（收敛拍已提前到应用根色落
  地拍 + 条色淡出窗内过渡，页侧残留窗 = 0；宿主带重采样若仍有系统级渐
  变过渡，以截图边带像素回读为准再判）。

### 附：帧级排查账（第一阶段，动画四嫌疑与陈旧外壳）

- 逐帧条带采样（新探针 tests/probe_splash_frames.mjs 第 4 跑 FRAMES ALL
  PASS）：7 场景（WebKit 视频抽帧深/浅/晚就绪、Chromium screencast 深/
  浅/安全区注入、WebKit 视口突变 852→744→852）全程边缘行 = 分带期望
  ±5、无平色带；淡出每帧落「期望↔根色」线段内；rAF 逐帧画布盒覆盖视
  口零坏帧（突变后同帧重覆盖）。
- 动画四嫌疑全证伪：① 呼吸 transform 只作用 logo/标语内层 `<g>`，背景
  rect 不在组内；② 淡出整层均匀混合、下层不从边缘先透；③ 前景位移在
  手机宽高比（≤0.62）下不施加；④ vv/resize 监听即时消费、画布几何为
  纯 CSS lvh 不依赖 JS 收敛。
- 陈旧外壳排除：sw.js 导航网络优先 + 生产 `/`、`/sw.js` 响应头
  `Cache-Control: public, max-age=0, must-revalidate`（2026-12-02 实测）；
  功能测试（预置同戳旧 SW、服务端换新 index、sw.js 字节不变）重载/新
  页签/断网回落全跑新版——用户在线必拿现行 index。
- 底带绘制源旧判据（垫层 #141416 vs theme #272729）在 iOS 26+ 模型下
  作废：theme-color 不参与标签页带色，底带取样源 = 贴边 fixed 元素
  （旧时 #mn-splash background、新形态下边缘条），与垫层同值仅因同源
  派生——本线以逐边取样模型结案。
