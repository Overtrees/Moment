// ── 卡片样式域名族匹配解析单点（cardLayout v1
// 二期，docs/CARD-LAYOUT-HOSTS.md）：纯数据声明
// 的 apply 命中与优先级裁定，Web JS
// plugin-host/card-layout-hosts.js / Web Rust
// card_layout_hosts.rs 同算法同向量
// （bridge/contract/card-layout-host-vectors.json）。
// 优先级：host 精确 > host 后缀族（长族优先）
// > cardType > 全局；同分认插件启用序、再认
// 变体序。无命中回 nil，消费方用默认骨架
// 逐像素不变；命中变体即使令牌全默认也生效
// （显式默认压过低优先级变体）。坏声明
// fail-safe 不扩围：apply 坏形 / hosts 全无效 /
// cardTypes 全未知 → 该变体不参选。副题口径
// 不在本模块（只认作者不回落平台名）。
import Foundation

struct CardLayoutHostMatch: Equatable {
    var plugin: Int
    var variant: Int
    /// "exact" / "suffix" / "cardType" / "global"
    var tier: String
    var layout = "top"        // top/row/compact/overlay
    var coverRatio = "2.4"    // 2.4/16:9/1:1
    var source = "tail"       // tail/badge/hidden
    var radius = "l"          // s/m/l
    var density = "regular"   // compact/regular/roomy
    var tone = "neutral"      // neutral/platform/dark
}

enum CardLayoutHosts {
    static let maxVariants = 16
    private static let tierNames =
        ["global", "cardType", "suffix", "exact"]

    /// host 规范化：小写、去 scheme/userinfo/路径/
    /// 端口/尾点/前导 *. 与 .；只认 ASCII 域名或
    /// IPv6 字面（Unicode 域名须声明 punycode，
    /// 否则该条目无效——三端同口径不做 IDNA）。
    static func normalizeHost(_ raw: String?) -> String? {
        guard let raw else { return nil }
        var s = raw.trimmingCharacters(
            in: .whitespaces).lowercased()
        if s.isEmpty { return nil }
        if let r = s.range(of: "://") {
            s = String(s[r.upperBound...])
        } else if s.hasPrefix("//") {
            s = String(s.dropFirst(2))
        } else if !s.hasPrefix("["),
                  let colon = s.firstIndex(of: ":"),
                  colon != s.startIndex,
                  !s[..<colon].contains(".") {
            // mailto:a@b 形 scheme 无 //：冒号前无点
            // 且冒号后非纯端口 → 无 host，不猜。
            let after = s[s.index(after: colon)...]
            let digits = after.prefix(
                while: { $0.isNumber && $0.isASCII })
            let portLike = !digits.isEmpty
                && (digits.count == after.count
                    || "/?#".contains(
                        after[after.index(
                            after.startIndex,
                            offsetBy: digits.count)]))
            if !portLike { return nil }
        }
        s = String(s.split(
            whereSeparator: { "/?#".contains($0) })
            .first ?? "")
        if let at = s.lastIndex(of: "@") {
            s = String(s[s.index(after: at)...])
        }
        if s.hasPrefix("*.") { s = String(s.dropFirst(2)) }
        if s.hasPrefix(".") { s = String(s.dropFirst()) }
        if s.hasPrefix("[") {
            guard let end = s.firstIndex(of: "]")
            else { return nil }
            let inner = String(
                s[s.index(after: s.startIndex)..<end])
            let ok = !inner.isEmpty
                && inner.contains(":")
                && inner.allSatisfy {
                    $0 == ":" || ($0.isASCII
                        && $0.isHexDigit) }
            return ok ? inner : nil
        }
        if s.contains("::"), s.allSatisfy({
            $0 == ":" || ($0.isASCII && $0.isHexDigit)
        }) { return s } // 裸 IPv6 声明（::1 形）
        if let colon = s.lastIndex(of: ":") {
            let port = s[s.index(after: colon)...]
            guard !port.isEmpty, port.allSatisfy({
                $0.isASCII && $0.isNumber })
            else { return nil }
            s = String(s[..<colon])
        }
        if s.hasSuffix(".") { s = String(s.dropLast()) }
        if s.isEmpty || s.count > 253 { return nil }
        let allowed = CharacterSet(
            charactersIn: "abcdefghijklmnopqrstuvwxyz"
                + "0123456789.-")
        if s.unicodeScalars.contains(where: {
            !allowed.contains($0) }) { return nil }
        for label in s.split(separator: ".",
                             omittingEmptySubsequences: false) {
            if label.isEmpty || label.count > 63
                || label.hasPrefix("-")
                || label.hasSuffix("-") { return nil }
        }
        return s
    }

    private static func pick(
        _ v: [String: Any], _ key: String,
        _ allowed: [String], _ fallback: String
    ) -> String {
        let s = v[key] as? String ?? ""
        return allowed.contains(s) ? s : fallback
    }

    /// 单变体参选判定：(tier, hostLabels,
    /// typeSpecific)，nil 不参选。tier:
    /// 3 精确 / 2 后缀族 / 1 cardType / 0 全局。
    private static func score(
        _ variant: Any, cardType: String, host: String?
    ) -> (Int, Int, Int)? {
        guard let v = variant as? [String: Any]
        else { return nil }
        var apply: [String: Any]? = nil
        if let rawApply = v["apply"],
           !(rawApply is NSNull) {
            guard let a = rawApply as? [String: Any]
            else { return nil }
            apply = a
        } else if v["apply"] is NSNull {
            return nil
        }
        var typeSpecific = 0
        if let rawTypes = apply?["cardTypes"] {
            guard let list = rawTypes as? [Any]
            else { return nil }
            let types = list.compactMap { $0 as? String }
            if !types.isEmpty {
                if !types.contains(cardType) { return nil }
                typeSpecific = 1
            }
        }
        guard let rawHosts = apply?["hosts"] else {
            return (typeSpecific, 0, typeSpecific)
        }
        guard let list = rawHosts as? [Any]
        else { return nil }
        if list.isEmpty {
            return (typeSpecific, 0, typeSpecific)
        }
        let declared = list.compactMap {
            normalizeHost($0 as? String) }
        if declared.isEmpty { return nil }
        guard let host else { return nil }
        var best: (Int, Int, Int)? = nil
        for d in declared {
            let labels = d.split(separator: ".").count
            var cand: (Int, Int, Int)? = nil
            if host == d {
                cand = (3, labels, typeSpecific)
            } else if !host.contains(":"),
                      host.hasSuffix("." + d) {
                // 后缀族认标签边界：evilqq.com 与
                // qq.com.evil.com 均不命中 qq.com。
                cand = (2, labels, typeSpecific)
            }
            if let cand, best == nil
                || (cand.0, cand.1) > (best!.0, best!.1) {
                best = cand
            }
        }
        return best
    }

    /// 解析单点：plugins 为启用序数组，元素
    /// {enabled?, cardLayout} 原始 JSON 对象
    /// （enabled 缺省 true）；url 优先、host 兜底。
    /// 无命中回 nil。
    static func resolve(
        plugins: [Any], cardType: String,
        url: String?, host: String?
    ) -> CardLayoutHostMatch? {
        let hostNorm = normalizeHost(url)
            ?? normalizeHost(host)
        var winner: ((Int, Int, Int),
                     CardLayoutHostMatch)? = nil
        for (pi, plugin) in plugins.enumerated() {
            guard let p = plugin as? [String: Any]
            else { continue }
            if let enabled = p["enabled"] as? Bool,
               !enabled { continue }
            guard let raw = p["cardLayout"]
                    as? [String: Any],
                  (raw["version"] as? NSNumber)?
                      .doubleValue == 1,
                  let variants = raw["variants"] as? [Any]
            else { continue }
            for (vi, variant) in variants
                .prefix(maxVariants).enumerated() {
                guard let s = score(variant,
                                    cardType: cardType,
                                    host: hostNorm),
                      let v = variant as? [String: Any]
                else { continue }
                // 同分不替换：先到者胜 = 插件启用序、
                // 变体序（遍历序即裁定序）。
                if let w = winner, s <= w.0 { continue }
                winner = (s, CardLayoutHostMatch(
                    plugin: pi, variant: vi,
                    tier: tierNames[s.0],
                    layout: pick(v, "layout",
                        ["top", "row", "compact",
                         "overlay"], "top"),
                    coverRatio: pick(v, "coverRatio",
                        ["2.4", "16:9", "1:1"], "2.4"),
                    source: pick(v, "source",
                        ["tail", "badge", "hidden"],
                        "tail"),
                    radius: pick(v, "radius",
                        ["s", "m", "l"], "l"),
                    density: pick(v, "density",
                        ["compact", "regular",
                         "roomy"], "regular"),
                    tone: pick(v, "tone",
                        ["neutral", "platform",
                         "dark"], "neutral")))
            }
        }
        return winner?.1
    }
}
