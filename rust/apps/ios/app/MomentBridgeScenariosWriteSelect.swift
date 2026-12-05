// ── MCP 桥场景库·写景族·跨行选择（fix_editor_crossline_selection）──
// editor_selection_crossline 的 BridgeScenarios 扩展。
// 判读面分工：本景证状态机（长按仲裁随编辑态翻转——
// 非编辑块选区长按被否决点回读证伪、编辑块放行；编辑
// 态内程序化跨行选区不被任何代码收敛/钳制、拾起与落
// 焦负对照不回归）；真实手指的识别器仲裁不在本景证
// 据面（grades 已声明 unknown）——其判读靠仲裁构造
// （非编辑块的选区长按在识别器将启瞬间被否决、根本
// 不启动）+ EDIT sel/DRAG Diag 行在真实尝试中的对
// 位。（fix_editor_tap_session 机制替换：SEL238 的
// isSelectable 状态门已退役，本景判读面自门翻转记行
// 改为仲裁裁决回读，不变量强度不变。）
// （fix_editor_selection_drag_arbitration 续：否决裁
// 决自本批起同点记行 EDIT sel veto、本景两步各断言
// 一态记行在环；拖动相的观测 + 锁滚装配前提（识别
// 器可观测 + 清单记行）由新步 drag_observation_
// armed 回读——真实拖动相的终判仍归装机 Diag 对位
// （EDIT sel drag/lock 行与 span 行同窗判读）。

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

    /// 长按仲裁裁决回读：以同类识别器实例问视
    /// 图的否决点（gestureRecognizerShould-
    /// Begin）——裁决只取决于识别器族 + 模型
    /// 编辑态，替身实例与视图内部实例同判；回
    /// 读即裁决本体的同步求值，非状态侧写。
    private static func longPressAllowed(
        _ tv: EditorTextView) -> Bool {
        tv.gestureRecognizerShouldBegin(
            UILongPressGestureRecognizer())
    }

    /// Diag 今日环内字面前缀存在性（fix_editor_
    /// selection_drag_arbitration 判读面回读）：
    /// 否决裁决行/识别器清单行均为「决策已记行」
    /// 的存在性断言源，与 selSpanMax 同读法。
    private static func diagHas(_ prefix: String)
        -> Bool {
        DiagLog.shared.loadIfNeeded()
        return DiagLog.shared.today.contains {
            $0.text.hasPrefix(prefix)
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

    static func editorSelectionCrosslineBase()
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
                label: "arbitration invariant before focus"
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
                    // 仲裁不变量（与初始编辑态无关
                    // 恒成立）：可选性恒开 + 选区长
                    // 按裁决与「本块正在编辑」逐值
                    // 同值——规则单点 isEditing-
                    // TextBlock 的两执行面（否决点
                    // 回读 + 武装口径）在本步同读。
                    // 初始落焦认领若已使本块编辑
                    // 中，裁决同为放行。
                    let editing = ed.isEditingTextBlock(
                        longId, isText: true)
                    let allowed = longPressAllowed(tv)
                    out.assertions = [
                        UITestAssertion(
                            name: "selectable_always_open",
                            pass: tv.isSelectable,
                            expected: "selectable=true",
                            actual: "selectable="
                                + "\(tv.isSelectable)"),
                        UITestAssertion(
                            name: "veto_matches_editing",
                            pass: allowed == editing,
                            expected: "allowed="
                                + "\(editing)",
                            actual: "allowed="
                                + "\(allowed) editing="
                                + (ed.editingBlockId
                                    ?? "none")),
                    ]
                    out.ok = tv.isSelectable
                        && allowed == editing
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "focus long block, arbitration follows"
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
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let allowed = seatedTV(longId)
                        .map { longPressAllowed($0.1) }
                        ?? false
                    // 否决裁决记行（fix_editor_
                    // selection_drag_arbitration）：
                    // 上方 longPressAllowed 的同步求
                    // 值即裁决本体、现同点记行——本
                    // 步断言 editing=1 allow=1 行已
                    // 入 Diag 环（决策点覆盖的桥侧
                    // 证据面：真机长按无选区的非事
                    // 件自此可对位判读）。
                    let vetoLogged = diagHas(
                        "EDIT sel veto \(longId) "
                        + "editing=1 allow=1")
                    out.assertions = [
                        UITestAssertion(
                            name: "editing_and_responder",
                            pass: ok,
                            expected: "editing + "
                                + "firstResponder",
                            actual: ok ? "all true"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "longpress_allowed_editing",
                            pass: allowed,
                            expected: "long-press "
                                + "allowed",
                            actual: allowed ? "allowed"
                                : "vetoed"),
                        UITestAssertion(
                            name: "veto_diag_allows_editing",
                            pass: vetoLogged,
                            expected: "veto line "
                                + "editing=1 allow=1",
                            actual: vetoLogged
                                ? "logged" : "missing"),
                    ]
                    out.ok = ok && allowed && vetoLogged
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
                label: "focus moves away, arbitration flips back"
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
                    guard let (ed, _) = seatedTV(
                        longId) else { return false }
                    return ed.editingBlockId
                        == shortId
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let allowed = seatedTV(longId)
                        .map { longPressAllowed($0.1) }
                        ?? true
                    // 否决记行负对照（同上批）：失
                    // 焦后裁决回读同步产 editing=0
                    // allow=0 行——两态记行齐全，
                    // 「裁决点无记行」的旧缺口在桥
                    // 侧有双向证据。
                    let vetoLogged = diagHas(
                        "EDIT sel veto \(longId) "
                        + "editing=0 allow=0")
                    out.assertions = [
                        UITestAssertion(
                            name: "editing_moved_away",
                            pass: ok,
                            expected: "editing moved",
                            actual: ok ? "moved"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "longpress_vetoed_on_blur",
                            pass: !allowed,
                            expected: "long-press "
                                + "vetoed",
                            actual: allowed ? "allowed"
                                : "vetoed"),
                        UITestAssertion(
                            name: "veto_diag_vetoes_blur",
                            pass: vetoLogged,
                            expected: "veto line "
                                + "editing=0 allow=0",
                            actual: vetoLogged
                                ? "logged" : "missing"),
                    ]
                    out.ok = ok && !allowed && vetoLogged
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "selection drag observation armed"
            ) { ctx, done in
                // 拖动仲裁观测在位（fix_editor_
                // selection_drag_arbitration）：本
                // 景的程序化面证不到真实拖动，但
                // 「观测 + 锁滚」的装配前提（文本
                // 视图自有长按/pan 识别器可观测、
                // 清单记行已出）在此回读——前提不
                // 立则真机锁滚无从谈起、本步先红。
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                let observed = seatedTV(longId)
                    .map { $0.1.selObservedCount } ?? 0
                let inventory = diagHas("EDIT sel recog")
                out.assertions = [
                    UITestAssertion(
                        name: "drag_observation_armed",
                        pass: observed > 0,
                        expected: "observed > 0",
                        actual: "observed=\(observed)"),
                    UITestAssertion(
                        name: "recog_inventory_logged",
                        pass: inventory,
                        expected: "EDIT sel recog "
                            + "line present",
                        actual: inventory ? "logged"
                            : "missing"),
                ]
                out.ok = observed > 0 && inventory
                done(out)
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
            // 收尾关编辑器步不在本列：跨空段步
            // （MomentBridgeScenariosXDrag.swift）
            // 须在关编辑器前续跑，组装单点在该文
            // 件的 editorSelectionCrosslineSteps。
        ]
    }
}
