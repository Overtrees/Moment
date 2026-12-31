// ── 卡片骨架插件样式 iOS 解释器与共用组件
// （cardLayout v1/v2，docs/CARD-LAYOUT.md）：
// manifest 纯数据声明、宿主认令牌渲染；未知
// 令牌逐字段降级默认骨架、未知 version 整表
// 默认，永不拒包不白屏。无声明 = 现行默认逐
// 像素不变。令牌归一与几何认
// MomentCardStyleCore 单点（正文解释器与
// 预览声明同认），本文件持正文/预览共用
// 胶囊/圆徽章/文区组件，两面不再各绘一份。
import Combine
import Foundation
import SwiftUI

enum CardLayoutSchema {
    static let maxVariants = 16

    /// 原始声明规范 JSON 哈希（cardL 签名段，认
    /// configLayout 同式规范化；缺席回 nil）。
    /// 签名绑定全量原文含 v2/未知字段，不认
    /// 归一结果。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull) else { return nil }
        guard let canonical =
            BridgePluginConfigLayoutSchema
                .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(Data(canonical.utf8))
    }

    /// 解析单插件声明为变体表（坏形/未知
    /// version 回空表=默认骨架）。表级策略
    /// 渲染宽容：超限截断、非对象条目丢弃
    /// （入列严格认 CardStyleDeclaration.parse，
    /// 两面策略分工、令牌归一同点）。
    static func variants(
        raw: Any?
    ) -> [CardStyleVariant] {
        guard let dict = raw as? [String: Any],
              let version = CardStyleDeclaration
                  .declarationVersion(raw: raw),
              let list = dict["variants"] as? [Any]
        else { return [] }
        return list.prefix(maxVariants)
            .compactMap { $0 as? [String: Any] }
            .map {
                CardStyleDeclaration.normalize(
                    $0, version: version)
            }
    }

    /// 令牌解析单点：首个 apply 命中的变体生效
    /// （cardTypes 空=全卡型、hosts 空=全域名，
    /// host 认小写后缀族）；无命中回默认骨架。
    static func resolve(
        raw: Any?, cardType: String, host: String
    ) -> CardStyleVariant {
        variants(raw: raw).first {
            $0.matches(cardType: cardType, host: host)
        } ?? .fallback
    }

    /// 实际生效声明单点：只认选择键所指件
    /// （CardStyleStore.effectiveInstalled，与
    /// 详情提示同派生）；仅安装多件未选恒默认
    /// 骨架，所选件不命中本卡亦回默认、不落到
    /// 其他已装件。
    @MainActor
    static func active(
        cardType: String, host: String
    ) -> CardStyleVariant {
        guard let item = CardStyleStore.shared
            .effectiveInstalled(
                installed: BridgePluginStore
                    .shared.installed),
              let raw = item.package.manifest
                .cardLayoutRaw
        else { return .fallback }
        return resolve(raw: raw,
                       cardType: cardType,
                       host: host)
    }
}

/// 来源胶囊共用组件（正文封面/尾胶囊与预览
/// 同认）：形态认几何有效档（小封面封顶
/// textOnly），宽度随来源文本自适应不撑满，
/// 前景恒白、底衬深玻璃 0.55+白描边+投影
/// （对比度下限，形态只改构成不改色），文本
/// 单行截断、宽上限认封面实测宽（尾胶囊认
/// 文区宽）。内距定高认几何（compact 22/
/// 其余 24），图标定宽 14、间距 4 三面同值。
struct CardSourceBadgeView: View {
    let geometry: CardLayoutGeometry
    /// 封面实测尺寸（尾胶囊回 nil 无封顶）。
    let coverSize: CGSize?
    let text: String
    let icon: String
    let textSize: CGFloat
    let iconSize: CGFloat

    private var style: String {
        geometry.badgeStyle(
            coverWidth: coverSize?.width)
    }

    var body: some View {
        HStack(spacing: 4) {
            if geometry.badgeShowsIcon(
                coverWidth: coverSize?.width) {
                Image(systemName: icon)
                    .font(FontFactory.font(
                        size: iconSize,
                        weight: .bold))
                    .frame(width: 14, height: 14)
                    .accessibilityHidden(true)
            }
            if geometry.badgeShowsIcon(
                coverWidth: coverSize?.width) {
                Circle()
                    .fill(.white.opacity(0.6))
                    .frame(width: 3, height: 3)
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(FontFactory.font(
                    size: textSize,
                    weight: .bold))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(height: 14)
        }
        .foregroundStyle(T.onAccent)
        .padding(.horizontal,
                 geometry.badgePadH(style: style))
        .padding(.vertical,
                 style == "compact" ? 4 : 5)
        .background(.black.opacity(0.55),
                    in: Capsule())
        .overlay(Capsule().strokeBorder(
            .white.opacity(0.18), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.18),
                radius: 5, y: 2)
        .frame(maxWidth: coverSize.map {
            geometry.badgeMaxWidth(
                coverWidth: $0.width,
                coverHeight: $0.height)
        } ?? .infinity, alignment: .leading)
    }
}

/// 封面叠层共用组件：圆徽章与来源胶囊认
/// 几何落位/避让同绘（正文与预览同认，不再
/// 各持一份坐标）。圆徽章认系统玻璃圆面
/// glassCircleBadge、图标 T.textMain 随深浅
/// 翻转（对比认徽章不认照片亮部），装饰性
/// 无障碍隐藏；叠层不自成命中目标，整卡
/// 点按穿透（命中区不变量）。
struct CardCoverOverlayView: View {
    let geometry: CardLayoutGeometry
    let sourceText: String
    let sourceIcon: String
    let discIcon: String
    let badgeTextSize: CGFloat
    let badgeIconSize: CGFloat

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                if geometry.discVisible(
                    coverWidth: w, coverHeight: h,
                    hasCover: true) {
                    let d = geometry.discDiameter(
                        coverWidth: w, coverHeight: h)
                    Image(systemName: discIcon)
                        .font(FontFactory.font(
                            size: d / 2,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .frame(width: d, height: d)
                        .glassCircleBadge()
                        .shadow(color: .black
                                    .opacity(0.18),
                                radius: 5, y: 3)
                        .accessibilityHidden(true)
                        .padding(geometry.discInset)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity,
                            alignment: geometry
                                .discBottom
                                ? .bottomLeading
                                : .topLeading)
                }
                if geometry.sourcePlacement(
                    hasCover: true) == .coverCapsule {
                    CardSourceBadgeView(
                        geometry: geometry,
                        coverSize: geo.size,
                        text: sourceText,
                        icon: sourceIcon,
                        textSize: badgeTextSize,
                        iconSize: badgeIconSize)
                        .padding(.leading, geometry
                            .badgeLeadingInset(
                                coverWidth: w,
                                coverHeight: h))
                        .padding(.vertical, geometry
                            .badgeVerticalInset(
                                coverWidth: w,
                                coverHeight: h))
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity,
                            alignment: geometry
                                .badgeBottom
                                ? .bottomLeading
                                : .topLeading)
                }
            }
            .frame(width: w, height: h)
        }
        .allowsHitTesting(false)
    }
}

/// 卡文区共用组件（标题/副题/来源尾行或尾
/// 胶囊）：行数/副题位/元素间距/来源落位全
/// 认几何，字号由面别供缩放值（正文
/// ScaledMetric/预览 scaledSize 同档），色认
/// onDark 与 tone 派生单点。副题只认作者、
/// 不可见整行不渲染行高塌陷（调用方已去
/// 平台名副题，几何再认 subtitlePosition）。
struct CardTextBlockView: View {
    let geometry: CardLayoutGeometry
    let title: String
    let subtitle: String
    let sourceText: String
    let sourceIcon: String
    let onDark: Bool
    let titleSize: CGFloat
    let subtitleSize: CGFloat
    let sourceTextSize: CGFloat
    let sourceIconSize: CGFloat

    private var subtitleVisible: Bool {
        geometry.subtitleVisible(subtitle)
    }
    private var sourceGap: CGFloat {
        subtitleVisible
            ? geometry.gapSubtitleSource
            : geometry.gapTitleSource
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if subtitleVisible,
               geometry.variant.subtitlePosition
                   == "aboveTitle" {
                subtitleView
                titleView.padding(
                    .top, geometry.gapTitleSubtitle)
            } else {
                titleView
                if subtitleVisible {
                    subtitleView.padding(
                        .top,
                        geometry.gapTitleSubtitle)
                }
            }
            switch geometry.sourcePlacement {
            case .tailRow:
                sourceRow.padding(.top, sourceGap)
            case .tailCapsule:
                CardSourceBadgeView(
                    geometry: geometry,
                    coverSize: nil,
                    text: sourceText,
                    icon: sourceIcon,
                    textSize: sourceTextSize,
                    iconSize: sourceIconSize)
                    .padding(.top, sourceGap)
            case .hidden, .coverCapsule:
                EmptyView()
            }
        }
    }

    private var titleView: some View {
        Text(title)
            .font(FontFactory.font(
                size: titleSize, weight: .bold))
            .foregroundStyle(
                onDark ? T.onAccent : T.textMain)
            .lineSpacing(titleSize * 0.4)
            .lineLimit(geometry.variant.titleLines)
            .truncationMode(.tail)
    }

    private var subtitleView: some View {
        Text(subtitle)
            .font(FontFactory.font(
                size: subtitleSize,
                weight: .regular))
            .foregroundStyle(onDark
                ? T.onAccent.opacity(0.8)
                : T.textSecondary)
            .lineSpacing(subtitleSize * 0.3)
            .lineLimit(geometry.subtitleLines)
            .truncationMode(.tail)
    }

    private var sourceRow: some View {
        HStack(spacing: 5) {
            Image(systemName: sourceIcon)
                .font(FontFactory.font(
                    size: sourceIconSize,
                    weight: .regular))
                .accessibilityHidden(true)
            Circle()
                .fill(T.textSecondary.opacity(0.4))
                .frame(width: 3, height: 3)
                .accessibilityHidden(true)
            Text(sourceText)
                .font(FontFactory.font(
                    size: sourceTextSize,
                    weight: .regular))
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 0)
        }
        .foregroundStyle(onDark
            ? T.onAccent.opacity(0.8)
            : (geometry.variant.tone == "platform"
               ? T.accent : T.textSecondary))
    }
}

// ── 首页笔记卡样式（noteCardLayout v1，
// docs/NOTE-CARD-LAYOUT.md）──
// 照 cardLayout 纯数据声明、宿主骨架硬
// 编码：manifest.noteCardLayout 单样式
// 无变体表，令牌 radius/density/
// coverRatio/meta/titleLines/pinPosition。
// 缺省全贴现行卡面（radius l/density
// regular/coverRatio 16:9/meta show/
// pinPosition leading，titleLines 0=面别
// 现行行卡 1/方文卡 3/方图卡 1），无声明/
// 未选/停用/卸载/坏声明回默认骨架逐像素
// 不变。选择键宿主存（双端同字面，Web
// note-card-style.js SELECTION_KEY 逐字
// 同值，锁 [456]）。滚动零解析：生效样式
// 由 NoteCardStyleStore 缓存为值，解析只
// 在已装集/选择变更时跑，卡面只读缓存值。

struct NoteCardStyle: Equatable {
    var radius: String = "l"
    var density: String = "regular"
    var coverRatio: String = "16:9"
    var meta: String = "show"
    /// 0 = 面别现行，声明 1|2|3 才统一。
    var titleLines: Int = 0
    var pinPosition: String = "leading"

    static let fallback = NoteCardStyle()

    var metaVisible: Bool { meta != "hidden" }
    var coverRatioValue: CGFloat {
        switch coverRatio {
        case "2.4": return 2.4
        case "1:1": return 1
        default: return 16.0 / 9.0
        }
    }
    func titleLines(faceDefault: Int) -> Int {
        titleLines == 0 ? faceDefault : titleLines
    }
    // 半径面别映射（Web base.css ncl 同表）：
    // 行卡 s10/m22/l32（l=Radius.cardL 现行），
    // 方卡 s12/m20/l26（l=Radius.grid 现行）。
    var rowRadius: CGFloat {
        switch radius {
        case "s": return 10
        case "m": return 22
        default: return 32
        }
    }
    var squareRadius: CGFloat {
        switch radius {
        case "s": return 12
        case "m": return 20
        default: return 26
        }
    }
    // 密度垫（regular=现行逐值，Web 同表）。
    var rowTextPadH: CGFloat {
        switch density {
        case "compact": return 12
        case "roomy": return 20
        default: return 16
        }
    }
    var rowTextPadV: CGFloat {
        switch density {
        case "compact": return 10
        case "roomy": return 18
        default: return 14
        }
    }
    var rowImagePadH: CGFloat { rowTextPadH }
    var rowImagePadTop: CGFloat {
        switch density {
        case "compact": return 8
        case "roomy": return 14
        default: return 10
        }
    }
    var rowImagePadBottom: CGFloat {
        switch density {
        case "compact": return 10
        case "roomy": return 16
        default: return 12
        }
    }
    var squarePad: CGFloat {
        switch density {
        case "compact": return 10
        case "roomy": return 18
        default: return 14
        }
    }
    var squareImagePadH: CGFloat {
        switch density {
        case "compact": return 10
        case "roomy": return 14
        default: return 12
        }
    }
    var squareImagePadV: CGFloat {
        switch density {
        case "compact": return 8
        case "roomy": return 12
        default: return 10
        }
    }
}

struct NoteCardStyleOption: Equatable,
    Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let style: NoteCardStyle
    var iconSymbol: String = ""
    var iconTint: String = ""
}

enum NoteCardStyleSelection {
    /// 持久化键单源（双端同字面，见上）。
    static let key =
        "moment.noteCardStyle.selectedPluginId.v1"

    /// 宽容降级解析：版本不符/非对象回 nil
    /// （无样式、不入选项），未知令牌逐字段
    /// 回缺省、未知字段忽略，永不拒包。
    /// titleLines 只认 JSON 数字整数 1|2|3
    /// （字符串/布尔/小数/越界回 0）。
    static func parse(raw: Any?)
        -> NoteCardStyle? {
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
        var out = NoteCardStyle.fallback
        out.radius = pick("radius",
            ["s", "m", "l"], out.radius)
        out.density = pick("density",
            ["compact", "regular", "roomy"],
            out.density)
        out.coverRatio = pick("coverRatio",
            ["2.4", "16:9", "1:1"], out.coverRatio)
        out.meta = pick("meta",
            ["show", "hidden"], out.meta)
        out.pinPosition = pick("pinPosition",
            ["leading", "trailing", "corner",
             "hidden"], out.pinPosition)
        if let n = dict["titleLines"] as? NSNumber,
           CFGetTypeID(n as CFTypeRef)
               != CFBooleanGetTypeID(),
           n.doubleValue == Double(n.intValue),
           (1...3).contains(n.intValue) {
            out.titleLines = n.intValue
        }
        return out
    }

    /// 生效样式单点：只认选择键所指且已装、
    /// 启用、声明有效的件；仅安装不生效，
    /// 未选/停用/卸载/失效恒回 nil（默认
    /// 骨架）。纯派生不写回：停用回落、重新
    /// 启用自动恢复所选。
    static func effectiveOption(
        selected: String?,
        options: [NoteCardStyleOption]
    ) -> NoteCardStyleOption? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit
    }

    static func isFallenBack(
        selected: String?,
        options: [NoteCardStyleOption]
    ) -> Bool {
        guard let selected, !selected.isEmpty
        else { return false }
        return effectiveOption(
            selected: selected,
            options: options) == nil
    }
}

/// 选择存储 + 生效样式缓存单源：键认
/// NoteCardStyleSelection.key，值 = 插件
/// id，缺席 = 默认骨架。不写笔记数据。
/// style 为已解析缓存值：已装集变更
/// （BridgePluginStore.$installed）或选择
/// 变更时才重派生，首页滚动逐卡只读值、
/// 零解析守帧线。
final class NoteCardStyleStore:
    ObservableObject {
    static let shared = NoteCardStyleStore()
    @Published private(set) var selectedId: String?
    @Published private(set) var style:
        NoteCardStyle = .fallback
    private var cancellable: AnyCancellable?

    private init() {
        let raw = UserDefaults.standard
            .string(forKey:
                NoteCardStyleSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
        recompute(
            installed: BridgePluginStore
                .shared.installed)
        cancellable = BridgePluginStore.shared
            .$installed
            .sink { [weak self] installed in
                self?.recompute(
                    installed: installed)
            }
    }

    func select(_ id: String?) {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey:
                    NoteCardStyleSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: NoteCardStyleSelection.key)
        }
        recompute(
            installed: BridgePluginStore
                .shared.installed)
        DiagLog.shared.log(.trace,
            "SET note-card-style select="
            + (id ?? "default")
            + " src=note-card-style-detail")
    }

    /// 已装样式插件选项：只收声明
    /// noteCardLayout 且结构有效的件
    /// （坏声明不入列、回默认口径）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [NoteCardStyleOption] {
        installed.compactMap { item in
            guard let style =
                NoteCardStyleSelection.parse(
                    raw: item.package.manifest
                        .noteCardLayoutRaw)
            else { return nil }
            return NoteCardStyleOption(
                id: item.id,
                name: item.package.manifest.name,
                enabled: item.enabled,
                style: style,
                iconSymbol: item.package.manifest
                    .iconSymbol,
                iconTint: item.package.manifest
                    .iconTint)
        }
    }

    private func recompute(
        installed: [BridgePluginInstalled]
    ) {
        style = NoteCardStyleSelection
            .effectiveOption(
                selected: selectedId,
                options: Self.options(
                    installed: installed))?
            .style ?? .fallback
    }
}

// ── 首页笔记卡样式详情段（noteCardLayout
// v1，同 Web panel noteCardStyleDetailHtml）──
// 仅已装且 manifest.noteCardLayout 声明
// 有效时呈现；预览认本插件声明套文本/图
// 文两样本，设为当前单选写选择键、恢复
// 默认清键（键认 NoteCardStyleStore 单源，
// 不写笔记数据），停用不可选、已选停用
// 回落默认并提示，重新启用自动恢复所选。
// 仅安装不生效。
struct NoteCardStyleDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var styleStore =
        NoteCardStyleStore.shared
    @ObservedObject private var fontHub = FontHub.shared

    private var options: [NoteCardStyleOption] {
        NoteCardStyleStore.options(
            installed: pluginStore.installed)
    }
    private var selfOption: NoteCardStyleOption? {
        options.first { $0.id == pluginId }
    }
    private var effectiveId: String? {
        NoteCardStyleSelection.effectiveOption(
            selected: styleStore.selectedId,
            options: options)?.id
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        styleStore.selectedId == pluginId
    }
    private var enabled: Bool {
        selfOption?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && NoteCardStyleSelection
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
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.card_style_default")
    }

    var body: some View {
        if let option = selfOption {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName:
                        Icons.paintpalette)
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t(
                        "bridge.note_card_style_title"))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    16, style: .callout),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(
                        text: statusText,
                        color: isCurrent
                            ? T.success
                            : enabled
                                ? T.textSecondary
                                : T.warning)
                }
                NoteCardStylePreview(
                    style: option.style)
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
                            size: FontFactory
                                .scaledSize(
                                    12,
                                    style: .caption1),
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        styleStore.select(pluginId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.card_style_set_current"))
                        }
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    14, style: .body),
                            weight: .bold))
                        .foregroundStyle(T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(isCurrent || !enabled)
                    .opacity(isCurrent || !enabled
                             ? 0.45 : 1)
                    .accessibilityIdentifier(
                        "moment.note-card-style.set-current")
                    if isSelected {
                        Button {
                            styleStore.select(nil)
                        } label: {
                            Text(Lang.t(
                                "bridge.card_style_restore_default"))
                                .font(FontFactory.font(
                                    size: FontFactory
                                        .scaledSize(
                                            14,
                                            style: .body),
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
                            "moment.note-card-style.restore-default")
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
                size: FontFactory.scaledSize(
                    12, style: .caption1),
                weight: .regular))
            .foregroundStyle(T.warning)
    }
}

/// 预览样本：文本卡+图文卡两面，几何认
/// NoteCardStyle 派生（行卡半径/密度垫/
/// 封面比例/meta 显隐/标题行数/置顶位，
/// 与 Web previewHtml 同表）。
struct NoteCardStylePreview: View {
    let style: NoteCardStyle

    private var pinDot: some View {
        Circle().fill(T.warning)
            .frame(width: 6, height: 6)
            .accessibilityHidden(true)
    }

    private func titleRow(_ text: String)
        -> some View {
        HStack(spacing: 6) {
            if style.pinPosition == "leading" {
                pinDot
            }
            Text(text)
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        15, style: .body),
                    weight: .bold))
                .foregroundStyle(T.textMain)
                .lineLimit(style
                    .titleLines(faceDefault: 1))
            Spacer(minLength: 0)
            if style.pinPosition == "trailing" {
                pinDot
            }
        }
    }

    @ViewBuilder
    private var metaRow: some View {
        if style.metaVisible {
            Text(Lang.t("bridge.note_card_preview_meta"))
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        12, style: .caption1),
                    weight: .regular))
                .foregroundStyle(T.textSecondary)
                .lineLimit(1)
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                titleRow(Lang.t("bridge.note_card_preview_title"))
                metaRow
            }
            .padding(.horizontal, style.rowTextPadH)
            .padding(.vertical, style.rowTextPadV)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .background(T.cardBg)
            .clipShape(RoundedRectangle(
                cornerRadius: style.rowRadius))
            .overlay(alignment: .topTrailing) {
                if style.pinPosition == "corner" {
                    pinDot.padding(10)
                }
            }
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [T.accent,
                             T.accent.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing)
                    .aspectRatio(
                        style.coverRatioValue,
                        contentMode: .fit)
                VStack(alignment: .leading,
                       spacing: 3) {
                    titleRow(Lang.t("bridge.note_card_preview_cover_title"))
                    metaRow
                }
                .padding(.horizontal,
                         style.rowImagePadH)
                .padding(.top, style.rowImagePadTop)
                .padding(.bottom,
                         style.rowImagePadBottom)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            }
            .background(T.cardBg)
            .clipShape(RoundedRectangle(
                cornerRadius: style.rowRadius))
            .overlay(alignment: .topTrailing) {
                if style.pinPosition == "corner" {
                    pinDot.padding(10)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
