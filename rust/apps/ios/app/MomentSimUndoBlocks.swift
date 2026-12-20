// 撤销补齐量测景（fix_ios_undo_blocks）：逐型
// 插入/删除/面板编辑/卡片直改/背景 → undo →
// redo 往返对账，仅 sim 编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openUndoBlocksScene() {
        let runner = UndoBlocksRunner(library: library)
        UndoBlocksRunner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}

final class UndoBlocksRunner {
    static var retained: UndoBlocksRunner?
    let library: Library
    var ed: EditorModel!
    var lines: [String] = []
    var fails = 0

    init(library: Library) { self.library = library }

    func log(_ s: String) {
        lines.append(s)
        DiagLog.shared.log(.info, "AUDITUNDO " + s)
    }

    func check(_ name: String, _ ok: Bool) {
        if !ok { fails += 1 }
        log("\(name) \(ok ? "PASS" : "FAIL")")
    }

    func types() -> [String] {
        ed.blocks.map { $0.type }
    }

    func start(push: (EditorModel) -> Void) {
        let para = BlockState(node: [
            "id": "ub-para", "type": "paragraph",
            "children": [["text": "plain"]]])
        let card = BlockState(node: [
            "id": "ub-card", "type": "imageTextRow",
            "text": "card-old", "children": []])
        let item = MemoItem(
            id: "sim-undo-blocks", title: "undo-blocks",
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: [para, card])
        ed = EditorModel(item: item, library: library)
        push(ed)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) { self.run() }
    }

    func run() {
        // 1 附件块插入 undo/redo
        ed.addAttachmentBlock(fileId: "f1",
                              name: "a.txt", size: 3)
        check("attach-insert",
              types().contains("attachment"))
        ed.undo()
        check("attach-undo",
              !types().contains("attachment"))
        ed.redo()
        check("attach-redo",
              types().contains("attachment"))
        ed.undo()

        // 2 块删除 undo/redo（拾起/菜单删除同单点）
        if let card = ed.blocks.first(
            where: { $0.id == "ub-card" }) {
            ed.deleteBlock(card)
        }
        check("card-delete",
              !ed.blocks.contains { $0.id == "ub-card" })
        ed.undo()
        check("card-delete-undo",
              ed.blocks.contains { $0.id == "ub-card" })
        ed.redo()
        check("card-delete-redo",
              !ed.blocks.contains { $0.id == "ub-card" })
        ed.undo()

        // 3 卡片 sheet 直改 node（无显式 pushHistory，
        // 统一事务基线捕获）
        if let card = ed.blocks.first(
            where: { $0.id == "ub-card" }) {
            card.node["text"] = "card-new"
            card.text = "card-new"
            ed.scheduleSave()
        }
        ed.undo()
        check("card-direct-undo",
              ed.blocks.first { $0.id == "ub-card" }?
                .node["text"] as? String == "card-old")
        ed.redo()
        check("card-direct-redo",
              ed.blocks.first { $0.id == "ub-card" }?
                .node["text"] as? String == "card-new")

        // 4 原子面板编辑 undo/redo
        if let para = ed.blocks.first(
            where: { $0.id == "ub-para" }) {
            let atom = BlockState.makeInlineAtom(
                type: "quote", text: "quote-old")
            para.runs = [["text": "x"],
                         BlockState.inlineAtomRun(atom)]
            para.text = "x\u{FFFC}"
            para.nodeVersion += 1
            ed.scheduleSave()
            ed.openAtomEdit(block: para, atom: atom)
            ed.atomEdit?.draft = "quote-new"
            ed.commitAtomEdit()
        }
        ed.undo()
        check("atom-panel-undo",
              ed.blocks.first { $0.id == "ub-para" }?
                .expandedText.contains("quote-old") == true)
        ed.redo()
        check("atom-panel-redo",
              ed.blocks.first { $0.id == "ub-para" }?
                .expandedText.contains("quote-new") == true)

        // 5 背景色 undo/redo（快照全集）
        ed.applyBgSheetColor("#FF0000", src: "sim")
        check("bg-set", ed.bgColor == "#FF0000")
        ed.undo()
        check("bg-undo", ed.bgColor == nil)
        ed.redo()
        check("bg-redo", ed.bgColor == "#FF0000")

        // 6 斜杠令牌整块撤销（线 BM）：令牌逐字
        // 键入（间隔 >600ms 爆发窗、中间态各成返
        // 回点）后斜杠插入原子——一次撤销须整块
        // 退回令牌前态（不回「/」令牌态、不逐字
        // 退），重做整块回来。真键入路（tv.insert-
        // Text 经 shouldChange 馈入 + didChange
        // 同步），非模型直写。
        let slashPara = BlockState(node: [
            "id": "ub-slash", "type": "paragraph",
            "children": [["text": "ab"]]])
        ed.blocks.append(slashPara)
        ed.editingBlockId = "ub-slash"
        ed.focusBlockId = "ub-slash"
        ed.pendingCaretOffset = 2
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.9) {
            guard let tv = self.ed.tvForBlock(
                "ub-slash") else {
                self.check("slash-whole-tv", false)
                self.finish()
                return
            }
            tv.becomeFirstResponder()
            tv.selectedRange = NSRange(
                location: tv.textStorage.length,
                length: 0)
            // 直写 append 的落盘捕获先行结算（基线
            // 推进到含 ub-slash 的当前态），深度基
            // 线只量令牌序列本身、不混入场景直写
            // 的捕获步。
            self.ed.saveNow()
            let depth0 = self.ed.history.undoDepth
            tv.insertText("/")
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.75) {
                tv.insertText("q")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.75) {
                    tv.insertText("u")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.4) {
                        self.ed.applySlash("quote")
                        let para = self.ed.blocks
                            .first {
                                $0.id == "ub-slash"
                            }
                        let hasAtom = para?.runs
                            .contains {
                                $0["_atom"] != nil
                            } == true
                        self.check(
                            "slash-whole-insert",
                            hasAtom)
                        // 整块边界恰一步：令牌逐字入
                        // 的中间返回点整组弹出、剥离
                        // 态返回点居顶（与首键返回点
                        // 同键去重），深度恒 base+1；
                        // 栈内 ub-slash 文本序列留痕
                        // 供判读。
                        let stackTexts = self.ed
                            .history.undoStack.map {
                                entry -> String in
                                let units = EditorModel
                                    .payloadTextUnits(
                                        entry.payload)
                                return units["ub-slash"]
                                    ?? "∅"
                            }
                        self.log("slash-whole-depth"
                            + " actual=\(self.ed.history.undoDepth)"
                            + " base=\(depth0)"
                            + " stack=\(stackTexts.joined(separator: "|"))")
                        self.check(
                            "slash-whole-depth",
                            self.ed.history
                                .undoDepth
                                == depth0 + 1)
                        self.ed.undo()
                        let afterUndo = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-undo",
                            afterUndo?.text == "ab")
                        // 二次撤销不得复活令牌态：再
                        // 退一步应回令牌序列之前（场
                        // 景直写 append 的捕获步，块
                        // 消失），永不回「/qu」中间
                        // 态。
                        self.ed.undo()
                        let afterUndo2 = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-undo2",
                            afterUndo2 == nil
                                || !(afterUndo2?
                                    .text
                                    .contains("/")
                                    ?? true))
                        self.ed.redo()
                        self.ed.redo()
                        let afterRedo = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-redo",
                            afterRedo?.runs.contains {
                                $0["_atom"] != nil
                            } == true)
                        self.finish()
                    }
                }
            }
        }
    }

    func finish() {
        log("DONE fails=\(fails)")
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-undo-blocks.txt"),
            atomically: true, encoding: .utf8)
        SimScene.markReady("undo-blocks", after: 0.5)
    }
}

// 原子输入态溢出景（fix_ios_atom_input_
// overflow）：四面型骨架单行起打长文本至
// 折行，打字同拍量面层 vs 段帧——面宽须
// 包住文本右缘+右内距（封顶容器）、面高
// 包住段高、光标在面内。同拍量测不给
// layoutSubviews 掩盖面层滞后。
extension AuditMdRunner {
    func planAtomInputOverflow() {
        let cases: [(String, String)] = [
            ("quote", "> short"),
            ("callout", "> [!note] short"),
            ("code", "```\nlet a"),
            ("math", "$$x"),
        ]
        let long = " I'm going back hhjkhhhjijhh"
            + " abcdefghijklmnopqrstuvwxyz"
            + " 0123456789 longlonglong"
        for (kind, seed) in cases {
            step(0.9) {
                self.ed.blocks = [
                    self.para("am-anchor", "anchor above"),
                    self.para("am-target", seed),
                    self.para("am-below", "below line"),
                ]
                self.ed.beginMdEdit(self.target())
            }
            step(0.9) {
                let b = self.target()
                self.type(long, into: b)
                // 同拍量测：type 返回即量，不等
                // 下一布局拍。
                var pass = false
                var detail = "notv"
                if let tv = self.ed.tvForBlock(b.id),
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let seg = rc.segmentFrames[b.id],
                   let face = rc.faceLayers[b.id] {
                    let wantW = min(
                        tv.bounds.width,
                        seg.maxX + T.mdFacePadH)
                    let caretX = tv.selectedTextRange
                        .map {
                            tv.caretRect(for: $0.end)
                                .maxX
                        } ?? -1
                    pass = face.frame.width
                            >= wantW - 1
                        && face.frame.height
                            >= seg.height - 1
                        && caretX
                            <= face.frame.maxX + 1
                    detail = "faceW="
                        + "\(self.fmt(face.frame.width))"
                        + " wantW=\(self.fmt(wantW))"
                        + " segMaxX="
                        + "\(self.fmt(seg.maxX))"
                        + " tvW="
                        + "\(self.fmt(tv.bounds.width))"
                        + " faceH="
                        + "\(self.fmt(face.frame.height))"
                        + " segH="
                        + "\(self.fmt(seg.height))"
                        + " caretX="
                        + "\(self.fmt(caretX))"
                }
                self.log("atom-overflow \(kind) "
                    + "\(pass ? "PASS" : "FAIL") "
                    + detail)
                self.measure(
                    "atom-overflow \(kind)", b)
                self.snap("atom-overflow", kind)
            }
        }
    }
}
#endif
