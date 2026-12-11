// 模拟器场景落定信号（2026-12-11 加速拆分：
// MomentSimScenes 近 1000 行上限）。仅 sim 构建
// 定义 MOMENT_SIM_SCREENSHOTS 时编入，生产零残留。
import Foundation

#if MOMENT_SIM_SCREENSHOTS
extension SimScene {
    /// 场景落定信号（2026-12-11 模拟器加速）：
    /// workflow 条件等待本文件（场景名+落定时刻）
    /// 代替每景固定 sleep——固定等待既慢又曾截图
    /// 时场景未落定（搜索首景时序前科）。settle 为
    /// 导航派发后该景内部异步链的落定时长。
    static func markReady(_ scene: String,
                          after settle: Double) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + settle) {
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            let stamp = "\(scene) "
                + "\(Int(Date().timeIntervalSince1970))"
            try? stamp.write(
                to: dir.appendingPathComponent(
                    "sim-ready.txt"),
                atomically: true, encoding: .utf8)
            DiagLog.shared.log(
                .info, "SIM ready \(stamp)")
        }
    }

    static func settleSeconds(_ scene: String)
        -> Double {
        switch scene {
        case "home-search", "home-search-hit",
             "home-search-empty":
            return 7
        case "scroll-short", "scroll-long",
             "statusbar-flip":
            return 5
        case "audit-mid4":
            return 9
        case "first-line-enter", "audit-plain",
             "audit-md-mix", "audit-md-lift":
            return 6
        default:
            return 2
        }
    }
}
#endif
