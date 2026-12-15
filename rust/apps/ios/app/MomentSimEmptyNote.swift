// 新建空笔记丢弃景（empty-note）：真漏斗
// createAndOpen 新建、桥导航 close 真退出
// （pop→宿主 endSession 收口），逐例断言
// 列表/回收/落盘三面。仅 sim 构建编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openEmptyNoteScene() {
        let runner = EmptyNoteRunner(
            library: library,
            createAndOpen: { self.createAndOpen()
            },
            openMemo: { item in self.openMemo(item)
            })
        EmptyNoteRunner.retained = runner
        runner.start()
    }
}

final class EmptyNoteRunner {
    static var retained: EmptyNoteRunner?
    let library: Library
    let createAndOpen: () -> Void
    let openMemo: (MemoItem) -> Void
    var lines: [String] = []
    var steps: [(Double, () -> Bool)] = []
    var currentId = ""
    var keptIds: [String] = []

    init(library: Library,
         createAndOpen: @escaping () -> Void,
         openMemo: @escaping (MemoItem) -> Void) {
        self.library = library
        self.createAndOpen = createAndOpen
        self.openMemo = openMemo
    }

    func log(_ s: String) {
        lines.append(s)
        DiagLog.shared.log(.info, "EMPTYNOTE " + s)
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n")
            .write(
                to: dir.appendingPathComponent(
                    "audit-md-empty-note.txt"),
                atomically: true,
                encoding: .utf8)
    }

    func step(_ delay: Double,
              _ body: @escaping () -> Void) {
        steps.append((delay, { body(); return true }))
    }

    func stepWait(_ timeout: Double,
                  _ cond: @escaping () -> Bool,
                  _ body: @escaping (Bool) -> Void) {
        var left = max(1, Int(timeout / 0.25))
        steps.append((0.25, {
            if cond() { body(true); return true }
            left -= 1
            if left <= 0 { body(false); return true }
            return false
        }))
    }

    func runNext() {
        guard !steps.isEmpty else { return }
        let (delay, body) = steps.removeFirst()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay) {
            if !body() {
                self.steps.insert((0.25, body), at: 0)
            }
            self.runNext()
        }
    }

    var editor: EditorModel? {
        EditorSeatRegistry.shared.currentEditor
    }

    /// 新建一例：真漏斗打开，等在席对上号。
    func planCreate() {
        step(1.2) { self.createAndOpen() }
        stepWait(20, { self.editor != nil }) { ok in
            self.currentId = self.editor?.item.id ?? ""
            self.log("create seated=\(ok ? 1 : 0)"
                + " id=\(self.currentId)")
        }
        step(0.8) {}
    }

    /// 真退出并断言终态三面：列表在位、回收
    /// 在位、落盘在位（storage 直读）。
    func planCloseAndAssert(
        _ name: String, expectKept: Bool
    ) {
        step(0.3) {
            BridgeNavigationChannel.shared
                .requestClose { _ in }
        }
        stepWait(20, {
            EditorSeatRegistry.shared
                .currentEditor == nil
        }) { _ in }
        step(0.6) {
            let id = self.currentId
            let inList = self.library.memos
                .contains { $0.id == id }
            let inRecycle = self.library
                .pendingDeletions[id] != nil
            let inStore = self.library
                .storageParsedItems()?
                .contains { $0.id == id } ?? false
            let pass = inList == expectKept
                && !inRecycle
                && inStore == expectKept
            if inList { self.keptIds.append(id) }
            self.log("empty-note \(name) "
                + "\(pass ? "PASS" : "FAIL")"
                + " list=\(inList ? 1 : 0)"
                + " recycle=\(inRecycle ? 1 : 0)"
                + " store=\(inStore ? 1 : 0)"
                + " expect=\(expectKept ? 1 : 0)")
        }
    }

    func start() {
        // 1 新建直接退出：列表无新条、不进回收。
        planCreate()
        planCloseAndAssert("pristine-discard",
                           expectKept: false)
        // 2 只改标题保存。
        planCreate()
        step(0.3) {
            self.editor?.title = "title-only"
            self.editor?.saveNow()
        }
        planCloseAndAssert("title-keep",
                           expectKept: true)
        // 3 只改正文保存（防抖落盘后退出）。
        planCreate()
        step(0.3) {
            guard let ed = self.editor,
                  let b = ed.blocks.first
            else { return }
            var n = b.node
            n["children"] = [["text": "body-only"]]
            b.node = n
            b.nodeVersion += 1
            ed.scheduleSave()
        }
        step(1.0) {}
        planCloseAndAssert("body-keep",
                           expectKept: true)
        // 4 只改头像保存。
        planCreate()
        step(0.3) {
            self.library.setAvatar(
                for: self.currentId,
                dataURL: "data:image/jpeg;base64,"
                    + "/9j/4AAQSkZJRg==")
        }
        planCloseAndAssert("avatar-keep",
                           expectKept: true)
        // 5 只改背景保存。
        planCreate()
        step(0.3) {
            self.editor?.applyBgSheetColor("#123456")
        }
        step(1.0) {}
        planCloseAndAssert("bg-keep",
                           expectKept: true)
        // 6 编辑后删空回初始态：等值丢弃。
        planCreate()
        step(0.3) {
            guard let ed = self.editor,
                  let b = ed.blocks.first
            else { return }
            var n = b.node
            n["children"] = [["text": "write-then-delete"]]
            b.node = n
            b.nodeVersion += 1
            ed.scheduleSave()
        }
        step(1.0) {
            guard let ed = self.editor,
                  let b = ed.blocks.first
            else { return }
            var n = b.node
            n["children"] = [["text": ""]]
            b.node = n
            b.nodeVersion += 1
            ed.scheduleSave()
        }
        step(1.0) {}
        planCloseAndAssert("edit-delete-discard",
                           expectKept: false)
        // 7 只加标签保存（hashtag 正文文本）。
        planCreate()
        step(0.3) {
            guard let ed = self.editor,
                  let b = ed.blocks.first
            else { return }
            var n = b.node
            n["children"] = [["text": "#tagonly"]]
            b.node = n
            b.nodeVersion += 1
            ed.scheduleSave()
        }
        step(1.0) {}
        planCloseAndAssert("tag-keep",
                           expectKept: true)
        // 8 只改背景图保存。
        planCreate()
        step(0.3) {
            self.editor?.setBgImage("fid-empty-note")
        }
        step(1.0) {}
        planCloseAndAssert("bgimg-keep",
                           expectKept: true)
        // 9 改背景后撤销回初始指纹：等值丢弃。
        planCreate()
        step(0.3) {
            self.editor?.applyBgSheetColor("#654321")
        }
        step(1.0) { self.editor?.undo() }
        step(1.0) {}
        planCloseAndAssert("undo-discard",
                           expectKept: false)
        // 10 存量空笔记打开退出不删（create 直建
        // 不武装，与用户新建漏斗分开）。
        step(0.6) {
            let item = self.library.create()
            self.currentId = item.id
            self.openMemo(item)
        }
        stepWait(20, { self.editor != nil }) { _ in }
        step(0.8) {}
        planCloseAndAssert("existing-keep",
                           expectKept: true)
        // 收尾清理保留夹具（静默定删不进回收）。
        step(0.6) {
            for id in self.keptIds {
                self.library.setAvatar(
                    for: id, dataURL: nil)
                if let item = self.library.memos
                    .first(where: { $0.id == id }) {
                    self.library.removeSilently(item)
                    self.library
                        .commitPendingDeletion(id: id)
                }
            }
            self.log("DONE lines=\(self.lines.count + 1)")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(
                    to: dir.appendingPathComponent(
                        "audit-md-empty-note.txt"),
                    atomically: true,
                    encoding: .utf8)
            SimScene.markReady("empty-note",
                               after: 0.5)
        }
        runNext()
    }
}
#endif
