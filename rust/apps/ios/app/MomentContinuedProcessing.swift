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
        case running, cancelled, finished(Bool)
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
    /// 封顶，终态才满格——呈现不冒充完成。
    mutating func heartbeat() {
        guard state == .running else { return }
        let cap = total * 9 / 10
        if done < cap { done += 1 }
    }

    /// 用户取消/系统过期：恰一次迁移，返回是否
    /// 本次生效（重复 expiration 恒空转）。
    mutating func cancel() -> Bool {
        guard state == .running else { return false }
        state = .cancelled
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
        case .running:
            done = total
            state = .finished(success)
            return success
        }
    }
}

struct ContinuedSnapshot: Identifiable {
    let id: String
    let title: String
    let done: Int
    let total: Int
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
        var liveId: String?
        var onCancel: (() -> Void)?
        var complete: ((Bool) -> Void)?
        var progressObj: Progress?
        var heartbeat: DispatchWorkItem?
        init(core: ContinuedCore, kind: LiveOpKind,
             title: String) {
            self.core = core
            self.kind = kind
            self.title = title
        }
    }

    private var sessions: [String: Session] = [:]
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
                        kind: kind, title: title)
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
    func beginBridgeSession() {
        lock.lock()
        let exists = bridgeSessionId != nil
        lock.unlock()
        guard !exists,
              UIApplication.shared.applicationState
                == .active else { return }
        let title = Lang.t("liveops.bridge_session")
        let id = Self.identifierPrefix
            + "bridge."
            + UUID().uuidString.lowercased()
        let s = Session(
            core: ContinuedCore(total: 86400),
            kind: .bridge, title: title)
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
                          subtitle: title)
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
        id: String, title: String, subtitle: String) {
        #if canImport(BackgroundTasks)
        guard #available(iOS 26.0, *) else {
            DiagLog.shared.log(.info,
                "CONTINUED skip reason=unsupported-os "
                + "src=continued")
            return
        }
        guard UIApplication.shared.applicationState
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
        task.expirationHandler = { [weak self] in
            self?.expire(id: id)
        }
        // 任务已先于 handler 收尾（短任务）：即刻
        // 回终态，不留系统面悬挂。
        if case .finished(let ok) = s.core.state {
            task.setTaskCompleted(success: ok)
        }
    }

    /// 用户在系统进度 UI 取消/系统过期：断执行
    /// 面恰一次（onCancel），实况 aborted 收口，
    /// 回系统失败。后续 finish 不翻成功（纯核心）。
    private func expire(id: String) {
        lock.lock()
        guard let s = sessions[id],
              s.core.cancel() else {
            lock.unlock(); return
        }
        let onCancel = s.onCancel
        s.onCancel = nil
        lock.unlock()
        onCancel?()
        DiagLog.shared.log(.warn,
            "CONTINUED expired id="
            + "\(String(id.suffix(8))) src=continued")
        finish(id: id, success: false,
               step: Lang.t("liveops.cancelled"))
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

    /// 带 id 快照：取消动作认会话 id。
    var runningSessions: [ContinuedSnapshot] {
        lock.lock(); defer { lock.unlock() }
        return sessions
            .filter { $0.value.core.state == .running }
            .map {
                ContinuedSnapshot(
                    id: $0.key, title: $0.value.title,
                    done: $0.value.core.done,
                    total: $0.value.core.total)
            }
            .sorted { $0.title < $1.title }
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
            let prog = s.progressObj
            self.lock.unlock()
            prog?.completedUnitCount = Int64(d)
            _ = t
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
        notifyIfBackground(title: title, ok: ok)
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
