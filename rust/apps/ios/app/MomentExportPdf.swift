// ── 导出 PDF 出口（2026-12-04 整链重构，
// refactor_pdf_single_pass）：PdfMaker 单次生
// 成——离屏 WKWebView 加载与 HTML 出口同一份
// 文档，经 viewPrintFormatter 打印面由
// UIPrintPageRenderer 绘入 CGPDFContext 一次
// 成文：正文以真实文本算子 + CoreGraphics 合
// 规嵌入子集字体（带 ToUnicode）落盘，文本层
// 按构造可被 PDFKit 抽取，不再有生成后补录。
// ── 沿革（证据层，详见 docs/reports/
// refactor_pdf_single_pass_20261204.md）：旧链
// = createPDF 产出 + 文本层补录装置（乙案补录
// → 增量叠加 → 字体改名，四层叠加）：createPDF
// 对 h1/blockquote/figcaption 类 run 只绘字形
// 不写可抽文本（0.9.107 装机定叉甲支 proven、
// 丢失层在 createPDF 写出内、HTML 与抽取两端
// 无罪），补录装置真机恒回落（0.9.111 装机判
// 读表第三支命中）——用户 2026-12-04 改判整
// 链重构、补录装置整套删除。打印面
// 的分页等价性缺口（fix_pdf_text_layer 评估）
// 以「单长页纸面 + 打印面几何与屏面对齐」消
// 解：纸面 = 内容实测尺寸一页成文，版式/底色/
// 卡面/字重/语言/双栏与 createPDF 屏面形态一
// 致，export_probe 57 项判据不动。
import Foundation
import WebKit
import UIKit
import PDFKit
import CoreText

/// 单长页打印渲染器：纸面与可打印区同为内容
/// 实测矩形（全出血——文档自身 CSS 提供内距，
/// 与屏面布局同一内容盒），分页器只出一页。
private final class PdfSinglePageRenderer:
    UIPrintPageRenderer {
    var pageRectValue: CGRect = .zero
    override var paperRect: CGRect { pageRectValue }
    override var printableRect: CGRect { pageRectValue }
}


/// PDF 失败支受控注入（diag-gap S1）：仅桥探针
/// `export_fail_probe` 置位；生产路径恒为 none。
/// take* 取走即清，避免残留毒化后续导出。
enum PdfFailInject {
    enum Mode {
        case none
        case createZeroPages
        case createRender
        case nav
        case draw
    }
    private static let lock = NSLock()
    private static var mode: Mode = .none

    static func arm(_ m: Mode) {
        lock.lock(); mode = m; lock.unlock()
    }
    static func clear() { arm(.none) }

    /// 取走 create 注入；回失败原因字面（与自然
    /// 失败支同形：`zero pages` / `render`）。
    static func takeCreateReason() -> String? {
        lock.lock(); defer { lock.unlock() }
        switch mode {
        case .createZeroPages:
            mode = .none; return "zero pages"
        case .createRender:
            mode = .none; return "render"
        default:
            return nil
        }
    }
    static func takeNav() -> Bool {
        lock.lock(); defer { lock.unlock() }
        if mode == .nav { mode = .none; return true }
        return false
    }
    static func takeDraw() -> Bool {
        lock.lock(); defer { lock.unlock() }
        if mode == .draw { mode = .none; return true }
        return false
    }
}

/// HTML → PDF（离屏 WKWebView + 打印面单次
/// 生成，原生等价路）。
final class PdfMaker: NSObject, WKNavigationDelegate {
    private var web: WKWebView?
    /// 自绘生成器持有（换核入口异步回调前强引，
    /// 与消费方持有本件同式）。
    private var drawMaker: PdfDrawMaker?
    private var fileName = "export.pdf"
    private var done: ((URL?) -> Void)?
    /// 文档含背景图层（make 入口按标记判定、决
    /// 策记行读此——背景覆盖面的装机判读以渲染
    /// 行 bg 标记 + 纸面尺寸与探针采样互证）。
    private var hasBgLayer = false
    // 内容尺寸落定等待（2026-12-04 长文档定
    // 因：didFinish 只保证导航完成、不保证首
    // 次布局落定——长文档在 didFinish 同步单
    // 读 scrollView.contentSize 恒为 0、命中
    // 「empty content size」硬失败（0.9.112 装
    // 机实报、Diag 原因行定层）；短夹具布局早
    // 落定故探针未覆盖。改判：挂窗后轮询尺寸
    // 至连续两读不变（落定）才量测生成，等待
    // 有界、超时取末次非零值续行、恒零才失败。
    /// 渲染读数回调（探针可观测性，2026-12-04）：
    /// 生成成功后回格式化器页数与落定拍数——两
    /// 值此前只入 Diag 记行、桥侧须另查日志才
    /// 能判读分页几何；经此回调进探针 payload，
    /// 单次探针即自带判别（生产消费方不设、nil
    /// 无副作用）。
    var onRenderInfo: ((Int, Int) -> Void)?
    private var settleWork: DispatchWorkItem?
    private var settleLast = CGSize.zero
    private var settleStable = 0
    private var settleTicks = 0
    /// 落定轮询单拍时长与总上限（拍数）：56
    /// 拍 × 90ms ≈ 5s——探针 15s 兜底内留足
    /// 生成余量，用户面导出亦不至久等。
    private static let settleMaxTicks = 56
    /// 页高上限 14000pt（PDF 兼容 14400 安全
    /// 值）。超限策略（用户 2026-12-09 改判）：
    /// 不整体缩小——优先 1:1 单长页；超限在
    /// 块边界分割为多页长页（JS 量测正文直接
    /// 子块分组、逐段单页渲染、PDFKit 合并），
    /// 每段同背景/排版连贯；单块本身超一页
    /// 的段走打印分片（break-inside:avoid 守
    /// 块/卡/行，超大块被迫行边界分片）。
    private static let pageHeightCap: CGFloat = 14000
    private var segmentQueue: [(html: String,
                                oversize: Bool)] = []
    private var segmentDatas: [Data] = []
    private var segmentPages = 0
    private var segmentSettleTicks = 0
    private var inSegmentRun = false

    /// 生产入口（2026-12-09 改判）：html 打印
    /// 单长页优先——与 HTML 导出同一份文档
    /// （ExportHtml.document，含标题胶囊/副行/
    /// 头像/返回/更多/背景/卡片全 chrome），
    /// PDF 与 HTML 1:1 由构造保证、整篇合成
    /// 一页不分页切割；自绘链降为失败回落
    /// （保留不删，用户 2026-12-07 裁定）。
    /// 此前自绘优先为平行重实现：Letter 分页
    /// + 胶囊几何未随 scaleK 缩放等逐项漂移，
    /// 用户实报胶囊副行/音乐卡异常。路由记行
    /// route=print / route=fallback-draw。
    func make(ctx: ExportContext, fileName: String,
              completion: @escaping (URL?) -> Void) {
        make(html: ExportHtml.document(ctx: ctx),
             fileName: fileName) { [weak self] url in
            if let url {
                DiagLog.shared.log(.info,
                    "EXPORT pdf route=print reason=ok")
                completion(url)
                return
            }
            DiagLog.shared.log(.info,
                "EXPORT pdf route=fallback-draw"
                    + " reason=print-failed src=export-pdf")
            guard let self else { completion(nil); return }
            let maker = PdfDrawMaker()
            self.drawMaker = maker
            maker.make(ctx: ctx, fileName: fileName) {
                [weak self] url2 in
                self?.drawMaker = nil
                completion(url2)
            }
        }
    }

    /// 合并生产入口：同改判——mergedDocument
    /// 打印单长页优先（逐篇顺序堆叠、各带页
    /// 眉/底色/背景，page-break 中和见
    /// make(html:)），失败整单回落自绘合并。
    func makeMerged(ctxs: [ExportContext],
                    fileName: String,
                    completion: @escaping (URL?) -> Void) {
        guard let first = ctxs.first else {
            DiagLog.shared.log(.info,
                "EXPORT pdf route=fallback"
                    + " reason=empty-ctxs src=export-pdf")
            completion(nil)
            return
        }
        if ctxs.count == 1 {
            make(ctx: first, fileName: fileName,
                 completion: completion)
            return
        }
        make(html: ExportHtml.mergedDocument(
                ctxs: ctxs, pageBreaks: true),
             fileName: fileName) { [weak self] url in
            if let url {
                DiagLog.shared.log(.info,
                    "EXPORT pdf route=print reason=ok"
                        + " docs=\(ctxs.count)")
                completion(url)
                return
            }
            DiagLog.shared.log(.info,
                "EXPORT pdf route=fallback-draw"
                    + " reason=print-failed"
                    + " docs=\(ctxs.count) src=export-pdf")
            guard let self else { completion(nil); return }
            let maker = PdfDrawMaker()
            self.drawMaker = maker
            maker.makeMerged(ctxs: ctxs,
                             fileName: fileName) {
                [weak self] url2 in
                self?.drawMaker = nil
                completion(url2)
            }
        }
    }

    /// html 打印链（回落面）：自绘失败时由
    /// make(ctx:)/makeMerged(ctxs:) 转入；桥探
    /// 针打印面判读亦经此（验收线处置）。
    func make(html: String, fileName: String,
              completion: @escaping (URL?) -> Void) {
        self.fileName = fileName
        done = completion
        // 失败支受控注入（diag-gap S1）：走与自然
        // 失败同一记行出口，不改成功面判据。
        if let reason = PdfFailInject.takeCreateReason() {
            failCreate(reason: reason)
            return
        }
        if PdfFailInject.takeNav() {
            failNav(NSError(
                domain: "PdfFailInject", code: 1,
                userInfo: [NSLocalizedDescriptionKey:
                    "inject"]))
            return
        }
        hasBgLayer = html.contains(
            "class=\"export-bg\"")
        let wv = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 612, height: 792))
        wv.navigationDelegate = self
        web = wv
        // 打印面消费分页指令（屏面渲染不消费）：
        // 合并文档逐篇 section 的内联 page-break
        // 在生成面单点中和为 auto——合并 PDF 保
        // 现行出货形态（单长页内逐篇顺序堆叠、各
        // 篇底色/页眉随 section 自带），不因换渲
        // 染面激活分页。
        var singlePageHtml = html.replacingOccurrences(
            of: "page-break-before:always",
            with: "page-break-before:auto")
        // 超限分片守卫（仅打印面消费）：块/卡/
        // 表行不切，单块超一页被迫行边界分片；
        // 单长页模式无分片、零影响。
        singlePageHtml = singlePageHtml
            .replacingOccurrences(
                of: "</head>",
                with: "<style>@media print{"
                    + ".editor-body>*,"
                    + ".moment-export-header"
                    + "{break-inside:avoid}"
                    + "li,tr{break-inside:avoid}"
                    + "p{orphans:2;widows:2}}"
                    + "</style></head>")
        wv.loadHTMLString(singlePageHtml, baseURL: nil)
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        beginSettle(wv)
    }

    /// 尺寸落定等待入口：先挂窗（打印 formatter
    /// 须 WebView 在窗口层级内才产出页面、布局
    /// 亦随挂载推进；未挂载可产空白/零页）——渲
    /// 染期临时挂入 key window 隐形呈现，毕由
    /// finish 单点摘除。挂窗后启落定轮询（幂等：
    /// 重入 didFinish 不重开）。
    private func beginSettle(_ wv: WKWebView) {
        if wv.window == nil, let win = Self.keyWindow() {
            win.addSubview(wv)
            wv.alpha = 0
        }
        guard settleWork == nil else { return }
        settleLast = .zero
        settleStable = 0
        settleTicks = 0
        scheduleSettlePoll(wv)
    }

    private func scheduleSettlePoll(_ wv: WKWebView) {
        let work = DispatchWorkItem { [weak self] in
            self?.settlePoll(wv)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.09, execute: work)
    }

    /// 落定轮询单拍：读 scrollView.contentSize，
    /// 宽高皆正且与上拍等值（±0.5pt）记一稳定
    /// 拍、连续两拍即落定收口生成；尺寸仍在变
    /// （长文档布局推进 / data: 图解码撑高）则
    /// 续等。达上限：末次非零则以末值生成（宁
    /// 出件不误报失败，决策记行 settle 读数留
    /// 痕）、恒零才落「empty content size」。
    private func settlePoll(_ wv: WKWebView) {
        guard web === wv, done != nil else { return }
        settleTicks += 1
        let size = wv.scrollView.contentSize
        if size.width > 0, size.height > 0,
           abs(size.width - settleLast.width) <= 0.5,
           abs(size.height - settleLast.height) <= 0.5 {
            settleStable += 1
        } else {
            settleStable = 0
        }
        if size.width > 0, size.height > 0 {
            settleLast = size
        }
        if settleStable >= 2 {
            settleWork = nil
            settled(wv, content: settleLast)
            return
        }
        if settleTicks >= Self.settleMaxTicks {
            settleWork = nil
            // 恒零走 renderData 的空尺寸分支收口
            // （失败原因行单点、不在此另写第二份）。
            settled(wv, content: settleLast)
            return
        }
        scheduleSettlePoll(wv)
    }

    /// 落定分流：段运行中逐段渲染续队列；首
    /// 落定不超限单页直出；超限先 JS 块边界
    /// 分组（成功且多段进段运行），分组失败
    /// 或单段超大块回落打印分片（纸面封顶、
    /// 逐页 1:1，不缩小）。
    private func settled(_ wv: WKWebView,
                         content: CGSize) {
        if inSegmentRun {
            renderSegment(wv, content: content)
            return
        }
        if content.height + 2 <= Self.pageHeightCap
            || content.height <= 0 {
            finishRender(wv, content: content)
            return
        }
        wv.evaluateJavaScript(Self.segmentJS) {
            [weak self] result, _ in
            guard let self, self.web === wv,
                  self.done != nil else { return }
            let segs = (result as? [[String: Any]])?
                .compactMap { d -> (String, Bool, Int)? in
                    guard let h = d["html"] as? String
                    else { return nil }
                    return (h,
                            (d["oversize"] as? Int) == 1,
                            (d["height"] as? Int) ?? 0)
                } ?? []
            if segs.count >= 2 {
                DiagLog.shared.log(.info,
                    "EXPORT pdf split segments="
                        + "\(segs.count) heights="
                        + segs.map { "\($0.2)" }
                            .joined(separator: ",")
                        + " oversize="
                        + "\(segs.filter { $0.1 }.count)")
                self.inSegmentRun = true
                self.segmentQueue = segs.map {
                    (html: $0.0, oversize: $0.1)
                }
                self.segmentDatas = []
                self.segmentPages = 0
                self.segmentSettleTicks = self.settleTicks
                self.loadNextSegment(wv)
            } else {
                DiagLog.shared.log(.info,
                    "EXPORT pdf split fallback"
                        + " reason=segment-js"
                        + " segments=\(segs.count) src=export-pdf")
                self.finishRender(wv, content: content)
            }
        }
    }

    private func loadNextSegment(_ wv: WKWebView) {
        guard let next = segmentQueue.first else {
            mergeSegments()
            return
        }
        settleWork?.cancel()
        settleWork = nil
        settleLast = .zero
        settleStable = 0
        settleTicks = 0
        wv.loadHTMLString(next.html, baseURL: nil)
    }

    private func renderSegment(_ wv: WKWebView,
                               content: CGSize) {
        let r = renderData(wv, content: content)
        segmentSettleTicks += settleTicks
        guard let data = r.data else {
            failCreate(reason: r.reason ?? "render")
            return
        }
        segmentDatas.append(data)
        segmentPages += r.pages
        segmentQueue.removeFirst()
        loadNextSegment(wv)
    }

    /// 段合并：PDFKit 逐页拼入首段文档，页框
    /// 逐段原样（各段高 ≤ 上限、1:1）。
    private func mergeSegments() {
        inSegmentRun = false
        guard let first = segmentDatas.first,
              let doc = PDFDocument(data: first) else {
            failCreate(reason: "segment-merge")
            return
        }
        for data in segmentDatas.dropFirst() {
            guard let part = PDFDocument(data: data)
            else {
                failCreate(reason: "segment-merge")
                return
            }
            for i in 0..<part.pageCount {
                if let page = part.page(at: i) {
                    doc.insert(page,
                               at: doc.pageCount)
                }
            }
        }
        guard let merged = doc.dataRepresentation()
        else {
            failCreate(reason: "segment-merge")
            return
        }
        DiagLog.shared.log(.trace,
            "EXPORT pdf render path=print-split"
                + " pages=\(doc.pageCount)"
                + " settle=\(segmentSettleTicks)"
                + " bg=\(hasBgLayer ? 1 : 0)")
        onRenderInfo?(doc.pageCount,
                      segmentSettleTicks)
        writeAndFinish(merged)
    }

    private func finishRender(_ wv: WKWebView,
                              content: CGSize) {
        let r = renderData(wv, content: content)
        guard let data = r.data else {
            failCreate(reason: r.reason ?? "render")
            return
        }
        DiagLog.shared.log(.trace,
            "EXPORT pdf render path=print"
                + " pages=\(r.pages)"
                + " rawpages=\(r.rawPages)"
                + " settle=\(settleTicks)"
                + " bg=\(hasBgLayer ? 1 : 0)"
                + " size=\(Int(content.width))x"
                + "\(Int(content.height))")
        onRenderInfo?(r.pages, settleTicks)
        writeAndFinish(data)
    }

    private func writeAndFinish(_ data: Data) {
        var url: URL?
        let target = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(fileName)
        if (try? data.write(to: target,
                options: .atomic)) != nil {
            url = target
        }
        finish(url)
    }

    /// 块边界分组 JS：逐篇（合并 section / 单
    /// 篇 page）量测正文直接子块跨高（至下一
    /// 块顶，含边距），贪心分组每段 ≤ 上限
    /// （首段含页眉、续段 24pt 顶距、段底
    /// 40pt 与壳底距同值）；段文档克隆整文档
    /// 只留本段块（背景层/壳/样式随克隆，续
    /// 段去页眉）。单块超预算独占一段并标
    /// oversize（渲染走分片）。
    private static let segmentJS = """
    (function(){
    var CAP=14000,TOP=24,BOT=40;
    var secs=[].slice.call(document.querySelectorAll('.moment-export-section'));
    var wraps=secs.length?secs:[document.querySelector('.moment-export-page')];
    if(!wraps[0])return null;
    var out=[];
    for(var s=0;s<wraps.length;s++){
     var wrap=wraps[s];
     var shell=wrap.querySelector('.moment-export-shell');
     var body=shell?shell.querySelector('.editor-body'):null;
     if(!shell||!body)return null;
     var header=shell.querySelector('.moment-export-header');
     var kids=[].slice.call(body.children);
     var wTop=wrap.getBoundingClientRect().top+window.scrollY;
     var headH=header?(header.getBoundingClientRect().bottom+window.scrollY-wTop):0;
     var spans=kids.map(function(k,i){
       var r=k.getBoundingClientRect();
       var top=r.top+window.scrollY;
       var bot=(i+1<kids.length)?(kids[i+1].getBoundingClientRect().top+window.scrollY):(r.bottom+window.scrollY+(parseFloat(getComputedStyle(k).marginBottom)||0));
       return {h:bot-top};
     });
     var groups=[],cur=[],curH=0,first=true;
     for(var i=0;i<kids.length;i++){
       var budget=CAP-(first?headH:TOP)-BOT;
       if(cur.length&&curH+spans[i].h>budget){groups.push(cur);cur=[];curH=0;first=false;}
       cur.push(i);curH+=spans[i].h;
     }
     if(cur.length||!groups.length)groups.push(cur);
     for(var g=0;g<groups.length;g++){
       var doc=document.documentElement.cloneNode(true);
       var wraps2=doc.querySelectorAll(secs.length?'.moment-export-section':'.moment-export-page');
       var wrap2=wraps2[s];
       var bodyEl=doc.querySelector('body');
       bodyEl.innerHTML='';bodyEl.appendChild(wrap2);
       wrap2.style.pageBreakBefore='auto';
       wrap2.style.marginTop='0';
       wrap2.style.borderTop='none';
       var shell2=wrap2.querySelector('.moment-export-shell');
       var body2=shell2.querySelector('.editor-body');
       var keep={};groups[g].forEach(function(i){keep[i]=1;});
       [].slice.call(body2.children).forEach(function(k,i){if(!keep[i])k.remove();});
       if(g>0){var hd=shell2.querySelector('.moment-export-header');if(hd)hd.remove();shell2.style.paddingTop=TOP+'px';}
       var segH=(g===0?headH:TOP)+groups[g].reduce(function(a,i){return a+spans[i].h;},0)+BOT;
       out.push({html:'<!doctype html>'+doc.outerHTML,height:Math.round(segH),oversize:segH>CAP?1:0});
     }
    }
    return out;
    })()
    """

    /// 打印面单次生成：纸面以已落定实测的内容
    /// 尺寸起步（高 +2pt 吸收布局量化误差），
    /// 再按格式化器页数收敛——屏面实测只是打
    /// 印内容高的估计，报多页即估计偏低；旧形
    /// 逐页堆叠出的尾段没有任何绘画者（背景
    /// 绘画域止于内容高、不及堆叠总高，fix_
    /// pdf_bgcanvas 代码层定因 C3）。改以页数
    /// ×纸面高为新纸面重排至单页（有界 3
    /// 轮、纸面封顶上限），纸面 ≥ 打印内容
    /// 高、绘画域 = 页框由构造恒立。内容本
    /// 身超上限（单块超大段 / 分组回落）走
    /// 分片：纸面封顶、格式化器逐页 1:1 各
    /// 成 PDF 页，不缩小。收敛不成（仍多页）
    /// 同走逐页 1:1 出件（不误报失败）。失
    /// 败回原因字面，记行由调用方单点。
    private func renderData(_ wv: WKWebView,
                            content: CGSize)
        -> (data: Data?, pages: Int,
            rawPages: Int, reason: String?) {
        var failReason: String? = nil
        var pages = 0
        var rawPages = 0
        var data: NSMutableData? = nil
        if content.width <= 0 || content.height <= 0 {
            failReason = "empty content size"
        } else {
            let pageW = content.width
            var pageH = min(content.height + 2,
                            Self.pageHeightCap)
            // 纸面收敛（定因见函数头注）：报多页
            // 即放大纸面重排（封顶上限），原始页
            // 数留 rawPages 入记行供判读收敛是否
            // 生效。每轮重建渲染器与格式化器：
            // 191 固定包实证同渲染器只改纸面时
            // 页数缓存不随纸面更新（放大后页数
            // 纹丝不动、旧守卫回落基线出 4 页小
            // 纸面），新鲜格式化器按新纸面重排
            // 才收敛。内容超上限时纸面已封顶、
            // 跳过收敛直接分片。
            func makeRenderer()
                -> PdfSinglePageRenderer {
                let r = PdfSinglePageRenderer()
                r.pageRectValue = CGRect(
                    x: 0, y: 0, width: pageW,
                    height: pageH)
                r.addPrintFormatter(
                    wv.viewPrintFormatter(),
                    startingAtPageAt: 0)
                return r
            }
            var renderer = makeRenderer()
            if content.height + 2
                <= Self.pageHeightCap {
                // 先倍增探单页纸面高上界，再二分
                // 收敛到最小单页纸面：只倍增会把
                // 纸面放大到打印内容高近两倍（页
                // 眉区判读与 OCR 缩放随之漂移，
                // 191 固定包实证），最小单页纸面
                // ≈ 打印内容高才是目标几何。
                var lo = pageH
                var hi: CGFloat? = nil
                for _ in 0..<4 {
                    let n = renderer.numberOfPages
                    if n <= 0 { break }
                    if rawPages == 0 { rawPages = n }
                    if n == 1 { hi = pageH; break }
                    lo = pageH
                    pageH = min(pageH * CGFloat(n),
                                Self.pageHeightCap)
                    renderer = makeRenderer()
                    if pageH >= Self.pageHeightCap {
                        if renderer.numberOfPages
                            == 1 {
                            hi = pageH
                        }
                        break
                    }
                }
                if let hiBound = hi {
                    var hiV = hiBound
                    for _ in 0..<8 {
                        if hiV - lo <= 2 { break }
                        let mid = (lo + hiV) / 2
                        pageH = mid
                        renderer = makeRenderer()
                        if renderer.numberOfPages
                            == 1 {
                            hiV = mid
                        } else {
                            lo = mid
                        }
                    }
                    pageH = hiV
                    renderer = makeRenderer()
                }
            }
            pages = renderer.numberOfPages
            if rawPages == 0 { rawPages = pages }
            if pages <= 0 {
                failReason = "zero pages"
            } else {
                // 逐格式化器页 1:1 各成 PDF 页：
                // 单页收敛时即整篇一页；分片时每
                // 页纸面高封顶、样式连贯不缩小。
                let outRect = CGRect(
                    x: 0, y: 0, width: pageW,
                    height: pageH)
                let buf = NSMutableData()
                UIGraphicsBeginPDFContextToData(
                    buf, outRect, nil)
                renderer.prepare(forDrawingPages:
                    NSRange(location: 0, length: pages))
                for i in 0..<pages {
                    UIGraphicsBeginPDFPageWithInfo(
                        outRect, nil)
                    renderer.drawPage(at: i, in: outRect)
                }
                UIGraphicsEndPDFContext()
                data = buf
            }
        }
        return (data as Data?, pages, rawPages,
                failReason)
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    private func finish(_ url: URL?) {
        settleWork?.cancel()
        settleWork = nil
        inSegmentRun = false
        segmentQueue = []
        segmentDatas = []
        web?.removeFromSuperview()
        web = nil
        done?(url)
        done = nil
    }

    func webView(_ wv: WKWebView, didFail navigation: WKNavigation!,
                 withError error: Error) {
        // 失败原因本体记行（AUD-E-05③），同生成
        // 失败面口径。
        failNav(error)
    }

    /// create 失败出口单点（自然失败与受控注入共用）。
    private func failCreate(reason: String) {
        DiagLog.shared.log(.error,
            "PDF make create failed:  src=export-pdf" + reason)
        finish(nil)
    }

    /// nav 失败出口单点（didFail 与受控注入共用）。
    private func failNav(_ error: Error) {
        DiagLog.shared.log(.error,
            "PDF make nav failed: \(error) src=export-pdf")
        finish(nil)
    }
}

/// HTML 分享预览图渲染（任务25）：与 HTML 出口
/// 同一份文档离屏 WKWebView 按编辑页宽（393pt，
/// shell min(100%,1120px) 在此宽与真机编辑页同
/// 排版）加载，尺寸落定后 takeSnapshot 首屏
/// （393×640pt @2x）供分享面板 LPLinkMetadata
/// ——卡块内容/宽高比与实际样式 1:1，不再依赖
/// 系统 QuickLook 缩略图渲染（cqw 几何在其面
/// 失效、卡空白）。失败回 nil，调用方回落裸
/// URL 系统缩略图（不阻断分享）。等待有界：
/// 落定轮询上限约 5s（与 PdfMaker 同拍数口径），
/// 超时以末帧快照续行。决策记行 EXPORT share
/// preview ok/fallback。
final class ExportSharePreviewRenderer: NSObject,
    WKNavigationDelegate {
    private var web: WKWebView?
    private var done: ((UIImage?) -> Void)?
    private var settleWork: DispatchWorkItem?
    private var settleLast = CGSize.zero
    private var settleStable = 0
    private var settleTicks = 0
    private static var retained:
        Set<ExportSharePreviewRenderer> = []

    static func render(
        html: String,
        completion: @escaping (UIImage?) -> Void) {
        let r = ExportSharePreviewRenderer()
        retained.insert(r)
        r.done = { image in
            retained.remove(r)
            completion(image)
        }
        let wv = WKWebView(frame: CGRect(
            x: 0, y: 0, width: 393, height: 420))
        wv.navigationDelegate = r
        wv.isOpaque = false
        r.web = wv
        wv.loadHTMLString(html, baseURL: nil)
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        if wv.window == nil,
           let win = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) {
            // 离屏挂载（alpha=0 快照捕获为空白，
            // 模拟器实证）：移出屏外保 alpha=1，
            // takeSnapshot 才绘真实内容。
            wv.frame.origin.y = win.bounds.height + 10
            win.addSubview(wv)
        }
        guard settleWork == nil else { return }
        schedulePoll(wv)
    }

    func webView(_ wv: WKWebView,
                 didFail navigation: WKNavigation!,
                 withError error: Error) {
        finish(nil, reason: "nav")
    }

    private func schedulePoll(_ wv: WKWebView) {
        let work = DispatchWorkItem { [weak self] in
            self?.poll(wv)
        }
        settleWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.09, execute: work)
    }

    private func poll(_ wv: WKWebView) {
        guard web === wv, done != nil else { return }
        settleTicks += 1
        let size = wv.scrollView.contentSize
        if size.width > 0, size.height > 0,
           abs(size.width - settleLast.width) <= 0.5,
           abs(size.height - settleLast.height) <= 0.5 {
            settleStable += 1
        } else {
            settleStable = 0
        }
        if size.width > 0, size.height > 0 {
            settleLast = size
        }
        if settleStable >= 2 || settleTicks >= 56 {
            settleWork = nil
            // 尺寸落定≠绘制落定：等文档与图片解码
            // 完成再快照（卡图 data: 解码慢于布局），
            // 有界等待、超时以末帧续行。
            waitPaint(wv, tries: 0)
            return
        }
        schedulePoll(wv)
    }

    private func waitPaint(_ wv: WKWebView, tries: Int) {
        guard web === wv, done != nil else { return }
        if tries >= 33 {
            snapshot(wv)
            return
        }
        wv.evaluateJavaScript(
            "document.readyState==='complete'"
            + "&&[...document.images]"
            + ".every(i=>i.complete)") {
            [weak self] result, _ in
            guard let self else { return }
            if (result as? Bool) == true {
                // 解码完成后再给一拍合成落定。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.25) {
                    [weak self] in self?.snapshot(wv)
                }
            } else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.15) {
                    [weak self] in
                    self?.waitPaint(wv, tries: tries + 1)
                }
            }
        }
    }

    private func snapshot(_ wv: WKWebView) {
        let cfg = WKSnapshotConfiguration()
        cfg.rect = CGRect(x: 0, y: 0,
                          width: 393, height: 420)
        cfg.snapshotWidth = 786
        wv.takeSnapshot(with: cfg) { [weak self] image, _ in
            guard let self else { return }
            if let image {
                DiagLog.shared.log(.info,
                    "EXPORT share preview ok "
                    + "px=\(Int(image.size.width * image.scale))"
                    + "x\(Int(image.size.height * image.scale))"
                    + " ticks=\(self.settleTicks)")
                self.finish(image, reason: nil)
            } else {
                self.finish(nil, reason: "snapshot")
            }
        }
    }

    private func finish(_ image: UIImage?,
                        reason: String?) {
        if let reason {
            DiagLog.shared.log(.warn,
                "EXPORT share preview fallback "
                + "reason=\(reason) src=export-pdf")
        }
        settleWork?.cancel()
        settleWork = nil
        web?.removeFromSuperview()
        web = nil
        let cb = done
        done = nil
        cb?(image)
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

    /// PDF 原子占位变换单点：Marks.attributed
    /// 的 attachment 面 CoreText 不渲——含原
    /// 子段时整串复制、原子格换 CTRunDelegate
    /// 度量（面图按导出主题外观重渲）+ 透明
    /// 前景；无原子原样返回零成本。flowText/
    /// measureText 共用，量测与绘制同账。
    func pdfAtomified(_ attr: NSAttributedString)
        -> NSAttributedString {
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
                dark: theme.dark)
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
