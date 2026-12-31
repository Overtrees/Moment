// PDF 自绘列表/嵌入分册（SZ216 自 MomentExportPdfDrawMedia 拆册）：
// 口径见 MomentExportPdfDraw.swift 文件头。
import Foundation
import UIKit
import CoreText
import CoreGraphics

extension PdfDrawFlow {
    // ── #20 bulleted-list / #21 numbered-
    // list：悬挂缩进经快照 CSS cqw 折算（顶
    // 层 28k、嵌套 ul 19k / ol 22k，相对父
    // 项文本左缘累加）；圆点以图元绘、序号
    // 文本右对齐（自 attrs.start 起、>1 才
    // 生效与快照 start 属性同口径；序号列宽
    // 按最宽序号量、文本左缘对齐）；项垫
    // 2px、列表 margin .4em；随流分页、项为
    // 最小粒（keepTogether）、单项超页走
    // flowText 分帧；嵌套递归独立计数。──
    func drawList(_ b: BlockState,
                          depth: Int,
                          originX: CGFloat) {
        let ordered = b.type == "numbered-list"
        let base = Marks.baseFont(for: b)
        let attrs = b.node["attrs"]
            as? [String: Any]
        let startRaw = attrs?["start"] as? Int ?? 1
        let start = ordered && startRaw > 1
            ? startRaw : 1
        if depth > 0 || !firstBlock {
            advance(base.pointSize * 0.4)
        }
        let indentPt: CGFloat = depth == 0 ? 28
            : ordered ? 22 : 19
        var textIndent = indentPt * scaleK
        if ordered {
            let widest = (0..<b.itemStates.count)
                .map {
                    PdfDrawFlow.lineWidth(
                        text: "\(start + $0).",
                        font: base)
                }.max() ?? 0
            textIndent = max(textIndent,
                             widest + 8 * scaleK)
        }
        let textX = originX + textIndent
        let textW = max(40, colX + colW - textX)
        // 首行行盒（节奏倍数 1.75，Marks 单点）
        // 与基线：标点与首行同轴。
        let lineBox = base.lineHeight * 1.75
        let baseline = (lineBox - (base.ascender
            - base.descender)) / 2 + base.ascender
        for (i, item) in b.itemStates.enumerated() {
            let a = Marks.withRhythm(
                Marks.attributed(
                    runs: cutHighlight(item.runs),
                    base: base, dark: theme.dark),
                block: item)
            let h = max(measureText(a, width: textW),
                        base.lineHeight)
            keepTogether(height: h + 4)
            advance(2)
            if ordered {
                let marker = "\(start + i)."
                let mw = PdfDrawFlow.lineWidth(
                    text: marker, font: base)
                drawLine(marker, font: base,
                         color: theme.textMain,
                         x: textX - 8 * scaleK - mw,
                         topY: cursor, width: mw + 2,
                         lineHeight: lineBox)
            } else if let c = pageCtx {
                let d = base.pointSize * 0.32
                theme.textMain.setFill()
                c.fillEllipse(in: CGRect(
                    x: textX - 8 * scaleK - d,
                    y: cursor + baseline
                        - base.pointSize * 0.25
                        - d / 2,
                    width: d, height: d))
            }
            if a.length > 0 {
                flowText(a, x: textX, width: textW)
            } else {
                advance(base.lineHeight)
            }
            if let nl = item.nestedList {
                drawList(nl, depth: depth + 1,
                         originX: textX)
            }
            advance(2)
        }
        advance(base.pointSize * 0.4)
    }

    // ── #22 embedCard：快照 = 编辑页兜底段落
    // （纯文本、换行成行）；按段落面绘（纯文
    // 本 + withRhythm、段距 .65em），空文不
    // 绘；== 不切（快照纯文本转义同口径）。──
    func drawEmbed(_ b: BlockState) {
        guard !b.text.isEmpty else { return }
        let base = Marks.baseFont(for: b)
        let a = Marks.withRhythm(
            attr(b.text, base, theme.textMain),
            block: b)
        flowText(a, x: colX, width: colW)
        advance(base.pointSize * 0.65)
    }
}

// ── 行内原子 PDF 占位面（体量锁 [216] 自
// PdfDrawFlow 迁出，机制注见 pdfAtomified）──
/// 行内原子 run 载荷（正文衬底 + 面图度量）。
final class PdfAtomRunBox {
    let plain: String
    let render: PdfMathRender
    init(plain: String, render: PdfMathRender) {
        self.plain = plain
        self.render = render
    }
}


extension PdfDrawFlow {
    /// 行内原子 run 归因键（占位 run 载
    /// PdfAtomRunBox，drawRunDecorations 同
    /// 遍绘面图+正文衬底）。
    static var atomRunKey: NSAttributedString.Key {
        NSAttributedString.Key("moment.pdf.atomRun")
    }

    /// 字阶缩放：逐 run 字体 pointSize 同乘
    /// 主题倍率（段落行高倍数相对字号不变）。
    func pdfTypeScaled(
        _ attr: NSAttributedString
    ) -> NSAttributedString {
        let factor = theme.tokens.typeFactor
        guard factor != 1 else { return attr }
        let out = NSMutableAttributedString(
            attributedString: attr)
        let full = NSRange(location: 0,
                           length: attr.length)
        attr.enumerateAttribute(
            .font, in: full
        ) { value, range, _ in
            guard let font = value as? UIFont
            else { return }
            out.addAttribute(
                .font,
                value: font.withSize(
                    font.pointSize * factor),
                range: range)
        }
        return out
    }

    /// PDF 原子占位变换单点：Marks.attributed
    /// 的 attachment 面 CoreText 不渲——含原
    /// 子段时整串复制、原子格换 CTRunDelegate
    /// 度量（面图按导出主题外观重渲）+ 透明
    /// 前景；无原子原样返回零成本。flowText/
    /// measureText 共用，量测与绘制同账。
    func pdfAtomified(_ attr: NSAttributedString,
                      width: CGFloat = 0)
        -> NSAttributedString {
        // 字阶档（exportTheme typeScale）：文本
        // 量测/绘制共用漏斗同乘字体倍率，默认
        // 档零成本原样返回。
        let attr = pdfTypeScaled(attr)
        let full = NSRange(location: 0,
                           length: attr.length)
        var hits: [(NSRange, [String: Any])] = []
        attr.enumerateAttribute(
            Marks.atomKey, in: full
        ) { value, range, _ in
            guard let json = value as? String,
                  let data = json.data(using: .utf8),
                  let atom = try? JSONSerialization
                    .jsonObject(with: data)
                    as? [String: Any],
                  BlockState.isInlineAtom(atom)
            else { return }
            hits.append((range, atom))
        }
        guard !hits.isEmpty else { return attr }
        let out = NSMutableAttributedString(
            attributedString: attr)
        for (range, atom) in hits {
            let base = attr.attribute(
                .font, at: range.location,
                effectiveRange: nil) as? UIFont
                ?? Marks.dynFont(size: 16)
            let face = InlineAtomFace.render(
                node: atom, baseFont: base,
                dark: theme.dark, textWidth: width)
            let box = PdfAtomRunBox(
                plain: BlockState.atomPlainText(atom),
                render: PdfMathRender(
                    image: face.image,
                    size: face.size,
                    descent: face.descent))
            out.removeAttribute(.attachment,
                                range: range)
            out.removeAttribute(.backgroundColor,
                                range: range)
            out.addAttributes([
                .foregroundColor: UIColor.clear,
                Self.atomRunKey: box,
                NSAttributedString.Key(rawValue:
                    kCTRunDelegateAttributeName
                        as String):
                    Self.atomDelegate(box),
            ], range: range)
        }
        return out
    }

    /// 原子 CTRunDelegate（度量读 box.render，
    /// 与 mathDelegate 同构分立类型）。
    static func atomDelegate(
        _ box: PdfAtomRunBox) -> CTRunDelegate {
        var callbacks = CTRunDelegateCallbacks(
            version: kCTRunDelegateVersion1,
            dealloc: { ptr in
                Unmanaged<PdfAtomRunBox>
                    .fromOpaque(ptr).release()
            },
            getAscent: { ptr in
                let r = Unmanaged<PdfAtomRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue().render
                return r.size.height - r.descent
            },
            getDescent: { ptr in
                Unmanaged<PdfAtomRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue()
                    .render.descent
            },
            getWidth: { ptr in
                Unmanaged<PdfAtomRunBox>
                    .fromOpaque(ptr)
                    .takeUnretainedValue()
                    .render.size.width
            })
        return CTRunDelegateCreate(
            &callbacks,
            Unmanaged.passRetained(box)
                .toOpaque())!
    }

}
