// MD 面构件与行内原子栅格（任务39；令牌族
// 见 MomentMdFaceTokens.swift，2026-12-29
// SZ216 拆分）：callout 图标 chip/引用引号
// 标/InlineAtomFace 栅格面单源，面色全引
// T.mdFace* 令牌。
import Foundation
import SwiftUI
import UIKit

/// callout 图标玻璃 chip（24px 圆：玻璃控件
/// 罩 + 0.5 玻璃边 + 语义色图标），预览与
/// 编辑行共用单点；游程缘饰标题行以 UIKit
/// 同值复刻（MomentEditorRunLayout）。
struct MdCalloutIconChip: View {
    var icon: String
    var style: String
    @ScaledMetric(relativeTo: .body)
    private var chip: CGFloat = T.mdFaceCalloutChip
    @ScaledMetric(relativeTo: .body)
    private var glyph: CGFloat = T.mdFaceCalloutGlyph
    var body: some View {
        Image(systemName: icon)
            .font(FontFactory.font(size: glyph,
                                   weight: .bold))
            .foregroundStyle(T.calloutAccent(style))
            .frame(width: chip, height: chip)
            .glassControl(radius: chip / 2)
    }
}

/// 引用引号标（左上角小引号字形，accent 色；
/// 挂面左上内距带、文起点 mdFaceQuoteTextX
/// 不变）。预览/编辑行共用，游程面饰以
/// UIKit 绘制同值复刻。
/// 引用边饰（blockLayout quoteEdge）：mark=
/// 现行引号标，bar 左边线（高随面、overlay
/// 满高），none 无边饰。文起点恒
/// mdFaceQuoteTextX 不随边饰变（零跳变）。
struct MdQuoteEdge: View {
    var edge: String
    var body: some View {
        switch edge {
        case "bar":
            RoundedRectangle(cornerRadius: 2)
                .fill(T.mdFaceQuoteMark)
                .frame(width: 3)
                .frame(maxHeight: .infinity)
                .padding(.vertical, 10)
                .padding(.leading, 8)
        case "none":
            EmptyView()
        default:
            MdQuoteMark()
                .padding(.leading, T.mdFaceQuoteMarkX)
                .padding(.top, T.mdFaceQuoteMarkY)
        }
    }
}

struct MdQuoteMark: View {
    var body: some View {
        Text("\u{201C}")
            .font(FontFactory.font(
                size: T.mdFaceQuoteMarkSize,
                weight: .bold))
            .foregroundStyle(T.mdFaceQuoteMark)
            .frame(width: 10, alignment: .leading)
    }
}

/// 行内原子面渲染单点（除表格外全型，
/// 2026-12-12 裁定）：原子以 NSTextAttachment
/// 栅格面随文排、逐型面语言与块级同 MdFace
/// 令牌——引用玻璃面+引号标、callout 淡色面
/// +图标 chip+标题、短代码代码面+等宽 13、
/// 标题 H 级标+级别字阶、待办勾选框（勾选
/// 灰+删除线）、列表 •/N. 标记、公式 ∑/ƒx+
/// tex 等宽+公式面底、divider 线—装饰—线、
/// 媒体图标 chip（型名+件数+说明）。几何行
/// 内紧凑档（内距 10/6、面宽随文测量封顶
/// min(320,文宽−8) 超宽面内折行、圆角钳半高）；面帧即
/// 点按热区（面外空白落文本，见 TextView
/// handleAtomTap 认实际帧不扩边）。栅格而非附件视图：
/// 编辑游程/单块面/PDF 自绘三消费面共用同一
/// 图与度量（PDF 经 CTRunDelegate 占位绘图），
/// 无视图层级与拾起/选区手势面新耦合；深浅
/// 外观与字号入缓存键，外观切换后建串重渲。
/// 基线账：首行基线与同行正文基线对齐
/// （descent = 面高 − 内距 − 首行 ascender），
/// 多行原子撑高行、整体折行不可断。
enum InlineAtomFace {
    struct Render {
        var image: UIImage
        var size: CGSize
        var descent: CGFloat
    }

    private final class Box {
        let render: Render
        init(_ r: Render) { render = r }
    }

    private static let cache =
        NSCache<NSString, Box>()

    static let padH: CGFloat = T.mdFaceInlinePadH
    /// 块间外距/侧（双端同值令牌，Web
    /// .mn-atom margin 同 4）：相邻块间 8，
    /// 光标落位在外距内不贴面边。
    static let gapH: CGFloat = 4
    static let padV: CGFloat = T.mdFaceInlinePadV
    static let maxWidth: CGFloat = 320

    /// 同行混排封顶单点：min(320, 文宽−8)——
    /// 8 = gapH 两侧外距，面+外距恒不超文宽
    /// （双栏窄栏 320 面溢出裁切根治）；文宽
    /// 未知（0，导出/旧调用）回 320 上限。
    /// 下限 64 保领标+内距+数文在场、面内
    /// 折行不裁字。
    static func cap(textWidth: CGFloat) -> CGFloat {
        textWidth > 0
            ? max(64, min(maxWidth, textWidth - 8))
            : maxWidth
    }

    static func render(node: [String: Any],
                       baseFont: UIFont,
                       dark: Bool,
                       textWidth: CGFloat = 0)
        -> Render {
        let capW = cap(textWidth: textWidth)
        let type = BlockKind.canonicalAtomType(node)
            ?? "quote"
        let variant = BlockState.atomVariant(node)
        let body = BlockState.atomBodyText(node)
        let scale = baseFont.pointSize / 16
        // 缓存键含逐型面决定字段（级别/勾选/起
        // 始号/媒体件数/说明/代码语言），任一变
        // 即重渲。
        let keyParts: [String] = [
            type, variant, body,
            BlockState.atomLang(node) ?? "",
            BlockState.atomDraftText(node),
            "\(BlockState.atomLevel(node))",
            BlockState.atomChecked(node) ? "1" : "0",
            "\(BlockState.atomStart(node))",
            "\(BlockState.atomMediaCount(node))",
            "\(scale)", dark ? "1" : "0",
            // 封顶入缓存键：文宽变（单↔双栏/
            // 旋转）同原子按新封顶重渲，不吃
            // 旧宽面图。
            "\(Int(capW.rounded()))",
            Lang.t(BlockState.atomTitleKey(node)),
            // 块样式令牌入键：切换即重渲。
            BlockStyleStore.shared.tokens.cacheKey,
        ]
        let key = keyParts.joined(separator: "|")
            as NSString
        if let hit = cache.object(forKey: key) {
            // 命中只计数（287 W9）：滚动中原子面
            // 全命中而长帧残差仍高 = 重绘不在栅格
            // 绘制、指向 CA 合成；未起臂 count 空
            // 转，热路零增负。
            ScrollPerfBuckets.count("atomHit")
            return hit.render
        }
        // 滚动帧构成桶（286 阳台笔记卡顿定因，
        // 287 W9 分段）：未命中在 draw 内分
        // atomMeasure（文本构建+boundingRect
        // 测量）/atomDraw（栅格绘制）两桶，旧
        // atomFace 合桶退役防长帧工作双计；未起
        // 臂 stamp 为 nil、零时间读。
        let out = draw(node: node, type: type,
                       variant: variant, body: body,
                       scale: scale, dark: dark,
                       capW: capW)
        cache.setObject(Box(out), forKey: key)
        return out
    }

    private static func draw(node: [String: Any],
                             type: String,
                             variant: String,
                             body: String,
                             scale: CGFloat,
                             dark: Bool,
                             capW: CGFloat) -> Render {
        // measure 段起戳（文本构建+测量，见
        // render 注）；未起臂 nil 零读表。
        let measureStamp = ScrollPerfBuckets.stamp()
        let isCallout = type == "callout"
        let isCode = type == "codeBlock"
        let isMedia = type == "image"
            || type == "gallery"
            || type == "imageTextRow"
        let checked = BlockState.atomChecked(node)
        // 逐型正文字体：标题认级别字阶、代码/
        // 公式等宽、媒体 chip 小字、余正文档。
        let bodyFont: UIFont
        switch type {
        case "codeBlock", "formula":
            bodyFont = Marks.dynFont(
                size: 13 * scale, mono: true)
        case "mathBlock":
            bodyFont = Marks.dynFont(
                size: 15 * scale, mono: true)
        case "heading":
            bodyFont = Marks.dynFont(
                size: T.mdFaceHeadingSize(
                    level: BlockState.atomLevel(node))
                    * scale,
                weight: .bold, style: .title2)
        case "image", "gallery", "imageTextRow":
            bodyFont = Marks.dynFont(
                size: 13 * scale, weight: .bold,
                style: .subheadline)
        default:
            bodyFont = Marks.dynFont(
                size: (isCallout ? 14
                       : T.mdFaceQuoteSize) * scale,
                style: .subheadline)
        }
        let titleFont = Marks.dynFont(
            size: T.mdFaceCalloutTitleInline * scale, weight: .bold,
            style: .subheadline)
        // 面内文：callout 标题领起、媒体 chip
        // 型名+件数+说明、divider 装饰字、余正
        // 文直绘（代码/tex 字面量不解标记）。
        let text = NSMutableAttributedString()
        func append(_ s: String, _ f: UIFont,
                    _ c: UIColor = T.textMainUI,
                    strike: Bool = false,
                    charWrap: Bool = false,
                    underline: Bool = false,
                    bg: UIColor? = nil) {
            var attrs: [NSAttributedString.Key: Any] = [
                .font: f, .foregroundColor: c]
            if strike {
                attrs[.strikethroughStyle] = 1
            }
            if underline {
                attrs[.underlineStyle] = 1
            }
            if let bg { attrs[.backgroundColor] = bg }
            if charWrap {
                let ps = NSMutableParagraphStyle()
                ps.lineBreakMode = .byCharWrapping
                attrs[.paragraphStyle] = ps
            }
            text.append(NSAttributedString(
                string: s, attributes: attrs))
        }
        // 文本型内文按 children 标记分段绘（I4：
        // 旧口径纯文本面、粗/斜/码/链/高亮不渲
        // 染）；字面型不经此面。== 高亮字面段剥
        // 定界涂底，与 Web mark 面同口径。
        func appendBody(_ color: UIColor,
                        strikeAll: Bool = false) {
            let ty = type
            var kids = node["children"]
                as? [[String: Any]] ?? []
            if ty == "bulleted-list"
                || ty == "numbered-list",
               let first = kids.first,
               first["type"] as? String
                   == "list-item" {
                kids = first["children"]
                    as? [[String: Any]] ?? []
            }
            if kids.isEmpty {
                append(body, bodyFont, color,
                       strike: strikeAll)
                return
            }
            func seg(_ n: [String: Any],
                     link: Bool) {
                if n["type"] as? String == "link" {
                    for k in n["children"]
                        as? [[String: Any]] ?? [] {
                        seg(k, link: true)
                    }
                    return
                }
                guard let t = n["text"] as? String
                else {
                    for k in n["children"]
                        as? [[String: Any]] ?? [] {
                        seg(k, link: link)
                    }
                    return
                }
                let f = Marks.font(
                    base: bodyFont,
                    bold: n["bold"] as? Bool ?? false,
                    italic: n["italic"] as? Bool
                        ?? false,
                    code: n["code"] as? Bool ?? false)
                let strike = strikeAll
                    || n["strikethrough"] as? Bool
                        == true
                let under = link
                    || n["underline"] as? Bool == true
                let c = link ? T.linkBlueUI : color
                let codeBg = n["code"] as? Bool
                    == true ? Marks.inlineCodeBg : nil
                if n["highlight"] as? Bool == true {
                    append(t, f, c, strike: strike,
                           underline: under,
                           bg: T.mdFaceHighlightUI)
                    return
                }
                // ==…== 字面高亮切段（split_
                // highlight 同口径，未闭合原样）。
                var rest = t
                while let a = rest.range(of: "=="),
                      let b = rest.range(
                        of: "==",
                        range: a.upperBound..<rest.endIndex) {
                    append(String(rest[..<a.lowerBound]),
                           f, c, strike: strike,
                           underline: under, bg: codeBg)
                    append(String(rest[
                        a.upperBound..<b.lowerBound]),
                        f, c, strike: strike,
                        underline: under,
                        bg: T.mdFaceHighlightUI)
                    rest = String(rest[b.upperBound...])
                }
                append(rest, f, c, strike: strike,
                       underline: under, bg: codeBg)
            }
            for k in kids { seg(k, link: false) }
        }
        let bodyColor = type == "todo" && checked
            ? T.doneTextUI : T.textMainUI
        if isCallout {
            append(Lang.t("callout.\(variant)"),
                   titleFont)
            if !body.isEmpty {
                append(" ", bodyFont)
                appendBody(T.textMainUI)
            }
        } else if isMedia {
            var label = Lang.t(
                BlockState.atomTitleKey(node))
            let count = BlockState.atomMediaCount(node)
            if type == "gallery", count > 0 {
                label += " · \(count)"
            }
            append(label, bodyFont)
            if !body.isEmpty {
                append(" ", bodyFont,
                       T.textSecondaryUI)
                if type == "imageTextRow" {
                    appendBody(T.textSecondaryUI)
                } else {
                    append(body, bodyFont,
                           T.textSecondaryUI)
                }
            }
        } else if BlockState.isTextAtom(node) {
            appendBody(bodyColor,
                strikeAll: type == "todo" && checked)
        } else {
            append(body, bodyFont, bodyColor,
                   strike: type == "todo" && checked,
                   charWrap: isCode
                       || type == "formula"
                       || type == "mathBlock")
            // 代码语言尾标（I2 chip 面）：次级色小
            // 字随文，面宽测量含尾标不裁字。
            if isCode, let lang = BlockState
                .atomLang(node) {
                append("  " + lang,
                       Marks.dynFont(size: 11 * scale),
                       T.textSecondaryUI)
            }
        }
        // 领标宽：callout chip/quote 引号/逐型
        // 标记（H 级/勾选框/•/N./∑/ƒx/媒体图
        // 标）独立绘制，文随其后；面宽随文测
        // 量、封顶 maxWidth 面内折行不裁字。
        // 符号领标单源（名+径）：量测与绘制共认，
        // leadW 认图标实宽+间隙不认硬编预留——
        // ƒx 实宽超旧 22 预留、正文压进图标与尾
        // 随文重叠（286 实报，code 无领标/引用标
        // 窄故正常）；∑/媒体同机制。缺失回旧预留。
        let leadSymbol: (name: String,
                         pointSize: CGFloat)? =
            switch type {
            case "mathBlock": (Icons.sum, 14 * scale)
            case "formula": (Icons.function, 13 * scale)
            case "image": (Icons.photo, 14 * scale)
            case "gallery":
                (Icons.photoOnRectangleAngled, 14 * scale)
            case "imageTextRow":
                (Icons.rectangleSplit2x1, 14 * scale)
            default: nil
            }
        let leadIconW = leadSymbol.flatMap {
            UIImage(systemName: $0.name,
                    withConfiguration: UIImage.SymbolConfiguration(
                        pointSize: $0.pointSize, weight: .bold))?.size.width
        }
        let leadW: CGFloat
        switch type {
        case "callout":
            leadW = T.mdFaceCalloutChipInline * scale + 6
        case "quote": leadW = 14
        case "heading": leadW = 30 * scale
        case "todo": leadW = 26 * scale
        case "bulleted-list": leadW = 16 * scale
        case "numbered-list": leadW = 24 * scale
        case "mathBlock", "formula", "image",
             "gallery", "imageTextRow":
            leadW = leadIconW.map { ceil($0) + 6 * scale }
                ?? 22 * scale
        default: leadW = 0
        }
        let maxTextW = max(16,
                           capW - padH * 2 - leadW)
        let measured = text.length == 0
            ? CGRect.zero
            : text.boundingRect(
                with: CGSize(
                    width: maxTextW,
                    height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin,
                          .usesFontLeading],
                context: nil)
        let textW = ceil(min(measured.width,
                             maxTextW))
        let textH = ceil(measured.height)
        let chip = T.mdFaceCalloutChipInline * scale
        // divider 面：线—装饰—线，宽随装饰字
        // （下限 120 保证线段在场），高定档。
        let isDivider = type == "divider"
        let width = isDivider
            ? min(capW, max(120 * scale,
                  padH * 2 + textW + 56 * scale))
            : min(capW, padH * 2 + leadW + textW)
        let height = isDivider
            ? max(28 * scale, textH + padV * 2)
            : max(textH, isCallout ? chip : 0)
                + padV * 2
        let size = CGSize(
            width: width + gapH * 2, height: height)
        // measure 段收口、draw 段起戳：分界 =
        // 几何全定、栅格器开绘前。
        ScrollPerfBuckets.addStamp(
            "atomMeasure", since: measureStamp)
        let drawStamp = ScrollPerfBuckets.stamp()
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        format.opaque = false
        let image = UIGraphicsImageRenderer(
            size: size, format: format).image { ctx in
            UITraitCollection(
                userInterfaceStyle: dark
                    ? .dark : .light).performAsCurrent {
            ctx.cgContext.translateBy(
                x: gapH, y: 0)
            let rect = CGRect(
                x: 0, y: 0, width: width,
                height: height)
            let radius = min(
                isCode || type == "formula"
                    || isDivider
                    ? T.mdFaceInlineRadius
                    : isMedia ? height / 2
                    : T.mdFaceInlineFaceRadius,
                height / 2)
            let path = UIBezierPath(
                roundedRect: rect.insetBy(dx: 0.25,
                                          dy: 0.25),
                cornerRadius: radius)
            if isCallout {
                T.mdFaceCalloutBgUI(
                    variant,
                    tone: BlockStyleStore.shared
                        .tokens.callout.calloutTone)
                    .setFill()
                path.fill()
            } else if isCode {
                T.mdFaceCodeBgUI(
                    surface: BlockStyleStore.shared
                        .tokens.codeBlock.codeSurface)
                    .setFill()
                path.fill()
                T.mdFaceBorderUI.setStroke()
                path.lineWidth = 0.5
                path.stroke()
            } else if type == "mathBlock"
                        || type == "formula" {
                T.mdFaceMathBgUI.setFill()
                path.fill()
                T.mdFaceBorderUI.setStroke()
                path.lineWidth = 0.5
                path.stroke()
            } else {
                T.mdFaceBgUI.setFill()
                path.fill()
                T.mdFaceBorderUI.setStroke()
                path.lineWidth = 0.5
                path.stroke()
            }
            func symbol(_ name: String,
                        atX x: CGFloat,
                        pointSize: CGFloat,
                        color: UIColor,
                        centerX: CGFloat? = nil) {
                let conf = UIImage.SymbolConfiguration(
                    pointSize: pointSize, weight: .bold)
                guard let icon = UIImage(
                    systemName: name,
                    withConfiguration: conf)?
                    .withTintColor(
                        color, renderingMode:
                            .alwaysOriginal)
                else { return }
                let isz = icon.size
                // 居中认实际图宽：SF 图宽含侧轴承
                // 大于 pointSize，按字形径居中恒
                // 偏右 (isz.width-glyph)/2（用户
                // 2026-12-15 真机实报图标偏右）。
                let dx = centerX.map {
                    $0 - isz.width / 2 } ?? x
                icon.draw(in: CGRect(
                    x: dx, y: (height - isz.height) / 2,
                    width: isz.width,
                    height: isz.height))
            }
            func leadText(_ s: String,
                          _ f: UIFont,
                          _ c: UIColor) {
                let a = NSAttributedString(
                    string: s, attributes: [
                        .font: f, .foregroundColor: c])
                let sz = a.size()
                a.draw(at: CGPoint(
                    x: padH,
                    y: (height - sz.height) / 2))
            }
            switch type {
            case "callout":
                let chipRect = CGRect(
                    x: padH,
                    y: (height - chip) / 2,
                    width: chip, height: chip)
                let circle = UIBezierPath(
                    ovalIn: chipRect.insetBy(
                        dx: 0.25, dy: 0.25))
                T.mdFaceCalloutChipBgUI.setFill()
                circle.fill()
                // 镜面边（GlassCard 回退玻璃同
                // 配方：白 0.95→0.25→黑 0.10 斜
                // 渐变 1pt），栅格无材质靠回退罩
                // +镜面边显玻璃包裹，与块面系统
                // 玻璃圆同语言。
                ctx.cgContext.saveGState()
                let ring = UIBezierPath(
                    ovalIn: chipRect.insetBy(
                        dx: 0.25, dy: 0.25))
                ring.append(UIBezierPath(
                    ovalIn: chipRect.insetBy(
                        dx: 1.25, dy: 1.25)))
                ring.usesEvenOddFillRule = true
                ring.addClip()
                if let grad = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [
                        UIColor.white
                            .withAlphaComponent(0.95)
                            .cgColor,
                        UIColor.white
                            .withAlphaComponent(0.25)
                            .cgColor,
                        UIColor.black
                            .withAlphaComponent(0.10)
                            .cgColor,
                    ] as CFArray,
                    locations: [0, 0.5, 1]) {
                    ctx.cgContext.drawLinearGradient(
                        grad,
                        start: CGPoint(
                            x: chipRect.minX,
                            y: chipRect.minY),
                        end: CGPoint(
                            x: chipRect.maxX,
                            y: chipRect.maxY),
                        options: [])
                }
                ctx.cgContext.restoreGState()
                let iconName: String
                switch variant {
                case "tip":
                    iconName = Icons.lightbulbFill
                case "warning":
                    iconName = Icons
                        .exclamationmarkTriangleFill
                case "important":
                    iconName = Icons
                        .exclamationmarkCircleFill
                case "caution":
                    iconName = Icons
                        .exclamationmarkOctagonFill
                default:
                    iconName = Icons.infoCircleFill
                }
                symbol(iconName,
                       atX: chipRect.minX,
                       pointSize:
                           T.mdFaceCalloutGlyphInline
                           * scale,
                       color: T.calloutAccentUI(variant),
                       centerX: chipRect.midX)
            case "quote":
                switch BlockStyleStore.shared
                    .tokens.quote.quoteEdge {
                case "bar":
                    T.mdFaceQuoteMarkUI.setFill()
                    UIBezierPath(
                        roundedRect: CGRect(
                            x: padH - 2, y: padV,
                            width: 3,
                            height: max(
                                0, height - padV * 2)),
                        cornerRadius: 2).fill()
                case "none":
                    break
                default:
                    let mark = NSAttributedString(
                        string: "\u{201C}",
                        attributes: [
                            .font: Marks.dynFont(
                                size:
                                    T.mdFaceQuoteMarkSize
                                    * scale,
                                weight: .bold),
                            .foregroundColor:
                                T.mdFaceQuoteMarkUI])
                    mark.draw(at: CGPoint(
                        x: padH - 2,
                        y: max(0, padV - 2)))
                }
            case "heading":
                leadText(
                    "H\(BlockState.atomLevel(node))",
                    Marks.dynFont(
                        size: 11 * scale,
                        weight: .bold,
                        style: .caption1),
                    T.glassLabelAccentUI)
            case "todo":
                let box = CGRect(
                    x: padH, y: (height - 18 * scale) / 2,
                    width: 18 * scale,
                    height: 18 * scale)
                // 标记形认 blockLayout
                // todoMarker（圆角半径表形：
                // circle 全圆/square 小圆角/
                // diamond 菱形路径）。
                let marker = BlockStyleStore
                    .shared.tokens.todo.todoMarker
                let bp: UIBezierPath
                if marker == "diamond" {
                    bp = UIBezierPath()
                    bp.move(to: CGPoint(
                        x: box.midX, y: box.minY))
                    bp.addLine(to: CGPoint(
                        x: box.maxX, y: box.midY))
                    bp.addLine(to: CGPoint(
                        x: box.midX, y: box.maxY))
                    bp.addLine(to: CGPoint(
                        x: box.minX, y: box.midY))
                    bp.close()
                } else {
                    bp = UIBezierPath(
                        roundedRect: box,
                        cornerRadius: (marker
                            == "circle" ? 5 : 2)
                            * scale)
                }
                if checked {
                    T.glassLabelAccentUI.setFill()
                    bp.fill()
                    symbol("checkmark",
                           atX: box.minX + 3 * scale,
                           pointSize: 11 * scale,
                           color: .white)
                } else {
                    T.mdFaceBorderUI.setStroke()
                    bp.lineWidth = 1.2
                    bp.stroke()
                }
            case "bulleted-list":
                leadText("•", bodyFont,
                         T.glassLabelAccentUI)
            case "numbered-list":
                leadText(
                    "\(BlockState.atomStart(node)).",
                    bodyFont, T.glassLabelAccentUI)
            case "mathBlock", "formula", "image",
                 "gallery", "imageTextRow":
                // 绘制认量测同一 leadSymbol，同账。
                if let leadSymbol {
                    symbol(leadSymbol.name, atX: padH,
                           pointSize:
                               leadSymbol.pointSize,
                           color: T.glassLabelAccentUI)
                }
            case "divider":
                // 线—装饰—线：装饰居中、两侧线段
                // 随面宽伸缩（面外无热区，命中认
                // 本帧）。
                let midY = height / 2
                let gap: CGFloat = textW > 0
                    ? textW + 16 * scale : 0
                T.mdFaceBorderUI.setStroke()
                for seg in [
                    CGRect(x: padH, y: midY,
                           width: (width - gap) / 2
                               - padH, height: 0),
                    CGRect(x: (width + gap) / 2,
                           y: midY,
                           width: width - padH
                               - (width + gap) / 2,
                           height: 0),
                ] where seg.width > 4 {
                    let lp = UIBezierPath()
                    lp.move(to: CGPoint(
                        x: seg.minX, y: midY))
                    lp.addLine(to: CGPoint(
                        x: seg.maxX, y: midY))
                    lp.lineWidth = 1
                    lp.stroke()
                }
                if text.length > 0 {
                    text.draw(in: CGRect(
                        x: (width - textW) / 2,
                        y: (height - textH) / 2,
                        width: textW, height: textH))
                }
            default:
                break
            }
            if text.length > 0, !isDivider {
                text.draw(in: CGRect(
                    x: padH + leadW, y: padV,
                    width: textW,
                    height: height - padV * 2))
            }
            _ = ctx
            }
        }
        ScrollPerfBuckets.addStamp(
            "atomDraw", since: drawStamp)
        let firstAscender = isCallout
            ? titleFont.ascender : bodyFont.ascender
        let descent = max(
            0, height - padV - firstAscender)
        return Render(image: image, size: size,
                      descent: descent)
    }
}
