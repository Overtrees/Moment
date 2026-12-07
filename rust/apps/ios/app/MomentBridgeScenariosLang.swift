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

    // ── create_transition（write，夹具，方案
    // §2.2）──
    // 经新建同路（create() 开量测账 + 导航通
    // 道打开，EditorModel 按 id 认领计时痕）
    // → 等 CREATE settle 行落定 → 以共用解析
    // 器（与量测工具同一实现，单一来源）逐段
    // 解析 → 对基线护栏比对：settle 缺失/超时
    // = 场景失败；分段超护栏 = 结论 degraded
    // 并逐段列明，不整场判红（判读归助手侧）。
    // 护栏来源：fix_transition_refactor.md 真
    // 机十连实测（create 1–6ms、listpass
    // 1×3–8ms、avatar 0ms）与 round2 定案期望
    // （listpass 趟数 1、bodypass ≤3）；护栏取
    // 实测的宽放量级，只抓病理级回退，随版本
    // 修订。


    static func createTransitionSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("create_transition"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture via "
                    + "new-note path") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "新建")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open via navigation "
                    + "channel") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "await CREATE settle + "
                    + "parse vs baseline"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                DiagLog.shared.loadIfNeeded()
                let prefix = "CREATE settle "
                    + "id=\(id) "
                ctx.poll(timeoutMs: 15_000) {
                    DiagLog.shared.today.contains {
                        $0.text.hasPrefix(prefix)
                    }
                } done: { found in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard found,
                          let line = DiagLog.shared
                            .today.last(where: {
                                $0.text.hasPrefix(
                                    prefix)
                            })?.text,
                          let parsed =
                            BridgeCreateSettleParser.parseLine(line)
                    else {
                        out.ok = false
                        out.note = "15s 内无本夹具"
                            + "的 CREATE settle 行"
                        done(out)
                        return
                    }
                    let seg = parsed.segments
                    ctx.detail["settleRaw"] = line
                    ctx.measurements[
                        "createSettle"] = seg
                    let core = ["create", "model",
                                "dest", "appear"]
                    let corePresent = core
                        .allSatisfy {
                            (seg[$0] as? Int) != nil
                        }
                    var over: [String] = []
                    for k in ["create", "model",
                              "dest", "appear",
                              "avatar", "kb",
                              "listpassMs"]
                    where (seg[k] as? Int
                            ?? 0) > settleMsGuard {
                        over.append(k)
                    }
                    if (seg["listpassPasses"]
                        as? Int ?? 0)
                        > settlePassGuard {
                        over.append("listpassPasses")
                    }
                    if (seg["bodypass"] as? Int
                        ?? 0) > settleBodyPassGuard {
                        over.append("bodypass")
                    }
                    ctx.detail["settleOverGuard"] =
                        over
                    ctx.conclusion = [
                        "verdict": over.isEmpty
                            ? "within_baseline"
                            : "degraded",
                        "overGuardSegments": over,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "settle_present",
                            pass: true,
                            expected: "CREATE "
                                + "settle line",
                            actual: "id="
                                + parsed.memoId),
                        UITestAssertion(
                            name: "settle_core"
                                + "_segments",
                            pass: corePresent,
                            expected: "create/model"
                                + "/dest/appear "
                                + "numeric",
                            actual: seg.keys.sorted()
                                .joined(
                                    separator: ",")),
                    ]
                    out.ok = corePresent
                    if !over.isEmpty {
                        out.note = "分段超护栏"
                            + "（degraded，不判红）："
                            + over.joined(
                                separator: ",")
                    }
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
            // 同回合新建+打开窗扫（fix_create_
            // transition_flicker）：用户实报路径
            // 的场景同形——建篇与打开在一步内背
            // 靠背发出（模型发布与 push 同回合抵
            // 达首页派生点），转场窗（CREATE
            // dest → TRANSITION 落定）内断言两
            // 零：行派生零（冻结未立时新建的归
            // 组/行派生在窗内落 APP home rows
            // derived 行）、封面面注册零（窗内
            // 细胞换挂的直接签名）。窗外（落定
            // 后）的派生与注册是冻结释放/离窗的
            // 正常账、不在本断言面。
            BridgeScenarioStep(
                kind: "callInternal",
                label: "same-turn create+open "
                    + "window scan") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id2 = createFixture(
                    ctx, kind: nil, suffix: "同回合")
                else {
                    out.ok = false
                    out.note = "same-turn fixture "
                        + "create did not land"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId2"] = id2
                BridgeEditorTools.open(
                    ["memoId": id2],
                    library: ctx.library) { result in
                    if case .failure(let e) = result {
                        out.ok = false
                        out.note = "same-turn open "
                            + "failed: \(e.code)"
                        done(out)
                        return
                    }
                    ctx.poll(timeoutMs: 15_000) {
                        DiagLog.shared.today.contains {
                            $0.text.hasPrefix(
                                "TRANSITION id=\(id2) ")
                        }
                    } done: { found in
                        guard found,
                              let dest = DiagLog.shared
                                .today.last(where: {
                                    $0.text.hasPrefix(
                                        "CREATE dest "
                                        + "id=\(id2) ")
                                }),
                              let trans = DiagLog.shared
                                .today.last(where: {
                                    $0.text.hasPrefix(
                                        "TRANSITION "
                                        + "id=\(id2) ")
                                })
                        else {
                            out.ok = false
                            out.note = "dest/TRANSITION "
                                + "行缺失，窗无从界定"
                            done(out)
                            return
                        }
                        let win = DiagLog.shared.today
                            .filter {
                                $0.ts > dest.ts
                                    && $0.ts <= trans.ts
                            }
                        let derived = win.filter {
                            $0.text.hasPrefix(
                                "APP home rows derived")
                        }
                        let coverReg = win.filter {
                            $0.text.hasPrefix(
                                "UITEST face image.item "
                                + "register instance=cover:")
                        }
                        out.assertions = [
                            UITestAssertion(
                                name: "window_no_rows_derived",
                                pass: derived.isEmpty,
                                expected: "0 in (dest, "
                                    + "transition]",
                                actual: "\(derived.count)"),
                            UITestAssertion(
                                name: "window_no_cover_register",
                                pass: coverReg.isEmpty,
                                expected: "0 in (dest, "
                                    + "transition]",
                                actual: "\(coverReg.count)"),
                        ]
                        out.ok = derived.isEmpty
                            && coverReg.isEmpty
                        done(out)
                    }
                }
            },
            closeEditorStep(label: "close editor"),
        ]
    }

}
#endif
