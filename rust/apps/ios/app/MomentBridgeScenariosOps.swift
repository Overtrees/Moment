// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·运维景族（自 MomentBridgeScenarios.swift 拆分）──
// ops_convergence / safe_mode_drill / ops_command_drill / cache_clear_drill 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── ops_convergence（ops，跨重启）──
    // A 段：读三层 → 直拉双源（与 ops_refresh 同
    // 一条 fetchWithOutcome 链——fetchFrom 为
    // OpsDirectives 私有，场景不另写拉取实现，
    // sanitize/落缓存口径天然同源）→ 校验缓存已
    // 收敛到源头 → 挂起。B 段（重开后）：boot
    // Applied 与源头哈希比对关单。

    static func opsConvergenceMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read effective (before)"
            ) { ctx, done in
                let eff = BridgeOpsTools
                    .opsGetEffective(
                        library: ctx.library)
                let cache = eff["currentCache"]
                    as? [String: Any] ?? [:]
                ctx.scratch["cacheBefore"] = cache
                ctx.scratch["bootAppliedBefore"] =
                    eff["bootApplied"]
                done(BridgeScenarioStepOutcome())
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "fetch dual sources"
            ) { ctx, done in
                ctx.stepStart = Date()
                OpsDirectives.shared
                    .fetchWithOutcome { outcome in
                    DispatchQueue.main.async {
                        let fetched =
                            OpsDirectives.shared
                                .current
                        let sourceHash = setHash(
                            BridgeOpsFormat.setDict(
                                fetched))
                        let fetchedLine = DiagLog
                            .shared.today.last(
                                where: {
                                    $0.text.hasPrefix(
                                        "OPS directives fetched")
                                })?.text ?? ""
                        var phaseA: [String: Any] = [
                            "sourceHash": sourceHash,
                            "successSource":
                                outcome.successSource,
                            "failures":
                                outcome.failures,
                            "fetchedLine": fetchedLine,
                        ]
                        if let expected =
                            ctx.params["expectedHash"]
                                as? String {
                            phaseA["expectedHash"] =
                                expected
                        }
                        ctx.detail["phaseA"] = phaseA
                        var out =
                            BridgeScenarioStepOutcome()
                        out.assertions = [
                            UITestAssertion(
                                name: "fetch_succeeded",
                                pass: !outcome
                                    .successSource
                                    .isEmpty,
                                expected: "a source",
                                actual: outcome
                                    .successSource
                                    .isEmpty
                                    ? "all failed: "
                                        + outcome
                                            .failures
                                            .joined(
                                                separator: ",")
                                    : outcome
                                        .successSource),
                        ]
                        if let expected =
                            ctx.params["expectedHash"]
                                as? String {
                            out.assertions.append(
                                UITestAssertion(
                                    name: "expected_hash"
                                        + "_matches",
                                    pass: sourceHash
                                        == expected,
                                    expected: expected,
                                    actual: sourceHash))
                        }
                        if !outcome.successSource
                            .isEmpty,
                           let expected =
                            ctx.params["expectedHash"]
                                as? String,
                           sourceHash != expected {
                            out.ok = false
                            out.note = "源头哈希与 "
                                + "expectedHash 不符，"
                                + "前提已破，不挂起"
                        }
                        if outcome.successSource
                            .isEmpty {
                            out.ok = false
                            out.note = "双源拉取全失败"
                        }
                        done(out)
                    }
                }
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "cache converged to source"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let sourceHash = phaseA["sourceHash"]
                    as? String ?? ""
                let cacheHash = setHash(
                    BridgeOpsFormat.setDict(
                        OpsDirectives.cached()))
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "cache_matches_source",
                        pass: cacheHash == sourceHash,
                        expected: sourceHash,
                        actual: cacheHash),
                ]
                out.ok = cacheHash == sourceHash
                done(out)
            },
            BridgeScenarioStep(
                kind: "suspend",
                label: "suspend awaiting manual "
                    + "reopen") { _, done in
                var out = BridgeScenarioStepOutcome()
                out.suspend = true
                done(out)
            },
        ]
    }

    static func opsConvergenceResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "verify bootApplied after "
                    + "reopen") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let sourceHash = phaseA["sourceHash"]
                    as? String ?? ""
                let eff = BridgeOpsTools
                    .opsGetEffective(
                        library: ctx.library)
                let bootSet = eff["bootApplied"]
                    as? [String: Any] ?? [:]
                let cacheSet = (eff["currentCache"]
                    as? [String: Any])?["set"]
                    as? [String: Any] ?? [:]
                let bootHash = setHash(bootSet)
                let cacheHash = setHash(cacheSet)
                let converged = eff["converged"]
                    as? Bool ?? false
                ctx.measurements["ops"] = [
                    "sourceHash": sourceHash,
                    "cacheHash": cacheHash,
                    "bootAppliedHash": bootHash,
                    "converged": converged,
                ]
                ctx.detail["launchLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix(
                                "LAUNCH ")
                        }
                        .suffix(10).map { $0.line }
                let allMatch = bootHash == sourceHash
                    && cacheHash == sourceHash
                ctx.conclusion = [
                    "verdict": allMatch
                        ? "converged" : "diverged",
                    "threeLayerHashMatch": allMatch,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_applied_matches"
                            + "_source",
                        pass: bootHash == sourceHash,
                        expected: sourceHash,
                        actual: bootHash),
                    UITestAssertion(
                        name: "cache_matches_source",
                        pass: cacheHash == sourceHash,
                        expected: sourceHash,
                        actual: cacheHash),
                ]
                out.ok = allMatch
                if !allMatch {
                    out.note = "三层哈希未一致（见 "
                        + "measurements.ops 对照表）"
                }
                done(out)
            },
        ]
    }

    // ── safe_mode_drill（ops，跨模式，M3c）──
    // A 段（正常会话）：经 rescue_arm_safe_mode
    // 内部同路布防（场级两段令牌已在受理层验
    // 足，内部步不重复取令牌——方案 §5.2 场级
    // 继承）→ 验标记在位 → 挂起。安全模式内自
    // 检腿是助手侧编排（方案 §3.2 例外二，引擎
    // 在安全模式不执行），journal 只记挂起态；
    // 助手以受限集工具逐个回读后调 rescue_try_
    // normal_start 回正常模式。B 段（模式翻转
    // 或下次正常启动后续跑）：回读布防审计
    // （消费恰一次的留痕）+ RESCUE 留痕行 +
    // 哨兵 lastRescueAction 关单。

    static func safeModeDrillMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "arm safe mode (internal "
                    + "rescue_arm_safe_mode)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsTools
                    .rescueArmSafeMode([
                        "reason": "safe_mode_drill "
                            + "run \(ctx.runId)",
                        "idempotencyKey":
                            "safedrill-\(ctx.runId)",
                    ]) {
                case .success(let p):
                    let cid = p["commandId"]
                        as? String ?? ""
                    ctx.detail["phaseA"] = [
                        "armCommandId": cid,
                        "armedAtMs":
                            p["armedAtMs"]
                                ?? NSNull(),
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "arm_armed",
                            pass: (p["armed"]
                                as? Bool) == true
                                && !cid.isEmpty,
                            expected: "armed + id",
                            actual: cid),
                    ]
                    out.ok = (p["armed"] as? Bool)
                        == true && !cid.isEmpty
                case .failure(let e):
                    out.ok = false
                    out.note = "arm failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "arm marker pending"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["armCommandId"]
                    as? String ?? ""
                let pending = BridgeSafeModeArmStore
                    .load()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "marker_matches_arm",
                        pass: pending?.commandId
                            == cid && !cid.isEmpty,
                        expected: cid,
                        actual: pending?.commandId
                            ?? "none"),
                ]
                out.ok = pending?.commandId == cid
                    && !cid.isEmpty
                done(out)
            },
            BridgeScenarioStep(
                kind: "suspend",
                label: "suspend for manual reopen "
                    + "into safe mode"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                out.suspend = true
                out.note = "布防已落：请用户手动重"
                    + "开 App 进安全模式；安全模式"
                    + "内自检腿由助手以受限集工具编"
                    + "排，其后 rescue_try_normal_"
                    + "start 回正常模式触发续跑"
                done(out)
            },
        ]
    }

    static func safeModeDrillResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "verify arm consumption "
                    + "audit") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["armCommandId"]
                    as? String ?? ""
                let audit = BridgeSafeModeArmStore
                    .loadAudit()
                let pending = BridgeSafeModeArmStore
                    .load()
                var armInfo: [String: Any] = [
                    "commandId": cid,
                    "consumed": audit != nil,
                    "markerGone": pending == nil,
                ]
                if let audit {
                    armInfo["applied"] =
                        audit.applied
                }
                ctx.measurements["arm"] = armInfo
                ctx.detail["rescueLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix(
                                "RESCUE ")
                        }
                        .suffix(20).map { $0.line }
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "audit_matches_arm",
                        pass: audit != nil
                            && audit?.commandId
                                == cid
                            && !cid.isEmpty,
                        expected: cid,
                        actual: audit?.commandId
                            ?? "none"),
                    UITestAssertion(
                        name: "marker_consumed",
                        pass: pending == nil,
                        expected: "marker gone",
                        actual: pending == nil
                            ? "gone" : "pending"),
                ]
                out.ok = audit != nil
                    && audit?.commandId == cid
                    && !cid.isEmpty
                    && pending == nil
                if !out.ok {
                    out.note = "布防消费留痕与本景布"
                        + "防不一致（见 measurements"
                        + ".arm）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "back in normal mode + "
                    + "normal-retry recorded"
            ) { ctx, done in
                let sentinel = LaunchSentinelStore
                    .load()
                ctx.measurements["resume"] = [
                    "bootIsSafe":
                        ctx.library.bootIsSafe,
                    "lastRescueAction":
                        sentinel.lastRescueAction,
                    "armApplied":
                        (ctx.measurements["arm"]
                            as? [String: Any])?[
                                "applied"]
                            ?? NSNull(),
                ]
                // 定源与否如实入结论：布防被
                // streak/OPS 抢先定源时 applied
                // =false，消费链仍 proven、定源
                // 归因降为 partial（不冒充）。
                let applied = (ctx.measurements[
                    "arm"] as? [String: Any])?[
                        "applied"] as? Bool
                ctx.conclusion = [
                    "chain": "proven",
                    "sourcedByBridgeArm":
                        applied ?? false,
                    "verdict": applied == true
                        ? "drill_complete"
                        : "drill_complete_partial"
                            + "_source",
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_normal",
                        pass: !ctx.library.bootIsSafe,
                        expected: "normal",
                        actual: ctx.library.bootIsSafe
                            ? "safe" : "normal"),
                    UITestAssertion(
                        name: "normal_retry_recorded",
                        pass: sentinel
                            .lastRescueAction
                            == "normal-retry",
                        expected: "normal-retry",
                        actual: sentinel
                            .lastRescueAction),
                ]
                out.ok = !ctx.library.bootIsSafe
                    && sentinel.lastRescueAction
                        == "normal-retry"
                done(out)
            },
        ]
    }

    // ── ops_command_drill（ops，M3c）──
    // 预检→签发→状态→（默认）撤销→失效确认，
    // 全程经运维命令工具的内部实现函数（场级
    // 两段在受理层，内部步不重复取令牌）。
    // awaitReopen=true：签发后挂起，用户重开
    // 后续跑验合并生效三件（bootApplied 含点
    // 名步 / LAUNCH bridgeOps= 行 / 消费计数
    // ≥1），再撤销关单。点名步缺省公式预热
    // （无消费点、零影响；受理层已验可 guard）。

    private static func opsCommandDrillStepName(
        _ ctx: BridgeScenarioContext) -> String {
        if let s = ctx.params["stepName"]
            as? String, !s.isEmpty {
            return s
        }
        let phaseA = ctx.detail["phaseA"]
            as? [String: Any] ?? [:]
        return phaseA["stepName"] as? String
            ?? OpsStep.mathPreheat
    }

    static func opsCommandDrillMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "preview command"
            ) { ctx, done in
                let step = opsCommandDrillStepName(
                    ctx)
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .preview([
                        "directive": [
                            "disableSteps": [step],
                            "forceSafeMode": false,
                        ],
                        "ttlMinutes": 60,
                    ]) {
                case .success(let p):
                    let newly = p[
                        "newlyDisabledSteps"]
                        as? [String] ?? []
                    ctx.detail["phaseA"] = [
                        "stepName": step,
                        "previewHash":
                            p["sha256"] as? String
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "preview_valid",
                            pass: (p["valid"]
                                as? Bool) == true,
                            expected: "valid",
                            actual: (p["valid"]
                                as? Bool) == true
                                ? "valid"
                                : "invalid"),
                        UITestAssertion(
                            name: "preview_diff_names"
                                + "_step",
                            pass: newly
                                .contains(step),
                            expected: step,
                            actual: newly.joined(
                                separator: ",")),
                    ]
                    out.ok = (p["valid"] as? Bool)
                        == true
                        && newly.contains(step)
                case .failure(let e):
                    out.ok = false
                    out.note = "preview failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "issue command"
            ) { ctx, done in
                let step = opsCommandDrillStepName(
                    ctx)
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools.issue(
                    [
                        "directive": [
                            "disableSteps": [step],
                            "forceSafeMode": false,
                        ],
                        "ttlMinutes": 60,
                        "idempotencyKey":
                            "opscmd-drill-"
                            + "\(ctx.runId)",
                    ],
                    pairingId: BridgeCoordinator
                        .shared.pairingId ?? "") {
                case .success(let p):
                    let cid = p["commandId"]
                        as? String ?? ""
                    var phaseA = ctx.detail[
                        "phaseA"]
                        as? [String: Any] ?? [:]
                    phaseA["commandId"] = cid
                    ctx.detail["phaseA"] = phaseA
                    out.assertions = [
                        UITestAssertion(
                            name: "issued_delivered",
                            pass: !cid.isEmpty
                                && (p[
                                    "deliveryState"]
                                    as? String)
                                    == "delivered",
                            expected: "delivered + id",
                            actual: cid),
                    ]
                    out.ok = !cid.isEmpty
                case .failure(let e):
                    out.ok = false
                    out.note = "issue failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "status shows active command"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                let st = BridgeOpsCommandTools
                    .status(["commandId": cid])
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "status_active",
                        pass: (st["active"]
                            as? Bool) == true
                            && (st["found"]
                                as? String)
                                == "active",
                        expected: "active",
                        actual: (st["found"]
                            as? String) ?? "none"),
                ]
                out.ok = (st["active"] as? Bool)
                    == true
                    && (st["found"] as? String)
                        == "active"
                if (ctx.params["awaitReopen"]
                    as? Bool) == true {
                    out.suspend = true
                    out.note = "命令已签发：请用户"
                        + "重开 App，续跑验合并生效"
                        + "后撤销关单"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "revoke + confirm inactive"
            ) { ctx, done in
                // awaitReopen 路径已在上一步挂起，
                // 本步只在单会话路径被执行到。
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .revoke(["commandId": cid]) {
                case .success:
                    let st = BridgeOpsCommandTools
                        .status(
                            ["commandId": cid])
                    ctx.conclusion = [
                        "verdict":
                            "drill_complete",
                        "foundAfterRevoke":
                            (st["found"]
                                as? String)
                                ?? "none",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "revoked_terminal",
                            pass: (st["found"]
                                as? String)
                                == "terminal"
                                && (st["active"]
                                    as? Bool)
                                    != true,
                            expected: "terminal",
                            actual: (st["found"]
                                as? String)
                                ?? "none"),
                    ]
                    out.ok = (st["found"]
                        as? String) == "terminal"
                case .failure(let e):
                    out.ok = false
                    out.note = "revoke failed: "
                        + e.code
                }
                done(out)
            },
        ]
    }

    static func opsCommandDrillResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "assert",
                label: "merged directive applied "
                    + "at launch") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                let step = opsCommandDrillStepName(
                    ctx)
                let inBoot = ctx.library
                    .bootAppliedOps
                    .isDisabled(step)
                let launchLine = DiagLog.shared
                    .today.contains {
                        $0.text.hasPrefix(
                            "LAUNCH bridgeOps=")
                            && $0.text.contains(cid)
                    }
                let st = BridgeOpsCommandTools
                    .status(["commandId": cid])
                let cmdDict = (st["command"]
                    as? [String: Any]) ?? [:]
                let launches = cmdDict[
                    "appliedLaunches"] as? NSNumber
                var appliedInfo: [String: Any] = [
                    "inBootApplied": inBoot,
                    "launchLinePresent": launchLine,
                    "deliveryState":
                        cmdDict["deliveryState"]
                            as? String ?? "none",
                ]
                if let launches {
                    appliedInfo["appliedLaunches"]
                        = launches
                }
                ctx.measurements["applied"] =
                    appliedInfo
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_applied_merged",
                        pass: inBoot,
                        expected: step + " disabled",
                        actual: inBoot
                            ? "disabled" : "absent"),
                    UITestAssertion(
                        name: "launch_bridgeops_line",
                        pass: launchLine,
                        expected:
                            "LAUNCH bridgeOps="
                            + cid,
                        actual: launchLine
                            ? "present" : "missing"),
                    UITestAssertion(
                        name: "applied_counted",
                        pass: (launches?.intValue
                            ?? 0) >= 1,
                        expected: ">=1",
                        actual: launches.map {
                            "\($0.intValue)"
                        } ?? "none"),
                ]
                out.ok = inBoot && launchLine
                    && (launches?.intValue ?? 0)
                        >= 1
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "revoke after reopen + "
                    + "confirm inactive"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .revoke(["commandId": cid]) {
                case .success:
                    let st = BridgeOpsCommandTools
                        .status(
                            ["commandId": cid])
                    ctx.conclusion = [
                        "verdict":
                            "drill_complete",
                        "foundAfterRevoke":
                            (st["found"]
                                as? String)
                                ?? "none",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "revoked_terminal",
                            pass: (st["found"]
                                as? String)
                                == "terminal",
                            expected: "terminal",
                            actual: (st["found"]
                                as? String)
                                ?? "none"),
                    ]
                    out.ok = (st["found"]
                        as? String) == "terminal"
                case .failure(let e):
                    out.ok = false
                    out.note = "revoke failed: "
                        + e.code
                }
                done(out)
            },
        ]
    }

    // ── cache_clear_drill（ops，单会话，M3c
    // 条件项转正）──
    // 经 rescue_clear_caches 的内部实现函数同
    // 路清理（场级两段在受理层）；断言三件：
    // 清后字节不增、动作留痕同名、数据面零触
    // 碰（libraryHash 由引擎卫生对账兜底）。

    static func cacheClearDrillSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "clear caches (internal "
                    + "rescue_clear_caches)"
            ) { ctx, done in
                let p = BridgeOpsTools
                    .rescueClearCaches()
                let before = (p["beforeBytes"]
                    as? NSNumber)?.int64Value ?? -1
                let after = (p["afterBytes"]
                    as? NSNumber)?.int64Value ?? -1
                ctx.measurements["cache"] = [
                    "beforeBytes": before,
                    "afterBytes": after,
                    "freedBytes":
                        (p["freedBytes"]
                            as? NSNumber)?
                            .int64Value ?? 0,
                ]
                let sentinel = LaunchSentinelStore
                    .load()
                ctx.conclusion = [
                    "verdict": "drill_complete",
                    "lastRescueAction":
                        sentinel.lastRescueAction,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "cleared_flag",
                        pass: (p["cleared"]
                            as? Bool) == true,
                        expected: "true",
                        actual: (p["cleared"]
                            as? Bool) == true
                            ? "true" : "false"),
                    UITestAssertion(
                        name: "after_not_greater",
                        pass: before >= 0
                            && after >= 0
                            && after <= before,
                        expected: "after <= before",
                        actual: "\(after) <= "
                            + "\(before)"),
                    UITestAssertion(
                        name: "action_recorded",
                        pass: sentinel
                            .lastRescueAction
                            == "cache-clear",
                        expected: "cache-clear",
                        actual: sentinel
                            .lastRescueAction),
                ]
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
        ]
    }

}
#endif
