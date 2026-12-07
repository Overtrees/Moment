// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·只读与语言景族（自 MomentBridgeScenarios.swift 拆分）──
// drag_trace_review / weather 两景 / language_roundtrip / create_transition 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── drag_trace_review（read，无夹具）──
    // 引擎内直读 DRAG 行归组判链路完整性；收集
    // 与归组解析与 metrics_drag_trace 工具共用
    // BridgeDragTraceParser.collect/parse 单一
    // 来源（矩阵 §5 禁双轨，U3 出货时切换点已
    // 兑现——景与工具同入参同解析，见 §4.13）。

    static func dragTraceReviewSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "measureInternal",
                label: "collect + group DRAG lines"
            ) { ctx, done in
                let entries = BridgeDragTraceParser
                    .collect(ctx.params)
                let limit = min(500, max(1,
                    (ctx.params["limit"] as? NSNumber)?
                        .intValue ?? 200))
                let parsed = BridgeDragTraceParser
                    .parse(entries)
                ctx.measurements["drag"] =
                    parsed.summary
                ctx.detail["attempts"] =
                    parsed.attempts
                ctx.detail["rawLines"] =
                    BridgeDragTraceParser
                        .guardedRawLines(
                            entries, limit: limit)
                ctx.conclusion = parsed.conclusion
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "drag_lines_present",
                        pass: !entries.isEmpty,
                        expected: ">0",
                        actual: "\(entries.count)"),
                ]
                if entries.isEmpty {
                    out.note = "窗口内无拖拽记录"
                        + "（空结论，不判失败）"
                }
                done(out)
            },
        ]
    }

    // ── weather_settings_flow（read，无夹具）──
    // 前读 key 状态 → 既有刷新路径触发一次 →
    // 后读对比。刷新成败受外部额度/网络支配，
    // 与状态回读链分开判（方案 §2.1）：provider
    // 失败如实回签名，不把整场判红。

    static func weatherSettingsFlowSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read weather key states "
                    + "(before)") { ctx, done in
                let w = weatherDict()
                ctx.scratch["weatherBefore"] = w
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "weather_keys_present",
                        pass: w["qweather"] != nil
                            && w["caiyun"] != nil,
                        expected: "qweather+caiyun",
                        actual: "\(w.keys.sorted())"),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "trigger refresh + observe "
                    + "terminal WEATHER event"
            ) { ctx, done in
                ctx.stepStart = Date()
                // 缓存命中路在 refreshIfNeeded 内
                // 同步落 now；抓调用前后的 now 在
                // 位与否判路径（fetch 路有 1.5s
                // 延迟 + 网络往返，now 不会同步出）。
                let hadNow = WeatherService.shared
                    .now != nil
                WeatherService.shared
                    .refreshIfNeeded()
                let cachePath = !hadNow
                    && WeatherService.shared.now != nil
                if cachePath {
                    ctx.measurements["weather"] = [
                        "refreshPath": "cache",
                        "refreshOutcome": "cache_hit",
                    ]
                    done(BridgeScenarioStepOutcome())
                    return
                }
                var terminal: String?
                ctx.poll(timeoutMs: 30_000) {
                    for e in ctx.windowEntries()
                    where e.text.hasPrefix("WEATHER ")
                    {
                        if e.text.hasPrefix(
                            "WEATHER fetched") {
                            terminal = e.text.contains(
                                "provider=qweather")
                                ? "fetched_qweather"
                                : "fetched_caiyun"
                        } else if e.text.hasPrefix(
                            "WEATHER provider=fail") {
                            terminal = "provider_fail"
                        } else if e.text.hasPrefix(
                            "WEATHER no api key") {
                            terminal = "no_api_key"
                        } else if e.text.hasPrefix(
                            "WEATHER locate failed") {
                            terminal = "locate_failed"
                        }
                        if terminal != nil {
                            return true
                        }
                    }
                    return false
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let lines = ctx.windowEntries()
                        .filter {
                            $0.text.hasPrefix(
                                "WEATHER ")
                        }
                        .map { $0.line }
                    ctx.measurements["weather"] = [
                        "refreshPath": "fetch",
                        "refreshOutcome":
                            terminal ?? "unobserved",
                        "weatherLines": lines,
                    ]
                    if !ok {
                        out.ok = false
                        out.note = "30s 内无终局 "
                            + "WEATHER 事件（刷新链"
                            + "未落定）"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read weather key states "
                    + "(after) + assert unchanged"
            ) { ctx, done in
                let after = weatherDict()
                let before = ctx.scratch[
                    "weatherBefore"]
                    as? [String: Any] ?? [:]
                let same = setHash(before)
                    == setHash(after)
                ctx.detail["weatherBefore"] = before
                ctx.detail["weatherAfter"] = after
                let m = ctx.measurements["weather"]
                    as? [String: Any] ?? [:]
                ctx.conclusion = [
                    "stateChain": "proven",
                    "refreshOutcome":
                        m["refreshOutcome"]
                        as? String ?? "unobserved",
                    "keyStatesUnchanged": same,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "key_states_unchanged",
                        pass: same,
                        expected: "before == after",
                        actual: same ? "equal"
                            : "diverged"),
                ]
                done(out)
            },
        ]
    }

    // ── weather_lang_roundtrip（read+write，
    // 无夹具）──
    // 位置名语言活验（fix_native_weather_lang_
    // coverage）：写前快照 → 内部同路切目标语
    // 言 → 触发天气刷新 → 以 WEATHER fetched
    // 记行的 lang= 字段断言本趟取数实际所用的
    // 提供方语言与映射表一致（和风成功时另读
    // WeatherService.now 城市名验脚本形态：
    // en 纯拉丁、ko 含谚文；ja 与 zh-TW 的脚
    // 本与中文不可逐名分，形态只记不判、证据
    // 落在 lang 映射本身）→ 切回原偏好 → 再触
    // 发一次刷新落定（首页不留目标语言的天气
    // 串）。provider 失败与状态回读分开判（与
    // weather_settings_flow 同口径）：终局失
    // 败单列 outcome、不把整场判红；切回失败
    // 红标 language_left_changed（与 language_
    // roundtrip 同口径）。

    /// 场景自持的提供方语言期望表（与
    /// WeatherService.qweatherLang 同值，独立
    /// 写在此处作活验判据；表值恒等另由
    /// verify [204] 静态锁对双端源码守恒）。
    private static func expectedQWeatherLang(
        _ appCode: String) -> String {
        switch appCode {
        case "zh-TW": return "zh-hant"
        case "en-US": return "en"
        case "ja-JP": return "ja"
        case "ko-KR": return "ko"
        default: return "zh"
        }
    }

    private static func cityScalars(
        _ s: String, in ranges: [ClosedRange<UInt32>]
    ) -> Bool {
        s.unicodeScalars.contains { sc in
            ranges.contains { $0.contains(sc.value) }
        }
    }

    /// CJK 表意（扩 A + 正字）/假名/谚文任一
    /// 在位（en 形态判据：全不在位 = 拉丁形）。
    private static func cityHasCjkKanaHangul(
        _ s: String) -> Bool {
        cityScalars(s, in: [0x3400...0x4DBF,
                            0x4E00...0x9FFF,
                            0x3040...0x30FF,
                            0xAC00...0xD7A3])
    }

    private static func cityHasHangul(
        _ s: String) -> Bool {
        cityScalars(s, in: [0xAC00...0xD7A3])
    }

    private static func cityHasKana(
        _ s: String) -> Bool {
        cityScalars(s, in: [0x3040...0x30FF])
    }

    /// 终局 WEATHER 事件全窗扫描（步窗口
    /// 内）：fetched 须带期望 lang 才算本腿证
    /// 据——语言世代守卫下跨界旧趟不打点，窗
    /// 口内 fetched 行应恒为本语言趟，按 lang
    /// 值复核仍设防御（不符只记 staleSeen、
    /// 不作终局）；fail 族终局取窗口内首个。
    /// fetched 与 fail 分开回，判终局的宽限
    /// 逻辑在步内（fail 可能是在飞旧趟的迟到
    /// 终局、本腿刷新经 refreshPending 续跑
    /// 尚未落定，fetched 证据到达即优先）。
    private static func weatherWindowScan(
        _ ctx: BridgeScenarioContext,
        expectedLang: String
    ) -> (fetched: (String, String)?,
          fail: (String, String)?,
          staleSeen: Bool) {
        var fetched: (String, String)?
        var fail: (String, String)?
        var stale = false
        for e in ctx.windowEntries()
        where e.text.hasPrefix("WEATHER ") {
            if e.text.hasPrefix("WEATHER fetched") {
                if e.text.contains(
                    " lang=\(expectedLang)") {
                    if fetched == nil {
                        fetched = (e.text.contains(
                            "provider=qweather")
                            ? "fetched_qweather"
                            : "fetched_caiyun",
                            e.text)
                    }
                } else {
                    stale = true
                }
            } else if fail == nil {
                if e.text.hasPrefix(
                    "WEATHER provider=fail") {
                    fail = ("provider_fail", e.text)
                } else if e.text.hasPrefix(
                    "WEATHER no api key") {
                    fail = ("no_api_key", e.text)
                } else if e.text.hasPrefix(
                    "WEATHER locate failed") {
                    fail = ("locate_failed", e.text)
                }
            }
        }
        return (fetched, fail, stale)
    }

    static func weatherLangRoundtripSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read current language + "
                    + "target") { ctx, done in
                let lang = BridgeSettingsTools
                    .settingsGet(
                        coordinator:
                            BridgeCoordinator.shared
                    )["language"]
                    as? [String: Any] ?? [:]
                let origResolved = lang["resolved"]
                    as? String
                    ?? LangStore.shared.code
                ctx.scratch["origPreference"] =
                    lang["preference"] as? String
                        ?? "system"
                ctx.scratch["origResolved"] =
                    origResolved
                let target = ctx.params["code"]
                    as? String
                    ?? (origResolved == "en-US"
                        ? "zh-CN" : "en-US")
                ctx.scratch["target"] = target
                ctx.scratch["expectedLang"] =
                    expectedQWeatherLang(target)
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
                            "scenario:weather_lang_"
                            + "roundtrip",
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
                    as? String ?? "en-US"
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
                kind: "invokeService",
                label: "refresh weather under target "
                    + "+ assert lang evidence"
            ) { ctx, done in
                ctx.stepStart = Date()
                let hopStart = Date()
                let target = ctx.scratch["target"]
                    as? String ?? ""
                let expected = ctx.scratch[
                    "expectedLang"] as? String ?? ""
                WeatherService.shared
                    .refreshIfNeeded()
                var fetched: (String, String)?
                var failTerm: (String, String)?
                var failSeenAt: Date?
                ctx.poll(timeoutMs: 60_000) {
                    let scan = weatherWindowScan(
                        ctx, expectedLang: expected)
                    if let f = scan.fetched {
                        fetched = f
                        if f.0 == "fetched_caiyun" {
                            return true
                        }
                        // fetched 记行与 now 置
                        // 值分属两个主线程块：等
                        // 本趟 now 落定再读城市
                        // 名（qweather 腿）。
                        let ts = WeatherService
                            .shared.nowTs ?? 0
                        return ts >= hopStart
                            .timeIntervalSince1970
                    }
                    if let fl = scan.fail {
                        // fail 终局宽限 20s 再
                        // 认：在飞旧趟的迟到终局
                        // 不冒充本腿结果——本腿
                        // 刷新经 refreshPending
                        // 续跑落定的 fetched 证
                        // 据在宽限内到达即优先。
                        if failTerm == nil {
                            failTerm = fl
                            failSeenAt = Date()
                        }
                        return Date()
                            .timeIntervalSince(
                                failSeenAt ?? Date())
                            >= 20
                    }
                    return false
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let term = fetched ?? failTerm
                    let outcome = term?.0
                        ?? "unobserved"
                    ctx.scratch["wlOutcome"] = outcome
                    ctx.measurements["weatherLang"] = [
                        "target": target,
                        "expectedLang": expected,
                        "outcome": outcome,
                        "fetchedLine": term?.1 ?? "",
                    ]
                    if outcome == "unobserved" {
                        out.ok = false
                        out.note = "60s 内无终局 "
                            + "WEATHER 事件（刷新链"
                            + "未落定）"
                        done(out)
                        return
                    }
                    if outcome == "fetched_qweather" {
                        let line = term?.1 ?? ""
                        out.assertions.append(
                            UITestAssertion(
                                name: "fetched_lang_"
                                    + "matches",
                                pass: line.contains(
                                    " lang=\(expected)"),
                                expected: "lang="
                                    + expected,
                                actual: line))
                        let city = WeatherService
                            .shared.now?.city ?? ""
                        ctx.scratch["wlCity"] = city
                        switch target {
                        case "en-US":
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_form_"
                                        + "latin",
                                    pass: !city.isEmpty
                                        && !cityHasCjkKanaHangul(
                                            city),
                                    expected: "latin "
                                        + "script city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = "latin"
                        case "ko-KR":
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_form_"
                                        + "hangul",
                                    pass: cityHasHangul(
                                        city),
                                    expected: "hangul "
                                        + "city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = "hangul"
                        default:
                            // ja（汉字共用）与
                            // zh-TW（繁简逐名不
                            // 可分）：形态只记不
                            // 判，证据在 lang 映
                            // 射断言本身。
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_present",
                                    pass: !city.isEmpty,
                                    expected: "non-empty"
                                        + " city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = cityHasKana(city)
                                    ? "kana_seen"
                                    : "mapping_only"
                        }
                    } else if outcome
                                == "fetched_caiyun" {
                        let line = term?.1 ?? ""
                        out.assertions.append(
                            UITestAssertion(
                                name: "fetched_lang_"
                                    + "matches",
                                pass: line.contains(
                                    " lang=\(expected)"),
                                expected: "lang="
                                    + expected,
                                actual: line))
                        // 彩云城市名 = IP 城市原
                        // 文（双端同口径），脚本
                        // 形态非提供方语言产物、
                        // 不判。
                        ctx.scratch["wlCityForm"]
                            = "n/a_caiyun"
                    }
                    // provider_fail / no_api_key /
                    // locate_failed：终局失败单列
                    // outcome（measurements 与结
                    // 论），不断言、不判红（与
                    // weather_settings_flow 同
                    // 口径）。
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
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
                        "note": "切回原码失败："
                            + e.code,
                    ]
                    out.ok = false
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "refresh after restore + "
                    + "conclude") { ctx, done in
                ctx.stepStart = Date()
                let origResolved = ctx.scratch[
                    "origResolved"] as? String ?? ""
                let expectedBack =
                    expectedQWeatherLang(origResolved)
                WeatherService.shared
                    .refreshIfNeeded()
                var term: (String, String)?
                ctx.poll(timeoutMs: 30_000) {
                    let scan = weatherWindowScan(
                        ctx, expectedLang: expectedBack)
                    if let f = scan.fetched {
                        term = f
                        return true
                    }
                    if let fl = scan.fail {
                        term = fl
                        return true
                    }
                    return false
                } done: { ok in
                    // 卫生腿：刷新链在飞未落定只
                    // 记不判（语言偏好已于上步复
                    // 原、缓存语言守卫兜底，迟到
                    // 的本语言趟会自行落定）。
                    let restoreOutcome = ok
                        ? (term?.0 ?? "unobserved")
                        : "unobserved"
                    let hopOutcome = ctx.scratch[
                        "wlOutcome"] as? String
                        ?? "unobserved"
                    ctx.conclusion = [
                        "langChain":
                            hopOutcome
                                == "fetched_qweather"
                                ? "proven"
                                : "unavailable_"
                                    + hopOutcome,
                        "refreshOutcome": hopOutcome,
                        "targetCode": ctx.scratch[
                            "target"] as? String ?? "",
                        "targetLang": ctx.scratch[
                            "expectedLang"]
                            as? String ?? "",
                        "cityForm": ctx.scratch[
                            "wlCityForm"] as? String
                            ?? "n/a",
                        "restoreRefresh":
                            restoreOutcome,
                    ]
                    done(BridgeScenarioStepOutcome())
                }
            },
        ]
    }

}
#endif
