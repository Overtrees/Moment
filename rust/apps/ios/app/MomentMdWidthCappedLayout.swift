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

// ── MD 预览辅助面（wiki 点按通道 + 预览图，
// 2026-12-10 SZ216 体量锁自 MomentMdViews.swift
// 纯搬移迁入）──

/// MD 预览内 wiki 点按通道（EditorView 注入、MdSegsView
/// 消费；环境值穿透 MdBlockView 递归层）。
private struct WikiTapKey: EnvironmentKey {
    static let defaultValue: ((String) -> Void)? = nil
}

extension EnvironmentValues {
    var wikiTap: ((String) -> Void)? {
        get { self[WikiTapKey.self] }
        set { self[WikiTapKey.self] = newValue }
    }
}

/// MD 预览专用图（Web .markdown-render img 口径）：
/// max-width 100%、height auto（自然比例、不放
/// 大）、radius 10、margin 由组间 spacing 兑现。与
/// 编辑块 ItemImageView 分开——后者是填充裁切口
/// 径（封面共用），预览借用会裁切变形（二轮 E8）。
struct MdImageView: View {
    var urlString: String
    var library: Library
    @StateObject private var loader = ImageLoader()

    var body: some View {
        Group {
            if let img = loader.image {
                // 动图承载（AUD-D-01）：fit + 自然
                // 宽上限由 AnimImageView 复刻，GIF
                // 逐帧由 UIImageView 驱动。
                AnimImageView(image: img,
                              mode: .scaleAspectFit)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.mdImage))
            } else {
                RoundedRectangle(cornerRadius: Radius.mdImage)
                    .fill(T.fillSubtle)
                    .frame(height: 120)
                    .overlay {
                        Image(systemName: loader.failed
                            ? Icons.photoBadgeExclamationmark
                            : Icons.photo)
                            .foregroundStyle(T.textSecondary)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            loader.load(fileId: nil, urlString: urlString,
                        library: library,
                        maxPixel: MediaDecode.blockMaxPixel)
        }
    }
}

