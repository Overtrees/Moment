import Foundation
import WebKit
import UIKit
import CoreText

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
