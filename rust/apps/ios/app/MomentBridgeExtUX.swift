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
                .foregroundStyle(T.accent)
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
                .foregroundStyle(T.danger)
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
                    .foregroundStyle(T.accent)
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
                network: m.network,
                signed: m.isSigned,
                iconSymbol: m.iconSymbol,
                iconTint: m.iconTint)
        case .index(let id):
            guard let e = store.indexEntries
                .first(where: { $0.id == id })
            else { return nil }
            return DetailData(
                name: e.name, version: e.version,
                author: e.author,
                description: e.description,
                tools: e.tools, uiDrive: e.uiDrive,
                network: e.network,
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
                network: m.network,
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
                    : "")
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
                    if !data.description.isEmpty {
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
            if !data.network.isEmpty {
                Text(Lang.tf(
                    "bridge.plugin_network_declared",
                    ["domains": data.network.sorted()
                        .joined(separator: " · ")]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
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
                    detailPrimary(
                        Lang.t(ui.runningId == id
                            ? "bridge.plugin_running"
                            : "bridge.plugin_run"),
                        enabled: item.enabled
                            && ui.runningId == nil
                    ) { run(item) }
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
                            }))
                            .labelsHidden()
                            .accessibilityLabel(data.name)
                    }
                    .padding(16)
                    .glassCard(radius: Radius.panel)
                    Button(role: .destructive) {
                        ui.confirmUninstallId = id
                    } label: {
                        Text(Lang.t(
                            "bridge.plugin_uninstall"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.danger)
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
                // 商店详情同口径（272 批）：未装
                // 安装、已装跳已安装段（更新只
                // 在已安装段执行，无第二入口）。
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
                        ui.tab = .installed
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

/// 原地补授/收回 scope（2026-12-26 裁定）：
/// 不换密钥、不重配对；有效集认配对上限交集，
/// 超上限勾选在保存后自动收敛并明示。
struct BridgeScopeEditorView: View {
    @ObservedObject var bridge: BridgeCoordinator
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    final class UI: ObservableObject {
        @Published var write = false
        @Published var ops = false
        @Published var ui = false
        @Published var loaded = false
    }
    @StateObject private var ui = UI()
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    /// 超配对上限判据：中继上限非空且不含该
    /// scope 即配对时未授，行禁用并明注；上限
    /// 未回带（未连接）不预判禁用。
    private func overCap(_ scope: String) -> Bool {
        !bridge.relayScopes.isEmpty
            && !bridge.relayScopes.contains(scope)
    }
    private func rowMeta(_ noteKey: String,
                         _ scope: String) -> String {
        overCap(scope)
            ? Lang.t(noteKey) + " · "
                + Lang.t("bridge.scope_over_cap")
            : Lang.t(noteKey)
    }
    var body: some View {
        // sheet 滚动：横屏 medium 不裁切（272）。
        ScrollView {
        VStack(alignment: .leading, spacing: 14) {
            Text(Lang.t("bridge.permission_adjust_title"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            // 说明只留一句（半屏审计补差）。
            Text(Lang.t("bridge.scope_editor_note"))
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textSecondary)
            // 四行各带副标题，文案与扩展 2×2
            // 格说明同源（pair_cap_*_note）。
            ToggleRow(
                title: Lang.t("bridge.cap_view"),
                meta: Lang.t("bridge.pair_cap_view_note")
                    + " · "
                    + Lang.t("bridge.scope_read_locked"),
                glyph: .eye,
                isOn: .constant(true))
                .disabled(true)
            ToggleRow(
                title: Lang.t("bridge.cap_edit"),
                meta: rowMeta(
                    "bridge.pair_cap_edit_note", "write"),
                glyph: .pencil,
                isOn: $ui.write)
                .disabled(overCap("write"))
                .opacity(overCap("write") ? 0.55 : 1)
            ToggleRow(
                title: Lang.t("bridge.cap_maintain"),
                meta: rowMeta(
                    "bridge.pair_cap_maintain_note", "ops"),
                glyph: .wrench,
                isOn: $ui.ops)
                .disabled(overCap("ops"))
                .opacity(overCap("ops") ? 0.55 : 1)
            ToggleRow(
                title: Lang.t("bridge.cap_uidrive"),
                meta: rowMeta(
                    "bridge.pair_cap_uidrive_note", "ui"),
                glyph: .cursor,
                isOn: $ui.ui)
                .disabled(overCap("ui"))
                .opacity(overCap("ui") ? 0.55 : 1)
            // 底部双 pill 并排：取消灰、保存蓝
            // 填充，等宽同高。
            HStack(spacing: 12) {
                Button(Lang.t("bridge.plugin_cancel")) {
                    dismiss()
                }
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    T.textSecondary.opacity(
                        T.capsuleTintOpacity),
                    in: Capsule())
                Button(Lang.t("bridge.scope_save")) {
                    var desired = ["read"]
                    if ui.write { desired.append("write") }
                    if ui.ops { desired.append("ops") }
                    if ui.ui { desired.append("ui") }
                    bridge.updateScopes(desired)
                    dismiss()
                }
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(T.accent, in: Capsule())
            }
            .padding(.top, 6)
        }
        .padding(20)
        // 授权配置面不可驱动（一期⑦）。
        .accessibilityIdentifier(
            "moment.safety.scope-editor")
        }
        .onAppear {
            guard !ui.loaded else { return }
            ui.loaded = true
            ui.write = bridge.scopes.contains("write")
            ui.ops = bridge.scopes.contains("ops")
            ui.ui = bridge.scopes.contains("ui")
        }
    }
}
