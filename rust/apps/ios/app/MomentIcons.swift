import Foundation
import SwiftUI
import UIKit

// ── 图标集全局单源（图标批 refactor/icons-single-
// source，用户 2026-11-29 裁定：样式变量与图标集
// 各独立成文件、做全局统一环境，消费面全量引此
// 单源、不散落字面量；形态参照 Web src/icons.rs）──
//
// 本文件是主 App 全部 SF Symbol 名的唯一定义点：
// 消费面（Image(systemName:) / Label(systemImage:) /
// icon 字段定义点）只引 Icons.<名>，符号名字面量
// 不得散落他文件（verify [113] GS113 零残留锁）。
// 只收编「符号名」一维：字号/字重/颜色/渲染模式等
// 呈现参数留在各消费点不动。iconPack 30 语义
// 槽位对应常量改认生效声明派生（MomentIconPack，
// 无生效包回默认符号逐字不变）；锁/权限/危险
// 常量（lock/trash/warning/faceid 等）恒字面
// 不入槽位，插件不可替换。
// 判外自持（不在本单源面内，理由逐项）：
// ① MomentLiveOpsWidget.swift 的 LiveOpStyle
//    .symbol/kindSymbol——小组件扩展单独编译
//    （build-app2.sh 扩展遍只含 Widget + Attributes
//    两文件）、跨进程不可引主 App 文件；
// ② 开屏 NativeFailureSplashIcon——Canvas 路径
//    绘制、无 SF Symbol 字面，自持于 MomentApp
//    .swift 段 45（裁定不拆）；
// ③ DinoView——SVG path 线稿、无 SF Symbol 字
//    面，自持于 MomentHome.swift 首页族（拆分
//    B15 后所在文件）。
enum Icons {
    static var photo: String {
        IconPackStore.shared.symbol("photo")
    }
    static let photoBadgePlus = "photo.badge.plus"
    static let photoBadgeExclamationmark = "photo.badge.exclamationmark"
    static var photoOnRectangleAngled: String {
        IconPackStore.shared.symbol("gallery")
    }
    static let lockFill = "lock.fill"
    static var magnifyingglass: String {
        IconPackStore.shared.symbol("search")
    }
    static let xmarkCircleFill = "xmark.circle.fill"
    static let xmarkOctagonFill = "xmark.octagon.fill"
    static let trash = "trash"
    /// 左滑三钮实心族（线 I 2026-12-28）：
    /// 钮面只显图标居中，置顶/锁定/删除同
    /// 认实心变体同族（旧描边 pin 窄高墨迹
    /// 弱于锁定/删除）；描边名保留给菜单/
    /// 指南等行面消费，不撞形。
    static let trashFill = "trash.fill"
    static var pencil: String {
        IconPackStore.shared.symbol("edit")
    }
    static var pin: String {
        IconPackStore.shared.symbol("pin")
    }
    static var pinSlash: String {
        IconPackStore.shared.symbol("unpin")
    }
    static let pinFill = "pin.fill"
    static let pinSlashFill = "pin.slash.fill"
    static let exclamationmarkTriangle = "exclamationmark.triangle"
    static let exclamationmarkTriangleFill = "exclamationmark.triangle.fill"
    static let exclamationmarkCircle = "exclamationmark.circle"
    static let exclamationmarkCircleFill = "exclamationmark.circle.fill"
    static let exclamationmarkOctagonFill = "exclamationmark.octagon.fill"
    static let exclamationmarkBubble = "exclamationmark.bubble"
    static let infoCircleFill = "info.circle.fill"
    static let lightbulbFill = "lightbulb.fill"
    static var noteText: String {
        IconPackStore.shared.symbol("note")
    }
    static var number: String {
        IconPackStore.shared.symbol("tag")
    }
    static var link: String {
        IconPackStore.shared.symbol("link")
    }
    static var musicNote: String {
        IconPackStore.shared.symbol("music")
    }
    static var playRectangle: String {
        IconPackStore.shared.symbol("video")
    }
    static let playCircleFill = "play.circle.fill"
    static let videoBadgeExclamationmark = "video.badge.exclamationmark"
    static var paperclip: String {
        IconPackStore.shared.symbol("attach")
    }
    static var squareAndArrowUp: String {
        IconPackStore.shared.symbol("share")
    }
    static var squareAndArrowDown: String {
        IconPackStore.shared.symbol("import")
    }
    static let chevronRight = "chevron.right"
    /// 拼图只归插件面（插件行/空态）；扩展
    /// 入口认 PermGlyph.hub，勿再同形（§162）。
    static var puzzlePiece: String {
        IconPackStore.shared.symbol("plugin")
    }
    static let chevronLeft = "chevron.left"
    static let chevronDown = "chevron.down"
    static let chevronUp = "chevron.up"
    static let chevronLeftForwardslashChevronRight = "chevron.left.forwardslash.chevron.right"
    static let ellipsis = "ellipsis"
    static let ellipsisCircle = "ellipsis.circle"
    static let checkmark = "checkmark"
    static let checkmarkCircle = "checkmark.circle"
    static let checkmarkCircleFill = "checkmark.circle.fill"
    static var rectangleSplit2x1: String {
        IconPackStore.shared.symbol("columns")
    }
    static let checkmarkSquareFill = "checkmark.square.fill"
    static let checkmarkDiamondFill = "checkmark.diamond.fill"
    static let diamond = "diamond"
    static let xmark = "xmark"
    static let circle = "circle"
    static let square = "square"
    static let textformatSize = "textformat.size"
    static let textAlignleft = "text.alignleft"
    static let textCursor = "text.cursor"
    static var quoteOpening: String {
        IconPackStore.shared.symbol("quote")
    }
    static var checklist: String {
        IconPackStore.shared.symbol("checklist")
    }
    static let minus = "minus"
    static let bold = "bold"
    static let italic = "italic"
    static let highlighter = "highlighter"
    static let sum = "sum"
    static var tablecells: String {
        IconPackStore.shared.symbol("table")
    }
    static let listBullet = "list.bullet"
    static let listNumber = "list.number"
    static var function: String {
        IconPackStore.shared.symbol("formula")
    }
    static let strikethrough = "strikethrough"
    static let docRichtext = "doc.richtext"
    static let docTextMagnifyingglass = "doc.text.magnifyingglass"
    static let scissors = "scissors"
    static let docOnDoc = "doc.on.doc"
    static let docOnClipboard = "doc.on.clipboard"
    static var arrowUturnBackward: String {
        IconPackStore.shared.symbol("undo")
    }
    static var arrowUturnForward: String {
        IconPackStore.shared.symbol("redo")
    }
    static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"
    static let arrowCounterclockwiseCircle = "arrow.counterclockwise.circle"
    static var paintpalette: String {
        IconPackStore.shared.symbol("palette")
    }
    static let bellBadge = "bell.badge"
    static let location = "location"
    static var camera: String {
        IconPackStore.shared.symbol("camera")
    }
    static let mic = "mic"
    static let waveform = "waveform"
    static let faceid = "faceid"
    static let touchid = "touchid"
    static let network = "network"
    static var calendar: String {
        IconPackStore.shared.symbol("calendar")
    }
    static let timer = "timer"
    static let paperplane = "paperplane"
    static let eye = "eye"
    static let eyeSlash = "eye.slash"
    // 配对能力行无框特性图标（方案 A）。
    static var archivebox: String {
        IconPackStore.shared.symbol("backup")
    }
    static let handDraw = "hand.draw"
    static let handTap = "hand.tap"
    static let personCropCircle = "person.crop.circle"
    /// 插件未声明 icon 时的回落徽章（声明面
    /// 符号名是 manifest 数据、非代码字面）。
    static let pluginDefault = "puzzlepiece.extension.fill"
    // 高级页五组行图标（高级页批；队列行
    // 272 批退役、queue 图标随行删）。
    static let shortcuts = "bolt"
    static let bolt = "bolt"
    static var bell: String {
        IconPackStore.shared.symbol("bell")
    }
    static let warning = "exclamationmark.triangle"
    static let list = "list.bullet"
    // 设置入口行图标（设置族批，outline 规律）。
    static var globe: String {
        IconPackStore.shared.symbol("globe")
    }
    static var lightbulb: String {
        IconPackStore.shared.symbol("guide")
    }
    static let envelope = "envelope"
    static let infoCircle = "info.circle"
    static var cloudSun: String {
        IconPackStore.shared.symbol("weather")
    }
    static let stethoscope = "stethoscope"
    static let lock = "lock"
    static let lockOpen = "lock.open"
    static let lockOpenFill = "lock.open.fill"
}

/// 斜杠菜单入口字形（2026-12-12 用户裁定）：
/// 键盘上方胶囊是 / 菜单另一入口，旧 textformat
/// .size（Aa 大小）只传字号。字形 = 左斜杠 +
/// 右三条菜单项横条（长短错落如块菜单行），传
/// 达「/ 插入块菜单」；描边圆头与 SF 线性图标
/// 同风格，frame 等比缩放。初版斜杠+双块形似百分号，已弃。
struct SlashMenuGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        // 左斜杠。
        p.move(to: CGPoint(x: rect.minX + w * 0.30,
                           y: rect.minY + h * 0.12))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.08,
                              y: rect.minY + h * 0.88))
        // 右菜单项横条三行。
        for (y, len) in [(0.24, 0.52),
                         (0.50, 0.40),
                         (0.76, 0.46)] {
            p.move(to: CGPoint(
                x: rect.minX + w * 0.42,
                y: rect.minY + h * y))
            p.addLine(to: CGPoint(
                x: rect.minX + w * (0.42 + len),
                y: rect.minY + h * y))
        }
        return p
    }
}

/// 待办几何单点（2026-12-09 双形态同构裁定）：
/// 种子真型 todo 与 / 插入 MD 任务预览共用同一
/// 账——行左 leading 8 + 勾选命中槽 44 + 文侧
/// gap 10 = 文起点 62；圆框字形 22 封顶 30。
/// 任一面改几何只改此处，禁止各面自带常数漂移。
enum TodoGeom {
    static let leading: CGFloat = 8
    static let slot: CGFloat = 44
    static let gap: CGFloat = 10
    static let textStart: CGFloat = leading + slot + gap
    static let icon: CGFloat = 22
    static let iconCap: CGFloat = 30

    /// 首行字形中心距文本顶的偏移（2026-12-09
    /// 单行文本下沉根治）：TextKit 把 lineHeight
    /// Multiple 放大出的行高差全量加在基线之上
    /// （Marks.listMarkerTopOffset 同机制），首行
    /// 基线 = 行高差 + 字体 ascender，字形中心 =
    /// 基线 − 上下伸半距。旧账以布局高/2（28/2=
    /// 14）锚圆心，实测字形中心约 23.9、文本相对
    /// 图标下沉约 10pt。SwiftUI 面（MD 预览/
    /// BlockRow）以此锚圆心，游程面以实测基线
    /// 同式（RunLayout 首行中心）。
    static func firstLineCenterOffset(
        font: UIFont, multiple: CGFloat) -> CGFloat {
        font.lineHeight * (multiple - 1)
            + (font.ascender - font.descender) / 2
    }

    /// 待办标记附件 bounds.y（B 面 MD 单
    /// 宿主 compileList 附件面，2026-12-30
    /// 301 真机文本下沉根治）：附件与正文
    /// 共基线，圆心须锚首行字形中心（同
    /// 上规范，多行亦锚首行不锚整段）。
    /// 字形中心在基线之上 (asc+desc)/2
    /// （desc 为负），附件高 icon、圆心在
    /// 图中心，故 bounds.y = 字形中心 −
    /// icon/2。旧账 y=−descender 把附件底
    /// 抬到基线之上 |desc|，圆心高出字形
    /// 中心约 icon/2−asc/2+|desc|/2 ≈ 9pt，
    /// 文本相对图标下沉。
    /// 待办标记形（blockLayout todoMarker）：
    /// circle=现值，square/diamond 同槽同色
    /// 只换字形（Web bls-todo-* 同形）。
    static func symbol(
        checked: Bool, marker: String
    ) -> String {
        switch marker {
        case "square":
            return checked
                ? Icons.checkmarkSquareFill
                : Icons.square
        case "diamond":
            return checked
                ? Icons.checkmarkDiamondFill
                : Icons.diamond
        default:
            return checked
                ? Icons.checkmarkCircleFill
                : Icons.circle
        }
    }

    static func markerAttachmentY(
        font: UIFont) -> CGFloat {
        (font.ascender + font.descender) / 2
            - icon / 2
    }
}

/// 图标令牌六档（图标令牌批，用户 2026-12-26
/// 裁定）：字号随动态字体缩放并封顶、槽宽与
/// 间距乘 chromeScale（s），封顶同乘 s——大屏
/// 铬面放大时字形与槽同比例，不溢槽不压题。
/// 组头无图标（SectionHeader 纯文字）。
/// - row：行首图标 17 封顶 28、槽 28、regular、
///   分类色（调用方给色，映射认 IconCategory）。
/// - glyph：弱字形 15 封顶 20、槽宽 28、
///   semibold、panelGlyphMuted（搜索图标等
///   非 chevron 弱字形；卡片行 chevron 认
///   下 chevron 档小圆包裹）。
/// - chevron：卡片行箭头小圆包裹（272 批
///   用户 22:57 裁定）——圆径 24 弱底
///   （T.chevronCircleBg）、箭头 11 封顶 15
///   semibold 次级色（T.textSecondary）、槽
///   28 与 glyph 档同宽同高，行高与标题左缘
///   逐值不变、整行热区不动。字形视觉中心
///   对齐（22:58 补令）：SF chevron 墨迹框
///   中心偏右于符号框中心，箭头恒带光学
///   偏移 opticalOffsetX 向左微调，圆框居
///   中不等于字形居中、放大验收认墨迹框
///   中心与圆心重合。展开态同组件旋转 90°，
///   不再换 chevron.down 字形。
/// - plugin：插件徽章 24 封顶 32、槽 38、bold、
///   分类色。
/// - empty：空态大图标 28 封顶 36、槽 56、
///   textSecondary。
/// - chrome：页头钮 17×s、槽 46×s、bold（铬面
///   不随动态字体，s 单源 DuoChrome）。
enum IconToken {
    case row, glyph, chevron, plugin, pluginDetail, empty, chrome

    var baseSize: CGFloat {
        switch self {
        case .row, .chrome: return 17
        case .glyph: return 15
        case .chevron: return 11
        case .plugin: return 24
        case .empty, .pluginDetail: return 28
        }
    }
    var cap: CGFloat {
        switch self {
        case .row: return 28
        case .glyph: return 20
        case .chevron: return 15
        case .plugin: return 32
        case .empty, .pluginDetail: return 36
        case .chrome: return 46
        }
    }
    var slot: CGFloat {
        switch self {
        case .row, .glyph, .chevron: return 28
        case .plugin: return 38
        case .empty, .pluginDetail: return 56
        case .chrome: return 46
        }
    }
    var weight: UIFont.Weight {
        switch self {
        case .row, .empty: return .regular
        case .glyph, .chevron: return .semibold
        case .plugin, .pluginDetail, .chrome: return .bold
        }
    }
    private var style: UIFont.TextStyle {
        switch self {
        case .row, .chrome: return .body
        case .glyph: return .subheadline
        case .chevron: return .footnote
        case .plugin: return .title2
        case .empty, .pluginDetail: return .title1
        }
    }
    /// 字形点数：动态字体缩放后封顶，封顶乘 s；
    /// chrome 档恒 17×s（铬面口径）。
    func size(scale s: CGFloat) -> CGFloat {
        if self == .chrome { return baseSize * s }
        return min(
            FontFactory.scaledSize(baseSize,
                                   style: style),
            cap * s)
    }
    func slotSize(scale s: CGFloat) -> CGFloat {
        slot * s
    }
    /// chevron 小圆直径（272 批裁定 24，乘 s
    /// 与槽同比例；槽 28 内居中，行几何不变）。
    static let chevronCircleDiameter: CGFloat = 24
    func circleSize(scale s: CGFloat) -> CGFloat {
        Self.chevronCircleDiameter * s
    }
    /// chevron 字形光学偏移（22:58 补令）：墨迹
    /// 视觉中心偏右约 0.4，箭头左移对齐圆心；
    /// 乘 s 同比例，Web --icon-chevron-optical-x
    /// 同值。只移箭头、不移圆底与槽。
    static let chevronOpticalOffsetX: CGFloat = -0.4
    func opticalOffsetX(scale s: CGFloat) -> CGFloat {
        Self.chevronOpticalOffsetX * s
    }
    /// 行内图标与标题间距（标题左缘 = 行横垫 16
    /// + 槽 28 + 间距 12 = 56，乘 s 同步）。
    static func rowSpacing(scale s: CGFloat)
        -> CGFloat { 12 * s }
}

/// 分类色映射单源（设置入口与插件共用）：四类
/// 认语义别名 icon* 明暗双值，未知类回落次级
/// 灰（accent 只表选中/主动作）。插件声明
/// tint 与设置入口类别同走本映射。
enum IconCategory {
    static func color(_ key: String) -> Color {
        switch key {
        case "ops": return T.iconData
        case "diag": return T.iconDiag
        case "create": return T.iconCreate
        case "connector": return T.iconConnect
        default: return T.textSecondary
        }
    }
}

extension View {
    /// 图标令牌呈现单点：字号/字重/槽宽同档
    /// 施加，颜色由调用方给（分类色/弱字形色/
    /// 空态色分工见 IconToken 注）。
    func iconToken(_ token: IconToken,
                   color: Color) -> some View {
        let s = SubpageLayout.tier.chromeScale
        return self
            .font(FontFactory.font(
                size: token.size(scale: s),
                weight: token.weight))
            .foregroundStyle(color)
            .frame(width: token.slotSize(scale: s),
                   height: token.slotSize(scale: s))
    }
}

/// 卡片行 chevron 单源组件（272 批用户
/// 22:57/22:58 裁定）：全仓卡片行与面板行
/// 箭头只经本组件——直径 24 弱底小圆 +
/// 次级色 SF chevron.right，字形按视觉中心
/// 光学偏移居中于圆内，槽 28 与旧 glyph 档
/// 同宽同高（行高/标题左缘/整行 44 热区
/// 不变）。展开态旋转 90° 同组件呈现。文本
/// ›、自绘折线与裸 chevron 字形全退役，
/// 静态锁 CC338 负对照守。非卡片行 chevron
/// （页头返回、查找上下、MD callout 折叠、
/// 斜杠代码字形）不在本组件面内。
struct RowChevron: View {
    var expanded: Bool = false
    /// 无障碍标签（权限动作行请求/去系统设置
    /// 语义）；nil 时纯装饰隐藏，行钮标签承接。
    var accessibilityLabel: String? = nil
    var body: some View {
        let s = SubpageLayout.tier.chromeScale
        let token = IconToken.chevron
        Image(systemName: Icons.chevronRight)
            .font(FontFactory.font(
                size: token.size(scale: s),
                weight: token.weight))
            .foregroundStyle(T.chevronFg)
            .offset(x: token.opticalOffsetX(scale: s))
            .frame(width: token.circleSize(scale: s),
                   height: token.circleSize(scale: s))
            .background {
                Circle().fill(T.chevronCircleBg)
            }
            .frame(width: token.slotSize(scale: s),
                   height: token.slotSize(scale: s))
            .rotationEffect(
                .degrees(expanded ? 90 : 0))
            .animation(.easeOut(duration: 0.15),
                       value: expanded)
            .accessibilityLabel(
                accessibilityLabel ?? "")
            .accessibilityHidden(
                accessibilityLabel == nil)
    }
}

/// 导出格式字形（2026-12-27 用户裁定：图标
/// 按导出格式重新设计、去框收敛、四行统一）。
/// 整组自绘同一设计语言：24 坐标系、描边 2、
/// 圆头圆角，与 Web icons.rs export-* 同路径
/// 同色（双端单源口径：改形双端同改，锁
/// [340] 对账）。字形盒 22 居中于 IconToken
/// 行档槽 28、间距认 rowSpacing 12，与其他
/// 页面行档统一收敛（用户同日裁定）。
/// - markdown：M + 向下箭头（Markdown 标志
///   语汇）。
/// - html：</> 代码尖括号。
/// - pdf：折角页 + 版式线条。
/// - card：横卡 + 标题/正文线（内容卡）。
/// - zip / merge：多选打包同族（归档盒 /
///   叠页），与四格式同笔画同槽。
enum ExportGlyph {
    case markdown, html, pdf, card, zip, merge

    /// 分类色逐行区分（认 IconCategory 同源
    /// cat* 令牌，深浅双值）。
    var color: Color {
        switch self {
        case .markdown: return T.iconDiag
        case .zip: return T.iconData
        case .html: return T.iconConnect
        case .pdf: return T.iconCreate
        case .card: return T.iconSafe
        case .merge: return T.iconSafe
        }
    }

    /// 24 坐标系折线段（与 Web 同路径数据）。
    var segments: [[CGPoint]] {
        switch self {
        case .markdown:
            return [
                [(3.5, 18), (3.5, 6), (8, 11),
                 (12.5, 6), (12.5, 18)],
                [(17.5, 6), (17.5, 15)],
                [(14, 12), (17.5, 15.5), (21, 12)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        case .html:
            return [
                [(8.5, 7), (4, 12), (8.5, 17)],
                [(15.5, 7), (20, 12), (15.5, 17)],
                [(13.5, 5.5), (10.5, 18.5)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        case .pdf:
            return [
                [(7, 3.5), (13, 3.5), (18, 8.5),
                 (18, 20.5), (7, 20.5), (7, 3.5)],
                [(13, 3.5), (13, 8.5), (18, 8.5)],
                [(9.5, 13), (14.5, 13)],
                [(9.5, 16.5), (14.5, 16.5)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        case .card:
            return [
                [(7.5, 9.5), (13.5, 9.5)],
                [(7.5, 13), (16.5, 13)],
                [(7.5, 16.5), (12.5, 16.5)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        case .zip:
            return [
                [(4, 9), (4, 20), (20, 20), (20, 9)],
                [(3, 4), (21, 4), (21, 9), (3, 9),
                 (3, 4)],
                [(10, 13), (14, 13)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        case .merge:
            return [
                [(9, 4), (19, 4), (19, 16)],
                [(5, 8), (5, 20), (16, 20)],
                [(8.5, 13), (13.5, 13)],
                [(8.5, 16.5), (13.5, 16.5)],
            ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
        }
    }
}

/// 导出格式图标单点：字形盒 22、无框无底，
/// 调用方给行档槽 28 帧居中。
struct ExportFormatIcon: View {
    let glyph: ExportGlyph
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 24
            var path = Path()
            if glyph == .card {
                path.addRoundedRect(
                    in: CGRect(x: 4 * k, y: 5 * k,
                               width: 16 * k,
                               height: 14 * k),
                    cornerSize: CGSize(
                        width: 1.5 * k,
                        height: 1.5 * k))
            }
            for seg in glyph.segments {
                guard let first = seg.first
                else { continue }
                path.move(to: CGPoint(
                    x: first.x * k, y: first.y * k))
                for pt in seg.dropFirst() {
                    path.addLine(to: CGPoint(
                        x: pt.x * k, y: pt.y * k))
                }
            }
            ctx.stroke(
                path,
                with: .color(glyph.color),
                style: StrokeStyle(
                    lineWidth: 2 * k,
                    lineCap: .round,
                    lineJoin: .round))
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// 权限与扩展正式符号整组（扩展融合批，
/// 用户 2026-12-27 裁定）：盾/眼/铅笔/扳手/
/// 点按光标/扩展枢纽同一设计语言——24 坐
/// 标系、描边 2、圆头圆角、无框、分类色。
/// 与导出字形同槽（字形盒 22 居中于行档
/// 槽 28）。盾形全部消费面（设置权限行/
/// 搜索/扩展权限组头）只经本单源，SF
/// shield 退役；四层能力面（配对勾选/2×2
/// 格/调整编辑）同经本单源，不再散用
/// eye/pencil/wrench/cursorarrow 系统符号。
/// 枢纽（同日重设计）：扩展入口旧拼图与
/// 插件行/插件默认徽章同形撞车，改中心核
/// 向外三臂连节点——宿主为核、能力向外
/// 扩展；拼图只归插件面，与天气云/后台
/// 扳手/应用权限盾全区分。Web icons.rs
/// hub 同几何（锁 §162）。
enum PermGlyph {
    case shield, eye, pencil, wrench, cursor, hub

    var color: Color {
        switch self {
        case .hub: return T.iconConnect
        case .shield: return T.iconSafe
        case .eye: return T.accentFg
        case .pencil: return T.iconCreate
        case .wrench: return T.iconDiag
        case .cursor: return T.iconConnect
        }
    }

    /// 光学等大校准（2027-01-01）：四字形
    /// 同盒但墨迹包围盒不一（24 坐标含描
    /// 边：眼 20×15 横宽扁、笔/扳手
    /// 16.5×16.5、箭头 14×18.8 窄高），
    /// 同 18 盒下眼高仅 11.2pt、箭头
    /// 14.1pt，看着大小不一。逐字形缩放
    /// 认本令牌单源（Web CAP_OPTICAL 同
    /// 值），校准后墨迹高统一约 13pt。
    var opticalScale: (x: CGFloat, y: CGFloat) {
        switch self {
        case .eye: return (0.95, 1.15)
        case .pencil, .wrench: return (1.08, 1.08)
        case .cursor: return (1.0, 0.95)
        case .shield, .hub: return (1.0, 1.0)
        }
    }

    var segments: [[CGPoint]] {
        switch self {
        case .shield:
            return [
                [(12, 3), (19, 5.5), (19, 11),
                 (17.5, 16), (12, 20.5), (6.5, 16),
                 (5, 11), (5, 5.5), (12, 3)],
                [(9, 11.5), (11.2, 13.7),
                 (15.5, 9.3)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        case .eye:
            return [
                [(3, 12), (6, 7.5), (12, 5.5),
                 (18, 7.5), (21, 12)],
                [(21, 12), (18, 16.5), (12, 18.5),
                 (6, 16.5), (3, 12)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        case .pencil:
            return [
                [(5, 19), (6.2, 14.8), (16.5, 4.5),
                 (19.5, 7.5), (9.2, 17.8), (5, 19)],
                [(14.8, 6.2), (17.8, 9.2)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        case .wrench:
            return [
                [(18.5, 4.8), (19.7, 6.2),
                 (20.4, 7.9), (20.5, 9.7),
                 (19.9, 11.4), (18.9, 12.9),
                 (17.4, 13.9), (15.7, 14.5),
                 (13.9, 14.4), (12.2, 13.7),
                 (10.8, 12.5), (6, 19)],
                [(17.5, 4.8), (14.8, 8.2),
                 (18, 10.5)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        case .cursor:
            return [
                [(6, 3.5), (18, 11), (12.8, 12.3),
                 (15.5, 19), (12.5, 20.3),
                 (9.8, 13.8), (6, 17), (6, 3.5)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        case .hub:
            // 三臂：核缘 (12,12) r3.9 至节点
            // (5,5.6)/(19,5.6)/(12,19.8) r2.7
            // 缘，圆由呈现面同账绘制。
            return [
                [(9.1, 9.4), (7.0, 7.4)],
                [(14.9, 9.4), (17.0, 7.4)],
                [(12, 15.9), (12, 17.1)],
            ].map { $0.map {
                CGPoint(x: $0.0, y: $0.1) } }
        }
    }
}

/// 权限符号单点：字形盒 22、无框无底，
/// 调用方给行档槽 28 帧居中。
struct PermGlyphIcon: View {
    let glyph: PermGlyph
    var colorOverride: Color? = nil
    var size: CGFloat = 22
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 24
            // 光学校准绕盒心缩放，描边宽不变。
            let os = glyph.opticalScale
            func map(_ x: CGFloat,
                      _ y: CGFloat) -> CGPoint {
                CGPoint(
                    x: (12 + (x - 12) * os.x) * k,
                    y: (12 + (y - 12) * os.y) * k)
            }
            var path = Path()
            if glyph == .eye {
                let tl = map(9, 9)
                let br = map(15, 15)
                path.addEllipse(in: CGRect(
                    x: tl.x, y: tl.y,
                    width: br.x - tl.x,
                    height: br.y - tl.y))
            }
            if glyph == .hub {
                // 核环描边、节点与核点实心：
                // 小尺寸下节点不糊成细环。
                path.addEllipse(in: CGRect(
                    x: 8.1 * k, y: 8.1 * k,
                    width: 7.8 * k, height: 7.8 * k))
                var dots = Path()
                let dotSpec: [(CGFloat, CGFloat, CGFloat)] = [
                    (5.0, 5.6, 2.7), (19.0, 5.6, 2.7),
                    (12.0, 19.8, 2.7), (12.0, 12.0, 1.3),
                ]
                for (cx, cy, r) in dotSpec {
                    dots.addEllipse(in: CGRect(
                        x: (cx - r) * k,
                        y: (cy - r) * k,
                        width: 2 * r * k,
                        height: 2 * r * k))
                }
                ctx.fill(dots, with: .color(colorOverride ?? glyph.color))
            }
            for seg in glyph.segments {
                guard let first = seg.first
                else { continue }
                path.move(to: map(first.x, first.y))
                for pt in seg.dropFirst() {
                    path.addLine(to: map(pt.x, pt.y))
                }
            }
            ctx.stroke(
                path,
                with: .color(colorOverride
                    ?? glyph.color),
                style: StrokeStyle(
                    lineWidth: 2 * k,
                    lineCap: .round,
                    lineJoin: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// 除外小标种类（2026-12-28 权限卡效果图
/// 敲定）：锁定笔记除外认锁+斜杠、确认面
/// 除外认盾+斜杠、维护无除外不加标；描述
/// 文字只在调整 sheet 详细说明保留。
enum PermExclusionKind {
    case lock, shield, none
}

/// 授权徽章（2026-12-30 用户选 B 实心
/// 小徽章）：已授 18pt 实心绿圆+白勾
/// （T.success/T.onAccent），与格内图标/
/// 标题统一 18 同水平线（2027-01-01）；
/// 未授灰空心圆灰勾。
/// Web capCheck 同几何同色。
struct PermGrantCheck: View {
    let granted: Bool
    var body: some View {
        ZStack {
            Circle()
                .fill(granted
                    ? T.success : Color.clear)
            if !granted {
                Circle()
                    .strokeBorder(
                        T.textSecondary.opacity(0.85),
                        lineWidth: 1.5)
            }
            Canvas { ctx, size in
                let k = size.width / 24
                var path = Path()
                path.move(to: CGPoint(
                    x: 7 * k, y: 12.5 * k))
                path.addLine(to: CGPoint(
                    x: 10.5 * k, y: 16 * k))
                path.addLine(to: CGPoint(
                    x: 17 * k, y: 8.5 * k))
                ctx.stroke(
                    path,
                    with: .color(granted
                        ? T.onAccent
                        : T.textSecondary),
                    style: StrokeStyle(
                        lineWidth: 2.6 * k,
                        lineCap: .round,
                        lineJoin: .round))
            }
            .frame(width: 18, height: 18)
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }
}

/// 除外小标：系统玻璃圆面+锁/盾+斜杠
/// （2026-12-28 用户定版替自绘实心圆），
/// 未授随整卡压灰；图标色 glassLabel/
/// textSecondary 双色对比 8.4/5.7 浅、
/// 8.3/4.4 深，均过图形 3:1。Web 同构。
struct PermExclusionBadge: View {
    let kind: PermExclusionKind
    let granted: Bool
    var body: some View {
        let tint = granted
            ? T.glassLabel : T.textSecondary
        return ZStack {
            if kind == .shield {
                PermGlyphIcon(
                    glyph: .shield,
                    colorOverride: tint, size: 15)
            } else {
                Canvas { ctx, size in
                    let k = size.width / 24
                    var path = Path()
                    path.addRoundedRect(
                        in: CGRect(
                            x: 6 * k, y: 11 * k,
                            width: 12 * k,
                            height: 9 * k),
                        cornerSize: CGSize(
                            width: 2 * k,
                            height: 2 * k))
                    path.move(to: CGPoint(
                        x: 9 * k, y: 11 * k))
                    path.addLine(to: CGPoint(
                        x: 9 * k, y: 8 * k))
                    path.addCurve(
                        to: CGPoint(
                            x: 15 * k, y: 8 * k),
                        control1: CGPoint(
                            x: 9 * k, y: 5 * k),
                        control2: CGPoint(
                            x: 15 * k, y: 5 * k))
                    path.addLine(to: CGPoint(
                        x: 15 * k, y: 11 * k))
                    ctx.stroke(
                        path, with: .color(tint),
                        style: StrokeStyle(
                            lineWidth: 2 * k,
                            lineCap: .round,
                            lineJoin: .round))
                }
                .frame(width: 15, height: 15)
            }
            Canvas { ctx, size in
                var path = Path()
                path.move(to: CGPoint(
                    x: size.width * 0.18,
                    y: size.height * 0.82))
                path.addLine(to: CGPoint(
                    x: size.width * 0.82,
                    y: size.height * 0.18))
                ctx.stroke(
                    path, with: .color(tint),
                    style: StrokeStyle(
                        lineWidth: 1.6,
                        lineCap: .round))
            }
            .frame(width: 22, height: 22)
        }
        .frame(width: 22, height: 22)
        .glassCircleBadge()
        .accessibilityHidden(true)
    }
}

/// 锤子火花图标（2026-12-31 用户裁定
/// 用 Phosphor hammer regular + 火花
/// 保留）：Phosphor Icons 256 坐标系
/// 路径等比缩放至 24、字形盒 22，
/// 爪尖左上三短芒火花（用户定 B），
/// 锤体与火花同认调用方色单色
/// （currentColor 口径）。MIT 声明见
/// 仓根 THIRD_PARTY_NOTICES.md。
/// 粗体文本开时描边加粗同义跟随。
struct HammerSparkIcon: View {
    var color: Color = T.textMain
    var size: CGFloat = 22
    @ObservedObject private var fontHub =
        FontHub.shared
    private var bold: Bool {
        fontHub.legibility == .bold
    }
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 24
            func pt(_ x: CGFloat,
                    _ y: CGFloat) -> CGPoint {
                CGPoint(x: (x * 0.90 + 2.2) * k,
                        y: (y * 0.90 + 2.2) * k)
            }
            // Phosphor hammer regular 路径
            // （弧段采样折线，偶奇填充）。
            let subs: [[(CGFloat, CGFloat)]] = [
                [(23.56, 10.50), (17.24, 4.13), (14.32, 2.18), (10.87, 1.50),
                 (7.43, 2.18), (4.51, 4.13), (4.50, 4.14), (3.21, 5.47),
                 (3.06, 5.72), (3.01, 6.01), (3.07, 6.29), (3.24, 6.52),
                 (3.48, 6.68), (3.76, 6.74), (4.05, 6.68), (4.29, 6.52),
                 (5.58, 5.19), (5.98, 4.82), (6.40, 4.47), (6.86, 4.16),
                 (7.33, 3.89), (11.69, 8.25), (2.69, 17.25), (2.36, 17.74),
                 (2.25, 18.31), (2.36, 18.88), (2.69, 19.37), (4.63, 21.31),
                 (5.12, 21.64), (5.69, 21.75), (6.26, 21.64), (6.75, 21.31),
                 (15.75, 12.31), (17.09, 13.66), (17.09, 13.66), (18.75, 15.31),
                 (19.24, 15.63), (19.81, 15.75), (20.38, 15.63), (20.87, 15.31),
                 (23.56, 12.62), (23.89, 12.13), (24.00, 11.56), (23.89, 10.99),
                 (23.56, 10.50)],
                [(5.69, 20.25), (3.75, 18.31), (10.12, 11.94), (12.06, 13.88)],
                [(15.22, 10.72), (13.12, 12.81), (11.19, 10.88), (13.28, 8.78),
                 (13.44, 8.54), (13.50, 8.25), (13.44, 7.96), (13.28, 7.72),
                 (8.84, 3.28), (10.80, 3.00), (12.77, 3.24), (14.60, 3.99),
                 (16.18, 5.19), (20.32, 9.37), (17.62, 12.06), (16.28, 10.72),
                 (16.04, 10.55), (15.75, 10.50), (15.46, 10.55), (15.22, 10.72)],
                [(19.81, 14.25), (18.69, 13.12), (21.38, 10.43), (22.50, 11.55)]
            ]
            var hammer = Path()
            for sub in subs {
                guard let first = sub.first
                else { continue }
                hammer.move(to: pt(first.0, first.1))
                for p in sub.dropFirst() {
                    hammer.addLine(to: pt(p.0, p.1))
                }
                hammer.closeSubpath()
            }
            ctx.fill(
                hammer, with: .color(color),
                style: FillStyle(eoFill: true))
            if bold {
                ctx.stroke(
                    hammer, with: .color(color),
                    style: StrokeStyle(
                        lineWidth: 0.6 * k,
                        lineJoin: .round))
            }
            // 火花：爪尖左上三短芒，同色。
            var sparks = Path()
            for (x1, y1, x2, y2) in [
                (1.9, 3.8, 0.4, 3.0),
                (2.9, 2.5, 1.8, 1.0),
                (4.7, 1.9, 5.0, 0.8),
            ] {
                sparks.move(to: CGPoint(
                    x: x1 * k, y: y1 * k))
                sparks.addLine(to: CGPoint(
                    x: x2 * k, y: y2 * k))
            }
            ctx.stroke(
                sparks, with: .color(color),
                style: StrokeStyle(
                    lineWidth: (bold ? 2.0 : 1.5) * k,
                    lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
