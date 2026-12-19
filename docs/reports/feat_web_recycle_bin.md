# feat_web_recycle_bin — 回收页同步到 Web

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-30 定：把回收页同步到 Web——机制、逻辑、交互、UIUX、渲染细节与原生一致。同时消解双端删除模型分叉（Web 此前仍是 8 秒撤销窗、无回收页；原生自 0.9.81/0.9.83 起为回收页两态模型 + 多选）。

- 分支 `feat/web-recycle-bin`（worktree `Moment-web-recycle`），基线 main `8f28b21`（0.9.84）。
- 真值源：原生报告 `feat_recycle_bin.md`（两态模型/漏斗）、`feat_recycle_multiselect.md`（多选规格）、`release_0.9.83.md` 相关格；原生源码 `MomentPendingDeletion.swift`、`MomentLibrary.swift`（commitPendingDeletion/restorePendingDeletion）、`MomentRecycleBin.swift`。
- 本线只到代码 + 探针收官：不推送 main、不出包；**生产部署随组版线统一走**，不在本线单独部署。

## 一、原生对齐清单（逐项勾账）

### 机制与逻辑

| 原生口径 | Web 落点 | 状态 |
|---|---|---|
| 两态模型：在库 / 在回收页；软删 = 打 deletedAt 标记落盘 + 登记进回收集；持久保留、无到期、无自动真删 | `recycle.rs` 模块头注 + 派生集 `recycle_entries`；加载路径零迁移、零到期判定 | ✓ |
| 回收集 = deletedAt 标记集派生（单一定义点）；设置行计数 / 回收页行集 / 桥计数三面同源 | Web 两面同源：设置行计数 `recycle::recycle_count`、回收页行集 `recycle_entries`，均由 `data.memos` 的标记集派生，不另立状态源（Web 无桥面） | ✓ |
| toast 降为纯呈现：呈现计时到点只收 toast、零状态迁移；撤销钮按呈现 id 直调恢复核心 | `undo_toast` 信号只管呈现；`present_undo_toast` 捕获 (id, at) 令牌、到点等值才收；呈现节奏沿旧窗 8 秒（`UNDO_TOAST_MS`，仅视觉） | ✓ |
| 恢复任意一篇同核心（回收页恢复 / toast 撤销 / 桥恢复同一 `restorePendingDeletion`） | `recycle::restore_pending_deletion` 单点：首页 toast 撤销与回收页批量恢复共用（Web 无桥面） | ✓ |
| 定删只经 `Library.commitPendingDeletion` 单漏斗；值键控裁定（登记时刻 vs 捕获时刻 → commit/absent/stale） | `recycle::commit_pending_deletion` 全 Web 唯一真删出口（verify §45 锁删行点恰一处）；`commit_verdict` 与原生 `commitVerdict` 逐项同义、表驱动单测对账 | ✓ |
| 漏斗内同事务回收孤儿附件（全库零引用才回收；待删篇的引用仍算引用） | Web 等值实现（见双端分账）：删行落盘 → 类型化普查（meta 子树走 core walker）→ IDB 附件摘字节 + manifest 摘登记，同笔收敛 | ✓（形态分账） |
| `PendingDeletionCore`：latestId（atMs 最大、同值 id 最小）、registrationOrder（atMs 升序、同值 id 升序） | `latest_pending_id` / `registration_order` 逐项同义 + 单测（含同值 tie-break 负对照） | ✓ |
| 行集呈现序：deletedAt 降序、同值 id 升序 | `recycle_entries` 同口径 + 单测 | ✓ |
| Diag：软删 `(swipe, recycle bin)` / 恢复 / 定删 `(purge, recycle bin)` / RECYCLE 六行（enter/select_begin/select_end/select_all/select_none/restore_batch/purge_batch） | 同文落点：软删 `delete memo {id} (swipe, recycle bin)`、恢复 `recycle restore id={id}`、定删 `delete memo {id} (purge, recycle bin)`、回收 `ATTACH reclaim n={n} ids={csv}`、RECYCLE 六行同文 | ✓ |

### 交互与 UIUX

| 原生口径 | Web 落点 | 状态 |
|---|---|---|
| 设置页数据区入口：备份行之后、诊断行之前；meta = 回收集计数、集空不显 | settings.rs 数据卡：备份行 → 回收行 → 诊断行；meta 计数 >0 才显 | ✓ |
| 回收页普通态：返回钮 + 右上铅笔编辑钮（46 槽 glass pill）；集空编辑钮隐藏、空态卡 | editor-fab 左右钮同位；集空时右钮不渲染、`.recycle-empty` 空态卡（`recycle.empty` 文案） | ✓ |
| 普通模式卡片纯展示：标题（空回退无标题）、meta = 删除时间 + 块数 | `.recycle-row` + item-title（16 粗体）/ item-meta（`recycle.meta` = `{when} 删除 · {n} 个块`）；when 按原生 backupWhen 语义（今天/昨天 + HH:MM 或 M/D HH:MM，本地 24 时制） | ✓ |
| 多选态页头：左槽全选/取消全选文字胶囊（字 14 粗体、横内距 16/纵内距 12、glass pill）、右槽勾确认钮；标题隐藏 | `.recycle-head-capsule` 同规格（46 槽高与页头钮镜像）；右槽 editor-fab 勾钮；多选态标题胶囊隐藏 | ✓ |
| 页头三态由 headerState 单点派生（普通 / 多选未全选 / 多选已全选） | `HeaderState` 枚举单点派生，页头两槽、全选钮文案、底部钮呈现只读此派生 | ✓ |
| 多选态行首勾选圈（已选 accent checkmark.circle.fill / 未选次级 circle，20）+ 整行点按勾选 | `.recycle-check`（已选 accent `check-circle` / 未选次级 `circle` 图标，20px）；整行 onclick 勾选 | ✓ |
| 底部悬浮动作钮对（仅多选）：恢复左（accent）/ 彻底删除右（danger），悬浮胶囊横 18/纵 12、字 14 粗体、不写死宽高、未勾选置灰；横距 16/底距 7 与页头镜像、不占布局流；内容侧补 64 底让位 | `.recycle-actions` / `.recycle-action-btn` 同规格；`.recycle-body.selecting` 补 64 底让位 | ✓ |
| 批量动作执行序 = 行集呈现序；恢复逐条走恢复核心、定删逐条走漏斗 | `live_targets` 按呈现序快照，逐条调同核心 | ✓ |
| 定删二次确认（C6）：透明遮罩点按取消、标题 18 粗体居中、消息 13 居中、按钮纵列 minHeight 44、主钮 danger 实色白字、取消钮常规面、进场仅淡入；文案带已选篇数 | 复用 `.backup-modal` 族（同 C6 形态单源）+ 新增 `.backup-btn.danger-solid` 实色主钮；标题/消息走 `recycle.purge_batch_title` / `purge_batch_msg`（{n} 篇数） | ✓ |
| 「清空回收页」整面退役（多选批删取代） | Web 从未有清空面，不引入 | ✓ |
| 语言键 `recycle.*` 十一键 | 五包语言包既有（原生批立的共享单源），Web 零新增键直接消费 | ✓ |

### 样式口径
- 全部走全局样式表（styles/panels.css 新增回收页类），不内联、不新造变量：玻璃面走 `--glass-control-*`（现行玻璃 16% 口径的控制面令牌）、色走 `--color-accent` / `--color-danger` / `--text-secondary`、字走 `--font-14` + `--font-weight-bold`。
- 图标集单源（icons.rs）新增 `circle` 一条（未选圈），其余复用既有 `edit` / `check` / `check-circle` / `del`。

## 二、实现落点

| 文件 | 内容 |
|---|---|
| `rust/apps/web/src/recycle.rs`（新） | 纯核心（commit_verdict / recycle_entries / registration_order / latest_pending_id / recycle_count / orphan_attachment_ids / prune_manifest，均带单测）+ 执行面（soft_delete_memo / restore_pending_deletion / commit_pending_deletion / reclaim_after_purge / toast 呈现计时与借序单点 undo_toast_shows）+ `deleted_when` + `RecycleBinView` 组件 |
| `rust/apps/web/src/main.rs` | 删旧窗整组（见退役账）；`pending_del` 信号改名 `undo_toast`（语义改判为纯呈现）；加载路径改再水化计数 + guide refresh 接线；撤销改走恢复同核心；两删除入口改指 recycle 软删；路由加 `recycle`；种子 dg3 文案 ×2 + `seed_guide_refresh` |
| `rust/apps/web/src/settings.rs` | SettingsView 加 `on_recycle` + 回收行（备份后、诊断前、计数 meta） |
| `rust/apps/web/src/list.rs` | `pending_deleted_at` 文档改判两态模型（消费面排除语义不变） |
| `rust/apps/web/src/idb.rs` / `persist.rs` | `delete_attachments`（IDB 单事务批量删 + persist 门面，写入守卫同 put_attachment）；persist 补 `attachment_ids` 门面 |
| `rust/apps/web/src/icons.rs` | 新增 `circle` 图标 |
| `rust/apps/web/styles/panels.css` | 回收页类 + `.backup-btn.danger-solid` |
| `rust/crates/core/src/model.rs` | `deleted_at` 字段文档改判两态模型（仅注释） |
| `scripts/verify_rustweb.sh` | 新节 §45（见下撞号注） |
| `tests/probe_delete_undo.mjs` | 改判重写（见下） |
| `tests/probe_recycle_bin.mjs`（新） | 回收页全环探针；已登记进 `tests/run_all_tests.sh` 探针清单 |
| `tests/probe_pin_guide.mjs` | B 场景改判（见下立项） |

## 三、双端分账（形态差异、语义不变）

1. **附件回收的事务形态与普查面**：原生定删走 storage 事务内 `removeMemoWithReclaim`（删行 + 字节行 + 磁盘清单同事务），普查以存储原文走 core JSON walker（未归一形状也须扫到）。Web 备忘走 persist 增量写（SQLite save_sync 收敛 / IDB 镜像）、附件字节恒在 IDB attachments 店，无跨店单事务可言——Web 漏斗为「删行落盘 → 引用普查 → 摘 IDB 字节 + 摘 manifest 登记」的同笔收敛序（`reclaim_after_purge`）。普查面分账：Web 备忘在加载期已经过类型化解析 + 归一通道（未知键解析时不透传、旧形已归一），内存模型即 Web 数据真值、原文面在 Web 内存中不存在，故 Web 普查走类型化遍历（attrs.fileId / items 条目 / bgImage / children 递归；卡片 meta 是原始 Value 载荷，其子树仍走 core walker），与 core walker 在类型化可表示形状上逐项等价——等价性由单测 `typed_census_matches_core_json_walker` 对账锁（同组备忘序列化后走 core walker 的引用集 == 类型化普查集）。回收判据与原生同口径（待删引用保留、零引用才回收），探针以「定删后重载对账」锁最终一致。
2. **页头形态**：原生走 ChromeView 双槽 + 标题隐藏；Web 沿设置族子页头（editor-fab + 紧凑标题胶囊），槽位语义与三态派生逐项对应，多选态标题胶囊同样隐藏。
3. **when 格式**：原生 `Fmt.backupWhen` 与 Web 既有时刻口径同为本地时区 24 时制；Web 在 recycle 模块内按同语义自写（今天/昨天 + HH:MM 或 M/D HH:MM），不借 `format_local_datetime` 的全日期形态。
4. **Diag 模块名**：原生回收动作行走桥/日志的既有命名；Web 软删/定删行沿 APP 模块（与 Web 既有 delete memo 行同模块）、页面行走 RECYCLE、回收行走 ATTACH，与原生行文逐字一致、模块归属按 Web 既有惯例。

## 四、种子 guide 机制改判（立项说明）

任务书第 4 条要求：种子文案更新不得静默打破 seed_pin_swap 逐值前提与 probe_pin_guide 前提。本线核查结论与处置：

- **冲突（实证）**：dg3 文案一改，旧存量 guide 的 doc ≠ 新种子原形 → `seed_pin_swap` 的 guide 侧前提（与种子原形逐值一致）永假、置顶互换对全部旧存量失效；`probe_pin_guide` 场景 B 的夹具（改版前落盘原文，含旧 dg3）完整性断言（除两处 pinned 外逐值不变）必然触红。
- **处置（机制本身要变、在此立项）**：加载管线在 `seed_pin_swap` **之前**加纯函数 `seed_guide_refresh`——原生 guide-refresh（GR163）的 Web 等值，走 Web 既有种子机制形态（状态自止、无完成标记、与 seed_pin_swap 同口径）：
  - 触发前提：demo_guide 非待删、标题 + 正文与「旧种子原形」逐值一致（旧原形 = 新种子 doc 把 dg3 段文本换回 `LEGACY_DG3_TEXT` 常量构造）；用户改过任一字即不干预（数据主权口径与 pin swap 一致）；待删中（在回收页）不碰，与原生 refresh 的 absent 口径对齐；
  - 动作：doc 换为新种子 doc（时间戳不动）；Diag 一行 `seed guide text refreshed (recycle bin model)`；并入写回收敛；
  - 幂等：刷新后 doc 即新原形、不再等于旧原形，逐启零命中；
  - 与 pin swap 的组合：刷新先行使 guide 重新满足 pin 互换的新原形前提，旧存量「刷新 + 互换」同启完成（单测 `guide_refresh_then_pin_swap_still_applies` 锁此组合）。
- **探针改判**：`probe_pin_guide` 场景 B 期望构造同步加 dg3 新文案替换 + 新增刷新 Diag 行断言 + boot2 双幂等断言（互换/刷新两行都不再现）；文件头沿革注记明。场景 A/C 不受影响（C 中用户只改了 home 置顶、guide 未动，刷新照常发生且不触碰其断言面）。

## 五、退役清零账

旧 8 秒撤销窗整组退役（grep 为据，verify §45 锁）：
- `UNDO_WINDOW_MS` 常量、`arm_purge` 到期真删、`pending_del` 信号、加载期过期真删 + 按剩余窗再水化 arm、`(swipe, undo window)` / `(undo window expired)` / `rehydrated` / `undone` Diag 行——全 src 计数归零（§45 以词边界匹配 `pending_del`，`pending_deleted_at` 等现行判读不算残留）。
- 保留项（语义改判、非残留）：`deletedAt` 标记本体（两态模型的地基）、消费面排除判读 `is_pending_deleted`（文档已改判）、toast 呈现节奏 8 秒（降为纯视觉常量 `UNDO_TOAST_MS`）、种子旧文案锚 `LEGACY_DG3_TEXT`（guide refresh 的对账常量、单列锁定）。

## 六、§8 预算账

**结论：装不下，停下报数等裁（按任务书 §8 口径：不超预算硬上、不抬预算）。** 本线代码与验证已收官（见七），唯 §8 一项红，缺口 19,099 B，待组版线裁定（抬 WASM_BUDGET / 在他线找等额瘦身 / 其他）。

实测（rustc 1.99.0、build.sh 生产形态）：

| 口径 | wasm (B) |
|---|---|
| 预算 WASM_BUDGET | 4,261,111 |
| 生产 0.9.81（戳 80fc0c1d6d） | 4,193,259（余量 67,852） |
| 基线 main 8f28b21 @1.99.0 | 4,203,137（存量漂移 +9,878，余量 57,974） |
| 本线终态 | **4,280,210（超预算 19,099；对基线净增 +77,073）** |
| DIST_BUDGET | 本线 dist 总 7.27 MB ≤ 上限 ✓（只有主 wasm 红） |

增量构成（生产构建逐段桩测，剥离口径）：回收页视图本体（页头三态/行集/多选/底部钮）≈18.9K；定删确认底表 ≈3.5K；定删漏斗核（裁定+删行+落盘）≈6.5K；孤儿回收段（在册集+普查+摘字节+摘登记+Diag）≈24.0K；软删/恢复/toast 呈现 + 设置行/路由/种子刷新等接线 ≈23.5K。对照同族页面：BackupView 符号量 64K、SettingsView 65K（未剥离口径）——本页在同族量级内，§8 余量本身不足以容纳任何一整页新页面。

已落的瘦身（行为等价、计入上数）：① `recycle_entries` 以 partition_point 插入构建替代 `sort_by`（新元素类型的排序泛型实例化约 11K，未剥离口径）；② 批量恢复/定删执行体抽普通函数 `restore_batch`/`purge_batch`，事件闭包只剩薄调用；③ 普查改类型化遍历，免整库 to_string+from_str 往返（同时免去每次定删整库双序列化的运行时浪费）；④ 回收段抽独立 async fn `reclaim_after_purge`（体积中性、收敛可读）。试过未采用：在册集改 manifest 登记派生（实测净负 −1,972，含 sort 实例化反噬，已回退）；与 BackupView 共用确认底表组件（两模态结构不同——备份面无 scrim 点按关闭且确认流为双分支，共用收益 ≈0 且动已审计面，弃）。

## 七、验证

- 单元测试：`cargo +1.99.0 test -p moment-web` **117 passed / 0 failed**（本线新增 10：recycle 纯核心 5 + 类型化普查等价对账 1 + guide refresh 4）；`cargo +1.99.0 test -p moment-core` 全绿（62+3+10，model.rs 仅注释改动）。
- verify_rustweb：**194 节 ✓、唯一红 = §8**（wasm 4,280,210 > 4,261,111，见六）。新 §45 锁：旧窗零残留、核心/漏斗单点、接线、guide refresh 先行序、附件回收门面、普查面（类型化单点 + 整库序列化往返禁入）、toast 借序（见下）。
- 浏览器探针（Simular Box，Chromium headless shell + WebKit，测试分工）——**三件全绿**：
  - `probe_delete_undo`（改判）21/21：左滑删除→行消失+toast+Diag 入集行；撤销→行恢复（恢复同核心）；再删过 8s 呈现期→toast 自收、**负对照无定删 Diag、重载后行仍隐藏且 Diag 记 holds**；设置回收行计数→回收页行在场（meta「今天 HH:MM 删除 · 4 个块」）→多选恢复→列表行回位。
  - `probe_recycle_bin`（新）27/27：种子 1 存续 + 3 待删，加载零迁移负对照（盘上 4 篇/3 标记全在）；设置计数 3、行序降序；恢复非最近篇（最旧丙）；全选/取消全选胶囊翻面、未选置灰、定删确认带篇数（2 篇）；定删后重载对账：甲/乙整篇消失、att-del 出店、att-keep 留店、Diag `ATTACH reclaim n=1 ids=att-del`。
  - `probe_pin_guide`（改判）21/21：B 场景刷新 Diag 行 + 互换行同启、boot2 双幂等（两行不再现）、C 场景不干预。
- **探针抓到的产品 bug（已根治）**：撤销点击后渲染期 WASM panic（`RuntimeError: unreachable`，UI 冻结、行不回、toast 不消）。带符号构建抓栈定罪：`App` 撤销 handler 写成 `if let Some((id, _)) = undo_toast.read().clone() { restore(...) }`——if let scrutinee 的读借临时存活至整个 if 体，恢复内 `undo_toast.set(None)` 撞借 panic（基线撤销走 `let target = ...clone();` 先落 owned 故无此雷，本线接线时改形引入）。同形雷共三处一并根治：main.rs 撤销 handler（改 let 落 owned）、recycle.rs 恢复/定删的 toast 收起（收敛 `undo_toast_shows` 读借函数内释放）、toast 到期收起计时（读判先落 owned bool）。§45 加借序机制锁（两文件同形禁入）。修复后 probe_delete_undo ②③ 全绿（③ 的到期自收正是第三处雷的活验）。
- **探针量法修正两处（产品无误、量法补面）**：① `probe_recycle_bin` 列表标题读数只收 `.item-title-text`，漏了图文卡标题 `.img-card-title-text` 且被「新建笔记」卡同类名污染——改双类名 + 排除新建卡文案；② `probe_pin_guide` B 全库逐值对账被 memos 数组序误伤：写回数组序走应用规范序，基线（8f28b21）与本线构建实测逐字一致、按 id 对齐内容零差异（双构建对账实证），断言改按 id 归一后比较（内容完整性为断言本意，篇数守恒另有断言）。

### 节号撞号注
verify_rustweb 新节本线自编 **§45**；斜杠菜单线在其 worktree 亦自编 §45（Web 图标缩放）。组版合流时按合流序顺延其一，锁值/判据不动（同 §40–§44 顺延先例）。原生侧组号与本线无关。

## 八、部署判读格

| 项 | 判读 |
|---|---|
| 本线可部署性 | 代码 + verify + 探针收官即达可合流状态；**生产部署随 0.9.85 组版线统一走**，本线不单独部署、不推送 main |
| 存量兼容 | 旧窗时代落盘的 deletedAt 标记语义不变、加载全量承接进回收集（无迁移、无丢失面）；旧存量 guide 经 refresh/pin 两步同启收敛 |
| 回滚面 | 本线为纯 Web + core 注释；回滚 = 还原分支。数据面无新字段、无格式变更（deletedAt 为既有字段） |
| 风险点 | §8 余量（见六）；探针在 Simular Box 的 Chromium/WebKit 口径，真机终判随组版装机格 |
