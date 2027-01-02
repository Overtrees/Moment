// ── 主题令牌包（themeLayout v1，
// docs/THEME-LAYOUT.md）：manifest 纯数据
// 声明只认宿主预置色板枚举（accent/
// rootBackground/glass/iconPalette 四档），
// 不带裸色值；未知令牌逐字段降级缺省四档、
// 坏版本整表缺省，永不拒包。选择键宿主存、
// 仅安装不生效、停用/卸载纯派生回落缺省
// （逐像素不变）。生效面认 T 令牌单源派生
// （MomentTokens），安全语义色不随主题。
import Foundation
import SwiftUI
import UIKit

/// 主题令牌集（缺省 = 现行宿主值）。
struct ThemeLayoutTokens: Equatable {
    var accent = "classicBlue"
    var rootBackground = "mistBlue"
    var glass = "standard"
    var iconPalette = "classic"
    static let fallback = ThemeLayoutTokens()
    var isDefault: Bool { self == .fallback }
}

enum ThemeLayoutSchema {
    static let accents = ["classicBlue",
        "warmAmber", "inkGreen", "deepViolet"]
    static let rootBackgrounds = ["mistBlue",
        "warmPaper", "inkMist", "deepSpace"]
    static let glasses = ["clear",
        "standard", "frosted"]
    static let iconPalettes = ["classic",
        "warm", "inkGreen", "deepSpace"]

    /// 原始声明规范 JSON 哈希（themeL 签名段，
    /// 认 cardL 同式规范化；缺席回 nil）。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull) else {
            return nil
        }
        guard let canonical =
            BridgePluginConfigLayoutSchema
                .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(
            Data(canonical.utf8))
    }

    /// 声明有效性：对象+version 1 才算在位
    /// （详情段呈现/生效派生认此）；令牌未知
    /// 仍有效、逐字段降级，同 cardLayout。
    static func parseDeclaration(
        raw: Any?
    ) -> ThemeLayoutTokens? {
        guard let dict = raw as? [String: Any],
              (dict["version"] as? NSNumber)?
                .intValue == 1
        else { return nil }
        return resolve(raw: raw)
    }

    /// 岛面样式段（themeLayout.live，样式扩展
    /// 2027-01-01）：嵌在 themeLayout 内随
    /// themeL 签名段全量绑定，不新设签名段。
    /// 缺段时由主题令牌派生（accent/iconPalette
    /// 同档、其余缺省），存量官方四套不重签即
    /// 三面生效；段内未知词逐字段回派生值。
    static func resolveLive(
        raw: Any?,
        tokens: ThemeLayoutTokens
    ) -> LiveStyleSpec {
        var s = LiveStyleSpec()
        s.accent = tokens.accent
        s.palette = tokens.iconPalette
        guard let dict = raw as? [String: Any],
              let live = dict["live"]
                as? [String: Any]
        else { return s }
        func pick(_ key: String,
                  _ allowed: [String],
                  _ cur: String) -> String {
            let v = live[key] as? String ?? ""
            return allowed.contains(v) ? v : cur
        }
        s.tint = pick("tint", LiveStyleSpec.tints,
                      s.tint)
        s.background = pick(
            "background", LiveStyleSpec.backgrounds,
            s.background)
        s.glyph = pick("glyph",
                       LiveStyleSpec.glyphs, s.glyph)
        s.weight = pick("weight",
                        LiveStyleSpec.weights, s.weight)
        s.progress = pick(
            "progress", LiveStyleSpec.progresses,
            s.progress)
        s.textSize = pick(
            "textSize", LiveStyleSpec.textSizes,
            s.textSize)
        s.finish = pick("finish",
                        LiveStyleSpec.finishes,
                        s.finish)
        return s
    }

    /// 宽容解析单点（与 core/Web 同口径）。
    static func resolve(
        raw: Any?
    ) -> ThemeLayoutTokens {
        guard let dict = raw as? [String: Any],
              (dict["version"] as? NSNumber)?
                .intValue == 1
        else { return .fallback }
        func pick(_ key: String,
                  _ allowed: [String],
                  _ fallback: String) -> String {
            let v = dict[key] as? String ?? ""
            return allowed.contains(v) ? v : fallback
        }
        let d = ThemeLayoutTokens.fallback
        return ThemeLayoutTokens(
            accent: pick("accent", accents, d.accent),
            rootBackground: pick(
                "rootBackground", rootBackgrounds,
                d.rootBackground),
            glass: pick("glass", glasses, d.glass),
            iconPalette: pick(
                "iconPalette", iconPalettes,
                d.iconPalette))
    }
}

/// 已装主题插件选项（详情段/生效派生共用）。
struct ThemeLayoutOption: Equatable, Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let tokens: ThemeLayoutTokens
    var live: LiveStyleSpec = .fallback
}

enum ThemeLayoutSelection {
    /// 持久化键单源（双端同字面，见文件头）。
    static let key =
        "moment.themeLayout.selectedPluginId.v1"

    /// 生效单点：只认选择键所指且已装、启用、
    /// 声明有效的件；仅安装不生效，未选/停用/
    /// 卸载恒回 nil（缺省四档）。纯派生不写回：
    /// 停用回落、重新启用恢复所选。
    static func effectiveOption(
        selected: String?,
        options: [ThemeLayoutOption]
    ) -> ThemeLayoutOption? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit
    }

    static func isFallenBack(
        selected: String?,
        options: [ThemeLayoutOption]
    ) -> Bool {
        guard let selected, !selected.isEmpty
        else { return false }
        return effectiveOption(
            selected: selected,
            options: options) == nil
    }
}

/// 主题选择存储单源：键认
/// ThemeLayoutSelection.key，值 = 插件 id，
/// 缺席 = 缺省四档。不写笔记数据。effective
/// 为 T 令牌派生真源：已装表/启停/选择变更
/// 经 refresh 重派生（BridgePluginStore.
/// reload 与详情段选择同调）。
final class ThemeLayoutStore: ObservableObject {
    static let shared = ThemeLayoutStore()
    @Published private(set) var selectedId: String?
    @Published private(set) var effective =
        ThemeLayoutTokens.fallback
    /// 生效岛面样式（灵动岛/锁屏/小组件三面
    /// 同源派生；无样式插件恒内建缺省）。
    @Published private(set) var effectiveLive =
        LiveStyleSpec.fallback

    private init() {
        let raw = UserDefaults.standard
            .string(forKey: ThemeLayoutSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
    }

    func select(_ id: String?,
                installed: [BridgePluginInstalled],
                src: String = "theme-detail") {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey: ThemeLayoutSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: ThemeLayoutSelection.key)
        }
        refresh(installed: installed)
        DiagLog.shared.log(.trace,
            "SET theme-layout select="
            + (id ?? "default")
            + " src=\(src)")
    }

    /// 已装主题插件选项：只收 themeLayout
    /// 声明有效的件（停用件仍列，看得见回落）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [ThemeLayoutOption] {
        installed.compactMap { item in
            guard let tokens = ThemeLayoutSchema
                .parseDeclaration(
                    raw: item.package.manifest
                        .themeLayoutRaw)
            else { return nil }
            return ThemeLayoutOption(
                id: item.id,
                name: item.package.manifest.name,
                enabled: item.enabled,
                tokens: tokens,
                live: ThemeLayoutSchema.resolveLive(
                    raw: item.package.manifest
                        .themeLayoutRaw,
                    tokens: tokens))
        }
    }

    /// 重派生生效令牌（仅安装不生效、停用/
    /// 卸载回落缺省逐像素不变）。
    func refresh(
        installed: [BridgePluginInstalled]
    ) {
        let hit = ThemeLayoutSelection
            .effectiveOption(
                selected: selectedId,
                options: Self.options(
                    installed: installed))
        let next = hit?.tokens ?? .fallback
        if next != effective { effective = next }
        let nextLive = hit?.live ?? .fallback
        if nextLive != effectiveLive {
            effectiveLive = nextLive
            // 三面下发单点：共享钥匙串（小组件）
            // + 时间线重载 + 在飞实况重推（岛/
            // 锁屏）。恢复默认同路回内建值。
            LiveStyleChannel.publish(nextLive)
        }
    }
}

/// 宿主预置色板值（双端同值，声明不携带；
/// 缺省档逐值等于现行 T 字面）。
enum ThemePalette {
    static func accent(
        _ tokens: ThemeLayoutTokens
    ) -> (light: UInt32, dark: UInt32) {
        switch tokens.accent {
        case "warmAmber": return (0xA85B00, 0xA85B00)
        case "inkGreen": return (0x0B6E4F, 0x0B6E4F)
        case "deepViolet":
            return (0x5E5CE6, 0x5E5CE6)
        default: return (0x007AFF, 0x007AFF)
        }
    }
    static func accentFg(
        _ tokens: ThemeLayoutTokens
    ) -> (light: UInt32, dark: UInt32) {
        switch tokens.accent {
        case "warmAmber": return (0xA85B00, 0xFFB340)
        case "inkGreen": return (0x0B6E4F, 0x4ADE80)
        case "deepViolet":
            return (0x5E5CE6, 0x8E8BFF)
        default: return (0x007AFF, 0x409CFF)
        }
    }
    static func switchOn(
        _ tokens: ThemeLayoutTokens
    ) -> UInt32 {
        switch tokens.accent {
        case "warmAmber": return 0xC26D00
        case "inkGreen": return 0x0E8560
        case "deepViolet": return 0x6E6CF0
        default: return 0x2697F8
        }
    }
    static func rootBackground(
        _ tokens: ThemeLayoutTokens
    ) -> (light: UInt32, dark: UInt32) {
        switch tokens.rootBackground {
        case "warmPaper":
            return (0xF3EAD9, 0x171310)
        case "inkMist": return (0xDCE8DF, 0x0B1512)
        case "deepSpace":
            return (0xDDE1F2, 0x070812)
        default: return (0xDAE3F0, 0x000000)
        }
    }
    /// 玻璃罩层 alpha（透出档）：standard =
    /// 现行 0.60/0.543（透出 16%），clear 更
    /// 透、frosted 更实；RT 实色面不随档。
    static func glassTintAlpha(
        _ tokens: ThemeLayoutTokens
    ) -> (light: Double, dark: Double) {
        switch tokens.glass {
        case "clear": return (0.42, 0.36)
        case "frosted": return (0.76, 0.70)
        default: return (0.60, 0.543)
        }
    }
    /// 分类四色（ops/diag/create/connector）。
    static func category(
        _ tokens: ThemeLayoutTokens,
        _ slot: String
    ) -> (light: UInt32, dark: UInt32) {
        switch (tokens.iconPalette, slot) {
        case ("warm", "ops"):
            return (0x8A5A00, 0xFFB340)
        case ("warm", "diag"):
            return (0x0F766E, 0x5EEAD4)
        case ("warm", "create"):
            return (0xC2410C, 0xFB923C)
        case ("warm", "connector"):
            return (0xA16207, 0xFACC15)
        case ("inkGreen", "ops"):
            return (0x166534, 0x4ADE80)
        case ("inkGreen", "diag"):
            return (0x0F766E, 0x2DD4BF)
        case ("inkGreen", "create"):
            return (0x15803D, 0x86EFAC)
        case ("inkGreen", "connector"):
            return (0x854D0E, 0xFDE047)
        case ("deepSpace", "ops"):
            return (0x5E5CE6, 0x8E8BFF)
        case ("deepSpace", "diag"):
            return (0x0A84FF, 0x64D2FF)
        case ("deepSpace", "create"):
            return (0xBF5AF2, 0xDA8FFF)
        case ("deepSpace", "connector"):
            return (0xFF375F, 0xFF6482)
        case (_, "diag"):
            return (0x008080, 0x64D2FF)
        case (_, "create"):
            return (0xD6336C, 0xFF6482)
        case (_, "connector"):
            return (0xC93400, 0xFF9F0A)
        default: return (0x5856D6, 0x8582FF)
        }
    }
}
