// 诊断页：DiagView（设置卡 + 当天摘要 +
// 历史归档）+ DiagLogPage（日志视窗页）。
// 同一日志引擎分视图，入口面认 initialFilter。
import Foundation
import SwiftUI

// ── 诊断页（Web 口径：设置卡 + 当天卡 + 历史归档） ──
struct DiagView: View {
    @ObservedObject var library: Library
    /// 入口面（诊断归位）：设置其他组直达
    /// 应用面 .app、扩展记录段直达扩展面
    /// .ext，默认 .all 兼容既有单入口；
    /// 只种子日志页筛选胶囊，不双写不双存。
    var initialFilter: DiagViewFilter = .all
    @EnvironmentObject private var langStore: LangStore
    // 呈现快照（fix_diag_page_perf）：快照存
    // DiagUI，init/onAppear 捕一次、页内结构
    // 变更后 refreshSnap；导出/视窗直读单例。
    @StateObject private var ui = DiagUI()
    @Environment(\.dismiss) private var dismiss
    @AppStorage("diagAutodel") private var autodel = false
    @AppStorage("diagLevel") private var level = "all"
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
            * SubpageLayout.tier.chromeScale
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
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }

    final class DiagUI: ObservableObject {
        // 模拟器景预置在 onAppear 经 open 推进
        // （init 同步置 route 会被呈现竞态吞）。
        @Published var levelOpen = false
        // trace 流水档开关现值（波次 2 Diag 分级）：
        // 初值取单例缓存，切换经 setTraceEnabled
        // 落偏好 + 记决策行（Web Diag 页同行）。
        @Published var traceOn =
            DiagLog.shared.traceEnabled
        @Published var route: Route?
        @Published var toast: SettingsToast?
        @Published var confirmRescue = false
        /// 日志页打开单点（fix_nav_push_animation，
        /// 与 SettingsNav.open 同因同式）。
        func open(_ r: Route) {
            withAnimation { route = r }
        }
        // 呈现快照（fix_diag_page_perf）：初值 =
        // 构造时刻单例现值，之后只经 refreshSnap
        // 刷新（onAppear/页内结构变更动作）。
        @Published var todaySnap: [DiagEntry] =
            DiagLog.shared.today
        @Published var archSnap: [DiagArchive] =
            DiagLog.shared.archives
        enum Route: Identifiable {
            case today
            case archive(Int)
            var id: String {
                switch self {
                case .today: return "today"
                case .archive(let i): return "a\(i)"
                }
            }
        }
    }

    private var levelName: String {
        switch level {
        case "info": return Lang.t("diag.level_info")
        case "warn": return Lang.t("diag.level_warn")
        case "error": return Lang.t("diag.level_error")
        default: return Lang.t("diag.level_all")
        }
    }

    private var storeActionsLayout: AnyLayout {
        SubpageLayout.tier.diagTwoColumn
            ? AnyLayout(VStackLayout(
                alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))
    }
    private var levelPicker: some View {
        Picker(Lang.t("diag.level"),
               selection: Binding(
                get: { level },
                set: { level = $0
                       DiagLog.shared.log(.info,
                           "DIAG level -> \($0)") })) {
            Text(Lang.t("diag.level_all")).tag("all")
            Text(Lang.t("diag.level_info")).tag("info")
            Text(Lang.t("diag.level_warn")).tag("warn")
            Text(Lang.t("diag.level_error"))
                .tag("error")
        }
    }

    /// 设置卡组（线 AI 双栏抽取）：本体与原
    /// 单列逐字同体，只改组装方式。
    private var settingsGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    VStack(spacing: 0) {
                        HStack {
                            VStack(alignment: .leading,
                                   spacing: 2) {
                                Text(Lang.t("diag.autodel"))
                                    .font(FontFactory.font(size: f16, weight: .bold))
                                    .foregroundStyle(T.textMain)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { autodel },
                                set: { autodel = $0
                                       DiagLog.shared
                                           .applyAutodelete()
                                       // 页内动作留痕
                                       // （G6，Web set_
                                       // autodel 同口径）。
                                       DiagLog.shared.log(
                                           .info,
                                           "DIAG autodel -> "
                                           + "\($0 ? "on" : "off") src=diag-view")
                                       // 删除结果即时反映
                                       // 到呈现快照（快照模
                                       // 型下页内结构变更的
                                       // 本地刷新点）。
                                       refreshSnap() }))
                                .labelsHidden()
                                .tint(T.accent)
                                // P-06：空标题 Toggle 补
                                // 无障碍标签（行题自洽）。
                                .accessibilityLabel(
                                    Lang.t("diag.autodel"))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        // 说明改行下独立说明行（F1，
                        // Web .diag-note）：11px 次级、
                        // 内距横 16 底 12、行高 1.45。
                        Text(Lang.t("diag.autodel_note"))
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .lineSpacing(f11 * 0.45)
                            .foregroundStyle(T.textSecondary)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 0.5)
                            .padding(.horizontal, 16)
                        Button {
                            SubpageTransition.perform { ui.levelOpen.toggle() }
                        } label: {
                            HStack {
                                Text(Lang.t("diag.level"))
                                    .font(FontFactory.font(size: f16, weight: .bold))
                                    .foregroundStyle(T.textMain)
                                Spacer()
                                Text(levelName)
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                                RowChevron(expanded: ui.levelOpen)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        if ui.levelOpen {
                            // 窄列纵排（272 批）：双列
                            // 级别改 inline 纵列，单列
                            // segmented 逐值不变；绑
                            // 定/留痕同单点。
                            Group {
                                if SubpageLayout.tier
                                    .diagTwoColumn {
                                    levelPicker
                                        .pickerStyle(.inline)
                                } else {
                                    levelPicker
                                        .pickerStyle(
                                            .segmented)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 14)
                        }
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 0.5)
                            .padding(.horizontal, 16)
                        HStack {
                            Text(Lang.t("diag.trace"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { ui.traceOn },
                                set: { ui.traceOn = $0
                                       DiagLog.shared
                                           .setTraceEnabled($0)
                                       refreshSnap() }))
                                .labelsHidden()
                                .tint(T.accent)
                                .accessibilityLabel(
                                    Lang.t("diag.trace"))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        Text(Lang.t("diag.trace_note"))
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .lineSpacing(f11 * 0.45)
                            .foregroundStyle(T.textSecondary)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                    }
                    .glassCard(radius: Radius.panel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 当天组（线 AI 双栏左栏下段）：当天卡+
    /// 全量导出行本体不变。
    private var todayGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 节前距账（S2）：Web = 设置卡
                    // .backup-card margin-bottom 16 +
                    // page-gap 12 + .diag-today-head
                    // padding-top 4 = 32（卡底→标题
                    // 文字）。批 E 只对了头自身 4、
                    // 漏卡 margin 与 page-gap 两段。
                    SectionHeader(text: Lang.t("diag.today"),
                                  topPad: 32)

                    // 今日预览摘要卡（扩展融合批）：
                    // 同一日志引擎分视图——摘要只读
                    // todaySnap 计数（全部/应用/扩展/
                    // 警告/错误），整卡进日志页筛选，
                    // 不双写不双存、不再全量预览拼装。
                    Button {
                        ui.open(.today)
                    } label: {
                        VStack(alignment: .leading,
                               spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName:
                                    Icons.stethoscope)
                                    .iconToken(.row,
                                        color: T.catDiag)
                                Text(Lang.tf(
                                    "diag.today_summary",
                                    ["count":
                                        "\(ui.todaySnap.count)"]))
                                    .font(FontFactory.font(
                                        size: f16,
                                        weight: .bold))
                                    .foregroundStyle(
                                        T.textMain)
                                Spacer()
                                RowChevron()
                            }
                            Text(diagTodayBreakdown(
                                ui.todaySnap))
                                .font(FontFactory.font(
                                    size: f13,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                            if let last =
                                ui.todaySnap.last {
                                Text(Lang.tf(
                                    "settings.diag_summary",
                                    ["when": Fmt
                                        .backupWhen(last.ts),
                                     "level": last.level])
                                    + (diagSrc(last).map {
                                        " · src=" + $0
                                      } ?? ""))
                                    .font(FontFactory.font(
                                        size: f12,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.glassLabel)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .glassCard(radius: Radius.panel)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(CardPressStyle())

                    // 全量一键导出（批 C）：当天 + 全部归
                    // 档拼一个文件走系统分享，不必逐页导。
                    Button {
                        exportEverything()
                    } label: {
                        HStack {
                            Image(systemName:
                                Icons.squareAndArrowUp)
                                .iconToken(.row,
                                           color: T.catDiag)
                            Text(Lang.t("diag.export_all"))
                                .font(FontFactory.font(size: f14,
                                               weight: .bold))
                            Spacer()
                            Text(Lang.t("diag.export_all_sub"))
                                .font(FontFactory.font(size: f12, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .foregroundStyle(T.textMain)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .glassCard(radius: Radius.panel)
                    .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 历史组（线 AI 双栏右栏上段）：双栏时
    /// 节标题顶距收敛至栏顶口径 4（与权限页
    /// permSection 同式），单列逐值不变。
    private var historyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(
                        text: Lang.t("diag.history"),
                        topPad: SubpageLayout.tier
                            .diagTwoColumn ? 4 : 24)
                    if ui.archSnap.isEmpty {
                        SettingsEmptyCard(
                            icon: Icons.archivebox,
                            text: Lang.t("diag.empty"))
                    } else {
                        // 日期卡片纵列：一行一卡，
                        // 左日期戳、右条数，点入明细。
                        VStack(spacing: 8) {
                            ForEach(Array(ui.archSnap
                                .enumerated()), id: \.offset) {
                                idx, arch in
                                Button {
                                    ui.open(.archive(idx))
                                } label: {
                                    HStack {
                                        Text(arch.stamp)
                                            .font(FontFactory.font(size: f14, weight: .regular))
                                            .foregroundStyle(
                                                T.textMain)
                                        Spacer()
                                        Text(Fmt.count(
                                            arch.entries.count))
                                            .font(FontFactory.font(size: f14, weight: .regular))
                                            .foregroundStyle(
                                                T.textSecondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .glassCard(radius: Radius.panel)
                                .buttonStyle(CardPressStyle())
                            }
                        }
                    }

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 库状态组（线 AI 双栏右栏下段）。
    private var storeGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 库状态读数：真实库实时事实。
                    SectionHeader(text: Lang.t("diag.store"))
                    VStack(alignment: .leading, spacing: 6) {
                        // 状态一句（资料库卡精简）：
                        // 篇数与附件数同行，不再两行
                        // 标签-数值堆叠。
                        HStack(spacing: 6) {
                            Image(systemName: Icons.archivebox)
                                .font(FontFactory.font(size: f13, weight: .bold))
                                .foregroundStyle(T.accent)
                            Text("\(Lang.t("diag.store_memos")) \(library.memos.count) · \(Lang.t("diag.store_attachments")) \(library.attachmentCount())")
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .foregroundStyle(T.textMain)
                        }
                        // 数据自救三钮（G14+Spotlight
                        // 探针）：窄列纵排（272 批双列
                        // 右栏 VStack），单列横排不变；
                        // 动作本体零改动。
                        storeActionsLayout {
                            Button(Lang.t("diag.clear_cache")) {
                                UserDefaults.standard
                                    .removeObject(
                                        forKey: "weatherCacheV1")
                                DiagLog.shared.log(.info,
                                    "DIAG cache cleared" + " src=diag-cache")
                                ui.toast = SettingsToast(text: Lang.t("diag.cache_cleared"), isError: false)
                            }
                            .font(FontFactory.font(size: f13, weight: .bold))
                            .foregroundStyle(T.accent)
                            Button(Lang.t("diag.verify_store")) {
                                if let v = library
                                    .verifyStore() {
                                    DiagLog.shared.log(.info,
                                        "DIAG verify memos="
                                        + "\(v.count) "
                                        + "pending=\(v.pending) "
                                        + "hash=\(v.hash)")
                                    ui.toast = SettingsToast(text: Lang.t("diag.verify_ok"), isError: false)
                                } else {
                                    DiagLog.shared.log(.error,
                                        "DIAG verify failed src=diag-view")
                                    ui.toast = SettingsToast(text: Lang.t("diag.verify_failed"), isError: true)
                                }
                            }
                            .font(FontFactory.font(size: f13, weight: .bold))
                            .foregroundStyle(T.accent)
                            // Spotlight 手动自检（线 CP 裁定③⑤）：探针手动唯一入口，判读认系统回执面。
                            Button(Lang.t("diag.spotlight_probe")) {
                                SpotlightIndexer.shared.runDiagnosticProbes(memos: library.memos)
                                DiagLog.shared.log(.info, "DIAG spotlight-probe src=diag-view")
                                ui.toast = SettingsToast(text: Lang.t("diag.probe_started"), isError: false)
                            }.font(FontFactory.font(size: f13, weight: .bold)).foregroundStyle(T.accent)
                        }
                        .frame(minHeight: 44)
                        .padding(.top, 6)
                        // 手动救援入口：危险动作下沉
                        // 为紧凑行，后果说明只在确认
                        // 面出现（confirmationDialog
                        // 已带 rescue_consequence）。
                        Button {
                            ui.confirmRescue = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: Icons.warning)
                                    .font(FontFactory.font(size: f13, weight: .bold))
                                Text(Lang.t("diag.enter_rescue"))
                                    .font(FontFactory.font(size: f13, weight: .bold))
                                Spacer(minLength: 0)
                            }
                            .foregroundStyle(T.danger)
                            .contentShape(Rectangle())
                        }
                        .frame(minHeight: 44)
                        .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(16)
                    .glassCard(radius: Radius.panel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ChromeView(title: Lang.t("diag.title"),
                   onBack: { dismiss() },
                   column: .terminal) {
            ScrollView {
                // 双栏（线 AI，用户 2026-12-19 实报
                // 遗漏）：左设置卡+当天组、右历史+
                // 库状态；单列分组顺序逐值不变。
                // 谓词认 diagTwoColumn 单源。
                if SubpageLayout.tier.diagTwoColumn {
                    HStack(alignment: .top, spacing: 28) {
                        VStack(alignment: .leading,
                               spacing: 0) {
                            settingsGroup
                            todayGroup
                        }
                        .frame(maxWidth: .infinity)
                        VStack(alignment: .leading,
                               spacing: 0) {
                            historyGroup
                            storeGroup
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .settingsContentFrame(.terminal)
                } else {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        settingsGroup
                        todayGroup
                        historyGroup
                        storeGroup
                    }
                    .settingsContentFrame(.terminal)
                }
            }
        }
        .settingsToast($ui.toast)
        .confirmationDialog(
            Lang.t("diag.enter_rescue"),
            isPresented: $ui.confirmRescue,
            titleVisibility: .visible) {
            Button(Lang.t("diag.enter_rescue"),
                   role: .destructive) {
                library.enterRescueManually()
            }
            Button(Lang.t("action.cancel"),
                   role: .cancel) {}
        } message: {
            Text(Lang.t("diag.rescue_consequence"))
        }
        .onAppear {
            DiagLog.shared.loadIfNeeded()
            refreshSnap()
            #if MOMENT_SIM_SCREENSHOTS
            if SimScene.current
                .hasPrefix("subpage-diaglog"),
               ui.route == nil {
                ui.open(.today)
            }
            #endif
            // 打开基线行（fix_diag_page_perf）：
            // 快照捕获后记（不入本页快照）；桥侧
            // 以本行时戳 + fmt 计数对账开页拼装量。
            DiagLog.shared.log(.trace,
                "DIAGPERF open view=diag today="
                + "\(ui.todaySnap.count) archives="
                + "\(ui.archSnap.count) fmt="
                + "\(DiagEntry.lineFormatCount)")
        }
        .navigationDestination(isPresented: Binding(
            get: { ui.route != nil },
            set: { if !$0 { ui.route = nil } })) {
            switch ui.route {
            case .today:
                DiagLogPage(
                    stamp: Fmt.fullStamp(
                        Date().timeIntervalSince1970),
                    entries: DiagLog.shared.today,
                    isTodayPage: true,
                    initialFilter: initialFilter)
            case .archive(let idx)
                where idx < DiagLog.shared.archives.count:
                DiagLogPage(
                    stamp: DiagLog.shared.archives[idx].stamp,
                    entries: DiagLog.shared
                        .archives[idx].entries,
                    initialFilter: initialFilter)
            default:
                EmptyView()
            }
        }
        // 自检驱动注册：动作与页内同体。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.diag", kind: "page",
                instance: "-",
                actions: [
                    "toggleAutodel": { d in
                        let v = (d ?? 0) > 0
                        autodel = v
                        DiagLog.shared
                            .applyAutodelete()
                        DiagLog.shared.log(.info,
                            "DIAG autodel -> "
                            + (v ? "on" : "off src=diag-view"))
                        refreshSnap()
                    },
                    "openToday": { _ in
                        ui.open(.today)
                    },
                    "closeRoute": { _ in
                        ui.route = nil
                    },
                ],
                state: [
                    "autodel": {
                        autodel ? "true" : "false"
                    },
                    "level": { level },
                    "todayCount": {
                        "\(DiagLog.shared.today.count)"
                    },
                    "archiveCount": {
                        "\(DiagLog.shared.archives.count)"
                    },
                    // 拼装计数读数（fix_diag_page_
                    // perf）：桥侧开页前后对账增量。
                    "fmtCount": {
                        "\(DiagEntry.lineFormatCount)"
                    },
                    "route": { ui.route?.id ?? "" },
                    "facet": { initialFilter.rawValue },
                ])
        })
    }

    /// 呈现快照刷新单点（fix_diag_page_perf）：
    /// init 初值之外只许经此刷新——onAppear 与页
    /// 内结构变更动作（自动删除）共消费，防多处
    /// 手抄捕获口径漂移。
    private func refreshSnap() {
        ui.todaySnap = DiagLog.shared.today
        ui.archSnap = DiagLog.shared.archives
    }

    /// 导出环境头：设备/系统/库状态，
    /// RescueView 共用同一链，不开库。
    static func envHeaderText(library: Library)
        -> String {
        let info = Bundle.main.infoDictionary ?? [:]
        let ver = info["CFBundleShortVersionString"]
            as? String ?? "?"
        let build = info["CFBundleVersion"] as? String ?? "?"
        var uts = utsname()
        uname(&uts)
        let machine = withUnsafePointer(to: &uts.machine) {
            $0.withMemoryRebound(to: CChar.self,
                                 capacity: 1) {
                String(cString: $0)
            }
        }
        let os = ProcessInfo.processInfo
            .operatingSystemVersionString
        let hash = String(library.libraryHash().prefix(12))
        return """
        ==== 环境 ====
        app \(ver) (\(build))
        device \(machine) · \(os)
        store Application Support/library · memos \(library.memos.count) · attachments \(library.attachmentCount()) · hash \(hash)
        """
    }

    /// 全量导出组装：环境头 + 归档旧→新
    /// + 当天 + 附加段，失败记行回 nil。
    static func buildExportFile(
        library: Library,
        extraSections: [String]) -> URL? {
        let diag = DiagLog.shared
        var parts: [String] = [
            envHeaderText(library: library)]
        for arch in diag.archives.reversed() {
            parts.append("==== \(arch.stamp) ====")
            parts += arch.entries.map { $0.line }
        }
        parts.append("==== 今天 ====")
        parts += diag.today.map { $0.line }
        // S5 快照环整环附入（对位 Web W7 第三段）。
        parts.append(RescueLogStore.exportText())
        parts += extraSections
        let text = parts.joined(separator: "\n")
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "此刻诊断_\(f.string(from: Date())).log")
        do {
            try text.write(to: url, atomically: true,
                           encoding: .utf8)
            return url
        } catch {
            DiagLog.shared.log(.error,
                "导出全部日志失败: \(error)")
            return nil
        }
    }

    /// 全量导出：归档旧→新在前、当天在后，逐段带戳
    /// 头；导出结局记一行（该行入当天日志、不入本次
    /// 文件，与 Web 导出记行同口径）。
    private func exportEverything() {
        guard let url = Self.buildExportFile(
            library: library, extraSections: [])
        else {
            ui.toast = SettingsToast(text: Lang.t("diag.export_failed"), isError: true)
            return
        }
        DiagLog.shared.log(.info,
            "导出全部日志 archives="
            + "\(DiagLog.shared.archives.count) today="
            + "\(DiagLog.shared.today.count)")
        MultiSharePresenter.present(
            url: url, src: "diag-view")
        ui.toast = SettingsToast(text: Lang.t("diag.export_ready"), isError: false)
    }

    private func DiagLine(_ k: String, _ v: String)
        -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(k)
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textSecondary)
                .frame(width: 44, alignment: .leading)
            Text(v)
                .font(.system(size: f12, design: .monospaced))
                .foregroundStyle(T.textMain)
                .textSelection(.enabled)
            Spacer(minLength: 0)
        }
    }
}

// ── 日志视窗页（Web 口径：标题 = 文件名，右上导出全量
// 未过滤行走系统分享） ─────────────────────────────
struct DiagLogPage: View {
    var stamp: String
    var entries: [DiagEntry]
    // 导出取数面（C-5）：呈现吃导航快照，导出
    // 改动作时刻直读（当天读 today、归档按
    // stamp 回查，查无回退快照）。
    var isTodayPage = false
    /// 入口面种子（DiagView.initialFilter
    /// 直传）：构造即落筛选，首帧不闪全部面。
    var initialFilter: DiagViewFilter = .all

    init(stamp: String, entries: [DiagEntry],
         isTodayPage: Bool = false,
         initialFilter: DiagViewFilter = .all) {
        self.stamp = stamp
        self.entries = entries
        self.isTodayPage = isTodayPage
        self.initialFilter = initialFilter
        _ui = StateObject(wrappedValue:
            PageUI(filter: initialFilter))
    }

    private var liveEntries: [DiagEntry] {
        if isTodayPage { return DiagLog.shared.today }
        return DiagLog.shared.archives
            .first { $0.stamp == stamp }?.entries
            ?? entries
    }
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var ui: PageUI
    // 安全区观察（线 AI）：卡底距认 DuoChrome
    // insets 单点（根探针量测），旋转/折叠
    // 即时重排（旧 GeometryReader 自持已退役）。
    @ObservedObject private var duo = DuoChrome.shared
    // 自检帧量测（线 AI）：几何全局帧入 PageUI
    // （ChromeView 同式，锚视图 convert 在
    // sheet 层级回原点；工具链 @State 禁区）。
    @AppStorage("diagLevel") private var level = "all"
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
            * SubpageLayout.tier.chromeScale
    }
    // 页头图标随顶栏令牌（与 ChromeView 返回
    // 钮同口径，2026-12-13 全页审计）。
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
            * SubpageLayout.tier.chromeScale
    }

    final class PageUI: ObservableObject {
        @Published var cardFrame: CGRect = .zero
        @Published var exportFrame: CGRect = .zero
        /// 分视图筛选（全部/应用/扩展/警告/
        /// 错误）：只滤呈现，导出恒全量。
        @Published var filter: DiagViewFilter
        init(filter: DiagViewFilter) {
            self.filter = filter
        }
    }

    private var shownEntries: [DiagEntry] {
        diagViewFiltered(
            diagFiltered(entries, level: level),
            filter: ui.filter)
    }

    private var filterChips: some View {
        ScrollView(.horizontal,
                   showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(DiagViewFilter.allCases,
                        id: \.self) { f in
                    Button {
                        if ui.filter != f {
                            ui.filter = f
                            DiagLog.shared.log(.info,
                                "DIAG filter -> "
                                + f.rawValue
                                + " src=diag-view")
                        }
                    } label: {
                        Text(f.title)
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        13,
                                        style: .footnote),
                                weight: .bold))
                            .foregroundStyle(
                                ui.filter == f
                                ? T.onAccent : T.textMain)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 36)
                            .background(
                                ui.filter == f
                                ? T.accent : T.chevronCircleBg,
                                in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .bridgeHitTarget()
                    .accessibilityAddTraits(
                        ui.filter == f
                        ? [.isSelected] : [])
                }
            }
        }
    }

    private var fileName: String { "\(stamp).log" }

    /// 导出钮（ChromeView 右槽）：46 圆玻璃钮
    /// 与返回钮成对；无障碍标签读「导出」。
    private var exportButton: some View {
        Button(action: exportAll) {
            Image(systemName: Icons.squareAndArrowUp)
                .iconToken(.chrome, color: T.textMain)
                .offset(y: -1.5)
                .glassControl(radius: Radius.pill)
        }
        .accessibilityLabel(Lang.t("diag.export"))
        .onGeometryChange(for: CGRect.self,
            of: { $0.frame(in: .global) }) {
            ui.exportFrame = $0
        }
        .background(UITestAnchor(
            providesFrame: true) {
            UITestSurfaceEntry(
                id: "settings.diaglog.export",
                kind: "control", instance: "-",
                frameInWindow: {
                    ui.exportFrame.width > 0
                        ? ui.exportFrame : nil
                })
        })
    }

    var body: some View {
        // 页眉走 ChromeView 单点（竖栏
        // 形态入右栏列，inline 逐值不变）。
        ChromeView(title: fileName,
                   onBack: { dismiss() },
                   trailing: AnyView(exportButton),
                   column: .terminal) {
            // 终端卡（G1）：底 #111、字 #7CFC9A、
            // radius 28、padding 12、11px 等宽/1.55，
            // 全行统一绿色（不再给 error 行红字）；
            // 卡撑满页头下可用区、卡内滚动。
            VStack(alignment: .leading,
                   spacing: 12) {
            filterChips
            ScrollView {
                // 行距同当天卡（lineSpacing 6 +
                // spacing 0）；惰性行栈只构建
                // 可见行（整日约 2000 行）。
                LazyVStack(alignment: .leading,
                           spacing: 0) {
                    let lines = shownEntries
                    if lines.isEmpty {
                        Text(Lang.t("diag.empty"))
                            .font(.system(size: f11,
                                          design: .monospaced))
                            .frame(maxWidth: .infinity,
                                   alignment: .center)
                    } else {
                        ForEach(Array(lines.enumerated()),
                                id: \.offset) { _, e in
                            Text(e.line)
                                .font(.system(size: f11,
                                              design: .monospaced))
                                .lineSpacing(6)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                        }
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            }
            // 滚动指示器隐藏（不压圆角）。
            .scrollIndicators(.hidden, axes: .vertical)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(T.termText)
            .background(T.termBg,
                        in: RoundedRectangle(cornerRadius: Radius.panel))
            // 自检帧锚（线 AI）：卡帧供返回钮命中
            // 景对账遮挡（几何全局帧真读）。
            .onGeometryChange(for: CGRect.self,
                of: { $0.frame(in: .global) }) {
                ui.cardFrame = $0
            }
            .background(UITestAnchor(
                providesFrame: true) {
                UITestSurfaceEntry(
                    id: "settings.diaglog.card",
                    kind: "control", instance: "-",
                    frameInWindow: {
                        ui.cardFrame.width > 0
                            ? ui.cardFrame : nil
                    })
            })
            // 间距经设置族内容框单点（横 20 /
            // 顶 81 / 底 40 / 终端钳同源）。
            }
            .settingsContentFrame(.terminal)
            // 卡底距安全区项（S7）：内容框 40
            // 之上再叠安全区，单独保留。
            .padding(.bottom, duo.insets.bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            // 打开基线行（fix_diag_page_perf）：
            // 桥侧以本行时戳 + fmt 计数对账开页
            // 拼装量（本行入当天环、不入本页快照）。
            DiagLog.shared.log(.trace,
                "DIAGPERF open view=logpage entries="
                + "\(entries.count) fmt="
                + "\(DiagEntry.lineFormatCount)")
        }
        // 自检驱动注册（U5）：日志视窗页结构读
        // 抽样（过滤后行数与总量、页戳）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.diaglog",
                kind: "page",
                instance: "-",
                actions: [
                    "setFilter": { d in
                        let idx = Int(d ?? 0)
                        if DiagViewFilter.allCases
                            .indices.contains(idx) {
                            ui.filter =
                                DiagViewFilter
                                    .allCases[idx]
                        }
                    },
                ],
                state: [
                    "stamp": { stamp },
                    "total": { "\(entries.count)" },
                    "lines": {
                        "\(shownEntries.count)"
                    },
                    "filter": { ui.filter.rawValue },
                    // 拼装计数读数（fix_diag_page_
                    // perf）：桥侧开页前后对账增量。
                    "fmtCount": {
                        "\(DiagEntry.lineFormatCount)"
                    },
                ])
        })
    }

    private func exportAll() {
        let text = liveEntries.map { $0.line }
            .joined(separator: "\n")
        let safe = fileName.replacingOccurrences(
            of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(safe)
        // 成败留痕（G6）：此前 try? 静默，与导出全部
        // 一路有行一路无行不一致，统一记 DIAG 行。
        do {
            try text.write(to: url, atomically: true,
                           encoding: .utf8)
            DiagLog.shared.log(.info,
                "DIAG export ok \(safe) "
                + "\(text.utf8.count)B")
            MultiSharePresenter.present(
                url: url, src: "diag-logpage")
        } catch {
            DiagLog.shared.log(.error,
                "DIAG export err \(safe): \(error)")
        }
    }
}
