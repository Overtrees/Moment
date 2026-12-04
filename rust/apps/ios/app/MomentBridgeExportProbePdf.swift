// ── 桥导出探针·PDF 内容级断言（自 Moment-
// BridgeExportProbe.swift 按作用拆分迁出）：
// 打印面三制（短/长/背景高夹具）的文本层
// （PDFKit 抽取）、视觉通道（Vision OCR）、
// 像素采样（底色/背景覆盖）与 CGPDF 图片对
// 象计数全套判读——与本体同纪律（夹具正文
// 不出桥、不写库）。迁出动因：双线合流后本
// 体破 SZ216 体量锁，PDF 判读段自成一面。
import Foundation
import PDFKit
import UIKit
import Vision

extension BridgeExportProbe {
    /// 背景夹具图的源色（采样合成期望的输入，
    /// 与夹具 bgPngDataURL 的像素值同源单点）。
    static let bgImgRGB: (CGFloat, CGFloat,
        CGFloat) = (0x1e / 255, 0x6f / 255, 1.0)

    // ── PDF 内容级断言 ──
    // 文本层（PDFKit）：页数、标题与正文关键片段
    // 在位；视觉面（Vision OCR，同批补）：首页渲
    // 染图识别正文片段，与文本层分立——两面组合
    // 定分「没画出来」（双红，生成/绘制侧缺陷）
    // 与「画了但文本层无此段」（仅文本层红，PDF
    // 文本保真缺陷）；呈现面：首页渲染像素采样
    // 取众数色对账 ctx.pageBgCSS 落值；图片面：
    // CGPDF 页资源 XObject 中 Subtype=Image 计
    // 数（Form 递归）。无 PDF 数据时六项全落
    // no-pdf 红（与 pdf_made 红同向、不掩盖）。
    private static let pdfFragments = ["一级题", "三级题",
        "引言", "已办", "图文说明", "示例站"]

    // ── 二分对照矩阵（(b) 三缺定因，fix_pdf_
    // longdoc_settle §3.2）──
    // 八控件与原三缺同文档同趟、各变一轴：甲 =
    // h1 规格（28px/700）落 p 元素；乙 = h3 承
    // 28px；丙 = h1 落 20px；丁 = blockquote 落
    // 正文 16px；戊 = 裸 div 正文规格；己 = 卡
    // 外 figure>figcaption（脱 img-text-card 包
    // 裹）；庚 = 卡外 span.itc-text（脱 figure
    // 包裹）；辛 = blockquote 内嵌 span（引言的
    // 直文本改嵌套）。判读分流：缺随元素走 →
    // 生成侧标记面；随规格走 → 样式面；控件全
    // 在唯原三段缺 → 块构成/顺序面；控件与原
    // 三段同型缺 → 格式化器内在行为（升级自绘
    // 案待裁）。首跑作量测跑：pdf_text_controls
    // 的 detail 回缺失集供判读、本检查暂以「全
    // 在」为绿（判读后把期望集锁为正式断言）。
    private static let pdfControlTexts = ["对照甲",
        "对照乙", "对照丙", "对照丁", "对照戊",
        "对照己", "对照庚", "对照辛"]

    private static func controlsMarkup() -> String {
        "<p style=\"font-size:28px;font-weight:700\">"
            + "对照甲</p>"
            + "<h3 style=\"font-size:28px\">对照乙</h3>"
            + "<h1 style=\"font-size:20px\">对照丙</h1>"
            + "<blockquote style=\"font-size:16px\">"
            + "对照丁</blockquote>"
            + "<div>对照戊</div>"
            + "<figure><figcaption>对照己"
            + "</figcaption></figure>"
            + "<span class=\"itc-text\">对照庚</span>"
            + "<blockquote><span>对照辛</span>"
            + "</blockquote>"
    }

    // 注入单点：控件置于 shell 内、editor-body
    // 之后（与正文同绘画流、类样式同源）；无
    // </main> 锚则原样返回——控件缺位会由
    // pdf_text_controls 全缺红显形、不掩盖。
    static func injectingControls(
        _ doc: String) -> String {
        guard let anchor = doc.range(
            of: "</main>", options: .backwards)
        else { return doc }
        return doc.replacingCharacters(
            in: anchor.lowerBound..<anchor.lowerBound,
            with: controlsMarkup())
    }

    static func pdfContentChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_pages", "pdf_text_title",
                         "pdf_text_body", "pdf_visual_body",
                         "pdf_bg_color", "pdf_images",
                         "pdf_text_controls"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        let pageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_pages", doc.pageCount >= 1,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(pageH.rounded()))")
        let text = doc.string ?? ""
        ck("pdf_text_title",
           text.contains(ctx.displayTitle),
           "chars=\(text.count)")
        let fragments = pdfFragments
        let missing = fragments.filter {
            !text.contains($0)
        }
        ck("pdf_text_body", missing.isEmpty,
           missing.isEmpty
               ? "fragments=\(fragments.count)"
               : "missing="
                   + missing.joined(separator: ","))
        // 二分对照读数（量测跑）：缺失集经
        // detail 回桥侧判读、Diag 只记计数（夹
        // 具正文不入 Diag 的既有口径）。
        let controlMissing = pdfControlTexts.filter {
            !text.contains($0)
        }
        ck("pdf_text_controls", controlMissing.isEmpty,
           controlMissing.isEmpty
               ? "controls=\(pdfControlTexts.count)"
               : "missing="
                   + controlMissing.joined(
                       separator: ","))
        let visual = pdfVisualMissing(doc: doc,
                                      fragments: fragments)
        if let visual {
            ck("pdf_visual_body", visual.isEmpty,
               visual.isEmpty
                   ? "fragments=\(fragments.count)"
                   : "missing="
                       + visual.joined(separator: ","))
        } else {
            ck("pdf_visual_body", false, "ocr-failed")
        }
        // 双通道定分记行（红线第 9 条决策点）：只
        // 记计数——文本层缺 n 段 / 视觉缺 m 段的组
        // 合即断点读数，夹具正文不入 Diag。
        DiagLog.shared.log(
            missing.isEmpty && (visual?.isEmpty ?? false)
                ? .info : .error,
            "EXPORT pdf layers textMissing=\(missing.count) "
                + "visualMissing=\(visual?.count ?? -1) "
                + "controlsMissing=\(controlMissing.count)")
        pdfBgCheck(doc: doc, ctx: ctx, ck: ck)
        let images = pdfImageCount(data: data)
        ck("pdf_images", images >= 1, "images=\(images)")
    }

    // ── PDF 长文档面断言 ──
    // 长夹具第二制的三项：制成（字节量级）、单
    // 页形态（输出页数恰 1——长纸面一页成文的
    // 形态锁）、尾部落盘（尾块 todo 文本入文本
    // 层：todo 文本在短夹具已证可抽，此处只判
    // 「长文档尾部内容真进了产物」、不与正文
    // 文本层保真面（pdf_text_body）混账）。无
    // PDF 数据时三项全落 no-pdf 红（与短面同
    // 式、不掩盖）。
    static func pdfLongContentChecks(
        data: Data?, pageBgCSS: String,
        ck: (String, Bool, String) -> Void) {
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in ["pdf_long_made",
                         "pdf_long_pages",
                         "pdf_long_tail",
                         "pdf_long_end",
                         "pdf_bgimg_absent_control"] {
                ck(name, false, "no-pdf")
            }
            return
        }
        ck("pdf_long_made", data.count > 1000,
           "bytes=\(data.count)")
        let longPageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_long_pages", doc.pageCount == 1,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(longPageH.rounded()))")
        let text = doc.string ?? ""
        ck("pdf_long_tail", text.contains("长篇尾标"),
           "chars=\(text.count)")
        // 末块锚点（2026-12-04 判别升级）：尾
        // todo 后还有末块 link-card（示例站，短
        // 面已证可抽）——尾/末在缺组合直接分流
        // 尾部截断（两缺）与单块深位丢失（尾缺
        // 末在），不靠 chars 总数推算。
        ck("pdf_long_end", text.contains("示例站"),
           "chars=\(text.count)")
        // 背景覆盖负对照（fix_pdf_bg_fullpage）：
        // 本夹具无背景图——页底采样须为页底色本
        // 色、且不得呈背景合成色（采样器可分性与
        // 「无图不误判覆盖」同证）。期望合成色按
        // 背景夹具同式（图色 ×0.65 + 面纱色
        // ×0.35、面纱色 = 页底根色）在此重构。
        // 采样框随正面对齐（fix_pdf_bgimg_probe_
        // caliber）：初版以页框分数取点——拼接几
        // 何下页尾未绘画带使本对照 flat/tinted
        // 双零、恰证采样框不合文档框（本对照即
        // 采样器自检：已知平色文档的文档底带须
        // 回平色）；改走 DocFrame 文档框取点，
        // 判据（flat ≥65%、tinted ≤35%）不变。
        guard let pageBg = parseCSSColor(pageBgCSS)
        else {
            ck("pdf_bgimg_absent_control", false,
               "no-expect")
            return
        }
        guard let frame = docFrame(doc: doc) else {
            ck("pdf_bgimg_absent_control", false,
               "no-frame")
            return
        }
        let points = frame.bottomPoints()
        let flat = frameMatch(frame, expect: pageBg,
            tol: 0.10, points: points)
        let comp = compositeExpect(veil: pageBg,
                                   alpha: 0.35)
        let tinted = frameMatch(frame, expect: comp,
            tol: 0.10, points: points)
        ck("pdf_bgimg_absent_control",
           flat.0 * 20 >= flat.1 * 13
               && tinted.0 * 20 <= tinted.1 * 7,
           "flat=\(flat.0)/\(flat.1) tinted="
               + "\(tinted.0)/\(tinted.1) edge="
               + String(format: "%.2f",
                        frame.edgeFrac))
    }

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
                         "pdf_bgimg_cover_right"] {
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
            return
        }
        let expect = compositeExpect(veil: veil,
            alpha: ctx.bgVeilAlpha)
        guard let frame = docFrame(doc: doc) else {
            ck("pdf_bgimg_cover_bottom", false,
               "no-frame")
            ck("pdf_bgimg_cover_right", false,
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
    private struct DocFrame {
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

    private static func docFrame(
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
    private static func frameMatch(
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
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            ck(made, false, "no-pdf")
            ck(bottom, false, "no-pdf")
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
                    + " bottom=-1/0")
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
                + "\(m?.0 ?? -1)/\(m?.1 ?? 0)")
    }

    /// 背景合成期望色：图色 ×(1−alpha) + 面纱
    /// 色 ×alpha（探针夹具图为纯色、合成恒定，
    /// 与生成面 veil 匀色层同式）。
    private static func compositeExpect(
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
    private static func matchRatio(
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

    // ── PDF 视觉通道（Vision OCR）──
    // 首页按媒体框渲染（长边钳 3600px）后识别全
    // 文、归一去空白逐片段判在位；只认「画出来
    // 了没有」，与文本层抽取互不替代。回 nil =
    // 渲染/识别本身失败（消费面落 ocr-failed
    // 红，不冒充视觉缺失）。2026-12-04 判别升
    // 级：整页 + 上下半页三趟取并集——整页长图
    // 被识别器内部分辨率钳制时小字/孤立行易整
    // 段漏识（已办两轮整页恒缺、文本层恒在，即
    // 此型假缺），半页趟像素密度翻倍、仍缺才向
    // 「真未画」加权。
    private static func pdfVisualMissing(
        doc: PDFDocument,
        fragments: [String],
        page pageIndex: Int = 0) -> [String]? {
        guard let page = doc.page(at: pageIndex) else {
            return nil
        }
        let bounds = page.bounds(for: .mediaBox)
        let longSide = max(bounds.width, bounds.height)
        guard longSide > 0 else { return nil }
        let scale = min(2.0, 3600.0 / longSide)
        let size = CGSize(width: bounds.width * scale,
                          height: bounds.height * scale)
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let cg = img.cgImage else { return nil }
        var images = [cg]
        let half = cg.height / 2
        if half > 0 {
            let rects = [CGRect(x: 0, y: 0,
                                width: cg.width, height: half),
                         CGRect(x: 0, y: half,
                                width: cg.width,
                                height: cg.height - half)]
            images += rects.compactMap { cg.cropping(to: $0) }
        }
        var flat = ""
        var anyRun = false
        for image in images {
            if let text = ocrText(image) {
                anyRun = true
                flat += text
            }
        }
        guard anyRun else { return nil }
        return fragments.filter { !flat.contains($0) }
    }

    /// 单图 OCR（去空白归一回全文）；识别失败回
    /// nil，与「识别成功但无此片段」分立。
    private static func ocrText(
        _ cg: CGImage) -> String? {
        let req = VNRecognizeTextRequest()
        req.recognitionLevel = .accurate
        req.usesLanguageCorrection = false
        req.recognitionLanguages = ["zh-Hans", "en-US"]
        let handler = VNImageRequestHandler(
            cgImage: cg, options: [:])
        do {
            try handler.perform([req])
        } catch {
            return nil
        }
        guard let results = req.results else {
            return nil
        }
        let joined = results.compactMap {
            $0.topCandidates(1).first?.string
        }.joined(separator: "\n")
        return joined.filter {
            !$0.isWhitespace && !$0.isNewline
        }
    }

    // 首页渲染采样：24×32 网格取样、按 1/16 量
    // 化分桶取众数色（正文/卡面为少数面、页底应
    // 占采样多数），桶中心与期望色逐通道比（容
    // 差 0.09：桶宽 1/16≈0.0625 + 渲染色管偏
    // 移）。期望色自 ctx.pageBgCSS 解析（生成器
    // 落值本体，非探针自算）。
    private static func pdfBgCheck(
        doc: PDFDocument, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        guard let expect = parseCSSColor(ctx.pageBgCSS)
        else {
            ck("pdf_bg_color", false, "no-expect")
            return
        }
        guard let page = doc.page(at: 0) else {
            ck("pdf_bg_color", false, "no-page")
            return
        }
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: max(bounds.width, 1),
                          height: max(bounds.height, 1))
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let (w, h, px) = rgbaPixels(img) else {
            ck("pdf_bg_color", false, "no-render")
            return
        }
        var hist: [Int: Int] = [:]
        let gx = 24, gy = 32
        for iy in 0..<gy {
            for ix in 0..<gx {
                let x = (ix * 2 + 1) * w / (gx * 2)
                let y = (iy * 2 + 1) * h / (gy * 2)
                let off = (y * w + x) * 4
                let key = (Int(px[off]) / 16) << 16
                    | (Int(px[off + 1]) / 16) << 8
                    | (Int(px[off + 2]) / 16)
                hist[key, default: 0] += 1
            }
        }
        guard let top = hist.max(by: {
            $0.value < $1.value
        }) else {
            ck("pdf_bg_color", false, "no-samples")
            return
        }
        func bucketRGB(_ key: Int)
            -> (CGFloat, CGFloat, CGFloat) {
            ((CGFloat((key >> 16) & 0xff) + 0.5) / 16,
             (CGFloat((key >> 8) & 0xff) + 0.5) / 16,
             (CGFloat(key & 0xff) + 0.5) / 16)
        }
        let sample = bucketRGB(top.key)
        let tol: CGFloat = 0.09
        let ok = abs(sample.0 - expect.0) <= tol
            && abs(sample.1 - expect.1) <= tol
            && abs(sample.2 - expect.2) <= tol
        // 前三桶回读（2026-12-04 判别升级）：只
        // 回众数时「半页白+半页底色」与「全页未
        // 画」不可分——次桶色/份额即分流证据。
        let top3 = hist.sorted { $0.value > $1.value }
            .prefix(3).map {
                "#\(hexString(bucketRGB($0.key)))"
                    + ":\($0.value)"
            }.joined(separator: ",")
        ck("pdf_bg_color", ok,
           "mode=#\(hexString(sample)) expect="
               + "\(ctx.pageBgCSS) share="
               + "\(top.value)/\(gx * gy) top3=\(top3)")
    }

    private static func rgbaPixels(
        _ img: UIImage) -> (Int, Int, [UInt8])? {
        guard let cg = img.cgImage else { return nil }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return nil }
        var px = [UInt8](repeating: 0,
                         count: w * h * 4)
        let drawn = px.withUnsafeMutableBytes {
            raw -> Bool in
            guard let base = raw.baseAddress,
                  let cctx = CGContext(
                      data: base, width: w, height: h,
                      bitsPerComponent: 8,
                      bytesPerRow: w * 4,
                      space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo:
                          CGImageAlphaInfo
                              .premultipliedLast.rawValue)
            else { return false }
            cctx.draw(cg, in: CGRect(x: 0, y: 0,
                                     width: w,
                                     height: h))
            return true
        }
        return drawn ? (w, h, px) : nil
    }

    // cssColor 出口形态两支：#rrggbb（不透明）与
    // rgba(r,g,b,a)（透明）——取前三通道。
    private static func parseCSSColor(
        _ css: String)
        -> (CGFloat, CGFloat, CGFloat)? {
        let s = css.trimmingCharacters(
            in: .whitespaces)
        if s.hasPrefix("#"), s.count == 7 {
            guard let v = Int(s.dropFirst(), radix: 16)
            else { return nil }
            return (CGFloat((v >> 16) & 0xff) / 255,
                    CGFloat((v >> 8) & 0xff) / 255,
                    CGFloat(v & 0xff) / 255)
        }
        let nums = s.filter {
            "0123456789,".contains($0)
        }.split(separator: ",").compactMap {
            Int($0)
        }
        guard nums.count >= 3 else { return nil }
        return (CGFloat(nums[0]) / 255,
                CGFloat(nums[1]) / 255,
                CGFloat(nums[2]) / 255)
    }

    private static func hexString(
        _ rgb: (CGFloat, CGFloat, CGFloat)) -> String {
        func h(_ v: CGFloat) -> String {
            String(format: "%02x",
                   Int((min(max(v, 0), 1) * 255)
                       .rounded()))
        }
        return h(rgb.0) + h(rgb.1) + h(rgb.2)
    }

    // ── CGPDF 图片对象计数 ──
    private final class ImageCountBox { var n = 0 }

    private static func pdfImageCount(
        data: Data) -> Int {
        guard let provider = CGDataProvider(
                data: data as CFData),
              let doc = CGPDFDocument(provider),
              doc.numberOfPages > 0
        else { return 0 }
        var total = 0
        for i in 1...doc.numberOfPages {
            guard let page = doc.page(at: i),
                  let pageDict = page.dictionary
            else { continue }
            var resources: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(
                pageDict, "Resources", &resources),
               let resources {
                total += countImages(
                    resources: resources, depth: 0)
            }
        }
        return total
    }

    private static func countImages(
        resources: CGPDFDictionaryRef,
        depth: Int) -> Int {
        var xobjects: CGPDFDictionaryRef?
        guard CGPDFDictionaryGetDictionary(
            resources, "XObject", &xobjects),
              let xobjects else { return 0 }
        let box = ImageCountBox()
        CGPDFDictionaryApplyBlock(
            xobjects,
            { _, object, infoPtr in
                if let infoPtr {
                    let box = Unmanaged<ImageCountBox>
                        .fromOpaque(infoPtr)
                        .takeUnretainedValue()
                    box.n += imageCountInXObject(
                        object, depth: depth)
                }
                return true
            },
            Unmanaged.passUnretained(box).toOpaque())
        return box.n
    }

    // 单个 XObject 流：Subtype=Image 记 1；Form
    // 递归其 Resources（深度上限 3）。
    private static func imageCountInXObject(
        _ object: CGPDFObjectRef, depth: Int) -> Int {
        var stream: CGPDFStreamRef?
        guard CGPDFObjectGetValue(
            object, .stream, &stream),
              let stream,
              let sdict = CGPDFStreamGetDictionary(
                  stream)
        else { return 0 }
        var subtype: UnsafePointer<CChar>?
        guard CGPDFDictionaryGetName(
            sdict, "Subtype", &subtype),
              let subtype else { return 0 }
        let kind = String(cString: subtype)
        if kind == "Image" { return 1 }
        if kind == "Form", depth < 3 {
            var sub: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(
                sdict, "Resources", &sub),
               let sub {
                return countImages(
                    resources: sub, depth: depth + 1)
            }
        }
        return 0
    }

    // ── PDF 自绘面断言（plan_pdf_selfdraw 阶
    // 段一）──
    // 第四制（PdfDrawMaker 直绘）的验收口径：
    // T3 普查——期望集 = 夹具全部文本片段
    // （drawCensusFragments 单点：页眉呈现题/
    // 副标 + 一级题 + 行内五形态 + 引言四段 +
    // 图文说明 + 已办/未办 + 段标 ×12 + 尾标），
    // 抽取与期望双侧去全部空白后逐片段判在位、
    // 缺失集为空才绿（替代六片段抽查的 T3 新
    // 口径）；负对照 = 虚构片段必缺（防抽取面
    // 假绿）；视觉 = 首页 ∪ 末页 OCR 并集判关
    // 键片段（跨页两端同证）；背景 = 末页页底
    // 采样对账合成期望色（T2 跨页一致的末页
    // 证）。无 PDF 时六项全落 no-pdf:<段位> 红
    // （三态分段 + 失败分支普查行，SD236-6）。
    static func pdfDrawContentChecks(
        data: Data?, ctx: ExportContext,
        ck: (String, Bool, String) -> Void) {
        let names = ["pdf_draw_made", "pdf_draw_pages",
                     "pdf_draw_census",
                     "pdf_draw_census_absent",
                     "pdf_draw_visual",
                     "pdf_draw_bg_lastpage"]
        // 失败分段（fix_pdf_draw_probe_chain）：
        // 旧形把 nil/空/不可解析三态塌成同一
        // no-pdf、且普查记行位于 guard 之后——
        // 失败分支零记行、断点不可从 Diag 读
        // （0.9.113 小样装机实证：引擎成功行在
        // 位而普查行全无）。改判：detail 带段
        // 位与字节数、失败分支同落普查行
        // （censusMissing=na + stage=），三态在
        // 探针与 Diag 两面皆可分。
        let byteCount = data?.count ?? 0
        let stage = data == nil ? "no-data"
            : (byteCount == 0 ? "empty" : "unparseable")
        guard let data, !data.isEmpty,
              let doc = PDFDocument(data: data) else {
            for name in names {
                ck(name, false,
                   "no-pdf:\(stage) bytes=\(byteCount)")
            }
            DiagLog.shared.log(.error,
                "EXPORT pdf draw layers censusMissing=na"
                    + " stage=\(stage)"
                    + " bytes=\(byteCount)")
            return
        }
        ck("pdf_draw_made", data.count > 1000,
           "bytes=\(data.count)")
        let pageH = doc.page(at: 0)?.bounds(
            for: .mediaBox).height ?? 0
        ck("pdf_draw_pages",
           doc.pageCount >= 3
               && abs(pageH - 792) < 1,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(pageH.rounded()))")
        func squash(_ s: String) -> String {
            s.filter { !$0.isWhitespace }
        }
        let flat = squash(doc.string ?? "")
        let fragments = drawCensusFragments
        let missing = fragments.filter {
            !flat.contains(squash($0))
        }
        ck("pdf_draw_census", missing.isEmpty,
           missing.isEmpty
               ? "fragments=\(fragments.count)"
               : "missing="
                   + missing.joined(separator: ","))
        let ghost = "自绘不存在的片段"
        ck("pdf_draw_census_absent",
           !flat.contains(ghost), "ghost-absent")
        // 视觉并集（首页 + 末页两趟 OCR）：任一
        // 趟失败只落该趟缺失不判负——两趟皆败才
        // ocr-failed。
        let keyFrags = ["自绘一级题", "自绘图文说明",
                        "自绘尾标"]
        var seen = Set<String>()
        var anyRun = false
        let pageIdxs = [0, doc.pageCount - 1]
        for idx in Set(pageIdxs) {
            if let miss = pdfVisualMissing(
                doc: doc, fragments: keyFrags,
                page: idx) {
                anyRun = true
                for f in keyFrags where !miss.contains(f) {
                    seen.insert(f)
                }
            }
        }
        if anyRun {
            let visualMissing = keyFrags.filter {
                !seen.contains($0)
            }
            ck("pdf_draw_visual", visualMissing.isEmpty,
               visualMissing.isEmpty
                   ? "fragments=\(keyFrags.count)"
                   : "missing=" + visualMissing.joined(
                       separator: ","))
        } else {
            ck("pdf_draw_visual", false, "ocr-failed")
        }
        // 末页背景（T2）：页底三行采样对账合成
        // 期望（图色 ×0.65 + 白面纱 ×0.35，与夹
        // 具落值同式）；页位 = 末页。
        let expect = compositeExpect(
            veil: (1, 1, 1), alpha: 0.35)
        let rows: [Double] = [0.90, 0.94, 0.98]
        let cols: [Double] = (0..<12).map {
            0.04 + 0.92 * Double($0) / 11
        }
        let points = rows.flatMap { y in
            cols.map { x in (x, y) }
        }
        if let m = matchRatio(
            doc: doc, expect: expect, tol: 0.10,
            points: points, page: doc.pageCount - 1) {
            ck("pdf_draw_bg_lastpage",
               m.0 * 20 >= m.1 * 13,
               "match=\(m.0)/\(m.1)")
        } else {
            ck("pdf_draw_bg_lastpage", false,
               "no-render")
        }
        DiagLog.shared.log(
            missing.isEmpty ? .info : .error,
            "EXPORT pdf draw layers censusMissing="
                + "\(missing.count) pages="
                + "\(doc.pageCount)")
    }
}
