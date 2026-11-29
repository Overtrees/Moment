// 天气服务（上帝文件拆分第一步自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。链与 key 优先序口径见
// 下方原节注释。
import Foundation
import SwiftUI
import CoreLocation

// ── 天气（Web weather.rs 口径原生化） ──────────────
// 链：列表可见后 1.5s 触发 → 30 分钟缓存 → GPS 定位
// （5s 超时）→ ipapi IP 兜底 → 和风主链 → 彩云兜底。
// key 优先序（用户裁定）：设置页自填 > 构建注入的
// bundle weather-keys.json；和风 key 为空整链不发请求。
final class WeatherService: NSObject, ObservableObject,
    CLLocationManagerDelegate {
    static let shared = WeatherService()

    struct Now {
        var temp: Int
        var city: String
        var text: String
    }

    @Published var now: Now?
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
              keyUsed == Self.customKey(name)
        else { return }
        await MainActor.run {
            if rejected {
                if !customKeyRejected.contains(name) {
                    customKeyRejected.insert(name)
                    DiagLog.shared.log(.warn,
                        "WEATHER custom key rejected "
                        + "provider=\(name)")
                }
            } else {
                customKeyRejected.remove(name)
            }
        }
    }
    private let manager = CLLocationManager()
    private var inFlight = false
    /// 在飞期间到达的刷新请求待接续标记：本趟
    /// 收口后由 refreshIfNeeded 的 Task 尾续跑，
    /// 请求不被 inFlight 守卫吞掉（W-T1）。
    private var refreshPending = false
    /// key 世代：key 变更失效时自增；fetch 以
    /// 入口捕获值校验落盘/置值点，旧世代（旧
    /// key）结果整趟作废（W-T1 世代守卫）。
    private var keyGeneration = 0
    private var locContinuation:
        CheckedContinuation<(Double, Double)?, Never>?
    private var locResumed = false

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

    static func customKey(_ name: String) -> String {
        UserDefaults.standard
            .string(forKey: "weatherKey_" + name) ?? ""
    }

    static func keySource(_ name: String) -> KeySource {
        if !customKey(name).isEmpty { return .custom }
        if !(bundleKeys[name] ?? "").isEmpty {
            return .builtin
        }
        return .none
    }

    static func key(_ name: String) -> String {
        switch keySource(name) {
        case .custom:
            return customKey(name)
        case .builtin:
            return bundleKeys[name] ?? ""
        case .none:
            return ""
        }
    }

    private func readCache() -> (Now, Double)? {
        guard let raw = UserDefaults.standard
            .string(forKey: "weatherCacheV1"),
              let data = raw.data(using: .utf8),
              let obj = (try? JSONSerialization.jsonObject(
                with: data)) as? [String: Any],
              let temp = obj["temp"] as? Int,
              let ts = obj["ts"] as? Double else {
            return nil
        }
        return (Now(temp: temp,
                    city: obj["city"] as? String ?? "",
                    text: obj["text"] as? String ?? ""), ts)
    }

    private func writeCache(_ w: Now) {
        let obj: [String: Any] = [
            "temp": w.temp, "city": w.city, "text": w.text,
            "ts": Date().timeIntervalSince1970,
        ]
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
        keyGeneration += 1
        now = nil
        // key 已变更：旧 key 的拒绝账整集清（C-4）。
        customKeyRejected = []
        UserDefaults.standard.removeObject(
            forKey: "weatherCacheV1")
        DiagLog.shared.log(.info,
            "WEATHER invalidate src=keychange")
        refreshIfNeeded()
    }

    func refreshIfNeeded() {
        if let (w, ts) = readCache(),
           Date().timeIntervalSince1970 - ts < 1800 {
            now = w
            return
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
        var ipCity = ""
        var coords = await gpsCoords()
        if coords == nil {
            if let ip = await fetchJSON(
                "https://ipapi.co/json/") {
                if let c = ip["city"] as? String {
                    let region = ip["region"] as? String ?? ""
                    // IP 兜底城名过英转中表（Web
                    // to_cn 同口径，批 K F11）：在
                    // 生产点单点转换、和风/彩云两条
                    // 消费链同享（Web 在渲染侧整串
                    // 查表——复合「City Region」串
                    // 整串未命中回原文、裸城名命中
                    // 转中文，两端逐值一致）。
                    ipCity = Self.cityToCn(
                        region.isEmpty ? c
                            : "\(c) \(region)")
                }
                if let la = ip["latitude"] as? Double,
                   let lo = ip["longitude"] as? Double {
                    coords = (la, lo)
                }
            }
        }
        guard let (lat, lng) = coords else {
            DiagLog.shared.log(.info,
                "WEATHER locate failed (gps + ip)")
            return
        }
        let qwKey = Self.key("qweather")
        if qwKey.isEmpty {
            DiagLog.shared.log(.warn,
                "WEATHER no api key, skip")
            return
        }
        if let w = await fetchQWeather(
            lat: lat, lng: lng, key: qwKey,
            ipCity: ipCity, gen: gen) {
            await MainActor.run {
                if gen == self.keyGeneration {
                    self.now = w
                }
            }
            return
        }
        if let w = await fetchCaiyun(
            lat: lat, lng: lng, ipCity: ipCity,
            gen: gen) {
            await MainActor.run {
                if gen == self.keyGeneration {
                    self.now = w
                }
            }
            return
        }
        DiagLog.shared.log(.info,
            "WEATHER provider=fail (qweather + caiyun)")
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

    private func fetchQWeather(lat: Double, lng: Double,
                               key: String, ipCity: String,
                               gen: Int)
        async -> Now? {
        let nowURL = "https://jq3dna235e.re.qweatherapi.com"
            + "/v7/weather/now?location=\(lng),\(lat)"
            + "&key=\(key)"
        guard let qw = await fetchJSON(nowURL) else {
            DiagLog.shared.log(.info,
                "WEATHER qweather now failed")
            return nil
        }
        // 拒绝判读（C-4）：有响应且 code 为 401/
        // 403 = 服务端拒 key（与无响应的网络失败
        // 分账）；自填 key 入拒绝集、设置页降级。
        let qwCode = qw["code"] as? String
        if qwCode == "401" || qwCode == "403" {
            await noteKeyOutcome(
                "qweather", keyUsed: key, rejected: true)
        }
        guard qwCode == "200",
              let n = qw["now"] as? [String: Any],
              let text = n["text"] as? String else {
            DiagLog.shared.log(.info,
                "WEATHER qweather now failed")
            return nil
        }
        let temp: Int?
        if let s = n["temp"] as? String {
            temp = Int(s)
        } else if let v = n["temp"] as? Int {
            temp = v
        } else { temp = nil }
        guard let temp else { return nil }
        var city = await geocoderCity(lat: lat, lng: lng)
            ?? ""
        if city.isEmpty {
            let geoURL = "https://jq3dna235e.re"
                + ".qweatherapi.com/geo/v2/city/lookup"
                + "?location=\(lng),\(lat)&key=\(key)"
            if let geo = await fetchJSON(geoURL),
               (geo["code"] as? String) == "200",
               let loc = (geo["location"]
                as? [[String: Any]])?.first {
                let name = loc["name"] as? String ?? ""
                let adm2 = loc["adm2"] as? String ?? ""
                city = adm2.isEmpty ? name : adm2 + name
            }
        }
        if city.isEmpty { city = ipCity }
        let w = Now(temp: temp, city: city, text: text)
        // 世代守卫（W-T1）：落盘与 fetched 打点同
        // 在主线程与 invalidate 的世代自增/删缓存
        // 串行化——旧世代结果不回写缓存、不冒充
        // 新数打点（校验不过整趟作废）。
        await MainActor.run {
            guard gen == self.keyGeneration else {
                return
            }
            self.writeCache(w)
            DiagLog.shared.log(.info,
                "WEATHER fetched provider=qweather "
                + "\(temp)° \(city) \(text)")
        }
        // 成功清拒绝账（C-4）。
        await noteKeyOutcome(
            "qweather", keyUsed: key, rejected: false)
        return w
    }

    private func geocoderCity(lat: Double, lng: Double)
        async -> String? {
        let geo = CLGeocoder()
        let loc = CLLocation(latitude: lat, longitude: lng)
        let places = try? await geo.reverseGeocodeLocation(
            loc, preferredLocale: Locale(
                identifier: "zh_CN"))
        guard let p = places?.first else { return nil }
        let city = p.locality ?? p.administrativeArea ?? ""
        return city.isEmpty ? nil : city
    }

    private func fetchCaiyun(lat: Double, lng: Double,
                             ipCity: String, gen: Int)
        async -> Now? {
        let key = Self.key("caiyun")
        if key.isEmpty {
            DiagLog.shared.log(.info,
                "WEATHER caiyun skipped (no key)")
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
              var raw = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed")
            return nil
        }
        if raw.hasPrefix("MYCALLBACK(") {
            raw = String(raw.dropFirst("MYCALLBACK(".count))
        }
        if raw.hasSuffix(")") {
            raw = String(raw.dropLast())
        }
        guard let jdata = raw.data(using: .utf8),
              let j = (try? JSONSerialization.jsonObject(
                with: jdata)) as? [String: Any] else {
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed")
            return nil
        }
        // 拒绝判读（C-4）：有响应而 status 非 ok
        // = 服务端拒（含 key 无效）；自填 key 入
        // 拒绝集。响应不可解析不入账（网络/网关
        // 噪声与拒绝分账）。
        if (j["status"] as? String) != "ok" {
            await noteKeyOutcome(
                "caiyun", keyUsed: key, rejected: true)
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed")
            return nil
        }
        guard let rt = (j["result"] as? [String: Any])?[
                "realtime"] as? [String: Any],
              let t = rt["temperature"] as? Double else {
            DiagLog.shared.log(.info,
                "WEATHER caiyun fallback failed")
            return nil
        }
        let temp = Int((t + 0.5).rounded(.down))
        let skycon = rt["skycon"] as? String ?? ""
        let w = Now(temp: temp, city: ipCity,
                    text: Self.caiyunCondition(skycon))
        // 世代守卫（W-T1）：同 fetchQWeather 落盘
        // 点口径——主线程串行校验，旧世代整趟作废。
        await MainActor.run {
            guard gen == self.keyGeneration else {
                return
            }
            self.writeCache(w)
            DiagLog.shared.log(.info,
                "WEATHER fetched provider=caiyun-fallback "
                + "\(temp)° \(ipCity) \(w.text)")
        }
        // 成功清拒绝账（C-4）。
        await noteKeyOutcome(
            "caiyun", keyUsed: key, rejected: false)
        return w
    }

    /// 城市英转中（Web weather.rs to_cn 逐值移植，
    /// 原版 CN_CITY 表）：整串精确命中回中文、未
    /// 命中回原文（批 K F11）。
    static func cityToCn(_ name: String) -> String {
        switch name {
        case "Beijing": return "北京"
        case "Shanghai": return "上海"
        case "Guangzhou": return "广州"
        case "Shenzhen": return "深圳"
        case "Hangzhou": return "杭州"
        case "Nanjing": return "南京"
        case "Chengdu": return "成都"
        case "Wuhan": return "武汉"
        case "Tianjin": return "天津"
        case "Chongqing": return "重庆"
        case "Shenyang": return "沈阳"
        case "Changchun": return "长春"
        case "Harbin": return "哈尔滨"
        case "Dalian": return "大连"
        case "Qingdao": return "青岛"
        case "Jinan": return "济南"
        case "Zhengzhou": return "郑州"
        case "Changsha": return "长沙"
        case "Nanchang": return "南昌"
        case "Hefei": return "合肥"
        case "Fuzhou": return "福州"
        case "Xiamen": return "厦门"
        case "Kunming": return "昆明"
        case "Guiyang": return "贵阳"
        case "Lanzhou": return "兰州"
        case "Xi'an": return "西安"
        case "Xining": return "西宁"
        case "Yinchuan": return "银川"
        case "Nanning": return "南宁"
        case "Haikou": return "海口"
        case "Zhuhai": return "珠海"
        case "Foshan": return "佛山"
        case "Dongguan": return "东莞"
        case "Suzhou": return "苏州"
        case "Wuxi": return "无锡"
        case "Ningbo": return "宁波"
        case "Wenzhou": return "温州"
        case "Changzhou": return "常州"
        case "Zhongshan": return "中山"
        case "Huizhou": return "惠州"
        case "Shantou": return "汕头"
        case "Zhanjiang": return "湛江"
        case "Taizhou": return "台州"
        case "Jiaxing": return "嘉兴"
        case "Shaoxing": return "绍兴"
        case "Yangzhou": return "扬州"
        case "Zhenjiang": return "镇江"
        case "Nantong": return "南通"
        case "Xuzhou": return "徐州"
        case "Luoyang": return "洛阳"
        case "Guilin": return "桂林"
        case "Lhasa": return "拉萨"
        case "Urumqi": return "乌鲁木齐"
        case "Hohhot": return "呼和浩特"
        case "Macau": return "澳门"
        case "Hong Kong": return "香港"
        case "Taipei": return "台北"
        case "Kaohsiung": return "高雄"
        case "Taichung": return "台中"
        case "Tainan": return "台南"
        default: return name
        }
    }

    static func caiyunCondition(_ skycon: String) -> String {
        switch skycon {
        case "CLEAR_DAY", "CLEAR_NIGHT": return "晴"
        case "PARTLY_CLOUDY_DAY", "PARTLY_CLOUDY_NIGHT":
            return "多云"
        case "CLOUDY": return "阴"
        case "LIGHT_RAIN": return "小雨"
        case "MODERATE_RAIN": return "中雨"
        case "HEAVY_RAIN": return "大雨"
        case "STORM_RAIN": return "暴雨"
        case "THUNDER_SHOWER": return "雷阵雨"
        case "SLEET": return "雨夹雪"
        case "LIGHT_SNOW": return "小雪"
        case "MODERATE_SNOW": return "中雪"
        case "HEAVY_SNOW": return "大雪"
        case "STORM_SNOW": return "暴雪"
        case "HAIL": return "冰雹"
        case "LIGHT_HAZE": return "薄雾"
        case "MODERATE_HAZE": return "中度雾"
        case "HEAVY_HAZE": return "浓雾"
        case "FOG": return "雾"
        case "DUST": return "沙尘"
        case "WIND": return "大风"
        default: return skycon
        }
    }

    // GPS：WhenInUse 授权 + 单次定位，5s 超时回 nil。
    private func gpsCoords() async -> (Double, Double)? {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted {
            return nil
        }
        return await withCheckedContinuation { cont in
            locContinuation = cont
            locResumed = false
            manager.delegate = self
            manager.desiredAccuracy =
                kCLLocationAccuracyKilometer
            if status == .notDetermined {
                manager.requestWhenInUseAuthorization()
            }
            manager.requestLocation()
            Task { @MainActor in
                try? await Task.sleep(
                    nanoseconds: 5_000_000_000)
                self.resumeLoc(nil)
            }
        }
    }

    private func resumeLoc(_ v: (Double, Double)?) {
        guard !locResumed, let c = locContinuation else {
            return
        }
        locResumed = true
        locContinuation = nil
        c.resume(returning: v)
    }

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations
                         locations: [CLLocation]) {
        if let l = locations.first {
            resumeLoc((l.coordinate.latitude,
                       l.coordinate.longitude))
        }
    }

    func locationManager(_ manager: CLLocationManager,
                         didFailWithError
                         error: Error) {
        resumeLoc(nil)
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager) {
        if manager.authorizationStatus == .denied
            || manager.authorizationStatus == .restricted {
            resumeLoc(nil)
        }
    }
}
