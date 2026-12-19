# [207] 装机判读红项根治：同 fid 换字节后已挂载面原地不收敛（fix_media_convergence_surface）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 分支 `fix/media-convergence-surface`，自 main `6a89c241`（0.9.98）分，单件组版乘 **0.9.99 / build 126**。
- 任务口径：0.9.98 装机判读唯一红项——桥景 `media_content_convergence` 两轮复现止步第 3 步：失效广播已发、世代已递增（Diag `IMG invalidate fid=att-uitest-ga gen=2/5`）、已挂载块面等满 8s 仍呈旧红（实读 tone `fe0000`，期望 `0000ff`）；第 4–11 步未跑未判。本线定因 + 根治 + 出包，验收 = 主线装机桥跑全 11 步补跑定级（见 §六）。

## 一、定因（证据分级：构造 proven + 时序 proven）

断点不在广播→订阅→重演链（逐段复读合流后源码：`MediaDecode.invalidate` 同步摘内存全层 + 推进世代 + 记行 + 广播；`ImageLoader` init 订阅、`forceReload` 武装同键重演、deliver 代际守卫——全链无断点），而在重演的**第二级解析 `diskImage` 与派生盘摘除的时序**：

1. **摘除只是排队**：`MediaThumbStore.remove(fid:)` / `removeAll()` 旧形态为 `queue.async`——失效通道调用后立即返回，物理删除在 utility 串行队列上待执行。失效语义对内存层是同步事实、对派生盘只是待办。
2. **重演直读抢先**：广播经主线程 `load()` → `startAsyncFid`（userInitiated）→ `diskImage` **同步直读文件系统**。广播链优先级高于 utility 删除任务，删除几乎必输此赛跑——`diskImage` 读到尚未删除的旧派生图。
3. **世代守卫对此形态无感**：`diskImage` 的守卫是「读**期间**再失效则整读作废」；本案失效发生在读**之前**、令牌入场捕获时世代已是新值，盘面物理状态滞后于世代号，守卫比对世代号无从察觉——旧派生被当作现行真值回填内存池 + 驻留层并 deliver。
4. **回填毒化成永久态**：prime 随后解码新字节走 `image(for:)` 汇合点，入场先查缓存——命中 diskImage 刚回填的旧图直接返回，**新字节永不解码入池**；`MediaThumbStore.write` 的「已在不重写」守卫又使新派生不得覆盘。系统收敛到旧图、无任何后续纠正事件——与判读证据逐字吻合（等满 8s 仍红、两轮复现一致）。

同型面复核（对 [207] 矩阵「本层可决」格逐格复核）：全部 fid 呈现面（图块/图文卡/画廊/首页封面/背景）的重演都经 `diskImage` 这一共同第二级——**断点为全 fid 面共有、非图块一面**，修复在共同单点即全面同型成立。图片页（全尺寸桶）`diskImage` 对 nil 桶直回 nil、走原始路读现行字节，无此断点；URL 面不经派生盘（矩阵注 3 口径不变）；头像为 data URL 键自失效，不经此路。

## 二、根治（收敛 MediaThumbStore 单点，消费面零改动）

`MomentMediaDecode.swift` 内 `MediaThumbStore` 一处收口，`invalidate` / loader / 场景零改动：

1. **摘除同步生效**：`remove(fid:)` / `removeAll()` 改在写队列**同步段**（`queue.sync`）内执行删除——与在途 write 任务同队列串行、无竞态；函数返回时盘面已净，「全层同摘」对派生盘与内存层同点成真。
2. **失效纪元**：新增 fid 级 + 全局两级纪元，只在两摘除点与删除同点推进。
3. **write 纪元守卫**：`write` 在调用段（同步）捕获纪元快照，队列执行段先比对、不过即弃写（先于「已在不重写」的存在性检查）——失效前已入队的旧写不得在失效后把旧派生写回已摘净的盘面；新字节的落存以新纪元重新入队、正常写入。

## 三、四维交代

- **实时性**（本案核心）：失效即盘面真值切换的同一同步点完成，不再有「世代已新、盘面尚旧」的异步窗；已挂载面同键重演的任一级解析（驻留/池/派生盘/原始路）自失效点起只见新真值，事件驱动即时收敛、不靠重进页面。
- **准确性**：重演读盘读到的是失效后盘面（新派生或无文件→原始路读现行字节）；write 纪元守卫保证盘面内容恒属当前纪元，旧纪元产物零回写。
- **完整性**：不丢——新字节落存链（解码→入池→写派生）逐值不变，仅多一道纪元比对；不串——纪元按 fid 隔离，全局纪元只由整库摘除推进；不外加——摘除面与旧形态同集（同 fid 全桶 / 整库全量），同步化只改生效时机不改集合。
- **可靠性**：删除与写任务同队列串行化，竞态由时序赛跑收敛为确定性序；纪元推进与删除同点、失败面确定（目录不可达时 dirURL 为 nil、删除段空转——与旧形态同口径，原始路恒在）；Diag 侧 `IMG invalidate` 记行不变，盘面行为由 [209] 锁与场景第 3 步判读。

## 四、断言账

- **verify 新组 [209] MC209**（4 项，全过）：`remove_sync`（remove 删除段在 queue.sync 内、无 queue.async、fid 纪元推进同点）、`removeall_sync`（整库同口径 + 全局纪元推进）、`write_epoch_guard`（调用段捕获 + 执行段比对且先于存在性检查）、`epoch_census`（纪元推进点恰二、快照面恰三，旁路即红）。终判清单 [65]–[209]。
- **负对照**（/tmp 副本变异实跑）：remove 改回 `queue.async` → 仅 `remove_sync` 红；摘 write 执行段纪元比对 → `write_epoch_guard` 红（连带 `epoch_census` 快照计数 3→2 同红，属同一机制耦合、非误伤）。
- **MD207 无回退**：MD207 14 项对新树复跑 ALL OK（channel_thumb_census 的 remove 调用面计数不变——调用点未动、只改执行形态）。
- **真类型检**：改动 Swift 文件（MomentMediaDecode / MomentSettings）以 build-app2.sh 原参数（本机 ~/ios-native 工具链）逐个 primary 真编译 **零 error**；检具负对照另证（注入类型错误恰红）。

## 五、冒烟与出包账（tree）

- 同步：git bundle（基点 6acfbe46）→ tree 新克隆 `Moment-release-0999`（尖 `f85f11b1`）；冒烟前 `cargo clean -p moment-web` 先行。
- **SMOKE ALL GREEN**：cargo test --workspace 全量实跑 **324 passed / 22 套件 / 0 failed**（与 0.9.98 同数、本线无 Rust 改动）；FFI 重建 ✓；构建 ✓；**verify 1131 ✓ / 0 ✗，ALL PASS 组 [65]–[209]**——对账：1130（0.9.98）+ [209] 组 1 = 1131（MC209 四子项以 OK 行单印、与 MD207 子项口径同）。
- 产物：**Moment-0.9.99.ipa，14,103,566 B，md5 `d3ec77e01a1b7187840880b9f88dd345`**；包内 Info.plist 实读 0.9.99 / build 126。前台分片拉回（120K/片逐片验长）、全文件 md5 与远端逐字一致后落 `~/workspace/your_files/`。
- main 已推：本分支尖即 main 尖（远端哈希逐字核对，见本线收官报告）。

## 六、判读清单（主线装机后）

1. **桥跑 `media_content_convergence` 全 11 步补跑定级**（本线主验收）：第 3 步 `samefid_tone_blue` 须过（tone 红→蓝、编辑不关），第 4–11 步首判（换 fid 黄 / 封面跟随黄 / 删块面注销 / 封面跟随绿 / purge 探针全 miss + 派生盘全无）。
2. 若 purge 步 ga/gd 红：仍按 [207] 判读序 3 先读同窗 `ATTACH reclaim` 行 ids 对账（归 [206] 扫描面、本线不扩面）。
3. 真机手验一格（与 [207] 判读序 2 同）：同笔记换图后不重开 App，首页封面与图片页即时呈新图。
