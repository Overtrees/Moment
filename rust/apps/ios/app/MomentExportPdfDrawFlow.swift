// PDF 自绘分册（SZ216 体量拆分，2026-12-07）：
// 机制与口径见 MomentExportPdfDraw.swift 文件头。
import Foundation
import UIKit
import CoreText
import CoreGraphics

// ── 文本流与逐块绘制（PdfDrawFlow 扩展）──
extension PdfDrawFlow {

    /// 居中单行（胶囊内文）：CTLine 单行绘制、
    /// 超宽时以帧裁切（快照胶囊 overflow hidden
    /// 同向；单行帧高 = 给定行高、内容截断于帧）。
    func drawCenteredLine(text: String, font: UIFont,
                          color: UIColor, cx: CGFloat,
                          topY: CGFloat, width: CGFloat,
                          lineHeight: CGFloat) {
        guard let c = gtx, !text.isEmpty else { return }
        let attr = NSAttributedString(
            string: text,
            attributes: [.font: font,
                         .foregroundColor: color])
        let line = CTLineCreateWithAttributedString(
            attr as CFAttributedString)
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        let w = CGFloat(CTLineGetTypographicBounds(
            line, &ascent, &descent, nil))
        let drawW = min(w, width)
        let x = cx - drawW / 2
        let baseline = topY + (lineHeight
            - (ascent + descent)) / 2 + ascent
        c.saveGState()
        c.clip(to: CGRect(x: cx - width / 2, y: topY,
                          width: width,
                          height: lineHeight))
        c.translateBy(x: x, y: baseline)
        c.scaleBy(x: 1, y: -1)
        CTLineDraw(line, c)
        c.restoreGState()
    }

    /// 测高（整串在给定宽下所需高，帧建议单读）。
    func measureText(_ attr: NSAttributedString,
                     width: CGFloat) -> CGFloat {
        let attr = pdfAtomified(attr, width: width)
        let setter = CTFramesetterCreateWithAttributedString(
            attr as CFAttributedString)
        let size = CTFramesetterSuggestFrameSizeWithConstraints(
            setter, CFRangeMake(0, 0), nil,
            CGSize(width: width,
                   height: CGFloat.greatestFiniteMagnitude),
            nil)
        return ceil(size.height)
    }

    /// 流式文本：自 cursorY 起逐帧分页绘制；每
    /// 段（页内一帧）绘制前先经 decorate 回调画
    /// 段底（背景条/卡底等，rect 为段内容矩形、
    /// 附首/尾标），再画 run 底色矩形、后画文。
    /// 返回是否至少画出一段。
    @discardableResult
    func flowText(
        _ attr: NSAttributedString, x: CGFloat,
        width: CGFloat,
        decorate: ((_ rect: CGRect, _ isFirst: Bool,
                      _ isLast: Bool) -> Void)? = nil
    ) -> Bool {
        guard attr.length > 0 else { return false }
        let attr = pdfAtomified(attr, width: width)
        let setter = CTFramesetterCreateWithAttributedString(
            attr as CFAttributedString)
        var start = 0
        var isFirst = true
        var drew = false
        while start < attr.length {
            var avail = PdfDrawEngine.contentBottom
                - cursorY
            if avail <= 0 {
                newPage()
                avail = PdfDrawEngine.contentBottom
                    - cursorY
            }
            var fit = CFRangeMake(0, 0)
            let size = CTFramesetterSuggestFrameSizeWithConstraints(
                setter, CFRangeMake(start, 0), nil,
                CGSize(width: width, height: avail),
                &fit)
            if fit.length == 0 {
                // 首行高于整页余量：页首强制落帧
                // （防死循环）；非页首先翻页。
                if cursorY > contentTopY {
                    newPage()
                    continue
                }
                let full = CTFramesetterSuggestFrameSizeWithConstraints(
                    setter, CFRangeMake(start, 0), nil,
                    CGSize(width: width,
                           height: CGFloat
                               .greatestFiniteMagnitude),
                    &fit)
                guard fit.length > 0 else { break }
                let rect = CGRect(x: x, y: cursorY,
                                  width: width,
                                  height: full.height)
                drawSegment(setter: setter,
                            range: CFRangeMake(
                                start, fit.length),
                            rect: rect)
                cursorY += full.height
                start += fit.length
                drew = true
                isFirst = false
                continue
            }
            let isLast = start + fit.length
                >= attr.length
            let rect = CGRect(x: x, y: cursorY,
                              width: width,
                              height: size.height)
            decorate?(rect, isFirst, isLast)
            drawSegment(setter: setter,
                        range: CFRangeMake(
                            start, fit.length),
                        rect: rect)
            cursorY += size.height
            start += fit.length
            drew = true
            isFirst = false
        }
        return drew
    }

    var contentTopY: CGFloat {
        PdfDrawEngine.margin
    }

    /// 一帧绘制（翻转配方单点：帧 path 置原点、
    /// CTM 平移至帧左下 + y 翻转；run 底色/删
    /// 除线先行、字形后行）。
    func drawSegment(setter: CTFramesetter,
                             range: CFRange,
                             rect: CGRect) {
        guard let c = gtx else { return }
        let path = CGPath(
            rect: CGRect(x: 0, y: 0,
                         width: rect.width,
                         height: rect.height),
            transform: nil)
        let frame = CTFramesetterCreateFrame(
            setter, range, path, nil)
        c.saveGState()
        c.translateBy(x: rect.minX,
                      y: rect.minY + rect.height)
        c.scaleBy(x: 1, y: -1)
        drawRunDecorations(frame: frame, in: c,
                           segment: rect)
        CTFrameDraw(frame, c)
        c.restoreGState()
    }

    /// run 级装饰（帧坐标系）：底色矩形（高亮/
    /// 行内代码/删除线底，Marks 已以 .back-
    /// groundColor 归因）圆角 3 先行；删除线
    /// CoreText 不渲、手工补线（编辑面 TextKit
    /// 口径的近似，登记于设计报告）。阶段二同
    /// 遍两件：.link run 登记链接注释（§三.3
    /// ——帧矩形换算页坐标后 registerLink，
    /// 跨行链接逐 run 分段登记）；公式 run
    /// （mathInlineString 占位）绘栅格图 +
    /// TeX 不可见衬底（§三.1）。
    func drawRunDecorations(frame: CTFrame,
                                    in c: CGContext,
                                    segment: CGRect) {
        let lines = CTFrameGetLines(frame) as! [CTLine]
        var origins = [CGPoint](
            repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(
            frame, CFRangeMake(0, 0), &origins)
        for (li, line) in lines.enumerated() {
            var la: CGFloat = 0, ld: CGFloat = 0
            _ = CTLineGetTypographicBounds(
                line, &la, &ld, nil)
            let o = origins[li]
            let runs = CTLineGetGlyphRuns(line)
                as! [CTRun]
            for run in runs {
                var ra: CGFloat = 0, rd: CGFloat = 0
                let w = CTRunGetTypographicBounds(
                    run, CFRangeMake(0, 0),
                    &ra, &rd, nil)
                guard let ptr = CTRunGetPositionsPtr(
                    run) else { continue }
                let rx = o.x + ptr.pointee.x
                let attrs = CTRunGetAttributes(run)
                    as NSDictionary
                if let bg = attrs[
                    NSAttributedString.Key
                        .backgroundColor.rawValue]
                    as? UIColor {
                    let r = CGRect(
                        x: rx - 1, y: o.y - ld - 1,
                        width: w + 2,
                        height: ra + rd + 2)
                    bg.setFill()
                    c.addPath(UIBezierPath(
                        roundedRect: r,
                        cornerRadius: 3).cgPath)
                    c.fillPath()
                }
                let strike = attrs[
                    NSAttributedString.Key
                        .strikethroughStyle.rawValue]
                    as? Int ?? 0
                if strike != 0 {
                    let fg = attrs[
                        NSAttributedString.Key
                            .foregroundColor.rawValue]
                        as? UIColor ?? theme.textMain
                    fg.setStroke()
                    c.setLineWidth(max(0.8, ra / 16))
                    let ly = o.y + ra * 0.32
                    c.beginPath()
                    c.move(to: CGPoint(x: rx, y: ly))
                    c.addLine(to: CGPoint(
                        x: rx + w, y: ly))
                    c.strokePath()
                }
                // 公式 run：栅格图按基线落位（图
                // 底 = 基线下 descent，run delegate
                // 度量同源）+ TeX 衬底。帧 CTM 已
                // y 翻转，图须局部反翻才正立。
                if let box = attrs[
                    PdfDrawFlow.mathRunKey.rawValue]
                    as? PdfMathRunBox {
                    let r = box.render
                    let imgRect = CGRect(
                        x: rx, y: o.y - r.descent,
                        width: w,
                        height: r.size.height)
                    c.saveGState()
                    c.translateBy(x: imgRect.minX,
                                  y: imgRect.maxY)
                    c.scaleBy(x: 1, y: -1)
                    r.image.draw(in: CGRect(
                        x: 0, y: 0, width: w,
                        height: r.size.height))
                    c.restoreGState()
                    drawTexSubstrate(
                        box.tex,
                        baseline: CGPoint(
                            x: rx, y: o.y), in: c)
                }
                // 行内原子 run：面图按基线落位 +
                // 正文不可见衬底（文本抽取保真，
                // 与公式 TeX 衬底同机制）。
                if let box = attrs[
                    PdfDrawFlow.atomRunKey.rawValue]
                    as? PdfAtomRunBox {
                    let r = box.render
                    let imgRect = CGRect(
                        x: rx, y: o.y - r.descent,
                        width: w,
                        height: r.size.height)
                    c.saveGState()
                    c.translateBy(x: imgRect.minX,
                                  y: imgRect.maxY)
                    c.scaleBy(x: 1, y: -1)
                    r.image.draw(in: CGRect(
                        x: 0, y: 0, width: w,
                        height: r.size.height))
                    c.restoreGState()
                    drawTexSubstrate(
                        box.plain,
                        baseline: CGPoint(
                            x: rx, y: o.y), in: c)
                }
                // 链接 run：Marks 以 .link 载 URL
                // （URL 形为主、String 形兼容）。
                // 页坐标换算：段左上 + run 帧位；
                // 基线页 y = 段底 − 帧原点 y（帧
                // 原点 y 自段底向上量），矩形高 =
                // run ascent+descent。
                let linkRaw = attrs[
                    NSAttributedString.Key
                        .link.rawValue]
                let linkStr = (linkRaw as? URL)?
                    .absoluteString
                    ?? (linkRaw as? String)
                if let linkStr, w > 0 {
                    let baselineY = segment.minY
                        + segment.height - o.y
                    registerLink(
                        url: linkStr,
                        rect: CGRect(
                            x: segment.minX + rx,
                            y: baselineY - ra,
                            width: w,
                            height: ra + rd))
                }
            }
        }
    }

    /// TeX 不可见衬底（§三.1 裁定 (a)）：透
    /// 明色文本算子写 TeX 源码全文——视觉零
    /// 呈现、文本抽取在位（0.9.108 同写出面
    /// 前证）。帧坐标系内调用（基线点帧坐标，
    /// 与 CTFrameDraw 同空间）；块级面经
    /// drawMathBlock 换算后同点。字号取 10pt
    /// mono：衬底宽不参与布局、超 run 宽无
    /// 害（无 clip、算子恒入内容流）。
    func drawTexSubstrate(_ tex: String,
                          baseline: CGPoint,
                          in c: CGContext) {
        guard !tex.isEmpty else { return }
        let attr = NSAttributedString(
            string: tex,
            attributes: [
                .font: FontFactory.derivedMono(
                    pointSize: 10, weight: .regular),
                .foregroundColor: UIColor.clear])
        let line = CTLineCreateWithAttributedString(
            attr as CFAttributedString)
        c.saveGState()
        c.textPosition = baseline
        CTLineDraw(line, c)
        c.restoreGState()
    }

    /// 保持整体：块高 ≤ 整页内容高且当前页余量
    /// 不足时先翻页（快照 break-inside:avoid
    /// 同集口径）。
    func keepTogether(height: CGFloat) {
        if height <= PdfDrawEngine.contentBottom
            - contentTopY, height > remaining {
            newPage()
        }
    }

    var remainingH: CGFloat {
        PdfDrawEngine.contentBottom - cursorY
    }

    func advance(_ dy: CGFloat) { cursorY += dy }
    var cursor: CGFloat { cursorY }
    var pageCtx: CGContext? { gtx }
    /// 列几何单点：单栏 = 边距/内容宽（阶段
    /// 一逐值等价）；lane 子 flow = 本 lane
    /// 列（prepare 注入）。逐块绘制全经此二
    /// 点取列坐标、双栏零改动消费。
    var colX: CGFloat { laneX }
    var colW: CGFloat { laneW }
    func forceNewPage() { newPage() }

}

// ── 阶段二机制面（plan §三.1/§三.2/§三.3）：
// 链接注释登记、预取图取用、公式栅格与衬底。
// 逐块绘制（Blocks/Media）经本扩展三接口消
// 费：registerLink / prefetchedImage /
// mathInlineString·drawMathBlock。
extension PdfDrawFlow {

    /// 公式 run 归因键（占位 run 载 PdfMath-
    /// RunBox，drawRunDecorations 同遍绘图）。
    static var mathRunKey: NSAttributedString.Key {
        NSAttributedString.Key("moment.pdf.mathRun")
    }

    /// 链接注释登记（§三.3）：rect 为页坐标
    /// （左上原点、y 向下，与绘制同口径），
    /// 登记于当前页。仅 http(s) 白名单受理
    /// （core safeHttpUrl 单点 + scheme
    /// 收紧，与快照 linkCardHTML 同判；mailto
    /// /相对链不登记——快照打印面同不成行，
    /// 对账登记于 plan）。单栏/合并直绘即时
    /// CGPDFContextSetURLForRect；lane 子渲
    /// 染只登记、合成页重登记（坐标不变）。
    /// 整卡注释（link/music 卡）由逐块绘制以
    /// 卡矩形调用本点；行内 .link run 由
    /// drawRunDecorations 同遍调用。
    func registerLink(url: String, rect: CGRect) {
        let safe = safeHttpUrl(url: url)
        let low = safe.lowercased()
        guard low.hasPrefix("http://")
                || low.hasPrefix("https://"),
              let u = URL(string: safe) else { return }
        registerLink(url: u, rect: rect)
    }

    func registerLink(url: URL, rect: CGRect) {
        let scheme = url.scheme?.lowercased()
        guard scheme == "http" || scheme == "https",
              pageCount > 0,
              isLaneRender || gtx != nil else { return }
        let page = CGRect(
            x: 0, y: 0, width: PdfDrawEngine.pageW,
            height: PdfDrawEngine.pageH)
        let clipped = rect.intersection(page)
        guard !clipped.isNull, clipped.width > 0,
              clipped.height > 0 else { return }
        linkCount += 1
        if isLaneRender {
            recordedLinks.append(
                (page: pageCount - 1, url: url,
                 rect: clipped))
        } else if let c = gtx {
            c.setURL(url as CFURL,
                for: Self.pdfRect(clipped))
        }
    }

    /// 预取图取用（§三.2）：url 为块面原文
    /// （imageURL / gallery item url / 卡封面
    /// meta.cover），命中回真图、未命中回 nil
    /// （调用方走占位面，劣化形态 = 阶段一）。
    func prefetchedImage(url: String) -> UIImage? {
        if let img = prefetched[url] { return img }
        let safe = safeImageUrl(url: url)
        return safe.isEmpty ? nil : prefetched[safe]
    }

    /// 公式渲染（§三.1）：ExportMath SVG（快
    /// 照同源引擎）→ 度量解析 → MathSvgRaster
    /// 栅格（3x）。失败回 nil 且 mathfail 计
    /// 一（唯一式计、缓存失败不重计）；调用
    /// 方回 mono 原码面（色 theme.mathFail）。
    func mathRender(tex: String, display: Bool)
        -> PdfMathRender? {
        mathCache.render(tex: tex, display: display,
                         color: theme.textMain)
    }

    /// 行内公式混排串（§三.1 新机制点）：单
    /// 占位字（U+FFFC、透明色）+ CTRun-
    /// Delegate 度量（宽/ascent/descent 与栅
    /// 格图同源），帧排版按图占位、基线对齐；
    /// 图与 TeX 衬底由 drawRunDecorations 同
    /// 遍绘制。失败回 nil（调用方 mono 顶替，
    /// mathfail 已计）。经 Marks.withRhythm
    /// 后属性保留（其只加段落样式）。
    func mathInlineString(tex: String, base: UIFont)
        -> NSAttributedString? {
        guard let r = mathRender(tex: tex,
                                 display: false)
        else { return nil }
        let box = PdfMathRunBox(tex: tex, render: r)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: base,
            .foregroundColor: UIColor.clear,
            Self.mathRunKey: box,
            NSAttributedString.Key(rawValue:
                kCTRunDelegateAttributeName as String):
                Self.mathDelegate(box),
        ]
        return NSAttributedString(
            string: "\u{FFFC}", attributes: attrs)
    }

    /// 块级公式真绘（§三.1）：MdFace 极淡面
    /// （mathBg+0.5 边+圆角 18+内距 12/14，
    /// 与预览/编辑/HTML 导出 .math-display
    /// 同令牌，裁定落地 2026-12-09 补齐此前
    /// 裸绘）内栅格图居中绘 + TeX 衬底，含上
    /// 下 margin（.math-display .75em、em=16
    /// 与 ExportMath 字号同源），面超列宽等比
    /// 缩、keepTogether 整块。回 true = 已全
    /// 绘（含 margin，调用方不再 advance）；
    /// 回 false = 未绘任何像素（失败已计
    /// mathfail），调用方 mono 原码面。
    @discardableResult
    func drawMathBlock(tex: String) -> Bool {
        guard let r = mathRender(tex: tex,
                                 display: true),
              let c = gtx else { return false }
        let padV = T.mdFacePadV
        let padH = T.mdFacePadH
        var w = r.size.width
        var h = r.size.height
        if w > colW - padH * 2 {
            h *= (colW - padH * 2) / w
            w = colW - padH * 2
        }
        keepTogether(height: h + padV * 2 + 24)
        advance(12)
        let face = CGRect(
            x: colX + (colW - w - padH * 2) / 2,
            y: cursor, width: w + padH * 2,
            height: h + padV * 2)
        let facePath = UIBezierPath(
            roundedRect: face,
            cornerRadius: theme.radiusMdFace)
        theme.mdFaceMathBg.setFill()
        facePath.fill()
        theme.mdFaceBorder.setStroke()
        facePath.lineWidth = 0.5
        facePath.stroke()
        let rect = CGRect(
            x: face.minX + padH,
            y: face.minY + padV,
            width: w, height: h)
        r.image.draw(in: rect)
        c.saveGState()
        c.translateBy(x: rect.minX, y: rect.maxY)
        c.scaleBy(x: 1, y: -1)
        drawTexSubstrate(tex, baseline: .zero, in: c)
        c.restoreGState()
        advance(h + padV * 2 + 12)
        return true
    }

    /// CTRunDelegate 构造：度量读 box.render，
    /// 所有权 passRetained 交 delegate dealloc
    /// 释放（占位串生命周期与排版同界）。
    static func mathDelegate(
        _ box: PdfMathRunBox) -> CTRunDelegate {
        var callbacks = CTRunDelegateCallbacks(
            version: kCTRunDelegateVersion1,
            dealloc: { ptr in
                Unmanaged<PdfMathRunBox>
                    .fromOpaque(ptr).release()
            },
            getAscent: { ptr in
                let r = Unmanaged<PdfMathRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue().render
                return r.size.height - r.descent
            },
            getDescent: { ptr in
                Unmanaged<PdfMathRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue()
                    .render.descent
            },
            getWidth: { ptr in
                Unmanaged<PdfMathRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue()
                    .render.size.width
            })
        return CTRunDelegateCreate(
            &callbacks,
            Unmanaged.passRetained(box)
                .toOpaque())!
    }

    /// SVG 根标签度量解析 → MathSvg：Export-
    /// Math.svg 只回 SVG 串（度量在转换面被
    /// 丢弃），此处按 MathJaxEngine.convert
    /// 同式从根标签 width/height（ex）与
    /// style vertical-align（ex）复原点度量
    /// （ex = 字号/2，ExportMath 固定字号 16
    /// → ex=8；descent = clamp(−va·ex,0,h)
    /// 与 convert 逐式同）。解析失败回 nil →
    /// mathfail 记账回 mono，不静默错尺寸。
    static func mathSvg(from svg: String)
        -> MathSvg? {
        guard let tagEnd = svg.firstIndex(of: ">")
        else { return nil }
        let tag = String(svg[..<tagEnd])
        func attr(_ name: String) -> String? {
            guard let r = tag.range(
                of: " \(name)=\"") else { return nil }
            let rest = tag[r.upperBound...]
            guard let e = rest.firstIndex(of: "\"")
            else { return nil }
            return String(rest[..<e])
        }
        func exValue(_ s: String?) -> CGFloat? {
            guard let s else { return nil }
            var num = ""
            for ch in s.trimmingCharacters(
                in: .whitespaces) {
                if ch.isNumber || ch == "."
                    || ch == "-" {
                    num.append(ch)
                } else { break }
            }
            return Double(num).map { CGFloat($0) }
        }
        guard let wEx = exValue(attr("width")),
              let hEx = exValue(attr("height")),
              wEx > 0, hEx > 0 else { return nil }
        var vaEx: CGFloat = 0
        if let style = attr("style"),
           let r = style.range(
               of: "vertical-align:") {
            vaEx = exValue(
                String(style[r.upperBound...])) ?? 0
        }
        let ex: CGFloat = 8
        let w = wEx * ex
        let h = hEx * ex
        let descent = min(max(-vaEx * ex, 0), h)
        return MathSvg(svg: svg, width: w,
                       height: h, descent: descent)
    }
}

/// 公式栅格产物（图 + 点尺寸 + 基线下沉）。
struct PdfMathRender {
    let image: UIImage
    let size: CGSize
    let descent: CGFloat
}

/// 公式 run 载荷（占位串归因 + delegate 度
/// 量源，同一 box 双引用）。
final class PdfMathRunBox {
    let tex: String
    let render: PdfMathRender
    init(tex: String, render: PdfMathRender) {
        self.tex = tex
        self.render = render
    }
}

/// 公式渲染缓存（篇内单例、lane 间共享）：
/// 同式（tex+display）只转换/栅格一次，失
/// 败缓存不重试、mathfail 唯一式计。仅渲染
/// 线程（主线程）访问，无锁。
final class PdfMathCache {
    var entries: [String: PdfMathRender?] = [:]
    private(set) var failCount = 0

    func render(tex: String, display: Bool,
                color: UIColor) -> PdfMathRender? {
        let key = (display ? "D:" : "I:") + tex
        if let hit = entries[key] { return hit }
        var out: PdfMathRender?
        if let svg = ExportMath.svg(tex: tex,
                                    display: display),
           let m = PdfDrawFlow.mathSvg(from: svg),
           let img = MathSvgRaster.rasterize(
               m, color: color, scale: 3) {
            out = PdfMathRender(
                image: img,
                size: CGSize(width: m.width,
                             height: m.height),
                descent: m.descent)
        }
        if out == nil { failCount += 1 }
        entries.updateValue(out, forKey: key)
        return out
    }
}

/// URL 图有界异步预取（plan §三.2）：生成前
/// 后台取图、渲染回主线程，接口形态不变。
/// 纪律：仅 core safeHttpUrl 白名单 http(s)
/// 图（图片块/gallery 项/卡封面同一池、按
/// safe URL 去重；已有本地文件条目者不取
/// ——快照 imgHTML 文件优先同判）；单项超
/// 时 3s、总上限 8s、单图 8MB（响应头预
/// 检 + 流式累计双门，超限弃图）；失败/超
/// 时/超限一律回占位（劣化 = 阶段一形态）。
/// 记账 Diag "EXPORT pdf prefetch" 行恒记
/// （含零池，决策点可读；覆盖表新锚登记）。
enum PdfDrawPrefetch {
    static let itemTimeout: TimeInterval = 3
    static let totalTimeout: TimeInterval = 8
    static let byteCap = 8 * 1024 * 1024

    struct Target {
        let safe: String
        var raws: [String]
    }

    static func collect(ctxs: [ExportContext])
        -> [Target] {
        var order: [String] = []
        var bySafe: [String: Target] = [:]
        func push(_ raw: String?) {
            guard let raw, !raw.isEmpty else {
                return
            }
            let safe = safeImageUrl(url: raw)
            let low = safe.lowercased()
            guard low.hasPrefix("http://")
                    || low.hasPrefix("https://")
            else { return }
            if bySafe[safe] == nil {
                bySafe[safe] = Target(safe: safe,
                                      raws: [])
                order.append(safe)
            }
            if bySafe[safe]?.raws.contains(raw)
                == false {
                bySafe[safe]?.raws.append(raw)
            }
        }
        for ctx in ctxs {
            for b in ctx.blocks {
                switch b.type {
                case "image", "imgTextCard",
                     "imageTextRow":
                    if ctx.file(for: b) == nil {
                        push(b.imageURL)
                    }
                case "gallery":
                    for item in ExportFiles
                        .galleryItems(b)
                    where item["fileId"] == nil {
                        push(item["url"] as? String)
                    }
                case "link-card", "musicCard":
                    push((b.node["meta"]
                        as? [String: Any])?["cover"]
                        as? String)
                default:
                    break
                }
            }
        }
        return order.compactMap { bySafe[$0] }
    }

    /// completion 在预取队列回调（Maker 跳主
    /// 线程渲染）；结果表 safe 与原文双键。
    static func run(
        ctxs: [ExportContext],
        completion: @escaping ([String: UIImage])
            -> Void
    ) {
        let targets = collect(ctxs: ctxs)
        guard !targets.isEmpty else {
            DiagLog.shared.log(.trace,
                "EXPORT pdf prefetch"
                    + " hit=0 miss=0 timeout=0")
            completion([:])
            return
        }
        PdfPrefetchSession(
            targets: targets,
            completion: completion).start()
    }
}

/// 预取会话：URLSession 数据任务并发取图，
/// 全部状态收口于串行预取队列（delegate 回
/// 调与总时限同队列，无竞态）；自持有至收
/// 口。分类：hit=解码成图；timeout=单项 3s
/// 超时或总时限 8s 到期未完；miss=其余
/// （HTTP 非 2xx/超 8MB/网络错/解码失败）。
private final class PdfPrefetchSession:
    NSObject, URLSessionDataDelegate {
    let targets: [PdfDrawPrefetch.Target]
    let completion: ([String: UIImage])
        -> Void
    let queue = DispatchQueue(
        label: "export.pdf.prefetch")
    var session: URLSession?
    var tasks: [Int: URLSessionDataTask] = [:]
    var pending: [Int: Int] = [:]
    var buffers: [Int: Data] = [:]
    var cancelReason: [Int: String] = [:]
    var results: [String: UIImage] = [:]
    var hit = 0
    var miss = 0
    var timeout = 0
    var finished = false
    var deadline: DispatchWorkItem?
    var selfRetain: PdfPrefetchSession?

    init(targets: [PdfDrawPrefetch.Target],
         completion: @escaping ([String: UIImage])
             -> Void) {
        self.targets = targets
        self.completion = completion
    }

    func start() {
        selfRetain = self
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest =
            PdfDrawPrefetch.itemTimeout
        cfg.timeoutIntervalForResource =
            PdfDrawPrefetch.itemTimeout
        cfg.waitsForConnectivity = false
        let opq = OperationQueue()
        opq.maxConcurrentOperationCount = 1
        opq.underlyingQueue = queue
        let s = URLSession(
            configuration: cfg, delegate: self,
            delegateQueue: opq)
        session = s
        queue.async { [self] in
            for (i, t) in targets.enumerated() {
                guard let url = URL(string: t.safe)
                else {
                    miss += 1
                    continue
                }
                let task = s.dataTask(with: url)
                tasks[task.taskIdentifier] = task
                pending[task.taskIdentifier] = i
                buffers[task.taskIdentifier] = Data()
                task.resume()
            }
            let work = DispatchWorkItem {
                [weak self] in self?.expire()
            }
            deadline = work
            queue.asyncAfter(
                deadline: .now()
                    + PdfDrawPrefetch.totalTimeout,
                execute: work)
            finishIfDone()
        }
    }

    /// 总时限到期：未完项全计 timeout 并取消，
    /// 立即收口（迟到回调经 finished 守卫丢弃）。
    func expire() {
        guard !finished else { return }
        timeout += pending.count
        for (id, task) in tasks
        where pending[id] != nil {
            task.cancel()
        }
        pending.removeAll()
        finish()
    }

    func finishIfDone() {
        if pending.isEmpty { finish() }
    }

    func finish() {
        guard !finished else { return }
        finished = true
        deadline?.cancel()
        session?.invalidateAndCancel()
        session = nil
        DiagLog.shared.log(.trace,
            "EXPORT pdf prefetch hit=\(hit)"
                + " miss=\(miss)"
                + " timeout=\(timeout)")
        completion(results)
        selfRetain = nil
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping (
            URLSession.ResponseDisposition) -> Void
    ) {
        let id = dataTask.taskIdentifier
        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            cancelReason[id] = "miss"
            completionHandler(.cancel)
            return
        }
        if response.expectedContentLength
            > Int64(PdfDrawPrefetch.byteCap) {
            cancelReason[id] = "miss"
            completionHandler(.cancel)
            return
        }
        completionHandler(.allow)
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive data: Data
    ) {
        let id = dataTask.taskIdentifier
        buffers[id]?.append(data)
        if (buffers[id]?.count ?? 0)
            > PdfDrawPrefetch.byteCap {
            cancelReason[id] = "miss"
            dataTask.cancel()
        }
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        let id = task.taskIdentifier
        tasks.removeValue(forKey: id)
        guard !finished,
              let idx = pending.removeValue(
                  forKey: id) else { return }
        let data = buffers.removeValue(forKey: id)
            ?? Data()
        if let reason = cancelReason.removeValue(
            forKey: id) {
            if reason == "timeout" {
                timeout += 1
            } else {
                miss += 1
            }
        } else if let error {
            if (error as NSError).code
                == NSURLErrorTimedOut {
                timeout += 1
            } else {
                miss += 1
            }
        } else if let img = MediaDecode.image(
            for: ImageSourceKey(
                fileId: nil,
                urlString: "pdfprefetch:"
                    + targets[idx].safe),
            // 降采样上限走块图单点（8MB 压缩图
            // 可解出巨幅位图，纸面宽 612pt 无需
            // 全像素驻留；宽高比不变、布局同值）。
            data: data,
            maxPixel: MediaDecode.blockMaxPixel) {
            hit += 1
            results[targets[idx].safe] = img
            for raw in targets[idx].raws {
                results[raw] = img
            }
        } else {
            miss += 1
        }
        finishIfDone()
    }
}

extension PdfDrawFlow {
    /// 卡标题/副题行数截断（几何 titleLines/2）：
    /// 超行以省略号收尾，与编辑面 lineLimit 同账。
    func clampedCardText(_ a: NSAttributedString,
                         lines: Int, lineH: CGFloat,
                         width: CGFloat)
        -> NSAttributedString {
        let setter = CTFramesetterCreateWithAttributedString(a as CFAttributedString)
        var fit = CFRangeMake(0, 0)
        _ = CTFramesetterSuggestFrameSizeWithConstraints(
            setter, CFRangeMake(0, 0), nil,
            CGSize(width: width, height: lineH * CGFloat(lines)), &fit)
        if fit.length >= a.length { return a }
        let cut = max(fit.length - 1, 0)
        let out = NSMutableAttributedString(attributedString:
            a.attributedSubstring(from: NSRange(location: 0, length: cut)))
        out.append(NSAttributedString(string: "…", attributes:
            a.attributes(at: max(cut - 1, 0), effectiveRange: nil)))
        return out
    }
}
