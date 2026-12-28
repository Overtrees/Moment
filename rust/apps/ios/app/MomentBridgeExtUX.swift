// ── Moment 扩展页状态优先共享面（方案 A）：
// 合成状态/胶囊/横幅/队列/最近调用/详情。
import SwiftUI
/// 合成状态词单点：hero 与设置入口同消费。
enum BridgeStatusSummary {
    static func scopeName(_ scope: String) -> String {
        switch scope {
        case "read": return Lang.t("bridge.cap_view")
        case "write": return Lang.t("bridge.cap_edit")
        case "ops": return Lang.t("bridge.cap_maintain")
        case "ui": return Lang.t("bridge.cap_uidrive")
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
/// 结果横幅（插件安装/运行/商店失败）：成功
/// 与失败分色，失败可带重试动作；开发者详情
/// 仍走 notice 小字，不与用户结果混排。
struct BridgeResultBanner: View {
    @EnvironmentObject private var langStore: LangStore
    let text: String
    let ok: Bool
    var retry: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    var body: some View {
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
            if let retry {
                Button(Lang.t(
                    "bridge.plugin_toast_retry")) {
                    retry()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.accentFg)
                .bridgeHitTarget()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .glassCard(radius: Radius.panel)
        .accessibilityElement(children: .combine)
    }
}

/// 调用结果码用户话映射，原始 code 只在
/// 开发者模式副显。
enum BridgeCallLabel {
    static func result(_ code: String) -> String {
        switch code {
        case "ok": return Lang.t("bridge.call_ok")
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

/// 队列明细：四状态计数逐行 + 空态明示；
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
                   + q.expired > 0 {
                row("bridge.queue_pending", q.pending,
                    T.textMain)
                row("bridge.queue_done", q.done,
                    T.success)
                row("bridge.queue_failed", q.failed,
                    q.failed > 0 ? T.warning
                                 : T.textSecondary)
                row("bridge.queue_expired", q.expired,
                    T.textSecondary)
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
                .foregroundStyle(T.dangerFg)
                .bridgeHitTarget()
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

// 插件详情 sheet：与列表同源图标/分类色。
extension BridgePluginSectionView {
    func detailData(
        _ target: DetailTarget) -> DetailData? {
        switch target {
        case .installed(let id):
            guard let item = store.installed
                .first(where: { $0.id == id })
            else { return nil }
            let m = item.package.manifest
            return DetailData(
                name: m.name, version: m.version,
                author: m.author,
                description: store.indexEntries
                    .first(where: { $0.id == id })?
                    .description ?? "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network, net: m.net,
                signed: m.isSigned,
                iconSymbol: m.iconSymbol,
                iconTint: m.iconTint)
            // 已装详情不显配置摘要行：配置表单
            // 本身即呈现，摘要与表单标签重复；
            // configLabels 只供安装确认（pending）。
        case .index(let id):
            guard let e = store.indexEntries
                .first(where: { $0.id == id })
            else { return nil }
            return DetailData(
                name: e.name, version: e.version,
                author: e.author,
                description: e.description,
                tools: e.tools, uiDrive: e.uiDrive,
                network: e.network, net: e.net,
                signed: !e.publicKey.isEmpty,
                iconSymbol: e.iconSymbol,
                iconTint: e.iconTint)
        case .pending:
            guard let m = ui.pending?.manifest
            else { return nil }
            let existing = store.installed.first(
                where: { $0.id == m.id })
            let keyChanged = existing != nil
                && existing!.package.manifest
                    .publicKey != m.publicKey
            return DetailData(
                name: m.name, version: m.version,
                author: m.author, description: "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network, net: m.net,
                signed: m.isSigned,
                iconSymbol: m.iconSymbol,
                iconTint: m.iconTint,
                fingerprint: BridgePluginPackageParser
                    .keyFingerprint(
                        publicKeyB64: m.publicKey),
                previousFingerprint: keyChanged
                    ? BridgePluginPackageParser
                        .keyFingerprint(
                            publicKeyB64: existing!
                                .package.manifest
                                .publicKey)
                    : "",
                configLabels: m.config.map {
                    $0.label
                        + ($0.required ? " *" : "")
                })
        }
    }
    func scopeName(_ scope: String) -> String {
        Lang.t("bridge.cap_" + [
            "read": "view", "write": "edit",
            "ops": "maintain", "ui": "uidrive",
        ][scope, default: scope])
    }
    func scopeGranted(_ scope: String) -> Bool {
        scope == "read" || bridge.scopes.contains(scope)
    }
    /// 工具按权限层分组（与分发器同单源）。
    func groupedTools(
        _ data: DetailData
    ) -> [(scope: String, labels: [String])] {
        var groups: [(String, [String])] = []
        for scope in ["read", "write", "ops"] {
            let labels = data.tools.filter { name in
                if BridgeDispatcher.writeScopeTools
                    .contains(name) {
                    return scope == "write"
                }
                if BridgeDispatcher.opsScopeTools
                    .contains(name) {
                    return scope == "ops"
                }
                return scope == "read"
            }.sorted().map(toolLabel)
            if !labels.isEmpty {
                groups.append((scope, labels))
            }
        }
        if !data.uiDrive.isEmpty {
            groups.append(("ui", data.uiDrive.sorted()
                .map { cap in
                    switch cap {
                    case "tap":
                        return Lang.t(
                            "bridge.plugin_uidrive_tap")
                    case "scroll":
                        return Lang.t(
                            "bridge.plugin_uidrive_scroll")
                    default:
                        return Lang.t(
                            "bridge.plugin_uidrive_input")
                    }
                }))
        }
        return groups
    }
    @ViewBuilder
    func detailChip(
        _ text: String, _ color: Color
    ) -> some View {
        BridgeCapsule(text: text, color: color)
    }
    @ViewBuilder
    func detailPrimary(
        _ title: String, enabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(T.accent)
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.panelS))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
    }
    @ViewBuilder
    func detailSheet(
        _ target: DetailTarget) -> some View {
        if let data = detailData(target) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    detailHeader(data)
                    // 描述与名称/版本逐字重复时不
                    // 再显（头已呈名称与版本）。
                    if !data.description.isEmpty,
                       data.description != data.name,
                       data.description != data.version {
                        Text(data.description)
                            .font(FontFactory.font(
                                size: f14, weight: .regular))
                            .foregroundStyle(T.textMain)
                    }
                    detailPermissions(data)
                    detailActions(target, data)
                }
                .padding(20)
            }
            .background(T.bg)
        }
    }
    @ViewBuilder
    func detailHeader(
        _ data: DetailData) -> some View {
        HStack(alignment: .center, spacing: 14) {
            pluginBadge(symbol: data.iconSymbol,
                        tint: data.iconTint,
                        detail: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(data.name)
                    .font(FontFactory.font(
                        size: f20, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text("\(data.version) · \(data.author)")
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                detailChip(
                    Lang.t(data.signed
                        ? "bridge.plugin_signed"
                        : "bridge.plugin_unsigned"),
                    data.signed ? T.success : T.warning)
            }
            Spacer()
        }
    }
    @ViewBuilder
    func detailPermissions(
        _ data: DetailData) -> some View {
        let needed = BridgeToolDeclaration
            .requiredScopes(declared: data.tools)
            + (data.uiDrive.isEmpty ? [] : ["ui"])
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.plugin_permissions"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            ForEach(groupedTools(data),
                    id: \.scope) { group in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(scopeName(group.scope))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.textMain)
                        detailChip(
                            Lang.t(scopeGranted(group.scope)
                                ? "bridge.plugin_scope_granted"
                                : "bridge.plugin_scope_not_granted"),
                            scopeGranted(group.scope)
                                ? T.success : T.warning)
                        Spacer()
                    }
                    ForEach(group.labels, id: \.self) {
                        label in
                        HStack(spacing: 8) {
                            Image(systemName: Icons.checkmark)
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.panelGlyphMuted)
                            Text(label)
                                .font(FontFactory.font(
                                    size: f13,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                        }
                        .padding(.leading, 4)
                    }
                }
            }
            Text(Lang.tf(
                "bridge.plugin_scope_relation",
                ["needed": needed.map(scopeName)
                    .joined(separator: " · "),
                 "granted": bridge.scopes.isEmpty
                     ? Lang.t("bridge.scopes_none")
                     : bridge.scopes.map(scopeName)
                         .joined(separator: " · ")]))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if data.tools.contains("diag_stream_snapshot") {
                Text(Lang.t("bridge.plugin_diag_privacy"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if !data.uiDrive.isEmpty {
                Text(Lang.tf(
                    "bridge.plugin_uidrive_declared",
                    ["caps": data.uiDrive.sorted()
                        .joined(separator: " · ")]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            // net 声明逐条目明示（安装确认/
            // 商店详情同面，NET.md §2）；有
            // net 时 legacy 域名行不重复。
            ForEach(data.net, id: \.entryKey) {
                entry in
                Text(entry.host + " "
                    + entry.methods
                        .joined(separator: "/")
                    + " "
                    + entry.paths
                        .joined(separator: " ")
                    + "。"
                    + Lang.t(
                        "bridge.plugin_net_purpose")
                    + entry.purpose)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if data.net.isEmpty
                && !data.network.isEmpty {
                Text(Lang.tf(
                    "bridge.plugin_network_declared",
                    ["domains": data.network.sorted()
                        .joined(separator: " · ")]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if !data.configLabels.isEmpty {
                Text(Lang.t("bridge.plugin_config")
                    + "："
                    + data.configLabels.joined(
                        separator: " · "))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
        }
        .padding(16)
        .glassCard(radius: Radius.panel)
    }
    @ViewBuilder
    func detailActions(
        _ target: DetailTarget,
        _ data: DetailData) -> some View {
        switch target {
        case .installed(let id):
            if let item = store.installed
                .first(where: { $0.id == id }) {
                VStack(alignment: .leading, spacing: 14) {
                    if item.package.needsManualRun {
                        detailPrimary(
                            Lang.t(ui.runningId == id
                                ? "bridge.plugin_running"
                                : "bridge.plugin_run"),
                            enabled: item.enabled
                                && ui.runningId == nil
                        ) { run(item) }
                    } else {
                        // 只读盘点类安装即生效不设
                        // 运行钮（判据 needsManualRun）。
                        Text(Lang.t(ui.runningId == id
                            ? "bridge.plugin_running"
                            : "bridge.plugin_auto_effective"))
                            .font(FontFactory.font(
                                size: f13, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                            .padding(16)
                            .frame(maxWidth: .infinity,
                                alignment: .leading)
                            .glassCard(radius: Radius.panel)
                    }
                    HStack {
                        Text(Lang.t(
                            "bridge.plugin_enabled"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { item.enabled },
                            set: {
                                store.setEnabled(id, $0)
                                if $0, !item.package
                                    .needsManualRun { run(item) }
                            }))
                            .labelsHidden()
                            .tint(T.switchOn)
                            .accessibilityLabel(data.name)
                    }
                    .padding(16)
                    .glassCard(radius: Radius.panel)
                    // 配置表单（宿主原生渲染，
                    // secret 不回显、安全面标记
                    // moment.safety.config）。
                    if !item.package.manifest
                        .config.isEmpty {
                        BridgePluginConfigForm(
                            manifest: item.package
                                .manifest,
                            onSaved: {
                                // 配置保存立即生效：只读
                                // 类自动重跑，副作用不代跑。
                                if item.enabled, !item.package
                                    .needsManualRun { run(item) }
                            })
                    }
                    // 命令位逐插件授权（默认关，
                    // PHASE3 §3；无声明不呈现）。
                    BridgePluginCommandGrantView(
                        manifest: item.package
                            .manifest)
                    // AI 段（独立授权逐 mode 勾
                    // 选/日上限/用量账，PHASE3 §5）。
                    BridgePluginAISection(item: item)
                    // 触发段（授权勾选/策略/待跑/
                    // 运行账，PHASE3 §4）。
                    BridgePluginTriggerSection(
                        item: item)
                    // net 段（第五维授权总开关+
                    // 逐条目勾选，默认关；无声明
                    // 不呈现）。
                    BridgePluginNetSection(item: item)
                    Button(role: .destructive) {
                        ui.confirmUninstallId = id
                    } label: {
                        Text(Lang.t(
                            "bridge.plugin_uninstall"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.dangerFg)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .confirmationDialog(
                        Lang.tf(
                            "bridge.plugin_uninstall_confirm",
                            ["name": data.name]),
                        isPresented: Binding(
                            get: {
                                ui.confirmUninstallId == id
                            },
                            set: {
                                if !$0 {
                                    ui.confirmUninstallId = nil
                                }
                            }),
                        titleVisibility: .visible
                    ) {
                        Button(Lang.t(
                            "bridge.plugin_uninstall"),
                            role: .destructive) {
                            store.uninstall(id)
                            ui.confirmUninstallId = nil
                            ui.detail = nil
                        }
                        Button(Lang.t(
                            "bridge.plugin_cancel"),
                            role: .cancel) {
                            ui.confirmUninstallId = nil
                        }
                    }
                }
                // 配置/卸载面不可驱动（一期⑦）。
                .accessibilityIdentifier(
                    "moment.safety.plugin-detail-actions")
            }
        case .index(let id):
            if let entry = store.indexEntries
                .first(where: { $0.id == id }) {
                let installed = store.installed
                    .first(where: { $0.id == id })
                // 商店详情同口径：未装安装、已装
                // 关弹层并切已安装专属页（锤子
                // 菜单分页面后同页已安装组不复
                // 存在，只关弹层回商店页等于无
                // 跳转，2026-12-28 真机点名；
                // 更新只在已安装页执行，无第二
                // 入口）。
                detailPrimary(
                    Lang.t(installed == nil
                        ? "bridge.plugin_index_install"
                        : "bridge.plugin_view_installed"),
                    enabled: installed != nil
                        || ui.downloadingId == nil
                ) {
                    ui.detail = nil
                    if installed == nil {
                        downloadFromIndex(entry)
                    } else {
                        page = .installed
                    }
                }
            }
        case .pending:
            VStack(spacing: 10) {
                // 换钥全量确认（一期⑤）：旧→新
                // 指纹全值呈现后点安装才放行
                // （store 门默认拒未确认换钥）。
                if !data.previousFingerprint
                    .isEmpty
                    || !data.fingerprint.isEmpty {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        if !data
                            .previousFingerprint
                            .isEmpty {
                            Text(Lang.t(
                                "bridge.plugin_key_changed"))
                                .font(FontFactory.font(
                                    size: f13,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.warning)
                            HStack(spacing: 6) {
                                Image(systemName: Icons
                                    .exclamationmarkTriangleFill)
                                    .foregroundStyle(
                                        T.warning)
                                Text(data
                                    .previousFingerprint
                                    + " → "
                                    + (data.fingerprint
                                        .isEmpty
                                        ? "-"
                                        : data
                                            .fingerprint))
                                    .font(.system(
                                        size: f13,
                                        design:
                                            .monospaced))
                                    .foregroundStyle(
                                        T.warning)
                            }
                        } else {
                            Text(Lang.t(
                                "bridge.plugin_fingerprint")
                                + " " + data.fingerprint)
                                .font(.system(
                                    size: f13,
                                    design: .monospaced))
                                .foregroundStyle(
                                    T.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                }
                detailPrimary(
                    Lang.t("bridge.plugin_install_title")
                ) {
                    if let pkg = ui.pending {
                        install(pkg)
                    }
                    ui.pending = nil
                    ui.detail = nil
                }
                Button(Lang.t("bridge.plugin_cancel")) {
                    ui.pending = nil
                    ui.detail = nil
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textSecondary)
            }
            // 安装确认不可驱动（一期⑦安全面）。
            .accessibilityIdentifier(
                "moment.safety.plugin-install-confirm")
        }
    }
    /// 特性图标（商店/已安装同源；未声明回落
    /// 无框：字形分类色直显、无圆角框底，38pt
    /// 槽位保列表对齐）。
    @ViewBuilder
    func pluginBadge(
        symbol: String, tint: String,
        detail: Bool = false
    ) -> some View {
        Image(systemName: symbol.isEmpty
            ? Icons.pluginDefault : symbol)
            .iconToken(detail ? .pluginDetail : .plugin,
                       color: IconCategory
                           .color(tint))
    }
}
