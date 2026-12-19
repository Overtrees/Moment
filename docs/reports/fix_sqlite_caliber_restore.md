# MOMENT_SQLITE 口径恢复（带旗标定案 + 新鲜度门）（2026-11-28）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_web_boot_perf_sqlite_default_20261208.md 取代


用户 2026-11-28 18:08 定案：恢复带旗标口径，按
audit_moment_sqlite_caliber.md 的 7 步安全清单走。本报告
记新鲜度门的取舍与实现、构建/部署对账、观察期计数重启
口径，以及给用户的真机首启盯行清单（第 5 步的交付形
态：盯行由用户在 iPhone 内置浏览器打开生产后经 Diag
判读，本报告不冒充已验）。

## 一、新鲜度门：取舍与实现

报告二选一取 **(a) 戳版本递增**，落点为「库纪元」
（library epoch）而非池改名，理由：

1. **池改名治不了搬运路径**：改名批 2 的 resolve 机器
   会把 sahpool 旧池的库字节级搬运进新池（migrate_
   pool），旧迁移戳原样跟随——换池名后旧库照样被直
   读。纪元门坐在唯一的判读点上（Worker
   migration_status → persist load_state），默认池 /
   指纹池 / 搬运池三种来源一律覆盖。
2. **与仓内既有机制同型**：normalize_version 升戳 +
   开库重归一就是「版本戳判旧 → 整库按新口径重处理」
   的先例；纪元门是同一形状用在迁移判读上。
3. **改动面最小且与批五零重叠**：只动 storage-worker
   （盖戳三面 + status 回报）与 persist.rs（load_
   state 一处判读）；不动 moment-storage、不动池机
   器。批五（fix/repay-patch-debt-5）触 web persist.
   rs 的是 B-9 fnv1a 复刻段（文件尾部纯函数区），本
   线改的是 sqlite::load_state 迁移编排段（文件中
   部），区域不重叠，合并顺序归主线。

实现（语义：任何恢复前建立的库必被判旧）：

- Worker meta `library_epoch`（常数 LIBRARY_EPOCH
  ="1"，无此 meta 的库即纪元 0）。判旧纯函数
  `library_epoch_stale(established, epoch)`：库已建
  立（migration_stamp 在位或 has_library=1）且纪元
  非现行（缺失/旧值/坏值同判）→ 旧。
- 三个全量写入面盖现行纪元，盖戳与写入同笔：
  cmd_migrate（replace_library 的 extra_meta 与
  migration_stamp 同事务）、cmd_import_library、
  cmd_save_sync（sync_library 是全量收敛，落盘后库
  内容即应用当前库，盖戳语义成立）。
- migration_status 回报新增 `epoch_stale`；done 语
  义不变（不让纪元门污染既有判读面）。
- persist load_state：epoch_stale 且 IDB 有存量 →
  force_migrate（与会话降级标记同一落点，两条强制
  理由分开记行：触发 `caliber gate: pre-restore
  library epoch stale, force re-migrate from idb`
  （warn），成功后 `caliber gate recovered: idb
  re-migrated to sqlite`）。强制重迁走既有 run_
  migration：IDB 存量先过归一/隔离、Worker
  replace 单事务换库 + 回读哈希对账——迁移完成前
  IDB 仍是真源，失败回退 IDB 直读（FallbackIdb），
  既有「硬失败降级只读 + 横幅」口径不回退。
- 绝不允许的两条路径都被堵死：① 旧库直读——判旧
  后 load_all 只在重迁完成后才走；② 对账向下收
  敛——重迁后 SQLite 内容即 IDB 当前态，冷启对账
  （SQLite 为准收敛 IDB 镜像）收敛的是同态两份，
  且迁移会话 SESSION_ALIGNED 跳过对账。
- 防御边：epoch_stale 而 IDB 无存量（无源可迁）→
  保留旧库直读 + warn 留痕（`caliber gate: library
  epoch stale but idb empty, keeping sqlite
  library`）。站点数据同清口径下 IDB 与 OPFS 同生
  同灭，此态不可达，仅防御。

## 二、测试与断言

- Worker 单测（宿主 cargo test，4 测全绿）：谓词矩
  阵；**夹具**「旧戳 SQLite 库（只有 migration_
  stamp、无纪元、内容冻结）+ 更新 IDB」——判旧 →
  按 cmd_migrate 同口径 replace 重迁 → 读到的必
  须是 IDB 新内容（新篇在、改题生效、冻结旧题不残
  留）、纪元盖现行、再判不旧；导入建立库（无戳、
  has_library）同判旧、全量收敛盖戳后不旧；全新
  库不判旧。负对照：谓词反转（== 现行才判旧）→ 3
  测恰红，复原全绿。
- verify_rustweb §15 新增口径恢复门锁：纪元常数/
  判旧函数/epoch_stale 回报在位、盖戳点位 ≥3、
  persist 触发行与恢复行在位、build.sh 旗标默认 1。
  （负对照见下文验证账。）
- 浏览器夹具（tree Chromium，probe_caliber_gate.
  mjs）：四段同 profile 接力构造真实分叉——默认
  构建造 IDB 存量 → 旧 sqlite 构建（9b2efd68ee）
  迁出旧戳库并导入 A → 默认构建把 IDB 推进到
  {A改题, B}（SQLite 冻结在 {A}）→ 新构建首启断
  言：gate 触发/migrate ok memos=2/恢复行/load
  source=sqlite memos=2、列表见 B 与 A 改题、不见
  A 旧题本体；二启无 gate 行、reconcile ok；末段
  默认构建再开，IDB 中 B 仍在（未被向下收敛）。
  结果：**ALL PASS（30 断言全绿，tree Chromium）**。
  P1 实测形态与设计一致：`pool resolved: default
  dir=.opfs-moment` → `migrate ok memos=1`（盖戳、
  无纪元）→ 导入 A；P3 段实测行：`caliber gate:
  pre-restore library epoch stale, force re-
  migrate from idb` → `migrate ok memos=2 hash=
  18073306165062020166` → `caliber gate recovered`
  → `load source=sqlite memos=2`；P3b `reconcile
  ok memos=2`；P4 IDB {A改题, B} 完好。
  夹具首跑曾因 P0 种子未落 IDB（种子只在内存）使
  P1 走指纹池+导入建库形态——该形态下 P3 门同样触
  发并全过（has_library 建立面亦被判旧，旁证覆盖）；
  夹具随后按上文形态修正为带戳库正形并复跑全绿。
- §15 口径锁负对照：同组 grep 对改前代码（main
  9ab0f2b）全数落空（0/0/0）、对本批代码全命中
  （13/3/1）——锁能红能绿。

## 三、文档与防呆收口

- WORKFLOW §3.9、CONTEXT.md 构建行、ARCHITECTURE.md
  构建图：旧名 MYNOTE_SQLITE 全改 MOMENT_SQLITE，
  口径统一为「生产恒带 MOMENT_SQLITE=1」。
- 机制防呆（不只文档约定）：build.sh 旗标默认翻
  1（SQLITE_BUILD="${MOMENT_SQLITE:-1}"），不带旗
  标须显式 MOMENT_SQLITE=0（仅本地调试、产物禁部
  署）；verify §15 锁此默认值。部署器（仓外
  moment-ab/tools/deploy_api.py）侧未加 dist 断言
  ——其为仓外工具、不属本分支版本面，建议主线后续
  给部署器加「dist 无 storage-worker 即拒部署」的
  守卫（本报告登记，不代劳）。

## 四、构建与部署对账

- 构建（tree，MOMENT_SQLITE=1 显式带旗标）：戳
  **ff075cf0a1**、AF **c0431ad3ef**、dist 7,182,328 B
  （归档实测）；主 wasm 4,215,642 B、storage-worker
  wasm 2,404,764 B，sw.js CORE 含三条 storage-
  worker 资产。
- verify_rustweb：**ALL PASS（164 ✓ / 0 ✗）**，含
  §15 口径恢复门锁与 dist 级 Worker 资产锁。首跑唯
  一红为 §8 主 wasm 体积预算（实测 4,215,642 B 超
  旧预算 4,211,959 B）：归因 = sqlite 构建自 0.9.63
  （实测 4,210,674 B）后未再出包，其间 Web 各批增
  长 + 本批门代码合计 +4,968 B，逐项可归因、非异
  常膨胀；按 §8 既有惯例续加 8 KiB（新预算
  4,220,151 B）并留归因注释，复跑全绿。
- 本机编译级自检：cargo check（wasm 目标、sqlite
  feature）绿；moment-web 宿主单测 3/3 绿；Worker
  单测 4/4 绿（见第二节）。
- 部署：归档 ff075cf0a1（干净 dist、无 key）→
  staging 注入天气双 key（指纹核对 qweather
  63f146dc / caiyun c0716145 与在案一致，只核指纹
  不读值；staging 用后 shred）→ Pages API 部署器
  上线（deployment 69c44f86.canopies-moment.
  pages.dev，production）→ verify_live：
  **LIVE == ARCHIVE**（线上戳与 wasm md5
  ff075cf0a1260a990379f31eaa24a0df 双一致）。
- 部署后 tree 浏览器生产冷启复测：首启应用就绪、
  Diag 见 `SQLITE backend mode=dual source=
  default`（带旗标风味已在生产生效；新 profile 无
  IDB 存量故池走 fp，属预期）；二启指纹 js/wasm
  传输全 0 B（immutable 缓存口径不回退；仅未指纹
  的 storage-worker/worker.js loader 按既有设计回
  源 300 B）。
- 附带发现（与本批无关、登记给主线）：发布金库的
  既有归档（如 09b75a3d2d）其 index.html 内含已注
  入的天气 key——与「归档无 key」的口径不符，系历
  史归档形态；本批归档已核干净（__APP_CONFIG__
  计数 0）。是否回溯清理旧归档归主线裁。

## 五、真机首启盯行清单（归用户/主线，本线未验）

部署后请用户在 iPhone 内置浏览器打开
https://canopies-moment.pages.dev 一次，导出 Diag
（救援面板/设置内诊断）看 SQLITE 段。按设备史分三
种期望形态：

**甲、有旧库的设备（2026-11-25~28 用过 Web 版）**——
应依次出现：
1. `SQLITE backend mode=dual source=default`（或
   source=stored/url）
2. `SQLITE pool resolved: default dir=.opfs-moment`
   （指纹池设备为 `pool resolved: fp hash=…`）
3. `SQLITE caliber gate: pre-restore library epoch
   stale, force re-migrate from idb`（warn 行，本
   部署的核心行）
4. `SQLITE migrate ok memos=N hash=H atts_idb=A Tms`
   ——N 必须等于打开前列表里的篇数（旧库冻结的旧数
   不作数，以打开前 IDB 态为准）
5. `SQLITE caliber gate recovered: idb re-migrated
   to sqlite`
6. `SQLITE idb mirror converged after migrate`
7. `SQLITE load source=sqlite memos=N`
   本次会话**不会**有 reconcile 行（迁移会话按设计
   跳过对账）；**第二次冷启**应见 `SQLITE reconcile
   ok memos=N`。

**乙、无旧库的设备（窗口期没用过/新设备）**：无
caliber gate 两行；有 IDB 存量时见常规 `migrate
ok` + `idb mirror converged after migrate` +
`load source=sqlite`；全新设备走种子、无 migrate
行属正常。

**丙、异常形态（见任一即回报主线）**：
- `migrate failed: …` 或 `migrate skipped: stock
  normalization validation failed, idb load`——本
  轮未迁成（应用以 IDB 数据打开，不丢数据；下次冷
  启会重试，仍需排查归一失败原因）。
- 第二次冷启出现 `reconcile drift put=X del=Y`
  且数值大、或 `reconcile fail`——两库未同态。
- `backend unavailable, readonly fallback`（降级
  只读横幅）或 `session idb fallback`——存储不可
  用类，与本门无关但同属 SQLITE 段异常。
- 篇数对不上：migrate ok / load source 的 memos
  与打开前列表篇数不一致，或打开后发现 11-28 之后
  的编辑不见了——立即停用 Web 版并回报（救援面板
  可切 idb 兼容模式：设置 localStorage
  moment_backend_v1=idb 或 ?backend=idb 回滚，不需
  重新部署）。

## 六、观察期计数重启口径

自本次部署日起，冷启对账计数（Diag 的 SQLITE
reconcile ok/drift/fail 行）**重新累计**：11-25~28
旧窗口约 3 天的计数不计入退出判据（无设备端累计
器、旧计数只存于设备 Diag 环、且序列已被默认构建
部署中断，见对账报告第二节）。出口判据不变（≥14
天且 ≥30 次冷启对账全等/漂移可解释、零降级行），
14 天自部署日顺延：**2026-11-28 部署 → 最早
2026-12-12 满 14 天**（以实际部署日期为准，下文
部署对账落定后同步）。
