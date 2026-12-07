// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·写景族·回收页（自 MomentBridgeScenariosWrite.swift 第二轮拆分）──
// recycle_bin 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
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

}
#endif
