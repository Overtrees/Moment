// 看门狗前台感知景（线 W，2026-12-18 真机
// 日志后台唤醒误响）：复查裁决表 + 前台累计
// 计时 + 真钩子时序（挂起不响/回前台宽限未
// 满不响/前台真挂死仍响），仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    func planWatchdogFg() {
        step(0.5) {
            // 裁决表（纯函数单点）：后台复查不响
            // 是本线判别行（旧内联复查只看
            // didLoad、挂起流逝宽限即误响）。
            let now: CFAbsoluteTime = 10_000
            // 宽限/期限认产品令牌现算，景侧不
            // 复刻秒数（令牌改值步长同步）。
            let grace = Library.watchdogGraceSeconds
            func dec(_ didLoad: Bool, _ safe: Bool,
                     _ genOK: Bool,
                     _ since: CFAbsoluteTime?)
                -> Library.WatchdogRecheckDecision {
                Library.watchdogRecheckDecision(
                    didLoad: didLoad, bootIsSafe: safe,
                    genOK: genOK,
                    foregroundSince: since,
                    now: now, grace: grace)
            }
            func row(_ name: String,
                     _ got: Library
                         .WatchdogRecheckDecision,
                     _ want: Library
                         .WatchdogRecheckDecision) {
                self.log("watchdogfg \(name) "
                    + "\(got == want ? "PASS" : "FAIL")"
                    + " got=\(got) want=\(want)")
            }
            row("loaded-drop", dec(true, false, true,
                                   now - grace * 5),
                .drop)
            row("safe-drop", dec(false, true, true,
                                 now - grace * 5),
                .drop)
            row("gen-drop", dec(false, false, false,
                                now - grace * 5),
                .drop)
            row("bg-reschedule",
                dec(false, false, true, nil),
                .reschedule(after: grace))
            row("grace-reschedule",
                dec(false, false, true,
                    now - grace / 2),
                .reschedule(after: grace / 2))
            row("fg-fire",
                dec(false, false, true,
                    now - grace - 1),
                .fire)
            // 前台累计计时：挂起跨度剔除。
            let fg1 = Library.foregroundMs(
                uptime: 160, t0: 100,
                suspendedAccumMs: 20_000,
                suspendStartUptime: 150)
            self.log("watchdogfg fgmath-suspended "
                + "\(fg1 == 30_000 ? "PASS" : "FAIL")"
                + " ms=\(fg1)")
            let fg2 = Library.foregroundMs(
                uptime: 160, t0: 100,
                suspendedAccumMs: 0,
                suspendStartUptime: nil)
            self.log("watchdogfg fgmath-plain "
                + "\(fg2 == 60_000 ? "PASS" : "FAIL")"
                + " ms=\(fg2)")
        }
        step(0.5) {
            // 真钩子时序：伪造未加载态布防后挂起，
            // 12s 期限在挂起中流逝不得响。
            self.library.didLoad = false
            self.library.watchdogFired = false
            self.library.armWatchdog()
            self.library.watchdogSceneSuspended()
            self.log("watchdogfg armed-suspended")
        }
        step(Library.watchdogSeconds
            + Library.watchdogGraceSeconds) {
            let fired = self.library.watchdogFired
            self.log("watchdogfg suspended-nofire "
                + "\(!fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
            self.library.watchdogSceneResumed()
        }
        step(Library.watchdogGraceSeconds + 1) {
            // 回前台重布防满窗：宽限+1 内不得响
            // （宽限与期限窗均未满）。
            let fired = self.library.watchdogFired
            self.log("watchdogfg resumed-nofire "
                + "\(!fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
        }
        step(Library.watchdogSeconds) {
            // 前台真挂死：期限+宽限满（本步与
            // 上步合计）仍未加载必须响。
            let fired = self.library.watchdogFired
            self.log("watchdogfg fg-hang-fire "
                + "\(fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
            self.library.didLoad = true
            self.library.dismissWatchdog()
            self.library.cancelWatchdog()
        }
    }
}

#endif
