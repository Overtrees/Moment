// ── 主题令牌包详情宿主注入段（themeLayout
// v1，同卡片样式）：仅已装且 themeLayout
// 声明有效时呈现；设为当前主题单选写选择
// 键、恢复默认清键，生效派生认
// ThemeLayoutSelection（停用不可选、已选
// 停用回落默认并提示、重新启用自动恢复）。
// 色板预览认宿主预置色点（声明只认枚举）。
import SwiftUI

extension BridgePluginSectionView {
    /// 右栏主题段（无声明回空不占位）。
    @ViewBuilder
    func themeDetailSectionView(
        _ target: DetailTarget
    ) -> some View {
        if case .installed(let pid) = target {
            ThemeDetailSection(pluginId: pid)
        }
    }
}

struct ThemeDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var themeStore =
        ThemeLayoutStore.shared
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
    private var tokens: ThemeLayoutTokens? {
        guard let item else { return nil }
        return ThemeLayoutSchema.parseDeclaration(
            raw: item.package.manifest.themeLayoutRaw)
    }
    private var options: [ThemeLayoutOption] {
        ThemeLayoutStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        ThemeLayoutSelection.effectiveOption(
            selected: themeStore.selectedId,
            options: options)?.id
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        themeStore.selectedId == pluginId
    }
    private var enabled: Bool {
        item?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && ThemeLayoutSelection
            .isFallenBack(
                selected: themeStore.selectedId,
                options: options)
    }
    private var statusText: String {
        if isCurrent {
            return Lang.t("bridge.theme_current")
        }
        return Lang.t(enabled
            ? "bridge.theme_not_current"
            : "bridge.theme_disabled")
    }
    private var statusColor: Color {
        if isCurrent { return T.success }
        return enabled ? T.textSecondary : T.warning
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.theme_default")
    }

    var body: some View {
        if let tokens {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName:
                        Icons.paintpalette)
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t("bridge.theme_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(text: statusText,
                                  color: statusColor)
                }
                // 色板预览：本件四档宿主预置色点
                // （accent/根背景/分类四色）。
                HStack(spacing: 8) {
                    swatch(ThemePalette.accent(tokens))
                    swatch(ThemePalette
                        .rootBackground(tokens))
                    ForEach(["ops", "diag",
                             "create", "connector"],
                            id: \.self) { slot in
                        swatch(ThemePalette.category(
                            tokens, slot))
                    }
                    Spacer()
                }
                livePreview(tokens)
                if fallenBack {
                    hint("bridge.theme_fallback")
                } else if !enabled {
                    hint("bridge.theme_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.theme_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        themeStore.select(
                            pluginId,
                            installed:
                                pluginStore.installed)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.theme_set_current"))
                        }
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(isCurrent || !enabled
                            ? T.glassLabelAccent
                            : T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(isCurrent || !enabled
                            ? T.fillAccent18
                            : T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                    .disabled(isCurrent || !enabled)
                    .accessibilityIdentifier(
                        "moment.theme.set-current")
                    if isSelected {
                        Button {
                            themeStore.select(
                                nil,
                                installed:
                                    pluginStore.installed)
                        } label: {
                            Text(Lang.t(
                                "bridge.theme_restore_default"))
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
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.theme.restore-default")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }

    /// 岛面样式预览（样式扩展）：本件生效后
    /// 灵动岛胶囊/锁屏卡/小组件三面同认的
    /// 规格缩略，色认 ThemePalette 同值、
    /// 字形/字重/背景档认 live 段解析。
    @ViewBuilder
    private func livePreview(
        _ tokens: ThemeLayoutTokens
    ) -> some View {
        let spec = options.first {
            $0.id == pluginId
        }?.live ?? ThemeLayoutSchema.resolveLive(
            raw: item?.package.manifest
                .themeLayoutRaw, tokens: tokens)
        let accent = T.dyn(
            ThemePalette.accentFg(tokens).light,
            ThemePalette.accentFg(tokens).dark)
        let main = spec.tint == "mono"
            ? T.textMain : accent
        let glyph = spec.glyph == "outline"
            ? "wrench.and.screwdriver"
            : "wrench.and.screwdriver.fill"
        let weight: Font.Weight =
            spec.weight == "regular"
            ? .regular : .bold
        let uiWeight: UIFont.Weight =
            spec.weight == "regular"
            ? .regular : .bold
        // 预览真实化：岛/锁屏认当前实况会话
        // 真值，无会话认小组件快照示例（与小
        // 组件下发同源组装）；小组件缩略恒认
        // 快照型/标题，所见即所得。
        let frame = MomentLiveOps.shared
            .previewFrame
        let snap = WidgetContentChannel.snapshot(
            library: BridgeCoordinator.shared
                .library,
            kind: WidgetSkeleton
                .defaultContentSource)
        let countText = frame.flatMap { f in
            f.total.map { "\(f.done)/\($0)" }
        } ?? (snap.temp.map { "\($0)°" }
            ?? snap.heading)
        let lockTitle = frame?.title
            ?? (snap.title.isEmpty
                ? snap.heading : snap.title)
        let lockStep = frame?.step
            ?? (snap.lines.first
                ?? snap.emptyText)
        let widgetSymbol: String = {
            switch snap.kind {
            case "todo": return "checklist"
            case "weather":
                return "cloud.sun.fill"
            case "pinned":
                return "pin.fill"
            default: return "note.text"
            }
        }()
        VStack(alignment: .leading, spacing: 8) {
            Text(Lang.t("bridge.theme_live_preview"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            HStack(spacing: 10) {
                // 灵动岛紧凑胶囊
                HStack(spacing: 6) {
                    Image(systemName: glyph)
                        .font(FontFactory.font(
                            size: 13, weight: uiWeight))
                        .foregroundStyle(main)
                    Text(countText)
                        .font(.caption.weight(weight)
                            .monospacedDigit())
                        .foregroundStyle(main)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.black,
                            in: Capsule())
                // 锁屏卡缩略
                HStack(spacing: 6) {
                    Image(systemName: glyph)
                        .font(FontFactory.font(
                            size: 15, weight: uiWeight))
                        .foregroundStyle(main)
                    VStack(alignment: .leading,
                           spacing: 2) {
                        Text(lockTitle)
                            .font(.caption2.weight(
                                weight))
                            .foregroundStyle(
                                T.textMain)
                            .lineLimit(1)
                            .frame(maxWidth: 76,
                                   alignment:
                                    .leading)
                        Text(lockStep)
                            .font(.caption2)
                            .foregroundStyle(main)
                            .lineLimit(1)
                            .frame(maxWidth: 76,
                                   alignment:
                                    .leading)
                    }
                }
                .padding(8)
                .background(
                    main.opacity(
                        spec.background == "plain"
                            ? 0
                            : spec.background == "deep"
                                ? 0.30 : 0.16),
                    in: RoundedRectangle(
                        cornerRadius: 14))
                // 小组件缩略
                VStack(alignment: .leading,
                       spacing: 3) {
                    Image(systemName: widgetSymbol)
                        .font(FontFactory.font(
                            size: 15, weight: uiWeight))
                        .foregroundStyle(main)
                    Text(snap.title.isEmpty
                         ? snap.heading : snap.title)
                        .font(.caption.weight(weight))
                        .foregroundStyle(T.textMain)
                        .lineLimit(1)
                        .frame(maxWidth: 76,
                               alignment: .leading)
                }
                .padding(8)
                .background(
                    main.opacity(
                        spec.background == "plain"
                            ? 0
                            : spec.background == "deep"
                                ? 0.22 : 0.10),
                    in: RoundedRectangle(
                        cornerRadius: 14))
                Spacer()
            }
            .accessibilityHidden(true)
        }
    }

    private func swatch(
        _ pair: (light: UInt32, dark: UInt32)
    ) -> some View {
        Circle()
            .fill(T.dyn(pair.light, pair.dark))
            .frame(width: 22, height: 22)
            .overlay(Circle().stroke(
                T.borderSoft, lineWidth: 1))
            .accessibilityHidden(true)
    }

    private func hint(_ key: String) -> some View {
        Text(Lang.t(key))
            .font(FontFactory.font(
                size: f12, weight: .regular))
            .foregroundStyle(T.warning)
    }
}

// ── 小组件声明详情宿主注入段（widget v1，
// 同主题段）：仅已装且 widget 声明有效时
// 呈现；型清单+设为当前单选写选择键、
// 恢复默认清键，生效派生认
// WidgetDeclSelection（停用不可选、已选
// 停用回落空态并提示、重新启用自动恢复）；
// 声明不新增权限，内容只读宿主快照。
extension BridgePluginSectionView {
    @ViewBuilder
    func widgetDetailSectionView(
        _ target: DetailTarget
    ) -> some View {
        if case .installed(let pid) = target {
            WidgetDetailSection(pluginId: pid)
        }
    }
}

struct WidgetDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var widgetStore =
        WidgetDeclStore.shared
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
    private var decl: BridgePluginWidgetDecl? {
        guard let item else { return nil }
        return BridgePluginWidgetSchema
            .parseDeclaration(
                raw: item.package.manifest.widgetRaw)
    }
    private var options: [WidgetDeclOption] {
        WidgetDeclStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        WidgetDeclSelection.effectiveOption(
            selected: widgetStore.selectedId,
            options: options)?.id
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        widgetStore.selectedId == pluginId
    }
    private var enabled: Bool {
        item?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && WidgetDeclSelection
            .isFallenBack(
                selected: widgetStore.selectedId,
                options: options)
    }
    private var statusText: String {
        if isCurrent {
            return Lang.t("bridge.widget_current")
        }
        return Lang.t(enabled
            ? "bridge.widget_not_current"
            : "bridge.widget_disabled")
    }
    private var statusColor: Color {
        if isCurrent { return T.success }
        return enabled ? T.textSecondary : T.warning
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.widget_default")
    }

    var body: some View {
        if let decl {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "square.grid.2x2")
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t("bridge.widget_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(text: statusText,
                                  color: statusColor)
                }
                ForEach(decl.kinds, id: \.id) { kind in
                    HStack(spacing: 8) {
                        if !kind.icon.isEmpty {
                            Image(systemName: kind.icon)
                                .foregroundStyle(
                                    T.iconCreate)
                        }
                        Text(kind.title)
                            .font(FontFactory.font(
                                size: f14,
                                weight: .bold))
                            .foregroundStyle(T.textMain)
                        Text(kind.source + " · "
                            + kind.layout
                            + (kind.description.isEmpty
                                ? ""
                                : " · "
                                    + kind.description))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                            .lineLimit(1)
                    }
                }
                if fallenBack {
                    hint("bridge.widget_fallback")
                } else if !enabled {
                    hint("bridge.widget_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.widget_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        widgetStore.select(
                            pluginId,
                            installed:
                                pluginStore.installed)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.widget_set_current"))
                        }
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(isCurrent || !enabled
                            ? T.glassLabelAccent
                            : T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(isCurrent || !enabled
                            ? T.fillAccent18
                            : T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                    .disabled(isCurrent || !enabled)
                    .accessibilityIdentifier(
                        "moment.widget.set-current")
                    if isSelected {
                        Button {
                            widgetStore.select(
                                nil,
                                installed:
                                    pluginStore.installed)
                        } label: {
                            Text(Lang.t(
                                "bridge.widget_restore_default"))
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
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.widget.restore-default")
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
