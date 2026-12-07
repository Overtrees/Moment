// 天气服务（上帝文件拆分第一步自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。链与 key 优先序口径见
// 下方原节注释。
import Foundation
import SwiftUI
import CoreLocation
import Combine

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
        /// 提供方原文状况（和风链：经 lang 参数按
        /// 当前语言取数本地化；彩云链命中映射表时
        /// 为空串、未命中时为 skycon 原文透传）。
        var text: String
        /// 彩云 skycon 映射的状况键（weather.cond.*
        /// 族，G-5）：在位时呈现层经 Lang.t 按当前
        /// 语言解析——数据层只存键不存文。
        var condKey: String? = nil
        /// 呈现用状况文本（呈现层本地化单点）：
        /// 键在位走语言包、否则提供方原文。
        var displayText: String {
            condKey.map { Lang.t($0) } ?? text
        }
    }

    @Published var now: Now?
    /// 呈现判读面状态源（diag_gaps_fill，home.
    /// view 的 weather/weatherStale/weatherFail
    /// 三键）：最近一趟抓取的终局失败 reason
    /// （locate/nokey/provider；成功或缓存命中
    /// 即清）与现数据的取数时刻（新旧按 30 分
    /// 钟缓存窗判）。只记状态不记内容，与
    /// WEATHER 记行族成对判读。
    private(set) var lastFailReason: String?
    private(set) var nowTs: Double?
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

    /// 缓存 v2（G-5）：载荷记取数语言 lang 与状
    /// 况键 condKey；v 缺失（旧版中文文本缓存）
    /// 或 lang 与当前语言不符（语言切换）即弃，
    /// 不串文。键名 weatherCacheV1 沿用（诊断页
    /// 清缓存钮同键）。
    private func readCache() -> (Now, Double)? {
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
                + " v=\(String(describing: obj["v"]))")
            return nil
        }
        guard (obj["lang"] as? String)
                == LangStore.shared.code else {
            DiagLog.shared.logOnce(
                "weather-cache-discard-lang", .info,
                "WEATHER cache discard reason=lang"
                + " cache=\(String(describing: obj["lang"]))"
                + " cur=\(LangStore.shared.code)")
            return nil
        }
        return (Now(temp: temp,
                    city: obj["city"] as? String ?? "",
                    text: obj["text"] as? String ?? "",
                    condKey: obj["condKey"] as? String), ts)
    }

    private func writeCache(_ w: Now) {
        var obj: [String: Any] = [
            "temp": w.temp, "city": w.city, "text": w.text,
            "ts": Date().timeIntervalSince1970,
            "v": 2, "lang": LangStore.shared.code,
        ]
        if let k = w.condKey { obj["condKey"] = k }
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
        // 判读面状态源同步清（diag_gaps_fill）。
        nowTs = nil
        lastFailReason = nil
        // key 已变更：旧 key 的拒绝账整集清（C-4）。
        customKeyRejected = []
        UserDefaults.standard.removeObject(
            forKey: "weatherCacheV1")
        DiagLog.shared.log(.info,
            "WEATHER invalidate src=keychange")
        refreshIfNeeded()
        logPresent()
    }

    func refreshIfNeeded() {
        if let (w, ts) = readCache(),
           Date().timeIntervalSince1970 - ts < 1800 {
            now = w
            // 判读面状态源（diag_gaps_fill）：
            // 缓存命中即有现数据、旧失败账清。
            nowTs = ts
            lastFailReason = nil
            logPresent()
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
        var coords = await gpsCoords()
        if coords == nil {
            if let ip = await fetchJSON(
                "https://ipapi.co/json/") {
                if let c = ip["city"] as? String {
                    let region = ip["region"] as? String ?? ""
                    let raw = region.isEmpty ? c
                        : "\(c) \(region)"
                    // IP 兜底城名英转中表（Web to_cn
                    // 同口径，批 K F11）：地名专名表
                    // 只对中文语言生效（G-5）——非中
                    // 文语言保留 ipapi 英文原名（数
                    // 据源自身名、不机翻地名）；主路
                    // 径（地理编码 / 和风 lang 取数）
                    // 已按当前语言回本地化名。
                    ipCity = LangStore.shared.code
                        .hasPrefix("zh")
                        ? Self.cityToCn(raw) : raw
                }
                if let la = ip["latitude"] as? Double,
                   let lo = ip["longitude"] as? Double {
                    coords = (la, lo)
                }
            }
        }
        guard let (lat, lng) = coords else {
            lastFailReason = "locate"
            DiagLog.shared.log(.info,
                "WEATHER locate failed (gps + ip)")
            logPresent()
            return
        }
        let qwKey = Self.key("qweather")
        if qwKey.isEmpty {
            lastFailReason = "nokey"
            DiagLog.shared.log(.warn,
                "WEATHER no api key, skip")
            logPresent()
            return
        }
        if let w = await fetchQWeather(
            lat: lat, lng: lng, key: qwKey,
            ipCity: ipCity, gen: gen,
            langGen: langGen) {
            await MainActor.run {
                if gen == self.keyGeneration,
                   langGen == self.langGeneration {
                    self.now = w
                    self.nowTs = Date()
                        .timeIntervalSince1970
                    self.lastFailReason = nil
                    self.logPresent()
                } else {
                    // 世代弃置决策行（audit_diag_
                    // decision_coverage）：旧世代结
                    // 果不置值是正确行为，但必须可
                    // 审计——无此行时「取数成功却不
                    // 上屏」在 Diag 里无从解释。
                    DiagLog.shared.log(.info,
                        "WEATHER discard stage=present"
                        + " provider=qweather"
                        + " gen=\(gen)/\(self.keyGeneration)"
                        + " langGen=\(langGen)"
                        + "/\(self.langGeneration)")
                }
            }
            return
        }
        if let w = await fetchCaiyun(
            lat: lat, lng: lng, ipCity: ipCity,
            gen: gen, langGen: langGen) {
            await MainActor.run {
                if gen == self.keyGeneration,
                   langGen == self.langGeneration {
                    self.now = w
                    self.nowTs = Date()
                        .timeIntervalSince1970
                    self.lastFailReason = nil
                    self.logPresent()
                } else {
                    DiagLog.shared.log(.info,
                        "WEATHER discard stage=present"
                        + " provider=caiyun"
                        + " gen=\(gen)/\(self.keyGeneration)"
                        + " langGen=\(langGen)"
                        + "/\(self.langGeneration)")
                }
            }
            return
        }
        lastFailReason = "provider"
        DiagLog.shared.log(.info,
            "WEATHER provider=fail (qweather + caiyun)")
        logPresent()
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
                               gen: Int, langGen: Int)
        async -> Now? {
        let nowURL = "https://jq3dna235e.re.qweatherapi.com"
            + "/v7/weather/now?location=\(lng),\(lat)"
            + "&key=\(key)"
            + "&lang=\(Self.qweatherLang())"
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
        let (city, citySource) = await resolveCity(
            lat: lat, lng: lng, key: key, ipCity: ipCity)
        let w = Now(temp: temp, city: city, text: text)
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
                    + "/\(self.langGeneration)")
                return
            }
            self.writeCache(w)
            DiagLog.shared.log(.trace,
                "WEATHER fetched provider=qweather "
                + "\(temp)° \(city) \(text)"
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
    /// 级、adm2 为地级市，composeCity 合成
    /// 「市+区」（广州天河式，与 Web 逐值同
    /// 源）。旧序以 CLGeocoder 为首选，而其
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
    private func resolveCity(lat: Double, lng: Double,
                             key: String,
                             ipCity: String)
        async -> (city: String, source: String) {
        let geoURL = "https://jq3dna235e.re"
            + ".qweatherapi.com/geo/v2/city/lookup"
            + "?location=\(lng),\(lat)&key=\(key)"
            + "&lang=\(Self.qweatherLang())"
        let geo = await fetchJSON(geoURL)
        let geoCode = (geo?["code"] as? String) ?? "-"
        if let geo, geoCode == "200",
           let loc = (geo["location"]
            as? [[String: Any]])?.first {
            let name = loc["name"] as? String ?? ""
            let adm2 = loc["adm2"] as? String ?? ""
            let city = Self.composeCity(adm2: adm2,
                                        name: name)
            if !city.isEmpty {
                return (city, "geoapi")
            }
        }
        // 兜底决策行（audit_diag_decision_
        // coverage）：fetched 行只记胜出源，
        // GeoAPI 为何落败（码值）在此落账，
        // 城市名不准时可直接对因。
        DiagLog.shared.log(.info,
            "WEATHER citysrc geoapi miss"
            + " code=\(geoCode)")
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
                             langGen: Int)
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
        // 状况存键不存文（G-5）：命中映射表存
        // weather.cond.* 键、呈现层按当前语言解
        // 析；未命中保留 skycon 原文（旧透传口径）。
        let cKey = Self.condKey(forSkycon: skycon)
        let w = Now(temp: temp, city: ipCity,
                    text: cKey == nil ? skycon : "",
                    condKey: cKey)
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
                    + "/\(self.langGeneration)")
                return
            }
            self.writeCache(w)
            DiagLog.shared.log(.trace,
                "WEATHER fetched provider=caiyun-fallback "
                + "\(temp)° \(ipCity) \(w.displayText)"
                + " lang=\(Self.qweatherLang())")
        }
        // 成功清拒绝账（C-4）。
        await noteKeyOutcome(
            "caiyun", keyUsed: key, rejected: false)
        return w
    }

    /// 城市英转中（Web weather.rs to_cn 逐值移植，
    /// 原版 CN_CITY 表）：整串精确命中回中文、未
    /// 命中回原文（批 K F11）。G-5 后仅中文语言
    /// 经 fetch 生产点调用（非中文保留原名）。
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

    /// 彩云 skycon → 状况键映射（G-5，映射表单
    /// 点）：与 Web weather.rs caiyun_condition_
    /// key 同码同键（verify [140]/§40 双向对账
    /// 锁）；未命中回 nil、调用方回落 skycon 原
    /// 文（旧 condMap[x] || x 透传口径）。
    static func condKey(forSkycon skycon: String)
        -> String? {
        switch skycon {
        case "CLEAR_DAY", "CLEAR_NIGHT":
            return "weather.cond.clear"
        case "PARTLY_CLOUDY_DAY", "PARTLY_CLOUDY_NIGHT":
            return "weather.cond.partly_cloudy"
        case "CLOUDY": return "weather.cond.cloudy"
        case "LIGHT_RAIN":
            return "weather.cond.light_rain"
        case "MODERATE_RAIN":
            return "weather.cond.moderate_rain"
        case "HEAVY_RAIN":
            return "weather.cond.heavy_rain"
        case "STORM_RAIN":
            return "weather.cond.storm_rain"
        case "THUNDER_SHOWER":
            return "weather.cond.thunder_shower"
        case "SLEET": return "weather.cond.sleet"
        case "LIGHT_SNOW":
            return "weather.cond.light_snow"
        case "MODERATE_SNOW":
            return "weather.cond.moderate_snow"
        case "HEAVY_SNOW":
            return "weather.cond.heavy_snow"
        case "STORM_SNOW":
            return "weather.cond.storm_snow"
        case "HAIL": return "weather.cond.hail"
        case "LIGHT_HAZE":
            return "weather.cond.light_haze"
        case "MODERATE_HAZE":
            return "weather.cond.moderate_haze"
        case "HEAVY_HAZE":
            return "weather.cond.heavy_haze"
        case "FOG": return "weather.cond.fog"
        case "DUST": return "weather.cond.dust"
        case "WIND": return "weather.cond.wind"
        default: return nil
        }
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
    static func qweatherLang() -> String {
        switch LangStore.shared.code {
        case "zh-TW": return "zh-hant"
        case "en-US": return "en"
        case "ja-JP": return "ja"
        case "ko-KR": return "ko"
        default: return "zh"
        }
    }

    /// 提供方城市名合成（adm2 + name）：同名去
    /// 重；英文以空格连接（Beijing Dongcheng
    /// 式）、CJK 直连（与旧口径对中文逐值一致）。
    /// Web weather.rs compose_city 同规则。
    static func composeCity(adm2: String, name: String)
        -> String {
        if name.isEmpty { return adm2 }
        if adm2.isEmpty || adm2 == name { return name }
        if LangStore.shared.code == "en-US" {
            return adm2 + " " + name
        }
        return adm2 + name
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
