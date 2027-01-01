// ── 天气一次性定位（自 MomentWeather 拆分，
// 体量锁 1000；纯搬移零行为变更）──
import Foundation
import CoreLocation

extension WeatherService {
enum LocationOutcome {
    case coords(lat: Double, lon: Double)
    case denied
    case failed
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
    if status == .denied || status == .restricted {
        return .denied
    }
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
            self.resumeLoc(nil)
        }
    }
    if let (lat, lon) = result {
        return .coords(lat: lat, lon: lon)
    }
    let after = manager.authorizationStatus
    return after == .denied || after == .restricted
        ? .denied : .failed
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
