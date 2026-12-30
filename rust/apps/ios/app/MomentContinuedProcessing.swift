import Foundation
import UIKit
import Combine
#if canImport(BackgroundTasks)
import BackgroundTasks
#endif
#if canImport(UserNotifications)
import UserNotifications
#endif

// ── iOS 26 持续处理 + 实况呈现（feat/continued-
// processing，用户 2026-12-26 裁定）──
// MCP 长操作/插件长任务前台发起时登记
// BGContinuedProcessingTask：切后台系统续跑、
// 系统进度 UI 可取消；本 App 实况活动同栈呈现
// （kind=plugin/bridgeOp，MomentLiveOps 单栈，
// 不另起第二套）。取消/过期经 expirationHandler
// 单点断执行面（onCancel 回调：插件 deadline
// 门即刻关闭、后续 moment.call 全拒）；完成回
// setTaskCompleted + 实况终态 + 后台完成通知
// （尊重桥通知偏好）。
//
// 诚实边界：①须前台发起——后台触发（快捷指
// 令 Intent/排队下发）不登记，降级既有宽限+
// 队列口径，Diag 记 skip reason=not-foreground；
// ②iOS<26 不登记，实况+宽限照常；③identifier
// 前缀按实际 Bundle ID 运行时派生（全能签改
// 包名 app.tiger4240.lychee1720 与原包名双前
// 缀同登记 Info.plist 通配），拒即降级不假装；
// ④同步在飞的单次工具调用不可强杀，取消断的
// 是后续调用与长任务续跑面；⑤桥会话级登记
// （2026-12-30 用户裁定 A）：桥连接且前台登记
// 一枚会话保常连待命、心跳推进，关桥/终局收
// 口；持续处理为有限时长任务、系统可过期、
// 用户可在系统 UI 取消，非永久守护，过期后
// 仍靠队列+回前台重连。

/// 持续处理会话纯核心：状态迁移单点，壳层只
/// 执行（register/submit/实况/通知），不自设第
/// 二判据。负对照锁 [316] 核：取消后 finish
/// 不得翻成功、过期收尾恰一次、呈现终态与执
/// 行终态同源（finish 入参即实况 result）。
struct ContinuedCore {
    enum State: Equatable {
        case running, cancelled, normalEnd
        case finished(Bool)
    }
    private(set) var state: State = .running
    private(set) var done = 0
    private(set) var total: Int

    init(total: Int) { self.total = max(1, total) }

    /// 进度单调不回退、钳 total（系统判停滞过
    /// 期：无进度更新的任务会被系统回收，心跳
    /// 由壳层驱动 advanceHeartbeat）。
    mutating func progress(done: Int, total: Int?) {
        guard state == .running else { return }
        if let total { self.total = max(1, total) }
        self.done = min(self.total,
                        max(self.done, done))
    }

    /// 心跳推进：无真实进度源时缓慢推进至 90%
    /// 封顶，终态才满格——呈现不冒充完成。步
    /// 进认总量比例（每拍约 0.2%）：桥会话总量
    /// 86400 时固定 +1 仅 0.001%/拍、肉眼恒停
    /// 初值（2026-12-30 真机照片）；小总量（长
    /// 操作 100/插件配额）步进恒 1 不变。
    mutating func heartbeat() {
        guard state == .running else { return }
        let cap = total * 9 / 10
        if done < cap {
            done = min(cap, done + max(1, total / 500))
        }
    }

    /// 用户取消/系统过期：恰一次迁移，返回是否
    /// 本次生效（重复 expiration 恒空转）。
    mutating func cancel() -> Bool {
        guard state == .running else { return false }
        state = .cancelled
        return true
    }

    /// 待命保活被系统收走/用户在系统 UI 停掉：
    /// 正常收口非取消失败（2026-12-30 真机：
    /// 桥会话登记 13 分钟后系统过期，旧路
    /// cancel→finish(false)→setTaskCompleted
    /// (false)，系统岛面呈「桥连接/任务失败」
    /// 常驻——无用户任务失败，桥靠队列+回前
    /// 台重连）。恰一次迁移，finish 恒成功。
    mutating func markNormalEnd() -> Bool {
        guard state == .running else { return false }
        state = .normalEnd
        return true
    }

    /// 收尾：取消后恒失败收口（不翻成功）；重复
    /// finish 空转。返回应回系统的 success。
    mutating func finish(success: Bool) -> Bool? {
        switch state {
        case .finished: return nil
        case .cancelled:
            state = .finished(false)
            return false
        case .normalEnd:
            done = total
            state = .finished(true)
            return true
        case .running:
            done = total
            state = .finished(success)
            return success
        }
    }
}

/// 按次任务呈现快照：进行中带进度细节
/// （detail 步名+done/total），完成态短驻提示
/// 后消退不挂着（finished/success 定格终态）。
struct ContinuedSnapshot: Identifiable {
    let id: String
    let title: String
    let detail: String
    let done: Int
    let total: Int
    let finished: Bool
    let success: Bool
}

final class MomentContinuedProcessing:
    ObservableObject {
    @Published private(set) var revision = 0
    private func bump() {
        DispatchQueue.main.async { [weak self] in
            self?.revision += 1
        }
    }
    static let shared = MomentContinuedProcessing()
    /// identifier 前缀单源：按实际 Bundle ID 派
    /// 生（签名改包名后仍以实际 bundle 为前缀，
    /// Apple 校验口径）；Info.plist 双前缀通配
    /// 登记同式（锁 [316] 核）。
    static var identifierPrefix: String {
        (Bundle.main.bundleIdentifier
            ?? "com.canopies.moment")
            + ".continued."
    }
    /// 桥会话级登记 id（至多一枚，幂等）。
    private var bridgeSessionId: String?

    private final class Session {
        var core: ContinuedCore
        let kind: LiveOpKind
        let title: String
        /// 实况步名（begin 的 subtitle 定格）：心
        /// 跳驱动实况更新时沿用，不另造文案。
        let step: String
        /// 待命保活会话标记（呈现退场判据认此，
        /// 不认 bridgeSessionId 时序——终局收口
        /// 先清 id 后 finish）。
        var isBridgeSession = false
        var liveId: String?
        var onCancel: (() -> Void)?
        var complete: ((Bool) -> Void)?
        /// 系统岛面标题写者（bind 时定格 task
        /// .updateTitle）：自有 Live Activity
        /// 样式扩展未捆绑（BUNDLE_WIDGET_EXT=0，
        /// 装机阻因未解），真机岛面实际是持续
        /// 处理系统面——标题/副题/进度只认此
        /// 写者与 Progress，从不写即黑条无样式
        /// （2026-12-30 真机 300 照片：仅 app
        /// 图标、右侧全黑）。
        var updateTitle: ((String, String) -> Void)?
        var progressObj: Progress?
        var heartbeat: DispatchWorkItem?
        init(core: ContinuedCore, kind: LiveOpKind,
             title: String, step: String) {
            self.core = core
            self.kind = kind
            self.title = title
            self.step = step
        }
    }

    private var sessions: [String: Session] = [:]
    /// 完成态短驻快照（按次任务 finish 后留
    /// 5s 提示再消退，与桥实况静默窗同口径）。
    private var finishedSnapshots:
        [String: ContinuedSnapshot] = [:]
    /// 桥按次任务行（普通调用不登记持续任务，
    /// 呈现认 LiveOps 调度计数单源转记于此，
    /// 后台任务页与实况同账）。
    private var bridgeTask: ContinuedSnapshot?
    private var bridgeTaskClear: DispatchWorkItem?
    private let lock = NSLock()
    private init() {}

    /// 前台发起登记。返回会话 id（恒返回：实况
    /// 呈现与取消面不依赖 BG 登记成功，BG 失败
    /// 降级宽限口径）。total 为进度总量（插件
    /// 传调用配额、长操作传 100 心跳面）。
    @discardableResult
    func begin(kind: LiveOpKind, title: String,
               subtitle: String, total: Int,
               onCancel: @escaping () -> Void)
        -> String {
        let id = Self.identifierPrefix
            + UUID().uuidString.lowercased()
        let s = Session(core: ContinuedCore(total: total),
                        kind: kind, title: title,
                        step: subtitle)
        s.onCancel = onCancel
        lock.lock(); sessions[id] = s; lock.unlock()
        bump()
        // 实况呈现先行（与执行态同源：start 即
        // running、finish 即终态，不另造文案）。
        s.liveId = MomentLiveOps.shared.start(
            kind: kind, title: title, step: subtitle,
            total: total)
        startHeartbeat(id: id)
        registerAndSubmit(id: id, title: title,
                          subtitle: subtitle)
        return id
    }

    /// 桥会话级登记（裁定 A）：桥连接且前台时登
    /// 记一枚持续处理会话保常连待命——普通桥调
    /// 用不再逐个登记，切后台进程由系统续跑、
    /// 心跳推进进度（总量取大值，90% 封顶不冒
    /// 充完成）。不另起实况（系统进度 UI 呈现，
    /// 桥实况仍只归实际调用）。幂等：已有会话
    /// 或非前台恒空转（回前台由协调器再调）。
    /// 瞬时 socket 断不收口（保活面正是为后台
    /// 重连留运行位），关桥/终局才 endBridge
    /// Session；系统过期/用户取消走 expire 单
    /// 点，桥本身不受影响、回前台可再登记。
    func beginBridgeSession(renewal: Bool = false) {
        lock.lock()
        let exists = bridgeSessionId != nil
        lock.unlock()
        guard !exists,
              renewal
                || UIApplication.shared.applicationState
                == .active else { return }
        let title = Lang.t("liveops.bridge_session")
        let id = Self.identifierPrefix
            + "bridge."
            + UUID().uuidString.lowercased()
        // 副题认当前状态不认标题：待命=保活词，
        // 执行中由 noteBridgeTask 覆写工具名+计
        // 数，终态覆写完成/失败词（2026-12-30
        // 真机 301：副题回落标题同词「桥连接/
        // 桥连接」）。标题副题永不重复。
        let standby = Lang.t(
            "liveops.bridge_standby")
        let s = Session(
            core: ContinuedCore(total: 86400),
            kind: .bridge, title: title,
            step: standby)
        s.isBridgeSession = true
        s.onCancel = { [weak self] in
            self?.clearBridgeSession(id: id)
        }
        lock.lock()
        guard bridgeSessionId == nil else {
            lock.unlock(); return
        }
        bridgeSessionId = id
        sessions[id] = s
        lock.unlock()
        bump()
        DiagLog.shared.log(.info,
            "CONTINUED bridge-session begin "
            + "src=continued")
        startHeartbeat(id: id)
        registerAndSubmit(id: id, title: title,
                          subtitle: standby,
                          renewal: renewal)
        scheduleStandbyRenewal(id: id)
    }

    /// 待命保活主动续期：系统过期收走的任务即
    /// 使 expirationHandler 回 success:true，
    /// 系统锁屏/岛面仍呈「任务失败」（官方口
    /// 径：系统过期=任务失败，success 参数不
    /// 覆盖过期呈现；2026-12-30 301 真机
    /// 19:20 登记、19:38 expired-standby
    /// finish ok=true、19:46 锁屏仍失败面）。
    /// 根治不在过期后补 success，在过期前主
    /// 动正常收口+续登记新会话：观测过期
    /// 13–17min，续期界取 10min。续登记被系
    /// 统拒（后台发起门）则降级队列口径，岛
    /// 面呈完成不呈失败，Diag 记行可判读。
    private func scheduleStandbyRenewal(id: String) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 600) { [weak self] in
            guard let self else { return }
            self.lock.lock()
            let alive = self.bridgeSessionId == id
                && self.sessions[id]?.core.state
                    == .running
            if alive { self.bridgeSessionId = nil }
            self.lock.unlock()
            guard alive else { return }
            DiagLog.shared.log(.info,
                "CONTINUED standby-renew id="
                + "\(String(id.suffix(8))) "
                + "src=continued")
            self.finish(id: id, success: true,
                        step: Lang.t("liveops.done"))
            self.beginBridgeSession(renewal: true)
        }
    }

    /// 桥链路状态单点入口（协调器三处接线同
    /// 认）：connected 登记、终局收口、其余空
    /// 转（瞬时断开保会话待后台重连）。
    func bridgeLinkChanged(_ state: String) {
        if state == "connected" {
            beginBridgeSession()
        } else if ["off", "unpaired", "revoked",
                   "opsDisabled"].contains(state) {
            endBridgeSession()
        }
    }

    private func clearBridgeSession(id: String) {
        lock.lock()
        if bridgeSessionId == id {
            bridgeSessionId = nil
        }
        lock.unlock()
    }

    /// 关桥/终局收口：会话在位才 finish，恰一次
    /// （纯核心守重复）。成功收口不发后台通知
    /// （notifyIfBackground 只在后台，关桥在前
    /// 台恒静默）。
    func endBridgeSession() {
        lock.lock()
        let id = bridgeSessionId
        bridgeSessionId = nil
        lock.unlock()
        guard let id else { return }
        DiagLog.shared.log(.info,
            "CONTINUED bridge-session end "
            + "src=continued")
        finish(id: id, success: true,
               step: Lang.t("liveops.done"))
    }

    private func registerAndSubmit(
        id: String, title: String, subtitle: String,
        renewal: Bool = false) {
        #if canImport(BackgroundTasks)
        guard #available(iOS 26.0, *) else {
            DiagLog.shared.log(.info,
                "CONTINUED skip reason=unsupported-os "
                + "src=continued")
            return
        }
        guard renewal
                || UIApplication.shared.applicationState
                == .active else {
            DiagLog.shared.log(.info,
                "CONTINUED skip reason=not-foreground "
                + "src=continued")
            return
        }
        let registered = BGTaskScheduler.shared.register(
            forTaskWithIdentifier: id, using: nil) {
            [weak self] task in
            guard let task = task
                as? BGContinuedProcessingTask else {
                task.setTaskCompleted(success: false)
                return
            }
            self?.bind(id: id, task: task)
        }
        guard registered else {
            DiagLog.shared.log(.warn,
                "CONTINUED skip reason=register-failed "
                + "src=continued")
            return
        }
        let request = BGContinuedProcessingTaskRequest(
            identifier: id, title: title,
            subtitle: subtitle)
        request.strategy = .fail
        do {
            try BGTaskScheduler.shared.submit(request)
            DiagLog.shared.log(.info,
                "CONTINUED submit id="
                + "\(String(id.suffix(8))) src=continued")
        } catch {
            // 改包名签名/配额/系统拒：降级宽限+
            // 实况，不假装续跑（真机保留性登记）。
            DiagLog.shared.log(.warn,
                "CONTINUED skip reason=submit-failed "
                + "src=continued")
        }
        #endif
    }

    @available(iOS 26.0, *)
    private func bind(id: String,
                      task: BGContinuedProcessingTask) {
        lock.lock()
        let s = sessions[id]
        lock.unlock()
        guard let s else {
            task.setTaskCompleted(success: false)
            return
        }
        task.progress.totalUnitCount =
            Int64(s.core.total)
        task.progress.completedUnitCount =
            Int64(s.core.done)
        s.progressObj = task.progress
        s.complete = { task.setTaskCompleted(
            success: $0) }
        s.updateTitle = { task.updateTitle(
            $0, subtitle: $1) }
        task.expirationHandler = { [weak self] in
            self?.expire(id: id)
        }
        // 任务已先于 handler 收尾（短任务）：即刻
        // 回终态，不留系统面悬挂。
        if case .finished(let ok) = s.core.state {
            task.setTaskCompleted(success: ok)
        }
    }

    /// 用户在系统进度 UI 取消/系统过期：真实
    /// 任务断执行面恰一次（onCancel）、回系统
    /// 失败，后续 finish 不翻成功（纯核心）；
    /// 待命保活会话被系统收走是正常收口（有限
    /// 时长任务到期、桥靠队列+回前台补登记），
    /// 回系统成功不呈「任务失败」。
    private func expire(id: String) {
        lock.lock()
        guard let s = sessions[id] else {
            lock.unlock(); return
        }
        let standby = s.isBridgeSession
        let claimed = standby
            ? s.core.markNormalEnd() : s.core.cancel()
        guard claimed else {
            lock.unlock(); return
        }
        let onCancel = s.onCancel
        s.onCancel = nil
        lock.unlock()
        onCancel?()
        if standby {
            DiagLog.shared.log(.info,
                "CONTINUED expired-standby id="
                + "\(String(id.suffix(8))) "
                + "src=continued")
            finish(id: id, success: true,
                   step: Lang.t("liveops.done"))
        } else {
            DiagLog.shared.log(.warn,
                "CONTINUED expired id="
                + "\(String(id.suffix(8))) "
                + "src=continued")
            finish(id: id, success: false,
                   step: Lang.t("liveops.cancelled"))
        }
    }

    /// 真实进度（插件调用计数/长操作步进）。
    func progress(id: String, done: Int,
                  total: Int? = nil, step: String) {
        lock.lock()
        guard let s = sessions[id] else {
            lock.unlock(); return
        }
        s.core.progress(done: done, total: total)
        let d = s.core.done, t = s.core.total
        let liveId = s.liveId, prog = s.progressObj
        lock.unlock()
        prog?.totalUnitCount = Int64(t)
        prog?.completedUnitCount = Int64(d)
        MomentLiveOps.shared.update(
            id: liveId, step: step, done: d, total: t)
        bump()
    }

    /// 按次任务快照：桥按次行+进行中持续任务
    /// +完成短驻。待命保活会话不入行（呈现只
    /// 认实际任务，2026-12-30 用户定版；保活
    /// 登记本身不变）。取消动作认会话 id。
    var runningSessions: [ContinuedSnapshot] {
        lock.lock(); defer { lock.unlock() }
        var out: [ContinuedSnapshot] = []
        if let bridgeTask { out.append(bridgeTask) }
        out += sessions
            .filter {
                !$0.value.isBridgeSession
                    && $0.value.core.state == .running
            }
            .map {
                ContinuedSnapshot(
                    id: $0.key, title: $0.value.title,
                    detail: $0.value.step,
                    done: $0.value.core.done,
                    total: $0.value.core.total,
                    finished: false, success: false)
            }
            .sorted { $0.title < $1.title }
        out += finishedSnapshots.values
            .sorted { $0.title < $1.title }
        return out
    }

    /// 桥按次任务呈现转记（LiveOps 调度单源）：
    /// 进行中带计数细节，完成态短驻 5s 后消退
    /// （与实况静默窗同拍，endBridgeLive 亦清）。
    func noteBridgeTask(title: String, detail: String,
                        done: Int, total: Int,
                        finished: Bool,
                        success: Bool = true) {
        lock.lock()
        bridgeTaskClear?.cancel()
        bridgeTaskClear = nil
        bridgeTask = ContinuedSnapshot(
            id: "bridge-task", title: title,
            detail: detail, done: done,
            total: max(total, 1),
            finished: finished,
            success: finished && success)
        // 系统岛面同账驱动：待命会话的持续处理
        // 面是真机唯一岛面（自有样式扩展未捆
        // 绑），副题认工具名+计数、终态认完成/
        // 失败词，Progress 认真实计数——不写
        // 即副题恒「桥连接」同词、分数恒≈0，
        // compact 右侧全黑读作没样式。
        let standby = bridgeSessionId
            .flatMap { sessions[$0] }
        let writer = standby?.updateTitle
        let prog = standby?.progressObj
        lock.unlock()
        // 副题映射单点：执行中=工具名+计数、终
        // 态=完成/失败词；detail 空或与标题同词
        // 时回落保活词，标题副题永不重复。
        var subtitle = finished
            ? Lang.t(success
                ? "liveops.done" : "liveops.failed")
            : "\(detail) \(done)/\(max(total, 1))"
        if subtitle.isEmpty || subtitle == title {
            subtitle = Lang.t(
                "liveops.bridge_standby")
        }
        writer?(title, subtitle)
        prog?.totalUnitCount =
            Int64(max(total, 1))
        prog?.completedUnitCount = Int64(done)
        DiagLog.shared.log(.info,
            "CONTINUED island-title "
            + "title=\(title) sub=\(subtitle) "
            + "src=continued")
        bump()
        if finished {
            let work = DispatchWorkItem { [weak self] in
                self?.clearBridgeTask()
            }
            lock.lock()
            bridgeTaskClear = work
            lock.unlock()
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 5, execute: work)
        }
    }

    func clearBridgeTask() {
        lock.lock()
        bridgeTaskClear?.cancel()
        bridgeTaskClear = nil
        let had = bridgeTask != nil
        bridgeTask = nil
        let standby = bridgeSessionId
            .flatMap { sessions[$0] }
        let writer = standby?.updateTitle
        let prog = standby?.progressObj
        let coreDone = standby?.core.done ?? 0
        let coreTotal = standby?.core.total ?? 1
        lock.unlock()
        // 完成短驻消退后岛面回待命口径：副题
        // 回保活词（不回标题同词）、Progress
        // 回心跳账，不挂终态词常驻。
        if had {
            let title = Lang.t(
                "liveops.bridge_session")
            let standby = Lang.t(
                "liveops.bridge_standby")
            writer?(title, standby)
            DiagLog.shared.log(.info,
                "CONTINUED island-title "
                + "title=\(title) sub=\(standby) "
                + "src=continued")
            prog?.totalUnitCount =
                Int64(coreTotal)
            prog?.completedUnitCount =
                Int64(coreDone)
            bump()
        }
    }
    /// 用户在高级页取消：走 expire 单点，
    /// 与系统取消同路恰一次。
    func cancelSession(id: String) {
        expire(id: id)
        bump()
    }

    private func startHeartbeat(id: String) {
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.lock.lock()
            guard let s = self.sessions[id],
                  s.core.state == .running else {
                self.lock.unlock(); return
            }
            s.core.heartbeat()
            let d = s.core.done, t = s.core.total
            // 桥按次任务在位时待命面 Progress 认
            // 真实计数（noteBridgeTask 写者），
            // 心跳 86400 账不覆写打穿分数。
            let prog = (s.isBridgeSession
                && self.bridgeTask != nil)
                ? nil : s.progressObj
            let liveId = s.liveId, step = s.step
            self.lock.unlock()
            prog?.completedUnitCount = Int64(d)
            // 实况同拍驱动：心跳只写系统 Progress
            // 不调 LiveOps.update 时，灵动岛/锁屏
            // done 恒停 0（2026-12-30 真机报）。
            // 5s 节流合并在 LiveOps 内，心跳 2s
            // 调用只留最新帧。桥会话 liveId 为
            // nil 恒空转（不另起实况口径不变）。
            MomentLiveOps.shared.update(
                id: liveId, step: step, done: d,
                total: t)
            // 行内进度认 revision 刷新：心跳不 bump
            // 则 SwiftUI 快照恒停初值（系统面已动、
            // app 内不动，2026-12-30 真机照片）。
            self.bump()
            self.startHeartbeat(id: id)
        }
        lock.lock()
        sessions[id]?.heartbeat = work
        lock.unlock()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2, execute: work)
    }

    /// 收尾单点：系统回执+实况终态+后台通知同
    /// 源恰一次。
    func finish(id: String, success: Bool,
                step: String) {
        lock.lock()
        guard let s = sessions[id],
              let ok = s.core.finish(success: success)
        else { lock.unlock(); return }
        s.heartbeat?.cancel()
        let liveId = s.liveId
        let complete = s.complete
        let title = s.title
        sessions[id] = nil
        // 完成态短驻提示（待命会话除外）：5s 后
        // 消退不挂着，下次任务同理调起新行。
        if !s.isBridgeSession {
            finishedSnapshots[id] = ContinuedSnapshot(
                id: id, title: title, detail: step,
                done: s.core.done,
                total: s.core.total,
                finished: true, success: ok)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 5) { [weak self] in
                guard let self else { return }
                self.lock.lock()
                self.finishedSnapshots[id] = nil
                self.lock.unlock()
                self.bump()
            }
        }
        lock.unlock()
        if let complete {
            complete(ok)
        } else {
            #if canImport(BackgroundTasks)
            BGTaskScheduler.shared.cancel(
                taskRequestWithIdentifier: id)
            #endif
        }
        MomentLiveOps.shared.end(
            id: liveId,
            result: ok ? .ok : .failed, step: step)
        DiagLog.shared.log(.info,
            "CONTINUED finish id="
            + "\(String(id.suffix(8))) ok=\(ok) "
            + "src=continued")
        // 待命会话过期/收口非任务终局：不发完成
        // /失败通知（误读任务失败根源），回前台
        // 由协调器补登记。
        if !s.isBridgeSession {
            notifyIfBackground(title: title, ok: ok)
        }
        bump()
    }

    private func notifyIfBackground(title: String,
                                    ok: Bool) {
        guard UIApplication.shared.applicationState
            != .active,
              MomentLiveOps.notifyEnabled else { return }
        #if canImport(UserNotifications)
        let content = UNMutableNotificationContent()
        content.title =
            MomentLiveOps.sourcedTitle(.ext, title)
        content.body = Lang.t(ok
            ? "liveops.done" : "liveops.failed")
        let req = UNNotificationRequest(
            identifier: "moment.continued."
                + UUID().uuidString,
            content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
        #endif
    }
}
