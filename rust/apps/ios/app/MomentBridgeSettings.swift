// ── Moment 扩展设置页 ──
// ChromeView + glassCard 行式布局；开关默认关。
// 配对全流程在本页确认（中继校验单点），授权
// 恒为机主显式点按；二维码为替代确认通道。

import SwiftUI
import UIKit

struct BridgeSettingsView: View {
    /// 实际容器内容宽（272 批）：整页 push
    /// 传 nil 认整页可用宽；权限页 sheet 打开
    /// 时传 sheet 实际容器宽，谓词不认整窗。
    var containerW: CGFloat? = nil
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var bridge =
        BridgeCoordinator.shared
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @StateObject var ui = BridgeSettingsUI()
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @StateObject private var nav = BridgeNav()
    /// 宽屏右栏当前子页（左主右子）：单列走
    /// nav.route push，宽屏点入口只换右栏。

    final class BridgeNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        init() {
            if SimScene.current
                == "subpage-bridge-status" {
                route = .status
                wideSub = .status
            }
        }
        #endif
        @Published var wideSub: Sub = .plugins
        /// 插件段商店/已安装行直达分段请求：
        /// nonce 使右栏/push 每次认新请求重建。
        @Published var pluginTab:
            BridgePluginSectionView.Tab = .installed
        @Published var pluginTabNonce = 0
        func open(_ sub: Sub) {
            withAnimation { route = sub }
        }
        @Published var route: Sub? {
            didSet {
                let oldId = oldValue?.id ?? ""
                let newId = route?.id ?? ""
                guard oldId != newId else { return }
                DiagLog.shared.log(.trace,
                    "SET bridge route ->"
                    + (newId.isEmpty
                        ? "(root)" : newId))
            }
        }
    }


    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：本页为设置页导航目标、同宿同
    // 链，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full；派生与 UIFontMetrics
    // 同表、基准值不变）。
    var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style）。
    var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    var f20: CGFloat {
        FontFactory.scaledSize(20, style: .title3)
    }

    final class BridgeSettingsUI: ObservableObject {
        @Published var confirmRevoke = false
        /// 待配对授权勾选（配对 App 内确认批）：
        /// read 恒授不入状态；write/ops 默认不
        /// 授，会话更替时经 onChange 复位。
        @Published var grantWrite = false
        @Published var grantOps = false
        @Published var grantUI = false
        /// 单列二维码展开态（方案 A：QR 降次级
        /// 入口，点开才显；宽屏恒显于左列）。
        @Published var showQR = false
        /// 密钥卡「已复制」瞬时态（同批）。
        @Published var keyCopied = false
        /// 权限调整确认（断开重配流入口）。
        @Published var confirmAdjust = false
        /// 运行状态队列明细展开态。
        @Published var showQueueDetail = false
    }

    /// 状态/必选胶囊（方案 A 单卡聚焦）：淡染
    /// 底 + 同色字，状态与必选同组件单源。
    func pairCapsule(_ text: String,
                             _ color: Color) -> some View {
        BridgeCapsule(text: text, color: color)
    }

    /// 全宽主按钮（方案 A）：确认/重新开始/
    /// 开始配对同组件，accent 实心白字。
    func pairPrimary(_ title: String,
                             disabled: Bool,
                             busy: Bool = false,
                             action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if busy { ProgressView().tint(T.onAccent) }
                Text(title)
                    .font(FontFactory.font(size: f16, weight: .bold))
            }
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(T.accent,
                        in: RoundedRectangle(
                            cornerRadius: Radius.panelS))
            .foregroundStyle(T.onAccent)
            .opacity(disabled ? 0.4 : 1)
        }
        .disabled(disabled)
    }

    /// 授权能力行（方案 A）：无框特性图标 +
    /// 名 f16 粗 + 一行短注 + 系统 Toggle；
    /// read 恒开禁用带必选胶囊（confirm 恒含
    /// read）；界面操控整行警示淡染底分层。
    func scopeRow(glyph: PermGlyph, name: String,
                          note: String,
                          badge: String? = nil,
                          warning: Bool = false,
                          isOn: Binding<Bool>,
                          disabled: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            PermGlyphIcon(glyph: glyph)
                .frame(width: 28, height: 28)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(name)
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    if let badge {
                        pairCapsule(badge, T.accent)
                    }
                }
                Text(note)
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(T.accent)
                // P-06：空标题 Toggle 以行名作标签。
                .accessibilityLabel(name)
                .disabled(disabled)
        }
        .padding(.horizontal, warning ? 10 : 0)
        .padding(.vertical, warning ? 8 : 0)
        .background(warning ? T.warning.opacity(0.12)
                    : Color.clear,
                    in: RoundedRectangle(
                        cornerRadius: Radius.controlS))
    }

    /// 候选能力用户话名（2026-12-26 裁定）：
    /// 查看/修改/维护，旧「只读/功能写/运维」
    /// 分层名退役；插件权限统一跟随配对勾选
    /// （首次/注销后重配对算首次），不做只读
    /// 限制，AI 助手与插件同受约束。
    func scopeName(_ scope: String) -> String {
        switch scope {
        case "read": return Lang.t("bridge.cap_view")
        case "write": return Lang.t("bridge.cap_edit")
        case "ops": return Lang.t("bridge.cap_maintain")
        case "ui": return Lang.t("bridge.cap_uidrive")
        default: return scope
        }
    }

    /// 吊销回执文案键映射（桥呈现小批 ①）：回执
    /// 状态源在协调器 revokeOutcome，本页只映射
    /// 呈现；未确认的警示色在渲染点按态取。
    func revokeOutcomeKey(
        _ outcome: BridgeRevokeOutcome) -> String {
        switch outcome {
        case .pending: return "bridge.revoke_pending"
        case .confirmed: return "bridge.revoke_confirmed"
        case .unconfirmed:
            return "bridge.revoke_unconfirmed"
        }
    }

    /// 有效期短时刻（方案 A 胶囊行：HH:mm）。
    var shortTimeText: (Int64) -> String {
        { ms in
            let f = DateFormatter()
            f.dateFormat = "HH:mm"
            return f.string(
                from: Date(timeIntervalSince1970:
                    Double(ms) / 1000))
        }
    }

    /// 状态 hero 卡（方案 A；272 批合并页）：
    /// 合成状态一句话 + 启用开关 + 连接唯一
    /// 入口（未配对开始/待配对确认流原样入
    /// hero）；断开吊销归安全卡、授权归权限
    /// 行，hero 不复述。解释文只在未配对/
    /// 异常出现。
    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                Circle()
                    .fill(BridgeStatusSummary
                        .dotColor(bridge))
                    .frame(width: 10, height: 10)
                Text(BridgeStatusSummary.text(bridge))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Toggle("", isOn: Binding(
                    get: { bridge.enabled },
                    set: { bridge.setEnabled($0) }))
                    .labelsHidden()
                    .tint(T.accent)
                    .accessibilityLabel(
                        Lang.t("bridge.enable"))
            }
            if let pending = bridge.pendingPairing {
                // 待配对确认流整段入 hero（身份/
                // 授予/QR/确认逻辑零改动，容器宽
                // 认左控制栏）；吊销回执不在此复述。
                pairDivider
                pairPending(pending,
                            containerW: controlContainerW)
            } else if !bridge.isPaired {
                Text(Lang.t(
                    "bridge.hero_connect_title"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t(
                    "bridge.hero_connect_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                if bridge.pairStartFailed {
                    Text(Lang.t(
                        "bridge.pair_start_failed_note"))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                }
                // 开始配对自动开启扩展（beginPairing
                // 内 setEnabled）；仅运维禁用不可点。
                pairPrimary(Lang.t("bridge.pair_start"),
                            disabled: bridge.opsDisabled) {
                    bridge.beginPairing()
                }
            } else {
                Text(Lang.t("bridge.hero_enable_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                if let reasonKey = bridge.stateReasonKey {
                    Text(Lang.t(reasonKey))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
        // 待配对会话更替（起新一轮/收敛清除）时勾
        // 选复位：授权勾选只属于其所属会话，不
        // 跨轮残留（挂点随合并页迁 hero，
        // 语义不变）。
        .onChange(of: bridge.pendingPairing?.id) { _ in
            ui.grantWrite = false
            ui.grantOps = false
            ui.grantUI = false
            ui.showQR = false
        }
    }

    /// 安全卡（272 批合并页，原安全子页整替
    /// 为主页卡）：指纹全值 + 已配对断开吊销
    /// （两段确认不变）/未配对吊销回执只显
    /// 此一处；授权不在此复述（只认权限行）。
    private var securityCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: Icons.lock)
                    .iconToken(.row, color: T.catDiag)
                Text(Lang.t("bridge.fingerprint"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(bridge.deviceFingerprint ?? "-")
                    .font(.system(size: f13,
                                  design: .monospaced))
                    .foregroundStyle(T.textSecondary)
            }
            if bridge.isPaired {
                Text(Lang.t("bridge.disconnect_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Button(ui.confirmRevoke
                       ? Lang.t(
                           "bridge.disconnect_confirm")
                       : Lang.t("bridge.disconnect")) {
                    if ui.confirmRevoke {
                        bridge.disconnectAndRevoke()
                        ui.confirmRevoke = false
                    } else {
                        ui.confirmRevoke = true
                    }
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.warning)
                .bridgeHitTarget()
                .accessibilityLabel(Lang.t(
                    "bridge.disconnect"))
                .accessibilityIdentifier(
                    "moment.safety.revoke")
            } else if let outcome =
                bridge.revokeOutcome {
                // 吊销回执唯一呈现点：未确认
                // warning 色如实示警。
                Text(Lang.t(revokeOutcomeKey(outcome)))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(
                        outcome == .unconfirmed
                        ? T.warning : T.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }

    /// 控制面组（四段差项批）：页副标题 +
    /// 连接（hero 唯一入口 + 安全卡）→ 权限
    /// 2×2 → 插件段 → 高级段；入口三行
    /// （权限段头/插件/高级）作各段段首行，
    /// 不另设重复入口卡。
    private var controlGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    Text(Lang.t(
                        "bridge.page_subtitle"))
                        .font(FontFactory.font(
                            size: f13,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                        .padding(.top, 12)
                    heroCard

                    // 客户端密钥一次性显示（内存不落盘），
                    // 点「我已保存」即清。
                    if let clientKey =
                        bridge.oneTimeClientKey {
                        VStack(alignment: .leading,
                               spacing: 10) {
                            Text(Lang.t("bridge.key_title"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Text(clientKey)
                                .font(.system(size: f13,
                                              design: .monospaced))
                                .foregroundStyle(T.textMain)
                                .textSelection(.enabled)
                            Text(Lang.t("bridge.key_note"))
                                .font(FontFactory.font(size: f12, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                            HStack(spacing: 16) {
                                Button(ui.keyCopied
                                       ? Lang.t("bridge.key_copied")
                                       : Lang.t("bridge.key_copy")) {
                                    UIPasteboard.general
                                        .string = clientKey
                                    ui.keyCopied = true
                                }
                                .font(FontFactory.font(size: f14, weight: .bold))
                                .foregroundStyle(T.accent)
                                .bridgeHitTarget()
                                Button(Lang.t("bridge.key_saved")) {
                                    bridge.dismissClientKey()
                                    ui.keyCopied = false
                                }
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(T.textMain)
                                .bridgeHitTarget()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 12)
                        // 密钥卡不可驱动（一期⑦）。
                        .accessibilityIdentifier(
                            "moment.safety.client-key")
                    }

                    // 待配对时指纹只在 hero 确认流
                    // 核对，安全卡暂退场不复述。
                    if bridge.pendingPairing == nil {
                        securityCard
                    }

                    permissionGrid
                    pluginSection
                    advancedSection

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 本面实际容器内容宽：sheet 传参优先，
    /// 整页认可用宽单源。
    private var pageContainerW: CGFloat {
        containerW ?? SubpageLayout.tier
            .usableContentWidth(.wide)
    }
    /// 双栏谓词认实际容器（272 批），槽距
    /// 与 HStack spacing 同读 groupGutter。
    private var wide: Bool {
        SubpageLayout.tier.twoColumn(
            containerW: pageContainerW,
            gutter: SubpageTier.groupGutter)
    }
    /// 左控制栏容器宽（双栏分栏后/单列整宽）。
    private var controlContainerW: CGFloat {
        SubpageLayout.tier.splitColumnWidth(
            containerW: pageContainerW,
            gutter: SubpageTier.groupGutter)
    }
    /// 右栏子页容器宽（与左栏同分栏账）。
    private var subContainerW: CGFloat {
        controlContainerW
    }
    private var entryDivider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
    /// AI 插件四层 2×2 格（扩展融合批）：
    /// 盾形组头 + 眼/铅笔/扳手/点按光标正式
    /// 符号整组，授予态与一句说明逐格呈现；
    /// 调整钮原地补授/收回，不换密钥。应用
    /// 权限不在此面（设置权限组）。
    private var permissionGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                PermGlyphIcon(glyph: .shield)
                    .frame(width: 28, height: 28)
                Text(Lang.t(
                    "bridge.group_permissions"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                // 调整钮恒在（融合差项批）：未配
                // 对时禁用呈现，配对后原地补授/
                // 收回不换密钥；与设置应用权限
                // 面不共用开关。
                Button(Lang.t(
                    "bridge.permission_adjust")) {
                    ui.confirmAdjust = true
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(bridge.isPaired
                    ? T.accent : T.textSecondary)
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .background(
                    (bridge.isPaired
                        ? T.accent : T.textSecondary)
                        .opacity(T.capsuleTintOpacity),
                    in: Capsule())
                .bridgeHitTarget()
                .disabled(!bridge.isPaired)
            }
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
            ], spacing: 12) {
                permCell(.eye, "read",
                         "bridge.pair_cap_view_note")
                permCell(.pencil, "write",
                         "bridge.pair_cap_edit_note")
                permCell(.wrench, "ops",
                         "bridge.pair_cap_maintain_note")
                permCell(.cursor, "ui",
                         "bridge.pair_cap_uidrive_note")
            }
            Text(Lang.t("bridge.perm_split_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
        }
        .padding(.top, 24)
        .sheet(isPresented: $ui.confirmAdjust) {
            BridgeScopeEditorView(bridge: bridge)
                .presentationDetents(
                    [.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func permCell(
        _ glyph: PermGlyph, _ scope: String,
        _ noteKey: String) -> some View {
        let granted = bridge.isPaired
            && (scope == "read"
                || bridge.scopes.contains(scope))
        return VStack(alignment: .leading,
                      spacing: 6) {
            HStack(spacing: 8) {
                PermGlyphIcon(glyph: glyph)
                    .frame(width: 28, height: 28)
                Text(scopeName(scope))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(Lang.t(granted
                    ? "bridge.plugin_scope_granted"
                    : "bridge.plugin_scope_not_granted"))
                    .font(FontFactory.font(
                        size: f12, weight: .bold))
                    .foregroundStyle(granted
                        ? T.success : T.textSecondary)
            }
            Text(Lang.t(noteKey))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.glassLabel)
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        // 未授格弱化（半屏审计补差）：整格降
        // 透明，已授格保持全强度对照。
        .opacity(granted ? 1 : 0.55)
    }
    /// 插件段（四段差项批）：段首入口行
    /// 插件（摘要）+ 三行天气（已安装呈现，
    /// 配置 secret 不先行，点按入天气页）/
    /// 插件商店件数/已安装件数，直达对应
    /// 分段。
    private var pluginSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: Lang.t(
                Sub.plugins.pageTitleKey))
            VStack(spacing: 0) {
                SetRow(
                    title: Lang.t(
                        Sub.plugins.pageTitleKey),
                    meta: pluginsSummary,
                    icon: Icons.puzzlePiece,
                    iconColor: T.catConnector,
                    chevron: !wide,
                    selected: wide
                        && nav.wideSub == .plugins) {
                    openPlugins(.installed)
                }
                entryDivider
                SetRow(
                    title: Lang.t("settings.weather"),
                    meta: Lang.t(
                        "bridge.weather_installed_note"),
                    icon: Icons.cloudSun,
                    iconColor: T.catCreate,
                    chevron: !wide,
                    selected: wide
                        && nav.wideSub == .weather) {
                    openSub(.weather)
                }
                entryDivider
                SetRow(
                    title: Lang.t(
                        "bridge.plugin_store_title"),
                    meta: Lang.tf(
                        "bridge.store_count_row",
                        ["count":
                            "\(pluginStore.indexEntries.count)"]),
                    icon: Icons.puzzlePiece,
                    iconColor: T.catConnector,
                    chevron: !wide) {
                    openPlugins(.index)
                }
                entryDivider
                SetRow(
                    title: Lang.t(
                        "bridge.plugin_tab_installed"),
                    meta: Lang.tf(
                        "bridge.installed_count_row",
                        ["count":
                            "\(pluginStore.installed.count)"]),
                    icon: Icons.checklist,
                    iconColor: T.catConnector,
                    chevron: !wide) {
                    openPlugins(.installed)
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    /// 高级段（四段差项批）：段首入口行
    /// 高级（队列+首条调用摘要）+ 两行
    /// 自动化（入运行状态面）/记录与诊断
    /// （入诊断页扩展面 .ext）。
    private var advancedSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: Lang.t(
                "bridge.advanced_title"))
            VStack(spacing: 0) {
                SetRow(
                    title: Lang.t(
                        "bridge.advanced_title"),
                    meta: statusSummary,
                    warnSuffix: queueWarnSuffix,
                    icon: "", glyph: .wrench,
                    iconColor: T.catDiag,
                    chevron: !wide,
                    selected: wide
                        && nav.wideSub == .status) {
                    openSub(.status)
                }
                entryDivider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_automation"),
                    meta: Lang.t(
                        "bridge.adv_shortcuts_list"),
                    icon: Icons.shortcuts,
                    iconColor: T.catOps,
                    chevron: !wide) {
                    openSub(.status)
                }
                entryDivider
                SetRow(
                    title: Lang.t(
                        "bridge.records_diag_title"),
                    meta: Lang.t("diag.entry_sub"),
                    icon: Icons.stethoscope,
                    iconColor: T.catDiag,
                    chevron: !wide,
                    selected: wide
                        && nav.wideSub == .diag) {
                    openSub(.diag)
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private func openPlugins(
        _ tab: BridgePluginSectionView.Tab) {
        nav.pluginTab = tab
        nav.pluginTabNonce += 1
        openSub(.plugins)
    }
    private var queueWarnSuffix: String? {
        guard let q = bridge.queueStatus,
              q.failed > 0 else { return nil }
        return Lang.tf("bridge.queue_failed_suffix",
                       ["count": "\(q.failed)"])
    }
    /// 首条调用摘要（272 批并入高级行摘要，
    /// 无调用不显、不另设动态行/空态）。
    private var firstCallSummary: String? {
        guard let call = bridge.recentCalls.first
        else { return nil }
        return Lang.tf(
            "bridge.first_call_line",
            ["source": BridgeCallLabel
                .source(call.source),
             "tool": Lang.t("tool." + call.tool),
             "result": BridgeCallLabel
                .result(call.code)])
    }
    /// 运行状态五组：独立文件承
    /// 运行状态/自动化/通知与灵动岛/记录/开发者；
    /// 状态组单队列卡满栏宽，不再认容器阈值
    /// 并排（272 批调用卡退役）。
    private var statusGroup: some View {
        BridgeStatusView()
    }

    var body: some View {
        ChromeView(title: Lang.t("bridge.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双栏左主右子：左控制面（状态/
                // 入口/权限行），右当前子页；单列
                // 只呈控制面、子页 push。谓词认实
                // 际容器宽（272 批），槽距单源。
                if wide {
                    HStack(alignment: .top,
                           spacing: SubpageTier
                            .groupGutter) {
                        controlGroup
                        subContent(nav.wideSub)
                            .id(nav.wideSub)
                            .transition(
                                SubpageTransition.fade)
                            .animation(
                                SubpageTransition.animation,
                                value: nav.wideSub)
                    }
                    .settingsContentFrame(.wide)
                } else {
                    controlGroup
                        .settingsContentFrame(.wide)
                }
            }
        }
        // 子页目的地：body 直挂 item 单份表示
        // （守 fix_settings_tap_dead 红线，与
        // BridgeStatusView 同形）；返回认子页
        // ChromeView 返回钮 dismiss，route 经
        // 绑定回写清零。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            subPage(sub)
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET bridge enter")
            if containerW != nil {
                SubpageLayout.logDecision(
                    column: .wide,
                    page: Lang.t("bridge.title"),
                    containerW: pageContainerW,
                    src: "bridge-sheet")
            }
            // 进页校准：配对状态以中继事实为准，
            // 不等前台轮询窗口（定案
            // fix_bridge_pairing_state.md）。
            bridge.revalidatePairing()
            pluginStore.reload()
            pluginStore.refreshIndex()
        }
        .onDisappear {
            ui.confirmRevoke = false
        }
        // 自检锚：结构直读协调器，配对/吊销不代行；
        // dismiss 即返回钮 onBack 本人（产品路径）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.bridge", kind: "page",
                instance: "-",
                actions: [
                    "dismiss": { _ in dismiss() },
                ],
                state: [
                    "enabled": {
                        bridge.enabled
                            ? "true" : "false"
                    },
                    "linkState": { bridge.linkState },
                    "paired": {
                        bridge.isPaired
                            ? "true" : "false"
                    },
                    "scopes": {
                        bridge.scopes
                            .sorted()
                            .joined(separator: ",")
                    },
                    // 调用记录条数直读（数据面
                    // 锚）：限高量测三态回读已随
                    // 一卡式重构整体退役。
                    "callsCount": {
                        "\(bridge.recentCalls.count)"
                    },
                ])
        })
    }

private func openSub(_ sub: Sub) {
        if wide {
            SubpageTransition.perform {
                nav.wideSub = sub
            }
        } else {
            nav.open(sub)
        }
    }

    private var pluginsSummary: String {
        Lang.tf("bridge.plugins_summary_full", [
            "installed":
                "\(pluginStore.installed.count)",
            "enabled": "\(pluginStore.installed.filter(\.enabled).count)",
            "updates": "\(pluginStore.updateCount)",
            "store":
                "\(pluginStore.indexEntries.count)"])
    }

    /// 高级行摘要：队列一句 + 首条调用一句
    /// （272 批动态行退役后并入此行）。
    private var statusSummary: String {
        let queue: String
        if let q = bridge.queueStatus,
           q.pending + q.done + q.failed
               + q.expired > 0 {
            queue = Lang.tf("bridge.queue_status", [
                "pending": "\(q.pending)",
                "done": "\(q.done)",
                "failed": "\(q.failed)"])
        } else {
            queue = Lang.t("bridge.queue_empty")
        }
        guard let first = firstCallSummary
        else { return queue }
        return queue + "\n" + first
    }

    /// 子页内容单点（宽屏右栏/单列 push 共用）：
    /// 子面容器宽认所在栏（右栏分栏宽/push 整
    /// 宽，单列时二者同值），不直喂整窗谓词。
    @ViewBuilder
    private func subContent(_ sub: Sub) -> some View {
        switch sub {
        case .plugins:
            BridgePluginSectionView(
                containerW: subContainerW,
                initialTab: nav.pluginTab)
                .id("plugins-\(nav.pluginTabNonce)")
                .frame(maxWidth: .infinity,
                       alignment: .leading)
        case .status:
            statusGroup
        case .weather:
            WeatherView()
        case .diag:
            // 诊断入口归扩展高级段：同一引擎
            // 扩展面 .ext；library 未接线时回落
            // 运行状态记录面，不假入口。
            if let library = bridge.library {
                DiagView(library: library,
                         initialCategory: .ext)
            } else {
                statusGroup
            }
        }
    }

    @ViewBuilder
    private func subPage(_ sub: Sub) -> some View {
        // 天气/诊断页自带 ChromeView，不再套
        // 子页壳免双页头。
        if sub == .weather || sub == .diag {
            subContent(sub)
        } else {
            BridgeSubPage(
                title: Lang.t(sub.pageTitleKey)) {
                subContent(sub)
            }
        }
    }

    /// 子页：插件/运行状态/天气/诊断
    /// （四段差项批天气与诊断入口入扩展页；
    /// 配对子页已撤、路由零残留）。
    enum Sub: Identifiable, Hashable {
        case plugins
        case status
        case weather
        case diag
        var id: String {
            switch self {
            case .plugins: return "plugins"
            case .status: return "status"
            case .weather: return "weather"
            case .diag: return "diag"
            }
        }
        var pageTitleKey: String {
            switch self {
            case .plugins:
                return "bridge.plugins_title"
            case .status:
                return "bridge.adv_status"
            case .weather:
                return "settings.weather"
            case .diag:
                return "bridge.records_diag_title"
            }
        }
    }

}

/// 扩展子页壳：返回 dismiss，内容 subContent。
private struct BridgeSubPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        ChromeView(title: title,
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                content()
                    .settingsContentFrame(.wide)
            }
        }
    }
}
