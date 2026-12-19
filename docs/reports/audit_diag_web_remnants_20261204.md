# 诊断残留普查与治理（audit_diag_web_remnants）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以代码与 verify 锁为准（出处：`rust/apps/ios/app/MomentDiag.swift` 的 DiagLog 格式门与 `verify_ios.d/11-g200-g217.sh` 的 [235] 组）。（结构治理标注，2026-12-03）
> 结论状态：历史证据

- 日期：2026-12-04。分支：`audit/diag-web-remnants-20261204`（基点 `release/0.9.112 @ 04f414a5`），归 0.9.113 队列（R50 硬门）。
- 触发：用户 2026-12-04 14:12 实问「为什么原来旧版 Web 的诊断还残留」——原生 App 的运行异常面板与诊断体系里疑似留有 Web 时代的东西。
- 任务口径：普查 + 定性 + 清理（先查实再动）；已退役无消费方者 grep 零残留删除、存储残留给一次性版本化清理、断言锁清理面（负对照）、REGISTRY_CHECKLIST 逐项核。
- 证据分级：**proven**＝代码/仓史/普查脚本直接实证；**inferred**＝由实证推得、未在用户设备上直读；**unknown**＝未查明、明示留置。

## 一、定性总判（结论先行）

1. **残留实有其物，但正体须修正**：用户在诊断面看到的旧记行，全部是**原生历代版本**写入的条目（proven，见 §二采样普查）；原生侧从未存在过能写出 Web 存储时代记行的代码——全仓历史关键词普查（双写/IDB/dualwatch/serviceWorker/OPFS/localStorage/站点数据）对原生发射字面量零命中，命中仅见于注释里的语义对照与 verify 脚本（proven）。之所以「看起来像 Web 的诊断」，是因为原生诊断体系自始按 Web diag.rs 口径移植（2000 条当天环、按天冻结归档、异常徽标形态，用户 2026-11-26 裁定对齐），且**存储格式自 0.8.0 落地起从无版本标**：条目只有 `ts/level/text`，加载时无条件解码全部存量，历代已退役子系统的记行只能以存储形态留在归档里，被现行诊断页原样展示。
2. **用户截图里的异常徽标条目不是残留**：ErrBadge 为纯内存态（上限 20 条、重启即清，见 §三），截图条目「PDF 导出失败 2026年12月4日 14:10:45」是 0.9.112 当次会话的现行错误——其故障本身归并行 PDF 定因线处置，不在本线范围。
3. **现行发射面干净**：现行 637 处 DiagLog 调用、约 590 个记行字面量逐前缀普查，无一指向已退役子系统（proven）；DiagCoverage 覆盖普查（verify [178]/[181]/[211]）本线实跑全绿，无悬空锚、无已退役模块登记。

## 二、存储残留普查（DiagLog 本体）

### 2.1 持久化面与生命周期（proven）

- 落盘：`ApplicationSupport/diag/today.json`（当天环，JSON 数组 `[DiagEntry{ts, level, text}]`）+ `archives.json`（`[DiagDayArchive{day, entries}]`，按天冻结）。
- 容量与保留：当天环上限 2000 条（双端同值、[12] 锁）；归档上限 60 份；自动清理 `diagAutodel` 默认**关**（DiagView 设置行，默认关＝保留全部归档）。
- 展示面：DiagView 对存量**原样渲染**——今日卡、按日期归档卡、日志页全文、导出全文均直读存量条目，无版本过滤。
- 格式沿革（git 考古，proven）：该存储格式自 0.8.0 落地提交（1bd0a430）起至 0.9.112 未变，**从无格式版本字段、从无升级清理**。用户设备自 2026-11-22 起历经 0.8.0–0.9.112 全部版本，即其归档里可留有这期间任一版本写入的条目（inferred：设备实读须装机后经桥验，见 §八）。

### 2.2 已退役记行采样普查（proven）

方法：抽样 16 个历史 rev（0.8.0/0.9.0/0.9.10/…/0.9.112），以与 verify DC181 相同的抽取口径（`DiagLog.shared.(log|logOnce|logErrorOnce)(` 调用跨度内的字面量首段）提取各 rev 发射字面量集合。结果：历史并集 639 个、现行 590 个、**49 个已退役字面量**（现行代码零发射）。按类：

| 类 | 例 | 退役原因 |
|---|---|---|
| 子系统退役 | `STATUSBAR root carrier …`、`STATUSBAR render …`（旧桥面/渲染面） | 承载文件已删、状态栏引擎重构 |
| 子系统退役 | `SPLASH present vc …`、`SPLASH presenter fallback …` | 旧开屏呈现器退役 |
| 子系统退役 | `PDF make create failed …` | createPDF 时代生成器退役（0.9.112 单次生成重构前的更早一代） |
| 形态演进 | `BGAPPLY src=…` 旧形、`RECYCLE purge …/restore …` 旧形、`软删 …/删除失败 …/图片加载失败 …` 旧中文形、`EDIT undo …/redo …` 余栈旧形、`SEED backfill …` 旧形 | 同一决策点记行改字面，旧形只存于归档 |
| 近版退役 | `EXPORT pdf …` 补录面一组（0.9.109–0.9.111 发射、0.9.112 随单次生成重构退役） | PDF 线重构 |

定性：**仅存储残留**——发射方全灭、消费方（DiagView）不分版本原样展示。这是用户所问的正体。

### 2.3 同域其他存储面

- **启动哨兵旧键**（proven）：哨兵状态 0.9.45（3248def4）前存 UserDefaults 三键 `launchInProgress`/`launchStep`/`launchCrashStreak`，0.9.45 迁至 diag 域文件后写方退役；但 `LaunchSentinelStore.load()` 至今保留对三键的回退读——退役格式的读路仍在活体代码内。定性：**已退役仍被读（回退路）**，设备上若留旧值会被当作现行状态读出。
- **备份旧键 backupOps**（proven）：0.6.x 的最近备份操作存 UserDefaults `"backupOps"` 字符串数组（fa00df69 实读实写），0.8.0 结构化 `backupOpsV2` 落地后读方退役，旧键成孤儿残值。定性：**仅存储残留**（备份域、与诊断同类问题，顺手同批治理）。
- **救援快照环 rescue-log.json**（proven，非残留）：20 条环、条目自带 `appVersion` 版本标、解码走容忍式（decodeIfPresent + 字段默认），是现行自救设计，不动。
- **桥 recentCalls**（proven，非残留）：内存数组上限 20、不落盘。

## 三、代码残留普查

- **发射面**（proven）：现行字面量逐前缀普查（STATUSBAR/BRIDGE/SPLASH/PDF/EXPORT/DRAG/TRANSITION/SCENARIO/SET 等），全部有活体消费面；Web 关键词仅见于注释对照（如「与 Web diag.rs 同值」），无 Web 专属决策点记行残存。
- **ErrBadge 本体**（proven，非残留）：内存态是用户 2026-11-26 裁定的设计（Web eb-* 形态对齐、重启即清、条目由现行错误实时入列），不改行为。
- **ErrBadge.Entry.loc**（proven，**活体代码内 Web 形态死字段**）：批 K 为形态对齐 Web eb-entry-meta 而加的「位置」字段；原生无全局错误钩，全部构造点恒传 `""`，面板渲染条件（非空才显）永假——字段、构造实参、面板读点三处皆死。verify K22-9 恰锁着该字段在位（形态锁），删除须同笔改判。
- **语言包**（proven，非残留）：53 个 diag/errbadge/rescue 前缀键五语齐全，文案逐条为原生现行语义（如 rescue.boundary 写「设备数据库」），无 Web 时代文案（IndexedDB/站点数据类表述零命中）。
- **设置页诊断面**（proven，非残留）：DiagView 展示项（桥/桥调用/覆盖/自检/日志页/导出）逐项现行在用；阶段 0 的一次性自检按钮已于使命结束时去除、注释在案，非残留。

## 四、清理落码（分支 audit/diag-web-remnants-20261204）

1. **DiagLog 存储格式门（主项）**——`MomentDiag.swift`：新增 `storeFormatVersion = 2` 与标记文件 `store-format.txt`；`loadIfNeeded()` 在解码任何存量**之前**先验标：标记不在位或异值 → 先数存量（today/archives 条数与条目总数）→ 删除 today/archives 两文件 → 原子写标记；收口时经 `DiagLog.shared.log` 全形漏斗落审计行 `DIAG store legacy purge today=<n> archives=<n> entries=<n> format=v2`（warn 级）入新账首行，清理本身在 Diag 账面留痕可审计。效果：0.9.113 首启一次性清空全部旧格式存量（含 2.2 的 49 类退役记行），此后新条目恒为现行格式；清理幂等（标记在位即跳过）、失败回落确定（标记写失败则下次启动重试）。取舍明示：存量无逐条版本标，选择性保留不可能，故全清——Diag 历史是诊断辅料、非用户数据，且清量入审计行可对账。DiagLog 仍只用 Foundation 文件面，[12] 零依赖锁兼容；新锚同步登记 DiagCoverage diag 条目（册 #5）。
2. **哨兵旧键收口**——`MomentLaunch.swift`：新增 `legacyDefaultsKeys` + `removeLegacyDefaults()`；load() 文件路返回前删旧键；回退路折叠旧值后仅当旧键实存时才落文件、随后删键——迁移自灭，此后旧键永不复现。
3. **ErrBadge loc 删除**——`MomentDiag.swift`：字段、两处构造实参、面板 loc 条件渲染三处同删（面板 meta 行收为单一时间文本，与删除前呈现逐值等价——loc 恒空、条件恒假）；verify K22-9 同笔改判（删 `var loc` 判据、留改判沿革注，其余判据不动）。
4. **备份旧键清理**——`MomentLibraryBackup.swift`：唯一读口 `loadOps()` 在位即删 `"backupOps"`（删后恒缺、后续调用无 op），与 V2 账面互不相干。
5. **断言**——verify 新组 **[235] DG235**（`verify_ios.d/11-g200-g217.sh`，归静态段）：DG235-1 格式门落位与调用序（验标调用行 < 存量首读行、双删在位）；DG235-2 审计行字面量 + 覆盖锚登记；DG235-3 哨兵删点在位 + 旧键字面量只许存于两文件（Launch 本体与 Lang 存量判据名列表）+ 全仓写方为零；DG235-4 loc 三形态零残留负对照（回潮任一即红）；DG235-5 backupOps 删点单点 + 旧读形态零残留。
   - 落码教训（实证）：审计行第一稿用类内裸 `log(` 书写，DC181-2 判「锚缺失」——覆盖普查只认 `DiagLog.shared.` 全形调用的字面量（与 landArchives 截断行同式才可见）。改全形后 [181] 与 [235] 同绿；裸形不可见这一口径 DiagCoverage decisionNote 本有登记，本线以实红复证。

未动项及依据：Diag 保留策略本身（60 份归档、`diagAutodel` 默认关）是现行产品行为、非残留，不擅改；`MomentLang.hasExistingState` 仍列哨兵三键名作存量装机判据——只查在位、属有意保留，且该判据为多信号 OR（笔记存在/救援目录/备份 V2/天气键等冗余覆盖），哨兵删键不构成误判面（assessed，inferred）。

## 五、REGISTRY_CHECKLIST 逐项核

- 册 #5（DiagCoverage 锚）：新增锚 `DIAG store legacy purge` 已同笔登记 diag 条目；[181]/[211] 普查实跑绿。
- 册 #7（构建清单）：无新文件，构建遍数与接线不变。
- verify 组号：[235] 续号（[231]–[234] 已被前置治理与 PDF 线占用），置于 11 号分片 PR234 块后；静态段总账注释已同步（verify_ios_static_extract.py）。
- 桥面/场景：无新增工具、场景、UITest 面，不涉册 #1/#2。

## 六、验证账

- 改动 Swift 四件（MomentDiag / MomentLaunch / MomentDiagCoverage / MomentLibraryBackup）以构建同款参数（build-app2.sh COMMON 原样、各自构建遍命令整段抽取执行）逐个 primary 真编译：**零 error**。
- `verify_ios_static.sh`：**STATIC ALL PASS**（含 [235] DG235-1..5、[181] DC181、[211] DD211、[12]、改判后的 K22-9）。
- 全量（组版冒烟/verify 全量）按现行口径归 0.9.113 合流批统一跑，本线只做落码 + 定向断言。

## 七、数据四维交代

- **实时性**：格式门在首启首次加载同步收敛，审计行同趟入新账；哨兵/备份旧键在各自唯一读口首次触达即删。
- **准确性**：呈现面自 0.9.113 起恒为「带格式世代标」的当前真值，旧世代条目不再可能被读出展示。
- **完整性**：清理面恰为 Diag 两文件 + 哨兵三键 + 备份一旧键；笔记库、备份 V2 账、救援环零触碰；清理量（文件数/条目数）入审计行可对账，不多删不串删。
- **可靠性**：标记原子写、清理幂等、写标失败下次启动重试（确定性回落）；清理全程在 loaded 守卫内单次执行，无并发面；Diag 审计行使本次清理在桥 `diag:` 面可检索（MCP 检测路径现成）。

## 八、装机待验（0.9.113）

1. 升级首启后打开诊断页：应只见审计行 `DIAG store legacy purge …` 与新条目，旧日期归档卡消失；桥 `diag:` 检索该行核对计数。
2. 二次冷启：审计行不再重复出现（幂等），Diag 正常累积。
3. 异常徽标：当次会话错误照常入列、重启清空（设计不变，目检确认无行为漂移）。
