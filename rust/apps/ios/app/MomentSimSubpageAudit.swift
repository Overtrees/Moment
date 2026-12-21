// 子页全量适配景（线 AI，2026-12-19）：日志视窗页
// 返回钮真点链（横屏偶发无响应定因+修复后回归
// 锁）。仅 sim 构建编入，生产包零残留。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 子页截图景夹具（线 AI）：备份历史与桥
    /// 最近调用在模拟器恒空，双列右栏无卡可
    /// 量——景前经产品 API 种入（备份记录直
    /// 写 backupOpsV2 存储键、桥调用经
    /// recordCall 本人，模拟器专属调用点），
    /// 双列与单列负对照同景可判。
    func seedSubpageAuditFixtures(scene: String) {
        // 空历史景（线 CT 双列常驻）：清备份记录
        // 键使右栏呈空态卡，与种入景成对判读。
        if scene == "subpage-backup-empty" {
            UserDefaults.standard.removeObject(
                forKey: "backupOpsV2")
        }
        if scene == "subpage-backup" {
            let ops = [
                Library.BackupOp(
                    ts: Date().timeIntervalSince1970
                        - 3600, ok: true,
                    kind: "export",
                    detail: "moment-backup.zip"),
                Library.BackupOp(
                    ts: Date().timeIntervalSince1970
                        - 90000, ok: true,
                    kind: "import",
                    detail: "moment-backup.zip"),
            ]
            if let data = try? JSONEncoder()
                .encode(ops) {
                UserDefaults.standard.set(
                    data, forKey: "backupOpsV2")
            }
        }
        if scene == "subpage-bridge" {
            BridgeCoordinator.shared.recordCall(
                tool: "notes.list", code: "ok", ms: 12)
            BridgeCoordinator.shared.recordCall(
                tool: "notes.read", code: "ok", ms: 8)
            BridgeCoordinator.shared.recordCall(
                tool: "diag.tail", code: "ok", ms: 21)
        }
    }

    /// 日志视窗页返回钮真点景（用户 2026-12-19
    /// 190 真机实报：手机横屏点返回偶发无响应、
    /// 竖屏正常）：导航预置 settings→advanced→
    /// diag→today（各 nav init 景预置），景发布
    /// 返回钮实测帧中心 + 窗 hitTest 命中链（定
    /// 因：命中落点认序位事实），workflow idb
    /// 真点按，五轮「点返回→回诊断页→重开」全
    /// 通才 PASS。断言锁行为：真点按后 route
    /// 回空（呈现真退场），不认程序化 dismiss。
    func openSubpageDiaglogBacktapScene() {
        var lines: [String] = []
        var lastFrame: CGRect?
        var lastWinKey: String?
        func flush(done: Bool = false) {
            var out = lines
            if done { out.append("DONE") }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? out.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-subpage-diaglog-backtap.txt"),
                atomically: true, encoding: .utf8)
        }
        func entry(_ id: String) -> UITestSurfaceEntry? {
            UITestRegistry.shared.entry(
                id: id, instance: "-")
        }
        func backEntry() -> UITestSurfaceEntry? {
            entry("settings.diaglog.back")
                ?? entry("chrome.back")
        }
        func frameText(_ f: CGRect?) -> String {
            guard let f else { return "nil" }
            return "\(Int(f.minX)),\(Int(f.minY)),"
                + "\(Int(f.width)),\(Int(f.height))"
        }
        func hitChain(_ p: CGPoint) -> String {
            guard let win = UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })
            else { return "nowin" }
            var v = win.hitTest(p, with: nil)
            var names: [String] = []
            var depth = 0
            while let cur = v, depth < 8 {
                names.append(
                    String(describing: type(of: cur)))
                v = cur.superview
                depth += 1
            }
            return names.joined(separator: ">")
        }
        func routeNow() -> String {
            entry("settings.diag")?
                .state["route"]?() ?? "?"
        }
        func round(_ n: Int, _ hits: Int,
                   _ tries: Int) {
            guard tries > 0 else {
                lines.append(
                    "backtap round=\(n) noframe"
                    + " diaglog="
                    + (entry("settings.diaglog")
                        != nil ? "1" : "0")
                    + " back="
                    + (backEntry() != nil
                        ? "1" : "0")
                    + " frame=" + frameText(
                        backEntry()?.frameInWindow())
                    + " route=" + routeNow())
                flush()
                finish(hits)
                return
            }
            // 帧稳定判据（50446707262 教训：锚帧
            // 首帧停在原点 (0,0,46,46)、纯布局移
            // 动不触发 updateUIView 刷新）：连续
            // 两读等值且非原点才认帧，防陈旧帧
            // 误点。
            guard let f = backEntry()?
                .frameInWindow(), f.width > 0,
                f.minX > 0 || f.minY > 0 else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    round(n, hits, tries - 1)
                }
                return
            }
            if lastFrame != f {
                lastFrame = f
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    round(n, hits, tries - 1)
                }
                return
            }
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
            let ww = Int(win?.bounds.width ?? 0)
            let wh = Int(win?.bounds.height ?? 0)
            // 窗尺寸稳定判据（50464853635 教训：
            // hinge 旋转未落定时帧已稳定在竖屏
            // 坐标、靶位发布后旋转落定钮移位、
            // idb 按旧坐标落空）：窗尺寸连续两
            // 读等值才认靶，旋转瞬态不发布。
            let winKey = "\(ww)x\(wh)"
            if lastWinKey != winKey {
                lastWinKey = winKey
                lastFrame = nil
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    round(n, hits, tries - 1)
                }
                return
            }
            let c = CGPoint(x: f.midX, y: f.midY)
            lines.append(
                "backtap frame round=\(n) back="
                + frameText(f)
                + " export=" + frameText(
                    entry("settings.diaglog.export")?
                        .frameInWindow()
                    ?? entry("chrome.trailing")?
                        .frameInWindow())
                + " card=" + frameText(
                    entry("settings.diaglog.card")?
                        .frameInWindow())
                + " form="
                + DuoChrome.shared.homeForm.rawValue)
            lines.append(
                "backtap hit round=\(n) chain="
                + hitChain(c))
            lines.append(
                "backtap target\(n) x=\(Int(c.x))"
                + " y=\(Int(c.y)) winW=\(ww) winH=\(wh)")
            flush()
            // 等退场窗 20s（线 CS-①）：驱动
            // 首点未落账时窗内补点一次，窗须
            // 覆盖补点+退场动画（旧 12s 窗单
            // 点落空即整景 FAIL）。
            waitPop(n, hits, 40)
        }
        // 退场判据认日志页锚在位（50446707262：
        // 覆盖页的诊断页锚在 push 后注销、route
        // 读回 "?" 永不回空）：日志页锚消失 =
        // 呈现真退场。
        func popped() -> Bool {
            entry("settings.diaglog") == nil
        }
        func waitPop(_ n: Int, _ hits: Int,
                     _ tries: Int) {
            if popped() {
                lines.append(
                    "backtap tapped\(n) ok=1")
                flush()
                if n >= 5 {
                    finish(hits + 1)
                    return
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.2) {
                    reopen(n + 1, hits + 1, 30)
                }
                return
            }
            guard tries > 0 else {
                lines.append(
                    "backtap tapped\(n) ok=0 route="
                    + routeNow()
                    + " diaglog="
                    + (entry("settings.diaglog")
                        != nil ? "1" : "0"))
                flush()
                finish(hits)
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                waitPop(n, hits, tries - 1)
            }
        }
        func reopen(_ n: Int, _ hits: Int,
                    _ tries: Int) {
            guard tries > 0 else {
                lines.append(
                    "backtap reopen\(n) diag=0")
                flush()
                finish(hits - 1)
                return
            }
            if entry("settings.diag") != nil {
                entry("settings.diag")?
                    .actions["openToday"]?(nil)
                lastFrame = nil
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.8) {
                    round(n, hits, 90)
                }
                return
            }
            if tries % 8 == 0 {
                entry("settings.advanced")?
                    .actions["openDiag"]?(nil)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                reopen(n, hits, tries - 1)
            }
        }
        func finish(_ hits: Int) {
            lines.append(hits >= 5
                ? "backtap PASS hits=\(hits)/5"
                : "backtap FAIL hits=\(hits)/5")
            flush(done: true)
        }
        // 导航动作驱动（复现轮 50440451165 教训：
        // 三级预置连推在首帧未达日志页、景空等
        // noframe）：设置呈现后逐级等自检面在位
        // 再经产品动作开页（openDiag/openToday
        // 与行点按同体），每级发布 nav 诊断行。
        func navDiag(_ tries: Int) {
            guard tries > 0 else {
                lines.append(
                    "backtap nav diag=0 route="
                    + routeNow())
                flush()
                finish(0)
                return
            }
            if entry("settings.diag") != nil {
                lines.append("backtap nav diag=1")
                flush()
                entry("settings.diag")?
                    .actions["openToday"]?(nil)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2) {
                    round(1, 0, 90)
                }
                return
            }
            // 转场中写 route 会被 SwiftUI 丢弃
            // （50451883016：openDiag 首发落空）：
            // 每 4s 重发开页动作直至诊断面在位。
            if tries % 8 == 0 {
                entry("settings.advanced")?
                    .actions["openDiag"]?(nil)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                navDiag(tries - 1)
            }
        }
        func navAdvanced(_ tries: Int) {
            guard tries > 0 else {
                lines.append(
                    "backtap nav advanced=0"
                    + " settings="
                    + (entry("settings.view")
                        != nil ? "1" : "0"))
                flush()
                finish(0)
                return
            }
            if entry("settings.advanced") != nil {
                lines.append(
                    "backtap nav advanced=1")
                flush()
                entry("settings.advanced")?
                    .actions["openDiag"]?(nil)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2) {
                    navDiag(90)
                }
                return
            }
            // 设置呈现落空自愈（50467831808：
            // 旋转期呈现未达高级面）：设置面
            // 不在位时每 10s 重发呈现动作。
            if tries % 20 == 0,
               entry("settings.view") == nil {
                openSubpageSettingsScene()
            }
            // 高级页导航重发（线 CS-①，#1359
            // 两轮同签名 advanced=0）：旧式只
            // 靠 SettingsNav init 预置
            // route=.advanced，sheet 呈现期预
            // 置未形成 push 时高级面恒不在位、
            // 本环空等至超时。改经产品动作
            // settings.view openAdvanced 重发
            // （同 navDiag openDiag 重发式，
            // 与行点按同体）：设置面在位而高
            // 级面缺席时每 4s 重发直至在位。
            if tries % 8 == 0,
               entry("settings.view") != nil {
                entry("settings.view")?
                    .actions["openAdvanced"]?(nil)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                navAdvanced(tries - 1)
            }
        }
        openSubpageSettingsScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 4) {
            navAdvanced(180)
        }
        flush()
    }
}
#endif
