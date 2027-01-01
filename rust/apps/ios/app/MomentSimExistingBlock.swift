// 已有笔记混排真点景（existing-block：混排段+引用/代码骨架+普通段逐段真 tap，
// 末段段首斜杠断言）。2026-12-19 SZ216 拆分：自 MomentSimNext 迁出
// （existmix 合入后该文件 1010 行超 1000 上限）。仅 sim 构建定义
// MOMENT_SIM_SCREENSHOTS 时编入，生产包零残留。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner { // 已有笔记真机形态：混排段+引用/代码骨架+普通段逐段真 tap，末段段首斜杠断言。
    func planExistingBlock() {
        func dump() { let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]; try? lines.joined(separator: "\n").write(to: d.appendingPathComponent("audit-md-\(scene).txt"), atomically: true, encoding: .utf8) }
        step(0.9) { self.ed.wantsInitialFocus = false
            self.ed.blocks = [BlockState(node: ["id": "ex-mix", "type": "paragraph", "children": [
                ["id": "ex-c", "type": "callout", "calloutType": "info", "children": [["text": "注意"]]],
                ["id": "ex-q", "type": "quote", "children": [["text": "引用"]]],
                ["id": "ex-k", "type": "codeBlock", "children": [["text": "The"]]]]]),
                self.para("ex-quote", "> 引用甲乙丙"), self.para("ex-code", "```\ncode甲\n```"),
                self.para("ex-plain", "普通文本段落甲"), self.para("ex-plain2", "普通文本段落乙")]; self.ed.editingBlockId = nil; self.ed.focusBlockId = nil; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        step(1.5) { for bid in ["ex-mix", "ex-quote", "ex-code", "ex-plain"] {
                guard let tv = self.ed.tvForBlock(bid), let rc = tv.delegate as? RunCoordinator,
                      let f = rc.segmentFrames[bid] else {
                    // 帧缺失显式 FAIL，不发估式坐标
                    // （旧 dy 回落换布局即点错段）。
                    self.log("existing target \(bid) FAIL frame-missing")
                    continue }
                let w = tv.convert(f, to: nil); self.log("existing target \(bid) x=\(Int(w.minX + 40)) y=\(Int(w.midY))") }
            self.snap("existing", "before"); dump() }
        var plain2Sent = false; for _ in 0..<120 { step(1) { if let st = self.ed.atomEdit {
                self.log("existing opened \(st.type):\(st.atomId)"); self.ed.atomEdit = nil }
            self.log("existing poll edit=\(self.ed.editingBlockId ?? "nil") focus=\(self.ed.focusBlockId ?? "nil")")
            if !plain2Sent, self.ed.editingBlockId == "ex-code", let tv = self.ed.tvForBlock("ex-plain"),
               let rc = tv.delegate as? RunCoordinator, let f = rc.segmentFrames["ex-plain"] {
                plain2Sent = true; let w = tv.convert(f, to: nil)
                self.log("existing target ex-plain2 x=\(Int(w.minX + 40)) y=\(Int(w.midY))") }
            dump() } }; step(0.3) { if let e = self.ed.editingBlockId { self.ed.endEditingToPreview(e) }; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        step(0.9) { self.ed.blocks = [self.para("ex-quote", "> 引用甲乙丙"), self.para("ex-plain", "普通文本段落甲")]; self.ed.editingBlockId = nil; self.ed.focusBlockId = nil }
        stepWait(5, { self.ed.editingBlockId == nil }) { _ in
            if let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }) { self.ed.beginMdEdit(b); self.ed.focusCaretEnd = false; self.ed.pendingCaretOffset = 2 } }
        stepWait(15, { self.ed.editingBlockId == "ex-quote" && self.ed.tvForBlock("ex-quote") != nil }) { ok in
            guard ok, let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }),
                  let tv = self.ed.tvForBlock(b.id) else { self.log("existing mix FAIL wait-edit"); dump(); return }
            _ = tv.becomeFirstResponder()
            if let pos = tv.position(from: tv.beginningOfDocument, offset: 2) { tv.selectedTextRange = tv.textRange(from: pos, to: pos) }; self.type("/", into: b) }
        stepWait(10, { self.ed.slashBlockId == "ex-quote" }) { ok in
            guard let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }) else { return }
            self.log("existing mix menu open=\(self.ed.slashBlockId ?? "nil") text=[\(b.text)]")
            guard ok else { self.log("existing mix FAIL wait-menu"); dump(); return }; self.ed.applySlash("heading1")
            let atoms = b.runs.compactMap { ($0["_atom"] as? [String: Any]).flatMap { BlockKind.canonicalAtomType($0) } }
            // 正文首落点（偏移 2 = "> " 后）新原子
            // 居宿主前（线X项2，与 linex-a
            // lxBehaviorHeadInsert 同口径）；旧期望
            // [quote,heading] 为项2前 tokAt==0 二
            // 分残留。text 恒占位符，正文保真认引
            // 用原子 plain 文。
            let quoteBody = b.runs.compactMap { $0["_atom"] as? [String: Any] }
                .first(where: { BlockKind.canonicalAtomType($0) == "quote" })
                .map { BlockState.atomPlainText($0) } ?? ""
            let mixPass = atoms == ["heading", "quote"] && quoteBody == "引用甲乙丙"
            self.log("existing mix \(mixPass ? "PASS" : "FAIL") atoms=\(atoms.joined(separator: ",")) body=[\(quoteBody)] text=[\(b.text)]"); self.log("DONE"); dump(); self.snap("existing", "after") }
    }
}

// 卡上混排断言（314）：原子为存储末格（下邻图片卡截断游程），
// 同行文本左/中/面右不误开、面心仍开。字形界认 caretRect 双端
// （layoutManager 访问降级 TK2，景内亦禁用）。
func simAtomTailChecks(ed: EditorModel, chk: (String, Bool, String) -> Void) {
    if let b = ed.blocks.first(where: { $0.id == "sim-atom-tail" }), let tv = ed.tvForBlock(b.id) {
        var tailRect: CGRect?
        tv.textStorage.enumerateAttribute(Marks.atomKey, in: NSRange(location: 0, length: tv.textStorage.length)) { value, range, _ in
            guard value != nil, range.location + range.length == tv.textStorage.length,
                  let p0 = tv.position(from: tv.beginningOfDocument, offset: range.location),
                  let p1 = tv.position(from: tv.beginningOfDocument, offset: range.location + range.length) else { return }
            let c0 = tv.caretRect(for: p0), c1 = tv.caretRect(for: p1)
            tailRect = CGRect(x: c0.minX, y: c0.minY, width: max(1, c1.minX - c0.minX), height: c0.height)
        }
        // caret 视觉落点锁真路径（315）：末折行
        // 混排 caret（原子前一字/文末）中心须落
        // 原子分片同行带内，super 错行吸附上一
        // 行即红。分片认 selectionRects 实际帧。
        var atomFrag: CGRect?
        var atomLoc = -1
        tv.textStorage.enumerateAttribute(Marks.atomKey, in: NSRange(location: 0, length: tv.textStorage.length)) { value, range, _ in
            guard value != nil, range.location + range.length == tv.textStorage.length,
                  let p0 = tv.position(from: tv.beginningOfDocument, offset: range.location),
                  let p1 = tv.position(from: tv.beginningOfDocument, offset: range.location + range.length),
                  let tr = tv.textRange(from: p0, to: p1) else { return }
            atomLoc = range.location
            atomFrag = tv.selectionRects(for: tr).map(\.rect).filter { !$0.isNull && $0.width > 0 }.first
        }
        for (tag, off) in [("caret-before-atom", atomLoc - 1), ("caret-end", atomLoc + 1)] {
            if let f = atomFrag, off >= 0,
               let pos = tv.position(from: tv.beginningOfDocument, offset: off) {
                let c = tv.caretRect(for: pos)
                let ok = c.midY >= f.minY - 6 && c.midY <= f.maxY + 6
                    && c.minX >= f.minX - 40 && c.minX <= f.maxX + 4
                chk(tag, ok, "caret=\(Int(c.minX)),\(Int(c.midY)) frag=\(Int(f.minX)),\(Int(f.minY)),\(Int(f.width))x\(Int(f.height))")
            } else { chk(tag, false, "frag=nil loc=\(atomLoc)") }
        }
        // 混排段多行 caret 落点（315 扩围：整
        // 段各行错位、纯文本段正常）：逐行抽样
        // 偏移，caret 中心须落本字分片同行带。
        func caretLineOk(_ tv: UITextView, _ off: Int) -> (Bool, String) {
            guard off >= 0, off < tv.textStorage.length,
                  let p0 = tv.position(from: tv.beginningOfDocument, offset: off),
                  let p1 = tv.position(from: tv.beginningOfDocument, offset: off + 1),
                  let tr = tv.textRange(from: p0, to: p1),
                  let f = tv.selectionRects(for: tr).map(\.rect).filter({ !$0.isNull && $0.width > 0 }).first
            else { return (false, "frag=nil off=\(off)") }
            let c = tv.caretRect(for: p0)
            return (c.midY >= f.minY - 6 && c.midY <= f.maxY + 6
                && abs(c.minX - f.minX) <= 4,
                "off=\(off) caret=\(Int(c.minX)),\(Int(c.midY)) frag=\(Int(f.minX)),\(Int(f.minY)),\(Int(f.width))x\(Int(f.height))")
        }
        for (i, back) in [280, 220, 160, 100, 40].enumerated() {
            let (ok, d) = caretLineOk(tv, atomLoc - back)
            chk("caret-mix-line\(i)", ok, d)
        }
        if let pb = ed.blocks.first(where: { $0.id == "sim-plain-wrap" }),
           let ptv = ed.tvForBlock(pb.id),
           let rc = ptv.delegate as? RunCoordinator,
           let seg = rc.runMap.segment(forBlockId: pb.id) {
            for (i, rel) in [10, 100, 200, 280].enumerated() {
                let (ok, d) = caretLineOk(ptv, seg.range.location + rel)
                chk("caret-plain-line\(i)", ok, d)
            }
        } else {
            for i in 0..<4 { chk("caret-plain-line\(i)", false, "tv=nil") }
        }
        if let r = tailRect {
            for (tag, pt) in [("tail-right", CGPoint(x: r.maxX + 24, y: r.midY)), ("tail-text", CGPoint(x: max(4, r.minX - 30), y: r.midY)), ("tail-left", CGPoint(x: 4, y: r.midY))] {
                ed.atomEdit = nil
                let g = SimTapGesture(); g.pt = pt
                tv.perform(Selector(("handleAtomTap:")), with: g)
                chk(tag, ed.atomEdit == nil, "edit=\(ed.atomEdit?.type ?? "nil")")
            }
            ed.atomEdit = nil
            let gIn = SimTapGesture(); gIn.pt = CGPoint(x: r.midX, y: r.midY)
            tv.perform(Selector(("handleAtomTap:")), with: gIn)
            chk("tail-in", ed.atomEdit?.type == "heading", "type=\(ed.atomEdit?.type ?? "nil")")
            ed.atomEdit = nil
        } else { chk("tail-right", false, "tailRect=nil"); chk("tail-text", false, "tailRect=nil"); chk("tail-in", false, "tailRect=nil"); chk("tail-left", false, "tailRect=nil") }
    } else { chk("tail-right", false, "tv=nil"); chk("tail-text", false, "tv=nil"); chk("tail-in", false, "tv=nil"); chk("tail-left", false, "tv=nil") }
}
#endif
