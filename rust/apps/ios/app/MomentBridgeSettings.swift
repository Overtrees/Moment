// ── MCP 桥设置二级页（M1）──
// 设置家族体例：ChromeView + glassCard + 行式布
// 局；开关默认关（UserDefaults bridgeEnabled 缺
// 省 false）。本页承接配对全流程：开始配对后展
// 示设备指纹与授权能力勾选，机主在本页点确认完
// 成配对（配对 App 内确认批起去 Safari 跳转，确
// 认经中继 JSON 通道直达 DO 校验单点）；授权动
// 作始终是机主本人的显式点按，本页不自动完成任
// 何授权（方案授权三道门）。二维码保留为「在另
// 一台设备上确认」的替代通道（同一中继配对页）。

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
        /// 密钥卡「已复制」瞬时态（同批）。
        @Published var keyCopied = false
    }

    /// 授权勾选行（配对 App 内确认批）：与设置
    /// 族行式同体例——名 + 说明 + 系统 Toggle；
    /// read 行恒开禁用（必选语义与中继校验单
    /// 点一致：confirm 恒含 read）。
    private func scopeRow(name: String, note: String,
                          isOn: Binding<Bool>,
                          disabled: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(FontFactory.font(size: f14,
                                  weight: .bold))
                    .foregroundStyle(T.textMain)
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

    /// 控制面组（五组重组 2026-12-26）：连接
    /// 状态/配对/权限/插件四组，组头认
    /// SectionHeader 单源（顶距 24 同指南组
    /// 距），组内卡距 12；守卫与数据面不动，
    /// 只改呈现归属。高级组（通知+最近调用）
    /// 在 advancedGroup，宽屏右栏监控面。
    private var controlGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 副标题（2026-12-26 定名
                    // Moment 扩展）：MCP 协议字样
                    // 作副标题保留，补配对/自动化
                    // 说明；文案键 bridge.subtitle。
                    Text(Lang.t("bridge.subtitle"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .padding(.horizontal, 16)
                    // 未配对引导卡（桥升级阶段二）：
                    // 未配对时置顶三步引导（开桥→
                    // 开始配对→确认授权），配对后整
                    // 卡退场；文案键 bridge.guide_*。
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
                    // 组一「连接状态」：开关与链路状态
                    // 行合并同卡（原状态词在合并卡头
                    // 右侧、断开原因在其下，归属散）。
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
                    // 状态行：链路状态词与设置主页桥
                    // 行 meta 同源（linkStateKey）；
                    // 断开原因行随迁本卡（派生在协
                    // 调器 stateReasonKey，本页只渲
                    // 染、有值才显）。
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

                    // 客户端密钥卡（配对 App 内确认
                    // 批）：确认成功后一次性显示，密
                    // 钥只在协调器进程内内存中（不落
                    // 盘、不入 Diag）；复制走系统剪贴
                    // 板，点「我已保存」即清
                    // （dismissClientKey 单点）。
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

                    // 子页入口两行（2026-12-26 子页
                    // 拆分）：插件/高级拆子页，主页面
                    // 只留入口+状态摘要；宽屏点选换
                    // 右栏、单列 push（openSub 单点）。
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

    /// 组五「高级」（五组重组）：通知开关 +
    /// 最近调用监控面；宽屏右栏、单列殿后，
    /// 左控制右监控口径维持。组头顶距：宽屏
    /// 栏顶对齐收 4，单列认组距 24。
    private var advancedGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(
                        text: Lang.t(
                            Sub.advanced.pageTitleKey),
                        topPad: 4)
                    // 通知开关（权限批 §3.4）：开启时才
                    // 请求通知授权（禁止启动时索取）；
                    // 与实况共用此偏好面。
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
                    // 离线队列+快捷指令独立卡（扩展页
                    // 刷新 2026-12-26）：原埋最近调用卡
                    // 内、分组归属不当，拆出自成一卡；
                    // 队列计数中继真源、未收到不呈现。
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
                    // 最近调用（协调器环形留痕，只
                    // 记工具名/结果码/耗时，不记参数
                    // 与结果正文）。一卡式（用户
                    // 2026-11-29 改判，refactor_
                    // bridge_calls_one_card）：全部
                    // 记录收进一张整卡、卡内裸行平
                    // 铺，构造与诊断页当天日志卡同
                    // 式——普通内滚 + 惰性行栈 + 高
                    // 上限只引限高令牌；独立小卡列
                    // 与量测派生构造整体退役（底部
                    // 实心栏随旧构造一并去除）。
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Lang.t("bridge.recent_calls"))
                            .font(FontFactory.font(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        ScrollView {
                            LazyVStack(alignment: .leading,
                                       spacing: 8) {
                                if bridge.recentCalls.isEmpty {
                                    // 空态居中（fix_
                                    // bridge_nocalls_
                                    // center 口径不变、
                                    // 随新结构入卡）：
                                    // 满宽帧 + 文本居中。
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
                            // 横向留白内移（用户
                            // 2026-11-29 补充裁定）：
                            // ScrollView 横向贴满卡
                            // 内宽、右缘贴卡右内缘，
                            // 行内容左右留白改由内容
                            // 栈自担——与原外层横向
                            // padding 16 逐值恒等，
                            // 行视觉位置与滚动范围
                            // 不变；指示器（已隐藏）
                            // 的结构落点随之回到卡
                            // 右内缘、不再悬压内容。
                            .padding(.horizontal, 16)
                        }
                        // 滚动指示器隐藏（用户
                        // 2026-11-29 截图指认：内滚
                        // 条贴卡右缘可见）；只隐指
                        // 示器，滚动行为与限高不变。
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
        // 自检驱动注册（U5）：桥设置页结构读
        // （SET-06 抽样）——连接状态/scopes/配对
        // 在位直读协调器；配对/吊销动作本体是
        // 用户显式点按面（人工主），本面不代行。
        // 返回动作（fix_bridge_return_step4_
        // adjudicate）：dismiss 即本页 Chrome-
        // View 返回钮 onBack 本人（同环境值、同
        // 调用）——场景回根断言经此驱动（产品
        // 返回路径、单一来源规则）；根面
        // closeRoute 的 route=nil 直写非产品路
        // 径（全仓产品码零直写、唯一处即自检锚
        // 自身），不得作断言级回根驱动，定因
        // 见该报告。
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

    /// 子页内容单点：宽屏右栏与单列 push 共
    /// 用同一内容构造，不双写。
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
                Text(pending.fingerprint)
                    .font(FontFactory.font(size: f20,
                        weight: .bold, mono: true))
                    .foregroundStyle(T.textMain)
                Text(Lang.t("bridge.pair_hint"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                // 授权勾选（配对 App 内确认批）：与
                // 中继配对页旧表单同语义——read 必
                // 选恒授、write/ops 由机主勾选；确
                // 认时经协调器 confirmPairing 直达
                // 中继同一校验单点，全程不离 App。
                VStack(alignment: .leading, spacing: 8) {
                    scopeRow(
                        name: Lang.t("bridge.cap_view"),
                        note: Lang.t(
                            "bridge.pair_cap_view_note"),
                        isOn: .constant(true),
                        disabled: true)
                    scopeRow(
                        name: Lang.t("bridge.cap_edit"),
                        note: Lang.t(
                            "bridge.pair_cap_edit_note"),
                        isOn: $ui.grantWrite,
                        disabled: false)
                    scopeRow(
                        name: Lang.t("bridge.cap_maintain"),
                        note: Lang.t(
                            "bridge.pair_cap_maintain_note"),
                        isOn: $ui.grantOps,
                        disabled: false)
                    // 第四层界面操控：独立勾选、
                    // 默认不勾、风险明示（uiDrive
                    // 设计四门之一）。
                    scopeRow(
                        name: Lang.t(
                            "bridge.cap_uidrive"),
                        note: Lang.t(
                            "bridge.pair_cap_uidrive_note"),
                        isOn: $ui.grantUI,
                        disabled: false)
                }
                .accessibilityIdentifier(
                    "moment.safety.pairing-scopes")
                Text(Lang.t("bridge.pair_plugin_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                if bridge.pairConfirming {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(Lang.t("bridge.pair_waiting"))
                            .font(FontFactory.font(size: f13, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                }
                if let err = bridge.pairConfirmError {
                    Text(Lang.tf(
                        "bridge.pair_confirm_failed",
                        ["error": err]))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                }
                // 过期呈现：超过 expiresAtMs 改显
                // pair_expired（有效性判据与协调器同
                // 口径：epochMs() > expiresAtMs 即过
                // 期）；该键此前五语有定义、消费面零
                // 引用，被 Web CI 判僵尸键，定补引用
                // 而非删键。未过期形态逐值不变。
                if Library.epochMs() > pending.expiresAtMs {
                    Text(Lang.t("bridge.pair_expired"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                    Button(Lang.t("bridge.pair_restart")) {
                        bridge.cancelPairing()
                        bridge.beginPairing()
                    }
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.accent)
                } else {
                    Text(Lang.tf("bridge.pair_expires",
                                 ["time": timeText(
                                     pending.expiresAtMs)]))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                HStack(spacing: 16) {
                    Button(Lang.t("bridge.pair_confirm")) {
                        var sel = ["read"]
                        if ui.grantWrite {
                            sel.append("write")
                        }
                        if ui.grantOps {
                            sel.append("ops")
                        }
                        if ui.grantUI {
                            sel.append("ui")
                        }
                        bridge.confirmPairing(scopes: sel)
                    }
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.accent)
                    .disabled(bridge.pairConfirming
                        || Library.epochMs()
                            > pending.expiresAtMs)
                    Button(Lang.t("bridge.pair_cancel")) {
                        bridge.cancelPairing()
                    }
                    .font(FontFactory.font(size: f14, weight: .regular))
                    .foregroundStyle(T.warning)
                    .disabled(bridge.pairConfirming)
                }
                .accessibilityIdentifier(
                    "moment.safety.pairing-confirm")
                // 配对二维码（impl_pairing_qr）：与中
                // 继配对页同 URL、同单一构造点，二维
                // 码只是把链接送达另一台设备的通道；
                // 白底板是深色模式下可扫性的功能要
                // 求，非装饰。
                if let url = bridge.pairingURL(),
                   let qr = makePairingQRImage(url.absoluteString) {
                    Image(uiImage: qr)
                        .resizable()
                        .interpolation(.none)
                        .frame(width: 148, height: 148)
                        .padding(10)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(
                            cornerRadius: Radius.controlS))
                    Text(Lang.t("bridge.pair_qr_hint"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            } else if bridge.isPaired {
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
                Text(Lang.t("bridge.unpaired_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                // 开始配对自动开启扩展（beginPairing
                // 内 setEnabled），不要求先拨开关的
                // 冗余步；仅运维禁用时不可点。
                Button(Lang.t("bridge.pair_start")) {
                    bridge.beginPairing()
                }
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(bridge.opsDisabled)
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
        }
    }

    /// 权限卡（五组重组）：合并卡标题与已授
    /// 权能力行内状态整段迁入——描述随实际
    /// 授权态动态生成（overviewNote 单源）；
    /// scopes 呈现口径不变（空集显
    /// scopes_none 不兜底断言只读、未授负向
    /// 行派生在协调器 ungrantedScopes）。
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

/// 扩展子页壳：ChromeView 返回钮 dismiss
/// 回主页面（产品返回路径），内容认
/// subContent 单点。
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
