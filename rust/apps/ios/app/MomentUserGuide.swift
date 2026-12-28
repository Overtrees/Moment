// ── 使用指南页（四组+搜索+常用问题，2026-12-26
// 指南审计并入方案 A）：条目锚点 id 单源，深链
// 直达高亮；手势条目纯说明标记，不做真演示。
import Foundation
import SwiftUI
import UIKit

struct GuideEntry: Identifiable {
    let id: String
    let icon: String
    let titleKey: String
    let bodyKey: String
    var action: String? = nil
    var gesture: Bool = false
    /// 分层标记：beginner/daily/advanced。
    var level: String = "daily"
}

enum GuideCatalog {
    static let groups: [(String, String, [GuideEntry])] = [
        ("guide.g1_title", "guide.g1_sub", [
            .init(id: "first", icon: Icons.pencil,
                  titleKey: "guide.first_title",
                  bodyKey: "guide.first_body",
                  level: "beginner"),
            .init(id: "edit", icon: Icons.pencil,
                  titleKey: "guide.s1_title",
                  bodyKey: "guide.s1_body"),
            .init(id: "slash", icon: Icons.textCursor,
                  titleKey: "guide.s2_title",
                  bodyKey: "guide.s2_body"),
            .init(id: "cards", icon: Icons.photo,
                  titleKey: "guide.s3_title",
                  bodyKey: "guide.s3_body"),
            .init(id: "columns",
                  icon: Icons.rectangleSplit2x1,
                  titleKey: "guide.s4_title",
                  bodyKey: "guide.s4_body"),
        ]),
        ("guide.g2_title", "guide.g2_sub", [
            .init(id: "export-card",
                  icon: Icons.squareAndArrowUp,
                  titleKey: "guide.s5_title",
                  bodyKey: "guide.s5_body"),
            .init(id: "backup", icon: Icons.archivebox,
                  titleKey: "guide.backup_title",
                  bodyKey: "guide.backup_body",
                  action: "backup"),
            .init(id: "recycle", icon: Icons.trash,
                  titleKey: "guide.recycle_title",
                  bodyKey: "guide.recycle_body"),
            .init(id: "note-lock", icon: Icons.lock,
                  titleKey: "guide.lock_title",
                  bodyKey: "guide.lock_body"),
            .init(id: "weather",
                  icon: Icons.cloudSun,
                  titleKey: "guide.weather_title",
                  bodyKey: "guide.weather_body",
                  action: "weather"),
        ]),
        ("guide.g3_title", "guide.g3_sub", [
            .init(id: "extensions", icon: Icons.link,
                  titleKey: "guide.s6_title",
                  bodyKey: "guide.s6_body",
                  action: "bridge"),
            .init(id: "plugin-permissions",
                  icon: Icons.lock,
                  titleKey: "guide.s6b_title",
                  bodyKey: "guide.s6b_body",
                  action: "bridge"),
            .init(id: "official-plugins",
                  icon: Icons.function,
                  titleKey: "guide.s6c_title",
                  bodyKey: "guide.s6c_body",
                  action: "bridge"),
            .init(id: "queue", icon: Icons.timer,
                  titleKey: "guide.queue_title",
                  bodyKey: "guide.queue_body",
                  action: "bridge", level: "advanced"),
            .init(id: "shortcuts", icon: Icons.bolt,
                  titleKey: "guide.shortcuts_title",
                  bodyKey: "guide.shortcuts_body",
                  action: "shortcuts"),
            .init(id: "notify", icon: Icons.bell,
                  titleKey: "guide.notify_title",
                  bodyKey: "guide.notify_body",
                  action: "bridge"),
            .init(id: "continued", icon: Icons.timer,
                  titleKey: "guide.continued_title",
                  bodyKey: "guide.continued_body",
                  action: "bridge", level: "advanced"),
            .init(id: "offline-shortcuts",
                  icon: Icons.timer,
                  titleKey: "guide.s6d_title",
                  bodyKey: "guide.s6d_body",
                  action: "bridge", level: "advanced"),
            .init(id: "ui-drive", icon: Icons.handTap,
                  titleKey: "guide.s6e_title",
                  bodyKey: "guide.s6e_body",
                  action: "bridge", level: "advanced"),
        ]),
        ("guide.g4_title", "guide.g4_sub", [
            .init(id: "quick", icon: Icons.lightbulb,
                  titleKey: "guide.s7_title",
                  bodyKey: "guide.s7_body"),
            .init(id: "gesture-swipe",
                  icon: Icons.handDraw,
                  titleKey: "gestures.swipe_name",
                  bodyKey: "gestures.swipe_desc",
                  gesture: true),
            .init(id: "gesture-multiselect",
                  icon: Icons.checklist,
                  titleKey: "gestures.multiselect_name",
                  bodyKey: "gestures.multiselect_desc",
                  gesture: true),
            .init(id: "gesture-longpress",
                  icon: Icons.handTap,
                  titleKey: "gestures.longpress_name",
                  bodyKey: "gestures.longpress_desc",
                  gesture: true),
            .init(id: "gesture-avatar",
                  icon: Icons.personCropCircle,
                  titleKey: "gestures.avatar_name",
                  bodyKey: "gestures.avatar_desc",
                  gesture: true),
            .init(id: "gesture-slash",
                  icon: Icons.textCursor,
                  titleKey: "gestures.slash_name",
                  bodyKey: "gestures.slash_desc",
                  gesture: true),
            .init(id: "gesture-columns",
                  icon: Icons.rectangleSplit2x1,
                  titleKey: "gestures.columns_name",
                  bodyKey: "gestures.columns_desc",
                  gesture: true),
            .init(id: "gesture-search",
                  icon: Icons.magnifyingglass,
                  titleKey: "gestures.search_name",
                  bodyKey: "gestures.search_desc",
                  gesture: true),
        ]),
    ]
    static let faq: [(String, String)] = [
        ("guide.faq_card", "export-card"),
        ("guide.faq_plugin_perm", "plugin-permissions"),
        ("guide.faq_queue", "queue"),
    ]
    static func groupIndex(of id: String) -> Int? {
        groups.firstIndex {
            $0.2.contains { $0.id == id }
        }
    }
}

struct UserGuideView: View {
    final class GuideUI: ObservableObject {
        @Published var selectedGroup: Int?
        /// 转场方向（子页转场单源）：返回置 true
        /// 走 backward、打开置 false 走 forward。
        @Published var goingBack = false
        @Published var highlightId: String?
        @Published var query = ""
    }
    @StateObject var ui = GuideUI()
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    var initialAnchor: String? = nil
    var onOpenBridge: (() -> Void)? = nil
    var onOpenBackup: (() -> Void)? = nil
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private func boldFont(_ size: CGFloat) -> Font {
        FontFactory.font(size: size, weight: .bold)
    }
    private var searchResults: [GuideEntry] {
        let q = ui.query.trimmingCharacters(
            in: .whitespaces).lowercased()
        guard !q.isEmpty else { return [] }
        return GuideCatalog.groups.flatMap { $0.2 }
            .filter {
                Lang.t($0.titleKey).lowercased()
                    .contains(q)
                || Lang.t($0.bodyKey).lowercased()
                    .contains(q)
            }
    }
    var body: some View {
        RenderedLangProbe.record(
            "guide.firstGestureRowName",
            Lang.t("gestures.swipe_name"))
        return ChromeView(
            title: ui.selectedGroup.map {
                Lang.t(GuideCatalog.groups[$0].0)
            } ?? Lang.t("guide.title"),
            onBack: {
                if ui.selectedGroup != nil {
                    SubpageTransition.perform {
                        ui.goingBack = true
                        ui.selectedGroup = nil
                        ui.highlightId = nil
                    }
                } else {
                    dismiss()
                }
            },
            column: .wide) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        Group {
                            if let gi = ui.selectedGroup {
                                VStack(alignment: .leading,
                                       spacing: 0) {
                                    SectionHeader(
                                        text: guideSubText(gi),
                                        topPad: 4)
                                    groupRows(gi)
                                }
                            } else {
                                directory
                            }
                        }
                        .id(ui.selectedGroup)
                        .transition(ui.goingBack
                            ? SubpageTransition.backward
                            : SubpageTransition.forward)
                    }
                    .animation(SubpageTransition.animation,
                               value: ui.selectedGroup)
                    .settingsContentFrame(.wide)
                }
                .onChange(of: ui.highlightId) { id in
                    if let id {
                        withAnimation {
                            proxy.scrollTo(id,
                                           anchor: .top)
                        }
                    }
                }
            }
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET guide enter")
            if let anchor = initialAnchor,
               let gi = GuideCatalog
                   .groupIndex(of: anchor) {
                ui.selectedGroup = gi
                ui.highlightId = anchor
            }
        }
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.guide",
                kind: "page",
                instance: "-",
                state: [
                    "sections": {
                        "\(GuideCatalog.groups.reduce(0) { $0 + $1.2.count })"
                    },
                    "gestureRows": { "7" },
                    "selectedGroup": {
                        ui.selectedGroup.map(String.init)
                            ?? "directory"
                    },
                    "firstRowRendered": {
                        RenderedLangProbe.read(
                            "guide.firstGestureRowName")
                    },
                ])
        })
    }
    /// 目录形态（272 批双列补齐）：双列认
    /// cardColumns 同源谓词，FAQ/四组目录/
    /// 搜索结果与详情 groupRows 同形态入独
    /// 立卡网格（槽距 20），搜索空态入网格
    /// 一格；单列逐值不变（整卡+分隔线）。
    /// 搜索框全宽豁免（272 批登记）：输入
    /// 面横贯目录顶、结果入格，理由同设置
    /// 主页搜索框，见 DESIGN 子页双列条。
    private var directory: some View {
        VStack(alignment: .leading, spacing: 0) {
            searchField
            if !ui.query.isEmpty {
                SectionHeader(
                    text: Lang.t("guide.title"),
                    topPad: 16)
                if searchResults.isEmpty {
                    emptyInGrid(
                        text: Lang.t("guide.no_results"))
                } else if dual {
                    cardGrid {
                        ForEach(searchResults) { entry in
                            gridCard {
                                faqRow(
                                    Lang.t(entry.titleKey),
                                    entry.id)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(searchResults) { entry in
                            faqRow(
                                Lang.t(entry.titleKey),
                                entry.id)
                            divider
                        }
                    }
                    .glassCard(radius: Radius.panel)
                }
            } else {
                SectionHeader(
                    text: Lang.t("guide.faq_title"),
                    topPad: 16)
                if dual {
                    cardGrid {
                        ForEach(
                            Array(GuideCatalog.faq
                                .enumerated()),
                            id: \.offset) { _, item in
                            gridCard {
                                faqRow(faqText(item.1),
                                       item.1)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(GuideCatalog.faq
                                .enumerated()),
                            id: \.offset) { idx, item in
                            if idx > 0 { divider }
                            faqRow(faqText(item.1), item.1)
                        }
                    }
                    .glassCard(radius: Radius.panel)
                }
                SectionHeader(
                    text: Lang.t("guide.title"),
                    topPad: 24)
                if dual {
                    cardGrid {
                        ForEach(
                            Array(GuideCatalog.groups
                                .indices),
                            id: \.self) { gi in
                            gridCard {
                                directoryRow(gi)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(GuideCatalog.groups
                                .indices),
                            id: \.self) { gi in
                            if gi > 0 { divider }
                            directoryRow(gi)
                        }
                    }
                    .glassCard(radius: Radius.panel)
                }
            }
        }
    }
    private var dual: Bool {
        SubpageLayout.tier.cardColumns > 1
    }
    /// 独立卡双列网格单点（目录/详情共用，
    /// 槽距 20 同独立卡口径）。
    private func cardGrid<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 20),
                GridItem(.flexible(), spacing: 20),
            ], spacing: 20) {
            content()
        }
    }
    private func gridCard<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .topLeading)
            .glassCard(radius: Radius.panel)
    }
    /// 搜索空态入卡入栏：双列占网格一格、
    /// 单列全宽卡（本体同 SettingsEmptyCard）。
    @ViewBuilder
    private func emptyInGrid(
        text: String) -> some View {
        if dual {
            cardGrid {
                SettingsEmptyCard(
                    icon: Icons.magnifyingglass,
                    text: text)
                    .frame(maxHeight: .infinity)
            }
        } else {
            SettingsEmptyCard(
                icon: Icons.magnifyingglass,
                text: text)
        }
    }
    private func guideSubText(_ gi: Int) -> String {
        switch gi {
        case 1: return Lang.t("guide.g2_sub")
        case 2: return Lang.t("guide.g3_sub")
        case 3: return Lang.t("guide.g4_sub")
        default: return Lang.t("guide.g1_sub")
        }
    }
    private func faqText(_ id: String) -> String {
        switch id {
        case "plugin-permissions":
            return Lang.t("guide.faq_plugin_perm")
        case "queue":
            return Lang.t("guide.faq_queue")
        default:
            return Lang.t("guide.faq_card")
        }
    }
    private var searchField: some View {
        SettingsSearchField(
            placeholder: Lang.t(
                "guide.search_placeholder"),
            text: $ui.query)
            .padding(.top, 4)
    }
    private func openEntry(_ id: String) {
        if let gi = GuideCatalog.groupIndex(of: id) {
            SubpageTransition.perform {
                ui.goingBack = false
                ui.selectedGroup = gi
                ui.highlightId = id
                ui.query = ""
            }
        }
    }
    private func faqRow(
        _ title: String, _ id: String) -> some View {
        Button { openEntry(id) } label: {
            HStack(spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier.chromeScale)) {
                Text(title)
                    .font(boldFont(f16))
                    .foregroundStyle(T.textMain)
                    .multilineTextAlignment(.leading)
                Spacer()
                RowChevron()
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    private func directoryRow(_ gi: Int) -> some View {
        let group = GuideCatalog.groups[gi]
        return Button {
            SubpageTransition.perform {
                ui.goingBack = false
                ui.selectedGroup = gi
                ui.highlightId = nil
            }
        } label: {
            HStack(alignment: .top, spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier.chromeScale)) {
                if let first = group.2.first {
                    iconBadge(first)
                } else {
                    Image(systemName: Icons.lightbulb)
                        .iconToken(.row, color: T.iconCreate)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(Lang.t(group.0))
                        .font(boldFont(f16))
                        .foregroundStyle(T.textMain)
                    Text(guideSubText(gi))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer()
                Text(String(format: "%02d",
                            group.2.count))
                    .font(boldFont(f13))
                    .foregroundStyle(T.accentFg)
                RowChevron()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            ui.selectedGroup == gi ? [.isSelected] : [])
    }
    /// 无框分类色图标（指南图标批）：与拓展页
    /// 插件无框图标同体系，无正方形/椭圆包裹。
    /// 条目语义色（2026-12-27 全页适配）：认条目
    /// 功能本色与设置/扩展页同功能同色，组身份
    /// 色退役。
    private func entryColor(_ id: String) -> Color {
        switch id {
        case "backup", "queue", "continued",
             "offline-shortcuts", "columns",
             "gesture-columns":
            return T.iconData
        case "recycle", "slash", "quick",
             "gesture-slash", "gesture-search":
            return T.iconDiag
        case "extensions", "shortcuts", "notify",
             "gesture-swipe":
            return T.iconConnect
        case "official-plugins", "gesture-avatar", "cards":
            return T.iconPlugin
        case "weather":
            return T.iconWeather
        case "plugin-permissions", "ui-drive",
             "gesture-longpress":
            return T.iconWarn
        case "note-lock", "first",
             "gesture-multiselect":
            return T.iconSafe
        default:
            return T.iconCreate
        }
    }
    private func iconBadge(
        _ entry: GuideEntry) -> some View {
        let color = entryColor(entry.id)
        let icon = entry.icon
        return Image(systemName: icon)
            .iconToken(.row, color: color)
            .accessibilityHidden(true)
    }
    @ViewBuilder
    private func groupRows(_ gi: Int) -> some View {
        let rows = GuideCatalog.groups[gi].2
        if dual {
            cardGrid {
                ForEach(rows) { entry in
                    gridCard {
                        guideRow(entry, group: gi)
                    }
                    .id(entry.id)
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(
                    Array(rows.enumerated()),
                    id: \.element.id) { idx, entry in
                    if idx > 0 { divider }
                    guideRow(entry, group: gi).id(entry.id)
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private func guideRow(
        _ entry: GuideEntry, group: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier.chromeScale)) {
                iconBadge(entry)
                VStack(alignment: .leading, spacing: 6) {
                    // 窄列胶囊纵排（272 批）：双列
                    // 标题独行、胶囊下置成行，不与
                    // 标题横排挤压；单列横排逐值不变。
                    if dual {
                        Text(Lang.t(entry.titleKey))
                            .font(boldFont(f16))
                            .foregroundStyle(T.textMain)
                        HStack(spacing: 8) {
                            capsules(entry)
                        }
                    } else {
                        HStack(spacing: 8) {
                            Text(Lang.t(entry.titleKey))
                                .font(boldFont(f16))
                                .foregroundStyle(T.textMain)
                            capsules(entry)
                        }
                    }
                    Text(Lang.t(entry.bodyKey))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.glassSubtitle)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false,
                                   vertical: true)
                }
                Spacer()
            }
            if let action = entry.action {
                actionRow(action)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            ui.highlightId == entry.id
            ? T.accent.opacity(T.capsuleTintOpacity)
            : Color.clear)
    }
    @ViewBuilder
    private func capsules(
        _ entry: GuideEntry) -> some View {
        BridgeCapsule(
            text: Lang.t(
                entry.level == "beginner"
                ? "guide.level_beginner"
                : entry.level == "advanced"
                ? "guide.level_advanced"
                : "guide.level_daily"),
            color: T.accentFg)
        if entry.gesture {
            BridgeCapsule(
                text: Lang.t("guide.gesture_marker"),
                color: T.accentFg)
        }
    }
    private func actionRow(_ action: String)
        -> some View {
        Button {
            switch action {
            case "bridge":
                if let onOpenBridge {
                    onOpenBridge()
                } else {
                    dismiss()
                }
            case "backup":
                if let onOpenBackup {
                    onOpenBackup()
                } else {
                    dismiss()
                }
            case "weather":
                // 独立天气页已删：天气配置归
                // 扩展页天气插件详情。
                if let onOpenBridge {
                    onOpenBridge()
                } else {
                    dismiss()
                }
            default:
                if let url = URL(
                    string: "shortcuts://") {
                    UIApplication.shared.open(url)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(Lang.t(action == "bridge"
                    ? "guide.go_bridge"
                    : action == "backup"
                    ? "guide.go_backup"
                    : action == "weather"
                    ? "guide.go_weather"
                    : "guide.open_shortcuts"))
                    .font(boldFont(f13))
                    .foregroundStyle(T.accentFg)
                RowChevron()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .bridgeHitTarget()
    }
    private var divider: some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

/// 首页提示行：整行可点直达指南目录，关闭钮保留。
struct GuideHintRow: View {
    final class HintUI: ObservableObject {
        @Published var showGuide = false
    }
    @StateObject var ui = HintUI()
    @AppStorage("guide.hintDismissed")
    private var dismissed = false
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        if !dismissed {
            HStack(alignment: .top, spacing: 8) {
                Button { ui.showGuide = true } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName:
                            Icons.lightbulb)
                            .iconToken(.row,
                                       color: T.iconCreate)
                            .accessibilityHidden(true)
                        Text(Lang.t("guide.hint"))
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        13, style: .body),
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                            .multilineTextAlignment(
                                .leading)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer()
                Button(Lang.t("guide.hint_close")) {
                    dismissed = true
                }
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        13, style: .body),
                    weight: .bold))
                .bridgeHitTarget()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .glassCard(radius: Radius.panel)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .sheet(isPresented: $ui.showGuide) {
                UserGuideView(initialAnchor: "first")
            }
        }
    }
}
