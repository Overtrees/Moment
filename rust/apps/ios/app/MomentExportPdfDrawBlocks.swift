// ── 导出 PDF 自绘·逐块绘制（PdfDrawFlow 扩
// 展，plan_pdf_selfdraw_20261204 阶段一）：
// 块分发与各块型绘制。阶段一覆盖切片 + 文本
// 族块（标题/段落/引用/待办/提示/代码/分隔/
// 图文卡/混排行/图片）；未覆盖块走文本降级
// 保内容（fallback 计数入 Diag），全覆盖归
// 阶段二矩阵。几何口径 = 导出快照 CSS 逐项
// 映射（设计报告 §四）。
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
        default:
            // 阶段一未覆盖块（gallery/link/music/
            // attachment/video/embed/list…）：文
            // 本降级保内容不丢、Diag fallback 记
            // 账；全覆盖归阶段二矩阵。
            fallbackCount += 1
            let plain = b.text.isEmpty
                ? ExportInlines.plain(runs: b.runs)
                : b.text
            if !plain.isEmpty {
                let base = Marks.baseFont(for: b)
                let attr = Marks.withRhythm(
                    NSAttributedString(
                        string: plain,
                        attributes: [
                            .font: base,
                            .foregroundColor:
                                theme.textMain]),
                    block: b)
                flowText(attr, x: colX, width: colW)
                advance(base.pointSize * 0.65)
            }
        }
    }

    private func drawHeading(_ b: BlockState) {
        let base = Marks.baseFont(for: b)
        if !firstBlock {
            advance(base.pointSize * 1.25)
        }
        let attr = Marks.withRhythm(
            Marks.attributed(runs: b.runs, base: base),
            block: b)
        flowText(attr, x: colX, width: colW)
        advance(base.pointSize * 0.4)
    }

    private func drawParagraph(_ b: BlockState) {
        // 独占块级公式：快照走 SVG 面——自绘阶
        // 段一以 mono 原码面保内容（公式策略归
        // 阶段二未决项，设计报告 §五）。
        if let tex = ExportMathSplit.displayTex(
            of: b.text) {
            let base = Marks.baseFont(for: b)
            let attr = NSAttributedString(
                string: tex,
                attributes: [
                    .font: FontFactory.derivedMono(
                        pointSize: base.pointSize,
                        weight: .regular),
                    .foregroundColor: theme.textMain])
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
    /// Split 同语义的自绘形态）：公式段阶段一
    /// 以 mono 原码绘制（不渲 SVG）、余段走
    /// Marks.attributed；== 高亮由 withRhythm
    /// 的 applyHighlightTint 统一处理（字面保
    /// 留与编辑面同口径——注：快照侧 == 被切
    /// 除成 mark，自绘侧字面保留，文本普查须
    /// 双侧同口径处理，设计报告 §五登记）。
    private func attributedWithMathSplit(
        _ b: BlockState, base: UIFont
    ) -> NSAttributedString {
        let plain = ExportInlines.plain(runs: b.runs)
        guard plain.contains("$") else {
            return Marks.attributed(runs: b.runs,
                                    base: base)
        }
        let out = NSMutableAttributedString()
        for seg in ExportMathSplit.split(plain) {
            switch seg {
            case .text(let t):
                out.append(NSAttributedString(
                    string: t,
                    attributes: [
                        .font: base,
                        .foregroundColor:
                            theme.textMain]))
            case .math(let tex, _):
                out.append(NSAttributedString(
                    string: tex,
                    attributes: [
                        .font: FontFactory.derivedMono(
                            pointSize: base.pointSize
                                * 0.85,
                            weight: .regular),
                        .foregroundColor:
                            theme.textMain]))
            }
        }
        return out
    }

    private func drawQuote(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let raw = b.runs.isEmpty
            ? NSAttributedString(
                string: b.text,
                attributes: [
                    .font: base,
                    .foregroundColor: theme.textMuted])
            : Marks.attributed(
                runs: b.runs, base: base,
                baseColor: theme.textMuted)
        let attr = Marks.withRhythm(raw, block: b)
        let k = scaleK
        let textW = colW - 28 * k
        let h = measureText(attr, width: textW)
        keepTogether(height: h + 20)
        advance(10)
        let barColor = theme.quoteBar
        let bx = colX
        flowText(attr, x: colX + 14 * k, width: textW) {
            rect, isFirst, isLast in
            guard let c = self.pageCtx else { return }
            let top = rect.minY - (isFirst ? 10 : 0)
            let bottom = rect.maxY
                + (isLast ? 10 : 0)
            let bar = UIBezierPath(
                roundedRect: CGRect(
                    x: bx, y: top, width: 3 * k,
                    height: bottom - top),
                cornerRadius: 1.5).cgPath
            barColor.setFill()
            c.addPath(bar)
            c.fillPath()
        }
        advance(10 + 12)
    }

    private func drawTodo(_ b: BlockState) {
        let base = Marks.baseFont(for: b)
        let raw: NSAttributedString
        if !b.runs.isEmpty {
            raw = Marks.attributed(runs: b.runs,
                                   base: base)
        } else {
            raw = NSAttributedString(
                string: b.text,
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

    private func drawCallout(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let v = b.calloutVariant
        let bgCSS = theme.varsMap["--callout-\(v)-bg"]
            ?? ""
        let iconCSS = theme.varsMap[
            "--callout-\(v)-icon"] ?? ""
        let k = scaleK
        let innerW = colW - 28 * k
        let titleAttr = NSAttributedString(
            string: b.calloutTitle,
            attributes: [
                .font: FontFactory.boldVariant(
                    of: base),
                .foregroundColor: PdfDrawTheme
                    .parseColor(iconCSS)])
        let bodyAttr = Marks.withRhythm(
            Marks.attributed(runs: b.runs, base: base),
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
            cornerRadius: theme.radiusBlock).cgPath
        PdfDrawTheme.parseColor(bgCSS).setFill()
        c.addPath(path)
        c.fillPath()
        theme.border.setStroke()
        c.addPath(path)
        c.setLineWidth(1)
        c.strokePath()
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

    private func drawCode(_ b: BlockState) {
        if !firstBlock { advance(12) }
        let base = Marks.baseFont(for: b)
        let attr = Marks.withRhythm(
            NSAttributedString(
                string: b.text,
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
                        .radiusBlock).cgPath)
                cc.fillPath()
            }
            advance(12)
            return
        }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: total)
        let path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusBlock).cgPath
        theme.codeBg.setFill()
        c.addPath(path)
        c.fillPath()
        theme.border.setStroke()
        c.addPath(path)
        c.setLineWidth(1)
        c.strokePath()
        advance(12)
        flowText(attr, x: colX + 14 * k, width: innerW)
        advance(12 + 12)
    }

    private func drawDivider(_ b: BlockState) {
        advance(8)
        guard let c = pageCtx else { return }
        theme.border.setFill()
        c.fill(CGRect(x: colX, y: cursor,
                      width: colW, height: 1))
        advance(1 + 8 + 10.4)
    }

    private func drawDecorativeDivider(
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

    private func drawImageBlock(_ b: BlockState) {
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

    private func drawImgTextCard(_ b: BlockState) {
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

    private func drawImageTextRow(_ b: BlockState) {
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

    private func cursorYReset(to y: CGFloat) {
        // flowText 可能已翻页（卡高 ≤ 页高时不
        // 会——keepTogether 已保证整卡落一页）。
        if y > cursor { advance(y - cursor) }
    }

    /// 卡内 cover 绘图（调用方已 clip 卡形）。
    private func drawCoverInCard(_ img: UIImage,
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

    private func drawImagePlaceholder() {
        let h: CGFloat = 120
        keepTogether(height: h)
        guard let c = pageCtx else { return }
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: h)
        let path = UIBezierPath(
            roundedRect: rect,
            cornerRadius: theme.radiusCard).cgPath
        theme.border.setStroke()
        c.addPath(path)
        c.setLineDash(phase: 0, lengths: [6, 4])
        c.setLineWidth(1)
        c.strokePath()
        c.setLineDash(phase: 0, lengths: [])
        drawCenteredLine(
            text: Lang.t("export.img_failed"),
            font: Marks.dynFont(size: 14,
                                style: .subheadline),
            color: theme.textSecondary,
            cx: rect.midX, topY: rect.midY - 10,
            width: colW - 32 * scaleK,
            lineHeight: 20)
        advance(h)
    }

    /// 块图解析（文件条目优先、URL data: 次之；
    /// http(s) 远图阶段一不取——占位面）。
    private func blockImage(_ b: BlockState)
        -> UIImage? {
        if let e = ctx.file(for: b) {
            return PdfDrawEngine.image(for: e)
        }
        if let u = b.imageURL,
           u.hasPrefix("data:") {
            return PdfDrawEngine.decodeImage(
                dataURL: u)
        }
        return nil
    }

    private func fitSize(_ natural: CGSize,
                         maxW: CGFloat) -> CGSize {
        guard natural.width > 0, natural.height > 0
        else { return CGSize(width: maxW, height: 160) }
        if natural.width <= maxW { return natural }
        return CGSize(
            width: maxW,
            height: natural.height * maxW
                / natural.width)
    }
}
