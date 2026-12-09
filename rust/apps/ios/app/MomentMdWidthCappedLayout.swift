// ── MD 预览宽收布局（自 MomentMdBlockViews-
// .swift 按作用拆出，SZ216 体量锁；纯搬移
// 零行为变更）──

import SwiftUI

/// 宽收至内容布局（任务24 代码块预览面收宽，
/// 任务21 评估矩阵：有面块随文本自适配封顶）：
/// 子视图以不限宽量理想尺寸，容器宽 = min(理
/// 想宽, 提议宽)——短内容面宽 = 内容 + 内距，
/// 超宽封顶容器、子视图（横滚承载）在封顶宽
/// 内滚动，与 Web pre { width: fit-content;
/// max-width: 100%; overflow-x: auto } 同构。
/// Layout 同步派生、无量测回写通道（与 Height-
/// CappedLayout 同为本仓 Layout 先例）。
struct WidthCappedLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        guard let v = subviews.first
        else { return .zero }
        let ideal = v.sizeThatFits(.unspecified)
        let w = min(ideal.width,
                    proposal.width ?? ideal.width)
        let h = v.sizeThatFits(
            ProposedViewSize(width: w, height: nil)
        ).height
        return CGSize(width: w, height: h)
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        guard let v = subviews.first else { return }
        v.place(at: CGPoint(x: bounds.minX,
                            y: bounds.minY),
                proposal: ProposedViewSize(
                    width: bounds.width,
                    height: bounds.height))
    }
}

