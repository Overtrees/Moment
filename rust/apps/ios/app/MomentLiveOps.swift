import Foundation
import UIKit
#if canImport(ActivityKit)
import ActivityKit
#endif
#if canImport(BackgroundTasks)
import BackgroundTasks
#endif
#if canImport(UserNotifications)
import UserNotifications
#endif

// Live Activity 操作期保活封装（权限/实况批，定案
// impl_ios_entitlements_liveops.md §五）：长操作（场景
// 运行 / 桥长操作 / 导出导入）的可见存在感 + 一键回
// 前台 + 切后台数十秒宽限。实况不是进程永生手段：
// 挂起期不可达是平台事实，本文件不扩张稳定性批的
// 保证域（§六诚实口径）。
//
// 桥实况（fix_live_activity_scheduling 改判，
// 原 impl_bridge_live_keepalive 的连接态长驻口
// 径退役）：同栈再承一种形态（kind=bridge）——
// 起落只由实际桥工作驱动（调度纯核心
// BridgeLiveScheduler，MomentLiveActivity.
// swift），连接/心跳/重连一律不启动不续命；末
// 次工作结束 5s 静默窗到期即 .immediate 收口。
// 在位期间只做两件真事：切后台时以在位实况申
// 得后台宽限窗护在飞作业收口、锁屏呈现当前工
// 作；不改变连通语义、不延长挂起后的套接字
// 寿命。
//
// 节制口径（§5.5）：步进更新最小间隔 5s、间隔内只留
// 最新一帧；终态与 phase 翻转不节流；staleDate =
// start +10min；完成/失败同 15s 短驻消退。
// Diag 五式：OPS live start/update/end/skip/grace。

enum LiveOpResult {
    case ok, failed, aborted
    var diagWord: String {
        switch self {
        case .ok: return "ok"
        case .failed: return "failed"
        case .aborted: return "aborted"
        }
    }
    var phase: LiveOpPhase {
        switch self {
        case .ok: return .done
        case .failed, .aborted: return .failed
        }
    }
}

final class MomentLiveOps {
    static let shared = MomentLiveOps()

    /// BG identifier 前缀按实际 Bundle ID 派生
    /// （与持续处理同源口径：签名改包名后仍以
    /// 实际 bundle 为前缀，Info.plist 双前缀登
    /// 记；写死原包名在改名签名下登记失效）。
    static var processingTaskId: String {
        (Bundle.main.bundleIdentifier
            ?? "com.canopies.moment")
            + ".bg.processing"
    }
    static var refreshTaskId: String {
        (Bundle.main.bundleIdentifier
            ?? "com.canopies.moment")
            + ".bg.refresh"
    }

    /// 呈现相关性（设计 §5.5 定值 50）：多实况
    /// 并存时系统按此排定呈现优先；start /
    /// update / end 三处 ActivityContent 须同
    /// 值写入——内容整体替换口径下任一处漏写
    /// 即回落系统默认 0（本批 fix_live_
    /// activity_chain_audit 补齐：原三处皆漏）。
    static let relevanceScore: Double = 50

    /// 相关性按 kind 分档（2026-12-30 全面排
    /// 查）：多实况并存系统只显一枚紧凑面，
    /// 用户主动长操作（导出/恢复）压过桥待命
    /// 类呈现；桥按次工作居中。单点派生，
    /// start/update/end 同认此函数不散写。
    static func relevanceScore(
        for kind: LiveOpKind) -> Double {
        switch kind {
        case .export, .restore: return 60
        case .plugin: return 55
        case .scenario, .bridgeOp: return 50
        case .bridge: return 40
        }
    }

    private struct Session {
        var kind: LiveOpKind
        var title: String
        var lastSentAt: Date
        var lastSentState: (phase: LiveOpPhase, step: String,
                            done: Int, total: Int?)?
        var pending: (phase: LiveOpPhase, step: String,
                      done: Int, total: Int?)?
        var flushWork: DispatchWorkItem?
    }

    /// stepLabel 阶段名映射（锁定批三）：灵动
    /// 岛/锁屏只显阶段名，不直显内部标签（桥
    /// 工具名/scenario:id/uitest:名/景名 slug
    /// 皆内部标识，锁屏可见面不泄工具与景细
    /// 节）。已是本地化阶段词（完成/失败/进行
    /// 中/取消/插件运行等）原样通过；描述性步
    /// 名（无下划线/点/冒号的自然语）通过；
    /// 其余标识形归「进行中」，scenario/uitest
    /// 前缀归「场景运行」。Diag 仍记原 step
    /// （内部账面不丢）。
    static func stageLabel(_ step: String) -> String {
        if step.isEmpty { return step }
        let stageWords = [
            "liveops.done", "liveops.failed",
            "liveops.running", "liveops.cancelled",
            "liveops.continued_plugin",
            "liveops.scenario", "liveops.export",
            "liveops.import",
            "liveops.bridge_session",
        ].map { Lang.t($0) }
        if stageWords.contains(step) { return step }
        if step.hasPrefix("scenario:")
            || step.hasPrefix("uitest:") {
            return Lang.t("liveops.scenario")
        }
        if step.contains("_") || step.contains(":")
            || step.contains(".") {
            return Lang.t("liveops.running")
        }
        // 纯 ASCII slug（景名/工具名形）归进行
        // 中；含非 ASCII 的描述性步名通过。
        if step.allSatisfy({ $0.isASCII }) {
            return Lang.t("liveops.running")
        }
        return step
    }

    private var sessions: [String: Session] = [:]
    private var graceTask: UIBackgroundTaskIdentifier = .invalid

    private init() {}

    // ── 可用性 ──────────────────────────────────────

    private var activitiesEnabled: Bool {
        // 16.1 可用性门随部署目标 17.0（2026-
        // 11-30 裁定）恒真退役；canImport 为
        // SDK 编译面判据、保留（本文件同式）。
        #if canImport(ActivityKit)
        return ActivityAuthorizationInfo()
            .areActivitiesEnabled
        #endif
        return false
    }

    private var osSupportsLive: Bool {
        #if canImport(ActivityKit)
        return true
        #endif
        return false
    }

    /// 自有样式扩展是否真在包内（运行时探测
    /// PlugIns，不认构建开关字面防漂移）：
    /// BUNDLE_WIDGET_EXT=0 过渡期 appex 未捆绑，
    /// Activity.request 前台虽回成功、系统无
    /// 扩展可绘制三态（展开/紧凑/极简全不渲
    /// 染，diag start ok 是假在位），后台则
    /// visibility 连发 skip（2026-12-30 真机
    /// 301：19:21 start ok、19:23 起 visibility
    /// 连发，岛面实为持续处理系统面）。无扩
    /// 展即不 request，呈现单认系统面
    /// （updateTitle+Progress）；profile 覆盖
    /// 扩展 id 恢复捆绑后探测自动放行，零改
    /// 码。三态样式本体在
    /// MomentLiveOpsWidget.swift 齐全，缺的
    /// 只是捆绑资格。
    static var widgetExtensionBundled: Bool {
        Bundle.main.url(
            forResource: "MomentLiveOpsWidget",
            withExtension: "appex",
            subdirectory: "PlugIns") != nil
    }
    private var noWidgetLogged = false

    // ── 起 / 更 / 止 ─────────────────────────────────

    /// 启动实况。返回 activityId（不可用时 nil 并记
    /// skip 行）。调用方只在长操作集成员资格下调用
    /// （短操作不启的判据在挂点侧，见各挂点注释）。
    @discardableResult
    func start(kind: LiveOpKind, title: String,
               step: String, total: Int?,
               detail: String = "",
               icon: String = "",
               tint: String = "") -> String? {
        guard osSupportsLive else {
            DiagLog.shared.log(.info,
                "OPS live skip reason=unsupported-os src=liveops")
            return nil
        }
        guard Self.liveActivityEnabled else {
            DiagLog.shared.log(.info,
                "OPS live skip reason=user-off src=liveops")
            return nil
        }
        guard activitiesEnabled else {
            DiagLog.shared.log(.info,
                "OPS live skip reason=disabled src=liveops")
            return nil
        }
        guard Self.widgetExtensionBundled else {
            // 无扩展不假 request（见探测注）：每
            // 进程记一行定因，不连发淹没真问题。
            if !noWidgetLogged {
                noWidgetLogged = true
                DiagLog.shared.log(.info,
                    "OPS live skip "
                    + "reason=no-widget-ext "
                    + "src=liveops")
            }
            return nil
        }
        #if canImport(ActivityKit)
        let attrs = OpsActivityAttributes(
            opKind: kind, opTitle: title,
            opDetail: detail, opIcon: icon,
            opTint: tint)
        let state = OpsActivityAttributes.ContentState(
            phase: .running,
            stepLabel: Self.stageLabel(step),
            done: 0,
            total: total, updatedAt: Date())
        do {
            // 请求走 ActivityContent 形态单点（原
            // 16.1 contentState 旧式随部署目标
            // 17.0 退役，2026-11-30 裁定；B38-2
            // request 计数 2 → 1 随批改判）。
            let activity = try Activity.request(
                attributes: attrs,
                content: ActivityContent(
                    state: state,
                    staleDate: Date()
                        .addingTimeInterval(600),
                    relevanceScore: Self.relevanceScore(
                            for: kind)),
                pushType: nil)
            let id = activity.id
            sessions[id] = Session(
                kind: kind, title: title,
                lastSentAt: Date(),
                lastSentState: (.running, step, 0, total),
                pending: nil, flushWork: nil)
            observeActivityState(activity)
            DiagLog.shared.log(.info,
                "OPS live start kind=\(kind.rawValue) "
                + "id=\(String(id.prefix(8)))")
            return id
        } catch {
            DiagLog.shared.log(.warn,
                "OPS live skip reason=request-failed "
                + "err=\(String(describing: error).prefix(80)) "
                + "src=liveops")
            return nil
        }
        #endif
        return nil
    }

    /// 步进更新（5s 节流合并；phase 翻转立即发）。
    func update(id: String?, step: String, done: Int,
                total: Int?, phase: LiveOpPhase = .running) {
        guard let id, var s = sessions[id] else { return }
        let frame = (phase: phase, step: step, done: done,
                     total: total)
        let phaseFlip = s.lastSentState != nil
            && s.lastSentState!.phase != phase
        if phaseFlip
            || Date().timeIntervalSince(s.lastSentAt) >= 5 {
            send(id: id, frame: frame)
        } else {
            s.pending = frame
            sessions[id] = s
            if s.flushWork == nil {
                let work = DispatchWorkItem { [weak self] in
                    self?.flushPending(id: id)
                }
                s.flushWork = work
                sessions[id] = s
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 5, execute: work)
            }
        }
    }

    private func flushPending(id: String) {
        guard var s = sessions[id] else { return }
        s.flushWork = nil
        sessions[id] = s
        if let p = s.pending {
            s.pending = nil
            sessions[id] = s
            send(id: id, frame: p)
        }
    }

    private func send(id: String,
                      frame: (phase: LiveOpPhase, step: String,
                              done: Int, total: Int?)) {
        guard var s = sessions[id] else { return }
        s.lastSentAt = Date()
        s.lastSentState = frame
        s.pending = nil
        sessions[id] = s
        #if canImport(ActivityKit)
        let state = OpsActivityAttributes.ContentState(
            phase: frame.phase,
            stepLabel: Self.stageLabel(frame.step),
            done: frame.done, total: frame.total,
            updatedAt: Date())
        Task {
            for activity in Activity<
                OpsActivityAttributes
            >.activities where activity.id == id {
                await activity.update(
                    ActivityContent(
                        state: state,
                        staleDate: Date()
                            .addingTimeInterval(600),
                        relevanceScore:
                            Self.relevanceScore(
                                for: s.kind)))
            }
        }
        #endif
        DiagLog.shared.log(.trace,
            "OPS live update id=\(String(id.prefix(8))) "
            + "step=\(frame.step) "
            + "done=\(frame.done)/"
            + (frame.total.map(String.init) ?? "-"))
    }

    /// 终态收口（不节流）：完成/失败同 15s 短驻
    /// 消退不挂着。linger 非空时覆盖
    /// 消退时长。immediate 时以 .immediate 即刻
    /// 消退（桥实况收口专用：end 后系统默认口径
    /// 可把终态滞留至多 4h，用户「停调后数秒内
    /// 消失」规格下必须显式避开；操作类不传此
    /// 参、§5.5 口径不变）。
    func end(id: String?, result: LiveOpResult,
             step: String,
             linger: TimeInterval? = nil,
             immediate: Bool = false) {
        guard let id, let s = sessions[id] else { return }
        s.flushWork?.cancel()
        sessions[id] = nil
        #if canImport(ActivityKit)
        let state = OpsActivityAttributes.ContentState(
            phase: result.phase,
            stepLabel: Self.stageLabel(step),
            done: s.lastSentState?.done ?? 0,
            total: s.lastSentState?.total,
            updatedAt: Date())
        let dismissal: ActivityUIDismissalPolicy =
            immediate ? .immediate
            : linger.map {
                .after(Date().addingTimeInterval($0))
            } ?? .after(
                // 完成/失败同短驻消退不挂着
                // （2026-12-30 定版；原失败留
                // 10min 读作任务失败常驻）。
                Date().addingTimeInterval(15))
        Task {
            for activity in Activity<
                OpsActivityAttributes
            >.activities where activity.id == id {
                await activity.end(
                    ActivityContent(
                        state: state, staleDate: nil,
                        relevanceScore:
                            Self.relevanceScore(
                                for: s.kind)),
                    dismissalPolicy: dismissal)
            }
        }
        #endif
        DiagLog.shared.log(.info,
            "OPS live end id=\(String(id.prefix(8))) "
            + "result=\(result.diagWord)")
    }

    // ── 系统侧结束观察（fix_live_activity_
    // chain_audit 生命周期环）────────────────
    //
    // 本进程 request 的活动逐个挂 activity
    // StateUpdates：用户在锁屏/灵动岛划掉、或
    // 系统回收/到时收走时，系统面先于我方账面
    // 变化——原先全仓无观察面，账面恒假：更
    // 新打空靶（遍历不到活动、静默 no-op）、
    // 驻留量测 live= 误报、桥活动被划掉后后续
    // 调用只 refresh 空靶、活动不再现（唤醒语
    // 义被划掉一次即死）。收敛收口 reconcile
    // SystemEnded 单点；自家 end 的状态回声到
    // 达时账面已摘除，收敛恒空转、不重复记行。

    #if canImport(ActivityKit)
    private func observeActivityState(
        _ activity: Activity<OpsActivityAttributes>) {
        let id = activity.id
        Task { [weak self] in
            for await state
                in activity.activityStateUpdates {
                if state == .dismissed
                    || state == .ended {
                    DispatchQueue.main.async {
                        self?.reconcileSystemEnded(
                            id: id)
                    }
                    break
                }
            }
        }
    }
    #endif

    /// 系统侧结束收敛（主线程单点）：会话账摘
    /// 除；桥活动经调度纯核心 externalEnded
    /// 清在位账 + 停表、记 reason=system（与
    /// idle-timeout/session-end/sweep 同行
    /// 式）；操作类以 result=system 补终局行
    /// （其后该操作的 end() 因账已摘除恒空转，
    /// OPS 账 start/end 仍成对）。
    private func reconcileSystemEnded(id: String) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.reconcileSystemEnded(id: id)
            }
            return
        }
        let had = sessions[id] != nil
        sessions[id]?.flushWork?.cancel()
        sessions[id] = nil
        if id == bridgeLiveId {
            bridgeLiveId = nil
            if bridgeScheduler.externalEnded() {
                stopBridgeIdleTimer()
                DiagLog.shared.log(.info,
                    "BRIDGE live end reason=system")
                DiagLog.shared.flushNow()
            }
        } else if had {
            DiagLog.shared.log(.info,
                "OPS live end id="
                + "\(String(id.prefix(8))) "
                + "result=system")
        }
    }

    // ── 桥实况调度（fix_live_activity_scheduling）──
    //
    // 与操作类共用 sessions 栈与节流口径（步进 5s
    // 合并、phase 翻转立即发、staleDate +10min），
    // 不另起第二套实况栈。起落判据收敛到调度纯
    // 核心 BridgeLiveScheduler（MomentLive
    // Activity.swift）一台状态机：本段只执行其
    // 命令（request/update/end.immediate），不自
    // 设第二判据。连接/心跳/重连/前后台在本段零
    // 入口——旧 bridgeLiveSync 的连接态收敛与残
    // 留认领（adopt）整组退役：无实际工作即无
    // 条，末次工作结束 5s 静默窗到期即收口，会
    // 话终局（协调器 setState 终局态）即刻收口，
    // 跨进程遗留由启动清扫一次全清。
    // 实况被系统设置关闭/系统不支持时 start 返回
    // nil：调度只摘在位账、计数保留收口，后
    // 续工作到达时重试 request，桥功能零依赖于
    // 它（降级口径，Diag 以 BRIDGE live
    // unavailable 与 OPS live skip 成对留痕）。
    // 桥实况同在 sessions 内，hasActive 恒含它：
    // 在位期间切后台时 appDidEnterBackground 的
    // 宽限组合自动覆盖——宽限窗（约 30s、系统给
    // 定）内进程未挂起，在飞调用与场景 journal
    // 得以收口落盘（调用期间的后台保活增强面）；
    // 宽限过后照常挂起，本段不宣称宽限窗之外的
    // 任何存活。
    // Diag：BRIDGE live start tool=<触发工作名>
    // / BRIDGE live end reason=<idle-timeout|
    // session-end|sweep|system>（system = 系统
    // 侧结束经状态观察收敛，见系统侧结束观察
    // 段），起止行后 flushNow 出 1s 节流面
    // （进程随后被杀亦留账）。
    // 线程口径：三源钩子与协调器调用都经主队列
    // 漏斗到达（分发在 handleFrameOnMain、引擎
    // 步进在 main 跳板、协调器状态机在 main）；
    // 入口仍以 isMainThread 兜底转发，调度状态
    // 只在主线程被改写。

    private var bridgeScheduler = BridgeLiveScheduler()
    private var bridgeLiveId: String?
    private var bridgeIdleTimer: Timer?
    /// 在位活动的步名（最近一次工作的标签）：收
    /// 口终态帧沿用，不另造文案。
    private var bridgeLiveStep = ""

    var bridgeLiveActive: Bool { bridgeLiveId != nil }

    /// 工作开始（三源单点入口：分发器 dispatch /
    /// 场景引擎受理 / UITest 作业受理）：调度裁
    /// 定 start 才真 request（恰一次），refresh
    /// 只步进刷新步名（不重建、不闪烁）。
    /// title/detail 由调用方以当前语言包与指纹
    /// 短记定格（与设置页同源），本段不加工。
    func bridgeWorkBegan(label: String, title: String,
                         detail: String) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.bridgeWorkBegan(
                    label: label, title: title,
                    detail: detail)
            }
            return
        }
        switch bridgeScheduler.workBegan(label: label) {
        case .start:
            stopBridgeIdleTimer()
            bridgeLiveStep = label
            // 按次呈现：进度细节认调度计数
            // （已完成/已发起），不认待命会话。
            if let id = start(
                kind: .bridge, title: title,
                step: label,
                total: bridgeScheduler.begun,
                detail: detail) {
                bridgeLiveId = id
                update(id: id, step: label,
                       done: bridgeScheduler.completed,
                       total: bridgeScheduler.begun,
                       phase: .running)
                DiagLog.shared.log(.info,
                    "BRIDGE live start tool=\(label)")
                DiagLog.shared.flushNow()
            } else {
                // request 失败（后台 visibility 等）：
                // 只摘活动在位账，计数/在飞保留——
                // 本对工作照常 ended 收口、后台任务
                // 页快照照常完成清退，下个工作重试
                // start。旧整机回滚清计数致快照
                // 0/1 永挂（2026-12-30 真机 300）。
                bridgeScheduler.activityUnavailable()
                DiagLog.shared.log(.info,
                    "BRIDGE live unavailable src=liveops")
            }
        case .refresh:
            bridgeLiveStep = label
            update(id: bridgeLiveId, step: label,
                   done: bridgeScheduler.completed,
                   total: bridgeScheduler.begun,
                   phase: .running)
        case .none, .end:
            break
        }
        MomentContinuedProcessing.shared
            .noteBridgeTask(
                title: title, detail: label,
                done: bridgeScheduler.completed,
                total: bridgeScheduler.begun,
                finished: false)
    }

    /// 工作结束（三源单点出口）：只记账不收口；
    /// 在飞归零且活动在位时起 1s tick 巡检静默
    /// 窗（突发工作串的间隙在窗内合并）。
    func bridgeWorkEnded(success: Bool = true) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.bridgeWorkEnded(success: success)
            }
            return
        }
        _ = bridgeScheduler.workEnded(
            now: Date(), success: success)
        // 按次进度/完成态：部分结束刷计数，归零
        // 转完成/失败态提示（phase 翻转不节流），
        // 静默窗到期消退不挂着；下次同理调起。
        let terminal = bridgeScheduler.isCompleted
        update(
            id: bridgeLiveId,
            step: terminal
                ? Lang.t(bridgeScheduler.isFailed
                    ? "liveops.failed" : "liveops.done")
                : bridgeLiveStep,
            done: bridgeScheduler.completed,
            total: bridgeScheduler.begun,
            phase: terminal
                ? (bridgeScheduler.isFailed
                    ? .failed : .done)
                : .running)
        MomentContinuedProcessing.shared
            .noteBridgeTask(
                title: Lang.t(
                    "liveops.bridge_session"),
                detail: bridgeLiveStep,
                done: bridgeScheduler.completed,
                total: bridgeScheduler.begun,
                finished: bridgeScheduler
                    .inFlight == 0
                    && bridgeScheduler.completed > 0,
                success: !bridgeScheduler.isFailed)
        // 静默窗巡检不认活动在位：start 失败时
        // 计数仍须到期清零、快照行清退。
        if bridgeScheduler.inFlight == 0,
           bridgeScheduler.completed > 0 {
            startBridgeIdleTimerIfNeeded()
        }
    }

    /// 会话终局（协调器 setState 终局态单点调：
    /// off/unpaired/revoked/opsDisabled）：活动
    /// 在位即刻收口，不等静默窗。
    func bridgeSessionEnded() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.bridgeSessionEnded()
            }
            return
        }
        let failed = bridgeScheduler.failed > 0
        if case .end(let reason) =
            bridgeScheduler.sessionEnded() {
            endBridgeLive(reason: reason,
                          failed: failed)
        }
    }

    private func startBridgeIdleTimerIfNeeded() {
        guard bridgeIdleTimer == nil else { return }
        bridgeIdleTimer = Timer.scheduledTimer(
            withTimeInterval: 1, repeats: true) {
            [weak self] _ in
            self?.bridgeIdleTick()
        }
    }

    private func stopBridgeIdleTimer() {
        bridgeIdleTimer?.invalidate()
        bridgeIdleTimer = nil
    }

    private func bridgeIdleTick() {
        let failed = bridgeScheduler.failed > 0
        if case .end(let reason) =
            bridgeScheduler.tick(now: Date()) {
            endBridgeLive(reason: reason,
                          failed: failed)
        } else if bridgeScheduler.begun == 0 {
            // tick 已清计数（活动不在位轮）或本
            // 轮已收口：快照行清退、停表。
            MomentContinuedProcessing.shared
                .clearBridgeTask()
            stopBridgeIdleTimer()
        }
    }

    /// 桥实况收口单点：.immediate 消退（避开 end
    /// 后终态默认可滞留至多 4h 的系统口径），
    /// Diag 记原因并 flushNow 出节流面。
    private func endBridgeLive(
        reason: BridgeLiveEndReason,
        failed: Bool = false) {
        stopBridgeIdleTimer()
        let id = bridgeLiveId
        bridgeLiveId = nil
        MomentContinuedProcessing.shared
            .clearBridgeTask()
        end(id: id,
            result: failed ? .failed : .ok,
            step: Lang.t(failed
                ? "liveops.failed" : "liveops.done"),
            immediate: true)
        DiagLog.shared.log(.info,
            "BRIDGE live end reason=\(reason.rawValue)")
        DiagLog.shared.flushNow()
    }

    /// 启动清扫（协调器 start 单点调、每进程恰
    /// 一次）：现存 kind=bridge 活动按调度裁定
    /// 全清——在管集启动时恒空（上个进程的活动
    /// 无人能在新进程正当续管），逐条临时登记后
    /// 走同一 end 收口、.immediate 消退，常驻存
    /// 量装机首启即灭。
    func sweepBridgeActivitiesAtLaunch() {
        #if canImport(ActivityKit)
        let existing = Activity<
            OpsActivityAttributes
        >.activities.filter {
            $0.attributes.opKind == .bridge
        }
        let owned: Set<String> = bridgeLiveId
            .map { [$0] } ?? []
        let targets = BridgeLiveScheduler
            .sweepTargets(
                existing: existing.map { $0.id },
                owned: owned)
        for activity in existing
        where targets.contains(activity.id) {
            let id = activity.id
            if sessions[id] == nil {
                sessions[id] = Session(
                    kind: .bridge,
                    title: activity.attributes.opTitle,
                    lastSentAt: Date(),
                    lastSentState: nil, pending: nil,
                    flushWork: nil)
            }
            // 启动清扫遗留非任务失败：完成态即刻
            // 消退，不闪失败相位（重进误读根源）。
            end(id: id, result: .ok,
                step: Lang.t("liveops.done"),
                immediate: true)
            DiagLog.shared.log(.info,
                "BRIDGE live end reason=sweep")
            DiagLog.shared.flushNow()
        }
        #endif
    }

    var hasActive: Bool { !sessions.isEmpty }

    // ── 后台宽限（§5.4）────────────────────────────

    /// App 进后台时的组合点（桥生命周期观察调用）：
    /// 有 active 实况才申请一次 beginBackgroundTask，
    /// 过期回调里做最后一次 waiting 更新并结束断言；
    /// 同时提交下一轮 BGTask 调度。
    func appDidEnterBackground() {
        Self.scheduleBackgroundTasks()
        guard hasActive, graceTask == .invalid else { return }
        graceTask = UIApplication.shared.beginBackgroundTask(
            withName: "moment.liveops.grace") { [weak self] in
            self?.expireGrace()
        }
        if graceTask != .invalid {
            DiagLog.shared.log(.trace, "OPS live grace begin")
        }
    }

    private func expireGrace() {
        for (id, s) in sessions {
            // 桥会话不打 waiting：它的状态词就是连接
            // 态本身，宽限到期不构成状态迁移；其陈旧
            // 由 staleDate + 回前台刷新收口。
            if id == bridgeLiveId { continue }
            update(id: id, step: s.lastSentState?.step ?? "",
                   done: s.lastSentState?.done ?? 0,
                   total: s.lastSentState?.total,
                   phase: .waiting)
        }
        endGrace()
    }

    func endGrace() {
        guard graceTask != .invalid else { return }
        UIApplication.shared.endBackgroundTask(graceTask)
        graceTask = .invalid
        DiagLog.shared.log(.trace, "OPS live grace end")
    }

    // ── BGTask 注册与调度（矩阵 #21/#22/#23）────────

    /// 启动期注册（App.init 调用，须在启动完成前）。
    /// handler 做真实活：processing = 快照清理
    /// （BridgeWriteSupport 保留策略）；refresh =
    /// OPS 指令拉取（救援通道周期刷新）。
    static func registerBackgroundTasks() {
        #if canImport(BackgroundTasks)
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: processingTaskId,
            using: nil) { task in
            scheduleBackgroundTasks()
            let work = DispatchWorkItem {
                BridgeWriteSupport.shared
                    .pruneForBackground()
                task.setTaskCompleted(success: true)
            }
            task.expirationHandler = { work.cancel() }
            DispatchQueue.global(qos: .background)
                .async(execute: work)
            DiagLog.shared.log(.trace,
                "OPS bg processing run")
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: refreshTaskId,
            using: nil) { task in
            // 兜底补读单点（MomentBgRefresh）：
            // 续排下一窗+窗内连桥拉队列+diag 异
            // 常拍冲发，有界收口恰一次完成。
            guard let refresh =
                task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            MomentBgRefresh.handle(task: refresh)
        }
        #endif
    }

    static func scheduleBackgroundTasks() {
        #if canImport(BackgroundTasks)
        let processing = BGProcessingTaskRequest(
            identifier: processingTaskId)
        processing.requiresNetworkConnectivity = false
        processing.requiresExternalPower = false
        processing.earliestBeginDate = Date()
            .addingTimeInterval(3600)
        try? BGTaskScheduler.shared.submit(processing)
        let refresh = BGAppRefreshTaskRequest(
            identifier: refreshTaskId)
        // 兜底补读窗：earliest 15min（系统机会
        // 调度下限量级，实际间隔由系统按使用习
        // 惯定，不保证周期）。
        refresh.earliestBeginDate = Date()
            .addingTimeInterval(900)
        try? BGTaskScheduler.shared.submit(refresh)
        #endif
    }

    // ── 通知授权（矩阵 §3.4）────────────────────────

    /// 桥设置页开关：开启时才请求通知授权（禁止启动
    /// 时索取）；关闭只记偏好（系统级授权由用户在
    /// 系统设置收回，本开关不再弹）。
    /// 推送来源分面（扩展融合批）：扩展类与
    /// 应用笔记类标题前缀标来源，单源拼装，
    /// 消费面不自写前缀。现行推送均为扩展类
    /// （长操作/自动化），应用类供笔记提醒面
    /// 同口径接入，不另造通道。
    enum NotifySource {
        case ext, app
        var titleKey: String {
            switch self {
            case .ext: return "notify.source_ext"
            case .app: return "notify.source_app"
            }
        }
    }

    static func sourcedTitle(
        _ source: NotifySource,
        _ title: String) -> String {
        Lang.t(source.titleKey) + " · " + title
    }

    static let notifyPrefKey = "bridgeNotifyEnabled"
    static let livePrefKey =
        "bridgeLiveActivityEnabled"

    /// 拆键迁移（高级页批）：旧单键值同时赋
    /// 两新键，存量偏好不丢；新键已写不覆盖。
    static func migrateNotifyPrefs() {
        let d = UserDefaults.standard
        if d.object(forKey: livePrefKey) == nil,
           d.object(forKey: notifyPrefKey) != nil {
            d.set(d.bool(forKey: notifyPrefKey),
                  forKey: livePrefKey)
        }
    }

    /// 开关写者单点：开启走系统授权请求，请求
    /// 回调落定后才重读授权态回交消费方（与权限
    /// 页 finishRequest 同机制）；关闭只记偏好后
    /// 即重读。消费方不得在调用后抢先读授权态——
    /// 系统弹窗未答时读到的是旧态，页面状态文本
    /// 不即时（2026-12-27 真机报）。
    static func setNotifyEnabled(
        _ on: Bool,
        completion: @escaping (String) -> Void) {
        migrateNotifyPrefs()
        UserDefaults.standard.set(on, forKey: notifyPrefKey)
        if on {
            #if canImport(UserNotifications)
            UNUserNotificationCenter.current()
                .requestAuthorization(
                    options: [.alert, .sound, .badge]
                ) { _, _ in
                    notificationAuthStatus(completion)
                }
            return
            #endif
        }
        notificationAuthStatus(completion)
    }

    static var notifyEnabled: Bool {
        migrateNotifyPrefs()
        return UserDefaults.standard.bool(
            forKey: notifyPrefKey)
    }

    static func setLiveActivityEnabled(_ on: Bool) {
        migrateNotifyPrefs()
        UserDefaults.standard.set(on, forKey: livePrefKey)
        // 开关同拍门控 BG 系统面：关收口在位会话、
        // 开恢复登记资格（判据在持续处理单点，
        // 本点只转发不另设第二判据）。
        MomentContinuedProcessing.shared
            .liveSwitchChanged(on: on)
    }

    static var liveActivityEnabled: Bool {
        migrateNotifyPrefs()
        // 拆键前实况恒随系统开关（默认开），
        // 无存量偏好时保持默认开不回退。
        if UserDefaults.standard.object(
            forKey: livePrefKey) == nil {
            return true
        }
        return UserDefaults.standard.bool(
            forKey: livePrefKey)
    }

    /// 系统通知授权态：granted/denied/
    /// notDetermined/provisional，未知回
    /// notDetermined 不假报已授权。
    static func notificationAuthStatus(
        _ completion: @escaping (String) -> Void) {
        #if canImport(UserNotifications)
        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in
                let word: String
                switch settings.authorizationStatus {
                case .authorized: word = "granted"
                case .denied: word = "denied"
                case .provisional: word = "granted"
                case .ephemeral: word = "granted"
                default: word = "notDetermined"
                }
                DispatchQueue.main.async {
                    completion(word)
                }
            }
        #else
        completion("notDetermined")
        #endif
    }
}
