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

// Live Activity 操作期保活封装（定案 impl_ios_
// entitlements_liveops.md §五）：长操作可见存在
// 感+一键回前台+切后台宽限；实况非进程永生。
// 桥实况 kind=bridge 起落只由实际桥工作驱动
// （BridgeLiveScheduler），连接/心跳不启动不续
// 命，末次工作结束静默窗收口、终态驻留消退。
// 节制：步进 5s 合并、终态/phase 翻转不节流、
// staleDate +10min、完成驻留 30s/失败 60s。
// Diag：OPS live start/update/end/skip/grace。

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
        case .export, .restore: return 100
        case .plugin: return 95
        case .scenario, .bridgeOp: return 90
        case .bridge: return 85
        }
    }

    /// 终态驻留时长单源：完成 30s、失败 60s
    /// （失败须留足点按直达详情的窗口）。桥与
    /// 操作类同认，开关关/启动清扫仍 immediate。
    static func lingerSeconds(
        for result: LiveOpResult) -> TimeInterval {
        result == .ok ? 30 : 60
    }

    /// 失败深链待消费标记：失败态点按以
    /// moment://background-tasks?failed=1 回
    /// App，主 App 置此标记，后台任务页出现
    /// 时消费并切失败筛选展开记录。
    static var pendingFailureDetail = false
    static func consumeFailureDetail() -> Bool {
        defer { pendingFailureDetail = false }
        return pendingFailureDetail
    }

    /// 预计剩余标签单点：已耗时 ≥30s 且有
    /// 确定进度（0<done<total）才算长任务，
    /// 按平均速率估剩余并格式化「~45s/~2m/
    /// ~1h5m」语言中立紧凑形；短任务回空串，
    /// 呈现面只显步名不一律百分比。
    static func etaLabel(startedAt: Date,
                         done: Int,
                         total: Int?) -> String {
        let elapsed = Date()
            .timeIntervalSince(startedAt)
        guard elapsed >= 30, let total,
              total > done, done > 0
        else { return "" }
        let remain = elapsed / Double(done)
            * Double(total - done)
        let secs = Int(remain.rounded())
        if secs < 60 { return "~\(max(secs, 1))s" }
        if secs < 3600 {
            return "~\(secs / 60)m"
        }
        return "~\(secs / 3600)h"
            + "\((secs % 3600) / 60)m"
    }

    private struct Session {
        var kind: LiveOpKind
        var title: String
        var startedAt: Date = Date()
        var lastSentAt: Date
        var lastSentState: (phase: LiveOpPhase, step: String,
                            done: Int, total: Int?)?
        var pending: (phase: LiveOpPhase, step: String,
                      done: Int, total: Int?)?
        var flushWork: DispatchWorkItem?
        var icon: String = "" // 运行插件动态图标
        var tint: String = ""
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
        // 步名恒非空单点：空步名使岛面 center/
        // compactTrailing 显空文本占位（314
        // 真机右侧空白），归「进行中」阶段词。
        if step.isEmpty {
            return Lang.t("liveops.running")
        }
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

    /// 当前生效岛面样式编码串（样式扩展）：
    /// start/update/end 三处状态同认此单点，
    /// 缺省样式编码恒等内建形态。
    static var currentStyle: String {
        ThemeLayoutStore.shared.effectiveLive
            .encoded
    }

    /// 样式切换即时生效：对全部在飞会话按
    /// 最后已发帧重推（新样式串随状态下发，
    /// 不重建活动、不动计数与节流账）。
    /// 当前实况预览帧（样式预览真实化）：
    /// 插件详情三面预览认在飞会话真值（标题/
    /// 步名/计数），无会话回 nil 由预览认小
    /// 组件快照示例，不造假计数。
    var previewFrame: (title: String,
                       step: String, done: Int,
                       total: Int?)? {
        for s in sessions.values {
            if let f = s.lastSentState {
                return (s.title, f.step,
                        f.done, f.total)
            }
        }
        return nil
    }

    /// 样式自检账：在飞会话数与当前样式串
    /// （live_style_check 判三面一致用）。
    func liveStyleAudit()
        -> (sessions: Int, style: String) {
        (sessions.count, Self.currentStyle)
    }

    func restyleAll() {
        for (id, s) in sessions {
            if let frame = s.lastSentState {
                send(id: id, frame: frame)
            }
        }
    }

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
        // 单活动制（第二版极简 2027-01-02）：
        // 新任务直接顶替全部旧活动，不并存不
        // 排队；桥活动被顶替同步清调度账。
        for oldId in Array(sessions.keys) {
            if oldId == bridgeLiveId {
                bridgeLiveId = nil
                _ = bridgeScheduler.externalEnded()
                stopBridgeIdleTimer()
                stopBridgeHeartbeat()
            }
            end(id: oldId, result: .ok,
                step: Lang.t("liveops.done"),
                immediate: true)
        }
        #if canImport(ActivityKit)
        // 标题恒非空单点：空标题使展开 center
        // 区空白占位，归「后台任务」通用名。
        let title = title.isEmpty
            ? Lang.t("liveops.bridge_session")
            : title
        let attrs = OpsActivityAttributes(
            opKind: kind, opTitle: title,
            opDetail: detail, opIcon: icon,
            opTint: tint)
        let state = OpsActivityAttributes.ContentState(
            phase: .running,
            stepLabel: Self.stageLabel(step),
            done: 0,
            total: total, updatedAt: Date(),
            style: Self.currentStyle,
            icon: icon, tint: tint, title: title)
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
                pending: nil, flushWork: nil,
                icon: icon, tint: tint)
            observeActivityState(activity)
            DiagLog.shared.log(.info,
                "OPS live start kind=\(kind.rawValue) "
                + "id=\(String(id.prefix(8))) "
                + "total="
                + (total.map(String.init) ?? "-")
                + " titleEmpty=\(title.isEmpty) "
                + "stepEmpty=\(step.isEmpty) "
                + "icon=\(icon.isEmpty ? "-" : icon) "
                + "style=\(Self.currentStyle) "
                + "src=liveops")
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
                total: Int?, phase: LiveOpPhase = .running,
                icon: String? = nil, tint: String? = nil,
                title: String? = nil) {
        guard let id, var s = sessions[id] else { return }
        // 动态适配：切换插件随帧换图标不重建，
        // nil 不动、空串回落 kind，变化不节流。
        let iconFlip = (icon != nil && icon != s.icon)
            || (tint != nil && tint != s.tint)
            || (title != nil && title != s.title)
        if let icon { s.icon = icon }
        if let tint { s.tint = tint }
        if let title, !title.isEmpty { s.title = title }
        sessions[id] = s
        let frame = (phase: phase, step: step, done: done,
                     total: total)
        let phaseFlip = s.lastSentState != nil
            && s.lastSentState!.phase != phase
        if phaseFlip || iconFlip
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
            updatedAt: Date(),
            style: Self.currentStyle,
            etaLabel: frame.phase == .running
                ? Self.etaLabel(
                    startedAt: s.startedAt,
                    done: frame.done,
                    total: frame.total)
                : "",
            icon: s.icon, tint: s.tint,
            title: s.title)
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
        DiagLog.shared.log(.info,
            "OPS live update id=\(String(id.prefix(8))) "
            + "step=\(frame.step) "
            + "done=\(frame.done)/"
            + (frame.total.map(String.init) ?? "-")
            + " icon=\(s.icon.isEmpty ? "-" : s.icon)"
            + " style=\(Self.currentStyle)"
            + " src=liveops")
    }

    /// 终态收口（不节流）：完成驻留 30s、失败
    /// 60s 后消退（lingerSeconds 单源，锁屏
    /// 卡与岛面终态留足目视/点按窗口）。linger
    /// 非空时覆盖消退时长。immediate 时以
    /// .immediate 即刻消退（仅开关关/启动清扫：
    /// 用户主动关与遗留清扫不驻留；end 后系统
    /// 默认口径可把终态滞留至多 4h，驻留时长
    /// 必须显式给 dismissalPolicy）。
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
            updatedAt: Date(),
            style: Self.currentStyle,
            icon: s.icon, tint: s.tint,
            title: s.title)
        let dismissal: ActivityUIDismissalPolicy =
            immediate ? .immediate
            : linger.map {
                .after(Date().addingTimeInterval($0))
            } ?? .after(
                Date().addingTimeInterval(
                    Self.lingerSeconds(
                        for: result)))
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
            + "result=\(result.diagWord) "
            + "linger="
            + (immediate ? "0"
               : "\(Int(linger ?? Self.lingerSeconds(for: result)))")
            + " style=\(Self.currentStyle)"
            + " src=liveops")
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
                stopBridgeHeartbeat()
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

    // ── 桥实况调度 ── 与操作类共用 sessions 栈
    // 与节流口径，起落判据认 BridgeLiveScheduler
    // 状态机单点，本段只执行其命令。无实际工作
    // 即无条，末次工作结束静默窗到期收口，会话
    // 终局即刻收口，跨进程遗留启动清扫全清。
    // start 失败只摘在位账、计数保留，后续工作
    // 重试，桥功能零依赖实况。在位切后台认宽限
    // 窗护在飞收口，窗外不宣称存活。Diag 起止
    // 行 flushNow；调度状态只在主线程改写。

    private var bridgeScheduler = BridgeLiveScheduler()
    private var bridgeLiveId: String?
    private var bridgeIdleTimer: Timer?
    /// 在位心跳：长调用（>staleDate 10min）期
    /// 间步进刷新 staleDate，岛面不降透明冒充
    /// 陈旧（began/ended 之外原无刷新面）。
    private var bridgeHeartbeatTimer: Timer?
    /// 在位活动的步名（最近一次工作的标签）：收
    /// 口终态帧沿用，不另造文案。
    private var bridgeLiveStep = ""
    /// 在位活动标题（最近一次工作的用户话名）：
    /// 终态帧沿用，岛面标题动态认当前工作，
    /// 不恒显会话名（2026-12-31 真机照片：
    /// 「桥连接/已完成」无动态描述）。
    private var bridgeLiveTitle = ""

    /// 工具名→用户话标题单点：认语言包
    /// tool.<name> 既有文案（与调用记录同源），
    /// 无文案回落「后台任务」，永不直显工具名。
    static func toolTitle(_ label: String) -> String {
        let key = "tool.\(label)"
        let t = Lang.t(key)
        return t == key
            ? Lang.t("liveops.bridge_session") : t
    }

    var bridgeLiveActive: Bool { bridgeLiveId != nil }

    /// 桥工具样式单点（2027-01-02 真机：桥路
    /// 径 start 未传 icon、岛面只剩系统面 app
    /// 图标）：工具族认 kind 图标/分类色，与
    /// app 内运行同认 LiveOpStyle，样式串认
    /// currentStyle 随帧下发不变。
    static func toolStyle(_ label: String)
        -> (icon: String, tint: String) {
        let kind: LiveOpKind
        let tint: String
        if label.hasPrefix("export") {
            kind = .export; tint = "connector"
        } else if label.hasPrefix("plugin") {
            kind = .plugin; tint = "create"
        } else if label.hasPrefix("scenario")
            || label.hasPrefix("diag") {
            kind = .scenario; tint = "diag"
        } else if label.hasPrefix("restore")
            || label.hasPrefix("backup")
            || label.hasPrefix("import") {
            kind = .restore; tint = ""
        } else {
            kind = .bridge; tint = ""
        }
        return (LiveOpStyle.kindSymbol(kind), tint)
    }

    /// 工作开始（三源单点入口：分发器 dispatch /
    /// 场景引擎受理 / UITest 作业受理）：调度裁
    /// 定 start 才真 request（恰一次），refresh
    /// 只步进刷新步名（不重建、不闪烁）。
    /// 呈现面不带内部标识：设备指纹短记旧路
    /// 已退役，锁屏/岛面只显用户话标题与计数。
    func bridgeWorkBegan(label: String, title: String) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.bridgeWorkBegan(
                    label: label, title: title)
            }
            return
        }
        // 标题单点派生用户话（调用方 title 仅
        // 兼容入参，不再决定岛面文案）。
        let title = Self.toolTitle(label)
        bridgeLiveTitle = title
        let style = Self.toolStyle(label)
        var noted = false
        switch bridgeScheduler.workBegan(label: label) {
        case .start:
            stopBridgeIdleTimer()
            bridgeLiveStep = label
            // 双面序同插件 begin（c3d8 根治桥路
            // 径漏适配）：BG 系统面先登记、自有
            // 实况后起成最新活动，岛面认自有
            // kind 图标/样式，不认系统面 app 图标。
            MomentContinuedProcessing.shared
                .noteBridgeTask(
                    title: title, detail: label,
                    done: bridgeScheduler.completed,
                    total: bridgeScheduler.begun,
                    finished: false)
            noted = true
            // 按次呈现：进度细节认调度计数
            // （已完成/已发起），不认待命会话。
            if let id = start(
                kind: .bridge, title: title,
                step: label,
                total: bridgeScheduler.begun,
                icon: style.icon, tint: style.tint) {
                bridgeLiveId = id
                update(id: id, step: label,
                       done: bridgeScheduler.completed,
                       total: bridgeScheduler.begun,
                       phase: .running,
                       icon: style.icon,
                       tint: style.tint, title: title)
                startBridgeHeartbeat()
                DiagLog.shared.log(.info,
                    "BRIDGE live start tool=\(label) "
                    + "icon=\(style.icon)")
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
                   phase: .running,
                   icon: style.icon, tint: style.tint,
                   title: title)
        case .none, .end:
            break
        }
        if !noted {
            MomentContinuedProcessing.shared
                .noteBridgeTask(
                    title: title, detail: label,
                    done: bridgeScheduler.completed,
                    total: bridgeScheduler.begun,
                    finished: false)
        }
    }

    /// 工作结束（三源单点出口）：只记账不收口；
    /// 在飞归零且活动在位时起 1s tick 巡检静默
    /// 窗（突发工作串的间隙在窗内合并）。
    func bridgeWorkEnded(success: Bool = true,
                         label: String = "") {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.bridgeWorkEnded(
                    success: success, label: label)
            }
            return
        }
        // 终局/静默窗收口后尾随 ended（会话已清
        // 计数）：恒空转——否则 noteBridgeTask
        // finished=false 会在关桥后复活持续会话
        // 登记挂岛（2026-12-31 全套审计）。
        guard bridgeScheduler.begun > 0 else {
            return
        }
        _ = bridgeScheduler.workEnded(
            now: Date(), success: success,
            label: label)
        // 按次进度/完成态：部分结束刷计数，归零
        // 转完成/失败态提示（phase 翻转不节流），
        // 静默窗到期消退不挂着；下次同理调起。
        let terminal = bridgeScheduler.isCompleted
        // 终态标题归因：失败认首个失败步用户话，
        // 不拿末步/成功步顶替（2027-01-02 真机
        // 「查看 App 状态/已失败」误导根治）。
        let presentTitle = terminal
            && bridgeScheduler.isFailed
            && !bridgeScheduler
                .firstFailedLabel.isEmpty
            ? Self.toolTitle(
                bridgeScheduler.firstFailedLabel)
            : bridgeLiveTitle
        if terminal { bridgeLiveTitle = presentTitle }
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
                : .running,
            title: presentTitle)
        MomentContinuedProcessing.shared
            .noteBridgeTask(
                title: presentTitle.isEmpty
                    ? Self.toolTitle(bridgeLiveStep)
                    : presentTitle,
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

    private func startBridgeHeartbeat() {
        guard bridgeHeartbeatTimer == nil else {
            return
        }
        bridgeHeartbeatTimer = Timer.scheduledTimer(
            withTimeInterval: 60, repeats: true) {
            [weak self] _ in
            guard let self,
                  self.bridgeLiveId != nil,
                  self.bridgeScheduler.inFlight > 0
            else { return }
            self.update(
                id: self.bridgeLiveId,
                step: self.bridgeLiveStep,
                done: self.bridgeScheduler.completed,
                total: self.bridgeScheduler.begun,
                phase: .running)
        }
    }

    private func stopBridgeHeartbeat() {
        bridgeHeartbeatTimer?.invalidate()
        bridgeHeartbeatTimer = nil
    }

    /// 实况开关关：即刻消退全部在位自有实况
    /// （桥+操作类），不只拦新 start——旧口径
    /// 关开关后在位岛面驻留至自然收口，与开关
    /// 呈现语义分叉（2026-12-31 全套审计）。
    /// 执行面不动：调度计数保留、持续会话由
    /// liveSwitchChanged 收口、长操作照常跑完。
    func liveSwitchTurnedOff() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.liveSwitchTurnedOff()
            }
            return
        }
        stopBridgeHeartbeat()
        if bridgeLiveId != nil {
            let id = bridgeLiveId
            bridgeLiveId = nil
            _ = bridgeScheduler.externalEnded()
            end(id: id, result: .ok,
                step: Lang.t("liveops.done"),
                immediate: true)
            DiagLog.shared.log(.info,
                "BRIDGE live end reason=user-off")
            DiagLog.shared.flushNow()
        }
        for id in Array(sessions.keys) {
            end(id: id, result: .ok,
                step: Lang.t("liveops.done"),
                immediate: true)
        }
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

    /// 桥实况收口单点：终态驻留认
    /// lingerSeconds（完成 30s/失败 60s，
    /// 锁屏卡留足目视窗口；避开 end 后终态
    /// 默认可滞留至多 4h 的系统口径），Diag
    /// 记原因并 flushNow 出节流面。
    private func endBridgeLive(
        reason: BridgeLiveEndReason,
        failed: Bool = false) {
        stopBridgeIdleTimer()
        stopBridgeHeartbeat()
        let id = bridgeLiveId
        bridgeLiveId = nil
        MomentContinuedProcessing.shared
            .clearBridgeTask()
        end(id: id,
            result: failed ? .failed : .ok,
            step: Lang.t(failed
                ? "liveops.failed" : "liveops.done"))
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
}
