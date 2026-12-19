# 实况活动全链排查（fix_live_activity_chain_audit）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


用户 2026-11-30 18:11 指示：实况功能（含生效样式出现的链接面）全面排查，保障按原有设计逻辑正常运行。本批按设计真值源逐环对账：`impl_ios_entitlements_liveops.md` §五（结构/挂点/节制/Diag 原始契约）+ `impl_liveops_design.md`（五 kind × 四形态样式批）+ `impl_bridge_live_keepalive.md`（桥会话形态，已被 LA165 调度改判部分 supersede）+ `fix_live_activity_scheduling.md`（LA165：起落只归实际调用、5s 静默窗、启动清扫）。

分支 `fix/live-activity-chain-audit`（worktree `~/workspace/Moment-live-audit`，基线 main 62c444c7 / 0.9.86），未推送、未出包，随下一组版（0.9.87 已在合流，本线不催它改道）。

## 一、逐环格账

### 调度环

| 格 | 判 | 依据（proven，源码直读 + 既有锁复跑） |
|---|---|---|
| 起点唯一性（三源钩子） | 清 | 分发器 began 在 dispatch 入口（MomentBridgeTools.swift:159）、ended 在 done() 唯一出口漏斗（:167，含异步工具 completion 收口）；场景引擎 began 在受理（MomentBridgeScenarios.swift:900）+ 续跑受理（:1311）、ended 在 releaseClaim（:1120）——finish 与 suspend 两路实读均收敛于此；UITest began 在 run 受理（MomentBridgeUITest.swift:1183）、ended 在 finish 入口（:1389）。计数由 LA165-2 锁守、本批全量复跑绿 |
| 连接/心跳/启动/回前台零入口 | 清 | setState 只在终局态（off/unpaired/revoked/opsDisabled）调 bridgeSessionEnded（MomentBridge.swift:411）；心跳段 MomentLiveOps 零引用、回前台段唯一引用是驻留量测的 bridgeLiveActive 只读（:780）；启动路径只调清扫（LA165-2 锁守、绿） |
| 静默窗计时口径 | 清 | 纯核心：末次结束（inFlight 归零且在位）才落 lastWorkEndAt；壳层 1s tick 巡检；部分结束不落窗、突发串间隙（<5s）以 refresh 合并（LA165-1 表驱动绿） |
| 并发计数 | 清 | 三源共用一台计数；sessionEnded 归零（终局语义）；未配对 workEnded 钳零（LA165-1 负对照绿） |
| request 失败回滚 | 清 | start 返 nil → 调度整机复位、不留假账，后续工作重试；`BRIDGE live unavailable` 与 `OPS live skip` 成对留痕 |
| 后台挂起期 tick 不达 | 登记（平台边界） | 1s Timer 在主 runloop，进程挂起期不触发——收口落在回前台后首个 tick（墙钟口径、≤1s）。「停调约 5–6s 消失」在进程存活（前台/宽限）期成立；挂起期残留由 staleDate +10min 陈旧标记兜底。此为 LA165 设计自选机制，非偏离 |

### 内容环

| 格 | 判 | 依据 |
|---|---|---|
| 桥活动内容与真实状态一致 | 清 | 步名 = 最近一次工作标签（工具名 / `scenario:<id>` / `uitest:<scenario>`，refresh 逐次更新）；标题在 start 以当前语言 `liveops.bridge_session` 定格（属性静态面、ActivityKit 形态本身）；opDetail = 指纹首尾组短记，与设置页同源；无进度（total=nil）与设计一致 |
| 操作类内容 | 清 | scenario（UITest）逐歩 update（done/total）；export/restore 起步 `liveops.running`、终态按结果取 `liveops.done`/`liveops.failed`（defer 全出口收口，MomentLibrary.swift:2347/2559）；bridgeOp 步名恒工具名——§5.3 表「快照落盘完成 → 步名推进一格」的旧措辞已被样式批 §四明文改判（bridgeOp 运行中步名 = 工具名、既有口径不动），判**后续批改判覆盖、非现行偏离** |
| 无调用不残留旧内容 | 清 | 桥收口走 `.immediate` 消退（避开终态默认滞留至多 4h 的系统口径）；终态帧步名沿用末次工作标签、即刻消失 |
| 更新频率/节流 | 清 | 步进 5s 合并（只留最新帧）、phase 翻转立即、end 不节流——桥 refresh 与操作类共用同一 update() 节流面，高频调用串不抖动重建（start 恰一次由纯核心保证） |
| 陈旧标记 | 清 | staleDate = start/update +10min；end 传 nil |

### 样式/呈现环

| 格 | 判 | 依据 |
|---|---|---|
| 锁屏/横幅、灵动岛 expanded/compact/minimal | **阻塞** | 呈现代码齐备（MomentLiveOpsWidget.swift：徽章锚 + kind/phase 图标色单点 + 三区成卡 + keylineTint），但扩展不入包（build-app2.sh `BUNDLE_WIDGET_EXT=0`、ipa 无 PlugIns）——样式回归等用户个人 Developer 账号（卖家路线已关闭），本线只登记不硬造。现阶段真机形态以 0.9.58 开关 A/B 实证为准：活动本体由主程序发起、无扩展时系统仍给灵动岛呈现位，长按为无样式长黑条；关则消失 |
| 链接面（tap 跳转/widgetURL） | 清（设计内无此面） | 设计 §5.2 扩展规格无 widgetURL/深链落点，全仓 grep widgetURL 零命中——无链接面可坏；扩展回归后 tap 走平台默认（打开 App 本体）。不凭空新造链接规格 |
| attributes 静态面 vs content 动态面 | **修（本批）** | §5.5 定值 relevanceScore 50 在三处 ActivityContent（start/update/end）**全漏写**——grep 全仓零命中（proven）；内容整体替换口径下任一处漏写即回落系统默认 0，多实况并存时呈现优先不受控。根治见 §二.1 |
| FrequentUpdates | 清 | plist 两键在位（B34-2 绿）；自节流 5s 远低于系统预算；frequentPushesEnabled 无消费点（推送更新路径不存在——APNs 发送凭据与扩展同门阻塞，登记在 §三） |

### 生命周期环

| 格 | 判 | 依据 |
|---|---|---|
| 启动清扫（桥） | 清 | 协调器 start() 单点、置于 opsDisabled 早退路之前；在管集启动恒空 → 遗留全清、`.immediate` + reason=sweep（LA165-3 锁守、绿） |
| 启动清扫（操作类） | 设计内 | 操作类遗留不扫、亦从不被认领——§5.5 明文以 staleDate 陈旧标记 + 系统 8h 上限收口。与桥的差异有因：桥扫源于旧口径「认领续用 = 事实常驻」，操作类无认领路径。不在本批扩面 |
| 系统侧结束（划掉/回收）后 app 侧自洽 | **修（本批）** | 全仓 `activityStateUpdates` 零命中（proven）：系统面先变、账面恒假——更新遍历不到活动静默打空靶、驻留量测 `live=` 误报、桥活动被划掉后后续调用只 refresh 空靶**不再现**（唤醒语义被划掉一次即死，直到调度自然收口）。根治见 §二.2 |
| 系统侧结束（操作类） | **修（本批）** | 同上：会话账不摘除 → hasActive 恒真（宽限被死会话长期申领）、end() 终局 Diag 行与系统事实脱钩。随 §二.2 同点收敛 |
| 权限被关降级 | 清 | areActivitiesEnabled=false → start 返 nil + skip/unavailable 成对行，桥与操作功能零依赖；权限页 liveStatus() 真读状态、行动作走系统设置深链（全 App 仅此一类——实况无 App 内请求 API，永不弹窗索取，符合惰性授权口径） |
| 宽限组合 | 清 | didEnterBackground 以 hasActive 申 beginBackgroundTask、桥同在 sessions 自动覆盖；expireGrace 跳过桥 waiting（B38-5 锁守、绿）；grace begin/end 成对 |

### 运维（ops）影响面

| 格 | 判 | 依据 |
|---|---|---|
| ops 对实况的辖域 | 登记 | OpsStep 无实况步名；ops 仅经 `OpsStep.bridge` → 协调器 opsDisabled 态 → bridgeSessionEnded 间接辖桥实况。操作类实况无 ops guard——与救援设计口径自洽（guard 点辖初始化步与功能模块；forceSafeMode 经受限工具集收缩 bridgeOp 暴露面）。若未来需远程关停实况，须新立 OpsStep 步名——属新规格，报账在此、不在本批发明 |

## 二、根治（两处，均为单点收口、无消费方补丁）

### 1. relevanceScore 补齐（设计 §5.5）

`MomentLiveOps` 新增常量单点 `static let relevanceScore: Double = 50`，start / send（update）/ end 三处 ActivityContent 同值写入。原三处皆漏（grep 零命中），多实况并存（如场景 + 导出同时在位）时呈现优先恒为系统默认。

### 2. 系统侧结束观察与收敛（生命周期环）

- 纯核心 `BridgeLiveScheduler.externalEnded()`：在位清账（active=false、清窗），**在飞计数保留**（在飞工作收尾照常、后续新工作因 active=false 重新 `.start`——被划掉不杀唤醒语义）；返回是否确曾在位，供壳层记账分流。
- 壳层 `start()` 成功后逐活动挂 `observeActivityState`（`activityStateUpdates`，`.dismissed`/`.ended` 触发，`#if canImport(ActivityKit)` 同文件既有口径）；收敛单点 `reconcileSystemEnded(id:)`（主线程漏斗同既有形态）：摘会话账（自家 end 已摘时恒空转、不重复记行）；桥活动清 bridgeLiveId + 调度清账 + 停表，Diag `BRIDGE live end reason=system`（与 idle-timeout/session-end/sweep 同行式）+ flushNow；操作类补终局行 `OPS live end … result=system`（其后该操作自身 end() 因账已摘恒空转，OPS 账 start/end 仍成对）。

## 三、阻塞面清单（既定边界，本线不硬造）

1. **样式本体**：锁屏/灵动岛四形态的样式呈现在扩展内，扩展入包等用户个人 Developer 账号（profile 须覆盖 `com.canopies.moment.liveops`）；现阶段真机为系统无样式呈现（长黑条，0.9.58 A/B 实证）。
2. **推送更新/远程唤醒**：APNs 发送凭据（.p8/推送证书）须 App ID 所属团队签发，与 iCloud 容器、扩展入包同门——账号就绪后一次办齐。在此之前实况更新只发生在前台与回前台机会点（平台事实，设计 §六诚实口径不变）。
3. **设计可达部分与阻塞部分的分界**：调度/内容/生命周期/降级四面在主程序内已全量可达且本批对账完毕；**不可达的只有「样式长什么样」与「推送驱动更新」两件**，均卡在同一道账号门，无主程序侧等价替代。

## 四、今晚实证（2026-11-30 18:08–18:11 桥会话窗口）

**unknown（取不到，不编）**：本批三次经桥 `diag_search`（query=`BRIDGE live`）均回 `app_offline`（审计时段 App 无实时连接），该窗口的起止行未能回读。预期应有形态（供下次前台窗口回读对账、非结论）：GC + 回收两景连跑期间 `BRIDGE live start tool=scenarios_run`（或 `scenario:attachment_gc_roundtrip` 步名刷新）起条、run 结束后约 5s `BRIDGE live end reason=idle-timeout`、OPS live 起止成对。回读口径：App 回前台后 `diag_search "BRIDGE live"` 与 `diag_search "OPS live"`（scope=today、当天环 2000 行——若其后 Diag 流量已把该窗口挤出环，则永久不可回读、维持 unknown）。

## 五、断言与验证

新增 verify 组 **[173] LA173**（组号沿革：本线自编 [173]；0.9.87 组版三线已先行占用 [173] 起组号，本组随其后组版按合流序顺延、锁值/判据一字不动）：

- **LA173-1 表驱动真跑**：externalEnded 行为表（在位清账返 true / 在飞保留 / 收尾照常 / 无幻影 end / 不落窗 / 被划掉后重新 start 且静默窗照常收口 / 窗内被收走清窗）+ 负对照（从未在位恒 false、状态零变化）。本机宿主 swiftc 编译真跑 **LIVE_EXT_PASS**；变异负对照（externalEnded 空转回植）实测恰红 6 条。
- **LA173-2 接线锁**：`activityStateUpdates` 恰 1、`reconcileSystemEnded` 恰 3（定义 + 观察回调 + 主线程兜底）、`func externalEnded` 恰 1、壳层调用恰 1、`reason=system` 行在位。变异负对照（整行删观察/删收敛）计数归零恰红（实测）。
- **LA173-3 relevanceScore 锁**：常量单点恰 1、`Self.relevanceScore` 写入恰 3。变异负对照（摘一处写入）计数 2 恰红（实测）。

本机验证：

- 两改动 Swift 文件 `swiftc -parse` 零诊断。
- verify_ios.sh 全量（摘除中段旧 [116] 汇总门之副本，沿 BG 线先例）：**986 ✓ / 6 ✗**——6 红与基线逐字同集（ipa/Assets.car/开屏 json ×2/产物语言包/SG49-4，全为无产物环境红），**零新红**；既有实况组 B34（9）/ B38（6）/ LV62（5）/ LA165（4）全绿守恒；[173] 三条全绿。原版脚本（带门）在本机于门处止步、同基线形态（门前 962 ✓ / 同 6 红）。
- 类型级编译随组版 tree 冒烟覆盖（本机止步 parse + 纯核心真跑，与各线同界）：`activityStateUpdates`（iOS 16.1+）、`ActivityContent` 的 relevanceScore 形参（16.1+）均在部署目标 17 内。
- 棘轮 [73] 不受影响：本组置于 [73] 组之后、分类器截断面之外；pre-[73] 断言零改动。

## 六、装机目检格（随组版）

1. **划掉收敛（新）**：桥调用起条后在锁屏划掉它 → Diag `BRIDGE live end reason=system`；紧接再发任一调用 → 条**重新出现**（新 `BRIDGE live start`，非 refresh 空转）。
2. **操作类划掉（新）**：uitest_run 起条后划掉 → `OPS live end … result=system` 一行，作业本体照常跑完、结果面零影响。
3. **LA165 七格照旧**：存量清扫 / 无调用不在线 / 调用唤醒 / 停调约 5–6s 消失 / 长工作覆盖 / 终局即刻 / 保活增强（组版复跑）。
4. **今晚窗口回读**：装机后主线经桥回读 §四两查询（若未被环挤出），与 18:08–18:11 调用时点对账后补记本节。
5. 样式四格（impl_liveops_design §八）继续冻结待扩展回归，不在本版目检范围冒充。
