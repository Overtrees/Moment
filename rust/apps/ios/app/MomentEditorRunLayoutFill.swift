// 缺帧补帧面（线 W，自 MomentEditorRunLayout 分册，SZ216 体量锁）：零长段独占游程时枚举不产行片段，
// 段帧/段首中心双缺使避让 segReady 恒假；按段首位置补帧（行片段同主路公式归属本段，无行片段按空行高合成）。
import Foundation
import SwiftUI
import UIKit
extension RunCoordinator {
    func fillMissingSegmentFrames(
        tv: EditorTextView,
        lm: NSTextLayoutManager,
        docStart: NSTextLocation,
        frames: inout [String: CGRect],
        centers: inout [String: CGFloat]) {
        // 整游程零长（文末空段独占游程）时 TK2 枚举
        // 不产行片段，段帧/首行中心全缺——跟随面
        // segReady 恒假、reveal 永不执行，光标沉键盘
        // 后且 Diag 无行（真机四连点画布零 reveal
        // 行实证）。缺帧段按段首位置取布局片段补帧：
        // 有行片段同主路公式归属本段，无行片段按空
        // 段钳制行高合成（与 sizeThatFits 空游程口
        // 径同值），段帧与中心同源同拍。
        for seg in runMap.segments
        where frames[seg.block.id] == nil {
            let id = seg.block.id
            let off = min(seg.range.location,
                          tv.textStorage.length)
            guard let loc = lm.location(docStart,
                                        offsetBy: off),
                  let frag = lm.textLayoutFragment(
                      for: loc)
                    ?? lm.textLayoutFragment(
                        for: lm.documentRange
                            .endLocation)
            else { continue }
            let fs = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            let font = segmentFont(at: off, tv: tv)
            let line = frag.textLineFragments
                .first(where: {
                    let s = fs
                        + $0.characterRange.location
                    return s <= off
                        && off <= s
                            + $0.characterRange.length
                }) ?? frag.textLineFragments.last
            if let line {
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame
                    .origin.x + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame
                    .origin.y + tv.textContainerInset.top
                frames[id] = r
                if let font {
                    let baseline = frag
                        .layoutFragmentFrame.origin.y
                        + tv.textContainerInset.top
                        + line.typographicBounds.origin.y
                        + line.glyphOrigin.y
                    centers[id] = baseline
                        - (font.ascender
                           + font.descender) / 2
                }
            } else {
                let h = seg.block.type == "paragraph"
                    && seg.block.text.isEmpty
                    ? RunStyle.emptyParagraphLineHeight
                    : max(1, frag.layoutFragmentFrame
                        .height)
                let r = CGRect(
                    x: frag.layoutFragmentFrame.origin.x
                        + tv.textContainerInset.left,
                    y: frag.layoutFragmentFrame.origin.y
                        + tv.textContainerInset.top,
                    width: 0, height: h)
                frames[id] = r
                if let font {
                    centers[id] = r.minY
                        + font.ascender
                        - (font.ascender
                           + font.descender) / 2
                }
            }
        }
    }
}
