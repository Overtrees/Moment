// ── 卡片样式选择核心（cardLayout v1 二期）──
// 契约真源 docs/CARD-LAYOUT.md（一期线）：manifest.cardLayout
// 纯数据声明，宿主骨架硬编码；样式选择存宿主设置、不写笔记
// 数据，无选择/停用/卸载/坏声明回默认骨架。本文件只认令牌
// 值域与回落派生，不引 UI 量（预览几何在详情段按令牌派生，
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
/// preview 子声明（插件声明预览样本，改样本/
/// 变体只发插件新版、宿主零改动）：
/// cardLayout.preview{version:1,samples:[{
/// cardType,host?,title,subtitle?,source?,
/// cover?}]}，cover∈photo/gradient/solid/none
/// （photo/gradient/solid 均呈宿主风景照封面，
/// solid 叠平台色洗、gradient/photo 原色，
/// 不用简单纯色，2026-12-30 用户裁定）；
/// 无声明/版本不符/样本全坏回宿主默认样本，
/// 坏样本逐条丢弃、未知 cover 回 gradient。
struct CardStyleDeclaration: Equatable {
    let variants: [CardStyleVariant]
    var samples: [CardStyleSample] =
        CardStyleSample.all

    static let maxVariants = 16
    static let maxSamples = 4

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
        return CardStyleDeclaration(
            variants: out,
            samples: parsePreview(dict["preview"])
                ?? CardStyleSample.all)
    }

    /// preview 样本解析：结构坏回 nil（调用方
    /// 回默认样本），逐条宽容（见声明注释）。
    private static func parsePreview(
        _ raw: Any?
    ) -> [CardStyleSample]? {
        guard let dict = raw as? [String: Any],
              let version = dict["version"]
                  as? NSNumber,
              version.intValue == 1,
              let list = dict["samples"] as? [Any]
        else { return nil }
        var out: [CardStyleSample] = []
        for item in list {
            if out.count >= maxSamples { break }
            guard let s = item as? [String: Any],
                  let cardType = s["cardType"]
                      as? String,
                  cardType == "musicCard"
                      || cardType == "link-card",
                  let title = text(s, "title", 80),
                  !title.isEmpty
            else { continue }
            out.append(CardStyleSample(
                cardType: cardType,
                host: text(s, "host", 100) ?? "",
                title: title,
                subtitle: text(s, "subtitle", 80)
                    ?? "",
                source: text(s, "source", 40)
                    ?? "",
                cover: pick(s, "cover",
                    ["photo", "gradient",
                     "solid", "none"],
                    "photo")))
        }
        return out.isEmpty ? nil : out
    }

    private static func text(
        _ s: [String: Any], _ key: String,
        _ max: Int
    ) -> String? {
        guard let v = s[key] as? String,
              v.count <= max,
              !v.contains(where: {
                  $0.unicodeScalars.contains {
                      $0.value < 0x20
                          || $0.value == 0x7f
                  }
              })
        else { return nil }
        return v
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
    /// 本提取退役（详情段不先行改 manifest/签名面，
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

/// 一个可选样式（默认骨架不入此表）。
/// enabled=false 仍入表（详情段看得见回落
/// 原因），但不可选、生效派生恒跳过。
struct CardStyleOption: Equatable, Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let declaration: CardStyleDeclaration
    /// 对比列表裸图标（语义配色、无正方形
    /// 包裹）：认插件 manifest icon 声明，
    /// 未声明回落调色板字形（宿主呈现）。
    var iconSymbol: String = ""
    var iconTint: String = ""
}

/// 横屏主从对比（2026-12-30 用户敲定）：
/// 宽屏/横屏左样式插件列表（含默认骨架
/// 行）右预览详情，点列表只换预览不写键、
/// 设为当前才写键；竖屏窄档逐个详情不变。
/// 几何令牌双端同值（Web card-style.js
/// COMPARE 同表，[438] 锁）：容器内容宽
/// ≥432 入对比（特性双列下限 2×202+28），
/// 左列窄档 190（手机横右预览约 470、
/// 样本双列）、宽档容器 ≥892 左列 300
/// （iPad 横/Web 宽，892=2×432+28）。
enum CardStyleCompare {
    static let minContainerWidth: CGFloat = 432
    static let wideContainerWidth: CGFloat = 892
    static let narrowListWidth: CGFloat = 190
    static let wideListWidth: CGFloat = 300

    /// 对比左列宽：窄档回 nil（单列逐个
    /// 详情），宽档认令牌分档。
    static func listWidth(containerW: CGFloat)
        -> CGFloat? {
        if containerW < minContainerWidth {
            return nil
        }
        return containerW >= wideContainerWidth
            ? wideListWidth : narrowListWidth
    }
}

/// 预览目标：own=当前详情插件（窄档恒此），
/// plugin=对比列表所选（只换预览不写键），
/// defaultSkeleton=默认骨架行。
enum CardStylePreviewTarget: Equatable {
    case own
    case plugin(String)
    case defaultSkeleton

    /// 目标插件 id（默认骨架回 nil）。
    func pluginId(ownerId: String) -> String? {
        switch self {
        case .own: return ownerId
        case .plugin(let id): return id
        case .defaultSkeleton: return nil
        }
    }
    var isDefault: Bool {
        self == .defaultSkeleton
    }
}

enum CardStyleSelection {
    /// 持久化键单源（双端同字面，见文件头）。
    static let key =
        "moment.cardStyle.selectedPluginId.v1"

    /// 生效样式单点：只认选择键所指且已装、
    /// 启用、声明有效的件；仅安装不生效（多件
    /// 已装未选恒默认骨架，详情提示/正文解释器/
    /// 导出三面同认此派生，不得各认首个启用件）。
    /// 选择为空/已卸载/已停用/声明失效恒回 nil
    /// （默认骨架）。纯派生不写回存储：停用回落、
    /// 重新启用自动恢复所选样式。
    static func effectiveOption(
        selected: String?,
        options: [CardStyleOption]
    ) -> CardStyleOption? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit
    }

    static func effectiveId(
        selected: String?,
        options: [CardStyleOption]
    ) -> String? {
        effectiveOption(selected: selected,
                        options: options)?.id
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

/// 预览样本：插件 preview 声明优先，无声明回
/// 宿主默认（真实元信息形态：QQ 音乐曲目与
/// 小红书笔记；副题只认作者/艺人、无作者恒空
/// 不回落平台名）。cover 认声明形态，封面为
/// 宿主占位不外链图片（预览不发网络请求）。
struct CardStyleSample: Equatable {
    let cardType: String
    let host: String
    let title: String
    let subtitle: String
    let source: String
    var cover: String = "photo"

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
