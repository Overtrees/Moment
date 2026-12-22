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

    /// 真编辑入口：runs 与 node 同步（只改 node
    /// 会被 flushedNode 以旧 runs 覆回，非真路径）。
    func setText(_ text: String) {
        guard let ed = editor,
              let b = ed.blocks.first else { return }
        b.runs = text.isEmpty ? [] : [["text": text]]
        var n = b.node
        n["children"] = [["text": text]]
        b.node = n
        b.nodeVersion += 1
        ed.scheduleSave()
    }

    /// 防抖落盘条件等待：认 storage 直读反映
    /// 目标态（固定睡在慢机防抖未落即关页、
    /// 快机白等）。超时后仍续行，终态断言照
    /// 红不掩盖。
    func planWaitStored(
        _ check: @escaping (MemoItem?) -> Bool
    ) {
        stepWait(20, {
            check(self.library.storageParsedItems()?
                .first { $0.id == self.currentId })
        }) { _ in }
    }

    /// 新建一例：真漏斗打开，等在席对上号。
    func planCreate() {
        step(1.2) { self.createAndOpen() }
        stepWait(20, { self.editor != nil }) { ok in
            self.currentId = self.editor?.item.id ?? ""
            self.log("create seated=\(ok ? 1 : 0)"
                + " id=\(self.currentId)")
        }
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
        // 终态三面条件等待（关页收口异步落定
        // 后断言，超时照记实际值判红）。
        stepWait(20, {
            let id = self.currentId
            let inList = self.library.memos
                .contains { $0.id == id }
            let inStore = self.library
                .storageParsedItems()?
                .contains { $0.id == id } ?? false
            return inList == expectKept
                && inStore == expectKept
                && self.library
                    .pendingDeletions[id] == nil
        }) { _ in }
        step(0.1) {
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
            self.setText("body-only")
        }
        planWaitStored {
            $0?.blocks.first?.text == "body-only"
        }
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
            self.editor?.applyBgSheetColor("#123456", src: "sim")
        }
        planWaitStored { $0?.bgColor == "#123456" }
        planCloseAndAssert("bg-keep",
                           expectKept: true)
        // 6 编辑后删空回初始态：等值丢弃。
        planCreate()
        step(0.3) {
            self.setText("write-then-delete")
        }
        planWaitStored {
            $0?.blocks.first?.text
                == "write-then-delete"
        }
        step(0.1) {
            self.setText("")
        }
        planWaitStored {
            $0 == nil
                || $0?.blocks.first?.text.isEmpty
                    == true
        }
        planCloseAndAssert("edit-delete-discard",
                           expectKept: false)
        // 7 只加标签保存（hashtag 正文文本）。
        planCreate()
        step(0.3) {
            self.setText("#tagonly")
        }
        planWaitStored {
            $0?.blocks.first?.text == "#tagonly"
        }
        planCloseAndAssert("tag-keep",
                           expectKept: true)
        // 8 只改背景图保存。
        planCreate()
        step(0.3) {
            self.editor?.setBgImage("fid-empty-note")
        }
        planWaitStored {
            $0?.bgImageFileId == "fid-empty-note"
        }
        planCloseAndAssert("bgimg-keep",
                           expectKept: true)
        // 9 改背景后撤销回初始指纹：等值丢弃。
        planCreate()
        step(0.3) {
            self.editor?.applyBgSheetColor("#654321", src: "sim")
        }
        planWaitStored { $0?.bgColor == "#654321" }
        step(0.1) { self.editor?.undo() }
        planWaitStored {
            $0 == nil || $0?.bgColor == nil
        }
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
            // DONE 追加检查总数（E 路）：保留
            // "DONE lines=" 旧形，计数谓词与
            // workflow "empty-note .* PASS|FAIL"
            // 同式（create seated 行不入账）。
            self.log("DONE lines="
                + "\(self.lines.count + 1) "
                + SimCheckTally.suffix(
                    lines: self.lines,
                    prefix: "empty-note"))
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
