# 桥实况活动常驻根治（fix_live_activity_scheduling）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-30 14:28 规格：MCP 桥的实况灵动岛条一直常驻、没调用也在跑——改为**只在有实际桥调用时出现；停止调用后 5 秒或 10 秒内自动消失；无调用时不在线；有实际调用方到达时唤醒，调用期间作后台保活增强**。本批按全面排查 + 根治红线落地：起落判据从「连接态」整体换成「实际工作区间」，不在任何消费方打补丁。

分支 `fix/live-activity-scheduling`（worktree `~/workspace/Moment-live-activity`，基线 main 1944d80 / 0.9.82），未推送、未出包，随 0.9.84。

## 一、定因（证据分级）

### proven（源码直读 + grep 普查）

1. **起落判据是连接态、不是调用**：协调器 `BridgeCoordinator.syncBridgeLive()` 以 `want = enabled && isPaired && !opsDisabled && linkState ∈ {connected, connecting, backoff}` 决定桥实况（kind=bridge）在位，由 `setState` 每次状态迁移与回前台各调一次收敛。桥开启并配对后即恒连接 → want 恒真 → 活动恒在位，与有没有调用无关。
2. **心跳/重连/回前台都在反向续命**：20s 心跳保连接不死；断线退避重连中 backoff 仍在 want 的连接态族内；回前台 `syncBridgeLive()` 再刷一遍当前态与 staleDate（+10min）。连接不死，活动不死。
3. **跨进程残留被「认领」而非清扫**：`adoptBridgeActivity` 把上个进程遗留的桥活动登记进本会话续用；`sweepStaleBridgeActivities` 只清「keeping 之外」的重复条，keeping 的那条永不清。活动不随进程消亡（ActivityKit 平台事实），杀进程重开又被认领 → 事实常驻。
4. **end 只在 want 转假时触发**：关桥/解配对/吊销/OPS 禁用才 end（且 linger 15s `.after` 消退）；正常使用中 want 永不转假。
5. **调用面与活动面完全脱钩**：实际调用有现成单点边界——分发器 `BridgeDispatcher.dispatch` 入口 + `done()` 唯一出口漏斗（`recordCall` 同点）；异步工作区间有场景引擎 `begin`/`releaseClaim`、UITest 作业受理/`finish` 两对出入点。旧代码中这些点对桥实况零引用，桥实况只被 syncBridgeLive 驱动（grep 普查证）。

### inferred

- 用户所见「没调用也在线、条常驻」即 1+2+3 的合成结果，与用户一手观察一致。
- 场景/作业均有内建超时收口（run_timeout 机制），工作区间量级远小于活动 staleDate 的 +10min，调度改判后 staleDate 不构成新的消失路径（仍只作系统陈旧标记）。

### unknown

- 无 .ips 参与本问题；系统 FrequentUpdates 节流只影响 update 频次，不影响起落结论。

## 二、根治设计

### 调度状态机（纯核心单点）

新增 `MomentLiveActivity.swift`（Foundation-only 纯状态机 `BridgeLiveScheduler`，宿主可测）：

| 事件 | 前置 | 产出 |
|---|---|---|
| `workBegan(label)` | 不在位 | `.start(trigger: label)`（request 恰一次） |
| `workBegan(label)` | 在位 | `.refresh(label)`（步进刷新、不重建） |
| `workEnded(now)` | 在飞 >1 | `.none`（不落窗起点） |
| `workEnded(now)` | 在飞归零且在位 | `.none`，落 `lastWorkEndAt`（只记账不收口） |
| `tick(now)` | 在位、无在飞、距末次结束 ≥ 5s | `.end(idle-timeout)`（恰一次） |
| `tick(now)` | 其余一切情形（含从未有工作） | `.none` |
| `sessionEnded()` | 在位 | `.end(session-end)`（即刻，不等窗） |
| `sessionEnded()` | 不在位 | `.none` |

工作区间三源同入、都只是 began/ended 的一对计数：① 分发器同步调用（dispatch 入口 → done 出口，含 editor_open 等异步工具的在飞期，done 在其 completion 收口时才走）；② 场景引擎异步 run（begin 受理 + 续跑受理 → releaseClaim 收敛）；③ UITest 作业（run 受理 → finish 入口）。调用间短间隙（<5s）的合并由静默窗承担：workEnded 只记账，收口由 tick 在窗到期时下达，突发调用串不闪烁重建。

### 壳层（MomentLiveOps 桥段整段重写）

- 只执行调度命令，不自设第二判据：start 走既有 `start(kind:.bridge)` 单点（Activity.request 全仓仍恰一处）；refresh 走既有 5s 节流 update；end 走新收口单点 `endBridgeLive`。
- **收口用 `.immediate` dismissal**：`end()` 新增 `immediate` 参（默认 false，操作类 §5.5 口径一字不变），桥收口传 true——显式避开 end 后终态默认可滞留至多 4 小时的系统口径。
- **静默窗 tick**：末次工作结束时起 1s 周期 Timer 巡检调度 `tick`，收口后自停；新工作到达（.start）时停表。
- **request 失败整机回滚**：start 返回 nil（系统关闭实况/不支持）时调度器整体复位为不在位，不留「以为在位」的假账，后续工作到达时重试；Diag `BRIDGE live unavailable` 与 `OPS live skip` 成对留痕（旧降级口径保留）。
- **会话终局**：协调器 `setState` 的终局态（off/unpaired/revoked/opsDisabled）迁移单点调 `bridgeSessionEnded()` 即刻收口；连接态迁移一律不碰实况。回前台观察段的 syncBridgeLive 调用删除——前台返回既不刷新也不续命（驻留量测行 `BRIDGE bg return … live=` 的只读引用保留）。
- **启动清扫**：协调器 `start()` 单点（opsDisabled 早退路之前）调 `sweepBridgeActivitiesAtLaunch()`：现存 kind=bridge 活动经纯核心裁定 `sweepTargets(existing:owned:)`（启动时在管集恒空 → 全清；在管豁免防误扫本会话自有活动）逐条以 `.immediate` 收口。旧 `adoptBridgeActivity` 认领与 keeping 式 sweep 整组退役——常驻存量装机首启即灭。
- **保活增强面不变**：桥实况在位期间同在 sessions 栈内，`hasActive` 恒含它，切后台宽限组合（beginBackgroundTask 护在飞作业收口落盘）自动覆盖；宽限到期不打桥实况 waiting 的守恒保留。
- **唤醒语义的诚实边界**：进程挂起期套接字即断（平台事实），调用无法在挂起态到达；「唤醒」= 调用到达前台/宽限窗内的进程时即时 request 起条，并以在位实况申得宽限护其收口——不宣称挂起期可达。
- **Diag**：`BRIDGE live start tool=<触发工作名>`（场景/作业为 `scenario:<id>` / `uitest:<scenario>` 前缀形态）、`BRIDGE live end reason=<idle-timeout|session-end|sweep>`，起止行后 `flushNow()` 出 1s 节流面（进程随后被杀亦留账）。
- 线程口径：三源钩子与协调器调用都经主队列漏斗到达；壳层入口以 `isMainThread` 兜底转发主队列，调度状态只在主线程改写。

### 退役清单（grep 零残留，注释提名不计）

`syncBridgeLive`（协调器定义 + setState/回前台两调用）、`bridgeLiveSync`、`adoptBridgeActivity`、`sweepStaleBridgeActivities`、want 连接态族判据——定义/调用形态全仓零残留，由 B38-3 改判锁 + LA165-2 连接面零续命锁守恒。

## 三、取值

- **静默窗 5 秒**：用户区间 5–10s 取下限（消失更快、保活损失最小——窗内后续调用零成本合并）。取值单点 = `BridgeLiveScheduler.idleTimeout`，改值只改此处 + LA165-1 取值锁。实际消失时延 ≈ 5s + tick 周期内偏移（<1s）+ 系统呈现拍，恒在用户区间内。
- tick 周期 1s：壳层常量，非调度判据。

## 四、断言（[38] 改判 + 新组 [165] LA165）

- **[38] 等预算改判**（棘轮 [73] 之前组，CNT/PRES 同预算替换）：B38-2 第三腿改锁调度纯核心在位；B38-3 改锁起落单点新形态（旧收敛定义/调用零残留 + setState 终局收口恰 1 + dispatch began/ended 各恰 1）；B38-4 止行改判 `end reason=`（PRES 等量）；B38-5 连通段零引用改指 MomentLiveOps。棘轮实测 CNT 406→405、PRES 1407 不变，均在上限内。
- **LA165-1 表驱动真跑**（宿主 swiftc 编译纯核心 + 内嵌断言体）：start 恰一次 / refresh 不重建 / 部分结束不落窗 / 窗前 tick 不收口 / 窗到 end 恰一次 / 突发串合并重起窗 / 终局即刻恰一次 / 未配对 ended 钳零；**负对照三件**：无工作时 tick 与 sessionEnded 恒 .none（只连接不调用 → 永不产出 start）、清扫裁定在管豁免（自有活动不被误扫）、静默窗取值锁 5。
- **LA165-2 接线锁**：三源钩子计数（分发 1/1、场景 2/1、UITest 1/1）、start 段清扫恰 1、心跳段 MomentLiveOps 零引用（心跳不续命）、回前台段引用恰 1 且为只读量测。
- **LA165-3 壳层形态锁**：`immediate: true` 传参、sweep 原因行、flushNow ≥3、清扫/终局函数在位、窗常量单点。
- **LA165-4 构建接线**：新文件 62 遍 + liveactivity.o ×2 + primary 在位。随本批新增一遍，全仓 36 处「=61 遍」计数锁 + TS95 python 锁同批改判 62（遍数登记链已在 CS88 沿革续写 61→62）。
- **负对照实测**：① `idleTimeout` 回植 300 → LA165-1 恰红 4 条（窗到收口/收口后 inactive/重起窗/取值锁），还原复绿；② 整行删除分发器 ended 钩子 → B38-3 与 LA165-2 恰红，还原复绿。（注释掉钩子行不算真回植——文本锁仍数得到，须整行删除，此量法已实证。）

## 五、验证

- 本机 verify_ios.sh：**944 ✓ / 6 ✗**，红集与基线逐字同集（ipa 不存在、Assets.car、开屏 json ×2、产物语言包、SG49-4——全为无产物环境红），**零新红**；[38] 改判六条与 [165] 四条全绿；改动 Swift 六文件 swiftc -parse 全过。
- 本批零 Rust 改动，cargo 面与基线同构（未重跑，组版 tree 冒烟 cargo 段兜底）。
- 类型级与真机行为留组版 tree 构建段 + 装机目检格（下）。

## 六、装机目检格（0.9.84 装机后）

1. **存量清扫**：0.9.83 时代常驻的桥条，装 0.9.84 后首次启动即消失（Diag 应有 `BRIDGE live end reason=sweep`）。
2. **无调用不在线**：桥开启配对、连接正常，静置数分钟——灵动岛/锁屏无桥条（Diag 无 `BRIDGE live start`）。
3. **调用唤醒**：经桥发任一调用（如 app_state）——条出现，Diag `BRIDGE live start tool=app_state`；连续发数个调用只起一条、不闪烁。
4. **停调消失**：停发调用后约 5–6 秒条消失，Diag `BRIDGE live end reason=idle-timeout`。
5. **长工作覆盖**：跑一个场景（如 recycle_bin_roundtrip）——条覆盖 run 全程（步名 `scenario:recycle_bin_roundtrip`），run 结束后约 5 秒消失。
6. **终局即刻**：有条在位时关桥开关——条即刻消失，Diag `BRIDGE live end reason=session-end`。
7. **保活增强**：调用在飞时切后台——宽限窗内作业收口落盘（Diag `OPS live grace begin`），回前台驻留行 `live=` 与在位状态相符。

## 七、组号提示

本组自编 **[160] LA160**；0.9.84 组版合流时按合流序顺延改判 **[165] LA165**（BG 线同批自编 [160]、先行顺延 [164] BG164），锁值/判据一字不动。本文内组号引用已同步改判为 [165]。
