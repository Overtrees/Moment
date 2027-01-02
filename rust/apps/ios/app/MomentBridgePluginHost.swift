// ── Moment 扩展脚本宿主（JavaScriptCore 沙箱）──
// 阶段四（docs/MCP-BRIDGE-UPGRADE.md §1.4/§2.3）：
// JSC 系统框架零打包；无 DOM/文件/网络，宿主只
// 注入 moment 对象（call/log/confirm/capabilities/ui/data/share/config/net/ai/attachments）。
// moment.call 与 MCP 工具同路分发：同一
// BridgeDispatcher、同一 scope 门、同一两段提交
// 与快照管线、同一 Diag 记行（src=plugin:<id>），
// 不开第二条权限通道。本地调用不经 relay，加密
// 帧面以 localCall 标记豁免（正文不出设备，豁免
// 仅限本宿主单点传入，分发器锁 [304] 核）。
//
// 资源上限：执行超时 5s（watchdog 判超时回
// plugin_timeout 并持久停用该插件——宿主
// API 一期③短期口径：手动在扩展页再启用才
// 可再跑，横幅点名呈现；JSC 无公开中断
// API，纯计算死循环线程无法强杀——deadline
// 门使一切 moment.call/data/ui 在超时后必
// 拒、单并发闸使超时未退出的插件占住运行
// 位直至线程退出或 App 重启，CPU 档位
// utility 限影响面。进程隔离/可中断引擎
// 为远期项，未批准不开）、单次运行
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
    /// confirm/log 统一语义（宿主 API 一期⑧）：
    /// confirm 等待不计执行超时（deadline
    /// 顺延）、单次等待上限 180s、单次运行
    /// 限 10 次（超限回 false 默认拒绝）；
    /// log 单次运行限 100 条（超限丢弃并记
    /// 一行账，不刷 Diag 环）。
    static let confirmWaitSeconds: TimeInterval = 180
    static let maxConfirmsPerRun = 10
    static let maxLogsPerRun = 100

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
        invocation: BridgeTriggerInvocation =
            .manual(),
        preauthorized: Bool = false,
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
        // required 配置未填拒运行（可安装、
        // 不静默以空值执行）；补填走详情
        // 配置表单。
        let missingConfig =
            BridgePluginConfigStore
                .missingRequired(pkg.manifest)
        guard missingConfig.isEmpty else {
            DiagLog.shared.log(.warn,
                "PLUGIN config_missing "
                + "id=\(pkg.id) keys="
                + missingConfig.joined(
                    separator: ",")
                + " src=plugin:\(pkg.id)")
            reject("plugin_config_missing")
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
            deadline: deadline,
            invocation: invocation,
            preauthorized: preauthorized)
        // 持续处理+实况（iOS 26）：前台发起登记，
        // 切后台续跑、系统 UI 可取消（取消断
        // session 后续调用）；后台触发降级呈现。
        // 岛面声明（liveOps）：自报步名/总量/
        // 图标优先，无声明认现行派生；计数认
        // 宿主调用数钳制到声明总量，不冒充。
        let liveDecl = pkg.manifest.liveOps
        let liveStep = liveDecl.step.isEmpty
            ? Lang.t("liveops.continued_plugin")
            : liveDecl.step
        let liveTotal = liveDecl.total
            ?? Self.maxCallsPerRun
        // 运行插件图标单点派生：liveOps 声明优先、
        // manifest.icon 次之、皆空回落 kind 图标；
        // begin 与每拍 progress 同认，切换插件即换。
        let liveIcon = liveDecl.icon.isEmpty
            ? pkg.manifest.iconSymbol : liveDecl.icon
        let liveTint = liveDecl.tint.isEmpty
            ? pkg.manifest.iconTint : liveDecl.tint
        continuedId = MomentContinuedProcessing
            .shared.begin(
                kind: .plugin,
                title: pkg.manifest.name,
                subtitle: liveStep,
                total: liveTotal,
                icon: liveIcon, tint: liveTint,
                onCancel: { session.cancel() })
        session.onProgress = { calls in
            MomentContinuedProcessing.shared.progress(
                id: continuedId,
                done: min(calls, liveTotal),
                step: liveStep,
                icon: liveIcon, tint: liveTint)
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
            // 超时即持久停用（一期③）：落盘启
            // 用集移除，手动再启用才可再跑；横
            // 幅保留至用户知悉，不随线程退出清。
            DispatchQueue.main.async { [weak self] in
                BridgePluginStore.shared
                    .setEnabled(pkg.id, false)
                DiagLog.shared.log(.warn,
                    "PLUGIN timeout_auto_disabled "
                    + "id=\(pkg.id) "
                    + "src=plugin:\(pkg.id)")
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
            // 超时横幅不随线程退出清（一期③）：
            // 插件已被持久停用，横幅保留至用户
            // 知悉关闭，扩展页开关呈停用态。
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
final class PluginRunSession {
    let package: BridgePluginPackage
    private let effectiveTools: Set<String>
    // internal：attachments 扩展跨文件认
    // coordinator.scopes/library 同会话真值。
    let coordinator: BridgeCoordinator
    /// moment.attachments 本次运行注册表
    /// （懒构造、运行结束 revoke 全清，句
    /// 柄不超本次运行）+ uploadId→noteId
    /// 登记（commit 在席守卫反查）+ runId
    /// 属主绑定（跨运行句柄不可复用）。
    var attachmentRegistry:
        BridgeAttachmentHandles.Registry?
    var attachmentUploadNotes: [String: String] = [:]
    let attachmentRunId = "run-"
        + UUID().uuidString.lowercased()
    /// 调用上下文与预授权位（PHASE3 §3/§4）：
    /// 手动运行 manual/假，触发运行认调度器。
    let invocation: BridgeTriggerInvocation
    let preauthorized: Bool
    private var deadline: Date
    private let deadlineLock = NSLock()
    // internal：HostOps extension 跨文件同会话计数。
    var callCount = 0
    private var logCount = 0
    var confirmCount = 0
    var shareCount = 0
    var notifyCount = 0
    var netCount = 0
    var aiCount = 0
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

    func extendDeadline(by seconds: TimeInterval) {
        deadlineLock.lock()
        deadline = deadline.addingTimeInterval(seconds)
        deadlineLock.unlock()
    }
    private var scriptError: String?

    init(package: BridgePluginPackage,
         effectiveTools: Set<String>,
         coordinator: BridgeCoordinator,
         deadline: Date,
         invocation: BridgeTriggerInvocation =
             .manual(),
         preauthorized: Bool = false) {
        self.package = package
        self.effectiveTools = effectiveTools
        self.coordinator = coordinator
        self.deadline = deadline
        self.invocation = invocation
        self.preauthorized = preauthorized
    }

    /// 预授权动作类门（PHASE3 §4）：判定单
    /// 源 BridgePluginTriggers；非预授权运行
    /// 恒放行（破坏性两段确认照常）。回错误
    /// 信封或 nil。
    func preauthGate(
        kind: String, tool: String = "",
        batchOps: [String] = []
    ) -> String? {
        guard preauthorized else { return nil }
        guard BridgePluginTriggers
            .preauthorizedAllowed(
                kind: kind, tool: tool,
                batchOps: batchOps)
        else {
            DiagLog.shared.log(.warn,
                "PLUGIN trigger_not_preauthorized "
                + "id=\(package.id) kind=\(kind) "
                + "tool=\(tool) "
                + "src=plugin:\(package.id)")
            return Self.envelopeError(
                code: "trigger_not_preauthorized",
                message: "action not allowed in "
                    + "preauthorized trigger run: "
                    + (tool.isEmpty ? kind : tool))
        }
        return nil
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
        // 附件句柄/上传不超本次运行：脚本
        // 结束即全清（成功/异常同路）。
        revokeAttachments()
        if let err = scriptError {
            DiagLog.shared.log(.warn,
                "PLUGIN script_error id=\(package.id) "
                + "src=plugin:\(package.id)")
            return (false,
                    "plugin_script_error: " + err,
                    callCount)
        }
        // 回读序列化单点（锁 [410]）：字符串认
        // 原文、undefined/null 认空串、其余认
        // JS JSON.stringify 形（对象/数组/数字/
        // 布尔回读为 JSON 文本，远程 runPayload
        // 解析回嵌；旧 toString 把对象压成
        // [object Object] 不可回读整替）。循环
        // 引用/BigInt 使 stringify 抛错、函数/
        // symbol 回 undefined，均回
        // plugin_result_unserializable 不冒充
        // 成功；256KiB 上限照旧同码。
        var detail = ""
        if let value, !value.isUndefined,
           !value.isNull {
            if value.isString {
                detail = value.toString() ?? ""
            } else {
                scriptError = nil
                let json = context
                    .objectForKeyedSubscript("JSON")?
                    .invokeMethod("stringify",
                                  withArguments: [value])
                guard scriptError == nil,
                      let json, json.isString,
                      let text = json.toString()
                else {
                    DiagLog.shared.log(.warn,
                        "PLUGIN result_unserializable "
                        + "id=\(package.id) "
                        + "src=plugin:\(package.id)")
                    return (false,
                            "plugin_result_unserializable",
                            callCount)
                }
                detail = text
            }
            // 返回值超限报错不静默截断报成功
            // （一期⑧，与 Web resultBytes 同码）。
            if detail.utf8.count
                > BridgePluginHost.maxResultBytes {
                DiagLog.shared.log(.warn,
                    "PLUGIN result_too_large "
                    + "id=\(package.id) "
                    + "bytes=\(detail.utf8.count) "
                    + "src=plugin:\(package.id)")
                return (false,
                        "plugin_result_too_large",
                        callCount)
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
            // log 限速（一期⑧）：超限丢弃，
            // 只在首超记一行账防刷 Diag 环。
            self.logCount += 1
            if self.logCount
                > BridgePluginHost.maxLogsPerRun {
                if self.logCount
                    == BridgePluginHost
                        .maxLogsPerRun + 1 {
                    DiagLog.shared.log(.warn,
                        "PLUGIN log_rate_limited "
                        + "id=\(self.package.id) "
                        + "limit="
                        + "\(BridgePluginHost.maxLogsPerRun)"
                        + " src=plugin:"
                        + "\(self.package.id)")
                }
                return
            }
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
        let dataBlock: @convention(block)
            (String, String, String) -> String = {
            [weak self] op, key, valueJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.dataOp(
                op, key: key, valueJSON: valueJSON)
        }
        context.setObject(
            dataBlock,
            forKeyedSubscript: "__momentData"
                as NSString)
        let shareBlock: @convention(block)
            (String) -> String = { [weak self] argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.share(argsJSON: argsJSON)
        }
        context.setObject(
            shareBlock,
            forKeyedSubscript: "__momentShare"
                as NSString)
        let notifyBlock: @convention(block)
            (String) -> String = { [weak self] argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.notify(argsJSON: argsJSON)
        }
        context.setObject(
            notifyBlock,
            forKeyedSubscript: "__momentNotify"
                as NSString)
        let netBlock: @convention(block)
            (String) -> String = { [weak self] argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.net(argsJSON: argsJSON)
        }
        context.setObject(
            netBlock,
            forKeyedSubscript: "__momentNet"
                as NSString)
        let aiBlock: @convention(block)
            (String) -> String = { [weak self] argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.ai(argsJSON: argsJSON)
        }
        context.setObject(
            aiBlock,
            forKeyedSubscript: "__momentAI"
                as NSString)
        let configBlock: @convention(block)
            (String, String) -> String = {
            [weak self] op, key in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.configOp(op, key: key)
        }
        context.setObject(
            configBlock,
            forKeyedSubscript: "__momentConfig"
                as NSString)
        let capsBlock: @convention(block)
            () -> String = { [weak self] in
            guard let self else { return "{}" }
            let caps = BridgePluginCapabilities
                .payload(package: self.package,
                         effectiveTools:
                             self.effectiveTools,
                         scopes:
                             self.coordinator.scopes)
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
        injectAttachmentsNative(into: context)
        context.setObject(
            BridgeJSON.stringify(
                invocation.jsonObject) ?? "{}",
            forKeyedSubscript: "__momentInvocation"
                as NSString)
        context.evaluateScript("""
        (function () {
          var call = __momentCall;
          var log = __momentLog;
          var confirm = __momentConfirm;
          var caps = __momentCapabilities;
          var ui = __momentUI;
          var data = __momentData;
          var share = __momentShare;
          var notify = __momentNotify;
          var net = __momentNet;
          var ai = __momentAI;
          var config = __momentConfig;
          var attachments = __momentAttachments;
          function attOp(op, args) {
            var env = JSON.parse(attachments(op,
              JSON.stringify(args || {})));
            if (!env.ok) {
              var e = new Error(
                env.message || env.code);
              e.code = env.code;
              throw e;
            }
            return env.result;
          }
          var invocation = Object.freeze(
            JSON.parse(__momentInvocation));
          function configOp(op, key) {
            var env = JSON.parse(config(op,
              String(key || "")));
            if (!env.ok) {
              var e = new Error(
                env.message || env.code);
              e.code = env.code;
              throw e;
            }
            return env.undefined
              ? undefined : env.result;
          }
          function dataOp(op, key, value) {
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
            invocation: invocation,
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
              },
              compose: function (steps) {
                return drive("compose", {steps: steps || []});
              }
            }),
            notify: function (payload) {
              var env = JSON.parse(notify(
                JSON.stringify(payload || {})));
              if (!env.ok) {
                var e = new Error(
                  env.message || env.code);
                e.code = env.code;
                throw e;
              }
              return env.result;
            },
            share: function (payload) {
              var env = JSON.parse(share(
                JSON.stringify(payload || {})));
              if (!env.ok) {
                var e = new Error(
                  env.message || env.code);
                e.code = env.code;
                throw e;
              }
              return env.result;
            },
            net: Object.freeze({
              request: function (payload) {
                var env = JSON.parse(net(
                  JSON.stringify(payload || {})));
                if (!env.ok) {
                  var e = new Error(
                    env.message || env.code);
                  e.code = env.code;
                  throw e;
                }
                return env.result;
              }
            }),
            ai: Object.freeze({ generate:
              function (payload) {
                var env = JSON.parse(ai(JSON
                  .stringify(payload || {})));
                if (!env.ok) { var e = new Error(
                  env.message || env.code);
                  e.code = env.code; throw e; }
                return env.result; } }),
            data: Object.freeze({
              get: function (key) {
                return dataOp("get", key);
              },
              set: function (key, value) {
                if (value === undefined) {
                  var e = new Error(
                    "value must be "
                    + "JSON-serializable");
                  e.code = "invalid_params";
                  throw e;
                }
                return dataOp("set", key, value);
              },
              delete: function (key) {
                return dataOp("delete", key);
              },
              keys: function () {
                return dataOp("keys", "");
              }
            }),
            config: Object.freeze({
              get: function (key) {
                return configOp("get", key);
              },
              has: function (key) {
                return configOp("has", key);
              }
            }),
            attachments: Object.freeze({
              open: function (args) {
                return attOp("open", args);
              },
              stat: function (handle) {
                return attOp("stat",
                  {handle: handle});
              },
              readChunk: function (handle, args) {
                var a = args || {};
                return attOp("readChunk", {
                  handle: handle,
                  offset: a.offset,
                  maxBytes: a.maxBytes});
              },
              close: function (handle) {
                return attOp("close",
                  {handle: handle});
              },
              beginWrite: function (args) {
                return attOp("beginWrite", args);
              },
              writeChunk: function (uploadId, args) {
                var a = args || {};
                return attOp("writeChunk", {
                  uploadId: uploadId,
                  seq: a.seq, dataB64: a.dataB64});
              },
              commitWrite: function (uploadId) {
                return attOp("commitWrite",
                  {uploadId: uploadId});
              },
              abortWrite: function (uploadId) {
                return attOp("abortWrite",
                  {uploadId: uploadId});
              }
            })
          });
        })();
        """)
    }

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
