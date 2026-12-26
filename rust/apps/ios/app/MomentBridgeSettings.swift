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

    private func scopeName(_ scope: String) -> String {
        Lang.t("bridge.scope_" + scope)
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

    /// 控制面组（线 AI 双栏抽取）：开关/通知/
    /// 指纹/配对/密钥本体与原单列逐字同体。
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
                        .padding(.bottom, 16)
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
                        .padding(.bottom, 24)
                    }
                    // 开关卡：系统 Toggle（行为等价、
                    // 系统更优口径），默认关。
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
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)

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
                    .padding(.top, 24)

                    // 状态行：当前链路状态（本地化
                    // 状态文案与设置主页桥行 meta 同源）。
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
                    .padding(.top, 24)

                    pairingSection
                        .padding(.top, 24)

                    // 工具面概览（阶段二内容升级）：
                    // 定位自动化/AI 接口/插件生态。
                    VStack(alignment: .leading,
                           spacing: 4) {
                        Text(Lang.t("bridge.overview_title"))
                            .font(FontFactory.font(size: f16, weight: .regular))
                            .foregroundStyle(T.textMain)
                        Text(Lang.t("bridge.overview_note"))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    .padding(.top, 24)

                    // 插件管理面（阶段四脚本宿主）：
                    // 已装列表/启停/权限/导入/运行，
                    // 本体在 MomentBridgePluginSettings。
                    BridgePluginSectionView()
                        .padding(.top, 24)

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
                        .padding(.top, 24)
                    }

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 最近调用组（线 AI 双栏右栏）：监控面
    /// 本体不变；双栏时顶距收敛至栏顶（原
    /// 24 为单列组距）。
    private var callsGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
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
                        // 档3 队列状态行：中继计数真源，
                        // 未收到不呈现（不编造零值）。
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
                                            Text(call.tool)
                                                .font(.system(size: f13,
                                                              design: .monospaced))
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
                    .padding(.top,
                        SubpageLayout.tier.bridgeTwoColumn
                            ? 0 : 24)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ChromeView(title: Lang.t("bridge.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 双栏（线 AI，用户 2026-12-19 实报
                // 遗漏）：左控制面、右最近调用监
                // 控面；单列顺序逐值不变。谓词认
                // bridgeTwoColumn 单源。
                if SubpageLayout.tier.bridgeTwoColumn {
                    HStack(alignment: .top, spacing: 28) {
                        controlGroup
                        callsGroup
                    }
                    .settingsContentFrame(.wide)
                } else {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        controlGroup
                        callsGroup
                    }
                    .settingsContentFrame(.wide)
                }
            }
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

    @ViewBuilder
    private var pairingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(Lang.t("bridge.scopes"))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(Lang.t(bridge.linkStateKey))
                    .font(FontFactory.font(size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            // 断开原因行（桥呈现小批 ③）：映射派
            // 生在协调器 stateReasonKey（仅
            // backoff/connecting 带因），本页只渲
            // 染、有值才显；主页桥行维持只显状态
            // 词，判读面收敛在本页。
            if let reasonKey = bridge.stateReasonKey {
                Text(Lang.t(reasonKey))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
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
                        name: Lang.t("bridge.scope_read"),
                        note: Lang.t(
                            "bridge.pair_scope_read_note"),
                        isOn: .constant(true),
                        disabled: true)
                    scopeRow(
                        name: Lang.t("bridge.scope_write"),
                        note: Lang.t(
                            "bridge.pair_scope_write_note"),
                        isOn: $ui.grantWrite,
                        disabled: false)
                    scopeRow(
                        name: Lang.t("bridge.scope_ops"),
                        note: Lang.t(
                            "bridge.pair_scope_ops_note"),
                        isOn: $ui.grantOps,
                        disabled: false)
                }
                if bridge.pairConfirming {
                    Text(Lang.t("bridge.pair_waiting"))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                if let err = bridge.pairConfirmError {
                    Text(Lang.tf(
                        "bridge.pair_confirm_failed",
                        ["error": err]))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                }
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
                // 过期呈现：超过 expiresAtMs 改显
                // pair_expired（有效性判据与协调器同
                // 口径：epochMs() > expiresAtMs 即过
                // 期）；该键此前五语有定义、消费面零
                // 引用，被 Web CI 判僵尸键，定补引用
                // 而非删键。未过期形态逐值不变。
                if Library.epochMs() > pending.expiresAtMs {
                    Text(Lang.t("bridge.pair_expired"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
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
                }
            } else if bridge.isPaired {
                // scopes 呈现（桥呈现小批 ②）：空
                // 集是「未回带授权」的未知态，显
                // scopes_none、不再兜底断言成只
                // 读；非空显已授名，其下未授负向行
                // （派生在协调器 ungrantedScopes，
                // 本页不做集合运算）。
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
                Text(Lang.t("bridge.disconnect_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Button(ui.confirmRevoke
                       ? Lang.t("bridge.disconnect") + "?"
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
                Text(Lang.t("bridge.unpaired_note"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Button(Lang.t("bridge.pair_start")) {
                    bridge.beginPairing()
                }
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(!bridge.enabled
                          || bridge.opsDisabled)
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
        }
    }
}
