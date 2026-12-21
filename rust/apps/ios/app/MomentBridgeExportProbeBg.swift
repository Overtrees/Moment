// Bridge 测试面隔离（波次 2）：仅 MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/桥验证包经 build-app2.sh 环境变量开启）；生产包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·PDF 背景覆盖面断言（自 Moment-BridgeExportProbePdf.swift 按作用拆分迁出）：
// 背景图高夹具第三制、短篇四形态、合并尾部三面的页底/右缘像素采样判读 + 文档框自扫定界
// （DocFrame）+ 刺激自检——与 PDF 判读段同纪律（夹具正文不出桥、不写库）。迁出动因：
// 0.9.114 合流后 ProbePdf 破 SZ216 体量锁，背景覆盖面自成一册；跨文件共用面（docFrame/
// frameMatch/compositeExpect/matchRatio 与ProbePdf 侧 rgbaPixels/parseCSSColor）随迁
// 改 internal（extension 同体、private 文件作用域不跨文件）。fix_pdf_content_inset
// 续入：内容列标记带量测（codeBandFrame /pdfGeoBandChecks / 加宽负对照）与 HTML
// 内容几何量测器 ProbeGeoMeasurer（自
// Probe 本体迁入、本册为探针量测共用面）。
import Foundation
import PDFKit
import UIKit
import WebKit

extension BridgeExportProbe {
    // ── PDF 背景覆盖面断言（fix_pdf_bg_fullpage）──
    // 背景图 + 高内容夹具第三制：制成/单页 + 页
    // 底三行与右缘一列的像素采样对账合成期望色
    // （图色 ×(1−veil) + 面纱色 ×veil，输入全取
    // 夹具上下文落值）。采样点取 5×5  patch 均
    // 值（字形笔画稀释）、逐点容差 0.10、行列多
    // 数（≥65%）判覆盖——旧形态（fixed 层只盖
    // 首段 + 右缘窄边）下页底/右缘采样恒落在平
    // 色底上、两项必红；修复后背景层贴页面包装
    // 层全幅全高、采样全中。无 PDF 数据时三项
    // 全落 no-pdf 红（不掩盖）。
    // 采样框改判（fix_pdf_bgimg_probe_caliber，
    // 2026-12-04 小样包装机判读）：初版以 PDF
    // 页框分数取点（页底 = 页框 0.90..0.98）——
    // PdfMaker 拼接几何下页框总高 = 纸面高 ×
    // 格式化器页数、打印布局高与屏面实测高不
    // 等，文档绘画范围只是页框的一部分，页尾
    // 未绘画带（渲染呈白）使页底/右缘采样恒落
    // 带外、与负对照同灭（量测框之病、非产品
    // 未覆盖——同日用户真机实篇重导已证背景全
    // 页覆盖）。改判：采样框由渲染像素面自身
    // 定界（DocFrame 底缘/右缘扫描），采样点
    // 一律落在文档绘画范围内，判据意图（底带
    // 与右列须为合成色）不变。
    static func pdfBgTallContentChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        bgStimulusCheck(ck: ck)
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_bgimg_made",
                         "pdf_bgimg_cover_bottom",
                         "pdf_bgimg_cover_right",
                         "pdf_bgimg_paper_frame"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        let pageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_bgimg_made",
           data.count > 1000 && doc.pageCount == 1,
           "bytes=\(data.count) pages=\(doc.pageCount)"
               + " pageH=\(Int(pageH.rounded()))")
        guard let veil = parseCSSColor(ctx.bgVeilCSS)
        else {
            ck("pdf_bgimg_cover_bottom", false,
               "no-expect")
            ck("pdf_bgimg_cover_right", false,
               "no-expect")
            ck("pdf_bgimg_paper_frame", false,
               "no-expect")
            return
        }
        let expect = compositeExpect(veil: veil,
            alpha: ctx.bgVeilAlpha)
        guard let frame = docFrame(doc: doc) else {
            ck("pdf_bgimg_cover_bottom", false,
               "no-frame")
            ck("pdf_bgimg_cover_right", false,
               "no-frame")
            ck("pdf_bgimg_paper_frame", false,
               "no-frame")
            return
        }
        let bottom = frameMatch(frame,
            expect: expect, tol: 0.10,
            points: frame.bottomPoints())
        let right = frameMatch(frame,
            expect: expect, tol: 0.10,
            points: frame.rightPoints())
        // 覆盖判读记行（红线第 9 条）：命中比即断
        // 点读数——底/右两面哪面未覆盖靠此分流；
        // edge = 文档底缘占页框高比（拼接几何读
        // 数、<1 即页尾有未绘画带）。
        DiagLog.shared.log(
            bottom.0 * 20 >= bottom.1 * 13
                && right.0 * 20 >= right.1 * 13
                ? .info : .error,
            "EXPORT pdf bgcover bottom="
                + "\(bottom.0)/\(bottom.1)"
                + " right="
                + "\(right.0)/\(right.1)"
                + " edge="
                + String(format: "%.2f",
                         frame.edgeFrac))
        ck("pdf_bgimg_cover_bottom",
           bottom.0 * 20 >= bottom.1 * 13,
           "match=\(bottom.0)/\(bottom.1) edge="
               + String(format: "%.2f",
                        frame.edgeFrac))
        ck("pdf_bgimg_cover_right",
           right.0 * 20 >= right.1 * 13,
           "match=\(right.0)/\(right.1) redge="
               + String(format: "%.2f",
                        frame.rightFrac))
        // 纸面框（fix_pdf_side_white）：同册另以
        // 纸面四边判全幅——文档框采样看不见纸面
        // 级内缩，本项补之。
        pdfPaperFrameCheck(data: data,
            expect: expect,
            name: "pdf_bgimg_paper_frame",
            tag: "bgimg", ck: ck)
    }

    /// 背景夹具刺激自检（fix_pdf_bgimg_probe_
    /// caliber）：夹具图在探针内自解码——尺寸
    /// （240×80）与中心/四角像素须与 bgImgRGB
    /// 同值（容差 0.02）。初版夹具 base64 在源
    /// 码中被截断（IDAT 声明 243B 仅存 175B、
    /// zlib 流不完整、本机解码实证），图在导
    /// 出文档中根本无法成像、覆盖检查全灭曾被
    /// 误读为产品未覆盖——刺激完整性自此独立
    /// 成项、坏刺激落本项红、不与覆盖红混账。
    /// 解码走 MediaDecode 单点（MS205 解码普
    /// 查口径：探针不私自直解）。
    private static func bgStimulusCheck(
        ck: (String, Bool, String) -> Void) {
        let prefix = "data:image/png;base64,"
        guard bgPngDataURL.hasPrefix(prefix),
              let data = Data(base64Encoded:
                  String(bgPngDataURL.dropFirst(
                      prefix.count))),
              let img = MediaDecode.decode(data,
                  maxPixel: nil),
              let (w, h, px) = rgbaPixels(img)
        else {
            ck("pdf_bgimg_stimulus", false,
               "undecodable")
            return
        }
        let probes = [(w / 2, h / 2), (4, 4),
                      (w - 5, 4), (4, h - 5),
                      (w - 5, h - 5)]
        var worst: CGFloat = 0
        for (x, y) in probes {
            guard let s = patchSamplePx(px, w, h,
                cx: x, cy: y) else { continue }
            worst = max(worst,
                abs(s.0 - bgImgRGB.0),
                abs(s.1 - bgImgRGB.1),
                abs(s.2 - bgImgRGB.2))
        }
        ck("pdf_bgimg_stimulus",
           w == 240 && h == 80 && worst <= 0.02,
           "size=\(w)x\(h) worst="
               + String(format: "%.3f", worst))
    }

    /// 文档绘画框（fix_pdf_bgimg_probe_caliber）：
    /// 首页渲染一次、由像素面自身定出文档绘画
    /// 范围——底缘 = 自底向上首个绘画行（行内
    /// 绘画列占比 ≥1/2），右缘 = 底带行段内最
    /// 右绘画列。未绘画区在 PDFKit 渲染中呈纯
    /// 白（任一通道 <243 即绘画：平色底 #dae3f0
    /// 三通道 218/227/240 皆达标、合成色更深）。
    /// 底缘须 > 页高 1/4 才成框（全白/近全白页
    /// 回 nil、消费面落 no-frame 红不冒充）。
    struct DocFrame {
        let w: Int
        let h: Int
        let px: [UInt8]
        let bottomEdge: Int
        let rightEdge: Int
        var edgeFrac: Double {
            Double(bottomEdge + 1) / Double(h)
        }
        var rightFrac: Double {
            Double(rightEdge + 1) / Double(w)
        }
        /// 页底三行 × 十二列（文档框内相对底缘
        /// 0.90/0.94/0.98、横向 0.04..0.96）。
        func bottomPoints() -> [(Int, Int)] {
            let rows = [0.90, 0.94, 0.98].map {
                Int($0 * Double(bottomEdge))
            }
            let cols = (0..<12).map {
                Int((0.04 + 0.92 * Double($0) / 11)
                    * Double(w))
            }
            return rows.flatMap { y in
                cols.map { x in (x, y) }
            }
        }
        /// 右缘一列 × 十二行（右缘内缩 4px、纵
        /// 向文档框 0.15..0.95）。
        func rightPoints() -> [(Int, Int)] {
            let x = max(0, rightEdge - 4)
            return (0..<12).map { i in
                (x, Int((0.15 + 0.80 * Double(i) / 11)
                    * Double(bottomEdge)))
            }
        }
    }

    static func docFrame(
        doc: PDFDocument) -> DocFrame? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img) else {
            return nil
        }
        func painted(_ x: Int, _ y: Int) -> Bool {
            let off = (y * w + x) * 4
            return px[off] < 243
                || px[off + 1] < 243
                || px[off + 2] < 243
        }
        var edge: Int? = nil
        var y = h - 1
        while y >= 0 {
            var hit = 0, tot = 0
            var x = 0
            while x < w {
                tot += 1
                if painted(x, y) { hit += 1 }
                x += 8
            }
            if tot > 0, hit * 2 >= tot {
                edge = y
                break
            }
            y -= 1
        }
        guard let bottomEdge = edge,
              bottomEdge > h / 4 else { return nil }
        var right = 0
        var ry = bottomEdge / 2
        while ry <= bottomEdge {
            var x = w - 1
            while x >= 0, !painted(x, ry) { x -= 2 }
            right = max(right, x)
            ry += 16
        }
        return DocFrame(w: w, h: h, px: px,
                        bottomEdge: bottomEdge,
                        rightEdge: right)
    }

    /// 文档框内采样命中比：逐点 5×5 patch 均
    /// 值与期望色逐通道比（容差 tol），回（命
    /// 中数， 总点数）。
    static func frameMatch(
        _ f: DocFrame,
        expect: (CGFloat, CGFloat, CGFloat),
        tol: CGFloat,
        points: [(Int, Int)]) -> (Int, Int) {
        var matched = 0
        for (cx, cy) in points {
            guard let s = patchSamplePx(f.px, f.w,
                f.h, cx: cx, cy: cy)
            else { continue }
            if abs(s.0 - expect.0) <= tol
                && abs(s.1 - expect.1) <= tol
                && abs(s.2 - expect.2) <= tol {
                matched += 1
            }
        }
        return (matched, points.count)
    }

    /// 纸面框（fix_pdf_side_white）：以期望背
    /// 景色在页框渲染上逐边定界——四边分数 =
    /// 背景绘画抵达纸面左/右/上/下边的分数
    /// （背景本体色 patch 逐点比对、边 = 自该
    /// 侧起首个命中占比 ≥1/2 的列/行）。Doc-
    /// Frame 按「任何绘画」定界且只及底/右——
    /// 纸面级横向内缩（@page 边距类成因）在其
    /// 框外不可见，本框按背景本体色四边全扫
    /// 补此盲区（用户 2026-12-04 令：覆盖不全
    /// 就加）。框跨度 ≤1/4 页宽/高回 nil。
    static func paperFrame(
        doc: PDFDocument,
        expect: (CGFloat, CGFloat, CGFloat),
        tol: CGFloat)
        -> (left: Double, right: Double,
            top: Double, bottom: Double)? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size,
            for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img)
        else { return nil }
        func hit(_ x: Int, _ y: Int) -> Bool {
            guard let s = patchSamplePx(px, w, h,
                cx: x, cy: y) else { return false }
            return abs(s.0 - expect.0) <= tol
                && abs(s.1 - expect.1) <= tol
                && abs(s.2 - expect.2) <= tol
        }
        func colEdge(fromLeft: Bool) -> Int? {
            var x = fromLeft ? 2 : w - 3
            while x >= 0, x < w {
                var hitN = 0, tot = 0
                var y = 2
                while y < h {
                    tot += 1
                    if hit(x, y) { hitN += 1 }
                    y += 16
                }
                if tot > 0, hitN * 2 >= tot {
                    return x
                }
                x += fromLeft ? 1 : -1
            }
            return nil
        }
        func rowEdge(fromTop: Bool) -> Int? {
            var y = fromTop ? 2 : h - 3
            while y >= 0, y < h {
                var hitN = 0, tot = 0
                var x = 2
                while x < w {
                    tot += 1
                    if hit(x, y) { hitN += 1 }
                    x += 16
                }
                if tot > 0, hitN * 2 >= tot {
                    return y
                }
                y += fromTop ? 1 : -1
            }
            return nil
        }
        guard let l = colEdge(fromLeft: true),
              let r = colEdge(fromLeft: false),
              let t = rowEdge(fromTop: true),
              let b = rowEdge(fromTop: false),
              r - l > w / 4, b - t > h / 4
        else { return nil }
        return (Double(l) / Double(w),
                Double(r + 1) / Double(w),
                Double(t) / Double(h),
                Double(b + 1) / Double(h))
    }

    /// 纸面框检查（fix_pdf_side_white）：四边
    /// 分数以 3 位小数入 detail 与 Diag 记行
    /// （EXPORT pdf paperframe）——判读口径：
    /// 背景绘画须抵达纸面四边（左/上 ≤0.010、
    /// 右/下 ≥0.990）；任一侧内缩（纸面白边）
    /// 即红、分数点名内缩量。
    static func pdfPaperFrameCheck(
        data: Data?,
        expect: (CGFloat, CGFloat, CGFloat),
        name: String, tag: String,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let f = paperFrame(doc: doc,
                  expect: expect, tol: 0.10)
        else {
            ck(name, false, "no-frame")
            DiagLog.shared.log(.error,
                "EXPORT pdf paperframe \(tag)"
                    + " frame=none")
            return
        }
        let ok = f.left <= 0.010
            && f.right >= 0.990
            && f.top <= 0.010
            && f.bottom >= 0.990
        let detail = String(format:
            "l=%.3f r=%.3f t=%.3f b=%.3f",
            f.left, f.right, f.top, f.bottom)
        ck(name, ok, detail)
        DiagLog.shared.log(ok ? .info : .error,
            "EXPORT pdf paperframe \(tag) "
                + detail)
    }

    /// 纸面框负对照（fix_pdf_side_white 立、
    /// fix_export_geo_converge2 修判据）：人
    /// 造窄快照（body 底色压白 + 绘画层宽
    /// 80% 居中、两侧各约 10% 纸面带）经同一
    /// paperFrame 量测——左/右分数须落定量
    /// 带（左 ∈ [0.07, 0.13]、右 ∈ [0.87,
    /// 0.93]，即 80% 宽的构造期望 0.100/
    /// 0.900 ± 0.03）证量测面看得见纸面级
    /// 白边且读数合构造量。原判据（左 ≥0.05、
    /// 右 ≤0.95）从未被一次通过运行验证过：
    /// 原夹具只窄包装层、body 内联底色满纸
    /// 宽照画两侧带，对照自始不成立（0.9.115
    /// 装机 l=0.003 r=0.997)——本批随夹具修
    /// 正同批改判（R51 血统注记）；量不出或
    /// 出带即本项红（仪器盲区不许出厂）。
    static func pdfPaperNarrowControlChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let expect = parseCSSColor(
                  ctx.pageBgCSS),
              let f = paperFrame(doc: doc,
                  expect: expect, tol: 0.10)
        else {
            ck("pdf_paper_narrow_control", false,
               "no-frame")
            DiagLog.shared.log(.error,
                "EXPORT pdf paperframe narrow"
                    + " frame=none")
            return
        }
        let seen = f.left >= 0.07
            && f.left <= 0.13
            && f.right >= 0.87
            && f.right <= 0.93
        let detail = String(format:
            "l=%.3f r=%.3f", f.left, f.right)
        ck("pdf_paper_narrow_control", seen,
           detail)
        DiagLog.shared.log(seen ? .info : .error,
            "EXPORT pdf paperframe narrow "
                + detail)
    }

    /// 短篇背景矩阵判读（fix_pdf_bgcanvas）：
    /// 短内容 + 标准页框——页底带（三行 0.80/
    /// 0.90/0.98 × 12 列 patch 采样）须以有效
    /// 背景本体命中 ≥65%：色形态对账 ctx.
    /// pageBgCSS 落值、图形态对账面纱合成期望
    /// （与 bgTall 同式）。用户实报的短篇半白
    /// 在此无可藏——旧 pdf_bg_color 众数判读
    /// 不测页底，覆盖判读由本面接管（定因 C8/
    /// C9）。
    static func pdfBgShortChecks(
        data: Data?, ctx: ExportContext,
        variant: String,
        ck: (String, Bool, String) -> Void) {
        let made = "pdf_bgs_" + variant + "_made"
        let bottom = "pdf_bgs_" + variant
            + "_bottom"
        let paper = "pdf_bgs_" + variant
            + "_paper"
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            ck(made, false, "no-pdf")
            ck(bottom, false, "no-pdf")
            ck(paper, false, "no-pdf")
            DiagLog.shared.log(.error,
                "EXPORT pdf bgshort variant="
                    + "\(variant) made=0 bottom=-1/0")
            return
        }
        ck(made, data.count > 1000
               && doc.pageCount == 1,
           "bytes=\(data.count) pages="
               + "\(doc.pageCount)")
        let expect: (CGFloat, CGFloat, CGFloat)?
        if variant == "image" {
            expect = parseCSSColor(ctx.bgVeilCSS)
                .map {
                    compositeExpect(veil: $0,
                        alpha: ctx.bgVeilAlpha)
                }
        } else {
            expect = parseCSSColor(ctx.pageBgCSS)
        }
        guard let expect else {
            ck(bottom, false, "no-expect")
            ck(paper, false, "no-expect")
            return
        }
        let rows: [Double] = [0.80, 0.90, 0.98]
        let cols: [Double] = (0..<12).map {
            0.04 + 0.92 * Double($0) / 11
        }
        let m = matchRatio(doc: doc, expect: expect,
            tol: 0.10,
            points: rows.flatMap { y in
                cols.map { x in (x, y) }
            })
        if let m {
            ck(bottom, m.0 * 20 >= m.1 * 13,
               "match=\(m.0)/\(m.1)")
        } else {
            ck(bottom, false, "no-render")
        }
        DiagLog.shared.log(
            (m?.0 ?? 0) * 20 >= (m?.1 ?? 1) * 13
                ? .info : .error,
            "EXPORT pdf bgshort variant=\(variant)"
                + " made=1 bottom="
                + "\(m?.0 ?? -1)/\(m?.1 ?? 0)")
        // 纸面框（fix_pdf_side_white）：页底带采
        // 样以页框分数取点、纸面级横向内缩须另
        // 以四边分数判读，本项补之。
        pdfPaperFrameCheck(data: data,
            expect: expect, name: paper,
            tag: "bgs-" + variant, ck: ck)
    }

    /// 合并尾部判读（fix_pdf_bgcanvas）：两微
    /// 篇合并制 PDF——页底带须为末篇有效底色：
    /// section 只盖各自内容盒、尾段由合并包装
    /// 层绘画域承担；无合并绘画者时尾段露白即
    /// 此红（定因 C4）。
    static func pdfMergedBgChecks(
        data: Data?, lastBgCSS: String,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            ck("pdf_merged_made", false, "no-pdf")
            ck("pdf_merged_bottom", false, "no-pdf")
            DiagLog.shared.log(.error,
                "EXPORT pdf mergedbg made=0"
                    + " bottom=-1/0" + " src=export-probe")
            return
        }
        ck("pdf_merged_made",
           data.count > 1000 && doc.pageCount == 1,
           "bytes=\(data.count) pages="
               + "\(doc.pageCount)")
        guard let expect = parseCSSColor(lastBgCSS)
        else {
            ck("pdf_merged_bottom", false,
               "no-expect")
            return
        }
        let rows: [Double] = [0.80, 0.90, 0.98]
        let cols: [Double] = (0..<12).map {
            0.04 + 0.92 * Double($0) / 11
        }
        let m = matchRatio(doc: doc, expect: expect,
            tol: 0.10,
            points: rows.flatMap { y in
                cols.map { x in (x, y) }
            })
        if let m {
            ck("pdf_merged_bottom",
               m.0 * 20 >= m.1 * 13,
               "match=\(m.0)/\(m.1)")
        } else {
            ck("pdf_merged_bottom", false,
               "no-render")
        }
        DiagLog.shared.log(
            (m?.0 ?? 0) * 20 >= (m?.1 ?? 1) * 13
                ? .info : .error,
            "EXPORT pdf mergedbg made=1 bottom="
                + "\(m?.0 ?? -1)/\(m?.1 ?? 0)" + " src=export-probe")
    }

    /// 背景合成期望色：图色 ×(1−alpha) + 面纱
    /// 色 ×alpha（探针夹具图为纯色、合成恒定，
    /// 与生成面 veil 匀色层同式）。
    static func compositeExpect(
        veil: (CGFloat, CGFloat, CGFloat),
        alpha: Double)
        -> (CGFloat, CGFloat, CGFloat) {
        let a = CGFloat(alpha)
        return (bgImgRGB.0 * (1 - a) + veil.0 * a,
                bgImgRGB.1 * (1 - a) + veil.1 * a,
                bgImgRGB.2 * (1 - a) + veil.2 * a)
    }

    /// 采样命中比：首页按媒体框渲染、逐点取
    /// 5×5 patch 均值与期望色逐通道比（容差
    /// tol），回 (命中数, 总点数)；渲染失败回
    /// nil（消费面落 no-render 红、不冒充未覆
    /// 盖）。
    static func matchRatio(
        doc: PDFDocument,
        expect: (CGFloat, CGFloat, CGFloat),
        tol: CGFloat,
        points: [(Double, Double)],
        page pageIndex: Int = 0) -> (Int, Int)? {
        guard let page = doc.page(at: pageIndex) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img) else {
            return nil
        }
        var matched = 0
        for (fx, fy) in points {
            guard let s = patchSample(px, w, h,
                                      fx: fx, fy: fy)
            else { continue }
            if abs(s.0 - expect.0) <= tol
                && abs(s.1 - expect.1) <= tol
                && abs(s.2 - expect.2) <= tol {
                matched += 1
            }
        }
        return (matched, points.count)
    }

    /// 单点采样（5×5 patch 均值、归一 0…1）：
    /// 背景为匀色面、字形笔画在 patch 内被稀
    /// 释，采样值仍以背景合成色为主分量。
    private static func patchSample(
        _ px: [UInt8], _ w: Int, _ h: Int,
        fx: Double, fy: Double)
        -> (CGFloat, CGFloat, CGFloat)? {
        let cx = min(w - 1, max(0,
            Int(fx * Double(w))))
        let cy = min(h - 1, max(0,
            Int(fy * Double(h))))
        return patchSamplePx(px, w, h, cx: cx, cy: cy)
    }

    /// 像素坐标单点采样（5×5 patch 均值、归一
    /// 0…1）：patchSample 的像素入点本体——分
    /// 数入点（页框采样）与像素入点（文档框采
    /// 样/刺激自检）共用同一均值口径。
    private static func patchSamplePx(
        _ px: [UInt8], _ w: Int, _ h: Int,
        cx: Int, cy: Int)
        -> (CGFloat, CGFloat, CGFloat)? {
        var r = 0, g = 0, b = 0, n = 0
        for dy in -2...2 {
            for dx in -2...2 {
                let x = cx + dx, y = cy + dy
                guard x >= 0, y >= 0, x < w, y < h
                else { continue }
                let off = (y * w + x) * 4
                r += Int(px[off])
                g += Int(px[off + 1])
                b += Int(px[off + 2])
                n += 1
            }
        }
        guard n > 0 else { return nil }
        return (CGFloat(r) / CGFloat(n) / 255,
                CGFloat(g) / CGFloat(n) / 255,
                CGFloat(b) / CGFloat(n) / 255)
    }

    /// 内容列标记带扫描（fix_pdf_content_inset 立、
    /// fix_export_todo_inset 抽共用）：首页渲染逐行扫
    /// 代码底色带（pre 满列宽绘画带、底色 = --code-bg
    /// 落值；判带 = 与代码色逐通道差 ≤0.05 且与页底
    /// 色最大通道差 >0.03），每行取最长连续带段、段
    /// 长 ≥ 页宽 minRunFrac 的行入框，回像素面与带
    /// 框（左/右/底行）。聚合认已绘连续段选段
    /// （bandRegion，线 CS-①b：同色卡面同为带行，
    /// 带底不取全页最大值）。无合格行回 nil。
    static func bandScan(
        doc: PDFDocument,
        code: (CGFloat, CGFloat, CGFloat),
        bg: (CGFloat, CGFloat, CGFloat),
        minRunFrac: Double)
        -> (w: Int, h: Int, px: [UInt8],
            leftPx: Int, rightPx: Int,
            bottomPx: Int)? {
        guard let page = doc.page(at: 0) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size,
            for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img)
        else { return nil }
        func isBand(_ x: Int, _ y: Int) -> Bool {
            let off = (y * w + x) * 4
            let r = CGFloat(px[off]) / 255
            let g = CGFloat(px[off + 1]) / 255
            let b = CGFloat(px[off + 2]) / 255
            let dCode = max(abs(r - code.0),
                            abs(g - code.1),
                            abs(b - code.2))
            let dBg = max(abs(r - bg.0),
                          abs(g - bg.1),
                          abs(b - bg.2))
            return dCode <= 0.05 && dBg > 0.03
        }
        let minRun = Int(minRunFrac * Double(w))
        // 逐行收集 (最长段长, 段左, 段右, 带色像素
        // 数)，聚合改选段（线 CS-①b）：旧式 bottom
        // 取全页带行最大值，默认带色面唯一；图文卡
        // 白面与代码带色差 0.035 落入带容差，itc 行
        // 同为带行把带底拉至 itc 底、待办行被排除
        // 在扫描区外（50822253883 诊断实证）。改认
        // 已绘连续段：绘制矩形行带色像素过半，取含
        // 合格段的最宽段、同宽取最上，带框认段本体。
        var rows: [(run: Int, left: Int,
                    right: Int, count: Int)] = []
        for y in 0..<h {
            var runStart: Int? = nil
            var best: (Int, Int)? = nil
            var count = 0
            for x in 0..<w {
                if isBand(x, y) {
                    count += 1
                    if runStart == nil {
                        runStart = x
                    }
                    if x == w - 1, let s = runStart,
                       best == nil
                        || (best != nil
                            && x - s
                                > best!.1 - best!.0) {
                        best = (s, x)
                    }
                } else if let s = runStart {
                    if best == nil
                        || x - 1 - s
                            > best!.1 - best!.0 {
                        best = (s, x - 1)
                    }
                    runStart = nil
                }
            }
            if let b = best {
                rows.append((b.1 - b.0 + 1,
                             b.0, b.1, count))
            } else {
                rows.append((0, 0, -1, 0))
            }
        }
        guard let region = bandRegion(
            rows: rows, minRun: minRun)
        else { return nil }
        return (w, h, px, region.left,
                region.right, region.bottom)
    }

    /// 带区选段纯函数（线 CS-①b）：合格行 =
    /// run ≥ minRun；已绘行 = 带色像素数 ≥ 最宽
    /// 合格 run 之半（绘制矩形行多半带色、字形行
    /// 亦然，待办白勾远不及半）；已绘连续段中含
    /// 合格行者为候选，取最宽段（段内最大 run），
    /// 同宽取最上；左/右认段内合格行极值，底认
    /// 段底行。无合格行回 nil。
    static func bandRegion(
        rows: [(run: Int, left: Int,
                right: Int, count: Int)],
        minRun: Int)
        -> (left: Int, right: Int,
            bottom: Int)? {
        let qual = rows.indices.filter {
            rows[$0].run >= minRun
        }
        guard let widest = qual.map({
            rows[$0].run
        }).max() else { return nil }
        func drawn(_ y: Int) -> Bool {
            rows[y].count * 2 >= widest
        }
        var bestSeg: (top: Int, bottom: Int,
                      width: Int)? = nil
        var y = 0
        while y < rows.count {
            guard drawn(y) else {
                y += 1
                continue
            }
            var end = y
            while end + 1 < rows.count
                && drawn(end + 1) {
                end += 1
            }
            let segQual = qual.filter {
                $0 >= y && $0 <= end
            }
            if let segWidest = segQual.map({
                rows[$0].run
            }).max() {
                if bestSeg == nil
                    || segWidest > bestSeg!.width {
                    bestSeg = (y, end, segWidest)
                }
            }
            y = end + 1
        }
        guard let seg = bestSeg else {
            return nil
        }
        let segQual = qual.filter {
            $0 >= seg.top && $0 <= seg.bottom
        }
        return (segQual.map { rows[$0].left }.min()!,
                segQual.map { rows[$0].right }.max()!,
                seg.bottom)
    }

    /// bandRegion 自检（线 CS-①b）：三例锁行为。
    /// 例一 pre 段+待办间隙+itc 同宽段在下：底认
    /// pre 段底（旧全局最大值式必认 itc 底，负
    /// 对照）；例二双栏窄带 259 胜上方 pill 200
    /// 段；例三无合格行回 nil。
    static func bandRegionSelfCheck() -> Bool {
        func row(_ run: Int, _ count: Int)
            -> (run: Int, left: Int,
                right: Int, count: Int) {
            (run, 25, 25 + run - 1, count)
        }
        // 例一：pre 段 10 行（run 500 全带色）+
        // 间隙 3 行（白勾少量像素）+ itc 段 8 行
        var rows1: [(run: Int, left: Int,
                     right: Int, count: Int)] = []
        for _ in 0..<10 { rows1.append(row(500, 500)) }
        for _ in 0..<3 { rows1.append(row(10, 10)) }
        for _ in 0..<8 { rows1.append(row(500, 500)) }
        guard let r1 = bandRegion(rows: rows1,
                                  minRun: 150),
              r1.bottom == 9, r1.left == 25,
              r1.right == 524
        else { return false }
        // 例二：pill 段 run 200 在上、窄带 259 在下
        var rows2: [(run: Int, left: Int,
                     right: Int, count: Int)] = []
        for _ in 0..<4 { rows2.append(row(200, 200)) }
        for _ in 0..<2 { rows2.append(row(0, 0)) }
        for _ in 0..<6 { rows2.append(row(259, 259)) }
        guard let r2 = bandRegion(rows: rows2,
                                  minRun: 150),
              r2.bottom == 11, r2.right == 283
        else { return false }
        // 例三：无合格行
        let rows3 = [row(100, 100), row(120, 120)]
        return bandRegion(rows: rows3,
                          minRun: 150) == nil
    }

    /// 内容列标记带框（fix_export_todo_
    /// inset 起为 bandScan 薄封装：扫描单
    /// 点在 bandScan、本面只回左右缘分数、
    /// 旧消费面口径不变；todoRowFrame 共
    /// 用同趟像素面与带框）。
    static func codeBandFrame(
        doc: PDFDocument,
        code: (CGFloat, CGFloat, CGFloat),
        bg: (CGFloat, CGFloat, CGFloat),
        minRunFrac: Double)
        -> (left: Double, right: Double)? {
        guard let s = bandScan(doc: doc,
              code: code, bg: bg,
              minRunFrac: minRunFrac)
        else { return nil }
        return (Double(s.leftPx) / Double(s.w),
                Double(s.rightPx + 1) / Double(s.w))
    }

    /// 几何夹具的代码色期望（浅色档令牌落值，
    /// 经 cssColor/parseCSSColor 既有单点往返，
    /// 与夹具组装同式）。自绘几何判读共用
    /// （fix_export_geo_converge2 可见性放宽：
    /// pdfDrawGeoBandChecks 在 ProbePdf 册）。
    static func geoCodeExpect()
        -> (CGFloat, CGFloat, CGFloat)? {
        let css = ExportContextBuilder.cssColor(
            T.mdFaceCodeBgUI.resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle: .light)))
        return parseCSSColor(css)
    }

    /// 内容列几何判读（fix_pdf_content_inset 立、fix_export_fidelity_full_20261205 判据改判）：
    /// 打印面标记带左右缘分数对账编辑页比例规格——列内缩 16/393 ≈ 0.041、列宽比
    /// 361/393 ≈ 0.919（单栏）；双栏左栏带宽比 ≈ 0.424（栏净距 28/393 计入）。改判
    /// 血统（R51）：旧带按 61.35 收敛规格（0.100/0.800、双栏 0.380）推导、该量尺已随
    /// 用户 2026-12-05 裁退役；新带 = 编辑页比例 ±0.010/±0.020（双栏）。0.9.115 回归
    /// 形态（总内缩仅 16）下左缘读 ≈0.026 仍在新带外必红——纸面框只守背景、本项补内容列这一面。分数同入 detail 与 Diag 记行（EXPORT pdf geoband）。
    static func pdfGeoBandChecks(
        data: Data?, ctx: ExportContext,
        columns: Bool,
        ck: (String, Bool, String) -> Void) {
        let name = columns
            ? "pdf_geo_band_columns"
            : "pdf_geo_band"
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let f = codeBandFrame(doc: doc,
                  code: code, bg: bg,
                  minRunFrac: columns ? 0.25 : 0.40)
        else {
            ck(name, false, "no-band")
            DiagLog.shared.log(.error,
                "EXPORT pdf geoband cols="
                    + "\(columns ? 1 : 0) band=none")
            return
        }
        let width = f.right - f.left
        let okL = f.left >= 0.031
            && f.left <= 0.051
        let okW = columns
            ? (width >= 0.404 && width <= 0.444)
            : (width >= 0.899 && width <= 0.939)
        let detail = String(format:
            "l=%.3f w=%.3f", f.left, width)
        ck(name, okL && okW, detail)
        DiagLog.shared.log(
            okL && okW ? .info : .error,
            "EXPORT pdf geoband cols="
                + "\(columns ? 1 : 0) " + detail)
    }

    /// 内容几何负对照（fix_pdf_content_inset
    /// 立、fix_export_todo_inset_20261204 期
    /// 望改判）：注入加宽内缩（shell 横向
    /// padding 150px）另制一册——带左缘须
    /// 落定量带 [0.170, 0.225]，证量测非盲；
    /// 量不出或出带即红。改判血统（R51）：
    /// 原 ≥0.20 按 150/612 的 1:1 假设推
    /// 导；116 装机实测 0.196 与同趟常态带
    /// 0.100/0.801 联立得打印布局视口 ≈765
    /// CSS px（150/765、76.47/765、列宽比
    /// 三读自洽；屏面同注入 0.245 证注入无
    /// 病）——期望口径问题、非产品缺陷；
    /// 判据意图不变、单侧下限改双侧带更严。
    static func pdfGeoNarrowControlChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS),
              let f = codeBandFrame(doc: doc,
                  code: code, bg: bg,
                  minRunFrac: 0.25)
        else {
            ck("pdf_geo_narrow_control", false,
               "no-band")
            DiagLog.shared.log(.error,
                "EXPORT pdf geoband narrow band=none")
            return
        }
        let seen = f.left >= 0.170
            && f.left <= 0.225
        let detail = String(format:
            "l=%.3f", f.left)
        ck("pdf_geo_narrow_control", seen, detail)
        DiagLog.shared.log(seen ? .info : .error,
            "EXPORT pdf geoband narrow " + detail)
    }

    /// 待办几何负对照（fix_export_todo_inset）：
    /// 无待办夹具（带在位、带下段落）产物上待办
    /// 量测须报无行——段落首墨贴带左、无勾选签
    /// 名，不得虚报；量出行或无产物即红。双面共
    /// 用（draw 分流名与记行锚）。
    static func pdfTodoGeoControlChecks(
        data: Data?, ctx: ExportContext,
        draw: Bool,
        ck: (String, Bool, String) -> Void) {
        let name = draw ? "pdf_draw_todo_geo_control"
            : "pdf_todo_geo_control"
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data),
              let code = geoCodeExpect(),
              let bg = parseCSSColor(ctx.pageBgCSS)
        else {
            ck(name, false, "no-pdf")
            DiagLog.shared.log(.error, draw
                ? "EXPORT pdf draw todogeo control no-pdf"
                : "EXPORT pdf todogeo control no-pdf")
            return
        }
        let f = todoRowFrame(doc: doc,
            bg: bg, code: code)
        let clean = f == nil
        ck(name, clean,
           clean ? "row=none" : "row=found")
        DiagLog.shared.log(clean ? .info : .error, draw
            ? "EXPORT pdf draw todogeo control "
                + (clean ? "row=none" : "row=found")
            : "EXPORT pdf todogeo control "
                + (clean ? "row=none" : "row=found"))
    }

    /// HTML 屏面待办几何判读（fix_export_todo_inset 立、fix_export_fidelity_full_20261205
    /// 判据改判）：ProbeGeoMeasurer 同趟 JS 读数（槽/文 rect 与 ::before 圆实测宽）对账
    /// 编辑页比例规格——槽左 =(16+8)/393、文 =(16+62)/393、圆左 = 槽左 +(槽宽 −D)/2
    /// （D/槽宽取渲染实测、分数与渲染宽无关）；CSS 面几何直读路，与打印面像素量测互证。
    /// 改判血统（R51）：旧期望按 612 量测宽的绝对 px 账（(16+8)/612 等）推导——量测宽
    /// 即分母、与被测面同谋，编辑页比例制下同批退役；圆径读数改 ::before 计算宽
    /// （--todo-d 已改 vw 字面、getPropertyValue 直读得 vw 数值非 px，同批换读法）。
    static func htmlTodoGeoChecks(
        values v: [String: Double],
        ck: (String, Bool, String) -> Void) {
        let vw = v["vw"] ?? 0
        let slotL = v["todoSlotL"] ?? -1
        let slotW = v["todoSlotW"] ?? 0
        let textL = v["todoTextL"] ?? -1
        let d = v["todoD"] ?? 0
        guard vw > 0, slotL >= 0, slotW > 0,
              textL > 0, d > 0 else {
            ck("html_todo_geo", false, "no-todo")
            DiagLog.shared.log(.error,
                "EXPORT html todogeo none")
            return
        }
        let slotF = slotL / vw
        let textF = textL / vw
        let circF = (slotL + (slotW - d) / 2) / vw
        let dEd = Double(min(Marks.dynFont(
            size: 22, style: .title2)
            .pointSize, 30))
        let circExp = (16 + 8 + (44 - dEd) / 2)
            / 393
        let ok = slotF >= 0.052 && slotF <= 0.070
            && textF >= 0.188 && textF <= 0.209
            && abs(circF - circExp) <= 0.0105
        let detail = String(format:
            "c=%.3f t=%.3f slot=%.3f d=%.1f",
            circF, textF, slotF, d)
        ck("html_todo_geo", ok, detail)
        DiagLog.shared.log(ok ? .info : .error,
            "EXPORT html todogeo " + detail)
    }
}

/// 探针内容几何量测器（fix_pdf_content_inset，自 MomentBridgeExportProbe.swift 随跨文件
/// 共用面迁入、可见性放宽 internal）：与 ProbeHtmlMeasurer 同纪律（离屏 612×1000、自持
/// 至回调、10s 超时空读收口）——JS 直读标记带（首个 pre）/页眉返回钮/双栏两栏/待办槽
/// 与圆（::before 计算宽，fix_export_fidelity_full_20261205 换读法）的 rect 与视口宽，
/// 屏面内容几何的桥侧量测路。
final class ProbeGeoMeasurer:
    NSObject, WKNavigationDelegate {
    static var current: ProbeGeoMeasurer?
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
        ProbeGeoMeasurer.current = self
        webView.loadHTMLString(html, baseURL: nil)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 10) { [weak self] in
            self?.fire([:])
        }
    }

    private func fire(_ v: [String: Double]) {
        guard !fired else { return }
        fired = true
        if ProbeGeoMeasurer.current === self {
            ProbeGeoMeasurer.current = nil
        }
        onDone?(v)
        onDone = nil
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3) { [weak self] in
            guard let self else { return }
            self.webView.evaluateJavaScript(
                "(function(){var q=function(s){return document.querySelector(s)};var r=function(e){return e?e.getBoundingClientRect():null};var pre=q('.editor-body pre');var back=q('.moment-export-back');var cols=document.querySelectorAll('.export-col');var pr=r(pre),br=r(back);var c1=cols.length?r(cols[0]):null;var c2=cols.length>1?r(cols[1]):null;var cb=q('.editor-body .todo-checkbox');var tt=q('.editor-body .todo-text');var cr=r(cb),tr=r(tt);var td=cb?parseFloat(getComputedStyle(cb,'::before').getPropertyValue('width'))||0:0;var rr=function(e){return e?parseFloat(getComputedStyle(e).borderTopLeftRadius)||0:0};var itc=q('.img-text-card'),co=q('.note-callout');return {vw:window.innerWidth,preL:pr?pr.left:-1,preW:pr?pr.width:0,backL:br?br.left:-1,col1L:c1?c1.left:-1,col1W:c1?c1.width:0,col2L:c2?c2.left:-1,col2W:c2?c2.width:0,todoSlotL:cr?cr.left:-1,todoSlotW:cr?cr.width:0,todoTextL:tr?tr.left:-1,todoD:td,itcR:itc&&itc.getBoundingClientRect().width>0?rr(itc)/itc.getBoundingClientRect().width:-1,coR:co&&co.getBoundingClientRect().width>0?rr(co)/co.getBoundingClientRect().width:-1,preR:pr&&pr.width>0?rr(pre)/pr.width:-1}})()")
            { obj, _ in
                var out: [String: Double] = [:]
                if let d = obj as? [String: Any] {
                    for (k, val) in d {
                        out[k] = (val as? NSNumber)?
                            .doubleValue ?? -1
                    }
                }
                self.fire(out)
            }
        }
    }

    func webView(_ wv: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        fire([:])
    }
}
#endif
