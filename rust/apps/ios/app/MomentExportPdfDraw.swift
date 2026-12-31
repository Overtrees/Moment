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
// baseFont（标记语义与编辑页同源）。
// 阶段二引擎面（plan_pdf_selfdraw_stage2
// §三，线 B）：双栏真流（lane 子渲染 + 逐
// 页并排合成，cols=2）、合并文档逐篇起新
// 页各带背景/页眉、URL 图有界异步预取、
// 链接注释（CGPDFContextSetURLForRect）、
// 公式 SVG 栅格 + TeX 不可见衬底（块级真
// 绘 + CTRunDelegate 行内混排）、渲染线程
// 评估登记（见 PdfDrawMaker 注）。逐块绘制
// 在 MomentExportPdfDrawBlocks.swift，本件
// 只持引擎/流式/预取/注释/公式机制。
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
final class PdfDrawMaker {
    func make(ctx: ExportContext, fileName: String,
              completion: @escaping (URL?) -> Void) {
        makeDocuments([ctx], merged: false,
                      fileName: fileName,
                      completion: completion)
    }

    /// 合并文档：ctxs 逐篇起新页（首篇即文档
    /// 首页、无前导空页），每篇自带底色/背景
    /// 图/面纱/页眉，双栏篇走 lane 真流；页数
    /// = 各篇页数和。空集回 nil + 失败行。
    func makeMerged(ctxs: [ExportContext],
                    fileName: String,
                    completion: @escaping (URL?) -> Void) {
        makeDocuments(ctxs, merged: true,
                      fileName: fileName,
                      completion: completion)
    }

    func makeDocuments(
        _ ctxs: [ExportContext], merged: Bool,
        fileName: String,
        completion: @escaping (URL?) -> Void
    ) {
        // 渲染线程评估（阶段二 §三外加项，登记
        // 结论）：CGPDFContext 直建后台化本批不
        // 做、渲染恒主线程。依据：①现行门禁
        // SD237-1/5/7 明锁 UIGraphics 上下文 +
        // 主线程 + End 先于取数三形态，后台化须
        // 先改判三锁（不在本线文件面）；②逐块
        // 绘制遍布 UIColor.setFill / UIImage
        // .draw 当前上下文耦合（Blocks/Media
        // 两文件），直建须全程 PushContext 维
        // 持「当前上下文 == flow.gtx」不变量，
        // 且 FontFactory/Marks 字体缓存的线程
        // 安全未经实证；③耗时大头已移出主线
        // 程——URL 图预取在后台队列、公式 SVG
        // 转换在 ExportMath 串行队列，主线程只
        // 剩栅格与直绘。后台化前置条件（改判
        // 时逐项实证）：三锁改判、字体缓存线程
        // 审计、真机字节/页数/文本层三对账。
        // Diag draw/merged 行 thread=main 记账
        // 本决策（覆盖表登记清单见交付报告）。
        PdfDrawPrefetch.run(ctxs: ctxs) { images in
            DispatchQueue.main.async {
                let url = PdfDrawEngine.render(
                    ctxs: ctxs, merged: merged,
                    prefetched: images,
                    fileName: fileName)
                completion(url)
            }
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

    /// 渲染总入口（单篇 merged=false / 合并
    /// merged=true 同路）：逐篇建 flow（各篇主
    /// 题/背景/页眉独立）→ prepare（双栏篇
    /// lane 子渲染先行，见 PdfDrawFlow）→ 单
    /// 上下文逐篇 emit（篇界即新页）→ 产物守
    /// 门 → Diag 记行 → 落盘。恒主线程调用
    /// （Maker 保证，评估登记见 Maker 注）。
    static func render(ctxs: [ExportContext],
                       merged: Bool,
                       prefetched: [String: UIImage],
                       fileName: String) -> URL? {
        // 失败支受控注入（diag-gap S1）：与自然失败
        // 共用记行出口。
        if PdfFailInject.takeDraw() {
            return failDraw(reason: "inject")
        }
        guard !ctxs.isEmpty else {
            return failDraw(reason: "merged-empty")
        }
        let flows = ctxs.map { ctx in
            PdfDrawFlow(
                ctx: ctx,
                theme: PdfDrawTheme.make(
                    dark: ctx.dark),
                prefetched: prefetched)
        }
        for flow in flows { flow.prepare() }
        if let bad = flows.first(where: {
            $0.failReason != nil
        }) {
            return failDraw(
                reason: bad.failReason ?? "render")
        }
        let data: Data?
        if merged {
            data = renderMergedData(flows: flows)
        } else {
            data = flows[0].renderAll()
        }
        guard let data else {
            return failDraw(
                reason: flows.first(where: {
                    $0.failReason != nil
                })?.failReason ?? "render")
        }
        // emit 期失败（lane 合成等）优先于产物
        // 守门报因：字节可能已成形但内容缺页，
        // 不得以 invalid-output 掩盖真因。
        if let bad = flows.first(where: {
            $0.failReason != nil
        }) {
            return failDraw(
                reason: bad.failReason ?? "render")
        }
        let flow = flows[0]
        let totalPages = flows.reduce(0) {
            $0 + $1.pageCount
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
              pdfPages == totalPages else {
            return failDraw(
                reason: "invalid-output"
                    + " bytes=\(data.count)"
                    + " pages=\(pdfPages)"
                    + "/\(totalPages)")
        }
        // Diag 成功行（覆盖表锚 "EXPORT pdf
        // draw"）：单篇行字段沿阶段一序、尾增
        // mathfail（§三.1）/ links（注释登记
        // 数）/ thread（线程决策记账）；cols
        // 双栏真流改判 2（阶段一 flat 退役，
        // §三.4）。合并行 §三.5 形、计数为各
        // 篇和。prefetch 行由预取段另记。
        let blocks = ctxs.reduce(0) {
            $0 + $1.blocks.count
        }
        let fallback = flows.reduce(0) {
            $0 + $1.fallbackCount
        }
        let mathfail = flows.reduce(0) {
            $0 + $1.mathFailCount
        }
        let links = flows.reduce(0) {
            $0 + $1.linkCount
        }
        if merged {
            DiagLog.shared.log(.trace,
                "EXPORT pdf draw merged"
                    + " docs=\(ctxs.count)"
                    + " pages=\(totalPages)"
                    + " blocks=\(blocks)"
                    + " fallback=\(fallback)"
                    + " mathfail=\(mathfail)"
                    + " links=\(links)"
                    + " bytes=\(data.count)"
                    + " thread=main"
                    + " size=\(Int(pageW))"
                    + "x\(Int(pageH))")
        } else {
            let colsTag = ctxs[0].columns == nil
                ? "1" : "2"
            DiagLog.shared.log(.trace,
                "EXPORT pdf draw"
                    + " pages=\(flow.pageCount)"
                    + " blocks=\(blocks)"
                    + " fallback=\(fallback)"
                    + " cols=\(colsTag)"
                    + " mathfail=\(mathfail)"
                    + " links=\(links)"
                    + " bytes=\(data.count)"
                    + " thread=main"
                    + " size=\(Int(pageW))"
                    + "x\(Int(pageH))")
        }
        let target = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(fileName)
        if (try? data.write(to: target,
                options: .atomic)) != nil {
            return target
        }
        return failDraw(reason: "write")
    }

    /// 合并上下文生命周期：单 PDF 上下文内逐
    /// flow emit（每 flow 首动作即 beginPage，
    /// 篇界新页由构造保证、首篇无前导空页）。
    /// 与单篇 PdfDrawFlow.renderAll 同 End→
    /// 取数序（SD237-7 锁单篇形、本处同纪）；
    /// 两处生命周期并存因 SD237-7 锁 render-
    /// All 体内形态、合并形不入该锁面。
    static func renderMergedData(
        flows: [PdfDrawFlow]) -> Data? {
        let buf = NSMutableData()
        let rect = CGRect(x: 0, y: 0,
                          width: pageW,
                          height: pageH)
        UIGraphicsBeginPDFContextToData(buf, rect, nil)
        guard let c = UIGraphicsGetCurrentContext()
        else {
            UIGraphicsEndPDFContext()
            flows.first?.failReason = "no-context"
            return nil
        }
        for flow in flows {
            flow.emit(into: c)
            if flow.failReason != nil { break }
        }
        UIGraphicsEndPDFContext()
        if flows.contains(where: {
            $0.failReason != nil
        }) {
            return nil
        }
        return buf as Data
    }

    /// draw 失败出口单点（自然失败与受控注入共用）。
    static func failDraw(reason: String) -> URL? {
        DiagLog.shared.log(.error,
            "PDF draw failed: \(reason) src=export-pdf")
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
    /// URL 图预取结果（safe URL 与原文双键，
    /// PdfDrawPrefetch 注入；lane 子 flow 共
    /// 享同一表）。
    let prefetched: [String: UIImage]
    private(set) var pageCount = 0
    // fallbackCount / firstBlock 由逐块绘制扩
    // 展（MomentExportPdfDrawBlocks.swift）读
    // 写，跨文件扩展不可见 private——internal
    // 收口（本类 final、模块内自洽）。
    var fallbackCount = 0
    /// 链接注释登记数（registerLink 受理计，
    /// Diag links 字段；双栏为两 lane 和）。
    var linkCount = 0
    var failReason: String?
    var gtx: CGContext?
    var cursorY: CGFloat = PdfDrawEngine.margin
    var firstBlock = true

    // ── lane（双栏真流，plan §三.4）──
    // 机制：CGPDF 页序不可回访，两 lane 不可
    // 在同一上下文交错直绘——每 lane 先以子
    // flow 独立渲染为整页 PDF（内容落在最终
    // 页坐标、背景/页眉抑制、链接注释只登记
    // 不落），prepare 阶段完成；emit 时逐物
    // 理页并排合成（背景→左 lane 页→右 lane
    // 页→页眉，lane 页以 form XObject 绘入
    // 并裁 lane 列、注释在合成页重登记）。
    // 页数 = 两 lane 页数大者、短 lane 余页
    // 留白（背景仍逐页满幅）。单栏 = 无 lane
    // 退化形：colX/colW/cursor 初值与阶段一
    // 逐值等价、直绘路径不变。
    /// 本 flow 的列几何（单栏 = 内容列；lane
    /// 子 flow = 本 lane 列）。colX/colW 读此。
    var laneX: CGFloat = PdfDrawEngine.margin
    var laneW: CGFloat = PdfDrawEngine.contentW
    /// lane 子渲染标记：抑制背景/页眉、链接
    /// 只登记、块集 = 本 lane 块、首 页顶 =
    /// 页眉底（与单栏首块顶同值）。
    var isLaneRender = false
    var laneBlocks: [BlockState]?
    var firstPageTop: CGFloat =
        PdfDrawEngine.margin
    /// 双栏 prepare 产物（两 lane PDF 字节 +
    /// 子 flow，注释登记在其内）。
    var laneData: [Data] = []
    var laneFlows: [PdfDrawFlow] = []
    /// lane 注释登记表（页序 0 基 + 页坐标矩
    /// 形，合成时重登记；单栏直绘不入表）。
    var recordedLinks:
        [(page: Int, url: URL, rect: CGRect)] = []
    /// lane 逐页内容底（页序 0 基）：合成面中
    /// 分隔线高认两 lane 该页内容底大者（与
    /// HTML .export-columns 容器高 = 高栏同
    /// 义），短页不把线拖到页底边距。
    var lanePageBottoms: [CGFloat] = []
    /// 公式渲染缓存（同篇 lane 间共享：同式
    /// 只栅格一次、失败只计一次 mathfail）。
    let mathCache: PdfMathCache

    var isDualLane: Bool {
        !isLaneRender && ctx.columns?.count == 2
    }
    /// 公式失败计数（唯一式计，Diag mathfail）。
    var mathFailCount: Int { mathCache.failCount }

    init(ctx: ExportContext, theme: PdfDrawTheme,
         prefetched: [String: UIImage] = [:],
         mathCache: PdfMathCache = PdfMathCache()) {
        self.ctx = ctx
        self.theme = theme
        self.prefetched = prefetched
        self.mathCache = mathCache
        // 导出主题边距档：流几何认主题边距
        // （默认档与现行逐值相等）。
        self.cursorY = theme.margin
        self.laneX = theme.margin
        self.laneW = themeContentW
        self.firstPageTop = theme.margin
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

    /// 主题内容宽/底（边距档派生）。
    var themeContentW: CGFloat {
        PdfDrawEngine.pageW - theme.margin * 2
    }
    var themeContentBottom: CGFloat {
        PdfDrawEngine.pageH - theme.margin
    }
    var contentX: CGFloat { theme.margin }
    var contentW: CGFloat {
        themeContentW
    }
    var contentTop: CGFloat {
        theme.margin
    }
    var remaining: CGFloat {
        themeContentBottom - cursorY
    }

    /// 双栏 prepare：两 lane 子渲染（须在外层
    /// PDF 上下文开启前完成——UIGraphics 上下
    /// 文栈不嵌套，lane 上下文逐个开/关后外层
    /// 才开）。单栏/lane 子 flow 为空操作。失
    /// 败置 failReason、引擎据此回 nil。
    /// 列几何：gap = 内容宽 × 7.7562%（快照
    /// .export-columns gap 单源，% 对容器宽；
    /// plan §三.4 的 24pt 系旧边距口径、几何
    /// 收敛后以 CSS 现值为准，不立第二个数），
    /// 列宽 = (内容宽 − gap)/2，左列 x=边距、
    /// 右列 x=边距+列宽+gap。lane 首页顶 =
    /// 边距+headerH+4k（drawHeader 落 cursor
    /// 同式：页眉全宽在 lane 之外，§三.4）。
    func prepare() {
        guard isDualLane, laneData.isEmpty,
              let cols = ctx.columns else { return }
        let gap = themeContentW
            * 7.7562 / 100
        let w = (themeContentW - gap) / 2
        for (i, blocks) in cols.enumerated() {
            let lane = PdfDrawFlow(
                ctx: ctx, theme: theme,
                prefetched: prefetched,
                mathCache: mathCache)
            lane.isLaneRender = true
            lane.laneBlocks = blocks
            lane.laneX = theme.margin
                + CGFloat(i) * (w + gap)
            lane.laneW = w
            lane.firstPageTop = theme.margin
                + theme.headerH + 4 * scaleK
            guard let data = lane.renderAll() else {
                failReason = lane.failReason
                    ?? "lane-render"
                return
            }
            laneData.append(data)
            laneFlows.append(lane)
        }
        // 计数聚合：fallback/links 为两 lane 和
        // （mathfail 经共享 mathCache 天然单计）。
        fallbackCount = laneFlows.reduce(0) {
            $0 + $1.fallbackCount
        }
        linkCount = laneFlows.reduce(0) {
            $0 + $1.linkCount
        }
    }

    /// 本篇 emit 入已开启的 PDF 上下文（当前
    /// 上下文须为 c——UIColor/UIImage 当前上
    /// 下文耦合的不变量，单篇 renderAll 与合
    /// 并 renderMergedData 两调用方保证）。
    /// 首动作 beginPage：合并篇界新页、首篇无
    /// 前导空页皆由构造保证。
    func emit(into c: CGContext) {
        gtx = c
        if isDualLane {
            emitDualLane()
        } else {
            beginPage()
            if isLaneRender {
                // lane 首页顶落页眉底（页眉由合
                // 成面全宽绘制）；续页 beginPage
                // 复位边距顶，与单栏续页同值。
                cursorY = firstPageTop
            } else {
                drawHeader()
            }
            for b in laneBlocks ?? ctx.blocks {
                drawBlock(b)
                firstBlock = false
            }
            if isLaneRender,
               lanePageBottoms.count < pageCount {
                lanePageBottoms.append(cursorY)
            }
        }
        gtx = nil
    }

    /// 双栏合成：逐物理页 背景→两 lane 页→
    /// （首页）页眉。lane 页内容已在最终页坐
    /// 标，合成变换仅抵消 UIGraphics 上下文
    /// 的 y 翻转（drawPDFPage 在翻转 CTM 下会
    /// 倒置，须反翻后绘入），并裁至本 lane
    /// 列（左右各放 2pt 容 run 底色外扩、列
    /// 间 gap 远大于此不串列）。注释在合成页
    /// 按登记表重登记（坐标不变）。
    func emitDualLane() {
        var docs: [CGPDFDocument] = []
        for data in laneData {
            guard let provider = CGDataProvider(
                      data: data as CFData),
                  let doc = CGPDFDocument(provider)
            else {
                failReason = "lane-compose"
                return
            }
            docs.append(doc)
        }
        guard docs.count == 2, let c = gtx else {
            failReason = "lane-compose"
            return
        }
        let pages = max(docs[0].numberOfPages,
                        docs[1].numberOfPages)
        for i in 0..<pages {
            beginPage()
            for li in 0..<2
            where i < docs[li].numberOfPages {
                if let page = docs[li].page(
                    at: i + 1) {
                    let lane = laneFlows[li]
                    c.saveGState()
                    c.translateBy(
                        x: 0,
                        y: PdfDrawEngine.pageH)
                    c.scaleBy(x: 1, y: -1)
                    c.clip(to: CGRect(
                        x: lane.laneX - 2, y: 0,
                        width: lane.laneW + 4,
                        height: PdfDrawEngine.pageH))
                    c.drawPDFPage(page)
                    c.restoreGState()
                }
                for link in laneFlows[li]
                    .recordedLinks
                where link.page == i {
                    c.setURL(link.url as CFURL,
                        for: Self.pdfRect(link.rect))
                }
            }
            // 中分隔线（2026-12-28 与 HTML 主
            // 路同画法）：栏界只认页心中线 1pt、
            // 两栏等宽且 gap 对称围绕中线（列
            // 几何 prepare 单点），栏自身零边框
            // 零额外内距；线高 = 本页两 lane 内
            // 容底大者，首页顶认页眉底、续页顶
            // 认边距顶（与 lane 首块顶同账）。
            // 文档边距恒 margin（16/393 比例
            // 基准），不随编辑面横屏 66/7 改。
            let divTop = i == 0
                ? theme.margin
                    + theme.headerH + 4 * scaleK
                : theme.margin
            let divBottom = min(
                themeContentBottom,
                laneFlows.compactMap {
                    i < $0.lanePageBottoms.count
                        ? $0.lanePageBottoms[i] : nil
                }.max() ?? themeContentBottom)
            if divBottom > divTop {
                theme.border.setFill()
                c.fill(CGRect(
                    x: PdfDrawEngine.pageW / 2 - 0.5,
                    y: divTop, width: 1,
                    height: divBottom - divTop))
            }
            if i == 0 {
                // 页眉全宽压 lane 之上（lane 内
                // 容自页眉底起、本无重叠，压序
                // 为防御性单点）。
                cursorY = theme.margin
                drawHeader()
            }
        }
    }

    /// 页坐标（左上原点、y 向下，绘制口径）
    /// → PDF 注释矩形（左下原点）：注释不受
    /// CTM 翻转影响、恒页空间，须手工翻 y。
    static func pdfRect(_ r: CGRect) -> CGRect {
        CGRect(x: r.minX,
               y: PdfDrawEngine.pageH - r.maxY,
               width: r.width, height: r.height)
    }

    func renderAll() -> Data? {
        // 双栏 lane 子渲染先于本上下文开启
        // （prepare 空操作于单栏/lane 子 flow；
        // 引擎合并路已 prepare 时此处幂等跳过）。
        prepare()
        if failReason != nil { return nil }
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
        emit(into: c)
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
    func beginPage() {
        // lane 换页前登记本页内容底（中线高
        // 账，见 lanePageBottoms）；首入 page-
        // Count=0 不登记。
        if isLaneRender, pageCount > 0,
           lanePageBottoms.count < pageCount {
            lanePageBottoms.append(cursorY)
        }
        UIGraphicsBeginPDFPageWithInfo(
            CGRect(x: 0, y: 0,
                   width: PdfDrawEngine.pageW,
                   height: PdfDrawEngine.pageH), nil)
        pageCount += 1
        cursorY = contentTop
        // lane 子渲染背景抑制：背景由合成面逐
        // 物理页统一绘制（两 lane 各绘一遍会双
        // 倍面纱/图层叠加）；lane 页保持透明底。
        guard let c = gtx, !isLaneRender else {
            return
        }
        let pageRect = CGRect(
            x: 0, y: 0, width: PdfDrawEngine.pageW,
            height: PdfDrawEngine.pageH)
        // 页底色整页（平色逐页满幅）。
        PdfDrawTheme.parseColor(
            theme.tokens.pageBg(dark: ctx.dark)
                ?? ctx.pageBgCSS)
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

    func newPage() {
        beginPage()
    }

    /// cover 绘图（图按目标矩形 cover 缩放居中、
    /// 超出裁切）：调用方负责 clip（如需圆角）。
    func drawCover(_ img: UIImage,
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
    func drawHeader() {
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
           !safeImageUrl(url: u).isEmpty,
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
        // 胶囊内字体随 k 缩放（fix_pdf_pill_
        // scale_20261225）：与 --font-title/
        // --font-meta cqw 单源同式（编辑页字号
        // × 页宽/393），旧绝对字号在 612 纸面
        // 相对缩水约 64%。
        let titleBase = TitleTextField.fieldFont()
        let titleFont = titleBase.withSize(
            titleBase.pointSize * k)
        let metaBase = Marks.dynFont(
            size: 10, style: .caption2)
        let metaFont = metaBase.withSize(
            metaBase.pointSize * k)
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
            - titleH - 3 * k - metaH) / 2
        drawCenteredLine(
            text: shown, font: titleFont,
            color: theme.textMain,
            cx: pageW / 2, topY: ty, width: innerW,
            lineHeight: titleH)
        ty += titleH + 3 * k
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

    enum Glyph { case back, dots }

    func drawControlCircle(center: CGPoint,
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
    func drawDino(in avRect: CGRect) {
        guard let c = gtx else { return }
        let box: CGFloat = avRect.width * 60 / 72
        let scale = box / 512
        let ox = avRect.midX - box / 2
        let oy = avRect.maxY - box
            + avRect.width * 10 / 72
        c.setLineCap(.round)
        c.setLineJoin(.round)
        let line = DinoView.strokeWidth(
            dark: theme.dark)
        let outline = DinoView.whiteOutlineWidth(
            dark: theme.dark)
        // 白边层（仅浅色 outline=4）：白线
        // 22+2×4=30 先画，原色层覆上，与
        // DinoView 头像面同单点同形。
        let layers: [(UIColor, CGFloat)] =
            outline > 0
            ? [(UIColor.white, line + 2 * outline),
               (theme.iconMuted, line)]
            : [(theme.iconMuted, line)]
        for (color, width) in layers {
            color.setStroke()
            c.setLineWidth(width * scale)
            for d in DinoView.paths {
                if let p = Self.cgPath(
                    fromSVGPath: d, scale: scale,
                    origin: CGPoint(x: ox, y: oy)) {
                    c.addPath(p)
                    c.strokePath()
                }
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


