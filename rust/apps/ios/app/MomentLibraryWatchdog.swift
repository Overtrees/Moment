// 看门狗前台感知面（线 W，自 MomentLibrary 拆出，SZ216 体量锁）：复查裁决单点、前台累计计时、复查排程与 scenePhase 钩子。
import Foundation
import SwiftUI
import UIKit
extension Library {
    /// 复查裁决（线 W）：纯函数单点——已加载/
    /// 安全模式/代际失效即弃；不在前台或前台
    /// 宽限未满即重排（挂起期流逝的墙钟不算
    /// 宽限，真机实证：后台唤醒后 pending 在
    /// 后台先行、+2s 宽限在挂起中流逝、回前
    /// 台排空时复查先于 didLoad 误响）；前台
    /// 宽限满且仍未加载才正式响。
    enum WatchdogRecheckDecision: Equatable {
        case fire
        case drop
        case reschedule(after: Double)
    }

    static func watchdogRecheckDecision(
        didLoad: Bool, bootIsSafe: Bool,
        genOK: Bool,
        foregroundSince: CFAbsoluteTime?,
        now: CFAbsoluteTime,
        grace: Double) -> WatchdogRecheckDecision {
        if didLoad || bootIsSafe || !genOK {
            return .drop
        }
        guard let since = foregroundSince else {
            return .reschedule(after: grace)
        }
        let elapsed = now - since
        if elapsed >= grace { return .fire }
        return .reschedule(after: grace - elapsed)
    }

    /// 前台累计毫秒（线 W）：进程起算减挂起跨
    /// 度累计与在途挂起跨度，SMOKE 首帧/数据
    /// 计时口径——后台唤醒的 26 分钟挂起不再
    /// 记成首帧耗时。
    static func foregroundMs(
        uptime: TimeInterval, t0: TimeInterval,
        suspendedAccumMs: Int,
        suspendStartUptime: TimeInterval?) -> Int {
        var ms = Int((uptime - t0) * 1000)
            - suspendedAccumMs
        if let start = suspendStartUptime {
            ms -= Int((uptime - start) * 1000)
        }
        return max(0, ms)
    }

    func foregroundMs() -> Int {
        Self.foregroundMs(
            uptime: ProcessInfo.processInfo
                .systemUptime,
            t0: Clock.t0,
            suspendedAccumMs: suspendedAccumMs,
            suspendStartUptime: suspendStartUptime)
    }

    func dismissWatchdog() {
        if watchdogFired { watchdogFired = false }
    }

    /// 浮条「进入救援」：切安全模式页（来源标
    /// watchdog，RESCUE enter 行在此补记——判定点
    /// 的同名行只覆盖启动判定来源）。
    /// 应用晚到就绪（didLoad 变真）时浮条自撤
    /// （根视图 onChange 调用，对位 Web 轮询自撤）。
}
