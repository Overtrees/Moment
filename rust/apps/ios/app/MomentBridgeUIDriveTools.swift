// ── 直达界面操控桥工具（2026-12-30 用户
// 裁定 A）：ui_drive_tap/scroll/input/
// compose 四件，AI 侧直达引擎，不经插件。
// 四门与插件 moment.ui 同口径：配对 ui
// 层（分发器 uiDriveScopeTools 门）+
// 运行时横幅会话（begin/end 单次调用
// 区间，停止键即时断）+ 引擎安全面/
// alert 免疫 + 参数先验。插件不可声明
// 本四件（hostOnlyTools），插件仍走
// moment.ui 逐项声明门，不双轨放宽。
import Foundation

enum BridgeUIDriveTools {
    /// 直达会话 id（横幅/Diag src 分账，
    /// 与插件会话 plugin:<id> 区分）。
    static let sessionId = "bridge-direct"

    static func handle(
        name: String, args: [String: Any],
        completion: @escaping (
            Result<[String: Any], BridgeToolError>
        ) -> Void) {
        let action = String(
            name.dropFirst("ui_drive_".count))
        func num(_ k: String) -> Double? {
            (args[k] as? NSNumber)?.doubleValue
        }
        // 参数先验：非法不启会话、不驱动。
        switch action {
        case "tap":
            guard num("x") != nil,
                  num("y") != nil else {
                completion(.failure(.invalidParams(
                    "ui_drive_tap requires x,y")))
                return
            }
        case "scroll":
            guard num("dx") != nil
                    || num("dy") != nil else {
                completion(.failure(.invalidParams(
                    "ui_drive_scroll requires dx/dy")))
                return
            }
        case "input":
            guard args["text"] is String else {
                completion(.failure(.invalidParams(
                    "ui_drive_input requires text")))
                return
            }
        case "compose":
            guard args["steps"]
                    is [[String: Any]] else {
                completion(.failure(.invalidParams(
                    "ui_drive_compose requires steps")))
                return
            }
        default:
            completion(.failure(.invalidParams(
                "unknown ui drive action")))
            return
        }
        DispatchQueue.main.async {
            let engine = BridgeUIDriveEngine.shared
            engine.beginSession(
                id: sessionId,
                name: Lang.t(
                    "liveops.bridge_session"))
            var refusal: String?
            var payload: [String: Any]?
            switch action {
            case "tap":
                refusal = engine.tap(
                    x: num("x") ?? 0,
                    y: num("y") ?? 0,
                    pluginId: sessionId)
            case "scroll":
                refusal = engine.scroll(
                    dx: num("dx") ?? 0,
                    dy: num("dy") ?? 0,
                    pluginId: sessionId)
            case "input":
                refusal = engine.input(
                    text: args["text"] as? String
                        ?? "",
                    pluginId: sessionId)
            default:
                let out = engine.compose(
                    steps: args["steps"]
                        as? [[String: Any]] ?? [],
                    pluginId: sessionId)
                refusal = out.refusal
                payload = out.payload
            }
            engine.endSession(id: sessionId)
            if let refusal {
                completion(.failure(BridgeToolError(
                    code: refusal,
                    message: "ui drive refused: "
                        + refusal)))
            } else {
                completion(.success(
                    payload ?? ["action": action]))
            }
        }
    }
}
