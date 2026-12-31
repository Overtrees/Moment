// ── 卡片骨架插件样式 iOS 解释器（cardLayout v1，
// docs/CARD-LAYOUT.md）：manifest 纯数据声明、宿主
// 认令牌渲染；未知令牌逐字段降级默认骨架、永不拒
// 包不白屏。无声明 = 现行默认逐像素不变。
import Foundation

struct CardLayoutTokens: Equatable {
    var layout = "top"        // top/row/compact/overlay
    var coverRatio = "2.4"    // 2.4/16:9/1:1
    var source = "tail"       // tail/badge/hidden
    var radius = "l"          // s/m/l
    var density = "regular"   // compact/regular/roomy
    var tone = "neutral"      // neutral/platform/dark

    static let `default` = CardLayoutTokens()

    var ratioValue: CGFloat {
        switch coverRatio {
        case "16:9": return 16.0 / 9.0
        case "1:1": return 1
        default: return 2.4
        }
    }
}

enum CardLayoutSchema {
    static let layouts = ["top", "row", "compact", "overlay"]
    static let ratios = ["2.4", "16:9", "1:1"]
    static let sources = ["tail", "badge", "hidden"]
    static let radii = ["s", "m", "l"]
    static let densities = ["compact", "regular", "roomy"]
    static let tones = ["neutral", "platform", "dark"]
    static let cardTypes = ["musicCard", "link-card"]
    static let maxVariants = 16

    /// 原始声明规范 JSON 哈希（cardL 签名段，认
    /// configLayout 同式规范化；缺席回 nil）。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull) else { return nil }
        guard let canonical =
            BridgePluginConfigLayoutSchema
                .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(Data(canonical.utf8))
    }

    /// 解析单插件声明为变体表（坏形回空表=默认）。
    static func variants(
        raw: Any?
    ) -> [[String: Any]] {
        guard let dict = raw as? [String: Any],
              (dict["version"] as? NSNumber)?.intValue == 1,
              let list = dict["variants"] as? [Any]
        else { return [] }
        return list.prefix(maxVariants)
            .compactMap { $0 as? [String: Any] }
    }

    private static func pick(
        _ v: [String: Any], _ key: String,
        _ allowed: [String], _ fallback: String
    ) -> String {
        let s = v[key] as? String ?? ""
        return allowed.contains(s) ? s : fallback
    }

    /// 令牌解析单点：首个 apply 命中的变体生效
    /// （cardTypes 空=全卡型、hosts 空=全域名，
    /// host 认后缀族）；无命中回默认骨架。
    static func resolve(
        raw: Any?, cardType: String, host: String
    ) -> CardLayoutTokens {
        for v in variants(raw: raw) {
            let apply = v["apply"] as? [String: Any] ?? [:]
            let types = (apply["cardTypes"] as? [Any])?
                .compactMap { $0 as? String } ?? []
            if !types.isEmpty,
               !types.contains(cardType) { continue }
            let hosts = (apply["hosts"] as? [Any])?
                .compactMap { $0 as? String } ?? []
            if !hosts.isEmpty, !hosts.contains(where: {
                host == $0 || host.hasSuffix("." + $0)
            }) { continue }
            let d = CardLayoutTokens.default
            return CardLayoutTokens(
                layout: pick(v, "layout", layouts, d.layout),
                coverRatio: pick(v, "coverRatio", ratios, d.coverRatio),
                source: pick(v, "source", sources, d.source),
                radius: pick(v, "radius", radii, d.radius),
                density: pick(v, "density", densities, d.density),
                tone: pick(v, "tone", tones, d.tone))
        }
        return .default
    }

    /// 实际生效声明单点：只认选择键所指件
    /// （CardStyleStore.effectiveInstalled，与
    /// 详情提示同派生）；仅安装多件未选恒默认
    /// 骨架，所选件不命中本卡亦回默认、不落到
    /// 其他已装件。
    @MainActor
    static func active(
        cardType: String, host: String
    ) -> CardLayoutTokens {
        guard let item = CardStyleStore.shared
            .effectiveInstalled(
                installed: BridgePluginStore
                    .shared.installed),
              let raw = item.package.manifest
                .cardLayoutRaw
        else { return .default }
        return resolve(raw: raw,
                       cardType: cardType,
                       host: host)
    }
}
