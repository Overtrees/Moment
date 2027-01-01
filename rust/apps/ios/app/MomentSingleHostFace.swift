// MomentSingleHostFace.swift：MD 预览单宿
// 主面型栅格（308 B 件整替：B 为唯一 MD
// 预览承载，全型补齐）。Quote/Callout/
// Code/Table/Math/Divider/Image 编译为
// NSTextAttachment 栅格面入块内单串：面语
// 言认 T.mdFace* 令牌（内距/半径/面底/描
// 边），不新造数值。超宽面栅格认自然宽，
// 承载 overlay 横滚承接（编译面登记）；
// 面内点按几何（内文原点/标题矩形/cell
// 矩形）随 Render 回编译面登记 FaceInfo。
// callout 底角认 61ca9244 修复后口径：面
// 底内距 padV 恒在栅格图高内兑现（附件高
// = 内容高 + padV×2），不经段后距承载——
// 末段 paragraphSpacing 不入 TextKit 高、
// 面底越界被裁成平角的旧病在本面构造上不
// 存在。
import Foundation
import UIKit

enum SingleHostFace {
    struct Render {
        var image: UIImage
        var size: CGSize
        /// 内文绘制原点/文宽（quote/callout
        /// 面内字符映射认此账）。
        var innerOrigin: CGPoint = .zero
        var innerWidth: CGFloat = 0
        /// callout 标题行矩形（folding 开合
        /// 点按面）。
        var titleRect: CGRect = .zero
        /// 表格 cell 矩形（行主序，cell 字符
        /// 映射认此账）。
        var cellRects: [[CGRect]] = []
    }

    /// 栅格画布：动态色按明暗 trait 解析
    /// （面底/字色皆动态 UIColor，画时认
    /// 显式 trait 不认 ambient，公式图同规）。
    private static func canvas(
        _ size: CGSize, dark: Bool,
        _ draw: (CGContext) -> Void) -> UIImage {
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = UIScreen.main.scale
        fmt.opaque = false
        let r = UIGraphicsImageRenderer(
            size: size, format: fmt)
        let trait = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        return r.image { ctx in
            trait.performAsCurrent {
                draw(ctx.cgContext)
            }
        }
    }

    private static func rounded(
        _ rect: CGRect, fill: UIColor?,
        stroke: UIColor?) {
        let p = UIBezierPath(
            roundedRect: rect,
            cornerRadius: T.mdFaceRadius)
        if let fill {
            fill.setFill()
            p.fill()
        }
        if let stroke {
            stroke.setStroke()
            p.lineWidth = 0.5
            p.stroke()
        }
    }

    /// 属性串量测（面宽收窄/面高派生单点）：
    /// boundingRect 认行片段原点，宽取最大
    /// 行宽上取整、高取整串高。
    static func measure(
        _ attr: NSAttributedString,
        width: CGFloat) -> CGSize {
        guard attr.length > 0 else { return .zero }
        let b = attr.boundingRect(
            with: CGSize(width: width,
                         height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin,
                      .usesFontLeading],
            context: nil)
        return CGSize(width: ceil(b.width),
                      height: ceil(b.height))
    }

    private static func drawAttr(
        _ attr: NSAttributedString, in rect: CGRect) {
        attr.draw(
            with: rect,
            options: [.usesLineFragmentOrigin,
                      .usesFontLeading],
            context: nil)
    }

    /// 面内文尾随空白裁剪（308 真机警告
    /// callout 下距约两行）：内文为空时编译
    /// 面物化 blankSegment 占位（单空格），
    /// 尾随空段同形——占位行高+段距被面高
    /// 账当真实内容计入，框高不随文本收紧、
    /// 下距虚胖一行余。面高恒认裁剪后内文
    /// （全空白 = 无内文），量测与绘制同认
    /// 裁剪串，上下距恒 padV 对称。代码面
    /// 尾随空行是源码真值不裁。
    static func trimmedInner(
        _ attr: NSAttributedString)
        -> NSAttributedString {
        let ns = attr.string as NSString
        var end = ns.length
        while end > 0 {
            let ch = ns.character(at: end - 1)
            if ch == 32 || ch == 10 || ch == 9
                || ch == 13 {
                end -= 1
            } else { break }
        }
        if end == ns.length { return attr }
        return attr.attributedSubstring(
            from: NSRange(location: 0, length: end))
    }

    // ── Quote ─────────────────────────────
    /// 引用面：mdFaceBg（嵌套递进一档）+
    /// 0.5 mdFaceBorder + 半径 mdFaceRadius，
    /// 纵内距 mdFaceQuotePadV、文起点
    /// mdFaceQuoteTextX、右内距 mdFacePadH，
    /// 引号标落左内距带（MdQuoteMark 同位）。
    /// 单列收宽：面宽 = min(文宽, 内文量宽 +
    /// 左右内距)，与预览 fitWidth 同口径。
    static func quote(
        inner: NSAttributedString, depth: Int,
        textWidth: CGFloat, dark: Bool,
        fillWidth: Bool = false) -> Render {
        let inner = trimmedInner(inner)
        // 双栏顶层填栏（旧 wideTop 口径）：
        // 文起点认宽屏档、面宽恒满文栏；单
        // 列/嵌套收宽保留。
        let lead = fillWidth
            ? T.mdFaceQuoteTextXWide
            : T.mdFaceQuoteTextX
        let trail = fillWidth ? 12 : T.mdFacePadH
        let padV = fillWidth ? 9 : T.mdFaceQuotePadV
        let avail = max(40, textWidth - lead - trail)
        let m = measure(inner, width: avail)
        let w = fillWidth ? textWidth
            : min(textWidth, m.width + lead + trail)
        let h = m.height + padV * 2
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { _ in
            rounded(CGRect(origin: .zero, size: size),
                    fill: depth > 0
                        ? T.mdFaceBgNestedUI
                        : T.mdFaceBgUI,
                    stroke: T.mdFaceBorderUI)
            // 边饰认 blockLayout quoteEdge：
            // mark 引号标 / bar 左边线 / none。
            switch BlockStyleStore.shared.tokens
                .quote.quoteEdge {
            case "bar":
                T.mdFaceQuoteMarkUI.setFill()
                UIBezierPath(
                    roundedRect: CGRect(
                        x: 8, y: 10, width: 3,
                        height: max(0, h - 20)),
                    cornerRadius: 2).fill()
            case "none":
                break
            default:
                let mark = NSAttributedString(
                    string: "\u{201C}",
                    attributes: [
                        .font: Marks.dynFont(
                            size: T.mdFaceQuoteMarkSize,
                            weight: .bold),
                        .foregroundColor:
                            T.mdFaceQuoteMarkUI,
                    ])
                mark.draw(at: CGPoint(
                    x: T.mdFaceQuoteMarkX,
                    y: T.mdFaceQuoteMarkY))
            }
            drawAttr(inner, in: CGRect(
                x: lead, y: padV,
                width: w - lead - trail,
                height: m.height))
        }
        return Render(
            image: img, size: size,
            innerOrigin: CGPoint(x: lead, y: padV),
            innerWidth: w - lead - trail)
    }

    // ── Callout ───────────────────────────
    /// Callout 面：淡色面 mdFaceCalloutBgUI
    /// 去描边、内距 mdFacePadV/mdFacePadH，
    /// 标题行 = 图标 chip（mdFaceCalloutChip
    /// 径玻璃罩同值底 + 语义色字形）+ 标题
    /// mdFaceCalloutTitleSize 粗体，与正文距
    /// 5（旧 callout 面 spacing 同值）。
    /// 面高含底 padV（61ca9244 口径，见文件
    /// 头），收宽同引用面。
    static func callout(
        style: String, title: String,
        inner: NSAttributedString,
        textWidth: CGFloat, dark: Bool,
        folding: Bool = false, open: Bool = true,
        fillWidth: Bool = false) -> Render {
        let inner = trimmedInner(inner)
        let padH = T.mdFacePadH
        let padV = T.mdFacePadV
        let chip = T.mdFaceCalloutChip
        let titleAttr = NSAttributedString(
            string: title,
            attributes: [
                .font: Marks.dynFont(
                    size: T.mdFaceCalloutTitleSize,
                    weight: .bold),
                .foregroundColor: T.textMainUI,
            ])
        let titleW = measure(titleAttr,
                             width: textWidth).width
        // folding chevron（11 粗 accent，旧
        // 旧 callout 面同账）：标题后 8 距。
        let chevW: CGFloat = folding ? 8 + 11 : 0
        let headW = chip + 8 + titleW + chevW
        let avail = max(40, textWidth - padH * 2)
        let m = measure(inner, width: avail)
        let w = fillWidth ? textWidth
            : min(textWidth,
                  max(headW, m.width) + padH * 2)
        let headH = max(chip,
                        measure(titleAttr,
                                width: avail).height)
        let bodyGap: CGFloat = inner.length > 0
            ? 5 : 0
        let h = padV * 2 + headH + bodyGap + m.height
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { _ in
            rounded(CGRect(origin: .zero, size: size),
                    fill: T.mdFaceCalloutBgUI(
                        style,
                        tone: BlockStyleStore.shared
                            .tokens.callout
                            .calloutTone),
                    stroke: nil)
            let chipRect = CGRect(
                x: padH, y: padV,
                width: chip, height: chip)
            T.mdFaceCalloutChipBgUI.setFill()
            UIBezierPath(ovalIn: chipRect).fill()
            if let glyph = UIImage(
                systemName: calloutIcon(style),
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize:
                            T.mdFaceCalloutGlyph,
                        weight: .bold))?
                .withTintColor(
                    T.calloutAccentUI(style),
                    renderingMode: .alwaysOriginal) {
                let gs = glyph.size
                glyph.draw(in: CGRect(
                    x: chipRect.midX - gs.width / 2,
                    y: chipRect.midY - gs.height / 2,
                    width: gs.width,
                    height: gs.height))
            }
            drawAttr(titleAttr, in: CGRect(
                x: padH + chip + 8,
                y: padV + (headH
                    - measure(titleAttr,
                              width: avail).height) / 2,
                width: max(0, w - padH * 2 - chip - 8),
                height: headH))
            if folding,
               let glyph = UIImage(
                systemName: Icons.chevronDown,
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize: 11,
                        weight: .bold))?
                .withTintColor(
                    T.calloutAccentUI(style),
                    renderingMode: .alwaysOriginal) {
                // 开态 chevron 转 180（旧 M28
                // 旋转口径静态兑现）。
                let gs = glyph.size
                let cx = padH + chip + 8 + titleW
                    + 8 + gs.width / 2
                let cy = padV + headH / 2
                if let ctx = UIGraphicsGetCurrentContext() {
                    ctx.saveGState()
                    ctx.translateBy(x: cx, y: cy)
                    if open {
                        ctx.rotate(by: .pi)
                    }
                    glyph.draw(in: CGRect(
                        x: -gs.width / 2,
                        y: -gs.height / 2,
                        width: gs.width,
                        height: gs.height))
                    ctx.restoreGState()
                }
            }
            if inner.length > 0 {
                drawAttr(inner, in: CGRect(
                    x: padH,
                    y: padV + headH + bodyGap,
                    width: w - padH * 2,
                    height: m.height))
            }
        }
        return Render(
            image: img, size: size,
            innerOrigin: CGPoint(
                x: padH,
                y: padV + headH + bodyGap),
            innerWidth: w - padH * 2,
            titleRect: CGRect(
                x: 0, y: 0, width: w,
                height: padV + headH
                    + (inner.length > 0
                        ? bodyGap / 2 : padV)))
    }

    /// callout 图标名（旧 callout 面 icon
    /// 同表，面栅格与预览面同字形）。
    private static func calloutIcon(
        _ style: String) -> String {
        switch style {
        case "tip": return Icons.lightbulbFill
        case "warning":
            return Icons.exclamationmarkTriangleFill
        case "important":
            return Icons.exclamationmarkCircleFill
        case "caution":
            return Icons.exclamationmarkOctagonFill
        default: return Icons.infoCircleFill
        }
    }

    // ── Code ──────────────────────────────
    /// 代码面自然宽：最长行等宽 13 量宽 +
    /// 横内距×2 + 语言 chip 预留 56。超文
    /// 宽面认自然宽栅格、承载 overlay 横滚
    /// （旧 pre overflow-x 同语义）。
    static func codeNaturalWidth(
        code: String, lang: String?,
        wide: Bool = false) -> CGFloat {
        let font = Marks.dynFont(
            size: 13, style: .footnote, mono: true)
        let longest = code
            .split(separator: "\n",
                   omittingEmptySubsequences: false)
            .map { line in
                (String(line) as NSString)
                    .size(withAttributes:
                        [.font: font]).width
            }
            .max() ?? 0
        let chipReserve: CGFloat =
            (lang?.isEmpty == false) ? 56 : 0
        return ceil(longest)
            + (wide ? 12 : T.mdFacePadH) * 2
            + chipReserve
    }

    /// 代码面：mdFaceCodeBg + 0.5 描边 +
    /// 半径，内距单列 12/14、双栏顶层
    /// 10/12，等宽 13 行距 7.8 不折行，语
    /// 言 chip 右上。面宽恒自然宽（超文宽
    /// overlay 横滚，附件界封顶文宽）。
    static func code(
        code: String, lang: String?,
        textWidth: CGFloat, dark: Bool,
        wide: Bool = false) -> Render {
        let padH: CGFloat = wide ? 12 : T.mdFacePadH
        let padV: CGFloat = wide ? 10 : T.mdFacePadV
        let ps = NSMutableParagraphStyle()
        ps.lineSpacing = 7.8
        ps.lineBreakMode = .byClipping
        let attr = NSAttributedString(
            string: code,
            attributes: [
                .font: Marks.dynFont(
                    size: 13, style: .footnote,
                    mono: true),
                .foregroundColor: T.textMainUI,
                .paragraphStyle: ps,
            ])
        let natW = codeNaturalWidth(
            code: code, lang: lang, wide: wide)
        let w = max(natW, 40)
        let m = measure(attr, width: max(40, w))
        let h = m.height + padV * 2
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { _ in
            rounded(CGRect(origin: .zero, size: size),
                    fill: T.mdFaceCodeBgUI(
                        surface: BlockStyleStore
                            .shared.tokens.codeBlock
                            .codeSurface),
                    stroke: T.mdFaceBorderUI)
            drawAttr(attr, in: CGRect(
                x: padH, y: padV,
                width: w - padH * 2,
                height: m.height))
            if let lang, !lang.isEmpty {
                let chipAttr = NSAttributedString(
                    string: lang,
                    attributes: [
                        .font: Marks.dynFont(size: 11),
                        .foregroundColor:
                            T.glassSubtitleUI,
                    ])
                let cw = measure(chipAttr,
                                 width: w).width + 16
                let ch: CGFloat = 22
                let rect = CGRect(
                    x: w - 8 - cw, y: 8,
                    width: cw, height: ch)
                T.mdFaceCalloutChipBgUI.setFill()
                UIBezierPath(
                    roundedRect: rect,
                    cornerRadius: ch / 2).fill()
                drawAttr(chipAttr, in: CGRect(
                    x: rect.minX + 8,
                    y: rect.minY + 3,
                    width: cw - 16, height: ch))
            }
        }
        return Render(image: img, size: size)
    }

    // ── Table ─────────────────────────────
    /// 表格列宽派生：逐列 cell 量宽 + 横内距
    /// ×2，钳 [mdTableCellMinWidth,
    /// mdTableCellMaxWidth]（border-box 同
    /// 旧 cell 面口径，单列档内距）。
    /// 自然宽 = 列宽和；超文宽编译面回退。
    static func tableColumnWidths(
        cells: [[NSAttributedString]]) -> [CGFloat] {
        guard let cols = cells.map(\.count).max(),
              cols > 0 else { return [] }
        let padH = T.mdTableCellPadH(
            density: BlockStyleStore.shared.tokens
                .table.tableDensity)
        return (0..<cols).map { ci in
            let widest = cells.compactMap { row in
                row.indices.contains(ci)
                    ? measure(row[ci],
                              width: T.mdTableCellMaxWidth
                                  - padH * 2)
                        .width
                    : nil
            }.max() ?? 0
            return min(T.mdTableCellMaxWidth,
                       max(T.mdTableCellMinWidth,
                           widest + padH * 2))
        }
    }

    /// 表格面：mdFaceBg + 0.5 描边 + 半径
    /// 外框裁切，表头 fillSubtle 底，行间
    /// mdTableSeparator 分隔线（末行后不画），
    /// cell 内距 mdTableCellPadV/H，行高认
    /// cell 量高 + 纵内距×2（下限字号×
    /// mdTableLineHeight + 内距，空 cell
    /// strut 同预览面）。cells[0] 为表头行。
    static func table(
        cells: [[NSAttributedString]],
        aligns: [Int], dark: Bool,
        wide: Bool = false) -> Render {
        let widths = tableColumnWidths(cells: cells)
        // 双栏顶层 min 宽归零（旧 wideTop
        // 口径）；超文宽自然宽 overlay 横滚。
        let w = max(wide ? 0 : T.mdTableMinWidth,
                    widths.reduce(0, +))
        let density = BlockStyleStore.shared
            .tokens.table.tableDensity
        let padH = T.mdTableCellPadH(
            density: density)
        let padV = T.mdTableCellPadV(
            density: density)
        var rowHs: [CGFloat] = []
        for (ri, row) in cells.enumerated() {
            let fontSize = ri == 0
                ? T.mdTableHeadSize
                : T.mdTableFontSize
            var rh = fontSize * T.mdTableLineHeight
            for (ci, cell) in row.enumerated()
            where widths.indices.contains(ci) {
                rh = max(rh, measure(
                    cell,
                    width: widths[ci] - padH * 2)
                    .height)
            }
            rowHs.append(rh + padV * 2)
        }
        let sep = T.mdTableSeparatorWidth
        let h = rowHs.reduce(0, +)
            + sep * CGFloat(max(0, cells.count - 1))
        // cell 矩形账（点按映射与绘制同源
        // 几何：列宽/行高/分隔线逐值同账）。
        var cellRects: [[CGRect]] = []
        var rectY: CGFloat = 0
        for (ri, row) in cells.enumerated() {
            var rectX: CGFloat = 0
            var outRow: [CGRect] = []
            for ci in row.indices {
                let cw = widths.indices.contains(ci)
                    ? widths[ci] : 0
                outRow.append(CGRect(
                    x: rectX, y: rectY,
                    width: cw, height: rowHs[ri]))
                rectX += cw
            }
            cellRects.append(outRow)
            rectY += rowHs[ri]
            if ri < cells.count - 1 {
                rectY += sep
            }
        }
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { ctx in
            let frame = CGRect(origin: .zero,
                               size: size)
            rounded(frame, fill: T.mdFaceBgUI,
                    stroke: nil)
            ctx.saveGState()
            UIBezierPath(
                roundedRect: frame,
                cornerRadius: T.mdFaceRadius).addClip()
            var y: CGFloat = 0
            for (ri, row) in cells.enumerated() {
                if ri == 0 {
                    T.fillSubtleUI.setFill()
                    ctx.fill(CGRect(
                        x: 0, y: y, width: w,
                        height: rowHs[ri]))
                }
                var x: CGFloat = 0
                for (ci, cell) in row.enumerated()
                where widths.indices.contains(ci) {
                    drawAttr(cell, in: CGRect(
                        x: x + padH, y: y + padV,
                        width: widths[ci] - padH * 2,
                        height: rowHs[ri] - padV * 2))
                    x += widths[ci]
                }
                y += rowHs[ri]
                if ri < cells.count - 1 {
                    T.mdTableSeparatorUI.setFill()
                    ctx.fill(CGRect(
                        x: 0, y: y, width: w,
                        height: sep))
                    y += sep
                }
            }
            ctx.restoreGState()
            rounded(frame, fill: nil,
                    stroke: T.mdFaceBorderUI)
        }
        return Render(image: img, size: size,
                      cellRects: cellRects)
    }

    // ── Image ─────────────────────────────
    /// MD 图面（旧预览图口径）：自然
    /// 宽封顶文宽不放大、原比例高、半径
    /// Radius.mdImage 裁切。动图静态首帧入
    /// 栅格，活帧由承载 overlay 承接。
    static func image(
        _ image: UIImage,
        textWidth: CGFloat, dark: Bool) -> Render {
        let nat = image.size
        let w = min(max(nat.width, 1), textWidth)
        let h = nat.width > 0
            ? w * nat.height / nat.width : w
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { ctx in
            UIBezierPath(
                roundedRect: CGRect(
                    origin: .zero, size: size),
                cornerRadius: Radius.mdImage)
                .addClip()
            image.draw(in: CGRect(
                origin: .zero, size: size))
            _ = ctx
        }
        return Render(image: img, size: size)
    }

    /// 图占位面（加载中/失败）：满文宽高
    /// 120 fillSubtle + 中心图标（旧占位同
    /// 账），就绪后重编译换真面。
    static func imagePlaceholder(
        textWidth: CGFloat, failed: Bool,
        dark: Bool) -> Render {
        let size = CGSize(
            width: max(textWidth, 40), height: 120)
        let img = canvas(size, dark: dark) { _ in
            let p = UIBezierPath(
                roundedRect: CGRect(
                    origin: .zero, size: size),
                cornerRadius: Radius.mdImage)
            T.fillSubtleUI.setFill()
            p.fill()
            if let glyph = UIImage(
                systemName: failed
                    ? Icons.photoBadgeExclamationmark
                    : Icons.photo,
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize: 28))?
                .withTintColor(
                    T.textSecondaryUI,
                    renderingMode: .alwaysOriginal) {
                let gs = glyph.size
                glyph.draw(in: CGRect(
                    x: (size.width - gs.width) / 2,
                    y: (size.height - gs.height) / 2,
                    width: gs.width,
                    height: gs.height))
            }
        }
        return Render(image: img, size: size)
    }

    // ── Math / Divider ────────────────────
    /// 块公式面：mdFaceMathBg 极淡面 + 0.5
    /// 描边 + 半径，内距 mdFacePadV/H，图
    /// 居中、内容高 = 图高 + 4（旧公式面
    /// 同账）。pending 不上面：占位高 28
    /// 透明图（旧高度盒初始值），就绪后重
    /// 编译换真面（编译缓存认 store 版本）。
    static func math(
        image: UIImage?, dark: Bool) -> Render {
        guard let image else {
            let size = CGSize(width: 28, height: 28)
            let img = canvas(size, dark: dark) { _ in }
            return Render(image: img, size: size)
        }
        let padH = T.mdFacePadH
        let padV = T.mdFacePadV
        let contentH = image.size.height + 4
        let w = image.size.width + padH * 2
        let h = contentH + padV * 2
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { _ in
            rounded(CGRect(origin: .zero, size: size),
                    fill: T.mdFaceMathBgUI,
                    stroke: T.mdFaceBorderUI)
            image.draw(in: CGRect(
                x: padH,
                y: padV + (contentH
                    - image.size.height) / 2,
                width: image.size.width,
                height: image.size.height))
        }
        return Render(image: img, size: size)
    }

    /// 公式失败面：红等宽 tex 居中（MdMath-
    /// View failed 同形），面底同 ready 面。
    static func mathFailed(
        tex: String, textWidth: CGFloat,
        dark: Bool) -> Render {
        let attr = NSAttributedString(
            string: tex,
            attributes: [
                .font: Marks.dynFont(
                    size: 14, mono: true),
                .foregroundColor: T.mathFailUI,
            ])
        let padH = T.mdFacePadH
        let padV = T.mdFacePadV
        let m = measure(attr,
                        width: max(40,
                                   textWidth - padH * 2))
        let w = min(textWidth, m.width + padH * 2)
        let h = m.height + 6 * 2 + padV * 2
        let size = CGSize(width: w, height: h)
        let img = canvas(size, dark: dark) { _ in
            rounded(CGRect(origin: .zero, size: size),
                    fill: T.mdFaceMathBgUI,
                    stroke: T.mdFaceBorderUI)
            drawAttr(attr, in: CGRect(
                x: padH, y: padV + 6,
                width: w - padH * 2,
                height: m.height))
        }
        return Render(image: img, size: size)
    }

    /// 分隔线面：渐变线（clear →
    /// borderSoft → clear）1pt + 上下 6
    /// （旧 Divider 支同账），满文宽。
    static func divider(
        textWidth: CGFloat, dark: Bool) -> Render {
        let size = CGSize(width: textWidth,
                          height: 13)
        let img = canvas(size, dark: dark) { ctx in
            let colors = [
                UIColor.clear.cgColor,
                T.borderSoftUI.cgColor,
                UIColor.clear.cgColor,
            ] as CFArray
            guard let grad = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors,
                locations: [0, 0.5, 1]) else { return }
            ctx.saveGState()
            ctx.clip(to: CGRect(x: 0, y: 6,
                                width: textWidth,
                                height: 1))
            ctx.drawLinearGradient(
                grad,
                start: CGPoint(x: 0, y: 6.5),
                end: CGPoint(x: textWidth, y: 6.5),
                options: [])
            ctx.restoreGState()
        }
        return Render(image: img, size: size)
    }

    /// 待办勾选标记图（列表原生串附件）：
    /// 宽 = TodoGeom.textStart（leading+slot+
    /// gap，文起点同预览面 62），圆图标
    /// TodoGeom.icon 居 slot 中，未选
    /// checkBorder / 已选 checkmark.circle.
    /// fill checkChecked（真型 todo 同形）。
    static func todoMarker(
        checked: Bool, dark: Bool) -> Render {
        let size = CGSize(width: TodoGeom.textStart,
                          height: TodoGeom.icon)
        let img = canvas(size, dark: dark) { _ in
            let name = TodoGeom.symbol(
                checked: checked,
                marker: BlockStyleStore.shared
                    .tokens.todo.todoMarker)
            guard let glyph = UIImage(
                systemName: name,
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize: TodoGeom.icon,
                        weight: .regular))?
                .withTintColor(
                    checked ? T.checkCheckedUI
                        : T.checkBorderUI,
                    renderingMode: .alwaysOriginal)
            else { return }
            let gs = glyph.size
            let cx = TodoGeom.leading
                + TodoGeom.slot / 2
            glyph.draw(in: CGRect(
                x: cx - gs.width / 2,
                y: (size.height - gs.height) / 2,
                width: gs.width, height: gs.height))
        }
        return Render(image: img, size: size)
    }
}
