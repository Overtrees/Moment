// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 驱动执行机（UITestDriver extension） ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核见 MomentBridgeUITestDriver.swift。

import Foundation
import SwiftUI
import UIKit

extension UITestDriver {
    /// 场景前置（方案 §5.1）：先快照（失败即中
    /// 止），记创建前库哈希，再由 App 内
    /// Library.create() 建夹具篇（内置模板、不
    /// 经中继、不经 notes_create 工具面）。
    func setup(job: UITestJob,
                       library: Library,
                       def: UITestScenarioDef) {
        switch BridgeWriteSupport.shared
            .takeSnapshot(
                library: library,
                reason: "uitest_run") {
        case .failure:
            finish(job: job, ctx: nil,
                   failedStep: nil,
                   code: "snapshot_failed",
                   unrestored: [])
            return
        case .success(let snapId):
            let preHash = library.libraryHash()
            let item = library.create()
            guard library.memos.contains(
                where: { $0.id == item.id }) else {
                finish(job: job, ctx: nil,
                       failedStep: nil,
                       code: "library_unavailable",
                       unrestored: [])
                return
            }
            UITestFixture.register(item.id)
            let hash4 = String(job.runId
                .prefix(4))
            var titled = item
            titled.title = UITestFixture.titleMark
                + hash4 + "短"
            // 夹具形态（目录声明）：非 title 形
            // 态以模板块集替换 create() 的单空段
            // 后同路 persist（写面仍只夹具自篇）。
            let built = UITestFixtureTemplate
                .build(def.fixture)
            if let built {
                titled.blocks = built.blocks
            }
            library.persist(titled)
            // 媒体夹具（EDT-60/61）：纯色图字节经
            // Library 正式写面落附件库（与选图入
            // 口同路），场景以 tone 判图身份；字
            // 节留存与 app 既有「只摘引用」口径
            // 同，不另清理。
            if def.fixture == .media
                || def.fixture == .mediaOpen
                || def.fixture == .tapMatrix {
                for (fid, rgb) in zip(
                    UITestFixtureTemplate.mediaFids,
                    UITestFixtureTemplate.mediaColors) {
                    guard let png =
                        UITestFixtureTemplate.solidPNG(
                            rgb.0, rgb.1, rgb.2)
                    else { continue }
                    let okPut = library.putAttachment(
                        fid, png, name: fid + ".png")
                    DiagLog.shared.log(.info,
                        "UITEST fixture media "
                        + "fid=\(fid) "
                        + "put=\(okPut ? 1 : 0)")
                }
            }
            // 大图集夹具（EDT-67）：12 张大图同
            // 路落库（图面 2048×1536、整集解码
            // 成本溢出共享缓存上限，见夹具注）。
            if def.fixture == .mediaBig {
                for (fid, rgb) in zip(
                    UITestFixtureTemplate.bigFids,
                    UITestFixtureTemplate.bigColors) {
                    guard let png =
                        UITestFixtureTemplate.bigPNG(
                            rgb.0, rgb.1, rgb.2)
                    else { continue }
                    let okPut = library.putAttachment(
                        fid, png, name: fid + ".png")
                    DiagLog.shared.log(.info,
                        "UITEST fixture media "
                        + "fid=\(fid) "
                        + "put=\(okPut ? 1 : 0)")
                }
            }
            DiagLog.shared.log(.info,
                "UITEST fixture create id=\(item.id)")
            job.fixtureInfo = [
                "memoId": item.id,
                "preLibraryHash": preHash,
                "snapshotId": snapId,
            ]
            let ctx = UITestRunContext(
                runId: job.runId, library: library,
                fixtureId: item.id,
                preLibraryHash: preHash,
                hash4: hash4)
            if let built {
                ctx.store["blockIdByType"] =
                    built.byType
                ctx.store["blockTypes"] =
                    built.types
                ctx.store["paragraphIds"] =
                    built.blocks.filter {
                        $0.type == "paragraph"
                    }.map { $0.id }
            }
            runSteps(job: job, ctx: ctx,
                     steps: def.steps(),
                     index: 0, failedStep: nil)
        }
    }

    /// 串行步进：每步后让出 runloop 再续（引擎
    /// 与步进都在主队列，async 续跑不长占主线
    /// 程）。步失败即停步转收尾（复原链在
    /// finish 内）。
    private func runSteps(
        job: UITestJob, ctx: UITestRunContext,
        steps: [UITestStep], index: Int,
        failedStep: Int?) {
        // failedStep 自 fix_math_display_link 起
        // 为「首败步」累计值：continueOnFailure
        // 步失败后由此带入后续步、终局仍以它收
        // step_failed；非续跑步失败仍在完成回调
        // 内即时收尾（旧语义）。
        guard index < steps.count else {
            finish(job: job, ctx: ctx,
                   failedStep: failedStep,
                   code: nil, unrestored: nil)
            return
        }
        if ctx.drifted() || ctx.timedOut {
            finish(job: job, ctx: ctx,
                   failedStep: failedStep ?? index + 1,
                   code: nil, unrestored: nil)
            return
        }
        let step = steps[index]
        ctx.stepStart = Date()
        ctx.actionStart = nil
        let t0 = Date()
        step.body(ctx) { outcome in
            let ms = Int(Date()
                .timeIntervalSince(t0) * 1000)
            var record: [String: Any] = [
                "n": index + 1,
                "kind": step.kind,
                "label": step.label,
                "waitMs": ms,
                "ok": outcome.ok,
                "assertions": outcome.assertions
                    .map { $0.dict },
                "diag": ctx.windowEntries()
                    .filter { e in
                        e.text.hasPrefix("EDIT ")
                            || e.text.hasPrefix(
                                "MATH ")
                            || e.text.hasPrefix(
                                "MD ")
                            || e.text.hasPrefix(
                                "UITEST ")
                            || e.text.hasPrefix(
                                "TRANSITION ")
                            || e.text.hasPrefix(
                                "BRIDGE nav")
                            || e.text.hasPrefix(
                                "BRIDGE seat")
                            || e.text.hasPrefix(
                                "SLASH ")
                            || e.text.hasPrefix(
                                "SCROLL ")
                    }
                    .map { $0.line },
            ]
            if let note = outcome.note {
                record["note"] = note
            }
            job.stepRecords.append(record)
            for a in outcome.assertions where !a.pass {
                DiagLog.shared.log(.warn,
                    "UITEST assert fail "
                    + "name=\(a.name)")
            }
            DiagLog.shared.log(.info,
                "UITEST step n=\(index + 1) "
                + "kind=\(step.kind) "
                + "ok=\(outcome.ok ? 1 : 0) "
                + "ms=\(ms)")
            MomentLiveOps.shared.update(
                id: job.liveId, step: step.label,
                done: index + 1, total: steps.count)
            let firstFailed = failedStep
                ?? (outcome.ok ? nil : index + 1)
            DispatchQueue.main.async {
                if !outcome.ok && !step.continueOnFailure {
                    self.finish(
                        job: job, ctx: ctx,
                        failedStep: firstFailed,
                        code: nil, unrestored: nil)
                } else {
                    self.runSteps(
                        job: job, ctx: ctx, steps: steps,
                        index: index + 1,
                        failedStep: firstFailed)
                }
            }
        }
    }

    /// 收尾：任何非 ok 结束必须回到 run 前呈现
    /// 态——复原链（方案 §5.3）后做卫生对账；
    /// 结果码优先级：restore_failed >
    /// hygiene_failed > aborted_user_active >
    /// run_timeout > step_failed > ok。
    /// setup 阶段失败（ctx 为 nil）无呈现面可
    /// 复原，直接以给定码收尾。
    private func finish(
        job: UITestJob, ctx: UITestRunContext?,
        failedStep: Int?, code: String?,
        unrestored: [String]?) {
        // 桥实况调度钩子出口（与 run 受理点成
        // 对）：finish 是作业终局单点（两形态出
        // 口都在本函数内），工作区间到此为止。
        MomentLiveOps.shared.bridgeWorkEnded(
            success: code == "ok")
        guard let ctx else {
            job.code = code ?? "step_failed"
            job.status = "failed"
            job.finishedAt = Date()
            activeRunId = nil
            MomentLiveOps.shared.end(
                id: job.liveId, result: .failed,
                step: Lang.t("liveops.failed"))
            DiagLog.shared.log(.info,
                "UITEST run end "
                + "run=\(jobShort(job.runId)) "
                + "code=\(job.code)")
            return
        }
        restore(ctx: ctx) { unrestored in
            let postHash = ctx.library
                .libraryHash()
            let hashMatch = postHash
                == ctx.preLibraryHash
            DiagLog.shared.log(.info,
                "UITEST hygiene "
                + "hashMatch=\(hashMatch ? 1 : 0)")
            job.fixtureInfo["postLibraryHash"] =
                postHash
            job.fixtureInfo["cleaned"] =
                unrestored.isEmpty
            BridgeWriteSupport.shared
                .recordCompletion(
                    tool: "uitest_run",
                    idemKey: nil, idemHash: "",
                    payload: [
                        "targetId": ctx.fixtureId,
                        "preDocHash":
                            ctx.preLibraryHash,
                        "postDocHash": postHash,
                    ])
            let finalCode: String
            if !unrestored.isEmpty {
                finalCode = "restore_failed"
            } else if !hashMatch {
                finalCode = "hygiene_failed"
            } else if ctx.aborted {
                finalCode = "aborted_user_active"
            } else if ctx.timedOut {
                finalCode = "run_timeout"
            } else if failedStep != nil {
                finalCode = "step_failed"
            } else {
                finalCode = "ok"
            }
            job.code = finalCode
            job.status = finalCode == "ok"
                ? "done" : "failed"
            job.finishedAt = Date()
            self.activeRunId = nil
            MomentLiveOps.shared.end(
                id: job.liveId,
                result: finalCode == "ok" ? .ok : .failed,
                step: finalCode == "ok"
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
            DiagLog.shared.log(
                finalCode == "ok" ? .info : .warn,
                "UITEST run end "
                + "run=\(self.jobShort(job.runId)) "
                + "code=\(finalCode)")
        }
    }

    /// 复原链（方案 §5.3 固定序，状态驱动、可
    /// 重入）：① 标题会话按 Esc 口径还原草稿并
    /// 辞焦；② 关浮层；③ 驱动拾起态复位（U1
    /// 不进入拾起态，本步恒空转，U3 补）；④ 关
    /// 驱动打开的编辑器；⑤ 夹具清理（软删 +
    /// 立即真删 + 回读断言消失）。任一未复原项
    /// 记 error 行并回报清单——这是唯一允许带
    /// 着状态结束的情形，且必须向用户报告。
    private func restore(
        ctx: UITestRunContext,
        done: @escaping ([String]) -> Void) {
        var unrestored: [String] = []
        func mark(_ item: String) {
            unrestored.append(item)
            DiagLog.shared.log(.error,
                "UITEST restore failed "
                + "item=\(item)")
        }
        // ① 标题会话还原（仅当焦点在夹具标题
        // 上：escape 动作即 handleEscape 标题支
        // 的同一体）。
        if let cap = ctx.surface(
            "editor.titleCapsule"),
           cap.state["focused"]?() == "true" {
            cap.actions["escape"]?(nil)
        }
        // ② 关浮层（菜单）。
        if let menu = ctx.surface(
            "editor.menuPanel"),
           menu.state["open"]?() == "true" {
            menu.actions["close"]?(nil)
        }
        // ②′ 编辑器瞬态清零（U4a 补）：斜杠/链
        // 接表单/音乐输入三位是 EditorModel 的
        // 会话态，编辑器随夹具关闭即弃，但若关
        // 闭失败走孤儿兜底、三位会随编辑器副本
        // 残留——先清再关，关失败也不留半开面。
        if let ed = EditorSeatRegistry.shared
            .currentEditor,
           ed.item.id == ctx.fixtureId {
            ed.invalidateSlashSession(
                reason: "driverReset")
            ed.linkFormBlockId = nil
            ed.focusMusicId = nil
        }
        // ③ 驱动拾起态复位（U3 补实，矩阵 §6.2）：
        // 在席篇为夹具篇且仍有块被拾起时，经行面
        // cancel 同体复位（dragCancel → 模型
        // clearDragState 单点，与手势取消共用）；
        // 行面已随行卸载注销时以同一单点直清兜
        // 底，不另起复位口径。
        if let ed = EditorSeatRegistry.shared
            .currentEditor,
           ed.item.id == ctx.fixtureId,
           let did = ed.draggingId {
            if let row = UITestRegistry.shared.entry(
                id: "editor.blockRow", instance: did) {
                row.actions["cancel"]?(nil)
            }
            if ed.draggingId != nil {
                ed.clearDragState(for: did)
            }
        }
        // ④ 关编辑器（在席仍是夹具时）。
        let seat = EditorSeatRegistry.shared
        func cleanupFixture() {
            // ⑤ 夹具清理：先验登记集（结构守
            // 卫），再软删 + 立即真删。
            guard UITestFixture.isFixture(
                ctx.fixtureId) else {
                mark("fixture_guard")
                done(unrestored)
                return
            }
            let lib = ctx.library
            if let item = lib.memos.first(
                where: { $0.id == ctx.fixtureId }) {
                lib.removeSilently(item)
            }
            if lib.pendingDeletions[ctx.fixtureId]
                != nil {
                lib.commitPendingDeletion(
                    id: ctx.fixtureId)
            }
            let gone = !BridgeReadTools
                .allMemos(lib)
                .contains {
                    $0.id == ctx.fixtureId
                }
            if gone {
                UITestFixture.unregister(
                    ctx.fixtureId)
                DiagLog.shared.log(.info,
                    "UITEST fixture cleanup "
                    + "id=\(ctx.fixtureId)")
            } else {
                mark("fixture_delete")
            }
            done(unrestored)
        }
        if seat.currentMemoId == ctx.fixtureId {
            BridgeNavigationChannel.shared
                .requestClose { result in
                    if case .failure = result {
                        // 编辑器关不掉：在席编辑器
                        // 的下一次保存会复活夹具，
                        // 此刻删它反而留双份——记
                        // 未复原、跳过清理（残留由
                        // 孤儿扫描兜底报告）。
                        mark("editor_close")
                        done(unrestored)
                        return
                    }
                    ctx.expectSeat = false
                    cleanupFixture()
                }
        } else {
            if seat.currentMemoId != nil,
               ctx.expectSeat {
                // 在席已被用户换成他篇：驱动的编
                // 辑器已不在，夹具可径直清理（用
                // 户的编辑器不动）。
                ctx.expectSeat = false
            }
            cleanupFixture()
        }
    }
}

#endif
