// ── MCP 桥场景库·性能量测景（自 MomentBridgeScenarios.swift 拆分）──
// home_scroll_perf 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── 首页滚动性能量测景（fix_home_scroll_
    // perf）──
    // 步序与口径见注册表 summary。量测分级：
    // 帧指标 = 程序化驱动口径 proven（输入面与
    // 真手指不同、帧构成同路）；冷启 = parse 段
    // 实测 + LAUNCH 行（种子档真冷启须夹具驻留
    // 重启、本景收尾清理与之互斥，列报告协议）。

    private static func perfCount(
        _ ctx: BridgeScenarioContext) -> Int {
        let n = (ctx.params["count"]
            as? NSNumber)?.intValue ?? 0
        return min(max(n, 0), 1500)
    }

    static func homeScrollPerfSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "snapshot (seed tiers) + "
                    + "baseline") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let count = perfCount(ctx)
                ctx.measurements["tierCount"] =
                    count
                ctx.measurements["baseCount"] =
                    ctx.library.memos.count
                ctx.scratch["baseCount"] =
                    ctx.library.memos.count
                ctx.measurements[
                    "footprintStartMB"] =
                    HomePerfMemory.footprintMB()
                // 当次启动的真冷启行（LAUNCH
                // 前缀，全日环回读、非本景窗口）。
                ctx.measurements["launchLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix("LAUNCH")
                        }
                        .map { $0.text }
                guard count > 0 else {
                    out.note = "count=0: current "
                        + "library only"
                    done(out)
                    return
                }
                switch BridgeWriteSupport.shared
                    .ensureSnapshot(
                        library: ctx.library,
                        args: ["idempotencyKey":
                            "scenario:\(ctx.runId)"],
                        reason:
                            "scenario:home_scroll_perf",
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
                kind: "invokeService",
                label: "seed perf fixtures"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let count = perfCount(ctx)
                // 落定锚（fix_carryover_
                // adjudicate）：步 3 的 rows sync
                // 落定等待自本锚（播种动作起点 =
                // 本步起始）起读、不以步 3 自身的
                // 墙钟步窗为界——对账行是「呈现行
                // 集变化时才发」的事件行，播种的
                // 对账冲刷落点（步间跳/本步窗内）
                // 不定，锚在动作点两种落点都读得
                // 到（与 RA190 动作锚同式）。
                ctx.scratch["seedWindowStart"] =
                    ctx.stepStart
                        .timeIntervalSince1970
                guard count > 0 else {
                    out.note = "skipped (count=0)"
                    done(out)
                    return
                }
                let t0 = CFAbsoluteTimeGetCurrent()
                let seed = perfSeed(ctx, count: count)
                let ms = (CFAbsoluteTimeGetCurrent()
                    - t0) * 1000
                ctx.measurements["seedMs"] = ms
                ctx.measurements["seededCount"] =
                    ctx.fixtureIds.count
                // 瞬态口径（fix_scenario_
                // adjudicate）：此读紧贴快照组装 +
                // 种子渲染/编码 + 首页首轮重渲的
                // 峰值窗，phys_footprint 峰后不即
                // 释（0.9.89 真机 712.7 vs 基线
                // 79.1）——只作瞬态账，驻留判读以
                // 下一步落定后的 footprintAfter-
                // SettleMB 为准。
                ctx.measurements[
                    "footprintAfterSeedMB"] =
                    HomePerfMemory.footprintMB()
                out.ok = seed.ok
                out.note = seed.note
                out.assertions = [
                    UITestAssertion(
                        name: "seeded_all",
                        pass: ctx.fixtureIds.count
                            == count,
                        expected: "\(count)",
                        actual:
                            "\(ctx.fixtureIds.count)"),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "full parse measure + "
                    + "first-frame settle"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                // 全量解析段实测：以镜像 raw 重
                // 组 FFI 同形 JSON → Library.
                // parse 计时（构成与 reload 的
                // 解析段逐字同路；FFI 读段以
                // LAUNCH reload 行另账）。
                let raws = BridgeReadTools
                    .allMemos(ctx.library)
                    .map { $0.raw }
                let wrap: [String: Any] =
                    ["memos": raws]
                let json = BridgeJSON.stringify(
                    wrap) ?? ""
                let t0 = CFAbsoluteTimeGetCurrent()
                let parsed = Library.parse(json)
                let parseMs =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements["parseMs"] =
                    parseMs
                ctx.measurements["parseCount"] =
                    parsed.items.count
                ctx.measurements["libraryBytes"] =
                    json.utf8.count
                // 首帧落定代理：等播种动作的呈现
                // 对账行（rows sync）落定。等待口
                // 径改判（fix_carryover_
                // adjudicate）：对账行只在呈现行
                // 集变化时发出、本步自身不产生变
                // 化——旧形以本步墙钟窗为界等待，
                // 靠的是步 2 同步播种阻塞主线程后
                // 对账积压溢入本步窗口（0.9.89 实
                // 测 settle 103ms 即此积压）；SD
                // 两层增量把组装压到毫秒级后积压
                // 排空不再可靠，且 count=0 空转时
                // 无任何变化、旧形必假红（0.9.92
                // run 37ce7d94 实红：步 1/2 ms=0
                // 空转、无快照行、步窗内零对账
                // 行）。改锚在播种动作起点（步 2
                // 记 seedWindowStart）：自锚起的
                // 首行对账行即落定证据；count=0
                // 无播种动作、本格明示豁免（与步
                // 4 行程退化豁免同式），不空等。
                // firstFrameSettleMs 锚同步改为播
                // 种起点——量的是播种→对账落定全
                // 程，与旧口径意图一致、锚点前移
                // 至动作点。
                let count = perfCount(ctx)
                let seedAnchor = ctx.scratch[
                    "seedWindowStart"] as? Double
                let settleExempt = count == 0
                func syncLine() -> DiagEntry? {
                    guard let seedAnchor else {
                        return nil
                    }
                    return DiagLog.shared.today
                        .first(where: {
                            $0.ts >= seedAnchor
                                && $0.text.hasPrefix(
                                    "APP home rows sync")
                        })
                }
                ctx.poll(timeoutMs: 10000) {
                    settleExempt || syncLine() != nil
                } done: { settled in
                    if settled, !settleExempt,
                       let e = syncLine(),
                       let seedAnchor {
                        ctx.measurements[
                            "firstFrameSettleMs"] =
                            (e.ts - seedAnchor) * 1000
                    }
                    // 落定复读（fix_scenario_
                    // adjudicate）：rows sync 落定
                    // 后进程驻留面——与 footprint-
                    // StartMB（首页静息基线）同口径
                    // 可比；若此值仍远超基线，种子
                    // 驻留即真实占用、按缺陷另判，
                    // 不许以瞬态读数为据结案。
                    ctx.measurements[
                        "footprintAfterSettleMB"] =
                        HomePerfMemory.footprintMB()
                    out.assertions = [
                        UITestAssertion(
                            name: "parse_count_match",
                            pass: parsed.items.count
                                == raws.count,
                            expected: "\(raws.count)",
                            actual:
                                "\(parsed.items.count)"),
                        UITestAssertion(
                            name: "rows_sync_settled",
                            pass: settled,
                            expected: "rows sync line",
                            actual: settled
                                ? (settleExempt
                                    ? "exempt (count=0: "
                                        + "no seed "
                                        + "action)"
                                    : "seen")
                                : "timeout"),
                    ]
                    out.ok = settled
                        && parsed.items.count
                            == raws.count
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "programmatic scroll "
                    + "drive (fixed distance)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let sv = perfHomeScrollView()
                else {
                    out.ok = false
                    out.note = "home scroll view "
                        + "not found"
                    done(out)
                    return
                }
                let maxY = max(0,
                    sv.contentSize.height
                        - sv.bounds.height
                        + sv.adjustedContentInset
                            .bottom)
                let startY = sv.contentOffset.y
                let downDist = min(6000,
                                   max(0, maxY - startY))
                ctx.measurements[
                    "contentHeightPt"] =
                    Double(sv.contentSize.height)
                ctx.measurements["driveDownPt"] =
                    Double(downDist)
                let driveT0 =
                    CFAbsoluteTimeGetCurrent()
                ScrollFrameMeter.shared
                    .beginForcedSession(
                        source: "drive")
                let driveDeadline = min(
                    ctx.deadline
                        .addingTimeInterval(-10),
                    Date().addingTimeInterval(40))
                perfDrive(sv, distance: downDist,
                          velocity: 900, direction: 1,
                          deadline: driveDeadline) {
                    perfDrive(sv, distance: downDist,
                              velocity: 900,
                              direction: -1,
                              deadline: driveDeadline) {
                        let snap = ScrollFrameMeter
                            .shared
                            .endForcedSession()
                        // 帧率口径（fix_scenario_
                        // adjudicate）：旧断言帧数
                        // >50 为档位盲常量——驱动
                        // 按 16ms 步进（900pt/s ≈
                        // 14.4pt/步），13 档内容高
                        // 1035pt 仅 275.7pt 行程、
                        // 双向 ≈40 步 ≈0.64s，满帧
                        // 亦只 ≈39 帧（0.9.89 真机
                        // 实测、帧账无长帧构成）；
                        // 改判「驱动窗内显示链跟上
                        // 驱动节拍」= 帧数/驱动时长
                        // ≥50fps，跨档恒等口径；行
                        // 程过短（<50pt）驱动退化、
                        // 本格按 note 豁免（与
                        // count=0 档 skipped 同式）。
                        let driveElapsed =
                            CFAbsoluteTimeGetCurrent()
                            - driveT0
                        let driveFps = driveElapsed > 0
                            ? Double(snap.frames)
                                / driveElapsed
                            : 0
                        ctx.measurements[
                            "driveElapsedMs"] =
                            driveElapsed * 1000
                        ctx.measurements["driveFps"] =
                            driveFps
                        ctx.measurements["frames"] =
                            snap.frames
                        ctx.measurements["gt16"] =
                            snap.gt16
                        ctx.measurements["gt33"] =
                            snap.gt33
                        ctx.measurements["maxMs"] =
                            snap.maxMs
                        ctx.measurements["p95Ms"] =
                            snap.p95Ms
                        ctx.measurements[
                            "peakWorkMs"] =
                            snap.peakWorkMs
                        for (k, v) in snap.buckets {
                            ctx.measurements[
                                "bucket_\(k)_ms"] =
                                v.totalMs
                            ctx.measurements[
                                "bucket_\(k)_n"] =
                                v.count
                            ctx.measurements[
                                "bucket_\(k)_max"] =
                                v.maxMs
                        }
                        // 状态栏 flip 序列账（跨
                        // 版 A/B 对账面：同场景同
                        // 夹具下优化前后逐行比
                        // 对 style 序列）。
                        let flips = ctx
                            .windowEntries()
                            .filter {
                                $0.text.hasPrefix(
                                    "STATUSBAR flip")
                            }
                        ctx.measurements["sbFlipSeq"] =
                            flips.map {
                                perfFlipToken($0.text)
                            }
                        ctx.measurements["sbFlipN"] =
                            flips.count
                        ctx.measurements[
                            "footprintAfterScrollMB"] =
                            HomePerfMemory
                                .footprintMB()
                        let driveDegenerate =
                            downDist < 50
                        if driveDegenerate {
                            out.note = "drive "
                                + "degenerate (downDist "
                                + "< 50pt): frames "
                                + "gate exempt"
                        }
                        let flowed = driveDegenerate
                            || (driveFps >= 50
                                && snap.frames >= 20)
                        out.assertions = [
                            UITestAssertion(
                                name: "frames_flowed",
                                pass: flowed,
                                expected: "drive fps "
                                    + ">= 50 (frames/"
                                    + "driveElapsed)",
                                actual:
                                    "frames="
                                    + "\(snap.frames) "
                                    + "fps="
                                    + String(format:
                                        "%.1f",
                                        driveFps)),
                        ]
                        out.ok = flowed
                        done(out)
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "search needles"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                var t0 = CFAbsoluteTimeGetCurrent()
                lib.search("松针泉")
                ctx.measurements["searchHitMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements["searchHitCount"] =
                    lib.searchHits?.count ?? -1
                t0 = CFAbsoluteTimeGetCurrent()
                lib.search("绝不存在的词组qxq")
                ctx.measurements["searchMissMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements[
                    "searchMissCount"] =
                    lib.searchHits?.count ?? -1
                t0 = CFAbsoluteTimeGetCurrent()
                lib.search("")
                ctx.measurements["searchClearMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                out.assertions = [
                    UITestAssertion(
                        name: "search_restored",
                        pass: lib.searchHits == nil,
                        expected: "hits nil (cleared)",
                        actual: lib.searchHits == nil
                            ? "nil" : "set"),
                ]
                out.ok = lib.searchHits == nil
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "search index equivalence (D1)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                // 等价电池（fix_scroll_arch_debt
                // D1）：候选验证路与保留的全扫真值
                // 源逐针比对——同针结果集逐 id 相
                // 等（Set 恒等）；未命中长针的候选
                // 验证数应为 0（旧全扫口径恒为全
                // 库篇数——增量/索引生效的活证）。
                let needles = ["松", "松针",
                               "松针泉",
                               "绝不存在的词组qxq",
                               "的", ""]
                var mismatches: [String] = []
                var candMiss = -1
                var candHit = -1
                for n in needles {
                    let viaIndex =
                        try? lib.computeSearchHits(query: n)
                    let viaFull = try? lib
                        .computeSearchHitsFullScan(query: n)
                    if viaIndex != viaFull {
                        mismatches.append(
                            n.isEmpty ? "<empty>" : n)
                    }
                    if n == "绝不存在的词组qxq" {
                        candMiss = lib.lastSearchPath
                            .candidates
                    }
                    if n == "松针泉" {
                        candHit = lib.lastSearchPath
                            .candidates
                    }
                }
                ctx.measurements["searchCandMiss"] =
                    candMiss
                ctx.measurements["searchCandHit"] =
                    candHit
                out.assertions = [
                    UITestAssertion(
                        name: "search_equiv_all_needles",
                        pass: mismatches.isEmpty,
                        expected: "0 mismatches",
                        actual: mismatches.joined(
                            separator: ",")),
                    UITestAssertion(
                        name: "search_miss_candidates_zero",
                        pass: candMiss == 0,
                        expected: "0",
                        actual: "\(candMiss)"),
                ]
                out.ok = mismatches.isEmpty
                    && candMiss == 0
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "search index incremental (SI)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                guard let fixtureId =
                    ctx.fixtureIds.first,
                      let fixture = lib.memos
                        .first(where: {
                            $0.id == fixtureId
                        }) else {
                    out.note = "skipped (no "
                        + "fixtures; count=0 tier)"
                    done(out)
                    return
                }
                // 增量电池（D-A1 根治）：基线先
                // 搜一次令索引同步落定（冷态/整
                // 库替换走 full、不入增量账）；
                // 其后四变更类逐类经产品写点落
                // 定、每类后以维护态 vs 现建参考
                // 帖表双路对账（audit）——任一类
                // 登记缺位即该类后 audit 分歧。
                _ = try? lib.computeSearchHits(
                    query: "松针泉")
                // 类一·编辑：标题追加唯一标记
                // 词，经 persist 产品路落盘。
                let token = "增量标记qx7"
                var edited = fixture
                edited.title = fixture.title + token
                lib.persist(edited)
                // 编辑后首搜（本步主量测）：墙
                // 钟 + 同步账 + 命中落位。
                let t0 = CFAbsoluteTimeGetCurrent()
                let hitsAfterEdit = try? lib
                    .computeSearchHits(query: token)
                ctx.measurements[
                    "searchFirstAfterEditMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                let stats = lib.searchIndexSyncStats
                ctx.measurements["searchIncrMode"] =
                    stats.mode
                ctx.measurements[
                    "searchIncrRebuilt"] =
                    stats.rebuilt
                ctx.measurements[
                    "searchIncrSyncMs"] = stats.ms
                let auditEdit = lib
                    .searchIndexEquivalenceAudit()
                // 类二·新建：铸新篇带唯一词，
                // create + persist 产品路。
                let tmp = lib.create()
                var tmpItem = tmp
                tmpItem.title = "增量新篇qx7"
                lib.persist(tmpItem)
                _ = try? lib.computeSearchHits(
                    query: "增量新篇qx7")
                let auditCreate = lib
                    .searchIndexEquivalenceAudit()
                // 类三·软删摘除：夹具篇走待删
                // 核心离库，审计后类四·恢复回
                // 库再审计。
                var auditRemove = (mismatches: -1,
                                   first: "not run")
                var auditRestore = (mismatches: -1,
                                    first: "not run")
                if let live = lib.memos.first(
                    where: { $0.id == fixtureId }) {
                    lib.softRemove(live)
                    _ = try? lib.computeSearchHits(
                        query: token)
                    auditRemove = lib
                        .searchIndexEquivalenceAudit()
                    _ = lib.restorePendingDeletion(
                        id: fixtureId)
                    _ = try? lib.computeSearchHits(
                        query: token)
                    auditRestore = lib
                        .searchIndexEquivalenceAudit()
                }
                let audits = [auditEdit, auditCreate,
                              auditRemove, auditRestore]
                let auditBad = audits.filter {
                    $0.mismatches != 0
                }
                ctx.measurements[
                    "searchIncrAuditMax"] =
                    audits.map { $0.mismatches }.max()
                    ?? -1
                out.assertions = [
                    UITestAssertion(
                        name: "search_incr_first_hit",
                        pass: hitsAfterEdit?
                            .contains(fixtureId)
                            == true,
                        expected: "edited fixture "
                            + "hit by new token",
                        actual: hitsAfterEdit == nil
                            ? "nil"
                            : "\(hitsAfterEdit!.count) "
                            + "hits"),
                    UITestAssertion(
                        name: "search_incr_single_rebuild",
                        pass: stats.mode == "incr"
                            && stats.rebuilt == 1,
                        expected: "mode=incr "
                            + "rebuilt=1",
                        actual: "mode=\(stats.mode) "
                            + "rebuilt="
                            + "\(stats.rebuilt)"),
                    UITestAssertion(
                        name: "search_incr_equiv_all_classes",
                        pass: auditBad.isEmpty,
                        expected: "0 mismatches x4 "
                            + "classes",
                        actual: auditBad.first
                            .map {
                                "\($0.mismatches): "
                                    + $0.first
                            } ?? "all zero"),
                ]
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "incremental regroup (D2)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let fixtureId =
                    ctx.fixtureIds.first,
                      let fixture = ctx.library.memos
                        .first(where: {
                            $0.id == fixtureId
                        }) else {
                    out.note = "skipped (no "
                        + "fixtures; count=0 tier)"
                    done(out)
                    return
                }
                let lib = ctx.library
                // 组装行解析：facts=H/M groups=R/T。
                func parseAssemble(_ text: String)
                    -> (miss: Int, reused: Int,
                        total: Int)? {
                    func pair(_ key: String)
                        -> (Int, Int)? {
                        guard let r = text.range(
                            of: key) else {
                            return nil
                        }
                        let tail = text[r.upperBound...]
                        let nums = tail
                            .split(separator: " ")
                            .first?
                            .split(separator: "/")
                        guard let nums, nums.count == 2,
                              let a = Int(nums[0]),
                              let b = Int(nums[1]) else {
                            return nil
                        }
                        return (a, b)
                    }
                    guard let f = pair("facts="),
                          let g = pair("groups=")
                    else { return nil }
                    return (f.1, g.0, g.1)
                }
                func assembleLines() -> [String] {
                    ctx.windowEntries()
                        .map { $0.text }
                        .filter {
                            $0.hasPrefix(
                                "HOME groups assemble")
                        }
                }
                // 段读法改判（fix_adjudicate_
                // 0994_cells 格三）：① 行归因锚
                // 动作——窗口是步级的（步首至今
                // 全量、步首全量组装行也在窗内），
                // 旧形以绝对计数 >=1/2/3 同步 +
                // .last 取行，计数可被步内既有行
                // 提前满足、段行归属靠时序偶合；
                // 现每段动作前记基线行数、等
                // count > 基线后取 .last。② 期
                // 望由动作后实测状态派生——种子
                // 模板 i%25 置顶、夹具首篇（i=
                // 0）开局即 pinned，旧形「夹具
                // 未置顶 + 掀向固定」的假设在任
                // 一种子档都不成立（count=0 时
                // 本步跳过、从未被验过）；0.9.94
                // 真机实证：两段计数与「反向掀」
                // （先取消置顶、再置顶）逐值吻
                // 合（pin tap 记行 + 组装行全
                // 窗对读，见裁定报告）。机制本
                // 意与掀向无关：persist 只刷新
                // 被掀篇一篇的 updatedAt，其事
                // 实被咨询 iff 掀后它在 rest——
                // 期望 miss = 掀后在 rest ? 1 :
                // 0；组重建只许发生在它离开的
                // 组与加入的组（reused >=
                // total-2）。
                func assembleCount() -> Int {
                    assembleLines().count
                }
                func fixtureInRest() -> Bool {
                    !(lib.memos.first(where: {
                        $0.id == fixtureId
                    })?.pinned ?? true)
                }
                func reuseInvariant(
                    _ p: (miss: Int, reused: Int,
                          total: Int)?
                ) -> Bool {
                    guard let p else { return false }
                    return p.total < 3
                        || p.reused >= p.total - 2
                }
                // 第一段：搜索改变成员集 → 组装；
                // 事实层应全命中（本景此前的组装已
                // 把全库事实备齐、其间无内容突变）。
                let base1 = assembleCount()
                lib.search("松针泉")
                ctx.poll(timeoutMs: 10000) {
                    assembleCount() > base1
                } done: { settled1 in
                    let line1 = assembleLines().last
                    let p1 = line1.flatMap(
                        parseAssemble)
                    // 第二段：单篇置顶切换（产品
                    // 路 persist，updatedAt 刷新）；
                    // 掀向由夹具当下状态定（种子
                    // 首篇开局 pinned、本段实为取
                    // 消置顶亦通）——期望 miss 按
                    // 掀后 rest 成员资格派生。
                    let base2 = assembleCount()
                    lib.togglePin(fixture)
                    ctx.poll(timeoutMs: 10000) {
                        assembleCount() > base2
                    } done: { settled2 in
                        let line2 = assembleLines()
                            .last
                        let p2 = line2.flatMap(
                            parseAssemble)
                        let miss2 = fixtureInRest()
                            ? 1 : 0
                        // 第三段：切回——掀后状态
                        // 与第二段恰反，期望 miss
                        // 同式派生（切回 rest 时被
                        // 掀篇带新 updatedAt 重入、
                        // 事实恰 1 未命中 = 增量粒
                        // 度单篇的活证）。
                        let base3 = assembleCount()
                        if let cur = lib.memos.first(
                            where: {
                                $0.id == fixtureId
                            }) {
                            lib.togglePin(cur)
                        }
                        ctx.poll(timeoutMs: 10000) {
                            assembleCount() > base3
                        } done: { settled3 in
                            let line3 = assembleLines()
                                .last
                            let p3 = line3.flatMap(
                                parseAssemble)
                            let miss3 = fixtureInRest()
                                ? 1 : 0
                            lib.search("")
                            out.assertions = [
                                UITestAssertion(
                                    name: "regroup_facts_warm_on_membership_change",
                                    pass: settled1
                                        && p1?.miss == 0,
                                    expected: "facts miss 0",
                                    actual: line1
                                        ?? "no line"),
                                UITestAssertion(
                                    name: "regroup_pin_out_reuses_groups",
                                    pass: settled2
                                        && p2?.miss == miss2
                                        && reuseInvariant(p2),
                                    expected: "facts miss "
                                        + "\(miss2) "
                                        + "(toggled memo "
                                        + "in rest: "
                                        + "\(miss2 == 1)), "
                                        + "built<=2",
                                    actual: line2
                                        ?? "no line"),
                                UITestAssertion(
                                    name: "regroup_pin_back_facts_miss_one",
                                    pass: settled3
                                        && p3?.miss == miss3
                                        && reuseInvariant(p3),
                                    expected: "facts miss "
                                        + "\(miss3) "
                                        + "(toggled memo "
                                        + "in rest: "
                                        + "\(miss3 == 1)), "
                                        + "built<=2",
                                    actual: line3
                                        ?? "no line"),
                            ]
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "staged reload equivalence (D3)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                // 真值源改判（fix_adjudicate_
                // 0993_cells 格三）：被测路径
                // reloadStaged 的输入是 storage
                // （listMemosJson），参考集必须同
                // 源——旧形以镜像派生集（allMemos
                // 的 raw 重组重 parse）为真值，镜
                // 像项 raw 与落盘静默分叉时参考集
                // 本身少数（0.9.93 装机实证：镜像
                // 口径可见 17、storage 口径 19，
                // 分阶路径逐 id 与 storage 等价、
                // 假红在参考集）。改经 Library.
                // storageParsedItems（与 reload
                // 同路）取真值；镜像口径与
                // storage 口径的差集降为量测（不
                // 入断言——分叉属镜像一致性问
                // 题、非本步被测面，留账供归因）。
                guard let stored =
                    lib.storageParsedItems() else {
                    out.ok = false
                    out.note = "storage truth "
                        + "unavailable (core closed "
                        + "or read failed)"
                    done(out)
                    return
                }
                let visibleTruth = stored
                    .filter { $0.deletedAtMs == nil }
                    .map(\.id)
                let firstTruth = Array(
                    stored.prefix(
                        Library.stagedFirstCount)
                        .filter {
                            $0.deletedAtMs == nil
                        }
                        .map(\.id))
                let mirrorVisible = Library.parse(
                    BridgeJSON.stringify(
                        ["memos": BridgeReadTools
                            .allMemos(lib)
                            .map { $0.raw }]) ?? "")
                    .items
                    .filter { $0.deletedAtMs == nil }
                    .map(\.id)
                let mirrorDiff = Set(mirrorVisible)
                    .symmetricDifference(
                        Set(visibleTruth))
                ctx.measurements[
                    "mirrorDivergenceCount"] =
                    mirrorDiff.count
                ctx.measurements[
                    "mirrorDivergenceIds"] =
                    mirrorDiff.sorted()
                var firstIds: [String] = []
                let started = lib
                    .reloadStagedFromBridge(
                        onFirst: {
                            firstIds = lib.memos
                                .map(\.id)
                        },
                        completion: {
                            let finalIds = lib.memos
                                .map(\.id)
                            let lines = ctx
                                .windowEntries()
                                .map { $0.text }
                            let hasFirst = lines
                                .contains {
                                    $0.hasPrefix(
                                        "LAUNCH staged first")
                                }
                            let hasRest = lines
                                .contains {
                                    $0.hasPrefix(
                                        "LAUNCH staged rest n=")
                                }
                            ctx.measurements[
                                "stagedFirstCount"] =
                                firstIds.count
                            // 差集身份留账（格三改
                            // 判）：旧形只记计数、红
                            // 时无从归因（17 vs 19
                            // 的 2 id 身份在证据包
                            // 里永久丢失）；现逐 id
                            // 记两向差集，再红可定
                            // 罪到具体篇与方向。
                            ctx.measurements[
                                "stagedFirstDiffIds"] =
                                Set(firstIds)
                                    .symmetricDifference(
                                        Set(firstTruth))
                                    .sorted()
                            ctx.measurements[
                                "stagedFinalDiffIds"] =
                                Set(finalIds)
                                    .symmetricDifference(
                                        Set(visibleTruth))
                                    .sorted()
                            out.assertions = [
                                UITestAssertion(
                                    name: "staged_first_is_parse_prefix",
                                    pass: firstIds
                                        == firstTruth,
                                    expected:
                                        "\(firstTruth.count) ids",
                                    actual:
                                        "\(firstIds.count) ids"),
                                UITestAssertion(
                                    name: "staged_final_equals_full_parse",
                                    pass: finalIds
                                        == visibleTruth,
                                    expected:
                                        "\(visibleTruth.count) ids",
                                    actual:
                                        "\(finalIds.count) ids"),
                                UITestAssertion(
                                    name: "staged_diag_lines",
                                    pass: hasFirst
                                        && hasRest,
                                    expected: "first+rest lines",
                                    actual:
                                        "first=\(hasFirst) rest=\(hasRest)"),
                            ]
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        })
                if !started {
                    out.ok = false
                    out.note = "staged reload "
                        + "unavailable (core closed)"
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open fixture memo"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard !ctx.fixtureIds.isEmpty else {
                    out.note = "skipped (no "
                        + "fixtures; count=0 tier)"
                    done(out)
                    return
                }
                let id = ctx.fixtureIds[
                    ctx.fixtureIds.count / 2]
                ctx.scratch["perfOpenId"] = id
                let t0 = Date()
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    switch result {
                    case .failure(let e):
                        out.ok = false
                        out.note = "open failed: "
                            + e.code
                        done(out)
                    case .success:
                        // 落定判据（AJ196 格二改判）：
                        // CREATE settle 只为刚新建的那
                        // 篇发（Library.createTrace 单
                        // 槽、EditorModel.init 按 id 认
                        // 领即清，普通打开零命中——设
                        // 计注释在位）；种子经 create()
                        // 连铸 count 篇后槽内只剩末篇
                        // 痕，本步开 count/2 篇在
                        // count>=3 时构造上永等不到该
                        // 行（0.9.95 run fea89a0c 步 9
                        // 超时定罪在此，非开篇慢）。
                        // 普通开篇的落定证据 = 转场宿主
                        // 的 TRANSITION kind=open 行
                        // （每会话转场收口恰一行）+ 在
                        // 席登记为本篇，两面同至才算
                        // 落定；openMs 仍以证据行 ts
                        // 对开篇起点量，全档口径不变。
                        func openLine() -> DiagEntry? {
                            ctx.windowEntries()
                                .first(where: {
                                    $0.text.hasPrefix(
                                        "TRANSITION id="
                                        + "\(id) ")
                                        && $0.text
                                            .contains(
                                                "kind=open")
                                })
                        }
                        ctx.poll(timeoutMs: 10000) {
                            openLine() != nil
                                && EditorSeatRegistry
                                    .shared
                                    .currentMemoId == id
                        } done: { settled in
                            if settled,
                               let e = openLine() {
                                ctx.measurements[
                                    "openMs"] =
                                    (e.ts - t0
                                        .timeIntervalSince1970)
                                    * 1000
                            }
                            let seatNow =
                                EditorSeatRegistry
                                    .shared
                                    .currentMemoId == id
                            let failActual: String
                            if settled {
                                failActual = "seen"
                            } else if seatNow {
                                failActual =
                                    "seat only "
                                    + "(no transition line)"
                            } else if openLine() != nil {
                                failActual =
                                    "transition only "
                                    + "(seat moved)"
                            } else {
                                failActual = "timeout"
                            }
                            out.assertions = [
                                UITestAssertion(
                                    name: "editor_settled",
                                    pass: settled,
                                    expected:
                                        "TRANSITION kind=open"
                                        + " + seat",
                                    actual: failActual),
                            ]
                            out.ok = settled
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "close editor + final "
                    + "footprint") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.measurements[
                    "footprintEndMB"] =
                    HomePerfMemory.footprintMB()
                ctx.conclusion = [
                    "verdict": "measured",
                    "tierCount": perfCount(ctx),
                ]
                guard ctx.scratch["perfOpenId"]
                    != nil else {
                    done(out)
                    return
                }
                BridgeNavigationChannel.shared
                    .requestClose { _ in
                        done(out)
                    }
            },
        ]
    }

    /// 种子（gcFixture 同路）：K 张真实 JPEG 共
    /// 享 fid（解码面真实、铸造成本有界）+ count
    /// 篇分布夹具。图片 fid 经新铸单点
    /// scenarioFidMint 只属本 run，收尾经定删
    /// 漏斗回收（卫生三分对账同其余写景）。
}
