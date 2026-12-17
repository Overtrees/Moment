// ── 布局签名与属性代次（线X 项7）──
// handleLayout 与双 sizeThatFits 共用同一 sig 构造
// 单点：宽/高/文本哈希/界面样式之外增 attrGen（属
// 性代次）与 FontHub epoch——活存储直写字体/段落
// 样式（文本不变）旧签名恒命中、段帧与面高陈旧。
// attrGen 由 NSTextStorageDelegate 在 editedMask
// 含 editedAttributes 且区间内含 .font/.paragraph-
// Style 时 bump；纯颜色 repaint 不 bump（量测计数
// 负对照锁此）。装饰上下文刷新同迁本文件保体量锁。
import Foundation
import SwiftUI
import UIKit

enum RunLayoutSig {
    static func make(width: CGFloat, height: CGFloat,
                     textHash: Int, style: Int,
                     attrGen: Int, epoch: Int) -> String {
        "L\(Int(width))x\(Int(height))|\(textHash)"
            + "|\(style)|a\(attrGen)|e\(epoch)"
    }
    /// 属性变更是否影响布局量测：区间内任一 run 含
    /// .font/.paragraphStyle 即是（颜色/下划线等纯
    /// 涂装不入）。
    static func affectsLayout(
        _ storage: NSTextStorage,
        range: NSRange) -> Bool {
        let r = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: storage.length))
        guard r.length > 0 else { return false }
        var hit = false
        storage.enumerateAttributes(
            in: r, options: []) { attrs, _, stop in
            if attrs[.font] != nil
                || attrs[.paragraphStyle] != nil {
                hit = true
                stop.pointee = true
            }
        }
        return hit
    }
}

extension RunCoordinator: NSTextStorageDelegate {
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        guard editedMask.contains(.editedAttributes),
              RunLayoutSig.affectsLayout(
                textStorage, range: editedRange)
        else { return }
        attrGen &+= 1
        DiagLog.shared.log(.trace,
            "EDIT run attrgen=\(attrGen) "
            + "range=\(editedRange.location)"
            + "+\(editedRange.length) src=run")
    }
}

extension BlockTextView.Coordinator:
    NSTextStorageDelegate {
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        guard editedMask.contains(.editedAttributes),
              RunLayoutSig.affectsLayout(
                textStorage, range: editedRange)
        else { return }
        attrGen &+= 1
        DiagLog.shared.log(.trace,
            "EDIT block attrgen=\(attrGen) "
            + "range=\(editedRange.location)"
            + "+\(editedRange.length) src=block")
    }
}

extension RunCoordinator {
    /// 装饰上下文刷新（reloadRun 尾段）：段表 +
    /// 列表标记账与 RunMap 同拍更新。
    func refreshDecorContext() {
        let ctx = RunDecorContext()
        ctx.segments = runMap.segments.map {
            ($0.block, $0.range)
        }
        if let host = parent.listHost {
            ctx.isList = true
            ctx.numbered = host.type == "numbered-list"
            ctx.listStart = editor?.listStart(of: host)
                ?? 1
            // 切片序号偏移：标记序号按宿主全项序
            // 计（切片首项在宿主中的下标）。
            if let firstId = runMap.segments
                .first?.block.id {
                ctx.indexOffset = host.itemStates
                    .firstIndex(where: {
                        $0.id == firstId
                    }) ?? 0
            }
        }
        layoutDelegate.context = ctx
    }
}
