// ── Moment 扩展「后台任务」页（2026-12-27
// 高级改名、开发者组迁插件页已安装下）：
// 运行状态只承队列执行面、最近调用只在记
// 录组、自动化只承快捷指令（扩展页无自动
// 化入口）、未配对/未开启状态只认扩展页
// hero。二级子页保留分组标题标签；机制只
// 消费既有状态机，无接口不假接。
import SwiftUI
import UIKit

struct GuideAnchor: Identifiable { let id: String }

struct BridgeStatusView: View {
    /// 所在面实际容器 W/H（分档单源）：push
    /// 整页 / D 右栏栏宽判内双列。
    var containerW: CGFloat
    var containerH: CGFloat
    private var dualColumn: Bool {
        ExtensionTier(containerW: containerW,
                      containerH: containerH)
            .featureTwoColumn
    }
    final class AdvUI: ObservableObject {
        @Published var showQueueDetail = false
        @Published var failedOnly = false
        @Published var expanded = false
        @Published var selectedCall: BridgeCallRecord?
        @Published var guideAnchor: String?
        @Published var notifyOn =
            MomentLiveOps.notifyEnabled
        @Published var liveOn =
            MomentLiveOps.liveActivityEnabled
        @Published var widgetKind =
            WidgetContentChannel.selectedKind
        // 推送授权态（CC346 回调刷新消费面，原 CC342 撞号顺延）：
        // 授权行已随融合迁设置权限面，本页只以
        // 通知行警示色承拒绝态即时呈现。
        @Published var authStatus = "notDetermined"
        @Published var notifyCats: [String: Bool] =
            Dictionary(uniqueKeysWithValues:
                MomentNotify.Kind.allCases.map {
                    ($0.rawValue,
                     MomentNotify.enabled($0)) })
    }
    @StateObject var ui = AdvUI()
    @ObservedObject var bridge = BridgeCoordinator.shared
    @ObservedObject var store = BridgePluginStore.shared
    @ObservedObject private var themeStore =
        ThemeLayoutStore.shared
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
        // 口径：本进程最近 20 次调用内的失败；
        // 队列卡 failed 为中继队列累计（含历史
        // 诊断参数件），两数范围不同不互证
        // （2026-12-30 真机队列 4 失败/记录 0）。
        // note_locked 已拦截不计失败（保护生效）。
        bridge.recentCalls.filter {
            BridgeCallLabel.isFailure($0.code) }
    }
    private var shownCalls: [BridgeCallRecord] {
        let base = ui.failedOnly ? failedCalls
            : bridge.recentCalls
        return ui.expanded ? base : Array(base.prefix(3))
    }
    var body: some View {
        // 分档归栏：左状态·自动化·通知、右
        // 记录；A 单列同序。右栏内双列认栏宽。
        Group {
            if dualColumn {
                SubpageTwoColumn(
                    gutter: SubpageTier.groupGutter) {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        statusGroup
                        automationGroup
                        notifyGroup
                    }
                } right: {
                    recordsGroup
                }
            } else {
                VStack(alignment: .leading,
                       spacing: 0) {
                    statusGroup
                    automationGroup
                    notifyGroup
                    recordsGroup
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            refreshNotifyState()
            // 失败态深链直达：切失败筛选并
            // 展开记录（标记消费恰一次）。
            if MomentLiveOps
                .consumeFailureDetail() {
                ui.failedOnly = true
                ui.expanded = true
            }
        }
        // 偏好开关回前台复读（系统设置改完
        // 回来不留旧态）；授权态认设置权限面。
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
    }
    // ── 运行状态 ──────────────────────────
    // 队列执行面唯一：队列卡点开展开明细，
    // 自动化组不再复述队列行；最近调用只在
    // 记录组，状态组不另设调用汇总卡。
    private var statusGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            queueCard
                .padding(.top, 12)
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
                    RowChevron(expanded: ui.showQueueDetail)
                }
                Text(Lang.t("bridge.adv_queue_hint"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PluginPressStyle())
        .bridgeHitTarget()
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private var queueLine: String {
        guard let q = bridge.queueStatus else {
            return Lang.t("bridge.queue_empty")
        }
        return BridgeQueueSummary.text(
            pending: q.pending, done: q.done,
            failed: q.failed, expired: q.expired,
            dead: q.dead)
    }
    private func runningRow(
        _ op: ContinuedSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Text(op.finished
                    ? Lang.t(op.success
                        ? "liveops.done"
                        : "liveops.failed")
                        + "：" + op.title
                    : Lang.tf("bridge.adv_running",
                              ["name": op.title]))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                if !op.finished
                    && op.id != "bridge-task" {
                    Button(Lang.t("bridge.adv_cancel")) {
                        continued.cancelSession(
                            id: op.id)
                    }
                    .font(FontFactory.font(
                        size: f13, weight: .bold))
                    .foregroundStyle(T.warning)
                    .bridgeHitTarget()
                }
            }
            // 进度细节：步名+已完成/已发起计数，
            // 与实况同账（按次呈现定版）。
            HStack(spacing: 8) {
                if !op.detail.isEmpty {
                    Text(op.detail)
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Text("\(op.done)/\(op.total)")
                    .font(FontFactory.font(
                        size: f12, weight: .regular)
                        .monospacedDigit())
                    .foregroundStyle(T.textSecondary)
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
                    icon: Icons.shortcuts,
                    iconColor: T.iconConnect) {
                    ui.guideAnchor = "shortcuts"
                }
                divider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_open_shortcuts"),
                    icon: Icons.shortcuts,
                    iconColor: T.accentFg) {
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
    // 桥通知偏好归扩展，本页不复述授权行。
    private func refreshNotifyState() {
        ui.notifyOn = MomentLiveOps.notifyEnabled
        ui.liveOn = MomentLiveOps.liveActivityEnabled
        for kind in MomentNotify.Kind.allCases {
            ui.notifyCats[kind.rawValue] =
                MomentNotify.enabled(kind)
        }
        MomentLiveOps.notificationAuthStatus {
            ui.authStatus = $0
        }
    }
    private var notifyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_notify_group"))
            VStack(spacing: 0) {
                toggleRow(
                    title: Lang.t("bridge.notify"),
                    note: Lang.t(
                        "bridge.adv_notify_note")
                        + " · " + Lang.t(
                            "notify.auth_"
                            + ui.authStatus),
                    warn: ui.authStatus == "denied",
                    isOn: Binding(
                        get: { ui.notifyOn },
                        set: {
                            ui.notifyOn = $0
                            MomentLiveOps.setNotifyEnabled(
                                $0
                            ) { ui.authStatus = $0 }
                        }))
                // 分类开关（推送利用线）：总开关
                // 下分任务/插件/备份/天气，认
                // MomentNotify 偏好单源；系统授权
                // 态与应用权限面同读一源。
                ForEach(
                    MomentNotify.Kind.allCases,
                    id: \.rawValue) { kind in
                    divider
                    toggleRow(
                        title: Lang.t(kind.titleKey),
                        note: Lang.t(kind.noteKey),
                        warn: false,
                        isOn: Binding(
                            get: {
                                ui.notifyCats[
                                    kind.rawValue]
                                    ?? kind.defaultOn
                            },
                            set: {
                                ui.notifyCats[
                                    kind.rawValue] = $0
                                MomentNotify.setEnabled(
                                    kind, $0)
                            }))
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
                divider
                // 小组件骨架配置面（2027-01-02
                // 裁定）：内容源槽位 app 内选型
                // （默认最近笔记直接生效）、样式
                // 槽位认主题插件声明随 index 更新、
                // 尺寸小/中/大骨架声明；快照经
                // App Group 下发 appex，不设小
                // 组件编辑面双轨。
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        Text(Lang.t(
                            "bridge.widget_content"))
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .foregroundStyle(
                                T.textMain)
                        Text(Lang.t(
                            "bridge.widget_content_note"))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                        Text(Lang.tf(
                            "bridge.widget_style_note",
                            ["name":
                                widgetStyleName]))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                            .accessibilityIdentifier(
                                "moment.widget.style")
                    }
                    Spacer()
                    Menu {
                        ForEach(
                            WidgetContentSnapshot
                                .kinds, id: \.self
                        ) { kind in
                            Button {
                                ui.widgetKind = kind
                                WidgetContentChannel
                                    .select(
                                        kind,
                                        library:
                                            bridge
                                            .library)
                            } label: {
                                if ui.widgetKind
                                    == kind {
                                    Label(
                                        Lang.t(
                                            "bridge.widget_kind_"
                                            + kind),
                                        systemImage:
                                            "checkmark")
                                } else {
                                    Text(Lang.t(
                                        "bridge.widget_kind_"
                                        + kind))
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(Lang.t(
                                "bridge.widget_kind_"
                                + ui.widgetKind))
                            Image(systemName:
                                "chevron.up.chevron.down")
                                .font(.caption2)
                        }
                        .font(FontFactory.font(
                            size: f13, weight: .bold))
                        .foregroundStyle(T.accentFg)
                    }
                    .accessibilityIdentifier(
                        "moment.widget.kind")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .glassCard(radius: Radius.panel)
        }
    }
    /// 骨架样式槽位状态：生效主题插件名，
    /// 未选/回落恒内建缺省（样式随插件
    /// index 更新，不等 app 包）。
    private var widgetStyleName: String {
        let options = ThemeLayoutStore.options(
            installed: store.installed)
        return ThemeLayoutSelection
            .effectiveOption(
                selected: themeStore.selectedId,
                options: options)?.name
            ?? Lang.t("bridge.theme_default")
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
                .momentSwitch()
                .accessibilityLabel(title)
                .onChange(of: isOn.wrappedValue) {
                    _ in BridgeHaptics.toggle()
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
    // ── 记录 ──────────────────────────────
    private var recordsGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("bridge.adv_records"),
                topPad: dualColumn ? 12 : 24)
            VStack(spacing: 0) {
                SetRow(
                    title: Lang.t("bridge.recent_calls"),
                    meta: bridge.recentCalls.first.map {
                        timeText($0.atMs)
                    },
                    icon: Icons.list,
                    iconColor: T.iconData) {
                    ui.failedOnly = false
                    SubpageTransition.perform { ui.expanded.toggle() }
                }
                divider
                SetRow(
                    title: Lang.t(
                        "bridge.adv_failed_records"),
                    meta: "\(failedCalls.count)",
                    icon: Icons.warning,
                    iconColor: T.iconWarn) {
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
                        .foregroundStyle(T.accentFg)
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
                            ? T.success
                            : BridgeCallLabel
                                .isBlocked(call.code)
                                ? T.textSecondary
                                : T.warning)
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
        .buttonStyle(PluginPressStyle())
        .bridgeHitTarget()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
    private func callDetail(
        _ call: BridgeCallRecord) -> some View {
        // 调用详情恒单列（分档裁定：不劈栏，
        // 不认整窗 tier）：标题 + 四行键值。
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(Lang.t("bridge.adv_call_detail"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                detailLine(Lang.t("tool." + call.tool),
                           BridgeCallLabel.result(
                               call.code))
                detailLine(BridgeCallLabel.source(
                               call.source),
                           "\(call.ms)ms")
                detailLine(timeText(call.atMs),
                           store.developerMode
                               ? call.code : "")
            }
            .padding(.horizontal, SubpageTier.sheetPadH)
            .padding(.top, 20)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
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
