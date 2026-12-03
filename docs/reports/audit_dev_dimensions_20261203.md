# 开发者维度审计（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 审计范围：以数据四维（实时性/准确性/完整性/可靠性）为纲 + 性能证据 + 工程健康。只审计未落码。
> 基线：main @ 6bf08821（0.9.105 / Web 生产戳 cda6f24ab9）。证据分级：proven（源码/实测坐实）/ inferred（代码形态推断）/ unknown（无数据）。

## 〇、总判

底盘健康面实证在位：FFI 三层 checksum 契约、SZ216 体量锁豁免清零、备份流式导入 + 校验后单事务换库、persist 落盘态账本、Diag 决策覆盖（原生 DD211 构造强制 + Web §54 清单锁）、D3 反自比交叉比门禁。

主要风险不在功能面，而在**证据与门禁的执行面**：① 文档门禁对文档改动本身失效、当前 main 上 verify_docs 实际带红无人知；② iOS 全部防线（verify 217 组）无 CI 兜底、只靠 tree 组版人工执行；③ 性能量测基建齐全但数值回填断链——「原生 ≥ Web」立标自 2026-11-30 立项至今从未被数值判读，1000 篇档从未真跑；④ 新落的防漂移脚本（check_manifest_sync.py）未接入任何门禁，同型事故可无声复发。

## 一、四维逐维抽查

### 1.1 实时性（变更事件驱动即时收敛）

- **达标（proven）**：原生库面经 Library 发布/订阅即时收敛，设置经 FontHub/LangStore 单点派生；种子/persist 收敛有桥场景实证（persist_snapshot_isolation 13/13、seed 五轮 164/164，2026-12-02 装机）。OPS 指令有 ops_convergence 跨重启收敛景。
- **设计性最终一致（proven，观察期）**：Web 双写镜像靠冷启 reconcile 单向收敛（persist.rs:1492 起），观察期内属定案形态；出口判据 ≥14 天且 ≥30 次冷启对账全等，定于 2026-12-12。
- **隐患 D-R1（inferred，低）**：观察期计数无代码内计数器（grep reconcile 计数器零命中），出口判定靠人工读 Diag `reconcile ok/drift` 行累计——≥30 次冷启的账无自动稽核面，12-12 出口决策的证据链是人工的。建议：persist 层落一个本地计数（冷启对账次数 + 最近全等时刻），成本低，收益 = 出口判据可稽核。

### 1.2 准确性（呈现即带版本/世代的真值）

- **达标（proven）**：媒体世代令牌（MomentMediaGeneration.swift generationToken/generationIsCurrent）、搜索命中集带 memosVersion 失效判定（searchHitsVersion）、封面改读落盘态账本（persistedCoverPair）、桥清单 manifestHash 三方对账（310daa68）。
- **隐患 D-A1（proven 机制 / inferred 量级，中）**：原生搜索补充索引 ensureSearchIndex 以 memosVersion 为代**整库全量重建**（MomentLibraryLinks.swift:353-376：逐篇重建 haystack + unigram/bigram 全帖）。每次 persist 都 bump 版本 ⇒ 编辑后首次搜索付全库重建成本，与 D1「逐键降为候选验证」的收益在规模档下对冲。建议：索引按篇增量更新（键入单篇新旧 haystack 差分），或索引代次与内容代次解耦；动前先取 1000 档 scanMs 实数定量。
- **隐患 D-A2（proven，低）**：媒体解码缓存键 = fileId/url + 像素桶（MomentMediaDecode.swift:212-219），不含内容版本——现行 fileId 按上传唯一，替换必换 id，实际不构成呈旧；仅登记为口径依赖（若未来出现同 id 换字节路径即失效）。

### 1.3 完整性（不丢、不串、不外加；孤儿回收）

- **达标（proven）**：定删孤儿回收双端同口径（reclaim_orphans_tx + 加载期兜底扫，attachment_gc_roundtrip 景）；备份导入 = 流式解析校验 → 暂存 → 单事务全量替换（storage/lib.rs import_backup/apply_package），迁移剔除条目随回执上交可稽；待删项不进导出 ZIP（Web U3 同口径）。
- **隐患 D-C1（proven，已登记留账，中低）**：备份**写侧**仍整包内存构建（backup_zip.rs:24-28 自述「其流式化另行留账」）。导入侧已流式化，导出侧在大库（附件总量 GiB 级）时内存峰值随包大小线性，用户主动触发、非校验门，故仅为内存风险。建议：随下次备份链动工时一并流式化写侧，成本中。

### 1.4 可靠性（竞态守卫、失败回落、Diag 有账）

- **达标（proven）**：persist 失败统一 rollbackToPersisted + 记行；双写硬失败自动降级只读 + 横幅；救援壳/安全模式/哨兵齐备；桥会话恢复令牌 + 心跳去存储化。
- **缺口 D-L1（proven，中）**：PDF 导出桥检测仅「生成成功」级——export_probe 对 HTML/MD 有 44 项内容断言，对 PDF 只有 `pdf_made`（pdfBytes > 1000，MomentBridgeExportProbe.swift:175）一项字节数检查。PDF 内的 chrome/背景/双栏呈现无桥侧内容断言，红线第 9 条在 PDF 面仍是半覆盖。建议：PDF 文本层抽取（PDFKit 抽 text/annotation）后断言标题/关键串在位 + 页数 >0，成本中低。
- **缺口 D-L2（proven，中）**：export_probe 两项否定断言面缺陷（html_chrome_avatar_custom / html_columns，装机实测 44/46）已定性、修法已登记，但**未落码**，随下组版顺带——在修前探针恒报 2 红，长期会钝化红账敏感度。建议：下组版必带，不再顺延。
- **缺口 D-L3（proven，中）**：check_manifest_sync.py（App toolNames × 中继 TOOLS × 线上 list-tools 三方对账）未接入任何门禁（grep.github/scripts/verify/smoke/tests 零命中）。2026-12-03 的 export_probe 中继缺失事故正是此型。建议：离线模式挂 verify_ios 一组或 CI（见工程健康 F1.3）。
- **已知项复核**：封面链 decision 字段待 forensics 交付（沿袭登记，非本轮新发现）；Web 无 DD211 等价构造强制——Web 现有 §54 静态清单锁（清单对账型），与原生「构造点强制登记」不同型，属覆盖形态差而非空白，维持登记、优先级低。

## 二、性能（原生 vs Web 对照）

### 2.1 核心结论（proven）

量测基建三方齐备（原生 ScrollFrameMeter 六桶 + footprint、桥景 home_scroll_perf 十步、Web probe_scroll_perf），但 **fix_home_scroll_perf.md §6 对照表自 2026-11-30 立项至今整表未回填一格**；0.9.89–0.9.92 四版把三档复跑逐版结转，0.9.93 后判读序只剩 100 档。逐项状态：

| 指标 | 原生 | Web | 状态 |
|---|---|---|---|
| 冷启全程 | 无真值（Diag LAUNCH 行在位未回读） | 无真值 | unknown |
| 冷启 parse 段 | 7.2ms（13 档，0.9.89 装机 run 6eafe34d） | 无 | proven（小档） |
| 首页首帧 | 103ms（13 档，旧口径；新口径无回填） | 无 | proven（旧口径） |
| 滚动帧率 | 13 档满节拍；100 档 fps=59.9（run 52f079af） | 探针从未跑数 | proven（≤100 档） |
| 滚动 gt16/gt33/max/p95 | 自 0.9.91 逐版顺延、无一版回填 | 无 | unknown |
| 编辑输入延迟 | 无量测场景 | 无 ms 值 | unknown |
| 搜索延迟 | 场景字段在位、数值从未回填 | 仅旧注释轶闻 300 篇 600ms/键（修后无复测） | unknown |
| 内存驻留 | 13 档静息 79.1MB；规模档落定值未回填（712.7MB 已定罪为量法假数） | 无 | 部分 proven |

**规模档真跑账（proven by absence）**：13 档真跑过；100 档真跑 ≥2 轮但只回填通过性、数值未落报告；**1000 档从未真跑**，全仓仅见夹具设计与「线性外推」登记。唯一能证伪/证成「规模乘积项已消解」的证据缺位。

> 2026-12-03 跑数线回填：三档实测数值与逐项判读见本文 §七「性能对照表」（Web 三档全出；原生 13 档步 1–3 + Diag 面出数、场景步 4–10 与 100/1000 档因设备页面状态阻塞，卡点与实测上限在 §七.4 点名）。§2.1 表内 unknown 格以 §七为准更新判读，原文保留作立项时点记录。
> 2026-12-03 午补跑追记：用户置前台停首页后三档补跑全程完成（各全 10 步 measured），§七阻塞格已全部回填、§7.3 滚动/搜索/开篇/内存改判、D-A1 的 1000 档 scanMs 补齐（190.1ms）；仅档位真冷启（协议外）与原生输入延迟（无量测面）两项维持缺位，理由见 §7.3/§7.4。
> 2026-12-03 量测口径线追记（线4）：上记两项缺位已落码根治——① 开篇同口径：编辑器落定链新增首块可见埋点（EditorModel `traceFirstBlock` 戳 + 单列/双栏两处块行渲染点记点），TRANSITION 行新增 `firstblock` 段（相对 push 起点、与 Web「首块出现」同口径），桥 `metrics_open_settle` 可读、perf 景同源记 `openFirstBlockMs`；② 输入延迟量测面：新文件 MomentInputLatency.swift 以时间戳对量测（正文变更落模型→其后首个 CADisplayLink 呈现帧 targetTimestamp，组字中间态由既有守卫排除），窗口聚合 Diag `INPUTLAT` 行（n/avg/p95/max），桥 `metrics_input_latency` 可读——全程不依赖正文回传。桥清单 44→46 件四方同步（新 manifestHash 5dc82322…，同式复算待装机实读复核），verify 新组 [218] ML218 三锁（埋点存在性 + 记行形态 + 负对照）。验证账：分支 feat/metrics-caliber-20261203 与 0.9.106 合流态（fdeef26a）tree 全量构建零 error + verify 1146 项 ALL PASS；其后再合 P-07 批（474627b8）后本机静态段全量 STATIC ALL PASS（含 [218]），但 tree 全量构建三度被外部进程清理中断（38/128 遍处进程消失、非代码 error，同期他线构建存活，死因未定性），最终合并态全量构建/verify 待 tree 稳定后补跑，合入 main 与中继 46 件部署随之顺延。首组同口径数值（openFirstBlockMs / INPUTLAT）须待含本批的组版装机后经桥实跑回填本节——装机现行 0.9.106 不含本批，不冒充已测；复跑规程：装机后 perf 景 13 档读 `openFirstBlockMs`、编辑页实输一段后 `metrics_input_latency` 读窗。另本线 verify 顺带暴露并已根治 main 既存缺陷一处：中继 worker.js 的 export_probe 描述符重复登记两份（B16-15 名单逐行比对实红；集合口径对账不察），52c99d29 已由他线同修合入。
> 2026-12-03 晚装机回填（0.9.107 / build 134，桥实跑，详见 verify_0.9.107_install_20261203.md）：① **openFirstBlockMs 首组值 = 89ms**（perf 景 13 档，run 86c1c3d7-3d06；`metrics_open_settle` 同源 TRANSITION 行逐字互证 `build=3ms anim=609ms firstblock=89ms`）——与 Web 开篇「首块出现」同口径首个原生值；同景 openMs（全落定口径）616ms、parseMs 3.0ms、searchHitMs 11.0ms（13 档）。② **INPUTLAT 仍未落值（阻塞如实登记）**：装机后 `metrics_input_latency` 两度读窗皆 totalMatched=0——量测面已随版入机且工具可读，但窗口须以编辑页真人实输一段触发（桥按设计无正文打字工具、不能合成输入），待用户在任意备忘编辑页实输后同工具复读回填，本轮不臆造。③ manifestHash 装机实读 = 5dc82322… 与同式复算一致；中继已按现行源部署 46 件、`check_manifest_sync --live` 三方对账 OK。
> 2026-12-03 晚二度回填（0.9.108 / build 135，用户实输后桥复读）：**INPUTLAT 首组值 = 19.8ms，阻塞就此解除**——用户在新建备忘（m-1d3a2077-ebf）编辑页真人实输后，`metrics_input_latency` 读窗命中 1 窗，Diag 原行 `INPUTLAT id=m-1d3a2077-ebf n=1 avg=19.8ms p95=19.8ms max=19.8ms`（ts 2026-12-03 22:27 CST），跨窗聚合 totalSamples=1 / weightedAvg=19.8ms / max=19.8ms。样本量 n=1 属首组落值、只判量级不判分布；与 Web 编辑输入首响 20–23ms（§七.1）同量级，原生不劣于 Web（§七.1 对应格与 §七.3 判读已同步改判）。同批同源读数并记：TRANSITION 新增两行——open（m-acd9ca46-129）build=132ms anim=768ms firstblock=320ms；create（同上实输篇）build=4ms anim=649ms firstblock=131ms claim=894ms；CREATE settle 首行（同篇）create=10ms model=4ms dest=0ms appear=131ms listpass=0x0ms avatar=1ms bodypass=1。

### 2.2 热点隐患

- **P-W1（proven 静态 / inferred 影响，中高）**：Web 搜索缓存 SEARCH_CACHE 以 `len > 512 → 全清` 淘汰（list.rs search_text 尾段）——>512 篇时缓存永不稳定，每键回退全库逐篇重建搜索文本，即旧注释「300 篇 600ms/键」病灶在规模档的复活路径；原生 D1 已根治、Web 无等价物，两端规模行为分叉。建议：改 LRU/按篇失效（缓存键已含 updatedAt），成本低–中。
- **P-W2（proven 静态 / unknown 量级，中）**：Web groups_memo 每次击键/数据变全量重跑：排序 O(N log N) + 全滤 + 逐篇 clone（main.rs:2151-2170、list.rs:871/893），Diag 量测行在位无回填。1000 档下克隆全库/键为首要嫌疑。
- **P-N1（proven 机制，中）**：编辑 persist 在主线程全篇 encode + FFI upsert + FTS 删重插（停键 0.6s 后），长篇连打时与输入同线程；输入延迟无实测与此互为因果缺口。结构候选（移后台）已入账未排期，涉落盘序须慎。
- **P-N2（proven 静态 / unknown 运行时，低中）**：编辑器打开全块实例化（ScrollView+VStack+ForEach，无窗口化，MomentEditorViewContent.swift:22），500/1000 块无结构护栏；立项阈值已定（1000 块 build ≳1000ms）未触发判读。
- **P-N3（proven 频次 / unknown 成本，观察）**：状态栏像素采样 = 根图层离屏渲染、主线程、40ms 节流，Diag 实证 flip 最密 54 次/60s；单次成本无计时回填。用户已锁「效果达标、只许等价优化」，维持已备 A/B 协议、不单独立项。
- **P-N4（inferred，低）**：Diag 高频行挤 2000 行环——快滚一轮约千行，SCROLLPERF 长帧行可被挤出窗外，这正是 gt33 逐行复核屡屡「回读时已滚出」的结构原因之一。建议：SCROLLPERF 行单独小环或升格直刷，成本低、收益 = 长帧证据可回读。
- **P-W3（proven，低）**：Web 列表滚动监听无 rAF 节流（main.rs:68），逐事件跨桥回送；已被 memo 隔离大部缓解，残余为桥往返成本。建议 JS 侧 rAF 合并，成本低。
- 已消解不重复报：滚动每帧全 body 重演、liveMemo 线性扫、卡面派生、冷启全量 parse、备份三面主线程等，均 proven 已落且有 verify 锁。

## 三、工程健康

### 3.1 CI 覆盖面（proven 为主）

仓内仅 2 个 workflow（moment-rust-web.yml、build-assets-car.yml）。

- **E-H1（高）**：moment-rust-web.yml 的 paths（:14-33）不含 `docs/**`、`*.md`——verify_docs 只在此 workflow 内跑（:70-71），**纯文档改动不触发任何 CI，文档门禁对文档本身失效**。实证后果见 E-H2。
- **E-H2（高，实跑）**：当前 main 上 `bash scripts/verify_docs.sh` **EXIT 1**：D1 把 impl_export_snapshot_rewrite 报告正文中的 `data:` 示例记法误判为悬空链接（:94,164,171 一带，假阳性——检查器 scheme 边界不一致）。其余 D2–D5 全绿（D3 已是逆序副本 + LANG=C 交叉比，反自比达标）。红自 0.9.105 报告落地起无人看见，正是 E-H1 的实证。建议：D1 对 scheme 示例加豁免形态 + docs 入 CI paths，成本低。
- **E-H3（高）**：Swift 改动会触发 CI（在 rust/** 内）但 job 步骤只有 cargo/wasm/web/verify_rustweb/verify_docs——**verify_ios.sh（28,005 行、217 组）在 CI 中从不运行**，iOS 防线全靠 tree 组版人工执行，漏跑无声。根源之一是 verify_ios 与 ipa 产物强耦合（[5] 组查产物）无法纯静态跑。建议：verify_ios 拆 `--static-only` 段入 CI，成本中、收益高。
- **E-H4（中）**：bridge/relay（worker.js 1,504 行）与 check_manifest_sync.py 不在任何 CI paths（与 D-L3 同根）。另 paths 中 `smoke-*.mjs`/`probe_*.mjs` 无 `tests/` 前缀，而 74 个.mjs 全在 tests/ 下，GitHub minimatch `*` 不跨 `/`，该模式大概率永不命中（位置 proven / 匹配语义 inferred）——建议改 `tests/**` 并以一次探针改动 PR 实证。
- **E-H5（低中）**：build-assets-car.yml 仅 workflow_dispatch，图标/开屏改动无自动重编提醒（文件头已自述取舍，登记为人工单点）。

### 3.2 构建链脆弱点

- **E-B1（中高，proven）**：tree 同步 = git bundle + push_small.py 脚本通道，无仓内可执行清单，基点选取/补丁/冒烟全靠操作者记忆；叠加运行时安全检查每批拦停一次须用户批准，是出包时延主因之一。建议：同步流程脚本化入仓（scripts/tree_sync.sh + 步骤清单），成本中。
- **E-B2（中，proven）**：Web 部署器 deploy_api.py 不在本仓（实存于另一检出 moment-ab/tools/），WORKFLOW/ARCHITECTURE 描述的部署流程在本仓无可执行文件——部署链是仓外人工单点，换机不可复现。建议入仓 scripts/ 并纳入 CI paths，成本低、收益中高。
- **E-B3（中，proven）**：macho-entitle 缺失时 build-app2.sh 仅 echo 后**继续出包**（:12214-12221），靠 verify [33] 事后拦；工具在位时 AMFI 口径 validate 是健康项。建议：缺失即非零退出，成本极低。
- **E-B4（中，proven）**：shell 侧上帝文件在 SZ216 覆盖之外——verify_ios.sh 28,005 行、build-app2.sh 12,404 行（逐文件 swiftc 调用逐行展开）。接线漏补曾实发（0.9.104 的 25 件.o 只编不链，靠 SZ216-3 锁兜住）。建议：build 文件清单改清单文件/循环生成；verify_ios 按组分文件，成本中高、分步做。
- **E-B5（低中，proven）**：本机兜底工具链路径硬编码（$HOME/ios-native、tree /opt/tc），仓内无 provisioning 清单，机器替换整链失效靠技能文档重建。

### 3.3 FFI 面（健康项）

导出 27 符号；三层防线齐备（cargo 契约测试 27 条 assert_eq 逐符号钉值 / verify [3] 调用面 / [6] bindings 与断言表双向对读，实测两侧各 27 集合一致）。唯一小缺口：bindgen 再生无仓内脚本（靠文档口述），但漏做必然被 [6] 拦红，风险已兜住；建议补 scripts/regen_bindings.sh 固化命令，成本低。文案漂移一处：[6] ok 文案写死「23 项」、实际 27 项（锁文本未随机制更新，判据无误），成本极低。

### 3.4 模块耦合（proven 计数 / inferred 趋势）

- 169 个 Swift 文件共 83,326 行，>1000 行 0 件、豁免清零（健康）；但 ≥900 行 15 件全员贴顶（最高 999，距上限 ≤36 行），任何小功能追加先付拆分成本——拆分压力常态化。
- 第二轮拆分登记的跨文件放宽（private→internal）仅报告可数即 ≥180 处，模块内聚实际靠「同模块 internal 全可见」维持：文件拆分 ≠ 封装收敛，后续三拆边际成本会上升。建议：三拆时以「放宽不新增」为验收项之一。
- 桥注册单点（toolNames 单表 + 中继 TOOLS 表）有对账设计、缺自动执行（见 D-L3/E-H4）。
- 仓库卫生（低）：本地分支 246 条、docs/reports 424 份——陈旧分支定期清理可降认知噪音，成本低。

## 四、发现清单（按严重度排序）

| # | 发现 | 维度 | 级别 | 成本 | 收益 |
|---|---|---|---|---|---|
| 1 | E-H1+E-H2 文档门禁失效：docs 不触发 CI 且 main 上 verify_docs 实红（D1 假阳性）无人知 | 可靠性/工程 | proven，高 | 低 | 高 |
| 2 | E-H3 iOS verify 217 组零 CI，防线靠人工执行 | 可靠性/工程 | proven，高 | 中 | 高 |
| 3 | 性能数值回填断链：对照表整表空白、1000 档从未真跑、「原生 ≥ Web」从未判读 | 性能 | proven，高 | 低（一轮装机桥跑） | 高 |
| 4 | P-W1 Web 搜索缓存 512 篇全清塌陷路径，两端规模行为分叉 | 准确性/性能 | proven 静态，中高 | 低–中 | 中高 |
| 5 | D-L3/E-H4 check_manifest_sync 未接门禁 + relay 不在 CI paths | 可靠性 | proven，中 | 低 | 中高 |
| 6 | D-L1 PDF 桥检测仅字节数级，内容无断言 | 可靠性 | proven，中 | 中低 | 中 |
| 7 | E-B2 Web 部署器不在仓内，部署链仓外单点 | 工程 | proven，中 | 低 | 中高 |
| 8 | E-B1 tree bundle 同步无仓内清单，人工单点 + 每批批准拦停 | 工程 | proven，中高 | 中 | 中 |
| 9 | D-A1 原生搜索索引整库重建（编辑后首搜付全库成本） | 准确性/性能 | proven 机制，中 | 中（先取实数） | 随规模 |
| 10 | D-L2 export_probe 2 项断言缺陷未落码，探针恒 2 红钝化红账 | 可靠性 | proven，中 | 低 | 中 |
| 11 | E-B4 shell 侧上帝文件（verify 28k 行 / build 12.4k 行）在体量锁外 | 工程 | proven，中 | 中高 | 中 |
| 12 | E-B3 macho-entitle 缺失不中断构建 | 可靠性/工程 | proven，中 | 极低 | 中 |
| 13 | P-N1 persist 主线程全篇 encode（长篇输入同线程） | 性能 | proven 机制，中 | 中高 | 中 |
| 14 | D-C1 备份写侧整包内存构建（已登记留账） | 完整性/性能 | proven，中低 | 中 | 中 |
| 15 | P-W2 Web groups_memo 逐键全量重算 + 逐篇 clone | 性能 | proven 静态，中 | 中 | 中 |
| 16 | D-R1 双写观察期计数无自动稽核面（12-12 出口靠人工读账） | 实时性/可靠性 | inferred，低中 | 低 | 中 |
| 17 | P-N4 Diag 环挤出 SCROLLPERF 长帧行 | 可靠性（证据面） | inferred，低 | 低 | 中 |
| 18 | P-N2 编辑器全块实例化无窗口化（阈值未触发） | 性能 | proven 静态，低中 | 高 | 待判读 |
| 19 | CI paths 探针模式疑似永不命中 tests/ | 工程 | inferred，低中 | 极低 | 中 |
| 20 | 贴顶文件 15 件 + 放宽 ≥180 处，三拆边际成本上升 | 工程 | proven/inferred，低中 | — | 登记跟踪 |
| 21 | FFI bindgen 无仓内脚本；[6] 文案「23 项」漂移（实 27） | 工程 | proven，低 | 极低 | 低 |
| 22 | P-N3 状态栏采样单次成本 unknown（用户已锁，只观察） | 性能 | unknown，低 | — | 维持 A/B 协议 |
| 23 | 分支 246 条 / 报告 424 份卫生项 | 工程 | proven，低 | 低 | 低 |

## 五、优化路线图建议

**第一批（低成本高收益，先行）**
1. docs/**、*.md 入 CI paths + D1 scheme 假阳性豁免——恢复文档门禁可信（发现 1）。
2. check_manifest_sync.py 离线模式挂 verify_ios/CI；bridge/relay 入 paths（发现 5）。
3. macho-entitle 缺失即停；deploy_api.py 入仓；CI 探针 paths 改 tests/** 并实证（发现 12/7/19）。
4. 性能跑数补账一轮：1000 档首跑（parse/帧账/搜索/落定 footprint）+ 100 档数值全回填 + 真手指 SCROLLPERF 回读 + Web probe 两档真跑——一次关闭最老判读债（发现 3），并为发现 9/13/15/18 提供定量依据。

**第二批（中成本）**
5. verify_ios 拆静态段入 CI（发现 2）。
6. Web 搜索缓存淘汰改 LRU/按篇失效（发现 4）；PDF 桥内容断言（发现 6）；export_probe 断言修随下组版必带（发现 10）。
7. 双写观察期计数落码，为 12-12 出口备稽核账（发现 16）；SCROLLPERF 独立小环（发现 17）。

**第三批（结构项，排期）**
8. build-app2.sh 清单化生成、verify_ios 分组拆文件（发现 11）；tree 同步脚本化入仓（发现 8）。
9. 备份写侧流式化（发现 14）；persist 编码移后台（发现 13，须连落盘序一并设计）；搜索索引增量化（发现 9，以第一批实数为立项依据）。
10. 编辑器窗口化维持阈值门，以大块样本 census 判读触发与否（发现 18）。

## 六、审计方法与边界

- 原生四维抽查：存储/FTS/备份/导出探针/persist/种子/桥清单源码直读 + 装机桥实读（app_state/export_probe 结果）。
- 性能：仓内报告与场景/探针源码盘点 + 静态热点 grep；本轮未新跑装机量测，unknown 项均明示。
- 工程健康：workflow/脚本实读 + verify_docs 实跑（EXIT 1 为本轮实测）+ 计数类命令实测。
- 未覆盖：真机手感终判、WebKit 口径、tree 侧实跑 verify 全量（本轮以 0.9.105 组版冒烟 1142 全绿为最近实证）。

## 六、第一批收口账 · 门禁线（2026-12-03 落码）

本线只落第一批中的门禁三件（发现 1 / 5 / 12+7），性能跑数件归另一线。逐件账：

### 件一 · 文档门禁修复（发现 1：E-H1 + E-H2）

- **D1 假阳性根治**（`34163317`）：判据自「枚举 scheme 前缀」改判为**链接形态判据**——目标以 URI scheme 起头（RFC 3986 scheme 形态），或任一路径段恰为纯 scheme 记号（如 `url/data:` 的尾段 `data:`），即判为 URI/格式记法示例、非相对文件引用。机理：文件名段不可能是裸 scheme 形（仓内文件名无冒号），故真悬空判定零放宽；冒号内嵌于段中的路径（如 data:gone.md 一形）不命中豁免、仍查存在性。判据与沿革已写入 `scripts/verify_docs.sh` D1 实现注与文件头。
- **负对照（双向实证）**：/tmp 副本注入夹具（真悬空相对链接、冒号内嵌段悬空、相对路径悬空、scheme 示例三形、有效链接）：旧判据 7 红（4 处假阳性 = 本报告 impl 篇 2 处 + 夹具 scheme 示例 2 处）；新判据恰红 3 处真悬空、scheme 示例全免、冒号内嵌段照抓。
- **连带收口**：本报告与产品维度审计报告补证据状态标注（D5 形态）入仓；DOCS §三经 `gen_docs_index.py` 重生成（424 → 426 份）。`verify_docs.sh` 本地全绿（D1 138 链接 / D2 1472 引用 / D3 交叉比一致 / D4 / D5 475/475）。
- **CI 触发面**（`126eaf71`）：workflow push/pull_request 的 paths 补 `docs/**`、`*.md`、`bridge/**`、`scripts/gen_docs_index.py`（D3 生成器同属文档门禁面）。触发实证见本节末「CI 实跑账」——本节所在笔即纯文档推送。

### 件二 · 中继对账接门禁（发现 5：D-L3 / E-H4）

- **落点**：`moment-rust-web.yml` 新增步骤 `bridge manifest sync`，跑 `python3 bridge/relay/check_manifest_sync.py`（离线段）。触发口径：随 workflow 全量触发面（含新补的 `bridge/**`），与 verify_docs 同 job 串行、任一红即 job 红、实际拦住合并/推送后续批。
- **判据**：App `MomentBridgeProtocol.toolNames` 集合 × 中继 `worker.js` TOOLS 描述符集合逐字相等，不等即非零退出并点名缺/余件。基线实测 44 == 44。
- **负对照**：副本中自 App 名表删 `export_probe` 一件 → 退出 1 并点名 `EXTRA vs app: ['export_probe']`，门禁有牙实证。
- **边界**：`--live` 段（线上 list-tools 三方比）需连接器凭据与配对设备，不入 CI，仍按脚本说明人工跑；CI 只钉仓内两方（App × 中继描述符），即 export_probe 事故的实际漂移面。

### 件三 · 构建/部署单点收口（发现 12：E-B3；发现 7：E-B2）

- **macho-entitle 硬停**（`8bc72ce9`）：`build-app2.sh` 头部新增前置检查——工具不可执行即 FATAL + exit 1、不开工；主二进制与 appex 两处嵌入点去条件无条件执行（`"$ENTITLE" validate` 调用点恰两处不变，SG49-2 口径无扰）。accord 等非签名面工具口径不变。断言：verify_ios [49] 新增 **SG49-5**（硬停守卫在位 + 旧「bundle without entitlements / no entitle tool」回退文案退场），静态条件本地实测 PASS；假 HOME 实跑构建脚本证缺失即断（exit 1、未进编译）。
- **deploy_api.py 入仓**（`5e449a18`）：自 `moment-ab/tools/deploy_api.py` 逐字节迁入 `scripts/deploy_api.py`（md5 `4e941258` 两侧一致、py_compile 过）。登记三处：DEVELOPMENT 第四节（部署纪律正源）、WORKFLOW 8.2、ARCHITECTURE 部署链图，均指仓内路径。仓外副本文件头已标注退役（勿再用、仅作历史参照）；证据层历史报告中对旧路径的引用属历史记录，不回改。CI paths 补 `scripts/deploy_api.py`。

### CI 实跑账

- 代码+文档混合笔推送（main `5e449a18`）：workflow `moment-rust-web` 实跑 **completed / success**——cargo test、build、verify_rustweb、**verify docs**、**bridge manifest sync** 五步全绿（run 触发于 2026-12-03T03:17Z）。
- 纯文档笔（本节所在笔 `cd9fca61`，仅改本报告一份）：workflow 实跑 run 47027217558 **completed / success**——纯文档改动经 `docs/**` 路径触发成立、verify docs 与 bridge manifest sync 两步皆绿。E-H1「文档门禁对文档本身失效」就此闭合。

### 本线未含

- 第一批第 4 件（性能跑数补账）归性能线；E-H4 中 `smoke-*.mjs`/`probe_*.mjs` paths 无 `tests/` 前缀疑似不命中一项不在本线三件内，仍留账待主线派单。

## 七、性能对照表（2026-12-03 跑数线回填）

> 跑数线口径：本节只跑数补账、未改产品代码。环境——原生：用户 iPhone 15 Pro / iOS 27、Moment 0.9.105（build 132）、桥景 `home_scroll_perf`（count 上限 1500、夹具分布与 Web 探针同式：~4% 置顶、~45% 图篇、createdAt 散 400 天、~10% 含针词「松针泉」、真实图共享 fid）；Web：tree（4 vCPU / 8 GiB）无头 Chromium headless shell、视口 393×852、dist 为生产口径构建（与生产戳 cda6f24ab9 同源代码）、带 COOP/COEP 隔离头本地服务。样本口径逐格注于表下；凡量法与被测面不符者不入格、只入账（§七.4）。

### 7.1 主表（三档 × 双端）

| 项 | 原生 13 | 原生 100 | 原生 1000 | Web 13 | Web 100 | Web 1000 |
|---|---|---|---|---|---|---|
| 冷启全程（驻留数据） | LAUNCH reload ok 101–117ms（实库 8 篇真冷启 ×2，见 7.2） | 协议外（档位冷启与景收尾清理互斥，见口径注） | 协议外（同左） | reload 落定 916ms | 890ms | 909ms |
| 冷启解析段 parse | parseMs 4.3ms（总库 23 项 / 24,882 B；补跑同值 4.34） | parseMs 17.2ms（总库 110 项 / 110,847 B） | parseMs 152.2ms（总库 1010 项 / 1,012,150 B） | 无同口径格（reload 含解析+首屏窗渲染） | 同左 | 同左 |
| 首页首帧落定 | firstFrameSettleMs 741.6ms（补跑；量测窗含播种段，扣播种增量 ≈94ms，见 7.2） | 1875.6ms（扣播种增量 ≈107ms） | 74,502.9ms（扣播种增量 ≈247ms；播种本身 74.3s 主导量测窗） | 导入后 ≥120s 未全量落定（停滞 2 卡）；reload 口径 916ms | 同左（reload 890ms） | 同左（reload 909ms） |
| 滚动帧账（程序化定距定速） | 380 帧 gt16=4 gt33=1 max=33.3 p95=16.67（行程 2119pt，59.6fps） | 421 帧 gt16=6 gt33=3 max=38.5 p95=16.67（2370pt，59.3fps） | 543 帧 gt16=12 gt33=5 max=39.3 p95=16.67（3122pt，59.0fps） | 455 帧 gt16=0 gt33=0 max=16.7 p95=16.7（行程 3443px） | 513 帧 gt16=0 gt33=0 max=16.7 p95=16.7（3872px） | 798 帧 gt16=0 gt33=0 max=16.7 p95=16.7（6000px 顶格） |
| 搜索命中（松针泉） | 12.0ms / 2 命中（同步 scanMs 口径，补跑） | 31.4ms / 10 命中 | 190.1ms / 100 命中 | 307ms / 2 命中 | 310ms / 10 命中 | 334ms / 渲染窗 31（结果总数 100、窗口化呈现） |
| 搜索未命中 | 0.70ms / 0（补跑） | 0.36ms / 0 | 0.93ms / 0 | 526ms / 0 | 529ms / 0 | 586ms / 0 |
| 开篇 openMs | 717.3ms（导航开篇→编辑器落定口径，补跑） | 666.0ms | 822.8ms | 59ms | 64ms | 63ms |
| 编辑输入延迟 | INPUTLAT 19.8ms（实库单窗 n=1、非档位口径，0.9.108 实输回填，见 §二追记） | 同左 | 同左 | 首响 23ms / 整串落定 25ms、帧窗 gt16=0 gt33=0 | 21 / 24ms、同帧账 | 20 / 22ms、同帧账 |
| 内存驻留 | 静息起点 76.4MB；落定后 211.4MB、夹具清理后 149.9MB（补跑，注见 7.2） | 起点 100.6MB；落定 186.0MB、清理后 134.1MB | 起点 101.0MB；落定 181.9MB、清理后 135.8MB | JS 堆 ≈9.5MB | ≈9.5MB | ≈11.3MB |

口径注：
- 原生冷启行 = 当前设备今日两次真冷启 LAUNCH 行（open ok 61–65ms、staged first n=8 7ms、rest 7–8ms、reload ok 101/117ms），与档位夹具无关——档位真冷启须夹具驻留重启、与景收尾清理互斥（景内既定协议），以 parseMs 为档位解析段实测。
- Web reload 落定 = 驻留数据 reload 至卡片数落定（稳定窗）：13 档 13 卡全量；100/1000 档为首屏窗口 20/30 卡——Web 首页列表窗口化（首屏 20–30 卡、滚动追加），DOM 计数非全量，后续探针判读须以窗口为准（本轮实测坐实，proven）。
- Web 搜索 ms = 键入（30ms/字）→结果落定（100ms 轮询、连续 2 次稳定）的 UI 口径，含键入时长（命中针 3 字 ≈90ms、未命中针 10 字 ≈300ms）；原生景口径为同步调用耗时——两口径不可直接比倍率，只判数量级与规模走势。
- Web 开篇 = 末次点击卡面（.img-body，同日组卡首击为展开、循环重定位）→编辑器首块出现的末击起算值；输入 = Playwright 整串输入（delay 0、26 字唯一串）首响/全串落定 + 输入窗 rAF 帧账，逐键节拍口径由搜索项覆盖。
- 原生开篇 openMs（补跑）= 景内导航通道打开夹具篇→编辑器 settled 的全落定口径，与 Web 点击→首块出现口径不同，两数不直比（判读见 §7.3）；原生首帧落定量测窗自播种起算，表内并记扣播种增量（判读见 §7.2）。
- Web JS 堆为 Chromium performance.memory 量化读数（两档同值 9.54MB = 10^7 B 量化桶），仅作量级参考，与原生 phys_footprint 口径不可比。

### 7.2 原生补充账（Diag 面，实库 8 篇、非夹具档）

- 真手指 SCROLLPERF 会话 ×2（今日、实库）：① 127 帧 gt16=12 gt33=7 max=198.4 p95=57.6 peakWork=168.4——长帧构成以 sbEval/sbSample 桶绝对主导（sbEval 合计 404.5ms / n=30 / 单次 max 168.4；rows 4.2ms、card 10.2ms 均小量）；② 75 帧 gt16=7 gt33=3 max=102.2 p95=25.0 peakWork=10.6（sbEval 合计 38.0ms）。P-N3「状态栏采样单次成本 unknown」就此有首组实数：单次 sbEval 可达 168.4ms（proven，实库小档、深色卡/图滚至状态栏带下触发面），维持用户已锁「只观察、A/B 协议待命」口径不变。
- 13 档景步 1–3 实测（run 835a0876-0c0e，总库 = 8 实篇 + 2 待删 + 13 夹具 = 23 项）：seedMs 662（13 篇铸造 + 12 张 JPEG 铸图）、parseMs 4.3、firstFrameSettleMs 767、footprintAfterSeedMB 703.5（瞬态峰、已知量法伪影只记账）、footprintAfterSettleMB 221.1（含夹具图 cover 解码驻留；与静息基线 69.6MB 的差额构成待夹具清理后复读判读，本轮因步 4 阻塞未取落定终值）。
- **补跑全程账（2026-12-03 午，用户置前台停首页后同协议补跑，三档各全 10 步 ok、verdict=measured）**：run 3e7324df-c400（13 档）/ 130b0a4f-9888（100 档）/ ffcc37ec-48b3（1000 档）。seedMs 647.7 / 1768.6 / 74,255.5（1000 档铸 1000 篇 + 24 fid 共享图 ≈74ms/篇）；parseMs 4.34 / 17.2 / 152.2（每项 ≈0.15–0.19ms、线性）；D1 等价（步 6）、D2 增量归组（步 7，assemble ms=0）、D3 分阶等价（步 8，first=parse 前缀、final=全量、零差异 id）三档全过；镜像分歧 mirrorDivergenceCount 三档皆 0。
- **首帧落定量测窗判读（inferred）**：firstFrameSettleMs 三档 741.6 / 1875.6 / 74,502.9 与 seedMs 逐档几乎同量，差值（落定 − 播种）= 94 / 107 / 247ms 三档扁平——量测窗自播种起算、落定判定在播种完成后 ~0.1–0.25s 内达成；74.5s 的表观值是播种串行段（74.3s）主导量测窗，非呈现落定耗时。以「扣播种增量」为落定口径入表，原始值并记。
- **sbEval 复测组（程序化驱动口径，补 P-N3 稳定性）**：三档驱动会话 sbEval 桶合计 1279.8 / 1282.7 / 1674.5ms（n=439 / 476 / 631）、单次 max 24.4 / 23.0 / 27.0ms，sbSample 桶同量级（合计 1273.3 / 1275.4 / 1664.4、max 24.4 / 23.0 / 27.0）——两桶恒为驱动期最大工作桶（合计约占 driveElapsed 29–40%），单次成本三档稳定在 ~23–27ms 区间（proven，程序化口径）。与真手指会话单次 max 168.4 的差距：真手指面含深色卡/图滚入状态栏带的触发面与当时主线程负载，程序化驱动未复现该量级（inferred）；「只观察、A/B 协议待命」口径不变。注：本轮 Diag 字面检索 SCROLLPERF 返回 0 行（景帧账以景证据包为源、非 Diag 行），不影响帧账成立。
- **内存差额构成（补跑终值）**：footprintAfterSettleMB 三档 211.4 / 186.0 / 181.9 不随档位增长（夹具图 cover 解码驻留主导、与篇数弱相关）；夹具清理后 footprintEndMB 149.9 / 134.1 / 135.8，仍高于各档起点 76.4 / 100.6 / 101.0——进程内存清理后不回落至起点（图缓存驻留，inferred），非数据残留（零残留对账见 §七.4）。

### 7.3 逐项判读（原生 vs Web）

| 项 | 判读 | 级别 |
|---|---|---|
| 冷启全程 | **原生优于**：原生实库全量 reload 101–117ms vs Web 窗口首屏落定 ~0.9s（含 WASM 启动、无头 Chromium 于 tree）；方向可信、倍率不可比（全量 vs 窗口、真机 vs 无头） | proven 双侧实测 / inferred 倍率 |
| 冷启解析段 | 原生 parse 4.3ms @23 项有数；Web 无同口径格——不可判，待 Web 解析段单独埋点 | — |
| 首页首帧（导入路径） | **Web 劣于定案口径**：导入完成后首页只渲染首组 2 卡、≥120s 不落定，reload 后 ~0.9s 即窗口落定（三档复现一致）——呈现收敛缺陷（实时性/准确性面）；机制 inferred（分阶 rest 段在导入路径未触发或被抑制），须 Diag 归因后立项 | proven 现象 / inferred 机制 |
| 滚动 | **程序化同口径：Web 优于**——Web 三档 gt16=gt33=0、max 16.7 全扁平；原生三档 p95 同为 16.67、fps 59.0–59.6，但每档有少量长帧（gt33 1 / 3 / 5、max 33.3–39.3），长帧工作由 sbEval/sbSample 两桶主导（补跑 proven）。真手指面仅原生有数（sbEval 单次 max 168.4）、Web 无真手指面，该面不可比 | proven（程序化口径双侧实测） |
| 搜索 | **原生不劣于（同步口径数值更低）**：原生 scanMs 命中 12.0 / 31.4 / 190.1ms 随命中数近线性（≈1.9ms/命中）、未命中三档 ≤0.93ms；Web UI 口径命中 307→334ms、未命中 526→586ms（含键入 ~90/300ms 与 100ms 轮询粒度）。**D-A1 的 1000 档 scanMs 缺数就此补齐（190.1ms）**；Web 1000 档未见旧「600ms/键」病灶复活（P-W1 静态路径在位、UI 量级不显著，inferred） | proven 双侧实测 / inferred 口径换算 |
| 开篇 | 数值不可直比：原生 openMs 717.3 / 666.0 / 822.8ms 为导航通道开篇→编辑器全落定（含夹具篇首帧与 settle 判定），Web 59–64ms 为点击→首块出现；原生落定量级 ~0.7–0.8s 三档扁平、用户可感知，建议后续以「首块可见」同口径埋点再判 | proven 双侧实测 / inferred 口径差 |
| 输入延迟 | Web 整串首响 20–23ms、落定 22–25ms、输入窗零长帧（proven，整串口径）；原生量测面已随量测口径线落地（INPUTLAT 时间戳对口径：正文变更落模型→首个呈现帧，全程不依赖正文回传），0.9.108 装机实输首组值 19.8ms（n=1）与 Web 首响同量级——**原生不劣于 Web**；n=1 只判量级、分布待样本累积 | Web proven / 原生 proven 读数（不劣判读 inferred，样本量小） |
| 内存 | 口径不可比（phys_footprint vs JS 堆），不判优劣；原生差额构成已定性：落定值三档 181.9–211.4MB 不随篇数增长（cover 解码主导）、清理后 134.1–149.9MB 不回落起点为图缓存驻留（inferred），无数据残留 | proven 读数 / inferred 构成 |

### 7.4 阻塞与量测缺陷账（如实登记）

- **原生档位跑阻塞（已解除，2026-12-03 午补跑）**：原四要素账保留作过程记录——在等步 4–10 与 100/1000 两档、卡点为步 4 须首页滚动视图在键窗口内（跑数时用户停留设置页、其后 app_offline）。用户将 App 置前台停首页后，同日午间按同协议补跑三档全程（run 3e7324df-c400 / 130b0a4f-9888 / ffcc37ec-48b3，各全 10 步 ok、verdict=measured），§7.1 对应格已回填、§7.3 滚动/搜索/开篇/内存四项已改判。仍缺位者仅两项：档位真冷启（协议外，与景收尾清理互斥，既定协议不测）与原生编辑输入延迟（无量测面，见 §7.3）。
- **仓内 Web 探针与现行 DOM 脱节（proven）**：`tests/probe_scroll_perf.mjs` 三处失效——卡片选择器 `.list-item` 单形（现行双形 `.list-item` 文本行 / `.img-card` 图卡、新建卡行须剔除）、搜索 `.glass-search-input` 直达（现行须先点 `.glass-search-trigger` 展开面板）、开篇点卡与 `goBack` 返回（现行开篇点 `.img-body`、同日组卡首击为展开、返回走 `.editor-fab.left`）。按原样跑将产出错误读数（本轮首跑实证：rendered=2 系选择器误读）。本轮以仓外副本修正量法后跑数（副本未入仓、跑后已清），仓内探针待主线立项修正。
- **夹具零残留对账**：原生 13 档失败跑后 app_state 回基线逐值一致（memoCount 8、pendingDeletionCount 2、libraryHash 11529928421504578902、uitestFixtureOrphans 0）✓；桥快照按其保留策略新增 1 份（演练安全网、非用户数据）✓。Web 夹具全程在 tree 浏览器临时配置内、随上下文销毁 ✓；tree 仓内本轮探针变体与调试脚本已全数删除、`git status` 仅余他人既存改动 ✓。**补跑后复核（2026-12-03 午）**：三档补跑后 app_state 再读逐值一致（memoCount 8、pendingDeletionCount 2、libraryHash 11529928421504578902、uitestFixtureOrphans 0）✓；三景证据包 mirrorDivergenceCount 皆 0、步 1 快照为本轮安全网（同保留策略）。
- **INPUTLAT 回填追记（2026-12-03 晚）**：上记「仍缺位两项」中的原生编辑输入延迟就此解除——量测面随量测口径线入机（0.9.107 起），0.9.108 装机后用户实输触发首窗，INPUTLAT = 19.8ms（n=1），§七.1 对应格与 §七.3 判读已同步改判，回填正文见 §二晚二度回填追记。仍缺位者仅档位真冷启一项（协议外、既定不测）。

## 八、尾巴根治账 · 测试基建两件（2026-12-03 落码）

§7.4 登记的两项量测基建尾巴同日根治收口（线3）：

- **件一 · `tests/probe_scroll_perf.mjs` 量法按现行 DOM 根治**（`f3fa2708`）：卡片计数改双形并计（`.list-item` 文本行 + `.img-card` 图卡），地标限定语义容器 `.page-current .container` 内、新建卡行以 `:not(:has(.new-card-title))` 剔除；搜索改先点 `.glass-search-trigger` 展开面板（胶囊二态、收起时 input 不在 DOM）；开篇改点 `.img-body`、同日组卡首击展开须循环重定位再击、openMs 自末击起算、返回走 `.editor-fab.left` 不用 goBack；滚动驱动的滚动体改自 `.container` 向上溯源首个可滚祖先（实测为 document），废全 DOM 扫描猜测；落定判据统一行数连续 3 次（200ms）不变的动画落定口径。实跑中另坐实一处旧探针未登记的误读面：导入后回首页为**两级返回**（备份子页→设置主页→首页），旧探针单点一级只回到设置主页、其无作用域 `.list-item` 等待恰被设置行满足——已改逐级点按直至首页容器出现。首帧改双口径并记：导入路径 plateau（importRendered/importSettleMs/importStalled）与 reload 落定（reloadSettleMs，§七 Web 格口径、firstFrameMs 取此值）。tree 实跑三档全绿（无头 Chromium、生产口径 dist、serve_headers 8113），与 §七同量级对账：渲染窗 13/20/30 与 §七逐档一致；reload 落定 827/831/838ms（§七 916/890/909）；滚动帧 463/513/797、gt16=gt33=0、max 16.7、行程 3497/3872/6000（§七 455/513/798、同行程）；搜索命中 315/314/334ms·命中数 2/10/31、未命中 539/542/586（§七 307/310/334·526/529/586、1000 档渲染窗 31 一致）；开篇 49/74/65ms（§七 59/64/63），100/1000 档 openClicks=2（同日组首击展开实证）；JS 堆 12.1/12.8/26.3MB（§七 ~9.5/9.5/11.3，量化桶口径量级同）。一处与 §7.3 判读的出入如实记：本轮三档 importStalled 皆 false（导入路径 plateau 即达窗口全量、importSettleMs ~615ms），§7.3「导入后首组停滞」本轮未复现——机制未明（inferred：或与导入确认时序/分组构成有关），探针保留 importStalled 标记持续观测，不改判 §7.3 当时实测。旧错误量法零残留（旧选择器/直达输入/goBack/全 DOM 扫描在新文件内 grep 零命中，仅存于头注沿革说明）；tree 侧本轮临时副本与调试脚本已删、8113 服务已停。
- **件二 · CI paths 探针模式补 `tests/` 前缀**（`051be06c`，E-H4 留账根治）：核实坐实——根目录 0 个 `.mjs`、74 个全在 `tests/` 下，无前缀 `smoke-*.mjs`/`probe_*.mjs` 只匹配根目录、永不命中。push 与 pull_request 两处 paths 同改 `tests/smoke-*.mjs`/`tests/probe_*.mjs`（不取 `tests/**`，避免 fixtures 等非脚本文件扩大触发面）。触发实证三段：① 反证——件一探针单文件笔 `f3fa2708` 推送后 actions runs total=0（旧模式不命中实证）；② workflow 笔 `051be06c` run 47032947774 completed/success；③ 探针单文件实证笔 `2587f3f3`（仅动 `tests/probe_scroll_perf.mjs` 头注）run 47032991593 completed/success——测试文件改动自此真实触发 CI。

## 九、二三批·线A 收口账（E-H3：iOS 断言静态段进 CI，2026-12-03 落码）

### 9.1 分类总账（217 组逐组普查）

verify_ios.sh 以 echo 组头分段为 **214 段**，另三组为段内嵌子组（注释横幅、无独立组头）：[153] 嵌 [152] 段、[154]/[155] 嵌 [141] 段，随宿主段同分类。分类法 = 两轮令牌普查（代码行口径、注释行不计——注释提及禁区词是交代口径非执行面）+ 跨段变量归属追踪 + 净检出实跑裁定。结果：**静态 187 段 / tree 环境 23 段 / 产物 4 段**（计入嵌入子组后的组数口径：静态 188 组 / tree 25 组 / 产物 4 组 = 217）。

- **产物（4 段）**：[5] ipa 本体 stat/unzip；[8] 读 build/Moment.app（Assets.car 与 APPB 定义源）；[9] 含 $APPB/lang 产物 md5 对账子检（其源码面子检与 LANGDIR 赋值经前置提升供静态组消费，见 9.2）；[49] 读已签二进制签名面 + macho-entitle。
- **tree 环境（23 段）**：组内以宿主 swiftc 抽段编译/运行纯函数（$HOME/ios-native、/opt/tc、PATH 三路探活），普通 Linux CI 无 Swift 工具链：[24] [47] [50] [51] [54] [55] [57] [64] [72] [120] [125] [137] [141]（含嵌 [154]/[155]）[145] [158] [162] [163] [165] [170] [173] [177] [189] [206]。
- **静态（187 段）**：仓库源码直读（grep/python 普查、形态、清单对账）。两处令牌假阳性经人工核读改判静态并留据：[17] 的 build/ 命中为 ok 文案「build/anim/claim/kb」；[216] 的 $OUT/.o 命中为 python 解析 build-app2.sh 脚本文本（链接完整性对账、读面是源码）。跨段变量全数在静态面内闭环（CODE←[2]/[13]、TRANS←[17]、DCOV←[181]、LANGDIR 经提升等），无静态组消费产物/tree 段变量。

| 组 | 类别 | 组题（截短） | 依据 |
|---|---|---|---|
| [1] | 静态 | 版本串三处一致 | 仓库源码直读（grep/python 普查/形态/清单） |
| [2] | 静态 | 工具链禁区零回潮 | 仓库源码直读（grep/python 普查/形态/清单） |
| [3] | 静态 | FFI 契约 | 仓库源码直读（grep/python 普查/形态/清单） |
| [4] | 静态 | 数据契约守卫 | 仓库源码直读（grep/python 普查/形态/清单） |
| [5] | 产物 | ipa 产物 | stat/unzip 读 $IPA 本体与内含清单 |
| [6] | 静态 | UniFFI checksum 契约 | 仓库源码直读（grep/python 普查/形态/清单） |
| [7] | 静态 | 几何前提断言 | 仓库源码直读（grep/python 普查/形态/清单） |
| [8] | 产物 | 资源断言 | 读 build/Moment.app（Assets.car/APPB 源头） |
| [9] | 产物 | 语言包完整性 | 含 $APPB/lang 产物 md5 对账子检 |
| [10] | 静态 | 审计二轮 G+H 与追加项 | 仓库源码直读（grep/python 普查/形态/清单） |
| [11] | 静态 | 修复批 J1 | 仓库源码直读（grep/python 普查/形态/清单） |
| [12] | 静态 | 初始化环防回归 | 仓库源码直读（grep/python 普查/形态/清单） |
| [13] | 静态 | 自救机制 R1 + 热更新通道 | 仓库源码直读（grep/python 普查/形态/清单） |
| [14] | 静态 | 拖拽按压引擎 | 仓库源码直读（grep/python 普查/形态/清单） |
| [15] | 静态 | 新建过渡第二轮根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [16] | 静态 | MCP 桥 M1+M2 | 仓库源码直读（grep/python 普查/形态/清单） |
| [17] | 静态 | 编辑器呈现重构 | 仓库源码直读（grep/python 普查/形态/清单） |
| [18] | 静态 | 设置页天气分组重构 | 仓库源码直读（grep/python 普查/形态/清单） |
| [19] | 静态 | 自救机制 R2+R3 | 仓库源码直读（grep/python 普查/形态/清单） |
| [20] | 静态 | 修复批 J2 | 仓库源码直读（grep/python 普查/形态/清单） |
| [21] | 静态 | 卡片圆角派生机制 | 仓库源码直读（grep/python 普查/形态/清单） |
| [22] | 静态 | 修复批 K | 仓库源码直读（grep/python 普查/形态/清单） |
| [23] | 静态 | 留白根治 + 复合卡内角规矩 + 浮层内容定高 | 仓库源码直读（grep/python 普查/形态/清单） |
| [24] | tree 环境 | 标题胶囊二次编辑根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [25] | 静态 | 桥内 UI 自检驱动 | 仓库源码直读（grep/python 普查/形态/清单） |
| [26] | 静态 | 标题落点映射 | 仓库源码直读（grep/python 普查/形态/清单） |
| [27] | 静态 | 桥场景库 M3a | 仓库源码直读（grep/python 普查/形态/清单） |
| [28] | 静态 | 标题横排点按卡死根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [29] | 静态 | 编辑页完成胶囊 | 仓库源码直读（grep/python 普查/形态/清单） |
| [30] | 静态 | 首页搜索胶囊同源派生 + 内容布局对齐 | 仓库源码直读（grep/python 普查/形态/清单） |
| [31] | 静态 | 圆角令牌单源收口 | 仓库源码直读（grep/python 普查/形态/清单） |
| [32] | 静态 | 编辑器健壮性 E4 | 仓库源码直读（grep/python 普查/形态/清单） |
| [33] | 静态 | 媒体增强 | 仓库源码直读（grep/python 普查/形态/清单） |
| [34] | 静态 | 权限声明 + Live Activity 实况 | 仓库源码直读（grep/python 普查/形态/清单） |
| [35] | 静态 | MD 预览缓存失效单点 | 仓库源码直读（grep/python 普查/形态/清单） |
| [36] | 静态 | 文字大小真跟随防回潮 | 仓库源码直读（grep/python 普查/形态/清单） |
| [37] | 静态 | 标题提交同步冲刷 | 仓库源码直读（grep/python 普查/形态/清单） |
| [38] | 静态 | 桥实况调度 | 仓库源码直读（grep/python 普查/形态/清单） |
| [39] | 静态 | iPad 大屏贴合新 8 项 | 仓库源码直读（grep/python 普查/形态/清单） |
| [40] | 静态 | 备份小批 | 仓库源码直读（grep/python 普查/形态/清单） |
| [41] | 静态 | 桥呈现三项 | 仓库源码直读（grep/python 普查/形态/清单） |
| [42] | 静态 | SVG 解码分流 | 仓库源码直读（grep/python 普查/形态/清单） |
| [43] | 静态 | 编辑回路 E1 | 仓库源码直读（grep/python 普查/形态/清单） |
| [44] | 静态 | 权限中心 | 仓库源码直读（grep/python 普查/形态/清单） |
| [45] | 静态 | 深色模式颜色单源 | 仓库源码直读（grep/python 普查/形态/清单） |
| [46] | 静态 | 文字大小真跟随机制锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [47] | tree 环境 | 撤销体系机制锁 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [48] | 静态 | U4b 撤销回路场景 | 仓库源码直读（grep/python 普查/形态/清单） |
| [49] | 产物 | 签名面 AMFI 门 | 读已签二进制签名面 + macho-entitle |
| [50] | tree 环境 | 跨块选区一期 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [51] | tree 环境 | 跨块选区二期 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [52] | 静态 | 装机根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [53] | 静态 | 状态栏原生适应 | 仓库源码直读（grep/python 普查/形态/清单） |
| [54] | tree 环境 | 审计 0.9.62 收尾 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [55] | tree 环境 | 图片加载键控 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [56] | 静态 | 诊断/日志页宽屏收窄 | 仓库源码直读（grep/python 普查/形态/清单） |
| [57] | tree 环境 | 首组头顶距动态适应 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [58] | 静态 | 前向删除块末合并 | 仓库源码直读（grep/python 普查/形态/清单） |
| [59] | 静态 | 日志视窗页页头图标钮 + 间距同源 | 仓库源码直读（grep/python 普查/形态/清单） |
| [60] | 静态 | 权限页呈现/交互调优 | 仓库源码直读（grep/python 普查/形态/清单） |
| [61] | 静态 | 全页面内容框收敛 | 仓库源码直读（grep/python 普查/形态/清单） |
| [62] | 静态 | 实况按功能样式设计 | 仓库源码直读（grep/python 普查/形态/清单） |
| [63] | 静态 | 全面审计批 4 编辑器遗留 | 仓库源码直读（grep/python 普查/形态/清单） |
| [64] | tree 环境 | 媒体解码管线收口 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [65] | 静态 | 审计批 6 首页细项 | 仓库源码直读（grep/python 普查/形态/清单） |
| [66] | 静态 | 卡片防误触机制统一 | 仓库源码直读（grep/python 普查/形态/清单） |
| [67] | 静态 | 桥场景库 M3b 写景四景 | 仓库源码直读（grep/python 普查/形态/清单） |
| [68] | 静态 | 自检覆盖 U2/U3/U5 | 仓库源码直读（grep/python 普查/形态/清单） |
| [69] | 静态 | 首页行注册面对账 | 仓库源码直读（grep/python 普查/形态/清单） |
| [70] | 静态 | 图片页点按路由与命中形 | 仓库源码直读（grep/python 普查/形态/清单） |
| [71] | 静态 | 补丁债偿还批一·事件面 | 仓库源码直读（grep/python 普查/形态/清单） |
| [72] | tree 环境 | 补丁债偿还批二·分类单点 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [73] | 静态 | 断言棘轮 | 仓库源码直读（grep/python 普查/形态/清单） |
| [74] | 静态 | 根背景浅色默认色 | 仓库源码直读（grep/python 普查/形态/清单） |
| [75] | 静态 | 快照线两缺陷根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [76] | 静态 | 日志两页打开性能根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [77] | 静态 | 原生画廊批 | 仓库源码直读（grep/python 普查/形态/清单） |
| [78] | 静态 | 安全区全面普查收口 | 仓库源码直读（grep/python 普查/形态/清单） |
| [79] | 静态 | 图文卡满宽 + 图区单点 | 仓库源码直读（grep/python 普查/形态/清单） |
| [80] | 静态 | 玻璃模糊收口 | 仓库源码直读（grep/python 普查/形态/清单） |
| [81] | 静态 | 诊断归档日期卡片 | 仓库源码直读（grep/python 普查/形态/清单） |
| [82] | 静态 | 桥最近调用一卡式 | 仓库源码直读（grep/python 普查/形态/清单） |
| [83] | 静态 | 卡片编辑态选图换面 | 仓库源码直读（grep/python 普查/形态/清单） |
| [84] | 静态 | 图片重进骨架闪根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [85] | 静态 | 图区点按矩阵根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [86] | 静态 | 卡编辑态蓝框三轴 | 仓库源码直读（grep/python 普查/形态/清单） |
| [87] | 静态 | 桥验收遗留四项 | 仓库源码直读（grep/python 普查/形态/清单） |
| [88] | 静态 | 限高上限令牌单点 + 量测组件退役零残留 | 仓库源码直读（grep/python 普查/形态/清单） |
| [89] | 静态 | 卡骨架/占位面颜色统一 | 仓库源码直读（grep/python 普查/形态/清单） |
| [90] | 静态 | 复合卡图/文接缝分割线 | 仓库源码直读（grep/python 普查/形态/清单） |
| [91] | 静态 | 首页线 B 调优三项 + 封面同管线 | 仓库源码直读（grep/python 普查/形态/清单） |
| [92] | 静态 | 桥 M3c 运维打通 | 仓库源码直读（grep/python 普查/形态/清单） |
| [93] | 静态 | 上帝文件拆分第一步 | 仓库源码直读（grep/python 普查/形态/清单） |
| [94] | 静态 | 字重两档普查锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [95] | 静态 | 文字大小 App 档机制锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [96] | 静态 | 上帝文件拆分 B2 | 仓库源码直读（grep/python 普查/形态/清单） |
| [97] | 静态 | 种子 demo 5 条补齐 | 仓库源码直读（grep/python 普查/形态/清单） |
| [98] | 静态 | 上帝文件拆分 B3 | 仓库源码直读（grep/python 普查/形态/清单） |
| [99] | 静态 | 上帝文件拆分 B3 | 仓库源码直读（grep/python 普查/形态/清单） |
| [100] | 静态 | 上帝文件拆分 B4 | 仓库源码直读（grep/python 普查/形态/清单） |
| [101] | 静态 | 上帝文件拆分 B4 | 仓库源码直读（grep/python 普查/形态/清单） |
| [102] | 静态 | 上帝文件拆分 B5 | 仓库源码直读（grep/python 普查/形态/清单） |
| [103] | 静态 | 上帝文件拆分 B5 | 仓库源码直读（grep/python 普查/形态/清单） |
| [104] | 静态 | 上帝文件拆分 B6 | 仓库源码直读（grep/python 普查/形态/清单） |
| [105] | 静态 | 上帝文件拆分 B7 | 仓库源码直读（grep/python 普查/形态/清单） |
| [106] | 静态 | 上帝文件拆分 B8 | 仓库源码直读（grep/python 普查/形态/清单） |
| [107] | 静态 | 上帝文件拆分 B9 | 仓库源码直读（grep/python 普查/形态/清单） |
| [108] | 静态 | 上帝文件拆分 B10 | 仓库源码直读（grep/python 普查/形态/清单） |
| [109] | 静态 | 上帝文件拆分 B11 | 仓库源码直读（grep/python 普查/形态/清单） |
| [110] | 静态 | 上帝文件拆分 B12 | 仓库源码直读（grep/python 普查/形态/清单） |
| [111] | 静态 | 上帝文件拆分 B13 | 仓库源码直读（grep/python 普查/形态/清单） |
| [112] | 静态 | 上帝文件拆分 B14 | 仓库源码直读（grep/python 普查/形态/清单） |
| [113] | 静态 | 图标集单源 | 仓库源码直读（grep/python 普查/形态/清单） |
| [114] | 静态 | image.item 注册面触发面改判 | 仓库源码直读（grep/python 普查/形态/清单） |
| [115] | 静态 | 桥腿回根见证口径 | 仓库源码直读（grep/python 普查/形态/清单） |
| [116] | 静态 | 搜索文本字重跟随系统 | 仓库源码直读（grep/python 普查/形态/清单） |
| [117] | 静态 | 首启静默与看门狗前台计时 | 仓库源码直读（grep/python 普查/形态/清单） |
| [118] | 静态 | 图片首入闪骨架根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [119] | 静态 | 音乐卡补拉谓词与状态迁移 | 仓库源码直读（grep/python 普查/形态/清单） |
| [120] | tree 环境 | 连删闪退根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [121] | 静态 | 撤销/重做应用链根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [122] | 静态 | 上帝文件拆分 B15 | 仓库源码直读（grep/python 普查/形态/清单） |
| [123] | 静态 | 上帝文件拆分 B16 | 仓库源码直读（grep/python 普查/形态/清单） |
| [124] | 静态 | Color hex 解析单源 | 仓库源码直读（grep/python 普查/形态/清单） |
| [125] | tree 环境 | 撤销步进同态跳步 + 三指手势单主 + 场景委托链量 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [126] | 静态 | 设置栈呈现形态 item 化 | 仓库源码直读（grep/python 普查/形态/清单） |
| [127] | 静态 | 全面排查批 α | 仓库源码直读（grep/python 普查/形态/清单） |
| [128] | 静态 | 全面排查批 β | 仓库源码直读（grep/python 普查/形态/清单） |
| [129] | 静态 | 全面排查批 γ | 仓库源码直读（grep/python 普查/形态/清单） |
| [130] | 静态 | 全面排查批 δ | 仓库源码直读（grep/python 普查/形态/清单） |
| [131] | 静态 | 全面排查批 ε | 仓库源码直读（grep/python 普查/形态/清单） |
| [132] | 静态 | 全面排查批 ε2 | 仓库源码直读（grep/python 普查/形态/清单） |
| [133] | 静态 | 搜索胶囊图标定高正方盒对齐 | 仓库源码直读（grep/python 普查/形态/清单） |
| [134] | 静态 | IT134 派生图磁盘层 + 预取有界并发 | 仓库源码直读（grep/python 普查/形态/清单） |
| [135] | 静态 | 权限页两项根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [136] | 静态 | 设置目的地注册直挂锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [137] | tree 环境 | 撤销载荷完整性 + 焦点不记账 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [138] | 静态 | 搜索胶囊图标与同面文本同喂一值 | 仓库源码直读（grep/python 普查/形态/清单） |
| [139] | 静态 | 头像长按门禁 + 手势页引导补齐 | 仓库源码直读（grep/python 普查/形态/清单） |
| [140] | 静态 | 天气状况/城市名进语言包 | 仓库源码直读（grep/python 普查/形态/清单） |
| [141] | tree 环境 | 单删闪退根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [142] | 静态 | 性能/数据四性审计 F1 | 仓库源码直读（grep/python 普查/形态/清单） |
| [143] | 静态 | 性能/数据四性审计 F2 | 仓库源码直读（grep/python 普查/形态/清单） |
| [144] | 静态 | 性能/数据四性审计 F3 | 仓库源码直读（grep/python 普查/形态/清单） |
| [145] | tree 环境 | 性能/数据四性审计 F4 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [146] | 静态 | 性能/数据四性审计 F5 | 仓库源码直读（grep/python 普查/形态/清单） |
| [147] | 静态 | 性能/数据四性审计 F6 | 仓库源码直读（grep/python 普查/形态/清单） |
| [148] | 静态 | 性能/数据四性审计 F7 | 仓库源码直读（grep/python 普查/形态/清单） |
| [149] | 静态 | 性能/数据四性审计 F10 | 仓库源码直读（grep/python 普查/形态/清单） |
| [150] | 静态 | 孤儿附件定删回收 | 仓库源码直读（grep/python 普查/形态/清单） |
| [151] | 静态 | 回收页 | 仓库源码直读（grep/python 普查/形态/清单） |
| [152] | 静态 | 桥腿回根驱动裁定 | 仓库源码直读（grep/python 普查/形态/清单） |
| [156] | 静态 | 三指提示条 | 仓库源码直读（grep/python 普查/形态/清单） |
| [157] | 静态 | 头像长按没反应根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [158] | tree 环境 | 重做落点真实路径根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [159] | 静态 | 单删闪退 0.9.81 复发根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [160] | 静态 | 回收页多选模式 | 仓库源码直读（grep/python 普查/形态/清单） |
| [161] | 静态 | 设置步 4 见证产线改判 | 仓库源码直读（grep/python 普查/形态/清单） |
| [162] | tree 环境 | QQ 音乐封面糊根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [163] | tree 环境 | 使用指南更新 + 老用户一次性刷新 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [164] | 静态 | 背景图片可选项方案 A | 仓库源码直读（grep/python 普查/形态/清单） |
| [165] | tree 环境 | 桥实况调度根治 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [166] | 静态 | 斜杠菜单新项渲染根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [167] | 静态 | 公式内容门控放宽 | 仓库源码直读（grep/python 普查/形态/清单） |
| [168] | 静态 | 背景满幅出血 | 仓库源码直读（grep/python 普查/形态/清单） |
| [169] | 静态 | 换图不立即生效根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [170] | tree 环境 | 背景模糊 + 自适应面纱 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [171] | 静态 | 背景承载重构 | 仓库源码直读（grep/python 普查/形态/清单） |
| [172] | 静态 | 场景附件卫生 | 仓库源码直读（grep/python 普查/形态/清单） |
| [173] | tree 环境 | 背景整面重构收官 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [174] | 静态 | 聚焦请求认领硬化 | 仓库源码直读（grep/python 普查/形态/清单） |
| [175] | 静态 | 换图即时生效根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [176] | 静态 | 公式渲染链判读面 + 认领确定性 + 快照看门狗 | 仓库源码直读（grep/python 普查/形态/清单） |
| [177] | tree 环境 | 实况活动全链排查收口 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [178] | 静态 | 会话驻留层 | 仓库源码直读（grep/python 普查/形态/清单） |
| [179] | 静态 | 首页滚动性能线 | 仓库源码直读（grep/python 普查/形态/清单） |
| [180] | 静态 | 行内公式呈现末环根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [181] | 静态 | 诊断覆盖普查锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [182] | 静态 | 场景量法定罪修正 | 仓库源码直读（grep/python 普查/形态/清单） |
| [183] | 静态 | 公式捕获层真机定罪与整机制再修 | 仓库源码直读（grep/python 普查/形态/清单） |
| [184] | 静态 | 诊断覆盖两缺口补齐 | 仓库源码直读（grep/python 普查/形态/清单） |
| [185] | 静态 | DA185 定界符自动闭合 | 仓库源码直读（grep/python 普查/形态/清单） |
| [186] | 静态 | 显式粗体形态单源收口锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [187] | 静态 | 滚动架构债三项根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [188] | 静态 | 首页封面专用桶/池 | 仓库源码直读（grep/python 普查/形态/清单） |
| [189] | tree 环境 | 公式成像链整替锁 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [190] | 静态 | RA190 roundtrip 窗口锚法与格表裁定 | 仓库源码直读（grep/python 普查/形态/清单） |
| [191] | 静态 | 编辑器聚焦竞态根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [192] | 静态 | 结转格首跑红裁定锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [193] | 静态 | 背景过渡闪白根治 | 仓库源码直读（grep/python 普查/形态/清单） |
| [194] | 静态 | 0.9.93 装机三格未决裁定锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [195] | 静态 | 0.9.94 装机三格未决裁定锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [196] | 静态 | 0.9.95 装机两格未决裁定锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [197] | 静态 | 语言即时刷新机制锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [198] | 静态 | 键值覆盖补全锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [199] | 静态 | 图文卡种子占位文走键锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [200] | 静态 | 工厂种子文走键第二批锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [201] | 静态 | 天气城市名区级解析 | 仓库源码直读（grep/python 普查/形态/清单） |
| [202] | 静态 | 新建过渡闪根治锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [203] | 静态 | 种子占位文可执行覆盖全锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [204] | 静态 | 天气位置名按语言覆盖 | 仓库源码直读（grep/python 普查/形态/清单） |
| [205] | 静态 | 媒体调度根治锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [206] | tree 环境 | 孤儿数据彻底回收治理 | 组内宿主 swiftc 抽段编译/运行（ios-native//opt/tc/PATH 三路探活） |
| [207] | 静态 | 媒体调度四维保障锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [208] | 静态 | 导入后演示篇回填根治锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [209] | 静态 | 派生盘失效同步锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [210] | 静态 | 内容变更收敛全类锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [211] | 静态 | 诊断决策层覆盖锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [212] | 静态 | 封面收敛链取证与诊断覆盖锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [213] | 静态 | 背景冷首入闪空根治锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [214] | 静态 | 种子集改判与空库播种锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [215] | 静态 | persist 前变异残余根治锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [216] | 静态 | 上帝文件第二轮拆分体量锁 | 仓库源码直读（grep/python 普查/形态/清单） |
| [217] | 静态 | 导出快照复刻保真 | 仓库源码直读（grep/python 普查/形态/清单） |

### 9.2 抽取机制（verify_ios.sh 本体零改动）

- 新增 `rust/apps/ios/app/verify_ios_static.sh`（入口）+ `verify_ios_static_extract.py`（抽取器）。抽取器以 verify_ios.sh 为单一真源，按组头逐字切片组装静态脚本（prologue 原文 + 静态组原文 + 静态面末门），**组内逻辑/判据逐字不动，verify_ios.sh 本体零 diff**——组版全量 verify 口径不变，CI 为增量防线非替代。
- 累计门行（`ALL PASS (incl …)` 批次终止行）非组内逻辑，切片时剔除、由静态面末门统一收口（fail 粘性口径不变，任一静态组红 → 末门 exit 1）。
- 共享赋值提升：`LANGDIR=../../web/lang`（[9] 段首纯源码路径字面、多个静态组消费）原文提升至静态面前置区；抽取器逐字校验该行在源文件实存，漂移即抽取失败。
- 防漂移守卫：抽取器内登记 ARTIFACT/TREE 分类清单 + 静态段代码行禁入令牌表（$IPA/$APPB/swiftc/xcrun//opt/tc/ios-native/macho-entitle/unzip/codesign/otool/Assets.car/__LINKEDIT/superblob）。新组带产物/工具链依赖而未登记分类 → 抽取即红并点名组号与令牌；清单登记不存在的组号同样即红。

### 9.3 实证账

- **工作区实跑（旧基线 ccaed8d5）**：静态入口首跑 849 ✓ / 1 ✗——唯一红为 [16] B16-15，定因 proven 为真缺陷（见 9.4）；去重在本线工作区先行验证后复跑 **850 ✓ / 0 ✗、STATIC ALL PASS、exit 0**（正式落码其后由组版线 52c99d29 完成、处置逐字一致，本线同内容笔撤下）。
- **新基线（52c99d29，0.9.106 组版后）复验**：抽取器对新版 verify_ios.sh（EX217 扩至 17 项等）零改动通过；净检出 worktree（CI 等价：无 build/ 产物、无本机工具链、仓外连接器不可达）实跑 **850 ✓ / 0 ✗、exit 0**，B16-24 腿面实读为 `legs=app/relay/dispatch/scope/hash/connector(absent, skipped)`——[16] 的连接器腿按其自身口径「路径可达时实读、不可达注记跳过」，CI 面确定性成立。本机工作区同基线实跑 849 ✓ / 1 ✗，唯一红同为 B16-24 连接器腿：仓外连接器已被并行量测线提前同步（ALLOWED 46 件含 metrics_open_settle / metrics_input_latency）、其 App 侧工具尚未合入本基线（44 件），属跨线在飞中间态、该腿按设计报警；其 App 侧合入后本地自动转绿，不在本线处置面（不改判据、不动他线文件）。
- **负对照五组**：① 运行级——首跑 B16-15 真缺陷即 STATIC FAIL / exit 1（断言面对真漂移有牙）；② 令牌守卫——向静态组 [1] 注入 `ls "$IPA"` 代码行，抽取失败并点名组号/令牌；③ 提升行漂移——改 LANGDIR 字面，抽取失败点名；④ 分类漏登记——自抽取器 TREE 清单摘 [24]，抽取失败点名 [24] 命中 ios-native；⑤ 判据面——净检出内改 build-app2.sh 版本串为 0.9.999，静态跑 [1] 即红「版本不一致」（已还原）。
- **CI 接入**：workflow 新增步骤 `verify ios static`（bridge manifest sync 后）；触发 paths 沿用既有 `rust/**`（app 目录在其内，Swift/脚本改动即触发）。本机静态跑约 190–320 秒（共享 VM 挤压口径），CI runner 预计显著更快（inferred）。

### 9.4 附带根治（静态首跑抓出的真缺陷）

中继 `bridge/relay/worker.js` 的 TOOLS 表中 export_probe 描述符**重复两份**（导出重写批一份 + 2026-12-03 晨中继修复笔 6bf08821 再补一份；后者只核了部署面清单、未察仓内已在位）。B16-15 的多重集对账（排序名单逐字相等 + 计数 44）因此恒红——此红在全量 verify 下同样成立，即现行 main 组版冒烟会撞。根治与本线同日由 0.9.106 组版线全量 verify 互证并落地（52c99d29：删重复保一、保留先入的完整描述版，集合口径不变、44 件；本线撤下同内容去重笔不重复落码）；check_manifest_sync 三方对账复绿、B16-15 随静态跑转绿。**留账**：线上中继仍在跑含重复项的旧部署文件（运行时按名建表、对外 44 件无可见差异），须以去重后 worker.js 重新部署中继使源/线上逐字一致——部署动作不在本线范围，报主线派单。

### 9.5 四维交代（本线变更面）

- 实时性：静态防线随每次 rust/** 推送/ PR 自动执行，不再依赖组版人工跑才暴露。
- 准确性：切片逐字原文 + 计数实测（187 段 / 850 ✓），无自比自生成（判据仍在原组内、抽取器只做选择与组装）。
- 完整性：分类清单全覆盖 217 组（嵌入子组随宿主登记）；新组带产物/工具链依赖而未登记分类即抽取红，不漏检、不静默跳过。
- 可靠性：守卫与负对照五组在案；组版全量 verify 不动，静态面失效不影响组版口径（入口独立、生成物为临时文件、trap 清理）。

---

## 附记 · tree 磁盘清理（2026-12-03 午间，多线并行构建耗盘处置）

**触发**：多线并行构建把 tree `/data`（20G）耗至约 2.0G 余量（90%），已影响兄弟线 smoke。按既有自决口径只清可再生内容，清理前逐项盘点归属与在跑依赖。

**清理账（实测 du/df）**

| 清理项 | 量 | 依据 |
|---|---|---|
| `/data/home/work/Moment/rust/target`（整树） | ≈3,112M | 已收口的 Web 导出同步线 worktree（分支 fix/web-export-sync）的 cargo 构建产物；盘点时无在跑构建以此为 out-dir（在跑构建在 /opt/work/Moment-218、Moment-export-rewrite 与 Moment-lru），源码与 .git 未动 |
| `/data/accord/target`（整树） | ≈503M | accord 源码仓的 cargo 构建树（2026-11-25 后未再动）；构建实际消费的是已安装副本 `~/ios-native/bin/accord`（在位实证），本树纯属可再生 |
| `/data/tmp` 内 2026-12-03 之前未动的测试临时目录（idbsplit-*/resil-*/旧 chromium/playwright 临时面等） | ≈481M | 过期测试留存；当日目录一律未碰（多线测试在跑） |

**结果**：`/data` 余量 2,069M → 6,058M（90% → 70%）；清后复核在跑构建进程 11 个如常、两处源码树完整。

**跳过并点名（未硬删）**

- `/data/home/work/` 下旧 release 验证克隆 Moment-release-0989…09100、moment-base、moment-merge（合计约 1.1G）：属源码克隆面，归属/后续用途不明，按口径跳过；如确认退役可再清。
- `/data/home/tc/sdks` 与 `tc/sdks-local` 各有一份 iPhoneOS27.2.sdk（各 ≈407M）：疑似重复，但工具链面归属未核清，跳过待核。
- `/data/home/.cache/ms-playwright`（≈542M）：兄弟线 Playwright 浏览器面，清之须重下载且会打断在跑测试，跳过。
- 在跑线 worktree（xcol-wt / metrics-wt / Moment-buildsplit / Moment-lru 本体）与 0.9.106 组版线工作区（/opt/work/Moment-export-rewrite）：全程未碰。
