// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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

    // ── multiselect_export（write；
    // impl_list_multiselect）──
    // 两夹具经 home.row 动作进入多选并勾选
    // （视图态回读：multiActive/multiCount/
    // 行 multiSelected——交互态核对面）→
    // ZIP（MD）导出：清单逐项对账（条目名 =
    // ExportFormat.fileName 单点、序 = 库序）
    // → 合并 HTML：经同链构建器回读断言逐篇
    // section 在位/顺序/分段底色各自在位。
    // 夹具由收尾链清理（本场不删夹具）。

    static func multiselectExportSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("multiselect_export"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create two fixtures"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let a = createFixture(
                        ctx, kind: nil, suffix: "多选甲"),
                      let b = createFixture(
                        ctx, kind: nil, suffix: "多选乙")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["multiA"] = a
                ctx.scratch["multiB"] = b
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_registered",
                        pass: ctx.fixtureGuard(a)
                            && ctx.fixtureGuard(b),
                        expected: "both in registry",
                        actual: "\(a),\(b)"),
                ]
                out.ok = ctx.fixtureGuard(a)
                    && ctx.fixtureGuard(b)
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "enter multiselect + toggle "
                    + "second fixture (surface)"
            ) { ctx, done in
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                DispatchQueue.main.async {
                    var out = BridgeScenarioStepOutcome()
                    // 行查找走折叠感知口径（fix_
                    // scenario_row_lookup）：夹具
                    // 落折叠位时先经子列展开补齐
                    // 呈现、再调行动作。
                    surfaceInvokeRows(
                        ctx, memoIds: [a, b],
                        action: "multiSelect") {
                        results in
                        let entered = results.first
                            ?? false
                        // 呈现注册刷新一拍后回读
                        // 视图态。
                        DispatchQueue.main.asyncAfter(
                            deadline: .now()
                                + 0.35) {
                            let active =
                                surfaceState(
                                    "home.view",
                                    instance: "-",
                                    key: "multiActive")
                            let count =
                                surfaceState(
                                    "home.view",
                                    instance: "-",
                                    key: "multiCount")
                            let selA =
                                surfaceState(
                                    "home.row",
                                    instance: a,
                                    key: "multiSelected")
                            let selB =
                                surfaceState(
                                    "home.row",
                                    instance: b,
                                    key: "multiSelected")
                            out.assertions = [
                                UITestAssertion(
                                    name: "row_entry_found",
                                    pass: entered,
                                    expected: "home.row in "
                                        + "registry",
                                    actual: entered
                                        ? "found" : "missing"),
                                UITestAssertion(
                                    name: "multi_active",
                                    pass: active == "true",
                                    expected: "true",
                                    actual: active),
                                UITestAssertion(
                                    name: "multi_count_2",
                                    pass: count == "2",
                                    expected: "2",
                                    actual: count),
                                UITestAssertion(
                                    name: "row_a_selected",
                                    pass: selA == "true",
                                    expected: "true",
                                    actual: selA),
                                UITestAssertion(
                                    name: "row_b_selected",
                                    pass: selB == "true",
                                    expected: "true",
                                    actual: selB),
                            ]
                            out.ok = entered
                                && active == "true"
                                && count == "2"
                                && selA == "true"
                                && selB == "true"
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "export zip (md) + manifest "
                    + "reconcile") { ctx, done in
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                DispatchQueue.main.async {
                    var out = BridgeScenarioStepOutcome()
                    let invoked = surfaceInvoke(
                        "home.view", instance: "-",
                        action: "multiExportZip")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.35) {
                        // 期望清单：库序（呈现序）
                        // × fileName 单点，与管线同
                        // 派生——名或序任一漂移即红。
                        let ordered = ctx.library
                            .memos.filter {
                                $0.id == a || $0.id == b
                            }
                        let expected = MultiExportCore
                            .dedupeFileNames(
                                ordered.map {
                                    ExportFormat.fileName(
                                        title: $0.title,
                                        ext: "md")
                                })
                        let manifest = surfaceState(
                            "home.view", instance: "-",
                            key: "multiManifest")
                        let actual = manifest.isEmpty
                            ? [] : manifest.split(
                                separator: ",")
                                .map(String.init)
                        let active = surfaceState(
                            "home.view", instance: "-",
                            key: "multiActive")
                        out.assertions = [
                            UITestAssertion(
                                name: "export_invoked",
                                pass: invoked,
                                expected: "action found",
                                actual: invoked
                                    ? "ok" : "missing"),
                            UITestAssertion(
                                name: "zip_manifest_exact",
                                pass: actual == expected,
                                expected: expected
                                    .joined(
                                        separator: ","),
                                actual: manifest),
                            UITestAssertion(
                                name: "multi_exited",
                                pass: active == "false",
                                expected: "false",
                                actual: active),
                        ]
                        out.ok = invoked
                            && actual == expected
                            && active == "false"
                        done(out)
                    }
                }
            },
            exportProgressStep(),
            BridgeScenarioStep(
                kind: "assert",
                label: "merged html sections carry "
                    + "per-memo background") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                let ordered = ctx.library.memos.filter {
                    $0.id == a || $0.id == b
                }
                let ctxs = ordered.map {
                    ExportContextBuilder.build(
                        memo: $0, library: ctx.library)
                }
                let html = ExportHtml.mergedDocument(
                    ctxs: ctxs, pageBreaks: false)
                let sectionCount = html.components(
                    separatedBy: "<section class="
                        + "\"moment-export-section\"")
                    .count - 1
                // 逐篇分段对账：按 section 切片，
                // 每片须含本篇标题与本篇底色。
                let slices = html.components(
                    separatedBy: "<section class="
                        + "\"moment-export-section\"")
                    .dropFirst()
                var perSection = slices.count == 2
                if perSection {
                    for (slice, c) in zip(
                        Array(slices), ctxs) {
                        if !slice.contains(
                                "background-color:"
                                + c.pageBgCSS)
                            || !slice.contains(
                                c.displayTitle) {
                            perSection = false
                        }
                    }
                }
                out.assertions = [
                    UITestAssertion(
                        name: "two_sections",
                        pass: sectionCount == 2,
                        expected: "2",
                        actual: "\(sectionCount)"),
                    UITestAssertion(
                        name: "section_bg_and_title",
                        pass: perSection,
                        expected: "each section has "
                            + "own bg + title",
                        actual: perSection
                            ? "ok" : "mismatch"),
                ]
                out.ok = sectionCount == 2 && perSection
                done(out)
            },
        ]
    }

}
#endif
