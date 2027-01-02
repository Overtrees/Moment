// ── 使用指南页（四组+搜索+常用问题，2026-12-26
// 指南审计并入方案 A）：条目锚点 id 单源，深链
// 直达高亮；手势条目纯说明标记，不做真演示。
// 内容块骨架化（2026-12-28 分期四）：组/条目/
// FAQ 认 contentBlocks 声明表（块型 entry/
// gesture/faq、语义色调、层级、动作白名单键
// 入表），宿主只排版与判动作；增删改序只改
// 表行，未知块型跳过留痕 src=skeleton 永不
// 白屏。双端同组序同锚点（Web 正文键/无天气
// 条目等平台差入各端表行如实保留）。
import Foundation
import SwiftUI
import UIKit

/// 块语义色调（认功能本色令牌，与设置/扩展
/// 页同功能同色；Web 同名 icon-tone-* 类）。
enum GuideTone: String {
    case create, data, diag, connect
    case plugin, weather, warn, safe
    var color: Color {
        switch self {
        case .create: return T.iconCreate
        case .data: return T.iconData
        case .diag: return T.iconDiag
        case .connect: return T.iconConnect
        case .plugin: return T.iconPlugin
        case .weather: return T.iconWeather
        case .warn: return T.iconWarn
        case .safe: return T.iconSafe
        }
    }
}

struct GuideContentBlock: Identifiable {
    /// 块型键：entry/gesture/faq，未知跳过。
    let kind: String
    let id: String
    let titleKey: String
    var icon: String = ""
    var bodyKey: String = ""
    /// 动作白名单键（bridge/backup/weather/
    /// shortcuts），判定与执行仍宿主。
    var action: String? = nil
    /// 分层标记：beginner/daily/advanced。
    var level: String = "daily"
    var tone: GuideTone = .create
    var gesture: Bool { kind == "gesture" }
}

struct GuideContentGroup: Identifiable {
    let titleKey: String
    let subKey: String
    let blocks: [GuideContentBlock]
    var id: String { titleKey }
}

enum GuideSkeleton {
    static let skeletonVersion = 1
    static let contentBlocks: [GuideContentGroup] = [
        .init(titleKey: "guide.g1_title",
              subKey: "guide.g1_sub", blocks: [
            .init(kind: "entry", id: "first",
                  titleKey: "guide.first_title",
                  icon: Icons.pencil,
                  bodyKey: "guide.first_body",
                  level: "beginner", tone: .safe),
            .init(kind: "entry", id: "edit",
                  titleKey: "guide.s1_title",
                  icon: Icons.pencil,
                  bodyKey: "guide.s1_body"),
            .init(kind: "entry", id: "slash",
                  titleKey: "guide.s2_title",
                  icon: Icons.textCursor,
                  bodyKey: "guide.s2_body",
                  tone: .diag),
            .init(kind: "entry", id: "cards",
                  titleKey: "guide.s3_title",
                  icon: Icons.photo,
                  bodyKey: "guide.s3_body",
                  tone: .plugin),
            .init(kind: "entry", id: "card-style",
                  titleKey: "guide.cardstyle_title",
                  icon: Icons.paintpalette,
                  bodyKey: "guide.cardstyle_body",
                  tone: .plugin),
            .init(kind: "entry", id: "columns",
                  titleKey: "guide.s4_title",
                  icon: Icons.rectangleSplit2x1,
                  bodyKey: "guide.s4_body",
                  tone: .data),
        ]),
        .init(titleKey: "guide.g2_title",
              subKey: "guide.g2_sub", blocks: [
            .init(kind: "entry", id: "export-card",
                  titleKey: "guide.s5_title",
                  icon: Icons.squareAndArrowUp,
                  bodyKey: "guide.s5_body"),
            .init(kind: "entry", id: "backup",
                  titleKey: "guide.backup_title",
                  icon: Icons.archivebox,
                  bodyKey: "guide.backup_body",
                  action: "backup", tone: .data),
            .init(kind: "entry", id: "recycle",
                  titleKey: "guide.recycle_title",
                  icon: Icons.trash,
                  bodyKey: "guide.recycle_body",
                  tone: .diag),
            .init(kind: "entry", id: "note-lock",
                  titleKey: "guide.lock_title",
                  icon: Icons.lock,
                  bodyKey: "guide.lock_body",
                  tone: .safe),
            .init(kind: "entry", id: "weather",
                  titleKey: "guide.weather_title",
                  icon: Icons.cloudSun,
                  bodyKey: "guide.weather_body",
                  action: "weather", tone: .weather),
            .init(kind: "entry", id: "widget",
                  titleKey: "guide.widget_title",
                  icon: Icons.rectangleSplit2x1,
                  bodyKey: "guide.widget_body",
                  tone: .plugin),
        ]),
        .init(titleKey: "guide.g3_title",
              subKey: "guide.g3_sub", blocks: [
            .init(kind: "entry", id: "extensions",
                  titleKey: "guide.s6_title",
                  icon: Icons.link,
                  bodyKey: "guide.s6_body",
                  action: "bridge", tone: .connect),
            .init(kind: "entry",
                  id: "plugin-permissions",
                  titleKey: "guide.s6b_title",
                  icon: Icons.lock,
                  bodyKey: "guide.s6b_body",
                  action: "bridge", tone: .warn),
            .init(kind: "entry",
                  id: "official-plugins",
                  titleKey: "guide.s6c_title",
                  icon: Icons.function,
                  bodyKey: "guide.s6c_body",
                  action: "bridge", tone: .plugin),
            .init(kind: "entry", id: "queue",
                  titleKey: "guide.queue_title",
                  icon: Icons.timer,
                  bodyKey: "guide.queue_body",
                  action: "bridge",
                  level: "advanced", tone: .data),
            .init(kind: "entry", id: "shortcuts",
                  titleKey: "guide.shortcuts_title",
                  icon: Icons.bolt,
                  bodyKey: "guide.shortcuts_body",
                  action: "shortcuts",
                  tone: .connect),
            .init(kind: "entry", id: "notify",
                  titleKey: "guide.notify_title",
                  icon: Icons.bell,
                  bodyKey: "guide.notify_body",
                  action: "bridge", tone: .connect),
            .init(kind: "entry", id: "continued",
                  titleKey: "guide.continued_title",
                  icon: Icons.timer,
                  bodyKey: "guide.continued_body",
                  action: "bridge",
                  level: "advanced", tone: .data),
            .init(kind: "entry",
                  id: "offline-shortcuts",
                  titleKey: "guide.s6d_title",
                  icon: Icons.timer,
                  bodyKey: "guide.s6d_body",
                  action: "bridge",
                  level: "advanced", tone: .data),
            .init(kind: "entry", id: "ui-drive",
                  titleKey: "guide.s6e_title",
                  icon: Icons.handTap,
                  bodyKey: "guide.s6e_body",
                  action: "bridge",
                  level: "advanced", tone: .warn),
        ]),
        .init(titleKey: "guide.g4_title",
              subKey: "guide.g4_sub", blocks: [
            .init(kind: "entry", id: "quick",
                  titleKey: "guide.s7_title",
                  icon: Icons.lightbulb,
                  bodyKey: "guide.s7_body",
                  tone: .diag),
            .init(kind: "gesture",
                  id: "gesture-swipe",
                  titleKey: "gestures.swipe_name",
                  icon: Icons.handDraw,
                  bodyKey: "gestures.swipe_desc",
                  tone: .connect),
            .init(kind: "gesture",
                  id: "gesture-multiselect",
                  titleKey:
                    "gestures.multiselect_name",
                  icon: Icons.checklist,
                  bodyKey:
                    "gestures.multiselect_desc",
                  tone: .safe),
            .init(kind: "gesture",
                  id: "gesture-longpress",
                  titleKey: "gestures.longpress_name",
                  icon: Icons.handTap,
                  bodyKey: "gestures.longpress_desc",
                  tone: .warn),
            .init(kind: "gesture",
                  id: "gesture-avatar",
                  titleKey: "gestures.avatar_name",
                  icon: Icons.personCropCircle,
                  bodyKey: "gestures.avatar_desc",
                  tone: .plugin),
            .init(kind: "gesture",
                  id: "gesture-slash",
                  titleKey: "gestures.slash_name",
                  icon: Icons.textCursor,
                  bodyKey: "gestures.slash_desc",
                  tone: .diag),
            .init(kind: "gesture",
                  id: "gesture-columns",
                  titleKey: "gestures.columns_name",
                  icon: Icons.rectangleSplit2x1,
                  bodyKey: "gestures.columns_desc",
                  tone: .data),
            .init(kind: "gesture",
                  id: "gesture-search",
                  titleKey: "gestures.search_name",
                  icon: Icons.magnifyingglass,
                  bodyKey: "gestures.search_desc",
                  tone: .diag),
        ]),
    ]
    /// 常用问题块（faq 型，id 为目标条目锚点）。
    static let faqBlocks: [GuideContentBlock] = [
        .init(kind: "faq", id: "export-card",
              titleKey: "guide.faq_card"),
        .init(kind: "faq", id: "plugin-permissions",
              titleKey: "guide.faq_plugin_perm"),
        .init(kind: "faq", id: "queue",
              titleKey: "guide.faq_queue"),
    ]
    static func groupIndex(of id: String) -> Int? {
        contentBlocks.firstIndex {
            $0.blocks.contains { $0.id == id }
        }
    }
    /// 未知块型降级：跳过渲染并留决策行
    /// （分叉点记行，带键/面/版本真值）。
    static func noteUnknownBlock(_ kind: String) {
        DiagLog.shared.logOnce(
            "skeleton-unknown-guide-\(kind)",
            .warn,
            "SKELETON unknown_block key=\(kind) "
                + "surface=guide "
                + "version=\(skeletonVersion) "
                + "src=skeleton")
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
    private var searchResults: [GuideContentBlock] {
        let q = ui.query.trimmingCharacters(
            in: .whitespaces).lowercased()
        guard !q.isEmpty else { return [] }
        return GuideSkeleton.contentBlocks
            .flatMap { $0.blocks }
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
                Lang.t(GuideSkeleton
                    .contentBlocks[$0].titleKey)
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
                                        text: Lang.t(
                                            GuideSkeleton
                                                .contentBlocks[gi]
                                                .subKey),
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
               let gi = GuideSkeleton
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
                        "\(GuideSkeleton.contentBlocks.reduce(0) { $0 + $1.blocks.count })"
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
                            GuideSkeleton.faqBlocks
                        ) { item in
                            gridCard {
                                faqRow(
                                    Lang.t(item.titleKey),
                                    item.id)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(GuideSkeleton
                                .faqBlocks.enumerated()),
                            id: \.offset) { idx, item in
                            if idx > 0 { divider }
                            faqRow(
                                Lang.t(item.titleKey),
                                item.id)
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
                            Array(GuideSkeleton
                                .contentBlocks.indices),
                            id: \.self) { gi in
                            gridCard {
                                directoryRow(gi)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(
                            Array(GuideSkeleton
                                .contentBlocks.indices),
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
    private var searchField: some View {
        SettingsSearchField(
            placeholder: Lang.t(
                "guide.search_placeholder"),
            text: $ui.query)
            .padding(.top, 4)
    }
    private func openEntry(_ id: String) {
        if let gi = GuideSkeleton.groupIndex(of: id) {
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
        let group = GuideSkeleton.contentBlocks[gi]
        return Button {
            SubpageTransition.perform {
                ui.goingBack = false
                ui.selectedGroup = gi
                ui.highlightId = nil
            }
        } label: {
            HStack(alignment: .top, spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier.chromeScale)) {
                if let first = group.blocks.first {
                    iconBadge(first)
                } else {
                    Image(systemName: Icons.lightbulb)
                        .iconToken(.row, color: T.iconCreate)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(Lang.t(group.titleKey))
                        .font(boldFont(f16))
                        .foregroundStyle(T.textMain)
                    Text(Lang.t(group.subKey))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer()
                Text(String(format: "%02d",
                            group.blocks.count))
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
    /// 插件无框图标同体系，无正方形/椭圆包裹；
    /// 色调认声明表 tone（功能本色单源入表）。
    private func iconBadge(
        _ entry: GuideContentBlock) -> some View {
        Image(systemName: entry.icon)
            .iconToken(.row, color: entry.tone.color)
            .accessibilityHidden(true)
    }
    /// 块型分发：entry/gesture 同行渲染，未知
    /// 块型跳过留痕（骨架降级不白屏）。
    @ViewBuilder
    private func blockRow(
        _ entry: GuideContentBlock,
        group: Int) -> some View {
        switch entry.kind {
        case "entry", "gesture":
            guideRow(entry, group: group)
        default:
            let _ = GuideSkeleton
                .noteUnknownBlock(entry.kind)
            EmptyView()
        }
    }
    @ViewBuilder
    private func groupRows(_ gi: Int) -> some View {
        let rows = GuideSkeleton
            .contentBlocks[gi].blocks
        if dual {
            cardGrid {
                ForEach(rows) { entry in
                    gridCard {
                        blockRow(entry, group: gi)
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
                    blockRow(entry, group: gi)
                        .id(entry.id)
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private func guideRow(
        _ entry: GuideContentBlock,
        group: Int) -> some View {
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
        _ entry: GuideContentBlock) -> some View {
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
