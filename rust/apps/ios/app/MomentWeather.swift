// 天气服务（上帝文件拆分第一步自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。链与 key 优先序口径见
// 下方原节注释。
import Foundation
import SwiftUI
import CoreLocation
import Combine

// ── 天气（Web weather.rs 口径原生化） ──────────────
// 链：列表可见后 1.5s 触发 → 30 分钟缓存 → 天气
// 插件配置坐标（已装且 lat/lon/units 有效时优先）
// 或 GPS 定位（5s 超时）→ ipapi IP 兜底 → 和风
// 主链 → 彩云兜底。
// key 优先序（2026-12-28 裁定）：天气插件配置
// secret（qweatherKey/caiyunKey，旧独立页 key
// 已一次性迁移）> 构建注入 bundle
// weather-keys.json；和风 key 为空不挡彩云，
// 双 key 皆空才不发请求。
final class WeatherService: NSObject, ObservableObject,
    CLLocationManagerDelegate {
    static let shared = WeatherService()

    struct Now {
        var temp: Int
        var city: String
        /// 提供方原文状况（和风链：经 lang 参数按
        /// 当前语言取数本地化；彩云链命中映射表时
        /// 为空串、未命中时为 skycon 原文透传）。
        var text: String
        /// 彩云 skycon 映射的状况键（weather.cond.*
        /// 族，G-5）：在位时呈现层经 Lang.t 按当前
        /// 语言解析——数据层只存键不存文。
        var condKey: String? = nil
        /// 今日高低温+逐时（C 档小组件）：三源
        /// 预报面定格呈现值（华氏已换算），缺席
        /// nil/空不拖垮温度链。
        var high: Int? = nil
        var low: Int? = nil
        var hourly: [Hour] = []
        struct Hour {
            var hour: Int
            var temp: Int
            var condKey: String? = nil
            var text: String = ""
            var symbol: String {
                Now.symbolFor(condKey: condKey,
                              text: text, hour: hour)
            }
        }
        /// 呈现用状况文本（呈现层本地化单点）：
        /// 键在位走语言包、否则提供方原文。
        var displayText: String {
            condKey.map { Lang.t($0) } ?? text
        }
        /// 动态天气图标单源（2027-01-02 用户
        /// 裁定）：与实际状况一致，小组件/
        /// 锁屏/首页同认此派生。彩云/WeatherKit
        /// 认 condKey 映射；和风只有本地化文本，
        /// 认五语关键词；晴/多云分昼夜。未知
        /// 回落多云不冒充晴。
        var symbol: String {
            Self.symbolFor(
                condKey: condKey, text: text,
                hour: Calendar.current.component(
                    .hour, from: Date()))
        }
        static func symbolFor(
            condKey: String?, text: String,
            hour: Int
        ) -> String {
            let night = hour < 6 || hour >= 19
            switch condKey {
            case "weather.cond.clear":
                return night ? "moon.stars.fill"
                    : "sun.max.fill"
            case "weather.cond.partly_cloudy":
                return night
                    ? "cloud.moon.fill"
                    : "cloud.sun.fill"
            case "weather.cond.cloudy":
                return "cloud.fill"
            case "weather.cond.light_rain":
                return "cloud.drizzle.fill"
            case "weather.cond.moderate_rain":
                return "cloud.rain.fill"
            case "weather.cond.heavy_rain",
                 "weather.cond.storm_rain":
                return "cloud.heavyrain.fill"
            case "weather.cond.thunder_shower":
                return "cloud.bolt.rain.fill"
            case "weather.cond.sleet":
                return "cloud.sleet.fill"
            case "weather.cond.light_snow",
                 "weather.cond.moderate_snow":
                return "cloud.snow.fill"
            case "weather.cond.heavy_snow",
                 "weather.cond.storm_snow":
                return "snowflake"
            case "weather.cond.hail":
                return "cloud.hail.fill"
            case "weather.cond.light_haze",
                 "weather.cond.moderate_haze",
                 "weather.cond.heavy_haze",
                 "weather.cond.fog":
                return "cloud.fog.fill"
            case "weather.cond.dust":
                return "sun.dust.fill"
            case "weather.cond.wind":
                return "wind"
            default:
                break
            }
            let t = text.lowercased()
            func has(_ keys: [String]) -> Bool {
                keys.contains { t.contains($0) }
            }
            if has(["雷", "thunder", "雷雨",
                    "천둥"]) {
                return "cloud.bolt.rain.fill"
            }
            if has(["冰雹", "hail", "雹",
                    "우박"]) {
                return "cloud.hail.fill"
            }
            if has(["雨夹雪", "sleet",
                    "みぞれ", "진눈깨비"]) {
                return "cloud.sleet.fill"
            }
            if has(["雪", "snow", "눈"]) {
                return has(["暴", "heavy",
                            "大雪", "폭설"])
                    ? "snowflake"
                    : "cloud.snow.fill"
            }
            if has(["暴雨", "大雨", "heavy rain",
                    "豪雨", "폭우"]) {
                return "cloud.heavyrain.fill"
            }
            if has(["雨", "rain", "drizzle",
                    "비"]) {
                return has(["小雨", "毛毛",
                            "drizzle", "小雨",
                            "이슬비"])
                    ? "cloud.drizzle.fill"
                    : "cloud.rain.fill"
            }
            if has(["雾", "霾", "fog", "haze",
                    "霧", "안개"]) {
                return "cloud.fog.fill"
            }
            if has(["沙尘", "dust", "砂",
                    "황사"]) {
                return "sun.dust.fill"
            }
            if has(["风", "wind", "風",
                    "바람"]) {
                return "wind"
            }
            if has(["多云", "partly", "曇り",
                    "구름 많"]) {
                return night
                    ? "cloud.moon.fill"
                    : "cloud.sun.fill"
            }
            if has(["阴", "cloudy", "overcast",
                    "曇", "흐림"]) {
                return "cloud.fill"
            }
            if has(["晴", "clear", "sunny",
                    "맑"]) {
                return night ? "moon.stars.fill"
                    : "sun.max.fill"
            }
            return "cloud.sun.fill"
        }
    }

    @Published var now: Now?
    /// 当前生效数据源（312：weatherkit/
    /// qweather/caiyun，空=未取数）：插件
    /// 页配置实时显示认此单源，取数成功/
    /// 缓存命中同拍更新，失效清。
    @Published private(set) var activeProvider = ""
    /// WeatherKit 本会话失败分责（auth=签名/
    /// App ID 能力系统侧不可用，network=网络，
    /// other=其余；空=未失败/未判）：兜底生效
    /// 时状态行带原因，不只显「兜底」。
    @Published private(set) var weatherKitFail = ""
    /// 失败分责单点（纯函数，断言认真值表）：
    /// JWT 鉴权域（WeatherDaemon/WDSJWT）与
    /// 401/403 认 auth，NSURLError 认 network。
    static func weatherKitFailKind(
        domain: String, code: Int) -> String {
        let d = domain.lowercased()
        if d.contains("weatherdaemon")
            || d.contains("wdsjwt")
            || d.contains("weatherkit.auth")
            || code == 401 || code == 403 {
            return "auth"
        }
        if d == NSURLErrorDomain.lowercased() {
            return "network"
        }
        return "other"
    }
    func noteWeatherKitFail(_ kind: String) {
        if Thread.isMainThread {
            weatherKitFail = kind
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.weatherKitFail = kind
            }
        }
    }
    /// 呈现判读面状态源（diag_gaps_fill，home.
    /// view 的 weather/weatherStale/weatherFail
    /// 三键）：最近一趟抓取的终局失败 reason
    /// （locate/nokey/provider；成功或缓存命中
    /// 即清）与现数据的取数时刻（新旧按 30 分
    /// 钟缓存窗判）。只记状态不记内容，与
    /// WEATHER 记行族成对判读。
    @Published private(set) var lastFailReason: String?
    @Published private(set) var nowTs: Double?
    /// 上次成功数据快照（天气插件预览卡
    /// 「暂未获取·上次HH:mm」认此）：失效
    /// 清呈现不清除快照，预览不闪空；首页
    /// 卡仍认 now 不冒充现数据。
    @Published private(set) var lastKnown:
        (now: Now, ts: Double, provider: String)?
    /// 呈现态派生单点（判读面与 WEATHER present
    /// 记行共用）：有数据 = ok、无数据且有终局
    /// 失败 = failed、无数据且抓取在飞 =
    /// loading、余 = empty。
    var presentState: String {
        if now != nil { return "ok" }
        if lastFailReason != nil { return "failed" }
        if inFlight { return "loading" }
        return "empty"
    }
    /// 数据新旧：无数据回 nil（面键呈空串）；
    /// 有数据按取数时刻与 30 分钟缓存窗比。
    var presentStale: Bool? {
        guard now != nil, let ts = nowTs
        else { return nil }
        return Date().timeIntervalSince1970 - ts
            >= 1800
    }
    /// 呈现态迁移记行（diag_gaps_fill）：终局
    /// 落点（缓存命中/抓取成功/三失败出口/key
    /// 变更失效）调用，签名（态+失败 reason）
    /// 变才记、失败带 reason——呈现环自此有行
    /// 可判，不再只有抓取链的行。
    private var lastPresentLogged = ""
    private func logPresent() {
        var sig = presentState
        if presentState == "failed" {
            sig += "/" + (lastFailReason ?? "")
        }
        guard sig != lastPresentLogged else {
            return
        }
        lastPresentLogged = sig
        if presentState == "failed" {
            DiagLog.shared.log(.trace,
                "WEATHER present state=failed "
                + "reason=\(lastFailReason ?? "")")
        } else {
            DiagLog.shared.log(.trace,
                "WEATHER present state="
                + "\(presentState)")
        }
    }
    /// 自填 key 被服务端拒绝的提供方集（audit_
    /// full_20261129 C-4）：设置页「已生效」文案
    /// 此前纯按 keySource 派生——自填 key 被拒
    /// （和风 code 401/403 / 彩云 status 非 ok）
    /// 时页面仍宣称生效、实际走内置回退或无数
    /// 据。现抓取链在拒绝点记名、成功清名、key
    /// 变更整集清（invalidateAfterKeyChange），
    /// 设置页据此降级文案。网络失败不记（区分
    /// 「服务端拒绝」与「没连上」）。
    @Published private(set) var customKeyRejected:
        Set<String> = []

    /// key 结局记账（C-4）：只记自填 key（keyUsed
    /// 与当前自填值逐值相等才入账；内置 key 被拒
    /// 属注入侧问题、不入设置页文案面）。
    private func noteKeyOutcome(
        _ name: String, keyUsed: String,
        rejected: Bool) async {
        guard !keyUsed.isEmpty,
              keyUsed == Self.pluginKey(name)
        else { return }
        await MainActor.run {
            if rejected {
                if !customKeyRejected.contains(name) {
                    customKeyRejected.insert(name)
                    DiagLog.shared.log(.warn,
                        "WEATHER custom key rejected "
                        + "provider=\(name) src=weather")
                }
            } else {
                customKeyRejected.remove(name)
            }
        }
    }
    let manager = CLLocationManager()
    private var inFlight = false
    private var lastOfficialRetry: Double = 0
    /// 在飞期间到达的刷新请求待接续标记：本趟
    /// 收口后由 refreshIfNeeded 的 Task 尾续跑，
    /// 请求不被 inFlight 守卫吞掉（W-T1）。
    private var refreshPending = false
    /// key 世代：key 变更失效时自增；fetch 以
    /// 入口捕获值校验落盘/置值点，旧世代（旧
    /// key）结果整趟作废（W-T1 世代守卫）。
    private var keyGeneration = 0
    /// 语言世代（fix_native_weather_lang_
    /// coverage，与 key 世代同型）：应用语言
    /// 每变更一次自增（LangStore.code 订阅，
    /// 含跟随系统的重解析）；fetch 入口捕获、
    /// 落盘/置值/打点点校验——取数在飞窗内发
    /// 生语言切换时，旧语言结果整趟作废（防
    /// 旧语言数据以新语言名义写缓存：writeCache
    /// 的 lang 戳与读端语言守卫同读当前语言，
    /// 无世代守卫时在飞跨界的写戳会与数据语言
    /// 分家、被守卫误认本语言数据），作废后
    /// 由 fetch 收口的续跑在新语言下重拉。
    private var langGeneration = 0
    private var langSink: AnyCancellable?

    override init() {
        super.init()
        langSink = LangStore.shared.$code
            .dropFirst()
            .sink { [weak self] _ in
                self?.langGeneration += 1
            }
    }
    var locContinuation:
        CheckedContinuation<(Double, Double)?, Never>?
    var locResumed = false
    /// 本趟定位是否 5s 超时（与失败分账，
    /// 表单文案认此；定位扩展写、主类存）。
    var locTimedOut = false

    /// 生效来源（设置主页与天气页共用同一派生，
    /// 避免两处各写一份判据）。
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
    private func readCache() -> (Now, Double, String)? {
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

    private func writeCache(_ w: Now, provider: String = "") {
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
    private func invalidate(src: String) {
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
        refreshIfNeeded()
        logPresent()
    }

    func refreshIfNeeded() {
        if let (w, ts, provider) = readCache(),
           Date().timeIntervalSince1970 - ts < 1800 {
            now = w
            // 判读面状态源（diag_gaps_fill）：
            // 缓存命中即有现数据、旧失败账清。
            nowTs = ts
            lastKnown = (w, ts, provider)
            activeProvider = provider
            lastFailReason = nil
            logPresent()
            // 兜底缓存只作呈现保底，不挡本趟
            // 重试官方源（旧兜底缓存 30 分钟窗
            // 内恒显兜底属逻辑误判面）；官方
            // 缓存命中才短路。
            if provider == "weatherkit" { return }
            // 官方重试节流 5 分钟（进程内账，
            // 防每次进首页重复打系统源）。
            if Date().timeIntervalSince1970
                - lastOfficialRetry < 300 { return }
            lastOfficialRetry =
                Date().timeIntervalSince1970
        }
        guard !inFlight else {
            refreshPending = true
            return
        }
        inFlight = true
        Task { @MainActor in
            try? await Task.sleep(
                nanoseconds: 1_500_000_000)
            await self.fetch()
            self.inFlight = false
            if self.refreshPending {
                self.refreshPending = false
                self.refreshIfNeeded()
            }
        }
    }

    private func fetch() async {
        // 世代守卫（W-T1）：入口捕获当前世代，
        // 全趟落盘/置值点以此校验；key 中途变更
        // 则本趟（旧 key）结果整趟作废，由失效侧
        // 已发的刷新经 refreshPending 接续。
        let gen = keyGeneration
        // 语言世代同捕：语言中途变更则本趟
        // （旧语言）结果整趟作废（落盘/置值点
        // 同验），收口经 refreshPending 续跑
        // 在新语言下重拉（defer 兜底，早退点
        // 不漏）。
        let langGen = langGeneration
        defer {
            if langGen != langGeneration {
                refreshIfNeeded()
            }
        }
        var ipCity = ""
        // 插件配置优先：已装且坐标/单位有效
        // 时认配置坐标，不走 GPS/IP 定位；
        // 余内置定位链兜底。
        let plugin = Self.pluginConfig()
        var coords: (Double, Double)? = plugin.map {
            ($0.lat, $0.lon)
        }
        if coords == nil {
            coords = await gpsCoords()
        }
        if coords == nil {
            if let ip = await fetchJSON(
                "https://ipapi.co/json/") {
                // 载荷解析单源在 core weather::
                // parse_ipapi（A6 下沉，经 FFI 消
                // 费）：城市原文合成 + 坐标双值。
                let parsed = Self.ffiDict(
                    weatherParseIpapi(
                        json: Self.jsonString(ip)))
                let raw = parsed["city"] as? String ?? ""
                if !raw.isEmpty {
                    // IP 兜底城名英转中表（core
                    // city_to_cn 单源，批 K F11）：
                    // 地名专名表只对中文语言生效
                    // （G-5）——非中文语言保留
                    // ipapi 英文原名（数据源自身
                    // 名、不机翻地名）；主路径（地
                    // 理编码 / 和风 lang 取数）已按
                    // 当前语言回本地化名。
                    ipCity = LangStore.shared.code
                        .hasPrefix("zh")
                        ? weatherCityToCn(name: raw) : raw
                }
                if let la = parsed["lat"] as? Double,
                   let lo = parsed["lng"] as? Double {
                    coords = (la, lo)
                }
            }
        }
        guard let (lat, lng) = coords else {
            lastFailReason = "locate"
            DiagLog.shared.log(.info,
                "WEATHER locate failed (gps + ip) src=weather")
            logPresent()
            return
        }
        let fahrenheit = plugin?.fahrenheit ?? false
        // 312 数据源优先级（用户裁定）：系统
        // WeatherKit 默认生效（entitlement
        // 在列、无需 key），和风/彩云作兜底；
        // 天气插件注入形态不变（坐标/单位/
        // secret 配置同前）。WeatherKit 失败
        // 记行分责后落兜底链，不冒充生效。
        if let w = await fetchWeatherKit(
            lat: lat, lng: lng, ipCity: ipCity,
            fahrenheit: fahrenheit) {
            await present(w, provider: "weatherkit",
                    gen: gen, langGen: langGen)
            return
        }
        let qwKey = Self.key("qweather")
        let cyKey = Self.key("caiyun")
        if qwKey.isEmpty && cyKey.isEmpty {
            lastFailReason = "nokey"
            DiagLog.shared.log(.warn,
                "WEATHER no api key, skip src=weather")
            logPresent()
            return
        }
        if !qwKey.isEmpty, let w = await fetchQWeather(
            lat: lat, lng: lng, key: qwKey,
            ipCity: ipCity, gen: gen,
            langGen: langGen,
            fahrenheit: fahrenheit) {
            await present(w, provider: "qweather",
                    gen: gen, langGen: langGen)
            return
        }
        if let w = await fetchCaiyun(
            lat: lat, lng: lng, ipCity: ipCity,
            gen: gen, langGen: langGen,
            fahrenheit: fahrenheit) {
            await present(w, provider: "caiyun",
                    gen: gen, langGen: langGen)
            return
        }
        lastFailReason = "provider"
        DiagLog.shared.log(.info,
            "WEATHER provider=fail "
            + "(weatherkit + qweather + caiyun) src=weather")
        logPresent()
    }
    /// 取数成功置值单点（三源同账）：世代
    /// 校验、生效源记账（插件页配置实时显
    /// 示认此 @Published）、呈现记行；旧世
    /// 代弃置记决策行不静默。
    private func present(_ w: Now, provider: String,
                         gen: Int, langGen: Int) async {
        await MainActor.run {
            if gen == self.keyGeneration,
               langGen == self.langGeneration {
                if provider == "weatherkit" {
                    self.writeCache(w,
                        provider: provider)
                }
                self.now = w
                self.nowTs = Date()
                    .timeIntervalSince1970
                self.lastKnown = (w, self.nowTs!,
                                  provider)
                self.activeProvider = provider
                self.lastFailReason = nil
                self.logPresent()
            } else {
                DiagLog.shared.log(.info,
                    "WEATHER discard stage=present"
                    + " provider=\(provider)"
                    + " gen=\(gen)/\(self.keyGeneration)"
                    + " langGen=\(langGen)"
                    + "/\(self.langGeneration) src=weather")
            }
        }
    }

    private func fetchJSON(_ urlStr: String) async
        -> [String: Any]? {
        guard let url = URL(string: urlStr) else {
            return nil
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 4
        guard let (data, _) = try? await URLSession.shared
            .data(for: req) else { return nil }
        return (try? JSONSerialization.jsonObject(
            with: data)) as? [String: Any]
    }

    /// 预报字典定格（core forecast JSON 形态
    /// 单点消费）：高低温/逐时认华氏换算，逐时
    /// 时刻串取 HH 段（fxTime/datetime 同形
    /// ISO），坏行跳过不整面失败。
    static func applyForecast(
        _ w: inout Now, _ f: [String: Any]?,
        fahrenheit: Bool
    ) {
        guard let f else { return }
        if let h = f["high"] as? Int {
            w.high = displayTemp(h,
                                 fahrenheit: fahrenheit)
        }
        if let l = f["low"] as? Int {
            w.low = displayTemp(l,
                                fahrenheit: fahrenheit)
        }
        w.hourly = (f["hourly"]
            as? [[String: Any]] ?? []).compactMap {
            guard let raw = $0["hour"] as? String,
                  let tPos = raw.firstIndex(of: "T"),
                  let hour = Int(raw[raw.index(
                      after: tPos)...].prefix(2)),
                  let t = $0["temp"] as? Int
            else { return nil }
            return Now.Hour(hour: hour,
                temp: displayTemp(t,
                                  fahrenheit: fahrenheit),
                condKey: $0["condKey"] as? String,
                text: $0["condition"] as? String ?? "")
        }
    }

    /// 呈现温度：提供方恒摄氏取数，插件
    /// units=华氏时换算呈现（缓存同存呈现
    /// 值、签名含单位不串）。
    static func displayTemp(
        _ celsius: Int, fahrenheit: Bool) -> Int {
        fahrenheit
            ? Int((Double(celsius) * 9 / 5 + 32)
                .rounded())
            : celsius
    }
    private func fetchQWeather(lat: Double, lng: Double,
                               key: String, ipCity: String,
                               gen: Int, langGen: Int,
                               fahrenheit: Bool)
        async -> Now? {
        let nowURL = "https://jq3dna235e.re.qweatherapi.com"
            + "/v7/weather/now?location=\(lng),\(lat)"
            + "&key=\(key)"
            + "&lang=\(Self.qweatherLang())"
        guard let qw = await fetchJSON(nowURL) else {
            DiagLog.shared.log(.info,
                "WEATHER qweather now failed src=weather")
            return nil
        }
        // 载荷解析单源在 core weather::parse_
        // qweather_now（A6 下沉，经 FFI 消费）：
        // kind=rejected 即 code 401/403 服务端拒
        // key（C-4，与无响应的网络失败分账，自填
        // key 入拒绝集、设置页降级）；余失败 kind
        // 随记行区分（temp 不可解析旧静默回 nil，
        // 现同记 now failed 带 kind）。
        let parsed = Self.ffiDict(
            weatherParseQweatherNow(
                json: Self.jsonString(qw)))
        let kind = parsed["kind"] as? String ?? ""
        if kind == "rejected" {
            await noteKeyOutcome(
                "qweather", keyUsed: key, rejected: true)
        }
        guard kind == "ok",
              let temp = parsed["temp"] as? Int,
              let text = parsed["condition"] as? String
        else {
            DiagLog.shared.log(.info,
                "WEATHER qweather now failed kind= src=weather"
                + kind)
            return nil
        }
        let (city, citySource) = await resolveCity(
            lat: lat, lng: lng, key: key, ipCity: ipCity)
        var w = Now(
            temp: Self.displayTemp(temp,
                                   fahrenheit: fahrenheit),
            city: city, text: text)
        // 预报面（C 档）：3d 高低温+24h 逐时，
        // 任一失败只空预报不拖垮 now 链。
        let base = "https://jq3dna235e.re.qweatherapi.com"
            + "/v7/weather/"
        let loc = "?location=\(lng),\(lat)&key=\(key)"
            + "&lang=\(Self.qweatherLang())"
        let daily = await fetchJSON(base + "3d" + loc)
        let hourly = await fetchJSON(base + "24h" + loc)
        let fc = Self.ffiDict(
            weatherParseQweatherForecast(
                dailyJson: Self.jsonString(daily ?? [:]),
                hourlyJson: Self.jsonString(hourly ?? [:])))
        Self.applyForecast(&w, fc,
                           fahrenheit: fahrenheit)
        DiagLog.shared.log(.trace,
            "WEATHER forecast provider=qweather"
            + " high=\(w.high.map(String.init) ?? "-")"
            + " low=\(w.low.map(String.init) ?? "-")"
            + " hourly=\(w.hourly.count) src=weather")
        // 世代守卫（W-T1）：落盘与 fetched 打点同
        // 在主线程与 invalidate 的世代自增/删缓存
        // 串行化——旧世代结果不回写缓存、不冒充
        // 新数打点（校验不过整趟作废）。语言世
        // 代同验：语言在飞窗内变更则旧语言结果
        // 不落盘、不打点（fetched 行 lang= 恒为
        // 本趟请求实际语言，不冒新语言之名）。
        await MainActor.run {
            guard gen == self.keyGeneration,
                  langGen == self.langGeneration
            else {
                // 世代弃置决策行（audit_diag_
                // decision_coverage）：不落盘的
                // 原因必须在 Diag 可读。
                DiagLog.shared.log(.info,
                    "WEATHER discard stage=cache"
                    + " provider=qweather"
                    + " gen=\(gen)/\(self.keyGeneration)"
                    + " langGen=\(langGen)"
                    + "/\(self.langGeneration) src=weather")
                return
            }
            self.writeCache(w, provider: "qweather")
            DiagLog.shared.log(.trace,
                "WEATHER fetched provider=qweather "
                + "\(w.temp)° \(city) \(text)"
                + " citysrc=\(citySource)"
                + " lang=\(Self.qweatherLang())")
        }
        // 成功清拒绝账（C-4）。
        await noteKeyOutcome(
            "qweather", keyUsed: key, rejected: false)
        return w
    }

    /// 城市名解析单点（区级口径，fix_native_
    /// weather_district）：与 Web weather.rs
    /// fetch_qweather 同序——和风 GeoAPI 坐标
    /// 反查为首选：location[0] 的 name 为区县
    /// 级、adm2 为地级市，core compose_city 合
    /// 成「市+区」（广州天河式，与 Web 同源单
    /// 点）。旧序以 CLGeocoder 为首选，而其
    /// locality 只到地级市、区级在 subLocality
    /// ——geocoder 对国内坐标几乎恒有回值，其
    /// 后的 GeoAPI 反查实际不可达，区级就此
    /// 丢失。现 GeoAPI 回首选、CLGeocoder 降
    /// 为兜底（系统能力、不耗和风 geo 额度，
    /// 粒度市级属降级形态）、末位 IP 城市原
    /// 文。回（城市名，来源标记）：来源随
    /// fetched 记行落 Diag（citysrc=geoapi/
    /// geocoder/ip），装机判读可对账显示串由
    /// 哪一级解析产生。
    func resolveCity(lat: Double, lng: Double,
                             key: String,
                             ipCity: String)
        async -> (city: String, source: String) {
        let geoURL = "https://jq3dna235e.re"
            + ".qweatherapi.com/geo/v2/city/lookup"
            + "?location=\(lng),\(lat)&key=\(key)"
            + "&lang=\(Self.qweatherLang())"
        let geo = await fetchJSON(geoURL)
        // 载荷解析 + 城市名合成单源在 core
        // weather::parse_qweather_geo / compose_
        // city（A6 下沉，经 FFI 消费）；code 原文
        // 随回供下方落败记行。
        let parsed = Self.ffiDict(
            weatherParseQweatherGeo(
                json: Self.jsonString(geo ?? [:]),
                appLang: LangStore.shared.code))
        let geoCode = parsed["code"] as? String ?? "-"
        if let city = parsed["city"] as? String,
           !city.isEmpty {
            return (city, "geoapi")
        }
        // 兜底决策行（audit_diag_decision_
        // coverage）：fetched 行只记胜出源，
        // GeoAPI 为何落败（码值）在此落账，
        // 城市名不准时可直接对因。
        DiagLog.shared.log(.info,
            "WEATHER citysrc geoapi miss"
            + " code=\(geoCode) src=weather")
        if let city = await geocoderCity(lat: lat,
                                         lng: lng),
           !city.isEmpty {
            return (city, "geocoder")
        }
        return (ipCity, "ip")
    }

    /// CLGeocoder 反查（resolveCity 兜底级）：
    /// locality 只到地级市——区级精度由首选
    /// GeoAPI 承担，本级只在反查失败时保底。
    private func geocoderCity(lat: Double, lng: Double)
        async -> String? {
        let geo = CLGeocoder()
        let loc = CLLocation(latitude: lat, longitude: lng)
        // 地理编码按当前应用语言取本地化地名
        // （G-5 取数口径；原写死 zh_CN 使非中文
        // 语言恒回中文名）。
        let places = try? await geo.reverseGeocodeLocation(
            loc, preferredLocale: Locale(
                identifier: LangStore.shared.code))
        guard let p = places?.first else { return nil }
        let city = p.locality ?? p.administrativeArea ?? ""
        return city.isEmpty ? nil : city
    }

    private func fetchCaiyun(lat: Double, lng: Double,
                             ipCity: String, gen: Int,
                             langGen: Int,
                             fahrenheit: Bool)
        async -> Now? {
        let key = Self.key("caiyun")
        if key.isEmpty {
            DiagLog.shared.log(.info,
                "WEATHER caiyun skipped (no key) src=weather")
            return nil
        }
        let urlStr = "https://api.caiyunapp.com/v2.6/"
            + "\(key)/\(lng),\(lat)/weather.jsonp"
            + "?callback=MYCALLBACK"
        guard let url = URL(string: urlStr) else {
            return nil
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 4
        guard let (data, _) = try? await URLSession.shared
            .data(for: req),
              let raw = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed src=weather")
            return nil
        }
        // 载荷解析单源在 core weather::parse_caiyun
        // （A6 下沉，经 FFI 消费；剥包裹/取整/
        // skycon 键表全在 core）。拒绝判读（C-4）：
        // kind=rejected（有响应而 status 非 ok，
        // 含 key 无效）自填 key 入拒绝集；kind=
        // invalid（不可解析）不入账，网络/网关噪
        // 声与拒绝分账。
        let parsed = Self.ffiDict(
            weatherParseCaiyun(raw: raw))
        let kind = parsed["kind"] as? String ?? ""
        if kind == "rejected" {
            await noteKeyOutcome(
                "caiyun", keyUsed: key, rejected: true)
        }
        guard kind == "ok",
              let temp = parsed["temp"] as? Int else {
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed src=weather")
            return nil
        }
        // 状况存键不存文（G-5）：命中映射表存
        // weather.cond.* 键、呈现层按当前语言解
        // 析；未命中保留 skycon 原文（旧透传口径，
        // core 解析已分置 condKey/condition）。
        // 城市名：IP 城市优先，插件/GPS 坐标
        // 无 IP 城市时系统反查兜底不空白。
        let city = ipCity.isEmpty
            ? await geocoderCity(lat: lat, lng: lng) ?? ""
            : ipCity
        var w = Now(
            temp: Self.displayTemp(temp,
                                   fahrenheit: fahrenheit),
            city: city,
            text: parsed["condition"] as? String ?? "",
            condKey: parsed["condKey"] as? String)
        Self.applyForecast(
            &w, parsed["forecast"] as? [String: Any],
            fahrenheit: fahrenheit)
        // 世代守卫（W-T1）：同 fetchQWeather 落盘
        // 点口径——主线程串行校验，旧世代整趟
        // 作废；语言世代同验（旧语言结果不落
        // 盘、不打点）。
        await MainActor.run {
            guard gen == self.keyGeneration,
                  langGen == self.langGeneration
            else {
                DiagLog.shared.log(.info,
                    "WEATHER discard stage=cache"
                    + " provider=caiyun"
                    + " gen=\(gen)/\(self.keyGeneration)"
                    + " langGen=\(langGen)"
                    + "/\(self.langGeneration) src=weather")
                return
            }
            self.writeCache(w, provider: "caiyun")
            DiagLog.shared.log(.trace,
                "WEATHER fetched provider=caiyun-fallback "
                + "\(w.temp)° \(city) \(w.displayText)"
                + " lang=\(Self.qweatherLang())")
        }
        // 成功清拒绝账（C-4）。
        await noteKeyOutcome(
            "caiyun", keyUsed: key, rejected: false)
        return w
    }

    /// 和风 lang 参数（官方语言代码表）：当前应
    /// 用语言 → 提供方取数语言，now 与 geo 两请
    /// 求同喂——状况文案与城市名同源本地化（数
    /// 据不匹配所设语言时提供方回英文或本地语
    /// 言，属提供方口径）。WEATHER fetched 记
    /// 行同记 lang= 本值（fix_native_weather_
    /// lang_coverage）：装机判读与桥景 weather_
    /// lang_roundtrip 据此对账每趟取数实际所用
    /// 的提供方语言；彩云行同记，其请求本身无
    /// lang 参数、该字段记本趟取数的语言上下文
    /// （ipCity 中文门与状况键呈现同源于此）。
    /// 映射表单源在 core weather::qweather_lang
    /// （A6 下沉），本门面只喂当前语言码。
    static func qweatherLang() -> String {
        weatherQweatherLang(
            appLang: LangStore.shared.code)
    }

    /// FFI JSON 适配（A6 天气下沉）：core 解析结
    /// 果以 JSON 串过界，本点解码为字典；解码失
    /// 败回空字典（消费点 kind 缺失即失败路，不
    /// 伪造成功）。
    static func ffiDict(_ json: String) -> [String: Any] {
        guard let data = json.data(using: .utf8),
              let obj = (try? JSONSerialization.jsonObject(
                with: data)) as? [String: Any]
        else { return [:] }
        return obj
    }

    /// 响应字典序列化回 JSON 串喂 core 解析（网
    /// 络层 fetchJSON 已解码字典，解析规则单源
    /// 在 core；序列化失败回 "{}"，core 按字段
    /// 缺失判失败路）。
    static func jsonString(_ obj: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(
                withJSONObject: obj),
              let s = String(data: data, encoding: .utf8)
        else { return "{}" }
        return s
    }

}
