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
// HTML 几何判读（htmlBgFillChecks/htmlGeoChecks）
// + ProbeHtmlMeasurer 自 MomentBridgeExportProbe.swift
// 随 SZ216 体量锁零豁免迁入本册（同为量测判读面）。
import Foundation
import PDFKit
import UIKit
import WebKit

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
        // 行分组认期望行高派生单点（线
        // CS-①，见 todoRowGroups）：墨行
        // 阵列以带底行为原点，分组坐标回
        // 偏至页坐标供投影消费。
        let baseY = s.bottomPx + 1
        var inkRows: [Bool] = []
        for y in baseY..<s.h {
            var has = false
            for x in s.leftPx...s.rightPx
            where ink(x, y) {
                has = true
                break
            }
            inkRows.append(has)
        }
        let expectH = Int(todoDiamExpect()
            * Double(w))
        let groups = todoRowGroups(
            inkRows: inkRows, expectH: expectH)
            .map { ($0.0 + baseY, $0.1 + baseY) }
        var rows: [(circle: Double, diam: Double,
                    text: Double, cx: Double,
                    cy: Double, r: Double)] = []
        for g in groups {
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
        if rows.isEmpty { rows = todoRowsByWindowScan(w: w, h: s.h, px: px, leftPx: s.leftPx, rightPx: s.rightPx, baseY: baseY, bg: bg) }
        if rows.isEmpty { rows = todoRowsByTextAnchor(doc: doc, w: w, h: s.h, px: px, leftPx: s.leftPx, bg: bg) }
        return (s.w, s.h, s.px, rows)
    }

    /// 首个待办行圆径分数（与 todoRowFrame 同行同式）。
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
        // 分组机制自检先行（线 CS-①）。
        ck("pdf_todo_grouping_selfcheck",
           todoGroupingSelfCheck(),
           "merge/split/apart")
        // 带区选段自检（线 CS-①b）。
        ck("pdf_todo_band_selfcheck",
           bandRegionSelfCheck(),
           "seg/widest/nil")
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

}

extension BridgeExportProbe {
    /// HTML 几何判读（fix_pdf_bgcanvas）：两份
    /// 短篇文档（平色/背景图）在 612×1000 高视
    /// 口 WebView 中实测——包装层高须及视口高
    /// （屏面绘画域 = 视口）、背景层须与包装层
    /// 同盒（贴顶、全高）。量测自带上限、超时
    /// 以空读数落红不挂起（定因 C9）。
    static func htmlBgFillChecks(
        htmlColor: String, htmlImage: String,
        ck: @escaping (String, Bool, String) -> Void,
        done: @escaping () -> Void) {
        let m1 = ProbeHtmlMeasurer()
        m1.measure(html: htmlColor) { v in
            let innerH = v["innerH"] ?? 0
            let pageH = v["pageH"] ?? 0
            let okC = innerH > 0
                && pageH >= innerH - 1
            ck("html_bgfill_color", okC,
               "pageH=\(Int(pageH.rounded()))"
                   + " innerH="
                   + "\(Int(innerH.rounded()))")
            let m2 = ProbeHtmlMeasurer()
            m2.measure(html: htmlImage) { v2 in
                let innerH2 = v2["innerH"] ?? 0
                let pageH2 = v2["pageH"] ?? 0
                let bgH = v2["bgH"] ?? 0
                let bgTop = v2["bgTop"] ?? -1
                let pageTop = v2["pageTop"] ?? 0
                let hasBg = v2["hasBg"] ?? 0
                let okI = hasBg == 1
                    && pageH2 >= innerH2 - 1
                    && bgH >= pageH2 - 1
                    && bgTop <= pageTop + 1
                ck("html_bgfill_image", okI,
                   "bgH=\(Int(bgH.rounded()))"
                       + " pageH="
                       + "\(Int(pageH2.rounded()))")
                DiagLog.shared.log(
                    okC && okI ? .info : .error,
                    "EXPORT html bgfill color="
                        + "\(Int(pageH.rounded()))/"
                        + "\(Int(innerH.rounded()))"
                        + " image="
                        + "\(Int(bgH.rounded()))/"
                        + "\(Int(pageH2.rounded()))")
                done()
            }
        }
    }
}

extension BridgeExportProbe {
    /// HTML 内容几何判读（fix_pdf_content_
    /// inset 立、fix_export_fidelity_full_
    /// 20261205 判据改判）：屏面 JS rect 直
    /// 读——单栏标记带（pre）左缘/宽比对账
    /// 编辑页比例规格（内缩 16/393 ≈ 0.041、
    /// 列宽比 361/393 ≈ 0.919）、页眉返回钮
    /// 左缘同带、双栏左缘/净距分数（28/393
    /// ≈ 0.071）/等宽、负对照须被量出（左
    /// 缘 ≥0.20）。改判血统（R51）：旧带按
    /// 612 量测宽的绝对 px 账推导（内缩
    /// 16/612 ≈ 0.026、列宽 0.948、间隙
    /// 20–28px）——量测宽即分母、与被测面
    /// 同谋，编辑页比例制下同批退役。读数
    /// 入 detail 与 Diag（EXPORT html
    /// geoband）。
    static func htmlGeoChecks(
        htmlSingle: String, htmlColumns: String,
        htmlNarrow: String,
        ck: @escaping (String, Bool, String)
            -> Void,
        done: @escaping () -> Void) {
        let m1 = ProbeGeoMeasurer()
        m1.measure(html: htmlSingle) { v in
            let vw = v["vw"] ?? 0
            let preL = (v["preL"] ?? -1)
            let preW = v["preW"] ?? 0
            let backL = (v["backL"] ?? -1)
            let lFrac = vw > 0 ? preL / vw : -1
            let wFrac = vw > 0 ? preW / vw : 0
            let bFrac = vw > 0 ? backL / vw : -1
            let okBand = lFrac >= 0.031
                && lFrac <= 0.051
                && wFrac >= 0.899 && wFrac <= 0.939
            ck("html_geo_band", okBand,
               String(format: "l=%.3f w=%.3f",
                      lFrac, wFrac))
            let okChrome = bFrac >= 0.031
                && bFrac <= 0.051
            ck("html_geo_chrome", okChrome,
               String(format: "back=%.3f", bFrac))
            DiagLog.shared.log(
                okBand && okChrome ? .info : .error,
                "EXPORT html geoband single "
                    + String(format:
                        "l=%.3f w=%.3f back=%.3f",
                        lFrac, wFrac, bFrac))
            // 圆角占比锁（fix_pdf_card_corners_20261219）：半径/卡宽
            // 认编辑页 393 占比（22/361、18/361），px 旧形减半判红。
            let (itcR, coR, preR) = (v["itcR"] ?? -1, v["coR"] ?? -1, v["preR"] ?? -1)
            let okCorner = abs(itcR - 0.0609) <= 0.006 && abs(coR - 0.0499) <= 0.006 && abs(preR - 0.0499) <= 0.006
            let cornerMsg = String(format: "itc=%.4f co=%.4f pre=%.4f", itcR, coR, preR)
            ck("html_corner_radius", okCorner, cornerMsg)
            DiagLog.shared.log(okCorner ? .info : .error, "EXPORT html corner radius " + cornerMsg)
            htmlTodoGeoChecks(values: v, ck: ck)
            let m2 = ProbeGeoMeasurer()
            m2.measure(html: htmlColumns) { v2 in
                let vw2 = v2["vw"] ?? 0
                let c1L = (v2["col1L"] ?? -1)
                let c1W = v2["col1W"] ?? 0
                let c2L = (v2["col2L"] ?? -1)
                let c2W = v2["col2W"] ?? 0
                let cFrac = vw2 > 0
                    ? c1L / vw2 : -1
                let gap = c2L - (c1L + c1W)
                let gapFrac = vw2 > 0
                    ? gap / vw2 : -1
                let okCols = cFrac >= 0.031
                    && cFrac <= 0.051
                    && gapFrac >= 0.061
                    && gapFrac <= 0.081
                    && abs(c1W - c2W) <= 3
                ck("html_geo_columns", okCols,
                   String(format:
                       "l=%.3f gap=%.1f w1=%.0f"
                       + " w2=%.0f",
                       cFrac, gap, c1W, c2W))
                DiagLog.shared.log(
                    okCols ? .info : .error,
                    "EXPORT html geoband cols "
                        + String(format:
                            "l=%.3f gap=%.1f",
                            cFrac, gap))
                let m3 = ProbeGeoMeasurer()
                m3.measure(html: htmlNarrow) { v3 in
                    let vw3 = v3["vw"] ?? 0
                    let nL = (v3["preL"] ?? -1)
                    let nFrac = vw3 > 0
                        ? nL / vw3 : -1
                    let seen = nFrac >= 0.20
                    ck("html_geo_narrow_control",
                       seen,
                       String(format:
                           "l=%.3f", nFrac))
                    DiagLog.shared.log(
                        seen ? .info : .error,
                        "EXPORT html geoband narrow "
                            + String(format:
                                "l=%.3f", nFrac))
                    done()
                }
            }
        }
    }
}

extension BridgeExportProbe {
    /// bandScan 同趟像素面上，带底行下首个合勾选签名的行组 →（圆左缘，文起点，带左缘）页宽分数。
    /// 签名 = 首墨相对带左偏移 ∈ [0.010, 0.065]（比例制下 = (8k + (44k − dk)/2)/612 ≈ 0.048；
    /// 旧带 [0.010, 0.045] 按未比例化值推导、改判同批放宽）∧ 首墨簇宽 ≤0.075（圆径分数 =
    /// d/393 ≈ 0.056 + 描边；旧 0.055 同因改判）∧ 簇后空缺 ≥0.010 后再起墨（文起点）；
    /// 段落行首墨贴带左或无此空缺 → 不成行。
    static func todoRowFrame(
        doc: PDFDocument,
        bg: (CGFloat, CGFloat, CGFloat),
        code: (CGFloat, CGFloat, CGFloat))
        -> (circle: Double, text: Double,
            bandLeft: Double)? {
        if let boxes = todoRowBoxes(doc: doc, bg: bg, code: code),
           let first = boxes.rows.first,
           let s0 = bandScan(doc: doc, code: code, bg: bg, minRunFrac: 0.25) {
            return (first.circle, first.text, Double(s0.leftPx) / Double(s0.w))
        }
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
        // 行分组与 todoRowBoxes 同单点（线
        // CS-①，见 todoRowGroups）。
        let baseY = s.bottomPx + 1
        var inkRows: [Bool] = []
        for y in baseY..<s.h {
            var has = false
            for x in s.leftPx...s.rightPx
            where ink(x, y) {
                has = true
                break
            }
            inkRows.append(has)
        }
        let expectH = Int(todoDiamExpect()
            * Double(w))
        let groups = todoRowGroups(
            inkRows: inkRows, expectH: expectH)
            .map { ($0.0 + baseY, $0.1 + baseY) }
        // 逐组守卫诊断（线 CS-①）：no-row
        // 时逐守卫记断点（组界/off/圆宽/
        // t0），使签名拒行可判读而非盲调
        // 阈值（50809493465 groups=1 仍
        // no-row 实证）。
        var gdiag: [String] = []
        for g in groups {
            var proj = [Bool](repeating: false,
                              count: w)
            for y in g.0...g.1 {
                for x in s.leftPx...s.rightPx
                where ink(x, y) { proj[x] = true }
            }
            guard let c0 = (s.leftPx...s.rightPx)
                .first(where: { proj[$0] })
            else {
                gdiag.append(
                    "g\(g.0)-\(g.1):noink")
                continue
            }
            let off = c0 - s.leftPx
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
            gdiag.append(
                "g\(g.0)-\(g.1):off=\(off)"
                + " cw=\(t0 == nil ? -1 : gapStart - c0)"
                + " t0=\(t0 ?? -1)")
            guard off >= Int(0.010 * Double(w)),
                  off <= Int(0.065 * Double(w))
            else { continue }
            guard let t0,
                  gapStart - c0
                      <= Int(0.075 * Double(w))
            else { continue }
            return (Double(c0) / Double(w),
                    Double(t0) / Double(w),
                    Double(s.leftPx) / Double(w))
        }
        DiagLog.shared.log(.error,
            "EXPORT pdf todogeo groups="
                + "\(groups.count)"
                + " bandB=\(s.bottomPx)"
                + " page=\(w)x\(s.h)"
                + " bandL=\(s.leftPx)"
                + " expectH=\(expectH) "
                + gdiag.joined(separator: " "))
        return nil
    }

    /// 待办两点期望（fix_export_todo_inset 立、fix_export_fidelity_full_20261205 改判）：
    /// 期望 = 编辑页宽比例绝对值——圆左 = (16 + 8 + (44 − D)/2)/393、文 = 78/393
    /// （D = 编辑页派生 min(title2 22, 30)、编辑页刻度）。改判血统（R51）：旧式以实测
    /// 带左为锚按打印管线基准（76.4724 CSS px / 61.35pt）缩放推导，其分母即 0.9.117
    /// 装机被用户判退的打印推导量尺（实测 t=0.180 在旧式下「达标」、编辑页同位 0.198
    /// 判不足）；新式分母换编辑页基准宽 393、两生成面同式，缩放由被测面自身比例制承担。
    /// 注：编辑页真值 78/393 = 0.198 系代码值（16 + 62）与用户截图逐像素量测（78.0pt）
    /// 双证；主线先前以视觉定位估得的 0.220 系量测误差、本批更正（报告 §二）。
    static func todoGeoExpect()
        -> (circle: Double, text: Double) {
        let d = Double(min(Marks.dynFont(
            size: 22, style: .title2)
            .pointSize, 30))
        let circle = (16 + 8 + (44 - d) / 2) / 393
        return (circle, 78 / 393)
    }

    /// 待办行几何判读（fix_export_todo_
    /// inset）：几何夹具产物上量圆左缘与
    /// 文起点对账 todoGeoExpect（容差
    /// ±0.011 覆盖栅格量化与字形左承口）；
    /// 双面共用（draw 分流名、期望同式）。
    /// 旧形态下两点差期望 0.02–0.07 必红。
    /// 圆径同趟入判（fix_export_print_
    /// scale_20261205，见函数内注）。
    static func pdfTodoGeoChecks(
        data: Data?, ctx: ExportContext,
        draw: Bool,
        ck: (String, Bool, String) -> Void) {
        let name = draw ? "pdf_draw_todo_geo"
            : "pdf_todo_geo"
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let f = todoRowFrame(doc: doc,
                  bg: bg, code: code)
        else {
            ck(name, false, "no-row")
            DiagLog.shared.log(.error, draw
                ? "EXPORT pdf draw todogeo row=none"
                : "EXPORT pdf todogeo row=none")
            return
        }
        let exp = todoGeoExpect()
        // 圆径断言（fix_export_print_scale_
        // 20261205 补齐量面）：此前两面只量圆
        // 左缘/文起点——圆在槽内居中、径缩水
        // 时左缘位移仅半个径差、藏在 ±0.011
        // 容差内（118 装机实测径 ×0.807 而本
        // 项绿），径量测自此入判据：期望 =
        // 编辑页比例 D/393、容差 ±0.006（径
        // 差 0.0111 的缺陷读数必在带外、栅格
        // 量化 ±2px≈0.003 在带内）。
        let dMeas = todoRowDiameter(doc: doc,
            bg: bg, code: code) ?? -1
        let dExp = todoDiamExpect()
        let ok = abs(f.circle - exp.circle)
                <= 0.011
            && abs(f.text - exp.text) <= 0.011
            && abs(dMeas - dExp) <= 0.006
        let detail = String(format:
            "c=%.3f t=%.3f expc=%.3f expt=%.3f"
            + " d=%.3f expd=%.3f",
            f.circle, f.text, exp.circle,
            exp.text, dMeas, dExp)
        ck(name, ok, detail)
        DiagLog.shared.log(ok ? .info : .error, draw
            ? "EXPORT pdf draw todogeo " + detail
            : "EXPORT pdf todogeo " + detail)
    }

    /// 自绘内容列几何判读（fix_export_geo_converge2 立、fix_export_fidelity_full_20261205
    /// 判据改判）：几何夹具（makeGeoContext 同面）经 PdfDrawMaker 直绘，代码带左缘/列宽
    /// 分数须与打印面同带（编辑页比例规格：内缩 16/393 ≈ 0.041、列宽 361/393 ≈ 0.919）。
    /// 改判血统（R51）：旧带 [0.082, 0.118]/[0.76, 0.84] 按 61.35 收敛规格（0.100/0.800）
    /// 推导、该量尺已随用户 2026-12-05 裁退役；新带 = 编辑页比例 ±0.010。分数同入
    /// detail 与 Diag 记行（EXPORT pdf draw geoband），量测器与打印面共用 codeBandFrame 单点。
    static func pdfDrawGeoBandChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let f = codeBandFrame(doc: doc,
                  code: code, bg: bg,
                  minRunFrac: 0.40)
        else {
            ck("pdf_draw_geo_band", false,
               "no-band")
            DiagLog.shared.log(.error,
                "EXPORT pdf draw geoband band=none")
            return
        }
        let width = f.right - f.left
        let okL = f.left >= 0.031
            && f.left <= 0.051
        let okW = width >= 0.899 && width <= 0.939
        let detail = String(format:
            "l=%.3f w=%.3f", f.left, width)
        ck("pdf_draw_geo_band", okL && okW,
           detail)
        DiagLog.shared.log(
            okL && okW ? .info : .error,
            "EXPORT pdf draw geoband " + detail)
    }

    /// 自绘内容几何负对照（fix_export_geo_
    /// converge2）：无代码块的同形夹具
    /// （makeDrawGeoControlContext）直绘产物
    /// 上，量测器须报无带——证带量测在自绘
    /// 面不虚报（页眉胶囊/头像等近色面不冒充
    /// 代码带）；量出带或无产物即本项红。仪
    /// 器对窄带偏移的灵敏度由打印面 pdf_geo_
    /// narrow_control 同器证明（codeBandFrame
    /// 共用单点），本项守虚报面。
    static func pdfDrawGeoControlChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS)
        else {
            ck("pdf_draw_geo_noband_control",
               false, "no-pdf")
            DiagLog.shared.log(.error,
                "EXPORT pdf draw geoband control"
                    + " no-pdf")
            return
        }
        let f = codeBandFrame(doc: doc,
            code: code, bg: bg, minRunFrac: 0.25)
        let clean = f == nil
        ck("pdf_draw_geo_noband_control", clean,
           clean ? "band=none" : "band=found")
        DiagLog.shared.log(
            clean ? .info : .error,
            "EXPORT pdf draw geoband control "
                + (clean ? "band=none"
                         : "band=found"))
    }
}

/// 探针 HTML 量测器（fix_pdf_bgcanvas）：离屏
/// 高视口 WebView 加载导出文档、导航完成落定
/// 一拍后经 JS 读包装层/背景层几何矩形。自持
/// （current）至回调单点收口；10s 超时以空读
/// 数收口——判读落红、不挂起探针链（红线 8）。
private final class ProbeHtmlMeasurer:
    NSObject, WKNavigationDelegate {
    static var current: ProbeHtmlMeasurer?
    private let webView: WKWebView
    private var onDone: (([String: Double]) -> Void)?
    private var fired = false

    override init() {
        webView = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 612, height: 1000))
        super.init()
        webView.navigationDelegate = self
    }

    func measure(
        html: String,
        done: @escaping ([String: Double]) -> Void) {
        onDone = done
        ProbeHtmlMeasurer.current = self
        webView.loadHTMLString(html, baseURL: nil)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 10) { [weak self] in
            self?.fire([:])
        }
    }

    private func fire(_ v: [String: Double]) {
        guard !fired else { return }
        fired = true
        if ProbeHtmlMeasurer.current === self {
            ProbeHtmlMeasurer.current = nil
        }
        onDone?(v)
        onDone = nil
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        // 落定轮询：didFinish 后布局可能未落定
        // （pageH=0 空读数假红实证 50509036855），
        // 有界重试至 pageH>0 再判读。
        poll(attempt: 0)
    }

    private func poll(attempt: Int) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3) { [weak self] in
            guard let self, !self.fired else { return }
            self.webView.evaluateJavaScript(
                "(function(){var p=document.querySelector('.moment-export-page');var b=document.querySelector('.export-bg');var pr=p?p.getBoundingClientRect():null;var br=b?b.getBoundingClientRect():null;return {innerH:window.innerHeight,pageTop:pr?pr.top:-1,pageH:pr?pr.height:0,bgTop:br?br.top:-1,bgH:br?br.height:0,hasBg:b?1:0}})()")
            { obj, _ in
                var out: [String: Double] = [:]
                if let d = obj as? [String: Any] {
                    for (k, val) in d {
                        out[k] = (val as? NSNumber)?
                            .doubleValue ?? -1
                    }
                }
                if (out["pageH"] ?? 0) > 0 || attempt >= 10 {
                    self.fire(out)
                } else {
                    self.poll(attempt: attempt + 1)
                }
            }
        }
    }

    func webView(_ wv: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        fire([:])
    }
}

/// 自绘内容几何 stage 编排（fix_export_geo_
/// converge2，与判读同居本册）：几何夹具与
/// 无带对照夹具各经 PdfDrawMaker 直绘一册
/// 串行续制；实例自持在制 Maker 与两项
/// once 守卫——每轮探针一实例，实制与看门
/// 狗 nil 兜底共用同一守卫（先到者落检查、
/// 后到者跳过），与主册各 stage 守卫同纪律。
final class DrawGeoStageRunner {
    private var maker: PdfDrawMaker?
    private var bandDone = false
    private var controlDone = false
    private var todoCtlDone = false

    func run(ck: @escaping (String, Bool, String) -> Void,
             progress: @escaping (String) -> Void,
             done: @escaping () -> Void) {
        let geoCtx = BridgeExportProbe
            .makeGeoContext()
        progress("draw-geo-band")
        let m1 = PdfDrawMaker()
        maker = m1
        m1.make(ctx: geoCtx,
                fileName:
                    "export-probe-draw-geo.pdf") {
            url in
            self.maker = nil
            self.bandOnce(
                data: url.flatMap {
                    try? Data(contentsOf: $0)
                }, ctx: geoCtx, ck: ck)
            let ctlCtx = BridgeExportProbe
                .makeDrawGeoControlContext()
            progress("draw-geo-control")
            let m2 = PdfDrawMaker()
            self.maker = m2
            m2.make(ctx: ctlCtx,
                    fileName:
                        "export-probe-draw-geoctl.pdf") {
                url2 in
                self.maker = nil
                self.controlOnce(
                    data: url2.flatMap {
                        try? Data(contentsOf: $0)
                    }, ctx: ctlCtx, ck: ck)
                // 待办负对照续制（fix_export_
                // todo_inset）：无待办几何夹具
                // 直绘一册、待办量测须报无行。
                let ntCtx = BridgeExportProbe
                    .makeGeoNoTodoContext()
                progress("draw-geo-notodo")
                let m3 = PdfDrawMaker()
                self.maker = m3
                m3.make(ctx: ntCtx,
                        fileName:
                            "export-probe-draw-geont.pdf") {
                    url3 in
                    self.maker = nil
                    self.todoControlOnce(
                        data: url3.flatMap {
                            try? Data(contentsOf: $0)
                        }, ctx: ntCtx, ck: ck)
                    done()
                }
            }
        }
    }

    /// 看门狗兜底：stage 未达/未完时以 nil
    /// 落两项红（已落不重落，守卫共用）。
    func failClosed(
        ck: (String, Bool, String) -> Void) {
        bandOnce(data: nil,
            ctx: BridgeExportProbe
                .makeGeoContext(), ck: ck)
        controlOnce(data: nil,
            ctx: BridgeExportProbe
                .makeDrawGeoControlContext(),
            ck: ck)
        todoControlOnce(data: nil,
            ctx: BridgeExportProbe
                .makeGeoNoTodoContext(),
            ck: ck)
    }

    private func bandOnce(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard !bandDone else { return }
        bandDone = true
        BridgeExportProbe.pdfDrawGeoBandChecks(
            data: data, ctx: ctx, ck: ck)
        BridgeExportProbe.pdfTodoGeoChecks(
            data: data, ctx: ctx, draw: true,
            ck: ck)
    }

    private func todoControlOnce(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard !todoCtlDone else { return }
        todoCtlDone = true
        BridgeExportProbe
            .pdfTodoGeoControlChecks(
                data: data, ctx: ctx, draw: true,
                ck: ck)
    }

    private func controlOnce(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard !controlDone else { return }
        controlDone = true
        BridgeExportProbe
            .pdfDrawGeoControlChecks(
                data: data, ctx: ctx, ck: ck)
    }
}

extension BridgeExportProbe {
    /// 叠字封面像素面（2026-12-31 307 真机
    /// 照片：文区叠进框、封面整面纯黑）：叠字
    /// 声明 + 纯红封面 data URI 经真 PdfMaker
    /// 打印链制 PDF，逐像素判红封面在位（上
    /// 半幅红像素占比）与白字落图下半——CSS
    /// 渐变 alpha 打印丢弃盖图/远程图未载两
    /// 失效形态在此同红，构造路径绿不算、认
    /// 真实打印产物像素。
    static func overlayProbeHtml() -> String {
        let decl = "[{\"version\":1,\"variants\":"
            + "[{\"layout\":\"overlay\"}]}]"
        let redImg = UIGraphicsImageRenderer(size: CGSize(width: 480, height: 200)).image { c in
            UIColor(red: 220/255, green: 30/255, blue: 40/255, alpha: 1).setFill()
            c.fill(CGRect(x: 0, y: 0, width: 480, height: 200)) } // 程序化红封面：手写 base64 已实证损坏
        let red = "data:image/png;base64," + (redImg.pngData()?.base64EncodedString() ?? "")
        let card = exportLinkCardHtmlStyled(
            isMusic: true,
            url: "https://music.example.com/s/1",
            metaTitle: "OverlayTitle",
            metaName: "", subtitle: "Singer",
            source: "ExampleMusic", metaType: "",
            cover: red, musicLabel: "Music",
            webLabel: "Web", cardLayoutsJson: decl)
        return "<!doctype html><html><head>"
            + "<meta charset=\"utf-8\"><style>"
            + ExportTheme.css
            + "</style></head><body>"
            + "<div class=\"moment-export-page\">"
            + "<main class=\"moment-export-shell\">"
            + "<div class=\"editor-body\">"
            + card
            + "</div></main></div></body></html>"
    }

    static func pdfOverlayCoverChecks(
        data: Data?,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let page = doc.page(at: 0)
        else {
            ck("pdf_overlay_cover_visible", false,
               "no-pdf")
            ck("pdf_overlay_text_on_cover", false,
               "no-pdf")
            return
        }
        let bounds = page.bounds(for: .mediaBox)
        let img = page.thumbnail(
            of: CGSize(width: max(bounds.width, 1),
                       height: max(bounds.height, 1)),
            for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img)
        else {
            ck("pdf_overlay_cover_visible", false,
               "no-render")
            ck("pdf_overlay_text_on_cover", false,
               "no-render")
            return
        }
        // 红像素包围盒：封面红 (220,30,40)
        // 渐变压暗后仍红主导；纯黑盖图时红盒
        // 为空。白字像素须落在红盒下半内。
        var minX = w, maxX = -1, minY = h, maxY = -1
        var red = 0
        for y in 0..<h {
            for x in 0..<w {
                let o = (y * w + x) * 4
                let r = Int(px[o]), g = Int(px[o + 1])
                let b = Int(px[o + 2])
                if r > 90, r > g * 2, r > b * 2 {
                    red += 1
                    minX = min(minX, x)
                    maxX = max(maxX, x)
                    minY = min(minY, y)
                    maxY = max(maxY, y)
                }
            }
        }
        let boxW = maxX - minX + 1
        let boxH = maxY - minY + 1
        let coverOK = maxX >= 0
            && boxW > w / 2 && boxH > 40
            && red * 2 > boxW * boxH / 2
        ck("pdf_overlay_cover_visible", coverOK,
           "red=\(red) box=\(boxW)x\(boxH)"
               + " page=\(w)x\(h)")
        var white = 0
        if maxX >= 0 {
            let y0 = minY + boxH / 2
            for y in y0...maxY {
                for x in minX...maxX {
                    let o = (y * w + x) * 4
                    if px[o] > 235, px[o + 1] > 235,
                       px[o + 2] > 235 {
                        white += 1
                    }
                }
            }
        }
        ck("pdf_overlay_text_on_cover",
           coverOK && white >= 20,
           "white=\(white)")
        DiagLog.shared.log(
            coverOK && white >= 20 ? .info : .error,
            "EXPORT pdf overlay red=\(red)"
                + " white=\(white)"
                + " src=export-probe")
    }
}
#endif
