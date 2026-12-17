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
    /// 属性变更是否影响布局量测：willProcess 快照
    /// 区间内逐 run 的 .font/.paragraphStyle 值，
    /// didProcess 对账——值变才 bump（区间内本就
    /// 含字体时纯颜色 repaint 不误 bump，景负对
    /// 照实证枚举存在性判据不够）。
    struct AttrSnap {
        var range: NSRange
        var vals: [(UIFont?, NSParagraphStyle?)]
    }
    static func snapshot(
        _ storage: NSTextStorage,
        range: NSRange) -> AttrSnap? {
        let r = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: storage.length))
        guard r.length > 0 else { return nil }
        var vals: [(UIFont?, NSParagraphStyle?)] = []
        storage.enumerateAttributes(
            in: r, options: []) { attrs, _, _ in
            vals.append((attrs[.font] as? UIFont,
                         attrs[.paragraphStyle]
                            as? NSParagraphStyle))
        }
        return AttrSnap(range: r, vals: vals)
    }
    static func layoutAttrsChanged(
        _ storage: NSTextStorage,
        snap: AttrSnap?) -> Bool {
        guard let snap else { return false }
        guard let now = snapshot(storage,
                                 range: snap.range)
        else { return true }
        guard now.vals.count == snap.vals.count
        else { return true }
        for (a, b) in zip(snap.vals, now.vals) {
            if a.0 != b.0 || a.1 != b.1 { return true }
        }
        return false
    }
}

extension RunCoordinator: NSTextStorageDelegate {
    func textStorage(
        _ textStorage: NSTextStorage,
        willProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        attrSnap = editedMask
            .contains(.editedAttributes)
            ? RunLayoutSig.snapshot(
                textStorage, range: editedRange)
            : nil
    }
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        defer { attrSnap = nil }
        guard editedMask.contains(.editedAttributes),
              RunLayoutSig.layoutAttrsChanged(
                textStorage, snap: attrSnap)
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
        willProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        attrSnap = editedMask
            .contains(.editedAttributes)
            ? RunLayoutSig.snapshot(
                textStorage, range: editedRange)
            : nil
    }
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        defer { attrSnap = nil }
        guard editedMask.contains(.editedAttributes),
              RunLayoutSig.layoutAttrsChanged(
                textStorage, snap: attrSnap)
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
