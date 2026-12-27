// 设置「高级」二级页（P-07 运维面收纳）：
// 诊断运维面收进本页（入口行置根数据组末
// 位）。Moment 扩展入口 2026-12-26 去重：
// 只留设置根数据组直达行，本页桥行/路由
// 退役清零。天气/权限入口 2026-12-26 用户
// 裁定自设置主页移入本页与诊断同列；宽屏
// 双列（advancedTwoColumn 单源）、compact
// 单列，行本体/副标题键/目的地不变。
// 目的地注册守红线（fix_settings_tap_
// dead）：body 直挂、item 单份表示，不经
// ViewModifier 间接层、不用可用性条件分
// 支——与根 SettingsView 同形。
// 本文件不入 SETALL（先例：DiagView 在
// MomentDiagView.swift、BridgeSettings-
// View 在 MomentBridgeSettings.swift 均在
// SETALL 外，各自成面由其组锁直读）。
import Foundation
import SwiftUI

struct AdvancedView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var nav = AdvancedNav()
    @StateObject private var permCenter = PermCenter()

    final class AdvancedNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器景预置（线 AI）：诊断/桥景直达
        // 目标页（与行点按 open 同体）。
        init() {
            switch SimScene.current {
            case "subpage-diaglog",
                 "subpage-diaglog-backtap",
                 "subpage-diag": route = .diag
            default: break
            }
        }
        #endif
        /// 子页打开单点（fix_nav_push_animation，
        /// 与根 SettingsNav.open 同因同式）。
        func open(_ sub: Sub) {
            withAnimation { route = sub }
        }
        // 路由迁移打点（与根 SettingsNav 同式）：
        // didSet 写时落行、id 真变才记（行点按/
        // 自检锚动作/系统 dismiss 经目的地绑定
        // 回写恒过此点）。字面前缀 SET adv
        // route 与根 SET route 分账——两级同名
        // 迁移若共用一行文本，场景见证窗（如
        // 根 return_diag_witness 的精确匹配）
        // 会被本级迁移串扰。
        @Published var route: Sub? {
            didSet {
                let oldId = oldValue?.id ?? ""
                let newId = route?.id ?? ""
                guard oldId != newId else { return }
                DiagLog.shared.log(.trace,
                    "SET adv route ->"
                    + (newId.isEmpty
                        ? "(root)" : newId))
            }
        }
    }

    // Hashable 显式声明（与根 Sub 同由：item
    // 型约束面直读）。
    enum Sub: Identifiable, Hashable {
        case diag, weather, permissions
        var id: String {
            switch self {
            case .diag: return "diag"
            case .weather: return "weather"
            case .permissions: return "permissions"
            }
        }
    }

    /// 诊断入口行：行本体与路由零改动。
    private var diagRow: some View {
        SetRow(title: Lang.t("settings.diag"),
               meta: diagSummary,
               icon: Icons.stethoscope,
               iconColor: T.catDiag) {
            nav.open(.diag)
        }
    }
    /// 诊断动态摘要：最近日志时刻+级别词，
    /// onAppear 快照读（不挂 DiagLog 观察）。
    @StateObject private var diagSnap = DiagSnap()
    final class DiagSnap: ObservableObject {
        @Published var text: String?
    }
    private var diagSummary: String? {
        diagSnap.text
    }
    private func refreshDiagSummary() {
        DiagLog.shared.loadIfNeeded()
        guard let last = DiagLog.shared.today.last
        else {
            diagSnap.text = Lang.t("diag.empty")
            return
        }
        diagSnap.text = Lang.tf(
            "settings.diag_summary",
            ["when": Fmt.backupWhen(last.ts),
             "level": last.level])
    }

    /// 权限入口行（2026-12-26 自主页迁入）：
    /// 行本体/副标题键零改动。
    private var permissionsRow: some View {
        SetRow(title: Lang.t("perm.title"),
               meta: permSummary,
               icon: Icons.shield,
               iconColor: T.catOps) {
            nav.open(.permissions)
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
    /// 天气入口行（2026-12-26 自主页迁入）：
    /// 行本体/副标题键零改动。
    private var weatherRow: some View {
        SetRow(title: Lang.t("settings.weather"),
               meta: Lang.t("settings.weather_sub"),
               icon: Icons.cloudSun,
               iconColor: T.catCreate) {
            nav.open(.weather)
        }
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    /// 左列（宽屏）：诊断+权限同卡。
    private var leftColumn: some View {
        VStack(spacing: 0) {
            diagRow
            rowDivider
            permissionsRow
        }
        .glassCard(radius: Radius.panel)
        .frame(maxWidth: .infinity)
    }

    /// 右列（宽屏）：天气单行卡，与左列同顶
    /// 对齐；空余不补占位（入口页非记录列，
    /// 无空态语义）。
    private var rightColumn: some View {
        weatherRow
            .glassCard(radius: Radius.panel)
            .frame(maxWidth: .infinity)
    }


    var body: some View {
        ChromeView(title: Lang.t("settings.advanced"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双列适配（2026-12-26）：宽屏
                // 左诊断+权限、右天气（槽距 28
                // 同设置族）；compact 单卡三行
                // 序诊断/权限/天气。谓词认
                // advancedTwoColumn 单源。
                if SubpageLayout.tier
                    .advancedTwoColumn {
                    HStack(alignment: .top,
                           spacing: 28) {
                        leftColumn
                        rightColumn
                    }
                    .settingsContentFrame(.wide)
                } else {
                    VStack(spacing: 0) {
                        diagRow
                        rowDivider
                        permissionsRow
                        rowDivider
                        weatherRow
                    }
                    .glassCard(radius: Radius.panel)
                    .settingsContentFrame(.wide)
                }
            }
        }
        // 目的地注册：body 直挂 item 单份表示
        // （呈现态即路由值本身），目标页构造
        // 在本闭包内收单点（诊断页）。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            switch sub {
            case .diag:
                DiagView(library: library)
            case .weather:
                WeatherView()
            case .permissions:
                PermissionsView()
            }
        }
        .onAppear {
            // 页进入行（与根 SET settings enter
            // 同式；诊断覆盖登记见 MomentDiag-
            // Coverage settings 模块）。
            DiagLog.shared.log(.trace, "SET advanced enter")
            permCenter.refreshAll()
            refreshDiagSummary()
        }
        // 停本页去系统设置改权限回前台，摘要
        // 即复读（与权限页/通知行同式，不留旧态）。
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                permCenter.refreshAll()
                refreshDiagSummary()
            }
        }
        // 自检驱动注册：高级页——诊断行路由动作
        // （与各 SetRow 点按同体：直写 nav.
        // route）+ dismiss 回根（与返回钮同
        // dismiss() 本人，产品返回路径）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.advanced", kind: "page",
                instance: "-",
                actions: [
                    "openDiag": { _ in
                        nav.open(.diag)
                    },
                    "openWeather": { _ in
                        nav.open(.weather)
                    },
                    "openPermissions": { _ in
                        nav.open(.permissions)
                    },
                    "dismiss": { _ in dismiss() },
                ],
                state: [
                    "route": { nav.route?.id ?? "" },
                ])
        })
    }

}

// 设置二级页单一构造点（阶段二桥入口提升时自
// MomentSettings.swift 迁入本文件守 1000 行限；
// 构造单点与页序不变，桥页根直达同入此 switch）。
struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library
    var onRoute: ((SettingsView.Sub) -> Void)? = nil

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .guide:
            UserGuideView(
                onOpenBridge: { onRoute?(.bridge) },
                onOpenBackup: { onRoute?(.backup) })
        case .language:
            LanguageView()
        case .advanced:
            AdvancedView(library: library)
        case .weather:
            WeatherView()
        case .permissions:
            PermissionsView()
        case .bridge:
            BridgeSettingsView()
        case .diag:
            DiagView(library: library)
        }
    }
}

// ── 设置族共享组件（设置族一致性批）：开关行/
// 空态卡/搜索框/toast/危险确认单源，各子页
// 禁自写同形。toast 成功 3s、错误 6s。
struct ToggleRow: View {
    var title: String
    var meta: String? = nil
    var icon: String? = nil
    var iconColor: Color = T.accent
    @Binding var isOn: Bool
    @ObservedObject private var fontHub = FontHub.shared
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    var body: some View {
        HStack(spacing: IconToken.rowSpacing(
            scale: SubpageLayout.tier.chromeScale)) {
            if let icon {
                Image(systemName: icon)
                    .iconToken(.row, color: iconColor)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                if let meta {
                    Text(meta)
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                }
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(T.accent)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
    }
}

/// 空态卡单源：empty 档大图标 + 一句说明 +
/// 可选动作钮（文字钮热区 44）。
struct SettingsEmptyCard: View {
    var icon: String
    var text: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .iconToken(.empty,
                           color: T.textSecondary)
            Text(text)
                .font(FontFactory.font(
                    size: f14, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(FontFactory.font(
                        size: f15, weight: .bold))
                    .foregroundStyle(T.accent)
                    .frame(minHeight: 44)
                    .bridgeHitTarget()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .glassCard(radius: Radius.panel)
    }
}

/// 搜索框单源（设置主页与指南目录共用）：
/// 放大镜 glyph 档 + 输入 + 清除钮 44 热区。
struct SettingsSearchField: View {
    var placeholder: String
    @Binding var text: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.magnifyingglass)
                .iconToken(.glyph,
                           color: T.panelGlyphMuted)
            TextField(placeholder, text: $text)
                .font(FontFactory.font(
                    size: f15, weight: .regular))
                .foregroundStyle(T.textMain)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName:
                        Icons.xmarkCircleFill)
                        .iconToken(.glyph,
                                   color: T.panelGlyphMuted)
                }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel(
                    Lang.t("settings.search_clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .glassCard(radius: Radius.panel)
    }
}

/// 设置族 toast 单源：成功勾/错误叹号分色，
/// 成功 3 秒、错误 6 秒自动收（计时在修饰器）。
// 全宽 toast 条（Web .backup-toast 同口径单源）。
struct SettingsToast: Identifiable, Equatable {
    let id = UUID()
    var text: String
    var isError: Bool
}

extension View {
    func settingsToast(
        _ toast: Binding<SettingsToast?>
    ) -> some View {
        modifier(SettingsToastModifier(toast: toast))
    }
}

private struct SettingsToastModifier: ViewModifier {
    @Binding var toast: SettingsToast?
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    HStack(spacing: 10) {
                        Image(systemName: toast.isError
                            ? Icons
                                .exclamationmarkCircleFill
                            : Icons.checkmarkCircleFill)
                            .iconToken(.glyph, color:
                                toast.isError
                                ? T.danger : T.success)
                        Text(toast.text)
                            .font(FontFactory.font(
                                size: f14,
                                weight: .regular))
                            .foregroundStyle(T.textMain)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    .padding(.horizontal, 16)
                    // 根 ZStack 底即 safe 底，前提式平 16。
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom)
                        .combined(with: .opacity))
                }
            }
            .animation(.easeOut(duration: 0.2),
                       value: toast?.id)
            .task(id: toast?.id) {
                guard let toast else { return }
                let secs = toast.isError ? 6.0 : 3.0
                try? await Task.sleep(
                    nanoseconds: UInt64(secs * 1e9))
                if self.toast?.id == toast.id {
                    self.toast = nil
                }
            }
    }
}
