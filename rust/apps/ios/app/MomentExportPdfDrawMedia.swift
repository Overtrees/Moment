// PDF 自绘分册（SZ216 体量拆分，2026-12-07）：
// 主题单点 + 媒体/卡/列表逐块绘制；口径见 MomentExportPdfDraw.swift 文件头。
import Foundation
import UIKit
import CoreText
import CoreGraphics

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
    let mdFaceBg: UIColor
    let mdFaceBorder: UIColor
    let mdFaceQuoteMark: UIColor
    /// 块公式极淡面底（T.mdFaceMathBgUI，
    /// 与预览/编辑/HTML 导出同令牌）。
    let mdFaceMathBg: UIColor
    /// 公式失败原码色（--math-fail 同源
    /// T.mathFailUI，.math-source 快照面）。
    let mathFail: UIColor
    let radiusMdFace: CGFloat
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
            * (PdfDrawEngine.pageW / 393)
        var todoD: CGFloat = 22
        var map: [String: String] = [:]
        for (k, v) in ExportTheme.vars(dark: dark) {
            map[k] = v
            if k == "--pill-h", let n = parseVW(v) {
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
            // 面令牌认 Raw 产品终态（波0 §13：
            // 导出不随去玻璃开关）。
            codeBg: rz(T.mdFaceCodeBgRawUI),
            accent: rz(T.linkBlueUI),
            iconMuted: rz(T.iconMutedUI),
            mdFaceBg: rz(T.mdFaceBgRawUI),
            mdFaceBorder: rz(T.mdFaceBorderUI),
            mdFaceQuoteMark: rz(T.mdFaceQuoteMarkUI),
            mdFaceMathBg: rz(T.mdFaceMathBgRawUI),
            mathFail: rz(T.mathFailUI),
            // 半径随页宽比例缩放（fix_pdf_
            // card_corners_20261219）：自绘面
            // 几何全程 ×k（页宽/393），半径
            // 裸值在 612 纸面相对缩水至约
            // 64%、与打印主路同病同修；胶囊
            // 半径钳至胶囊半高（高为字体派生
            // 量不缩放，超半高即全圆端）。
            radiusMdFace: T.mdFaceRadius
                * (PdfDrawEngine.pageW / 393),
            radiusCard: Radius.cardS
                * (PdfDrawEngine.pageW / 393),
            radiusPill: min(Radius.titleCapsule
                * (PdfDrawEngine.pageW / 393),
                pillH / 2),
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
/// PDF（接口与 PdfMaker 同形——异步回调、失
/// 败回 nil 不产坏文件）。阶段二两入口：单
/// 篇 make / 合并 makeMerged（逐篇起新页、
/// 各带本篇背景与页眉，plan §三.5）；两路共
/// 同一链：URL 图有界预取（后台，§三.2）→
/// 主线程同步渲染 → 回调（恒主线程）。

extension PdfDrawFlow {
    // ── #12 gallery：2 列网格、gap --media-
    // gap、格图 cover 裁切半径 22；行高 =
    // 同行两图按格宽 aspect 高之大者（CSS
    // grid 行高口径）；整集 keepTogether、
    // 超整页按行分帧；空集占位（同 #10）。──
    func drawGallery(_ b: BlockState) {
        advance(8)
        // 无 fileId/url 的条目快照不出格、同过滤。
        let items = ExportFiles.galleryItems(b)
            .filter {
                $0["fileId"] is String
                    || $0["url"] is String
            }
        guard !items.isEmpty else {
            if ExportFiles.galleryItems(b).isEmpty {
                drawImagePlaceholder()
            }
            advance(8); return
        }
        let gap = mediaGap
        let cellW = (colW - gap) / 2
        let imgs: [UIImage?] = items.map { item in
            if let fid = item["fileId"] as? String {
                return PdfDrawEngine.image(
                    for: ctx.files[fid])
            }
            return urlImage(item["url"] as? String)
        }
        // 缺图格无自然尺寸：以 4:3 占位高参与
        // 行高（登记口径，格内出占位面）。
        func cellH(_ img: UIImage?) -> CGFloat {
            guard let img, img.size.width > 0
            else { return cellW * 3 / 4 }
            return cellW * img.size.height
                / img.size.width
        }
        // 行高封顶整页内容高（超高竖图 cover
        // 裁切，不溢出页底）。
        let pageH = PdfDrawEngine.contentBottom
            - PdfDrawEngine.margin
        let rowHs: [CGFloat] = stride(
            from: 0, to: imgs.count, by: 2
        ).map { i in
            min(pageH, max(cellH(imgs[i]),
                i + 1 < imgs.count
                    ? cellH(imgs[i + 1]) : 0))
        }
        let total = rowHs.reduce(0, +)
            + gap * CGFloat(max(0, rowHs.count - 1))
        keepTogether(height: total)
        for (ri, rowH) in rowHs.enumerated() {
            keepTogether(height: rowH)
            guard let c = pageCtx else { return }
            for ci in 0..<2 {
                let i = ri * 2 + ci
                guard i < imgs.count else { break }
                let rect = CGRect(
                    x: colX + CGFloat(ci)
                        * (cellW + gap),
                    y: cursor, width: cellW,
                    height: rowH)
                if let img = imgs[i] {
                    c.saveGState()
                    c.addPath(UIBezierPath(
                        roundedRect: rect,
                        cornerRadius: theme
                            .radiusCard).cgPath)
                    c.clip()
                    drawCoverInCard(img, in: rect)
                    c.restoreGState()
                } else {
                    drawPlaceholder(
                        in: rect,
                        text: Lang.t(
                            "export.img_failed"),
                        radius: theme.radiusCard)
                }
            }
            advance(rowH + (ri + 1 < rowHs.count
                            ? gap : 0))
        }
        advance(8)
    }

    // ── #15 link-card / #16 musicCard：半径
    // 32 玻璃卡；封面 aspect 2.4/1 cover
    // （无封面省段、预取未命中占位面）；体垫
    // 10/14k/12：题 14/700/1.4、副题小字
    // （哔哩哔哩隐）、来源行图标 + 点 + 来源
    // （空不造）；整卡 keepTogether 并登记
    // 链接注释；超整页回落分段（底随段、
    // 注释逐段登记）。字段回退链与快照
    // linkCardHTML 逐项同序。──
    func drawLinkCard(_ b: BlockState,
                              isMusic: Bool) {
        // 未解析音乐卡（用户 2026-12-09 裁定）：
        // 与编辑页骨架同构自绘（判定 core 单源
        // FFI、与 HTML 导出同判），不以 URL 充
        // 标题；已解析卡走下方既有臂不回退。
        if isMusic {
            let meta = b.node["meta"]
                as? [String: Any] ?? [:]
            let rawUrl = b.node["url"] as? String ?? ""
            if musicCardExportIsSkeleton(
                status: b.node["status"] as? String ?? "",
                metaTitle: meta["title"] as? String ?? "",
                url: rawUrl,
                hasFile: b.fileId != nil) {
                drawMusicSkeleton(url: rawUrl)
                return
            }
        }
        var url = safeHttpUrl(url: 
            b.node["url"] as? String ?? "")
        let low = url.lowercased()
        if !low.hasPrefix("http://")
            && !low.hasPrefix("https://") {
            url = ""
        }
        let meta = b.node["meta"]
            as? [String: Any] ?? [:]
        func mget(_ k: String) -> String {
            meta[k] as? String ?? ""
        }
        var title = mget("title")
        if title.isEmpty { title = mget("name") }
        if title.isEmpty {
            title = url.isEmpty
                ? Lang.t(isMusic
                    ? "export.music_link"
                    : "export.web_link") : url
        }
        var subtitle = mget("subtitle")
        let source = mget("source")
        if source == "哔哩哔哩"
            || (mget("type") == "video"
                && (url.contains("bilibili")
                    || url.contains("b23.tv"))) {
            subtitle = ""
        }
        let cover = safeImageUrl(url: mget("cover"))
        let coverImg = cover.isEmpty
            ? nil : urlImage(cover)
        advance(8)
        let k = scaleK
        let innerW = colW - 28 * k
        let titleFont = FontFactory
            .boldVariant(of: quoteFont)
        // CSS line-height 1.4（乘字号）→ 节奏
        // 倍数（乘自然行高）等效换算。
        let titleAttr = attr(
            title, titleFont, theme.textMain,
            lineMultiple: 1.4 * titleFont.pointSize
                / titleFont.lineHeight)
        let subAttr = subtitle.isEmpty ? nil
            : attr(subtitle, smallFont,
                   theme.textSecondary)
        let titleH = measureText(titleAttr,
                                 width: innerW)
        let subH = subAttr.map {
            measureText($0, width: innerW)
        } ?? 0
        let icon = isMusic ? "🎵" : "🔗"
        let iconW = PdfDrawFlow.lineWidth(
            text: icon, font: smallFont)
        let srcAttr = source.isEmpty ? nil
            : attr(source, smallFont,
                   theme.textSecondary)
        let srcX = colX + 14 * k + iconW
            + (source.isEmpty ? 0 : 9 * k)
        let srcH = srcAttr.map {
            measureText(
                $0, width: colX + colW - 14 * k
                    - srcX)
        } ?? 0
        let srcRowH = max(smallFont.lineHeight,
                          srcH)
        let coverH = cover.isEmpty ? 0 : colW / 2.4
        let total = coverH + 10 + titleH + subH
            + 2 + srcRowH + 12
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let fitsPage = total
            <= PdfDrawEngine.contentBottom
                - PdfDrawEngine.margin
        let cardRect = CGRect(
            x: colX, y: cursor, width: colW,
            height: total)
        if fitsPage {
            fillCard(cardRect, radius: radiusCardL)
            if !url.isEmpty {
                registerLink(url: url,
                             rect: cardRect)
            }
        }
        // 超整页回落：体文逐段铺底 + 逐段登记
        // 注释（整卡形不成立时的分帧口径）。
        let decorate: (CGRect, Bool, Bool) -> Void
            = { rect, _, _ in
                guard !fitsPage,
                      let cc = self.pageCtx
                else { return }
                let seg = CGRect(
                    x: self.colX, y: rect.minY,
                    width: self.colW,
                    height: rect.height)
                self.theme.glassContentBg.setFill()
                cc.fill(seg)
                if !url.isEmpty {
                    self.registerLink(url: url,
                                      rect: seg)
                }
            }
        if coverH > 0 {
            if !fitsPage {
                keepTogether(height: coverH)
            }
            let rect = CGRect(
                x: colX, y: cursor, width: colW,
                height: coverH)
            c.saveGState()
            c.addPath(UIBezierPath(
                roundedRect: fitsPage
                    ? cardRect : rect,
                cornerRadius: radiusCardL).cgPath)
            c.clip()
            if let coverImg {
                drawCoverInCard(coverImg, in: rect)
            } else {
                theme.codeBg.setFill()
                c.fill(rect)
                drawCenteredLine(
                    text: Lang.t(
                        "export.img_failed"),
                    font: quoteFont,
                    color: theme.textSecondary,
                    cx: rect.midX,
                    topY: rect.midY - 10,
                    width: colW - 32 * k,
                    lineHeight: 20)
            }
            c.restoreGState()
            if !fitsPage, !url.isEmpty {
                registerLink(url: url, rect: rect)
            }
            advance(coverH)
        }
        advance(10)
        flowText(titleAttr, x: colX + 14 * k,
                 width: innerW, decorate: decorate)
        if let subAttr {
            flowText(subAttr, x: colX + 14 * k,
                     width: innerW,
                     decorate: decorate)
        }
        advance(2)
        let srcY = cursor
        drawLine(icon, font: smallFont,
                 color: theme.textSecondary,
                 x: colX + 14 * k, topY: srcY,
                 width: iconW + 4,
                 lineHeight: smallFont.lineHeight)
        if let srcAttr {
            // 来源点（编辑页 3px 圆、opacity .4；
            // 快照 dot span 无样式、文本层不入
            // 字，与快照抽取同口径）。
            theme.textSecondary
                .withAlphaComponent(0.4).setFill()
            c.fillEllipse(in: CGRect(
                x: colX + 14 * k + iconW + 3 * k,
                y: srcY + (smallFont.lineHeight
                    - 3 * k) / 2,
                width: 3 * k, height: 3 * k))
            flowText(srcAttr, x: srcX,
                     width: colX + colW - 14 * k
                        - srcX,
                     decorate: decorate)
        }
        if fitsPage {
            cursorYReset(to: srcY + srcRowH)
        }
        advance(12 + 8)
    }

    /// 未解析音乐骨架自绘（编辑页
    /// CardBlockView.skeleton 同构）：半径 32
    /// 玻璃卡；封面占位面 2.4/1（卡面同色 +
    /// 底缘接缝发丝线 borderSoft）；体垫
    /// 10/14k/12 内三行字形占位（高 12、距
    /// 8、圆角 6、宽 75/50/35%、borderSoft
    /// 填充）；无文字入文本层，整卡链接注释
    /// 保留（与 HTML 骨架锚同口径）。静态文
    /// 档无脉冲。
    func drawMusicSkeleton(url: String) {
        advance(8)
        let k = scaleK
        let coverH = colW / 2.4
        let total = coverH + 10 + 12 * 3 + 8 * 2 + 12
        keepTogether(height: total)
        let cardRect = CGRect(
            x: colX, y: cursor, width: colW,
            height: total)
        fillCard(cardRect, radius: radiusCardL)
        if !url.isEmpty {
            registerLink(url: url, rect: cardRect)
        }
        guard let c = pageCtx else {
            advance(total + 8)
            return
        }
        // 封面接缝发丝线（编辑页骨架 cover 底缘
        // overlay 0.5 同式）。
        theme.border.setFill()
        c.fill(CGRect(
            x: colX, y: cursor + coverH - 0.5,
            width: colW, height: 0.5))
        let innerW = colW - 28 * k
        var lineY = cursor + coverH + 10
        for frac in [0.75, 0.50, 0.35] {
            let rect = CGRect(
                x: colX + 14 * k, y: lineY,
                width: innerW * frac, height: 12)
            let p = UIBezierPath(
                roundedRect: rect,
                cornerRadius: 6).cgPath
            theme.border.setFill()
            c.addPath(p); c.fillPath()
            lineY += 12 + 8
        }
        advance(total + 8)
    }

    // ── #17 attachment 文件形 / #18 图片形：
    // 图片附件转 #10 图面；文件形半径 32 卡、
    // 行垫 16/20k、gap 10k：📎 + 名（14 粗
    // 体、单行截尾）/ meta 小字 + 右侧下载
    // 提示；整卡 keepTogether、注释不挂
    // （data: 下载链非可点语义，矩阵登记）。
    // 名/meta 回退与快照 attachmentHTML 同序。
    func drawAttachment(_ b: BlockState) {
        let f = ctx.file(for: b)
        if let f, f.isImage {
            drawImageBlock(b); return
        }
        let attrs = b.node["attrs"]
            as? [String: Any]
        let name = f?.name
            ?? (attrs?["name"] as? String)
            ?? Lang.t("media.attachment")
        let meta = f.map {
            $0.mime.isEmpty
                ? ExportFormat.bytes($0.size)
                : "\($0.mime) · "
                    + ExportFormat.bytes($0.size)
        }
        advance(8)
        let k = scaleK
        let nameFont = FontFactory
            .boldVariant(of: quoteFont)
        let iconFont = Marks.dynFont(size: 16)
        let hint = Lang.t("export.att_download")
        let iconW = PdfDrawFlow.lineWidth(
            text: "📎", font: iconFont)
        let hintW = PdfDrawFlow.lineWidth(
            text: hint, font: smallFont)
        let infoX = colX + 20 * k + iconW + 10 * k
        let infoW = max(40, colW - 40 * k - iconW
                        - hintW - 20 * k)
        let nameH = nameFont.lineHeight
        let metaH = meta == nil
            ? 0 : smallFont.lineHeight
        let infoH = nameH + metaH
        let total = max(iconFont.lineHeight, infoH,
                        smallFont.lineHeight) + 32
        keepTogether(height: total)
        guard pageCtx != nil else { return }
        fillCard(
            CGRect(x: colX, y: cursor, width: colW,
                   height: total),
            radius: radiusCardL)
        let midY = cursor + total / 2
        drawLine("📎", font: iconFont,
                 color: theme.textMain,
                 x: colX + 20 * k,
                 topY: midY
                    - iconFont.lineHeight / 2,
                 width: iconW + 4,
                 lineHeight: iconFont.lineHeight)
        drawLine(name, font: nameFont,
                 color: theme.textMain, x: infoX,
                 topY: midY - infoH / 2,
                 width: infoW, lineHeight: nameH)
        if let meta {
            drawLine(meta, font: smallFont,
                     color: theme.textSecondary,
                     x: infoX,
                     topY: midY - infoH / 2 + nameH,
                     width: infoW,
                     lineHeight: metaH)
        }
        drawLine(hint, font: smallFont,
                 color: theme.textSecondary,
                 x: colX + colW - 20 * k - hintW,
                 topY: midY
                    - smallFont.lineHeight / 2,
                 width: hintW + 2,
                 lineHeight: smallFont.lineHeight)
        advance(total + 8)
    }

    // ── #19 video：占位面（半径 22 虚线边 +
    // 播放钮 + 居中文案；有源 export.video、
    // 无源 media.video_no_src 与快照占位同
    // 文案）；高 = 列宽 × 9/16（无自然尺寸
    // 真值统一口径，登记）；首帧不入同步链。
    func drawVideo(_ b: BlockState) {
        let raw = (b.node["url"] as? String)
            ?? b.imageURL
        let hasSrc = (raw.map {
            !safeHttpUrl(url: $0).isEmpty
        } ?? false) || ctx.file(for: b) != nil
        advance(8)
        let h = colW * 9 / 16
        keepTogether(height: h)
        let rect = CGRect(x: colX, y: cursor,
                          width: colW, height: h)
        drawPlaceholder(in: rect, text: "",
                        radius: theme.radiusCard)
        if let c = pageCtx {
            let d = 44 * scaleK
            let circle = CGRect(
                x: rect.midX - d / 2,
                y: rect.midY - d / 2 - 14,
                width: d, height: d)
            theme.textSecondary.setStroke()
            c.addPath(UIBezierPath(
                ovalIn: circle).cgPath)
            c.setLineWidth(1.5); c.strokePath()
            let t = d * 0.32
            let tri = UIBezierPath()
            tri.move(to: CGPoint(
                x: rect.midX - t / 2,
                y: circle.midY - t))
            tri.addLine(to: CGPoint(
                x: rect.midX - t / 2,
                y: circle.midY + t))
            tri.addLine(to: CGPoint(
                x: rect.midX + t,
                y: circle.midY))
            tri.close()
            theme.textSecondary.setFill()
            c.addPath(tri.cgPath); c.fillPath()
        }
        drawCenteredLine(
            text: Lang.t(hasSrc ? "export.video"
                         : "media.video_no_src"),
            font: quoteFont,
            color: theme.textSecondary,
            cx: rect.midX, topY: rect.midY + 16,
            width: colW - 32 * scaleK,
            lineHeight: 20)
        advance(h + 8)
    }

    // ── #20 bulleted-list / #21 numbered-
    // list：悬挂缩进经快照 CSS cqw 折算（顶
    // 层 28k、嵌套 ul 19k / ol 22k，相对父
    // 项文本左缘累加）；圆点以图元绘、序号
    // 文本右对齐（自 attrs.start 起、>1 才
    // 生效与快照 start 属性同口径；序号列宽
    // 按最宽序号量、文本左缘对齐）；项垫
    // 2px、列表 margin .4em；随流分页、项为
    // 最小粒（keepTogether）、单项超页走
    // flowText 分帧；嵌套递归独立计数。──
    func drawList(_ b: BlockState,
                          depth: Int,
                          originX: CGFloat) {
        let ordered = b.type == "numbered-list"
        let base = Marks.baseFont(for: b)
        let attrs = b.node["attrs"]
            as? [String: Any]
        let startRaw = attrs?["start"] as? Int ?? 1
        let start = ordered && startRaw > 1
            ? startRaw : 1
        if depth > 0 || !firstBlock {
            advance(base.pointSize * 0.4)
        }
        let indentPt: CGFloat = depth == 0 ? 28
            : ordered ? 22 : 19
        var textIndent = indentPt * scaleK
        if ordered {
            let widest = (0..<b.itemStates.count)
                .map {
                    PdfDrawFlow.lineWidth(
                        text: "\(start + $0).",
                        font: base)
                }.max() ?? 0
            textIndent = max(textIndent,
                             widest + 8 * scaleK)
        }
        let textX = originX + textIndent
        let textW = max(40, colX + colW - textX)
        // 首行行盒（节奏倍数 1.75，Marks 单点）
        // 与基线：标点与首行同轴。
        let lineBox = base.lineHeight * 1.75
        let baseline = (lineBox - (base.ascender
            - base.descender)) / 2 + base.ascender
        for (i, item) in b.itemStates.enumerated() {
            let a = Marks.withRhythm(
                Marks.attributed(
                    runs: cutHighlight(item.runs),
                    base: base, dark: theme.dark),
                block: item)
            let h = max(measureText(a, width: textW),
                        base.lineHeight)
            keepTogether(height: h + 4)
            advance(2)
            if ordered {
                let marker = "\(start + i)."
                let mw = PdfDrawFlow.lineWidth(
                    text: marker, font: base)
                drawLine(marker, font: base,
                         color: theme.textMain,
                         x: textX - 8 * scaleK - mw,
                         topY: cursor, width: mw + 2,
                         lineHeight: lineBox)
            } else if let c = pageCtx {
                let d = base.pointSize * 0.32
                theme.textMain.setFill()
                c.fillEllipse(in: CGRect(
                    x: textX - 8 * scaleK - d,
                    y: cursor + baseline
                        - base.pointSize * 0.25
                        - d / 2,
                    width: d, height: d))
            }
            if a.length > 0 {
                flowText(a, x: textX, width: textW)
            } else {
                advance(base.lineHeight)
            }
            if let nl = item.nestedList {
                drawList(nl, depth: depth + 1,
                         originX: textX)
            }
            advance(2)
        }
        advance(base.pointSize * 0.4)
    }

    // ── #22 embedCard：快照 = 编辑页兜底段落
    // （纯文本、换行成行）；按段落面绘（纯文
    // 本 + withRhythm、段距 .65em），空文不
    // 绘；== 不切（快照纯文本转义同口径）。──
    func drawEmbed(_ b: BlockState) {
        guard !b.text.isEmpty else { return }
        let base = Marks.baseFont(for: b)
        let a = Marks.withRhythm(
            attr(b.text, base, theme.textMain),
            block: b)
        flowText(a, x: colX, width: colW)
        advance(base.pointSize * 0.65)
    }
}
