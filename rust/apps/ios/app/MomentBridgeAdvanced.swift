// ── Moment 扩展高级页五组（2026-12-26 高级页
// 审计并入方案 A；272 批重叠收口）：运行状态
// 只承队列执行面、最近调用只在记录组、自动化
// 只承快捷指令、未配对/未开启状态只认扩展页
// hero（本页无 blocked 横幅）。SectionHeader+
// SetRow 同设置页体例；机制只消费既有状态机
// （队列计数、持续处理快照、通知授权态），
// 无接口不假接。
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
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var fontHub = FontHub.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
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
            statusGroup
            automationGroup
            notifyGroup
            recordsGroup
            developerGroup
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { refreshNotifyState() }
        // 授权行常显当前态：系统授权窗答完/去
        // 系统设置改完回前台即复读，不留旧态。
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                refreshNotifyState()
            }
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
    // ── 运行状态 ──────────────────────────
    // 队列执行面唯一：队列卡点开展开明细，
    // 自动化组不再复述队列行；最近调用只在
    // 记录组，状态组不另设调用汇总卡。
    private var statusGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_status"),
                topPad: 12)
            queueCard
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
        }
    }
    // ── 通知与灵动岛 ──────────────────────
    // 授权态只在授权行常显（三态 meta），
    // 通知开关注不随授权态复述拒绝说明。
    private func refreshNotifyState() {
        MomentLiveOps.notificationAuthStatus {
            ui.authStatus = $0
        }
        ui.notifyOn = MomentLiveOps.notifyEnabled
        ui.liveOn = MomentLiveOps.liveActivityEnabled
    }
    private var notifyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_notify_group"))
            VStack(spacing: 0) {
                toggleRow(
                    title: Lang.t("bridge.notify"),
                    note: Lang.t(
                        "bridge.adv_notify_note"),
                    warn: false,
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
                    icon: Icons.bell,
                    chevron:
                        ui.authStatus == "denied") {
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
                    // 空态入卡：与上行同卡分隔行式
                    // 呈现，不悬在卡外/无分隔。
                    divider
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
