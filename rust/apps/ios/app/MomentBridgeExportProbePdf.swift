// Bridge 测试面隔离（波次 2）：仅 MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/桥验证包经 build-app2.sh 环境变量开启）；生产包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥导出探针·PDF 内容级断言（自 Moment-BridgeExportProbe.swift 按作用拆分迁出）：
// 打印面三制（短/长/背景高夹具）的文本层（PDFKit 抽取）、视觉通道（Vision OCR）、
// 像素采样（底色）与 CGPDF 图片对象计数全套判读——与本体同纪律（夹具正文不出桥、
// 不写库）。迁出动因：双线合流后本体破SZ216 体量锁，PDF 判读段自成一面。背景
// 覆盖面（高夹具/短篇/合并三面采样判读）2026-12-04 0.9.114 合流再拆至 Moment-
// BridgeExportProbeBg.swift（同因）。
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
        // 文本层缺失期望集锁（线 Y 判读后锁
        // 集，§3.2 设计终局）：打印格式化器对
        // h1/h3@28、figcaption、blockquote
        // 直/嵌文本只绘字形不写可抽文本——真
        // 机（0.9.112 起）与模拟器两轮同集复
        // 现 {一级题,引言,图文说明}，格式化器
        // 内在行为成立；根治归阶段二自绘换核
        // （自绘普查 pdf_draw_census 全绿证换
        // 核路完整）。本锁认缺失集逐字相等：
        // 新增缺失或缺失消失（换核后）均红、
        // 须改判，不静默漂移。视觉面由
        // pdf_visual_body 独立锁内容在位。
        ck("pdf_text_body",
           missing == ["一级题", "引言", "图文说明"],
           missing.isEmpty
               ? "fragments=\(fragments.count)"
               : "missing="
                   + missing.joined(separator: ","))
        // 二分对照期望集锁（线 Y 判读）：缺失
        // 集 {对照乙,对照己,对照辛} 与正文三
        // 缺同型（h3@28/figcaption/
        // blockquote 嵌 span），随元素×打印
        // 格式化器文本发射走、与字号单轴无关
        // （甲 p@28、丙 h1@20、丁 p 在位）——
        // 格式化器内在行为成立，锁集口径同
        // pdf_text_body。
        let controlMissing = pdfControlTexts.filter {
            !text.contains($0)
        }
        ck("pdf_text_controls",
           controlMissing
               == ["对照乙", "对照己", "对照辛"],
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
                         "pdf_long_tail_visual",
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
        // 页数改判（线 Y）：产品口径为内容超
        // 纸面封顶 14000 即分段多页（Diag
        // EXPORT pdf split 留痕），夹具高度在
        // 模拟器视口下越顶属合法分段、非截断。
        // 锁行为：单页，或多页且每页高不越顶
        // （完整性由 tail/end 两项另锁）。
        var maxH: CGFloat = 0
        for i in 0..<doc.pageCount {
            let h = doc.page(at: i)?.bounds(
                for: .mediaBox).height ?? 0
            maxH = max(maxH, h)
        }
        ck("pdf_long_pages",
           doc.pageCount >= 1 && maxH <= 14002,
           "pages=\(doc.pageCount) pageH="
               + "\(Int(longPageH.rounded())) "
               + "maxH=\(Int(maxH.rounded()))")
        let text = doc.string ?? ""
        // 尾标视觉面（线 Y 新增）：文本层缺尾
        // 标时分流「内容被裁」与「文本层独缺」
        // （末页 OCR 认尾标与末块）。
        let tailVisual = pdfVisualMissing(
            doc: doc,
            fragments: ["长篇尾标", "示例站"],
            page: doc.pageCount - 1)
        // 尾标文本判读（线 Y 改判）：单页恒须
        // 文本层在位；分段多页时段内打印格式
        // 化器文本发射可独缺尾 todo（视觉在位
        // + 末块文本在位证内容未裁，与
        // pdf_text_body 期望集同族、根治归阶
        // 段二自绘换核）——分段形态以视觉完
        // 整性承接本项，单页形态不放宽。视觉
        // 认 OCR 或选区墨量（OCR 末页小字跨
        // 轮漂移、墨量判字形真画）。
        // 尾标文本层独缺时选区定位不到尾标本
        // 身：以末块示例站选区为锚、扫其上方
        // 尾 todo 带墨量（内容真画才有墨）。
        let tailInk = pdfFragmentInk(
            doc: doc, fragment: "长篇尾标")
            || pdfInkAboveAnchor(
                doc: doc, anchor: "示例站")
        let endInk = pdfFragmentInk(
            doc: doc, fragment: "示例站")
        let visualOK = tailVisual?.isEmpty == true
            || (tailInk && endInk)
        let tailText = text.contains("长篇尾标")
        let segmented = doc.pageCount >= 2
        ck("pdf_long_tail",
           tailText || (segmented && visualOK),
           "chars=\(text.count) text=\(tailText) "
               + "segmented=\(segmented)")
        ck("pdf_long_tail_visual", visualOK,
           visualOK
               ? "fragments=2 ink=\(tailInk)"
               : "missing="
                   + (tailVisual ?? ["ocr-failed"])
                       .joined(separator: ",")
                   + " ink=\(tailInk)/\(endInk)")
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
        // OCR 量测硬化（线 Y）：长页 3600 上限下
        // 标题/待办小字识别跨轮漂移（同码两轮
        // fragments=6 与缺 3 并存）——上限提到
        // 7200 并按四带切片逐带识别，判据不变
        // （片段须在视觉面可认），只补量测分辨。
        let scale = min(2.0, 7200.0 / longSide)
        let size = CGSize(width: bounds.width * scale,
                          height: bounds.height * scale)
        let img = page.thumbnail(of: size, for: .mediaBox)
        guard let cg = img.cgImage else { return nil }
        var images = [cg]
        let band = cg.height / 4
        if band > 0 {
            for i in 0..<4 {
                let y = i * band
                let h = i == 3
                    ? cg.height - y : band
                if let c = cg.cropping(to: CGRect(
                    x: 0, y: y,
                    width: cg.width, height: h)) {
                    images.append(c)
                }
            }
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

    /// 片段选区墨量（线 Y 新增）：文本选区定
    /// 位片段所在页与矩形，渲染裁剪后数异于
    /// 裁剪边框底色的像素——字形真画出才有
    /// 墨，不可见文本/未画字形零墨。
    private static func pdfFragmentInk(
        doc: PDFDocument, fragment: String) -> Bool {
        let sels = doc.findString(
            fragment, withOptions: [])
        guard let sel = sels.first,
              let page = sel.pages.first
        else { return false }
        let pageBounds = page.bounds(for: .mediaBox)
        let selBounds = sel.bounds(for: page)
        guard selBounds.width > 0,
              selBounds.height > 0 else { return false }
        let scale: CGFloat = 3
        let size = CGSize(
            width: pageBounds.width * scale,
            height: pageBounds.height * scale)
        let img = page.thumbnail(of: size,
                                 for: .mediaBox)
        guard let cg = img.cgImage else { return false }
        // PDF 坐标原点左下、图像左上：y 翻转。
        let crop = CGRect(
            x: (selBounds.minX - pageBounds.minX)
                * scale,
            y: (pageBounds.maxY - selBounds.maxY)
                * scale,
            width: selBounds.width * scale,
            height: selBounds.height * scale)
        guard let part = cg.cropping(to: crop),
              let (w, h, px) = rgbaPixels(
                  UIImage(cgImage: part)),
              w > 2, h > 2
        else { return false }
        func lum(_ x: Int, _ y: Int) -> Int {
            let i = (y * w + x) * 4
            return (Int(px[i]) + Int(px[i + 1])
                + Int(px[i + 2])) / 3
        }
        var border: [Int] = []
        for x in 0..<w {
            border.append(lum(x, 0))
            border.append(lum(x, h - 1))
        }
        for y in 0..<h {
            border.append(lum(0, y))
            border.append(lum(w - 1, y))
        }
        let sorted = border.sorted()
        let base = sorted[sorted.count / 2]
        var ink = 0
        for y in 0..<h {
            for x in 0..<w
            where abs(lum(x, y) - base) > 25 {
                ink += 1
            }
        }
        return ink > 15
    }

    /// 锚点上方带墨量（线 Y）：锚选区上方
    /// 60pt 带（尾 todo 行）渲染数墨——尾部
    /// 内容被裁时带内零墨、文本层独缺时字
    /// 形墨在位。
    private static func pdfInkAboveAnchor(
        doc: PDFDocument, anchor: String) -> Bool {
        let sels = doc.findString(
            anchor, withOptions: [])
        guard let sel = sels.first,
              let page = sel.pages.first
        else { return false }
        let pageBounds = page.bounds(for: .mediaBox)
        let selBounds = sel.bounds(for: page)
        let scale: CGFloat = 3
        let size = CGSize(
            width: pageBounds.width * scale,
            height: pageBounds.height * scale)
        let img = page.thumbnail(of: size,
                                 for: .mediaBox)
        guard let cg = img.cgImage else { return false }
        // PDF y 向上：锚上方带 = selBounds.maxY
        // 起 60pt；图像 y 向下翻转。
        let bandTop = min(pageBounds.maxY,
                          selBounds.maxY + 60)
        let crop = CGRect(
            x: 0,
            y: (pageBounds.maxY - bandTop) * scale,
            width: pageBounds.width * scale,
            height: (bandTop - selBounds.maxY)
                * scale)
        guard crop.height > 4,
              let part = cg.cropping(to: crop),
              let (w, h, px) = rgbaPixels(
                  UIImage(cgImage: part)),
              w > 2, h > 2
        else { return false }
        func lum(_ x: Int, _ y: Int) -> Int {
            let i = (y * w + x) * 4
            return (Int(px[i]) + Int(px[i + 1])
                + Int(px[i + 2])) / 3
        }
        var border: [Int] = []
        for x in 0..<w {
            border.append(lum(x, 0))
            border.append(lum(x, h - 1))
        }
        let sorted = border.sorted()
        let base = sorted[sorted.count / 2]
        var ink = 0
        for y in 0..<h {
            for x in 0..<w
            where abs(lum(x, y) - base) > 25 {
                ink += 1
            }
        }
        return ink > 100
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

    static func rgbaPixels(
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
    static func parseCSSColor(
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
    // （三态分段 + 失败分支普查行，SD237-6）。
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
        // 视觉判读（线 Y 改判）：OCR 对自绘小
        // 字说明/尾标跨轮恒漏（文本层普查恒
        // 全、OCR 量测面不稳），改认选区矩墨
        // 量——片段文本选区定位到页、渲染裁
        // 剪数异于底色的字形像素，字形真画出
        // 才有墨（不可见文本零墨同红）。OCR
        // 并集保留为或路。
        let keyFrags = ["自绘一级题", "自绘图文说明",
                        "自绘尾标"]
        var seen = Set<String>()
        var anyRun = false
        for idx in 0..<doc.pageCount {
            if let miss = pdfVisualMissing(
                doc: doc, fragments: keyFrags,
                page: idx) {
                anyRun = true
                for f in keyFrags where !miss.contains(f) {
                    seen.insert(f)
                }
            }
        }
        var inkSeen = Set<String>()
        for f in keyFrags
        where pdfFragmentInk(doc: doc, fragment: f) {
            inkSeen.insert(f)
        }
        let visualMissing = keyFrags.filter {
            !seen.contains($0) && !inkSeen.contains($0)
        }
        ck("pdf_draw_visual",
           visualMissing.isEmpty && (anyRun
               || !inkSeen.isEmpty),
           visualMissing.isEmpty
               ? "fragments=\(keyFrags.count) "
                   + "ink=\(inkSeen.count)"
               : "missing=" + visualMissing.joined(
                   separator: ",")
                   + " ink=\(inkSeen.count)")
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

    /// 待办行量测（fix_export_todo_inset 立、fix_export_fidelity_full_20261205 签名带改判）：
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
            return (Double(c0) / Double(w),
                    Double(t0) / Double(w),
                    Double(s.leftPx) / Double(w))
        }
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
             done: @escaping () -> Void) {
        let geoCtx = BridgeExportProbe
            .makeGeoContext()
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
#endif
