# 组版报告 0.9.89（build 116）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版。基线 = main `5c0eca07`（0.9.88 尖），worktree
Moment-release-0989 / 分支 release/0.9.89。仅原生合流两线：
图片块闪骨架会话驻留层根治、首页滚动三乘积项根治 + 帧量
测。**Web 不在本版**——生产戳保持 `31d34a597a`，无 Web
构建/部署动作。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/img-skeleton-audit | 图片块进笔记闪骨架全面排查根治（0.9.87 真机复报；用户 19:45 明令全面排查根治、不要来回返工）：全链定罪 proven（真机 Diag + 源码双证）——主因 D1 驻留容量：块图共享解码缓存 NSCache 上限 96MB、2048 桶单图 7.7–12.6MB，整池仅驻留约 8–12 张，图篇整集 12–16 fid ≈ 150–200MB 物理装不下（真机逐出计数四分钟 32→160、prefetch 按文档序预热反逐出首屏图、两篇交替互冲）；次因 D2 首帧凭据单一：同步直达只认内存命中、磁盘命中也必走异步（实测 ~70ms ≈ 4–8 帧成排同闪），且行挂载与 prefetch 不共享在途磁盘读；D3 任一未命中无条件首帧占位、画廊瓦惰性物化同病。背景图竞争放大器证伪（两复现篇皆无背景图）。回归二分诚实账：0.9.76 后三笔图管线改动全只动背景面、**无引入提交**——本症是 0.9.69 已登记留账缺口（工作集 > 缓存）在图篇规模的显形，前两轮只压冷路成本、从未动「首帧只认内存命中」决策点。根治 = MediaDecode 会话驻留层：EditorModel init 在 prefetch 前 pin 本篇 fid 全集、deinit 注销（属主引用计数），三解析汇合点回填强持（pinCostLimit 256MB 按真机图篇分布定容、超限记账），两层探针（驻留先行、cachedImage 降薄包装），面加载对未收口兴趣键 pinWait 挂等共用预热解析，`IMG present via=<pin\|cache\|disk\|raw\|url\|svg>` 逐面判读行永久在位；真实路径防回归 = 场景 `image_bigset_pin_direct`（EDT-67，151MB 夹具整集溢出 96MB：温相探针 12/12 为旧机制物理不可能、重进 via∈{pin,cache}、逐出后 disk 全集回填） | [178] SK178（python 本体 22 项机制锁，组版顺延改判见 §二）；SF84/IX83-1 探针字面随单点迁 probeImage 改判（线内已注组头） |
| 2 | fix/home-scroll-perf | 首页滚动顿感全面排查 + 规模化调优（用户 19:47 明令同规格、19:50 纠偏「不要用采样当根因」、19:51 规模扩围、19:54 原生 ≥ Web 立标）：量测先行——新文件 MomentHomePerf.swift：ScrollFrameMeter（CADisplayLink 逐帧关账、会话行 + >25ms 长帧逐帧桶构成）+ 六桶归因（publish/rows/card/sbEval/sbSample/imgMain）+ 驻留量测，长期留存。定罪三乘积项 proven（机制/复杂度，源码实证）并消解：① 每帧 × 全 body——`nav.scrollOffset`（@Published）使 ListView body 逐帧重演全行派生 → 拆独立对象 HomeScrollOffset + 页眉抽子视图 HomeFloatingHeader（新文件 MomentHomeHeader.swift），ListView 退出滚动关键路径；② 每行 × 全库——liveMemo 线性扫 → MemoIndexStore 按 memosVersion 懒重建 O(1) 字典；③ 每卡 × 每次渲染重算——封面全树探针/stripMarkdown 全链/tags 字符扫/DateFormatter 新建 → HomeCardDerivations 有界缓存（帽 600、输出逐值不变）。三项皆行为等价、零呈现值变更。状态栏带采样**未定罪**：仅作 sbEval/sbSample 量测桶、判定/时机/节流逐字未动（SP179-8 锁），根因级如实标 unknown、占比待装机首跑当窗构成（19:50 纠偏落实）；玻璃合成成本归帧残差 unknown、无证据未动。规模景 `home_scroll_perf`（桥第 18 景，13/100/1000 三档：parse/首帧/定距定速滚动帧账/搜索两针/开篇/驻留五项量测）；帧时占比数值标 inferred 待首跑回填，不以静态验证冒充帧指标 | [179] SP179-1..8（组版顺延改判见 §二）；B27-2 桥注册表改判 17→18 景；构建接线 62→64 全册改判（线内） |

各线全账见各自报告：fix_img_skeleton_audit.md、
fix_home_scroll_perf.md（滚动线报告与 Web 对照探针
tests/probe_scroll_perf.mjs 由组版线代为落笔入该分支
e3f0dee0，内容与线报告逐项对账）。

**不含分账**：首页封面 vs Web 的 P2 缺陷根治（见 §三
④——本版未冒充达标）；滚动帧占比与 Web 对照实数回填
（见 §三 ②/④）；架构债 D1–D5（搜索未命中线性扫
O(全库文本)/击键须用户裁、归组全量重装、冷启全量
parse 等，登记于 fix_home_scroll_perf.md）。

## 二、合流对账（逐项实测）

- **合流序**：`70a314ae` 合流 1 = fix/img-skeleton-audit
  （基线 6d87de28；冲突二文件——MomentBridgeUITest.swift
  三处增量拼接：.math/.mediaBig 夹具 case 并存、big* 图
  源块与 HEAD 版 solidPNG 注释拼接、夹具 nodes 两 case
  并存；verify_ios.sh 尾段拼接：SK 组整段移至 LA177
  后）；`caaa4a00` 合流 2 = fix/home-scroll-perf（基线
  6d87de28；仅 verify_ios.sh 冲突——B27-2 ok 文案两版
  相撞 + 尾段 SP 组同锚点尾插，源码面 MomentHome/
  MomentMediaDecode/MomentBridgeScenarios 自动合并）；
  `2d83e4c0` 组版对账笔（见下）。
- **组号顺延**：两线同自编 [175]。按合流序定号：SK
  顺延 **[178] SK178**、SP 顺延 **[179] SP179**；组头
  普查与 main 逐集 diff = 恰增 {178, 179}、零删零改；
  尾汇总行续至 [179]（中段 [116]/阶段门等历史汇总行
  原样不动）。改判仅及组号、锁名前缀与段头沿革注，
  判据串/锁值一字不动。
- **对账笔四处改判**（三方合流后以实注册表/实代码为
  真值源复核，判据本体不变）：① B25-11 want 集补
  `image_bigset_pin_direct`（自动合并曾取 main 侧 26
  名集；UITest 实册 27 景、计数文 26→27）；② [83]/
  [84] 两段取骨架线版（IX83-1/SF84 探针字面随单点迁
  probeImage——自动合并曾取旧侧字面致两锁红、本笔整
  段复正、与合并后 Swift 代码逐字对齐）；③ SH172-1
  派生计数 2→3：性能景 perfSeed 原自铸 runId 派生字
  面（第二铸造点、与 SH172-1「字面恰一」相撞）并入
  共用单点 `scenarioFidMint()`（源码根治、非改锁迁
  就：perfSeed 的 fid 仅其函数内建节点使用、收尾经
  定删漏斗 + 引用扫描回收，runId 派生非跨步身份前
  提，行为等价）；④ B27-2 桥注册表计数 17→18（合流
  笔内改判：实册 18 个 BridgeScenarioDescriptor、
  名单含 bg_apply_instant 与 home_scroll_perf 两新景）。
- **场景普查对账**：桥注册表实数 18 景（B27-2 锁已
  改判、名单逐名在位）；UITest catalog 实数 27 景
  （B25-11 合并后全量复跑：catalog!=want 归零、enum
  定义集 == 引用集、每景步 ≥1 + 断言 ≥1）。
- **判数对账（实测）**：本机预检（临时副本摘中段阶
  段汇总门一行、仓库文件未动）全量实跑 **1022 判 =
  1016 ✓ + 6 ✗**，6 红全为无构建产物类环境红（ipa/
  Assets.car/开屏 ×2/语言包/SG49-4，与 0.9.88 基线
  同集）；较 0.9.88 本机全量 1013 判恰 +9 = SK178
  组 1（其 python 本体 22 项内部锁全 OK）+ SP179 组
  8。棘轮 CNT=405/FLOOR=35/PRES=1407 逐值不变；五语
  516 键未动。
- **tree 全量冒烟 / ipa / 推送**：见收口附注（待补记）。

## 三、装机判读格（0.9.89 首跑）

- **① 图片驻留（本版主判）**：桥跑 `image_bigset_
  pin_direct` 三相全绿（温相 12/12、重进 via∈
  {pin,cache}、逐出后 disk 全集 + 回填 12/12）；真
  机开 12+ 图篇读 `IMG pin` 会话行与逐面 `IMG
  present`：在席面 via 只许 pin/cache（或挂等 pin），
  无 disk/raw；两篇大图交替数轮后在席面 present 仍
  不落 disk/raw（evict 计数可涨、属共享池自管）；
  目检首屏与滚动画廊瓦零骨架帧。
- **② 滚动帧账（本版主判）**：桥跑 `home_scroll_
  perf` 三档（13/100/1000）取帧账（frames/gt16/
  gt33/max/p95 + 六桶总账 + footprint 三段）；真手
  指滚动后回读 SCROLLPERF 会话行与长帧构成——
  sbEval/sbSample 占比判读在此一锤：占比显著才另
  立 cure 批（方向 = 消除代价来源或移出关键路径、
  保带下实景变色效果），不显著即销账 unknown；三
  档数值回填 fix_home_scroll_perf.md §6 预算表。
- **③ 0.9.88 结转格（未跑者顺延标注、不冒充已
  验）**：桥首跑 `bg_apply_instant`（trig=change 在
  位、窗口内 trig=initial 零）；桥首跑 `math_
  render_roundtrip`（对照步先判半区：非聚焦行内渲
  染与否 + 块级对照；Done 路三行序 done ≤ leave ≤
  branch preview、q=ready；回车路 try=1）——公式功
  能断点半区以此定罪；实况起止行 + 划掉收敛
  `reason=system` 回读；BGBAND 三态/键盘两态
  covered、BGFILL fy 自洽、极端图 BGSEAM ok=1；
  GC 场景 12 步复跑；recycle_bin_roundtrip 结果补
  取（0.9.87 会话 runId `2523cf68-5867`，结果存设
  备端）。
- **④ 后续回填/待派**：首页封面 P2 独立批（封面专
  用小桶解码——动清晰度口径，基于本版 main 派）；
  Web 对照两档（tests/probe_scroll_perf.mjs 于
  Simular Box 构建 dist 后跑 100/1000 档，与原生三
  档同表回填；原生任一格低于 Web 即缺陷定级）。

## 四、bump 与产物

- bump：build-app2.sh 两字面 0.9.88→0.9.89 /
  115→116；设置页关于行 `Text("0.9.89")`（三面普查
  恒等由 verify 版本一致锁守）。
- ipa / tree 冒烟 / 推送账：见收口附注。

## 收口附注（2026-11-30）

- **tree 冒烟 ALL GREEN**：tree 克隆 worktree reset 至组版
  尖 `3cca9633` 实跑 smoke_ios.sh 全量：cargo test
  --workspace **312 passed / 0 failed**（22 suites，tree 复跑
  实测求和核实）；verify_ios **1026 ✓ / 0 ✗**，组 **[65]–[179]
  ALL PASS**——[178] SK178、[179] SP179 在全量类型检构建下
  全绿；判数与组版对账预期逐值一致（0.9.88 tree 1017 + SK/SP
  增量 9 = 1026）。首跑曾抓出骨架线类型误名一处（见组版修复
  笔 `3cca9633`），正名后复跑全绿。
- **ipa**：13,100,789 B，md5
  `0868285feb82c72b0a6bc0f19c76d63f`，无 PlugIns；包内实读
  0.9.89 / build 116 / com.canopies.moment /
  MinimumOSVersion 17.0。已落
  `~/workspace/your_files/Moment-0.9.89.ipa`（分片拉取后与
  tree 原件 md5 双向一致）。
- **合流与推送**：合流笔 `3d0fc726` 入 main；本附注笔后随
  main 推送、ls-remote 核一致（推送实绩由组版线回报主线
  为准）。
