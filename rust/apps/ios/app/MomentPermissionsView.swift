// ── 权限页呈现（三组+摘要，权限页批）：状态
// 真读与请求分发在 MomentPermissions.swift。
import SwiftUI
import UIKit

// ── 权限页（设置族：ChromeView + settingsContent-
// Frame + SetRow 家族行形态；呈现/交互细节经
// fix_permissions_uiux 按设置族口径调优：图标列、
// 行距、状态色分组、胶囊标示、整行命中、切换
// 过渡——功能与状态口径零改动） ────────────────
struct PermissionsView: View {
    final class PermUI: ObservableObject {
        @Published var showUnused = false
        @Published var showBridge = false
    }
    @StateObject var ui = PermUI()
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var center = PermCenter()
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：本页为设置页导航目标、同宿同
    // 链，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style；
    // 派生与 UIFontMetrics 同表）。
    private var f12: CGFloat { FontFactory.scaledSize(12, style: .caption1) }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    private func permSection(
        _ key: String, _ kinds: [PermKind],
        _ topPad: CGFloat
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: Lang.t(key),
                          topPad: topPad)
            card(kinds)
        }
        .frame(maxWidth: .infinity)
    }

    var body: some View {
        ChromeView(title: Lang.t("perm.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    summaryCard
                    if SubpageLayout.tier.settingsTwoColumn {
                        HStack(alignment: .top,
                               spacing: SubpageTier
                                .groupGutter) {
                            permSection(
                                "perm.section_active",
                                PermKind.activeKinds, 16)
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                unusedSection
                                permSection(
                                    "perm.section_declared",
                                    PermKind.declaredKinds,
                                    24)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        permSection("perm.section_active",
                                    PermKind.activeKinds,
                                    16)
                        unusedSection
                        permSection("perm.section_declared",
                                    PermKind.declaredKinds,
                                    24)
                    }
                }
                .settingsContentFrame(.wide)
            }
        }
        // 自检驱动注册（feat_diag_coverage_
        // census）：权限页判读面——此前各权限项
        // 状态只在请求结果行里留痕、页面当前全
        // 集状态桥侧不可读，本面逐项以 PermKind
        // token 为键回读 PermCenter 活状态（与
        // 呈现同源真读、不另缓存）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.permissions",
                kind: "page",
                instance: "-",
                state: [
                    "notifications": {
                        center.statuses[.notifications]?
                            .token ?? "unknown"
                    },
                    "location": {
                        center.statuses[.location]?
                            .token ?? "unknown"
                    },
                    "camera": {
                        center.statuses[.camera]?
                            .token ?? "unknown"
                    },
                    "photo_read": {
                        center.statuses[.photoRead]?
                            .token ?? "unknown"
                    },
                    "photo_add": {
                        center.statuses[.photoAdd]?
                            .token ?? "unknown"
                    },
                    "microphone": {
                        center.statuses[.microphone]?
                            .token ?? "unknown"
                    },
                    "faceid": {
                        center.statuses[.faceID]?
                            .token ?? "unknown"
                    },
                    "local_network": {
                        center.statuses[.localNetwork]?
                            .token ?? "unknown"
                    },
                    "calendar": {
                        center.statuses[.calendar]?
                            .token ?? "unknown"
                    },
                    "reminders": {
                        center.statuses[.reminders]?
                            .token ?? "unknown"
                    },
                    "live_activities": {
                        center.statuses[.liveActivities]?
                            .token ?? "unknown"
                    },
                    "background": {
                        center.statuses[.background]?
                            .token ?? "unknown"
                    },
                    "push_env": {
                        center.statuses[.pushEnv]?
                            .token ?? "unknown"
                    },
                    "siri": { center.statuses[.siri]?.token ?? "unknown" },
                ])
        })
        .onAppear {
            DiagLog.shared.log(.trace,
                "SET permissions enter")
            center.refreshAll()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                center.refreshAll()
            }
        }
    }

    private var summaryCard: some View {
        let active = PermKind.activeKinds.map {
            center.statuses[$0] ?? .unknown
        }
        let ok = active.filter {
            $0.userWordKey == "perm.status_on"
        }.count
        let denied = active.filter {
            $0.userWordKey == "perm.status_off_word"
        }.count
        return VStack(alignment: .leading, spacing: 6) {
            Text(denied > 0
                ? Lang.tf("perm.summary_denied",
                    ["ok": "\(ok)",
                     "denied": "\(denied)"])
                : Lang.tf("perm.summary_ok",
                    ["ok": "\(ok)"]))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Button(Lang.t("perm.split_line")) {
                ui.showBridge = true
            }
            .font(FontFactory.font(
                size: f12, weight: .regular))
            .foregroundStyle(T.accent)
            .bridgeHitTarget()
            .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Radius.panel)
        .padding(.top, 4)
        .sheet(isPresented: $ui.showBridge) {
            // sheet 实际容器宽喂扩展主页谓词
            // （272 批：不认整窗，窄 sheet 单列）。
            GeometryReader { geo in
                BridgeSettingsView(
                    containerW: max(0, geo.size.width
                        - 2 * SubpageLayout.tier
                            .contentPadH
                        - SubpageLayout
                            .railTrailingExtra))
            }
        }
    }
    private var unusedSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t("perm.section_unused"),
                topPad: 24)
            VStack(spacing: 0) {
                Button {
                    SubpageTransition.perform { ui.showUnused.toggle() }
                } label: {
                    HStack(spacing: IconToken.rowSpacing(scale: SubpageLayout.tier.chromeScale)) {
                        Image(systemName: Icons.camera)
                            .iconToken(.row,
                                       color: T.accent)
                        VStack(alignment: .leading,
                               spacing: 6) {
                            Text(Lang.t(
                                "perm.unused_summary"))
                                .font(FontFactory.font(
                                    size: f16,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                            Text(Lang.t(
                                "perm.unused_note"))
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.glassLabel)
                        }
                        Spacer()
                        Text(Lang.t(
                            "perm.status_not_requested"))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                        Image(systemName: ui.showUnused
                            ? Icons.chevronDown
                            : Icons.chevronRight)
                            .foregroundStyle(
                                T.panelGlyphMuted)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if ui.showUnused {
                    ForEach(PermKind.unusedKinds,
                            id: \.self) { kind in
                        rowDivider
                        row(kind)
                    }
                }
            }
            .glassCard(radius: Radius.panel)
        }
        .frame(maxWidth: .infinity)
    }
    private func card(_ kinds: [PermKind]) -> some View {
        VStack(spacing: 0) {
            ForEach(kinds.indices, id: \.self) { idx in
                if idx > 0 { rowDivider }
                row(kinds[idx])
            }
        }
        .glassCard(radius: Radius.panel)
    }

    /// 行形态（fix_permissions_uiux，对齐设置族）：
    /// 图标列走 SetRow 形态（槽 24、字形封顶、
    /// accent、spacing 11）；有动作的行整行成钮
    /// （SetRow 式 RowPressStyle + contentShape，
    /// 命中区 = 整行），胶囊只是行内的动作标示、
    /// 不再自成小钮；无动作行保持静态呈现。
    @ViewBuilder
    private func row(_ kind: PermKind) -> some View {
        let status = center.statuses[kind] ?? .unknown
        if let act = rowAction(kind, status) {
            Button(action: act) {
                rowContent(kind, status)
            }
            .buttonStyle(RowPressStyle(radius: 0))
            .accessibilityLabel(Lang.t(kind.titleKey))
        } else {
            rowContent(kind, status)
        }
    }

    /// 行动作收口：可请求态走 PermCenter.request、
    /// 实况走系统设置深链（全 App 仅此一类，PC44-4
    /// 口径不变）；余状态（已授权/已拒绝/已声明/
    /// 探针进行中）无动作、整行不可点。
    private func rowAction(_ kind: PermKind,
                           _ status: PermStatus)
        -> (() -> Void)? {
        if kind == .liveActivities
            || status == .denied
            || status == .restricted
            || status == .disabled {
            return { openAppSettings() }
        }
        guard showsRequest(kind, status) else {
            return nil
        }
        return { center.request(kind) }
    }

    private func rowContent(_ kind: PermKind,
                            _ status: PermStatus)
        -> some View {
        HStack(alignment: .center, spacing: 11) {
            Image(systemName: kind.icon)
                .iconToken(.row, color: T.accent)
            VStack(alignment: .leading, spacing: 6) {
                Text(Lang.t(kind.titleKey))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                if showsNote(kind, status) {
                    Text(noteText(kind, status))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        // 长注行距（手势页说明口径，
                        // 0.55 倍字号随 DT 缩放）。
                        .lineSpacing(f12 * 0.55)
                        .foregroundStyle(T.glassLabel)
                }
            }
            Spacer()
            trailing(kind, status)
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
        .contentShape(Rectangle())
        // 状态切换过渡（全家 0.15 easeOut 惯例）：
        // 状态词更替与胶囊出入不再硬切，通知状态
        // 异步到达的一拍跳变同受此缓动收口。
        .animation(.easeOut(duration: 0.15),
                   value: status)
    }

    private func noteText(
        _ kind: PermKind, _ status: PermStatus
    ) -> String {
        if status == .denied || status == .restricted
            || status == .disabled {
            switch kind {
            case .notifications:
                return Lang.t(
                    "perm.consequence_notifications")
            case .location:
                return Lang.t(
                    "perm.consequence_location")
            case .liveActivities:
                return Lang.t("perm.consequence_live")
            default:
                return Lang.t(
                    "perm.consequence_generic")
            }
        }
        if status == .restricted {
            return Lang.t(kind.noteKey) + " · "
                + Lang.t("perm.note_restricted")
        }
        var base = Lang.t(kind.noteKey)
        if status == .limited {
            base += " · " + Lang.t(
                "perm.note_photo_limited")
        } else if status == .writeOnly {
            base += " · " + Lang.t(
                "perm.note_write_only")
        }
        return base
    }
    @ViewBuilder
    private func trailing(_ kind: PermKind,
                            _ status: PermStatus)
        -> some View {
        HStack(spacing: 10) {
            // 「未请求」状态词与请求标示并置属重复
            // 信息（用户 2026-11-28 装机反馈）：请
            // 求标示在位时该词隐去（标示即表意）；
            // 余状态词（已授权/已拒绝等）照常呈现，
            // 状态值本身不动。
            if !(status == .notDetermined
                 && showsRequest(kind, status)) {
                Text(Lang.t(status.userWordKey))
                    // 状态词（语言页状态口径）：12pt
                    // 常规字重的信息呈现，着色只表
                    // 状态分组、不作操作强调（操作在
                    // 标示）。
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(statusTint(status))
            }
            if showsRequest(kind, status) {
                actionMark(label: Lang.t("perm.request"))
            }
            if kind == .liveActivities
                || status == .denied
                || status == .restricted
                || status == .disabled {
                Image(systemName: Icons.chevronRight)
                    .font(FontFactory.font(
                        size: f12, weight: .bold))
                    .foregroundStyle(T.panelGlyphMuted)
                    .accessibilityLabel(Lang.t(
                        "perm.open_settings"))
            }
        }
    }

    /// 行注显示条件（用户 2026-11-28 装机反馈改
    /// 判）：功能说明注恒显；「暂无功能使用」注
    /// （noteIsNoFeature）未请求态不显、被请求过
    /// （状态进入请求后结果集）才显，文案逐字不
    /// 动。结果集逐项按各框架状态面定：
    /// - 标准授权面（日历/相机/麦克风/相册读/相
    ///   册存/提醒）：已授权/已拒绝/受限制/仅写
    ///   入；未请求（.notDetermined）与未读到
    ///   （.unknown）不显；
    /// - 本地网络：探针即请求面，未探针
    ///   （.unknown）不显，探针启动后（检测中/
    ///   浏览可用/已拒绝/未能确定）显；
    /// - Face ID：无未定态，出钮条件「不可用」
    ///   即其未请求等值态（showsRequest 同口
    ///   径），不显；可用才显。
    private func showsNote(_ kind: PermKind,
                           _ status: PermStatus) -> Bool {
        guard kind.noteIsNoFeature else { return true }
        switch kind {
        case .localNetwork:
            return status != .unknown
        case .faceID:
            return status == .available
        default:
            switch status {
            case .granted, .denied, .restricted, .writeOnly, .limited:
                return true
            default:
                return false
            }
        }
    }

    /// 请求钮可见性：未定状态才出（已授权/已拒绝
    /// 不出钮——系统不会再弹，点按无意义）；Face
    /// ID 以「不可用」为出钮条件（不可用含未定同
    /// 意，评估即触发面）；本地网络恒可重探（探针
    /// 进行中除外）。
    private func showsRequest(_ kind: PermKind,
                              _ status: PermStatus)
        -> Bool {
        guard kind.hasRequestSurface,
              !PermKind.unusedKinds.contains(kind)
        else { return false }
        switch kind {
        case .faceID:
            return status == .unavailable
        case .localNetwork:
            return status != .probing
        default:
            return status == .notDetermined
        }
    }

    /// 状态着色（fix_permissions_uiux 改判 impl_
    /// permission_center §五的强调色口径）：可用态
    /// 走成功令牌单点（--color-success；原 accent
    /// 蓝与操作标示同色、整列已授权时读作链接）；
    /// 受阻态（已拒绝/受限制）统一警告色（原受限
    /// 制落次级、与已拒绝同为受阻却分色含糊）；
    /// 余（未请求/未检测/检测中/未能确定/已关
    /// 闭/已声明/不可用）皆次级。状态真值不变，
    /// 只改呈现分组。
    private func statusTint(_ status: PermStatus)
        -> Color {
        switch status {
        case .granted, .enabled, .available, .lanOK,
             .writeOnly:
            return T.success
        case .denied, .restricted, .disabled:
            return T.warning
        default:
            return T.textSecondary
        }
    }

    /// 动作标示（用户 2026-11-28 装机反馈改判，
    /// 取代 fix_permissions_uiux 的文字胶囊）：
    /// 「请求」与「去系统设置」文字一律退役，全
    /// 页动作行统一为 SVG 引导字形
    /// （PermGuideGlyph）一枚——尺寸/视觉重量与
    /// 设置族图标列对齐（字形 f16 喂点、描边主
    /// 文字色）。本体不是按钮——点按由整行钮承
    /// 接（行形态注见 row），此处只作动作可达性
    /// 的视觉标示；无障碍标签保留原动作语义
    /// （请求 / 去系统设置，与日志页导出图钮先
    /// 例同口径：图钮呈现、accessibilityLabel
    /// 留原文），实况行深链动作本身不变。
    /// 圆形包裹退役（用户 2026-11-29 改判）：
    /// 原玻璃圆底（36 盒 + pill 玻璃）去除、字
    /// 形裸呈；占位盒 36×36 恒定不摘——去包裹
    /// 只摘底形，行高/尾随间距/字形视觉重心
    /// （盒心）逐值不变。
    private func actionMark(label: String) -> some View {
        Image(systemName: Icons.chevronRight)
            .chevronGlyph()
            .accessibilityLabel(label)
    }

    /// 系统设置深链（仅实况一类：其开关只在系统
    /// 设置内，App 内无可用的请求/切换 API）。
    private func openAppSettings() {
        if let url = URL(string:
            UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

