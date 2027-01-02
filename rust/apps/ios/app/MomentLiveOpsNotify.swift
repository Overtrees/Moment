import Foundation
import UIKit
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
        MomentNotify.installDelegate()
        UserDefaults.standard.set(on, forKey: notifyPrefKey)
        MomentNotify.refreshBackupReminder()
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

// ── 本地通知分发单点（2027-01-01 推送利用线）──
// 既有触发点主账（扩展/桥任务类，真机已收到）：
// 持续处理收尾（插件/长任务，后台才发）与快捷
// 指令 Intent 结果（运维套件/指定插件/触发器）。
// 本单点收敛两路并扩分类偏好与深链，不另造通道、
// 不重复轰炸：同事件只经一处 post，前台恒不发
// （岛面完成停留同源呈现，前台用户已在场）。
// 远程 APNs 不在此列：entitlements 仅声明
// aps-environment=development、无 token 注册代码、
// 无推送服务端，现行侧载签名开不了（05 口径），
// 恢复条件为自有开发者账号+生产环境+服务端。
enum MomentNotify {
    enum Kind: String, CaseIterable {
        case task, plugin, backup, weather
        var prefKey: String {
            "notifyCat." + rawValue
        }
        /// 缺省：任务/插件/备份随总开关开，
        /// 天气异常默认关（可选开，防噪声）。
        var defaultOn: Bool { self != .weather }
        // 键字面量单源：rawValue 拼接形态僵尸键
        // 扫描无法认领，318 误删五语键致后台
        // 任务页显原始键；字面量供深检 D10 认领。
        var titleKey: String {
            switch self {
            case .task: return "notify.cat_task"
            case .plugin: return "notify.cat_plugin"
            case .backup: return "notify.cat_backup"
            case .weather: return "notify.cat_weather"
            }
        }
        var noteKey: String {
            switch self {
            case .task:
                return "notify.cat_task_note"
            case .plugin:
                return "notify.cat_plugin_note"
            case .backup:
                return "notify.cat_backup_note"
            case .weather:
                return "notify.cat_weather_note"
            }
        }
    }

    static func enabled(_ kind: Kind) -> Bool {
        let d = UserDefaults.standard
        if d.object(forKey: kind.prefKey) == nil {
            return kind.defaultOn
        }
        return d.bool(forKey: kind.prefKey)
    }

    static func setEnabled(_ kind: Kind, _ on: Bool) {
        UserDefaults.standard.set(
            on, forKey: kind.prefKey)
        if kind == .backup {
            refreshBackupReminder()
        }
        DiagLog.shared.log(.info,
            "NOTIFY pref kind=\(kind.rawValue) "
            + "on=\(on ? 1 : 0) src=notify")
    }

    /// 分发判据纯函数（断言锁行为）：总开关/
    /// 分类/前台三门，顺序即分责顺序。
    static func gate(
        master: Bool, category: Bool,
        foreground: Bool) -> String {
        if !master { return "master" }
        if !category { return "category" }
        if foreground { return "foreground" }
        return "posted"
    }

    /// 统一投递：标题认来源前缀单源，正文只报
    /// 成败/摘要（锁屏可见面不带笔记内容），
    /// userInfo 带深链供点按路由。
    static func post(
        kind: Kind,
        source: MomentLiveOps.NotifySource,
        title: String, body: String,
        deepLink: String = "moment://background-tasks"
    ) {
        installDelegate()
        let g = gate(
            master: MomentLiveOps.notifyEnabled,
            category: enabled(kind),
            foreground: UIApplication.shared
                .applicationState == .active)
        DiagLog.shared.log(.info,
            "NOTIFY post kind=\(kind.rawValue) "
            + "gate=\(g) src=notify")
        guard g == "posted" else { return }
        #if canImport(UserNotifications)
        let content = UNMutableNotificationContent()
        content.title = MomentLiveOps.sourcedTitle(
            source, title)
        content.body = body
        content.sound = .default
        content.userInfo = ["deeplink": deepLink]
        let req = UNNotificationRequest(
            identifier: "moment.notify."
                + kind.rawValue + "."
                + UUID().uuidString,
            content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
        #endif
    }

    // ── 备份提醒（可关）──────────────────────
    // 认既有新鲜度口径：从未备份或超 7 天且其
    // 后有编辑才排程；排程为 7 天后单次触发，
    // 导出成功/开关变更时重排或取消，不周期轰炸。
    static let backupReminderId =
        "moment.notify.backup.reminder"

    static func refreshBackupReminder() {
        #if canImport(UserNotifications)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(
            withIdentifiers: [backupReminderId])
        guard MomentLiveOps.notifyEnabled,
              enabled(.backup) else { return }
        let d = UserDefaults.standard
        let last = d.double(forKey: "lastExportTs")
        let edit = d.double(forKey: "lastEditTs")
        let stale = last <= 0
            || (Date().timeIntervalSince1970 - last
                > 7 * 86400 && edit > last)
        guard stale else { return }
        let content = UNMutableNotificationContent()
        content.title = MomentLiveOps.sourcedTitle(
            .app, Lang.t("notify.backup_title"))
        content.body = Lang.t("notify.backup_body")
        content.sound = .default
        content.userInfo = [
            "deeplink": "moment://backup"]
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 7 * 86400, repeats: false)
        center.add(UNNotificationRequest(
            identifier: backupReminderId,
            content: content, trigger: trigger))
        DiagLog.shared.log(.info,
            "NOTIFY backup scheduled src=notify")
        #endif
    }

    // ── 天气异常（默认关）────────────────────
    // 异常状况键集单源；同日同状况只发一次
    // （去重账认日期+condKey），前台不发认
    // post 三门。
    static let weatherAlertKeys: Set<String> = [
        "weather.cond.heavy_rain",
        "weather.cond.thunder_shower",
        "weather.cond.heavy_snow",
        "weather.cond.dust",
        "weather.cond.wind",
    ]

    static func weatherAlert(condKey: String?) {
        guard let condKey,
              weatherAlertKeys.contains(condKey)
        else { return }
        let day = DateFormatter()
        day.dateFormat = "yyyy-MM-dd"
        let stamp = day.string(from: Date())
            + "|" + condKey
        let d = UserDefaults.standard
        guard d.string(
            forKey: "notifyWeatherStamp") != stamp
        else { return }
        d.set(stamp, forKey: "notifyWeatherStamp")
        post(kind: .weather, source: .app,
             title: Lang.t("notify.weather_title"),
             body: Lang.t(condKey),
             deepLink: "moment://home")
    }

    // ── 点按深链路由 ─────────────────────────
    // delegate 单点：点按认 userInfo 深链入
    // SystemNoteBridge 既有漏斗（冷启 pending
    // 留存）；前台呈现恒抑制（post 前台门同源，
    // 排程类在前台到点也不弹横幅）。
    private static var delegateInstalled = false

    static func installDelegate() {
        guard !delegateInstalled else { return }
        delegateInstalled = true
        #if canImport(UserNotifications)
        UNUserNotificationCenter.current().delegate =
            MomentNotifyDelegate.shared
        #endif
    }

    static func route(deepLink: String) {
        guard let url = URL(string: deepLink),
              url.scheme == "moment" else {
            DiagLog.shared.log(.warn,
                "NOTIFY deeplink unknown "
                + "url=\(deepLink) src=notify")
            return
        }
        DiagLog.shared.log(.info,
            "NOTIFY deeplink host=\(url.host ?? "") "
            + "src=notify")
        switch url.host {
        case "background-tasks":
            SystemNoteBridge.shared.enqueue(
                .backgroundTasks)
        case "backup":
            SystemNoteBridge.shared.enqueue(
                .backupSettings)
        case "note":
            let id = url.lastPathComponent
            if !id.isEmpty, id != "/" {
                SystemNoteBridge.shared.enqueue(
                    .open(id: id))
            }
        default:
            break // home 等拉前台即达，不入队列
        }
    }
}

#if canImport(UserNotifications)
final class MomentNotifyDelegate: NSObject,
    UNUserNotificationCenterDelegate {
    static let shared = MomentNotifyDelegate()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions)
            -> Void) {
        completionHandler([])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler:
            @escaping () -> Void) {
        let link = response.notification.request
            .content.userInfo["deeplink"] as? String
            ?? "moment://background-tasks"
        MomentNotify.route(deepLink: link)
        completionHandler()
    }
}
#endif
