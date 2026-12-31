// PDF 自绘分册（SZ216 体量拆分，2026-12-07）：
// 主题单点 + 媒体/卡/列表逐块绘制；口径见 MomentExportPdfDraw.swift 文件头。
import Foundation
import UIKit
import CoreText
import CoreGraphics

struct PdfDrawTheme {
    let dark: Bool
    /// 导出主题令牌（exportTheme v1 生效件；
    /// 默认令牌逐像素不变）。
    let tokens: ExportThemeTokens
    /// 纸面边距（现行边距 × margin 倍率）。
    let margin: CGFloat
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
        let tokens = ExportThemeStore.active
        let palette = tokens.colors(dark: dark)
        func pal(_ hex: String?,
                 _ fallback: UIColor) -> UIColor {
            hex.map { parseColor($0) } ?? fallback
        }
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
            dark: dark, tokens: tokens,
            margin: PdfDrawEngine.margin
                * tokens.marginFactor,
            textMain: pal(palette?.text,
                rz(T.textMainUI)),
            textSecondary: pal(palette?.secondary,
                rz(T.textSecondaryUI)),
            textMuted: pal(palette?.secondary,
                rz(T.quoteTextUI)),
            border: pal(palette?.border,
                rz(T.borderSoftUI)),
            glassControlBg: rz(T.glassControlTintUI),
            glassControlBorder: rz(T.glassBorderUI),
            glassContentBg: pal(palette?.surface,
                rz(T.contentBgUI)),
            glassContentBorder: pal(palette?.border,
                rz(T.borderSoftUI)),
            // 面令牌与编辑面共引单源（内容层
            // 玻璃默认终态，导出同账）。
            codeBg: pal(palette?.surface,
                rz(T.mdFaceCodeBgUI)),
            accent: pal(palette?.accent,
                rz(T.linkBlueUI)),
            iconMuted: rz(T.iconMutedUI),
            mdFaceBg: pal(palette?.surface,
                rz(T.mdFaceBgUI)),
            mdFaceBorder: pal(palette?.border,
                rz(T.mdFaceBorderUI)),
            mdFaceQuoteMark: rz(T.mdFaceQuoteMarkUI),
            mdFaceMathBg: pal(palette?.surface,
                rz(T.mdFaceMathBgUI)),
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
        let pageH = themeContentBottom
            - theme.margin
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
        // 副题只认作者（与 core
        // card_subtitle_author_only 同表同规）。
        if subtitle == source
            || ["小红书", "rednote.com", "QQ音乐",
                "QQ音乐分享", "抖音", "哔哩哔哩",
                "Bilibili", "微信公众号"]
                .contains(subtitle)
            || (mget("type") == "video"
                && (url.contains("bilibili")
                    || url.contains("b23.tv"))) {
            subtitle = ""
        }
        let cover = safeImageUrl(url: mget("cover"))
        let coverImg = cover.isEmpty
            ? nil : urlImage(cover)
        // cardLayout 令牌（二期导出认声明）：
        // core 解析单源经 FFI，默认令牌几何与
        // 旧臂逐值同（pad 14k/10/12、半径
        // cardL、封面 2.4、来源尾行）。
        let tokJson = cardLayoutTokensJson(
            cardLayoutsJson:
                ExportBlocks.cardLayoutsJSON(),
            cardType: isMusic
                ? "musicCard" : "link-card",
            url: url)
        // 令牌含 titleLines 数字：认 [String: Any]
        // 逐键取（旧 [String: String] 整表 cast 必败、
        // 自绘变体全回默认，2026-12-31 定因）。
        let tok = (try? JSONSerialization
            .jsonObject(
                with: Data(tokJson.utf8)))
            as? [String: Any] ?? [:]
        func ts(_ key: String,
                _ fallback: String) -> String {
            tok[key] as? String ?? fallback
        }
        let layout = ts("layout", "top")
        let coverSize = ts("coverSize", "m")
        let baseRatio: CGFloat =
            ts("coverRatio", "2.4") == "16:9"
            ? 16.0 / 9.0
            : ts("coverRatio", "2.4") == "1:1"
            ? 1 : 2.4
        // coverSize：顶图/叠字比例缩放、row 宽档。
        let ratio = layout == "row"
            ? baseRatio
            : baseRatio
            * (coverSize == "s" ? 1.25
               : coverSize == "l" ? 0.8 : 1)
        let sourceMode = ts("source", "tail")
        let badgeStyle = ts("badgeStyle", "full")
        let badgePos = ts("badgePosition",
                          "coverTopLeading")
        let subPos = ts("subtitlePosition",
                        "belowTitle")
        let spacing = ts("spacing", "regular")
        let titleLines = min(max(
            (tok["titleLines"] as? NSNumber)?
                .intValue ?? 2, 1), 3)
        let tone = ts("tone", "neutral")
        let hasCover = !cover.isEmpty
        let isRow = layout == "row" && hasCover
        let isOverlay = layout == "overlay"
            && hasCover
        let showCover = hasCover
            && layout != "compact"
        // 来源落位认几何：尾行/尾胶囊/封面胶囊
        // （无封面/compact 封面胶囊不渲染）。
        let isTailCapsule = sourceMode == "badge"
            && badgeStyle != "hidden"
            && badgePos == "tail"
        let isCoverCapsule = sourceMode == "badge"
            && badgeStyle != "hidden"
            && badgePos != "tail" && showCover
        let sourceInBody = sourceMode == "tail"
        let onDark = isOverlay || tone == "dark"
        if subPos == "hidden" { subtitle = "" }
        advance(8)
        let k = scaleK
        let padH: CGFloat =
            ts("density", "regular") == "compact"
            ? 10 * k
            : ts("density", "regular") == "roomy"
            ? 18 * k : 14 * k
        let padBottom: CGFloat =
            ts("density", "regular") == "compact"
            ? 8
            : ts("density", "regular") == "roomy"
            ? 16 : 12
        let gapTS: CGFloat = spacing == "compact"
            ? 2 : spacing == "roomy" ? 5 : 3
        let gapSS: CGFloat = spacing == "compact"
            ? 3 : spacing == "roomy" ? 6 : 4
        let gapTSO: CGFloat = spacing == "compact"
            ? 5 : spacing == "roomy" ? 9 : 7
        let rowGap: CGFloat = spacing == "compact"
            ? 8 * k : spacing == "roomy"
            ? 16 * k : 12 * k
        let rowCoverW: CGFloat =
            coverSize == "s" ? 64 * k
            : coverSize == "l" ? 128 * k : 96 * k
        let padTop: CGFloat = isOverlay ? 0
            : isRow ? padH
            : layout == "compact" ? 10
            : showCover && !subtitle.isEmpty
            ? (spacing == "compact" ? 4
               : spacing == "roomy" ? 8 : 6)
            : (spacing == "compact" ? 8
               : spacing == "roomy" ? 12 : 10)
        let cardRadius: CGFloat =
            ts("radius", "l") == "s"
            ? Radius.mdImage * k
            : ts("radius", "l") == "m"
            ? theme.radiusCard : radiusCardL
        let textX = colX + padH
            + (isRow ? rowCoverW + rowGap : 0)
        let innerW = colW - padH * 2
            - (isRow ? rowCoverW + rowGap : 0)
        let titleColor = onDark
            ? UIColor.white : theme.textMain
        let subColor = onDark
            ? UIColor.white.withAlphaComponent(0.8)
            : theme.textSecondary
        let srcColor = onDark
            ? UIColor.white.withAlphaComponent(0.8)
            : tone == "platform"
            ? theme.accent : theme.textSecondary
        let titleFont = FontFactory
            .boldVariant(of: quoteFont)
        // CSS line-height 1.4（乘字号）→ 节奏
        // 倍数（乘自然行高）等效换算。
        let titleAttr = clampedCardText(attr(
            title, titleFont, titleColor,
            lineMultiple: 1.4 * titleFont.pointSize
                / titleFont.lineHeight),
            lines: titleLines,
            lineH: titleFont.pointSize * 1.4,
            width: innerW)
        let subAttr = subtitle.isEmpty ? nil
            : clampedCardText(
                attr(subtitle, smallFont, subColor),
                lines: 2,
                lineH: smallFont.lineHeight,
                width: innerW)
        let titleH = measureText(titleAttr,
                                 width: innerW)
        let subH = subAttr.map {
            measureText($0, width: innerW)
        } ?? 0
        let icon = isMusic ? "🎵" : "🔗"
        let iconW = PdfDrawFlow.lineWidth(
            text: icon, font: smallFont)
        let srcAttr = source.isEmpty ? nil
            : attr(source, smallFont, srcColor)
        let srcX = textX + iconW
            + (source.isEmpty ? 0 : 9 * k)
        let srcH = srcAttr.map {
            measureText(
                $0, width: colX + colW - padH
                    - srcX)
        } ?? 0
        let pillH: CGFloat =
            badgeStyle == "compact" ? 22 : 24
        let srcGap = subtitle.isEmpty
            ? gapTSO : gapSS
        let srcRowH = sourceInBody
            ? max(smallFont.lineHeight, srcH)
            : isTailCapsule ? pillH : 0
        let srcPart = srcRowH > 0
            ? srcGap + srcRowH : 0
        let contentH = titleH
            + (subAttr == nil ? 0 : gapTS + subH)
            + srcPart
        let textH = padTop + contentH
            + (isRow ? padH : padBottom)
        let coverH: CGFloat = !showCover ? 0
            : isRow ? rowCoverW / ratio
            : colW / ratio
        // overlay 文叠封面底：总高认封面与文
        // 区大者；row 认缩略图与文区大者
        // （四边垫 padH）。
        let total = isOverlay
            ? max(coverH, textH)
            : isRow
            ? max(coverH + padH * 2, textH)
            : coverH + textH
        keepTogether(height: total)
        guard let c = pageCtx else { return }
        let fitsPage = total
            <= themeContentBottom
                - theme.margin
        let cardRect = CGRect(
            x: colX, y: cursor, width: colW,
            height: total)
        if fitsPage {
            fillCard(cardRect, radius: cardRadius)
            if tone == "dark" && !isOverlay {
                // tone dark 深底（封面随后覆顶，
                // 文区深底与 CSS 同面）。
                UIColor(red: 28 / 255,
                        green: 28 / 255,
                        blue: 30 / 255, alpha: 1)
                    .setFill()
                c.addPath(UIBezierPath(
                    roundedRect: cardRect,
                    cornerRadius: cardRadius)
                    .cgPath)
                c.fillPath()
            }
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
        let cardTop = cursor
        if coverH > 0 {
            if !fitsPage && !isRow && !isOverlay {
                keepTogether(height: coverH)
            }
            // row 缩略图内缩、overlay 封面满卡
            // 高、top 封面整幅（默认旧形）。
            let rect = isRow
                ? CGRect(x: colX + padH,
                         y: cardTop + padH,
                         width: rowCoverW,
                         height: coverH)
                : CGRect(x: colX, y: cardTop,
                         width: colW,
                         height: isOverlay
                             ? total : coverH)
            c.saveGState()
            c.addPath(UIBezierPath(
                roundedRect: isRow
                    ? rect
                    : fitsPage ? cardRect : rect,
                cornerRadius: isRow
                    ? Radius.mdImage * k
                    : cardRadius).cgPath)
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
                    width: rect.width - 32 * k,
                    lineHeight: 20)
            }
            if isOverlay {
                // 叠字渐变（CSS linear-gradient
                // transparent→black .65 同面）：
                // 下半幅逐带 alpha 递增近似。
                let bandH = rect.height / 2
                for i in 0..<16 {
                    UIColor.black
                        .withAlphaComponent(
                            0.65 * CGFloat(i + 1)
                                / 16)
                        .setFill()
                    c.fill(CGRect(
                        x: rect.minX,
                        y: rect.maxY - bandH
                            + bandH
                            * CGFloat(i) / 16,
                        width: rect.width,
                        height: bandH / 16 + 0.5))
                }
            }
            c.restoreGState()
            if isCoverCapsule {
                // 封面胶囊认几何（白字深底/形态档/
                // 小封面隐图标/贴底位 overlay 强制顶）。
                let showIcon = !isRow
                    && badgeStyle != "textOnly"
                let label = source.isEmpty
                    ? icon
                    : showIcon
                    ? icon
                    + (badgeStyle == "full"
                       ? " · " : " ") + source
                    : source
                let pillPad: CGFloat =
                    badgeStyle == "compact"
                    || isRow ? 7 : 10
                let effH = isRow ? 22 : pillH
                drawSourcePill(
                    label: label, x: rect.minX + 8,
                    y: badgePos
                        == "coverBottomLeading"
                        && !isOverlay
                        ? rect.maxY - 8 - effH
                        : rect.minY + 8,
                    maxW: rect.width - 16,
                    height: effH, pad: pillPad)
            }
            if !fitsPage, !url.isEmpty,
               !isRow, !isOverlay {
                registerLink(url: url, rect: rect)
            }
            if !isRow && !isOverlay {
                advance(coverH)
            }
        }
        // 文区顶：top/compact 随封面流、row 与
        // 卡顶齐、overlay 贴卡底。
        if isOverlay {
            cursorYReset(
                to: cardTop + total - textH)
        } else if isRow {
            // 无副题文区垂直居中对封面。
            cursorYReset(to: subtitle.isEmpty
                ? cardTop
                    + max(padH,
                          (total - contentH) / 2)
                : cardTop + padH)
        } else {
            advance(padTop)
        }
        if subPos == "aboveTitle",
           let subAttr {
            flowText(subAttr, x: textX,
                     width: innerW,
                     decorate: decorate)
            advance(gapTS)
        }
        flowText(titleAttr, x: textX,
                 width: innerW, decorate: decorate)
        if subPos != "aboveTitle",
           let subAttr {
            advance(gapTS)
            flowText(subAttr, x: textX,
                     width: innerW,
                     decorate: decorate)
        }
        var srcY = cursor
        if isTailCapsule {
            advance(srcGap)
            srcY = cursor
            let showIcon =
                badgeStyle != "textOnly"
            let label = source.isEmpty
                ? icon
                : showIcon
                ? icon
                + (badgeStyle == "full"
                   ? " · " : " ") + source
                : source
            let pillPad: CGFloat =
                badgeStyle == "compact" ? 7 : 10
            drawSourcePill(
                label: label, x: textX, y: srcY,
                maxW: innerW, height: pillH,
                pad: pillPad)
            advance(pillH)
        }
        if sourceInBody {
            advance(srcGap)
            srcY = cursor
            drawLine(icon, font: smallFont,
                     color: srcColor,
                     x: textX, topY: srcY,
                     width: iconW + 4,
                     lineHeight:
                         smallFont.lineHeight)
            if let srcAttr {
                // 来源点（编辑页 3px 圆、opacity
                // .4；快照 dot span 无样式、文本
                // 层不入字，与快照抽取同口径）。
                srcColor
                    .withAlphaComponent(0.4)
                    .setFill()
                c.fillEllipse(in: CGRect(
                    x: textX + iconW + 3 * k,
                    y: srcY
                        + (smallFont.lineHeight
                            - 3 * k) / 2,
                    width: 3 * k, height: 3 * k))
                flowText(srcAttr, x: srcX,
                         width: colX + colW - padH
                            - srcX,
                         decorate: decorate)
            }
        }
        if fitsPage {
            // 整卡高认 total 单点（row/overlay
            // 文流不决定卡底；默认形与旧
            // srcY+srcRowH+12 逐值同）。
            cursorYReset(to: cardTop + total)
            advance(8)
        } else {
            advance(padBottom + 8)
        }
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
