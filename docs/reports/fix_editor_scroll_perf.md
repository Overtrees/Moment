# Web 编辑页滚动性能归因与修复（体检线4，2026-12-11）

> 状态：证据 · 修复报告。分支 `fix/editor-scroll-perf`
> 结论状态：现行
> （独立 worktree，未合 main；线 K 已 cherry-pick 并入）。
依据：`editor_full_audit_20261211` 中级异常「Web 200 段混排
滚动 p95 83–133ms，逐面 backdrop-filter 主成本（headless
口径）」+ 分面3 `audit_editor_web_20261211`（其
`probe_scroll_perf` 为首页探针且自坏 `crc32 is not defined`，
编辑页滚动帧率未验）。用户裁定（12:54）：保视觉前提下保
帧率，先量测归因再选最优方案落地，报告注明取舍依据与
前后帧率。

## 量测方法

新探针 `tests/probe_editor_scroll_perf.mjs`（自服务 dist，
393×852 headless Chromium 软件栅格）：导入 200/100 段混排
（普通/标题/引用/代码/callout/表格/待办/列表/行内混排/
公式 10 类循环）+ 200 段纯文本对照篇，定距 6000px 定速
1500px/s 下+上滚动，rAF 帧间隔分布；注入 CSS 分面开关
对照。200 段混排面普查：80 个 backdrop-filter 面
（blk-quote 20 / pre 20 / callout-icon 20 / math-block 20）
+ chrome 4（fab×2/头像/标题胶囊），正文阴影 0。

口径警告：量测时本机负载 10–21（4 核，他线构建争用），
基线 p95 同轮漂移 317→883ms，绝对值不可比登记值
83–133ms；归因只认同轮相对差，产品前后对比以交错复跑
中位数为准（见下）。headless 软件栅格绝对值不冒充真机
Safari，真机帧率仍待终判。

## 归因账（同轮相对，p95 中位数 ms）

| 变体 | p95 | 判读 |
|---|---:|---|
| 基线（首测） | 317 | — |
| 关全部滤镜 | 250 | |
| 只关正文面滤镜 | 217 | 面滤镜 ≈ 全部滤镜成本 |
| 只关 chrome 滤镜 | 383 | chrome 非主成本（4 面） |
| 关阴影 | 417 | 正文阴影普查 0，无收益 |
| blur 24→12 | 283 | 半径减半收益小 |
| blur 24→6 | 367 | 半径非主项（噪声内） |
| 只 saturate（无 blur） | 250 | |
| 只 blur（无 saturate） | 500 | blur 本体贵 |
| contain: layout paint（块） | 400 | 无收益 |
| content-visibility: auto（块） | 367 | 无收益（且伤锚定/查找） |
| will-change: transform（面） | 283 | 微益、层内存代价 |
| translateZ(0)（面） | 733 | 灾难：逐面合成层爆炸 |
| 面 visibility:hidden | 217 | 与关面滤镜同值：面内容绘制≈0，成本全在滤镜 |
| 正文 visibility:hidden | 267 | 地板仍高：非绘制成本在场 |
| 100 段基线 / 关面滤镜 | 750 / 283 | 面数减半仍差、关滤镜大降（轮次负载差，方向性） |
| 200 段纯文本基线 / 关全部滤镜 | 383 / 300 | 无面也慢：第二主成本 |

第二主成本（代码定因）：滚动信号逐帧全组件重渲染。
编辑页 `use_scroll_watch` 逐滚动事件 `ed_scroll.set(y)`，
唯一渲染消费是 `scrolled = y > 30` 布尔（标题坞两态），
但信号订阅在 Editor 组件体——每帧 200 段 VDOM 构造+diff。
首页同型：`scroll_y` 唯一消费是标题收缩进度
`(y/30).clamp(0,1)`，30px 后饱和仍逐帧 set、App 全渲染。

## 取舍与最优方案（已落地）

候选评估：
- 降 blur 半径/去 saturate：降视觉规格且量测收益小/无，弃。
- contain/content-visibility/will-change/translateZ：
  量测无收益或灾难，弃。
- 离屏面降载（滚动期摘滤镜）：静止/滚动两态色差闪烁、
  需滚动状态机，视觉不等价，弃。
- **内容面等价实色化（取）**：内容面恒在流内、背板恒为
  均匀根色（`--mn-root-bg`/`--primary-bg` 纯色，无图像/
  渐变层）——blur 对均匀色恒等、仅 saturate 改色。面色
  = α·F + (1−α)·clamp(saturate_s(根色))，saturate 矩阵
  系数展开、CSS 相对色语法对根色求值，静止像素与玻璃版
  逐值相等（探针像素锁浅/深/饱和根色 Δ≤1/255）。覆盖
  编辑 MD 面/卡面、首页列表卡、面板卡（同令牌
  `--glass-content-*`）；公式面（α.45）/嵌套引用同式。
  浮层与控件玻璃背板为滚动内容、保留真滤镜；拾起面背板
  为下方内容、走 `-live` 真玻璃令牌保留半透模糊。
  不支持相对色语法的旧浏览器（Safari <16.4）不进该段、
  维持半透玻璃版，视觉不变仅无优化。
  已知瞬态差：左滑露出按钮时卡面不再透出按钮色晕
  （静止态逐值相等）；页面过渡动画期面下内容不再被
  模糊透出。均为运动瞬态、非静止规格。
- **滚动信号翻转/钳制门（取）**：`ed_scroll` 仅 >30 翻转
  时 set（scrolled 行为逐值等价，关菜单/斜杠跟随仍逐条
  执行）；首页 `scroll_y` 只存钳制值 0–30、仅变化时 set
  （进度逐值等价，恢复位直读 window 不经信号）。

callout 图标 chip（24px，控件玻璃）保留真滤镜：面积小、
背板为 callout 染色面（五色），等价式需逐色复合，量测
面滤镜关断后地板由重渲染主导，先不动、留作后续档。

## 前后帧率

同探针同夹具、旧 dist（8744da10ef）与新 dist
（c2612a2731）交错复跑两轮（负载 4–8/4 核）：

| | p50 | p95 | 帧数/遍 |
|---|---:|---:|---:|
| 旧 | 66.7–100ms | 100–183ms | 85–151 |
| 新 | 16.7ms | 66.7ms | 259–269 |

中位帧达 60fps 档、p95 约降 1/3–2/3。残余 p95 66.7ms
地板：新版再关 callout 图标/chrome 全部滤镜 p95 不变
（gt50 帧减少），余为正文栅格+软件合成+机位争用；
真机 Safari GPU 合成口径不同，终判待真机长文滚动。

构建注记：本机多线同 target 争用致 build.sh 两度超时/
CSS 陈旧（copied target 的 build-script 烘焙旧
CARGO_MANIFEST_DIR），终以独立 target 清 moment-web
工件重编 + 手工组装 dist（storage-worker 沿用基线产物、
sw/_headers/preload 按 build.sh 后段补齐）验证；
verify_rustweb 全过（235✓，含 §8 预算续更 +2,828B
归因、§24 改判）。合流构建须以 CI/干净树实测为准。

## 断言与门禁

- `probe_editor_scroll_perf` 产品档（PERF_PRODUCT=1）：
  内容面 computed 滤镜 none + 面色不透明、chrome 胶囊
  保留滤镜、scrolled 翻转行为、像素等价四组
  （浅默认/浅饱和 clamp/深默认/深彩根 Δ≤1）。
  登记 l1_manifest L3/ondemand/live=false。
- `probe_scroll_perf` 自坏修复：补 `crc32` 导入（一行）。
- verify_rustweb §24 玻璃单点锁改判：级联尾加相对色段
  与滤镜 none，血统注记在位。
- 负对照：像素断言对旧玻璃面采样（同页并排），公式错
  即红；面滤镜断言在旧 dist 上必红（80 面在场）。
