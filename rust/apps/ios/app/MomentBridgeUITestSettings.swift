// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 点按矩阵/设置场景与桥工具面 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit


// ── settings_surface_roundtrip（SET 群 + GLB-04）──

enum UITestScenarioSettings {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            enterStructureStep(),
            weatherStep(),
            diagStep(),
            bridgeStep(),
            languageStep(),
            languageLiveRefreshStep(),
            backupGesturesDtStep(),
            exitStep(),
        ]
    }

    /// 进设置（头像同体）+ 分组结构（SET-01）。
    static func enterStructureStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "enter settings + sections") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["tapAvatar"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.view")
                    != nil
                    && ctx.state("settings.view",
                                 "route") == ""
            } done: { ok in
                out.assertions.append(a(
                    "settings_root", ok,
                    "settings.view at root",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                out.assertions.append(a(
                    "sections_present",
                    ctx.state("settings.view",
                              "sections")
                        == "general,extensions,"
                        + "data,permissions,other",
                    "5 sections",
                    ctx.state("settings.view",
                        "sections") ?? "none"))
                out.assertions.append(a(
                    "version_readable",
                    !(ctx.state("settings.view",
                        "version") ?? "").isEmpty,
                    "non-empty",
                    ctx.state("settings.view",
                        "version") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 天气 UI 路径（SET-03/04）：两槽来源读；
    /// 自填腿只在 qweather 无用户自填 key 时
    /// 跑（有则跳过写入段——不毁用户 key）：
    /// setText 假 key → custom → clear → 回
    /// 初始来源。
    static func weatherStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "weather fields roundtrip") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openWeather"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.view",
                          "route") == "weather"
                    && UITestRegistry.shared
                        .entry(
                            id: "settings.weather",
                            instance: "qweather")
                        != nil
            } done: { ok in
                out.assertions.append(a(
                    "weather_page", ok,
                    "route=weather + fields",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                func wstate(
                    _ inst: String, _ key: String
                ) -> String? {
                    UITestRegistry.shared.entry(
                        id: "settings.weather",
                        instance: inst)?
                        .state[key]?()
                }
                let qw0 = wstate(
                    "qweather", "source") ?? ""
                let cy0 = wstate(
                    "caiyun", "source") ?? ""
                out.assertions.append(a(
                    "sources_readable",
                    !qw0.isEmpty && !cy0.isEmpty,
                    "both sources non-empty",
                    "qw=\(qw0) cy=\(cy0)"))
                func closeRoute(
                    _ finish: @escaping () -> Void
                ) {
                    settings.actions[
                        "closeRoute"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "route") == ""
                    } done: { _ in finish() }
                }
                guard qw0 != "custom",
                      let field = UITestRegistry
                        .shared.entry(
                            id: "settings.weather",
                            instance: "qweather")
                else {
                    out.assertions.append(a(
                        "custom_key_leg",
                        true,
                        "skipped: user custom "
                        + "key present",
                        "source=\(qw0)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    closeRoute { done(out) }
                    return
                }
                field.setText?(
                    "uitestdummykey0000000000000000")
                ctx.poll(timeoutMs: 5000) {
                    wstate("qweather",
                           "hasCustom") == "true"
                } done: { ok2 in
                    out.assertions.append(a(
                        "set_custom_via_ui", ok2,
                        "hasCustom=true",
                        wstate("qweather",
                            "hasCustom") ?? "none"))
                    field.actions["clear"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        wstate("qweather",
                               "source") == qw0
                    } done: { ok3 in
                        out.assertions.append(a(
                            "clear_restores_source",
                            ok3,
                            "source=\(qw0)",
                            wstate("qweather",
                                "source")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        closeRoute { done(out) }
                    }
                }
            }
        }
    }

    /// 诊断页（SET-05 UI 腿 + SET-11 状态腿）
    /// 与日志页抽样（SET-12）。扩展融合后
    /// 其他组直达（根 openDiag）；收尾不变
    /// （诊断面 closeRoute + 根 closeRoute
    /// 整栈弹回）。
    static func diagStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "diag autodel + log page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openDiag"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.diag")
                    != nil
            } done: { ok in
                guard ok, let diag = ctx.surface(
                    "settings.diag") else {
                    out.ok = false
                    out.note = "diag page missing"
                    done(out)
                    return
                }
                let before = ctx.state(
                    "settings.diag", "autodel")
                    ?? ""
                out.assertions.append(a(
                    "diag_list_present",
                    (Int(ctx.state(
                        "settings.diag",
                        "todayCount") ?? "") ?? 0)
                        > 0,
                    "todayCount>0",
                    ctx.state("settings.diag",
                        "todayCount") ?? "none"))
                diag.actions["toggleAutodel"]?(
                    before == "true" ? 0 : 1)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.diag",
                              "autodel")
                        == (before == "true"
                            ? "false" : "true")
                } done: { ok2 in
                    out.assertions.append(a(
                        "autodel_flips_via_ui", ok2,
                        "autodel != \(before)",
                        ctx.state("settings.diag",
                            "autodel") ?? "none"))
                    diag.actions["toggleAutodel"]?(
                        before == "true" ? 1 : 0)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.diag",
                                  "autodel")
                            == before
                    } done: { ok3 in
                        out.assertions.append(a(
                            "autodel_restored", ok3,
                            "autodel=\(before)",
                            ctx.state(
                                "settings.diag",
                                "autodel") ?? "none"))
                        // 分类单源在主页：先经主页
                        // 动作切扩展档，摘要与预览
                        // 同认（预览无自持筛选）。
                        diag.actions[
                            "setCategory"]?(2)
                        diag.actions[
                            "openToday"]?(nil)
                        ctx.poll(
                            timeoutMs: 5000) {
                            ctx.state(
                                "settings.diag",
                                "route") == "today"
                                && ctx.surface(
                                    "settings.diaglog")
                                    != nil
                        } done: { ok4 in
                            out.assertions.append(a(
                                "log_page_present",
                                ok4,
                                "route=today + "
                                + "diaglog surface",
                                "route="
                                + (ctx.state(
                                    "settings.diag",
                                    "route")
                                    ?? "none")
                                + " lines="
                                + (ctx.state(
                                    "settings.diaglog",
                                    "lines")
                                    ?? "none")))
                            // 主页分类控制预览与摘要：
                            // 两面同为扩展档，预览行数
                            // 与摘要计数均不超总量。
                            let lines = Int(ctx.state(
                                "settings.diaglog",
                                "lines") ?? "") ?? -1
                            let total = Int(ctx.state(
                                "settings.diaglog",
                                "total") ?? "") ?? -1
                            let summary = Int(ctx.state(
                                "settings.diag",
                                "summaryCount")
                                ?? "") ?? -1
                            let today = Int(ctx.state(
                                "settings.diag",
                                "todayCount")
                                ?? "") ?? -1
                            out.assertions.append(a(
                                "diag_category_ext",
                                ctx.state(
                                    "settings.diag",
                                    "category") == "ext"
                                && ctx.state(
                                    "settings.diaglog",
                                    "category") == "ext"
                                && lines >= 0
                                && lines <= total
                                && summary >= 0
                                && summary <= today,
                                "category=ext both"
                                + " lines<=total"
                                + " summary<=today",
                                "diag="
                                + (ctx.state(
                                    "settings.diag",
                                    "category")
                                    ?? "none")
                                + " log="
                                + (ctx.state(
                                    "settings.diaglog",
                                    "category")
                                    ?? "none")
                                + " lines=\(lines)/"
                                + "\(total) summary="
                                + "\(summary)/\(today)"))
                            diag.actions[
                                "closeRoute"]?(nil)
                            settings.actions[
                                "closeRoute"]?(nil)
                            ctx.poll(
                                timeoutMs: 5000) {
                                ctx.state(
                                    "settings.view",
                                    "route") == ""
                            } done: { _ in
                                out.ok = out
                                    .assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 路由三态读（fix_settings_bridge_
    /// root_witness）：面在席读 route 值；
    /// 面缺席回 surface_absent——与 route
    /// 值域（""/backup/recycle/gestures/
    /// language/advanced/weather/
    /// permissions；P-07 后 diag/bridge 归
    /// 扩展面 BridgeNav 路由、不再经根面）
    /// 不相交的显式令牌。缺席不是路由状态：
    /// 根面条目的 route 闭包恒非空（注册点
    /// 单点），读 nil 只可能是条目缺席；
    /// 旧口径以 ?? "none" 渲染进 route 型
    /// 断言，把仪器缺席伪装成路由读数
    /// （0.9.71 步 5 误报、0.9.74 步 4
    /// route=none 皆此形态）。
    static func routeRead(
        _ ctx: UITestRunContext) -> String {
        guard ctx.surface("settings.view")
            != nil else {
            return "surface_absent"
        }
        return ctx.state("settings.view",
                         "route")
            ?? "surface_absent"
    }

    /// 回根见证（同上）：回根是导航事实，
    /// 须经寿命独立的通道判定，不再单押根
    /// 面条目一条通道——该条目在桥目标呈
    /// 现/退出时段持续缺席已两轮装机实见
    /// （0.9.71 步 5 guard 取不到面、
    /// 0.9.74 步 4 轮询 5s 全灭 + 末读
    /// nil），同跑天气腿覆盖下条目在席读
    /// 数正确，缺席专与桥腿绑定且先于一
    /// 卡式重构存在；导航模型层回根写入
    /// 权威、无回写者（定因全文见报告
    /// fix_settings_bridge_root_witness
    /// .md）。两支各自充分：支一 面在席
    /// 且 route=""（直读、原口径）；支二
    /// 面缺席时旁证合取——桥面已注销（不
    /// 在桥页）且 home dest 仍为 settings
    /// （未被整栈弹回首页）。面在席且
    /// route 非 "" 恒不成立（不放宽）。
    static func rootReached(
        _ ctx: UITestRunContext) -> Bool {
        let r = routeRead(ctx)
        if r == "" { return true }
        guard r == "surface_absent" else {
            return false
        }
        return ctx.surface("settings.bridge")
            == nil
            && ctx.state("home.view", "dest")
                == "settings"
    }

    /// 见证三元组（断言 actual 与失败留痕
    /// 共用）：红时自分类——bridgeSurface
    /// =present 即 app 停在桥页；dest=""
    /// 即设置整栈已被弹回首页；route=
    /// surface_absent 且余两元不指向前
    /// 两者 = 仪器缺席态，待复跑定界。
    static func witnessText(
        _ ctx: UITestRunContext) -> String {
        "route=" + routeRead(ctx)
            + " bridgeSurface="
            + (ctx.surface("settings.bridge")
                != nil ? "present" : "absent")
            + " dest="
            + (ctx.state("home.view", "dest")
                ?? "surface_absent")
    }

}

// ── 桥工具面（uitest 四件）──

enum BridgeUITestTools {

    static func listSurfaces(
        library: Library?) -> [String: Any] {
        if let library {
            UITestFixtureSweep.noteOrphans(
                in: library)
        }
        let seat = EditorSeatRegistry.shared
        var editorInfo: [String: Any] = [
            "seated": seat.currentMemoId != nil,
        ]
        if let id = seat.currentMemoId {
            editorInfo["memoId"] = id
            if let library,
               let ed = seat.currentEditor {
                editorInfo["dirty"] =
                    BridgeEditorSeat.isDiverged(
                        editor: ed, library: library)
            }
        }
        let surfaces = UITestRegistry.shared.all()
            .sorted { $0.id < $1.id }
            .map { e -> [String: Any] in
                [
                    "id": e.id,
                    "kind": e.kind,
                    "instance": e.instance,
                    "hasFrame":
                        e.frameInWindow() != nil,
                    "actions": e.actions.keys
                        .sorted(),
                    "stateKeys": e.state.keys
                        .sorted(),
                ]
            }
        return [
            "surfaces": surfaces,
            "editor": editorInfo,
        ]
    }

    /// uitest_run 受理：数据面前置门与
    /// dataWriteTools 同序同码（库在位、非只
    /// 读、OPS 未禁桥）——分发器的数据写门只辖
    /// dataWriteTools 集合，本工具的门在此补齐
    /// 且先于驱动并发门（B25-9 检查序）。
    static func run(
        _ args: [String: Any], library: Library?
    ) -> Result<[String: Any], BridgeToolError> {
        guard let library else {
            return .failure(.libraryUnavailable)
        }
        if library.isReadOnly {
            return .failure(BridgeToolError(
                code: "read_only_mode",
                message: "library is open "
                    + "read-only; uitest_run is "
                    + "unavailable"))
        }
        if OpsDirectives.cached()
            .isDisabled(OpsStep.bridge) {
            return .failure(BridgeToolError(
                code: "ops_disabled",
                message: "bridge disabled by ops "
                    + "directive in current cache"))
        }
        guard let scenario = args["scenario"]
                as? String, !scenario.isEmpty else {
            return .failure(.invalidParams(
                "scenario required"))
        }
        switch UITestDriver.shared.begin(
            scenario: scenario, library: library) {
        case .success(let runId):
            return .success([
                "runId": runId,
                "scenario": scenario,
                "acceptedAtMs": Library.epochMs(),
            ])
        case .failure(let e):
            return .failure(e)
        }
    }

    static func getResult(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let runId = args["runId"] as? String,
              !runId.isEmpty else {
            return .failure(.invalidParams(
                "runId required"))
        }
        guard let job = UITestDriver.shared
            .job(runId) else {
            return .failure(.invalidParams(
                "unknown runId: \(runId)"))
        }
        return .success(job.payload())
    }

    /// 量测探针（U2 落地，矩阵 §6.1/§6.4）：
    /// id 校验后委托 UITestProbes（六件，几何
    /// 前提账在其头注）；未知 id 仍回
    /// invalid_params 并列出已装 id。
    static func measure(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let probe = args["probe"] as? String,
              !probe.isEmpty else {
            return .failure(.invalidParams(
                "probe required"))
        }
        guard UITestProbes.ids.contains(probe)
        else {
            return .failure(.invalidParams(
                "unknown probe: \(probe); "
                + "registered: "
                + UITestProbes.ids.joined(
                    separator: ",")))
        }
        let sub = args["args"] as? [String: Any]
            ?? [:]
        return UITestProbes.run(probe, args: sub)
    }
}

#endif
