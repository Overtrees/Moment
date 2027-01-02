import Foundation
import SwiftUI
import CoreLocation
import Combine

// SZ216 拆分：WeatherService 密钥/插件配置/
// 缓存/失效（纯搬移零行为变更）。
extension WeatherService {
    enum KeySource: String {
        case custom
        case builtin
        case none
    }

    /// 构建注入的 bundle key 只解析一次（进程级
    /// 缓存）：key()/keySource() 每轮设置页求值都
    /// 会调用，不再重复读盘解析 JSON。
    private static let bundleKeys: [String: String] = {
        guard let url = Bundle.main.url(
            forResource: "weather-keys", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let obj = (try? JSONSerialization.jsonObject(
                with: data)) as? [String: String] else {
            return [:]
        }
        return obj
    }()

    /// 插件 secret key（qweather→qweatherKey、
    /// caiyun→caiyunKey）：读前跑旧 key 一次
    /// 性迁移；迁移写失败时旧键仍在、回读旧
    /// 值兜底不丢 key（成功后旧键已删）。
    static func pluginKey(_ name: String) -> String {
        let field = name == "qweather"
            ? "qweatherKey" : "caiyunKey"
        if let value = BridgePluginConfigStore
            .hostSecret(
                pluginId: BridgePluginConfigStore
                    .weatherPluginId,
                key: field), !value.isEmpty {
            return value
        }
        return UserDefaults.standard
            .string(forKey: "weatherKey_" + name) ?? ""
    }

    static func keySource(_ name: String) -> KeySource {
        if !pluginKey(name).isEmpty { return .custom }
        if !(bundleKeys[name] ?? "").isEmpty {
            return .builtin
        }
        return .none
    }

    /// 内置 key 在位（自填被拒时状态行
    /// 「已用内置源」认此，不静默冒充）。
    static func hasBuiltinKey(_ name: String) -> Bool {
        !(bundleKeys[name] ?? "").isEmpty
    }
    /// 自填 key 正在生效（预览状态行显
    /// 「你的密钥」）：自填在位且未被拒。
    func usesCustomKey(_ name: String) -> Bool {
        Self.keySource(name) == .custom
            && !customKeyRejected.contains(name)
    }
    /// 预览卡重试单点：清官方重试节流后
    /// 走既有刷新链（缓存/世代守卫不变）。
    func retryNow() {
        lastOfficialRetry = 0
        refreshIfNeeded()
    }

    static func key(_ name: String) -> String {
        switch keySource(name) {
        case .custom:
            return pluginKey(name)
        case .builtin:
            return bundleKeys[name] ?? ""
        case .none:
            return ""
        }
    }

    /// 清插件 secret key 单点（桥
    /// clearWeatherKey 消费）：连旧键残留
    /// 一并清后失效重拉（回落内置/无 key）。
    func clearCustomKey(_ name: String) {
        BridgePluginConfigStore.clearHostSecret(
            pluginId: BridgePluginConfigStore
                .weatherPluginId,
            key: name == "qweather"
                ? "qweatherKey" : "caiyunKey",
            legacyKey: "weatherKey_" + name)
        invalidateAfterKeyChange()
    }

    /// 天气插件配置认领（首页卡）：已装且
    /// lat/lon 有效（number 或存量 text 数值，
    /// 坐标范围内）时回坐标+单位；units
    /// 摄氏/华氏（缺省摄氏，非法整组不认）；
    /// 余回 nil 走内置定位链兜底。值认配置
    /// 存储真源 fieldStates（存值 ?? default）。
    struct PluginConfig {
        let lat: Double
        let lon: Double
        let fahrenheit: Bool
        var signature: String {
            "plugin:\(lat),\(lon),"
                + (fahrenheit ? "f" : "c")
        }
    }
    static func pluginConfig() -> PluginConfig? {
        guard let item = BridgePluginStore.shared
            .installed.first(where: {
                $0.id == BridgePluginConfigStore
                    .weatherPluginId })
        else { return nil }
        let states = BridgePluginConfigStore
            .fieldStates(item.package.manifest)
        func number(_ key: String) -> Double? {
            guard let state = states.first(
                where: { $0.field.key == key })
            else { return nil }
            switch state.value {
            case .number(let v): return v
            case .string(let v):
                return Double(v.trimmingCharacters(
                    in: .whitespaces))
            default: return nil
            }
        }
        guard let lat = number("lat"),
              let lon = number("lon"),
              (-90...90).contains(lat),
              (-180...180).contains(lon)
        else { return nil }
        var fahrenheit = false
        if let state = states.first(
            where: { $0.field.key == "units" }),
           case .string(let units)? = state.value {
            switch units {
            case "摄氏", "celsius", "C", "°C":
                fahrenheit = false
            case "华氏", "fahrenheit", "F", "°F":
                fahrenheit = true
            default:
                return nil
            }
        }
        return PluginConfig(lat: lat, lon: lon,
                            fahrenheit: fahrenheit)
    }
    /// 缓存配置签名：插件配置在位认其坐标/
    /// 单位，余 builtin；配置变更后旧缓存
    /// 签名不符即弃（不串旧坐标/单位数据）。
    private static var cacheSignature: String {
        pluginConfig()?.signature ?? "builtin"
    }

    /// 缓存 v2（G-5）：载荷记取数语言 lang 与状
    /// 况键 condKey；v 缺失（旧版中文文本缓存）
    /// 或 lang 与当前语言不符（语言切换）即弃，
    /// 不串文。键名 weatherCacheV1 沿用（诊断页
    /// 清缓存钮同键）。
    func readCache() -> (Now, Double, String)? {
        guard let raw = UserDefaults.standard
            .string(forKey: "weatherCacheV1"),
              let data = raw.data(using: .utf8),
              let obj = (try? JSONSerialization.jsonObject(
                with: data)) as? [String: Any],
              let temp = obj["temp"] as? Int,
              let ts = obj["ts"] as? Double else {
            // 无缓存/损坏是常态（首启/清缓存
            // 后），不记行。
            return nil
        }
        // 版本/语言弃置是决策事件（audit_diag_
        // decision_coverage）：静默弃置时「为何
        // 不用缓存」无从审计——按因 logOnce。
        guard (obj["v"] as? Int) == 2 else {
            DiagLog.shared.logOnce(
                "weather-cache-discard-v", .info,
                "WEATHER cache discard reason=version"
                + " v=\(String(describing: obj["v"])) src=weather")
            return nil
        }
        guard (obj["lang"] as? String)
                == LangStore.shared.code else {
            DiagLog.shared.logOnce(
                "weather-cache-discard-lang", .info,
                "WEATHER cache discard reason=lang"
                + " cache=\(String(describing: obj["lang"]))"
                + " cur=\(LangStore.shared.code) src=weather")
            return nil
        }
        // 配置签名守卫：插件坐标/单位变更后
        // 旧缓存弃置；无 cfg 的存量缓存只在
        // builtin 口径下认（插件配置在位时
        // 来源不明不冒充）。
        let cfg = obj["cfg"] as? String
        guard cfg == Self.cacheSignature
                || (cfg == nil
                    && Self.cacheSignature == "builtin")
        else {
            DiagLog.shared.logOnce(
                "weather-cache-discard-cfg", .info,
                "WEATHER cache discard reason=cfg"
                + " src=weather")
            return nil
        }
        var cached = Now(temp: temp,
                    city: obj["city"] as? String ?? "",
                    text: obj["text"] as? String ?? "",
                    condKey: obj["condKey"] as? String)
        cached.high = obj["high"] as? Int
        cached.low = obj["low"] as? Int
        cached.hourly = (obj["hourly"]
            as? [[String: Any]] ?? []).compactMap {
            guard let h = $0["hour"] as? Int,
                  let t = $0["temp"] as? Int
            else { return nil }
            return Now.Hour(hour: h, temp: t,
                condKey: ($0["condKey"] as? String)
                    .flatMap { $0.isEmpty ? nil : $0 },
                text: $0["text"] as? String ?? "")
        }
        return (cached, ts,
                obj["provider"] as? String ?? "")
    }

    func writeCache(_ w: Now, provider: String = "") {
        // 天气异常通知（默认关）：落盘单点判
        // 异常状况键，同日同况去重认分发单点。
        MomentNotify.weatherAlert(condKey: w.condKey)
        var obj: [String: Any] = [
            "temp": w.temp, "city": w.city, "text": w.text,
            "ts": Date().timeIntervalSince1970,
            "v": 2, "lang": LangStore.shared.code,
            "cfg": Self.cacheSignature,
            "provider": provider,
        ]
        if let k = w.condKey { obj["condKey"] = k }
        if let h = w.high { obj["high"] = h }
        if let l = w.low { obj["low"] = l }
        if !w.hourly.isEmpty {
            obj["hourly"] = w.hourly.map {
                ["hour": $0.hour, "temp": $0.temp,
                 "condKey": $0.condKey ?? "",
                 "text": $0.text] as [String: Any]
            }
        }
        if let data = try? JSONSerialization.data(
            withJSONObject: obj),
           let s = String(data: data, encoding: .utf8) {
            UserDefaults.standard.set(s,
                forKey: "weatherCacheV1")
        }
    }

    /// key 变更失效单点（W-T1，设计 impl_weather_
    /// tail §3）：编辑器 commit/clear 真变更后的
    /// 唯一入口，四件收敛一处——世代自增（在飞旧
    /// 请求结果整趟作废）、清呈现（now=nil 回落
    /// 缺数形态，防新 key 拉取失败时旧数永驻）、
    /// 删缓存（删除权收归服务，与 readCache/
    /// writeCache 同置一类）、主动重拉（不依赖
    /// ListView onAppear 重入）。此刷新是用户在
    /// 设置页的显式编辑后果、非自动刷新，不进
    /// OPS 的 weatherRefresh guard（与手动刷新
    /// 同类，W-T10 交叉口径）；Diag 行使其在指
    /// 令禁用期亦可审计。
    func invalidateAfterKeyChange() {
        invalidate(src: "keychange")
    }
    /// 插件配置变更失效（配置保存/清除/
    /// 对账通知单点）：同 key 变更口径清
    /// 呈现与缓存后按新配置重拉首页卡。
    func invalidateAfterPluginConfigChange() {
        if Thread.isMainThread {
            invalidate(src: "plugin-config")
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.invalidate(src: "plugin-config")
            }
        }
    }
    func invalidate(src: String) {
        keyGeneration += 1
        now = nil
        activeProvider = ""
        weatherKitFail = ""
        // 判读面状态源同步清（diag_gaps_fill）。
        nowTs = nil
        lastFailReason = nil
        // key 已变更：旧 key 的拒绝账整集清（C-4）。
        customKeyRejected = []
        UserDefaults.standard.removeObject(
            forKey: "weatherCacheV1")
        DiagLog.shared.log(.info,
            "WEATHER invalidate src=\(src)")
        WidgetContentChannel.publishWeather()
        refreshIfNeeded()
        logPresent()
    }

}
