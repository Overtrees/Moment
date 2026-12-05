// ── MCP 桥场景库·写景族·跨行选择跨空段步 ──
// （fix_selection_cross_empty_20261205）
// editor_selection_crossline 的步列组装单点：
// 基础步（MomentBridgeScenariosWriteSelect.
// swift 的 editorSelectionCrosslineBase）
// + 本文件跨空段交接步 + 关编辑器步。拆分动
// 因 = 体量锁 [216]（基础步文件已逼近上限），
// 步序与判读口径与同景单文件时恒等。
// 本景 xdrag 步的证据面：以合成窗口点经与识
// 别器 .changed 同一入口（EditorModel.
// selDragMoved）程序化驱动交接状态机，断言
// span 连续性/空段分段/复制文本逐字与终态三
// 形；真实手指拖动的触感与时序不在本面（景
// grades 的 gestureArbitration/touchFeel 恒
// unknown），终判归装机 Diag 对位（EDIT sel
// xdrag engage/focus/end 行与用户手势同窗）。

import Foundation
import UIKit

extension BridgeScenarios {

    /// 在席编辑器与目标块文本视图（与 Write-
    /// Select 的 seatedTV 同读法，本文件 private
    /// 自持——TapFocus 自带 diagHas 同先例）。
    private static func xdragSeatedTV(
        _ blockId: String) -> (EditorModel, EditorTextView)? {
        guard let ed = EditorSeatRegistry.shared
                .currentEditor,
              let tv = ed.tvForBlock(blockId)
        else { return nil }
        return (ed, tv)
    }

    /// Diag 今日环内字面前缀存在性（同 Write-
    /// Select 的 diagHas 读法）。
    private static func xdragDiagHas(
        _ prefix: String) -> Bool {
        DiagLog.shared.loadIfNeeded()
        return DiagLog.shared.today.contains {
            $0.text.hasPrefix(prefix)
        }
    }

    /// 跨行选择景步列组装单点（注册面调用名不
    /// 变）：基础步 + 跨空段步 + 关编辑器步。
    static func editorSelectionCrosslineSteps()
        -> [BridgeScenarioStep] {
        editorSelectionCrosslineBase()
            + editorSelectionCrosslineXDrag()
            + [closeEditorStep(label: "close editor")]
    }

    static func editorSelectionCrosslineXDrag()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "xdrag create selgap fixture"
            ) { ctx, done in
                // 跨空段交接判读台（fix_selection_
                // cross_empty_20261205）：块序 A—
                // E1（空）—C—E2（空）—E3（空）—D，
                // 与识别器共用 selDragMoved 入口程
                // 序化驱动（合成窗口点），证交接状
                // 态机/span/复制文本；真实手指拖动
                // 的终判仍归装机 Diag 对位（grades
                // gestureArbitration/touchFeel 维
                // 持 unknown 不变）。
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .selGap,
                    suffix: "跨空段选择") else {
                    out.ok = false
                    out.note = "selgap fixture "
                        + "create did not land"
                    done(out)
                    return
                }
                ctx.scratch["gapFixtureId"] = id
                let order = fixtureBlockOrder(ctx, id)
                let paras = order.filter {
                    ($0["type"] as? String)
                        == "paragraph"
                }
                guard paras.count == 6,
                      let aId = paras[0]["id"] as? String,
                      let e1Id = paras[1]["id"] as? String,
                      let cId = paras[2]["id"] as? String,
                      let e2Id = paras[3]["id"] as? String,
                      let e3Id = paras[4]["id"] as? String,
                      let dId = paras[5]["id"] as? String
                else {
                    out.ok = false
                    out.note = "selgap fixture "
                        + "shape drifted: "
                        + "\(paras.count) paragraphs"
                    done(out)
                    return
                }
                ctx.scratch["gapA"] = aId
                ctx.scratch["gapE1"] = e1Id
                ctx.scratch["gapC"] = cId
                ctx.scratch["gapE2"] = e2Id
                ctx.scratch["gapE3"] = e3Id
                ctx.scratch["gapD"] = dId
                out.assertions = [
                    UITestAssertion(
                        name: "selgap_six_blocks",
                        pass: true,
                        expected: "6 paragraphs "
                            + "A/E1/C/E2/E3/D",
                        actual: "\(paras.count)"),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "xdrag open selgap fixture"
            ) { ctx, done in
                let id = ctx.scratch["gapFixtureId"]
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
                                name: "selgap_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "selgap open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "xdrag cross single empty into C"
            ) { ctx, done in
                let aId = ctx.scratch["gapA"]
                    as? String ?? ""
                let e1Id = ctx.scratch["gapE1"]
                    as? String ?? ""
                let cId = ctx.scratch["gapC"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(aId, caretEnd: false)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock(A) refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, tv) = xdragSeatedTV(aId)
                    else { return false }
                    return ed.editingBlockId == aId
                        && tv.isFirstResponder
                } done: { seated in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard seated,
                          let (ed, atv) = xdragSeatedTV(aId),
                          let (_, ctv) = xdragSeatedTV(cId)
                    else {
                        out.ok = false
                        out.note = "A/C text views "
                            + "not registered"
                        done(out)
                        return
                    }
                    // 原生选区种子（2 起 5 字）+
                    // 合成点落 C 首行——与识别器
                    // .changed 同入口同参（窗口点 +
                    // 活动端推定回读）。
                    atv.selectedRange = NSRange(
                        location: 2, length: 5)
                    let cf = ctv.convert(
                        ctv.bounds, to: nil)
                    let point = CGPoint(
                        x: cf.midX, y: cf.minY + 4)
                    ed.selDragMoved(
                        tv: atv, originId: aId,
                        focusAtEndHint:
                            atv.xselFocusAtEnd,
                        point: point)
                    let xs = ed.xsel
                    let textA = ed.blocks.first(
                        where: { $0.id == aId })?.text
                        ?? ""
                    let textC = ed.blocks.first(
                        where: { $0.id == cId })?.text
                        ?? ""
                    let segA = ed.xselSegment(
                        forBlockId: aId)
                    let segE1 = ed.xselSegment(
                        forBlockId: e1Id)
                    // 期望复制文本：A 尾（2→末）+
                    // 空段空串 + C 首行命中前缀，
                    // 逐单元 "\n\n" join——不多一
                    // 个分隔、不吞一字（负对照）。
                    var expected: String? = nil
                    if let xs {
                        let aTail = (textA as NSString)
                            .substring(from: 2)
                        let cHead = (textC as NSString)
                            .substring(to: xs.focusOff)
                        expected = aTail + "\n\n"
                            + "" + "\n\n" + cHead
                    }
                    let clip = ed.xselClipboardText()
                    out.assertions = [
                        UITestAssertion(
                            name: "xdrag_session_engaged",
                            pass: ed.selDrag != nil,
                            expected: "session live",
                            actual: ed.selDrag != nil
                                ? "live" : "none"),
                        UITestAssertion(
                            name: "xdrag_span_anchor_A2",
                            pass: xs?.anchorId == aId
                                && xs?.anchorOff == 2,
                            expected: "anchor A@2",
                            actual: xs.map {
                                "\($0.anchorId)"
                                + "@\($0.anchorOff)"
                            } ?? "no xsel"),
                        UITestAssertion(
                            name: "xdrag_focus_in_C",
                            pass: xs?.focusId == cId,
                            expected: "focus in C",
                            actual: xs?.focusId
                                ?? "no xsel"),
                        UITestAssertion(
                            name: "xdrag_A_segment_tail",
                            pass: segA?.from == 2
                                && segA?.to
                                    == textA.utf16.count,
                            expected: "(2, lenA)",
                            actual: segA.map {
                                "(\($0.from),"
                                + "\($0.to))"
                            } ?? "nil"),
                        UITestAssertion(
                            name: "xdrag_empty_segment_zero",
                            pass: segE1?.from == 0
                                && segE1?.to == 0,
                            expected: "(0, 0) present",
                            actual: segE1.map {
                                "(\($0.from),"
                                + "\($0.to))"
                            } ?? "nil"),
                        UITestAssertion(
                            name: "xdrag_clipboard_exact",
                            pass: clip != nil
                                && clip == expected,
                            expected: expected
                                ?? "unbuilt",
                            actual: clip ?? "nil"),
                        UITestAssertion(
                            name: "xdrag_engage_logged",
                            pass: xdragDiagHas(
                                "EDIT sel xdrag "
                                + "engage \(aId)"),
                            expected: "engage line",
                            actual: xdragDiagHas(
                                "EDIT sel xdrag "
                                + "engage \(aId)")
                                ? "logged" : "missing"),
                        UITestAssertion(
                            name: "xdrag_focus_logged",
                            pass: xdragDiagHas(
                                "EDIT sel xdrag "
                                + "focus \(cId)@"),
                            expected: "focus line "
                                + "into C",
                            actual: xdragDiagHas(
                                "EDIT sel xdrag "
                                + "focus \(cId)@")
                                ? "logged" : "missing"),
                    ]
                    out.ok = out.assertions.allSatisfy {
                        $0.pass
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "xdrag focus lands on empty block"
            ) { ctx, done in
                let aId = ctx.scratch["gapA"]
                    as? String ?? ""
                let e1Id = ctx.scratch["gapE1"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                guard let (ed, atv) = xdragSeatedTV(aId),
                      let (_, etv) = xdragSeatedTV(e1Id),
                      ed.selDrag != nil
                else {
                    out.ok = false
                    out.note = "session or views gone"
                    done(out)
                    return
                }
                // 合成点落空段行面正中：焦点须恰
                // 为空段零位、span 仍连续（选区
                // 终点 = 空段本身的形态）。
                let ef = etv.convert(etv.bounds,
                                     to: nil)
                ed.selDragMoved(
                    tv: atv, originId: aId,
                    focusAtEndHint: atv.xselFocusAtEnd,
                    point: CGPoint(x: ef.midX,
                                   y: ef.midY))
                let xs = ed.xsel
                let textA = ed.blocks.first(
                    where: { $0.id == aId })?.text ?? ""
                let aTail = (textA as NSString)
                    .substring(from: 2)
                let clip = ed.xselClipboardText()
                out.assertions = [
                    UITestAssertion(
                        name: "xdrag_focus_on_empty",
                        pass: xs?.focusId == e1Id
                            && xs?.focusOff == 0,
                        expected: "focus E1@0",
                        actual: xs.map {
                            "\($0.focusId)"
                            + "@\($0.focusOff)"
                        } ?? "no xsel"),
                    UITestAssertion(
                        name: "xdrag_clipboard_ends_at_empty",
                        pass: clip == aTail + "\n\n",
                        expected: "A tail + one "
                            + "separator + empty",
                        actual: clip ?? "nil"),
                ]
                out.ok = out.assertions.allSatisfy {
                    $0.pass
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "xdrag return into A restores native"
            ) { ctx, done in
                let aId = ctx.scratch["gapA"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                guard let (ed, atv) = xdragSeatedTV(aId),
                      ed.selDrag != nil
                else {
                    out.ok = false
                    out.note = "session or view gone"
                    done(out)
                    return
                }
                // 合成点回 A 末行尾：span 收回宿
                // 主块内 → 终态须交还原生选区
                // （xsel 清、原生选区 = span）。
                let lines = ed.lineBoxes(atv)
                guard let lastLine = lines.last else {
                    out.ok = false
                    out.note = "A has no line boxes"
                    done(out)
                    return
                }
                ed.selDragMoved(
                    tv: atv, originId: aId,
                    focusAtEndHint: atv.xselFocusAtEnd,
                    point: CGPoint(
                        x: lastLine.rect.maxX - 2,
                        y: lastLine.rect.midY))
                let preFocus = ed.xsel?.focusOff
                ed.selDragEnded(tv: atv)
                let restored = atv.selectedRange
                let expectRestored = preFocus.map {
                    NSRange(location: 2,
                            length: $0 - 2)
                }
                out.assertions = [
                    UITestAssertion(
                        name: "xdrag_return_xsel_cleared",
                        pass: ed.xsel == nil
                            && ed.selDrag == nil,
                        expected: "xsel+session nil",
                        actual: ed.xsel == nil
                            ? "cleared" : "xsel stuck"),
                    UITestAssertion(
                        name: "xdrag_return_native_restored",
                        pass: expectRestored != nil
                            && restored
                                == expectRestored!,
                        expected: expectRestored
                            .map { "\($0)" }
                            ?? "unbuilt",
                        actual: "\(restored)"),
                    UITestAssertion(
                        name: "xdrag_end_native_logged",
                        pass: xdragDiagHas(
                            "EDIT sel xdrag end "
                            + "state=native"),
                        expected: "end native line",
                        actual: xdragDiagHas(
                            "EDIT sel xdrag end "
                            + "state=native")
                            ? "logged" : "missing"),
                ]
                out.ok = out.assertions.allSatisfy {
                    $0.pass
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "xdrag cross two empties C into D"
            ) { ctx, done in
                let cId = ctx.scratch["gapC"]
                    as? String ?? ""
                let e2Id = ctx.scratch["gapE2"]
                    as? String ?? ""
                let e3Id = ctx.scratch["gapE3"]
                    as? String ?? ""
                let dId = ctx.scratch["gapD"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(cId, caretEnd: false)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock(C) refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, tv) = xdragSeatedTV(cId)
                    else { return false }
                    return ed.editingBlockId == cId
                        && tv.isFirstResponder
                } done: { seated in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard seated,
                          let (ed, ctv) = xdragSeatedTV(cId),
                          let (_, dtv) = xdragSeatedTV(dId)
                    else {
                        out.ok = false
                        out.note = "C/D text views "
                            + "not registered"
                        done(out)
                        return
                    }
                    ctv.selectedRange = NSRange(
                        location: 0, length: 4)
                    let df = dtv.convert(
                        dtv.bounds, to: nil)
                    ed.selDragMoved(
                        tv: ctv, originId: cId,
                        focusAtEndHint:
                            ctv.xselFocusAtEnd,
                        point: CGPoint(
                            x: df.midX,
                            y: df.minY + 4))
                    let xs = ed.xsel
                    let textC = ed.blocks.first(
                        where: { $0.id == cId })?.text
                        ?? ""
                    let textD = ed.blocks.first(
                        where: { $0.id == dId })?.text
                        ?? ""
                    let segE2 = ed.xselSegment(
                        forBlockId: e2Id)
                    let segE3 = ed.xselSegment(
                        forBlockId: e3Id)
                    var expected: String? = nil
                    if let xs {
                        let dHead = (textD as NSString)
                            .substring(to: xs.focusOff)
                        expected = textC + "\n\n" + ""
                            + "\n\n" + "" + "\n\n"
                            + dHead
                    }
                    let clip = ed.xselClipboardText()
                    let spanOk = xs?.anchorId == cId
                        && xs?.anchorOff == 0
                        && xs?.focusId == dId
                    let segsOk = segE2?.from == 0
                        && segE2?.to == 0
                        && segE3?.from == 0
                        && segE3?.to == 0
                    let clipOk = clip != nil
                        && clip == expected
                    // 终态：span 跨块 → 保 xsel、
                    // C 原生选区收拢到锚点 (0,0)。
                    ed.selDragEnded(tv: ctv)
                    let kept = ed.xsel != nil
                        && ed.selDrag == nil
                    let collapsed = ctv.selectedRange
                        == NSRange(location: 0,
                                   length: 0)
                    let endLogged = xdragDiagHas(
                        "EDIT sel xdrag end "
                        + "state=xsel")
                    out.assertions = [
                        UITestAssertion(
                            name: "xdrag_two_empties_span",
                            pass: spanOk,
                            expected: "span C@0..D",
                            actual: xs.map {
                                "\($0.anchorId)"
                                + "@\($0.anchorOff)"
                                + "..\($0.focusId)"
                                + "@\($0.focusOff)"
                            } ?? "no xsel"),
                        UITestAssertion(
                            name: "xdrag_two_empties_segments",
                            pass: segsOk,
                            expected: "E2/E3 (0,0)",
                            actual: "E2="
                                + (segE2.map {
                                    "(\($0.from),"
                                    + "\($0.to))"
                                } ?? "nil")
                                + " E3="
                                + (segE3.map {
                                    "(\($0.from),"
                                    + "\($0.to))"
                                } ?? "nil")),
                        UITestAssertion(
                            name: "xdrag_two_empties_clipboard",
                            pass: clipOk,
                            expected: expected
                                ?? "unbuilt",
                            actual: clip ?? "nil"),
                        UITestAssertion(
                            name: "xdrag_end_keeps_xsel",
                            pass: kept && collapsed
                                && endLogged,
                            expected: "xsel kept, "
                                + "native at anchor, "
                                + "end line logged",
                            actual: "kept=\(kept) "
                                + "collapsed="
                                + "\(collapsed) "
                                + "logged="
                                + "\(endLogged)"),
                    ]
                    out.ok = out.assertions.allSatisfy {
                        $0.pass
                    }
                    // 收尾清选：不把夹具选区留给关
                    // 编辑器步。
                    ed.clearXSel()
                    done(out)
                }
            },
        ]
    }
}
