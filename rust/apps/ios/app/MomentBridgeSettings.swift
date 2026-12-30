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
    var initialSub: Sub? = nil // 深链初始子页
    /// 反向互链跳应用权限页（2026-12-28）：
    /// AI 权限卡底句内「应用权限」成链，
    /// 路由认设置面 onRoute 单点。
    var onOpenPermissions: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @ObservedObject var bridge =
        BridgeCoordinator.shared
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @StateObject var ui = BridgeSettingsUI()
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var cardStyleStore =
        CardStyleStore.shared
    @StateObject private var nav: BridgeNav
    init(containerW: CGFloat? = nil,
         initialSub: Sub? = nil,
         onOpenPermissions: (() -> Void)? = nil) {
        self.containerW = containerW
        self.initialSub = initialSub
        self.onOpenPermissions = onOpenPermissions
        _nav = StateObject(wrappedValue:
            BridgeNav(initial: initialSub)) }
    @ObservedObject private var duo = DuoChrome.shared
    /// 插件专属页锤子菜单三选一，默认商店；
    /// A/B/C 锤子只在插件子页自有页眉，D 右
    /// 栏去页眉后入右栏内容顶行，不寄居主眉。
    /// route 单源（2026-12-29 分档整替，wideSub
    /// 退役）：A/B/C route 驱动 push，D route
    /// 驱动右栏，旋转跨档同一 route 迁移不丢。

    final class BridgeNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        init(initial: Sub? = nil) {
            switch SimScene.current {
            case "subpage-bridge-status":
                route = .status
            case "subpage-bridge-plugins":
                route = .plugins
            case "subpage-bridge-diag":
                route = .diag
            default: break
            }
            if let initial { route = initial }
        }
        #else
        init(initial: Sub? = nil) { route = initial }
        #endif
        @Published var pluginPage: PluginPage = .store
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
                        pairCapsule(badge, T.accentFg)
                    }
                }
                Text(note)
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(T.switchOn)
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

    /// 状态 hero 卡：合成状态 + 启用开关 +
    /// 连接唯一入口，吊销/授权不复述。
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
                    .tint(T.switchOn)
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

    /// 安全卡：指纹全值 + 断开吊销/回执。
    private var securityCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: Icons.lock)
                    .iconToken(.row, color: T.iconSafe)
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

    /// 主页左栏（分档归栏）：hero 连接唯一
    /// 入口 + 密钥卡 + 安全卡；B/C 特性双列
    /// 左栏、D 左主上段、A 单列上段同体。
    private var leftGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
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
                                .foregroundStyle(T.accentFg)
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

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 主页右栏（分档归栏）：权限 2×2 + 插件/
    /// 后台入口。B/C/D 未配对权限空态常驻
    /// （四格未授 + 未确认授权范围一句，栏不
    /// 塌陷）；A 单列未配对隐藏不占位。
    private func rightGroup(
        resident: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if bridge.isPaired || resident {
                permissionGrid
                    .transition(reduceMotion
                        ? AnyTransition.opacity
                        : AnyTransition.asymmetric(
                            insertion: .opacity
                                .combined(with:
                                    .offset(y: 8)),
                            removal: .opacity
                                .combined(with:
                                    .offset(y: -8))))
            }
            pluginSection
            advancedSection
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.easeOut(duration: 0.22),
                   value: bridge.isPaired)
    }

    /// 单列/左主整组：左栏上、右栏下同序。
    private func controlGroup(
        resident: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            leftGroup
            rightGroup(resident: resident)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 本面实际容器内容宽：sheet 传参优先，
    /// 整页认可用宽单源。
    private var pageContainerW: CGFloat {
        containerW ?? SubpageLayout.tier
            .usableContentWidth(.wide)
    }
    /// 分档谓词单源：容器 W=整页可用宽、
    /// H=窗高（sheet 宿主时 W 认传参容器）。
    private var extTier: ExtensionTier {
        ExtensionTier(containerW: pageContainerW,
                      containerH: duo.winSize.height)
    }
    /// D 条件左主右子：仅 D 且 route 已选子
    /// 页才主从；D 未选呈 B/C 同式特性双列
    /// 主页，点入口 route 入位即切主从。
    private var masterDetail: Bool {
        extTier.masterDetail && nav.route != nil
    }
    /// 分栏后单栏容器宽（等宽分栏；A 整宽）。
    /// hero 配对流与 D 右栏子页同认此宽判内
    /// 双列，不再叠嵌套内距。
    private var controlContainerW: CGFloat {
        SubpageLayout.tier.splitColumnWidth(
            containerW: pageContainerW,
            gutter: SubpageTier.groupGutter)
    }
    private var entryDivider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
    /// AI 权限卡：调整钮行 + 2×2 格。
    private var permissionGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 调整钮仅配对时显；未配对空态常驻
            // 只呈四格未授 + 未确认授权范围。
            if bridge.isPaired {
            HStack(spacing: 8) {
                Spacer()
                Button(Lang.t(
                    "bridge.permission_adjust")) {
                    ui.confirmAdjust = true
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accentFg)
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .background(
                    T.accent.opacity(
                        T.capsuleTintOpacity),
                    in: Capsule())
                .bridgeHitTarget()
            }
            } else {
                Text(Lang.t("bridge.scopes_none"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
            ], spacing: 10) {
                permCell(.eye, "read", .lock)
                permCell(.pencil, "write", .lock)
                permCell(.wrench, "ops", .none)
                permCell(.cursor, "ui", .shield)
            }
            CrossLinkLine(
                line: Lang.t("perm.reverse_line"),
                link: Lang.t("perm.app_title"),
                action: onOpenPermissions)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
        .sheet(isPresented: $ui.confirmAdjust) {
            BridgeScopeEditorView(bridge: bridge)
                .presentationDetents(
                    [.medium, .large])
                .presentationDragIndicator(.visible)
                // 全透异常唯一修复（2026-12-28
                // 对照定因：详情此前有 T.bg 呈现
                // 底故无异常，本面此前无
                // presentationBackground 且内容
                // 根无底，系统玻璃 sheet 横屏满幅
                // 透出双栏底页重叠；补同款 T.bg
                // 实底遮蔽，不动其他弹窗材质）。
                .presentationBackground(T.bg)
        }
    }

    private func permCell(
        _ glyph: PermGlyph, _ scope: String,
        _ exclusion: PermExclusionKind) -> some View {
        let granted = bridge.isPaired
            && (scope == "read"
                || bridge.scopes.contains(scope))
        return HStack(spacing: 10) {
            ZStack(alignment: .bottomTrailing) {
                PermGlyphIcon(
                    glyph: glyph,
                    colorOverride: granted
                        ? nil : T.textSecondary,
                    size: 34)
                    .frame(width: 38, height: 38)
                if exclusion != .none {
                    PermExclusionBadge(
                            kind: exclusion,
                            granted: granted)
                        .offset(x: 4, y: 4)
                }
            }
            Text(scopeName(scope))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(granted
                    ? T.textMain : T.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Spacer(minLength: 4)
            PermGrantCheck(granted: granted)
        }
        .frame(maxWidth: .infinity,
               minHeight: 64,
               alignment: .leading)
        .padding(.horizontal, 12)
        // 格内去独立 glassCard：中性淡染底
        // 圆角，半径认外卡同心派生；未授底
        // 更淡贴合禁止态。
        .background(
            T.textSecondary.opacity(granted
                ? T.capsuleTintOpacity
                : T.capsuleTintOpacity / 2),
            in: RoundedRectangle(
                cornerRadius: Radius.concentric(
                    outer: Radius.panel,
                    inset: 16)))
        // 视觉去已授/未授字，读屏语义保留。
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            scopeName(scope) + "，"
            + Lang.t(granted
                ? "bridge.plugin_scope_granted"
                : "bridge.plugin_scope_not_granted"))
    }

    /// 插件入口卡：插件行只留可更新胶囊；
    /// 卡片样式行状态认生效样式名（停用/卸载
    /// 回落默认，派生认 CardStyleSelection）。
    private var pluginSection: some View {
        VStack(spacing: 0) {
            SetRow(
                title: Lang.t(
                    Sub.plugins.pageTitleKey),
                statusBadge: pluginsUpdateBadge,
                icon: Icons.puzzlePiece,
                iconColor: T.iconPlugin,
                chevron: !masterDetail,
                selected: masterDetail
                    && nav.route == .plugins) {
                openSub(.plugins)
            }
            entryDivider
            SetRow(
                title: Lang.t(
                    Sub.cardStyle.pageTitleKey),
                status: cardStyleStatus,
                icon: Icons.paintpalette,
                iconColor: T.iconCreate,
                chevron: !masterDetail,
                selected: masterDetail
                    && nav.route == .cardStyle) {
                openSub(.cardStyle)
            }
        }
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }

    private var cardStyleStatus: String {
        let options = CardStyleStore.options(
            installed: pluginStore.installed)
        let effective = CardStyleSelection
            .effectiveId(
                selected: cardStyleStore.selectedId,
                options: options)
        return options.first { $0.id == effective }?
            .name
            ?? Lang.t("bridge.card_style_default")
    }
    /// 后台任务 + 记录与诊断入口卡。
    private var advancedSection: some View {
        VStack(spacing: 0) {
            SetRow(
                title: Lang.t(
                    "bridge.background_tasks"),
                status: statusSummary,
                icon: "", glyph: .wrench,
                iconColor: T.iconData,
                chevron: !masterDetail,
                selected: masterDetail
                    && nav.route == .status) {
                openSub(.status)
            }
            entryDivider
            SetRow(
                title: Lang.t(
                    "bridge.records_diag_title"),
                icon: Icons.stethoscope,
                iconColor: T.iconDiag,
                chevron: !masterDetail,
                selected: masterDetail
                    && nav.route == .diag) {
                openSub(.diag)
            }
        }
        .glassCard(radius: Radius.panel)
        .padding(.top, 12)
    }
    /// 首条调用摘要（272 批并入后台任务行状态，
    /// 无调用不显、不另设动态行/空态）。
    private var firstCallSummary:
        (text: String, atMs: Int64)? {
        guard let call = bridge.recentCalls.first
        else { return nil }
        return (Lang.tf(
            "bridge.first_call_line",
            ["source": BridgeCallLabel
                .source(call.source),
             "tool": Lang.t("tool." + call.tool),
             "result": BridgeCallLabel
                .result(call.code)]),
            call.atMs)
    }
    private func statusGroup(
        embedded: Bool) -> some View {
        BridgeStatusView(
            containerW: embedded
                ? controlContainerW : pageContainerW,
            containerH: duo.winSize.height)
    }

    var body: some View {
        // 主眉恒无锤子寄居：锤子只在插件子页
        // 自有页眉（A/B/C）或 D 右栏内容顶行。
        ChromeView(title: Lang.t("bridge.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 分档组装：A 单列；B/C（及 D 未
                // 选子页）特性双列左 hero+安全、
                // 右权限+入口，子页 push 整页；
                // D 已选左主（整组）右子（去自有
                // 页眉、去嵌套内距，栏宽判内双列）。
                if masterDetail, let route = nav.route {
                    SubpageTwoColumn(
                        gutter: SubpageTier
                            .groupGutter) {
                        controlGroup(resident: true)
                    } right: {
                        subContent(route,
                                   embedded: true)
                            .id(route)
                            .transition(
                                SubpageTransition.fade)
                            .animation(
                                SubpageTransition.animation,
                                value: route)
                    }
                    .settingsContentFrame(.wide)
                } else if extTier == .a {
                    controlGroup(resident: false)
                        .settingsContentFrame(.wide)
                } else {
                    SubpageTwoColumn(
                        gutter: SubpageTier
                            .groupGutter) {
                        leftGroup
                    } right: {
                        rightGroup(resident: true)
                    }
                    .settingsContentFrame(.wide)
                }
            }
        }
        // route 单源迁移：D 目的地恒 nil（右栏
        // 呈现），跨档入 D 时系统 pop 回写 nil
        // 不清 route；A/B/C 目的地认 route，
        // 跨档出 D 自动 push 同一子页，用户返
        // 回回写 nil 才清 route。
        .navigationDestination(item: Binding(
            get: { extTier.masterDetail
                ? nil : nav.route },
            set: { if !extTier.masterDetail {
                nav.route = $0 } })) { sub in
            subPage(sub)
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET bridge enter")
            SubpageLayout.logDecision(
                column: .wide,
                page: Lang.t("bridge.title"),
                containerW: pageContainerW,
                src: containerW != nil
                    ? "bridge-sheet" : "bridge-ext",
                extTier: extTier)
            // 进页校准：配对状态以中继事实为准，
            // 不等前台轮询窗口（定案
            // fix_bridge_pairing_state.md）。
            bridge.revalidatePairing()
            pluginStore.reload()
            pluginStore.refreshIndex()
        }
        .onChange(of: duo.winSize) { _ in
            SubpageLayout.logDecision(
                column: .wide,
                page: Lang.t("bridge.title"),
                containerW: pageContainerW,
                src: "bridge-ext", extTier: extTier)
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
                    "extTier": { extTier.name },
                    "route": { nav.route?.id ?? "" },
                ])
        })
    }

private func openSub(_ sub: Sub) {
        // route 单写点：A/B/C push、D 右栏，
        // 呈现形态由分档派生不另存状态。
        nav.open(sub)
    }

    /// 插件行状态只留可更新：认
    /// store.updateCount，=0 整胶囊隐藏。
    private var pluginsUpdateBadge: String? {
        guard pluginStore.updateCount > 0
        else { return nil }
        return Lang.tf(
            "bridge.plugins_update_badge",
            ["updates":
                "\(pluginStore.updateCount)"])
    }

    /// 后台行状态只显时序最新一条：队列
    /// （计数>0，时刻 queueStatusAt）与最近
    /// 调用（atMs）竞时，缺戳降级最旧、同刻
    /// 队列优先，两路皆无 nil 隐藏。
    private var statusSummary: String? {
        var queue: (text: String, atMs: Int64)?
        if let q = bridge.queueStatus,
           q.pending + q.done + q.failed
               + q.expired > 0 {
            queue = (Lang.tf("bridge.queue_status", [
                "pending": "\(q.pending)",
                "done": "\(q.done)",
                "failed": "\(q.failed)"]),
                bridge.queueStatusAt.map {
                    Int64($0.timeIntervalSince1970
                          * 1000)
                } ?? 0)
        }
        let call = firstCallSummary
        switch (queue, call) {
        case let (q?, c?):
            return q.atMs >= c.atMs ? q.text : c.text
        case let (q?, nil):
            return q.text
        case let (nil, c?):
            return c.text
        case (nil, nil):
            return nil
        }
    }

    /// 插件页锤子菜单钮（2026-12-28）：玻璃
    /// 圆钮类编辑页更多钮，菜单三项当前项
    /// 打勾，点选切专属页；三页恒在可再切。
    private var pluginPageMenu: some View {
        Menu {
            ForEach(PluginPage.allCases,
                    id: \.self) { p in
                Button {
                    withAnimation(
                        .easeInOut(duration: 0.25)) {
                        nav.pluginPage = p
                    }
                } label: {
                    if p == nav.pluginPage {
                        Label(Lang.t(p.titleKey),
                              systemImage:
                                Icons.checkmark)
                    } else {
                        Text(Lang.t(p.titleKey))
                    }
                }
            }
        } label: {
            // 字形盒 22 同自绘图标族、乘
            // chromeScale 同铬面图标缩放。
            HammerSparkIcon(
                size: 22 * SubpageLayout
                    .tier.chromeScale)
                .frame(
                    width: IconToken.chrome
                        .slotSize(
                            scale: SubpageLayout
                                .tier.chromeScale),
                    height: IconToken.chrome
                        .slotSize(
                            scale: SubpageLayout
                                .tier.chromeScale))
                .glassControl(radius: Radius.pill)
        }
        .accessibilityLabel(Lang.t(
            "bridge.plugin_page_menu_aria"))
    }

    /// 子页内容单点：embedded=D 右栏（容器认
    /// 栏宽、去自有页眉/嵌套内距），否则 push
    /// 整页（容器认整页可用宽、诊断自带页眉）。
    @ViewBuilder
    private func subContent(
        _ sub: Sub, embedded: Bool) -> some View {
        switch sub {
        case .plugins:
            BridgePluginSectionView(
                containerW: embedded
                    ? controlContainerW
                    : pageContainerW,
                containerH: duo.winSize.height,
                embeddedMenu: embedded
                    ? AnyView(pluginPageMenu) : nil,
                page: $nav.pluginPage)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
        case .cardStyle:
            CardStyleSettingsView(
                containerW: embedded
                    ? controlContainerW
                    : pageContainerW)
        case .status:
            statusGroup(embedded: embedded)
        case .diag:
            if let library = bridge.library {
                DiagView(library: library,
                    initialCategory: .ext,
                    containerW: embedded
                        ? controlContainerW : nil,
                    containerH: duo.winSize.height,
                    embedded: embedded)
            } else {
                statusGroup(embedded: embedded)
            }
        }
    }

    @ViewBuilder
    private func subPage(_ sub: Sub) -> some View {
        if sub == .diag {
            subContent(sub, embedded: false)
        } else {
            BridgeSubPage(
                title: Lang.t(sub.pageTitleKey),
                trailing: sub == .plugins
                    ? AnyView(pluginPageMenu)
                    : nil) {
                subContent(sub, embedded: false)
            }
        }
    }

    /// 子页：插件/卡片样式/后台任务/诊断
    /// （天气独立页已删、归天气插件详情；
    /// 配对子页已撤、路由零残留）。
    enum Sub: Identifiable, Hashable {
        case plugins
        case cardStyle
        case status
        case diag
        var id: String {
            switch self {
            case .plugins: return "plugins"
            case .cardStyle: return "card-style"
            case .status: return "status"
            case .diag: return "diag"
            }
        }
        var pageTitleKey: String {
            switch self {
            case .plugins:
                return "bridge.plugins_title"
            case .cardStyle:
                return "bridge.card_style_title"
            case .status:
                return "bridge.background_tasks"
            case .diag:
                return "bridge.records_diag_title"
            }
        }
    }

}

/// 扩展子页壳：返回 dismiss，内容 subContent。
private struct BridgeSubPage<Content: View>: View {
    let title: String
    var trailing: AnyView? = nil
    @ViewBuilder let content: () -> Content
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        ChromeView(title: title,
                   onBack: { dismiss() },
                   trailing: trailing,
                   column: .wide) {
            ScrollView {
                content()
                    .settingsContentFrame(.wide)
            }
        }
    }
}
