// MomentEditorRunSpan.swift：RunCoordinator 作用域拆分（跨段替换面）
// [216] 体量锁拆分（0.9.123 合流门）：跨段替换单点 replaceRunSpan
// 及其私有助手（接合落点/段删除/新块插入/新块构造）自
// MomentEditorRunCoordinator.swift 迁出，纯搬移、行为等价；
// 访问级不变（replaceRunSpan internal、四助手 private 同文件内消费）。
import Foundation
import SwiftUI
import UIKit

extension RunCoordinator {
    // ── 跨段替换单点 ───────────────────────────

    /// 跨段替换（EDIT replace run-span）：range
    /// 覆盖 ≥1 分隔符的整段替换/删除/跨段粘贴。
    /// 语义（原生文本视图的模型对应）：首段保型
    /// 吃 [首段头 + 插入首行]、尾段保型吃 [插入
    /// 末行 + 尾段尾]、中间行成新段落（列表游程
    /// 内成新项）、全覆盖的中间段整删。历史恰压
    /// 一次（pushHistory 单点）、落点落接合处。
    /// 返回接合点 (块, 字符偏移)——跨段回车两拍
    /// 分发消费；纯替换面忽略返回值。
    @discardableResult
    func replaceRunSpan(
        tv: UITextView, range: NSRange, text: String
    ) -> (block: BlockState, caretChar: Int)? {
        guard let ed = editor,
              let start = runMap.locate(range.location),
              let end = runMap.locate(
                range.location + range.length),
              let headSeg = runMap.segment(
                forBlockId: start.block.id),
              let tailSeg = runMap.segment(
                forBlockId: end.block.id)
        else { return nil }
        let head = start.block
        let tail = end.block
        let storage = tv.textStorage
        let headAttr = storage.attributedSubstring(
            from: NSRange(
                location: headSeg.range.location,
                length: start.local))
        let tailAttr = storage.attributedSubstring(
            from: NSRange(
                location: tailSeg.range.location
                    + end.local,
                length: tailSeg.range.length - end.local))
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
        ed.pushHistory()
        let headBase = Marks.baseFont(for: head)
        func plainAttr(_ s: String, base: UIFont,
                       block: BlockState)
            -> NSAttributedString {
            NSAttributedString(
                string: s,
                attributes: [
                    .font: base,
                    .foregroundColor: BlockTextView
                        .baseColorUI(for: block),
                ])
        }
        // 容器（顶层块序 / 列表项序）与下标。
        let headIdx = runMap.segments.firstIndex {
            $0.block.id == head.id
        } ?? 0
        let tailIdx = runMap.segments.firstIndex {
            $0.block.id == tail.id
        } ?? headIdx
        var deleted = 0
        if lines.count == 1 {
            // 单行替换：首尾合一——首段吃全部、尾
            // 段与中间段整删（head == tail 时即段
            // 内大区间替换，不删块）。
            let merged = NSMutableAttributedString(
                attributedString: headAttr)
            merged.append(plainAttr(
                lines[0], base: headBase, block: head))
            merged.append(tailAttr)
            head.runs = Marks.runs(
                from: merged, base: headBase,
                suppressStrikethrough: head.type == "todo"
                    && head.checked)
            head.text = merged.string
            head.nodeVersion += 1
            if tailIdx > headIdx {
                deleted = tailIdx - headIdx
                removeSegments(
                    from: headIdx + 1, through: tailIdx)
            }
            let caret = headAttr.length
                + (lines[0] as NSString).length
            focusJunction(ed, block: head,
                          utf16: caret)
            DiagLog.shared.log(.info,
                "EDIT replace run-span head=\(head.id) "
                + "tail=\(tail.id) del=\(deleted) "
                + "lines=1")
            ed.scheduleSave()
            presentFromModel(reason: "span")
            return (head, EditorModel.charOffset(
                text: head.text, utf16Offset: caret))
        }
        // 多行：首段吃首行、中间行成新块、尾段吃
        // 末行 + 尾（尾段恒存活保型）。
        let headMerged = NSMutableAttributedString(
            attributedString: headAttr)
        headMerged.append(plainAttr(
            lines[0], base: headBase, block: head))
        head.runs = Marks.runs(
            from: headMerged, base: headBase,
            suppressStrikethrough: head.type == "todo"
                && head.checked)
        head.text = headMerged.string
        head.nodeVersion += 1
        let tailBase = Marks.baseFont(for: tail)
        let tailMerged = NSMutableAttributedString()
        tailMerged.append(plainAttr(
            lines[lines.count - 1], base: tailBase,
            block: tail))
        tailMerged.append(tailAttr)
        tail.runs = Marks.runs(
            from: tailMerged, base: tailBase,
            suppressStrikethrough: tail.type == "todo"
                && tail.checked)
        tail.text = tailMerged.string
        tail.nodeVersion += 1
        // 全覆盖中间段整删（首尾之间的段）。
        if tailIdx > headIdx + 1 {
            deleted = tailIdx - headIdx - 1
            removeSegments(
                from: headIdx + 1, through: tailIdx - 1)
        }
        // 中间行新块（插于首段后、尾段前）。
        var newBlocks: [BlockState] = []
        for line in lines[1..<lines.count - 1] {
            newBlocks.append(makeSpanBlock(
                text: line, head: head))
        }
        if !newBlocks.isEmpty {
            insertBlocks(newBlocks, after: head)
        }
        let caret = (lines[lines.count - 1]
            as NSString).length
        focusJunction(ed, block: tail, utf16: caret)
        DiagLog.shared.log(.info,
            "EDIT replace run-span head=\(head.id) "
            + "tail=\(tail.id) del=\(deleted) "
            + "lines=\(lines.count)")
        ed.scheduleSave()
        presentFromModel(reason: "span")
        return (tail, EditorModel.charOffset(
            text: tail.text, utf16Offset: caret))
    }

    /// 接合落点投递：focusBlockId 意图 + pending-
    /// CaretOffset（字符口径，消费面换算单点）。
    private func focusJunction(
        _ ed: EditorModel, block: BlockState,
        utf16: Int) {
        ed.focusBlockId = block.id
        ed.focusCaretEnd = false
        ed.pendingCaretOffset = EditorModel.charOffset(
            text: block.text, utf16Offset: utf16)
        ed.pendingSelectionLength = 0
    }

    /// 段删除（容器差分）：顶层自 editor.blocks
    /// 删、列表游程自宿主 itemStates 删（嵌套子
    /// 游程的段不在本游程映射内、不经此面）。
    private func removeSegments(
        from lo: Int, through hi: Int) {
        guard let ed = editor, lo <= hi else { return }
        let ids = runMap.segments[lo...hi].map {
            $0.block.id
        }
        if let list = listHost {
            list.itemStates.removeAll {
                ids.contains($0.id)
            }
            list.nodeVersion += 1
        } else {
            ed.blocks.removeAll { ids.contains($0.id) }
        }
    }

    /// 中间行新块插入（首段之后）：节点构造与
    /// splitBlock 同式（新 id、纯文本 children）。
    private func insertBlocks(
        _ newBlocks: [BlockState], after head: BlockState
    ) {
        guard let ed = editor else { return }
        if let list = listHost {
            if let i = list.itemStates.firstIndex(
                where: { $0.id == head.id }) {
                list.itemStates.insert(
                    contentsOf: newBlocks, at: i + 1)
            } else {
                list.itemStates.append(contentsOf: newBlocks)
            }
            list.nodeVersion += 1
        } else if let i = ed.blocks.firstIndex(
            where: { $0.id == head.id }) {
            ed.blocks.insert(
                contentsOf: newBlocks, at: i + 1)
        } else {
            ed.blocks.append(contentsOf: newBlocks)
        }
    }

    /// 中间行新块构造：顶层 = paragraph、列表游
    /// 程 = list-item（与 splitBlock 的新块节点
    /// 同式）。
    private func makeSpanBlock(
        text: String, head: BlockState) -> BlockState {
        let type = listHost != nil
            ? "list-item" : "paragraph"
        let node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": type,
            "children": [["text": text]],
        ]
        let nb = BlockState(node: node)
        nb.text = text
        nb.runs = [["text": text]]
        return nb
    }

    // ── 未同步原生变更归属（fix_ios_quote_
    // edit_exit 二报，27.2 模拟器 Diag 实证
    // run 48498099922）：insertText/听写等
    // 不经 shouldChange 的原生写入无
    // pendingEdit 账，选区回调先于 didChange
    // 到达——段末插入一位光标越界落尾随段
    // 起点，旧形态会话先迁尾随段（EDIT md
    // leave via=commit-other-block）、
    // didChange 再以光标 locate 误归尾随段
    // 同步（EDIT run sync-fallback），引用
    // 转 preview 且字符不入引用。真机制非
    // 失焦清会话、非插入回滚：活串与段账的
    // 长度差即在途变更的见证——差非零时选
    // 区非焦点转移事实（与 pendingEdit 在
    // 途同口径），didChange 同步目标按插入
    // 点（光标回退 delta）归属编辑段。

    /// 活串与段账长度差（未同步原生变更量）。
    func unsyncedDelta(_ tv: UITextView) -> Int {
        tv.textStorage.length - runMap.length
    }

    /// didChange 缺 pendingEdit 账时的同步
    /// 目标：插入点落在编辑段内（含段末界）
    /// 即归编辑段，否则回光标 locate 兜底。
    func syncFallbackTarget(
        _ tv: UITextView
    ) -> String? {
        let delta = unsyncedDelta(tv)
        if delta != 0,
           let eid = editor?.editingBlockId,
           let seg = runMap.segment(
               forBlockId: eid) {
            let sel = tv.selectedRange.location
            let point = delta > 0 ? sel - delta : sel
            if point >= seg.range.location,
               point <= seg.range.location
                   + seg.range.length {
                DiagLog.shared.logOnce(
                    "run-sync-editing", .info,
                    "EDIT run sync-editing \(eid) "
                    + "delta=\(delta)")
                return eid
            }
        }
        return runMap.locate(
            tv.selectedRange.location)?.block.id
    }
}
