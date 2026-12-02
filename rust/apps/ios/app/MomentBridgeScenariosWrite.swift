// ── MCP 桥场景库·写景族（自 MomentBridgeScenarios.swift 拆分）──
// attachment_gc / delete_burst / delete_restore / recycle_bin / drag_semantic_reorder 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── attachment_gc_roundtrip（write；
    // fix_orphan_attachment_gc 孤儿附件定删
    // 回收）──
    // 三夹具三附件：oa 仅 A 引用（image 块）、
    // ob 为 A（gallery items）与 B（image
    // 块）共享、oc 仅 C 引用（attachment
    // 块）。步序：建具落附件并验在位 → 软删
    // A → 经回收漏斗显式定删（定删前先验负
    // 对照：仍在集内、附件未回收）→ oa 回
    // 收（字节 + 名册同消、Diag ATTACH
    // reclaim 行含 oa）、ob/oc 保留 → 软删
    // B → 定删 → ob 回收 → 软删 C → 集内
    // oc 保留（负对照）→ 恢复 C → oc 仍在。
    // 收尾 sweep 删 C 时 oc 经同漏斗回收
    // （run 内不断言）。旧步序的「窗口定删」
    // （等窗到期自动提交）随 0.9.81 两态模
    // 型退役，fix_gc_scene_step4 改判。
    // 卫生批（fix_scenario_fixture_hygiene）：
    // 三 fid 改本 run 新铸（步表构建时随机
    // 后缀，固定 fid 退役——跨 run 同 fid 会
    // 与历史 run 残留种子别名互串）；种子步
    // 自检夹具落盘引用集恒等于新铸集；每步
    // 定删的实回收集按种子前普查三分入账
    // （越界硬红、连带点名申报），末步全
    // run 对账收口。

    static func gcNode(
        _ type: String, fid: String
    ) -> [String: Any] {
        [
            "id": "b-gc-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": type,
            "attrs": ["fileId": fid],
            "children": [[String: Any]](),
        ]
    }

    static func gcGalleryNode(
        _ fids: [String]
    ) -> [String: Any] {
        [
            "id": "b-gc-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "gallery",
            "attrs": ["items": fids.map {
                ["fileId": $0] as [String: Any]
            }],
            "children": [[String: Any]](),
        ]
    }

    /// 本景夹具建篇（createFixture 同路、块
    /// 集自定）：create() → 标题标记 → 自定
    /// 块集 → persist → 登记集登记。
    static func gcFixture(
        _ ctx: BridgeScenarioContext,
        nodes: [[String: Any]], suffix: String
    ) -> String? {
        let item = ctx.library.create()
        guard ctx.library.memos.contains(
            where: { $0.id == item.id }) else {
            return nil
        }
        var titled = item
        titled.title = UITestFixture.titleMark
            + String(ctx.runId.prefix(4)) + suffix
        titled.blocks = nodes.map {
            BlockState(node: $0)
        }
        ctx.library.persist(titled)
        UITestFixture.register(item.id)
        ctx.fixtureIds.append(item.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create id=\(item.id)")
        return item.id
    }

    /// 本景软删步（softDeleteStep 同路、目标
    /// id 走指定 scratch 键，多夹具口径）。
    private static func gcSoftDeleteStep(
        key: String, detailKey: String
    ) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal",
            label: "soft delete fixture \(key)"
        ) { ctx, done in
            let id = ctx.scratch[key]
                as? String ?? ""
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteTools.softDelete(
                ["memoId": id,
                 "idempotencyKey":
                    "scenario:\(ctx.runId)"
                    + ":\(detailKey)",
                 "expectedDocHash":
                    fixtureDocHash(ctx, id)],
                library: ctx.library) {
            case .success:
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let absent = !ctx.library.memos
                    .contains { $0.id == id }
                out.assertions = [
                    UITestAssertion(
                        name: "pending_registered",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "absent_from_list",
                        pass: absent,
                        expected: "not in memos",
                        actual: absent
                            ? "absent" : "present"),
                ]
                out.ok = pending && absent
            case .failure(let e):
                out.ok = false
                out.note = "softDelete failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 显式定删步（两态模型现行路径）：先验
    /// 负对照——目标仍在待删集内、其附件尚未
    /// 回收（软删不自动提交、集内引用保留，
    /// 防自动提交回潮）；再经回收漏斗
    /// commitPendingDeletion 显式定删（与
    /// recycle_bin_roundtrip 定删步同一漏
    /// 斗、同步落定）；其后验原两断言——全
    /// 集无此篇 + 本步窗口内 ATTACH reclaim
    /// Diag 行含指定 fid（回收行在 commit 内
    /// 先于摘登记落行、本步窗口必含）。旧形
    /// 态为轮询等窗到期自动提交，窗模型随
    /// 0.9.81 两态模型退役，fix_gc_scene_
    /// step4 改判驱动、两断言逐字保留（断言
    /// 名 after_window 为沿革遗留词）。
    private static func gcExplicitCommitStep(
        key: String, expectReclaimedFid: String
    ) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal",
            label: "explicit commit via "
                + "recycle funnel \(key)"
        ) { ctx, done in
            let id = ctx.scratch[key]
                as? String ?? ""
            var out =
                BridgeScenarioStepOutcome()
            let stillPending = ctx.library
                .pendingDeletions[id] != nil
            let notReclaimed = !ctx.library
                .attachmentData(
                    expectReclaimedFid).isEmpty
                && ctx.library
                    .attachmentNames[
                        expectReclaimedFid]
                    != nil
            ctx.library.commitPendingDeletion(
                id: id)
            let gone = ctx.library
                .pendingDeletions[id] == nil
                && fixtureItem(ctx, id) == nil
            let reclaimLine = ctx
                .windowEntries()
                .first {
                    $0.text.hasPrefix(
                        "ATTACH reclaim")
                }?.text ?? ""
            out.assertions = [
                UITestAssertion(
                    name: "still_pending_before_commit",
                    pass: stillPending,
                    expected: "in pending set "
                        + "(no auto commit)",
                    actual: stillPending
                        ? "pending" : "missing"),
                UITestAssertion(
                    name: "attachment_not_yet_reclaimed",
                    pass: notReclaimed,
                    expected: "bytes + name "
                        + "present before "
                        + "commit",
                    actual: notReclaimed
                        ? "present" : "gone"),
                UITestAssertion(
                    name: "truly_deleted"
                        + "_after_window",
                    pass: gone,
                    expected: "absent "
                        + "everywhere",
                    actual: gone
                        ? "absent" : "present"),
                UITestAssertion(
                    name: "reclaim_diag_line",
                    pass: reclaimLine.contains(
                        expectReclaimedFid),
                    expected: "ATTACH reclaim "
                        + "line with "
                        + expectReclaimedFid,
                    actual: reclaimLine.isEmpty
                        ? "no reclaim line"
                        : reclaimLine),
            ]
            // 卫生边界（fix_scenario_fixture_
            // hygiene）：本步实回收集（窗口
            // 内全部回收行解析）只许 ⊆ 新铸
            // 集 ∪ 种子前存量孤儿集——命中
            // 种子前已被引用的附件、或来历
            // 不明（普查域外）即越界硬红；
            // 连带（存量孤儿）点名记行并累
            // 计入账，不许静默。
            let reclaimed =
                ScenarioAttachmentHygiene
                    .reclaimedIds(
                        in: ctx.windowEntries())
            let mintedSet = Set(
                ctx.scratch["gcMinted"]
                    as? [String] ?? [])
            let preOrphans = Set(
                ctx.scratch["gcPreOrphans"]
                    as? [String] ?? [])
            let outOfBound = reclaimed
                .subtracting(mintedSet)
                .subtracting(preOrphans)
            let collateral = reclaimed
                .intersection(preOrphans)
            if !collateral.isEmpty {
                DiagLog.shared.log(.info,
                    "SCENARIO gc collateral "
                    + "reclaim ids=" + collateral
                        .sorted()
                        .joined(separator: ","))
                var acc = ctx
                    .scratch["gcCollateral"]
                    as? [String] ?? []
                acc.append(
                    contentsOf: collateral)
                ctx.scratch["gcCollateral"] = acc
            }
            out.assertions.append(
                UITestAssertion(
                    name: "reclaim_within_hygiene_bounds",
                    pass: outOfBound.isEmpty,
                    expected: "reclaimed ⊆ "
                        + "run-minted ∪ "
                        + "pre-existing orphans",
                    actual: outOfBound.isEmpty
                        ? "in bounds (collateral "
                            + "\(collateral.count))"
                        : "OUT-OF-BOUND: "
                            + outOfBound.sorted()
                                .joined(
                                    separator: ",")))
            out.ok = stillPending && notReclaimed
                && gone && reclaimLine
                .contains(expectReclaimedFid)
                && outOfBound.isEmpty
            done(out)
        }
    }

    /// 场景附件 fid 新铸单点（fix_scenario_
    /// fixture_hygiene 口径、SH172-1 锁）：每
    /// run 随机后缀、新铸 fid 只属于本 run——
    /// 需新铸 fid 的场景（GC/背景即时/性能
    /// 量测）共用此点，字面全文件恰一
    /// （fix_bg_apply_instant 增景时抽取，
    /// 防第二铸造点漂移）。
    static func scenarioFidMint()
        -> String {
        "att-uitest-"
            + UUID().uuidString
                .prefix(8).lowercased()
    }

    static func attachmentGcSteps()
        -> [BridgeScenarioStep] {
        // 本 run 新铸 fid（fix_scenario_
        // fixture_hygiene）：步表每 run 构
        // 建一次，随机后缀令三 fid 只属于
        // 本 run——夹具引用面只许出自此集
        // （种子步 fixture_refs_run_minted
        // 自检锁），固定 fid 跨 run 复用退役。
        let mint = scenarioFidMint()
        let fidA = mint + "-oa"
        let fidShared = mint + "-ob"
        let fidC = mint + "-oc"
        return [
            snapshotStep(
                "attachment_gc_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixtures + seed "
                    + "attachments") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                // 卫生基线（fix_scenario_
                // fixture_hygiene）：夹具创建
                // 前普查——本景定删步的三分对
                // 账（引用集/存量孤儿集）以此
                // 为据，新铸集同时落账。
                let census =
                    ScenarioAttachmentHygiene
                        .census(library: ctx.library)
                ctx.scratch["gcReferenced0"] =
                    Array(census.referenced)
                ctx.scratch["gcPreOrphans"] =
                    Array(census.all.subtracting(
                        census.referenced))
                ctx.scratch["gcMinted"] =
                    [fidA, fidShared, fidC]
                ctx.scratch["gcCollateral"] =
                    [String]()
                let fa = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("image", fid: fidA),
                        gcGalleryNode([fidShared]),
                    ],
                    suffix: "回收甲")
                let fb = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("image",
                               fid: fidShared),
                    ],
                    suffix: "回收乙")
                let fc = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("attachment",
                               fid: fidC),
                    ],
                    suffix: "回收丙")
                guard let a = fa, let b = fb,
                      let c = fc else {
                    out.ok = false
                    out.note = "fixture create "
                        + "did not land"
                    done(out)
                    return
                }
                ctx.scratch["gcA"] = a
                ctx.scratch["gcB"] = b
                ctx.scratch["gcC"] = c
                let putA = ctx.library.putAttachment(
                    fidA, Data("gc-a".utf8),
                    name: "gc-a.png")
                let putB = ctx.library.putAttachment(
                    fidShared, Data("gc-b".utf8),
                    name: "gc-b.png")
                let putC = ctx.library.putAttachment(
                    fidC, Data("gc-c".utf8),
                    name: "gc-c.png")
                let dataOk = [fidA, fidShared, fidC]
                    .allSatisfy {
                        !ctx.library
                            .attachmentData($0)
                            .isEmpty
                    }
                let namesOk = [fidA, fidShared, fidC]
                    .allSatisfy {
                        ctx.library
                            .attachmentNames[$0]
                            != nil
                    }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_registered",
                        pass: ctx.fixtureGuard(a)
                            && ctx.fixtureGuard(b)
                            && ctx.fixtureGuard(c),
                        expected: "in fixture "
                            + "registry",
                        actual: "\(a)/\(b)/\(c)"),
                    UITestAssertion(
                        name: "attachments_seeded",
                        pass: putA && putB && putC
                            && dataOk && namesOk,
                        expected: "bytes + names "
                            + "present",
                        actual: "put=\(putA)/"
                            + "\(putB)/\(putC) "
                            + "data=\(dataOk) "
                            + "names=\(namesOk)"),
                ]
                // 卫生自检：三夹具落盘回读的
                // 引用集恒等于本 run 新铸集
                // ——混入既有 fid（引用面消费
                // 库内既有附件）即红。
                var fixtureRefs = Set<String>()
                for fid0 in [a, b, c] {
                    if let item = fixtureItem(
                        ctx, fid0) {
                        fixtureRefs.formUnion(
                            ScenarioAttachmentHygiene
                                .refs(of: item))
                    }
                }
                let mintedSet = Set(
                    [fidA, fidShared, fidC])
                let refsOk = fixtureRefs
                    == mintedSet
                out.assertions.append(
                    UITestAssertion(
                        name: "fixture_refs_run_minted",
                        pass: refsOk,
                        expected: "fixture refs "
                            + "== run-minted set",
                        actual: fixtureRefs
                            .sorted()
                            .joined(
                                separator: ",")))
                ctx.detail["gcHygiene"] = [
                    "minted": [fidA, fidShared,
                               fidC],
                    "preExistingOrphans":
                        census.all.subtracting(
                            census.referenced)
                            .sorted(),
                ]
                out.ok = ctx.fixtureGuard(a)
                    && ctx.fixtureGuard(b)
                    && ctx.fixtureGuard(c)
                    && putA && putB && putC
                    && dataOk && namesOk
                    && refsOk
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcA", detailKey: "gcSoftA"),
            gcExplicitCommitStep(
                key: "gcA",
                expectReclaimedFid: fidA),
            BridgeScenarioStep(
                kind: "assert",
                label: "after A commit: own "
                    + "reclaimed, shared + C kept"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let aGone = ctx.library
                    .attachmentData(fidA).isEmpty
                    && ctx.library
                        .attachmentNames[fidA]
                        == nil
                let sharedKept = !ctx.library
                    .attachmentData(fidShared)
                    .isEmpty
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                out.assertions = [
                    UITestAssertion(
                        name: "own_attachment"
                            + "_reclaimed",
                        pass: aGone,
                        expected: "bytes + name "
                            + "gone",
                        actual: aGone
                            ? "gone" : "present"),
                    UITestAssertion(
                        name: "shared_attachment"
                            + "_kept",
                        pass: sharedKept,
                        expected: "bytes present "
                            + "(B still cites)",
                        actual: sharedKept
                            ? "present" : "gone"),
                    UITestAssertion(
                        name: "c_attachment_kept",
                        pass: cKept,
                        expected: "bytes present",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = aGone && sharedKept
                    && cKept
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcB", detailKey: "gcSoftB"),
            gcExplicitCommitStep(
                key: "gcB",
                expectReclaimedFid: fidShared),
            BridgeScenarioStep(
                kind: "assert",
                label: "after B commit: shared "
                    + "reclaimed, C kept"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let sharedGone = ctx.library
                    .attachmentData(fidShared)
                    .isEmpty
                    && ctx.library
                        .attachmentNames[fidShared]
                        == nil
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                out.assertions = [
                    UITestAssertion(
                        name: "shared_attachment_reclaimed",
                        pass: sharedGone,
                        expected: "bytes + name "
                            + "gone",
                        actual: sharedGone
                            ? "gone" : "present"),
                    UITestAssertion(
                        name: "c_attachment_kept",
                        pass: cKept,
                        expected: "bytes present",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = sharedGone && cKept
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcC", detailKey: "gcSoftC"),
            BridgeScenarioStep(
                kind: "assert",
                label: "in recycle bin: C "
                    + "attachment retained"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let id = ctx.scratch["gcC"]
                    as? String ?? ""
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                    && ctx.library
                        .attachmentNames[fidC]
                        != nil
                out.assertions = [
                    UITestAssertion(
                        name: "c_in_pending_set",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "pending_reference_retained",
                        pass: cKept,
                        expected: "bytes + name "
                            + "present in bin",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = pending && cKept
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore C + attachment "
                    + "intact") { ctx, done in
                let id = ctx.scratch["gcC"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard latest == id else {
                    out.ok = false
                    out.note = "最近待删非夹具 C，"
                        + "中止恢复段；夹具由收"
                        + "尾链清理"
                    done(out)
                    return
                }
                switch BridgeWriteTools
                    .restoreDeleted(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":gcRestore"],
                        library: ctx.library) {
                case .success:
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    let cKept = !ctx.library
                        .attachmentData(fidC)
                        .isEmpty
                    out.assertions = [
                        UITestAssertion(
                            name: "c_back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present"
                                : "missing"),
                        UITestAssertion(
                            name: "c_attachment"
                                + "_intact",
                            pass: cKept,
                            expected: "bytes "
                                + "present",
                            actual: cKept
                                ? "present"
                                : "gone"),
                    ]
                    out.ok = back && cKept
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "run hygiene accounting "
                    + "(minted / collateral / "
                    + "out-of-bound)"
            ) { ctx, done in
                // 全 run 对账收口（fix_
                // scenario_fixture_hygiene）：
                // 自 run 起全部回收行按种子
                // 前普查三分——越界（命中已
                // 引用/来历不明）在此终判硬
                // 红（步内边界锁的 run 级复
                // 核，覆盖步窗口外的回收行，
                // 如恢复步同回合的连带）；连
                // 带（存量孤儿）汇总入
                // detail 申报。
                var out =
                    BridgeScenarioStepOutcome()
                let entries = DiagLog.shared
                    .today.filter {
                        $0.ts >= ctx.startedAt
                            .timeIntervalSince1970
                    }
                let reclaimedAll =
                    ScenarioAttachmentHygiene
                        .reclaimedIds(in: entries)
                let mintedSet = Set(
                    ctx.scratch["gcMinted"]
                        as? [String] ?? [])
                let preOrphans = Set(
                    ctx.scratch["gcPreOrphans"]
                        as? [String] ?? [])
                let outOfBound = reclaimedAll
                    .subtracting(mintedSet)
                    .subtracting(preOrphans)
                let collateralAll = reclaimedAll
                    .intersection(preOrphans)
                ctx.detail[
                    "gcHygieneAccounting"] = [
                    "mintedReclaimed":
                        reclaimedAll
                            .intersection(mintedSet)
                            .sorted(),
                    "collateralReclaimed":
                        collateralAll.sorted(),
                    "outOfBound":
                        outOfBound.sorted(),
                ]
                DiagLog.shared.log(.info,
                    "SCENARIO gc hygiene "
                    + "accounting minted="
                    + "\(reclaimedAll.intersection(mintedSet).count) "
                    + "collateral="
                    + "\(collateralAll.count) "
                    + "outOfBound="
                    + "\(outOfBound.count)")
                out.assertions = [
                    UITestAssertion(
                        name: "run_reclaim_accounting",
                        pass: outOfBound.isEmpty,
                        expected: "whole-run "
                            + "reclaimed ⊆ minted "
                            + "∪ pre-orphans; "
                            + "collateral declared",
                        actual: "minted="
                            + "\(reclaimedAll.intersection(mintedSet).count) "
                            + "collateral="
                            + (collateralAll.isEmpty
                                ? "none"
                                : collateralAll
                                    .sorted()
                                    .joined(
                                        separator: ","))
                            + " outOfBound="
                            + (outOfBound.isEmpty
                                ? "none"
                                : outOfBound.sorted()
                                    .joined(
                                        separator: ","))),
                ]
                out.ok = outOfBound.isEmpty
                done(out)
            },
        ]
    }

    // ── delete_burst_roundtrip（write；fix_
    // consecutive_delete_crash 连删压测）──
    // 4 夹具同回合经 Library.softRemove 连删
    // （多待删并存——2026-11-29 真机连删事故的
    // 机制面复刻）→ 撤销最近一篇（守卫同删除
    // 恢复景：最近待删须为夹具之一，非夹具即
    // 跳过撤销/再删两腿、绝不替用户恢复错篇）
    // → 同篇再删（轮次更替：新登记时刻须推进，
    // 且以旧轮时刻直提须被值键控拒——本景的核
    // 心断言）→ 直提一篇 → 余篇跨过旧窗时长仍
    // 全在回收集（feat_recycle_bin 改判：到期
    // 自动真删退役，本腿由「等到期真删」改判
    // 为负对照——跨窗不删）→ 逐篇直提定删 →
    // 待删集与库计数（列表 + 全集）对账回基
    // 线。夹具收尾走引擎 sweep 兜底。

    private static func burstIds(_ ctx: BridgeScenarioContext)
        -> [String] {
        ctx.scratch["burstIds"] as? [String] ?? []
    }

    private static func burstPendingCount(
        _ ctx: BridgeScenarioContext) -> Int {
        burstIds(ctx).filter {
            ctx.library.pendingDeletions[$0] != nil
        }.count
    }

    static func deleteBurstSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("delete_burst_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create 4 fixtures + record "
                    + "baseline counts") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.scratch["burstMemos0"] =
                    ctx.library.memos.count
                ctx.scratch["burstAll0"] =
                    BridgeReadTools
                    .allMemos(ctx.library).count
                var ids: [String] = []
                for i in 0 ..< 4 {
                    guard let id = createFixture(
                        ctx, kind: nil,
                        suffix: "连删\(i + 1)")
                    else { break }
                    ids.append(id)
                }
                ctx.scratch["burstIds"] = ids
                let landed = ids.allSatisfy {
                    ctx.fixtureGuard($0)
                }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_created",
                        pass: ids.count == 4 && landed,
                        expected: "4 registered",
                        actual: "\(ids.count)"),
                ]
                out.ok = ids.count == 4 && landed
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "burst soft delete x4 "
                    + "(same turn)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                var atMap: [String: Int64] = [:]
                for id in ids {
                    if let item = ctx.library.memos
                        .first(where: { $0.id == id }) {
                        ctx.library.softRemove(item)
                    }
                    if let p = ctx.library
                        .pendingDeletions[id] {
                        atMap[id] = p.atMs
                    }
                }
                ctx.scratch["burstAt1"] = atMap
                let memos0 = ctx.scratch["burstMemos0"]
                    as? Int ?? -1
                let pend = burstPendingCount(ctx)
                let stillInAll = ids.allSatisfy {
                    fixtureItem(ctx, $0) != nil
                }
                out.assertions = [
                    UITestAssertion(
                        name: "all_pending",
                        pass: pend == 4,
                        expected: "4 pending",
                        actual: "\(pend)"),
                    UITestAssertion(
                        name: "list_back_to_baseline",
                        pass: ctx.library.memos.count
                            == memos0,
                        expected: "\(memos0)",
                        actual: "\(ctx.library.memos.count)"),
                    UITestAssertion(
                        name: "marked_not_deleted",
                        pass: stillInAll,
                        expected: "all in full set",
                        actual: stillInAll
                            ? "present" : "missing"),
                ]
                out.ok = pend == 4
                    && ctx.library.memos.count == memos0
                    && stillInAll
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "undo latest (guarded) + "
                    + "re-delete (round 2) + stale "
                    + "commit must be refused"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard ids.contains(latest) else {
                    ctx.scratch["burstUndone"] = ""
                    out.note = "最近待删非夹具（疑用户"
                        + "间隙软删了自己的笔记），跳"
                        + "过撤销/再删两腿；余腿按 4 篇"
                        + "待删继续"
                    done(out)
                    return
                }
                let at1 = (ctx.scratch["burstAt1"]
                    as? [String: Int64])?[latest] ?? -1
                ctx.library.undoDeletion()
                let backInList = ctx.library.memos
                    .contains { $0.id == latest }
                let pendAfterUndo =
                    burstPendingCount(ctx)
                var at2: Int64 = -1
                if let item = ctx.library.memos
                    .first(where: { $0.id == latest }) {
                    ctx.library.softRemove(item)
                    at2 = ctx.library
                        .pendingDeletions[latest]?.atMs
                        ?? -1
                }
                ctx.scratch["burstUndone"] = latest
                // 值键控核心断言：以旧轮时刻直提，
                // 新轮登记必须毫发无损（旧形态在位
                // 键控下此提即真删新轮——负面对照
                // 的真机形态）。
                var staleRefused: Bool? = nil
                if at2 > at1 {
                    ctx.library.commitPendingDeletion(
                        id: latest, armedAtMs: at1)
                    staleRefused =
                        ctx.library
                        .pendingDeletions[latest]
                        != nil
                        && fixtureItem(ctx, latest)
                        != nil
                }
                let pendFinal = burstPendingCount(ctx)
                out.assertions = [
                    UITestAssertion(
                        name: "undo_restored_latest",
                        pass: backInList
                            && pendAfterUndo == 3,
                        expected: "back + 3 pending",
                        actual: "back=\(backInList) "
                            + "pend=\(pendAfterUndo)"),
                    UITestAssertion(
                        name: "round2_registered",
                        pass: at2 >= at1 && at2 > 0
                            && pendFinal == 4,
                        expected: "round2 + 4 pending",
                        actual: "at1=\(at1) at2=\(at2) "
                            + "pend=\(pendFinal)"),
                    UITestAssertion(
                        name: "stale_commit_refused",
                        pass: staleRefused ?? true,
                        expected: "refused (or same-ms "
                            + "skip)",
                        actual: staleRefused.map {
                            $0 ? "refused" : "COMMITTED"
                        } ?? "skipped same-ms"),
                ]
                out.ok = backInList
                    && pendAfterUndo == 3
                    && at2 >= at1 && at2 > 0
                    && pendFinal == 4
                    && (staleRefused ?? true)
                if staleRefused == nil {
                    out.note = "再删与首删同毫秒，值键"
                        + "控探针跳过（轮次时刻未推进）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "direct commit one fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                let undone = ctx.scratch["burstUndone"]
                    as? String ?? ""
                guard let target = ids.first(
                    where: { $0 != undone })
                else {
                    out.ok = false
                    out.note = "no commit target"
                    done(out)
                    return
                }
                ctx.scratch["burstCommitted"] = target
                ctx.library.commitPendingDeletion(
                    id: target)
                let gone = fixtureItem(ctx, target)
                    == nil
                let pend = burstPendingCount(ctx)
                out.assertions = [
                    UITestAssertion(
                        name: "committed_gone",
                        pass: gone,
                        expected: "absent everywhere",
                        actual: gone
                            ? "absent" : "present"),
                    UITestAssertion(
                        name: "pending_after_commit",
                        pass: pend == 3,
                        expected: "3 pending",
                        actual: "\(pend)"),
                ]
                out.ok = gone && pend == 3
                done(out)
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿等
                // 「窗口到期真删」；两态模型下到期
                // 不存在——跨过旧窗时长（8 秒）后
                // 余篇必须仍全在回收集。本腿即新
                // 模型的核心负对照：若任何自动真
                // 删回潮，条件永不成立、超时判红。
                let ids = burstIds(ctx)
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ids.allSatisfy {
                            ctx.library
                                .pendingDeletions[$0]
                                != nil
                            && fixtureItem(ctx, $0)
                                != nil
                        }
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "no_expiry_delete",
                            pass: ok,
                            expected: "all still in "
                                + "recycle bin",
                            actual: ok
                                ? "all pending"
                                : "something vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后仍有夹具"
                            + "消失（自动真删回潮）"
                            + "或登记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "direct commit the rest + "
                    + "counts reconcile"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                for id in ids {
                    ctx.library.commitPendingDeletion(
                        id: id)
                }
                let allGone = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] == nil
                    && fixtureItem(ctx, $0) == nil
                }
                let memos0 = ctx.scratch["burstMemos0"]
                    as? Int ?? -2
                let all0 = ctx.scratch["burstAll0"]
                    as? Int ?? -2
                let memosNow = ctx.library.memos.count
                let allNow = BridgeReadTools
                    .allMemos(ctx.library).count
                out.assertions = [
                    UITestAssertion(
                        name: "all_truly_deleted",
                        pass: allGone,
                        expected: "absent "
                            + "everywhere",
                        actual: allGone
                            ? "absent"
                            : "still present"),
                    UITestAssertion(
                        name: "counts_reconciled",
                        pass: memosNow == memos0
                            && allNow == all0,
                        expected: "memos=\(memos0) "
                            + "all=\(all0)",
                        actual: "memos=\(memosNow) "
                            + "all=\(allNow)"),
                ]
                out.ok = allGone
                    && memosNow == memos0
                    && allNow == all0
                done(out)
            },
        ]
    }

    // ── delete_restore_roundtrip（write，整场
    // 两段；夹具，方案 §2.2）──
    // 软删 → 恢复前置断言（夹具须在回收集登
    // 记在册；feat_recycle_bin 改判：恢复经桥
    // restoreDeleted 按 id 任意一篇直达，不再
    // 以「最近一篇」为能力前提——旧守卫步的
    // 意图是绝不替用户恢复错篇，现由显式 id
    // 定向恢复结构性保证，守卫步改判为登记在
    // 册断言）→ 恢复后 docHash 回读 → 再软删
    // → 跨过旧窗时长仍在回收集（负对照：到期
    // 自动真删已退役）→ 经回收漏斗直提定删 →
    // 回读全集确认。可选永删段：另一夹具软删
    // 后经永删内部同路真删，段内另验 ops
    // scope（描述符 scopes 只声明 write，ops
    // 为段级门，方案 §2.2 表注记）。

    static func deleteRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep(
                "delete_restore_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "删恢")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let hash = fixtureDocHash(ctx, id)
                ctx.scratch["docHash0"] = hash
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                    UITestAssertion(
                        name: "doc_hash_present",
                        pass: !hash.isEmpty,
                        expected: "non-empty",
                        actual: hash),
                ]
                out.ok = ctx.fixtureGuard(id)
                    && !hash.isEmpty
                done(out)
            },
            softDeleteStep(
                label: "soft delete fixture",
                keySuffix: "soft1",
                detailKey: "softDelete1"),
            BridgeScenarioStep(
                kind: "assert",
                label: "restore precheck: fixture "
                    + "registered in recycle bin"
            ) { ctx, done in
                // 改判（feat_recycle_bin）：旧守卫
                // 要求夹具为最近一篇（旧恢复只认
                // 最近一篇，守卫防误恢复用户篇）；
                // 现恢复按显式 id 定向任意一篇，
                // 误恢复由结构排除，前置断言只需
                // 登记在册。conclusion 的
                // restoreGuard 键保留（关单面不
                // 变），语义随此改判。
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let registered = ctx.library
                    .pendingDeletions[id] != nil
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_pending"
                            + "_registered",
                        pass: registered,
                        expected: "in pending set",
                        actual: registered
                            ? "pending" : "missing"),
                ]
                out.ok = registered
                if !registered {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "夹具不在回收集（软"
                        + "删未登记），中止恢复段；"
                        + "夹具由收尾链清理"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore fixture + verify "
                    + "docHash") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let hash0 = ctx.scratch["docHash0"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.restoreDeleted(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let post = p["postDocHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    let hashBack = fixtureDocHash(
                        ctx, id)
                    ctx.detail["restore"] = [
                        "postDocHash": post,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present" : "missing"),
                        UITestAssertion(
                            name: "doc_hash_restored",
                            pass: post == hash0
                                && hashBack == hash0,
                            expected: hash0,
                            actual: hashBack),
                    ]
                    out.ok = back
                        && post == hash0
                        && hashBack == hash0
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            softDeleteStep(
                label: "soft delete fixture again",
                keySuffix: "soft2",
                detailKey: "softDelete2"),
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期自动真删；两态模型下
                // 跨过旧窗时长后夹具必须仍在回收
                // 集——自动真删回潮即判红。
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ctx.library
                            .pendingDeletions[id]
                            != nil
                        && fixtureItem(ctx, id)
                            != nil
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "still_in_bin"
                                + "_after_span",
                            pass: ok,
                            expected: "still in "
                                + "recycle bin",
                            actual: ok
                                ? "pending"
                                : "vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后夹具消失"
                            + "（自动真删回潮）或登"
                            + "记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit via recycle funnel "
                    + "+ verify gone") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                ctx.library.commitPendingDeletion(
                    id: id)
                let gone = ctx.library
                    .pendingDeletions[id] == nil
                    && fixtureItem(ctx, id) == nil
                out.assertions = [
                    UITestAssertion(
                        name: "truly_deleted"
                            + "_after_commit",
                        pass: gone,
                        expected: "absent "
                            + "everywhere",
                        actual: gone
                            ? "absent"
                            : "still present"),
                ]
                out.ok = gone
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "permanent segment: "
                    + "create fixture 2"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped (includePermanent"
                        + " not set)"
                    done(out)
                    return
                }
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "永删")
                else {
                    out.ok = false
                    out.note = "fixture 2 create "
                        + "did not land"
                    done(out)
                    return
                }
                ctx.scratch["fixture2Id"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture2_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "permanent segment: soft "
                    + "delete fixture 2"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped"
                    done(out)
                    return
                }
                let id = ctx.scratch["fixture2Id"]
                    as? String ?? ""
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":soft3",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture2_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (fixture"
                        + " 2) failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "permanent segment: delete "
                    + "permanently") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped"
                    done(out)
                    return
                }
                guard BridgeCoordinator.shared
                    .scopes.contains("ops") else {
                    out.ok = false
                    out.note = "permanent segment "
                        + "requires ops scope "
                        + "(segment-level gate)"
                    done(out)
                    return
                }
                let id = ctx.scratch["fixture2Id"]
                    as? String ?? ""
                guard let pending = ctx.library
                    .pendingDeletions[id] else {
                    out.ok = false
                    out.note = "fixture 2 not in "
                        + "pending set"
                    done(out)
                    return
                }
                let pendingHash = BridgeDocHash
                    .of(pending.item) ?? ""
                switch BridgeWriteTools.deletePermanent(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":permdel",
                         "confirmMemoId": id,
                         "expectedDocHash":
                            pendingHash],
                        library: ctx.library) {
                case .success(let p):
                    let gone = fixtureItem(ctx, id)
                        == nil
                    ctx.detail["permanentDelete"] = [
                        "preDocHash": pendingHash,
                        "postDocHash":
                            p["postDocHash"] ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "gone_everywhere",
                            pass: gone,
                            expected: "absent "
                                + "everywhere",
                            actual: gone
                                ? "absent"
                                : "still present"),
                    ]
                    out.ok = gone
                case .failure(let e):
                    out.ok = false
                    out.note = "deletePermanent "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "roundtrip_complete",
                    "permanentSegment":
                        permanentEnabled(ctx)
                            ? "executed" : "skipped",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    private static func permanentEnabled(
        _ ctx: BridgeScenarioContext) -> Bool {
        (ctx.params["includePermanent"]
            as? Bool) == true
    }

    // ── recycle_bin_roundtrip（write；
    // feat_recycle_bin 回收页全环）──
    // 两夹具软删进回收集（全集可回读、列表摘
    // 除）→ 恢复**非最近一篇**回库（核心补齐
    // 断言：旧桥 restoreDeleted 对非最近一篇
    // 回「不支持」错误码，本景此腿在旧模型下
    // 必红）→ 再软删回集 → 跨过旧窗时长仍全
    // 在集（负对照：到期自动真删退役）→ 经回
    // 收漏斗逐篇定删 → 待删集与库计数对账回
    // 基线。附件字节收敛不在本景断言面（孤儿
    // 回收线在定删漏斗内收口，本景夹具为空模
    // 板无附件，只断言备忘面消失）。

    private static func recycleBinIds(
        _ ctx: BridgeScenarioContext) -> [String] {
        ctx.scratch["recycleIds"] as? [String] ?? []
    }

    static func recycleBinSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("recycle_bin_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create 2 fixtures + record "
                    + "baseline counts") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.scratch["recycleMemos0"] =
                    ctx.library.memos.count
                ctx.scratch["recycleAll0"] =
                    BridgeReadTools
                    .allMemos(ctx.library).count
                var ids: [String] = []
                for i in 0 ..< 2 {
                    guard let id = createFixture(
                        ctx, kind: nil,
                        suffix: "回收\(i + 1)")
                    else { break }
                    ids.append(id)
                }
                ctx.scratch["recycleIds"] = ids
                var hashes: [String: String] = [:]
                for id in ids {
                    hashes[id] = fixtureDocHash(ctx, id)
                }
                ctx.scratch["recycleHashes"] = hashes
                let landed = ids.allSatisfy {
                    ctx.fixtureGuard($0)
                }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_created",
                        pass: ids.count == 2 && landed,
                        expected: "2 registered",
                        actual: "\(ids.count)"),
                ]
                out.ok = ids.count == 2 && landed
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete both into "
                    + "recycle bin") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                for id in ids {
                    if let item = ctx.library.memos
                        .first(where: { $0.id == id }) {
                        ctx.library.softRemove(item)
                    }
                }
                let memos0 =
                    ctx.scratch["recycleMemos0"]
                    as? Int ?? -1
                let inBin = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] != nil
                }
                let readable = ids.allSatisfy {
                    fixtureItem(ctx, $0) != nil
                }
                let outOfList = ctx.library.memos
                    .count == memos0
                out.assertions = [
                    UITestAssertion(
                        name: "both_in_bin",
                        pass: inBin,
                        expected: "2 pending",
                        actual: inBin
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "bin_readable_full_set",
                        pass: readable,
                        expected: "all in full set",
                        actual: readable
                            ? "present" : "missing"),
                    UITestAssertion(
                        name: "list_back_to_baseline",
                        pass: outOfList,
                        expected: "\(memos0)",
                        actual:
                            "\(ctx.library.memos.count)"),
                ]
                out.ok = inBin && readable && outOfList
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore the NON-latest "
                    + "fixture via bridge tool"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard let target = ids.first(
                    where: { $0 != latest }) else {
                    out.ok = false
                    out.note = "no non-latest "
                        + "fixture available"
                    done(out)
                    return
                }
                ctx.scratch["recycleRestored"] = target
                // 基线哈希 = 建篇时记录值（待删态
                // 现算会含 deletedAt 键、与恢复后
                // 哈希不同域——delete_restore 景
                // docHash0 同口径）。
                let hash0 = (ctx.scratch["recycleHashes"]
                    as? [String: String])?[target] ?? ""
                switch BridgeWriteTools.restoreDeleted(
                        ["memoId": target,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restoreNonLatest"],
                        library: ctx.library) {
                case .success(let p):
                    let post = p["postDocHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == target }
                    let outOfBin = ctx.library
                        .pendingDeletions[target]
                        == nil
                    out.assertions = [
                        UITestAssertion(
                            name: "non_latest"
                                + "_restored",
                            pass: back && outOfBin,
                            expected: "back in list, "
                                + "out of bin",
                            actual: "back=\(back) "
                                + "out=\(outOfBin)"),
                        UITestAssertion(
                            name: "doc_hash_restored",
                            pass: post == hash0
                                && fixtureDocHash(
                                    ctx, target)
                                    == hash0,
                            expected: hash0,
                            actual: post),
                    ]
                    out.ok = back && outOfBin
                        && post == hash0
                case .failure(let e):
                    out.ok = false
                    out.note = "restore non-latest "
                        + "failed: \(e.code)（旧模型"
                        + "下此腿必回不支持错误码）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete restored "
                    + "fixture again") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let target =
                    ctx.scratch["recycleRestored"]
                    as? String ?? ""
                switch BridgeWriteTools.softDelete(
                    ["memoId": target,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":softAgain",
                     "expectedDocHash":
                        fixtureDocHash(ctx, target)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[target]
                        != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "back_in_bin",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (again) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                let ids = recycleBinIds(ctx)
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ids.allSatisfy {
                            ctx.library
                                .pendingDeletions[$0]
                                != nil
                            && fixtureItem(ctx, $0)
                                != nil
                        }
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "no_expiry_delete",
                            pass: ok,
                            expected: "all still in "
                                + "recycle bin",
                            actual: ok
                                ? "all pending"
                                : "something vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后仍有夹具"
                            + "消失（自动真删回潮）"
                            + "或登记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit both via recycle "
                    + "funnel + counts reconcile"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                for id in ids {
                    ctx.library.commitPendingDeletion(
                        id: id)
                }
                let allGone = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] == nil
                    && fixtureItem(ctx, $0) == nil
                }
                let memos0 =
                    ctx.scratch["recycleMemos0"]
                    as? Int ?? -2
                let all0 = ctx.scratch["recycleAll0"]
                    as? Int ?? -2
                let memosNow = ctx.library.memos.count
                let allNow = BridgeReadTools
                    .allMemos(ctx.library).count
                out.assertions = [
                    UITestAssertion(
                        name: "all_truly_deleted",
                        pass: allGone,
                        expected: "absent "
                            + "everywhere",
                        actual: allGone
                            ? "absent"
                            : "still present"),
                    UITestAssertion(
                        name: "counts_reconciled",
                        pass: memosNow == memos0
                            && allNow == all0,
                        expected: "memos=\(memos0) "
                            + "all=\(all0)",
                        actual: "memos=\(memosNow) "
                            + "all=\(allNow)"),
                ]
                out.ok = allGone
                    && memosNow == memos0
                    && allNow == all0
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "recycle_bin_roundtrip"
                        + "_verified",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── drag_semantic_reorder（write，夹具，
    // 方案 §2.2）──
    // 多块夹具（复用驱动多块模板，登记集共用）
    // → 移块内部同路两次（首块→尾、中间相邻
    // 两块互换）→ 库镜像回读块序逐字断言 → 关
    // 编辑器（保未在席）→ 导航通道重开 → 在席
    // 块序再回读 → 关编辑器。证据只载 id/type
    // 块序与 docHash 链；真实拾起/识别器不在
    // 本景证据面（grades 已声明 unknown）。

    private static func performMove(
        _ ctx: BridgeScenarioContext,
        keySuffix: String, blockId: String,
        toIndex: Int?, beforeBlockId: String?
    ) -> Result<[String: Any], BridgeToolError> {
        let id = ctx.scratch["fixtureId"]
            as? String ?? ""
        var args: [String: Any] = [
            "memoId": id,
            "idempotencyKey":
                "scenario:\(ctx.runId)"
                + ":\(keySuffix)",
            "expectedDocHash":
                fixtureDocHash(ctx, id),
            "blockId": blockId,
        ]
        if let toIndex { args["toIndex"] = toIndex }
        if let beforeBlockId {
            args["beforeBlockId"] = beforeBlockId
        }
        return BridgeWriteTools.moveBlock(
            args, library: ctx.library)
    }

    static func dragSemanticReorderSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("drag_semantic_reorder"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create multi-block fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .blocks,
                    suffix: "重排") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["initialOrder"] = order
                let types = Set(order.map {
                    $0["type"] as? String ?? ""
                })
                out.assertions = [
                    UITestAssertion(
                        name: "block_count_ge_4",
                        pass: order.count >= 4,
                        expected: ">=4",
                        actual: "\(order.count)"),
                    UITestAssertion(
                        name: "multi_type",
                        pass: types.count >= 4,
                        expected: ">=4 types",
                        actual: "\(types.count)"),
                ]
                out.ok = order.count >= 4
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "move first block to tail"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let ids = orderIds(
                    fixtureBlockOrder(ctx, id))
                var out = BridgeScenarioStepOutcome()
                guard ids.count >= 4 else {
                    out.ok = false
                    out.note = "fixture block "
                        + "count < 4"
                    done(out)
                    return
                }
                var expected = ids
                let first = expected.removeFirst()
                expected.append(first)
                switch performMove(
                    ctx, keySuffix: "move1",
                    blockId: first,
                    toIndex: ids.count - 1,
                    beforeBlockId: nil) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove1"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move1",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (first "
                        + "to tail) failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "swap middle pair"
            ) { ctx, done in
                let prev = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                var out = BridgeScenarioStepOutcome()
                guard prev.count >= 4 else {
                    out.ok = false
                    out.note = "no expected order "
                        + "from move 1"
                    done(out)
                    return
                }
                var expected = prev
                expected.swapAt(1, 2)
                // 把当前第 3 块移到第 2 块之前，
                // 即中间相邻两块互换（一次移动）。
                switch performMove(
                    ctx, keySuffix: "move2",
                    blockId: prev[2],
                    toIndex: nil,
                    beforeBlockId: prev[1]) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove2"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move2",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (swap) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "readback order matches "
                    + "after moves") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let expected = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["afterMovesOrder"] =
                    order
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "readback_order"
                            + "_matches",
                        pass: orderIds(order)
                            == expected,
                        expected: expected.joined(
                            separator: ","),
                        actual: orderIds(order)
                            .joined(separator: ",")),
                ]
                out.ok = orderIds(order) == expected
                done(out)
            },
            closeEditorStep(
                label: "ensure editor closed "
                    + "before reopen"),
            BridgeScenarioStep(
                kind: "callInternal",
                label: "reopen via navigation "
                    + "channel + seat readback"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let blocks = seat["blocks"]
                            as? [[String: Any]] ?? []
                        ctx.detail["reopenedOrder"] =
                            blocks
                        let expected = ctx.scratch[
                            "expectedOrder"]
                            as? [String] ?? []
                        let got = blocks.map {
                            $0["id"] as? String ?? ""
                        }
                        out.assertions = [
                            UITestAssertion(
                                name: "seat_order"
                                    + "_matches",
                                pass: got == expected,
                                expected: expected
                                    .joined(
                                        separator: ","),
                                actual: got.joined(
                                    separator: ",")),
                        ]
                        out.ok = got == expected
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "order_preserved",
                    "stages": ["initial",
                               "afterMoves",
                               "reopened"],
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

}
