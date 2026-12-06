# 开屏动效根治（fix_web_splash_anim_root，2026-12-02）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

用户真机复发实报（14:29）：节奏优化版（生产 d87db212e1）开屏
「还是看不出图标有动效」，令全面排查根治、不要打补丁。

## 0. 认账：上一线量法口径推翻

节奏线以 Chromium 探针量得 logo 峰值宽比 1.0351 就报「背板与
应用两相位呼吸均在播 proven」——违反设备匹配验证红线：
Chromium 绿不构成 Safari/WebKit 证据。本线推翻该口径，全部
判据重建于 WebKit 口径（Playwright WebKit 27.2 / WPE，下文
P1–P4）+ 源码级事实。Chromium 数据此后只作回归对照。

## 1. 排查分级账

### proven（WebKit 实测 + 源码）

- **动画机制本体无罪**：最小页（真背板片段）在 WebKit 空闲
  采样 70 帧，logo 组宽 93.33→96.58 平滑爬满 1.035 峰值
  （P1）；真 dist 背板空闲 66 帧 90.39→93.55 完整平滑（P2）。
  CSS transform 动画作用于多层嵌套 + clip-path 的 SVG `<g>`
  在 WebKit 下能合成、参数无罪。
- **幅度参数无罪**：呼吸参数与原生 NativeSplashMotion 逐值
  恒等（feat_web_splash_replica 对账：峰值 1.035、46% 点、
  500+1000ms、cubic-bezier(0.4,0,0.2,1)、标语 −23.004 用户
  单位）。本线不动任何幅度/时序参数。
- **断点 = 主线程帧饥饿 × `<g>` 动画的主线程帧驱动**：真背板
  + 窗口内注入 800ms 主线程忙堵（t=400 起，模拟 WASM 加载）
  后，上升段与峰值**零帧**——堵后首帧 t=1216 时 ct 已 1142、
  宽度 92.08 只剩下降尾（P3）。即：动画时间轴照常走满，但
  帧供给被长任务吞掉的区间不产生任何中间帧，用户所见 =
  静止 → 跳变 → 收缩，与实报「看不出有动效」严丝合缝。开屏
  窗口必然包含同量级长任务（4.3MB WASM 下载/解析/实例化、
  Dioxus 挂载、28KB SVG 首绘），故真机慢载下整段呼吸可被
  吞掉大半。模式 B 全程 Diag 亦证慢载相位：show t=1555、
  timeline t=1710、exit t=2697、pace dwell=2617——应用期位移
  接续后只剩动画尾段。
- **量测污染如实账**：WPE 的 page.screenshot 会冻结帧生产
  （模式 A 像素全静止是量法假象、已作废，只认 rAF 帧账）；
  headful GTK + X 截图路径与 iOS 合成不同（exp3），合成面
  本地判不了——见 inferred 与环境局限。

### inferred

- **HTML 层元素（`<svg>` 本体/div）的 CSS transform 动画在
  iOS Safari 走合成线程、主线程忙堵期仍呈现**：WebKit 架构
  通例（层化元素的 transform/opacity 动画由合成器驱动）；
  本应用退出淡出（#mn-splash 的 opacity transition）一直
  依赖此路且真机从未报淡出不可见。本地 WPE/GTK 环境无法
  复现或证伪该呈现面（rAF 与呈现同源、截图冻结），设备
  终判归用户真机。

### unknown

- 真机开屏窗口内长任务的精确分布（须 iPhone 内置浏览器
  采样：开屏期逐帧记 logo art 的 getAnimations()[0].
  currentTime / playState 与帧间隔）——子代理无 live-browser
  工具，未能执行；判读口径已备（见 §5），请主线安排或用户
  目检直接终判。

## 2. 根治：换承载，不打补丁

断点在承载层（`<g>` 动画主线程帧驱动），故把呼吸从 SVG
`<g>` 迁到 **`<svg>` 元素本体**（HTML 层元素、合成路径）：

- **结构**：SPLASH_SVG_HTML 由一件 svg 拆为上下叠放的两件
  ——`.mn-splash-art-logo`（defs + fg-logo 组）与
  `.mn-splash-art-tag`（fg-tag 组）；组内结构、居中平移对、
  fg wrap 数学逐字保留，只摘组上的 breath 类。背板与应用
  件仍逐字节同源（gen-index 生成 + --check 全等锁）。
- **动画**：logo scale 挂 art-logo（transform-origin 静态
  CSS 50%/43.56% = 参考画幅竖屏精确点：logo 中心
  (589.5,1113.5) 相对 slice 居中偏移 −164.5/2556）；标语
  纵移挂 art-tag，CSS 口径改 −0.9%（= 23.004/2556 参考画
  幅精确；元素变换的 % 基准是元素盒高、与旧用户单位口径
  在参考画幅逐值等价）。两件均 will-change: transform。
- **非参考画幅精修**（几何等价账）：slice 变换下 logo 中心
  CSS 坐标 = (vw/2, vh/2 + (1113.5−1278)·s)、标语纵移 =
  23.004·s（宽视口 fg 模式再叠组上 scale(k)：纵移 =
  23.004·f、中心 = 锚点 (0.5vw, 0.35vh)）——背板由锚点
  脚本 refine-lite 在首帧前一次精修、应用件由 fg 脚本
  applyFgMode 同式精修（动态关键帧 mnSplashBreathTagDyn，
  仅 dy 变化 >0.5px 时改写、防动画反复重启）。pacing 探针
  实测标语纵移 7.67px = 23.004·s（393×852）逐值命中。
- **接续面不变**：锚点 __mnSplashT0、位移 eval（选择器改
  指 art 两件）、timeline eval（改指 art-logo 的
  getAnimations/animationend）、1500ms 快路、退出门、淡出
  全部原样；新增 Diag `phase anim t/elapsed/delay` 记行
  （红线 8：位移接续决策点，真机凭此行读相位账）。

## 3. 锁与探针

- verify_rustweb §51 改判：背板/应用呼吸正锁改 art 规则
  串；新增**承载负锁**——`mn-splash-breath-logo/tag` 与旧
  用户单位关键帧 `@keyframes mnSplashBreathTag {` 在
  index/splash.rs/splash.css 三面零在位；gen-index
  --check 同步加组上呼吸类回潮负锁。负对照实证：向
  index 注入 breath 类后 §51 精确判红（「组上呼吸承载
  回潮」），还原后全绿。
- 新探针 tests/probe_splash_anim_webkit.mjs（WebKit 口径）：
  W1 结构锁（带动画的元素只许 svg 本体、SVG 内元素零
  动画——负对照：给 fg-logo 组注入动画后精确判红）、
  W2 空闲全程（峰值比 1.0350、上升段 21 个不同宽度、
  相位进度 p=(ct−delay)/1000 ≥0.9 整拍）、W3 忙堵帧账
  （数据非门：呈现面本地判不了、只记账）、W4 换件相位
  连续性（边界帧须近邻 ≤200ms 才设门，本轮边界帧间隔
  1047ms——记录器同被挂载长任务饿到，只记账）。
- Chromium 回归：probe_splash_replica（S10a 量法修正：
  art 本体带动画后锚盒量测须先冻结回静止帧、与 S9 同
  前提；S5 相位序过滤 anim 记行 + 独立断言其在位；S6/S9
  选择器改指 art）、probe_splash_pacing（ct 取 art、几何
  取 fg 组 rect——峰值比 1.0351、标语纵移 7.67px）、
  probe_splash_frames——三探针 ALL PASS；verify_rustweb
  214 节 ALL PASS。

## 4. 部署

- 归档戳 **c39f8129a6**（releases/c39f8129a6，wasm md5
  c39f8129a65c45eadcad0285ba63f379）；部署子域
  https://73f0540b.canopies-moment.pages.dev；主域 + 子域
  verify_live 双 LIVE == ARCHIVE；线上 index 与 staging
  逐字节一致（staging 注入 __APP_CONFIG__ 后 shred）。

## 5. 终判（归用户真机，不自结案）

请冷启生产页目检：① 图标与标语在开屏 0.5s 后同步呼吸
（放大约 3.5% + 标语上浮、约 1s 一拍）；② 单色底与节奏
（总驻留约 1.5s）不回退。若仍不可见，Diag 导出看 SPLASH
行：`phase anim` 的 elapsed/delay 与 show→timeline 间隔
可直接判读相位账；另可由主线安排 iPhone 内置浏览器逐帧
采样（口径见 §1 unknown）。本线证据边界：呈现合成面
（合成线程在真机忙堵期是否如期呈现）超出本地 WebKit
无头环境判读力，inferred 级——机制已按架构通例换到合成
路径承载，最终以真机目检为准。
