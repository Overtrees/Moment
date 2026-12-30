# 持续处理与实况呈现

iOS 26 `BGContinuedProcessingTask` 接入（2026-12-26 裁定）：MCP 长操作与插件运行前台发起时登记持续任务，切后台系统续跑、系统进度 UI 可取消；自有实况活动同栈呈现插件名/进度/终态。2026-12-30 19:57 用户裁定改按实际调用触发（取代同日裁定 A 待命登记）：无调用不登记、岛面不挂；首个实际调用前台到达时登记一枚桥会话，执行+完成短驻+60s 尾驻后清退，尾驻窗内新调用复用续命，长工作在飞续期保活，关桥/终局收口。机制边界：持续处理任务官方口径前台发起（starts in the foreground），桥保活与登记本是同物——无待命登记即无后台常连，进程挂起后后台调用无法唤醒新登记，走中继离线队列回前台顺序下发。

## 机制

- 登记单点 `MomentContinuedProcessing.begin`（长操作/插件）与 `beginBridgeSession`（桥会话，幂等至多一枚、不另起实况）：动态 register + submit（strategy=.fail，拒即降级）。identifier 前缀按实际 Bundle ID 运行时派生，Info.plist `BGTaskSchedulerPermittedIdentifiers` 双前缀通配登记（原包名 + 全能签改名 `app.tiger4240.lychee1720`，bg processing/refresh 同式）。
- 进度：插件认调用计数/配额，长操作与桥会话认心跳推进（90% 封顶，终态满格）；心跳步进认总量比例（每拍约 0.2%，桥会话总量 86400 固定 +1 时仅 0.001%/拍肉眼恒停初值，2026-12-30 真机照片后改），心跳同拍 bump 刷新行内快照并调 `MomentLiveOps.update` 驱动灵动岛/锁屏进度（只写系统 Progress 时实况 done 恒停 0）；无进度更新的任务会被系统过期回收，心跳 2s 驱动。
- 取消/过期：`expirationHandler` 单点断执行面——插件 session 取消置位，后续 `moment.call`/`moment.ui` 全拒 `plugin_cancelled`；实况 aborted 收口；取消后 finish 不翻成功（纯核心 `ContinuedCore`，锁 [316]）；待命保活会话被系统过期收走属正常收口（`markNormalEnd`→回系统成功、Diag `CONTINUED expired-standby`）；但过期后回 success 不覆盖系统失败呈现（官方口径系统过期=任务失败；2026-12-30 301 真机 19:20 登记、19:38 expired-standby finish ok=true、19:46 锁屏仍「桥连接/任务失败」），根治为过期前主动续期：登记后 10min（观测过期 13–17min）正常收口+续登记新会话（Diag `CONTINUED standby-renew`，续登记被拒降级队列、岛面呈完成不呈失败）。
- 完成：`setTaskCompleted` + 实况终态 + 后台完成通知（尊重桥通知偏好）同源恰一次。
- 呈现（2026-12-30 用户定版按次）：桥任务按次显示本次处理进度细节（已完成/已发起计数+步名，后台任务页与灵动岛/锁屏同账）与完成态提示，完成短驻 5s 消退不挂着，下次桥任务发出同理重新调起显示（窗内到达同条转回进行中、计数续增）；调用触发会话不入任务行；岛面副题贴合当前状态：执行中=工具名+计数、完成/失败终态词短驻后尾驻清退岛面消失，标题副题永不重复（2026-12-30 真机 301 副题回落标题同词根治，diag `CONTINUED island-title title= sub=` 可判读）；失败态同短驻消退（原失败实况留 10min、启动清扫闪失败相位、待命过期发失败通知三处整替：失败计数认真实执行失败判据单源 `BridgeLiveScheduler.countsAsFailure`（诊断/探针/参数类 `invalid_params`/权限门/查无此件不翻岛失败态，调用记录仍记真码）、清扫认完成态、待命过期不发任务通知）；灵动岛 compact/minimal 认进度环+中心图标（黑圆内仅小图标无进度未适配整替），compact trailing 认计数——此三态为自有 widget 扩展样式（`MomentLiveOpsWidget.swift` 展开/紧凑/极简齐全），但 `BUNDLE_WIDGET_EXT=0` 未捆绑时三态全不渲染、真机岛面是持续处理系统面：系统只收标题/副题/`Progress` 分数自绘三态，展开态显标题+副题+进度故正常，紧凑完成态左图标右 ✓ 正常，右滑极简态只剩左图标、右侧大片空黑（2026-12-30 真机 301 三图实证）：系统面极简 trailing 不给内容、app 输入面只有标题/副题/`Progress` 分数三件，无 trailing 图标/计数驱动口，改副题与分数只影响展开态与紧凑分数面、补不了极简空缺（能力边界非代码缺陷）。无扩展时 `MomentLiveOps.start` 运行时探测 `PlugIns/MomentLiveOpsWidget.appex` 不在包即不 `Activity.request`（前台假成功=假在位、后台 visibility 连发同源根治，diag 每进程一行 `reason=no-widget-ext`），恢复捆绑自动放行。三态真样式恢复条件=签名 profile 覆盖扩展 id（现行卖家显式 id `app.tiger4240.lychee1720` 非通配、扩展 id 不在覆盖内，两种 id 形态小包实测均装不上判死；须个人/付费开发者账号自有 profile 覆盖主程序+扩展，开关置 1 即恢复）。实况 kind=plugin（插件名标题）/bridgeOp（MCP 长操作）/bridge（按次桥任务），五语 `liveops.continued_plugin`/`liveops.cancelled`。

## 诚实边界与签名保留性登记

- 须前台发起：后台触发（快捷指令 Intent、离线队列下发）不登记，降级既有宽限+队列口径，Diag `CONTINUED skip reason=not-foreground`。
- iOS<26 不登记，实况+后台宽限照常。
- 签名身份口径（2026-12-30 用户裁定）：现行签名身份 `app.tiger4240.lychee1720` 先同步用它，前缀/登记以它为准；个人账号到位后同步回正式包名 `com.canopies.moment`。派生机制使两身份零代码切换，双前缀登记保留。identifier 前缀已按实际 Bundle ID 派生+双前缀登记（2026-12-30，此前写死原包名在改名签名下 submit 大概率被拒、续跑可能从未生效；diag 坐实待 app 回前台执行已入队 diag_search）。拒即 Diag `reason=submit-failed` 降级，不假装续跑。entitlement 面无新增（`Moment.entitlements` 仅 aps-environment，后台模式 processing 已在 Info.plist）。持续处理为有限时长任务、系统可过期、用户可在系统 UI 取消，非永久守护；过期后仍靠离线队列+回前台重连。真机判据（调用触发口径）：无调用时岛面不挂且无 `bridge-session begin` 行；前台发桥调用后岛面出现（`bridge-session begin`+`submit` 行），切后台在飞工作续跑，完成约 65s 后岛面消失（`bridge-session idle-end` 行）；挂起后后台调用入队、回前台下发。
- 同步在飞的单次工具调用不可强杀，取消断的是后续调用与续跑面；纯计算死循环插件仍占运行位（既有口径不变）。

- 实况开关门控 BG 系统面（2026-12-30 全面排查缺格）：开关关=桥会话不登记（含续期，diag `CONTINUED bridge-session skip reason=live-off` 去重一行）且在位会话即刻收口岛面消退；开=恢复登记资格，首个实际调用到达即登记（调用触发口径不变，diag `CONTINUED live-switch on=1/0`）。长操作 `begin` 不认此门。
- 实况点按深链：锁屏卡与灵动岛 `widgetURL` 同认 `moment://background-tasks`（scheme 登记 Info.plist 生成点），主 App `onOpenURL` 入系统面请求队列直达扩展「后台任务」页（冷启 pending 留存）；未知 scheme/host 记 `SYS27 deeplink unknown` 不假装处理。锁 CC316 `live_switch_gates_bg`/`widget_deeplink` 负对照。
- BGAppRefresh 兜底补读（2026-12-30 等价调研推荐1）：调用触发+60s 尾驻+离线队列维持，叠加 `BGAppRefreshTask` 机会窗（earliest 15min，fetch+processing 后台模式与双前缀 identifier 既有声明零新增）。唤醒窗单点 `MomentBgRefresh.handle`（MomentOps.swift）：续排下一窗先行，窗内连桥（中继 welcome 后自动下发排队调用、顺序去重认中继口径）等队列排空（`queue_status pending=0` 判稳 2s）、diag 异常拍经 `BridgeEventHub.flushDiagNow` 冲发中继、自限 25s 有界收口恰一次 `setTaskCompleted`（过期同门），diag `OPS bg-refresh wake/done src=bg-refresh`。桥关/未配对/OPS 禁用即刻收口不占窗。诚实口径：机会窗系统按使用习惯调度、不保证周期，兜底补读非实时常连全量等价；真机判据认 wake/done 决策行与队列下发。锁 [434] 负对照。
