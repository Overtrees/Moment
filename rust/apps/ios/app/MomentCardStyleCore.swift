// ── 卡片样式选择核心（cardLayout v1/v2）──
// 契约真源 docs/CARD-LAYOUT.md：manifest.cardLayout
// 纯数据声明，宿主骨架硬编码；样式选择存宿主设置、不写笔记
// 数据，无选择/停用/卸载/坏声明回默认骨架。本文件认令牌
// 值域、归一与回落派生，并持正文/预览共用几何单点
// CardLayoutGeometry（纯量派生、不引 SwiftUI，正文与
// 预览两面同认，不再各绘一份）；胶囊/圆徽章/文区组件
// 在 MomentCardLayout.swift 同认本几何。
// 选择键双端同字面单源：Web plugin-host/card-style.js
// SELECTION_KEY 逐字同值，改键须双端同改并过 [438] 锁。
import CoreFoundation
import Foundation

/// 已归一的样式变体令牌（未知令牌逐字段回缺省，
/// conformance 向量 unknown-token-degrades-field）。
/// v2 令牌（badgeStyle/badgePosition/disc/
/// coverSize/titleLines/subtitlePosition/spacing）
/// 只认 version=2 声明，v1 声明逐字兼容（v1 变体
/// 携 v2 字段恒忽略、回缺省）；未知 version 整表
/// 回默认骨架。titleLines 只认 JSON 数字 1/2/3
/// （字符串形/布尔/小数/越界逐字段回缺省 2，
/// 三面同口径）。
struct CardStyleVariant: Equatable {
    var layout: String = "top"
    var coverRatio: String = "2.4"
    var source: String = "tail"
    var radius: String = "l"
    var density: String = "regular"
    var tone: String = "neutral"
    /// 来源胶囊形态：full 全形胶囊（图标+圆点+
    /// 文本）/ compact 紧凑胶囊（同构成收内距）/
    /// textOnly 纯文本构成（无图标圆点、胶囊
    /// 底衬保对比）/ hidden 隐胶囊（文区尾行
    /// 非胶囊不受影响，全隐来源认
    /// source=hidden）。只认胶囊面
    /// （source=badge），小封面宿主封顶 compact
    /// 且隐图标圆点（装不下且避让圆徽章）。
    var badgeStyle: String = "full"
    /// 胶囊位：coverTopLeading /
    /// coverBottomLeading / tail（文区尾胶囊），
    /// 缺省 coverTopLeading。只调制
    /// source=badge 的落位，source=tail 恒
    /// 文区尾行、source=hidden 恒隐。
    var badgePosition: String = "coverTopLeading"
    /// 封面圆徽章开关 on/off（缺省 off，
    /// 与 docs/向量/Web/core 同表）。正文
    /// 只认 v2 disc:on（v1/默认骨架正文
    /// 逐像素不变、无圆徽章），预览 v1
    /// 恒显保逐像素、v2 认 disc:on。
    var disc: String = "off"
    /// 封面档 s/m/l（缺省 m 现值）：row 认
    /// 缩略宽档（正文 64/96/128、预览
    /// 48/64/80），顶图/叠字认整宽比例缩放
    /// （s 比例×1.25 矮封面、l ×0.8 高封面，
    /// 与 Web --cl-ratio-eff 同表）。
    var coverSize: String = "m"
    /// 标题行数上限 1/2/3（缺省 2 现值）。
    var titleLines: Int = 2
    /// 副题位 belowTitle/aboveTitle/hidden
    /// （缺省 belowTitle 现值；hidden 整行
    /// 不渲染、行高塌陷同副题缺失）。
    var subtitlePosition: String = "belowTitle"
    /// 卡内元素间距档 compact/regular/roomy
    /// （缺省 regular 现值）：认标题/副题/
    /// 来源/封面-文区/row 封面-文区间距；
    /// density 只认体垫（padH/padB），两令牌
    /// 分工不重叠。
    var spacing: String = "regular"
    /// 声明版本（1/2；默认骨架认 1）。
    var version: Int = 1
    /// apply 限定：空 = 全卡型/全域名。
    var cardTypes: [String] = []
    var hosts: [String] = []

    static let fallback = CardStyleVariant()

    var ratioValue: CGFloat {
        switch coverRatio {
        case "16:9": return 16.0 / 9.0
        case "1:1": return 1
        default: return 2.4
        }
    }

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

    /// 声明版本门：只认 1/2，未知 version
    /// 整表回默认（nil/空表由调用面认）。
    static func declarationVersion(raw: Any?)
        -> Int? {
        guard let dict = raw as? [String: Any],
              let version = dict["version"]
                  as? NSNumber,
              CFGetTypeID(version as CFTypeRef)
                  != CFBooleanGetTypeID(),
              version.doubleValue
                  == Double(version.intValue),
              version.intValue == 1
                  || version.intValue == 2
        else { return nil }
        return version.intValue
    }

    static func parse(raw: Any?)
        -> CardStyleDeclaration? {
        guard let dict = raw as? [String: Any],
              let version = declarationVersion(
                  raw: raw),
              let list = dict["variants"] as? [Any],
              !list.isEmpty,
              list.count <= maxVariants
        else { return nil }
        var out: [CardStyleVariant] = []
        for item in list {
            guard let v = item as? [String: Any]
            else { return nil }
            out.append(normalize(v, version: version))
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

    /// 变体归一单点（正文解释器与预览声明
    /// 同认，不再各持一份 pick 表）：未知令牌
    /// 逐字段回缺省；v2 字段只认 version=2。
    /// apply.cardTypes 保留原文（未知卡型限定
    /// 恒不命中、不得过滤成空=全卡型）；hosts
    /// 小写化、空串剔除（域名族后缀匹配）。
    static func normalize(
        _ v: [String: Any], version: Int
    ) -> CardStyleVariant {
        var out = CardStyleVariant()
        out.version = version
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
        if version == 2 {
            out.badgeStyle = pick(v, "badgeStyle",
                ["full", "compact", "textOnly",
                 "hidden"], out.badgeStyle)
            out.badgePosition = pick(
                v, "badgePosition",
                ["coverTopLeading",
                 "coverBottomLeading", "tail"],
                out.badgePosition)
            out.disc = pick(v, "disc",
                ["on", "off"], out.disc)
            out.coverSize = pick(v, "coverSize",
                ["s", "m", "l"], out.coverSize)
            out.titleLines = titleLines(v)
            out.subtitlePosition = pick(
                v, "subtitlePosition",
                ["belowTitle", "aboveTitle",
                 "hidden"], out.subtitlePosition)
            out.spacing = pick(v, "spacing",
                ["compact", "regular", "roomy"],
                out.spacing)
        }
        if let apply = v["apply"] as? [String: Any] {
            out.cardTypes = strings(
                apply["cardTypes"])
                .filter { !$0.isEmpty }
            out.hosts = strings(apply["hosts"])
                .map { $0.lowercased() }
                .filter { !$0.isEmpty }
        }
        return out
    }

    /// titleLines 只认 JSON 数字整数 1/2/3：
    /// 字符串形/布尔/小数/越界回缺省 2。
    private static func titleLines(
        _ v: [String: Any]
    ) -> Int {
        guard let n = v["titleLines"] as? NSNumber,
              CFGetTypeID(n as CFTypeRef)
                  != CFBooleanGetTypeID(),
              n.doubleValue == Double(n.intValue),
              (1...3).contains(n.intValue)
        else { return 2 }
        return n.intValue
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

// ── 正文/预览共用几何单点（cardLayout v2）──
// 两面只供面别（body/preview）与封面实测尺寸，
// 圆角/体垫/元素间距/封面档/胶囊形态与落位/
// 圆徽章尺寸与避让全认本派生，不再各持一份。
// 宿主不变量在此收口：不重叠（胶囊避让圆徽章、
// 圆徽章让位胶囊、overlay 底部胶囊强制顶部避
// 文区）、单行截断（胶囊宽上限认封面实测宽）、
// 对比度下限（胶囊恒白字深底、形态只改构成
// 不改色）、命中区（整卡点按、胶囊/圆徽章
// 不自成目标）、无障碍（圆徽章装饰隐藏、
// 来源文本恒可读）。

/// 呈现面别：只影响 row 封面档位基准与
/// 圆徽章门（预览 v1 恒显/正文认 v2
/// disc:on，见 disc 令牌注）。
enum CardLayoutFace: Equatable {
    case body
    case preview
}

/// 来源落位派生：hidden 不显 / tailRow 文区
/// 尾行（source=tail 现行形态）/ tailCapsule
/// 文区尾胶囊 / coverCapsule 封面胶囊。
enum CardSourcePlacement: Equatable {
    case hidden
    case tailRow
    case tailCapsule
    case coverCapsule
}

struct CardLayoutGeometry: Equatable {
    let variant: CardStyleVariant
    let face: CardLayoutFace

    init(_ variant: CardStyleVariant,
         face: CardLayoutFace) {
        self.variant = variant
        self.face = face
    }

    // 圆角档（值认 Radius.mdImage/cardS/cardL，
    // [453] 与 MomentTokens 对账防漂移）。
    var radius: CGFloat {
        switch variant.radius {
        case "s": return 10
        case "m": return 22
        default: return 32
        }
    }
    /// row 缩略封面圆角（认 Radius.mdImage）。
    var rowCoverRadius: CGFloat { 10 }

    // 体垫（density 认）：横垫/底垫。
    var padH: CGFloat {
        switch variant.density {
        case "compact": return 10
        case "roomy": return 18
        default: return 14
        }
    }
    var padB: CGFloat {
        switch variant.density {
        case "compact": return 8
        case "roomy": return 16
        default: return 12
        }
    }
    /// row 卡四边垫认 padH（正文现值）。
    var rowPad: CGFloat { padH }
    /// compact 卡顶垫（正文现值恒 10）。
    var compactTopPad: CGFloat { 10 }

    // 元素间距（spacing 认，regular=现值）。
    var gapTitleSubtitle: CGFloat {
        switch variant.spacing {
        case "compact": return 2
        case "roomy": return 5
        default: return 3
        }
    }
    var gapSubtitleSource: CGFloat {
        switch variant.spacing {
        case "compact": return 3
        case "roomy": return 6
        default: return 4
        }
    }
    /// 无副题标题→来源距（regular 7 现值，
    /// 避免来源贴标题）。
    var gapTitleSource: CGFloat {
        switch variant.spacing {
        case "compact": return 5
        case "roomy": return 9
        default: return 7
        }
    }
    /// row 封面↔文区间距（regular 12 现值）。
    var rowGap: CGFloat {
        switch variant.spacing {
        case "compact": return 8
        case "roomy": return 16
        default: return 12
        }
    }
    /// top 封面→文区上距：有封面且副题可见
    /// 认小档（regular 6 现值），其余认大档
    /// （regular 10 现值，无副题与下距协调）。
    func coverTextGap(hasCover: Bool,
                      subtitleVisible: Bool)
        -> CGFloat {
        if hasCover && subtitleVisible {
            switch variant.spacing {
            case "compact": return 4
            case "roomy": return 8
            default: return 6
            }
        }
        switch variant.spacing {
        case "compact": return 8
        case "roomy": return 12
        default: return 10
        }
    }

    /// row 缩略封面宽档：m=现值（正文 96/
    /// 预览 64），s/l 宿主档位（正文与 Web
    /// editor 同值 64/128，预览 48/80）。
    var rowCoverWidth: CGFloat {
        switch (face, variant.coverSize) {
        case (.body, "s"): return 64
        case (.body, "l"): return 128
        case (.preview, "s"): return 48
        case (.preview, "l"): return 80
        case (.body, _): return 96
        case (.preview, _): return 64
        }
    }
    /// row 封面高认宽/比例（两面同式，预览
    /// 不再恒方图与正文分叉）。
    var rowCoverHeight: CGFloat {
        rowCoverWidth / variant.ratioValue
    }
    /// 顶图/叠字封面有效比例：coverSize 缩放
    /// （s×1.25/l×0.8，m 不变），row 不认
    /// 本缩放（宽档已表尺寸）。
    var coverRatioEffective: CGFloat {
        switch variant.coverSize {
        case "s": return variant.ratioValue * 1.25
        case "l": return variant.ratioValue * 0.8
        default: return variant.ratioValue
        }
    }

    /// 副题行数上限（正文现值 2，两面同认）。
    var subtitleLines: Int { 2 }
    /// 副题可见：非空且未被 subtitlePosition
    /// 隐藏；不可见整行不渲染、行高塌陷。
    func subtitleVisible(_ subtitle: String)
        -> Bool {
        !subtitle.isEmpty
            && variant.subtitlePosition != "hidden"
    }

    /// 来源落位（不认封面在位）：source=hidden
    /// 恒隐；source=tail 恒尾行（badgeStyle=
    /// hidden 只隐胶囊、不隐尾行）；source=
    /// badge 且 badgeStyle=hidden 隐胶囊；
    /// badgePosition=tail 认尾胶囊，其余封面
    /// 胶囊。
    var sourcePlacement: CardSourcePlacement {
        switch variant.source {
        case "hidden":
            return .hidden
        case "badge":
            if variant.badgeStyle == "hidden" {
                return .hidden
            }
            return variant.badgePosition == "tail"
                ? .tailCapsule : .coverCapsule
        default:
            return .tailRow
        }
    }
    /// 来源落位（认封面在位）：封面胶囊无封面
    /// （compact/封面缺失）不渲染（v1 现行），
    /// 尾胶囊/尾行不受封面影响。
    func sourcePlacement(hasCover: Bool)
        -> CardSourcePlacement {
        let p = sourcePlacement
        return p == .coverCapsule && !hasCover
            ? .hidden : p
    }
    /// 封面胶囊是否贴底：overlay 文区在底，
    /// 底部胶囊强制顶部避文区（不重叠）。
    var badgeBottom: Bool {
        variant.badgePosition == "coverBottomLeading"
            && variant.layout != "overlay"
    }

    /// 胶囊有效形态：小封面（宽 <160，含 row
    /// 全档）宿主封顶 compact（全形装不下长
    /// 来源名且须避让圆徽章，认小封面现行
    /// 紧凑档）；尾胶囊无封顶。
    func badgeStyle(coverWidth: CGFloat?)
        -> String {
        if let coverWidth, coverWidth < 160 {
            return "compact"
        }
        return variant.badgeStyle
    }
    /// 胶囊图标圆点构成：full/compact 显，
    /// textOnly 隐；小封面恒隐（圆徽章已表
    /// 类型、不重复且避让，宿主不变量）。
    func badgeShowsIcon(coverWidth: CGFloat?)
        -> Bool {
        if let coverWidth, coverWidth < 160 {
            return false
        }
        let style = badgeStyle(
            coverWidth: coverWidth)
        return style == "full" || style == "compact"
    }
    /// 胶囊定高：compact 22（行 14+上下各 4），
    /// full/textOnly 24（上下各 5）。
    func badgeHeight(style: String) -> CGFloat {
        style == "compact" ? 22 : 24
    }
    /// 胶囊左右内距：compact 7（小封面现值），
    /// full/textOnly 10。
    func badgePadH(style: String) -> CGFloat {
        style == "compact" ? 7 : 10
    }
    /// 胶囊封面边距：小封面 4、大封面 8
    /// （预览 64/正文 96 与大封面现值）。
    func badgeInset(coverWidth: CGFloat)
        -> CGFloat {
        coverWidth < 80 ? 4 : 8
    }
    /// 胶囊纵向边距：认边距档且不溢出封面
    /// （矮封面居中收边距，胶囊恒在封面内）。
    func badgeVerticalInset(coverWidth: CGFloat,
                            coverHeight: CGFloat)
        -> CGFloat {
        let h = badgeHeight(
            style: badgeStyle(
                coverWidth: coverWidth))
        return min(badgeInset(coverWidth: coverWidth),
                   max(2, (coverHeight - h) / 2))
    }

    /// 圆徽章请求态：预览 v1 恒显（保预览
    /// 逐像素，disc 缺省 off 不关它），其余
    /// 只认 v2 disc:on（正文 v1/默认骨架与
    /// v2 未声明 disc 恒隐，保正文逐像素）。
    var discRequested: Bool {
        (face == .preview
            && variant.version < 2)
            || (variant.version >= 2
                && variant.disc == "on")
    }
    /// 圆徽章贴底：row 小封面左下（避顶部
    /// 胶囊），其余左上（预览现值）。
    var discBottom: Bool { variant.layout == "row" }
    var discInset: CGFloat {
        variant.layout == "row" ? 5 : 10
    }
    /// 圆徽章直径：row 认 28 且不超封面短边
    /// 44%，大封面 clamp(36, 封面宽 16%, 56)
    /// （预览现值）。
    func discDiameter(coverWidth: CGFloat,
                      coverHeight: CGFloat)
        -> CGFloat {
        if variant.layout == "row" {
            return min(28, min(coverWidth,
                               coverHeight) * 0.44)
        }
        return min(max(coverWidth * 0.16, 36), 56)
    }
    /// 圆徽章可见：请求态且封面在位、尺寸够，
    /// 且与封面胶囊不重叠——同侧须横向留够
    /// 胶囊最小宽 40，异侧须纵向分离；不够
    /// 时装饰圆徽章让位来源胶囊（不重叠
    /// 不变量优先于 disc=on）。
    func discVisible(coverWidth: CGFloat,
                     coverHeight: CGFloat,
                     hasCover: Bool) -> Bool {
        guard discRequested, hasCover,
              coverWidth >= 44, coverHeight >= 36
        else { return false }
        let d = discDiameter(
            coverWidth: coverWidth,
            coverHeight: coverHeight)
        guard d >= 16 else { return false }
        guard sourcePlacement(hasCover: true)
                == .coverCapsule
        else { return true }
        let inset = badgeInset(
            coverWidth: coverWidth)
        if discBottom == badgeBottom {
            return discInset + d + 6 + 40 + inset
                <= coverWidth
        }
        let bh = badgeHeight(
            style: badgeStyle(
                coverWidth: coverWidth))
        return discInset + d + 4 + inset + bh
            <= coverHeight
    }
    /// 胶囊左距：与圆徽章同角时右移避让
    /// （圆徽章边距+直径+6），否则认边距档。
    func badgeLeadingInset(coverWidth: CGFloat,
                           coverHeight: CGFloat)
        -> CGFloat {
        if discVisible(coverWidth: coverWidth,
                       coverHeight: coverHeight,
                       hasCover: true),
           discBottom == badgeBottom {
            return discInset
                + discDiameter(
                    coverWidth: coverWidth,
                    coverHeight: coverHeight) + 6
        }
        return badgeInset(coverWidth: coverWidth)
    }
    /// 胶囊宽上限：封面宽减左距与右距，单行
    /// 截断不溢出、不挤压圆徽章。
    func badgeMaxWidth(coverWidth: CGFloat,
                       coverHeight: CGFloat)
        -> CGFloat {
        max(coverWidth
            - badgeLeadingInset(
                coverWidth: coverWidth,
                coverHeight: coverHeight)
            - badgeInset(coverWidth: coverWidth),
            0)
    }
}
