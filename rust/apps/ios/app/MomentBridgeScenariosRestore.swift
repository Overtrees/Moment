// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·快照恢复景族（自 MomentBridgeScenariosSnapshot.swift 拆分）──
// snapshot_restore_drill / snapshot_pending_window_restore / snapshot_deleted_rows_restore 三景的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── snapshot_restore_drill（ops，整场两
    // 段 + 用户指令 + armRestore 武装，夹具，
    // 方案 §2.2/§8 风险 3）──
    // 建夹具 → 本景自取快照（专用 takeSnapshot
    // 强制新取，不走会话复用——A 态必须恰为本
    // 景夹具建成后的库态，会话复用会把 A 错指
    // 到更早的快照）→ 软删夹具变更（hash B 须
    // ≠ A）→ 恢复守卫（当前哈希须恰为 B，快照
    // 后除本景外有任何变更即拒跑——恢复是全
    // 库替换语义，间隙里用户的真实编辑会被一
    // 并回滚）→ backup_restore_snapshot 内部
    // 同路恢复（目标 id 由引擎内定，不接受桥
    // 传 snapshotId，防恢复面变成任意回滚入
    // 口；工具内恢复前强制再快照即回滚路）→
    // 断言回到 A 态（哈希/计数/夹具回列表三
    // 面）→ 清理在恢复后的库上执行（引擎收尾
    // 链）。证据 = 快照清单 vs 对账表 + 三段哈
    // 希（A/B/恢复后）。

    static func snapshotRestoreDrillSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "快照")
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
                kind: "invokeService",
                label: "take snapshot of fixture "
                    + "state (hash A)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_restore_drill") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let hashA = ctx.library
                        .libraryHash()
                    ctx.scratch["hashA"] = hashA
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "libraryHash": hashA,
                        "memoCount":
                            record?.memoCount
                                ?? NSNull(),
                        "manifestHash":
                            record?.preHash ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil
                                && record?.preHash
                                    == hashA,
                            expected: hashA,
                            actual: record?.preHash
                                ?? "missing"),
                    ]
                    out.ok = record != nil
                        && record?.preHash == hashA
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "mutate fixture (soft "
                    + "delete, hash B)") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let hashA = ctx.scratch["hashA"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutate",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let hashB = ctx.library
                        .libraryHash()
                    ctx.scratch["hashB"] = hashB
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    ctx.detail["mutation"] = [
                        "libraryHash": hashB,
                        "pending": pending,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                        UITestAssertion(
                            name: "hash_b_differs_a",
                            pass: !hashB.isEmpty
                                && hashB != hashA,
                            expected: "!= A",
                            actual: hashB),
                    ]
                    out.ok = pending && hashB != hashA
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (mutate) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "restore guard: current "
                    + "hash is exactly B") { ctx, done in
                let hashB = ctx.scratch["hashB"]
                    as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "no_external_change",
                        pass: now == hashB,
                        expected: hashB,
                        actual: now),
                ]
                out.ok = now == hashB
                if now != hashB {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "快照后库有本景之外"
                        + "的变更，拒跑恢复（全库替"
                        + "换会一并回滚用户编辑）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "back to A") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let hashA = ctx.scratch["hashA"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount":
                            p["memoCount"]
                                ?? NSNull(),
                        "expectedMemoCount":
                            p["expectedMemoCount"]
                                ?? NSNull(),
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                        "hashA": hashA,
                        "hashB": ctx.scratch["hashB"]
                            ?? "",
                    ]
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -1
                    let expectCount = (p[
                        "expectedMemoCount"]
                        as? NSNumber)?.intValue ?? -2
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_back_to_a",
                            pass: postHash == hashA,
                            expected: hashA,
                            actual: postHash),
                        UITestAssertion(
                            name: "fixture_back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present" : "missing"),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == expectCount,
                            expected: "\(expectCount)",
                            actual: "\(postCount)"),
                    ]
                    out.ok = postHash == hashA && back
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "restore_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "hashA": ctx.scratch["hashA"]
                        ?? "",
                    "hashB": ctx.scratch["hashB"]
                        ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── snapshot_pending_window_restore
    // （ops，整场两段 + 用户指令 + armRestore
    // 武装，夹具，快照线缺陷二回归格）──
    // 夹具软删入回收集 → **集非空时**铸快照
    // （清单哈希的铸造时点恰在待删集非空时——
    // 缺陷二的触发条件）→ 经回收漏斗显式定删
    // → 恢复守卫（当前哈希须恰等于清单哈希：
    // 规范域下铸时与定删后同值；旧全行域下铸
    // 时含标记行、定删后不含，守卫先红）→ 内
    // 部同路恢复 → 断言恢复成功且哈希/计数与
    // 清单同域一致、夹具不复活（它从未进
    // ZIP）。feat_recycle_bin 改判：旧链的
    // 「等窗口过期真删」腿改为显式定删（到期
    // 机制退役），守卫的同域判据意图不变；景
    // id 沿用旧名（注册表身份与武装门集合不
    // 迁改，名中 window 为沿革词）。

    static func
        snapshotPendingWindowRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "窗恢")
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
                label: "soft delete fixture "
                    + "(enters recycle bin)"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutate",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (mutate) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "take snapshot with "
                    + "fixture in recycle bin") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_pending_"
                            + "window_restore") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    ctx.scratch["manifestHash"] =
                        record?.preHash ?? ""
                    ctx.scratch["manifestCount"] =
                        record?.memoCount ?? -1
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "manifestHash":
                            record?.preHash ?? "",
                        "manifestCount":
                            record?.memoCount
                                ?? NSNull(),
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil,
                            expected: "manifest entry",
                            actual: record != nil
                                ? "recorded" : "missing"),
                    ]
                    out.ok = record != nil
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit fixture via "
                    + "recycle funnel") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期真删；两态模型无到
                // 期，定删经回收漏斗显式提交，
                // 其后哈希守卫的同域判据不变。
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
                kind: "assert",
                label: "restore guard: current "
                    + "hash equals manifest hash"
            ) { ctx, done in
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "hash_stable_across"
                            + "_commit",
                        pass: now == manifestHash,
                        expected: manifestHash,
                        actual: now),
                ]
                out.ok = now == manifestHash
                if now != manifestHash {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "定删前后哈希不同"
                        + "域（清单哈希与活库哈希口"
                        + "径不一致），拒跑恢复"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "same domain") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let manifestCount =
                    ctx.scratch["manifestCount"]
                        as? Int ?? -1
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -2
                    let back = fixtureItem(ctx, id)
                        != nil
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount": postCount,
                        "manifestHash": manifestHash,
                        "manifestCount":
                            manifestCount,
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_matches"
                                + "_manifest",
                            pass: postHash
                                == manifestHash,
                            expected: manifestHash,
                            actual: postHash),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(postCount)"),
                        UITestAssertion(
                            name: "fixture_stays"
                                + "_deleted",
                            pass: !back,
                            expected: "absent "
                                + "everywhere",
                            actual: back
                                ? "present" : "absent"),
                    ]
                    out.ok = postHash == manifestHash
                        && postCount == manifestCount
                        && !back
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "pending_window_restore"
                        + "_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "manifestHash":
                        ctx.scratch["manifestHash"]
                        ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── snapshot_deleted_rows_restore
    // （ops，整场两段 + 用户指令 + armRestore
    // 武装，夹具，fix_snapshot_zip_domain 的运
    // 行腿 / 矩阵 DAT-07）──
    // 三夹具分三态：存活对照 / 软删留回收集 /
    // 软删后经回收漏斗显式定删——两删态齐备后
    // 铸快照，先做四方对账（zip 实测条目数 ≡
    // 清单计数 ≡ 当前活篇数：0.9.67 桥自办
    // drill 步 5 的红恰在此面——清单计数旧出
    // 应用镜像、与 zip 的 DB 面分叉），再内部
    // 同路恢复，断言已删两态均不复活（全集回
    // 读无行）、存活夹具仍在、哈希/计数与清单
    // 逐值一致。feat_recycle_bin 改判：hard
    // 夹具旧经「等窗口过期真删」入真删态，到
    // 期机制退役后改显式定删，三态与四方对账
    // 判据不变。

    static func
        snapshotDeletedRowsRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create three fixtures "
                    + "(keep / soft / hard)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let keep = createFixture(
                        ctx, kind: nil, suffix: "存活"),
                      let soft = createFixture(
                        ctx, kind: nil, suffix: "软删"),
                      let hard = createFixture(
                        ctx, kind: nil, suffix: "真删")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["keepId"] = keep
                ctx.scratch["softId"] = soft
                ctx.scratch["hardId"] = hard
                let allIn = ctx.fixtureGuard(keep)
                    && ctx.fixtureGuard(soft)
                    && ctx.fixtureGuard(hard)
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_registered",
                        pass: allIn,
                        expected: "all in fixture "
                            + "registry",
                        actual: allIn
                            ? "registered" : "missing"),
                ]
                out.ok = allIn
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete hard fixture "
                    + "(explicit commit next)"
            ) { ctx, done in
                let id = ctx.scratch["hardId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutateHard",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "hard_fixture"
                                + "_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (hard) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "hard fixture truly "
                    + "deleted via recycle funnel"
            ) { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期真删；现经回收漏斗显
                // 式定删，三态构造意图不变。
                let id = ctx.scratch["hardId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                ctx.library.commitPendingDeletion(
                    id: id)
                let gone = ctx.library
                    .pendingDeletions[id] == nil
                    && fixtureItem(ctx, id) == nil
                out.assertions = [
                    UITestAssertion(
                        name: "hard_deleted"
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
                kind: "callInternal",
                label: "soft delete soft fixture "
                    + "(stays in recycle bin)"
            ) { ctx, done in
                let id = ctx.scratch["softId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutateSoft",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "soft_fixture"
                                + "_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (soft) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "take snapshot + four-way "
                    + "count check") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_deleted_"
                            + "rows_restore") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    let zipCount = BridgeWriteSupport
                        .shared.snapshotZipMemoCount(
                            library: ctx.library,
                            id: snap) ?? -1
                    let activeCount = BridgeReadTools
                        .allMemos(ctx.library)
                        .filter {
                            $0.deletedAtMs == nil
                        }.count
                    let manifestCount =
                        record?.memoCount ?? -2
                    ctx.scratch["manifestHash"] =
                        record?.preHash ?? ""
                    ctx.scratch["manifestCount"] =
                        manifestCount
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "manifestHash":
                            record?.preHash ?? "",
                        "manifestCount":
                            record?.memoCount
                                ?? NSNull(),
                        "zipCount": zipCount,
                        "activeCount": activeCount,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil,
                            expected: "manifest entry",
                            actual: record != nil
                                ? "recorded"
                                : "missing"),
                        UITestAssertion(
                            name: "zip_count_matches"
                                + "_manifest",
                            pass: zipCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(zipCount)"),
                        UITestAssertion(
                            name: "active_count"
                                + "_matches_manifest",
                            pass: activeCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(activeCount)"),
                    ]
                    out.ok = record != nil
                        && zipCount == manifestCount
                        && activeCount == manifestCount
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "restore guard: current "
                    + "hash equals manifest hash"
            ) { ctx, done in
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "no_external_change",
                        pass: now == manifestHash,
                        expected: manifestHash,
                        actual: now),
                ]
                out.ok = now == manifestHash
                if now != manifestHash {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "快照后库有本景之外"
                        + "的变更，拒跑恢复（全库替"
                        + "换会一并回滚用户编辑）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "no revival") { ctx, done in
                let keep = ctx.scratch["keepId"]
                    as? String ?? ""
                let soft = ctx.scratch["softId"]
                    as? String ?? ""
                let hard = ctx.scratch["hardId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let manifestCount =
                    ctx.scratch["manifestCount"]
                        as? Int ?? -1
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -2
                    let softBack = fixtureItem(
                        ctx, soft) != nil
                    let hardBack = fixtureItem(
                        ctx, hard) != nil
                    let keepBack = ctx.library.memos
                        .contains { $0.id == keep }
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount": postCount,
                        "manifestHash": manifestHash,
                        "manifestCount":
                            manifestCount,
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_matches"
                                + "_manifest",
                            pass: postHash
                                == manifestHash,
                            expected: manifestHash,
                            actual: postHash),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(postCount)"),
                        UITestAssertion(
                            name: "soft_deleted"
                                + "_not_revived",
                            pass: !softBack,
                            expected: "absent "
                                + "everywhere",
                            actual: softBack
                                ? "present" : "absent"),
                        UITestAssertion(
                            name: "hard_deleted"
                                + "_not_revived",
                            pass: !hardBack,
                            expected: "absent "
                                + "everywhere",
                            actual: hardBack
                                ? "present" : "absent"),
                        UITestAssertion(
                            name: "keep_fixture"
                                + "_present",
                            pass: keepBack,
                            expected: "in memos",
                            actual: keepBack
                                ? "present" : "missing"),
                    ]
                    out.ok = postHash == manifestHash
                        && postCount == manifestCount
                        && !softBack && !hardBack
                        && keepBack
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "deleted_rows_restore"
                        + "_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "manifestHash":
                        ctx.scratch["manifestHash"]
                            ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }
}
#endif
