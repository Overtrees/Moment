// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·打印面像素判读（fix_export_
// todo_check_20261205 + fix_export_print_
// scale_20261205 新册，自 MomentBridge-
// ExportProbePdf.swift 按体量锁余量拆出）：
// 几何判读（圆左缘/文起点）够不到的两面——
// ① 待办圆内像素（已办圆内须有白勾笔画、
// 未办圆内不得有 accent 填充）：绘画序缺陷
// （圆盖勾）下几何全对、唯像素能见；② 打印
// 面页眉 chrome 像素几何（返回钮左缘/更多
// 钮右缘/钮径/头像径）：vw 参照错位下页眉
// 带居中窄化、图形量整体 ×0.807（用户
// 2026-12-05 同篇实测坐实），文本面 % 量
// 不受影响、唯图形面像素能见。量测与判读
// 只读夹具产物、不写库、不动用户数据（与
// 本体同纪律）。
import Foundation
import PDFKit
import UIKit

extension BridgeExportProbe {
    /// 待办 accent 期望（浅色档令牌落值，
    /// ExportTheme --color-accent 同点：
    /// T.linkBlueUI 经 cssColor/parseCSSColor
    /// 既有单点往返，与 geoCodeExpect 同式）。
    static func todoAccentExpect()
        -> (CGFloat, CGFloat, CGFloat)? {
        let css = ExportContextBuilder.cssColor(
            T.linkBlueUI.resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle: .light)))
        return parseCSSColor(css)
    }

    /// 待办圆径期望分数（编辑页比例：D/393，
    /// D = 编辑页派生 min(title2 22, 30)——
    /// 与 todoGeoExpect / htmlTodoGeoChecks
    /// 同式同点，禁另抄数字）。
    static func todoDiamExpect() -> Double {
        Double(min(Marks.dynFont(
            size: 22, style: .title2)
            .pointSize, 30)) / 393
    }

    /// 待办行像素框扫描（todoRowFrame 的同
    /// 趟复刻 + 全行版：带底行下逐行组投影找
    /// 勾选签名行，回每行的圆左缘/圆径/文起
    /// 点分数与圆心像素位——几何判读取首行、
    /// 像素判读取全行共用本点，签名判据与
    /// todoRowFrame 逐值同式不另立第二套）。
    static func todoRowBoxes(
        doc: PDFDocument,
        bg: (CGFloat, CGFloat, CGFloat),
        code: (CGFloat, CGFloat, CGFloat))
        -> (w: Int, h: Int, px: [UInt8],
            rows: [(circle: Double, diam: Double,
                    text: Double, cx: Double,
                    cy: Double, r: Double)])? {
        guard let s = bandScan(doc: doc,
              code: code, bg: bg,
              minRunFrac: 0.25)
        else { return nil }
        let w = s.w, px = s.px
        func ink(_ x: Int, _ y: Int) -> Bool {
            let o = (y * w + x) * 4
            return max(
                abs(CGFloat(px[o]) / 255 - bg.0),
                abs(CGFloat(px[o + 1]) / 255
                    - bg.1),
                abs(CGFloat(px[o + 2]) / 255
                    - bg.2)) > 0.08
        }
        var groups: [(Int, Int)] = []
        var cur: (Int, Int)? = nil
        var gap = 0
        for y in (s.bottomPx + 1)..<s.h {
            var has = false
            for x in s.leftPx...s.rightPx
            where ink(x, y) {
                has = true
                break
            }
            if has {
                cur = cur.map { ($0.0, y) }
                    ?? (y, y)
                gap = 0
            } else if cur != nil {
                gap += 1
                if gap > 3 {
                    groups.append(cur!)
                    cur = nil
                    gap = 0
                }
            }
        }
        if let cur { groups.append(cur) }
        let minH = Int(0.02 * Double(w))
        var rows: [(circle: Double, diam: Double,
                    text: Double, cx: Double,
                    cy: Double, r: Double)] = []
        for g in groups
        where g.1 - g.0 + 1 >= minH {
            var proj = [Bool](repeating: false,
                              count: w)
            for y in g.0...g.1 {
                for x in s.leftPx...s.rightPx
                where ink(x, y) { proj[x] = true }
            }
            guard let c0 = (s.leftPx...s.rightPx)
                .first(where: { proj[$0] })
            else { continue }
            let off = c0 - s.leftPx
            guard off >= Int(0.010 * Double(w)),
                  off <= Int(0.065 * Double(w))
            else { continue }
            var empty = 0
            var t0: Int? = nil
            var gapStart = 0
            for x in c0...s.rightPx {
                if proj[x] {
                    if empty
                        >= Int(0.010 * Double(w)) {
                        t0 = x
                        gapStart = x - empty
                        break
                    }
                    empty = 0
                } else { empty += 1 }
            }
            guard let t0,
                  gapStart - c0
                      <= Int(0.075 * Double(w))
            else { continue }
            var cy0 = Int.max, cy1 = Int.min
            for y in g.0...g.1 {
                for x in c0..<gapStart
                where ink(x, y) {
                    cy0 = min(cy0, y)
                    cy1 = max(cy1, y)
                    break
                }
            }
            guard cy1 >= cy0 else { continue }
            let cw = gapStart - c0
            rows.append((
                circle: Double(c0) / Double(w),
                diam: Double(cw) / Double(w),
                text: Double(t0) / Double(w),
                cx: Double(c0) + Double(cw) / 2,
                cy: Double(cy0 + cy1) / 2,
                r: Double(cw) / 2))
        }
        return (s.w, s.h, s.px, rows)
    }

    /// 首个待办行圆径分数（pdf_todo_geo /
    /// pdf_draw_todo_geo 圆径断言取数面：与
    /// todoRowFrame 同行同式，量不到回 nil
    /// 由消费面落红）。
    static func todoRowDiameter(
        doc: PDFDocument,
        bg: (CGFloat, CGFloat, CGFloat),
        code: (CGFloat, CGFloat, CGFloat))
        -> Double? {
        todoRowBoxes(doc: doc, bg: bg,
            code: code)?.rows.first?.diam
    }

    /// 待办圆内像素判读（fix_export_todo_
    /// check_20261205）：几何夹具打印产物逐
    /// 待办行采样圆内盘（半径 0.30×径、避描
    /// 边环）——已办（盘内 accent 过半）行内
    /// 须检出近白像素（白勾笔画；旧绘画序下
    /// 圆盖勾、近白恒 0 即本项红）；未办行盘
    /// 内 accent 像素须为 0（空心守恒、误填
    /// 充即红）。行缺失/无产物分立落红、不
    /// 冒充通过。
    static func pdfTodoPixelChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let accent = todoAccentExpect(),
              let scan = todoRowBoxes(doc: doc,
                  bg: bg, code: code),
              !scan.rows.isEmpty
        else {
            ck("pdf_todo_checked_glyph", false,
               "no-rows")
            ck("pdf_todo_unchecked_hollow", false,
               "no-rows")
            DiagLog.shared.log(.error,
                "EXPORT pdf todopix rows=none")
            return
        }
        let w = scan.w, px = scan.px
        func chan(_ x: Int, _ y: Int)
            -> (CGFloat, CGFloat, CGFloat) {
            let o = (y * w + x) * 4
            return (CGFloat(px[o]) / 255,
                    CGFloat(px[o + 1]) / 255,
                    CGFloat(px[o + 2]) / 255)
        }
        func near(_ c: (CGFloat, CGFloat, CGFloat),
                  _ t: (CGFloat, CGFloat, CGFloat),
                  _ tol: CGFloat) -> Bool {
            max(abs(c.0 - t.0), abs(c.1 - t.1),
                abs(c.2 - t.2)) <= tol
        }
        var filled: (white: Int, total: Int)? = nil
        var hollow: (accent: Int, total: Int)? = nil
        for row in scan.rows {
            let rIn = 0.30 * (row.r * 2)
            var white = 0, acc = 0, total = 0
            let x0 = Int((row.cx - rIn).rounded())
            let x1 = Int((row.cx + rIn).rounded())
            let y0 = Int((row.cy - rIn).rounded())
            let y1 = Int((row.cy + rIn).rounded())
            for y in max(0, y0)...min(scan.h - 1, y1) {
                for x in max(0, x0)...min(w - 1, x1) {
                    let dx = Double(x) - row.cx
                    let dy = Double(y) - row.cy
                    guard dx * dx + dy * dy
                            <= rIn * rIn
                    else { continue }
                    total += 1
                    let c = chan(x, y)
                    if min(c.0, c.1, c.2) >= 0.93 {
                        white += 1
                    }
                    if near(c, accent, 0.08) {
                        acc += 1
                    }
                }
            }
            // 行分类按盘内 accent 占比（圆心单
            // 像素采样会被勾笔画命中误判）：填
            // 实行 = accent 过半（勾笔画占少数），
            // 空心行 = accent 近零。
            if total > 0, acc * 2 >= total {
                if filled == nil {
                    filled = (white, total)
                }
            } else if total > 0, acc == 0 {
                if hollow == nil {
                    hollow = (acc, total)
                }
            }
        }
        let okGlyph = (filled?.white ?? 0) >= 8
        ck("pdf_todo_checked_glyph", okGlyph,
           filled.map { "white=\($0.white)" }
               ?? "no-filled-row")
        let okHollow = hollow.map {
            $0.accent == 0
        } ?? false
        ck("pdf_todo_unchecked_hollow", okHollow,
           hollow.map { "accent=\($0.accent)" }
               ?? "no-hollow-row")
        DiagLog.shared.log(
            okGlyph && okHollow ? .info : .error,
            "EXPORT pdf todopix filledWhite="
                + "\(filled?.white ?? -1)"
                + " hollowAccent="
                + "\(hollow?.accent ?? -1)")
    }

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
        let zoneB = Int(0.20 * Double(h))
        let back = bbox(0...Int(0.30 * Double(w)),
                        0...zoneB)
        let more = bbox(Int(0.70 * Double(w))...(w - 1),
                        0...zoneB)
        // 头像：中区逐行墨迹首组（空行 >3 断组）。
        var avBox: (Int, Int, Int, Int)? = nil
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
                avBox = bbox(xa...xb, g.0...g.1)
            }
        }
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
                    + " avatar=%.3f",
                    backL, moreR, btnD, avD))
    }
}
#endif
