# 0.9.95 发布报告（build 122）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（单线合流：0.9.94 装机三格裁定，全量法侧、产品全无罪）

基线 main 95370fa2（0.9.94）。组号 [65]–[195]（[195] 新立）；场景名集 30 不变。

| 线 | 内容 | 组 |
|---|---|---|
| fix/adjudicate-0994-cells @ 26200e99 | 0.9.94 装机三格裁定：bg 校准帧率配置面 / cover pin 并存量法 / scroll 步 7 前提与归因 | AJ [195] |

### 裁定线（fix_adjudicate_0994_cells.md）

- **格一 bg 校准节拍 = 采样器/应用帧率配置面定罪（量法侧修，产品未判）**：
  真机实测节拍中位 16.7ms（60Hz）非设计前提 120Hz。源码构造 proven：
  `BgFlashSampler.start()` 建 CADisplayLink 时未设
  `preferredFrameRateRange`，且全仓无 `CADisableMinimumFrameDurationOnPhone`
  声明键——iPhone 拿 120Hz 须「申请 + 声明」两者，旧形皆缺、系统钳
  60Hz；低电量压帧已由用户确认排除。检出面本身 proven（合成单 tick
  缺口被抓 pale=1 恰一份）。修复：采样器单点申请 (80,120,120)；
  build 脚本生成 Info.plist 加高刷声明键恰一处（生产 DisplayLink 均
  未申请帧率范围、cadence 逐值不变——行为等价论证见线报告）；校准
  分判为 `sampler_detects_gap`（检出面硬门）与 `sampler_rate_premise`
  （前提面，实际值带 premise_met/premise_unmet 前缀）两断言——前提
  未满足照红停跑但红在前提断言上，与产品面严格分开。旧揉合名
  `sampler_calibration` 退役零残留。
- **格二 cover "pin" = 量法 proven、产品无罪**：`probeImage` 对任何
  lane 都先查会话 pin 层、命中即回 `.pin` 遮蔽池读；pin 键与封面
  探针键同 fid 同桶值 → 同串，步 3 编辑器在席时 pin 必然 engage；
  而封面池条目自步 1 prime 后无写压、按构造存续——真实状态 =
  pin ∧ cover 并存，红纯由探针优先级词表产生。修复（产品零改）：
  新增 `probePoolImage` 池直读（不经 pin 层），场景 coverProbe 改经
  此路，pin 以 ` +pin` 后缀另报并存态；断言通过条件仍是池驻留 ==
  cover。池直读若 miss 则翻案为产品侧的复判格已留（§三格二）。
- **格三 scroll 步 7 = 量法 proven、产品增量机制真机逐值证成**：
  夹具首篇种子开局即 pinned（`i % 25 == 0`），旧「未置顶开局」心智
  模型任一档都不成立（count=0 档本步跳过、从未被验）；真机两掀实
  为先取消再置顶，facts/groups 每个数字被 D2 机制逐值解释（单篇
  事实粒度、只重建受影响组、未受影响组整组复用）。修复：基线锚
  归因（步窗锚改动作锚，治三段共用一步窗 + 绝对计数归因的时序
  偶合）+ 期望由掀后实测状态派生 + built<=2 复用不变量。步 8
  源码无规模假设、随本版场景复判（§三格三）。

## 二、组版与冒烟账

- 合流（release/0.9.95，基线 95370fa2）：adjudicate merge 4637f2f4
  （零冲突）→ bump e8c6d7b7（0.9.95/build 122）。**组版代码修复零笔**。
- tree 同步：bundle 基点 = tree 0994 克隆尖 36da789b；传输中一轮
  手工分片粘贴发生内容膨胀损坏（字节数与标记位移实证、解码前
  拦截，未入构建），改走 tree-sync 的 push_small.py 脚本通道
  （脚本自读文件分片 + 逐片字节对齐 + 解码 md5 双向核对）后一次
  通过——手工粘贴大串不再用作传输面。
- tree 冒烟（smoke_ios.sh 全量，克隆 Moment-release-0995 @ e8c6d7b7，
  macho-entitle 先核现行版 c2cf6bb7；rust/target 硬链接复用 0994
  产物）：
  - cargo **312 passed / 0 failed（22 suites）**（冒烟脚本 cargo 段
    经 tail 只留末 suite 行，总账以单独复跑计数为准。复跑首趟因
    /data 涨至 94% 触发 bomb 暂存测试 DiskFull 单红——环境伪影：
    按自决口径清 0992/0993 两旧克隆的 rust/target（可再生构建
    产物、源码与 git 历史未动）释 1.9G 后复跑全绿；冒烟本体
    cargo 段在空间充足时已先行通过）
  - verify **1090 ✓ / 0 ✗，组 [65]–[195] ALL PASS**——总账逐项
    闭合：1087 + AJ195 三锁 = 1090
  - 构建观察：check-macho 全签名面校验对 26MB 二进制约耗 7 分钟
    单核 CPU（纯 Python 逐页校验的既有成本，非本版回归）。
- 产物：Moment-0.9.95.ipa — 13,958,326 B（较 0.9.94 增 4,772 B），
  md5 `fbac784328247534362112c21d9db039`（分片拉取与 tree 原件双向
  一致）；包内实读 0.9.95 / build 122 / com.canopies.moment /
  MinimumOSVersion 17.0、无 PlugIns、mathjax-svg.js sha256
  `899e4d23…` 与仓内资产一致、**Info.plist 高刷声明键
  CADisableMinimumFrameDurationOnPhone = true 在位**（格一修复的
  产物面实证）。

## 三、装机判读序（0.9.95 装机后主线桥跑 + 用户目检）

1. **bg_transition_flash 双断言为门**：`sampler_detects_gap` 绿 +
   `sampler_rate_premise` 呈 premise_met（120Hz 兑现、节拍中位
   ≤10.5ms 量级）→ extend/fill 两形态 × 双向 × 多轮 pale=0；
   pop 窗 pale 分布兼判返回方向归因。若 rate 仍呈 premise_unmet：
   按 info 串 screenMaxFps 分判（=120 而节拍未达 → 申请未被兑现
   另行归因；=60 → 环境面），不作产品判读。加用户目检格：真实库
   横图笔记开/关各 10 次无闪白，BGAPPLY/BGFILL 对读。
2. **cover 步 3–5**：步 3 cover_survives_churn 绿且实际值呈
   `cover +pin`（并存实证；池直读 miss 则格二翻案、转产品侧追
   池逐出）；步 4/5 cover_return_present / tone / via=cover 全绿。
3. **scroll 真量测复判**：以 {"params":{"count":100}} 跑步 7
   （基线锚归因 + 掀后派生期望）与步 8（storage 真值等价），
   附读差集量测（stagedFirst/FinalDiffIds 与 mirrorDivergence
   count/ids——镜像分叉是否再现、按 id 留证）。
4. **公式探针抽验**：math_capture_probe 一格防误伤（via=jsc、
   WebView 0）。
