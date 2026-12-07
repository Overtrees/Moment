// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·解析与工具面（自 MomentBridgeScenarios.swift 拆分）──
// BridgeDragTraceParser / BridgeCreateSettleParser / BridgeScenarioTools / BridgeMetricsTools（顶层类型原样移置）。
// 行为等价、只移不改。

import Foundation
import UIKit


// ── DRAG 链归组解析（drag_trace_review 本体）──
// 事件分类与尝试（attempt）切分：press target
// 开新尝试，尝试内收 press state/pickup/
// converge/menu/drop/cancel；完整性 = 有 pickup
// 且有终局（drop 或 cancel），缺环逐项点名。
// press reject/disarmed/norow 是「按压未达目
// 标」的独立结局，不入尝试、只入汇总计数。

enum BridgeDragTraceParser {

    /// DRAG 行收集（景与 metrics_drag_trace 工
    /// 具共用单一来源，矩阵 §5/§4.13）：今日
    /// Diag 中 DRAG 前缀行，按 sinceTs（毫秒，
    /// 含界）与 blockId（行内 id= 匹配）过滤；
    /// limit 不在此钳（回行上限由消费方按各自
    /// 口径取，parse 吃全集保归组完整）。
    static func collect(
        _ params: [String: Any]) -> [DiagEntry] {
        DiagLog.shared.loadIfNeeded()
        var entries = DiagLog.shared.today
            .filter {
                $0.text.hasPrefix("DRAG ")
            }
        if let since = (params["sinceTs"]
            as? NSNumber)?.doubleValue {
            entries = entries.filter {
                $0.ts * 1000 >= since
            }
        }
        if let bid = params["blockId"] as? String {
            entries = entries.filter {
                $0.text.contains("id=\(bid)")
            }
        }
        return entries
    }

    struct Parsed {
        var attempts: [[String: Any]] = []
        var summary: [String: Any] = [:]
        var conclusion: [String: Any] = [:]
    }

    private static func kind(
        of text: String) -> String {
        switch true {
        case text.hasPrefix("DRAG engine attached"):
            return "attached"
        case text.hasPrefix("DRAG press target"):
            return "press_target"
        case text.hasPrefix("DRAG press reject"):
            return "press_reject"
        case text.hasPrefix("DRAG press disarmed"):
            return "press_disarmed"
        case text.hasPrefix("DRAG press norow"):
            return "press_norow"
        case text.hasPrefix("DRAG press state="):
            return "press_state"
        case text.hasPrefix("DRAG pickup"):
            return "pickup"
        case text.hasPrefix("DRAG converge"):
            return "converge"
        case text.hasPrefix("DRAG menu show"):
            return "menu_show"
        case text.hasPrefix("DRAG drop"):
            return "drop"
        case text.hasPrefix("DRAG cancel"):
            return "cancel"
        case text.hasPrefix("DRAG began orphan"):
            return "began_orphan"
        case text.hasPrefix(
            "DRAG anchor attach deferred"):
            return "anchor_deferred"
        default:
            return "other"
        }
    }

    private static func field(
        _ text: String, _ key: String) -> String? {
        guard let r = text.range(of: "\(key)=") else {
            return nil
        }
        let rest = text[r.upperBound...]
        return rest.split(separator: " ").first
            .map(String.init)
    }

    static func parse(
        _ entries: [DiagEntry]) -> Parsed {
        var parsed = Parsed()
        var attempts: [[String: Any]] = []
        var cur: [String: Any]?
        var counts: [String: Int] = [:]
        func flush() {
            if let c = cur { attempts.append(c) }
            cur = nil
        }
        for e in entries {
            let k = kind(of: e.text)
            counts[k, default: 0] += 1
            switch k {
            case "press_target":
                flush()
                cur = [
                    "blockId": field(e.text, "id")
                        ?? "",
                    "startTsMs": Int64(e.ts * 1000),
                    "events": ["press_target"],
                    "pressStates": [] as [String],
                    "hasPickup": false,
                    "terminal": "",
                ]
            case "press_state", "pickup",
                 "converge", "menu_show",
                 "drop", "cancel":
                guard var c = cur else { continue }
                var events = c["events"]
                    as? [String] ?? []
                events.append(k)
                c["events"] = events
                if k == "press_state",
                   let s = field(e.text, "state") {
                    var states = c["pressStates"]
                        as? [String] ?? []
                    states.append(s)
                    c["pressStates"] = states
                }
                if k == "pickup" {
                    c["hasPickup"] = true
                }
                if k == "drop" || k == "cancel" {
                    c["terminal"] = k
                }
                cur = c
            default:
                continue
            }
        }
        flush()
        var incomplete: [[String: Any]] = []
        for i in attempts.indices {
            let hasPickup = attempts[i]["hasPickup"]
                as? Bool ?? false
            let terminal = attempts[i]["terminal"]
                as? String ?? ""
            var missing: [String] = []
            if !hasPickup { missing.append("pickup") }
            if terminal.isEmpty {
                missing.append("drop_or_cancel")
            }
            attempts[i]["missing"] = missing
            attempts[i]["complete"] = missing.isEmpty
            if !missing.isEmpty {
                incomplete.append([
                    "blockId": attempts[i]["blockId"]
                        as? String ?? "",
                    "missing": missing,
                ])
            }
        }
        parsed.attempts = attempts
        parsed.summary = [
            "totalLines": entries.count,
            "attempts": attempts.count,
            "completeAttempts":
                attempts.count - incomplete.count,
            "incompleteAttempts": incomplete.count,
            "pressRejects":
                counts["press_reject"] ?? 0,
            "pressDisarmed":
                counts["press_disarmed"] ?? 0,
            "pressNorow": counts["press_norow"] ?? 0,
            "pickups": counts["pickup"] ?? 0,
            "drops": counts["drop"] ?? 0,
            "cancels": counts["cancel"] ?? 0,
        ]
        let verdict: String
        if entries.isEmpty {
            verdict = "no_drag_records"
        } else if !attempts.isEmpty
                    && incomplete.isEmpty {
            verdict = "chains_complete"
        } else {
            verdict = "chains_incomplete"
        }
        parsed.conclusion = [
            "verdict": verdict,
            "incomplete": incomplete,
        ]
        return parsed
    }

    /// 原始行回传（字节守卫同 diag_tail 口径：
    /// 整包超 maxDiagBytes 从最旧端裁，保最新）。
    static func guardedRawLines(
        _ entries: [DiagEntry], limit: Int
    ) -> [[String: Any]] {
        var tail = Array(entries.suffix(limit))
        func dicts() -> [[String: Any]] {
            tail.map {
                ["ts": Int64($0.ts * 1000),
                 "level": $0.level, "text": $0.text]
                    as [String: Any]
            }
        }
        while tail.count > 1 {
            let payload: [String: Any] = [
                "entries": dicts(),
            ]
            let size = BridgeCanonical
                .data(payload)?.count ?? 0
            if size <= BridgeProto.maxDiagBytes {
                break
            }
            tail.removeFirst()
        }
        return dicts()
    }
}

// ── CREATE settle 解析（metrics_create_settle
// 本体；create_transition 景 M3b 复用同一解析
// 器，单一来源——矩阵 §5 裁定）──
// settle 行形态（EditorModel.logCreateSettle）：
// CREATE settle id=<id> create=<n|na>ms model=
// <n|na>ms dest=<n|na>ms appear=<n|na>ms list
// pass=<趟>x<ms>ms avatar=<n|na>ms bodypass=<n>
// claim=<ok<0|1>/inwindow<0|1>|na> kb=<n|na>ms。

enum BridgeCreateSettleParser {

    static func parseLine(
        _ text: String
    ) -> (memoId: String,
          segments: [String: Any])? {
        guard text.hasPrefix("CREATE settle ")
        else { return nil }
        var memoId = ""
        var segments: [String: Any] = [:]
        func msValue(_ raw: String) -> Any {
            let v = raw.hasSuffix("ms")
                ? String(raw.dropLast(2)) : raw
            if v == "na" { return NSNull() }
            return Int(v) ?? NSNull()
        }
        for token in text.split(separator: " ") {
            let parts = token.split(
                separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key = String(parts[0])
            let raw = String(parts[1])
            switch key {
            case "id":
                memoId = raw
            case "create", "model", "dest",
                 "appear", "avatar", "kb":
                segments[key] = msValue(raw)
            case "listpass":
                let v = raw.hasSuffix("ms")
                    ? String(raw.dropLast(2)) : raw
                let xy = v.split(separator: "x")
                if xy.count == 2 {
                    segments["listpassPasses"] =
                        Int(xy[0]) ?? NSNull()
                    segments["listpassMs"] =
                        Int(xy[1]) ?? NSNull()
                }
            case "bodypass":
                segments["bodypass"] =
                    Int(raw) ?? NSNull()
            case "claim":
                segments["claim"] = raw == "na"
                    ? NSNull() : raw
            default:
                continue
            }
        }
        guard !memoId.isEmpty else { return nil }
        return (memoId, segments)
    }

}

// ── TRANSITION 解析（metrics_open_settle 本
// 体；home_scroll_perf 景开篇步复用同一解析器
// 取 firstblock 段，单一来源）──
// 行形态（EditorTransitionHost.logTransition）：
// TRANSITION id=<id> kind=<kind> build=<n|na>ms
// anim=<n|na>ms firstblock=<n|na>ms claim=
// <n|na>ms kb=<n|na>ms（各段相对 push 起点）。
// firstblock = 首块可见段（量测口径统一批）：
// 与 Web 开篇「点击→首块出现」同口径的原生面；
// 旧行（本批前）无此段，解析出 null 如实。

enum BridgeTransitionParser {

    static func parseLine(
        _ text: String
    ) -> (memoId: String, kind: String,
          segments: [String: Any])? {
        guard text.hasPrefix("TRANSITION id=")
        else { return nil }
        var memoId = ""
        var kind = ""
        var segments: [String: Any] = [:]
        func msValue(_ raw: String) -> Any {
            let v = raw.hasSuffix("ms")
                ? String(raw.dropLast(2)) : raw
            if v == "na" { return NSNull() }
            return Int(v) ?? NSNull()
        }
        for token in text.split(separator: " ") {
            let parts = token.split(
                separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key = String(parts[0])
            let raw = String(parts[1])
            switch key {
            case "id":
                memoId = raw
            case "kind":
                kind = raw
            case "build", "anim", "firstblock",
                 "claim", "kb":
                segments[key] = msValue(raw)
            default:
                continue
            }
        }
        guard !memoId.isEmpty else { return nil }
        return (memoId, kind, segments)
    }
}

// ── INPUTLAT 解析（metrics_input_latency 本
// 体）──
// 行形态（InputLatencyMeter.flush）：
// INPUTLAT id=<id> n=<k> avg=<x.x>ms p95=
// <x.x>ms max=<x.x>ms（一行 = 一聚合窗：变更
// 落模型→首个呈现帧的延迟样本窗）。

enum BridgeInputLatParser {

    static func parseLine(
        _ text: String
    ) -> (memoId: String,
          stats: [String: Any])? {
        guard text.hasPrefix("INPUTLAT id=")
        else { return nil }
        var memoId = ""
        var stats: [String: Any] = [:]
        func msValue(_ raw: String) -> Any {
            let v = raw.hasSuffix("ms")
                ? String(raw.dropLast(2)) : raw
            return Double(v) ?? NSNull()
        }
        for token in text.split(separator: " ") {
            let parts = token.split(
                separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key = String(parts[0])
            let raw = String(parts[1])
            switch key {
            case "id":
                memoId = raw
            case "n":
                stats["n"] = Int(raw) ?? NSNull()
            case "avg", "p95", "max":
                stats[key] = msValue(raw)
            default:
                continue
            }
        }
        guard !memoId.isEmpty,
              stats["n"] is Int else { return nil }
        return (memoId, stats)
    }
}

// ── 场景工具面（分发器 case 背后）──

enum BridgeScenarioTools {

    static func list(
        library: Library?,
        coordinator: BridgeCoordinator
    ) -> [String: Any] {
        let scenarios = BridgeScenarioRegistry.all
            .map { desc -> [String: Any] in
                var d = desc.dict
                d["availability"] =
                    BridgeScenarioRegistry
                        .availability(
                            desc, library: library,
                            coordinator: coordinator)
                return d
            }
        return [
            "scenarios": scenarios,
            "activeRunId": BridgeScenarioEngine
                .shared.activeRunId ?? NSNull(),
            "runBusy": BridgeScenarioEngine.shared
                .anyRunBusy,
            "journalRuns": BridgeScenarioJournal
                .load().count,
        ]
    }

    /// 受理（分发器已按描述符验足 scope、校验参
    /// 数面并过数据写前置门）：引擎占互斥开跑，
    /// 立即回 runId（异步作业信封，方案 §3.3）。
    static func run(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let sid = args["scenario"] as? String,
              let desc = BridgeScenarioRegistry
                .descriptor(sid) else {
            return .failure(.invalidParams(
                "unknown scenario"))
        }
        // 前置未落的景（wiring_missing）在清单
        // 现形、受理即拒——绝不进引擎空跑出假
        // 成功（步表恒为空只是第二道防线）。
        if desc.wiringMissing {
            return .failure(BridgeToolError(
                code: "wiring_missing",
                message: "scenario \(sid) is "
                    + "registered but its prerequisite"
                    + " tooling is not implemented "
                    + "yet"))
        }
        // 快照恢复景武装门（方案 §8 风险 3）：
        // 未显式 armRestore: true 的 run 受理即
        // 拒——与整场两段、事前用户指令三重叠
        // 加，防全库恢复演练被顺手触发。
        if BridgeScenarioRegistry.armGatedIds
            .contains(sid) {
            let params = args["params"]
                as? [String: Any] ?? [:]
            if (params["armRestore"] as? Bool)
                != true {
                return .failure(BridgeToolError(
                    code: "arm_required",
                    message: "scenario \(sid) "
                        + "requires params.armRestore"
                        + " = true (explicit arming "
                        + "for a full-library restore "
                        + "drill)"))
            }
        }
        switch BridgeScenarioEngine.shared.begin(
            descriptor: desc, args: args,
            library: library) {
        case .success(let runId):
            return .success([
                "runId": runId,
                "scenario": sid,
                "acceptedAtMs": Library.epochMs(),
            ])
        case .failure(let e):
            return .failure(e)
        }
    }

    /// 证据包只读 journal 组装（进程重启后仍可
    /// 回读）：只含 id/哈希/计数/Diag 行/量测，
    /// 不含正文（方案 §5.3）。
    static func getResult(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let runId = args["runId"] as? String,
              !runId.isEmpty else {
            return .failure(.invalidParams(
                "runId required"))
        }
        guard let run = BridgeScenarioJournal
            .run(runId) else {
            return .failure(.invalidParams(
                "unknown runId: \(runId)"))
        }
        let evidence = BridgeJSON.parseObject(
            run.evidenceJSON) ?? [:]
        var steps: [[String: Any]] = []
        if let data = run.stepsJSON
            .data(using: .utf8),
           let arr = try? JSONSerialization
            .jsonObject(with: data)
            as? [[String: Any]] {
            steps = arr
        }
        let desc = BridgeScenarioRegistry
            .descriptor(run.scenarioId)
        var payload: [String: Any] = [
            "runId": run.runId,
            "scenario": run.scenarioId,
            "status": run.status,
            "code": run.code,
            "paramsHash": run.paramsHash,
            "createdAtMs": run.createdAtMs,
            "updatedAtMs": run.updatedAtMs,
            "fixture": [
                "ids": run.fixtureIds,
                "preLibraryHash":
                    run.preLibraryHash,
                "postLibraryHash":
                    run.postLibraryHash,
            ] as [String: Any],
            "steps": steps,
            "measurements":
                evidence["measurements"]
                    as? [String: Any] ?? [:],
            "detail": evidence["detail"]
                as? [String: Any] ?? [:],
            "conclusion": evidence["conclusion"]
                as? [String: Any] ?? [:],
            "grades": desc?.grades ?? [:],
        ]
        if BridgeScenarioEngine.shared.activeRunId
            == run.runId {
            payload["live"] = true
        }
        return .success(payload)
    }
}

// ── 量测工具面：CREATE settle 解析 + DRAG
// 轨迹归组 ──
// 纯 Diag 读（read 级）：settle 回最近行的逐段
// 解析 + 原始行，供新建过渡基线对照；drag
// trace 回 DRAG 行的归组解析（尝试链完整性 +
// 汇总 + 结论）+ 原始行，与 drag_trace_review
// 景共用 BridgeDragTraceParser 单一收集/解析
// （矩阵 §5 切换点，U3 出货）。两工具都只出数
// 与解析结论，阈值判读在助手侧/场景侧。

enum BridgeMetricsTools {

    static func createSettle(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        DiagLog.shared.loadIfNeeded()
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 20))
        var matched: [(entry: DiagEntry,
                       memoId: String,
                       segments: [String: Any])] = []
        for e in DiagLog.shared.today
        where e.text.hasPrefix("CREATE settle ") {
            guard let parsed = BridgeCreateSettleParser
                .parseLine(e.text) else {
                continue
            }
            if let want = args["memoId"] as? String,
               !want.isEmpty, parsed.memoId != want {
                continue
            }
            if let since = (args["sinceTs"]
                as? NSNumber)?.doubleValue,
               e.ts * 1000 < since {
                continue
            }
            matched.append((e, parsed.memoId,
                            parsed.segments))
        }
        let page = Array(matched.suffix(limit))
        return .success([
            "entries": page.map { m in
                [
                    "ts": Int64(m.entry.ts * 1000),
                    "memoId": m.memoId,
                    "segments": m.segments,
                    "raw": m.entry.text,
                ] as [String: Any]
            },
            "returned": page.count,
            "totalMatched": matched.count,
        ])
    }

    /// metrics_drag_trace（U3 出货，清单第 36
    /// 件）：入参与 drag_trace_review 景同名同
    /// 义（sinceTs 毫秒/blockId/limit），收集与
    /// 解析走 BridgeDragTraceParser.collect/
    /// parse 单一来源——景判链路完整性断言、本
    /// 工具回全量解析供真机轨迹复核（EDT-29）。
    static func dragTrace(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        let entries = BridgeDragTraceParser
            .collect(args)
        let limit = min(500, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 200))
        let parsed = BridgeDragTraceParser
            .parse(entries)
        return .success([
            "summary": parsed.summary,
            "conclusion": parsed.conclusion,
            "attempts": parsed.attempts,
            "rawLines": BridgeDragTraceParser
                .guardedRawLines(
                    entries, limit: limit),
            "totalLines": entries.count,
        ])
    }

    /// metrics_open_settle（量测口径统一批）：
    /// 解析 Diag 中 TRANSITION 行（开篇/关联打
    /// 开的转场分段 build/anim/firstblock/
    /// claim/kb，相对 push 起点），回逐段数值与
    /// 原始行。firstblock 段 = 首块可见，与 Web
    /// 开篇「首块出现」同口径判读面（§七.3 开篇
    /// 改判的落点）；只出数不出结论。
    static func openSettle(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        DiagLog.shared.loadIfNeeded()
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 20))
        var matched: [(entry: DiagEntry,
                       memoId: String, kind: String,
                       segments: [String: Any])] = []
        for e in DiagLog.shared.today
        where e.text.hasPrefix("TRANSITION id=") {
            guard let parsed = BridgeTransitionParser
                .parseLine(e.text) else {
                continue
            }
            if let want = args["memoId"] as? String,
               !want.isEmpty, parsed.memoId != want {
                continue
            }
            if let k = args["kind"] as? String,
               !k.isEmpty, parsed.kind != k {
                continue
            }
            if let since = (args["sinceTs"]
                as? NSNumber)?.doubleValue,
               e.ts * 1000 < since {
                continue
            }
            matched.append((e, parsed.memoId,
                            parsed.kind,
                            parsed.segments))
        }
        let page = Array(matched.suffix(limit))
        return .success([
            "entries": page.map { m in
                [
                    "ts": Int64(m.entry.ts * 1000),
                    "memoId": m.memoId,
                    "kind": m.kind,
                    "segments": m.segments,
                    "raw": m.entry.text,
                ] as [String: Any]
            },
            "returned": page.count,
            "totalMatched": matched.count,
        ])
    }

    /// metrics_input_latency（量测口径统一批）：
    /// 解析 Diag 中 INPUTLAT 行（输入延迟聚合
    /// 窗：变更落模型→首个呈现帧），回逐窗数值
    /// 与原始行 + 跨窗汇总（总样本/加权均值/最
    /// 大值；p95 跨窗不可重构，只随逐窗出）。
    /// 量测法不依赖正文回传（见 MomentInput-
    /// Latency.swift 文件头）；只出数不出结论。
    static func inputLatency(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        DiagLog.shared.loadIfNeeded()
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 20))
        var matched: [(entry: DiagEntry,
                       memoId: String,
                       stats: [String: Any])] = []
        for e in DiagLog.shared.today
        where e.text.hasPrefix("INPUTLAT id=") {
            guard let parsed = BridgeInputLatParser
                .parseLine(e.text) else {
                continue
            }
            if let want = args["memoId"] as? String,
               !want.isEmpty, parsed.memoId != want {
                continue
            }
            if let since = (args["sinceTs"]
                as? NSNumber)?.doubleValue,
               e.ts * 1000 < since {
                continue
            }
            matched.append((e, parsed.memoId,
                            parsed.stats))
        }
        var totalN = 0
        var weightedSum = 0.0
        var overallMax = 0.0
        for m in matched {
            let n = (m.stats["n"] as? Int) ?? 0
            let avg = (m.stats["avg"] as? Double) ?? 0
            let mx = (m.stats["max"] as? Double) ?? 0
            totalN += n
            weightedSum += avg * Double(n)
            overallMax = max(overallMax, mx)
        }
        let page = Array(matched.suffix(limit))
        return .success([
            "entries": page.map { m in
                [
                    "ts": Int64(m.entry.ts * 1000),
                    "memoId": m.memoId,
                    "stats": m.stats,
                    "raw": m.entry.text,
                ] as [String: Any]
            },
            "returned": page.count,
            "totalMatched": matched.count,
            "aggregate": [
                "totalSamples": totalN,
                "weightedAvgMs": totalN > 0
                    ? weightedSum / Double(totalN)
                    : NSNull(),
                "maxMs": totalN > 0
                    ? overallMax : NSNull(),
            ] as [String: Any],
        ])
    }
}
#endif
