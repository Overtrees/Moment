// ── PDF 文本层补录（fix_pdf_text_layer 乙案，
// 2026-12-03 主线裁定）：createPDF 视觉产出不
// 动，只补文本层——0.9.107 装机定叉甲支（proven）：
// h1/引言/图文说明三段画进了 PDF 却不进文本层
// （WKWebView.createPDF 文本保真缺陷，视觉通道
// pdf_visual_body 全过、文本通道 pdf_text_body
// 红）。本文件三段：纯核心（缺失判定 + 坐标映
// 射，宿主可实跑）、JS 量测（同 WebView 同布局
// 量三类易缺元素的逐行 rect 与计算样式）、补录
// 器（PDFKit 以消费方同式抽取比对，只对缺失段
// 补不可见文本，补后自验文本层真含才交付）。
// 任一步失败回落 createPDF 原件（不产坏文件），
// 回落原因由 PdfMaker 侧 Diag 记行。
// 2026-12-03 续（fix_pdf_supplement_visual）：
// 0.9.108 装机桥验 pdf_visual_body 新红一次
// （浅色下 missing=已办；其后同管线连跑六次全
// 过、补录 added 恒 4——非确定性丢字，判读为整
// 页重建的光栅化微变把临界片段压过 OCR 阈值）。
// 补录主路换为增量叠加（PdfAppendCore：原件字
// 节严格前缀保全、基页内容流逐字节不动，只在
// 尾部增量段叠加不可见文本层），整页重建降为
// 回落路（结构不合/自验不过时启用），原件兜底。
// 2026-12-04 续（fix_pdf_append_realdevice）：
// 0.9.109 装机浅色连跑 3 次确定性 path=rebuild
// ——主路在真机从未接合。补录器把两条回落因
// （append 被拒守卫名 / 叠加后 PDFKit 自验因）
// 合成 reason 码随 Outcome 上送，PdfMaker 记
// path=rebuild reason= 行（红线第 9 条决策记
// 行）；叠加字体身份改系统真实名（Append 侧）。
import Foundation
import PDFKit
import CoreText
import UIKit

// ── PURE-CORE-BEGIN ──
// 纯核心：只依赖 Swift 标准库（宿主 swiftc 可
// 编译实跑，[221] 夹具 harness 抽段验证）。
/// 易缺元素一段的量测结果（CSS 文档坐标系：
/// 左上原点、单位 pt 与文档 scroll 面同值）。
struct PdfFragileSegment {
    var text: String
    var fontSize: Double
    var fontWeight: Int
    var fontFamily: String
    var lines: [PdfFragileLine]
}

/// 段内一行（逐字 Range rect 按行聚合）。
struct PdfFragileLine {
    var text: String
    var x: Double
    var y: Double
    var w: Double
    var h: Double
}

enum PdfTextLayerCore {
    /// 归一：去全部空白（PDFKit 抽取对 CJK 段可
    /// 能插入空白/换行，判在位只认非空白序列）。
    static func stripped(_ s: String) -> String {
        s.filter { !$0.isWhitespace }
    }

    /// 缺失判定：段文本（归一后）未整段出现在文
    /// 本层归一文本中即判缺失。空段不判（无可补）。
    static func missingSegments(
        _ segments: [PdfFragileSegment],
        layerText: String) -> [PdfFragileSegment] {
        let layer = stripped(layerText)
        return segments.filter { seg in
            let t = stripped(seg.text)
            return !t.isEmpty && !layer.contains(t)
        }
    }

    /// CSS 行 rect（左上原点）→ PDF 页 rect（左
    /// 下原点）：双轴按文档面→页面缩放、y 轴翻转。
    static func pdfLineRect(
        _ line: PdfFragileLine,
        docW: Double, docH: Double,
        pageW: Double, pageH: Double)
        -> (x: Double, y: Double, w: Double, h: Double) {
        let sx = docW > 0 ? pageW / docW : 1
        let sy = docH > 0 ? pageH / docH : 1
        return (line.x * sx,
                pageH - (line.y + line.h) * sy,
                line.w * sx, line.h * sy)
    }
}

// ── PURE-CORE-END ──

/// JS 量测：createPDF 消费的同一已加载文档内，
/// 对三类易缺元素（h1 / blockquote / figcaption）
/// 逐字量 Range rect（与 createPDF 同一布局、同
/// 一坐标系）、按行聚合，并带回元素计算样式与
/// 文档 scroll 面尺寸。逐字总量设上限——超限视
/// 为量测失败（回落原件），不让量测拖垮导出。
enum PdfTextLayerMeasure {
    struct Measured {
        var docW: Double
        var docH: Double
        var segments: [PdfFragileSegment]
    }

    static let script = #"""
    (function () {
      try {
        var CAP = 6000, total = 0;
        var els = document.querySelectorAll(
          'h1, blockquote, figcaption');
        var segs = [];
        for (var e = 0; e < els.length; e++) {
          var el = els[e];
          var walker = document.createTreeWalker(
            el, NodeFilter.SHOW_TEXT);
          var chars = [];
          var node;
          while ((node = walker.nextNode())) {
            var t = node.nodeValue;
            for (var i = 0; i < t.length; i++) {
              total++;
              if (total > CAP) {
                return JSON.stringify({error: 'cap'});
              }
              var r = document.createRange();
              r.setStart(node, i);
              r.setEnd(node, i + 1);
              var rects = r.getClientRects();
              if (rects.length > 0) {
                var rc = rects[0];
                chars.push({
                  ch: t.charAt(i),
                  x: rc.left + window.scrollX,
                  y: rc.top + window.scrollY,
                  w: rc.width, h: rc.height});
              }
            }
          }
          if (chars.length === 0) { continue; }
          var lines = [];
          for (var c = 0; c < chars.length; c++) {
            var ch = chars[c], line = null;
            for (var l = 0; l < lines.length; l++) {
              if (Math.abs(lines[l].y - ch.y) < 2.0) {
                line = lines[l]; break;
              }
            }
            if (!line) {
              line = {text: '', x: ch.x, y: ch.y,
                      x2: ch.x + ch.w, y2: ch.y + ch.h};
              lines.push(line);
            }
            line.text += ch.ch;
            if (ch.x < line.x) { line.x = ch.x; }
            if (ch.x + ch.w > line.x2) {
              line.x2 = ch.x + ch.w;
            }
            if (ch.y + ch.h > line.y2) {
              line.y2 = ch.y + ch.h;
            }
          }
          lines.sort(function (a, b) {
            return a.y - b.y;
          });
          var outLines = lines.map(function (l) {
            return {text: l.text, x: l.x, y: l.y,
                    w: l.x2 - l.x, h: l.y2 - l.y};
          });
          var cs = window.getComputedStyle(el);
          var full = outLines.map(function (l) {
            return l.text;
          }).join('');
          segs.push({
            text: full, fontFamily: cs.fontFamily,
            fontSize: parseFloat(cs.fontSize) || 16,
            fontWeight: cs.fontWeight,
            lines: outLines});
        }
        var de = document.documentElement;
        return JSON.stringify({
          docW: de.scrollWidth, docH: de.scrollHeight,
          segments: segs});
      } catch (err) {
        return JSON.stringify({error: String(err)});
      }
    })()
    """#

    /// evaluateJavaScript 回值（JSON 字符串）→
    /// 量测结构；失败回 (nil, 原因短码)。
    static func parse(_ value: Any?)
        -> (Measured?, String?) {
        guard let json = value as? String,
              let data = json.data(using: .utf8),
              let obj = (try? JSONSerialization
                  .jsonObject(with: data))
                  as? [String: Any] else {
            return (nil, "reply")
        }
        if let err = obj["error"] as? String {
            return (nil, err)
        }
        guard let docW = (obj["docW"] as? NSNumber)?
                  .doubleValue,
              let docH = (obj["docH"] as? NSNumber)?
                  .doubleValue,
              let rawSegs = obj["segments"]
                  as? [[String: Any]] else {
            return (nil, "shape")
        }
        var segments: [PdfFragileSegment] = []
        for raw in rawSegs {
            guard let text = raw["text"] as? String,
                  let linesRaw = raw["lines"]
                      as? [[String: Any]] else {
                return (nil, "segment")
            }
            var lines: [PdfFragileLine] = []
            for lr in linesRaw {
                guard let lt = lr["text"] as? String
                else { return (nil, "line") }
                lines.append(PdfFragileLine(
                    text: lt,
                    x: (lr["x"] as? NSNumber)?
                        .doubleValue ?? 0,
                    y: (lr["y"] as? NSNumber)?
                        .doubleValue ?? 0,
                    w: (lr["w"] as? NSNumber)?
                        .doubleValue ?? 0,
                    h: (lr["h"] as? NSNumber)?
                        .doubleValue ?? 0))
            }
            let weightRaw = raw["fontWeight"]
            let weight: Int
            if let n = weightRaw as? NSNumber {
                weight = n.intValue
            } else if let s = weightRaw as? String {
                weight = Int(s) ?? (s == "bold"
                    ? 700 : 400)
            } else {
                weight = 400
            }
            segments.append(PdfFragileSegment(
                text: text,
                fontSize: (raw["fontSize"]
                    as? NSNumber)?.doubleValue ?? 16,
                fontWeight: weight,
                fontFamily: raw["fontFamily"]
                    as? String ?? "",
                lines: lines))
        }
        return (Measured(docW: docW, docH: docH,
                         segments: segments), nil)
    }
}

/// 补录器：比对 → 只补缺失段 → 补后自验。
/// 主路 = 增量叠加（PdfAppendCore：原件字节前
/// 缀保全、基页内容流不动）；结构不合或自验不
/// 过回落整页重建（0.9.108 既有路）；再失败回
/// (原件, .failed(原因))，由调用方记 Diag 并
/// 交付原件——补录永不让导出变坏。
enum PdfTextLayerSupplementer {
    enum Outcome {
        case notNeeded
        /// reason：appended=false（回落重建）时
        /// 的回落原因码（append-reject:<守卫名>
        /// / append-verify:<自验因>），供 PdfMaker
        /// 记 path= 决策行；appended=true 时 nil。
        case supplemented(Int, appended: Bool,
                          reason: String?)
        case failed(String)
    }

    static func process(
        original: Data,
        measured: PdfTextLayerMeasure.Measured)
        -> (Data, Outcome) {
        guard let doc = PDFDocument(data: original)
        else { return (original, .failed("layer-read")) }
        let missing = PdfTextLayerCore.missingSegments(
            measured.segments,
            layerText: doc.string ?? "")
        if missing.isEmpty {
            return (original, .notNeeded)
        }
        guard doc.pageCount == 1,
              let page = doc.page(at: 0) else {
            return (original,
                    .failed("pages=\(doc.pageCount)"))
        }
        let bounds = page.bounds(for: .mediaBox)
        guard bounds.origin == .zero,
              page.rotation == 0,
              bounds.width > 0, bounds.height > 0 else {
            return (original, .failed("page-geometry"))
        }
        // 主路：增量叠加（视觉面与原件逐字节同
        // 源——0.9.108 视觉回退的根治点）。被拒
        // 守卫名 / 叠加后自验因都收进回落原因码
        // （fix_pdf_append_realdevice：旧形态两
        // 条回落路同记 path=rebuild、无从分断，
        // 红线第 9 条决策记行缺口）。
        let runs = PdfAppendCore.runs(
            segments: missing,
            docW: measured.docW, docH: measured.docH,
            pageW: Double(bounds.width),
            pageH: Double(bounds.height))
        var fallbackReason: String? = nil
        let diagnosed = PdfAppendCore.transformDiagnosed(
            original: [UInt8](original), runs: runs)
        if let appended = diagnosed.data {
            let data = Data(appended)
            if let why = verifyText(
                data: data, missing: missing) {
                fallbackReason = "append-verify:\(why)"
            } else {
                return (data, .supplemented(
                    missing.count, appended: true,
                    reason: nil))
            }
        } else {
            fallbackReason = "append-reject:"
                + (diagnosed.reason ?? "unknown")
        }
        // 回落：整页重建（打底 + Tr 3 补绘）。
        guard let rebuilt = rebuild(
                original: original, bounds: bounds,
                missing: missing, measured: measured)
        else {
            return (original, .failed(
                (fallbackReason ?? "") + "+rebuild"))
        }
        if let why = verifyText(
            data: rebuilt, missing: missing) {
            return (original, .failed(
                (fallbackReason ?? "") + "+\(why)"))
        }
        return (rebuilt, .supplemented(
            missing.count, appended: false,
            reason: fallbackReason))
    }

    /// 补后自验（消费方口径：PDFKit 抽取，与桥
    /// 探针 pdf_text_body 同式）：缺失段须整段
    /// 真在新文本层内。回 nil = 全段在位；回串
    /// = 回落原因（不交付「以为补了」的产物）。
    private static func verifyText(
        data: Data,
        missing: [PdfFragileSegment]) -> String? {
        guard let check = PDFDocument(data: data)
        else { return "verify-open" }
        let after = PdfTextLayerCore.stripped(
            check.string ?? "")
        let still = missing.filter {
            !after.contains(
                PdfTextLayerCore.stripped($0.text))
        }
        return still.isEmpty
            ? nil : "verify-missing=\(still.count)"
    }

    /// 同尺寸单页重建（回落路——增量叠加结构不
    /// 合/自验不过时启用）：原页图形经 CGPDFPage
    /// 打底，其上只加缺失段的不可见文本（上下文
    /// textDrawingMode = .invisible 即 Tr 3；前
    /// 景色透明作双保险——任一机制生效即不可见，
    /// 文本层抽取不受影响）。注：重建会整页重编
    /// 码、光栅化与原件有微差（0.9.108 视觉回退
    /// 的判读机制），故只作回落、不作主路。
    private static func rebuild(
        original: Data, bounds: CGRect,
        missing: [PdfFragileSegment],
        measured: PdfTextLayerMeasure.Measured)
        -> Data? {
        guard let provider = CGDataProvider(
                data: original as CFData),
              let cgdoc = CGPDFDocument(provider),
              let cgpage = cgdoc.page(at: 1)
        else { return nil }
        let out = NSMutableData()
        guard let consumer = CGDataConsumer(
                data: out as CFMutableData)
        else { return nil }
        var mediaBox = bounds
        guard let ctx = CGContext(
                consumer: consumer,
                mediaBox: &mediaBox, nil)
        else { return nil }
        ctx.beginPDFPage(nil)
        ctx.drawPDFPage(cgpage)
        ctx.setTextDrawingMode(.invisible)
        for seg in missing {
            let font = makeFont(seg)
            let ctFont = font as CTFont
            let descent = CTFontGetDescent(ctFont)
            for line in seg.lines {
                let r = PdfTextLayerCore.pdfLineRect(
                    line, docW: measured.docW,
                    docH: measured.docH,
                    pageW: Double(bounds.width),
                    pageH: Double(bounds.height))
                let attr = NSAttributedString(
                    string: line.text,
                    attributes: [
                        .font: font,
                        .foregroundColor: UIColor(
                            white: 0, alpha: 0),
                    ])
                let ctLine = CTLineCreateWithAttributedString(attr)
                ctx.textPosition = CGPoint(
                    x: r.x, y: r.y + descent)
                CTLineDraw(ctLine, ctx)
            }
        }
        ctx.endPDFPage()
        ctx.closePDF()
        return out as Data
    }

    /// 字体近似（按计算样式）：PingFang 族优先按
    /// 字重取 SC 名；其余具名族取首个可解析者；
    /// 皆不可得回系统字体同字重。补录只求文本层
    /// 真值与选区贴合，字形外观不入视觉面。
    private static func makeFont(
        _ seg: PdfFragileSegment) -> UIFont {
        let size = CGFloat(max(seg.fontSize, 1))
        let families = seg.fontFamily
            .split(separator: ",")
            .map {
                $0.trimmingCharacters(
                    in: CharacterSet(
                        charactersIn: " \"'"))
            }
        if families.contains(where: {
            $0.contains("PingFang") }) {
            let name = seg.fontWeight >= 600
                ? "PingFangSC-Semibold"
                : "PingFangSC-Regular"
            if let f = UIFont(name: name, size: size) {
                return f
            }
        }
        for fam in families {
            let low = fam.lowercased()
            if fam.hasPrefix("-")
                || low == "sans-serif" || low == "serif"
                || low == "monospace" {
                continue
            }
            if let f = UIFont(name: fam, size: size) {
                return f
            }
            break
        }
        let w: UIFont.Weight = seg.fontWeight >= 700
            ? .bold
            : (seg.fontWeight >= 600
                ? .semibold : .regular)
        // 系统字体回工厂单点构造（UIFont 构造单
        // 源纪律 DT46-1：直造只在工厂与白名单；
        // baseFont 未缩放 = CSS px 原值口径）。
        return FontFactory.baseFont(size: size,
                                    weight: w)
    }
}
