# fix_permissions_page — 权限页两项根治（去圆形包裹 + 本地网络重进恒落「未检测」）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 基线：main 96e1b47（0.9.76）；分支 `fix/permissions-page-two-fixes`（worktree `~/workspace/Moment-permpage`）。
- 提交：89bb32d（项一代码 + PU60-3 改判）/ 767c73e（项二代码）/ 679b30c（[127] PP127 组）。
- 落码面：`rust/apps/ios/app/MomentPermissions.swift` 单文件 + `verify_ios.sh`。未推送、未出包。

## 项一 · 行引导图标去除圆形包裹（用户 2026-11-29 明令）

### 现状定性（proven，占位清单先行）

权限页逐行通查，两类图标呈现：

| 位置 | 形态 | 有无包裹 |
|---|---|---|
| 行首 SF 图标（`rowContent` 图标列） | 字形封顶 `min(f16, 24)`、accent 色、24×24 槽，无底形 | 本已裸呈 |
| 行尾动作标示（`actionMark`） | `PermGuideGlyph` 字形 f16，套 36×36 盒 + `.glassControl(radius: Radius.pill)` 玻璃圆 | **全页唯一的圆形包裹** |

用户所指「行引导图标」即后者（引导字形 PermGuideGlyph 的玻璃圆包裹）。行首图标无包裹可摘——此点先证伪「行首带圆底」的字面读法，实际落点在动作标示，与用户目检对象一致（全页只有这一处圆）。

### 落码（只摘底形、占位恒定）

`actionMark` 只删 `.glassControl(radius: Radius.pill)` 一行。去包裹前后逐值对账：

- 占位盒 36×36 不变 → 行高（内容高 + vertical 14）、尾随 `HStack(spacing: 10)`、行间节奏零漂移；
- 字形 f16×f16、描边 2.2 圆头圆角、`T.textMain` 色、盒心位置不变 → 视觉重心恒定；
- 字形本体（PermGuideGlyph path）、无障碍标签（请求 / 去系统设置原文语义）不动；
- 本体非按钮（整行钮承接点按），摘玻璃不涉命中区。

### 其他页面同型登记（仅登记、同口径建议，本批不落码）

设置族呈现面内带圆形玻璃的图标件共三处，均与本项性质不同：

1. **ChromeView 返回钮**（MomentSettings.swift，46×46 圆玻璃 + chevron-left）：设置族全子页共用页头钮（权限页自身亦经此呈现）——属页头钮、非行引导图标；去包裹波及全族子页，须单独立项裁定，不在本批。
2. **诊断日志页页头返回/导出钮**（MomentDiagView.swift，46 圆玻璃成对）：用户 2026-11-28 刚实报改判为此形态（导出钮与返回钮成对），有现行裁定在位，不建议动。
3. 备份历史行类型徽章（MomentSettings.swift，pill 玻璃）是文字徽章、非图标；其行首 8pt Circle 是状态圆点本体、非包裹。

结论：设置族内「行级引导图标带圆形包裹」仅权限页一处，已清零。

## 项二 · 本地网络请求后重进显示「未检测」根治（用户真机实报）

「未检测」= `perm.status_unknown`（`.unknown` 状态的五语文案，zh-CN 逐字为「未检测」）。

### 定因链（逐环 proven，均代码实读）

1. **结论只存内存**：本地网络状态存于 `PermCenter.statuses`（@Published 内存字典）；`PermCenter` 是 `PermissionsView` 的 `@StateObject`，随页销毁重建——退页即全失。
2. **永不复检**：`refreshAll()`（进页 / 回前台调用）明文排除 `.localNetwork`（旧注释自陈「本地网络不在此列」），其余十项进页真读、唯独本地网络的重进落点恒为字典空缺。
3. **探针只在本页会话内推进**：状态仅由点按触发的 Bonjour 探针在本页存活期间写入；重进新实例 `statuses[.localNetwork]` 为 nil → 行呈现回落 `.unknown` → 「未检测」。

三环相乘即用户路径的逐拍复现：点按请求 → 探针定论「浏览可用」→ 退页（实例销毁、结论失）→ 重进（空缺 + 不复检）→ 未检测。与请求是否成功无关——允许、拒绝两种结论同样丢失。

### 平台事实核对

- iOS 无本地网络权限的状态查询/请求公开 API（定论）：通行检出法即浏览 Bonjour 服务，以浏览器状态与策略拒绝错误码（kDNSServiceErr_PolicyDenied）判读。本实现判定支与之逐项合：`.ready`/收到结果 → 可用；策略拒绝 → 已拒绝；8 秒无定论 → 未能确定。**判定逻辑本身无误，缺的是留存与复检两环。**
- 声明齐备（proven）：plist 构造段（build-app2.sh）含用途串 `NSLocalNetworkUsageDescription` 与 `NSBonjourServices`（服务类型与探针逐字同名），PC44-7 在锁——排除「缺声明致探针恒未决」。

### 同页他项同查（无同型缺陷，逐项证据）

| 项 | 进页读法 | 同型？ |
|---|---|---|
| 通知 | `getNotificationSettings` 异步真读（refreshAll 专用回调） | 否 |
| 定位 | `CLLocationManager.authorizationStatus` 真读 + 委托回调 | 否 |
| 相机 / 相册读 / 相册存 / 麦克风 | 各框架 `authorizationStatus` / `recordPermission` 同步真读 | 否 |
| 日历 / 提醒 | `EKEventStore.authorizationStatus` 真读 | 否 |
| Face ID | `LAContext.canEvaluatePolicy` 可用性读面——无「请求后授权状态」概念（评估即触发面），不属此型 | 否 |
| 实况 | `ActivityAuthorizationInfo.areActivitiesEnabled` 真读 | 否 |
| 后台 / 推送环境 | 已声明组、常量呈现，无状态可丢 | 否 |

本地网络是全页唯一「探针推进 + 被 refreshAll 排除」的项，同型缺陷仅此一处。

### 根治（落点全在 PermCenter 单点）

1. **结论落盘作首帧种子**：探针收口把结论 token 落 `permLanLast`；新实例 init 时以种子先行呈现。种子只是缓存呈现、非状态真值——进页活检随即校正（下条）。
2. **已定论标记 + 进页自动活检**：结论为定论（浏览可用 / 已拒绝）时同时立 `permLanAsked`；此后每次 `refreshAll`（进页 / 回前台）末尾自动重探活检。已定论态下启动浏览不触发系统弹窗，故与「点按才请求、禁止进页自动索取」口径不冲突。**未能确定不立标记**：系统问答可能尚未发生（如弹窗未答即退页），此时自动探会变成进页自动索取、违口径——故未定论保持「未检测 + 点按首探」原形态。
3. **进行中与呈现分离**：新增 `lanProbing` 标志接管探针/收口双守卫（原守卫押呈现状态 `.probing`）。自动复检期间呈现保持种子结论、不闪「检测中」，结论到达才换值；点按探针仍呈「检测中」，行为不变。
4. **复检保留判据（自愈）**：自动复检未能定论且现行呈现为定论时，不推翻——保留呈现与种子、记 Diag 一行、下次进页再检；点按探针的未能确定如实呈现（用户主动查、须给结果）。

三态落点收口：已允许 = 活检 `.ready`/有结果（种子可先行呈现、同拍校正）；已拒绝 = 活检策略拒绝；未检测只留给从未定论过的真未决态。用户在系统设置里改开/关本地网络后，下次进页（或回前台）自动活检即纠正呈现，无需手动重探。

种子态下行附属呈现与探后态逐项同形：行注显示条件（本地网络为「非未检测即显」）、重探标示（非检测中即出）均以状态值判读，种子值与活检值同权，无分叉。

### Diag 三段（装机对账面）

新增打点（判定结果沿用既有 `SET perm request kind=local_network result=*` 行，PC44-5 计数不变）：

- 发起：`SET perm lan probe source=tap|auto`
- 回调：`SET perm lan browser state=ready` / `state=waiting policy_denied=0|1` / `state=failed policy_denied=0|1`
- 保留：`SET perm lan recheck inconclusive kept=<token>`

装机复验判读（主线拉 Diag 对账）：

| 场景 | 应见行序列 | 呈现 |
|---|---|---|
| 首次点按并允许 | probe source=tap → browser state=ready → result=lan_ok | 浏览可用 |
| 退页重进（已允许） | probe source=auto → browser state=ready → result=lan_ok | 浏览可用（不落未检测） |
| 系统设置关闭后进页 | probe source=auto → state=waiting policy_denied=1 → result=denied | 已拒绝 |
| 从未请求过进页 | 无 probe 行 | 未检测（口径内） |

## 断言与验证账

- **PU60-3 改判**（项一）：PERMF 内 pill 玻璃计数锁 1 → 0，同行改字、棘轮净 0，注沿革（原锁意「玻璃圆在位」随用户改判翻转）。
- **[127] PP127-1..5**（Python 普查形态、位于棘轮截断点后、零弱形态增量）：去包裹段内机制 / 首帧种子与解码表 / 复检门与发起分流计数 / 探针状态机与落盘判据 / Diag 三段字面。
- **负对照实跑恰红**：回植玻璃圆 → PP127-1 红（且 PU60-3 计数 1≠0 同红）；摘复检门（auto 改 tap）→ PP127-3 红；摘种子写入 → PP127-2 红。红因逐字对位。
- **swiftc -parse**：app 全 56 文件全过。
- **verify 双跑**：修复后两跑均 854 ✓、绿集 diff 为空；红集 6 行（ipa/Assets.car/开屏两件/语言包/SG49-4，全为无构建产物的环境红），md5 `5c1020d6…`。
- **真基线对账**：以 96e1b47 干净检出（独立 worktree）实跑基线 = 853 ✓、红集 md5 同为 `5c1020d6…` —— 修复后红集与基线逐字相同（零新红），✓ 增量恰为 PP127 一项。PD73 棘轮 CNT=406 / PRES=1408 两跑恒等、未抬帽。
- 沿革注记：本线首轮基线跑与落码编辑交叉（在跑脚本被改），出现段落重读（SG49-4 两现、✓ 虚高 1476），该账已作废、以上述干净检出基线为准——记录在案，后续批次落码前应先等基线跑完。

## 边界

- 未推送、未出包；真机终判（本地网络四景判读表 + 去包裹目检）留下版装机由主线对账。
- 项一其他页面三处登记件未动，待用户或后续批次裁定（ChromeView 返回钮一处若动须全族立项）。
