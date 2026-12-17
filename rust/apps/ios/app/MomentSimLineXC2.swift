// 跨段粘贴/撤销选区量测景（线X C2 项6）：
// 三段选区 × {纯文本对照、URL 成卡、结构化
// 原子、图片} 逐案断言块序/文本逐值、接合
// 光标、撤销一次文档与跨段选区双还原（选区
// 跨 ≥2 段且与原选区逐值相等）、重做光标落
// 接合处；负对照单段粘贴不变、列表跨项结构
// 化粘贴。选区经 runMap 双端偏移程序化置下
// （真用户路径的选区形态、非构造分叉），粘
// 贴走协调器真入口 handlePaste/handlePaste-
// Inlines/handlePasteImage 与 shouldChange
// 原生回落支。仅 sim 编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openLineXC2Scene() {
        let runner = LineXC2Runner(library: library)
        LineXC2Runner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}

final class LineXC2Runner {
    static var retained: LineXC2Runner?
    let library: Library
    var ed: EditorModel!
    var lines: [String] = []
    var fails = 0
    var passes = 0
    private var queue: [(Double, () -> Void)] = []
    /// 当前案原选区（setup 步写入、断言步读取；
    /// 计划期按值捕获会冻在初值 0+0）。
    var origSel = NSRange(location: 0, length: 0)

    init(library: Library) { self.library = library }

    func log(_ s: String) {
        lines.append(s)
        DiagLog.shared.log(.info, "LINEXC2 " + s)
        flush()
    }

    func check(_ name: String, _ ok: Bool,
               _ detail: String = "") {
        if ok { passes += 1 } else { fails += 1 }
        log("linex-c2 \(name) \(ok ? "PASS" : "FAIL")"
            + (detail.isEmpty ? "" : " " + detail))
    }

    private func flush() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-linex-c2.txt"),
            atomically: true, encoding: .utf8)
    }

    private func step(_ delay: Double,
                      _ body: @escaping () -> Void) {
        queue.append((delay, body))
    }

    private func runNext() {
        guard !queue.isEmpty else {
            log("DONE fails=\(fails) passes=\(passes)")
            SimScene.markReady("linex-c2", after: 0.5)
            return
        }
        let (delay, body) = queue.removeFirst()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay) {
            body()
            self.runNext()
        }
    }

    /// 有界等待条件成立后继续（超时记 FAIL 并
    /// 继续、不断链）。
    private func stepWait(
        _ name: String, timeout: Double = 6,
        cond: @escaping () -> Bool,
        body: @escaping () -> Void) {
        step(0.1) {
            let deadline = Date().addingTimeInterval(
                timeout)
            func poll() {
                if cond() {
                    body()
                } else if Date() > deadline {
                    self.check("wait-\(name)", false,
                               "timeout")
                    body()
                } else {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.3) {
                        poll()
                    }
                }
            }
            poll()
        }
    }

    func para(_ id: String, _ text: String)
        -> BlockState {
        BlockState(node: [
            "id": id, "type": "paragraph",
            "children": [["text": text]],
        ])
    }

    func start(push: (EditorModel) -> Void) {
        let item = MemoItem(
            id: "sim-linex-c2", title: "linex-c2",
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: [para("lc2-seed", "seed")])
        ed = EditorModel(item: item, library: library)
        push(ed)
        planPlain()
        planCard()
        planStructured()
        planImage()
        planSingleNeg()
        planListSpan()
        planEndAtSegStart()
        planArrowPreview()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) { self.runNext() }
    }

    /// 新案重置：三段文档 + 历史清零（派生接线
    /// 随新核心重接）+ 等游程注册。
    private func reset3(_ tag: String) {
        step(0.2) {
            self.ed.blocks = [
                self.para("lc2-a", "AAAA"),
                self.para("lc2-b", "BBBB"),
                self.para("lc2-c", "CCCC"),
            ]
            self.resetHistory()
        }
        stepWait("tv-\(tag)") {
            self.tvRc()?.1.runMap.segments.count == 3
        } body: {}
    }

    private func resetHistory() {
        ed.history = UndoHistoryCore<[String: Any]>()
        ed.history.selDeriver = { before, after in
            EditorModel.deriveSpanSels(
                before: before, after: after)?.after
        }
        ed.focusBlockId = nil
        ed.pendingCaretOffset = nil
        ed.pendingSelectionLength = 0
        ed.pendingSpanRestore = nil
    }

    private func tvRc()
        -> (EditorTextView, RunCoordinator)? {
        guard let tv = ed.tvForBlock("lc2-a")
            ?? ed.tvForBlock("lc2-i1"),
              let rc = tv.runCoordinator
        else { return nil }
        return (tv, rc)
    }

    /// 跨三段选区 A@2..C@2（before=AA、after=CC）
    /// 程序化置下并落会话于首段。
    private func selectSpan3() -> NSRange? {
        guard let (tv, rc) = tvRc(),
              let s = rc.runMap.offset(
                  blockId: "lc2-a", local: 2),
              let e = rc.runMap.offset(
                  blockId: "lc2-c", local: 2)
        else { return nil }
        _ = tv.becomeFirstResponder()
        ed.landEditingSession(
            to: "lc2-a", via: "linex-c2")
        let r = NSRange(location: s, length: e - s)
        tv.selectedRange = r
        return r
    }

    /// 投递链状态账（失败判读：焦点意图/持焦/
    /// 段数/跨段 pending 是否在位）。
    private func stateDetail(_ tv: EditorTextView,
                             _ rc: RunCoordinator) -> String {
        "focus=\(ed.focusBlockId ?? "nil") "
            + "pend=\(ed.pendingCaretOffset ?? -1) "
            + "fr=\(tv.isFirstResponder) "
            + "segs=\(rc.runMap.segments.count) "
            + "spanPend=\(ed.pendingSpanRestore != nil)"
    }

    private func texts() -> [String] {
        ed.blocks.map { $0.text }
    }

    private func types() -> [String] {
        ed.blocks.map { $0.type }
    }

    /// 撤销双还原断言：文档三段逐值 + 选区与
    /// 原跨段选区逐值相等且跨 ≥2 段 + 一步恰
    /// 尽（canUndo 假）。
    private func checkUndoSpan(_ tag: String) {
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("\(tag)-undo-tv", false)
                return
            }
            let sel = tv.selectedRange
            let segs = rc.runMap.segmentIndices(
                intersecting: sel).count
            self.check(
                "\(tag)-undo-doc",
                self.texts() == ["AAAA", "BBBB", "CCCC"]
                    && self.types() == [
                        "paragraph", "paragraph",
                        "paragraph"],
                "texts=\(self.texts())")
            self.check(
                "\(tag)-undo-sel",
                sel == self.origSel && segs >= 2,
                "sel=\(sel.location)+\(sel.length) "
                    + "orig=\(self.origSel.location)+\(self.origSel.length) "
                    + "segs=\(segs) "
                    + self.stateDetail(tv, rc))
            self.check(
                "\(tag)-undo-onestep",
                !self.ed.canUndo,
                "canUndo=\(self.ed.canUndo)")
        }
    }

    // ── 案1 纯文本对照（原生回落 replaceRunSpan）──
    private func planPlain() {
        reset3("plain")
        step(0.3) {
            guard let r = self.selectSpan3(),
                  let (tv, _) = self.tvRc(),
                  let del = tv.delegate
            else {
                self.check("plain-setup", false)
                return
            }
            self.origSel = r
            // 非卡文本：handlePaste 回 false 后走
            // shouldChange 原生支（super.paste 同
            // 漏斗）——跨段由 replaceRunSpan 消费。
            let consumed = del.textView?(
                tv, shouldChangeTextIn: r,
                replacementText: "XY") ?? true
            self.check("plain-consumed", !consumed)
        }
        step(0.7) {
            guard let (tv, _) = self.tvRc()
            else {
                self.check("plain-tv", false)
                return
            }
            self.check(
                "plain-doc",
                self.texts() == ["AAXYCC"],
                "texts=\(self.texts())")
            self.check(
                "plain-caret",
                tv.selectedRange
                    == NSRange(location: 4, length: 0),
                "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length)")
        }
        step(0.3) { self.ed.undo() }
        checkUndoSpan("plain")
        step(0.3) { self.ed.redo() }
        step(0.7) {
            guard let (tv, _) = self.tvRc()
            else {
                self.check("plain-redo-tv", false)
                return
            }
            self.check(
                "plain-redo",
                self.texts() == ["AAXYCC"]
                    && tv.selectedRange
                        == NSRange(location: 4,
                                   length: 0),
                "texts=\(self.texts()) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length)")
        }
    }

    // ── 案2 URL 成卡 ──────────────────────────
    private func planCard() {
        reset3("card")
        step(0.3) {
            guard let r = self.selectSpan3(),
                  let (tv, rc) = self.tvRc()
            else {
                self.check("card-setup", false)
                return
            }
            self.origSel = r
            let ok = rc.handlePaste(
                text: "https://example.com/a",
                tv: tv)
            self.check("card-consumed", ok)
        }
        step(0.7) {
            self.check(
                "card-doc",
                self.types() == [
                    "paragraph", "link-card",
                    "paragraph"]
                    && self.texts() == ["AA", "", "CC"],
                "types=\(self.types()) "
                    + "texts=\(self.texts())")
        }
        step(0.3) { self.ed.undo() }
        checkUndoSpan("card")
        step(0.3) { self.ed.redo() }
        step(0.7) {
            // 尾段自成游程：光标断言取尾段自身视
            // 图的段首（接合处 = 尾段起点）。
            guard let afterId = self.ed.blocks
                      .last?.id,
                  let tv = self.ed.tvForBlock(afterId),
                  let rc = tv.runCoordinator,
                  let seg = rc.runMap.segment(
                      forBlockId: afterId)
            else {
                self.check("card-redo-tv", false)
                return
            }
            self.check(
                "card-redo",
                self.types() == [
                    "paragraph", "link-card",
                    "paragraph"]
                    && tv.selectedRange
                        == NSRange(
                            location: seg.range.location,
                            length: 0),
                "types=\(self.types()) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + "afterSeg=\(seg.range.location)")
        }
    }

    // ── 案3 结构化原子 ────────────────────────
    private func planStructured() {
        reset3("structured")
        step(0.3) {
            guard let r = self.selectSpan3(),
                  let (tv, rc) = self.tvRc()
            else {
                self.check("structured-setup", false)
                return
            }
            self.origSel = r
            let atom = BlockState.makeInlineAtom(
                type: "quote", text: "QATOM")
            let children: [[String: Any]] = [
                ["text": "P"], atom, ["text": "Q"],
            ]
            let ok = rc.handlePasteInlines(
                children: children, tv: tv)
            self.check("structured-consumed", ok)
        }
        step(0.7) {
            guard let (tv, _) = self.tvRc(),
                  let head = self.ed.blocks.first
            else {
                self.check("structured-tv", false)
                return
            }
            let atoms = head.runs.filter {
                $0["_atom"] != nil
            }.count
            self.check(
                "structured-doc",
                self.ed.blocks.count == 1
                    && head.text == "AAP\u{FFFC}QCC"
                    && atoms == 1
                    && head.expandedText
                        .contains("QATOM"),
                "n=\(self.ed.blocks.count) "
                    + "text=\(head.text) "
                    + "atoms=\(atoms)")
            self.check(
                "structured-caret",
                tv.selectedRange
                    == NSRange(location: 5, length: 0),
                "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length)")
        }
        step(0.3) { self.ed.undo() }
        checkUndoSpan("structured")
        step(0.3) { self.ed.redo() }
        step(0.7) {
            guard let (tv, _) = self.tvRc(),
                  let head = self.ed.blocks.first
            else {
                self.check("structured-redo-tv", false)
                return
            }
            self.check(
                "structured-redo",
                self.ed.blocks.count == 1
                    && head.text == "AAP\u{FFFC}QCC"
                    && tv.selectedRange
                        == NSRange(location: 5,
                                   length: 0),
                "text=\(head.text) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length)")
        }
    }

    // ── 案4 图片 ──────────────────────────────
    private func planImage() {
        reset3("image")
        step(0.3) {
            guard let r = self.selectSpan3(),
                  let (_, rc) = self.tvRc()
            else {
                self.check("image-setup", false)
                return
            }
            self.origSel = r
            // 1×1 透明 PNG（入店真路径）。
            let png = Data(base64Encoded:
                "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg==")
                ?? Data()
            let ok = rc.handlePasteImage(data: png)
            self.check("image-consumed", ok)
        }
        step(0.9) {
            self.check(
                "image-doc",
                self.types() == [
                    "paragraph", "image", "paragraph"]
                    && self.texts() == ["AACC", "", ""],
                "types=\(self.types()) "
                    + "texts=\(self.texts())")
        }
        step(0.3) { self.ed.undo() }
        checkUndoSpan("image")
        step(0.3) { self.ed.redo() }
        step(0.9) {
            guard let tailId = self.ed.blocks.last?.id,
                  let tv = self.ed.tvForBlock(tailId),
                  let rc = tv.runCoordinator,
                  let seg = rc.runMap.segment(
                      forBlockId: tailId)
            else {
                self.check("image-redo-tv", false)
                return
            }
            self.check(
                "image-redo",
                self.types() == [
                    "paragraph", "image", "paragraph"]
                    && tv.selectedRange
                        == NSRange(
                            location: seg.range.location,
                            length: 0),
                "types=\(self.types()) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length)")
        }
    }

    // ── 负对照 单段粘贴不变 ───────────────────
    private func planSingleNeg() {
        reset3("single")
        step(0.3) {
            guard let (tv, rc) = self.tvRc(),
                  let s = rc.runMap.offset(
                      blockId: "lc2-b", local: 1),
                  let e = rc.runMap.offset(
                      blockId: "lc2-b", local: 3)
            else {
                self.check("single-setup", false)
                return
            }
            _ = tv.becomeFirstResponder()
            self.ed.landEditingSession(
                to: "lc2-b", via: "linex-c2")
            self.origSel = NSRange(location: s, length: e - s)
            tv.selectedRange = self.origSel
            let atom = BlockState.makeInlineAtom(
                type: "quote", text: "SNEG")
            let ok = rc.handlePasteInlines(
                children: [["text": "P"], atom,
                           ["text": "Q"]],
                tv: tv)
            self.check("single-consumed", ok)
        }
        step(0.7) {
            self.check(
                "single-doc",
                self.texts() == [
                    "AAAA", "BP\u{FFFC}QB", "CCCC"],
                "texts=\(self.texts())")
        }
        step(0.3) { self.ed.undo() }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("single-undo-tv", false)
                return
            }
            let segs = rc.runMap.segmentIndices(
                intersecting: tv.selectedRange).count
            self.check(
                "single-undo",
                self.texts() == ["AAAA", "BBBB", "CCCC"]
                    && tv.selectedRange == self.origSel
                    && segs == 1
                    && !self.ed.canUndo,
                "texts=\(self.texts()) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + "segs=\(segs)")
        }
    }

    // ── 负对照 列表跨项结构化粘贴 ─────────────
    private func planListSpan() {
        step(0.2) {
            let list = BlockState(node: [
                "id": "lc2-list", "type": "bulleted-list",
                "children": [
                    ["id": "lc2-i1", "type": "list-item",
                     "children": [["text": "IIII"]]],
                    ["id": "lc2-i2", "type": "list-item",
                     "children": [["text": "JJJJ"]]],
                    ["id": "lc2-i3", "type": "list-item",
                     "children": [["text": "KKKK"]]],
                ],
            ])
            self.ed.blocks = [list]
            self.resetHistory()
        }
        stepWait("tv-list") {
            self.tvRc()?.1.runMap.segments.count == 3
        } body: {}
        step(0.3) {
            guard let (tv, rc) = self.tvRc(),
                  let s = rc.runMap.offset(
                      blockId: "lc2-i1", local: 2),
                  let e = rc.runMap.offset(
                      blockId: "lc2-i3", local: 2)
            else {
                self.check("list-setup", false)
                return
            }
            _ = tv.becomeFirstResponder()
            self.ed.landEditingSession(
                to: "lc2-i1", via: "linex-c2")
            self.origSel = NSRange(location: s, length: e - s)
            tv.selectedRange = self.origSel
            let atom = BlockState.makeInlineAtom(
                type: "quote", text: "LATOM")
            let ok = rc.handlePasteInlines(
                children: [["text": "P"], atom,
                           ["text": "Q"]],
                tv: tv)
            self.check("list-consumed", ok)
        }
        step(0.7) {
            let items = self.ed.blocks.first?
                .itemStates.map { $0.text } ?? []
            self.check(
                "list-doc",
                items == ["IIP\u{FFFC}QKK"],
                "items=\(items)")
        }
        step(0.3) { self.ed.undo() }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("list-undo-tv", false)
                return
            }
            let items = self.ed.blocks.first?
                .itemStates.map { $0.text } ?? []
            let segs = rc.runMap.segmentIndices(
                intersecting: tv.selectedRange).count
            self.check(
                "list-undo",
                items == ["IIII", "JJJJ", "KKKK"]
                    && tv.selectedRange == self.origSel
                    && segs >= 2
                    && !self.ed.canUndo,
                "items=\(items) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + "segs=\(segs) "
                    + self.stateDetail(tv, rc))
        }
        step(0.3) { self.ed.redo() }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("list-redo-tv", false)
                return
            }
            let items = self.ed.blocks.first?
                .itemStates.map { $0.text } ?? []
            self.check(
                "list-redo",
                items == ["IIP\u{FFFC}QKK"]
                    && tv.selectedRange
                        == NSRange(location: 5,
                                   length: 0),
                "items=\(items) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + self.stateDetail(tv, rc))
        }
    }

    // ── 案7 终点段首归一（线 P 异常2）─────────
    // 选区 A@0..B@0（终点在后段段首、后段未被
    // 选中）× {多行粘贴、回车、单行粘贴}：后段
    // 恒原样保存成独立段，不得并入插入末行被
    // 吞；回车不立空尾段、光标落后段段首。
    private func selectEndAtSegStart() -> NSRange? {
        guard let (tv, rc) = tvRc(),
              let s = rc.runMap.offset(
                  blockId: "lc2-a", local: 0),
              let e = rc.runMap.offset(
                  blockId: "lc2-b", local: 0)
        else { return nil }
        _ = tv.becomeFirstResponder()
        ed.landEditingSession(
            to: "lc2-a", via: "linex-c2")
        let r = NSRange(location: s, length: e - s)
        tv.selectedRange = r
        return r
    }

    private func planEndAtSegStart() {
        // E1 多行粘贴。
        reset3("endseg-multi")
        step(0.3) {
            guard let r = self.selectEndAtSegStart(),
                  let (tv, _) = self.tvRc(),
                  let del = tv.delegate
            else {
                self.check("endseg-multi-setup", false)
                return
            }
            let consumed = del.textView?(
                tv, shouldChangeTextIn: r,
                replacementText: "X1\nX2") ?? true
            self.check("endseg-multi-consumed",
                       !consumed)
        }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("endseg-multi-tv", false)
                return
            }
            self.check(
                "endseg-multi-doc",
                self.texts()
                    == ["X1", "X2", "BBBB", "CCCC"],
                "texts=\(self.texts())")
            let loc = rc.runMap.locate(
                tv.selectedRange.location)
            self.check(
                "endseg-multi-caret",
                loc?.block.text == "X2"
                    && loc?.local == 2
                    && tv.selectedRange.length == 0,
                "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + self.stateDetail(tv, rc))
        }
        // E2 回车。
        reset3("endseg-enter")
        step(0.3) {
            guard let r = self.selectEndAtSegStart(),
                  let (tv, _) = self.tvRc(),
                  let del = tv.delegate
            else {
                self.check("endseg-enter-setup", false)
                return
            }
            let consumed = del.textView?(
                tv, shouldChangeTextIn: r,
                replacementText: "\n") ?? true
            self.check("endseg-enter-consumed",
                       !consumed)
        }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("endseg-enter-tv", false)
                return
            }
            self.check(
                "endseg-enter-doc",
                self.texts() == ["", "BBBB", "CCCC"],
                "texts=\(self.texts())")
            let loc = rc.runMap.locate(
                tv.selectedRange.location)
            self.check(
                "endseg-enter-caret",
                loc?.block.id == "lc2-b"
                    && loc?.local == 0
                    && tv.selectedRange.length == 0,
                "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + self.stateDetail(tv, rc))
        }
        // E3 单行粘贴。
        reset3("endseg-single")
        step(0.3) {
            guard let r = self.selectEndAtSegStart(),
                  let (tv, _) = self.tvRc(),
                  let del = tv.delegate
            else {
                self.check("endseg-single-setup", false)
                return
            }
            let consumed = del.textView?(
                tv, shouldChangeTextIn: r,
                replacementText: "XY") ?? true
            self.check("endseg-single-consumed",
                       !consumed)
        }
        step(0.7) {
            guard let (tv, rc) = self.tvRc()
            else {
                self.check("endseg-single-tv", false)
                return
            }
            self.check(
                "endseg-single-doc",
                self.texts() == ["XY", "BBBB", "CCCC"],
                "texts=\(self.texts())")
            let loc = rc.runMap.locate(
                tv.selectedRange.location)
            self.check(
                "endseg-single-caret",
                loc?.block.id == "lc2-a"
                    && loc?.local == 2
                    && tv.selectedRange.length == 0,
                "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + self.stateDetail(tv, rc))
        }
    }

    // ── 案8 方向键入预览段（线 P 异常1 iOS 面）──
    // 预览段在导航序列内不跳段：↓ 落段首、↑ 落
    // 段尾（focusCaretEnd 按方向置，旧恒段首使
    // ↑ 错行）。落点列精确映射待预览承载命中面
    // 暴露，登记遗留、本景锁行边缘落点。
    private func planArrowPreview() {
        step(0.2) {
            self.ed.blocks = [
                self.para("lc2-a", "AAAA"),
                self.para("lc2-md", "光标**目标**行"),
                self.para("lc2-c", "CCCC"),
            ]
            self.resetHistory()
        }
        stepWait("tv-arrow-preview") {
            self.ed.tvForBlock("lc2-a") != nil
                && self.ed.tvForBlock("lc2-c") != nil
        } body: {}
        step(0.4) {
            guard let tv = self.ed.tvForBlock("lc2-c")
            else {
                self.check("arrow-up-setup", false)
                return
            }
            _ = tv.becomeFirstResponder()
            self.ed.landEditingSession(
                to: "lc2-c", via: "linex-c2")
            self.ed.focusCaretEnd = false
            tv.selectedRange = NSRange(
                location: 0, length: 0)
            let consumed = self.ed.crossBlockArrow(
                tv: tv, blockId: "lc2-c", dir: "↑")
            self.check("arrow-up-consumed", consumed)
            self.check(
                "arrow-up-focus",
                self.ed.focusBlockId == "lc2-md"
                    && self.ed.focusCaretEnd,
                "focus=\(self.ed.focusBlockId ?? "nil") "
                    + "caretEnd=\(self.ed.focusCaretEnd)")
        }
        step(0.7) {
            guard let tv = self.ed.tvForBlock("lc2-a")
            else {
                self.check("arrow-down-setup", false)
                return
            }
            _ = tv.becomeFirstResponder()
            self.ed.landEditingSession(
                to: "lc2-a", via: "linex-c2")
            // 清上案落点旗残留：本案断言认本趟写入。
            self.ed.focusCaretEnd = false
            let len = (tv.text as NSString).length
            tv.selectedRange = NSRange(
                location: len, length: 0)
            let consumed = self.ed.crossBlockArrow(
                tv: tv, blockId: "lc2-a", dir: "↓")
            self.check("arrow-down-consumed", consumed)
            self.check(
                "arrow-down-focus",
                self.ed.focusBlockId == "lc2-md"
                    && !self.ed.focusCaretEnd,
                "focus=\(self.ed.focusBlockId ?? "nil") "
                    + "caretEnd=\(self.ed.focusCaretEnd)")
        }
    }
}
#endif
