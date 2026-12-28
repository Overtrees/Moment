// 回车分发切分重载（SZ216 拆分自 MomentEditorRunCoordinator，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension RunCoordinator {
    /// 回车/多行分发（块协调器 \n 支的游程版）：
    /// before/after 取段内属性串切分（与块面全
    /// 串切分同口径、段域等价）。
    func enterDispatch(
        tv: UITextView, block: BlockState,
        range: NSRange, localLoc: Int,
        text: String) -> Bool {
        guard let ed = editor,
              let seg = runMap.segment(
                forBlockId: block.id) else { return false }
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let loc = max(0, min(localLoc, segAttr.length))
        let end = max(loc, min(
            range.location + range.length
                - seg.range.location,
            segAttr.length))
        let before = segAttr.attributedSubstring(
            from: NSRange(location: 0, length: loc))
        let after = segAttr.attributedSubstring(
            from: NSRange(location: end,
                          length: segAttr.length - end))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }

    /// 接合点回车分发（跨段删除收敛后）：before/
    /// after 按接合字符偏移自块派生串切分。
    func enterDispatch(
        tv: UITextView, block: BlockState,
        caretChar: Int, text: String) -> Bool {
        let built = InlineDerive.buildBlock(
            block, dark: tv.traitCollection.userInterfaceStyle == .dark).attr
        let off = EditorModel.utf16Offset(
            text: block.text,
            charOffset: max(0, min(caretChar,
                                   block.text.count)))
        let before = built.attributedSubstring(
            from: NSRange(location: 0, length: off))
        let after = built.attributedSubstring(
            from: NSRange(location: off,
                          length: built.length - off))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }
}
