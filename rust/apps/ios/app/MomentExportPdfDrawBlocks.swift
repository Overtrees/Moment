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
        // 含原子段不入独占公式判（F1 同门）：
        // text 含占位格，整段公式面会吞原子。
        if !b.hasAtomRun,
           let tex = ExportMathSplit.displayTex(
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
        // MD 源段落走解析树绘制（线 AE2：回落面
        // 旧形只绘源文本 runs，表格/标注/列表等
        // MD 块出字面源符号，与打印主路/编辑页
        // 分叉；判据与 HTML 臂 ExportMdTree 同门）。
        if ExportMdTree.isMdSource(b) {
            drawMdTree(b)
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

    /// 段落 runs 逐 run 重建（F1 根治）：旧形
    /// 含 $ 即整段 plain 展开重建——原子面压
    /// 成纯文本、runs 标记全丢、字面标记恒原
    /// 始骨架。现逐 run：原子/mathTex run 直
    /// 走 Marks.attributed 保面，文本 run 内
    /// $…$ 切公式（栅格占位+TeX 衬底、失败
    /// mono 原码），余段经 cutHighlight 剥字
    /// 面标记定界涂装后 attributed（原 runs
    /// 标记随 run 保）。
    func attributedWithMathSplit(
        _ b: BlockState, base: UIFont
    ) -> NSAttributedString {
        attributedWithMathSplit(runs: b.runs, base: base)
    }

    /// runs 版（MD 树绘制同路消费：解析树段经
    /// MdRender.runs 派生 runs 后同走公式切分）。
    func attributedWithMathSplit(
        runs: [[String: Any]], base: UIFont
    ) -> NSAttributedString {
        let out = NSMutableAttributedString()
        for r in runs {
            if r["_atom"] != nil || r["mathTex"] != nil
                || r["code"] as? Bool == true {
                out.append(Marks.attributed(
                    runs: [r], base: base,
                    dark: theme.dark))
                continue
            }
            let text = r["text"] as? String ?? ""
            for seg in ExportMathSplit.split(text) {
                switch seg {
                case .text(let t):
                    var m = r; m["text"] = t
                    out.append(Marks.attributed(
                        runs: cutHighlight([m]),
                        base: base, dark: theme.dark))
                case .math(let tex, _):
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
        }
        return out.length > 0 ? out
            : Marks.attributed(
                runs: cutHighlight(runs),
                base: base, dark: theme.dark)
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
        let chipD = T.mdFaceCalloutChip * k
        let titleW = innerW - chipD - 8 * k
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
            : measureText(titleAttr, width: titleW)
        let headerH = max(chipD, titleH)
        let bodyH = measureText(bodyAttr,
                                width: innerW)
        let total = 12 + headerH
            + (bodyH > 0 ? 4 : 0) + bodyH + 12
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
        // 头行：chip 与标题垂直居中同轴（单行
        // 正文为空时头行独存、图标恒在位）。
        drawCalloutChip(variant: v, rect: CGRect(
            x: colX + 14 * k,
            y: cursor + (headerH - chipD) / 2,
            width: chipD, height: chipD))
        if titleH > 0 {
            let y0 = cursor
            advance((headerH - titleH) / 2)
            flowText(titleAttr,
                     x: colX + 14 * k + chipD + 8 * k,
                     width: titleW)
            cursorY = y0 + headerH
        } else {
            advance(headerH)
        }
        if bodyH > 0 {
            advance(4)
            flowText(bodyAttr, x: colX + 14 * k,
                     width: innerW)
        }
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
        // 语言尾标行（I2 chip 面）：右对齐小字行
        // 入框高账，跨页分帧同先绘。
        let langAttr: NSAttributedString? =
            b.codeLang.map { lang in
                let ps = NSMutableParagraphStyle()
                ps.alignment = .right
                return NSAttributedString(
                    string: lang,
                    attributes: [
                        .font: FontFactory.baseFont(
                            size: 11 * k),
                        .foregroundColor:
                            theme.textSecondary,
                        .paragraphStyle: ps])
            }
        let langH = langAttr.map {
            measureText($0, width: innerW)
        } ?? 0
        let h = measureText(attr, width: innerW)
        let total = h + langH + 24
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        // 跨页超高代码回落分帧绘（底随段）。
        if total > themeContentBottom
            - theme.margin {
            let bg = theme.codeBg
            if let langAttr {
                flowText(langAttr, x: colX + 14 * k,
                         width: innerW)
            }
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
        if let langAttr {
            flowText(langAttr, x: colX + 14 * k,
                     width: innerW)
        }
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
    /// theme 未设字段、经 varsMap 解析；
    /// vars 已改 cqw 比例制、经 parseVW
    /// 折 pt，px 旧形兼容回落）。
    var radiusCardL: CGFloat {
        theme.varsMap["--radius-32"]
            .flatMap { PdfDrawTheme.parseVW($0)
                ?? PdfDrawTheme.parsePt($0) }
            ?? Radius.cardL * scaleK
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

    /// PDF runs 预处理单点（各文本臂共用）：
    /// ①字面行内标记剥定界落 runs 标记（F1：
    /// **/* /~~/` 经 inlineMarkSpans 单点文法
    /// 递归剥、内文涂装，旧形 PDF 恒显原始骨
    /// 架；code run/代码跨度内文是字面量不剥
    /// 不递归，原子 run 直通保面）；②== 高亮
    /// 切 mark（缺口 5，快照 markedText 同口
    /// 径：公式切分后文本段经 splitHighlight
    /// 切除 == 定界、高亮段打 highlight 键由
    /// Marks.attributed 出底色不加粗）；字段与
    /// 字面双读取或（I1），mathTex run 不切 ==，
    /// 未闭合
    /// == 原样保留。切后串无配对 ==，with-
    /// Rhythm 字面底色不再触发。
    func cutHighlight(
        _ runs: [[String: Any]]
    ) -> [[String: Any]] {
        var out: [[String: Any]] = []
        for r in runs {
            let text = r["text"] as? String ?? ""
            if text.isEmpty || r["_atom"] != nil
                || r["mathTex"] != nil {
                out.append(r); continue
            }
            if r["code"] as? Bool == true {
                out.append(r); continue // 代码字面量：$ / == 皆不切
            }
            let stripped = stripLiteralMarks(text, run: r)
            for sr in stripped {
                // 双读取或（I1）：highlight 字段段内
                // 残留字面 == 同样切除定界、不泄漏。
                let fieldHi = sr["highlight"] as? Bool == true
                let st = sr["text"] as? String ?? ""
                for seg in ExportMathSplit.split(st) {
                    switch seg {
                    case .math(let tex, let display):
                        var m = sr
                        m["text"] = display
                            ? "$$\(tex)$$" : "$\(tex)$"
                        out.append(m)
                    case .text(let t):
                        for (segHi, seg2) in ExportInlines
                            .highlightSegments(t)
                        where !seg2.isEmpty {
                            var m = sr; m["text"] = seg2
                            if segHi || fieldHi {
                                m["highlight"] = true
                            }
                            out.append(m)
                        }
                    }
                }
            }
        }
        return out
    }

    /// 字面标记剥定界（递归内文）：跨度文法
    /// core 单源 EditorModel.inlineMarkSpans
    /// （线 I3），只剥顶层 bold/italic/
    /// boldItalic/strikethrough/code/link/
    /// escape（== 归高亮切分、$ 归公式切分、
    /// 脚注/图片保字面）；散标记不成对原样
    /// 保留，含占位字跨度不剥。
    func stripLiteralMarks(
        _ text: String, run: [String: Any]
    ) -> [[String: Any]] {
        let spans = EditorModel.inlineMarkSpans(text)
            .filter {
                $0.depth == 0
                    && (["bold", "italic", "boldItalic",
                         "strikethrough", "code",
                         "escape"].contains($0.kind)
                        || ($0.kind == "link"
                            && $0.href != nil))
            }
        guard !spans.isEmpty else {
            var r = run; r["text"] = text; return [r]
        }
        let ns = text as NSString
        var out: [[String: Any]] = []
        var cur = 0
        for sp in spans {
            if sp.full.location > cur {
                var r = run
                r["text"] = ns.substring(with: NSRange(
                    location: cur,
                    length: sp.full.location - cur))
                out.append(r)
            }
            var inner = run
            if sp.kind == "boldItalic" {
                inner["bold"] = true
                inner["italic"] = true
            } else if sp.kind == "link" {
                inner["_link"] = sp.href
                inner["underline"] = true
            } else if sp.kind != "escape" {
                inner[sp.kind] = true
            }
            let innerText = ns.substring(with: sp.inner)
            if sp.kind == "code" || sp.kind == "escape" {
                inner["text"] = innerText
                out.append(inner)
            } else {
                out += stripLiteralMarks(
                    innerText, run: inner)
            }
            cur = sp.full.location + sp.full.length
        }
        if cur < ns.length {
            var r = run
            r["text"] = ns.substring(from: cur)
            out.append(r)
        }
        return out.filter {
            !($0["text"] as? String ?? "").isEmpty
        }
    }

}

extension PdfDrawFlow {
    /// 来源胶囊自绘（封面/尾胶囊共用）：恒白字
    /// 黑 .55 底+白描边，宽随文本、超 maxW 单行
    /// 截断，定高内距认几何形态档。
    func drawSourcePill(label: String, x: CGFloat,
                        y: CGFloat, maxW: CGFloat,
                        height: CGFloat, pad: CGFloat) {
        guard let c = pageCtx else { return }
        let lw = PdfDrawFlow.lineWidth(text: label, font: smallFont)
        let pill = CGRect(x: x, y: y,
            width: min(lw + pad * 2, maxW), height: height)
        UIColor.black.withAlphaComponent(0.55).setFill()
        c.addPath(UIBezierPath(roundedRect: pill,
            cornerRadius: height / 2).cgPath)
        c.fillPath()
        UIColor.white.withAlphaComponent(0.18).setStroke()
        c.addPath(UIBezierPath(roundedRect:
            pill.insetBy(dx: 0.25, dy: 0.25),
            cornerRadius: height / 2).cgPath)
        c.setLineWidth(0.5)
        c.strokePath()
        drawLine(label, font: smallFont, color: .white,
            x: pill.minX + pad,
            topY: pill.minY
                + (height - 14 * scaleK) / 2,
            width: pill.width - pad * 2,
            lineHeight: 14 * scaleK)
    }
}
