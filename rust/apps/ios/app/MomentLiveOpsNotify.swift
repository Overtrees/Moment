import Foundation
#if canImport(UserNotifications)
import UserNotifications
#endif

// 通知授权与实况开关偏好（自 MomentLiveOps
// 拆出守单文件 1000 行上限；同类 extension，
// 判据与写者单点不变）。
extension MomentLiveOps {
    // ── 通知授权（矩阵 §3.4）────────────────────────

    /// 桥设置页开关：开启时才请求通知授权（禁止启动
    /// 时索取）；关闭只记偏好（系统级授权由用户在
    /// 系统设置收回，本开关不再弹）。
    /// 推送来源分面（扩展融合批）：扩展类与
    /// 应用笔记类标题前缀标来源，单源拼装，
    /// 消费面不自写前缀。现行推送均为扩展类
    /// （长操作/自动化），应用类供笔记提醒面
    /// 同口径接入，不另造通道。
    enum NotifySource {
        case ext, app
        var titleKey: String {
            switch self {
            case .ext: return "notify.source_ext"
            case .app: return "notify.source_app"
            }
        }
    }

    static func sourcedTitle(
        _ source: NotifySource,
        _ title: String) -> String {
        Lang.t(source.titleKey) + " · " + title
    }

    static let notifyPrefKey = "bridgeNotifyEnabled"
    static let livePrefKey =
        "bridgeLiveActivityEnabled"

    /// 拆键迁移（高级页批）：旧单键值同时赋
    /// 两新键，存量偏好不丢；新键已写不覆盖。
    static func migrateNotifyPrefs() {
        let d = UserDefaults.standard
        if d.object(forKey: livePrefKey) == nil,
           d.object(forKey: notifyPrefKey) != nil {
            d.set(d.bool(forKey: notifyPrefKey),
                  forKey: livePrefKey)
        }
    }

    /// 开关写者单点：开启走系统授权请求，请求
    /// 回调落定后才重读授权态回交消费方（与权限
    /// 页 finishRequest 同机制）；关闭只记偏好后
    /// 即重读。消费方不得在调用后抢先读授权态——
    /// 系统弹窗未答时读到的是旧态，页面状态文本
    /// 不即时（2026-12-27 真机报）。
    static func setNotifyEnabled(
        _ on: Bool,
        completion: @escaping (String) -> Void) {
        migrateNotifyPrefs()
        UserDefaults.standard.set(on, forKey: notifyPrefKey)
        if on {
            #if canImport(UserNotifications)
            UNUserNotificationCenter.current()
                .requestAuthorization(
                    options: [.alert, .sound, .badge]
                ) { _, _ in
                    notificationAuthStatus(completion)
                }
            return
            #endif
        }
        notificationAuthStatus(completion)
    }

    static var notifyEnabled: Bool {
        migrateNotifyPrefs()
        return UserDefaults.standard.bool(
            forKey: notifyPrefKey)
    }

    static func setLiveActivityEnabled(_ on: Bool) {
        migrateNotifyPrefs()
        UserDefaults.standard.set(on, forKey: livePrefKey)
        // 开关同拍门控 BG 系统面：关收口在位会话、
        // 开恢复登记资格（判据在持续处理单点，
        // 本点只转发不另设第二判据）。
        if !on {
            MomentLiveOps.shared
                .liveSwitchTurnedOff()
        }
        MomentContinuedProcessing.shared
            .liveSwitchChanged(on: on)
    }

    static var liveActivityEnabled: Bool {
        migrateNotifyPrefs()
        // 拆键前实况恒随系统开关（默认开），
        // 无存量偏好时保持默认开不回退。
        if UserDefaults.standard.object(
            forKey: livePrefKey) == nil {
            return true
        }
        return UserDefaults.standard.bool(
            forKey: livePrefKey)
    }

    /// 系统通知授权态：granted/denied/
    /// notDetermined/provisional，未知回
    /// notDetermined 不假报已授权。
    static func notificationAuthStatus(
        _ completion: @escaping (String) -> Void) {
        #if canImport(UserNotifications)
        UNUserNotificationCenter.current()
            .getNotificationSettings { settings in
                let word: String
                switch settings.authorizationStatus {
                case .authorized: word = "granted"
                case .denied: word = "denied"
                case .provisional: word = "granted"
                case .ephemeral: word = "granted"
                default: word = "notDetermined"
                }
                DispatchQueue.main.async {
                    completion(word)
                }
            }
        #else
        completion("notDetermined")
        #endif
    }
}
