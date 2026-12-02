// MomentBridgeSettingsTools.swift：MCP 桥设置读/写工具（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation

// ── 设置读/写工具（M2）──
// 天气 key 只报状态与来源、绝不回值（方案
// §5.7）；语言走 LangStore 同一入口；开关只许
// 注册表白名单（首批 diagAutodel，桥自身开关与
// 哨兵/备份键永不入表）。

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

    /// 开关注册表（白名单）：首批仅 diagAutodel。
    static let toggleRegistry: Set<String> = [
        "diagAutodel",
    ]

    static func setToggle(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let key = args["key"] as? String,
              let value = args["value"] as? Bool else {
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
                + "(registry: diagAutodel)"))
        }
        UserDefaults.standard.set(
            value, forKey: "diagAutodel")
        if value {
            DiagLog.shared.loadIfNeeded()
            DiagLog.shared.applyAutodelete()
        }
        return .success([
            "key": key,
            "value": UserDefaults.standard.bool(
                forKey: "diagAutodel"),
        ])
    }

    /// 只清用户自填覆盖（UserDefaults），不提供
    /// 经桥写入天气 key 的工具（凭据不经 MCP）。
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
        UserDefaults.standard.removeObject(
            forKey: "weatherKey_" + provider)
        let src = WeatherService.keySource(provider)
        return .success([
            "provider": provider,
            "state": src.rawValue == "none"
                ? "empty" : "set",
            "source": src.rawValue,
        ])
    }
}
