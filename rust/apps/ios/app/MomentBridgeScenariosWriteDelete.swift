// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·写景族·删除族（自 MomentBridgeScenariosWrite.swift 第二轮拆分）──
// delete_burst / delete_restore 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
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

    // ── multiselect_delete（write；
    // impl_list_multiselect）──
    // 两夹具经 surface 进多选 → home.view
    // multiDelete 批量软删：待删登记逐篇在册、
    // 列表逐篇摘除、撤销组 = 两篇集合 → 整组
    // 撤销（restoreUndoToastGroup，与 toast
    // 撤销钮同一核心）：全量回列表 + docHash
    // 回读一致 → 再多选再批量删 → 回收漏斗
    // 定删（与 delete_restore 收尾同路）。

    static func multiselectDeleteSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("multiselect_delete"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create two fixtures"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let a = createFixture(
                        ctx, kind: nil, suffix: "多删甲"),
                      let b = createFixture(
                        ctx, kind: nil, suffix: "多删乙")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["multiA"] = a
                ctx.scratch["multiB"] = b
                ctx.scratch["hashA"] = fixtureDocHash(
                    ctx, a)
                ctx.scratch["hashB"] = fixtureDocHash(
                    ctx, b)
                out.ok = ctx.fixtureGuard(a)
                    && ctx.fixtureGuard(b)
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "select both + batch delete "
                    + "(surface)") { ctx, done in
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
                        action: "multiSelect") { _ in
                        let invoked = surfaceInvoke(
                            "home.view", instance: "-",
                            action: "multiDelete")
                        DispatchQueue.main.asyncAfter(
                            deadline: .now()
                                + 0.35) {
                            let lib = ctx.library
                            let pending = lib
                                .pendingDeletions[a]
                                    != nil
                                && lib
                                    .pendingDeletions[b]
                                    != nil
                            let absent = !lib.memos
                                .contains {
                                    $0.id == a
                                }
                                && !lib.memos
                                    .contains {
                                        $0.id == b
                                    }
                            let group = Set(
                                lib.undoToastGroup)
                                == Set([a, b])
                            let exited =
                                surfaceState(
                                    "home.view",
                                    instance: "-",
                                    key: "multiActive")
                                    == "false"
                            out.assertions = [
                                UITestAssertion(
                                    name: "delete_invoked",
                                    pass: invoked,
                                    expected: "action found",
                                    actual: invoked
                                        ? "ok" : "missing"),
                                UITestAssertion(
                                    name: "both_pending",
                                    pass: pending,
                                    expected: "both in "
                                        + "pending set",
                                    actual: pending
                                        ? "ok" : "missing"),
                                UITestAssertion(
                                    name: "both_absent_list",
                                    pass: absent,
                                    expected: "both out of "
                                        + "memos",
                                    actual: absent
                                        ? "ok" : "present"),
                                UITestAssertion(
                                    name: "undo_group_exact",
                                    pass: group,
                                    expected: "{a,b}",
                                    actual: lib
                                        .undoToastGroup
                                        .joined(
                                            separator: ",")),
                                UITestAssertion(
                                    name: "multi_exited",
                                    pass: exited,
                                    expected: "false",
                                    actual: exited
                                        ? "false" : "true"),
                            ]
                            out.ok = invoked && pending
                                && absent && group
                                && exited
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "undo group restore + hash "
                    + "verify") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                let restored = ctx.library
                    .restoreUndoToastGroup()
                let backA = ctx.library.memos
                    .contains { $0.id == a }
                let backB = ctx.library.memos
                    .contains { $0.id == b }
                let hashA = fixtureDocHash(ctx, a)
                let hashB = fixtureDocHash(ctx, b)
                let hashOk = hashA == (ctx.scratch[
                        "hashA"] as? String ?? "")
                    && hashB == (ctx.scratch[
                        "hashB"] as? String ?? "")
                let clean = ctx.library
                        .pendingDeletions[a] == nil
                    && ctx.library
                        .pendingDeletions[b] == nil
                    && ctx.library.undoToastGroup
                        .isEmpty
                out.assertions = [
                    UITestAssertion(
                        name: "restored_count_2",
                        pass: restored == 2,
                        expected: "2",
                        actual: "\(restored)"),
                    UITestAssertion(
                        name: "both_back_in_list",
                        pass: backA && backB,
                        expected: "both in memos",
                        actual: "a=\(backA) b=\(backB)"),
                    UITestAssertion(
                        name: "doc_hash_intact",
                        pass: hashOk,
                        expected: "hashes equal",
                        actual: hashOk
                            ? "ok" : "drift"),
                    UITestAssertion(
                        name: "pending_and_group_clean",
                        pass: clean,
                        expected: "no pending, "
                            + "empty group",
                        actual: clean
                            ? "ok" : "residue"),
                ]
                out.ok = restored == 2 && backA && backB
                    && hashOk && clean
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "re-select + batch delete + "
                    + "commit") { ctx, done in
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                DispatchQueue.main.async {
                    var out = BridgeScenarioStepOutcome()
                    // 恢复后夹具仍可能落折叠位：
                    // 同走折叠感知行查找（fix_
                    // scenario_row_lookup）。
                    surfaceInvokeRows(
                        ctx, memoIds: [a, b],
                        action: "multiSelect") { _ in
                        _ = surfaceInvoke(
                            "home.view", instance: "-",
                            action: "multiDelete")
                        DispatchQueue.main.asyncAfter(
                            deadline: .now()
                                + 0.35) {
                            ctx.library
                                .commitPendingDeletion(
                                    id: a)
                            ctx.library
                                .commitPendingDeletion(
                                    id: b)
                            let all = BridgeReadTools
                                .allMemos(ctx.library)
                            let gone = !all.contains {
                                    $0.id == a
                                } && !all.contains {
                                    $0.id == b
                                }
                            out.assertions = [
                                UITestAssertion(
                                    name: "both_committed_gone",
                                    pass: gone,
                                    expected: "absent from "
                                        + "full set",
                                    actual: gone
                                        ? "gone" : "present"),
                            ]
                            out.ok = gone
                            done(out)
                        }
                    }
                }
            },
        ]
    }

}
#endif
