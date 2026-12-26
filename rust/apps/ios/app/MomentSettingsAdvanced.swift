// 设置「高级」二级页（P-07 运维面收纳，
// docs/reports/impl_settings_advanced_
// 20261203.md）：诊断/桥两运维面自设置数
// 据组收进本页（入口行置根数据组末位），
// 用户功能（备份/回收/权限/天气）保持根
// 层级与顺序不变。两行本体/路由语义与原
// 根层级逐项同体（诊断行无 meta、桥行
// meta = 协调器链路状态键）；目标页构造
// 在本页内收单点。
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
    @StateObject private var nav = AdvancedNav()

    /// MCP 桥协调器（M1）：桥行 meta 随链路状态
    /// 走（自根 SettingsView 随行迁入，派生式
    /// 逐字同前）。
    @ObservedObject private var bridge =
        BridgeCoordinator.shared

    final class AdvancedNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器景预置（线 AI）：诊断/桥景直达
        // 目标页（与行点按 open 同体）。
        init() {
            switch SimScene.current {
            case "subpage-diaglog",
                 "subpage-diaglog-backtap",
                 "subpage-diag": route = .diag
            case "subpage-bridge": route = .bridge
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
        case diag, bridge
        var id: String {
            switch self {
            case .diag: return "diag"
            case .bridge: return "bridge"
            }
        }
    }

    /// 诊断入口行（线 AI 双栏抽取）：行本体
    /// 与路由零改动。
    private var diagRow: some View {
        SetRow(title: Lang.t("settings.diag")) {
            nav.open(.diag)
        }
    }

    /// MCP 桥入口行（M1）：meta = 当前链路
    /// 状态文案（协调器状态键）。
    private var bridgeRow: some View {
        SetRow(title: Lang.t("settings.bridge"),
               meta: Lang.t(bridge.linkStateKey)) {
            nav.open(.bridge)
        }
    }

    var body: some View {
        ChromeView(title: Lang.t("settings.advanced"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双栏（线 AI）：两运维入口彼此独
                // 立，双列时各成一卡并排；单列合
                // 卡两行逐值不变。谓词认
                // advancedTwoColumn 单源。
                if SubpageLayout.tier.advancedTwoColumn {
                    HStack(alignment: .top, spacing: 28) {
                        diagRow
                            .glassCard(radius: Radius.panel)
                            .frame(maxWidth: .infinity)
                        bridgeRow
                            .glassCard(radius: Radius.panel)
                            .frame(maxWidth: .infinity)
                    }
                    .settingsContentFrame(.wide)
                } else {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        VStack(spacing: 0) {
                            diagRow
                            rowDivider
                            bridgeRow
                        }
                        .glassCard(radius: Radius.panel)
                    }
                    .settingsContentFrame(.wide)
                }
            }
        }
        // 目的地注册：body 直挂 item 单份表示
        // （呈现态即路由值本身），目标页构造
        // 在本闭包内收单点（诊断/桥两页）。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            switch sub {
            case .diag:
                DiagView(library: library)
            case .bridge:
                BridgeSettingsView()
            }
        }
        .onAppear {
            // 页进入行（与根 SET settings enter
            // 同式；诊断覆盖登记见 MomentDiag-
            // Coverage settings 模块）。
            DiagLog.shared.log(.trace, "SET advanced enter")
        }
        // 自检驱动注册：高级页——两行路由动作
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
                    "openBridge": { _ in
                        nav.open(.bridge)
                    },
                    "dismiss": { _ in dismiss() },
                ],
                state: [
                    "route": { nav.route?.id ?? "" },
                ])
        })
    }

    private var rowDivider: some View {
        // 分隔线口径与根 SettingsView.rowDivider
        // 逐值同（M8：T.borderSoft、0.5pt、横距
        // 16；根实现为 private 不可跨文件复用，
        // 此处同值承接、SR-5 锁同值）。
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

// 设置二级页单一构造点（阶段二桥入口提升时自
// MomentSettings.swift 迁入本文件守 1000 行限；
// 构造单点与页序不变，桥页根直达同入此 switch）。
struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .gestures:
            GesturesView()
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
        }
    }
}
