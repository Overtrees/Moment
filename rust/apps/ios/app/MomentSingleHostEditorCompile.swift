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
    /// 待编译 latest-wins：槽→最新签名，
    /// 陈旧签名（文宽/编辑块翻面产生）排队
    /// 到期直接丢弃不编译不 bump——旧形只
    /// 去重同签名，陈旧全量编译串行堵主队
    /// 列致 300 真机开开关挂死闪退。
    private static var pending: [String: String] = [:]
    private static var lastGood: [String: String] = [:]

    /// 异步缓存发布面：body 只读缓存，编译
    /// 在下一主队列拍执行后 bump 版本翻面。
    final class Store: ObservableObject {
        static let shared = Store()
        @Published var version = 0
    }

    private static func slotKey(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool) -> String {
        "\(editor.item.id)|\(slice.lowerBound)"
            + "-\(slice.upperBound)"
            + "|\(Int(textWidth.rounded()))"
            + "|\(dark ? 1 : 0)"
    }

    /// body 资格判读：命中缓存认结果；未命
    /// 中排异步编译并回上份好结果在位与否
    /// （编辑期不翻回现行面），无上份回现行。
    /// 廉价资格预检：面型块不在白名单整篇
    /// 直拒，不排异步全量编译（卡块篇编译
    /// 到卡才抛回退，前段面栅格白烧主队列；
    /// 且陈旧 lastGood 不得保宿主在位）。
    static func facePrecheck(
        editor: EditorModel,
        slice: Range<Int>) -> String? {
        for block in editor.blocks[clamped(
            slice, count: editor.blocks.count)]
        where segKind(editor: editor, block: block)
            == .face
            && !faceWhitelist.contains(block.type) {
            return block.type
        }
        return nil
    }

    static func clamped(
        _ slice: Range<Int>, count: Int)
        -> Range<Int> {
        let lo = min(max(0, slice.lowerBound), count)
        let hi = min(max(lo, slice.upperBound), count)
        return lo..<hi
    }

    @MainActor static func eligibleCached(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool) -> Bool {
        let sig = signature(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark)
        if let bad = facePrecheck(
            editor: editor, slice: slice) {
            DiagLog.shared.logOnce(
                "single-host-editor-fallback-" + sig,
                .info,
                "SINGLEHOST editor-fallback "
                + "reason=face-whitelist:\(bad) "
                + "slice=\(slice.lowerBound)"
                + "-\(slice.upperBound) "
                + "src=single-host-editor")
            return false
        }
        if let hit = cache[sig] {
            return hit.fallback == nil
        }
        request(editor: editor, slice: slice,
                textWidth: textWidth, dark: dark,
                sig: sig)
        let slot = slotKey(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark)
        return lastGood[slot] != nil
    }

    @MainActor static func cachedResult(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool)
        -> Result? {
        guard facePrecheck(
            editor: editor, slice: slice) == nil
        else { return nil }
        let sig = signature(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark)
        if let hit = cache[sig] { return hit }
        request(editor: editor, slice: slice,
                textWidth: textWidth, dark: dark,
                sig: sig)
        return nil
    }

    @MainActor private static func request(
        editor: EditorModel, slice: Range<Int>,
        textWidth: CGFloat, dark: Bool,
        sig: String) {
        let slot = slotKey(
            editor: editor, slice: slice,
            textWidth: textWidth, dark: dark)
        guard pending[slot] != sig else { return }
        pending[slot] = sig
        DispatchQueue.main.async {
            // 陈旧签名丢弃：槽内已有更新签名
            // 时本拍不编译不 bump，翻面只认
            // 最新一拍（防 body↔编译自激循环）。
            guard pending[slot] == sig else { return }
            pending.removeValue(forKey: slot)
            let before = rebuilds
            _ = compile(editor: editor, slice: slice,
                        textWidth: textWidth,
                        dark: dark)
            if rebuilds != before {
                Store.shared.version += 1
            }
        }
    }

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
        // 异步到期块数可已变，slice 钳制防
        // blocks[slice] 越界 trap 闪退。
        for b in editor.blocks[clamped(
            slice, count: editor.blocks.count)] {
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
        if result.fallback == nil {
            lastGood[slotKey(
                editor: editor, slice: slice,
                textWidth: textWidth,
                dark: dark)] = sig
        }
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
            for (i, block) in editor.blocks[clamped(
                slice, count: editor.blocks.count)]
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
                        textWidth: textWidth,
                        dark: dark)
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

    /// 面段白名单：纯绘制/属性串可编译型
    /// 才入单宿主；卡块/图/视频/附件/嵌入/
    /// 未知型整篇回退现行（资格白名单未覆
    /// 盖回退，不呈半面、不栅格活视图）。
    static let faceWhitelist: Set<String> = [
        "paragraph", "quote", "callout",
        "codeBlock", "todo", "bulleted-list",
        "numbered-list", "divider",
    ]

    /// 面段纯编译：MD 预览认原型纯编译单点
    /// （属性串+纯绘制附件）；引用/callout/
    /// 代码/分隔认 SingleHostFace 纯绘制；
    /// 待办/列表认标记附件+属性串。禁活
    /// SwiftUI 视图栅格（黄占位判死机制）。
    @MainActor private static func faceSegment(
        editor: EditorModel, block: BlockState,
        textWidth: CGFloat, dark: Bool) throws
        -> NSAttributedString {
        guard faceWhitelist.contains(block.type)
        else {
            throw Fallback(
                reason: "face-whitelist:\(block.type)")
        }
        if block.type == "paragraph" {
            guard let seg = SingleHostCompile
                .pureSegment(
                    editor: editor, block: block,
                    textWidth: textWidth,
                    dark: dark)
            else {
                throw Fallback(
                    reason: "face-pure:paragraph")
            }
            return seg
        }
        let inner = Marks.attributed(
            runs: block.runs,
            base: Marks.baseFont(for: block),
            dark: dark, textWidth: textWidth)
        switch block.type {
        case "quote":
            return attachmentSegment(
                SingleHostFace.quote(
                    inner: inner, depth: 0,
                    textWidth: textWidth,
                    dark: dark))
        case "callout":
            return attachmentSegment(
                SingleHostFace.callout(
                    style: block.calloutVariant,
                    title: block.calloutTitle,
                    inner: inner,
                    textWidth: textWidth,
                    dark: dark))
        case "codeBlock":
            guard SingleHostFace.codeNaturalWidth(
                code: block.text,
                lang: block.codeLang)
                <= textWidth else {
                throw Fallback(reason: "code-wide")
            }
            return attachmentSegment(
                SingleHostFace.code(
                    code: block.text,
                    lang: block.codeLang,
                    textWidth: textWidth,
                    dark: dark))
        case "divider":
            return attachmentSegment(
                SingleHostFace.divider(
                    textWidth: textWidth,
                    dark: dark))
        case "todo":
            return todoSegment(
                block, inner: inner, dark: dark)
        case "bulleted-list", "numbered-list":
            return try listSegment(
                block, textWidth: textWidth,
                dark: dark)
        default:
            throw Fallback(
                reason: "face-whitelist:\(block.type)")
        }
    }

    private static func attachmentSegment(
        _ render: SingleHostFace.Render)
        -> NSAttributedString {
        let att = NSTextAttachment()
        att.image = render.image
        att.bounds = CGRect(
            x: 0, y: 0,
            width: render.size.width,
            height: render.size.height)
        let ps = NSMutableParagraphStyle()
        ps.minimumLineHeight = render.size.height
        ps.maximumLineHeight = render.size.height
        let seg = NSMutableAttributedString(
            attachment: att)
        seg.addAttributes(
            [.paragraphStyle: ps,
             .font: Marks.dynFont(size: 16)],
            range: NSRange(location: 0,
                           length: seg.length))
        return seg
    }

    private static func todoSegment(
        _ block: BlockState,
        inner: NSAttributedString, dark: Bool)
        -> NSAttributedString {
        let marker = SingleHostFace.todoMarker(
            checked: block.checked, dark: dark)
        let att = NSTextAttachment()
        att.image = marker.image
        let base = Marks.baseFont(for: block)
        att.bounds = CGRect(
            x: 0, y: -base.descender,
            width: marker.size.width,
            height: marker.size.height)
        // 标记附件宽 = textStart，不加 tab
        // （tab 跳过文起点吞正文，截图实证）。
        let seg = NSMutableAttributedString(
            attachment: att)
        let start = seg.length
        seg.append(inner)
        if block.checked {
            InlineDerive.applyDoneStyle(
                seg, done: true,
                range: NSRange(
                    location: start,
                    length: seg.length - start))
        }
        let ps = NSMutableParagraphStyle()
        ps.headIndent = TodoGeom.textStart
        ps.tabStops = [NSTextTab(
            textAlignment: .left,
            location: TodoGeom.textStart)]
        seg.addAttribute(
            .paragraphStyle, value: ps,
            range: NSRange(location: 0,
                           length: seg.length))
        return seg
    }

    private static func listSegment(
        _ block: BlockState, textWidth: CGFloat,
        dark: Bool) throws -> NSAttributedString {
        guard block.nestedList == nil,
              block.itemStates.allSatisfy({
                  $0.nestedList == nil
              }) else {
            throw Fallback(reason: "list-nested")
        }
        let ordered = block.type == "numbered-list"
        let out = NSMutableAttributedString()
        let items = block.itemStates.isEmpty
            ? [block] : block.itemStates
        for (i, item) in items.enumerated() {
            if i > 0 {
                out.append(NSAttributedString(
                    string: "\n",
                    attributes: [
                        .font: Marks.dynFont(size: 16),
                    ]))
            }
            let base = Marks.baseFont(for: item)
            let seg = NSMutableAttributedString(
                string: ordered ? "\(i + 1)." : "•",
                attributes: [
                    .font: base,
                    .foregroundColor: T.textMainUI,
                ])
            seg.append(NSAttributedString(
                string: "\t",
                attributes: [.font: base]))
            seg.append(Marks.attributed(
                runs: item.runs, base: base,
                dark: dark, textWidth: textWidth))
            let ps = NSMutableParagraphStyle()
            let start = (ordered ? 1.4 : 1.2)
                * base.pointSize
            ps.headIndent = start
            ps.tabStops = [NSTextTab(
                textAlignment: .left,
                location: start)]
            if i > 0 { ps.paragraphSpacingBefore = 2 }
            seg.addAttribute(
                .paragraphStyle, value: ps,
                range: NSRange(
                    location: 0, length: seg.length))
            out.append(seg)
        }
        return out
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
