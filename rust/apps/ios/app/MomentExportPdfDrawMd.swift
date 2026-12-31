// PDF 自绘 MD 解析树分册（线 AE2）：MD 源段
// 落回落绘制——判据与节点集与 HTML 臂
// ExportMdTree 同门同集，几何认 MdFace 令
// 牌。回落旧形只绘源文本 runs，表格/标注/
// 列表/代码等 MD 块出字面源符号（用户
// 2026-12-18 实报 MD 块不可用同族面）。
import Foundation
import UIKit
import CoreText
import CoreGraphics

extension PdfDrawFlow {

    /// callout 图标 chip 自绘（线 AE2：回落面
    /// 旧形只绘标题文本、圆形图标恒缺，用户
    /// 2026-12-18 实报；与编辑页 MdCallout-
    /// IconChip 同形：玻璃圆 + 0.5 边 + SF 符
    /// 号语义色，chip 中心与标题行同轴）。
    func drawCalloutChip(variant v: String,
                         rect: CGRect) {
        guard let c = pageCtx else { return }
        let circle = UIBezierPath(ovalIn: rect).cgPath
        theme.glassControlBg.setFill()
        c.addPath(circle)
        c.fillPath()
        theme.glassControlBorder.setStroke()
        c.addPath(circle)
        c.setLineWidth(0.5)
        c.strokePath()
        let name: String
        switch v {
        case "tip": name = Icons.lightbulbFill
        case "warning":
            name = Icons.exclamationmarkTriangleFill
        case "important":
            name = Icons.exclamationmarkCircleFill
        case "caution":
            name = Icons.exclamationmarkOctagonFill
        default: name = Icons.infoCircleFill
        }
        let accent = PdfDrawTheme.parseColor(
            theme.varsMap["--callout-\(v)-icon"] ?? "")
        let glyph = T.mdFaceCalloutGlyph * scaleK
        let cfg = UIImage.SymbolConfiguration(
            pointSize: glyph, weight: .bold)
        guard let img = UIImage(
            systemName: name, withConfiguration: cfg)?
            .withTintColor(accent,
                           renderingMode: .alwaysOriginal)
        else { return }
        let s = img.size
        img.draw(in: CGRect(
            x: rect.midX - s.width / 2,
            y: rect.midY - s.height / 2,
            width: s.width, height: s.height))
    }

    /// MD 源段落入口：解析树逐节点绘制（块间
    /// 6pt，与 HTML 臂块距同档）。
    func drawMdTree(_ b: BlockState) {
        let json = mdParseJson(text: b.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        let base = Marks.dynFont(size: 16)
        for (i, raw) in arr.enumerated() {
            if i > 0 { advance(6) }
            drawMdNode(raw, x: colX, width: colW,
                       base: base, block: b)
        }
        advance(base.pointSize * 0.65)
    }

    /// 节点分发（形态与 ExportMdTree.node 同
    /// 集；未知节点不呈现、与编辑页同口径）。
    func drawMdNode(_ raw: Any, x: CGFloat,
                    width: CGFloat, base: UIFont,
                    block b: BlockState) {
        if let name = raw as? String {
            if name == "Divider" {
                drawMdDivider(x: x, width: width)
            }
            return
        }
        guard let d = raw as? [String: Any],
              let k = d.keys.first, let v = d[k]
        else { return }
        let lv = v as? [String: Any] ?? [:]
        switch k {
        case "Heading":
            let level = lv["level"] as? Int ?? 2
            let style: UIFont.TextStyle = level <= 1
                ? .title1 : level == 2 ? .title2 : .title3
            let font = Marks.dynFont(
                size: T.mdFaceHeadingSize(level: level),
                weight: .bold, style: style)
            let attr = mdSegsAttr(
                lv["segs"] as? [Any] ?? [],
                base: font, block: b)
            if attr.length > 0 {
                flowText(attr, x: x, width: width)
            }
        case "Para":
            drawMdSegs(lv["segs"] as? [Any] ?? [],
                       x: x, width: width,
                       base: base, block: b)
        case "Code":
            drawMdCode(lv, x: x, width: width)
        case "Math":
            drawMdMath(tex: lv["tex"] as? String ?? "",
                       x: x, width: width, base: base)
        case "Quote":
            drawMdQuote(lv, x: x, width: width,
                        block: b)
        case "Callout":
            drawMdCallout(lv, x: x, width: width,
                          block: b)
        case "List":
            drawMdList(lv, x: x, width: width,
                       base: base, block: b)
        case "Table":
            drawMdTable(lv, x: x, width: width,
                        block: b)
        case "Footnotes":
            drawMdFootnotes(lv, x: x, width: width,
                            base: base, block: b)
        default:
            break
        }
    }

    /// 节点测高（容器 bg 账与绘制同源逐式）。
    func measureMdNode(_ raw: Any, width: CGFloat,
                       base: UIFont,
                       block b: BlockState) -> CGFloat {
        if let name = raw as? String {
            return name == "Divider" ? 13 : 0
        }
        guard let d = raw as? [String: Any],
              let k = d.keys.first, let v = d[k]
        else { return 0 }
        let lv = v as? [String: Any] ?? [:]
        switch k {
        case "Heading":
            let level = lv["level"] as? Int ?? 2
            let style: UIFont.TextStyle = level <= 1
                ? .title1 : level == 2 ? .title2 : .title3
            let font = Marks.dynFont(
                size: T.mdFaceHeadingSize(level: level),
                weight: .bold, style: style)
            return measureText(
                mdSegsAttr(lv["segs"] as? [Any] ?? [],
                           base: font, block: b),
                width: width)
        case "Para":
            return measureMdSegs(
                lv["segs"] as? [Any] ?? [],
                width: width, base: base, block: b)
        case "Code":
            let font = Marks.dynFont(size: 13,
                                     mono: true)
            let attr = NSAttributedString(
                string: lv["code"] as? String ?? "",
                attributes: [.font: font])
            let langH: CGFloat =
                (lv["lang"] as? String)?.isEmpty == false
                ? 16 : 0
            return measureText(
                attr, width: width - 28 * scaleK)
                + langH + 24
        case "Math":
            return measureMdMath(
                tex: lv["tex"] as? String ?? "",
                width: width, base: base)
        case "Quote":
            let innerW = width
                - (T.mdFaceQuoteTextX + T.mdFacePadH)
                * scaleK
            let qBase = Marks.dynFont(
                size: T.mdFaceQuoteSize,
                style: .subheadline)
            return 20 + measureMdBlocks(
                lv["blocks"] as? [Any] ?? [],
                width: innerW, base: qBase, block: b)
        case "Callout":
            let innerW = width - 28 * scaleK
            let cBase = Marks.dynFont(
                size: 14, style: .subheadline)
            let innerH = measureMdBlocks(
                lv["blocks"] as? [Any] ?? [],
                width: innerW, base: cBase, block: b)
            let headerH = mdCalloutHeaderH(
                lv, width: width, base: cBase)
            return 12 + headerH
                + (innerH > 0 ? 4 : 0) + innerH + 12
        case "List":
            return measureMdList(lv, width: width,
                                 base: base, block: b)
        case "Table":
            return measureMdTable(lv, width: width,
                                  block: b)
        case "Footnotes":
            var h: CGFloat = 13
            for itemAny in lv["items"] as? [Any] ?? [] {
                let item = itemAny as? [String: Any]
                    ?? [:]
                h += measureMdBlocks(
                    item["blocks"] as? [Any] ?? [],
                    width: width - 22 * scaleK,
                    base: base, block: b) + 6
            }
            return h
        default:
            return 0
        }
    }

    func measureMdBlocks(_ blocks: [Any],
                         width: CGFloat, base: UIFont,
                         block b: BlockState) -> CGFloat {
        var h: CGFloat = 0
        for (i, raw) in blocks.enumerated() {
            if i > 0 { h += 6 }
            h += measureMdNode(raw, width: width,
                               base: base, block: b)
        }
        return h
    }

    func drawMdBlocks(_ blocks: [Any], x: CGFloat,
                      width: CGFloat, base: UIFont,
                      block b: BlockState) {
        for (i, raw) in blocks.enumerated() {
            if i > 0 { advance(6) }
            drawMdNode(raw, x: x, width: width,
                       base: base, block: b)
        }
    }

    /// 段归因（MdRender.runs 派生 + 公式切分 +
    /// 节奏，与 typed 段落同路）。
    func mdSegsAttr(_ segs: [Any], base: UIFont,
                    block b: BlockState)
        -> NSAttributedString {
        Marks.withRhythm(
            attributedWithMathSplit(
                runs: MdRender.runs(segs), base: base),
            block: b)
    }

    /// 段分组绘制（与 ExportMdTree.segsHTML
    /// 同规：Image 独立成图、display 公式独立
    /// 成块、余者聚文本组）。
    func drawMdSegs(_ segs: [Any], x: CGFloat,
                    width: CGFloat, base: UIFont,
                    block b: BlockState) {
        var cur: [Any] = []
        func flush() {
            if !cur.isEmpty {
                let attr = mdSegsAttr(cur, base: base,
                                      block: b)
                if attr.length > 0 {
                    flowText(attr, x: x, width: width)
                }
                cur = []
            }
        }
        for s in segs {
            if let d = s as? [String: Any],
               let img = d["Image"] as? [String: Any],
               let src = img["src"] as? String {
                flush()
                drawMdImage(src: src, x: x,
                            width: width)
            } else if let d = s as? [String: Any],
                      let mv = d["Math"]
                        as? [String: Any],
                      mv["display"] as? Bool == true {
                flush()
                drawMdMath(
                    tex: mv["tex"] as? String ?? "",
                    x: x, width: width, base: base)
            } else {
                cur.append(s)
            }
        }
        flush()
    }

    func measureMdSegs(_ segs: [Any], width: CGFloat,
                       base: UIFont,
                       block b: BlockState) -> CGFloat {
        var h: CGFloat = 0
        var cur: [Any] = []
        func flush() {
            if !cur.isEmpty {
                h += measureText(
                    mdSegsAttr(cur, base: base, block: b),
                    width: width)
                cur = []
            }
        }
        for s in segs {
            if let d = s as? [String: Any],
               let img = d["Image"] as? [String: Any],
               let src = img["src"] as? String {
                flush()
                h += measureMdImage(src: src,
                                    width: width)
            } else if let d = s as? [String: Any],
                      let mv = d["Math"]
                        as? [String: Any],
                      mv["display"] as? Bool == true {
                flush()
                h += measureMdMath(
                    tex: mv["tex"] as? String ?? "",
                    width: width, base: base)
            } else {
                cur.append(s)
            }
        }
        flush()
        return h
    }

    /// 解析树图片取图（attachment:// 与裸
    /// fileId 经上下文文件表、URL 经预取池；
    /// 与 HTML 臂 imageHTML 同源同序）。
    func mdImage(src: String) -> UIImage? {
        var fid = src
        if src.hasPrefix("attachment://") {
            fid = String(src.dropFirst(
                "attachment://".count))
        }
        if let f = ctx.files[fid] {
            return PdfDrawEngine.image(for: f)
        }
        return urlImage(src)
    }

    func measureMdImage(src: String,
                        width: CGFloat) -> CGFloat {
        guard let img = mdImage(src: src) else {
            return 120
        }
        return fitSize(img.size, maxW: width).height
    }

    func drawMdImage(src: String, x: CGFloat,
                     width: CGFloat) {
        guard let img = mdImage(src: src) else {
            keepTogether(height: 120)
            drawPlaceholder(
                in: CGRect(x: x, y: cursor,
                           width: width, height: 120),
                text: Lang.t("export.img_failed"),
                radius: theme.radiusCard)
            advance(120)
            return
        }
        let size = fitSize(img.size, maxW: width)
        keepTogether(height: size.height)
        img.draw(in: CGRect(x: x, y: cursor,
                            width: size.width,
                            height: size.height))
        advance(size.height)
    }

    func measureMdMath(tex: String, width: CGFloat,
                       base: UIFont) -> CGFloat {
        if width == colW,
           let r = mathRender(tex: tex, display: true) {
            var w = r.size.width
            var h = r.size.height
            let padH = T.mdFacePadH
            if w > colW - padH * 2 {
                h *= (colW - padH * 2) / w
                w = colW - padH * 2
            }
            return h + T.mdFacePadV * 2 + 24
        }
        let attr = NSAttributedString(
            string: tex,
            attributes: [
                .font: FontFactory.derivedMono(
                    pointSize: base.pointSize,
                    weight: .regular)])
        return measureText(attr, width: width)
    }

    func drawMdMath(tex: String, x: CGFloat,
                    width: CGFloat, base: UIFont) {
        if width == colW, drawMathBlock(tex: tex) {
            return
        }
        let attr = NSAttributedString(
            string: tex,
            attributes: [
                .font: FontFactory.derivedMono(
                    pointSize: base.pointSize,
                    weight: .regular),
                .foregroundColor: theme.mathFail])
        flowText(attr, x: x, width: width)
    }

    func drawMdDivider(x: CGFloat, width: CGFloat) {
        guard let c = pageCtx else { return }
        advance(6)
        theme.border.setStroke()
        c.setLineWidth(1)
        c.move(to: CGPoint(x: x, y: cursor))
        c.addLine(to: CGPoint(x: x + width, y: cursor))
        c.strokePath()
        advance(7)
    }

    func drawMdCode(_ lv: [String: Any], x: CGFloat,
                    width: CGFloat) {
        let k = scaleK
        let font = Marks.dynFont(size: 13, mono: true)
        let attr = NSAttributedString(
            string: lv["code"] as? String ?? "",
            attributes: [
                .font: font,
                .foregroundColor: theme.textMain])
        let innerW = width - 28 * k
        let lang = (lv["lang"] as? String) ?? ""
        let langH: CGFloat = lang.isEmpty ? 0 : 16
        let h = measureText(attr, width: innerW)
        let total = h + langH + 24
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let fits = total <= themeContentBottom
            - contentTopY
        if fits {
            let rect = CGRect(x: x, y: cursor,
                              width: width, height: total)
            let path = UIBezierPath(
                roundedRect: rect,
                cornerRadius: theme.radiusMdFace).cgPath
            theme.codeBg.setFill()
            c.addPath(path)
            c.fillPath()
            theme.mdFaceBorder.setStroke()
            c.addPath(path)
            c.setLineWidth(0.5)
            c.strokePath()
        }
        advance(12)
        if !lang.isEmpty {
            let ps = NSMutableParagraphStyle()
            ps.alignment = .right
            flowText(
                NSAttributedString(
                    string: lang,
                    attributes: [
                        .font: FontFactory.baseFont(
                            size: 11 * k),
                        .foregroundColor:
                            theme.textSecondary,
                        .paragraphStyle: ps]),
                x: x + 14 * k, width: innerW)
        }
        flowText(attr, x: x + 14 * k, width: innerW)
        advance(12)
    }

    func drawMdQuote(_ lv: [String: Any], x: CGFloat,
                     width: CGFloat, block b: BlockState) {
        let k = scaleK
        let qBase = Marks.dynFont(
            size: T.mdFaceQuoteSize, style: .subheadline)
        let innerX = x + T.mdFaceQuoteTextX * k
        let innerW = width
            - (T.mdFaceQuoteTextX + T.mdFacePadH) * k
        let blocks = lv["blocks"] as? [Any] ?? []
        let innerH = measureMdBlocks(
            blocks, width: innerW, base: qBase, block: b)
        let total = innerH + 20
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let fits = total <= themeContentBottom
            - contentTopY
        if fits {
            let rect = CGRect(x: x, y: cursor,
                              width: width, height: total)
            let path = UIBezierPath(
                roundedRect: rect,
                cornerRadius: theme.radiusMdFace).cgPath
            theme.mdFaceBg.setFill()
            c.addPath(path)
            c.fillPath()
            theme.mdFaceBorder.setStroke()
            c.addPath(path)
            c.setLineWidth(0.5)
            c.strokePath()
            let mark = NSAttributedString(
                string: "\u{201C}",
                attributes: [
                    .font: Marks.dynFont(
                        size: T.mdFaceQuoteMarkSize * k,
                        weight: .bold),
                    .foregroundColor: theme.mdFaceQuoteMark])
            mark.draw(at: CGPoint(
                x: x + T.mdFaceQuoteMarkX * k,
                y: cursor + T.mdFaceQuoteMarkY * k))
        }
        advance(10)
        drawMdBlocks(blocks, x: innerX, width: innerW,
                     base: qBase, block: b)
        advance(10)
    }

    /// callout 变体/标题归一（与 HTML 臂
    /// calloutHTML 同口径）。
    func mdCalloutFace(_ lv: [String: Any])
        -> (variant: String, title: String) {
        let raw = (lv["style"] as? String ?? "note")
            .lowercased()
        let v = ["note", "tip", "warning",
                 "important", "caution"].contains(raw)
            ? raw : "note"
        var title = lv["title"] as? String ?? ""
        if title.isEmpty {
            title = Lang.t("callout.\(v)")
        } else if title.hasPrefix("md.callout.") {
            title = Lang.t(title)
        }
        return (v, title)
    }

    func mdCalloutHeaderH(_ lv: [String: Any],
                          width: CGFloat,
                          base: UIFont) -> CGFloat {
        let k = scaleK
        let chipD = T.mdFaceCalloutChip * k
        let (_, title) = mdCalloutFace(lv)
        if title.isEmpty { return chipD }
        let titleW = width - 28 * k - chipD - 8 * k
        let attr = NSAttributedString(
            string: title,
            attributes: [
                .font: FontFactory.boldVariant(of: base)])
        return max(chipD, measureText(attr, width: titleW))
    }

    func drawMdCallout(_ lv: [String: Any],
                       x: CGFloat, width: CGFloat,
                       block b: BlockState) {
        let k = scaleK
        let cBase = Marks.dynFont(
            size: 14, style: .subheadline)
        let (v, title) = mdCalloutFace(lv)
        let blocks = lv["blocks"] as? [Any] ?? []
        let innerW = width - 28 * k
        let innerH = measureMdBlocks(
            blocks, width: innerW, base: cBase, block: b)
        let headerH = mdCalloutHeaderH(
            lv, width: width, base: cBase)
        let total = 12 + headerH
            + (innerH > 0 ? 4 : 0) + innerH + 12
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let fits = total <= themeContentBottom
            - contentTopY
        if fits {
            let rect = CGRect(x: x, y: cursor,
                              width: width, height: total)
            let path = UIBezierPath(
                roundedRect: rect,
                cornerRadius: theme.radiusMdFace).cgPath
            PdfDrawTheme.parseColor(
                theme.varsMap["--callout-\(v)-bg"] ?? "")
                .setFill()
            c.addPath(path)
            c.fillPath()
        }
        advance(12)
        let chipD = T.mdFaceCalloutChip * k
        drawCalloutChip(variant: v, rect: CGRect(
            x: x + 14 * k,
            y: cursor + (headerH - chipD) / 2,
            width: chipD, height: chipD))
        if !title.isEmpty {
            let titleW = innerW - chipD - 8 * k
            let attr = NSAttributedString(
                string: title,
                attributes: [
                    .font: FontFactory.boldVariant(
                        of: cBase),
                    .foregroundColor: theme.textMain])
            let titleH = measureText(attr, width: titleW)
            let y0 = cursor
            advance((headerH - titleH) / 2)
            flowText(attr,
                     x: x + 14 * k + chipD + 8 * k,
                     width: titleW)
            cursorY = y0 + headerH
        } else {
            advance(headerH)
        }
        if innerH > 0 {
            advance(4)
            drawMdBlocks(blocks, x: x + 14 * k,
                         width: innerW, base: cBase,
                         block: b)
        }
        advance(12)
    }

    func measureMdList(_ lv: [String: Any],
                       width: CGFloat, base: UIFont,
                       block b: BlockState) -> CGFloat {
        let indent = 26 * scaleK
        var h: CGFloat = 0
        for (i, itemAny) in
            (lv["items"] as? [Any] ?? []).enumerated() {
            let item = itemAny as? [String: Any] ?? [:]
            if i > 0 { h += 4 }
            h += measureMdSegs(
                item["segs"] as? [Any] ?? [],
                width: width - indent, base: base,
                block: b)
            let sub = item["sub"] as? [Any] ?? []
            if !sub.isEmpty {
                h += 4 + measureMdBlocks(
                    sub, width: width - indent,
                    base: base, block: b)
            }
        }
        return h
    }

    func drawMdList(_ lv: [String: Any], x: CGFloat,
                    width: CGFloat, base: UIFont,
                    block b: BlockState) {
        let k = scaleK
        let indent = 26 * k
        let ordered = lv["ordered"] as? Bool ?? false
        let start = lv["start"] as? Int ?? 1
        for (i, itemAny) in
            (lv["items"] as? [Any] ?? []).enumerated() {
            let item = itemAny as? [String: Any] ?? [:]
            if i > 0 { advance(4) }
            let itemH = measureMdSegs(
                item["segs"] as? [Any] ?? [],
                width: width - indent, base: base,
                block: b)
            keepTogether(height: itemH)
            let y0 = cursor
            if let checked = item["checked"] as? Bool {
                drawMdTaskCircle(checked: checked,
                                 x: x, y: y0)
            } else if ordered {
                let label = NSAttributedString(
                    string: "\(start + i).",
                    attributes: [
                        .font: base,
                        .foregroundColor:
                            theme.textSecondary])
                label.draw(at: CGPoint(x: x, y: y0))
            } else {
                let label = NSAttributedString(
                    string: "•",
                    attributes: [
                        .font: FontFactory.boldVariant(
                            of: base),
                        .foregroundColor: theme.textMain])
                label.draw(at: CGPoint(
                    x: x + 6 * k, y: y0))
            }
            drawMdSegs(item["segs"] as? [Any] ?? [],
                       x: x + indent,
                       width: width - indent,
                       base: base, block: b)
            let sub = item["sub"] as? [Any] ?? []
            if !sub.isEmpty {
                advance(4)
                drawMdBlocks(sub, x: x + indent,
                             width: width - indent,
                             base: base, block: b)
            }
        }
    }

    /// 任务项圆形勾选面（与 typed todo 同形：
    /// 圆 + 已选 accent 填充 + 白勾）。
    func drawMdTaskCircle(checked: Bool, x: CGFloat,
                          y: CGFloat) {
        guard let c = pageCtx else { return }
        let d = 18 * scaleK
        let box = CGRect(x: x + 2 * scaleK, y: y + 2,
                         width: d, height: d)
        let path = UIBezierPath(ovalIn: box).cgPath
        if checked {
            theme.accent.setFill()
            c.addPath(path)
            c.fillPath()
            drawCenteredLine(
                text: "✓",
                font: FontFactory.baseFont(size: d * 0.55),
                color: .white, cx: box.midX,
                topY: box.minY, width: d, lineHeight: d)
        } else {
            theme.textSecondary.setStroke()
            c.addPath(path)
            c.setLineWidth(1.5)
            c.strokePath()
        }
    }

    /// 表格列宽账：自然宽（单行量测）钳
    /// [80, 288]×k、超宽等比收（与 HTML 臂
    /// min/max 同令牌）。
    func mdTableColWidths(_ lv: [String: Any],
                          width: CGFloat,
                          block b: BlockState)
        -> [CGFloat] {
        let k = scaleK
        let head = (lv["head"] as? [Any] ?? [])
            .map { $0 as? [Any] ?? [] }
        let rows = (lv["rows"] as? [Any] ?? []).map {
            ($0 as? [Any] ?? []).map { $0 as? [Any] ?? [] }
        }
        let cols = max(head.count,
                       rows.map(\.count).max() ?? 0)
        guard cols > 0 else { return [] }
        var widths: [CGFloat] = []
        for ci in 0..<cols {
            var natural: CGFloat = 0
            func consider(_ cell: [Any], headCell: Bool) {
                let font = Marks.dynFont(
                    size: (headCell
                        ? T.mdTableHeadSize
                        : T.mdTableFontSize)
                        * theme.tokens.typeFactor,
                    weight: headCell ? .bold : .regular,
                    style: .subheadline)
                let attr = MdRender.attributed(
                    cell, base: font, block: b,
                    dark: theme.dark)
                let setter = CTFramesetterCreateWithAttributedString(
                    attr as CFAttributedString)
                let size = CTFramesetterSuggestFrameSizeWithConstraints(
                    setter, CFRangeMake(0, 0), nil,
                    CGSize(
                        width: CGFloat
                            .greatestFiniteMagnitude,
                        height: CGFloat
                            .greatestFiniteMagnitude),
                    nil)
                natural = max(natural, ceil(size.width))
            }
            if ci < head.count {
                consider(head[ci], headCell: true)
            }
            for row in rows where ci < row.count {
                consider(row[ci], headCell: false)
            }
            widths.append(min(
                T.mdTableCellMaxWidth * k,
                max(T.mdTableCellMinWidth * k,
                    natural + T.mdTableCellPadH * 2 * k)))
        }
        let totalW = widths.reduce(0, +)
        if totalW > width, totalW > 0 {
            let s = width / totalW
            widths = widths.map { max(40, $0 * s) }
        }
        return widths
    }

    func mdTableCellAttr(_ cell: [Any], headCell: Bool,
                         align: Int, block b: BlockState)
        -> NSAttributedString {
        let font = Marks.dynFont(
            size: (headCell
                ? T.mdTableHeadSize : T.mdTableFontSize)
                * theme.tokens.typeFactor,
            weight: headCell ? .bold : .regular,
            style: .subheadline)
        let alignment: NSTextAlignment = align == 1
            ? .center : align == 2 ? .right : .natural
        return MdRender.attributed(
            cell, base: font, block: b, dark: theme.dark,
            lineHeightFactor: T.mdTableLineHeight,
            textAlignment: alignment)
    }

    func measureMdTable(_ lv: [String: Any],
                        width: CGFloat,
                        block b: BlockState) -> CGFloat {
        let widths = mdTableColWidths(lv, width: width,
                                      block: b)
        guard !widths.isEmpty else { return 0 }
        let aligns = lv["align"] as? [Int] ?? []
        func rowH(_ row: [[Any]], headCell: Bool)
            -> CGFloat {
            var h: CGFloat = 0
            for (ci, cell) in row.enumerated()
            where ci < widths.count {
                let a = aligns.indices.contains(ci)
                    ? aligns[ci] : 0
                h = max(h, measureText(
                    mdTableCellAttr(cell, headCell: headCell,
                                    align: a, block: b),
                    width: widths[ci]
                        - T.mdTableCellPadH * 2 * scaleK))
            }
            return h + T.mdTableCellPadV * 2 * scaleK
        }
        let head = (lv["head"] as? [Any] ?? [])
            .map { $0 as? [Any] ?? [] }
        let rows = (lv["rows"] as? [Any] ?? []).map {
            ($0 as? [Any] ?? []).map { $0 as? [Any] ?? [] }
        }
        var h = rowH(head, headCell: true)
        for row in rows { h += rowH(row, headCell: false) }
        return h
    }

    func drawMdTable(_ lv: [String: Any], x: CGFloat,
                     width: CGFloat, block b: BlockState) {
        let k = scaleK
        let widths = mdTableColWidths(lv, width: width,
                                      block: b)
        guard !widths.isEmpty, let c = pageCtx else {
            return
        }
        let aligns = lv["align"] as? [Int] ?? []
        let head = (lv["head"] as? [Any] ?? [])
            .map { $0 as? [Any] ?? [] }
        let rows = (lv["rows"] as? [Any] ?? []).map {
            ($0 as? [Any] ?? []).map { $0 as? [Any] ?? [] }
        }
        let totalW = widths.reduce(0, +)
        let totalH = measureMdTable(lv, width: width,
                                    block: b)
        keepTogether(height: totalH)
        let fits = totalH <= themeContentBottom
            - contentTopY
        if fits {
            let rect = CGRect(x: x, y: cursor,
                              width: totalW, height: totalH)
            let path = UIBezierPath(
                roundedRect: rect,
                cornerRadius: theme.radiusMdFace).cgPath
            theme.mdFaceBg.setFill()
            c.addPath(path)
            c.fillPath()
            theme.mdFaceBorder.setStroke()
            c.addPath(path)
            c.setLineWidth(0.5)
            c.strokePath()
        }
        func drawRow(_ row: [[Any]], headCell: Bool,
                     last: Bool) {
            var h: CGFloat = 0
            for (ci, cell) in row.enumerated()
            where ci < widths.count {
                let a = aligns.indices.contains(ci)
                    ? aligns[ci] : 0
                h = max(h, measureText(
                    mdTableCellAttr(cell, headCell: headCell,
                                    align: a, block: b),
                    width: widths[ci]
                        - T.mdTableCellPadH * 2 * k))
            }
            let rowH = h + T.mdTableCellPadV * 2 * k
            keepTogether(height: rowH)
            let y0 = cursor
            if headCell {
                PdfDrawTheme.parseColor(
                    theme.varsMap["--fill-subtle"] ?? "")
                    .setFill()
                c.fill(CGRect(x: x, y: y0, width: totalW,
                              height: rowH))
            }
            var cx = x
            for (ci, cell) in row.enumerated()
            where ci < widths.count {
                let a = aligns.indices.contains(ci)
                    ? aligns[ci] : 0
                let attr = mdTableCellAttr(
                    cell, headCell: headCell, align: a,
                    block: b)
                let cellH = measureText(
                    attr,
                    width: widths[ci]
                        - T.mdTableCellPadH * 2 * k)
                cursorY = y0 + (rowH - cellH) / 2
                flowText(
                    attr,
                    x: cx + T.mdTableCellPadH * k,
                    width: widths[ci]
                        - T.mdTableCellPadH * 2 * k)
                cx += widths[ci]
            }
            cursorY = y0 + rowH
            if !last {
                theme.border.setStroke()
                c.setLineWidth(T.mdTableSeparatorWidth)
                c.move(to: CGPoint(x: x, y: cursor))
                c.addLine(to: CGPoint(
                    x: x + totalW, y: cursor))
                c.strokePath()
            }
        }
        drawRow(head, headCell: true, last: rows.isEmpty)
        for (ri, row) in rows.enumerated() {
            drawRow(row, headCell: false,
                    last: ri == rows.count - 1)
        }
    }

    func drawMdFootnotes(_ lv: [String: Any],
                         x: CGFloat, width: CGFloat,
                         base: UIFont,
                         block b: BlockState) {
        guard let c = pageCtx else { return }
        advance(6)
        theme.border.setStroke()
        c.setLineWidth(1)
        c.move(to: CGPoint(x: x, y: cursor))
        c.addLine(to: CGPoint(x: x + width, y: cursor))
        c.strokePath()
        advance(7)
        let small = Marks.dynFont(size: 13,
                                  style: .footnote)
        for (idx, itemAny) in
            (lv["items"] as? [Any] ?? []).enumerated() {
            let item = itemAny as? [String: Any] ?? [:]
            if idx > 0 { advance(6) }
            let label = NSAttributedString(
                string: "\(idx + 1).",
                attributes: [
                    .font: small,
                    .foregroundColor: theme.textSecondary])
            label.draw(at: CGPoint(x: x, y: cursor))
            drawMdBlocks(
                item["blocks"] as? [Any] ?? [],
                x: x + 22 * scaleK,
                width: width - 22 * scaleK,
                base: small, block: b)
            let refs = item["ref_ids"] as? [String] ?? []
            if !refs.isEmpty {
                let back = NSAttributedString(
                    string: refs.map { _ in "↩" }
                        .joined(separator: " "),
                    attributes: [
                        .font: small,
                        .foregroundColor: theme.accent])
                flowText(back, x: x + 22 * scaleK,
                         width: width - 22 * scaleK)
            }
        }
    }
}
