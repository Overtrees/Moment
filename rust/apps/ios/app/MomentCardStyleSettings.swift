// ── 卡片样式选择面（cardLayout v1 二期）──
// 选择由样式插件代替：扩展面无独立行/子页，
// 宿主注入段入样式插件详情（真实样本预览 +
// 设为当前/恢复默认）；停用/卸载经
// CardStyleSelection 纯派生回落默认。深浅色
// 全认 T 令牌（tone=dark 变体除外）。预览
// 自绘认令牌派生，一期解释器落地后改认单点。
// 横屏主从对比（2026-12-30 用户敲定）：宽屏/
// 横屏详情左栏换样式列表（含默认骨架行）、
// 右栏预览目标段，点列表只换预览不写键；
// 竖屏窄档逐个详情不变。预览封面认宿主风景
// 照（不用简单纯色），页面图标裸图标语义
// 配色、无正方形包裹；封面类型图标认玻璃
// 圆徽章（系统玻璃圆面、非正方形包裹，
// 几何与 Web card-style.js 同表、[438] 锁）。
import SwiftUI
import UIKit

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
                declaration: decl,
                iconSymbol: item.package.manifest
                    .iconSymbol,
                iconTint: item.package.manifest
                    .iconTint)
        }
    }

    /// 实际生效件单点（详情提示/正文/导出同认）：
    /// 只认选择键所指件，仅安装不生效；未选/
    /// 停用/卸载/声明失效回 nil=默认骨架。
    func effectiveInstalled(
        installed: [BridgePluginInstalled]
    ) -> BridgePluginInstalled? {
        guard let id = CardStyleSelection
            .effectiveId(
                selected: selectedId,
                options: Self.options(
                    installed: installed))
        else { return nil }
        return installed.first { $0.id == id }
    }
}

/// 详情面对比派生（主人门/预览目标）。
extension BridgePluginSectionView {
    /// 样式插件主人 id（已装且 cardLayout
    /// 声明有效才入横屏主从对比）。
    func cardStyleOwner(
        _ target: DetailTarget) -> String? {
        guard case .installed(let pid) = target,
              let item = store.installed.first(
                  where: { $0.id == pid }),
              CardStyleDeclaration.extract(
                  fromPackageSource:
                      item.package.source) != nil
        else { return nil }
        return pid
    }
    /// 对比预览目标：主人不符/未选回本
    /// 插件，空键=默认骨架。
    func cardStylePreviewTarget(
        _ pid: String
    ) -> CardStylePreviewTarget {
        guard ui.cardStylePreviewOwner == pid,
              let key = ui.cardStylePreviewKey
        else { return .own }
        return key.isEmpty
            ? .defaultSkeleton : .plugin(key)
    }
    /// 对比左栏宽（非样式主人回 nil 等宽）。
    func cardStyleLeftWidth(
        _ target: DetailTarget,
        containerW: CGFloat) -> CGFloat? {
        cardStyleOwner(target) == nil ? nil
            : CardStyleCompare.listWidth(
                containerW: containerW)
    }
    /// 双列左栏对比列表（窄档不呈现）。
    @ViewBuilder
    func cardStyleCompareListView(
        _ target: DetailTarget, dual: Bool
    ) -> some View {
        if dual, let pid = cardStyleOwner(target) {
            CardStyleCompareList(
                pluginId: pid,
                previewTarget:
                    cardStylePreviewTarget(pid),
                onSelect: { picked in
                    ui.cardStylePreviewOwner = pid
                    ui.cardStylePreviewKey =
                        picked.pluginId(
                            ownerId: pid) ?? ""
                })
        }
    }
    /// 右栏预览段（窄档目标恒本插件）。
    @ViewBuilder
    func cardStyleDetailSectionView(
        _ target: DetailTarget, dual: Bool
    ) -> some View {
        if case .installed(let pid) = target {
            CardStyleDetailSection(
                pluginId: pid,
                previewTarget: dual
                    ? cardStylePreviewTarget(pid)
                    : .own)
        }
    }
}

/// 样式插件详情宿主注入段：仅已装且
/// manifest.cardLayout 声明有效时呈现
/// （商店/待装无包原文不注入，未装不可选）。
/// 预览认目标插件声明套真实样本（窄档目标
/// 恒本插件；横屏对比目标认左列表所选、含
/// 默认骨架，点列表不写键）；「设为当前
/// 样式」单选写选择键、恢复默认清键，生效
/// 派生认 CardStyleSelection 不变（停用不可
/// 选、已选停用回落默认并提示，重新启用
/// 自动恢复所选）。
struct CardStyleDetailSection: View {
    let pluginId: String
    /// 对比预览目标（窄档恒 .own）。
    var previewTarget: CardStylePreviewTarget =
        .own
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
    /// 详情主人声明有效才注入（对比面同门）。
    private var ownerDeclaration:
        CardStyleDeclaration? {
        guard let item else { return nil }
        return CardStyleDeclaration.extract(
            fromPackageSource: item.package.source)
    }
    private var options: [CardStyleOption] {
        CardStyleStore.options(
            installed: pluginStore.installed)
    }
    /// 预览目标 id（默认骨架 nil）。
    private var targetId: String? {
        previewTarget.pluginId(ownerId: pluginId)
    }
    private var targetOption: CardStyleOption? {
        guard let targetId else { return nil }
        return options.first { $0.id == targetId }
    }
    /// 目标声明：默认骨架认缺省变体+默认
    /// 样本；目标已卸载/声明失效回主人声明
    /// （列表同拍消失，不白屏）。
    private var declaration: CardStyleDeclaration? {
        guard ownerDeclaration != nil else {
            return nil
        }
        if previewTarget.isDefault {
            return CardStyleDeclaration(
                variants: [.fallback])
        }
        return targetOption?.declaration
            ?? ownerDeclaration
    }
    private var effectiveId: String? {
        CardStyleSelection.effectiveId(
            selected: styleStore.selectedId,
            options: options)
    }
    private var isCurrent: Bool {
        effectiveId == targetId
    }
    private var isSelected: Bool {
        targetId != nil
            && styleStore.selectedId == targetId
    }
    private var enabled: Bool {
        targetOption?.enabled ?? previewTarget.isDefault
    }
    /// 主钮禁用：目标已生效/停用不可选；
    /// 默认骨架目标认选择键在位才可清
    /// （回落态生效虽为默认、清键仍可达）。
    private var primaryDisabled: Bool {
        if previewTarget.isDefault {
            return styleStore.selectedId == nil
        }
        return isCurrent || !enabled
    }
    /// 段标题：窄档认「卡片样式」，对比态
    /// 认目标名（默认骨架认五语键）。
    private var sectionTitle: String {
        switch previewTarget {
        case .own:
            return Lang.t("bridge.card_style_title")
        case .plugin:
            return targetOption?.name
                ?? Lang.t("bridge.card_style_title")
        case .defaultSkeleton:
            return Lang.t(
                "bridge.card_style_default_skeleton")
        }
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
                    Text(sectionTitle)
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
                        // 设为当前才写键（默认骨架
                        // 目标清键）；点对比列表只
                        // 换预览、永不经此写者。
                        styleStore.select(targetId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                previewTarget.isDefault
                                ? "bridge.card_style_restore_default"
                                : "bridge.card_style_set_current"))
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
                    .disabled(primaryDisabled)
                    .opacity(primaryDisabled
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

/// 横屏对比左列表：已装样式插件（含停用）
/// + 默认骨架行（末行）；点行只换右预览
/// 目标、不写选择键（写键只认预览段主钮）。
/// 行图标裸图标语义配色、无正方形包裹；
/// 状态词认当前生效/未设为当前/已停用，
/// 预览所选行描边标识（与生效态分开）。
struct CardStyleCompareList: View {
    let pluginId: String
    let previewTarget: CardStylePreviewTarget
    let onSelect: (CardStylePreviewTarget) -> Void
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var styleStore =
        CardStyleStore.shared
    @ObservedObject private var fontHub = FontHub.shared

    private var options: [CardStyleOption] {
        CardStyleStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        CardStyleSelection.effectiveId(
            selected: styleStore.selectedId,
            options: options)
    }
    private var previewId: String? {
        previewTarget.pluginId(ownerId: pluginId)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(options) { option in
                row(
                    title: option.name,
                    symbol: option.iconSymbol.isEmpty
                        ? Icons.paintpalette
                        : option.iconSymbol,
                    tint: option.iconTint,
                    status: statusText(option),
                    statusColor: statusColor(option),
                    previewing: previewId == option.id
                        && !previewTarget.isDefault,
                    target: .plugin(option.id))
            }
            row(
                title: Lang.t(
                    "bridge.card_style_default_skeleton"),
                symbol: Icons.rectangleSplit2x1,
                tint: "",
                status: effectiveId == nil
                    ? Lang.t("bridge.card_style_current")
                    : Lang.t(
                        "bridge.card_style_not_current"),
                statusColor: effectiveId == nil
                    ? T.success : T.textSecondary,
                previewing: previewTarget.isDefault,
                target: .defaultSkeleton)
        }
        .padding(8)
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .glassCard(radius: Radius.panel)
        .accessibilityIdentifier(
            "moment.card-style.compare-list")
    }

    private func statusText(
        _ option: CardStyleOption
    ) -> String {
        if effectiveId == option.id {
            return Lang.t("bridge.card_style_current")
        }
        return Lang.t(option.enabled
            ? "bridge.card_style_not_current"
            : "bridge.card_style_disabled")
    }
    private func statusColor(
        _ option: CardStyleOption
    ) -> Color {
        if effectiveId == option.id {
            return T.success
        }
        return option.enabled
            ? T.textSecondary : T.warning
    }

    @ViewBuilder
    private func row(
        title: String, symbol: String,
        tint: String, status: String,
        statusColor: Color, previewing: Bool,
        target: CardStylePreviewTarget
    ) -> some View {
        Button {
            onSelect(target)
        } label: {
            HStack(spacing: 10) {
                // 裸图标：语义配色直显、无底框。
                Image(systemName: symbol)
                    .iconToken(.row,
                        color: IconCategory
                            .color(tint))
                VStack(alignment: .leading,
                       spacing: 2) {
                    Text(title)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    14,
                                    style: .body),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .multilineTextAlignment(
                            .leading)
                    Text(status)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    12,
                                    style: .caption1),
                            weight: .regular))
                        .foregroundStyle(statusColor)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(
                previewing
                    ? T.switchOn.opacity(0.12)
                    : Color.clear,
                in: RoundedRectangle(
                    cornerRadius: Radius.cardS))
            .overlay(
                RoundedRectangle(
                    cornerRadius: Radius.cardS)
                    .stroke(
                        previewing
                            ? T.switchOn : Color.clear,
                        lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title + "，" + status)
        .accessibilityAddTraits(
            previewing ? [.isSelected] : [])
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
        isDarkTone ? T.onAccent : T.textMain
    }
    private var subColor: Color {
        isDarkTone
            ? T.onAccent.opacity(0.75)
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

    /// 宿主风景照封面（单源资产
    /// card-cover-music/link.jpg，Web 同图；
    /// 构建拷入 bundle，缺失回落平台渐变
    /// 不白屏）。深色压暗与 UIUX 调性协调，
    /// solid 声明叠平台色洗区分、photo/
    /// gradient 原色——不用简单纯色。
    private static var coverImages:
        [String: UIImage] = [:]
    private var coverImage: UIImage? {
        let name = sample.cardType == "musicCard"
            ? "card-cover-music" : "card-cover-link"
        if let hit = Self.coverImages[name] {
            return hit
        }
        guard let url = Bundle.main.url(
            forResource: name,
            withExtension: "jpg"),
            let image = UIImage(
                contentsOfFile: url.path)
        else { return nil }
        Self.coverImages[name] = image
        return image
    }
    @Environment(\.colorScheme)
    private var colorScheme

    /// 封面类型玻璃圆徽章（2026-12-30 用户
    /// 问裸图标压风景照未设计）：大封面左上
    /// inset 10、直径 clamp(36, 封面宽 16%,
    /// 56)、图标直径 50%，认系统玻璃圆面
    /// glassCircleBadge（26+ glassEffect 圆、
    /// 旧系统材质+描边、降低透明度实色），
    /// 图标认 T.textMain 随深浅翻转（浅色深
    /// 图标压浅玻璃、深色白图标压深玻璃，
    /// 对比认徽章不认照片亮部）；来源角标
    /// 恒右上与徽章对角不撞位，overlay 文案
    /// 底部不压徽章。row 64 小封面自适应档：
    /// 徽章左下 inset 5、直径 28、图标 14
    /// （来源角标右上 inset 6，纵向错开）。
    /// 几何与 Web card-style.js 同表。
    private func cover(small: Bool) -> some View {
        GeometryReader { geo in
            let disc = small ? 28
                : min(max(geo.size.width * 0.16,
                          36), 56)
            ZStack(alignment: small
                   ? .bottomLeading : .topLeading) {
                if let coverImage {
                    Image(uiImage: coverImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width,
                               height: geo.size.height)
                    if sample.cover == "solid" {
                        platformColor.opacity(0.28)
                    }
                    if colorScheme == .dark {
                        Color.black.opacity(0.18)
                    }
                } else {
                    LinearGradient(
                        colors: [platformColor,
                                 platformColor
                                     .opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing)
                }
                Image(systemName: sample.cardType
                      == "musicCard"
                      ? Icons.musicNote : Icons.link)
                    .font(FontFactory.font(
                        size: disc / 2,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(width: disc, height: disc)
                    .glassCircleBadge()
                    .shadow(color: .black
                                .opacity(0.18),
                            radius: 5, y: 3)
                    .padding(small ? 5 : 10)
                if variant.source == "badge" {
                    // 与正文 sourceBadge 同构同值：
                    // 大封面全形（图标 14+圆点+
                    // 文本、间距 4、左右 10/上下
                    // 5、定高 24），宽上限避让左
                    // 上圆徽章；64 小封面认紧凑
                    // 档纯文本（圆徽章已表类型、
                    // 不重复图标），左右 7/上下
                    // 4、定高 22，单行截断不换
                    // 行，顶距 4 与左下圆徽章
                    // 纵向错开不重叠（2026-12-31
                    // 真机图全形胶囊换行挤压）。
                    HStack(spacing: 4) {
                        if !small {
                            Image(systemName:
                                sample.cardType
                                == "musicCard"
                                ? Icons.musicNote
                                : Icons.link)
                                .font(FontFactory.font(
                                    size: 12,
                                    weight: .semibold))
                                .frame(width: 14,
                                       height: 14)
                            Circle()
                                .fill(.white
                                    .opacity(0.6))
                                .frame(width: 3,
                                       height: 3)
                        }
                        Text(sample.source)
                            .font(FontFactory.font(
                                size: 11,
                                weight: .semibold))
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(height: 14)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal,
                             small ? 7 : 10)
                    .padding(.vertical,
                             small ? 4 : 5)
                    .background(
                            Color.black
                                .opacity(0.55),
                            in: Capsule())
                    .overlay(Capsule()
                            .strokeBorder(
                                .white.opacity(0.18),
                                lineWidth: 0.5))
                    .shadow(color: .black
                                    .opacity(0.18),
                                radius: 5, y: 2)
                    .frame(maxWidth: small
                           ? geo.size.width - 8
                           : geo.size.width
                               - disc - 30,
                           alignment: .trailing)
                    .padding(small ? 4 : 8)
                    .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .topTrailing)
                }
            }
            .frame(width: geo.size.width,
                   height: geo.size.height)
        }
        .clipped()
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
                cover(small: false)
                    .aspectRatio(coverAspect,
                                 contentMode: .fit)
            }
            textBlock.padding(pad)
        }
    }

    private var rowBody: some View {
        HStack(spacing: pad) {
            if hasCover {
                cover(small: true)
                    .frame(width: 64, height: 64)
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
                    cover(small: false)
                        .aspectRatio(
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
