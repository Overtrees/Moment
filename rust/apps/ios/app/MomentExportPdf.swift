// ── 导出 PDF 出口（整链重写）：PdfMaker 自旧
// MomentExport.swift 迁入（行为不变——离屏
// WKWebView + createPDF、612×792 帧、两条失败
// 原因 Diag 行保留，AU54-4 取段随迁改指本
// 文件）。输入 HTML 自新链 ExportHtml（与 HTML
// 出口同一份文档，PDF = 同文档的打印面）。
import Foundation
import WebKit

/// HTML → PDF（离屏 WKWebView + createPDF，原生等价路）。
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
        wv.loadHTMLString(html, baseURL: nil)
    }

    func webView(_ wv: WKWebView,
                 didFinish navigation: WKNavigation!) {
        wv.createPDF(configuration: WKPDFConfiguration()) {
            [weak self] result in
            guard let self else { return }
            var out: URL?
            if case .failure(let e) = result {
                // 失败原因本体记行（AUD-E-05③）：旧
                // 口径只回 nil，上层（exportPDF 的
                // completion 行）只知失败不知因。
                DiagLog.shared.log(.error,
                    "PDF make create failed: \(e)")
            }
            if case .success(let data) = result {
                let url = FileManager.default
                    .temporaryDirectory
                    .appendingPathComponent(self.fileName)
                if (try? data.write(to: url)) != nil {
                    out = url
                }
            }
            self.web = nil
            self.done?(out)
            self.done = nil
        }
    }

    func webView(_ wv: WKWebView, didFail navigation: WKNavigation!,
                 withError error: Error) {
        // 失败原因本体记行（AUD-E-05③），同 create
        // 失败面口径。
        DiagLog.shared.log(.error,
            "PDF make nav failed: \(error)")
        web = nil
        done?(nil)
        done = nil
    }
}
