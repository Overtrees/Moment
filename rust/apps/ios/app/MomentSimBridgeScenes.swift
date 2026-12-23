// 桥测转模拟器景（线 Y，2026-12-18）：桥景
// 五景与 export 探针的模拟器等价入口，自
// MomentSimSelfVerify.swift 按 SZ216 体量拆
// 分迁入（判读逐字不变）。进程内直调桥测面
// 同一驱动核/探针，不经中继配对；sim 构建
// 同开 MOMENT_BRIDGE_TESTS，生产包两旗皆关
// 零残留。仅 sim 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
import PDFKit
#if MOMENT_SIM_SCREENSHOTS

extension ListView {
    /// DONE 带检查总数：数行首 ^PASS/^FAIL
    /// （SimCheckTally.suffixHead 同义），失败
    /// 分支 FAIL 行同入账，checks=passes+fails。
    func bridgeDoneLine(_ scene: String,
                        _ tail: String,
                        _ lines: [String]) -> String {
        "DONE \(scene) \(tail) "
            + SimCheckTally.suffixHead(
                lines: lines, passHead: "PASS",
                failHead: "FAIL")
    }

    // ── 桥测转模拟器景（线 Y，2026-12-18 用户
    // 裁定桥测四项转模拟器验）：进程内直调桥
    // 测面同一驱动核/探针（UITestDriver、
    // BridgeExportProbe、BridgeScenarioTools），
    // 不经中继配对——锁的 L1/L2 决策与桥景
    // 同体，证据层为模拟器层。sim 构建同开
    // MOMENT_BRIDGE_TESTS（revyl-sim-build.sh）；
    // 生产包两旗皆关，本段零残留。

    func openBridgeExportProbeScene() {
        #if MOMENT_BRIDGE_TESTS
        BridgeExportProbe.run { payload in
            var lines: [String] = []
            let checks = payload["checks"]
                as? [[String: Any]] ?? []
            for c in checks {
                let name = c["name"] as? String
                    ?? "?"
                let pass = c["pass"] as? Bool
                    ?? false
                let detail = c["detail"]
                    as? String ?? ""
                lines.append(
                    "\(pass ? "PASS" : "FAIL") "
                    + "export-probe \(name)"
                    + (detail.isEmpty
                        ? "" : " \(detail)"))
            }
            let passed = payload["passed"]
                as? Int ?? -1
            let failed = payload["failed"]
                as? Int ?? -1
            lines.append(
                "TOTAL export-probe "
                + "n=\(checks.count) "
                + "passed=\(passed) "
                + "failed=\(failed)")
            for key in ["renderInfo",
                        "renderInfoLong",
                        "renderInfoBg"] {
                let info = payload[key]
                    as? [String: Int] ?? [:]
                lines.append(
                    "INFO \(key) "
                    + info.sorted { $0.key < $1.key }
                        .map { "\($0.key)=\($0.value)" }
                        .joined(separator: " "))
            }
            for e in DiagLog.shared.today
            where e.text.contains("EXPORT") {
                lines.append("DIAG \(e.text)")
            }
            lines.append(
                "DONE bridge-export-probe")
            self.svWrite("bridge-export-probe",
                         lines)
        }
        #else
        svWrite("bridge-export-probe", [
            "FAIL export-probe "
            + "bridge-tests-not-compiled",
            "DONE bridge-export-probe"])
        #endif
    }

    func openBridgeUITestScene(
        _ scene: String, scenario: String) {
        #if MOMENT_BRIDGE_TESTS
        // TRANSITION 等步进判读行在 trace 档
        // （默认关）：桥景判读依赖之，景侧显式
        // 开 trace（真机桥会话同靠流水档在位）。
        DiagLog.shared.setTraceEnabled(true)
        switch UITestDriver.shared.begin(
            scenario: scenario, library: library) {
        case .failure(let e):
            let lines = ["FAIL uitest begin "
                + "\(e.code) " + e.message]
            svWrite(scene, lines + [bridgeDoneLine(
                scene, "code=begin_failed", lines)])
        case .success(let runId):
            pollBridgeUITest(scene: scene,
                            runId: runId, left: 240)
        }
        #else
        let lines = [
            "FAIL uitest bridge-tests-not-compiled"]
        svWrite(scene, lines + [bridgeDoneLine(
            scene, "code=not_compiled", lines)])
        #endif
    }

    #if MOMENT_BRIDGE_TESTS
    private func pollBridgeUITest(
        scene: String, runId: String, left: Int) {
        guard let job = UITestDriver.shared
            .job(runId) else {
            let lines = ["FAIL uitest job-missing"]
            svWrite(scene, lines + [bridgeDoneLine(
                scene, "code=job_missing", lines)])
            return
        }
        if job.status == "running" {
            guard left > 0 else {
                let lines = ["FAIL uitest timeout"]
                svWrite(scene, lines
                    + [bridgeDoneLine(
                        scene, "code=timeout", lines)])
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2) {
                self.pollBridgeUITest(
                    scene: scene, runId: runId,
                    left: left - 1)
            }
            return
        }
        var lines: [String] = []
        for rec in job.stepRecords {
            let label = rec["label"] as? String
                ?? "?"
            let ok = rec["ok"] as? Bool ?? false
            // 步 note 入审计行：守卫退出面
            // （如 seatedEditor/tv 落焦）只
            // 有 note 无断言，旧审计行丢
            // note 致红不可判别。
            let note = rec["note"] as? String
            lines.append(
                "\(ok ? "PASS" : "FAIL") "
                + "step \(label)"
                + (note.map { " note=\($0)" }
                    ?? ""))
            let asserts = rec["assertions"]
                as? [[String: Any]] ?? []
            for a in asserts {
                let name = a["name"] as? String
                    ?? "?"
                let pass = a["pass"] as? Bool
                    ?? false
                let exp = a["expected"]
                    as? String ?? ""
                let act = a["actual"]
                    as? String ?? ""
                lines.append(
                    "\(pass ? "PASS" : "FAIL") "
                    + "assert \(name)"
                    + (pass ? ""
                        : " expected=\(exp) "
                        + "actual=\(act)"))
            }
        }
        if lines.isEmpty {
            lines.append("FAIL uitest no-steps")
        }
        lines.append(bridgeDoneLine(
            scene,
            "code=\(job.code) status=\(job.status)",
            lines))
        svWrite(scene, lines)
    }
    #endif

    func openBridgeScenarioScene(
        _ scene: String, scenario: String) {
        #if MOMENT_BRIDGE_TESTS
        DiagLog.shared.setTraceEnabled(true)
        switch BridgeScenarioTools.run(
            ["scenario": scenario],
            library: library) {
        case .failure(let e):
            let lines = ["FAIL scenario begin "
                + "\(e.code) " + e.message]
            svWrite(scene, lines + [bridgeDoneLine(
                scene, "code=begin_failed", lines)])
        case .success(let payload):
            let runId = payload["runId"]
                as? String ?? ""
            pollBridgeScenario(scene: scene,
                               runId: runId,
                               left: 240)
        }
        #else
        let lines = [
            "FAIL scenario bridge-tests-not-compiled"]
        svWrite(scene, lines + [bridgeDoneLine(
            scene, "code=not_compiled", lines)])
        #endif
    }

    #if MOMENT_BRIDGE_TESTS
    private func pollBridgeScenario(
        scene: String, runId: String, left: Int) {
        guard let run = BridgeScenarioJournal
            .run(runId) else {
            let lines = ["FAIL scenario run-missing"]
            svWrite(scene, lines + [bridgeDoneLine(
                scene, "code=run_missing", lines)])
            return
        }
        if run.status == "running" {
            guard left > 0 else {
                let lines = ["FAIL scenario timeout"]
                svWrite(scene, lines
                    + [bridgeDoneLine(
                        scene, "code=timeout", lines)])
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2) {
                self.pollBridgeScenario(
                    scene: scene, runId: runId,
                    left: left - 1)
            }
            return
        }
        var lines: [String] = []
        if let data = run.stepsJSON.data(
            using: .utf8),
           let steps = try? JSONSerialization
            .jsonObject(with: data)
            as? [[String: Any]] {
            for rec in steps {
                let label = rec["label"]
                    as? String ?? "?"
                let ok = rec["ok"] as? Bool
                    ?? false
                lines.append(
                    "\(ok ? "PASS" : "FAIL") "
                    + "step \(label)")
                let asserts = rec["assertions"]
                    as? [[String: Any]] ?? []
                for a in asserts {
                    let name = a["name"]
                        as? String ?? "?"
                    let pass = a["pass"]
                        as? Bool ?? false
                    lines.append(
                        "\(pass ? "PASS" : "FAIL") "
                        + "assert \(name)")
                }
            }
        } else {
            lines.append(
                "FAIL scenario steps-unparseable")
        }
        if lines.isEmpty {
            lines.append("FAIL scenario no-steps")
        }
        lines.append(bridgeDoneLine(
            scene,
            "code=\(run.code) status=\(run.status)",
            lines))
        svWrite(scene, lines)
    }
    #endif
    /// 子页景导航（线 AD）：开屏盖层退场与设置呈现
    /// 竞争时单发 openSettings 可被吞（景截图停在
    /// 首页实证三轮）——被吞时 dest 已置位而 cover
    /// 未出，复核 dest 无从分辨；+2s 无条件清位
    /// 重派强制重新呈现，已呈现时仅多一次退场/
    /// 入场动画，落定信号（settle 5s）在重派后
    /// 仍有约 2s 余量。
    func openSubpageSettingsScene() {
        nav.openSettings()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            nav.dest = nil
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4) {
                nav.openSettings()
            }
        }
    }

    /// 导出进度两态景（线 BP）：首页底上呈现进行
    /// 中条 / 完成条同景判读形态（转圈+文案、勾
    /// 选+文案）；漏斗序由 bridge-scenario-
    /// multiselect-export 行为锁，本景只锁视觉形。
    /// 完成态 3s 自动消失，景内周期重投保截图窗
    /// 内在位（仅景面行为、不改产品口径）。
    func openExportProgressScene(done: Bool) {
        openHomeManyScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            if done {
                // 完成条 3s 自动消失：周期重投
                // 保截图窗内在位（线 CS-① 回填
                // 判读：旧两投窗外截图未捕获条
                // 面，50802791202 实证）。重投
                // 间隔 2s < 驻留 3s，至景收口。
                func reshow(_ left: Int) {
                    guard left > 0 else { return }
                    FailToast.shared.showSuccess(
                        Lang.t("export.done"))
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 2.0) {
                        reshow(left - 1)
                    }
                }
                reshow(30)
            } else {
                FailToast.shared.showProgress(
                    Lang.t("export.exporting"))
            }
            DiagLog.shared.log(.info,
                "SIM export-progress "
                + "done=\(done ? 1 : 0)")
        }
    }
}

#endif
