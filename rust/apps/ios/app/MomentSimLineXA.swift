// 线X路A量测景（linex-a）：项1 浏览斜杠快照
// 刷新（打字/移光标/改选区执行落活位、跨块整
// 关、撤销不执行）+ 项2 物化映射（正文首感知
// 点映射、区间扩张、formula/callout 组、行为
// 级种子落位）。真序列走委托链键入/选区/菜单
// 同入口；映射级直调物化单点。逐项 PASS/FAIL
// 写 audit-md-linex-a.txt，workflow 读定性。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func lxVerdict(_ tag: String, _ pass: Bool,
                   _ detail: String) {
        log("linex-a \(tag) "
            + (pass ? "PASS" : "FAIL")
            + " " + detail)
        mhbDump()
    }

    func lxSelect(_ start: Int, _ len: Int) {
        guard let b = mhbTarget(),
              let tv = ed.tvForBlock(b.id)
        else { return }
        _ = tv.becomeFirstResponder()
        let base = tv.runCoordinator?.runMap
            .segment(forBlockId: b.id)?
            .range.location ?? 0
        tv.selectedRange = NSRange(
            location: base + start, length: len)
    }

    func lxText() -> String {
        mhbTarget()?.text ?? "<nil>"
    }

    // ── 项1 (a) 开面板打字后套 bold 落活光标 ──
    func lxBrowseTypeBold() {
        var ok = true
        mhbEnter(2, text: "甲乙丙丁戊己") { o in
            if !o { ok = false }
        }
        step(0.6) {
            self.ed.openSlashBrowse()
            self.log("linex-a brw-type open"
                + " browse=\(self.ed.slashBrowse)"
                + " tok=\(self.ed.slashTokenStart)")
        }
        step(0.4) {
            if let b = self.mhbTarget() {
                self.type("新", into: b)
            }
            self.log("linex-a brw-type typed"
                + " tok=\(self.ed.slashTokenStart)"
                + " text=[\(self.lxText())]")
        }
        step(0.5) { self.ed.applySlash("bold") }
        step(0.6) {
            let t = self.lxText()
            let pass = ok && t.hasPrefix("甲乙新**")
                && t.contains("**丙丁戊己")
            self.lxVerdict("brw-type-bold", pass,
                "text=[\(t)]")
        }
    }

    // ── 项1 (b) 仅移光标插原子落新位 ──
    func lxBrowseMoveAtom() {
        var ok = true
        mhbEnter(2, text: "甲乙丙丁戊己庚辛") { o in
            if !o { ok = false }
        }
        step(0.6) { self.ed.openSlashBrowse() }
        step(0.4) { self.mhbCaret(5) }
        step(0.5) { self.ed.applySlash("quote") }
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.lxVerdict("brw-move-atom",
                               false, "target-missing")
                return
            }
            let chars = Array(b.text)
            let ph = Character(
                BlockState.atomPlaceholder)
            let pass = ok
                && self.mhbAtoms(b) == ["quote"]
                && chars.count == 9
                && chars[5] == ph
                && String(chars[0..<5]) == "甲乙丙丁戊"
            self.lxVerdict("brw-move-atom", pass,
                "atoms=\(self.mhbAtoms(b).joined(separator: ","))"
                + " text=[\(b.text.replacingOccurrences(of: BlockState.atomPlaceholder, with: "⟦A⟧"))]")
        }
    }

    // ── 项1 (c) 改选区套用包裹活选区 ──
    func lxBrowseSelWrap() {
        var ok = true
        mhbEnter(1, text: "甲乙丙丁戊己庚辛") { o in
            if !o { ok = false }
        }
        step(0.6) { self.ed.openSlashBrowse() }
        step(0.4) { self.lxSelect(2, 3) }
        step(0.5) { self.ed.applySlash("bold") }
        step(0.6) {
            let t = self.lxText()
            self.lxVerdict("brw-sel-wrap",
                ok && t == "甲乙**丙丁戊**己庚辛",
                "text=[\(t)]")
        }
    }

    // ── 项1 (d) 负对照：移他块面板整关不执行 ──
    func lxBrowseCrossBlock() {
        var ok = true
        var before = ""
        mhbEnter(2, text: "甲乙丙丁戊己") { o in
            if !o { ok = false }
        }
        step(0.6) {
            self.ed.openSlashBrowse()
            before = self.lxText()
        }
        step(0.5) {
            if let below = self.ed.blocks.first(
                where: { $0.id == "mhb-below" }) {
                self.ed.beginMdEdit(below)
            }
        }
        stepWait(8, {
            self.ed.tvForBlock("mhb-below") != nil
        }) { o in
            if !o { ok = false }
            if let tv = self.ed.tvForBlock(
                "mhb-below") {
                _ = tv.becomeFirstResponder()
                let base = tv.runCoordinator?.runMap
                    .segment(forBlockId: "mhb-below")?
                    .range.location ?? 0
                tv.selectedRange = NSRange(
                    location: base + 1, length: 0)
            }
        }
        var shut = false
        stepWait(8, {
            self.ed.slashBlockId == nil
        }) { closed in
            shut = closed && !self.ed.slashBrowse
            self.ed.applySlash("bold")
        }
        step(0.5) {
            let t = self.lxText()
            self.lxVerdict("brw-crossblock",
                ok && shut && t == before,
                "closed=\(shut) text=[\(t)]")
        }
    }

    // ── 项1 (e) 面板在位撤销不执行 ──
    func lxBrowseUndo() {
        var ok = true
        mhbEnter(4, text: "甲乙丙丁") { o in
            if !o { ok = false }
        }
        step(0.6) {
            self.ed.pushHistory()
            self.ed.openSlashBrowse()
        }
        step(0.4) {
            if let b = self.mhbTarget() {
                self.type("新", into: b)
            }
        }
        step(0.5) { self.ed.undo() }
        var closed = false
        var afterUndo = ""
        step(0.6) {
            closed = self.ed.slashBlockId == nil
                && !self.ed.slashBrowse
            afterUndo = self.lxText()
            self.ed.applySlash("bold")
        }
        step(0.5) {
            let t = self.lxText()
            self.lxVerdict("brw-undo",
                ok && closed && t == afterUndo
                    && afterUndo == "甲乙丙丁",
                "closed=\(closed) text=[\(t)]")
        }
    }

    // ── 项2 映射级：> abc 点映射 ──
    func lxMixMapQuote() {
        step(0.3) {
            let b = self.para("lx-q", "> abc")
            let map = self.ed.materializeMixSegment(b)
            var pass = false
            var detail = "map=nil"
            if let map {
                let vals = [0, 1, 2, 3, 4, 5].map {
                    self.ed.mapMixOffset(map, $0)
                }
                pass = vals == [0, 0, 0, 1, 1, 1]
                    && map.groups.count == 1
                    && map.groups[0].bodyStart == 2
                    && map.groups[0].newPos == 0
                detail = "vals=\(vals)"
                    + " groups=\(map.groups.count)"
                    + " bodyStart="
                    + "\(map.groups.first?.bodyStart ?? -1)"
            }
            self.lxVerdict("mixmap-quote", pass,
                           detail)
        }
    }

    // ── 项2 映射级：区间三例 + 负对照 ──
    func lxMixMapRange() {
        step(0.3) {
            let b = self.para("lx-r", "> abc")
            let b2 = self.para("lx-r2", "> abc\ndef")
            var pass = false
            var detail = "map=nil"
            if let map = self.ed
                .materializeMixSegment(b),
               let map2 = self.ed
                .materializeMixSegment(b2) {
                func r(_ m: EditorModel.MixMap,
                       _ s: Int, _ l: Int)
                    -> [Int] {
                    let x = self.ed.mapMixRange(
                        m, start: s, len: l)
                    return [x.start, x.len]
                }
                let r1 = r(map, 3, 2)
                let r2 = r(map, 2, 1)
                let r3 = r(map, 0, 2)
                let whole = r(map, 0, 5)
                let outside = r(map2, 6, 2)
                let pt = self.ed.mapMixOffset(map2, 7)
                pass = r1 == [0, 1] && r2 == [0, 1]
                    && r3 == [0, 1]
                    && whole == [0, 1]
                    && outside == [2, 2] && pt == 3
                detail = "r1=\(r1) r2=\(r2) r3=\(r3)"
                    + " whole=\(whole)"
                    + " outside=\(outside) pt=\(pt)"
            }
            self.lxVerdict("mixmap-range", pass,
                           detail)
        }
    }

    // ── 项2 映射级：formula 组 ──
    func lxMixMapFormula() {
        step(0.3) {
            let b = self.para("lx-f", "a $x+1$ b")
            var pass = false
            var detail = "map=nil"
            if let map = self.ed
                .materializeMixSegment(b) {
                func m(_ x: Int) -> Int {
                    self.ed.mapMixOffset(map, x)
                }
                let r = self.ed.mapMixRange(
                    map, start: 3, len: 1)
                pass = map.groups.count == 1
                    && map.groups[0].bodyStart == 3
                    && map.groups[0].newPos == 2
                    && m(2) == 2 && m(3) == 2
                    && m(4) == 3 && m(8) == 4
                    && r.start == 2 && r.len == 1
                detail = "groups=\(map.groups.count)"
                    + " bodyStart="
                    + "\(map.groups.first?.bodyStart ?? -1)"
                    + " m2=\(m(2)) m3=\(m(3))"
                    + " m4=\(m(4)) m8=\(m(8))"
                    + " r=\(r.start)+\(r.len)"
            }
            self.lxVerdict("mixmap-formula", pass,
                           detail)
        }
    }

    // ── 项2 映射级：callout 组 ──
    func lxMixMapCallout() {
        step(0.3) {
            let b = self.para(
                "lx-c", "> [!NOTE] abc\n> def")
            var pass = false
            var detail = "map=nil"
            if let map = self.ed
                .materializeMixSegment(b) {
                func m(_ x: Int) -> Int {
                    self.ed.mapMixOffset(map, x)
                }
                let r = self.ed.mapMixRange(
                    map, start: 11, len: 2)
                pass = map.groups.count == 1
                    && map.groups[0].bodyStart == 10
                    && m(9) == 0 && m(10) == 0
                    && m(11) == 1
                    && r.start == 0 && r.len == 1
                detail = "groups=\(map.groups.count)"
                    + " bodyStart="
                    + "\(map.groups.first?.bodyStart ?? -1)"
                    + " m9=\(m(9)) m10=\(m(10))"
                    + " m11=\(m(11))"
                    + " r=\(r.start)+\(r.len)"
            }
            self.lxVerdict("mixmap-callout", pass,
                           detail)
        }
    }

    // ── 项2 行为级：选 bc 套 todo 种子落引用前 ──
    func lxBehaviorBcTodo() {
        var ok = true
        mhbEnter(0, text: "> abc") { o in
            if !o { ok = false }
        }
        step(0.5) { self.lxSelect(3, 2) }
        step(0.5) {
            self.ed.applySlashFromSelection("todo")
        }
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.lxVerdict("mix-bc-todo", false,
                               "target-missing")
                return
            }
            let atoms = self.mhbAtoms(b)
            self.lxVerdict("mix-bc-todo",
                ok && atoms == ["todo", "quote"],
                "atoms=\(atoms.joined(separator: ","))"
                + " text=[\(b.text.replacingOccurrences(of: BlockState.atomPlaceholder, with: "⟦A⟧"))]")
        }
    }

    // ── 项2 行为级：正文首插原子落其前 ──
    func lxBehaviorHeadInsert() {
        var ok = true
        mhbEnter(2, text: "> abc") { o in
            if !o { ok = false }
        }
        step(0.6) { self.ed.openSlashBrowse() }
        step(0.5) { self.ed.applySlash("todo") }
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.lxVerdict("mix-head-insert",
                               false, "target-missing")
                return
            }
            let atoms = self.mhbAtoms(b)
            self.lxVerdict("mix-head-insert",
                ok && atoms == ["todo", "quote"],
                "atoms=\(atoms.joined(separator: ","))"
                + " text=[\(b.text.replacingOccurrences(of: BlockState.atomPlaceholder, with: "⟦A⟧"))]")
        }
    }

    func planLineXA() {
        lxBrowseTypeBold()
        lxBrowseMoveAtom()
        lxBrowseSelWrap()
        lxBrowseCrossBlock()
        lxBrowseUndo()
        lxMixMapQuote()
        lxMixMapRange()
        lxMixMapFormula()
        lxMixMapCallout()
        lxBehaviorBcTodo()
        lxBehaviorHeadInsert()
    }
}
#endif
