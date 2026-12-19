#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·页眉像素几何判读（SZ216 自
// MomentBridgeExportProbePixel.swift 拆出）。
import Foundation
import PDFKit
import UIKit

extension BridgeExportProbe {
    /// 打印面页眉像素几何判读（fix_export_
    /// print_scale_20261205；血统：用户
    /// 2026-12-05 以返回钮为参照同篇实测——
    /// 返回钮左缘 HTML 0.042 / 打印面 0.133、
    /// 钮径 0.114 / 0.092、头像径 0.179 /
    /// 0.145、更多钮右缘 0.957 / 0.866，形态
    /// = 页眉带按 612/765≈0.807 居中窄化）：
    /// 几何夹具打印产物首页眉区（玻璃盘对页
    /// 底色差 ≈0.087、阈值 0.05 可分）分区取
    /// 墨迹包围盒——左区 = 返回钮、右区 = 更
    /// 多钮、中区首行组 = 头像（其下标题胶囊
    /// 以空行隔开、不入首组）。期望 = 编辑页
    /// 比例（钮左 16/393、钮右 1−16/393、钮
    /// 径 46/393、头像径 72/393）±0.012；旧
    /// vw 形态读数（0.133/0.866/0.092/
    /// 0.145）全在带外必红。
    static func pdfHeaderGeoChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        let names = ["pdf_header_back_left",
                     "pdf_header_more_right",
                     "pdf_header_btn_diam",
                     "pdf_header_avatar_diam"]
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let page = doc.page(at: 0)
        else {
            for n in names { ck(n, false, "no-pdf") }
            DiagLog.shared.log(.error,
                "EXPORT pdf headergeo no-pdf")
            return
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size,
            for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img)
        else {
            for n in names {
                ck(n, false, "no-render")
            }
            DiagLog.shared.log(.error,
                "EXPORT pdf headergeo no-render")
            return
        }
        func ink(_ x: Int, _ y: Int) -> Bool {
            let o = (y * w + x) * 4
            return max(
                abs(CGFloat(px[o]) / 255 - bg.0),
                abs(CGFloat(px[o + 1]) / 255
                    - bg.1),
                abs(CGFloat(px[o + 2]) / 255
                    - bg.2)) > 0.05
        }
        func bbox(_ xr: ClosedRange<Int>,
                  _ yr: ClosedRange<Int>)
            -> (Int, Int, Int, Int)? {
            var x0 = Int.max, x1 = Int.min
            var y0 = Int.max, y1 = Int.min
            for y in yr {
                for x in xr where ink(x, y) {
                    x0 = min(x0, x); x1 = max(x1, x)
                    y0 = min(y0, y); y1 = max(y1, y)
                }
            }
            guard x1 >= x0 else { return nil }
            return (x0, x1, y0, y1)
        }
        var avBox: (Int, Int, Int, Int)? = nil
        var avGroup: (Int, Int)? = nil
        do {
            let xa = Int(0.35 * Double(w))
            let xb = Int(0.65 * Double(w))
            let yLim = Int(0.30 * Double(h))
            var runStart: Int? = nil
            var emptyRun = 0
            var group: (Int, Int)? = nil
            for y in 0...yLim {
                var has = false
                for x in xa...xb where ink(x, y) {
                    has = true
                    break
                }
                if has {
                    runStart = runStart ?? y
                    emptyRun = 0
                    group = (runStart!, y)
                } else if group != nil {
                    emptyRun += 1
                    if emptyRun > 3 { break }
                }
            }
            if let g = group {
                avGroup = g
                avBox = bbox(xa...xb, g.0...g.1)
            }
        }
        // 页眉带锚头像行组（191 改判）：旧形以
        // 页高分数定带（0.20h），纸面高漂移即
        // 带内混入正文、读数全漂——锁的是纸面
        // 实现而非版式行为。改认相对关系：头像
        // 组为页眉行锚，返回/更多钮在头像行带
        // 内量测（钮与头像同行对齐为行为本身），
        // 纸面高变化不影响判读。
        let band: ClosedRange<Int>
        if let g = avGroup {
            let gh = max(g.1 - g.0 + 1, 1)
            let pad = Int(0.6 * Double(gh))
            band = max(0, g.0 - pad)
                ...min(h - 1, g.1 + pad)
        } else {
            band = 0...Int(0.20 * Double(h))
        }
        let back = bbox(0...Int(0.30 * Double(w)),
                        band)
        let more = bbox(Int(0.70 * Double(w))...(w - 1),
                        band)
        let wd = Double(w)
        let backL = back.map {
            Double($0.0) / wd
        } ?? -1
        let okBack = backL >= 0.029
            && backL <= 0.053
        ck("pdf_header_back_left", okBack,
           String(format: "l=%.3f", backL))
        let moreR = more.map {
            Double($0.1 + 1) / wd
        } ?? -1
        let okMore = moreR >= 0.947
            && moreR <= 0.971
        ck("pdf_header_more_right", okMore,
           String(format: "r=%.3f", moreR))
        let btnD = back.map {
            Double($0.1 - $0.0 + 1) / wd
        } ?? -1
        let okBtn = btnD >= 0.105 && btnD <= 0.129
        ck("pdf_header_btn_diam", okBtn,
           String(format: "d=%.3f", btnD))
        let avD = avBox.map {
            Double($0.1 - $0.0 + 1) / wd
        } ?? -1
        let okAv = avD >= 0.171 && avD <= 0.195
        ck("pdf_header_avatar_diam", okAv,
           String(format: "d=%.3f", avD))
        DiagLog.shared.log(
            okBack && okMore && okBtn && okAv
                ? .info : .error,
            "EXPORT pdf headergeo "
                + String(format:
                    "back=%.3f more=%.3f btn=%.3f"
                    + " avatar=%.3f page=%dx%d",
                    backL, moreR, btnD, avD,
                    Int(bounds.width),
                    Int(bounds.height)))
    }
}
#endif
