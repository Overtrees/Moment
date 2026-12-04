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

/// 单长页打印渲染器：纸面与可打印区同为内容
/// 实测矩形（全出血——文档自身 CSS 提供内距，
/// 与屏面布局同一内容盒），分页器只出一页。
private final class PdfSinglePageRenderer:
    UIPrintPageRenderer {
    var pageRectValue: CGRect = .zero
    override var paperRect: CGRect { pageRectValue }
    override var printableRect: CGRect { pageRectValue }
}

/// HTML → PDF（离屏 WKWebView + 打印面单次
/// 生成，原生等价路）。
final class PdfMaker: NSObject, WKNavigationDelegate {
    private var web: WKWebView?
    private var fileName = "export.pdf"
    private var done: ((URL?) -> Void)?

    func make(html: String, fileName: String,
              completion: @escaping (URL?) -> Void) {
        self.fileName = fileName
        done = completion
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
        let singlePageHtml = html.replacingOccurrences(
            of: "page-break-before:always",
            with: "page-break-before:auto")
        wv.loadHTMLString(singlePageHtml, baseURL: nil)
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        render(wv)
    }

    /// 打印面单次生成：纸面按已加载文档的实测
    /// 内容尺寸定为一页（高 +2pt 吸收布局量化误
    /// 差、尾部以页底色传播同色不可见）；formatter
    /// 若仍报多页（内容高被低估），逐页纵向拼入
    /// 同一输出页、总高随页数——内容零丢失、形
    /// 态确定。渲染失败（无内容尺寸 / 零页）记
    /// 失败原因行并回 nil，不产坏文件。
    private func render(_ wv: WKWebView) {
        // 打印 formatter 须 WebView 在窗口层级内
        // 才产出页面（未挂载可产空白/零页）：渲染
        // 期临时挂入 key window 隐形呈现，毕即摘
        // 除（finish 单点）。
        if wv.window == nil, let win = Self.keyWindow() {
            win.addSubview(wv)
            wv.alpha = 0
        }
        let content = wv.scrollView.contentSize
        var failReason: String? = nil
        var pages = 0
        var data: NSMutableData? = nil
        if content.width <= 0 || content.height <= 0 {
            failReason = "empty content size"
        } else {
            let pageW = content.width
            let pageH = content.height + 2
            let renderer = PdfSinglePageRenderer()
            renderer.pageRectValue = CGRect(
                x: 0, y: 0, width: pageW, height: pageH)
            renderer.addPrintFormatter(
                wv.viewPrintFormatter(),
                startingAtPageAt: 0)
            pages = renderer.numberOfPages
            if pages <= 0 {
                failReason = "zero pages"
            } else {
                let outRect = CGRect(
                    x: 0, y: 0, width: pageW,
                    height: pageH * CGFloat(pages))
                let buf = NSMutableData()
                UIGraphicsBeginPDFContextToData(
                    buf, outRect, nil)
                renderer.prepare(forDrawingPages:
                    NSRange(location: 0, length: pages))
                UIGraphicsBeginPDFPageWithInfo(outRect, nil)
                for i in 0..<pages {
                    renderer.drawPage(at: i, in: CGRect(
                        x: 0, y: pageH * CGFloat(i),
                        width: pageW, height: pageH))
                }
                UIGraphicsEndPDFContext()
                data = buf
            }
        }
        guard let data else {
            // 失败原因本体记行（AUD-E-05③）：只回
            // nil 则上层只知失败不知因。
            DiagLog.shared.log(.error,
                "PDF make create failed: "
                    + (failReason ?? "render"))
            finish(nil)
            return
        }
        // 生成路径决策记行（红线第 9 条）：路径与
        // 页数即断点读数——pages>1 即内容高低估的
        // 信号，装机判读直接分流。
        DiagLog.shared.log(.info,
            "EXPORT pdf render path=print pages=\(pages)")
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

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    private func finish(_ url: URL?) {
        web?.removeFromSuperview()
        web = nil
        done?(url)
        done = nil
    }

    func webView(_ wv: WKWebView, didFail navigation: WKNavigation!,
                 withError error: Error) {
        // 失败原因本体记行（AUD-E-05③），同生成
        // 失败面口径。
        DiagLog.shared.log(.error,
            "PDF make nav failed: \(error)")
        finish(nil)
    }
}
