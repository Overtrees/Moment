// ── Moment 扩展设置页 ──
// ChromeView + glassCard 行式布局；开关默认关。
// 配对全流程在本页确认（中继校验单点），授权
// 恒为机主显式点按；二维码为替代确认通道。

import SwiftUI
import UIKit

struct BridgeSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var bridge =
        BridgeCoordinator.shared
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var ui = BridgeSettingsUI()
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @StateObject private var nav = BridgeNav()
    /// 宽屏右栏当前子页（左主右子）：单列走
    /// nav.route push，宽屏点入口只换右栏。

    final class BridgeNav: ObservableObject {
        @Published var wideSub: Sub = .plugins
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
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f20: CGFloat {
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
    }

    /// 状态/必选胶囊（方案 A 单卡聚焦）：淡染
    /// 底 + 同色字，状态与必选同组件单源。
    private func pairCapsule(_ text: String,
                             _ color: Color) -> some View {
        Text(text)
            .font(FontFactory.font(size: f12, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color.opacity(0.12), in: Capsule())
    }

    /// 全宽主按钮（方案 A）：确认/重新开始/
    /// 开始配对同组件，accent 实心白字。
    private func pairPrimary(_ title: String,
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
    private func scopeRow(icon: String, name: String,
                          note: String,
                          badge: String? = nil,
                          warning: Bool = false,
                          isOn: Binding<Bool>,
                          disabled: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: icon)
                .font(FontFactory.font(size: f20, weight: .regular))
                .foregroundStyle(warning
                    ? T.warning : T.panelIcon)
                .frame(width: 28)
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
    private func scopeName(_ scope: String) -> String {
        switch scope {
        case "read": return Lang.t("bridge.cap_view")
        case "write": return Lang.t("bridge.cap_edit")
        case "ops": return Lang.t("bridge.cap_maintain")
        case "ui": return Lang.t("bridge.cap_uidrive")
        default: return scope
        }
    }

    private var overviewNote: String {
        if bridge.scopes.isEmpty {
            return Lang.t("bridge.overview_note")
        }
        var parts = [Lang.tf(
            "bridge.overview_note_granted",
            ["names": bridge.scopes.map(scopeName)
                .joined(separator: " · ")])]
        if !bridge.ungrantedScopes.isEmpty {
            parts.append(Lang.tf(
                "bridge.overview_note_ungranted",
                ["names": bridge.ungrantedScopes
                    .map(scopeName)
                    .joined(separator: " · ")]))
        }
        return parts.joined(separator: " ")
    }

    /// 吊销回执文案键映射（桥呈现小批 ①）：回执
    /// 状态源在协调器 revokeOutcome，本页只映射
    /// 呈现；未确认的警示色在渲染点按态取。
    private func revokeOutcomeKey(
        _ outcome: BridgeRevokeOutcome) -> String {
        switch outcome {
        case .pending: return "bridge.revoke_pending"
        case .confirmed: return "bridge.revoke_confirmed"
        case .unconfirmed:
            return "bridge.revoke_unconfirmed"
        }
    }

    private var timeText: (Int64) -> String {
        { ms in
            let f = DateFormatter()
            f.dateFormat = "HH:mm:ss"
            return f.string(
                from: Date(timeIntervalSince1970:
                    Double(ms) / 1000))
        }
    }

    /// 有效期短时刻（方案 A 胶囊行：HH:mm）。
    private var shortTimeText: (Int64) -> String {
        { ms in
            let f = DateFormatter()
            f.dateFormat = "HH:mm"
            return f.string(
                from: Date(timeIntervalSince1970:
                    Double(ms) / 1000))
        }
    }

    /// 控制面组：连接/配对/权限 + 子页入口，
    /// 组头 SectionHeader 单源、组内卡距 12。
    private var controlGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 副标题保留 MCP 协议字样。
                    Text(Lang.t("bridge.subtitle"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .padding(.horizontal, 16)
                    // 未配对引导卡，配对后退场。
                    if !bridge.isPaired {
                        VStack(alignment: .leading,
                               spacing: 4) {
                            Text(Lang.t("bridge.guide_title"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Text(Lang.t("bridge.guide_note"))
                                .font(FontFactory.font(size: f12, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 12)
                    }
                    // 组一连接状态：开关+链路同卡。
                    SectionHeader(
                        text: Lang.t(
                            "bridge.group_connection"),
                        topPad: bridge.isPaired ? 4 : 24)
                    // 开关卡：系统 Toggle（行为等价、
                    // 系统更优口径），默认关。
                    VStack(alignment: .leading,
                           spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading,
                               spacing: 4) {
                            Text(Lang.t("bridge.enable"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Text(Lang.t("bridge.enable_note"))
                                .font(FontFactory.font(size: f12, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { bridge.enabled },
                            set: { bridge.setEnabled($0) }))
                            .labelsHidden()
                            // P-06：空标题 Toggle 补标签。
                            .accessibilityLabel(
                                Lang.t("bridge.enable"))
                    }
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 0.5)
                    // 状态词 linkStateKey 同源，断开
                    // 原因 stateReasonKey 有值才显。
                    HStack {
                        Text(Lang.t("bridge.link_status"))
                            .font(FontFactory.font(size: f14, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Text(Lang.t(bridge.linkStateKey))
                            .font(FontFactory.font(size: f13, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    if let reasonKey =
                        bridge.stateReasonKey {
                        Text(Lang.t(reasonKey))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)

                    // 组二「配对」：设备指纹与配对卡
                    // 同组，密钥卡紧随配对卡（下）。
                    SectionHeader(
                        text: Lang.t(
                            "bridge.group_pairing"))
                    // 待配对时指纹大字在配对卡内，
                    // 设备指纹卡同值重复、暂隐。
                    if bridge.pendingPairing == nil {
                    HStack {
                        Text(Lang.t("bridge.fingerprint"))
                            .font(FontFactory.font(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Text(bridge.deviceFingerprint ?? "-")
                            .font(.system(size: f13,
                                          design: .monospaced))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    }

                    pairingSection
                        .padding(.top, 12)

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
                                Button(Lang.t("bridge.key_saved")) {
                                    bridge.dismissClientKey()
                                    ui.keyCopied = false
                                }
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(T.textMain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 12)
                    }

                    // 组三「权限」：已授权能力行内状
                    // 态（合并卡拆出，描述动态口径
                    // 不变，见 permissionSection）。
                    SectionHeader(
                        text: Lang.t(
                            "bridge.group_permissions"))
                    permissionSection

                    // 子页入口两行（入口+状态摘要）。
                    VStack(spacing: 0) {
                        SetRow(
                            title: Lang.t(
                                Sub.plugins.pageTitleKey),
                            meta: pluginsSummary,
                            chevron: !SubpageLayout.tier
                                .bridgeTwoColumn) {
                            openSub(.plugins)
                        }
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(height: 0.5)
                            .padding(.horizontal, 16)
                        SetRow(
                            title: Lang.t(
                                Sub.advanced.pageTitleKey),
                            meta: advancedSummary,
                            chevron: !SubpageLayout.tier
                                .bridgeTwoColumn) {
                            openSub(.advanced)
                        }
                    }
                    .glassCard(radius: Radius.panel)
                    .padding(.top, 24)

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 高级组：通知/队列/最近调用监控面。
    private var advancedGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(
                        text: Lang.t(
                            Sub.advanced.pageTitleKey),
                        topPad: 4)
                    // 通知开关：开启时才请求授权。
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading,
                               spacing: 4) {
                            Text(Lang.t("bridge.notify"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Text(Lang.t("bridge.notify_note"))
                                .font(FontFactory.font(size: f12, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { MomentLiveOps.notifyEnabled },
                            set: { MomentLiveOps.setNotifyEnabled($0) }))
                            .labelsHidden()
                            // P-06：空标题 Toggle 补标签。
                            .accessibilityLabel(
                                Lang.t("bridge.notify"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    // 离线队列+快捷指令独立卡。
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Lang.t("bridge.queue_title"))
                            .font(FontFactory.font(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        if let q = bridge.queueStatus {
                            Text(Lang.tf(
                                "bridge.queue_status",
                                ["pending": "\(q.pending)",
                                 "done": "\(q.done)",
                                 "failed": "\(q.failed)"]))
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        Text(Lang.t(
                            "bridge.shortcuts_guide"))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    .padding(.top, 12)
                    // 最近调用一卡式（2026-11-29 改判）：
                    // 环形留痕只记工具/结果码/耗时，整卡
                    // 内滚 + 惰性行栈 + 限高令牌。
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Lang.t("bridge.recent_calls"))
                            .font(FontFactory.font(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        ScrollView {
                            LazyVStack(alignment: .leading,
                                       spacing: 8) {
                                if bridge.recentCalls.isEmpty {
                                    // 空态满宽居中。
                                    Text(Lang.t("bridge.no_calls"))
                                        .font(FontFactory.font(size: f13, weight: .regular))
                                        .foregroundStyle(T.textSecondary)
                                        .multilineTextAlignment(.center)
                                        .frame(maxWidth: .infinity)
                                } else {
                                    ForEach(bridge.recentCalls) {
                                        call in
                                        HStack(spacing: 8) {
                                            Text(Lang.t(
                                                "tool." + call.tool))
                                                .font(FontFactory.font(size: f13, weight: .regular))
                                                .foregroundStyle(
                                                    T.textMain)
                                            Spacer()
                                            Text(call.code)
                                                .font(FontFactory.font(size: f12, weight: .regular))
                                                .foregroundStyle(
                                                    call.code == "ok"
                                                    ? T.textSecondary
                                                    : T.warning)
                                            Text("\(call.ms)ms")
                                                .font(FontFactory.font(size: f12, weight: .regular))
                                                .foregroundStyle(
                                                    T.textSecondary)
                                            Text(timeText(call.atMs))
                                                .font(FontFactory.font(size: f12, weight: .regular))
                                                .foregroundStyle(
                                                    T.textSecondary)
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                            // 横向留白由内容栈自担 16，
                            // ScrollView 贴满卡内宽。
                            .padding(.horizontal, 16)
                        }
                        // 内滚指示器隐藏。
                        .scrollIndicators(.hidden,
                                          axes: .vertical)
                        .frame(maxHeight:
                            CappedScrollMetrics.cardListCap)
                        .padding(.vertical, 14)
                        .glassCard(radius: Radius.panel)
                    }
                    .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ChromeView(title: Lang.t("bridge.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双栏（线 AI，用户 2026-12-19 实报
                // 遗漏）：左控制面（一至四组）、
                // 右高级组监控面；单列五组顺序。
                // 谓词认
                // bridgeTwoColumn 单源。
                if SubpageLayout.tier.bridgeTwoColumn {
                    // 宽屏左主右子：左连接/配对/权限
                    // +入口行，右当前子页内容。
                    HStack(alignment: .top, spacing: 28) {
                        controlGroup
                        subContent(nav.wideSub)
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
        // AdvancedView 同形）；返回认子页
        // ChromeView 返回钮 dismiss，route 经
        // 绑定回写清零。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            subPage(sub)
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET bridge enter")
            // 进页校准：配对状态以中继事实为准，
            // 不等前台轮询窗口（定案
            // fix_bridge_pairing_state.md）。
            bridge.revalidatePairing()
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
        if SubpageLayout.tier.bridgeTwoColumn {
            nav.wideSub = sub
        } else {
            nav.open(sub)
        }
    }

    private var pluginsSummary: String {
        Lang.tf("bridge.plugins_summary", [
            "installed": "\(pluginStore.installed.count)",
            "enabled": "\(pluginStore.installed.filter(\.enabled).count)"])
    }

    private var advancedSummary: String {
        if let q = bridge.queueStatus {
            return Lang.tf("bridge.queue_status", [
                "pending": "\(q.pending)",
                "done": "\(q.done)",
                "failed": "\(q.failed)"])
        }
        return Lang.t("bridge.advanced_summary")
    }

    /// 子页内容单点（宽屏右栏/单列 push 共用）。
    @ViewBuilder
    private func subContent(_ sub: Sub) -> some View {
        switch sub {
        case .plugins:
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(
                    text: Lang.t(Sub.plugins.pageTitleKey),
                    topPad: 4)
                BridgePluginSectionView()
            }
            .frame(maxWidth: .infinity,
                   alignment: .leading)
        case .advanced:
            advancedGroup
        }
    }

    private func subPage(_ sub: Sub) -> some View {
        BridgeSubPage(title: Lang.t(sub.pageTitleKey)) {
            subContent(sub)
        }
    }

    /// 配对卡（五组重组）：只承配对动作面
    /// （待配对确认/已配对吊销/未配对开始），
    /// 授权状态行迁权限组、链路状态迁连接
    /// 状态组；动作与守卫本体逐字不变。
    @ViewBuilder
    private var pairingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let pending = bridge.pendingPairing {
                pairPending(pending)
            } else if bridge.isPaired {
                pairCapsule(
                    Lang.t("bridge.pair_status_paired"),
                    T.success)
                if !bridge.scopes.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(bridge.scopes.sorted(),
                                id: \.self) { scope in
                            pairCapsule(scopeName(scope),
                                        T.accent)
                        }
                    }
                }
                Text(Lang.t("bridge.disconnect_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Button(ui.confirmRevoke
                       ? Lang.t("bridge.disconnect_confirm")
                       : Lang.t("bridge.disconnect")) {
                    if ui.confirmRevoke {
                        bridge.disconnectAndRevoke()
                        ui.confirmRevoke = false
                    } else {
                        ui.confirmRevoke = true
                    }
                }
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.warning)
                .accessibilityIdentifier(
                    "moment.safety.revoke")
            } else {
                // 吊销回执行（桥呈现小批 ①）：协调
                // 器 revokeOutcome 有值才显（本次
                // 吊销动作的回执，起新配对/配对成
                // 功时已清）；未确认以 warning 色如
                // 实示警，不粉饰为断开干净。
                if let outcome = bridge.revokeOutcome {
                    Text(Lang.t(revokeOutcomeKey(outcome)))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(
                            outcome == .unconfirmed
                            ? T.warning : T.textSecondary)
                }
                if bridge.pairStartFailed {
                    Text(Lang.t(
                        "bridge.pair_start_failed_note"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                }
                pairCapsule(
                    Lang.t("bridge.pair_status_unpaired"),
                    T.textSecondary)
                Text(Lang.t("bridge.unpaired_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                // 开始配对自动开启扩展（beginPairing
                // 内 setEnabled）；仅运维禁用不可点。
                pairPrimary(Lang.t("bridge.pair_start"),
                            disabled: bridge.opsDisabled) {
                    bridge.beginPairing()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        // 待配对会话更替（起新一轮/收敛清除）时勾
        // 选复位（配对 App 内确认批）：授权勾选只
        // 属于其所属会话，不跨轮残留。
        .onChange(of: bridge.pendingPairing?.id) { _ in
            ui.grantWrite = false
            ui.grantOps = false
            ui.grantUI = false
            ui.showQR = false
        }
    }

    /// 待配对单卡（方案 A 单卡聚焦）：身份列
    /// （状态胶囊+有效期/指纹/二维码）与授予
    /// 列（四层开关/主按钮/取消·QR 次级）单
    /// 列上下叠、宽屏双列；过期胶囊转警示且
    /// 主按钮换重新开始，确认中主按钮转进度
    /// 且取消禁用。确认语义不变：read 必选、
    /// confirmPairing 单点、全程不离 App。
    @ViewBuilder
    private func pairPending(
        _ pending: BridgePairingSession) -> some View {
        let expired = Library.epochMs()
            > pending.expiresAtMs
        let wide = SubpageLayout.tier.bridgeTwoColumn
        if wide {
            HStack(alignment: .top, spacing: 20) {
                pairIdentity(pending, expired, wide)
                    .frame(width: 176,
                           alignment: .leading)
                pairGrant(pending, expired, wide)
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                pairIdentity(pending, expired, wide)
                pairGrant(pending, expired, wide)
            }
        }
    }

    private func pairIdentity(
        _ pending: BridgePairingSession,
        _ expired: Bool, _ wide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                pairCapsule(Lang.t(expired
                    ? "bridge.pair_status_expired"
                    : "bridge.pair_status_pending"),
                    expired ? T.warning : T.accent)
                Spacer()
                if !expired {
                    Text(Lang.tf("bridge.pair_expires",
                        ["time": shortTimeText(
                            pending.expiresAtMs)]))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            Text(Lang.t("bridge.fingerprint"))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            Text(pending.fingerprint)
                .font(FontFactory.font(size: f20,
                    weight: .bold, mono: true))
                .foregroundStyle(T.textMain)
            Text(Lang.t("bridge.pair_fingerprint_hint"))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            // 二维码同 URL 单一构造点，白底板为
            // 深色可扫性功能要求；宽屏恒显左列，
            // 单列经次级入口展开。
            if wide || ui.showQR,
               let url = bridge.pairingURL(),
               let qr = makePairingQRImage(url.absoluteString) {
                Image(uiImage: qr)
                    .resizable().interpolation(.none)
                    .frame(width: 148, height: 148)
                    .padding(10).background(Color.white)
                    .clipShape(RoundedRectangle(
                        cornerRadius: Radius.controlS))
                Text(Lang.t(wide
                    ? "bridge.pair_qr_or_scan"
                    : "bridge.pair_qr_hint"))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                if wide {
                    Text(Lang.t(
                        "bridge.pair_qr_same_session"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
        }
    }

    private func pairGrant(
        _ pending: BridgePairingSession,
        _ expired: Bool, _ wide: Bool) -> some View {
        let locked = expired || bridge.pairConfirming
        return VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("bridge.pair_grant_title"))
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textSecondary)
            VStack(alignment: .leading, spacing: 6) {
                scopeRow(icon: Icons.eye,
                    name: Lang.t("bridge.cap_view"),
                    note: Lang.t(
                        "bridge.pair_cap_view_note"),
                    badge: Lang.t("bridge.pair_required"),
                    isOn: .constant(true), disabled: true)
                pairDivider
                scopeRow(icon: Icons.pencil,
                    name: Lang.t("bridge.cap_edit"),
                    note: Lang.t(
                        "bridge.pair_cap_edit_note"),
                    isOn: $ui.grantWrite,
                    disabled: locked)
                pairDivider
                scopeRow(icon: Icons.wrenchAndScrewdriver,
                    name: Lang.t("bridge.cap_maintain"),
                    note: Lang.t(
                        "bridge.pair_cap_maintain_note"),
                    isOn: $ui.grantOps, disabled: locked)
                pairDivider
                // 第四层界面操控：独立开关、默认关、
                // 警示底分层（uiDrive 四门之一）。
                scopeRow(icon: Icons.cursorarrowClick2,
                    name: Lang.t("bridge.cap_uidrive"),
                    note: Lang.t(
                        "bridge.pair_cap_uidrive_note"),
                    warning: true, isOn: $ui.grantUI,
                    disabled: locked)
            }
            .accessibilityIdentifier(
                "moment.safety.pairing-scopes")
            Text(Lang.t("bridge.pair_plugin_note"))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if let err = bridge.pairConfirmError {
                Text(Lang.tf(
                    "bridge.pair_confirm_failed",
                    ["error": err]))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if expired {
                Text(Lang.t("bridge.pair_expired"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
                pairPrimary(
                    Lang.t("bridge.pair_restart"),
                    disabled: false) {
                    bridge.cancelPairing()
                    bridge.beginPairing()
                }
            } else {
                pairPrimary(Lang.t(bridge.pairConfirming
                        ? "bridge.pair_waiting"
                        : "bridge.pair_confirm"),
                    disabled: bridge.pairConfirming,
                    busy: bridge.pairConfirming) {
                    var sel = ["read"]
                    if ui.grantWrite { sel.append("write") }
                    if ui.grantOps { sel.append("ops") }
                    if ui.grantUI { sel.append("ui") }
                    bridge.confirmPairing(scopes: sel)
                }
            }
            HStack {
                Button(Lang.t("bridge.pair_cancel")) {
                    bridge.cancelPairing()
                }
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.danger)
                .disabled(bridge.pairConfirming)
                Spacer()
                if !wide {
                    Button(Lang.t("bridge.pair_qr_show")
                           + " ›") {
                        ui.showQR.toggle()
                    }
                    .font(FontFactory.font(size: f14, weight: .regular))
                    .foregroundStyle(T.accent)
                }
            }
            .accessibilityIdentifier(
                "moment.safety.pairing-confirm")
        }
    }

    private var pairDivider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
    }

    /// 权限卡：描述随授权态动态生成
    /// （overviewNote 单源），空集显 scopes_none。
    @ViewBuilder
    private var permissionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("bridge.overview_title"))
                .font(FontFactory.font(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(overviewNote)
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if bridge.isPaired {
                if bridge.scopes.isEmpty {
                    Text(Lang.t("bridge.scopes_none"))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                } else {
                    Text(bridge.scopes.map(scopeName)
                        .joined(separator: " · "))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                    if !bridge.ungrantedScopes.isEmpty {
                        Text(Lang.tf(
                            "bridge.scopes_ungranted",
                            ["names": bridge
                                .ungrantedScopes
                                .map(scopeName)
                                .joined(separator: " · ")]))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
    }
    enum Sub: Identifiable, Hashable {
        case plugins
        case advanced
        var id: String {
            switch self {
            case .plugins: return "plugins"
            case .advanced: return "advanced"
            }
        }
        var pageTitleKey: String {
            switch self {
            case .plugins:
                return "bridge.plugins_title"
            case .advanced:
                return "bridge.group_advanced"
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
