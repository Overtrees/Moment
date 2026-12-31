// ── 卡片骨架插件样式 iOS 解释器与共用组件
// （cardLayout v1/v2，docs/CARD-LAYOUT.md）：
// manifest 纯数据声明、宿主认令牌渲染；未知
// 令牌逐字段降级默认骨架、未知 version 整表
// 默认，永不拒包不白屏。无声明 = 现行默认逐
// 像素不变。令牌归一与几何认
// MomentCardStyleCore 单点（正文解释器与
// 预览声明同认），本文件持正文/预览共用
// 胶囊/圆徽章/文区组件，两面不再各绘一份。
import Foundation
import SwiftUI

enum CardLayoutSchema {
    static let maxVariants = 16

    /// 原始声明规范 JSON 哈希（cardL 签名段，认
    /// configLayout 同式规范化；缺席回 nil）。
    /// 签名绑定全量原文含 v2/未知字段，不认
    /// 归一结果。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull) else { return nil }
        guard let canonical =
            BridgePluginConfigLayoutSchema
                .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(Data(canonical.utf8))
    }

    /// 解析单插件声明为变体表（坏形/未知
    /// version 回空表=默认骨架）。表级策略
    /// 渲染宽容：超限截断、非对象条目丢弃
    /// （入列严格认 CardStyleDeclaration.parse，
    /// 两面策略分工、令牌归一同点）。
    static func variants(
        raw: Any?
    ) -> [CardStyleVariant] {
        guard let dict = raw as? [String: Any],
              let version = CardStyleDeclaration
                  .declarationVersion(raw: raw),
              let list = dict["variants"] as? [Any]
        else { return [] }
        return list.prefix(maxVariants)
            .compactMap { $0 as? [String: Any] }
            .map {
                CardStyleDeclaration.normalize(
                    $0, version: version)
            }
    }

    /// 令牌解析单点：首个 apply 命中的变体生效
    /// （cardTypes 空=全卡型、hosts 空=全域名，
    /// host 认小写后缀族）；无命中回默认骨架。
    static func resolve(
        raw: Any?, cardType: String, host: String
    ) -> CardStyleVariant {
        variants(raw: raw).first {
            $0.matches(cardType: cardType, host: host)
        } ?? .fallback
    }

    /// 实际生效声明单点：只认选择键所指件
    /// （CardStyleStore.effectiveInstalled，与
    /// 详情提示同派生）；仅安装多件未选恒默认
    /// 骨架，所选件不命中本卡亦回默认、不落到
    /// 其他已装件。
    @MainActor
    static func active(
        cardType: String, host: String
    ) -> CardStyleVariant {
        guard let item = CardStyleStore.shared
            .effectiveInstalled(
                installed: BridgePluginStore
                    .shared.installed),
              let raw = item.package.manifest
                .cardLayoutRaw
        else { return .fallback }
        return resolve(raw: raw,
                       cardType: cardType,
                       host: host)
    }
}

/// 来源胶囊共用组件（正文封面/尾胶囊与预览
/// 同认）：形态认几何有效档（小封面封顶
/// textOnly），宽度随来源文本自适应不撑满，
/// 前景恒白、底衬深玻璃 0.55+白描边+投影
/// （对比度下限，形态只改构成不改色），文本
/// 单行截断、宽上限认封面实测宽（尾胶囊认
/// 文区宽）。内距定高认几何（compact 22/
/// 其余 24），图标定宽 14、间距 4 三面同值。
struct CardSourceBadgeView: View {
    let geometry: CardLayoutGeometry
    /// 封面实测尺寸（尾胶囊回 nil 无封顶）。
    let coverSize: CGSize?
    let text: String
    let icon: String
    let textSize: CGFloat
    let iconSize: CGFloat

    private var style: String {
        geometry.badgeStyle(
            coverWidth: coverSize?.width)
    }

    var body: some View {
        HStack(spacing: 4) {
            if geometry.badgeShowsIcon(
                coverWidth: coverSize?.width) {
                Image(systemName: icon)
                    .font(FontFactory.font(
                        size: iconSize,
                        weight: .semibold))
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
            if geometry.badgeShowsIcon(
                coverWidth: coverSize?.width) {
                Circle()
                    .fill(.white.opacity(0.6))
                    .frame(width: 3, height: 3)
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(FontFactory.font(
                    size: textSize,
                    weight: .semibold))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(height: 14)
        }
        .foregroundStyle(.white)
        .padding(.horizontal,
                 geometry.badgePadH(style: style))
        .padding(.vertical,
                 style == "compact" ? 4 : 5)
        .background(.black.opacity(0.55),
                    in: Capsule())
        .overlay(Capsule().strokeBorder(
            .white.opacity(0.18), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.18),
                radius: 5, y: 2)
        .frame(maxWidth: coverSize.map {
            geometry.badgeMaxWidth(
                coverWidth: $0.width,
                coverHeight: $0.height)
        } ?? .infinity, alignment: .leading)
    }
}

/// 封面叠层共用组件：圆徽章与来源胶囊认
/// 几何落位/避让同绘（正文与预览同认，不再
/// 各持一份坐标）。圆徽章认系统玻璃圆面
/// glassCircleBadge、图标 T.textMain 随深浅
/// 翻转（对比认徽章不认照片亮部），装饰性
/// 无障碍隐藏；叠层不自成命中目标，整卡
/// 点按穿透（命中区不变量）。
struct CardCoverOverlayView: View {
    let geometry: CardLayoutGeometry
    let sourceText: String
    let sourceIcon: String
    let discIcon: String
    let badgeTextSize: CGFloat
    let badgeIconSize: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                if geometry.discVisible(
                    coverWidth: w, coverHeight: h,
                    hasCover: true) {
                    let d = geometry.discDiameter(
                        coverWidth: w, coverHeight: h)
                    Image(systemName: discIcon)
                        .font(FontFactory.font(
                            size: d / 2,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .frame(width: d, height: d)
                        .glassCircleBadge()
                        .shadow(color: .black
                                    .opacity(0.18),
                                radius: 5, y: 3)
                        .accessibilityHidden(true)
                        .padding(geometry.discInset)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity,
                            alignment: geometry
                                .discBottom
                                ? .bottomLeading
                                : .topLeading)
                }
                if geometry.sourcePlacement(
                    hasCover: true) == .coverCapsule {
                    CardSourceBadgeView(
                        geometry: geometry,
                        coverSize: geo.size,
                        text: sourceText,
                        icon: sourceIcon,
                        textSize: badgeTextSize,
                        iconSize: badgeIconSize)
                        .padding(.leading, geometry
                            .badgeLeadingInset(
                                coverWidth: w,
                                coverHeight: h))
                        .padding(.vertical, geometry
                            .badgeVerticalInset(
                                coverWidth: w,
                                coverHeight: h))
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity,
                            alignment: geometry
                                .badgeBottom
                                ? .bottomLeading
                                : .topLeading)
                }
            }
            .frame(width: w, height: h)
        }
        .allowsHitTesting(false)
    }
}

/// 卡文区共用组件（标题/副题/来源尾行或尾
/// 胶囊）：行数/副题位/元素间距/来源落位全
/// 认几何，字号由面别供缩放值（正文
/// ScaledMetric/预览 scaledSize 同档），色认
/// onDark 与 tone 派生单点。副题只认作者、
/// 不可见整行不渲染行高塌陷（调用方已去
/// 平台名副题，几何再认 subtitlePosition）。
struct CardTextBlockView: View {
    let geometry: CardLayoutGeometry
    let title: String
    let subtitle: String
    let sourceText: String
    let sourceIcon: String
    let onDark: Bool
    let titleSize: CGFloat
    let subtitleSize: CGFloat
    let sourceTextSize: CGFloat
    let sourceIconSize: CGFloat

    private var subtitleVisible: Bool {
        geometry.subtitleVisible(subtitle)
    }
    private var sourceGap: CGFloat {
        subtitleVisible
            ? geometry.gapSubtitleSource
            : geometry.gapTitleSource
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if subtitleVisible,
               geometry.variant.subtitlePosition
                   == "aboveTitle" {
                subtitleView
                titleView.padding(
                    .top, geometry.gapTitleSubtitle)
            } else {
                titleView
                if subtitleVisible {
                    subtitleView.padding(
                        .top,
                        geometry.gapTitleSubtitle)
                }
            }
            switch geometry.sourcePlacement {
            case .tailRow:
                sourceRow.padding(.top, sourceGap)
            case .tailCapsule:
                CardSourceBadgeView(
                    geometry: geometry,
                    coverSize: nil,
                    text: sourceText,
                    icon: sourceIcon,
                    textSize: sourceTextSize,
                    iconSize: sourceIconSize)
                    .padding(.top, sourceGap)
            case .hidden, .coverCapsule:
                EmptyView()
            }
        }
    }

    private var titleView: some View {
        Text(title)
            .font(FontFactory.font(
                size: titleSize, weight: .bold))
            .foregroundStyle(
                onDark ? T.onAccent : T.textMain)
            .lineSpacing(titleSize * 0.4)
            .lineLimit(geometry.variant.titleLines)
            .truncationMode(.tail)
    }

    private var subtitleView: some View {
        Text(subtitle)
            .font(FontFactory.font(
                size: subtitleSize,
                weight: .regular))
            .foregroundStyle(onDark
                ? T.onAccent.opacity(0.8)
                : T.textSecondary)
            .lineSpacing(subtitleSize * 0.3)
            .lineLimit(geometry.subtitleLines)
            .truncationMode(.tail)
    }

    private var sourceRow: some View {
        HStack(spacing: 5) {
            Image(systemName: sourceIcon)
                .font(FontFactory.font(
                    size: sourceIconSize,
                    weight: .regular))
                .accessibilityHidden(true)
            Circle()
                .fill(T.textSecondary.opacity(0.4))
                .frame(width: 3, height: 3)
                .accessibilityHidden(true)
            Text(sourceText)
                .font(FontFactory.font(
                    size: sourceTextSize,
                    weight: .regular))
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 0)
        }
        .foregroundStyle(onDark
            ? T.onAccent.opacity(0.8)
            : (geometry.variant.tone == "platform"
               ? T.accent : T.textSecondary))
    }
}
