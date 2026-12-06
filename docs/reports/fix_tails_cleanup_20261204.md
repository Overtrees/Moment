# 尾巴清零批：桥景 SI 步清理泄漏 + docs/user 三页英文版 + 索引评估截断补全（2026-12-04）

> 状态：证据层——三笔存量尾巴的同批清零账（定因、根治落点、清零证据）；现行口径以根目录规范与总索引分级为准。
> 依据：用户 2026-12-04 20:23 令「尾巴能一起就一起处理」。基点 release/0.9.115 尖（3124df38），分支 `fix/tails-cleanup-20261204`。

## 一、桥景 SI 步自建篇清理泄漏

### 定因（proven，代码普查 + 在案装机账）

- 泄漏点唯一：`MomentBridgeScenariosPerfSeed.swift` 的 `perfSearchIndexIncremental`（perf 景 SI 步）类二·新建——`lib.create()` 铸篇「增量新篇qx7」+ `lib.persist` 后**未登记**（不在 `ctx.fixtureIds`、不在 `UITestFixture` 名册）。
- 场景面铸篇点全普查共四处，其余三处（`createFixture` / `gcFixture` / `perfSeed`）均同点登记两件（名册 + fixtureIds）；SI 类二是唯一漏登记点。
- 泄漏形态 = **留篇**（活篇留在库内，非留待删）：引擎收尾的夹具清理漏斗（`BridgeScenarioFixtureCleanup`）只扫登记集，未登记篇不被删；终态仅靠单会话哈希对账事后降格 `hygiene_failed` 检出，篇本身不回收——0.9.107 装机实证 memoCount 8→9、libraryHash 漂移，靠人工经桥软删 + 定删收场（`verify_0.9.107_install_20261203.md` §六）。其后 0.9.108–0.9.110 发布账连版登记「线 G 1000 档 SI 补跑须先修场景 SI 步清理泄漏」，即本笔。

### 根治（单点、行为等价）

SI 步类二在 persist 后同点补登记两件 + 同式 Diag 记行（`SCENARIO fixture create id=…`，与 createFixture 同文）：

- `UITestFixture.register(tmp.id)` + `ctx.fixtureIds.append(tmp.id)`。
- 效果：run 收尾**无论成败**（ok / step_failed / run_timeout 均经 `finish → BridgeScenarioFixtureCleanup.run`）走既有漏斗定删并逐篇验净，残留升级 hygiene_failed——自建必自删、失败亦清，不新造第二条清理路。SI 步的四类审计行为、量测键、断言一字未动；tmp 排在种子夹具之后入册，`ctx.fixtureIds.first`（D2/D3 步取首夹具）指向不变。

### 防回归守（R51）

新增 **SI218-5**（`verify_ios.d/11-g200-g217.sh`，SI218 族）：SI 步段内 tmp 登记两件各恰一 + 全场景面总计数对账（铸篇点 4 = 登记点 register 4 / append 4，逐点同数——任一新铸篇点漏登记即计数分叉判红）+ 引擎收尾清理漏斗在位。负对照：本线以独立 harness 对修后树跑该段判绿、对摘除登记两行的扰动副本跑判红（见第四节验证账）。[218] 族纳入静态段抽取面归门禁治理线，本线未动抽取器。

### 清零证据

- 普查复跑：BSCENALL 铸篇点 4 / register 4 / append 4 逐点同数（修前 4/3/3，差恰在 SI 类二）。
- SI218-5 harness 正负对照双向成立（见第四节）。
- 真机复跑面（装机后 perf 景跑后 memoCount/待删数回基线、哈希守恒）归 0.9.116 发布 E2E 增量包点名执行，本线不冒充已跑。

## 二、docs/user 三小页英文版

### 缺面定准

`docs/user/` 三页（`guide.md` / `data-safety.md` / `troubleshooting.md`）此前仅中文版——2026-12-02 U5 线登记的未覆盖项 3（`fix_docs_user_pages_en_20261202.md` §五.3「三小页暂无英文版；如后续需要，按同结构补」）即本笔，无第四页缺面（目录内共三页）。

### 落点（按 README 中英对版体例）

- 新增 `docs/user/guide.en.md`、`docs/user/data-safety.en.md`、`docs/user/troubleshooting.en.md`：与中文版**逐节同构、逐项对应**（节序、条目数、平台差异标注、数值与入口路径逐项同值），不增删口径；内部互链指向英文同页，文首带中文版回链行。
- 中文三页各加一行 English 切换链（与英文版回链成对，中英互链同 README 对版形态）。
- `README.en.md` 入口收口：「Start here」三行改指英文版（去「(in Chinese)」注）、正文两处 guide 链接改指 `guide.en.md`。
- 索引与登记面对账：`docs/DOCS.md` §二用户向补三条英文版条目、头部盘点口径行「用户向 3 份」改 6 份；`DEVELOPMENT.md` 7.1 用户向登记「共五份」改八份并补三路径；`scripts/verify_docs.sh` D5 的 CUR_LAYER 与 USER_FACING 各补三页（形态二：无元信息块、无状态行——三页英文版按此写就）。

### 清零证据

- 三页英文版在位且与中文版逐节对账：guide 8 节 / data-safety 6 节 / troubleshooting 6 节，节题与条目一一对应（本线逐节核对）。
- `scripts/verify_docs.sh` 全绿（D1 链接 / D2 引用 / D3 §三生成一致性 / D4 / D5 结构——新三页以形态二在册受检），见第四节。

## 三、eval_docs_index_duplication_20261202.md 尾部截断补全

### 截断形态（字节级实证）

文件在 §一.4 第 1 条中途结束：正文止于「且最新 3 份报告（`audit_docs_optimization_20261202.md`、`fix_docs_redlines_handover_20261202.md`、`」，其后是字面落盘的截断标记 `...[truncated 4398 chars]`（无结尾换行）——§一.4 余项、方案节、结论节从未形成。

### 补全方式（原文不动 + 标注节追加）

按证据层「原文不删不改」体例，原文一字未动，文末追加「## 补全（2026-12-04）」节，三段：

1. **截断点与处置链**：第三份报告名不可考、明示不臆测；以在案记录（B1 落地报告 `fix_docs_index_generated_20261202.md`）为据登记处置链与未登记四份完整名单。
2. **当下实测复跑**：按原文头部方法行同口径（DOCS 条目解析 × 现行层 25 份正文入链、排除 DOCS 为来源与自链、只计 .md 链接）于 2026-12-04 亲跑——§一+§二软链接 18 条、§三 533 条与 `gen_docs_index.py --check` 逐字一致；类① 今值（PLATFORM 已脱孤、唯一零入链为 `docs/REGISTRY_CHECKLIST.md`、模块内 8 份仍零入链）；类② 入链 96 条分布；类③ 三类不一致的今值（数量漂移与未登记已结构性消除）。
3. **结论（补全）**：名录层重复已由 B1 生成化关闭；导航层同指重叠保留属设计；持续兜底仅零入链条目的索引登记保底。

### 清零证据

- 补全段所引每个数字均有本线复跑输出在案（普查脚本输出 + `gen_docs_index.py --check` 退出码 0）；不可考项（第三份名、原评估脚本实现细节）在补全段内逐处明示。
- 文档经 D5 状态标注检查仍在册（补全后 68 行，H1 与状态行未动）。

## 四、验证账

- `swiftc -parse` 改动 Swift 文件（MomentBridgeScenariosPerfSeed.swift）：过（见交付摘要实测行）。
- SI218-5 独立 harness：修后树判绿 / 摘除 SI 登记两行的扰动副本判红，双向成立。
- `python3 scripts/gen_docs_index.py` 重跑（本报告入册）+ `scripts/verify_docs.sh`：五项全绿（见交付摘要实测行）。
- `verify_ios_static.sh`：全绿（见交付摘要实测行）；合流门（verify_ios_merge_gate.sh）于提交后跑齐。
- 全量冒烟按合并跑口径归合流批，本线不跑。
