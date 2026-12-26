// ── Moment 扩展高级页五组（2026-12-26 高级页
// 审计并入方案 A）：运行状态/自动化/通知与
// 灵动岛/记录/开发者。SectionHeader+SetRow 同
// 设置页体例；机制只消费既有状态机（队列计数、
// 持续处理快照、通知授权态），无接口不假接。
import SwiftUI
import UIKit

struct GuideAnchor: Identifiable { let id: String }

struct BridgeAdvancedView: View {
    final class AdvUI: ObservableObject {
        @Published var showQueueDetail = false
        @Published var failedOnly = false
        @Published var expanded = false
        @Published var selectedCall: BridgeCallRecord?
        @Published var authStatus = "notDetermined"
        @Published var confirmDevMode = false
        @Published var guideAnchor: String?
        @Published var notifyOn =
            MomentLiveOps.notifyEnabled
        @Published var liveOn =
            MomentLiveOps.liveActivityEnabled
    }
    @StateObject var ui = AdvUI()
    @ObservedObject var bridge = BridgeCoordinator.shared
    @ObservedObject var store = BridgePluginStore.shared
    @ObservedObject var continued =
        MomentContinuedProcessing.shared
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    /// 所在面实际容器内容宽（272 批：右栏
    /// 分栏宽/push 整宽），状态卡并排认容器
    /// 阈值、不认整窗双栏谓词。
    var containerW: CGFloat
    private var statusSideBySide: Bool {
        SubpageLayout.tier.twoColumn(
            containerW: containerW,
            gutter: SubpageTier.innerGutter)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var blocked: Bool {
        !bridge.isPaired || !bridge.enabled
    }
    private var failedCalls: [BridgeCallRecord] {
        bridge.recentCalls.filter { $0.code != "ok" }
    }
    private var shownCalls: [BridgeCallRecord] {
        let base = ui.failedOnly ? failedCalls
            : bridge.recentCalls
        return ui.expanded ? base : Array(base.prefix(3))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if blocked { blockedBanner }
            statusGroup
            automationGroup
            notifyGroup
            recordsGroup
            developerGroup
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            MomentLiveOps.notificationAuthStatus {
                ui.authStatus = $0
            }
            ui.notifyOn = MomentLiveOps.notifyEnabled
            ui.liveOn = MomentLiveOps.liveActivityEnabled
        }
        .sheet(item: Binding(
            get: { ui.guideAnchor.map { GuideAnchor(id: $0) } },
            set: { ui.guideAnchor = $0?.id })) { anchor in
            UserGuideView(initialAnchor: anchor.id)
        }
        .sheet(item: $ui.selectedCall) { call in
            callDetail(call)
        }
        .confirmationDialog(
            Lang.t("bridge.adv_dev_confirm_title"),
            isPresented: $ui.confirmDevMode,
            titleVisibility: .visible) {
            Button(Lang.t("bridge.adv_dev_confirm_title")) {
                store.developerMode = true
            }
            Button(Lang.t("bridge.plugin_cancel"),
                   role: .cancel) {}
        } message: {
            Text(Lang.t("bridge.adv_dev_confirm_note"))
        }
    }
    private var blockedBanner: some View {
        BridgeResultBanner(
            text: Lang.t(bridge.isPaired
                ? "bridge.adv_blocked_off"
                : "bridge.adv_blocked_unpaired"),
            ok: false, retry: nil)
            .padding(.bottom, 4)
    }
    // ── 运行状态 ──────────────────────────
    private var statusGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_status"),
                topPad: 12)
            if statusSideBySide {
                HStack(alignment: .top,
                       spacing: SubpageTier
                        .innerGutter) {
                    queueCard
                    callsCard
                }
            } else {
                queueCard
                callsCard.padding(.top, 12)
            }
            ForEach(continued.runningSessions) { op in
                runningRow(op).padding(.top, 12)
            }
            if ui.showQueueDetail {
                BridgeQueueDetailView(bridge: bridge)
                    .padding(.top, 12)
            }
        }
    }
    private var queueCard: some View {
        Button { SubpageTransition.perform { ui.showQueueDetail.toggle() } } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Circle()
                        .fill((bridge.queueStatus?.failed
                               ?? 0) > 0
                              ? T.warning : T.success)
                        .frame(width: 9, height: 9)
                    Text(queueLine)
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: ui.showQueueDetail
                        ? Icons.chevronDown
                        : Icons.chevronRight)
                        .chevronGlyph()
                }
                Text(Lang.t("bridge.adv_queue_hint"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .bridgeHitTarget()
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private var queueLine: String {
        guard let q = bridge.queueStatus,
              q.pending + q.done + q.failed
                  + q.expired > 0 else {
            return Lang.t("bridge.queue_empty")
        }
        return Lang.tf("bridge.adv_queue_line",
            ["pending": "\(q.pending)",
             "failed": "\(q.failed)"])
    }
    private var callsCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Circle()
                    .fill(failedCalls.isEmpty
                          ? T.success : T.warning)
                    .frame(width: 9, height: 9)
                Text(bridge.recentCalls.isEmpty
                    ? Lang.t("bridge.adv_calls_none")
                    : Lang.tf("bridge.adv_calls_line",
                        ["ok": "\(bridge.recentCalls.count - failedCalls.count)",
                         "total": "\(bridge.recentCalls.count)"]))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
            }
            if let last = failedCalls.first {
                Text(Lang.tf("bridge.adv_last_failure",
                    ["tool": Lang.t("tool." + last.tool),
                     "time": timeText(last.atMs)]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private func runningRow(
        _ op: ContinuedSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Text(Lang.tf("bridge.adv_running",
                             ["name": op.title]))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Button(Lang.t("bridge.adv_cancel")) {
                    continued.cancelSession(id: op.id)
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.warning)
                .bridgeHitTarget()
            }
            ProgressView(
                value: Double(op.done),
                total: Double(max(op.total, 1)))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
    }
    // ── 自动化 ────────────────────────────
    private var automationGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_automation"))
            VStack(spacing: 0) {
                SetRow(
                    title: Lang.t("bridge.queue_title"),
                    meta: queueMeta,
                    icon: Icons.queue) {
                    SubpageTransition.perform { ui.showQueueDetail.toggle() }
                }
                divider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_shortcuts"),
                    meta: Lang.t(
                        "bridge.adv_shortcuts_list"),
                    icon: Icons.shortcuts) {
                    ui.guideAnchor = "shortcuts"
                }
                divider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_open_shortcuts"),
                    icon: Icons.shortcuts) {
                    if let url = URL(
                        string: "shortcuts://") {
                        UIApplication.shared.open(url)
                    }
                }
            }
            .glassCard(radius: Radius.panel)
            .opacity(blocked ? 0.55 : 1)
        }
    }
    private var queueMeta: String {
        if !bridge.isPaired {
            return Lang.t("bridge.adv_blocked_unpaired")
        }
        if !bridge.enabled {
            return Lang.t("bridge.adv_blocked_off")
        }
        if (bridge.queueStatus?.pending ?? 0) > 0 {
            return Lang.t(
                "bridge.adv_queue_blocked_wait")
        }
        return Lang.t("bridge.adv_queue_normal")
    }
    // ── 通知与灵动岛 ──────────────────────
    private var notifyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_notify_group"))
            VStack(spacing: 0) {
                toggleRow(
                    title: Lang.t("bridge.notify"),
                    note: ui.authStatus == "denied"
                        ? Lang.t(
                            "bridge.adv_notify_denied_note")
                        : Lang.t("bridge.adv_notify_note"),
                    warn: ui.authStatus == "denied",
                    isOn: Binding(
                        get: { ui.notifyOn },
                        set: {
                            ui.notifyOn = $0
                            MomentLiveOps.setNotifyEnabled($0)
                            MomentLiveOps
                                .notificationAuthStatus {
                                    ui.authStatus = $0
                                }
                        }))
                divider
                SetRow(
                    title: Lang.t("bridge.adv_auth"),
                    meta: authMeta,
                    icon: Icons.bell) {
                    if ui.authStatus == "denied",
                       let url = URL(string:
                        UIApplication
                            .openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                divider
                toggleRow(
                    title: Lang.t("bridge.adv_live"),
                    note: Lang.t("bridge.adv_live_note"),
                    warn: false,
                    isOn: Binding(
                        get: { ui.liveOn },
                        set: {
                            ui.liveOn = $0
                            MomentLiveOps
                                .setLiveActivityEnabled($0)
                        }))
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private var authMeta: String {
        switch ui.authStatus {
        case "granted":
            return Lang.t("bridge.adv_auth_granted")
        case "denied":
            return Lang.t("bridge.adv_auth_denied")
        default:
            return Lang.t("bridge.adv_auth_notasked")
        }
    }
    private func toggleRow(
        title: String, note: String, warn: Bool,
        isOn: Binding<Bool>) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(note)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(warn
                        ? T.warning : T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(T.accent)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
    // ── 记录 ──────────────────────────────
    private var recordsGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_records"))
            VStack(spacing: 0) {
                SetRow(
                    title: Lang.t("bridge.recent_calls"),
                    meta: bridge.recentCalls.first.map {
                        timeText($0.atMs)
                    },
                    icon: Icons.list) {
                    ui.failedOnly = false
                    SubpageTransition.perform { ui.expanded.toggle() }
                }
                divider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_failed_records"),
                    meta: "\(failedCalls.count)",
                    icon: Icons.warning) {
                    ui.failedOnly = true
                    ui.expanded = true
                }
                if bridge.recentCalls.isEmpty {
                    Text(Lang.t("bridge.adv_calls_none"))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                } else {
                    ForEach(shownCalls) { call in
                        divider
                        callRow(call)
                    }
                    if (ui.failedOnly ? failedCalls
                        : bridge.recentCalls).count > 3 {
                        divider
                        Button(Lang.t(ui.expanded
                            ? "bridge.calls_show_less"
                            : "bridge.calls_show_all")
                            .replacingOccurrences(
                                of: "{count}",
                                with: "\((ui.failedOnly ? failedCalls : bridge.recentCalls).count)")) {
                            SubpageTransition.perform { ui.expanded.toggle() }
                        }
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(T.accent)
                        .bridgeHitTarget()
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(.horizontal, 16)
                    }
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private func callRow(
        _ call: BridgeCallRecord) -> some View {
        Button { ui.selectedCall = call } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(Lang.t("tool." + call.tool))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Text(BridgeCallLabel.result(call.code))
                        .font(FontFactory.font(
                            size: f12, weight: .bold))
                        .foregroundStyle(call.code == "ok"
                            ? T.success : T.warning)
                    Text(timeText(call.atMs))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Text(BridgeCallLabel.source(call.source)
                    + " · \(call.ms)ms"
                    + (store.developerMode
                       ? " · " + call.code : ""))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .bridgeHitTarget()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
    private func callDetail(
        _ call: BridgeCallRecord) -> some View {
        // sheet 加滚动：横屏 medium detent 下
        // 内容不裁切（272 批同族修复）。
        ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.adv_call_detail"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            detailLine(Lang.t("tool." + call.tool),
                       BridgeCallLabel.result(call.code))
            detailLine(BridgeCallLabel.source(call.source),
                       "\(call.ms)ms")
            detailLine(timeText(call.atMs),
                       store.developerMode
                           ? call.code : "")
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    private func detailLine(
        _ a: String, _ b: String) -> some View {
        HStack {
            Text(a)
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textMain)
            Spacer()
            Text(b)
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.textSecondary)
        }
    }
    // ── 开发者 ────────────────────────────
    private var developerGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_developer"))
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        HStack(spacing: 8) {
                            Text(Lang.t(
                                "bridge.plugin_devmode"))
                                .font(FontFactory.font(
                                    size: f16,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                            if store.developerMode {
                                BridgeCapsule(
                                    text: Lang.t(
                                        "bridge.adv_dev_on"),
                                    color: T.warning)
                            }
                        }
                        Text(Lang.tf(
                            "bridge.adv_unsigned_count",
                            ["count": "\(store.installed.filter { $0.unsigned }.count)"]))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { store.developerMode },
                        set: { on in
                            if on {
                                ui.confirmDevMode = true
                            } else {
                                store.developerMode = false
                            }
                        }))
                        .labelsHidden()
                        .tint(T.accent)
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_devmode"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                if store.developerMode {
                    Text(Lang.t(
                        "bridge.plugin_devmode_note"))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
            }
            .glassCard(radius: Radius.panel)
        }
    }
    private var divider: some View {
        Rectangle()
            .fill(T.panelGlyphMuted.opacity(0.35))
            .frame(height: 0.5)
            .padding(.leading, 16)
    }
    private func timeText(_ ms: Int64) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: Date(
            timeIntervalSince1970: Double(ms) / 1000))
    }
}
