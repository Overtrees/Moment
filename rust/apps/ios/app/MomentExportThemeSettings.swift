// ── 导出主题选择面（exportTheme v1）──
// 选择由主题插件代替：扩展面无独立行/子页，
// 宿主注入段入主题插件详情（文档预览 +
// 设为当前/恢复默认）；停用/卸载经
// ExportThemeSelection 纯派生回落默认。
// 声明/令牌/存储单点在本文件下段。
import CoreFoundation
import SwiftUI
import UIKit

/// 导出主题插件详情宿主注入段：仅已装且
/// manifest.exportTheme 声明有效时呈现
/// （商店未装不注入、不可选）。预览认本
/// 插件声明的色板/字阶/边距；「设为当前
/// 主题」单选写选择键、恢复默认清键，
/// 生效派生认 ExportThemeSelection（停用
/// 不可选、已选停用回落默认并提示，重新
/// 启用自动恢复所选）。
struct ExportThemeDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var themeStore =
        ExportThemeStore.shared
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

    private var options: [ExportThemeOption] {
        ExportThemeStore.options(
            installed: pluginStore.installed)
    }
    private var owner: ExportThemeOption? {
        options.first { $0.id == pluginId }
    }
    private var effectiveId: String? {
        ExportThemeSelection.effectiveId(
            selected: themeStore.selectedId,
            options: options)
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        themeStore.selectedId == pluginId
    }
    private var fallenBack: Bool {
        isSelected && ExportThemeSelection
            .isFallenBack(
                selected: themeStore.selectedId,
                options: options)
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.export_theme_default")
    }

    var body: some View {
        if let owner {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: Icons.docRichtext)
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t(
                        "bridge.export_theme_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(
                        text: Lang.t(isCurrent
                            ? "bridge.export_theme_current"
                            : owner.enabled
                                ? "bridge.export_theme_not_current"
                                : "bridge.export_theme_disabled"),
                        color: isCurrent ? T.success
                            : owner.enabled
                                ? T.textSecondary
                                : T.warning)
                }
                preview(owner.tokens)
                if fallenBack {
                    hint("bridge.export_theme_fallback")
                } else if !owner.enabled {
                    hint(
                        "bridge.export_theme_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.export_theme_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        themeStore.select(pluginId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.export_theme_set_current"))
                        }
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(isCurrent || !owner.enabled
                            ? T.glassLabelAccent
                            : T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(isCurrent || !owner.enabled
                            ? T.fillAccent18
                            : T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                    .disabled(isCurrent || !owner.enabled)
                    .accessibilityIdentifier(
                        "moment.export-theme.set-current")
                    if isSelected {
                        Button {
                            themeStore.select(nil)
                        } label: {
                            Text(Lang.t(
                                "bridge.export_theme_restore_default"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(T.cardBg,
                                            in: Capsule())
                                .overlay(Capsule()
                                    .stroke(T.borderSoft,
                                            lineWidth: 1))
                        }
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.export-theme.restore-default")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }

    /// 文档预览：色板浅色套（paper 认宿主
    /// 令牌随深浅）+ 字阶/边距倍率直呈；
    /// 样本宿主固定文案、不读笔记。
    private func preview(
        _ tokens: ExportThemeTokens
    ) -> some View {
        let c = tokens.colors(dark: false)
        func col(_ hex: String?,
                 _ fallback: Color) -> Color {
            hex.map {
                Color(PdfDrawTheme.parseColor($0))
            } ?? fallback
        }
        let f = tokens.typeFactor
        return VStack(alignment: .leading, spacing: 6) {
            Text(Lang.t(
                "bridge.export_theme_preview_title"))
                .font(FontFactory.font(
                    size: 17 * f, weight: .bold))
                .foregroundStyle(
                    col(c?.text, T.textMain))
            Text(Lang.t(
                "bridge.export_theme_preview_body"))
                .font(FontFactory.font(
                    size: 13 * f, weight: .regular))
                .foregroundStyle(
                    col(c?.text, T.textMain))
            Text(Lang.t(
                "bridge.export_theme_preview_foot"))
                .font(FontFactory.font(
                    size: 11 * f, weight: .regular))
                .foregroundStyle(
                    col(c?.secondary, T.textSecondary))
        }
        .padding(.vertical, 14)
        .padding(.horizontal,
                 16 * tokens.marginFactor)
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .background(col(c?.bg, T.cardBg),
                    in: RoundedRectangle(
                        cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .stroke(col(c?.border, T.borderSoft),
                    lineWidth: 0.5))
        .accessibilityIdentifier(
            "moment.export-theme.preview")
    }

    private func hint(_ key: String) -> some View {
        Text(Lang.t(key))
            .font(FontFactory.font(
                size: f12, weight: .regular))
            .foregroundStyle(T.warning)
    }
}

extension BridgePluginSectionView {
    /// 右栏导出主题段（已装主题插件才呈现，
    /// 段内自判声明有效性）。
    @ViewBuilder
    func exportThemeDetailSectionView(
        _ target: DetailTarget
    ) -> some View {
        if case .installed(let pid) = target {
            ExportThemeDetailSection(pluginId: pid)
        }
    }
}

// ── 导出主题声明（exportTheme v1，
// docs/EXPORT-THEME.md）：manifest.exportTheme
// 纯数据声明、宿主令牌枚举；选择存宿主设置、
// 不写笔记数据，无选择/停用/卸载/坏声明回
// 默认文档逐像素不变。令牌值域/色板数值/
// 倍率与 core export_theme.rs、Web
// export-theme.js 同表同判（锁对账）。
struct ExportThemeTokens: Equatable {
    var palette: String = "paper"
    var typeScale: String = "regular"
    var margin: String = "regular"

    static let fallback = ExportThemeTokens()

    var isDefault: Bool { self == .fallback }

    var typeFactor: CGFloat {
        switch typeScale {
        case "compact": return 0.9
        case "large": return 1.125
        default: return 1
        }
    }

    var marginFactor: CGFloat {
        switch margin {
        case "narrow": return 0.6
        case "wide": return 1.6
        default: return 1
        }
    }

    /// 色板（浅/深两套；paper 回 nil=现行
    /// 令牌解析不变）。数值与 core 同表。
    func colors(dark: Bool)
        -> (bg: String, text: String,
            secondary: String, accent: String,
            border: String, surface: String)? {
        switch (palette, dark) {
        case ("sepia", false):
            return ("#f7f0e3", "#3d2f23", "#7a6a58",
                    "#a35d2a", "#e0d2ba", "#fffaf0")
        case ("sepia", true):
            return ("#241c14", "#efe3d0", "#b8a68c",
                    "#e0a05c", "#4a3a28", "#32271a")
        case ("ink", false):
            return ("#f4f4f2", "#17181a", "#5c5f66",
                    "#24407c", "#d8d8d2", "#ffffff")
        case ("ink", true):
            return ("#101114", "#eceef2", "#a7abb6",
                    "#8fb0ff", "#2c2f36", "#1a1c20")
        case ("forest", false):
            return ("#f2f6ef", "#1e2b1f", "#5d6f5e",
                    "#2e7d4f", "#d3dfcd", "#fbfdf8")
        case ("forest", true):
            return ("#121a13", "#e4efe2", "#a9bda6",
                    "#7fc98f", "#2b3a2c", "#1b261c")
        default:
            return nil
        }
    }

    func pageBg(dark: Bool) -> String? {
        colors(dark: dark)?.bg
    }

    /// 色板变量覆写表（键认双端导出变量并集，
    /// 与 core palette_vars 同表）。
    func paletteVars(dark: Bool)
        -> [(String, String)] {
        guard let c = colors(dark: dark)
        else { return [] }
        return [
            ("--page-bg", c.bg),
            ("--primary-bg", c.bg),
            ("--text-main", c.text),
            ("--text-secondary", c.secondary),
            ("--text-muted", c.secondary),
            ("--md-text-muted", c.secondary),
            ("--border-color", c.border),
            ("--glass-content-border", c.border),
            ("--md-face-border", c.border),
            ("--glass-content-bg", c.surface),
            ("--md-face-bg", c.surface),
            ("--fill-subtle", c.surface),
            ("--code-bg", c.surface),
            ("--md-face-code-bg", c.surface),
            ("--md-face-math-bg", c.surface),
            ("--md-face-inline-code-bg", c.surface),
            ("--md-face-tag-bg", c.surface),
            ("--color-accent", c.accent),
            ("--label-accent", c.accent),
            ("--glass-label-accent", c.accent),
        ]
    }

    /// 页边距属性（非默认档才出，默认逐字不变）。
    var marginAttr: String {
        margin == "regular" ? ""
            : " data-export-theme-margin=\"\(margin)\""
    }
}

enum ExportThemeSelection {
    /// 持久化键单源（双端同字面：Web
    /// export-theme.js SELECTION_KEY）。
    static let key =
        "moment.exportTheme.selectedPluginId.v1"

    /// 生效派生：只认选择键所指且已装、启用、
    /// 声明有效的件；仅安装不生效，未选/停用/
    /// 卸载/声明失效回 nil（默认文档）。纯派生
    /// 不写回，重新启用自动恢复所选。
    static func effectiveId(
        selected: String?,
        options: [ExportThemeOption]
    ) -> String? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit.id
    }

    static func isFallenBack(
        selected: String?,
        options: [ExportThemeOption]
    ) -> Bool {
        guard let selected, !selected.isEmpty
        else { return false }
        return effectiveId(selected: selected,
                           options: options) == nil
    }
}

struct ExportThemeOption: Equatable, Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let tokens: ExportThemeTokens
}

/// 声明解析（宽容降级：版本不符/结构坏回
/// nil=无主题，未知令牌逐字段回缺省，永不
/// 拒包不拒导出；version 只认数字整数 1）。
enum ExportThemeDeclaration {
    static func parse(raw: Any?)
        -> ExportThemeTokens? {
        guard let dict = raw as? [String: Any],
              let version = dict["version"]
                  as? NSNumber,
              CFGetTypeID(version as CFTypeRef)
                  != CFBooleanGetTypeID(),
              version.doubleValue == 1
        else { return nil }
        func pick(_ key: String,
                  _ allowed: [String],
                  _ fallback: String) -> String {
            guard let v = dict[key] as? String,
                  allowed.contains(v)
            else { return fallback }
            return v
        }
        return ExportThemeTokens(
            palette: pick("palette",
                ["paper", "sepia", "ink", "forest"],
                "paper"),
            typeScale: pick("typeScale",
                ["compact", "regular", "large"],
                "regular"),
            margin: pick("margin",
                ["narrow", "regular", "wide"],
                "regular"))
    }
}

/// 主题选择存储单源：键认
/// ExportThemeSelection.key，值=插件 id，
/// 缺席=默认文档。不写笔记数据。
final class ExportThemeStore: ObservableObject {
    static let shared = ExportThemeStore()
    @Published private(set) var selectedId: String?

    private init() {
        let raw = UserDefaults.standard
            .string(forKey: ExportThemeSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
    }

    func select(_ id: String?,
                src: String = "export-theme-detail") {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey: ExportThemeSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: ExportThemeSelection.key)
        }
        DiagLog.shared.log(.trace,
            "SET export-theme select="
            + (id ?? "default")
            + " src=\(src)")
    }

    /// 已装主题插件选项：只收声明 exportTheme
    /// 且结构有效的件（停用件仍列出）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [ExportThemeOption] {
        installed.compactMap { item in
            guard let tokens = ExportThemeDeclaration
                .parse(raw: item.package.manifest
                    .exportThemeRaw)
            else { return nil }
            return ExportThemeOption(
                id: item.id,
                name: item.package.manifest.name,
                enabled: item.enabled,
                tokens: tokens)
        }
    }

    /// 实际生效令牌单点（HTML/PDF 导出同认）：
    /// 只认选择键所指件，无生效件回默认令牌。
    func activeTokens(
        installed: [BridgePluginInstalled]
    ) -> ExportThemeTokens {
        let options = Self.options(installed: installed)
        guard let id = ExportThemeSelection
            .effectiveId(selected: selectedId,
                         options: options),
              let hit = options.first(
                  where: { $0.id == id })
        else { return .fallback }
        return hit.tokens
    }

    static var active: ExportThemeTokens {
        shared.activeTokens(
            installed: BridgePluginStore
                .shared.installed)
    }
}

