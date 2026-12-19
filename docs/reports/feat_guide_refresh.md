# feat_guide_refresh —— 使用指南更新 + 老用户一次性刷新落地报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 立项：用户 2026-11-30 指出内置「使用指南」笔记疑似过期，主线实读坐实后用户拍板「派线更新指南（含老用户刷新）」——新装种新版、存量库一次性刷新（未改过才换、改过/删掉绝不碰）。
- 分支：`feat/guide-refresh`（worktree `~/workspace/Moment-guide-refresh`），基线 main `1944d80`（0.9.82）。不推送、不出包，随 0.9.83 组版合流。

## 一、现状定界

### 原生种子 guide（过期，proven）
`MomentLibrary.swift` 的 `seedMemos` 首篇（id `guide`、pinned、2026-11-26 阶段 2 首版文案，共 5 块）：
- g2「导入导出在后续轮」——备份导出/导入早已上线（假陈述）；
- g5「图片、附件等非文本块本版先只读占位，后续轮补齐」——早已全可编辑（假陈述）；
- g3「下拉外手势都已接」等为首版验收口吻；
- 对回收页、加图门禁、三指撤销/重做与快捷条、头像长按、现行设置结构、图片页缩放/GIF、双栏只字未提。

### welcome 篇（普查，无过期，不改）
「点右上角 + 新建一篇，或点开这篇直接改。所有修改自动保存。」——逐项仍与现行行为一致，按任务口径不动（GR163-4 锁其原文在位）。

### 种子语言机制（照现行办）
原生种子恒为 zh 单份（guide/welcome/demo 皆然），不随 App 语言变——新版指南沿此机制仍为 zh 单份，不另立多语种子面。

### Web 对照审计（逐条核对，结论：无过期陈述，本批不改，见第六节）
Web 种子 guide 在 `rust/apps/web/src/main.rs` 的 `sample_data_at`（id `demo_guide`、置顶、手势演示体，12 块）：
- dg3「删除后 8 秒内，点底部提示里的撤销可以恢复」——**Web 生产仍是窗模型**（`UNDO_WINDOW_MS = 8_000` 在位、Web 无回收页），此句对 Web 仍为真；
- dg5 长按拖拽、dg8 斜杠插入、dg10 双栏开关（编辑页菜单）、dg12 搜索胶囊 + 设置 ZIP 备份——逐条与 Web 现行代码相符；
- 结论：Web guide 无假陈述，与原生「整篇过期」不同质，不属同一更新面。

## 二、新版指南（原生）

体裁沿现行种子形态（标题 + 段落 + todo 试一试），5 块 → 15 块（g1–g15），标题/置顶/种子位不变，种子时间戳改 2026-11-30。新旧对照（旧块 → 新覆盖）：

| 旧块（已退役） | 新版对应 |
|---|---|
| g1 欢迎来到此刻（原生版） | g1 欢迎来到此刻 + g2 定位（边看边试、自动保存、数据只在本机） |
| g2 阶段 2 首版/导入导出在后续轮（假） | g15 备份 ZIP 导出/导入（现行真陈述） |
| g3 列表已接（首版口吻） | g13–g15 首页（日期分组、搜索胶囊、头像长按）与设置（文字大小跟随系统+App 选档、语言、双栏） |
| g4 拼音组字与长按拖块 | g4 todo 试拼音 + g5 斜杠插入/长按拖拽排序（编辑块长按=选字） |
| g5 非文本块只读占位（假） | g8–g9 图片与卡片全可编辑（加图门禁、图片页缩放/GIF） |
| （无） | g6–g7 三指撤销/重做 + 三指点按快捷条 + 重做光标回文末 |
| （无） | g10–g12 删除进回收页（恢复/彻底删除+附件回收、toast 撤销、多选批量） |

覆盖面与任务清单逐项对账：编辑（组字/块编辑/拖拽）✓、加图门禁（长按进编辑态、空态原话「长按编辑添加」）✓、三指撤销/重做与快捷条 ✓、回收页（含 0.9.83 同版落地的多选模式，按 feat_recycle_multiselect.md 口径：右上编辑钮进多选、左上全选、批量恢复/彻底删除）✓、头像长按换图（g14 todo）✓、首页（分组/搜索/置顶）✓、设置结构（外观：文字大小/语言；数据：备份、回收页；双栏）✓、图片页（缩放/GIF）✓。篇幅克制：每块一至两句。

## 三、老用户刷新机制（用户拍板口径）

落点全在 `MomentLibrary.swift` 种子面（与 backfill 同域同形）：

- **触发**：`load()` 种子链之后、reload 之前独立一支——存量库（memoCount > 0）且标记 `moment_guide_refresh_v1` 未落且非只读态（`writeBlocked("seed")` 守卫）才跑；只读态跳过且不落标记，下次可写启动重试。
- **新装**：首灌全成时与 demoBackfillKey 同落刷新标记（指南生而现行版，刷新支永不触及本库）。
- **判据**（纯函数 `guideRefreshVerdict`，与判据常量同置于 `GUIDE-REFRESH-PURE` 段、只依赖 Foundation）：库内 guide 的 doc 与**旧种子 doc 规范等价**（键排序规范 JSON 逐字节等价，与桥 docHash 同口径；core 回读键序漂移不影响）→ `refreshed`；缺篇或**待删中**（在回收页里，用户已表态）→ `absent`；与现行种子等价 → `current`（首灌未竟修复支补入现行版等防御态，无动作）；其余 → `skipped-edited`。
- **执行**（仅 refreshed）：以库内 raw 为底只换 `doc` 与 `updatedAt`（`persistDeletionMark` 同形；updatedAt 取 `Clock.isoNow()` 与 persist 同口径）——id/title/pinned/createdAt 及未建模字段逐字不动。旧种子整篇以 `legacyGuideSeedJson` 常量留作参照系，只读、永不播种。
- **Diag**：三态（+current）各一行 `SEED guide refresh state=<verdict>`；执行失败另行 `SEED guide refresh failed:`（error）。
- **失败口径**：解析失败抛错中止（E-7 先例）——调用方不落标记、不拦加载，下次启动重试；标记仅在执行面无抛错后落（一次性：落后再启不跑）。

## 四、verify 改判账

- **新组 [163] GR163**（组号沿革：本组在线内自编 [161] GR161；0.9.83 组版按合流序顺延改判 [163] GR163——[160] 归回收多选 RM160、[161] 归 SW161、[162] 归 QC162，锁值/判据不动）：
  - GR163-1 表驱动（RC158 同形抽段独立编译实跑）：纯段 + 现行种子 guide 本体喂入——三态 + current + 键序鲁棒 + 内容基线（旧 5 块/新 15 块、关键行为词齐、过期词零残留、新旧规范不等价）；
  - GR163-2 接线锁：标记键定义恰一、`forKey: Self.guideRefreshKey` 恰 3（门读一 + 落标二）、执行调用恰一、load 段序（门→执行→落标）、首灌段双标同落、只读守卫在位；
  - GR163-3 执行面锁：待删同判 absent 判据在位、raw 为底只换 doc/updatedAt、`memo["title"|"pinned"|"createdAt"]` 零写、Diag 行恰一、parseStrict 中止面在位；
  - GR163-4 内容锁：四态字面齐、新版 guide 关键行为词在位/过期词（含「欢迎来到此刻（原生版）」）零残留、旧参照常量真实性（旧词在参照内在位）、welcome 原文未动。
- **I5 CJK 门改判（注沿革）**：首跑新红一条——`legacyGuideSeedJson` 的 CJK 字面量未归类。该门按段归类（seedMemos 声明段内恒归类），参照常量与 seedMemos 同为种子数据字面量（判据参照系、非 UI 文案），故登记其声明段同面归类：新增 `decl_string_span` 助手 + 在 MomentLibrary.swift 面登记 `legacyGuideSeedJson` 段，门头注释同步注沿革。口径不变（段内恒归类、段外不豁免）；该门对本字面量的咬合已由首跑实证（改判前恰红此一条）。
- **SD97 不动**：seedMemos 段内 `"id":"guide"`/`"id":"welcome"` 各恰一仍成立（参照常量在段外）；demoBackfillKey 落标计数、demoSeedMemos 调用计数均未触。
- 末行 ALL PASS 清单补 [163]（组版改判后席位）。

## 五、验证结果

- **verify_ios.sh 本机双跑对账**（本线 vs pristine 1944d80）：基线 940 ✓ / 6 ✗ → 本线 **944 ✓ / 6 ✗**；红集逐字同集（ipa 不存在 / Assets.car / 开屏双 json / 产物语言包 / SG49-4，皆本机无产物环境红）；绿集 diff 恰 +GR163 四条。零新红。
- **cargo +1.99.0 test --workspace**：**293 passed / 0 failed**（与基线同数；本线零 Rust 改动，Web 种子金标 `seed_matches_legacy_json_shape` 等全绿）。
- **verify_rustweb 未跑（不涉入）**：本线零 Web 代码改动（git diff 仅 MomentLibrary.swift + verify_ios.sh），§8 输入不变；Web 种子由 cargo 金标守绿。
- **swiftc -parse**：MomentLibrary.swift 过（类型级检查随组版 tree 冒烟构建段）。
- **负对照三件恰红、还原复绿**：
  1. 纯段 verdict 首个 `return "refreshed"` 变异为 skipped-edited → 表驱动恰红 2（untouched->refreshed / keyorder-robust），还原 PASS；
  2. 执行面回植 `memo["title"]` 写 → GR163 静态锁恰红 `surgical breach`；
  3. 新版 guide 标题回植旧词「欢迎来到此刻（原生版）」→ 恰红 `guide stale`。

## 六、Web 分账

- **未改**：种子文案、sample_data_at、金标测试、pin_swap/backfill 机制全未动。
- **理由**：① 审计逐条无假陈述（第一节），不满足任务「同样过期」的同步更新条件；② 爆炸半径实证——`seed_pin_swap` 以「存量 guide 与现行种子逐值一致」为触发前提，改种子文案会使全部存量 Web 用户的 guide 脱离种子形（互换虽已自止、功能无损，但 `tests/probe_pin_guide.mjs` 的 B 例前提随之失效），为无假陈述的文案付此代价不合红线；③ Web guide 的两处「未提」（图片页缩放、加图门禁）属可发现性增益而非过期纠错，如用户要补，另立小批并同步评估 pin_swap 前提与探针。
- Web 存量用户指南不刷新的口径与原生不同源：原生刷新系用户本轮明确拍板（含老用户刷新）且原生 guide 含假陈述；Web 无此前提。

## 七、装机目检格（随 0.9.83 组版在真机执行）

- **新装首启**：置顶 guide 为新版 15 块，标题「使用指南」，g4/g14 两条 todo 可勾选试用；Diag 无 `SEED guide refresh` 行（新装不跑刷新支）。
- **老库升级（未改过指南）**：首启后 guide 原地换新版（id/置顶/创建时间不变、列表位置不跳），Diag 落 `SEED guide refresh state=refreshed` 恰一行；二启无新行（标记一次性）。
- **老库升级（改过指南）**：随便改过一字的 guide 逐字保持，Diag 落 `state=skipped-edited`。
- **老库升级（删过指南）**：guide 不复活（含在回收页里的情形），Diag 落 `state=absent`；回收页内该篇内容保持旧版不动。
- **无辜篇目**：任意一篇用户自建笔记在升级前后逐字一致（刷新只触 guide 一篇，可用桥 notes 列表哈希对账）。
