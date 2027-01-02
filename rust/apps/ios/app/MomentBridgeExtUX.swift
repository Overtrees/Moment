// ── Moment 扩展页状态优先共享面（方案 A）：
// 合成状态/胶囊/横幅/队列/最近调用/详情。
import SwiftUI
import UIKit
/// 合成状态词单点：hero 与设置入口同消费。
enum BridgeStatusSummary {
    static func scopeName(_ scope: String) -> String {
        switch scope {
        case "read": return Lang.t("bridge.cap_view")
        case "write": return Lang.t("bridge.cap_edit")
        case "ops": return Lang.t("bridge.cap_maintain")
        case "ui": return Lang.t("bridge.cap_uidrive")
        case "notify": return Lang.t("bridge.cap_notify")
        default: return scope
        }
    }
    static func text(enabled: Bool, paired: Bool,
                     linkState: String,
                     bridge: BridgeCoordinator,
                     scopes: [String]) -> String {
        if !paired {
            return Lang.t("bridge.status_unpaired")
        }
        if !enabled {
            return Lang.t("bridge.status_paired_off")
        }
        if linkState == "connected" {
            // 顶部卡只留连接状态；授权清单只认
            // 权限行一处，不同页复述（2026-12-27
            // 用户点名重复描述）。
            return Lang.t("bridge.state_connected")
        }
        return Lang.tf("bridge.status_paired_link",
                       ["link": Lang.t(bridge.linkStateKey)])
    }
    static func text(_ bridge: BridgeCoordinator)
        -> String {
        text(enabled: bridge.enabled,
             paired: bridge.isPaired,
             linkState: bridge.linkState,
             bridge: bridge,
             scopes: bridge.scopes)
    }
    /// 状态点色：连接绿、异常警示、其余次级。
    static func dotColor(_ bridge: BridgeCoordinator)
        -> Color {
        if bridge.linkState == "connected"
            && bridge.enabled && bridge.isPaired {
            return T.success
        }
        if bridge.linkState == "backoff"
            || bridge.linkState == "opsDisabled"
            || bridge.linkState == "revoked" {
            return T.warning
        }
        return T.textSecondary
    }
}
/// 胶囊单源（状态/必选/签名/权限同组件）：
/// 淡染底透明度认令牌，退役各面自写档位。
struct BridgeCapsule: View {
    let text: String
    let color: Color
    @ObservedObject private var fontHub = FontHub.shared
    var body: some View {
        Text(text)
            .font(FontFactory.font(
                size: FontFactory.scaledSize(
                    12, style: .caption1),
                weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                color.opacity(T.capsuleTintOpacity),
                in: Capsule())
    }
}
/// 文字钮热区：视觉不变，最小 44pt 命中面
/// （DESIGN 触控目标底线）。
struct BridgeHitTarget: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}
extension View {
    func bridgeHitTarget() -> some View {
        modifier(BridgeHitTarget())
    }
}

/// 插件面按下态单源：行面按下变色认
/// T.pressBg（RowPressStyle 同账）、胶囊/卡
/// 面微缩认 CardPressStyle 同档，两者合一
/// 样式整替插件面 .plain（无反馈裸钮退役）；
/// radius 认被按面形（行 12、胶囊 pill）。
struct PluginPressStyle: ButtonStyle {
    var radius: CGFloat = 12
    func makeBody(
        configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(configuration.isPressed
                          ? T.pressBg : Color.clear))
            .scaleEffect(configuration.isPressed
                         ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15),
                       value: configuration.isPressed)
    }
}

/// 插件面轻触感单点（仓内 UIKit generator
/// 做法，同 DragLift.Haptics 分档）：成功/
/// 失败认通知档、开关认轻冲击，各动作只
/// 发一次——成功/失败由 showToast 单点发，
/// 开关由各开关写者发，不在呈现层重复。
enum BridgeHaptics {
    static func success() {
        UINotificationFeedbackGenerator()
            .notificationOccurred(.success)
    }
    static func failure() {
        UINotificationFeedbackGenerator()
            .notificationOccurred(.error)
    }
    static func toggle() {
        UIImpactFeedbackGenerator(style: .light)
            .impactOccurred()
    }
}

/// 详情段内嵌卡面：合并卡/高级卡内去自带
/// 卡面与内距，独立呈现时认玻璃卡（详情
/// UX 定版 2026-12-28）。
struct PluginDetailEmbedded: ViewModifier {
    let embedded: Bool
    func body(content: Content) -> some View {
        if embedded { content } else {
            content.padding(16)
                .glassCard(radius: Radius.panel)
        }
    }
}
/// 结果横幅（插件安装/运行/商店失败）：成功
/// 与失败分色，失败可带重试动作；开发者详情
/// 仍走 notice 小字，不与用户结果混排。
struct BridgeResultBanner: View {
    @EnvironmentObject private var langStore: LangStore
    let text: String
    let ok: Bool
    var retry: (() -> Void)? = nil
    var onClose: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            // 图标+文案合一无障碍元素，重试/关闭
            // 独立可达（旧整行 combine 吞按钮）。
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: ok
                    ? Icons.checkmarkCircleFill
                    : Icons.exclamationmarkTriangleFill)
                    .foregroundStyle(ok ? T.success
                                     : T.warning)
                Text(text)
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
            .accessibilityElement(children: .combine)
            if let retry {
                Button(Lang.t(
                    "bridge.plugin_toast_retry")) {
                    retry()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.accentFg)
                .bridgeHitTarget()
                .buttonStyle(PluginPressStyle(
                    radius: Radius.pill))
            }
            if let onClose {
                Button {
                    onClose()
                } label: {
                    Image(systemName: Icons.xmark)
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(
                            T.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PluginPressStyle(
                    radius: Radius.pill))
                .accessibilityLabel(Lang.t(
                    "a11y.watchdog_dismiss"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .glassCard(radius: Radius.panel)
    }
}

/// 行内状态行（详情 sheet 内结果反馈复用面，
/// 不被 sheet 遮）：无卡面、图标+文案分色，
/// 呈现即无障碍播报（认 FailToast.announce
/// 单点），可带关闭；定时消失归调用方状态机
/// （页级 toast 认 showToast 同机制）。
struct BridgeInlineStatus: View {
    let text: String
    let ok: Bool
    var onClose: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Image(systemName: ok
                ? Icons.checkmarkCircleFill
                : Icons.exclamationmarkTriangleFill)
                .foregroundStyle(ok ? T.success
                                 : T.warning)
            Text(text)
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            if let onClose {
                Button {
                    onClose()
                } label: {
                    Image(systemName: Icons.xmark)
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(
                            T.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PluginPressStyle(
                    radius: Radius.pill))
                .accessibilityLabel(Lang.t(
                    "a11y.watchdog_dismiss"))
            }
        }
        .accessibilityElement(children:
            onClose == nil ? .combine : .contain)
        .onAppear { FailToast.announce(text) }
    }
}

/// 调用结果码用户话映射，原始 code 只在
/// 开发者模式副显。
enum BridgeCallLabel {
    /// 锁定篇拒读是保护生效、不是调用失败：
    /// 呈现「已拦截」且不计入失败记录。
    static func isBlocked(_ code: String) -> Bool {
        code == "note_locked"
    }
    static func isFailure(_ code: String) -> Bool {
        code != "ok" && !isBlocked(code)
    }
    static func result(_ code: String) -> String {
        switch code {
        case "ok": return Lang.t("bridge.call_ok")
        case "note_locked":
            return Lang.t("bridge.call_blocked")
        case "scope_denied", "unauthorized",
             "forbidden":
            return Lang.t("bridge.call_denied")
        case "invalid_params", "unknown_tool":
            return Lang.t("bridge.call_invalid")
        default:
            // 全入口共用映射：按码族归类并带
            // 修复动作词，原始码只入开发者面。
            if code.contains("timeout") {
                return Lang.t("bridge.call_timeout")
            }
            if code.contains("busy") {
                return Lang.t("bridge.call_busy")
            }
            if code.contains("expired") {
                return Lang.t("bridge.call_expired")
            }
            if code.contains("disabled") {
                return Lang.t("bridge.call_disabled")
            }
            if code.contains("denied")
                || code.contains("required") {
                return Lang.t("bridge.call_denied")
            }
            if code.contains("invalid")
                || code.contains("missing") {
                return Lang.t("bridge.call_invalid")
            }
            return Lang.t("bridge.call_failed")
        }
    }
    static func source(_ raw: String) -> String {
        if raw.hasPrefix("plugin:") {
            return Lang.tf(
                "bridge.call_source_plugin",
                ["name": String(raw.dropFirst(7))])
        }
        return Lang.t("bridge.call_source_ai")
    }
}

/// 队列摘要单源（2026-12-31 用户图示太杂
/// 精简）：主页行与后台任务卡只显关键态——
/// 非零待办态（待执行/失败/已过期/已失效）
/// 按状态序拼段，零值不占行、已完成历史数
/// 不进摘要；无待办但有历史显空闲，全零显
/// 为空。五状态全账只在明细页逐行。
enum BridgeQueueSummary {
    static func text(
        pending: Int, done: Int, failed: Int,
        expired: Int, dead: Int) -> String {
        let parts: [(String, Int)] = [
            (Lang.tf("bridge.queue_part_pending",
                     ["n": "\(pending)"]), pending),
            (Lang.tf("bridge.queue_part_failed",
                     ["n": "\(failed)"]), failed),
            (Lang.tf("bridge.queue_part_expired",
                     ["n": "\(expired)"]), expired),
            (Lang.tf("bridge.queue_part_dead",
                     ["n": "\(dead)"]), dead),
        ]
        let shown = parts.filter { $0.1 > 0 }
            .map { $0.0 }
        if !shown.isEmpty {
            return Lang.tf("bridge.queue_summary",
                ["parts": shown.joined(
                    separator: " · ")])
        }
        return Lang.t(done > 0
            ? "bridge.queue_idle"
            : "bridge.queue_empty")
    }
}

/// 队列明细：五状态计数逐行 + 空态明示；
/// 中继只回计数，明细到计数为止。
struct BridgeQueueDetailView: View {
    @ObservedObject var bridge: BridgeCoordinator
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("bridge.queue_detail_title"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            if let q = bridge.queueStatus,
               q.pending + q.done + q.failed
                   + q.expired + q.dead > 0 {
                row("bridge.queue_pending", q.pending,
                    T.textMain)
                row("bridge.queue_done", q.done,
                    T.success)
                row("bridge.queue_failed", q.failed,
                    q.failed > 0 ? T.warning
                                 : T.textSecondary)
                row("bridge.queue_expired", q.expired,
                    T.textSecondary)
                row("bridge.queue_dead", q.dead,
                    q.dead > 0 ? T.warning
                               : T.textSecondary)
            } else {
                Text(Lang.t("bridge.queue_empty"))
                    .font(FontFactory.font(
                        size: f14, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Text(Lang.t("bridge.queue_detail_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
    }
    private func row(_ key: String, _ count: Int,
                     _ color: Color) -> some View {
        HStack {
            Text(Lang.t(key))
                .font(FontFactory.font(
                    size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
            Spacer()
            Text("\(count)")
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(color)
        }
    }
}

/// 待配对确认流（自 BridgeSettingsView 拆出
/// 守单文件上限；272 批合并页由 hero 唯一
/// 调用，开始归 hero、安全卡承断开吊销）：
/// 身份核对/授予勾选/QR/确认取消，逻辑与
/// 守卫本体零改动。
extension BridgeSettingsView {
    /// 待配对单卡：身份列与授予列认实际容器
    /// 宽并排/上下叠（272 批：旧认整窗谓词，
    /// 半栏内授权列仅余窄条）；阈值=卡垫 32+
    /// 身份列 176+card 槽距+最小列宽。确认语
    /// 义不变：read 必选、confirmPairing 单点。
    @ViewBuilder
    func pairPending(
        _ pending: BridgePairingSession,
        containerW: CGFloat) -> some View {
        let expired = Library.epochMs()
            > pending.expiresAtMs
        let wide = containerW >= 32 + 176
            + SubpageTier.cardGutter
            + SubpageTier.minColumnWidth
        if wide {
            HStack(alignment: .top,
                   spacing: SubpageTier.cardGutter) {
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

    func pairIdentity(
        _ pending: BridgePairingSession,
        _ expired: Bool, _ wide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                pairCapsule(Lang.t(expired
                    ? "bridge.pair_status_expired"
                    : "bridge.pair_status_pending"),
                    expired ? T.warning : T.accentFg)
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

    func pairGrant(
        _ pending: BridgePairingSession,
        _ expired: Bool, _ wide: Bool) -> some View {
        let locked = expired || bridge.pairConfirming
        return VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("bridge.pair_grant_title"))
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textSecondary)
            VStack(alignment: .leading, spacing: 6) {
                scopeRow(glyph: .eye,
                    name: Lang.t("bridge.cap_view"),
                    note: Lang.t(
                        "bridge.pair_cap_view_note"),
                    badge: Lang.t("bridge.pair_required"),
                    isOn: .constant(true), disabled: true)
                pairDivider
                scopeRow(glyph: .pencil,
                    name: Lang.t("bridge.cap_edit"),
                    note: Lang.t(
                        "bridge.pair_cap_edit_note"),
                    isOn: $ui.grantWrite,
                    disabled: locked)
                pairDivider
                scopeRow(glyph: .wrench,
                    name: Lang.t("bridge.cap_maintain"),
                    note: Lang.t(
                        "bridge.pair_cap_maintain_note"),
                    isOn: $ui.grantOps, disabled: locked)
                pairDivider
                // 第四层界面操控：独立开关、默认关、
                // 警示底分层（uiDrive 四门之一）。
                scopeRow(glyph: .cursor,
                    name: Lang.t("bridge.cap_uidrive"),
                    note: Lang.t(
                        "bridge.pair_cap_uidrive_note"),
                    warning: true, isOn: $ui.grantUI,
                    disabled: locked)
                pairDivider
                // 通知独立勾选（与点触同级）：
                // 默认关，插件声明 notify 才可发。
                scopeRow(glyph: .bell,
                    name: Lang.t("bridge.cap_notify"),
                    note: Lang.t(
                        "bridge.pair_cap_notify_note"),
                    isOn: $ui.grantNotify,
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
                    if ui.grantNotify { sel.append("notify") }
                    bridge.confirmPairing(scopes: sel)
                }
            }
            HStack {
                Button(Lang.t("bridge.pair_cancel")) {
                    bridge.cancelPairing()
                }
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.dangerFg)
                .bridgeHitTarget()
                .buttonStyle(PluginPressStyle(
                    radius: Radius.pill))
                .disabled(bridge.pairConfirming)
                Spacer()
                if !wide {
                    Button {
                        SubpageTransition.perform { ui.showQR.toggle() }
                    } label: {
                        HStack(spacing: 4) {
                            Text(Lang.t(
                                "bridge.pair_qr_show"))
                            RowChevron()
                        }
                    }
                    .font(FontFactory.font(size: f14, weight: .regular))
                    .foregroundStyle(T.accentFg)
                    .bridgeHitTarget()
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                }
            }
            .accessibilityIdentifier(
                "moment.safety.pairing-confirm")
        }
    }

    var pairDivider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
    }

}
