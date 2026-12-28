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

/// 权限项声明表（分期二骨架化单源）：每行
/// {kind,id,titleKey,noteKey,icon,分组,状态探针,
/// 请求动作} 加呈现派生字段（tone/gate/noteRule/
/// unused/consequenceKey）。视图渲染/分组/计数、
/// 状态真读与请求分发全认本表；新增权限项只加
/// 表行 + 探针/请求枚举 case（switch 穷举逼补
/// 实现），不改渲染。现行 12 项 + 已声明 2 项的
/// 行为/文案/顺序与骨架化前逐字不变（Face ID
/// 注为笔记锁定用途、恒显）。Web 同表同序见
/// rust/apps/web/src/permissions.rs（平台无对应
/// 物行在表内标注、不渲染不假行）。
/// 分组口径：表行 group 为基准组——授权组行基准
/// .request、已授权时 resolvedGroup 升 .inUse
/// （正在被使用），已声明行恒 .declared。
enum PermGroup {
    case inUse, request, declared
}

/// 状态探针（PermCenter.refreshOne 认此分发；
/// 本地网络无状态接口、探针即请求面，不进
/// refreshAll 自动真读，口径见探针段注）。
enum PermProbe {
    case notifications, location, camera, photoRead
    case photoAdd, microphone, faceID, localNetwork
    case calendar, reminders, liveActivities, siri
    case declared
    var autoRefresh: Bool { self != .localNetwork }
}

/// 请求动作（PermCenter.request 认此分发；
/// 实况无弹窗走系统设置深链、全 App 仅此一类；
/// 已声明两项无请求面）。
enum PermRequest {
    case notifications, location, camera, photoRead
    case photoAdd, microphone, faceID, localNetwork
    case calendar, reminders, siri
    case openSettings, none
}

/// 请求钮状态门：未定才出（已授权/已拒绝不出
/// 钮——系统不会再弹）；Face ID 以「不可用」为
/// 出钮条件（评估即触发面）；本地网络探针进行
/// 中不出（其行另由 unused 抑制，见表行）。
enum PermRequestGate {
    case notDetermined, unavailable, notProbing
    func allows(_ status: PermStatus) -> Bool {
        switch self {
        case .notDetermined:
            return status == .notDetermined
        case .unavailable:
            return status == .unavailable
        case .notProbing:
            return status != .probing
        }
    }
}

/// 行注显示规则：功能说明注恒显；「暂无功能使
/// 用」注未请求态不显、请求后才显（用户
/// 2026-11-28 装机反馈改判，文案逐字不动）；
/// 本地网络探针启动后才显。
enum PermNoteRule {
    case always, afterRequest, afterProbe
}

/// 行图标分类色（272 批）：创作面 create、系统
/// 运维 data、安全/网络 diag、Siri connector、
/// 通知 danger、定位 locationDiag；色值映射在
/// PermissionsView.iconColor 单点认令牌。
enum PermIconTone {
    case create, diag, connector, danger
    case locationDiag, data
}

struct PermItem {
    let kind: PermKind
    let id: String
    let titleKey: String
    let noteKey: String
    let icon: String
    let tone: PermIconTone
    let group: PermGroup
    let probe: PermProbe
    let request: PermRequest
    let gate: PermRequestGate
    let noteRule: PermNoteRule
    /// 暂无功能使用：不出请求钮（Face ID 已由笔
    /// 记锁定使用，不在此列）。
    let unused: Bool
    /// 已拒绝/受限制/已关闭时的行注键（逐项后果
    /// 说明，余项认通用句）。
    let consequenceKey: String

    var hasRequestSurface: Bool {
        request != .none && request != .openSettings
    }
    func resolvedGroup(_ status: PermStatus)
        -> PermGroup {
        if group == .declared { return .declared }
        return status.isInUse ? .inUse : .request
    }

    func showsRequest(_ status: PermStatus) -> Bool {
        hasRequestSurface && !unused
            && gate.allows(status)
    }

    func showsNote(_ status: PermStatus) -> Bool {
        switch noteRule {
        case .always:
            return true
        case .afterProbe:
            return status != .unknown
        case .afterRequest:
            switch status {
            case .granted, .denied, .restricted,
                 .writeOnly, .limited:
                return true
            default:
                return false
            }
        }
    }

    /// 声明表全集（顺序即呈现顺序：授权组 12 项
    /// 在前、已声明 2 项在后，与骨架化前
    /// grantKinds + declaredKinds 逐项同序）。
    /// 图标优先取全 App 已在用的符号（相册两
    /// 项、清单、定位均有现行使用点），余为部
    /// 署目标内长期可用的系统符号。
    static let table: [PermItem] = [
        PermItem(kind: .notifications, id: "notifications",
            titleKey: "perm.item_notifications",
            noteKey: "perm.note_notifications",
            icon: Icons.bellBadge, tone: .danger,
            group: .request, probe: .notifications,
            request: .notifications, gate: .notDetermined,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_notifications"),
        PermItem(kind: .location, id: "location",
            titleKey: "perm.item_location",
            noteKey: "perm.note_location",
            icon: Icons.location, tone: .locationDiag,
            group: .request, probe: .location,
            request: .location, gate: .notDetermined,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_location"),
        PermItem(kind: .camera, id: "camera",
            titleKey: "perm.item_camera",
            noteKey: "perm.note_camera",
            icon: Icons.camera, tone: .create,
            group: .request, probe: .camera,
            request: .camera, gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .photoRead, id: "photo_read",
            titleKey: "perm.item_photo_read",
            noteKey: "perm.note_photo_read",
            icon: Icons.photoOnRectangleAngled,
            tone: .create, group: .request,
            probe: .photoRead, request: .photoRead,
            gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .photoAdd, id: "photo_add",
            titleKey: "perm.item_photo_add",
            noteKey: "perm.note_photo_add",
            icon: Icons.photoBadgePlus, tone: .create,
            group: .request, probe: .photoAdd,
            request: .photoAdd, gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .microphone, id: "microphone",
            titleKey: "perm.item_microphone",
            noteKey: "perm.note_microphone",
            icon: Icons.mic, tone: .create,
            group: .request, probe: .microphone,
            request: .microphone, gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .faceID, id: "faceid",
            titleKey: "perm.item_faceid",
            noteKey: "perm.note_faceid",
            icon: Icons.faceid, tone: .diag,
            group: .request, probe: .faceID,
            request: .faceID, gate: .unavailable,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .localNetwork, id: "local_network",
            titleKey: "perm.item_local_network",
            noteKey: "perm.note_local_network",
            icon: Icons.network, tone: .diag,
            group: .request, probe: .localNetwork,
            request: .localNetwork, gate: .notProbing,
            noteRule: .afterProbe, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .calendar, id: "calendar",
            titleKey: "perm.item_calendar",
            noteKey: "perm.note_calendar",
            icon: Icons.calendar, tone: .data,
            group: .request, probe: .calendar,
            request: .calendar, gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .reminders, id: "reminders",
            titleKey: "perm.item_reminders",
            noteKey: "perm.note_reminders",
            icon: Icons.checklist, tone: .data,
            group: .request, probe: .reminders,
            request: .reminders, gate: .notDetermined,
            noteRule: .afterRequest, unused: true,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .liveActivities,
            id: "live_activities",
            titleKey: "perm.item_live_activities",
            noteKey: "perm.note_live_activities",
            icon: Icons.timer, tone: .data,
            group: .request, probe: .liveActivities,
            request: .openSettings, gate: .notDetermined,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_live"),
        PermItem(kind: .siri, id: "siri",
            titleKey: "perm.item_siri",
            noteKey: "perm.note_siri",
            icon: Icons.waveform, tone: .connector,
            group: .request, probe: .siri,
            request: .siri, gate: .notDetermined,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .background, id: "background",
            titleKey: "perm.item_background",
            noteKey: "perm.note_background",
            icon: Icons.arrowTriangle2Circlepath,
            tone: .data, group: .declared,
            probe: .declared, request: .none,
            gate: .notDetermined, noteRule: .always,
            unused: false,
            consequenceKey: "perm.consequence_generic"),
        PermItem(kind: .pushEnv, id: "push_env",
            titleKey: "perm.item_push_env",
            noteKey: "perm.note_push_env",
            icon: Icons.paperplane, tone: .data,
            group: .declared, probe: .declared,
            request: .none, gate: .notDetermined,
            noteRule: .always, unused: false,
            consequenceKey: "perm.consequence_generic"),
    ]

    static func item(for kind: PermKind) -> PermItem {
        // 表为全集单源：每 kind 恰一行（断言锁
        // 覆盖与唯一，缺行即编程错误）。
        table.first { $0.kind == kind }!
    }

    /// 授权组全集（计数口径：已声明组无授权面、
    /// 不入计数）。
    static var grantItems: [PermItem] {
        table.filter { $0.group != .declared }
    }
    static var declaredItems: [PermItem] {
        table.filter { $0.group == .declared }
    }

    /// 按当前状态解析分组取行（正在被使用/权限
    /// 请求/已声明，表序不变）。
    static func items(
        in group: PermGroup,
        statuses: [PermKind: PermStatus]
    ) -> [PermItem] {
        table.filter {
            $0.resolvedGroup(
                statuses[$0.kind] ?? .unknown) == group
        }
    }

    /// 摘要计数单点（权限页摘要卡与设置行共用）：
    /// 已开启/总数/已拒绝认授权组全集与用户面
    /// 四词收敛口径。
    static func summaryCounts(
        statuses: [PermKind: PermStatus]
    ) -> (ok: Int, total: Int, denied: Int) {
        let grant = grantItems.map {
            statuses[$0.kind] ?? .unknown
        }
        return (
            ok: grant.filter {
                $0.userWordKey == "perm.status_on"
            }.count,
            total: grantItems.count,
            denied: grant.filter {
                $0.userWordKey
                    == "perm.status_off_word"
            }.count)
    }
}

/// 权限项身份（状态字典键与 Diag token 的载
/// 体；呈现/分组/探针/请求全认 PermItem 表行，
/// 本枚举不另存映射）。
enum PermKind: String, CaseIterable {
    case notifications, location, camera, photoRead,
         photoAdd, microphone, faceID, localNetwork,
         calendar, reminders, liveActivities, siri
    case background, pushEnv

    var item: PermItem { PermItem.item(for: self) }
    /// Diag 打点 token（不本地化，与 SET 域口径同）。
    var token: String { item.id }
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
    /// 正在被使用判定单点：已授权类状态（含部
    /// 分授权/仅写入/本地网络可用）入摘要卡，
    /// 余留权限请求组（分组解析认 PermItem）。
    var isInUse: Bool {
        switch self {
        case .granted, .enabled, .available,
             .lanOK, .writeOnly, .limited:
            return true
        default:
            return false
        }
    }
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
        for item in PermItem.table
        where item.probe.autoRefresh {
            refreshOne(item.kind)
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
        // 分发认表行探针（新增项加表行 + 探针
        // case，本 switch 穷举逼补真读实现）。
        switch kind.item.probe {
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
        case .declared:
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
        // 分发认表行请求动作（深链/无请求面行
        // 在 View 侧处置，本处无动作）。
        switch kind.item.request {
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
        case .openSettings, .none:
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

