# 0.9.96 发布报告（build 123）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（单线合流：0.9.95 装机两格裁定，全量法侧、产品零改动）

基线 main a1a41963（0.9.95）。组号 [65]–[196]（[196] 新立）；场景名集 30 不变。

| 线 | 内容 | 组 |
|---|---|---|
| fix/adjudicate-0995-cells @ 710e62a2 | 0.9.95 装机两格裁定：cover 步 5 via 判读改 Diag load 账 / scroll 步 9 落定判据改普通开篇证据对 | AJ [196] |

### 裁定线（fix_adjudicate_0995_cells.md）

- **格一 cover 步 5 via=disk = 量法定罪 proven、产品无罪**：
  场景旧前提「注册条目消失 = 回首页必经新一轮 load」被 Diag 全
  时间线证伪——条目注销后重注册，其 `@StateObject` 加载器跨视图
  注销/重实现存活、未发生任何新 load，步 5 读到的 hasImage/tone/
  via 恰为步 1 首载三值，via=disk 是**首载陈值**而非回程 load 的
  路径。派单的键错位假设（fid/faceMaxPixel/lane）逐项对读皆同源，
  且被同 run 步 1/3/5 池直读三度命中 cover + run 后新鲜面首载即
  via=cover sync=1 推翻——封面池同步直达的机制 claim 在真实新
  load 上成立。修复（场景侧）：断言改「关篇锚后确有新 load 才判
  via」，两分支 actual 如实分记（AJ196-1）。
- **格二 scroll 步 9 editor_settled 超时 = 判据构造不可达
  proven、非开篇慢**：旧判据等的 CREATE settle 行是单槽只存最近
  新建痕，种子 100 篇后开第 50 篇构造上永等不到；开篇本身实测
  ≲0.7s（同日 TRANSITION 全集旁证），与慢无关。修复（场景侧）：
  落定判据改普通开篇证据对（TRANSITION kind=open + 在席），并
  新增 openMs 量测在位供装机回填（AJ196-2）。

## 二、组版与冒烟账

- 合流（release/0.9.96，基线 a1a41963）：adjudicate merge
  91005358（零冲突）→ bump c2c57493（0.9.96/build 123）。
  **组版代码修复零笔**。
- tree 同步：bundle 基点 = tree 0995 克隆尖 e8c6d7b7；走
  tree-sync push_small.py 脚本通道一次通过（16,472 B，md5
  `9b2a75de…` 双向一致）；cp -al 克隆 Moment-release-0996 硬链接
  复用 0995 的 rust/target，fetch/checkout 后 HEAD = c2c57493。
  macho-entitle 先核现行版 c2cf6bb7。
- tree 冒烟（smoke_ios.sh 全量，克隆 Moment-release-0996）：
  - verify **1092 ✓ / 0 ✗，组 [65]–[196] ALL PASS**——总账逐项
    闭合：1090 + AJ196 两锁 = 1092。
  - cargo **312 passed / 0 failed（22 suites）**（冒烟脚本 cargo
    段经 tail 只留末 suite 行，总账以单独复跑计数为准。复跑账：
    首趟漏 `--workspace` 只得 188/19 suites 且撞 /data 94% 触发
    bomb 暂存测试 DiskFull 单红——定性环境伪影：bomb 测试暂存区
    `target/test-storage-bomb` 历轮 run 残留积压 3.3G、余量仅
    1.1G 不够其 ≥1GiB 展开。清理列账：删该暂存区残留（实释
    3.3G）+ 0994/0995 两已收官克隆的 rust/target 链接面（共享
    inode 由 0996 持有、实测未释）+ 旧传输残留 moment-0993.b64 /
    moment-0992.bundle；源码克隆、git 历史、用户数据、钥匙串、
    工具链未动。/data 回 78%（余 4.5G）后按 smoke 原口径
    `cargo test --workspace` 复跑 312 全绿、bomb 测试转 ok；
    冒烟本体在空间充足时已先行通过。）
- 产物：Moment-0.9.96.ipa — 13,958,753 B（较 0.9.95 增 427 B），
  md5 `47409ce5a9c7c7f2273a7f5b5c78aede`（32 分片拉取与 tree 原件
  双向一致）；包内实读 0.9.96 / build 123 / com.canopies.moment /
  MinimumOSVersion 17.0、无 PlugIns、mathjax-svg.js sha256
  `899e4d23…` 与仓内资产一致、高刷声明键
  CADisableMinimumFrameDurationOnPhone = true 在位。

## 三、装机判读序（0.9.96 装机后主线桥跑）

1. **cover_bucket_direct 五步全程**：步 5 cover_return_via 两分支
   任一如实落——(a) 面经新 load：actual 记「via=cover (return
   load)」；(b) 加载器存活：actual 记「no return load…first-load
   value」——任一分支 + 步 1/3/5 池直读 cover 皆绿即格一关闭；
   若新 load 分支落 via=disk/raw 则翻案（回程 load 真走磁盘/原图
   = 产品罪），按裁定线报告证据链回查。步 3「cover +pin」并存
   维持绿为旁证。
2. **home_scroll_perf 全程**：以嵌套 `{"params":{"count":100}}`
   跑全程含步 9——editor_settled 绿 + **openMs 落值回填裁定线
   报告**（预期 ≲1s 量级；若显著大于 TRANSITION anim 口径或仍
   超时，先看 actual 分级 seat only / transition only / timeout
   三分定责）；步 7/8（基线锚归因、staged 等价）与差集量测
   （stagedFirst/FinalDiffIds、mirrorDivergence）不退。
3. **bg_transition_flash 抽验一轮**：双断言
   （sampler_detects_gap + sampler_rate_premise premise_met）+
   extend/fill 两形态 × 双向 pale=0。闪白案已销案（0.9.95 场景
   全绿 + 用户目检判绿），本项为防回潮抽验。
4. **公式探针抽验**：math_capture_probe 一格防误伤（via=jsc、
   WebView 0）。
