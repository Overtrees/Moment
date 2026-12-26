import Foundation
import SwiftUI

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
// 呈现参数留在各消费点不动。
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
    static let photo = "photo"
    static let photoBadgePlus = "photo.badge.plus"
    static let photoBadgeExclamationmark = "photo.badge.exclamationmark"
    static let photoOnRectangleAngled = "photo.on.rectangle.angled"
    static let lockFill = "lock.fill"
    static let magnifyingglass = "magnifyingglass"
    static let xmarkCircleFill = "xmark.circle.fill"
    static let xmarkOctagonFill = "xmark.octagon.fill"
    static let trash = "trash"
    static let pencil = "pencil"
    static let pin = "pin"
    static let pinSlash = "pin.slash"
    static let exclamationmarkTriangle = "exclamationmark.triangle"
    static let exclamationmarkTriangleFill = "exclamationmark.triangle.fill"
    static let exclamationmarkCircle = "exclamationmark.circle"
    static let exclamationmarkCircleFill = "exclamationmark.circle.fill"
    static let exclamationmarkOctagonFill = "exclamationmark.octagon.fill"
    static let exclamationmarkBubble = "exclamationmark.bubble"
    static let infoCircleFill = "info.circle.fill"
    static let lightbulbFill = "lightbulb.fill"
    static let noteText = "note.text"
    static let number = "number"
    static let link = "link"
    static let musicNote = "music.note"
    static let playRectangle = "play.rectangle"
    static let playCircleFill = "play.circle.fill"
    static let videoBadgeExclamationmark = "video.badge.exclamationmark"
    static let paperclip = "paperclip"
    static let squareAndArrowUp = "square.and.arrow.up"
    static let squareAndArrowDown = "square.and.arrow.down"
    static let chevronRight = "chevron.right"
    static let puzzlePiece = "puzzlepiece.extension.fill"
    static let chevronLeft = "chevron.left"
    static let chevronRight = "chevron.right"
    static let chevronDown = "chevron.down"
    static let chevronLeftForwardslashChevronRight = "chevron.left.forwardslash.chevron.right"
    static let ellipsis = "ellipsis"
    static let ellipsisCircle = "ellipsis.circle"
    static let checkmark = "checkmark"
    static let checkmarkCircle = "checkmark.circle"
    static let checkmarkCircleFill = "checkmark.circle.fill"
    static let rectangleSplit2x1 = "rectangle.split.2x1"
    static let xmark = "xmark"
    static let circle = "circle"
    static let square = "square"
    static let textformatSize = "textformat.size"
    static let textAlignleft = "text.alignleft"
    static let textCursor = "text.cursor"
    static let quoteOpening = "quote.opening"
    static let checklist = "checklist"
    static let minus = "minus"
    static let bold = "bold"
    static let italic = "italic"
    static let highlighter = "highlighter"
    static let sum = "sum"
    static let tablecells = "tablecells"
    static let listBullet = "list.bullet"
    static let listNumber = "list.number"
    static let function = "function"
    static let strikethrough = "strikethrough"
    static let docRichtext = "doc.richtext"
    static let docTextMagnifyingglass = "doc.text.magnifyingglass"
    static let scissors = "scissors"
    static let docOnDoc = "doc.on.doc"
    static let docOnClipboard = "doc.on.clipboard"
    static let arrowUturnBackward = "arrow.uturn.backward"
    static let arrowUturnForward = "arrow.uturn.forward"
    static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"
    static let arrowCounterclockwiseCircle = "arrow.counterclockwise.circle"
    static let paintpalette = "paintpalette"
    static let bellBadge = "bell.badge"
    static let location = "location"
    static let camera = "camera"
    static let mic = "mic"
    static let waveform = "waveform"
    static let faceid = "faceid"
    static let network = "network"
    static let calendar = "calendar"
    static let timer = "timer"
    static let paperplane = "paperplane"
    static let eye = "eye"
    static let eyeSlash = "eye.slash"
    // 配对能力行无框特性图标（方案 A）。
    static let wrenchAndScrewdriver =
        "wrench.and.screwdriver"
    static let cursorarrowClick2 =
        "cursorarrow.click.2"
    static let archivebox = "archivebox"
    static let handDraw = "hand.draw"
    static let handTap = "hand.tap"
    static let personCropCircle = "person.crop.circle"
    /// 插件未声明 icon 时的回落徽章（声明面
    /// 符号名是 manifest 数据、非代码字面）。
    static let pluginDefault = "puzzlepiece.extension.fill"
}

/// 斜杠菜单入口字形（2026-12-12 用户裁定）：
/// 键盘上方胶囊是 / 菜单另一入口，旧 textformat
/// .size（Aa 大小）只传字号。字形 = 左斜杠 +
/// 右三条菜单项横条（长短错落如块菜单行），传
/// 达「/ 插入块菜单」；描边圆头与 SF 线性图标
/// 同风格，frame 等比缩放（PermGuideGlyph 同
/// 规范）。初版斜杠+双块形似百分号，已弃。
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
}

/// 引导字形（SVG path 等值：viewBox 24 的
/// 「M 9.5 5.5 L 16 12 L 9.5 18.5」相对坐标
/// 化）：权限页动作行统一标示（请求 / 去系统
/// 设置共用一枚）。纯 Path 折线、不用文字与
/// SF 字形（编辑页完成胶囊 CheckmarkGlyph 同
/// 规范）；描边由使用点以 StrokeStyle 给（圆
/// 头圆角），坐标按设计框取相对值、frame 缩
/// 放即等比。
struct PermGuideGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + w * 0.40,
                           y: rect.minY + h * 0.23))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.67,
                              y: rect.minY + h * 0.50))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.40,
                              y: rect.minY + h * 0.77))
        return p
    }
}
