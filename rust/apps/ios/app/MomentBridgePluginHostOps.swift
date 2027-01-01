// ── 插件宿主运行会话外发面（net/share/confirm/ui）──
// 自 MomentBridgePluginHost.swift 拆出守单文件
// 1000 行上限；同会话类扩展，门序与计数不变。

import Foundation
import UIKit

extension PluginRunSession {
/// moment.net（二期线 B，分段翻开）：门序
/// 取消/deadline/配额 → BridgePluginNet.run
/// （判定/凭据/逐次确认/传输，确认面安全
/// 标记 moment.safety.net-confirm）；确认+
/// 网络等待顺延 deadline，单次运行限
/// maxRequestsPerRun。
func net(argsJSON: String) -> String {
    func fail(_ code: String, _ msg: String)
        -> String {
        Self.envelopeError(code: code, message: msg)
    }
    if let denied = preauthGate(kind: "net") {
        return denied
    }
    if cancelled {
        return fail("plugin_cancelled",
            "plugin run cancelled by user or system")
    }
    guard Date() < currentDeadline else {
        return fail("plugin_timeout",
            "plugin execution deadline exceeded")
    }
    callCount += 1; netCount += 1
    onProgress?(callCount)
    guard callCount
            <= BridgePluginHost.maxCallsPerRun,
          netCount
            <= BridgePluginNet.maxRequestsPerRun
    else { return fail("net_quota_exceeded",
                "net request quota exceeded") }
    var foreground = false
    DispatchQueue.main.sync {
        foreground = UIApplication.shared
            .applicationState == .active
    }
    let outcome = BridgePluginNet.run(
        manifest: package.manifest,
        argsJSON: argsJSON,
        foreground: foreground) { preview in
        let sem = DispatchSemaphore(value: 0)
        var result = BridgePluginNet
            .ConfirmResult.unavailable
        DispatchQueue.main.async {
            guard UIApplication.shared
                    .applicationState == .active,
                  let top = Self.topViewController()
            else { sem.signal(); return }
            BridgePluginNet.presentConfirm(
                preview, from: top) {
                result = $0; sem.signal()
            }
        }
        _ = sem.wait(timeout: .now()
            + Double(BridgePluginNet
                .confirmWaitMs) / 1000)
        return result
    }
    extendDeadline(by: outcome.elapsed)
    return outcome.envelope
}

/// moment.ai（三期 AI 启用段）：门序取消/
/// deadline/配额 → BridgePluginAIHost.run
/// （声明/独立授权/载荷/日用量/提供商，
/// 预授权运行云端恒拒认 run 内 mode 过
/// 滤）；AI 等待顺延 deadline，单次运行
/// 限 maxPerRun 且计入 call 配额。
func ai(argsJSON: String) -> String {
    func fail(_ code: String, _ msg: String)
        -> String {
        Self.envelopeError(code: code, message: msg)
    }
    if cancelled {
        return fail("plugin_cancelled",
            "plugin run cancelled by user or system")
    }
    guard Date() < currentDeadline else {
        return fail("plugin_timeout",
            "plugin execution deadline exceeded")
    }
    callCount += 1; aiCount += 1
    onProgress?(callCount)
    guard callCount
            <= BridgePluginHost.maxCallsPerRun
    else { return fail("plugin_quota_exceeded",
                "call quota exceeded") }
    let outcome = BridgePluginAIHost.run(
        manifest: package.manifest,
        argsJSON: argsJSON,
        preauthorized: preauthorized,
        runCount: aiCount)
    extendDeadline(by: outcome.elapsed)
    return outcome.envelope
}

/// moment.notify（推送利用线）：插件声明
/// notify 且配对独立勾选 notify scope 才可发，
/// 再认通知总开关/插件分类/前台三门（分发
/// 单点 MomentNotify）；标题恒带插件名防冒充
/// 系统提示，正文截断，单次运行限 3 条。
/// 无声明/无勾选回 notify_not_declared /
/// notify_not_granted，不静默吞。
func notify(argsJSON: String) -> String {
    func fail(_ code: String, _ msg: String) -> String {
        Self.envelopeError(code: code, message: msg)
    }
    if let denied = preauthGate(kind: "notify") {
        return denied
    }
    if cancelled {
        return fail("plugin_cancelled",
            "plugin run cancelled by user or system")
    }
    guard Date() < currentDeadline else {
        return fail("plugin_timeout",
            "plugin execution deadline exceeded")
    }
    callCount += 1; notifyCount += 1
    onProgress?(callCount)
    guard callCount <= BridgePluginHost.maxCallsPerRun,
          notifyCount <= 3
    else { return fail("plugin_quota_exceeded",
                "notify quota exceeded") }
    guard package.manifest.notify else {
        DiagLog.shared.log(.warn,
            "PLUGIN notify_refused "
            + "code=notify_not_declared "
            + "src=plugin:\(package.id)")
        return fail("notify_not_declared",
            "manifest does not declare notify")
    }
    guard coordinator.scopes.contains("notify")
    else {
        DiagLog.shared.log(.warn,
            "PLUGIN notify_refused "
            + "code=notify_not_granted "
            + "src=plugin:\(package.id)")
        return fail("notify_not_granted",
            "notify scope not granted in pairing")
    }
    guard let args = BridgeJSON.parseObject(argsJSON),
          let title = args["title"] as? String,
          !title.isEmpty
    else { return fail("invalid_params",
                "notify payload needs title") }
    let body = (args["body"] as? String) ?? ""
    MomentNotify.post(
        kind: .plugin, source: .ext,
        title: package.manifest.name + " · "
            + String(title.prefix(80)),
        body: String(body.prefix(200)))
    return BridgeJSON.stringify(
        ["ok": true, "result": ["posted": true]])
        ?? fail("internal", "result encode failed")
}

/// moment.share（二期，features.share 默认开）：
/// 门序与 Web share.js 同式——取消/deadline/配额
/// → 开关 → 声明/载荷校验 → 前台呈现。目标由
/// 用户选，后台/无呈现面回 share_unavailable 不
/// 冒充直发；等待顺延 deadline（同 confirm），
/// 单次运行限 maxPerRun。回 {presented,
/// completed,target}，取消 completed=false 不抛
/// 错。Diag 只记 completed，不记正文与 URL。
func share(argsJSON: String) -> String {
    func fail(_ code: String, _ msg: String) -> String {
        Self.envelopeError(code: code, message: msg)
    }
    if let denied = preauthGate(kind: "share") {
        return denied
    }
    if cancelled {
        return fail("plugin_cancelled",
            "plugin run cancelled by user or system")
    }
    guard Date() < currentDeadline else {
        return fail("plugin_timeout",
            "plugin execution deadline exceeded")
    }
    callCount += 1; shareCount += 1
    onProgress?(callCount)
    guard callCount <= BridgePluginHost.maxCallsPerRun,
          shareCount <= BridgePluginShare.maxPerRun
    else { return fail("plugin_quota_exceeded",
                "share quota exceeded") }
    guard BridgePluginShare.enabled else {
        DiagLog.shared.log(.warn, "PLUGIN share_refused "
            + "code=share_disabled src=plugin:\(package.id)")
        return fail("share_disabled",
            "moment.share is disabled")
    }
    guard let args = BridgeJSON.parseObject(argsJSON)
    else { return fail("invalid_params",
                "share payload must be a JSON object") }
    let payload: BridgePluginShare.Payload
    switch BridgePluginShare.validate(
        declared: package.manifest.share, args: args) {
    case .success(let v): payload = v
    case .failure(let e): return fail(e.code, e.message)
    }
    let sem = DispatchSemaphore(value: 0)
    var outcome: [String: Any]?
    let started = Date()
    DispatchQueue.main.async {
        // 后台拒绝：非前台活跃不拉起。
        guard UIApplication.shared.applicationState
                == .active,
              let top = Self.topViewController()
        else { sem.signal(); return }
        BridgePluginShare.present(payload, from: top) {
            outcome = $0; sem.signal()
        }
    }
    _ = sem.wait(timeout: .now()
        + BridgePluginShare.waitMaxSeconds)
    extendDeadline(
        by: Date().timeIntervalSince(started))
    guard let outcome else {
        DiagLog.shared.log(.warn, "PLUGIN share_refused "
            + "code=share_unavailable "
            + "src=plugin:\(package.id)")
        return fail("share_unavailable",
            "system share sheet unavailable "
            + "(background or no presenter)")
    }
    DiagLog.shared.log(.info, "PLUGIN share_result "
        + "completed=\((outcome["completed"] as? Bool) == true ? 1 : 0) "
        + "src=plugin:\(package.id)")
    return BridgeJSON.stringify(
        ["ok": true, "result": outcome])
        ?? fail("internal", "result encode failed")
}

/// moment.confirm：删除类插件两段确认单点
/// （预览清单→用户确认执行，不静默删）。
/// 主队列弹系统 alert 阻塞插件线程等用户
/// 裁定；等待时长顺延 deadline（思考时间
/// 不计执行超时）；无呈现面/超时未答一律
/// 回 false（默认拒绝）。标题带插件名防冒充
/// 系统提示，正文截断防刷屏。
func confirm(
    title: String, message: String) -> Bool {
    // 预授权运行 confirm 恒拒（PHASE3 §4）：
    // Bool 面回 false 默认拒绝不弹窗，Diag
    // 记 trigger_not_preauthorized 点名。
    if preauthorized {
        DiagLog.shared.log(.warn,
            "PLUGIN trigger_not_preauthorized "
            + "id=\(package.id) kind=confirm "
            + "src=plugin:\(package.id)")
        return false
    }
    // 限次（一期⑧）：超限回 false 默认
    // 拒绝，不再弹窗刷扰用户。
    confirmCount += 1
    guard confirmCount
        <= BridgePluginHost.maxConfirmsPerRun
    else {
        DiagLog.shared.log(.warn,
            "PLUGIN confirm_rate_limited "
            + "id=\(package.id) limit="
            + "\(BridgePluginHost.maxConfirmsPerRun)"
            + " src=plugin:\(package.id)")
        return false
    }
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
    _ = sem.wait(
        timeout: .now()
            + BridgePluginHost
                .confirmWaitSeconds)
    extendDeadline(
        by: Date().timeIntervalSince(started))
    DiagLog.shared.log(.info,
        "PLUGIN confirm_result id=\(package.id) "
        + "accepted=\(accepted ? 1 : 0) "
        + "src=plugin:\(package.id)")
    return accepted
}

    /// moment.config 原生侧：只读非密值，
    /// secret 恒 null、未声明/未填 undefined
    /// （信封 undefined 位区分 null）；deadline/
    /// 配额门与 moment.call 同口径。
    func configOp(
        _ op: String, key: String) -> String {
        if let denied = preauthGate(
            kind: "config") { return denied }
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
        switch op {
        case "get":
            let value = BridgePluginConfigStore
                .scriptValue(package.manifest,
                             key: key)
            return BridgeJSON.stringify([
                "ok": true,
                "result": value ?? NSNull(),
                "undefined": value == nil,
            ]) ?? Self.envelopeError(
                code: "internal",
                message: "result encode failed")
        case "has":
            return BridgeJSON.stringify([
                "ok": true,
                "result": BridgePluginConfigStore
                    .scriptHas(package.manifest,
                               key: key),
            ]) ?? Self.envelopeError(
                code: "internal",
                message: "result encode failed")
        default:
            return Self.envelopeError(
                code: "invalid_params",
                message: "unknown config op: "
                    + op)
        }
    }

    /// moment.data 原生侧：deadline/配额门与
    /// moment.call 同口径（Web data 计配额），
    /// 隔离区存储单点 BridgePluginDataStore。
    func dataOp(
        _ op: String, key: String,
        valueJSON: String) -> String {
        if let denied = preauthGate(
            kind: "data") { return denied }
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
        switch BridgePluginDataStore.perform(
            pluginId: package.id, op: op,
            key: key, valueJSON: valueJSON) {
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
func driveUI(
    _ action: String,
    argsJSON: String) -> String {
    if let denied = preauthGate(
        kind: "ui") { return denied }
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
    // compose 声明门认显式 compose 或
    // 既有 input（同风险类同四门；input
    // 兼容旧宿主可装、靠探针降级）。
    let declared = package.manifest.uiDrive
        .contains(action)
        || (action == "compose"
            && package.manifest.uiDrive
                .contains("input"))
    guard declared else {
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
    var payload: [String: Any]?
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
        case "input":
            refusal = engine.input(
                text: args["text"] as? String
                    ?? "",
                pluginId: pid)
        case "compose":
            // 组字模拟半拟真：逐拍回读随
            // payload 回插件断言。
            let out = engine.compose(
                steps: (args["steps"]
                    as? [[String: Any]]) ?? [],
                pluginId: pid)
            refusal = out.refusal
            payload = out.payload
        default:
            refusal = "invalid_params"
        }
        sem.signal()
    }
    let remain = currentDeadline.timeIntervalSinceNow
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
        "result": payload ?? ["action": action],
    ]) ?? Self.envelopeError(
        code: "internal",
        message: "result encode failed")
}
}
