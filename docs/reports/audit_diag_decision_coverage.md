# 诊断决策层覆盖审计（audit_diag_decision_coverage）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-12-01 22:33 直令 + 红线第 8 条（AGENTS.md）：诊断全覆盖 +
MCP 检测同为红线。本线把诊断覆盖的验收标准改判为双维：

- **决策层可解释**：任一机制不动作/跳过/不收敛时，Diag 必须能直接
  读出断点与原因（触发源、守卫输入、判定结果、跳过原因）。
- **桥侧可检测**：每条链须有 Moment Bridge MCP 检测路径——Diag 键
  经 diag_search 可检索，且有场景（scenarios/uitest）或状态读
  （app_state/notes/surface）能主动验其收敛状态。

## 一、旧口径为何作废（DC181 的不足，明记）

DC181 普查只验「记行有无」：模块有 Diag 调用点、声明锚实存、判读
键实存、无 warn/error 时 failNote 必填。封面登记链就是实证——
register/unregister/present/invalidate 记行齐全、DC181 判绿，而
「为什么这次不登记」（行对账签名的求值与跳过）零记行，0.9.98–
0.9.100 装机三轮只能靠静态读码猜、且猜错了对象（场景路径与真路
径分叉，见 fix_cover_register_forensics）。结论：**只记结果、不记
决策的覆盖不算覆盖**。DC181 本体保留（文件/面/探针/锚/判读键的双
向对账仍有效），其「判绿即覆盖」的口径作废，后继标准由 [211]
DD211 承担（§五）。

## 二、机制总表（原生全量普查，35 项）

判定口径：模拟该机制「不动作」时，现有 Diag 能否定位到具体守
卫/分支与输入值。proven = 能；gap = 不能（本线补齐或登记）。

| # | 机制 | 决策层 Diag（关键记行键） | MCP 检测路径 | 判定 |
|---|---|---|---|---|
| 1 | 封面登记/驻留集对账 | IMG homepin set / BRIDGE seat register（呈现层）；**登记跳过的决策行缺失** | scenario:media_content_convergence；diag:IMG | **gap——forensics 线在办（§七边界）** |
| 2 | 媒体失效/世代守卫 | IMG invalidate（gen 入账）；落存纪元弃写无独立行 | diag:IMG；scenario:media_content_convergence | proven（弃写子项登记给 forensics 线） |
| 3 | 天气取数世代守卫 | WEATHER discard stage=present/cache（**本线补，四点**）+ fetched/invalidate | scenario:weather_lang_roundtrip；diag:WEATHER | gap→**proven（本线）** |
| 4 | 天气缓存守卫（v/lang） | WEATHER cache discard reason=version/lang（**本线补**） | diag:WEATHER；surface:settings.weather | gap→**proven（本线）** |
| 5 | 城市解析三级（GeoAPI→地理编码→IP） | fetched citysrc= 记胜出源；WEATHER citysrc geoapi miss code=（**本线补**） | diag:WEATHER | gap→**proven（本线）** |
| 6 | 孤儿回收启动扫 | ATTACH sweep n=/skipped/failed + ATTACH sweep notrun dbopen/inflight（**本线补**） | scenario:attachment_gc_roundtrip；tool:app_state；diag:ATTACH | gap→**proven（本线）** |
| 7 | 夹具清扫 | UITEST fixture sweep | diag:UITEST；tool:app_state | proven |
| 8 | 种子门（首灌/演示回填/修复支） | SEED gate count/marker/incomplete/readonly（**本线补**）+ first fill failed/incomplete、repair/backfill inserted | diag:SEED；tool:notes_list | gap→**proven（本线）** |
| 9 | 指南刷新守卫 | SEED guide refresh state=verdict + failed | diag:SEED | proven |
| 10 | 分阶加载/镜像发布代次 | LAUNCH staged first/rest + staged rest skipped（mirror superseded） | diag:LAUNCH；tool:app_state | proven |
| 11 | 待删漏斗（软删/待删/定删/撤销） | 软删提交/落盘、定删跳过（轮次已变）、APP internal delete staged、撤销删除 | scenario:delete_restore_roundtrip / delete_burst_roundtrip / recycle_bin_roundtrip；tool:notes_list | proven |
| 12 | 导入换库/桥恢复 | 导入备份 result、导入校验/失败族、BRIDGE restore 四行 | scenario:snapshot_restore_drill 等；tool:backup_restore_snapshot | proven |
| 13 | 存储模式（只读/安全模式） | READONLY write-blocked（logOnce）、RESCUE readonly open ok/fail、RESCUE enter streak= | tool:app_state（bootMode）；tool:rescue_status；scenario:safe_mode_drill | proven |
| 14 | 启动看门狗/救援 | RESCUE watchdog pending/fired、LAUNCH 上次启动未完成（停在步骤） | tool:rescue_status；diag:RESCUE | proven |
| 15 | Ops 指令 guard 点 | OPS skip step=（attachtypes/diagfreeze/weather/watchdog 四消费点 logOnce）、OPS directives fetched/fetch failed；forceSafeMode 经 RESCUE enter 判读。注：公式预热步只有登记、无消费点（设计如此） | scenario:ops_convergence；tool:ops_get_effective；diag:OPS | proven |
| 16 | 背景应用/填充派生 | BGAPPLY 全账（每次 apply 一行，含同 fid settled/inflight）+ BGFILL mode + BGAPPLY stale drop（**本线补**） | scenario:bg_apply_instant；surface:editor.background；diag:BGAPPLY | gap→**proven（本线）** |
| 17 | 转场冻结派生 | HOME derive frozen src=flight（**本线补**，每段在飞期一行） | scenario:create_transition；diag:HOME derive | gap→**proven（本线）** |
| 18 | 首页归组/行派生 | HOME groups assemble、CREATE listpass、APP home rows derived/sync | scenario:home_scroll_perf；surface:home.view | proven |
| 19 | 状态栏采样收敛 | STATUSBAR flip/appearance/fallback/defer + settle stop reason=stable/budget（**本线补**） | tool:uitest_measure（statusbar_appearance/band 两探针）；diag:STATUSBAR | gap→**proven（本线）** |
| 20 | 开屏退出门 | SPLASH phase show/data/timeline/exit 五行：门不开时缺哪行即断点 | diag:SPLASH；tool:app_state | proven |
| 21 | 语言收敛 | LANG init/applied/follow-system | scenario:language_roundtrip；tool:settings_set_language；diag:LANG | proven |
| 22 | 字号/字重收敛 | FONT system/category/legibility/override + SET textsize + settings.textsize 面 12 判读键 | uitest:settings_surface_roundtrip；surface:settings.textsize；diag:FONT | proven |
| 23 | 公式成像链 | MATH inline queued/ready（ink 入账）/failed（reason） | surface:editor.blockRow（math 键）；diag:MATH | proven |
| 24 | 桥会话/分发守卫 | BRIDGE start（opsDisabled 入账）/tools_rejected reason=ops_disabled/session down/error code= | tool:bridge_status；tool:diag_search | proven |
| 25 | LiveOps 保活调度 | OPS live skip reason=unsupported-os/disabled/request-failed、start/end、grace、BRIDGE live end reason= | tool:bridge_status；diag:OPS live | proven |
| 26 | 权限状态 | SET perm request（结果含状态）+ settings.permissions 面逐项状态键 | surface:settings.permissions；diag:SET perm | proven |
| 27 | 设置面读数 | DC181 readout 全表 | tool:uitest_list_surfaces；tool:settings_get | proven |
| 28 | 编辑保存/flush | 保存失败（序列化/库未打开/写入）三行 + EDIT flush src= 三行 | tool:editor_save_now；tool:editor_get_state | proven |
| 29 | 搜索收敛 | 搜索失败（库未打开/异常）、搜索无结果 | tool:notes_search；diag:搜索 | proven |
| 30 | 图片页呈现 | IMGPAGE open/close + image.view#failed 判读键（失败证据在 media IMG 行） | surface:image.view；diag:IMGPAGE | proven（无自有守卫，判读归属已登记） |
| 31 | 回收页批量 | RECYCLE 四行（发起/批量数）；跳过/失败经 #11 library 漏斗行 | scenario:recycle_bin_roundtrip；surface:settings.recycle | proven（判读归属已登记） |
| 32 | 导出 PDF | PDF make create failed / nav failed | **无桥动作/状态读——只 diag:PDF make** | Diag proven；**MCP gap（登记）** |
| 33 | 选区端点失效 | EDIT xsel stale cleared | **无桥专路——只 diag:EDIT xsel** | Diag proven；**MCP gap（登记）** |
| 34 | 视频呈现 | VIDEO prepare/present/play failed | surface:editor.blockRow（video 键）；diag:VIDEO | proven |
| 35 | 拖拽仲裁 | DRAG press target/state、began orphan（warn）、drop/cancel | scenario:drag_trace_review / drag_semantic_reorder；diag:DRAG | proven |

## 三、补齐账（本线落码 8 处，逐笔独立）

| 补点 | 文件 | 新记行 | 补的是哪种非事件 |
|---|---|---|---|
| 天气世代弃置 ×4 | MomentWeather.swift | `WEATHER discard stage=present/cache provider=… gen=a/b langGen=c/d` | 取数成功却不置值/不落盘（key/语言在飞窗变更） |
| 天气缓存弃置 | MomentWeather.swift | `WEATHER cache discard reason=version/lang`（logOnce 按因） | 缓存为何不用（旧版载荷/语言不符） |
| 城市解析落败 | MomentWeather.swift | `WEATHER citysrc geoapi miss code=…` | GeoAPI 为何落败（fetched 只记胜出源） |
| 清扫未跑 | MomentLaunch.swift | `ATTACH sweep notrun dbopen= inflight=` | 启动清扫根本没跑（库未开/在飞占用） |
| 种子门裁定 | MomentLibrary.swift | `SEED gate count= marker= incomplete= readonly=` | 两支都不走时零记行（演示为何没回填） |
| 派生冻结 | MomentHome.swift | `HOME derive frozen src=flight`（PresentMarkStore.frozeLogged 每段在飞期一行、鲜派生复位） | 转场窗内派生回快照（editorFlight 若卡死可直接读出） |
| 收敛停因 | MomentStatusBarEngine.swift | `STATUSBAR settle stop reason=stable/budget` | 0.8s 预算耗尽与真收敛此前同为静默停链 |
| 背景旧代弃置 | MomentImageViews.swift | `BGAPPLY stale drop fid= gen= cur=` | 换 fid 后旧派生落定被代次守卫丢弃 |

全部为纯记行新增，行为等价：守卫条件、返回值、时序逐字不动；
readCache 的复合 guard 拆为等价分步（无缓存/损坏仍静默、仅版
本/语言弃置记行）。改动 6 文件 + 清单 1 文件已逐个 primary 真编
译（build-app2.sh 同款参数）零 error；W18-11 的 `gen == self.
keyGeneration` 计数锁（恰 4）复核不漂移；SB-20 计数面未触。

## 四、两维分账

**有 Diag 但桥测不到（MCP 维 gap，登记待主线立项）**：
- 导出 PDF（#32）：桥无 PDF 动作与状态读，只能 diag_search。
- 选区端点（#33）：桥无场景/状态读专路，只能 diag_search。
- （已消除：本线前天气弃置等是「桥能跑场景但 Diag 解释不了」，
  见下。）

**桥能测但 Diag 解释不了（决策维 gap）**：
- 封面登记链（#1）：场景 media_content_convergence 能测红，但
  登记跳过的决策零记行——forensics 线在办，本线只登记。
- 本线已消除：天气世代弃置、缓存弃置、GeoAPI 落败、清扫未跑、
  种子门、转场冻结、状态栏停因、背景旧代弃置（§三）。

## 五、普查锁升级：DD211（verify_ios.sh [211]）

DiagCoverage 条目新增三字段（自定义 init 带默认值，旧调用点零
改动）：`decision`（决策锚数组）、`decisionNote`（decision 为空
时必填的判读归属）、`mcp`（桥路径声明）。DD211 规则：

- 非豁免模块：decision 每锚须以 DC181 同判法（行首词界）实存于
  **本模块文件**的 Diag 字面量；decision 为空则 decisionNote
  必填。
- mcp 逐 token 验真：`diag:<前缀>` 须有实存 Diag 字面量以其开
  首（全域）；`scenario:<id>` 须在桥场景/UITest 场景注册表实
  存；`tool:<名>` 须在桥工具分发表实存；`surface:<id>` 须在注
  册面实存。mcp 解析按 Swift 相邻字面量拼接语义连读（首版解析
  只读首段、被负对照抓出后已改，见下）。
- 新决策行同步登记 DC181 anchors（双锁同守）。

运行时断言配对（场景内断言 Diag 行/面读数，已在位）：media_
content_convergence（IMG/BGAPPLY 行）、bg_apply_instant
（BGAPPLY trig）、weather_lang_roundtrip（fetched lang=）、
ops_convergence、create_transition（窗内零派生）、language_
roundtrip、seed_placeholder_roundtrip、settings_surface_
roundtrip（面读数）。静态-only 者：状态栏（uitest_measure 探针
读判）、种子门、首页冻结（create_transition 间接覆盖）——后续
场景扩面时优先补这三处。

负对照（/tmp 变异副本实跑，四组各恰红一）：
1. decision 锚改名（WEATHER discard→discardX）→ DD211 红一；
2. 删码侧记行（discard 字面量改名）→ DD211 + DC181 各红一；
3. mcp 场景 token 改不存在 id → DD211 红一；
4. decision 清空且 decisionNote 清空 → DD211 红一。
正跑：DC181 OK、DD211 OK（本 worktree 实跑）。

附带发现：MomentDiag.swift 内部以无前缀 `logOnce(` 书写的记行
（如 ops-skip-diagfreeze）对 DC181/DD211 的字面量普查不可见——
该行登记改归 home/library 两模块的同名行，diag 条目 decision
Note 已注明。此为普查口径的已知边界（前缀调用才入普查）。

## 六、Web 侧同标准抽查（只登记，不落码）

| 机制 | 决策层 Diag | 判定 |
|---|---|---|
| 存储模式判定 | persist.rs SQLITE 行族：backend unavailable readonly fallback / blocked、session fallback marker stale cleared、wait_ready 定案 attempts= 行（fix_web_storage_mode）+ probe_storage_mode | proven |
| 开屏退出 | 外壳 SPLASH exit 行（tl 入账）+ probe_splash_replica S5/S11 | proven |
| 双写对账/迁移 | MIGRATE d3/census 行、pool resolved/renamed 行 | proven（抽查） |
| 天气兜底 | weather.rs WEATHER caiyun fallback skipped/failed | proven |
| 根页面收敛 | fix/web-root-converge 线在办 | 边界（该线） |
| 决策层普查锁 | **无 DD211 等价物**——Web 侧只有逐线探针，无清单式双维普查 | **gap 登记：建议主线立项 Web 版决策覆盖普查** |

## 七、与 forensics 线边界对账

- 封面登记链（#1）与媒体落存纪元弃写子项（#2）：决策记行由
  fix/cover-register-forensics 线交付，本线不重复动其文件
  （MomentMediaDecode/MomentHomeRows/行登记链未触）。
- 本线对 home 模块只动了转场冻结记行（MomentHome.swift 的
  groups/listRows 派生点），与该线的行登记改动面不重叠；合流
  时若同文件冲突，以机制归属逐段对账。
- DD211 的 media 条目 decisionNote 已写明：封面链决策记行以
  forensics 线交付为准，该线交付后主线须把其记行键补登 media/
  home 的 decision 字段（DD211 即刻守住）。

## 八、验证账

- primary 真编译（build-app2.sh 同款参数，逐个）：Moment
  Weather / MomentLaunch / MomentLibrary / MomentHome /
  MomentStatusBarEngine / MomentImageViews / MomentDiag
  Coverage —— 7 文件全 OK。
- DC181 普查（worktree 实跑）：OK（新增锚全过，含一度抓出的
  diag 无前缀调用不可见问题、已按 §五附带发现处置）。
- DD211 普查（worktree 实跑）：OK；负对照四组各恰红一（§五）。
- verify_ios.sh：bash -n 语法 OK；未在本机跑全量冒烟（机位口
  径 tree 优先），全量 verify 随主线组版在 tree 跑——若有计数
  型旧锁因新记行漂移，按等强改判入沿革（本线已先行复核
  W18-11/SB-20 两处相邻计数锁不漂移）。
- 不出包（任务书口径：随主线组版安排，乘下版）。
