// ── 桥工具 plugins_list / plugin_config_get
// / plugins_run（2026-12-28 补齐批）：AI
// 桥盘点面 read 层配对即授；plugins_run
// 远程运行已安装插件归 ops 维护层（权限
// 勾选只决定插件能用什么工具、桥面原缺
// 运行入口本身，用户质疑补齐）。三件宿
// 主专属（BridgeToolDeclaration
// .hostOnlyTools，插件不可声明，防枚举
// 他插件配置与套娃运行）。被运行插件工
// 具仍认其声明∩配对勾选逐项门、uiDrive
// 仍认第四层勾选+逐插件声明+横幅指示+
// 安全面免疫，plugins_run 不绕权限。数
// 据认 BridgePluginStore /
// BridgePluginConfigStore 单源，与扩展页
// 同源计数；secret 只回 hasValue 布尔，
// 明文无出口。索引认缓存+新鲜度字段，
// 首调触发后台拉取不假装已新。

import Foundation

enum BridgePluginTools {
    static func pluginsList() -> [String: Any] {
        let store = BridgePluginStore.shared
        store.reload()
        store.refreshIndex()
        let installed: [[String: Any]] =
            store.installed.map { item in
                let m = item.package.manifest
                let entry = store.indexEntries
                    .first(where: { $0.id == item.id })
                let update = entry.map {
                    BridgePluginIndex.compareVersion(
                        $0.version, m.version) > 0
                } ?? false
                var row: [String: Any] = [
                    "id": m.id, "name": m.name,
                    "version": m.version,
                    "author": m.author,
                    "apiVersion": m.apiVersion,
                    "enabled": item.enabled,
                    "unsigned": item.unsigned,
                    "signed": m.isSigned,
                    "tools": m.tools,
                    "hasConfig": !m.config.isEmpty,
                    "configFieldCount": m.config.count,
                    "updateAvailable": update,
                ]
                if update, let entry {
                    row["storeVersion"] = entry.version
                }
                return row
            }
        let storeRows: [[String: Any]] =
            store.indexEntries.map { entry in
                let item = store.installed
                    .first(where: { $0.id == entry.id })
                let update = item.map {
                    BridgePluginIndex.compareVersion(
                        entry.version,
                        $0.package.manifest.version) > 0
                } ?? false
                var row: [String: Any] = [
                    "id": entry.id,
                    "name": entry.displayName,
                    "version": entry.version,
                    "author": entry.author,
                    "description":
                        entry.displayDescription,
                    "apiVersion": entry.apiVersion,
                    "installed": item != nil,
                    "updateAvailable": update,
                ]
                if let item {
                    row["installedVersion"] =
                        item.package.manifest.version
                }
                if !entry.minHost.isEmpty {
                    row["minHost"] = entry.minHost
                    row["hostGateSatisfied"] =
                        entry.hostGateSatisfied
                }
                return row
            }
        let state = store.indexLoading
            ? "loading"
            : store.indexFailed
                && store.indexEntries.isEmpty
                ? "failed"
                : store.indexUpdatedAt == nil
                    ? "not_loaded" : "loaded"
        var index: [String: Any] = [
            "state": state,
            "count": store.indexEntries.count,
        ]
        if let at = store.indexUpdatedAt {
            index["updatedAtMs"] = Int(
                at.timeIntervalSince1970 * 1000)
        }
        return [
            "installed": installed,
            "store": storeRows,
            "counts": [
                "installed": installed.count,
                "enabled": store.installed
                    .filter(\.enabled).count,
                "store": storeRows.count,
                "updates": store.updateCount,
            ],
            "updateCount": store.updateCount,
            "index": index,
        ]
    }

    static func pluginConfigGet(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let pluginId = args["pluginId"]
                as? String,
              !pluginId.isEmpty
        else {
            return .failure(.invalidParams(
                "pluginId required"))
        }
        let store = BridgePluginStore.shared
        store.reload()
        guard let item = store.installed
            .first(where: { $0.id == pluginId })
        else {
            return .failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId,
                retryable: false))
        }
        let m = item.package.manifest
        let fields: [[String: Any]] =
            BridgePluginConfigStore
                .fieldStates(m).map { state in
                    var row: [String: Any] = [
                        "key": state.field.key,
                        "type": state.field.type
                            .rawValue,
                        "label": state.field.label,
                        "required":
                            state.field.required,
                        "hasValue": state.hasValue,
                        // secret 恒 null（fieldStates
                        // 已保证），非密回有效值。
                        "value": state.value?
                            .jsonValue ?? NSNull(),
                    ]
                    if state.field.type == .select {
                        row["options"] =
                            state.field.options
                    }
                    return row
                }
        return .success([
            "pluginId": m.id, "name": m.name,
            "version": m.version,
            "enabled": item.enabled,
            "fields": fields,
            "missingRequired":
                BridgePluginConfigStore
                    .missingRequired(m),
        ])
    }

    // ── plugins_run 远程运行 + 结果回读 ──
    // {pluginId, waitMs?} 启动（waitMs 钳
    // 0..15000，缺省 0 立即回 runId）；
    // {runId} 轮询回读。插件 confirm 等待
    // 可逾桥单调超时，故异步登记不阻塞分
    // 发；登记保留最近 20 次。运行本体认
    // BridgePluginHost.run 同路（启用态/
    // 配置/签名/单并发/声明∩勾选/uiDrive
    // 横幅全门不变），本面只做登记与回读。
    private struct RunRecord {
        let runId: String
        let pluginId: String
        let startedAtMs: Int
        var status = "running"
        var ok: Bool?
        var detail = ""
        var calls = 0
        var ms = 0
    }
    private static let runLock = NSLock()
    private static var runRecords:
        [String: RunRecord] = [:]
    private static var runOrder: [String] = []

    private static func runPayload(
        _ r: RunRecord
    ) -> [String: Any] {
        var d: [String: Any] = [
            "runId": r.runId,
            "pluginId": r.pluginId,
            "status": r.status,
            "startedAtMs": r.startedAtMs,
            "calls": r.calls, "ms": r.ms,
        ]
        if let ok = r.ok {
            d["ok"] = ok
            if ok {
                // 脚本返回值 JSON 文本解析回嵌
                // （非 JSON 认原文串），远程直
                // 读报告不二次解码。
                if let obj = BridgeJSON
                    .parseObject(r.detail) {
                    d["result"] = obj
                } else if !r.detail.isEmpty {
                    d["result"] = r.detail
                }
            } else {
                d["code"] = r.detail
            }
        }
        return d
    }

    static func pluginsRun(
        _ args: [String: Any],
        coordinator: BridgeCoordinator,
        source: String,
        completion: @escaping (
            Result<[String: Any], BridgeToolError>)
            -> Void) {
        // 套娃纵深：声明门已拒插件声明本工
        // 具，本地插件调用再拒一层。
        if source.hasPrefix("plugin:") {
            completion(.failure(BridgeToolError(
                code: "scope_denied",
                message: "plugins_run is "
                    + "host-only; plugins cannot "
                    + "run other plugins")))
            return
        }
        if let runId = args["runId"] as? String,
           !runId.isEmpty {
            runLock.lock()
            let rec = runRecords[runId]
            runLock.unlock()
            guard let rec else {
                completion(.failure(BridgeToolError(
                    code: "plugin_run_not_found",
                    message: "no plugin run with "
                        + "id \(runId) (records keep "
                        + "last 20)")))
                return
            }
            completion(.success(runPayload(rec)))
            return
        }
        guard let pluginId = args["pluginId"]
                as? String, !pluginId.isEmpty
        else {
            completion(.failure(.invalidParams(
                "pluginId or runId required")))
            return
        }
        let store = BridgePluginStore.shared
        store.reload()
        guard let item = store.installed
            .first(where: { $0.id == pluginId })
        else {
            completion(.failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId)))
            return
        }
        let waitMs = min(15000, max(0,
            (args["waitMs"] as? NSNumber)?
                .intValue ?? 0))
        let runId = "prun_" + UUID().uuidString
            .replacingOccurrences(of: "-", with: "")
            .lowercased()
        let rec = RunRecord(
            runId: runId, pluginId: pluginId,
            startedAtMs: Int(
                Date().timeIntervalSince1970
                    * 1000))
        runLock.lock()
        runRecords[runId] = rec
        runOrder.append(runId)
        while runOrder.count > 20 {
            runRecords.removeValue(
                forKey: runOrder.removeFirst())
        }
        runLock.unlock()
        DiagLog.shared.log(.info,
            "PLUGIN remote_run id=\(pluginId) "
            + "runId=\(runId) waitMs=\(waitMs) "
            + "src=\(source)")
        // waitMs 内完成即同调回结果，逾时回
        // running+runId 轮询（confirm 等待
        // 不占桥单调）。
        var replied = false
        let replyLock = NSLock()
        func reply() {
            replyLock.lock()
            let first = !replied
            replied = true
            replyLock.unlock()
            guard first else { return }
            runLock.lock()
            let cur = runRecords[runId] ?? rec
            runLock.unlock()
            completion(.success(runPayload(cur)))
        }
        BridgePluginHost.shared.run(
            item, coordinator: coordinator) { r in
            runLock.lock()
            if var cur = runRecords[runId] {
                cur.status = "done"
                cur.ok = r.ok
                cur.detail = r.detail
                cur.calls = r.calls
                cur.ms = r.ms
                runRecords[runId] = cur
            }
            runLock.unlock()
            DiagLog.shared.log(.info,
                "PLUGIN remote_run_done "
                + "id=\(pluginId) runId=\(runId) "
                + "ok=\(r.ok ? 1 : 0) "
                + "calls=\(r.calls) ms=\(r.ms) "
                + "src=\(source)")
            reply()
        }
        if waitMs > 0 {
            DispatchQueue.global().asyncAfter(
                deadline: .now()
                    + .milliseconds(waitMs)) {
                reply()
            }
        } else {
            reply()
        }
    }
}
