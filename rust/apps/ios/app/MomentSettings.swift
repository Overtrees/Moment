// 设置族（上帝文件拆分 B11 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。设置原子（CompactTitle/
// ChromeView/SectionHeader/BackupSectionTitle/SetRow/
// BackupRow）+ SettingsView + BackupView + GesturesView
// + WeatherView + LanguageView 整段迁出。WeatherView
// 随设置族入本文件（B11 定判：设置页视图——导航/
// 文案/骨架与设置族绑定，对 WeatherService 仅消费）。
import Foundation
import SwiftUI
import UIKit

struct ChromeView<Content: View>: View {
    var title: String
    var onBack: () -> Void
    /// 页头左槽覆盖（默认 nil = 返回钮本形）：
    /// 需以其他钮替换返回钮的页面传入（回收页
    /// 多选模式的全选钮）——槽位与间距仍由本
    /// HStack 单点承接，页头几何不 fork。
    var leadingOverride: AnyView? = nil
    /// 页头右槽（默认 nil = 无）：与左槽镜像的
    /// 悬浮钮位（回收页编辑/确认钮），同
    /// HStack、同横距 16 / 顶距 7、与左钮同层
    /// 悬浮。其余页面不传、呈现逐值不变。
    var trailing: AnyView? = nil
    /// 内容列形态（大屏页头对齐单点）：页头钮列
    /// 与内容列共用同一 cap，返回/右槽钮贴内容
    /// 列缘而非屏缘；fullBleed 页（图片页）传
    /// nil 保持贴屏缘。须与内容 settingsContent
    /// Frame 传同值。
    var column: SubpageColumn? = .standard
    @ObservedObject private var duo = DuoChrome.shared
    private var tier: SubpageTier {
        SubpageTier(winWidth: duo.winSize.width)
    }
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // 返回钮无障碍文案在 body 内经 Lang.t 现读，
    // 标题入参为数据（文件名等）时不随语言变，
    // 不能只靠入参变更带动重演算。
    @EnvironmentObject private var langStore: LangStore
    // 自检帧量测（线 AI）：锚视图 convert 帧在
    // sheet 层级恒回原点，改几何全局帧量测；
    // 帧仓走 ObservableObject（@State 禁区）。
    final class ChromeFrames: ObservableObject {
        @Published var back: CGRect = .zero
        @Published var trailing: CGRect = .zero
    }
    @StateObject private var frames = ChromeFrames()
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    @ViewBuilder var content: () -> Content

    /// 页头左槽钮（返回本形/页面覆盖）：两对齐
    /// 形态共用同一钮体，几何只由外层横距定。
    @ViewBuilder private var leadingButton: some View {
        if let leadingOverride = leadingOverride {
            leadingOverride
        } else {
            Button(action: onBack) {
                Image(systemName: Icons.chevronLeft)
                    .iconToken(.chrome,
                               color: T.textMain)
                    .glassControl(radius: Radius.pill)
            }
            // 无障碍标签（audit_full_20261129
            // G-9）：纯图标钮 VoiceOver 只读
            // 图形名——设置族通用返回钮补通用
            // 返回键（五语 common.back_aria）。
            .accessibilityLabel(
                Lang.t("common.back_aria"))
            // 自检帧锚（线 AI）：返回钮实测帧单点。
            .onGeometryChange(for: CGRect.self,
                of: { $0.frame(in: .global) }) {
                frames.back = $0
            }
            .background(UITestAnchor(providesFrame: true) {
                UITestSurfaceEntry(id: "chrome.back",
                    kind: "control", instance: "-",
                    frameInWindow: {
                        frames.back.width > 0
                            ? frames.back : nil
                    }) })
        }
    }

    /// 页头右槽钮（线 AI）：两形态共用渲染点+帧锚。
    @ViewBuilder private var trailingButton: some View {
        if let trailing = trailing {
            trailing
                .onGeometryChange(for: CGRect.self,
                    of: { $0.frame(in: .global) }) {
                    frames.trailing = $0
                }
                .background(UITestAnchor(
                providesFrame: true) {
                UITestSurfaceEntry(id: "chrome.trailing",
                    kind: "control", instance: "-",
                    frameInWindow: {
                        frames.trailing.width > 0
                            ? frames.trailing : nil
                    }) })
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            content()
            if SubpageLayout.headerAlign == .rail {
                // 竖栏形态（线 AD）：页头钮入右竖
                // 栏列，与编辑页竖栏同构——返回
                // 在上、右槽钮在下、钮距
                // railSpacing、列几何同令牌，钮
                // 心恒对齐中心线；标题坞居中不
                // 变。机制单点在 SubpageLayout。
                VStack(spacing: DuoChrome.railSpacing) {
                    leadingButton
                    trailingButton
                }
                .frame(width: duo.railColumnWidth)
                .padding(.top, duo.railTopPad)
                .padding(.trailing, duo.railTrailingPad)
                .offset(x: duo.railOffsetX)
                .frame(maxWidth: .infinity,
                       alignment: .topTrailing)
            } else {
                HStack {
                    leadingButton
                    Spacer()
                    trailingButton
                }
                .padding(.horizontal, 16)
                .padding(.top, duo.chromeTopPad)
                .frame(maxWidth: column?.cap(tier)
                       ?? .infinity)
            }
            CompactTitle(text: title)
                .padding(.top, duo.chromeTopPad + 4)
        }
        .background(T.bg)
        .onAppear {
            if let column {
                SubpageLayout.logDecision(
                    column: column, page: title)
            }
        }
        .onChange(of: duo.winSize) { _ in
            if let column {
                SubpageLayout.logDecision(
                    column: column, page: title)
            }
        }
        // 设置族右滑返回重申（feat_nav_swipe_back）：
        // 本容器是设置/诊断/回收等子页共用面，探针
        // 入窗即接管系统手势裁决，子页零逐页接线。
        .background(NavSwipeBackProbe())
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct SectionHeader: View {
    var text: String
    /// 顶距覆盖（默认 24 不变）：设置页首组与诊断页
    /// 「当天日志」组按 Web 内联口径改 4（批 E）。
    var topPad: CGFloat = 24
    /// 标题色覆盖（默认次级不变）：备份页节标题按
    /// C2 级联口径走 glass-label（批 E）。
    var tint: Color = T.textSecondary
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var body: some View {
        Text(text)
            .font(FontFactory.font(size: f14, weight: .bold))
            .foregroundStyle(tint)
            .tracking(0.3)
            // 组头大写（S8）：Web .section-header 带
            // text-transform: uppercase——中文无字形
            // 变化、en-US 等语境才生效，系统呈现承接。
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.top, topPad
                     * SubpageLayout.tier.chromeScale)
            .padding(.bottom, 6
                     * SubpageLayout.tier.chromeScale)
    }
}

// ── 设置页（对齐 Web SettingsView） ─────────────────
struct SettingsView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var nav = SettingsNav()
    @ObservedObject private var duo = DuoChrome.shared
    @AppStorage("lastExportTs") private var lastExportTs: Double = 0
    @AppStorage("lastEditTs") private var lastEditTs: Double = 0
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f13_6: CGFloat {
        FontFactory.scaledSize(13.6, style: .footnote)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    final class SettingsNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器截图 harness（sim 构建专属旗，生产包
        // 不编入）：scene=recycle 时预置回收子页路由。
        init() {
            switch SimScene.current {
            case "recycle", "recycle-select", "recycle-confirm",
                 "subpage-recycle-dark",
                 "subpage-recycle-empty",
                 "subpage-recycle-empty-dark": route = .recycle
            case "subpage-language",
                 "subpage-language-dark": route = .language
            case "settings-permissions": route = .permissions
            case "settings-backup", "settings-backup-export", "settings-backup-export-dark": route = .backup
            case "kb-corner2-weather",
                 "kb-corner2-weather-dark",
                 "kb-corner2-weather-off": route = .weather
            case "subpage-diaglog",
                 "subpage-diaglog-backtap",
                 "subpage-diag",
                 "scheme-toggle-subpage": route = .diag
            case "subpage-backup": route = .backup
            case "subpage-bridge",
                 "subpage-bridge-status": route = .bridge
            case "readme-gestures", "subpage-guide": route = .guide
            default: break
            }
        }
        #endif
        /// 子页打开单点（fix_nav_push_animation，
        /// 与 NavState.openSettings 同因）：行点按/
        /// 自检动作全经本点包 withAnimation，
        /// 编程式 destination push 才有原生进入
        /// 过渡；绑定回写 route=nil 不经本点。
        func open(_ sub: Sub) {
            withAnimation { route = sub }
        }
        @Published var query = ""
        // 路由迁移打点（fix_settings_step4_
        // witness 改判）：SET route 行的产线
        // 在本 setter 单点——route 的全部写入
        // （行点按、自检锚动作、系统 dismiss
        // 经 navigationDestination 绑定回写）
        // 恒过此点，id 真变即写时落行，与视
        // 图生命周期无关。旧产线挂根面
        // .onChange 视图消费者：其触发系于根
        // 面渲染/更新周期，快速连续导航（根
        // 面持续被覆盖/转场中）下 →nil 迁移
        // 可不被采样成行——0.9.82 装机步 4
        // dismiss 真回根（根面在席直读
        // route=""）而 (root) 行缺失、真人节
        // 奏返回则成对落行，即此采样差。判据
        // （场景 return_diag_witness 逐步窗
        // 内须见该行）一字未动、只迁产线，
        // 定因全文见该报告。
        @Published var route: Sub? {
            didSet {
                let oldId = oldValue?.id ?? ""
                let newId = route?.id ?? ""
                guard oldId != newId else { return }
                DiagLog.shared.log(.trace,
                    "SET route ->"
                    + (newId.isEmpty
                        ? "(root)" : newId))
            }
        }
    }

    /// MCP 桥协调器（M1）：自检锚 bridgeLink 状态
    /// 随链路状态走（桥行本体随 P-07 迁扩展面、
    /// meta 派生在该页同式承接）。
    @ObservedObject private var bridge =
        BridgeCoordinator.shared
    /// 应用权限摘要真读（权限组行 meta）。
    @StateObject private var permCenter =
        PermCenter()

    // Hashable 显式声明（fix_settings_bridge_
    // return_step4）：navigationDestination
    // (item:) 的 item 型约束；无关联值枚举本
    // 有自动一致性，显式写明供约束面直读。
    enum Sub: Identifiable, Hashable {
        case backup, guide, language,
             weather, permissions, recycle, bridge,
             diag
        var id: String {
            switch self {
            case .backup: return "backup"
            case .guide: return "guide"
            case .language: return "language"
            case .weather: return "weather"
            case .permissions: return "permissions"
            case .recycle: return "recycle"
            case .bridge: return "bridge"
            case .diag: return "diag"
            }
        }
    }

    // 通用组天气行副标题 = 固定说明键
    // settings.weather_sub（数据源令牌配置），
    // 不再合成双 key 来源状态；逐源状态只在
    // WeatherView 二级页呈现（sourceWord /
    // effectiveText，键 builtin/custom/unset /
    // effective_* 仍归该页消费）。

    /// 新鲜度（Web 口径）：上次备份 {when}；≥2 天追加
    /// 「· {n} 天前」；超 7 天且期间有编辑 → 警示。
    private var backupStale: Bool {
        guard lastExportTs > 0 else { return false }
        let age = Date().timeIntervalSince1970 - lastExportTs
        return age > 7 * 86400 && lastEditTs > lastExportTs
    }

    /// 主文案（B2）：未备份 = 「尚未导出过备份」
    /// （settings.backup_never）；否则「上次备份
    /// {when}」，≥2 天以「 · 」续天数段。
    private var freshnessMain: String {
        if lastExportTs <= 0 {
            return Lang.t("settings.backup_never")
        }
        var s = Lang.tf("settings.backup_fresh",
                        ["when": Fmt.backupWhen(lastExportTs)])
        let days = Int((Date().timeIntervalSince1970
            - lastExportTs) / 86400)
        if days >= 2 {
            s += " · " + Lang.tf(
                "settings.backup_days_ago",
                ["n": "\(days)"])
        }
        return s
    }

    /// 警示后缀（B3/B4）：仅此段着 warning 色、以
    /// 空格续接主文案（Web settings.rs 口径）。
    private var freshnessWarn: String? {
        backupStale
            ? Lang.t("settings.backup_stale_warn") : nil
    }

    /// 设置搜索目录（设置族批）：名称+说明键
    /// 单源，命中直达子页（诊断/天气/权限穿
    /// 高级层直达本页）。语料认当前语言标题+
    /// 说明（与指南搜索同口径，五包只载当前包）。
    private struct SearchEntry: Identifiable {
        let id: String
        let titleKey: String
        let metaKey: String?
        let icon: String
        let color: Color
        let sub: Sub?
        var glyph: PermGlyph? = nil
    }
    private var searchCatalog: [SearchEntry] {
        [
            .init(id: "language",
                  titleKey: "settings.language",
                  metaKey: nil, icon: Icons.globe,
                  color: T.catCreate, sub: .language),
            .init(id: "backup",
                  titleKey: "settings.backup",
                  metaKey: "backup.export_desc",
                  icon: Icons.archivebox,
                  color: T.catOps, sub: .backup),
            .init(id: "recycle",
                  titleKey: "recycle.title",
                  metaKey: "recycle.autopurge_note",
                  icon: Icons.trash,
                  color: T.catDiag, sub: .recycle),
            .init(id: "diag",
                  titleKey: "settings.diag",
                  metaKey: "diag.entry_sub",
                  icon: Icons.stethoscope,
                  color: T.catDiag, sub: .diag),
            .init(id: "permissions",
                  titleKey: "perm.app_title",
                  metaKey: "perm.app_sub",
                  icon: "",
                  color: T.catOps, sub: .permissions,
                  glyph: .shield),
            .init(id: "weather",
                  titleKey: "settings.weather",
                  metaKey: "settings.weather_sub",
                  icon: Icons.cloudSun,
                  color: T.catCreate, sub: .weather),
            .init(id: "bridge",
                  titleKey: "settings.bridge",
                  metaKey: nil,
                  icon: Icons.puzzlePiece,
                  color: T.catConnector, sub: .bridge),
            .init(id: "guide",
                  titleKey: "guide.title",
                  metaKey: "guide.settings_sub",
                  icon: Icons.lightbulb,
                  color: T.catCreate, sub: .guide),
        ]
    }
    private var searchResults: [SearchEntry] {
        let q = nav.query.trimmingCharacters(
            in: .whitespaces).lowercased()
        guard !q.isEmpty else { return [] }
        return searchCatalog.filter { e in
            Lang.t(e.titleKey).lowercased()
                .contains(q)
                || (e.metaKey.map {
                    Lang.t($0).lowercased()
                        .contains(q) } ?? false)
        }
    }
    // 搜索区（272 批）：搜索框全宽豁免登记
    // （输入面横贯页顶）；结果/空态双列入独
    // 立卡网格一格（槽距 20），单列逐值不变。
    @ViewBuilder private var searchSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SettingsSearchField(
                placeholder: Lang.t(
                    "settings.search_placeholder"),
                text: $nav.query)
            if !nav.query.isEmpty {
                if searchResults.isEmpty {
                    searchEmpty
                } else if SubpageLayout.tier
                    .settingsTwoColumn {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20),
                    ], spacing: 20) {
                        ForEach(searchResults) { e in
                            searchRow(e)
                                .frame(maxWidth: .infinity,
                                       maxHeight: .infinity,
                                       alignment: .topLeading)
                                .glassCard(
                                    radius: Radius.panel)
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(searchResults) { e in
                            searchRow(e)
                        }
                    }
                    .glassCard(radius: Radius.panel)
                }
            }
        }
        .padding(.bottom, 8)
    }
    private func searchRow(
        _ e: SearchEntry) -> some View {
        SetRow(title: Lang.t(e.titleKey),
               meta: e.metaKey.map { Lang.t($0) },
               icon: e.icon, glyph: e.glyph,
               iconColor: e.color) {
            if let sub = e.sub { nav.open(sub) }
        }
    }
    @ViewBuilder private var searchEmpty: some View {
        if SubpageLayout.tier.settingsTwoColumn {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 20),
                GridItem(.flexible(), spacing: 20),
            ], spacing: 20) {
                SettingsEmptyCard(
                    icon: Icons.magnifyingglass,
                    text: Lang.t("settings.search_empty"))
                    .frame(maxHeight: .infinity)
            }
        } else {
            SettingsEmptyCard(
                icon: Icons.magnifyingglass,
                text: Lang.t("settings.search_empty"))
        }
    }

    // 设置五组（扩展融合批，2026-12-27 定名）：
    // 通用[文字大小→语言→天气+编辑组双栏默
    // 认]→扩展→数据→权限→其他[指南/诊断/
    // 关于]。双栏：设置通用-编辑组管形态默
    // 认偏好，编辑页更多菜单首行管当前篇即
    // 时开关，两面同认形态分键默认、单篇
    // layout mode 优先（冲突点见回报待裁）。
    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(
                        text: Lang.t("settings.general"),
                        topPad: 4)
                    // 外观卡（fix_settings_reorg）：文字
                    // 大小 + 语言两行同卡——语言行自数据
                    // 组迁入（用户 2026-11-28 定案：语言
                    // 归外观栏），行本体/路由/meta 派生
                    // 零改动、只改归属。
                    VStack(spacing: 0) {
                        // 文字大小行（feat_text_size，
                        // 用户 2026-11-29 改判）：默认
                        // 跟随系统（Dynamic Type）仍是
                        // 底座，行改为可点击行内展开 +
                        // 可选 App 自定义档（FontHub 单
                        // 点覆盖）——行本体/展开/控件全
                        // 在 MomentTextSize.swift，本处
                        // 只留落点，行构造与喂点已迁出。
                        TextSizeRow()
                        rowDivider
                        // 语言行 meta = 当前生效语言本
                        // 名（随 store 解析/选定走，不
                        // 再写死「简体中文」，立项 I2）。
                        SetRow(title: Lang.t("settings.language"),
                               meta: LangStore.nativeName(
                                   langStore.code),
                               icon: Icons.globe,
                               iconColor: T.catCreate) {
                            nav.open(.language)
                        }
                        rowDivider
                        // 天气本批留通用组内容段，
                        // 二期插件化；指南指路同落点。
                        SetRow(title: Lang.t(
                                   "settings.weather"),
                               meta: Lang.t(
                                   "settings.weather_sub"),
                               icon: Icons.cloudSun,
                               iconColor: T.catCreate) {
                            nav.open(.weather)
                        }
                    }
                    .glassCard(radius: Radius.panel)
                    // 编辑组（通用组内）：双栏默认
                    // 开关认形态分键偏好，与编辑页
                    // 菜单即时开关同键；6.1 以下与
                    // Duo 折叠不显（twoPaneCapable
                    // 单点），竖屏可设默认。
                    if duo.twoPaneCapable {
                        VStack(spacing: 0) {
                            HStack(spacing: 11) {
                                Image(systemName:
                                    Icons.rectangleSplit2x1)
                                    .foregroundStyle(
                                        T.catCreate)
                                    .frame(width: 24,
                                           height: 24)
                                VStack(alignment: .leading,
                                       spacing: 1) {
                                    Text(Lang.t(
                                        "menu.twopane"))
                                        .font(FontFactory
                                            .font(size: f14,
                                                  weight: .bold))
                                        .foregroundStyle(
                                            T.textMain)
                                    Text(Lang.t(
                                        "menu.twopane_sub"))
                                        .font(FontFactory
                                            .font(size: f12,
                                                  weight: .regular))
                                        .foregroundStyle(
                                            T.textSecondary)
                                }
                                Spacer()
                                Toggle("", isOn: Binding(
                                    get: {
                                        let form = duo
                                            .twoPaneForm
                                        let key =
                                            "editorIndependentScroll."
                                            + form.rawValue
                                        if let v =
                                            UserDefaults
                                            .standard
                                            .object(forKey: key)
                                            as? Bool {
                                            return v
                                        }
                                        return DuoChrome
                                            .twoPaneDefaultOn(
                                                form)
                                    },
                                    set: { v in
                                        UserDefaults
                                            .standard.set(
                                                v,
                                                forKey:
                                                "editorIndependentScroll."
                                                + duo.twoPaneForm
                                                    .rawValue)
                                        DiagLog.shared.log(
                                            .info,
                                            "EDIT twoPane default="
                                            + "\(v ? 1 : 0)"
                                            + " form="
                                            + duo.twoPaneForm
                                                .rawValue
                                            + " src=settings-general")
                                    }))
                                    .labelsHidden()
                                    .tint(T.accent)
                                    .accessibilityLabel(
                                        Lang.t(
                                            "menu.twopane"))
                            }
                            .padding(.horizontal, 10)
                            .frame(minHeight: 56)
                        }
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 12)
                    }
        }
    }

    private var extensionsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("settings.extensions"),
                topPad: 32)
            SetRow(title: Lang.t("settings.bridge"),
                   meta: BridgeStatusSummary
                       .text(bridge),
                   icon: Icons.puzzlePiece,
                   iconColor: T.catConnector) {
                nav.open(.bridge) }
                .glassCard(radius: Radius.panel)
        }
    }

    private var permissionsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("perm.title"),
                topPad: 32)
            SetRow(title: Lang.t("perm.app_title"),
                   meta: permSummary + " · "
                       + Lang.t(
                           "perm.ai_in_extensions"),
                   icon: "", glyph: .shield,
                   iconColor: T.catOps) {
                nav.open(.permissions)
            }
            .glassCard(radius: Radius.panel)
        }
    }

    private var permSummary: String {
        let active = PermKind.activeKinds.map {
            permCenter.statuses[$0] ?? .unknown
        }
        let ok = active.filter {
            $0.userWordKey == "perm.status_on"
        }.count
        let denied = active.filter {
            $0.userWordKey == "perm.status_off_word"
        }.count
        return denied > 0
            ? Lang.tf("perm.summary_denied",
                ["ok": "\(ok)", "denied": "\(denied)"])
            : Lang.tf("perm.summary_ok",
                ["ok": "\(ok)"])
    }

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 组距账（S1）：单列 40（24+12+4）；
                    // 双列右栏栏顶收敛 4 与左栏外观
                    // 组头齐平（272 批，照诊断页
                    // topPad 谓词式，右栏下沉 36 治）。
                    SectionHeader(
                        text: Lang.t("settings.data"),
                        topPad: SubpageLayout.tier
                            .settingsTwoColumn ? 4 : 32)
                    VStack(spacing: 0) {
                        SetRow(title: Lang.t("settings.backup"),
                               meta: freshnessMain,
                               warnSuffix: freshnessWarn,
                               icon: Icons.archivebox,
                               iconColor: T.catOps) {
                            nav.open(.backup)
                        }
                        rowDivider
                        // 回收页行（feat_recycle_bin）：
                        // 数据区第二行——与备份行语义邻
                        // 接（数据出库 ↔ 数据删除管
                        // 理）；meta = 回收集计数，与
                        // 待删集同源单点派生（集空不
                        // 显，避免常驻零噪声）。
                        SetRow(title: Lang.t("recycle.title"),
                               meta: library.pendingDeletions
                                   .isEmpty ? nil
                                   : "\(library.pendingDeletions.count)",
                               icon: Icons.trash,
                               iconColor: T.catDiag) {
                            nav.open(.recycle)
                        }
                    }
                    .glassCard(radius: Radius.panel)
        }
    }

    private var otherSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 手势评估独立栏
                    // （fix_settings_reorg，用户
                    // 2026-11-28 定案单独成栏）：自数
                    // 据组迁出、栏内只此一行；行本体/
                    // 路由零改动。组距账（S1）：数据
                    // 卡 = Web .backup-card 口径
                    // margin-bottom 16 + page-gap 12
                    // + 组头内联 4 = 32。命名处置：
                    // 组头栏标签用 settings.tips
                    // （「使用技巧」，用户 2026-11-28
                    // 改判拆键）、入口行原与目标
                    // 页共用 gestures.title、本笔
                    // 再拆：行用
                    // settings.gesture_quick_view
                    // （「手势速览」，用户
                    // 2026-11-28 定）、页标题保留
                    // gestures.title，三键分工。
                    SectionHeader(
                        text: Lang.t("settings.other"),
                        topPad: 32)
                    VStack(spacing: 0) {
                        SetRow(title: Lang.t(
                                   "guide.title"),
                               meta: Lang.t(
                                   "guide.settings_sub"),
                               icon: Icons.lightbulb,
                               iconColor: T.catCreate) {
                            nav.open(.guide)
                        }
                        rowDivider
                        // 诊断直达分视图（其他组
                        // 唯一入口，同一日志引擎）。
                        SetRow(title: Lang.t(
                                   "settings.diag"),
                               meta: Lang.t(
                                   "diag.entry_sub"),
                               icon: Icons.stethoscope,
                               iconColor: T.catDiag) {
                            nav.open(.diag)
                        }
                    }
                    .glassCard(radius: Radius.panel)
        }
    }

    /// 联系行（线 AH，用户裁定 B）：双列时上下叠（标签
    /// 上、邮箱下、完整不截断），单列横排逐值不变；形态
    /// 只读 settingsContactStacked 令牌，纵距 6 同 M1。
    private var contactRow: some View {
        Group {
            if SubpageLayout.tier.settingsContactStacked {
                VStack(alignment: .leading, spacing: 6) {
                    contactLabel
                    contactEmail
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack {
                    contactLabel
                    Spacer()
                    contactEmail
                }
            }
        }
        .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14 * SubpageLayout.tier.rowPadV)
        .onAppear { logContactDecision() }
        .onChange(of: SubpageLayout.tier.settingsContactStacked) {
            logContactDecision()
        }
    }

    private var contactLabel: some View {
        HStack(spacing: IconToken.rowSpacing(
            scale: SubpageLayout.tier.chromeScale)) {
            Image(systemName: Icons.envelope)
                .iconToken(.row, color: T.catCreate)
            Text(Lang.t("settings.contact"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
        }
    }

    private var contactEmail: some View {
        // 值字号（M7）：Web 关于行内联 0.85rem ≈ 13.6。
        Text("overcanopies@gmail.com")
            .font(FontFactory.font(size: f13_6, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .lineLimit(1)
    }

    /// 联系行决策行（L1，线 AH）：邮箱/标签内在宽经
    /// FontFactory 单点量测，可用宽认列宽令牌派生（双列
    /// 列宽=(可用宽−28)/2、卡垫 32×rowPadH，横排再扣
    /// 标签宽+8）；trunc=1 即截断，景认 stacked+trunc=0。
    private func logContactDecision() {
        let tier = SubpageLayout.tier
        let stacked = tier.settingsContactStacked
        let usable = tier.usableContentWidth(.wide)
        let colW = tier.settingsTwoColumn
            ? (usable - 28) / 2 : usable
        let inner = colW - 32 * tier.rowPadH
        let emailW = ("overcanopies@gmail.com"
            as NSString).size(withAttributes: [
                .font: FontFactory.baseFont(
                    size: f13_6)]).width
        let labelW = (Lang.t("settings.contact")
            as NSString).size(withAttributes: [
                .font: FontFactory.baseFont(
                    size: f16, weight: .bold)]).width
        let avail = stacked
            ? inner : inner - labelW - 8
        let trunc = emailW > avail + 0.5 ? 1 : 0
        DiagLog.shared.log(.info,
            "SETTINGS contact form="
            + (stacked ? "stacked" : "inline")
            + " emailW=\(Int(emailW.rounded()))"
            + " avail=\(Int(avail.rounded()))"
            + " trunc=\(trunc)"
            + " twoCol=\(tier.settingsTwoColumn ? 1 : 0)"
            + " src=settings")
    }

    /// 关于卡（其他组下段：版本+联系）。
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    VStack(spacing: 0) {
                        HStack(spacing: IconToken
                            .rowSpacing(scale:
                                SubpageLayout.tier
                                    .chromeScale)) {
                            Image(systemName:
                                Icons.infoCircle)
                                .iconToken(.row,
                                    color: T.catDiag)
                            Text(Lang.t("settings.version"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .padding(.horizontal, 16
                                 * SubpageLayout.tier
                                     .rowPadH)
                        .padding(.vertical, 14
                                 * SubpageLayout.tier
                                     .rowPadV)
                        rowDivider
                        contactRow
                    }
                    .glassCard(radius: Radius.panel)
                    .padding(.top, 12)
        }
    }

    var body: some View {
        ChromeView(title: Lang.t("settings.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    searchSection
                    // 大屏双栏：左通用/扩展/其他、
                    // 右数据/权限；单列五组序不变。
                    if SubpageLayout.tier
                        .settingsTwoColumn {
                        HStack(alignment: .top,
                               spacing: 28) {
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                generalSection
                                extensionsSection
                                otherSection
                                aboutSection
                            }
                            .frame(maxWidth: .infinity)
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                dataSection
                                permissionsSection
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        generalSection
                        extensionsSection
                        dataSection
                        permissionsSection
                        otherSection
                        aboutSection
                    }




                    // 页脚全宽豁免（272 批登记）：
                    // 页级脚注居中横贯双栏下。
                    Text(Lang.t("settings.footer"))
                        .font(FontFactory.font(size: f12, weight: .regular).italic())
                        .foregroundStyle(
                            T.textSecondary.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                }
                .settingsContentFrame(.wide)
            }
        }
        // 目的地 body 直挂 item 单份表示
        // （fix_settings_bridge_return_step4 /
        // fix_settings_tap_dead：派生绑定与
        // modifier 双形皆实证失效，route=nil
        // 即退场；构造收 SettingsSubPage 单点）。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            SettingsSubPage(sub: sub,
                            library: library,
                            onRoute: { nav.open($0) })
        }
        // 路由迁移打点产线已迁模型层单点
        // （SettingsNav.route 的 didSet：
        // 写时落行、不经视图生命周期消费
        // 者），见该处沿革注与报告
        // fix_settings_step4_witness.md。
        // 本处旧 .onChange 产线整组退役、
        // 不留双产线（同迁移双行会污染序
        // 列判读）。
        .onAppear {
            // 页进入行（G5，Web SET settings enter 口
            // 径；转场后缀原生系统转场改判不带）。
            DiagLog.shared.log(.trace, "SET settings enter")
            permCenter.refreshAll()
        }
        // 停本页去系统设置改权限回前台，权限组
        // 摘要即复读（CC346 高级页摘要同式随
        // 融合迁根页，不留旧态）。
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                permCenter.refreshAll()
            }
        }
        // 自检驱动注册（U5）：设置根面——分组结
        // 构读 + 二级页路由动作（与各 SetRow 点按
        // 同体：直写 nav.route）；语言呈现腿经
        // LangStore 读本面 lang 状态对读。
        // closeRoute 语义注（fix_bridge_return_
        // step4_adjudicate）：开页直写与行点按
        // 同体；关页 nil 直写仅为模型层驱动——
        // 产品返回恒经目标页返回钮 dismiss（全
        // 仓产品码无直写 nil 处），断言级回根
        // 须经目标页面条目的 dismiss 动作驱动
        // （桥腿 bridgeStep 先例），不得以本动
        // 作的模型读数冒充呈现回根。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.view", kind: "page",
                instance: "-",
                actions: [
                    "openBackup": { _ in
                        nav.open(.backup)
                    },
                    "openRecycle": { _ in
                        nav.open(.recycle)
                    },
                    "openLanguage": { _ in
                        nav.open(.language)
                    },
                    "openGuide": { _ in
                        nav.open(.guide)
                    },
                    "openDiag": { _ in
                        nav.open(.diag)
                    },
                    "openBridge": { _ in
                        nav.open(.bridge)
                    },
                    "openWeather": { _ in
                        nav.open(.weather)
                    },
                    "openPermissions": { _ in
                        nav.open(.permissions)
                    },
                    "closeRoute": { _ in
                        nav.route = nil
                    },
                ],
                state: [
                    "route": { nav.route?.id ?? "" },
                    "lang": { langStore.code },
                    "bridgeLink": { bridge.linkState },
                    "sections": {
                        "general,extensions,data,"
                        + "permissions,other"
                    },
                    "version": {
                        Bundle.main.object(
                            forInfoDictionaryKey:
                                "CFBundleShortVersionString")
                            as? String ?? ""
                    },
                ])
        })
    }

    private var rowDivider: some View {
        // 分隔线色（M8）：Web --border-color
        // 浅 0.05 / 深 0.10 = T.borderSoft；此前
        // glassBorder 0.16 × 0.5 ≈ 0.08 两头都偏。
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

