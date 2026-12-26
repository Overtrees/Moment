# 持续处理与实况呈现

iOS 26 `BGContinuedProcessingTask` 接入（2026-12-26 裁定）：MCP 长操作与插件运行前台发起时登记持续任务，切后台系统续跑、系统进度 UI 可取消；自有实况活动同栈呈现插件名/进度/终态。

## 机制

- 登记单点 `MomentContinuedProcessing.begin`：动态 register（通配 identifier `com.canopies.moment.continued.*`，Info.plist `BGTaskSchedulerPermittedIdentifiers` 登记）+ submit（strategy=.fail，拒即降级）。
- 进度：插件认调用计数/配额，长操作认心跳推进（90% 封顶，终态满格）；无进度更新的任务会被系统过期回收，心跳 2s 驱动。
- 取消/过期：`expirationHandler` 单点断执行面——插件 session 取消置位，后续 `moment.call`/`moment.ui` 全拒 `plugin_cancelled`；实况 aborted 收口；取消后 finish 不翻成功（纯核心 `ContinuedCore`，锁 [316]）。
- 完成：`setTaskCompleted` + 实况终态 + 后台完成通知（尊重桥通知偏好）同源恰一次。
- 呈现：实况 kind=plugin（插件名标题）/bridgeOp（MCP 长操作），五语 `liveops.continued_plugin`/`liveops.cancelled`。

## 诚实边界与签名保留性登记

- 须前台发起：后台触发（快捷指令 Intent、离线队列下发）不登记，降级既有宽限+队列口径，Diag `CONTINUED skip reason=not-foreground`。
- iOS<26 不登记，实况+后台宽限照常。
- identifier 须以 bundle id 为前缀：全能签签名改 Bundle ID 为 `app.tiger4240.lychee1720` 后与登记前缀 `com.canopies.moment` 不符，submit 可能被系统拒——拒即 Diag `reason=submit-failed` 降级，不假装续跑。entitlement 面无新增（`Moment.entitlements` 仅 aps-environment，后台模式 processing 已在 Info.plist）；保留性待真机实证：装包后前台跑插件切后台，看灵动岛系统进度与 Diag `CONTINUED submit/finish` 行。
- 同步在飞的单次工具调用不可强杀，取消断的是后续调用与续跑面；纯计算死循环插件仍占运行位（既有口径不变）。
