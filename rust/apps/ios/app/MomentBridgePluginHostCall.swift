import Foundation
import UIKit
import JavaScriptCore

// SZ216 拆分：PluginRunSession moment.call
// 原生侧与回执信封（纯搬移零行为变更）。
extension PluginRunSession {
    static func envelopeError(
        code: String, message: String) -> String {
        BridgeJSON.stringify([
            "ok": false, "code": code,
            "message": message,
        ]) ?? "{\"ok\":false,\"code\":\"internal\"}"
    }

    static func topViewController()
        -> UIViewController? {
        let scene = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState
                == .foregroundActive }
        var top = scene?.keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    /// moment.call 原生侧：deadline/配额/声明
    /// 三门后同路分发（主队列执行分发器、信号
    /// 量等回执，等待窗认 deadline 余量）。
    func callTool(
        _ tool: String, argsJSON: String) -> String {
        if cancelled {
            return Self.envelopeError(
                code: "plugin_cancelled",
                message: "plugin run cancelled "
                    + "by user or system")
        }
        guard Date() < currentDeadline else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "plugin execution "
                    + "deadline exceeded")
        }
        callCount += 1
        guard callCount
            <= BridgePluginHost.maxCallsPerRun
        else {
            return Self.envelopeError(
                code: "plugin_quota_exceeded",
                message: "moment.call quota "
                    + "\(BridgePluginHost.maxCallsPerRun)"
                    + " exceeded")
        }
        guard package.manifest.tools.contains(tool)
        else {
            DiagLog.shared.log(.warn,
                "PLUGIN call_rejected "
                + "id=\(package.id) tool=\(tool) "
                + "code=scope_denied "
                + "src=plugin:\(package.id)")
            return Self.envelopeError(
                code: "scope_denied",
                message: "\(tool) not in declared "
                    + "tool set")
        }
        guard let args = BridgeJSON
            .parseObject(argsJSON) else {
            return Self.envelopeError(
                code: "invalid_params",
                message: "args must be a JSON object")
        }
        let batchOps = (args["ops"]
            as? [[String: Any]] ?? [])
            .compactMap { $0["tool"] as? String }
        if let denied = preauthGate(
            kind: "call", tool: tool,
            batchOps: batchOps) {
            return denied
        }
        let sem = DispatchSemaphore(value: 0)
        var outcome: [String: Any]?
        let coordinator = self.coordinator
        let effective = effectiveTools
        DispatchQueue.main.async {
            BridgeDispatcher.shared.dispatch(
                name: tool, rawArgs: args,
                library: coordinator.library,
                coordinator: coordinator,
                declaredTools: effective,
                localCall: true,
                source: "plugin:"
                    + self.package.id) { result in
                outcome = result
                sem.signal()
            }
        }
        let remain = currentDeadline.timeIntervalSinceNow
        guard remain > 0,
              sem.wait(timeout: .now() + remain)
                == .success,
              let outcome
        else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "tool call exceeded "
                    + "plugin deadline")
        }
        // 解包 MCP 结果形：content[0].text 为载
        // 荷 JSON；isError 时载荷为错误码三件。
        let isError = (outcome["isError"] as? Bool)
            ?? false
        let text = ((outcome["content"]
            as? [[String: Any]])?.first?["text"]
            as? String) ?? "{}"
        guard text.utf8.count
            <= BridgePluginHost.maxResultBytes
        else {
            return Self.envelopeError(
                code: "plugin_result_too_large",
                message: "tool result exceeds "
                    + "\(BridgePluginHost.maxResultBytes)"
                    + " bytes")
        }
        let payload = BridgeJSON.parseObject(text)
            ?? [:]
        // 自身写入登记（触发自激环抑制源）：
        // 写面成功按目标篇登记，事件差分命中
        // 近窗同篇不触发本插件。
        if !isError,
           BridgeDispatcher.dataWriteTools
            .contains(tool),
           let memoId = (args["memoId"]
               as? String)
               ?? (payload["id"] as? String)
               ?? (payload["memoId"] as? String) {
            BridgePluginTriggerScheduler.shared
                .noteSelfWrite(
                    pluginId: package.id,
                    memoId: memoId)
        }
        if isError {
            return Self.envelopeError(
                code: payload["code"] as? String
                    ?? "tool_error",
                message: payload["message"] as? String
                    ?? "tool call failed")
        }
        return BridgeJSON.stringify([
            "ok": true, "result": payload,
        ]) ?? Self.envelopeError(
            code: "internal",
            message: "result encode failed")
    }
}
