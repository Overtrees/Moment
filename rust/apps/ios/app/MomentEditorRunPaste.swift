// ── 游程协调器粘贴面（自 MomentEditorRun-
// Coordinator.swift 按作用拆出，SZ216 体量
// 锁；纯搬移零行为变更）──

import Foundation
import UIKit

extension RunCoordinator {
    // ── 粘贴面 ─────────────────────────────────

    /// 粘贴图片成块（块协调器同点）：锚 = 光标
    /// 段（列表游程锚宿主列表块）。
    func handlePasteImage(data: Data) -> Bool {
        guard let ed = editor else { return false }
        let anchor = listHost
            ?? runMap.locate(
                tvRef?.selectedRange.location ?? 0)?.block
            ?? members.first
        guard let anchor else { return false }
        ed.insertPastedImage(block: anchor, data: data)
        return true
    }

    /// 粘贴文本分流（块协调器同口径）：当前段切
    /// before/after 交 EditorModel 判成卡（仅顶
    /// 层游程；列表游程不入成卡分流、放行原生
    /// 粘贴走 shouldChange 的 insertLines 支）。
    func handlePaste(text: String, tv: UITextView)
        -> Bool {
        guard listHost == nil, let ed = editor,
              let caret = runMap.locate(
                tv.selectedRange.location),
              let seg = runMap.segment(
                forBlockId: caret.block.id)
        else { return false }
        let block = caret.block
        let base = Marks.baseFont(for: block)
        let suppress = block.type == "todo" && block.checked
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let selLocal = NSRange(
            location: caret.local,
            length: max(0, min(tv.selectedRange.length,
                seg.range.length - caret.local)))
        let beforeAttr = segAttr.attributedSubstring(
            from: NSRange(location: 0,
                          length: selLocal.location))
        let afterStart = selLocal.location + selLocal.length
        let afterAttr = segAttr.attributedSubstring(
            from: NSRange(location: afterStart,
                length: segAttr.length - afterStart))
        return ed.handlePaste(
            block: block, text: text,
            beforeRuns: Marks.runs(
                from: beforeAttr, base: base,
                suppressStrikethrough: suppress),
            afterRuns: Marks.runs(
                from: afterAttr, base: base,
                suppressStrikethrough: suppress))
    }
}
