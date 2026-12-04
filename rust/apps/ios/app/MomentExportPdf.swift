// ── 导出 PDF 出口（整链重写）：PdfMaker 自旧
// MomentExport.swift 迁入（离屏 WKWebView +
// createPDF、612×792 帧、两条失败原因 Diag 行
// 保留，AU54-4 取段随迁改指本文件）。输入 HTML
// 自新链 ExportHtml（与 HTML 出口同一份文档，
// PDF = 同文档的打印面）。2026-12-03 乙案续：
// createPDF 后同 WebView 内量测三类易缺元素并
// 经 PdfTextLayerSupplementer 补录文本层（视觉
// 产出不动、补录失败回落原件并记行），子系统
// 在 MomentExportPdfTextLayer.swift。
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
            if case .failure(let e) = result {
                // 失败原因本体记行（AUD-E-05③）：旧
                // 口径只回 nil，上层（exportPDF 的
                // completion 行）只知失败不知因。
                DiagLog.shared.log(.error,
                    "PDF make create failed: \(e)")
                self.finish(nil)
                return
            }
            guard case .success(let data) = result
            else {
                self.finish(nil)
                return
            }
            self.supplement(wv: wv, data: data)
        }
    }

    /// 文本层补录段：量测失败 / 补录失败皆记行
    /// 并回落 createPDF 原件交付（确定性回落，
    /// 不产坏文件）；补录命中记补入段数。
    private func supplement(wv: WKWebView, data: Data) {
        wv.evaluateJavaScript(
            PdfTextLayerMeasure.script) {
            [weak self] value, _ in
            guard let self else { return }
            var out = data
            let (measured, measureErr) =
                PdfTextLayerMeasure.parse(value)
            if let measured {
                let (final, outcome) =
                    PdfTextLayerSupplementer.process(
                        original: data,
                        measured: measured)
                switch outcome {
                case .notNeeded:
                    break
                case .supplemented(let n, let appended,
                                    let reason):
                    DiagLog.shared.log(.info,
                        "EXPORT pdf supplement added=\(n)")
                    // 交付路径记行（决策点可审计）：
                    // append = 增量叠加主路（原件前缀
                    // 保全）；rebuild = 回落整页重建，
                    // 带 reason= 回落原因码（被拒守卫
                    // 名 / 叠加自验因）——真机一次导出
                    // 即读出主路断点（fix_pdf_append_
                    // realdevice，红线第 9 条）。
                    var pathLine =
                        "EXPORT pdf supplement path="
                        + (appended ? "append" : "rebuild")
                    if !appended, let reason {
                        pathLine += " reason=\(reason)"
                    }
                    DiagLog.shared.log(.info, pathLine)
                    out = final
                case .failed(let why):
                    DiagLog.shared.log(.error,
                        "EXPORT pdf supplement failed: \(why)")
                }
            } else {
                DiagLog.shared.log(.error,
                    "EXPORT pdf measure failed: \(measureErr ?? "reply")")
            }
            var url: URL?
            let target = FileManager.default
                .temporaryDirectory
                .appendingPathComponent(self.fileName)
            if (try? out.write(to: target)) != nil {
                url = target
            }
            self.finish(url)
        }
    }

    private func finish(_ url: URL?) {
        web = nil
        done?(url)
        done = nil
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
