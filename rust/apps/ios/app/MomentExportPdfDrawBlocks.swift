// ── 导出 PDF 自绘·逐块绘制（PdfDrawFlow 扩
// 展，plan_pdf_selfdraw_stage2_20261204 阶
// 段二线 A）：块分发与各块型绘制。矩阵全块
// 真绘制（文本族 + #12 gallery / #15 link-
// card / #16 musicCard / #17·18 attachment
// / #19 video / #20·21 list / #22 embed-
// Card）；fallback 仅余未知块（文本降级保内
// 容、计数入 Diag）。几何经 PdfDrawTheme /
// Marks / varsMap 取数（快照 CSS 单源），禁
// 第二份数字；横向 editor pt 量乘 scaleK
// （与 CSS %/cqw 折算同值，既有口径）。链接
// /音乐卡整卡注释经 registerLink 登记、URL
// 图经 prefetchedImage 取（线 B 接口）。
import Foundation
import UIKit
import CoreText

extension PdfDrawFlow {

    // ── 逐块分发 ──
    func drawBlock(_ b: BlockState) {
        switch b.type {
        case "heading": drawHeading(b)
        case "paragraph": drawParagraph(b)
        case "quote": drawQuote(b)
        case "todo": drawTodo(b)
        case "callout": drawCallout(b)
        case "codeBlock": drawCode(b)
        case "divider": drawDivider(b)
        case "decorative_divider":
            drawDecorativeDivider(b)
        case "image": drawImageBlock(b)
        case "imgTextCard": drawImgTextCard(b)
        case "imageTextRow": drawImageTextRow(b)
        case "gallery": drawGallery(b)
        case "link-card":
            drawLinkCard(b, isMusic: false)
        case "musicCard":
            drawLinkCard(b, isMusic: true)
        case "attachment": drawAttachment(b)
        case "video": drawVideo(b)
        case "bulleted-list", "numbered-list":
            drawList(b, depth: 0, originX: colX)
        case "embedCard": drawEmbed(b)
        default:
            // 未知块（矩阵 #24）：降级保正文行内
            // 渲染（与快照 default 臂同向）、
            // Diag fallback 记账——阶段二后
            // fallback 仅余此面。
            fallbackCount += 1
            let base = Marks.baseFont(for: b)
            let raw = b.runs.isEmpty
                ? NSAttributedString(
                    string: b.expandedText,
                    attributes: [
                        .font: base,
                        .foregroundColor:
                            theme.textMain])
                : Marks.attributed(
                    runs: cutHighlight(b.runs),
                    base: base, dark: theme.dark)
            let attr = Marks.withRhythm(raw, block: b)
            if attr.length > 0 {
                flowText(attr, x: colX, width: colW)
                advance(base.pointSize * 0.65)
            }
        }
    }

    func drawHeading(_ b: BlockState) {
        let base = Marks.baseFont(for: b)
        if !firstBlock {
            advance(base.pointSize * 0.65) // 标题顶距 .65em 与编辑面同档
        }
        let attr = Marks.withRhythm(
            Marks.attributed(
                runs: cutHighlight(b.runs),
                base: base, dark: theme.dark),
            block: b)
        flowText(attr, x: colX, width: colW)
        advance(base.pointSize * 0.3) // 标题底距 .3em 同档
    }

    func drawParagraph(_ b: BlockState) {
        // 独占块级公式：SVG 栅格居中真绘 + TeX
        // 透明衬底（裁定 (a)）；失败回 mono 原码
        // 面（theme.mathFail，快照 .math-source）。
        if let tex = ExportMathSplit.displayTex(
            of: b.text) {
            if drawMathBlock(tex: tex) { return }
            let base = Marks.baseFont(for: b)
            let attr = NSAttributedString(
                string: tex,
                attributes: [
                    .font: FontFactory.derivedMono(
                        pointSize: base.pointSize,
                        weight: .regular),
                    .foregroundColor: theme.mathFail])
            flowText(attr, x: colX, width: colW)
            advance(base.pointSize * 0.65)
            return
        }
        let base = Marks.baseFont(for: b)
        let attr = Marks.withRhythm(
            attributedWithMathSplit(b, base: base),
            block: b)
        guard attr.length > 0 else { return }
        flowText(attr, x: colX, width: colW)
        advance(base.pointSize * 0.65)
    }

    /// 段落 runs 的 $…$ 切分（快照 ExportMath-
    /// Split 同语义的自绘形态）：公式段以 mono
    /// 原码绘制（真形态归公式线）、余段走
    /// Marks.attributed；== 高亮经 cutHigh-
    /// light 切 mark 与快照同口径（缺口 5，
    /// 旧字面保留口径退役）。
    func attributedWithMathSplit(
        _ b: BlockState, base: UIFont
    ) -> NSAttributedString {
        let plain = ExportInlines.plain(runs: b.runs)
        guard plain.contains("$") else {
            return Marks.attributed(
                runs: cutHighlight(b.runs),
                base: base, dark: theme.dark)
        }
        let out = NSMutableAttributedString()
        for seg in ExportMathSplit.split(plain) {
            switch seg {
            case .text(let t):
                // == 切 mark（快照 markedText 同
                // 口径）：定界切除、高亮段底色 +
                // 粗体（mark.moment-highlight）。
                for (hi, seg) in ExportInlines
                    .highlightSegments(t)
                where !seg.isEmpty {
                    var at: [NSAttributedString
                        .Key: Any] = [
                        .font: hi
                            ? FontFactory
                                .boldVariant(of: base)
                            : base,
                        .foregroundColor:
                            theme.textMain]
                    if hi {
                        at[.backgroundColor] =
                            highlightBg
                    }
                    out.append(NSAttributedString(
                        string: seg, attributes: at))
                }
            case .math(let tex, _):
                // 行内公式真形态：栅格占位 run +
                // TeX 衬底；失败回 mono 原码面。
                if let m = mathInlineString(
                    tex: tex, base: base) {
                    out.append(m)
                } else {
                    out.append(NSAttributedString(
                        string: tex,
                        attributes: [
                            .font: FontFactory
                                .derivedMono(
                                    pointSize: base
                                        .pointSize
                                        * 0.85,
                                    weight: .regular),
                            .foregroundColor:
                                theme.mathFail]))
                }
            }
        }
        return out
    }

    func drawQuote(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let raw = b.runs.isEmpty
            ? NSAttributedString(
                string: b.expandedText,
                attributes: [
                    .font: base,
                    .foregroundColor: theme.textMain])
            : Marks.attributed(
                runs: cutHighlight(b.runs),
                base: base, dark: theme.dark,
                baseColor: theme.textMain)
        let attr = Marks.withRhythm(raw, block: b)
        let k = scaleK
        let textW = colW - (T.mdFaceQuoteTextX
            + T.mdFacePadH) * k
        let h = measureText(attr, width: textW)
        keepTogether(height: h + 20)
        advance(10)
        // 玻璃面 + 引号标（任务39 去左条，与
        // 编辑面同令牌同文位 mdFaceQuoteTextX）。
        flowText(attr,
                 x: colX + T.mdFaceQuoteTextX * k,
                 width: textW) {
            rect, isFirst, isLast in
            guard let c = self.pageCtx else { return }
            let top = rect.minY - (isFirst ? 10 : 0)
            let bottom = rect.maxY
                + (isLast ? 10 : 0)
            let face = UIBezierPath(
                roundedRect: CGRect(
                    x: self.colX, y: top,
                    width: self.colW,
                    height: bottom - top),
                cornerRadius: self.theme
                    .radiusMdFace).cgPath
            self.theme.mdFaceBg.setFill()
            c.addPath(face); c.fillPath()
            self.theme.mdFaceBorder.setStroke()
            c.addPath(face); c.setLineWidth(0.5)
            c.strokePath()
            if isFirst {
                let mark = NSAttributedString(
                    string: "\u{201C}",
                    attributes: [
                        .font: FontFactory.uiFont(
                            size: T.mdFaceQuoteMarkSize,
                            weight: .bold,
                            style: .body),
                        .foregroundColor: self.theme
                            .mdFaceQuoteMark])
                mark.draw(at: CGPoint(
                    x: self.colX
                        + T.mdFaceQuoteMarkX * k,
                    y: top + T.mdFaceQuoteMarkY))
            }
        }
        advance(10 + 12)
    }

    func drawTodo(_ b: BlockState) {
        let base = Marks.baseFont(for: b)
        let raw: NSAttributedString
        if !b.runs.isEmpty {
            raw = Marks.attributed(
                runs: cutHighlight(b.runs),
                base: base, dark: theme.dark)
        } else {
            raw = NSAttributedString(
                string: b.expandedText,
                attributes: [
                    .font: base,
                    .foregroundColor: theme.textMain])
        }
        var attr = Marks.withRhythm(raw, block: b)
        if b.checked {
            // 已办 = 删除线 + 变灰（编辑面
            // applyDoneStyle 全量；旧形只变灰、
            // 删除线缺位——fix_export_todo_
            // inset 对表收敛，删除线由 drawRun-
            // Decorations 逐 run 补画）。
            let m = NSMutableAttributedString(
                attributedString: attr)
            let full = NSRange(
                location: 0, length: m.length)
            m.addAttribute(.foregroundColor,
                           value: theme.textMuted,
                           range: full)
            m.addAttribute(.strikethroughStyle,
                           value: 1, range: full)
            attr = m
        }
        // 行度量收敛编辑页单点（fix_export_
        // todo_inset_20261204 立、fix_export_
        // fidelity_full_20261205 比例化）：行
        // 左内距 8 + 勾选槽 44 + 间隙 10 → 文
        // 起点 colX+62、文宽 colW−70（编辑页
        // 值），三量同乘 scaleK；圆径 theme.
        // todoD（编辑页 min(f22, 30) 派生、经
        // vars cqw 折 pt 已含 k）槽内居中；行
        // 高 = max(44k, 文高)、圆与文同轴垂直
        // 居中（编辑页 HStack .center 同形）。
        // 旧形（圆 20 贴列左、文 +30、顶对齐）
        // 系抄快照 CSS 旧值，与 CSS 面同批退
        // 役；未比例化的 62/70 在纸面相对缩水
        // 即 117 装机实报的量尺差。
        let k = scaleK
        let d = theme.todoD
        let textW = colW - 70 * k
        let h = measureText(attr, width: textW)
        let rowH = max(44 * k, h)
        keepTogether(height: rowH)
        guard let c = pageCtx else { return }
        let savedY = cursor
        let box = CGRect(
            x: colX + 8 * k + (44 * k - d) / 2,
            y: savedY + (rowH - d) / 2,
            width: d, height: d)
        let path = UIBezierPath(ovalIn: box).cgPath
        if b.checked {
            theme.accent.setFill()
            c.addPath(path)
            c.fillPath()
            theme.accent.setStroke()
            c.addPath(path)
            c.setLineWidth(1.5)
            c.strokePath()
            drawCenteredLine(
                text: "✓",
                font: FontFactory.baseFont(
                    size: d * 0.55),
                color: .white, cx: box.midX,
                topY: box.minY, width: d,
                lineHeight: d)
        } else {
            c.addPath(path)
            theme.textSecondary.setStroke()
            c.setLineWidth(1.5)
            c.strokePath()
        }
        advance((rowH - h) / 2)
        flowText(attr, x: colX + 62 * k, width: textW)
        cursorYReset(to: savedY + rowH)
        advance(base.pointSize * 0.65)
    }

    func drawCallout(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let v = b.calloutVariant
        let bgCSS = theme.varsMap["--callout-\(v)-bg"]
            ?? ""
        let k = scaleK
        let innerW = colW - 28 * k
        let titleAttr = NSAttributedString(
            string: b.calloutTitle,
            attributes: [
                .font: FontFactory.boldVariant(
                    of: base),
                .foregroundColor: theme.textMain])
        let bodyAttr = Marks.withRhythm(
            Marks.attributed(
                runs: cutHighlight(b.runs),
                base: base, dark: theme.dark),
            block: b)
        let titleH = b.calloutTitle.isEmpty ? 0
            : measureText(titleAttr, width: innerW)
        let bodyH = measureText(bodyAttr,
                                width: innerW)
        let total = 12 + titleH
            + (titleH > 0 ? 4 : 0) + bodyH + 12
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: total)
        let path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusMdFace).cgPath
        PdfDrawTheme.parseColor(bgCSS).setFill()
        c.addPath(path)
        c.fillPath()
        advance(12)
        if titleH > 0 {
            flowText(titleAttr, x: colX + 14 * k,
                     width: innerW)
            advance(4)
        }
        flowText(bodyAttr, x: colX + 14 * k,
                 width: innerW)
        advance(12 + 12)
    }

    func drawCode(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let attr = Marks.withRhythm(
            NSAttributedString(
                string: b.expandedText,
                attributes: [
                    .font: base,
                    .foregroundColor: theme.textMain]),
            block: b)
        let k = scaleK
        let innerW = colW - 28 * k
        let h = measureText(attr, width: innerW)
        let total = h + 24
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        // 跨页超高代码回落分帧绘（底随段）。
        if total > PdfDrawEngine.contentBottom
            - PdfDrawEngine.margin {
            let bg = theme.codeBg
            flowText(attr, x: colX + 14 * k,
                     width: innerW) {
                rect, isFirst, isLast in
                guard let cc = self.pageCtx
                else { return }
                let r = CGRect(
                    x: self.colX,
                    y: rect.minY - (isFirst ? 12 : 0),
                    width: self.colW,
                    height: rect.height
                        + (isFirst ? 12 : 0)
                        + (isLast ? 12 : 0))
                bg.setFill()
                cc.addPath(UIBezierPath(
                    roundedRect: r,
                    cornerRadius: self.theme
                        .radiusMdFace).cgPath)
                cc.fillPath()
            }
            advance(12)
            return
        }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: total)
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
        advance(12)
        flowText(attr, x: colX + 14 * k, width: innerW)
        advance(12 + 12)
    }

    func drawDivider(_ b: BlockState) {
        advance(8)
        guard let c = pageCtx else { return }
        theme.border.setFill()
        c.fill(CGRect(x: colX, y: cursor,
                      width: colW, height: 1))
        advance(1 + 8 + 10.4)
    }

    func drawDecorativeDivider(
        _ b: BlockState) {
        let font = Marks.dynFont(size: 16)
        let text = b.text
        let tw = text.isEmpty ? 0
            : PdfDrawFlow.lineWidth(text: text,
                                    font: font)
        let h = font.lineHeight
        keepTogether(height: h)
        guard let c = pageCtx else { return }
        let midY = cursor + h / 2
        theme.border.setFill()
        if text.isEmpty {
            c.fill(CGRect(x: colX, y: midY,
                          width: colW, height: 1))
        } else {
            let gap: CGFloat = 12 * scaleK
            let textX = colX + (colW - tw) / 2
            c.fill(CGRect(
                x: colX, y: midY,
                width: max(0, textX - gap - colX),
                height: 1))
            c.fill(CGRect(
                x: textX + tw + gap, y: midY,
                width: max(0, colX + colW
                    - (textX + tw + gap)),
                height: 1))
            drawCenteredLine(
                text: text, font: font,
                color: theme.textSecondary,
                cx: colX + colW / 2, topY: cursor,
                width: tw + 2, lineHeight: h)
        }
        advance(h + 10.4)
    }

    func drawImageBlock(_ b: BlockState) {
        advance(8)
        let img = blockImage(b)
        guard let img else {
            drawImagePlaceholder()
            advance(8)
            return
        }
        let size = fitSize(img.size, maxW: colW)
        keepTogether(height: size.height)
        guard let c = pageCtx else { return }
        let rect = CGRect(x: colX, y: cursor,
                          width: size.width,
                          height: size.height)
        c.saveGState()
        c.addPath(UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusCard).cgPath)
        c.clip()
        img.draw(in: rect)
        c.restoreGState()
        advance(size.height + 8)
    }

    func drawImgTextCard(_ b: BlockState) {
        advance(8)
        let img = blockImage(b)
        let caption = b.text
        let capFont = Marks.dynFont(
            size: 14, style: .subheadline)
        let capText = caption.isEmpty
            ? Lang.t("export.itc_empty") : caption
        let capAttr = NSAttributedString(
            string: capText,
            attributes: [
                .font: capFont,
                .foregroundColor: caption.isEmpty
                    ? theme.textSecondary
                    : theme.textMain])
        let k = scaleK
        let innerW = colW - 2
        let capW = innerW - 28 * k
        let capH = measureText(capAttr, width: capW)
        let imgH = img.map {
            innerW * $0.size.height
                / max(1, $0.size.width)
        } ?? 160
        let total = imgH + 12 + capH + 12 + 2
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: total)
        let path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusCard).cgPath
        theme.glassContentBg.setFill()
        c.addPath(path)
        c.fillPath()
        c.saveGState()
        c.addPath(path)
        c.clip()
        if let img {
            img.draw(in: CGRect(
                x: colX + 1, y: cursor + 1,
                width: innerW, height: imgH))
        } else {
            theme.codeBg.setFill()
            c.fill(CGRect(x: colX + 1, y: cursor + 1,
                          width: innerW, height: imgH))
        }
        c.restoreGState()
        theme.glassContentBorder.setStroke()
        c.addPath(path)
        c.setLineWidth(1)
        c.strokePath()
        advance(1 + imgH + 12)
        flowText(capAttr, x: colX + 1 + 14 * k,
                 width: capW)
        advance(12 + 1 + 8)
    }

    func drawImageTextRow(_ b: BlockState) {
        advance(8)
        let img = blockImage(b)
        let capFont = Marks.dynFont(
            size: 14, style: .subheadline)
        let caption = b.text
        let capAttr = NSAttributedString(
            string: caption.isEmpty
                ? Lang.t("export.itc_empty") : caption,
            attributes: [
                .font: capFont,
                .foregroundColor: caption.isEmpty
                    ? theme.textSecondary
                    : theme.textMain])
        let k = scaleK
        let imgW = (colW - 2) / 2
        let textW = colW - 2 - imgW - 28 * k
        let capH = measureText(capAttr, width: textW)
        let total = max(181, capH + 24) + 2
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: total)
        let path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusCard).cgPath
        theme.glassContentBg.setFill()
        c.addPath(path)
        c.fillPath()
        c.saveGState()
        c.addPath(path)
        c.clip()
        if let img {
            drawCoverInCard(img, in: CGRect(
                x: colX + 1, y: cursor + 1,
                width: imgW, height: total - 2))
        }
        c.restoreGState()
        theme.glassContentBorder.setStroke()
        c.addPath(path)
        c.setLineWidth(1)
        c.strokePath()
        let savedY = cursor
        advance(1 + 12)
        // 文列绘制后须把光标推过整卡高（flowText
        // 只推进文高）——先记卡底再复位推进。
        flowText(capAttr, x: colX + 1 + imgW + 14 * k,
                 width: textW)
        cursorYReset(to: savedY + total)
        advance(8)
    }

    func cursorYReset(to y: CGFloat) {
        // flowText 可能已翻页（卡高 ≤ 页高时不
        // 会——keepTogether 已保证整卡落一页）。
        if y > cursor { advance(y - cursor) }
    }

    /// 卡内 cover 绘图（调用方已 clip 卡形）。
    func drawCoverInCard(_ img: UIImage,
                                 in rect: CGRect) {
        let iw = img.size.width, ih = img.size.height
        guard iw > 0, ih > 0 else { return }
        let scale = max(rect.width / iw,
                        rect.height / ih)
        let w = iw * scale, h = ih * scale
        img.draw(in: CGRect(x: rect.midX - w / 2,
                            y: rect.midY - h / 2,
                            width: w, height: h))
    }

    func drawImagePlaceholder() {
        let h: CGFloat = 120
        keepTogether(height: h)
        drawPlaceholder(
            in: CGRect(x: colX, y: cursor,
                       width: colW, height: h),
            text: Lang.t("export.img_failed"),
            radius: theme.radiusCard)
        advance(h)
    }

    /// 块图解析（文件条目优先、URL 次之：
    /// data: 直解、http(s) 经预取池，未命中
    /// 回 nil 走占位——矩阵 #11 同路）。
    func blockImage(_ b: BlockState)
        -> UIImage? {
        if let e = ctx.file(for: b) {
            return PdfDrawEngine.image(for: e)
        }
        return urlImage(b.imageURL)
    }

    func fitSize(_ natural: CGSize,
                         maxW: CGFloat) -> CGSize {
        guard natural.width > 0, natural.height > 0
        else { return CGSize(width: maxW, height: 160) }
        if natural.width <= maxW { return natural }
        return CGSize(
            width: maxW,
            height: natural.height * maxW
                / natural.width)
    }

    // ── 阶段二共用取数（theme/vars/Marks 单源）──
    /// 卡半径 32（--radius-32 vars 单点，
    /// theme 未设字段、经 varsMap 解析）。
    var radiusCardL: CGFloat {
        theme.varsMap["--radius-32"]
            .flatMap(PdfDrawTheme.parsePt)
            ?? Radius.cardL
    }
    /// 画廊间隙（--media-gap cqw 折 pt）。
    var mediaGap: CGFloat {
        theme.varsMap["--media-gap"]
            .flatMap(PdfDrawTheme.parseVW)
            ?? MediaGeom.gap * scaleK
    }
    /// 高亮底（--fill-highlight vars 单点）。
    var highlightBg: UIColor {
        theme.varsMap["--fill-highlight"]
            .map(PdfDrawTheme.parseColor)
            ?? T.mdFaceHighlightUI
    }
    /// --font-small（12 caption1，vars 同源）。
    var smallFont: UIFont {
        Marks.dynFont(size: 12, style: .caption1)
    }
    /// --font-quote（14 subheadline，vars 同源）。
    var quoteFont: UIFont {
        Marks.dynFont(size: 14, style: .subheadline)
    }

    func attr(_ s: String, _ font: UIFont,
                      _ color: UIColor,
                      lineMultiple: CGFloat? = nil)
        -> NSAttributedString {
        var at: [NSAttributedString.Key: Any] = [
            .font: font, .foregroundColor: color]
        if let m = lineMultiple {
            let ps = NSMutableParagraphStyle()
            ps.lineHeightMultiple = m
            at[.paragraphStyle] = ps
        }
        return NSAttributedString(
            string: s, attributes: at)
    }

    /// 玻璃卡面（底 + 1px 边，快照卡类同面）。
    func fillCard(_ rect: CGRect,
                          radius: CGFloat) {
        guard let c = pageCtx else { return }
        let p = UIBezierPath(
            roundedRect: rect,
            cornerRadius: radius).cgPath
        theme.glassContentBg.setFill()
        c.addPath(p); c.fillPath()
        theme.glassContentBorder.setStroke()
        c.addPath(p); c.setLineWidth(1)
        c.strokePath()
    }

    /// 虚线占位面（.media-placeholder 同面：
    /// 虚线边 + 半径 + 居中文案）。
    func drawPlaceholder(
        in rect: CGRect, text: String,
        radius: CGFloat) {
        guard let c = pageCtx else { return }
        let p = UIBezierPath(
            roundedRect: rect,
            cornerRadius: radius).cgPath
        theme.border.setStroke()
        c.addPath(p)
        c.setLineDash(phase: 0, lengths: [6, 4])
        c.setLineWidth(1); c.strokePath()
        c.setLineDash(phase: 0, lengths: [])
        drawCenteredLine(
            text: text, font: quoteFont,
            color: theme.textSecondary,
            cx: rect.midX, topY: rect.midY - 10,
            width: max(10, rect.width - 32 * scaleK),
            lineHeight: 20)
    }

    /// 单行左绘（超宽 CTLine 截尾省略，与快照
    /// ellipsis 单行同向）；返回实际绘宽。
    @discardableResult
    func drawLine(
        _ text: String, font: UIFont,
        color: UIColor, x: CGFloat, topY: CGFloat,
        width: CGFloat,
        lineHeight: CGFloat) -> CGFloat {
        guard let c = pageCtx, !text.isEmpty,
              width > 0 else { return 0 }
        var line = CTLineCreateWithAttributedString(
            attr(text, font, color)
                as CFAttributedString)
        let fullW = CGFloat(
            CTLineGetTypographicBounds(
                line, nil, nil, nil))
        if fullW > width {
            let ell = CTLineCreateWithAttributedString(
                attr("…", font, color)
                    as CFAttributedString)
            if let t = CTLineCreateTruncatedLine(
                line, Double(width), .end, ell) {
                line = t
            }
        }
        var asc: CGFloat = 0, desc: CGFloat = 0
        let w = CGFloat(CTLineGetTypographicBounds(
            line, &asc, &desc, nil))
        let baseline = topY + (lineHeight
            - (asc + desc)) / 2 + asc
        c.saveGState()
        c.clip(to: CGRect(x: x, y: topY,
                          width: width,
                          height: lineHeight))
        c.translateBy(x: x, y: baseline)
        c.scaleBy(x: 1, y: -1)
        CTLineDraw(line, c)
        c.restoreGState()
        return min(w, width)
    }

    /// URL 图解析：白名单与快照 safeImage 同
    /// 点；data: 直解、http(s) 经线 B 预取池
    /// prefetchedImage（未命中回 nil 走占位）。
    func urlImage(_ raw: String?)
        -> UIImage? {
        guard let raw else { return nil }
        let safe = safeImageUrl(url: raw)
        guard !safe.isEmpty else { return nil }
        if safe.lowercased().hasPrefix("data:") {
            return PdfDrawEngine.decodeImage(
                dataURL: safe)
        }
        return prefetchedImage(url: safe)
    }

    /// == 高亮切 mark（缺口 5）：与快照
    /// ExportInlines.markedText 同口径——逐
    /// run、先公式切分、文本段经 splitHigh-
    /// light 切除 == 定界、高亮段打 highlight
    /// 键由 Marks.attributed 出底色（不加粗，
    /// 2026-12-08 裁定与编辑/预览面同口径）；
    /// highlight 键 / mathTex run 不切（快照
    /// 同）；未闭合 == 原样保留。切后串无配
    /// 对 ==，withRhythm 的编辑面字面底色
    /// （applyHighlightTint）不再触发。
    func cutHighlight(
        _ runs: [[String: Any]]
    ) -> [[String: Any]] {
        var out: [[String: Any]] = []
        for r in runs {
            let text = r["text"] as? String ?? ""
            if text.isEmpty
                || r["highlight"] as? Bool == true
                || r["mathTex"] != nil {
                out.append(r); continue
            }
            for seg in ExportMathSplit.split(text) {
                switch seg {
                case .math(let tex, let display):
                    var m = r
                    m["text"] = display
                        ? "$$\(tex)$$" : "$\(tex)$"
                    out.append(m)
                case .text(let t):
                    for (hi, s) in ExportInlines
                        .highlightSegments(t)
                    where !s.isEmpty {
                        var m = r; m["text"] = s
                        if hi {
                            m["highlight"] = true
                        }
                        out.append(m)
                    }
                }
            }
        }
        return out
    }

}
