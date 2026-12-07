// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 首页行动作/行删除场景族 ──
// 自 MomentBridgeUITestHome.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── home_list_actions（HOM-07/09/10 + HOM-17）──

enum UITestScenarioHomeActions {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            coverStep(),
            pinStep(),
            deleteUndoStep(),
        ]
    }

    /// 封面派生呈现（HOM-07）：图文行在位 +
    /// 封面 = 文档序首图（gallery 首项 fid）+
    /// 行卡圆角令牌回读（HOM-17，列表形态）。
    static func coverStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "cover derivation + radius") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { _ in
                let fid = UITestHomeSurfaces
                    .rowState(ctx.fixtureId,
                              "coverFileId")
                out.assertions.append(a(
                    "cover_is_first_image",
                    UITestHomeSurfaces.rowState(
                        ctx.fixtureId, "isImage")
                        == "true"
                        && fid
                            == UITestFixtureTemplate
                                .mediaFids.first,
                    "isImage + cover="
                    + (UITestFixtureTemplate
                        .mediaFids.first ?? ""),
                    "isImage="
                    + (UITestHomeSurfaces
                        .rowState(ctx.fixtureId,
                            "isImage") ?? "none")
                    + " cover=" + (fid ?? "none")))
                let form = UITestHomeSurfaces
                    .rowState(ctx.fixtureId, "form")
                if form == "list" {
                    out.assertions.append(a(
                        "row_radius_token",
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                "radius")
                            == "\(Radius.cardL)",
                        "\(Radius.cardL)",
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                "radius") ?? "none"))
                } else {
                    out.assertions.append(a(
                        "row_radius_token", true,
                        "grid form: skipped",
                        "form=\(form ?? "none")"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 置顶同体（HOM-09）：行面 pin 与左滑菜
    /// 单同一 togglePin；两回切换、模型回读。
    static func pinStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pin toggle roundtrip") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing"
                done(out)
                return
            }
            func pinnedModel() -> Bool {
                ctx.library.memos.first {
                    $0.id == ctx.fixtureId
                }?.pinned ?? false
            }
            let before = pinnedModel()
            row.actions["pin"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                pinnedModel() == !before
            } done: { ok in
                out.assertions.append(a(
                    "pin_flips", ok,
                    "pinned=\(!before)",
                    "pinned=\(pinnedModel())"))
                row.actions["pin"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    pinnedModel() == before
                } done: { ok2 in
                    out.assertions.append(a(
                        "pin_restores", ok2,
                        "pinned=\(before)",
                        "pinned=\(pinnedModel())"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 删除撤销链（HOM-10 UI 腿）：行面 delete
    /// （softRemove 同体）→ 撤销条在位（待删
    /// id）→ home.view undoDelete（Library
    /// .undoDeletion 同体）→ 行与模型恢复。
    static func deleteUndoStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "delete -> undo toast -> "
                + "restore") { ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId),
                  let home = ctx.surface(
                    "home.view") else {
                out.ok = false
                out.note = "row/home missing"
                done(out)
                return
            }
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "pendingDeletionId")
                    == ctx.fixtureId
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
            } done: { ok in
                out.assertions.append(a(
                    "pending_toast_state", ok,
                    "pendingDeletionId=fixture, "
                    + "row gone",
                    "pending="
                    + (ctx.state("home.view",
                        "pendingDeletionId")
                        ?? "none")))
                home.actions["undoDelete"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                              "pendingDeletionId")
                        == ""
                        && UITestHomeSurfaces
                            .rowEntry(ctx.fixtureId)
                            != nil
                        && ctx.library.memos
                            .contains {
                                $0.id
                                    == ctx.fixtureId
                            }
                } done: { ok2 in
                    out.assertions.append(a(
                        "undo_restores", ok2,
                        "row + memo back",
                        "pending="
                        + (ctx.state("home.view",
                            "pendingDeletionId")
                            ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}

// ── home_row_delete_sync（fix_single_delete_
// crash 单删呈现同步回归）──
// 2026-11-30 真机单删闪退的事故形态复刻与判
// 据：文本行（与事故同为文本子列行）经
// home.row delete 动作删除——该动作与左滑删
// 除钮共用 softRemove 漏斗（makeRowEntry 注
// 册面与左滑菜单同体，差异仅传入快照新旧、
// 身份键控后无语义差，量法论证见报告 §五）。
// 核心判据不是「模型删了」（delete_burst 已
// 锁），而是呈现同步完成：行注册摘除 + 注册
// 行集相对基线恰 −1（全集对账——事故中缺失
// 的正是这一趟 rows sync）；撤销恢复 +1 回
// 基线；再删直提后计数回基线。进程存活由场
// 景跑完本身证明。

enum UITestScenarioHomeRowDelete {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    /// 注册行集全集计数（home.row 条目数）。
    static func registryRowCount() -> Int {
        UITestRegistry.shared.all()
            .filter { $0.id == "home.row" }.count
    }

    static func steps() -> [UITestStep] {
        [
            baselineStep(),
            deleteSyncStep(),
            undoStep(),
            deleteCommitStep(),
        ]
    }

    /// 基线：夹具行在位 + 注册行集计数留底
    /// （后续步以相对基线对账——折叠子列下注
    /// 册数 ≠ 可见数，恒等式只认增量）。
    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "baseline: fixture row + "
                + "registry count") { ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { ok in
                ctx.store["hrdRows0"] =
                    registryRowCount()
                ctx.store["hrdMemos0"] =
                    ctx.library.memos.count
                // 待删集基线全集（fix_delete_
                // crash_0981 场景量法修法）：开跑
                // 前可已有用户真实待删条目（软删
                // 后未处理即跑景的常态），撤销步
                // 的对账口径是「集回基线全集」而
                // 非「集为空」——旧判据 pending-
                // DeletionId=="" 隐含集空假设，
                // 2026-11-30 装机实跑被用户真实
                // 待删篇判红（行已回基线、pending
                // 读到用户篇），属量法缺陷、本步
                // 起相对化（判据意图不变：撤销后
                // 集与行集恰回开跑前状态）。
                ctx.store["hrdPending0"] =
                    Set(ctx.library.pendingDeletions
                        .keys)
                out.assertions.append(a(
                    "fixture_row_present", ok,
                    "home.row entry present",
                    ok ? "present" : "missing"))
                out.ok = ok
                done(out)
            }
        }
    }

    /// 删除 + 呈现同步判据（本景核心步）。
    static func deleteSyncStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "row delete -> presentation "
                + "sync completes") { ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing"
                done(out)
                return
            }
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.library
                    .pendingDeletions[ctx.fixtureId]
                    != nil
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
                    && registryRowCount()
                        == rows0 - 1
            } done: { ok in
                // pending 判据改集成员口径（fix_
                // delete_crash_0981 量法修法）：
                // home.view 的 pendingDeletionId
                // 是待删集 latest 派生——集内有
                // 更晚登记的用户篇时读不到夹具，
                // 与「夹具已登记」的意图脱钩；直
                // 查集成员才是本步的真判据。
                out.assertions.append(a(
                    "pending_set",
                    ctx.library
                        .pendingDeletions[ctx.fixtureId]
                        != nil,
                    "fixture in pending set",
                    "pending="
                    + (ctx.state("home.view",
                        "pendingDeletionId")
                        ?? "none")))
                out.assertions.append(a(
                    "row_unregistered",
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) == nil,
                    "row entry gone",
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) == nil
                        ? "gone" : "present"))
                out.assertions.append(a(
                    "registry_reconciled",
                    ok && registryRowCount()
                        == rows0 - 1,
                    "registry rows = baseline-1 "
                    + "(\(rows0 - 1))",
                    "rows=\(registryRowCount())"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 撤销恢复：行回位 + 注册行集回基线 +
    /// 待删集回基线全集。
    /// 驱动与判据的量法修法（fix_delete_crash_
    /// 0981）：旧形态经 home 面 undoDelete 动作
    /// 驱动——其本体 undoDeletion() 取待删集
    /// latest 派生，开跑前集内若有用户真实待删
    /// 篇且登记晚于夹具，撤销会落到用户篇头上
    /// （本景意图是恢复夹具，latest 只是旧窗单
    /// 槽时代的等价物、两态模型下不再等价）；
    /// 改直调恢复核心 restorePendingDeletion
    /// (id: fixtureId) 定向恢复——与回收页/桥
    /// 恢复同体。判据同步相对化：集回基线全集
    /// （hrdPending0）而非集空。
    static func undoStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "undo -> row + registry "
                + "restored") { ctx, done in
            var out = UITestStepOutcome()
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            let pending0 = ctx.store["hrdPending0"]
                as? Set<String> ?? []
            ctx.library.restorePendingDeletion(
                id: ctx.fixtureId)
            ctx.poll(timeoutMs: 5000) {
                Set(ctx.library.pendingDeletions
                    .keys) == pending0
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        != nil
                    && registryRowCount() == rows0
            } done: { ok in
                out.assertions.append(a(
                    "undo_restores", ok,
                    "row back + registry = "
                    + "baseline (\(rows0)) "
                    + "+ pending = baseline set",
                    "rows=\(registryRowCount()) "
                    + "pending="
                    + Set(ctx.library
                        .pendingDeletions.keys)
                        .sorted()
                        .joined(separator: ",")))
                out.ok = ok
                done(out)
            }
        }
    }

    /// 再删 + 直提真删：全集消失 + 计数回基
    /// 线（列表 = 基线 −1、注册行集同）。
    static func deleteCommitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "re-delete + direct commit "
                + "-> counts reconcile") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let row = UITestHomeSurfaces
                    .rowEntry(ctx.fixtureId) else {
                out.ok = false
                out.note = "fixture row missing "
                    + "for re-delete"
                done(out)
                return
            }
            let rows0 = ctx.store["hrdRows0"]
                as? Int ?? -1
            let memos0 = ctx.store["hrdMemos0"]
                as? Int ?? -1
            row.actions["delete"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.library
                    .pendingDeletions[ctx.fixtureId]
                    != nil
            } done: { armed in
                guard armed else {
                    out.ok = false
                    out.note = "re-delete did not "
                        + "register pending"
                    done(out)
                    return
                }
                ctx.library.commitPendingDeletion(
                    id: ctx.fixtureId)
                ctx.poll(timeoutMs: 5000) {
                    !BridgeReadTools
                        .allMemos(ctx.library)
                        .contains {
                            $0.id == ctx.fixtureId
                        }
                        && registryRowCount()
                            == rows0 - 1
                } done: { ok in
                    out.assertions.append(a(
                        "committed_gone", ok,
                        "absent everywhere",
                        ok ? "absent" : "present"))
                    out.assertions.append(a(
                        "counts_reconciled",
                        ctx.library.memos.count
                            == memos0 - 1
                            && registryRowCount()
                                == rows0 - 1,
                        "memos=\(memos0 - 1) "
                        + "rows=\(rows0 - 1)",
                        "memos="
                        + "\(ctx.library.memos.count)"
                        + " rows="
                        + "\(registryRowCount())"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}
#endif
