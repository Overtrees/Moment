// 设置族（上帝文件拆分 B11 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。设置原子（CompactTitle/
// ChromeView/SectionHeader/BackupSectionTitle/SetRow/
// BackupRow）+ SettingsView + BackupView + GesturesView
// + LanguageView 整段迁出。独立天气页已删
// （2026-12-28，归天气插件详情配置）。
import Foundation
import SwiftUI
import UIKit

extension View {
    /// 悬浮底栏渐隐底衬：滚动内容不从按钮
    /// 周遭透出叠印（314 真机视频）。
    func barFadeBackdrop() -> some View {
        background(LinearGradient(
            colors: [T.bg.opacity(0),
                     T.bg.opacity(0.94)],
            startPoint: .top, endPoint: .bottom)
            .padding(.top, -18)
            .allowsHitTesting(false))
    }
}

/// 页眉线性渐隐遮罩单源（子页/详情 sheet
/// 同认）：渐变自物理屏顶起绘、延展进顶
/// 安全区，安全区边界无硬边实心黑带
/// （316 真机红：旧形自安全区顶起绘，
/// 0.94 不透明度在边界成实心带吞首行、
/// 状态栏区内容反漏出）。height=安全区
/// 下页眉区高，渐变总高=安全区顶+height，
/// 页眉底渐至全透、内容线性透出（用户
/// 2027-01-01 裁定不要实心）。不拦截触摸。
struct HeaderFadeScrim: View {
    var height: CGFloat
    var body: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [T.bg.opacity(0.94),
                         T.bg.opacity(0)],
                startPoint: .top,
                endPoint: .bottom)
                .frame(height:
                    geo.safeAreaInsets.top
                    + height)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .top)
                .offset(y:
                    -geo.safeAreaInsets.top)
        }
        .allowsHitTesting(false)
    }
}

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
            // 页眉渐隐遮罩单源：滚动内容入悬浮
            // 页眉区线性渐隐透出（316 黑带根治
            // 见 HeaderFadeScrim）。
            HeaderFadeScrim(
                height: duo.chromeTopPad + 64)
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
    /// 子组头档（设置分组差项批）：通用组内
    /// 外观/编辑/通知子组头，字号降一档与组
    /// 头分级；默认 false 既有消费逐值不变。
    var sub: Bool = false
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var body: some View {
        Text(text)
            .font(FontFactory.font(
                size: sub ? f14 * 12 / 14 : f14,
                weight: .bold))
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
    /// 深链初始子页（nil=根页）；bridgeInitial
    /// Status 透传扩展页预置后台任务子页。
    var initialSub: Sub? = nil
    var bridgeInitialStatus = false
    init(library: Library, initialSub: Sub? = nil,
         bridgeInitialStatus: Bool = false) {
        self.library = library
        self.initialSub = initialSub
        self.bridgeInitialStatus =
            bridgeInitialStatus
        _nav = StateObject(wrappedValue:
            SettingsNav(initial: initialSub))
    }
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var nav: SettingsNav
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
    // 页脚 slogan 斜体（2027-01-01 用户报 slogan
    // 没了且字体变正体）：文案认 settings.footer
    // 五语原句；SwiftUI .italic() 对 CJK 无斜体面
    // 不合成倾斜（Marks 定因），认 Marks 单点——
    // 拉丁真斜体面 + CJK 矩阵倾斜，与编辑面同账。
    private var footerText: AttributedString {
        let s = Lang.t("settings.footer")
        let base = FontFactory.baseFont(
            size: f12,
            weight: FontFactory.effectiveWeight(
                .regular, style: .body))
        let f = Marks.font(base: base, bold: false,
                           italic: true, code: false)
        let m = NSMutableAttributedString(
            string: s, attributes: [.font: f])
        Marks.applyCJKItalicSkew(m, text: s, offset: 0)
        return AttributedString(m)
    }

    final class SettingsNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器截图 harness（sim 构建专属旗，生产包
        // 不编入）：scene=recycle 时预置回收子页路由。
        init(initial: Sub? = nil) {
            switch SimScene.current {
            case "recycle", "recycle-select", "recycle-confirm",
                 "subpage-recycle-dark",
                 "subpage-recycle-empty",
                 "subpage-recycle-empty-dark": route = .recycle
            case "subpage-language",
                 "subpage-language-dark": route = .language
            case "settings-permissions": route = .permissions
            case "settings-backup", "settings-backup-export", "settings-backup-export-dark": route = .backup
            case "subpage-diaglog",
                 "subpage-diaglog-backtap",
                 "subpage-diag",
                 "scheme-toggle-subpage": route = .diag
            case "subpage-backup": route = .backup
            case "subpage-bridge",
                 "subpage-bridge-status",
                 "subpage-bridge-plugins",
                 "subpage-bridge-diag": route = .bridge
            case "readme-gestures", "subpage-guide": route = .guide
            default: break
            }
            if let initial { route = initial }
        }
        #else
        init(initial: Sub? = nil) {
            route = initial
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
        case backup, guide, language, visual,
             permissions, recycle, bridge, diag
        var id: String {
            switch self {
            case .backup: return "backup"
            case .guide: return "guide"
            case .language: return "language"
            case .visual: return "visual"
            case .permissions: return "permissions"
            case .recycle: return "recycle"
            case .bridge: return "bridge"
            case .diag: return "diag"
            }
        }
    }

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
                  color: T.iconConnect, sub: .language),
            .init(id: "backup",
                  titleKey: "settings.backup",
                  metaKey: "backup.export_desc",
                  icon: Icons.archivebox,
                  color: T.iconData, sub: .backup),
            .init(id: "recycle",
                  titleKey: "recycle.title",
                  metaKey: "recycle.autopurge_note",
                  icon: Icons.trash,
                  color: T.iconDiag, sub: .recycle),
            // 诊断/应用权限不入设置搜索目录
            // （2026-12-27：诊断只在扩展后台
            // 任务面、应用权限只在扩展分组，
            // 搜索不另开入口）。
            .init(id: "visual",
                  titleKey: "settings.visual",
                  metaKey: "settings.background",
                  icon: Icons.paintpalette,
                  color: T.iconCreate, sub: .visual),
            .init(id: "bridge",
                  titleKey: "settings.bridge",
                  metaKey: nil,
                  icon: "",
                  color: T.iconConnect, sub: .bridge,
                  glyph: .hub),
            .init(id: "guide",
                  titleKey: "guide.title",
                  metaKey: "guide.settings_sub",
                  icon: Icons.lightbulb,
                  color: T.iconCreate, sub: .guide),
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
        // 搜索结果行不显副标题描述（根页
        // 口径）；metaKey 只作搜索语料。
        SetRow(title: Lang.t(e.titleKey),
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

    // 设置四卡（2026-12-27 重构）：无分组
    // 标题标签、无副标题描述，只留行尾状态
    // 文本；标题标签只用于二级子页。界面视
    // 觉+语言同卡→扩展卡（扩展项下应用权
    // 限）→数据卡→指南/版本号/联系卡。编
    // 辑卡退役：双栏默认/灵动岛开关归界面
    // 视觉页编辑卡；通知卡退役：通知授权状
    // 态在应用权限页全集（声明表授权组含
    // 通知）；诊断入口退役：只在扩展后台任务
    // 面记录与诊断。双列按内容特性：左界面
    // 视觉+扩展（入口/状态卡），右数据+其
    // 他（记录/信息卡），行数 2+2 对 3+3。
    @ObservedObject private var backgroundMode =
        BackgroundModeStore.shared
    // 根页四卡认 settingsRows 声明表迭代
    // （骨架分期四）：卡序/行序/标题/图标/
    // 分类色/状态源认表，宿主只供状态真值
    // 与路由分发；未知行键跳过留决策行。
    private func statusText(
        _ row: SettingsRowDecl) -> String? {
        switch row.status {
        case .background:
            return Lang.t(backgroundMode.wordKey)
        case .language:
            return LangStore.nativeName(
                langStore.code)
        case .bridge:
            return BridgeStatusSummary.text(bridge)
        case .permSummary: return permSummary
        case .backupFresh: return freshnessMain
        case .recycleMeta:
            return settingsRecycleMeta(library)
        case .storage:
            return settingsStorageMeta(library)
        case .none, .lockStatus, .version:
            return nil
        }
    }
    @ViewBuilder private func rootRow(
        _ row: SettingsRowDecl) -> some View {
        switch row.kind {
        case .version:
            SettingsVersionRow()
        case .contact:
            SettingsContactRow()
        case .nav, .status:
            SetRow(title: Lang.t(row.titleKey),
                   status: statusText(row),
                   warnSuffix: row.key == "backup"
                       ? freshnessWarn : nil,
                   icon: row.icon, glyph: row.glyph,
                   iconColor: row.tone.color,
                   chevron: row.kind == .nav) {
                if let route = row.route {
                    nav.open(route)
                }
            }
        default:
            let _ = SettingsSkeleton
                .noteUnknownRow(row.key, page: "root")
            EmptyView()
        }
    }
    private func rootCard(
        _ section: SettingsSectionDecl
    ) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(section.visibleRows
                .enumerated()), id: \.element.id) {
                idx, row in
                if idx > 0 { rowDivider }
                rootRow(row)
            }
        }
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }
    private var permSummary: String {
        // 计数认声明表摘要单点（与权限页摘要
        // 卡同源，授权组全集口径不变）。
        let counts = PermItem.summaryCounts(
            statuses: permCenter.statuses)
        let ok = counts.ok
        let denied = counts.denied
        let total = counts.total
        return denied > 0
            ? Lang.tf("perm.summary_denied",
                ["ok": "\(ok)", "total": "\(total)",
                 "denied": "\(denied)"])
            : Lang.tf("perm.summary_ok",
                ["ok": "\(ok)", "total": "\(total)"])
    }

    var body: some View {
        ChromeView(title: Lang.t("settings.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    searchSection
                    // 大屏双栏按内容特性：左界面
                    // 视觉/扩展（入口状态卡），右
                    // 数据/其他（记录信息卡）；
                    // 单列四卡序不变。双栏/切换认
                    // 共享组件（中分隔线单一区分、
                    // 0.3s 过渡），槽距 groupGutter。
                    SubpageColumnSwitch(
                        twoColumn: SubpageLayout.tier
                            .settingsTwoColumn) {
                        SubpageTwoColumn(
                            gutter: SubpageTier
                                .groupGutter) {
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                ForEach(SettingsSkeleton
                                    .sections(page: .root)
                                    .filter {
                                        $0.column
                                            == "left"
                                    }) { rootCard($0) }
                            }
                        } right: {
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                ForEach(SettingsSkeleton
                                    .sections(page: .root)
                                    .filter {
                                        $0.column
                                            == "right"
                                    }) { rootCard($0) }
                            }
                        }
                    } single: {
                        VStack(alignment: .leading,
                               spacing: 0) {
                            ForEach(SettingsSkeleton
                                .sections(page: .root)) {
                                rootCard($0)
                            }
                        }
                    }




                    // 页脚全宽豁免（272 批登记）：
                    // 页级脚注居中横贯双栏下。
                    Text(footerText)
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
                            bridgeInitialStatus:
                                bridgeInitialStatus,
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
                    "openVisual": { _ in
                        nav.open(.visual)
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
                        SettingsSkeleton.sections(page: .root).map(\.key).joined(separator: ",")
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

