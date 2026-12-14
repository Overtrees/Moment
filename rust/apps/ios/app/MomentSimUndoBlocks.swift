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
        ed.applyBgSheetColor("#FF0000")
        check("bg-set", ed.bgColor == "#FF0000")
        ed.undo()
        check("bg-undo", ed.bgColor == nil)
        ed.redo()
        check("bg-redo", ed.bgColor == "#FF0000")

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
#endif
