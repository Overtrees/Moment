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

// ── 分享内容卡双通道（2026-12-26 用户裁定）：
// 文件通道（MD/HTML/PDF 裸 URL）不变；内容卡
// 通道供社交拉起——标题+摘要截取+App 来源
// 标识，文案预填认纯文本项，分享面预览认
// LPLinkMetadata（标题+图标令牌图，非 emoji）。
// 纯核心 ShareCardCore 单点截取/拼文案，锁
// [316] 负对照摘要越界/来源缺失/文件回归。
import SwiftUI
import LinkPresentation

enum ShareCardCore {
    /// 摘要上限（字素簇计）：社交预填不刷屏，
    /// 截断加省略号、恰界不加。
    static let excerptLimit = 140

    static func excerpt(from texts: [String]) -> String {
        let joined = texts
            .map { $0.trimmingCharacters(
                in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        let collapsed = joined
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
        guard collapsed.count > excerptLimit else {
            return collapsed
        }
        return String(collapsed.prefix(excerptLimit))
            + "…"
    }

    /// 预填文案：标题 / 摘要 / 来源三段，空段
    /// 不占行；来源恒在位（App 标识不可省）。
    static func prefill(title: String,
                        excerpt: String,
                        source: String) -> String {
        [title, excerpt, "— " + source]
            .filter { !$0.trimmingCharacters(
                in: .whitespaces).isEmpty }
            .joined(separator: "\n\n")
    }
}

/// 内容卡分享项：纯文本预填 + 链接预览元数据
/// （标题/来源图标）。图标认 Icons 单源符号
/// 渲染图，不用 emoji、不散落符号字面。
final class ShareCardItemSource: NSObject,
    UIActivityItemSource {
    let title: String
    let text: String
    init(title: String, text: String) {
        self.title = title
        self.text = text
    }
    func activityViewControllerPlaceholderItem(
        _ vc: UIActivityViewController) -> Any { text }
    func activityViewController(
        _ vc: UIActivityViewController,
        itemForActivityType type: UIActivity.ActivityType?
    ) -> Any? { text }
    func activityViewController(
        _ vc: UIActivityViewController,
        subjectForActivityType type: UIActivity.ActivityType?
    ) -> String { title }
    func activityViewControllerLinkMetadata(
        _ vc: UIActivityViewController
    ) -> LPLinkMetadata? {
        let meta = LPLinkMetadata()
        meta.title = title
        if let icon = Self.iconImage() {
            meta.iconProvider =
                NSItemProvider(object: icon)
        }
        return meta
    }
    private static func iconImage() -> UIImage? {
        let cfg = UIImage.SymbolConfiguration(
            pointSize: 96, weight: .bold)
        return UIImage(systemName: Icons.noteText,
                       withConfiguration: cfg)?
            .withTintColor(UIColor(T.accent),
                           renderingMode: .alwaysOriginal)
    }
}

/// 内容卡分享 sheet（与文件 ShareSheet 并列
/// 通道，呈现口径同系统活动面）。
struct ShareCardSheet: UIViewControllerRepresentable {
    let title: String
    let text: String
    func makeUIViewController(
        context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: [ShareCardItemSource(
                title: title, text: text)],
            applicationActivities: nil)
    }
    func updateUIViewController(
        _ vc: UIActivityViewController, context: Context) {}
}
