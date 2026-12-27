// ── Moment 扩展脚本宿主（JavaScriptCore 沙箱）──
// 阶段四（docs/MCP-BRIDGE-UPGRADE.md §1.4/§2.3）：
// JSC 系统框架零打包；无 DOM/文件/网络，宿主只
// 注入 moment 对象（call/log/capabilities）。
// moment.call 与 MCP 工具同路分发：同一
// BridgeDispatcher、同一 scope 门、同一两段提交
// 与快照管线、同一 Diag 记行（src=plugin:<id>），
// 不开第二条权限通道。本地调用不经 relay，加密
// 帧面以 localCall 标记豁免（正文不出设备，豁免
// 仅限本宿主单点传入，分发器锁 [304] 核）。
//
// 资源上限：执行超时 5s（watchdog 判超时回
// plugin_timeout；JSC 无公开中断 API，纯计算
// 死循环线程无法强杀——deadline 门使一切
// moment.call 在超时后必拒、单并发闸使超时未
// 退出的插件占住运行位直至线程退出或 App 重
// 启，CPU 档位 utility 限影响面）、单次运行
// moment.call 配额 200、脚本体积上限见包解析
// （256KB）、回包载荷上限 256KB。脚本异常经
// exceptionHandler 隔离回 plugin_script_error，
// 不崩 App。

import Foundation
import JavaScriptCore
import Combine
import SwiftUI
import UIKit

/// 一次插件运行的结果（管理面呈现）。
struct BridgePluginRunResult {
    let ok: Bool
    /// 成功时脚本返回值 JSON 文本（无返回值
    /// 为空串）；失败时错误码。
    let detail: String
    let calls: Int
    let ms: Int
}

final class BridgePluginHost: ObservableObject {
    static let shared = BridgePluginHost()

    /// 超时态（用户面横幅真源）：watchdog 判超
    /// 时置位，执行线程真退出或用户处置（停用/
    /// 知悉）清位。超时后 moment.call 已被
    /// deadline 门全拒，横幅须明示并给解围路
    /// （停用该插件 / 重启 App 清运行位）。
    @Published private(set) var timeoutNotice:
        (id: String, name: String)?

    func clearTimeoutNotice() {
        timeoutNotice = nil
    }

    /// 执行超时（秒）与单次调用配额：硬上限
    /// 常量，锁 [304] 核在位。
    static let timeoutSeconds: TimeInterval = 5
    static let maxCallsPerRun = 200
    static let maxResultBytes = 256 * 1024

    /// 单并发闸：同时只跑一个插件（超时未退
    /// 出的线程同样占位，见文件头）。
    private let gate = DispatchSemaphore(value: 1)
    private let queue = DispatchQueue(
        label: "moment.plugin-host", qos: .utility)

    private init() {}

    /// 运行已安装插件（手动触发面；事件/定时
    /// 触发归阶段五）。前置门：桥总开关、插件
    /// 启用态、签名复验（落盘后篡改必拒）、声
    /// 明与当前配对 scope 交集（只收紧——配对
    /// 降权后超集工具经分发器 scope 门拒绝）。
    func run(
        _ item: BridgePluginInstalled,
        coordinator: BridgeCoordinator,
        completion: @escaping (BridgePluginRunResult)
            -> Void
    ) {
        let pkg = item.package
        func reject(_ code: String) {
            DiagLog.shared.log(.warn,
                "PLUGIN run_rejected id=\(pkg.id) "
                + "code=\(code) src=plugin:\(pkg.id)")
            completion(BridgePluginRunResult(
                ok: false, detail: code,
                calls: 0, ms: 0))
        }
        guard coordinator.enabled else {
            reject("plugin_bridge_disabled")
            return
        }
        guard item.enabled else {
            reject("plugin_disabled")
            return
        }
        if pkg.manifest.isSigned {
            if case .failure(let e) =
                BridgePluginPackageParser
                    .verifySignature(pkg) {
                reject(e.code)
                return
            }
        } else if !item.unsigned
            || !BridgePluginStore.shared
                .developerMode {
            // 未签名包须安装时标记 + 开发者模式
            // 仍开，双条件缺一拒跑。
            reject("plugin_signature_required")
            return
        }
        // 运行时有效集 = 声明 ∩ 当前配对可调集。
        let callable = BridgeToolDeclaration
            .callableTools(scopes: coordinator.scopes)
        let effective = Set(pkg.manifest.tools)
            .intersection(callable)
        guard gate.wait(timeout: .now()) == .success
        else {
            reject("plugin_busy")
            return
        }
        let t0 = Date()
        let deadline = t0.addingTimeInterval(
            Self.timeoutSeconds)
        DiagLog.shared.log(.info,
            "PLUGIN run_start id=\(pkg.id) "
            + "tools=\(effective.count)/"
            + "\(pkg.manifest.tools.count) "
            + "src=plugin:\(pkg.id)")
        // watchdog：超时先回结果，执行线程退出
        // 时才释闸（纯计算死循环占位口径见头）。
        var continuedId = ""
        let doneLock = NSLock()
        var delivered = false
        func deliver(_ r: BridgePluginRunResult) {
            doneLock.lock()
            let first = !delivered
            delivered = true
            doneLock.unlock()
            if first {
                MomentContinuedProcessing.shared.finish(
                    id: continuedId, success: r.ok,
                    step: Lang.t(r.ok
                        ? "liveops.done"
                        : "liveops.failed"))
                DispatchQueue.main.async {
                    completion(r)
                }
            }
        }
        let session = PluginRunSession(
            package: pkg, effectiveTools: effective,
            coordinator: coordinator,
            deadline: deadline)
        // 持续处理+实况（iOS 26）：前台发起登记，
        // 切后台续跑、系统 UI 可取消（取消断
        // session 后续调用）；后台触发降级呈现。
        continuedId = MomentContinuedProcessing
            .shared.begin(
                kind: .plugin,
                title: pkg.manifest.name,
                subtitle: Lang.t(
                    "liveops.continued_plugin"),
                total: Self.maxCallsPerRun,
                onCancel: { session.cancel() })
        session.onProgress = { calls in
            MomentContinuedProcessing.shared.progress(
                id: continuedId, done: calls,
                step: Lang.t(
                    "liveops.continued_plugin"))
        }
        // watchdog 认 session 动态 deadline：
        // moment.confirm 等待期顺延（用户思考
        // 时间不计执行超时），到点复查未超则
        // 按新 deadline 重排。
        var watchdog: DispatchWorkItem!
        watchdog = DispatchWorkItem { [weak self] in
            let remain = session.currentDeadline
                .timeIntervalSinceNow
            if remain > 0.05 {
                self?.queue.asyncAfter(
                    deadline: .now() + remain,
                    execute: watchdog)
                return
            }
            DiagLog.shared.log(.warn,
                "PLUGIN run_timeout id=\(pkg.id) "
                + "limit=\(Int(Self.timeoutSeconds))s "
                + "src=plugin:\(pkg.id)")
            DispatchQueue.main.async { [weak self] in
                self?.timeoutNotice = (
                    id: pkg.id,
                    name: pkg.manifest.name)
            }
            deliver(BridgePluginRunResult(
                ok: false, detail: "plugin_timeout",
                calls: -1,
                ms: Int(Self.timeoutSeconds * 1000)))
        }
        queue.asyncAfter(
            deadline: .now() + Self.timeoutSeconds,
            execute: watchdog)
        if !pkg.manifest.uiDrive.isEmpty {
            BridgeUIDriveEngine.shared
                .beginSession(
                    id: pkg.id,
                    name: pkg.manifest.name)
        }
        queue.async { [gate] in
            let result = session.execute()
            watchdog.cancel()
            if !pkg.manifest.uiDrive.isEmpty {
                BridgeUIDriveEngine.shared
                    .endSession(id: pkg.id)
            }
            gate.signal()
            // 线程真退出即清超时态（运行位已释，
            // 横幅解围使命完成）。
            DispatchQueue.main.async { [weak self] in
                if self?.timeoutNotice?.id == pkg.id {
                    self?.timeoutNotice = nil
                }
            }
            let ms = Int(
                Date().timeIntervalSince(t0) * 1000)
            DiagLog.shared.log(
                result.ok ? .info : .warn,
                "PLUGIN run_end id=\(pkg.id) "
                + "ok=\(result.ok) "
                + "calls=\(result.calls) ms=\(ms) "
                + "src=plugin:\(pkg.id)")
            deliver(BridgePluginRunResult(
                ok: result.ok, detail: result.detail,
                calls: result.calls, ms: ms))
        }
    }
}

/// 单次运行会话（插件线程独占）：JSC 上下文、
/// moment 注入、调用计数与 deadline 门。
private final class PluginRunSession {
    private let package: BridgePluginPackage
    private let effectiveTools: Set<String>
    private let coordinator: BridgeCoordinator
    private var deadline: Date
    private let deadlineLock = NSLock()
    private var callCount = 0
    /// 持续处理取消面：系统进度 UI 取消/过期
    /// 单点置位，后续 call/ui 全拒
    /// plugin_cancelled（锁 [316]）。
    private(set) var cancelled = false
    var onProgress: ((Int) -> Void)?
    func cancel() {
        deadlineLock.lock()
        cancelled = true
        deadline = Date()
        deadlineLock.unlock()
    }

    /// 当前 deadline（confirm 等待顺延后更新，
    /// watchdog 与 callTool 同认此真值）。
    var currentDeadline: Date {
        deadlineLock.lock()
        defer { deadlineLock.unlock() }
        return deadline
    }

    private func extendDeadline(by seconds: TimeInterval) {
        deadlineLock.lock()
        deadline = deadline.addingTimeInterval(seconds)
        deadlineLock.unlock()
    }
    private var scriptError: String?

    init(package: BridgePluginPackage,
         effectiveTools: Set<String>,
         coordinator: BridgeCoordinator,
         deadline: Date) {
        self.package = package
        self.effectiveTools = effectiveTools
        self.coordinator = coordinator
        self.deadline = deadline
    }

    func execute() -> (ok: Bool, detail: String,
                       calls: Int) {
        guard let context = JSContext() else {
            return (false, "plugin_host_unavailable", 0)
        }
        context.exceptionHandler = { [weak self] _, exc in
            self?.scriptError =
                exc?.toString() ?? "unknown"
        }
        injectMoment(into: context)
        let value = context.evaluateScript(
            package.body,
            withSourceURL: URL(string:
                "moment-plugin://\(package.id)"))
        if let err = scriptError {
            DiagLog.shared.log(.warn,
                "PLUGIN script_error id=\(package.id) "
                + "src=plugin:\(package.id)")
            return (false,
                    "plugin_script_error: " + err,
                    callCount)
        }
        var detail = ""
        if let value, !value.isUndefined, !value.isNull {
            detail = value.toString() ?? ""
            if detail.utf8.count
                > BridgePluginHost.maxResultBytes {
                detail = String(detail.prefix(1024))
            }
        }
        return (true, detail, callCount)
    }

    /// moment 注入单点：原生三函数经 JS 包装面
    /// 暴露（call 做 JSON 编解码与错误抛掷，
    /// 权限/配额/deadline 全在原生侧判，脚本
    /// 直调原生名亦同门）。
    private func injectMoment(into context: JSContext) {
        let callBlock: @convention(block)
            (String, String) -> String = {
            [weak self] tool, argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.callTool(tool, argsJSON: argsJSON)
        }
        context.setObject(
            callBlock,
            forKeyedSubscript: "__momentCall"
                as NSString)
        let logBlock: @convention(block)
            (String) -> Void = { [weak self] message in
            guard let self else { return }
            DiagLog.shared.log(.info,
                "PLUGIN log id=\(self.package.id) "
                + String(message.prefix(512))
                + " src=plugin:\(self.package.id)")
        }
        context.setObject(
            logBlock,
            forKeyedSubscript: "__momentLog" as NSString)
        let confirmBlock: @convention(block)
            (String, String) -> Bool = {
            [weak self] title, message in
            guard let self else { return false }
            return self.confirm(
                title: title, message: message)
        }
        context.setObject(
            confirmBlock,
            forKeyedSubscript: "__momentConfirm"
                as NSString)
        let capsBlock: @convention(block)
            () -> String = { [weak self] in
            guard let self else { return "{}" }
            let caps: [String: Any] = [
                "apiVersion":
                    BridgePluginPackageParser
                        .hostApiVersion,
                "platform": "ios",
                "tools": self.effectiveTools.sorted(),
                "timeoutSeconds":
                    BridgePluginHost.timeoutSeconds,
                "maxCalls":
                    BridgePluginHost.maxCallsPerRun,
                "uiDrive": self.coordinator.scopes
                    .contains("ui")
                    ? self.package.manifest.uiDrive
                    : [],
                "data": [
                    "namespace": "plugin",
                    "quotaBytes":
                        BridgePluginDataStore.quotaBytes,
                    "maxKeys":
                        BridgePluginDataStore.maxKeys,
                    "valueBytes":
                        BridgePluginDataStore.valueBytes,
                ],
            ]
            return BridgeJSON.stringify(caps) ?? "{}"
        }
        context.setObject(
            capsBlock,
            forKeyedSubscript: "__momentCapabilities"
                as NSString)
        let uiBlock: @convention(block)
            (String, String) -> String = {
            [weak self] action, argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.driveUI(action,
                                argsJSON: argsJSON)
        }
        context.setObject(
            uiBlock,
            forKeyedSubscript: "__momentUI"
                as NSString)
        let dataBlock: @convention(block)
            (String, String, String) -> String = {
            [weak self] op, key, valueJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.dataOp(
                op: op, key: key, valueJSON: valueJSON)
        }
        context.setObject(
            dataBlock,
            forKeyedSubscript: "__momentData"
                as NSString)
        context.evaluateScript("""
        (function () {
          var call = __momentCall;
          var log = __momentLog;
          var confirm = __momentConfirm;
          var caps = __momentCapabilities;
          var ui = __momentUI;
          var data = __momentData;
          function dataCall(op, key, value) {
            var raw = data(op, String(key || ""),
              value === undefined ? ""
                : JSON.stringify(value));
            var env = JSON.parse(raw);
            if (!env.ok) {
              var e = new Error(
                env.message || env.code);
              e.code = env.code;
              throw e;
            }
            return env.result;
          }
          function drive(action, args) {
            var env = JSON.parse(ui(action,
              JSON.stringify(args || {})));
            if (!env.ok) {
              var e = new Error(
                env.message || env.code);
              e.code = env.code;
              throw e;
            }
            return env.result;
          }
          this.moment = Object.freeze({
            call: function (tool, args) {
              var raw = call(String(tool),
                JSON.stringify(args || {}));
              var env = JSON.parse(raw);
              if (!env.ok) {
                var e = new Error(env.message || env.code);
                e.code = env.code;
                throw e;
              }
              return env.result;
            },
            log: function (message) {
              log(String(message));
            },
            confirm: function (title, message) {
              return !!confirm(String(title || ""),
                String(message || ""));
            },
            capabilities: function () {
              return JSON.parse(caps());
            },
            ui: Object.freeze({
              tap: function (x, y) {
                return drive("tap", {x: x, y: y});
              },
              scroll: function (dx, dy) {
                return drive("scroll",
                  {dx: dx, dy: dy});
              },
              input: function (text) {
                return drive("input",
                  {text: String(text)});
              }
            }),
            data: Object.freeze({
              get: function (key) {
                return dataCall("get", key);
              },
              set: function (key, value) {
                if (value === undefined) {
                  var e = new Error(
                    "value must be JSON-serializable");
                  e.code = "invalid_params";
                  throw e;
                }
                return dataCall("set", key, value);
              },
              delete: function (key) {
                return dataCall("delete", key);
              },
              keys: function () {
                return dataCall("keys", "");
              }
            })
          });
        })();
        """)
    }

    private static func envelopeError(
        code: String, message: String) -> String {
        BridgeJSON.stringify([
            "ok": false, "code": code,
            "message": message,
        ]) ?? "{\"ok\":false,\"code\":\"internal\"}"
    }

    /// moment.data 原生侧：与 Web 隔离区同面
    /// 同配额同回码（键长 1...128、单值 64KiB、
    /// 256 键、总量 256KiB，超限
    /// plugin_data_quota_exceeded）；配额与
    /// deadline 门与 call/ui 共用。命名空间认
    /// manifest.id，插件间互不可见，卸载清区
    /// （BridgePluginStore.uninstall 同步清）。
    private func dataOp(
        op: String, key: String,
        valueJSON: String) -> String {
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
        onProgress?(callCount)
        guard callCount
            <= BridgePluginHost.maxCallsPerRun
        else {
            return Self.envelopeError(
                code: "plugin_quota_exceeded",
                message: "call quota exceeded")
        }
        switch BridgePluginDataStore.apply(
            pluginId: package.id, op: op, key: key,
            valueJSON: valueJSON) {
        case .success(let result):
            return BridgeJSON.stringify([
                "ok": true, "result": result,
            ]) ?? Self.envelopeError(
                code: "internal",
                message: "result encode failed")
        case .failure(let e):
            return Self.envelopeError(
                code: e.code, message: e.message)
        }
    }

    /// moment.ui 原生侧四门：deadline/配额
    /// 共用、manifest 逐项声明、配对 ui
    /// scope、引擎停止/安全面（引擎内判）。
    /// 未声明或未勾选一律 scope_denied 记行。
    private func driveUI(
        _ action: String,
        argsJSON: String) -> String {
        if cancelled {
            return Self.envelopeError(
                code: "plugin_cancelled",
                message: "plugin run cancelled "
                    + "by user or system")
        }
        guard Date() < deadline else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "plugin execution "
                    + "deadline exceeded")
        }
        callCount += 1
        onProgress?(callCount)
        guard callCount
            <= BridgePluginHost.maxCallsPerRun
        else {
            return Self.envelopeError(
                code: "plugin_quota_exceeded",
                message: "call quota exceeded")
        }
        guard package.manifest.uiDrive
            .contains(action)
        else {
            DiagLog.shared.log(.warn,
                "UIDRIVE refused action=\(action) "
                + "code=scope_denied "
                + "why=undeclared "
                + "src=plugin:\(package.id)")
            return Self.envelopeError(
                code: "scope_denied",
                message: "uiDrive \(action) "
                    + "not declared")
        }
        guard coordinator.scopes.contains("ui")
        else {
            DiagLog.shared.log(.warn,
                "UIDRIVE refused action=\(action) "
                + "code=scope_denied "
                + "why=ui_scope_ungranted "
                + "src=plugin:\(package.id)")
            return Self.envelopeError(
                code: "scope_denied",
                message: "ui scope not granted "
                    + "in pairing")
        }
        let args = BridgeJSON.parseObject(argsJSON)
            ?? [:]
        func num(_ k: String) -> Double {
            (args[k] as? NSNumber)?.doubleValue
                ?? 0
        }
        let sem = DispatchSemaphore(value: 0)
        var refusal: String?
        let pid = package.id
        DispatchQueue.main.async {
            let engine = BridgeUIDriveEngine.shared
            switch action {
            case "tap":
                refusal = engine.tap(
                    x: num("x"), y: num("y"),
                    pluginId: pid)
            case "scroll":
                refusal = engine.scroll(
                    dx: num("dx"), dy: num("dy"),
                    pluginId: pid)
            default:
                refusal = engine.input(
                    text: args["text"] as? String
                        ?? "",
                    pluginId: pid)
            }
            sem.signal()
        }
        let remain = deadline.timeIntervalSinceNow
        guard remain > 0,
              sem.wait(timeout: .now() + remain)
                == .success
        else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "ui drive exceeded "
                    + "plugin deadline")
        }
        if let refusal {
            return Self.envelopeError(
                code: refusal,
                message: "ui drive refused: "
                    + refusal)
        }
        return BridgeJSON.stringify([
            "ok": true,
            "result": ["action": action],
        ]) ?? Self.envelopeError(
            code: "internal",
            message: "result encode failed")
    }

    /// moment.confirm：删除类插件两段确认单点
    /// （预览清单→用户确认执行，不静默删）。
    /// 主队列弹系统 alert 阻塞插件线程等用户
    /// 裁定；等待时长顺延 deadline（思考时间
    /// 不计执行超时）；无呈现面/超时未答一律
    /// 回 false（默认拒绝）。标题带插件名防冒充
    /// 系统提示，正文截断防刷屏。
    private func confirm(
        title: String, message: String) -> Bool {
        let sem = DispatchSemaphore(value: 0)
        var accepted = false
        let started = Date()
        DiagLog.shared.log(.info,
            "PLUGIN confirm_shown id=\(package.id) "
            + "src=plugin:\(package.id)")
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: self.package.manifest.name
                    + " · " + String(title.prefix(80)),
                message: String(message.prefix(2000)),
                preferredStyle: .alert)
            alert.addAction(UIAlertAction(
                title: Lang.t("action.cancel"),
                style: .cancel) { _ in sem.signal() })
            alert.addAction(UIAlertAction(
                title: Lang.t(
                    "bridge.plugin_confirm_execute"),
                style: .destructive) { _ in
                accepted = true
                sem.signal()
            })
            guard let top = Self.topViewController()
            else {
                sem.signal()
                return
            }
            top.present(alert, animated: true)
        }
        _ = sem.wait(timeout: .now() + 180)
        extendDeadline(
            by: Date().timeIntervalSince(started))
        DiagLog.shared.log(.info,
            "PLUGIN confirm_result id=\(package.id) "
            + "accepted=\(accepted ? 1 : 0) "
            + "src=plugin:\(package.id)")
        return accepted
    }

    private static func topViewController()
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
    private func callTool(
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
        let sem = DispatchSemaphore(value: 0)
        var outcome: [String: Any]?
        let coordinator = self.coordinator
        let effective = effectiveTools
        let pluginName = package.manifest.name
        DispatchQueue.main.async {
            BridgeDispatcher.shared.dispatch(
                name: tool, rawArgs: args,
                library: coordinator.library,
                coordinator: coordinator,
                declaredTools: effective,
                localCall: true,
                source: "plugin:" + pluginName) { result in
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

// ── 界面操控第四层驱动引擎（uiDrive）──
// 设计 docs/UI-DRIVE-DESIGN.md 四门；合成认
// UIControl/无障碍/UIScrollView/UITextInput，
// 不伪造原始 UITouch，无目标诚实落空。

/// uiDrive 能力集单源（manifest 声明校验、
/// conformance、宿主门同集）。
enum BridgeUIDriveCapability {
    static let all = ["tap", "scroll", "input"]
    static let scopeName = "ui"
    /// 安全面标记前缀：配对勾选/确认、吊销、
    /// 插件安装确认、驱动横幅以
    /// accessibilityIdentifier 标记，驱动命中
    /// 即落空。
    static let safetyPrefix = "moment.safety."
}

/// 插件数据隔离区存储单点（moment.data）：
/// Application Support/MomentPlugins/data/
/// <id>.json 每插件一文件；配额常量与 Web
/// DATA_* 同值（conformance 对账）。
enum BridgePluginDataStore {
    static let quotaBytes = 262144
    static let maxKeys = 256
    static let valueBytes = 65536

    private static func fileURL(
        pluginId: String) -> URL? {
        guard let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask).first
        else { return nil }
        let dir = base
            .appendingPathComponent(
                "MomentPlugins", isDirectory: true)
            .appendingPathComponent(
                "data", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(
            pluginId + ".json")
    }

    private static func load(
        pluginId: String) -> [String: Any] {
        guard let url = fileURL(pluginId: pluginId),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any]
        else { return [:] }
        return obj
    }

    private static func save(
        pluginId: String, store: [String: Any]) {
        guard let url = fileURL(pluginId: pluginId),
              let data = try? JSONSerialization
                .data(withJSONObject: store)
        else { return }
        try? data.write(to: url, options: .atomic)
    }

    static func clear(pluginId: String) {
        if let url = fileURL(pluginId: pluginId) {
            try? FileManager.default.removeItem(at: url)
        }
    }

    static func apply(
        pluginId: String, op: String, key: String,
        valueJSON: String
    ) -> Result<Any, BridgeToolError> {
        var store = load(pluginId: pluginId)
        if op == "keys" {
            return .success(store.keys.sorted())
        }
        guard !key.isEmpty, key.count <= 128 else {
            return .failure(BridgeToolError(
                code: "invalid_params",
                message: "key must be a string of "
                    + "1...128 chars"))
        }
        switch op {
        case "get":
            return .success(store[key] ?? NSNull())
        case "delete":
            let existed = store[key] != nil
            store.removeValue(forKey: key)
            save(pluginId: pluginId, store: store)
            return .success([
                "key": key, "deleted": existed])
        case "set":
            guard let raw = valueJSON.data(
                    using: .utf8),
                  let value = try? JSONSerialization
                    .jsonObject(
                        with: raw,
                        options: [.fragmentsAllowed])
            else {
                return .failure(BridgeToolError(
                    code: "invalid_params",
                    message: "value must be "
                        + "JSON-serializable"))
            }
            let bytes = valueJSON.utf8.count
            guard bytes <= valueBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "value exceeds "
                        + "\(valueBytes) bytes"))
            }
            guard store[key] != nil
                    || store.count < maxKeys else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "too many keys (max "
                        + "\(maxKeys))"))
            }
            var next = store
            next[key] = value
            let total = (try? JSONSerialization.data(
                withJSONObject: next))?.count ?? 0
            guard total <= quotaBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "plugin data quota "
                        + "exceeded (\(quotaBytes) bytes)"))
            }
            save(pluginId: pluginId, store: next)
            return .success([
                "key": key, "bytes": bytes,
                "totalBytes": total])
        default:
            return .failure(BridgeToolError(
                code: "invalid_params",
                message: "unknown data op: " + op))
        }
    }
}
