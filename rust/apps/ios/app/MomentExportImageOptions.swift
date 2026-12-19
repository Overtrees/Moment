// ── 导出图片压缩选项（线 AS）：档位/格式偏好
// 单源——UserDefaults 持久化（缺省关），导出
// 时以 JSON 注入 core 单点（FFI optionsJson
// 同形 {"tier":"off|high|compact","format":
// "jpeg|webp"}）。PDF 路径不消费本偏好（恒
// 原图保真，面板文案明示仅 MD/HTML）。
import Foundation

enum ExportImageTier: String, CaseIterable {
    case off
    case high
    case compact

    var labelKey: String {
        switch self {
        case .off: return "export.compress_off"
        case .high: return "export.compress_high"
        case .compact: return "export.compress_compact"
        }
    }

    var detailKey: String {
        switch self {
        case .off: return "export.compress_off_detail"
        case .high: return "export.compress_high_detail"
        case .compact: return "export.compress_compact_detail"
        }
    }

    /// 档位默认格式（与 core default_format 同
    /// 口径）：高保真 WebP、体积优先 JPEG。
    var defaultFormat: ExportImageFormat {
        self == .high ? .webp : .jpeg
    }
}

enum ExportImageFormat: String, CaseIterable {
    case jpeg
    case webp

    var label: String {
        self == .jpeg ? "JPEG" : "WebP"
    }
}

enum ExportImagePrefs {
    private static let tierKey = "exportImageTier"
    private static let formatKey = "exportImageFormat"

    static var tier: ExportImageTier {
        get {
            ExportImageTier(
                rawValue: UserDefaults.standard
                    .string(forKey: tierKey) ?? "off") ?? .off
        }
        set {
            UserDefaults.standard.set(
                newValue.rawValue, forKey: tierKey)
        }
    }

    static var format: ExportImageFormat {
        get {
            ExportImageFormat(
                rawValue: UserDefaults.standard
                    .string(forKey: formatKey) ?? "jpeg") ?? .jpeg
        }
        set {
            UserDefaults.standard.set(
                newValue.rawValue, forKey: formatKey)
        }
    }

    /// 档位切换：格式随档位默认（用户随后可改）。
    static func setTier(_ tier: ExportImageTier) {
        self.tier = tier
        format = tier.defaultFormat
    }

    static var json: String {
        "{\"tier\":\"\(tier.rawValue)\","
            + "\"format\":\"\(format.rawValue)\"}"
    }

    /// 决策行面（Diag）：tier/format 明示。
    static var diagFace: String {
        "tier=\(tier.rawValue) format=\(format.rawValue)"
    }
}
