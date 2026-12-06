# 种子 demo 5 条补齐（feat_seed_demo_backfill）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 立项：用户指示把原版内置示例备忘 5 条也补进现行种子集
（源数据唯一事实源 = 原版归档 `src/app/demo-memos.js` 的
`buildBuiltinMemos()`）。本批落码 + 本机编译级自检，不出包不推送。

## 一、前提更正（通读现行种子构造后实证，与任务书设想有出入）

1. **Web 种子集早已含 demo 5 条**。`sample_data_at`（rust/apps/web/
   src/main.rs）自 2026-11-21「种子换原版示例集」起就是 6 篇
   （demo_guide + demo_exhibit/home/tools/book/music），且
   `seed_tests` 金标对 6 篇全量逐值锁。真正的缺口只在原生侧；
   Web 侧本批只补「存量补入」，种子本体零改动。
2. **原生现有 2 条是另一套**：`seedMemos` = guide《使用指南》+
   welcome《第一篇备忘》，是原生阶段 2 首版欢迎集，与 Web 的
   demo_guide 不是同一篇（id、内容均不同）。本批不动既有两篇，
   只加 5 条。
3. **高亮的现行模型口径就是字面 `==`**。core `inline_editor` 规
   范明文：格式全部以字面标记住在字符串里，高亮 `==…==` 原样透
   传，渲染侧 `split_highlight` 切 `<mark>`；模型没有结构化的
   highlight 标记字段（bold/italic 等 bool 字段之外）。原版数据
   与 Web 种子 de2 均为字面 `==`。本批按现行模型落字面 `==`；
   若改结构化标记，将同时与原版数据、金标等价、编辑口径三面
   冲突，故不从任务书括注的设想。

## 二、落点

### Web（rust/apps/web/src/main.rs，一笔）

- `seed_demo_backfill(data, now) -> usize`：非空库时，把参照种
  子（以加载时刻构造，相对分布 0/−1/−3/−7/−14 天）中缺失的
  demo 篇按 id 补入。只按 id 判存：已存在（含用户改过、含待删
  标记）逐字不碰；空库不补（首启播种自有全集）。
- 一次性标记 `moment_seed_demo_backfill_v1`（localStorage，与
  原生同名键各存各的）：load 处 pin_swap 相邻接线——标记未落
  才查；插入 0 条即刻落标记（状态本已在盘）；插入 >0 并入既有
  写回收敛条件，**写回成功后才落标记**，失败下轮重试。
- `seed_backfill_tests` 5 测（见断言账）。种子本体与金标零改动。

### 原生（MomentApp.swift + verify_ios.sh，一笔）

- `Clock.iso(_:)`：任意时刻 ISO 串助手，与 isoNow 共用共享
  formatter 与锁（单点）。
- `Library.demoSeedIds` / `demoSeedMemos(now:)`：5 条 JSON 按写
  入时刻生成，created=updated、相对偏移同 Web 口径；内容逐字
  以原版为准，块 id 与 Web 种子同名（de/dh/dt/db/dm）；
  musicCard 的 meta 恒 null、status 恒 loading、url 逐字保留。
- `Library.backfillDemoSeeds(lib:now:)`：存量按 id 缺失才插，
  返回插入数。
- `load()` 接线：空库播种在 guide/welcome 后续写 demo 5 条并
  同置补入标记；非空库且标记未落时守卫补入（writeBlocked
  双保险与种子同口径），插入 >0 落 Diag 行
  `SEED demo backfill inserted=N`，补入完成（无抛错）后落
  UserDefaults 标记。
- verify_ios：I5 普查 FUNC_SPANS 登记 `demoSeedMemos` 函数体
  豁免（种子示例生成、数据面，与 seedMemos 声明域同类）；新
  增 [97] SD97 组（组号沿革：[96] 为上帝文件拆分 B2 预留
  GS96，本组取 [97]）。

### 置顶口径

demo_home 原版 pinned=true，但 2026-11-25 pin-guide 定案「种子
置顶只留使用指南、原置顶种子取消置顶」——本批两端均以
pinned=false 入集（Web 种子本体原本即 false），不推翻定案。

## 三、一次性语义为何用标记（与 pin-swap 先例的异同）

seed_pin_swap 靠「互换后状态不再满足触发条件」实现无标记幂
等；插入型补入没有可自止的状态——无标记则用户日后删掉某条
demo 会被逐启复活，违数据主权。故用一次性标记承载，并以
落标记时机避开 2026-11-24 故障形态（那次是标记在归一函数内
先行落、写回在其后被打断）：本批标记严格后于数据写（Web =
save_backup_full 成功后；原生 = upsert 全部完成无抛错后），
失败不落、下次启动重试，重试按 id 判存天然幂等。

## 四、等价核验

- 原生 JSON 模板经脚本抽取、去插值后逐个 JSON 解析，与原版
  demo-memos.js 逐项对（id/标题/pinned/时间戳偏移/每块
  type+attrs+文本/musicCard url+meta+status）：全等。
- Web 补入篇与种子原形逐值一致由 `backfill_inserts_all_five`
  锁（补入后全库序列化值 == 同刻 sample_data_at）。

## 五、断言账

- Rust：moment-web 全量 95 测绿，其中新增 seed_backfill_tests
  5 测——全补+幂等（再跑 0 条）、负对照三件（已存在被改不覆
  盖 / 待删算在册不重插 / 同名不同 id 不算数、只认 id）、空
  库不补。既有金标与 pin 测试 8 测原样全过。
- verify_ios：新增 SD97 一组 4 项（既有种子守恒 / demo 集
  id·标题·url·meta·status·恒不置顶 / 相对偏移五点 + Clock.iso
  恰一 / 补入判存·标记两落点·Diag 接线）。负对照：SD97 对基
  线（af9fb97）MomentApp.swift 全项红、worktree 全绿。
- verify_ios 全量对账：worktree 805 ✓ / 6 ✗，基线（主仓，
  含 0.9.74 构建产物）814 ✓ / 0 ✗；✓ 集 diff 显示 worktree
  仅多 SD97 一项、少 10 项全为产物依赖（ipa/Assets.car/开屏
  向量/产物语言包/可执行/天气注入/SG49-4 样本——新 worktree
  无 build 产物，其中 6 项报 ✗、4 项条件跳过），源级零翻红；
  I5 全量 CJK 门在登记后绿。
- Swift 仅过 `swiftc -parse`（语法级）；全量真编译留组版冒烟
  （出包门禁 smoke_ios.sh），与本机编译级自检口径一致。
