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
        let doneLock = NSLock()
        var delivered = false
        func deliver(_ r: BridgePluginRunResult) {
            doneLock.lock()
            let first = !delivered
            delivered = true
            doneLock.unlock()
            if first {
                DispatchQueue.main.async {
                    completion(r)
                }
            }
        }
        let watchdog = DispatchWorkItem {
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
            let session = PluginRunSession(
                package: pkg, effectiveTools: effective,
                coordinator: coordinator,
                deadline: deadline)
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
    private let deadline: Date
    private var callCount = 0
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
        context.evaluateScript("""
        (function () {
          var call = __momentCall;
          var log = __momentLog;
          var caps = __momentCapabilities;
          var ui = __momentUI;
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

    /// moment.ui 原生侧四门：deadline/配额
    /// 共用、manifest 逐项声明、配对 ui
    /// scope、引擎停止/安全面（引擎内判）。
    /// 未声明或未勾选一律 scope_denied 记行。
    private func driveUI(
        _ action: String,
        argsJSON: String) -> String {
        guard Date() < deadline else {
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

    /// moment.call 原生侧：deadline/配额/声明
    /// 三门后同路分发（主队列执行分发器、信号
    /// 量等回执，等待窗认 deadline 余量）。
    private func callTool(
        _ tool: String, argsJSON: String) -> String {
        guard Date() < deadline else {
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
        DispatchQueue.main.async {
            BridgeDispatcher.shared.dispatch(
                name: tool, rawArgs: args,
                library: coordinator.library,
                coordinator: coordinator,
                declaredTools: effective,
                localCall: true) { result in
                outcome = result
                sem.signal()
            }
        }
        let remain = deadline.timeIntervalSinceNow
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

final class BridgeUIDriveEngine: ObservableObject {
    static let shared = BridgeUIDriveEngine()

    /// 驱动会话呈现态（横幅真源）：插件运行
    /// 且声明 uiDrive 时由宿主置位，运行结束
    /// 清位。
    @Published private(set) var active:
        (id: String, name: String)?
    /// 一键停止标志：用户点横幅停止即置位，
    /// 后续驱动动作全拒（即时断，不等插件
    /// 配合）；新运行开始复位。
    private(set) var stopped = false

    private init() {}

    func beginSession(id: String, name: String) {
        stopped = false
        DispatchQueue.main.async {
            self.active = (id: id, name: name)
        }
        DiagLog.shared.log(.info,
            "UIDRIVE session_start id=\(id) "
            + "src=plugin:\(id)")
    }

    func endSession(id: String) {
        DispatchQueue.main.async {
            if self.active?.id == id {
                self.active = nil
            }
        }
        DiagLog.shared.log(.info,
            "UIDRIVE session_end id=\(id) "
            + "stopped=\(stopped) src=plugin:\(id)")
    }

    /// 横幅停止键（真实用户点按）：即时断。
    func stopByUser() {
        guard let a = active else { return }
        stopped = true
        DiagLog.shared.log(.warn,
            "UIDRIVE stopped_by_user id=\(a.id) "
            + "src=plugin:\(a.id)")
    }

    // ── 驱动动作（主队列执行，宿主门已过）──

    /// 安全面判定：命中链任一视图标记
    /// moment.safety.*，或系统 alert 呈现中
    /// （确认弹窗全拒），即免疫。
    private func isSafetySurface(
        _ view: UIView?) -> Bool {
        var v = view
        while let cur = v {
            if let id = cur.accessibilityIdentifier,
               id.hasPrefix(
                   BridgeUIDriveCapability
                       .safetyPrefix) {
                return true
            }
            v = cur.superview
        }
        return false
    }

    private func alertPresented() -> Bool {
        guard let root = keyWindow()?
            .rootViewController else { return false }
        var vc: UIViewController? = root
        while let presented = vc?.presentedViewController {
            if presented is UIAlertController {
                return true
            }
            vc = presented
        }
        return false
    }

    private func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    /// 拒绝回码单点（Diag 必记，src=plugin）。
    private func refuse(
        _ code: String, action: String,
        pluginId: String) -> String {
        DiagLog.shared.log(.warn,
            "UIDRIVE refused action=\(action) "
            + "code=\(code) src=plugin:\(pluginId)")
        return code
    }

    /// 点按：命中链 UIControl 动作优先，无障
    /// 碍按钮元素激活次之，无目标落空。
    func tap(x: Double, y: Double,
             pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "tap",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "tap",
                          pluginId: pluginId)
        }
        guard let window = keyWindow() else {
            return refuse("ui_drive_no_target",
                          action: "tap",
                          pluginId: pluginId)
        }
        let point = CGPoint(x: x, y: y)
        guard window.bounds.contains(point),
              let hit = window.hitTest(
                  point, with: nil)
        else {
            return refuse("ui_drive_no_target",
                          action: "tap",
                          pluginId: pluginId)
        }
        if isSafetySurface(hit) {
            return refuse("ui_drive_safety_surface",
                          action: "tap",
                          pluginId: pluginId)
        }
        var v: UIView? = hit
        while let cur = v {
            if let control = cur as? UIControl,
               control.isEnabled {
                control.sendActions(
                    for: .touchUpInside)
                DiagLog.shared.log(.info,
                    "UIDRIVE tap x=\(Int(x)) "
                    + "y=\(Int(y)) via=control "
                    + "src=plugin:\(pluginId)")
                return nil
            }
            v = cur.superview
        }
        if hit.accessibilityTraits
            .contains(.button),
           hit.accessibilityActivate() {
            DiagLog.shared.log(.info,
                "UIDRIVE tap x=\(Int(x)) "
                + "y=\(Int(y)) via=a11y "
                + "src=plugin:\(pluginId)")
            return nil
        }
        return refuse("ui_drive_no_target",
                      action: "tap",
                      pluginId: pluginId)
    }

    /// 滚动：窗口中心命中链最近 UIScrollView
    /// 偏移钳制（安全面内滚动面同样免疫）。
    func scroll(dx: Double, dy: Double,
                pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "scroll",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "scroll",
                          pluginId: pluginId)
        }
        guard let window = keyWindow() else {
            return refuse("ui_drive_no_target",
                          action: "scroll",
                          pluginId: pluginId)
        }
        let center = CGPoint(
            x: window.bounds.midX,
            y: window.bounds.midY)
        var v = window.hitTest(center, with: nil)
        if isSafetySurface(v) {
            return refuse("ui_drive_safety_surface",
                          action: "scroll",
                          pluginId: pluginId)
        }
        while let cur = v {
            if let sv = cur as? UIScrollView {
                let maxX = max(
                    -sv.adjustedContentInset.left,
                    sv.contentSize.width
                        - sv.bounds.width
                        + sv.adjustedContentInset
                            .right)
                let maxY = max(
                    -sv.adjustedContentInset.top,
                    sv.contentSize.height
                        - sv.bounds.height
                        + sv.adjustedContentInset
                            .bottom)
                sv.setContentOffset(CGPoint(
                    x: min(maxX, max(
                        -sv.adjustedContentInset
                            .left,
                        sv.contentOffset.x + dx)),
                    y: min(maxY, max(
                        -sv.adjustedContentInset
                            .top,
                        sv.contentOffset.y + dy))),
                    animated: false)
                DiagLog.shared.log(.info,
                    "UIDRIVE scroll dx=\(Int(dx)) "
                    + "dy=\(Int(dy)) "
                    + "src=plugin:\(pluginId)")
                return nil
            }
            v = cur.superview
        }
        return refuse("ui_drive_no_target",
                      action: "scroll",
                      pluginId: pluginId)
    }

    /// 输入：第一响应者 UITextInput 插入；
    /// 安全面内输入框免疫。
    func input(text: String,
               pluginId: String) -> String? {
        if stopped {
            return refuse("ui_drive_stopped",
                          action: "input",
                          pluginId: pluginId)
        }
        if alertPresented() {
            return refuse("ui_drive_safety_surface",
                          action: "input",
                          pluginId: pluginId)
        }
        guard let window = keyWindow(),
              let responder = window
                  .firstResponderView,
              let textInput = responder
                  as? UITextInput
        else {
            return refuse("ui_drive_no_target",
                          action: "input",
                          pluginId: pluginId)
        }
        if isSafetySurface(responder) {
            return refuse("ui_drive_safety_surface",
                          action: "input",
                          pluginId: pluginId)
        }
        textInput.insertText(text)
        DiagLog.shared.log(.info,
            "UIDRIVE input len=\(text.count) "
            + "src=plugin:\(pluginId)")
        return nil
    }
}

private extension UIView {
    var firstResponderView: UIView? {
        if isFirstResponder { return self }
        for sub in subviews {
            if let found = sub.firstResponderView {
                return found
            }
        }
        return nil
    }
}

/// 运行时横幅（根层挂载）：驱动会话期间常
/// 驻，停止键真实用户点按即时断；横幅自身
/// 安全面标记，驱动不可点。
struct BridgeUIDriveBanner: View {
    @ObservedObject private var engine =
        BridgeUIDriveEngine.shared
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        if let a = engine.active {
            VStack {
                HStack(spacing: 10) {
                    Text(Lang.tf(
                        "bridge.uidrive_banner",
                        ["name": a.name]))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    13,
                                    style: .footnote),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Button(Lang.t(
                        "bridge.uidrive_stop")) {
                        engine.stopByUser()
                    }
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            13, style: .footnote),
                        weight: .bold))
                    .foregroundStyle(T.warning)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(T.cardBg)
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.controlS))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .accessibilityIdentifier(
                    "moment.safety.uidrive-banner")
                Spacer()
            }
        }
    }
}
