// 线 X 路 B 景（linex-b）：标量↔簇折算 + MD 预览
// 点按映射。模型面：ZWJ 前缀跨度折算/物化 b.bold
// 无残留 */公式 pending 落点；真 tap 面（idb）：
// 段首/段尾/标记内文/代码行/表格 cell/回落六面
// 落点簇位 ±0（负对照：中部 tap 恒段尾必红——
// 期望位与段尾 distinct 逐面记账）。仅 sim 编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planLineXB() {
        var verdicts: [String: Bool] = [:]
        var faceIdx = 0
        var faceWait = 0
        // 面序与 CI tap 序同账：标记（面板）先行，
        // 编辑面逐面恢复预览再下一面。
        let faces: [(name: String, block: String,
                     expect: Int)] = [
            ("mark", "lb-plain", 2),
            ("head", "lb-plain", 5),
            ("tail", "lb-plain", 9),
            ("code", "lb-code", 19),
            ("table", "lb-table", 30),
            ("fallback", "lb-fallback", 12),
        ]
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("lb-anchor", "上行对照甲"),
                self.para("lb-plain",
                          "**粗**甲乙丙丁戊"),
                self.para("lb-code",
                          "```\nlet a = 1;\n"
                          + "let b = 2;\n```"),
                self.para("lb-table",
                          "| 列 | 值 |\n"
                          + "| --- | --- |\n"
                          + "| 甲 | 尾 |"),
                self.para("lb-fallback",
                          "a\\&b 尾 **粗**"),
                self.para("lb-formula",
                          "👨‍👩‍👧$x$ 尾"),
                self.para("lb-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.2) {
            // ── 模型面 1：跨度折算 ──
            let spans = EditorModel.inlineMarkSpans(
                "👨‍👩‍👧**b**")
            let inner = spans.first {
                $0.kind == "bold"
            }?.inner
            let spanOk = inner
                == NSRange(location: 10, length: 1)
            self.log("linexb span inner="
                + "\(inner?.location ?? -1)+"
                + "\(inner?.length ?? -1) "
                + "ok=\(spanOk ? 1 : 0) "
                + "negctrl-old=7+1 distinct="
                + "\(inner?.location != 7 ? 1 : 0)")
            verdicts["span"] = spanOk
            // ── 模型面 2：物化 ──
            let mb = self.para("lb-mat",
                               "👨‍👩‍👧**b**")
            _ = self.ed.materializeMixSegment(mb)
            let bBold = mb.runs.contains {
                ($0["text"] as? String) == "b"
                    && ($0["bold"] as? Bool) == true
            }
            let starLeft = mb.runs.contains {
                ($0["text"] as? String ?? "")
                    .contains("*")
            }
            self.log("linexb materialize bold="
                + "\(bBold ? 1 : 0) star="
                + "\(starLeft ? 1 : 0) runs="
                + mb.runs.map {
                    ($0["text"] as? String ?? "?")
                        + (($0["bold"] as? Bool)
                            == true ? ":B" : "")
                }.joined(separator: "|"))
            verdicts["materialize"] = bBold && !starLeft
            // ── 模型面 3：公式 pending ──
            if let fb = self.ed.blocks.first(
                where: { $0.id == "lb-formula" }) {
                self.ed.beginMdEdit(
                    fb, mathStart: 5, openLen: 1,
                    tex: "x")
                let p1 = self.ed.pendingCaretOffset
                self.log("linexb formula zwj "
                    + "pending=\(p1 ?? -1) expect=2")
                verdicts["formula-zwj"] = p1 == 2
            }
            let ab = self.para("lb-ab", "ab$x$ 尾")
            self.ed.beginMdEdit(
                ab, mathStart: 2, openLen: 1, tex: "x")
            let p2 = self.ed.pendingCaretOffset
            self.log("linexb formula ab "
                + "pending=\(p2 ?? -1) expect=3")
            verdicts["formula-ab"] = p2 == 3
            self.ed.revokePendingFocusRequest(
                via: "linexb")
            self.ed.editingBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
            self.mhbDump()
        }
        step(1.5) {
            // ── 真 tap 目标账 ──
            func win() -> UIView? {
                UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first?.windows.first
            }
            func findTV(_ pred: (String) -> Bool)
                -> UITextView? {
                func walk(_ v: UIView) -> UITextView? {
                    if let tv = v as? UITextView,
                       let s = tv.attributedText?
                           .string, pred(s) {
                        return tv
                    }
                    for sub in v.subviews {
                        if let r = walk(sub) {
                            return r
                        }
                    }
                    return nil
                }
                guard let w = win() else { return nil }
                return walk(w)
            }
            func charPoint(_ tv: UITextView,
                           _ needle: String)
                -> CGPoint? {
                guard let s = tv.attributedText?.string
                else { return nil }
                let r = (s as NSString).range(of: needle)
                guard r.location != NSNotFound,
                      let p0 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location),
                      let p1 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location + r.length),
                      let tr = tv.textRange(
                        from: p0, to: p1)
                else { return nil }
                let rect = tv.selectionRects(for: tr)
                    .map(\.rect)
                    .reduce(CGRect.null) {
                        $0.union($1)
                    }
                let w = tv.convert(rect, to: nil)
                return CGPoint(x: w.midX, y: w.midY)
            }
            func target(_ face: String, _ p: CGPoint?,
                        _ expect: Int) {
                guard let p else {
                    self.log("linexb target \(face) "
                        + "miss expect=\(expect)")
                    return
                }
                self.log("linexb target \(face) "
                    + "x=\(Int(p.x)) y=\(Int(p.y)) "
                    + "expect=\(expect)")
            }
            let plainTV = findTV {
                $0.contains("粗甲乙丙丁戊")
            }
            if let tv = plainTV {
                target("mark", charPoint(tv, "粗"), 2)
                target("head", charPoint(tv, "甲"), 5)
                target("tail", charPoint(tv, "戊"), 9)
            } else {
                self.log("linexb target plain tv=nil")
            }
            // 代码面：文本视图选区帧优先（与普通
            // 面同口径），无则标签帧+等宽列；两路
            // 皆空记候选标签诊断（不静默 miss）。
            func codePoint() -> CGPoint? {
                if let tv = findTV({
                    $0.contains("let a = 1")
                }), let p = charPoint(tv, "b") {
                    return p
                }
                var cands: [String] = []
                func walk(_ v: UIView) -> UIView? {
                    let texts = [
                        v.accessibilityLabel,
                        (v as? UILabel)?.text,
                    ].compactMap { $0 }
                    for t in texts {
                        if t.contains("let a") {
                            return v
                        }
                        if t.contains("let")
                            || t.contains("code") {
                            cands.append(
                                String(t.prefix(24)))
                        }
                    }
                    for sub in v.subviews {
                        if let r = walk(sub) {
                            return r
                        }
                    }
                    return nil
                }
                guard let w = win(),
                      let v = walk(w)
                else {
                    self.log("linexb code cand "
                        + cands.prefix(4)
                            .joined(separator: "|"))
                    return nil
                }
                let f = v.convert(v.bounds, to: nil)
                let charW = f.width / 10
                let lineH = f.height / 2
                return CGPoint(
                    x: f.minX + charW * 4.5,
                    y: f.minY + lineH * 1.5)
            }
            target("code", codePoint(), 19)
            let cellTV = findTV { $0 == "尾" }
            if let tv = cellTV {
                target("table", charPoint(tv, "尾"), 30)
            } else {
                self.log("linexb target table tv=nil")
            }
            let fbTV = findTV { $0.contains("a&b") }
            if let tv = fbTV {
                target("fallback", charPoint(tv, "b"),
                       12)
            } else {
                self.log("linexb target fallback tv=nil")
            }
            self.snap("linexb", "before")
            self.mhbDump()
        }
        for _ in 0..<220 {
            step(1) {
                guard faceIdx < faces.count else {
                    return
                }
                let face = faces[faceIdx]
                faceWait += 1
                func finish(_ ok: Bool,
                            _ detail: String) {
                    verdicts[face.name] = ok
                    // 恢复预览再记 verdict（CI 见
                    // verdict 即 tap 下一面）。
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    self.ed.endEditingToPreview(
                        face.block)
                    self.log("linexb verdict "
                        + "\(face.name) "
                        + "ok=\(ok ? 1 : 0) \(detail)")
                    self.mhbDump()
                    faceIdx += 1
                    faceWait = 0
                }
                if face.name == "mark" {
                    guard let st = self.ed.atomEdit
                    else {
                        if faceWait > 20 {
                            finish(false, "panel-miss")
                        }
                        return
                    }
                    // 映射值直读（同趟对账产物）：
                    // runs/target 由解析树复刻。
                    var mapCaret = -1
                    if let b = self.ed.blocks.first(
                        where: { $0.id == face.block }),
                       let para = self.ed
                           .mdBlocks(for: b).first
                           as? [String: Any],
                       let segs = (para["Para"]
                           as? [String: Any])?["segs"]
                           as? [Any] {
                        let runs = MdRender.runs(segs)
                        if let ti = runs.firstIndex(
                            where: {
                                InlineTapFaces
                                    .markType(of: $0)
                                    == "bold"
                            }) {
                            mapCaret = self.ed
                                .mdPreviewSourceCaret(
                                    b, runs: runs,
                                    target: ti,
                                    tapInRun: 0)
                                .caret ?? -1
                        }
                    }
                    let ok = st.type == "bold"
                        && st.markStart == 2
                        && st.markLen == 1
                        && mapCaret == face.expect
                    finish(ok, "type=\(st.type) "
                        + "span=\(st.markStart)+"
                        + "\(st.markLen) "
                        + "map=\(mapCaret)")
                    return
                }
                guard self.ed.editingBlockId
                        == face.block,
                      let b = self.ed.blocks.first(
                        where: { $0.id == face.block }),
                      let tv = self.ed.tvForBlock(
                        face.block)
                else {
                    if faceWait > 20 {
                        finish(false, "edit-miss "
                            + "editing="
                            + "\(self.ed.editingBlockId ?? "nil")")
                    }
                    return
                }
                // 文本组 TV 可含前块文本+分隔符
                // （连续文本块共用一 TV）：选区位
                // 须减块文在 TV 内的起点才是块内
                // 坐标（首跑 head/tail 恒 +6 即锚
                // 块 5 字+分隔，产品落点无误）。
                let tvText = tv.attributedText?
                    .string ?? ""
                let blkRange = (tvText as NSString)
                    .range(of: b.text)
                let blkStart = blkRange.location
                    == NSNotFound ? -1
                    : blkRange.location
                let gotU16 = blkStart >= 0
                    ? tv.selectedRange.location
                        - blkStart : -1
                let expectU16 = EditorModel
                    .utf16Offset(text: b.text,
                                 charOffset: face.expect)
                let endU16 = (b.text as NSString).length
                if gotU16 == expectU16 {
                    finish(true, "caretU16=\(gotU16) "
                        + "expect=\(face.expect) "
                        + "blkStart=\(blkStart) "
                        + "negctrl-end=\(endU16) "
                        + "distinct="
                        + "\(expectU16 != endU16 ? 1 : 0)")
                } else if faceWait > 20 {
                    finish(false, "caretU16=\(gotU16) "
                        + "expectU16=\(expectU16) "
                        + "blkStart=\(blkStart) "
                        + "tvLen="
                        + "\((tvText as NSString).length)")
                }
            }
        }
        step(1) {
            let need = ["span", "materialize",
                        "formula-zwj", "formula-ab",
                        "mark", "head", "tail",
                        "code", "table", "fallback"]
            let bad = need.filter {
                verdicts[$0] != true
            }
            self.log(bad.isEmpty
                ? "linexb ALL PASS"
                : "linexb FAIL "
                    + bad.joined(separator: ","))
            self.snap("linexb", "after")
            self.mhbDump()
        }
    }
}
#endif
