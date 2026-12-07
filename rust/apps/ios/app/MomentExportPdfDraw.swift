// ── 导出 PDF 自绘出口（阶段一小样，plan_pdf_
// selfdraw_20261204）：CoreText 直绘 CGPDF-
// Context 替代打印格式化器——用户 2026-12-04
// 裁 D1=B（一并收齐 T1 真分页 / T2 背景逐页
// 一致 / T3 文本层全量可抽取；定因：打印格式
// 化器对 figcaption 全形态 / 标题@28 /
// blockquote 非裸形态只绘字形不记文本、打印
// 面内无根治点，fix_pdf_probe_diagnosis §一）。
// 承载合规前证：0.9.108 乙案补录器同写出面
// （CGPDFContext + CoreText 字体）真机
// textMissing=0；字体一律经 Marks/FontFactory
// 工厂单点取真实字体对象（字体身份命门，
// fix_pdf_append_realdevice）。
// 输入 = ExportContext（与 HTML/MD 生成器同
// 一真值），不经 HTML 中转；文本归因复用编
// 辑面单点 Marks.attributed/withRhythm/
// baseFont（标记语义与编辑页同源）。阶段一
// 为平行路径：生产 PdfMaker（打印面）不动，
// 本件只供桥探针小样调用；阶段二换核生产面。
// 本文件禁 WebKit 导入（自绘与 WebView 零
// 耦合，SD237 锁守）。
import Foundation
import UIKit
import CoreText
import CoreGraphics

/// 自绘主题：色/半径经令牌单点（T / Radius，
/// 与 ExportTheme.vars 同调用面）；计算标量
/// （胶囊高/页眉高/正文字重）经 vars 字面值解
/// 析（vars 为其单点真值，不另抄公式）。
struct PdfDrawTheme {
    let dark: Bool
    let textMain: UIColor
    let textSecondary: UIColor
    let textMuted: UIColor
    let border: UIColor
    let glassControlBg: UIColor
    let glassControlBorder: UIColor
    let glassContentBg: UIColor
    let glassContentBorder: UIColor
    let codeBg: UIColor
    let accent: UIColor
    let iconMuted: UIColor
    let quoteBar: UIColor
    let radiusQuote: CGFloat
    let radiusBlock: CGFloat
    let radiusCard: CGFloat
    let radiusPill: CGFloat
    let pillH: CGFloat
    /// 页眉坞栈高（fix_export_fidelity_full_
    /// 20261205）：--header-h 已改 calc(cqw 栈
    /// + px 胶囊）不可直解——自绘面以同式自
    /// 组：坞栈 85（top 7 + 头像 72 + gap 6）
    /// × k（页宽/编辑页基准宽 393）+ pillH
    /// （字体派生、px 解析不变）。
    let headerH: CGFloat
    /// 待办圆径（fix_export_todo_inset 立、
    /// 20261205 单位改判）：--todo-d 已改 cqw
    /// 发出（编辑页宽比例量），经 parseVW 按
    /// 纸面宽折 pt（= 编辑页值 × k）；派生单
    /// 点仍在 ExportTheme。
    let todoD: CGFloat
    /// vars 全表（callout 变体色等长尾取数面）。
    let varsMap: [String: String]

    static func make(dark: Bool) -> PdfDrawTheme {
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        func rz(_ c: UIColor) -> UIColor {
            c.resolvedColor(with: traits)
        }
        var pillH: CGFloat = 66
        var todoD: CGFloat = 22
        var map: [String: String] = [:]
        for (k, v) in ExportTheme.vars(dark: dark) {
            map[k] = v
            if k == "--pill-h", let n = parsePt(v) {
                pillH = n
            }
            if k == "--todo-d", let n = parseVW(v) {
                todoD = n
            }
        }
        // 页眉高自组（85k + pillH，见 headerH
        // 字段注）：k 与 PdfDrawFlow.scaleK 同
        // 一派生（页宽/393），两处同式。
        let headerH = 85 * (PdfDrawEngine.pageW
            / 393) + pillH
        return PdfDrawTheme(
            dark: dark,
            textMain: rz(T.textMainUI),
            textSecondary: rz(T.textSecondaryUI),
            textMuted: rz(T.quoteTextUI),
            border: rz(T.borderSoftUI),
            glassControlBg: rz(T.glassControlTintUI),
            glassControlBorder: rz(T.glassBorderUI),
            glassContentBg: rz(T.contentBgUI),
            glassContentBorder: rz(T.borderSoftUI),
            codeBg: rz(T.codeBgUI),
            accent: rz(T.linkBlueUI),
            iconMuted: rz(T.iconMutedUI),
            quoteBar: rz(T.quoteBarUI),
            radiusQuote: Radius.quote,
            radiusBlock: Radius.block,
            radiusCard: Radius.cardS,
            radiusPill: Radius.titleCapsule,
            pillH: pillH, headerH: headerH,
            todoD: todoD,
            varsMap: map)
    }

    /// vars 字面值取 pt 数（"28px" / "16.5px"）。
    static func parsePt(_ s: String) -> CGFloat? {
        let t = s.hasSuffix("px") ? String(s.dropLast(2)) : s
        return Double(t).map { CGFloat($0) }
    }

    /// vars cqw 字面值折 pt（"5.5980cqw" → 值
    /// × 纸面宽/100；fix_export_fidelity_full_
    /// 20261205 立 vw 形、fix_export_print_
    /// scale_20261205 改判 cqw：自绘面无布局
    /// 视口分家、折算式不变——值 × 页宽/100
    /// （页宽即自绘面的页面包装层实宽），393
    /// 基准下 = 编辑页值 × 页宽/393。函数名
    /// 沿用 parseVW（PR234-26 锁名不动）。
    static func parseVW(_ s: String) -> CGFloat? {
        let t = s.hasSuffix("cqw")
            ? String(s.dropLast(3))
            : (s.hasSuffix("vw")
                ? String(s.dropLast(2)) : s)
        return Double(t)
            .map { CGFloat($0) * PdfDrawEngine.pageW / 100 }
    }

    /// CSS 色字面 → UIColor（ExportContextBuilder
    /// .cssColor 出口两形：#rrggbb / rgba(r,g,b,a)）。
    static func parseColor(_ s: String) -> UIColor {
        let t = s.trimmingCharacters(in: .whitespaces)
        if t.hasPrefix("#"), t.count == 7,
           let v = Int(t.dropFirst(), radix: 16) {
            return UIColor(
                red: CGFloat((v >> 16) & 0xff) / 255,
                green: CGFloat((v >> 8) & 0xff) / 255,
                blue: CGFloat(v & 0xff) / 255, alpha: 1)
        }
        let nums = t.filter { "0123456789,.".contains($0) }
            .split(separator: ",").compactMap {
                Double($0)
            }
        guard nums.count >= 3 else { return .black }
        return UIColor(red: CGFloat(nums[0]) / 255,
                       green: CGFloat(nums[1]) / 255,
                       blue: CGFloat(nums[2]) / 255,
                       alpha: nums.count >= 4
                           ? CGFloat(nums[3]) : 1)
    }
}

/// HTML → PDF 的自绘等价物：ExportContext →
/// PDF（阶段一小样入口，接口与 PdfMaker 同形
/// ——异步回调、失败回 nil 不产坏文件）。
final class PdfDrawMaker {
    func make(ctx: ExportContext, fileName: String,
              completion: @escaping (URL?) -> Void) {
        // 渲染恒主线程（fix_pdf_draw_probe_
        // chain 决策保留：与 PdfMaker 同口径；
        // 阶段二若需后台渲染须改走 CGPDFContext
        // 直建、不经 UIGraphics 上下文栈）。注：
        // 该线「后台队列致字节未成形」的因果判
        // 读已被 0.9.114 装机证伪——主线程构建
        // 同症（invalid-output bytes=32105
        // pages=0/5）；字节无效真因在 renderAll
        // 取数序（End 前快照未成形字节），见
        // renderAll 内注与 SD237-7。
        DispatchQueue.main.async {
            let url = PdfDrawEngine.render(
                ctx: ctx, fileName: fileName)
            completion(url)
        }
    }
}

/// 自绘渲染引擎（纸面/流式布局/逐块绘制）。
enum PdfDrawEngine {
    // 纸面（设计报告 §三）：Letter 612×792。
    // 单高页形态自此退役（T1）。
    // 内容边距 = 编辑页比例规格（fix_export_
    // fidelity_full_20261205 改判，用户
    // 2026-12-05 裁导出几何按编辑页宽比例
    // 复刻）：编辑页列内缩 16 / 基准宽 393 →
    // 纸面 margin = 612 × 16/393 ≈ 24.92、内
    // 容列 ≈ 562.2（91.86%）；与格式化器
    // shell padding-inline 4.0712% 同一规格
    // 的自绘形态（PR234-21 规格绑定锁改判
    // 同批）。旧同账 61.35（16mm + 16px 打
    // 印管线推导）退役——其列宽比 79.95% 与
    // 编辑页 91.86% 的差即 0.9.117 装机实报
    // 「正文左内缩仍不足」的量尺根源。
    static let pageW: CGFloat = 612
    static let pageH: CGFloat = 792
    static let margin: CGFloat = pageW * 16 / 393
    static var contentW: CGFloat {
        pageW - margin * 2
    }
    static var contentBottom: CGFloat {
        pageH - margin
    }

    static func render(ctx: ExportContext,
                       fileName: String) -> URL? {
        // 失败支受控注入（diag-gap S1）：与自然失败
        // 共用记行出口。
        if PdfFailInject.takeDraw() {
            return failDraw(reason: "inject")
        }
        let theme = PdfDrawTheme.make(dark: ctx.dark)
        let flow = PdfDrawFlow(ctx: ctx, theme: theme)
        let data = flow.renderAll()
        guard let data else {
            return failDraw(
                reason: flow.failReason ?? "render")
        }
        // 产物有效性守门（同定因）：字节非空且
        // CGPDF 可解析、解析页数与流式计数一
        // 致才算成功——旧判据只看 Swift 侧计数
        // 与文件写成功，未成形字节被当成功交
        // 付、成功行与真产物脱钩。坏产物自此在
        // 源头落 invalid-output 失败行回 nil，
        // 成功行必对应可解析真产物（附字节数）。
        var pdfPages = 0
        if let provider = CGDataProvider(
               data: data as CFData),
           let doc = CGPDFDocument(provider) {
            pdfPages = doc.numberOfPages
        }
        guard data.count > 0, pdfPages > 0,
              pdfPages == flow.pageCount else {
            return failDraw(
                reason: "invalid-output"
                    + " bytes=\(data.count)"
                    + " pages=\(pdfPages)"
                    + "/\(flow.pageCount)")
        }
        let colsTag = ctx.columns == nil
            ? "1" : "flat"
        DiagLog.shared.log(.trace,
            "EXPORT pdf draw pages=\(flow.pageCount)"
                + " blocks=\(ctx.blocks.count)"
                + " fallback=\(flow.fallbackCount)"
                + " cols=\(colsTag)"
                + " bytes=\(data.count)"
                + " size=\(Int(pageW))x\(Int(pageH))")
        let target = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(fileName)
        if (try? data.write(to: target,
                options: .atomic)) != nil {
            return target
        }
        return failDraw(reason: "write")
    }

    /// draw 失败出口单点（自然失败与受控注入共用）。
    private static func failDraw(reason: String) -> URL? {
        DiagLog.shared.log(.error,
            "PDF draw failed: \(reason)")
        return nil
    }

    /// data: URL → UIImage（解码走 MediaDecode
    /// 单点，MS205 口径；键以内容哈希合成——同
    /// 字节同图、缓存命中无害）。
    static func decodeImage(
        dataURL: String) -> UIImage? {
        guard let comma = dataURL.firstIndex(of: ","),
              dataURL[..<comma].contains(";base64")
        else { return nil }
        let b64 = String(
            dataURL[dataURL.index(after: comma)...])
        guard let data = Data(base64Encoded: b64),
              !data.isEmpty else { return nil }
        return MediaDecode.image(
            for: ImageSourceKey(
                fileId: nil,
                urlString: "pdfdraw:\(data.hashValue)"),
            data: data, maxPixel: nil)
    }

    /// 文件表条目图（fileId 直读口径与 Export-
    /// Files.decodedImage 同路优先；无 fileId 时
    /// 回落 dataURL 解码）。
    static func image(for entry: ExportFileEntry?)
        -> UIImage? {
        guard let entry else { return nil }
        return decodeImage(dataURL: entry.dataURL)
    }
}

/// 流式布局器：页/光标状态 + 逐块绘制。坐标
/// 全程 UIKit 口径（页内左上原点、y 向下）；
/// CoreText 帧绘制在段内翻转单点收口。
final class PdfDrawFlow {
    let ctx: ExportContext
    let theme: PdfDrawTheme
    private(set) var pageCount = 0
    // fallbackCount / firstBlock 由逐块绘制扩
    // 展（MomentExportPdfDrawBlocks.swift）读
    // 写，跨文件扩展不可见 private——internal
    // 收口（本类 final、模块内自洽）。
    var fallbackCount = 0
    var failReason: String?
    private var gtx: CGContext?
    private var cursorY: CGFloat = PdfDrawEngine.margin
    var firstBlock = true

    init(ctx: ExportContext, theme: PdfDrawTheme) {
        self.ctx = ctx
        self.theme = theme
    }

    /// 编辑页比例缩放因子（fix_export_
    /// fidelity_full_20261205）：k = 纸面宽 /
    /// 编辑页基准宽 393——全部横向几何量与
    /// chrome 尺寸经 k 派生（编辑页 pt 值 ×
    /// k），字体与纵向量不入 k（字号跟随 App
    /// 当前档、纵向沿字体流）。逐块绘制扩展
    /// （MomentExportPdfDrawBlocks）共用本点。
    var scaleK: CGFloat {
        PdfDrawEngine.pageW / 393
    }

    private var contentX: CGFloat { PdfDrawEngine.margin }
    private var contentW: CGFloat {
        PdfDrawEngine.contentW
    }
    private var contentTop: CGFloat {
        PdfDrawEngine.margin
    }
    private var remaining: CGFloat {
        PdfDrawEngine.contentBottom - cursorY
    }

    func renderAll() -> Data? {
        let buf = NSMutableData()
        let rect = CGRect(x: 0, y: 0,
                          width: PdfDrawEngine.pageW,
                          height: PdfDrawEngine.pageH)
        UIGraphicsBeginPDFContextToData(buf, rect, nil)
        guard let c = UIGraphicsGetCurrentContext()
        else {
            // 上下文已开启：失败路也须显式 End
            // 弹出图形栈（与成功路同序收口）。
            UIGraphicsEndPDFContext()
            failReason = "no-context"
            return nil
        }
        gtx = c
        beginPage()
        drawHeader()
        // 双栏阶段一单栏流（数据序 = ctx.blocks
        // 拼接序；真双栏归阶段二，Diag cols 记账）。
        for b in ctx.blocks {
            drawBlock(b)
            firstBlock = false
        }
        // 字节成形序（2026-12-04 二次装机定因，
        // fix_pdf_draw_invalid_bytes）：PDF 文档
        // 的页树/目录/交叉引用只在 EndPDFContext
        // 时落盘——取数必须在 End 之后。旧形
        // defer End + return buf as Data：返回值
        // 先于 defer 物化，NSMutableData→Data 桥
        // 接快照取到的是未成形字节（内容流在位
        // 32KB、页树未落），CGPDF 解析恒 0 页，
        // 与线程无关（主线程同症、114 装机实
        // 证）。生产面 MomentExportPdf 同 API 的
        // End→取数序为仓内对照。SD237-7 锁此序，
        // defer End 形态为负对照。
        UIGraphicsEndPDFContext()
        gtx = nil
        return buf as Data
    }

    // ── 页与背景（T2：逐页满幅）──
    private func beginPage() {
        UIGraphicsBeginPDFPageWithInfo(
            CGRect(x: 0, y: 0,
                   width: PdfDrawEngine.pageW,
                   height: PdfDrawEngine.pageH), nil)
        pageCount += 1
        cursorY = contentTop
        guard let c = gtx else { return }
        let pageRect = CGRect(
            x: 0, y: 0, width: PdfDrawEngine.pageW,
            height: PdfDrawEngine.pageH)
        // 页底色整页（平色逐页满幅）。
        PdfDrawTheme.parseColor(ctx.pageBgCSS)
            .setFill()
        c.fill(pageRect)
        // 背景图逐页 cover + 面纱匀色（编辑页逐
        // 屏呈现同向）。
        if let bg = ctx.bgImageDataURL,
           let img = PdfDrawEngine.decodeImage(
               dataURL: bg) {
            drawCover(img, in: pageRect)
            let veil = PdfDrawTheme.parseColor(
                ctx.bgVeilCSS).withAlphaComponent(
                    CGFloat(ctx.bgVeilAlpha))
            veil.setFill()
            c.fill(pageRect)
        }
    }

    private func newPage() {
        beginPage()
    }

    /// cover 绘图（图按目标矩形 cover 缩放居中、
    /// 超出裁切）：调用方负责 clip（如需圆角）。
    private func drawCover(_ img: UIImage,
                           in rect: CGRect) {
        guard let c = gtx else { return }
        let iw = img.size.width, ih = img.size.height
        guard iw > 0, ih > 0 else { return }
        let scale = max(rect.width / iw, rect.height / ih)
        let w = iw * scale, h = ih * scale
        let r = CGRect(x: rect.midX - w / 2,
                       y: rect.midY - h / 2,
                       width: w, height: h)
        c.saveGState()
        c.clip(to: rect)
        img.draw(in: r)
        c.restoreGState()
    }

    // ── 页眉 chrome（第一页流首；几何经
    // scaleK 比例派生，fix_export_fidelity_
    // full_20261205）──
    private func drawHeader() {
        guard let c = gtx else { return }
        let top = cursorY
        let pageW = PdfDrawEngine.pageW
        let k = scaleK
        // 返回 / 更多圆钮（46 玻璃圆 + 字形，
        // 位移与尺寸同乘 k）。
        drawControlCircle(
            center: CGPoint(x: (16 + 23) * k,
                            y: top + (7 + 23) * k),
            glyph: .back)
        drawControlCircle(
            center: CGPoint(x: pageW - (16 + 23) * k,
                            y: top + (7 + 23) * k),
            glyph: .dots)
        // 头像 72 圆（自定义图 cover / 恐龙线稿）。
        let avSize: CGFloat = 72 * k
        let avRect = CGRect(
            x: pageW / 2 - avSize / 2, y: top + 7 * k,
            width: avSize, height: avSize)
        let avPath = UIBezierPath(
            ovalIn: avRect).cgPath
        theme.glassControlBg.setFill()
        c.addPath(avPath)
        c.fillPath()
        c.saveGState()
        c.addPath(avPath)
        c.clip()
        if let u = ctx.avatarDataURL,
           !ExportURLGuard.safeImage(u).isEmpty,
           let img = PdfDrawEngine.decodeImage(
               dataURL: u) {
            drawCover(img, in: avRect)
        } else {
            drawDino(in: avRect)
        }
        c.restoreGState()
        theme.glassControlBorder.setStroke()
        c.addPath(avPath)
        c.setLineWidth(0.5)
        c.strokePath()
        // 标题胶囊（高 pillH、标题 + meta 居中）。
        let titleFont = TitleTextField.fieldFont()
        let metaFont = Marks.dynFont(
            size: 10, style: .caption2)
        let shown = Self.shownTitle(ctx.displayTitle)
        let titleW = Self.lineWidth(
            text: shown, font: titleFont)
        let metaW = Self.lineWidth(
            text: ctx.subtitle, font: metaFont)
        let pillW = min(max(max(titleW, metaW)
                            + 40 * k,
                            66 * k), pageW - 124 * k)
        let pillRect = CGRect(
            x: pageW / 2 - pillW / 2,
            y: top + 7 * k + avSize + 6 * k,
            width: pillW, height: theme.pillH)
        let pillPath = UIBezierPath(
            roundedRect: pillRect,
            cornerRadius: theme.radiusPill).cgPath
        theme.glassControlBg.setFill()
        c.addPath(pillPath)
        c.fillPath()
        theme.glassControlBorder.setStroke()
        c.addPath(pillPath)
        c.setLineWidth(0.5)
        c.strokePath()
        // 胶囊内文（clip 后逐行单行帧绘制）。
        c.saveGState()
        c.addPath(pillPath)
        c.clip()
        let titleH = titleFont.lineHeight * 1.3
        let metaH = metaFont.lineHeight * 1.2
        let innerW = pillW - 40 * k
        var ty = pillRect.minY + (theme.pillH
            - titleH - 3 - metaH) / 2
        drawCenteredLine(
            text: shown, font: titleFont,
            color: theme.textMain,
            cx: pageW / 2, topY: ty, width: innerW,
            lineHeight: titleH)
        ty += titleH + 3
        drawCenteredLine(
            text: ctx.subtitle, font: metaFont,
            color: theme.textSecondary,
            cx: pageW / 2, topY: ty, width: innerW,
            lineHeight: metaH)
        c.restoreGState()
        // 首块顶（同批改判）：坞底 + 正文顶间隙
        // 4k——旧 +28 系格式化器旧页眉下距的镜
        // 像值、该面已改判 0，镜像同批退役。
        cursorY = top + theme.headerH + 4 * k
    }

    private enum Glyph { case back, dots }

    private func drawControlCircle(center: CGPoint,
                                   glyph: Glyph) {
        guard let c = gtx else { return }
        let k = scaleK
        let rect = CGRect(x: center.x - 23 * k,
                          y: center.y - 23 * k,
                          width: 46 * k, height: 46 * k)
        let path = UIBezierPath(ovalIn: rect).cgPath
        theme.glassControlBg.setFill()
        c.addPath(path)
        c.fillPath()
        theme.glassControlBorder.setStroke()
        c.addPath(path)
        c.setLineWidth(0.5)
        c.strokePath()
        theme.textSecondary.setStroke()
        theme.textSecondary.setFill()
        switch glyph {
        case .back:
            // chevron（24 框 polyline 15 18 9 12
            // 15 6，绘 22 见方、线宽 2.5 同比；
            // 22/11/2.5 同乘 k）。
            let s: CGFloat = 22 * k / 24
            let ox = center.x - 11 * k
            let oy = center.y - 11 * k
            c.setLineWidth(2.5 * s)
            c.setLineCap(.round)
            c.setLineJoin(.round)
            c.beginPath()
            c.move(to: CGPoint(x: ox + 15 * s,
                               y: oy + 18 * s))
            c.addLine(to: CGPoint(x: ox + 9 * s,
                                  y: oy + 12 * s))
            c.addLine(to: CGPoint(x: ox + 15 * s,
                                  y: oy + 6 * s))
            c.strokePath()
        case .dots:
            let s: CGFloat = 22 * k / 24
            for gx in [5.0, 12.0, 19.0] {
                let r = CGRect(
                    x: center.x - 11 * k
                        + CGFloat(gx) * s - 2 * s,
                    y: center.y - 11 * k + 12 * s
                        - 2 * s,
                    width: 4 * s, height: 4 * s)
                c.fillEllipse(in: r)
            }
        }
    }

    /// 恐龙线稿（DinoView.paths 同源 path 数据、
    /// CG 解析同 M/L/C 令牌集）：线稿边 = 头
    /// 像边 ×60/72、下移 = 头像边 ×10/72、描
    /// 边 iconMuted（快照兜底同形；比例派生
    /// fix_export_fidelity_full_20261205）。
    private func drawDino(in avRect: CGRect) {
        guard let c = gtx else { return }
        let box: CGFloat = avRect.width * 60 / 72
        let scale = box / 512
        let ox = avRect.midX - box / 2
        let oy = avRect.maxY - box
            + avRect.width * 10 / 72
        theme.iconMuted.setStroke()
        c.setLineWidth(22 * scale)
        c.setLineCap(.round)
        c.setLineJoin(.round)
        for d in DinoView.paths {
            if let p = Self.cgPath(
                fromSVGPath: d, scale: scale,
                origin: CGPoint(x: ox, y: oy)) {
                c.addPath(p)
                c.strokePath()
            }
        }
    }

    /// 极简 SVG path → CGPath（仅 M/L/C，与
    /// DinoView.parse 同令牌口径的 CG 形态）。
    static func cgPath(fromSVGPath d: String,
                       scale s: CGFloat,
                       origin o: CGPoint) -> CGPath? {
        let path = CGMutablePath()
        let tokens = d.replacingOccurrences(
                of: ",", with: " ")
            .split(whereSeparator: {
                $0 == " " || $0 == "\n"
            }).map(String.init)
        var i = 0
        var cmd = ""
        func num() -> CGFloat {
            defer { i += 1 }
            return (CGFloat(Double(tokens[i]) ?? 0)) * s
        }
        while i < tokens.count {
            if tokens[i].allSatisfy({ $0.isLetter }) {
                cmd = tokens[i]
                i += 1
                if cmd == "M" {
                    let x = num(), y = num()
                    path.move(to: CGPoint(
                        x: o.x + x, y: o.y + y))
                    cmd = "L"
                }
                continue
            }
            switch cmd {
            case "L":
                let x = num(), y = num()
                path.addLine(to: CGPoint(
                    x: o.x + x, y: o.y + y))
            case "C":
                let x1 = num(), y1 = num()
                let x2 = num(), y2 = num()
                let x = num(), y = num()
                path.addCurve(
                    to: CGPoint(x: o.x + x, y: o.y + y),
                    control1: CGPoint(
                        x: o.x + x1, y: o.y + y1),
                    control2: CGPoint(
                        x: o.x + x2, y: o.y + y2))
            default:
                i += 1
            }
        }
        return path
    }

    /// 呈现标题（编辑页非编辑态口径：超 10 标
    /// 量截断 + …，与 ExportChrome 同式）。
    static func shownTitle(_ full: String) -> String {
        guard full.unicodeScalars.count > 10
        else { return full }
        var out = ""
        var n = 0
        for sc in full.unicodeScalars {
            if n >= 10 { break }
            out.unicodeScalars.append(sc)
            n += 1
        }
        return out + "…"
    }

    static func lineWidth(text: String,
                          font: UIFont) -> CGFloat {
        let attr = NSAttributedString(
            string: text, attributes: [.font: font])
        let line = CTLineCreateWithAttributedString(
            attr as CFAttributedString)
        return ceil(CGFloat(
            CTLineGetTypographicBounds(line, nil, nil,
                                       nil)))
    }
}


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

    private var contentTopY: CGFloat {
        PdfDrawEngine.margin
    }

    /// 一帧绘制（翻转配方单点：帧 path 置原点、
    /// CTM 平移至帧左下 + y 翻转；run 底色/删
    /// 除线先行、字形后行）。
    private func drawSegment(setter: CTFramesetter,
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
        drawRunDecorations(frame: frame, in: c)
        CTFrameDraw(frame, c)
        c.restoreGState()
    }

    /// run 级装饰（帧坐标系）：底色矩形（高亮/
    /// 行内代码/删除线底，Marks 已以 .back-
    /// groundColor 归因）圆角 3 先行；删除线
    /// CoreText 不渲、手工补线（编辑面 TextKit
    /// 口径的近似，登记于设计报告）。
    private func drawRunDecorations(frame: CTFrame,
                                    in c: CGContext) {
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
            }
        }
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
    var colX: CGFloat { PdfDrawEngine.margin }
    var colW: CGFloat { PdfDrawEngine.contentW }
    func forceNewPage() { newPage() }

}
