# 种子集改判落地（fix_seed_set_first_memo_removed_20261202）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

用户 2026-12-02 裁定：种子集去掉《第一篇备忘》，其余 6 篇保留（《使用指南》《周末看展记录》《装修踩坑清单》《好用的工具网站》《读书笔记｜设计的觉醒》《最近在听的歌》）；播种触发 = **首次启动或空库时自动播种**。本线落码 + 机制断言 + 编译级自检；Web 部署与原生出包随下一批，本线不单独部署/出包。

## 1. 改前盘点（通读结论）

- **种子集双端原本不同集**：原生 7 篇 = 基础集 `seedMemos`（guide《使用指南》+ welcome《第一篇备忘》）+ `demoSeedMemos` 5 条；Web `sample_data_at` 本就只有 6 篇（demo_guide + demo 5 条，**从未含 welcome**）。本裁落点：原生删 welcome 后双端同集 6 篇。
- **触发旧形态**：原生三支——空库且未收口（`memoCount == 0 && !seedMarker(demoBackfillKey)`）首灌、非空未收口走存量补入（`backfillDemoSeeds`）/首灌未竟修复（`backfillAllSeeds`）；Web 加载面按 `seed_demo_backfilled` 字段/旧设备标记三路判定、非空缺 demo 时 `seed_demo_backfill` 按 id 补入、空库明确不补。
- **[208] 衔接**：[208] 根治的是「判定证据存库外、导入替换库被误判回填」，其收口居所机制（core 字段 / SQLite meta / IDB 信封三居所、swap 同事务收口、标记收编）**全部保留不动**；被本裁 supersede 的只有两条触发语义——① [208] 为关「空库洞」加的 settled 空库门控（已收口的空库保持空）；② 2026-11-29 的存量一次性补入（含 E-6 修复支）。本裁口径：触发只认库内**备忘记录数**——为零即播、非空绝不播。导入非空库零回填自此由触发面本身保证（判定不再读任何标记）；导入空备份按本裁明示播种。

## 2. 落码

### 原生（rust/apps/ios/app/MomentLibrary.swift）
- `seedMemos` 删 welcome 条目，基础种子只余 guide；段后注记改判与存量口径（存量库中已有的 welcome 篇是普通备忘、不动）。
- load 首灌支条件改判 `memoCount == 0` 单条（摘收口门控）；成功后落双标 + 新增 Diag 记行 `SEED plant empty library count=6`；逐篇容错与 incomplete 旗记账保留（旗的修复面退役，仅余 gate 呈报与记账，文档已改判）。
- 非空补入支整支删除；`backfillDemoSeeds` / `backfillAllSeeds` 两函数确认零消费方后删除（尾巴清零）；`baseSeedIds`/`seedIncompleteKey`/`demoBackfillKey` 文档同步改判（触发注记：当年「导入空库被首灌」自本裁起为预期行为）。
- SEED gate 决策行保留（count/marker/incomplete/readonly 逐趟呈报），注释改判为「播与不播可审计」。

### Web（rust/apps/web/src/main.rs）
- 种子集本体 `sample_data_at` 不动（本就 6 篇、无 welcome）。
- `seed_demo_backfill` + `DEMO_SEED_IDS` 退役，替换为纯函数 `plant_seed_if_empty`：记录为零 → 以同刻种子整集替换 memos + 落收口记账字段；非空逐值不碰。回收页待删篇仍是记录——全数待删不算空库、不重播（测试锁定）。
- 加载判定点重写：旧设备标记与判定脱钩、在位即退役清理；新增决策记行 `seed gate memos=<n> settled=<bool>` 与播种记行 `seed planted (empty library, 6 memos)`；写回收敛条件以 `seed_planted` 替换旧 `demo_backfilled/demo_stamp_pending`。
- 旧测试模块 `seed_backfill_tests` 替换为 `seed_plant_tests`（见 §3）。

### 探针与登记
- `tests/probe_demo_backfill_import.mjs` 改判四例：A 导入非空零回填（原例不变，含信封收口戳断言）；B 非空零播种（旧「恰补一次」正对照改判为负对照——旧形态在此恰红）；C 标记脱钩（旧标记在位仍零回填 + 退役断言，收口戳过户断言随判定脱钩摘除）；D 新增空库播种（IDB 直写空存量 → 种子 6 篇整集落入 + 播后信封记账 + 再冷启不变）。TESTING.md 登记行同步改判。

### verify 锁改判（判据随裁定等强迁移，均带沿革注）
- **[214] SEED214 新增**：双端种子集恰 6（welcome/《第一篇备忘》零残留）+ 原生触发形态（`memoCount == 0` 单条件、无 seedMarker 门控）+ Web plant 单点/旧补入零残留 + gate/planted 记行 + 探针 B/D 锚；已登记入最终 ALL PASS 清单（[65]–[214]）。
- **SD97-1/4 改判**：guide 恰一 + welcome 零残留；补入/修复零残留、标记落点 2→1、demoSeedMemos 调用 3→1、旧补入 Diag 零残留 + 播种 Diag 在位。
- **AU127-3/4 改判**：backfill 两函数由「均走 parseStrict」改判零残留；欠账旗触碰由读 2/写 1/清 1 改判读 1/写 1/清 0；backfillAllSeeds 定义/调用改判各 0。
- **GR163-4 改判**：welcome 段由「未动」改判种子集内零残留（guide 内容锁不变）。
- **LW117 改指**：load 工作 token 由 `backfillDemoSeeds(` 改指 `SEED plant empty library`（同点同序、锁意图不变）。
- **[208] DB208 不动**：居所/收口/契约机制全保留；仅组头探针例述更新为改判后四例。DB208-5 仍绿（Web 加载面保留 `parsed.seed_demo_backfilled` 引用——gate 记行——与旧键零写入/退役删除形态）。

## 3. 机制断言与实测账（本机，2026-12-02）

- **cargo**：`cargo test -p moment-web` 117 测全绿，含新 `seed_plant_tests` 四测——种子集恰 6 篇 id/标题逐项锁 + 无《第一篇备忘》/welcome（回潮负对照）；空库整集播种且与同刻种子逐值一致 + 幂等；非空存量（缺全部 demo 且字段未落）逐值不变；全数待删不算空库。既有 `seed_tests` 金标不变全绿。`cargo test --workspace` 全绿（exit 0）。`cargo check -p moment-web --target wasm32-unknown-unknown --features sqlite-backend` 过。
- **Swift 真类型检**：以 build-app2.sh 原参数（Swift 6.4.2 / iPhoneOS 27.2 SDK / module MomentMain）对 `MomentLibrary.swift` 做 primary 真编译（其余全源 + bindings 为次级输入），exit 0、零 error、产出 .o。
- **verify 段实跑**：SD97 / AU127 / GR163 / LW117 / SEED214 五段 python 本机逐条实跑全过；**负对照实证**——把 welcome 条目回注种子集副本，SD97/SEED214/GR163 三组恰红且点名（welcome residue / first-memo title residue）。verify_rustweb.sh ALL PASS。全量 verify_ios.sh（含产物面）随下一批组版在常规冒烟机位整跑。
- **探针**：probe_demo_backfill_import 四例已按新口径改写，本线未部署故未实跑（随 Web 下一批部署后在常规机位跑，判读序见 §5）。

## 4. 数据四维交代（AGENTS.md 红线第 7 条）

- **实时性**：播种在加载单点同步判定（记录数即当前库真值），Web 写回与数据同载荷、原生逐篇 upsert 同趟完成，无异步窗口。
- **准确性**：判定证据收敛为库内容本身（记录数），无库外标记参与判定——[208] 的「旧库证据判新库」面自此结构性消亡；收口字段退为记账、不再喂判定。
- **完整性**：非空库零插入（导入库恰为备份内容、用户改过的存量逐值不碰）；空库整集恰 6 篇不多不少（集锁 + 探针 D）；存量 welcome 篇不删不动（数据主权）。
- **可靠性**：播种整集构造天然幂等（Web 写回失败下轮重播、原生逐篇容错 + 失败记账 Diag）；判定全程有账——双端 gate 决策行逐趟记输入、播种事件记行，MCP 桥 `diag:SEED` 面可检索（[211] 覆盖登记的 SEED gate 锚不变）。

## 5. 明示后果与判读序（随下一批）

- **明示后果（本裁）**：用户删光全部备忘（逐篇定删至记录为零）后重启 → 整集重播；导入空备份 → 播种；全数软删（都在回收页）不触发（记录仍在）。
- **Web（部署后）**：探针四例全过（A/B/C/D）；生产面 Diag 抽查 `seed gate` 行在位。
- **原生（出包装机后）**：① 全新安装首启恰 6 篇、无《第一篇备忘》；② 导入非空备份冷启篇集恰为备份集；③ 导入空备份/删光定删后冷启整集重播（Diag 有 `SEED plant empty library count=6`）；④ 存量升级首启：已有 welcome 篇保留不动、非空零播种（Diag 无 plant 行）。
- **留账**：Web 诊断合流线在途——本线新增 Diag 字面两条（`seed gate memos=`、`seed planted (empty library, 6 memos)`）、退役一条（`seed demo backfilled (… memos)`），合流时请其 manifest 侧对齐（verify_rustweb 现行口径下无冲突、全绿）。

## 6. Web 单独部署账（2026-12-02，用户裁定不等下一批）

种子改判的 Web 面原在 main（4e3208db），生产分支 feat/web-splash-rust-page 的岔口（a1a41963，2026-12-01 06:39）早于其依赖的 [208] 机制（ca15779f，同日 10:41），故部署前先垫依赖栈、再合改判面，两笔移植提交：

- d318cc8e：[208] 非 iOS 面移植——core `seed_demo_backfilled` 字段、storage meta 居所、storage-worker 桥接、web idb/settings/recycle 同行收口、探针 probe_demo_backfill_import 新建；iOS 面（MomentLibrary.swift / verify_ios.sh / UniFFI bindings）不合，原生线自有同名机制。
- 00c8cc3d：种子改判 Web 面移植——main.rs 与 4e3208db 逐字一致、探针改判四例（§5 口径）、TESTING 登记改判；§54 普查 manifest 补登：boot-nav 行加 `seed gate memos={} settled={}` 与 `seed planted (empty library, 6 memos)` 两锚并注明行为面检测为探针四例（退役字面 `seed demo backfilled` 从未在 manifest 登记，无须摘除）。

验证账：cargo test 全绿（moment-web 119、moment-core / moment-storage / moment-ffi 各套件 0 failed，seed_plant_tests 三测与 seed_tests 金标在内）；verify_rustweb.sh 全绿（§54 对账 44 条含新补登两锚）；生产构建 wasm 4,408,537 B（§8 预算 4,409,625 内）。探针四例对新 dist 实跑（无头 Chromium / Playwright，生产同型 COOP/COEP 服务头）：A 导入非空零回填 + 信封带收口戳 ✓ / B 非空零播种 + 再冷启幂等 ✓ / C 标记脱钩零回填 + 旧标记退役（回读 null）✓ / D 空库播种 6 篇整集 + 收口记账 + 再冷启零重播 ✓——ALL PASS。注记：首轮实跑曾因探针目标端口被无关遗留服务占用而打在旧 dist 上、四例半红，换端口并先验服务根 sw.js 版本戳后复跑全绿——量测面教训：跑探针前先验被测 dist 的版本戳在位。

部署账：新戳 **6d35c82883**（归档 vault releases/6d35c82883，wasm md5 6d35c8288304f9a3d04ea3d246c66113）；staging 自线上现行 index 单进程提取 `__APP_CONFIG__` 注入块注入新 dist（双 key 长度 32/16、指纹与登记值吻合、注入后线上 index 复核 `__APP_CONFIG__` 恰 1 处）；deploy_api 部署至 canopies-moment（production，部署子域 7f9fb7f1.canopies-moment.pages.dev）；verify_live 主域 + 部署子域双 LIVE == ARCHIVE。线上 Diag 抽查：全新 profile 经 UI 真导入无戳夹具包后重载，Diag 实读 `APP seed gate memos=2 settled=true`（判定记行在位、导入强制收口在生产端到端成立；同趟 `seed guide refresh skipped: guide not in library`、`seed pin swap skipped: preconditions unmet` 两守卫跳过行同读）。
