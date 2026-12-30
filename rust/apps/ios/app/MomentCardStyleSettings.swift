// ── 卡片样式选择面（cardLayout v1 二期）──
// 选择由样式插件代替：扩展面无独立行/子页，
// 宿主注入段入样式插件详情（真实样本预览 +
// 设为当前/恢复默认）；停用/卸载经
// CardStyleSelection 纯派生回落默认。深浅色
// 全认 T 令牌（tone=dark 变体除外）。预览
// 自绘认令牌派生，一期解释器落地后改认单点。
import SwiftUI

/// 样式选择存储单源：键认 CardStyleSelection.key，
/// 值 = 插件 id，缺席 = 默认骨架。不写笔记数据。
final class CardStyleStore: ObservableObject {
    static let shared = CardStyleStore()
    @Published private(set) var selectedId: String?

    private init() {
        let raw = UserDefaults.standard
            .string(forKey: CardStyleSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
    }

    func select(_ id: String?) {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey: CardStyleSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: CardStyleSelection.key)
        }
        DiagLog.shared.log(.trace,
            "SET card-style select="
            + (id ?? "default")
            + " src=card-style-detail")
    }

    /// 已装样式插件选项：只收声明 cardLayout 且
    /// 结构有效的件（坏声明不入列、回默认口径）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [CardStyleOption] {
        installed.compactMap { item in
            guard let decl = CardStyleDeclaration
                .extract(fromPackageSource:
                    item.package.source)
            else { return nil }
            return CardStyleOption(
                id: item.id,
                name: item.package.manifest.name,
                enabled: item.enabled,
                declaration: decl)
        }
    }
}

/// 样式插件详情宿主注入段：仅已装且
/// manifest.cardLayout 声明有效时呈现
/// （商店/待装无包原文不注入，未装不可选）。
/// 预览认本插件声明套真实样本；「设为当前
/// 样式」单选写选择键、恢复默认清键，生效
/// 派生认 CardStyleSelection 不变（停用不可
/// 选、已选停用回落默认并提示，重新启用
/// 自动恢复所选）。
struct CardStyleDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var styleStore =
        CardStyleStore.shared
    @ObservedObject private var fontHub = FontHub.shared

    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    private var item: BridgePluginInstalled? {
        pluginStore.installed.first {
            $0.id == pluginId
        }
    }
    private var declaration: CardStyleDeclaration? {
        guard let item else { return nil }
        return CardStyleDeclaration.extract(
            fromPackageSource: item.package.source)
    }
    private var options: [CardStyleOption] {
        CardStyleStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        CardStyleSelection.effectiveId(
            selected: styleStore.selectedId,
            options: options)
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        styleStore.selectedId == pluginId
    }
    private var enabled: Bool {
        item?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && CardStyleSelection
            .isFallenBack(
                selected: styleStore.selectedId,
                options: options)
    }
    private var statusText: String {
        if isCurrent {
            return Lang.t("bridge.card_style_current")
        }
        return Lang.t(enabled
            ? "bridge.card_style_not_current"
            : "bridge.card_style_disabled")
    }
    private var statusColor: Color {
        if isCurrent { return T.success }
        return enabled ? T.textSecondary : T.warning
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.card_style_default")
    }

    var body: some View {
        if let declaration {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName:
                        Icons.paintpalette)
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t(
                        "bridge.card_style_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(text: statusText,
                                  color: statusColor)
                }
                // 预览样本认插件 preview 声明
                // （无声明核心已回宿主默认样本）。
                // 内容特性双列（2026-12-30 用户
                // 裁定）：样本是独立卡预览，段内
                // 宽够两列最小列宽才并排（自适应
                // 网格认 minColumnWidth/innerGutter
                // 令牌单源，阈值 2×202+12=416）；
                // 页级双列的右栏（手机横/Duo 展/
                // iPad 竖栏宽 268–383）样本恒单列
                // 不硬上，iPad 横右栏 531 入双列
                // 免样本全宽 oversized。选择区
                // （状态/提示/钮）恒全宽在样本下。
                LazyVGrid(columns: [
                    GridItem(.adaptive(
                        minimum: SubpageTier
                            .minColumnWidth),
                        spacing: SubpageTier
                            .innerGutter,
                        alignment: .top),
                ], spacing: SubpageTier.innerGutter) {
                    ForEach(Array(declaration.samples
                            .enumerated()),
                            id: \.offset) { pair in
                        CardStylePreviewCard(
                            sample: pair.element,
                            variant: declaration
                                .resolve(
                                    cardType: pair
                                        .element
                                        .cardType,
                                    host: pair
                                        .element.host))
                    }
                }
                if fallenBack {
                    hint("bridge.card_style_fallback")
                } else if !enabled {
                    hint("bridge.card_style_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.card_style_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        styleStore.select(pluginId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.card_style_set_current"))
                        }
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(isCurrent || !enabled)
                    .opacity(isCurrent || !enabled
                             ? 0.45 : 1)
                    .accessibilityIdentifier(
                        "moment.card-style.set-current")
                    if isSelected {
                        Button {
                            styleStore.select(nil)
                        } label: {
                            Text(Lang.t(
                                "bridge.card_style_restore_default"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                                .frame(
                                    maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    T.cardBg,
                                    in: Capsule())
                                .overlay(Capsule()
                                    .stroke(T.borderSoft,
                                            lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier(
                            "moment.card-style.restore-default")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }

    private func hint(_ key: String) -> some View {
        Text(Lang.t(key))
            .font(FontFactory.font(
                size: f12, weight: .regular))
            .foregroundStyle(T.warning)
    }
}

/// 单样本预览卡：布局/比例/来源位/圆角/密度/色调
/// 全认变体令牌派生（数值映射与 Web card-style.js
/// previewHtml 同表，改表双端同改）。
struct CardStylePreviewCard: View {
    let sample: CardStyleSample
    let variant: CardStyleVariant
    @ObservedObject private var fontHub = FontHub.shared

    private var radius: CGFloat {
        switch variant.radius {
        case "s": return Radius.controlS
        case "m": return Radius.cardS
        default: return Radius.cardL
        }
    }
    private var pad: CGFloat {
        switch variant.density {
        case "compact": return 8
        case "roomy": return 16
        default: return 12
        }
    }
    private var coverAspect: CGFloat {
        switch variant.coverRatio {
        case "16:9": return 16.0 / 9.0
        case "1:1": return 1
        default: return 2.4
        }
    }
    private var hasCover: Bool {
        sample.cover != "none"
    }
    private var isDarkTone: Bool {
        variant.tone == "dark"
            || (variant.layout == "overlay"
                && hasCover)
    }
    private var titleColor: Color {
        isDarkTone ? .white : T.textMain
    }
    private var subColor: Color {
        isDarkTone
            ? Color.white.opacity(0.75)
            : T.textSecondary
    }
    private var cardBg: Color {
        switch variant.tone {
        case "dark":
            return Color(red: 0.11, green: 0.11,
                         blue: 0.12)
        case "platform":
            return platformColor.opacity(0.14)
        default:
            return T.cardBg
        }
    }
    private var platformColor: Color {
        sample.cardType == "musicCard"
            ? Color(red: 0.0, green: 0.72,
                    blue: 0.45)
            : Color(red: 1.0, green: 0.16,
                    blue: 0.36)
    }

    var body: some View {
        Group {
            switch variant.layout {
            case "row": rowBody
            case "compact": compactBody
            case "overlay": overlayBody
            default: topBody
            }
        }
        .background(cardBg)
        .clipShape(RoundedRectangle(
            cornerRadius: radius))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            sample.title + "，" + sample.source)
    }

    private var cover: some View {
        ZStack {
            LinearGradient(
                colors: sample.cover == "solid"
                    ? [platformColor, platformColor]
                    : [platformColor,
                       platformColor.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing)
            Image(systemName: sample.cardType
                  == "musicCard"
                  ? Icons.musicNote : Icons.link)
                .font(.system(size: 28,
                              weight: .semibold))
                .foregroundStyle(
                    Color.white.opacity(0.9))
            if variant.source == "badge" {
                VStack {
                    HStack {
                        Spacer()
                        Text(sample.source)
                            .font(FontFactory.font(
                                size: 11,
                                weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Color.black
                                    .opacity(0.45),
                                in: Capsule())
                    }
                    Spacer()
                }
                .padding(8)
            }
        }
    }

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(sample.title)
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        15, style: .callout),
                    weight: .bold))
                .foregroundStyle(titleColor)
                .lineLimit(2)
            if !sample.subtitle.isEmpty {
                Text(sample.subtitle)
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            12, style: .caption1),
                        weight: .regular))
                    .foregroundStyle(subColor)
                    .lineLimit(1)
            }
            if variant.source == "tail" {
                Text(sample.source)
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            12, style: .caption1),
                        weight: .regular))
                    .foregroundStyle(subColor)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity,
               alignment: .leading)
    }

    private var topBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasCover {
                cover.aspectRatio(coverAspect,
                                  contentMode: .fit)
            }
            textBlock.padding(pad)
        }
    }

    private var rowBody: some View {
        HStack(spacing: pad) {
            if hasCover {
                cover.frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.concentric(
                            outer: radius, inset: pad)))
            }
            textBlock
        }
        .padding(pad)
    }

    private var compactBody: some View {
        textBlock.padding(pad)
    }

    private var overlayBody: some View {
        Group {
            if hasCover {
                ZStack(alignment: .bottomLeading) {
                    cover.aspectRatio(
                        coverAspect,
                        contentMode: .fit)
                    LinearGradient(
                        colors: [.clear,
                                 Color.black
                                     .opacity(0.55)],
                        startPoint: .center,
                        endPoint: .bottom)
                    textBlock.padding(pad)
                }
            } else {
                textBlock.padding(pad)
            }
        }
    }
}
