// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·语言往返景（自 MomentBridgeScenariosRead.swift 拆分）──
// language_roundtrip 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── language_roundtrip（write，无夹具）──
    // 前读 → 写前快照（数据写纪律，方案 §4.3）
    // → 内部同路切目标码 → 生效码双路验 → 切回
    // 原码 → 再验。切回失败红标 language_left_
    // changed（不静默留改动，方案 §2.1）。

    static func languageRoundtripSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read current language"
            ) { ctx, done in
                let lang = BridgeSettingsTools
                    .settingsGet(
                        coordinator:
                            BridgeCoordinator.shared
                    )["language"]
                    as? [String: Any] ?? [:]
                ctx.scratch["origPreference"] =
                    lang["preference"] as? String
                        ?? "system"
                ctx.scratch["origResolved"] =
                    lang["resolved"] as? String
                        ?? LangStore.shared.code
                ctx.scratch["target"] =
                    ctx.params["code"] as? String
                        ?? "zh-CN"
                done(BridgeScenarioStepOutcome())
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "snapshot before write"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .ensureSnapshot(
                        library: ctx.library,
                        args: ["idempotencyKey":
                            "scenario:\(ctx.runId)"],
                        reason:
                            "scenario:language_roundtrip",
                        force: false) {
                case .success(let snap):
                    ctx.snapshotId = snap
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "set target language + verify"
            ) { ctx, done in
                let target = ctx.scratch["target"]
                    as? String ?? "zh-CN"
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": target,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):set"]) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let appLang = BridgeReadTools
                        .appState(
                            library: ctx.library
                        )["lang"] as? String ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_is_target",
                            pass: resolved == target,
                            expected: target,
                            actual: resolved),
                        UITestAssertion(
                            name: "app_state_lang_is"
                                + "_target",
                            pass: appLang == target,
                            expected: target,
                            actual: appLang),
                    ]
                    out.ok = resolved == target
                        && appLang == target
                case .failure(let e):
                    out.ok = false
                    out.note = "setLanguage failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore original language "
                    + "+ verify") { ctx, done in
                let pref = ctx.scratch["origPreference"]
                    as? String ?? "system"
                let origResolved = ctx.scratch[
                    "origResolved"] as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": pref,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):restore"]
                ) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let restored =
                        resolved == origResolved
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_restored",
                            pass: restored,
                            expected: origResolved,
                            actual: resolved),
                    ]
                    if !restored {
                        ctx.forcedCode =
                            "language_left_changed"
                        ctx.conclusion = [
                            "languageLeftChanged": true,
                            "currentCode": resolved,
                            "note": "切回原码未生效；"
                                + "请在设置页手动切回",
                        ]
                        out.ok = false
                    }
                case .failure(let e):
                    ctx.forcedCode =
                        "language_left_changed"
                    ctx.conclusion = [
                        "languageLeftChanged": true,
                        "currentCode":
                            LangStore.shared.code,
                        "note": "切回失败（\(e.code)）；"
                            + "请在设置页手动切回",
                    ]
                    out.ok = false
                }
                done(out)
            },
        ]
    }

}
#endif
