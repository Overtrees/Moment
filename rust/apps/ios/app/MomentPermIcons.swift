import Foundation
import SwiftUI
import UIKit

// 权限与扩展正式符号族（SZ216 体量拆分，
// 2027-01-01：MomentIcons 1005 行破 1000
// 上限，PermGlyph/PermGlyphIcon/
// PermExclusionKind/PermGrantCheck/
// PermExclusionBadge 按功能独立成文件，
// 形态与消费面逐字不变）。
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
    case shield, eye, pencil, wrench, cursor, hub, bell

    var color: Color {
        switch self {
        case .hub: return T.iconConnect
        case .shield: return T.iconSafe
        case .eye: return T.accentFg
        case .pencil: return T.iconCreate
        case .wrench: return T.iconDiag
        case .cursor: return T.iconConnect
        case .bell: return T.dangerFg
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
        case .shield, .hub, .bell: return (1.0, 1.0)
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
        case .bell:
            return [
                [(12, 4), (16, 7), (17, 12),
                 (18.5, 16), (5.5, 16), (7, 12),
                 (8, 7), (12, 4)],
                [(10, 19), (14, 19)],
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
