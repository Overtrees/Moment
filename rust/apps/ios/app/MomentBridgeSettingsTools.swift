// MomentBridgeSettingsTools.swift：MCP 桥设置读/写工具（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation

// ── 设置读/写工具（M2）──
// 天气 key 只报状态与来源、绝不回值（方案
// §5.7）；语言走 LangStore 同一入口；开关只许
// 注册表白名单（diagAutodel 首批，2026-12-28
// 缺口补齐扩 recycleAutopurge/diagTrace 两
// 键；桥自身开关与哨兵/备份键永不入表，外观/
// 字号纯呈现远程无消费方不入表登记 §8.1）。

enum BridgeSettingsTools {

    static func settingsGet(
        coordinator: BridgeCoordinator) -> [String: Any] {
        let lang = LangStore.shared
        var weather: [String: Any] = [:]
        for name in ["qweather", "caiyun"] {
            let src = WeatherService.keySource(name)
            weather[name] = [
                "state": src.rawValue == "none"
                    ? "empty" : "set",
                "source": src.rawValue,
            ]
        }
        return [
            "language": [
                "preference": lang.followSystem
                    ? "system" : lang.code,
                "resolved": lang.code,
            ],
            "toggles": [
                "diagAutodel": UserDefaults.standard
                    .bool(forKey: "diagAutodel"),
                // 回收自动清理默认开（键缺失=开，
                // 与 Library.recycleAutopurge
                // Enabled/回收页同口径）。
                "recycleAutopurge":
                    UserDefaults.standard.object(
                        forKey: "recycleAutopurge")
                        == nil
                    || UserDefaults.standard.bool(
                        forKey: "recycleAutopurge"),
                "diagTrace":
                    DiagLog.shared.traceEnabled,
            ],
            "weather": weather,
            "bridge": BridgeReadTools.bridgeStatus(
                coordinator: coordinator),
        ]
    }

    static func setLanguage(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let code = args["code"] as? String,
              !code.isEmpty else {
            return .failure(.invalidParams(
                "code required"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        if code == "system" {
            LangStore.shared.applyFollowSystem()
        } else if LangStore.codes.contains(code) {
            LangStore.shared.apply(code)
        } else {
            return .failure(.invalidParams(
                "unknown language code: \(code)"))
        }
        let lang = LangStore.shared
        return .success([
            "preference": lang.followSystem
                ? "system" : lang.code,
            "resolved": lang.code,
        ])
    }

    /// 开关注册表（白名单）：diagAutodel +
    /// recycleAutopurge（回收到期自动清理，
    /// 默认开）+ diagTrace（Diag trace 档，
    /// 默认关）+ moment.scrollArmMeasure
    /// （滚动三臂量帧触发，默认关，294 入
    /// 册供桥置键真机量帧）+
    /// moment.scrollRestoreOff（恢复整关
    /// 判别臂，默认关）+
    /// moment.systemUndoGestureProto（波0
    /// 三指系统投递，默认关）+
    /// moment.statusBarDataFirst（E 线状态栏
    /// 数据判定优先，默认关）。各键认现行真源
    /// 写点（301 回退：A/C/D/G 整替面与
    /// 组字零写原型 toggle 退役，隔离分支
    /// 保全）。
    static let toggleRegistry: Set<String> = [
        "diagAutodel",
        "recycleAutopurge",
        "diagTrace",
        "moment.scrollArmMeasure",
        "moment.scrollRestoreOff",
        "moment.scrollLazyOff",
        "moment.scrollMeasure2x2",
        "moment.systemUndoGestureProto",
        "moment.statusBarDataFirst",
        "moment.kbClearCacheOff",
        "moment.diagGlassOff",
        "moment.diagSbOff",
        "moment.diag120Hz",
    ]

    static func setToggle(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let key = args["key"] as? String
        else {
            return .failure(.invalidParams(
                "key and value(bool) required"))
        }
        guard let value = args["value"] as? Bool
        else {
            return .failure(.invalidParams(
                "key and value(bool) required"))
        }
        guard let idem = args["idempotencyKey"]
                as? String, !idem.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        guard toggleRegistry.contains(key) else {
            return .failure(.invalidParams(
                "toggle not in bridge registry: \(key) "
                + "(registry: diagAutodel, "
                + "recycleAutopurge, diagTrace, "
                + "moment.scrollArmMeasure, "
                + "moment.scrollRestoreOff, "
                + "moment.scrollLazyOff, "
                + "moment.scrollMeasure2x2, "
                + "moment.systemUndoGestureProto, "
                + "moment.statusBarDataFirst, "
                + "moment.kbClearCacheOff, "
                + "moment.diagGlassOff, "
                + "moment.diagSbOff, "
                + "moment.diag120Hz)"))
        }
        switch key {
        case "diagAutodel":
            UserDefaults.standard.set(
                value, forKey: "diagAutodel")
            if value {
                DiagLog.shared.loadIfNeeded()
                DiagLog.shared.applyAutodelete()
            }
        case "recycleAutopurge":
            // 键名认待删核心 autopurgeDefaults
            // Key 单点（recycleAutopurge），
            // 执行面下次启动/清理点现读。
            UserDefaults.standard.set(
                value, forKey: "recycleAutopurge")
            DiagLog.shared.log(.info,
                "RECYCLE autopurge toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.scrollArmMeasure":
            // 量帧触发键认 ScrollArmGate
            // measureKey 单源（Bool），开篇
            // maybeStart 现读、跑完自清。
            UserDefaults.standard.set(
                value,
                forKey: ScrollArmGate.measureKey)
            DiagLog.shared.log(.info,
                "SCROLLARM measure toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.scrollRestoreOff":
            // 恢复整关判别臂认 ScrollRestore
            // Gate.offKey 单源（Bool），
            // capture/restore 入口现读。
            UserDefaults.standard.set(
                value,
                forKey: ScrollRestoreGate.offKey)
            DiagLog.shared.log(.info,
                "SCROLLARM restoreOff toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.scrollLazyOff":
            // 窗口化整关判别臂认 ScrollLazy
            // Gate.offKey 单源（Bool），
            // @AppStorage 观察切容器。
            ScrollLazyGate.set(value)
            DiagLog.shared.log(.info,
                "SCROLLARM lazyOff toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.scrollMeasure2x2":
            // 阶段一 2×2 判别模式键（Bool），
            // 与 scrollArmMeasure 同置开启，
            // 驱动跑满 24 会话自清。
            UserDefaults.standard.set(
                value,
                forKey: ScrollArmGate.mode2x2Key)
            if value {
                UserDefaults.standard.set(
                    0,
                    forKey: ScrollArmGate
                        .condIndexKey)
            }
            DiagLog.shared.log(.info,
                "SCROLLARM mode2x2 toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.systemUndoGestureProto":
            SystemUndoGestureGate.set(value)
        case "moment.statusBarDataFirst":
            // E 线状态栏数据判定优先认
            // StatusBarDataFirstGate.key 单源，
            // 引擎评估现读、置键后触发重估。
            UserDefaults.standard.set(
                value,
                forKey: StatusBarDataFirstGate.key)
            StatusBarEngine.shared.inputChanged()
            DiagLog.shared.log(.info,
                "STATUSBAR datafirst toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.kbClearCacheOff":
            // kbClear 面缓存判别臂认
            // KbBackdropChain.cacheOffKey
            // 单源，clear 逐拍现读。
            UserDefaults.standard.set(
                value,
                forKey: KbBackdropChain.cacheOffKey)
            DiagLog.shared.log(.info,
                "SCROLLARM kbCacheOff toggle "
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        case "moment.diagGlassOff",
             "moment.diagSbOff",
             "moment.diag120Hz":
            // 残差分责诊断臂（309）认
            // ScrollDiagArms 键单源，玻璃面/
            // 状态栏评估现读；置键后须退篇
            // 重进使玻璃面重建才生效。
            UserDefaults.standard.set(
                value, forKey: key)
            DiagLog.shared.log(.info,
                "SCROLLARM diagArm toggle "
                + key + "="
                + "\(value ? "on" : "off") "
                + "src=bridge-settings")
        default: // diagTrace
            // 认 DiagLog.setTraceEnabled 单点
            // （内存缓存+偏好+决策行同收口）。
            DiagLog.shared.setTraceEnabled(value)
        }
        let current: Bool
        switch key {
        case "diagTrace":
            current = DiagLog.shared.traceEnabled
        default:
            current = UserDefaults.standard
                .bool(forKey: key)
        }
        return .success([
            "key": key,
            "value": current as Any,
        ])
    }

    /// 只清天气插件 secret 自填覆盖（连旧键
    /// 残留），不提供经桥写入天气 key 的
    /// 工具（凭据不经 MCP）。
    static func clearWeatherKey(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let provider = args["provider"]
                as? String,
              ["qweather", "caiyun"].contains(provider)
        else {
            return .failure(.invalidParams(
                "provider must be qweather or caiyun"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        WeatherService.shared.clearCustomKey(provider)
        let src = WeatherService.keySource(provider)
        return .success([
            "provider": provider,
            "state": src.rawValue == "none"
                ? "empty" : "set",
            "source": src.rawValue,
        ])
    }
}
