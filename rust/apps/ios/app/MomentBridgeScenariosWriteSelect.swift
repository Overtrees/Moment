// ── MCP 桥场景库·写景族·跨行选择（fix_editor_crossline_selection）──
// editor_selection_crossline 的 BridgeScenarios 扩展。
// 判读面分工：本景证状态机（选区门随编辑态翻转、编辑态内
// 程序化跨行选区不被任何代码收敛/钳制、拾起与落焦负对照
// 不回归）；真实手指的识别器仲裁不在本景证据面（grades 已
// 声明 unknown）——其判读靠选区门构造（非编辑块文本交互
// 根本不启动）+ EDIT sel/DRAG Diag 行在真实尝试中的对位。

import Foundation
import UIKit

extension BridgeScenarios {

    /// 在席编辑器与目标块文本视图（主队列读面）：
    /// 编辑器不在席/块视图未注册回 nil，步据此
    /// 如实失败、不假成功。
    private static func seatedTV(
        _ blockId: String) -> (EditorModel, EditorTextView)? {
        guard let ed = EditorSeatRegistry.shared
                .currentEditor,
              let tv = ed.tvForBlock(blockId)
        else { return nil }
        return (ed, tv)
    }

    /// EDIT sel gate 记行在位判读（Diag 今日环）：
    /// 门翻转的因果证据在记行面，不以状态回读
    /// 代替（状态可由其他路径同值、记行证路径）。
    private static func gateLineSeen(
        _ blockId: String, on: Bool) -> Bool {
        DiagLog.shared.loadIfNeeded()
        let want = "EDIT sel gate \(blockId) "
            + (on ? "on" : "off")
        return DiagLog.shared.today.contains {
            $0.text.contains(want)
        }
    }

    /// EDIT sel 行跨度最大值（Diag 今日环内本块
    /// 全部 span 行）：无行回 -1。
    private static func selSpanMax(
        _ blockId: String) -> Int {
        DiagLog.shared.loadIfNeeded()
        var best = -1
        for e in DiagLog.shared.today {
            guard e.text.hasPrefix(
                "EDIT sel \(blockId) loc=")
            else { continue }
            guard let r = e.text.range(of: "lines=")
            else { continue }
            let parts = e.text[r.upperBound...]
                .split(separator: "-")
            guard parts.count == 2,
                  let a = Int(parts[0]),
                  let b = Int(parts[1])
            else { continue }
            best = max(best, b - a)
        }
        return best
    }

    static func editorSelectionCrosslineSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("editor_selection_crossline"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create longtext fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .longtext,
                    suffix: "跨行选择") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let order = fixtureBlockOrder(ctx, id)
                let paras = order.filter {
                    ($0["type"] as? String)
                        == "paragraph"
                }
                guard paras.count >= 2,
                      let longId = paras[0]["id"]
                        as? String,
                      let shortId = paras[1]["id"]
                        as? String else {
                    out.ok = false
                    out.note = "longtext fixture "
                        + "shape drifted"
                    done(out)
                    return
                }
                ctx.scratch["longId"] = longId
                ctx.scratch["shortId"] = shortId
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_paragraphs",
                        pass: true,
                        expected: "2 paragraphs",
                        actual: "\(paras.count)"),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open fixture in editor"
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
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "gate invariant before focus"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                ctx.poll(timeoutMs: 5_000) {
                    seatedTV(longId) != nil
                } done: { presented in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard presented,
                          let (ed, tv) = seatedTV(longId)
                    else {
                        out.ok = false
                        out.note = "long block text "
                            + "view not registered"
                        done(out)
                        return
                    }
                    // 门不变量（与初始编辑态无关
                    // 恒成立）：可选性与「本块可受
                    // 焦」逐值同值——就绪谓词单点
                    // selGateWanted（编辑中/聚焦意
                    // 图在位/初始认领目标三项；
                    // fix_editor_body_tap_focus
                    // 起意图项入谓词：SEL238 初版
                    // 只认编辑态、落焦投递恒落在
                    // 关门目标上被吞，0.9.114 定
                    // 因）。初始落焦认领若已开门，
                    // 读数同为开。
                    let want = BlockTextView
                        .selGateWanted(ed,
                                       blockId: longId)
                    let editingNow = ed.editingBlockId
                        ?? "none"
                    out.assertions = [
                        UITestAssertion(
                            name: "gate_matches_editing",
                            pass: tv.isSelectable
                                == want,
                            expected: "selectable="
                                + "\(want)",
                            actual: "selectable="
                                + "\(tv.isSelectable) "
                                + "editing="
                                + editingNow),
                    ]
                    out.ok = tv.isSelectable == want
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "focus long block, gate opens"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(longId,
                                caretEnd: false) else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, tv) = seatedTV(
                        longId) else { return false }
                    return ed.editingBlockId
                        == longId
                        && tv.isFirstResponder
                        && tv.isSelectable
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let line = gateLineSeen(
                        longId, on: true)
                    out.assertions = [
                        UITestAssertion(
                            name: "editing_and_gate_on",
                            pass: ok,
                            expected: "editing + "
                                + "firstResponder + "
                                + "selectable",
                            actual: ok ? "all true"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "gate_on_diag_line",
                            pass: line,
                            expected: "EDIT sel gate "
                                + "on line",
                            actual: line ? "seen"
                                : "missing"),
                    ]
                    out.ok = ok && line
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "cross-line selection holds"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                guard let (ed, tv) = seatedTV(longId)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "text view gone"
                    done(out)
                    return
                }
                let lines = ed.lineBoxes(tv)
                guard lines.count >= 3 else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "fixture premise "
                        + "failed: only "
                        + "\(lines.count) lines"
                    done(out)
                    return
                }
                // 选区 = 首行首 → 第三行尾（构造
                // 跨 3 视觉行）：投递后隔 0.8s 回
                // 读——期间更新轮/记行/高亮刷新全
                // 部跑过，选区逐值不变且行跨度
                // ≥2 才算「无代码收敛/钳制」。
                let target = NSRange(
                    location: lines[0].range.location,
                    length: lines[2].range.location
                        + lines[2].range.length
                        - lines[0].range.location)
                tv.selectedRange = target
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    var out =
                        BridgeScenarioStepOutcome()
                    let now = tv.selectedRange
                    let span = selSpanMax(longId)
                    out.assertions = [
                        UITestAssertion(
                            name: "selection_unchanged",
                            pass: now == target,
                            expected: "\(target)",
                            actual: "\(now)"),
                        UITestAssertion(
                            name: "sel_diag_span_ge2",
                            pass: span >= 2,
                            expected: "lines span "
                                + ">= 2",
                            actual: "max span "
                                + "\(span)"),
                    ]
                    out.ok = now == target
                        && span >= 2
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "focus moves away, gate closes"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                let shortId = ctx.scratch["shortId"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(shortId,
                                caretEnd: false) else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, tv) = seatedTV(
                        longId) else { return false }
                    return ed.editingBlockId
                        == shortId
                        && !tv.isSelectable
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let line = gateLineSeen(
                        longId, on: false)
                    out.assertions = [
                        UITestAssertion(
                            name: "gate_closed_on_blur",
                            pass: ok,
                            expected: "editing moved "
                                + "+ selectable off",
                            actual: ok ? "closed"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "gate_off_diag_line",
                            pass: line,
                            expected: "EDIT sel gate "
                                + "off line",
                            actual: line ? "seen"
                                : "missing"),
                    ]
                    out.ok = ok && line
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "pickup negative control"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                // 负对照一：落焦迁移后非编辑长段
                // 经行面驱动拾起（与手指同入口）
                // 仍成立——选区门未伤拾起分工。
                guard surfaceInvoke(
                    "editor.blockRow",
                    instance: longId,
                    action: "pickup") else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "blockRow surface "
                        + "missing"
                    done(out)
                    return
                }
                var out = BridgeScenarioStepOutcome()
                let picked = EditorSeatRegistry
                    .shared.currentEditor?
                    .draggingId == longId
                _ = surfaceInvoke(
                    "editor.blockRow",
                    instance: longId,
                    action: "cancel")
                let cleared = EditorSeatRegistry
                    .shared.currentEditor?
                    .draggingId == nil
                out.assertions = [
                    UITestAssertion(
                        name: "pickup_still_arms",
                        pass: picked,
                        expected: "draggingId=long",
                        actual: picked ? "picked"
                            : "not picked"),
                    UITestAssertion(
                        name: "pickup_cancel_clears",
                        pass: cleared,
                        expected: "draggingId=nil",
                        actual: cleared ? "cleared"
                            : "stuck"),
                ]
                out.ok = picked && cleared
                done(out)
            },
            closeEditorStep(
                label: "close editor"),
        ]
    }
}
