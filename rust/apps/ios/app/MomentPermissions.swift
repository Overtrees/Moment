// 权限中心（设置页子页，impl_permission_center.md）：
// 声明矩阵（impl_ios_entitlements_liveops.md 31 行）
// 的运行时收口。此前 B 段只落声明与嵌入，多数声明
// 没有对应的运行时请求代码路径，用户在真机上看不
// 到任何权限请求。本文件逐项：
// - 状态向系统真读（各框架 authorizationStatus /
//   等价读面），不推断、不缓存造假；
// - 可请求的走各自框架正道 API（点按才请求，禁止
//   启动/进页自动索取，与 §3.4 口径一致）；
// - 本地网络无状态/请求 API：以 Bonjour 浏览探针
//   （Network 框架浏览器）触发系统弹窗，探针结果如实
//   呈现（探针口径见 impl_permission_center
//   §五/§八，不冒充系统状态接口）；
// - 实况无弹窗：只读启用状态 + 系统
//   设置深链（深链仅此一类）；
// - 无授权面的已声明能力（后台任务 / 远程推送环
//   境）如实标「已声明」，无功能使用的在行注写明。
// 既有惰性请求点（天气定位链、桥设置页通知开关）
// 保持不动，本页不重复造请求路径、已授权项点按
// 无副作用。
import SwiftUI
import UIKit
import CoreLocation
import AVFoundation
import Photos
import LocalAuthentication
import UserNotifications
import EventKit
import Network
#if canImport(ActivityKit)
import ActivityKit
#endif

/// 权限项全集（与报告三态表逐行对应）。grant 组
/// 进「需要授权」节，declared 组进「已声明的能力」
/// 节（无用户授权面，只显已声明状态）。
enum PermKind: String, CaseIterable {
    case notifications, location, camera, photoRead,
         photoAdd, microphone, faceID, localNetwork,
         calendar, reminders, liveActivities, siri
    case background, pushEnv

    static let grantKinds: [PermKind] = [
        .notifications, .location, .camera, .photoRead,
        .photoAdd, .microphone, .faceID, .localNetwork,
        .calendar, .reminders, .liveActivities, .siri,
    ]
    static let declaredKinds: [PermKind] = [.background, .pushEnv]
    /// 应用权限三行（融合差项批真源口径）：
    /// 通知/定位/灵动岛，设置-权限面只留此
    /// 三行+互链句；Siri/暂无功能/已声明不
    /// 再入该面呈现（机制与状态真读不动，
    /// 自检锚仍全集回读）。摘要计数同认此集。
    static let activeKinds: [PermKind] = [
        .notifications, .location, .liveActivities,
    ]
    /// 暂无功能使用 8 项：折叠只读，不出请求钮。
    static let unusedKinds: [PermKind] = [
        .camera, .photoRead, .photoAdd, .microphone,
        .faceID, .localNetwork, .calendar, .reminders,
    ]

    /// Diag 打点 token（不本地化，与 SET 域口径同）。
    var token: String {
        switch self {
        case .notifications: return "notifications"
        case .location: return "location"
        case .camera: return "camera"
        case .photoRead: return "photo_read"
        case .photoAdd: return "photo_add"
        case .microphone: return "microphone"
        case .faceID: return "faceid"
        case .localNetwork: return "local_network"
        case .calendar: return "calendar"
        case .reminders: return "reminders"
        case .liveActivities: return "live_activities"
        case .siri: return "siri"
        case .background: return "background"
        case .pushEnv: return "push_env"
        }
    }

    var titleKey: String { "perm.item_" + token }
    var noteKey: String { "perm.note_" + token }

    /// 行图标（SF Symbol，设置族行图标体系）：优先
    /// 取全 App 已在用的符号（相册两项、清单、定位
    /// 均有现行使用点），余为部署目标（16.0）内长
    /// 期可用的系统符号，与各项系统设置面语义对应。
    var icon: String {
        switch self {
        case .notifications: return Icons.bellBadge
        case .location: return Icons.location
        case .camera: return Icons.camera
        case .photoRead: return Icons.photoOnRectangleAngled
        case .photoAdd: return Icons.photoBadgePlus
        case .microphone: return Icons.mic
        case .faceID: return Icons.faceid
        case .localNetwork: return Icons.network
        case .calendar: return Icons.calendar
        case .reminders: return Icons.checklist
        case .liveActivities: return Icons.timer
        case .siri: return Icons.waveform
        case .background: return Icons.arrowTriangle2Circlepath
        case .pushEnv: return Icons.paperplane
        }
    }

    /// 请求钮可见性（状态相关部分在 PermCenter 侧
    /// 的当前状态上判）：本类是否具备请求面。
    var hasRequestSurface: Bool {
        self != .background && self != .pushEnv
            && self != .liveActivities
    }

    /// 行注是否为「暂无功能使用」类（与五语
    /// perm.note_* 现行文案逐项对应：八项的注即
    /// 该句、文案逐字不动；余五项为功能说明、
    /// 恒显）。远程推送原亦为该句，经已声明组
    /// 归类改判（声明+账号侧配套，见
    /// fix_permissions_feedback63.md）注文案已
    /// 改写为真实状态说明，归功能说明注、不在
    /// 此列。本类行注的显示条件见
    /// PermissionsView.showsNote（用户 2026-11-28
    /// 装机反馈改判：未请求态不显、请求后才显）。
    var noteIsNoFeature: Bool {
        switch self {
        case .calendar, .camera, .faceID, .localNetwork,
             .microphone, .photoAdd, .photoRead,
             .reminders:
            return true
        default:
            return false
        }
    }
}

/// 授权状态（呈现与 Diag 共用一套枚举，token 为
/// Diag result 值、langKey 为呈现文案键）。
enum PermStatus {
    case granted, denied, restricted, notDetermined
    case writeOnly, enabled, disabled, declared, limited
    case available, unavailable
    case unknown, probing, inconclusive, lanOK

    var token: String {
        switch self {
        case .granted: return "granted"
        case .denied: return "denied"
        case .restricted: return "restricted"
        case .notDetermined: return "not_determined"
        case .writeOnly: return "write_only"
        case .limited: return "limited"
        case .enabled: return "enabled"
        case .disabled: return "disabled"
        case .declared: return "declared"
        case .available: return "available"
        case .unavailable: return "unavailable"
        case .unknown: return "unknown"
        case .probing: return "probing"
        case .inconclusive: return "inconclusive"
        case .lanOK: return "lan_ok"
        }
    }

    var langKey: String { "perm.status_" + token }
    /// 用户面四词收敛：已开启/已拒绝/未请求/不可用
    /// （已声明组例外保留已声明）。
    var userWordKey: String {
        switch self {
        case .granted, .enabled, .available, .lanOK,
             .writeOnly, .limited:
            return "perm.status_on"
        case .denied, .restricted, .disabled:
            return "perm.status_off_word"
        case .notDetermined, .unknown, .probing,
             .inconclusive:
            return "perm.status_not_requested"
        case .unavailable:
            return "perm.status_unavailable_word"
        case .declared:
            return "perm.status_declared"
        }
    }
}

/// 权限状态真读 + 请求分发单点。全 App 唯一的权
/// 限请求面（既有天气定位/桥通知开关是各自功能内
/// 的惰性点，不经此处、保持不动）。
final class PermCenter: NSObject, ObservableObject,
    CLLocationManagerDelegate {
    @Published var statuses: [PermKind: PermStatus] = [:]

    private let locManager = CLLocationManager()
    private let eventStore = EKEventStore()
    private var locRequestPending = false
    private var lanBrowser: NWBrowser?
    private var lanTimeout: DispatchWorkItem?
    /// 本地网络探针进行中（与呈现状态分离：自
    /// 动复检期间呈现保持上次结论、不闪检测中，
    /// 结论到达才换值；点按探针仍呈检测中）。
    private var lanProbing = false
    /// 本次探针是否点按发起（复检未能定论时
    /// 的结论保留判据，见 finishLan）。
    private var lanProbeUser = false

    /// 本地网络落盘键：结论缓存（进页首帧种
    /// 子）+ 已定论标记（自动复检门）。两者只
    /// 作呈现种子与复检开关，状态真值恒由活
    /// 检探针给出（见探针段注）。
    private static let lanAskedKey = "permLanAsked"
    private static let lanLastKey = "permLanLast"

    override init() {
        super.init()
        locManager.delegate = self
        // 本地网络首帧种子：已定论过时以落盘
        // 结论先行呈现（进页活检随即校正，见
        // refreshAll）；未定论过保持空缺——呈
        // 现「未检测」、由点按首探。
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: Self.lanAskedKey),
           let token = defaults.string(
            forKey: Self.lanLastKey),
           let seed = Self.lanSeed(token) {
            statuses[.localNetwork] = seed
        }
    }

    /// 落盘结论 token → 状态（种子解码；未知
    /// token 视为无种子）。
    private static func lanSeed(
        _ token: String) -> PermStatus? {
        switch token {
        case "lan_ok": return .lanOK
        case "denied": return .denied
        case "inconclusive": return .inconclusive
        default: return nil
        }
    }

    // ── 状态真读 ─────────────────────────────────

    /// 逐项重读（进页 / 回前台 / 请求回调共用）。
    /// 本地网络无状态接口、状态只由探针推进：
    /// 已定论过的（落盘标记在位）在末尾自动活
    /// 检校正；未定论过的不自动探——保持「未
    /// 检测」、由点按首探（点按才请求口径，
    /// 见探针段注）。
    func refreshAll() {
        for kind in PermKind.allCases
        where kind != .localNetwork {
            refreshOne(kind)
        }
        // 本地网络复检门：已定论才自动活检
        // （已定论态下启动浏览不触发系统弹
        // 窗，与点按才请求不冲突）。
        if UserDefaults.standard.bool(
            forKey: Self.lanAskedKey) {
            probeLocalNetwork(userInitiated: false)
        }
    }

    /// 单项真读单点（同步/异步读面同收口）：
    /// 推送为异步读面，回调同拍 apply——旧形态
    /// 此处空操作、异步读只挂 refreshAll，授权
    /// 回调 finishRequest 重读落空，页面恒显旧
    /// 态须退页重进（用户 2026-12-15 实报）。
    /// logResult 为请求收口记账（apply 单点记
    /// 行，同步/异步同账）。
    private func refreshOne(_ kind: PermKind,
                            logResult: Bool = false) {
        switch kind {
        case .notifications:
            UNUserNotificationCenter.current()
                .getNotificationSettings {
                    [weak self] s in
                    self?.apply(
                        .notifications,
                        Self.mapNotify(
                            s.authorizationStatus),
                        log: logResult)
                }
        case .location:
            apply(kind, Self.mapLocation(
                locManager.authorizationStatus), log: logResult)
        case .camera:
            let st = AVCaptureDevice.authorizationStatus(for: .video)
            apply(kind, Self.mapAV(st), log: logResult)
        case .photoRead:
            let st = PHPhotoLibrary.authorizationStatus(for: .readWrite)
            apply(kind, Self.mapPhoto(st), log: logResult)
        case .photoAdd:
            let st = PHPhotoLibrary.authorizationStatus(for: .addOnly)
            apply(kind, Self.mapPhoto(st), log: logResult)
        case .microphone:
            apply(kind, micStatus(), log: logResult)
        case .faceID:
            apply(kind, faceIDStatus(), log: logResult)
        case .localNetwork:
            break
        case .calendar:
            apply(kind, Self.mapEventKit(
                EKEventStore.authorizationStatus(
                    for: .event)), log: logResult)
        case .reminders:
            apply(kind, Self.mapEventKit(
                EKEventStore.authorizationStatus(
                    for: .reminder)), log: logResult)
        case .liveActivities:
            apply(kind, liveStatus(), log: logResult)
        case .siri: apply(kind, SiriAuth.status(), log: logResult)
        case .background, .pushEnv:
            apply(kind, .declared, log: logResult)
        }
    }

    private func micStatus() -> PermStatus {
        // 部署目标 17.0（2026-11-30 裁定）：只读
        // AVAudioApplication 当代面；原 AVAudio-
        // Session 旧代读面随 target 抬升退役
        // （PC44-2 计数 2 → 1 随批改判）。
        switch AVAudioApplication.shared
            .recordPermission {
        case .undetermined: return .notDetermined
        case .denied: return .denied
        case .granted: return .granted
        @unknown default: return .notDetermined
        }
    }

    private func faceIDStatus() -> PermStatus {
        let ctx = LAContext()
        var err: NSError?
        let ok = ctx.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics, error: &err)
        return ok ? .available : .unavailable
    }

    private func liveStatus() -> PermStatus {
        // ActivityKit 可用性门（16.1）随部署目标
        // 17.0（2026-11-30 裁定）恒真退役；canImport
        // 为 SDK 编译面判据、保留。
        #if canImport(ActivityKit)
        return ActivityAuthorizationInfo().areActivitiesEnabled
            ? .enabled : .disabled
        #endif
        return .unavailable
    }

    // ── 状态映射（框架枚举 → PermStatus） ────────

    static func mapNotify(
        _ s: UNAuthorizationStatus) -> PermStatus {
        switch s {
        case .notDetermined: return .notDetermined
        case .denied: return .denied
        case .authorized, .provisional, .ephemeral:
            return .granted
        @unknown default: return .notDetermined
        }
    }

    static func mapLocation(
        _ s: CLAuthorizationStatus) -> PermStatus {
        switch s {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .authorizedAlways, .authorizedWhenInUse:
            return .granted
        @unknown default: return .notDetermined
        }
    }

    static func mapAV(
        _ s: AVAuthorizationStatus) -> PermStatus {
        switch s {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .authorized: return .granted
        @unknown default: return .notDetermined
        }
    }

    /// .limited（用户只开放部分照片）折入 granted：
    /// 行注不宣称全库访问，状态词只表「已获授权」。
    static func mapPhoto(
        _ s: PHAuthorizationStatus) -> PermStatus {
        switch s {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .authorized: return .granted
        case .limited: return .limited
        @unknown default: return .notDetermined
        }
    }

    static func mapEventKit(
        _ s: EKAuthorizationStatus) -> PermStatus {
        switch s {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        default:
            if s == .writeOnly {
                return .writeOnly
            }
            return .granted
        }
    }

    // ── 请求分发 ─────────────────────────────────

    /// 请求钮点按的唯一入口。已授权项在 View 侧不
    /// 出钮（点按无副作用的口径由可见性保证）；本
    /// 函数只对未定/可重探状态有实际动作。
    func request(_ kind: PermKind) {
        switch kind {
        case .notifications:
            UNUserNotificationCenter.current()
                .requestAuthorization(
                    options: [.alert, .sound, .badge]
                ) { [weak self] _, _ in
                    self?.finishRequest(kind)
                }
        case .location:
            locRequestPending = true
            locManager.requestWhenInUseAuthorization()
        case .camera:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] _ in
                self?.finishRequest(kind)
            }
        case .photoRead:
            PHPhotoLibrary.requestAuthorization(
                for: .readWrite) { [weak self] _ in
                    self?.finishRequest(kind)
                }
        case .photoAdd:
            PHPhotoLibrary.requestAuthorization(
                for: .addOnly) { [weak self] _ in
                    self?.finishRequest(kind)
                }
        case .microphone:
            AVAudioApplication
                .requestRecordPermission {
                    [weak self] _ in
                    self?.finishRequest(kind)
                }
        case .faceID:
            // Face ID 无独立「请求授权」API：首次
            // 评估调用即系统同意弹窗的触发
            // 面（NSFaceIDUsageDescription 已声明）。
            // 本次评估只为触发/确认授权，不读取任
            // 何评估结果之外的信息。
            let ctx = LAContext()
            ctx.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: Lang.t(
                    "perm.faceid_reason")
            ) { [weak self] _, _ in
                self?.finishRequest(kind)
            }
        case .localNetwork:
            probeLocalNetwork(userInitiated: true)
        case .calendar:
            eventStore.requestFullAccessToEvents {
                [weak self] _, _ in
                self?.finishRequest(kind)
            }
        case .reminders:
            eventStore.requestFullAccessToReminders {
                [weak self] _, _ in
                self?.finishRequest(kind)
            }
        case .siri:
            // Siri 授权（线 J）：点按才请求，守卫/全分支 SiriAuth 单点。
            SiriAuth.request { [weak self] s in
                self?.apply(.siri, s, log: true)
            }
        case .liveActivities, .background, .pushEnv:
            break
        }
    }

    /// 请求收口：重读该项状态并记一行 Diag（权限
    /// 名 + 结果状态，不记任何敏感值）。定位走委
    /// 托回调（见 locationManagerDidChangeAuth-
    /// orization），不经此处。
    private func finishRequest(_ kind: PermKind) {
        DispatchQueue.main.async { [weak self] in
            self?.refreshOne(kind, logResult: true)
        }
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager) {
        let s = Self.mapLocation(
            manager.authorizationStatus)
        apply(.location, s, log: false)
        if locRequestPending, s != .notDetermined {
            locRequestPending = false
            DiagLog.shared.log(.info,
                "SET perm request kind=location"
                + " result=\(s.token) src=settings-perm")
        }
    }

    // ── 本地网络探针（Bonjour 浏览） ─────────────
    // iOS 无本地网络的状态查询/请求 API：浏览我方
    // 自有服务类型（声明在 plist 构造段齐备）即
    // 触发系统弹窗。读回口径：浏览器达 .ready 或
    // 收到结果 = 浏览可用；策略拒绝错误（kDNS-
    // ServiceErr_PolicyDenied）= 已拒绝；8 秒内
    // 无定论 = 未能确定。这是探针结果、不是系统
    // 状态接口（口径出处：impl_permission_center
    // §五/§八）。
    // 留存与复检（fix_permissions_page 根治）：
    // 旧形态结论只存内存、随页销毁即失，且
    // refreshAll 永不复检——请求并允许后退页
    // 重进恒落「未检测」（用户 2026-11-29 实
    // 报）。现行三件：① 结论落盘作进页首帧种
    // 子（缓存呈现、非真值）；② 定论（可用/
    // 已拒绝）立「已定论」标记，此后每次
    // refreshAll 自动活检校正（已定论态启动
    // 浏览不弹窗）；③ 未能确定不立标记——系
    // 统问答可能尚未发生，自动探即成进页自动
    // 索取、违点按才请求口径。自动复检未能定
    // 论时不推翻既有定论（保留并下次再检，见
    // finishLan），点按探针的未能确定如实呈现。

    private func probeLocalNetwork(
        userInitiated: Bool) {
        if lanProbing { return }
        lanProbing = true
        lanProbeUser = userInitiated
        if userInitiated {
            apply(.localNetwork, .probing, log: false)
        }
        DiagLog.shared.log(.trace,
            "SET perm lan probe source="
            + (userInitiated ? "tap" : "auto"))
        let browser = NWBrowser(
            for: .bonjour(type: "_moment._tcp",
                          domain: nil),
            using: NWParameters())
        lanBrowser = browser
        browser.stateUpdateHandler = { [weak self] st in
            guard let self else { return }
            switch st {
            case .ready:
                DiagLog.shared.log(.trace,
                    "SET perm lan browser state=ready")
                self.finishLan(.lanOK)
            case .waiting(let err):
                let denied = Self.isPolicyDenied(err)
                DiagLog.shared.log(.trace,
                    "SET perm lan browser"
                    + " state=waiting policy_denied="
                    + (denied ? "1" : "0"))
                if denied {
                    self.finishLan(.denied)
                }
            case .failed(let err):
                let denied = Self.isPolicyDenied(err)
                DiagLog.shared.log(.trace,
                    "SET perm lan browser"
                    + " state=failed policy_denied="
                    + (denied ? "1" : "0"))
                self.finishLan(denied ? .denied
                               : .inconclusive)
            default:
                break
            }
        }
        browser.browseResultsChangedHandler = {
            [weak self] results, _ in
            if !results.isEmpty {
                self?.finishLan(.lanOK)
            }
        }
        browser.start(queue: .main)
        let timeout = DispatchWorkItem { [weak self] in
            guard let self, self.lanProbing
            else { return }
            self.finishLan(.inconclusive)
        }
        lanTimeout = timeout
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8, execute: timeout)
    }

    private func finishLan(_ status: PermStatus) {
        guard lanProbing else { return }
        lanProbing = false
        lanTimeout?.cancel()
        lanTimeout = nil
        lanBrowser?.cancel()
        lanBrowser = nil
        // 自动复检未能定论：不推翻既有定论（保
        // 留呈现与落盘种子、下次进页再检）；点
        // 按探针不走此保留、如实落未能确定。
        if status == .inconclusive, !lanProbeUser,
           let current = statuses[.localNetwork],
           (current == .lanOK || current == .denied) {
            DiagLog.shared.log(.info,
                "SET perm lan recheck inconclusive"
                + " kept=\(current.token)" + " src=settings-perm")
            return
        }
        // 结论落盘（下次进页首帧种子）；定论同
        // 时立已定论标记（此后自动复检）。
        let defaults = UserDefaults.standard
        defaults.set(status.token,
                     forKey: Self.lanLastKey)
        if status == .lanOK || status == .denied {
            defaults.set(true,
                         forKey: Self.lanAskedKey)
        }
        apply(.localNetwork, status, log: true)
    }

    static func isPolicyDenied(_ error: NWError) -> Bool {
        // kDNSServiceErr_PolicyDenied 的错误码字面。
        if case .dns(let code) = error {
            return code == -65570
        }
        return false
    }

    // ── 状态写入（主线程收口） ───────────────────

    private func apply(_ kind: PermKind,
                       _ status: PermStatus,
                       log: Bool) {
        let write = { [weak self] in
            guard let self else { return }
            self.statuses[kind] = status
            if log {
                DiagLog.shared.log(.info,
                    "SET perm request kind=\(kind.token)"
                    + " result=\(status.token) src=settings-perm")
            }
        }
        if Thread.isMainThread {
            write()
        } else {
            DispatchQueue.main.async(execute: write)
        }
    }
}

