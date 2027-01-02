// ── 天气一次性定位（自 MomentWeather 拆分，
// 体量锁 1000；纯搬移零行为变更）──
import Foundation
import CoreLocation

extension WeatherService {
enum LocationOutcome {
    case coords(lat: Double, lon: Double)
    /// 用户拒绝（行内给去设置入口）。
    case denied
    /// 系统受限（家长控制/企业策略，
    /// 去设置也开不了，单独文案）。
    case restricted
    /// 5s 未回（可再试或手填）。
    case timeout
    case failed
}
/// 当前系统定位授权态（表单进页自动
/// 预填认此：未决定不先弹权限窗，
/// 点按定位钮才请求）。
var locationAuthorization: CLAuthorizationStatus {
    manager.authorizationStatus
}
var locationAuthorized: Bool {
    locationAuthorization == .authorizedWhenInUse
        || locationAuthorization == .authorizedAlways
}
/// 一次性定位单点（首页链与插件配置
/// 表单预填共用）：直用 app 系统定位
/// 权限、公里级、5s 超时，不开常驻；
/// 未授权走系统弹窗，拒绝/失败分账回
/// 供手填兜底明示。在飞请求串行等待
/// 有界（6s）不串 continuation。
func requestCurrentCoords() async -> LocationOutcome {
    var waited = 0
    while locContinuation != nil && waited < 60 {
        try? await Task.sleep(
            nanoseconds: 100_000_000)
        waited += 1
    }
    if locContinuation != nil { return .failed }
    let status = manager.authorizationStatus
    if status == .denied { return .denied }
    if status == .restricted { return .restricted }
    locTimedOut = false
    let result = await withCheckedContinuation { cont in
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
            // 超时与失败分账：先记账再恢复，
            // 已恢复（成功/拒绝）不覆写。
            if !self.locResumed {
                self.locTimedOut = true
            }
            self.resumeLoc(nil)
        }
    }
    if let (lat, lon) = result {
        return .coords(lat: lat, lon: lon)
    }
    switch manager.authorizationStatus {
    case .denied: return .denied
    case .restricted: return .restricted
    default: return locTimedOut ? .timeout : .failed
    }
}
func gpsCoords() async -> (Double, Double)? {
    if case .coords(let lat, let lon) =
        await requestCurrentCoords() {
        return (lat, lon)
    }
    return nil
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
