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
// 图片卡+文本双载（同日续裁）：图片与纯文本
// 并列入分享面；图片生成失败回落纯文本、不
// 阻断分享。2026-12-26 真机定因改判：旧卡图
// 认 HTML 导出文档缩略——导出文档含编辑页眉
// chrome（返回/头像/标题胶囊/更多，见
// ExportChrome.header），合成面再叠标题/摘要
// 致标题三现，缩略 aspect-fill 居中裁入窄框
// 致正文左缘裁字。根治整替干净原生渲染：
// 标题（一次）+摘要+正文摘录+来源品牌，首图
// aspect-fit 不裁，绝不引导出文档/页眉。纯核
// 心 ShareCardCore 单点截取/拼文案，锁 [325]
// 负对照铬面标记/标题重复/裁切/摘要越界/来
// 源缺失/文件回归/图片双载缺失/失败阻断。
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

    /// 正文摘录上限（字素簇计）：卡面行数截断
    /// 之外再设总量界，长文不撑爆排版量测。
    static let cardBodyLimit = 900
    /// 摘要上限（字素簇计）：首段首句优先。
    static let cardSummaryLimit = 110

    private static func collapsed(_ text: String)
        -> String {
        text.split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
    }

    /// 卡面两段（摘要+正文摘录，互不重复）：
    /// 段落认块纯文本序；首段与标题全等（标题
    /// 在正文复述）整段摘除，标题卡面只现一次；
    /// 摘要取首段首句（无句界或超限按字素簇截
    /// +省略号），正文取其余段落，超限在段/句/
    /// 词界回退截断+省略号，不切字素簇。纯图/
    /// 空文两段皆空，卡面走首图/品牌面。
    static func cardSections(
        from texts: [String], title: String
    ) -> (summary: String, body: String) {
        var paras = texts
            .map { $0.trimmingCharacters(
                in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normTitle = collapsed(title)
        if !normTitle.isEmpty, let first = paras.first,
           collapsed(first) == normTitle {
            paras.removeFirst()
        }
        guard let head = paras.first else {
            return ("", "")
        }
        let headFlat = collapsed(head)
        var summary = headFlat
        if headFlat.count > cardSummaryLimit {
            let cut = String(
                headFlat.prefix(cardSummaryLimit))
            if let end = cut.lastIndex(where: {
                "。！？.!?".contains($0)
            }), cut.distance(
                from: cut.startIndex, to: end)
                > cardSummaryLimit / 3 {
                summary = String(cut[...end])
            } else if let sp = cut.lastIndex(of: " "),
                      cut.distance(
                        from: cut.startIndex, to: sp)
                        > cardSummaryLimit / 2 {
                summary = String(cut[..<sp]) + "…"
            } else {
                summary = cut + "…"
            }
        }
        var body = paras.dropFirst()
            .map { collapsed($0) }
            .joined(separator: "\n\n")
        if body.count > cardBodyLimit {
            let cut = String(body.prefix(cardBodyLimit))
            let floor = cardBodyLimit * 3 / 5
            if let idx = cut.range(
                of: "\n\n", options: .backwards),
               cut.distance(
                from: cut.startIndex,
                to: idx.lowerBound) > floor {
                body = String(cut[..<idx.lowerBound])
                    + "…"
            } else if let end = cut.lastIndex(where: {
                "。！？.!?".contains($0)
            }), cut.distance(
                from: cut.startIndex, to: end) > floor {
                body = String(cut[...end]) + "…"
            } else if let sp = cut.lastIndex(of: " "),
                      cut.distance(
                        from: cut.startIndex, to: sp)
                        > floor {
                body = String(cut[..<sp]) + "…"
            } else {
                body = cut + "…"
            }
        }
        return (summary, body)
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

/// 图片卡合成单点（干净渲染）：标题一次 +
/// 摘要 + 正文摘录 + 来源品牌，首图可选
/// aspect-fit 全图入框（不裁边）；不引导出
/// HTML 文档、不含编辑页眉 chrome（返回/更
/// 多/头像/标题胶囊零入卡）。深浅认导出模式
/// trait 解析主题令牌（T 单源，不散写色值）。
/// 高度随内容量测（行高整倍，末行截断认尾
/// 省略号、不切行中间），短文保最小卡高、
/// 来源条恒贴卡底。
enum ShareCardImageComposer {
    static func compose(
        title: String, summary: String,
        body: String, source: String,
        dark: Bool, image: UIImage? = nil
    ) -> UIImage? {
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        func ui(_ c: UIColor) -> UIColor {
            c.resolvedColor(with: traits)
        }
        let width: CGFloat = 393
        let inset: CGFloat = 16
        let pad: CGFloat = 24
        let textW = width - inset * 2 - pad * 2
        let titleFont = FontFactory.uiFont(
            size: 24, weight: .bold)
        let summaryFont = FontFactory.uiFont(size: 15)
        let bodyFont = FontFactory.uiFont(size: 16)
        let titleH = textHeight(
            title, font: titleFont, width: textW,
            maxLines: 3, lineSpacing: 4)
        let summaryH = summary.isEmpty ? 0 : textHeight(
            summary, font: summaryFont, width: textW,
            maxLines: 3, lineSpacing: 4)
        // 首图框高：全图 aspect-fit，纯图笔记
        // 图为本体给高框，有文给矮框不挤摘录。
        var imageH: CGFloat = 0
        if let image, image.size.width > 0,
           image.size.height > 0 {
            let cap: CGFloat = body.isEmpty
                && summary.isEmpty ? 340 : 170
            imageH = min(cap, textW
                * image.size.height / image.size.width)
        }
        let bodyMaxLines = imageH > 0 ? 6 : 10
        let bodyH = body.isEmpty ? 0 : textHeight(
            body, font: bodyFont, width: textW,
            maxLines: bodyMaxLines, lineSpacing: 6)
        let footerH: CGFloat = 52
        var contentH = pad + titleH + 14
        if summaryH > 0 { contentH += summaryH + 12 }
        if imageH > 0 { contentH += imageH + 14 }
        if bodyH > 0 { contentH += bodyH + 6 }
        if summaryH == 0, imageH == 0, bodyH == 0 {
            contentH += 120
        }
        let cardH = max(420, contentH + footerH + 8)
        let size = CGSize(
            width: width, height: cardH + inset * 2)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 3
        fmt.opaque = true
        let renderer = UIGraphicsImageRenderer(
            size: size, format: fmt)
        return renderer.image { ctx in
            ui(T.bgUI).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let card = CGRect(
                x: inset, y: inset,
                width: width - inset * 2,
                height: cardH)
            let cardPath = UIBezierPath(
                roundedRect: card,
                cornerRadius: Radius.cardL)
            ui(T.contentBgUI).setFill()
            cardPath.fill()
            ui(T.glassBorderUI).setStroke()
            cardPath.lineWidth = 1
            cardPath.stroke()
            let x = card.minX + pad
            var y = card.minY + pad
            // 标题只绘一次（正文复述已在
            // ShareCardCore.cardSections 摘除）。
            y += drawText(
                title, font: titleFont,
                color: ui(T.textMainUI),
                x: x, y: y, width: textW,
                maxLines: 3, lineSpacing: 4)
            y += 12
            // 品牌强调线（accent 单源）。
            ui(UIColor(T.accent)).setFill()
            UIBezierPath(
                roundedRect: CGRect(
                    x: x, y: y, width: 36, height: 4),
                cornerRadius: 2).fill()
            y += 16
            if summaryH > 0 {
                y += drawText(
                    summary, font: summaryFont,
                    color: ui(T.textSecondaryUI),
                    x: x, y: y, width: textW,
                    maxLines: 3, lineSpacing: 4)
                y += 12
            }
            if let image, imageH > 0 {
                let frame = CGRect(
                    x: x, y: y, width: textW,
                    height: imageH)
                ctx.cgContext.saveGState()
                UIBezierPath(
                    roundedRect: frame,
                    cornerRadius: Radius.cardS).addClip()
                // aspect-fit：整图入框、零裁切，
                // 余白认卡面底色（不拉伸不变形）。
                let scale = min(
                    frame.width / image.size.width,
                    frame.height / image.size.height)
                let drawSize = CGSize(
                    width: image.size.width * scale,
                    height: image.size.height * scale)
                image.draw(in: CGRect(
                    x: frame.minX
                        + (frame.width - drawSize.width) / 2,
                    y: frame.minY
                        + (frame.height - drawSize.height) / 2,
                    width: drawSize.width,
                    height: drawSize.height))
                ctx.cgContext.restoreGState()
                y += imageH + 14
            }
            if bodyH > 0 {
                y += drawText(
                    body, font: bodyFont,
                    color: ui(T.textMainUI),
                    x: x, y: y, width: textW,
                    maxLines: bodyMaxLines,
                    lineSpacing: 6)
            }
            if summaryH == 0, imageH == 0, bodyH == 0,
               let icon = UIImage(
                systemName: Icons.noteText,
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize: 56, weight: .regular))?
                .withTintColor(
                    ui(T.textSecondaryUI),
                    renderingMode: .alwaysOriginal) {
                icon.draw(in: CGRect(
                    x: card.midX - 32, y: y + 24,
                    width: 64, height: 64))
            }
            // 来源条贴卡底：分隔线 + Icons 单源
            // 符号 + 来源文案（与文本预填同值）。
            let footerY = card.maxY - footerH
            ui(T.glassBorderUI).setFill()
            ctx.fill(CGRect(
                x: x, y: footerY, width: textW,
                height: 1))
            if let icon = UIImage(
                systemName: Icons.noteText,
                withConfiguration:
                    UIImage.SymbolConfiguration(
                        pointSize: 16, weight: .bold))?
                .withTintColor(
                    ui(UIColor(T.accent)),
                    renderingMode: .alwaysOriginal) {
                icon.draw(in: CGRect(
                    x: x, y: footerY + 16,
                    width: 20, height: 20))
            }
            _ = drawText(
                source,
                font: FontFactory.uiFont(
                    size: 13, weight: .bold),
                color: ui(T.textSecondaryUI),
                x: x + 28, y: footerY + 18,
                width: textW - 28, maxLines: 1,
                lineSpacing: 0)
        }
    }

    /// 量测高认行高整倍：行数由无界量测派生
    /// 并钳 maxLines，绘制框高恒为整行高——
    /// 末行尾截断加省略号，不出现半行裁切。
    private static func textHeight(
        _ text: String, font: UIFont,
        width: CGFloat, maxLines: Int,
        lineSpacing: CGFloat) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let attr = attributed(
            text, font: font, color: .black,
            lineSpacing: lineSpacing)
        let bound = attr.boundingRect(
            with: CGSize(
                width: width,
                height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            context: nil)
        let lineH = font.lineHeight + lineSpacing
        let lines = min(maxLines, max(1, Int(
            ceil((bound.height + lineSpacing) / lineH))))
        return CGFloat(lines) * font.lineHeight
            + CGFloat(lines - 1) * lineSpacing
    }

    private static func attributed(
        _ text: String, font: UIFont,
        color: UIColor,
        lineSpacing: CGFloat) -> NSAttributedString {
        let para = NSMutableParagraphStyle()
        para.lineBreakMode = .byWordWrapping
        para.lineSpacing = lineSpacing
        para.paragraphSpacing = lineSpacing + 4
        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: para,
            ])
    }

    private static func drawText(
        _ text: String, font: UIFont,
        color: UIColor, x: CGFloat, y: CGFloat,
        width: CGFloat, maxLines: Int,
        lineSpacing: CGFloat) -> CGFloat {
        let h = textHeight(
            text, font: font, width: width,
            maxLines: maxLines, lineSpacing: lineSpacing)
        guard h > 0 else { return 0 }
        let para = NSMutableParagraphStyle()
        para.lineBreakMode = .byTruncatingTail
        para.lineSpacing = lineSpacing
        para.paragraphSpacing = lineSpacing + 4
        let attr = NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: para,
            ])
        attr.draw(
            with: CGRect(x: x, y: y,
                         width: width, height: h + 2),
            options: [.usesLineFragmentOrigin,
                      .truncatesLastVisibleLine],
            context: nil)
        return h
    }
}

/// 内容卡分享项：纯文本预填 + 链接预览元数据
/// （标题/卡图，卡图缺失回来源图标）。图标认
/// Icons 单源符号渲染图，不用 emoji、不散落
/// 符号字面。
final class ShareCardItemSource: NSObject,
    UIActivityItemSource {
    let title: String
    let text: String
    let image: UIImage?
    init(title: String, text: String,
         image: UIImage? = nil) {
        self.title = title
        self.text = text
        self.image = image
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
        if let image {
            meta.imageProvider =
                NSItemProvider(object: image)
        }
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
/// 通道，呈现口径同系统活动面）：图片卡与
/// 纯文本双载，卡图缺失只载文本不阻断。
struct ShareCardSheet: UIViewControllerRepresentable {
    let title: String
    let text: String
    var image: UIImage? = nil
    func makeUIViewController(
        context: Context) -> UIActivityViewController {
        var items: [Any] = [ShareCardItemSource(
            title: title, text: text, image: image)]
        if let image { items.append(image) }
        return UIActivityViewController(
            activityItems: items,
            applicationActivities: nil)
    }
    func updateUIViewController(
        _ vc: UIActivityViewController, context: Context) {}
}
