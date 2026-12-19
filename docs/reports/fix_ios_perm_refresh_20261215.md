# iOS 权限页授权后状态刷新根治（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：现行

用户实报：权限页点推送通知项、系统弹窗授权后，页内仍不显已授权，返回重进才显。

## 定因
`finishRequest` 回调调 `refreshOne(.notifications)`，而该分支为空操作（注释「异步读面，走 refreshAll 的专用回调」）；异步 `getNotificationSettings` 只挂 `refreshAll`（进页/回前台）。授权回调重读落空，状态恒旧态；退页重进触发 refreshAll 才校正。scenePhase 回前台路在系统弹窗场景未必触发，不可依赖。

## 拓展排查（全权限项）
- 同步读面（相机/相册读/相册存/麦克风/FaceID/日历/提醒）：回调经 finishRequest 同步真读，无同病。
- 定位：委托回调 apply，无同病。
- 本地网络：探针 finishLan 收口，无同病。
- 实况/已声明：无请求面。
唯一异步空读面即推送。

## 根治
`refreshOne(kind, logResult:)` 单点收口同步/异步读面：推送分支内 `getNotificationSettings` 回调同拍 apply（logResult 记账并入 apply 单点，PC44-5 计数 3→2 改判）；refreshAll 删专用回调、统一循环；finishRequest 只调 refreshOne(logResult:true)。

## 验证
- verify_ios_static 整档 STATIC ALL PASS，含 PERMREFRESH-1..5 新锁。
- 模拟器严格 27.2 景未跑（settings-permissions 景在册，待合流 audit dispatch）；真机终判未报。不得记达标。
