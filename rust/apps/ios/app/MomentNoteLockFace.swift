// 锁定卡面构件（SZ216 拆分自 MomentNoteLock，纯搬移）。
import Foundation
import SwiftUI
import UIKit

struct NoteLockCoverFace: View {
    var body: some View {
        ZStack {
            // 方案 A（2026-12-27 敲定）：accent
            // 8% 浅染 + 45° 斜纹（纹距 28、线
            // 宽 5、accent 6%），密度接近照片面
            // 不再像加载失败；斜纹纯装饰零泄漏，
            // 色走主题令牌派生、深色自动跟随。
            T.accent.opacity(0.08)
            Canvas { ctx, size in
                var path = Path()
                var x = -size.height
                while x < size.width {
                    path.move(to: CGPoint(
                        x: x, y: size.height))
                    path.addLine(to: CGPoint(
                        x: x + size.height, y: 0))
                    x += 28
                }
                ctx.stroke(path,
                    with: .color(
                        T.accent.opacity(0.06)),
                    lineWidth: 5)
            }
            // 44pt 玻璃小圆（chevron 小圆同族）
            // 内嵌 18pt 锁。
            Image(systemName: Icons.lockFill)
                .font(FontFactory.font(
                    size: 18, weight: .regular))
                .foregroundStyle(T.glassSubtitle)
                .frame(width: 44, height: 44)
                .glassControl(radius: Radius.pill)
        }
        .accessibilityHidden(true)
    }
}

/// 标题前内联锁标（方案 A 单锁语言）：13pt、
/// 占布局格标题自动让位，与 Web lock-badge
/// 同位同值；遮蔽态实锁、会话已解锁开锁形弱
/// 色常显（双端统一按 locked 显、形态分态）。
struct NoteLockBadge: View {
    let masked: Bool
    var body: some View {
        Image(systemName: masked
              ? Icons.lockFill : Icons.lockOpen)
            .font(FontFactory.font(
                size: 13, weight: .bold))
            .foregroundStyle(masked
                ? T.glassSubtitle
                : T.glassSubtitle.opacity(0.55))
            .frame(width: 13)
            .accessibilityHidden(true)
    }
}

/// 遮蔽骨架条（方案 A）：摘要区占位与普通卡
/// 同区同高——方卡 3 条（高 10、圆角 5、宽
/// 92/78/54%、行距 14），行卡 1 条宽 46%。
/// 纯装饰不含正文信息。
struct NoteLockSkeleton: View {
    let bars: [CGFloat]
    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(bars.enumerated()),
                        id: \.offset) { _, frac in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(T.fillSubtle)
                        .frame(
                            width: geo.size.width * frac,
                            height: 10)
                }
            }
        }
        .frame(height: CGFloat(bars.count) * 10
            + CGFloat(max(0, bars.count - 1)) * 14)
        // 卡面翻转 crossfade 分支（过渡批二）。
        .transition(.opacity)
        .accessibilityHidden(true)
    }
}
