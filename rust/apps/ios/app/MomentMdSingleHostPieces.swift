// MomentMdSingleHostPieces.swift：MD 预览
// 单宿主编译件族（自 MomentMdSingleHost
// 按作用拆出，体量锁）：表格/脚注/列表
// 编译、段装配、图仓。308 B 件整替。
import Combine
import Foundation
import SwiftUI
import UIKit

extension MdSingleHost {
    /// 表格面：cell 串认旧 cell 面同构成
    /// （Image 段 runs 丢弃、display 公式
    /// 行内附件，双轨同口径），自然宽超文
    /// 宽 overlay 横滚；cell 矩形+串入账供
    /// cell 字符映射。
    static func tablePiece(
        _ lv: [String: Any], topLevel: Bool,
        ctx: Ctx) -> Piece {
        let head = lv["head"] as? [[Any]] ?? []
        let rows = lv["rows"] as? [[[Any]]] ?? []
        let aligns = lv["align"] as? [Int] ?? []
        var cells: [[NSAttributedString]] = []
        var cellSegs: [[Any]] = []
        for (ri, row) in ([head] + rows)
            .enumerated() {
            var outRow: [NSAttributedString] = []
            for (ci, cell) in row.enumerated() {
                if cell.contains(where: {
                    ($0 as? [String: Any])?["Math"]
                        != nil
                }) {
                    ctx.needsMath = true
                }
                let isHead = ri == 0
                let font = Marks.dynFont(
                    size: isHead
                        ? T.mdTableHeadSize
                        : T.mdTableFontSize,
                    weight: isHead ? .bold : .regular,
                    style: .subheadline)
                let align: NSTextAlignment =
                    aligns.indices.contains(ci)
                    ? (aligns[ci] == 1 ? .center
                       : aligns[ci] == 2
                           ? .right : .left)
                    : .left
                outRow.append(MdRender.attributed(
                    cell, base: font, block: ctx.block,
                    dark: ctx.dark,
                    baseColor: T.textMainUI,
                    lineHeightFactor:
                        T.mdTableLineHeight,
                    textAlignment: align,
                    textWidth: T.mdTableCellMaxWidth
                        - T.mdTableCellPadH(
                            density: BlockStyleStore
                                .shared.tokens.table
                                .tableDensity) * 2))
                cellSegs.append(cell)
            }
            cells.append(outRow)
        }
        ctx.faceN += 1
        let render = SingleHostFace.table(
            cells: cells, aligns: aligns,
            dark: ctx.dark,
            wide: topLevel && ctx.wide)
        var cellFaces: [CellFace] = []
        var ordinal = 0
        for (ri, row) in cells.enumerated() {
            for ci in row.indices {
                let segs = cellSegs[ordinal]
                let (attr, taps) = renumberMath(
                    row[ci],
                    mathTaps: MdSegsMath
                        .inlineMathRanges(segs))
                cellFaces.append(CellFace(
                    rect: render.cellRects
                        .indices.contains(ri)
                        && render.cellRects[ri]
                            .indices.contains(ci)
                        ? render.cellRects[ri][ci]
                        : .zero,
                    segs: segs, ordinal: ordinal,
                    attr: attr, mathTaps: taps))
                ordinal += 1
            }
        }
        return facePiece(
            render, alignment: .left,
            kind: .table(cells: cellFaces, raw: lv),
            ctx: ctx)
    }

    /// 脚注面：分隔线面 + 原生串条目（序
    /// 号标签悬挂缩进、体块 base13 递归、
    /// 回链 ↩ 点按滚引用点、定义锚区间入
    /// 账供正文 [^n] 点按滚到）。体块认
    /// open 模式（链接打开/锚点）。
    static func footnotesPiece(
        _ lv: [String: Any], ctx: Ctx) -> Piece {
        var out = Piece(
            attr: NSMutableAttributedString())
        ctx.faceN += 1
        append(&out, facePiece(
            SingleHostFace.divider(
                textWidth: ctx.textWidth,
                dark: ctx.dark),
            alignment: .left, kind: .plain,
            ctx: ctx), spacingBefore: 0)
        let items = lv["items"] as? [Any] ?? []
        for (idx, itemAny) in items.enumerated() {
            let item = itemAny as? [String: Any]
                ?? [:]
            let label = "\(idx + 1)."
            let labelFont = Marks.dynFont(
                size: 13, style: .footnote)
            let labelW = (label as NSString).size(
                withAttributes: [.font: labelFont]
            ).width
            let indent = ceil(labelW) + 6
            var piece = Piece(
                attr: NSMutableAttributedString(
                    string: label + "\t",
                    attributes: [
                        .font: labelFont,
                        .foregroundColor:
                            T.textSecondaryUI,
                    ]))
            let saved = ctx.textWidth
            ctx.textWidth = max(60, saved - indent)
            let body = compileRaws(
                item["blocks"] as? [Any] ?? [],
                baseSize: 13, quoteDepth: 0,
                indent: 0, spacing: 4, mode: .open,
                topLevel: false, ctx: ctx)
            ctx.textWidth = saved
            appendRaw(&piece, body)
            applyIndent(piece.attr, indent: indent)
            let refIds = item["ref_ids"]
                as? [String] ?? []
            if !refIds.isEmpty {
                var row = Piece(
                    attr: NSMutableAttributedString())
                for (ri, rid) in refIds.enumerated() {
                    if ri > 0 {
                        row.attr.append(
                            NSAttributedString(
                                string: "  ",
                                attributes: [
                                    .font: labelFont,
                                ]))
                    }
                    let at = row.attr.length
                    row.attr.append(NSAttributedString(
                        string: "↩",
                        attributes: [
                            .font: labelFont,
                            .foregroundColor:
                                T.linkBlueUI,
                        ]))
                    row.taps.append(TapSeg(
                        range: NSRange(
                            location: at, length: 1),
                        kind: .footBack(rid)))
                }
                applyIndent(
                    row.attr, indent: indent + 4.6,
                    firstLine: indent + 4.6)
                append(&piece, row, spacingBefore: 4)
            }
            if let id = item["id"] as? String,
               !id.isEmpty {
                piece.defs.append((id, NSRange(
                    location: 0,
                    length: piece.attr.length)))
            }
            append(&out, piece,
                   spacingBefore: idx == 0 ? 10 : 3)
        }
        return out
    }

    /// 悬挂缩进合并：逐段样式拷贝后设
    /// headIndent/firstLine/tabStop，不覆
    /// 面段对齐与行高锁。
    static func applyIndent(
        _ attr: NSMutableAttributedString,
        indent: CGFloat,
        firstLine: CGFloat = 0) {
        guard attr.length > 0 else { return }
        var ranges: [(NSRange, NSParagraphStyle?)] = []
        attr.enumerateAttribute(
            .paragraphStyle,
            in: NSRange(location: 0,
                        length: attr.length),
            options: []) { v, r, _ in
            ranges.append(
                (r, v as? NSParagraphStyle))
        }
        for (r, old) in ranges {
            let ps = (old?.mutableCopy()
                as? NSMutableParagraphStyle)
                ?? NSMutableParagraphStyle()
            ps.headIndent = indent
            ps.firstLineHeadIndent = firstLine
            ps.tabStops = [NSTextTab(
                textAlignment: .left,
                location: indent)]
            attr.addAttribute(
                .paragraphStyle, value: ps, range: r)
        }
    }

    /// 列表原生串：标记（•/N. 文本或待办
    /// 勾选附件）+ tab + 正文悬挂缩进；待
    /// 办标记位登记勾选点按段（先序序号，
    /// route 模式），完成态认 applyDoneStyle。
    static func compileList(
        _ lv: [String: Any], baseSize: CGFloat,
        indent: CGFloat, mode: TapMode,
        ctx: Ctx) -> Piece {
        let ordered = lv["ordered"] as? Bool
            ?? false
        let start = lv["start"] as? Int ?? 1
        let items = (lv["items"] as? [Any] ?? [])
            .map { $0 as? [String: Any] ?? [:] }
        let scaledBase = FontFactory.scaledSize(
            baseSize, style: .body)
        let base = Marks.dynFont(size: baseSize)
        var out = Piece(
            attr: NSMutableAttributedString())
        for (idx, item) in items.enumerated() {
            let checked = item["checked"] as? Bool
            let ordinal = checked != nil
                ? ctx.taskNext : -1
            if checked != nil { ctx.taskNext += 1 }
            let textStart: CGFloat = checked != nil
                ? TodoGeom.textStart
                : (ordered ? 1.4 : 1.2) * scaledBase
            var seg = Piece(
                attr: NSMutableAttributedString())
            if let checked {
                let marker = SingleHostFace
                    .todoMarker(checked: checked,
                                dark: ctx.dark)
                let att = NSTextAttachment()
                att.image = marker.image
                // 圆心锚首行字形中心认
                // TodoGeom 单源（301 真机）。
                att.bounds = CGRect(
                    x: 0,
                    y: TodoGeom.markerAttachmentY(
                        font: base),
                    width: marker.size.width,
                    height: marker.size.height)
                seg.attr.append(NSAttributedString(
                    attachment: att))
                if mode == .route {
                    seg.taps.append(TapSeg(
                        range: NSRange(
                            location: 0, length: 1),
                        kind: .task(ordinal)))
                }
            } else {
                seg.attr.append(NSAttributedString(
                    string: ordered
                        ? "\(start + idx)." : "•",
                    attributes: [
                        .font: base,
                        .foregroundColor: T.textMainUI,
                    ]))
            }
            // 待办标记附件宽恒 = textStart，
            // 后随 tab 跳过文起点把正文挤到
            // 下行/吞没（300 真机），只非任
            // 务加 tab。
            if checked == nil {
                seg.attr.append(NSAttributedString(
                    string: "\t",
                    attributes: [.font: base]))
            }
            let body = nativeSegs(
                item["segs"] as? [Any] ?? [],
                base: base, mode: mode, ctx: ctx)
            let bodyStart = seg.attr.length
            appendRaw(&seg, body)
            if checked == true {
                InlineDerive.applyDoneStyle(
                    seg.attr, done: true,
                    range: NSRange(
                        location: bodyStart,
                        length: seg.attr.length
                            - bodyStart))
            }
            applyHanging(seg.attr, indent: indent,
                         textStart: textStart)
            append(&out, seg,
                   spacingBefore: idx == 0 ? 0 : 2)
            for sub in item["sub"] as? [Any] ?? [] {
                let saved = ctx.textWidth
                ctx.textWidth = max(
                    60, saved - textStart)
                let subPiece = compileRaw(
                    sub, baseSize: baseSize,
                    quoteDepth: 0,
                    indent: indent + textStart,
                    mode: mode, topLevel: false,
                    ctx: ctx)
                ctx.textWidth = saved
                append(&out, subPiece,
                       spacingBefore: 4)
            }
        }
        if out.attr.length == 0 {
            out.attr.append(blankSegment())
        }
        return out
    }
    static func applyHanging(
        _ seg: NSMutableAttributedString,
        indent: CGFloat, textStart: CGFloat) {
        guard seg.length > 0 else { return }
        let firstEnd = (seg.string as NSString)
            .range(of: "\n").location
        let range = NSRange(
            location: 0,
            length: firstEnd == NSNotFound
                ? seg.length : firstEnd)
        let old = seg.attribute(
            .paragraphStyle, at: 0,
            effectiveRange: nil)
            as? NSParagraphStyle
        let ps = (old?.mutableCopy()
            as? NSMutableParagraphStyle)
            ?? NSMutableParagraphStyle()
        ps.firstLineHeadIndent = indent
        ps.headIndent = indent + textStart
        ps.tabStops = [NSTextTab(
            textAlignment: .left,
            location: indent + textStart)]
        seg.addAttribute(.paragraphStyle, value: ps,
                         range: range)
    }

    // ── 段装配 ────────────────────────────
    /// 面附件段：附件界宽封顶容器文宽
    /// （超宽面 overlay 横滚承接自然宽，
    /// 栅格底图被 overlay 全覆），行高锁
    /// 面高。inner 在位时其 overlay/定义锚
    /// 平移入账（range 认本面附件字符）。
    static func facePiece(
        _ render: SingleHostFace.Render,
        alignment: NSTextAlignment,
        kind: FaceKind, inner: Piece? = nil,
        ctx: Ctx) -> Piece {
        let att = NSTextAttachment()
        att.image = render.image
        let capW = min(render.size.width,
                       ctx.textWidth)
        att.bounds = CGRect(
            x: 0, y: 0, width: capW,
            height: render.size.height)
        let ps = NSMutableParagraphStyle()
        ps.alignment = alignment
        ps.minimumLineHeight = render.size.height
        ps.maximumLineHeight = render.size.height
        let seg = NSMutableAttributedString(
            attachment: att)
        seg.addAttributes(
            [.paragraphStyle: ps,
             .font: Marks.dynFont(size: 16)],
            range: NSRange(location: 0,
                           length: seg.length))
        var piece = Piece(attr: seg)
        piece.faces.append(Face(
            range: NSRange(location: 0, length: 1),
            kind: kind))
        if render.size.width > ctx.textWidth + 0.5 {
            piece.overlays.append(Overlay(
                range: NSRange(location: 0, length: 1),
                rectInFace: CGRect(
                    x: 0, y: 0, width: capW,
                    height: render.size.height),
                image: render.image,
                natural: render.size,
                animated: false))
        }
        if let inner {
            for var ov in inner.overlays {
                ov.range = NSRange(
                    location: 0, length: 1)
                ov.rectInFace.origin.x
                    += render.innerOrigin.x
                ov.rectInFace.origin.y
                    += render.innerOrigin.y
                piece.overlays.append(ov)
            }
            for (id, _) in inner.defs {
                piece.defs.append((id, NSRange(
                    location: 0, length: 1)))
            }
        }
        return piece
    }
    /// 段拼接：段间单换行，段前距写本段
    /// 首段样式；点按段/面/overlay/定义锚
    /// 随拼接偏移移位。
    static func append(
        _ out: inout Piece, _ piece: Piece,
        spacingBefore: CGFloat) {
        let piece = piece
        if piece.attr.length == 0 {
            piece.attr.append(blankSegment())
        }
        if spacingBefore > 0 {
            let firstEnd = (piece.attr.string
                as NSString).range(of: "\n").location
            let range = NSRange(
                location: 0,
                length: firstEnd == NSNotFound
                    ? piece.attr.length : firstEnd)
            let old = piece.attr.attribute(
                .paragraphStyle, at: 0,
                effectiveRange: nil)
                as? NSParagraphStyle
            let ps = (old?.mutableCopy()
                as? NSMutableParagraphStyle)
                ?? NSMutableParagraphStyle()
            ps.paragraphSpacingBefore = spacingBefore
            piece.attr.addAttribute(
                .paragraphStyle, value: ps,
                range: range)
        }
        if out.attr.length > 0 {
            out.attr.append(NSAttributedString(
                string: "\n",
                attributes: [
                    .font: Marks.dynFont(size: 16),
                ]))
        }
        appendRaw(&out, piece)
    }
    static func appendRaw(
        _ out: inout Piece, _ piece: Piece) {
        let offset = out.attr.length
        out.attr.append(piece.attr)
        func shifted(_ r: NSRange) -> NSRange {
            NSRange(location: r.location + offset,
                    length: r.length)
        }
        for tap in piece.taps {
            out.taps.append(TapSeg(
                range: shifted(tap.range),
                kind: tap.kind))
        }
        for face in piece.faces {
            out.faces.append(Face(
                range: shifted(face.range),
                kind: face.kind))
        }
        for var ov in piece.overlays {
            ov.range = shifted(ov.range)
            out.overlays.append(ov)
        }
        out.mathTaps += piece.mathTaps
        for (id, r) in piece.defs {
            out.defs.append((id, shifted(r)))
        }
    }
    static func blankSegment(
        base: UIFont = Marks.dynFont(size: 16))
        -> NSAttributedString {
        NSAttributedString(
            string: " ",
            attributes: [.font: base,
                         .foregroundColor: T.textMainUI])
    }
}

/// MD 图仓（308 全型补齐）：Image 段异步
/// 加载单点——src 键控 ImageLoader 驻留，
/// 状态变化 bump version 入编译签名重编
/// 换真面；占位/失败面由编译面认状态出。
/// 上限整清防无界（预览图量级内）。
final class MdImageStore: ObservableObject {
    static let shared = MdImageStore()
    @Published private(set) var version = 0
    private var loaders: [String: ImageLoader] = [:]
    private var sinks: [String: AnyCancellable] = [:]

    func state(src: String, library: Library)
        -> (image: UIImage?, failed: Bool) {
        if let loader = loaders[src] {
            return (loader.image, loader.failed)
        }
        if loaders.count > 96 {
            loaders.removeAll()
            sinks.removeAll()
        }
        let loader = ImageLoader()
        loaders[src] = loader
        sinks[src] = loader.objectWillChange
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    self?.version += 1
                }
            }
        loader.load(
            fileId: nil, urlString: src,
            library: library,
            maxPixel: MediaDecode.blockMaxPixel)
        return (loader.image, loader.failed)
    }
}

/// 图区高钳布局（fix_imgtextcard_fill_corners 改判）：子视图以宽=提议宽、高不限量
/// 自然尺寸，容器高 = min(自然高, cap)，子视图垂直居中、超出由 clipShape 裁去
/// （Web .itc-img-wrap max-height+overflow:hidden+object-fit:cover 等价）：
/// 布局当场以容器宽派生高，无量测回写、无首帧未钳特例。2026-12-22 自
/// MomentTokens 迁入布局族（令牌文件贴 1000 行上限、玻璃面 RT 整替需入账）。
struct HeightCappedLayout: Layout {
    var cap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        guard let v = subviews.first
        else { return .zero }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: proposal.width,
                             height: nil))
        return CGSize(width: proposal.width
                        ?? nat.width,
                      height: min(nat.height, cap))
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        guard let v = subviews.first else { return }
        let nat = v.sizeThatFits(
            ProposedViewSize(width: bounds.width,
                             height: nil))
        // 垂直居中置入：钳高时上下对称裁切
        // （cover 居中口径），未钳时 nat 高
        // == 容器高、y 落 minY 不变。
        v.place(at: CGPoint(
                    x: bounds.minX,
                    y: bounds.minY
                        + (bounds.height
                           - nat.height) / 2),
                proposal: ProposedViewSize(
                    width: bounds.width,
                    height: nat.height))
    }
}

// ── MD 预览辅助面（wiki 点按通道 + 预览图，
// 2026-12-10 SZ216 体量锁自 MomentMdViews.swift
// 纯搬移迁入）──

/// MD 预览内 wiki 点按通道（EditorView 注入、
/// MdPreviewView 消费）。
private struct WikiTapKey: EnvironmentKey {
    static let defaultValue: ((String) -> Void)? = nil
}

extension EnvironmentValues {
    var wikiTap: ((String) -> Void)? {
        get { self[WikiTapKey.self] }
        set { self[WikiTapKey.self] = newValue }
    }
}
