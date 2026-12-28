// ── 权限页呈现（摘要卡含正在被使用项+
// AI 授权描述，权限请求组只留未授权项、
// 已声明 2 项；与扩展 AI 四层分面不合并、
// 不共用开关）：状态真读与请求分发在
// MomentPermissions.swift。
import SwiftUI
import UIKit

// ── 权限页（设置族：ChromeView + settingsContent-
// Frame + SetRow 家族行形态；呈现/交互细节经
// fix_permissions_uiux 按设置族口径调优：图标列、
// 行距、状态色分组、胶囊标示、整行命中、切换
// 过渡——功能与状态口径零改动） ────────────────
struct PermissionsView: View {
    /// 互链跳扩展页（2026-12-28）：摘要卡
    /// AI 授权描述句内「Moment 扩展」成链，
    /// 路由认设置面 onRoute 单点。
    var onOpenExtensions: (() -> Void)? = nil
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
                    // 权限请求组只留未授权项（已
                    // 授权移入摘要卡正在被使用，
                    // 请求卡自动隐藏对应项）；已
                    // 声明 2 项。宽屏两组并排（左
                    // 请求右已声明），窄屏单列纵
                    // 序；请求组空时只剩已声明。
                    // 请求组空时只剩已声明组全宽
                    // （不立空左栏+分隔线），谓词
                    // 并认请求组非空；双栏/切换认
                    // 共享组件（中分隔线、0.3s）。
                    SubpageColumnSwitch(
                        twoColumn: SubpageLayout.tier
                            .settingsTwoColumn
                            && !requestKinds.isEmpty) {
                        SubpageTwoColumn(
                            gutter: SubpageTier
                                .groupGutter) {
                            permSection(
                                "perm.group_request",
                                requestKinds, 16)
                        } right: {
                            permSection(
                                "perm.group_declared",
                                PermKind.declaredKinds,
                                16)
                        }
                    } single: {
                        VStack(alignment: .leading,
                               spacing: 0) {
                            if !requestKinds.isEmpty {
                                permSection(
                                    "perm.group_request",
                                    requestKinds, 16)
                            }
                            permSection(
                                "perm.group_declared",
                                PermKind.declaredKinds,
                                24)
                        }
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

    /// 正在被使用判定单点：已授权类状态
    /// （含部分授权/仅写入/本地网络可用）
    /// 入摘要卡，余留权限请求组。
    private func isInUse(_ kind: PermKind) -> Bool {
        switch center.statuses[kind] ?? .unknown {
        case .granted, .enabled, .available,
             .lanOK, .writeOnly, .limited:
            return true
        default:
            return false
        }
    }
    private var inUseKinds: [PermKind] {
        PermKind.grantKinds.filter(isInUse)
    }
    private var requestKinds: [PermKind] {
        PermKind.grantKinds.filter { !isInUse($0) }
    }

    /// 摘要 hero 全宽豁免（272 批登记）：
    /// 总览横贯两组之上、双栏共同页首，
    /// 入任一列都会使另一栏顶错位。计数
    /// 认授权组全集（已声明组无授权面、
    /// 不入计数）；卡内含 AI 授权描述与
    /// 正在被使用项（已授权行整行移入，
    /// 请求组对应项自动隐藏）。
    private var summaryCard: some View {
        let grant = PermKind.grantKinds.map {
            center.statuses[$0] ?? .unknown
        }
        let ok = grant.filter {
            $0.userWordKey == "perm.status_on"
        }.count
        let denied = grant.filter {
            $0.userWordKey == "perm.status_off_word"
        }.count
        let total = PermKind.grantKinds.count
        return VStack(alignment: .leading, spacing: 0) {
            Text(denied > 0
                ? Lang.tf("perm.summary_denied",
                    ["ok": "\(ok)",
                     "total": "\(total)",
                     "denied": "\(denied)"])
                : Lang.tf("perm.summary_ok",
                    ["ok": "\(ok)",
                     "total": "\(total)"]))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 16)
                .padding(.top, 14)
            CrossLinkLine(
                line: Lang.t("perm.split_line"),
                link: Lang.t("settings.bridge"),
                action: onOpenExtensions)
                .padding(.horizontal, 16)
                .padding(.top, 2)
            SectionHeader(
                text: Lang.t("perm.in_use_title"),
                topPad: 16)
                .padding(.horizontal, 16)
            if inUseKinds.isEmpty {
                Text(Lang.t("perm.in_use_none"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            } else {
                ForEach(inUseKinds.indices,
                        id: \.self) { idx in
                    if idx > 0 { rowDivider }
                    row(inUseKinds[idx])
                }
            }
        }
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .glassCard(radius: Radius.panel)
        .padding(.top, 4)
    }
    /// 双列窄列判据（行内状态词纵排消费）。
    private var dual: Bool {
        SubpageLayout.tier.settingsTwoColumn
    }
    /// 分类色映射（272 批，恒 accent 退役）：
    /// 创作面 catCreate、系统运维 catOps、
    /// 安全/网络 catDiag、Siri catConnector，
    /// 认 IconCategory 四类令牌。
    private func iconColor(
        _ kind: PermKind) -> Color {
        switch kind {
        case .camera, .photoRead, .photoAdd,
             .microphone:
            return IconCategory.color("create")
        case .faceID, .localNetwork:
            return IconCategory.color("diag")
        case .siri:
            return IconCategory.color("connector")
        case .notifications:
            return T.iconDanger
        case .location:
            return T.iconDiag
        case .calendar, .reminders,
             .liveActivities, .background,
             .pushEnv:
            return T.iconData
        }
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
    /// 图标列走 SetRow 形态（row 档槽、分类色、
    /// rowSpacing 令牌）；有动作的行整行成钮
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
        // 窄列状态词纵排（272 批）：双列状态
        // 词入标题列下置、尾随只留动作标示，
        // 不与标题/注横排挤压；单列逐值不变。
        HStack(alignment: .center, spacing: IconToken
            .rowSpacing(scale: SubpageLayout.tier
                .chromeScale)) {
            Image(systemName: kind.icon)
                .iconToken(.row,
                           color: iconColor(kind))
            VStack(alignment: .leading, spacing: 6) {
                Text(Lang.t(kind.titleKey))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                if showsNote(kind, status) {
                    Text(noteText(kind, status))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        // 长注行距（0.55 倍字号随
                        // DT 缩放）。
                        .lineSpacing(f12 * 0.55)
                        .foregroundStyle(T.glassLabel)
                }
                if dual {
                    statusWord(kind, status)
                }
            }
            Spacer()
            trailing(kind, status,
                     includeStatus: !dual)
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
    /// 状态词单点：「未请求」与请求标示并置
    /// 属重复信息（2026-11-28 反馈），标示
    /// 在位时隐去；余状态词照常，值不动。
    @ViewBuilder
    private func statusWord(_ kind: PermKind,
                            _ status: PermStatus)
        -> some View {
        if !(status == .notDetermined
             && showsRequest(kind, status)) {
            Text(Lang.t(status.userWordKey))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(statusTint(status))
        }
    }
    @ViewBuilder
    private func trailing(_ kind: PermKind,
                            _ status: PermStatus,
                            includeStatus: Bool)
        -> some View {
        HStack(spacing: 10) {
            if includeStatus {
                statusWord(kind, status)
            }
            if showsRequest(kind, status) {
                actionMark(label: Lang.t("perm.request"))
            }
            if kind == .liveActivities
                || status == .denied
                || status == .restricted
                || status == .disabled {
                RowChevron(accessibilityLabel: Lang.t(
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

    /// 动作标示：「请求」与「去系统设置」文字
    /// 退役，全页动作行统一 RowChevron 小圆
    /// 包裹单源（272 批 22:57 裁定，覆盖
    /// 2026-11-29 裸呈改判；槽 28 行高不变）。
    /// 本体不是按钮——点按由整行钮承接（行
    /// 形态注见 row），只作动作可达性视觉
    /// 标示；无障碍标签保留原动作语义，实况
    /// 行深链动作本身不变。
    private func actionMark(label: String) -> some View {
        RowChevron(accessibilityLabel: label)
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

