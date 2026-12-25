// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检 · 正文点按落焦景（TF239 续）──
// editor_body_tap_focus：非编辑普通段落进入完
// 整编辑会话的全链判读。机制替换后（fix_
// editor_tap_session）点按路径无应用代码：可
// 选性恒开、落焦归 UITextView 原生触摸处理——
// 本景以原生落焦的等效动作序列驱动（closest-
// Position 求落点 → becomeFirstResponder →
// selectedRange 落点，与 UIKit 点按 handler 的
// 落定形态逐项同值），断言面 = 会话建立链
// （EDIT focus begin → 在席 editingBlockId →
// EDIT kb visible=1 → 落点逐值）+ 真输入落模
// 型 + 辞焦收口，并同景回读长按仲裁两态（非
// 编辑否决/编辑放行）。物理触摸投递一段不在
// 本景证据面：触摸到达本视图已由 0.9.115 真
// 机 Diag 实证（彼时旁观识别器收到真实手指点
// 按 20 次），新机制下该段之后再无应用代码、
// 归真机终判互补。

import Foundation
import SwiftUI
import UIKit

enum UITestScenarioBodyTapFocus {

    private static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    private static func diagHas(
        _ ctx: UITestRunContext, _ pattern: String
    ) -> Bool {
        ctx.windowEntries().contains {
            $0.text.contains(pattern)
        }
    }

    /// 系统单写者回读（259）：观测识别器纯观测
    /// （不取消触摸+同时识别放行）。
    private static func observerPure(
        _ tv: EditorTextView) -> Bool {
        guard let g = tv.tapRecognizer else {
            return false
        }
        return !g.cancelsTouchesInView
            && tv.gestureRecognizer(
                g, shouldRecognizeSimultaneouslyWith:
                    UITapGestureRecognizer())
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 步 2：取首个非编辑文本块，原生序列
            // 落焦——begin/在席/键盘/落点四证齐
            // 才算会话建立（0.9.115 病灶形态 =
            // claim 回 true 而 begin 永不到达）。
            UITestStep(
                kind: "invoke",
                label: "native tap sequence focus") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                    out.ok = false
                    out.note = "editor not seated"
                    done(out)
                    return
                }
                var target: (BlockState, EditorTextView)?
                for block in ed.blocks where block.isText {
                    if let tv = ed.tvForBlock(block.id),
                       ed.editingBlockId != block.id,
                       !tv.isFirstResponder {
                        target = (block, tv)
                        break
                    }
                }
                guard let (block, tv) = target else {
                    out.ok = false
                    out.note = "no non-editing text block"
                    done(out)
                    return
                }
                ctx.store["tapBlockId"] = block.id
                ctx.store["tapOrigLen"] = block.text.count
                out.assertions.append(a(
                    "selectable_always_open",
                    tv.isSelectable,
                    "selectable=true",
                    "selectable=\(tv.isSelectable)"))
                out.assertions.append(a(
                    "not_editing_before_tap",
                    ed.editingBlockId != block.id,
                    "editing != target",
                    ed.editingBlockId ?? "nil"))
                out.assertions.append(a(
                    "system_single_writer_before_edit",
                    observerPure(tv),
                    "observer pure",
                    "pure=\(observerPure(tv))"))
                // 落点 = 第 2 字光标矩形中心 →
                // closestPosition 求原生落点（与点
                // 按 handler 同一求点面）。
                let pos0 = tv.position(
                    from: tv.beginningOfDocument,
                    offset: min(2, tv.text.count))
                let rect = pos0.map {
                    tv.caretRect(for: $0)
                } ?? .zero
                let point = CGPoint(
                    x: rect.midX, y: rect.midY)
                guard let tapPos = tv.closestPosition(
                    to: point) else {
                    out.ok = false
                    out.note = "closestPosition nil"
                    done(out)
                    return
                }
                let caret = tv.offset(
                    from: tv.beginningOfDocument,
                    to: tapPos)
                ctx.store["tapCaret"] = caret
                _ = tv.becomeFirstResponder()
                tv.selectedRange = NSRange(
                    location: caret, length: 0)
                ctx.poll(timeoutMs: 5000) {
                    guard let edNow = UITestShared
                        .seatedEditor(ctx) else {
                        return false
                    }
                    return edNow.editingBlockId
                        == block.id
                        && diagHas(ctx,
                            "EDIT focus begin "
                            + block.id)
                } done: { landed in
                    out.assertions.append(a(
                        "begin_landed", landed,
                        "EDIT focus begin + seat",
                        landed ? "seen" : "missing"))
                    out.assertions.append(a(
                        "kb_visible",
                        diagHas(ctx,
                            "EDIT kb visible=1"),
                        "EDIT kb visible=1 line",
                        diagHas(ctx,
                            "EDIT kb visible=1")
                            ? "seen" : "missing"))
                    out.assertions.append(a(
                        "caret_at_tap_point",
                        tv.selectedRange == NSRange(
                            location: caret, length: 0),
                        "(\(caret),0)",
                        "\(tv.selectedRange)"))
                    out.assertions.append(a(
                        "system_single_writer_in_edit",
                        observerPure(tv),
                        "observer pure",
                        "pure=\(observerPure(tv))"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3：会话真活——真输入经 delegate
            // 链落模型（非仅响应者旗在位）。
            UITestStep(
                kind: "invoke",
                label: "type into tapped session") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let bid = ctx.store[
                        "tapBlockId"] as? String,
                      let origLen = ctx.store[
                        "tapOrigLen"] as? Int,
                      let ed = UITestShared
                        .seatedEditor(ctx),
                      let block = ed.blocks.first(
                        where: { $0.id == bid }),
                      let tv = ed.tvForBlock(bid)
                else {
                    out.ok = false
                    out.note = "tapped block unavailable"
                    done(out)
                    return
                }
                tv.insertText("续")
                out.assertions.append(a(
                    "text_landed_in_model",
                    block.text.count == origLen + 1,
                    "count=\(origLen + 1)",
                    "count=\(block.text.count)"))
                out.assertions.append(a(
                    "seat_kept_after_type",
                    ed.editingBlockId == bid,
                    bid, ed.editingBlockId ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 步 4：辞焦收口——会话撤销、键盘落。
            UITestStep(
                kind: "invoke",
                label: "resign ends session") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let bid = ctx.store[
                        "tapBlockId"] as? String,
                      let ed = UITestShared
                        .seatedEditor(ctx),
                      let tv = ed.tvForBlock(bid)
                else {
                    out.ok = false
                    out.note = "tapped tv unavailable"
                    done(out)
                    return
                }
                _ = tv.resignFirstResponder()
                ctx.poll(timeoutMs: 5000) {
                    ed.editingBlockId == nil
                } done: { cleared in
                    out.assertions.append(a(
                        "seat_cleared_on_resign",
                        cleared,
                        "editingBlockId=nil",
                        ed.editingBlockId ?? "nil"))
                    let kbDown = diagHas(ctx,
                        "EDIT kb visible=0")
                    out.assertions.append(a(
                        "kb_hidden", kbDown,
                        "EDIT kb visible=0 line",
                        kbDown ? "seen" : "missing"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── S1 截断态点按共用步（SZ216 体量拆分自
// MomentBridgeUITestEditor.swift 迁入，判读
// 逐字不变）：coreTap 与正文点按落焦景同为
// 点按落焦判读面。
extension UITestScenarioS1 {
    /// 步 5/8 共用：截断态点按 + 两行成对断言
    /// + 失败判读映射（方案 §4.1）：只有 via
    /// 无 begin = 置焦未落（原 bug 复发形态）；
    /// 两行皆无 = 注册动作未达（驱动侧问题）；
    /// begin 有但回读不对 = 提交链问题（步 3/
    /// 6 的回读断言管辖）。
    static func coreTap(
        ctx: UITestRunContext,
        done: @escaping (UITestStepOutcome) -> Void) {
        var out = UITestStepOutcome()
        guard let cap = ctx.surface(
            "editor.titleCapsule") else {
            out.ok = false
            out.note = "surface_missing: "
                + "editor.titleCapsule"
            done(out)
            return
        }
        cap.actions["tap"]?(nil)
        var via: [DiagEntry] = []
        var begin: [DiagEntry] = []
        ctx.poll(timeoutMs: 5000) {
            let w = ctx.windowEntries()
            via = w.filter {
                $0.text.contains(
                    "EDIT title focus via=capsule")
            }
            begin = w.filter {
                $0.text.contains(
                    "EDIT title session begin")
            }
            return !via.isEmpty && !begin.isEmpty
        } done: { _ in
            out.assertions.append(assertion(
                "via_seen_once", via.count == 1,
                "EDIT title focus via=capsule x1",
                via.first?.text ?? "none"))
            out.assertions.append(assertion(
                "begin_seen_once", begin.count == 1,
                "EDIT title session begin x1",
                begin.first?.text ?? "none"))
            if let v = via.first, let b = begin.first {
                out.assertions.append(assertion(
                    "pair_ordered", v.ts <= b.ts,
                    "via before begin",
                    "via=\(v.ts) begin=\(b.ts)"))
            }
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            if !out.ok {
                if !via.isEmpty && begin.isEmpty {
                    out.note = "diagnosis: via only "
                        + "- focus did not land "
                        + "(original bug shape)"
                } else if via.isEmpty
                    && begin.isEmpty {
                    out.note = "diagnosis: neither "
                        + "line - registered action "
                        + "did not reach the entry "
                        + "(driver side)"
                } else if via.isEmpty {
                    out.note = "diagnosis: begin "
                        + "without via - focus set "
                        + "outside the entry"
                }
            }
            done(out)
        }
    }
}
#endif
