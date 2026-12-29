// MD 面令牌族（任务39，MD 样式融合 P0）：
// MD 预览/编辑面饰/导出壳共用的「内容卡缩小
// 同族」面语言单源——玻璃内容罩同值面底、
// glass-content-border 同值描边、块面圆角 18
// （用户 2026-12-09 裁定）、行内面 8、chip
// 999。Web 对应 --md-face-*（同值登记于
// docs/reports/md_style_fusion_ios_20261209.md
// 令牌表）；旧 quote 10/block 12 分裂、引用左
// 条、实灰代码面、高亮 25% 直角等旧形态随本
// 族退役，消费面全量改引此处、不散落字面量。
import Foundation
import SwiftUI
import UIKit

extension T {
    // ── 几何 ──────────────────────────────
    /// 块面圆角（引用/callout/代码/表格/块
    /// 公式统一 18，介于旧 block 12 与
    /// cardS 22 之间、与内距 14 同心派生）。
    static let mdFaceRadius: CGFloat = 18
    /// 行内面圆角（行内代码）。
    static let mdFaceInlineRadius: CGFloat = 8
    /// 高亮面圆角。
    static let mdFaceHighlightRadius: CGFloat = 6
    /// chip 圆角（标签/语言标签/callout 图标
    /// 圆）。
    static let mdFaceChipRadius: CGFloat = 999
    /// callout 图标玻璃 chip 径。
    static let mdFaceCalloutChip: CGFloat = 24
    /// callout 图标字形径（块面 chip 内）。
    static let mdFaceCalloutGlyph: CGFloat = 13
    /// callout 标题字号（块面）。
    static let mdFaceCalloutTitleSize: CGFloat = 15
    /// 混排紧凑档比例（线I 2026-12-15 统一：
    /// 混排面与单行块面共用同一令牌源、按
    /// 3/4 缩放——chip 24→18、字形 13→9.75、
    /// 标题 15→14（1.1.9 定档）；面色/图标底/
    /// 图标色/字色恒同源不分叉，旧混排 chip
    /// 暗实底 mdFaceBgUI 与块面玻璃 chip 分叉
    /// 即用户实报不协调主因）。
    static let mdFaceCalloutChipInline: CGFloat =
        mdFaceCalloutChip * 3 / 4
    static let mdFaceCalloutGlyphInline: CGFloat =
        mdFaceCalloutGlyph * 3 / 4
    static let mdFaceCalloutTitleInline: CGFloat = 14
    /// callout 图标 chip 底（玻璃包裹：块面
    /// SwiftUI glassControl 系统玻璃；UIKit
    /// 缘饰/混排栅格无材质通道，认控件回退
    /// 玻璃罩 glassControlFallbackTint 同值
    /// 浅白 0.10/深 38383C 0.18 + 镜面边，
    /// 透出面色显玻璃——旧 glassControlTintUI
    /// 实罩 0.60/0.543 无材质承托在背景图/
    /// 深色面呈暗实圆，与块面玻璃圆分叉，
    /// 用户 2026-12-15 12:26 真机实报二修）。
    static var mdFaceCalloutChipBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x38383C)
                    .withAlphaComponent(0.18)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.10)
        }
    }
    /// 行内面圆角（引用/callout/标题/块公式
    /// 混排档：块面 18 按行高缩放的紧凑值，
    /// 双端同值 Web --md-face-inline-face-
    /// radius；代码/行内公式恒 8 不随）。
    static let mdFaceInlineFaceRadius: CGFloat = 12
    /// 行内面内距（纵 3 定档不破行高、横 10，
    /// 双端同值）。
    static let mdFaceInlinePadH: CGFloat = 10
    static let mdFaceInlinePadV: CGFloat = 3
    /// 块面横内距（现行 14 保留）。
    static let mdFacePadH: CGFloat = 14
    /// 块面纵内距（12，块公式面双端同值单源：
    /// Web --md-face-pad-v 同值，预览/编辑/导出
    /// PDF 四面共引、不散写字面量）。
    static let mdFacePadV: CGFloat = 12
    /// 引用面纵内距（预览/编辑/真型行同值
    /// 10，Web 12 与 iOS 预览分叉以预览为
    /// 准保两态零跳变；宽屏预览 9 为宽档
    /// 变体不在本令牌）。
    static let mdFaceQuotePadV: CGFloat = 10
    /// 引用文起点（fix/quote-mark-overlap：
    /// 旧 17 = 左条时代文位，引号标 6 + 18pt
    /// 粗体字形宽≈9 后间隙仅 2、宽屏 15 时
    /// ≈0 且标随 Dynamic Type 缩放必压首字；
    /// 现 21 = 标位 6 + 字形 9 + 间隙 6，宽屏
    /// 19 同 -2 档（Web 34→32 同判据）。预览/
    /// 编辑行/游程缩进/PDF/导出壳全引本族，
    /// 不散写字面量。Web 对应
    /// --md-face-quote-text-x（34/32，标
    /// 13/20px）——双端预留带不变量同、绝对
    /// 值按各自面内距档。）。
    static let mdFaceQuoteTextX: CGFloat = 21
    static let mdFaceQuoteTextXWide: CGFloat = 19
    /// 引号标位/字号（面左上内距带）。
    static let mdFaceQuoteMarkX: CGFloat = 6
    static let mdFaceQuoteMarkY: CGFloat = 7
    static let mdFaceQuoteMarkSize: CGFloat = 18
    /// 引用正文字号（去灰字降级、正文色
    /// 15px；callout 正文 14 不随）。
    static let mdFaceQuoteSize: CGFloat = 15

    // ── 表格（fix/table-style-parity）─────
    /// 表格令牌族：Web --md-table-* 逐值同源
    /// （tokens.css 登记表）。行高恒 1.75×字号
    /// （minimumLineHeight 兑现，见 MdRender.
    /// attributed lineHeightFactor），不再走
    /// withRhythm 倍数乘自然行高（等效 ≈2.09、
    /// 每行高 Web 约 4pt，用户实报双端不一样
    /// 的主因之一）；cell max/min 为含 pad 的
    /// border-box 总宽（Web 同盒，frame 须在
    /// padding 外侧）；分隔线 1pt borderSoft
    /// （Web 1px --border-color 同值，旧系统
    /// Divider 深线退役）；外距 11.2=0.8×14 供
    /// 导出面，编辑预览外距归宿主 spacing。
    static let mdTableFontSize: CGFloat = 14
    static let mdTableHeadSize: CGFloat = 13
    static let mdTableLineHeight: CGFloat = 1.75
    static let mdTableCellPadV: CGFloat = 9
    static let mdTableCellPadH: CGFloat = 12
    static let mdTableCellPadVWide: CGFloat = 7
    static let mdTableCellPadHWide: CGFloat = 9
    static let mdTableMinWidth: CGFloat = 160
    static let mdTableCellMaxWidth: CGFloat = 288
    static let mdTableCellMinWidth: CGFloat = 80
    static let mdTableCellMinWidthWide: CGFloat = 80
    static let mdTableMarginV: CGFloat = 11.2
    static let mdTableSeparatorWidth: CGFloat = 1
    static var mdTableSeparator: Color { borderSoft }
    static var mdTableSeparatorUI: UIColor {
        borderSoftUI
    }

    /// 标题字阶单点（与标题胶囊呼应：26/21/
    /// 18，H4 17、H5 13、H6 11 尾档保留）。
    static func mdFaceHeadingSize(level: Int)
        -> CGFloat {
        level <= 1 ? 26 : level == 2 ? 21
            : level == 3 ? 18 : level == 4 ? 17
            : level == 5 ? 13 : 11
    }

    // ── 面底/描边 ─────────────────────────
    /// 块面底：玻璃内容罩同值（浅白 0.84 /
    /// 深 202024 0.84，Web --glass-content-bg
    /// backdrop 支同值）。
    static var mdFaceBg: Color {
        dynA(0xFFFFFF, 0.84, 0x202024, 0.84)
    }
    static var mdFaceBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.84)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.84)
        }
    }
    /// 嵌套引用面底（面色递进一档：罩层
    /// 0.84 → 0.92）。
    static var mdFaceBgNested: Color {
        dynA(0xFFFFFF, 0.92, 0x202024, 0.92)
    }
    /// 代码面底：玻璃面叠 fill-subtle 一档的
    /// 合成值（浅：白 0.84 ⊕ 黑 0.03 =
    /// F6F6F6/0.845；深：202024 0.84 ⊕ 白
    /// 0.04 = 2A2A2E/0.846），不再实灰。
    static var mdFaceCodeBg: Color {
        dynA(0xF6F6F6, 0.845, 0x2A2A2E, 0.846)
    }
    static var mdFaceCodeBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x2A2A2E)
                    .withAlphaComponent(0.846)
                : UIColor(rgb: 0xF6F6F6)
                    .withAlphaComponent(0.845)
        }
    }
    /// 块公式极淡面底（玻璃罩半档 0.45，
    /// 用户裁定默认开）。
    static var mdFaceMathBg: Color {
        dynA(0xFFFFFF, 0.45, 0x202024, 0.45)
    }
    static var mdFaceMathBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x202024)
                    .withAlphaComponent(0.45)
                : UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.45)
        }
    }
    /// 块面描边：glass-content-border 同值
    /// （0.5px 消费；有面色差的 callout 淡色
    /// 面去描边、不消费本令牌）。
    static var mdFaceBorder: Color {
        dynA(0x000000, 0.16, 0xFFFFFF, 0.16)
    }
    static var mdFaceBorderUI: UIColor {
        glassBorderUI
    }
    /// 引用引号标色（accent 同族
    /// glassLabelAccent 值）。
    static var mdFaceQuoteMark: Color {
        glassLabelAccent
    }
    static var mdFaceQuoteMarkUI: UIColor {
        glassLabelAccentUI
    }

    /// Callout 淡色面（语义色 7–9% 浅 /
    /// 16–18% 深，与 Web --md-callout-*-bg
    /// 逐值同源；旧实色近似退役）。去描边
    /// 留淡色面，语义靠图标 chip + 标题。
    static func mdFaceCalloutBg(_ v: String)
        -> Color {
        switch v {
        case "tip":
            return dynA(0x34C759, 0.09, 0x30D158, 0.16)
        case "warning":
            return dynA(0xFF9500, 0.09, 0xFF9F0A, 0.16)
        case "important":
            return dynA(0xAF52DE, 0.08, 0xBF5AF2, 0.17)
        case "caution":
            return dynA(0xE0433A, 0.07, 0xFF453A, 0.16)
        default:
            return dynA(0x007AFF, 0.07, 0x0A84FF, 0.18)
        }
    }
    static func mdFaceCalloutBgUI(_ v: String)
        -> UIColor {
        UIColor { tc in
            let dark = tc.userInterfaceStyle == .dark
            switch v {
            case "tip":
                return UIColor(rgb: dark ? 0x30D158
                    : 0x34C759).withAlphaComponent(
                        dark ? 0.16 : 0.09)
            case "warning":
                return UIColor(rgb: dark ? 0xFF9F0A
                    : 0xFF9500).withAlphaComponent(
                        dark ? 0.16 : 0.09)
            case "important":
                return UIColor(rgb: dark ? 0xBF5AF2
                    : 0xAF52DE).withAlphaComponent(
                        dark ? 0.17 : 0.08)
            case "caution":
                return UIColor(rgb: dark ? 0xFF453A
                    : 0xE0433A).withAlphaComponent(
                        dark ? 0.16 : 0.07)
            default:
                return UIColor(rgb: dark ? 0x0A84FF
                    : 0x007AFF).withAlphaComponent(
                        dark ? 0.18 : 0.07)
            }
        }
    }

    // ── 行内面 ────────────────────────────
    /// 行内代码底：fill-subtle 同值、去描边
    /// （圆角 mdFaceInlineRadius，属性串面
    /// 无圆角通道、导出 CSS 兑现）。
    static var mdFaceInlineCodeBgUI: UIColor {
        UIColor { tc in
            tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0xFFFFFF)
                    .withAlphaComponent(0.04)
                : UIColor(rgb: 0x000000)
                    .withAlphaComponent(0.03)
        }
    }
    /// fill-subtle UIColor 变体（与
    /// mdFaceInlineCodeBgUI 同值，表头底等
    /// 导出变量消费）。
    static var fillSubtleUI: UIColor {
        mdFaceInlineCodeBgUI
    }
    /// 高亮底：accent 黄同族柔和档（浅
    /// 30% / 深 35%，圆角
    /// mdFaceHighlightRadius）。
    static var mdFaceHighlight: Color {
        dynA(0xFFCC00, 0.30, 0xFFCC00, 0.35)
    }
    static var mdFaceHighlightUI: UIColor {
        UIColor { tc in
            UIColor(red: 1.0, green: 0.8, blue: 0,
                    alpha: tc.userInterfaceStyle
                        == .dark ? 0.35 : 0.30)
        }
    }
    /// 标签 chip 底：fill-accent-10 同值
    /// （字 glassLabelAccent、圆角 999 与
    /// 首页标签同构；属性串面底色兑现、圆角
    /// 归导出 CSS）。
    static var mdFaceTagBg: Color {
        dynA(0x007AFF, 0.10, 0x007AFF, 0.10)
    }
    static var mdFaceTagBgUI: UIColor {
        UIColor(red: 0, green: 122.0 / 255, blue: 1,
                alpha: 0.10)
    }
    /// 链接下划线色：linkBlue 淡档（线厚
    /// 0.08em 属性串无通道、淡色兑现）。
    static var mdFaceLinkUnderlineUI: UIColor {
        UIColor { tc in
            (tc.userInterfaceStyle == .dark
                ? UIColor(rgb: 0x72B7FF)
                : UIColor(rgb: 0x005BBB))
                .withAlphaComponent(0.35)
        }
    }
}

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
                T.mdFaceCalloutBgUI(variant).setFill()
                path.fill()
            } else if isCode {
                T.mdFaceCodeBgUI.setFill()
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
                let mark = NSAttributedString(
                    string: "\u{201C}",
                    attributes: [
                        .font: Marks.dynFont(
                            size: T.mdFaceQuoteMarkSize
                                * scale,
                            weight: .bold),
                        .foregroundColor:
                            T.mdFaceQuoteMarkUI])
                mark.draw(at: CGPoint(
                    x: padH - 2, y: max(0, padV - 2)))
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
                let bp = UIBezierPath(
                    roundedRect: box,
                    cornerRadius: 5 * scale)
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
