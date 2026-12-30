// MomentSingleHostEditorCompile.swift：
// 系统行为整替 A 线正式单宿主编辑面编译
// （用户 2026-12-30 裁定不用按波、直接
// 并行）。与波0 只读判别原型
// （MomentSingleHostCompile，种子限定）
// 分工：本面认任意篇、任意块切片（单列
// 整篇/双栏两宿主同文切片），产出属性串
// + 段账（块 id ↔ 串区间 ↔ 段型），宿主
// 认段账做编辑守卫与写回。段型两类：
// editable（普通/原子段落与标题、及点按
// 激活中的面型块源码态，InlineDerive.
// buildBlock 同串、串长恒等块 text UTF-16
// 长，不等整篇回退保数据）；face（MD 预
// 览/引用/callout/代码/待办/列表/卡块/
// 图/分隔线/未知型，认现行 SwiftUI 面
// ImageRenderer 栅格附件，点按激活回源码
// 编辑态——双态产品语义保留、只换承载）。
// 开关 moment.singleHostEditor 默认关，
// 关态现行多宿主逐字不变；编译资格不过
// 整篇回退现行并记 Diag SINGLEHOST
// editor-fallback（src=single-host-
// editor）。数据零迁移：块模型/锚格式/
// 插件 API 不动，写回认既有 runs/text
// 单点（宿主面）。
import Foundation
import SwiftUI
import UIKit

enum SingleHostEditorGate {
    static let key = "moment.singleHostEditor"
    static var on: Bool {
        UserDefaults.standard.bool(forKey: key)
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
    }
}

enum SingleHostEditorCompile {
    enum SegKind {
        case editable
        case face
    }

    struct Segment {
        var blockId: String
        var range: NSRange
        var kind: SegKind
    }

    struct Result {
        var attr: NSAttributedString
        var segments: [Segment]
        var faceN: Int
        /// 非 nil = 整篇回退原因（attr 空）。
        var fallback: String?
        var sig: String
    }

    private struct Fallback: Error {
        var reason: String
    }

    // 签名缓存（双栏两切片交替命中）：键 =
    // 签名全文，上限 4 份防面图堆积；面栅格
    // 随签名失效重栅，滚动期零重编译。
    private static var cache: [String: Result] = [:]
    private static var cacheOrder: [String] = []
    static private(set) var rebuilds = 0

    /// 编译签名单点：切片块集（id/型/文哈
    /// 希/勾选/nodeVersion）+ 编辑激活块 +
    /// 文宽 + 明暗 + 去玻璃态。宿主自写回
    /// 回声判读同认本签名（自改不重灌串）。
    static func signature(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool) -> String {
        var s = "\(editor.item.id)"
            + "|\(slice.lowerBound)-\(slice.upperBound)"
            + "|\(Int(textWidth.rounded()))"
            + "|\(dark ? 1 : 0)"
            + "|edit=\(editor.editingBlockId ?? "-")"
        for b in editor.blocks[slice] {
            s += ";\(b.id)|\(b.type)"
                + "|\(b.text.hashValue)"
                + "|\(b.checked ? 1 : 0)"
                + "|\(b.nodeVersion)"
        }
        return s
    }

    @MainActor static func compile(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool) -> Result {
        let sig = signature(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark)
        if let hit = cache[sig] { return hit }
        rebuilds += 1
        let result = build(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark,
            sig: sig)
        cache[sig] = result
        cacheOrder.append(sig)
        while cacheOrder.count > 4 {
            cache.removeValue(
                forKey: cacheOrder.removeFirst())
        }
        if let reason = result.fallback {
            DiagLog.shared.logOnce(
                "single-host-editor-fallback-" + sig,
                .info,
                "SINGLEHOST editor-fallback "
                + "reason=\(reason) "
                + "slice=\(slice.lowerBound)"
                + "-\(slice.upperBound) "
                + "src=single-host-editor")
        }
        return result
    }

    /// 段型判据单点：直编型（段落非预览/
    /// 标题）或编辑激活中的面型块认
    /// editable；余认 face。MD 预览判据认
    /// mdBranch 单源（preview 才栅格，
    /// editing/source 直编源码串）。
    static func segKind(
        editor: EditorModel, block: BlockState)
        -> SegKind {
        if editor.editingBlockId == block.id,
           block.isText {
            return .editable
        }
        switch block.type {
        case "paragraph":
            return editor.mdBranch(for: block)
                == "preview" ? .face : .editable
        case "heading":
            return .editable
        default:
            return .face
        }
    }

    @MainActor private static func build(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool,
        sig: String) -> Result {
        let out = NSMutableAttributedString()
        var segments: [Segment] = []
        var faceN = 0
        do {
            for (i, block) in editor.blocks[slice]
                .enumerated() {
                let kind = segKind(
                    editor: editor, block: block)
                let seg: NSAttributedString
                switch kind {
                case .editable:
                    seg = try editableSegment(
                        block, textWidth: textWidth,
                        dark: dark)
                case .face:
                    seg = try faceSegment(
                        editor: editor, block: block,
                        textWidth: textWidth)
                    faceN += 1
                }
                if i > 0 {
                    out.append(NSAttributedString(
                        string: "\n",
                        attributes: [
                            .font: Marks.dynFont(
                                size: 16),
                        ]))
                }
                let start = out.length
                out.append(spaced(seg, first: i == 0))
                segments.append(Segment(
                    blockId: block.id,
                    range: NSRange(
                        location: start,
                        length: seg.length),
                    kind: kind))
            }
        } catch let f as Fallback {
            return Result(
                attr: NSAttributedString(),
                segments: [], faceN: faceN,
                fallback: f.reason, sig: sig)
        } catch {
            return Result(
                attr: NSAttributedString(),
                segments: [], faceN: faceN,
                fallback: "unknown-error", sig: sig)
        }
        if out.length == 0 {
            out.append(NSAttributedString(
                string: " ",
                attributes: [
                    .font: Marks.dynFont(size: 16),
                    .foregroundColor: T.textMainUI,
                ]))
        }
        return Result(
            attr: out, segments: segments,
            faceN: faceN, fallback: nil, sig: sig)
    }

    /// 直编段：InlineDerive.buildBlock 同串
    /// （原子附件随串、与游程面同构）；串长
    /// 与块 text UTF-16 长恒等是写回坐标
    /// 前提，不等整篇回退（数据保真门，
    /// 不猜映射）。原子封顶认文宽临时喂
    /// rowW、毕恢复（原型同账）。
    private static func editableSegment(
        _ block: BlockState, textWidth: CGFloat,
        dark: Bool) throws -> NSAttributedString {
        let savedRowW = block.rowW
        block.rowW = textWidth
        let built = InlineDerive.buildBlock(
            block, dark: dark)
        block.rowW = savedRowW
        guard built.attr.length
            == block.text.utf16.count else {
            throw Fallback(
                reason: "len-mismatch:\(block.type)")
        }
        return built.attr
    }

    /// 面段：现行 SwiftUI 面栅格附件。MD 预
    /// 览认 MdPreviewView、余认 BlockRow
    /// （卡块/列表/待办/引用等行面单源，
    /// 观感与现行逐面同源）；语言环境显式
    /// 注入（离屏渲染无祖先环境）。栅格失
    /// 败/高异常整篇回退，不呈半面。
    @MainActor private static func faceSegment(
        editor: EditorModel, block: BlockState,
        textWidth: CGFloat) throws
        -> NSAttributedString {
        let isMdPreview = block.type == "paragraph"
            && editor.mdBranch(for: block)
                == "preview"
        let image: UIImage?
        if isMdPreview {
            image = raster(
                MdPreviewView(
                    editor: editor, block: block),
                width: textWidth)
        } else {
            image = raster(
                BlockRow(editor: editor, block: block),
                width: textWidth)
        }
        guard let image,
              image.size.height > 0,
              image.size.height < 20000 else {
            throw Fallback(
                reason: "face-raster:\(block.type)")
        }
        let att = NSTextAttachment()
        att.image = image
        att.bounds = CGRect(
            x: 0, y: 0,
            width: min(image.size.width, textWidth),
            height: image.size.height)
        let ps = NSMutableParagraphStyle()
        ps.minimumLineHeight = image.size.height
        ps.maximumLineHeight = image.size.height
        let seg = NSMutableAttributedString(
            attachment: att)
        seg.addAttributes(
            [.paragraphStyle: ps,
             .font: Marks.dynFont(size: 16)],
            range: NSRange(
                location: 0, length: seg.length))
        return seg
    }

    @MainActor private static func raster<V: View>(
        _ view: V, width: CGFloat) -> UIImage? {
        let renderer = ImageRenderer(
            content: view
                .environmentObject(LangStore.shared)
                .frame(width: width))
        renderer.proposedSize = ProposedViewSize(
            width: width, height: nil)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }

    /// 段前距 6 写进本段首段样式（首段 0，
    /// 与现行行间 6 同账；段后距不入高教训
    /// 认原型 appendSegment 同口径）。
    private static func spaced(
        _ seg: NSAttributedString, first: Bool)
        -> NSAttributedString {
        guard !first, seg.length > 0 else {
            return seg
        }
        let piece = NSMutableAttributedString(
            attributedString: seg)
        let firstEnd = (piece.string as NSString)
            .range(of: "\n").location
        let range = NSRange(
            location: 0,
            length: firstEnd == NSNotFound
                ? piece.length : firstEnd)
        guard range.length > 0 else { return piece }
        let old = piece.attribute(
            .paragraphStyle, at: 0,
            effectiveRange: nil) as? NSParagraphStyle
        let ps = (old?.mutableCopy()
            as? NSMutableParagraphStyle)
            ?? NSMutableParagraphStyle()
        ps.paragraphSpacingBefore = 6
        piece.addAttribute(
            .paragraphStyle, value: ps, range: range)
        return piece
    }
}
