// ── 卡片样式设置面（cardLayout v1 二期）──
// 扩展主页「卡片样式」行入本子页：默认骨架 + 已装
// 样式插件列表，点选即持久化并以真实样本预览；
// 停用/卸载经 CardStyleSelection 纯派生回落默认。
// 深浅色全认 T 令牌跟随宿主（tone=dark 变体除外，
// 那是样式声明本身）。预览自绘只认令牌派生，一期
// 解释器落地后改认解释器渲染单点。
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
            + " src=card-style-settings")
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

struct CardStyleSettingsView: View {
    var containerW: CGFloat? = nil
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

    private var options: [CardStyleOption] {
        CardStyleStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        CardStyleSelection.effectiveId(
            selected: styleStore.selectedId,
            options: options)
    }
    private var effectiveDecl: CardStyleDeclaration? {
        options.first { $0.id == effectiveId }?
            .declaration
    }
    private var wide: Bool {
        (containerW ?? 0) >= 560
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            previewCard
            if CardStyleSelection.isFallenBack(
                selected: styleStore.selectedId,
                options: options) {
                Text(Lang.t(
                    "bridge.card_style_fallback"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
                    .padding(.top, 10)
                    .padding(.horizontal, 4)
            }
            optionsCard
            if options.isEmpty {
                Text(Lang.t(
                    "bridge.card_style_empty"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .padding(.top, 10)
                    .padding(.horizontal, 4)
            }
        }
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .onAppear { pluginStore.reload() }
    }

    /// 预览：生效样式套两张真实样本（音乐/链接），
    /// 宽容器并排、窄容器上下叠。
    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.card_style_preview"))
                .font(FontFactory.font(
                    size: f12, weight: .bold))
                .foregroundStyle(T.textSecondary)
            if wide {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(CardStyleSample.all,
                            id: \.cardType) { sample in
                        preview(sample)
                    }
                }
            } else {
                ForEach(CardStyleSample.all,
                        id: \.cardType) { sample in
                    preview(sample)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }

    private func preview(
        _ sample: CardStyleSample
    ) -> some View {
        let variant = effectiveDecl?.resolve(
            cardType: sample.cardType,
            host: sample.host) ?? .fallback
        return CardStylePreviewCard(
            sample: sample, variant: variant)
            .frame(maxWidth: .infinity)
    }

    private var optionsCard: some View {
        VStack(spacing: 0) {
            optionRow(
                title: Lang.t(
                    "bridge.card_style_default"),
                status: nil,
                selected: effectiveId == nil,
                disabled: false) {
                styleStore.select(nil)
            }
            ForEach(options) { option in
                divider
                optionRow(
                    title: option.name,
                    status: option.enabled ? nil
                        : Lang.t(
                            "bridge.card_style_disabled"),
                    selected: effectiveId == option.id,
                    disabled: !option.enabled) {
                    styleStore.select(option.id)
                }
            }
        }
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }

    private var divider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    private func optionRow(
        title: String, status: String?,
        selected: Bool, disabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: Icons.paintpalette)
                    .iconToken(.row,
                               color: disabled
                                   ? T.textSecondary
                                   : T.iconCreate)
                Text(title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(disabled
                        ? T.textSecondary
                        : T.textMain)
                    .lineLimit(1)
                Spacer()
                if let status {
                    Text(status)
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                if selected {
                    Image(systemName: Icons.checkmark)
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(T.accentFg)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .disabled(disabled)
        .accessibilityAddTraits(
            selected ? .isSelected : [])
        .accessibilityIdentifier(
            "moment.card-style.option")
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
    private var isDarkTone: Bool {
        variant.tone == "dark"
            || variant.layout == "overlay"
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
                colors: [platformColor,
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
            cover.aspectRatio(coverAspect,
                              contentMode: .fit)
            textBlock.padding(pad)
        }
    }

    private var rowBody: some View {
        HStack(spacing: pad) {
            cover.frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.concentric(
                        outer: radius, inset: pad)))
            textBlock
        }
        .padding(pad)
    }

    private var compactBody: some View {
        textBlock.padding(pad)
    }

    private var overlayBody: some View {
        ZStack(alignment: .bottomLeading) {
            cover.aspectRatio(coverAspect,
                              contentMode: .fit)
            LinearGradient(
                colors: [.clear,
                         Color.black.opacity(0.55)],
                startPoint: .center,
                endPoint: .bottom)
            textBlock.padding(pad)
        }
    }
}
