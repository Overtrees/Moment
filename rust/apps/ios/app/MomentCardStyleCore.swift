// ── 卡片样式选择核心（cardLayout v1 二期设置面）──
// 契约真源 docs/CARD-LAYOUT.md（一期线）：manifest.cardLayout
// 纯数据声明，宿主骨架硬编码；样式选择存宿主设置、不写笔记
// 数据，无选择/停用/卸载/坏声明回默认骨架。本文件只认令牌
// 值域与回落派生，不引 UI 量（预览几何在设置面按令牌派生，
// 一期解释器落地后预览改认解释器单点、不再自绘）。
// 选择键双端同字面单源：Web plugin-host/card-style.js
// SELECTION_KEY 逐字同值，改键须双端同改并过 [438] 锁。
import Foundation

/// 已归一的样式变体令牌（未知令牌逐字段回缺省，
/// conformance 向量 unknown-token-degrades-field）。
struct CardStyleVariant: Equatable {
    var layout: String = "top"
    var coverRatio: String = "2.4"
    var source: String = "tail"
    var radius: String = "l"
    var density: String = "regular"
    var tone: String = "neutral"
    /// apply 限定：空 = 全卡型/全域名。
    var cardTypes: [String] = []
    var hosts: [String] = []

    static let fallback = CardStyleVariant()

    func matches(cardType: String, host: String)
        -> Bool {
        if !cardTypes.isEmpty,
           !cardTypes.contains(cardType) {
            return false
        }
        if hosts.isEmpty { return true }
        let h = host.lowercased()
        return hosts.contains {
            h == $0 || h.hasSuffix("." + $0)
        }
    }
}

/// manifest.cardLayout 声明（宽容降级：版本不符/
/// 结构坏回 nil = 无样式，永不拒包不白屏）。
struct CardStyleDeclaration: Equatable {
    let variants: [CardStyleVariant]

    static let maxVariants = 16

    static func parse(raw: Any?)
        -> CardStyleDeclaration? {
        guard let dict = raw as? [String: Any],
              let version = dict["version"] as? NSNumber,
              version.intValue == 1,
              let list = dict["variants"] as? [Any],
              !list.isEmpty,
              list.count <= maxVariants
        else { return nil }
        var out: [CardStyleVariant] = []
        for item in list {
            guard let v = item as? [String: Any]
            else { return nil }
            out.append(normalize(v))
        }
        return CardStyleDeclaration(variants: out)
    }

    private static func pick(
        _ v: [String: Any], _ key: String,
        _ allowed: [String], _ fallback: String
    ) -> String {
        guard let s = v[key] as? String,
              allowed.contains(s)
        else { return fallback }
        return s
    }

    private static func normalize(
        _ v: [String: Any]
    ) -> CardStyleVariant {
        var out = CardStyleVariant()
        out.layout = pick(v, "layout",
            ["top", "row", "compact", "overlay"],
            out.layout)
        out.coverRatio = pick(v, "coverRatio",
            ["2.4", "16:9", "1:1"], out.coverRatio)
        out.source = pick(v, "source",
            ["tail", "badge", "hidden"], out.source)
        out.radius = pick(v, "radius",
            ["s", "m", "l"], out.radius)
        out.density = pick(v, "density",
            ["compact", "regular", "roomy"],
            out.density)
        out.tone = pick(v, "tone",
            ["neutral", "platform", "dark"],
            out.tone)
        if let apply = v["apply"] as? [String: Any] {
            out.cardTypes = strings(apply["cardTypes"])
                .filter {
                    $0 == "musicCard"
                        || $0 == "link-card"
                }
            out.hosts = strings(apply["hosts"])
                .map { $0.lowercased() }
                .filter { !$0.isEmpty }
        }
        return out
    }

    private static func strings(_ raw: Any?)
        -> [String] {
        (raw as? [Any])?.compactMap { $0 as? String }
            ?? []
    }

    /// 首个 apply 命中的变体；无命中回默认骨架令牌。
    func resolve(cardType: String, host: String)
        -> CardStyleVariant {
        variants.first {
            $0.matches(cardType: cardType, host: host)
        } ?? .fallback
    }

    /// 从插件包原文头部 manifest 提取 cardLayout。
    /// 一期 manifest 字段落地后改认 manifest 单点，
    /// 本提取退役（设置面不先行改 manifest/签名面，
    /// 避免与一期线同文件撞线）。
    static func extract(fromPackageSource source: String)
        -> CardStyleDeclaration? {
        let mark = "/* moment-plugin"
        guard source.hasPrefix(mark),
              let close = source.range(of: "*/")
        else { return nil }
        let header = String(
            source[source.index(
                source.startIndex,
                offsetBy: mark.count)
                ..< close.lowerBound])
        guard let start = header.firstIndex(of: "{"),
              let end = header.lastIndex(of: "}"),
              let data = String(header[start...end])
                  .data(using: .utf8),
              let obj = try? JSONSerialization
                  .jsonObject(with: data),
              let dict = obj as? [String: Any]
        else { return nil }
        return parse(raw: dict["cardLayout"])
    }
}

/// 设置面一个可选样式（默认骨架不入此表，id=nil
/// 恒在首行）。enabled=false 仍列出（用户看得见
/// 回落原因），但不可选、生效派生恒跳过。
struct CardStyleOption: Equatable, Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let declaration: CardStyleDeclaration
}

enum CardStyleSelection {
    /// 持久化键单源（双端同字面，见文件头）。
    static let key =
        "moment.cardStyle.selectedPluginId.v1"

    /// 生效样式 id：选择为空/已卸载/已停用/声明
    /// 失效恒回 nil（默认骨架）。纯派生不写回存储：
    /// 停用回落、重新启用自动恢复所选样式。
    static func effectiveId(
        selected: String?,
        options: [CardStyleOption]
    ) -> String? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit.id
    }

    /// 选择在位但未生效（停用/卸载）= 回落提示态；
    /// 未选择不提示。
    static func isFallenBack(
        selected: String?,
        options: [CardStyleOption]
    ) -> Bool {
        guard let selected, !selected.isEmpty
        else { return false }
        return effectiveId(selected: selected,
                           options: options) == nil
    }
}

/// 预览样本（真实元信息形态：QQ 音乐曲目与小红书
/// 笔记，用户样本同题；副题只认作者/艺人、样本无
/// 作者恒空不回落平台名）。封面为宿主渐变占位，
/// 不外链图片（预览不发网络请求）。
struct CardStyleSample: Equatable {
    let cardType: String
    let host: String
    let title: String
    let subtitle: String
    let source: String

    static let music = CardStyleSample(
        cardType: "musicCard", host: "y.qq.com",
        title: "Chicago", subtitle: "",
        source: "QQ音乐")
    static let link = CardStyleSample(
        cardType: "link-card",
        host: "xiaohongshu.com",
        title: "哈利波特三版对比，插画版",
        subtitle: "", source: "小红书")
    static let all = [music, link]
}
